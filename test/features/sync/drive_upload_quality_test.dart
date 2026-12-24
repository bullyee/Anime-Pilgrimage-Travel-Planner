import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:trip_planner/core/l10n/l10n.dart';
import 'package:trip_planner/features/sync/providers/drive_upload_quality_provider.dart';
import 'package:trip_planner/features/sync/services/drive_upload_quality.dart';
import 'package:trip_planner/features/sync/widgets/drive_upload_quality_picker.dart';

void main() {
  test('the file store keeps the choice, and reads Original when there is none or it is unknown', () async {
    final dir = await Directory.systemTemp.createTemp('upload_quality');
    addTearDown(() => dir.delete(recursive: true));
    final store = FileDriveUploadQualityStore(directory: () async => dir);
    expect(await store.read(), DriveUploadQuality.original);
    await store.write(DriveUploadQuality.smallest);
    expect(await FileDriveUploadQualityStore(directory: () async => dir).read(), DriveUploadQuality.smallest);
    await File('${dir.path}/drive_upload_quality.txt').writeAsString('huge');
    expect(await store.read(), DriveUploadQuality.original);
  });

  test('the provider starts from the saved choice and saves a new one', () async {
    final store = InMemoryDriveUploadQualityStore(DriveUploadQuality.smaller);
    final container = ProviderContainer(overrides: [driveUploadQualityStoreProvider.overrideWithValue(store)]);
    addTearDown(container.dispose);

    expect(await container.read(driveUploadQualityProvider.notifier).current(), DriveUploadQuality.smaller);
    expect(container.read(driveUploadQualityProvider), DriveUploadQuality.smaller);

    await container.read(driveUploadQualityProvider.notifier).choose(DriveUploadQuality.original);
    expect(container.read(driveUploadQualityProvider), DriveUploadQuality.original);
    expect(store.value, DriveUploadQuality.original);
  });

  testWidgets('the picker shows the three choices and saves a tap', (tester) async {
    final store = InMemoryDriveUploadQualityStore();
    await tester.pumpWidget(ProviderScope(
      overrides: [driveUploadQualityStoreProvider.overrideWithValue(store)],
      child: MaterialApp(
        home: Builder(
          builder: (context) => TextButton(
            onPressed: () => showDriveUploadQualityPicker(context),
            child: const Text('open'),
          ),
        ),
      ),
    ));
    await tester.tap(find.text('open'));
    await tester.pumpAndSettle();

    expect(find.text('Frame upload quality'), findsOneWidget);
    for (final q in DriveUploadQuality.values) {
      expect(find.text(q.label), findsOneWidget);
    }
    await tester.tap(find.text('Smaller'));
    await tester.pumpAndSettle();
    expect(store.value, DriveUploadQuality.smaller);
    await tester.tap(find.text('Done'));
    await tester.pumpAndSettle();
    expect(find.text('Frame upload quality'), findsNothing);
  });

  for (final (name, locale, title, intro, original, originalDetail, smaller, smallerDetail, smallest, smallestDetail, done) in [
    (
      'zh_Hant',
      const Locale.fromSubtags(languageCode: 'zh', scriptCode: 'Hant'),
      '參考圖上傳畫質',
      '適用於你透過 Google 雲端硬碟分享到行程的參考圖，行程成員會看到此畫質的圖片。',
      '原始畫質',
      '最高畫質。長邊 1920 px 以內的圖片原檔上傳，超過則縮放至 1920 px。',
      '精簡',
      '1280 px 高畫質 JPEG。Full HD 參考圖約可節省 30% 流量。',
      '最小',
      '1280 px JPEG。Full HD 參考圖約可節省一半流量；純色區塊可能略帶 JPEG 壓縮雜訊。',
      '完成',
    ),
    (
      'ja',
      const Locale('ja'),
      '比較画像のアップロード画質',
      'Google ドライブ経由で旅のメンバーに共有する比較画像に適用されます。メンバーにはこの画質で表示されます。',
      'オリジナル',
      '最高画質。1920 px 以下の画像はそのまま、それ以上は 1920 px に縮小してアップロードします。',
      '小さめ',
      '1280 px の高画質 JPEG。フル HD 画像でデータ量を約 30% 削減します。',
      '最小',
      '1280 px の JPEG。フル HD 画像でデータ量を約半分に削減します（単色部分に圧縮ノイズが出ることがあります）。',
      '完了',
    ),
  ]) {
    testWidgets('the picker renders in $name', (tester) async {
      final store = InMemoryDriveUploadQualityStore();
      await tester.pumpWidget(ProviderScope(
        overrides: [driveUploadQualityStoreProvider.overrideWithValue(store)],
        child: MaterialApp(
          locale: locale,
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: Builder(
            builder: (context) => TextButton(
              onPressed: () => showDriveUploadQualityPicker(context),
              child: const Text('open'),
            ),
          ),
        ),
      ));
      await tester.tap(find.text('open'));
      await tester.pumpAndSettle();

      expect(find.text(title), findsOneWidget);
      expect(find.text(intro), findsOneWidget);
      expect(find.text(original), findsOneWidget);
      expect(find.text(originalDetail), findsOneWidget);
      expect(find.text(smaller), findsOneWidget);
      expect(find.text(smallerDetail), findsOneWidget);
      expect(find.text(smallest), findsOneWidget);
      expect(find.text(smallestDetail), findsOneWidget);
      await tester.tap(find.text(done));
      await tester.pumpAndSettle();
      expect(find.text(title), findsNothing);
    });
  }
}
