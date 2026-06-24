import 'package:cloud_firestore/cloud_firestore.dart';

import '../models/app_user.dart';

/// Reads the barber's client list straight from `users` rather than
/// aggregating `appointments` — `visitCount`/`noShowCount` are already kept
/// accurate there by the Cloud Functions that mark appointments completed/no-show.
class ClientRepository {
  ClientRepository({FirebaseFirestore? firestore}) : _firestore = firestore ?? FirebaseFirestore.instance;

  final FirebaseFirestore _firestore;

  Stream<List<AppUser>> watchAllClients() {
    return _firestore
        .collection('users')
        .where('role', isEqualTo: 'client')
        .orderBy('name')
        .snapshots()
        .map((s) => s.docs.map(AppUser.fromDoc).toList());
  }
}
