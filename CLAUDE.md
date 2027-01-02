# Anime Pilgrimage Travel App - Trip Planner

## Project Overview
A local-first, cross-platform travel planning app for anime pilgrimage trips.
Built with Flutter (Dart). SQLite via Drift for local storage. Riverpod for state management.

## Architecture
- **Mobile App (Flutter)**: Primary execution environment. Offline-first, GPS, camera, AR.
- **Web app (Flutter web, PWA)**: the same app built with `flutter build web` (also `--wasm`): drift `WasmDatabase` in the browser's storage (`lib/core/database/connection/web.dart`), path URLs (`usePathUrlStrategy`), `lib/core/utils/platform_media.dart` for `blob:`/`data:`/file paths. Web-only code uses `package:web` + `dart:js_interop`, and conditional imports test `dart.library.js_interop`, never `dart.library.html` (false under `--wasm`, #174). Hosted on Firebase Hosting (`https://trip-planner-2775c.web.app`).
- **PC Web (Next.js/React)**: Deep planning environment (future phase, separate from the PWA).
- **Sync Model**: two-way Firestore sync for shared trips (`lib/features/sync/`): personal library (`places`, `labels`, `photos`) remains private on device; shared trips (`tripsV2`) with day blocks, stops, and schedule items sync across group members (`lib/features/sharing/`): people join through an invite link, QR code or 6-letter code, and the owner, editor and viewer roles are enforced in `firestore.rules` and the screens. Deletes are soft (`deletedAt`); a pushed tombstone carries `expireAt` (30 days). On the Spark plan (where Firestore TTL policies aren't available), the trip owner's app purges expired `days`, `stops`, `schedule_items`, and `activity` rows from Firestore once `expireAt` passes (enforced by `firestore.rules`), and a device that missed a purged tombstone hides the row when a server snapshot no longer has it (`_markRowsGoneFromServerInTx`). Each change to a shared trip also writes an activity entry (`TripActivityLog`, `trip_activities`) that goes up in the same batch, to `tripsV2/{id}/activity` (append-only).
- **Data model**: unified `places` library and `trips` planner (schemaVersion 16).

## Core Modules
1. **Library (`places`, `labels`, `photos`)**: Personal library of pilgrimage spots, anime & region labels, user photos and comparison frames. The library and trips don't change each other: a stop is the trip's own copy, so merging or removing library places never touches trip stops (a place a stop still uses is hidden as `trip_only`). `LibraryBackupService` exports and imports everything that doesn't sync (library, private trips, shared trips' local-only frames) as a `.pilgrimage` zip, from Settings (`library_backup_flow.dart`, `lib/features/settings/`).
2. **Trip Planner (`trips`, `trip_days`, `stops`, `schedule_items`)**: Multi-day trip itineraries, day blocks, sequenced stops, and schedule items. A trip is led by its places (#192): its page has the tabs Places (`trip_places_tab.dart`, list or map), Photos (shared trips only) and Members, and the planner with times is its own page (`/trips/:tripId/schedule`). A place is one stop (`/trips/:tripId/places/:stopId`, `trip_place_screen.dart`); its frames carry where they're shot from (`lat`, `lng`, `note`, `heading`), and frames shot from the same position show as one spot (no table). Stop groups from before (stops sharing one trimmed `stops.area`) fold into one stop each: `PlaceFoldService` does it once for private trips, and an editor taps Turn into places on a shared one. A stop folded or merged into another keeps `merged_into` on its tombstone. Dates and times are optional: a day shows times only once one of its stops has its own (`PlannerDay.hasTimes`, #189), else its stops are numbered in order. The day map is `/trips/:tripId/map?day=` (`pilgrimage_day_map_screen.dart`).
3. **Anime Camera**: shoot against an anime reference. Android opens the phone's own camera app with the reference in a small draggable floating window (`ReferenceOverlay.kt`, `SYSTEM_ALERT_WINDOW`) and reopens it after every shot; the user then keeps the shots they want, saved as shot (`shot_series_screen.dart`; the series lives on disk in case Android kills the app). iOS, and web browsers with a camera, use the in-app camera (`camera_screen.dart`) and go on to the editor; desktop has none. With several frames, the window's bar switches between them (`‹ ›` in `ReferenceOverlay.kt`, reported as `frameChanged` on the `trip_planner/overlay` channel; iOS does the same in `camera_screen.dart`), and each shot keeps its frame. Keeping shots goes through `PilgrimageShootingService.recordShot` (photo, trip, one visit per place per day; it marks nothing done); the pick screen then offers Mark done or Add to Day N to editors (`shot_plan.dart`). Without a place, `openAnimeCamera` opens Shoot here (`shoot_here_sheet.dart`: places within ~150 m, the day's stops first). Kept photos wait in Photos to edit (`photos_to_edit_screen.dart`, `/photos-to-edit`). A photo editor (filters, rotate, crop) with a Compose/cutout flow edits photos afterwards. Entry point: `openAnimeCamera`. Why: `docs/anime-camera-decision.md`
4. **Labels**: Anime, tag, and region labels (`labels` table with kind `anime`/`tag`/`region`) linked to places and stops via `place_labels` and `stop_labels`; anime can be imported from Bangumi + Anitabi.
5. **Home (`lib/features/home/`)**: a column of cards. The top card follows the date: today on a trip day (small map, next stop, Mark done), else the next trip, else Plan a pilgrimage. Then Photos to edit and Near you (library places within 3 km); Shoot sits in the bottom bar between Trips and Library. There's no sign-in on Home: sharing, inviting and joining ask for it, and sign-out is in Settings.
6. **App frame**: go_router `StatefulShellRoute.indexedStack` with four tabs (`/`, `/trips`, `/library`, `/photos`) in `AppFrame` (`lib/core/router/app_frame.dart`); every other route is top-level and opens full screen over the bar. Photos tab: `lib/features/photos/`.
7. **Maps**: every map is `AppMap` (`lib/shared/map/`): OSM tiles through flutter_map 8 with its built-in cache (`setUpMapTileCache`, app support dir, 300 MB, 14 days fresh), `MapPin` keyed by id, own `clusterPins`; trip days become one pin per plan block (`features/trip/widgets/day_map_pins.dart`).
8. **Frame sharing and transfers**: frames without a `remoteUrl` reach other members only through the uploader's Google Drive (`drive.file`, `GoogleDriveFrameService`) or a frames pack (`TripFramesPackService`). Uploads and downloads run in `frame_transfer_queue.dart`, kept alive on Android by `TransferService.kt` (a `dataSync` foreground service) and a cached FlutterEngine that outlives `MainActivity`.
9. **Trip photos**: one of the user's photos shared to a shared trip, opt-in, one at a time (`PhotoShareBar`, `PhotoSharingController`, `TripPhotoService`). The file goes to the sharer's Google Drive with its EXIF stripped, the row to `tripsV2/{tripId}/photos`; members see it on the trip's Photos tab and the place's page (`shared_photos.dart`). When the owner removes someone's photo, the sharer's app deletes the Drive file at its next sync.
10. **Example routes (`lib/features/routes/`)**: routes from our own trips, as JSON in `web/routes/` (listed in `index.json`), served by Hosting; `/t` lists them, `/t/:routeId` shows one, and Copy this route makes a private trip. `tool/route_pages.dart` writes their link-preview pages after the web build. A route never carries dates, members, photos or private notes, and shows only Anitabi's pictures.
11. **VLM Pipeline**: planned, not implemented — Gemini API for parsing screenshots into POI data via share extension.

## Database Schema (SQLite via Drift, schemaVersion 16)
Source of truth: `lib/core/database/tables_v10.dart`; migrations live in `lib/core/database/database.dart`, and the one-time copy from the v9 model (v0.1.x) in `lib/core/database/migrations/migration_v9_to_v10.dart`.
- `places`: personal pilgrimage spot library (anitabi imports & custom user spots); `chinese_name` (v14) is filled from Anitabi on import, not shown yet
- `labels`: unified tags, regions, and animes
- `place_labels`: many-to-many junction between places and labels
- `photos`: user-taken photos and edits; `keep_as_is` (v14) takes a photo off Photos to edit
- `place_visits`: visit history for places
- `v10_reference_images`: scene reference frames and metadata; `lat`, `lng`, `note`, `heading` (v16) are where a trip's frame is shot from, synced as the stop's `frameShots`
- `trips`: multi-day travel plans (private or group-shared)
- `trip_days`: day blocks within trips
- `stops`: places added to trips; `merged_into` (v16) is the stop a merged one went into
- `stop_labels`: label associations for trip stops
- `schedule_items`: scheduled visits within day blocks
- `trip_activities`: a shared trip's activity log (What changed), 30 days
- `trip_views`: when each user last opened a trip's activity (the unread dot), local only

## Tech Stack
- Flutter / Dart
- State Management: Riverpod
- Local DB: Drift (SQLite)
- AI Integration: Gemini API (VLM) — planned
- On-device ML: ONNX Runtime (isnet-anime cutout; model fetched at runtime, ~176 MB), ML Kit subject segmentation
- Cloud: Firebase Auth (Google Sign-In), Firestore (`firestore.rules`), Hosting (`build/web`: the web app, App Links for `/join`, privacy policy, terms). Unused `firebase_storage` has been removed on Spark (`storage.rules` stays deny-all); custom frames (`GoogleDriveFrameService`) and opt-in shared trip photos (`tripsV2/{tripId}/photos`, `TripPhotoService`) upload via `drive.file` to the uploader's Google Drive, while custom frames also support external URLs or offline `.pilgrimage-frames` packs (#152).
- Camera: the phone's camera app via `image_picker` + a native floating reference window (Android); Flutter camera package (iOS)
- Navigation: Go Router
- Localization: `flutter_localizations` and `flutter gen-l10n` (`l10n.yaml`; ARB files in `lib/l10n/`: `app_en.arb` is the template, plus `zh_Hant`, `zh` and `ja`), read with `context.l10n`; the language choice and its store are in `lib/core/l10n/` (#185). All app screens are localized across the four ARB files (#226, #228).

## Conventions
- Feature-first folder structure under lib/
- Use Riverpod providers for state
- Drift for all database operations
- UUID for all primary keys

## External APIs
- **Bangumi** (`api.bgm.tv`): anime search in `BangumiSearchService`.
- **Anitabi**: pilgrimage spots for a Bangumi subject in `AnitabiApiService`, read from Anitabi's static map data by `AnitabiStaticData` — `/d/g.json` (every work and spot coordinate, ~2 MB, cached ≤ 1 download/day) and `/d/g{n}.json` (spot details, cached per data version), from `w.junreimap.com` → `ww.anitabi.cn` → `www.anitabi.cn`. Covers come from `image.anitabi.cn`, falling back to the mirror `img-tc.anitabi.cn`. The format follows MiriaGo (MIT) and Anitabi's iOS app.
  - Don't use the open API (`api.anitabi.cn`, [api.md](https://github.com/anitabi/anitabi.cn-document/blob/main/api.md)): since 2026 it returns no spot coordinates and a partial spot list, and any undocumented path there (even `/`) gets the caller's IP Cloudflare-blocked for a while (#57).
  - Always send `AnitabiApiService.userAgent`, never retry on 403/429, and keep downloads rare. The data is CC BY-NC-SA 4.0, so keep the `origin`/`originURL` attribution. (Note: On Web, browser security restricts custom `User-Agent` headers (`Refused to set unsafe header "User-Agent"`), so requests use the browser's default header; persistent IndexedDB caching is enforced to keep downloads rare).

## Workflows
- Tests: `flutter test` (unit tests under `test/`), and the Firestore rules on the emulator: `firebase emulators:exec "python test/rules_v2_emulator_test.py" --only firestore --project trip-planner-2775c` (needs Java 21, e.g. Android Studio's `jbr`, as `JAVA_HOME`). CI (`.github/workflows/ci.yml`) runs unit tests, Firestore rules tests, and a release Web Wasm build (`flutter build web --wasm --release` + `dart run tool/route_pages.dart`) on every PR and on `master`.
- Fast test verification: `powershell -File tool\verify.ps1` (runs unit tests with compact failure reporting; pass `-WithEmulator` to include Firestore rules; see `.claude/skills/verify/SKILL.md`).
- Firebase deploys: from `master` only, and only what changed (`firebase deploy --only firestore:rules,storage`, `--only hosting`).
- Run and drive the app on Android: `.claude/skills/run-app/SKILL.md`.
- Releases: `.claude/skills/release/SKILL.md` (Antigravity reaches it through `.agents/skills/release/`). GitHub pre-releases tagged `vX.Y.Z` with an APK; the `pubspec.yaml` version matches the tag; history in `CHANGELOG.md`. Pushing the tag runs `.github/workflows/release.yml`, which builds and signs the APK (keystore from the `ANDROID_DEBUG_KEYSTORE_B64` secret) and attaches it to a draft pre-release.
