# Sarthros — Barbershop Booking App (Planning)

## Context

The user wants to build **Sarthros** ("Sartarosh" = barber, in Uzbek), an app to help a single barbershop owner organize their clients and let clients book appointments. The single most important constraint stated by the user: the client-facing experience must be as easy as possible to use. The plan below reflects decisions made together during an interview (recorded here, not re-litigated):

| Decision | Choice |
|---|---|
| Platform | **Flutter** — single codebase for iOS + Android |
| Backend | Firebase (Auth, Firestore, Storage, Cloud Messaging, Cloud Functions) |
| Shop scope | Single barbershop, single barber (the owner) |
| Booking model | Time-slot calendar booking |
| Barber access | Same app, logs in as "barber mode" instead of a separate app |
| Client auth | Phone number + SMS OTP (Firebase Phone Auth) — simplest reliable option for v1 |
| Payments | Cash/card in person — no in-app payment for v1 |
| Language | Uzbek (Latin script) as default, built with i18n structure so Russian can be added without rework |
| "See results" | Booking/queue status — confirmation + history, not a photo gallery |
| Notifications | Push: booking confirmation + reminder before appointment |
| Cancel/reschedule | Client can self-serve cancel/reschedule a booking |
| Availability | Barber sets a recurring weekly schedule + can block off specific dates/times |
| Client info shown to barber | Name + phone number, visit count, no-show count |
| No-show tracking | Barber can mark a past appointment as "no-show" |
| Loyalty | Simple visit-count-based reward (e.g. every Nth visit flagged as discount-eligible) |
| Photo history | Barber can attach before/after photos to a completed appointment; client sees them in their history |

Revision note: platform was changed from two separate native apps (Swift + Kotlin) to Flutter. Reasoning: Sarthros has no requirement that needs raw native performance (no heavy graphics/AR/camera processing) — it's booking, calendars, lists, and push notifications, which Flutter + FlutterFire handle well. One codebase instead of two cuts implementation and long-term maintenance roughly in half.

Future enhancement (not in v1 scope, but worth tracking): Telegram login and/or Telegram-based reminders, to reduce SMS OTP costs in Uzbekistan. Revisit once the SMS provider cost is known after launch.

## Architecture

**Repo layout** (single Flutter app, plus backend functions):
```
/app         — Flutter app (single codebase → builds to iOS + Android), FlutterFire plugins
  /lib/l10n  — Uzbek .arb translation file now; structure ready for ru.arb later
/functions   — Firebase Cloud Functions (TypeScript) for push notifications & reminders
firebase.json, firestore.rules, firestore.indexes.json, storage.rules
```

**Firebase services used:**
- **Firebase Auth** — Phone number + SMS OTP sign-in for both clients and the barber (same flow; role is determined by data, not auth method).
- **Firestore** — primary data store.
- **Firebase Storage** — stores before/after photos for the photo-history feature.
- **Cloud Functions** — triggered logic that can't safely live on-device (sending push on booking, scheduled reminders, preventing double-booked slots).
- **Cloud Messaging (FCM)** — push notifications to iOS/Android.
- **Cloud Scheduler** (via a scheduled Cloud Function) — polls for upcoming appointments and fires reminder pushes.

**Data model (Firestore):**
- `users/{uid}` — `{ phone, name, role: "client" | "barber", visitCount, noShowCount, fcmTokens: string[], createdAt }`. The barber's phone number is the one manually flagged `role: "barber"` (single-owner shop, no need for a role-management UI in v1). `fcmTokens` holds this device's push token(s), written by the client app on login.
- `shopSettings/main` — `{ shopName, weeklyHours: { mon: [{start,end}], tue: [...], ... }, blockedSlots: [{date, start, end, reason}], loyaltyEveryNVisits: number }`
- `services/{id}` — `{ name, durationMinutes, price? }` (price is informational only since payment is in-person)
- `appointments/{id}` — `{ clientId, clientName, clientPhone, serviceId, date, startTime, endTime, status: "upcoming" | "cancelled" | "completed" | "no_show", reminderSent: bool, photoUrls: { before?: string, after?: string }, createdAt }`

Loyalty is computed, not stored as its own complex system: `visitCount` increments whenever an appointment is marked `completed`; the client UI shows progress toward the next reward (e.g. "3/5 — keyingi tashrifda chegirma!") based on `loyaltyEveryNVisits`. No-show is simply another terminal status the barber sets, which increments `noShowCount` for that client.

**Slot availability** is computed from `shopSettings.weeklyHours` minus existing `appointments` (status `upcoming`) and `blockedSlots` for the chosen date. Double-booking is guarded server-side in a Cloud Function (Firestore transaction) so two clients can't grab the same slot from a race condition — this can't be safely enforced from two independent native clients alone.

**Security rules (Firestore):** clients can read/write only their own `appointments` (create + cancel/reschedule their own, read their own history); the barber role has read/write across all appointments, `shopSettings`, and `services`. No client can read another client's data.

## Screens / Features

**Client side:**
1. Phone number entry → SMS OTP verification → name entry on first login
2. Home — shows next upcoming appointment status prominently, loyalty progress (e.g. "3/5 tashrif"), + "Book appointment" CTA
3. Book appointment — pick service → pick date → pick an open time slot → confirm
4. My bookings — upcoming (with cancel/reschedule action) + past history list, each past visit shows before/after photos if the barber added them
5. Push notification handling — permission prompt, confirmation on booking, reminder before appointment

**Barber side (same app, recognized via `role: "barber"` after login):**
1. Dashboard — today's and upcoming appointments (client name + phone per booking); after the appointment time passes, barber marks it **completed** or **no-show**
2. Schedule settings — edit weekly working hours, block off specific dates/times (day off, breaks)
3. Services management — add/edit service name + duration (+ optional price, informational)
4. Client list — derived from appointment history (name, phone, visit count, no-show count) so the barber has a simple running record of who their clients are, directly addressing the "organize their clients" goal
5. Appointment detail — when marking an appointment completed, barber can optionally attach before/after photos (uploaded to Firebase Storage)
6. Loyalty settings — barber sets `loyaltyEveryNVisits` (e.g. every 5th visit is discount-eligible)

## Build order (suggested phases)

1. **Firebase project setup** — Auth (Phone provider), Firestore, Storage, security rules, Cloud Functions scaffold.
2. **Shared backend logic** — Cloud Functions for: create-appointment (with double-booking guard), cancel/reschedule, mark-completed/no-show (updates `visitCount`/`noShowCount`), scheduled reminder sender.
3. **Flutter app — client flow** — auth, booking, my bookings/history, loyalty progress, photo viewing.
4. **Flutter app — barber flow** — dashboard, schedule settings, services, client list, photo upload, loyalty settings.
5. **Localization pass** — extract all UI strings into the Uzbek `.arb` file via Flutter's `intl` tooling now, even though Russian isn't translated yet, so adding `ru.arb` later is a translation task, not a refactor.
6. **Polish** — push notification permissions/UX, empty states.

## Verification

- Cloud Functions: unit-test the double-booking guard and reminder query logic (e.g. via Firebase emulator suite) before wiring up the app.
- End-to-end manual test on both Android and iOS builds from the single Flutter codebase: sign up as a client via phone/OTP → book a slot → receive confirmation push → receive reminder push → cancel/reschedule → confirm slot reopens for other clients.
- Barber flow: log in as the barber's phone number → set weekly hours → block a date → confirm blocked slots disappear from client-side availability → see new bookings appear on the dashboard in real time (Firestore listener) → mark a past appointment completed with a photo, and another as no-show → confirm `visitCount`/`noShowCount` update on the client record and loyalty progress reflects it.
- Security rules: test with the Firestore/Storage emulator that a client cannot read/write another client's appointments or photos, and that a non-barber account is rejected from writing `shopSettings`/`services`.
