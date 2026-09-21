# Core screen

Backlog item 3. Status: **built** (2026-09-20), verified on the iOS simulator.
Code in `lib/ui/`, `lib/domain/today.dart`, `lib/domain/presets.dart`.

## What it does

The home screen. Top: a mug whose liquid is the caffeine still active, with the
number beside it and a caption saying it's an estimate. Then today's total and
drink count. Then six buttons: five presets and Other. Tapping a preset logs it
at the current time in one tap. Other opens a sheet for a whole-mg entry
(1 to 1000). Every log raises a bar with UNDO. A MENU button in the header and a
THE DAMAGE link (it was `SEE LOG` before the copy pass) on the today line lead to [history.md](history.md), where the log
itself lives. The estimate refreshes every 30 seconds and on returning to the
foreground.

## Decisions

### Presets ship (decided with the user, 2026-09-20), values verified 2026-09-21

"Few taps to log" is the core requirement, and number-entry-only fails it. Five
presets, bundled in `lib/domain/presets.dart`, never fetched:

| Preset | mg | Serving |
|---|---|---|
| Espresso | 63 | 30 ml shot |
| Coffee | 96 | 240 ml |
| Black tea | 48 | 240 ml |
| Green tea | 29 | 240 ml |
| Energy drink | 80 | 250 ml can |

**Verified on 2026-09-21 against two independent sources.** The first version of
these numbers was recalled from memory. Checking them changed three by 1 mg
(coffee 95 to 96, black tea 47 to 48, green tea 28 to 29) and gave the espresso a
real volume (it said "1 shot", which is not a size).

| Preset | USDA FoodData Central (per 100 g, times the serving) | Mayo Clinic table | Other |
|---|---|---|---|
| Coffee | 40 mg, so 96 for 240 g | 96 per 8 fl oz | FDA: 113 to 247 per 12 fl oz of regular brewed |
| Espresso | 212 mg, so 63.6 for 30 g (63 for the 29.6 g USDA shot) | 63 per 1 fl oz | |
| Black tea | 20 mg, so 48 | 48 per 8 fl oz | FDA: 71 per 12 fl oz, about 48 for 240 ml |
| Green tea | 12 mg, so 28.8 | 29 per 8 fl oz | FDA: 37 per 12 fl oz, about 25 for 240 ml |
| Energy drink | n/a | 79 per 8 fl oz | Red Bull, 250 ml (8.4 fl oz) can: 80 |

Sources:
- USDA FoodData Central, SR Legacy records 171890 (coffee, brewed), 171891
  (espresso, restaurant-prepared), 173227 (black tea, brewed) and 171917 (green
  tea, brewed, regular), read from the FoodData Central API on 2026-09-21.
  Portions from the same records: 1 fl oz is 29.6 g, 8 fl oz is 237 g.
- Mayo Clinic, "Caffeine content for coffee, tea, soda and more". Mayo's own page
  refused an automated fetch (HTTP 403), so the figures were read from a
  syndicated copy of the same article on hancockhealth.org
  (attributed to Mayo Foundation, no review date shown).
- FDA, "Spilling the Beans: How Much Caffeine Is Too Much?", page dated
  2024-08-28: green tea 37 mg, black tea 71 mg, regular brewed coffee 113 to 247
  mg, energy drinks 41 to 246 mg, all per 12 fl oz.
- Red Bull US, "How much caffeine is in a can of Red Bull Energy Drink?": 80 mg
  for 8.4 fl oz, 114 mg for 12 fl oz.

What "verified" means and does not mean. Two independent sources agree on each
number to within a milligram, and every number sits inside the FDA's published
range, so these are honest averages. They are still averages. The FDA's own
range for regular brewed coffee is more than 2 to 1, and brand, bean, brew time
and cup size move a real cup a long way. The screen says so ("Ballpark numbers.
Your cup is whatever size it is. Use Other for the real one."), and that caption
stays. Green tea is the weakest fit: the FDA figure works out to about 25 mg for
240 ml against 29 here, a spread that is normal for tea. Mayo's energy drink
figure is a generic 8 fl oz, while the preset is a specific brand's can, which is
why it follows Red Bull's own page.

`test/domain/presets_test.dart` encodes the USDA per-100 g figures, the Mayo
table, the Red Bull can and the FDA ranges, so a preset value cannot change
without the evidence changing too.

A preset is a template. Logging one copies `mg` into a plain `Dose`, so editing
the list never rewrites history ([dose-model.md](dose-model.md)). Existing logged
doses keep the amount they were logged with.

### The mug is reused, with its own reason

Full reasoning in [../design.md](../design.md). Liquid height is
`activeMg / 400`, clamped; past 400 it stays full and turns the alert colour.

### 400 mg is the mug's full scale, not advice

`referenceLimitMg = 400` is the commonly cited daily ceiling for healthy adults.
It is used only as the full-scale mark. Using an *active* amount against a
*daily intake* figure is a heuristic, not an identity: active caffeine above 400
mg implies more than 400 mg was taken in the last day or so, so the two rarely
disagree in a way that matters.

### Other: whole mg, 1 to 1000

Above 1000 is almost certainly a typo, and one wrong number skews every later
readout. Logged as `DoseSource.custom`.

### Removal is immediate with undo, not confirm-first (now on the history screen)

A confirm dialog on every removal punishes the common case. Undo (4 seconds)
re-adds the identical dose, same id and time.

### Unreadable data pauses the screen

If the stored log can't be parsed, the screen shows the error and offers no
logging. Consistent with [dose-model.md](dose-model.md): a parse failure must
never look like an empty log, or the next tap would overwrite the user's history.

### Refresh on resume, not only on a timer

Timers don't run while the app is suspended. After hours in the background,
"now" (and which day counts as "today") would be stale until the next 30-second
tick, so the screen also reloads on the resumed lifecycle event. This has a test
that fails without the fix.

## Adversarial pass

**Strongest objection:** the screen presents precise-looking numbers (`478`)
built from typical preset values and a population-average half-life, and the
orange mug past 400 can read as a verdict on the user. Precision the model
doesn't have is the failure mode, and a shaming UI would be its own problem.

**What it changes:** three things. The estimate caption sits next to the number
rather than in a footnote. The preset caption says the amounts are typical. And
the alert state is a colour change on a reference mark, with no message, warning
copy or advice attached. If that ever gets copy ("you've had too much"), that is
a product decision under [../product.md](../product.md), not a UI detail.

## Known limits (deliberate, not bugs)

- **Backdating is a separate feature**, see [backdating.md](backdating.md).
- **The log row shows the source, not the drink.** An espresso reads "Coffee"
  because `Dose` stores only the source. A name field is a model change,
  decided when that's wanted; the history view shows the source too.
- **iOS only verified.** Android has never been run.

## Tests

`test/ui/home_screen_test.dart` (boot, one-tap logging, remove and undo, Other's
bounds, yesterday's dose decaying into the readout without appearing in today's
log, unreadable data, resume refresh across a 5-hour gap and midnight),
`test/ui/mug_test.dart` (empty, half, full, over-limit colour),
`test/domain/today_test.dart` (local-day boundaries, ordering, presets sane).
