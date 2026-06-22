import 'package:cloud_firestore/cloud_firestore.dart';

enum AppointmentStatus { upcoming, cancelled, completed, noShow }

AppointmentStatus appointmentStatusFromString(String value) {
  switch (value) {
    case 'cancelled':
      return AppointmentStatus.cancelled;
    case 'completed':
      return AppointmentStatus.completed;
    case 'no_show':
      return AppointmentStatus.noShow;
    default:
      return AppointmentStatus.upcoming;
  }
}

String appointmentStatusToString(AppointmentStatus status) {
  switch (status) {
    case AppointmentStatus.cancelled:
      return 'cancelled';
    case AppointmentStatus.completed:
      return 'completed';
    case AppointmentStatus.noShow:
      return 'no_show';
    case AppointmentStatus.upcoming:
      return 'upcoming';
  }
}

class Appointment {
  final String id;
  final String clientId;
  final String clientName;
  final String clientPhone;
  final String serviceId;
  final String date; // "YYYY-MM-DD"
  final String startTime; // "HH:mm"
  final String endTime; // "HH:mm"
  final AppointmentStatus status;
  final String? photoBeforeUrl;
  final String? photoAfterUrl;

  const Appointment({
    required this.id,
    required this.clientId,
    required this.clientName,
    required this.clientPhone,
    required this.serviceId,
    required this.date,
    required this.startTime,
    required this.endTime,
    required this.status,
    this.photoBeforeUrl,
    this.photoAfterUrl,
  });

  factory Appointment.fromDoc(DocumentSnapshot<Map<String, dynamic>> doc) {
    final data = doc.data() ?? {};
    final photoUrls = data['photoUrls'] as Map<String, dynamic>?;
    return Appointment(
      id: doc.id,
      clientId: data['clientId'] as String? ?? '',
      clientName: data['clientName'] as String? ?? '',
      clientPhone: data['clientPhone'] as String? ?? '',
      serviceId: data['serviceId'] as String? ?? '',
      date: data['date'] as String? ?? '',
      startTime: data['startTime'] as String? ?? '',
      endTime: data['endTime'] as String? ?? '',
      status: appointmentStatusFromString(data['status'] as String? ?? 'upcoming'),
      photoBeforeUrl: photoUrls?['before'] as String?,
      photoAfterUrl: photoUrls?['after'] as String?,
    );
  }
}
