import 'package:flutter/material.dart';
import 'package:flutter_gen/gen_l10n/app_localizations.dart';
import 'package:provider/provider.dart';

import '../../models/appointment.dart';
import '../../services/appointment_repository.dart';
import 'appointment_detail_screen.dart';

class DashboardScreen extends StatelessWidget {
  const DashboardScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return Scaffold(
      appBar: AppBar(title: Text(l10n.barberDashboardTitle)),
      body: StreamBuilder<List<Appointment>>(
        stream: context.read<AppointmentRepository>().watchAllUpcoming(),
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
                  title: Text(a.clientName),
                  subtitle: Text('${a.date} · ${a.startTime}-${a.endTime}\n${a.clientPhone}'),
                  isThreeLine: true,
                  onTap: () => Navigator.of(context).push(
                    MaterialPageRoute(builder: (_) => AppointmentDetailScreen(appointment: a)),
                  ),
                ),
              );
            },
          );
        },
      ),
    );
  }
}
