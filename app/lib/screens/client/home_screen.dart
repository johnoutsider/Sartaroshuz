import 'package:flutter/material.dart';
import 'package:flutter_gen/gen_l10n/app_localizations.dart';
import 'package:provider/provider.dart';

import '../../models/app_user.dart';
import '../../models/appointment.dart';
import '../../services/appointment_repository.dart';
import '../../services/auth_service.dart';
import '../../services/shop_settings_repository.dart';
import 'book_appointment_screen.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final uid = context.read<AuthService>().currentUser!.uid;

    return Scaffold(
      appBar: AppBar(title: Text(l10n.appTitle)),
      body: StreamBuilder<AppUser?>(
        stream: context.read<AuthService>().watchUserProfile(uid),
        builder: (context, userSnap) {
          final profile = userSnap.data;
          return StreamBuilder<List<Appointment>>(
            stream: context.read<AppointmentRepository>().watchUpcomingForClient(uid),
            builder: (context, apptSnap) {
              final upcoming = apptSnap.data ?? const <Appointment>[];
              return ListView(
                padding: const EdgeInsets.all(16),
                children: [
                  Text(l10n.homeUpcomingTitle, style: Theme.of(context).textTheme.titleMedium),
                  const SizedBox(height: 8),
                  if (upcoming.isEmpty)
                    Text(l10n.homeNoUpcoming)
                  else
                    Card(
                      child: ListTile(
                        leading: const Icon(Icons.event),
                        title: Text(upcoming.first.date),
                        subtitle: Text('${upcoming.first.startTime} - ${upcoming.first.endTime}'),
                      ),
                    ),
                  const SizedBox(height: 24),
                  if (profile != null) _LoyaltyCard(profile: profile),
                  const SizedBox(height: 24),
                  FilledButton.icon(
                    icon: const Icon(Icons.add),
                    label: Text(l10n.homeBookButton),
                    onPressed: () => Navigator.of(context).push(
                      MaterialPageRoute(builder: (_) => const BookAppointmentScreen()),
                    ),
                  ),
                ],
              );
            },
          );
        },
      ),
    );
  }
}

class _LoyaltyCard extends StatelessWidget {
  const _LoyaltyCard({required this.profile});

  final AppUser profile;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return FutureBuilder(
      future: context.read<ShopSettingsRepository>().fetch(),
      builder: (context, snap) {
        final target = snap.data?.loyaltyEveryNVisits ?? 5;
        final progress = target == 0 ? 0.0 : (profile.visitCount % target) / target;
        return Card(
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(l10n.homeLoyaltyProgress(profile.visitCount % target, target)),
                const SizedBox(height: 8),
                LinearProgressIndicator(value: progress),
              ],
            ),
          ),
        );
      },
    );
  }
}
