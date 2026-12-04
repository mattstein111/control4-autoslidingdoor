# Changelog

## v2.3.0 — 2026-12-04

**First stable release since v2.0.1.** Ready for general use, with limited testing: it runs on one installation (EA-5, OS 3.4.x, one sliding door) and is backed by a 101-case offline test suite. Other controllers, OS versions and door hardware are untested. Please [open an issue](https://github.com/mattstein111/control4-autoslidingdoor/issues) if something misbehaves.

If you are coming from **v2.0.1**, install this one by hand in Composer Pro (v2.0.1 has no updater). It brings:

- **Auto Update** ([#5](https://github.com/mattstein111/control4-autoslidingdoor/issues/5)): the driver can install new releases of itself from GitHub Releases. **Off by default**; set `Auto Update` to Release or Beta to turn it on. An update restarts the driver, so the door returns to Off.
- **`Tile Tap Action`** ([#10](https://github.com/mattstein111/control4-autoslidingdoor/issues/10)): choose whether a tap on the Navigator tile opens the door once (default, as before) or steps the mode Off → Auto → Hold → Off.
- **Keypad button connections fixed** ([#8](https://github.com/mattstein111/control4-autoslidingdoor/issues/8)): buttons bound to the `Off`, `Hold` and `Auto` connections now set that mode. Before, all four connections opened the door. Covered by the offline tests; **not yet confirmed on a physical keypad**.
- **`MODE` and `DOOR_STATE` are real Director variables** ([#3](https://github.com/mattstein111/control4-autoslidingdoor/issues/3)).
- **Device history shows in the Control4 app** ([#4](https://github.com/mattstein111/control4-autoslidingdoor/issues/4)).
- **Documentation rewritten for dealers** ([#9](https://github.com/mattstein111/control4-autoslidingdoor/issues/9)): the README and the Documentation tab are an install guide with a commissioning test, checked against Composer Pro.

Changes you may notice when updating from v2.0.1:

- History is recorded under **`Locks & Sensors` / `Sliding Door`** (was `Motorization` / `Sliding Door`), and the entries are renamed: `Mode Changed to Off/Hold/Auto`, `Door Opened`, `Door Closed`, `Door Still Open` (now severity Warning). Anything that filters history by the old names needs updating. Programming events are unchanged.
- New properties: `Tile Tap Action`, `Auto Update`, `Latest Available Version`, `Update Download URL`, `Last Update Check`. New actions: **Check for Updates Now**, **Install Latest Release (Force)**.
- After an automatic update that adds a property, quit and reopen Composer Pro to see it.

Known issue:

- [#6](https://github.com/mattstein111/control4-autoslidingdoor/issues/6): seen once. After a self-update the driver read `Auto Update` as Off, so automatic checks stopped. This release adds a safeguard (below), which first takes effect on the update *after* this one. After an update, check `Auto Update` still shows your channel.

Since `v2.2.1-beta.1` (documentation cleanup and small fixes):

- Docs checked against Composer Pro ([#9](https://github.com/mattstein111/control4-autoslidingdoor/issues/9)): programming commands are now given by the names Composer lists them under (`OPEN_DEFAULT`, `SET_MODE_AUTO`, …), conditions as `Mode =` and `Door State =`, and the install steps no longer explain how to add a driver.
- Troubleshooting: a property added by an automatic update does not show until Composer Pro is quit and reopened (seen with `Tile Tap Action` after the update to v2.2.1-beta.1).
- **Auto Update no longer switches itself off after a self-update** ([#6](https://github.com/mattstein111/control4-autoslidingdoor/issues/6)). Seen once on a controller: the driver read the property as Off after it updated itself, so automatic updates stopped. (A second apparent case turned out to be Composer Pro showing a stale value.) The driver now saves the channel just before it installs and restores it on the first start afterwards. The old version does the saving, so the protection starts with the update *after* the first version that carries this. Covered by four offline tests; not yet confirmed on a controller.
- `Driver Version` moved to the bottom of the Properties tab, directly above `Auto Update`, so the version and the update settings are read together ([#11](https://github.com/mattstein111/control4-autoslidingdoor/issues/11)). Display order only; no setting changes.
- Driver `<version>` 11 → 12.

## v2.2.1-beta.1 — 2026-12-04

Prerelease, for the **Beta** update channel. Changes since `v2.2.0`.

- **Fixed: keypad button connections** ([#8](https://github.com/mattstein111/control4-autoslidingdoor/issues/8)). Buttons bound to the driver's `Off`, `Hold` and `Auto` connections now set that mode. Before, all four button connections opened the door.
- **New property `Tile Tap Action`** ([#10](https://github.com/mattstein111/control4-autoslidingdoor/issues/10)): choose what a tap on the Navigator tile does. `Open Door` (default, as before) opens once; `Cycle Mode` steps the mode Off → Auto → Hold → Off.
- **Documentation rewritten for dealers** ([#9](https://github.com/mattstein111/control4-autoslidingdoor/issues/9)). The README and the Documentation tab in Composer are now an install guide: what the door operator must provide, connections, a commissioning test, what to tell the customer, programming, troubleshooting. Both state plainly that the door returns to Off whenever the driver restarts. Developer material moved to `CONTRIBUTING.md`.
- Offline test suite is now 97 cases.
- Driver `<version>` 10 → 11.

## v2.2.0 — 2026-12-03 (withdrawn)

> This release was published for a few hours and then withdrawn; its GitHub release and tag are deleted. A controller that installed it reports `2.2.0` and will update to any later version. The next stable release is `v2.3.0`.

**First stable release since v2.0.1.** Ready for general use, with limited testing: every feature below was checked on one installation (EA-5, OS 3.4.x, one sliding door), backed by an 83-case offline test suite. Other controllers, OS versions and door hardware are untested. Please [open an issue](https://github.com/mattstein111/control4-autoslidingdoor/issues) if something misbehaves.

No functional changes from `v2.2.0-beta.2`. If you are coming from **v2.0.1**, this release brings everything from v2.1.0, v2.1.1 and the v2.2.0 betas (details in the entries below):

- **Auto Update** ([#5](https://github.com/mattstein111/control4-autoslidingdoor/issues/5)): the driver can install new releases of itself from GitHub Releases. It is **Off by default**; set the `Auto Update` property to Release or Beta to turn it on. v2.0.1 has no updater, so this one install is still done by hand in Composer.
- **`MODE` and `DOOR_STATE` are real Director variables** ([#3](https://github.com/mattstein111/control4-autoslidingdoor/issues/3)). They were documented before but never created.
- **Device history shows in the Control4 app** ([#4](https://github.com/mattstein111/control4-autoslidingdoor/issues/4)).

Changes you may notice when updating from v2.0.1:

- History is recorded under **`Locks & Sensors` / `Sliding Door`** (was `Motorization` / `Sliding Door`), and the entries are renamed: `Mode Changed to Off/Hold/Auto`, `Door Opened`, `Door Closed`, `Door Still Open` (now severity Warning). Anything that filters history by the old names needs updating. Programming events are unchanged.
- New properties: `Auto Update`, `Latest Available Version`, `Update Download URL`, `Last Update Check`. New actions: **Check for Updates Now**, **Install Latest Release (Force)**.

Known issue:

- [#6](https://github.com/mattstein111/control4-autoslidingdoor/issues/6): seen once. When `Auto Update` was changed and an update installed seconds later, the reloaded driver read the setting as Off while Composer still showed Beta, so automatic checks stopped. If `Last Update Check` stops advancing, set `Auto Update` to Off and back to your channel.

Also in this release:

- Documentation tab now opens with a link to the GitHub repository.
- Driver `<version>` 9 → 10.

## v2.2.0-beta.2 — 2026-10-15

- Version-only bump: release **N+1** for the on-hardware auto-update smoke test ([#5](https://github.com/mattstein111/control4-autoslidingdoor/issues/5)). Install `v2.2.0-beta.1` from its release asset, set `Auto Update` = Beta, and the driver should update itself to this release. No functional changes.
- Driver `<version>` 8 → 9.

## v2.2.0-beta.1 — 2026-10-15

- **New [#5](https://github.com/mattstein111/control4-autoslidingdoor/issues/5): self-installing auto-update from GitHub Releases.** Install once through Composer; new releases then install themselves in place, keeping bindings, properties and programming. Ported from control4-frigate's updater (single-driver variant) with the frigate #33 improvements.
  - `Auto Update` property: **Off** (default) / Release / Beta. Checks at startup, on change and every 24 hours.
  - Actions: **Check for Updates Now** (report-only while Off) and **Install Latest Release (Force)**.
  - Read-only status: `Latest Available Version`, `Update Download URL`, `Last Update Check` (time and outcome).
  - Safety: complete-file check before writing (ZIP signature, end-of-archive record, size matches GitHub's), no reload if the write fails, 5-minute anti-loop guard on every automatic path, one install at a time, never downgrades (Force included), persistence and SOAP faults contained.
  - Picks the channel's **highest** version, not GitHub's newest-by-date. Version comparison handles any number of parts (`0.9.1.9 > 0.9.1.8`), numeric prerelease segments (`beta.10 > beta.9`), `V`/case, and ignores `+build`.
  - Release walker fixes a frigate bug where the release after a rejected one (draft / wrong channel) was skipped.
- **New release pipeline** `.github/workflows/release.yml`: pushing `v*` checks the tag equals `DRIVER_VERSION`, runs the test suite, builds, and attaches `autoslidingdoor.c4z`. Any tag with a `-` becomes a prerelease.
- `build.sh` / `tests/run_tests.sh` find `luac5.1` / `lua5.1` where plain `luac` / `lua` aren't installed (Ubuntu CI).
- README: Auto Update section, the release checklist, an on-hardware smoke-test procedure, and a corrected Versioning section (`<version>` is +1 per release, not `git rev-list --count`). The release badge now tracks the latest release automatically.
- Tests: new `tests/test_autoupdate.lua` (49 cases; 83 total). Every hardening rule is pinned by a test that fails when the rule is removed (mutation-checked).
- Driver `<version>` 7 → 8.

## v2.1.1 — 2026-10-15

- **Fix [#4](https://github.com/mattstein111/control4-autoslidingdoor/issues/4): device history now shows in the Control4 app.** The driver never called `C4:RegisterEvents`, and Navigator only renders history whose (category, subcategory, type) is registered. It also recorded with a five-argument `C4:RecordHistory` (a description string as the fifth argument), which isn't the proven form. Now:
  - every type is registered at startup against the proxy device;
  - every record uses the four-argument form through one `recordHistory()` helper, and a `nil` UUID (not stored) is always logged;
  - category/subcategory changed `Motorization` / `Sliding Door` → **`Locks & Sensors` / `Sliding Door`** (the category Control4's stock relay door drivers use; their subcategories are e.g. `Door (Relay)`);
  - types are now self-describing, since `eventType` is the text the app shows: `Mode Changed to Off/Hold/Auto`, `Door Opened`, `Door Closed`, and `Door Still Open` (now severity **Warning**). Previously: `Off`/`Hold`/`Auto`/`Open`/`Closed`/`Still Open`.
- History and registration calls are `pcall`-guarded, so a history fault can't abort a mode or door-state handler.
- Test suite: the mock now fails any non-four-argument `RecordHistory` and any unregistered history tuple. New `tests/test_history.lua` (13 cases; 34 total).
- Driver `<version>` 6 → 7.

## v2.1.0 — 2026-10-15

- **Fix [#3](https://github.com/mattstein111/control4-autoslidingdoor/issues/3): `MODE` and `DOOR_STATE` are now real Director variables.** They have been documented since v1, but the driver only ever called `C4:SetVariable` and never `C4:AddVariable`, so every write was a silent no-op and the variables never appeared in Composer. They're now created in `OnDriverInit` as read-only `STRING` variables, seeded on every init, and kept in step with the `Mode` / `Door State` properties. Other drivers can now watch the mode (unblocks [control4-mqttmirror #1](https://github.com/mattstein111/control4-mqttmirror/issues/1)).
- Variable writes go through a `pcall`-guarded `setVar()`, so a variable fault can no longer abort the tile-icon / keypad-LED update behind it.
- New offline test suite: `./tests/run_tests.sh` runs the real `driver.lua` against a mock Control4 environment under LuaJIT (Lua 5.1) and stock Lua. See README → Testing.
- Driver `<version>` 5 → 6.

## v2.0.1 — 2026-05-27

- **Fix [#1](https://github.com/mattstein111/control4-autoslidingdoor/issues/1):** driver was inert after install when bindings already existed. `OnBindingChanged` is not re-fired for pre-existing bindings when Composer reloads a driver; the driver now queries `C4:GetBoundProviderBinding` in `OnDriverLateInit` to seed binding state, then pushes desired relay outputs and queries sensor state.

## v2 — 2026-05-26

- **New: built-in gesture decoder.** Two new Actions (`On Button Pressed`, `On Button Released`) let a physical button drive the door without any custom timer/variable programming. Internal state machine maps:
  - Single press → Open Door (if Off) / Set Mode to Off (if Hold or Auto)
  - Double press → Set Mode to Auto
  - Long press → Set Mode to Hold
- New properties: `Long Press Threshold (ms)` (default 1000) and `Double Click Window (ms)` (default 400) to tune the decoder.
- All v1 granular actions remain available for voice / scenes / advanced programming.

## v1 — 2026-05-26

Initial release.

- Three-mode experience button (Off / Hold / Auto) for motion-sensor-enabled sliding doors.
- Granular Actions: Open Door, Open Door for N Seconds, Set Mode to Off / Hold / Auto, Cancel Pending Open.
- Events: Mode Changed to Off/Hold/Auto, Door Opened, Door Closed, Still Open.
- Conditions: Mode is X, Door State is X.
- Variables: MODE, DOOR_STATE.
- Configurable Default Open Duration, Hold Duration (auto-release), Still Open watchdog, contact debounce, per-mode keypad LED colors.
- Per-mode Navigator tile icons (gray Off / amber Hold / green Auto).
- Inversion support for both relays and the door contact.
- Compatible with Control4 OS 2.9.0+.
