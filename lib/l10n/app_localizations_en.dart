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
  String get placeGone => 'This place is no longer in your library.';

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
  String get libraryKindAnime => 'Anime';

  @override
  String get libraryKindTags => 'Tags';

  @override
  String get libraryKindRegions => 'Regions';

  @override
  String get libraryMoreTooltip => 'More';

  @override
  String get libraryNone => 'None';

  @override
  String libraryPlaceCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count places',
      one: '1 place',
    );
    return '$_temp0';
  }

  @override
  String labelRemoveSemantic(String name) {
    return 'Remove $name';
  }

  @override
  String get labelAddTitle => 'Add a label';

  @override
  String labelCreateNamed(String name) {
    return 'Create “$name”';
  }

  @override
  String get labelsTitle => 'Labels';

  @override
  String get labelsAllInUse => 'Every label is in use.';

  @override
  String labelsDeletedUnused(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Deleted $count unused labels.',
      one: 'Deleted 1 unused label.',
    );
    return '$_temp0';
  }

  @override
  String get labelsDeleteUnusedMenu => 'Delete unused labels';

  @override
  String get labelsNewButton => 'New label';

  @override
  String get labelsNewAnimeTitle => 'New anime label';

  @override
  String get labelsNewTagTitle => 'New tag label';

  @override
  String get labelsNewRegionTitle => 'New region label';

  @override
  String labelsCreated(String name) {
    return 'Created “$name”.';
  }

  @override
  String labelsLoadFailed(String error) {
    return 'Couldn\'t load the labels: $error';
  }

  @override
  String get labelsEmptyAnime =>
      'No anime yet. Add labels on a place, or create them here.';

  @override
  String get labelsEmptyTags =>
      'No tags yet. Add labels on a place, or create them here.';

  @override
  String get labelsEmptyRegions =>
      'No regions yet. Add labels on a place, or create them here.';

  @override
  String get labelsOptionsTooltip => 'Label options';

  @override
  String get labelsMergeIntoMenu => 'Merge into…';

  @override
  String get labelsRenameTitle => 'Rename label';

  @override
  String labelsRenameMerged(String name) {
    return '“$name” already existed, so the two were merged.';
  }

  @override
  String labelsRenamed(String name) {
    return 'Renamed to “$name”.';
  }

  @override
  String labelsMergeSheetTitle(String name) {
    return 'Merge “$name” into…';
  }

  @override
  String labelsMerged(String source, String target) {
    return 'Merged “$source” into “$target”.';
  }

  @override
  String labelsDeleteTitle(String name) {
    return 'Delete “$name”?';
  }

  @override
  String get labelsDeleteBodyUnused => 'No place has this label.';

  @override
  String labelsDeleteBodyUsed(String placesText) {
    return 'It comes off $placesText. The places stay.';
  }

  @override
  String labelsDeleted(String name) {
    return 'Deleted “$name”.';
  }

  @override
  String get libraryBulkAddSubtitle =>
      'Places already in the trip are skipped. The rest wait in its backlog.';

  @override
  String libraryBulkAdded(String placesText, String tripTitle) {
    return 'Added $placesText to $tripTitle.';
  }

  @override
  String libraryBulkAddedSkipped(
    String placesText,
    String tripTitle,
    int skipped,
  ) {
    return 'Added $placesText to $tripTitle ($skipped already there).';
  }

  @override
  String libraryMergeTitle(String placesText) {
    return 'Merge $placesText';
  }

  @override
  String get libraryMergeBody =>
      'For one spot saved more than once. Pick the one to keep: its name and facts stay. The others\' labels, frames, photos and visits move to it, their notes are added to its note, and trips that used them switch to it.';

  @override
  String get libraryKeepButton => 'Keep';

  @override
  String libraryMergedPlaces(String placesText, String name) {
    return 'Merged $placesText into $name.';
  }

  @override
  String libraryBulkRemoveTitle(String placesText) {
    return 'Remove $placesText from your library?';
  }

  @override
  String libraryBulkRemoveDeletedPart(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count are deleted, with their notes and photos.',
      one: 'One is deleted, with its notes and photos.',
    );
    return '$_temp0';
  }

  @override
  String libraryBulkRemoveHiddenPart(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other:
          '$count are in trips, so they stay there and are only hidden here.',
      one: 'One is in trips, so it stays there and is only hidden here.',
    );
    return '$_temp0';
  }

  @override
  String get libraryRemoveButton => 'Remove';

  @override
  String libraryBulkRemovedDeleted(String placesText) {
    return 'Deleted $placesText.';
  }

  @override
  String libraryBulkRemovedHidden(int count, String placesText) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Hid $placesText that are in trips.',
      one: 'Hid $placesText that is in trips.',
    );
    return '$_temp0';
  }

  @override
  String get libraryStopSelectingTooltip => 'Stop selecting';

  @override
  String librarySelectedCount(int count) {
    return '$count selected';
  }

  @override
  String get librarySelectAllTooltip => 'Select all';

  @override
  String get libraryEditLabelsTooltip => 'Edit labels';

  @override
  String get libraryMergePlacesTooltip => 'Merge places';

  @override
  String get libraryRemoveFromLibrary => 'Remove from library';

  @override
  String get libraryImportAnitabi => 'Import from Anitabi';

  @override
  String get libraryShowAsList => 'Show as a list';

  @override
  String get libraryShowOnMap => 'Show on a map';

  @override
  String libraryLoadFailed(String error) {
    return 'Couldn\'t load your library: $error';
  }

  @override
  String get librarySearchHint => 'Search places and labels';

  @override
  String get libraryClearSearchTooltip => 'Clear the search';

  @override
  String get libraryNoPlacesMatch => 'No places match.';

  @override
  String get libraryNoSavedPlaces =>
      'No saved places. Places that are only in trips are hidden.';

  @override
  String get libraryAddPlaceFab => 'Add place';

  @override
  String libraryBulkLabelsTitle(String placesText) {
    return 'Labels for $placesText';
  }

  @override
  String libraryBulkLabelAdded(String name, String placesText) {
    return 'Added “$name” to $placesText.';
  }

  @override
  String get libraryAddLabelToAll => 'Add a label to all';

  @override
  String get libraryOnThesePlaces => 'On these places';

  @override
  String libraryOnCountOfTotal(int count, int total) {
    return 'On $count of $total';
  }

  @override
  String libraryBulkLabelRemoved(String name, String placesText) {
    return 'Took “$name” off $placesText.';
  }

  @override
  String get libraryRemoveFromAll => 'Remove from all';

  @override
  String libraryOnlyInTripsCount(int count) {
    return 'Only in trips · $count';
  }

  @override
  String get libraryClearLabels => 'Clear labels';

  @override
  String get libraryLabelFilterHint =>
      'Places with any of the picked labels are shown.';

  @override
  String get librarySearchShort => 'Search';

  @override
  String get libraryShowPlaces => 'Show places';

  @override
  String get libraryOnlyInTrips => 'Only in trips';

  @override
  String libraryInTripsBadge(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'In $count trips',
      one: 'In 1 trip',
    );
    return '$_temp0';
  }

  @override
  String get libraryOpenButton => 'Open';

  @override
  String get libraryEmptyTitle => 'Your library is empty';

  @override
  String get libraryEmptyBody =>
      'Save the places you want to visit, and label them by anime, tag and region.';

  @override
  String get libraryEmptyAddPlace => 'Add a place';

  @override
  String get libraryEmptyRestoreBackup => 'Restore from a backup file';

  @override
  String tripPickerLoadFailed(String error) {
    return 'Couldn\'t load your trips: $error';
  }

  @override
  String get tripPickerTitle => 'Add to a trip';

  @override
  String get tripPickerDefaultSubtitle =>
      'It waits in the trip\'s backlog until you plan it.';

  @override
  String get tripPickerEmpty =>
      'You have no trips yet. Create one in My Trips.';

  @override
  String get tripPickerAlreadyInRepeat =>
      'Already in this trip. Pick it to add a second stop.';

  @override
  String get tripPickerAlreadyIn => 'Already in this trip';

  @override
  String tripPickerStopCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count stops',
      one: '1 stop',
    );
    return '$_temp0';
  }

  @override
  String get backupWebUnavailableTitle => 'Not available on Web';

  @override
  String get backupWebBackupBody =>
      'Offline library backup files require the mobile or desktop app.';

  @override
  String get backupWebRestoreBody =>
      'Restoring from a backup file requires the mobile or desktop app.';

  @override
  String backupConfirmBody(String contents, String size) {
    return '$contents, about $size.\n\nShared trips aren\'t in the file: they come back when you sign in on the new phone. Frames you added to them yourself are in it.';
  }

  @override
  String get backupConfirmButton => 'Back up';

  @override
  String get backupProgressTitle => 'Backing up';

  @override
  String get backupFailedTitle => 'Couldn\'t back up';

  @override
  String get backupCannotRestoreTitle => 'Can\'t restore this file';

  @override
  String get backupRestoreConfirmTitle => 'Restore from this backup?';

  @override
  String backupRestoreConfirmBodyUndated(String contents) {
    return 'It has $contents.\n\nNothing on this phone is changed or removed: only what isn\'t here yet is added.';
  }

  @override
  String backupRestoreConfirmBodyDated(String date, String contents) {
    return 'Backed up on $date: $contents.\n\nNothing on this phone is changed or removed: only what isn\'t here yet is added.';
  }

  @override
  String get backupRestoreButton => 'Restore';

  @override
  String get backupRestoringTitle => 'Restoring';

  @override
  String get backupRestoreFailedTitle => 'Couldn\'t restore';

  @override
  String get backupRestoredTitle => 'Restored';

  @override
  String backupCountPlaces(int count, String formatted) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$formatted places',
      one: '$formatted place',
    );
    return '$_temp0';
  }

  @override
  String backupCountPrivateTrips(int count, String formatted) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$formatted private trips',
      one: '$formatted private trip',
    );
    return '$_temp0';
  }

  @override
  String backupCountPhotos(int count, String formatted) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$formatted photos',
      one: '$formatted photo',
    );
    return '$_temp0';
  }

  @override
  String backupCountFrames(int count, String formatted) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$formatted frames',
      one: '$formatted frame',
    );
    return '$_temp0';
  }

  @override
  String backupCountFiles(int count, String formatted) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$formatted files',
      one: '$formatted file',
    );
    return '$_temp0';
  }

  @override
  String get backupListSeparator => ', ';

  @override
  String get backupListLastSeparator => ' and ';

  @override
  String get backupRestoreNothingNew =>
      'Nothing new to add: this phone already had everything in the backup.';

  @override
  String backupRestoreAdded(String items) {
    return 'Added $items.';
  }

  @override
  String backupRestoreAlreadyHere(int count, String formatted) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other:
          '$formatted places and trips were already here and left as they were.',
      one: 'One place or trip was already here and left as it was.',
    );
    return '$_temp0';
  }

  @override
  String get backupRestoreSharedNote =>
      'Shared trips come back when you sign in.';

  @override
  String get backupUnder1Mb => 'under 1 MB';

  @override
  String get backupOkButton => 'OK';

  @override
  String get backupGettingReady => 'Getting ready…';

  @override
  String backupFileProgress(String done, String totalFiles) {
    return '$done of $totalFiles';
  }

  @override
  String get compareSideYourPlace => 'Your place';

  @override
  String get compareSideThisStop => 'This stop';

  @override
  String get compareSideYourLibrary => 'Your library';

  @override
  String get compareDirN => 'N';

  @override
  String get compareDirNE => 'NE';

  @override
  String get compareDirE => 'E';

  @override
  String get compareDirSE => 'SE';

  @override
  String get compareDirS => 'S';

  @override
  String get compareDirSW => 'SW';

  @override
  String get compareDirW => 'W';

  @override
  String get compareDirNW => 'NW';

  @override
  String get compareFieldName => 'Name';

  @override
  String get compareFieldLocation => 'Location';

  @override
  String get compareFieldDescription => 'Description';

  @override
  String get compareFieldAddress => 'Address';

  @override
  String get compareFieldOpeningHours => 'Opening hours';

  @override
  String get compareFieldContact => 'Contact';

  @override
  String get compareFieldGettingThere => 'Getting there';

  @override
  String get compareFieldLinks => 'Links';

  @override
  String get compareFieldSourceLink => 'Source link';

  @override
  String get compareNounName => 'name';

  @override
  String get compareNounDescription => 'description';

  @override
  String get compareNounAddress => 'address';

  @override
  String get compareNounOpeningHours => 'opening hours';

  @override
  String get compareNounContact => 'contact';

  @override
  String get compareNounAccessTips => 'way to get there';

  @override
  String get compareNounLinks => 'links';

  @override
  String get compareNounSourceUrl => 'source link';

  @override
  String compareHintPuts(String other, String where) {
    return '$other puts this spot $where';
  }

  @override
  String compareHintMoved(String other, String where) {
    return '$other moved this spot $where';
  }

  @override
  String compareHintWithOneMore(String lead, String noun) {
    return '$lead, and a different $noun';
  }

  @override
  String compareHintWithMore(String lead, int count) {
    return '$lead, and $count more differences';
  }

  @override
  String compareHintDifferentField(String other, String noun) {
    return '$other has a different $noun';
  }

  @override
  String compareHintDiffersIn(String other, int count) {
    return '$other differs in $count things';
  }

  @override
  String compareHintHasChanges(String other, int count) {
    return '$other has $count changes to this spot';
  }

  @override
  String get compareButton => 'Compare';

  @override
  String get compareSheetTitleStopLibrary => 'This stop and your library';

  @override
  String get compareSheetTitlePlaceAnitabi => 'Your place and Anitabi';

  @override
  String get compareSheetViewerOnly =>
      'You can only view this trip, so its stop stays as it is.';

  @override
  String get compareSheetExplainStopLibrary =>
      'Use this copies your library\'s value into this stop. Keep mine stops showing the difference.';

  @override
  String get compareSheetExplainPlaceAnitabi =>
      'Use this copies Anitabi\'s value into your place. Keep mine stops showing the difference.';

  @override
  String get compareNothing => 'Nothing';

  @override
  String compareLocationStopFromLibrary(String other, String where) {
    return '$other: $where of this stop';
  }

  @override
  String compareLocationPlaceFromAnitabi(String other, String where) {
    return '$other: $where of your place';
  }

  @override
  String get compareKeepMine => 'Keep mine';

  @override
  String get compareUseThis => 'Use this';

  @override
  String anitabiFrameSemantic(String name) {
    return 'Frame of $name';
  }

  @override
  String get anitabiNoSpots => 'Anitabi has no spots for this anime yet.';

  @override
  String get anitabiBlocked =>
      'Anitabi is refusing this network for now. That usually clears within a day; trying again right away makes it last longer.';

  @override
  String get anitabiUnreachable =>
      'Couldn\'t reach Anitabi. Check the connection and try again.';

  @override
  String get anitabiSaveToLibrary => 'Save to the library';

  @override
  String anitabiSaveToLibrarySubtitle(int count) {
    return '$count spots, labelled with the anime';
  }

  @override
  String get anitabiSaveAndAddToTrip => 'Save, and add them to a trip';

  @override
  String get anitabiSaveAndAddSubtitle =>
      'They wait in the trip\'s backlog until you plan them';

  @override
  String get anitabiTripPickerSubtitle =>
      'Spots already in the trip are skipped.';

  @override
  String get anitabiSavingSpots => 'Saving spots…';

  @override
  String anitabiDownloadingFrames(int done, int total) {
    return 'Downloading frames ($done/$total)…';
  }

  @override
  String anitabiAddingToTrip(String tripTitle) {
    return 'Adding to $tripTitle…';
  }

  @override
  String anitabiImportedNew(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Imported $count new spots.',
      one: 'Imported 1 new spot.',
    );
    return '$_temp0';
  }

  @override
  String anitabiAlreadyInLibrary(int count) {
    return '$count were already in your library.';
  }

  @override
  String anitabiAddedToTripSummary(int count, String tripTitle) {
    return 'Added $count to $tripTitle.';
  }

  @override
  String anitabiFramesDownloading(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count anime frames are downloading.',
      one: '1 anime frame is downloading.',
    );
    return '$_temp0';
  }

  @override
  String anitabiImportFailed(String error) {
    return 'Couldn\'t import the spots: $error';
  }

  @override
  String get anitabiSearchHint => 'Anime title, e.g. 響け！ユーフォニアム';

  @override
  String get anitabiSearchIntro =>
      'Find the anime, then pick which of its pilgrimage spots to save. Spots and frames come from Anitabi (anitabi.cn) under CC BY-NC-SA 4.0.';

  @override
  String get anitabiNoAnimeFound => 'No anime found. Try the Japanese title.';

  @override
  String get anitabiLoadingSpots => 'Loading the spots from Anitabi…';

  @override
  String anitabiSpotCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count spots',
      one: '1 spot',
    );
    return '$_temp0';
  }

  @override
  String anitabiWithoutLocation(int count) {
    return '$count without a location';
  }

  @override
  String anitabiChipAll(int count) {
    return 'All $count';
  }

  @override
  String anitabiChipWithFrames(int count) {
    return 'With frames $count';
  }

  @override
  String get anitabiInYourLibrary => 'in your library';

  @override
  String get anitabiNoLocationLabel => 'no location on Anitabi';

  @override
  String get anitabiImporting => 'Importing…';

  @override
  String anitabiImportButton(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Import $count spots',
      one: 'Import 1 spot',
    );
    return '$_temp0';
  }

  @override
  String get placeNameRequired => 'Give the place a name.';

  @override
  String get placeSaved => 'Saved.';

  @override
  String get placeEditingTitle => 'Editing';

  @override
  String get placeAddAnimeFrames => 'Add anime frames';

  @override
  String get placeUseAsCoverMenu => 'Use this frame as the cover';

  @override
  String get placeSaveToLibrary => 'Save to library';

  @override
  String get placeAddToTrip => 'Add to trip';

  @override
  String get placeVisitAlreadyToday => 'Today is on record already.';

  @override
  String get placeVisitAddedToday => 'Added a visit for today.';

  @override
  String get placeAboutThisSpot => 'About this spot';

  @override
  String get placeMyNote => 'My note';

  @override
  String get placeMyNoteHint =>
      'Notes only you can see, in every trip: angles, gear, what to try next time';

  @override
  String get placeFrameNotOnPhone =>
      'This frame isn\'t on this phone yet. Try again when you\'re online.';

  @override
  String placeAddedGalleryFrames(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other:
          'Added $count frames (saved on this phone only — gallery frames do not auto-sync).',
      one:
          'Added 1 frame (saved on this phone only — gallery frames do not auto-sync).',
    );
    return '$_temp0';
  }

  @override
  String get placeAddedImageLink => 'Added image link.';

  @override
  String get placeCoverUpdated => 'This frame is now the cover.';

  @override
  String get placeSavedToLibrary => 'Saved to your library.';

  @override
  String placeDeleteTitle(String name) {
    return 'Delete “$name”?';
  }

  @override
  String get placeDeleteBody =>
      'Its frames, notes and photos are deleted with it. Your labels stay.';

  @override
  String placeDeleted(String name) {
    return 'Deleted $name.';
  }

  @override
  String get placeRemovedKeptInTrips =>
      'Removed from your library. Its trips keep it.';

  @override
  String get placeDirectionsFailed => 'Couldn\'t open a maps app.';

  @override
  String get placeAnitabiMissing =>
      'Anitabi\'s data for this spot isn\'t on this phone any more.';

  @override
  String placeUpdateFailed(String error) {
    return 'Couldn\'t change the place: $error';
  }

  @override
  String placeAddAgainTitle(String name) {
    return 'Add “$name” again?';
  }

  @override
  String get placeAddSecondStopAction => 'Add a second stop';

  @override
  String placeAddAgainMessage(String tripTitle) {
    return '$tripTitle already has it. A second stop gets its own plan, for example one visit at dusk and one at night. Name it so the two are easy to tell apart.';
  }

  @override
  String placeAddedToTrip(String tripTitle) {
    return 'Added to $tripTitle. It waits in the backlog until you plan it.';
  }

  @override
  String get placeAnimeFrameFallback => 'Anime frame';

  @override
  String get placeUseAsCover => 'Use as cover';

  @override
  String get placeDeletedFrame => 'Deleted the frame.';

  @override
  String get placeFactGettingThere => 'Getting there';

  @override
  String get placeFactAbout => 'About';

  @override
  String get placeFactHours => 'Hours';

  @override
  String get placeFactContact => 'Contact';

  @override
  String get placeFactLinks => 'Links';

  @override
  String get placeLabelChip => 'Label';

  @override
  String get placeSourceAnitabi => 'Spot data from Anitabi, CC BY-NC-SA 4.0';

  @override
  String placeSourceOther(String source) {
    return 'Spot data from $source';
  }

  @override
  String get placeInYourTrips => 'In your trips';

  @override
  String get placeNoDatesYet => 'No dates yet';

  @override
  String get placeNoFramesYet => 'No anime frames yet';

  @override
  String get placeAddFrameButton => 'Add a frame';

  @override
  String placeFrameSemantic(int index) {
    return 'Anime frame $index';
  }

  @override
  String get placePreviousFrame => 'Previous frame';

  @override
  String get placeNextFrame => 'Next frame';

  @override
  String placeFrameDotLabel(int index) {
    return 'Frame $index';
  }

  @override
  String get placeTakePhotoNoFrame => 'no frame';

  @override
  String get placeTakePhotoWithFrame => 'with this frame';

  @override
  String get placeFloatFrame => 'Float frame';

  @override
  String get placeDirections => 'Directions';

  @override
  String get scopeSharedWithTrip => 'Shared with the trip';

  @override
  String get scopeOnlyYou => 'Only you';

  @override
  String get visitsNotVisited => 'Not visited yet';

  @override
  String visitsCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Visited $count times',
      one: 'Visited once',
    );
    return '$_temp0';
  }

  @override
  String visitsLastDate(String date) {
    return 'last $date';
  }

  @override
  String get visitsImHere => 'I\'m here';

  @override
  String get placeFieldAddress => 'Address';

  @override
  String get placeFieldGettingThereHint =>
      'Nearest station, where to stand, the best time of day';

  @override
  String get placeFieldLinksHint => 'One link per line';

  @override
  String get placeEditTooltip => 'Edit';

  @override
  String get placeDiscardChangesTitle => 'Discard your changes?';

  @override
  String get placeKeepEditing => 'Keep editing';

  @override
  String get placeDiscardButton => 'Discard';

  @override
  String get placeMyPhotos => 'My photos';

  @override
  String get placeAddPhotosTooltip => 'Add photos';

  @override
  String get placeMyPhotosEmpty =>
      'Photos you take here, or add from your gallery, show up here.';

  @override
  String get placePhotosNoTrip => 'No trip';

  @override
  String get placePhotosDeletedTrip => 'A deleted trip';

  @override
  String get placeSaveToDevice => 'Save to device';

  @override
  String get placeSavedToGallery => 'Saved to your gallery.';

  @override
  String get placeDeletedPhoto => 'Deleted the photo.';

  @override
  String get placeLocationTitle => 'Location';

  @override
  String get placeMovePin => 'Move pin';

  @override
  String get placeThisPlace => 'This place';

  @override
  String placeMapAttribution(String coords) {
    return '$coords · map © OpenStreetMap contributors';
  }

  @override
  String get addFrameSheetTitle => 'Add anime frame';

  @override
  String get addFrameChoosePhotos => 'Choose from photos';

  @override
  String get addFrameChoosePhotosSubtitle =>
      'Saved on this phone only — gallery frames do not auto-sync to shared trips.';

  @override
  String get addFrameAddLink => 'Add image link';

  @override
  String get addFrameAddLinkSubtitle =>
      'Paste an https:// image URL — syncs with everyone in a shared trip.';

  @override
  String get frameUrlLabel => 'Image URL';

  @override
  String get frameUrlEpisodeLabel => 'Episode (optional)';

  @override
  String get frameUrlEpisodeHint => 'e.g. 5';

  @override
  String get frameUrlSyncNote =>
      'Image links sync automatically across trip members. No image file is uploaded to our server.';

  @override
  String get frameUrlAddButton => 'Add';

  @override
  String get frameUrlEmpty => 'Enter an image link.';

  @override
  String frameUrlTooLong(int max) {
    return 'Image link must be at most $max characters.';
  }

  @override
  String get frameUrlHasSpaces => 'Image link cannot contain spaces.';

  @override
  String get frameUrlInvalid => 'Enter a valid http:// or https:// image link.';

  @override
  String get addStopFrameSheetTitle => 'Add anime frame to stop';

  @override
  String get addStopFrameDriveTitle => 'Upload photo via Google Drive';

  @override
  String get addStopFrameDriveSubtitle =>
      'Uploads to your Google Drive (drive.file) with an \"anyone with the link\" URL so trip members see it.';

  @override
  String get addStopFrameLinkSubtitle =>
      'Paste an https:// image URL — syncs with everyone in this trip.';

  @override
  String get addStopFrameLocalTitle => 'Choose from photos (this device only)';

  @override
  String get addStopFrameLocalSubtitle =>
      'Stays on this phone and does not upload or auto-sync.';

  @override
  String localFramesSyncNote(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other:
          '$count frames are saved on this phone only and will not auto-sync to trip members. Sync via your Google Drive, Share local frames in the Members tab, or add an image link.',
      one:
          '1 frame is saved on this phone only and will not auto-sync to trip members. Sync via your Google Drive, Share local frames in the Members tab, or add an image link.',
    );
    return '$_temp0';
  }

  @override
  String get localFramesSyncViaDrive => 'Sync via Google Drive';
}
