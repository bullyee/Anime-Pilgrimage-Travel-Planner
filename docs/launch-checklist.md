# Google Play Launch Checklist & Runbook

This runbook tracks the non-code and release-engineering steps required to publish Trip Planner on Google Play.

## 1. Open Decisions (Before First Upload)
- [ ] **Launch track owner**: Confirm who owns the Play Console account, store listing, and closed-test recruitment (`@bullyee` / `@ck10800766`).
- [ ] **Play account type**:
  - *Personal* (one-time US\$25 fee): Requires **12+ testers opted in for 14 consecutive days** in a closed test before production access.
  - *Organization*: Skips the 14-day closed test requirement, but requires a D-U-N-S number.
- [ ] **Final App Name & `applicationId`**: Play rejects `com.example.*`, and `applicationId` cannot be changed after the first upload.
- [ ] **Template report moderation SLA** *(deferred with PR #224)*: Decide who monitors `templates/{code}/reports/*` in Firebase Console before enabling user-published route templates (recommended: hide questionable templates quickly via `hidden: true`, review later).
- [ ] **Crashlytics**: Confirm whether to keep out of v1.0 or bundle opt-in with Analytics.
- [ ] **Firebase Blaze plan**: Decide timing for Cloud Storage trip photos (if staying on Google Drive `drive.file`, Spark plan remains sufficient).

---

## 2. Renaming `com.example.trip_planner` (Run Once App Name Is Settled)
Verified occurrences of `com.example.trip_planner` on `master` (`b3ca2b3`):

### Code & Config Files to Update
- [ ] `android/app/build.gradle.kts` (`namespace` and `applicationId`)
- [ ] `android/app/src/main/kotlin/com/example/trip_planner/` → move directory & update `package` declaration in:
  - `MainActivity.kt`
  - `JpegEncoder.kt`
  - `ReferenceOverlay.kt`
  - `TransferBridge.kt`
  - `TransferService.kt` (also update `ACTION_START` and `ACTION_CANCEL` action string constants)
- [ ] `android/app/google-services.json` (re-download from Firebase Console after registering the new Android package name & SHA-1/SHA-256!)
- [ ] `lib/features/sharing/web_join_help.dart` (`androidAppPackage`)
- [ ] `lib/shared/map/app_map.dart` (`mapUserAgentPackage`)
- [ ] `linux/CMakeLists.txt` (`APPLICATION_ID`)
- [ ] `web/.well-known/assetlinks.json` (`package_name` + Play App Signing **app signing key** SHA-256 fingerprint)
- [ ] `test/features/sharing/web_join_help_test.dart` (expected `package=...` assertion)
- [ ] `.claude/skills/run-app/SKILL.md` (`APP=...`)

### External Console Updates
- [ ] **Firebase Console** → Add Android app with new `applicationId` and add SHA-1 / SHA-256 fingerprints for both upload key and Play App Signing key.
- [ ] **Google Cloud Console (OAuth)** → Verify Android OAuth client IDs match the new package name + SHA-1 fingerprints so Google Sign-In and Drive `drive.file` work on Play builds.
- [ ] **Firebase Hosting** → Deploy updated `web/.well-known/assetlinks.json` so Android App Links (`/join`, `/t/*`) verify automatically.

---

## 3. Release Upload Keystore & Play App Signing
1. Generate a new **upload keystore** outside the repository:
   ```powershell
   keytool -genkeypair -v -keystore C:\secure\trip-planner-upload.jks -storetype JKS `
     -keyalg RSA -keysize 2048 -validity 10000 -alias upload
   ```
2. Back up the `.jks` file and passwords safely with **both** maintainers (never commit `.jks`, `.keystore`, or `android/key.properties` — already gitignored).
3. For local release builds / App Bundle creation:
   - Copy `android/key.properties.example` → `android/key.properties` and fill in `storeFile`, `storePassword`, `keyAlias`, `keyPassword`.
   - Build AAB:
     ```powershell
     flutter build appbundle --release
     python tool/check_elf_16kb.py build/app/outputs/bundle/release/app-release.aab
     ```
4. For CI builds (optional Play upload track):
   - Add GitHub Secrets: `ANDROID_UPLOAD_KEYSTORE_B64`, `ANDROID_KEYSTORE_PASSWORD`, `ANDROID_KEY_ALIAS`, `ANDROID_KEY_PASSWORD`.
   - `android/app/build.gradle.kts` automatically picks up `android/key.properties` or `ANDROID_KEYSTORE_*` env vars, while keeping debug signing fallback for existing GitHub APK pre-releases.

---

## 4. Migrating Existing GitHub APK Users to Google Play
Because changing `applicationId` and signing key makes the Play app a separate Android app, ship one GitHub APK release **before** announcing the Play Store listing:
1. In the GitHub APK: **Settings → Your Data → Back up library** (saves a `.pilgrimage` archive with places, notes, visits, photos, and frames via the system share sheet).
2. Install the Google Play app.
3. In the Play app: **Settings → Your Data → Restore library** and select the `.pilgrimage` file.
4. Sign in with Google again if participating in shared group trips.
5. Uninstall the old GitHub APK once verified.

---

## 5. Technical Pre-Submission Gate
- [ ] `flutter analyze` passes with 0 issues.
- [ ] `tool\verify.ps1 -WithEmulator` passes (Flutter tests + Firestore rules emulator tests).
- [ ] `python tool/check_elf_16kb.py build/app/outputs/bundle/release/app-release.aab` passes for every 64-bit `.so` (including `libonnxruntime.so`).
- [ ] Verify merged manifest has no `com.google.android.gms.permission.AD_ID` permission.
- [ ] Verify `web/privacy.html` is live in English, Traditional Chinese, and Japanese and matches [`docs/store-listing/data-safety.md`](store-listing/data-safety.md).
- [ ] Confirm all 8 store screenshots contain **zero anime studio frames** (see `docs/store-listing/`).
- [ ] Deploy latest `firestore.rules` from `master` before opening closed test.

---

## 6. Closed Test Playbook (14 Days / 12+ Testers — Personal Account)
1. Create a Google Group for testers and recruit **15–20 anime pilgrimage enthusiasts** (buffer for dropouts).
2. Add the Google Group email list to **Play Console → Closed testing**.
3. Ask testers to opt in via the web link and keep the app installed for **14 consecutive days**.
4. Ship **at least 1 update** during the 14-day window fixing early feedback.
5. Usability feedback questions to ask testers:
   - Where did you get stuck on first launch?
   - Was importing an anime and finding nearby spots clear?
   - Did **Shoot here** / floating reference window work on your phone model?
   - Did copying or opening a shared template link work smoothly?

---

## 7. Promotion Plan & Community Outreach Drafts
- **Show a real trip first**: Publish one complete pilgrimage route template (`trip-planner-2775c.web.app/t/<CODE>`) with our own trip photos and link to it in every post.
- **Target communities** (always check board self-promotion rules first):
  - Taiwan: **PTT (`C_Chat`, `Japan_Travel`)**, **Bahamut**, **Dcard**, **Threads** (`#聖地巡禮`)
  - Japan: **X (Twitter)** (`#聖地巡礼`)
  - Simplified Chinese: **Bilibili**, **Xiaohongshu**
- **Anitabi outreach**: Send a polite note showing how the app uses their CC BY-NC-SA 4.0 dataset with clear attribution and non-commercial status; ask if they'd like to list or link to it.
- **Web landing conversion**: Once the Play Store URL is live, update `apkReleasesUrl` / Play badge links in `lib/features/sharing/web_join_help.dart` and `lib/features/routes/widgets/web_route_app_banner.dart`.
