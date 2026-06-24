import 'package:cloud_firestore/cloud_firestore.dart';

enum UserRole { client, barber }

UserRole userRoleFromString(String value) {
  return value == 'barber' ? UserRole.barber : UserRole.client;
}

class AppUser {
  final String uid;
  final String phone;
  final String name;
  final UserRole role;
  final int visitCount;
  final int noShowCount;

  const AppUser({
    required this.uid,
    required this.phone,
    required this.name,
    required this.role,
    this.visitCount = 0,
    this.noShowCount = 0,
  });

  bool get isBarber => role == UserRole.barber;

  factory AppUser.fromDoc(DocumentSnapshot<Map<String, dynamic>> doc) {
    final data = doc.data() ?? {};
    return AppUser(
      uid: doc.id,
      phone: data['phone'] as String? ?? '',
      name: data['name'] as String? ?? '',
      role: userRoleFromString(data['role'] as String? ?? 'client'),
      visitCount: data['visitCount'] as int? ?? 0,
      noShowCount: data['noShowCount'] as int? ?? 0,
    );
  }
}
