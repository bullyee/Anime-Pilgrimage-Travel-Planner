// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get appTitle => 'Trip Planner';

  @override
  String get navHome => 'Home';

  @override
  String get navTrips => 'Trips';

  @override
  String get navLibrary => 'Library';

  @override
  String get navPhotos => 'Photos';

  @override
  String get navShoot => 'Shoot';

  @override
  String get commonCancel => 'Cancel';

  @override
  String get commonDone => 'Done';

  @override
  String get commonClear => 'Clear';

  @override
  String get commonDelete => 'Delete';

  @override
  String get settingsTitle => 'Settings';

  @override
  String get settingsSectionApp => 'App';

  @override
  String get settingsSectionAccount => 'Account';

  @override
  String get settingsSectionData => 'Your data';

  @override
  String get settingsSectionAbout => 'About';

  @override
  String get settingsLanguage => 'Language';

  @override
  String get settingsLanguageSystem => 'System default';

  @override
  String get settingsLanguageSystemSubtitle =>
      'Follows your device language; defaults to English for unsupported languages.';

  @override
  String get settingsLanguageDialogTitle => 'Language';

  @override
  String settingsSignInFailed(String error) {
    return 'Couldn\'t sign in: $error';
  }

  @override
  String get settingsSignedOut => 'Signed out.';

  @override
  String settingsSignOutFailed(String error) {
    return 'Couldn\'t sign out: $error';
  }

  @override
  String get settingsNotSignedInTitle => 'Not signed in';

  @override
  String get settingsNotSignedInSubtitle =>
      'Signing in is only for sharing trips. Everything else works without an account.';

  @override
  String get settingsSignInButton => 'Sign in';

  @override
  String get settingsSignedInFallbackTitle => 'Signed in';

  @override
  String get settingsGoogleAccountSubtitle =>
      'Google account, for shared trips';

  @override
  String get settingsSignOutTitle => 'Sign out';

  @override
  String get settingsSignOutSubtitle =>
      'Shared trips sync only while you\'re signed in. Your library and private trips don\'t need it.';

  @override
  String get settingsFrameUploadQualityTitle => 'Frame upload quality';

  @override
  String get settingsDriveRemoveTitle =>
      'Remove shared frames from my Google Drive';

  @override
  String get settingsDriveRemoveSubtitle =>
      'Deletes every frame Trip Planner put in your Drive; anyone with a link loses it. People in your trips lose the frames they haven\'t downloaded.';

  @override
  String settingsDriveRemovalsWaiting(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other:
          '$count removals are waiting, and will finish the next time Google Drive can be reached.',
      one:
          'One removal is waiting, and will finish the next time Google Drive can be reached.',
    );
    return '$_temp0';
  }

  @override
  String get settingsBackupTitle => 'Back up to a file';

  @override
  String get settingsBackupSubtitle =>
      'Your library with its photos and frames, and your private trips, in one file to keep or send to a new phone.';

  @override
  String get settingsRestoreTitle => 'Restore from a file';

  @override
  String get settingsRestoreSubtitle =>
      'Adds what\'s in a backup and isn\'t on this phone yet. Nothing here is changed.';

  @override
  String get settingsYourDataTitle => 'Your places, trips, photos and frames';

  @override
  String get settingsMapTilesTitle => 'Map tiles';

  @override
  String settingsMapTilesSubtitle(String size) {
    return 'The maps you looked at in the last 14 days, kept for using offline.\n$size';
  }

  @override
  String get settingsCutoutModelTitle => 'Cutout model';

  @override
  String settingsCutoutModelSubtitle(String size) {
    return 'For Cut out character, downloaded the first time.\n$size';
  }

  @override
  String get settingsStorageError => 'Couldn\'t measure';

  @override
  String get settingsStorageMeasuring => 'Measuring…';

  @override
  String get settingsSizeUnder1Mb => 'Under 1 MB';

  @override
  String get settingsSizeLessThan1Mb => 'less than 1 MB';

  @override
  String get settingsClearMapTilesDialogTitle => 'Clear map tiles?';

  @override
  String settingsClearMapTilesDialogBody(String size) {
    return 'Frees $size. Maps load their tiles again the next time you look at them, so they need a connection until then.';
  }

  @override
  String get settingsDeleteModelDialogTitle => 'Delete the cutout model?';

  @override
  String settingsDeleteModelDialogBody(String size) {
    return 'Frees $size. Cut out character downloads it again (about 176 MB) the next time you use it.';
  }

  @override
  String settingsVersion(String version) {
    return 'Version $version';
  }

  @override
  String get settingsAboutAnitabiTitle => 'Spots and frames from Anitabi';

  @override
  String get settingsAboutAnitabiSubtitle =>
      'anitabi.cn, shared under CC BY-NC-SA 4.0: free to use, never sold.';

  @override
  String get settingsAboutOsmTitle => 'Maps from OpenStreetMap';

  @override
  String get settingsAboutOsmSubtitle => '© OpenStreetMap contributors';

  @override
  String get settingsAboutBangumiTitle => 'Anime search from Bangumi';

  @override
  String get settingsAboutBangumiSubtitle => 'bgm.tv';

  @override
  String get settingsPrivacyPolicy => 'Privacy policy';

  @override
  String get settingsSourceCode => 'Source code and releases';

  @override
  String get settingsOpenSourceLicences => 'Open-source licences';

  @override
  String get placeTitleFallback => 'Place';

  @override
  String get placeGone => 'This place is no longer in the trip.';

  @override
  String placeSpotCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count spots',
      one: '1 spot',
    );
    return '$_temp0';
  }

  @override
  String placeShotCount(int count) {
    return '$count shot';
  }

  @override
  String placeFilterAll(int count) {
    return 'All $count';
  }

  @override
  String placeFilterNotShot(int count) {
    return 'Not shot $count';
  }

  @override
  String get placeNearestFirst => 'Nearest first';

  @override
  String get placeAllShot => 'Everything here is shot.';

  @override
  String get placeNoSpots => 'No spots.';

  @override
  String get placeSpotShot => 'Shot';

  @override
  String get placeSpotNotShot => 'Not shot';

  @override
  String placeFrameCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count frames',
      one: '1 frame',
    );
    return '$_temp0';
  }

  @override
  String get placeFrameNotShotLabel => 'Frame, not shot';

  @override
  String get placeFrameShotLabel => 'Your photo of this frame';

  @override
  String get placeDetails => 'Stop details';

  @override
  String get placeFoldBannerText =>
      'A group of stops is one place now, its stops the spots inside it.';

  @override
  String get placeFoldBannerAction => 'Turn into places';

  @override
  String get placeFoldConfirmTitle => 'Turn groups into places?';

  @override
  String get placeFoldConfirmBody =>
      'Each group becomes one stop with the group\'s name. Its stops\' frames, days and labels move onto it, and each frame keeps where it was shot from. Everyone in the trip sees the change.';

  @override
  String placeFoldDone(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Made $count places.',
      one: 'Made 1 place.',
    );
    return '$_temp0';
  }

  @override
  String get placeFoldNeedsSignIn => 'Sign in to change a shared trip.';

  @override
  String get placeFoldNeedsSync =>
      'Some changes haven\'t synced yet. Try again once they have.';

  @override
  String placeFoldFailed(String error) {
    return 'Couldn\'t turn the groups into places: $error';
  }

  @override
  String placeFilterNearby(int count) {
    return 'Nearby $count';
  }

  @override
  String get placeNoneNearby => 'No spots within 60 m.';

  @override
  String get placeEstimated => 'Position estimated';

  @override
  String get placeSpotsHeading => 'Spots';

  @override
  String get placeSpotsHint =>
      'Each spot is a place to shoot from, with the frames shot there.';

  @override
  String get placeNotesHeading => 'Notes';

  @override
  String get placeNotesHint => 'Getting there, opening hours, when to shoot…';

  @override
  String get placeOpenInMaps => 'Open in Google Maps';

  @override
  String placeDistanceAway(String distance) {
    return '$distance away';
  }

  @override
  String placeCompass(String dir) {
    String _temp0 = intl.Intl.selectLogic(dir, {
      'n': 'N',
      'ne': 'NE',
      'e': 'E',
      'se': 'SE',
      's': 'S',
      'sw': 'SW',
      'w': 'W',
      'nw': 'NW',
      'other': '',
    });
    return '$_temp0';
  }

  @override
  String placeSpotWay(String direction, String distance) {
    return '$direction $distance';
  }

  @override
  String placeStartShooting(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Start shooting · $count not shot',
      one: 'Start shooting · 1 not shot',
    );
    return '$_temp0';
  }

  @override
  String get placeSeePhotos => 'Everything here is shot · See photos';

  @override
  String placeNext(String spot, String distance) {
    return 'Next: $spot · $distance';
  }

  @override
  String placeNextHere(String spot) {
    return 'Next: $spot';
  }

  @override
  String get placeShoot => 'Shoot';

  @override
  String get placeSpotNoteLabel =>
      'Note (a spot has no name; its note tells it apart)';

  @override
  String get placeSpotNoteHint => 'e.g. north side of the 3rd pillar';

  @override
  String get placeSaveNote => 'Save note';

  @override
  String get placeSetPosition => 'Set its position on the map';

  @override
  String get placeSetPositionEstimated => 'The position now is estimated';

  @override
  String get placeShootSpot => 'Shoot this spot';

  @override
  String placePlacing(String spot) {
    return 'Drag the map to put the cross on where “$spot” is shot from';
  }

  @override
  String get placeSetHere => 'Set here';

  @override
  String get placePositionSaved => 'Position saved.';

  @override
  String placeSpotOptions(String spot) {
    return 'Options for “$spot”';
  }

  @override
  String get placeMenu => 'Place options';

  @override
  String get placeDayUnsorted => 'Unsorted';

  @override
  String placeDayN(int n) {
    return 'Day $n';
  }

  @override
  String get placeNoDate => 'No date';

  @override
  String placeDayChip(String day) {
    return 'Day: $day. Tap to move the place';
  }

  @override
  String placeMoveTitle(String place) {
    return 'Where “$place” goes';
  }

  @override
  String placeMovedTo(String day) {
    return 'Moved to $day.';
  }

  @override
  String placeCountInDay(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count places',
      one: '1 place',
    );
    return '$_temp0';
  }

  @override
  String get placeMerge => 'Merge another place into this one';

  @override
  String placeMergePick(String place) {
    return 'Merge into “$place”';
  }

  @override
  String placeMergeConfirm(String other, String place) {
    return 'Merge “$other” into “$place”?';
  }

  @override
  String placeMergeBody(String other) {
    return 'Its frames, labels and days come here, each frame keeping where it was shot from, and “$other” leaves the trip, for everyone in it.';
  }

  @override
  String get placeMergeAction => 'Merge';

  @override
  String placeMerged(String other) {
    return 'Merged “$other” into this place.';
  }

  @override
  String get placeTakePhoto => 'Take photo';

  @override
  String get placeCompare => 'See your photo';

  @override
  String get placeFrameTitle => 'Anime frame';

  @override
  String get placeNoFrames => 'No frames yet';

  @override
  String get placeSpotNoFrames => 'No frames at this spot yet.';

  @override
  String get placeCancel => 'Cancel';

  @override
  String get tripTabPlaces => 'Places';

  @override
  String get tripTabMembers => 'Members';

  @override
  String get tripSchedule => 'Schedule';

  @override
  String get scheduleShowOneDay => 'Show one day at a time';

  @override
  String get scheduleShowAllDays => 'Show all days';

  @override
  String get scheduleEditPlan => 'Edit the plan';

  @override
  String get scheduleEditingBanner =>
      'Editing the plan. Hold a stop to move it. Changes are saved as you go.';

  @override
  String get placesSearchHint => 'Find places, spot notes, frames or tags';

  @override
  String get placesClearSearch => 'Clear search';

  @override
  String get placesSortNearest => 'Nearest';

  @override
  String get placesSortByDay => 'By day';

  @override
  String get placesNearestHeading => 'Nearest to you';

  @override
  String get placesToday => 'Today';

  @override
  String placesTodayTitle(String date, String day) {
    return 'Today $date · $day';
  }

  @override
  String placesTodayNearest(int count, String place, String distance) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count places, nearest is “$place” $distance',
      one: '1 place, nearest is “$place” $distance',
    );
    return '$_temp0';
  }

  @override
  String placesTodayStart(int count, String place) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count places, start with “$place”',
      one: '1 place, start with “$place”',
    );
    return '$_temp0';
  }

  @override
  String placesNoMatch(String query) {
    return 'Nothing matches “$query”.';
  }

  @override
  String get placesEmptyDay =>
      'No places yet. Open a place and tap its day to move it here.';

  @override
  String get placesEmpty => 'No places in this trip yet.';

  @override
  String get placesNewDay => '+ New day / category';

  @override
  String get placesAddPlaces => 'Add places';

  @override
  String placesDayOptions(String day) {
    return 'Options for “$day”';
  }

  @override
  String get placesRename => 'Rename';

  @override
  String get placesSetDate => 'Add a date';

  @override
  String placesChangeDate(String date) {
    return 'Change the date ($date)';
  }

  @override
  String get placesClearDate => 'Remove the date';

  @override
  String get placesClearDateHint => 'Keeps just the name';

  @override
  String get placesReorder => 'Reorder';

  @override
  String get placesDeleteDay => 'Delete';

  @override
  String get placesDeleteDayHint => 'Its places move to Unsorted';

  @override
  String placesDeleteDayTitle(String day) {
    return 'Delete “$day”?';
  }

  @override
  String get placesDeleteDayBody =>
      'Its places aren\'t deleted; they move to Unsorted.';

  @override
  String get placesDayName => 'Name';

  @override
  String get placesDayNameHint => 'e.g. Nishinomiya, Next time';

  @override
  String get placesNewDayTitle => 'New day / category';

  @override
  String get placesRenameTitle => 'Rename the day';

  @override
  String get placesWithDate => 'Add a date (optional)';

  @override
  String get placesCreate => 'Create';

  @override
  String get placesSave => 'Save';

  @override
  String get placesMoveUp => 'Move up';

  @override
  String get placesMoveDown => 'Move down';

  @override
  String get placesMatchName => 'Place name';

  @override
  String placesMatchSpots(String notes) {
    return 'Spots: $notes';
  }

  @override
  String placesMatchFrames(int count, String names) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count frames: $names',
      one: '1 frame: $names',
    );
    return '$_temp0';
  }

  @override
  String get placesDone => 'Done';

  @override
  String get placesAddFromLibrary => 'From my library';

  @override
  String get placesAddFromLibraryHint => 'Places you have saved';

  @override
  String get placesAddNewSpot => 'New spot';

  @override
  String get placesAddNewSpotHint => 'Pick it on the map';

  @override
  String get placesShowAs => 'Show as';

  @override
  String get placesViewList => 'List';

  @override
  String get placesViewMap => 'Map';

  @override
  String placesSectionCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count places',
      one: '1 place',
    );
    return '$_temp0';
  }

  @override
  String placesMatchLabels(String names) {
    return 'Tags: $names';
  }

  @override
  String get placesNoTagMatch => 'No places with these tags.';

  @override
  String get placesClearTags => 'Clear';

  @override
  String get placesFilterByTag => 'Filter by tag';

  @override
  String get mapAllDays => 'All';

  @override
  String get mapDays => 'Days';

  @override
  String get mapYourLocation => 'Your location';

  @override
  String get mapOpenPlace => 'Open place';

  @override
  String get mapShootHere => 'Shoot here';

  @override
  String get mapClose => 'Close';

  @override
  String mapPlaceCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count places',
      one: '1 place',
    );
    return '$_temp0';
  }

  @override
  String get mapCrowded => 'Too crowded here; pick one';

  @override
  String get mapNoPlaces => 'No places here yet';

  @override
  String get placePickFromGallery => 'Pick from gallery';

  @override
  String get placePickEmpty =>
      'That photo can\'t be opened, so it can\'t be used';

  @override
  String get placePickedSaved => 'Saved as your photo of this frame';

  @override
  String placePickFailed(String error) {
    return 'Couldn\'t add the photo: $error';
  }

  @override
  String get photosFilterAll => 'All';

  @override
  String get photosFilterToEdit => 'To edit';

  @override
  String photosFilterToEditCount(int count) {
    return 'To edit · $count';
  }

  @override
  String get photosFilterPairs => 'Pairs';

  @override
  String get photosEditFromGallery => 'Edit a photo from the gallery';

  @override
  String get photosGroupBy => 'Group by';

  @override
  String get photosByDay => 'By day';

  @override
  String get photosByPlace => 'By place';

  @override
  String photosLoadFailed(String error) {
    return 'Couldn\'t load the photos: $error';
  }

  @override
  String get photosEmptyTitle => 'No photos yet';

  @override
  String get photosEmptyBody =>
      'The photos you take with Shoot, or from a place or a stop, show up here.';

  @override
  String get photosPairsEmpty =>
      'Photos you shoot against a frame show here under it. Open a place and start shooting, or pick one from the gallery on a frame.';

  @override
  String get photosPlaceGone => 'A place no longer in your library';

  @override
  String get photosShareImage => 'Share image';

  @override
  String photosShareMax(int max) {
    return 'Up to $max pairs';
  }

  @override
  String photosShareMake(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Make an image with $count pairs',
      one: 'Make an image with 1 pair',
      zero: 'Pick a few pairs',
    );
    return '$_temp0';
  }

  @override
  String get shareImageTitle => 'Share image';

  @override
  String shareImagePairs(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count pairs',
      one: '1 pair',
    );
    return '$_temp0';
  }

  @override
  String shareImageSubtitle(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count pairs',
      one: '1 pair',
    );
    return '$_temp0 · frame / my photo';
  }

  @override
  String get shareImageTitleField => 'Title';

  @override
  String get shareImageGrid => 'Grid';

  @override
  String get shareImageStacked => 'Stacked';

  @override
  String get shareImageSave => 'Save';

  @override
  String get shareImageShare => 'Share';

  @override
  String get shareImageDefaultTitle => 'My pilgrimage';

  @override
  String get shareImageNothing =>
      'None of these photos or frames could be read.';

  @override
  String shareImageFailed(String error) {
    return 'Couldn\'t make the image: $error';
  }

  @override
  String get routesTitle => 'Example routes';

  @override
  String get routesIntro =>
      'Routes from our own pilgrimages. Open one to see its places and frames, and copy it into a trip of your own.';

  @override
  String get routesEmpty => 'No example routes yet.';

  @override
  String get routesLoadFailed =>
      'Couldn\'t load the example routes. Check the connection and try again.';

  @override
  String get routesRetry => 'Try again';

  @override
  String get routesEntrySubtitle =>
      'Copy a route we\'ve walked into a trip of your own';

  @override
  String routeCounts(int places, int frames) {
    String _temp0 = intl.Intl.pluralLogic(
      places,
      locale: localeName,
      other: '$places places',
      one: '1 place',
    );
    String _temp1 = intl.Intl.pluralLogic(
      frames,
      locale: localeName,
      other: '$frames frames',
      one: '1 frame',
    );
    return '$_temp0 · $_temp1';
  }

  @override
  String routePlaceCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count places',
      one: '1 place',
    );
    return '$_temp0';
  }

  @override
  String get routeCopy => 'Copy this route';

  @override
  String get routeCopying => 'Copying…';

  @override
  String get routeCopied =>
      'Copied into your trips. Add dates when you know them.';

  @override
  String routeCopyFailed(String error) {
    return 'Couldn\'t copy the route: $error';
  }

  @override
  String get routeCopyLink => 'Copy link';

  @override
  String get routeLinkCopied => 'Link copied.';

  @override
  String get routeNotFound => 'This route isn\'t available.';

  @override
  String get routeSpotsNotCopied =>
      'Frames shown by their spot only aren\'t copied into the trip.';

  @override
  String get routeNoPicture => 'Spot only';

  @override
  String routeEpisode(String episode) {
    return 'Ep. $episode';
  }

  @override
  String routeCredit(String credit) {
    return 'Spots and frames: $credit';
  }

  @override
  String get homeSeeRoutes => 'See example routes';

  @override
  String get photosToEditTitle => 'Photos to edit';

  @override
  String get photosToEditIntro =>
      'Kept on the spot as they were shot. Edit them here, or keep them as they are.';

  @override
  String photosToEditSelectedCount(int count) {
    return '$count selected';
  }

  @override
  String photosToEditKeepAction(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Keep as they are',
      one: 'Keep as it is',
    );
    return '$_temp0';
  }

  @override
  String get photosToEditKeepOneTooltip => 'Keep as it is';

  @override
  String photosToEditKeptSnackbar(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Kept $count photos as they are.',
      one: 'Kept as it is.',
    );
    return '$_temp0';
  }

  @override
  String get photosToEditUndo => 'Undo';

  @override
  String get photosToEditToday => 'Today';

  @override
  String get photosToEditYesterday => 'Yesterday';

  @override
  String get photosToEditFallbackTitle => 'A photo';

  @override
  String get photosToEditWithFrame => 'with its frame';

  @override
  String get photosToEditEmptyTitle => 'Nothing to edit';

  @override
  String get photosToEditEmptyBody =>
      'Photos you keep on the spot wait here until you edit them or keep them as they are.';

  @override
  String get shootHereTitle => 'Shoot here';

  @override
  String get shootHereRefreshTooltip => 'Find where I am again';

  @override
  String get shootHereWithoutPlace => 'Shoot without a place';

  @override
  String get shootHereAnotherPlace => 'Another place\'s frames';

  @override
  String get shootHereFromGallery => 'A reference from the gallery';

  @override
  String get shootHereNoReference => 'No reference';

  @override
  String get shootHereLocating => 'Finding where you are…';

  @override
  String get shootHereLookingNearby => 'Looking for places nearby…';

  @override
  String shootHereLoadFailed(String error) {
    return 'Couldn\'t look up the places nearby: $error';
  }

  @override
  String shootHereRoughAccuracy(int meters) {
    return 'Your location is rough (±$meters m), so some may be missing.';
  }

  @override
  String shootHereWithRoughAccuracy(String message, String rough) {
    return '$message $rough';
  }

  @override
  String shootHereNothingOnTrip(String radius) {
    return 'Nothing from your trip or library is within $radius.';
  }

  @override
  String shootHereNothingSaved(String radius) {
    return 'None of your saved places is within $radius.';
  }

  @override
  String shootHereOpeningCamera(String name) {
    return 'Opening the camera for $name…';
  }

  @override
  String shootHereNoneTodayStops(String radius) {
    return 'None of today\'s stops is within $radius.';
  }

  @override
  String shootHereTodayStopsCount(int count, String radius) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count of today\'s stops are within $radius, nearest first.',
      one: 'One of today\'s stops is within $radius.',
    );
    return '$_temp0';
  }

  @override
  String shootHerePlacesCount(int count, String radius) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count places within $radius, nearest first.',
      one: 'One place within $radius.',
    );
    return '$_temp0';
  }

  @override
  String get shootHereNotThisPlace => 'Not this place';

  @override
  String shootHereOtherPlacesNearby(int count) {
    return 'Other places nearby ($count)';
  }

  @override
  String get shootHereInTrip => 'In the trip';

  @override
  String shootHereDayNumber(int day) {
    return 'Day $day';
  }

  @override
  String get shootHereLocationOff =>
      'Location is turned off, so the places around you can\'t be found. You can still shoot below.';

  @override
  String get shootHereLocationDenied =>
      'Allow location access to see the places around you. You can still shoot below.';

  @override
  String get shootHereLocationDeniedForever =>
      'Location access is off for Trip Planner. Turn it on in the app\'s settings to see the places around you. You can still shoot below.';

  @override
  String get shootHereNoFix =>
      'Couldn\'t find where you are. Try again in the open.';

  @override
  String get shootHereAllow => 'Allow';

  @override
  String get shootHereNoFrameYet => 'No frame yet';

  @override
  String get cameraOpenSettings => 'Open settings';

  @override
  String get cameraTryAgain => 'Try again';

  @override
  String get captureFramesFromWhichPlace => 'Frames from which place?';

  @override
  String get captureSavePhotoTo => 'Save the photo to';

  @override
  String get captureSearchPlacesHint => 'Search places, anime, tags';

  @override
  String get captureNoPlace => 'No place';

  @override
  String get captureNoPlaceSubtitle => 'Only save it to the phone\'s gallery';

  @override
  String get captureNewPlace => 'New place';

  @override
  String get captureNewPlaceSubtitle =>
      'Add it to your library, then save the photo there';

  @override
  String get captureLibraryEmpty => 'Your library has no places yet.';

  @override
  String captureNoPlaceMatch(String query) {
    return 'No place matches “$query”.';
  }

  @override
  String get capturePlacesOnTodaysTrip => 'On today\'s trip';

  @override
  String get capturePlacesAll => 'All places';

  @override
  String captureFrameCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count frames',
      one: '1 frame',
    );
    return '$_temp0';
  }

  @override
  String get captureNoFramesForPlace =>
      'This place has no anime frames yet. Add some on its page.';

  @override
  String get captureWhichFrame => 'Which frame?';

  @override
  String get captureAnimeFrameFallback => 'Anime frame';

  @override
  String get captureFrameFileMissing =>
      'That frame\'s file is missing from this phone.';

  @override
  String get cameraFloatShown =>
      'The reference now floats over other apps. Switch to your camera and shoot. Double-tap it to shrink it to a dot; tap it for ✕ to close it.';

  @override
  String get cameraFloatFailed => 'Could not show the reference.';

  @override
  String cameraPickImageFailed(String error) {
    return 'Could not pick image: $error';
  }

  @override
  String get cameraFrameNotOnPhone =>
      'This frame isn\'t on this phone yet. Try again when you\'re online.';

  @override
  String get cameraRefIntroCamera =>
      'The reference floats over your camera in a small window you can drag and pinch. Tap it for opacity; double-tap it to shrink it to a dot.';

  @override
  String get cameraRefIntroFloat =>
      'The reference floats over every app until you close it, so you can shoot as many photos as you like with your own camera app. Double-tap it to shrink it to a dot.';

  @override
  String get cameraRefThisPlaceFrames => 'This place\'s anime frames';

  @override
  String get cameraRefAPlaceFrames => 'A place\'s anime frames';

  @override
  String get cameraRefPickFromGallery => 'Pick a reference from the gallery';

  @override
  String get cameraRefNoRefSubtitle =>
      'Just open the camera; you can add one in the editor.';

  @override
  String get cameraOverlayTitleFloat => 'Float the reference over other apps?';

  @override
  String get cameraOverlayTitleCamera => 'Float the reference over the camera?';

  @override
  String get cameraOverlayBodyFloat =>
      'Allow \"Display over other apps\" for Trip Planner, then try again.';

  @override
  String get cameraOverlayBodyCamera =>
      'Allow \"Display over other apps\" for Trip Planner, then open the camera again.';

  @override
  String get cameraOverlayRestrictedNote =>
      'If Android says the setting is restricted (\"App access denied\"): open App info, tap ⋮ at the top right, choose \"Allow restricted settings\", then come back and allow it. Android asks this of apps installed from a downloaded file.';

  @override
  String get cameraOverlayWithoutNote =>
      'Without it you can still shoot — take as many shots as you like, then press Back to pick the ones to keep next to your reference.';

  @override
  String get cameraOverlayShootWithout => 'Shoot without it';

  @override
  String get cameraOverlayAppInfo => 'App info';

  @override
  String cameraUnavailable(String error) {
    return 'Camera unavailable: $error';
  }

  @override
  String get shotPlanFallbackIt => 'it';

  @override
  String get shotPlanFallbackThisPlace => 'this place';

  @override
  String shotPlanMarkedDone(String name) {
    return 'Marked $name done.';
  }

  @override
  String shotPlanMarkedNotDone(String name) {
    return 'Marked $name not done.';
  }

  @override
  String shotPlanAddedToDay(String name, int day) {
    return 'Added $name to Day $day.';
  }

  @override
  String shotPlanAddedToDayDone(String name, int day) {
    return 'Added $name to Day $day, done.';
  }

  @override
  String shotPlanUpdateFailed(String tripTitle, String error) {
    return 'Couldn\'t update $tripTitle: $error';
  }

  @override
  String shotPlanProgress(int shot, int total) {
    String _temp0 = intl.Intl.pluralLogic(
      total,
      locale: localeName,
      other: '$shot of $total frames',
      one: '$shot of 1 frame',
    );
    return '$_temp0';
  }

  @override
  String shotPlanPlannedForDay(int day) {
    return 'planned for Day $day';
  }

  @override
  String shotPlanMarkDone(String name) {
    return 'Mark $name done';
  }

  @override
  String shotPlanAddToDay(String name, int day) {
    return 'Add $name to Day $day';
  }

  @override
  String get shotPlanNotInTrip => 'not in the trip yet';

  @override
  String get shotPlanNotOnDay => 'not on a day yet';

  @override
  String get shotPlanMarkItDone => 'Mark it done';

  @override
  String shotSeriesPartialSave(int saved, int total) {
    return 'Saved $saved of $total. Try again.';
  }

  @override
  String shotSeriesPartialSaveError(int saved, int total, String error) {
    return 'Saved $saved of $total: $error. Try again.';
  }

  @override
  String get shotSeriesFallbackPlace => 'the place';

  @override
  String shotSeriesSavedGallery(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Saved $count photos to the gallery.',
      one: 'Saved the photo to the gallery.',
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
      other:
          'Saved $count photos to $placeName. Couldn\'t save to the gallery: $error',
      one:
          'Saved the photo to $placeName. Couldn\'t save to the gallery: $error',
    );
    return '$_temp0';
  }

  @override
  String shotSeriesSavedPlace(int count, String placeName) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Saved $count photos to $placeName.',
      one: 'Saved the photo to $placeName.',
    );
    return '$_temp0';
  }

  @override
  String shotSeriesSavedPlaceAndGallery(int count, String placeName) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Saved $count photos to $placeName and the gallery.',
      one: 'Saved the photo to $placeName and the gallery.',
    );
    return '$_temp0';
  }

  @override
  String shotSeriesDiscardTitle(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Discard these $count shots?',
      one: 'Discard this shot?',
    );
    return '$_temp0';
  }

  @override
  String get shotSeriesDiscardBody =>
      'They are only kept here until you pick, so this deletes them.';

  @override
  String get shotSeriesDiscardButton => 'Discard';

  @override
  String shotSeriesFrameOf(int index, int total) {
    return 'Frame $index of $total';
  }

  @override
  String get shotSeriesFrameSingle => 'Frame';

  @override
  String get shotSeriesTitleFallback => 'Your shots';

  @override
  String shotSeriesShotCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count shots',
      one: '1 shot',
    );
    return '$_temp0';
  }

  @override
  String get shotSeriesOpeningCamera => 'Opening the camera…';

  @override
  String shotSeriesReopeningCamera(String countLabel) {
    return '$countLabel · camera reopening…';
  }

  @override
  String shotSeriesTapToKeep(String countLabel) {
    return '$countLabel · tap the ones to keep';
  }

  @override
  String shotSeriesShotOf(int index, int total) {
    return 'Shot $index of $total';
  }

  @override
  String get shotSeriesTakeMore => 'Take more';

  @override
  String get shotSeriesPickToKeep => 'Pick to keep';

  @override
  String shotSeriesKeepCount(int count) {
    return 'Keep $count';
  }

  @override
  String get shotSeriesKept => 'Kept';

  @override
  String get shotSeriesNotKept => 'Not kept';

  @override
  String get cameraDesktopUnsupported =>
      'Anime Camera is only supported on mobile and Web browsers.';

  @override
  String get cameraNotFound => 'No camera found.';

  @override
  String cameraError(String error) {
    return 'Camera error: $error';
  }

  @override
  String cameraCaptureFailed(String error) {
    return 'Capture failed: $error';
  }

  @override
  String cameraScreenCropFailed(String error) {
    return 'Screen crop failed, using original: $error';
  }

  @override
  String cameraFlashUnavailable(String error) {
    return 'Flash unavailable: $error';
  }

  @override
  String cameraZoomUnavailable(String error) {
    return 'Zoom unavailable: $error';
  }

  @override
  String get cameraUseBrowserPicker => 'Use browser camera / photo picker';

  @override
  String get cameraGoBack => 'Go Back';

  @override
  String cameraPickerFailed(String error) {
    return 'Could not open picker: $error';
  }

  @override
  String get cameraRefLoadFailed => 'Couldn\'t load reference frame';

  @override
  String get cameraFrameModeNative => 'Native';

  @override
  String get cameraFrameModeFill => 'Fill';
}
