# Play release checklist

Status: **1.3.0 published on 2026-12-31 — web deployed, GitHub release
`v1.3.0`, and AAB `versionCode 17` uploaded to Production.** The
earlier
1.2.0 release was published on 2026-12-08 with web deployed, GitHub release
`v1.2.0`, and AAB `versionCode 16` uploaded to Closed testing - Alpha with
Fastlane Supply**. The earlier `versionCode 15` release was cancelled and
removed from the track because it was stuck in review. Internal testing remains paused on `1.0.10`, and production
has not been rolled out. This checklist tracks what is ready and what still
blocks production release.

## Local build (2026-12-30) — 1.3.0 (NOT published, uploaded, or deployed)

- Version: `1.3.0` (`versionCode 17`, `pubspec.yaml version: 1.3.0+17`).
- Built with `flutter build apk --release` and `flutter build appbundle --release`
  using AGP 9.0.1 / Gradle 9.1.0 with R8 full mode, optimized resource shrinking,
  explicit release minify/shrink and ProGuard rules.
- Release APK: `domino_shak_app/build/app/outputs/flutter-apk/app-release.apk`
  (50,082,427 bytes), SHA-256 `f4d47fd402c0c56bca29f0361cd7c07e8692ed6cc0b4c4a016d91c0ad735c9f9`.
- `app-release.aab` (copied to this folder): 42,879,087 bytes, SHA-256 `0b99559eec4cea14ec2763f85b8bc566e3c547d3baa0588ffb486ad30e177fda`;
  `jarsigner -verify` = `jar verified` (upload key `CN=Domino Shak…`).
- Bundled `assets/web/index.html` SHA-256:
  `8a76fb6f7459ae75cbd03275df4383a6bd8dd8fe40a2f6062b4816a22019570d`
  (matches canonical and synced `domino_shak_web/index.html` in both APK and AAB).
- Local fixes/features: mobile web parity; visible Quick Play countdown and wait
  setting (default 60 seconds, plus an endless/forever option); deterministic
  Quick Play slots with join-until-full; chat replies and emoji reactions with
  counts; signed tamper-proof backup export/import (native Android Downloads
  export); Space toggle-only recording gated to open chat; chat available with
  2+ real players even alongside bots; independent bot/online reward pools
  (mixed games = online); claim soft highlight; rate screen opens Play Store;
  rotating tips; reward section now hides when empty and separates bot/online pools; Quick Play keeps deterministic QM slots, has a clear compact wait setting, and lets the host add 60 seconds while waiting; chat replies support double-click on desktop and horizontal swipe on touch; the Quick Play wait strip is simplified to time plus +60s; Space voice recording works during desktop online play without opening Chat, requires at least two real players, and is disabled in bot games; voice calls are receive-first, show each player mic state, and support per-player local muting. Review fixes: Home shows only the active mode's level with no
  bot/online prefix (Local network shows none), Settings keeps both levels;
  app/site/GitHub links open only in a new tab/external app leaving the game
  untouched; removed WebView ghost overlap near the table-code divider
  (dropped `backdrop-filter`); rotating tips are shorter, less frequent and
  swipe-dismissible; informational/legal content moved into a new `معلومات` /
  `Information` dialog reachable from Home and Settings. Post-build emulator
  testing also fixed a PeerJS reconnect re-rendering the lobby over an active
  game, and removed the stale Android shim lobby-hint override so host/guest
  hints follow the web UI language.
- Tests: `flutter analyze` clean, `flutter test` 11/11; headless Chrome CDP
  suites 57/57 core, 59/59 UI, 12/12 two-to-five-player Quick Play, 32/32
  extras/mobile, and 170/170 for the latest review batch (mode levels, new-tab links, info dialog,
  Quick Play 60/forever plus timed countdown, reward gating, tips, layout/no-overflow
  at multiple viewport sizes and zoom, no JS errors).
  Android checks passed on the Android 14 emulator and physical SM-A525F
  (`RZ8T30GA9ZX`, Android 14): signed backup export/import and tamper
  rejection, external app/site/GitHub links, Play rating intent, privacy
  back navigation, Quick Play forever branding/start, tips dismiss, Info
  dialog, and font_scale 1.7 layout.
- Prepared Arabic Play notes in `../../fastlane/metadata/android/ar/changelogs/17.txt`
  with the latest Quick Play, voice, chat reply, UI, and Android build changes.
- Published website: `https://liardominoes.gt.tc/`.
- Published GitHub release: `https://github.com/Ali-Ashraf-Saad/domino-shak/releases/tag/v1.3.0`
  with `app-release.apk` and `SHA256SUMS.txt`.
- Published Play Production release: `versionCode 17`. The completed Alpha
  release remains in Play's track history; Google Play's Publisher API does not
  delete an already-completed release. The Alpha track itself should be
  deactivated from Play Console with **Deactivate track** if closed testing
  must be removed entirely.

## Current build (2026-12-07) — 1.2.0

- Version: `1.2.0` (`versionCode 16`, `pubspec.yaml version: 1.2.0+16`).
- Built with `flutter build apk --release` and `flutter build appbundle --release`
  with `DOMINO_UPLOAD_KEY_PROPERTIES` outside the project. Signer cert SHA-256
  `83:6A:88:…:4A:7C` (upload key).
- `app-release.aab` SHA-256: `4e4d540dbbccc6f40aade76b26b1c9bbcc61b1daa6ef5c6f9be9790a34008d14`.
- Release APK SHA-256: `0609a0804e95fcc5f661536e982202418c70a97776f649792e0b6cc3446cb49c`.
- Bundled `assets/web/index.html` SHA-256:
  `79bd73b108a3927b33e6109d69a67d9a7d1387e0d58523997fe9921f99f53b16`
  (matches the canonical source and the synced public site).
- Changes vs `1.1.1`: rewards system (100 points per level; win points Easy 0,
  Medium 15, Hard 25, Learner 35, Online 40); fixed wins not counting after
  reopening the app/site (session-unique game ids); clearer voice calls with a
  talking lamp; mute now stops the microphone for real (web asks for the mic
  permission once and reuses the stream); dismissible table hints; doubt/skip
  confirmations off by default; chat window offset fixed on small screens;
  previous rows stay visible in compact mode; results-screen chat button no
  longer opens behind the overlay; Home/bot setup layout no longer overflows
  when the phone font is enlarged; the chat emoji row is back; the bot level
  description no longer touches the level buttons.
- Website `domino_shak_web/` deployed to `https://liardominoes.gt.tc/` via
  explicit FTPS; live files verified against `SHA256SUMS.txt`.
- GitHub: tag `v1.2.0` and release
  `https://github.com/Ali-Ashraf-Saad/domino-shak/releases/tag/v1.2.0` with the
  signed APK and `SHA256SUMS.txt`.
- Play: the AAB was uploaded to `alpha` with
  `./tools/play_supply.sh android upload_alpha`. Arabic release notes live in
  `fastlane/metadata/android/ar/changelogs/16.txt` (278 characters including
  the `<ar>` wrapper, under the 500-character Play limit). `track_info`:
  internal `[10]` (paused), alpha `[16]`.
- Still open before production: real UGC moderation/report intake, content
  rating, Data Safety verification, and completion of the 12-tester/14-day
  closed test.

## Ready

- [x] Final application ID confirmed: `com.dominoshak.domino_shak` (`RELEASE_DECISIONS.md`).
- [x] App icon 512x512: `icon.png` (appearance updated by the owner on 2026-11-18).
- [x] Feature graphic 1024x500: `feature_graphic.png` (appearance updated by the owner on 2026-11-18).
- [x] Seven real on-device (phone) screenshots, cropped to 1080x1920: `screenshots/`.
- [x] Arabic and English listing drafts: `listings/`.
- [x] In-app privacy policy bundled and reachable from home and Settings.
- [x] Privacy/Data Safety/UGC planning docs copied here for review.
- [x] UGC terms gate, anonymous pid, local report outbox, block/filter implemented and tested.
- [x] `flutter analyze` clean; `flutter test` 11/11 passing.

## Blocking — must be resolved before submission

- [x] Developer-owned contact email/site: **provided** — `Domino Shak` / `دومينو شك`, `dominoshak.support@gmail.com`. Inserted in the policy and both listings.
- [x] Public HTTPS privacy-policy URL: `https://ali-ashraf-saad.github.io/dominoshak-privacy/` confirmed publicly accessible over HTTPS by the owner on 2026-11-18.
- [ ] Real UGC moderation/report intake: local outbox only; no reviewer receives reports. `UGC_MODERATION_PLAN.md` design approved but not deployed (deployment needs separate approval). Manual email reports are possible but are not an in-app moderation system.
- [ ] Content-rating questionnaire answers (expect at least Teen/12+ because of chat and voice with strangers).
- [ ] Data Safety answers re-verified against the exact final AAB (`DATA_SAFETY_SUBMISSION.md`).
- [x] Final AAB rebuilt for `1.0.12` with the upload key and the updated web assets; locally verified. Hash recorded below. **Uploaded to Closed testing - Alpha on 2026-11-29.**

## Technical verification to repeat on the final build

- [x] No developer backend, analytics, ads, or crash-reporting SDK markers in the AAB (static check of dependency metadata and `.dex`/`.so` strings).
- [x] Bundled PeerJS 1.5.4 cloud broker (`0.peerjs.com:443` over WSS) verified in the AAB; the app passes a STUN-only `PEER_OPTS` config to both `Peer` constructors. The library's built-in default TURN entry is overridden; real-device Test B3 saw no TURN candidate.
- [x] WebView navigation allow-list still limits http(s) to `localhost:8080` (code and compiled-shell review; runtime device tests were on the earlier debug build).
- [ ] Clean uninstall clears all local data (name, settings, tokens, pid, terms, blocklist, reports). Reinstall is not equivalent to clean uninstall.
- [ ] Real microphone capture on a device with a working audio input (not verifiable in the test environment — synthetic WebAudio only).
- [ ] Two-device multiplayer on a network without AP/client isolation (Tests A/B passed on the previous AP; Phase 7 re-test was blocked by client isolation).
- [ ] Cross-network / restrictive-NAT behavior and TURN decision.

## Signing

- [x] Play App Signing chosen (`RELEASE_DECISIONS.md`).
- [x] Local upload keystore generated with a random password in `0600` files outside the project (`~/.config/domino_shak/`), never printed, logged, or committed. Release builds now fail without the properties file instead of falling back to debug signing.
- [x] Final signed AAB rebuilt with the upload key after URL confirmation: `app-release.aab`, SHA-256 `16d75cd96675b9a6844063b565a109bdd52178c5bd06a103d6eb3f463fc1dbaf`. Signer cert `CN=Domino Shak…`, SHA-256 `83:6A:88:B3:88:B3:13:DD:13:CC:2C:33:3C:52:CA:71:AB:A9:25:C6:73:45:4B:8E:E1:1C:D8:44:A8:93:4A:7C`; `jarsigner -verify` = `jar verified`. Manifest confirms `com.dominoshak.domino_shak`, `1.0.0`, minSdk 24/targetSdk 36, `allowBackup=false`; bundled policy hash matches source and game assets are unchanged.
- [x] Play App Signing enrollment and first AAB upload completed in Play Console
  by the owner's browser session on 2026-11-25. No Play credentials are stored
  in this repository.

## Artifacts

| File | Purpose | SHA-256 |
| --- | --- | --- |
| `icon.png` | 512x512 Play icon (owner-updated appearance) | `8beec35d2d78564cfaff65c497bfbd981f58236c796fd0600eeecfc8df625abd` |
| `feature_graphic.png` | 1024x500 feature graphic (owner-updated appearance) | `039b7eb0f9b09538a57de452ceee94a9efbfe97f95865af657b647ca5c78f3e8` |
| `screenshots/*.png` | 7 real phone screenshots, 1080x1920 | See `SHA256SUMS.txt` |
| `app-release.aab` | Upload-key-signed local AAB, version `1.3.0` (`versionCode 17`) — not uploaded; prior published `1.2.0` (`versionCode 16`) hash was `4e4d540dbbccc6f40aade76b26b1c9bbcc61b1daa6ef5c6f9be9790a34008d14` | `eacfdef897737c3930b7e13d5fd08e45d4c06b70faf1f14e0ecb3023d395038c` |
| `listings/` | Arabic and English listing drafts | — |
| `PRIVACY_POLICY.html` | Privacy policy copy (confirmed contact + target URL) | `8a652aab2dc9edc398b5aaaa103f79a41ce6022438ba6ef508411773f2d755fd` |

## Privacy-policy hosting

- `../../privacy_site/index.html` is the self-contained GitHub Pages copy of the policy (no in-app back button, canonical URL set).
- Repository: `https://github.com/Ali-Ashraf-Saad/dominoshak-privacy` · Target URL: `https://ali-ashraf-saad.github.io/dominoshak-privacy/`.
- Exact publish steps are in `../../privacy_site/README.md`. Owner confirmed public HTTPS access on 2026-11-18; the AAB was rebuilt and verified locally. **Do not upload** without a separate explicit approval.

## Final AAB verification (2026-11-18)

- `flutter analyze`: no issues. `flutter test`: 7/7 passed.
- Built with `flutter build appbundle --release` and `DOMINO_UPLOAD_KEY_PROPERTIES` pointing outside the project; release signing cannot fall back to debug.
- AAB contents: bundled `PRIVACY_POLICY.html` SHA-256 `8a652aab…` (matches source), `index.html` `a9a1f0c6…` (unchanged), `vendor/peerjs.min.js` `ad5d8870…`; fonts, font licenses, and network security config present.
- STUN-only `PEER_OPTS` is passed to both `Peer` constructors; the PeerJS library's built-in default TURN entry is overridden. No analytics/ads/crash-reporting SDK markers found in the AAB dependency metadata or `.dex`/`.so` strings.
- Signer certificate SHA-256 `83:6A:88:B3:88:B3:13:DD:13:CC:2C:33:3C:52:CA:71:AB:A9:25:C6:73:45:4B:8E:E1:1C:D8:44:A8:93:4A:7C`; `jarsigner -verify` reports `jar verified` (self-signed chain and missing timestamp warnings are expected for an upload key).
- Original website `../../index.html` unchanged: `d9d711ea1601785d89fb1b94845537c330ff95aa6bb412eafd3d95115d4b3e4f`.

### Store-asset update (2026-11-18)

- `icon.png` and `feature_graphic.png` were **intentionally updated by the app owner** to change their appearance; the owner confirmed this. The rewrite also added an identical 5,758-byte PNG `caBX` (C2PA content-credentials) chunk to each file.
- Original hashes (superseded): icon `96a9b3915859a8b54472888310981ea23abf79b3659ae56919f289aa1c552efd`, feature graphic `2b0317c6fcd0eb95736fa9626df1e629ca5c890f63378c85e30ada7a3f7b44b8`.
- Current hashes (recorded in both the artifact table and `SHA256SUMS.txt`): icon `8beec35d2d78564cfaff65c497bfbd981f58236c796fd0600eeecfc8df625abd`, feature graphic `039b7eb0f9b09538a57de452ceee94a9efbfe97f95865af657b647ca5c78f3e8`.
- Visible dimensions verified: 512x512 and 1024x500 RGB, non-blank. The AAB, bundled web assets, privacy policy, original website, and all other checksums are unchanged. Store images are not part of the AAB, so no rebuild is required.

## Reminder

Building a signed AAB locally is allowed. The owner explicitly approved
publishing `1.0.12` everywhere on 2026-11-29; the website, GitHub release/tag,
and Play Closed testing - Alpha are complete. Production still needs the
remaining policy/testing items above.

## Final Play build (2026-11-25)

- Version: `1.0.6` (`versionCode 6`, from `pubspec.yaml` `version: 1.0.6+6`).
- Built with `flutter build appbundle --release` and `DOMINO_UPLOAD_KEY_PROPERTIES` outside the project.
- `app-release.aab` SHA-256: `a12411f4cee54f4b59f869b8060828d749a9c3ea2e09ea58719ea19fa66ce1c1`; `jarsigner -verify` = `jar verified`.
- Package `com.dominoshak.domino_shak`; minSdk 24; targetSdk 36; signer SHA-256 `83:6A:88:…:4A:7C`.
- `flutter analyze`: no issues. `flutter test`: 11/11 passed.
- Bundled `assets/web/index.html` matches the canonical source byte for byte (`8004bc8f…71e0`).
- **Change:** invitation links now open in the browser first and show an in-page chooser — «افتح التطبيق» (`intent://…;package=com.dominoshak.domino_shak;end`) or «كمّل في الموقع». `android:autoVerify` was removed from the HTTPS intent filter so Android no longer bypasses the page; the filter stays so the explicit intent can launch the app.
- `assetlinks.json` remains published for a possible future return to verified auto-open.
- This supersedes the 2026-11-21 AAB. First upload target: **Internal testing**.
- Still open before production: real UGC moderation/report intake, content-rating questionnaire, Data Safety verification.

## Previous build (2026-11-25) — 1.0.10

- Version: `1.0.10` (`versionCode 10`, `pubspec.yaml version: 1.0.10+10`).
- `flutter analyze`: no issues. `flutter test`: 11/11 passed.
- Built with `flutter build appbundle --release` and `DOMINO_UPLOAD_KEY_PROPERTIES`
  outside the project. Signer cert SHA-256 `83:6A:88:…:4A:7C` (upload key).
- `app-release.aab` SHA-256: `b1424ecc68ad4767b77aaededb8a04951c56265319d402f8a7ee2818585a4465`.
- Release APK SHA-256: `edca328fcbee67e512ae3f3d550eba441df1f351f3ad2cd971849322ac0e56f5`.
- Bundled `assets/web/index.html` SHA-256: `d969a53753e7fd2153ed7e56f4421396a21a0b0e2773c16ac2a9017966895498`.
- UI batch on top of 1.0.6: organised Settings sections; removed content-zoom
  slider (only `−`/`+` remain) and fixed zoom repaint/layout; improved log
  positions and hid log options when the log is off; removed chat swipe hint;
  fixed dialog entry flash.
- Website `domino_shak_web/` deployed to `https://liardominoes.gt.tc/` via
  explicit FTPS; all 24 live files verified byte-for-byte against
  `domino_shak_web/SHA256SUMS.txt` in the browser.
- **Published to Play Internal testing on 2026-11-25** as release
  «1.0.10 - تحسينات الواجهة والتحكمات» (version code 10), with no devices lost
  from the previous compatibility set. The track was then **paused** the same day
  at the owner's request; Play Console now shows it as «غير نشط», with a
  «استئناف مسار الاختبار» button to restore it.
- **Promoted to Closed testing - Alpha on 2026-11-25.** Play Console lists the
  same release there with status «قيد المراجعة» (under review), version code 10,
  178 countries/regions. Alpha remains active; the earlier `1.0.6` alpha release
  is still listed for existing testers.
- Release notes use Play's `<ar>…</ar>` language-tag format.
- Future uploads are wired for Fastlane Supply via `./tools/play_supply.sh`
  (`validate_auth`, `track_info`, `upload_internal`, `upload_alpha`,
  `promote_alpha`); the service-account JSON key is held outside the repository
  and mounted read-only. See `PLAY_CLI_RELEASE.md`. No Play Console credentials
  are stored in this repo. Pausing a track is a Console-only action; the Play API
  cannot delete a predefined track, and halting the release via the API returned
  a Google 500 while Alpha was under review.
- Still open before production: real UGC moderation/report intake, content
  rating, Data Safety verification, and completion of the 12-tester/14-day
  closed test.

## Current build (2026-11-29) — 1.0.12

- Version: `1.0.12` (`versionCode 12`, `pubspec.yaml version: 1.0.12+12`).
- `flutter analyze`: no issues. `flutter test`: 11/11 passed.
- Built with `flutter build apk --release` and
  `flutter build appbundle --release` with `DOMINO_UPLOAD_KEY_PROPERTIES`
  outside the project. Signer cert SHA-256 `83:6A:88:…:4A:7C` (upload key).
- `app-release.aab` SHA-256:
  `3f9ac099bd762e8fe464b59b1d3f5f1943592baa477f4724db425b65b2044378`.
- Release APK SHA-256:
  `762bf55a7721b9e761324dc35df301bb4e89e7a5d367047f23533d8c649a0792`.
- Bundled `assets/web/index.html` SHA-256:
  `fc8f634c0ec5fa4a4b4862898e3b619f73041dbdfc01ccaae0716a006abe2f0e`
  (matches the canonical source and the synced public site).
- Changes: Settings shows the version at the bottom with a release-time guard;
  Skip bots is host-only and only shown on bot turns; fast-forwarding stops at
  the first human and preserves the 3-second pause; the pause and turn timer no
  longer overlap at 31 seconds; bot seats are sent in each player's view.
- Website `domino_shak_web/` deployed to `https://liardominoes.gt.tc/` via
  explicit FTPS; all 24 live files verified byte-for-byte against
  `SHA256SUMS.txt` in the browser. `assetlinks.json` is valid.
- GitHub: tag `v1.0.12` and release
  `https://github.com/Ali-Ashraf-Saad/domino-shak/releases/tag/v1.0.12` with
  the signed APK and `SHA256SUMS.txt`.
- Play: the AAB was uploaded to `alpha` with
  `./tools/play_supply.sh android upload_alpha`. Arabic release notes live in
  `fastlane/metadata/android/ar/changelogs/12.txt` (389 characters). `track_info`:
  internal `[10]` (paused), alpha `[12]`.
- Still open before production: real UGC moderation/report intake, content
  rating, Data Safety verification, and completion of the 12-tester/14-day
  closed test.

## Previous build (2026-11-29) — 1.0.11

- Version: `1.0.11` (`versionCode 11`, `pubspec.yaml version: 1.0.11+11`).
- `flutter analyze`: no issues. `flutter test`: 11/11 passed.
- Built with `flutter build apk --release` and
  `flutter build appbundle --release` with `DOMINO_UPLOAD_KEY_PROPERTIES`
  outside the project. Signer cert SHA-256 `83:6A:88:…:4A:7C` (upload key).
- `app-release.aab` SHA-256:
  `7a26dc9bb038ce1926ef2c8a9256355fc85c4409450b6ac1215794c0c552a6f7`.
- Release APK SHA-256:
  `a694eb90f44d0118389a030767d96dc9c20b450e9978c5e1e577ffa825b12e42`.
- Bundled `assets/web/index.html` SHA-256:
  `0510ee5320c68ecd89a2127dda7768d62ebc22b7ed3681f0882db265c67a1cea`.
- Changes: host-only Start with bots and one shared bot difficulty, turn timer
  after the 3-second pause, bots that skip the pause, highlighted host
  controls, and settings/chat/audio refinements.
- Website `domino_shak_web/` deployed to `https://liardominoes.gt.tc/` via
  explicit FTPS; all 24 live files verified byte-for-byte against
  `domino_shak_web/SHA256SUMS.txt` in the browser. `assetlinks.json` is valid.
- GitHub: tag `v1.0.11` and release
  `https://github.com/Ali-Ashraf-Saad/domino-shak/releases/tag/v1.0.11` with
  the signed APK and `SHA256SUMS.txt`.
- Play: the AAB was uploaded to `alpha` with
  `./tools/play_supply.sh android upload_alpha`. Arabic release notes live in
  `fastlane/metadata/android/ar/changelogs/11.txt` (406 characters, under
  Play's 500-character limit). `track_info`: internal `[10]` (paused), alpha
  `[11]`.
- Still open before production: real UGC moderation/report intake, content
  rating, Data Safety verification, and completion of the 12-tester/14-day
  closed test.

