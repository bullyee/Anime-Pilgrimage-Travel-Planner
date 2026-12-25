import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:image/image.dart' as img;
import 'package:trip_planner/core/l10n/l10n.dart';
import 'package:trip_planner/features/anime/screens/cutout_editor_screen.dart';
import 'package:trip_planner/features/anime/services/isnet_model_store.dart';
import 'package:trip_planner/features/anime/widgets/isnet_cutout_panel.dart';
import 'package:trip_planner/features/anime/widgets/mlkit_cutout_panel.dart';

class _FakeModelStore extends IsnetModelStore {
  final bool ready;
  final Object? downloadError;

  _FakeModelStore({required this.ready, this.downloadError});

  @override
  Future<bool> isReady() async => ready;

  @override
  Future<File> ensure({void Function(int received, int? total)? onProgress}) async {
    if (downloadError != null) throw downloadError!;
    throw UnsupportedError('Unexpected ensure call in test');
  }
}

Future<void> _settleIo(WidgetTester tester) async {
  for (var i = 0; i < 10; i++) {
    await tester.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 20)));
    await tester.pump();
  }
}

void main() {
  late Directory tempDir;
  late File samplePng;

  setUp(() {
    tempDir = Directory.systemTemp.createTempSync('cutout_l10n_');
    samplePng = File('${tempDir.path}/sample.png');
    samplePng.writeAsBytesSync(img.encodePng(img.Image(width: 4, height: 4)));
  });

  tearDown(() {
    if (tempDir.existsSync()) tempDir.deleteSync(recursive: true);
  });

  Widget wrap(Widget child, {Locale? locale}) => MaterialApp(
        locale: locale,
        localizationsDelegates: locale == null ? null : AppLocalizations.localizationsDelegates,
        supportedLocales: locale == null ? const [Locale('en')] : AppLocalizations.supportedLocales,
        home: Scaffold(body: child),
      );

  group('cutout localizations unit checks', () {
    test('parameterized and plural keys match en, zh_Hant, zh, and ja', () {
      final en = lookupAppLocalizations(const Locale('en'));
      final zhHant = lookupAppLocalizations(const Locale.fromSubtags(languageCode: 'zh', scriptCode: 'Hant'));
      final zh = lookupAppLocalizations(const Locale('zh'));
      final ja = lookupAppLocalizations(const Locale('ja'));

      expect(en.cutoutDownloadingModelProgress(42), 'Downloading AI model… 42%');
      expect(en.cutoutMlkitSubjectsFound(1), '1 subject — tap one below.');
      expect(en.cutoutMlkitSubjectsFound(3), '3 subjects — tap one below.');
      expect(en.cutoutMlkitModelDownloading,
          'Google ML Kit is downloading the segmentation model in the background — please retry in a few seconds.');
      expect(en.cutoutMlkitFailed('oops'), 'Cutout failed: oops');
      expect(en.cutoutEdgeRefine, 'Edge refine');
      expect(en.cutoutGuidedFilter, 'Guided filter (edge-snap)');
      expect(en.cutoutKeepMore, 'Keep more');
      expect(en.cutoutFillHoles, 'Fill holes');
      expect(en.cutoutErode, 'Erode');
      expect(en.cutoutFeather, 'Feather');
      expect(en.cutoutWebUnavailable,
          'On-device AI character cutout is available in the Android, iOS, and desktop apps.');

      expect(zhHant.cutoutDownloadingModelProgress(42), '正在下載 AI 模型… 42%');
      expect(zhHant.cutoutMlkitSubjectsFound(1), '偵測到 1 個主體——請點選下方項目。');
      expect(zhHant.cutoutMlkitSubjectsFound(3), '偵測到 3 個主體——請點選下方項目。');
      expect(zhHant.cutoutMlkitModelDownloading, contains('Google ML Kit 正在背景下載去背模型'));
      expect(zhHant.cutoutMlkitFailed('oops'), '去背失敗：oops');
      expect(zhHant.cutoutEdgeRefine, '修毛邊');
      expect(zhHant.cutoutGuidedFilter, '導向濾波（貼合邊緣）');
      expect(zhHant.cutoutKeepMore, '多保留');
      expect(zhHant.cutoutFillHoles, '填補空洞');
      expect(zhHant.cutoutErode, '內縮');
      expect(zhHant.cutoutFeather, '羽化');
      expect(zhHant.cutoutWebUnavailable, contains('Android、iOS 或桌面版 App'));

      // zh mirrors zh_Hant.
      expect(zh.cutoutTitle, zhHant.cutoutTitle);
      expect(zh.cutoutDownloadingModelProgress(42), zhHant.cutoutDownloadingModelProgress(42));
      expect(zh.cutoutMlkitSubjectsFound(2), zhHant.cutoutMlkitSubjectsFound(2));

      expect(ja.cutoutDownloadingModelProgress(42), 'AI モデルをダウンロード中… 42%');
      expect(ja.cutoutMlkitSubjectsFound(1), '被写体を 1 件検出 — 下から選択してください。');
      expect(ja.cutoutMlkitSubjectsFound(3), '被写体を 3 件検出 — 下から選択してください。');
      expect(ja.cutoutMlkitModelDownloading, contains('Google ML Kit がバックグラウンドで切り抜きモデルをダウンロード中'));
      expect(ja.cutoutMlkitFailed('oops'), '切り抜きに失敗しました：oops');
      expect(ja.cutoutEdgeRefine, 'エッジ補正');
      expect(ja.cutoutGuidedFilter, 'ガイデッドフィルタ（輪郭吸着）');
      expect(ja.cutoutKeepMore, '多めに残す');
      expect(ja.cutoutFillHoles, '穴埋め');
      expect(ja.cutoutErode, '収縮');
      expect(ja.cutoutFeather, 'ぼかし');
      expect(ja.cutoutWebUnavailable, contains('Android・iOS・デスクトップアプリ'));
    });
  });

  for (final (
        name,
        locale,
        title,
        useCutout,
        downloadBtn,
        downloadNote,
        clearBox,
        readyHint,
        cutOutBtn,
        tipBox,
        tipAdd,
        tipErase,
        downloadFailPrefix,
      ) in [
    (
      'en (no delegates)',
      null,
      'Cut out character',
      'Use cutout',
      'Download AI model (~176 MB)',
      'One-time download for the isnet engine. Or use the ML Kit engine — no download needed.',
      'Clear box',
      'Optionally box the object, then "Cut out".',
      'Cut out',
      'Box',
      'Add',
      'Erase',
      'Download failed: network down',
    ),
    (
      'en',
      const Locale('en'),
      'Cut out character',
      'Use cutout',
      'Download AI model (~176 MB)',
      'One-time download for the isnet engine. Or use the ML Kit engine — no download needed.',
      'Clear box',
      'Optionally box the object, then "Cut out".',
      'Cut out',
      'Box',
      'Add',
      'Erase',
      'Download failed: network down',
    ),
    (
      'zh_Hant',
      const Locale.fromSubtags(languageCode: 'zh', scriptCode: 'Hant'),
      '人物去背',
      '使用去背圖',
      '下載 AI 模型（約 176 MB）',
      'isnet 引擎僅需下載一次；也可改用 ML Kit 引擎（免下載）。',
      '清除選框',
      '可先框選目標範圍，再點選「開始去背」。',
      '開始去背',
      '框選',
      '新增',
      '擦除',
      '下載失敗：network down',
    ),
    (
      'ja',
      const Locale('ja'),
      'キャラクター切り抜き',
      '切り抜きを使う',
      'AI モデルをダウンロード（約 176 MB）',
      'isnet エンジン用の初回ダウンロードです。ML Kit エンジンならダウンロード不要で使えます。',
      '枠をクリア',
      '必要に応じて対象を枠で囲んでから「切り抜く」を押してください。',
      '切り抜く',
      '枠選択',
      '追加',
      '消去',
      'ダウンロードに失敗しました：network down',
    ),
  ]) {
    testWidgets('CutoutEditorScreen renders in $name when model not ready', (tester) async {
      await tester.pumpWidget(MaterialApp(
        locale: locale,
        localizationsDelegates: locale == null ? null : AppLocalizations.localizationsDelegates,
        supportedLocales: locale == null ? const [Locale('en')] : AppLocalizations.supportedLocales,
        home: CutoutEditorScreen(
          sourcePath: samplePng.path,
          modelStore: _FakeModelStore(ready: false),
        ),
      ));
      await _settleIo(tester);

      expect(find.text(title), findsOneWidget);
      expect(find.text(useCutout), findsOneWidget);
      expect(find.text(downloadBtn), findsOneWidget);
      expect(find.text(downloadNote), findsOneWidget);
      expect(find.text(clearBox), findsOneWidget);
      expect(find.text(readyHint), findsOneWidget);
    });

    testWidgets('IsnetCutoutPanel renders in $name when model ready and on download failure', (tester) async {
      await tester.pumpWidget(wrap(
        IsnetCutoutPanel(
          source: samplePng,
          modelStore: _FakeModelStore(ready: true),
          onResult: (_) {},
        ),
        locale: locale,
      ));
      await _settleIo(tester);

      expect(find.text(cutOutBtn), findsOneWidget);
      expect(find.byTooltip(tipBox), findsOneWidget);
      expect(find.byTooltip(tipAdd), findsOneWidget);
      expect(find.byTooltip(tipErase), findsOneWidget);

      await tester.pumpWidget(wrap(
        IsnetCutoutPanel(
          key: const ValueKey('fail-panel'),
          source: samplePng,
          modelStore: _FakeModelStore(ready: false, downloadError: 'network down'),
          onResult: (_) {},
        ),
        locale: locale,
      ));
      await _settleIo(tester);
      await tester.tap(find.text(downloadBtn));
      await _settleIo(tester);

      expect(find.textContaining(downloadFailPrefix), findsOneWidget);
    });

    testWidgets('MlkitCutoutPanel renders in $name', (tester) async {
      await tester.pumpWidget(wrap(
        MlkitCutoutPanel(
          source: samplePng,
          onResult: (_) {},
        ),
        locale: locale,
      ));
      await _settleIo(tester);

      expect(find.text(cutOutBtn), findsOneWidget);
      expect(find.text(clearBox), findsOneWidget);
      expect(find.text(readyHint), findsOneWidget);
    });
  }
}
