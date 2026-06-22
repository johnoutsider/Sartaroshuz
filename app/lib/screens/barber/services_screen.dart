import 'package:flutter/material.dart';
import 'package:flutter_gen/gen_l10n/app_localizations.dart';
import 'package:provider/provider.dart';

import '../../models/service.dart';
import '../../services/service_repository.dart';

class ServicesScreen extends StatelessWidget {
  const ServicesScreen({super.key});

  Future<void> _openEditor(BuildContext context, {BarberService? existing}) async {
    final repository = context.read<ServiceRepository>();
    final nameController = TextEditingController(text: existing?.name ?? '');
    final durationController = TextEditingController(text: existing?.durationMinutes.toString() ?? '30');
    final priceController = TextEditingController(text: existing?.price?.toString() ?? '');
    final l10n = AppLocalizations.of(context)!;

    await showDialog<void>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: Text(existing == null ? l10n.barberAddService : l10n.editButton),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(controller: nameController, decoration: InputDecoration(labelText: l10n.serviceNameLabel)),
            TextField(
              controller: durationController,
              keyboardType: TextInputType.number,
              decoration: InputDecoration(labelText: l10n.serviceDurationLabel),
            ),
            TextField(
              controller: priceController,
              keyboardType: TextInputType.number,
              decoration: InputDecoration(labelText: l10n.servicePriceLabel),
            ),
          ],
        ),
        actions: [
          TextButton(onPressed: () => Navigator.of(dialogContext).pop(), child: Text(l10n.confirmNo)),
          FilledButton(
            onPressed: () async {
              await repository.upsert(BarberService(
                id: existing?.id ?? '',
                name: nameController.text.trim(),
                durationMinutes: int.tryParse(durationController.text.trim()) ?? 30,
                price: num.tryParse(priceController.text.trim()),
              ));
              if (dialogContext.mounted) Navigator.of(dialogContext).pop();
            },
            child: Text(l10n.saveButton),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return Scaffold(
      appBar: AppBar(title: Text(l10n.barberServicesTitle)),
      floatingActionButton: FloatingActionButton(
        onPressed: () => _openEditor(context),
        child: const Icon(Icons.add),
      ),
      body: StreamBuilder<List<BarberService>>(
        stream: context.read<ServiceRepository>().watchAll(),
        builder: (context, snap) {
          final services = snap.data ?? const <BarberService>[];
          if (services.isEmpty) return Center(child: Text(l10n.noServicesYet));
          return ListView.builder(
            itemCount: services.length,
            itemBuilder: (context, i) {
              final s = services[i];
              return ListTile(
                title: Text(s.name),
                subtitle: Text('${s.durationMinutes} min${s.price != null ? ' · ${s.price}' : ''}'),
                onTap: () => _openEditor(context, existing: s),
                trailing: IconButton(
                  icon: const Icon(Icons.delete_outline),
                  onPressed: () async {
                    final confirmed = await showDialog<bool>(
                      context: context,
                      builder: (dialogContext) => AlertDialog(
                        title: Text(l10n.confirmDeleteService),
                        actions: [
                          TextButton(
                            onPressed: () => Navigator.of(dialogContext).pop(false),
                            child: Text(l10n.confirmNo),
                          ),
                          TextButton(
                            onPressed: () => Navigator.of(dialogContext).pop(true),
                            child: Text(l10n.confirmYes),
                          ),
                        ],
                      ),
                    );
                    if (confirmed == true) {
                      await context.read<ServiceRepository>().delete(s.id);
                    }
                  },
                ),
              );
            },
          );
        },
      ),
    );
  }
}
