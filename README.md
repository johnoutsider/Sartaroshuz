# Sarthros

Booking app for a single barbershop: clients book time-slot appointments and track their booking status, loyalty progress, and visit history; the barber manages schedule, services, and clients from the same app.

See [docs/PLAN.md](docs/PLAN.md) for the full product/architecture plan.

## Repo layout

```
/app         — Flutter app (single codebase → iOS + Android)
/functions   — Firebase Cloud Functions (TypeScript): booking logic, reminders
firebase.json, firestore.rules, firestore.indexes.json, storage.rules — Firebase project config
```

## Stack

Flutter + FlutterFire on a Firebase backend: Auth (Phone/SMS OTP), Firestore, Storage (before/after photos), Cloud Functions, Cloud Messaging.

## Getting started

### Backend (`/functions`)
```
cd functions
npm install
npm run build
```
Requires a Firebase project (`firebase use --add`) with Auth (Phone provider), Firestore, and Storage enabled.

### App (`/app`)
Requires the Flutter SDK (not available in this sandbox). On a machine with Flutter installed:
```
cd app
flutter pub get
flutterfire configure   # generates lib/firebase_options.dart for your Firebase project
flutter run
```
