import 'package:cloud_firestore/cloud_firestore.dart';

class TimeRange {
  final String start; // "HH:mm"
  final String end; // "HH:mm"

  const TimeRange({required this.start, required this.end});

  factory TimeRange.fromMap(Map<String, dynamic> map) {
    return TimeRange(start: map['start'] as String, end: map['end'] as String);
  }

  Map<String, dynamic> toMap() => {'start': start, 'end': end};
}

class BlockedSlot {
  final String date; // "YYYY-MM-DD"
  final String start; // "HH:mm"
  final String end; // "HH:mm"
  final String? reason;

  const BlockedSlot({required this.date, required this.start, required this.end, this.reason});

  factory BlockedSlot.fromMap(Map<String, dynamic> map) {
    return BlockedSlot(
      date: map['date'] as String,
      start: map['start'] as String,
      end: map['end'] as String,
      reason: map['reason'] as String?,
    );
  }

  Map<String, dynamic> toMap() => {'date': date, 'start': start, 'end': end, if (reason != null) 'reason': reason};
}

/// Keys match JS `Date.getDay()` weekday naming used by the Cloud Functions side.
const List<String> weekdayKeys = ['sun', 'mon', 'tue', 'wed', 'thu', 'fri', 'sat'];

class ShopSettings {
  final String shopName;
  final Map<String, List<TimeRange>> weeklyHours;
  final List<BlockedSlot> blockedSlots;
  final int loyaltyEveryNVisits;

  const ShopSettings({
    required this.shopName,
    required this.weeklyHours,
    required this.blockedSlots,
    required this.loyaltyEveryNVisits,
  });

  factory ShopSettings.fromDoc(DocumentSnapshot<Map<String, dynamic>> doc) {
    final data = doc.data() ?? {};
    final rawHours = (data['weeklyHours'] as Map<String, dynamic>?) ?? {};
    final weeklyHours = <String, List<TimeRange>>{};
    for (final key in weekdayKeys) {
      final ranges = (rawHours[key] as List<dynamic>?) ?? [];
      weeklyHours[key] = ranges.map((r) => TimeRange.fromMap(r as Map<String, dynamic>)).toList();
    }
    final rawBlocked = (data['blockedSlots'] as List<dynamic>?) ?? [];
    return ShopSettings(
      shopName: data['shopName'] as String? ?? 'Sarthros',
      weeklyHours: weeklyHours,
      blockedSlots: rawBlocked.map((b) => BlockedSlot.fromMap(b as Map<String, dynamic>)).toList(),
      loyaltyEveryNVisits: data['loyaltyEveryNVisits'] as int? ?? 5,
    );
  }
}
