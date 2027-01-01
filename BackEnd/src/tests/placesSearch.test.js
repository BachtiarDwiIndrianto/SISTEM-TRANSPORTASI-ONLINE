import assert from 'node:assert/strict';
import http from 'node:http';
import { after, before, describe, it } from 'node:test';
import express from 'express';
import { CLIENT_TYPES, ROLES } from '../config/constants.js';
import { loadEnv } from '../config/env.js';
import { errorHandler } from '../middlewares/errorHandler.js';
import { requestIdMiddleware } from '../middlewares/requestId.js';
import { createPlacesRouter } from '../modules/places/places.routes.js';
import { clearPlaceSearchCache, searchPlaces } from '../services/placeSearchService.js';

describe('Place search service and /places/search route', () => {
  before(() => {
    clearPlaceSearchCache();
  });

  it('uses lang=default, filters to Indonesia, deduplicates, and sorts nearest first', async () => {
    let capturedUrl = null;
    const fakeFeatures = [
      {
        properties: {
          name: 'Sudirman Parkir',
          street: 'Jalan Jenderal Sudirman',
          district: 'Karet',
          city: 'Jakarta',
          countrycode: 'ID',
        },
        geometry: { coordinates: [106.821, -6.215] },
      },
      {
        properties: {
          name: 'Sudirman Foreign',
          city: 'Singapore',
          countrycode: 'SG',
        },
        geometry: { coordinates: [103.85, 1.29] },
      },
      {
        properties: {
          name: 'Stasiun Sudirman',
          street: 'Jalan Kendal',
          district: 'Menteng',
          city: 'DKI Jakarta',
          countrycode: 'ID',
        },
        geometry: { coordinates: [106.8235, -6.2024] },
      },
      {
        // Duplicate name within 50m of Stasiun Sudirman
        properties: {
          name: 'Stasiun Sudirman',
          street: 'Jalan Kendal',
          district: 'Menteng',
          city: 'Jakarta',
          countrycode: 'ID',
        },
        geometry: { coordinates: [106.8236, -6.20245] },
      },
    ];

    const results = await searchPlaces({
      query: 'sudirman',
      latitude: -6.2025,
      longitude: 106.8234,
      fetchImpl: async (url) => {
        capturedUrl = new URL(url);
        return {
          ok: true,
          json: async () => ({ features: fakeFeatures }),
        };
      },
    });

    assert.equal(capturedUrl.searchParams.get('lang'), 'default');
    assert.equal(capturedUrl.searchParams.get('q'), 'sudirman');
    assert.equal(results.length, 2);
    assert.equal(results[0].name, 'Stasiun Sudirman');
    assert.equal(results[1].name, 'Sudirman Parkir');
    assert.ok(results[0].distanceMeters < results[1].distanceMeters);
    assert.ok(results.every((item) => !item.address.includes('Singapore')));
  });

  it('throws AppError 502 when Photon responds with non-OK status', async () => {
    await assert.rejects(
      () =>
        searchPlaces({
          query: 'monas',
          latitude: -6.2,
          longitude: 106.8,
          fetchImpl: async () => ({ ok: false, status: 400 }),
        }),
      (error) => error.statusCode === 502 && error.code === 'PLACE_SEARCH_PROVIDER_ERROR',
    );
  });

  describe('GET /api/v1/places/search endpoint validation', () => {
    let server;
    let baseUrl;
    let lastCall;

    before(async () => {
      const config = loadEnv({ NODE_ENV: 'test', PORT: '0' });
      const app = express();
      app.use(requestIdMiddleware);
      const authenticate = (req, _res, next) => {
        req.auth = {
          userId: 'cust-1',
          role: ROLES.CUSTOMER,
          clientType: CLIENT_TYPES.CUSTOMER_APP,
        };
        next();
      };
      app.use(
        config.apiPrefix,
        createPlacesRouter({
          config,
          authenticate,
          searchPlacesFn: async (params) => {
            lastCall = params;
            return [
              {
                name: 'RSUD Tarakan',
                subtitle: 'Cideng, Gambir',
                address: 'RSUD Tarakan, Cideng, Gambir',
                latitude: -6.1715,
                longitude: 106.8104,
                distanceMeters: 420,
              },
            ];
          },
        }),
      );
      app.use(errorHandler);

      await new Promise((resolve) => {
        server = http.createServer(app);
        server.listen(0, '127.0.0.1', () => {
          baseUrl = `http://127.0.0.1:${server.address().port}`;
          resolve();
        });
      });
    });

    after(async () => {
      await new Promise((resolve) => server.close(resolve));
    });

    it('accepts 2-character queries and forwards coordinates', async () => {
      const res = await fetch(
        `${baseUrl}/api/v1/places/search?q=rs&lat=-6.17&lon=106.81`,
        { headers: { 'X-Client-Type': CLIENT_TYPES.CUSTOMER_APP } },
      );
      const body = await res.json();

      assert.equal(res.status, 200);
      assert.deepEqual(lastCall, { query: 'rs', latitude: -6.17, longitude: 106.81 });
      assert.equal(body.data.length, 1);
      assert.equal(body.data[0].distanceMeters, 420);
    });

    it('rejects 1-character queries with 422 validation error', async () => {
      const res = await fetch(`${baseUrl}/api/v1/places/search?q=a`, {
        headers: { 'X-Client-Type': CLIENT_TYPES.CUSTOMER_APP },
      });
      assert.equal(res.status, 422);
    });
  });
});
