import 'package:cloud_firestore/cloud_firestore.dart';

import '../models/shop_settings.dart';

class ShopSettingsRepository {
  ShopSettingsRepository({FirebaseFirestore? firestore}) : _firestore = firestore ?? FirebaseFirestore.instance;

  final FirebaseFirestore _firestore;

  DocumentReference<Map<String, dynamic>> get _doc => _firestore.collection('shopSettings').doc('main');

  Stream<ShopSettings> watch() {
    return _doc.snapshots().map(ShopSettings.fromDoc);
  }

  Future<ShopSettings> fetch() async {
    return ShopSettings.fromDoc(await _doc.get());
  }

  Future<void> updateWeeklyHours(Map<String, List<TimeRange>> weeklyHours) {
    return _doc.set({
      'weeklyHours': weeklyHours.map((day, ranges) => MapEntry(day, ranges.map((r) => r.toMap()).toList())),
    }, SetOptions(merge: true));
  }

  Future<void> updateBlockedSlots(List<BlockedSlot> blockedSlots) {
    return _doc.set({'blockedSlots': blockedSlots.map((b) => b.toMap()).toList()}, SetOptions(merge: true));
  }

  Future<void> updateLoyaltyEveryNVisits(int n) {
    return _doc.set({'loyaltyEveryNVisits': n}, SetOptions(merge: true));
  }
}
