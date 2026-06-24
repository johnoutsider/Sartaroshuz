import { onSchedule } from 'firebase-functions/v2/scheduler';
import * as admin from 'firebase-admin';
import { AppointmentDoc } from './types';
import { sendPushToUser } from './notifications';

const SHOP_TIMEZONE = 'Asia/Tashkent';
const SHOP_UTC_OFFSET = '+05:00';
const RUN_INTERVAL_MINUTES = 10;
const REMINDER_LEAD_MINUTES = 60;

function appointmentStartAsDate(date: string, time: string): Date {
  return new Date(`${date}T${time}:00${SHOP_UTC_OFFSET}`);
}

function isoDateDaysFromNow(days: number): string {
  return new Date(Date.now() + days * 24 * 60 * 60_000).toISOString().slice(0, 10);
}

export const sendAppointmentReminders = onSchedule(
  { schedule: `every ${RUN_INTERVAL_MINUTES} minutes`, timeZone: SHOP_TIMEZONE },
  async () => {
    const now = new Date();
    const windowStart = new Date(now.getTime() + (REMINDER_LEAD_MINUTES - RUN_INTERVAL_MINUTES) * 60_000);
    const windowEnd = new Date(now.getTime() + REMINDER_LEAD_MINUTES * 60_000);

    // Appointments are stored per shop-local date, so a reminder window that
    // straddles midnight may fall on either today's or tomorrow's date.
    const candidateDates = [isoDateDaysFromNow(0), isoDateDaysFromNow(1)];

    const snap = await admin
      .firestore()
      .collection('appointments')
      .where('status', '==', 'upcoming')
      .where('reminderSent', '==', false)
      .where('date', 'in', candidateDates)
      .get();

    const due = snap.docs.filter((d) => {
      const appt = d.data() as AppointmentDoc;
      const start = appointmentStartAsDate(appt.date, appt.startTime);
      return start >= windowStart && start <= windowEnd;
    });

    await Promise.all(
      due.map(async (docSnap) => {
        const appt = docSnap.data() as AppointmentDoc;
        await sendPushToUser(appt.clientId, 'Sarthros', `Eslatma: navbatingiz ${appt.startTime}da boshlanadi.`);
        await docSnap.ref.update({ reminderSent: true });
      }),
    );
  },
);
