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
  String get libraryPlaceGone => 'This place is no longer in your library.';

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
  String get commonSave => 'Save';

  @override
  String get commonRemove => 'Remove';

  @override
  String get commonRename => 'Rename';

  @override
  String get commonClose => 'Close';

  @override
  String get commonRestore => 'Restore';

  @override
  String get commonBack => 'Back';

  @override
  String get commonMore => 'More';

  @override
  String get commonSearch => 'Search';

  @override
  String get commonNotNow => 'Not now';

  @override
  String get commonOk => 'OK';

  @override
  String get commonUndo => 'Undo';

  @override
  String get commonAdd => 'Add';

  @override
  String get commonEdit => 'Edit';

  @override
  String get tripListTitle => 'My Trips';

  @override
  String get tripListRecentlyDeleted => 'Recently deleted';

  @override
  String get tripListJoin => 'Join a trip';

  @override
  String get tripListAccount => 'Account';

  @override
  String tripListLoadFailed(String error) {
    return 'Couldn\'t load your trips: $error';
  }

  @override
  String get tripListFilterAll => 'All';

  @override
  String get tripListFilterShared => 'Shared';

  @override
  String get tripListFilterPrivate => 'Private';

  @override
  String get tripListNewTrip => 'New trip';

  @override
  String tripListCreateFailed(String error) {
    return 'Couldn\'t create the trip: $error';
  }

  @override
  String get tripListNoShared => 'No shared trips yet';

  @override
  String get tripListNoSharedHint =>
      'Trips you share with friends, or join from an invite, show up here.';

  @override
  String get tripListNoPrivate => 'No private trips';

  @override
  String get tripListNoPrivateHint => 'Trips only you can see show up here.';

  @override
  String get tripListEmptyTitle => 'No trips yet';

  @override
  String get tripListEmptyBody =>
      'Name your trip and pick the dates, then add the spots you want to visit.';

  @override
  String get tripListJoinWithInvite => 'Join a trip with an invite';

  @override
  String get tripListSectionOngoing => 'Ongoing';

  @override
  String get tripListSectionComingUp => 'Coming up';

  @override
  String get tripListSectionUndated => 'No dates yet';

  @override
  String get tripListSectionFinished => 'Finished';

  @override
  String get tripCardNoDates => 'No dates yet';

  @override
  String get tripCardMembersOnlyYou => 'Only you so far';

  @override
  String tripCardMembersOne(String name) {
    return 'You and $name';
  }

  @override
  String tripCardMembersTwo(String a, String b) {
    return 'You, $a and $b';
  }

  @override
  String tripCardMembersMany(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'You and $count others',
      one: 'You and 1 other',
    );
    return '$_temp0';
  }

  @override
  String get tripCardShared => 'Shared';

  @override
  String tripCardStarts(String date) {
    return 'Starts $date';
  }

  @override
  String get tripFormFirstDayHelp => 'First day of the trip';

  @override
  String get tripFormEditTitle => 'Edit trip';

  @override
  String get tripFormName => 'Name';

  @override
  String get tripFormNameHint => 'Kyoto pilgrimage';

  @override
  String get tripFormDescription => 'Description (optional)';

  @override
  String get tripFormDescriptionHint => 'What the trip is about';

  @override
  String get tripFormStartDate => 'Start date';

  @override
  String get tripFormDecideLater => 'Decide later';

  @override
  String get tripFormClearStartDate => 'Clear the start date';

  @override
  String get tripFormDays => 'Days';

  @override
  String get tripFormOneDayFewer => 'One day fewer';

  @override
  String get tripFormOneMoreDay => 'One more day';

  @override
  String get tripFormDatesLater =>
      'You can set the dates later. Days can be added or removed in the planner.';

  @override
  String tripFormEnds(String date) {
    return 'Ends $date. Days can be added or removed in the planner.';
  }

  @override
  String get tripFormDaysInPlanner =>
      'Days are added and removed in the planner.';

  @override
  String get tripFormCreate => 'Create trip';

  @override
  String get tripErrorNeedName => 'Give the trip a name.';

  @override
  String tripErrorDayCount(int max) {
    return 'A trip has 1 to $max days.';
  }

  @override
  String get tripErrorTripGone => 'This trip no longer exists.';

  @override
  String tripErrorPinnedTooEarlyNoDate(int day) {
    return 'Day $day is pinned to an earlier date, which comes too early for this start date. Pick an earlier start date, or unpin that day first.';
  }

  @override
  String tripErrorPinnedTooEarly(int day, String date) {
    return 'Day $day is pinned to $date, which comes too early for this start date. Pick an earlier start date, or unpin that day first.';
  }

  @override
  String tripErrorDescriptionTooLong(int max) {
    return 'A description can be up to $max characters.';
  }

  @override
  String get tripErrorNeedStopName => 'Give the stop a name.';

  @override
  String tripErrorNoteTooLong(int max) {
    return 'A trip note can be at most $max characters.';
  }

  @override
  String get tripErrorNeedSpotName => 'Give the spot a name.';

  @override
  String get tripErrorStopGone => 'This stop is no longer in the trip.';

  @override
  String get tripErrorDuplicateImageLink =>
      'This stop already has that image link.';

  @override
  String get tripErrorFrameNotOnStop =>
      'Only frames attached to this stop can be removed here.';

  @override
  String tripErrorSpotNoteTooLong(int max) {
    return 'A spot note can be at most $max characters.';
  }

  @override
  String get tripErrorGroupNeedsTwo => 'Pick at least two stops to group.';

  @override
  String get tripErrorMergeNeedsTwo => 'Pick at least two stops to merge.';

  @override
  String tripErrorMergedNoteTooLong(int max) {
    return 'Their trip notes together are longer than $max characters. Shorten them first.';
  }

  @override
  String get tripErrorKeptStopGone => 'The stop to keep is gone.';

  @override
  String get tripErrorNeedGroupName => 'Give the group a name.';

  @override
  String tripErrorGroupNameTooLong(int max) {
    return 'A group name can be at most $max characters.';
  }

  @override
  String get trashEntryDayFallback => 'A day';

  @override
  String get trashEntryNoStops => 'No stops planned';

  @override
  String trashEntryWithOne(String name) {
    return 'With $name';
  }

  @override
  String trashEntryWithTwo(String a, String b) {
    return 'With $a and $b';
  }

  @override
  String trashEntryWithMany(String first, int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'With $first and $count more',
    );
    return '$_temp0';
  }

  @override
  String get memberNameSomeone => 'Someone';

  @override
  String get memberNameYou => 'You';

  @override
  String get memberNameFormer => 'A former member';

  @override
  String get tripSyncPending => 'Not synced yet';

  @override
  String get tripSyncOffline =>
      'Offline. Changes sync once you\'re back online';

  @override
  String get tripSyncError =>
      'Couldn\'t sync this trip. Your changes are kept on this phone';

  @override
  String get tripArrivalGetting => 'Getting this trip\'s days and stops…';

  @override
  String tripArrivalDriveFrames(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other:
          '$count frames shared on Google Drive aren\'t on this phone yet. Download them?',
      one:
          '1 frame shared on Google Drive isn\'t on this phone yet. Download it?',
    );
    return '$_temp0';
  }

  @override
  String get tripArrivalDownload => 'Download';

  @override
  String get tripArrivalDownloading =>
      'Downloading the frames in the background. The Members tab shows how far it is.';

  @override
  String tripPlanLoadFailed(String error) {
    return 'Couldn\'t load this trip: $error';
  }

  @override
  String get tripPlanDeleted => 'This trip was deleted.';

  @override
  String tripPlanDayCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count days',
      one: '1 day',
    );
    return '$_temp0';
  }

  @override
  String get tripPlanViewOnly => 'View only';

  @override
  String get tripPlanEditTrip => 'Edit trip';

  @override
  String get tripPlanExportGpx => 'Export route (GPX)';

  @override
  String get tripPlanExportGeoJson => 'Export route (GeoJSON)';

  @override
  String get tripPlanRecentlyDeleted => 'Recently deleted';

  @override
  String get tripPlanDeleteTrip => 'Delete trip';

  @override
  String get tripPlanLeaveTrip => 'Leave trip';

  @override
  String get tripPlanPilgrimageMap => 'Pilgrimage map';

  @override
  String get tripPlanInvitePeople => 'Invite people';

  @override
  String tripPlanDeleteTitle(String title) {
    return 'Delete “$title”?';
  }

  @override
  String get tripPlanDeleteBodyShared =>
      'Its days, stops and schedule go too, for everyone in it. For 30 days you can restore it from My Trips → Recently deleted.';

  @override
  String get tripPlanDeleteBody =>
      'Its days, stops and schedule go too. For 30 days you can restore it from My Trips → Recently deleted.';

  @override
  String tripPlanDeleteFailed(String error) {
    return 'Couldn\'t delete the trip: $error';
  }

  @override
  String get tripPlanStillLoading => 'Trip details are still loading.';

  @override
  String get tripPlanExportNoCoordinates =>
      'None of the stops in this trip have coordinates to export.';

  @override
  String tripPlanExported(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Exported $count stops.',
      one: 'Exported 1 stop.',
    );
    return '$_temp0';
  }

  @override
  String tripPlanExportedSkipped(int count, int skipped) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Exported $count stops ($skipped without coordinates skipped).',
      one: 'Exported 1 stop ($skipped without coordinates skipped).',
    );
    return '$_temp0';
  }

  @override
  String tripPlanExportFailed(String error) {
    return 'Couldn\'t export route: $error';
  }

  @override
  String get dayMapLocationOff =>
      'Location service is turned off on this device.';

  @override
  String get dayMapLocationDenied => 'Location permission denied.';

  @override
  String get dayMapNoLocation => 'Couldn\'t obtain GPS location.';

  @override
  String dayMapLocationFailed(String error) {
    return 'Couldn\'t obtain GPS location: $error';
  }

  @override
  String dayMapStopCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count stops',
      one: '1 stop',
    );
    return '$_temp0';
  }

  @override
  String get dayMapSignInToEdit =>
      'Please sign in to make changes to a shared trip.';

  @override
  String get dayMapMarkedVisited => 'Marked visited for the trip.';

  @override
  String get dayMapMarkedVisitedAndLogged =>
      'Marked visited for the trip, and added to your visits.';

  @override
  String get dayMapUnmarkedVisited => 'No longer marked visited.';

  @override
  String dayMapLoadTripFailed(String error) {
    return 'Couldn\'t load trip: $error';
  }

  @override
  String get dayMapTripUnavailable => 'This trip is not available.';

  @override
  String dayMapLoadPlanFailed(String error) {
    return 'Couldn\'t load plan: $error';
  }

  @override
  String get dayMapNoPlan => 'This trip has no plan yet.';

  @override
  String get dayMapFitRoute => 'Fit route on map';

  @override
  String get dayMapCenterOnMe => 'Center on my location';

  @override
  String get dayMapEmptyDayTitle => 'No stops on this day';

  @override
  String get dayMapEmptyDayBody =>
      'Add stops from the plan or pick another day to view its pilgrimage map.';

  @override
  String get dayMapNoStops => 'No stops';

  @override
  String dayMapAllVisited(int count) {
    return '🎉 All $count visited!';
  }

  @override
  String dayMapVisitedProgress(int done, int total, int left) {
    return '$done of $total visited · $left left';
  }

  @override
  String dayMapDayToday(String day) {
    return '$day (Today)';
  }

  @override
  String dayMapGroupPosition(String group, int position, int total) {
    return '$group · $position of $total';
  }

  @override
  String get dayMapPreviousInGroup => 'Previous stop in the group';

  @override
  String get dayMapNextInGroup => 'Next stop in the group';

  @override
  String get dayMapVisited => 'Visited';

  @override
  String get dayMapMarkVisited => 'Mark visited';

  @override
  String get dayMapTakePhoto => 'Take photo';

  @override
  String get dayMapStopDetails => 'Stop details';

  @override
  String tripTrashWhen(String kind, int days, String date) {
    String _temp0 = intl.Intl.selectLogic(kind, {
      'today': 'today',
      'yesterday': 'yesterday',
      'ago': '$days days ago',
      'other': 'on $date',
    });
    return '$_temp0';
  }

  @override
  String tripTrashLoadFailed(String error) {
    return 'Couldn\'t load the deleted items: $error';
  }

  @override
  String get tripTrashEmpty =>
      'Nothing deleted in the last 30 days.\nDeleted days and stops wait here for 30 days.';

  @override
  String get tripTrashIntroEditor =>
      'Deleted days and stops stay here for 30 days. Restore puts them back where they were, with their schedule.';

  @override
  String get tripTrashIntroViewer =>
      'Deleted days and stops stay here for 30 days. People who can edit the trip can restore them.';

  @override
  String get tripTrashRestoredDay => 'Restored the day.';

  @override
  String tripTrashRestored(String name) {
    return 'Restored $name.';
  }

  @override
  String tripTrashRestoreFailed(String error) {
    return 'Couldn\'t restore it: $error';
  }

  @override
  String tripTrashDeletedBy(int left, String who, String when) {
    String _temp0 = intl.Intl.pluralLogic(
      left,
      locale: localeName,
      other: '$who deleted it $when · $left days left',
      one: '$who deleted it $when · 1 day left',
    );
    return '$_temp0';
  }

  @override
  String tripTrashDayTitle(String title) {
    return 'Day: $title';
  }

  @override
  String get tripTrashTripsTitle => 'Recently deleted trips';

  @override
  String tripTrashTripsLoadFailed(String error) {
    return 'Couldn\'t load the deleted trips: $error';
  }

  @override
  String get tripTrashTripsEmpty => 'No trips deleted in the last 30 days.';

  @override
  String get tripTrashTripsIntro =>
      'A deleted trip stays here for 30 days. Restoring a shared trip brings it back for everyone in it.';

  @override
  String tripTrashRestoredTrip(String title) {
    return 'Restored “$title”.';
  }

  @override
  String get tripTrashOpen => 'Open';

  @override
  String tripTrashTripRestoreFailed(String error) {
    return 'Couldn\'t restore the trip: $error';
  }

  @override
  String tripTrashTripDeleted(int left, String when) {
    String _temp0 = intl.Intl.pluralLogic(
      left,
      locale: localeName,
      other: 'Deleted $when · $left days left',
      one: 'Deleted $when · 1 day left',
    );
    return '$_temp0';
  }

  @override
  String tripTrashTripDeletedShared(int left, String when) {
    String _temp0 = intl.Intl.pluralLogic(
      left,
      locale: localeName,
      other: 'Deleted $when · $left days left · Shared',
      one: 'Deleted $when · 1 day left · Shared',
    );
    return '$_temp0';
  }

  @override
  String get tripActivityToday => 'Today';

  @override
  String get tripActivityYesterday => 'Yesterday';

  @override
  String get tripActivityTitle => 'What changed';

  @override
  String tripActivityLoadFailed(String error) {
    return 'Couldn\'t load the changes: $error';
  }

  @override
  String get tripActivityEmpty =>
      'No changes in the last 30 days.\nWhen someone in the trip adds, moves or deletes something, it shows here.';

  @override
  String tripActivityNotSent(String time) {
    return '$time · Not sent yet';
  }

  @override
  String get tripActivityTooltipNew => 'What changed (new)';

  @override
  String get tripActivityUnreadLabel => 'Changed since you last looked';

  @override
  String get stopFactGettingThere => 'Getting there';

  @override
  String get stopFactAbout => 'About';

  @override
  String get stopFactHours => 'Hours';

  @override
  String get stopFactContact => 'Contact';

  @override
  String get stopFactLinks => 'Links';

  @override
  String get stopSignInToEdit => 'Please sign in to edit a shared trip.';

  @override
  String get stopPlaceNotInLibrary =>
      'This place is no longer in your library.';

  @override
  String stopChangeFailed(String error) {
    return 'Couldn\'t change the stop: $error';
  }

  @override
  String get stopSavedToLibrary => 'Saved to your library.';

  @override
  String stopSaveToLibraryFailed(String error) {
    return 'Couldn\'t save it to your library: $error';
  }

  @override
  String stopSavedAllToLibrary(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Saved $count places to your library.',
      one: 'Saved 1 place to your library.',
    );
    return '$_temp0';
  }

  @override
  String stopSaveAllToLibraryFailed(String error) {
    return 'Couldn\'t save them to your library: $error';
  }

  @override
  String get stopNameRequired => 'Give the stop a name.';

  @override
  String get stopSaved => 'Saved.';

  @override
  String get stopGone => 'This stop is no longer in the trip.';

  @override
  String get stopTripUnavailable => 'This trip is not available.';

  @override
  String get stopNotOnDay => 'Not on a day yet';

  @override
  String get stopEditing => 'Editing';

  @override
  String get stopMenuUploadViaDrive => 'Upload photo via Google Drive';

  @override
  String get stopMenuAddFrameLink => 'Add frame link';

  @override
  String get stopMenuAddLocalFrame => 'Add local frame';

  @override
  String get stopAddToDay => 'Add to a day';

  @override
  String get stopMoveToAnotherDay => 'Move to another day';

  @override
  String get stopBackToBacklog => 'Back to the backlog';

  @override
  String get stopTakeOutOfGroup => 'Take out of the group';

  @override
  String get stopRemoveFromTrip => 'Remove from the trip';

  @override
  String get stopNoMapsApp => 'Couldn\'t open a maps app.';

  @override
  String get stopInThePlan => 'In the plan';

  @override
  String get stopTripNote => 'Trip note';

  @override
  String get stopTripNoteHint =>
      'A note for everyone in the trip: where to meet, who has the tickets';

  @override
  String get stopAboutThisSpot => 'About this spot';

  @override
  String get stopFactsFooter =>
      'This trip has its own copy of the facts. Edits change it for everyone in the trip, not your library.';

  @override
  String get stopVisitAlreadyToday => 'Today is on record already.';

  @override
  String get stopVisitAddedToday => 'Added a visit for today.';

  @override
  String get stopMyNote => 'My note';

  @override
  String get stopMyNoteHint =>
      'Notes only you can see, in every trip: angles, gear, what to try next time';

  @override
  String stopSourceCopied(String source) {
    return '$source · copied into this trip';
  }

  @override
  String get stopFrameNotOnPhone =>
      'This frame isn\'t on this phone yet. Try again when you\'re online.';

  @override
  String get stopSignInToChange =>
      'Please sign in to make changes to a shared trip.';

  @override
  String stopAddedLocalFrames(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Added $count frames (saved on this phone only).',
      one: 'Added 1 frame (saved on this phone only).',
    );
    return '$_temp0';
  }

  @override
  String stopUploadingFrames(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Uploading $count frames to Google Drive in the background.',
      one: 'Uploading 1 frame to Google Drive in the background.',
    );
    return '$_temp0';
  }

  @override
  String get stopAddedFrameLink => 'Added image link to this stop.';

  @override
  String get stopAnimeFrame => 'Anime frame';

  @override
  String get stopFloatFrame => 'Float frame';

  @override
  String get stopRemoveFromStop => 'Remove from stop';

  @override
  String get stopRemovedFrame => 'Removed frame from stop.';

  @override
  String get stopMarkedVisited => 'Marked visited for the trip.';

  @override
  String get stopUnmarkedVisited => 'No longer marked visited.';

  @override
  String get stopMarkedVisitedAndAdded =>
      'Marked visited for the trip, and added to your visits.';

  @override
  String get stopRenameTitle => 'Rename this stop';

  @override
  String stopRenamed(String name) {
    return 'Renamed to $name. Your library keeps its own name.';
  }

  @override
  String stopTookOutOfGroup(String name, String group) {
    return 'Took $name out of $group.';
  }

  @override
  String stopMovedToBacklog(String name) {
    return 'Moved $name to the backlog.';
  }

  @override
  String stopRemoveTitle(String name) {
    return 'Remove “$name”?';
  }

  @override
  String get stopRemoveBody =>
      'It goes for everyone in the trip. Your library is not changed.';

  @override
  String stopRemoveBodyOnDay(String day) {
    return 'It goes for everyone in the trip, and comes off $day. Your library is not changed.';
  }

  @override
  String stopRemoved(String name) {
    return 'Removed $name.';
  }

  @override
  String stopAddedToDay(String name, String day) {
    return 'Added $name to $day.';
  }

  @override
  String stopMovedToDay(String name, String day) {
    return 'Moved $name to $day.';
  }

  @override
  String get stopLabel => 'Label';

  @override
  String get stopPlan => 'Plan';

  @override
  String get stopBacklogHint => 'Not on a day yet. It waits in the backlog.';

  @override
  String stopMinutes(int minutes) {
    return '$minutes min';
  }

  @override
  String get stopFixed => 'fixed';

  @override
  String get stopVisitedFooter =>
      'Marking it visited shows for everyone in the trip, and also adds a visit to your own history.';

  @override
  String get stopFirstOfDay => 'First stop of the day';

  @override
  String stopAfter(String name) {
    return 'After $name';
  }

  @override
  String stopAfterWithTravel(String name, int minutes) {
    return 'After $name · $minutes min on the way';
  }

  @override
  String get stopVisited => 'Visited';

  @override
  String get stopMarkVisited => 'Mark visited';

  @override
  String get stopTime => 'Time';

  @override
  String get stopAddTime => 'Add time (optional)';

  @override
  String get stopStarts => 'Starts';

  @override
  String get stopChangeTime => 'Change time';

  @override
  String get stopSetTime => 'Set a time';

  @override
  String get stopStay => 'Stay';

  @override
  String get stopShorter => '5 minutes shorter';

  @override
  String get stopLonger => '5 minutes longer';

  @override
  String get stopTravelOn => 'Travel on';

  @override
  String get stopLessTravel => '5 minutes less travel';

  @override
  String get stopMoreTravel => '5 minutes more travel';

  @override
  String stopConflict(String time) {
    return 'Starts before the stop before it is done ($time).';
  }

  @override
  String get stopNotInLibrary => 'Not in your library';

  @override
  String get stopNotInLibraryBody =>
      'Save this spot to your library for a note, visits and photos of your own, in every trip. The trip keeps its own copy either way.';

  @override
  String stopSaveAll(int count) {
    return 'Save all $count';
  }

  @override
  String get stopSaveToMyLibrary => 'Save to my library';

  @override
  String get stopInLibrary => 'In your library';

  @override
  String get stopInLibraryBody =>
      'Your note, visits and photos belong to your place, so they follow you to every trip.';

  @override
  String get stopOpenMyPlace => 'Open my place';

  @override
  String get newSpotLinkNoLocation =>
      'That link has no location in it. Share the place from Google Maps and paste that link.';

  @override
  String newSpotNothingFound(String query) {
    return 'Nothing found for “$query”. Try the name in Japanese, or paste a Google Maps link.';
  }

  @override
  String get newSpotSearchCredit =>
      'Search by Nominatim · data © OpenStreetMap contributors';

  @override
  String get newSpotSearchFailed =>
      'Couldn\'t search right now. Check the connection and try again.';

  @override
  String get newSpotMovedPin => 'Moved the pin.';

  @override
  String newSpotDuplicateTitle(String name) {
    return '“$name” is already in your library';
  }

  @override
  String newSpotDuplicateOpen(int meters) {
    return 'It is $meters m from this pin. Open it instead of adding a second one?';
  }

  @override
  String newSpotDuplicateUse(int meters) {
    return 'It is $meters m from this pin. Add it to the trip instead of a new spot?';
  }

  @override
  String get newSpotAddNew => 'Add a new one';

  @override
  String get newSpotOpenIt => 'Open it';

  @override
  String get newSpotUseIt => 'Use it';

  @override
  String newSpotAddedFromLibrary(String name) {
    return 'Added $name from your library.';
  }

  @override
  String get newSpotLocationOff => 'Location is turned off on this device.';

  @override
  String get newSpotAllowLocation =>
      'Allow location access to use your position.';

  @override
  String get newSpotNoFix =>
      'Couldn\'t find your position. Try again in the open.';

  @override
  String newSpotLocateFailed(String error) {
    return 'Couldn\'t find your position: $error';
  }

  @override
  String get newSpotPlaceNameRequired => 'Give the place a name.';

  @override
  String get newSpotSpotNameRequired => 'Give the spot a name.';

  @override
  String newSpotAdded(String name) {
    return 'Added $name.';
  }

  @override
  String newSpotAddFailed(String error) {
    return 'Couldn\'t add the spot: $error';
  }

  @override
  String newSpotSavedToLibrary(String name) {
    return 'Saved $name to your library.';
  }

  @override
  String newSpotSaveFailed(String error) {
    return 'Couldn\'t save the place: $error';
  }

  @override
  String get newSpotTitleMove => 'Move the pin';

  @override
  String get newSpotTitleSpot => 'New spot';

  @override
  String get newSpotTitlePlace => 'New place';

  @override
  String get newSpotSearchHint => 'Search a place, or paste a Google Maps link';

  @override
  String get newSpotUseMyLocation => 'Use my location';

  @override
  String newSpotPinAt(String lat, String lng) {
    return 'Move the map so the pin sits on the spot. Pin at $lat, $lng';
  }

  @override
  String get newSpotName => 'Name';

  @override
  String get newSpotAddressOptional => 'Address (optional)';

  @override
  String get newSpotNotesOptional => 'Notes (optional)';

  @override
  String get newSpotSaveLocation => 'Save location';

  @override
  String get newSpotAddToTrip => 'Add to trip';

  @override
  String get newSpotSaveToLibrary => 'Save to library';

  @override
  String libraryPickerAdded(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Added $count stops.',
      one: 'Added 1 stop.',
    );
    return '$_temp0';
  }

  @override
  String libraryPickerAddFailed(String error) {
    return 'Couldn\'t add the stops: $error';
  }

  @override
  String get libraryPickerTitle => 'Add from library';

  @override
  String libraryPickerLoadFailed(String error) {
    return 'Couldn\'t load your library: $error';
  }

  @override
  String get libraryPickerEmpty =>
      'Your library is empty. Places you save show up here, so you can add them to any trip. For now, add a new spot from the map instead.';

  @override
  String libraryPickerSearchHint(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Search $count places',
      one: 'Search 1 place',
    );
    return '$_temp0';
  }

  @override
  String get libraryPickerAlreadyAgain =>
      'Already in this trip, added again as a second stop';

  @override
  String get libraryPickerAlready => 'Already in this trip';

  @override
  String get libraryPickerSavedPlace => 'Saved place';

  @override
  String get libraryPickerAddTo => 'Add to:';

  @override
  String get libraryPickerBacklog => 'Backlog';

  @override
  String get libraryPickerPick => 'Pick places to add';

  @override
  String libraryPickerAddStops(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Add $count stops',
      one: 'Add 1 stop',
    );
    return '$_temp0';
  }

  @override
  String get framesPackErrorListMissing =>
      'This frame pack is damaged: its frame list is missing.';

  @override
  String get framesPackErrorListUnreadable =>
      'This frame pack is damaged: its frame list is unreadable.';

  @override
  String get framesPackErrorTripGone => 'This trip is no longer available.';

  @override
  String get framesPackErrorNotAPack =>
      'This file isn\'t a trip frames pack from this app.';

  @override
  String get framesPackErrorNewerVersion =>
      'This frame pack is from a newer version of the app. Update the app, then try again.';

  @override
  String get framesPackErrorInvalid =>
      'This file isn\'t a valid trip frames pack.';

  @override
  String get framesPackNotOnWebTitle => 'Not available on Web';

  @override
  String get framesPackShareNotOnWeb =>
      'Sharing offline frame pack files requires the mobile or desktop app. Use Google Drive sync instead.';

  @override
  String get framesPackImportNotOnWeb =>
      'Importing offline frame pack files requires the mobile or desktop app.';

  @override
  String get framesPackCantPrepare => 'Can\'t prepare frames pack';

  @override
  String get framesPackCantRead => 'Can\'t read this frame pack';

  @override
  String get framesPackNoLocalTitle => 'No local-only frames';

  @override
  String framesPackAllLinked(String trip) {
    return 'Every frame in \"$trip\" already has an image link or is not on this device.';
  }

  @override
  String get framesPackShareLocal => 'Share local frames';

  @override
  String framesPackShareBody(String frames, String stops, String size) {
    return '$frames across $stops, about $size.\n\nOnly frames stored on this device without an image link are included. Send the file to your trip members so they can import them.';
  }

  @override
  String framesPackFrames(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count frames',
      one: '1 frame',
    );
    return '$_temp0';
  }

  @override
  String framesPackStops(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count stops',
      one: '1 stop',
    );
    return '$_temp0';
  }

  @override
  String get framesPackExportShare => 'Export & share';

  @override
  String get framesPackPacking => 'Packing frames';

  @override
  String get framesPackExportFailed => 'Couldn\'t export frames';

  @override
  String get framesPackImportTitle => 'Import local frames?';

  @override
  String framesPackImportFrom(String trip, String frames, String stops) {
    return 'From \"$trip\": $frames for $stops.';
  }

  @override
  String framesPackImportFromDated(
    String date,
    String trip,
    String frames,
    String stops,
  ) {
    return 'Exported on $date from \"$trip\": $frames for $stops.';
  }

  @override
  String framesPackImportOtherTrip(String trip) {
    return 'Note: this pack was exported from a different trip; only matching spots in \"$trip\" will be updated.';
  }

  @override
  String get framesPackImportKeeps =>
      'Existing frames stay untouched and duplicates are skipped.';

  @override
  String get framesPackImport => 'Import';

  @override
  String framesPackImporting(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Importing $count frames in the background.',
      one: 'Importing 1 frame in the background.',
    );
    return '$_temp0';
  }

  @override
  String get framesPackCannotSyncTitle => 'Cannot sync to trip';

  @override
  String get framesPackCannotSync =>
      'Only owners and editors of a shared trip can sync frames via Google Drive.';

  @override
  String get framesPackSignInTitle => 'Sign in required';

  @override
  String get framesPackSignInToSync =>
      'Please sign in with Google before syncing frames through Google Drive.';

  @override
  String framesPackAlreadyUploading(String trip) {
    return 'Already uploading the frames of \"$trip\".';
  }

  @override
  String get framesPackAllSyncedTitle => 'All frames synced';

  @override
  String get framesPackSyncTitle => 'Sync via my Google Drive';

  @override
  String framesPackRelinked(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other:
          '$count frames\' Drive links no longer work, so they are uploaded again.',
      one: '1 frame\'s Drive link no longer works, so it is uploaded again.',
    );
    return '$_temp0';
  }

  @override
  String framesPackSyncBody(int count, String trip, String folder) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other:
          '$count local frames in \"$trip\" will be shared with trip members. A small frame (up to 800 px) that is the same image as an Anitabi scene already on this phone uses that Anitabi link. The rest are uploaded to a folder for this trip in \"$folder\" in your own Google Drive, shared as \"anyone with the link can view\" so trip members can load them.',
      one:
          '1 local frame in \"$trip\" will be shared with trip members. A small frame (up to 800 px) that is the same image as an Anitabi scene already on this phone uses that Anitabi link. The rest are uploaded to a folder for this trip in \"$folder\" in your own Google Drive, shared as \"anyone with the link can view\" so trip members can load them.',
    );
    return '$_temp0';
  }

  @override
  String get framesPackLinkPrivacy =>
      'Anyone holding a link can view that image (or, with the folder\'s link, the trip\'s folder). Trip Planner uses the drive.file permission and only accesses files it creates.';

  @override
  String get framesPackLinkPrivacyShort =>
      'Anyone holding a link can view that image (or, with the folder\'s link, the trip\'s folder). Trip Planner uses drive.file and only accesses files it creates.';

  @override
  String get framesPackDriveRemovalHint =>
      'The files stay in your Google Drive until you remove them: in the trip\'s Members tab (Remove my frames from Google Drive) or in Settings. Deleting, unsharing or leaving the trip removes them too.';

  @override
  String get framesPackSyncBackground =>
      'The upload runs in the background: you can keep using the app, switch apps or turn the screen off.';

  @override
  String get framesPackUploadQuality => 'Upload quality';

  @override
  String get framesPackUploadSync => 'Upload & sync';

  @override
  String get framesPackDriveConnectFailed =>
      'Couldn\'t connect to Google Drive';

  @override
  String framesPackUploading(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Uploading $count frames to Google Drive in the background.',
      one: 'Uploading 1 frame to Google Drive in the background.',
    );
    return '$_temp0';
  }

  @override
  String get framesPackCheckingLinks => 'Checking shared links';

  @override
  String framesPackCheckedLinks(int done, int total) {
    return 'Checked $done of $total Drive links. Frames whose file is gone from Drive will be uploaded again.';
  }

  @override
  String framesPackAlreadyDownloading(String trip) {
    return 'Already downloading the frames of \"$trip\".';
  }

  @override
  String framesPackAllOnPhone(String trip) {
    return 'Every frame in \"$trip\" is already on this phone.';
  }

  @override
  String framesPackDownloading(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Downloading $count frames in the background.',
      one: 'Downloading 1 frame in the background.',
    );
    return '$_temp0';
  }

  @override
  String get framesPackCannotUploadTitle => 'Cannot upload to trip';

  @override
  String get framesPackCannotUpload =>
      'Only owners and editors of a shared trip can upload frames via Google Drive.';

  @override
  String get framesPackSignInToUpload =>
      'Please sign in with Google before uploading frames to Google Drive.';

  @override
  String get framesPackUploadTitle => 'Upload via my Google Drive';

  @override
  String framesPackUploadBody(String folder) {
    return 'Selected photos will be uploaded to a folder for this trip in \"$folder\" in your own Google Drive, shared as \"anyone with the link can view\" so trip members can see them.';
  }

  @override
  String get framesPackChoosePhotos => 'Choose photos';

  @override
  String tripMembersLoadFailed(String error) {
    return 'Couldn\'t load who\'s in this trip: $error';
  }

  @override
  String get tripMembersSignedOut =>
      'You\'re signed out. Sign in to sync this trip, see who\'s in it, or leave it.';

  @override
  String get tripMembersPlanTogether => 'Plan this trip together';

  @override
  String get tripMembersPlanTogetherBody =>
      'Invite friends with a link, a QR code or a 6-letter code. You choose whether they can edit or only view.';

  @override
  String get tripMembersInvitePeople => 'Invite people';

  @override
  String get tripMembersSharedWithTrip => 'Shared with the trip';

  @override
  String get tripMembersSharedDaysStops => 'Days and stops';

  @override
  String get tripMembersSharedTimes => 'Times and travel';

  @override
  String get tripMembersSharedTripNotes => 'Trip notes';

  @override
  String get tripMembersSharedSpotFacts => 'Spot facts';

  @override
  String get tripMembersOnlyYou => 'Only you';

  @override
  String get tripMembersPrivateLibrary => 'Your library';

  @override
  String get tripMembersPrivateNotes => 'My notes';

  @override
  String get tripMembersPrivatePhotos => 'Photos, visits & gallery frames';

  @override
  String tripMembersPeopleCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count people',
      one: '1 person',
    );
    return '$_temp0';
  }

  @override
  String get tripMembersInvite => 'Invite';

  @override
  String get tripMembersStopSharing => 'Stop sharing';

  @override
  String get tripMembersLeaveTrip => 'Leave trip';

  @override
  String get tripMembersLeaveNote =>
      'You keep your own copy of the trip, as it is when you leave. It just stops syncing.';

  @override
  String tripMembersStopSharingTitle(String trip) {
    return 'Stop sharing $trip?';
  }

  @override
  String get tripMembersFailStopSharing => 'Couldn\'t stop sharing';

  @override
  String get tripMembersGalleryFrames => 'Custom gallery frames';

  @override
  String get tripMembersGalleryFramesEditor =>
      'Gallery frames stay on each phone to avoid Firebase Storage egress fees. Sync them through your own Google Drive, or share a compact frames file offline.';

  @override
  String get tripMembersGalleryFramesViewer =>
      'Gallery frames stay on each phone. Import a frames file shared by another trip member, or share your own local frames offline.';

  @override
  String tripMembersFramesNotOnDrive(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count frames on this phone aren\'t on Google Drive yet.',
      one: '1 frame on this phone isn\'t on Google Drive yet.',
    );
    return '$_temp0';
  }

  @override
  String get tripMembersRemoveFromDrive => 'Remove my frames from Google Drive';

  @override
  String tripMembersDownloadCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Download $count frames for offline',
      one: 'Download 1 frame for offline',
    );
    return '$_temp0';
  }

  @override
  String get tripMembersDownloadFrames => 'Download frames for offline';

  @override
  String get tripMembersImportFrames => 'Import local frames';

  @override
  String tripMembersLeaveTitle(String trip) {
    return 'Leave $trip?';
  }

  @override
  String get tripMembersLeaveBody =>
      'You keep your own copy of the trip, as it is when you leave. It just stops syncing. To join again, you need a new invite.';

  @override
  String get tripMembersLeave => 'Leave';

  @override
  String get tripMembersFailLeave => 'Couldn\'t leave the trip';

  @override
  String tripMembersLeft(String trip) {
    return 'You left $trip. Your copy is still here.';
  }

  @override
  String get tripMembersNobodyJoined =>
      'Nobody else has joined, so it just becomes private again.';

  @override
  String tripMembersNameList(String names, String last) {
    return '$names and $last';
  }

  @override
  String get tripMembersNameSeparator => ', ';

  @override
  String tripMembersKeepCopyThen(int count, String who) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other:
          '$who keep their own copy of the trip, as it is then. It just stops syncing.',
      one:
          '$who keeps their own copy of the trip, as it is then. It just stops syncing.',
    );
    return '$_temp0';
  }

  @override
  String tripMembersKeepCopyNow(int count, String who) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other:
          '$who keep their own copy of the trip, as it is now. It just stops syncing.',
      one:
          '$who keeps their own copy of the trip, as it is now. It just stops syncing.',
    );
    return '$_temp0';
  }

  @override
  String get tripMembersRoleOwner => 'Owner';

  @override
  String get tripMembersRoleEditor => 'Can edit';

  @override
  String get tripMembersRoleViewer => 'Can view';

  @override
  String get tripMembersYou => 'You';

  @override
  String tripMembersChangeRole(String name) {
    return 'Change what $name can do';
  }

  @override
  String get tripMembersMakeViewOnly => 'Make view only';

  @override
  String get tripMembersAllowEditing => 'Allow editing';

  @override
  String get tripMembersMakeOwner => 'Make owner';

  @override
  String get tripMembersRemoveFromTrip => 'Remove from trip';

  @override
  String tripMembersFailChangeRole(String name) {
    return 'Couldn\'t change what $name can do';
  }

  @override
  String tripMembersMakeOwnerTitle(String name) {
    return 'Make $name the owner?';
  }

  @override
  String tripMembersMakeOwnerBody(String name) {
    return '$name can then invite people, change what the others can do, and stop sharing. You stay in the trip and can still edit it.';
  }

  @override
  String tripMembersFailMakeOwner(String name) {
    return 'Couldn\'t make $name the owner';
  }

  @override
  String tripMembersRemoveTitle(String name) {
    return 'Remove $name from the trip?';
  }

  @override
  String tripMembersRemoveBody(String name) {
    return '$name keeps a copy of the trip as it is now, but it stops syncing.';
  }

  @override
  String tripMembersFailRemove(String name) {
    return 'Couldn\'t remove $name';
  }

  @override
  String get tripMembersInvitesLoadFailed => 'Couldn\'t load your invites.';

  @override
  String get tripMembersInvites => 'Invites';

  @override
  String tripMembersInviteUntil(String role, String date) {
    return '$role · until $date';
  }

  @override
  String get tripMembersFailStopInvite => 'Couldn\'t stop the invite';

  @override
  String get tripMembersStopInvite => 'Stop';

  @override
  String tripMembersErrorOffline(String failed) {
    return '$failed. You seem to be offline, and it needs a connection.';
  }

  @override
  String tripMembersErrorTimeout(String failed) {
    return '$failed. The server didn\'t answer, so check your connection and try again.';
  }

  @override
  String tripMembersErrorDenied(String failed) {
    return '$failed. Your account isn\'t allowed to do that in this trip.';
  }

  @override
  String tripMembersErrorOther(String failed, String error) {
    return '$failed: $error';
  }

  @override
  String plannerStopCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count stops',
      one: '1 stop',
    );
    return '$_temp0';
  }

  @override
  String get plannerBackupDay => 'Backup day';

  @override
  String plannerBackupTitled(String title) {
    return 'Backup · $title';
  }

  @override
  String get plannerBackup => 'Backup';

  @override
  String plannerFreeDaysBefore(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'After $count free days',
      one: 'After 1 free day',
    );
    return '$_temp0';
  }

  @override
  String get plannerNothingPlannedYet => 'Nothing planned yet';

  @override
  String get plannerAddFromBacklog => 'Add from backlog';

  @override
  String get plannerRemoveDay => 'Remove this day';

  @override
  String get plannerAddStopsToDay => 'Add stops to this day';

  @override
  String get plannerAddStopsHint =>
      'Add places now — dates and times are optional.';

  @override
  String get plannerNothingPlannedForDay => 'Nothing planned for this day yet.';

  @override
  String get plannerPinnedDate => 'Pinned date';

  @override
  String get plannerPinDay => 'Pin this day to a date';

  @override
  String get plannerDayOptions => 'Day options';

  @override
  String get plannerNameDay => 'Name this day';

  @override
  String get plannerRenameDay => 'Rename this day';

  @override
  String get plannerMoveToBackup => 'Move to backup days';

  @override
  String get plannerAddToTripAsLast => 'Add to the trip as its last day';

  @override
  String get plannerRemoveDayMoveFirst =>
      'Remove this day (move its stops first)';

  @override
  String get plannerMarkNotVisited => 'Mark as not visited';

  @override
  String get plannerMarkVisited => 'Mark as visited';

  @override
  String plannerGroupSummary(int count, int visited) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count stops',
      one: '1 stop',
    );
    return '$_temp0 · $visited visited';
  }

  @override
  String get plannerHideGroupStops => 'Hide its stops';

  @override
  String get plannerShowGroupStops => 'Show its stops';

  @override
  String plannerMinutes(int minutes) {
    return '$minutes min';
  }

  @override
  String get plannerMovedStopToBacklogUnnamed =>
      'Moved the stop to the backlog.';

  @override
  String plannerMovedToBacklog(String name) {
    return 'Moved $name to the backlog.';
  }

  @override
  String plannerMovedGroupToBacklog(int count, String group) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Moved $group ($count stops) to the backlog.',
      one: 'Moved $group (1 stop) to the backlog.',
    );
    return '$_temp0';
  }

  @override
  String get plannerRemoveDayNotEmpty =>
      'Move this day\'s stops first, or put them back in the backlog.';

  @override
  String plannerRemovedDay(String day) {
    return 'Removed $day.';
  }

  @override
  String plannerLoadFailed(String error) {
    return 'Couldn\'t load the plan: $error';
  }

  @override
  String get plannerTripDeleted => 'This trip was deleted.';

  @override
  String plannerSwappedDays(String first, String second) {
    return 'Swapped $first and $second.';
  }

  @override
  String get plannerBackupDayAdded => 'Added the backup day to the trip.';

  @override
  String plannerMovedDayToBackup(String day) {
    return 'Moved $day to the backup days.';
  }

  @override
  String plannerNameDayTitle(String day) {
    return 'Name $day';
  }

  @override
  String plannerRenameDayTitle(String day) {
    return 'Rename $day';
  }

  @override
  String get plannerDayNameHint =>
      'For example \"Uji\" or \"Rainy day\". Leave it empty to take the name off.';

  @override
  String get plannerAddDayShort => '+ Day';

  @override
  String get plannerBacklog => 'Backlog';

  @override
  String get plannerPreviousDay => 'Previous day';

  @override
  String get plannerNextDay => 'Next day';

  @override
  String get plannerDropToBacklog => 'Drop here to move it to the backlog';

  @override
  String plannerAddDayN(int n) {
    return 'Add Day $n';
  }

  @override
  String get plannerNewDayNoDate =>
      'It gets a date once the trip has a start date.';

  @override
  String plannerNewDayDate(String date) {
    return 'It would be $date.';
  }

  @override
  String get plannerAddBackupDay => 'Add a backup day';

  @override
  String get plannerDropForNewDay =>
      'Or drop a stop here to start a new day with it.';

  @override
  String get plannerAllPlanned => 'All planned';

  @override
  String plannerNotPlannedCount(int count) {
    return '$count not planned';
  }

  @override
  String get plannerBacklogEditHint => 'Hold a stop and drag it onto a day.';

  @override
  String get plannerBacklogHint =>
      'Stops in this trip that are not on a day yet.';

  @override
  String get plannerGridEditHint =>
      'Hold a day and drop it on another to swap them. The dates stay with their places. Pinned days stay where they are.';

  @override
  String get plannerDropToAddToTrip => 'Drop to add it to the trip';

  @override
  String get plannerBackupDays => 'Backup days';

  @override
  String get plannerNoBackupDays => 'No backup days.';

  @override
  String get plannerDropToMakeBackup => 'Drop to make it a backup day';

  @override
  String get plannerPinnedDayStays =>
      'Pinned days stay in place. Unpin it in the day view to move it.';

  @override
  String get plannerNothingPlanned => 'Nothing planned';

  @override
  String plannerMoreLines(int count) {
    return '+$count more';
  }

  @override
  String get plannerNotOnDay => 'Not on a day yet';

  @override
  String plannerStopNumber(int n) {
    return 'Stop #$n';
  }

  @override
  String plannerTimeRangeFixed(String range) {
    return '$range (fixed time)';
  }

  @override
  String get plannerOwnSpot => 'Your own spot';

  @override
  String plannerSpotFrom(String source) {
    return 'From $source';
  }

  @override
  String get plannerFactWhen => 'When';

  @override
  String get plannerFactGroup => 'Group';

  @override
  String plannerTookOutOfGroup(String name, String group) {
    return 'Took $name out of $group.';
  }

  @override
  String get plannerTakeOutOfGroup => 'Take out of the group';

  @override
  String get plannerFactTime => 'Time';

  @override
  String get plannerAddTime => 'Add time (optional)';

  @override
  String get plannerFactStarts => 'Starts';

  @override
  String get plannerStartFixed => 'fixed';

  @override
  String get plannerStartOfDay => 'start of the day';

  @override
  String get plannerStartAfterPrevious => 'after the stop before';

  @override
  String get plannerChangeTime => 'Change';

  @override
  String get plannerSetTime => 'Set a time';

  @override
  String get plannerClearFixedTime => 'Clear the fixed time';

  @override
  String plannerStartsTooEarly(String time) {
    return 'Starts before the stop before it is done ($time).';
  }

  @override
  String get plannerFactStay => 'Stay';

  @override
  String get plannerStayShorter => '5 minutes shorter';

  @override
  String get plannerStayLonger => '5 minutes longer';

  @override
  String get plannerFactTravel => 'Travel on';

  @override
  String get plannerTravelLess => '5 minutes less travel';

  @override
  String get plannerTravelMore => '5 minutes more travel';

  @override
  String plannerTravelToNext(int minutes) {
    return '$minutes min to the next stop';
  }

  @override
  String get plannerFactTripNote => 'Trip note';

  @override
  String get plannerFactAddress => 'Address';

  @override
  String get plannerFactAbout => 'About';

  @override
  String get plannerFactGettingThere => 'Getting there';

  @override
  String get plannerFactHours => 'Hours';

  @override
  String get plannerOpenStopPage => 'Open stop page';

  @override
  String get plannerMoveToBacklog => 'Move to backlog';

  @override
  String get plannerRemoveFromTrip => 'Remove from the trip';

  @override
  String get plannerMovesWithGroup =>
      'It moves with its group. Take it out of the group to move it on its own.';

  @override
  String get plannerAddToDay => 'Add to a day';

  @override
  String get plannerMoveToAnotherDay => 'Move to another day';

  @override
  String plannerMovedToDay(String name, String day) {
    return 'Moved $name to $day.';
  }

  @override
  String plannerRemoveStopTitle(String name) {
    return 'Remove “$name”?';
  }

  @override
  String get plannerRemoveStopBody =>
      'It goes for everyone in the trip. Your library is not changed.';

  @override
  String plannerRemoveStopBodyOnDay(String day) {
    return 'It goes for everyone in the trip, and comes off $day. Your library is not changed.';
  }

  @override
  String plannerRemovedStop(String name) {
    return 'Removed $name.';
  }

  @override
  String get plannerStartTime => 'Start time';

  @override
  String plannerPinPickBetween(String from, String to) {
    return 'Pick a date between $from and $to.';
  }

  @override
  String plannerPinPickFrom(String date) {
    return 'Pick a date on $date or later.';
  }

  @override
  String plannerPinPickUntil(String date) {
    return 'Pick a date on $date or earlier.';
  }

  @override
  String get plannerPinPickAny => 'Pick a date on any date.';

  @override
  String plannerPinNextPinned(String day, String date) {
    return '$day is pinned to $date, and the days in between need dates of their own.';
  }

  @override
  String plannerPinPickerHelp(String day) {
    return 'Pin $day to';
  }

  @override
  String plannerDayPinned(String day, String date) {
    return '$day is pinned to $date.';
  }

  @override
  String plannerChangePinTitle(String day) {
    return 'Change the date of $day';
  }

  @override
  String plannerPinTitle(String day) {
    return 'Pin $day to a date';
  }

  @override
  String get plannerPinExplain =>
      'A pinned day keeps its date and stays in place, for events and reservations. The days after it continue from that date.';

  @override
  String get plannerPinRangeEmpty => 'This day can\'t be pinned right now.';

  @override
  String plannerDayUnpinned(String day) {
    return '$day is no longer pinned.';
  }

  @override
  String get plannerUnpin => 'Unpin';

  @override
  String get plannerPickDate => 'Pick a date';

  @override
  String plannerAddToDayTitle(String day) {
    return 'Add to $day';
  }

  @override
  String get plannerBacklogEmpty =>
      'Every stop in this trip is on a day. Add places from your library or pick a new spot on the map.';

  @override
  String get plannerErrorNegativeStay => 'A stay can\'t be negative.';

  @override
  String get plannerErrorNegativeTime => 'A time can\'t be negative.';

  @override
  String get plannerErrorNegativeTravel => 'Travel time can\'t be negative.';

  @override
  String get plannerErrorPinnedDay =>
      'Pinned days stay in place. Unpin the day first.';

  @override
  String get homeFloatFrameTooltip => 'Float a frame over any app';

  @override
  String homeLoadTripsFailed(String error) {
    return 'Couldn\'t load your trips: $error';
  }

  @override
  String homeLoadTripFailed(String error) {
    return 'Couldn\'t load the trip: $error';
  }

  @override
  String homeTodayHeader(String date) {
    return 'TODAY · $date';
  }

  @override
  String homeDayOfTotal(int day, int total) {
    return 'Day $day of $total';
  }

  @override
  String homeVisitedCount(int done, int total) {
    return '$done of $total visited';
  }

  @override
  String get homeNoDayToday => 'No day of this trip falls on today.';

  @override
  String homeNothingPlannedDay(int day) {
    return 'Nothing planned for Day $day.';
  }

  @override
  String get homeShootWithoutPlan => 'Shoot works without a plan too.';

  @override
  String get homeOpenPlan => 'Open the plan';

  @override
  String get homePlanThisDay => 'Plan this day';

  @override
  String get homeOpenMap => 'Open map';

  @override
  String get homeEveryStopDone => 'Every stop for today is done.';

  @override
  String homeStopDoneSnack(String name) {
    return '$name done';
  }

  @override
  String homeNextStopTag(int number) {
    return '$number · NEXT';
  }

  @override
  String get homeTakePhoto => 'Take photo';

  @override
  String get homeMarkDone => 'Mark done';

  @override
  String get homeNextTripNoDates => 'NEXT TRIP · NO DATES YET';

  @override
  String get homeRecentTripYesterday => 'RECENT TRIP · YESTERDAY';

  @override
  String homeRecentTripDaysAgo(int days) {
    return 'RECENT TRIP · $days DAYS AGO';
  }

  @override
  String get homeNextTripTomorrow => 'NEXT TRIP · TOMORROW';

  @override
  String homeNextTripInDays(int days) {
    return 'NEXT TRIP · IN $days DAYS';
  }

  @override
  String homeTripDayStopSummary(int days, int stops) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: '$days days',
      one: '1 day',
    );
    String _temp1 = intl.Intl.pluralLogic(
      stops,
      locale: localeName,
      other: '$stops stops',
      one: '1 stop',
    );
    return '$_temp0 · $_temp1';
  }

  @override
  String homeSingleDay(int day) {
    return 'Day $day';
  }

  @override
  String homeDayRange(int start, int end) {
    return 'Days $start–$end';
  }

  @override
  String homeDaysNotPlanned(String days) {
    return '$days not planned';
  }

  @override
  String get homeViewTrip => 'View trip';

  @override
  String get homeContinuePlanning => 'Continue planning';

  @override
  String get homePlanPilgrimageTitle => 'Plan a pilgrimage';

  @override
  String get homePlanPilgrimageBody =>
      'Save the places from an anime to your library, then lay them out day by day.';

  @override
  String get homePlanTripButton => 'Plan a trip';

  @override
  String get homeImportAnitabi => 'Import from Anitabi';

  @override
  String homePhotosToEditCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count photos to edit',
      one: '1 photo to edit',
    );
    return '$_temp0';
  }

  @override
  String get homePhotosToEditSubtitle => 'Kept as shot on the spot';

  @override
  String get homeNearYouTitle => 'Near you';

  @override
  String get homeNearShowPlaces => 'Show library places near me';

  @override
  String get homeNearNoLocation => 'Couldn\'t find where you are.';

  @override
  String get homeNearTryAgain => 'Try again';

  @override
  String get homeNearEmpty => 'Nothing from your library within 3 km.';

  @override
  String get homeNearTakePhotoTooltip => 'Take photo here';

  @override
  String get photosDayToday => 'Today';

  @override
  String get photosDayYesterday => 'Yesterday';

  @override
  String get photosSemanticFallback => 'A photo';

  @override
  String get photosSemanticEdited => 'edited';

  @override
  String get photosSemanticToEdit => 'to edit';

  @override
  String get photoTitleFallback => 'Photo';

  @override
  String photoLoadFailed(String error) {
    return 'Couldn\'t load the photo: $error';
  }

  @override
  String get photoDeleted => 'This photo was deleted.';

  @override
  String get photoPanelEdited => 'Edited';

  @override
  String get photoPanelYourShot => 'Your shot';

  @override
  String get photoPanelFrame => 'The frame';

  @override
  String get photoDetailKeptAsIs => 'kept as it is';

  @override
  String get photoOpenPlace => 'Open the place';

  @override
  String get photoEdit => 'Edit';

  @override
  String get authTagline =>
      'Explore the world. Start your perfect journey here.';

  @override
  String get authSignInWithGoogle => 'Sign in with Google';

  @override
  String get authWaitingBrowserSignIn => 'Waiting for sign-in in browser...';

  @override
  String get authSigningInDots => 'Signing in...';

  @override
  String get authCancelling => 'Cancelling...';

  @override
  String get authCancelSignIn => 'Cancel sign-in';

  @override
  String get authDesktopPreviewNotice =>
      'Desktop cloud sync is in preview. You can use all planning and mapping features offline without signing in.';

  @override
  String get authSignInTimedOut => 'Sign-in timed out. Please try again.';

  @override
  String authSignInFailed(String error) {
    return 'Sign-in failed: $error';
  }

  @override
  String get sharingRoleOwner => 'Owner';

  @override
  String get sharingRoleCanEdit => 'Can edit';

  @override
  String get sharingRoleCanView => 'Can view';

  @override
  String get sharingActionCreateInvite => 'create the invite';

  @override
  String get sharingActionStopInvite => 'stop the invite';

  @override
  String sharingErrorOffline(String doing) {
    return 'Couldn\'t $doing. You seem to be offline, and it needs a connection.';
  }

  @override
  String sharingErrorTimeout(String doing) {
    return 'Couldn\'t $doing. The server didn\'t answer, so check your connection and try again.';
  }

  @override
  String sharingErrorPermissionDenied(String doing) {
    return 'Couldn\'t $doing. Your account isn\'t allowed to do that in this trip.';
  }

  @override
  String sharingErrorGeneric(String doing, String error) {
    return 'Couldn\'t $doing: $error';
  }

  @override
  String sharingInviteShareMessage(
    String tripTitle,
    String link,
    String code,
    String expires,
  ) {
    return 'Join “$tripTitle” in Trip Planner: $link\nOr enter the code $code in the app. It works until $expires.';
  }

  @override
  String get sharingSignedOutNotice =>
      'You\'re signed out. Sign in to sync this trip, see who\'s in it, or leave it.';

  @override
  String get sharingTryAgain => 'Try again';

  @override
  String get sharingNoDatesYet => 'No dates yet';

  @override
  String sharingFromDate(String date) {
    return 'From $date';
  }

  @override
  String sharingStopCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count stops',
      one: '1 stop',
      zero: 'no stops yet',
    );
    return '$_temp0';
  }

  @override
  String get webJoinInAppTitle => 'Open this in Chrome or Safari';

  @override
  String get webJoinInAppBody =>
      'Google doesn\'t allow signing in inside an app\'s own browser, like LINE\'s or Instagram\'s. Copy the link and open it in your browser.';

  @override
  String get webJoinCopyLink => 'Copy link';

  @override
  String get webJoinAndroidTitle => 'Have the Android app?';

  @override
  String get webJoinAndroidBody =>
      'Join in the app instead. If it isn\'t installed, this opens its download page.';

  @override
  String get webJoinOpenInApp => 'Open in the app';

  @override
  String get webJoinGetApk => 'Get the APK';

  @override
  String get webJoinLinkCopied => 'Link copied. Paste it in Chrome or Safari.';

  @override
  String inviteSheetTitle(String tripTitle) {
    return 'Invite to $tripTitle';
  }

  @override
  String get inviteSheetRolePrompt => 'What can they do?';

  @override
  String get inviteSheetRoleEdit => 'Edit';

  @override
  String get inviteSheetRoleEditSubtitle =>
      'Add, move and remove stops, and change times and trip notes.';

  @override
  String get inviteSheetRoleViewOnly => 'View only';

  @override
  String get inviteSheetRoleViewOnlySubtitle =>
      'See the plan as it changes, without editing it.';

  @override
  String get inviteSheetFirstInviteNote =>
      'This is the trip\'s first invite, so its days, stops and trip notes go to the cloud now. Your library, notes, photos and gallery frames stay on this phone (use Share local frames in the Members tab to send custom frames).';

  @override
  String get inviteSheetCreateButton => 'Create invite';

  @override
  String get inviteSheetExpiryHint =>
      'An invite works for 7 days, for anyone who has its link or code. You can stop it any time.';

  @override
  String inviteSheetWorksUntil(String date) {
    return 'Works until $date';
  }

  @override
  String get inviteSheetCodeLabel => 'Code';

  @override
  String get inviteSheetCopyCodeTooltip => 'Copy the code';

  @override
  String get inviteSheetQrSemantics => 'QR code of the invite link';

  @override
  String get inviteSheetQrHint =>
      'Scanning it with a phone camera opens the invite.';

  @override
  String get inviteSheetCopyLinkTooltip => 'Copy the link';

  @override
  String get inviteSheetShareButton => 'Share invite';

  @override
  String get inviteSheetStopButton => 'Stop this invite';

  @override
  String get inviteSheetSignInTitle => 'Sign in to invite people';

  @override
  String get inviteSheetSignInBody =>
      'A shared trip belongs to your Google account, so the others can see who invited them. Then you come back to this trip.';

  @override
  String inviteSheetShareSubject(String tripTitle) {
    return 'Join $tripTitle';
  }

  @override
  String get joinTripTitle => 'Join a trip';

  @override
  String get joinTripInviteTitle => 'Invite';

  @override
  String get joinTripFallbackTrip => 'the trip';

  @override
  String get joinTripFallbackInviter => 'the person who invited you';

  @override
  String get joinTripEnterAnotherCode => 'Enter another code';

  @override
  String joinTripJoiningTitle(String tripTitle) {
    return 'Joining $tripTitle';
  }

  @override
  String get joinTripJoiningSubtitle => 'Getting its days and stops…';

  @override
  String joinTripJoinedTitle(String tripTitle) {
    return 'You\'re in $tripTitle';
  }

  @override
  String get joinTripJoinedSlowSubtitle =>
      'Its days and stops show up in My Trips once they have downloaded.';

  @override
  String get joinTripGoToMyTrips => 'Go to My Trips';

  @override
  String get joinTripFinding => 'Finding the trip…';

  @override
  String get joinTripCheckingMembership => 'Checking membership…';

  @override
  String get joinTripOfflineTitle => 'You\'re offline';

  @override
  String get joinTripOfflineBody =>
      'Finding and joining a trip needs a connection. Once you’ve joined, it works offline too.';

  @override
  String get joinTripAlreadyInTitle => 'You\'re already in this trip';

  @override
  String joinTripAlreadyInBody(String tripTitle) {
    return '$tripTitle is in your trips.';
  }

  @override
  String get joinTripOpenTrip => 'Open trip';

  @override
  String get joinTripExpiredTitle => 'This invite has expired';

  @override
  String joinTripExpiredBody(String inviter) {
    return 'Invites work for 7 days. Ask $inviter for a new one.';
  }

  @override
  String get joinTripStoppedTitle => 'This invite was stopped';

  @override
  String joinTripStoppedBody(String inviter) {
    return 'Someone in the trip stopped it. Ask $inviter for a new one if you still want to join.';
  }

  @override
  String get joinTripNotFoundTitle => 'Couldn\'t find this invite';

  @override
  String get joinTripNotFoundBody =>
      'The link may be cut short. Ask for a new one, or enter its code.';

  @override
  String get joinTripEnterCode => 'Enter a code';

  @override
  String get joinTripLoadFailedTitle => 'Couldn\'t load this invite';

  @override
  String get joinTripJoinFailedTitle => 'Couldn\'t join the trip';

  @override
  String get joinTripLoadErrorBody =>
      'Something went wrong on the way. Try again in a moment.';

  @override
  String joinTripSignInTitle(String tripTitle) {
    return 'Sign in to join $tripTitle';
  }

  @override
  String get joinTripSignInBody =>
      'A shared trip belongs to your Google account, so the others can see who joined. Then you come back to this invite.';

  @override
  String get joinTripSigningIn => 'Signing in…';

  @override
  String get joinTripCodeNotFoundError =>
      'No invite matches this code or link. Check it and try again.';

  @override
  String get joinTripLookupFailedError =>
      'Couldn\'t look it up. Try again in a moment.';

  @override
  String get joinTripEnterCodePrompt => 'Enter the code from your invite.';

  @override
  String get joinTripCodeLabel => 'Invite code';

  @override
  String get joinTripCodeHelper =>
      '6 letters and numbers. Codes leave out 0, O, 1 and I, so they can\'t be mixed up.';

  @override
  String get joinTripFindButton => 'Find the trip';

  @override
  String get joinTripOrDivider => 'or';

  @override
  String get joinTripPasteLink => 'Paste an invite link';

  @override
  String get joinTripQrHint =>
      'Got a QR code? Scan it with your phone\'s camera, and the invite opens here.';

  @override
  String joinTripInvitedToEdit(String inviter) {
    return '$inviter invited you to edit';
  }

  @override
  String joinTripInvitedToView(String inviter) {
    return '$inviter invited you to view';
  }

  @override
  String joinTripWorksUntil(String date) {
    return 'The invite works until $date';
  }

  @override
  String get joinTripPermEdit =>
      'You can add, move and remove stops, and change times and trip notes.';

  @override
  String get joinTripPermView =>
      'You can see the plan as it changes, but not edit it.';

  @override
  String get joinTripPermSync =>
      'Changes reach everyone in the trip as they happen.';

  @override
  String get joinTripPermPrivate =>
      'Your library, notes and photos stay private.';

  @override
  String get joinTripJoinButton => 'Join trip';

  @override
  String get joinTripNotNow => 'Not now';

  @override
  String get joinTripClipboardEmpty =>
      'There\'s no invite link or code on the clipboard.';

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

  @override
  String get cutoutTitle => 'Cut out character';

  @override
  String get cutoutWebUnavailable =>
      'On-device AI character cutout is available in the Android, iOS, and desktop apps.';

  @override
  String get cutoutUseAction => 'Use cutout';

  @override
  String get cutoutReadyHint => 'Optionally box the object, then \"Cut out\".';

  @override
  String get cutoutModelReadyHint =>
      'Model ready. Optionally box the object, then \"Cut out\".';

  @override
  String cutoutDownloadFailed(String error) {
    return 'Download failed: $error\nCheck your connection, or switch to the ML Kit engine (no download needed).';
  }

  @override
  String get cutoutRunningIsnet => 'Running isnet-anime…';

  @override
  String get cutoutDoneHint => 'Done — refine, or Add/Erase to fix parts.';

  @override
  String cutoutFailed(String error) {
    return 'Failed: $error';
  }

  @override
  String get cutoutDownloadingModel => 'Downloading AI model…';

  @override
  String cutoutDownloadingModelProgress(int percent) {
    return 'Downloading AI model… $percent%';
  }

  @override
  String get cutoutDownloadModelButton => 'Download AI model (~176 MB)';

  @override
  String get cutoutDownloadModelNote =>
      'One-time download for the isnet engine. Or use the ML Kit engine — no download needed.';

  @override
  String get cutoutAction => 'Cut out';

  @override
  String get cutoutToolBox => 'Box';

  @override
  String get cutoutToolAdd => 'Add';

  @override
  String get cutoutToolErase => 'Erase';

  @override
  String get cutoutClearBox => 'Clear box';

  @override
  String get cutoutClearBrush => 'Clear brush';

  @override
  String get cutoutEdgeRefine => 'Edge refine';

  @override
  String get cutoutGuidedFilter => 'Guided filter (edge-snap)';

  @override
  String get cutoutKeepMore => 'Keep more';

  @override
  String get cutoutFillHoles => 'Fill holes';

  @override
  String get cutoutFeather => 'Feather';

  @override
  String get cutoutMlkitSegmentingSelection => 'Segmenting selection…';

  @override
  String get cutoutMlkitSegmentingWhole => 'Segmenting whole…';

  @override
  String get cutoutMlkitNoSubjects => 'No subjects detected — tighten the box.';

  @override
  String cutoutMlkitSubjectsFound(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count subjects — tap one below.',
      one: '1 subject — tap one below.',
    );
    return '$_temp0';
  }

  @override
  String get cutoutMlkitModelDownloading =>
      'Google ML Kit is downloading the segmentation model in the background — please retry in a few seconds.';

  @override
  String cutoutMlkitFailed(String error) {
    return 'Cutout failed: $error';
  }

  @override
  String get cutoutErode => 'Erode';

  @override
  String get driveQualityIntro =>
      'For frames you share with a trip through your Google Drive. Trip members see the frames at this quality.';

  @override
  String get driveQualityOriginalLabel => 'Original';

  @override
  String get driveQualityOriginalDetail =>
      'Best quality. Frames up to 1920 px go up as they are; larger ones are scaled to 1920 px.';

  @override
  String get driveQualitySmallerLabel => 'Smaller';

  @override
  String get driveQualitySmallerDetail =>
      '1280 px at high JPEG quality. About 30% less data for a full HD frame.';

  @override
  String get driveQualitySmallestLabel => 'Smallest';

  @override
  String get driveQualitySmallestDetail =>
      '1280 px JPEG. About half the data for a full HD frame; flat colours can pick up some JPEG noise.';

  @override
  String get driveRemoveTripTitle => 'Remove my frames from Google Drive?';

  @override
  String driveRemoveTripBody(String tripTitle) {
    return 'The frames you shared for \"$tripTitle\" are deleted from your Google Drive for good, and their links stop working.\n\nOther members lose those frames unless they downloaded them for offline. Your own copies stay on this phone, and you can share them again with Sync via my Google Drive.';
  }

  @override
  String get driveRemoveButton => 'Remove';

  @override
  String get driveRemoveAllTitle => 'Remove all my shared frames?';

  @override
  String get driveRemoveAllBody =>
      'Everything Trip Planner put on your Google Drive is deleted for good: the frames you shared for every trip and their folders. Their links stop working.\n\nMembers of your shared trips lose those frames unless they downloaded them for offline. Your own copies stay on this phone, and you can share them again with Sync via my Google Drive.';

  @override
  String get driveRemoveAllButton => 'Remove all';

  @override
  String get driveRemovingProgress => 'Removing frames from your Google Drive…';

  @override
  String get driveRemoveSignInCancelled =>
      'Google sign-in was cancelled, so nothing was removed.';

  @override
  String driveRemoveFailed(String error) {
    return 'Couldn\'t finish removing the frames now ($error). It finishes by itself the next time Google Drive can be reached.';
  }

  @override
  String get driveCleanupNothingLeft =>
      'Nothing was left to remove from your Google Drive.';

  @override
  String driveCleanupRemovedItems(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Removed $count items from your Google Drive.',
      one: 'Removed 1 item from your Google Drive.',
    );
    return '$_temp0';
  }

  @override
  String driveCleanupFramesReset(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count frames are now only on this phone.',
      one: '1 frame is now only on this phone.',
    );
    return '$_temp0';
  }

  @override
  String driveCleanupKeptInUse(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count images were kept because another shared trip uses them.',
      one: '1 image was kept because another shared trip uses it.',
    );
    return '$_temp0';
  }

  @override
  String get transferUploadingToDrive => 'Uploading frames to Google Drive';

  @override
  String get transferDownloadingFrames => 'Downloading frames';

  @override
  String get transferImportingFrames => 'Importing frames';

  @override
  String transferJobWaiting(String headline) {
    return '$headline · waiting';
  }

  @override
  String get transferCancelling => 'Cancelling…';

  @override
  String get transferGettingReady => 'Getting ready…';

  @override
  String transferCountOf(int done, int total) {
    return '$done of $total';
  }

  @override
  String transferMoreQueued(int count) {
    return '+$count more';
  }

  @override
  String get transferResume => 'Resume';

  @override
  String get transferOpen => 'Open';

  @override
  String get transferDismiss => 'Dismiss';

  @override
  String get photoEditSavingBackground => 'Saving in the background…';

  @override
  String get photoEditCompose => 'Compose';

  @override
  String get photoEditUndo => 'Undo';

  @override
  String get photoEditRedo => 'Redo';

  @override
  String get photoEditSave => 'Save';

  @override
  String get collageCutoutWebUnsupported =>
      'AI character cutout is not supported on Web; try Direct overlay.';

  @override
  String get collageBackToAdjust => 'Back to Adjust';

  @override
  String get collageDeleteLayer => 'Delete layer';

  @override
  String get collageCompareLayout => 'Compare layout';

  @override
  String get collageSideBySide => 'Side by side';

  @override
  String get collageStacked => 'Stacked';

  @override
  String get collageCompare => 'Compare';

  @override
  String get collageCutout => 'Cutout';

  @override
  String get collageOverlay => 'Overlay';

  @override
  String photoEditMatchFailed(String error) {
    return 'Match failed: $error';
  }

  @override
  String get photoEditMatchColorTitle => 'Match Color';

  @override
  String get photoEditMatchColorButton => 'Match\nColor';

  @override
  String get photoEditBrightness => 'Brightness';

  @override
  String get photoEditSharpness => 'Sharpness';

  @override
  String get photoEditNoChanges => 'No changes to save.';

  @override
  String get photoEditThisPlaceFrames => 'This place\'s anime frames';

  @override
  String get photoEditAPlaceFrames => 'A place\'s anime frames';

  @override
  String get photoEditPlaceFramesSubtitle =>
      'The photo is also saved to that place.';

  @override
  String get photoEditPickGalleryRef => 'Pick a reference from the gallery';

  @override
  String photoEditPickImageFailed(String error) {
    return 'Could not pick image: $error';
  }

  @override
  String get photoEditFrameUnavailable => 'Frame not available.';

  @override
  String get photoEditReference => 'Reference';

  @override
  String get photoEditNoReferenceHint => 'No reference image';

  @override
  String get photoEditRotate => 'Rotate';

  @override
  String get photoEditCrop => 'Crop';

  @override
  String get photoEditStraighten => 'Straighten';

  @override
  String get photoEditRotateLeft => '90° left';

  @override
  String get photoEditRotateRight => '90° right';

  @override
  String get photoEditFlipHorizontal => 'Flip ↔';

  @override
  String get photoEditFlipVertical => 'Flip ↕';

  @override
  String get photoEditStrength => 'Strength';

  @override
  String get photoEditBack => 'Back';

  @override
  String get photoEditNoPlace => 'No place';

  @override
  String get photoEditPlaceFallback => 'Place';

  @override
  String get photoEditCancelRotate => 'Cancel rotate';

  @override
  String get photoEditReset => 'Reset';

  @override
  String get photoEditCancelEdit => 'Cancel edit';

  @override
  String get photoEditConfirm => 'Confirm';

  @override
  String get photoEditCancelCrop => 'Cancel crop';

  @override
  String get photoEditCropFree => 'Free';

  @override
  String get photoEditCropMatchRef => 'Match ref';

  @override
  String get photoEditCropOriginal => 'Original';

  @override
  String get photoEditRotateRefTooltip => 'Rotate reference 90°';

  @override
  String get photoEditResetOverlayTooltip => 'Reset overlay';

  @override
  String get photoEditHideOverlayTooltip => 'Hide reference overlay';

  @override
  String get photoEditShowOverlayTooltip => 'Show reference overlay';

  @override
  String get routesTabOfficial => 'Official';

  @override
  String get routesTabCommunity => 'Community';

  @override
  String get templatePublishMenu => 'Publish as template';

  @override
  String get templatePublishTitle => 'Publish as route template';

  @override
  String get templateRepublishTitle => 'Manage published template';

  @override
  String get templateSignInRequired =>
      'Sign in with Google to publish, update, or remove your route templates.';

  @override
  String get templateSignInButton => 'Sign in with Google';

  @override
  String get templateTitleLabel => 'Route title';

  @override
  String get templateAreaLabel => 'Area (optional)';

  @override
  String get templateAreaHint => 'e.g. Uji, Kyoto';

  @override
  String get templateDescriptionLabel => 'Description (optional)';

  @override
  String get templateDescriptionHint =>
      'Tips on order, transit, or best time to visit';

  @override
  String get templateTitleRequired => 'Please enter a route title.';

  @override
  String templateAuthorBy(String author) {
    return 'By $author';
  }

  @override
  String get templateAnonymousAuthor => 'Pilgrim';

  @override
  String get templatePrivacyNote =>
      'Only places, Anitabi frames, and shot spots are published. Dates, members, personal photos, and your email are never included.';

  @override
  String get templateCreditNote =>
      'Includes Anitabi (CC BY-NC-SA 4.0) attribution automatically.';

  @override
  String templateSkippedSummary(int unpictured, int skipped) {
    return '$unpictured spot-only · $skipped left out';
  }

  @override
  String get templatePublishButton => 'Publish template';

  @override
  String get templatePublishing => 'Publishing…';

  @override
  String get templateRepublishButton => 'Publish update';

  @override
  String get templateUpdating => 'Updating…';

  @override
  String get templatePublishedHeading => 'Template published';

  @override
  String get templatePublishedMessage =>
      'Anyone with this code or link can view and copy your route into their own trip.';

  @override
  String get templateUpdatedSnackbar => 'Template updated.';

  @override
  String get templateShareCodeLabel => 'Share code';

  @override
  String get templateCopyCode => 'Copy code';

  @override
  String get templateCodeCopied => 'Code copied.';

  @override
  String get templateOpenPage => 'Open template';

  @override
  String get templateUnpublish => 'Unpublish';

  @override
  String get templateUnpublishConfirmTitle => 'Unpublish this template?';

  @override
  String get templateUnpublishConfirmBody =>
      'The share code and link will stop working. Trips people have already copied won\'t be affected.';

  @override
  String get templateUnpublishedSnackbar => 'Template unpublished.';

  @override
  String get templateEmptyTrip =>
      'Add at least one place to this trip before publishing.';

  @override
  String templatePublishFailed(String error) {
    return 'Couldn\'t publish template: $error';
  }

  @override
  String templateUnpublishFailed(String error) {
    return 'Couldn\'t unpublish template: $error';
  }

  @override
  String get templateSearchHint => 'Search anime, area, title, or code';

  @override
  String get templateSortNewest => 'Newest';

  @override
  String get templateSortMostCopied => 'Most copied';

  @override
  String get templateFilterMine => 'Mine';

  @override
  String get templateOpenByCode => 'Open by code';

  @override
  String get templateOpenByCodeTitle => 'Open template by code';

  @override
  String get templateOpenByCodeHint => '6-letter code or /t/ link';

  @override
  String get templateInvalidCode => 'Enter a valid 6-character template code.';

  @override
  String get templateCommunityEmpty =>
      'No community templates yet. Publish one from a trip\'s menu!';

  @override
  String get templateNoMatches => 'No templates match your search.';

  @override
  String get templateLoadFailed =>
      'Couldn\'t load community templates. Check the connection and try again.';

  @override
  String templateCopyCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count copies',
      one: '1 copy',
    );
    return '$_temp0';
  }

  @override
  String get templateHiddenBadge => 'Hidden';

  @override
  String get templateHiddenNotice =>
      'This template is hidden from public browsing by a moderator. You can still view, update, or unpublish it.';

  @override
  String get templateReport => 'Report template';

  @override
  String get templateReportTitle => 'Report template';

  @override
  String get templateReportReasonSpam => 'Spam or duplicate';

  @override
  String get templateReportReasonInaccurate => 'Inaccurate spots or info';

  @override
  String get templateReportReasonCopyright => 'Copyright or attribution issue';

  @override
  String get templateReportReasonInappropriate => 'Inappropriate content';

  @override
  String get templateReportReasonOther => 'Other';

  @override
  String get templateReportNoteLabel => 'Details (optional)';

  @override
  String get templateReportSubmit => 'Send report';

  @override
  String get templateReportSent =>
      'Report sent. Thanks for helping keep routes reliable.';

  @override
  String templateReportFailed(String error) {
    return 'Couldn\'t send report: $error';
  }

  @override
  String get templateReportSignIn =>
      'Sign in with Google to report a template.';

  @override
  String get templateCoverLabel => 'Cover frame';

  @override
  String get templatePreviewHeading => 'Route preview';

  @override
  String templatePreviewMore(int count) {
    return '+$count more places';
  }

  @override
  String get routeWebBannerTitle => 'Plan it in the Trip Planner app';

  @override
  String get routeWebBannerBody =>
      'Copy this route offline, line up anime frames with the camera, and share trips with friends.';

  @override
  String get routeWebOpenInApp => 'Open in app';

  @override
  String get routeWebGetApp => 'Get the app';
}
