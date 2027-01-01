// Approved customer fares, transcribed from TARIFF_PROPOSAL.md.
// Route distance must come from the configured routing provider before quoting.
export const ACTIVE_TARIFFS = Object.freeze({
  OJEK: Object.freeze({
    currency: 'IDR',
    baseFare: 10_800,
    includedDistanceKm: 4,
    perKmFare: 2_700,
    minimumFare: 10_800,
    roundingIncrement: 500,
  }),
  MOBIL: Object.freeze({
    currency: 'IDR',
    baseFare: 15_000,
    includedDistanceKm: 3,
    perKmFare: 5_000,
    minimumFare: 15_000,
    roundingIncrement: 500,
  }),
});

export function calculateFare(serviceCode, routeDistanceKm, tariffOverrides = ACTIVE_TARIFFS) {
  const tariff = tariffOverrides[serviceCode] ?? (tariffOverrides.baseFare !== undefined ? tariffOverrides : undefined);
  if (!tariff) throw new RangeError(`No active tariff for service ${serviceCode}.`);
  if (!Number.isFinite(routeDistanceKm) || routeDistanceKm <= 0) {
    throw new RangeError('Route distance must be a positive finite number.');
  }

  const distanceFare = Math.max(0, routeDistanceKm - tariff.includedDistanceKm) * tariff.perKmFare;
  const unroundedFare = Math.max(tariff.minimumFare, tariff.baseFare + distanceFare);
  const totalFare = Math.ceil(unroundedFare / tariff.roundingIncrement) * tariff.roundingIncrement;

  return {
    currency: tariff.currency,
    serviceCode,
    routeDistanceKm,
    baseFare: tariff.baseFare,
    includedDistanceKm: tariff.includedDistanceKm,
    perKmFare: tariff.perKmFare,
    distanceFare: Math.round(distanceFare),
    minimumFare: tariff.minimumFare,
    roundingIncrement: tariff.roundingIncrement,
    totalFare,
    tariffVersion: 'TARIFF_PROPOSAL.md',
  };
}
