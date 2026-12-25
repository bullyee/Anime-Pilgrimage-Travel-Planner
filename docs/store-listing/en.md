# Google Play Store Listing — English (`en-US`)

> **Placeholder App Name**: `Trip Planner` (finalize brand name & `applicationId` before first Play upload; see [`docs/launch-checklist.md`](../launch-checklist.md)).

## Title (<= 30 chars)
```
Trip Planner: Anime Pilgrimage
```
*(30 characters)*

## Short Description (<= 80 chars)
```
Plan anime pilgrimages, align scene shots offline, and share routes with friends
```
*(80 characters)*

## Full Description (<= 4000 chars)
```
Plan your anime pilgrimages, line up the exact shot on the day, and share routes with friends—all offline-first and completely free with no ads.

WHAT YOU CAN DO
• Import anime spots in one tap: Browse works and bring pilgrimage spots, episodes, and reference frames into your local library (powered by Anitabi CC BY-NC-SA 4.0 and Bangumi).
• Offline-first personal library: Your saved spots, notes, visits, and photos stay on your phone—no account required to plan or shoot.
• Shoot here & camera overlay: Find nearby stops around you using foreground GPS, switch between reference frames in the camera, and capture multiple shots to pick your favorite.
• Floating reference window: Optionally display a translucent reference frame over your phone's own camera app so you can keep full native HDR and zoom quality.
• Photo comparison & cutout tools: Compare your shot side-by-side with the scene or create anime cutout composites right on your device.
• Day planner & pilgrimage map: Group stops by day or backup day, see today's plan and progress, and view stops on an interactive map with compass heading.
• Share trips with friends (optional): Sign in with Google only when you want to collaborate on a group trip, invite editors or viewers via short code or link, and optionally share individual photos via your own Google Drive (with EXIF GPS metadata automatically stripped).
• Route templates: Explore official example routes and community-published templates, copy a route into your private trip, or publish your own sanitized route (no dates, members, personal photos, or email included).
• Portable `.pilgrimage` backups: Export and import your entire library, photos, and frames into one file when changing phones.

PRIVACY & LICENSING
• Free, open-source, and zero ads (no Advertising ID).
• Your personal library and unshared photos never leave your device.
• Optional usage analytics are off by default and strictly anonymous.
• Spot and frame data credit: Anitabi (https://www.anitabi.cn) — CC BY-NC-SA 4.0 (non-commercial). Map data © OpenStreetMap contributors.
```

## Initial Release Notes (`en-US`, <= 500 chars)
```
First Google Play release!
• Offline-first pilgrimage library, day planner, and interactive map
• Shoot here GPS lookup, camera overlay, and floating reference window
• Optional Google sign-in for group trip sharing & community route templates
• `.pilgrimage` library export/import to move data from the GitHub APK
• Full English, Traditional Chinese, and Japanese UI
```

## Permission Justifications (for Play Console Declarations)
| Permission | Justification |
|---|---|
| `ACCESS_FINE_LOCATION` / `ACCESS_COARSE_LOCATION` | Foreground-only ("while using the app") to show nearby spots in **Shoot here** / **Near you**, center the day map, and guide compass bearing. Never accessed in the background. |
| `CAMERA` | Used for the in-app scene-alignment camera overlay so users can line up real-world shots with pilgrimage reference frames. |
| `SYSTEM_ALERT_WINDOW` | Optional feature requested only when the user enables the floating reference window over their phone's native camera app (Android `ReferenceOverlay.kt`). Users can dismiss it at any time; the app works fully without it. |
| `FOREGROUND_SERVICE` / `FOREGROUND_SERVICE_DATA_SYNC` | Keeps user-initiated shared trip frame uploads/downloads (Google Drive) running reliably if the user switches apps or locks the screen (`TransferService.kt`). |
| `POST_NOTIFICATIONS` | Displays transfer progress and completion notification for the foreground data sync service. |
| `AD_ID` | Explicitly **removed** via `tools:node="remove"` in `AndroidManifest.xml`. Zero advertising ID usage. |

## Screenshot Shot List (8 Screens — NO Anime Frames!)
> **IP Rule**: Studio anime screenshots are copyrighted. Replace reference frames with original photos, hand-drawn silhouette placeholders, or abstract map/landscape shots in all store screenshots.

1. **Home / Today Card** — Active pilgrimage day card, "Shoot here" CTA, mini-map preview.
2. **My Trips & Progress** — Multiple planned trips (e.g. Uji, Kamakura, Hida) with day counts and collaborator avatars.
3. **Trip Places by Day** — Clean day-grouped list (Day 1, Day 2, Backup) with custom scenic thumbnails.
4. **Interactive Day Map** — Numbered route pins, day color palette, compass heading cone (using OSM attribution visible).
5. **Library & Area Search** — Saved spots list with anime & area filter chips (no copyrighted frames).
6. **Camera Alignment Mode** — Original photo scene with simple translucent line-art / grid overlay demonstrating alignment.
7. **Community Route Templates** — Public route card grid with share code (`K7MN2P`), spot count, copy count, and Anitabi CC BY-NC-SA credit.
8. **Settings & Privacy** — Language switcher (`English / 繁體中文 / 日本語`), `.pilgrimage` backup/restore, and opt-in analytics toggle turned off.
