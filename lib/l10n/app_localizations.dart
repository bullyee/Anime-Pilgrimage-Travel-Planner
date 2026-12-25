import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/intl.dart' as intl;

import 'app_localizations_en.dart';
import 'app_localizations_ja.dart';
import 'app_localizations_zh.dart';

// ignore_for_file: type=lint

/// Callers can lookup localized strings with an instance of AppLocalizations
/// returned by `AppLocalizations.of(context)`.
///
/// Applications need to include `AppLocalizations.delegate()` in their app's
/// `localizationDelegates` list, and the locales they support in the app's
/// `supportedLocales` list. For example:
///
/// ```dart
/// import 'l10n/app_localizations.dart';
///
/// return MaterialApp(
///   localizationsDelegates: AppLocalizations.localizationsDelegates,
///   supportedLocales: AppLocalizations.supportedLocales,
///   home: MyApplicationHome(),
/// );
/// ```
///
/// ## Update pubspec.yaml
///
/// Please make sure to update your pubspec.yaml to include the following
/// packages:
///
/// ```yaml
/// dependencies:
///   # Internationalization support.
///   flutter_localizations:
///     sdk: flutter
///   intl: any # Use the pinned version from flutter_localizations
///
///   # Rest of dependencies
/// ```
///
/// ## iOS Applications
///
/// iOS applications define key application metadata, including supported
/// locales, in an Info.plist file that is built into the application bundle.
/// To configure the locales supported by your app, you’ll need to edit this
/// file.
///
/// First, open your project’s ios/Runner.xcworkspace Xcode workspace file.
/// Then, in the Project Navigator, open the Info.plist file under the Runner
/// project’s Runner folder.
///
/// Next, select the Information Property List item, select Add Item from the
/// Editor menu, then select Localizations from the pop-up menu.
///
/// Select and expand the newly-created Localizations item then, for each
/// locale your application supports, add a new item and select the locale
/// you wish to add from the pop-up menu in the Value field. This list should
/// be consistent with the languages listed in the AppLocalizations.supportedLocales
/// property.
abstract class AppLocalizations {
  AppLocalizations(String locale)
    : localeName = intl.Intl.canonicalizedLocale(locale.toString());

  final String localeName;

  static AppLocalizations? of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations);
  }

  static const LocalizationsDelegate<AppLocalizations> delegate =
      _AppLocalizationsDelegate();

  /// A list of this localizations delegate along with the default localizations
  /// delegates.
  ///
  /// Returns a list of localizations delegates containing this delegate along with
  /// GlobalMaterialLocalizations.delegate, GlobalCupertinoLocalizations.delegate,
  /// and GlobalWidgetsLocalizations.delegate.
  ///
  /// Additional delegates can be added by appending to this list in
  /// MaterialApp. This list does not have to be used at all if a custom list
  /// of delegates is preferred or required.
  static const List<LocalizationsDelegate<dynamic>> localizationsDelegates =
      <LocalizationsDelegate<dynamic>>[
        delegate,
        GlobalMaterialLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
      ];

  /// A list of this localizations delegate's supported locales.
  static const List<Locale> supportedLocales = <Locale>[
    Locale('en'),
    Locale('ja'),
    Locale('zh'),
    Locale.fromSubtags(languageCode: 'zh', scriptCode: 'Hant'),
  ];

  /// Application name shown in app switcher and About section.
  ///
  /// In en, this message translates to:
  /// **'Trip Planner'**
  String get appTitle;

  /// No description provided for @navHome.
  ///
  /// In en, this message translates to:
  /// **'Home'**
  String get navHome;

  /// No description provided for @navTrips.
  ///
  /// In en, this message translates to:
  /// **'Trips'**
  String get navTrips;

  /// No description provided for @navLibrary.
  ///
  /// In en, this message translates to:
  /// **'Library'**
  String get navLibrary;

  /// No description provided for @navPhotos.
  ///
  /// In en, this message translates to:
  /// **'Photos'**
  String get navPhotos;

  /// No description provided for @navShoot.
  ///
  /// In en, this message translates to:
  /// **'Shoot'**
  String get navShoot;

  /// No description provided for @commonCancel.
  ///
  /// In en, this message translates to:
  /// **'Cancel'**
  String get commonCancel;

  /// No description provided for @commonDone.
  ///
  /// In en, this message translates to:
  /// **'Done'**
  String get commonDone;

  /// No description provided for @commonClear.
  ///
  /// In en, this message translates to:
  /// **'Clear'**
  String get commonClear;

  /// No description provided for @commonDelete.
  ///
  /// In en, this message translates to:
  /// **'Delete'**
  String get commonDelete;

  /// No description provided for @settingsTitle.
  ///
  /// In en, this message translates to:
  /// **'Settings'**
  String get settingsTitle;

  /// No description provided for @settingsSectionApp.
  ///
  /// In en, this message translates to:
  /// **'App'**
  String get settingsSectionApp;

  /// No description provided for @settingsSectionAccount.
  ///
  /// In en, this message translates to:
  /// **'Account'**
  String get settingsSectionAccount;

  /// No description provided for @settingsSectionData.
  ///
  /// In en, this message translates to:
  /// **'Your data'**
  String get settingsSectionData;

  /// No description provided for @settingsSectionAbout.
  ///
  /// In en, this message translates to:
  /// **'About'**
  String get settingsSectionAbout;

  /// No description provided for @settingsLanguage.
  ///
  /// In en, this message translates to:
  /// **'Language'**
  String get settingsLanguage;

  /// No description provided for @settingsLanguageSystem.
  ///
  /// In en, this message translates to:
  /// **'System default'**
  String get settingsLanguageSystem;

  /// No description provided for @settingsLanguageSystemSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Follows your device language; defaults to English for unsupported languages.'**
  String get settingsLanguageSystemSubtitle;

  /// No description provided for @settingsLanguageDialogTitle.
  ///
  /// In en, this message translates to:
  /// **'Language'**
  String get settingsLanguageDialogTitle;

  /// No description provided for @settingsSignInFailed.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t sign in: {error}'**
  String settingsSignInFailed(String error);

  /// No description provided for @settingsSignedOut.
  ///
  /// In en, this message translates to:
  /// **'Signed out.'**
  String get settingsSignedOut;

  /// No description provided for @settingsSignOutFailed.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t sign out: {error}'**
  String settingsSignOutFailed(String error);

  /// No description provided for @settingsNotSignedInTitle.
  ///
  /// In en, this message translates to:
  /// **'Not signed in'**
  String get settingsNotSignedInTitle;

  /// No description provided for @settingsNotSignedInSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Signing in is only for sharing trips. Everything else works without an account.'**
  String get settingsNotSignedInSubtitle;

  /// No description provided for @settingsSignInButton.
  ///
  /// In en, this message translates to:
  /// **'Sign in'**
  String get settingsSignInButton;

  /// No description provided for @settingsSignedInFallbackTitle.
  ///
  /// In en, this message translates to:
  /// **'Signed in'**
  String get settingsSignedInFallbackTitle;

  /// No description provided for @settingsGoogleAccountSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Google account, for shared trips'**
  String get settingsGoogleAccountSubtitle;

  /// No description provided for @settingsSignOutTitle.
  ///
  /// In en, this message translates to:
  /// **'Sign out'**
  String get settingsSignOutTitle;

  /// No description provided for @settingsSignOutSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Shared trips sync only while you\'re signed in. Your library and private trips don\'t need it.'**
  String get settingsSignOutSubtitle;

  /// No description provided for @settingsFrameUploadQualityTitle.
  ///
  /// In en, this message translates to:
  /// **'Frame upload quality'**
  String get settingsFrameUploadQualityTitle;

  /// No description provided for @settingsDriveRemoveTitle.
  ///
  /// In en, this message translates to:
  /// **'Remove shared frames from my Google Drive'**
  String get settingsDriveRemoveTitle;

  /// No description provided for @settingsDriveRemoveSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Deletes every frame Trip Planner put in your Drive; anyone with a link loses it. People in your trips lose the frames they haven\'t downloaded.'**
  String get settingsDriveRemoveSubtitle;

  /// No description provided for @settingsDriveRemovalsWaiting.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{One removal is waiting, and will finish the next time Google Drive can be reached.} other{{count} removals are waiting, and will finish the next time Google Drive can be reached.}}'**
  String settingsDriveRemovalsWaiting(int count);

  /// No description provided for @settingsBackupTitle.
  ///
  /// In en, this message translates to:
  /// **'Back up to a file'**
  String get settingsBackupTitle;

  /// No description provided for @settingsBackupSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Your library with its photos and frames, and your private trips, in one file to keep or send to a new phone.'**
  String get settingsBackupSubtitle;

  /// No description provided for @settingsRestoreTitle.
  ///
  /// In en, this message translates to:
  /// **'Restore from a file'**
  String get settingsRestoreTitle;

  /// No description provided for @settingsRestoreSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Adds what\'s in a backup and isn\'t on this phone yet. Nothing here is changed.'**
  String get settingsRestoreSubtitle;

  /// No description provided for @settingsYourDataTitle.
  ///
  /// In en, this message translates to:
  /// **'Your places, trips, photos and frames'**
  String get settingsYourDataTitle;

  /// No description provided for @settingsMapTilesTitle.
  ///
  /// In en, this message translates to:
  /// **'Map tiles'**
  String get settingsMapTilesTitle;

  /// No description provided for @settingsMapTilesSubtitle.
  ///
  /// In en, this message translates to:
  /// **'The maps you looked at in the last 14 days, kept for using offline.\n{size}'**
  String settingsMapTilesSubtitle(String size);

  /// No description provided for @settingsCutoutModelTitle.
  ///
  /// In en, this message translates to:
  /// **'Cutout model'**
  String get settingsCutoutModelTitle;

  /// No description provided for @settingsCutoutModelSubtitle.
  ///
  /// In en, this message translates to:
  /// **'For Cut out character, downloaded the first time.\n{size}'**
  String settingsCutoutModelSubtitle(String size);

  /// No description provided for @settingsStorageError.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t measure'**
  String get settingsStorageError;

  /// No description provided for @settingsStorageMeasuring.
  ///
  /// In en, this message translates to:
  /// **'Measuring…'**
  String get settingsStorageMeasuring;

  /// No description provided for @settingsSizeUnder1Mb.
  ///
  /// In en, this message translates to:
  /// **'Under 1 MB'**
  String get settingsSizeUnder1Mb;

  /// No description provided for @settingsSizeLessThan1Mb.
  ///
  /// In en, this message translates to:
  /// **'less than 1 MB'**
  String get settingsSizeLessThan1Mb;

  /// No description provided for @settingsClearMapTilesDialogTitle.
  ///
  /// In en, this message translates to:
  /// **'Clear map tiles?'**
  String get settingsClearMapTilesDialogTitle;

  /// No description provided for @settingsClearMapTilesDialogBody.
  ///
  /// In en, this message translates to:
  /// **'Frees {size}. Maps load their tiles again the next time you look at them, so they need a connection until then.'**
  String settingsClearMapTilesDialogBody(String size);

  /// No description provided for @settingsDeleteModelDialogTitle.
  ///
  /// In en, this message translates to:
  /// **'Delete the cutout model?'**
  String get settingsDeleteModelDialogTitle;

  /// No description provided for @settingsDeleteModelDialogBody.
  ///
  /// In en, this message translates to:
  /// **'Frees {size}. Cut out character downloads it again (about 176 MB) the next time you use it.'**
  String settingsDeleteModelDialogBody(String size);

  /// No description provided for @settingsVersion.
  ///
  /// In en, this message translates to:
  /// **'Version {version}'**
  String settingsVersion(String version);

  /// No description provided for @settingsAboutAnitabiTitle.
  ///
  /// In en, this message translates to:
  /// **'Spots and frames from Anitabi'**
  String get settingsAboutAnitabiTitle;

  /// No description provided for @settingsAboutAnitabiSubtitle.
  ///
  /// In en, this message translates to:
  /// **'anitabi.cn, shared under CC BY-NC-SA 4.0: free to use, never sold.'**
  String get settingsAboutAnitabiSubtitle;

  /// No description provided for @settingsAboutOsmTitle.
  ///
  /// In en, this message translates to:
  /// **'Maps from OpenStreetMap'**
  String get settingsAboutOsmTitle;

  /// No description provided for @settingsAboutOsmSubtitle.
  ///
  /// In en, this message translates to:
  /// **'© OpenStreetMap contributors'**
  String get settingsAboutOsmSubtitle;

  /// No description provided for @settingsAboutBangumiTitle.
  ///
  /// In en, this message translates to:
  /// **'Anime search from Bangumi'**
  String get settingsAboutBangumiTitle;

  /// No description provided for @settingsAboutBangumiSubtitle.
  ///
  /// In en, this message translates to:
  /// **'bgm.tv'**
  String get settingsAboutBangumiSubtitle;

  /// No description provided for @settingsPrivacyPolicy.
  ///
  /// In en, this message translates to:
  /// **'Privacy policy'**
  String get settingsPrivacyPolicy;

  /// No description provided for @settingsSourceCode.
  ///
  /// In en, this message translates to:
  /// **'Source code and releases'**
  String get settingsSourceCode;

  /// No description provided for @settingsOpenSourceLicences.
  ///
  /// In en, this message translates to:
  /// **'Open-source licences'**
  String get settingsOpenSourceLicences;

  /// Title of a trip's place page while its name is unknown.
  ///
  /// In en, this message translates to:
  /// **'Place'**
  String get placeTitleFallback;

  /// No description provided for @placeGone.
  ///
  /// In en, this message translates to:
  /// **'This place is no longer in the trip.'**
  String get placeGone;

  /// No description provided for @libraryPlaceGone.
  ///
  /// In en, this message translates to:
  /// **'This place is no longer in your library.'**
  String get libraryPlaceGone;

  /// How many spots (shot positions) a place has.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 spot} other{{count} spots}}'**
  String placeSpotCount(int count);

  /// How many of a place's frames are shot, after the counts.
  ///
  /// In en, this message translates to:
  /// **'{count} shot'**
  String placeShotCount(int count);

  /// No description provided for @placeFilterAll.
  ///
  /// In en, this message translates to:
  /// **'All {count}'**
  String placeFilterAll(int count);

  /// No description provided for @placeFilterNotShot.
  ///
  /// In en, this message translates to:
  /// **'Not shot {count}'**
  String placeFilterNotShot(int count);

  /// No description provided for @placeNearestFirst.
  ///
  /// In en, this message translates to:
  /// **'Nearest first'**
  String get placeNearestFirst;

  /// No description provided for @placeAllShot.
  ///
  /// In en, this message translates to:
  /// **'Everything here is shot.'**
  String get placeAllShot;

  /// No description provided for @placeNoSpots.
  ///
  /// In en, this message translates to:
  /// **'No spots.'**
  String get placeNoSpots;

  /// No description provided for @placeSpotShot.
  ///
  /// In en, this message translates to:
  /// **'Shot'**
  String get placeSpotShot;

  /// No description provided for @placeSpotNotShot.
  ///
  /// In en, this message translates to:
  /// **'Not shot'**
  String get placeSpotNotShot;

  /// No description provided for @placeFrameCount.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 frame} other{{count} frames}}'**
  String placeFrameCount(int count);

  /// No description provided for @placeFrameNotShotLabel.
  ///
  /// In en, this message translates to:
  /// **'Frame, not shot'**
  String get placeFrameNotShotLabel;

  /// No description provided for @placeFrameShotLabel.
  ///
  /// In en, this message translates to:
  /// **'Your photo of this frame'**
  String get placeFrameShotLabel;

  /// No description provided for @placeDetails.
  ///
  /// In en, this message translates to:
  /// **'Stop details'**
  String get placeDetails;

  /// No description provided for @placeFoldBannerText.
  ///
  /// In en, this message translates to:
  /// **'A group of stops is one place now, its stops the spots inside it.'**
  String get placeFoldBannerText;

  /// No description provided for @placeFoldBannerAction.
  ///
  /// In en, this message translates to:
  /// **'Turn into places'**
  String get placeFoldBannerAction;

  /// No description provided for @placeFoldConfirmTitle.
  ///
  /// In en, this message translates to:
  /// **'Turn groups into places?'**
  String get placeFoldConfirmTitle;

  /// No description provided for @placeFoldConfirmBody.
  ///
  /// In en, this message translates to:
  /// **'Each group becomes one stop with the group\'s name. Its stops\' frames, days and labels move onto it, and each frame keeps where it was shot from. Everyone in the trip sees the change.'**
  String get placeFoldConfirmBody;

  /// No description provided for @placeFoldDone.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{Made 1 place.} other{Made {count} places.}}'**
  String placeFoldDone(int count);

  /// No description provided for @placeFoldNeedsSignIn.
  ///
  /// In en, this message translates to:
  /// **'Sign in to change a shared trip.'**
  String get placeFoldNeedsSignIn;

  /// No description provided for @placeFoldNeedsSync.
  ///
  /// In en, this message translates to:
  /// **'Some changes haven\'t synced yet. Try again once they have.'**
  String get placeFoldNeedsSync;

  /// No description provided for @placeFoldFailed.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t turn the groups into places: {error}'**
  String placeFoldFailed(String error);

  /// No description provided for @placeFilterNearby.
  ///
  /// In en, this message translates to:
  /// **'Nearby {count}'**
  String placeFilterNearby(int count);

  /// No description provided for @placeNoneNearby.
  ///
  /// In en, this message translates to:
  /// **'No spots within 60 m.'**
  String get placeNoneNearby;

  /// No description provided for @placeEstimated.
  ///
  /// In en, this message translates to:
  /// **'Position estimated'**
  String get placeEstimated;

  /// No description provided for @placeSpotsHeading.
  ///
  /// In en, this message translates to:
  /// **'Spots'**
  String get placeSpotsHeading;

  /// No description provided for @placeSpotsHint.
  ///
  /// In en, this message translates to:
  /// **'Each spot is a place to shoot from, with the frames shot there.'**
  String get placeSpotsHint;

  /// No description provided for @placeNotesHeading.
  ///
  /// In en, this message translates to:
  /// **'Notes'**
  String get placeNotesHeading;

  /// No description provided for @placeNotesHint.
  ///
  /// In en, this message translates to:
  /// **'Getting there, opening hours, when to shoot…'**
  String get placeNotesHint;

  /// No description provided for @placeOpenInMaps.
  ///
  /// In en, this message translates to:
  /// **'Open in Google Maps'**
  String get placeOpenInMaps;

  /// No description provided for @placeDistanceAway.
  ///
  /// In en, this message translates to:
  /// **'{distance} away'**
  String placeDistanceAway(String distance);

  /// A compass point: n, ne, e, se, s, sw, w or nw.
  ///
  /// In en, this message translates to:
  /// **'{dir, select, n{N} ne{NE} e{E} se{SE} s{S} sw{SW} w{W} nw{NW} other{}}'**
  String placeCompass(String dir);

  /// Which way a spot is and how far, e.g. "NE 40 m".
  ///
  /// In en, this message translates to:
  /// **'{direction} {distance}'**
  String placeSpotWay(String direction, String distance);

  /// No description provided for @placeStartShooting.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{Start shooting · 1 not shot} other{Start shooting · {count} not shot}}'**
  String placeStartShooting(int count);

  /// No description provided for @placeSeePhotos.
  ///
  /// In en, this message translates to:
  /// **'Everything here is shot · See photos'**
  String get placeSeePhotos;

  /// No description provided for @placeNext.
  ///
  /// In en, this message translates to:
  /// **'Next: {spot} · {distance}'**
  String placeNext(String spot, String distance);

  /// No description provided for @placeNextHere.
  ///
  /// In en, this message translates to:
  /// **'Next: {spot}'**
  String placeNextHere(String spot);

  /// No description provided for @placeShoot.
  ///
  /// In en, this message translates to:
  /// **'Shoot'**
  String get placeShoot;

  /// No description provided for @placeSpotNoteLabel.
  ///
  /// In en, this message translates to:
  /// **'Note (a spot has no name; its note tells it apart)'**
  String get placeSpotNoteLabel;

  /// No description provided for @placeSpotNoteHint.
  ///
  /// In en, this message translates to:
  /// **'e.g. north side of the 3rd pillar'**
  String get placeSpotNoteHint;

  /// No description provided for @placeSaveNote.
  ///
  /// In en, this message translates to:
  /// **'Save note'**
  String get placeSaveNote;

  /// No description provided for @placeSetPosition.
  ///
  /// In en, this message translates to:
  /// **'Set its position on the map'**
  String get placeSetPosition;

  /// No description provided for @placeSetPositionEstimated.
  ///
  /// In en, this message translates to:
  /// **'The position now is estimated'**
  String get placeSetPositionEstimated;

  /// No description provided for @placeShootSpot.
  ///
  /// In en, this message translates to:
  /// **'Shoot this spot'**
  String get placeShootSpot;

  /// No description provided for @placePlacing.
  ///
  /// In en, this message translates to:
  /// **'Drag the map to put the cross on where “{spot}” is shot from'**
  String placePlacing(String spot);

  /// No description provided for @placeSetHere.
  ///
  /// In en, this message translates to:
  /// **'Set here'**
  String get placeSetHere;

  /// No description provided for @placePositionSaved.
  ///
  /// In en, this message translates to:
  /// **'Position saved.'**
  String get placePositionSaved;

  /// No description provided for @placeSpotOptions.
  ///
  /// In en, this message translates to:
  /// **'Options for “{spot}”'**
  String placeSpotOptions(String spot);

  /// No description provided for @placeMenu.
  ///
  /// In en, this message translates to:
  /// **'Place options'**
  String get placeMenu;

  /// No description provided for @placeDayUnsorted.
  ///
  /// In en, this message translates to:
  /// **'Unsorted'**
  String get placeDayUnsorted;

  /// No description provided for @placeDayN.
  ///
  /// In en, this message translates to:
  /// **'Day {n}'**
  String placeDayN(int n);

  /// No description provided for @placeNoDate.
  ///
  /// In en, this message translates to:
  /// **'No date'**
  String get placeNoDate;

  /// No description provided for @placeDayChip.
  ///
  /// In en, this message translates to:
  /// **'Day: {day}. Tap to move the place'**
  String placeDayChip(String day);

  /// No description provided for @placeMoveTitle.
  ///
  /// In en, this message translates to:
  /// **'Where “{place}” goes'**
  String placeMoveTitle(String place);

  /// No description provided for @placeMovedTo.
  ///
  /// In en, this message translates to:
  /// **'Moved to {day}.'**
  String placeMovedTo(String day);

  /// No description provided for @placeCountInDay.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 place} other{{count} places}}'**
  String placeCountInDay(int count);

  /// No description provided for @placeMerge.
  ///
  /// In en, this message translates to:
  /// **'Merge another place into this one'**
  String get placeMerge;

  /// No description provided for @placeMergePick.
  ///
  /// In en, this message translates to:
  /// **'Merge into “{place}”'**
  String placeMergePick(String place);

  /// No description provided for @placeMergeConfirm.
  ///
  /// In en, this message translates to:
  /// **'Merge “{other}” into “{place}”?'**
  String placeMergeConfirm(String other, String place);

  /// No description provided for @placeMergeBody.
  ///
  /// In en, this message translates to:
  /// **'Its frames, labels and days come here, each frame keeping where it was shot from, and “{other}” leaves the trip, for everyone in it.'**
  String placeMergeBody(String other);

  /// No description provided for @placeMergeAction.
  ///
  /// In en, this message translates to:
  /// **'Merge'**
  String get placeMergeAction;

  /// No description provided for @placeMerged.
  ///
  /// In en, this message translates to:
  /// **'Merged “{other}” into this place.'**
  String placeMerged(String other);

  /// No description provided for @placeTakePhoto.
  ///
  /// In en, this message translates to:
  /// **'Take photo'**
  String get placeTakePhoto;

  /// No description provided for @placeCompare.
  ///
  /// In en, this message translates to:
  /// **'See your photo'**
  String get placeCompare;

  /// No description provided for @placeFrameTitle.
  ///
  /// In en, this message translates to:
  /// **'Anime frame'**
  String get placeFrameTitle;

  /// No description provided for @placeNoFrames.
  ///
  /// In en, this message translates to:
  /// **'No frames yet'**
  String get placeNoFrames;

  /// No description provided for @placeSpotNoFrames.
  ///
  /// In en, this message translates to:
  /// **'No frames at this spot yet.'**
  String get placeSpotNoFrames;

  /// No description provided for @placeCancel.
  ///
  /// In en, this message translates to:
  /// **'Cancel'**
  String get placeCancel;

  /// No description provided for @tripTabPlaces.
  ///
  /// In en, this message translates to:
  /// **'Places'**
  String get tripTabPlaces;

  /// No description provided for @tripTabMembers.
  ///
  /// In en, this message translates to:
  /// **'Members'**
  String get tripTabMembers;

  /// No description provided for @tripSchedule.
  ///
  /// In en, this message translates to:
  /// **'Schedule'**
  String get tripSchedule;

  /// No description provided for @scheduleShowOneDay.
  ///
  /// In en, this message translates to:
  /// **'Show one day at a time'**
  String get scheduleShowOneDay;

  /// No description provided for @scheduleShowAllDays.
  ///
  /// In en, this message translates to:
  /// **'Show all days'**
  String get scheduleShowAllDays;

  /// No description provided for @scheduleEditPlan.
  ///
  /// In en, this message translates to:
  /// **'Edit the plan'**
  String get scheduleEditPlan;

  /// No description provided for @scheduleEditingBanner.
  ///
  /// In en, this message translates to:
  /// **'Editing the plan. Hold a stop to move it. Changes are saved as you go.'**
  String get scheduleEditingBanner;

  /// No description provided for @placesSearchHint.
  ///
  /// In en, this message translates to:
  /// **'Find places, spot notes, frames or tags'**
  String get placesSearchHint;

  /// No description provided for @placesClearSearch.
  ///
  /// In en, this message translates to:
  /// **'Clear search'**
  String get placesClearSearch;

  /// No description provided for @placesSortNearest.
  ///
  /// In en, this message translates to:
  /// **'Nearest'**
  String get placesSortNearest;

  /// No description provided for @placesSortByDay.
  ///
  /// In en, this message translates to:
  /// **'By day'**
  String get placesSortByDay;

  /// No description provided for @placesNearestHeading.
  ///
  /// In en, this message translates to:
  /// **'Nearest to you'**
  String get placesNearestHeading;

  /// No description provided for @placesToday.
  ///
  /// In en, this message translates to:
  /// **'Today'**
  String get placesToday;

  /// No description provided for @placesTodayTitle.
  ///
  /// In en, this message translates to:
  /// **'Today {date} · {day}'**
  String placesTodayTitle(String date, String day);

  /// No description provided for @placesTodayNearest.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 place, nearest is “{place}” {distance}} other{{count} places, nearest is “{place}” {distance}}}'**
  String placesTodayNearest(int count, String place, String distance);

  /// No description provided for @placesTodayStart.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 place, start with “{place}”} other{{count} places, start with “{place}”}}'**
  String placesTodayStart(int count, String place);

  /// No description provided for @placesNoMatch.
  ///
  /// In en, this message translates to:
  /// **'Nothing matches “{query}”.'**
  String placesNoMatch(String query);

  /// No description provided for @placesEmptyDay.
  ///
  /// In en, this message translates to:
  /// **'No places yet. Open a place and tap its day to move it here.'**
  String get placesEmptyDay;

  /// No description provided for @placesEmpty.
  ///
  /// In en, this message translates to:
  /// **'No places in this trip yet.'**
  String get placesEmpty;

  /// No description provided for @placesNewDay.
  ///
  /// In en, this message translates to:
  /// **'+ New day / category'**
  String get placesNewDay;

  /// No description provided for @placesAddPlaces.
  ///
  /// In en, this message translates to:
  /// **'Add places'**
  String get placesAddPlaces;

  /// No description provided for @placesDayOptions.
  ///
  /// In en, this message translates to:
  /// **'Options for “{day}”'**
  String placesDayOptions(String day);

  /// No description provided for @placesRename.
  ///
  /// In en, this message translates to:
  /// **'Rename'**
  String get placesRename;

  /// No description provided for @placesSetDate.
  ///
  /// In en, this message translates to:
  /// **'Add a date'**
  String get placesSetDate;

  /// No description provided for @placesChangeDate.
  ///
  /// In en, this message translates to:
  /// **'Change the date ({date})'**
  String placesChangeDate(String date);

  /// No description provided for @placesClearDate.
  ///
  /// In en, this message translates to:
  /// **'Remove the date'**
  String get placesClearDate;

  /// No description provided for @placesClearDateHint.
  ///
  /// In en, this message translates to:
  /// **'Keeps just the name'**
  String get placesClearDateHint;

  /// No description provided for @placesReorder.
  ///
  /// In en, this message translates to:
  /// **'Reorder'**
  String get placesReorder;

  /// No description provided for @placesDeleteDay.
  ///
  /// In en, this message translates to:
  /// **'Delete'**
  String get placesDeleteDay;

  /// No description provided for @placesDeleteDayHint.
  ///
  /// In en, this message translates to:
  /// **'Its places move to Unsorted'**
  String get placesDeleteDayHint;

  /// No description provided for @placesDeleteDayTitle.
  ///
  /// In en, this message translates to:
  /// **'Delete “{day}”?'**
  String placesDeleteDayTitle(String day);

  /// No description provided for @placesDeleteDayBody.
  ///
  /// In en, this message translates to:
  /// **'Its places aren\'t deleted; they move to Unsorted.'**
  String get placesDeleteDayBody;

  /// No description provided for @placesDayName.
  ///
  /// In en, this message translates to:
  /// **'Name'**
  String get placesDayName;

  /// No description provided for @placesDayNameHint.
  ///
  /// In en, this message translates to:
  /// **'e.g. Nishinomiya, Next time'**
  String get placesDayNameHint;

  /// No description provided for @placesNewDayTitle.
  ///
  /// In en, this message translates to:
  /// **'New day / category'**
  String get placesNewDayTitle;

  /// No description provided for @placesRenameTitle.
  ///
  /// In en, this message translates to:
  /// **'Rename the day'**
  String get placesRenameTitle;

  /// No description provided for @placesWithDate.
  ///
  /// In en, this message translates to:
  /// **'Add a date (optional)'**
  String get placesWithDate;

  /// No description provided for @placesCreate.
  ///
  /// In en, this message translates to:
  /// **'Create'**
  String get placesCreate;

  /// No description provided for @placesSave.
  ///
  /// In en, this message translates to:
  /// **'Save'**
  String get placesSave;

  /// No description provided for @placesMoveUp.
  ///
  /// In en, this message translates to:
  /// **'Move up'**
  String get placesMoveUp;

  /// No description provided for @placesMoveDown.
  ///
  /// In en, this message translates to:
  /// **'Move down'**
  String get placesMoveDown;

  /// No description provided for @placesMatchName.
  ///
  /// In en, this message translates to:
  /// **'Place name'**
  String get placesMatchName;

  /// No description provided for @placesMatchSpots.
  ///
  /// In en, this message translates to:
  /// **'Spots: {notes}'**
  String placesMatchSpots(String notes);

  /// No description provided for @placesMatchFrames.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 frame: {names}} other{{count} frames: {names}}}'**
  String placesMatchFrames(int count, String names);

  /// No description provided for @placesDone.
  ///
  /// In en, this message translates to:
  /// **'Done'**
  String get placesDone;

  /// No description provided for @placesAddFromLibrary.
  ///
  /// In en, this message translates to:
  /// **'From my library'**
  String get placesAddFromLibrary;

  /// No description provided for @placesAddFromLibraryHint.
  ///
  /// In en, this message translates to:
  /// **'Places you have saved'**
  String get placesAddFromLibraryHint;

  /// No description provided for @placesAddNewSpot.
  ///
  /// In en, this message translates to:
  /// **'New spot'**
  String get placesAddNewSpot;

  /// No description provided for @placesAddNewSpotHint.
  ///
  /// In en, this message translates to:
  /// **'Pick it on the map'**
  String get placesAddNewSpotHint;

  /// No description provided for @placesShowAs.
  ///
  /// In en, this message translates to:
  /// **'Show as'**
  String get placesShowAs;

  /// No description provided for @placesViewList.
  ///
  /// In en, this message translates to:
  /// **'List'**
  String get placesViewList;

  /// No description provided for @placesViewMap.
  ///
  /// In en, this message translates to:
  /// **'Map'**
  String get placesViewMap;

  /// No description provided for @placesSectionCount.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 place} other{{count} places}}'**
  String placesSectionCount(int count);

  /// No description provided for @placesMatchLabels.
  ///
  /// In en, this message translates to:
  /// **'Tags: {names}'**
  String placesMatchLabels(String names);

  /// No description provided for @placesNoTagMatch.
  ///
  /// In en, this message translates to:
  /// **'No places with these tags.'**
  String get placesNoTagMatch;

  /// No description provided for @placesClearTags.
  ///
  /// In en, this message translates to:
  /// **'Clear'**
  String get placesClearTags;

  /// No description provided for @placesFilterByTag.
  ///
  /// In en, this message translates to:
  /// **'Filter by tag'**
  String get placesFilterByTag;

  /// No description provided for @mapAllDays.
  ///
  /// In en, this message translates to:
  /// **'All'**
  String get mapAllDays;

  /// No description provided for @mapDays.
  ///
  /// In en, this message translates to:
  /// **'Days'**
  String get mapDays;

  /// No description provided for @mapYourLocation.
  ///
  /// In en, this message translates to:
  /// **'Your location'**
  String get mapYourLocation;

  /// No description provided for @mapOpenPlace.
  ///
  /// In en, this message translates to:
  /// **'Open place'**
  String get mapOpenPlace;

  /// No description provided for @mapShootHere.
  ///
  /// In en, this message translates to:
  /// **'Shoot here'**
  String get mapShootHere;

  /// No description provided for @mapClose.
  ///
  /// In en, this message translates to:
  /// **'Close'**
  String get mapClose;

  /// No description provided for @mapPlaceCount.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 place} other{{count} places}}'**
  String mapPlaceCount(int count);

  /// No description provided for @mapCrowded.
  ///
  /// In en, this message translates to:
  /// **'Too crowded here; pick one'**
  String get mapCrowded;

  /// No description provided for @mapNoPlaces.
  ///
  /// In en, this message translates to:
  /// **'No places here yet'**
  String get mapNoPlaces;

  /// No description provided for @placePickFromGallery.
  ///
  /// In en, this message translates to:
  /// **'Pick from gallery'**
  String get placePickFromGallery;

  /// No description provided for @placePickEmpty.
  ///
  /// In en, this message translates to:
  /// **'That photo can\'t be opened, so it can\'t be used'**
  String get placePickEmpty;

  /// No description provided for @placePickedSaved.
  ///
  /// In en, this message translates to:
  /// **'Saved as your photo of this frame'**
  String get placePickedSaved;

  /// No description provided for @placePickFailed.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t add the photo: {error}'**
  String placePickFailed(String error);

  /// No description provided for @photosFilterAll.
  ///
  /// In en, this message translates to:
  /// **'All'**
  String get photosFilterAll;

  /// No description provided for @photosFilterToEdit.
  ///
  /// In en, this message translates to:
  /// **'To edit'**
  String get photosFilterToEdit;

  /// No description provided for @photosFilterToEditCount.
  ///
  /// In en, this message translates to:
  /// **'To edit · {count}'**
  String photosFilterToEditCount(int count);

  /// No description provided for @photosFilterPairs.
  ///
  /// In en, this message translates to:
  /// **'Pairs'**
  String get photosFilterPairs;

  /// No description provided for @photosEditFromGallery.
  ///
  /// In en, this message translates to:
  /// **'Edit a photo from the gallery'**
  String get photosEditFromGallery;

  /// No description provided for @photosGroupBy.
  ///
  /// In en, this message translates to:
  /// **'Group by'**
  String get photosGroupBy;

  /// No description provided for @photosByDay.
  ///
  /// In en, this message translates to:
  /// **'By day'**
  String get photosByDay;

  /// No description provided for @photosByPlace.
  ///
  /// In en, this message translates to:
  /// **'By place'**
  String get photosByPlace;

  /// No description provided for @photosLoadFailed.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t load the photos: {error}'**
  String photosLoadFailed(String error);

  /// No description provided for @photosEmptyTitle.
  ///
  /// In en, this message translates to:
  /// **'No photos yet'**
  String get photosEmptyTitle;

  /// No description provided for @photosEmptyBody.
  ///
  /// In en, this message translates to:
  /// **'The photos you take with Shoot, or from a place or a stop, show up here.'**
  String get photosEmptyBody;

  /// No description provided for @photosPairsEmpty.
  ///
  /// In en, this message translates to:
  /// **'Photos you shoot against a frame show here under it. Open a place and start shooting, or pick one from the gallery on a frame.'**
  String get photosPairsEmpty;

  /// No description provided for @photosPlaceGone.
  ///
  /// In en, this message translates to:
  /// **'A place no longer in your library'**
  String get photosPlaceGone;

  /// No description provided for @photosShareImage.
  ///
  /// In en, this message translates to:
  /// **'Share image'**
  String get photosShareImage;

  /// No description provided for @photosShareMax.
  ///
  /// In en, this message translates to:
  /// **'Up to {max} pairs'**
  String photosShareMax(int max);

  /// No description provided for @photosShareMake.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =0{Pick a few pairs} =1{Make an image with 1 pair} other{Make an image with {count} pairs}}'**
  String photosShareMake(int count);

  /// No description provided for @shareImageTitle.
  ///
  /// In en, this message translates to:
  /// **'Share image'**
  String get shareImageTitle;

  /// No description provided for @shareImagePairs.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 pair} other{{count} pairs}}'**
  String shareImagePairs(int count);

  /// No description provided for @shareImageSubtitle.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 pair} other{{count} pairs}} · frame / my photo'**
  String shareImageSubtitle(int count);

  /// No description provided for @shareImageTitleField.
  ///
  /// In en, this message translates to:
  /// **'Title'**
  String get shareImageTitleField;

  /// No description provided for @shareImageGrid.
  ///
  /// In en, this message translates to:
  /// **'Grid'**
  String get shareImageGrid;

  /// No description provided for @shareImageStacked.
  ///
  /// In en, this message translates to:
  /// **'Stacked'**
  String get shareImageStacked;

  /// No description provided for @shareImageSave.
  ///
  /// In en, this message translates to:
  /// **'Save'**
  String get shareImageSave;

  /// No description provided for @shareImageShare.
  ///
  /// In en, this message translates to:
  /// **'Share'**
  String get shareImageShare;

  /// No description provided for @shareImageDefaultTitle.
  ///
  /// In en, this message translates to:
  /// **'My pilgrimage'**
  String get shareImageDefaultTitle;

  /// No description provided for @shareImageNothing.
  ///
  /// In en, this message translates to:
  /// **'None of these photos or frames could be read.'**
  String get shareImageNothing;

  /// No description provided for @shareImageFailed.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t make the image: {error}'**
  String shareImageFailed(String error);

  /// No description provided for @routesTitle.
  ///
  /// In en, this message translates to:
  /// **'Example routes'**
  String get routesTitle;

  /// No description provided for @routesIntro.
  ///
  /// In en, this message translates to:
  /// **'Routes from our own pilgrimages. Open one to see its places and frames, and copy it into a trip of your own.'**
  String get routesIntro;

  /// No description provided for @routesEmpty.
  ///
  /// In en, this message translates to:
  /// **'No example routes yet.'**
  String get routesEmpty;

  /// No description provided for @routesLoadFailed.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t load the example routes. Check the connection and try again.'**
  String get routesLoadFailed;

  /// No description provided for @routesRetry.
  ///
  /// In en, this message translates to:
  /// **'Try again'**
  String get routesRetry;

  /// No description provided for @routesEntrySubtitle.
  ///
  /// In en, this message translates to:
  /// **'Copy a route we\'ve walked into a trip of your own'**
  String get routesEntrySubtitle;

  /// No description provided for @routeCounts.
  ///
  /// In en, this message translates to:
  /// **'{places, plural, =1{1 place} other{{places} places}} · {frames, plural, =1{1 frame} other{{frames} frames}}'**
  String routeCounts(int places, int frames);

  /// No description provided for @routePlaceCount.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 place} other{{count} places}}'**
  String routePlaceCount(int count);

  /// No description provided for @routeCopy.
  ///
  /// In en, this message translates to:
  /// **'Copy this route'**
  String get routeCopy;

  /// No description provided for @routeCopying.
  ///
  /// In en, this message translates to:
  /// **'Copying…'**
  String get routeCopying;

  /// No description provided for @routeCopied.
  ///
  /// In en, this message translates to:
  /// **'Copied into your trips. Add dates when you know them.'**
  String get routeCopied;

  /// No description provided for @routeCopyFailed.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t copy the route: {error}'**
  String routeCopyFailed(String error);

  /// No description provided for @routeCopyLink.
  ///
  /// In en, this message translates to:
  /// **'Copy link'**
  String get routeCopyLink;

  /// No description provided for @routeLinkCopied.
  ///
  /// In en, this message translates to:
  /// **'Link copied.'**
  String get routeLinkCopied;

  /// No description provided for @routeNotFound.
  ///
  /// In en, this message translates to:
  /// **'This route isn\'t available.'**
  String get routeNotFound;

  /// On an example route's page, when some frames have no picture: copying the route leaves them out.
  ///
  /// In en, this message translates to:
  /// **'Frames shown by their spot only aren\'t copied into the trip.'**
  String get routeSpotsNotCopied;

  /// No description provided for @routeNoPicture.
  ///
  /// In en, this message translates to:
  /// **'Spot only'**
  String get routeNoPicture;

  /// No description provided for @routeEpisode.
  ///
  /// In en, this message translates to:
  /// **'Ep. {episode}'**
  String routeEpisode(String episode);

  /// No description provided for @routeCredit.
  ///
  /// In en, this message translates to:
  /// **'Spots and frames: {credit}'**
  String routeCredit(String credit);

  /// No description provided for @homeSeeRoutes.
  ///
  /// In en, this message translates to:
  /// **'See example routes'**
  String get homeSeeRoutes;

  /// No description provided for @commonSave.
  ///
  /// In en, this message translates to:
  /// **'Save'**
  String get commonSave;

  /// No description provided for @commonRemove.
  ///
  /// In en, this message translates to:
  /// **'Remove'**
  String get commonRemove;

  /// No description provided for @commonRename.
  ///
  /// In en, this message translates to:
  /// **'Rename'**
  String get commonRename;

  /// No description provided for @commonClose.
  ///
  /// In en, this message translates to:
  /// **'Close'**
  String get commonClose;

  /// No description provided for @commonRestore.
  ///
  /// In en, this message translates to:
  /// **'Restore'**
  String get commonRestore;

  /// No description provided for @commonBack.
  ///
  /// In en, this message translates to:
  /// **'Back'**
  String get commonBack;

  /// No description provided for @commonMore.
  ///
  /// In en, this message translates to:
  /// **'More'**
  String get commonMore;

  /// No description provided for @commonSearch.
  ///
  /// In en, this message translates to:
  /// **'Search'**
  String get commonSearch;

  /// No description provided for @commonNotNow.
  ///
  /// In en, this message translates to:
  /// **'Not now'**
  String get commonNotNow;

  /// No description provided for @commonOk.
  ///
  /// In en, this message translates to:
  /// **'OK'**
  String get commonOk;

  /// No description provided for @commonUndo.
  ///
  /// In en, this message translates to:
  /// **'Undo'**
  String get commonUndo;

  /// No description provided for @commonAdd.
  ///
  /// In en, this message translates to:
  /// **'Add'**
  String get commonAdd;

  /// No description provided for @commonEdit.
  ///
  /// In en, this message translates to:
  /// **'Edit'**
  String get commonEdit;

  /// No description provided for @tripListTitle.
  ///
  /// In en, this message translates to:
  /// **'My Trips'**
  String get tripListTitle;

  /// No description provided for @tripListRecentlyDeleted.
  ///
  /// In en, this message translates to:
  /// **'Recently deleted'**
  String get tripListRecentlyDeleted;

  /// No description provided for @tripListJoin.
  ///
  /// In en, this message translates to:
  /// **'Join a trip'**
  String get tripListJoin;

  /// No description provided for @tripListAccount.
  ///
  /// In en, this message translates to:
  /// **'Account'**
  String get tripListAccount;

  /// No description provided for @tripListLoadFailed.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t load your trips: {error}'**
  String tripListLoadFailed(String error);

  /// No description provided for @tripListFilterAll.
  ///
  /// In en, this message translates to:
  /// **'All'**
  String get tripListFilterAll;

  /// No description provided for @tripListFilterShared.
  ///
  /// In en, this message translates to:
  /// **'Shared'**
  String get tripListFilterShared;

  /// No description provided for @tripListFilterPrivate.
  ///
  /// In en, this message translates to:
  /// **'Private'**
  String get tripListFilterPrivate;

  /// No description provided for @tripListNewTrip.
  ///
  /// In en, this message translates to:
  /// **'New trip'**
  String get tripListNewTrip;

  /// No description provided for @tripListCreateFailed.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t create the trip: {error}'**
  String tripListCreateFailed(String error);

  /// No description provided for @tripListNoShared.
  ///
  /// In en, this message translates to:
  /// **'No shared trips yet'**
  String get tripListNoShared;

  /// No description provided for @tripListNoSharedHint.
  ///
  /// In en, this message translates to:
  /// **'Trips you share with friends, or join from an invite, show up here.'**
  String get tripListNoSharedHint;

  /// No description provided for @tripListNoPrivate.
  ///
  /// In en, this message translates to:
  /// **'No private trips'**
  String get tripListNoPrivate;

  /// No description provided for @tripListNoPrivateHint.
  ///
  /// In en, this message translates to:
  /// **'Trips only you can see show up here.'**
  String get tripListNoPrivateHint;

  /// No description provided for @tripListEmptyTitle.
  ///
  /// In en, this message translates to:
  /// **'No trips yet'**
  String get tripListEmptyTitle;

  /// No description provided for @tripListEmptyBody.
  ///
  /// In en, this message translates to:
  /// **'Name your trip and pick the dates, then add the spots you want to visit.'**
  String get tripListEmptyBody;

  /// No description provided for @tripListJoinWithInvite.
  ///
  /// In en, this message translates to:
  /// **'Join a trip with an invite'**
  String get tripListJoinWithInvite;

  /// No description provided for @tripListSectionOngoing.
  ///
  /// In en, this message translates to:
  /// **'Ongoing'**
  String get tripListSectionOngoing;

  /// No description provided for @tripListSectionComingUp.
  ///
  /// In en, this message translates to:
  /// **'Coming up'**
  String get tripListSectionComingUp;

  /// No description provided for @tripListSectionUndated.
  ///
  /// In en, this message translates to:
  /// **'No dates yet'**
  String get tripListSectionUndated;

  /// No description provided for @tripListSectionFinished.
  ///
  /// In en, this message translates to:
  /// **'Finished'**
  String get tripListSectionFinished;

  /// No description provided for @tripCardNoDates.
  ///
  /// In en, this message translates to:
  /// **'No dates yet'**
  String get tripCardNoDates;

  /// No description provided for @tripCardMembersOnlyYou.
  ///
  /// In en, this message translates to:
  /// **'Only you so far'**
  String get tripCardMembersOnlyYou;

  /// No description provided for @tripCardMembersOne.
  ///
  /// In en, this message translates to:
  /// **'You and {name}'**
  String tripCardMembersOne(String name);

  /// No description provided for @tripCardMembersTwo.
  ///
  /// In en, this message translates to:
  /// **'You, {a} and {b}'**
  String tripCardMembersTwo(String a, String b);

  /// No description provided for @tripCardMembersMany.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{You and 1 other} other{You and {count} others}}'**
  String tripCardMembersMany(int count);

  /// No description provided for @tripCardShared.
  ///
  /// In en, this message translates to:
  /// **'Shared'**
  String get tripCardShared;

  /// No description provided for @tripCardStarts.
  ///
  /// In en, this message translates to:
  /// **'Starts {date}'**
  String tripCardStarts(String date);

  /// No description provided for @tripFormFirstDayHelp.
  ///
  /// In en, this message translates to:
  /// **'First day of the trip'**
  String get tripFormFirstDayHelp;

  /// No description provided for @tripFormEditTitle.
  ///
  /// In en, this message translates to:
  /// **'Edit trip'**
  String get tripFormEditTitle;

  /// No description provided for @tripFormName.
  ///
  /// In en, this message translates to:
  /// **'Name'**
  String get tripFormName;

  /// No description provided for @tripFormNameHint.
  ///
  /// In en, this message translates to:
  /// **'Kyoto pilgrimage'**
  String get tripFormNameHint;

  /// No description provided for @tripFormDescription.
  ///
  /// In en, this message translates to:
  /// **'Description (optional)'**
  String get tripFormDescription;

  /// No description provided for @tripFormDescriptionHint.
  ///
  /// In en, this message translates to:
  /// **'What the trip is about'**
  String get tripFormDescriptionHint;

  /// No description provided for @tripFormStartDate.
  ///
  /// In en, this message translates to:
  /// **'Start date'**
  String get tripFormStartDate;

  /// No description provided for @tripFormDecideLater.
  ///
  /// In en, this message translates to:
  /// **'Decide later'**
  String get tripFormDecideLater;

  /// No description provided for @tripFormClearStartDate.
  ///
  /// In en, this message translates to:
  /// **'Clear the start date'**
  String get tripFormClearStartDate;

  /// No description provided for @tripFormDays.
  ///
  /// In en, this message translates to:
  /// **'Days'**
  String get tripFormDays;

  /// No description provided for @tripFormOneDayFewer.
  ///
  /// In en, this message translates to:
  /// **'One day fewer'**
  String get tripFormOneDayFewer;

  /// No description provided for @tripFormOneMoreDay.
  ///
  /// In en, this message translates to:
  /// **'One more day'**
  String get tripFormOneMoreDay;

  /// No description provided for @tripFormDatesLater.
  ///
  /// In en, this message translates to:
  /// **'You can set the dates later. Days can be added or removed in the planner.'**
  String get tripFormDatesLater;

  /// No description provided for @tripFormEnds.
  ///
  /// In en, this message translates to:
  /// **'Ends {date}. Days can be added or removed in the planner.'**
  String tripFormEnds(String date);

  /// No description provided for @tripFormDaysInPlanner.
  ///
  /// In en, this message translates to:
  /// **'Days are added and removed in the planner.'**
  String get tripFormDaysInPlanner;

  /// No description provided for @tripFormCreate.
  ///
  /// In en, this message translates to:
  /// **'Create trip'**
  String get tripFormCreate;

  /// No description provided for @tripErrorNeedName.
  ///
  /// In en, this message translates to:
  /// **'Give the trip a name.'**
  String get tripErrorNeedName;

  /// No description provided for @tripErrorDayCount.
  ///
  /// In en, this message translates to:
  /// **'A trip has 1 to {max} days.'**
  String tripErrorDayCount(int max);

  /// No description provided for @tripErrorTripGone.
  ///
  /// In en, this message translates to:
  /// **'This trip no longer exists.'**
  String get tripErrorTripGone;

  /// No description provided for @tripErrorPinnedTooEarlyNoDate.
  ///
  /// In en, this message translates to:
  /// **'Day {day} is pinned to an earlier date, which comes too early for this start date. Pick an earlier start date, or unpin that day first.'**
  String tripErrorPinnedTooEarlyNoDate(int day);

  /// No description provided for @tripErrorPinnedTooEarly.
  ///
  /// In en, this message translates to:
  /// **'Day {day} is pinned to {date}, which comes too early for this start date. Pick an earlier start date, or unpin that day first.'**
  String tripErrorPinnedTooEarly(int day, String date);

  /// No description provided for @tripErrorDescriptionTooLong.
  ///
  /// In en, this message translates to:
  /// **'A description can be up to {max} characters.'**
  String tripErrorDescriptionTooLong(int max);

  /// No description provided for @tripErrorNeedStopName.
  ///
  /// In en, this message translates to:
  /// **'Give the stop a name.'**
  String get tripErrorNeedStopName;

  /// No description provided for @tripErrorNoteTooLong.
  ///
  /// In en, this message translates to:
  /// **'A trip note can be at most {max} characters.'**
  String tripErrorNoteTooLong(int max);

  /// No description provided for @tripErrorNeedSpotName.
  ///
  /// In en, this message translates to:
  /// **'Give the spot a name.'**
  String get tripErrorNeedSpotName;

  /// No description provided for @tripErrorStopGone.
  ///
  /// In en, this message translates to:
  /// **'This stop is no longer in the trip.'**
  String get tripErrorStopGone;

  /// No description provided for @tripErrorDuplicateImageLink.
  ///
  /// In en, this message translates to:
  /// **'This stop already has that image link.'**
  String get tripErrorDuplicateImageLink;

  /// No description provided for @tripErrorFrameNotOnStop.
  ///
  /// In en, this message translates to:
  /// **'Only frames attached to this stop can be removed here.'**
  String get tripErrorFrameNotOnStop;

  /// No description provided for @tripErrorSpotNoteTooLong.
  ///
  /// In en, this message translates to:
  /// **'A spot note can be at most {max} characters.'**
  String tripErrorSpotNoteTooLong(int max);

  /// No description provided for @tripErrorGroupNeedsTwo.
  ///
  /// In en, this message translates to:
  /// **'Pick at least two stops to group.'**
  String get tripErrorGroupNeedsTwo;

  /// No description provided for @tripErrorMergeNeedsTwo.
  ///
  /// In en, this message translates to:
  /// **'Pick at least two stops to merge.'**
  String get tripErrorMergeNeedsTwo;

  /// No description provided for @tripErrorMergedNoteTooLong.
  ///
  /// In en, this message translates to:
  /// **'Their trip notes together are longer than {max} characters. Shorten them first.'**
  String tripErrorMergedNoteTooLong(int max);

  /// No description provided for @tripErrorKeptStopGone.
  ///
  /// In en, this message translates to:
  /// **'The stop to keep is gone.'**
  String get tripErrorKeptStopGone;

  /// No description provided for @tripErrorNeedGroupName.
  ///
  /// In en, this message translates to:
  /// **'Give the group a name.'**
  String get tripErrorNeedGroupName;

  /// No description provided for @tripErrorGroupNameTooLong.
  ///
  /// In en, this message translates to:
  /// **'A group name can be at most {max} characters.'**
  String tripErrorGroupNameTooLong(int max);

  /// No description provided for @trashEntryDayFallback.
  ///
  /// In en, this message translates to:
  /// **'A day'**
  String get trashEntryDayFallback;

  /// No description provided for @trashEntryNoStops.
  ///
  /// In en, this message translates to:
  /// **'No stops planned'**
  String get trashEntryNoStops;

  /// No description provided for @trashEntryWithOne.
  ///
  /// In en, this message translates to:
  /// **'With {name}'**
  String trashEntryWithOne(String name);

  /// No description provided for @trashEntryWithTwo.
  ///
  /// In en, this message translates to:
  /// **'With {a} and {b}'**
  String trashEntryWithTwo(String a, String b);

  /// No description provided for @trashEntryWithMany.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, other{With {first} and {count} more}}'**
  String trashEntryWithMany(String first, int count);

  /// No description provided for @memberNameSomeone.
  ///
  /// In en, this message translates to:
  /// **'Someone'**
  String get memberNameSomeone;

  /// No description provided for @memberNameYou.
  ///
  /// In en, this message translates to:
  /// **'You'**
  String get memberNameYou;

  /// No description provided for @memberNameFormer.
  ///
  /// In en, this message translates to:
  /// **'A former member'**
  String get memberNameFormer;

  /// No description provided for @tripSyncPending.
  ///
  /// In en, this message translates to:
  /// **'Not synced yet'**
  String get tripSyncPending;

  /// No description provided for @tripSyncOffline.
  ///
  /// In en, this message translates to:
  /// **'Offline. Changes sync once you\'re back online'**
  String get tripSyncOffline;

  /// No description provided for @tripSyncError.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t sync this trip. Your changes are kept on this phone'**
  String get tripSyncError;

  /// No description provided for @tripArrivalGetting.
  ///
  /// In en, this message translates to:
  /// **'Getting this trip\'s days and stops…'**
  String get tripArrivalGetting;

  /// No description provided for @tripArrivalDriveFrames.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 frame shared on Google Drive isn\'t on this phone yet. Download it?} other{{count} frames shared on Google Drive aren\'t on this phone yet. Download them?}}'**
  String tripArrivalDriveFrames(int count);

  /// No description provided for @tripArrivalDownload.
  ///
  /// In en, this message translates to:
  /// **'Download'**
  String get tripArrivalDownload;

  /// No description provided for @tripArrivalDownloading.
  ///
  /// In en, this message translates to:
  /// **'Downloading the frames in the background. The Members tab shows how far it is.'**
  String get tripArrivalDownloading;

  /// No description provided for @tripPlanLoadFailed.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t load this trip: {error}'**
  String tripPlanLoadFailed(String error);

  /// No description provided for @tripPlanDeleted.
  ///
  /// In en, this message translates to:
  /// **'This trip was deleted.'**
  String get tripPlanDeleted;

  /// Under the trip's title when it has days but no dates.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 day} other{{count} days}}'**
  String tripPlanDayCount(int count);

  /// No description provided for @tripPlanViewOnly.
  ///
  /// In en, this message translates to:
  /// **'View only'**
  String get tripPlanViewOnly;

  /// No description provided for @tripPlanEditTrip.
  ///
  /// In en, this message translates to:
  /// **'Edit trip'**
  String get tripPlanEditTrip;

  /// No description provided for @tripPlanExportGpx.
  ///
  /// In en, this message translates to:
  /// **'Export route (GPX)'**
  String get tripPlanExportGpx;

  /// No description provided for @tripPlanExportGeoJson.
  ///
  /// In en, this message translates to:
  /// **'Export route (GeoJSON)'**
  String get tripPlanExportGeoJson;

  /// Trip menu item and page title: the trip's trash.
  ///
  /// In en, this message translates to:
  /// **'Recently deleted'**
  String get tripPlanRecentlyDeleted;

  /// No description provided for @tripPlanDeleteTrip.
  ///
  /// In en, this message translates to:
  /// **'Delete trip'**
  String get tripPlanDeleteTrip;

  /// No description provided for @tripPlanLeaveTrip.
  ///
  /// In en, this message translates to:
  /// **'Leave trip'**
  String get tripPlanLeaveTrip;

  /// No description provided for @tripPlanPilgrimageMap.
  ///
  /// In en, this message translates to:
  /// **'Pilgrimage map'**
  String get tripPlanPilgrimageMap;

  /// No description provided for @tripPlanInvitePeople.
  ///
  /// In en, this message translates to:
  /// **'Invite people'**
  String get tripPlanInvitePeople;

  /// No description provided for @tripPlanDeleteTitle.
  ///
  /// In en, this message translates to:
  /// **'Delete “{title}”?'**
  String tripPlanDeleteTitle(String title);

  /// No description provided for @tripPlanDeleteBodyShared.
  ///
  /// In en, this message translates to:
  /// **'Its days, stops and schedule go too, for everyone in it. For 30 days you can restore it from My Trips → Recently deleted.'**
  String get tripPlanDeleteBodyShared;

  /// No description provided for @tripPlanDeleteBody.
  ///
  /// In en, this message translates to:
  /// **'Its days, stops and schedule go too. For 30 days you can restore it from My Trips → Recently deleted.'**
  String get tripPlanDeleteBody;

  /// No description provided for @tripPlanDeleteFailed.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t delete the trip: {error}'**
  String tripPlanDeleteFailed(String error);

  /// No description provided for @tripPlanStillLoading.
  ///
  /// In en, this message translates to:
  /// **'Trip details are still loading.'**
  String get tripPlanStillLoading;

  /// No description provided for @tripPlanExportNoCoordinates.
  ///
  /// In en, this message translates to:
  /// **'None of the stops in this trip have coordinates to export.'**
  String get tripPlanExportNoCoordinates;

  /// No description provided for @tripPlanExported.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{Exported 1 stop.} other{Exported {count} stops.}}'**
  String tripPlanExported(int count);

  /// No description provided for @tripPlanExportedSkipped.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{Exported 1 stop ({skipped} without coordinates skipped).} other{Exported {count} stops ({skipped} without coordinates skipped).}}'**
  String tripPlanExportedSkipped(int count, int skipped);

  /// No description provided for @tripPlanExportFailed.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t export route: {error}'**
  String tripPlanExportFailed(String error);

  /// No description provided for @dayMapLocationOff.
  ///
  /// In en, this message translates to:
  /// **'Location service is turned off on this device.'**
  String get dayMapLocationOff;

  /// No description provided for @dayMapLocationDenied.
  ///
  /// In en, this message translates to:
  /// **'Location permission denied.'**
  String get dayMapLocationDenied;

  /// No description provided for @dayMapNoLocation.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t obtain GPS location.'**
  String get dayMapNoLocation;

  /// No description provided for @dayMapLocationFailed.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t obtain GPS location: {error}'**
  String dayMapLocationFailed(String error);

  /// No description provided for @dayMapStopCount.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 stop} other{{count} stops}}'**
  String dayMapStopCount(int count);

  /// No description provided for @dayMapSignInToEdit.
  ///
  /// In en, this message translates to:
  /// **'Please sign in to make changes to a shared trip.'**
  String get dayMapSignInToEdit;

  /// No description provided for @dayMapMarkedVisited.
  ///
  /// In en, this message translates to:
  /// **'Marked visited for the trip.'**
  String get dayMapMarkedVisited;

  /// No description provided for @dayMapMarkedVisitedAndLogged.
  ///
  /// In en, this message translates to:
  /// **'Marked visited for the trip, and added to your visits.'**
  String get dayMapMarkedVisitedAndLogged;

  /// No description provided for @dayMapUnmarkedVisited.
  ///
  /// In en, this message translates to:
  /// **'No longer marked visited.'**
  String get dayMapUnmarkedVisited;

  /// No description provided for @dayMapLoadTripFailed.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t load trip: {error}'**
  String dayMapLoadTripFailed(String error);

  /// No description provided for @dayMapTripUnavailable.
  ///
  /// In en, this message translates to:
  /// **'This trip is not available.'**
  String get dayMapTripUnavailable;

  /// No description provided for @dayMapLoadPlanFailed.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t load plan: {error}'**
  String dayMapLoadPlanFailed(String error);

  /// No description provided for @dayMapNoPlan.
  ///
  /// In en, this message translates to:
  /// **'This trip has no plan yet.'**
  String get dayMapNoPlan;

  /// No description provided for @dayMapFitRoute.
  ///
  /// In en, this message translates to:
  /// **'Fit route on map'**
  String get dayMapFitRoute;

  /// No description provided for @dayMapCenterOnMe.
  ///
  /// In en, this message translates to:
  /// **'Center on my location'**
  String get dayMapCenterOnMe;

  /// No description provided for @dayMapEmptyDayTitle.
  ///
  /// In en, this message translates to:
  /// **'No stops on this day'**
  String get dayMapEmptyDayTitle;

  /// No description provided for @dayMapEmptyDayBody.
  ///
  /// In en, this message translates to:
  /// **'Add stops from the plan or pick another day to view its pilgrimage map.'**
  String get dayMapEmptyDayBody;

  /// No description provided for @dayMapNoStops.
  ///
  /// In en, this message translates to:
  /// **'No stops'**
  String get dayMapNoStops;

  /// No description provided for @dayMapAllVisited.
  ///
  /// In en, this message translates to:
  /// **'🎉 All {count} visited!'**
  String dayMapAllVisited(int count);

  /// Day map header: stops visited so far on the day.
  ///
  /// In en, this message translates to:
  /// **'{done} of {total} visited · {left} left'**
  String dayMapVisitedProgress(int done, int total, int left);

  /// No description provided for @dayMapDayToday.
  ///
  /// In en, this message translates to:
  /// **'{day} (Today)'**
  String dayMapDayToday(String day);

  /// Which stop of a group the card shows, e.g. 'Uji · 2 of 5'.
  ///
  /// In en, this message translates to:
  /// **'{group} · {position} of {total}'**
  String dayMapGroupPosition(String group, int position, int total);

  /// No description provided for @dayMapPreviousInGroup.
  ///
  /// In en, this message translates to:
  /// **'Previous stop in the group'**
  String get dayMapPreviousInGroup;

  /// No description provided for @dayMapNextInGroup.
  ///
  /// In en, this message translates to:
  /// **'Next stop in the group'**
  String get dayMapNextInGroup;

  /// No description provided for @dayMapVisited.
  ///
  /// In en, this message translates to:
  /// **'Visited'**
  String get dayMapVisited;

  /// No description provided for @dayMapMarkVisited.
  ///
  /// In en, this message translates to:
  /// **'Mark visited'**
  String get dayMapMarkVisited;

  /// No description provided for @dayMapTakePhoto.
  ///
  /// In en, this message translates to:
  /// **'Take photo'**
  String get dayMapTakePhoto;

  /// No description provided for @dayMapStopDetails.
  ///
  /// In en, this message translates to:
  /// **'Stop details'**
  String get dayMapStopDetails;

  /// When something was deleted, slotted into tripTrashDeletedBy / tripTrashTripDeleted. kind is today, yesterday, ago (2-6 days) or date.
  ///
  /// In en, this message translates to:
  /// **'{kind, select, today{today} yesterday{yesterday} ago{{days} days ago} other{on {date}}}'**
  String tripTrashWhen(String kind, int days, String date);

  /// No description provided for @tripTrashLoadFailed.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t load the deleted items: {error}'**
  String tripTrashLoadFailed(String error);

  /// No description provided for @tripTrashEmpty.
  ///
  /// In en, this message translates to:
  /// **'Nothing deleted in the last 30 days.\nDeleted days and stops wait here for 30 days.'**
  String get tripTrashEmpty;

  /// No description provided for @tripTrashIntroEditor.
  ///
  /// In en, this message translates to:
  /// **'Deleted days and stops stay here for 30 days. Restore puts them back where they were, with their schedule.'**
  String get tripTrashIntroEditor;

  /// No description provided for @tripTrashIntroViewer.
  ///
  /// In en, this message translates to:
  /// **'Deleted days and stops stay here for 30 days. People who can edit the trip can restore them.'**
  String get tripTrashIntroViewer;

  /// No description provided for @tripTrashRestoredDay.
  ///
  /// In en, this message translates to:
  /// **'Restored the day.'**
  String get tripTrashRestoredDay;

  /// No description provided for @tripTrashRestored.
  ///
  /// In en, this message translates to:
  /// **'Restored {name}.'**
  String tripTrashRestored(String name);

  /// No description provided for @tripTrashRestoreFailed.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t restore it: {error}'**
  String tripTrashRestoreFailed(String error);

  /// Under a deleted day or stop: who deleted it, when (tripTrashWhen), and the days until it's gone for good.
  ///
  /// In en, this message translates to:
  /// **'{left, plural, =1{{who} deleted it {when} · 1 day left} other{{who} deleted it {when} · {left} days left}}'**
  String tripTrashDeletedBy(int left, String who, String when);

  /// No description provided for @tripTrashDayTitle.
  ///
  /// In en, this message translates to:
  /// **'Day: {title}'**
  String tripTrashDayTitle(String title);

  /// No description provided for @tripTrashTripsTitle.
  ///
  /// In en, this message translates to:
  /// **'Recently deleted trips'**
  String get tripTrashTripsTitle;

  /// No description provided for @tripTrashTripsLoadFailed.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t load the deleted trips: {error}'**
  String tripTrashTripsLoadFailed(String error);

  /// No description provided for @tripTrashTripsEmpty.
  ///
  /// In en, this message translates to:
  /// **'No trips deleted in the last 30 days.'**
  String get tripTrashTripsEmpty;

  /// No description provided for @tripTrashTripsIntro.
  ///
  /// In en, this message translates to:
  /// **'A deleted trip stays here for 30 days. Restoring a shared trip brings it back for everyone in it.'**
  String get tripTrashTripsIntro;

  /// No description provided for @tripTrashRestoredTrip.
  ///
  /// In en, this message translates to:
  /// **'Restored “{title}”.'**
  String tripTrashRestoredTrip(String title);

  /// No description provided for @tripTrashOpen.
  ///
  /// In en, this message translates to:
  /// **'Open'**
  String get tripTrashOpen;

  /// No description provided for @tripTrashTripRestoreFailed.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t restore the trip: {error}'**
  String tripTrashTripRestoreFailed(String error);

  /// No description provided for @tripTrashTripDeleted.
  ///
  /// In en, this message translates to:
  /// **'{left, plural, =1{Deleted {when} · 1 day left} other{Deleted {when} · {left} days left}}'**
  String tripTrashTripDeleted(int left, String when);

  /// No description provided for @tripTrashTripDeletedShared.
  ///
  /// In en, this message translates to:
  /// **'{left, plural, =1{Deleted {when} · 1 day left · Shared} other{Deleted {when} · {left} days left · Shared}}'**
  String tripTrashTripDeletedShared(int left, String when);

  /// No description provided for @tripActivityToday.
  ///
  /// In en, this message translates to:
  /// **'Today'**
  String get tripActivityToday;

  /// No description provided for @tripActivityYesterday.
  ///
  /// In en, this message translates to:
  /// **'Yesterday'**
  String get tripActivityYesterday;

  /// No description provided for @tripActivityTitle.
  ///
  /// In en, this message translates to:
  /// **'What changed'**
  String get tripActivityTitle;

  /// No description provided for @tripActivityLoadFailed.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t load the changes: {error}'**
  String tripActivityLoadFailed(String error);

  /// No description provided for @tripActivityEmpty.
  ///
  /// In en, this message translates to:
  /// **'No changes in the last 30 days.\nWhen someone in the trip adds, moves or deletes something, it shows here.'**
  String get tripActivityEmpty;

  /// No description provided for @tripActivityNotSent.
  ///
  /// In en, this message translates to:
  /// **'{time} · Not sent yet'**
  String tripActivityNotSent(String time);

  /// No description provided for @tripActivityTooltipNew.
  ///
  /// In en, this message translates to:
  /// **'What changed (new)'**
  String get tripActivityTooltipNew;

  /// No description provided for @tripActivityUnreadLabel.
  ///
  /// In en, this message translates to:
  /// **'Changed since you last looked'**
  String get tripActivityUnreadLabel;

  /// No description provided for @stopFactGettingThere.
  ///
  /// In en, this message translates to:
  /// **'Getting there'**
  String get stopFactGettingThere;

  /// No description provided for @stopFactAbout.
  ///
  /// In en, this message translates to:
  /// **'About'**
  String get stopFactAbout;

  /// No description provided for @stopFactHours.
  ///
  /// In en, this message translates to:
  /// **'Hours'**
  String get stopFactHours;

  /// No description provided for @stopFactContact.
  ///
  /// In en, this message translates to:
  /// **'Contact'**
  String get stopFactContact;

  /// No description provided for @stopFactLinks.
  ///
  /// In en, this message translates to:
  /// **'Links'**
  String get stopFactLinks;

  /// No description provided for @stopSignInToEdit.
  ///
  /// In en, this message translates to:
  /// **'Please sign in to edit a shared trip.'**
  String get stopSignInToEdit;

  /// No description provided for @stopPlaceNotInLibrary.
  ///
  /// In en, this message translates to:
  /// **'This place is no longer in your library.'**
  String get stopPlaceNotInLibrary;

  /// No description provided for @stopChangeFailed.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t change the stop: {error}'**
  String stopChangeFailed(String error);

  /// No description provided for @stopSavedToLibrary.
  ///
  /// In en, this message translates to:
  /// **'Saved to your library.'**
  String get stopSavedToLibrary;

  /// No description provided for @stopSaveToLibraryFailed.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t save it to your library: {error}'**
  String stopSaveToLibraryFailed(String error);

  /// No description provided for @stopSavedAllToLibrary.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{Saved 1 place to your library.} other{Saved {count} places to your library.}}'**
  String stopSavedAllToLibrary(int count);

  /// No description provided for @stopSaveAllToLibraryFailed.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t save them to your library: {error}'**
  String stopSaveAllToLibraryFailed(String error);

  /// No description provided for @stopNameRequired.
  ///
  /// In en, this message translates to:
  /// **'Give the stop a name.'**
  String get stopNameRequired;

  /// No description provided for @stopSaved.
  ///
  /// In en, this message translates to:
  /// **'Saved.'**
  String get stopSaved;

  /// No description provided for @stopGone.
  ///
  /// In en, this message translates to:
  /// **'This stop is no longer in the trip.'**
  String get stopGone;

  /// No description provided for @stopTripUnavailable.
  ///
  /// In en, this message translates to:
  /// **'This trip is not available.'**
  String get stopTripUnavailable;

  /// No description provided for @stopNotOnDay.
  ///
  /// In en, this message translates to:
  /// **'Not on a day yet'**
  String get stopNotOnDay;

  /// App bar title on a stop's page while it is in edit mode.
  ///
  /// In en, this message translates to:
  /// **'Editing'**
  String get stopEditing;

  /// No description provided for @stopMenuUploadViaDrive.
  ///
  /// In en, this message translates to:
  /// **'Upload photo via Google Drive'**
  String get stopMenuUploadViaDrive;

  /// No description provided for @stopMenuAddFrameLink.
  ///
  /// In en, this message translates to:
  /// **'Add frame link'**
  String get stopMenuAddFrameLink;

  /// No description provided for @stopMenuAddLocalFrame.
  ///
  /// In en, this message translates to:
  /// **'Add local frame'**
  String get stopMenuAddLocalFrame;

  /// No description provided for @stopAddToDay.
  ///
  /// In en, this message translates to:
  /// **'Add to a day'**
  String get stopAddToDay;

  /// No description provided for @stopMoveToAnotherDay.
  ///
  /// In en, this message translates to:
  /// **'Move to another day'**
  String get stopMoveToAnotherDay;

  /// No description provided for @stopBackToBacklog.
  ///
  /// In en, this message translates to:
  /// **'Back to the backlog'**
  String get stopBackToBacklog;

  /// No description provided for @stopTakeOutOfGroup.
  ///
  /// In en, this message translates to:
  /// **'Take out of the group'**
  String get stopTakeOutOfGroup;

  /// No description provided for @stopRemoveFromTrip.
  ///
  /// In en, this message translates to:
  /// **'Remove from the trip'**
  String get stopRemoveFromTrip;

  /// No description provided for @stopNoMapsApp.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t open a maps app.'**
  String get stopNoMapsApp;

  /// Action button on a stop's page that opens the trip's schedule.
  ///
  /// In en, this message translates to:
  /// **'In the plan'**
  String get stopInThePlan;

  /// No description provided for @stopTripNote.
  ///
  /// In en, this message translates to:
  /// **'Trip note'**
  String get stopTripNote;

  /// No description provided for @stopTripNoteHint.
  ///
  /// In en, this message translates to:
  /// **'A note for everyone in the trip: where to meet, who has the tickets'**
  String get stopTripNoteHint;

  /// No description provided for @stopAboutThisSpot.
  ///
  /// In en, this message translates to:
  /// **'About this spot'**
  String get stopAboutThisSpot;

  /// No description provided for @stopFactsFooter.
  ///
  /// In en, this message translates to:
  /// **'This trip has its own copy of the facts. Edits change it for everyone in the trip, not your library.'**
  String get stopFactsFooter;

  /// No description provided for @stopVisitAlreadyToday.
  ///
  /// In en, this message translates to:
  /// **'Today is on record already.'**
  String get stopVisitAlreadyToday;

  /// No description provided for @stopVisitAddedToday.
  ///
  /// In en, this message translates to:
  /// **'Added a visit for today.'**
  String get stopVisitAddedToday;

  /// No description provided for @stopMyNote.
  ///
  /// In en, this message translates to:
  /// **'My note'**
  String get stopMyNote;

  /// No description provided for @stopMyNoteHint.
  ///
  /// In en, this message translates to:
  /// **'Notes only you can see, in every trip: angles, gear, what to try next time'**
  String get stopMyNoteHint;

  /// Source line of a stop: where its facts came from.
  ///
  /// In en, this message translates to:
  /// **'{source} · copied into this trip'**
  String stopSourceCopied(String source);

  /// No description provided for @stopFrameNotOnPhone.
  ///
  /// In en, this message translates to:
  /// **'This frame isn\'t on this phone yet. Try again when you\'re online.'**
  String get stopFrameNotOnPhone;

  /// No description provided for @stopSignInToChange.
  ///
  /// In en, this message translates to:
  /// **'Please sign in to make changes to a shared trip.'**
  String get stopSignInToChange;

  /// No description provided for @stopAddedLocalFrames.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{Added 1 frame (saved on this phone only).} other{Added {count} frames (saved on this phone only).}}'**
  String stopAddedLocalFrames(int count);

  /// No description provided for @stopUploadingFrames.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{Uploading 1 frame to Google Drive in the background.} other{Uploading {count} frames to Google Drive in the background.}}'**
  String stopUploadingFrames(int count);

  /// No description provided for @stopAddedFrameLink.
  ///
  /// In en, this message translates to:
  /// **'Added image link to this stop.'**
  String get stopAddedFrameLink;

  /// No description provided for @stopAnimeFrame.
  ///
  /// In en, this message translates to:
  /// **'Anime frame'**
  String get stopAnimeFrame;

  /// Shows the frame in a small floating window over other apps (the camera).
  ///
  /// In en, this message translates to:
  /// **'Float frame'**
  String get stopFloatFrame;

  /// No description provided for @stopRemoveFromStop.
  ///
  /// In en, this message translates to:
  /// **'Remove from stop'**
  String get stopRemoveFromStop;

  /// No description provided for @stopRemovedFrame.
  ///
  /// In en, this message translates to:
  /// **'Removed frame from stop.'**
  String get stopRemovedFrame;

  /// No description provided for @stopMarkedVisited.
  ///
  /// In en, this message translates to:
  /// **'Marked visited for the trip.'**
  String get stopMarkedVisited;

  /// No description provided for @stopUnmarkedVisited.
  ///
  /// In en, this message translates to:
  /// **'No longer marked visited.'**
  String get stopUnmarkedVisited;

  /// No description provided for @stopMarkedVisitedAndAdded.
  ///
  /// In en, this message translates to:
  /// **'Marked visited for the trip, and added to your visits.'**
  String get stopMarkedVisitedAndAdded;

  /// No description provided for @stopRenameTitle.
  ///
  /// In en, this message translates to:
  /// **'Rename this stop'**
  String get stopRenameTitle;

  /// No description provided for @stopRenamed.
  ///
  /// In en, this message translates to:
  /// **'Renamed to {name}. Your library keeps its own name.'**
  String stopRenamed(String name);

  /// No description provided for @stopTookOutOfGroup.
  ///
  /// In en, this message translates to:
  /// **'Took {name} out of {group}.'**
  String stopTookOutOfGroup(String name, String group);

  /// No description provided for @stopMovedToBacklog.
  ///
  /// In en, this message translates to:
  /// **'Moved {name} to the backlog.'**
  String stopMovedToBacklog(String name);

  /// No description provided for @stopRemoveTitle.
  ///
  /// In en, this message translates to:
  /// **'Remove “{name}”?'**
  String stopRemoveTitle(String name);

  /// No description provided for @stopRemoveBody.
  ///
  /// In en, this message translates to:
  /// **'It goes for everyone in the trip. Your library is not changed.'**
  String get stopRemoveBody;

  /// No description provided for @stopRemoveBodyOnDay.
  ///
  /// In en, this message translates to:
  /// **'It goes for everyone in the trip, and comes off {day}. Your library is not changed.'**
  String stopRemoveBodyOnDay(String day);

  /// No description provided for @stopRemoved.
  ///
  /// In en, this message translates to:
  /// **'Removed {name}.'**
  String stopRemoved(String name);

  /// No description provided for @stopAddedToDay.
  ///
  /// In en, this message translates to:
  /// **'Added {name} to {day}.'**
  String stopAddedToDay(String name, String day);

  /// No description provided for @stopMovedToDay.
  ///
  /// In en, this message translates to:
  /// **'Moved {name} to {day}.'**
  String stopMovedToDay(String name, String day);

  /// Chip that adds a label (anime, tag or region) to a stop in edit mode.
  ///
  /// In en, this message translates to:
  /// **'Label'**
  String get stopLabel;

  /// Heading of the section showing the stop's day, times and visited state.
  ///
  /// In en, this message translates to:
  /// **'Plan'**
  String get stopPlan;

  /// No description provided for @stopBacklogHint.
  ///
  /// In en, this message translates to:
  /// **'Not on a day yet. It waits in the backlog.'**
  String get stopBacklogHint;

  /// No description provided for @stopMinutes.
  ///
  /// In en, this message translates to:
  /// **'{minutes} min'**
  String stopMinutes(int minutes);

  /// After a start time: the user set this time, so it doesn't follow the stop before.
  ///
  /// In en, this message translates to:
  /// **'fixed'**
  String get stopFixed;

  /// No description provided for @stopVisitedFooter.
  ///
  /// In en, this message translates to:
  /// **'Marking it visited shows for everyone in the trip, and also adds a visit to your own history.'**
  String get stopVisitedFooter;

  /// No description provided for @stopFirstOfDay.
  ///
  /// In en, this message translates to:
  /// **'First stop of the day'**
  String get stopFirstOfDay;

  /// No description provided for @stopAfter.
  ///
  /// In en, this message translates to:
  /// **'After {name}'**
  String stopAfter(String name);

  /// No description provided for @stopAfterWithTravel.
  ///
  /// In en, this message translates to:
  /// **'After {name} · {minutes} min on the way'**
  String stopAfterWithTravel(String name, int minutes);

  /// No description provided for @stopVisited.
  ///
  /// In en, this message translates to:
  /// **'Visited'**
  String get stopVisited;

  /// No description provided for @stopMarkVisited.
  ///
  /// In en, this message translates to:
  /// **'Mark visited'**
  String get stopMarkVisited;

  /// No description provided for @stopTime.
  ///
  /// In en, this message translates to:
  /// **'Time'**
  String get stopTime;

  /// No description provided for @stopAddTime.
  ///
  /// In en, this message translates to:
  /// **'Add time (optional)'**
  String get stopAddTime;

  /// No description provided for @stopStarts.
  ///
  /// In en, this message translates to:
  /// **'Starts'**
  String get stopStarts;

  /// No description provided for @stopChangeTime.
  ///
  /// In en, this message translates to:
  /// **'Change time'**
  String get stopChangeTime;

  /// No description provided for @stopSetTime.
  ///
  /// In en, this message translates to:
  /// **'Set a time'**
  String get stopSetTime;

  /// No description provided for @stopStay.
  ///
  /// In en, this message translates to:
  /// **'Stay'**
  String get stopStay;

  /// No description provided for @stopShorter.
  ///
  /// In en, this message translates to:
  /// **'5 minutes shorter'**
  String get stopShorter;

  /// No description provided for @stopLonger.
  ///
  /// In en, this message translates to:
  /// **'5 minutes longer'**
  String get stopLonger;

  /// Row label: minutes of travel from this stop to the next one.
  ///
  /// In en, this message translates to:
  /// **'Travel on'**
  String get stopTravelOn;

  /// No description provided for @stopLessTravel.
  ///
  /// In en, this message translates to:
  /// **'5 minutes less travel'**
  String get stopLessTravel;

  /// No description provided for @stopMoreTravel.
  ///
  /// In en, this message translates to:
  /// **'5 minutes more travel'**
  String get stopMoreTravel;

  /// No description provided for @stopConflict.
  ///
  /// In en, this message translates to:
  /// **'Starts before the stop before it is done ({time}).'**
  String stopConflict(String time);

  /// No description provided for @stopNotInLibrary.
  ///
  /// In en, this message translates to:
  /// **'Not in your library'**
  String get stopNotInLibrary;

  /// No description provided for @stopNotInLibraryBody.
  ///
  /// In en, this message translates to:
  /// **'Save this spot to your library for a note, visits and photos of your own, in every trip. The trip keeps its own copy either way.'**
  String get stopNotInLibraryBody;

  /// Saves every stop of the trip that isn't in the library; count is always 2 or more.
  ///
  /// In en, this message translates to:
  /// **'Save all {count}'**
  String stopSaveAll(int count);

  /// No description provided for @stopSaveToMyLibrary.
  ///
  /// In en, this message translates to:
  /// **'Save to my library'**
  String get stopSaveToMyLibrary;

  /// No description provided for @stopInLibrary.
  ///
  /// In en, this message translates to:
  /// **'In your library'**
  String get stopInLibrary;

  /// No description provided for @stopInLibraryBody.
  ///
  /// In en, this message translates to:
  /// **'Your note, visits and photos belong to your place, so they follow you to every trip.'**
  String get stopInLibraryBody;

  /// No description provided for @stopOpenMyPlace.
  ///
  /// In en, this message translates to:
  /// **'Open my place'**
  String get stopOpenMyPlace;

  /// No description provided for @newSpotLinkNoLocation.
  ///
  /// In en, this message translates to:
  /// **'That link has no location in it. Share the place from Google Maps and paste that link.'**
  String get newSpotLinkNoLocation;

  /// No description provided for @newSpotNothingFound.
  ///
  /// In en, this message translates to:
  /// **'Nothing found for “{query}”. Try the name in Japanese, or paste a Google Maps link.'**
  String newSpotNothingFound(String query);

  /// No description provided for @newSpotSearchCredit.
  ///
  /// In en, this message translates to:
  /// **'Search by Nominatim · data © OpenStreetMap contributors'**
  String get newSpotSearchCredit;

  /// No description provided for @newSpotSearchFailed.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t search right now. Check the connection and try again.'**
  String get newSpotSearchFailed;

  /// No description provided for @newSpotMovedPin.
  ///
  /// In en, this message translates to:
  /// **'Moved the pin.'**
  String get newSpotMovedPin;

  /// No description provided for @newSpotDuplicateTitle.
  ///
  /// In en, this message translates to:
  /// **'“{name}” is already in your library'**
  String newSpotDuplicateTitle(String name);

  /// No description provided for @newSpotDuplicateOpen.
  ///
  /// In en, this message translates to:
  /// **'It is {meters} m from this pin. Open it instead of adding a second one?'**
  String newSpotDuplicateOpen(int meters);

  /// No description provided for @newSpotDuplicateUse.
  ///
  /// In en, this message translates to:
  /// **'It is {meters} m from this pin. Add it to the trip instead of a new spot?'**
  String newSpotDuplicateUse(int meters);

  /// No description provided for @newSpotAddNew.
  ///
  /// In en, this message translates to:
  /// **'Add a new one'**
  String get newSpotAddNew;

  /// No description provided for @newSpotOpenIt.
  ///
  /// In en, this message translates to:
  /// **'Open it'**
  String get newSpotOpenIt;

  /// No description provided for @newSpotUseIt.
  ///
  /// In en, this message translates to:
  /// **'Use it'**
  String get newSpotUseIt;

  /// No description provided for @newSpotAddedFromLibrary.
  ///
  /// In en, this message translates to:
  /// **'Added {name} from your library.'**
  String newSpotAddedFromLibrary(String name);

  /// No description provided for @newSpotLocationOff.
  ///
  /// In en, this message translates to:
  /// **'Location is turned off on this device.'**
  String get newSpotLocationOff;

  /// No description provided for @newSpotAllowLocation.
  ///
  /// In en, this message translates to:
  /// **'Allow location access to use your position.'**
  String get newSpotAllowLocation;

  /// No description provided for @newSpotNoFix.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t find your position. Try again in the open.'**
  String get newSpotNoFix;

  /// No description provided for @newSpotLocateFailed.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t find your position: {error}'**
  String newSpotLocateFailed(String error);

  /// No description provided for @newSpotPlaceNameRequired.
  ///
  /// In en, this message translates to:
  /// **'Give the place a name.'**
  String get newSpotPlaceNameRequired;

  /// No description provided for @newSpotSpotNameRequired.
  ///
  /// In en, this message translates to:
  /// **'Give the spot a name.'**
  String get newSpotSpotNameRequired;

  /// No description provided for @newSpotAdded.
  ///
  /// In en, this message translates to:
  /// **'Added {name}.'**
  String newSpotAdded(String name);

  /// No description provided for @newSpotAddFailed.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t add the spot: {error}'**
  String newSpotAddFailed(String error);

  /// No description provided for @newSpotSavedToLibrary.
  ///
  /// In en, this message translates to:
  /// **'Saved {name} to your library.'**
  String newSpotSavedToLibrary(String name);

  /// No description provided for @newSpotSaveFailed.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t save the place: {error}'**
  String newSpotSaveFailed(String error);

  /// No description provided for @newSpotTitleMove.
  ///
  /// In en, this message translates to:
  /// **'Move the pin'**
  String get newSpotTitleMove;

  /// No description provided for @newSpotTitleSpot.
  ///
  /// In en, this message translates to:
  /// **'New spot'**
  String get newSpotTitleSpot;

  /// No description provided for @newSpotTitlePlace.
  ///
  /// In en, this message translates to:
  /// **'New place'**
  String get newSpotTitlePlace;

  /// No description provided for @newSpotSearchHint.
  ///
  /// In en, this message translates to:
  /// **'Search a place, or paste a Google Maps link'**
  String get newSpotSearchHint;

  /// No description provided for @newSpotUseMyLocation.
  ///
  /// In en, this message translates to:
  /// **'Use my location'**
  String get newSpotUseMyLocation;

  /// No description provided for @newSpotPinAt.
  ///
  /// In en, this message translates to:
  /// **'Move the map so the pin sits on the spot. Pin at {lat}, {lng}'**
  String newSpotPinAt(String lat, String lng);

  /// No description provided for @newSpotName.
  ///
  /// In en, this message translates to:
  /// **'Name'**
  String get newSpotName;

  /// No description provided for @newSpotAddressOptional.
  ///
  /// In en, this message translates to:
  /// **'Address (optional)'**
  String get newSpotAddressOptional;

  /// No description provided for @newSpotNotesOptional.
  ///
  /// In en, this message translates to:
  /// **'Notes (optional)'**
  String get newSpotNotesOptional;

  /// No description provided for @newSpotSaveLocation.
  ///
  /// In en, this message translates to:
  /// **'Save location'**
  String get newSpotSaveLocation;

  /// No description provided for @newSpotAddToTrip.
  ///
  /// In en, this message translates to:
  /// **'Add to trip'**
  String get newSpotAddToTrip;

  /// No description provided for @newSpotSaveToLibrary.
  ///
  /// In en, this message translates to:
  /// **'Save to library'**
  String get newSpotSaveToLibrary;

  /// No description provided for @libraryPickerAdded.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{Added 1 stop.} other{Added {count} stops.}}'**
  String libraryPickerAdded(int count);

  /// No description provided for @libraryPickerAddFailed.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t add the stops: {error}'**
  String libraryPickerAddFailed(String error);

  /// No description provided for @libraryPickerTitle.
  ///
  /// In en, this message translates to:
  /// **'Add from library'**
  String get libraryPickerTitle;

  /// No description provided for @libraryPickerLoadFailed.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t load your library: {error}'**
  String libraryPickerLoadFailed(String error);

  /// No description provided for @libraryPickerEmpty.
  ///
  /// In en, this message translates to:
  /// **'Your library is empty. Places you save show up here, so you can add them to any trip. For now, add a new spot from the map instead.'**
  String get libraryPickerEmpty;

  /// No description provided for @libraryPickerSearchHint.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{Search 1 place} other{Search {count} places}}'**
  String libraryPickerSearchHint(int count);

  /// No description provided for @libraryPickerAlreadyAgain.
  ///
  /// In en, this message translates to:
  /// **'Already in this trip, added again as a second stop'**
  String get libraryPickerAlreadyAgain;

  /// No description provided for @libraryPickerAlready.
  ///
  /// In en, this message translates to:
  /// **'Already in this trip'**
  String get libraryPickerAlready;

  /// No description provided for @libraryPickerSavedPlace.
  ///
  /// In en, this message translates to:
  /// **'Saved place'**
  String get libraryPickerSavedPlace;

  /// No description provided for @libraryPickerAddTo.
  ///
  /// In en, this message translates to:
  /// **'Add to:'**
  String get libraryPickerAddTo;

  /// Choice: add the picked places to the trip without putting them on a day.
  ///
  /// In en, this message translates to:
  /// **'Backlog'**
  String get libraryPickerBacklog;

  /// No description provided for @libraryPickerPick.
  ///
  /// In en, this message translates to:
  /// **'Pick places to add'**
  String get libraryPickerPick;

  /// No description provided for @libraryPickerAddStops.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{Add 1 stop} other{Add {count} stops}}'**
  String libraryPickerAddStops(int count);

  /// No description provided for @framesPackErrorListMissing.
  ///
  /// In en, this message translates to:
  /// **'This frame pack is damaged: its frame list is missing.'**
  String get framesPackErrorListMissing;

  /// No description provided for @framesPackErrorListUnreadable.
  ///
  /// In en, this message translates to:
  /// **'This frame pack is damaged: its frame list is unreadable.'**
  String get framesPackErrorListUnreadable;

  /// No description provided for @framesPackErrorTripGone.
  ///
  /// In en, this message translates to:
  /// **'This trip is no longer available.'**
  String get framesPackErrorTripGone;

  /// No description provided for @framesPackErrorNotAPack.
  ///
  /// In en, this message translates to:
  /// **'This file isn\'t a trip frames pack from this app.'**
  String get framesPackErrorNotAPack;

  /// No description provided for @framesPackErrorNewerVersion.
  ///
  /// In en, this message translates to:
  /// **'This frame pack is from a newer version of the app. Update the app, then try again.'**
  String get framesPackErrorNewerVersion;

  /// No description provided for @framesPackErrorInvalid.
  ///
  /// In en, this message translates to:
  /// **'This file isn\'t a valid trip frames pack.'**
  String get framesPackErrorInvalid;

  /// No description provided for @framesPackNotOnWebTitle.
  ///
  /// In en, this message translates to:
  /// **'Not available on Web'**
  String get framesPackNotOnWebTitle;

  /// No description provided for @framesPackShareNotOnWeb.
  ///
  /// In en, this message translates to:
  /// **'Sharing offline frame pack files requires the mobile or desktop app. Use Google Drive sync instead.'**
  String get framesPackShareNotOnWeb;

  /// No description provided for @framesPackImportNotOnWeb.
  ///
  /// In en, this message translates to:
  /// **'Importing offline frame pack files requires the mobile or desktop app.'**
  String get framesPackImportNotOnWeb;

  /// No description provided for @framesPackCantPrepare.
  ///
  /// In en, this message translates to:
  /// **'Can\'t prepare frames pack'**
  String get framesPackCantPrepare;

  /// No description provided for @framesPackCantRead.
  ///
  /// In en, this message translates to:
  /// **'Can\'t read this frame pack'**
  String get framesPackCantRead;

  /// No description provided for @framesPackNoLocalTitle.
  ///
  /// In en, this message translates to:
  /// **'No local-only frames'**
  String get framesPackNoLocalTitle;

  /// No description provided for @framesPackAllLinked.
  ///
  /// In en, this message translates to:
  /// **'Every frame in \"{trip}\" already has an image link or is not on this device.'**
  String framesPackAllLinked(String trip);

  /// No description provided for @framesPackShareLocal.
  ///
  /// In en, this message translates to:
  /// **'Share local frames'**
  String get framesPackShareLocal;

  /// Share local frames dialog. frames = framesPackFrames, stops = framesPackStops, size like "3.2 MB".
  ///
  /// In en, this message translates to:
  /// **'{frames} across {stops}, about {size}.\n\nOnly frames stored on this device without an image link are included. Send the file to your trip members so they can import them.'**
  String framesPackShareBody(String frames, String stops, String size);

  /// No description provided for @framesPackFrames.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 frame} other{{count} frames}}'**
  String framesPackFrames(int count);

  /// No description provided for @framesPackStops.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 stop} other{{count} stops}}'**
  String framesPackStops(int count);

  /// No description provided for @framesPackExportShare.
  ///
  /// In en, this message translates to:
  /// **'Export & share'**
  String get framesPackExportShare;

  /// No description provided for @framesPackPacking.
  ///
  /// In en, this message translates to:
  /// **'Packing frames'**
  String get framesPackPacking;

  /// No description provided for @framesPackExportFailed.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t export frames'**
  String get framesPackExportFailed;

  /// No description provided for @framesPackImportTitle.
  ///
  /// In en, this message translates to:
  /// **'Import local frames?'**
  String get framesPackImportTitle;

  /// No description provided for @framesPackImportFrom.
  ///
  /// In en, this message translates to:
  /// **'From \"{trip}\": {frames} for {stops}.'**
  String framesPackImportFrom(String trip, String frames, String stops);

  /// date is a formatted date with weekday and year.
  ///
  /// In en, this message translates to:
  /// **'Exported on {date} from \"{trip}\": {frames} for {stops}.'**
  String framesPackImportFromDated(
    String date,
    String trip,
    String frames,
    String stops,
  );

  /// No description provided for @framesPackImportOtherTrip.
  ///
  /// In en, this message translates to:
  /// **'Note: this pack was exported from a different trip; only matching spots in \"{trip}\" will be updated.'**
  String framesPackImportOtherTrip(String trip);

  /// No description provided for @framesPackImportKeeps.
  ///
  /// In en, this message translates to:
  /// **'Existing frames stay untouched and duplicates are skipped.'**
  String get framesPackImportKeeps;

  /// No description provided for @framesPackImport.
  ///
  /// In en, this message translates to:
  /// **'Import'**
  String get framesPackImport;

  /// No description provided for @framesPackImporting.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{Importing 1 frame in the background.} other{Importing {count} frames in the background.}}'**
  String framesPackImporting(int count);

  /// No description provided for @framesPackCannotSyncTitle.
  ///
  /// In en, this message translates to:
  /// **'Cannot sync to trip'**
  String get framesPackCannotSyncTitle;

  /// No description provided for @framesPackCannotSync.
  ///
  /// In en, this message translates to:
  /// **'Only owners and editors of a shared trip can sync frames via Google Drive.'**
  String get framesPackCannotSync;

  /// No description provided for @framesPackSignInTitle.
  ///
  /// In en, this message translates to:
  /// **'Sign in required'**
  String get framesPackSignInTitle;

  /// No description provided for @framesPackSignInToSync.
  ///
  /// In en, this message translates to:
  /// **'Please sign in with Google before syncing frames through Google Drive.'**
  String get framesPackSignInToSync;

  /// No description provided for @framesPackAlreadyUploading.
  ///
  /// In en, this message translates to:
  /// **'Already uploading the frames of \"{trip}\".'**
  String framesPackAlreadyUploading(String trip);

  /// No description provided for @framesPackAllSyncedTitle.
  ///
  /// In en, this message translates to:
  /// **'All frames synced'**
  String get framesPackAllSyncedTitle;

  /// No description provided for @framesPackSyncTitle.
  ///
  /// In en, this message translates to:
  /// **'Sync via my Google Drive'**
  String get framesPackSyncTitle;

  /// No description provided for @framesPackRelinked.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 frame\'s Drive link no longer works, so it is uploaded again.} other{{count} frames\' Drive links no longer work, so they are uploaded again.}}'**
  String framesPackRelinked(int count);

  /// folder is the app folder name in Google Drive.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 local frame in \"{trip}\" will be shared with trip members. A small frame (up to 800 px) that is the same image as an Anitabi scene already on this phone uses that Anitabi link. The rest are uploaded to a folder for this trip in \"{folder}\" in your own Google Drive, shared as \"anyone with the link can view\" so trip members can load them.} other{{count} local frames in \"{trip}\" will be shared with trip members. A small frame (up to 800 px) that is the same image as an Anitabi scene already on this phone uses that Anitabi link. The rest are uploaded to a folder for this trip in \"{folder}\" in your own Google Drive, shared as \"anyone with the link can view\" so trip members can load them.}}'**
  String framesPackSyncBody(int count, String trip, String folder);

  /// No description provided for @framesPackLinkPrivacy.
  ///
  /// In en, this message translates to:
  /// **'Anyone holding a link can view that image (or, with the folder\'s link, the trip\'s folder). Trip Planner uses the drive.file permission and only accesses files it creates.'**
  String get framesPackLinkPrivacy;

  /// No description provided for @framesPackLinkPrivacyShort.
  ///
  /// In en, this message translates to:
  /// **'Anyone holding a link can view that image (or, with the folder\'s link, the trip\'s folder). Trip Planner uses drive.file and only accesses files it creates.'**
  String get framesPackLinkPrivacyShort;

  /// Same text as driveRemovalHint in the sync feature.
  ///
  /// In en, this message translates to:
  /// **'The files stay in your Google Drive until you remove them: in the trip\'s Members tab (Remove my frames from Google Drive) or in Settings. Deleting, unsharing or leaving the trip removes them too.'**
  String get framesPackDriveRemovalHint;

  /// No description provided for @framesPackSyncBackground.
  ///
  /// In en, this message translates to:
  /// **'The upload runs in the background: you can keep using the app, switch apps or turn the screen off.'**
  String get framesPackSyncBackground;

  /// No description provided for @framesPackUploadQuality.
  ///
  /// In en, this message translates to:
  /// **'Upload quality'**
  String get framesPackUploadQuality;

  /// No description provided for @framesPackUploadSync.
  ///
  /// In en, this message translates to:
  /// **'Upload & sync'**
  String get framesPackUploadSync;

  /// No description provided for @framesPackDriveConnectFailed.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t connect to Google Drive'**
  String get framesPackDriveConnectFailed;

  /// No description provided for @framesPackUploading.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{Uploading 1 frame to Google Drive in the background.} other{Uploading {count} frames to Google Drive in the background.}}'**
  String framesPackUploading(int count);

  /// No description provided for @framesPackCheckingLinks.
  ///
  /// In en, this message translates to:
  /// **'Checking shared links'**
  String get framesPackCheckingLinks;

  /// No description provided for @framesPackCheckedLinks.
  ///
  /// In en, this message translates to:
  /// **'Checked {done} of {total} Drive links. Frames whose file is gone from Drive will be uploaded again.'**
  String framesPackCheckedLinks(int done, int total);

  /// No description provided for @framesPackAlreadyDownloading.
  ///
  /// In en, this message translates to:
  /// **'Already downloading the frames of \"{trip}\".'**
  String framesPackAlreadyDownloading(String trip);

  /// No description provided for @framesPackAllOnPhone.
  ///
  /// In en, this message translates to:
  /// **'Every frame in \"{trip}\" is already on this phone.'**
  String framesPackAllOnPhone(String trip);

  /// No description provided for @framesPackDownloading.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{Downloading 1 frame in the background.} other{Downloading {count} frames in the background.}}'**
  String framesPackDownloading(int count);

  /// No description provided for @framesPackCannotUploadTitle.
  ///
  /// In en, this message translates to:
  /// **'Cannot upload to trip'**
  String get framesPackCannotUploadTitle;

  /// No description provided for @framesPackCannotUpload.
  ///
  /// In en, this message translates to:
  /// **'Only owners and editors of a shared trip can upload frames via Google Drive.'**
  String get framesPackCannotUpload;

  /// No description provided for @framesPackSignInToUpload.
  ///
  /// In en, this message translates to:
  /// **'Please sign in with Google before uploading frames to Google Drive.'**
  String get framesPackSignInToUpload;

  /// No description provided for @framesPackUploadTitle.
  ///
  /// In en, this message translates to:
  /// **'Upload via my Google Drive'**
  String get framesPackUploadTitle;

  /// No description provided for @framesPackUploadBody.
  ///
  /// In en, this message translates to:
  /// **'Selected photos will be uploaded to a folder for this trip in \"{folder}\" in your own Google Drive, shared as \"anyone with the link can view\" so trip members can see them.'**
  String framesPackUploadBody(String folder);

  /// No description provided for @framesPackChoosePhotos.
  ///
  /// In en, this message translates to:
  /// **'Choose photos'**
  String get framesPackChoosePhotos;

  /// No description provided for @tripMembersLoadFailed.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t load who\'s in this trip: {error}'**
  String tripMembersLoadFailed(String error);

  /// No description provided for @tripMembersSignedOut.
  ///
  /// In en, this message translates to:
  /// **'You\'re signed out. Sign in to sync this trip, see who\'s in it, or leave it.'**
  String get tripMembersSignedOut;

  /// No description provided for @tripMembersPlanTogether.
  ///
  /// In en, this message translates to:
  /// **'Plan this trip together'**
  String get tripMembersPlanTogether;

  /// No description provided for @tripMembersPlanTogetherBody.
  ///
  /// In en, this message translates to:
  /// **'Invite friends with a link, a QR code or a 6-letter code. You choose whether they can edit or only view.'**
  String get tripMembersPlanTogetherBody;

  /// No description provided for @tripMembersInvitePeople.
  ///
  /// In en, this message translates to:
  /// **'Invite people'**
  String get tripMembersInvitePeople;

  /// No description provided for @tripMembersSharedWithTrip.
  ///
  /// In en, this message translates to:
  /// **'Shared with the trip'**
  String get tripMembersSharedWithTrip;

  /// No description provided for @tripMembersSharedDaysStops.
  ///
  /// In en, this message translates to:
  /// **'Days and stops'**
  String get tripMembersSharedDaysStops;

  /// No description provided for @tripMembersSharedTimes.
  ///
  /// In en, this message translates to:
  /// **'Times and travel'**
  String get tripMembersSharedTimes;

  /// No description provided for @tripMembersSharedTripNotes.
  ///
  /// In en, this message translates to:
  /// **'Trip notes'**
  String get tripMembersSharedTripNotes;

  /// No description provided for @tripMembersSharedSpotFacts.
  ///
  /// In en, this message translates to:
  /// **'Spot facts'**
  String get tripMembersSharedSpotFacts;

  /// No description provided for @tripMembersOnlyYou.
  ///
  /// In en, this message translates to:
  /// **'Only you'**
  String get tripMembersOnlyYou;

  /// No description provided for @tripMembersPrivateLibrary.
  ///
  /// In en, this message translates to:
  /// **'Your library'**
  String get tripMembersPrivateLibrary;

  /// No description provided for @tripMembersPrivateNotes.
  ///
  /// In en, this message translates to:
  /// **'My notes'**
  String get tripMembersPrivateNotes;

  /// No description provided for @tripMembersPrivatePhotos.
  ///
  /// In en, this message translates to:
  /// **'Photos, visits & gallery frames'**
  String get tripMembersPrivatePhotos;

  /// No description provided for @tripMembersPeopleCount.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 person} other{{count} people}}'**
  String tripMembersPeopleCount(int count);

  /// No description provided for @tripMembersInvite.
  ///
  /// In en, this message translates to:
  /// **'Invite'**
  String get tripMembersInvite;

  /// No description provided for @tripMembersStopSharing.
  ///
  /// In en, this message translates to:
  /// **'Stop sharing'**
  String get tripMembersStopSharing;

  /// No description provided for @tripMembersLeaveTrip.
  ///
  /// In en, this message translates to:
  /// **'Leave trip'**
  String get tripMembersLeaveTrip;

  /// No description provided for @tripMembersLeaveNote.
  ///
  /// In en, this message translates to:
  /// **'You keep your own copy of the trip, as it is when you leave. It just stops syncing.'**
  String get tripMembersLeaveNote;

  /// No description provided for @tripMembersStopSharingTitle.
  ///
  /// In en, this message translates to:
  /// **'Stop sharing {trip}?'**
  String tripMembersStopSharingTitle(String trip);

  /// Start of an error message; tripMembersError* adds the reason.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t stop sharing'**
  String get tripMembersFailStopSharing;

  /// No description provided for @tripMembersGalleryFrames.
  ///
  /// In en, this message translates to:
  /// **'Custom gallery frames'**
  String get tripMembersGalleryFrames;

  /// No description provided for @tripMembersGalleryFramesEditor.
  ///
  /// In en, this message translates to:
  /// **'Gallery frames stay on each phone to avoid Firebase Storage egress fees. Sync them through your own Google Drive, or share a compact frames file offline.'**
  String get tripMembersGalleryFramesEditor;

  /// No description provided for @tripMembersGalleryFramesViewer.
  ///
  /// In en, this message translates to:
  /// **'Gallery frames stay on each phone. Import a frames file shared by another trip member, or share your own local frames offline.'**
  String get tripMembersGalleryFramesViewer;

  /// No description provided for @tripMembersFramesNotOnDrive.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 frame on this phone isn\'t on Google Drive yet.} other{{count} frames on this phone aren\'t on Google Drive yet.}}'**
  String tripMembersFramesNotOnDrive(int count);

  /// No description provided for @tripMembersRemoveFromDrive.
  ///
  /// In en, this message translates to:
  /// **'Remove my frames from Google Drive'**
  String get tripMembersRemoveFromDrive;

  /// No description provided for @tripMembersDownloadCount.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{Download 1 frame for offline} other{Download {count} frames for offline}}'**
  String tripMembersDownloadCount(int count);

  /// No description provided for @tripMembersDownloadFrames.
  ///
  /// In en, this message translates to:
  /// **'Download frames for offline'**
  String get tripMembersDownloadFrames;

  /// No description provided for @tripMembersImportFrames.
  ///
  /// In en, this message translates to:
  /// **'Import local frames'**
  String get tripMembersImportFrames;

  /// No description provided for @tripMembersLeaveTitle.
  ///
  /// In en, this message translates to:
  /// **'Leave {trip}?'**
  String tripMembersLeaveTitle(String trip);

  /// No description provided for @tripMembersLeaveBody.
  ///
  /// In en, this message translates to:
  /// **'You keep your own copy of the trip, as it is when you leave. It just stops syncing. To join again, you need a new invite.'**
  String get tripMembersLeaveBody;

  /// No description provided for @tripMembersLeave.
  ///
  /// In en, this message translates to:
  /// **'Leave'**
  String get tripMembersLeave;

  /// No description provided for @tripMembersFailLeave.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t leave the trip'**
  String get tripMembersFailLeave;

  /// No description provided for @tripMembersLeft.
  ///
  /// In en, this message translates to:
  /// **'You left {trip}. Your copy is still here.'**
  String tripMembersLeft(String trip);

  /// No description provided for @tripMembersNobodyJoined.
  ///
  /// In en, this message translates to:
  /// **'Nobody else has joined, so it just becomes private again.'**
  String get tripMembersNobodyJoined;

  /// A list of member names: names = all but the last, joined with tripMembersNameSeparator.
  ///
  /// In en, this message translates to:
  /// **'{names} and {last}'**
  String tripMembersNameList(String names, String last);

  /// Separator between member names in a list.
  ///
  /// In en, this message translates to:
  /// **', '**
  String get tripMembersNameSeparator;

  /// Under the Stop sharing button. who = member name(s), count = how many.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{{who} keeps their own copy of the trip, as it is then. It just stops syncing.} other{{who} keep their own copy of the trip, as it is then. It just stops syncing.}}'**
  String tripMembersKeepCopyThen(int count, String who);

  /// In the Stop sharing confirmation. who = member name(s), count = how many.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{{who} keeps their own copy of the trip, as it is now. It just stops syncing.} other{{who} keep their own copy of the trip, as it is now. It just stops syncing.}}'**
  String tripMembersKeepCopyNow(int count, String who);

  /// No description provided for @tripMembersRoleOwner.
  ///
  /// In en, this message translates to:
  /// **'Owner'**
  String get tripMembersRoleOwner;

  /// No description provided for @tripMembersRoleEditor.
  ///
  /// In en, this message translates to:
  /// **'Can edit'**
  String get tripMembersRoleEditor;

  /// No description provided for @tripMembersRoleViewer.
  ///
  /// In en, this message translates to:
  /// **'Can view'**
  String get tripMembersRoleViewer;

  /// The user in the member list.
  ///
  /// In en, this message translates to:
  /// **'You'**
  String get tripMembersYou;

  /// No description provided for @tripMembersChangeRole.
  ///
  /// In en, this message translates to:
  /// **'Change what {name} can do'**
  String tripMembersChangeRole(String name);

  /// No description provided for @tripMembersMakeViewOnly.
  ///
  /// In en, this message translates to:
  /// **'Make view only'**
  String get tripMembersMakeViewOnly;

  /// No description provided for @tripMembersAllowEditing.
  ///
  /// In en, this message translates to:
  /// **'Allow editing'**
  String get tripMembersAllowEditing;

  /// No description provided for @tripMembersMakeOwner.
  ///
  /// In en, this message translates to:
  /// **'Make owner'**
  String get tripMembersMakeOwner;

  /// No description provided for @tripMembersRemoveFromTrip.
  ///
  /// In en, this message translates to:
  /// **'Remove from trip'**
  String get tripMembersRemoveFromTrip;

  /// No description provided for @tripMembersFailChangeRole.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t change what {name} can do'**
  String tripMembersFailChangeRole(String name);

  /// No description provided for @tripMembersMakeOwnerTitle.
  ///
  /// In en, this message translates to:
  /// **'Make {name} the owner?'**
  String tripMembersMakeOwnerTitle(String name);

  /// No description provided for @tripMembersMakeOwnerBody.
  ///
  /// In en, this message translates to:
  /// **'{name} can then invite people, change what the others can do, and stop sharing. You stay in the trip and can still edit it.'**
  String tripMembersMakeOwnerBody(String name);

  /// No description provided for @tripMembersFailMakeOwner.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t make {name} the owner'**
  String tripMembersFailMakeOwner(String name);

  /// No description provided for @tripMembersRemoveTitle.
  ///
  /// In en, this message translates to:
  /// **'Remove {name} from the trip?'**
  String tripMembersRemoveTitle(String name);

  /// No description provided for @tripMembersRemoveBody.
  ///
  /// In en, this message translates to:
  /// **'{name} keeps a copy of the trip as it is now, but it stops syncing.'**
  String tripMembersRemoveBody(String name);

  /// No description provided for @tripMembersFailRemove.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t remove {name}'**
  String tripMembersFailRemove(String name);

  /// No description provided for @tripMembersInvitesLoadFailed.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t load your invites.'**
  String get tripMembersInvitesLoadFailed;

  /// No description provided for @tripMembersInvites.
  ///
  /// In en, this message translates to:
  /// **'Invites'**
  String get tripMembersInvites;

  /// No description provided for @tripMembersInviteUntil.
  ///
  /// In en, this message translates to:
  /// **'{role} · until {date}'**
  String tripMembersInviteUntil(String role, String date);

  /// No description provided for @tripMembersFailStopInvite.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t stop the invite'**
  String get tripMembersFailStopInvite;

  /// Button that stops an open invite.
  ///
  /// In en, this message translates to:
  /// **'Stop'**
  String get tripMembersStopInvite;

  /// failed is a tripMembersFail* message, such as "Couldn't stop sharing".
  ///
  /// In en, this message translates to:
  /// **'{failed}. You seem to be offline, and it needs a connection.'**
  String tripMembersErrorOffline(String failed);

  /// No description provided for @tripMembersErrorTimeout.
  ///
  /// In en, this message translates to:
  /// **'{failed}. The server didn\'t answer, so check your connection and try again.'**
  String tripMembersErrorTimeout(String failed);

  /// No description provided for @tripMembersErrorDenied.
  ///
  /// In en, this message translates to:
  /// **'{failed}. Your account isn\'t allowed to do that in this trip.'**
  String tripMembersErrorDenied(String failed);

  /// No description provided for @tripMembersErrorOther.
  ///
  /// In en, this message translates to:
  /// **'{failed}: {error}'**
  String tripMembersErrorOther(String failed, String error);

  /// No description provided for @plannerStopCount.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 stop} other{{count} stops}}'**
  String plannerStopCount(int count);

  /// A day kept aside, not yet part of the trip dates.
  ///
  /// In en, this message translates to:
  /// **'Backup day'**
  String get plannerBackupDay;

  /// No description provided for @plannerBackupTitled.
  ///
  /// In en, this message translates to:
  /// **'Backup · {title}'**
  String plannerBackupTitled(String title);

  /// No description provided for @plannerBackup.
  ///
  /// In en, this message translates to:
  /// **'Backup'**
  String get plannerBackup;

  /// No description provided for @plannerFreeDaysBefore.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{After 1 free day} other{After {count} free days}}'**
  String plannerFreeDaysBefore(int count);

  /// No description provided for @plannerNothingPlannedYet.
  ///
  /// In en, this message translates to:
  /// **'Nothing planned yet'**
  String get plannerNothingPlannedYet;

  /// Backlog = the trip's stops that are on no day yet.
  ///
  /// In en, this message translates to:
  /// **'Add from backlog'**
  String get plannerAddFromBacklog;

  /// No description provided for @plannerRemoveDay.
  ///
  /// In en, this message translates to:
  /// **'Remove this day'**
  String get plannerRemoveDay;

  /// No description provided for @plannerAddStopsToDay.
  ///
  /// In en, this message translates to:
  /// **'Add stops to this day'**
  String get plannerAddStopsToDay;

  /// No description provided for @plannerAddStopsHint.
  ///
  /// In en, this message translates to:
  /// **'Add places now — dates and times are optional.'**
  String get plannerAddStopsHint;

  /// No description provided for @plannerNothingPlannedForDay.
  ///
  /// In en, this message translates to:
  /// **'Nothing planned for this day yet.'**
  String get plannerNothingPlannedForDay;

  /// No description provided for @plannerPinnedDate.
  ///
  /// In en, this message translates to:
  /// **'Pinned date'**
  String get plannerPinnedDate;

  /// No description provided for @plannerPinDay.
  ///
  /// In en, this message translates to:
  /// **'Pin this day to a date'**
  String get plannerPinDay;

  /// No description provided for @plannerDayOptions.
  ///
  /// In en, this message translates to:
  /// **'Day options'**
  String get plannerDayOptions;

  /// No description provided for @plannerNameDay.
  ///
  /// In en, this message translates to:
  /// **'Name this day'**
  String get plannerNameDay;

  /// No description provided for @plannerRenameDay.
  ///
  /// In en, this message translates to:
  /// **'Rename this day'**
  String get plannerRenameDay;

  /// No description provided for @plannerMoveToBackup.
  ///
  /// In en, this message translates to:
  /// **'Move to backup days'**
  String get plannerMoveToBackup;

  /// No description provided for @plannerAddToTripAsLast.
  ///
  /// In en, this message translates to:
  /// **'Add to the trip as its last day'**
  String get plannerAddToTripAsLast;

  /// No description provided for @plannerRemoveDayMoveFirst.
  ///
  /// In en, this message translates to:
  /// **'Remove this day (move its stops first)'**
  String get plannerRemoveDayMoveFirst;

  /// No description provided for @plannerMarkNotVisited.
  ///
  /// In en, this message translates to:
  /// **'Mark as not visited'**
  String get plannerMarkNotVisited;

  /// No description provided for @plannerMarkVisited.
  ///
  /// In en, this message translates to:
  /// **'Mark as visited'**
  String get plannerMarkVisited;

  /// No description provided for @plannerGroupSummary.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 stop} other{{count} stops}} · {visited} visited'**
  String plannerGroupSummary(int count, int visited);

  /// No description provided for @plannerHideGroupStops.
  ///
  /// In en, this message translates to:
  /// **'Hide its stops'**
  String get plannerHideGroupStops;

  /// No description provided for @plannerShowGroupStops.
  ///
  /// In en, this message translates to:
  /// **'Show its stops'**
  String get plannerShowGroupStops;

  /// No description provided for @plannerMinutes.
  ///
  /// In en, this message translates to:
  /// **'{minutes} min'**
  String plannerMinutes(int minutes);

  /// No description provided for @plannerMovedStopToBacklogUnnamed.
  ///
  /// In en, this message translates to:
  /// **'Moved the stop to the backlog.'**
  String get plannerMovedStopToBacklogUnnamed;

  /// No description provided for @plannerMovedToBacklog.
  ///
  /// In en, this message translates to:
  /// **'Moved {name} to the backlog.'**
  String plannerMovedToBacklog(String name);

  /// No description provided for @plannerMovedGroupToBacklog.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{Moved {group} (1 stop) to the backlog.} other{Moved {group} ({count} stops) to the backlog.}}'**
  String plannerMovedGroupToBacklog(int count, String group);

  /// No description provided for @plannerRemoveDayNotEmpty.
  ///
  /// In en, this message translates to:
  /// **'Move this day\'s stops first, or put them back in the backlog.'**
  String get plannerRemoveDayNotEmpty;

  /// No description provided for @plannerRemovedDay.
  ///
  /// In en, this message translates to:
  /// **'Removed {day}.'**
  String plannerRemovedDay(String day);

  /// No description provided for @plannerLoadFailed.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t load the plan: {error}'**
  String plannerLoadFailed(String error);

  /// No description provided for @plannerTripDeleted.
  ///
  /// In en, this message translates to:
  /// **'This trip was deleted.'**
  String get plannerTripDeleted;

  /// No description provided for @plannerSwappedDays.
  ///
  /// In en, this message translates to:
  /// **'Swapped {first} and {second}.'**
  String plannerSwappedDays(String first, String second);

  /// No description provided for @plannerBackupDayAdded.
  ///
  /// In en, this message translates to:
  /// **'Added the backup day to the trip.'**
  String get plannerBackupDayAdded;

  /// No description provided for @plannerMovedDayToBackup.
  ///
  /// In en, this message translates to:
  /// **'Moved {day} to the backup days.'**
  String plannerMovedDayToBackup(String day);

  /// No description provided for @plannerNameDayTitle.
  ///
  /// In en, this message translates to:
  /// **'Name {day}'**
  String plannerNameDayTitle(String day);

  /// No description provided for @plannerRenameDayTitle.
  ///
  /// In en, this message translates to:
  /// **'Rename {day}'**
  String plannerRenameDayTitle(String day);

  /// No description provided for @plannerDayNameHint.
  ///
  /// In en, this message translates to:
  /// **'For example \"Uji\" or \"Rainy day\". Leave it empty to take the name off.'**
  String get plannerDayNameHint;

  /// Short tab label for the page that adds a day.
  ///
  /// In en, this message translates to:
  /// **'+ Day'**
  String get plannerAddDayShort;

  /// The trip's stops that are on no day yet.
  ///
  /// In en, this message translates to:
  /// **'Backlog'**
  String get plannerBacklog;

  /// No description provided for @plannerPreviousDay.
  ///
  /// In en, this message translates to:
  /// **'Previous day'**
  String get plannerPreviousDay;

  /// No description provided for @plannerNextDay.
  ///
  /// In en, this message translates to:
  /// **'Next day'**
  String get plannerNextDay;

  /// No description provided for @plannerDropToBacklog.
  ///
  /// In en, this message translates to:
  /// **'Drop here to move it to the backlog'**
  String get plannerDropToBacklog;

  /// No description provided for @plannerAddDayN.
  ///
  /// In en, this message translates to:
  /// **'Add Day {n}'**
  String plannerAddDayN(int n);

  /// No description provided for @plannerNewDayNoDate.
  ///
  /// In en, this message translates to:
  /// **'It gets a date once the trip has a start date.'**
  String get plannerNewDayNoDate;

  /// No description provided for @plannerNewDayDate.
  ///
  /// In en, this message translates to:
  /// **'It would be {date}.'**
  String plannerNewDayDate(String date);

  /// No description provided for @plannerAddBackupDay.
  ///
  /// In en, this message translates to:
  /// **'Add a backup day'**
  String get plannerAddBackupDay;

  /// No description provided for @plannerDropForNewDay.
  ///
  /// In en, this message translates to:
  /// **'Or drop a stop here to start a new day with it.'**
  String get plannerDropForNewDay;

  /// No description provided for @plannerAllPlanned.
  ///
  /// In en, this message translates to:
  /// **'All planned'**
  String get plannerAllPlanned;

  /// No description provided for @plannerNotPlannedCount.
  ///
  /// In en, this message translates to:
  /// **'{count} not planned'**
  String plannerNotPlannedCount(int count);

  /// No description provided for @plannerBacklogEditHint.
  ///
  /// In en, this message translates to:
  /// **'Hold a stop and drag it onto a day.'**
  String get plannerBacklogEditHint;

  /// No description provided for @plannerBacklogHint.
  ///
  /// In en, this message translates to:
  /// **'Stops in this trip that are not on a day yet.'**
  String get plannerBacklogHint;

  /// No description provided for @plannerGridEditHint.
  ///
  /// In en, this message translates to:
  /// **'Hold a day and drop it on another to swap them. The dates stay with their places. Pinned days stay where they are.'**
  String get plannerGridEditHint;

  /// No description provided for @plannerDropToAddToTrip.
  ///
  /// In en, this message translates to:
  /// **'Drop to add it to the trip'**
  String get plannerDropToAddToTrip;

  /// No description provided for @plannerBackupDays.
  ///
  /// In en, this message translates to:
  /// **'Backup days'**
  String get plannerBackupDays;

  /// No description provided for @plannerNoBackupDays.
  ///
  /// In en, this message translates to:
  /// **'No backup days.'**
  String get plannerNoBackupDays;

  /// No description provided for @plannerDropToMakeBackup.
  ///
  /// In en, this message translates to:
  /// **'Drop to make it a backup day'**
  String get plannerDropToMakeBackup;

  /// No description provided for @plannerPinnedDayStays.
  ///
  /// In en, this message translates to:
  /// **'Pinned days stay in place. Unpin it in the day view to move it.'**
  String get plannerPinnedDayStays;

  /// No description provided for @plannerNothingPlanned.
  ///
  /// In en, this message translates to:
  /// **'Nothing planned'**
  String get plannerNothingPlanned;

  /// No description provided for @plannerMoreLines.
  ///
  /// In en, this message translates to:
  /// **'+{count} more'**
  String plannerMoreLines(int count);

  /// No description provided for @plannerNotOnDay.
  ///
  /// In en, this message translates to:
  /// **'Not on a day yet'**
  String get plannerNotOnDay;

  /// No description provided for @plannerStopNumber.
  ///
  /// In en, this message translates to:
  /// **'Stop #{n}'**
  String plannerStopNumber(int n);

  /// No description provided for @plannerTimeRangeFixed.
  ///
  /// In en, this message translates to:
  /// **'{range} (fixed time)'**
  String plannerTimeRangeFixed(String range);

  /// No description provided for @plannerOwnSpot.
  ///
  /// In en, this message translates to:
  /// **'Your own spot'**
  String get plannerOwnSpot;

  /// No description provided for @plannerSpotFrom.
  ///
  /// In en, this message translates to:
  /// **'From {source}'**
  String plannerSpotFrom(String source);

  /// No description provided for @plannerFactWhen.
  ///
  /// In en, this message translates to:
  /// **'When'**
  String get plannerFactWhen;

  /// No description provided for @plannerFactGroup.
  ///
  /// In en, this message translates to:
  /// **'Group'**
  String get plannerFactGroup;

  /// No description provided for @plannerTookOutOfGroup.
  ///
  /// In en, this message translates to:
  /// **'Took {name} out of {group}.'**
  String plannerTookOutOfGroup(String name, String group);

  /// No description provided for @plannerTakeOutOfGroup.
  ///
  /// In en, this message translates to:
  /// **'Take out of the group'**
  String get plannerTakeOutOfGroup;

  /// No description provided for @plannerFactTime.
  ///
  /// In en, this message translates to:
  /// **'Time'**
  String get plannerFactTime;

  /// No description provided for @plannerAddTime.
  ///
  /// In en, this message translates to:
  /// **'Add time (optional)'**
  String get plannerAddTime;

  /// No description provided for @plannerFactStarts.
  ///
  /// In en, this message translates to:
  /// **'Starts'**
  String get plannerFactStarts;

  /// No description provided for @plannerStartFixed.
  ///
  /// In en, this message translates to:
  /// **'fixed'**
  String get plannerStartFixed;

  /// No description provided for @plannerStartOfDay.
  ///
  /// In en, this message translates to:
  /// **'start of the day'**
  String get plannerStartOfDay;

  /// No description provided for @plannerStartAfterPrevious.
  ///
  /// In en, this message translates to:
  /// **'after the stop before'**
  String get plannerStartAfterPrevious;

  /// No description provided for @plannerChangeTime.
  ///
  /// In en, this message translates to:
  /// **'Change'**
  String get plannerChangeTime;

  /// No description provided for @plannerSetTime.
  ///
  /// In en, this message translates to:
  /// **'Set a time'**
  String get plannerSetTime;

  /// No description provided for @plannerClearFixedTime.
  ///
  /// In en, this message translates to:
  /// **'Clear the fixed time'**
  String get plannerClearFixedTime;

  /// No description provided for @plannerStartsTooEarly.
  ///
  /// In en, this message translates to:
  /// **'Starts before the stop before it is done ({time}).'**
  String plannerStartsTooEarly(String time);

  /// No description provided for @plannerFactStay.
  ///
  /// In en, this message translates to:
  /// **'Stay'**
  String get plannerFactStay;

  /// No description provided for @plannerStayShorter.
  ///
  /// In en, this message translates to:
  /// **'5 minutes shorter'**
  String get plannerStayShorter;

  /// No description provided for @plannerStayLonger.
  ///
  /// In en, this message translates to:
  /// **'5 minutes longer'**
  String get plannerStayLonger;

  /// No description provided for @plannerFactTravel.
  ///
  /// In en, this message translates to:
  /// **'Travel on'**
  String get plannerFactTravel;

  /// No description provided for @plannerTravelLess.
  ///
  /// In en, this message translates to:
  /// **'5 minutes less travel'**
  String get plannerTravelLess;

  /// No description provided for @plannerTravelMore.
  ///
  /// In en, this message translates to:
  /// **'5 minutes more travel'**
  String get plannerTravelMore;

  /// No description provided for @plannerTravelToNext.
  ///
  /// In en, this message translates to:
  /// **'{minutes} min to the next stop'**
  String plannerTravelToNext(int minutes);

  /// No description provided for @plannerFactTripNote.
  ///
  /// In en, this message translates to:
  /// **'Trip note'**
  String get plannerFactTripNote;

  /// No description provided for @plannerFactAddress.
  ///
  /// In en, this message translates to:
  /// **'Address'**
  String get plannerFactAddress;

  /// No description provided for @plannerFactAbout.
  ///
  /// In en, this message translates to:
  /// **'About'**
  String get plannerFactAbout;

  /// No description provided for @plannerFactGettingThere.
  ///
  /// In en, this message translates to:
  /// **'Getting there'**
  String get plannerFactGettingThere;

  /// No description provided for @plannerFactHours.
  ///
  /// In en, this message translates to:
  /// **'Hours'**
  String get plannerFactHours;

  /// No description provided for @plannerOpenStopPage.
  ///
  /// In en, this message translates to:
  /// **'Open stop page'**
  String get plannerOpenStopPage;

  /// No description provided for @plannerMoveToBacklog.
  ///
  /// In en, this message translates to:
  /// **'Move to backlog'**
  String get plannerMoveToBacklog;

  /// No description provided for @plannerRemoveFromTrip.
  ///
  /// In en, this message translates to:
  /// **'Remove from the trip'**
  String get plannerRemoveFromTrip;

  /// No description provided for @plannerMovesWithGroup.
  ///
  /// In en, this message translates to:
  /// **'It moves with its group. Take it out of the group to move it on its own.'**
  String get plannerMovesWithGroup;

  /// No description provided for @plannerAddToDay.
  ///
  /// In en, this message translates to:
  /// **'Add to a day'**
  String get plannerAddToDay;

  /// No description provided for @plannerMoveToAnotherDay.
  ///
  /// In en, this message translates to:
  /// **'Move to another day'**
  String get plannerMoveToAnotherDay;

  /// No description provided for @plannerMovedToDay.
  ///
  /// In en, this message translates to:
  /// **'Moved {name} to {day}.'**
  String plannerMovedToDay(String name, String day);

  /// No description provided for @plannerRemoveStopTitle.
  ///
  /// In en, this message translates to:
  /// **'Remove “{name}”?'**
  String plannerRemoveStopTitle(String name);

  /// No description provided for @plannerRemoveStopBody.
  ///
  /// In en, this message translates to:
  /// **'It goes for everyone in the trip. Your library is not changed.'**
  String get plannerRemoveStopBody;

  /// No description provided for @plannerRemoveStopBodyOnDay.
  ///
  /// In en, this message translates to:
  /// **'It goes for everyone in the trip, and comes off {day}. Your library is not changed.'**
  String plannerRemoveStopBodyOnDay(String day);

  /// No description provided for @plannerRemovedStop.
  ///
  /// In en, this message translates to:
  /// **'Removed {name}.'**
  String plannerRemovedStop(String name);

  /// No description provided for @plannerStartTime.
  ///
  /// In en, this message translates to:
  /// **'Start time'**
  String get plannerStartTime;

  /// No description provided for @plannerPinPickBetween.
  ///
  /// In en, this message translates to:
  /// **'Pick a date between {from} and {to}.'**
  String plannerPinPickBetween(String from, String to);

  /// No description provided for @plannerPinPickFrom.
  ///
  /// In en, this message translates to:
  /// **'Pick a date on {date} or later.'**
  String plannerPinPickFrom(String date);

  /// No description provided for @plannerPinPickUntil.
  ///
  /// In en, this message translates to:
  /// **'Pick a date on {date} or earlier.'**
  String plannerPinPickUntil(String date);

  /// No description provided for @plannerPinPickAny.
  ///
  /// In en, this message translates to:
  /// **'Pick a date on any date.'**
  String get plannerPinPickAny;

  /// No description provided for @plannerPinNextPinned.
  ///
  /// In en, this message translates to:
  /// **'{day} is pinned to {date}, and the days in between need dates of their own.'**
  String plannerPinNextPinned(String day, String date);

  /// No description provided for @plannerPinPickerHelp.
  ///
  /// In en, this message translates to:
  /// **'Pin {day} to'**
  String plannerPinPickerHelp(String day);

  /// No description provided for @plannerDayPinned.
  ///
  /// In en, this message translates to:
  /// **'{day} is pinned to {date}.'**
  String plannerDayPinned(String day, String date);

  /// No description provided for @plannerChangePinTitle.
  ///
  /// In en, this message translates to:
  /// **'Change the date of {day}'**
  String plannerChangePinTitle(String day);

  /// No description provided for @plannerPinTitle.
  ///
  /// In en, this message translates to:
  /// **'Pin {day} to a date'**
  String plannerPinTitle(String day);

  /// No description provided for @plannerPinExplain.
  ///
  /// In en, this message translates to:
  /// **'A pinned day keeps its date and stays in place, for events and reservations. The days after it continue from that date.'**
  String get plannerPinExplain;

  /// No description provided for @plannerPinRangeEmpty.
  ///
  /// In en, this message translates to:
  /// **'This day can\'t be pinned right now.'**
  String get plannerPinRangeEmpty;

  /// No description provided for @plannerDayUnpinned.
  ///
  /// In en, this message translates to:
  /// **'{day} is no longer pinned.'**
  String plannerDayUnpinned(String day);

  /// No description provided for @plannerUnpin.
  ///
  /// In en, this message translates to:
  /// **'Unpin'**
  String get plannerUnpin;

  /// No description provided for @plannerPickDate.
  ///
  /// In en, this message translates to:
  /// **'Pick a date'**
  String get plannerPickDate;

  /// No description provided for @plannerAddToDayTitle.
  ///
  /// In en, this message translates to:
  /// **'Add to {day}'**
  String plannerAddToDayTitle(String day);

  /// No description provided for @plannerBacklogEmpty.
  ///
  /// In en, this message translates to:
  /// **'Every stop in this trip is on a day. Add places from your library or pick a new spot on the map.'**
  String get plannerBacklogEmpty;

  /// No description provided for @plannerErrorNegativeStay.
  ///
  /// In en, this message translates to:
  /// **'A stay can\'t be negative.'**
  String get plannerErrorNegativeStay;

  /// No description provided for @plannerErrorNegativeTime.
  ///
  /// In en, this message translates to:
  /// **'A time can\'t be negative.'**
  String get plannerErrorNegativeTime;

  /// No description provided for @plannerErrorNegativeTravel.
  ///
  /// In en, this message translates to:
  /// **'Travel time can\'t be negative.'**
  String get plannerErrorNegativeTravel;

  /// No description provided for @plannerErrorPinnedDay.
  ///
  /// In en, this message translates to:
  /// **'Pinned days stay in place. Unpin the day first.'**
  String get plannerErrorPinnedDay;

  /// No description provided for @homeFloatFrameTooltip.
  ///
  /// In en, this message translates to:
  /// **'Float a frame over any app'**
  String get homeFloatFrameTooltip;

  /// No description provided for @homeLoadTripsFailed.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t load your trips: {error}'**
  String homeLoadTripsFailed(String error);

  /// No description provided for @homeLoadTripFailed.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t load the trip: {error}'**
  String homeLoadTripFailed(String error);

  /// No description provided for @homeTodayHeader.
  ///
  /// In en, this message translates to:
  /// **'TODAY · {date}'**
  String homeTodayHeader(String date);

  /// No description provided for @homeDayOfTotal.
  ///
  /// In en, this message translates to:
  /// **'Day {day} of {total}'**
  String homeDayOfTotal(int day, int total);

  /// No description provided for @homeVisitedCount.
  ///
  /// In en, this message translates to:
  /// **'{done} of {total} visited'**
  String homeVisitedCount(int done, int total);

  /// No description provided for @homeNoDayToday.
  ///
  /// In en, this message translates to:
  /// **'No day of this trip falls on today.'**
  String get homeNoDayToday;

  /// No description provided for @homeNothingPlannedDay.
  ///
  /// In en, this message translates to:
  /// **'Nothing planned for Day {day}.'**
  String homeNothingPlannedDay(int day);

  /// No description provided for @homeShootWithoutPlan.
  ///
  /// In en, this message translates to:
  /// **'Shoot works without a plan too.'**
  String get homeShootWithoutPlan;

  /// No description provided for @homeOpenPlan.
  ///
  /// In en, this message translates to:
  /// **'Open the plan'**
  String get homeOpenPlan;

  /// No description provided for @homePlanThisDay.
  ///
  /// In en, this message translates to:
  /// **'Plan this day'**
  String get homePlanThisDay;

  /// No description provided for @homeOpenMap.
  ///
  /// In en, this message translates to:
  /// **'Open map'**
  String get homeOpenMap;

  /// No description provided for @homeEveryStopDone.
  ///
  /// In en, this message translates to:
  /// **'Every stop for today is done.'**
  String get homeEveryStopDone;

  /// No description provided for @homeStopDoneSnack.
  ///
  /// In en, this message translates to:
  /// **'{name} done'**
  String homeStopDoneSnack(String name);

  /// No description provided for @homeNextStopTag.
  ///
  /// In en, this message translates to:
  /// **'{number} · NEXT'**
  String homeNextStopTag(int number);

  /// No description provided for @homeTakePhoto.
  ///
  /// In en, this message translates to:
  /// **'Take photo'**
  String get homeTakePhoto;

  /// No description provided for @homeMarkDone.
  ///
  /// In en, this message translates to:
  /// **'Mark done'**
  String get homeMarkDone;

  /// No description provided for @homeNextTripNoDates.
  ///
  /// In en, this message translates to:
  /// **'NEXT TRIP · NO DATES YET'**
  String get homeNextTripNoDates;

  /// No description provided for @homeRecentTripYesterday.
  ///
  /// In en, this message translates to:
  /// **'RECENT TRIP · YESTERDAY'**
  String get homeRecentTripYesterday;

  /// No description provided for @homeRecentTripDaysAgo.
  ///
  /// In en, this message translates to:
  /// **'RECENT TRIP · {days} DAYS AGO'**
  String homeRecentTripDaysAgo(int days);

  /// No description provided for @homeNextTripTomorrow.
  ///
  /// In en, this message translates to:
  /// **'NEXT TRIP · TOMORROW'**
  String get homeNextTripTomorrow;

  /// No description provided for @homeNextTripInDays.
  ///
  /// In en, this message translates to:
  /// **'NEXT TRIP · IN {days} DAYS'**
  String homeNextTripInDays(int days);

  /// No description provided for @homeTripDayStopSummary.
  ///
  /// In en, this message translates to:
  /// **'{days, plural, =1{1 day} other{{days} days}} · {stops, plural, =1{1 stop} other{{stops} stops}}'**
  String homeTripDayStopSummary(int days, int stops);

  /// No description provided for @homeSingleDay.
  ///
  /// In en, this message translates to:
  /// **'Day {day}'**
  String homeSingleDay(int day);

  /// No description provided for @homeDayRange.
  ///
  /// In en, this message translates to:
  /// **'Days {start}–{end}'**
  String homeDayRange(int start, int end);

  /// No description provided for @homeDaysNotPlanned.
  ///
  /// In en, this message translates to:
  /// **'{days} not planned'**
  String homeDaysNotPlanned(String days);

  /// No description provided for @homeViewTrip.
  ///
  /// In en, this message translates to:
  /// **'View trip'**
  String get homeViewTrip;

  /// No description provided for @homeContinuePlanning.
  ///
  /// In en, this message translates to:
  /// **'Continue planning'**
  String get homeContinuePlanning;

  /// No description provided for @homePlanPilgrimageTitle.
  ///
  /// In en, this message translates to:
  /// **'Plan a pilgrimage'**
  String get homePlanPilgrimageTitle;

  /// No description provided for @homePlanPilgrimageBody.
  ///
  /// In en, this message translates to:
  /// **'Save the places from an anime to your library, then lay them out day by day.'**
  String get homePlanPilgrimageBody;

  /// No description provided for @homePlanTripButton.
  ///
  /// In en, this message translates to:
  /// **'Plan a trip'**
  String get homePlanTripButton;

  /// No description provided for @homeImportAnitabi.
  ///
  /// In en, this message translates to:
  /// **'Import from Anitabi'**
  String get homeImportAnitabi;

  /// No description provided for @homePhotosToEditCount.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 photo to edit} other{{count} photos to edit}}'**
  String homePhotosToEditCount(int count);

  /// No description provided for @homePhotosToEditSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Kept as shot on the spot'**
  String get homePhotosToEditSubtitle;

  /// No description provided for @homeNearYouTitle.
  ///
  /// In en, this message translates to:
  /// **'Near you'**
  String get homeNearYouTitle;

  /// No description provided for @homeNearShowPlaces.
  ///
  /// In en, this message translates to:
  /// **'Show library places near me'**
  String get homeNearShowPlaces;

  /// No description provided for @homeNearNoLocation.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t find where you are.'**
  String get homeNearNoLocation;

  /// No description provided for @homeNearTryAgain.
  ///
  /// In en, this message translates to:
  /// **'Try again'**
  String get homeNearTryAgain;

  /// No description provided for @homeNearEmpty.
  ///
  /// In en, this message translates to:
  /// **'Nothing from your library within 3 km.'**
  String get homeNearEmpty;

  /// No description provided for @homeNearTakePhotoTooltip.
  ///
  /// In en, this message translates to:
  /// **'Take photo here'**
  String get homeNearTakePhotoTooltip;

  /// No description provided for @photosDayToday.
  ///
  /// In en, this message translates to:
  /// **'Today'**
  String get photosDayToday;

  /// No description provided for @photosDayYesterday.
  ///
  /// In en, this message translates to:
  /// **'Yesterday'**
  String get photosDayYesterday;

  /// No description provided for @photosSemanticFallback.
  ///
  /// In en, this message translates to:
  /// **'A photo'**
  String get photosSemanticFallback;

  /// No description provided for @photosSemanticEdited.
  ///
  /// In en, this message translates to:
  /// **'edited'**
  String get photosSemanticEdited;

  /// No description provided for @photosSemanticToEdit.
  ///
  /// In en, this message translates to:
  /// **'to edit'**
  String get photosSemanticToEdit;

  /// No description provided for @photoTitleFallback.
  ///
  /// In en, this message translates to:
  /// **'Photo'**
  String get photoTitleFallback;

  /// No description provided for @photoLoadFailed.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t load the photo: {error}'**
  String photoLoadFailed(String error);

  /// No description provided for @photoDeleted.
  ///
  /// In en, this message translates to:
  /// **'This photo was deleted.'**
  String get photoDeleted;

  /// No description provided for @photoPanelEdited.
  ///
  /// In en, this message translates to:
  /// **'Edited'**
  String get photoPanelEdited;

  /// No description provided for @photoPanelYourShot.
  ///
  /// In en, this message translates to:
  /// **'Your shot'**
  String get photoPanelYourShot;

  /// No description provided for @photoPanelFrame.
  ///
  /// In en, this message translates to:
  /// **'The frame'**
  String get photoPanelFrame;

  /// No description provided for @photoDetailKeptAsIs.
  ///
  /// In en, this message translates to:
  /// **'kept as it is'**
  String get photoDetailKeptAsIs;

  /// No description provided for @photoOpenPlace.
  ///
  /// In en, this message translates to:
  /// **'Open the place'**
  String get photoOpenPlace;

  /// No description provided for @photoEdit.
  ///
  /// In en, this message translates to:
  /// **'Edit'**
  String get photoEdit;

  /// No description provided for @authTagline.
  ///
  /// In en, this message translates to:
  /// **'Explore the world. Start your perfect journey here.'**
  String get authTagline;

  /// No description provided for @authSignInWithGoogle.
  ///
  /// In en, this message translates to:
  /// **'Sign in with Google'**
  String get authSignInWithGoogle;

  /// No description provided for @authWaitingBrowserSignIn.
  ///
  /// In en, this message translates to:
  /// **'Waiting for sign-in in browser...'**
  String get authWaitingBrowserSignIn;

  /// No description provided for @authSigningInDots.
  ///
  /// In en, this message translates to:
  /// **'Signing in...'**
  String get authSigningInDots;

  /// No description provided for @authCancelling.
  ///
  /// In en, this message translates to:
  /// **'Cancelling...'**
  String get authCancelling;

  /// No description provided for @authCancelSignIn.
  ///
  /// In en, this message translates to:
  /// **'Cancel sign-in'**
  String get authCancelSignIn;

  /// No description provided for @authDesktopPreviewNotice.
  ///
  /// In en, this message translates to:
  /// **'Desktop cloud sync is in preview. You can use all planning and mapping features offline without signing in.'**
  String get authDesktopPreviewNotice;

  /// No description provided for @authSignInTimedOut.
  ///
  /// In en, this message translates to:
  /// **'Sign-in timed out. Please try again.'**
  String get authSignInTimedOut;

  /// No description provided for @authSignInFailed.
  ///
  /// In en, this message translates to:
  /// **'Sign-in failed: {error}'**
  String authSignInFailed(String error);

  /// No description provided for @sharingRoleOwner.
  ///
  /// In en, this message translates to:
  /// **'Owner'**
  String get sharingRoleOwner;

  /// No description provided for @sharingRoleCanEdit.
  ///
  /// In en, this message translates to:
  /// **'Can edit'**
  String get sharingRoleCanEdit;

  /// No description provided for @sharingRoleCanView.
  ///
  /// In en, this message translates to:
  /// **'Can view'**
  String get sharingRoleCanView;

  /// No description provided for @sharingActionCreateInvite.
  ///
  /// In en, this message translates to:
  /// **'create the invite'**
  String get sharingActionCreateInvite;

  /// No description provided for @sharingActionStopInvite.
  ///
  /// In en, this message translates to:
  /// **'stop the invite'**
  String get sharingActionStopInvite;

  /// No description provided for @sharingErrorOffline.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t {doing}. You seem to be offline, and it needs a connection.'**
  String sharingErrorOffline(String doing);

  /// No description provided for @sharingErrorTimeout.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t {doing}. The server didn\'t answer, so check your connection and try again.'**
  String sharingErrorTimeout(String doing);

  /// No description provided for @sharingErrorPermissionDenied.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t {doing}. Your account isn\'t allowed to do that in this trip.'**
  String sharingErrorPermissionDenied(String doing);

  /// No description provided for @sharingErrorGeneric.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t {doing}: {error}'**
  String sharingErrorGeneric(String doing, String error);

  /// No description provided for @sharingInviteShareMessage.
  ///
  /// In en, this message translates to:
  /// **'Join “{tripTitle}” in Trip Planner: {link}\nOr enter the code {code} in the app. It works until {expires}.'**
  String sharingInviteShareMessage(
    String tripTitle,
    String link,
    String code,
    String expires,
  );

  /// No description provided for @sharingSignedOutNotice.
  ///
  /// In en, this message translates to:
  /// **'You\'re signed out. Sign in to sync this trip, see who\'s in it, or leave it.'**
  String get sharingSignedOutNotice;

  /// No description provided for @sharingTryAgain.
  ///
  /// In en, this message translates to:
  /// **'Try again'**
  String get sharingTryAgain;

  /// No description provided for @sharingNoDatesYet.
  ///
  /// In en, this message translates to:
  /// **'No dates yet'**
  String get sharingNoDatesYet;

  /// No description provided for @sharingFromDate.
  ///
  /// In en, this message translates to:
  /// **'From {date}'**
  String sharingFromDate(String date);

  /// No description provided for @sharingStopCount.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =0{no stops yet} =1{1 stop} other{{count} stops}}'**
  String sharingStopCount(int count);

  /// No description provided for @webJoinInAppTitle.
  ///
  /// In en, this message translates to:
  /// **'Open this in Chrome or Safari'**
  String get webJoinInAppTitle;

  /// No description provided for @webJoinInAppBody.
  ///
  /// In en, this message translates to:
  /// **'Google doesn\'t allow signing in inside an app\'s own browser, like LINE\'s or Instagram\'s. Copy the link and open it in your browser.'**
  String get webJoinInAppBody;

  /// No description provided for @webJoinCopyLink.
  ///
  /// In en, this message translates to:
  /// **'Copy link'**
  String get webJoinCopyLink;

  /// No description provided for @webJoinAndroidTitle.
  ///
  /// In en, this message translates to:
  /// **'Have the Android app?'**
  String get webJoinAndroidTitle;

  /// No description provided for @webJoinAndroidBody.
  ///
  /// In en, this message translates to:
  /// **'Join in the app instead. If it isn\'t installed, this opens its download page.'**
  String get webJoinAndroidBody;

  /// No description provided for @webJoinOpenInApp.
  ///
  /// In en, this message translates to:
  /// **'Open in the app'**
  String get webJoinOpenInApp;

  /// No description provided for @webJoinGetApk.
  ///
  /// In en, this message translates to:
  /// **'Get the APK'**
  String get webJoinGetApk;

  /// No description provided for @webJoinLinkCopied.
  ///
  /// In en, this message translates to:
  /// **'Link copied. Paste it in Chrome or Safari.'**
  String get webJoinLinkCopied;

  /// No description provided for @inviteSheetTitle.
  ///
  /// In en, this message translates to:
  /// **'Invite to {tripTitle}'**
  String inviteSheetTitle(String tripTitle);

  /// No description provided for @inviteSheetRolePrompt.
  ///
  /// In en, this message translates to:
  /// **'What can they do?'**
  String get inviteSheetRolePrompt;

  /// No description provided for @inviteSheetRoleEdit.
  ///
  /// In en, this message translates to:
  /// **'Edit'**
  String get inviteSheetRoleEdit;

  /// No description provided for @inviteSheetRoleEditSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Add, move and remove stops, and change times and trip notes.'**
  String get inviteSheetRoleEditSubtitle;

  /// No description provided for @inviteSheetRoleViewOnly.
  ///
  /// In en, this message translates to:
  /// **'View only'**
  String get inviteSheetRoleViewOnly;

  /// No description provided for @inviteSheetRoleViewOnlySubtitle.
  ///
  /// In en, this message translates to:
  /// **'See the plan as it changes, without editing it.'**
  String get inviteSheetRoleViewOnlySubtitle;

  /// No description provided for @inviteSheetFirstInviteNote.
  ///
  /// In en, this message translates to:
  /// **'This is the trip\'s first invite, so its days, stops and trip notes go to the cloud now. Your library, notes, photos and gallery frames stay on this phone (use Share local frames in the Members tab to send custom frames).'**
  String get inviteSheetFirstInviteNote;

  /// No description provided for @inviteSheetCreateButton.
  ///
  /// In en, this message translates to:
  /// **'Create invite'**
  String get inviteSheetCreateButton;

  /// No description provided for @inviteSheetExpiryHint.
  ///
  /// In en, this message translates to:
  /// **'An invite works for 7 days, for anyone who has its link or code. You can stop it any time.'**
  String get inviteSheetExpiryHint;

  /// No description provided for @inviteSheetWorksUntil.
  ///
  /// In en, this message translates to:
  /// **'Works until {date}'**
  String inviteSheetWorksUntil(String date);

  /// No description provided for @inviteSheetCodeLabel.
  ///
  /// In en, this message translates to:
  /// **'Code'**
  String get inviteSheetCodeLabel;

  /// No description provided for @inviteSheetCopyCodeTooltip.
  ///
  /// In en, this message translates to:
  /// **'Copy the code'**
  String get inviteSheetCopyCodeTooltip;

  /// No description provided for @inviteSheetQrSemantics.
  ///
  /// In en, this message translates to:
  /// **'QR code of the invite link'**
  String get inviteSheetQrSemantics;

  /// No description provided for @inviteSheetQrHint.
  ///
  /// In en, this message translates to:
  /// **'Scanning it with a phone camera opens the invite.'**
  String get inviteSheetQrHint;

  /// No description provided for @inviteSheetCopyLinkTooltip.
  ///
  /// In en, this message translates to:
  /// **'Copy the link'**
  String get inviteSheetCopyLinkTooltip;

  /// No description provided for @inviteSheetShareButton.
  ///
  /// In en, this message translates to:
  /// **'Share invite'**
  String get inviteSheetShareButton;

  /// No description provided for @inviteSheetStopButton.
  ///
  /// In en, this message translates to:
  /// **'Stop this invite'**
  String get inviteSheetStopButton;

  /// No description provided for @inviteSheetSignInTitle.
  ///
  /// In en, this message translates to:
  /// **'Sign in to invite people'**
  String get inviteSheetSignInTitle;

  /// No description provided for @inviteSheetSignInBody.
  ///
  /// In en, this message translates to:
  /// **'A shared trip belongs to your Google account, so the others can see who invited them. Then you come back to this trip.'**
  String get inviteSheetSignInBody;

  /// No description provided for @inviteSheetShareSubject.
  ///
  /// In en, this message translates to:
  /// **'Join {tripTitle}'**
  String inviteSheetShareSubject(String tripTitle);

  /// No description provided for @joinTripTitle.
  ///
  /// In en, this message translates to:
  /// **'Join a trip'**
  String get joinTripTitle;

  /// No description provided for @joinTripInviteTitle.
  ///
  /// In en, this message translates to:
  /// **'Invite'**
  String get joinTripInviteTitle;

  /// No description provided for @joinTripFallbackTrip.
  ///
  /// In en, this message translates to:
  /// **'the trip'**
  String get joinTripFallbackTrip;

  /// No description provided for @joinTripFallbackInviter.
  ///
  /// In en, this message translates to:
  /// **'the person who invited you'**
  String get joinTripFallbackInviter;

  /// No description provided for @joinTripEnterAnotherCode.
  ///
  /// In en, this message translates to:
  /// **'Enter another code'**
  String get joinTripEnterAnotherCode;

  /// No description provided for @joinTripJoiningTitle.
  ///
  /// In en, this message translates to:
  /// **'Joining {tripTitle}'**
  String joinTripJoiningTitle(String tripTitle);

  /// No description provided for @joinTripJoiningSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Getting its days and stops…'**
  String get joinTripJoiningSubtitle;

  /// No description provided for @joinTripJoinedTitle.
  ///
  /// In en, this message translates to:
  /// **'You\'re in {tripTitle}'**
  String joinTripJoinedTitle(String tripTitle);

  /// No description provided for @joinTripJoinedSlowSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Its days and stops show up in My Trips once they have downloaded.'**
  String get joinTripJoinedSlowSubtitle;

  /// No description provided for @joinTripGoToMyTrips.
  ///
  /// In en, this message translates to:
  /// **'Go to My Trips'**
  String get joinTripGoToMyTrips;

  /// No description provided for @joinTripFinding.
  ///
  /// In en, this message translates to:
  /// **'Finding the trip…'**
  String get joinTripFinding;

  /// No description provided for @joinTripCheckingMembership.
  ///
  /// In en, this message translates to:
  /// **'Checking membership…'**
  String get joinTripCheckingMembership;

  /// No description provided for @joinTripOfflineTitle.
  ///
  /// In en, this message translates to:
  /// **'You\'re offline'**
  String get joinTripOfflineTitle;

  /// No description provided for @joinTripOfflineBody.
  ///
  /// In en, this message translates to:
  /// **'Finding and joining a trip needs a connection. Once you’ve joined, it works offline too.'**
  String get joinTripOfflineBody;

  /// No description provided for @joinTripAlreadyInTitle.
  ///
  /// In en, this message translates to:
  /// **'You\'re already in this trip'**
  String get joinTripAlreadyInTitle;

  /// No description provided for @joinTripAlreadyInBody.
  ///
  /// In en, this message translates to:
  /// **'{tripTitle} is in your trips.'**
  String joinTripAlreadyInBody(String tripTitle);

  /// No description provided for @joinTripOpenTrip.
  ///
  /// In en, this message translates to:
  /// **'Open trip'**
  String get joinTripOpenTrip;

  /// No description provided for @joinTripExpiredTitle.
  ///
  /// In en, this message translates to:
  /// **'This invite has expired'**
  String get joinTripExpiredTitle;

  /// No description provided for @joinTripExpiredBody.
  ///
  /// In en, this message translates to:
  /// **'Invites work for 7 days. Ask {inviter} for a new one.'**
  String joinTripExpiredBody(String inviter);

  /// No description provided for @joinTripStoppedTitle.
  ///
  /// In en, this message translates to:
  /// **'This invite was stopped'**
  String get joinTripStoppedTitle;

  /// No description provided for @joinTripStoppedBody.
  ///
  /// In en, this message translates to:
  /// **'Someone in the trip stopped it. Ask {inviter} for a new one if you still want to join.'**
  String joinTripStoppedBody(String inviter);

  /// No description provided for @joinTripNotFoundTitle.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t find this invite'**
  String get joinTripNotFoundTitle;

  /// No description provided for @joinTripNotFoundBody.
  ///
  /// In en, this message translates to:
  /// **'The link may be cut short. Ask for a new one, or enter its code.'**
  String get joinTripNotFoundBody;

  /// No description provided for @joinTripEnterCode.
  ///
  /// In en, this message translates to:
  /// **'Enter a code'**
  String get joinTripEnterCode;

  /// No description provided for @joinTripLoadFailedTitle.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t load this invite'**
  String get joinTripLoadFailedTitle;

  /// No description provided for @joinTripJoinFailedTitle.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t join the trip'**
  String get joinTripJoinFailedTitle;

  /// No description provided for @joinTripLoadErrorBody.
  ///
  /// In en, this message translates to:
  /// **'Something went wrong on the way. Try again in a moment.'**
  String get joinTripLoadErrorBody;

  /// No description provided for @joinTripSignInTitle.
  ///
  /// In en, this message translates to:
  /// **'Sign in to join {tripTitle}'**
  String joinTripSignInTitle(String tripTitle);

  /// No description provided for @joinTripSignInBody.
  ///
  /// In en, this message translates to:
  /// **'A shared trip belongs to your Google account, so the others can see who joined. Then you come back to this invite.'**
  String get joinTripSignInBody;

  /// No description provided for @joinTripSigningIn.
  ///
  /// In en, this message translates to:
  /// **'Signing in…'**
  String get joinTripSigningIn;

  /// No description provided for @joinTripCodeNotFoundError.
  ///
  /// In en, this message translates to:
  /// **'No invite matches this code or link. Check it and try again.'**
  String get joinTripCodeNotFoundError;

  /// No description provided for @joinTripLookupFailedError.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t look it up. Try again in a moment.'**
  String get joinTripLookupFailedError;

  /// No description provided for @joinTripEnterCodePrompt.
  ///
  /// In en, this message translates to:
  /// **'Enter the code from your invite.'**
  String get joinTripEnterCodePrompt;

  /// No description provided for @joinTripCodeLabel.
  ///
  /// In en, this message translates to:
  /// **'Invite code'**
  String get joinTripCodeLabel;

  /// No description provided for @joinTripCodeHelper.
  ///
  /// In en, this message translates to:
  /// **'6 letters and numbers. Codes leave out 0, O, 1 and I, so they can\'t be mixed up.'**
  String get joinTripCodeHelper;

  /// No description provided for @joinTripFindButton.
  ///
  /// In en, this message translates to:
  /// **'Find the trip'**
  String get joinTripFindButton;

  /// No description provided for @joinTripOrDivider.
  ///
  /// In en, this message translates to:
  /// **'or'**
  String get joinTripOrDivider;

  /// No description provided for @joinTripPasteLink.
  ///
  /// In en, this message translates to:
  /// **'Paste an invite link'**
  String get joinTripPasteLink;

  /// No description provided for @joinTripQrHint.
  ///
  /// In en, this message translates to:
  /// **'Got a QR code? Scan it with your phone\'s camera, and the invite opens here.'**
  String get joinTripQrHint;

  /// No description provided for @joinTripInvitedToEdit.
  ///
  /// In en, this message translates to:
  /// **'{inviter} invited you to edit'**
  String joinTripInvitedToEdit(String inviter);

  /// No description provided for @joinTripInvitedToView.
  ///
  /// In en, this message translates to:
  /// **'{inviter} invited you to view'**
  String joinTripInvitedToView(String inviter);

  /// No description provided for @joinTripWorksUntil.
  ///
  /// In en, this message translates to:
  /// **'The invite works until {date}'**
  String joinTripWorksUntil(String date);

  /// No description provided for @joinTripPermEdit.
  ///
  /// In en, this message translates to:
  /// **'You can add, move and remove stops, and change times and trip notes.'**
  String get joinTripPermEdit;

  /// No description provided for @joinTripPermView.
  ///
  /// In en, this message translates to:
  /// **'You can see the plan as it changes, but not edit it.'**
  String get joinTripPermView;

  /// No description provided for @joinTripPermSync.
  ///
  /// In en, this message translates to:
  /// **'Changes reach everyone in the trip as they happen.'**
  String get joinTripPermSync;

  /// No description provided for @joinTripPermPrivate.
  ///
  /// In en, this message translates to:
  /// **'Your library, notes and photos stay private.'**
  String get joinTripPermPrivate;

  /// No description provided for @joinTripJoinButton.
  ///
  /// In en, this message translates to:
  /// **'Join trip'**
  String get joinTripJoinButton;

  /// No description provided for @joinTripNotNow.
  ///
  /// In en, this message translates to:
  /// **'Not now'**
  String get joinTripNotNow;

  /// No description provided for @joinTripClipboardEmpty.
  ///
  /// In en, this message translates to:
  /// **'There\'s no invite link or code on the clipboard.'**
  String get joinTripClipboardEmpty;

  /// No description provided for @photosToEditTitle.
  ///
  /// In en, this message translates to:
  /// **'Photos to edit'**
  String get photosToEditTitle;

  /// No description provided for @photosToEditIntro.
  ///
  /// In en, this message translates to:
  /// **'Kept on the spot as they were shot. Edit them here, or keep them as they are.'**
  String get photosToEditIntro;

  /// No description provided for @photosToEditSelectedCount.
  ///
  /// In en, this message translates to:
  /// **'{count} selected'**
  String photosToEditSelectedCount(int count);

  /// No description provided for @photosToEditKeepAction.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{Keep as it is} other{Keep as they are}}'**
  String photosToEditKeepAction(int count);

  /// No description provided for @photosToEditKeepOneTooltip.
  ///
  /// In en, this message translates to:
  /// **'Keep as it is'**
  String get photosToEditKeepOneTooltip;

  /// No description provided for @photosToEditKeptSnackbar.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{Kept as it is.} other{Kept {count} photos as they are.}}'**
  String photosToEditKeptSnackbar(int count);

  /// No description provided for @photosToEditUndo.
  ///
  /// In en, this message translates to:
  /// **'Undo'**
  String get photosToEditUndo;

  /// No description provided for @photosToEditToday.
  ///
  /// In en, this message translates to:
  /// **'Today'**
  String get photosToEditToday;

  /// No description provided for @photosToEditYesterday.
  ///
  /// In en, this message translates to:
  /// **'Yesterday'**
  String get photosToEditYesterday;

  /// No description provided for @photosToEditFallbackTitle.
  ///
  /// In en, this message translates to:
  /// **'A photo'**
  String get photosToEditFallbackTitle;

  /// No description provided for @photosToEditWithFrame.
  ///
  /// In en, this message translates to:
  /// **'with its frame'**
  String get photosToEditWithFrame;

  /// No description provided for @photosToEditEmptyTitle.
  ///
  /// In en, this message translates to:
  /// **'Nothing to edit'**
  String get photosToEditEmptyTitle;

  /// No description provided for @photosToEditEmptyBody.
  ///
  /// In en, this message translates to:
  /// **'Photos you keep on the spot wait here until you edit them or keep them as they are.'**
  String get photosToEditEmptyBody;

  /// No description provided for @shootHereTitle.
  ///
  /// In en, this message translates to:
  /// **'Shoot here'**
  String get shootHereTitle;

  /// No description provided for @shootHereRefreshTooltip.
  ///
  /// In en, this message translates to:
  /// **'Find where I am again'**
  String get shootHereRefreshTooltip;

  /// No description provided for @shootHereWithoutPlace.
  ///
  /// In en, this message translates to:
  /// **'Shoot without a place'**
  String get shootHereWithoutPlace;

  /// No description provided for @shootHereAnotherPlace.
  ///
  /// In en, this message translates to:
  /// **'Another place\'s frames'**
  String get shootHereAnotherPlace;

  /// No description provided for @shootHereFromGallery.
  ///
  /// In en, this message translates to:
  /// **'A reference from the gallery'**
  String get shootHereFromGallery;

  /// No description provided for @shootHereNoReference.
  ///
  /// In en, this message translates to:
  /// **'No reference'**
  String get shootHereNoReference;

  /// No description provided for @shootHereLocating.
  ///
  /// In en, this message translates to:
  /// **'Finding where you are…'**
  String get shootHereLocating;

  /// No description provided for @shootHereLookingNearby.
  ///
  /// In en, this message translates to:
  /// **'Looking for places nearby…'**
  String get shootHereLookingNearby;

  /// No description provided for @shootHereLoadFailed.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t look up the places nearby: {error}'**
  String shootHereLoadFailed(String error);

  /// No description provided for @shootHereRoughAccuracy.
  ///
  /// In en, this message translates to:
  /// **'Your location is rough (±{meters} m), so some may be missing.'**
  String shootHereRoughAccuracy(int meters);

  /// No description provided for @shootHereWithRoughAccuracy.
  ///
  /// In en, this message translates to:
  /// **'{message} {rough}'**
  String shootHereWithRoughAccuracy(String message, String rough);

  /// No description provided for @shootHereNothingOnTrip.
  ///
  /// In en, this message translates to:
  /// **'Nothing from your trip or library is within {radius}.'**
  String shootHereNothingOnTrip(String radius);

  /// No description provided for @shootHereNothingSaved.
  ///
  /// In en, this message translates to:
  /// **'None of your saved places is within {radius}.'**
  String shootHereNothingSaved(String radius);

  /// No description provided for @shootHereOpeningCamera.
  ///
  /// In en, this message translates to:
  /// **'Opening the camera for {name}…'**
  String shootHereOpeningCamera(String name);

  /// No description provided for @shootHereNoneTodayStops.
  ///
  /// In en, this message translates to:
  /// **'None of today\'s stops is within {radius}.'**
  String shootHereNoneTodayStops(String radius);

  /// No description provided for @shootHereTodayStopsCount.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{One of today\'s stops is within {radius}.} other{{count} of today\'s stops are within {radius}, nearest first.}}'**
  String shootHereTodayStopsCount(int count, String radius);

  /// No description provided for @shootHerePlacesCount.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{One place within {radius}.} other{{count} places within {radius}, nearest first.}}'**
  String shootHerePlacesCount(int count, String radius);

  /// No description provided for @shootHereNotThisPlace.
  ///
  /// In en, this message translates to:
  /// **'Not this place'**
  String get shootHereNotThisPlace;

  /// No description provided for @shootHereOtherPlacesNearby.
  ///
  /// In en, this message translates to:
  /// **'Other places nearby ({count})'**
  String shootHereOtherPlacesNearby(int count);

  /// No description provided for @shootHereInTrip.
  ///
  /// In en, this message translates to:
  /// **'In the trip'**
  String get shootHereInTrip;

  /// No description provided for @shootHereDayNumber.
  ///
  /// In en, this message translates to:
  /// **'Day {day}'**
  String shootHereDayNumber(int day);

  /// No description provided for @shootHereLocationOff.
  ///
  /// In en, this message translates to:
  /// **'Location is turned off, so the places around you can\'t be found. You can still shoot below.'**
  String get shootHereLocationOff;

  /// No description provided for @shootHereLocationDenied.
  ///
  /// In en, this message translates to:
  /// **'Allow location access to see the places around you. You can still shoot below.'**
  String get shootHereLocationDenied;

  /// No description provided for @shootHereLocationDeniedForever.
  ///
  /// In en, this message translates to:
  /// **'Location access is off for Trip Planner. Turn it on in the app\'s settings to see the places around you. You can still shoot below.'**
  String get shootHereLocationDeniedForever;

  /// No description provided for @shootHereNoFix.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t find where you are. Try again in the open.'**
  String get shootHereNoFix;

  /// No description provided for @shootHereAllow.
  ///
  /// In en, this message translates to:
  /// **'Allow'**
  String get shootHereAllow;

  /// No description provided for @shootHereNoFrameYet.
  ///
  /// In en, this message translates to:
  /// **'No frame yet'**
  String get shootHereNoFrameYet;

  /// No description provided for @cameraOpenSettings.
  ///
  /// In en, this message translates to:
  /// **'Open settings'**
  String get cameraOpenSettings;

  /// No description provided for @cameraTryAgain.
  ///
  /// In en, this message translates to:
  /// **'Try again'**
  String get cameraTryAgain;

  /// No description provided for @captureFramesFromWhichPlace.
  ///
  /// In en, this message translates to:
  /// **'Frames from which place?'**
  String get captureFramesFromWhichPlace;

  /// No description provided for @captureSavePhotoTo.
  ///
  /// In en, this message translates to:
  /// **'Save the photo to'**
  String get captureSavePhotoTo;

  /// No description provided for @captureSearchPlacesHint.
  ///
  /// In en, this message translates to:
  /// **'Search places, anime, tags'**
  String get captureSearchPlacesHint;

  /// No description provided for @captureNoPlace.
  ///
  /// In en, this message translates to:
  /// **'No place'**
  String get captureNoPlace;

  /// No description provided for @captureNoPlaceSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Only save it to the phone\'s gallery'**
  String get captureNoPlaceSubtitle;

  /// No description provided for @captureNewPlace.
  ///
  /// In en, this message translates to:
  /// **'New place'**
  String get captureNewPlace;

  /// No description provided for @captureNewPlaceSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Add it to your library, then save the photo there'**
  String get captureNewPlaceSubtitle;

  /// No description provided for @captureLibraryEmpty.
  ///
  /// In en, this message translates to:
  /// **'Your library has no places yet.'**
  String get captureLibraryEmpty;

  /// No description provided for @captureNoPlaceMatch.
  ///
  /// In en, this message translates to:
  /// **'No place matches “{query}”.'**
  String captureNoPlaceMatch(String query);

  /// No description provided for @capturePlacesOnTodaysTrip.
  ///
  /// In en, this message translates to:
  /// **'On today\'s trip'**
  String get capturePlacesOnTodaysTrip;

  /// No description provided for @capturePlacesAll.
  ///
  /// In en, this message translates to:
  /// **'All places'**
  String get capturePlacesAll;

  /// No description provided for @captureFrameCount.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 frame} other{{count} frames}}'**
  String captureFrameCount(int count);

  /// No description provided for @captureNoFramesForPlace.
  ///
  /// In en, this message translates to:
  /// **'This place has no anime frames yet. Add some on its page.'**
  String get captureNoFramesForPlace;

  /// No description provided for @captureWhichFrame.
  ///
  /// In en, this message translates to:
  /// **'Which frame?'**
  String get captureWhichFrame;

  /// No description provided for @captureAnimeFrameFallback.
  ///
  /// In en, this message translates to:
  /// **'Anime frame'**
  String get captureAnimeFrameFallback;

  /// No description provided for @captureFrameFileMissing.
  ///
  /// In en, this message translates to:
  /// **'That frame\'s file is missing from this phone.'**
  String get captureFrameFileMissing;

  /// No description provided for @cameraFloatShown.
  ///
  /// In en, this message translates to:
  /// **'The reference now floats over other apps. Switch to your camera and shoot. Double-tap it to shrink it to a dot; tap it for ✕ to close it.'**
  String get cameraFloatShown;

  /// No description provided for @cameraFloatFailed.
  ///
  /// In en, this message translates to:
  /// **'Could not show the reference.'**
  String get cameraFloatFailed;

  /// No description provided for @cameraPickImageFailed.
  ///
  /// In en, this message translates to:
  /// **'Could not pick image: {error}'**
  String cameraPickImageFailed(String error);

  /// No description provided for @cameraFrameNotOnPhone.
  ///
  /// In en, this message translates to:
  /// **'This frame isn\'t on this phone yet. Try again when you\'re online.'**
  String get cameraFrameNotOnPhone;

  /// No description provided for @cameraRefIntroCamera.
  ///
  /// In en, this message translates to:
  /// **'The reference floats over your camera in a small window you can drag and pinch. Tap it for opacity; double-tap it to shrink it to a dot.'**
  String get cameraRefIntroCamera;

  /// No description provided for @cameraRefIntroFloat.
  ///
  /// In en, this message translates to:
  /// **'The reference floats over every app until you close it, so you can shoot as many photos as you like with your own camera app. Double-tap it to shrink it to a dot.'**
  String get cameraRefIntroFloat;

  /// No description provided for @cameraRefThisPlaceFrames.
  ///
  /// In en, this message translates to:
  /// **'This place\'s anime frames'**
  String get cameraRefThisPlaceFrames;

  /// No description provided for @cameraRefAPlaceFrames.
  ///
  /// In en, this message translates to:
  /// **'A place\'s anime frames'**
  String get cameraRefAPlaceFrames;

  /// No description provided for @cameraRefPickFromGallery.
  ///
  /// In en, this message translates to:
  /// **'Pick a reference from the gallery'**
  String get cameraRefPickFromGallery;

  /// No description provided for @cameraRefNoRefSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Just open the camera; you can add one in the editor.'**
  String get cameraRefNoRefSubtitle;

  /// No description provided for @cameraOverlayTitleFloat.
  ///
  /// In en, this message translates to:
  /// **'Float the reference over other apps?'**
  String get cameraOverlayTitleFloat;

  /// No description provided for @cameraOverlayTitleCamera.
  ///
  /// In en, this message translates to:
  /// **'Float the reference over the camera?'**
  String get cameraOverlayTitleCamera;

  /// No description provided for @cameraOverlayBodyFloat.
  ///
  /// In en, this message translates to:
  /// **'Allow \"Display over other apps\" for Trip Planner, then try again.'**
  String get cameraOverlayBodyFloat;

  /// No description provided for @cameraOverlayBodyCamera.
  ///
  /// In en, this message translates to:
  /// **'Allow \"Display over other apps\" for Trip Planner, then open the camera again.'**
  String get cameraOverlayBodyCamera;

  /// No description provided for @cameraOverlayRestrictedNote.
  ///
  /// In en, this message translates to:
  /// **'If Android says the setting is restricted (\"App access denied\"): open App info, tap ⋮ at the top right, choose \"Allow restricted settings\", then come back and allow it. Android asks this of apps installed from a downloaded file.'**
  String get cameraOverlayRestrictedNote;

  /// No description provided for @cameraOverlayWithoutNote.
  ///
  /// In en, this message translates to:
  /// **'Without it you can still shoot — take as many shots as you like, then press Back to pick the ones to keep next to your reference.'**
  String get cameraOverlayWithoutNote;

  /// No description provided for @cameraOverlayShootWithout.
  ///
  /// In en, this message translates to:
  /// **'Shoot without it'**
  String get cameraOverlayShootWithout;

  /// No description provided for @cameraOverlayAppInfo.
  ///
  /// In en, this message translates to:
  /// **'App info'**
  String get cameraOverlayAppInfo;

  /// No description provided for @cameraUnavailable.
  ///
  /// In en, this message translates to:
  /// **'Camera unavailable: {error}'**
  String cameraUnavailable(String error);

  /// No description provided for @shotPlanFallbackIt.
  ///
  /// In en, this message translates to:
  /// **'it'**
  String get shotPlanFallbackIt;

  /// No description provided for @shotPlanFallbackThisPlace.
  ///
  /// In en, this message translates to:
  /// **'this place'**
  String get shotPlanFallbackThisPlace;

  /// No description provided for @shotPlanMarkedDone.
  ///
  /// In en, this message translates to:
  /// **'Marked {name} done.'**
  String shotPlanMarkedDone(String name);

  /// No description provided for @shotPlanMarkedNotDone.
  ///
  /// In en, this message translates to:
  /// **'Marked {name} not done.'**
  String shotPlanMarkedNotDone(String name);

  /// No description provided for @shotPlanAddedToDay.
  ///
  /// In en, this message translates to:
  /// **'Added {name} to Day {day}.'**
  String shotPlanAddedToDay(String name, int day);

  /// No description provided for @shotPlanAddedToDayDone.
  ///
  /// In en, this message translates to:
  /// **'Added {name} to Day {day}, done.'**
  String shotPlanAddedToDayDone(String name, int day);

  /// No description provided for @shotPlanUpdateFailed.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t update {tripTitle}: {error}'**
  String shotPlanUpdateFailed(String tripTitle, String error);

  /// No description provided for @shotPlanProgress.
  ///
  /// In en, this message translates to:
  /// **'{total, plural, =1{{shot} of 1 frame} other{{shot} of {total} frames}}'**
  String shotPlanProgress(int shot, int total);

  /// No description provided for @shotPlanPlannedForDay.
  ///
  /// In en, this message translates to:
  /// **'planned for Day {day}'**
  String shotPlanPlannedForDay(int day);

  /// No description provided for @shotPlanMarkDone.
  ///
  /// In en, this message translates to:
  /// **'Mark {name} done'**
  String shotPlanMarkDone(String name);

  /// No description provided for @shotPlanAddToDay.
  ///
  /// In en, this message translates to:
  /// **'Add {name} to Day {day}'**
  String shotPlanAddToDay(String name, int day);

  /// No description provided for @shotPlanNotInTrip.
  ///
  /// In en, this message translates to:
  /// **'not in the trip yet'**
  String get shotPlanNotInTrip;

  /// No description provided for @shotPlanNotOnDay.
  ///
  /// In en, this message translates to:
  /// **'not on a day yet'**
  String get shotPlanNotOnDay;

  /// No description provided for @shotPlanMarkItDone.
  ///
  /// In en, this message translates to:
  /// **'Mark it done'**
  String get shotPlanMarkItDone;

  /// No description provided for @shotSeriesPartialSave.
  ///
  /// In en, this message translates to:
  /// **'Saved {saved} of {total}. Try again.'**
  String shotSeriesPartialSave(int saved, int total);

  /// No description provided for @shotSeriesPartialSaveError.
  ///
  /// In en, this message translates to:
  /// **'Saved {saved} of {total}: {error}. Try again.'**
  String shotSeriesPartialSaveError(int saved, int total, String error);

  /// No description provided for @shotSeriesFallbackPlace.
  ///
  /// In en, this message translates to:
  /// **'the place'**
  String get shotSeriesFallbackPlace;

  /// No description provided for @shotSeriesSavedGallery.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{Saved the photo to the gallery.} other{Saved {count} photos to the gallery.}}'**
  String shotSeriesSavedGallery(int count);

  /// No description provided for @shotSeriesSavedPlaceGalleryFailed.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{Saved the photo to {placeName}. Couldn\'t save to the gallery: {error}} other{Saved {count} photos to {placeName}. Couldn\'t save to the gallery: {error}}}'**
  String shotSeriesSavedPlaceGalleryFailed(
    int count,
    String placeName,
    String error,
  );

  /// No description provided for @shotSeriesSavedPlace.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{Saved the photo to {placeName}.} other{Saved {count} photos to {placeName}.}}'**
  String shotSeriesSavedPlace(int count, String placeName);

  /// No description provided for @shotSeriesSavedPlaceAndGallery.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{Saved the photo to {placeName} and the gallery.} other{Saved {count} photos to {placeName} and the gallery.}}'**
  String shotSeriesSavedPlaceAndGallery(int count, String placeName);

  /// No description provided for @shotSeriesDiscardTitle.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{Discard this shot?} other{Discard these {count} shots?}}'**
  String shotSeriesDiscardTitle(int count);

  /// No description provided for @shotSeriesDiscardBody.
  ///
  /// In en, this message translates to:
  /// **'They are only kept here until you pick, so this deletes them.'**
  String get shotSeriesDiscardBody;

  /// No description provided for @shotSeriesDiscardButton.
  ///
  /// In en, this message translates to:
  /// **'Discard'**
  String get shotSeriesDiscardButton;

  /// No description provided for @shotSeriesFrameOf.
  ///
  /// In en, this message translates to:
  /// **'Frame {index} of {total}'**
  String shotSeriesFrameOf(int index, int total);

  /// No description provided for @shotSeriesFrameSingle.
  ///
  /// In en, this message translates to:
  /// **'Frame'**
  String get shotSeriesFrameSingle;

  /// No description provided for @shotSeriesTitleFallback.
  ///
  /// In en, this message translates to:
  /// **'Your shots'**
  String get shotSeriesTitleFallback;

  /// No description provided for @shotSeriesShotCount.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 shot} other{{count} shots}}'**
  String shotSeriesShotCount(int count);

  /// No description provided for @shotSeriesOpeningCamera.
  ///
  /// In en, this message translates to:
  /// **'Opening the camera…'**
  String get shotSeriesOpeningCamera;

  /// No description provided for @shotSeriesReopeningCamera.
  ///
  /// In en, this message translates to:
  /// **'{countLabel} · camera reopening…'**
  String shotSeriesReopeningCamera(String countLabel);

  /// No description provided for @shotSeriesTapToKeep.
  ///
  /// In en, this message translates to:
  /// **'{countLabel} · tap the ones to keep'**
  String shotSeriesTapToKeep(String countLabel);

  /// No description provided for @shotSeriesShotOf.
  ///
  /// In en, this message translates to:
  /// **'Shot {index} of {total}'**
  String shotSeriesShotOf(int index, int total);

  /// No description provided for @shotSeriesTakeMore.
  ///
  /// In en, this message translates to:
  /// **'Take more'**
  String get shotSeriesTakeMore;

  /// No description provided for @shotSeriesPickToKeep.
  ///
  /// In en, this message translates to:
  /// **'Pick to keep'**
  String get shotSeriesPickToKeep;

  /// No description provided for @shotSeriesKeepCount.
  ///
  /// In en, this message translates to:
  /// **'Keep {count}'**
  String shotSeriesKeepCount(int count);

  /// No description provided for @shotSeriesKept.
  ///
  /// In en, this message translates to:
  /// **'Kept'**
  String get shotSeriesKept;

  /// No description provided for @shotSeriesNotKept.
  ///
  /// In en, this message translates to:
  /// **'Not kept'**
  String get shotSeriesNotKept;

  /// No description provided for @cameraDesktopUnsupported.
  ///
  /// In en, this message translates to:
  /// **'Anime Camera is only supported on mobile and Web browsers.'**
  String get cameraDesktopUnsupported;

  /// No description provided for @cameraNotFound.
  ///
  /// In en, this message translates to:
  /// **'No camera found.'**
  String get cameraNotFound;

  /// No description provided for @cameraError.
  ///
  /// In en, this message translates to:
  /// **'Camera error: {error}'**
  String cameraError(String error);

  /// No description provided for @cameraCaptureFailed.
  ///
  /// In en, this message translates to:
  /// **'Capture failed: {error}'**
  String cameraCaptureFailed(String error);

  /// No description provided for @cameraScreenCropFailed.
  ///
  /// In en, this message translates to:
  /// **'Screen crop failed, using original: {error}'**
  String cameraScreenCropFailed(String error);

  /// No description provided for @cameraFlashUnavailable.
  ///
  /// In en, this message translates to:
  /// **'Flash unavailable: {error}'**
  String cameraFlashUnavailable(String error);

  /// No description provided for @cameraZoomUnavailable.
  ///
  /// In en, this message translates to:
  /// **'Zoom unavailable: {error}'**
  String cameraZoomUnavailable(String error);

  /// No description provided for @cameraUseBrowserPicker.
  ///
  /// In en, this message translates to:
  /// **'Use browser camera / photo picker'**
  String get cameraUseBrowserPicker;

  /// No description provided for @cameraGoBack.
  ///
  /// In en, this message translates to:
  /// **'Go Back'**
  String get cameraGoBack;

  /// No description provided for @cameraPickerFailed.
  ///
  /// In en, this message translates to:
  /// **'Could not open picker: {error}'**
  String cameraPickerFailed(String error);

  /// No description provided for @cameraRefLoadFailed.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t load reference frame'**
  String get cameraRefLoadFailed;

  /// No description provided for @cameraFrameModeNative.
  ///
  /// In en, this message translates to:
  /// **'Native'**
  String get cameraFrameModeNative;

  /// No description provided for @cameraFrameModeFill.
  ///
  /// In en, this message translates to:
  /// **'Fill'**
  String get cameraFrameModeFill;

  /// No description provided for @libraryKindAnime.
  ///
  /// In en, this message translates to:
  /// **'Anime'**
  String get libraryKindAnime;

  /// No description provided for @libraryKindTags.
  ///
  /// In en, this message translates to:
  /// **'Tags'**
  String get libraryKindTags;

  /// No description provided for @libraryKindRegions.
  ///
  /// In en, this message translates to:
  /// **'Regions'**
  String get libraryKindRegions;

  /// No description provided for @libraryMoreTooltip.
  ///
  /// In en, this message translates to:
  /// **'More'**
  String get libraryMoreTooltip;

  /// No description provided for @libraryNone.
  ///
  /// In en, this message translates to:
  /// **'None'**
  String get libraryNone;

  /// No description provided for @libraryPlaceCount.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 place} other{{count} places}}'**
  String libraryPlaceCount(int count);

  /// No description provided for @labelRemoveSemantic.
  ///
  /// In en, this message translates to:
  /// **'Remove {name}'**
  String labelRemoveSemantic(String name);

  /// No description provided for @labelAddTitle.
  ///
  /// In en, this message translates to:
  /// **'Add a label'**
  String get labelAddTitle;

  /// No description provided for @labelCreateNamed.
  ///
  /// In en, this message translates to:
  /// **'Create “{name}”'**
  String labelCreateNamed(String name);

  /// No description provided for @labelsTitle.
  ///
  /// In en, this message translates to:
  /// **'Labels'**
  String get labelsTitle;

  /// No description provided for @labelsAllInUse.
  ///
  /// In en, this message translates to:
  /// **'Every label is in use.'**
  String get labelsAllInUse;

  /// No description provided for @labelsDeletedUnused.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{Deleted 1 unused label.} other{Deleted {count} unused labels.}}'**
  String labelsDeletedUnused(int count);

  /// No description provided for @labelsDeleteUnusedMenu.
  ///
  /// In en, this message translates to:
  /// **'Delete unused labels'**
  String get labelsDeleteUnusedMenu;

  /// No description provided for @labelsNewButton.
  ///
  /// In en, this message translates to:
  /// **'New label'**
  String get labelsNewButton;

  /// No description provided for @labelsNewAnimeTitle.
  ///
  /// In en, this message translates to:
  /// **'New anime label'**
  String get labelsNewAnimeTitle;

  /// No description provided for @labelsNewTagTitle.
  ///
  /// In en, this message translates to:
  /// **'New tag label'**
  String get labelsNewTagTitle;

  /// No description provided for @labelsNewRegionTitle.
  ///
  /// In en, this message translates to:
  /// **'New region label'**
  String get labelsNewRegionTitle;

  /// No description provided for @labelsCreated.
  ///
  /// In en, this message translates to:
  /// **'Created “{name}”.'**
  String labelsCreated(String name);

  /// No description provided for @labelsLoadFailed.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t load the labels: {error}'**
  String labelsLoadFailed(String error);

  /// No description provided for @labelsEmptyAnime.
  ///
  /// In en, this message translates to:
  /// **'No anime yet. Add labels on a place, or create them here.'**
  String get labelsEmptyAnime;

  /// No description provided for @labelsEmptyTags.
  ///
  /// In en, this message translates to:
  /// **'No tags yet. Add labels on a place, or create them here.'**
  String get labelsEmptyTags;

  /// No description provided for @labelsEmptyRegions.
  ///
  /// In en, this message translates to:
  /// **'No regions yet. Add labels on a place, or create them here.'**
  String get labelsEmptyRegions;

  /// No description provided for @labelsOptionsTooltip.
  ///
  /// In en, this message translates to:
  /// **'Label options'**
  String get labelsOptionsTooltip;

  /// No description provided for @labelsMergeIntoMenu.
  ///
  /// In en, this message translates to:
  /// **'Merge into…'**
  String get labelsMergeIntoMenu;

  /// No description provided for @labelsRenameTitle.
  ///
  /// In en, this message translates to:
  /// **'Rename label'**
  String get labelsRenameTitle;

  /// No description provided for @labelsRenameMerged.
  ///
  /// In en, this message translates to:
  /// **'“{name}” already existed, so the two were merged.'**
  String labelsRenameMerged(String name);

  /// No description provided for @labelsRenamed.
  ///
  /// In en, this message translates to:
  /// **'Renamed to “{name}”.'**
  String labelsRenamed(String name);

  /// No description provided for @labelsMergeSheetTitle.
  ///
  /// In en, this message translates to:
  /// **'Merge “{name}” into…'**
  String labelsMergeSheetTitle(String name);

  /// No description provided for @labelsMerged.
  ///
  /// In en, this message translates to:
  /// **'Merged “{source}” into “{target}”.'**
  String labelsMerged(String source, String target);

  /// No description provided for @labelsDeleteTitle.
  ///
  /// In en, this message translates to:
  /// **'Delete “{name}”?'**
  String labelsDeleteTitle(String name);

  /// No description provided for @labelsDeleteBodyUnused.
  ///
  /// In en, this message translates to:
  /// **'No place has this label.'**
  String get labelsDeleteBodyUnused;

  /// No description provided for @labelsDeleteBodyUsed.
  ///
  /// In en, this message translates to:
  /// **'It comes off {placesText}. The places stay.'**
  String labelsDeleteBodyUsed(String placesText);

  /// No description provided for @labelsDeleted.
  ///
  /// In en, this message translates to:
  /// **'Deleted “{name}”.'**
  String labelsDeleted(String name);

  /// No description provided for @libraryBulkAddSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Places already in the trip are skipped. The rest wait in its backlog.'**
  String get libraryBulkAddSubtitle;

  /// No description provided for @libraryBulkAdded.
  ///
  /// In en, this message translates to:
  /// **'Added {placesText} to {tripTitle}.'**
  String libraryBulkAdded(String placesText, String tripTitle);

  /// No description provided for @libraryBulkAddedSkipped.
  ///
  /// In en, this message translates to:
  /// **'Added {placesText} to {tripTitle} ({skipped} already there).'**
  String libraryBulkAddedSkipped(
    String placesText,
    String tripTitle,
    int skipped,
  );

  /// No description provided for @libraryMergeTitle.
  ///
  /// In en, this message translates to:
  /// **'Merge {placesText}'**
  String libraryMergeTitle(String placesText);

  /// No description provided for @libraryMergeBody.
  ///
  /// In en, this message translates to:
  /// **'For one spot saved more than once. Pick the one to keep: its name and facts stay. The others\' labels, frames, photos and visits move to it, their notes are added to its note, and trips that used them switch to it.'**
  String get libraryMergeBody;

  /// No description provided for @libraryKeepButton.
  ///
  /// In en, this message translates to:
  /// **'Keep'**
  String get libraryKeepButton;

  /// No description provided for @libraryMergedPlaces.
  ///
  /// In en, this message translates to:
  /// **'Merged {placesText} into {name}.'**
  String libraryMergedPlaces(String placesText, String name);

  /// No description provided for @libraryBulkRemoveTitle.
  ///
  /// In en, this message translates to:
  /// **'Remove {placesText} from your library?'**
  String libraryBulkRemoveTitle(String placesText);

  /// No description provided for @libraryBulkRemoveDeletedPart.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{One is deleted, with its notes and photos.} other{{count} are deleted, with their notes and photos.}}'**
  String libraryBulkRemoveDeletedPart(int count);

  /// No description provided for @libraryBulkRemoveHiddenPart.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{One is in trips, so it stays there and is only hidden here.} other{{count} are in trips, so they stay there and are only hidden here.}}'**
  String libraryBulkRemoveHiddenPart(int count);

  /// No description provided for @libraryRemoveButton.
  ///
  /// In en, this message translates to:
  /// **'Remove'**
  String get libraryRemoveButton;

  /// No description provided for @libraryBulkRemovedDeleted.
  ///
  /// In en, this message translates to:
  /// **'Deleted {placesText}.'**
  String libraryBulkRemovedDeleted(String placesText);

  /// No description provided for @libraryBulkRemovedHidden.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{Hid {placesText} that is in trips.} other{Hid {placesText} that are in trips.}}'**
  String libraryBulkRemovedHidden(int count, String placesText);

  /// No description provided for @libraryStopSelectingTooltip.
  ///
  /// In en, this message translates to:
  /// **'Stop selecting'**
  String get libraryStopSelectingTooltip;

  /// No description provided for @librarySelectedCount.
  ///
  /// In en, this message translates to:
  /// **'{count} selected'**
  String librarySelectedCount(int count);

  /// No description provided for @librarySelectAllTooltip.
  ///
  /// In en, this message translates to:
  /// **'Select all'**
  String get librarySelectAllTooltip;

  /// No description provided for @libraryEditLabelsTooltip.
  ///
  /// In en, this message translates to:
  /// **'Edit labels'**
  String get libraryEditLabelsTooltip;

  /// No description provided for @libraryMergePlacesTooltip.
  ///
  /// In en, this message translates to:
  /// **'Merge places'**
  String get libraryMergePlacesTooltip;

  /// No description provided for @libraryRemoveFromLibrary.
  ///
  /// In en, this message translates to:
  /// **'Remove from library'**
  String get libraryRemoveFromLibrary;

  /// No description provided for @libraryImportAnitabi.
  ///
  /// In en, this message translates to:
  /// **'Import from Anitabi'**
  String get libraryImportAnitabi;

  /// No description provided for @libraryShowAsList.
  ///
  /// In en, this message translates to:
  /// **'Show as a list'**
  String get libraryShowAsList;

  /// No description provided for @libraryShowOnMap.
  ///
  /// In en, this message translates to:
  /// **'Show on a map'**
  String get libraryShowOnMap;

  /// No description provided for @libraryLoadFailed.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t load your library: {error}'**
  String libraryLoadFailed(String error);

  /// No description provided for @librarySearchHint.
  ///
  /// In en, this message translates to:
  /// **'Search places and labels'**
  String get librarySearchHint;

  /// No description provided for @libraryClearSearchTooltip.
  ///
  /// In en, this message translates to:
  /// **'Clear the search'**
  String get libraryClearSearchTooltip;

  /// No description provided for @libraryNoPlacesMatch.
  ///
  /// In en, this message translates to:
  /// **'No places match.'**
  String get libraryNoPlacesMatch;

  /// No description provided for @libraryNoSavedPlaces.
  ///
  /// In en, this message translates to:
  /// **'No saved places. Places that are only in trips are hidden.'**
  String get libraryNoSavedPlaces;

  /// No description provided for @libraryAddPlaceFab.
  ///
  /// In en, this message translates to:
  /// **'Add place'**
  String get libraryAddPlaceFab;

  /// No description provided for @libraryBulkLabelsTitle.
  ///
  /// In en, this message translates to:
  /// **'Labels for {placesText}'**
  String libraryBulkLabelsTitle(String placesText);

  /// No description provided for @libraryBulkLabelAdded.
  ///
  /// In en, this message translates to:
  /// **'Added “{name}” to {placesText}.'**
  String libraryBulkLabelAdded(String name, String placesText);

  /// No description provided for @libraryAddLabelToAll.
  ///
  /// In en, this message translates to:
  /// **'Add a label to all'**
  String get libraryAddLabelToAll;

  /// No description provided for @libraryOnThesePlaces.
  ///
  /// In en, this message translates to:
  /// **'On these places'**
  String get libraryOnThesePlaces;

  /// No description provided for @libraryOnCountOfTotal.
  ///
  /// In en, this message translates to:
  /// **'On {count} of {total}'**
  String libraryOnCountOfTotal(int count, int total);

  /// No description provided for @libraryBulkLabelRemoved.
  ///
  /// In en, this message translates to:
  /// **'Took “{name}” off {placesText}.'**
  String libraryBulkLabelRemoved(String name, String placesText);

  /// No description provided for @libraryRemoveFromAll.
  ///
  /// In en, this message translates to:
  /// **'Remove from all'**
  String get libraryRemoveFromAll;

  /// No description provided for @libraryOnlyInTripsCount.
  ///
  /// In en, this message translates to:
  /// **'Only in trips · {count}'**
  String libraryOnlyInTripsCount(int count);

  /// No description provided for @libraryClearLabels.
  ///
  /// In en, this message translates to:
  /// **'Clear labels'**
  String get libraryClearLabels;

  /// No description provided for @libraryLabelFilterHint.
  ///
  /// In en, this message translates to:
  /// **'Places with any of the picked labels are shown.'**
  String get libraryLabelFilterHint;

  /// No description provided for @librarySearchShort.
  ///
  /// In en, this message translates to:
  /// **'Search'**
  String get librarySearchShort;

  /// No description provided for @libraryShowPlaces.
  ///
  /// In en, this message translates to:
  /// **'Show places'**
  String get libraryShowPlaces;

  /// No description provided for @libraryOnlyInTrips.
  ///
  /// In en, this message translates to:
  /// **'Only in trips'**
  String get libraryOnlyInTrips;

  /// No description provided for @libraryInTripsBadge.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{In 1 trip} other{In {count} trips}}'**
  String libraryInTripsBadge(int count);

  /// No description provided for @libraryOpenButton.
  ///
  /// In en, this message translates to:
  /// **'Open'**
  String get libraryOpenButton;

  /// No description provided for @libraryEmptyTitle.
  ///
  /// In en, this message translates to:
  /// **'Your library is empty'**
  String get libraryEmptyTitle;

  /// No description provided for @libraryEmptyBody.
  ///
  /// In en, this message translates to:
  /// **'Save the places you want to visit, and label them by anime, tag and region.'**
  String get libraryEmptyBody;

  /// No description provided for @libraryEmptyAddPlace.
  ///
  /// In en, this message translates to:
  /// **'Add a place'**
  String get libraryEmptyAddPlace;

  /// No description provided for @libraryEmptyRestoreBackup.
  ///
  /// In en, this message translates to:
  /// **'Restore from a backup file'**
  String get libraryEmptyRestoreBackup;

  /// No description provided for @tripPickerLoadFailed.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t load your trips: {error}'**
  String tripPickerLoadFailed(String error);

  /// No description provided for @tripPickerTitle.
  ///
  /// In en, this message translates to:
  /// **'Add to a trip'**
  String get tripPickerTitle;

  /// No description provided for @tripPickerDefaultSubtitle.
  ///
  /// In en, this message translates to:
  /// **'It waits in the trip\'s backlog until you plan it.'**
  String get tripPickerDefaultSubtitle;

  /// No description provided for @tripPickerEmpty.
  ///
  /// In en, this message translates to:
  /// **'You have no trips yet. Create one in My Trips.'**
  String get tripPickerEmpty;

  /// No description provided for @tripPickerAlreadyInRepeat.
  ///
  /// In en, this message translates to:
  /// **'Already in this trip. Pick it to add a second stop.'**
  String get tripPickerAlreadyInRepeat;

  /// No description provided for @tripPickerAlreadyIn.
  ///
  /// In en, this message translates to:
  /// **'Already in this trip'**
  String get tripPickerAlreadyIn;

  /// No description provided for @tripPickerStopCount.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 stop} other{{count} stops}}'**
  String tripPickerStopCount(int count);

  /// No description provided for @backupWebUnavailableTitle.
  ///
  /// In en, this message translates to:
  /// **'Not available on Web'**
  String get backupWebUnavailableTitle;

  /// No description provided for @backupWebBackupBody.
  ///
  /// In en, this message translates to:
  /// **'Offline library backup files require the mobile or desktop app.'**
  String get backupWebBackupBody;

  /// No description provided for @backupWebRestoreBody.
  ///
  /// In en, this message translates to:
  /// **'Restoring from a backup file requires the mobile or desktop app.'**
  String get backupWebRestoreBody;

  /// No description provided for @backupConfirmBody.
  ///
  /// In en, this message translates to:
  /// **'{contents}, about {size}.\n\nShared trips aren\'t in the file: they come back when you sign in on the new phone. Frames you added to them yourself are in it.'**
  String backupConfirmBody(String contents, String size);

  /// No description provided for @backupConfirmButton.
  ///
  /// In en, this message translates to:
  /// **'Back up'**
  String get backupConfirmButton;

  /// No description provided for @backupProgressTitle.
  ///
  /// In en, this message translates to:
  /// **'Backing up'**
  String get backupProgressTitle;

  /// No description provided for @backupFailedTitle.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t back up'**
  String get backupFailedTitle;

  /// No description provided for @backupCannotRestoreTitle.
  ///
  /// In en, this message translates to:
  /// **'Can\'t restore this file'**
  String get backupCannotRestoreTitle;

  /// No description provided for @backupRestoreConfirmTitle.
  ///
  /// In en, this message translates to:
  /// **'Restore from this backup?'**
  String get backupRestoreConfirmTitle;

  /// No description provided for @backupRestoreConfirmBodyUndated.
  ///
  /// In en, this message translates to:
  /// **'It has {contents}.\n\nNothing on this phone is changed or removed: only what isn\'t here yet is added.'**
  String backupRestoreConfirmBodyUndated(String contents);

  /// No description provided for @backupRestoreConfirmBodyDated.
  ///
  /// In en, this message translates to:
  /// **'Backed up on {date}: {contents}.\n\nNothing on this phone is changed or removed: only what isn\'t here yet is added.'**
  String backupRestoreConfirmBodyDated(String date, String contents);

  /// No description provided for @backupRestoreButton.
  ///
  /// In en, this message translates to:
  /// **'Restore'**
  String get backupRestoreButton;

  /// No description provided for @backupRestoringTitle.
  ///
  /// In en, this message translates to:
  /// **'Restoring'**
  String get backupRestoringTitle;

  /// No description provided for @backupRestoreFailedTitle.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t restore'**
  String get backupRestoreFailedTitle;

  /// No description provided for @backupRestoredTitle.
  ///
  /// In en, this message translates to:
  /// **'Restored'**
  String get backupRestoredTitle;

  /// No description provided for @backupCountPlaces.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{{formatted} place} other{{formatted} places}}'**
  String backupCountPlaces(int count, String formatted);

  /// No description provided for @backupCountPrivateTrips.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{{formatted} private trip} other{{formatted} private trips}}'**
  String backupCountPrivateTrips(int count, String formatted);

  /// No description provided for @backupCountPhotos.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{{formatted} photo} other{{formatted} photos}}'**
  String backupCountPhotos(int count, String formatted);

  /// No description provided for @backupCountFrames.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{{formatted} frame} other{{formatted} frames}}'**
  String backupCountFrames(int count, String formatted);

  /// No description provided for @backupCountFiles.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{{formatted} file} other{{formatted} files}}'**
  String backupCountFiles(int count, String formatted);

  /// No description provided for @backupListSeparator.
  ///
  /// In en, this message translates to:
  /// **', '**
  String get backupListSeparator;

  /// No description provided for @backupListLastSeparator.
  ///
  /// In en, this message translates to:
  /// **' and '**
  String get backupListLastSeparator;

  /// No description provided for @backupRestoreNothingNew.
  ///
  /// In en, this message translates to:
  /// **'Nothing new to add: this phone already had everything in the backup.'**
  String get backupRestoreNothingNew;

  /// No description provided for @backupRestoreAdded.
  ///
  /// In en, this message translates to:
  /// **'Added {items}.'**
  String backupRestoreAdded(String items);

  /// No description provided for @backupRestoreAlreadyHere.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{One place or trip was already here and left as it was.} other{{formatted} places and trips were already here and left as they were.}}'**
  String backupRestoreAlreadyHere(int count, String formatted);

  /// No description provided for @backupRestoreSharedNote.
  ///
  /// In en, this message translates to:
  /// **'Shared trips come back when you sign in.'**
  String get backupRestoreSharedNote;

  /// No description provided for @backupUnder1Mb.
  ///
  /// In en, this message translates to:
  /// **'under 1 MB'**
  String get backupUnder1Mb;

  /// No description provided for @backupOkButton.
  ///
  /// In en, this message translates to:
  /// **'OK'**
  String get backupOkButton;

  /// No description provided for @backupGettingReady.
  ///
  /// In en, this message translates to:
  /// **'Getting ready…'**
  String get backupGettingReady;

  /// No description provided for @backupFileProgress.
  ///
  /// In en, this message translates to:
  /// **'{done} of {totalFiles}'**
  String backupFileProgress(String done, String totalFiles);

  /// No description provided for @compareSideYourPlace.
  ///
  /// In en, this message translates to:
  /// **'Your place'**
  String get compareSideYourPlace;

  /// No description provided for @compareSideThisStop.
  ///
  /// In en, this message translates to:
  /// **'This stop'**
  String get compareSideThisStop;

  /// No description provided for @compareSideYourLibrary.
  ///
  /// In en, this message translates to:
  /// **'Your library'**
  String get compareSideYourLibrary;

  /// No description provided for @compareDirN.
  ///
  /// In en, this message translates to:
  /// **'N'**
  String get compareDirN;

  /// No description provided for @compareDirNE.
  ///
  /// In en, this message translates to:
  /// **'NE'**
  String get compareDirNE;

  /// No description provided for @compareDirE.
  ///
  /// In en, this message translates to:
  /// **'E'**
  String get compareDirE;

  /// No description provided for @compareDirSE.
  ///
  /// In en, this message translates to:
  /// **'SE'**
  String get compareDirSE;

  /// No description provided for @compareDirS.
  ///
  /// In en, this message translates to:
  /// **'S'**
  String get compareDirS;

  /// No description provided for @compareDirSW.
  ///
  /// In en, this message translates to:
  /// **'SW'**
  String get compareDirSW;

  /// No description provided for @compareDirW.
  ///
  /// In en, this message translates to:
  /// **'W'**
  String get compareDirW;

  /// No description provided for @compareDirNW.
  ///
  /// In en, this message translates to:
  /// **'NW'**
  String get compareDirNW;

  /// No description provided for @compareFieldName.
  ///
  /// In en, this message translates to:
  /// **'Name'**
  String get compareFieldName;

  /// No description provided for @compareFieldLocation.
  ///
  /// In en, this message translates to:
  /// **'Location'**
  String get compareFieldLocation;

  /// No description provided for @compareFieldDescription.
  ///
  /// In en, this message translates to:
  /// **'Description'**
  String get compareFieldDescription;

  /// No description provided for @compareFieldAddress.
  ///
  /// In en, this message translates to:
  /// **'Address'**
  String get compareFieldAddress;

  /// No description provided for @compareFieldOpeningHours.
  ///
  /// In en, this message translates to:
  /// **'Opening hours'**
  String get compareFieldOpeningHours;

  /// No description provided for @compareFieldContact.
  ///
  /// In en, this message translates to:
  /// **'Contact'**
  String get compareFieldContact;

  /// No description provided for @compareFieldGettingThere.
  ///
  /// In en, this message translates to:
  /// **'Getting there'**
  String get compareFieldGettingThere;

  /// No description provided for @compareFieldLinks.
  ///
  /// In en, this message translates to:
  /// **'Links'**
  String get compareFieldLinks;

  /// No description provided for @compareFieldSourceLink.
  ///
  /// In en, this message translates to:
  /// **'Source link'**
  String get compareFieldSourceLink;

  /// No description provided for @compareNounName.
  ///
  /// In en, this message translates to:
  /// **'name'**
  String get compareNounName;

  /// No description provided for @compareNounDescription.
  ///
  /// In en, this message translates to:
  /// **'description'**
  String get compareNounDescription;

  /// No description provided for @compareNounAddress.
  ///
  /// In en, this message translates to:
  /// **'address'**
  String get compareNounAddress;

  /// No description provided for @compareNounOpeningHours.
  ///
  /// In en, this message translates to:
  /// **'opening hours'**
  String get compareNounOpeningHours;

  /// No description provided for @compareNounContact.
  ///
  /// In en, this message translates to:
  /// **'contact'**
  String get compareNounContact;

  /// No description provided for @compareNounAccessTips.
  ///
  /// In en, this message translates to:
  /// **'way to get there'**
  String get compareNounAccessTips;

  /// No description provided for @compareNounLinks.
  ///
  /// In en, this message translates to:
  /// **'links'**
  String get compareNounLinks;

  /// No description provided for @compareNounSourceUrl.
  ///
  /// In en, this message translates to:
  /// **'source link'**
  String get compareNounSourceUrl;

  /// No description provided for @compareHintPuts.
  ///
  /// In en, this message translates to:
  /// **'{other} puts this spot {where}'**
  String compareHintPuts(String other, String where);

  /// No description provided for @compareHintMoved.
  ///
  /// In en, this message translates to:
  /// **'{other} moved this spot {where}'**
  String compareHintMoved(String other, String where);

  /// No description provided for @compareHintWithOneMore.
  ///
  /// In en, this message translates to:
  /// **'{lead}, and a different {noun}'**
  String compareHintWithOneMore(String lead, String noun);

  /// No description provided for @compareHintWithMore.
  ///
  /// In en, this message translates to:
  /// **'{lead}, and {count} more differences'**
  String compareHintWithMore(String lead, int count);

  /// No description provided for @compareHintDifferentField.
  ///
  /// In en, this message translates to:
  /// **'{other} has a different {noun}'**
  String compareHintDifferentField(String other, String noun);

  /// No description provided for @compareHintDiffersIn.
  ///
  /// In en, this message translates to:
  /// **'{other} differs in {count} things'**
  String compareHintDiffersIn(String other, int count);

  /// No description provided for @compareHintHasChanges.
  ///
  /// In en, this message translates to:
  /// **'{other} has {count} changes to this spot'**
  String compareHintHasChanges(String other, int count);

  /// No description provided for @compareButton.
  ///
  /// In en, this message translates to:
  /// **'Compare'**
  String get compareButton;

  /// No description provided for @compareSheetTitleStopLibrary.
  ///
  /// In en, this message translates to:
  /// **'This stop and your library'**
  String get compareSheetTitleStopLibrary;

  /// No description provided for @compareSheetTitlePlaceAnitabi.
  ///
  /// In en, this message translates to:
  /// **'Your place and Anitabi'**
  String get compareSheetTitlePlaceAnitabi;

  /// No description provided for @compareSheetViewerOnly.
  ///
  /// In en, this message translates to:
  /// **'You can only view this trip, so its stop stays as it is.'**
  String get compareSheetViewerOnly;

  /// No description provided for @compareSheetExplainStopLibrary.
  ///
  /// In en, this message translates to:
  /// **'Use this copies your library\'s value into this stop. Keep mine stops showing the difference.'**
  String get compareSheetExplainStopLibrary;

  /// No description provided for @compareSheetExplainPlaceAnitabi.
  ///
  /// In en, this message translates to:
  /// **'Use this copies Anitabi\'s value into your place. Keep mine stops showing the difference.'**
  String get compareSheetExplainPlaceAnitabi;

  /// No description provided for @compareNothing.
  ///
  /// In en, this message translates to:
  /// **'Nothing'**
  String get compareNothing;

  /// No description provided for @compareLocationStopFromLibrary.
  ///
  /// In en, this message translates to:
  /// **'{other}: {where} of this stop'**
  String compareLocationStopFromLibrary(String other, String where);

  /// No description provided for @compareLocationPlaceFromAnitabi.
  ///
  /// In en, this message translates to:
  /// **'{other}: {where} of your place'**
  String compareLocationPlaceFromAnitabi(String other, String where);

  /// No description provided for @compareKeepMine.
  ///
  /// In en, this message translates to:
  /// **'Keep mine'**
  String get compareKeepMine;

  /// No description provided for @compareUseThis.
  ///
  /// In en, this message translates to:
  /// **'Use this'**
  String get compareUseThis;

  /// No description provided for @anitabiFrameSemantic.
  ///
  /// In en, this message translates to:
  /// **'Frame of {name}'**
  String anitabiFrameSemantic(String name);

  /// No description provided for @anitabiNoSpots.
  ///
  /// In en, this message translates to:
  /// **'Anitabi has no spots for this anime yet.'**
  String get anitabiNoSpots;

  /// No description provided for @anitabiBlocked.
  ///
  /// In en, this message translates to:
  /// **'Anitabi is refusing this network for now. That usually clears within a day; trying again right away makes it last longer.'**
  String get anitabiBlocked;

  /// No description provided for @anitabiUnreachable.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t reach Anitabi. Check the connection and try again.'**
  String get anitabiUnreachable;

  /// No description provided for @anitabiSaveToLibrary.
  ///
  /// In en, this message translates to:
  /// **'Save to the library'**
  String get anitabiSaveToLibrary;

  /// No description provided for @anitabiSaveToLibrarySubtitle.
  ///
  /// In en, this message translates to:
  /// **'{count} spots, labelled with the anime'**
  String anitabiSaveToLibrarySubtitle(int count);

  /// No description provided for @anitabiSaveAndAddToTrip.
  ///
  /// In en, this message translates to:
  /// **'Save, and add them to a trip'**
  String get anitabiSaveAndAddToTrip;

  /// No description provided for @anitabiSaveAndAddSubtitle.
  ///
  /// In en, this message translates to:
  /// **'They wait in the trip\'s backlog until you plan them'**
  String get anitabiSaveAndAddSubtitle;

  /// No description provided for @anitabiTripPickerSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Spots already in the trip are skipped.'**
  String get anitabiTripPickerSubtitle;

  /// No description provided for @anitabiSavingSpots.
  ///
  /// In en, this message translates to:
  /// **'Saving spots…'**
  String get anitabiSavingSpots;

  /// No description provided for @anitabiDownloadingFrames.
  ///
  /// In en, this message translates to:
  /// **'Downloading frames ({done}/{total})…'**
  String anitabiDownloadingFrames(int done, int total);

  /// No description provided for @anitabiAddingToTrip.
  ///
  /// In en, this message translates to:
  /// **'Adding to {tripTitle}…'**
  String anitabiAddingToTrip(String tripTitle);

  /// No description provided for @anitabiImportedNew.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{Imported 1 new spot.} other{Imported {count} new spots.}}'**
  String anitabiImportedNew(int count);

  /// No description provided for @anitabiAlreadyInLibrary.
  ///
  /// In en, this message translates to:
  /// **'{count} were already in your library.'**
  String anitabiAlreadyInLibrary(int count);

  /// No description provided for @anitabiAddedToTripSummary.
  ///
  /// In en, this message translates to:
  /// **'Added {count} to {tripTitle}.'**
  String anitabiAddedToTripSummary(int count, String tripTitle);

  /// No description provided for @anitabiFramesDownloading.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 anime frame is downloading.} other{{count} anime frames are downloading.}}'**
  String anitabiFramesDownloading(int count);

  /// No description provided for @anitabiImportFailed.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t import the spots: {error}'**
  String anitabiImportFailed(String error);

  /// No description provided for @anitabiSearchHint.
  ///
  /// In en, this message translates to:
  /// **'Anime title, e.g. 響け！ユーフォニアム'**
  String get anitabiSearchHint;

  /// No description provided for @anitabiSearchIntro.
  ///
  /// In en, this message translates to:
  /// **'Find the anime, then pick which of its pilgrimage spots to save. Spots and frames come from Anitabi (anitabi.cn) under CC BY-NC-SA 4.0.'**
  String get anitabiSearchIntro;

  /// No description provided for @anitabiNoAnimeFound.
  ///
  /// In en, this message translates to:
  /// **'No anime found. Try the Japanese title.'**
  String get anitabiNoAnimeFound;

  /// No description provided for @anitabiLoadingSpots.
  ///
  /// In en, this message translates to:
  /// **'Loading the spots from Anitabi…'**
  String get anitabiLoadingSpots;

  /// No description provided for @anitabiSpotCount.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 spot} other{{count} spots}}'**
  String anitabiSpotCount(int count);

  /// No description provided for @anitabiWithoutLocation.
  ///
  /// In en, this message translates to:
  /// **'{count} without a location'**
  String anitabiWithoutLocation(int count);

  /// No description provided for @anitabiChipAll.
  ///
  /// In en, this message translates to:
  /// **'All {count}'**
  String anitabiChipAll(int count);

  /// No description provided for @anitabiChipWithFrames.
  ///
  /// In en, this message translates to:
  /// **'With frames {count}'**
  String anitabiChipWithFrames(int count);

  /// No description provided for @anitabiInYourLibrary.
  ///
  /// In en, this message translates to:
  /// **'in your library'**
  String get anitabiInYourLibrary;

  /// No description provided for @anitabiNoLocationLabel.
  ///
  /// In en, this message translates to:
  /// **'no location on Anitabi'**
  String get anitabiNoLocationLabel;

  /// No description provided for @anitabiImporting.
  ///
  /// In en, this message translates to:
  /// **'Importing…'**
  String get anitabiImporting;

  /// No description provided for @anitabiImportButton.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{Import 1 spot} other{Import {count} spots}}'**
  String anitabiImportButton(int count);

  /// No description provided for @placeNameRequired.
  ///
  /// In en, this message translates to:
  /// **'Give the place a name.'**
  String get placeNameRequired;

  /// No description provided for @placeSaved.
  ///
  /// In en, this message translates to:
  /// **'Saved.'**
  String get placeSaved;

  /// No description provided for @placeEditingTitle.
  ///
  /// In en, this message translates to:
  /// **'Editing'**
  String get placeEditingTitle;

  /// No description provided for @placeAddAnimeFrames.
  ///
  /// In en, this message translates to:
  /// **'Add anime frames'**
  String get placeAddAnimeFrames;

  /// No description provided for @placeUseAsCoverMenu.
  ///
  /// In en, this message translates to:
  /// **'Use this frame as the cover'**
  String get placeUseAsCoverMenu;

  /// No description provided for @placeSaveToLibrary.
  ///
  /// In en, this message translates to:
  /// **'Save to library'**
  String get placeSaveToLibrary;

  /// No description provided for @placeAddToTrip.
  ///
  /// In en, this message translates to:
  /// **'Add to trip'**
  String get placeAddToTrip;

  /// No description provided for @placeVisitAlreadyToday.
  ///
  /// In en, this message translates to:
  /// **'Today is on record already.'**
  String get placeVisitAlreadyToday;

  /// No description provided for @placeVisitAddedToday.
  ///
  /// In en, this message translates to:
  /// **'Added a visit for today.'**
  String get placeVisitAddedToday;

  /// No description provided for @placeAboutThisSpot.
  ///
  /// In en, this message translates to:
  /// **'About this spot'**
  String get placeAboutThisSpot;

  /// No description provided for @placeMyNote.
  ///
  /// In en, this message translates to:
  /// **'My note'**
  String get placeMyNote;

  /// No description provided for @placeMyNoteHint.
  ///
  /// In en, this message translates to:
  /// **'Notes only you can see, in every trip: angles, gear, what to try next time'**
  String get placeMyNoteHint;

  /// No description provided for @placeFrameNotOnPhone.
  ///
  /// In en, this message translates to:
  /// **'This frame isn\'t on this phone yet. Try again when you\'re online.'**
  String get placeFrameNotOnPhone;

  /// No description provided for @placeAddedGalleryFrames.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{Added 1 frame (saved on this phone only — gallery frames do not auto-sync).} other{Added {count} frames (saved on this phone only — gallery frames do not auto-sync).}}'**
  String placeAddedGalleryFrames(int count);

  /// No description provided for @placeAddedImageLink.
  ///
  /// In en, this message translates to:
  /// **'Added image link.'**
  String get placeAddedImageLink;

  /// No description provided for @placeCoverUpdated.
  ///
  /// In en, this message translates to:
  /// **'This frame is now the cover.'**
  String get placeCoverUpdated;

  /// No description provided for @placeSavedToLibrary.
  ///
  /// In en, this message translates to:
  /// **'Saved to your library.'**
  String get placeSavedToLibrary;

  /// No description provided for @placeDeleteTitle.
  ///
  /// In en, this message translates to:
  /// **'Delete “{name}”?'**
  String placeDeleteTitle(String name);

  /// No description provided for @placeDeleteBody.
  ///
  /// In en, this message translates to:
  /// **'Its frames, notes and photos are deleted with it. Your labels stay.'**
  String get placeDeleteBody;

  /// No description provided for @placeDeleted.
  ///
  /// In en, this message translates to:
  /// **'Deleted {name}.'**
  String placeDeleted(String name);

  /// No description provided for @placeRemovedKeptInTrips.
  ///
  /// In en, this message translates to:
  /// **'Removed from your library. Its trips keep it.'**
  String get placeRemovedKeptInTrips;

  /// No description provided for @placeDirectionsFailed.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t open a maps app.'**
  String get placeDirectionsFailed;

  /// No description provided for @placeAnitabiMissing.
  ///
  /// In en, this message translates to:
  /// **'Anitabi\'s data for this spot isn\'t on this phone any more.'**
  String get placeAnitabiMissing;

  /// No description provided for @placeUpdateFailed.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t change the place: {error}'**
  String placeUpdateFailed(String error);

  /// No description provided for @placeAddAgainTitle.
  ///
  /// In en, this message translates to:
  /// **'Add “{name}” again?'**
  String placeAddAgainTitle(String name);

  /// No description provided for @placeAddSecondStopAction.
  ///
  /// In en, this message translates to:
  /// **'Add a second stop'**
  String get placeAddSecondStopAction;

  /// No description provided for @placeAddAgainMessage.
  ///
  /// In en, this message translates to:
  /// **'{tripTitle} already has it. A second stop gets its own plan, for example one visit at dusk and one at night. Name it so the two are easy to tell apart.'**
  String placeAddAgainMessage(String tripTitle);

  /// No description provided for @placeAddedToTrip.
  ///
  /// In en, this message translates to:
  /// **'Added to {tripTitle}. It waits in the backlog until you plan it.'**
  String placeAddedToTrip(String tripTitle);

  /// No description provided for @placeAnimeFrameFallback.
  ///
  /// In en, this message translates to:
  /// **'Anime frame'**
  String get placeAnimeFrameFallback;

  /// No description provided for @placeUseAsCover.
  ///
  /// In en, this message translates to:
  /// **'Use as cover'**
  String get placeUseAsCover;

  /// No description provided for @placeDeletedFrame.
  ///
  /// In en, this message translates to:
  /// **'Deleted the frame.'**
  String get placeDeletedFrame;

  /// No description provided for @placeFactGettingThere.
  ///
  /// In en, this message translates to:
  /// **'Getting there'**
  String get placeFactGettingThere;

  /// No description provided for @placeFactAbout.
  ///
  /// In en, this message translates to:
  /// **'About'**
  String get placeFactAbout;

  /// No description provided for @placeFactHours.
  ///
  /// In en, this message translates to:
  /// **'Hours'**
  String get placeFactHours;

  /// No description provided for @placeFactContact.
  ///
  /// In en, this message translates to:
  /// **'Contact'**
  String get placeFactContact;

  /// No description provided for @placeFactLinks.
  ///
  /// In en, this message translates to:
  /// **'Links'**
  String get placeFactLinks;

  /// No description provided for @placeLabelChip.
  ///
  /// In en, this message translates to:
  /// **'Label'**
  String get placeLabelChip;

  /// No description provided for @placeSourceAnitabi.
  ///
  /// In en, this message translates to:
  /// **'Spot data from Anitabi, CC BY-NC-SA 4.0'**
  String get placeSourceAnitabi;

  /// No description provided for @placeSourceOther.
  ///
  /// In en, this message translates to:
  /// **'Spot data from {source}'**
  String placeSourceOther(String source);

  /// No description provided for @placeInYourTrips.
  ///
  /// In en, this message translates to:
  /// **'In your trips'**
  String get placeInYourTrips;

  /// No description provided for @placeNoDatesYet.
  ///
  /// In en, this message translates to:
  /// **'No dates yet'**
  String get placeNoDatesYet;

  /// No description provided for @placeNoFramesYet.
  ///
  /// In en, this message translates to:
  /// **'No anime frames yet'**
  String get placeNoFramesYet;

  /// No description provided for @placeAddFrameButton.
  ///
  /// In en, this message translates to:
  /// **'Add a frame'**
  String get placeAddFrameButton;

  /// No description provided for @placeFrameSemantic.
  ///
  /// In en, this message translates to:
  /// **'Anime frame {index}'**
  String placeFrameSemantic(int index);

  /// No description provided for @placePreviousFrame.
  ///
  /// In en, this message translates to:
  /// **'Previous frame'**
  String get placePreviousFrame;

  /// No description provided for @placeNextFrame.
  ///
  /// In en, this message translates to:
  /// **'Next frame'**
  String get placeNextFrame;

  /// No description provided for @placeFrameDotLabel.
  ///
  /// In en, this message translates to:
  /// **'Frame {index}'**
  String placeFrameDotLabel(int index);

  /// No description provided for @placeTakePhotoNoFrame.
  ///
  /// In en, this message translates to:
  /// **'no frame'**
  String get placeTakePhotoNoFrame;

  /// No description provided for @placeTakePhotoWithFrame.
  ///
  /// In en, this message translates to:
  /// **'with this frame'**
  String get placeTakePhotoWithFrame;

  /// No description provided for @placeFloatFrame.
  ///
  /// In en, this message translates to:
  /// **'Float frame'**
  String get placeFloatFrame;

  /// No description provided for @placeDirections.
  ///
  /// In en, this message translates to:
  /// **'Directions'**
  String get placeDirections;

  /// No description provided for @scopeSharedWithTrip.
  ///
  /// In en, this message translates to:
  /// **'Shared with the trip'**
  String get scopeSharedWithTrip;

  /// No description provided for @scopeOnlyYou.
  ///
  /// In en, this message translates to:
  /// **'Only you'**
  String get scopeOnlyYou;

  /// No description provided for @visitsNotVisited.
  ///
  /// In en, this message translates to:
  /// **'Not visited yet'**
  String get visitsNotVisited;

  /// No description provided for @visitsCount.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{Visited once} other{Visited {count} times}}'**
  String visitsCount(int count);

  /// No description provided for @visitsLastDate.
  ///
  /// In en, this message translates to:
  /// **'last {date}'**
  String visitsLastDate(String date);

  /// No description provided for @visitsImHere.
  ///
  /// In en, this message translates to:
  /// **'I\'m here'**
  String get visitsImHere;

  /// No description provided for @placeFieldAddress.
  ///
  /// In en, this message translates to:
  /// **'Address'**
  String get placeFieldAddress;

  /// No description provided for @placeFieldGettingThereHint.
  ///
  /// In en, this message translates to:
  /// **'Nearest station, where to stand, the best time of day'**
  String get placeFieldGettingThereHint;

  /// No description provided for @placeFieldLinksHint.
  ///
  /// In en, this message translates to:
  /// **'One link per line'**
  String get placeFieldLinksHint;

  /// No description provided for @placeEditTooltip.
  ///
  /// In en, this message translates to:
  /// **'Edit'**
  String get placeEditTooltip;

  /// No description provided for @placeDiscardChangesTitle.
  ///
  /// In en, this message translates to:
  /// **'Discard your changes?'**
  String get placeDiscardChangesTitle;

  /// No description provided for @placeKeepEditing.
  ///
  /// In en, this message translates to:
  /// **'Keep editing'**
  String get placeKeepEditing;

  /// No description provided for @placeDiscardButton.
  ///
  /// In en, this message translates to:
  /// **'Discard'**
  String get placeDiscardButton;

  /// No description provided for @placeMyPhotos.
  ///
  /// In en, this message translates to:
  /// **'My photos'**
  String get placeMyPhotos;

  /// No description provided for @placeAddPhotosTooltip.
  ///
  /// In en, this message translates to:
  /// **'Add photos'**
  String get placeAddPhotosTooltip;

  /// No description provided for @placeMyPhotosEmpty.
  ///
  /// In en, this message translates to:
  /// **'Photos you take here, or add from your gallery, show up here.'**
  String get placeMyPhotosEmpty;

  /// No description provided for @placePhotosNoTrip.
  ///
  /// In en, this message translates to:
  /// **'No trip'**
  String get placePhotosNoTrip;

  /// No description provided for @placePhotosDeletedTrip.
  ///
  /// In en, this message translates to:
  /// **'A deleted trip'**
  String get placePhotosDeletedTrip;

  /// No description provided for @placeSaveToDevice.
  ///
  /// In en, this message translates to:
  /// **'Save to device'**
  String get placeSaveToDevice;

  /// No description provided for @placeSavedToGallery.
  ///
  /// In en, this message translates to:
  /// **'Saved to your gallery.'**
  String get placeSavedToGallery;

  /// No description provided for @placeDeletedPhoto.
  ///
  /// In en, this message translates to:
  /// **'Deleted the photo.'**
  String get placeDeletedPhoto;

  /// No description provided for @placeLocationTitle.
  ///
  /// In en, this message translates to:
  /// **'Location'**
  String get placeLocationTitle;

  /// No description provided for @placeMovePin.
  ///
  /// In en, this message translates to:
  /// **'Move pin'**
  String get placeMovePin;

  /// No description provided for @placeThisPlace.
  ///
  /// In en, this message translates to:
  /// **'This place'**
  String get placeThisPlace;

  /// No description provided for @placeMapAttribution.
  ///
  /// In en, this message translates to:
  /// **'{coords} · map © OpenStreetMap contributors'**
  String placeMapAttribution(String coords);

  /// No description provided for @addFrameSheetTitle.
  ///
  /// In en, this message translates to:
  /// **'Add anime frame'**
  String get addFrameSheetTitle;

  /// No description provided for @addFrameChoosePhotos.
  ///
  /// In en, this message translates to:
  /// **'Choose from photos'**
  String get addFrameChoosePhotos;

  /// No description provided for @addFrameChoosePhotosSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Saved on this phone only — gallery frames do not auto-sync to shared trips.'**
  String get addFrameChoosePhotosSubtitle;

  /// No description provided for @addFrameAddLink.
  ///
  /// In en, this message translates to:
  /// **'Add image link'**
  String get addFrameAddLink;

  /// No description provided for @addFrameAddLinkSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Paste an https:// image URL — syncs with everyone in a shared trip.'**
  String get addFrameAddLinkSubtitle;

  /// No description provided for @frameUrlLabel.
  ///
  /// In en, this message translates to:
  /// **'Image URL'**
  String get frameUrlLabel;

  /// No description provided for @frameUrlEpisodeLabel.
  ///
  /// In en, this message translates to:
  /// **'Episode (optional)'**
  String get frameUrlEpisodeLabel;

  /// No description provided for @frameUrlEpisodeHint.
  ///
  /// In en, this message translates to:
  /// **'e.g. 5'**
  String get frameUrlEpisodeHint;

  /// No description provided for @frameUrlSyncNote.
  ///
  /// In en, this message translates to:
  /// **'Image links sync automatically across trip members. No image file is uploaded to our server.'**
  String get frameUrlSyncNote;

  /// No description provided for @frameUrlAddButton.
  ///
  /// In en, this message translates to:
  /// **'Add'**
  String get frameUrlAddButton;

  /// No description provided for @frameUrlEmpty.
  ///
  /// In en, this message translates to:
  /// **'Enter an image link.'**
  String get frameUrlEmpty;

  /// No description provided for @frameUrlTooLong.
  ///
  /// In en, this message translates to:
  /// **'Image link must be at most {max} characters.'**
  String frameUrlTooLong(int max);

  /// No description provided for @frameUrlHasSpaces.
  ///
  /// In en, this message translates to:
  /// **'Image link cannot contain spaces.'**
  String get frameUrlHasSpaces;

  /// No description provided for @frameUrlInvalid.
  ///
  /// In en, this message translates to:
  /// **'Enter a valid http:// or https:// image link.'**
  String get frameUrlInvalid;

  /// No description provided for @addStopFrameSheetTitle.
  ///
  /// In en, this message translates to:
  /// **'Add anime frame to stop'**
  String get addStopFrameSheetTitle;

  /// No description provided for @addStopFrameDriveTitle.
  ///
  /// In en, this message translates to:
  /// **'Upload photo via Google Drive'**
  String get addStopFrameDriveTitle;

  /// No description provided for @addStopFrameDriveSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Uploads to your Google Drive (drive.file) with an \"anyone with the link\" URL so trip members see it.'**
  String get addStopFrameDriveSubtitle;

  /// No description provided for @addStopFrameLinkSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Paste an https:// image URL — syncs with everyone in this trip.'**
  String get addStopFrameLinkSubtitle;

  /// No description provided for @addStopFrameLocalTitle.
  ///
  /// In en, this message translates to:
  /// **'Choose from photos (this device only)'**
  String get addStopFrameLocalTitle;

  /// No description provided for @addStopFrameLocalSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Stays on this phone and does not upload or auto-sync.'**
  String get addStopFrameLocalSubtitle;

  /// No description provided for @localFramesSyncNote.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 frame is saved on this phone only and will not auto-sync to trip members. Sync via your Google Drive, Share local frames in the Members tab, or add an image link.} other{{count} frames are saved on this phone only and will not auto-sync to trip members. Sync via your Google Drive, Share local frames in the Members tab, or add an image link.}}'**
  String localFramesSyncNote(int count);

  /// No description provided for @localFramesSyncViaDrive.
  ///
  /// In en, this message translates to:
  /// **'Sync via Google Drive'**
  String get localFramesSyncViaDrive;

  /// No description provided for @cutoutTitle.
  ///
  /// In en, this message translates to:
  /// **'Cut out character'**
  String get cutoutTitle;

  /// No description provided for @cutoutWebUnavailable.
  ///
  /// In en, this message translates to:
  /// **'On-device AI character cutout is available in the Android, iOS, and desktop apps.'**
  String get cutoutWebUnavailable;

  /// No description provided for @cutoutUseAction.
  ///
  /// In en, this message translates to:
  /// **'Use cutout'**
  String get cutoutUseAction;

  /// No description provided for @cutoutReadyHint.
  ///
  /// In en, this message translates to:
  /// **'Optionally box the object, then \"Cut out\".'**
  String get cutoutReadyHint;

  /// No description provided for @cutoutModelReadyHint.
  ///
  /// In en, this message translates to:
  /// **'Model ready. Optionally box the object, then \"Cut out\".'**
  String get cutoutModelReadyHint;

  /// No description provided for @cutoutDownloadFailed.
  ///
  /// In en, this message translates to:
  /// **'Download failed: {error}\nCheck your connection, or switch to the ML Kit engine (no download needed).'**
  String cutoutDownloadFailed(String error);

  /// No description provided for @cutoutRunningIsnet.
  ///
  /// In en, this message translates to:
  /// **'Running isnet-anime…'**
  String get cutoutRunningIsnet;

  /// No description provided for @cutoutDoneHint.
  ///
  /// In en, this message translates to:
  /// **'Done — refine, or Add/Erase to fix parts.'**
  String get cutoutDoneHint;

  /// No description provided for @cutoutFailed.
  ///
  /// In en, this message translates to:
  /// **'Failed: {error}'**
  String cutoutFailed(String error);

  /// No description provided for @cutoutDownloadingModel.
  ///
  /// In en, this message translates to:
  /// **'Downloading AI model…'**
  String get cutoutDownloadingModel;

  /// No description provided for @cutoutDownloadingModelProgress.
  ///
  /// In en, this message translates to:
  /// **'Downloading AI model… {percent}%'**
  String cutoutDownloadingModelProgress(int percent);

  /// No description provided for @cutoutDownloadModelButton.
  ///
  /// In en, this message translates to:
  /// **'Download AI model (~176 MB)'**
  String get cutoutDownloadModelButton;

  /// No description provided for @cutoutDownloadModelNote.
  ///
  /// In en, this message translates to:
  /// **'One-time download for the isnet engine. Or use the ML Kit engine — no download needed.'**
  String get cutoutDownloadModelNote;

  /// No description provided for @cutoutAction.
  ///
  /// In en, this message translates to:
  /// **'Cut out'**
  String get cutoutAction;

  /// No description provided for @cutoutToolBox.
  ///
  /// In en, this message translates to:
  /// **'Box'**
  String get cutoutToolBox;

  /// No description provided for @cutoutToolAdd.
  ///
  /// In en, this message translates to:
  /// **'Add'**
  String get cutoutToolAdd;

  /// No description provided for @cutoutToolErase.
  ///
  /// In en, this message translates to:
  /// **'Erase'**
  String get cutoutToolErase;

  /// No description provided for @cutoutClearBox.
  ///
  /// In en, this message translates to:
  /// **'Clear box'**
  String get cutoutClearBox;

  /// No description provided for @cutoutClearBrush.
  ///
  /// In en, this message translates to:
  /// **'Clear brush'**
  String get cutoutClearBrush;

  /// No description provided for @cutoutEdgeRefine.
  ///
  /// In en, this message translates to:
  /// **'Edge refine'**
  String get cutoutEdgeRefine;

  /// No description provided for @cutoutGuidedFilter.
  ///
  /// In en, this message translates to:
  /// **'Guided filter (edge-snap)'**
  String get cutoutGuidedFilter;

  /// No description provided for @cutoutKeepMore.
  ///
  /// In en, this message translates to:
  /// **'Keep more'**
  String get cutoutKeepMore;

  /// No description provided for @cutoutFillHoles.
  ///
  /// In en, this message translates to:
  /// **'Fill holes'**
  String get cutoutFillHoles;

  /// No description provided for @cutoutFeather.
  ///
  /// In en, this message translates to:
  /// **'Feather'**
  String get cutoutFeather;

  /// No description provided for @cutoutMlkitSegmentingSelection.
  ///
  /// In en, this message translates to:
  /// **'Segmenting selection…'**
  String get cutoutMlkitSegmentingSelection;

  /// No description provided for @cutoutMlkitSegmentingWhole.
  ///
  /// In en, this message translates to:
  /// **'Segmenting whole…'**
  String get cutoutMlkitSegmentingWhole;

  /// No description provided for @cutoutMlkitNoSubjects.
  ///
  /// In en, this message translates to:
  /// **'No subjects detected — tighten the box.'**
  String get cutoutMlkitNoSubjects;

  /// No description provided for @cutoutMlkitSubjectsFound.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 subject — tap one below.} other{{count} subjects — tap one below.}}'**
  String cutoutMlkitSubjectsFound(int count);

  /// No description provided for @cutoutMlkitModelDownloading.
  ///
  /// In en, this message translates to:
  /// **'Google ML Kit is downloading the segmentation model in the background — please retry in a few seconds.'**
  String get cutoutMlkitModelDownloading;

  /// No description provided for @cutoutMlkitFailed.
  ///
  /// In en, this message translates to:
  /// **'Cutout failed: {error}'**
  String cutoutMlkitFailed(String error);

  /// No description provided for @cutoutErode.
  ///
  /// In en, this message translates to:
  /// **'Erode'**
  String get cutoutErode;

  /// No description provided for @driveQualityIntro.
  ///
  /// In en, this message translates to:
  /// **'For frames you share with a trip through your Google Drive. Trip members see the frames at this quality.'**
  String get driveQualityIntro;

  /// No description provided for @driveQualityOriginalLabel.
  ///
  /// In en, this message translates to:
  /// **'Original'**
  String get driveQualityOriginalLabel;

  /// No description provided for @driveQualityOriginalDetail.
  ///
  /// In en, this message translates to:
  /// **'Best quality. Frames up to 1920 px go up as they are; larger ones are scaled to 1920 px.'**
  String get driveQualityOriginalDetail;

  /// No description provided for @driveQualitySmallerLabel.
  ///
  /// In en, this message translates to:
  /// **'Smaller'**
  String get driveQualitySmallerLabel;

  /// No description provided for @driveQualitySmallerDetail.
  ///
  /// In en, this message translates to:
  /// **'1280 px at high JPEG quality. About 30% less data for a full HD frame.'**
  String get driveQualitySmallerDetail;

  /// No description provided for @driveQualitySmallestLabel.
  ///
  /// In en, this message translates to:
  /// **'Smallest'**
  String get driveQualitySmallestLabel;

  /// No description provided for @driveQualitySmallestDetail.
  ///
  /// In en, this message translates to:
  /// **'1280 px JPEG. About half the data for a full HD frame; flat colours can pick up some JPEG noise.'**
  String get driveQualitySmallestDetail;

  /// No description provided for @driveRemoveTripTitle.
  ///
  /// In en, this message translates to:
  /// **'Remove my frames from Google Drive?'**
  String get driveRemoveTripTitle;

  /// No description provided for @driveRemoveTripBody.
  ///
  /// In en, this message translates to:
  /// **'The frames you shared for \"{tripTitle}\" are deleted from your Google Drive for good, and their links stop working.\n\nOther members lose those frames unless they downloaded them for offline. Your own copies stay on this phone, and you can share them again with Sync via my Google Drive.'**
  String driveRemoveTripBody(String tripTitle);

  /// No description provided for @driveRemoveButton.
  ///
  /// In en, this message translates to:
  /// **'Remove'**
  String get driveRemoveButton;

  /// No description provided for @driveRemoveAllTitle.
  ///
  /// In en, this message translates to:
  /// **'Remove all my shared frames?'**
  String get driveRemoveAllTitle;

  /// No description provided for @driveRemoveAllBody.
  ///
  /// In en, this message translates to:
  /// **'Everything Trip Planner put on your Google Drive is deleted for good: the frames you shared for every trip and their folders. Their links stop working.\n\nMembers of your shared trips lose those frames unless they downloaded them for offline. Your own copies stay on this phone, and you can share them again with Sync via my Google Drive.'**
  String get driveRemoveAllBody;

  /// No description provided for @driveRemoveAllButton.
  ///
  /// In en, this message translates to:
  /// **'Remove all'**
  String get driveRemoveAllButton;

  /// No description provided for @driveRemovingProgress.
  ///
  /// In en, this message translates to:
  /// **'Removing frames from your Google Drive…'**
  String get driveRemovingProgress;

  /// No description provided for @driveRemoveSignInCancelled.
  ///
  /// In en, this message translates to:
  /// **'Google sign-in was cancelled, so nothing was removed.'**
  String get driveRemoveSignInCancelled;

  /// No description provided for @driveRemoveFailed.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t finish removing the frames now ({error}). It finishes by itself the next time Google Drive can be reached.'**
  String driveRemoveFailed(String error);

  /// No description provided for @driveCleanupNothingLeft.
  ///
  /// In en, this message translates to:
  /// **'Nothing was left to remove from your Google Drive.'**
  String get driveCleanupNothingLeft;

  /// No description provided for @driveCleanupRemovedItems.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{Removed 1 item from your Google Drive.} other{Removed {count} items from your Google Drive.}}'**
  String driveCleanupRemovedItems(int count);

  /// No description provided for @driveCleanupFramesReset.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 frame is now only on this phone.} other{{count} frames are now only on this phone.}}'**
  String driveCleanupFramesReset(int count);

  /// No description provided for @driveCleanupKeptInUse.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 image was kept because another shared trip uses it.} other{{count} images were kept because another shared trip uses them.}}'**
  String driveCleanupKeptInUse(int count);

  /// No description provided for @transferUploadingToDrive.
  ///
  /// In en, this message translates to:
  /// **'Uploading frames to Google Drive'**
  String get transferUploadingToDrive;

  /// No description provided for @transferDownloadingFrames.
  ///
  /// In en, this message translates to:
  /// **'Downloading frames'**
  String get transferDownloadingFrames;

  /// No description provided for @transferImportingFrames.
  ///
  /// In en, this message translates to:
  /// **'Importing frames'**
  String get transferImportingFrames;

  /// No description provided for @transferJobWaiting.
  ///
  /// In en, this message translates to:
  /// **'{headline} · waiting'**
  String transferJobWaiting(String headline);

  /// No description provided for @transferCancelling.
  ///
  /// In en, this message translates to:
  /// **'Cancelling…'**
  String get transferCancelling;

  /// No description provided for @transferGettingReady.
  ///
  /// In en, this message translates to:
  /// **'Getting ready…'**
  String get transferGettingReady;

  /// No description provided for @transferCountOf.
  ///
  /// In en, this message translates to:
  /// **'{done} of {total}'**
  String transferCountOf(int done, int total);

  /// No description provided for @transferMoreQueued.
  ///
  /// In en, this message translates to:
  /// **'+{count} more'**
  String transferMoreQueued(int count);

  /// No description provided for @transferResume.
  ///
  /// In en, this message translates to:
  /// **'Resume'**
  String get transferResume;

  /// No description provided for @transferOpen.
  ///
  /// In en, this message translates to:
  /// **'Open'**
  String get transferOpen;

  /// No description provided for @transferDismiss.
  ///
  /// In en, this message translates to:
  /// **'Dismiss'**
  String get transferDismiss;

  /// No description provided for @photoEditSavingBackground.
  ///
  /// In en, this message translates to:
  /// **'Saving in the background…'**
  String get photoEditSavingBackground;

  /// No description provided for @photoEditCompose.
  ///
  /// In en, this message translates to:
  /// **'Compose'**
  String get photoEditCompose;

  /// No description provided for @photoEditUndo.
  ///
  /// In en, this message translates to:
  /// **'Undo'**
  String get photoEditUndo;

  /// No description provided for @photoEditRedo.
  ///
  /// In en, this message translates to:
  /// **'Redo'**
  String get photoEditRedo;

  /// No description provided for @photoEditSave.
  ///
  /// In en, this message translates to:
  /// **'Save'**
  String get photoEditSave;

  /// No description provided for @collageCutoutWebUnsupported.
  ///
  /// In en, this message translates to:
  /// **'AI character cutout is not supported on Web; try Direct overlay.'**
  String get collageCutoutWebUnsupported;

  /// No description provided for @collageBackToAdjust.
  ///
  /// In en, this message translates to:
  /// **'Back to Adjust'**
  String get collageBackToAdjust;

  /// No description provided for @collageDeleteLayer.
  ///
  /// In en, this message translates to:
  /// **'Delete layer'**
  String get collageDeleteLayer;

  /// No description provided for @collageCompareLayout.
  ///
  /// In en, this message translates to:
  /// **'Compare layout'**
  String get collageCompareLayout;

  /// No description provided for @collageSideBySide.
  ///
  /// In en, this message translates to:
  /// **'Side by side'**
  String get collageSideBySide;

  /// No description provided for @collageStacked.
  ///
  /// In en, this message translates to:
  /// **'Stacked'**
  String get collageStacked;

  /// No description provided for @collageCompare.
  ///
  /// In en, this message translates to:
  /// **'Compare'**
  String get collageCompare;

  /// No description provided for @collageCutout.
  ///
  /// In en, this message translates to:
  /// **'Cutout'**
  String get collageCutout;

  /// No description provided for @collageOverlay.
  ///
  /// In en, this message translates to:
  /// **'Overlay'**
  String get collageOverlay;

  /// No description provided for @photoEditMatchFailed.
  ///
  /// In en, this message translates to:
  /// **'Match failed: {error}'**
  String photoEditMatchFailed(String error);

  /// No description provided for @photoEditMatchColorTitle.
  ///
  /// In en, this message translates to:
  /// **'Match Color'**
  String get photoEditMatchColorTitle;

  /// No description provided for @photoEditMatchColorButton.
  ///
  /// In en, this message translates to:
  /// **'Match\nColor'**
  String get photoEditMatchColorButton;

  /// No description provided for @photoEditBrightness.
  ///
  /// In en, this message translates to:
  /// **'Brightness'**
  String get photoEditBrightness;

  /// No description provided for @photoEditSharpness.
  ///
  /// In en, this message translates to:
  /// **'Sharpness'**
  String get photoEditSharpness;

  /// No description provided for @photoEditNoChanges.
  ///
  /// In en, this message translates to:
  /// **'No changes to save.'**
  String get photoEditNoChanges;

  /// No description provided for @photoEditThisPlaceFrames.
  ///
  /// In en, this message translates to:
  /// **'This place\'s anime frames'**
  String get photoEditThisPlaceFrames;

  /// No description provided for @photoEditAPlaceFrames.
  ///
  /// In en, this message translates to:
  /// **'A place\'s anime frames'**
  String get photoEditAPlaceFrames;

  /// No description provided for @photoEditPlaceFramesSubtitle.
  ///
  /// In en, this message translates to:
  /// **'The photo is also saved to that place.'**
  String get photoEditPlaceFramesSubtitle;

  /// No description provided for @photoEditPickGalleryRef.
  ///
  /// In en, this message translates to:
  /// **'Pick a reference from the gallery'**
  String get photoEditPickGalleryRef;

  /// No description provided for @photoEditPickImageFailed.
  ///
  /// In en, this message translates to:
  /// **'Could not pick image: {error}'**
  String photoEditPickImageFailed(String error);

  /// No description provided for @photoEditFrameUnavailable.
  ///
  /// In en, this message translates to:
  /// **'Frame not available.'**
  String get photoEditFrameUnavailable;

  /// No description provided for @photoEditReference.
  ///
  /// In en, this message translates to:
  /// **'Reference'**
  String get photoEditReference;

  /// No description provided for @photoEditNoReferenceHint.
  ///
  /// In en, this message translates to:
  /// **'No reference image'**
  String get photoEditNoReferenceHint;

  /// No description provided for @photoEditRotate.
  ///
  /// In en, this message translates to:
  /// **'Rotate'**
  String get photoEditRotate;

  /// No description provided for @photoEditCrop.
  ///
  /// In en, this message translates to:
  /// **'Crop'**
  String get photoEditCrop;

  /// No description provided for @photoEditStraighten.
  ///
  /// In en, this message translates to:
  /// **'Straighten'**
  String get photoEditStraighten;

  /// No description provided for @photoEditRotateLeft.
  ///
  /// In en, this message translates to:
  /// **'90° left'**
  String get photoEditRotateLeft;

  /// No description provided for @photoEditRotateRight.
  ///
  /// In en, this message translates to:
  /// **'90° right'**
  String get photoEditRotateRight;

  /// No description provided for @photoEditFlipHorizontal.
  ///
  /// In en, this message translates to:
  /// **'Flip ↔'**
  String get photoEditFlipHorizontal;

  /// No description provided for @photoEditFlipVertical.
  ///
  /// In en, this message translates to:
  /// **'Flip ↕'**
  String get photoEditFlipVertical;

  /// No description provided for @photoEditStrength.
  ///
  /// In en, this message translates to:
  /// **'Strength'**
  String get photoEditStrength;

  /// No description provided for @photoEditBack.
  ///
  /// In en, this message translates to:
  /// **'Back'**
  String get photoEditBack;

  /// No description provided for @photoEditNoPlace.
  ///
  /// In en, this message translates to:
  /// **'No place'**
  String get photoEditNoPlace;

  /// No description provided for @photoEditPlaceFallback.
  ///
  /// In en, this message translates to:
  /// **'Place'**
  String get photoEditPlaceFallback;

  /// No description provided for @photoEditCancelRotate.
  ///
  /// In en, this message translates to:
  /// **'Cancel rotate'**
  String get photoEditCancelRotate;

  /// No description provided for @photoEditReset.
  ///
  /// In en, this message translates to:
  /// **'Reset'**
  String get photoEditReset;

  /// No description provided for @photoEditCancelEdit.
  ///
  /// In en, this message translates to:
  /// **'Cancel edit'**
  String get photoEditCancelEdit;

  /// No description provided for @photoEditConfirm.
  ///
  /// In en, this message translates to:
  /// **'Confirm'**
  String get photoEditConfirm;

  /// No description provided for @photoEditCancelCrop.
  ///
  /// In en, this message translates to:
  /// **'Cancel crop'**
  String get photoEditCancelCrop;

  /// No description provided for @photoEditCropFree.
  ///
  /// In en, this message translates to:
  /// **'Free'**
  String get photoEditCropFree;

  /// No description provided for @photoEditCropMatchRef.
  ///
  /// In en, this message translates to:
  /// **'Match ref'**
  String get photoEditCropMatchRef;

  /// No description provided for @photoEditCropOriginal.
  ///
  /// In en, this message translates to:
  /// **'Original'**
  String get photoEditCropOriginal;

  /// No description provided for @photoEditRotateRefTooltip.
  ///
  /// In en, this message translates to:
  /// **'Rotate reference 90°'**
  String get photoEditRotateRefTooltip;

  /// No description provided for @photoEditResetOverlayTooltip.
  ///
  /// In en, this message translates to:
  /// **'Reset overlay'**
  String get photoEditResetOverlayTooltip;

  /// No description provided for @photoEditHideOverlayTooltip.
  ///
  /// In en, this message translates to:
  /// **'Hide reference overlay'**
  String get photoEditHideOverlayTooltip;

  /// No description provided for @photoEditShowOverlayTooltip.
  ///
  /// In en, this message translates to:
  /// **'Show reference overlay'**
  String get photoEditShowOverlayTooltip;

  /// No description provided for @routesTabOfficial.
  ///
  /// In en, this message translates to:
  /// **'Official'**
  String get routesTabOfficial;

  /// No description provided for @routesTabCommunity.
  ///
  /// In en, this message translates to:
  /// **'Community'**
  String get routesTabCommunity;

  /// No description provided for @templatePublishMenu.
  ///
  /// In en, this message translates to:
  /// **'Publish as template'**
  String get templatePublishMenu;

  /// No description provided for @templatePublishTitle.
  ///
  /// In en, this message translates to:
  /// **'Publish as route template'**
  String get templatePublishTitle;

  /// No description provided for @templateRepublishTitle.
  ///
  /// In en, this message translates to:
  /// **'Manage published template'**
  String get templateRepublishTitle;

  /// No description provided for @templateSignInRequired.
  ///
  /// In en, this message translates to:
  /// **'Sign in with Google to publish, update, or remove your route templates.'**
  String get templateSignInRequired;

  /// No description provided for @templateSignInButton.
  ///
  /// In en, this message translates to:
  /// **'Sign in with Google'**
  String get templateSignInButton;

  /// No description provided for @templateTitleLabel.
  ///
  /// In en, this message translates to:
  /// **'Route title'**
  String get templateTitleLabel;

  /// No description provided for @templateAreaLabel.
  ///
  /// In en, this message translates to:
  /// **'Area (optional)'**
  String get templateAreaLabel;

  /// No description provided for @templateAreaHint.
  ///
  /// In en, this message translates to:
  /// **'e.g. Uji, Kyoto'**
  String get templateAreaHint;

  /// No description provided for @templateDescriptionLabel.
  ///
  /// In en, this message translates to:
  /// **'Description (optional)'**
  String get templateDescriptionLabel;

  /// No description provided for @templateDescriptionHint.
  ///
  /// In en, this message translates to:
  /// **'Tips on order, transit, or best time to visit'**
  String get templateDescriptionHint;

  /// No description provided for @templateTitleRequired.
  ///
  /// In en, this message translates to:
  /// **'Please enter a route title.'**
  String get templateTitleRequired;

  /// No description provided for @templateAuthorBy.
  ///
  /// In en, this message translates to:
  /// **'By {author}'**
  String templateAuthorBy(String author);

  /// No description provided for @templateAnonymousAuthor.
  ///
  /// In en, this message translates to:
  /// **'Pilgrim'**
  String get templateAnonymousAuthor;

  /// No description provided for @templatePrivacyNote.
  ///
  /// In en, this message translates to:
  /// **'Only places, Anitabi frames, and shot spots are published. Dates, members, personal photos, and your email are never included.'**
  String get templatePrivacyNote;

  /// No description provided for @templateCreditNote.
  ///
  /// In en, this message translates to:
  /// **'Includes Anitabi (CC BY-NC-SA 4.0) attribution automatically.'**
  String get templateCreditNote;

  /// No description provided for @templateSkippedSummary.
  ///
  /// In en, this message translates to:
  /// **'{unpictured} spot-only · {skipped} left out'**
  String templateSkippedSummary(int unpictured, int skipped);

  /// No description provided for @templatePublishButton.
  ///
  /// In en, this message translates to:
  /// **'Publish template'**
  String get templatePublishButton;

  /// No description provided for @templatePublishing.
  ///
  /// In en, this message translates to:
  /// **'Publishing…'**
  String get templatePublishing;

  /// No description provided for @templateRepublishButton.
  ///
  /// In en, this message translates to:
  /// **'Publish update'**
  String get templateRepublishButton;

  /// No description provided for @templateUpdating.
  ///
  /// In en, this message translates to:
  /// **'Updating…'**
  String get templateUpdating;

  /// No description provided for @templatePublishedHeading.
  ///
  /// In en, this message translates to:
  /// **'Template published'**
  String get templatePublishedHeading;

  /// No description provided for @templatePublishedMessage.
  ///
  /// In en, this message translates to:
  /// **'Anyone with this code or link can view and copy your route into their own trip.'**
  String get templatePublishedMessage;

  /// No description provided for @templateUpdatedSnackbar.
  ///
  /// In en, this message translates to:
  /// **'Template updated.'**
  String get templateUpdatedSnackbar;

  /// No description provided for @templateShareCodeLabel.
  ///
  /// In en, this message translates to:
  /// **'Share code'**
  String get templateShareCodeLabel;

  /// No description provided for @templateCopyCode.
  ///
  /// In en, this message translates to:
  /// **'Copy code'**
  String get templateCopyCode;

  /// No description provided for @templateCodeCopied.
  ///
  /// In en, this message translates to:
  /// **'Code copied.'**
  String get templateCodeCopied;

  /// No description provided for @templateOpenPage.
  ///
  /// In en, this message translates to:
  /// **'Open template'**
  String get templateOpenPage;

  /// No description provided for @templateUnpublish.
  ///
  /// In en, this message translates to:
  /// **'Unpublish'**
  String get templateUnpublish;

  /// No description provided for @templateUnpublishConfirmTitle.
  ///
  /// In en, this message translates to:
  /// **'Unpublish this template?'**
  String get templateUnpublishConfirmTitle;

  /// No description provided for @templateUnpublishConfirmBody.
  ///
  /// In en, this message translates to:
  /// **'The share code and link will stop working. Trips people have already copied won\'t be affected.'**
  String get templateUnpublishConfirmBody;

  /// No description provided for @templateUnpublishedSnackbar.
  ///
  /// In en, this message translates to:
  /// **'Template unpublished.'**
  String get templateUnpublishedSnackbar;

  /// No description provided for @templateEmptyTrip.
  ///
  /// In en, this message translates to:
  /// **'Add at least one place to this trip before publishing.'**
  String get templateEmptyTrip;

  /// No description provided for @templatePublishFailed.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t publish template: {error}'**
  String templatePublishFailed(String error);

  /// No description provided for @templateUnpublishFailed.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t unpublish template: {error}'**
  String templateUnpublishFailed(String error);

  /// No description provided for @templateSearchHint.
  ///
  /// In en, this message translates to:
  /// **'Search anime, area, title, or code'**
  String get templateSearchHint;

  /// No description provided for @templateSortNewest.
  ///
  /// In en, this message translates to:
  /// **'Newest'**
  String get templateSortNewest;

  /// No description provided for @templateSortMostCopied.
  ///
  /// In en, this message translates to:
  /// **'Most copied'**
  String get templateSortMostCopied;

  /// No description provided for @templateFilterMine.
  ///
  /// In en, this message translates to:
  /// **'Mine'**
  String get templateFilterMine;

  /// No description provided for @templateOpenByCode.
  ///
  /// In en, this message translates to:
  /// **'Open by code'**
  String get templateOpenByCode;

  /// No description provided for @templateOpenByCodeTitle.
  ///
  /// In en, this message translates to:
  /// **'Open template by code'**
  String get templateOpenByCodeTitle;

  /// No description provided for @templateOpenByCodeHint.
  ///
  /// In en, this message translates to:
  /// **'6-letter code or /t/ link'**
  String get templateOpenByCodeHint;

  /// No description provided for @templateInvalidCode.
  ///
  /// In en, this message translates to:
  /// **'Enter a valid 6-character template code.'**
  String get templateInvalidCode;

  /// No description provided for @templateCommunityEmpty.
  ///
  /// In en, this message translates to:
  /// **'No community templates yet. Publish one from a trip\'s menu!'**
  String get templateCommunityEmpty;

  /// No description provided for @templateNoMatches.
  ///
  /// In en, this message translates to:
  /// **'No templates match your search.'**
  String get templateNoMatches;

  /// No description provided for @templateLoadFailed.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t load community templates. Check the connection and try again.'**
  String get templateLoadFailed;

  /// No description provided for @templateCopyCount.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 copy} other{{count} copies}}'**
  String templateCopyCount(int count);

  /// No description provided for @templateHiddenBadge.
  ///
  /// In en, this message translates to:
  /// **'Hidden'**
  String get templateHiddenBadge;

  /// No description provided for @templateHiddenNotice.
  ///
  /// In en, this message translates to:
  /// **'This template is hidden from public browsing by a moderator. You can still view, update, or unpublish it.'**
  String get templateHiddenNotice;

  /// No description provided for @templateReport.
  ///
  /// In en, this message translates to:
  /// **'Report template'**
  String get templateReport;

  /// No description provided for @templateReportTitle.
  ///
  /// In en, this message translates to:
  /// **'Report template'**
  String get templateReportTitle;

  /// No description provided for @templateReportReasonSpam.
  ///
  /// In en, this message translates to:
  /// **'Spam or duplicate'**
  String get templateReportReasonSpam;

  /// No description provided for @templateReportReasonInaccurate.
  ///
  /// In en, this message translates to:
  /// **'Inaccurate spots or info'**
  String get templateReportReasonInaccurate;

  /// No description provided for @templateReportReasonCopyright.
  ///
  /// In en, this message translates to:
  /// **'Copyright or attribution issue'**
  String get templateReportReasonCopyright;

  /// No description provided for @templateReportReasonInappropriate.
  ///
  /// In en, this message translates to:
  /// **'Inappropriate content'**
  String get templateReportReasonInappropriate;

  /// No description provided for @templateReportReasonOther.
  ///
  /// In en, this message translates to:
  /// **'Other'**
  String get templateReportReasonOther;

  /// No description provided for @templateReportNoteLabel.
  ///
  /// In en, this message translates to:
  /// **'Details (optional)'**
  String get templateReportNoteLabel;

  /// No description provided for @templateReportSubmit.
  ///
  /// In en, this message translates to:
  /// **'Send report'**
  String get templateReportSubmit;

  /// No description provided for @templateReportSent.
  ///
  /// In en, this message translates to:
  /// **'Report sent. Thanks for helping keep routes reliable.'**
  String get templateReportSent;

  /// No description provided for @templateReportFailed.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t send report: {error}'**
  String templateReportFailed(String error);

  /// No description provided for @templateReportSignIn.
  ///
  /// In en, this message translates to:
  /// **'Sign in with Google to report a template.'**
  String get templateReportSignIn;

  /// No description provided for @templateCoverLabel.
  ///
  /// In en, this message translates to:
  /// **'Cover frame'**
  String get templateCoverLabel;

  /// No description provided for @templatePreviewHeading.
  ///
  /// In en, this message translates to:
  /// **'Route preview'**
  String get templatePreviewHeading;

  /// No description provided for @templatePreviewMore.
  ///
  /// In en, this message translates to:
  /// **'+{count} more places'**
  String templatePreviewMore(int count);

  /// No description provided for @routeWebBannerTitle.
  ///
  /// In en, this message translates to:
  /// **'Plan it in the Trip Planner app'**
  String get routeWebBannerTitle;

  /// No description provided for @routeWebBannerBody.
  ///
  /// In en, this message translates to:
  /// **'Copy this route offline, line up anime frames with the camera, and share trips with friends.'**
  String get routeWebBannerBody;

  /// No description provided for @routeWebOpenInApp.
  ///
  /// In en, this message translates to:
  /// **'Open in app'**
  String get routeWebOpenInApp;

  /// No description provided for @routeWebGetApp.
  ///
  /// In en, this message translates to:
  /// **'Get the app'**
  String get routeWebGetApp;
}

class _AppLocalizationsDelegate
    extends LocalizationsDelegate<AppLocalizations> {
  const _AppLocalizationsDelegate();

  @override
  Future<AppLocalizations> load(Locale locale) {
    return SynchronousFuture<AppLocalizations>(lookupAppLocalizations(locale));
  }

  @override
  bool isSupported(Locale locale) =>
      <String>['en', 'ja', 'zh'].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

AppLocalizations lookupAppLocalizations(Locale locale) {
  // Lookup logic when language+script codes are specified.
  switch (locale.languageCode) {
    case 'zh':
      {
        switch (locale.scriptCode) {
          case 'Hant':
            return AppLocalizationsZhHant();
        }
        break;
      }
  }

  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'en':
      return AppLocalizationsEn();
    case 'ja':
      return AppLocalizationsJa();
    case 'zh':
      return AppLocalizationsZh();
  }

  throw FlutterError(
    'AppLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
    'an issue with the localizations generation tool. Please file an issue '
    'on GitHub with a reproducible sample app and the gen-l10n configuration '
    'that was used.',
  );
}
