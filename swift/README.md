# Boxing Timer — SwiftUI (iOS 26, Liquid Glass)

Native port of the [Flutter app](../flutter). Same features, presets, strings
and `UserDefaults` keys (`custom_modes`, `selected_mode_id`, `language_code`,
`theme_mode`, `biometric_unlock_enabled`). No account, no network except the
developer photo on the About screen.

Requires **Xcode 26** or later and the **iOS 26 SDK**.

## Quick start

```sh
open swift/BoxingTimer.xcodeproj
```

## Layout

| Path | What |
|---|---|
| `Packages/BoxingTimerCore` | Pure Swift: `TimerMode` and presets, the `TimerEngine` state machine (warm-up, rounds, rests, sound cues), `ModesState`/`ModesStore`, `ModeDraft` validation, duration formatting. No UI. |
| `BoxingTimer/App` | App entry and Face ID lock, preferences, `TimerModel` (1 s ticker) and `ModesModel`, sound player. |
| `BoxingTimer/Features` | `Timer`, `Modes` (list and editor sheet), `Settings`, `Info` (About, Privacy, Terms). |
| `BoxingTimer/Components` | Countdown ring, round dots, control buttons. |
| `BoxingTimer/Resources` | Assets, `bell.mp3` / `clash.mp3`, `Localizable.xcstrings`, `InfoPlist.xcstrings`. |

The project uses a synchronized folder, so new files under `BoxingTimer/` are
picked up by Xcode automatically.

## Tests

```sh
cd swift/Packages/BoxingTimerCore && swift test
```

## Strings

`Localizable.xcstrings` is generated from the Flutter `.arb` files (same keys)
plus `scripts/swift_only_strings.json`. ICU plurals become `<key>.one` /
`<key>.other`. After changing either:

```sh
python3 -I swift/scripts/arb_to_xcstrings.py
```

## Design (Liquid Glass)

- Standard navigation bar, toolbar, sheets, forms and confirmation dialogs, so
  the system supplies the glass.
- Glass is used only on controls floating over content: the toolbar buttons and
  the Start / Pause / Stop buttons (`.glass` and `.glassProminent` in a
  `GlassEffectContainer`). The ring, dots and lists stay flat, never glass on glass.
- The phase color (warm-up, round, rest, finished) tints the ring and a soft
  background wash behind the content.
- Dynamic Type (`ScaledMetric`), VoiceOver label and value on the countdown,
  numeric text transitions, haptics on phase change, and the screen stays awake
  while a fight runs.
- The Face ID lock covers the app as it goes to the background, so the app
  switcher never shows the timer.
- "Rate" uses the system review prompt (`requestReview`) instead of a store link.
