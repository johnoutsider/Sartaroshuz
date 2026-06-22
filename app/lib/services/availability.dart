import '../models/appointment.dart';
import '../models/shop_settings.dart';

int timeToMinutes(String time) {
  final parts = time.split(':');
  return int.parse(parts[0]) * 60 + int.parse(parts[1]);
}

String minutesToTime(int totalMinutes) {
  final hours = (totalMinutes ~/ 60) % 24;
  final minutes = totalMinutes % 60;
  return '${hours.toString().padLeft(2, '0')}:${minutes.toString().padLeft(2, '0')}';
}

String addMinutesToTime(String time, int minutesToAdd) {
  return minutesToTime(timeToMinutes(time) + minutesToAdd);
}

bool _rangesOverlap(int aStart, int aEnd, int bStart, int bEnd) => aStart < bEnd && bStart < aEnd;

String weekdayKeyFor(DateTime date) {
  const keys = ['mon', 'tue', 'wed', 'thu', 'fri', 'sat', 'sun'];
  return keys[date.weekday - 1]; // DateTime.weekday: Monday=1 ... Sunday=7
}

String formatDate(DateTime date) {
  return '${date.year.toString().padLeft(4, '0')}-${date.month.toString().padLeft(2, '0')}-${date.day.toString().padLeft(2, '0')}';
}

/// Candidate slot start times for [date], stepping every [stepMinutes],
/// excluding anything blocked or already booked. This is purely for showing
/// the client what looks open — `createAppointment` re-validates server-side
/// so a race between two clients can never double-book a slot.
List<String> availableSlotsForDate({
  required DateTime date,
  required ShopSettings shopSettings,
  required List<Appointment> existingUpcoming,
  required int serviceDurationMinutes,
  int stepMinutes = 15,
}) {
  final ranges = shopSettings.weeklyHours[weekdayKeyFor(date)] ?? [];
  final dateStr = formatDate(date);
  final blockedToday = shopSettings.blockedSlots.where((b) => b.date == dateStr);
  final bookedToday = existingUpcoming.where((a) => a.date == dateStr);

  final slots = <String>[];
  for (final range in ranges) {
    var cursor = timeToMinutes(range.start);
    final rangeEnd = timeToMinutes(range.end);
    while (cursor + serviceDurationMinutes <= rangeEnd) {
      final slotEnd = cursor + serviceDurationMinutes;
      final blocked = blockedToday.any(
        (b) => _rangesOverlap(cursor, slotEnd, timeToMinutes(b.start), timeToMinutes(b.end)),
      );
      final booked = bookedToday.any(
        (a) => _rangesOverlap(cursor, slotEnd, timeToMinutes(a.startTime), timeToMinutes(a.endTime)),
      );
      if (!blocked && !booked) {
        slots.add(minutesToTime(cursor));
      }
      cursor += stepMinutes;
    }
  }
  return slots;
}
