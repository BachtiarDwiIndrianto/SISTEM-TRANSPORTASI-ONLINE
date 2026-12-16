const TONE_CLASS = {
  neutral: 'badge-neutral',
  info: 'badge-info',
  success: 'badge-success',
  warning: 'badge-warning',
  error: 'badge-error',
};

const TONE_PREFIX = {
  neutral: '[Info]',
  info: '[Baca]',
  success: '[Siap]',
  warning: '[Tertahan]',
  error: '[Gagal]',
};

export function StatusBadge({ label, tone = 'neutral', prefix }) {
  const badgeClass = TONE_CLASS[tone] || TONE_CLASS.neutral;
  const marker = prefix ?? TONE_PREFIX[tone] ?? TONE_PREFIX.neutral;

  return (
    <span className={`badge ${badgeClass}`}>
      <span aria-hidden="true">{marker}</span>
      <span>{label}</span>
    </span>
  );
}
