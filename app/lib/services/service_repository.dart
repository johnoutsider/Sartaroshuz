import 'package:cloud_firestore/cloud_firestore.dart';

import '../models/service.dart';

class ServiceRepository {
  ServiceRepository({FirebaseFirestore? firestore}) : _firestore = firestore ?? FirebaseFirestore.instance;

  final FirebaseFirestore _firestore;

  CollectionReference<Map<String, dynamic>> get _collection => _firestore.collection('services');

  Stream<List<BarberService>> watchAll() {
    return _collection.orderBy('name').snapshots().map((s) => s.docs.map(BarberService.fromDoc).toList());
  }

  Future<BarberService?> fetch(String id) async {
    final doc = await _collection.doc(id).get();
    return doc.exists ? BarberService.fromDoc(doc) : null;
  }

  Future<void> upsert(BarberService service) {
    if (service.id.isEmpty) {
      return _collection.add(service.toMap());
    }
    return _collection.doc(service.id).set(service.toMap());
  }

  Future<void> delete(String id) => _collection.doc(id).delete();
}
