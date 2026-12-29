import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/l10n/l10n.dart';
import '../providers/trip_photo_upload_quality_provider.dart';
import '../services/google_drive_frame_service.dart';

String tripPhotoUploadQualityLabel(
  AppLocalizations l10n,
  TripPhotoUploadQuality quality,
) =>
    switch (quality) {
      TripPhotoUploadQuality.original => l10n.settingsTripPhotoUploadQualityOriginalLabel,
      TripPhotoUploadQuality.downscaled => l10n.settingsTripPhotoUploadQualityDownscaledLabel,
    };

String tripPhotoUploadQualityDetail(
  AppLocalizations l10n,
  TripPhotoUploadQuality quality,
) =>
    switch (quality) {
      TripPhotoUploadQuality.original => l10n.settingsTripPhotoUploadQualityOriginalDetail,
      TripPhotoUploadQuality.downscaled => l10n.settingsTripPhotoUploadQualityDownscaledDetail,
    };

/// Upload quality choices for photos shared to trips via Google Drive.
class TripPhotoUploadQualityOptions extends ConsumerWidget {
  const TripPhotoUploadQualityOptions({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final quality = ref.watch(tripPhotoUploadQualityProvider);
    final l10n = context.l10n;
    return RadioGroup<TripPhotoUploadQuality>(
      groupValue: quality,
      onChanged: (q) {
        if (q != null) {
          ref.read(tripPhotoUploadQualityProvider.notifier).choose(q);
        }
      },
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          for (final q in TripPhotoUploadQuality.values)
            RadioListTile<TripPhotoUploadQuality>(
              key: ValueKey('tripPhotoUploadQuality-${q.name}'),
              value: q,
              contentPadding: EdgeInsets.zero,
              title: Text(tripPhotoUploadQualityLabel(l10n, q)),
              subtitle: Text(tripPhotoUploadQualityDetail(l10n, q)),
            ),
        ],
      ),
    );
  }
}

/// Settings -> Shared photo upload quality.
Future<void> showTripPhotoUploadQualityPicker(BuildContext context) {
  return showDialog<void>(
    context: context,
    builder: (context) {
      final l10n = context.l10n;
      return AlertDialog(
        title: Text(l10n.settingsTripPhotoUploadQualityTitle),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(l10n.settingsTripPhotoUploadQualityDialogBody),
              const SizedBox(height: 8),
              const TripPhotoUploadQualityOptions(),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text(l10n.commonDone),
          ),
        ],
      );
    },
  );
}
