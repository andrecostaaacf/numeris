# Numeris

Numeris is a private, offline-first mental-arithmetic PWA for phones. It is a
clean-room project inspired by the general workflow of commercial brain
training apps, with original branding, copy, and interface. Android and iOS
targets remain available, but the web app is the primary distribution target.

## Included

- 60-second mixed-arithmetic boost
- Daily 20-question challenge
- Multiplication tables from 1 through 12
- Personal workouts with operation, difficulty, and length controls
- Mistake collection and targeted retry
- Session totals, accuracy, streaks, and correct-answer count
- Dark mode and optional timer
- Per-device offline progress in browser storage
- Installable PWA manifest and custom offline service worker
- No ads, accounts, analytics, subscriptions, or backend

## Develop

```sh
flutter pub get
flutter run -d chrome
```

## Build the PWA

```sh
flutter build web --release --no-wasm-dry-run
```

Deploy the contents of `build/web/` to any HTTPS static host. No application
server or database is needed. For hosting below a path such as
`https://example.com/numeris/`, build with `--base-href /numeris/`.

## Install on iPhone

1. Open the deployed HTTPS URL in Safari.
2. Tap Share, then **Add to Home Screen**.
3. Enable **Open as Web App** and tap **Add**.
4. Open Numeris from its Home Screen icon once while online. Later sessions can
   work offline.

Progress belongs to the individual browser installation. Clearing Safari site
data removes it; synchronized scores would require an optional backend later.

## Verify

```sh
flutter analyze
flutter test
```
