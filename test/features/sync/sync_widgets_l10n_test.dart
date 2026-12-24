import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:trip_planner/core/l10n/l10n.dart';
import 'package:trip_planner/features/sync/services/drive_frame_cleanup.dart';
import 'package:trip_planner/features/sync/services/frame_transfer_queue.dart';
import 'package:trip_planner/features/sync/services/transfer_foreground_service.dart';
import 'package:trip_planner/features/sync/widgets/drive_cleanup_flow.dart';
import 'package:trip_planner/features/sync/widgets/frame_transfer_widgets.dart';
import 'package:trip_planner/shared/theme/app_theme.dart';

import 'fake_transfer_service.dart';

void main() {
  group('formatDriveCleanupResult', () {
    test('matches DriveCleanupResult.text in en and localizes in zh_Hant, zh, and ja', () {
      final en = lookupAppLocalizations(const Locale('en'));
      final zhHant = lookupAppLocalizations(const Locale.fromSubtags(languageCode: 'zh', scriptCode: 'Hant'));
      final zh = lookupAppLocalizations(const Locale('zh'));
      final ja = lookupAppLocalizations(const Locale('ja'));

      const empty = DriveCleanupResult();
      const single = DriveCleanupResult(deleted: 1, framesReset: 1);
      const many = DriveCleanupResult(deleted: 2, framesReset: 2, keptInUse: 2);

      for (final r in [empty, single, many]) {
        expect(formatDriveCleanupResult(r, en), r.text);
      }

      expect(formatDriveCleanupResult(empty, zhHant), '你的 Google 雲端硬碟裡已沒有待移除的項目。');
      expect(formatDriveCleanupResult(single, zhHant), '已從你的 Google 雲端硬碟移除 1 個項目。 有 1 張參考圖現已改為僅保存在此手機。');
      expect(
        formatDriveCleanupResult(many, zhHant),
        '已從你的 Google 雲端硬碟移除 2 個項目。 有 2 張參考圖現已改為僅保存在此手機。 另有 2 張圖片因其他共用行程仍在使用而予以保留。',
      );
      expect(formatDriveCleanupResult(many, zh), formatDriveCleanupResult(many, zhHant));

      expect(formatDriveCleanupResult(empty, ja), 'Google ドライブに削除対象は残っていませんでした。');
      expect(formatDriveCleanupResult(single, ja), 'Google ドライブから 1 件を削除しました。 比較画像 1 枚はこの端末のみに保存された状態になりました。');
      expect(
        formatDriveCleanupResult(many, ja),
        'Google ドライブから 2 件を削除しました。 比較画像 2 枚はこの端末のみに保存された状態になりました。 他の共有中の旅で使用されているため、画像 2 枚はそのまま残しました。',
      );
    });
  });

  for (final (
        name,
        locale,
        removeAllTitle,
        removeAllBodySnippet,
        cancelLabel,
        removeAllBtn,
        uploadHeadline,
        downloadHeadline,
        waitingSuffix,
        cancellingLabel,
        countText,
        moreText,
        resumeLabel,
        dismissTooltip,
      ) in [
    (
      'zh_Hant',
      const Locale.fromSubtags(languageCode: 'zh', scriptCode: 'Hant'),
      '要移除我所有的共享參考圖嗎？',
      '共用行程的成員若未事先離線下載',
      '取消',
      '全部移除',
      '正在上傳參考圖至 Google 雲端硬碟',
      '正在下載參考圖',
      ' · 等待中',
      '正在取消…',
      '3 / 10',
      '另有 2 項',
      '繼續',
      '關閉',
    ),
    (
      'ja',
      const Locale('ja'),
      '共有した比較画像をすべて削除しますか？',
      '共有中の旅のメンバーがオフライン保存していない場合',
      'キャンセル',
      'すべて削除',
      'Google ドライブへ比較画像をアップロード中',
      '比較画像をダウンロード中',
      ' · 待機中',
      'キャンセル中…',
      '3 / 10',
      'ほか 2 件',
      '再開',
      '閉じる',
    ),
  ]) {
    testWidgets('confirmAndRemoveAllSharedFrames dialog renders in $name', (tester) async {
      await tester.pumpWidget(ProviderScope(
        child: MaterialApp(
          theme: AppTheme.light,
          locale: locale,
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: Consumer(
            builder: (context, ref, _) => Scaffold(
              body: TextButton(
                onPressed: () => confirmAndRemoveAllSharedFrames(context, ref),
                child: const Text('open'),
              ),
            ),
          ),
        ),
      ));
      await tester.tap(find.text('open'));
      await tester.pumpAndSettle();

      expect(find.text(removeAllTitle), findsOneWidget);
      expect(find.textContaining(removeAllBodySnippet), findsOneWidget);
      expect(find.text(removeAllBtn), findsOneWidget);
      await tester.tap(find.text(cancelLabel));
      await tester.pumpAndSettle();
      expect(find.text(removeAllTitle), findsNothing);
    });

    testWidgets('TransferJobStrip and TransferNoticeTile render in $name', (tester) async {
      const running = TransferJobView(id: 'j1', kind: TransferKind.driveUpload, tripId: 't1', tripTitle: 'Uji', done: 3, total: 10);
      const queued = TransferJobView(id: 'j2', kind: TransferKind.download, tripId: 't1', tripTitle: 'Uji');
      const cancelling = TransferJobView(
        id: 'j3',
        kind: TransferKind.packImport,
        tripId: 't1',
        tripTitle: 'Uji',
        cancelling: true,
      );
      const notice = TransferNotice(
        id: 'n1',
        kind: TransferKind.driveUpload,
        tripId: 't1',
        tripTitle: 'Uji',
        type: TransferNoticeType.resumable,
        message: 'Paused',
      );

      await tester.pumpWidget(ProviderScope(
        child: MaterialApp(
          theme: AppTheme.light,
          locale: locale,
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: Scaffold(
            body: Column(
              children: [
                const TransferJobStrip(job: running),
                const TransferJobStrip(job: queued, queued: true),
                const TransferJobStrip(job: cancelling),
                TransferNoticeTile(notice: notice, onResume: () {}),
              ],
            ),
          ),
        ),
      ));
      await tester.pump();

      expect(find.text(uploadHeadline), findsOneWidget);
      expect(find.text(countText), findsOneWidget);
      expect(find.text('$downloadHeadline$waitingSuffix'), findsOneWidget);
      expect(find.text(cancellingLabel), findsOneWidget);
      expect(find.text(cancelLabel), findsNWidgets(2));
      expect(find.text(resumeLabel), findsOneWidget);
      expect(find.byTooltip(dismissTooltip), findsOneWidget);
    });

    testWidgets('TransferStatusOverlay renders queued count in $name', (tester) async {
      final gate1 = Completer<void>();
      final gate2 = Completer<void>();
      final gate3 = Completer<void>();
      final container = ProviderContainer(overrides: [
        transferForegroundServiceProvider.overrideWithValue(FakeTransferService()),
        transferJournalProvider.overrideWithValue(InMemoryTransferJournal()),
        appVisibleProvider.overrideWithValue(() => true),
      ]);
      addTearDown(container.dispose);

      await tester.pumpWidget(UncontrolledProviderScope(
        container: container,
        child: MaterialApp(
          theme: AppTheme.light,
          locale: locale,
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          builder: (context, child) => TransferStatusOverlay(child: child!),
          home: const Scaffold(body: Text('Home')),
        ),
      ));

      final queue = container.read(frameTransferQueueProvider.notifier);
      queue.enqueue(TransferJobSpec(
        kind: TransferKind.download,
        tripId: 't1',
        tripTitle: 'Uji',
        run: (ctx) async {
          ctx.progress(3, 10);
          await gate1.future;
          return 'ok';
        },
      ));
      queue.enqueue(TransferJobSpec(
        kind: TransferKind.driveUpload,
        tripId: 't2',
        tripTitle: 'Kyoto',
        run: (_) async {
          await gate2.future;
          return 'ok';
        },
      ));
      queue.enqueue(TransferJobSpec(
        kind: TransferKind.packImport,
        tripId: 't3',
        tripTitle: 'Nara',
        run: (_) async {
          await gate3.future;
          return 'ok';
        },
      ));
      await tester.pump();
      await tester.pump();

      expect(find.text('$downloadHeadline · $countText · $moreText'), findsOneWidget);
      expect(find.text(cancelLabel), findsOneWidget);

      gate1.complete();
      gate2.complete();
      gate3.complete();
      await tester.pump();
      await tester.pump(const Duration(seconds: 6));
    });
  }
}
