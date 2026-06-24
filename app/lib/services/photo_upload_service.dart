import 'dart:io';

import 'package:firebase_storage/firebase_storage.dart';

class PhotoUploadService {
  PhotoUploadService({FirebaseStorage? storage}) : _storage = storage ?? FirebaseStorage.instance;

  final FirebaseStorage _storage;

  /// Uploads to `appointments/{appointmentId}/{before|after}.jpg`, matching
  /// the path `storage.rules` authorizes for the barber and that appointment's client.
  Future<String> uploadAppointmentPhoto({
    required String appointmentId,
    required String label,
    required File file,
  }) async {
    final ref = _storage.ref('appointments/$appointmentId/$label.jpg');
    await ref.putFile(file);
    return ref.getDownloadURL();
  }
}
