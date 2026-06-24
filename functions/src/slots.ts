import { ShopSettings, TimeRange, WeekdayKey } from './types';

const DAY_KEYS: WeekdayKey[] = ['sun', 'mon', 'tue', 'wed', 'thu', 'fri', 'sat'];

export function timeToMinutes(time: string): number {
  const [hours, minutes] = time.split(':').map(Number);
  return hours * 60 + minutes;
}

export function addMinutesToTime(time: string, minutesToAdd: number): string {
  const total = timeToMinutes(time) + minutesToAdd;
  const hours = Math.floor(total / 60) % 24;
  const minutes = total % 60;
  return `${String(hours).padStart(2, '0')}:${String(minutes).padStart(2, '0')}`;
}

export function dayKeyFor(dateStr: string): WeekdayKey {
  // Parsed as UTC midnight so the weekday doesn't shift with the server's local timezone.
  const date = new Date(`${dateStr}T00:00:00Z`);
  return DAY_KEYS[date.getUTCDay()];
}

function rangesOverlap(aStart: number, aEnd: number, bStart: number, bEnd: number): boolean {
  return aStart < bEnd && bStart < aEnd;
}

export function isWithinWorkingHours(
  shopSettings: ShopSettings,
  dateStr: string,
  startTime: string,
  endTime: string,
): boolean {
  const ranges: TimeRange[] = shopSettings.weeklyHours[dayKeyFor(dateStr)] ?? [];
  const start = timeToMinutes(startTime);
  const end = timeToMinutes(endTime);
  return ranges.some((r) => start >= timeToMinutes(r.start) && end <= timeToMinutes(r.end));
}

export function isBlocked(
  shopSettings: ShopSettings,
  dateStr: string,
  startTime: string,
  endTime: string,
): boolean {
  const start = timeToMinutes(startTime);
  const end = timeToMinutes(endTime);
  return (shopSettings.blockedSlots ?? []).some(
    (b) => b.date === dateStr && rangesOverlap(start, end, timeToMinutes(b.start), timeToMinutes(b.end)),
  );
}

export function overlapsExisting(
  existing: { date: string; startTime: string; endTime: string }[],
  dateStr: string,
  startTime: string,
  endTime: string,
): boolean {
  const start = timeToMinutes(startTime);
  const end = timeToMinutes(endTime);
  return existing.some(
    (a) => a.date === dateStr && rangesOverlap(start, end, timeToMinutes(a.startTime), timeToMinutes(a.endTime)),
  );
}
