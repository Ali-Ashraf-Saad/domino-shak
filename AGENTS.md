# Domino Shak — agent notes

Operational lessons from the 1.2.0 work. Keep this file short and factual; update
it when a new pitfall is discovered.

## Source of truth and sync

- Edit the canonical web UI in `domino_shak_app/assets/web/index.html`.
- `domino_shak_web/index.html` is the deployment copy and must stay byte-identical.
- After any web edit run from the repo root (not from `domino_shak_app/`):
  `bash tools/sync_web_assets.sh` — it syncs both copies and regenerates
  `domino_shak_web/SHA256SUMS.txt`.
- Verify sync with `diff -q domino_shak_app/assets/web/index.html domino_shak_web/index.html`.

## Building

```bash
cd domino_shak_app
export JAVA_HOME=/usr/lib/jvm/java-17-openjdk-amd64
export DOMINO_UPLOAD_KEY_PROPERTIES=/home/ali/.config/domino_shak/upload-key.properties
/home/ali/flutter/bin/flutter build apk --release
/home/ali/flutter/bin/flutter build appbundle --release
```

- Version lives in `domino_shak_app/pubspec.yaml` (`version: X.Y.Z+CODE`).
- Also keep `APP_VERSION` in `index.html` in sync with the version name.
- Outputs: `build/app/outputs/flutter-apk/app-release.apk` and
  `build/app/outputs/bundle/release/app-release.aab`.
- After building, copy the AAB to `domino_shak_app/play_store_assets/app-release.aab`
  and regenerate `play_store_assets/SHA256SUMS.txt`.

## Tests used in this repo

- Local web preview: `python3 -m http.server 8765 --bind 127.0.0.1 --directory domino_shak_web`.
- UI checks run with headless Chrome + CDP over websocket (see patterns: temp
  profile dir, `Emulation.setDeviceMetricsOverride` 390x844, evaluate DOM rects).
- When killing the preview server, do not `pkill -f "http.server 8765"` in the
  same command that owns the shell — it can kill itself; use `[h]ttp.server`.
- Android checks: `adb -s R9KY9045TRB ...`; system font scale is
  `adb shell settings put system font_scale 1.7` (restore to 1.0 when done).
  Phone `RZ8T30GA9ZX` is often disconnected.

## Google Play release

- Helper: `./tools/play_supply.sh android validate_auth | track_info | upload_alpha`
  (runs Fastlane Supply in Docker; service-account key stays outside the repo at
  `/home/ali/.config/domino_shak/play-service-account.json`).
- Changelog file: `fastlane/metadata/android/ar/changelogs/<versionCode>.txt`,
  max 500 characters. The owner's preferred format wraps the text in `<ar>...</ar>`.
- Once a `versionCode` is uploaded it can never be reused or deleted from the
  Play artifact library. To drop a release from a track, use the Android
  Publisher API (`edits.insert` → `tracks.update` with `releases: []` → `edits.commit`)
  and then upload a higher `versionCode`.
- The API client is not installed on the host: make a venv in
  `/tmp/opencode/playenv` and `pip install google-api-python-client google-auth`
  if direct API calls are needed.

## GitHub release

- Tag and push, then:
  `GH_TOKEN_FILE=/home/ali/.config/domino_shak/gh-token RELEASE_TAG=vX.Y.Z bash tools/create_release.sh`
- The script updates an existing release's body/assets (PATCH) and uploads
  `app-release.apk` + `domino_shak_web/SHA256SUMS.txt`.
- Release notes in `create_release.sh` are hardcoded per version; keep them in
  sync with the Play changelog and the actual diff (`git diff v<prev> --stat`).

## Web deployment (explicit FTPS)

- `python3 -u tools/ftps_deploy.py --deploy --credentials-file /home/ali/.config/domino_shak/ftps-credentials`
- The FTPS host (`ftpupload.net`) intermittently stalls data channels; the tool
  retries per transfer with reconnect and uses a 45s+ timeout.
- Live site is behind a JS cookie challenge (`aes.js`), so plain `curl` returns a
  tiny challenge page. Verify deployment with headless Chrome (wait ~8s, then
  `fetch('/index.html')` and compare the SHA-256 with `domino_shak_web/index.html`).
- Deploy backups land in `deployment_backups/<timestamp>/` (ignored by git).

## UI/behavior gotchas

- Keep bot names, labels, and controls plain text/SVG; the only emoji allowed is
  the chat emoji quick row (`EMOJIS` array + `#emoBar`).
- Full-screen overlays (`.ov`, results) use z-index ~59; chat is 30. When chat is
  opened over a results overlay, `body.chat-over-overlay` raises it to 62.
- Game ids (`gidC`) must stay session-unique (`Date.now()` start) or persisted
  reward IDs suppress future wins.
- `#createBox`/`#soloBox` use `padding:12px`; keep it so content doesn't hug the
  border. `#botL`/`#lobBotL` are a 2-column grid for large system fonts.
- `#botDesc`/`#lobBotDesc` need top spacing from the difficulty grid.
- Do not delete `.~lock.RELEASE_SUMMARY_1.0.12_to_1.1.0.md#` (ONLYOFFICE lock).
- No uploads/deploys without the owner's explicit confirmation.
