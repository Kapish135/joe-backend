export function isImmediateRequest(text) {
  return /\b(?:now|right\s+now|asap)\b/i.test(String(text || ''));
}

export function uniqueAllowedDetails(value) {
  const allowed = new Set(['business_details', 'email', 'time']);
  return Array.isArray(value) ? [...new Set(value.filter((item) => allowed.has(item)))] : [];
}

export function normaliseAvailabilitySlots(value) {
  if (!Array.isArray(value)) return [];
  return value
    .filter((slot) => slot && !Number.isNaN(Date.parse(slot.start_time)) && !Number.isNaN(Date.parse(slot.end_time)))
    .slice(0, 2);
}
