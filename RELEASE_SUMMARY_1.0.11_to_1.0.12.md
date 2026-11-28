# Domino Shak — release summary (1.0.11 → 1.0.12)

## 1.0.12 (latest)

- Added the app version to the bottom of Settings, driven by one `APP_VERSION` constant.
- Added a release-time check that fails web asset sync if `APP_VERSION` does not match `pubspec.yaml`, so the displayed version cannot drift on future releases.
- Made **Speed Up Bots / Skip bots** host-only; other players never see it.
- The host button now appears only when it is actually a bot’s turn, so it is hidden on a real player’s turn.
- Pressing the button on a real player’s turn does nothing — no state change, no timer change.
- Fast-forwarding bots now stops at the first real player and preserves that player’s 3-second pause and turn timer.
- Fixed the one-second overlap where the 3-second pause and turn timer appeared together; the pause is cleared exactly when the turn timer starts.
- Bot-seat information is now included in each player’s state so button visibility is correct for every seat.
- Bumped version to `1.0.12+12`.

## 1.0.11

- Added a host-only **Start** button on the Waiting for Players screen.
- The host can start immediately; empty seats are filled with bots.
- Added one shared bot difficulty selector for those bots: Easy, Medium, Hard, Learner.
- Host migration and reconnect snapshots now preserve bot seats and bot difficulty.
- Added a turn timer with host-controlled duration and absolute deadline on the host.
- Added a 3-second pause between moves; the turn timer starts only after that pause.
- Bot acceleration ignores the 3-second pause so skipped bot turns finish immediately.
- Grouped and highlighted host-only settings with an «إعدادات المضيف / Host controls» badge.
- Kept the settings overlay above the docked side chat.
- Volume controls now appear only when Sounds is enabled.
- Haptics and Keep screen awake are hidden on desktop web but kept in the app and mobile web.
- Removed «Hide Side Chat»; persistent side chat remains desktop-site only.
- Hidden chat settings and the chat button on the end screen in bot mode.
- Published 1.0.11 to the website, GitHub, and Play Closed testing - Alpha.

## Published targets for 1.0.12

- Website: `https://liardominoes.gt.tc/` deployed over explicit FTPS; 24/24 live files matched `SHA256SUMS.txt`, and `assetlinks.json` was valid.
- GitHub: tag `v1.0.12` and release `https://github.com/Ali-Ashraf-Saad/domino-shak/releases/tag/v1.0.12` with the signed APK and `SHA256SUMS.txt`.
- Play: version code `12` uploaded to Closed testing - Alpha; `track_info` reports `alpha: [12]` and `internal: [10]` (paused).
- Signed AAB SHA-256: `3f9ac099bd762e8fe464b59b1d3f5f1943592baa477f4724db425b65b2044378`.
- Signed APK SHA-256: `762bf55a7721b9e761324dc35df301bb4e89e7a5d367047f23533d8c649a0792`.
- Production was not rolled out; UGC moderation intake, content rating, Data Safety verification, and the 12-tester/14-day closed test remain open.
