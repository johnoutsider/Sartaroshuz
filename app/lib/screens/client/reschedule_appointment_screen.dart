import 'package:flutter/material.dart';
import 'package:flutter_gen/gen_l10n/app_localizations.dart';
import 'package:provider/provider.dart';

import '../../models/appointment.dart';
import '../../services/appointment_repository.dart';
import '../../services/availability.dart';
import '../../services/functions_service.dart';
import '../../services/service_repository.dart';
import '../../services/shop_settings_repository.dart';

class RescheduleAppointmentScreen extends StatefulWidget {
  const RescheduleAppointmentScreen({super.key, required this.appointment});

  final Appointment appointment;

  @override
  State<RescheduleAppointmentScreen> createState() => _RescheduleAppointmentScreenState();
}

class _RescheduleAppointmentScreenState extends State<RescheduleAppointmentScreen> {
  DateTime _date = DateTime.now();
  String? _selectedSlot;
  List<String> _slots = [];
  bool _isLoadingSlots = false;
  bool _isSaving = false;
  String? _errorMessage;

  @override
  void initState() {
    super.initState();
    _loadSlots();
  }

  Future<void> _loadSlots() async {
    setState(() {
      _isLoadingSlots = true;
      _selectedSlot = null;
    });
    final service = await context.read<ServiceRepository>().fetch(widget.appointment.serviceId);
    final dateStr = formatDate(_date);
    final shopSettings = await context.read<ShopSettingsRepository>().fetch();
    final existing = await context.read<AppointmentRepository>().upcomingForDate(dateStr);
    final slots = availableSlotsForDate(
      date: _date,
      shopSettings: shopSettings,
      existingUpcoming: existing.where((a) => a.id != widget.appointment.id).toList(),
      serviceDurationMinutes: service?.durationMinutes ?? 30,
    );
    if (!mounted) return;
    setState(() {
      _slots = slots;
      _isLoadingSlots = false;
    });
  }

  Future<void> _confirm() async {
    if (_selectedSlot == null) return;
    setState(() {
      _isSaving = true;
      _errorMessage = null;
    });
    try {
      await context.read<FunctionsService>().rescheduleAppointment(
            appointmentId: widget.appointment.id,
            date: formatDate(_date),
            startTime: _selectedSlot!,
          );
      if (!mounted) return;
      Navigator.of(context).pop();
    } catch (e) {
      if (!mounted) return;
      setState(() => _errorMessage = e.toString());
    } finally {
      if (mounted) setState(() => _isSaving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return Scaffold(
      appBar: AppBar(title: Text(l10n.rescheduleTitle)),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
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
            onPressed: (_selectedSlot == null || _isSaving) ? null : _confirm,
            child: _isSaving
                ? const SizedBox(height: 20, width: 20, child: CircularProgressIndicator(strokeWidth: 2))
                : Text(l10n.bookingConfirm),
          ),
        ],
      ),
    );
  }
}
