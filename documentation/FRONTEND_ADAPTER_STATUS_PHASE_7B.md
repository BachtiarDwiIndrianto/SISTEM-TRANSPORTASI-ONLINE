# Frontend Adapter Status: Phase 7B

**Project:** OJEK ONLINE
**Date:** 13 December 2026
**Status:** Status record only. No frontend was connected to the backend in Phase 7B.
**Scope:** Customer, Driver, Admin, and Manager clients in the current repository.

---

## 1. Purpose

This document records how each client currently obtains data, so that later backend work does not assume a connection that does not exist. It is not a UI specification and not an approval to connect any client.

---

## 2. Status matrix

| Client | Stack | Current data source | Backend connection | Status |
|---|---|---|---|---|
| Customer (`FrontEnd/pelanggan`) | Flutter | Local demo repositories and dummy models | None | Local demo only |
| Driver (`FrontEnd/driver`) | Flutter | Local controller state and demo offer fixtures | None | Local demo only |
| Admin (`FrontEnd/Admin`) | React and Vite | Local fixtures in `src/demo/adminDemoFixtures.js` | None | Local fixture demo only |
| Manager (`FrontEnd/Manager`) | React and Vite | No operational data; API client is disabled | None | API disabled in demo |

---

## 3. Customer client

- Demo repositories provide authentication, home, food, delivery, and other local state.
- Demo authentication is a local mock. It is not login, OTP, session, or token integration.
- `API_BASE_URL` is configurable through Dart environment values, but no HTTP client dependency or live call was found in the current source tree.
- The UI labels simulated flows and dummy data where those flows are presented.
- No customer data is sent to the backend.

---

## 4. Driver client

- The driver controller seeds local offer fixtures.
- Order offers, trip states, and history use local state.
- `API_BASE_URL` is configurable through Dart environment values, but no HTTP client dependency or live call was found in the current source tree.
- The UI states that offers and matching are local fixtures, not real customers or server matching.
- No driver data is sent to the backend.

---

## 5. Admin client

- Admin pages read from local fixture modules under `src/demo`.
- Fixtures carry DEMO labels and state that no authentication, operational data, or network connection exists.
- No `fetch`, `axios`, or other live API call was found in the current Admin source.
- Admin login is a demo surface, not a real authentication flow.
- No admin action changes server state.

---

## 6. Manager client

- `FrontEnd/Manager/src/api/client.js` exports `MANAGER_API_STATUS = 'DISABLED_IN_DEMO'`.
- `apiRequest()` throws because backend requests are not available in Manager demo mode.
- Manager pages do not display operational KPI, revenue, driver performance, or customer analytics values.
- Absence of data is not presented as a zero or as a business result.
- CSV export is not implemented in Phase 7B.

---

## 7. Contract expectations for a future adapter

If a future phase connects a client, the adapter must:

- use the `/api/v1` prefix;
- preserve the success envelope `{ data, meta: { requestId } }`;
- preserve the error envelope `{ error: { code, message, details }, requestId }`;
- send and surface `X-Request-Id`;
- treat `501` and `422` gated responses as product gates, not transient failures;
- avoid storing tokens or personal data in insecure local storage;
- avoid logging query strings, tokens, OTP values, or personal data;
- distinguish live data, synthetic data, and simulated features honestly;
- keep Manager read-only and CSV policy compliant.

---

## 8. Blockers before any connection

Frontend connection remains blocked by:

- database and migration decisions TD-16 and TD-17;
- identity, OTP, session, role, and permission decisions TD-08, TD-09, TD-26, and TD-29;
- domain gates for pricing, matching, trip state, cash confirmation, commission, complaints, support, and reporting;
- QRIS, E-Wallet, and gateway approval and provider selection;
- file storage and private document access decisions;
- synthetic data policy confirmation;
- API contract finalization.

---

## 9. Phase 7B boundary

Phase 7B made no FrontEnd change. No client was pointed at the backend. No demo repository was replaced with a live adapter. No authentication, payment, map, push, OTP, or GPS integration was activated.
