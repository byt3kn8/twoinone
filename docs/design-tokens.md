# Design tokens (v0.1)

The style rules from Orem's wireframes, written down once. Code lives in
`app/lib/app/theme.dart`. `app/test/design_rules_test.dart` checks the
code still matches this page, so change both together.

Feel: a farm app, not a bank app. Cream paper, leaf green, maize buttons,
big targets for wet or gloved hands.

## Colours

| Token | Hex | Used for |
|---|---|---|
| `FarmColors.cream` | `#F7F2E7` | Page background |
| `FarmColors.leaf` | `#2F5D3A` | Brand, headings, nav, outlined buttons |
| `FarmColors.maize` | `#E2B23C` | Main (filled) buttons, with ink text |
| `FarmColors.alert` | `#C2412D` | Deaths, errors |
| `FarmColors.ink` | `#2A2418` | Body text |

Helper: `FarmColors.alertDark` `#9A3F1C` for text on alert tints (the
"Not well" button, vet alert lines). Cards are white on cream.

## Type

Both fonts are bundled in `app/assets/fonts`, so they work offline.

| Theme style | Font | Size | Weight |
|---|---|---|---|
| displaySmall | Fraunces | 34 | 600 |
| headlineMedium (screen titles) | Fraunces | 28 | 600 |
| headlineSmall | Fraunces | 24 | 600 |
| titleLarge (app bar, questions) | Fraunces | 22 | 600 |
| titleMedium | Inter | 17 | 600 |
| bodyLarge (main reading text) | Inter | 17 | 400 |
| bodyMedium | Inter | 15 | 400 |
| bodySmall (help, notes) | Inter | 13 | 400 |
| labelLarge (button text) | Inter | 16 | 600 |

## Buttons

- At least **56dp** tall (`kTapHeight`). Round buttons on Home are 72dp.
- **Icon + word on every button.** Use `FilledButton.icon`,
  `OutlinedButton.icon` or `TextButton.icon`. The test fails on a plain
  button unless the line above says `// icon-rule: <why>` (number pad
  keys, and Home round buttons that draw their icon inside).
- Filled maize = the one main action on a screen. Outlined leaf = other
  actions. Alert-dark outline = "Not well".
- Common icons: `check` save/continue/done, `arrow_forward` next,
  `refresh` start again, `close` cancel, `person_add_alt` add person.

## Wireframe fixes from ticket #11, and where they are in the app

| Wireframe fix | Built in |
|---|---|
| p1 First run shows terms + privacy consent (sign-in in Sprint 4) | `consent_screen.dart` (#26) |
| p3 My Flock: Layers, Kienyeji greyed "coming later" | `my_flock.dart` (#18) |
| p3 "Weigh birds" button feeding Avg weight | Not yet: ticket #28 |
| p3 Vaccine plan "Placeholder, vet to confirm" tag | `PlaceholderTag` in `batch_card.dart` |
| p10 County defaults to Nakuru | `data/counties.dart` |
| p10 Worker added by name (email invite Sprint 4) | `farm_setup_screen.dart` (#15) |
| p10 Death alert moved to New batch | `new_batch_screen.dart` (#16) |
| p11 Broilers only, price per kg by default, alert 3 (vet to set) | `data/batch_defaults.dart` (placeholders) |
| Morning step 3: deaths and sick count only | `morning_round_screen.dart` (#17) |
| "Not well" pauses the round, saves nothing about health | `_pause()` saves a paused round only |
| Style tokens written down | This page |

The canvas itself is Orem's: update it to match when you next open it.
