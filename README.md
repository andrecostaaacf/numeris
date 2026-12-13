# Numeris

Numeris is a private, offline-first brain-training PWA built for two people
to play together. It has a calm, Mac-style interface (Inter typeface, grouped
lists, a sidebar on wide screens and a tab bar on phones). Android and iOS
targets remain available, but the web app is the primary distribution target.

## Included

- 44 challenge types across four skills, each with five adaptive levels:
  - **Math:** arithmetic, times tables, missing number, order of operations,
    percentages, fractions, squares and roots, running total, number patterns,
    shape algebra, magic squares, function machine, operator hunt, estimation,
    which-is-larger, number sense, averages, clock angles, time arithmetic,
    calendar, Roman numerals, binary, word problems, brain teasers
  - **Memory:** digit span, backwards span, tile memory, sequence tiles,
    word list, pairs, word order, flash count
  - **Focus:** colour clash (Stroop), arrows (flanker), Schulte table,
    spot the odd one, symbol count
  - **Logic:** syllogisms, ranking, knights and knaves, letter patterns,
    odd one out, mini sudoku (4×4 and 6×6), anagrams
- Daily workout: five challenges seeded by date, identical on every device,
  so you can compare scores
- Duel: pass-and-play, both players get exactly the same puzzles, running
  win tally
- 60-second sprint and surprise mix
- Mistake review with answers and explanations, per-skill accuracy, streaks
- Keyboard play on computers (type answers, Return to check, 1–5 for options)
- Light, dark or automatic appearance
- No ads, accounts, analytics, subscriptions, or backend

The Inter typeface (assets/fonts) is licensed under the SIL Open Font License 1.1.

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
