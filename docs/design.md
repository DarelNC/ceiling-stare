# Design

## The constraint

Bound by [`rules/design.md`](../../rules/design.md): **do not ship anything that
looks AI-generated**, in visuals or in copy. Read that file for the full banned
list and the copy tells (contrastive "X, not Y", marketing verbs, hollow
superlatives, hedge openers). The self-check before shipping UI work:

> Would this specific choice look identical on a random AI-generated SaaS
> landing page?

If yes, it isn't done.

### Flutter equivalents of the banned patterns

The library list is written for web landing pages. On a Flutter app the same
failures look like:

- A stock Material `ElevatedButton` on a plain `Scaffold` with no typographic or
  color identity.
- Default `Icons.*` from the Material set dropped in without a system around
  them.
- A static screen with no motion tied to state. The core screen shows a live
  quantity (caffeine still active) and should read as alive, not as a submitted
  form.
- A chart or list of default-styled widgets for history, with the data as
  decoration instead of the visual centerpiece.

## Current implementation: "New Cycle"

Shared with `caffeinated`. That project's `docs/rules.md`, section "Design
system: New Cycle", holds the full derivation and the adaptation calls already
made (palette choice, local fonts, how the centering rule was read). Not
repeated here.

**Rules of the system:** Oxblood ground, zero corner radius, hard zero-blur
offset shadows, signal-yellow as the single accent, flush-left layout. The one
centering exception is a single-element empty state.

**Type:**

| Face | Family key in code |
|---|---|
| Archivo Black: headlines, the big numbers, the wordmark | `Archivo Black` |
| DM Serif Display italic: the human line | `DM Serif Display Italic` |
| Space Grotesk: labels, captions, body, and small readouts | `Space Grotesk` |

**Palette, Oxblood** (values from `caffeinated/lib/main.dart`, declared in
`lib/ui/app_theme.dart`):

| Token | Value | Used for |
|---|---|---|
| `ground` | `#2A0F14` | page background |
| `mugInner` (was `groundDeep`) | `#140609` | inside of the mug |
| `ink` | `#F6EFE6` | primary text, borders |
| `mutedInk` | `#D8B6AD` | labels, secondary text |
| `dim` | `#8F6A62` | captions, scale ticks, disabled |
| `shadow` and `rule` (was `rust`) | `#8C2F1B` | every hard shadow, thin separators |
| `signal` | `#E9FF4F` | the liquid, press flash, focus underline |
| `alert` | `#FF5C1C` | liquid past the reference limit |
| `emberGlow` | `#6B1F18` | not declared yet; add when a screen uses it |

Type roles as built: Archivo Black for the big number, the today total, button
titles, the wordmark and the error headline. Space Grotesk for section labels,
captions and body, and for small readouts (mug scale marks, log-row times and
amounts, day totals, menu numerals), where `Tokens.readout` turns on tabular
figures so digits line up; Space Grotesk digits are proportional by default. DM
Serif italic for the one human line (the empty state). Three faces. Major Mono
Display was dropped on 2026-09-21.

**Flat secondary controls.** The when-chips, MENU and BACK have a border but no hard shadow;
the raised-with-shadow treatment is reserved for the primary action (drink
buttons, LOG IT). The Material time picker is themed to the identity in
`_pickerTheme` (`home_screen.dart`): hard ink borders, zero radius, signal
selection.

**Menu and history.** The menu is a bordered panel with a hard rust shadow,
numbered entries in Space Grotesk and labels in Archivo Black, dropped from the top
right over a dimmed ground. The history trend strip reuses the mug's semantics:
signal-yellow bars, alert orange past the 400 mg reference, the reference in a
left gutter in Space Grotesk. Day sections are separated by a 2 px ink rule under
each day header and 1 px rust rules between doses.

## Themes

The look above is now one of three, called **Oxblood**, and remains the default.
The others (Newsprint and Blueprint) come from reference posters and are chosen
from the menu. Palettes, background textures and the structural
switches for each are in [features/themes.md](features/themes.md); the values
live in `lib/ui/app_theme.dart`. Two rules for anyone touching UI:

- Never hard-code a colour. Read it from `context.cs`. The palette table above
  documents Oxblood only.
- Keep the roles: `signal` is the liquid and selected state, `alert` is past the
  limit, `ink` is text and borders. Themes change values, not meanings.

## Voice

The app talks like a dry friend who has seen your coffee habit and is not going
to pretend otherwise. Sarcastic and a little sassy, in short sentences, about the
habit and about the app itself. Every line that has a voice lives in
`lib/ui/copy.dart` so the whole voice can be read and reviewed in one place.
Plain control labels (MENU, BACK, UNDO, NOW, the time chips, drink names) stay
where they are used, because a button has to be understood at a glance.

Examples of the register: `STILL IN YOU`, `TAP TO CONFESS`, `THE DAMAGE`,
"Logged 95 mg. Judgment withheld.", "Removed 63 mg. It never happened.",
"Nothing logged. Either impressive or a lie."

Rules:

- The sass is aimed at the habit and the app. It never comments on health, never
  says how much is too much, never tells the user what to do. Going past the
  reference limit is a colour on the mug and nothing else. `copy_test.dart` fails
  if a line uses words like "should", "quit", "dangerous" or "too much".
- Lines that carry a fact keep it. The estimate note still says it is an estimate
  and names the half-life. The ballpark note still says the amounts are rough and
  points to Other. The range hint still states 1 to 1000. Tests check each.
- Errors stay plain. A data problem is not the place for a joke, so the
  unreadable-log message says what happened and that nothing was lost.
- Screen readers get plain labels. The spoken form of a control ("See the log",
  "30 minutes ago") does not carry the joke.
- The lines seen most often rotate. Every log raises a bar, so the tail of that
  line is picked from a few by how many doses were logged today, and back-to-back
  logs differ. The choice is deterministic, which keeps it testable.
- The rules in `docs/writing.md` apply: no em or en dashes, no exclamation marks,
  no contrastive tags, no marketing verbs. `copy_test.dart` checks dashes and
  exclamation marks on every line, every variant included.

Strongest objection: sarcasm ages badly in an app opened several times a day. The
first joke lands and the fiftieth is noise, and a label with attitude can cost a
second of thinking where a plain one costs none. What that changed: the jokes
went into captions, feedback and empty states rather than into controls, the
most frequent line rotates, and the two labels with attitude (`STILL IN YOU`,
`THE DAMAGE`) were kept short and checked on screen. If a line still reads as a
cost in use, plain it out, since each one is a single string in `copy.dart`.

## Why reuse this identity: the reuse check

`rules/design.md` says a device that worked on a previous project needs its own
reason to be reused, not inertia. This project copies the whole identity, so the
check is owed.

**Reasons that hold here:**

- **Oxblood ground.** The reason it was chosen for `caffeinated` (a red-brown
  that reads as espresso, where the alternatives read purple or blue) is a
  property of the *subject*, coffee and caffeine, and carries over unchanged.
  It isn't borrowed meaning.
- **Family identity.** Two apps from one author sharing a look is a deliberate
  choice, not accidental convergence on a template.

**Strongest objection:** "Family resemblance" can justify anything, and it is
exactly the kind of reasoning that hides inertia. The type roles in particular
were assigned for a screen-awake utility.

**Where the objection lands, and what it changes:**

- Major Mono Display in `caffeinated` served a live-running-state feel (ticker,
  labels). It did not carry over: here it was used only for readouts, and it was
  disliked anyway, so it was removed entirely (see Rejected / tried). The
  readouts are now Space Grotesk with tabular figures.
- **The mug-fill visual is reused, with its own reason, and kept.** In
  `caffeinated` the mug showed a countdown of screen-awake time. Here the liquid
  is caffeine *still active*: it rises when a drink is logged and drains as the
  estimate decays, full at the 400 mg reference limit, orange past it. That is a
  different quantity with a different direction of motion, and it reads
  correctly at a glance in the running app (checked on the iOS simulator at
  empty, 158 mg, and 478 mg). The reason is fit to the quantity, not familiarity.
- Recheck this whole section if any single device from the identity ends up
  dominating the UI.

## Rejected / tried

- **Major Mono Display.** First tried for section labels, and rejected at 11 px
  because its letterforms are hard to read; those became Space Grotesk bold caps
  with letter-spacing. It stayed for readouts and the wordmark until 2026-09-21,
  when it was removed altogether as a face the owner did not like. Its font file
  and licence text are deleted. The wordmark is Archivo Black; readouts are Space
  Grotesk with tabular figures. A slashed zero was tried on the readouts and
  dropped as another techy tell.
- **A scrim that blended into a solid.** The menu's dim layer first came out
  nearly opaque black because the colour was blended instead of made
  translucent. Fixed; caught by looking at the running app.
- **Picker cards as screenshots or hand-drawn mockups.** Rejected for real
  widgets rendered inside a nested theme scope, so a card can't drift from the
  app it previews.
- **Today's log on the home screen.** Built first, then moved to the history
  screen: with the chip row it sat under the fold, and the home screen was
  carrying too many features. Every log now raises an undo bar instead.
- **Reference mark behind the chart bars.** The "400" label was drawn under the
  bars and disappeared under an over-limit day; moved to a left gutter.
- **Chip labels "30 MIN AGO" etc.** Wrapped the row onto two lines at phone
  width; shortened to "−30 MIN" with the long form for screen readers.
- **Material's default snackbar shadow.** Soft blur shadow broke the hard-shadow
  rule; elevation set to 0 (flat ink bar, zero radius).
- **No alternative to the mug was built.** The brief was to try the mug first,
  and it worked, so nothing was compared. This is not a result that the mug beats
  other metaphors, only that it isn't broken. Revisit if it stops carrying the
  screen (for example once history charts share the page).

Iterate-live is possible on the iOS simulator; Android is still unverified. See
[stack.md](stack.md).
