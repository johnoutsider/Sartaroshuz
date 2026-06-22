import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_gen/gen_l10n/app_localizations.dart';
import 'package:image_picker/image_picker.dart';
import 'package:provider/provider.dart';

import '../../models/appointment.dart';
import '../../services/functions_service.dart';
import '../../services/photo_upload_service.dart';

class AppointmentDetailScreen extends StatefulWidget {
  const AppointmentDetailScreen({super.key, required this.appointment});

  final Appointment appointment;

  @override
  State<AppointmentDetailScreen> createState() => _AppointmentDetailScreenState();
}

class _AppointmentDetailScreenState extends State<AppointmentDetailScreen> {
  String? _photoBeforeUrl;
  String? _photoAfterUrl;
  bool _isUploadingBefore = false;
  bool _isUploadingAfter = false;
  bool _isSubmitting = false;
  String? _errorMessage;

  Future<void> _pickAndUpload(String label) async {
    final picked = await ImagePicker().pickImage(source: ImageSource.camera, imageQuality: 80);
    if (picked == null) return;
    setState(() {
      if (label == 'before') {
        _isUploadingBefore = true;
      } else {
        _isUploadingAfter = true;
      }
    });
    final url = await context.read<PhotoUploadService>().uploadAppointmentPhoto(
          appointmentId: widget.appointment.id,
          label: label,
          file: File(picked.path),
        );
    if (!mounted) return;
    setState(() {
      if (label == 'before') {
        _photoBeforeUrl = url;
        _isUploadingBefore = false;
      } else {
        _photoAfterUrl = url;
        _isUploadingAfter = false;
      }
    });
  }

  Future<void> _markCompleted() async {
    setState(() {
      _isSubmitting = true;
      _errorMessage = null;
    });
    try {
      await context.read<FunctionsService>().markAppointmentCompleted(
            appointmentId: widget.appointment.id,
            photoBeforeUrl: _photoBeforeUrl,
            photoAfterUrl: _photoAfterUrl,
          );
      if (!mounted) return;
      Navigator.of(context).pop();
    } catch (e) {
      if (!mounted) return;
      setState(() => _errorMessage = e.toString());
    } finally {
      if (mounted) setState(() => _isSubmitting = false);
    }
  }

  Future<void> _markNoShow() async {
    setState(() {
      _isSubmitting = true;
      _errorMessage = null;
    });
    try {
      await context.read<FunctionsService>().markAppointmentNoShow(appointmentId: widget.appointment.id);
      if (!mounted) return;
      Navigator.of(context).pop();
    } catch (e) {
      if (!mounted) return;
      setState(() => _errorMessage = e.toString());
    } finally {
      if (mounted) setState(() => _isSubmitting = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final a = widget.appointment;
    return Scaffold(
      appBar: AppBar(title: Text(l10n.appointmentDetailTitle)),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Text(l10n.appointmentClientLabel, style: Theme.of(context).textTheme.labelMedium),
          Text(a.clientName),
          Text(a.clientPhone),
          const SizedBox(height: 16),
          Text(l10n.appointmentDateTimeLabel, style: Theme.of(context).textTheme.labelMedium),
          Text('${a.date} · ${a.startTime}-${a.endTime}'),
          const SizedBox(height: 24),
          Text(l10n.barberAddPhotos, style: Theme.of(context).textTheme.titleMedium),
          const SizedBox(height: 8),
          Row(
            children: [
              Expanded(
                child: OutlinedButton(
                  onPressed: _isUploadingBefore ? null : () => _pickAndUpload('before'),
                  child: _isUploadingBefore
                      ? const SizedBox(height: 16, width: 16, child: CircularProgressIndicator(strokeWidth: 2))
                      : Text(_photoBeforeUrl == null ? l10n.photoBefore : '✓ ${l10n.photoBefore}'),
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: OutlinedButton(
                  onPressed: _isUploadingAfter ? null : () => _pickAndUpload('after'),
                  child: _isUploadingAfter
                      ? const SizedBox(height: 16, width: 16, child: CircularProgressIndicator(strokeWidth: 2))
                      : Text(_photoAfterUrl == null ? l10n.photoAfter : '✓ ${l10n.photoAfter}'),
                ),
              ),
            ],
          ),
          if (_errorMessage != null) ...[
            const SizedBox(height: 12),
            Text(_errorMessage!, style: TextStyle(color: Theme.of(context).colorScheme.error)),
          ],
          const SizedBox(height: 24),
          FilledButton(
            onPressed: _isSubmitting ? null : _markCompleted,
            child: Text(l10n.barberMarkCompleted),
          ),
          const SizedBox(height: 8),
          OutlinedButton(
            onPressed: _isSubmitting ? null : _markNoShow,
            child: Text(l10n.barberMarkNoShow),
          ),
        ],
      ),
    );
  }
}
