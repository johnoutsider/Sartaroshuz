import 'package:flutter/material.dart';
import 'package:flutter_gen/gen_l10n/app_localizations.dart';
import 'package:provider/provider.dart';

import '../../models/service.dart';
import '../../services/appointment_repository.dart';
import '../../services/availability.dart';
import '../../services/functions_service.dart';
import '../../services/service_repository.dart';
import '../../services/shop_settings_repository.dart';

class BookAppointmentScreen extends StatefulWidget {
  const BookAppointmentScreen({super.key});

  @override
  State<BookAppointmentScreen> createState() => _BookAppointmentScreenState();
}

class _BookAppointmentScreenState extends State<BookAppointmentScreen> {
  BarberService? _service;
  DateTime _date = DateTime.now();
  String? _selectedSlot;
  List<String> _slots = [];
  bool _isLoadingSlots = false;
  bool _isBooking = false;
  String? _errorMessage;

  Future<void> _loadSlots() async {
    if (_service == null) return;
    setState(() {
      _isLoadingSlots = true;
      _selectedSlot = null;
    });
    final dateStr = formatDate(_date);
    final shopSettings = await context.read<ShopSettingsRepository>().fetch();
    final existing = await context.read<AppointmentRepository>().upcomingForDate(dateStr);
    final slots = availableSlotsForDate(
      date: _date,
      shopSettings: shopSettings,
      existingUpcoming: existing,
      serviceDurationMinutes: _service!.durationMinutes,
    );
    if (!mounted) return;
    setState(() {
      _slots = slots;
      _isLoadingSlots = false;
    });
  }

  Future<void> _confirm() async {
    if (_service == null || _selectedSlot == null) return;
    setState(() {
      _isBooking = true;
      _errorMessage = null;
    });
    try {
      await context.read<FunctionsService>().createAppointment(
            serviceId: _service!.id,
            date: formatDate(_date),
            startTime: _selectedSlot!,
          );
      if (!mounted) return;
      final l10n = AppLocalizations.of(context)!;
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(l10n.bookingSuccess)));
      Navigator.of(context).pop();
    } catch (e) {
      if (!mounted) return;
      setState(() => _errorMessage = e.toString());
    } finally {
      if (mounted) setState(() => _isBooking = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return Scaffold(
      appBar: AppBar(title: Text(l10n.bookingTitle)),
      body: StreamBuilder<List<BarberService>>(
        stream: context.read<ServiceRepository>().watchAll(),
        builder: (context, snap) {
          final services = snap.data ?? const <BarberService>[];
          return ListView(
            padding: const EdgeInsets.all(16),
            children: [
              Text(l10n.bookingSelectService, style: Theme.of(context).textTheme.titleMedium),
              const SizedBox(height: 8),
              ...services.map(
                (s) => RadioListTile<BarberService>(
                  title: Text(s.name),
                  subtitle: Text('${s.durationMinutes} min'),
                  value: s,
                  groupValue: _service,
                  onChanged: (v) {
                    setState(() => _service = v);
                    _loadSlots();
                  },
                ),
              ),
              const SizedBox(height: 24),
              Text(l10n.bookingSelectDate, style: Theme.of(context).textTheme.titleMedium),
              const SizedBox(height: 8),
              OutlinedButton(
                onPressed: () async {
                  final picked = await showDatePicker(
                    context: context,
                    initialDate: _date,
                    firstDate: DateTime.now(),
                    lastDate: DateTime.now().add(const Duration(days: 60)),
                  );
                  if (picked != null) {
                    setState(() => _date = picked);
                    _loadSlots();
                  }
                },
                child: Text(formatDate(_date)),
              ),
              const SizedBox(height: 24),
              Text(l10n.bookingSelectTime, style: Theme.of(context).textTheme.titleMedium),
              const SizedBox(height: 8),
              if (_isLoadingSlots)
                const Center(child: CircularProgressIndicator())
              else if (_service == null)
                const SizedBox.shrink()
              else if (_slots.isEmpty)
                Text(l10n.bookingNoSlots)
              else
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: _slots
                      .map((slot) => ChoiceChip(
                            label: Text(slot),
                            selected: _selectedSlot == slot,
                            onSelected: (_) => setState(() => _selectedSlot = slot),
                          ))
                      .toList(),
                ),
              if (_errorMessage != null) ...[
                const SizedBox(height: 12),
                Text(_errorMessage!, style: TextStyle(color: Theme.of(context).colorScheme.error)),
              ],
              const SizedBox(height: 24),
              FilledButton(
                onPressed: (_selectedSlot == null || _isBooking) ? null : _confirm,
                child: _isBooking
                    ? const SizedBox(height: 20, width: 20, child: CircularProgressIndicator(strokeWidth: 2))
                    : Text(l10n.bookingConfirm),
              ),
            ],
          );
        },
      ),
    );
  }
}
