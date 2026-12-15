# CLAUDE.md

This file provides guidance to Claude Code (claude.ai/code) when working with code in this repository.

## What this is

A Garmin Connect IQ **DataField** in Monkey C. It converts the activity's calories into "beers
earned", draws a vessel filling toward the next beer, pops up "Cheers!" for each whole beer, and
records the count as FIT developer fields that Garmin Connect charts. Since 1.2.0 the drink can
also be a soft drink; the code still says "beer" for the count. It's a free continuation of the
discontinued store app *Beers Earned Plus* by brewer_midwest (store id
`cb51f0b9-6836-4856-a4f0-4c18e61cf08c`). That app's source was never shared, so nothing here derives
from it. It's published free in the Connect IQ store (listing
`1bf68dd1-f096-4186-8b7d-24ba8c07c7cf`, live since 1.0.0 on 2026-10-15; the listing id is not the
manifest app id). Every release is an update of that app, so the app id, the signing key and the
FIT field ids must never change. See `STORE.md` for the upload steps.

`manifest.xml` targets 114 products (colour watches, Edge units and outdoor handhelds with ≥ 64 KB
for data fields), `minApiLevel` 3.2.0. The priority device is the fēnix 8X MIP/solar = `fenix8solar51mm`.
32 KB devices are excluded on purpose: the field uses about 24 of their 28 KB.

## Build / run / test

Tooling is the Connect IQ SDK plus the VS Code Monkey C extension; there's no npm or make. The SDK
`bin/` is at `%APPDATA%\Garmin\ConnectIQ\Sdks\connectiq-sdk-win-<version>\bin`. Several SDKs can
be installed side by side. `%APPDATA%\Garmin\ConnectIQ\current-sdk.cfg` names the active one,
currently 9.3.0. The developer key lives outside the repo at
`W:\Code\coding\ConnectIQDevKEy\developer_key`. Never commit it.

```sh
SDK=$(ls -d /c/Users/$USERNAME/AppData/Roaming/Garmin/ConnectIQ/Sdks/connectiq-sdk-win-9.3*/bin | tail -1)
KEY="W:/Code/coding/ConnectIQDevKEy/developer_key"
```

- **One device (Git Bash):**
  `"$SDK/monkeyc.bat" -f monkey.jungle -d fenix8solar51mm -o build/out.prg -y "$KEY" -w -l 3`
  `-l 3` is the strict type check. The code is clean at that level, so keep it that way.
- **All devices / store package:**
  `"$SDK/monkeyc.bat" -e -r -f monkey.jungle -o bin/BeersEarned.iq -y "$KEY" -w -l 3`
  This runs 168 builds in about 2.5 minutes with SDK 9.3. That's far faster than a loop of `-d`
  builds, which pay JVM start-up each time. The only warnings are launcher-icon scaling, which is
  harmless for an SVG.
  The `.iq` is a 7z archive. To check what you're about to upload, run
  `7z e -so bin/BeersEarned.iq manifest.xml`. The app id appears without dashes; it must be
  `f1c3eaf0…`, not the beta id. The output also lists the part numbers and languages.
- **Unit tests:** `tests/` is on the normal `sourcePath`; the compiler strips its `(:test)` code
  unless `--unit-test` is set.
  `"$SDK/monkeyc.bat" -f monkey.jungle -d fenix8solar51mm -o build/test.prg -y "$KEY" -w -l 3 --unit-test`
  Start the simulator (`connectiq.bat`), then run
  `MSYS_NO_PATHCONV=1 "$SDK/monkeydo.bat" build/test.prg fenix8solar51mm /t`.
  Without `MSYS_NO_PATHCONV`, Git Bash rewrites `/t` into a path. To run only some tests, name
  their functions after `/t`, e.g. `... /t testFitText testMilestoneAlerts`.
- **Simulator:** `monkeydo.bat <prg> <deviceId>`. Useful menus:
  - *Simulation > Activity Data > Start* feeds calories.
  - *Data Fields > Layout* switches between 1 and 8 fields, with real obscurity flags.
  - *Data Fields > Background Color* toggles black and white.
  - *Settings > Trigger App Settings* opens the on-device settings menu.
  - *File > Reset All App Data* clears stored properties. The simulator keeps them across
    reinstalls, so a changed default won't show until you clear them.

`bin/` and `build/` are generated output and git-ignored (so is anything key-like, see
`.gitignore`). The store upload `bin/BeersEarned.iq` therefore never lands in the repo.

**Adding devices.** SDK Manager downloads the device definitions to
`%APPDATA%\Garmin\ConnectIQ\Devices\<id>\compiler.json`. A device is eligible when all of these hold:
- the `appTypes` entry for `datafield` has a `memoryLimit` of at least 65536
- the highest `partNumbers[].connectIQVersion` is at least 3.2.0
- `bitsPerPixel` is greater than 1

A device whose `simulator.json` has a `watchdogCount` below 240000 also gets a line
`<id>.excludeAnnotations = highWatchdog` in `monkey.jungle`, like `fr255` (see Constraints).

Diff the eligible ids against `<iq:products>`, keep the list sorted, and update the counts here
and in `README.md`.

## Architecture

- `BeersEarnedApp.mc`: entry point. `getSettingsView()` returns the on-device menu, and
  `onSettingsChanged()` forwards to `view.reloadSettings()`.
- `BeersEarnedView.mc` (`DataField`): `compute()` runs once a second and does
  `raw = calories / caloriesPerBeer`. It writes four FIT fields and detects
  whole-beer crossings in `_checkMilestone()`. The first sample only sets the baseline, and a
  settings change re-baselines. Those crossings call `_celebrate()`: a `DataFieldAlert` pop-up,
  vibration and tone.
  - `compute()`'s return value is **ignored** for a full `DataField`. Only the FIT fields get recorded.
  - `onTimerLap()` and `onWorkoutStepComplete()` start the lap count (`lap_beers`) from the
    current calories. `onTimerReset()` (activity saved or discarded) zeroes everything, so the
    next activity starts at zero.
  - `onUpdate()` builds a `BeerScene` and hands it to `BeerPainter`: `drawField()`, then
    `drawTally()`. On round screens it also sets the painter's `slackX`/`slackY`, how far the
    slot may lie from its guessed place (see below).
  - `onShow()` reloads settings, because the on-device menu may run in a separate app instance.
- `BeerRenderer.mc`: holds two classes and a module.
  - `BeerScene` is the per-frame state.
  - `BeerPainter` does the layout and drawing.
  - The `BeerRenderer` module holds colours, glass profiles and font picking.
  - There are three layouts: a big vessel with the count inside, a vessel beside the count for
    wide slots, and the count alone for tiny slots. On round screens the view turns
    `getObscurityFlags()` into the slot's position, and the painter shrinks and slides content
    until it fits inside the bezel circle.
  - The mug is a rounded rectangle plus a handle ellipse. The other glasses and bottles are
    half-width profiles filled with `fillPolygon`. Cola gets a red band and Spezi a label of
    coloured waves, drawn over the contents.
  - The tally (since 1.6.0) shows the whole drinks (`BeerScene.done`) as small full vessels
    beside the content, at most `MAX_TALLY` and then a "+". `_fitTally()` tries the strip
    above, right of, below and left of the content, each after sliding the content away as far
    as the slot and the bezel allow, and keeps the largest items. Small vessels always beat
    dots. Top and right win ties. The item size is scored ×0.9 for left and bottom and ×1.25 for
    the side used so far, so the vessel doesn't hop sideways as drinks add up. Below 16 px (or
    10 px wide) the items become dots,
    and with no room at all the tally stays hidden. Rows above the content stack up from it; on
    round screens rows beside it line up with it.
  - The view keeps its `BeerPainter` between frames (`begin()` starts the next one). It lays out
    again only when the slot, the slack, the drink's vessel, the count's text or the number of
    tally places changes; otherwise it draws from the stored layout.
  - Where a slot touches neither bezel edge of an axis, the view only guesses its place there
    (centred). In grids like the fēnix 8-field layout it really sits one slot higher or lower,
    so the tally keeps `slack` (the slot's size + 2) clear of the bezel. The main layout
    doesn't use the slack.
- `BeerSettings.mc`: property keys, enum values, the per-drink tables, `migrate()` and a
  validated `Config` snapshot.
- `BeerSettingsMenu.mc`: the on-device `Menu2` and the drink list it pushes, in `drinkOrder()`.
  Background and counting cycle on selection. `choiceLabels()` maps list values to their
  string ids.
- `BeerKeypad.mc`: the number pad for the calories, for touch screens and button devices.
- `BeerAlertView.mc`: the "Cheers!" `DataFieldAlert`.
- `BeerMath.mc`: rounding, count text, fill level, the recorded drink name and cutting text to
  whole UTF-8 characters. These are pure functions and unit-tested.
- `tests/BeersEarnedTests.mc`: `(:test)` functions plus two helper classes.
  - `RecordingView` overrides the protected `_createFitFields()`, because `createField` fails
    outside an activity. It also overrides `_celebrate()`.
  - `TestKit` holds the helpers. They live in a class because any `(:test)` *function* is run as
    a test.

### Constraints that bite

- **Tiny call stack.** A data field overflows at roughly 8 frames deep, or with about 10
  parameters. That's why `BeerPainter` keeps geometry in members and its `_fit*` methods only
  measure. `drawField` then draws at shallow depth. `drawTally()` is a separate call from
  `onUpdate()` so its small vessels sit no deeper than the big one. Keep new drawing code
  flat, and test any change in the simulator, because the compiler won't catch this.
- **Watchdog.** One callback may run only so much code: 240 000 on most watches, 120 000 on
  the FR255/255S, 2 500 000 on Edge units (`watchdogCount` in the device's
  `simulator.json`). Measured with 1.6.0 on the FR255: 14 full cola bottles (the costliest
  vessel) trip it. So `MAX_TALLY` is 10, but 5 on the devices `monkey.jungle` lists with
  `excludeAnnotations = highWatchdog`, which picks the `(:lowWatchdog)` constant. Any new
  device with a `watchdogCount` below 240000 goes on that list. `_polygon()` takes the
  knots' widths directly and only interpolates the two ends; a full vessel skips the
  interior fill its contents cover anyway; the layout is kept between frames. A tripped
  field freezes the simulator's display until it's restarted.
- **Memory.** Peak RAM on the FR645M, the smallest target: about 37 of 60.5 KB with 1.6.0 and a
  full tally (31.5 KB with 1.5.0); 27 of 124.5 KB on the fēnix 8 Solar 51mm with 1.5.0
  (simulator, *File > View Memory*, release builds). Module-level
  constant arrays stay on the heap for the whole run, so arrays needed only briefly are built in
  functions (`drinkOrder()`, the old presets in `migrate()`). `System.getDeviceSettings()` builds
  a whole object per call, so the view reads the screen size once.
- **Colours** are palette-exact (components 00/55/AA/FF) so 64-colour MIP screens don't dither.
- **FIT fields** `beers` (record), `total_beers` (session), `lap_beers` (lap) and `drink`
  (session, text, since 1.3.0), ids 0 to 3, are labelled by
  `resources/fitcontributions/fitcontributions.xml`. Never renumber or retype them after
  release. Garmin Connect only shows them for store installs. Its labels are fixed per field id
  and language, so they can't follow the drink; that's what `drink` is for. It holds the
  drink's settings label without a vessel in parentheses (since 1.5.0), or the user's custom
  name, in a field of `DRINK_NAME_BYTES` (24) bytes including the terminator.
  `BeerMath.fitText()` cuts the custom name to fit; keep the name part of every translated
  label at 23 bytes of UTF-8 or less.
- **Checking FIT output:** in the simulator's *Activity Data* window press *Start*, *Stop*,
  *Save*. The file appears in `%TEMP%\com.garmin.connectiq\GARMIN\Activities\`.
- **App id** in `manifest.xml` is the permanent store identity. `STORE.md` has a separate beta id.

### Settings

Each setting lives in four places that must stay in sync:

- `resources/properties.xml`: the default value.
- `resources/settings.xml`: the phone UI.
- `BeerSettings.mc`: the key constant plus `Config.load()` with validation.
- `BeerSettingsMenu.mc`: the on-device item.

The custom name (`useCustomName`, `customName`) is the exception: it's phone only, because a
data field gets no text input on the watch.

A drink additionally needs an entry in `DRINK_SHAPES`, `DRINK_CALORIES`, `BEER_COLORS`,
`HIGHLIGHT_COLORS`, `drinkOrder()`, `choiceLabels()` and `settings.xml` (`testDrinkTables`
checks the sizes). Its preset also goes into `README.md` and `STORE.md` (with the size it
assumes). The phone's drink list uses its own labels, `Drink<Name>Kcal` ("Beer (mug) – 210
kcal"), in every language and in `testPhoneLabelsNamePresets`; that test checks them
against `DRINK_CALORIES` in the simulator's language.

It also needs `@Strings` labels in `resources/strings/strings.xml` and in every translation,
`resources-<lang>/strings/strings.xml` (deu, fre, spa, ita, dut, ces, pol, por). Since 1.5.0
a drink label is only the drink's name, without size or calories (only the phone list adds
the kcal, since 1.5.1). Two vessels of one drink add
the vessel in parentheses, "Beer (mug)" and "Beer (bottle)", and record the same name. A new
language also goes into the manifest's `<iq:languages>`. The alert only knows singular and
plural (`BeerLabel` for exactly 1, otherwise `BeersLabel`; `SodaLabel` / `SodasLabel` for soft
drinks, see `isSoft()`). Czech and Polish therefore use their 2–4 form ("Piva", "Piwa") as the
plural. Translated store texts live in `STORE.md`. Background and counting values run in
display order ("automatic" first), because the on-device menu cycles them in value order.
Drinks show in the order of `drinkOrder()`, and `settings.xml` lists them the same way, so a new
drink takes the next free value. Once released, never renumber them.

| Key | Type | Values (default) |
|---|---|---|
| `drink` | number | 0 Mug (0), 1 Pils, 2 Wheat, 3 Bottle, 4 Stout, 5 Cola, 6 Spezi, 7 Herbal soda, 8 Alcohol-free wheat, 9 Dark lager (mug) |
| `useCustomCalories` | boolean | false; "Custom kcal" in the UI |
| `caloriesPerBeer` | float | 10–5000 (210); "kcal per unit", counts only with `useCustomCalories` |
| `useCustomName` | boolean | false; phone only |
| `customName` | string | up to 23 characters (empty); phone only, recorded only with `useCustomName` |
| `background` | number | 0 Auto (0), 1 Black, 2 White |
| `roundingMode` | number | 0 Down, 1 Nearest, 2 Up, 3 One decimal (3) |
| `showTally` | boolean | true; whole drinks as small vessels beside the big one |
| `alertPopup` / `alertVibrate` / `alertTone` | boolean | true / false / false |
| `beerStyle`, `glassShape` | number | pre-1.2.0, not settable; `upgradedDrink()` reads them once |

On the phone, `caloriesPerBeer` and `customName` sit in groups that `enableIfTrue` greys out
until their check box is on. The phone can't show the current drink's preset in the field, so
the drink list names each preset; the watch's drink list shows it as a sub-label.

Without `useCustomCalories` the drink's preset counts, so a drink change never writes the
calories. `BeerSettings.migrate()` moves older settings once and then marks the layout in
`Application.Storage` (`layout`). Before 1.5.0 a drink change copied the preset into
`caloriesPerBeer`, so calories that match no former preset (`OLD_CALORIES`, 150, or a pending
drink change seen in `seenDrink` / `seenCalories`) were typed by hand and turn
`useCustomCalories` on. It deletes the two 1.2–1.4 storage keys, and on an update from 1.1 it
also picks the drink. Call it before the first `Config`: the view and the menu do it in
`initialize()`. It isn't inside `load()` because of the tiny call stack.

**Brands.** No logos, brand lettering or copied label artwork. "Spezi" (a registered trademark)
is the one brand name in the app and the store texts, chosen by the author. Cola and Spezi
only hint at the originals.

## Other docs

- `README.md`: features, settings and the device list, for users and contributors.
- `STORE.md`: the publishing and update steps, plus the listing texts in all nine languages.
- `store/descriptions/`: the same listing texts as plain text, ready to paste
  (`description_<lang>.txt`, `whatsnew_<lang>.txt`). Update them together with `STORE.md`. The
  store listing uses only en and de for now, so the other seven files may lag behind.
- `SIDELOAD.md`: USB install.
- `store/`: the store icon, hero image and screenshots. Screenshots are simulator captures of
  the display (454×454, round, from a scratch app that calls `BeerPainter`).
- `requirements.md`: an old wish list. Still not built from it: daily totals, streaks and a can
  shape. Its file names don't match the code.
