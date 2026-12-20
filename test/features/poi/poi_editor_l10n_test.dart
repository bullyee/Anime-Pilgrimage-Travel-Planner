import 'dart:io';
import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:image/image.dart' as img;
import 'package:trip_planner/core/l10n/l10n.dart';
import 'package:trip_planner/features/poi/screens/collage_page.dart';
import 'package:trip_planner/features/poi/screens/photo_edit_screen.dart';
import 'package:trip_planner/features/poi/services/edit_recipe.dart';

Future<void> _settleCompute(WidgetTester tester) async {
  for (var i = 0; i < 20; i++) {
    await tester.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 25)));
    await tester.pump();
  }
}

void main() {
  late Directory tempDir;
  late File samplePng;
  late Uint8List pngBytes;

  setUp(() {
    tempDir = Directory.systemTemp.createTempSync('poi_editor_l10n_');
    samplePng = File('${tempDir.path}/sample.png');
    pngBytes = img.encodePng(img.Image(width: 4, height: 4));
    samplePng.writeAsBytesSync(pngBytes);
  });

  tearDown(() {
    if (tempDir.existsSync()) tempDir.deleteSync(recursive: true);
  });

  Widget wrapApp(Widget home, {Locale? locale}) => ProviderScope(
        child: MaterialApp(
          locale: locale,
          localizationsDelegates: locale == null ? null : AppLocalizations.localizationsDelegates,
          supportedLocales: locale == null ? const [Locale('en')] : AppLocalizations.supportedLocales,
          home: home,
        ),
      );

  group('poi editor localizations unit checks', () {
    test('parameterized and helper keys match en, zh_Hant, zh, and ja', () {
      final en = lookupAppLocalizations(const Locale('en'));
      final zhHant = lookupAppLocalizations(const Locale.fromSubtags(languageCode: 'zh', scriptCode: 'Hant'));
      final zh = lookupAppLocalizations(const Locale('zh'));
      final ja = lookupAppLocalizations(const Locale('ja'));

      expect(en.photoEditMatchFailed('err'), 'Match failed: err');
      expect(en.photoEditPickImageFailed('denied'), 'Could not pick image: denied');
      expect(en.collageCutoutWebUnsupported, 'AI character cutout is not supported on Web; try Direct overlay.');
      expect(en.photoEditThisPlaceFrames, "This place's anime frames");
      expect(en.photoEditAPlaceFrames, "A place's anime frames");
      expect(en.photoEditPlaceFramesSubtitle, 'The photo is also saved to that place.');
      expect(en.photoEditPickGalleryRef, 'Pick a reference from the gallery');
      expect(en.photoEditFrameUnavailable, 'Frame not available.');
      expect(en.photoEditNoChanges, 'No changes to save.');
      expect(en.photoEditSavingBackground, 'Saving in the background…');
      expect(en.photoEditRotateRefTooltip, 'Rotate reference 90°');
      expect(en.photoEditResetOverlayTooltip, 'Reset overlay');
      expect(en.photoEditHideOverlayTooltip, 'Hide reference overlay');
      expect(en.photoEditShowOverlayTooltip, 'Show reference overlay');

      expect(zhHant.photoEditMatchFailed('err'), '色調匹配失敗：err');
      expect(zhHant.photoEditPickImageFailed('denied'), '無法選擇圖片：denied');
      expect(zhHant.collageCutoutWebUnsupported, '網頁版不支援 AI 人物去背，請改用「疊圖」功能。');
      expect(zhHant.photoEditThisPlaceFrames, '這個地點的動漫參考圖');
      expect(zhHant.photoEditAPlaceFrames, '選擇地點的動漫參考圖');
      expect(zhHant.photoEditPlaceFramesSubtitle, '照片也會一併儲存到該地點。');
      expect(zhHant.photoEditPickGalleryRef, '從相簿選擇參考圖');
      expect(zhHant.photoEditFrameUnavailable, '無法取得此參考圖。');
      expect(zhHant.photoEditNoChanges, '沒有需要儲存的變更。');
      expect(zhHant.photoEditSavingBackground, '正在背景儲存…');
      expect(zhHant.photoEditRotateRefTooltip, '將參考圖旋轉 90°');
      expect(zhHant.photoEditResetOverlayTooltip, '重設疊圖');
      expect(zhHant.photoEditHideOverlayTooltip, '隱藏參考圖疊層');
      expect(zhHant.photoEditShowOverlayTooltip, '顯示參考圖疊層');

      expect(zh.photoEditMatchFailed('err'), zhHant.photoEditMatchFailed('err'));
      expect(zh.collageCutoutWebUnsupported, zhHant.collageCutoutWebUnsupported);

      expect(ja.photoEditMatchFailed('err'), '色合わせに失敗しました：err');
      expect(ja.photoEditPickImageFailed('denied'), '画像を選択できませんでした：denied');
      expect(ja.collageCutoutWebUnsupported, 'Web 版では AI キャラクター切り抜きに対応していません。「重ね合わせ」をお試しください。');
      expect(ja.photoEditThisPlaceFrames, 'この場所の比較画像');
      expect(ja.photoEditAPlaceFrames, '場所の比較画像');
      expect(ja.photoEditPlaceFramesSubtitle, '写真もその場所に保存されます。');
      expect(ja.photoEditPickGalleryRef, 'ギャラリーから比較画像を選ぶ');
      expect(ja.photoEditFrameUnavailable, '比較画像を利用できません。');
      expect(ja.photoEditNoChanges, '保存する変更はありません。');
      expect(ja.photoEditSavingBackground, 'バックグラウンドで保存中…');
      expect(ja.photoEditRotateRefTooltip, '比較画像を 90° 回転');
      expect(ja.photoEditResetOverlayTooltip, '重ね合わせをリセット');
      expect(ja.photoEditHideOverlayTooltip, '比較画像の重ね合わせを隠す');
      expect(ja.photoEditShowOverlayTooltip, '比較画像の重ね合わせを表示');
    });
  });

  for (final (
        name,
        locale,
        noPlace,
        save,
        backTip,
        undoTip,
        redoTip,
        reference,
        matchColorBtn,
        brightness,
        sharpness,
        rotate,
        crop,
        compose,
        confirm,
        cancelEditTip,
        straighten,
        rotLeft,
        rotRight,
        flipH,
        flipV,
        done,
        cancelRotateTip,
        cropFree,
        cropOriginal,
        cancelCropTip,
        backToAdjustTip,
        compare,
        cutout,
        overlay,
        compareLayout,
        sideBySideTip,
        stackedTip,
      ) in [
    (
      'en (no delegates)',
      null,
      'No place',
      'Save',
      'Back',
      'Undo',
      'Redo',
      'Reference',
      'Match\nColor',
      'Brightness',
      'Sharpness',
      'Rotate',
      'Crop',
      'Compose',
      'Confirm',
      'Cancel edit',
      'Straighten',
      '90° left',
      '90° right',
      'Flip ↔',
      'Flip ↕',
      'Done',
      'Cancel rotate',
      'Free',
      'Original',
      'Cancel crop',
      'Back to Adjust',
      'Compare',
      'Cutout',
      'Overlay',
      'Compare layout',
      'Side by side',
      'Stacked',
    ),
    (
      'zh_Hant',
      const Locale.fromSubtags(languageCode: 'zh', scriptCode: 'Hant'),
      '未指定地點',
      '儲存',
      '返回',
      '復原',
      '重做',
      '參考圖',
      '色調\n匹配',
      '亮度',
      '銳利度',
      '旋轉',
      '裁切',
      '拼貼合成',
      '確認',
      '取消編輯',
      '拉直',
      '向左 90°',
      '向右 90°',
      '水平翻轉',
      '垂直翻轉',
      '完成',
      '取消旋轉',
      '自由',
      '原始比例',
      '取消裁切',
      '返回調整',
      '對比',
      '去背',
      '疊圖',
      '對比版面',
      '左右並排',
      '上下堆疊',
    ),
    (
      'ja',
      const Locale('ja'),
      '場所なし',
      '保存',
      '戻る',
      '元に戻す',
      'やり直す',
      '比較画像',
      '色合わせ',
      '明るさ',
      'シャープ',
      '回転',
      'トリミング',
      '合成',
      '確定',
      '編集をキャンセル',
      '傾き補正',
      '左に 90°',
      '右に 90°',
      '左右反転',
      '上下反転',
      '完了',
      '回転をキャンセル',
      '自由',
      '元の比率',
      'トリミングをキャンセル',
      '調整に戻る',
      '比較',
      '切り抜き',
      '重ね合わせ',
      '比較レイアウト',
      '左右に並べる',
      '上下に並べる',
    ),
  ]) {
    testWidgets('PhotoEditScreen renders main, edit, rotate, and crop modes in $name', (tester) async {
      tester.view.physicalSize = const Size(2400, 2400);
      tester.view.devicePixelRatio = 3;
      addTearDown(tester.view.reset);

      await tester.pumpWidget(wrapApp(PhotoEditScreen(sourcePath: samplePng.path), locale: locale));
      await _settleCompute(tester);

      expect(find.text(noPlace), findsOneWidget);
      expect(find.text(save), findsOneWidget);
      expect(find.byTooltip(backTip), findsOneWidget);
      expect(find.byTooltip(undoTip), findsOneWidget);
      expect(find.byTooltip(redoTip), findsOneWidget);

      expect(find.text(reference), findsOneWidget);
      expect(find.text(matchColorBtn), findsOneWidget);
      expect(find.text(brightness), findsOneWidget);
      expect(find.text(sharpness), findsOneWidget);
      expect(find.text(rotate), findsOneWidget);
      expect(find.text(crop), findsOneWidget);
      expect(find.text(compose), findsOneWidget);

      // Edit submode (Brightness).
      await tester.tap(find.text(brightness));
      await tester.pumpAndSettle();
      expect(find.text(confirm), findsOneWidget);
      expect(find.byTooltip(cancelEditTip), findsOneWidget);
      await tester.tap(find.byTooltip(cancelEditTip));
      await tester.pumpAndSettle();

      // Rotate mode.
      await tester.tap(find.text(rotate));
      await tester.pumpAndSettle();
      expect(find.text(straighten), findsOneWidget);
      expect(find.text(rotLeft), findsOneWidget);
      expect(find.text(rotRight), findsOneWidget);
      expect(find.text(flipH), findsOneWidget);
      expect(find.text(flipV), findsOneWidget);
      expect(find.text(done), findsOneWidget);
      await tester.tap(find.byTooltip(cancelRotateTip));
      await tester.pumpAndSettle();

      // Crop mode.
      await tester.tap(find.text(crop));
      await tester.pumpAndSettle();
      expect(find.text(cropFree), findsOneWidget);
      expect(find.text(cropOriginal), findsOneWidget);
      expect(find.text(done), findsOneWidget);
      await tester.tap(find.byTooltip(cancelCropTip));
      await tester.pumpAndSettle();
    });

    testWidgets('CollagePage renders tools and compare bar in $name', (tester) async {
      tester.view.physicalSize = const Size(2400, 2400);
      tester.view.devicePixelRatio = 3;
      addTearDown(tester.view.reset);

      await tester.pumpWidget(wrapApp(
        CollagePage(
          basePreview: pngBytes,
          sourcePath: samplePng.path,
          recipe: const EditRecipe(),
          referencePath: samplePng.path,
          onBack: () {},
        ),
        locale: locale,
      ));
      await _settleCompute(tester);

      expect(find.text(compose), findsOneWidget);
      expect(find.text(save), findsOneWidget);
      expect(find.text(compare), findsOneWidget);
      expect(find.text(cutout), findsOneWidget);
      expect(find.text(overlay), findsOneWidget);
      expect(find.byTooltip(backToAdjustTip), findsOneWidget);
      expect(find.byTooltip(undoTip), findsOneWidget);
      expect(find.byTooltip(redoTip), findsOneWidget);

      await tester.tap(find.text(compare));
      await tester.pumpAndSettle();
      expect(find.text(compareLayout), findsOneWidget);
      expect(find.byTooltip(sideBySideTip), findsOneWidget);
      expect(find.byTooltip(stackedTip), findsOneWidget);
    });
  }
}
