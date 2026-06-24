import { onCall, HttpsError } from 'firebase-functions/v2/https';
import * as admin from 'firebase-admin';
import { AppointmentDoc, ServiceDoc, ShopSettings, UserDoc } from './types';
import { addMinutesToTime, isBlocked, isWithinWorkingHours, overlapsExisting } from './slots';
import { sendPushToUser } from './notifications';

function db() {
  return admin.firestore();
}

async function loadShopSettings(): Promise<ShopSettings> {
  const snap = await db().doc('shopSettings/main').get();
  if (!snap.exists) {
    throw new HttpsError('failed-precondition', 'Doʼkon sozlamalari hali kiritilmagan.');
  }
  return snap.data() as ShopSettings;
}

async function loadUpcomingAppointmentsForDate(date: string): Promise<(AppointmentDoc & { id: string })[]> {
  const snap = await db().collection('appointments').where('date', '==', date).where('status', '==', 'upcoming').get();
  return snap.docs.map((d) => ({ id: d.id, ...(d.data() as AppointmentDoc) }));
}

async function assertSlotIsBookable(date: string, startTime: string, endTime: string, excludeAppointmentId?: string) {
  const shopSettings = await loadShopSettings();
  if (!isWithinWorkingHours(shopSettings, date, startTime, endTime)) {
    throw new HttpsError('failed-precondition', 'Tanlangan vaqt ish vaqtidan tashqarida.');
  }
  if (isBlocked(shopSettings, date, startTime, endTime)) {
    throw new HttpsError('failed-precondition', 'Tanlangan vaqt usta tomonidan band qilingan.');
  }
  const existing = (await loadUpcomingAppointmentsForDate(date)).filter((a) => a.id !== excludeAppointmentId);
  if (overlapsExisting(existing, date, startTime, endTime)) {
    throw new HttpsError('already-exists', 'Bu vaqtga allaqachon yozilingan.');
  }
}

/**
 * Re-reads conflicting appointments inside the transaction so two clients
 * racing for the same slot can't both succeed — Firestore retries the
 * transaction if any document in this query changes before commit.
 */
async function assertNoConflictInTransaction(
  tx: admin.firestore.Transaction,
  date: string,
  startTime: string,
  endTime: string,
  excludeAppointmentId?: string,
) {
  const snap = await tx.get(db().collection('appointments').where('date', '==', date).where('status', '==', 'upcoming'));
  const conflicts = snap.docs.filter((d) => d.id !== excludeAppointmentId).map((d) => d.data() as AppointmentDoc);
  if (overlapsExisting(conflicts, date, startTime, endTime)) {
    throw new HttpsError('already-exists', 'Bu vaqtga allaqachon yozilingan.');
  }
}

interface CreateAppointmentInput {
  serviceId: string;
  date: string;
  startTime: string;
}

export const createAppointment = onCall<CreateAppointmentInput>(async (request) => {
  const uid = request.auth?.uid;
  if (!uid) throw new HttpsError('unauthenticated', 'Tizimga kiring.');

  const { serviceId, date, startTime } = request.data;
  if (!serviceId || !date || !startTime) {
    throw new HttpsError('invalid-argument', 'serviceId, date va startTime talab qilinadi.');
  }

  const [userSnap, serviceSnap] = await Promise.all([db().doc(`users/${uid}`).get(), db().doc(`services/${serviceId}`).get()]);
  if (!userSnap.exists) throw new HttpsError('not-found', 'Foydalanuvchi topilmadi.');
  if (!serviceSnap.exists) throw new HttpsError('not-found', 'Xizmat topilmadi.');

  const user = userSnap.data() as UserDoc;
  const service = serviceSnap.data() as ServiceDoc;
  const endTime = addMinutesToTime(startTime, service.durationMinutes);

  await assertSlotIsBookable(date, startTime, endTime);

  const appointmentRef = db().collection('appointments').doc();
  await db().runTransaction(async (tx) => {
    await assertNoConflictInTransaction(tx, date, startTime, endTime);
    const appointment: AppointmentDoc = {
      clientId: uid,
      clientName: user.name,
      clientPhone: user.phone,
      serviceId,
      date,
      startTime,
      endTime,
      status: 'upcoming',
      reminderSent: false,
      createdAt: admin.firestore.FieldValue.serverTimestamp(),
    };
    tx.set(appointmentRef, appointment);
  });

  await sendPushToUser(uid, 'Sarthros', `Tashrifingiz tasdiqlandi: ${date} ${startTime}`);

  return { appointmentId: appointmentRef.id };
});

interface RescheduleAppointmentInput {
  appointmentId: string;
  date: string;
  startTime: string;
}

export const rescheduleAppointment = onCall<RescheduleAppointmentInput>(async (request) => {
  const uid = request.auth?.uid;
  if (!uid) throw new HttpsError('unauthenticated', 'Tizimga kiring.');

  const { appointmentId, date, startTime } = request.data;
  if (!appointmentId || !date || !startTime) {
    throw new HttpsError('invalid-argument', 'appointmentId, date va startTime talab qilinadi.');
  }

  const apptRef = db().doc(`appointments/${appointmentId}`);
  const apptSnap = await apptRef.get();
  if (!apptSnap.exists) throw new HttpsError('not-found', 'Tashrif topilmadi.');
  const appt = apptSnap.data() as AppointmentDoc;
  if (appt.clientId !== uid) throw new HttpsError('permission-denied', 'Bu sizning tashrifingiz emas.');
  if (appt.status !== 'upcoming') {
    throw new HttpsError('failed-precondition', 'Faqat rejalashtirilgan tashrifni koʻchirish mumkin.');
  }

  const serviceSnap = await db().doc(`services/${appt.serviceId}`).get();
  const service = serviceSnap.data() as ServiceDoc;
  const endTime = addMinutesToTime(startTime, service.durationMinutes);

  await assertSlotIsBookable(date, startTime, endTime, appointmentId);

  await db().runTransaction(async (tx) => {
    await assertNoConflictInTransaction(tx, date, startTime, endTime, appointmentId);
    tx.update(apptRef, { date, startTime, endTime, reminderSent: false });
  });

  await sendPushToUser(uid, 'Sarthros', `Tashrifingiz koʻchirildi: ${date} ${startTime}`);

  return { ok: true };
});

async function assertIsBarber(uid: string) {
  const snap = await db().doc(`users/${uid}`).get();
  const user = snap.data() as UserDoc | undefined;
  if (!user || user.role !== 'barber') {
    throw new HttpsError('permission-denied', 'Bu amal faqat usta uchun.');
  }
}

interface MarkCompletedInput {
  appointmentId: string;
  photoUrls?: { before?: string; after?: string };
}

export const markAppointmentCompleted = onCall<MarkCompletedInput>(async (request) => {
  const uid = request.auth?.uid;
  if (!uid) throw new HttpsError('unauthenticated', 'Tizimga kiring.');
  await assertIsBarber(uid);

  const { appointmentId, photoUrls } = request.data;
  if (!appointmentId) throw new HttpsError('invalid-argument', 'appointmentId talab qilinadi.');

  const apptRef = db().doc(`appointments/${appointmentId}`);
  const apptSnap = await apptRef.get();
  if (!apptSnap.exists) throw new HttpsError('not-found', 'Tashrif topilmadi.');
  const appt = apptSnap.data() as AppointmentDoc;

  await db().runTransaction(async (tx) => {
    tx.update(apptRef, { status: 'completed', ...(photoUrls ? { photoUrls } : {}) });
    tx.update(db().doc(`users/${appt.clientId}`), { visitCount: admin.firestore.FieldValue.increment(1) });
  });

  return { ok: true };
});

interface MarkNoShowInput {
  appointmentId: string;
}

export const markAppointmentNoShow = onCall<MarkNoShowInput>(async (request) => {
  const uid = request.auth?.uid;
  if (!uid) throw new HttpsError('unauthenticated', 'Tizimga kiring.');
  await assertIsBarber(uid);

  const { appointmentId } = request.data;
  if (!appointmentId) throw new HttpsError('invalid-argument', 'appointmentId talab qilinadi.');

  const apptRef = db().doc(`appointments/${appointmentId}`);
  const apptSnap = await apptRef.get();
  if (!apptSnap.exists) throw new HttpsError('not-found', 'Tashrif topilmadi.');
  const appt = apptSnap.data() as AppointmentDoc;

  await db().runTransaction(async (tx) => {
    tx.update(apptRef, { status: 'no_show' });
    tx.update(db().doc(`users/${appt.clientId}`), { noShowCount: admin.firestore.FieldValue.increment(1) });
  });

  return { ok: true };
});
