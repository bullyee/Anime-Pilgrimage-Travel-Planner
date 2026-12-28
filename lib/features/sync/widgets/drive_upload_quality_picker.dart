import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/l10n/l10n.dart';
import '../providers/drive_upload_quality_provider.dart';
import '../services/drive_upload_quality.dart';

String driveUploadQualityLabel(DriveUploadQuality q, AppLocalizations l10n) => switch (q) {
      DriveUploadQuality.original => l10n.driveQualityOriginalLabel,
      DriveUploadQuality.smaller => l10n.driveQualitySmallerLabel,
      DriveUploadQuality.smallest => l10n.driveQualitySmallestLabel,
    };

String driveUploadQualityDetail(DriveUploadQuality q, AppLocalizations l10n) => switch (q) {
      DriveUploadQuality.original => l10n.driveQualityOriginalDetail,
      DriveUploadQuality.smaller => l10n.driveQualitySmallerDetail,
      DriveUploadQuality.smallest => l10n.driveQualitySmallestDetail,
    };

/// The upload quality choices as radio rows. A choice is saved at once and
/// used for every upload after it (also by the upload dialogs).
class DriveUploadQualityOptions extends ConsumerWidget {
  const DriveUploadQualityOptions({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final quality = ref.watch(driveUploadQualityProvider);
    return RadioGroup<DriveUploadQuality>(
      groupValue: quality,
      onChanged: (q) {
        if (q != null) ref.read(driveUploadQualityProvider.notifier).choose(q);
      },
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          for (final q in DriveUploadQuality.values)
            RadioListTile<DriveUploadQuality>(
              key: ValueKey('driveUploadQuality-${q.name}'),
              value: q,
              contentPadding: EdgeInsets.zero,
              title: Text(driveUploadQualityLabel(q, l10n)),
              subtitle: Text(driveUploadQualityDetail(q, l10n)),
            ),
        ],
      ),
    );
  }
}

/// Settings → Frame upload quality.
Future<void> showDriveUploadQualityPicker(BuildContext context) {
  return showDialog<void>(
    context: context,
    builder: (context) {
      final l10n = context.l10n;
      return AlertDialog(
        title: Text(l10n.settingsFrameUploadQualityTitle),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(l10n.driveQualityIntro),
              const SizedBox(height: 8),
              const DriveUploadQualityOptions(),
            ],
          ),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: Text(l10n.commonDone)),
        ],
      );
    },
  );
}
