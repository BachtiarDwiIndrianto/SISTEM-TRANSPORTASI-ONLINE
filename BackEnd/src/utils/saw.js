export function calculateSaw(alternatives, criteria) {
  if (!Array.isArray(alternatives) || alternatives.length === 0) return [];
  if (!Array.isArray(criteria) || criteria.length === 0) return [];
  if (alternatives.some((item) => criteria.some((criterion) => {
    const value = Number(item.values?.[criterion.key]);
    return !Number.isFinite(value);
  }))) return [];

  const maxima = Object.fromEntries(criteria.map((criterion) => [
    criterion.key,
    Math.max(...alternatives.map((item) => Number(item.values[criterion.key]))),
  ]));
  const minima = Object.fromEntries(criteria.map((criterion) => [
    criterion.key,
    Math.min(...alternatives.map((item) => Number(item.values[criterion.key]))),
  ]));

  return alternatives.map((item) => {
    let score = 0;
    const normalizedValues = {};
    const weightedValues = {};
    for (const criterion of criteria) {
      const value = Number(item.values[criterion.key]);
      const normalized = criterion.type === 'cost'
        ? (value === 0 ? (minima[criterion.key] === 0 ? 1 : 0) : minima[criterion.key] / value)
        : (maxima[criterion.key] === 0 ? 1 : value / maxima[criterion.key]);
      const weighted = normalized * Number(criterion.weight);
      normalizedValues[criterion.key] = Number(normalized.toFixed(4));
      weightedValues[criterion.key] = Number(weighted.toFixed(4));
      score += weighted;
    }
    return { ...item, normalizedValues, weightedValues, score };
  }).sort((left, right) => right.score - left.score || left.name.localeCompare(right.name, 'id'))
    .map((item, index) => ({ ...item, rank: index + 1 }));
}
