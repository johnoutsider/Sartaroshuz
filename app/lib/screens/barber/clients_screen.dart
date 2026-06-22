import 'package:flutter/material.dart';
import 'package:flutter_gen/gen_l10n/app_localizations.dart';
import 'package:provider/provider.dart';

import '../../models/app_user.dart';
import '../../services/client_repository.dart';

class ClientsScreen extends StatelessWidget {
  const ClientsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return Scaffold(
      appBar: AppBar(title: Text(l10n.barberClientsTitle)),
      body: StreamBuilder<List<AppUser>>(
        stream: context.read<ClientRepository>().watchAllClients(),
        builder: (context, snap) {
          final clients = snap.data ?? const <AppUser>[];
          if (clients.isEmpty) return Center(child: Text(l10n.noClientsYet));
          return ListView.builder(
            itemCount: clients.length,
            itemBuilder: (context, i) {
              final c = clients[i];
              return ListTile(
                leading: const CircleAvatar(child: Icon(Icons.person_outline)),
                title: Text(c.name),
                subtitle: Text(c.phone),
                trailing: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    Text(l10n.barberClientVisits(c.visitCount)),
                    Text(l10n.barberClientNoShows(c.noShowCount)),
                  ],
                ),
              );
            },
          );
        },
      ),
    );
  }
}
