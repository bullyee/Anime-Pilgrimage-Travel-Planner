// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Japanese (`ja`).
class AppLocalizationsJa extends AppLocalizations {
  AppLocalizationsJa([String locale = 'ja']) : super(locale);

  @override
  String get appTitle => '聖地巡礼プランナー';

  @override
  String get navHome => 'ホーム';

  @override
  String get navTrips => '旅行';

  @override
  String get navLibrary => 'ライブラリ';

  @override
  String get navPhotos => '写真';

  @override
  String get navShoot => '撮影';

  @override
  String get commonCancel => 'キャンセル';

  @override
  String get commonDone => '完了';

  @override
  String get commonClear => '消去';

  @override
  String get commonDelete => '削除';

  @override
  String get settingsTitle => '設定';

  @override
  String get settingsSectionApp => 'アプリ';

  @override
  String get settingsSectionAccount => 'アカウント';

  @override
  String get settingsSectionData => 'データ管理';

  @override
  String get settingsSectionAbout => 'このアプリについて';

  @override
  String get settingsLanguage => '言語';

  @override
  String get settingsLanguageSystem => 'システム設定に従う';

  @override
  String get settingsLanguageSystemSubtitle => '端末の言語設定に従います。未対応の言語は英語で表示されます。';

  @override
  String get settingsLanguageDialogTitle => '言語を選択';

  @override
  String settingsSignInFailed(String error) {
    return 'ログインできませんでした：$error';
  }

  @override
  String get settingsSignedOut => 'ログアウトしました。';

  @override
  String settingsSignOutFailed(String error) {
    return 'ログアウトできませんでした：$error';
  }

  @override
  String get settingsNotSignedInTitle => '未ログイン';

  @override
  String get settingsNotSignedInSubtitle =>
      'ログインは旅行の共有にのみ必要です。その他の機能はアカウント不要で使えます。';

  @override
  String get settingsSignInButton => 'ログイン';

  @override
  String get settingsSignedInFallbackTitle => 'ログイン済み';

  @override
  String get settingsGoogleAccountSubtitle => 'Google アカウント（共有旅行用）';

  @override
  String get settingsSignOutTitle => 'ログアウト';

  @override
  String get settingsSignOutSubtitle =>
      '共有旅行の同期はログイン中のみ有効です。ライブラリや非公開の旅行には不要です。';

  @override
  String get settingsFrameUploadQualityTitle => '比較画像のアップロード画質';

  @override
  String get settingsDriveRemoveTitle => 'Google ドライブから共有比較画像を削除';

  @override
  String get settingsDriveRemoveSubtitle =>
      'このアプリがドライブに保存したすべての比較画像を削除します。リンクは無効になり、他のメンバーの未ダウンロード画像も取得できなくなります。';

  @override
  String settingsDriveRemovalsWaiting(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count 件の削除が待機中です。Google ドライブへ接続でき次第完了します。',
      one: '1 件の削除が待機中です。Google ドライブへ接続でき次第完了します。',
    );
    return '$_temp0';
  }

  @override
  String get settingsBackupTitle => 'ファイルへバックアップ';

  @override
  String get settingsBackupSubtitle =>
      'ライブラリ（写真や比較画像を含む）と非公開の旅行を 1 つのファイルに保存します。';

  @override
  String get settingsRestoreTitle => 'ファイルから復元';

  @override
  String get settingsRestoreSubtitle =>
      'バックアップ内のこの端末にない項目のみを追加します。現在のデータは変更されません。';

  @override
  String get settingsYourDataTitle => 'スポット・旅行・写真・比較画像';

  @override
  String get settingsMapTilesTitle => '地図タイルキャッシュ';

  @override
  String settingsMapTilesSubtitle(String size) {
    return '過去 14 日間に表示した地図をオフライン表示用に保持しています。\n$size';
  }

  @override
  String get settingsCutoutModelTitle => '切り抜きモデル';

  @override
  String settingsCutoutModelSubtitle(String size) {
    return 'キャラクター切り抜き合成用（初回利用時にダウンロード）。\n$size';
  }

  @override
  String get settingsStorageError => '計測できませんでした';

  @override
  String get settingsStorageMeasuring => '計測中…';

  @override
  String get settingsSizeUnder1Mb => '1 MB 未満';

  @override
  String get settingsSizeLessThan1Mb => '1 MB 未満';

  @override
  String get settingsClearMapTilesDialogTitle => '地図タイルを消去しますか？';

  @override
  String settingsClearMapTilesDialogBody(String size) {
    return '$size の空き容量を確保します。次回地図を表示するときに再度読み込むため、それまで通信が必要です。';
  }

  @override
  String get settingsDeleteModelDialogTitle => '切り抜きモデルを削除しますか？';

  @override
  String settingsDeleteModelDialogBody(String size) {
    return '$size の空き容量を確保します。次回「キャラクター切り抜き」を使う際に再ダウンロード（約 176 MB）されます。';
  }

  @override
  String settingsVersion(String version) {
    return 'バージョン $version';
  }

  @override
  String get settingsAboutAnitabiTitle => 'スポット・比較画像提供：Anitabi';

  @override
  String get settingsAboutAnitabiSubtitle =>
      'anitabi.cn（CC BY-NC-SA 4.0：無料利用・商用販売不可）';

  @override
  String get settingsAboutOsmTitle => '地図データ：OpenStreetMap';

  @override
  String get settingsAboutOsmSubtitle => '© OpenStreetMap contributors';

  @override
  String get settingsAboutBangumiTitle => 'アニメ検索：Bangumi 番組計画';

  @override
  String get settingsAboutBangumiSubtitle => 'bgm.tv';

  @override
  String get settingsPrivacyPolicy => 'プライバシーポリシー';

  @override
  String get settingsSourceCode => 'ソースコードとリリース';

  @override
  String get settingsOpenSourceLicences => 'オープンソースライセンス';

  @override
  String get placeTitleFallback => '場所';

  @override
  String get placeGone => 'この場所は旅程から外れています。';

  @override
  String get libraryPlaceGone => 'この場所はもうライブラリにありません。';

  @override
  String placeSpotCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count か所',
    );
    return '$_temp0';
  }

  @override
  String placeShotCount(int count) {
    return '撮影済み $count';
  }

  @override
  String placeFilterAll(int count) {
    return 'すべて $count';
  }

  @override
  String placeFilterNotShot(int count) {
    return '未撮影 $count';
  }

  @override
  String get placeNearestFirst => '近い順';

  @override
  String get placeAllShot => 'ここはすべて撮影済みです。';

  @override
  String get placeNoSpots => 'スポットがありません。';

  @override
  String get placeSpotShot => '撮影済み';

  @override
  String get placeSpotNotShot => '未撮影';

  @override
  String placeFrameCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '比較画像 $count 枚',
    );
    return '$_temp0';
  }

  @override
  String get placeFrameNotShotLabel => '比較画像、未撮影';

  @override
  String get placeFrameShotLabel => 'この比較画像に合わせて撮った写真';

  @override
  String get placeDetails => '詳細';

  @override
  String get placeFoldBannerText => 'グループは一つの場所になり、中の各スポットは撮影位置になりました。';

  @override
  String get placeFoldBannerAction => '場所に変換';

  @override
  String get placeFoldConfirmTitle => 'グループを場所に変換しますか？';

  @override
  String get placeFoldConfirmBody =>
      '各グループはグループ名の一つのスポットにまとまります。中のスポットの比較画像・日程・ラベルはそこへ移り、比較画像ごとに撮影位置が残ります。旅程のメンバー全員に反映されます。';

  @override
  String placeFoldDone(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count か所の場所にまとめました。',
    );
    return '$_temp0';
  }

  @override
  String get placeFoldNeedsSignIn => '共有旅程を変更するにはログインしてください。';

  @override
  String get placeFoldNeedsSync => '未同期の変更があります。同期が終わってからもう一度お試しください。';

  @override
  String placeFoldFailed(String error) {
    return 'グループを場所に変換できませんでした：$error';
  }

  @override
  String placeFilterNearby(int count) {
    return '近く $count';
  }

  @override
  String get placeNoneNearby => '60 m 以内に撮影位置はありません。';

  @override
  String get placeEstimated => '位置は推定';

  @override
  String get placeSpotsHeading => '撮影位置';

  @override
  String get placeSpotsHint => '撮影位置ごとに、そこで撮る比較画像が並びます';

  @override
  String get placeNotesHeading => 'メモ';

  @override
  String get placeNotesHint => 'アクセス、営業時間、撮る時間帯…';

  @override
  String get placeOpenInMaps => 'Google マップで開く';

  @override
  String placeDistanceAway(String distance) {
    return 'ここから $distance';
  }

  @override
  String placeCompass(String dir) {
    String _temp0 = intl.Intl.selectLogic(dir, {
      'n': '北',
      'ne': '北東',
      'e': '東',
      'se': '南東',
      's': '南',
      'sw': '南西',
      'w': '西',
      'nw': '北西',
      'other': '',
    });
    return '$_temp0';
  }

  @override
  String placeSpotWay(String direction, String distance) {
    return '$directionへ $distance';
  }

  @override
  String placeStartShooting(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '撮影を始める · 未撮影 $count 枚',
    );
    return '$_temp0';
  }

  @override
  String get placeSeePhotos => 'ここはすべて撮影済み · 写真を見る';

  @override
  String placeNext(String spot, String distance) {
    return '次：$spot · $distance';
  }

  @override
  String placeNextHere(String spot) {
    return '次：$spot';
  }

  @override
  String get placeShoot => '撮影';

  @override
  String get placeSpotNoteLabel => 'メモ（撮影位置に名前はなく、メモで見分けます）';

  @override
  String get placeSpotNoteHint => '例：3 本目の柱の北側';

  @override
  String get placeSaveNote => 'メモを保存';

  @override
  String get placeSetPosition => '地図で位置を調整';

  @override
  String get placeSetPositionEstimated => '今の位置は推定です';

  @override
  String get placeShootSpot => 'この位置で撮影';

  @override
  String placePlacing(String spot) {
    return '地図を動かして、「$spot」の撮影位置に十字を合わせてください';
  }

  @override
  String get placeSetHere => 'ここに設定';

  @override
  String get placePositionSaved => '位置を保存しました。';

  @override
  String placeSpotOptions(String spot) {
    return '「$spot」のオプション';
  }

  @override
  String get placeMenu => '場所のオプション';

  @override
  String get placeDayUnsorted => '未分類';

  @override
  String placeDayN(int n) {
    return '$n 日目';
  }

  @override
  String get placeNoDate => '日付なし';

  @override
  String placeDayChip(String day) {
    return '分類：$day。タップで移動';
  }

  @override
  String placeMoveTitle(String place) {
    return '「$place」の分類';
  }

  @override
  String placeMovedTo(String day) {
    return '「$day」に移動しました。';
  }

  @override
  String placeCountInDay(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count か所',
    );
    return '$_temp0';
  }

  @override
  String get placeMerge => '別の場所をここに統合';

  @override
  String placeMergePick(String place) {
    return '「$place」に統合';
  }

  @override
  String placeMergeConfirm(String other, String place) {
    return '「$other」を「$place」に統合しますか？';
  }

  @override
  String placeMergeBody(String other) {
    return '比較画像・ラベル・日程はここへ移り、比較画像ごとに撮影位置が残ります。「$other」は旅程から外れ、メンバー全員に反映されます。';
  }

  @override
  String get placeMergeAction => '統合';

  @override
  String placeMerged(String other) {
    return '「$other」をここに統合しました。';
  }

  @override
  String get placeTakePhoto => '写真を撮る';

  @override
  String get placeCompare => '写真を見る';

  @override
  String get placeFrameTitle => '比較画像';

  @override
  String get placeNoFrames => '比較画像はまだありません';

  @override
  String get placeSpotNoFrames => 'この撮影位置にはまだ比較画像がありません。';

  @override
  String get placeCancel => 'キャンセル';

  @override
  String get tripTabPlaces => '場所';

  @override
  String get tripTabMembers => 'メンバー';

  @override
  String get tripSchedule => 'スケジュール';

  @override
  String get scheduleShowOneDay => '1日ずつ表示';

  @override
  String get scheduleShowAllDays => 'すべての日を表示';

  @override
  String get scheduleEditPlan => 'プランを編集';

  @override
  String get scheduleEditingBanner => 'プランを編集中です。スポットを長押しで移動できます。変更は自動で保存されます。';

  @override
  String get placesSearchHint => '場所・メモ・比較画像・タグを検索';

  @override
  String get placesClearSearch => '検索をクリア';

  @override
  String get placesSortNearest => '近い順';

  @override
  String get placesSortByDay => '分類順';

  @override
  String get placesNearestHeading => '近い順';

  @override
  String get placesToday => '今日';

  @override
  String placesTodayTitle(String date, String day) {
    return '今日 $date · $day';
  }

  @override
  String placesTodayNearest(int count, String place, String distance) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count か所、いちばん近いのは「$place」$distance',
    );
    return '$_temp0';
  }

  @override
  String placesTodayStart(int count, String place) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count か所、「$place」から',
    );
    return '$_temp0';
  }

  @override
  String placesNoMatch(String query) {
    return '「$query」は見つかりません。';
  }

  @override
  String get placesEmptyDay => 'まだ場所がありません。場所を開いて分類をタップすると移せます。';

  @override
  String get placesEmpty => 'この旅程にはまだ場所がありません。';

  @override
  String get placesNewDay => '＋ 新しい日／分類';

  @override
  String get placesAddPlaces => '場所を追加';

  @override
  String placesDayOptions(String day) {
    return '「$day」のオプション';
  }

  @override
  String get placesRename => '名前を変更';

  @override
  String get placesSetDate => '日付を付ける';

  @override
  String placesChangeDate(String date) {
    return '日付を変更（$date）';
  }

  @override
  String get placesClearDate => '日付を外す';

  @override
  String get placesClearDateHint => '名前だけ残します';

  @override
  String get placesReorder => '並べ替え';

  @override
  String get placesDeleteDay => '削除';

  @override
  String get placesDeleteDayHint => '中の場所は「未分類」に移ります';

  @override
  String placesDeleteDayTitle(String day) {
    return '「$day」を削除しますか？';
  }

  @override
  String get placesDeleteDayBody => '中の場所は削除されず、「未分類」に移ります。';

  @override
  String get placesDayName => '名前';

  @override
  String get placesDayNameHint => '例：西宮、次回';

  @override
  String get placesNewDayTitle => '新しい日／分類';

  @override
  String get placesRenameTitle => '分類を編集';

  @override
  String get placesWithDate => '日付を付ける（任意）';

  @override
  String get placesCreate => '作成';

  @override
  String get placesSave => '保存';

  @override
  String get placesMoveUp => '上へ';

  @override
  String get placesMoveDown => '下へ';

  @override
  String get placesMatchName => '場所の名前';

  @override
  String placesMatchSpots(String notes) {
    return '撮影位置：$notes';
  }

  @override
  String placesMatchFrames(int count, String names) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '比較画像 $count 枚：$names',
    );
    return '$_temp0';
  }

  @override
  String get placesDone => '完了';

  @override
  String get placesAddFromLibrary => 'ライブラリから';

  @override
  String get placesAddFromLibraryHint => '保存した場所';

  @override
  String get placesAddNewSpot => '新しい場所';

  @override
  String get placesAddNewSpotHint => '地図で選ぶ';

  @override
  String get placesShowAs => '表示';

  @override
  String get placesViewList => 'リスト';

  @override
  String get placesViewMap => '地図';

  @override
  String placesSectionCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count か所',
    );
    return '$_temp0';
  }

  @override
  String placesMatchLabels(String names) {
    return 'タグ：$names';
  }

  @override
  String get placesNoTagMatch => 'このタグの場所はありません。';

  @override
  String get placesClearTags => 'クリア';

  @override
  String get placesFilterByTag => 'タグで絞り込む';

  @override
  String get mapAllDays => 'すべて';

  @override
  String get mapDays => '日';

  @override
  String get mapYourLocation => '現在地';

  @override
  String get mapOpenPlace => '場所を開く';

  @override
  String get mapShootHere => 'ここで撮る';

  @override
  String get mapClose => '閉じる';

  @override
  String mapPlaceCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count か所',
    );
    return '$_temp0';
  }

  @override
  String get mapCrowded => 'このあたりは混み合っています。ひとつ選んでください';

  @override
  String get mapNoPlaces => 'まだ場所がありません';

  @override
  String get placePickFromGallery => 'ギャラリーから選ぶ';

  @override
  String get placePickEmpty => 'この写真は開けないので使えません';

  @override
  String get placePickedSaved => 'この比較画像の写真として保存しました';

  @override
  String placePickFailed(String error) {
    return '写真を追加できませんでした：$error';
  }

  @override
  String get photosFilterAll => 'すべて';

  @override
  String get photosFilterToEdit => '編集待ち';

  @override
  String photosFilterToEditCount(int count) {
    return '編集待ち · $count';
  }

  @override
  String get photosFilterPairs => '成果';

  @override
  String get photosEditFromGallery => 'ギャラリーの写真を編集';

  @override
  String get photosGroupBy => 'グループ';

  @override
  String get photosByDay => '日付ごと';

  @override
  String get photosByPlace => '場所ごと';

  @override
  String photosLoadFailed(String error) {
    return '写真を読み込めませんでした：$error';
  }

  @override
  String get photosEmptyTitle => 'まだ写真がありません';

  @override
  String get photosEmptyBody => '撮影や場所のページで撮った写真がここに表示されます。';

  @override
  String get photosPairsEmpty =>
      '場所を開いて撮影するか、比較画像で「ギャラリーから選ぶ」を選んでください。撮った写真が比較画像と並んで表示されます。';

  @override
  String get photosPlaceGone => 'ライブラリにない場所';

  @override
  String get photosShareImage => '共有画像';

  @override
  String photosShareMax(int max) {
    return '最大 $max 組';
  }

  @override
  String photosShareMake(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count 組で画像を作る',
      zero: 'いくつか選んでください',
    );
    return '$_temp0';
  }

  @override
  String get shareImageTitle => '共有画像';

  @override
  String shareImagePairs(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count 組',
    );
    return '$_temp0';
  }

  @override
  String shareImageSubtitle(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count 組 · 比較画像 ／ 自分の写真',
    );
    return '$_temp0';
  }

  @override
  String get shareImageTitleField => 'タイトル';

  @override
  String get shareImageGrid => 'グリッド';

  @override
  String get shareImageStacked => '縦並び';

  @override
  String get shareImageSave => '保存';

  @override
  String get shareImageShare => '共有';

  @override
  String get shareImageDefaultTitle => '聖地巡礼';

  @override
  String get shareImageNothing => '写真も比較画像も読み込めませんでした。';

  @override
  String shareImageFailed(String error) {
    return '画像を作れませんでした：$error';
  }

  @override
  String get routesTitle => 'モデルコース';

  @override
  String get routesIntro => '私たちが実際に巡ったルートです。開くとスポットと比較画像が見られ、自分の旅行にコピーできます。';

  @override
  String get routesEmpty => 'モデルコースはまだありません。';

  @override
  String get routesLoadFailed => 'モデルコースを読み込めませんでした。接続を確認して、もう一度お試しください。';

  @override
  String get routesRetry => '再試行';

  @override
  String get routesEntrySubtitle => '私たちが巡ったルートを自分の旅行にコピー';

  @override
  String routeCounts(int places, int frames) {
    return 'スポット $places か所 · 比較画像 $frames 枚';
  }

  @override
  String routePlaceCount(int count) {
    return '$count か所';
  }

  @override
  String get routeCopy => 'このルートをコピー';

  @override
  String get routeCopying => 'コピー中…';

  @override
  String get routeCopied => '旅行にコピーしました。日付は決まったら入れてください。';

  @override
  String routeCopyFailed(String error) {
    return 'ルートをコピーできませんでした：$error';
  }

  @override
  String get routeCopyLink => 'リンクをコピー';

  @override
  String get routeLinkCopied => 'リンクをコピーしました。';

  @override
  String get routeNotFound => 'このルートは見つかりません。';

  @override
  String get routeSpotsNotCopied => '撮影位置だけのフレームは旅程にコピーされません。';

  @override
  String get routeNoPicture => '撮影位置のみ';

  @override
  String routeEpisode(String episode) {
    return '第$episode話';
  }

  @override
  String routeCredit(String credit) {
    return 'スポットと比較画像：$credit';
  }

  @override
  String get homeSeeRoutes => 'モデルコースを見る';

  @override
  String get commonSave => '保存';

  @override
  String get commonRemove => '削除';

  @override
  String get commonRename => '名前を変更';

  @override
  String get commonClose => '閉じる';

  @override
  String get commonRestore => '復元';

  @override
  String get commonBack => '戻る';

  @override
  String get commonMore => 'その他';

  @override
  String get commonSearch => '検索';

  @override
  String get commonNotNow => '今はしない';

  @override
  String get commonOk => 'OK';

  @override
  String get commonUndo => '元に戻す';

  @override
  String get commonAdd => '追加';

  @override
  String get commonEdit => '編集';

  @override
  String get tripListTitle => '旅程一覧';

  @override
  String get tripListRecentlyDeleted => '最近削除した項目';

  @override
  String get tripListJoin => '旅程に参加';

  @override
  String get tripListAccount => 'アカウント';

  @override
  String tripListLoadFailed(String error) {
    return '旅程を読み込めませんでした：$error';
  }

  @override
  String get tripListFilterAll => 'すべて';

  @override
  String get tripListFilterShared => '共有';

  @override
  String get tripListFilterPrivate => '非公開';

  @override
  String get tripListNewTrip => '新しい旅程';

  @override
  String tripListCreateFailed(String error) {
    return '旅程を作成できませんでした：$error';
  }

  @override
  String get tripListNoShared => '共有中の旅程はまだありません';

  @override
  String get tripListNoSharedHint => '友達と共有した旅程や、招待から参加した旅程がここに表示されます。';

  @override
  String get tripListNoPrivate => '非公開の旅程はありません';

  @override
  String get tripListNoPrivateHint => '自分だけが見られる旅程がここに表示されます。';

  @override
  String get tripListEmptyTitle => '旅程はまだありません';

  @override
  String get tripListEmptyBody => '旅程に名前を付けて日付を選び、行きたい場所を追加しましょう。';

  @override
  String get tripListJoinWithInvite => '招待から旅程に参加';

  @override
  String get tripListSectionOngoing => '旅行中';

  @override
  String get tripListSectionComingUp => 'これから';

  @override
  String get tripListSectionUndated => '日付未定';

  @override
  String get tripListSectionFinished => '終了';

  @override
  String get tripCardNoDates => '日付未定';

  @override
  String get tripCardMembersOnlyYou => '今はあなただけ';

  @override
  String tripCardMembersOne(String name) {
    return 'あなたと $name';
  }

  @override
  String tripCardMembersTwo(String a, String b) {
    return 'あなた、$a、$b';
  }

  @override
  String tripCardMembersMany(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'あなたとほか $count 人',
    );
    return '$_temp0';
  }

  @override
  String get tripCardShared => '共有';

  @override
  String tripCardStarts(String date) {
    return '$date 出発';
  }

  @override
  String get tripFormFirstDayHelp => '旅程の初日';

  @override
  String get tripFormEditTitle => '旅程を編集';

  @override
  String get tripFormName => '名前';

  @override
  String get tripFormNameHint => '京都聖地巡礼';

  @override
  String get tripFormDescription => '説明（任意）';

  @override
  String get tripFormDescriptionHint => 'どんな旅程か';

  @override
  String get tripFormStartDate => '開始日';

  @override
  String get tripFormDecideLater => 'あとで決める';

  @override
  String get tripFormClearStartDate => '開始日を外す';

  @override
  String get tripFormDays => '日数';

  @override
  String get tripFormOneDayFewer => '1日減らす';

  @override
  String get tripFormOneMoreDay => '1日増やす';

  @override
  String get tripFormDatesLater => '日付はあとで設定できます。日数はスケジュールで増減できます。';

  @override
  String tripFormEnds(String date) {
    return '$date に終了。日数はスケジュールで増減できます。';
  }

  @override
  String get tripFormDaysInPlanner => '日数はスケジュールで増減します。';

  @override
  String get tripFormCreate => '旅程を作成';

  @override
  String get tripErrorNeedName => '旅程に名前を付けてください。';

  @override
  String tripErrorDayCount(int max) {
    return '旅程は 1〜$max 日です。';
  }

  @override
  String get tripErrorTripGone => 'この旅程はもうありません。';

  @override
  String tripErrorPinnedTooEarlyNoDate(int day) {
    return '$day 日目はもっと前の日付に固定されていて、この開始日より前になります。開始日を早めるか、先にその日の固定を外してください。';
  }

  @override
  String tripErrorPinnedTooEarly(int day, String date) {
    return '$day 日目は $date に固定されていて、この開始日より前になります。開始日を早めるか、先にその日の固定を外してください。';
  }

  @override
  String tripErrorDescriptionTooLong(int max) {
    return '説明は $max 文字までです。';
  }

  @override
  String get tripErrorNeedStopName => 'スポットに名前を付けてください。';

  @override
  String tripErrorNoteTooLong(int max) {
    return '旅程のメモは $max 文字までです。';
  }

  @override
  String get tripErrorNeedSpotName => '場所に名前を付けてください。';

  @override
  String get tripErrorStopGone => 'このスポットはもう旅程にありません。';

  @override
  String get tripErrorDuplicateImageLink => 'このスポットにはすでにその画像リンクがあります。';

  @override
  String get tripErrorFrameNotOnStop => 'ここで削除できるのは、このスポットの比較画像だけです。';

  @override
  String tripErrorSpotNoteTooLong(int max) {
    return '撮影位置のメモは $max 文字までです。';
  }

  @override
  String get tripErrorGroupNeedsTwo => 'グループにするにはスポットを 2 つ以上選んでください。';

  @override
  String get tripErrorMergeNeedsTwo => '統合するにはスポットを 2 つ以上選んでください。';

  @override
  String tripErrorMergedNoteTooLong(int max) {
    return 'まとめた旅程メモが $max 文字を超えます。先に短くしてください。';
  }

  @override
  String get tripErrorKeptStopGone => '残すスポットがなくなっています。';

  @override
  String get tripErrorNeedGroupName => 'グループに名前を付けてください。';

  @override
  String tripErrorGroupNameTooLong(int max) {
    return 'グループ名は $max 文字までです。';
  }

  @override
  String get trashEntryDayFallback => 'ある日';

  @override
  String get trashEntryNoStops => 'スポットの予定なし';

  @override
  String trashEntryWithOne(String name) {
    return '$name';
  }

  @override
  String trashEntryWithTwo(String a, String b) {
    return '$a、$b';
  }

  @override
  String trashEntryWithMany(String first, int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$first ほか $count か所',
    );
    return '$_temp0';
  }

  @override
  String get memberNameSomeone => '誰か';

  @override
  String get memberNameYou => 'あなた';

  @override
  String get memberNameFormer => '元メンバー';

  @override
  String get tripSyncPending => '未同期';

  @override
  String get tripSyncOffline => 'オフラインです。オンラインに戻ると変更が同期されます';

  @override
  String get tripSyncError => 'この旅程を同期できませんでした。変更はこの端末に残っています';

  @override
  String get tripArrivalGetting => 'この旅程の日程とスポットを取得中…';

  @override
  String tripArrivalDriveFrames(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Google ドライブで共有された比較画像 $count 枚が、まだこの端末にありません。ダウンロードしますか？',
    );
    return '$_temp0';
  }

  @override
  String get tripArrivalDownload => 'ダウンロード';

  @override
  String get tripArrivalDownloading =>
      '比較画像をバックグラウンドでダウンロード中です。進み具合は「メンバー」タブで確認できます。';

  @override
  String tripPlanLoadFailed(String error) {
    return '旅程を読み込めませんでした：$error';
  }

  @override
  String get tripPlanDeleted => 'この旅程は削除されました。';

  @override
  String tripPlanDayCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count 日間',
    );
    return '$_temp0';
  }

  @override
  String get tripPlanViewOnly => '閲覧のみ';

  @override
  String get tripPlanEditTrip => '旅程を編集';

  @override
  String get tripPlanExportGpx => 'ルートを書き出す（GPX）';

  @override
  String get tripPlanExportGeoJson => 'ルートを書き出す（GeoJSON）';

  @override
  String get tripPlanRecentlyDeleted => '最近削除した項目';

  @override
  String get tripPlanDeleteTrip => '旅程を削除';

  @override
  String get tripPlanLeaveTrip => '旅程から退出';

  @override
  String get tripPlanPilgrimageMap => '巡礼マップ';

  @override
  String get tripPlanInvitePeople => 'メンバーを招待';

  @override
  String tripPlanDeleteTitle(String title) {
    return '「$title」を削除しますか？';
  }

  @override
  String get tripPlanDeleteBodyShared =>
      '日・スポット・スケジュールもメンバー全員から削除されます。30 日間は「旅行 → 最近削除した項目」から復元できます。';

  @override
  String get tripPlanDeleteBody =>
      '日・スポット・スケジュールも削除されます。30 日間は「旅行 → 最近削除した項目」から復元できます。';

  @override
  String tripPlanDeleteFailed(String error) {
    return '旅程を削除できませんでした：$error';
  }

  @override
  String get tripPlanStillLoading => '旅程の情報を読み込み中です。';

  @override
  String get tripPlanExportNoCoordinates => 'この旅程には座標のあるスポットがないため、書き出せません。';

  @override
  String tripPlanExported(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count か所のスポットを書き出しました。',
    );
    return '$_temp0';
  }

  @override
  String tripPlanExportedSkipped(int count, int skipped) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count か所のスポットを書き出しました（座標のない $skipped か所は除外）。',
    );
    return '$_temp0';
  }

  @override
  String tripPlanExportFailed(String error) {
    return 'ルートを書き出せませんでした：$error';
  }

  @override
  String get dayMapLocationOff => 'この端末の位置情報サービスがオフになっています。';

  @override
  String get dayMapLocationDenied => '位置情報の権限がありません。';

  @override
  String get dayMapNoLocation => 'GPS の位置を取得できませんでした。';

  @override
  String dayMapLocationFailed(String error) {
    return 'GPS の位置を取得できませんでした：$error';
  }

  @override
  String dayMapStopCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count か所',
    );
    return '$_temp0';
  }

  @override
  String get dayMapSignInToEdit => '共有旅程を変更するにはログインしてください。';

  @override
  String get dayMapMarkedVisited => '旅程で訪問済みにしました。';

  @override
  String get dayMapMarkedVisitedAndLogged => '旅程で訪問済みにし、訪問記録にも追加しました。';

  @override
  String get dayMapUnmarkedVisited => '訪問済みを取り消しました。';

  @override
  String dayMapLoadTripFailed(String error) {
    return '旅程を読み込めませんでした：$error';
  }

  @override
  String get dayMapTripUnavailable => 'この旅程は利用できません。';

  @override
  String dayMapLoadPlanFailed(String error) {
    return 'プランを読み込めませんでした：$error';
  }

  @override
  String get dayMapNoPlan => 'この旅程にはまだプランがありません。';

  @override
  String get dayMapFitRoute => 'ルート全体を表示';

  @override
  String get dayMapCenterOnMe => '現在地に移動';

  @override
  String get dayMapEmptyDayTitle => 'この日はスポットがありません';

  @override
  String get dayMapEmptyDayBody => 'プランからスポットを追加するか、別の日を選んで巡礼マップを見てください。';

  @override
  String get dayMapNoStops => 'スポットなし';

  @override
  String dayMapAllVisited(int count) {
    return '🎉 $count か所すべて訪問済み！';
  }

  @override
  String dayMapVisitedProgress(int done, int total, int left) {
    return '$total か所中 $done か所訪問 · 残り $left';
  }

  @override
  String dayMapDayToday(String day) {
    return '$day（今日）';
  }

  @override
  String dayMapGroupPosition(String group, int position, int total) {
    return '$group · $total 件中 $position 件目';
  }

  @override
  String get dayMapPreviousInGroup => 'グループ内の前のスポット';

  @override
  String get dayMapNextInGroup => 'グループ内の次のスポット';

  @override
  String get dayMapVisited => '訪問済み';

  @override
  String get dayMapMarkVisited => '訪問済みにする';

  @override
  String get dayMapTakePhoto => '撮影';

  @override
  String get dayMapStopDetails => 'スポットの詳細';

  @override
  String tripTrashWhen(String kind, int days, String date) {
    String _temp0 = intl.Intl.selectLogic(kind, {
      'today': '今日',
      'yesterday': '昨日',
      'ago': '$days 日前に',
      'other': '$dateに',
    });
    return '$_temp0';
  }

  @override
  String tripTrashLoadFailed(String error) {
    return '削除した項目を読み込めませんでした：$error';
  }

  @override
  String get tripTrashEmpty =>
      '過去 30 日間に削除したものはありません。\n削除した日やスポットはここに 30 日間残ります。';

  @override
  String get tripTrashIntroEditor =>
      '削除した日やスポットは 30 日間ここに残ります。復元すると、スケジュールごと元の場所に戻ります。';

  @override
  String get tripTrashIntroViewer =>
      '削除した日やスポットは 30 日間ここに残ります。旅程を編集できるメンバーが復元できます。';

  @override
  String get tripTrashRestoredDay => '日を復元しました。';

  @override
  String tripTrashRestored(String name) {
    return '「$name」を復元しました。';
  }

  @override
  String tripTrashRestoreFailed(String error) {
    return '復元できませんでした：$error';
  }

  @override
  String tripTrashDeletedBy(int left, String who, String when) {
    String _temp0 = intl.Intl.pluralLogic(
      left,
      locale: localeName,
      other: '$whoが$when削除 · 残り $left 日',
    );
    return '$_temp0';
  }

  @override
  String tripTrashDayTitle(String title) {
    return '日：$title';
  }

  @override
  String get tripTrashTripsTitle => '最近削除した旅程';

  @override
  String tripTrashTripsLoadFailed(String error) {
    return '削除した旅程を読み込めませんでした：$error';
  }

  @override
  String get tripTrashTripsEmpty => '過去 30 日間に削除した旅程はありません。';

  @override
  String get tripTrashTripsIntro =>
      '削除した旅程はここに 30 日間残ります。共有旅程を復元すると、メンバー全員のもとに戻ります。';

  @override
  String tripTrashRestoredTrip(String title) {
    return '「$title」を復元しました。';
  }

  @override
  String get tripTrashOpen => '開く';

  @override
  String tripTrashTripRestoreFailed(String error) {
    return '旅程を復元できませんでした：$error';
  }

  @override
  String tripTrashTripDeleted(int left, String when) {
    String _temp0 = intl.Intl.pluralLogic(
      left,
      locale: localeName,
      other: '$when削除 · 残り $left 日',
    );
    return '$_temp0';
  }

  @override
  String tripTrashTripDeletedShared(int left, String when) {
    String _temp0 = intl.Intl.pluralLogic(
      left,
      locale: localeName,
      other: '$when削除 · 残り $left 日 · 共有',
    );
    return '$_temp0';
  }

  @override
  String get tripActivityToday => '今日';

  @override
  String get tripActivityYesterday => '昨日';

  @override
  String get tripActivityTitle => '変更履歴';

  @override
  String tripActivityLoadFailed(String error) {
    return '変更履歴を読み込めませんでした：$error';
  }

  @override
  String get tripActivityEmpty =>
      '過去 30 日間の変更はありません。\n旅程のメンバーが追加・移動・削除をすると、ここに表示されます。';

  @override
  String tripActivityNotSent(String time) {
    return '$time · 未送信';
  }

  @override
  String get tripActivityTooltipNew => '変更履歴（新着あり）';

  @override
  String get tripActivityUnreadLabel => '前回見たあとに変更あり';

  @override
  String get stopFactGettingThere => 'アクセス';

  @override
  String get stopFactAbout => '概要';

  @override
  String get stopFactHours => '営業時間';

  @override
  String get stopFactContact => '連絡先';

  @override
  String get stopFactLinks => 'リンク';

  @override
  String get stopSignInToEdit => '共有旅程を編集するにはログインしてください。';

  @override
  String get stopPlaceNotInLibrary => 'この場所はもうライブラリにありません。';

  @override
  String stopChangeFailed(String error) {
    return 'スポットを変更できませんでした：$error';
  }

  @override
  String get stopSavedToLibrary => 'ライブラリに保存しました。';

  @override
  String stopSaveToLibraryFailed(String error) {
    return 'ライブラリに保存できませんでした：$error';
  }

  @override
  String stopSavedAllToLibrary(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count か所をライブラリに保存しました。',
    );
    return '$_temp0';
  }

  @override
  String stopSaveAllToLibraryFailed(String error) {
    return 'ライブラリに保存できませんでした：$error';
  }

  @override
  String get stopNameRequired => 'スポットの名前を入力してください。';

  @override
  String get stopSaved => '保存しました。';

  @override
  String get stopGone => 'このスポットはもう旅程にありません。';

  @override
  String get stopTripUnavailable => 'この旅程は利用できません。';

  @override
  String get stopNotOnDay => 'まだどの日にも入っていません';

  @override
  String get stopEditing => '編集中';

  @override
  String get stopMenuUploadViaDrive => 'Google ドライブで写真をアップロード';

  @override
  String get stopMenuAddFrameLink => '比較画像のリンクを追加';

  @override
  String get stopMenuAddLocalFrame => '端末の比較画像を追加';

  @override
  String get stopAddToDay => '日に追加';

  @override
  String get stopMoveToAnotherDay => '別の日に移動';

  @override
  String get stopBackToBacklog => '未定に戻す';

  @override
  String get stopTakeOutOfGroup => 'グループから外す';

  @override
  String get stopRemoveFromTrip => '旅程から削除';

  @override
  String get stopNoMapsApp => '地図アプリを開けませんでした。';

  @override
  String get stopInThePlan => 'スケジュール';

  @override
  String get stopTripNote => '旅程メモ';

  @override
  String get stopTripNoteHint => '旅程のメンバー全員へのメモ：集合場所、チケットを持っている人など';

  @override
  String get stopAboutThisSpot => 'このスポットについて';

  @override
  String get stopFactsFooter =>
      'この旅程には情報の独自コピーがあります。編集は旅程のメンバー全員に反映され、ライブラリは変わりません。';

  @override
  String get stopVisitAlreadyToday => '今日の訪問は記録済みです。';

  @override
  String get stopVisitAddedToday => '今日の訪問を記録しました。';

  @override
  String get stopMyNote => '自分のメモ';

  @override
  String get stopMyNoteHint => '自分だけに見えるメモ（どの旅程でも表示）：アングル、機材、次に試したいこと';

  @override
  String stopSourceCopied(String source) {
    return '$source · この旅程にコピー済み';
  }

  @override
  String get stopFrameNotOnPhone => 'この比較画像はまだ端末にありません。オンラインのときにもう一度お試しください。';

  @override
  String get stopSignInToChange => '共有旅程を変更するにはログインしてください。';

  @override
  String stopAddedLocalFrames(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '比較画像を $count 枚追加しました（この端末のみに保存）。',
    );
    return '$_temp0';
  }

  @override
  String stopUploadingFrames(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '比較画像 $count 枚を Google ドライブにバックグラウンドでアップロード中です。',
    );
    return '$_temp0';
  }

  @override
  String get stopAddedFrameLink => 'このスポットに画像リンクを追加しました。';

  @override
  String get stopAnimeFrame => 'アニメの比較画像';

  @override
  String get stopFloatFrame => '比較画像をフロート表示';

  @override
  String get stopRemoveFromStop => 'スポットから削除';

  @override
  String get stopRemovedFrame => 'スポットから比較画像を削除しました。';

  @override
  String get stopMarkedVisited => '旅程で訪問済みにしました。';

  @override
  String get stopUnmarkedVisited => '訪問済みを取り消しました。';

  @override
  String get stopMarkedVisitedAndAdded => '旅程で訪問済みにし、自分の訪問記録にも追加しました。';

  @override
  String get stopRenameTitle => 'このスポットの名前を変更';

  @override
  String stopRenamed(String name) {
    return '「$name」に名前を変更しました。ライブラリの名前はそのままです。';
  }

  @override
  String stopTookOutOfGroup(String name, String group) {
    return '「$name」を「$group」から外しました。';
  }

  @override
  String stopMovedToBacklog(String name) {
    return '「$name」を未定に戻しました。';
  }

  @override
  String stopRemoveTitle(String name) {
    return '「$name」を削除しますか？';
  }

  @override
  String get stopRemoveBody => '旅程のメンバー全員から削除されます。ライブラリは変わりません。';

  @override
  String stopRemoveBodyOnDay(String day) {
    return '旅程のメンバー全員から削除され、$dayからも外れます。ライブラリは変わりません。';
  }

  @override
  String stopRemoved(String name) {
    return '「$name」を削除しました。';
  }

  @override
  String stopAddedToDay(String name, String day) {
    return '「$name」を$dayに追加しました。';
  }

  @override
  String stopMovedToDay(String name, String day) {
    return '「$name」を$dayに移動しました。';
  }

  @override
  String get stopLabel => 'ラベル';

  @override
  String get stopPlan => 'プラン';

  @override
  String get stopBacklogHint => 'まだどの日にも入っていません。未定で待機中です。';

  @override
  String stopMinutes(int minutes) {
    return '$minutes 分';
  }

  @override
  String get stopFixed => '固定';

  @override
  String get stopVisitedFooter => '訪問済みにすると旅程のメンバー全員に表示され、自分の訪問記録にも追加されます。';

  @override
  String get stopFirstOfDay => 'その日の最初のスポット';

  @override
  String stopAfter(String name) {
    return '「$name」の次';
  }

  @override
  String stopAfterWithTravel(String name, int minutes) {
    return '「$name」の次 · 移動 $minutes 分';
  }

  @override
  String get stopVisited => '訪問済み';

  @override
  String get stopMarkVisited => '訪問済みにする';

  @override
  String get stopTime => '時間';

  @override
  String get stopAddTime => '時間を追加（任意）';

  @override
  String get stopStarts => '開始';

  @override
  String get stopChangeTime => '時間を変更';

  @override
  String get stopSetTime => '時間を設定';

  @override
  String get stopStay => '滞在';

  @override
  String get stopShorter => '5 分短く';

  @override
  String get stopLonger => '5 分長く';

  @override
  String get stopTravelOn => '次への移動';

  @override
  String get stopLessTravel => '移動を 5 分短く';

  @override
  String get stopMoreTravel => '移動を 5 分長く';

  @override
  String stopConflict(String time) {
    return '前のスポットが終わる（$time）前に始まります。';
  }

  @override
  String get stopNotInLibrary => 'ライブラリにありません';

  @override
  String get stopNotInLibraryBody =>
      'このスポットをライブラリに保存すると、どの旅程でも自分のメモ・訪問記録・写真を残せます。旅程側のコピーはどちらでも残ります。';

  @override
  String stopSaveAll(int count) {
    return 'すべて保存（$count）';
  }

  @override
  String get stopSaveToMyLibrary => 'ライブラリに保存';

  @override
  String get stopInLibrary => 'ライブラリにあります';

  @override
  String get stopInLibraryBody => 'メモ・訪問記録・写真は自分の場所に属するので、どの旅程にもついてきます。';

  @override
  String get stopOpenMyPlace => '自分の場所を開く';

  @override
  String get newSpotLinkNoLocation =>
      'このリンクには位置情報がありません。Google マップで場所を共有して、そのリンクを貼り付けてください。';

  @override
  String newSpotNothingFound(String query) {
    return '「$query」は見つかりませんでした。日本語の名前で試すか、Google マップのリンクを貼り付けてください。';
  }

  @override
  String get newSpotSearchCredit => '検索：Nominatim · データ © OpenStreetMap 貢献者';

  @override
  String get newSpotSearchFailed => '今は検索できません。接続を確認してもう一度お試しください。';

  @override
  String get newSpotMovedPin => 'ピンを移動しました。';

  @override
  String newSpotDuplicateTitle(String name) {
    return '「$name」はすでにライブラリにあります';
  }

  @override
  String newSpotDuplicateOpen(int meters) {
    return 'このピンから $meters m の場所です。もう一つ追加せずに、そちらを開きますか？';
  }

  @override
  String newSpotDuplicateUse(int meters) {
    return 'このピンから $meters m の場所です。新しい場所の代わりに、そちらを旅程に追加しますか？';
  }

  @override
  String get newSpotAddNew => '新しく追加';

  @override
  String get newSpotOpenIt => '開く';

  @override
  String get newSpotUseIt => 'これを使う';

  @override
  String newSpotAddedFromLibrary(String name) {
    return 'ライブラリから「$name」を追加しました。';
  }

  @override
  String get newSpotLocationOff => 'この端末の位置情報がオフになっています。';

  @override
  String get newSpotAllowLocation => '現在地を使うには位置情報へのアクセスを許可してください。';

  @override
  String get newSpotNoFix => '現在地が見つかりませんでした。開けた場所でもう一度お試しください。';

  @override
  String newSpotLocateFailed(String error) {
    return '現在地が見つかりませんでした：$error';
  }

  @override
  String get newSpotPlaceNameRequired => '場所の名前を入力してください。';

  @override
  String get newSpotSpotNameRequired => '場所の名前を入力してください。';

  @override
  String newSpotAdded(String name) {
    return '「$name」を追加しました。';
  }

  @override
  String newSpotAddFailed(String error) {
    return '場所を追加できませんでした：$error';
  }

  @override
  String newSpotSavedToLibrary(String name) {
    return '「$name」をライブラリに保存しました。';
  }

  @override
  String newSpotSaveFailed(String error) {
    return '場所を保存できませんでした：$error';
  }

  @override
  String get newSpotTitleMove => 'ピンを移動';

  @override
  String get newSpotTitleSpot => '新しい場所';

  @override
  String get newSpotTitlePlace => '新しい場所';

  @override
  String get newSpotSearchHint => '場所を検索、または Google マップのリンクを貼り付け';

  @override
  String get newSpotUseMyLocation => '現在地を使う';

  @override
  String newSpotPinAt(String lat, String lng) {
    return '地図を動かしてピンを場所に合わせてください。ピンの位置：$lat, $lng';
  }

  @override
  String get newSpotName => '名前';

  @override
  String get newSpotAddressOptional => '住所（任意）';

  @override
  String get newSpotNotesOptional => 'メモ（任意）';

  @override
  String get newSpotSaveLocation => '位置を保存';

  @override
  String get newSpotAddToTrip => '旅程に追加';

  @override
  String get newSpotSaveToLibrary => 'ライブラリに保存';

  @override
  String libraryPickerAdded(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'スポットを $count か所追加しました。',
    );
    return '$_temp0';
  }

  @override
  String libraryPickerAddFailed(String error) {
    return 'スポットを追加できませんでした：$error';
  }

  @override
  String get libraryPickerTitle => 'ライブラリから追加';

  @override
  String libraryPickerLoadFailed(String error) {
    return 'ライブラリを読み込めませんでした：$error';
  }

  @override
  String get libraryPickerEmpty =>
      'ライブラリは空です。保存した場所がここに表示され、どの旅程にも追加できます。今は地図から新しい場所を追加してください。';

  @override
  String libraryPickerSearchHint(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count か所から検索',
    );
    return '$_temp0';
  }

  @override
  String get libraryPickerAlreadyAgain => '旅程に追加済み。2 つ目のスポットとして追加します';

  @override
  String get libraryPickerAlready => '旅程に追加済み';

  @override
  String get libraryPickerSavedPlace => '保存した場所';

  @override
  String get libraryPickerAddTo => '追加先：';

  @override
  String get libraryPickerBacklog => '未定';

  @override
  String get libraryPickerPick => '追加する場所を選択';

  @override
  String libraryPickerAddStops(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count か所を追加',
    );
    return '$_temp0';
  }

  @override
  String get framesPackErrorListMissing => 'この比較画像パックは壊れています：画像リストがありません。';

  @override
  String get framesPackErrorListUnreadable => 'この比較画像パックは壊れています：画像リストを読み取れません。';

  @override
  String get framesPackErrorTripGone => 'この旅程はもう存在しません。';

  @override
  String get framesPackErrorNotAPack => 'このファイルはこのアプリの旅程用比較画像パックではありません。';

  @override
  String get framesPackErrorNewerVersion =>
      'この比較画像パックは新しいバージョンのアプリで作られています。アプリを更新してからもう一度お試しください。';

  @override
  String get framesPackErrorInvalid => 'このファイルは有効な旅程用比較画像パックではありません。';

  @override
  String get framesPackNotOnWebTitle => 'Web 版では使えません';

  @override
  String get framesPackShareNotOnWeb =>
      'オフラインの比較画像パックを共有するには、モバイル版またはデスクトップ版のアプリが必要です。代わりに Google ドライブ同期をお使いください。';

  @override
  String get framesPackImportNotOnWeb =>
      'オフラインの比較画像パックを読み込むには、モバイル版またはデスクトップ版のアプリが必要です。';

  @override
  String get framesPackCantPrepare => '比較画像パックを準備できません';

  @override
  String get framesPackCantRead => 'この比較画像パックを読み込めません';

  @override
  String get framesPackNoLocalTitle => '端末だけにある比較画像はありません';

  @override
  String framesPackAllLinked(String trip) {
    return '「$trip」の比較画像はすべて画像リンクがあるか、この端末にありません。';
  }

  @override
  String get framesPackShareLocal => '端末の比較画像を共有';

  @override
  String framesPackShareBody(String frames, String stops, String size) {
    return '$stopsの$frames、約 $size。\n\nこの端末に保存されていて画像リンクのない比較画像だけが含まれます。ファイルを旅程のメンバーに送ると、読み込んでもらえます。';
  }

  @override
  String framesPackFrames(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '比較画像 $count 枚',
    );
    return '$_temp0';
  }

  @override
  String framesPackStops(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count か所',
    );
    return '$_temp0';
  }

  @override
  String get framesPackExportShare => '書き出して共有';

  @override
  String get framesPackPacking => '比較画像をまとめています';

  @override
  String get framesPackExportFailed => '比較画像を書き出せませんでした';

  @override
  String get framesPackImportTitle => '端末の比較画像を読み込みますか？';

  @override
  String framesPackImportFrom(String trip, String frames, String stops) {
    return '「$trip」から：$stopsの$frames。';
  }

  @override
  String framesPackImportFromDated(
    String date,
    String trip,
    String frames,
    String stops,
  ) {
    return '$dateに「$trip」から書き出し：$stopsの$frames。';
  }

  @override
  String framesPackImportOtherTrip(String trip) {
    return '注意：このパックは別の旅程から書き出されたものです。「$trip」で一致するスポットだけが更新されます。';
  }

  @override
  String get framesPackImportKeeps => '既存の比較画像はそのままで、重複はスキップされます。';

  @override
  String get framesPackImport => '読み込む';

  @override
  String framesPackImporting(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '比較画像 $count 枚をバックグラウンドで読み込んでいます。',
    );
    return '$_temp0';
  }

  @override
  String get framesPackCannotSyncTitle => '旅程に同期できません';

  @override
  String get framesPackCannotSync =>
      'Google ドライブ経由で比較画像を同期できるのは、共有旅程のオーナーと編集者だけです。';

  @override
  String get framesPackSignInTitle => 'ログインが必要です';

  @override
  String get framesPackSignInToSync =>
      'Google ドライブで比較画像を同期する前に、Google でログインしてください。';

  @override
  String framesPackAlreadyUploading(String trip) {
    return '「$trip」の比較画像はすでにアップロード中です。';
  }

  @override
  String get framesPackAllSyncedTitle => 'すべて同期済み';

  @override
  String get framesPackSyncTitle => '自分の Google ドライブで同期';

  @override
  String framesPackRelinked(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '比較画像 $count 枚のドライブのリンクが切れているため、もう一度アップロードします。',
    );
    return '$_temp0';
  }

  @override
  String framesPackSyncBody(int count, String trip, String folder) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other:
          '「$trip」の端末の比較画像 $count 枚を旅程のメンバーと共有します。この端末にある Anitabi のシーンと同じ画像の小さな比較画像（800 px まで）は、その Anitabi のリンクを使います。それ以外は自分の Google ドライブの「$folder」内にあるこの旅程のフォルダにアップロードされ、メンバーが読み込めるよう「リンクを知っている全員が閲覧可」で共有されます。',
    );
    return '$_temp0';
  }

  @override
  String get framesPackLinkPrivacy =>
      'リンクを持っている人は誰でもその画像を（フォルダのリンクなら旅程のフォルダを）見られます。このアプリは drive.file 権限を使い、自分で作成したファイルにしかアクセスしません。';

  @override
  String get framesPackLinkPrivacyShort =>
      'リンクを持っている人は誰でもその画像を（フォルダのリンクなら旅程のフォルダを）見られます。このアプリは drive.file を使い、自分で作成したファイルにしかアクセスしません。';

  @override
  String get framesPackDriveRemovalHint =>
      'ファイルは削除するまで Google ドライブに残ります。旅程の「メンバー」タブ（Google ドライブから自分の比較画像を削除）または設定から削除できます。旅程の削除・共有の停止・退出でも削除されます。';

  @override
  String get framesPackSyncBackground =>
      'アップロードはバックグラウンドで行われます。アプリを使い続けても、別のアプリに切り替えても、画面を消しても大丈夫です。';

  @override
  String get framesPackUploadQuality => 'アップロード画質';

  @override
  String get framesPackUploadSync => 'アップロードして同期';

  @override
  String get framesPackDriveConnectFailed => 'Google ドライブに接続できませんでした';

  @override
  String framesPackUploading(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '比較画像 $count 枚をバックグラウンドで Google ドライブにアップロードしています。',
    );
    return '$_temp0';
  }

  @override
  String get framesPackCheckingLinks => '共有リンクを確認中';

  @override
  String framesPackCheckedLinks(int done, int total) {
    return 'ドライブのリンク $total 件中 $done 件を確認しました。ドライブからファイルが消えた比較画像はもう一度アップロードされます。';
  }

  @override
  String framesPackAlreadyDownloading(String trip) {
    return '「$trip」の比較画像はすでにダウンロード中です。';
  }

  @override
  String framesPackAllOnPhone(String trip) {
    return '「$trip」の比較画像はすべてこの端末にあります。';
  }

  @override
  String framesPackDownloading(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '比較画像 $count 枚をバックグラウンドでダウンロードしています。',
    );
    return '$_temp0';
  }

  @override
  String get framesPackCannotUploadTitle => '旅程にアップロードできません';

  @override
  String get framesPackCannotUpload =>
      'Google ドライブ経由で比較画像をアップロードできるのは、共有旅程のオーナーと編集者だけです。';

  @override
  String get framesPackSignInToUpload =>
      'Google ドライブに比較画像をアップロードする前に、Google でログインしてください。';

  @override
  String get framesPackUploadTitle => '自分の Google ドライブでアップロード';

  @override
  String framesPackUploadBody(String folder) {
    return '選んだ写真は自分の Google ドライブの「$folder」内にあるこの旅程のフォルダにアップロードされ、メンバーが見られるよう「リンクを知っている全員が閲覧可」で共有されます。';
  }

  @override
  String get framesPackChoosePhotos => '写真を選ぶ';

  @override
  String tripMembersLoadFailed(String error) {
    return 'メンバーを読み込めませんでした：$error';
  }

  @override
  String get tripMembersSignedOut =>
      'ログアウトしています。この旅程の同期、メンバーの確認、退出にはログインしてください。';

  @override
  String get tripMembersPlanTogether => 'みんなで旅程を計画';

  @override
  String get tripMembersPlanTogetherBody =>
      'リンク、QR コード、6 文字のコードで友だちを招待できます。編集できるか閲覧だけかはあなたが選べます。';

  @override
  String get tripMembersInvitePeople => 'メンバーを招待';

  @override
  String get tripMembersSharedWithTrip => '旅程で共有';

  @override
  String get tripMembersSharedDaysStops => '日程とスポット';

  @override
  String get tripMembersSharedTimes => '時間と移動';

  @override
  String get tripMembersSharedTripNotes => '旅程のメモ';

  @override
  String get tripMembersSharedSpotFacts => 'スポット情報';

  @override
  String get tripMembersOnlyYou => '自分だけ';

  @override
  String get tripMembersPrivateLibrary => 'ライブラリ';

  @override
  String get tripMembersPrivateNotes => '自分のメモ';

  @override
  String get tripMembersPrivatePhotos => '写真・訪問記録・ギャラリーの比較画像';

  @override
  String tripMembersPeopleCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count 人',
    );
    return '$_temp0';
  }

  @override
  String get tripMembersInvite => '招待';

  @override
  String get tripMembersStopSharing => '共有を停止';

  @override
  String get tripMembersLeaveTrip => '旅程から退出';

  @override
  String get tripMembersLeaveNote => '退出時点の旅程のコピーが手元に残ります。同期されなくなるだけです。';

  @override
  String tripMembersStopSharingTitle(String trip) {
    return '「$trip」の共有を停止しますか？';
  }

  @override
  String get tripMembersFailStopSharing => '共有を停止できませんでした';

  @override
  String get tripMembersGalleryFrames => 'ギャラリーの比較画像';

  @override
  String get tripMembersGalleryFramesEditor =>
      'ギャラリーの比較画像は、Firebase Storage の転送料金を避けるため各端末に保存されます。自分の Google ドライブで同期するか、コンパクトな比較画像ファイルをオフラインで共有してください。';

  @override
  String get tripMembersGalleryFramesViewer =>
      'ギャラリーの比較画像は各端末に保存されます。ほかのメンバーが共有した比較画像ファイルを読み込むか、自分の比較画像をオフラインで共有してください。';

  @override
  String tripMembersFramesNotOnDrive(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'この端末の比較画像 $count 枚がまだ Google ドライブにありません。',
    );
    return '$_temp0';
  }

  @override
  String get tripMembersRemoveFromDrive => 'Google ドライブから自分の比較画像を削除';

  @override
  String tripMembersDownloadCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '比較画像 $count 枚をオフライン用にダウンロード',
    );
    return '$_temp0';
  }

  @override
  String get tripMembersDownloadFrames => '比較画像をオフライン用にダウンロード';

  @override
  String get tripMembersImportFrames => '比較画像を読み込む';

  @override
  String tripMembersLeaveTitle(String trip) {
    return '「$trip」から退出しますか？';
  }

  @override
  String get tripMembersLeaveBody =>
      '退出時点の旅程のコピーが手元に残ります。同期されなくなるだけです。もう一度参加するには、新しい招待が必要です。';

  @override
  String get tripMembersLeave => '退出';

  @override
  String get tripMembersFailLeave => '旅程から退出できませんでした';

  @override
  String tripMembersLeft(String trip) {
    return '「$trip」から退出しました。コピーは手元に残っています。';
  }

  @override
  String get tripMembersNobodyJoined => 'まだ誰も参加していないので、非公開の旅程に戻るだけです。';

  @override
  String tripMembersNameList(String names, String last) {
    return '$namesと$last';
  }

  @override
  String get tripMembersNameSeparator => '、';

  @override
  String tripMembersKeepCopyThen(int count, String who) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$whoの手元には、その時点の旅程のコピーが残ります。同期されなくなるだけです。',
    );
    return '$_temp0';
  }

  @override
  String tripMembersKeepCopyNow(int count, String who) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$whoの手元には、現在の旅程のコピーが残ります。同期されなくなるだけです。',
    );
    return '$_temp0';
  }

  @override
  String get tripMembersRoleOwner => 'オーナー';

  @override
  String get tripMembersRoleEditor => '編集可';

  @override
  String get tripMembersRoleViewer => '閲覧のみ';

  @override
  String get tripMembersYou => 'あなた';

  @override
  String tripMembersChangeRole(String name) {
    return '$nameの権限を変更';
  }

  @override
  String get tripMembersMakeViewOnly => '閲覧のみにする';

  @override
  String get tripMembersAllowEditing => '編集を許可';

  @override
  String get tripMembersMakeOwner => 'オーナーにする';

  @override
  String get tripMembersRemoveFromTrip => '旅程から外す';

  @override
  String tripMembersFailChangeRole(String name) {
    return '$nameの権限を変更できませんでした';
  }

  @override
  String tripMembersMakeOwnerTitle(String name) {
    return '$nameをオーナーにしますか？';
  }

  @override
  String tripMembersMakeOwnerBody(String name) {
    return '$nameはメンバーの招待、権限の変更、共有の停止ができるようになります。あなたは旅程に残り、引き続き編集できます。';
  }

  @override
  String tripMembersFailMakeOwner(String name) {
    return '$nameをオーナーにできませんでした';
  }

  @override
  String tripMembersRemoveTitle(String name) {
    return '$nameを旅程から外しますか？';
  }

  @override
  String tripMembersRemoveBody(String name) {
    return '$nameの手元には現在の旅程のコピーが残りますが、同期されなくなります。';
  }

  @override
  String tripMembersFailRemove(String name) {
    return '$nameを外せませんでした';
  }

  @override
  String get tripMembersInvitesLoadFailed => '招待を読み込めませんでした。';

  @override
  String get tripMembersInvites => '招待';

  @override
  String tripMembersInviteUntil(String role, String date) {
    return '$role · $dateまで';
  }

  @override
  String get tripMembersFailStopInvite => '招待を停止できませんでした';

  @override
  String get tripMembersStopInvite => '停止';

  @override
  String tripMembersErrorOffline(String failed) {
    return '$failed。オフラインのようです。インターネット接続が必要です。';
  }

  @override
  String tripMembersErrorTimeout(String failed) {
    return '$failed。サーバーから応答がありません。接続を確認してもう一度お試しください。';
  }

  @override
  String tripMembersErrorDenied(String failed) {
    return '$failed。このアカウントにはこの旅程でその操作を行う権限がありません。';
  }

  @override
  String tripMembersErrorOther(String failed, String error) {
    return '$failed：$error';
  }

  @override
  String plannerStopCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count か所',
    );
    return '$_temp0';
  }

  @override
  String get plannerBackupDay => '予備日';

  @override
  String plannerBackupTitled(String title) {
    return '予備 · $title';
  }

  @override
  String get plannerBackup => '予備';

  @override
  String plannerFreeDaysBefore(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count 日空けて',
    );
    return '$_temp0';
  }

  @override
  String get plannerNothingPlannedYet => 'まだ予定はありません';

  @override
  String get plannerAddFromBacklog => '未定から追加';

  @override
  String get plannerRemoveDay => 'この日を削除';

  @override
  String get plannerAddStopsToDay => 'この日にスポットを追加';

  @override
  String get plannerAddStopsHint => '先に場所を追加しましょう。日付や時間はあとからでも大丈夫です。';

  @override
  String get plannerNothingPlannedForDay => 'この日はまだ予定がありません。';

  @override
  String get plannerPinnedDate => '日付を固定済み';

  @override
  String get plannerPinDay => 'この日を日付に固定';

  @override
  String get plannerDayOptions => 'この日のオプション';

  @override
  String get plannerNameDay => 'この日に名前を付ける';

  @override
  String get plannerRenameDay => 'この日の名前を変更';

  @override
  String get plannerMoveToBackup => '予備日に移す';

  @override
  String get plannerAddToTripAsLast => '旅程の最終日として追加';

  @override
  String get plannerRemoveDayMoveFirst => 'この日を削除（先にスポットを移動）';

  @override
  String get plannerMarkNotVisited => '未訪問にする';

  @override
  String get plannerMarkVisited => '訪問済みにする';

  @override
  String plannerGroupSummary(int count, int visited) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count スポット',
    );
    return '$_temp0 · 訪問済み $visited';
  }

  @override
  String get plannerHideGroupStops => 'スポットを隠す';

  @override
  String get plannerShowGroupStops => 'スポットを表示';

  @override
  String plannerMinutes(int minutes) {
    return '$minutes 分';
  }

  @override
  String get plannerMovedStopToBacklogUnnamed => 'スポットを未定に移しました。';

  @override
  String plannerMovedToBacklog(String name) {
    return '「$name」を未定に移しました。';
  }

  @override
  String plannerMovedGroupToBacklog(int count, String group) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '「$group」（$count スポット）を未定に移しました。',
    );
    return '$_temp0';
  }

  @override
  String get plannerRemoveDayNotEmpty => '先にこの日のスポットを移動するか、未定に戻してください。';

  @override
  String plannerRemovedDay(String day) {
    return '$dayを削除しました。';
  }

  @override
  String plannerLoadFailed(String error) {
    return 'プランを読み込めませんでした：$error';
  }

  @override
  String get plannerTripDeleted => 'この旅程は削除されました。';

  @override
  String plannerSwappedDays(String first, String second) {
    return '$firstと$secondを入れ替えました。';
  }

  @override
  String get plannerBackupDayAdded => '予備日を旅程に追加しました。';

  @override
  String plannerMovedDayToBackup(String day) {
    return '$dayを予備日に移しました。';
  }

  @override
  String plannerNameDayTitle(String day) {
    return '$dayに名前を付ける';
  }

  @override
  String plannerRenameDayTitle(String day) {
    return '$dayの名前を変更';
  }

  @override
  String get plannerDayNameHint => '例：「宇治」「雨の日」。空欄にすると名前を外します。';

  @override
  String get plannerAddDayShort => '＋ 日';

  @override
  String get plannerBacklog => '未定';

  @override
  String get plannerPreviousDay => '前の日';

  @override
  String get plannerNextDay => '次の日';

  @override
  String get plannerDropToBacklog => 'ここにドロップで未定に移動';

  @override
  String plannerAddDayN(int n) {
    return '$n 日目を追加';
  }

  @override
  String get plannerNewDayNoDate => '旅程の開始日が決まると日付が付きます。';

  @override
  String plannerNewDayDate(String date) {
    return '$dateになります。';
  }

  @override
  String get plannerAddBackupDay => '予備日を追加';

  @override
  String get plannerDropForNewDay => 'またはスポットをここにドロップして新しい日を始めます。';

  @override
  String get plannerAllPlanned => 'すべて予定済み';

  @override
  String plannerNotPlannedCount(int count) {
    return '未定 $count';
  }

  @override
  String get plannerBacklogEditHint => 'スポットを長押しして日にドラッグします。';

  @override
  String get plannerBacklogHint => 'まだどの日にも入っていないスポットです。';

  @override
  String get plannerGridEditHint =>
      '日を長押しして別の日にドロップすると入れ替わります。日付は位置に残り、固定した日は動きません。';

  @override
  String get plannerDropToAddToTrip => 'ドロップで旅程に追加';

  @override
  String get plannerBackupDays => '予備日';

  @override
  String get plannerNoBackupDays => '予備日はありません。';

  @override
  String get plannerDropToMakeBackup => 'ドロップで予備日にする';

  @override
  String get plannerPinnedDayStays => '固定した日は動きません。動かすには 1 日表示で固定を外してください。';

  @override
  String get plannerNothingPlanned => '予定なし';

  @override
  String plannerMoreLines(int count) {
    return 'ほか $count 件';
  }

  @override
  String get plannerNotOnDay => 'まだどの日にも入っていません';

  @override
  String plannerStopNumber(int n) {
    return '$n 番目のスポット';
  }

  @override
  String plannerTimeRangeFixed(String range) {
    return '$range（時刻固定）';
  }

  @override
  String get plannerOwnSpot => '自分で追加した場所';

  @override
  String plannerSpotFrom(String source) {
    return '出典：$source';
  }

  @override
  String get plannerFactWhen => '日時';

  @override
  String get plannerFactGroup => 'グループ';

  @override
  String plannerTookOutOfGroup(String name, String group) {
    return '「$name」を「$group」から外しました。';
  }

  @override
  String get plannerTakeOutOfGroup => 'グループから外す';

  @override
  String get plannerFactTime => '時間';

  @override
  String get plannerAddTime => '時間を追加（任意）';

  @override
  String get plannerFactStarts => '開始';

  @override
  String get plannerStartFixed => '固定';

  @override
  String get plannerStartOfDay => '1 日の始まり';

  @override
  String get plannerStartAfterPrevious => '前のスポットの後';

  @override
  String get plannerChangeTime => '変更';

  @override
  String get plannerSetTime => '時間を設定';

  @override
  String get plannerClearFixedTime => '固定時刻を解除';

  @override
  String plannerStartsTooEarly(String time) {
    return '前のスポットが終わる前（$time）に始まります。';
  }

  @override
  String get plannerFactStay => '滞在';

  @override
  String get plannerStayShorter => '5 分短く';

  @override
  String get plannerStayLonger => '5 分長く';

  @override
  String get plannerFactTravel => '移動';

  @override
  String get plannerTravelLess => '移動を 5 分短く';

  @override
  String get plannerTravelMore => '移動を 5 分長く';

  @override
  String plannerTravelToNext(int minutes) {
    return '次のスポットまで $minutes 分';
  }

  @override
  String get plannerFactTripNote => '旅程メモ';

  @override
  String get plannerFactAddress => '住所';

  @override
  String get plannerFactAbout => '紹介';

  @override
  String get plannerFactGettingThere => 'アクセス';

  @override
  String get plannerFactHours => '営業時間';

  @override
  String get plannerOpenStopPage => 'スポットのページを開く';

  @override
  String get plannerMoveToBacklog => '未定に移す';

  @override
  String get plannerRemoveFromTrip => '旅程から削除';

  @override
  String get plannerMovesWithGroup => 'グループと一緒に移動します。単独で動かすにはグループから外してください。';

  @override
  String get plannerAddToDay => '日に追加';

  @override
  String get plannerMoveToAnotherDay => '別の日に移動';

  @override
  String plannerMovedToDay(String name, String day) {
    return '「$name」を$dayに移しました。';
  }

  @override
  String plannerRemoveStopTitle(String name) {
    return '「$name」を削除しますか？';
  }

  @override
  String get plannerRemoveStopBody => '旅程のメンバー全員から消えます。ライブラリは変わりません。';

  @override
  String plannerRemoveStopBodyOnDay(String day) {
    return '旅程のメンバー全員から消え、$dayからも外れます。ライブラリは変わりません。';
  }

  @override
  String plannerRemovedStop(String name) {
    return '「$name」を削除しました。';
  }

  @override
  String get plannerStartTime => '開始時刻';

  @override
  String plannerPinPickBetween(String from, String to) {
    return '$fromから$toまでの日付を選んでください。';
  }

  @override
  String plannerPinPickFrom(String date) {
    return '$date以降の日付を選んでください。';
  }

  @override
  String plannerPinPickUntil(String date) {
    return '$date以前の日付を選んでください。';
  }

  @override
  String get plannerPinPickAny => 'どの日付でも選べます。';

  @override
  String plannerPinNextPinned(String day, String date) {
    return '$dayは$dateに固定されていて、間の日にもそれぞれ日付が必要です。';
  }

  @override
  String plannerPinPickerHelp(String day) {
    return '$dayを固定する日付';
  }

  @override
  String plannerDayPinned(String day, String date) {
    return '$dayを$dateに固定しました。';
  }

  @override
  String plannerChangePinTitle(String day) {
    return '$dayの日付を変更';
  }

  @override
  String plannerPinTitle(String day) {
    return '$dayを日付に固定';
  }

  @override
  String get plannerPinExplain =>
      '固定した日は日付を保ったまま動きません。イベントや予約に便利です。その後の日はその日付から続きます。';

  @override
  String get plannerPinRangeEmpty => 'この日は今は固定できません。';

  @override
  String plannerDayUnpinned(String day) {
    return '$dayの固定を外しました。';
  }

  @override
  String get plannerUnpin => '固定を外す';

  @override
  String get plannerPickDate => '日付を選ぶ';

  @override
  String plannerAddToDayTitle(String day) {
    return '$dayに追加';
  }

  @override
  String get plannerBacklogEmpty =>
      'この旅程のスポットはすべて日に入っています。ライブラリから場所を追加するか、地図で新しい場所を選んでください。';

  @override
  String get plannerErrorNegativeStay => '滞在時間はマイナスにできません。';

  @override
  String get plannerErrorNegativeTime => '時刻はマイナスにできません。';

  @override
  String get plannerErrorNegativeTravel => '移動時間はマイナスにできません。';

  @override
  String get plannerErrorPinnedDay => '固定した日は動きません。先に固定を外してください。';

  @override
  String get homeFloatFrameTooltip => '他のアプリ上に比較画像をフローティング表示';

  @override
  String homeLoadTripsFailed(String error) {
    return '旅行を読み込めませんでした：$error';
  }

  @override
  String homeLoadTripFailed(String error) {
    return 'この旅行を読み込めませんでした：$error';
  }

  @override
  String homeTodayHeader(String date) {
    return '今日 · $date';
  }

  @override
  String homeDayOfTotal(int day, int total) {
    return '$day日目／全$total日';
  }

  @override
  String homeVisitedCount(int done, int total) {
    return '$done／$total 件訪問済み';
  }

  @override
  String get homeNoDayToday => 'この旅行には今日の日程がありません。';

  @override
  String homeNothingPlannedDay(int day) {
    return '$day日目の予定はまだありません。';
  }

  @override
  String get homeShootWithoutPlan => '予定がなくてもそのまま撮影できます。';

  @override
  String get homeOpenPlan => 'プランを開く';

  @override
  String get homePlanThisDay => 'この日を計画する';

  @override
  String get homeOpenMap => '地図を開く';

  @override
  String get homeEveryStopDone => '今日のスポットはすべて完了しました。';

  @override
  String homeStopDoneSnack(String name) {
    return '「$name」を完了にしました';
  }

  @override
  String homeNextStopTag(int number) {
    return '$number · 次';
  }

  @override
  String get homeTakePhoto => '写真を撮る';

  @override
  String get homeMarkDone => '完了にする';

  @override
  String get homeNextTripNoDates => '次の旅行 · 日程未定';

  @override
  String get homeRecentTripYesterday => '最近の旅行 · 昨日';

  @override
  String homeRecentTripDaysAgo(int days) {
    return '最近の旅行 · $days日前';
  }

  @override
  String get homeNextTripTomorrow => '次の旅行 · 明日';

  @override
  String homeNextTripInDays(int days) {
    return '次の旅行 · あと$days日';
  }

  @override
  String homeTripDayStopSummary(int days, int stops) {
    return '$days日間 · $stopsスポット';
  }

  @override
  String homeSingleDay(int day) {
    return '$day日目';
  }

  @override
  String homeDayRange(int start, int end) {
    return '$start〜$end日目';
  }

  @override
  String homeDaysNotPlanned(String days) {
    return '$daysは未計画';
  }

  @override
  String get homeViewTrip => '旅行を見る';

  @override
  String get homeContinuePlanning => '計画を続ける';

  @override
  String get homePlanPilgrimageTitle => '聖地巡礼を計画しよう';

  @override
  String get homePlanPilgrimageBody => 'アニメのスポットをライブラリに保存して、日ごとのルートを組めます。';

  @override
  String get homePlanTripButton => '旅行を計画';

  @override
  String get homeImportAnitabi => 'Anitabi からインポート';

  @override
  String homePhotosToEditCount(int count) {
    return '未編集の写真 $count 枚';
  }

  @override
  String get homePhotosToEditSubtitle => '現地でそのまま保存した写真';

  @override
  String get homeNearYouTitle => '近くのスポット';

  @override
  String get homeNearShowPlaces => '近くのライブラリのスポットを表示';

  @override
  String get homeNearNoLocation => '現在地を取得できませんでした。';

  @override
  String get homeNearTryAgain => '再試行';

  @override
  String get homeNearEmpty => '3 km 以内にライブラリのスポットはありません。';

  @override
  String get homeNearTakePhotoTooltip => 'ここで写真を撮る';

  @override
  String get photosDayToday => '今日';

  @override
  String get photosDayYesterday => '昨日';

  @override
  String get photosSemanticFallback => '写真';

  @override
  String get photosSemanticEdited => '編集済み';

  @override
  String get photosSemanticToEdit => '未編集';

  @override
  String get photoTitleFallback => '写真';

  @override
  String photoLoadFailed(String error) {
    return '写真を読み込めませんでした：$error';
  }

  @override
  String get photoDeleted => 'この写真は削除されました。';

  @override
  String get photoPanelEdited => '編集済み';

  @override
  String get photoPanelYourShot => '撮影した写真';

  @override
  String get photoPanelFrame => '比較画像';

  @override
  String get photoDetailKeptAsIs => 'そのまま保存';

  @override
  String get photoOpenPlace => 'スポットを開く';

  @override
  String get photoEdit => '編集';

  @override
  String get authTagline => '世界を巡ろう。最高の旅はここから。';

  @override
  String get authSignInWithGoogle => 'Google でログイン';

  @override
  String get authWaitingBrowserSignIn => 'ブラウザでのログインを待っています…';

  @override
  String get authSigningInDots => 'ログイン中…';

  @override
  String get authCancelling => 'キャンセル中…';

  @override
  String get authCancelSignIn => 'ログインをキャンセル';

  @override
  String get authDesktopPreviewNotice =>
      'デスクトップ版のクラウド同期はプレビュー機能です。ログインしなくても、すべての計画・地図機能をオフラインで使えます。';

  @override
  String get authSignInTimedOut => 'ログインがタイムアウトしました。もう一度お試しください。';

  @override
  String authSignInFailed(String error) {
    return 'ログインに失敗しました：$error';
  }

  @override
  String get sharingRoleOwner => 'オーナー';

  @override
  String get sharingRoleCanEdit => '編集可能';

  @override
  String get sharingRoleCanView => '閲覧のみ';

  @override
  String get sharingActionCreateInvite => '招待を作成';

  @override
  String get sharingActionStopInvite => '招待を停止';

  @override
  String sharingErrorOffline(String doing) {
    return '$doingできませんでした。オフラインのようです。この操作には接続が必要です。';
  }

  @override
  String sharingErrorTimeout(String doing) {
    return '$doingできませんでした。サーバーから応答がありませんでした。接続を確認してもう一度お試しください。';
  }

  @override
  String sharingErrorPermissionDenied(String doing) {
    return '$doingできませんでした。このアカウントにはこの旅でその操作を行う権限がありません。';
  }

  @override
  String sharingErrorGeneric(String doing, String error) {
    return '$doingできませんでした：$error';
  }

  @override
  String sharingInviteShareMessage(
    String tripTitle,
    String link,
    String code,
    String expires,
  ) {
    return 'Trip Planner で「$tripTitle」に参加：$link\nまたはアプリでコード $code を入力してください。有効期限：$expires まで。';
  }

  @override
  String get sharingSignedOutNotice =>
      'ログアウトしています。この旅を同期したり、メンバーを確認したり、退出するにはログインしてください。';

  @override
  String get sharingTryAgain => 'もう一度試す';

  @override
  String get sharingNoDatesYet => '日程は未定';

  @override
  String sharingFromDate(String date) {
    return '$date〜';
  }

  @override
  String sharingStopCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'スポット $count 件',
      zero: 'スポットはまだありません',
    );
    return '$_temp0';
  }

  @override
  String get webJoinInAppTitle => 'Chrome または Safari で開いてください';

  @override
  String get webJoinInAppBody =>
      'LINE や Instagram などのアプリ内ブラウザでは Google ログインが許可されていません。リンクをコピーしてブラウザで開いてください。';

  @override
  String get webJoinCopyLink => 'リンクをコピー';

  @override
  String get webJoinAndroidTitle => 'Android アプリをお持ちですか？';

  @override
  String get webJoinAndroidBody => 'アプリで参加できます。未インストールの場合はダウンロードページが開きます。';

  @override
  String get webJoinOpenInApp => 'アプリで開く';

  @override
  String get webJoinGetApk => 'APK を入手';

  @override
  String get webJoinLinkCopied => 'リンクをコピーしました。Chrome または Safari に貼り付けてください。';

  @override
  String inviteSheetTitle(String tripTitle) {
    return '「$tripTitle」に招待';
  }

  @override
  String get inviteSheetRolePrompt => 'できること';

  @override
  String get inviteSheetRoleEdit => '編集';

  @override
  String get inviteSheetRoleEditSubtitle => 'スポットの追加・移動・削除や、時間・旅メモの変更ができます。';

  @override
  String get inviteSheetRoleViewOnly => '閲覧のみ';

  @override
  String get inviteSheetRoleViewOnlySubtitle =>
      '予定の変更をリアルタイムで確認できますが、編集はできません。';

  @override
  String get inviteSheetFirstInviteNote =>
      'この旅で初めての招待のため、日程・スポット・旅メモがクラウドに同期されます。あなたのライブラリ、個人メモ、写真、ギャラリーの参考カットはこの端末に残ります（カスタム参考カットを送るには「メンバー」タブの共有機能を使ってください）。';

  @override
  String get inviteSheetCreateButton => '招待を作成';

  @override
  String get inviteSheetExpiryHint =>
      '招待は 7 日間有効で、リンクまたはコードを持つ人なら誰でも参加できます。いつでも停止できます。';

  @override
  String inviteSheetWorksUntil(String date) {
    return '$date まで有効';
  }

  @override
  String get inviteSheetCodeLabel => 'コード';

  @override
  String get inviteSheetCopyCodeTooltip => 'コードをコピー';

  @override
  String get inviteSheetQrSemantics => '招待リンクの QR コード';

  @override
  String get inviteSheetQrHint => 'スマホのカメラで読み取ると招待が開きます。';

  @override
  String get inviteSheetCopyLinkTooltip => 'リンクをコピー';

  @override
  String get inviteSheetShareButton => '招待を共有';

  @override
  String get inviteSheetStopButton => 'この招待を停止';

  @override
  String get inviteSheetSignInTitle => 'ログインしてメンバーを招待';

  @override
  String get inviteSheetSignInBody =>
      '共有した旅は Google アカウントに紐づけられ、誰が招待したか他のメンバーに表示されます。ログイン後、この旅に戻ります。';

  @override
  String inviteSheetShareSubject(String tripTitle) {
    return '「$tripTitle」に参加';
  }

  @override
  String get joinTripTitle => '旅に参加';

  @override
  String get joinTripInviteTitle => '招待';

  @override
  String get joinTripFallbackTrip => 'この旅';

  @override
  String get joinTripFallbackInviter => '招待した人';

  @override
  String get joinTripEnterAnotherCode => '別のコードを入力';

  @override
  String joinTripJoiningTitle(String tripTitle) {
    return '「$tripTitle」に参加しています';
  }

  @override
  String get joinTripJoiningSubtitle => '日程とスポットを取得中…';

  @override
  String joinTripJoinedTitle(String tripTitle) {
    return '「$tripTitle」に参加しました';
  }

  @override
  String get joinTripJoinedSlowSubtitle =>
      '日程とスポットのダウンロードが完了すると、「自分の旅」に表示されます。';

  @override
  String get joinTripGoToMyTrips => '自分の旅へ';

  @override
  String get joinTripFinding => '旅を探しています…';

  @override
  String get joinTripCheckingMembership => '参加済みか確認しています…';

  @override
  String get joinTripOfflineTitle => 'オフラインです';

  @override
  String get joinTripOfflineBody =>
      '旅を探して参加するにはインターネット接続が必要です。参加後はオフラインでも使えます。';

  @override
  String get joinTripAlreadyInTitle => 'すでにこの旅に参加しています';

  @override
  String joinTripAlreadyInBody(String tripTitle) {
    return '「$tripTitle」はあなたの旅リストにあります。';
  }

  @override
  String get joinTripOpenTrip => '旅を開く';

  @override
  String get joinTripExpiredTitle => 'この招待は期限切れです';

  @override
  String joinTripExpiredBody(String inviter) {
    return '招待の有効期限は 7 日間です。$inviter に新しい招待をもらってください。';
  }

  @override
  String get joinTripStoppedTitle => 'この招待は停止されました';

  @override
  String joinTripStoppedBody(String inviter) {
    return '旅のメンバーがこの招待を停止しました。まだ参加したい場合は、$inviter に新しい招待をもらってください。';
  }

  @override
  String get joinTripNotFoundTitle => 'この招待が見つかりませんでした';

  @override
  String get joinTripNotFoundBody =>
      'リンクが途中で切れている可能性があります。新しいリンクをもらうか、コードを入力してください。';

  @override
  String get joinTripEnterCode => 'コードを入力';

  @override
  String get joinTripLoadFailedTitle => 'この招待を読み込めませんでした';

  @override
  String get joinTripJoinFailedTitle => '旅に参加できませんでした';

  @override
  String get joinTripLoadErrorBody => '処理中にエラーが発生しました。少し待ってからもう一度お試しください。';

  @override
  String joinTripSignInTitle(String tripTitle) {
    return 'ログインして「$tripTitle」に参加';
  }

  @override
  String get joinTripSignInBody =>
      '共有した旅は Google アカウントに紐づけられ、誰が参加したか他のメンバーに表示されます。ログイン後、この招待に戻ります。';

  @override
  String get joinTripSigningIn => 'ログイン中…';

  @override
  String get joinTripCodeNotFoundError =>
      'このコードまたはリンクに一致する招待がありません。確認してもう一度お試しください。';

  @override
  String get joinTripLookupFailedError => '確認できませんでした。少し待ってからもう一度お試しください。';

  @override
  String get joinTripEnterCodePrompt => '招待のコードを入力してください。';

  @override
  String get joinTripCodeLabel => '招待コード';

  @override
  String get joinTripCodeHelper => '英数字 6 文字です。見間違いを防ぐため 0、O、1、I は使われません。';

  @override
  String get joinTripFindButton => '旅を探す';

  @override
  String get joinTripOrDivider => 'または';

  @override
  String get joinTripPasteLink => '招待リンクを貼り付け';

  @override
  String get joinTripQrHint => 'QR コードをお持ちですか？スマホのカメラで読み取ると、ここで招待が開きます。';

  @override
  String joinTripInvitedToEdit(String inviter) {
    return '$inviter さんから編集者として招待されました';
  }

  @override
  String joinTripInvitedToView(String inviter) {
    return '$inviter さんから閲覧者として招待されました';
  }

  @override
  String joinTripWorksUntil(String date) {
    return 'この招待は $date まで有効です';
  }

  @override
  String get joinTripPermEdit => 'スポットの追加・移動・削除や、時間・旅メモの変更ができます。';

  @override
  String get joinTripPermView => '予定の変更をリアルタイムで確認できますが、編集はできません。';

  @override
  String get joinTripPermSync => '変更は旅のメンバー全員にリアルタイムで届きます。';

  @override
  String get joinTripPermPrivate => 'あなたのライブラリ、個人メモ、写真は非公開のまま保たれます。';

  @override
  String get joinTripJoinButton => '旅に参加';

  @override
  String get joinTripNotNow => '今はしない';

  @override
  String get joinTripClipboardEmpty => 'クリップボードに招待リンクまたはコードがありません。';

  @override
  String get photosToEditTitle => '編集待ちの写真';

  @override
  String get photosToEditIntro => '現地でそのまま残した写真です。ここで編集するか、そのまま残すことができます。';

  @override
  String photosToEditSelectedCount(int count) {
    return '$count 件選択中';
  }

  @override
  String photosToEditKeepAction(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'このまま残す',
    );
    return '$_temp0';
  }

  @override
  String get photosToEditKeepOneTooltip => 'このまま残す';

  @override
  String photosToEditKeptSnackbar(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count 枚の写真をそのまま残しました。',
      one: 'そのまま残しました。',
    );
    return '$_temp0';
  }

  @override
  String get photosToEditUndo => '元に戻す';

  @override
  String get photosToEditToday => '今日';

  @override
  String get photosToEditYesterday => '昨日';

  @override
  String get photosToEditFallbackTitle => '写真';

  @override
  String get photosToEditWithFrame => '比較画像あり';

  @override
  String get photosToEditEmptyTitle => '編集待ちの写真はありません';

  @override
  String get photosToEditEmptyBody => '現地で残した写真は、編集するか「このまま残す」を選ぶまでここで待機します。';

  @override
  String get shootHereTitle => 'ここで撮る';

  @override
  String get shootHereRefreshTooltip => '現在地を再取得';

  @override
  String get shootHereWithoutPlace => '場所を指定せずに撮る';

  @override
  String get shootHereAnotherPlace => '別の場所の比較画像';

  @override
  String get shootHereFromGallery => 'ギャラリーから比較画像を選ぶ';

  @override
  String get shootHereNoReference => '比較画像なし';

  @override
  String get shootHereLocating => '現在地を取得しています…';

  @override
  String get shootHereLookingNearby => '近くの場所を探しています…';

  @override
  String shootHereLoadFailed(String error) {
    return '近くの場所を検索できませんでした：$error';
  }

  @override
  String shootHereRoughAccuracy(int meters) {
    return '位置情報の精度が低いため（±$meters m）、一部の場所が表示されない場合があります。';
  }

  @override
  String shootHereWithRoughAccuracy(String message, String rough) {
    return '$message$rough';
  }

  @override
  String shootHereNothingOnTrip(String radius) {
    return '$radius 以内に旅やライブラリの場所はありません。';
  }

  @override
  String shootHereNothingSaved(String radius) {
    return '$radius 以内に保存済みの場所はありません。';
  }

  @override
  String shootHereOpeningCamera(String name) {
    return '「$name」のカメラを開いています…';
  }

  @override
  String shootHereNoneTodayStops(String radius) {
    return '$radius 以内に今日の予定スポットはありません。';
  }

  @override
  String shootHereTodayStopsCount(int count, String radius) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$radius 以内に今日のスポットが $count 件あります（近い順）。',
      one: '$radius 以内に今日のスポットが 1 件あります。',
    );
    return '$_temp0';
  }

  @override
  String shootHerePlacesCount(int count, String radius) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$radius 以内に $count 件の場所があります（近い順）。',
      one: '$radius 以内に 1 件の場所があります。',
    );
    return '$_temp0';
  }

  @override
  String get shootHereNotThisPlace => 'この場所ではない';

  @override
  String shootHereOtherPlacesNearby(int count) {
    return '近くのその他の場所（$count）';
  }

  @override
  String get shootHereInTrip => '旅程内';

  @override
  String shootHereDayNumber(int day) {
    return '$day日目';
  }

  @override
  String get shootHereLocationOff => '位置情報がオフのため、周辺の場所を探せません。下のメニューから撮影できます。';

  @override
  String get shootHereLocationDenied =>
      '位置情報へのアクセスを許可すると周辺の場所が表示されます。下のメニューから撮影できます。';

  @override
  String get shootHereLocationDeniedForever =>
      'Trip Planner の位置情報アクセスがオフになっています。アプリの設定でオンにすると周辺の場所が表示されます。下のメニューから撮影できます。';

  @override
  String get shootHereNoFix => '現在地を取得できませんでした。開けた場所でもう一度お試しください。';

  @override
  String get shootHereAllow => '許可';

  @override
  String get shootHereNoFrameYet => '比較画像なし';

  @override
  String get cameraOpenSettings => '設定を開く';

  @override
  String get cameraTryAgain => 'もう一度試す';

  @override
  String get captureFramesFromWhichPlace => 'どの場所の比較画像を使いますか？';

  @override
  String get captureSavePhotoTo => '写真の保存先';

  @override
  String get captureSearchPlacesHint => '場所・作品・タグを検索';

  @override
  String get captureNoPlace => '場所なし';

  @override
  String get captureNoPlaceSubtitle => '端末のギャラリーのみに保存';

  @override
  String get captureNewPlace => '新しい場所';

  @override
  String get captureNewPlaceSubtitle => 'ライブラリに追加してから、そこに写真を保存します';

  @override
  String get captureLibraryEmpty => 'ライブラリにまだ場所がありません。';

  @override
  String captureNoPlaceMatch(String query) {
    return '「$query」に一致する場所がありません。';
  }

  @override
  String get capturePlacesOnTodaysTrip => '今日の旅';

  @override
  String get capturePlacesAll => 'すべての場所';

  @override
  String captureFrameCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '比較画像 $count 枚',
    );
    return '$_temp0';
  }

  @override
  String get captureNoFramesForPlace => 'この場所にはまだ比較画像がありません。場所のページで追加してください。';

  @override
  String get captureWhichFrame => 'どの比較画像にしますか？';

  @override
  String get captureAnimeFrameFallback => '比較画像';

  @override
  String get captureFrameFileMissing => 'この端末にその比較画像のファイルが見つかりません。';

  @override
  String get cameraFloatShown =>
      '比較画像が他のアプリの上に表示されました。カメラに切り替えて撮影してください。ダブルタップで小さな点に縮小、タップして ✕ で閉じられます。';

  @override
  String get cameraFloatFailed => '比較画像を表示できませんでした。';

  @override
  String cameraPickImageFailed(String error) {
    return '画像を選択できませんでした：$error';
  }

  @override
  String get cameraFrameNotOnPhone =>
      'この比較画像はまだ端末に保存されていません。オンラインのときにもう一度お試しください。';

  @override
  String get cameraRefIntroCamera =>
      '比較画像はドラッグやピンチ操作できる小窓でカメラの上に浮かびます。タップで透明度調整、ダブルタップで小さな点に縮小できます。';

  @override
  String get cameraRefIntroFloat =>
      '閉じるまで比較画像がすべてのアプリの上に表示されるため、お使いのカメラアプリで好きなだけ撮影できます。ダブルタップで小さな点に縮小できます。';

  @override
  String get cameraRefThisPlaceFrames => 'この場所の比較画像';

  @override
  String get cameraRefAPlaceFrames => '場所の比較画像';

  @override
  String get cameraRefPickFromGallery => 'ギャラリーから比較画像を選ぶ';

  @override
  String get cameraRefNoRefSubtitle => 'そのままカメラを開きます。あとから編集画面で追加することもできます。';

  @override
  String get cameraOverlayTitleFloat => '比較画像を他のアプリの上に表示しますか？';

  @override
  String get cameraOverlayTitleCamera => '比較画像をカメラの上に表示しますか？';

  @override
  String get cameraOverlayBodyFloat =>
      'Trip Planner に「他のアプリの上に重ねて表示」を許可してから、もう一度お試しください。';

  @override
  String get cameraOverlayBodyCamera =>
      'Trip Planner に「他のアプリの上に重ねて表示」を許可してから、もう一度カメラを開いてください。';

  @override
  String get cameraOverlayRestrictedNote =>
      'Android で設定が制限されている（「アクセスが拒否されました」）と表示される場合は、「アプリ情報」を開いて右上の ⋮ から「制限付き設定を許可」を選び、戻って許可してください。ダウンロードした APK からインストールしたアプリでは Android がこの操作を求めます。';

  @override
  String get cameraOverlayWithoutNote =>
      '許可しなくても撮影できます。好きなだけ撮ってから「戻る」を押すと、比較画像と見比べながら残す写真を選べます。';

  @override
  String get cameraOverlayShootWithout => '表示せずに撮る';

  @override
  String get cameraOverlayAppInfo => 'アプリ情報';

  @override
  String cameraUnavailable(String error) {
    return 'カメラを利用できません：$error';
  }

  @override
  String get shotPlanFallbackIt => 'この場所';

  @override
  String get shotPlanFallbackThisPlace => 'この場所';

  @override
  String shotPlanMarkedDone(String name) {
    return '「$name」を完了にしました。';
  }

  @override
  String shotPlanMarkedNotDone(String name) {
    return '「$name」を未完了に戻しました。';
  }

  @override
  String shotPlanAddedToDay(String name, int day) {
    return '「$name」を $day日目に追加しました。';
  }

  @override
  String shotPlanAddedToDayDone(String name, int day) {
    return '「$name」を $day日目に追加し、完了にしました。';
  }

  @override
  String shotPlanUpdateFailed(String tripTitle, String error) {
    return '「$tripTitle」を更新できませんでした：$error';
  }

  @override
  String shotPlanProgress(int shot, int total) {
    String _temp0 = intl.Intl.pluralLogic(
      total,
      locale: localeName,
      other: '$shot / $total カット撮影済み',
    );
    return '$_temp0';
  }

  @override
  String shotPlanPlannedForDay(int day) {
    return '$day日目の予定';
  }

  @override
  String shotPlanMarkDone(String name) {
    return '「$name」を完了にする';
  }

  @override
  String shotPlanAddToDay(String name, int day) {
    return '「$name」を $day日目に追加';
  }

  @override
  String get shotPlanNotInTrip => 'まだ旅に入っていません';

  @override
  String get shotPlanNotOnDay => 'まだ日程に未割当';

  @override
  String get shotPlanMarkItDone => '完了としてマーク';

  @override
  String shotSeriesPartialSave(int saved, int total) {
    return '$total 枚中 $saved 枚のみ保存されました。もう一度お試しください。';
  }

  @override
  String shotSeriesPartialSaveError(int saved, int total, String error) {
    return '$total 枚中 $saved 枚のみ保存されました：$error。もう一度お試しください。';
  }

  @override
  String get shotSeriesFallbackPlace => 'この場所';

  @override
  String shotSeriesSavedGallery(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count 枚の写真をギャラリーに保存しました。',
      one: '写真をギャラリーに保存しました。',
    );
    return '$_temp0';
  }

  @override
  String shotSeriesSavedPlaceGalleryFailed(
    int count,
    String placeName,
    String error,
  ) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count 枚の写真を「$placeName」に保存しました。ギャラリーへの保存に失敗しました：$error',
      one: '写真を「$placeName」に保存しました。ギャラリーへの保存に失敗しました：$error',
    );
    return '$_temp0';
  }

  @override
  String shotSeriesSavedPlace(int count, String placeName) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count 枚の写真を「$placeName」に保存しました。',
      one: '写真を「$placeName」に保存しました。',
    );
    return '$_temp0';
  }

  @override
  String shotSeriesSavedPlaceAndGallery(int count, String placeName) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count 枚の写真を「$placeName」とギャラリーに保存しました。',
      one: '写真を「$placeName」とギャラリーに保存しました。',
    );
    return '$_temp0';
  }

  @override
  String shotSeriesDiscardTitle(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'これら $count 枚の写真を破棄しますか？',
      one: 'この写真を破棄しますか？',
    );
    return '$_temp0';
  }

  @override
  String get shotSeriesDiscardBody => '選ぶまでここに一時保存されているだけなので、破棄すると削除されます。';

  @override
  String get shotSeriesDiscardButton => '破棄';

  @override
  String shotSeriesFrameOf(int index, int total) {
    return '比較画像 $index / $total';
  }

  @override
  String get shotSeriesFrameSingle => '比較画像';

  @override
  String get shotSeriesTitleFallback => '撮影した写真';

  @override
  String shotSeriesShotCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count 枚',
    );
    return '$_temp0';
  }

  @override
  String get shotSeriesOpeningCamera => 'カメラを開いています…';

  @override
  String shotSeriesReopeningCamera(String countLabel) {
    return '$countLabel · カメラを再度開いています…';
  }

  @override
  String shotSeriesTapToKeep(String countLabel) {
    return '$countLabel · 残す写真をタップ';
  }

  @override
  String shotSeriesShotOf(int index, int total) {
    return '$index / $total 枚目';
  }

  @override
  String get shotSeriesTakeMore => 'もっと撮る';

  @override
  String get shotSeriesPickToKeep => '残す写真を選ぶ';

  @override
  String shotSeriesKeepCount(int count) {
    return '$count 枚を残す';
  }

  @override
  String get shotSeriesKept => '残す';

  @override
  String get shotSeriesNotKept => '残さない';

  @override
  String get cameraDesktopUnsupported => 'アニメカメラはモバイル端末と Web ブラウザでのみ利用できます。';

  @override
  String get cameraNotFound => 'カメラが見つかりません。';

  @override
  String cameraError(String error) {
    return 'カメラエラー：$error';
  }

  @override
  String cameraCaptureFailed(String error) {
    return '撮影に失敗しました：$error';
  }

  @override
  String cameraScreenCropFailed(String error) {
    return '画面比率のトリミングに失敗したため元画像を使用します：$error';
  }

  @override
  String cameraFlashUnavailable(String error) {
    return 'フラッシュを使用できません：$error';
  }

  @override
  String cameraZoomUnavailable(String error) {
    return 'ズームを使用できません：$error';
  }

  @override
  String get cameraUseBrowserPicker => 'ブラウザのカメラ／写真選択を使う';

  @override
  String get cameraGoBack => '戻る';

  @override
  String cameraPickerFailed(String error) {
    return '写真選択を開けませんでした：$error';
  }

  @override
  String get cameraRefLoadFailed => '比較画像を読み込めませんでした';

  @override
  String get cameraFrameModeNative => '標準';

  @override
  String get cameraFrameModeFill => '全画面';

  @override
  String get libraryKindAnime => 'アニメ';

  @override
  String get libraryKindTags => 'タグ';

  @override
  String get libraryKindRegions => '地域';

  @override
  String get libraryMoreTooltip => 'その他';

  @override
  String get libraryNone => 'なし';

  @override
  String libraryPlaceCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count か所',
    );
    return '$_temp0';
  }

  @override
  String labelRemoveSemantic(String name) {
    return '「$name」を削除';
  }

  @override
  String get labelAddTitle => 'ラベルを追加';

  @override
  String labelCreateNamed(String name) {
    return '「$name」を作成';
  }

  @override
  String get labelsTitle => 'ラベル';

  @override
  String get labelsAllInUse => 'すべてのラベルが使用中です。';

  @override
  String labelsDeletedUnused(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '未使用のラベルを $count 件削除しました。',
    );
    return '$_temp0';
  }

  @override
  String get labelsDeleteUnusedMenu => '未使用のラベルを削除';

  @override
  String get labelsNewButton => '新しいラベル';

  @override
  String get labelsNewAnimeTitle => '新しいアニメのラベル';

  @override
  String get labelsNewTagTitle => '新しいタグのラベル';

  @override
  String get labelsNewRegionTitle => '新しい地域のラベル';

  @override
  String labelsCreated(String name) {
    return '「$name」を作成しました。';
  }

  @override
  String labelsLoadFailed(String error) {
    return 'ラベルを読み込めませんでした：$error';
  }

  @override
  String get labelsEmptyAnime => 'アニメのラベルはまだありません。場所のページで追加するか、ここで作成してください。';

  @override
  String get labelsEmptyTags => 'タグはまだありません。場所のページで追加するか、ここで作成してください。';

  @override
  String get labelsEmptyRegions => '地域のラベルはまだありません。場所のページで追加するか、ここで作成してください。';

  @override
  String get labelsOptionsTooltip => 'ラベルのオプション';

  @override
  String get labelsMergeIntoMenu => '統合先を選ぶ…';

  @override
  String get labelsRenameTitle => 'ラベル名を変更';

  @override
  String labelsRenameMerged(String name) {
    return '「$name」はすでに存在するため、2つを統合しました。';
  }

  @override
  String labelsRenamed(String name) {
    return '「$name」に名前を変更しました。';
  }

  @override
  String labelsMergeSheetTitle(String name) {
    return '「$name」の統合先を選択';
  }

  @override
  String labelsMerged(String source, String target) {
    return '「$source」を「$target」に統合しました。';
  }

  @override
  String labelsDeleteTitle(String name) {
    return '「$name」を削除しますか？';
  }

  @override
  String get labelsDeleteBodyUnused => 'このラベルが付いた場所はありません。';

  @override
  String labelsDeleteBodyUsed(String placesText) {
    return '$placesText から外れます。場所自体は残ります。';
  }

  @override
  String labelsDeleted(String name) {
    return '「$name」を削除しました。';
  }

  @override
  String get libraryBulkAddSubtitle => 'すでに旅にある場所はスキップされ、残りは未定リストに入ります。';

  @override
  String libraryBulkAdded(String placesText, String tripTitle) {
    return '$placesText を「$tripTitle」に追加しました。';
  }

  @override
  String libraryBulkAddedSkipped(
    String placesText,
    String tripTitle,
    int skipped,
  ) {
    return '$placesText を「$tripTitle」に追加しました（$skipped 件は追加済みのためスキップ）。';
  }

  @override
  String libraryMergeTitle(String placesText) {
    return '$placesText を統合';
  }

  @override
  String get libraryMergeBody =>
      '同じスポットが重複して保存されている場合に使います。残す 1 件を選ぶと、その名前と情報が残り、他の場所のラベル・比較画像・写真・訪問記録やメモが統合されます。';

  @override
  String get libraryKeepButton => '残す';

  @override
  String libraryMergedPlaces(String placesText, String name) {
    return '$placesText を「$name」に統合しました。';
  }

  @override
  String libraryBulkRemoveTitle(String placesText) {
    return 'ライブラリから $placesText を削除しますか？';
  }

  @override
  String libraryBulkRemoveDeletedPart(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count か所はメモや写真とともに削除されます。',
    );
    return '$_temp0';
  }

  @override
  String libraryBulkRemoveHiddenPart(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count か所は旅で使われているため、旅には残りライブラリでのみ非表示になります。',
    );
    return '$_temp0';
  }

  @override
  String get libraryRemoveButton => '削除';

  @override
  String libraryBulkRemovedDeleted(String placesText) {
    return '$placesText を削除しました。';
  }

  @override
  String libraryBulkRemovedHidden(int count, String placesText) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '旅に含まれる $placesText を非表示にしました。',
    );
    return '$_temp0';
  }

  @override
  String get libraryStopSelectingTooltip => '選択を終了';

  @override
  String librarySelectedCount(int count) {
    return '$count 件選択中';
  }

  @override
  String get librarySelectAllTooltip => 'すべて選択';

  @override
  String get libraryEditLabelsTooltip => 'ラベルを編集';

  @override
  String get libraryMergePlacesTooltip => '場所を統合';

  @override
  String get libraryRemoveFromLibrary => 'ライブラリから削除';

  @override
  String get libraryImportAnitabi => 'Anitabi からインポート';

  @override
  String get libraryShowAsList => 'リストで表示';

  @override
  String get libraryShowOnMap => '地図で表示';

  @override
  String libraryLoadFailed(String error) {
    return 'ライブラリを読み込めませんでした：$error';
  }

  @override
  String get librarySearchHint => '場所やラベルを検索';

  @override
  String get libraryClearSearchTooltip => '検索をクリア';

  @override
  String get libraryNoPlacesMatch => '一致する場所がありません。';

  @override
  String get libraryNoSavedPlaces => '保存済みの場所がありません。旅のみにある場所は非表示になっています。';

  @override
  String get libraryAddPlaceFab => '場所を追加';

  @override
  String libraryBulkLabelsTitle(String placesText) {
    return '$placesText のラベル';
  }

  @override
  String libraryBulkLabelAdded(String name, String placesText) {
    return '「$name」を $placesText に追加しました。';
  }

  @override
  String get libraryAddLabelToAll => 'すべてにラベルを追加';

  @override
  String get libraryOnThesePlaces => '付いているラベル';

  @override
  String libraryOnCountOfTotal(int count, int total) {
    return '$total 件中 $count 件に付与';
  }

  @override
  String libraryBulkLabelRemoved(String name, String placesText) {
    return '「$name」を $placesText から外しました。';
  }

  @override
  String get libraryRemoveFromAll => 'すべてから外す';

  @override
  String libraryOnlyInTripsCount(int count) {
    return '旅のみ · $count';
  }

  @override
  String get libraryClearLabels => 'ラベルをクリア';

  @override
  String get libraryLabelFilterHint => '選んだラベルのいずれかが付いた場所を表示します。';

  @override
  String get librarySearchShort => '検索';

  @override
  String get libraryShowPlaces => '場所を表示';

  @override
  String get libraryOnlyInTrips => '旅のみ';

  @override
  String libraryInTripsBadge(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count 件の旅に収録',
    );
    return '$_temp0';
  }

  @override
  String get libraryOpenButton => '開く';

  @override
  String get libraryEmptyTitle => 'ライブラリはまだ空です';

  @override
  String get libraryEmptyBody => '行きたい場所を保存して、アニメ・タグ・地域で整理しましょう。';

  @override
  String get libraryEmptyAddPlace => '場所を追加';

  @override
  String get libraryEmptyRestoreBackup => 'バックアップから復元';

  @override
  String tripPickerLoadFailed(String error) {
    return '旅を読み込めませんでした：$error';
  }

  @override
  String get tripPickerTitle => '旅に追加';

  @override
  String get tripPickerDefaultSubtitle => '日程を決めるまで旅の未定リストに入ります。';

  @override
  String get tripPickerEmpty => 'まだ旅がありません。「自分の旅」で作成してください。';

  @override
  String get tripPickerAlreadyInRepeat =>
      'すでにこの旅にあります。選択すると 2 つ目のスポットとして追加します。';

  @override
  String get tripPickerAlreadyIn => 'すでにこの旅にあります';

  @override
  String tripPickerStopCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'スポット $count 件',
    );
    return '$_temp0';
  }

  @override
  String get backupWebUnavailableTitle => 'Web 版では利用できません';

  @override
  String get backupWebBackupBody => 'オフラインのライブラリバックアップはモバイルまたはデスクトップアプリが必要です。';

  @override
  String get backupWebRestoreBody => 'バックアップファイルからの復元はモバイルまたはデスクトップアプリが必要です。';

  @override
  String backupConfirmBody(String contents, String size) {
    return '$contents（約 $size）。\n\n共有中の旅はファイルに含まれません（新しい端末でログインすると戻ります）。自分で追加した比較画像は含まれます。';
  }

  @override
  String get backupConfirmButton => 'バックアップ';

  @override
  String get backupProgressTitle => 'バックアップ中';

  @override
  String get backupFailedTitle => 'バックアップできませんでした';

  @override
  String get backupCannotRestoreTitle => 'このファイルは復元できません';

  @override
  String get backupRestoreConfirmTitle => 'このバックアップから復元しますか？';

  @override
  String backupRestoreConfirmBodyUndated(String contents) {
    return '内容：$contents。\n\nこの端末にあるデータは変更・削除されず、まだない項目だけが追加されます。';
  }

  @override
  String backupRestoreConfirmBodyDated(String date, String contents) {
    return '$date のバックアップ：$contents。\n\nこの端末にあるデータは変更・削除されず、まだない項目だけが追加されます。';
  }

  @override
  String get backupRestoreButton => '復元';

  @override
  String get backupRestoringTitle => '復元中';

  @override
  String get backupRestoreFailedTitle => '復元できませんでした';

  @override
  String get backupRestoredTitle => '復元しました';

  @override
  String backupCountPlaces(int count, String formatted) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '場所 $formatted か所',
    );
    return '$_temp0';
  }

  @override
  String backupCountPrivateTrips(int count, String formatted) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '非公開の旅 $formatted 件',
    );
    return '$_temp0';
  }

  @override
  String backupCountPhotos(int count, String formatted) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '写真 $formatted 枚',
    );
    return '$_temp0';
  }

  @override
  String backupCountFrames(int count, String formatted) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '比較画像 $formatted 枚',
    );
    return '$_temp0';
  }

  @override
  String backupCountFiles(int count, String formatted) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$formatted ファイル',
    );
    return '$_temp0';
  }

  @override
  String get backupListSeparator => '、';

  @override
  String get backupListLastSeparator => '、';

  @override
  String get backupRestoreNothingNew =>
      '新しく追加する項目はありませんでした。バックアップ内のデータはすべて端末に存在します。';

  @override
  String backupRestoreAdded(String items) {
    return '$items を追加しました。';
  }

  @override
  String backupRestoreAlreadyHere(int count, String formatted) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$formatted 件の場所と旅はすでに存在するため、そのまま残しました。',
      one: '1 件の場所または旅はすでに存在するため、そのまま残しました。',
    );
    return '$_temp0';
  }

  @override
  String get backupRestoreSharedNote => '共有中の旅はログインすると戻ります。';

  @override
  String get backupUnder1Mb => '1 MB 未満';

  @override
  String get backupOkButton => 'OK';

  @override
  String get backupGettingReady => '準備しています…';

  @override
  String backupFileProgress(String done, String totalFiles) {
    return '$totalFiles 中 $done 完了';
  }

  @override
  String get compareSideYourPlace => '自分の場所';

  @override
  String get compareSideThisStop => 'このスポット';

  @override
  String get compareSideYourLibrary => 'ライブラリ';

  @override
  String get compareDirN => '北';

  @override
  String get compareDirNE => '北東';

  @override
  String get compareDirE => '東';

  @override
  String get compareDirSE => '南東';

  @override
  String get compareDirS => '南';

  @override
  String get compareDirSW => '南西';

  @override
  String get compareDirW => '西';

  @override
  String get compareDirNW => '北西';

  @override
  String get compareFieldName => '名前';

  @override
  String get compareFieldLocation => '位置';

  @override
  String get compareFieldDescription => '説明';

  @override
  String get compareFieldAddress => '住所';

  @override
  String get compareFieldOpeningHours => '営業時間';

  @override
  String get compareFieldContact => '連絡先';

  @override
  String get compareFieldGettingThere => 'アクセス';

  @override
  String get compareFieldLinks => 'リンク';

  @override
  String get compareFieldSourceLink => '出典リンク';

  @override
  String get compareNounName => '名前';

  @override
  String get compareNounDescription => '説明';

  @override
  String get compareNounAddress => '住所';

  @override
  String get compareNounOpeningHours => '営業時間';

  @override
  String get compareNounContact => '連絡先';

  @override
  String get compareNounAccessTips => 'アクセス方法';

  @override
  String get compareNounLinks => 'リンク';

  @override
  String get compareNounSourceUrl => '出典リンク';

  @override
  String compareHintPuts(String other, String where) {
    return '$other ではこのスポットが $where にあります';
  }

  @override
  String compareHintMoved(String other, String where) {
    return '$other でこのスポットが $where 移動しました';
  }

  @override
  String compareHintWithOneMore(String lead, String noun) {
    return '$lead、さらに$nounも異なります';
  }

  @override
  String compareHintWithMore(String lead, int count) {
    return '$lead、ほか $count 件の違いがあります';
  }

  @override
  String compareHintDifferentField(String other, String noun) {
    return '$other の$nounが異なります';
  }

  @override
  String compareHintDiffersIn(String other, int count) {
    return '$other と $count 件の違いがあります';
  }

  @override
  String compareHintHasChanges(String other, int count) {
    return '$other でこのスポットに $count 件の変更があります';
  }

  @override
  String get compareButton => '比較';

  @override
  String get compareSheetTitleStopLibrary => 'このスポットとライブラリ';

  @override
  String get compareSheetTitlePlaceAnitabi => '自分の場所と Anitabi';

  @override
  String get compareSheetViewerOnly => 'この旅は閲覧のみのため、スポットはそのままになります。';

  @override
  String get compareSheetExplainStopLibrary =>
      '「こちらを使う」を選ぶとライブラリの値がこのスポットにコピーされます。「自分のまま残す」を選ぶとこの違いは非表示になります。';

  @override
  String get compareSheetExplainPlaceAnitabi =>
      '「こちらを使う」を選ぶと Anitabi の値が自分の場所にコピーされます。「自分のまま残す」を選ぶとこの違いは非表示になります。';

  @override
  String get compareNothing => 'なし';

  @override
  String compareLocationStopFromLibrary(String other, String where) {
    return '$other：このスポットから $where';
  }

  @override
  String compareLocationPlaceFromAnitabi(String other, String where) {
    return '$other：自分の場所から $where';
  }

  @override
  String get compareKeepMine => '自分のまま残す';

  @override
  String get compareUseThis => 'こちらを使う';

  @override
  String anitabiFrameSemantic(String name) {
    return '「$name」の比較画像';
  }

  @override
  String get anitabiNoSpots => 'Anitabi にはまだこの作品のスポットがありません。';

  @override
  String get anitabiBlocked =>
      '現在このネットワークからのアクセスが Anitabi に制限されています。通常 1 日ほどで解除されますが、すぐ再試行すると長引くことがあります。';

  @override
  String get anitabiUnreachable => 'Anitabi に接続できませんでした。接続を確認してもう一度お試しください。';

  @override
  String get anitabiSaveToLibrary => 'ライブラリに保存';

  @override
  String anitabiSaveToLibrarySubtitle(int count) {
    return '$count 件のスポットに作品ラベルを付けて保存';
  }

  @override
  String get anitabiSaveAndAddToTrip => '保存して旅にも追加';

  @override
  String get anitabiSaveAndAddSubtitle => '日程を決めるまで旅の未定リストに入ります';

  @override
  String get anitabiTripPickerSubtitle => 'すでに旅にあるスポットはスキップされます。';

  @override
  String get anitabiSavingSpots => 'スポットを保存しています…';

  @override
  String anitabiDownloadingFrames(int done, int total) {
    return '比較画像をダウンロード中（$done/$total）…';
  }

  @override
  String anitabiAddingToTrip(String tripTitle) {
    return '「$tripTitle」に追加しています…';
  }

  @override
  String anitabiImportedNew(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '新しいスポットを $count 件インポートしました。',
    );
    return '$_temp0';
  }

  @override
  String anitabiAlreadyInLibrary(int count) {
    return '$count 件はすでにライブラリにありました。';
  }

  @override
  String anitabiAddedToTripSummary(int count, String tripTitle) {
    return '$count 件を「$tripTitle」に追加しました。';
  }

  @override
  String anitabiFramesDownloading(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '比較画像 $count 枚をダウンロード中です。',
    );
    return '$_temp0';
  }

  @override
  String anitabiImportFailed(String error) {
    return 'スポットをインポートできませんでした：$error';
  }

  @override
  String get anitabiSearchHint => '作品名（例：響け！ユーフォニアム）';

  @override
  String get anitabiSearchIntro =>
      '作品を探して、保存したい聖地スポットを選びます。スポットと比較画像は Anitabi（anitabi.cn）より CC BY-NC-SA 4.0 で提供されています。';

  @override
  String get anitabiNoAnimeFound => '作品が見つかりませんでした。日本語タイトルでお試しください。';

  @override
  String get anitabiLoadingSpots => 'Anitabi からスポットを読み込んでいます…';

  @override
  String anitabiSpotCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'スポット $count 件',
    );
    return '$_temp0';
  }

  @override
  String anitabiWithoutLocation(int count) {
    return '座標なし $count 件';
  }

  @override
  String anitabiChipAll(int count) {
    return 'すべて $count';
  }

  @override
  String anitabiChipWithFrames(int count) {
    return '比較画像あり $count';
  }

  @override
  String get anitabiInYourLibrary => 'ライブラリに保存済み';

  @override
  String get anitabiNoLocationLabel => 'Anitabi に座標なし';

  @override
  String get anitabiImporting => 'インポート中…';

  @override
  String anitabiImportButton(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count 件をインポート',
    );
    return '$_temp0';
  }

  @override
  String get placeNameRequired => '場所の名前を入力してください。';

  @override
  String get placeSaved => '保存しました。';

  @override
  String get placeEditingTitle => '編集中';

  @override
  String get placeAddAnimeFrames => '比較画像を追加';

  @override
  String get placeUseAsCoverMenu => 'この比較画像をカバーにする';

  @override
  String get placeSaveToLibrary => 'ライブラリに保存';

  @override
  String get placeAddToTrip => '旅に追加';

  @override
  String get placeVisitAlreadyToday => '今日はすでに記録済みです。';

  @override
  String get placeVisitAddedToday => '今日の訪問を記録しました。';

  @override
  String get placeAboutThisSpot => 'このスポットについて';

  @override
  String get placeMyNote => '自分メモ';

  @override
  String get placeMyNoteHint => '自分にだけ見えるメモ（すべての旅で共通）：アングル、機材、次回試したいことなど';

  @override
  String get placeFrameNotOnPhone =>
      'この比較画像はまだ端末に保存されていません。オンラインのときにもう一度お試しください。';

  @override
  String placeAddedGalleryFrames(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '比較画像を $count 枚追加しました（この端末のみに保存され、自動同期されません）。',
    );
    return '$_temp0';
  }

  @override
  String get placeAddedImageLink => '画像リンクを追加しました。';

  @override
  String get placeCoverUpdated => 'この比較画像をカバーに設定しました。';

  @override
  String get placeSavedToLibrary => 'ライブラリに保存しました。';

  @override
  String placeDeleteTitle(String name) {
    return '「$name」を削除しますか？';
  }

  @override
  String get placeDeleteBody => '比較画像・メモ・写真も一緒に削除されます。ラベルは残ります。';

  @override
  String placeDeleted(String name) {
    return '「$name」を削除しました。';
  }

  @override
  String get placeRemovedKeptInTrips => 'ライブラリから削除しました。旅には残ります。';

  @override
  String get placeDirectionsFailed => '地図アプリを開けませんでした。';

  @override
  String get placeAnitabiMissing => 'このスポットの Anitabi データはこの端末にもう残っていません。';

  @override
  String placeUpdateFailed(String error) {
    return '場所を更新できませんでした：$error';
  }

  @override
  String placeAddAgainTitle(String name) {
    return '「$name」をもう一度追加しますか？';
  }

  @override
  String get placeAddSecondStopAction => '2 つ目のスポットとして追加';

  @override
  String placeAddAgainMessage(String tripTitle) {
    return '「$tripTitle」にはすでにこの場所があります。夕方と夜など別の予定として管理できるよう、区別しやすい名前を付けてください。';
  }

  @override
  String placeAddedToTrip(String tripTitle) {
    return '「$tripTitle」に追加しました。日程を決めるまで未定リストに入ります。';
  }

  @override
  String get placeAnimeFrameFallback => '比較画像';

  @override
  String get placeUseAsCover => 'カバーにする';

  @override
  String get placeDeletedFrame => '比較画像を削除しました。';

  @override
  String get placeFactGettingThere => 'アクセス';

  @override
  String get placeFactAbout => '概要';

  @override
  String get placeFactHours => '営業時間';

  @override
  String get placeFactContact => '連絡先';

  @override
  String get placeFactLinks => 'リンク';

  @override
  String get placeLabelChip => 'ラベル';

  @override
  String get placeSourceAnitabi => 'スポットデータ提供：Anitabi（CC BY-NC-SA 4.0）';

  @override
  String placeSourceOther(String source) {
    return 'スポットデータ提供：$source';
  }

  @override
  String get placeInYourTrips => '含まれる旅';

  @override
  String get placeNoDatesYet => '日程は未定';

  @override
  String get placeNoFramesYet => '比較画像はまだありません';

  @override
  String get placeAddFrameButton => '比較画像を追加';

  @override
  String placeFrameSemantic(int index) {
    return '比較画像 $index';
  }

  @override
  String get placePreviousFrame => '前の比較画像';

  @override
  String get placeNextFrame => '次の比較画像';

  @override
  String placeFrameDotLabel(int index) {
    return '比較画像 $index';
  }

  @override
  String get placeTakePhotoNoFrame => '画像なし';

  @override
  String get placeTakePhotoWithFrame => 'この画像で';

  @override
  String get placeFloatFrame => '小窓表示';

  @override
  String get placeDirections => '経路';

  @override
  String get scopeSharedWithTrip => '旅のメンバーと共有';

  @override
  String get scopeOnlyYou => '自分のみ';

  @override
  String get visitsNotVisited => 'まだ訪問していません';

  @override
  String visitsCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count 回訪問',
    );
    return '$_temp0';
  }

  @override
  String visitsLastDate(String date) {
    return '前回 $date';
  }

  @override
  String get visitsImHere => '今ここにいます';

  @override
  String get placeFieldAddress => '住所';

  @override
  String get placeFieldGettingThereHint => '最寄り駅、立ち位置、おすすめの時間帯など';

  @override
  String get placeFieldLinksHint => '1 行につき 1 リンク';

  @override
  String get placeEditTooltip => '編集';

  @override
  String get placeDiscardChangesTitle => '変更を破棄しますか？';

  @override
  String get placeKeepEditing => '編集を続ける';

  @override
  String get placeDiscardButton => '破棄';

  @override
  String get placeMyPhotos => '自分の写真';

  @override
  String get placeAddPhotosTooltip => '写真を追加';

  @override
  String get placeMyPhotosEmpty => 'ここで撮った写真やギャラリーから追加した写真がここに表示されます。';

  @override
  String get placePhotosNoTrip => '旅なし';

  @override
  String get placePhotosDeletedTrip => '削除された旅';

  @override
  String get placeSaveToDevice => '端末に保存';

  @override
  String get placeSavedToGallery => 'ギャラリーに保存しました。';

  @override
  String get placeDeletedPhoto => '写真を削除しました。';

  @override
  String get placeLocationTitle => '位置';

  @override
  String get placeMovePin => 'ピンを移動';

  @override
  String get placeThisPlace => 'この場所';

  @override
  String placeMapAttribution(String coords) {
    return '$coords · 地図 © OpenStreetMap contributors';
  }

  @override
  String get addFrameSheetTitle => '比較画像を追加';

  @override
  String get addFrameChoosePhotos => '写真から選ぶ';

  @override
  String get addFrameChoosePhotosSubtitle => 'この端末のみに保存され、共有中の旅へは自動同期されません。';

  @override
  String get addFrameAddLink => '画像リンクを追加';

  @override
  String get addFrameAddLinkSubtitle =>
      'https:// の画像 URL を貼り付けると、共有中の旅のメンバー全員に同期されます。';

  @override
  String get frameUrlLabel => '画像 URL';

  @override
  String get frameUrlEpisodeLabel => '話数（任意）';

  @override
  String get frameUrlEpisodeHint => '例：5';

  @override
  String get frameUrlSyncNote =>
      '画像リンクは旅のメンバーに自動同期されます。画像ファイル自体はサーバーにアップロードされません。';

  @override
  String get frameUrlAddButton => '追加';

  @override
  String get frameUrlEmpty => '画像リンクを入力してください。';

  @override
  String frameUrlTooLong(int max) {
    return '画像リンクは $max 文字以内で入力してください。';
  }

  @override
  String get frameUrlHasSpaces => '画像リンクに空白を含めることはできません。';

  @override
  String get frameUrlInvalid => '有効な http:// または https:// の画像リンクを入力してください。';

  @override
  String get addStopFrameSheetTitle => 'スポットに比較画像を追加';

  @override
  String get addStopFrameDriveTitle => 'Google ドライブ経由で写真をアップロード';

  @override
  String get addStopFrameDriveSubtitle =>
      'あなたの Google ドライブ（drive.file）にアップロードし、「リンクを知っている全員」向けの URL で旅のメンバーに表示します。';

  @override
  String get addStopFrameLinkSubtitle =>
      'https:// の画像 URL を貼り付けると、この旅のメンバー全員に同期されます。';

  @override
  String get addStopFrameLocalTitle => '写真から選ぶ（この端末のみ）';

  @override
  String get addStopFrameLocalSubtitle => 'この端末にのみ保存され、アップロードや自動同期はされません。';

  @override
  String localFramesSyncNote(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other:
          '比較画像 $count 枚はこの端末にのみ保存されており、メンバーへ自動同期されません。Google ドライブ同期、「メンバー」タブのローカル比較画像共有、または画像リンクをご利用ください。',
    );
    return '$_temp0';
  }

  @override
  String get localFramesSyncViaDrive => 'Google ドライブで同期';

  @override
  String get cutoutTitle => 'キャラクター切り抜き';

  @override
  String get cutoutWebUnavailable =>
      '端末上での AI キャラクター切り抜きは Android・iOS・デスクトップアプリで利用できます。';

  @override
  String get cutoutUseAction => '切り抜きを使う';

  @override
  String get cutoutReadyHint => '必要に応じて対象を枠で囲んでから「切り抜く」を押してください。';

  @override
  String get cutoutModelReadyHint =>
      'モデルの準備ができました。必要に応じて対象を枠で囲んでから「切り抜く」を押してください。';

  @override
  String cutoutDownloadFailed(String error) {
    return 'ダウンロードに失敗しました：$error\n接続を確認するか、ML Kit エンジン（ダウンロード不要）に切り替えてください。';
  }

  @override
  String get cutoutRunningIsnet => 'isnet-anime を実行中…';

  @override
  String get cutoutDoneHint => '完了 — 補正を調整するか、追加／消去ブラシで細部を修正できます。';

  @override
  String cutoutFailed(String error) {
    return '失敗しました：$error';
  }

  @override
  String get cutoutDownloadingModel => 'AI モデルをダウンロード中…';

  @override
  String cutoutDownloadingModelProgress(int percent) {
    return 'AI モデルをダウンロード中… $percent%';
  }

  @override
  String get cutoutDownloadModelButton => 'AI モデルをダウンロード（約 176 MB）';

  @override
  String get cutoutDownloadModelNote =>
      'isnet エンジン用の初回ダウンロードです。ML Kit エンジンならダウンロード不要で使えます。';

  @override
  String get cutoutAction => '切り抜く';

  @override
  String get cutoutToolBox => '枠選択';

  @override
  String get cutoutToolAdd => '追加';

  @override
  String get cutoutToolErase => '消去';

  @override
  String get cutoutClearBox => '枠をクリア';

  @override
  String get cutoutClearBrush => 'ブラシをクリア';

  @override
  String get cutoutEdgeRefine => 'エッジ補正';

  @override
  String get cutoutGuidedFilter => 'ガイデッドフィルタ（輪郭吸着）';

  @override
  String get cutoutKeepMore => '多めに残す';

  @override
  String get cutoutFillHoles => '穴埋め';

  @override
  String get cutoutFeather => 'ぼかし';

  @override
  String get cutoutMlkitSegmentingSelection => '選択範囲を解析中…';

  @override
  String get cutoutMlkitSegmentingWhole => '画像全体を解析中…';

  @override
  String get cutoutMlkitNoSubjects => '被写体が検出されませんでした — 枠を小さくして試してください。';

  @override
  String cutoutMlkitSubjectsFound(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '被写体を $count 件検出 — 下から選択してください。',
    );
    return '$_temp0';
  }

  @override
  String get cutoutMlkitModelDownloading =>
      'Google ML Kit がバックグラウンドで切り抜きモデルをダウンロード中です — 数秒後にもう一度お試しください。';

  @override
  String cutoutMlkitFailed(String error) {
    return '切り抜きに失敗しました：$error';
  }

  @override
  String get cutoutErode => '収縮';

  @override
  String get driveQualityIntro =>
      'Google ドライブ経由で旅のメンバーに共有する比較画像に適用されます。メンバーにはこの画質で表示されます。';

  @override
  String get driveQualityOriginalLabel => 'オリジナル';

  @override
  String get driveQualityOriginalDetail =>
      '最高画質。1920 px 以下の画像はそのまま、それ以上は 1920 px に縮小してアップロードします。';

  @override
  String get driveQualitySmallerLabel => '小さめ';

  @override
  String get driveQualitySmallerDetail =>
      '1280 px の高画質 JPEG。フル HD 画像でデータ量を約 30% 削減します。';

  @override
  String get driveQualitySmallestLabel => '最小';

  @override
  String get driveQualitySmallestDetail =>
      '1280 px の JPEG。フル HD 画像でデータ量を約半分に削減します（単色部分に圧縮ノイズが出ることがあります）。';

  @override
  String get driveRemoveTripTitle => 'Google ドライブから自分の比較画像を削除しますか？';

  @override
  String driveRemoveTripBody(String tripTitle) {
    return '「$tripTitle」で共有した比較画像は Google ドライブから完全に削除され、リンクも無効になります。\n\n他のメンバーがオフライン保存していない場合、それらの画像を表示できなくなります。端末内のコピーは残るため、「Google ドライブで同期」からいつでも再共有できます。';
  }

  @override
  String get driveRemoveButton => '削除';

  @override
  String get driveRemoveAllTitle => '共有した比較画像をすべて削除しますか？';

  @override
  String get driveRemoveAllBody =>
      'このアプリが Google ドライブに保存したすべての項目（各旅の共有比較画像とフォルダ）が完全に削除され、リンクも無効になります。\n\n共有中の旅のメンバーがオフライン保存していない場合、それらの画像を表示できなくなります。端末内のコピーは残るため、「Google ドライブで同期」からいつでも再共有できます。';

  @override
  String get driveRemoveAllButton => 'すべて削除';

  @override
  String get driveRemovingProgress => 'Google ドライブから比較画像を削除しています…';

  @override
  String get driveRemoveSignInCancelled =>
      'Google ログインがキャンセルされたため、何も削除されませんでした。';

  @override
  String driveRemoveFailed(String error) {
    return '今は削除を完了できませんでした（$error）。次回 Google ドライブに接続できた際に自動で完了します。';
  }

  @override
  String get driveCleanupNothingLeft => 'Google ドライブに削除対象は残っていませんでした。';

  @override
  String driveCleanupRemovedItems(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Google ドライブから $count 件を削除しました。',
    );
    return '$_temp0';
  }

  @override
  String driveCleanupFramesReset(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '比較画像 $count 枚はこの端末のみに保存された状態になりました。',
    );
    return '$_temp0';
  }

  @override
  String driveCleanupKeptInUse(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '他の共有中の旅で使用されているため、画像 $count 枚はそのまま残しました。',
    );
    return '$_temp0';
  }

  @override
  String get transferUploadingToDrive => 'Google ドライブへ比較画像をアップロード中';

  @override
  String get transferDownloadingFrames => '比較画像をダウンロード中';

  @override
  String get transferImportingFrames => '比較画像をインポート中';

  @override
  String transferJobWaiting(String headline) {
    return '$headline · 待機中';
  }

  @override
  String get transferCancelling => 'キャンセル中…';

  @override
  String get transferGettingReady => '準備しています…';

  @override
  String transferCountOf(int done, int total) {
    return '$done / $total';
  }

  @override
  String transferMoreQueued(int count) {
    return 'ほか $count 件';
  }

  @override
  String get transferResume => '再開';

  @override
  String get transferOpen => '開く';

  @override
  String get transferDismiss => '閉じる';

  @override
  String get photoEditSavingBackground => 'バックグラウンドで保存中…';

  @override
  String get photoEditCompose => '合成';

  @override
  String get photoEditUndo => '元に戻す';

  @override
  String get photoEditRedo => 'やり直す';

  @override
  String get photoEditSave => '保存';

  @override
  String get collageCutoutWebUnsupported =>
      'Web 版では AI キャラクター切り抜きに対応していません。「重ね合わせ」をお試しください。';

  @override
  String get collageBackToAdjust => '調整に戻る';

  @override
  String get collageDeleteLayer => 'レイヤーを削除';

  @override
  String get collageCompareLayout => '比較レイアウト';

  @override
  String get collageSideBySide => '左右に並べる';

  @override
  String get collageStacked => '上下に並べる';

  @override
  String get collageCompare => '比較';

  @override
  String get collageCutout => '切り抜き';

  @override
  String get collageOverlay => '重ね合わせ';

  @override
  String photoEditMatchFailed(String error) {
    return '色合わせに失敗しました：$error';
  }

  @override
  String get photoEditMatchColorTitle => '色合わせ';

  @override
  String get photoEditMatchColorButton => '色合わせ';

  @override
  String get photoEditBrightness => '明るさ';

  @override
  String get photoEditSharpness => 'シャープ';

  @override
  String get photoEditNoChanges => '保存する変更はありません。';

  @override
  String get photoEditThisPlaceFrames => 'この場所の比較画像';

  @override
  String get photoEditAPlaceFrames => '場所の比較画像';

  @override
  String get photoEditPlaceFramesSubtitle => '写真もその場所に保存されます。';

  @override
  String get photoEditPickGalleryRef => 'ギャラリーから比較画像を選ぶ';

  @override
  String photoEditPickImageFailed(String error) {
    return '画像を選択できませんでした：$error';
  }

  @override
  String get photoEditFrameUnavailable => '比較画像を利用できません。';

  @override
  String get photoEditReference => '比較画像';

  @override
  String get photoEditNoReferenceHint => '比較画像がありません';

  @override
  String get photoEditRotate => '回転';

  @override
  String get photoEditCrop => 'トリミング';

  @override
  String get photoEditStraighten => '傾き補正';

  @override
  String get photoEditRotateLeft => '左に 90°';

  @override
  String get photoEditRotateRight => '右に 90°';

  @override
  String get photoEditFlipHorizontal => '左右反転';

  @override
  String get photoEditFlipVertical => '上下反転';

  @override
  String get photoEditStrength => '強さ';

  @override
  String get photoEditBack => '戻る';

  @override
  String get photoEditNoPlace => '場所なし';

  @override
  String get photoEditPlaceFallback => '場所';

  @override
  String get photoEditCancelRotate => '回転をキャンセル';

  @override
  String get photoEditReset => 'リセット';

  @override
  String get photoEditCancelEdit => '編集をキャンセル';

  @override
  String get photoEditConfirm => '確定';

  @override
  String get photoEditCancelCrop => 'トリミングをキャンセル';

  @override
  String get photoEditCropFree => '自由';

  @override
  String get photoEditCropMatchRef => '比較画像に合わせる';

  @override
  String get photoEditCropOriginal => '元の比率';

  @override
  String get photoEditRotateRefTooltip => '比較画像を 90° 回転';

  @override
  String get photoEditResetOverlayTooltip => '重ね合わせをリセット';

  @override
  String get photoEditHideOverlayTooltip => '比較画像の重ね合わせを隠す';

  @override
  String get photoEditShowOverlayTooltip => '比較画像の重ね合わせを表示';

  @override
  String get routesTabOfficial => '公式';

  @override
  String get routesTabCommunity => 'コミュニティ';

  @override
  String get templatePublishMenu => 'テンプレートとして公開';

  @override
  String get templatePublishTitle => 'ルートテンプレートを公開';

  @override
  String get templateRepublishTitle => '公開中のテンプレートを管理';

  @override
  String get templateSignInRequired =>
      'ルートテンプレートの公開・更新・非公開には Google ログインが必要です。';

  @override
  String get templateSignInButton => 'Google でログイン';

  @override
  String get templateTitleLabel => 'ルート名';

  @override
  String get templateAreaLabel => 'エリア（任意）';

  @override
  String get templateAreaHint => '例：京都府宇治市';

  @override
  String get templateDescriptionLabel => '説明（任意）';

  @override
  String get templateDescriptionHint => '回り方や移動手段、おすすめの時間帯など';

  @override
  String get templateTitleRequired => 'ルート名を入力してください。';

  @override
  String templateAuthorBy(String author) {
    return '作成：$author';
  }

  @override
  String get templateAnonymousAuthor => '巡礼者';

  @override
  String get templatePrivacyNote =>
      '公開されるのはスポット・Anitabi 比較画像・撮影位置のみです。日程・メンバー・個人の写真・メールアドレスは含まれません。';

  @override
  String get templateCreditNote => 'Anitabi（CC BY-NC-SA 4.0）のクレジット表記が自動で付きます。';

  @override
  String templateSkippedSummary(int unpictured, int skipped) {
    return '撮影位置のみ $unpictured 件 · 除外 $skipped 件';
  }

  @override
  String get templatePublishButton => '公開する';

  @override
  String get templatePublishing => '公開中…';

  @override
  String get templateRepublishButton => '更新を公開';

  @override
  String get templateUpdating => '更新中…';

  @override
  String get templatePublishedHeading => 'テンプレートを公開しました';

  @override
  String get templatePublishedMessage =>
      'このコードやリンクを知っている人なら誰でも閲覧し、自分の旅行にコピーできます。';

  @override
  String get templateUpdatedSnackbar => 'テンプレートを更新しました。';

  @override
  String get templateShareCodeLabel => '共有コード';

  @override
  String get templateCopyCode => 'コードをコピー';

  @override
  String get templateCodeCopied => 'コードをコピーしました。';

  @override
  String get templateOpenPage => 'テンプレートを開く';

  @override
  String get templateUnpublish => '公開を停止';

  @override
  String get templateUnpublishConfirmTitle => 'このテンプレートの公開を停止しますか？';

  @override
  String get templateUnpublishConfirmBody =>
      '共有コードとリンクは無効になります。すでにコピーされた旅行には影響しません。';

  @override
  String get templateUnpublishedSnackbar => '公開を停止しました。';

  @override
  String get templateEmptyTrip => '公開する前にスポットを1件以上追加してください。';

  @override
  String templatePublishFailed(String error) {
    return '公開できませんでした：$error';
  }

  @override
  String templateUnpublishFailed(String error) {
    return '公開を停止できませんでした：$error';
  }

  @override
  String get templateSearchHint => '作品・エリア・タイトル・コードで検索';

  @override
  String get templateSortNewest => '新着';

  @override
  String get templateSortMostCopied => 'コピー数順';

  @override
  String get templateFilterMine => '自分の公開';

  @override
  String get templateOpenByCode => 'コードで開く';

  @override
  String get templateOpenByCodeTitle => 'コードでテンプレートを開く';

  @override
  String get templateOpenByCodeHint => '6桁コードまたは /t/ リンク';

  @override
  String get templateInvalidCode => '有効な6桁のコードを入力してください。';

  @override
  String get templateCommunityEmpty =>
      'コミュニティのテンプレートはまだありません。旅行のメニューから公開してみましょう。';

  @override
  String get templateNoMatches => '条件に一致するテンプレートが見つかりません。';

  @override
  String get templateLoadFailed => 'コミュニティのテンプレートを読み込めませんでした。接続を確認して再試行してください。';

  @override
  String templateCopyCount(int count) {
    return '$count 回コピー';
  }

  @override
  String get templateHiddenBadge => '非表示';

  @override
  String get templateHiddenNotice =>
      'このテンプレートはモデレーターにより非表示に設定されています。作成者は閲覧・更新・公開停止を行えます。';

  @override
  String get templateReport => '通報する';

  @override
  String get templateReportTitle => 'テンプレートを通報';

  @override
  String get templateReportReasonSpam => 'スパム・重複投稿';

  @override
  String get templateReportReasonInaccurate => 'スポットや情報が不正確';

  @override
  String get templateReportReasonCopyright => '著作権・クレジットの問題';

  @override
  String get templateReportReasonInappropriate => '不適切な内容';

  @override
  String get templateReportReasonOther => 'その他';

  @override
  String get templateReportNoteLabel => '詳細（任意）';

  @override
  String get templateReportSubmit => '通報を送信';

  @override
  String get templateReportSent => '通報を送信しました。ご協力ありがとうございます。';

  @override
  String templateReportFailed(String error) {
    return '通報を送信できませんでした：$error';
  }

  @override
  String get templateReportSignIn => 'テンプレートを通報するには Google ログインが必要です。';

  @override
  String get templateCoverLabel => 'カバー画像';

  @override
  String get templatePreviewHeading => 'ルートプレビュー';

  @override
  String templatePreviewMore(int count) {
    return 'ほか $count か所';
  }

  @override
  String get routeWebBannerTitle => 'Trip Planner アプリで巡礼に出かけよう';

  @override
  String get routeWebBannerBody => 'ルートをオフラインでコピーし、カメラの重ね合わせで名場面を再現できます。';

  @override
  String get routeWebOpenInApp => 'アプリで開く';

  @override
  String get routeWebGetApp => 'アプリを入手';
}
