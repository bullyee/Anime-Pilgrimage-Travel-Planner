import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:latlong2/latlong.dart';
import 'package:trip_planner/core/l10n/l10n.dart';
import 'package:trip_planner/features/routes/screens/example_routes_screen.dart';
import 'package:trip_planner/shared/map/app_map.dart';

void main() {
  test('formatRouteEpisode uses localized template for numbers and leaves text labels as-is', () {
    final en = lookupAppLocalizations(const Locale('en'));
    final zh = lookupAppLocalizations(const Locale.fromSubtags(languageCode: 'zh', scriptCode: 'Hant'));
    final ja = lookupAppLocalizations(const Locale('ja'));

    expect(formatRouteEpisode(en, '7'), 'Ep. 7');
    expect(formatRouteEpisode(zh, '7'), '第 7 集');
    expect(formatRouteEpisode(ja, '7'), '第7話');
    expect(formatRouteEpisode(zh, '1.5'), '第 1.5 集');

    for (final label in ['OP', 'ED', 'OVA', 'PV']) {
      expect(formatRouteEpisode(en, label), label);
      expect(formatRouteEpisode(zh, label), label);
      expect(formatRouteEpisode(ja, label), label);
    }
    expect(formatRouteEpisode(zh, '  OP  '), 'OP');
    expect(formatRouteEpisode(zh, '   '), '');
  });

  test('routeSpotsNotCopied in zh and zh_Hant uses 參考圖 instead of frame', () {
    final zh = lookupAppLocalizations(const Locale('zh'));
    final zhHant = lookupAppLocalizations(const Locale.fromSubtags(languageCode: 'zh', scriptCode: 'Hant'));

    for (final l10n in [zh, zhHant]) {
      expect(l10n.routeSpotsNotCopied, contains('參考圖'));
      expect(l10n.routeSpotsNotCopied, isNot(contains('frame')));
    }
  });

  testWidgets('ClusterBubble localizes semantics label across en, zh_Hant, and ja', (tester) async {
    Future<void> pumpCluster(Locale locale, List<MapPin> pins) async {
      await tester.pumpWidget(
        MaterialApp(
          locale: locale,
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: Scaffold(
            body: Center(
              child: ClusterBubble(
                cluster: PinCluster(pins, const LatLng(34.89, 135.80)),
                onTap: () {},
              ),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();
    }

    const onePin = [
      MapPin(id: 'a', point: LatLng(34.89, 135.80), name: 'Uji Bridge', color: Colors.green),
    ];
    const twoPins = [
      MapPin(id: 'a', point: LatLng(34.89, 135.80), name: 'Uji Bridge', color: Colors.green),
      MapPin(id: 'b', point: LatLng(34.891, 135.801), name: 'Obaku Station', color: Colors.green),
    ];

    final handle = tester.ensureSemantics();
    try {
      await pumpCluster(const Locale('en'), onePin);
      expect(find.bySemanticsLabel('1 stop here: Uji Bridge'), findsOneWidget);

      await pumpCluster(const Locale('en'), twoPins);
      expect(find.bySemanticsLabel('2 stops here: Uji Bridge, Obaku Station'), findsOneWidget);

      await pumpCluster(const Locale.fromSubtags(languageCode: 'zh', scriptCode: 'Hant'), twoPins);
      expect(find.bySemanticsLabel('這裡有 2 個地點：Uji Bridge, Obaku Station'), findsOneWidget);

      await pumpCluster(const Locale('ja'), twoPins);
      expect(find.bySemanticsLabel('ここに 2 件のスポット：Uji Bridge, Obaku Station'), findsOneWidget);
    } finally {
      handle.dispose();
    }
  });
}
