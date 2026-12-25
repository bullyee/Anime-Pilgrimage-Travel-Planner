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
  String get settingsFrameUploadQualityTitle => '參考圖上傳畫質';

  @override
  String get settingsDriveRemoveTitle => '從我的 Google 雲端硬碟移除共享參考圖';

  @override
  String get settingsDriveRemoveSubtitle =>
      '刪除本應用程式上傳到你雲端硬碟的所有參考圖，連結將會失效；行程成員尚未下載的參考圖也會失去來源。';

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
      '將你的景點庫（含相片與參考圖）與私人行程打包為單一檔案，方便保存或移轉至新手機。';

  @override
  String get settingsRestoreTitle => '從檔案還原';

  @override
  String get settingsRestoreSubtitle => '補入備份中尚未存在於這台裝置的內容，現有資料不會被覆蓋。';

  @override
  String get settingsYourDataTitle => '景點、行程、相片與參考圖';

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
  String get settingsAboutAnitabiTitle => '巡禮景點與參考圖來源：Anitabi';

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
  String get placeGone => '這個地點已不在行程中。';

  @override
  String get libraryPlaceGone => '這個地點已不在你的景點庫中。';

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
  String get commonSave => '儲存';

  @override
  String get commonRemove => '移除';

  @override
  String get commonRename => '重新命名';

  @override
  String get commonClose => '關閉';

  @override
  String get commonRestore => '還原';

  @override
  String get commonBack => '返回';

  @override
  String get commonMore => '更多';

  @override
  String get commonSearch => '搜尋';

  @override
  String get commonNotNow => '先不要';

  @override
  String get commonOk => '確定';

  @override
  String get commonUndo => '復原';

  @override
  String get commonAdd => '新增';

  @override
  String get commonEdit => '編輯';

  @override
  String get tripListTitle => '我的行程';

  @override
  String get tripListRecentlyDeleted => '最近刪除';

  @override
  String get tripListJoin => '加入行程';

  @override
  String get tripListAccount => '帳號';

  @override
  String tripListLoadFailed(String error) {
    return '載入不了你的行程：$error';
  }

  @override
  String get tripListFilterAll => '全部';

  @override
  String get tripListFilterShared => '共享';

  @override
  String get tripListFilterPrivate => '私人';

  @override
  String get tripListNewTrip => '新行程';

  @override
  String tripListCreateFailed(String error) {
    return '建立不了行程：$error';
  }

  @override
  String get tripListNoShared => '還沒有共享行程';

  @override
  String get tripListNoSharedHint => '和朋友共享、或用邀請加入的行程會出現在這裡。';

  @override
  String get tripListNoPrivate => '沒有私人行程';

  @override
  String get tripListNoPrivateHint => '只有你看得到的行程會出現在這裡。';

  @override
  String get tripListEmptyTitle => '還沒有行程';

  @override
  String get tripListEmptyBody => '幫行程取個名字、選好日期，再加入想去的地點。';

  @override
  String get tripListJoinWithInvite => '用邀請加入行程';

  @override
  String get tripListSectionOngoing => '進行中';

  @override
  String get tripListSectionComingUp => '即將出發';

  @override
  String get tripListSectionUndated => '還沒定日期';

  @override
  String get tripListSectionFinished => '已結束';

  @override
  String get tripCardNoDates => '還沒定日期';

  @override
  String get tripCardMembersOnlyYou => '目前只有你';

  @override
  String tripCardMembersOne(String name) {
    return '你和 $name';
  }

  @override
  String tripCardMembersTwo(String a, String b) {
    return '你、$a 和 $b';
  }

  @override
  String tripCardMembersMany(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '你和其他 $count 人',
    );
    return '$_temp0';
  }

  @override
  String get tripCardShared => '共享';

  @override
  String tripCardStarts(String date) {
    return '$date 出發';
  }

  @override
  String get tripFormFirstDayHelp => '行程第一天';

  @override
  String get tripFormEditTitle => '編輯行程';

  @override
  String get tripFormName => '名稱';

  @override
  String get tripFormNameHint => '京都聖地巡禮';

  @override
  String get tripFormDescription => '說明（可以不填）';

  @override
  String get tripFormDescriptionHint => '這趟行程的主題';

  @override
  String get tripFormStartDate => '出發日';

  @override
  String get tripFormDecideLater => '之後再決定';

  @override
  String get tripFormClearStartDate => '拿掉出發日';

  @override
  String get tripFormDays => '天數';

  @override
  String get tripFormOneDayFewer => '少一天';

  @override
  String get tripFormOneMoreDay => '多一天';

  @override
  String get tripFormDatesLater => '日期可以之後再設。天數可以在時間表裡增減。';

  @override
  String tripFormEnds(String date) {
    return '$date 結束。天數可以在時間表裡增減。';
  }

  @override
  String get tripFormDaysInPlanner => '天數在時間表裡增減。';

  @override
  String get tripFormCreate => '建立行程';

  @override
  String get tripErrorNeedName => '幫行程取個名字。';

  @override
  String tripErrorDayCount(int max) {
    return '行程可以有 1 到 $max 天。';
  }

  @override
  String get tripErrorTripGone => '這趟行程已經不在了。';

  @override
  String tripErrorPinnedTooEarlyNoDate(int day) {
    return '第 $day 天固定在更早的日期，比這個出發日還早。請選更早的出發日，或先取消固定那一天。';
  }

  @override
  String tripErrorPinnedTooEarly(int day, String date) {
    return '第 $day 天固定在 $date，比這個出發日還早。請選更早的出發日，或先取消固定那一天。';
  }

  @override
  String tripErrorDescriptionTooLong(int max) {
    return '說明最多 $max 個字。';
  }

  @override
  String get tripErrorNeedStopName => '幫站點取個名字。';

  @override
  String tripErrorNoteTooLong(int max) {
    return '行程筆記最多 $max 個字。';
  }

  @override
  String get tripErrorNeedSpotName => '幫地點取個名字。';

  @override
  String get tripErrorStopGone => '這個站點已經不在行程裡了。';

  @override
  String get tripErrorDuplicateImageLink => '這個站點已經有這個圖片連結了。';

  @override
  String get tripErrorFrameNotOnStop => '這裡只能移除這個站點的參考圖。';

  @override
  String tripErrorSpotNoteTooLong(int max) {
    return '機位備註最多 $max 個字。';
  }

  @override
  String get tripErrorGroupNeedsTwo => '至少選兩個站點才能分組。';

  @override
  String get tripErrorMergeNeedsTwo => '至少選兩個站點才能合併。';

  @override
  String tripErrorMergedNoteTooLong(int max) {
    return '合併後的行程筆記會超過 $max 個字，請先縮短。';
  }

  @override
  String get tripErrorKeptStopGone => '要保留的站點已經不在了。';

  @override
  String get tripErrorNeedGroupName => '幫群組取個名字。';

  @override
  String tripErrorGroupNameTooLong(int max) {
    return '群組名稱最多 $max 個字。';
  }

  @override
  String get trashEntryDayFallback => '某一天';

  @override
  String get trashEntryNoStops => '沒有排站點';

  @override
  String trashEntryWithOne(String name) {
    return '有 $name';
  }

  @override
  String trashEntryWithTwo(String a, String b) {
    return '有 $a 和 $b';
  }

  @override
  String trashEntryWithMany(String first, int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '有 $first 等 $count 個以上',
    );
    return '$_temp0';
  }

  @override
  String get memberNameSomeone => '有人';

  @override
  String get memberNameYou => '你';

  @override
  String get memberNameFormer => '已離開的成員';

  @override
  String get tripSyncPending => '還沒同步';

  @override
  String get tripSyncOffline => '離線中。恢復連線後會同步變更';

  @override
  String get tripSyncError => '無法同步這趟行程。你的變更還保留在這支手機上';

  @override
  String get tripArrivalGetting => '正在取得這趟行程的天數和站點…';

  @override
  String tripArrivalDriveFrames(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '有 $count 張分享在 Google 雲端硬碟的參考圖還不在這支手機上，要下載嗎？',
    );
    return '$_temp0';
  }

  @override
  String get tripArrivalDownload => '下載';

  @override
  String get tripArrivalDownloading => '正在背景下載參考圖，進度可以在「成員」分頁查看。';

  @override
  String tripPlanLoadFailed(String error) {
    return '無法載入這趟行程：$error';
  }

  @override
  String get tripPlanDeleted => '這趟行程已刪除。';

  @override
  String tripPlanDayCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count 天',
    );
    return '$_temp0';
  }

  @override
  String get tripPlanViewOnly => '僅供檢視';

  @override
  String get tripPlanEditTrip => '編輯行程';

  @override
  String get tripPlanExportGpx => '匯出路線（GPX）';

  @override
  String get tripPlanExportGeoJson => '匯出路線（GeoJSON）';

  @override
  String get tripPlanRecentlyDeleted => '最近刪除';

  @override
  String get tripPlanDeleteTrip => '刪除行程';

  @override
  String get tripPlanLeaveTrip => '退出行程';

  @override
  String get tripPlanPilgrimageMap => '巡禮地圖';

  @override
  String get tripPlanInvitePeople => '邀請成員';

  @override
  String tripPlanDeleteTitle(String title) {
    return '刪除「$title」？';
  }

  @override
  String get tripPlanDeleteBodyShared =>
      '裡面的天數、站點和日程也會一起刪除，所有成員都看不到。30 天內可以到「我的行程 → 最近刪除」還原。';

  @override
  String get tripPlanDeleteBody => '裡面的天數、站點和日程也會一起刪除。30 天內可以到「我的行程 → 最近刪除」還原。';

  @override
  String tripPlanDeleteFailed(String error) {
    return '無法刪除行程：$error';
  }

  @override
  String get tripPlanStillLoading => '行程資料還在載入。';

  @override
  String get tripPlanExportNoCoordinates => '這趟行程的站點都沒有座標，沒辦法匯出。';

  @override
  String tripPlanExported(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '已匯出 $count 個站點。',
    );
    return '$_temp0';
  }

  @override
  String tripPlanExportedSkipped(int count, int skipped) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '已匯出 $count 個站點（略過 $skipped 個沒有座標的站點）。',
    );
    return '$_temp0';
  }

  @override
  String tripPlanExportFailed(String error) {
    return '無法匯出路線：$error';
  }

  @override
  String get dayMapLocationOff => '這台裝置的定位服務已關閉。';

  @override
  String get dayMapLocationDenied => '沒有定位權限。';

  @override
  String get dayMapNoLocation => '無法取得 GPS 位置。';

  @override
  String dayMapLocationFailed(String error) {
    return '無法取得 GPS 位置：$error';
  }

  @override
  String dayMapStopCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count 個站點',
    );
    return '$_temp0';
  }

  @override
  String get dayMapSignInToEdit => '請先登入才能修改共享行程。';

  @override
  String get dayMapMarkedVisited => '已在行程中標為去過。';

  @override
  String get dayMapMarkedVisitedAndLogged => '已在行程中標為去過，也記進你的造訪紀錄。';

  @override
  String get dayMapUnmarkedVisited => '已取消「去過」。';

  @override
  String dayMapLoadTripFailed(String error) {
    return '無法載入行程：$error';
  }

  @override
  String get dayMapTripUnavailable => '無法開啟這趟行程。';

  @override
  String dayMapLoadPlanFailed(String error) {
    return '無法載入日程：$error';
  }

  @override
  String get dayMapNoPlan => '這趟行程還沒有日程。';

  @override
  String get dayMapFitRoute => '顯示整條路線';

  @override
  String get dayMapCenterOnMe => '移到我的位置';

  @override
  String get dayMapEmptyDayTitle => '這天沒有站點';

  @override
  String get dayMapEmptyDayBody => '從日程加入站點，或選另一天來看它的巡禮地圖。';

  @override
  String get dayMapNoStops => '沒有站點';

  @override
  String dayMapAllVisited(int count) {
    return '🎉 $count 個都去過了！';
  }

  @override
  String dayMapVisitedProgress(int done, int total, int left) {
    return '去過 $done／$total · 還剩 $left';
  }

  @override
  String dayMapDayToday(String day) {
    return '$day（今天）';
  }

  @override
  String dayMapGroupPosition(String group, int position, int total) {
    return '$group · 第 $position／$total 站';
  }

  @override
  String get dayMapPreviousInGroup => '群組中的上一站';

  @override
  String get dayMapNextInGroup => '群組中的下一站';

  @override
  String get dayMapVisited => '去過';

  @override
  String get dayMapMarkVisited => '標為去過';

  @override
  String get dayMapTakePhoto => '拍照';

  @override
  String get dayMapStopDetails => '站點詳情';

  @override
  String tripTrashWhen(String kind, int days, String date) {
    String _temp0 = intl.Intl.selectLogic(kind, {
      'today': '今天',
      'yesterday': '昨天',
      'ago': '$days 天前',
      'other': '$date',
    });
    return '$_temp0';
  }

  @override
  String tripTrashLoadFailed(String error) {
    return '無法載入已刪除的項目：$error';
  }

  @override
  String get tripTrashEmpty => '過去 30 天沒有刪除任何東西。\n刪除的天數和站點會在這裡保留 30 天。';

  @override
  String get tripTrashIntroEditor => '刪除的天數和站點會保留 30 天。還原後會放回原本的位置，日程也會一起回來。';

  @override
  String get tripTrashIntroViewer => '刪除的天數和站點會保留 30 天。能編輯行程的成員可以還原。';

  @override
  String get tripTrashRestoredDay => '已還原這一天。';

  @override
  String tripTrashRestored(String name) {
    return '已還原「$name」。';
  }

  @override
  String tripTrashRestoreFailed(String error) {
    return '無法還原：$error';
  }

  @override
  String tripTrashDeletedBy(int left, String who, String when) {
    String _temp0 = intl.Intl.pluralLogic(
      left,
      locale: localeName,
      other: '$who $when刪除 · 還剩 $left 天',
    );
    return '$_temp0';
  }

  @override
  String tripTrashDayTitle(String title) {
    return '天：$title';
  }

  @override
  String get tripTrashTripsTitle => '最近刪除的行程';

  @override
  String tripTrashTripsLoadFailed(String error) {
    return '無法載入已刪除的行程：$error';
  }

  @override
  String get tripTrashTripsEmpty => '過去 30 天沒有刪除任何行程。';

  @override
  String get tripTrashTripsIntro => '刪除的行程會在這裡保留 30 天。還原共享行程後，所有成員都會再看到它。';

  @override
  String tripTrashRestoredTrip(String title) {
    return '已還原「$title」。';
  }

  @override
  String get tripTrashOpen => '打開';

  @override
  String tripTrashTripRestoreFailed(String error) {
    return '無法還原行程：$error';
  }

  @override
  String tripTrashTripDeleted(int left, String when) {
    String _temp0 = intl.Intl.pluralLogic(
      left,
      locale: localeName,
      other: '$when刪除 · 還剩 $left 天',
    );
    return '$_temp0';
  }

  @override
  String tripTrashTripDeletedShared(int left, String when) {
    String _temp0 = intl.Intl.pluralLogic(
      left,
      locale: localeName,
      other: '$when刪除 · 還剩 $left 天 · 共享',
    );
    return '$_temp0';
  }

  @override
  String get tripActivityToday => '今天';

  @override
  String get tripActivityYesterday => '昨天';

  @override
  String get tripActivityTitle => '動態';

  @override
  String tripActivityLoadFailed(String error) {
    return '無法載入動態：$error';
  }

  @override
  String get tripActivityEmpty => '過去 30 天沒有變更。\n行程成員新增、移動或刪除東西時，會顯示在這裡。';

  @override
  String tripActivityNotSent(String time) {
    return '$time · 還沒送出';
  }

  @override
  String get tripActivityTooltipNew => '動態（有新的）';

  @override
  String get tripActivityUnreadLabel => '你上次查看後有變更';

  @override
  String get stopFactGettingThere => '交通';

  @override
  String get stopFactAbout => '簡介';

  @override
  String get stopFactHours => '營業時間';

  @override
  String get stopFactContact => '聯絡方式';

  @override
  String get stopFactLinks => '連結';

  @override
  String get stopSignInToEdit => '請先登入才能編輯共享行程。';

  @override
  String get stopPlaceNotInLibrary => '這個地點已經不在你的景點庫了。';

  @override
  String stopChangeFailed(String error) {
    return '無法修改站點：$error';
  }

  @override
  String get stopSavedToLibrary => '已存到你的景點庫。';

  @override
  String stopSaveToLibraryFailed(String error) {
    return '無法存到你的景點庫：$error';
  }

  @override
  String stopSavedAllToLibrary(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '已把 $count 個地點存到你的景點庫。',
    );
    return '$_temp0';
  }

  @override
  String stopSaveAllToLibraryFailed(String error) {
    return '無法存到你的景點庫：$error';
  }

  @override
  String get stopNameRequired => '請替站點取個名字。';

  @override
  String get stopSaved => '已儲存。';

  @override
  String get stopGone => '這個站點已經不在行程裡了。';

  @override
  String get stopTripUnavailable => '無法開啟這趟行程。';

  @override
  String get stopNotOnDay => '還沒排進任何一天';

  @override
  String get stopEditing => '編輯中';

  @override
  String get stopMenuUploadViaDrive => '透過 Google 雲端硬碟上傳相片';

  @override
  String get stopMenuAddFrameLink => '加入參考圖連結';

  @override
  String get stopMenuAddLocalFrame => '加入本機參考圖';

  @override
  String get stopAddToDay => '排進某一天';

  @override
  String get stopMoveToAnotherDay => '移到別天';

  @override
  String get stopBackToBacklog => '放回待排';

  @override
  String get stopTakeOutOfGroup => '移出群組';

  @override
  String get stopRemoveFromTrip => '從行程移除';

  @override
  String get stopNoMapsApp => '無法開啟地圖 App。';

  @override
  String get stopInThePlan => '看時間表';

  @override
  String get stopTripNote => '行程筆記';

  @override
  String get stopTripNoteHint => '給行程所有成員的筆記：在哪集合、票在誰身上';

  @override
  String get stopAboutThisSpot => '關於這個地點';

  @override
  String get stopFactsFooter => '這趟行程有自己的一份資料，修改會套用到行程所有成員，不會改到你的景點庫。';

  @override
  String get stopVisitAlreadyToday => '今天已經記錄過了。';

  @override
  String get stopVisitAddedToday => '已記錄今天的造訪。';

  @override
  String get stopMyNote => '我的筆記';

  @override
  String get stopMyNoteHint => '只有你看得到，每趟行程都會顯示：角度、器材、下次想試的';

  @override
  String stopSourceCopied(String source) {
    return '$source · 已複製到這趟行程';
  }

  @override
  String get stopFrameNotOnPhone => '這張參考圖還沒下載到手機，連上網路後再試一次。';

  @override
  String get stopSignInToChange => '請先登入才能修改共享行程。';

  @override
  String stopAddedLocalFrames(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '已加入 $count 張參考圖（只存在這支手機）。',
    );
    return '$_temp0';
  }

  @override
  String stopUploadingFrames(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '正在背景上傳 $count 張參考圖到 Google 雲端硬碟。',
    );
    return '$_temp0';
  }

  @override
  String get stopAddedFrameLink => '已在這個站點加入圖片連結。';

  @override
  String get stopAnimeFrame => '動畫參考圖';

  @override
  String get stopFloatFrame => '浮動顯示參考圖';

  @override
  String get stopRemoveFromStop => '從站點移除';

  @override
  String get stopRemovedFrame => '已從站點移除參考圖。';

  @override
  String get stopMarkedVisited => '已在行程中標為去過。';

  @override
  String get stopUnmarkedVisited => '已取消「去過」。';

  @override
  String get stopMarkedVisitedAndAdded => '已在行程中標為去過，也加進你的造訪紀錄。';

  @override
  String get stopRenameTitle => '重新命名這個站點';

  @override
  String stopRenamed(String name) {
    return '已改名為「$name」，景點庫裡的名字不變。';
  }

  @override
  String stopTookOutOfGroup(String name, String group) {
    return '已把「$name」移出「$group」。';
  }

  @override
  String stopMovedToBacklog(String name) {
    return '已把「$name」放回待排。';
  }

  @override
  String stopRemoveTitle(String name) {
    return '移除「$name」？';
  }

  @override
  String get stopRemoveBody => '行程所有成員都會看不到它。你的景點庫不會變動。';

  @override
  String stopRemoveBodyOnDay(String day) {
    return '行程所有成員都會看不到它，也會從$day拿掉。你的景點庫不會變動。';
  }

  @override
  String stopRemoved(String name) {
    return '已移除「$name」。';
  }

  @override
  String stopAddedToDay(String name, String day) {
    return '已把「$name」加到$day。';
  }

  @override
  String stopMovedToDay(String name, String day) {
    return '已把「$name」移到$day。';
  }

  @override
  String get stopLabel => '標籤';

  @override
  String get stopPlan => '安排';

  @override
  String get stopBacklogHint => '還沒排進任何一天，先放在待排。';

  @override
  String stopMinutes(int minutes) {
    return '$minutes 分鐘';
  }

  @override
  String get stopFixed => '固定';

  @override
  String get stopVisitedFooter => '標為去過後，行程所有成員都看得到，也會加進你自己的造訪紀錄。';

  @override
  String get stopFirstOfDay => '當天第一站';

  @override
  String stopAfter(String name) {
    return '接在「$name」之後';
  }

  @override
  String stopAfterWithTravel(String name, int minutes) {
    return '接在「$name」之後 · 路上 $minutes 分鐘';
  }

  @override
  String get stopVisited => '去過';

  @override
  String get stopMarkVisited => '標為去過';

  @override
  String get stopTime => '時間';

  @override
  String get stopAddTime => '加上時間（可不填）';

  @override
  String get stopStarts => '開始';

  @override
  String get stopChangeTime => '改時間';

  @override
  String get stopSetTime => '設定時間';

  @override
  String get stopStay => '停留';

  @override
  String get stopShorter => '少 5 分鐘';

  @override
  String get stopLonger => '多 5 分鐘';

  @override
  String get stopTravelOn => '到下一站';

  @override
  String get stopLessTravel => '移動少 5 分鐘';

  @override
  String get stopMoreTravel => '移動多 5 分鐘';

  @override
  String stopConflict(String time) {
    return '上一站還沒結束（$time）就開始了。';
  }

  @override
  String get stopNotInLibrary => '不在你的景點庫';

  @override
  String get stopNotInLibraryBody =>
      '把這個地點存到景點庫，就能在每趟行程留下自己的筆記、造訪紀錄和相片。不管存不存，行程都會保留自己的一份。';

  @override
  String stopSaveAll(int count) {
    return '全部儲存（$count）';
  }

  @override
  String get stopSaveToMyLibrary => '存到我的景點庫';

  @override
  String get stopInLibrary => '在你的景點庫';

  @override
  String get stopInLibraryBody => '你的筆記、造訪紀錄和相片屬於你的地點，所以每趟行程都看得到。';

  @override
  String get stopOpenMyPlace => '打開我的地點';

  @override
  String get newSpotLinkNoLocation => '這個連結裡沒有位置。請從 Google 地圖分享地點，再貼上那個連結。';

  @override
  String newSpotNothingFound(String query) {
    return '找不到「$query」。試試日文名稱，或貼上 Google 地圖連結。';
  }

  @override
  String get newSpotSearchCredit => '搜尋：Nominatim · 資料 © OpenStreetMap 貢獻者';

  @override
  String get newSpotSearchFailed => '現在無法搜尋，請確認網路後再試一次。';

  @override
  String get newSpotMovedPin => '已移動圖釘。';

  @override
  String newSpotDuplicateTitle(String name) {
    return '「$name」已經在你的景點庫';
  }

  @override
  String newSpotDuplicateOpen(int meters) {
    return '它離這個圖釘 $meters 公尺。要直接打開它，而不是再新增一個嗎？';
  }

  @override
  String newSpotDuplicateUse(int meters) {
    return '它離這個圖釘 $meters 公尺。要把它加進行程，而不是新增地點嗎？';
  }

  @override
  String get newSpotAddNew => '新增一個';

  @override
  String get newSpotOpenIt => '打開它';

  @override
  String get newSpotUseIt => '用這個';

  @override
  String newSpotAddedFromLibrary(String name) {
    return '已從景點庫加入「$name」。';
  }

  @override
  String get newSpotLocationOff => '這台裝置的定位已關閉。';

  @override
  String get newSpotAllowLocation => '請允許存取位置資訊，才能使用你的位置。';

  @override
  String get newSpotNoFix => '找不到你的位置，到空曠處再試一次。';

  @override
  String newSpotLocateFailed(String error) {
    return '找不到你的位置：$error';
  }

  @override
  String get newSpotPlaceNameRequired => '請替地點取個名字。';

  @override
  String get newSpotSpotNameRequired => '請替地點取個名字。';

  @override
  String newSpotAdded(String name) {
    return '已加入「$name」。';
  }

  @override
  String newSpotAddFailed(String error) {
    return '無法加入地點：$error';
  }

  @override
  String newSpotSavedToLibrary(String name) {
    return '已把「$name」存到你的景點庫。';
  }

  @override
  String newSpotSaveFailed(String error) {
    return '無法儲存地點：$error';
  }

  @override
  String get newSpotTitleMove => '移動圖釘';

  @override
  String get newSpotTitleSpot => '新地點';

  @override
  String get newSpotTitlePlace => '新地點';

  @override
  String get newSpotSearchHint => '搜尋地點，或貼上 Google 地圖連結';

  @override
  String get newSpotUseMyLocation => '用我的位置';

  @override
  String newSpotPinAt(String lat, String lng) {
    return '移動地圖，讓圖釘對準地點。圖釘位置：$lat, $lng';
  }

  @override
  String get newSpotName => '名稱';

  @override
  String get newSpotAddressOptional => '地址（可不填）';

  @override
  String get newSpotNotesOptional => '筆記（可不填）';

  @override
  String get newSpotSaveLocation => '儲存位置';

  @override
  String get newSpotAddToTrip => '加進行程';

  @override
  String get newSpotSaveToLibrary => '存到景點庫';

  @override
  String libraryPickerAdded(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '已加入 $count 個站點。',
    );
    return '$_temp0';
  }

  @override
  String libraryPickerAddFailed(String error) {
    return '無法加入站點：$error';
  }

  @override
  String get libraryPickerTitle => '從景點庫加入';

  @override
  String libraryPickerLoadFailed(String error) {
    return '無法載入你的景點庫：$error';
  }

  @override
  String get libraryPickerEmpty =>
      '你的景點庫是空的。存過的地點會出現在這裡，可以加進任何行程。現在可以先從地圖新增地點。';

  @override
  String libraryPickerSearchHint(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '在 $count 個地點中搜尋',
    );
    return '$_temp0';
  }

  @override
  String get libraryPickerAlreadyAgain => '已在行程中，會再加一個站點';

  @override
  String get libraryPickerAlready => '已在行程中';

  @override
  String get libraryPickerSavedPlace => '存過的地點';

  @override
  String get libraryPickerAddTo => '加到：';

  @override
  String get libraryPickerBacklog => '待排';

  @override
  String get libraryPickerPick => '選要加入的地點';

  @override
  String libraryPickerAddStops(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '加入 $count 個站點',
    );
    return '$_temp0';
  }

  @override
  String get framesPackErrorListMissing => '參考圖包已損毀：缺少參考圖清單。';

  @override
  String get framesPackErrorListUnreadable => '參考圖包已損毀：參考圖清單無法讀取。';

  @override
  String get framesPackErrorTripGone => '這個行程已經不存在了。';

  @override
  String get framesPackErrorNotAPack => '這個檔案不是本應用程式匯出的行程參考圖包。';

  @override
  String get framesPackErrorNewerVersion => '這個參考圖包來自較新版本的應用程式，請先更新應用程式再試一次。';

  @override
  String get framesPackErrorInvalid => '這個檔案不是有效的行程參考圖包。';

  @override
  String get framesPackNotOnWebTitle => '網頁版無法使用';

  @override
  String get framesPackShareNotOnWeb =>
      '分享離線參考圖包需要手機或電腦版應用程式，請改用 Google 雲端硬碟同步。';

  @override
  String get framesPackImportNotOnWeb => '匯入離線參考圖包需要手機或電腦版應用程式。';

  @override
  String get framesPackCantPrepare => '無法準備參考圖包';

  @override
  String get framesPackCantRead => '無法讀取這個參考圖包';

  @override
  String get framesPackNoLocalTitle => '沒有只存在本機的參考圖';

  @override
  String framesPackAllLinked(String trip) {
    return '「$trip」的每張參考圖都已經有圖片連結，或不在這台裝置上。';
  }

  @override
  String get framesPackShareLocal => '分享本機參考圖';

  @override
  String framesPackShareBody(String frames, String stops, String size) {
    return '$frames，分布在 $stops，約 $size。\n\n只會包含存在這台裝置上、沒有圖片連結的參考圖。把檔案傳給行程成員，他們就能匯入。';
  }

  @override
  String framesPackFrames(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count 張參考圖',
    );
    return '$_temp0';
  }

  @override
  String framesPackStops(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count 個站點',
    );
    return '$_temp0';
  }

  @override
  String get framesPackExportShare => '匯出並分享';

  @override
  String get framesPackPacking => '正在打包參考圖';

  @override
  String get framesPackExportFailed => '無法匯出參考圖';

  @override
  String get framesPackImportTitle => '要匯入本機參考圖嗎？';

  @override
  String framesPackImportFrom(String trip, String frames, String stops) {
    return '來自「$trip」：$frames，對應 $stops。';
  }

  @override
  String framesPackImportFromDated(
    String date,
    String trip,
    String frames,
    String stops,
  ) {
    return '$date 從「$trip」匯出：$frames，對應 $stops。';
  }

  @override
  String framesPackImportOtherTrip(String trip) {
    return '注意：這個參考圖包是從另一個行程匯出的，只會更新「$trip」中相符的站點。';
  }

  @override
  String get framesPackImportKeeps => '現有的參考圖不會變動，重複的會略過。';

  @override
  String get framesPackImport => '匯入';

  @override
  String framesPackImporting(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '正在背景匯入 $count 張參考圖。',
    );
    return '$_temp0';
  }

  @override
  String get framesPackCannotSyncTitle => '無法同步到行程';

  @override
  String get framesPackCannotSync => '只有共享行程的擁有者和編輯者可以透過 Google 雲端硬碟同步參考圖。';

  @override
  String get framesPackSignInTitle => '需要登入';

  @override
  String get framesPackSignInToSync => '請先用 Google 帳號登入，才能透過 Google 雲端硬碟同步參考圖。';

  @override
  String framesPackAlreadyUploading(String trip) {
    return '已經在上傳「$trip」的參考圖。';
  }

  @override
  String get framesPackAllSyncedTitle => '參考圖都已同步';

  @override
  String get framesPackSyncTitle => '用我的 Google 雲端硬碟同步';

  @override
  String framesPackRelinked(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '有 $count 張參考圖的雲端硬碟連結已失效，會重新上傳。',
    );
    return '$_temp0';
  }

  @override
  String framesPackSyncBody(int count, String trip, String folder) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other:
          '「$trip」的 $count 張本機參考圖會分享給行程成員。不超過 800 px 的小圖如果和這支手機上已有的 Anitabi 場景是同一張圖，就直接使用該 Anitabi 連結。其餘的會上傳到你自己 Google 雲端硬碟「$folder」裡這個行程的資料夾，並設為「知道連結的任何人都能檢視」，讓行程成員可以載入。',
    );
    return '$_temp0';
  }

  @override
  String get framesPackLinkPrivacy =>
      '任何拿到連結的人都能檢視該圖片（拿到資料夾連結則能檢視整個行程資料夾）。本應用程式使用 drive.file 權限，只會存取自己建立的檔案。';

  @override
  String get framesPackLinkPrivacyShort =>
      '任何拿到連結的人都能檢視該圖片（拿到資料夾連結則能檢視整個行程資料夾）。本應用程式使用 drive.file，只會存取自己建立的檔案。';

  @override
  String get framesPackDriveRemovalHint =>
      '這些檔案會留在你的 Google 雲端硬碟，直到你移除為止：可以在行程的「成員」分頁（從 Google 雲端硬碟移除我的參考圖）或「設定」中移除。刪除行程、停止共享或離開行程時也會一併移除。';

  @override
  String get framesPackSyncBackground => '上傳會在背景進行：你可以繼續使用應用程式、切換到其他應用程式或關閉螢幕。';

  @override
  String get framesPackUploadQuality => '上傳畫質';

  @override
  String get framesPackUploadSync => '上傳並同步';

  @override
  String get framesPackDriveConnectFailed => '無法連線到 Google 雲端硬碟';

  @override
  String framesPackUploading(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '正在背景上傳 $count 張參考圖到 Google 雲端硬碟。',
    );
    return '$_temp0';
  }

  @override
  String get framesPackCheckingLinks => '正在檢查分享連結';

  @override
  String framesPackCheckedLinks(int done, int total) {
    return '已檢查 $done／$total 個雲端硬碟連結。檔案已從雲端硬碟消失的參考圖會重新上傳。';
  }

  @override
  String framesPackAlreadyDownloading(String trip) {
    return '已經在下載「$trip」的參考圖。';
  }

  @override
  String framesPackAllOnPhone(String trip) {
    return '「$trip」的參考圖都已經在這支手機上了。';
  }

  @override
  String framesPackDownloading(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '正在背景下載 $count 張參考圖。',
    );
    return '$_temp0';
  }

  @override
  String get framesPackCannotUploadTitle => '無法上傳到行程';

  @override
  String get framesPackCannotUpload => '只有共享行程的擁有者和編輯者可以透過 Google 雲端硬碟上傳參考圖。';

  @override
  String get framesPackSignInToUpload =>
      '請先用 Google 帳號登入，才能把參考圖上傳到 Google 雲端硬碟。';

  @override
  String get framesPackUploadTitle => '透過我的 Google 雲端硬碟上傳';

  @override
  String framesPackUploadBody(String folder) {
    return '選取的相片會上傳到你自己 Google 雲端硬碟「$folder」裡這個行程的資料夾，並設為「知道連結的任何人都能檢視」，讓行程成員可以看到。';
  }

  @override
  String get framesPackChoosePhotos => '選擇相片';

  @override
  String tripMembersLoadFailed(String error) {
    return '無法載入行程成員：$error';
  }

  @override
  String get tripMembersSignedOut => '你已登出。登入後才能同步這個行程、查看成員或離開行程。';

  @override
  String get tripMembersPlanTogether => '一起規劃這趟行程';

  @override
  String get tripMembersPlanTogetherBody =>
      '用連結、QR 碼或 6 碼代碼邀請朋友，由你決定他們可以編輯還是只能檢視。';

  @override
  String get tripMembersInvitePeople => '邀請成員';

  @override
  String get tripMembersSharedWithTrip => '和行程成員共享';

  @override
  String get tripMembersSharedDaysStops => '天數與站點';

  @override
  String get tripMembersSharedTimes => '時間與交通';

  @override
  String get tripMembersSharedTripNotes => '行程筆記';

  @override
  String get tripMembersSharedSpotFacts => '地點資訊';

  @override
  String get tripMembersOnlyYou => '只有你';

  @override
  String get tripMembersPrivateLibrary => '你的景點庫';

  @override
  String get tripMembersPrivateNotes => '我的筆記';

  @override
  String get tripMembersPrivatePhotos => '相片、造訪紀錄與相簿參考圖';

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
  String get tripMembersInvite => '邀請';

  @override
  String get tripMembersStopSharing => '停止共享';

  @override
  String get tripMembersLeaveTrip => '退出行程';

  @override
  String get tripMembersLeaveNote => '你會保留一份離開當下的行程副本，只是不再同步。';

  @override
  String tripMembersStopSharingTitle(String trip) {
    return '要停止共享「$trip」嗎？';
  }

  @override
  String get tripMembersFailStopSharing => '無法停止共享';

  @override
  String get tripMembersGalleryFrames => '自訂相簿參考圖';

  @override
  String get tripMembersGalleryFramesEditor =>
      '相簿參考圖會存在每支手機上，以免產生 Firebase Storage 流量費用。可以透過你自己的 Google 雲端硬碟同步，或離線分享精簡的參考圖檔案。';

  @override
  String get tripMembersGalleryFramesViewer =>
      '相簿參考圖會存在每支手機上。可以匯入其他成員分享的參考圖檔案，或離線分享你自己的本機參考圖。';

  @override
  String tripMembersFramesNotOnDrive(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '這支手機上有 $count 張參考圖還沒上傳到 Google 雲端硬碟。',
    );
    return '$_temp0';
  }

  @override
  String get tripMembersRemoveFromDrive => '從 Google 雲端硬碟移除我的參考圖';

  @override
  String tripMembersDownloadCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '下載 $count 張參考圖供離線使用',
    );
    return '$_temp0';
  }

  @override
  String get tripMembersDownloadFrames => '下載參考圖供離線使用';

  @override
  String get tripMembersImportFrames => '匯入本機參考圖';

  @override
  String tripMembersLeaveTitle(String trip) {
    return '要離開「$trip」嗎？';
  }

  @override
  String get tripMembersLeaveBody => '你會保留一份離開當下的行程副本，只是不再同步。之後要再加入，需要新的邀請。';

  @override
  String get tripMembersLeave => '離開';

  @override
  String get tripMembersFailLeave => '無法離開行程';

  @override
  String tripMembersLeft(String trip) {
    return '你已離開「$trip」，你的副本還在。';
  }

  @override
  String get tripMembersNobodyJoined => '還沒有其他人加入，所以行程會直接變回私人行程。';

  @override
  String tripMembersNameList(String names, String last) {
    return '$names和$last';
  }

  @override
  String get tripMembersNameSeparator => '、';

  @override
  String tripMembersKeepCopyThen(int count, String who) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$who會保留一份當時的行程副本，只是不再同步。',
    );
    return '$_temp0';
  }

  @override
  String tripMembersKeepCopyNow(int count, String who) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$who會保留一份目前的行程副本，只是不再同步。',
    );
    return '$_temp0';
  }

  @override
  String get tripMembersRoleOwner => '擁有者';

  @override
  String get tripMembersRoleEditor => '可編輯';

  @override
  String get tripMembersRoleViewer => '可檢視';

  @override
  String get tripMembersYou => '你';

  @override
  String tripMembersChangeRole(String name) {
    return '變更 $name 的權限';
  }

  @override
  String get tripMembersMakeViewOnly => '改為只能檢視';

  @override
  String get tripMembersAllowEditing => '允許編輯';

  @override
  String get tripMembersMakeOwner => '設為擁有者';

  @override
  String get tripMembersRemoveFromTrip => '從行程移除';

  @override
  String tripMembersFailChangeRole(String name) {
    return '無法變更 $name 的權限';
  }

  @override
  String tripMembersMakeOwnerTitle(String name) {
    return '要把 $name 設為擁有者嗎？';
  }

  @override
  String tripMembersMakeOwnerBody(String name) {
    return '$name 之後就能邀請成員、變更其他人的權限，以及停止共享。你會留在行程中，也還能編輯。';
  }

  @override
  String tripMembersFailMakeOwner(String name) {
    return '無法把 $name 設為擁有者';
  }

  @override
  String tripMembersRemoveTitle(String name) {
    return '要把 $name 從行程移除嗎？';
  }

  @override
  String tripMembersRemoveBody(String name) {
    return '$name 會保留一份目前的行程副本，但不再同步。';
  }

  @override
  String tripMembersFailRemove(String name) {
    return '無法移除 $name';
  }

  @override
  String get tripMembersInvitesLoadFailed => '無法載入你的邀請。';

  @override
  String get tripMembersInvites => '邀請';

  @override
  String tripMembersInviteUntil(String role, String date) {
    return '$role · 到 $date 為止';
  }

  @override
  String get tripMembersFailStopInvite => '無法停用邀請';

  @override
  String get tripMembersStopInvite => '停用';

  @override
  String tripMembersErrorOffline(String failed) {
    return '$failed。你好像離線了，這個動作需要網路連線。';
  }

  @override
  String tripMembersErrorTimeout(String failed) {
    return '$failed。伺服器沒有回應，請檢查網路連線後再試一次。';
  }

  @override
  String tripMembersErrorDenied(String failed) {
    return '$failed。你的帳號在這個行程中沒有權限這麼做。';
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
      other: '$count 個站點',
    );
    return '$_temp0';
  }

  @override
  String get plannerBackupDay => '備案日';

  @override
  String plannerBackupTitled(String title) {
    return '備案 · $title';
  }

  @override
  String get plannerBackup => '備案';

  @override
  String plannerFreeDaysBefore(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '前面空 $count 天',
    );
    return '$_temp0';
  }

  @override
  String get plannerNothingPlannedYet => '還沒有安排';

  @override
  String get plannerAddFromBacklog => '從待排加入';

  @override
  String get plannerRemoveDay => '刪除這一天';

  @override
  String get plannerAddStopsToDay => '加站點到這天';

  @override
  String get plannerAddStopsHint => '先把地點加進來，日期和時間可以之後再說。';

  @override
  String get plannerNothingPlannedForDay => '這天還沒有安排。';

  @override
  String get plannerPinnedDate => '已固定日期';

  @override
  String get plannerPinDay => '把這天固定在某個日期';

  @override
  String get plannerDayOptions => '這天的選項';

  @override
  String get plannerNameDay => '幫這天取名';

  @override
  String get plannerRenameDay => '重新命名這天';

  @override
  String get plannerMoveToBackup => '移到備案日';

  @override
  String get plannerAddToTripAsLast => '加到行程，當最後一天';

  @override
  String get plannerRemoveDayMoveFirst => '刪除這一天（先移走站點）';

  @override
  String get plannerMarkNotVisited => '標成還沒去';

  @override
  String get plannerMarkVisited => '標成去過了';

  @override
  String plannerGroupSummary(int count, int visited) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count 個站點',
    );
    return '$_temp0 · 去過 $visited';
  }

  @override
  String get plannerHideGroupStops => '收起站點';

  @override
  String get plannerShowGroupStops => '展開站點';

  @override
  String plannerMinutes(int minutes) {
    return '$minutes 分鐘';
  }

  @override
  String get plannerMovedStopToBacklogUnnamed => '已把站點移到待排。';

  @override
  String plannerMovedToBacklog(String name) {
    return '已把「$name」移到待排。';
  }

  @override
  String plannerMovedGroupToBacklog(int count, String group) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '已把「$group」（$count 個站點）移到待排。',
    );
    return '$_temp0';
  }

  @override
  String get plannerRemoveDayNotEmpty => '請先移走這天的站點，或放回待排。';

  @override
  String plannerRemovedDay(String day) {
    return '已刪除$day。';
  }

  @override
  String plannerLoadFailed(String error) {
    return '載入不了行程：$error';
  }

  @override
  String get plannerTripDeleted => '這趟行程已刪除。';

  @override
  String plannerSwappedDays(String first, String second) {
    return '已對調$first和$second。';
  }

  @override
  String get plannerBackupDayAdded => '已把備案日加進行程。';

  @override
  String plannerMovedDayToBackup(String day) {
    return '已把$day移到備案日。';
  }

  @override
  String plannerNameDayTitle(String day) {
    return '幫$day取名';
  }

  @override
  String plannerRenameDayTitle(String day) {
    return '重新命名$day';
  }

  @override
  String get plannerDayNameHint => '例如「宇治」或「雨天備案」。留空就會拿掉名字。';

  @override
  String get plannerAddDayShort => '＋ 一天';

  @override
  String get plannerBacklog => '待排';

  @override
  String get plannerPreviousDay => '前一天';

  @override
  String get plannerNextDay => '後一天';

  @override
  String get plannerDropToBacklog => '放到這裡就會移到待排';

  @override
  String plannerAddDayN(int n) {
    return '新增第 $n 天';
  }

  @override
  String get plannerNewDayNoDate => '行程有開始日期後，這天就會有日期。';

  @override
  String plannerNewDayDate(String date) {
    return '會是 $date。';
  }

  @override
  String get plannerAddBackupDay => '新增備案日';

  @override
  String get plannerDropForNewDay => '或把站點拖到這裡，用它開新的一天。';

  @override
  String get plannerAllPlanned => '都排好了';

  @override
  String plannerNotPlannedCount(int count) {
    return '$count 個還沒排';
  }

  @override
  String get plannerBacklogEditHint => '長按站點，拖到某一天。';

  @override
  String get plannerBacklogHint => '這趟行程裡還沒排進某一天的站點。';

  @override
  String get plannerGridEditHint => '長按一天、放到另一天上就能對調。日期留在原位，固定日期的天不會動。';

  @override
  String get plannerDropToAddToTrip => '放下就加進行程';

  @override
  String get plannerBackupDays => '備案日';

  @override
  String get plannerNoBackupDays => '沒有備案日。';

  @override
  String get plannerDropToMakeBackup => '放下就變成備案日';

  @override
  String get plannerPinnedDayStays => '固定日期的天不會移動。要移動的話，請在單日檢視取消固定。';

  @override
  String get plannerNothingPlanned => '沒有安排';

  @override
  String plannerMoreLines(int count) {
    return '還有 $count 個';
  }

  @override
  String get plannerNotOnDay => '還沒排進某一天';

  @override
  String plannerStopNumber(int n) {
    return '第 $n 站';
  }

  @override
  String plannerTimeRangeFixed(String range) {
    return '$range（固定時間）';
  }

  @override
  String get plannerOwnSpot => '你自己加的地點';

  @override
  String plannerSpotFrom(String source) {
    return '來源：$source';
  }

  @override
  String get plannerFactWhen => '時間';

  @override
  String get plannerFactGroup => '群組';

  @override
  String plannerTookOutOfGroup(String name, String group) {
    return '已把「$name」移出「$group」。';
  }

  @override
  String get plannerTakeOutOfGroup => '移出群組';

  @override
  String get plannerFactTime => '時間';

  @override
  String get plannerAddTime => '加上時間（可不填）';

  @override
  String get plannerFactStarts => '開始';

  @override
  String get plannerStartFixed => '固定';

  @override
  String get plannerStartOfDay => '一天的開始';

  @override
  String get plannerStartAfterPrevious => '接在前一站之後';

  @override
  String get plannerChangeTime => '更改';

  @override
  String get plannerSetTime => '設定時間';

  @override
  String get plannerClearFixedTime => '取消固定時間';

  @override
  String plannerStartsTooEarly(String time) {
    return '前一站還沒結束（$time）就開始了。';
  }

  @override
  String get plannerFactStay => '停留';

  @override
  String get plannerStayShorter => '少 5 分鐘';

  @override
  String get plannerStayLonger => '多 5 分鐘';

  @override
  String get plannerFactTravel => '移動';

  @override
  String get plannerTravelLess => '移動少 5 分鐘';

  @override
  String get plannerTravelMore => '移動多 5 分鐘';

  @override
  String plannerTravelToNext(int minutes) {
    return '到下一站 $minutes 分鐘';
  }

  @override
  String get plannerFactTripNote => '行程筆記';

  @override
  String get plannerFactAddress => '地址';

  @override
  String get plannerFactAbout => '介紹';

  @override
  String get plannerFactGettingThere => '交通';

  @override
  String get plannerFactHours => '營業時間';

  @override
  String get plannerOpenStopPage => '打開站點頁面';

  @override
  String get plannerMoveToBacklog => '移到待排';

  @override
  String get plannerRemoveFromTrip => '從行程移除';

  @override
  String get plannerMovesWithGroup => '它會跟著群組一起移動。要單獨移動，請先移出群組。';

  @override
  String get plannerAddToDay => '加到某一天';

  @override
  String get plannerMoveToAnotherDay => '移到別天';

  @override
  String plannerMovedToDay(String name, String day) {
    return '已把「$name」移到$day。';
  }

  @override
  String plannerRemoveStopTitle(String name) {
    return '移除「$name」？';
  }

  @override
  String get plannerRemoveStopBody => '行程中的所有人都會看不到它。你的景點庫不受影響。';

  @override
  String plannerRemoveStopBodyOnDay(String day) {
    return '行程中的所有人都會看不到它，也會從$day拿掉。你的景點庫不受影響。';
  }

  @override
  String plannerRemovedStop(String name) {
    return '已移除「$name」。';
  }

  @override
  String get plannerStartTime => '開始時間';

  @override
  String plannerPinPickBetween(String from, String to) {
    return '請選 $from 到 $to 之間的日期。';
  }

  @override
  String plannerPinPickFrom(String date) {
    return '請選 $date 或之後的日期。';
  }

  @override
  String plannerPinPickUntil(String date) {
    return '請選 $date 或之前的日期。';
  }

  @override
  String get plannerPinPickAny => '任何日期都可以。';

  @override
  String plannerPinNextPinned(String day, String date) {
    return '$day固定在 $date，中間的每一天都需要有自己的日期。';
  }

  @override
  String plannerPinPickerHelp(String day) {
    return '把$day固定在';
  }

  @override
  String plannerDayPinned(String day, String date) {
    return '$day已固定在 $date。';
  }

  @override
  String plannerChangePinTitle(String day) {
    return '更改$day的日期';
  }

  @override
  String plannerPinTitle(String day) {
    return '把$day固定在某個日期';
  }

  @override
  String get plannerPinExplain => '固定日期的天會保留日期、不會移動，適合活動或預約。之後的天會從那個日期接著排。';

  @override
  String get plannerPinRangeEmpty => '這天現在沒辦法固定。';

  @override
  String plannerDayUnpinned(String day) {
    return '$day已取消固定。';
  }

  @override
  String get plannerUnpin => '取消固定';

  @override
  String get plannerPickDate => '選日期';

  @override
  String plannerAddToDayTitle(String day) {
    return '加到$day';
  }

  @override
  String get plannerBacklogEmpty => '這趟行程的站點都排好了。可以從景點庫加地點，或在地圖上選新地點。';

  @override
  String get plannerErrorNegativeStay => '停留時間不能是負的。';

  @override
  String get plannerErrorNegativeTime => '時間不能是負的。';

  @override
  String get plannerErrorNegativeTravel => '移動時間不能是負的。';

  @override
  String get plannerErrorPinnedDay => '固定日期的天不會移動，請先取消固定。';

  @override
  String get homeFloatFrameTooltip => '在其他應用程式上懸浮顯示參考圖';

  @override
  String homeLoadTripsFailed(String error) {
    return '無法載入行程：$error';
  }

  @override
  String homeLoadTripFailed(String error) {
    return '無法載入這趟行程：$error';
  }

  @override
  String homeTodayHeader(String date) {
    return '今天 · $date';
  }

  @override
  String homeDayOfTotal(int day, int total) {
    return '第 $day 天／共 $total 天';
  }

  @override
  String homeVisitedCount(int done, int total) {
    return '已造訪 $done／$total';
  }

  @override
  String get homeNoDayToday => '這趟行程今天沒有排定日程。';

  @override
  String homeNothingPlannedDay(int day) {
    return '第 $day 天尚未安排行程。';
  }

  @override
  String get homeShootWithoutPlan => '沒有排行程也可以直接拍攝。';

  @override
  String get homeOpenPlan => '開啟行程表';

  @override
  String get homePlanThisDay => '規劃這一天';

  @override
  String get homeOpenMap => '開啟地圖';

  @override
  String get homeEveryStopDone => '今天的景點已全部完成。';

  @override
  String homeStopDoneSnack(String name) {
    return '已完成「$name」';
  }

  @override
  String homeNextStopTag(int number) {
    return '$number · 下一站';
  }

  @override
  String get homeTakePhoto => '拍照';

  @override
  String get homeMarkDone => '標記完成';

  @override
  String get homeNextTripNoDates => '下一趟行程 · 尚未設定日期';

  @override
  String get homeRecentTripYesterday => '近期行程 · 昨天';

  @override
  String homeRecentTripDaysAgo(int days) {
    return '近期行程 · $days 天前';
  }

  @override
  String get homeNextTripTomorrow => '下一趟行程 · 明天';

  @override
  String homeNextTripInDays(int days) {
    return '下一趟行程 · $days 天後';
  }

  @override
  String homeTripDayStopSummary(int days, int stops) {
    return '$days 天 · $stops 個景點';
  }

  @override
  String homeSingleDay(int day) {
    return '第 $day 天';
  }

  @override
  String homeDayRange(int start, int end) {
    return '第 $start–$end 天';
  }

  @override
  String homeDaysNotPlanned(String days) {
    return '$days 尚未規劃';
  }

  @override
  String get homeViewTrip => '檢視行程';

  @override
  String get homeContinuePlanning => '繼續規劃';

  @override
  String get homePlanPilgrimageTitle => '規劃聖地巡禮';

  @override
  String get homePlanPilgrimageBody => '把動畫景點收進你的景點庫，再逐日安排行程。';

  @override
  String get homePlanTripButton => '建立行程';

  @override
  String get homeImportAnitabi => '從 Anitabi 匯入';

  @override
  String homePhotosToEditCount(int count) {
    return '$count 張相片待編輯';
  }

  @override
  String get homePhotosToEditSubtitle => '於現場直接保留的原圖';

  @override
  String get homeNearYouTitle => '附近景點';

  @override
  String get homeNearShowPlaces => '顯示附近的景點庫地點';

  @override
  String get homeNearNoLocation => '無法取得你的目前位置。';

  @override
  String get homeNearTryAgain => '重試';

  @override
  String get homeNearEmpty => '3 公里內沒有景點庫中的地點。';

  @override
  String get homeNearTakePhotoTooltip => '在這裡拍照';

  @override
  String get photosDayToday => '今天';

  @override
  String get photosDayYesterday => '昨天';

  @override
  String get photosSemanticFallback => '一張相片';

  @override
  String get photosSemanticEdited => '已編輯';

  @override
  String get photosSemanticToEdit => '待編輯';

  @override
  String get photoTitleFallback => '相片';

  @override
  String photoLoadFailed(String error) {
    return '無法載入這張相片：$error';
  }

  @override
  String get photoDeleted => '這張相片已被刪除。';

  @override
  String get photoPanelEdited => '已編輯';

  @override
  String get photoPanelYourShot => '你的拍攝';

  @override
  String get photoPanelFrame => '參考圖';

  @override
  String get photoDetailKeptAsIs => '保留原圖';

  @override
  String get photoOpenPlace => '開啟景點頁';

  @override
  String get photoEdit => '編輯';

  @override
  String get authTagline => '探索世界，從這裡開啟你的完美旅程。';

  @override
  String get authSignInWithGoogle => '使用 Google 登入';

  @override
  String get authWaitingBrowserSignIn => '正在等待瀏覽器完成登入…';

  @override
  String get authSigningInDots => '正在登入…';

  @override
  String get authCancelling => '正在取消…';

  @override
  String get authCancelSignIn => '取消登入';

  @override
  String get authDesktopPreviewNotice => '桌面版雲端同步目前為預覽功能。不登入也能離線使用所有規劃與地圖功能。';

  @override
  String get authSignInTimedOut => '登入逾時，請再試一次。';

  @override
  String authSignInFailed(String error) {
    return '登入失敗：$error';
  }

  @override
  String get sharingRoleOwner => '擁有者';

  @override
  String get sharingRoleCanEdit => '可編輯';

  @override
  String get sharingRoleCanView => '僅檢視';

  @override
  String get sharingActionCreateInvite => '建立邀請';

  @override
  String get sharingActionStopInvite => '停用邀請';

  @override
  String sharingErrorOffline(String doing) {
    return '無法$doing。目前似乎處於離線狀態，這項操作需要網路連線。';
  }

  @override
  String sharingErrorTimeout(String doing) {
    return '無法$doing。伺服器沒有回應，請檢查網路連線後再試一次。';
  }

  @override
  String sharingErrorPermissionDenied(String doing) {
    return '無法$doing。你的帳號沒有權限在這趟行程中執行此操作。';
  }

  @override
  String sharingErrorGeneric(String doing, String error) {
    return '無法$doing：$error';
  }

  @override
  String sharingInviteShareMessage(
    String tripTitle,
    String link,
    String code,
    String expires,
  ) {
    return '在 Trip Planner 加入「$tripTitle」：$link\n或在 App 中輸入代碼 $code。有效期限至 $expires。';
  }

  @override
  String get sharingSignedOutNotice => '你已登出。請登入以同步這趟行程、查看成員，或退出行程。';

  @override
  String get sharingTryAgain => '再試一次';

  @override
  String get sharingNoDatesYet => '尚未設定日期';

  @override
  String sharingFromDate(String date) {
    return '從 $date 起';
  }

  @override
  String sharingStopCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count 個停留點',
      zero: '尚無停留點',
    );
    return '$_temp0';
  }

  @override
  String get webJoinInAppTitle => '請在 Chrome 或 Safari 中開啟';

  @override
  String get webJoinInAppBody =>
      'Google 不允許在 App 內建瀏覽器（如 LINE 或 Instagram）中登入。請複製連結並在瀏覽器中開啟。';

  @override
  String get webJoinCopyLink => '複製連結';

  @override
  String get webJoinAndroidTitle => '已安裝 Android 版 App？';

  @override
  String get webJoinAndroidBody => '改在 App 中加入。如果尚未安裝，這會開啟下載頁面。';

  @override
  String get webJoinOpenInApp => '在 App 中開啟';

  @override
  String get webJoinGetApk => '下載 APK';

  @override
  String get webJoinLinkCopied => '已複製連結。請貼到 Chrome 或 Safari 中開啟。';

  @override
  String inviteSheetTitle(String tripTitle) {
    return '邀請加入「$tripTitle」';
  }

  @override
  String get inviteSheetRolePrompt => '對方可以做什麼？';

  @override
  String get inviteSheetRoleEdit => '編輯';

  @override
  String get inviteSheetRoleEditSubtitle => '新增、移動與移除停留點，以及修改時間與行程筆記。';

  @override
  String get inviteSheetRoleViewOnly => '僅檢視';

  @override
  String get inviteSheetRoleViewOnlySubtitle => '即時查看行程更新，但無法編輯。';

  @override
  String get inviteSheetFirstInviteNote =>
      '這是這趟行程的第一個邀請，因此它的天數、停留點與行程筆記現在會上傳至雲端。你的地點庫、個人筆記、照片與圖庫參考圖仍只保留在這支手機上（如需分享自訂參考圖，請在「成員」分頁使用「分享本機參考圖」）。';

  @override
  String get inviteSheetCreateButton => '建立邀請';

  @override
  String get inviteSheetExpiryHint => '邀請有效期限為 7 天，任何持有連結或代碼的人都可使用。你可以隨時停用。';

  @override
  String inviteSheetWorksUntil(String date) {
    return '有效至 $date';
  }

  @override
  String get inviteSheetCodeLabel => '代碼';

  @override
  String get inviteSheetCopyCodeTooltip => '複製代碼';

  @override
  String get inviteSheetQrSemantics => '邀請連結的 QR Code';

  @override
  String get inviteSheetQrHint => '用手機相機掃描即可開啟邀請。';

  @override
  String get inviteSheetCopyLinkTooltip => '複製連結';

  @override
  String get inviteSheetShareButton => '分享邀請';

  @override
  String get inviteSheetStopButton => '停用此邀請';

  @override
  String get inviteSheetSignInTitle => '登入即可邀請夥伴';

  @override
  String get inviteSheetSignInBody =>
      '共用行程會連結至你的 Google 帳號，讓其他人知道是誰邀請他們。登入後會直接回到這趟行程。';

  @override
  String inviteSheetShareSubject(String tripTitle) {
    return '加入 $tripTitle';
  }

  @override
  String get joinTripTitle => '加入行程';

  @override
  String get joinTripInviteTitle => '邀請';

  @override
  String get joinTripFallbackTrip => '這趟行程';

  @override
  String get joinTripFallbackInviter => '邀請你的人';

  @override
  String get joinTripEnterAnotherCode => '輸入其他代碼';

  @override
  String joinTripJoiningTitle(String tripTitle) {
    return '正在加入 $tripTitle';
  }

  @override
  String get joinTripJoiningSubtitle => '正在取得天數與停留點…';

  @override
  String joinTripJoinedTitle(String tripTitle) {
    return '已加入 $tripTitle';
  }

  @override
  String get joinTripJoinedSlowSubtitle => '天數與停留點下載完成後，就會顯示在「我的行程」中。';

  @override
  String get joinTripGoToMyTrips => '前往我的行程';

  @override
  String get joinTripFinding => '正在尋找行程…';

  @override
  String get joinTripCheckingMembership => '正在確認你是否已加入…';

  @override
  String get joinTripOfflineTitle => '你目前離線';

  @override
  String get joinTripOfflineBody => '尋找並加入行程需要網路連線。加入後就能離線使用。';

  @override
  String get joinTripAlreadyInTitle => '你已在這趟行程中';

  @override
  String joinTripAlreadyInBody(String tripTitle) {
    return '「$tripTitle」已在你的行程中。';
  }

  @override
  String get joinTripOpenTrip => '開啟行程';

  @override
  String get joinTripExpiredTitle => '此邀請已過期';

  @override
  String joinTripExpiredBody(String inviter) {
    return '邀請有效期限為 7 天，請向 $inviter 索取新的邀請。';
  }

  @override
  String get joinTripStoppedTitle => '此邀請已停用';

  @override
  String joinTripStoppedBody(String inviter) {
    return '行程中的成員停用了這份邀請。如果仍想加入，請向 $inviter 索取新的邀請。';
  }

  @override
  String get joinTripNotFoundTitle => '找不到此邀請';

  @override
  String get joinTripNotFoundBody => '連結可能不完整。請索取新的連結，或直接輸入代碼。';

  @override
  String get joinTripEnterCode => '輸入代碼';

  @override
  String get joinTripLoadFailedTitle => '無法載入此邀請';

  @override
  String get joinTripJoinFailedTitle => '無法加入行程';

  @override
  String get joinTripLoadErrorBody => '過程中發生錯誤，請稍後再試一次。';

  @override
  String joinTripSignInTitle(String tripTitle) {
    return '登入即可加入 $tripTitle';
  }

  @override
  String get joinTripSignInBody =>
      '共用行程會連結至你的 Google 帳號，讓其他人知道是誰加入了。登入後會直接回到這份邀請。';

  @override
  String get joinTripSigningIn => '正在登入…';

  @override
  String get joinTripCodeNotFoundError => '沒有符合此代碼或連結的邀請，請檢查後再試一次。';

  @override
  String get joinTripLookupFailedError => '無法查詢，請稍後再試一次。';

  @override
  String get joinTripEnterCodePrompt => '請輸入邀請中的代碼。';

  @override
  String get joinTripCodeLabel => '邀請代碼';

  @override
  String get joinTripCodeHelper => '共 6 碼英數字。代碼不包含 0、O、1 與 I，避免混淆。';

  @override
  String get joinTripFindButton => '尋找行程';

  @override
  String get joinTripOrDivider => '或';

  @override
  String get joinTripPasteLink => '貼上邀請連結';

  @override
  String get joinTripQrHint => '有 QR Code 嗎？用手機相機掃描即可在這裡開啟邀請。';

  @override
  String joinTripInvitedToEdit(String inviter) {
    return '$inviter 邀請你共同編輯';
  }

  @override
  String joinTripInvitedToView(String inviter) {
    return '$inviter 邀請你檢視行程';
  }

  @override
  String joinTripWorksUntil(String date) {
    return '邀請有效期限至 $date';
  }

  @override
  String get joinTripPermEdit => '你可以新增、移動與移除停留點，並修改時間與行程筆記。';

  @override
  String get joinTripPermView => '你可以即時查看行程更新，但無法編輯。';

  @override
  String get joinTripPermSync => '變更會即時同步給行程中的所有人。';

  @override
  String get joinTripPermPrivate => '你的地點庫、個人筆記與照片仍保持私密。';

  @override
  String get joinTripJoinButton => '加入行程';

  @override
  String get joinTripNotNow => '暫不加入';

  @override
  String get joinTripClipboardEmpty => '剪貼簿中沒有邀請連結或代碼。';

  @override
  String get photosToEditTitle => '待編輯照片';

  @override
  String get photosToEditIntro => '這些是現場原樣留存的照片。可以在這裡編輯，或直接保留原樣。';

  @override
  String photosToEditSelectedCount(int count) {
    return '已選取 $count 張';
  }

  @override
  String photosToEditKeepAction(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '保留原樣',
    );
    return '$_temp0';
  }

  @override
  String get photosToEditKeepOneTooltip => '保留原樣';

  @override
  String photosToEditKeptSnackbar(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '已將 $count 張照片保留原樣。',
      one: '已保留原樣。',
    );
    return '$_temp0';
  }

  @override
  String get photosToEditUndo => '復原';

  @override
  String get photosToEditToday => '今天';

  @override
  String get photosToEditYesterday => '昨天';

  @override
  String get photosToEditFallbackTitle => '一張照片';

  @override
  String get photosToEditWithFrame => '附參考圖';

  @override
  String get photosToEditEmptyTitle => '沒有待編輯的照片';

  @override
  String get photosToEditEmptyBody => '在現場留存的照片會先放在這裡，直到你編輯完成或選擇保留原樣。';

  @override
  String get shootHereTitle => '在這裡拍攝';

  @override
  String get shootHereRefreshTooltip => '重新定位';

  @override
  String get shootHereWithoutPlace => '不指定地點直接拍攝';

  @override
  String get shootHereAnotherPlace => '其他地點的參考圖';

  @override
  String get shootHereFromGallery => '從相簿選擇參考圖';

  @override
  String get shootHereNoReference => '不使用參考圖';

  @override
  String get shootHereLocating => '正在定位你的位置…';

  @override
  String get shootHereLookingNearby => '正在尋找附近地點…';

  @override
  String shootHereLoadFailed(String error) {
    return '無法查詢附近地點：$error';
  }

  @override
  String shootHereRoughAccuracy(int meters) {
    return '目前定位精度較粗略（±$meters 公尺），可能會有遺漏的地點。';
  }

  @override
  String shootHereWithRoughAccuracy(String message, String rough) {
    return '$message$rough';
  }

  @override
  String shootHereNothingOnTrip(String radius) {
    return '$radius 內沒有行程或景點庫中的地點。';
  }

  @override
  String shootHereNothingSaved(String radius) {
    return '$radius 內沒有已儲存的地點。';
  }

  @override
  String shootHereOpeningCamera(String name) {
    return '正在為「$name」開啟相機…';
  }

  @override
  String shootHereNoneTodayStops(String radius) {
    return '$radius 內沒有今天的行程停留點。';
  }

  @override
  String shootHereTodayStopsCount(int count, String radius) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$radius 內有 $count 個今天的停留點，依距離由近到遠排列。',
      one: '$radius 內有 1 個今天的停留點。',
    );
    return '$_temp0';
  }

  @override
  String shootHerePlacesCount(int count, String radius) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$radius 內有 $count 個地點，依距離由近到遠排列。',
      one: '$radius 內有 1 個地點。',
    );
    return '$_temp0';
  }

  @override
  String get shootHereNotThisPlace => '不是這個地點';

  @override
  String shootHereOtherPlacesNearby(int count) {
    return '附近的其他地點（$count）';
  }

  @override
  String get shootHereInTrip => '行程中';

  @override
  String shootHereDayNumber(int day) {
    return '第 $day 天';
  }

  @override
  String get shootHereLocationOff => '定位服務已關閉，無法尋找你周圍的地點。你仍可使用下方方式拍攝。';

  @override
  String get shootHereLocationDenied => '允許存取位置以查看你周圍的地點。你仍可使用下方方式拍攝。';

  @override
  String get shootHereLocationDeniedForever =>
      'Trip Planner 的位置權限已關閉。請在應用程式設定中開啟以查看附近地點，或直接使用下方方式拍攝。';

  @override
  String get shootHereNoFix => '無法取得目前位置，請到空曠處再試一次。';

  @override
  String get shootHereAllow => '允許';

  @override
  String get shootHereNoFrameYet => '尚無參考圖';

  @override
  String get cameraOpenSettings => '開啟設定';

  @override
  String get cameraTryAgain => '再試一次';

  @override
  String get captureFramesFromWhichPlace => '要使用哪個地點的參考圖？';

  @override
  String get captureSavePhotoTo => '將照片儲存到';

  @override
  String get captureSearchPlacesHint => '搜尋地點、作品、標籤';

  @override
  String get captureNoPlace => '不指定地點';

  @override
  String get captureNoPlaceSubtitle => '僅儲存到手機相簿';

  @override
  String get captureNewPlace => '新增地點';

  @override
  String get captureNewPlaceSubtitle => '先加入景點庫，再將照片儲存在該地點';

  @override
  String get captureLibraryEmpty => '你的景點庫還沒有地點。';

  @override
  String captureNoPlaceMatch(String query) {
    return '找不到符合「$query」的地點。';
  }

  @override
  String get capturePlacesOnTodaysTrip => '今天的行程';

  @override
  String get capturePlacesAll => '所有地點';

  @override
  String captureFrameCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count 張參考圖',
    );
    return '$_temp0';
  }

  @override
  String get captureNoFramesForPlace => '這個地點還沒有動漫參考圖，請先到地點頁面新增。';

  @override
  String get captureWhichFrame => '要使用哪張參考圖？';

  @override
  String get captureAnimeFrameFallback => '動漫參考圖';

  @override
  String get captureFrameFileMissing => '這支手機上找不到該參考圖檔案。';

  @override
  String get cameraFloatShown =>
      '參考圖已懸浮在其他 App 上方，現在可切換到相機拍攝。點兩下可縮成小圓點；點一下顯示 ✕ 即可關閉。';

  @override
  String get cameraFloatFailed => '無法顯示懸浮參考圖。';

  @override
  String cameraPickImageFailed(String error) {
    return '無法選取圖片：$error';
  }

  @override
  String get cameraFrameNotOnPhone => '這張參考圖尚未下載到手機上，請在連網後再試一次。';

  @override
  String get cameraRefIntroCamera =>
      '參考圖會以可拖曳與縮放的小視窗懸浮在相機上方。點一下可調透明度，點兩下可縮成小圓點。';

  @override
  String get cameraRefIntroFloat =>
      '在關閉之前，參考圖會一直懸浮在所有 App 上方，讓你用自己的相機盡情拍攝。點兩下可縮成小圓點。';

  @override
  String get cameraRefThisPlaceFrames => '此地點的動漫參考圖';

  @override
  String get cameraRefAPlaceFrames => '景點庫中的動漫參考圖';

  @override
  String get cameraRefPickFromGallery => '從相簿選擇參考圖';

  @override
  String get cameraRefNoRefSubtitle => '直接開啟相機，之後也能在編輯器中補選參考圖。';

  @override
  String get cameraOverlayTitleFloat => '要將參考圖懸浮在其他 App 上方嗎？';

  @override
  String get cameraOverlayTitleCamera => '要將參考圖懸浮在相機上方嗎？';

  @override
  String get cameraOverlayBodyFloat =>
      '請為 Trip Planner 開啟「顯示在其他應用程式上層」權限後再試一次。';

  @override
  String get cameraOverlayBodyCamera =>
      '請為 Trip Planner 開啟「顯示在其他應用程式上層」權限後，再重新開啟相機。';

  @override
  String get cameraOverlayRestrictedNote =>
      '若 Android 提示設定受限（「應用程式存取遭到拒絕」）：請開啟「應用程式資訊」，點選右上角 ⋮ 選擇「允許受限制的設定」，再回來開啟權限。從下載檔安裝的 App 都會需要這個步驟。';

  @override
  String get cameraOverlayWithoutNote => '不開啟也能拍攝——拍完任意張數後按返回，就能對照參考圖挑選要保留的照片。';

  @override
  String get cameraOverlayShootWithout => '不懸浮直接拍攝';

  @override
  String get cameraOverlayAppInfo => '應用程式資訊';

  @override
  String cameraUnavailable(String error) {
    return '無法使用相機：$error';
  }

  @override
  String get shotPlanFallbackIt => '此地點';

  @override
  String get shotPlanFallbackThisPlace => '這個地點';

  @override
  String shotPlanMarkedDone(String name) {
    return '已將「$name」標記為完成。';
  }

  @override
  String shotPlanMarkedNotDone(String name) {
    return '已將「$name」改回未完成。';
  }

  @override
  String shotPlanAddedToDay(String name, int day) {
    return '已將「$name」加入第 $day 天。';
  }

  @override
  String shotPlanAddedToDayDone(String name, int day) {
    return '已將「$name」加入第 $day 天並標記完成。';
  }

  @override
  String shotPlanUpdateFailed(String tripTitle, String error) {
    return '無法更新「$tripTitle」：$error';
  }

  @override
  String shotPlanProgress(int shot, int total) {
    String _temp0 = intl.Intl.pluralLogic(
      total,
      locale: localeName,
      other: '已拍 $shot / $total 張參考圖',
    );
    return '$_temp0';
  }

  @override
  String shotPlanPlannedForDay(int day) {
    return '排定於第 $day 天';
  }

  @override
  String shotPlanMarkDone(String name) {
    return '將「$name」標記為完成';
  }

  @override
  String shotPlanAddToDay(String name, int day) {
    return '將「$name」加入第 $day 天';
  }

  @override
  String get shotPlanNotInTrip => '尚未加入此行程';

  @override
  String get shotPlanNotOnDay => '尚未安排到某一天';

  @override
  String get shotPlanMarkItDone => '同時標記為完成';

  @override
  String shotSeriesPartialSave(int saved, int total) {
    return '僅儲存了 $saved / $total 張，請再試一次。';
  }

  @override
  String shotSeriesPartialSaveError(int saved, int total, String error) {
    return '僅儲存了 $saved / $total 張：$error。請再試一次。';
  }

  @override
  String get shotSeriesFallbackPlace => '該地點';

  @override
  String shotSeriesSavedGallery(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '已將 $count 張照片儲存到相簿。',
      one: '已將照片儲存到相簿。',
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
      other: '已將 $count 張照片儲存到「$placeName」，但無法儲存至相簿：$error',
      one: '已將照片儲存到「$placeName」，但無法儲存至相簿：$error',
    );
    return '$_temp0';
  }

  @override
  String shotSeriesSavedPlace(int count, String placeName) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '已將 $count 張照片儲存到「$placeName」。',
      one: '已將照片儲存到「$placeName」。',
    );
    return '$_temp0';
  }

  @override
  String shotSeriesSavedPlaceAndGallery(int count, String placeName) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '已將 $count 張照片儲存到「$placeName」與相簿。',
      one: '已將照片儲存到「$placeName」與相簿。',
    );
    return '$_temp0';
  }

  @override
  String shotSeriesDiscardTitle(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '要捨棄這 $count 張照片嗎？',
      one: '要捨棄這張照片嗎？',
    );
    return '$_temp0';
  }

  @override
  String get shotSeriesDiscardBody => '在挑選前照片只暫存在這裡，捨棄將會刪除它們。';

  @override
  String get shotSeriesDiscardButton => '捨棄';

  @override
  String shotSeriesFrameOf(int index, int total) {
    return '第 $index / $total 張參考圖';
  }

  @override
  String get shotSeriesFrameSingle => '參考圖';

  @override
  String get shotSeriesTitleFallback => '拍攝成果';

  @override
  String shotSeriesShotCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count 張照片',
    );
    return '$_temp0';
  }

  @override
  String get shotSeriesOpeningCamera => '正在開啟相機…';

  @override
  String shotSeriesReopeningCamera(String countLabel) {
    return '$countLabel · 正在重新開啟相機…';
  }

  @override
  String shotSeriesTapToKeep(String countLabel) {
    return '$countLabel · 點選要保留的照片';
  }

  @override
  String shotSeriesShotOf(int index, int total) {
    return '第 $index / $total 張';
  }

  @override
  String get shotSeriesTakeMore => '再拍一張';

  @override
  String get shotSeriesPickToKeep => '選擇要保留的照片';

  @override
  String shotSeriesKeepCount(int count) {
    return '保留 $count 張';
  }

  @override
  String get shotSeriesKept => '已選取保留';

  @override
  String get shotSeriesNotKept => '未選取';

  @override
  String get cameraDesktopUnsupported => '動漫相機僅支援手機與網頁瀏覽器。';

  @override
  String get cameraNotFound => '找不到相機。';

  @override
  String cameraError(String error) {
    return '相機錯誤：$error';
  }

  @override
  String cameraCaptureFailed(String error) {
    return '拍攝失敗：$error';
  }

  @override
  String cameraScreenCropFailed(String error) {
    return '滿版裁切失敗，改用原圖：$error';
  }

  @override
  String cameraFlashUnavailable(String error) {
    return '無法使用閃光燈：$error';
  }

  @override
  String cameraZoomUnavailable(String error) {
    return '無法縮放：$error';
  }

  @override
  String get cameraUseBrowserPicker => '改用瀏覽器相機／選取照片';

  @override
  String get cameraGoBack => '返回';

  @override
  String cameraPickerFailed(String error) {
    return '無法開啟照片選擇器：$error';
  }

  @override
  String get cameraRefLoadFailed => '無法載入參考圖';

  @override
  String get cameraFrameModeNative => '原比例';

  @override
  String get cameraFrameModeFill => '滿版';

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

  @override
  String get cutoutTitle => '人物去背';

  @override
  String get cutoutWebUnavailable =>
      '裝置端 AI 人物去背功能需在 Android、iOS 或桌面版 App 中使用。';

  @override
  String get cutoutUseAction => '使用去背圖';

  @override
  String get cutoutReadyHint => '可先框選目標範圍，再點選「開始去背」。';

  @override
  String get cutoutModelReadyHint => '模型已就緒。可先框選目標範圍，再點選「開始去背」。';

  @override
  String cutoutDownloadFailed(String error) {
    return '下載失敗：$error\n請檢查網路連線，或改用 ML Kit 引擎（無需下載模型）。';
  }

  @override
  String get cutoutRunningIsnet => '正在執行 isnet-anime 去背…';

  @override
  String get cutoutDoneHint => '完成——可微調邊緣，或用新增／擦除筆刷修補細節。';

  @override
  String cutoutFailed(String error) {
    return '去背失敗：$error';
  }

  @override
  String get cutoutDownloadingModel => '正在下載 AI 模型…';

  @override
  String cutoutDownloadingModelProgress(int percent) {
    return '正在下載 AI 模型… $percent%';
  }

  @override
  String get cutoutDownloadModelButton => '下載 AI 模型（約 176 MB）';

  @override
  String get cutoutDownloadModelNote => 'isnet 引擎僅需下載一次；也可改用 ML Kit 引擎（免下載）。';

  @override
  String get cutoutAction => '開始去背';

  @override
  String get cutoutToolBox => '框選';

  @override
  String get cutoutToolAdd => '新增';

  @override
  String get cutoutToolErase => '擦除';

  @override
  String get cutoutClearBox => '清除選框';

  @override
  String get cutoutClearBrush => '清除筆刷';

  @override
  String get cutoutEdgeRefine => '修毛邊';

  @override
  String get cutoutGuidedFilter => '導向濾波（貼合邊緣）';

  @override
  String get cutoutKeepMore => '多保留';

  @override
  String get cutoutFillHoles => '填補空洞';

  @override
  String get cutoutFeather => '羽化';

  @override
  String get cutoutMlkitSegmentingSelection => '正在分析框選範圍…';

  @override
  String get cutoutMlkitSegmentingWhole => '正在分析整張圖片…';

  @override
  String get cutoutMlkitNoSubjects => '未偵測到主體——請縮小框選範圍再試。';

  @override
  String cutoutMlkitSubjectsFound(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '偵測到 $count 個主體——請點選下方項目。',
    );
    return '$_temp0';
  }

  @override
  String get cutoutMlkitModelDownloading =>
      'Google ML Kit 正在背景下載去背模型——請稍候幾秒後重試。';

  @override
  String cutoutMlkitFailed(String error) {
    return '去背失敗：$error';
  }

  @override
  String get cutoutErode => '內縮';

  @override
  String get driveQualityIntro => '適用於你透過 Google 雲端硬碟分享到行程的參考圖，行程成員會看到此畫質的圖片。';

  @override
  String get driveQualityOriginalLabel => '原始畫質';

  @override
  String get driveQualityOriginalDetail =>
      '最高畫質。長邊 1920 px 以內的圖片原檔上傳，超過則縮放至 1920 px。';

  @override
  String get driveQualitySmallerLabel => '精簡';

  @override
  String get driveQualitySmallerDetail =>
      '1280 px 高畫質 JPEG。Full HD 參考圖約可節省 30% 流量。';

  @override
  String get driveQualitySmallestLabel => '最小';

  @override
  String get driveQualitySmallestDetail =>
      '1280 px JPEG。Full HD 參考圖約可節省一半流量；純色區塊可能略帶 JPEG 壓縮雜訊。';

  @override
  String get driveRemoveTripTitle => '要從 Google 雲端硬碟移除我的參考圖嗎？';

  @override
  String driveRemoveTripBody(String tripTitle) {
    return '你為「$tripTitle」分享的參考圖將從 Google 雲端硬碟永久刪除，原本的連結也會失效。\n\n其他成員若未事先離線下載，將無法再檢視這些參考圖。你手機上的本機副本仍會保留，之後隨時可再用「透過我的 Google 雲端硬碟同步」重新分享。';
  }

  @override
  String get driveRemoveButton => '移除';

  @override
  String get driveRemoveAllTitle => '要移除我所有的共享參考圖嗎？';

  @override
  String get driveRemoveAllBody =>
      '本應用程式在你的 Google 雲端硬碟中建立的所有內容都會永久刪除，包括各趟行程的共享參考圖與資料夾，原本的連結也會失效。\n\n共用行程的成員若未事先離線下載，將無法再檢視這些參考圖。你手機上的本機副本仍會保留，之後隨時可再用「透過我的 Google 雲端硬碟同步」重新分享。';

  @override
  String get driveRemoveAllButton => '全部移除';

  @override
  String get driveRemovingProgress => '正在從你的 Google 雲端硬碟移除參考圖…';

  @override
  String get driveRemoveSignInCancelled => '已取消 Google 登入，未移除任何檔案。';

  @override
  String driveRemoveFailed(String error) {
    return '目前無法完成移除作業（$error），將在下次連線至 Google 雲端硬碟時自動完成。';
  }

  @override
  String get driveCleanupNothingLeft => '你的 Google 雲端硬碟裡已沒有待移除的項目。';

  @override
  String driveCleanupRemovedItems(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '已從你的 Google 雲端硬碟移除 $count 個項目。',
    );
    return '$_temp0';
  }

  @override
  String driveCleanupFramesReset(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '有 $count 張參考圖現已改為僅保存在此手機。',
    );
    return '$_temp0';
  }

  @override
  String driveCleanupKeptInUse(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '另有 $count 張圖片因其他共用行程仍在使用而予以保留。',
    );
    return '$_temp0';
  }

  @override
  String get transferUploadingToDrive => '正在上傳參考圖至 Google 雲端硬碟';

  @override
  String get transferDownloadingFrames => '正在下載參考圖';

  @override
  String get transferImportingFrames => '正在匯入參考圖';

  @override
  String transferJobWaiting(String headline) {
    return '$headline · 等待中';
  }

  @override
  String get transferCancelling => '正在取消…';

  @override
  String get transferGettingReady => '準備中…';

  @override
  String transferCountOf(int done, int total) {
    return '$done / $total';
  }

  @override
  String transferMoreQueued(int count) {
    return '另有 $count 項';
  }

  @override
  String get transferResume => '繼續';

  @override
  String get transferOpen => '開啟';

  @override
  String get transferDismiss => '關閉';

  @override
  String get photoEditSavingBackground => '正在背景儲存…';

  @override
  String get photoEditCompose => '拼貼合成';

  @override
  String get photoEditUndo => '復原';

  @override
  String get photoEditRedo => '重做';

  @override
  String get photoEditSave => '儲存';

  @override
  String get collageCutoutWebUnsupported => '網頁版不支援 AI 人物去背，請改用「疊圖」功能。';

  @override
  String get collageBackToAdjust => '返回調整';

  @override
  String get collageDeleteLayer => '刪除圖層';

  @override
  String get collageCompareLayout => '對比版面';

  @override
  String get collageSideBySide => '左右並排';

  @override
  String get collageStacked => '上下堆疊';

  @override
  String get collageCompare => '對比';

  @override
  String get collageCutout => '去背';

  @override
  String get collageOverlay => '疊圖';

  @override
  String photoEditMatchFailed(String error) {
    return '色調匹配失敗：$error';
  }

  @override
  String get photoEditMatchColorTitle => '色調匹配';

  @override
  String get photoEditMatchColorButton => '色調\n匹配';

  @override
  String get photoEditBrightness => '亮度';

  @override
  String get photoEditSharpness => '銳利度';

  @override
  String get photoEditNoChanges => '沒有需要儲存的變更。';

  @override
  String get photoEditThisPlaceFrames => '這個地點的動漫參考圖';

  @override
  String get photoEditAPlaceFrames => '選擇地點的動漫參考圖';

  @override
  String get photoEditPlaceFramesSubtitle => '照片也會一併儲存到該地點。';

  @override
  String get photoEditPickGalleryRef => '從相簿選擇參考圖';

  @override
  String photoEditPickImageFailed(String error) {
    return '無法選擇圖片：$error';
  }

  @override
  String get photoEditFrameUnavailable => '無法取得此參考圖。';

  @override
  String get photoEditReference => '參考圖';

  @override
  String get photoEditNoReferenceHint => '尚未選擇參考圖';

  @override
  String get photoEditRotate => '旋轉';

  @override
  String get photoEditCrop => '裁切';

  @override
  String get photoEditStraighten => '拉直';

  @override
  String get photoEditRotateLeft => '向左 90°';

  @override
  String get photoEditRotateRight => '向右 90°';

  @override
  String get photoEditFlipHorizontal => '水平翻轉';

  @override
  String get photoEditFlipVertical => '垂直翻轉';

  @override
  String get photoEditStrength => '強度';

  @override
  String get photoEditBack => '返回';

  @override
  String get photoEditNoPlace => '未指定地點';

  @override
  String get photoEditPlaceFallback => '地點';

  @override
  String get photoEditCancelRotate => '取消旋轉';

  @override
  String get photoEditReset => '重設';

  @override
  String get photoEditCancelEdit => '取消編輯';

  @override
  String get photoEditConfirm => '確認';

  @override
  String get photoEditCancelCrop => '取消裁切';

  @override
  String get photoEditCropFree => '自由';

  @override
  String get photoEditCropMatchRef => '符合參考圖';

  @override
  String get photoEditCropOriginal => '原始比例';

  @override
  String get photoEditRotateRefTooltip => '將參考圖旋轉 90°';

  @override
  String get photoEditResetOverlayTooltip => '重設疊圖';

  @override
  String get photoEditHideOverlayTooltip => '隱藏參考圖疊層';

  @override
  String get photoEditShowOverlayTooltip => '顯示參考圖疊層';

  @override
  String get routesTabOfficial => '官方路线';

  @override
  String get routesTabCommunity => '社区路线';

  @override
  String get templatePublishMenu => '发布为公开路线模板';

  @override
  String get templatePublishTitle => '发布为路线模板';

  @override
  String get templateRepublishTitle => '管理已发布的模板';

  @override
  String get templateSignInRequired => '请先登录 Google 账号，才能发布、更新或撤下路线模板。';

  @override
  String get templateSignInButton => '使用 Google 登录';

  @override
  String get templateTitleLabel => '路线标题';

  @override
  String get templateAreaLabel => '地区（选填）';

  @override
  String get templateAreaHint => '例：京都府宇治市';

  @override
  String get templateDescriptionLabel => '路线说明（选填）';

  @override
  String get templateDescriptionHint => '可填写建议顺序、交通方式或拍摄时段';

  @override
  String get templateTitleRequired => '请输入路线标题。';

  @override
  String templateAuthorBy(String author) {
    return '作者：$author';
  }

  @override
  String get templateAnonymousAuthor => '巡礼旅人';

  @override
  String get templatePrivacyNote =>
      '只会公开地点、Anitabi 参考图与机位信息；日期、成员、个人照片与电子邮箱绝不会公开。';

  @override
  String get templateCreditNote => '会自动附上 Anitabi（CC BY-NC-SA 4.0）授权署名。';

  @override
  String templateSkippedSummary(int unpictured, int skipped) {
    return '$unpictured 张仅机位 · $skipped 张已略过';
  }

  @override
  String get templatePublishButton => '发布模板';

  @override
  String get templatePublishing => '发布中…';

  @override
  String get templateRepublishButton => '发布更新';

  @override
  String get templateUpdating => '更新中…';

  @override
  String get templatePublishedHeading => '已发布路线模板';

  @override
  String get templatePublishedMessage => '任何人只要有这组代码或链接，都可以浏览并复制到自己的行程。';

  @override
  String get templateUpdatedSnackbar => '模板已更新。';

  @override
  String get templateShareCodeLabel => '分享代码';

  @override
  String get templateCopyCode => '复制代码';

  @override
  String get templateCodeCopied => '已复制代码。';

  @override
  String get templateOpenPage => '打开模板页面';

  @override
  String get templateUnpublish => '撤下模板';

  @override
  String get templateUnpublishConfirmTitle => '要撤下这份模板吗？';

  @override
  String get templateUnpublishConfirmBody => '分享代码与链接将会失效，但其他人已经复制的行程不受影响。';

  @override
  String get templateUnpublishedSnackbar => '已撤下模板。';

  @override
  String get templateEmptyTrip => '请先在行程中添加至少一个地点再发布。';

  @override
  String templatePublishFailed(String error) {
    return '无法发布模板：$error';
  }

  @override
  String templateUnpublishFailed(String error) {
    return '无法撤下模板：$error';
  }

  @override
  String get templateSearchHint => '搜索作品、地区、标题或代码';

  @override
  String get templateSortNewest => '最新';

  @override
  String get templateSortMostCopied => '最多复制';

  @override
  String get templateFilterMine => '我的发布';

  @override
  String get templateOpenByCode => '输入代码打开';

  @override
  String get templateOpenByCodeTitle => '使用代码打开模板';

  @override
  String get templateOpenByCodeHint => '6 位代码或 /t/ 链接';

  @override
  String get templateInvalidCode => '请输入有效的 6 位模板代码。';

  @override
  String get templateCommunityEmpty => '目前还没有社区路线，从你的行程菜单发布第一条吧！';

  @override
  String get templateNoMatches => '找不到符合条件的模板。';

  @override
  String get templateLoadFailed => '无法加载社区路线，请检查网络后再试一次。';

  @override
  String templateCopyCount(int count) {
    return '$count 次复制';
  }

  @override
  String get templateHiddenBadge => '已隐藏';

  @override
  String get templateHiddenNotice => '此模板已被管理员设为不公开浏览。你仍可查看、更新或撤下它。';

  @override
  String get templateReport => '举报模板';

  @override
  String get templateReportTitle => '举报路线模板';

  @override
  String get templateReportReasonSpam => '垃圾信息或重复内容';

  @override
  String get templateReportReasonInaccurate => '地点或信息不正确';

  @override
  String get templateReportReasonCopyright => '版权或授权署名问题';

  @override
  String get templateReportReasonInappropriate => '不当内容';

  @override
  String get templateReportReasonOther => '其他';

  @override
  String get templateReportNoteLabel => '补充说明（选填）';

  @override
  String get templateReportSubmit => '提交举报';

  @override
  String get templateReportSent => '已提交举报，感谢协助维护路线质量。';

  @override
  String templateReportFailed(String error) {
    return '无法提交举报：$error';
  }

  @override
  String get templateReportSignIn => '请先登录 Google 账号才能举报模板。';

  @override
  String get templateCoverLabel => '封面参考图';

  @override
  String get templatePreviewHeading => '路线预览';

  @override
  String templatePreviewMore(int count) {
    return '还有 $count 个地点';
  }

  @override
  String get routeWebBannerTitle => '用 Trip Planner App 带这条路线出发';

  @override
  String get routeWebBannerBody => '可离线复制行程、用相机叠图重现名场面，也能与旅伴共享路线。';

  @override
  String get routeWebOpenInApp => '在 App 中打开';

  @override
  String get routeWebGetApp => '获取 App';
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
  String get settingsFrameUploadQualityTitle => '參考圖上傳畫質';

  @override
  String get settingsDriveRemoveTitle => '從我的 Google 雲端硬碟移除共享參考圖';

  @override
  String get settingsDriveRemoveSubtitle =>
      '刪除本應用程式上傳到你雲端硬碟的所有參考圖，連結將會失效；行程成員尚未下載的參考圖也會失去來源。';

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
      '將你的景點庫（含相片與參考圖）與私人行程打包為單一檔案，方便保存或移轉至新手機。';

  @override
  String get settingsRestoreTitle => '從檔案還原';

  @override
  String get settingsRestoreSubtitle => '補入備份中尚未存在於這台裝置的內容，現有資料不會被覆蓋。';

  @override
  String get settingsYourDataTitle => '景點、行程、相片與參考圖';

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
  String get settingsAboutAnitabiTitle => '巡禮景點與參考圖來源：Anitabi';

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
  String get placeGone => '這個地點已不在行程中。';

  @override
  String get libraryPlaceGone => '這個地點已不在你的景點庫中。';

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
  String get commonSave => '儲存';

  @override
  String get commonRemove => '移除';

  @override
  String get commonRename => '重新命名';

  @override
  String get commonClose => '關閉';

  @override
  String get commonRestore => '還原';

  @override
  String get commonBack => '返回';

  @override
  String get commonMore => '更多';

  @override
  String get commonSearch => '搜尋';

  @override
  String get commonNotNow => '先不要';

  @override
  String get commonOk => '確定';

  @override
  String get commonUndo => '復原';

  @override
  String get commonAdd => '新增';

  @override
  String get commonEdit => '編輯';

  @override
  String get tripListTitle => '我的行程';

  @override
  String get tripListRecentlyDeleted => '最近刪除';

  @override
  String get tripListJoin => '加入行程';

  @override
  String get tripListAccount => '帳號';

  @override
  String tripListLoadFailed(String error) {
    return '載入不了你的行程：$error';
  }

  @override
  String get tripListFilterAll => '全部';

  @override
  String get tripListFilterShared => '共享';

  @override
  String get tripListFilterPrivate => '私人';

  @override
  String get tripListNewTrip => '新行程';

  @override
  String tripListCreateFailed(String error) {
    return '建立不了行程：$error';
  }

  @override
  String get tripListNoShared => '還沒有共享行程';

  @override
  String get tripListNoSharedHint => '和朋友共享、或用邀請加入的行程會出現在這裡。';

  @override
  String get tripListNoPrivate => '沒有私人行程';

  @override
  String get tripListNoPrivateHint => '只有你看得到的行程會出現在這裡。';

  @override
  String get tripListEmptyTitle => '還沒有行程';

  @override
  String get tripListEmptyBody => '幫行程取個名字、選好日期，再加入想去的地點。';

  @override
  String get tripListJoinWithInvite => '用邀請加入行程';

  @override
  String get tripListSectionOngoing => '進行中';

  @override
  String get tripListSectionComingUp => '即將出發';

  @override
  String get tripListSectionUndated => '還沒定日期';

  @override
  String get tripListSectionFinished => '已結束';

  @override
  String get tripCardNoDates => '還沒定日期';

  @override
  String get tripCardMembersOnlyYou => '目前只有你';

  @override
  String tripCardMembersOne(String name) {
    return '你和 $name';
  }

  @override
  String tripCardMembersTwo(String a, String b) {
    return '你、$a 和 $b';
  }

  @override
  String tripCardMembersMany(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '你和其他 $count 人',
    );
    return '$_temp0';
  }

  @override
  String get tripCardShared => '共享';

  @override
  String tripCardStarts(String date) {
    return '$date 出發';
  }

  @override
  String get tripFormFirstDayHelp => '行程第一天';

  @override
  String get tripFormEditTitle => '編輯行程';

  @override
  String get tripFormName => '名稱';

  @override
  String get tripFormNameHint => '京都聖地巡禮';

  @override
  String get tripFormDescription => '說明（可以不填）';

  @override
  String get tripFormDescriptionHint => '這趟行程的主題';

  @override
  String get tripFormStartDate => '出發日';

  @override
  String get tripFormDecideLater => '之後再決定';

  @override
  String get tripFormClearStartDate => '拿掉出發日';

  @override
  String get tripFormDays => '天數';

  @override
  String get tripFormOneDayFewer => '少一天';

  @override
  String get tripFormOneMoreDay => '多一天';

  @override
  String get tripFormDatesLater => '日期可以之後再設。天數可以在時間表裡增減。';

  @override
  String tripFormEnds(String date) {
    return '$date 結束。天數可以在時間表裡增減。';
  }

  @override
  String get tripFormDaysInPlanner => '天數在時間表裡增減。';

  @override
  String get tripFormCreate => '建立行程';

  @override
  String get tripErrorNeedName => '幫行程取個名字。';

  @override
  String tripErrorDayCount(int max) {
    return '行程可以有 1 到 $max 天。';
  }

  @override
  String get tripErrorTripGone => '這趟行程已經不在了。';

  @override
  String tripErrorPinnedTooEarlyNoDate(int day) {
    return '第 $day 天固定在更早的日期，比這個出發日還早。請選更早的出發日，或先取消固定那一天。';
  }

  @override
  String tripErrorPinnedTooEarly(int day, String date) {
    return '第 $day 天固定在 $date，比這個出發日還早。請選更早的出發日，或先取消固定那一天。';
  }

  @override
  String tripErrorDescriptionTooLong(int max) {
    return '說明最多 $max 個字。';
  }

  @override
  String get tripErrorNeedStopName => '幫站點取個名字。';

  @override
  String tripErrorNoteTooLong(int max) {
    return '行程筆記最多 $max 個字。';
  }

  @override
  String get tripErrorNeedSpotName => '幫地點取個名字。';

  @override
  String get tripErrorStopGone => '這個站點已經不在行程裡了。';

  @override
  String get tripErrorDuplicateImageLink => '這個站點已經有這個圖片連結了。';

  @override
  String get tripErrorFrameNotOnStop => '這裡只能移除這個站點的參考圖。';

  @override
  String tripErrorSpotNoteTooLong(int max) {
    return '機位備註最多 $max 個字。';
  }

  @override
  String get tripErrorGroupNeedsTwo => '至少選兩個站點才能分組。';

  @override
  String get tripErrorMergeNeedsTwo => '至少選兩個站點才能合併。';

  @override
  String tripErrorMergedNoteTooLong(int max) {
    return '合併後的行程筆記會超過 $max 個字，請先縮短。';
  }

  @override
  String get tripErrorKeptStopGone => '要保留的站點已經不在了。';

  @override
  String get tripErrorNeedGroupName => '幫群組取個名字。';

  @override
  String tripErrorGroupNameTooLong(int max) {
    return '群組名稱最多 $max 個字。';
  }

  @override
  String get trashEntryDayFallback => '某一天';

  @override
  String get trashEntryNoStops => '沒有排站點';

  @override
  String trashEntryWithOne(String name) {
    return '有 $name';
  }

  @override
  String trashEntryWithTwo(String a, String b) {
    return '有 $a 和 $b';
  }

  @override
  String trashEntryWithMany(String first, int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '有 $first 等 $count 個以上',
    );
    return '$_temp0';
  }

  @override
  String get memberNameSomeone => '有人';

  @override
  String get memberNameYou => '你';

  @override
  String get memberNameFormer => '已離開的成員';

  @override
  String get tripSyncPending => '還沒同步';

  @override
  String get tripSyncOffline => '離線中。恢復連線後會同步變更';

  @override
  String get tripSyncError => '無法同步這趟行程。你的變更還保留在這支手機上';

  @override
  String get tripArrivalGetting => '正在取得這趟行程的天數和站點…';

  @override
  String tripArrivalDriveFrames(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '有 $count 張分享在 Google 雲端硬碟的參考圖還不在這支手機上，要下載嗎？',
    );
    return '$_temp0';
  }

  @override
  String get tripArrivalDownload => '下載';

  @override
  String get tripArrivalDownloading => '正在背景下載參考圖，進度可以在「成員」分頁查看。';

  @override
  String tripPlanLoadFailed(String error) {
    return '無法載入這趟行程：$error';
  }

  @override
  String get tripPlanDeleted => '這趟行程已刪除。';

  @override
  String tripPlanDayCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count 天',
    );
    return '$_temp0';
  }

  @override
  String get tripPlanViewOnly => '僅供檢視';

  @override
  String get tripPlanEditTrip => '編輯行程';

  @override
  String get tripPlanExportGpx => '匯出路線（GPX）';

  @override
  String get tripPlanExportGeoJson => '匯出路線（GeoJSON）';

  @override
  String get tripPlanRecentlyDeleted => '最近刪除';

  @override
  String get tripPlanDeleteTrip => '刪除行程';

  @override
  String get tripPlanLeaveTrip => '退出行程';

  @override
  String get tripPlanPilgrimageMap => '巡禮地圖';

  @override
  String get tripPlanInvitePeople => '邀請成員';

  @override
  String tripPlanDeleteTitle(String title) {
    return '刪除「$title」？';
  }

  @override
  String get tripPlanDeleteBodyShared =>
      '裡面的天數、站點和日程也會一起刪除，所有成員都看不到。30 天內可以到「我的行程 → 最近刪除」還原。';

  @override
  String get tripPlanDeleteBody => '裡面的天數、站點和日程也會一起刪除。30 天內可以到「我的行程 → 最近刪除」還原。';

  @override
  String tripPlanDeleteFailed(String error) {
    return '無法刪除行程：$error';
  }

  @override
  String get tripPlanStillLoading => '行程資料還在載入。';

  @override
  String get tripPlanExportNoCoordinates => '這趟行程的站點都沒有座標，沒辦法匯出。';

  @override
  String tripPlanExported(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '已匯出 $count 個站點。',
    );
    return '$_temp0';
  }

  @override
  String tripPlanExportedSkipped(int count, int skipped) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '已匯出 $count 個站點（略過 $skipped 個沒有座標的站點）。',
    );
    return '$_temp0';
  }

  @override
  String tripPlanExportFailed(String error) {
    return '無法匯出路線：$error';
  }

  @override
  String get dayMapLocationOff => '這台裝置的定位服務已關閉。';

  @override
  String get dayMapLocationDenied => '沒有定位權限。';

  @override
  String get dayMapNoLocation => '無法取得 GPS 位置。';

  @override
  String dayMapLocationFailed(String error) {
    return '無法取得 GPS 位置：$error';
  }

  @override
  String dayMapStopCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count 個站點',
    );
    return '$_temp0';
  }

  @override
  String get dayMapSignInToEdit => '請先登入才能修改共享行程。';

  @override
  String get dayMapMarkedVisited => '已在行程中標為去過。';

  @override
  String get dayMapMarkedVisitedAndLogged => '已在行程中標為去過，也記進你的造訪紀錄。';

  @override
  String get dayMapUnmarkedVisited => '已取消「去過」。';

  @override
  String dayMapLoadTripFailed(String error) {
    return '無法載入行程：$error';
  }

  @override
  String get dayMapTripUnavailable => '無法開啟這趟行程。';

  @override
  String dayMapLoadPlanFailed(String error) {
    return '無法載入日程：$error';
  }

  @override
  String get dayMapNoPlan => '這趟行程還沒有日程。';

  @override
  String get dayMapFitRoute => '顯示整條路線';

  @override
  String get dayMapCenterOnMe => '移到我的位置';

  @override
  String get dayMapEmptyDayTitle => '這天沒有站點';

  @override
  String get dayMapEmptyDayBody => '從日程加入站點，或選另一天來看它的巡禮地圖。';

  @override
  String get dayMapNoStops => '沒有站點';

  @override
  String dayMapAllVisited(int count) {
    return '🎉 $count 個都去過了！';
  }

  @override
  String dayMapVisitedProgress(int done, int total, int left) {
    return '去過 $done／$total · 還剩 $left';
  }

  @override
  String dayMapDayToday(String day) {
    return '$day（今天）';
  }

  @override
  String dayMapGroupPosition(String group, int position, int total) {
    return '$group · 第 $position／$total 站';
  }

  @override
  String get dayMapPreviousInGroup => '群組中的上一站';

  @override
  String get dayMapNextInGroup => '群組中的下一站';

  @override
  String get dayMapVisited => '去過';

  @override
  String get dayMapMarkVisited => '標為去過';

  @override
  String get dayMapTakePhoto => '拍照';

  @override
  String get dayMapStopDetails => '站點詳情';

  @override
  String tripTrashWhen(String kind, int days, String date) {
    String _temp0 = intl.Intl.selectLogic(kind, {
      'today': '今天',
      'yesterday': '昨天',
      'ago': '$days 天前',
      'other': '$date',
    });
    return '$_temp0';
  }

  @override
  String tripTrashLoadFailed(String error) {
    return '無法載入已刪除的項目：$error';
  }

  @override
  String get tripTrashEmpty => '過去 30 天沒有刪除任何東西。\n刪除的天數和站點會在這裡保留 30 天。';

  @override
  String get tripTrashIntroEditor => '刪除的天數和站點會保留 30 天。還原後會放回原本的位置，日程也會一起回來。';

  @override
  String get tripTrashIntroViewer => '刪除的天數和站點會保留 30 天。能編輯行程的成員可以還原。';

  @override
  String get tripTrashRestoredDay => '已還原這一天。';

  @override
  String tripTrashRestored(String name) {
    return '已還原「$name」。';
  }

  @override
  String tripTrashRestoreFailed(String error) {
    return '無法還原：$error';
  }

  @override
  String tripTrashDeletedBy(int left, String who, String when) {
    String _temp0 = intl.Intl.pluralLogic(
      left,
      locale: localeName,
      other: '$who $when刪除 · 還剩 $left 天',
    );
    return '$_temp0';
  }

  @override
  String tripTrashDayTitle(String title) {
    return '天：$title';
  }

  @override
  String get tripTrashTripsTitle => '最近刪除的行程';

  @override
  String tripTrashTripsLoadFailed(String error) {
    return '無法載入已刪除的行程：$error';
  }

  @override
  String get tripTrashTripsEmpty => '過去 30 天沒有刪除任何行程。';

  @override
  String get tripTrashTripsIntro => '刪除的行程會在這裡保留 30 天。還原共享行程後，所有成員都會再看到它。';

  @override
  String tripTrashRestoredTrip(String title) {
    return '已還原「$title」。';
  }

  @override
  String get tripTrashOpen => '打開';

  @override
  String tripTrashTripRestoreFailed(String error) {
    return '無法還原行程：$error';
  }

  @override
  String tripTrashTripDeleted(int left, String when) {
    String _temp0 = intl.Intl.pluralLogic(
      left,
      locale: localeName,
      other: '$when刪除 · 還剩 $left 天',
    );
    return '$_temp0';
  }

  @override
  String tripTrashTripDeletedShared(int left, String when) {
    String _temp0 = intl.Intl.pluralLogic(
      left,
      locale: localeName,
      other: '$when刪除 · 還剩 $left 天 · 共享',
    );
    return '$_temp0';
  }

  @override
  String get tripActivityToday => '今天';

  @override
  String get tripActivityYesterday => '昨天';

  @override
  String get tripActivityTitle => '動態';

  @override
  String tripActivityLoadFailed(String error) {
    return '無法載入動態：$error';
  }

  @override
  String get tripActivityEmpty => '過去 30 天沒有變更。\n行程成員新增、移動或刪除東西時，會顯示在這裡。';

  @override
  String tripActivityNotSent(String time) {
    return '$time · 還沒送出';
  }

  @override
  String get tripActivityTooltipNew => '動態（有新的）';

  @override
  String get tripActivityUnreadLabel => '你上次查看後有變更';

  @override
  String get stopFactGettingThere => '交通';

  @override
  String get stopFactAbout => '簡介';

  @override
  String get stopFactHours => '營業時間';

  @override
  String get stopFactContact => '聯絡方式';

  @override
  String get stopFactLinks => '連結';

  @override
  String get stopSignInToEdit => '請先登入才能編輯共享行程。';

  @override
  String get stopPlaceNotInLibrary => '這個地點已經不在你的景點庫了。';

  @override
  String stopChangeFailed(String error) {
    return '無法修改站點：$error';
  }

  @override
  String get stopSavedToLibrary => '已存到你的景點庫。';

  @override
  String stopSaveToLibraryFailed(String error) {
    return '無法存到你的景點庫：$error';
  }

  @override
  String stopSavedAllToLibrary(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '已把 $count 個地點存到你的景點庫。',
    );
    return '$_temp0';
  }

  @override
  String stopSaveAllToLibraryFailed(String error) {
    return '無法存到你的景點庫：$error';
  }

  @override
  String get stopNameRequired => '請替站點取個名字。';

  @override
  String get stopSaved => '已儲存。';

  @override
  String get stopGone => '這個站點已經不在行程裡了。';

  @override
  String get stopTripUnavailable => '無法開啟這趟行程。';

  @override
  String get stopNotOnDay => '還沒排進任何一天';

  @override
  String get stopEditing => '編輯中';

  @override
  String get stopMenuUploadViaDrive => '透過 Google 雲端硬碟上傳相片';

  @override
  String get stopMenuAddFrameLink => '加入參考圖連結';

  @override
  String get stopMenuAddLocalFrame => '加入本機參考圖';

  @override
  String get stopAddToDay => '排進某一天';

  @override
  String get stopMoveToAnotherDay => '移到別天';

  @override
  String get stopBackToBacklog => '放回待排';

  @override
  String get stopTakeOutOfGroup => '移出群組';

  @override
  String get stopRemoveFromTrip => '從行程移除';

  @override
  String get stopNoMapsApp => '無法開啟地圖 App。';

  @override
  String get stopInThePlan => '看時間表';

  @override
  String get stopTripNote => '行程筆記';

  @override
  String get stopTripNoteHint => '給行程所有成員的筆記：在哪集合、票在誰身上';

  @override
  String get stopAboutThisSpot => '關於這個地點';

  @override
  String get stopFactsFooter => '這趟行程有自己的一份資料，修改會套用到行程所有成員，不會改到你的景點庫。';

  @override
  String get stopVisitAlreadyToday => '今天已經記錄過了。';

  @override
  String get stopVisitAddedToday => '已記錄今天的造訪。';

  @override
  String get stopMyNote => '我的筆記';

  @override
  String get stopMyNoteHint => '只有你看得到，每趟行程都會顯示：角度、器材、下次想試的';

  @override
  String stopSourceCopied(String source) {
    return '$source · 已複製到這趟行程';
  }

  @override
  String get stopFrameNotOnPhone => '這張參考圖還沒下載到手機，連上網路後再試一次。';

  @override
  String get stopSignInToChange => '請先登入才能修改共享行程。';

  @override
  String stopAddedLocalFrames(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '已加入 $count 張參考圖（只存在這支手機）。',
    );
    return '$_temp0';
  }

  @override
  String stopUploadingFrames(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '正在背景上傳 $count 張參考圖到 Google 雲端硬碟。',
    );
    return '$_temp0';
  }

  @override
  String get stopAddedFrameLink => '已在這個站點加入圖片連結。';

  @override
  String get stopAnimeFrame => '動畫參考圖';

  @override
  String get stopFloatFrame => '浮動顯示參考圖';

  @override
  String get stopRemoveFromStop => '從站點移除';

  @override
  String get stopRemovedFrame => '已從站點移除參考圖。';

  @override
  String get stopMarkedVisited => '已在行程中標為去過。';

  @override
  String get stopUnmarkedVisited => '已取消「去過」。';

  @override
  String get stopMarkedVisitedAndAdded => '已在行程中標為去過，也加進你的造訪紀錄。';

  @override
  String get stopRenameTitle => '重新命名這個站點';

  @override
  String stopRenamed(String name) {
    return '已改名為「$name」，景點庫裡的名字不變。';
  }

  @override
  String stopTookOutOfGroup(String name, String group) {
    return '已把「$name」移出「$group」。';
  }

  @override
  String stopMovedToBacklog(String name) {
    return '已把「$name」放回待排。';
  }

  @override
  String stopRemoveTitle(String name) {
    return '移除「$name」？';
  }

  @override
  String get stopRemoveBody => '行程所有成員都會看不到它。你的景點庫不會變動。';

  @override
  String stopRemoveBodyOnDay(String day) {
    return '行程所有成員都會看不到它，也會從$day拿掉。你的景點庫不會變動。';
  }

  @override
  String stopRemoved(String name) {
    return '已移除「$name」。';
  }

  @override
  String stopAddedToDay(String name, String day) {
    return '已把「$name」加到$day。';
  }

  @override
  String stopMovedToDay(String name, String day) {
    return '已把「$name」移到$day。';
  }

  @override
  String get stopLabel => '標籤';

  @override
  String get stopPlan => '安排';

  @override
  String get stopBacklogHint => '還沒排進任何一天，先放在待排。';

  @override
  String stopMinutes(int minutes) {
    return '$minutes 分鐘';
  }

  @override
  String get stopFixed => '固定';

  @override
  String get stopVisitedFooter => '標為去過後，行程所有成員都看得到，也會加進你自己的造訪紀錄。';

  @override
  String get stopFirstOfDay => '當天第一站';

  @override
  String stopAfter(String name) {
    return '接在「$name」之後';
  }

  @override
  String stopAfterWithTravel(String name, int minutes) {
    return '接在「$name」之後 · 路上 $minutes 分鐘';
  }

  @override
  String get stopVisited => '去過';

  @override
  String get stopMarkVisited => '標為去過';

  @override
  String get stopTime => '時間';

  @override
  String get stopAddTime => '加上時間（可不填）';

  @override
  String get stopStarts => '開始';

  @override
  String get stopChangeTime => '改時間';

  @override
  String get stopSetTime => '設定時間';

  @override
  String get stopStay => '停留';

  @override
  String get stopShorter => '少 5 分鐘';

  @override
  String get stopLonger => '多 5 分鐘';

  @override
  String get stopTravelOn => '到下一站';

  @override
  String get stopLessTravel => '移動少 5 分鐘';

  @override
  String get stopMoreTravel => '移動多 5 分鐘';

  @override
  String stopConflict(String time) {
    return '上一站還沒結束（$time）就開始了。';
  }

  @override
  String get stopNotInLibrary => '不在你的景點庫';

  @override
  String get stopNotInLibraryBody =>
      '把這個地點存到景點庫，就能在每趟行程留下自己的筆記、造訪紀錄和相片。不管存不存，行程都會保留自己的一份。';

  @override
  String stopSaveAll(int count) {
    return '全部儲存（$count）';
  }

  @override
  String get stopSaveToMyLibrary => '存到我的景點庫';

  @override
  String get stopInLibrary => '在你的景點庫';

  @override
  String get stopInLibraryBody => '你的筆記、造訪紀錄和相片屬於你的地點，所以每趟行程都看得到。';

  @override
  String get stopOpenMyPlace => '打開我的地點';

  @override
  String get newSpotLinkNoLocation => '這個連結裡沒有位置。請從 Google 地圖分享地點，再貼上那個連結。';

  @override
  String newSpotNothingFound(String query) {
    return '找不到「$query」。試試日文名稱，或貼上 Google 地圖連結。';
  }

  @override
  String get newSpotSearchCredit => '搜尋：Nominatim · 資料 © OpenStreetMap 貢獻者';

  @override
  String get newSpotSearchFailed => '現在無法搜尋，請確認網路後再試一次。';

  @override
  String get newSpotMovedPin => '已移動圖釘。';

  @override
  String newSpotDuplicateTitle(String name) {
    return '「$name」已經在你的景點庫';
  }

  @override
  String newSpotDuplicateOpen(int meters) {
    return '它離這個圖釘 $meters 公尺。要直接打開它，而不是再新增一個嗎？';
  }

  @override
  String newSpotDuplicateUse(int meters) {
    return '它離這個圖釘 $meters 公尺。要把它加進行程，而不是新增地點嗎？';
  }

  @override
  String get newSpotAddNew => '新增一個';

  @override
  String get newSpotOpenIt => '打開它';

  @override
  String get newSpotUseIt => '用這個';

  @override
  String newSpotAddedFromLibrary(String name) {
    return '已從景點庫加入「$name」。';
  }

  @override
  String get newSpotLocationOff => '這台裝置的定位已關閉。';

  @override
  String get newSpotAllowLocation => '請允許存取位置資訊，才能使用你的位置。';

  @override
  String get newSpotNoFix => '找不到你的位置，到空曠處再試一次。';

  @override
  String newSpotLocateFailed(String error) {
    return '找不到你的位置：$error';
  }

  @override
  String get newSpotPlaceNameRequired => '請替地點取個名字。';

  @override
  String get newSpotSpotNameRequired => '請替地點取個名字。';

  @override
  String newSpotAdded(String name) {
    return '已加入「$name」。';
  }

  @override
  String newSpotAddFailed(String error) {
    return '無法加入地點：$error';
  }

  @override
  String newSpotSavedToLibrary(String name) {
    return '已把「$name」存到你的景點庫。';
  }

  @override
  String newSpotSaveFailed(String error) {
    return '無法儲存地點：$error';
  }

  @override
  String get newSpotTitleMove => '移動圖釘';

  @override
  String get newSpotTitleSpot => '新地點';

  @override
  String get newSpotTitlePlace => '新地點';

  @override
  String get newSpotSearchHint => '搜尋地點，或貼上 Google 地圖連結';

  @override
  String get newSpotUseMyLocation => '用我的位置';

  @override
  String newSpotPinAt(String lat, String lng) {
    return '移動地圖，讓圖釘對準地點。圖釘位置：$lat, $lng';
  }

  @override
  String get newSpotName => '名稱';

  @override
  String get newSpotAddressOptional => '地址（可不填）';

  @override
  String get newSpotNotesOptional => '筆記（可不填）';

  @override
  String get newSpotSaveLocation => '儲存位置';

  @override
  String get newSpotAddToTrip => '加進行程';

  @override
  String get newSpotSaveToLibrary => '存到景點庫';

  @override
  String libraryPickerAdded(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '已加入 $count 個站點。',
    );
    return '$_temp0';
  }

  @override
  String libraryPickerAddFailed(String error) {
    return '無法加入站點：$error';
  }

  @override
  String get libraryPickerTitle => '從景點庫加入';

  @override
  String libraryPickerLoadFailed(String error) {
    return '無法載入你的景點庫：$error';
  }

  @override
  String get libraryPickerEmpty =>
      '你的景點庫是空的。存過的地點會出現在這裡，可以加進任何行程。現在可以先從地圖新增地點。';

  @override
  String libraryPickerSearchHint(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '在 $count 個地點中搜尋',
    );
    return '$_temp0';
  }

  @override
  String get libraryPickerAlreadyAgain => '已在行程中，會再加一個站點';

  @override
  String get libraryPickerAlready => '已在行程中';

  @override
  String get libraryPickerSavedPlace => '存過的地點';

  @override
  String get libraryPickerAddTo => '加到：';

  @override
  String get libraryPickerBacklog => '待排';

  @override
  String get libraryPickerPick => '選要加入的地點';

  @override
  String libraryPickerAddStops(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '加入 $count 個站點',
    );
    return '$_temp0';
  }

  @override
  String get framesPackErrorListMissing => '參考圖包已損毀：缺少參考圖清單。';

  @override
  String get framesPackErrorListUnreadable => '參考圖包已損毀：參考圖清單無法讀取。';

  @override
  String get framesPackErrorTripGone => '這個行程已經不存在了。';

  @override
  String get framesPackErrorNotAPack => '這個檔案不是本應用程式匯出的行程參考圖包。';

  @override
  String get framesPackErrorNewerVersion => '這個參考圖包來自較新版本的應用程式，請先更新應用程式再試一次。';

  @override
  String get framesPackErrorInvalid => '這個檔案不是有效的行程參考圖包。';

  @override
  String get framesPackNotOnWebTitle => '網頁版無法使用';

  @override
  String get framesPackShareNotOnWeb =>
      '分享離線參考圖包需要手機或電腦版應用程式，請改用 Google 雲端硬碟同步。';

  @override
  String get framesPackImportNotOnWeb => '匯入離線參考圖包需要手機或電腦版應用程式。';

  @override
  String get framesPackCantPrepare => '無法準備參考圖包';

  @override
  String get framesPackCantRead => '無法讀取這個參考圖包';

  @override
  String get framesPackNoLocalTitle => '沒有只存在本機的參考圖';

  @override
  String framesPackAllLinked(String trip) {
    return '「$trip」的每張參考圖都已經有圖片連結，或不在這台裝置上。';
  }

  @override
  String get framesPackShareLocal => '分享本機參考圖';

  @override
  String framesPackShareBody(String frames, String stops, String size) {
    return '$frames，分布在 $stops，約 $size。\n\n只會包含存在這台裝置上、沒有圖片連結的參考圖。把檔案傳給行程成員，他們就能匯入。';
  }

  @override
  String framesPackFrames(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count 張參考圖',
    );
    return '$_temp0';
  }

  @override
  String framesPackStops(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count 個站點',
    );
    return '$_temp0';
  }

  @override
  String get framesPackExportShare => '匯出並分享';

  @override
  String get framesPackPacking => '正在打包參考圖';

  @override
  String get framesPackExportFailed => '無法匯出參考圖';

  @override
  String get framesPackImportTitle => '要匯入本機參考圖嗎？';

  @override
  String framesPackImportFrom(String trip, String frames, String stops) {
    return '來自「$trip」：$frames，對應 $stops。';
  }

  @override
  String framesPackImportFromDated(
    String date,
    String trip,
    String frames,
    String stops,
  ) {
    return '$date 從「$trip」匯出：$frames，對應 $stops。';
  }

  @override
  String framesPackImportOtherTrip(String trip) {
    return '注意：這個參考圖包是從另一個行程匯出的，只會更新「$trip」中相符的站點。';
  }

  @override
  String get framesPackImportKeeps => '現有的參考圖不會變動，重複的會略過。';

  @override
  String get framesPackImport => '匯入';

  @override
  String framesPackImporting(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '正在背景匯入 $count 張參考圖。',
    );
    return '$_temp0';
  }

  @override
  String get framesPackCannotSyncTitle => '無法同步到行程';

  @override
  String get framesPackCannotSync => '只有共享行程的擁有者和編輯者可以透過 Google 雲端硬碟同步參考圖。';

  @override
  String get framesPackSignInTitle => '需要登入';

  @override
  String get framesPackSignInToSync => '請先用 Google 帳號登入，才能透過 Google 雲端硬碟同步參考圖。';

  @override
  String framesPackAlreadyUploading(String trip) {
    return '已經在上傳「$trip」的參考圖。';
  }

  @override
  String get framesPackAllSyncedTitle => '參考圖都已同步';

  @override
  String get framesPackSyncTitle => '用我的 Google 雲端硬碟同步';

  @override
  String framesPackRelinked(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '有 $count 張參考圖的雲端硬碟連結已失效，會重新上傳。',
    );
    return '$_temp0';
  }

  @override
  String framesPackSyncBody(int count, String trip, String folder) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other:
          '「$trip」的 $count 張本機參考圖會分享給行程成員。不超過 800 px 的小圖如果和這支手機上已有的 Anitabi 場景是同一張圖，就直接使用該 Anitabi 連結。其餘的會上傳到你自己 Google 雲端硬碟「$folder」裡這個行程的資料夾，並設為「知道連結的任何人都能檢視」，讓行程成員可以載入。',
    );
    return '$_temp0';
  }

  @override
  String get framesPackLinkPrivacy =>
      '任何拿到連結的人都能檢視該圖片（拿到資料夾連結則能檢視整個行程資料夾）。本應用程式使用 drive.file 權限，只會存取自己建立的檔案。';

  @override
  String get framesPackLinkPrivacyShort =>
      '任何拿到連結的人都能檢視該圖片（拿到資料夾連結則能檢視整個行程資料夾）。本應用程式使用 drive.file，只會存取自己建立的檔案。';

  @override
  String get framesPackDriveRemovalHint =>
      '這些檔案會留在你的 Google 雲端硬碟，直到你移除為止：可以在行程的「成員」分頁（從 Google 雲端硬碟移除我的參考圖）或「設定」中移除。刪除行程、停止共享或離開行程時也會一併移除。';

  @override
  String get framesPackSyncBackground => '上傳會在背景進行：你可以繼續使用應用程式、切換到其他應用程式或關閉螢幕。';

  @override
  String get framesPackUploadQuality => '上傳畫質';

  @override
  String get framesPackUploadSync => '上傳並同步';

  @override
  String get framesPackDriveConnectFailed => '無法連線到 Google 雲端硬碟';

  @override
  String framesPackUploading(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '正在背景上傳 $count 張參考圖到 Google 雲端硬碟。',
    );
    return '$_temp0';
  }

  @override
  String get framesPackCheckingLinks => '正在檢查分享連結';

  @override
  String framesPackCheckedLinks(int done, int total) {
    return '已檢查 $done／$total 個雲端硬碟連結。檔案已從雲端硬碟消失的參考圖會重新上傳。';
  }

  @override
  String framesPackAlreadyDownloading(String trip) {
    return '已經在下載「$trip」的參考圖。';
  }

  @override
  String framesPackAllOnPhone(String trip) {
    return '「$trip」的參考圖都已經在這支手機上了。';
  }

  @override
  String framesPackDownloading(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '正在背景下載 $count 張參考圖。',
    );
    return '$_temp0';
  }

  @override
  String get framesPackCannotUploadTitle => '無法上傳到行程';

  @override
  String get framesPackCannotUpload => '只有共享行程的擁有者和編輯者可以透過 Google 雲端硬碟上傳參考圖。';

  @override
  String get framesPackSignInToUpload =>
      '請先用 Google 帳號登入，才能把參考圖上傳到 Google 雲端硬碟。';

  @override
  String get framesPackUploadTitle => '透過我的 Google 雲端硬碟上傳';

  @override
  String framesPackUploadBody(String folder) {
    return '選取的相片會上傳到你自己 Google 雲端硬碟「$folder」裡這個行程的資料夾，並設為「知道連結的任何人都能檢視」，讓行程成員可以看到。';
  }

  @override
  String get framesPackChoosePhotos => '選擇相片';

  @override
  String tripMembersLoadFailed(String error) {
    return '無法載入行程成員：$error';
  }

  @override
  String get tripMembersSignedOut => '你已登出。登入後才能同步這個行程、查看成員或離開行程。';

  @override
  String get tripMembersPlanTogether => '一起規劃這趟行程';

  @override
  String get tripMembersPlanTogetherBody =>
      '用連結、QR 碼或 6 碼代碼邀請朋友，由你決定他們可以編輯還是只能檢視。';

  @override
  String get tripMembersInvitePeople => '邀請成員';

  @override
  String get tripMembersSharedWithTrip => '和行程成員共享';

  @override
  String get tripMembersSharedDaysStops => '天數與站點';

  @override
  String get tripMembersSharedTimes => '時間與交通';

  @override
  String get tripMembersSharedTripNotes => '行程筆記';

  @override
  String get tripMembersSharedSpotFacts => '地點資訊';

  @override
  String get tripMembersOnlyYou => '只有你';

  @override
  String get tripMembersPrivateLibrary => '你的景點庫';

  @override
  String get tripMembersPrivateNotes => '我的筆記';

  @override
  String get tripMembersPrivatePhotos => '相片、造訪紀錄與相簿參考圖';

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
  String get tripMembersInvite => '邀請';

  @override
  String get tripMembersStopSharing => '停止共享';

  @override
  String get tripMembersLeaveTrip => '退出行程';

  @override
  String get tripMembersLeaveNote => '你會保留一份離開當下的行程副本，只是不再同步。';

  @override
  String tripMembersStopSharingTitle(String trip) {
    return '要停止共享「$trip」嗎？';
  }

  @override
  String get tripMembersFailStopSharing => '無法停止共享';

  @override
  String get tripMembersGalleryFrames => '自訂相簿參考圖';

  @override
  String get tripMembersGalleryFramesEditor =>
      '相簿參考圖會存在每支手機上，以免產生 Firebase Storage 流量費用。可以透過你自己的 Google 雲端硬碟同步，或離線分享精簡的參考圖檔案。';

  @override
  String get tripMembersGalleryFramesViewer =>
      '相簿參考圖會存在每支手機上。可以匯入其他成員分享的參考圖檔案，或離線分享你自己的本機參考圖。';

  @override
  String tripMembersFramesNotOnDrive(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '這支手機上有 $count 張參考圖還沒上傳到 Google 雲端硬碟。',
    );
    return '$_temp0';
  }

  @override
  String get tripMembersRemoveFromDrive => '從 Google 雲端硬碟移除我的參考圖';

  @override
  String tripMembersDownloadCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '下載 $count 張參考圖供離線使用',
    );
    return '$_temp0';
  }

  @override
  String get tripMembersDownloadFrames => '下載參考圖供離線使用';

  @override
  String get tripMembersImportFrames => '匯入本機參考圖';

  @override
  String tripMembersLeaveTitle(String trip) {
    return '要離開「$trip」嗎？';
  }

  @override
  String get tripMembersLeaveBody => '你會保留一份離開當下的行程副本，只是不再同步。之後要再加入，需要新的邀請。';

  @override
  String get tripMembersLeave => '離開';

  @override
  String get tripMembersFailLeave => '無法離開行程';

  @override
  String tripMembersLeft(String trip) {
    return '你已離開「$trip」，你的副本還在。';
  }

  @override
  String get tripMembersNobodyJoined => '還沒有其他人加入，所以行程會直接變回私人行程。';

  @override
  String tripMembersNameList(String names, String last) {
    return '$names和$last';
  }

  @override
  String get tripMembersNameSeparator => '、';

  @override
  String tripMembersKeepCopyThen(int count, String who) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$who會保留一份當時的行程副本，只是不再同步。',
    );
    return '$_temp0';
  }

  @override
  String tripMembersKeepCopyNow(int count, String who) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$who會保留一份目前的行程副本，只是不再同步。',
    );
    return '$_temp0';
  }

  @override
  String get tripMembersRoleOwner => '擁有者';

  @override
  String get tripMembersRoleEditor => '可編輯';

  @override
  String get tripMembersRoleViewer => '可檢視';

  @override
  String get tripMembersYou => '你';

  @override
  String tripMembersChangeRole(String name) {
    return '變更 $name 的權限';
  }

  @override
  String get tripMembersMakeViewOnly => '改為只能檢視';

  @override
  String get tripMembersAllowEditing => '允許編輯';

  @override
  String get tripMembersMakeOwner => '設為擁有者';

  @override
  String get tripMembersRemoveFromTrip => '從行程移除';

  @override
  String tripMembersFailChangeRole(String name) {
    return '無法變更 $name 的權限';
  }

  @override
  String tripMembersMakeOwnerTitle(String name) {
    return '要把 $name 設為擁有者嗎？';
  }

  @override
  String tripMembersMakeOwnerBody(String name) {
    return '$name 之後就能邀請成員、變更其他人的權限，以及停止共享。你會留在行程中，也還能編輯。';
  }

  @override
  String tripMembersFailMakeOwner(String name) {
    return '無法把 $name 設為擁有者';
  }

  @override
  String tripMembersRemoveTitle(String name) {
    return '要把 $name 從行程移除嗎？';
  }

  @override
  String tripMembersRemoveBody(String name) {
    return '$name 會保留一份目前的行程副本，但不再同步。';
  }

  @override
  String tripMembersFailRemove(String name) {
    return '無法移除 $name';
  }

  @override
  String get tripMembersInvitesLoadFailed => '無法載入你的邀請。';

  @override
  String get tripMembersInvites => '邀請';

  @override
  String tripMembersInviteUntil(String role, String date) {
    return '$role · 到 $date 為止';
  }

  @override
  String get tripMembersFailStopInvite => '無法停用邀請';

  @override
  String get tripMembersStopInvite => '停用';

  @override
  String tripMembersErrorOffline(String failed) {
    return '$failed。你好像離線了，這個動作需要網路連線。';
  }

  @override
  String tripMembersErrorTimeout(String failed) {
    return '$failed。伺服器沒有回應，請檢查網路連線後再試一次。';
  }

  @override
  String tripMembersErrorDenied(String failed) {
    return '$failed。你的帳號在這個行程中沒有權限這麼做。';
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
      other: '$count 個站點',
    );
    return '$_temp0';
  }

  @override
  String get plannerBackupDay => '備案日';

  @override
  String plannerBackupTitled(String title) {
    return '備案 · $title';
  }

  @override
  String get plannerBackup => '備案';

  @override
  String plannerFreeDaysBefore(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '前面空 $count 天',
    );
    return '$_temp0';
  }

  @override
  String get plannerNothingPlannedYet => '還沒有安排';

  @override
  String get plannerAddFromBacklog => '從待排加入';

  @override
  String get plannerRemoveDay => '刪除這一天';

  @override
  String get plannerAddStopsToDay => '加站點到這天';

  @override
  String get plannerAddStopsHint => '先把地點加進來，日期和時間可以之後再說。';

  @override
  String get plannerNothingPlannedForDay => '這天還沒有安排。';

  @override
  String get plannerPinnedDate => '已固定日期';

  @override
  String get plannerPinDay => '把這天固定在某個日期';

  @override
  String get plannerDayOptions => '這天的選項';

  @override
  String get plannerNameDay => '幫這天取名';

  @override
  String get plannerRenameDay => '重新命名這天';

  @override
  String get plannerMoveToBackup => '移到備案日';

  @override
  String get plannerAddToTripAsLast => '加到行程，當最後一天';

  @override
  String get plannerRemoveDayMoveFirst => '刪除這一天（先移走站點）';

  @override
  String get plannerMarkNotVisited => '標成還沒去';

  @override
  String get plannerMarkVisited => '標成去過了';

  @override
  String plannerGroupSummary(int count, int visited) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count 個站點',
    );
    return '$_temp0 · 去過 $visited';
  }

  @override
  String get plannerHideGroupStops => '收起站點';

  @override
  String get plannerShowGroupStops => '展開站點';

  @override
  String plannerMinutes(int minutes) {
    return '$minutes 分鐘';
  }

  @override
  String get plannerMovedStopToBacklogUnnamed => '已把站點移到待排。';

  @override
  String plannerMovedToBacklog(String name) {
    return '已把「$name」移到待排。';
  }

  @override
  String plannerMovedGroupToBacklog(int count, String group) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '已把「$group」（$count 個站點）移到待排。',
    );
    return '$_temp0';
  }

  @override
  String get plannerRemoveDayNotEmpty => '請先移走這天的站點，或放回待排。';

  @override
  String plannerRemovedDay(String day) {
    return '已刪除$day。';
  }

  @override
  String plannerLoadFailed(String error) {
    return '載入不了行程：$error';
  }

  @override
  String get plannerTripDeleted => '這趟行程已刪除。';

  @override
  String plannerSwappedDays(String first, String second) {
    return '已對調$first和$second。';
  }

  @override
  String get plannerBackupDayAdded => '已把備案日加進行程。';

  @override
  String plannerMovedDayToBackup(String day) {
    return '已把$day移到備案日。';
  }

  @override
  String plannerNameDayTitle(String day) {
    return '幫$day取名';
  }

  @override
  String plannerRenameDayTitle(String day) {
    return '重新命名$day';
  }

  @override
  String get plannerDayNameHint => '例如「宇治」或「雨天備案」。留空就會拿掉名字。';

  @override
  String get plannerAddDayShort => '＋ 一天';

  @override
  String get plannerBacklog => '待排';

  @override
  String get plannerPreviousDay => '前一天';

  @override
  String get plannerNextDay => '後一天';

  @override
  String get plannerDropToBacklog => '放到這裡就會移到待排';

  @override
  String plannerAddDayN(int n) {
    return '新增第 $n 天';
  }

  @override
  String get plannerNewDayNoDate => '行程有開始日期後，這天就會有日期。';

  @override
  String plannerNewDayDate(String date) {
    return '會是 $date。';
  }

  @override
  String get plannerAddBackupDay => '新增備案日';

  @override
  String get plannerDropForNewDay => '或把站點拖到這裡，用它開新的一天。';

  @override
  String get plannerAllPlanned => '都排好了';

  @override
  String plannerNotPlannedCount(int count) {
    return '$count 個還沒排';
  }

  @override
  String get plannerBacklogEditHint => '長按站點，拖到某一天。';

  @override
  String get plannerBacklogHint => '這趟行程裡還沒排進某一天的站點。';

  @override
  String get plannerGridEditHint => '長按一天、放到另一天上就能對調。日期留在原位，固定日期的天不會動。';

  @override
  String get plannerDropToAddToTrip => '放下就加進行程';

  @override
  String get plannerBackupDays => '備案日';

  @override
  String get plannerNoBackupDays => '沒有備案日。';

  @override
  String get plannerDropToMakeBackup => '放下就變成備案日';

  @override
  String get plannerPinnedDayStays => '固定日期的天不會移動。要移動的話，請在單日檢視取消固定。';

  @override
  String get plannerNothingPlanned => '沒有安排';

  @override
  String plannerMoreLines(int count) {
    return '還有 $count 個';
  }

  @override
  String get plannerNotOnDay => '還沒排進某一天';

  @override
  String plannerStopNumber(int n) {
    return '第 $n 站';
  }

  @override
  String plannerTimeRangeFixed(String range) {
    return '$range（固定時間）';
  }

  @override
  String get plannerOwnSpot => '你自己加的地點';

  @override
  String plannerSpotFrom(String source) {
    return '來源：$source';
  }

  @override
  String get plannerFactWhen => '時間';

  @override
  String get plannerFactGroup => '群組';

  @override
  String plannerTookOutOfGroup(String name, String group) {
    return '已把「$name」移出「$group」。';
  }

  @override
  String get plannerTakeOutOfGroup => '移出群組';

  @override
  String get plannerFactTime => '時間';

  @override
  String get plannerAddTime => '加上時間（可不填）';

  @override
  String get plannerFactStarts => '開始';

  @override
  String get plannerStartFixed => '固定';

  @override
  String get plannerStartOfDay => '一天的開始';

  @override
  String get plannerStartAfterPrevious => '接在前一站之後';

  @override
  String get plannerChangeTime => '更改';

  @override
  String get plannerSetTime => '設定時間';

  @override
  String get plannerClearFixedTime => '取消固定時間';

  @override
  String plannerStartsTooEarly(String time) {
    return '前一站還沒結束（$time）就開始了。';
  }

  @override
  String get plannerFactStay => '停留';

  @override
  String get plannerStayShorter => '少 5 分鐘';

  @override
  String get plannerStayLonger => '多 5 分鐘';

  @override
  String get plannerFactTravel => '移動';

  @override
  String get plannerTravelLess => '移動少 5 分鐘';

  @override
  String get plannerTravelMore => '移動多 5 分鐘';

  @override
  String plannerTravelToNext(int minutes) {
    return '到下一站 $minutes 分鐘';
  }

  @override
  String get plannerFactTripNote => '行程筆記';

  @override
  String get plannerFactAddress => '地址';

  @override
  String get plannerFactAbout => '介紹';

  @override
  String get plannerFactGettingThere => '交通';

  @override
  String get plannerFactHours => '營業時間';

  @override
  String get plannerOpenStopPage => '打開站點頁面';

  @override
  String get plannerMoveToBacklog => '移到待排';

  @override
  String get plannerRemoveFromTrip => '從行程移除';

  @override
  String get plannerMovesWithGroup => '它會跟著群組一起移動。要單獨移動，請先移出群組。';

  @override
  String get plannerAddToDay => '加到某一天';

  @override
  String get plannerMoveToAnotherDay => '移到別天';

  @override
  String plannerMovedToDay(String name, String day) {
    return '已把「$name」移到$day。';
  }

  @override
  String plannerRemoveStopTitle(String name) {
    return '移除「$name」？';
  }

  @override
  String get plannerRemoveStopBody => '行程中的所有人都會看不到它。你的景點庫不受影響。';

  @override
  String plannerRemoveStopBodyOnDay(String day) {
    return '行程中的所有人都會看不到它，也會從$day拿掉。你的景點庫不受影響。';
  }

  @override
  String plannerRemovedStop(String name) {
    return '已移除「$name」。';
  }

  @override
  String get plannerStartTime => '開始時間';

  @override
  String plannerPinPickBetween(String from, String to) {
    return '請選 $from 到 $to 之間的日期。';
  }

  @override
  String plannerPinPickFrom(String date) {
    return '請選 $date 或之後的日期。';
  }

  @override
  String plannerPinPickUntil(String date) {
    return '請選 $date 或之前的日期。';
  }

  @override
  String get plannerPinPickAny => '任何日期都可以。';

  @override
  String plannerPinNextPinned(String day, String date) {
    return '$day固定在 $date，中間的每一天都需要有自己的日期。';
  }

  @override
  String plannerPinPickerHelp(String day) {
    return '把$day固定在';
  }

  @override
  String plannerDayPinned(String day, String date) {
    return '$day已固定在 $date。';
  }

  @override
  String plannerChangePinTitle(String day) {
    return '更改$day的日期';
  }

  @override
  String plannerPinTitle(String day) {
    return '把$day固定在某個日期';
  }

  @override
  String get plannerPinExplain => '固定日期的天會保留日期、不會移動，適合活動或預約。之後的天會從那個日期接著排。';

  @override
  String get plannerPinRangeEmpty => '這天現在沒辦法固定。';

  @override
  String plannerDayUnpinned(String day) {
    return '$day已取消固定。';
  }

  @override
  String get plannerUnpin => '取消固定';

  @override
  String get plannerPickDate => '選日期';

  @override
  String plannerAddToDayTitle(String day) {
    return '加到$day';
  }

  @override
  String get plannerBacklogEmpty => '這趟行程的站點都排好了。可以從景點庫加地點，或在地圖上選新地點。';

  @override
  String get plannerErrorNegativeStay => '停留時間不能是負的。';

  @override
  String get plannerErrorNegativeTime => '時間不能是負的。';

  @override
  String get plannerErrorNegativeTravel => '移動時間不能是負的。';

  @override
  String get plannerErrorPinnedDay => '固定日期的天不會移動，請先取消固定。';

  @override
  String get homeFloatFrameTooltip => '在其他應用程式上懸浮顯示參考圖';

  @override
  String homeLoadTripsFailed(String error) {
    return '無法載入行程：$error';
  }

  @override
  String homeLoadTripFailed(String error) {
    return '無法載入這趟行程：$error';
  }

  @override
  String homeTodayHeader(String date) {
    return '今天 · $date';
  }

  @override
  String homeDayOfTotal(int day, int total) {
    return '第 $day 天／共 $total 天';
  }

  @override
  String homeVisitedCount(int done, int total) {
    return '已造訪 $done／$total';
  }

  @override
  String get homeNoDayToday => '這趟行程今天沒有排定日程。';

  @override
  String homeNothingPlannedDay(int day) {
    return '第 $day 天尚未安排行程。';
  }

  @override
  String get homeShootWithoutPlan => '沒有排行程也可以直接拍攝。';

  @override
  String get homeOpenPlan => '開啟行程表';

  @override
  String get homePlanThisDay => '規劃這一天';

  @override
  String get homeOpenMap => '開啟地圖';

  @override
  String get homeEveryStopDone => '今天的景點已全部完成。';

  @override
  String homeStopDoneSnack(String name) {
    return '已完成「$name」';
  }

  @override
  String homeNextStopTag(int number) {
    return '$number · 下一站';
  }

  @override
  String get homeTakePhoto => '拍照';

  @override
  String get homeMarkDone => '標記完成';

  @override
  String get homeNextTripNoDates => '下一趟行程 · 尚未設定日期';

  @override
  String get homeRecentTripYesterday => '近期行程 · 昨天';

  @override
  String homeRecentTripDaysAgo(int days) {
    return '近期行程 · $days 天前';
  }

  @override
  String get homeNextTripTomorrow => '下一趟行程 · 明天';

  @override
  String homeNextTripInDays(int days) {
    return '下一趟行程 · $days 天後';
  }

  @override
  String homeTripDayStopSummary(int days, int stops) {
    return '$days 天 · $stops 個景點';
  }

  @override
  String homeSingleDay(int day) {
    return '第 $day 天';
  }

  @override
  String homeDayRange(int start, int end) {
    return '第 $start–$end 天';
  }

  @override
  String homeDaysNotPlanned(String days) {
    return '$days 尚未規劃';
  }

  @override
  String get homeViewTrip => '檢視行程';

  @override
  String get homeContinuePlanning => '繼續規劃';

  @override
  String get homePlanPilgrimageTitle => '規劃聖地巡禮';

  @override
  String get homePlanPilgrimageBody => '把動畫景點收進你的景點庫，再逐日安排行程。';

  @override
  String get homePlanTripButton => '建立行程';

  @override
  String get homeImportAnitabi => '從 Anitabi 匯入';

  @override
  String homePhotosToEditCount(int count) {
    return '$count 張相片待編輯';
  }

  @override
  String get homePhotosToEditSubtitle => '於現場直接保留的原圖';

  @override
  String get homeNearYouTitle => '附近景點';

  @override
  String get homeNearShowPlaces => '顯示附近的景點庫地點';

  @override
  String get homeNearNoLocation => '無法取得你的目前位置。';

  @override
  String get homeNearTryAgain => '重試';

  @override
  String get homeNearEmpty => '3 公里內沒有景點庫中的地點。';

  @override
  String get homeNearTakePhotoTooltip => '在這裡拍照';

  @override
  String get photosDayToday => '今天';

  @override
  String get photosDayYesterday => '昨天';

  @override
  String get photosSemanticFallback => '一張相片';

  @override
  String get photosSemanticEdited => '已編輯';

  @override
  String get photosSemanticToEdit => '待編輯';

  @override
  String get photoTitleFallback => '相片';

  @override
  String photoLoadFailed(String error) {
    return '無法載入這張相片：$error';
  }

  @override
  String get photoDeleted => '這張相片已被刪除。';

  @override
  String get photoPanelEdited => '已編輯';

  @override
  String get photoPanelYourShot => '你的拍攝';

  @override
  String get photoPanelFrame => '參考圖';

  @override
  String get photoDetailKeptAsIs => '保留原圖';

  @override
  String get photoOpenPlace => '開啟景點頁';

  @override
  String get photoEdit => '編輯';

  @override
  String get authTagline => '探索世界，從這裡開啟你的完美旅程。';

  @override
  String get authSignInWithGoogle => '使用 Google 登入';

  @override
  String get authWaitingBrowserSignIn => '正在等待瀏覽器完成登入…';

  @override
  String get authSigningInDots => '正在登入…';

  @override
  String get authCancelling => '正在取消…';

  @override
  String get authCancelSignIn => '取消登入';

  @override
  String get authDesktopPreviewNotice => '桌面版雲端同步目前為預覽功能。不登入也能離線使用所有規劃與地圖功能。';

  @override
  String get authSignInTimedOut => '登入逾時，請再試一次。';

  @override
  String authSignInFailed(String error) {
    return '登入失敗：$error';
  }

  @override
  String get sharingRoleOwner => '擁有者';

  @override
  String get sharingRoleCanEdit => '可編輯';

  @override
  String get sharingRoleCanView => '僅檢視';

  @override
  String get sharingActionCreateInvite => '建立邀請';

  @override
  String get sharingActionStopInvite => '停用邀請';

  @override
  String sharingErrorOffline(String doing) {
    return '無法$doing。目前似乎處於離線狀態，這項操作需要網路連線。';
  }

  @override
  String sharingErrorTimeout(String doing) {
    return '無法$doing。伺服器沒有回應，請檢查網路連線後再試一次。';
  }

  @override
  String sharingErrorPermissionDenied(String doing) {
    return '無法$doing。你的帳號沒有權限在這趟行程中執行此操作。';
  }

  @override
  String sharingErrorGeneric(String doing, String error) {
    return '無法$doing：$error';
  }

  @override
  String sharingInviteShareMessage(
    String tripTitle,
    String link,
    String code,
    String expires,
  ) {
    return '在 Trip Planner 加入「$tripTitle」：$link\n或在 App 中輸入代碼 $code。有效期限至 $expires。';
  }

  @override
  String get sharingSignedOutNotice => '你已登出。請登入以同步這趟行程、查看成員，或退出行程。';

  @override
  String get sharingTryAgain => '再試一次';

  @override
  String get sharingNoDatesYet => '尚未設定日期';

  @override
  String sharingFromDate(String date) {
    return '從 $date 起';
  }

  @override
  String sharingStopCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count 個停留點',
      zero: '尚無停留點',
    );
    return '$_temp0';
  }

  @override
  String get webJoinInAppTitle => '請在 Chrome 或 Safari 中開啟';

  @override
  String get webJoinInAppBody =>
      'Google 不允許在 App 內建瀏覽器（如 LINE 或 Instagram）中登入。請複製連結並在瀏覽器中開啟。';

  @override
  String get webJoinCopyLink => '複製連結';

  @override
  String get webJoinAndroidTitle => '已安裝 Android 版 App？';

  @override
  String get webJoinAndroidBody => '改在 App 中加入。如果尚未安裝，這會開啟下載頁面。';

  @override
  String get webJoinOpenInApp => '在 App 中開啟';

  @override
  String get webJoinGetApk => '下載 APK';

  @override
  String get webJoinLinkCopied => '已複製連結。請貼到 Chrome 或 Safari 中開啟。';

  @override
  String inviteSheetTitle(String tripTitle) {
    return '邀請加入「$tripTitle」';
  }

  @override
  String get inviteSheetRolePrompt => '對方可以做什麼？';

  @override
  String get inviteSheetRoleEdit => '編輯';

  @override
  String get inviteSheetRoleEditSubtitle => '新增、移動與移除停留點，以及修改時間與行程筆記。';

  @override
  String get inviteSheetRoleViewOnly => '僅檢視';

  @override
  String get inviteSheetRoleViewOnlySubtitle => '即時查看行程更新，但無法編輯。';

  @override
  String get inviteSheetFirstInviteNote =>
      '這是這趟行程的第一個邀請，因此它的天數、停留點與行程筆記現在會上傳至雲端。你的地點庫、個人筆記、照片與圖庫參考圖仍只保留在這支手機上（如需分享自訂參考圖，請在「成員」分頁使用「分享本機參考圖」）。';

  @override
  String get inviteSheetCreateButton => '建立邀請';

  @override
  String get inviteSheetExpiryHint => '邀請有效期限為 7 天，任何持有連結或代碼的人都可使用。你可以隨時停用。';

  @override
  String inviteSheetWorksUntil(String date) {
    return '有效至 $date';
  }

  @override
  String get inviteSheetCodeLabel => '代碼';

  @override
  String get inviteSheetCopyCodeTooltip => '複製代碼';

  @override
  String get inviteSheetQrSemantics => '邀請連結的 QR Code';

  @override
  String get inviteSheetQrHint => '用手機相機掃描即可開啟邀請。';

  @override
  String get inviteSheetCopyLinkTooltip => '複製連結';

  @override
  String get inviteSheetShareButton => '分享邀請';

  @override
  String get inviteSheetStopButton => '停用此邀請';

  @override
  String get inviteSheetSignInTitle => '登入即可邀請夥伴';

  @override
  String get inviteSheetSignInBody =>
      '共用行程會連結至你的 Google 帳號，讓其他人知道是誰邀請他們。登入後會直接回到這趟行程。';

  @override
  String inviteSheetShareSubject(String tripTitle) {
    return '加入 $tripTitle';
  }

  @override
  String get joinTripTitle => '加入行程';

  @override
  String get joinTripInviteTitle => '邀請';

  @override
  String get joinTripFallbackTrip => '這趟行程';

  @override
  String get joinTripFallbackInviter => '邀請你的人';

  @override
  String get joinTripEnterAnotherCode => '輸入其他代碼';

  @override
  String joinTripJoiningTitle(String tripTitle) {
    return '正在加入 $tripTitle';
  }

  @override
  String get joinTripJoiningSubtitle => '正在取得天數與停留點…';

  @override
  String joinTripJoinedTitle(String tripTitle) {
    return '已加入 $tripTitle';
  }

  @override
  String get joinTripJoinedSlowSubtitle => '天數與停留點下載完成後，就會顯示在「我的行程」中。';

  @override
  String get joinTripGoToMyTrips => '前往我的行程';

  @override
  String get joinTripFinding => '正在尋找行程…';

  @override
  String get joinTripCheckingMembership => '正在確認你是否已加入…';

  @override
  String get joinTripOfflineTitle => '你目前離線';

  @override
  String get joinTripOfflineBody => '尋找並加入行程需要網路連線。加入後就能離線使用。';

  @override
  String get joinTripAlreadyInTitle => '你已在這趟行程中';

  @override
  String joinTripAlreadyInBody(String tripTitle) {
    return '「$tripTitle」已在你的行程中。';
  }

  @override
  String get joinTripOpenTrip => '開啟行程';

  @override
  String get joinTripExpiredTitle => '此邀請已過期';

  @override
  String joinTripExpiredBody(String inviter) {
    return '邀請有效期限為 7 天，請向 $inviter 索取新的邀請。';
  }

  @override
  String get joinTripStoppedTitle => '此邀請已停用';

  @override
  String joinTripStoppedBody(String inviter) {
    return '行程中的成員停用了這份邀請。如果仍想加入，請向 $inviter 索取新的邀請。';
  }

  @override
  String get joinTripNotFoundTitle => '找不到此邀請';

  @override
  String get joinTripNotFoundBody => '連結可能不完整。請索取新的連結，或直接輸入代碼。';

  @override
  String get joinTripEnterCode => '輸入代碼';

  @override
  String get joinTripLoadFailedTitle => '無法載入此邀請';

  @override
  String get joinTripJoinFailedTitle => '無法加入行程';

  @override
  String get joinTripLoadErrorBody => '過程中發生錯誤，請稍後再試一次。';

  @override
  String joinTripSignInTitle(String tripTitle) {
    return '登入即可加入 $tripTitle';
  }

  @override
  String get joinTripSignInBody =>
      '共用行程會連結至你的 Google 帳號，讓其他人知道是誰加入了。登入後會直接回到這份邀請。';

  @override
  String get joinTripSigningIn => '正在登入…';

  @override
  String get joinTripCodeNotFoundError => '沒有符合此代碼或連結的邀請，請檢查後再試一次。';

  @override
  String get joinTripLookupFailedError => '無法查詢，請稍後再試一次。';

  @override
  String get joinTripEnterCodePrompt => '請輸入邀請中的代碼。';

  @override
  String get joinTripCodeLabel => '邀請代碼';

  @override
  String get joinTripCodeHelper => '共 6 碼英數字。代碼不包含 0、O、1 與 I，避免混淆。';

  @override
  String get joinTripFindButton => '尋找行程';

  @override
  String get joinTripOrDivider => '或';

  @override
  String get joinTripPasteLink => '貼上邀請連結';

  @override
  String get joinTripQrHint => '有 QR Code 嗎？用手機相機掃描即可在這裡開啟邀請。';

  @override
  String joinTripInvitedToEdit(String inviter) {
    return '$inviter 邀請你共同編輯';
  }

  @override
  String joinTripInvitedToView(String inviter) {
    return '$inviter 邀請你檢視行程';
  }

  @override
  String joinTripWorksUntil(String date) {
    return '邀請有效期限至 $date';
  }

  @override
  String get joinTripPermEdit => '你可以新增、移動與移除停留點，並修改時間與行程筆記。';

  @override
  String get joinTripPermView => '你可以即時查看行程更新，但無法編輯。';

  @override
  String get joinTripPermSync => '變更會即時同步給行程中的所有人。';

  @override
  String get joinTripPermPrivate => '你的地點庫、個人筆記與照片仍保持私密。';

  @override
  String get joinTripJoinButton => '加入行程';

  @override
  String get joinTripNotNow => '暫不加入';

  @override
  String get joinTripClipboardEmpty => '剪貼簿中沒有邀請連結或代碼。';

  @override
  String get photosToEditTitle => '待編輯照片';

  @override
  String get photosToEditIntro => '這些是現場原樣留存的照片。可以在這裡編輯，或直接保留原樣。';

  @override
  String photosToEditSelectedCount(int count) {
    return '已選取 $count 張';
  }

  @override
  String photosToEditKeepAction(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '保留原樣',
    );
    return '$_temp0';
  }

  @override
  String get photosToEditKeepOneTooltip => '保留原樣';

  @override
  String photosToEditKeptSnackbar(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '已將 $count 張照片保留原樣。',
      one: '已保留原樣。',
    );
    return '$_temp0';
  }

  @override
  String get photosToEditUndo => '復原';

  @override
  String get photosToEditToday => '今天';

  @override
  String get photosToEditYesterday => '昨天';

  @override
  String get photosToEditFallbackTitle => '一張照片';

  @override
  String get photosToEditWithFrame => '附參考圖';

  @override
  String get photosToEditEmptyTitle => '沒有待編輯的照片';

  @override
  String get photosToEditEmptyBody => '在現場留存的照片會先放在這裡，直到你編輯完成或選擇保留原樣。';

  @override
  String get shootHereTitle => '在這裡拍攝';

  @override
  String get shootHereRefreshTooltip => '重新定位';

  @override
  String get shootHereWithoutPlace => '不指定地點直接拍攝';

  @override
  String get shootHereAnotherPlace => '其他地點的參考圖';

  @override
  String get shootHereFromGallery => '從相簿選擇參考圖';

  @override
  String get shootHereNoReference => '不使用參考圖';

  @override
  String get shootHereLocating => '正在定位你的位置…';

  @override
  String get shootHereLookingNearby => '正在尋找附近地點…';

  @override
  String shootHereLoadFailed(String error) {
    return '無法查詢附近地點：$error';
  }

  @override
  String shootHereRoughAccuracy(int meters) {
    return '目前定位精度較粗略（±$meters 公尺），可能會有遺漏的地點。';
  }

  @override
  String shootHereWithRoughAccuracy(String message, String rough) {
    return '$message$rough';
  }

  @override
  String shootHereNothingOnTrip(String radius) {
    return '$radius 內沒有行程或景點庫中的地點。';
  }

  @override
  String shootHereNothingSaved(String radius) {
    return '$radius 內沒有已儲存的地點。';
  }

  @override
  String shootHereOpeningCamera(String name) {
    return '正在為「$name」開啟相機…';
  }

  @override
  String shootHereNoneTodayStops(String radius) {
    return '$radius 內沒有今天的行程停留點。';
  }

  @override
  String shootHereTodayStopsCount(int count, String radius) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$radius 內有 $count 個今天的停留點，依距離由近到遠排列。',
      one: '$radius 內有 1 個今天的停留點。',
    );
    return '$_temp0';
  }

  @override
  String shootHerePlacesCount(int count, String radius) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$radius 內有 $count 個地點，依距離由近到遠排列。',
      one: '$radius 內有 1 個地點。',
    );
    return '$_temp0';
  }

  @override
  String get shootHereNotThisPlace => '不是這個地點';

  @override
  String shootHereOtherPlacesNearby(int count) {
    return '附近的其他地點（$count）';
  }

  @override
  String get shootHereInTrip => '行程中';

  @override
  String shootHereDayNumber(int day) {
    return '第 $day 天';
  }

  @override
  String get shootHereLocationOff => '定位服務已關閉，無法尋找你周圍的地點。你仍可使用下方方式拍攝。';

  @override
  String get shootHereLocationDenied => '允許存取位置以查看你周圍的地點。你仍可使用下方方式拍攝。';

  @override
  String get shootHereLocationDeniedForever =>
      'Trip Planner 的位置權限已關閉。請在應用程式設定中開啟以查看附近地點，或直接使用下方方式拍攝。';

  @override
  String get shootHereNoFix => '無法取得目前位置，請到空曠處再試一次。';

  @override
  String get shootHereAllow => '允許';

  @override
  String get shootHereNoFrameYet => '尚無參考圖';

  @override
  String get cameraOpenSettings => '開啟設定';

  @override
  String get cameraTryAgain => '再試一次';

  @override
  String get captureFramesFromWhichPlace => '要使用哪個地點的參考圖？';

  @override
  String get captureSavePhotoTo => '將照片儲存到';

  @override
  String get captureSearchPlacesHint => '搜尋地點、作品、標籤';

  @override
  String get captureNoPlace => '不指定地點';

  @override
  String get captureNoPlaceSubtitle => '僅儲存到手機相簿';

  @override
  String get captureNewPlace => '新增地點';

  @override
  String get captureNewPlaceSubtitle => '先加入景點庫，再將照片儲存在該地點';

  @override
  String get captureLibraryEmpty => '你的景點庫還沒有地點。';

  @override
  String captureNoPlaceMatch(String query) {
    return '找不到符合「$query」的地點。';
  }

  @override
  String get capturePlacesOnTodaysTrip => '今天的行程';

  @override
  String get capturePlacesAll => '所有地點';

  @override
  String captureFrameCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count 張參考圖',
    );
    return '$_temp0';
  }

  @override
  String get captureNoFramesForPlace => '這個地點還沒有動漫參考圖，請先到地點頁面新增。';

  @override
  String get captureWhichFrame => '要使用哪張參考圖？';

  @override
  String get captureAnimeFrameFallback => '動漫參考圖';

  @override
  String get captureFrameFileMissing => '這支手機上找不到該參考圖檔案。';

  @override
  String get cameraFloatShown =>
      '參考圖已懸浮在其他 App 上方，現在可切換到相機拍攝。點兩下可縮成小圓點；點一下顯示 ✕ 即可關閉。';

  @override
  String get cameraFloatFailed => '無法顯示懸浮參考圖。';

  @override
  String cameraPickImageFailed(String error) {
    return '無法選取圖片：$error';
  }

  @override
  String get cameraFrameNotOnPhone => '這張參考圖尚未下載到手機上，請在連網後再試一次。';

  @override
  String get cameraRefIntroCamera =>
      '參考圖會以可拖曳與縮放的小視窗懸浮在相機上方。點一下可調透明度，點兩下可縮成小圓點。';

  @override
  String get cameraRefIntroFloat =>
      '在關閉之前，參考圖會一直懸浮在所有 App 上方，讓你用自己的相機盡情拍攝。點兩下可縮成小圓點。';

  @override
  String get cameraRefThisPlaceFrames => '此地點的動漫參考圖';

  @override
  String get cameraRefAPlaceFrames => '景點庫中的動漫參考圖';

  @override
  String get cameraRefPickFromGallery => '從相簿選擇參考圖';

  @override
  String get cameraRefNoRefSubtitle => '直接開啟相機，之後也能在編輯器中補選參考圖。';

  @override
  String get cameraOverlayTitleFloat => '要將參考圖懸浮在其他 App 上方嗎？';

  @override
  String get cameraOverlayTitleCamera => '要將參考圖懸浮在相機上方嗎？';

  @override
  String get cameraOverlayBodyFloat =>
      '請為 Trip Planner 開啟「顯示在其他應用程式上層」權限後再試一次。';

  @override
  String get cameraOverlayBodyCamera =>
      '請為 Trip Planner 開啟「顯示在其他應用程式上層」權限後，再重新開啟相機。';

  @override
  String get cameraOverlayRestrictedNote =>
      '若 Android 提示設定受限（「應用程式存取遭到拒絕」）：請開啟「應用程式資訊」，點選右上角 ⋮ 選擇「允許受限制的設定」，再回來開啟權限。從下載檔安裝的 App 都會需要這個步驟。';

  @override
  String get cameraOverlayWithoutNote => '不開啟也能拍攝——拍完任意張數後按返回，就能對照參考圖挑選要保留的照片。';

  @override
  String get cameraOverlayShootWithout => '不懸浮直接拍攝';

  @override
  String get cameraOverlayAppInfo => '應用程式資訊';

  @override
  String cameraUnavailable(String error) {
    return '無法使用相機：$error';
  }

  @override
  String get shotPlanFallbackIt => '此地點';

  @override
  String get shotPlanFallbackThisPlace => '這個地點';

  @override
  String shotPlanMarkedDone(String name) {
    return '已將「$name」標記為完成。';
  }

  @override
  String shotPlanMarkedNotDone(String name) {
    return '已將「$name」改回未完成。';
  }

  @override
  String shotPlanAddedToDay(String name, int day) {
    return '已將「$name」加入第 $day 天。';
  }

  @override
  String shotPlanAddedToDayDone(String name, int day) {
    return '已將「$name」加入第 $day 天並標記完成。';
  }

  @override
  String shotPlanUpdateFailed(String tripTitle, String error) {
    return '無法更新「$tripTitle」：$error';
  }

  @override
  String shotPlanProgress(int shot, int total) {
    String _temp0 = intl.Intl.pluralLogic(
      total,
      locale: localeName,
      other: '已拍 $shot / $total 張參考圖',
    );
    return '$_temp0';
  }

  @override
  String shotPlanPlannedForDay(int day) {
    return '排定於第 $day 天';
  }

  @override
  String shotPlanMarkDone(String name) {
    return '將「$name」標記為完成';
  }

  @override
  String shotPlanAddToDay(String name, int day) {
    return '將「$name」加入第 $day 天';
  }

  @override
  String get shotPlanNotInTrip => '尚未加入此行程';

  @override
  String get shotPlanNotOnDay => '尚未安排到某一天';

  @override
  String get shotPlanMarkItDone => '同時標記為完成';

  @override
  String shotSeriesPartialSave(int saved, int total) {
    return '僅儲存了 $saved / $total 張，請再試一次。';
  }

  @override
  String shotSeriesPartialSaveError(int saved, int total, String error) {
    return '僅儲存了 $saved / $total 張：$error。請再試一次。';
  }

  @override
  String get shotSeriesFallbackPlace => '該地點';

  @override
  String shotSeriesSavedGallery(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '已將 $count 張照片儲存到相簿。',
      one: '已將照片儲存到相簿。',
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
      other: '已將 $count 張照片儲存到「$placeName」，但無法儲存至相簿：$error',
      one: '已將照片儲存到「$placeName」，但無法儲存至相簿：$error',
    );
    return '$_temp0';
  }

  @override
  String shotSeriesSavedPlace(int count, String placeName) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '已將 $count 張照片儲存到「$placeName」。',
      one: '已將照片儲存到「$placeName」。',
    );
    return '$_temp0';
  }

  @override
  String shotSeriesSavedPlaceAndGallery(int count, String placeName) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '已將 $count 張照片儲存到「$placeName」與相簿。',
      one: '已將照片儲存到「$placeName」與相簿。',
    );
    return '$_temp0';
  }

  @override
  String shotSeriesDiscardTitle(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '要捨棄這 $count 張照片嗎？',
      one: '要捨棄這張照片嗎？',
    );
    return '$_temp0';
  }

  @override
  String get shotSeriesDiscardBody => '在挑選前照片只暫存在這裡，捨棄將會刪除它們。';

  @override
  String get shotSeriesDiscardButton => '捨棄';

  @override
  String shotSeriesFrameOf(int index, int total) {
    return '第 $index / $total 張參考圖';
  }

  @override
  String get shotSeriesFrameSingle => '參考圖';

  @override
  String get shotSeriesTitleFallback => '拍攝成果';

  @override
  String shotSeriesShotCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count 張照片',
    );
    return '$_temp0';
  }

  @override
  String get shotSeriesOpeningCamera => '正在開啟相機…';

  @override
  String shotSeriesReopeningCamera(String countLabel) {
    return '$countLabel · 正在重新開啟相機…';
  }

  @override
  String shotSeriesTapToKeep(String countLabel) {
    return '$countLabel · 點選要保留的照片';
  }

  @override
  String shotSeriesShotOf(int index, int total) {
    return '第 $index / $total 張';
  }

  @override
  String get shotSeriesTakeMore => '再拍一張';

  @override
  String get shotSeriesPickToKeep => '選擇要保留的照片';

  @override
  String shotSeriesKeepCount(int count) {
    return '保留 $count 張';
  }

  @override
  String get shotSeriesKept => '已選取保留';

  @override
  String get shotSeriesNotKept => '未選取';

  @override
  String get cameraDesktopUnsupported => '動漫相機僅支援手機與網頁瀏覽器。';

  @override
  String get cameraNotFound => '找不到相機。';

  @override
  String cameraError(String error) {
    return '相機錯誤：$error';
  }

  @override
  String cameraCaptureFailed(String error) {
    return '拍攝失敗：$error';
  }

  @override
  String cameraScreenCropFailed(String error) {
    return '滿版裁切失敗，改用原圖：$error';
  }

  @override
  String cameraFlashUnavailable(String error) {
    return '無法使用閃光燈：$error';
  }

  @override
  String cameraZoomUnavailable(String error) {
    return '無法縮放：$error';
  }

  @override
  String get cameraUseBrowserPicker => '改用瀏覽器相機／選取照片';

  @override
  String get cameraGoBack => '返回';

  @override
  String cameraPickerFailed(String error) {
    return '無法開啟照片選擇器：$error';
  }

  @override
  String get cameraRefLoadFailed => '無法載入參考圖';

  @override
  String get cameraFrameModeNative => '原比例';

  @override
  String get cameraFrameModeFill => '滿版';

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

  @override
  String get cutoutTitle => '人物去背';

  @override
  String get cutoutWebUnavailable =>
      '裝置端 AI 人物去背功能需在 Android、iOS 或桌面版 App 中使用。';

  @override
  String get cutoutUseAction => '使用去背圖';

  @override
  String get cutoutReadyHint => '可先框選目標範圍，再點選「開始去背」。';

  @override
  String get cutoutModelReadyHint => '模型已就緒。可先框選目標範圍，再點選「開始去背」。';

  @override
  String cutoutDownloadFailed(String error) {
    return '下載失敗：$error\n請檢查網路連線，或改用 ML Kit 引擎（無需下載模型）。';
  }

  @override
  String get cutoutRunningIsnet => '正在執行 isnet-anime 去背…';

  @override
  String get cutoutDoneHint => '完成——可微調邊緣，或用新增／擦除筆刷修補細節。';

  @override
  String cutoutFailed(String error) {
    return '去背失敗：$error';
  }

  @override
  String get cutoutDownloadingModel => '正在下載 AI 模型…';

  @override
  String cutoutDownloadingModelProgress(int percent) {
    return '正在下載 AI 模型… $percent%';
  }

  @override
  String get cutoutDownloadModelButton => '下載 AI 模型（約 176 MB）';

  @override
  String get cutoutDownloadModelNote => 'isnet 引擎僅需下載一次；也可改用 ML Kit 引擎（免下載）。';

  @override
  String get cutoutAction => '開始去背';

  @override
  String get cutoutToolBox => '框選';

  @override
  String get cutoutToolAdd => '新增';

  @override
  String get cutoutToolErase => '擦除';

  @override
  String get cutoutClearBox => '清除選框';

  @override
  String get cutoutClearBrush => '清除筆刷';

  @override
  String get cutoutEdgeRefine => '修毛邊';

  @override
  String get cutoutGuidedFilter => '導向濾波（貼合邊緣）';

  @override
  String get cutoutKeepMore => '多保留';

  @override
  String get cutoutFillHoles => '填補空洞';

  @override
  String get cutoutFeather => '羽化';

  @override
  String get cutoutMlkitSegmentingSelection => '正在分析框選範圍…';

  @override
  String get cutoutMlkitSegmentingWhole => '正在分析整張圖片…';

  @override
  String get cutoutMlkitNoSubjects => '未偵測到主體——請縮小框選範圍再試。';

  @override
  String cutoutMlkitSubjectsFound(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '偵測到 $count 個主體——請點選下方項目。',
    );
    return '$_temp0';
  }

  @override
  String get cutoutMlkitModelDownloading =>
      'Google ML Kit 正在背景下載去背模型——請稍候幾秒後重試。';

  @override
  String cutoutMlkitFailed(String error) {
    return '去背失敗：$error';
  }

  @override
  String get cutoutErode => '內縮';

  @override
  String get driveQualityIntro => '適用於你透過 Google 雲端硬碟分享到行程的參考圖，行程成員會看到此畫質的圖片。';

  @override
  String get driveQualityOriginalLabel => '原始畫質';

  @override
  String get driveQualityOriginalDetail =>
      '最高畫質。長邊 1920 px 以內的圖片原檔上傳，超過則縮放至 1920 px。';

  @override
  String get driveQualitySmallerLabel => '精簡';

  @override
  String get driveQualitySmallerDetail =>
      '1280 px 高畫質 JPEG。Full HD 參考圖約可節省 30% 流量。';

  @override
  String get driveQualitySmallestLabel => '最小';

  @override
  String get driveQualitySmallestDetail =>
      '1280 px JPEG。Full HD 參考圖約可節省一半流量；純色區塊可能略帶 JPEG 壓縮雜訊。';

  @override
  String get driveRemoveTripTitle => '要從 Google 雲端硬碟移除我的參考圖嗎？';

  @override
  String driveRemoveTripBody(String tripTitle) {
    return '你為「$tripTitle」分享的參考圖將從 Google 雲端硬碟永久刪除，原本的連結也會失效。\n\n其他成員若未事先離線下載，將無法再檢視這些參考圖。你手機上的本機副本仍會保留，之後隨時可再用「透過我的 Google 雲端硬碟同步」重新分享。';
  }

  @override
  String get driveRemoveButton => '移除';

  @override
  String get driveRemoveAllTitle => '要移除我所有的共享參考圖嗎？';

  @override
  String get driveRemoveAllBody =>
      '本應用程式在你的 Google 雲端硬碟中建立的所有內容都會永久刪除，包括各趟行程的共享參考圖與資料夾，原本的連結也會失效。\n\n共用行程的成員若未事先離線下載，將無法再檢視這些參考圖。你手機上的本機副本仍會保留，之後隨時可再用「透過我的 Google 雲端硬碟同步」重新分享。';

  @override
  String get driveRemoveAllButton => '全部移除';

  @override
  String get driveRemovingProgress => '正在從你的 Google 雲端硬碟移除參考圖…';

  @override
  String get driveRemoveSignInCancelled => '已取消 Google 登入，未移除任何檔案。';

  @override
  String driveRemoveFailed(String error) {
    return '目前無法完成移除作業（$error），將在下次連線至 Google 雲端硬碟時自動完成。';
  }

  @override
  String get driveCleanupNothingLeft => '你的 Google 雲端硬碟裡已沒有待移除的項目。';

  @override
  String driveCleanupRemovedItems(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '已從你的 Google 雲端硬碟移除 $count 個項目。',
    );
    return '$_temp0';
  }

  @override
  String driveCleanupFramesReset(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '有 $count 張參考圖現已改為僅保存在此手機。',
    );
    return '$_temp0';
  }

  @override
  String driveCleanupKeptInUse(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '另有 $count 張圖片因其他共用行程仍在使用而予以保留。',
    );
    return '$_temp0';
  }

  @override
  String get transferUploadingToDrive => '正在上傳參考圖至 Google 雲端硬碟';

  @override
  String get transferDownloadingFrames => '正在下載參考圖';

  @override
  String get transferImportingFrames => '正在匯入參考圖';

  @override
  String transferJobWaiting(String headline) {
    return '$headline · 等待中';
  }

  @override
  String get transferCancelling => '正在取消…';

  @override
  String get transferGettingReady => '準備中…';

  @override
  String transferCountOf(int done, int total) {
    return '$done / $total';
  }

  @override
  String transferMoreQueued(int count) {
    return '另有 $count 項';
  }

  @override
  String get transferResume => '繼續';

  @override
  String get transferOpen => '開啟';

  @override
  String get transferDismiss => '關閉';

  @override
  String get photoEditSavingBackground => '正在背景儲存…';

  @override
  String get photoEditCompose => '拼貼合成';

  @override
  String get photoEditUndo => '復原';

  @override
  String get photoEditRedo => '重做';

  @override
  String get photoEditSave => '儲存';

  @override
  String get collageCutoutWebUnsupported => '網頁版不支援 AI 人物去背，請改用「疊圖」功能。';

  @override
  String get collageBackToAdjust => '返回調整';

  @override
  String get collageDeleteLayer => '刪除圖層';

  @override
  String get collageCompareLayout => '對比版面';

  @override
  String get collageSideBySide => '左右並排';

  @override
  String get collageStacked => '上下堆疊';

  @override
  String get collageCompare => '對比';

  @override
  String get collageCutout => '去背';

  @override
  String get collageOverlay => '疊圖';

  @override
  String photoEditMatchFailed(String error) {
    return '色調匹配失敗：$error';
  }

  @override
  String get photoEditMatchColorTitle => '色調匹配';

  @override
  String get photoEditMatchColorButton => '色調\n匹配';

  @override
  String get photoEditBrightness => '亮度';

  @override
  String get photoEditSharpness => '銳利度';

  @override
  String get photoEditNoChanges => '沒有需要儲存的變更。';

  @override
  String get photoEditThisPlaceFrames => '這個地點的動漫參考圖';

  @override
  String get photoEditAPlaceFrames => '選擇地點的動漫參考圖';

  @override
  String get photoEditPlaceFramesSubtitle => '照片也會一併儲存到該地點。';

  @override
  String get photoEditPickGalleryRef => '從相簿選擇參考圖';

  @override
  String photoEditPickImageFailed(String error) {
    return '無法選擇圖片：$error';
  }

  @override
  String get photoEditFrameUnavailable => '無法取得此參考圖。';

  @override
  String get photoEditReference => '參考圖';

  @override
  String get photoEditNoReferenceHint => '尚未選擇參考圖';

  @override
  String get photoEditRotate => '旋轉';

  @override
  String get photoEditCrop => '裁切';

  @override
  String get photoEditStraighten => '拉直';

  @override
  String get photoEditRotateLeft => '向左 90°';

  @override
  String get photoEditRotateRight => '向右 90°';

  @override
  String get photoEditFlipHorizontal => '水平翻轉';

  @override
  String get photoEditFlipVertical => '垂直翻轉';

  @override
  String get photoEditStrength => '強度';

  @override
  String get photoEditBack => '返回';

  @override
  String get photoEditNoPlace => '未指定地點';

  @override
  String get photoEditPlaceFallback => '地點';

  @override
  String get photoEditCancelRotate => '取消旋轉';

  @override
  String get photoEditReset => '重設';

  @override
  String get photoEditCancelEdit => '取消編輯';

  @override
  String get photoEditConfirm => '確認';

  @override
  String get photoEditCancelCrop => '取消裁切';

  @override
  String get photoEditCropFree => '自由';

  @override
  String get photoEditCropMatchRef => '符合參考圖';

  @override
  String get photoEditCropOriginal => '原始比例';

  @override
  String get photoEditRotateRefTooltip => '將參考圖旋轉 90°';

  @override
  String get photoEditResetOverlayTooltip => '重設疊圖';

  @override
  String get photoEditHideOverlayTooltip => '隱藏參考圖疊層';

  @override
  String get photoEditShowOverlayTooltip => '顯示參考圖疊層';

  @override
  String get routesTabOfficial => '官方路線';

  @override
  String get routesTabCommunity => '社群路線';

  @override
  String get templatePublishMenu => '發佈為公開路線模板';

  @override
  String get templatePublishTitle => '發佈為路線模板';

  @override
  String get templateRepublishTitle => '管理已發佈的模板';

  @override
  String get templateSignInRequired => '請先登入 Google 帳號，才能發佈、更新或撤下路線模板。';

  @override
  String get templateSignInButton => '使用 Google 登入';

  @override
  String get templateTitleLabel => '路線標題';

  @override
  String get templateAreaLabel => '地區（選填）';

  @override
  String get templateAreaHint => '例：京都府宇治市';

  @override
  String get templateDescriptionLabel => '路線說明（選填）';

  @override
  String get templateDescriptionHint => '可填寫建議順序、交通方式或拍攝時段';

  @override
  String get templateTitleRequired => '請輸入路線標題。';

  @override
  String templateAuthorBy(String author) {
    return '作者：$author';
  }

  @override
  String get templateAnonymousAuthor => '巡禮旅人';

  @override
  String get templatePrivacyNote =>
      '只會公開地點、Anitabi 參考圖與機位資訊；日期、成員、個人照片與電子郵件絕對不會公開。';

  @override
  String get templateCreditNote => '會自動附上 Anitabi（CC BY-NC-SA 4.0）授權標示。';

  @override
  String templateSkippedSummary(int unpictured, int skipped) {
    return '$unpictured 張只有機位 · $skipped 張已略過';
  }

  @override
  String get templatePublishButton => '發佈模板';

  @override
  String get templatePublishing => '發佈中…';

  @override
  String get templateRepublishButton => '發佈更新';

  @override
  String get templateUpdating => '更新中…';

  @override
  String get templatePublishedHeading => '已發佈路線模板';

  @override
  String get templatePublishedMessage => '任何人只要有這組代碼或連結，都可以瀏覽並複製到自己的行程。';

  @override
  String get templateUpdatedSnackbar => '模板已更新。';

  @override
  String get templateShareCodeLabel => '分享代碼';

  @override
  String get templateCopyCode => '複製代碼';

  @override
  String get templateCodeCopied => '已複製代碼。';

  @override
  String get templateOpenPage => '開啟模板頁面';

  @override
  String get templateUnpublish => '撤下模板';

  @override
  String get templateUnpublishConfirmTitle => '要撤下這份模板嗎？';

  @override
  String get templateUnpublishConfirmBody => '分享代碼與連結將會失效，但其他人已經複製的行程不受影響。';

  @override
  String get templateUnpublishedSnackbar => '已撤下模板。';

  @override
  String get templateEmptyTrip => '請先在行程中加入至少一個地點再發佈。';

  @override
  String templatePublishFailed(String error) {
    return '無法發佈模板：$error';
  }

  @override
  String templateUnpublishFailed(String error) {
    return '無法撤下模板：$error';
  }

  @override
  String get templateSearchHint => '搜尋作品、地區、標題或代碼';

  @override
  String get templateSortNewest => '最新';

  @override
  String get templateSortMostCopied => '最多複製';

  @override
  String get templateFilterMine => '我的發佈';

  @override
  String get templateOpenByCode => '輸入代碼開啟';

  @override
  String get templateOpenByCodeTitle => '使用代碼開啟模板';

  @override
  String get templateOpenByCodeHint => '6 碼代碼或 /t/ 連結';

  @override
  String get templateInvalidCode => '請輸入有效的 6 碼模板代碼。';

  @override
  String get templateCommunityEmpty => '目前還沒有社群路線，從你的行程選單發佈第一條吧！';

  @override
  String get templateNoMatches => '找不到符合條件的模板。';

  @override
  String get templateLoadFailed => '無法載入社群路線，請檢查網路後再試一次。';

  @override
  String templateCopyCount(int count) {
    return '$count 次複製';
  }

  @override
  String get templateHiddenBadge => '已隱藏';

  @override
  String get templateHiddenNotice => '此模板已被管理員設為不公開瀏覽。你仍可查看、更新或撤下它。';

  @override
  String get templateReport => '檢舉模板';

  @override
  String get templateReportTitle => '檢舉路線模板';

  @override
  String get templateReportReasonSpam => '垃圾訊息或重複內容';

  @override
  String get templateReportReasonInaccurate => '地點或資訊不正確';

  @override
  String get templateReportReasonCopyright => '版權或授權標示問題';

  @override
  String get templateReportReasonInappropriate => '不當內容';

  @override
  String get templateReportReasonOther => '其他';

  @override
  String get templateReportNoteLabel => '補充說明（選填）';

  @override
  String get templateReportSubmit => '送出檢舉';

  @override
  String get templateReportSent => '已送出檢舉，感謝協助維護路線品質。';

  @override
  String templateReportFailed(String error) {
    return '無法送出檢舉：$error';
  }

  @override
  String get templateReportSignIn => '請先登入 Google 帳號才能檢舉模板。';

  @override
  String get templateCoverLabel => '封面參考圖';

  @override
  String get templatePreviewHeading => '路線預覽';

  @override
  String templatePreviewMore(int count) {
    return '還有 $count 個地點';
  }

  @override
  String get routeWebBannerTitle => '用 Trip Planner App 帶這條路線出發';

  @override
  String get routeWebBannerBody => '可離線複製行程、用相機疊圖重現名場面，也能與旅伴共享路線。';

  @override
  String get routeWebOpenInApp => '在 App 中開啟';

  @override
  String get routeWebGetApp => '取得 App';
}
