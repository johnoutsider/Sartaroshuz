import 'package:flutter/material.dart';
import 'package:flutter_gen/gen_l10n/app_localizations.dart';
import 'package:provider/provider.dart';

import '../../models/appointment.dart';
import '../../services/appointment_repository.dart';
import '../../services/auth_service.dart';
import 'reschedule_appointment_screen.dart';

class MyBookingsScreen extends StatefulWidget {
  const MyBookingsScreen({super.key});

  @override
  State<MyBookingsScreen> createState() => _MyBookingsScreenState();
}

class _MyBookingsScreenState extends State<MyBookingsScreen> with SingleTickerProviderStateMixin {
  late final TabController _tabController = TabController(length: 2, vsync: this);

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  Future<void> _cancel(Appointment appointment) async {
    final l10n = AppLocalizations.of(context)!;
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(l10n.cancelConfirmTitle),
        content: Text(l10n.cancelConfirmBody),
        actions: [
          TextButton(onPressed: () => Navigator.of(context).pop(false), child: Text(l10n.confirmNo)),
          TextButton(onPressed: () => Navigator.of(context).pop(true), child: Text(l10n.confirmYes)),
        ],
      ),
    );
    if (confirmed == true) {
      await context.read<AppointmentRepository>().cancel(appointment.id);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final uid = context.read<AuthService>().currentUser!.uid;
    return Scaffold(
      appBar: AppBar(
        title: Text(l10n.myBookingsTitle),
        bottom: TabBar(
          controller: _tabController,
          tabs: [Tab(text: l10n.myBookingsUpcomingTab), Tab(text: l10n.myBookingsHistoryTab)],
        ),
      ),
      body: TabBarView(
        controller: _tabController,
        children: [
          StreamBuilder<List<Appointment>>(
            stream: context.read<AppointmentRepository>().watchUpcomingForClient(uid),
            builder: (context, snap) {
              final items = snap.data ?? const <Appointment>[];
              if (items.isEmpty) return Center(child: Text(l10n.myBookingsEmpty));
              return ListView.builder(
                itemCount: items.length,
                itemBuilder: (context, i) {
                  final a = items[i];
                  return Card(
                    margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                    child: ListTile(
                      title: Text('${a.date} · ${a.startTime}-${a.endTime}'),
                      trailing: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          IconButton(
                            icon: const Icon(Icons.edit_calendar_outlined),
                            tooltip: l10n.rescheduleButton,
                            onPressed: () => Navigator.of(context).push(
                              MaterialPageRoute(builder: (_) => RescheduleAppointmentScreen(appointment: a)),
                            ),
                          ),
                          IconButton(
                            icon: const Icon(Icons.cancel_outlined),
                            tooltip: l10n.cancelButton,
                            onPressed: () => _cancel(a),
                          ),
                        ],
                      ),
                    ),
                  );
                },
              );
            },
          ),
          StreamBuilder<List<Appointment>>(
            stream: context.read<AppointmentRepository>().watchHistoryForClient(uid),
            builder: (context, snap) {
              final items = snap.data ?? const <Appointment>[];
              if (items.isEmpty) return Center(child: Text(l10n.myBookingsEmpty));
              return ListView.builder(
                itemCount: items.length,
                itemBuilder: (context, i) {
                  final a = items[i];
                  return Card(
                    margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                    child: Padding(
                      padding: const EdgeInsets.all(12),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text('${a.date} · ${a.startTime}-${a.endTime}'),
                          Text(_statusLabel(l10n, a.status)),
                          if (a.photoBeforeUrl != null || a.photoAfterUrl != null) ...[
                            const SizedBox(height: 8),
                            Row(
                              children: [
                                if (a.photoBeforeUrl != null)
                                  Expanded(child: Image.network(a.photoBeforeUrl!, height: 100, fit: BoxFit.cover)),
                                if (a.photoBeforeUrl != null && a.photoAfterUrl != null) const SizedBox(width: 8),
                                if (a.photoAfterUrl != null)
                                  Expanded(child: Image.network(a.photoAfterUrl!, height: 100, fit: BoxFit.cover)),
                              ],
                            ),
                          ],
                        ],
                      ),
                    ),
                  );
                },
              );
            },
          ),
        ],
      ),
    );
  }

  String _statusLabel(AppLocalizations l10n, AppointmentStatus status) {
    switch (status) {
      case AppointmentStatus.cancelled:
        return l10n.statusCancelled;
      case AppointmentStatus.completed:
        return l10n.statusCompleted;
      case AppointmentStatus.noShow:
        return l10n.statusNoShow;
      case AppointmentStatus.upcoming:
        return l10n.statusUpcoming;
    }
  }
}
