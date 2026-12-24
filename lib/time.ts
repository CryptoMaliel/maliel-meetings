import { formatInTimeZone, fromZonedTime } from 'date-fns-tz';

export function localSlotToUtc(date: string, time: string, timezone: string) {
  // date: YYYY-MM-DD, time: HH:mm; returns canonical ISO UTC instant.
  return fromZonedTime(`${date}T${time}:00`, timezone).toISOString();
}
export function displayDualTime(iso: string, visitorTimezone: string) {
  return {
    local: formatInTimeZone(iso, visitorTimezone, 'EEE, d MMM yyyy · h:mm a zzz'),
    utc: formatInTimeZone(iso, 'UTC', 'EEE, d MMM yyyy · h:mm a \'UTC\''),
  };
}
