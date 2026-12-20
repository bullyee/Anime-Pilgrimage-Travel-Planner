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
  String get placeGone => 'この場所はもうライブラリにありません。';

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
}
