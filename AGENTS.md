# Domino Shak — agent notes

Operational lessons from the 1.2.0 work. Keep this file short and factual; update
it when a new pitfall is discovered.

## Project map

- `domino_shak_app/assets/web/index.html` — canonical web UI + game logic
  (online/bots/voice/rewards/chat). The Android app is a WebView around this
  same file, so one edit covers app and web.
- `domino_shak_web/index.html` — deployment copy; must stay byte-identical.
- `domino_shak_app/lib/web_shell.dart` — WebView settings (e.g. text zoom).
- `fastlane/metadata/android/ar/changelogs/<versionCode>.txt` — Play notes.
- `domino_shak_app/play_store_assets/` — AAB, hashes, `RELEASE_CHECKLIST.md`.
- `tools/` — sync, FTPS deploy, Play Supply, GitHub release helpers.

## Source of truth and sync

- Edit only `domino_shak_app/assets/web/index.html`.
- After any web edit run from the repo root (never from `domino_shak_app/`):
  `bash tools/sync_web_assets.sh` — it syncs the deploy copy and regenerates
  `domino_shak_web/SHA256SUMS.txt`.
- Verify with `diff -q domino_shak_app/assets/web/index.html domino_shak_web/index.html`.
- Live copy hash must match both afterwards.
- `sync_web_assets.sh` deletes `domino_shak_web/.well-known/assetlinks.json` unless
  `PLAY_APP_SIGNING_SHA256` / `UPLOAD_KEY_SHA256` are set. The committed production
  file must be restored (`git checkout -- domino_shak_web/.well-known/assetlinks.json`)
  after syncing without those env vars; never deploy with it missing.

## Building, versioning, verifying builds

```bash
cd domino_shak_app
export JAVA_HOME=/usr/lib/jvm/java-17-openjdk-amd64
export DOMINO_UPLOAD_KEY_PROPERTIES=/home/ali/.config/domino_shak/upload-key.properties
/home/ali/flutter/bin/flutter build apk --release
/home/ali/flutter/bin/flutter build appbundle --release
```

- Bump `version:` in `domino_shak_app/pubspec.yaml` (`X.Y.Z+CODE`). Play
  **never** reuses a `versionCode`; every re-upload needs a higher one.
- Keep `APP_VERSION` in `index.html` equal to the version name (`1.2.0`).
  Settings displays it.
- After building: copy the new AAB over
  `domino_shak_app/play_store_assets/app-release.aab`, regenerate that folder's
  `SHA256SUMS.txt`, and update hashes/notes in `RELEASE_CHECKLIST.md`.
- Verify the built APK really contains web changes:
  `unzip -p <apk> assets/flutter_assets/assets/web/index.html | grep -c "<marker>"`.
- Check installed build: `adb shell dumpsys package com.dominoshak.domino_shak | grep -E "versionName|versionCode"`.
- Builds are fast (~30s APK, ~5s AAB when Gradle is warm).

## Testing patterns

### Headless web checks

- Local preview: `python3 -m http.server 8765 --bind 127.0.0.1 --directory domino_shak_web`.
- Kill it with `pkill -f "[h]ttp.server 8765"` — plain `pkill -f "http.server 8765"`
  inside the same shell command can match and kill that shell.
- UI tests use headless Chrome + CDP over websocket: temp `--user-data-dir`,
  `Emulation.setDeviceMetricsOverride` 390x844 DPR2 mobile, `Runtime.evaluate`,
  `Page.captureScreenshot`. Seed `localStorage` keys `dmnshk-set`,
  `dmnshk-lang` (`ar`/`en`), `dmnshk-rewards-v1`, then `Page.reload`.
- **Page JS is wrapped in an IIFE**, so functions like `toggleChat` are not
  globals. To test internals, copy `index.html` to a temp `_vtest.html` served
  from `domino_shak_web/` injecting `window.__hook={...}` near the end, then
  delete the temp file from BOTH dirs afterwards.
- Long transfers/jobs: run with `python3 -u ... > /tmp/opencode/log 2>&1` in the
  background. Do not pipe long-running commands through `tail` (buffers output
  until exit and hides progress).

### What the 1.2.0 tests covered (reuse the patterns)

- **Rewards:** Easy 0, Medium 15, Hard 25, Learner 35, Online 40; 100 points per
  level; wins only; duplicate `gid` ignored; level wraps at 100; `rewards.gids`
  capped to last 80; `gidC=Date.now()` start so old stored IDs never collide.
- **Voice:** two instances, stub `navigator.mediaDevices.getUserMedia`, count
  calls. Web must call it once per side across repeated mute/unmute cycles;
  muted sender detached (`kind` null) / track `enabled=false`; unmute restores
  sender; leave table/page releases stream fully. Mic is secure-context only:
  works on `localhost`, not over LAN HTTP.
- **Chat over results:** force `.ov` overlay open, click `#overChat`, assert
  `#chat` not hidden, z-index 62 > overlay 59, and `elementFromPoint` hits chat.
- **Layout:** `document.documentElement.scrollWidth === innerWidth`; bot level
  buttons form a 2x2 grid inside the panel; `#botDesc`/`#lobBotDesc` have clear
  space above them.

### Android device checks

- Phone `R9KY9045TRB` (SM-A075F, 720x1600, density 300) is usually attached;
  `RZ8T30GA9ZX` is often disconnected.
- `adb -s <id> install -r <apk>`, `am force-stop`, `am start -n .../.MainActivity`,
  `screencap -p`, `input tap/swipe`.
- Enlarged-font layout test: `adb shell settings put system font_scale 1.7`
  (WebView follows it), then restore `1.0` when done.
- If the phone is not listed by `adb devices -l`, it is disconnected; do not
  assume installation succeeded.
- Emulator WebView inspection needs a **debug** APK: `flutter build apk --debug`,
  install, then `adb forward tcp:9333 localabstract:webview_devtools_remote_<pid>`
  (socket from `/proc/net/unix`); release WebViews are not inspectable.
- Local desktop↔emulator PeerJS tests: pass
  `--disable-features=WebRtcHideLocalIpsWithMdns` to headless Chrome, otherwise
  mDNS host candidates never connect to the emulator.
- PeerJS emits `open` again after a signalling reconnect. Host code must only
  run its pre-game `onOpen` (e.g. `renderLobby`) while `!G`, or a reconnect can
  overwrite an active game with the lobby.
- Android backup export uses the native `saveBackup` MethodChannel to Downloads;
  release AAB/APK build config is AGP 9.0.1 / Gradle 9.1.0 with R8 full mode,
  optimized resource shrinking, and explicit release minify/shrink + ProGuard.

## Google Play release

- Helper: `./tools/play_supply.sh android validate_auth | track_info | upload_alpha`
  (Fastlane Supply in Docker; service-account key outside repo at
  `/home/ali/.config/domino_shak/play-service-account.json`, mode 600).
- Upload takes ~3 minutes. Verify with `track_info` afterwards.
- Changelog file `fastlane/metadata/android/ar/changelogs/<versionCode>.txt`,
  **max 500 characters**. Owner's preferred format wraps the whole note in
  `<ar>...</ar>` tags (Play stores them literally).
- A release can show "changes under review" in Console while the API reports
  `status: "completed"`; review state is not exposed by the API.
- Uploaded `versionCode`s cannot be deleted or reused. To cancel/remove a
  release from a track, use Android Publisher API:
  1. `edits.insert` → `get` track → `tracks.update` with `releases: []` → `edits.commit`.
  2. Upload a higher `versionCode`; old release is gone from the track.
- Host has no Google API client: use venv `/tmp/opencode/playenv`
  (`pip install google-api-python-client google-auth`), recreate if missing.
- `alpha` is the active closed-testing track (code 16 as of 2026-12-08);
  `internal` is paused on 1.0.10; production untouched.

## GitHub release

- Token: `/home/ali/.config/domino_shak/gh-token`.
- `GH_TOKEN_FILE=... RELEASE_TAG=vX.Y.Z bash tools/create_release.sh` — creates
  or PATCHes the release body and replaces `app-release.apk` + `SHA256SUMS.txt`.
- Release notes are hardcoded in that script per version; update them from
  `git diff v<prev> --stat` and keep them aligned with Play notes.
- If rebuilding the same version name, `git tag -f vX.Y.Z <commit>` and force-push
  the tag, then rerun the release script.
- Verify uploaded asset digests via the GitHub API; compare with local hashes.

## Web deployment (explicit FTPS)

- `python3 -u tools/ftps_deploy.py --deploy --credentials-file /home/ali/.config/domino_shak/ftps-credentials`
  (credential file must be mode 600).
- Host `ftpupload.net` intermittently stalls data channels for >45s; the script
  retries per transfer with reconnect (`transfer()`, `_RECONNECT`). Run it in
  background with a log file; it may take several minutes (backup + upload +
  promote, ~26 files).
- The live site sits behind a JS cookie challenge (`aes.js`), so `curl` gets a
  tiny challenge page. Verify with headless Chrome: wait ~8s after
  `https://liardominoes.gt.tc/`, then `fetch('/index.html')`, hash the text, and
  compare with `domino_shak_web/index.html`.
- Backups land in `deployment_backups/<timestamp>/` (git-ignored).

## UI / behavior gotchas

- UI text, bot names and controls stay plain text/SVG. The **only** emoji allowed
  is the chat quick row (`EMOJIS` array rendered into `#emoBar`).
- Full-screen results/settings overlay is z-index ~59; chat is 30. Chat opened
  over a results overlay needs `body.chat-over-overlay` (`#chat` 62, `#chatBack`
  61). Add/remove that class in `toggleChat`/`applyChatDock`/`closeOv`.
- `#createBox`/`#soloBox` keep `padding:12px` so content doesn't hug borders.
- `#botL`/`#lobBotL` are 2-column CSS grids for large fonts; `.seg` wraps,
  `.seg button` has `min-width:0`, `.modepick button` wraps, `html`/`body` have
  `overflow-x:hidden`. Avoid fixed-width panels that overflow on `font_scale 1.7`.
- `#botDesc`/`#lobBotDesc` must have top margin from the difficulty grid.
- Voice on web keeps one granted `MediaStream`: mute disables tracks and detaches
  senders; unmute re-enables/restores; leaving the table releases tracks. Android
  shell (`inAppShell()`) releases the stream fully on mute/release.
- `gidC` must start from `Date.now()`; small reused IDs are blocked by persisted
  `rewards.gids`.
- Don't delete `.~lock.RELEASE_SUMMARY_1.0.12_to_1.1.0.md#` (ONLYOFFICE lock).
- Never upload/deploy/publish without the owner's explicit confirmation.
