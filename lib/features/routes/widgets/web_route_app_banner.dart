import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../../core/l10n/l10n.dart';
import '../../sharing/web_join_help.dart';

/// Launches external URLs from [WebRouteAppBanner]; tests may override it.
final webRouteOpenUrlProvider = Provider<Future<void> Function(Uri)>(
  (ref) => (uri) async => launchUrl(uri, mode: LaunchMode.externalApplication),
);

/// Banner shown on `/t/<id>` and `/t/<CODE>` when opened in a web browser,
/// offering to open the route in the Android app or download the app.
class WebRouteAppBanner extends ConsumerWidget {
  final String routeId;

  const WebRouteAppBanner({super.key, required this.routeId});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final browser = ref.watch(webJoinBrowserProvider);
    if (browser == null) return const SizedBox.shrink();

    final l10n = context.l10n;
    final theme = Theme.of(context);
    final openUrl = ref.read(webRouteOpenUrlProvider);

    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 10, 16, 4),
      child: Container(
        key: const Key('webRouteAppBanner'),
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: theme.colorScheme.secondaryContainer.withValues(alpha: 0.45),
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: theme.colorScheme.outlineVariant),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              l10n.routeWebBannerTitle,
              style: theme.textTheme.titleSmall?.copyWith(fontWeight: FontWeight.w700),
            ),
            const SizedBox(height: 2),
            Text(
              l10n.routeWebBannerBody,
              style: theme.textTheme.bodySmall?.copyWith(color: theme.colorScheme.onSurfaceVariant),
            ),
            const SizedBox(height: 8),
            Wrap(
              spacing: 8,
              runSpacing: 6,
              children: [
                if (browser.android) ...[
                  FilledButton.tonalIcon(
                    key: const Key('webRouteOpenInApp'),
                    onPressed: () => openUrl(Uri.parse(openRouteInAppUrl(routeId))),
                    icon: const Icon(Icons.open_in_new, size: 16),
                    label: Text(l10n.routeWebOpenInApp),
                  ),
                  TextButton.icon(
                    key: const Key('webRouteGetApp'),
                    onPressed: () => openUrl(Uri.parse(apkReleasesUrl)),
                    icon: const Icon(Icons.download_outlined, size: 16),
                    label: Text(l10n.routeWebGetApp),
                  ),
                ] else
                  FilledButton.tonalIcon(
                    key: const Key('webRouteGetApp'),
                    onPressed: () => openUrl(Uri.parse(apkReleasesUrl)),
                    icon: const Icon(Icons.download_outlined, size: 16),
                    label: Text(l10n.routeWebGetApp),
                  ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
