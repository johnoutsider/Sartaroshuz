import 'package:cloud_functions/cloud_functions.dart';

class FunctionsService {
  FunctionsService({FirebaseFunctions? functions}) : _functions = functions ?? FirebaseFunctions.instance;

  final FirebaseFunctions _functions;

  Future<String> createAppointment({
    required String serviceId,
    required String date,
    required String startTime,
  }) async {
    final result = await _functions.httpsCallable('createAppointment').call({
      'serviceId': serviceId,
      'date': date,
      'startTime': startTime,
    });
    final data = result.data as Map<dynamic, dynamic>;
    return data['appointmentId'] as String;
  }

  Future<void> rescheduleAppointment({
    required String appointmentId,
    required String date,
    required String startTime,
  }) {
    return _functions.httpsCallable('rescheduleAppointment').call({
      'appointmentId': appointmentId,
      'date': date,
      'startTime': startTime,
    });
  }

  Future<void> markAppointmentCompleted({
    required String appointmentId,
    String? photoBeforeUrl,
    String? photoAfterUrl,
  }) {
    return _functions.httpsCallable('markAppointmentCompleted').call({
      'appointmentId': appointmentId,
      if (photoBeforeUrl != null || photoAfterUrl != null)
        'photoUrls': {
          if (photoBeforeUrl != null) 'before': photoBeforeUrl,
          if (photoAfterUrl != null) 'after': photoAfterUrl,
        },
    });
  }

  Future<void> markAppointmentNoShow({required String appointmentId}) {
    return _functions.httpsCallable('markAppointmentNoShow').call({'appointmentId': appointmentId});
  }
}
