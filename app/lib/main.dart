import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'package:flutter_gen/gen_l10n/app_localizations.dart';
import 'package:provider/provider.dart';

import 'firebase_options.dart';
import 'models/app_user.dart';
import 'screens/auth/name_entry_screen.dart';
import 'screens/auth/phone_entry_screen.dart';
import 'screens/barber/barber_shell.dart';
import 'screens/client/client_shell.dart';
import 'services/appointment_repository.dart';
import 'services/auth_service.dart';
import 'services/client_repository.dart';
import 'services/functions_service.dart';
import 'services/photo_upload_service.dart';
import 'services/push_notification_service.dart';
import 'services/service_repository.dart';
import 'services/shop_settings_repository.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);
  runApp(const SarthrosApp());
}

class SarthrosApp extends StatelessWidget {
  const SarthrosApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        Provider(create: (_) => AuthService()),
        Provider(create: (_) => AppointmentRepository()),
        Provider(create: (_) => ServiceRepository()),
        Provider(create: (_) => ShopSettingsRepository()),
        Provider(create: (_) => ClientRepository()),
        Provider(create: (_) => FunctionsService()),
        Provider(create: (_) => PhotoUploadService()),
        Provider(create: (_) => PushNotificationService()),
      ],
      child: MaterialApp(
        title: 'Sarthros',
        debugShowCheckedModeBanner: false,
        theme: ThemeData(colorSchemeSeed: Colors.indigo, useMaterial3: true),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        locale: const Locale('uz'),
        home: const AuthGate(),
      ),
    );
  }
}

/// Routes between auth, first-time name entry, and the client/barber shells
/// based on Firebase Auth state plus the user's Firestore profile doc.
class AuthGate extends StatelessWidget {
  const AuthGate({super.key});

  @override
  Widget build(BuildContext context) {
    final authService = context.read<AuthService>();
    return StreamBuilder(
      stream: authService.authStateChanges,
      builder: (context, authSnapshot) {
        if (authSnapshot.connectionState == ConnectionState.waiting) {
          return const _LoadingScreen();
        }
        final user = authSnapshot.data;
        if (user == null) {
          return const PhoneEntryScreen();
        }
        return StreamBuilder<AppUser?>(
          stream: authService.watchUserProfile(user.uid),
          builder: (context, profileSnapshot) {
            if (profileSnapshot.connectionState == ConnectionState.waiting) {
              return const _LoadingScreen();
            }
            final profile = profileSnapshot.data;
            if (profile == null) {
              return NameEntryScreen(uid: user.uid, phone: user.phoneNumber ?? '');
            }
            context.read<PushNotificationService>().registerForUser(profile.uid);
            return profile.isBarber ? const BarberShell() : const ClientShell();
          },
        );
      },
    );
  }
}

class _LoadingScreen extends StatelessWidget {
  const _LoadingScreen();

  @override
  Widget build(BuildContext context) {
    return const Scaffold(body: Center(child: CircularProgressIndicator()));
  }
}
