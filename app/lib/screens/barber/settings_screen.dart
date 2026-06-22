import 'package:flutter/material.dart';
import 'package:flutter_gen/gen_l10n/app_localizations.dart';
import 'package:provider/provider.dart';

import '../../models/shop_settings.dart';
import '../../services/availability.dart';
import '../../services/shop_settings_repository.dart';

/// Weekday display order (Monday-first), independent of the `weekdayKeys`
/// storage order (Sunday-first, matching JS `Date.getDay()` used by Functions).
const List<String> _displayOrder = ['mon', 'tue', 'wed', 'thu', 'fri', 'sat', 'sun'];

class BarberSettingsScreen extends StatefulWidget {
  const BarberSettingsScreen({super.key});

  @override
  State<BarberSettingsScreen> createState() => _BarberSettingsScreenState();
}

class _BarberSettingsScreenState extends State<BarberSettingsScreen> {
  ShopSettings? _settings;
  final Map<String, TextEditingController> _startControllers = {};
  final Map<String, TextEditingController> _endControllers = {};
  late int _loyaltyN;
  bool _isSaving = false;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    final settings = await context.read<ShopSettingsRepository>().fetch();
    for (final key in _displayOrder) {
      final range = settings.weeklyHours[key]?.isNotEmpty == true ? settings.weeklyHours[key]!.first : null;
      _startControllers[key] = TextEditingController(text: range?.start ?? '');
      _endControllers[key] = TextEditingController(text: range?.end ?? '');
    }
    if (!mounted) return;
    setState(() {
      _settings = settings;
      _loyaltyN = settings.loyaltyEveryNVisits;
    });
  }

  @override
  void dispose() {
    for (final c in _startControllers.values) {
      c.dispose();
    }
    for (final c in _endControllers.values) {
      c.dispose();
    }
    super.dispose();
  }

  String _weekdayLabel(AppLocalizations l10n, String key) {
    switch (key) {
      case 'mon':
        return l10n.weekdayMon;
      case 'tue':
        return l10n.weekdayTue;
      case 'wed':
        return l10n.weekdayWed;
      case 'thu':
        return l10n.weekdayThu;
      case 'fri':
        return l10n.weekdayFri;
      case 'sat':
        return l10n.weekdaySat;
      default:
        return l10n.weekdaySun;
    }
  }

  Future<void> _save() async {
    setState(() => _isSaving = true);
    final weeklyHours = <String, List<TimeRange>>{};
    for (final key in _displayOrder) {
      final start = _startControllers[key]!.text.trim();
      final end = _endControllers[key]!.text.trim();
      weeklyHours[key] = (start.isEmpty || end.isEmpty) ? [] : [TimeRange(start: start, end: end)];
    }
    final repository = context.read<ShopSettingsRepository>();
    await repository.updateWeeklyHours(weeklyHours);
    await repository.updateLoyaltyEveryNVisits(_loyaltyN);
    if (mounted) setState(() => _isSaving = false);
  }

  Future<void> _addBlockedSlot() async {
    final l10n = AppLocalizations.of(context)!;
    final date = await showDatePicker(
      context: context,
      initialDate: DateTime.now(),
      firstDate: DateTime.now(),
      lastDate: DateTime.now().add(const Duration(days: 365)),
    );
    if (date == null || !mounted) return;
    final startController = TextEditingController(text: '00:00');
    final endController = TextEditingController(text: '23:59');
    final reasonController = TextEditingController();
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: Text(l10n.barberAddBlockedDate),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(controller: startController, decoration: const InputDecoration(labelText: 'HH:mm')),
            TextField(controller: endController, decoration: const InputDecoration(labelText: 'HH:mm')),
            TextField(controller: reasonController, decoration: InputDecoration(labelText: l10n.blockReasonLabel)),
          ],
        ),
        actions: [
          TextButton(onPressed: () => Navigator.of(dialogContext).pop(false), child: Text(l10n.confirmNo)),
          FilledButton(onPressed: () => Navigator.of(dialogContext).pop(true), child: Text(l10n.saveButton)),
        ],
      ),
    );
    if (confirmed != true || _settings == null) return;
    final updated = [
      ..._settings!.blockedSlots,
      BlockedSlot(
        date: formatDate(date),
        start: startController.text.trim(),
        end: endController.text.trim(),
        reason: reasonController.text.trim().isEmpty ? null : reasonController.text.trim(),
      ),
    ];
    await context.read<ShopSettingsRepository>().updateBlockedSlots(updated);
    await _load();
  }

  Future<void> _removeBlockedSlot(int index) async {
    if (_settings == null) return;
    final updated = [..._settings!.blockedSlots]..removeAt(index);
    await context.read<ShopSettingsRepository>().updateBlockedSlots(updated);
    await _load();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final settings = _settings;
    if (settings == null) {
      return Scaffold(
        appBar: AppBar(title: Text(l10n.navSettings)),
        body: const Center(child: CircularProgressIndicator()),
      );
    }
    return Scaffold(
      appBar: AppBar(title: Text(l10n.navSettings)),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Text(l10n.barberScheduleTitle, style: Theme.of(context).textTheme.titleMedium),
          const SizedBox(height: 8),
          for (final key in _displayOrder)
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 4),
              child: Row(
                children: [
                  SizedBox(width: 96, child: Text(_weekdayLabel(l10n, key))),
                  Expanded(
                    child: TextField(
                      controller: _startControllers[key],
                      decoration: const InputDecoration(hintText: 'HH:mm', isDense: true),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: TextField(
                      controller: _endControllers[key],
                      decoration: const InputDecoration(hintText: 'HH:mm', isDense: true),
                    ),
                  ),
                ],
              ),
            ),
          const SizedBox(height: 24),
          Text(l10n.barberLoyaltySettingsTitle, style: Theme.of(context).textTheme.titleMedium),
          Row(
            children: [
              Expanded(child: Text(l10n.barberLoyaltyEveryN)),
              IconButton(
                icon: const Icon(Icons.remove),
                onPressed: _loyaltyN > 1 ? () => setState(() => _loyaltyN--) : null,
              ),
              Text('$_loyaltyN'),
              IconButton(icon: const Icon(Icons.add), onPressed: () => setState(() => _loyaltyN++)),
            ],
          ),
          const SizedBox(height: 24),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(l10n.barberBlockedSlotsTitle, style: Theme.of(context).textTheme.titleMedium),
              TextButton(onPressed: _addBlockedSlot, child: Text(l10n.addButton)),
            ],
          ),
          for (var i = 0; i < settings.blockedSlots.length; i++)
            ListTile(
              contentPadding: EdgeInsets.zero,
              title: Text(settings.blockedSlots[i].date),
              subtitle: Text(
                '${settings.blockedSlots[i].start}-${settings.blockedSlots[i].end}'
                '${settings.blockedSlots[i].reason != null ? ' · ${settings.blockedSlots[i].reason}' : ''}',
              ),
              trailing: IconButton(icon: const Icon(Icons.delete_outline), onPressed: () => _removeBlockedSlot(i)),
            ),
          const SizedBox(height: 24),
          FilledButton(
            onPressed: _isSaving ? null : _save,
            child: _isSaving
                ? const SizedBox(height: 20, width: 20, child: CircularProgressIndicator(strokeWidth: 2))
                : Text(l10n.saveButton),
          ),
        ],
      ),
    );
  }
}
