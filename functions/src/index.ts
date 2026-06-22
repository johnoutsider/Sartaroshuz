import * as admin from 'firebase-admin';

admin.initializeApp();

export { createAppointment, rescheduleAppointment, markAppointmentCompleted, markAppointmentNoShow } from './appointments';
export { sendAppointmentReminders } from './reminders';
