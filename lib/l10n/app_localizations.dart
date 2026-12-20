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
  /// **'This place is no longer in your library.'**
  String get placeGone;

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
