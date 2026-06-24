import type { firestore } from 'firebase-admin';

export type AppointmentStatus = 'upcoming' | 'cancelled' | 'completed' | 'no_show';

export type WeekdayKey = 'sun' | 'mon' | 'tue' | 'wed' | 'thu' | 'fri' | 'sat';

export interface TimeRange {
  start: string; // "HH:mm"
  end: string; // "HH:mm"
}

export interface BlockedSlot {
  date: string; // "YYYY-MM-DD"
  start: string; // "HH:mm"
  end: string; // "HH:mm"
  reason?: string;
}

export interface ShopSettings {
  shopName: string;
  weeklyHours: Partial<Record<WeekdayKey, TimeRange[]>>;
  blockedSlots: BlockedSlot[];
  loyaltyEveryNVisits: number;
}

export interface ServiceDoc {
  name: string;
  durationMinutes: number;
  price?: number;
}

export interface AppointmentDoc {
  clientId: string;
  clientName: string;
  clientPhone: string;
  serviceId: string;
  date: string; // "YYYY-MM-DD"
  startTime: string; // "HH:mm"
  endTime: string; // "HH:mm"
  status: AppointmentStatus;
  reminderSent: boolean;
  photoUrls?: { before?: string; after?: string };
  createdAt: firestore.FieldValue | firestore.Timestamp;
}

export interface UserDoc {
  phone: string;
  name: string;
  role: 'client' | 'barber';
  visitCount: number;
  noShowCount: number;
  fcmTokens?: string[];
  createdAt: firestore.FieldValue | firestore.Timestamp;
}
