# Google Play Data Safety Form — Verified Answers

Every answer below maps directly to the checked-out codebase and `web/privacy.html`. Re-verify if new SDKs or cloud features (e.g. Blaze Cloud Storage trip photos) are enabled before submission.

## Top-Level Questions
| Question | Answer | Rationale / Code Reference |
|---|---|---|
| Does your app collect or share any of the required user data types? | **Yes** | Optional Google Sign-In, optional Firestore group trip sync & published templates, optional Google Drive `drive.file` photo sharing, and opt-in anonymous analytics. |
| Is all of the user data collected by your app encrypted in transit? | **Yes** | Firebase Auth, Cloud Firestore, Google Drive API, Anitabi, Bangumi, and Nominatim requests all use HTTPS/TLS. |
| Do you provide a way for users to request that their data be deleted? | **Yes** | In-app trip deletion / Drive shared-frame removal / template unpublish, plus account/cloud data deletion request via `trip.planner.app.tw@gmail.com` (`web/privacy.html`). |
| Does your app use the Advertising ID? | **No** | `com.google.android.gms.permission.AD_ID` is explicitly removed with `tools:node="remove"` in `android/app/src/main/AndroidManifest.xml`. |

## Data Types Declared
| Category | Data Type | Collected? | Shared with 3rd parties? | Ephemeral? | Optional or Required? | Purpose | Code / Feature Source |
|---|---|---|---|---|---|---|---|
| Personal info | Name | Yes | No | No | Optional (only when signing in) | App functionality (display name in group trips & published templates) | Google Sign-In (`lib/features/auth/`), `members`, `templates.authorName` |
| Personal info | Email address | Yes | No | No | Optional (only when signing in) | App functionality & Account management (Google Sign-In identity & invite email allowlist; **never** shown on published templates) | Firebase Auth, `invites.emailAllowlist` |
| Personal info | User IDs | Yes | No | No | Optional (only when signing in) | App functionality & Account management | Firebase Auth UID (`ownerId`, `authorId`, `members`) |
| Location | Approximate & Precise location | Yes (sent to Nominatim only when user searches? No — search text is sent; GPS stays on-device for **Shoot here** / map) | No | Yes (not stored in cloud) | Optional | App functionality (nearby spot distance, map centering, compass) | `geolocator` foreground only; never uploaded to Firestore |
| Photos and videos | Photos | Yes (only when user explicitly chooses **Share to the trip**) | No | No | Optional | App functionality (shared trip photos via user's own Google Drive `drive.file`; EXIF GPS & camera metadata stripped before upload) | `lib/features/sync/`, `lib/features/trip/` |
| App activity | App interactions | Yes (only if user opts in to analytics) | No | No | Optional (off by default) | Analytics (zero-ad, anonymous screens/events; no place names or coordinates) | Opt-in Firebase Analytics (Settings switch) |
| App activity | Other user-generated content | Yes | No | No | Optional | App functionality (shared trip stops/schedule in Firestore; user-published route templates) | `tripsV2/*`, `templates/*` |

## Data NOT Collected / NOT Uploaded
- **Personal library (`places`, notes, `place_visits`)**: Stored strictly on-device in SQLite (Drift).
- **Unshared photos & camera captures**: Stored strictly on-device; only moved when the user exports a `.pilgrimage` file or opts in to share one photo via Google Drive.
- **Advertising data, Contacts, Financial info, Health info, SMS/Call logs, Browsing history**: Not collected.

## Non-Commercial & Attribution Compliance
- **Anitabi data**: Licensed **CC BY-NC-SA 4.0** (non-commercial, attribution required). App must remain free with no ads or paid features built on Anitabi data.
- **OpenStreetMap**: Attribution displayed on maps and in Settings → About.
- **Bangumi**: Credited in Settings → About.
- **Privacy Policy URL**: `https://trip-planner-2775c.web.app/privacy.html` (add `en` and `ja` translations alongside `zh-TW` before Play review).
