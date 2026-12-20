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
  String get placeTakePhoto => '撮影';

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
}
