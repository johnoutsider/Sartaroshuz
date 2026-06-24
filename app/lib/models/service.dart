import 'package:cloud_firestore/cloud_firestore.dart';

class BarberService {
  final String id;
  final String name;
  final int durationMinutes;
  final num? price;

  const BarberService({
    required this.id,
    required this.name,
    required this.durationMinutes,
    this.price,
  });

  factory BarberService.fromDoc(DocumentSnapshot<Map<String, dynamic>> doc) {
    final data = doc.data() ?? {};
    return BarberService(
      id: doc.id,
      name: data['name'] as String? ?? '',
      durationMinutes: data['durationMinutes'] as int? ?? 30,
      price: data['price'] as num?,
    );
  }

  Map<String, dynamic> toMap() => {
        'name': name,
        'durationMinutes': durationMinutes,
        if (price != null) 'price': price,
      };
}
