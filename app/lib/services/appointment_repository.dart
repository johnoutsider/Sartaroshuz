import 'package:cloud_firestore/cloud_firestore.dart';

import '../models/appointment.dart';

class AppointmentRepository {
  AppointmentRepository({FirebaseFirestore? firestore}) : _firestore = firestore ?? FirebaseFirestore.instance;

  final FirebaseFirestore _firestore;

  CollectionReference<Map<String, dynamic>> get _collection => _firestore.collection('appointments');

  Stream<List<Appointment>> watchUpcomingForClient(String clientId) {
    return _collection
        .where('clientId', isEqualTo: clientId)
        .where('status', isEqualTo: 'upcoming')
        .orderBy('date')
        .snapshots()
        .map((s) => s.docs.map(Appointment.fromDoc).toList());
  }

  Stream<List<Appointment>> watchHistoryForClient(String clientId) {
    return _collection
        .where('clientId', isEqualTo: clientId)
        .where('status', whereIn: ['completed', 'cancelled', 'no_show'])
        .orderBy('date', descending: true)
        .snapshots()
        .map((s) => s.docs.map(Appointment.fromDoc).toList());
  }

  /// All upcoming appointments shop-wide, soonest first — the barber's
  /// dashboard feed (today's bookings are simply the first ones in the list).
  Stream<List<Appointment>> watchAllUpcoming() {
    return _collection
        .where('status', isEqualTo: 'upcoming')
        .orderBy('date')
        .orderBy('startTime')
        .snapshots()
        .map((s) => s.docs.map(Appointment.fromDoc).toList());
  }

  Future<List<Appointment>> upcomingForDate(String date) async {
    final snap = await _collection.where('date', isEqualTo: date).where('status', isEqualTo: 'upcoming').get();
    return snap.docs.map(Appointment.fromDoc).toList();
  }

  Future<void> cancel(String appointmentId) {
    return _collection.doc(appointmentId).update({'status': 'cancelled'});
  }
}
