// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Chinese (`zh`).
class AppLocalizationsZh extends AppLocalizations {
  AppLocalizationsZh([String locale = 'zh']) : super(locale);

  @override
  String get appTitle => '聖地巡禮行程規劃';

  @override
  String get navHome => '首頁';

  @override
  String get navTrips => '行程';

  @override
  String get navLibrary => '景點庫';

  @override
  String get navPhotos => '相片';

  @override
  String get navShoot => '拍攝';

  @override
  String get commonCancel => '取消';

  @override
  String get commonDone => '完成';

  @override
  String get commonClear => '清除';

  @override
  String get commonDelete => '刪除';

  @override
  String get settingsTitle => '設定';

  @override
  String get settingsSectionApp => '應用程式';

  @override
  String get settingsSectionAccount => '帳號';

  @override
  String get settingsSectionData => '你的資料';

  @override
  String get settingsSectionAbout => '關於';

  @override
  String get settingsLanguage => '語言';

  @override
  String get settingsLanguageSystem => '跟隨系統';

  @override
  String get settingsLanguageSystemSubtitle => '跟隨裝置語言設定；未支援的語言預設顯示英文。';

  @override
  String get settingsLanguageDialogTitle => '選擇語言';

  @override
  String settingsSignInFailed(String error) {
    return '無法登入：$error';
  }

  @override
  String get settingsSignedOut => '已登出。';

  @override
  String settingsSignOutFailed(String error) {
    return '無法登出：$error';
  }

  @override
  String get settingsNotSignedInTitle => '尚未登入';

  @override
  String get settingsNotSignedInSubtitle => '只有共享行程需要登入；其餘功能無需帳號即可使用。';

  @override
  String get settingsSignInButton => '登入';

  @override
  String get settingsSignedInFallbackTitle => '已登入';

  @override
  String get settingsGoogleAccountSubtitle => 'Google 帳號，用於共享行程';

  @override
  String get settingsSignOutTitle => '登出';

  @override
  String get settingsSignOutSubtitle => '只有在登入狀態下才會同步共享行程。你的景點庫與私人行程不需要登入。';

  @override
  String get settingsFrameUploadQualityTitle => '分鏡上傳畫質';

  @override
  String get settingsDriveRemoveTitle => '從我的 Google 雲端硬碟移除共享分鏡';

  @override
  String get settingsDriveRemoveSubtitle =>
      '刪除本應用程式上傳到你雲端硬碟的所有分鏡，連結將會失效；行程成員尚未下載的分鏡也會失去來源。';

  @override
  String settingsDriveRemovalsWaiting(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '有 $count 項移除作業正在等待處理，會在下次連線至 Google 雲端硬碟時完成。',
      one: '有 1 項移除作業正在等待處理，會在下次連線至 Google 雲端硬碟時完成。',
    );
    return '$_temp0';
  }

  @override
  String get settingsBackupTitle => '備份至檔案';

  @override
  String get settingsBackupSubtitle =>
      '將你的景點庫（含相片與分鏡）與私人行程打包為單一檔案，方便保存或移轉至新手機。';

  @override
  String get settingsRestoreTitle => '從檔案還原';

  @override
  String get settingsRestoreSubtitle => '補入備份中尚未存在於這台裝置的內容，現有資料不會被覆蓋。';

  @override
  String get settingsYourDataTitle => '景點、行程、相片與分鏡';

  @override
  String get settingsMapTilesTitle => '地圖圖磚快取';

  @override
  String settingsMapTilesSubtitle(String size) {
    return '過去 14 天內瀏覽過的地圖會保留於裝置供離線檢視。\n$size';
  }

  @override
  String get settingsCutoutModelTitle => '去背模型';

  @override
  String settingsCutoutModelSubtitle(String size) {
    return '用於人物去背合成功能，首次使用時下載。\n$size';
  }

  @override
  String get settingsStorageError => '無法計算大小';

  @override
  String get settingsStorageMeasuring => '計算中…';

  @override
  String get settingsSizeUnder1Mb => '小於 1 MB';

  @override
  String get settingsSizeLessThan1Mb => '不到 1 MB';

  @override
  String get settingsClearMapTilesDialogTitle => '要清除地圖圖磚嗎？';

  @override
  String settingsClearMapTilesDialogBody(String size) {
    return '可釋放 $size 空間。之後瀏覽地圖時會重新下載圖磚，在此之前需要網路連線。';
  }

  @override
  String get settingsDeleteModelDialogTitle => '要刪除去背模型嗎？';

  @override
  String settingsDeleteModelDialogBody(String size) {
    return '可釋放 $size 空間。下次使用「人物去背」功能時會再次下載（約 176 MB）。';
  }

  @override
  String settingsVersion(String version) {
    return '版本 $version';
  }

  @override
  String get settingsAboutAnitabiTitle => '巡禮景點與分鏡來源：Anitabi';

  @override
  String get settingsAboutAnitabiSubtitle =>
      'anitabi.cn，依 CC BY-NC-SA 4.0 授權共享：免費使用，禁止商業販售。';

  @override
  String get settingsAboutOsmTitle => '地圖來源：OpenStreetMap';

  @override
  String get settingsAboutOsmSubtitle => '© OpenStreetMap 貢獻者';

  @override
  String get settingsAboutBangumiTitle => '動畫搜尋來源：Bangumi 番組計畫';

  @override
  String get settingsAboutBangumiSubtitle => 'bgm.tv';

  @override
  String get settingsPrivacyPolicy => '隱私權政策';

  @override
  String get settingsSourceCode => '原始碼與版本發布';

  @override
  String get settingsOpenSourceLicences => '開放原始碼授權條款';

  @override
  String get placeTitleFallback => '地點';

  @override
  String get placeGone => '這個地點已不在你的景點庫中。';

  @override
  String placeSpotCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count 個機位',
    );
    return '$_temp0';
  }

  @override
  String placeShotCount(int count) {
    return '拍過 $count';
  }

  @override
  String placeFilterAll(int count) {
    return '全部 $count';
  }

  @override
  String placeFilterNotShot(int count) {
    return '還沒拍 $count';
  }

  @override
  String get placeNearestFirst => '由近到遠';

  @override
  String get placeAllShot => '這裡都拍過了。';

  @override
  String get placeNoSpots => '沒有符合的機位。';

  @override
  String get placeSpotShot => '拍過';

  @override
  String get placeSpotNotShot => '還沒拍';

  @override
  String placeFrameCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count 張參考圖',
    );
    return '$_temp0';
  }

  @override
  String get placeFrameNotShotLabel => '參考圖，還沒拍';

  @override
  String get placeFrameShotLabel => '你拍的這張參考圖';

  @override
  String get placeDetails => '詳細資料';

  @override
  String get placeFoldBannerText => '一組站點現在就是一個地點，組內的站點成為其中的機位。';

  @override
  String get placeFoldBannerAction => '轉為地點';

  @override
  String get placeFoldConfirmTitle => '要將群組轉為地點嗎？';

  @override
  String get placeFoldConfirmBody =>
      '每個群組會合併成一個以群組命名的站點，組內站點的參考圖、日程與標籤都會移到這個站點，每張參考圖也會記住原本的拍攝位置。行程中的所有成員都會看到這項變更。';

  @override
  String placeFoldDone(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '已建立 $count 個地點。',
    );
    return '$_temp0';
  }

  @override
  String get placeFoldNeedsSignIn => '請先登入才能修改共享行程。';

  @override
  String get placeFoldNeedsSync => '還有變更尚未同步，請等同步完成後再試一次。';

  @override
  String placeFoldFailed(String error) {
    return '無法將群組轉為地點：$error';
  }

  @override
  String placeFilterNearby(int count) {
    return '附近 $count';
  }

  @override
  String get placeNoneNearby => '60 公尺內沒有機位。';

  @override
  String get placeEstimated => '位置待確認';

  @override
  String get placeSpotsHeading => '機位';

  @override
  String get placeSpotsHint => '每個機位是一個拍攝位置，下面是在那裡拍的參考圖';

  @override
  String get placeNotesHeading => '筆記';

  @override
  String get placeNotesHint => '交通、開放時間、拍攝時段……';

  @override
  String get placeOpenInMaps => '在 Google 地圖打開';

  @override
  String placeDistanceAway(String distance) {
    return '離你 $distance';
  }

  @override
  String placeCompass(String dir) {
    String _temp0 = intl.Intl.selectLogic(dir, {
      'n': '北',
      'ne': '東北',
      'e': '東',
      'se': '東南',
      's': '南',
      'sw': '西南',
      'w': '西',
      'nw': '西北',
      'other': '',
    });
    return '$_temp0';
  }

  @override
  String placeSpotWay(String direction, String distance) {
    return '往$direction $distance';
  }

  @override
  String placeStartShooting(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '開始拍 · 還有 $count 張沒拍',
    );
    return '$_temp0';
  }

  @override
  String get placeSeePhotos => '這裡都拍過了，看成果';

  @override
  String placeNext(String spot, String distance) {
    return '下一張：$spot · $distance';
  }

  @override
  String placeNextHere(String spot) {
    return '下一張：$spot';
  }

  @override
  String get placeShoot => '拍';

  @override
  String get placeSpotNoteLabel => '備註（機位沒有名字，用備註分辨）';

  @override
  String get placeSpotNoteHint => '例如：第 3 根柱子北側、往上游拍';

  @override
  String get placeSaveNote => '儲存備註';

  @override
  String get placeSetPosition => '在地圖上調整位置';

  @override
  String get placeSetPositionEstimated => '現在的位置是估的';

  @override
  String get placeShootSpot => '拍這個機位';

  @override
  String placePlacing(String spot) {
    return '拖動地圖，把十字對準「$spot」的拍攝位置';
  }

  @override
  String get placeSetHere => '設在這裡';

  @override
  String get placePositionSaved => '位置改好了';

  @override
  String placeSpotOptions(String spot) {
    return '「$spot」的選項';
  }

  @override
  String get placeMenu => '地點選項';

  @override
  String get placeDayUnsorted => '未分類';

  @override
  String placeDayN(int n) {
    return '第 $n 天';
  }

  @override
  String get placeNoDate => '沒有日期';

  @override
  String placeDayChip(String day) {
    return '分類：$day，點一下換分類';
  }

  @override
  String placeMoveTitle(String place) {
    return '「$place」放在哪個分類';
  }

  @override
  String placeMovedTo(String day) {
    return '移到「$day」';
  }

  @override
  String placeCountInDay(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count 個地點',
    );
    return '$_temp0';
  }

  @override
  String get placeMerge => '把另一個地點合併進來';

  @override
  String placeMergePick(String place) {
    return '合併到「$place」';
  }

  @override
  String placeMergeConfirm(String other, String place) {
    return '把「$other」合併到「$place」？';
  }

  @override
  String placeMergeBody(String other) {
    return '它的參考圖、標籤和日程會移到這裡，每張參考圖保留拍攝位置；「$other」會從行程移除，所有成員都會看到。';
  }

  @override
  String get placeMergeAction => '合併';

  @override
  String placeMerged(String other) {
    return '已把「$other」合併進來。';
  }

  @override
  String get placeTakePhoto => '拍照';

  @override
  String get placeCompare => '看對照';

  @override
  String get placeFrameTitle => '參考圖';

  @override
  String get placeNoFrames => '還沒有參考圖';

  @override
  String get placeSpotNoFrames => '這個機位還沒有參考圖。';

  @override
  String get placeCancel => '取消';

  @override
  String get tripTabPlaces => '地點';

  @override
  String get tripTabMembers => '成員';

  @override
  String get tripSchedule => '時間表';

  @override
  String get scheduleShowOneDay => '一次看一天';

  @override
  String get scheduleShowAllDays => '看所有天';

  @override
  String get scheduleEditPlan => '編輯行程';

  @override
  String get scheduleEditingBanner => '正在編輯行程。長按一站可以移動，改動會自動儲存。';

  @override
  String get placesSearchHint => '找地點、機位備註、參考圖或標籤';

  @override
  String get placesClearSearch => '清除搜尋';

  @override
  String get placesSortNearest => '離我最近';

  @override
  String get placesSortByDay => '我的分類';

  @override
  String get placesNearestHeading => '離你最近';

  @override
  String get placesToday => '今天';

  @override
  String placesTodayTitle(String date, String day) {
    return '今天 $date · $day';
  }

  @override
  String placesTodayNearest(int count, String place, String distance) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count 個地點，離你最近的是「$place」$distance',
    );
    return '$_temp0';
  }

  @override
  String placesTodayStart(int count, String place) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count 個地點，從「$place」開始',
    );
    return '$_temp0';
  }

  @override
  String placesNoMatch(String query) {
    return '找不到「$query」。';
  }

  @override
  String get placesEmptyDay => '還沒有地點。打開地點，按分類就能移過來。';

  @override
  String get placesEmpty => '這趟行程還沒有地點。';

  @override
  String get placesNewDay => '＋ 新分類';

  @override
  String get placesAddPlaces => '新增地點';

  @override
  String placesDayOptions(String day) {
    return '「$day」的選項';
  }

  @override
  String get placesRename => '重新命名';

  @override
  String get placesSetDate => '加上日期';

  @override
  String placesChangeDate(String date) {
    return '改日期（$date）';
  }

  @override
  String get placesClearDate => '拿掉日期';

  @override
  String get placesClearDateHint => '只留名字';

  @override
  String get placesReorder => '調整順序';

  @override
  String get placesDeleteDay => '刪除分類';

  @override
  String get placesDeleteDayHint => '裡面的地點會移到「未分類」';

  @override
  String placesDeleteDayTitle(String day) {
    return '刪除「$day」？';
  }

  @override
  String get placesDeleteDayBody => '分類裡的地點不會刪掉，會移到「未分類」。';

  @override
  String get placesDayName => '名稱';

  @override
  String get placesDayNameHint => '例如：西宮、下次再去、6/22 奈良';

  @override
  String get placesNewDayTitle => '新分類';

  @override
  String get placesRenameTitle => '編輯分類';

  @override
  String get placesWithDate => '加上日期（可以不填）';

  @override
  String get placesCreate => '建立分類';

  @override
  String get placesSave => '儲存';

  @override
  String get placesMoveUp => '上移';

  @override
  String get placesMoveDown => '下移';

  @override
  String get placesMatchName => '地點名稱';

  @override
  String placesMatchSpots(String notes) {
    return '機位：$notes';
  }

  @override
  String placesMatchFrames(int count, String names) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count 張參考圖：$names',
    );
    return '$_temp0';
  }

  @override
  String get placesDone => '完成';

  @override
  String get placesAddFromLibrary => '從景點庫';

  @override
  String get placesAddFromLibraryHint => '你存過的地點';

  @override
  String get placesAddNewSpot => '新地點';

  @override
  String get placesAddNewSpotHint => '在地圖上選';

  @override
  String get placesShowAs => '顯示方式';

  @override
  String get placesViewList => '清單';

  @override
  String get placesViewMap => '地圖';

  @override
  String placesSectionCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count 個地點',
    );
    return '$_temp0';
  }

  @override
  String placesMatchLabels(String names) {
    return '標籤：$names';
  }

  @override
  String get placesNoTagMatch => '沒有地點有這些標籤。';

  @override
  String get placesClearTags => '清除';

  @override
  String get placesFilterByTag => '用標籤篩選';

  @override
  String get mapAllDays => '全部';

  @override
  String get mapDays => '分類';

  @override
  String get mapYourLocation => '你的位置';

  @override
  String get mapOpenPlace => '打開地點';

  @override
  String get mapShootHere => '拍這裡';

  @override
  String get mapClose => '關閉';

  @override
  String mapPlaceCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count 個地點',
    );
    return '$_temp0';
  }

  @override
  String get mapCrowded => '這一帶太擠，點一個看看';

  @override
  String get mapNoPlaces => '這裡還沒有地點';

  @override
  String get placePickFromGallery => '從相簿選';

  @override
  String get placePickEmpty => '這張照片打不開，用不了';

  @override
  String get placePickedSaved => '存好了，這張參考圖算拍過了';

  @override
  String placePickFailed(String error) {
    return '加不進這張照片：$error';
  }

  @override
  String get photosFilterAll => '全部';

  @override
  String get photosFilterToEdit => '待編輯';

  @override
  String photosFilterToEditCount(int count) {
    return '待編輯 · $count';
  }

  @override
  String get photosFilterPairs => '成果';

  @override
  String get photosEditFromGallery => '編輯相簿裡的照片';

  @override
  String get photosGroupBy => '分組';

  @override
  String get photosByDay => '按日期';

  @override
  String get photosByPlace => '按地點';

  @override
  String photosLoadFailed(String error) {
    return '載入不了照片：$error';
  }

  @override
  String get photosEmptyTitle => '還沒有照片';

  @override
  String get photosEmptyBody => '用「拍攝」或在地點裡拍的照片，會出現在這裡。';

  @override
  String get photosPairsEmpty => '打開一個地點，按「開始拍」，或在參考圖上選「從相簿選」。拍過的照片會和參考圖排在一起。';

  @override
  String get photosPlaceGone => '已經不在景點庫的地點';

  @override
  String get photosShareImage => '做分享圖';

  @override
  String photosShareMax(int max) {
    return '最多 $max 組';
  }

  @override
  String photosShareMake(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '用 $count 組做分享圖',
      zero: '選幾組照片',
    );
    return '$_temp0';
  }

  @override
  String get shareImageTitle => '分享圖';

  @override
  String shareImagePairs(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count 組對照',
    );
    return '$_temp0';
  }

  @override
  String shareImageSubtitle(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count 組 · 參考圖 ／ 我的照片',
    );
    return '$_temp0';
  }

  @override
  String get shareImageTitleField => '標題';

  @override
  String get shareImageGrid => '方格';

  @override
  String get shareImageStacked => '直排';

  @override
  String get shareImageSave => '存起來';

  @override
  String get shareImageShare => '分享';

  @override
  String get shareImageDefaultTitle => '聖地巡禮';

  @override
  String get shareImageNothing => '這些照片或參考圖都讀不到。';

  @override
  String shareImageFailed(String error) {
    return '做不出分享圖：$error';
  }

  @override
  String get routesTitle => '範例路線';

  @override
  String get routesIntro => '我們自己走過的巡禮路線。打開一條就能看到地點和參考圖，喜歡的話可以複製成自己的行程。';

  @override
  String get routesEmpty => '還沒有範例路線。';

  @override
  String get routesLoadFailed => '讀不到範例路線，請確認網路後再試一次。';

  @override
  String get routesRetry => '再試一次';

  @override
  String get routesEntrySubtitle => '把我們走過的路線複製成自己的行程';

  @override
  String routeCounts(int places, int frames) {
    return '$places 個地點 · $frames 張參考圖';
  }

  @override
  String routePlaceCount(int count) {
    return '$count 個地點';
  }

  @override
  String get routeCopy => '複製這條路線';

  @override
  String get routeCopying => '複製中…';

  @override
  String get routeCopied => '已經複製到你的行程，日期之後再填就好。';

  @override
  String routeCopyFailed(String error) {
    return '無法複製這條路線：$error';
  }

  @override
  String get routeCopyLink => '複製連結';

  @override
  String get routeLinkCopied => '已複製連結。';

  @override
  String get routeNotFound => '找不到這條路線。';

  @override
  String get routeSpotsNotCopied => '只有機位的 frame 不會複製到行程裡。';

  @override
  String get routeNoPicture => '只有機位';

  @override
  String routeEpisode(String episode) {
    return '第 $episode 集';
  }

  @override
  String routeCredit(String credit) {
    return '地點與參考圖：$credit';
  }

  @override
  String get homeSeeRoutes => '看看範例路線';

  @override
  String get libraryKindAnime => '作品';

  @override
  String get libraryKindTags => '標籤';

  @override
  String get libraryKindRegions => '地區';

  @override
  String get libraryMoreTooltip => '更多';

  @override
  String get libraryNone => '無';

  @override
  String libraryPlaceCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count 個地點',
    );
    return '$_temp0';
  }

  @override
  String labelRemoveSemantic(String name) {
    return '移除「$name」';
  }

  @override
  String get labelAddTitle => '新增標籤';

  @override
  String labelCreateNamed(String name) {
    return '建立「$name」';
  }

  @override
  String get labelsTitle => '標籤管理';

  @override
  String get labelsAllInUse => '所有標籤都在使用中。';

  @override
  String labelsDeletedUnused(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '已刪除 $count 個未使用的標籤。',
    );
    return '$_temp0';
  }

  @override
  String get labelsDeleteUnusedMenu => '刪除未使用的標籤';

  @override
  String get labelsNewButton => '新增標籤';

  @override
  String get labelsNewAnimeTitle => '新增作品標籤';

  @override
  String get labelsNewTagTitle => '新增一般標籤';

  @override
  String get labelsNewRegionTitle => '新增地區標籤';

  @override
  String labelsCreated(String name) {
    return '已建立「$name」。';
  }

  @override
  String labelsLoadFailed(String error) {
    return '無法載入標籤：$error';
  }

  @override
  String get labelsEmptyAnime => '還沒有作品標籤。可在地點頁面新增，或直接在這裡建立。';

  @override
  String get labelsEmptyTags => '還沒有標籤。可在地點頁面新增，或直接在這裡建立。';

  @override
  String get labelsEmptyRegions => '還沒有地區標籤。可在地點頁面新增，或直接在這裡建立。';

  @override
  String get labelsOptionsTooltip => '標籤選項';

  @override
  String get labelsMergeIntoMenu => '合併至…';

  @override
  String get labelsRenameTitle => '重新命名標籤';

  @override
  String labelsRenameMerged(String name) {
    return '「$name」已存在，因此已將兩者合併。';
  }

  @override
  String labelsRenamed(String name) {
    return '已重新命名為「$name」。';
  }

  @override
  String labelsMergeSheetTitle(String name) {
    return '將「$name」合併至…';
  }

  @override
  String labelsMerged(String source, String target) {
    return '已將「$source」合併至「$target」。';
  }

  @override
  String labelsDeleteTitle(String name) {
    return '刪除「$name」？';
  }

  @override
  String get labelsDeleteBodyUnused => '沒有地點使用這個標籤。';

  @override
  String labelsDeleteBodyUsed(String placesText) {
    return '會從 $placesText 上移除，但地點本身會保留。';
  }

  @override
  String labelsDeleted(String name) {
    return '已刪除「$name」。';
  }

  @override
  String get libraryBulkAddSubtitle => '已在行程中的地點會自動略過，其餘會放入行程待排清單。';

  @override
  String libraryBulkAdded(String placesText, String tripTitle) {
    return '已將 $placesText 加入「$tripTitle」。';
  }

  @override
  String libraryBulkAddedSkipped(
    String placesText,
    String tripTitle,
    int skipped,
  ) {
    return '已將 $placesText 加入「$tripTitle」（略過已在行程中的 $skipped 個）。';
  }

  @override
  String libraryMergeTitle(String placesText) {
    return '合併 $placesText';
  }

  @override
  String get libraryMergeBody =>
      '適用於同一個地點被重複儲存的情況。請選擇要保留的一筆：它的名稱與資訊會保留；其他筆的標籤、參考圖、照片與造訪紀錄會移轉過去，個人筆記也會合併進來。';

  @override
  String get libraryKeepButton => '保留';

  @override
  String libraryMergedPlaces(String placesText, String name) {
    return '已將 $placesText 合併至「$name」。';
  }

  @override
  String libraryBulkRemoveTitle(String placesText) {
    return '要從景點庫移除 $placesText 嗎？';
  }

  @override
  String libraryBulkRemoveDeletedPart(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '有 $count 個會連同筆記與照片一起刪除。',
    );
    return '$_temp0';
  }

  @override
  String libraryBulkRemoveHiddenPart(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '有 $count 個仍在行程中，因此會保留在行程裡，僅在此隱藏。',
    );
    return '$_temp0';
  }

  @override
  String get libraryRemoveButton => '移除';

  @override
  String libraryBulkRemovedDeleted(String placesText) {
    return '已刪除 $placesText。';
  }

  @override
  String libraryBulkRemovedHidden(int count, String placesText) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '已隱藏仍在行程中的 $placesText。',
    );
    return '$_temp0';
  }

  @override
  String get libraryStopSelectingTooltip => '結束選取';

  @override
  String librarySelectedCount(int count) {
    return '已選取 $count 個';
  }

  @override
  String get librarySelectAllTooltip => '全選';

  @override
  String get libraryEditLabelsTooltip => '編輯標籤';

  @override
  String get libraryMergePlacesTooltip => '合併地點';

  @override
  String get libraryRemoveFromLibrary => '從景點庫移除';

  @override
  String get libraryImportAnitabi => '從 Anitabi 匯入';

  @override
  String get libraryShowAsList => '切換為清單';

  @override
  String get libraryShowOnMap => '切換為地圖';

  @override
  String libraryLoadFailed(String error) {
    return '無法載入景點庫：$error';
  }

  @override
  String get librarySearchHint => '搜尋地點與標籤';

  @override
  String get libraryClearSearchTooltip => '清除搜尋';

  @override
  String get libraryNoPlacesMatch => '沒有符合的地點。';

  @override
  String get libraryNoSavedPlaces => '沒有已儲存的地點。僅存在於行程中的地點目前已隱藏。';

  @override
  String get libraryAddPlaceFab => '新增地點';

  @override
  String libraryBulkLabelsTitle(String placesText) {
    return '$placesText 的標籤';
  }

  @override
  String libraryBulkLabelAdded(String name, String placesText) {
    return '已將「$name」加到 $placesText。';
  }

  @override
  String get libraryAddLabelToAll => '替全部加上標籤';

  @override
  String get libraryOnThesePlaces => '目前已套用的標籤';

  @override
  String libraryOnCountOfTotal(int count, int total) {
    return '套用於 $count / $total 個地點';
  }

  @override
  String libraryBulkLabelRemoved(String name, String placesText) {
    return '已從 $placesText 移除「$name」。';
  }

  @override
  String get libraryRemoveFromAll => '全部移除';

  @override
  String libraryOnlyInTripsCount(int count) {
    return '僅在行程中 · $count';
  }

  @override
  String get libraryClearLabels => '清除標籤';

  @override
  String get libraryLabelFilterHint => '會顯示包含任一已選標籤的地點。';

  @override
  String get librarySearchShort => '搜尋';

  @override
  String get libraryShowPlaces => '顯示地點';

  @override
  String get libraryOnlyInTrips => '僅在行程中';

  @override
  String libraryInTripsBadge(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '在 $count 趟行程中',
    );
    return '$_temp0';
  }

  @override
  String get libraryOpenButton => '開啟';

  @override
  String get libraryEmptyTitle => '你的景點庫還是空的';

  @override
  String get libraryEmptyBody => '儲存想去的巡禮地點，並用作品、標籤與地區分類整理。';

  @override
  String get libraryEmptyAddPlace => '新增地點';

  @override
  String get libraryEmptyRestoreBackup => '從備份檔還原';

  @override
  String tripPickerLoadFailed(String error) {
    return '無法載入行程：$error';
  }

  @override
  String get tripPickerTitle => '加入行程';

  @override
  String get tripPickerDefaultSubtitle => '會先放在行程的待排清單裡，等你安排日期。';

  @override
  String get tripPickerEmpty => '你還沒有任何行程，請先在「我的行程」建立一個。';

  @override
  String get tripPickerAlreadyInRepeat => '已在這趟行程中。點選可再新增第二個停留點。';

  @override
  String get tripPickerAlreadyIn => '已在這趟行程中';

  @override
  String tripPickerStopCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count 個停留點',
    );
    return '$_temp0';
  }

  @override
  String get backupWebUnavailableTitle => '網頁版不支援';

  @override
  String get backupWebBackupBody => '離線景點庫備份檔功能需在手機或桌面版 App 中使用。';

  @override
  String get backupWebRestoreBody => '從備份檔還原功能需在手機或桌面版 App 中使用。';

  @override
  String backupConfirmBody(String contents, String size) {
    return '包含 $contents，約 $size。\n\n共用行程不會打包進檔案：在新手機登入帳號後就會自動同步回來；但你自己新增的參考圖會一併備份。';
  }

  @override
  String get backupConfirmButton => '開始備份';

  @override
  String get backupProgressTitle => '正在備份';

  @override
  String get backupFailedTitle => '備份失敗';

  @override
  String get backupCannotRestoreTitle => '無法還原此檔案';

  @override
  String get backupRestoreConfirmTitle => '要從這份備份還原嗎？';

  @override
  String backupRestoreConfirmBodyUndated(String contents) {
    return '內容包含 $contents。\n\n這支手機原有的資料不會被修改或刪除，只會補進尚未存在的內容。';
  }

  @override
  String backupRestoreConfirmBodyDated(String date, String contents) {
    return '備份於 $date：$contents。\n\n這支手機原有的資料不會被修改或刪除，只會補進尚未存在的內容。';
  }

  @override
  String get backupRestoreButton => '還原';

  @override
  String get backupRestoringTitle => '正在還原';

  @override
  String get backupRestoreFailedTitle => '還原失敗';

  @override
  String get backupRestoredTitle => '還原完成';

  @override
  String backupCountPlaces(int count, String formatted) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$formatted 個地點',
    );
    return '$_temp0';
  }

  @override
  String backupCountPrivateTrips(int count, String formatted) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$formatted 趟私人行程',
    );
    return '$_temp0';
  }

  @override
  String backupCountPhotos(int count, String formatted) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$formatted 張照片',
    );
    return '$_temp0';
  }

  @override
  String backupCountFrames(int count, String formatted) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$formatted 張參考圖',
    );
    return '$_temp0';
  }

  @override
  String backupCountFiles(int count, String formatted) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$formatted 個檔案',
    );
    return '$_temp0';
  }

  @override
  String get backupListSeparator => '、';

  @override
  String get backupListLastSeparator => ' 與 ';

  @override
  String get backupRestoreNothingNew => '沒有需要新增的項目：這支手機上已經有備份中的所有資料。';

  @override
  String backupRestoreAdded(String items) {
    return '已新增 $items。';
  }

  @override
  String backupRestoreAlreadyHere(int count, String formatted) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '有 $formatted 個地點與行程原本就已存在，已保留原樣。',
      one: '有 1 個地點或行程原本就已存在，已保留原樣。',
    );
    return '$_temp0';
  }

  @override
  String get backupRestoreSharedNote => '共用行程會在登入後自動同步回來。';

  @override
  String get backupUnder1Mb => '不到 1 MB';

  @override
  String get backupOkButton => '好';

  @override
  String get backupGettingReady => '準備中…';

  @override
  String backupFileProgress(String done, String totalFiles) {
    return '已完成 $done / $totalFiles';
  }

  @override
  String get compareSideYourPlace => '你的地點';

  @override
  String get compareSideThisStop => '此停留點';

  @override
  String get compareSideYourLibrary => '你的景點庫';

  @override
  String get compareDirN => '北';

  @override
  String get compareDirNE => '東北';

  @override
  String get compareDirE => '東';

  @override
  String get compareDirSE => '東南';

  @override
  String get compareDirS => '南';

  @override
  String get compareDirSW => '西南';

  @override
  String get compareDirW => '西';

  @override
  String get compareDirNW => '西北';

  @override
  String get compareFieldName => '名稱';

  @override
  String get compareFieldLocation => '位置';

  @override
  String get compareFieldDescription => '簡介';

  @override
  String get compareFieldAddress => '地址';

  @override
  String get compareFieldOpeningHours => '營業時間';

  @override
  String get compareFieldContact => '聯絡方式';

  @override
  String get compareFieldGettingThere => '交通方式';

  @override
  String get compareFieldLinks => '連結';

  @override
  String get compareFieldSourceLink => '來源連結';

  @override
  String get compareNounName => '名稱';

  @override
  String get compareNounDescription => '簡介';

  @override
  String get compareNounAddress => '地址';

  @override
  String get compareNounOpeningHours => '營業時間';

  @override
  String get compareNounContact => '聯絡方式';

  @override
  String get compareNounAccessTips => '交通方式';

  @override
  String get compareNounLinks => '連結';

  @override
  String get compareNounSourceUrl => '來源連結';

  @override
  String compareHintPuts(String other, String where) {
    return '$other 的位置偏 $where';
  }

  @override
  String compareHintMoved(String other, String where) {
    return '$other 將這個地點移動了 $where';
  }

  @override
  String compareHintWithOneMore(String lead, String noun) {
    return '$lead，且$noun不同';
  }

  @override
  String compareHintWithMore(String lead, int count) {
    return '$lead，另有 $count 項差異';
  }

  @override
  String compareHintDifferentField(String other, String noun) {
    return '$other 的$noun不同';
  }

  @override
  String compareHintDiffersIn(String other, int count) {
    return '$other 有 $count 項內容不同';
  }

  @override
  String compareHintHasChanges(String other, int count) {
    return '$other 對這個地點有 $count 項更新';
  }

  @override
  String get compareButton => '比對';

  @override
  String get compareSheetTitleStopLibrary => '此停留點與景點庫';

  @override
  String get compareSheetTitlePlaceAnitabi => '你的地點與 Anitabi';

  @override
  String get compareSheetViewerOnly => '你只有這趟行程的檢視權限，因此停留點會保持原樣。';

  @override
  String get compareSheetExplainStopLibrary =>
      '點選「採用這個」會將景點庫的內容套用到此停留點；「保留原本」則不再顯示此差異。';

  @override
  String get compareSheetExplainPlaceAnitabi =>
      '點選「採用這個」會將 Anitabi 的內容套用到你的地點；「保留原本」則不再顯示此差異。';

  @override
  String get compareNothing => '無內容';

  @override
  String compareLocationStopFromLibrary(String other, String where) {
    return '$other：位於此停留點的 $where';
  }

  @override
  String compareLocationPlaceFromAnitabi(String other, String where) {
    return '$other：位於你地點的 $where';
  }

  @override
  String get compareKeepMine => '保留原本';

  @override
  String get compareUseThis => '採用這個';

  @override
  String anitabiFrameSemantic(String name) {
    return '「$name」的參考圖';
  }

  @override
  String get anitabiNoSpots => 'Anitabi 目前還沒有這部作品的聖地資料。';

  @override
  String get anitabiBlocked => 'Anitabi 目前暫時拒絕此網路的連線，通常一天內會恢復；立刻反覆重試可能會延長封鎖時間。';

  @override
  String get anitabiUnreachable => '無法連線至 Anitabi，請檢查網路連線後再試一次。';

  @override
  String get anitabiSaveToLibrary => '儲存到景點庫';

  @override
  String anitabiSaveToLibrarySubtitle(int count) {
    return '共 $count 個地點，並自動加上作品標籤';
  }

  @override
  String get anitabiSaveAndAddToTrip => '儲存並加入行程';

  @override
  String get anitabiSaveAndAddSubtitle => '會先放入行程待排清單，等你安排日期';

  @override
  String get anitabiTripPickerSubtitle => '已在行程中的地點會自動略過。';

  @override
  String get anitabiSavingSpots => '正在儲存地點…';

  @override
  String anitabiDownloadingFrames(int done, int total) {
    return '正在下載參考圖（$done/$total）…';
  }

  @override
  String anitabiAddingToTrip(String tripTitle) {
    return '正在加入「$tripTitle」…';
  }

  @override
  String anitabiImportedNew(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '已匯入 $count 個新地點。',
    );
    return '$_temp0';
  }

  @override
  String anitabiAlreadyInLibrary(int count) {
    return '另有 $count 個原本已在你的景點庫中。';
  }

  @override
  String anitabiAddedToTripSummary(int count, String tripTitle) {
    return '已將 $count 個加入「$tripTitle」。';
  }

  @override
  String anitabiFramesDownloading(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '正在背景下載 $count 張動漫參考圖。',
    );
    return '$_temp0';
  }

  @override
  String anitabiImportFailed(String error) {
    return '無法匯入地點：$error';
  }

  @override
  String get anitabiSearchHint => '作品名稱，例如：響け！ユーフォニアム';

  @override
  String get anitabiSearchIntro =>
      '先搜尋作品，再勾選想儲存的聖地地點。地點與參考圖資料來源為 Anitabi（anitabi.cn），依 CC BY-NC-SA 4.0 授權提供。';

  @override
  String get anitabiNoAnimeFound => '找不到符合的作品，建議改用日文原名搜尋。';

  @override
  String get anitabiLoadingSpots => '正在從 Anitabi 載入聖地資料…';

  @override
  String anitabiSpotCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count 個地點',
    );
    return '$_temp0';
  }

  @override
  String anitabiWithoutLocation(int count) {
    return '$count 個無座標';
  }

  @override
  String anitabiChipAll(int count) {
    return '全選 $count';
  }

  @override
  String anitabiChipWithFrames(int count) {
    return '有參考圖 $count';
  }

  @override
  String get anitabiInYourLibrary => '已在景點庫中';

  @override
  String get anitabiNoLocationLabel => 'Anitabi 上沒有座標';

  @override
  String get anitabiImporting => '正在匯入…';

  @override
  String anitabiImportButton(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '匯入 $count 個地點',
    );
    return '$_temp0';
  }

  @override
  String get placeNameRequired => '請為這個地點輸入名稱。';

  @override
  String get placeSaved => '已儲存。';

  @override
  String get placeEditingTitle => '編輯中';

  @override
  String get placeAddAnimeFrames => '新增動漫參考圖';

  @override
  String get placeUseAsCoverMenu => '將這張參考圖設為封面';

  @override
  String get placeSaveToLibrary => '儲存到景點庫';

  @override
  String get placeAddToTrip => '加入行程';

  @override
  String get placeVisitAlreadyToday => '今天已經打卡過了。';

  @override
  String get placeVisitAddedToday => '已記錄今天的造訪。';

  @override
  String get placeAboutThisSpot => '關於這個地點';

  @override
  String get placeMyNote => '我的筆記';

  @override
  String get placeMyNoteHint => '只有你看得見的個人筆記（跨行程共用）：拍攝角度、器材、下次想試的構圖';

  @override
  String get placeFrameNotOnPhone => '這張參考圖尚未下載到手機上，請在連網後再試一次。';

  @override
  String placeAddedGalleryFrames(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '已新增 $count 張參考圖（僅保存在這支手機上，相簿參考圖不會自動同步）。',
    );
    return '$_temp0';
  }

  @override
  String get placeAddedImageLink => '已新增圖片連結。';

  @override
  String get placeCoverUpdated => '已將這張參考圖設為封面。';

  @override
  String get placeSavedToLibrary => '已儲存到景點庫。';

  @override
  String placeDeleteTitle(String name) {
    return '刪除「$name」？';
  }

  @override
  String get placeDeleteBody => '它的參考圖、筆記與照片會一併刪除，但你的標籤會保留。';

  @override
  String placeDeleted(String name) {
    return '已刪除「$name」。';
  }

  @override
  String get placeRemovedKeptInTrips => '已從景點庫移除，原本的行程仍會保留此地點。';

  @override
  String get placeDirectionsFailed => '無法開啟地圖應用程式。';

  @override
  String get placeAnitabiMissing => '手機上已找不到此地點的 Anitabi 快取資料。';

  @override
  String placeUpdateFailed(String error) {
    return '無法更新地點：$error';
  }

  @override
  String placeAddAgainTitle(String name) {
    return '要再次加入「$name」嗎？';
  }

  @override
  String get placeAddSecondStopAction => '新增第二個停留點';

  @override
  String placeAddAgainMessage(String tripTitle) {
    return '「$tripTitle」裡已經有這個地點了。第二個停留點可以獨立安排行程（例如傍晚與夜景各拍一次），請幫它取個好辨識的名稱。';
  }

  @override
  String placeAddedToTrip(String tripTitle) {
    return '已加入「$tripTitle」，會先放在待排清單裡等你安排。';
  }

  @override
  String get placeAnimeFrameFallback => '動漫參考圖';

  @override
  String get placeUseAsCover => '設為封面';

  @override
  String get placeDeletedFrame => '已刪除這張參考圖。';

  @override
  String get placeFactGettingThere => '交通方式';

  @override
  String get placeFactAbout => '簡介';

  @override
  String get placeFactHours => '營業時間';

  @override
  String get placeFactContact => '聯絡方式';

  @override
  String get placeFactLinks => '連結';

  @override
  String get placeLabelChip => '標籤';

  @override
  String get placeSourceAnitabi => '地點資料來源：Anitabi（CC BY-NC-SA 4.0）';

  @override
  String placeSourceOther(String source) {
    return '地點資料來源：$source';
  }

  @override
  String get placeInYourTrips => '收錄的行程';

  @override
  String get placeNoDatesYet => '尚未設定日期';

  @override
  String get placeNoFramesYet => '還沒有動漫參考圖';

  @override
  String get placeAddFrameButton => '新增參考圖';

  @override
  String placeFrameSemantic(int index) {
    return '動漫參考圖 $index';
  }

  @override
  String get placePreviousFrame => '上一張參考圖';

  @override
  String get placeNextFrame => '下一張參考圖';

  @override
  String placeFrameDotLabel(int index) {
    return '第 $index 張參考圖';
  }

  @override
  String get placeTakePhotoNoFrame => '無參考圖';

  @override
  String get placeTakePhotoWithFrame => '使用這張參考圖';

  @override
  String get placeFloatFrame => '懸浮參考圖';

  @override
  String get placeDirections => '導航';

  @override
  String get scopeSharedWithTrip => '與行程成員共用';

  @override
  String get scopeOnlyYou => '僅自己可見';

  @override
  String get visitsNotVisited => '尚未造訪';

  @override
  String visitsCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '造訪過 $count 次',
    );
    return '$_temp0';
  }

  @override
  String visitsLastDate(String date) {
    return '最近 $date';
  }

  @override
  String get visitsImHere => '我來過這裡';

  @override
  String get placeFieldAddress => '地址';

  @override
  String get placeFieldGettingThereHint => '最近車站、拍攝站位、建議時段';

  @override
  String get placeFieldLinksHint => '每行一個連結';

  @override
  String get placeEditTooltip => '編輯';

  @override
  String get placeDiscardChangesTitle => '要捨棄修改嗎？';

  @override
  String get placeKeepEditing => '繼續編輯';

  @override
  String get placeDiscardButton => '捨棄';

  @override
  String get placeMyPhotos => '我的照片';

  @override
  String get placeAddPhotosTooltip => '新增照片';

  @override
  String get placeMyPhotosEmpty => '在這裡拍攝或從相簿匯入的照片會顯示在這裡。';

  @override
  String get placePhotosNoTrip => '未歸屬行程';

  @override
  String get placePhotosDeletedTrip => '已刪除的行程';

  @override
  String get placeSaveToDevice => '存到裝置';

  @override
  String get placeSavedToGallery => '已儲存到手機相簿。';

  @override
  String get placeDeletedPhoto => '已刪除這張照片。';

  @override
  String get placeLocationTitle => '位置';

  @override
  String get placeMovePin => '調整座標';

  @override
  String get placeThisPlace => '這個地點';

  @override
  String placeMapAttribution(String coords) {
    return '$coords · 地圖 © OpenStreetMap 貢獻者';
  }

  @override
  String get addFrameSheetTitle => '新增動漫參考圖';

  @override
  String get addFrameChoosePhotos => '從相簿選擇';

  @override
  String get addFrameChoosePhotosSubtitle => '僅保存在這支手機上——相簿參考圖不會自動同步到共用行程。';

  @override
  String get addFrameAddLink => '新增圖片連結';

  @override
  String get addFrameAddLinkSubtitle => '貼上 https:// 圖片網址——會同步給共用行程中的所有成員。';

  @override
  String get frameUrlLabel => '圖片網址';

  @override
  String get frameUrlEpisodeLabel => '集數（選填）';

  @override
  String get frameUrlEpisodeHint => '例如：5';

  @override
  String get frameUrlSyncNote => '圖片連結會自動同步給行程成員，圖片檔案不會上傳至我們的伺服器。';

  @override
  String get frameUrlAddButton => '新增';

  @override
  String get frameUrlEmpty => '請輸入圖片連結。';

  @override
  String frameUrlTooLong(int max) {
    return '圖片連結長度不能超過 $max 個字元。';
  }

  @override
  String get frameUrlHasSpaces => '圖片連結不能包含空白字元。';

  @override
  String get frameUrlInvalid => '請輸入有效的 http:// 或 https:// 圖片連結。';

  @override
  String get addStopFrameSheetTitle => '為停留點新增參考圖';

  @override
  String get addStopFrameDriveTitle => '透過 Google 雲端硬碟上傳照片';

  @override
  String get addStopFrameDriveSubtitle =>
      '會上傳至你的 Google 雲端硬碟（drive.file）並產生「知道連結的人皆可檢視」的網址，讓行程成員都能看到。';

  @override
  String get addStopFrameLinkSubtitle => '貼上 https:// 圖片網址——會同步給這趟行程中的所有成員。';

  @override
  String get addStopFrameLocalTitle => '從相簿選擇（僅限此裝置）';

  @override
  String get addStopFrameLocalSubtitle => '只留存在這支手機上，不會上傳也不會自動同步。';

  @override
  String localFramesSyncNote(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other:
          '有 $count 張參考圖僅保存在這支手機上，不會自動同步給行程成員。請透過 Google 雲端硬碟同步、在「成員」分頁使用「分享本機參考圖」，或改用圖片連結。',
    );
    return '$_temp0';
  }

  @override
  String get localFramesSyncViaDrive => '透過 Google 雲端硬碟同步';
}

/// The translations for Chinese, using the Han script (`zh_Hant`).
class AppLocalizationsZhHant extends AppLocalizationsZh {
  AppLocalizationsZhHant() : super('zh_Hant');

  @override
  String get appTitle => '聖地巡禮行程規劃';

  @override
  String get navHome => '首頁';

  @override
  String get navTrips => '行程';

  @override
  String get navLibrary => '景點庫';

  @override
  String get navPhotos => '相片';

  @override
  String get navShoot => '拍攝';

  @override
  String get commonCancel => '取消';

  @override
  String get commonDone => '完成';

  @override
  String get commonClear => '清除';

  @override
  String get commonDelete => '刪除';

  @override
  String get settingsTitle => '設定';

  @override
  String get settingsSectionApp => '應用程式';

  @override
  String get settingsSectionAccount => '帳號';

  @override
  String get settingsSectionData => '你的資料';

  @override
  String get settingsSectionAbout => '關於';

  @override
  String get settingsLanguage => '語言';

  @override
  String get settingsLanguageSystem => '跟隨系統';

  @override
  String get settingsLanguageSystemSubtitle => '跟隨裝置語言設定；未支援的語言預設顯示英文。';

  @override
  String get settingsLanguageDialogTitle => '選擇語言';

  @override
  String settingsSignInFailed(String error) {
    return '無法登入：$error';
  }

  @override
  String get settingsSignedOut => '已登出。';

  @override
  String settingsSignOutFailed(String error) {
    return '無法登出：$error';
  }

  @override
  String get settingsNotSignedInTitle => '尚未登入';

  @override
  String get settingsNotSignedInSubtitle => '只有共享行程需要登入；其餘功能無需帳號即可使用。';

  @override
  String get settingsSignInButton => '登入';

  @override
  String get settingsSignedInFallbackTitle => '已登入';

  @override
  String get settingsGoogleAccountSubtitle => 'Google 帳號，用於共享行程';

  @override
  String get settingsSignOutTitle => '登出';

  @override
  String get settingsSignOutSubtitle => '只有在登入狀態下才會同步共享行程。你的景點庫與私人行程不需要登入。';

  @override
  String get settingsFrameUploadQualityTitle => '分鏡上傳畫質';

  @override
  String get settingsDriveRemoveTitle => '從我的 Google 雲端硬碟移除共享分鏡';

  @override
  String get settingsDriveRemoveSubtitle =>
      '刪除本應用程式上傳到你雲端硬碟的所有分鏡，連結將會失效；行程成員尚未下載的分鏡也會失去來源。';

  @override
  String settingsDriveRemovalsWaiting(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '有 $count 項移除作業正在等待處理，會在下次連線至 Google 雲端硬碟時完成。',
      one: '有 1 項移除作業正在等待處理，會在下次連線至 Google 雲端硬碟時完成。',
    );
    return '$_temp0';
  }

  @override
  String get settingsBackupTitle => '備份至檔案';

  @override
  String get settingsBackupSubtitle =>
      '將你的景點庫（含相片與分鏡）與私人行程打包為單一檔案，方便保存或移轉至新手機。';

  @override
  String get settingsRestoreTitle => '從檔案還原';

  @override
  String get settingsRestoreSubtitle => '補入備份中尚未存在於這台裝置的內容，現有資料不會被覆蓋。';

  @override
  String get settingsYourDataTitle => '景點、行程、相片與分鏡';

  @override
  String get settingsMapTilesTitle => '地圖圖磚快取';

  @override
  String settingsMapTilesSubtitle(String size) {
    return '過去 14 天內瀏覽過的地圖會保留於裝置供離線檢視。\n$size';
  }

  @override
  String get settingsCutoutModelTitle => '去背模型';

  @override
  String settingsCutoutModelSubtitle(String size) {
    return '用於人物去背合成功能，首次使用時下載。\n$size';
  }

  @override
  String get settingsStorageError => '無法計算大小';

  @override
  String get settingsStorageMeasuring => '計算中…';

  @override
  String get settingsSizeUnder1Mb => '小於 1 MB';

  @override
  String get settingsSizeLessThan1Mb => '不到 1 MB';

  @override
  String get settingsClearMapTilesDialogTitle => '要清除地圖圖磚嗎？';

  @override
  String settingsClearMapTilesDialogBody(String size) {
    return '可釋放 $size 空間。之後瀏覽地圖時會重新下載圖磚，在此之前需要網路連線。';
  }

  @override
  String get settingsDeleteModelDialogTitle => '要刪除去背模型嗎？';

  @override
  String settingsDeleteModelDialogBody(String size) {
    return '可釋放 $size 空間。下次使用「人物去背」功能時會再次下載（約 176 MB）。';
  }

  @override
  String settingsVersion(String version) {
    return '版本 $version';
  }

  @override
  String get settingsAboutAnitabiTitle => '巡禮景點與分鏡來源：Anitabi';

  @override
  String get settingsAboutAnitabiSubtitle =>
      'anitabi.cn，依 CC BY-NC-SA 4.0 授權共享：免費使用，禁止商業販售。';

  @override
  String get settingsAboutOsmTitle => '地圖來源：OpenStreetMap';

  @override
  String get settingsAboutOsmSubtitle => '© OpenStreetMap 貢獻者';

  @override
  String get settingsAboutBangumiTitle => '動畫搜尋來源：Bangumi 番組計畫';

  @override
  String get settingsAboutBangumiSubtitle => 'bgm.tv';

  @override
  String get settingsPrivacyPolicy => '隱私權政策';

  @override
  String get settingsSourceCode => '原始碼與版本發布';

  @override
  String get settingsOpenSourceLicences => '開放原始碼授權條款';

  @override
  String get placeTitleFallback => '地點';

  @override
  String get placeGone => '這個地點已不在你的景點庫中。';

  @override
  String placeSpotCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count 個機位',
    );
    return '$_temp0';
  }

  @override
  String placeShotCount(int count) {
    return '拍過 $count';
  }

  @override
  String placeFilterAll(int count) {
    return '全部 $count';
  }

  @override
  String placeFilterNotShot(int count) {
    return '還沒拍 $count';
  }

  @override
  String get placeNearestFirst => '由近到遠';

  @override
  String get placeAllShot => '這裡都拍過了。';

  @override
  String get placeNoSpots => '沒有符合的機位。';

  @override
  String get placeSpotShot => '拍過';

  @override
  String get placeSpotNotShot => '還沒拍';

  @override
  String placeFrameCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count 張參考圖',
    );
    return '$_temp0';
  }

  @override
  String get placeFrameNotShotLabel => '參考圖，還沒拍';

  @override
  String get placeFrameShotLabel => '你拍的這張參考圖';

  @override
  String get placeDetails => '詳細資料';

  @override
  String get placeFoldBannerText => '一組站點現在就是一個地點，組內的站點成為其中的機位。';

  @override
  String get placeFoldBannerAction => '轉為地點';

  @override
  String get placeFoldConfirmTitle => '要將群組轉為地點嗎？';

  @override
  String get placeFoldConfirmBody =>
      '每個群組會合併成一個以群組命名的站點，組內站點的參考圖、日程與標籤都會移到這個站點，每張參考圖也會記住原本的拍攝位置。行程中的所有成員都會看到這項變更。';

  @override
  String placeFoldDone(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '已建立 $count 個地點。',
    );
    return '$_temp0';
  }

  @override
  String get placeFoldNeedsSignIn => '請先登入才能修改共享行程。';

  @override
  String get placeFoldNeedsSync => '還有變更尚未同步，請等同步完成後再試一次。';

  @override
  String placeFoldFailed(String error) {
    return '無法將群組轉為地點：$error';
  }

  @override
  String placeFilterNearby(int count) {
    return '附近 $count';
  }

  @override
  String get placeNoneNearby => '60 公尺內沒有機位。';

  @override
  String get placeEstimated => '位置待確認';

  @override
  String get placeSpotsHeading => '機位';

  @override
  String get placeSpotsHint => '每個機位是一個拍攝位置，下面是在那裡拍的參考圖';

  @override
  String get placeNotesHeading => '筆記';

  @override
  String get placeNotesHint => '交通、開放時間、拍攝時段……';

  @override
  String get placeOpenInMaps => '在 Google 地圖打開';

  @override
  String placeDistanceAway(String distance) {
    return '離你 $distance';
  }

  @override
  String placeCompass(String dir) {
    String _temp0 = intl.Intl.selectLogic(dir, {
      'n': '北',
      'ne': '東北',
      'e': '東',
      'se': '東南',
      's': '南',
      'sw': '西南',
      'w': '西',
      'nw': '西北',
      'other': '',
    });
    return '$_temp0';
  }

  @override
  String placeSpotWay(String direction, String distance) {
    return '往$direction $distance';
  }

  @override
  String placeStartShooting(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '開始拍 · 還有 $count 張沒拍',
    );
    return '$_temp0';
  }

  @override
  String get placeSeePhotos => '這裡都拍過了，看成果';

  @override
  String placeNext(String spot, String distance) {
    return '下一張：$spot · $distance';
  }

  @override
  String placeNextHere(String spot) {
    return '下一張：$spot';
  }

  @override
  String get placeShoot => '拍';

  @override
  String get placeSpotNoteLabel => '備註（機位沒有名字，用備註分辨）';

  @override
  String get placeSpotNoteHint => '例如：第 3 根柱子北側、往上游拍';

  @override
  String get placeSaveNote => '儲存備註';

  @override
  String get placeSetPosition => '在地圖上調整位置';

  @override
  String get placeSetPositionEstimated => '現在的位置是估的';

  @override
  String get placeShootSpot => '拍這個機位';

  @override
  String placePlacing(String spot) {
    return '拖動地圖，把十字對準「$spot」的拍攝位置';
  }

  @override
  String get placeSetHere => '設在這裡';

  @override
  String get placePositionSaved => '位置改好了';

  @override
  String placeSpotOptions(String spot) {
    return '「$spot」的選項';
  }

  @override
  String get placeMenu => '地點選項';

  @override
  String get placeDayUnsorted => '未分類';

  @override
  String placeDayN(int n) {
    return '第 $n 天';
  }

  @override
  String get placeNoDate => '沒有日期';

  @override
  String placeDayChip(String day) {
    return '分類：$day，點一下換分類';
  }

  @override
  String placeMoveTitle(String place) {
    return '「$place」放在哪個分類';
  }

  @override
  String placeMovedTo(String day) {
    return '移到「$day」';
  }

  @override
  String placeCountInDay(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count 個地點',
    );
    return '$_temp0';
  }

  @override
  String get placeMerge => '把另一個地點合併進來';

  @override
  String placeMergePick(String place) {
    return '合併到「$place」';
  }

  @override
  String placeMergeConfirm(String other, String place) {
    return '把「$other」合併到「$place」？';
  }

  @override
  String placeMergeBody(String other) {
    return '它的參考圖、標籤和日程會移到這裡，每張參考圖保留拍攝位置；「$other」會從行程移除，所有成員都會看到。';
  }

  @override
  String get placeMergeAction => '合併';

  @override
  String placeMerged(String other) {
    return '已把「$other」合併進來。';
  }

  @override
  String get placeTakePhoto => '拍照';

  @override
  String get placeCompare => '看對照';

  @override
  String get placeFrameTitle => '參考圖';

  @override
  String get placeNoFrames => '還沒有參考圖';

  @override
  String get placeSpotNoFrames => '這個機位還沒有參考圖。';

  @override
  String get placeCancel => '取消';

  @override
  String get tripTabPlaces => '地點';

  @override
  String get tripTabMembers => '成員';

  @override
  String get tripSchedule => '時間表';

  @override
  String get scheduleShowOneDay => '一次看一天';

  @override
  String get scheduleShowAllDays => '看所有天';

  @override
  String get scheduleEditPlan => '編輯行程';

  @override
  String get scheduleEditingBanner => '正在編輯行程。長按一站可以移動，改動會自動儲存。';

  @override
  String get placesSearchHint => '找地點、機位備註、參考圖或標籤';

  @override
  String get placesClearSearch => '清除搜尋';

  @override
  String get placesSortNearest => '離我最近';

  @override
  String get placesSortByDay => '我的分類';

  @override
  String get placesNearestHeading => '離你最近';

  @override
  String get placesToday => '今天';

  @override
  String placesTodayTitle(String date, String day) {
    return '今天 $date · $day';
  }

  @override
  String placesTodayNearest(int count, String place, String distance) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count 個地點，離你最近的是「$place」$distance',
    );
    return '$_temp0';
  }

  @override
  String placesTodayStart(int count, String place) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count 個地點，從「$place」開始',
    );
    return '$_temp0';
  }

  @override
  String placesNoMatch(String query) {
    return '找不到「$query」。';
  }

  @override
  String get placesEmptyDay => '還沒有地點。打開地點，按分類就能移過來。';

  @override
  String get placesEmpty => '這趟行程還沒有地點。';

  @override
  String get placesNewDay => '＋ 新分類';

  @override
  String get placesAddPlaces => '新增地點';

  @override
  String placesDayOptions(String day) {
    return '「$day」的選項';
  }

  @override
  String get placesRename => '重新命名';

  @override
  String get placesSetDate => '加上日期';

  @override
  String placesChangeDate(String date) {
    return '改日期（$date）';
  }

  @override
  String get placesClearDate => '拿掉日期';

  @override
  String get placesClearDateHint => '只留名字';

  @override
  String get placesReorder => '調整順序';

  @override
  String get placesDeleteDay => '刪除分類';

  @override
  String get placesDeleteDayHint => '裡面的地點會移到「未分類」';

  @override
  String placesDeleteDayTitle(String day) {
    return '刪除「$day」？';
  }

  @override
  String get placesDeleteDayBody => '分類裡的地點不會刪掉，會移到「未分類」。';

  @override
  String get placesDayName => '名稱';

  @override
  String get placesDayNameHint => '例如：西宮、下次再去、6/22 奈良';

  @override
  String get placesNewDayTitle => '新分類';

  @override
  String get placesRenameTitle => '編輯分類';

  @override
  String get placesWithDate => '加上日期（可以不填）';

  @override
  String get placesCreate => '建立分類';

  @override
  String get placesSave => '儲存';

  @override
  String get placesMoveUp => '上移';

  @override
  String get placesMoveDown => '下移';

  @override
  String get placesMatchName => '地點名稱';

  @override
  String placesMatchSpots(String notes) {
    return '機位：$notes';
  }

  @override
  String placesMatchFrames(int count, String names) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count 張參考圖：$names',
    );
    return '$_temp0';
  }

  @override
  String get placesDone => '完成';

  @override
  String get placesAddFromLibrary => '從景點庫';

  @override
  String get placesAddFromLibraryHint => '你存過的地點';

  @override
  String get placesAddNewSpot => '新地點';

  @override
  String get placesAddNewSpotHint => '在地圖上選';

  @override
  String get placesShowAs => '顯示方式';

  @override
  String get placesViewList => '清單';

  @override
  String get placesViewMap => '地圖';

  @override
  String placesSectionCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count 個地點',
    );
    return '$_temp0';
  }

  @override
  String placesMatchLabels(String names) {
    return '標籤：$names';
  }

  @override
  String get placesNoTagMatch => '沒有地點有這些標籤。';

  @override
  String get placesClearTags => '清除';

  @override
  String get placesFilterByTag => '用標籤篩選';

  @override
  String get mapAllDays => '全部';

  @override
  String get mapDays => '分類';

  @override
  String get mapYourLocation => '你的位置';

  @override
  String get mapOpenPlace => '打開地點';

  @override
  String get mapShootHere => '拍這裡';

  @override
  String get mapClose => '關閉';

  @override
  String mapPlaceCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count 個地點',
    );
    return '$_temp0';
  }

  @override
  String get mapCrowded => '這一帶太擠，點一個看看';

  @override
  String get mapNoPlaces => '這裡還沒有地點';

  @override
  String get placePickFromGallery => '從相簿選';

  @override
  String get placePickEmpty => '這張照片打不開，用不了';

  @override
  String get placePickedSaved => '存好了，這張參考圖算拍過了';

  @override
  String placePickFailed(String error) {
    return '加不進這張照片：$error';
  }

  @override
  String get photosFilterAll => '全部';

  @override
  String get photosFilterToEdit => '待編輯';

  @override
  String photosFilterToEditCount(int count) {
    return '待編輯 · $count';
  }

  @override
  String get photosFilterPairs => '成果';

  @override
  String get photosEditFromGallery => '編輯相簿裡的照片';

  @override
  String get photosGroupBy => '分組';

  @override
  String get photosByDay => '按日期';

  @override
  String get photosByPlace => '按地點';

  @override
  String photosLoadFailed(String error) {
    return '載入不了照片：$error';
  }

  @override
  String get photosEmptyTitle => '還沒有照片';

  @override
  String get photosEmptyBody => '用「拍攝」或在地點裡拍的照片，會出現在這裡。';

  @override
  String get photosPairsEmpty => '打開一個地點，按「開始拍」，或在參考圖上選「從相簿選」。拍過的照片會和參考圖排在一起。';

  @override
  String get photosPlaceGone => '已經不在景點庫的地點';

  @override
  String get photosShareImage => '做分享圖';

  @override
  String photosShareMax(int max) {
    return '最多 $max 組';
  }

  @override
  String photosShareMake(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '用 $count 組做分享圖',
      zero: '選幾組照片',
    );
    return '$_temp0';
  }

  @override
  String get shareImageTitle => '分享圖';

  @override
  String shareImagePairs(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count 組對照',
    );
    return '$_temp0';
  }

  @override
  String shareImageSubtitle(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count 組 · 參考圖 ／ 我的照片',
    );
    return '$_temp0';
  }

  @override
  String get shareImageTitleField => '標題';

  @override
  String get shareImageGrid => '方格';

  @override
  String get shareImageStacked => '直排';

  @override
  String get shareImageSave => '存起來';

  @override
  String get shareImageShare => '分享';

  @override
  String get shareImageDefaultTitle => '聖地巡禮';

  @override
  String get shareImageNothing => '這些照片或參考圖都讀不到。';

  @override
  String shareImageFailed(String error) {
    return '做不出分享圖：$error';
  }

  @override
  String get routesTitle => '範例路線';

  @override
  String get routesIntro => '我們自己走過的巡禮路線。打開一條就能看到地點和參考圖，喜歡的話可以複製成自己的行程。';

  @override
  String get routesEmpty => '還沒有範例路線。';

  @override
  String get routesLoadFailed => '讀不到範例路線，請確認網路後再試一次。';

  @override
  String get routesRetry => '再試一次';

  @override
  String get routesEntrySubtitle => '把我們走過的路線複製成自己的行程';

  @override
  String routeCounts(int places, int frames) {
    return '$places 個地點 · $frames 張參考圖';
  }

  @override
  String routePlaceCount(int count) {
    return '$count 個地點';
  }

  @override
  String get routeCopy => '複製這條路線';

  @override
  String get routeCopying => '複製中…';

  @override
  String get routeCopied => '已經複製到你的行程，日期之後再填就好。';

  @override
  String routeCopyFailed(String error) {
    return '無法複製這條路線：$error';
  }

  @override
  String get routeCopyLink => '複製連結';

  @override
  String get routeLinkCopied => '已複製連結。';

  @override
  String get routeNotFound => '找不到這條路線。';

  @override
  String get routeSpotsNotCopied => '只有機位的 frame 不會複製到行程裡。';

  @override
  String get routeNoPicture => '只有機位';

  @override
  String routeEpisode(String episode) {
    return '第 $episode 集';
  }

  @override
  String routeCredit(String credit) {
    return '地點與參考圖：$credit';
  }

  @override
  String get homeSeeRoutes => '看看範例路線';

  @override
  String get libraryKindAnime => '作品';

  @override
  String get libraryKindTags => '標籤';

  @override
  String get libraryKindRegions => '地區';

  @override
  String get libraryMoreTooltip => '更多';

  @override
  String get libraryNone => '無';

  @override
  String libraryPlaceCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count 個地點',
    );
    return '$_temp0';
  }

  @override
  String labelRemoveSemantic(String name) {
    return '移除「$name」';
  }

  @override
  String get labelAddTitle => '新增標籤';

  @override
  String labelCreateNamed(String name) {
    return '建立「$name」';
  }

  @override
  String get labelsTitle => '標籤管理';

  @override
  String get labelsAllInUse => '所有標籤都在使用中。';

  @override
  String labelsDeletedUnused(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '已刪除 $count 個未使用的標籤。',
    );
    return '$_temp0';
  }

  @override
  String get labelsDeleteUnusedMenu => '刪除未使用的標籤';

  @override
  String get labelsNewButton => '新增標籤';

  @override
  String get labelsNewAnimeTitle => '新增作品標籤';

  @override
  String get labelsNewTagTitle => '新增一般標籤';

  @override
  String get labelsNewRegionTitle => '新增地區標籤';

  @override
  String labelsCreated(String name) {
    return '已建立「$name」。';
  }

  @override
  String labelsLoadFailed(String error) {
    return '無法載入標籤：$error';
  }

  @override
  String get labelsEmptyAnime => '還沒有作品標籤。可在地點頁面新增，或直接在這裡建立。';

  @override
  String get labelsEmptyTags => '還沒有標籤。可在地點頁面新增，或直接在這裡建立。';

  @override
  String get labelsEmptyRegions => '還沒有地區標籤。可在地點頁面新增，或直接在這裡建立。';

  @override
  String get labelsOptionsTooltip => '標籤選項';

  @override
  String get labelsMergeIntoMenu => '合併至…';

  @override
  String get labelsRenameTitle => '重新命名標籤';

  @override
  String labelsRenameMerged(String name) {
    return '「$name」已存在，因此已將兩者合併。';
  }

  @override
  String labelsRenamed(String name) {
    return '已重新命名為「$name」。';
  }

  @override
  String labelsMergeSheetTitle(String name) {
    return '將「$name」合併至…';
  }

  @override
  String labelsMerged(String source, String target) {
    return '已將「$source」合併至「$target」。';
  }

  @override
  String labelsDeleteTitle(String name) {
    return '刪除「$name」？';
  }

  @override
  String get labelsDeleteBodyUnused => '沒有地點使用這個標籤。';

  @override
  String labelsDeleteBodyUsed(String placesText) {
    return '會從 $placesText 上移除，但地點本身會保留。';
  }

  @override
  String labelsDeleted(String name) {
    return '已刪除「$name」。';
  }

  @override
  String get libraryBulkAddSubtitle => '已在行程中的地點會自動略過，其餘會放入行程待排清單。';

  @override
  String libraryBulkAdded(String placesText, String tripTitle) {
    return '已將 $placesText 加入「$tripTitle」。';
  }

  @override
  String libraryBulkAddedSkipped(
    String placesText,
    String tripTitle,
    int skipped,
  ) {
    return '已將 $placesText 加入「$tripTitle」（略過已在行程中的 $skipped 個）。';
  }

  @override
  String libraryMergeTitle(String placesText) {
    return '合併 $placesText';
  }

  @override
  String get libraryMergeBody =>
      '適用於同一個地點被重複儲存的情況。請選擇要保留的一筆：它的名稱與資訊會保留；其他筆的標籤、參考圖、照片與造訪紀錄會移轉過去，個人筆記也會合併進來。';

  @override
  String get libraryKeepButton => '保留';

  @override
  String libraryMergedPlaces(String placesText, String name) {
    return '已將 $placesText 合併至「$name」。';
  }

  @override
  String libraryBulkRemoveTitle(String placesText) {
    return '要從景點庫移除 $placesText 嗎？';
  }

  @override
  String libraryBulkRemoveDeletedPart(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '有 $count 個會連同筆記與照片一起刪除。',
    );
    return '$_temp0';
  }

  @override
  String libraryBulkRemoveHiddenPart(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '有 $count 個仍在行程中，因此會保留在行程裡，僅在此隱藏。',
    );
    return '$_temp0';
  }

  @override
  String get libraryRemoveButton => '移除';

  @override
  String libraryBulkRemovedDeleted(String placesText) {
    return '已刪除 $placesText。';
  }

  @override
  String libraryBulkRemovedHidden(int count, String placesText) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '已隱藏仍在行程中的 $placesText。',
    );
    return '$_temp0';
  }

  @override
  String get libraryStopSelectingTooltip => '結束選取';

  @override
  String librarySelectedCount(int count) {
    return '已選取 $count 個';
  }

  @override
  String get librarySelectAllTooltip => '全選';

  @override
  String get libraryEditLabelsTooltip => '編輯標籤';

  @override
  String get libraryMergePlacesTooltip => '合併地點';

  @override
  String get libraryRemoveFromLibrary => '從景點庫移除';

  @override
  String get libraryImportAnitabi => '從 Anitabi 匯入';

  @override
  String get libraryShowAsList => '切換為清單';

  @override
  String get libraryShowOnMap => '切換為地圖';

  @override
  String libraryLoadFailed(String error) {
    return '無法載入景點庫：$error';
  }

  @override
  String get librarySearchHint => '搜尋地點與標籤';

  @override
  String get libraryClearSearchTooltip => '清除搜尋';

  @override
  String get libraryNoPlacesMatch => '沒有符合的地點。';

  @override
  String get libraryNoSavedPlaces => '沒有已儲存的地點。僅存在於行程中的地點目前已隱藏。';

  @override
  String get libraryAddPlaceFab => '新增地點';

  @override
  String libraryBulkLabelsTitle(String placesText) {
    return '$placesText 的標籤';
  }

  @override
  String libraryBulkLabelAdded(String name, String placesText) {
    return '已將「$name」加到 $placesText。';
  }

  @override
  String get libraryAddLabelToAll => '替全部加上標籤';

  @override
  String get libraryOnThesePlaces => '目前已套用的標籤';

  @override
  String libraryOnCountOfTotal(int count, int total) {
    return '套用於 $count / $total 個地點';
  }

  @override
  String libraryBulkLabelRemoved(String name, String placesText) {
    return '已從 $placesText 移除「$name」。';
  }

  @override
  String get libraryRemoveFromAll => '全部移除';

  @override
  String libraryOnlyInTripsCount(int count) {
    return '僅在行程中 · $count';
  }

  @override
  String get libraryClearLabels => '清除標籤';

  @override
  String get libraryLabelFilterHint => '會顯示包含任一已選標籤的地點。';

  @override
  String get librarySearchShort => '搜尋';

  @override
  String get libraryShowPlaces => '顯示地點';

  @override
  String get libraryOnlyInTrips => '僅在行程中';

  @override
  String libraryInTripsBadge(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '在 $count 趟行程中',
    );
    return '$_temp0';
  }

  @override
  String get libraryOpenButton => '開啟';

  @override
  String get libraryEmptyTitle => '你的景點庫還是空的';

  @override
  String get libraryEmptyBody => '儲存想去的巡禮地點，並用作品、標籤與地區分類整理。';

  @override
  String get libraryEmptyAddPlace => '新增地點';

  @override
  String get libraryEmptyRestoreBackup => '從備份檔還原';

  @override
  String tripPickerLoadFailed(String error) {
    return '無法載入行程：$error';
  }

  @override
  String get tripPickerTitle => '加入行程';

  @override
  String get tripPickerDefaultSubtitle => '會先放在行程的待排清單裡，等你安排日期。';

  @override
  String get tripPickerEmpty => '你還沒有任何行程，請先在「我的行程」建立一個。';

  @override
  String get tripPickerAlreadyInRepeat => '已在這趟行程中。點選可再新增第二個停留點。';

  @override
  String get tripPickerAlreadyIn => '已在這趟行程中';

  @override
  String tripPickerStopCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count 個停留點',
    );
    return '$_temp0';
  }

  @override
  String get backupWebUnavailableTitle => '網頁版不支援';

  @override
  String get backupWebBackupBody => '離線景點庫備份檔功能需在手機或桌面版 App 中使用。';

  @override
  String get backupWebRestoreBody => '從備份檔還原功能需在手機或桌面版 App 中使用。';

  @override
  String backupConfirmBody(String contents, String size) {
    return '包含 $contents，約 $size。\n\n共用行程不會打包進檔案：在新手機登入帳號後就會自動同步回來；但你自己新增的參考圖會一併備份。';
  }

  @override
  String get backupConfirmButton => '開始備份';

  @override
  String get backupProgressTitle => '正在備份';

  @override
  String get backupFailedTitle => '備份失敗';

  @override
  String get backupCannotRestoreTitle => '無法還原此檔案';

  @override
  String get backupRestoreConfirmTitle => '要從這份備份還原嗎？';

  @override
  String backupRestoreConfirmBodyUndated(String contents) {
    return '內容包含 $contents。\n\n這支手機原有的資料不會被修改或刪除，只會補進尚未存在的內容。';
  }

  @override
  String backupRestoreConfirmBodyDated(String date, String contents) {
    return '備份於 $date：$contents。\n\n這支手機原有的資料不會被修改或刪除，只會補進尚未存在的內容。';
  }

  @override
  String get backupRestoreButton => '還原';

  @override
  String get backupRestoringTitle => '正在還原';

  @override
  String get backupRestoreFailedTitle => '還原失敗';

  @override
  String get backupRestoredTitle => '還原完成';

  @override
  String backupCountPlaces(int count, String formatted) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$formatted 個地點',
    );
    return '$_temp0';
  }

  @override
  String backupCountPrivateTrips(int count, String formatted) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$formatted 趟私人行程',
    );
    return '$_temp0';
  }

  @override
  String backupCountPhotos(int count, String formatted) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$formatted 張照片',
    );
    return '$_temp0';
  }

  @override
  String backupCountFrames(int count, String formatted) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$formatted 張參考圖',
    );
    return '$_temp0';
  }

  @override
  String backupCountFiles(int count, String formatted) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$formatted 個檔案',
    );
    return '$_temp0';
  }

  @override
  String get backupListSeparator => '、';

  @override
  String get backupListLastSeparator => ' 與 ';

  @override
  String get backupRestoreNothingNew => '沒有需要新增的項目：這支手機上已經有備份中的所有資料。';

  @override
  String backupRestoreAdded(String items) {
    return '已新增 $items。';
  }

  @override
  String backupRestoreAlreadyHere(int count, String formatted) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '有 $formatted 個地點與行程原本就已存在，已保留原樣。',
      one: '有 1 個地點或行程原本就已存在，已保留原樣。',
    );
    return '$_temp0';
  }

  @override
  String get backupRestoreSharedNote => '共用行程會在登入後自動同步回來。';

  @override
  String get backupUnder1Mb => '不到 1 MB';

  @override
  String get backupOkButton => '好';

  @override
  String get backupGettingReady => '準備中…';

  @override
  String backupFileProgress(String done, String totalFiles) {
    return '已完成 $done / $totalFiles';
  }

  @override
  String get compareSideYourPlace => '你的地點';

  @override
  String get compareSideThisStop => '此停留點';

  @override
  String get compareSideYourLibrary => '你的景點庫';

  @override
  String get compareDirN => '北';

  @override
  String get compareDirNE => '東北';

  @override
  String get compareDirE => '東';

  @override
  String get compareDirSE => '東南';

  @override
  String get compareDirS => '南';

  @override
  String get compareDirSW => '西南';

  @override
  String get compareDirW => '西';

  @override
  String get compareDirNW => '西北';

  @override
  String get compareFieldName => '名稱';

  @override
  String get compareFieldLocation => '位置';

  @override
  String get compareFieldDescription => '簡介';

  @override
  String get compareFieldAddress => '地址';

  @override
  String get compareFieldOpeningHours => '營業時間';

  @override
  String get compareFieldContact => '聯絡方式';

  @override
  String get compareFieldGettingThere => '交通方式';

  @override
  String get compareFieldLinks => '連結';

  @override
  String get compareFieldSourceLink => '來源連結';

  @override
  String get compareNounName => '名稱';

  @override
  String get compareNounDescription => '簡介';

  @override
  String get compareNounAddress => '地址';

  @override
  String get compareNounOpeningHours => '營業時間';

  @override
  String get compareNounContact => '聯絡方式';

  @override
  String get compareNounAccessTips => '交通方式';

  @override
  String get compareNounLinks => '連結';

  @override
  String get compareNounSourceUrl => '來源連結';

  @override
  String compareHintPuts(String other, String where) {
    return '$other 的位置偏 $where';
  }

  @override
  String compareHintMoved(String other, String where) {
    return '$other 將這個地點移動了 $where';
  }

  @override
  String compareHintWithOneMore(String lead, String noun) {
    return '$lead，且$noun不同';
  }

  @override
  String compareHintWithMore(String lead, int count) {
    return '$lead，另有 $count 項差異';
  }

  @override
  String compareHintDifferentField(String other, String noun) {
    return '$other 的$noun不同';
  }

  @override
  String compareHintDiffersIn(String other, int count) {
    return '$other 有 $count 項內容不同';
  }

  @override
  String compareHintHasChanges(String other, int count) {
    return '$other 對這個地點有 $count 項更新';
  }

  @override
  String get compareButton => '比對';

  @override
  String get compareSheetTitleStopLibrary => '此停留點與景點庫';

  @override
  String get compareSheetTitlePlaceAnitabi => '你的地點與 Anitabi';

  @override
  String get compareSheetViewerOnly => '你只有這趟行程的檢視權限，因此停留點會保持原樣。';

  @override
  String get compareSheetExplainStopLibrary =>
      '點選「採用這個」會將景點庫的內容套用到此停留點；「保留原本」則不再顯示此差異。';

  @override
  String get compareSheetExplainPlaceAnitabi =>
      '點選「採用這個」會將 Anitabi 的內容套用到你的地點；「保留原本」則不再顯示此差異。';

  @override
  String get compareNothing => '無內容';

  @override
  String compareLocationStopFromLibrary(String other, String where) {
    return '$other：位於此停留點的 $where';
  }

  @override
  String compareLocationPlaceFromAnitabi(String other, String where) {
    return '$other：位於你地點的 $where';
  }

  @override
  String get compareKeepMine => '保留原本';

  @override
  String get compareUseThis => '採用這個';

  @override
  String anitabiFrameSemantic(String name) {
    return '「$name」的參考圖';
  }

  @override
  String get anitabiNoSpots => 'Anitabi 目前還沒有這部作品的聖地資料。';

  @override
  String get anitabiBlocked => 'Anitabi 目前暫時拒絕此網路的連線，通常一天內會恢復；立刻反覆重試可能會延長封鎖時間。';

  @override
  String get anitabiUnreachable => '無法連線至 Anitabi，請檢查網路連線後再試一次。';

  @override
  String get anitabiSaveToLibrary => '儲存到景點庫';

  @override
  String anitabiSaveToLibrarySubtitle(int count) {
    return '共 $count 個地點，並自動加上作品標籤';
  }

  @override
  String get anitabiSaveAndAddToTrip => '儲存並加入行程';

  @override
  String get anitabiSaveAndAddSubtitle => '會先放入行程待排清單，等你安排日期';

  @override
  String get anitabiTripPickerSubtitle => '已在行程中的地點會自動略過。';

  @override
  String get anitabiSavingSpots => '正在儲存地點…';

  @override
  String anitabiDownloadingFrames(int done, int total) {
    return '正在下載參考圖（$done/$total）…';
  }

  @override
  String anitabiAddingToTrip(String tripTitle) {
    return '正在加入「$tripTitle」…';
  }

  @override
  String anitabiImportedNew(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '已匯入 $count 個新地點。',
    );
    return '$_temp0';
  }

  @override
  String anitabiAlreadyInLibrary(int count) {
    return '另有 $count 個原本已在你的景點庫中。';
  }

  @override
  String anitabiAddedToTripSummary(int count, String tripTitle) {
    return '已將 $count 個加入「$tripTitle」。';
  }

  @override
  String anitabiFramesDownloading(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '正在背景下載 $count 張動漫參考圖。',
    );
    return '$_temp0';
  }

  @override
  String anitabiImportFailed(String error) {
    return '無法匯入地點：$error';
  }

  @override
  String get anitabiSearchHint => '作品名稱，例如：響け！ユーフォニアム';

  @override
  String get anitabiSearchIntro =>
      '先搜尋作品，再勾選想儲存的聖地地點。地點與參考圖資料來源為 Anitabi（anitabi.cn），依 CC BY-NC-SA 4.0 授權提供。';

  @override
  String get anitabiNoAnimeFound => '找不到符合的作品，建議改用日文原名搜尋。';

  @override
  String get anitabiLoadingSpots => '正在從 Anitabi 載入聖地資料…';

  @override
  String anitabiSpotCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count 個地點',
    );
    return '$_temp0';
  }

  @override
  String anitabiWithoutLocation(int count) {
    return '$count 個無座標';
  }

  @override
  String anitabiChipAll(int count) {
    return '全選 $count';
  }

  @override
  String anitabiChipWithFrames(int count) {
    return '有參考圖 $count';
  }

  @override
  String get anitabiInYourLibrary => '已在景點庫中';

  @override
  String get anitabiNoLocationLabel => 'Anitabi 上沒有座標';

  @override
  String get anitabiImporting => '正在匯入…';

  @override
  String anitabiImportButton(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '匯入 $count 個地點',
    );
    return '$_temp0';
  }

  @override
  String get placeNameRequired => '請為這個地點輸入名稱。';

  @override
  String get placeSaved => '已儲存。';

  @override
  String get placeEditingTitle => '編輯中';

  @override
  String get placeAddAnimeFrames => '新增動漫參考圖';

  @override
  String get placeUseAsCoverMenu => '將這張參考圖設為封面';

  @override
  String get placeSaveToLibrary => '儲存到景點庫';

  @override
  String get placeAddToTrip => '加入行程';

  @override
  String get placeVisitAlreadyToday => '今天已經打卡過了。';

  @override
  String get placeVisitAddedToday => '已記錄今天的造訪。';

  @override
  String get placeAboutThisSpot => '關於這個地點';

  @override
  String get placeMyNote => '我的筆記';

  @override
  String get placeMyNoteHint => '只有你看得見的個人筆記（跨行程共用）：拍攝角度、器材、下次想試的構圖';

  @override
  String get placeFrameNotOnPhone => '這張參考圖尚未下載到手機上，請在連網後再試一次。';

  @override
  String placeAddedGalleryFrames(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '已新增 $count 張參考圖（僅保存在這支手機上，相簿參考圖不會自動同步）。',
    );
    return '$_temp0';
  }

  @override
  String get placeAddedImageLink => '已新增圖片連結。';

  @override
  String get placeCoverUpdated => '已將這張參考圖設為封面。';

  @override
  String get placeSavedToLibrary => '已儲存到景點庫。';

  @override
  String placeDeleteTitle(String name) {
    return '刪除「$name」？';
  }

  @override
  String get placeDeleteBody => '它的參考圖、筆記與照片會一併刪除，但你的標籤會保留。';

  @override
  String placeDeleted(String name) {
    return '已刪除「$name」。';
  }

  @override
  String get placeRemovedKeptInTrips => '已從景點庫移除，原本的行程仍會保留此地點。';

  @override
  String get placeDirectionsFailed => '無法開啟地圖應用程式。';

  @override
  String get placeAnitabiMissing => '手機上已找不到此地點的 Anitabi 快取資料。';

  @override
  String placeUpdateFailed(String error) {
    return '無法更新地點：$error';
  }

  @override
  String placeAddAgainTitle(String name) {
    return '要再次加入「$name」嗎？';
  }

  @override
  String get placeAddSecondStopAction => '新增第二個停留點';

  @override
  String placeAddAgainMessage(String tripTitle) {
    return '「$tripTitle」裡已經有這個地點了。第二個停留點可以獨立安排行程（例如傍晚與夜景各拍一次），請幫它取個好辨識的名稱。';
  }

  @override
  String placeAddedToTrip(String tripTitle) {
    return '已加入「$tripTitle」，會先放在待排清單裡等你安排。';
  }

  @override
  String get placeAnimeFrameFallback => '動漫參考圖';

  @override
  String get placeUseAsCover => '設為封面';

  @override
  String get placeDeletedFrame => '已刪除這張參考圖。';

  @override
  String get placeFactGettingThere => '交通方式';

  @override
  String get placeFactAbout => '簡介';

  @override
  String get placeFactHours => '營業時間';

  @override
  String get placeFactContact => '聯絡方式';

  @override
  String get placeFactLinks => '連結';

  @override
  String get placeLabelChip => '標籤';

  @override
  String get placeSourceAnitabi => '地點資料來源：Anitabi（CC BY-NC-SA 4.0）';

  @override
  String placeSourceOther(String source) {
    return '地點資料來源：$source';
  }

  @override
  String get placeInYourTrips => '收錄的行程';

  @override
  String get placeNoDatesYet => '尚未設定日期';

  @override
  String get placeNoFramesYet => '還沒有動漫參考圖';

  @override
  String get placeAddFrameButton => '新增參考圖';

  @override
  String placeFrameSemantic(int index) {
    return '動漫參考圖 $index';
  }

  @override
  String get placePreviousFrame => '上一張參考圖';

  @override
  String get placeNextFrame => '下一張參考圖';

  @override
  String placeFrameDotLabel(int index) {
    return '第 $index 張參考圖';
  }

  @override
  String get placeTakePhotoNoFrame => '無參考圖';

  @override
  String get placeTakePhotoWithFrame => '使用這張參考圖';

  @override
  String get placeFloatFrame => '懸浮參考圖';

  @override
  String get placeDirections => '導航';

  @override
  String get scopeSharedWithTrip => '與行程成員共用';

  @override
  String get scopeOnlyYou => '僅自己可見';

  @override
  String get visitsNotVisited => '尚未造訪';

  @override
  String visitsCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '造訪過 $count 次',
    );
    return '$_temp0';
  }

  @override
  String visitsLastDate(String date) {
    return '最近 $date';
  }

  @override
  String get visitsImHere => '我來過這裡';

  @override
  String get placeFieldAddress => '地址';

  @override
  String get placeFieldGettingThereHint => '最近車站、拍攝站位、建議時段';

  @override
  String get placeFieldLinksHint => '每行一個連結';

  @override
  String get placeEditTooltip => '編輯';

  @override
  String get placeDiscardChangesTitle => '要捨棄修改嗎？';

  @override
  String get placeKeepEditing => '繼續編輯';

  @override
  String get placeDiscardButton => '捨棄';

  @override
  String get placeMyPhotos => '我的照片';

  @override
  String get placeAddPhotosTooltip => '新增照片';

  @override
  String get placeMyPhotosEmpty => '在這裡拍攝或從相簿匯入的照片會顯示在這裡。';

  @override
  String get placePhotosNoTrip => '未歸屬行程';

  @override
  String get placePhotosDeletedTrip => '已刪除的行程';

  @override
  String get placeSaveToDevice => '存到裝置';

  @override
  String get placeSavedToGallery => '已儲存到手機相簿。';

  @override
  String get placeDeletedPhoto => '已刪除這張照片。';

  @override
  String get placeLocationTitle => '位置';

  @override
  String get placeMovePin => '調整座標';

  @override
  String get placeThisPlace => '這個地點';

  @override
  String placeMapAttribution(String coords) {
    return '$coords · 地圖 © OpenStreetMap 貢獻者';
  }

  @override
  String get addFrameSheetTitle => '新增動漫參考圖';

  @override
  String get addFrameChoosePhotos => '從相簿選擇';

  @override
  String get addFrameChoosePhotosSubtitle => '僅保存在這支手機上——相簿參考圖不會自動同步到共用行程。';

  @override
  String get addFrameAddLink => '新增圖片連結';

  @override
  String get addFrameAddLinkSubtitle => '貼上 https:// 圖片網址——會同步給共用行程中的所有成員。';

  @override
  String get frameUrlLabel => '圖片網址';

  @override
  String get frameUrlEpisodeLabel => '集數（選填）';

  @override
  String get frameUrlEpisodeHint => '例如：5';

  @override
  String get frameUrlSyncNote => '圖片連結會自動同步給行程成員，圖片檔案不會上傳至我們的伺服器。';

  @override
  String get frameUrlAddButton => '新增';

  @override
  String get frameUrlEmpty => '請輸入圖片連結。';

  @override
  String frameUrlTooLong(int max) {
    return '圖片連結長度不能超過 $max 個字元。';
  }

  @override
  String get frameUrlHasSpaces => '圖片連結不能包含空白字元。';

  @override
  String get frameUrlInvalid => '請輸入有效的 http:// 或 https:// 圖片連結。';

  @override
  String get addStopFrameSheetTitle => '為停留點新增參考圖';

  @override
  String get addStopFrameDriveTitle => '透過 Google 雲端硬碟上傳照片';

  @override
  String get addStopFrameDriveSubtitle =>
      '會上傳至你的 Google 雲端硬碟（drive.file）並產生「知道連結的人皆可檢視」的網址，讓行程成員都能看到。';

  @override
  String get addStopFrameLinkSubtitle => '貼上 https:// 圖片網址——會同步給這趟行程中的所有成員。';

  @override
  String get addStopFrameLocalTitle => '從相簿選擇（僅限此裝置）';

  @override
  String get addStopFrameLocalSubtitle => '只留存在這支手機上，不會上傳也不會自動同步。';

  @override
  String localFramesSyncNote(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other:
          '有 $count 張參考圖僅保存在這支手機上，不會自動同步給行程成員。請透過 Google 雲端硬碟同步、在「成員」分頁使用「分享本機參考圖」，或改用圖片連結。',
    );
    return '$_temp0';
  }

  @override
  String get localFramesSyncViaDrive => '透過 Google 雲端硬碟同步';
}
