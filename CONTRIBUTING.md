# Contributing and internals

Developer notes for the Auto Sliding Door driver. Dealers and installers: everything you need is in the [README](README.md) and in the driver's Documentation tab in Composer.

## How it works

### Data flow

```mermaid
flowchart LR
    Btn["Physical button<br/>(any in the house)"] -->|On Button<br/>Pressed/Released| GD[Gesture Decoder]
    GD -->|short / double / long| SM[SetMode]
    GD -->|short from Off| OFN[Open-for-N timer]
    Voice["Voice / scenes /<br/>programming"] --> SM
    Voice --> OFN
    Tile[Navigator tile tap] --> OFN
    CB["Custom Buttons<br/>(in-app)"] --> SM

    SM --> Mode[(MODE variable)]
    OFN --> Recalc[Relay recompute]
    Mode --> Recalc
    Recalc -->|closed if Hold OR<br/>timer running| OR[(Open Door Relay)]
    Recalc -->|closed iff Mode=Auto| AR[(Arm Motion Relay)]

    Mode --> Nav[Navigator tile icon]
    Mode --> LEDs[Keypad LEDs]
    Mode --> Events["Mode Changed<br/>events fire"]

    Sensor[(Door Contact Sensor)] --> Debounce[Debounce] --> DS[(DOOR_STATE)]
    DS --> DoorEvents["Door Opened/Closed<br/>+ Still Open watchdog"]
```

### Key design decisions

- **Relays are derived state, not driven directly.** Every transition recomputes both relays from scratch using `MODE` and the open-timer state. Eliminates whole classes of state-divergence bugs.
- **One state-transition function (`SetMode`).** Idempotent; fires events only on actual transition; cancels relevant timers.
- **Gesture decoder lives in the driver.** Callers (button programming) see only two actions — no timers, variables, or state machines bleed into the integrator's project.
- **Director restart = safe defaults.** Driver wakes up in `Off` with both relays released. No "restore last mode" behavior to surprise you after maintenance.
- **Binding state queried at init.** `OnBindingChanged` isn't replayed for pre-existing bindings on driver reload, so the driver actively queries `C4:GetBoundProviderBinding` in `OnDriverLateInit` (fixes a real bug — see [#1](https://github.com/mattstein111/control4-autoslidingdoor/issues/1)).

Full design rationale: [`docs/superpowers/specs/2026-05-26-auto-sliding-door-experience-button-design.md`](docs/superpowers/specs/2026-05-26-auto-sliding-door-experience-button-design.md).

## Auto-update internals

```mermaid
sequenceDiagram
    participant D as Driver (on controller)
    participant G as GitHub API / CDN
    participant FS as C4Z_ROOT
    participant Dir as Director :5020
    D->>G: GET /repos/…/releases (User-Agent, Accept: github+json)
    G-->>D: releases JSON (newest first)
    Note over D: pick newest non-draft on channel,<br/>compare tag with "v" + DRIVER_VERSION
    D->>G: GET …/download/<tag>/autoslidingdoor.c4z
    G-->>D: 302 → CDN → .c4z bytes (must start PK\3\4)
    D->>FS: write autoslidingdoor.c4z
    Note over D: persist install-attempt time (anti-loop)
    D->>Dir: SOAP UpdateProjectC4i(autoslidingdoor.c4z)\0
    Dir-->>D: reload driver in place (new Lua VM)
```

### Safety rails

- **Off by default.** Nothing is downloaded until you choose a channel.
- **Complete-file check.** Before anything is written, the download must start with the ZIP signature, end with a ZIP end-of-archive record, and match the asset size GitHub reports. An HTML error page or a truncated transfer can never overwrite the driver. If the write fails, no reload is requested.
- **Anti-loop guard.** For 5 minutes after an install attempt, every *automatic* path (boot, 24h timer, setting change) declines to install. Usually the restart *is* the install; if an install failed and left the old version running, it won't retry in a loop. **Check for Updates Now** and **Install Latest Release (Force)** bypass it on purpose.
- **One install at a time.** A second trigger while a download is in flight is ignored.
- **Channel survives the reload ([#6](https://github.com/mattstein111/control4-autoslidingdoor/issues/6)).** Just before the install SOAP the driver persists the channel in force (`channel_at_install`). On the next boot `restoreChannelAfterInstall` puts it back with `C4:UpdateProperty` if `Auto Update` no longer agrees, then clears the record, so the restore happens once and a later Off set by the user sticks.
- **Never downgrades.** Automatic installs need a strictly newer tag; Force allows equal but never older. Ordering: `v2.2.0` > `v2.2.0-rc.1` > `v2.2.0-beta.10` > `v2.2.0-beta.9`; any number of parts (`0.9.1.9` > `0.9.1.8`); `v`/`V` and prerelease case don't matter; `+build` metadata is ignored.
- **Highest, not latest.** The channel's highest version wins, so a stable hotfix published after a beta doesn't hide the beta from the Beta channel.
- **Unsigned community driver.** The self-install relies on the `FileSetDir` handshake described in `c4-conventions.md` §3a (finitelabs/esphome), done once at startup. Director reloads the driver by filename, which is why the installed file must be named `autoslidingdoor.c4z`.

Open issue: [#6](https://github.com/mattstein111/control4-autoslidingdoor/issues/6) (the `Auto Update` property read as Off after a self-update reload, seen once).

## Develop

### Repo layout

```
control4-autoslidingdoor/
├── driver.xml                     # Composer-facing manifest
├── driver.lua                     # Runtime logic (Lua 5.1)
├── build.sh                       # Builds autoslidingdoor.c4z
├── .github/workflows/release.yml  # Tag push → test → build → GitHub release
├── tests/                         # Offline mock-C4 test suite (see Testing)
├── README.md                      # Dealer-facing guide
├── CONTRIBUTING.md                # This file
├── CHANGELOG.md
├── LICENSE
├── src/icons/
│   ├── mode_off.svg               # Source SVGs (gray closed door)
│   ├── mode_hold.svg              # (amber open w/ pause bar)
│   ├── mode_auto.svg              # (green open w/ motion arcs)
│   └── render.sh                  # Renders PNG ladders via rsvg-convert
├── www/
│   ├── documentation.html         # The Documentation tab in Composer (dealer install guide)
│   └── icons/                     # Pre-rendered PNGs (committed)
└── docs/
    └── superpowers/specs/         # Design specs
```

### Build

```sh
./build.sh
```

Validates `driver.xml` (xmllint) and `driver.lua` (luac), zips into `autoslidingdoor.c4z` at the repo root. The `.c4z` excludes `.DS_Store`, dotfiles, and source SVGs.

Regenerate PNG ladders after editing source SVGs:

```sh
./src/icons/render.sh
```

### Testing

```sh
./tests/run_tests.sh
```

Runs `xmllint` / `luac -p`, then the offline test suite under **LuaJIT** (Lua 5.1 semantics, the same as Director) and **stock Lua**, whichever are installed (`brew install luajit lua`).

The suite loads the real `driver.lua` into a mock Control4 environment (`tests/mock_c4.lua`): a strict `C4` object, `Properties` seeded from `driver.xml` defaults, controllable timers and bindings. The mock models the failures that are **silent** on a real controller and turns them into test failures:

| Silent on Director | Loud in the mock |
|---|---|
| `C4:SetVariable` on a variable never created with `AddVariable` (no-op) | recorded violation, so the test fails |
| `C4:FireEvent` with a name not declared in `driver.xml` `<events>` | recorded violation |
| `C4:RecordHistory` with ≠ 4 arguments (the 5-arg *table* form stores nothing on OS 3.4.3) | returns `nil`, recorded violation |
| `C4:RecordHistory` tuple with no matching `C4:RegisterEvents` registration (stored, but hidden in the app) | recorded violation |
| A `C4:` API the mock doesn't model | raises immediately, so no test passes by accident |

Every test automatically fails if the mock recorded a violation. Files:

| File | Covers |
|---|---|
| `tests/test_baseline.lua` | The pre-existing contract: relays, tile icon, keypad LEDs, events, gesture decoder, debounce, Hold auto-release, no stray globals |
| `tests/test_variables.lua` | `MODE` / `DOOR_STATE` Director variables ([#3](https://github.com/mattstein111/control4-autoslidingdoor/issues/3)) |
| `tests/test_autoupdate.lua` | Auto-update ([#5](https://github.com/mattstein111/control4-autoslidingdoor/issues/5)): version ordering (N-part, prerelease segments, case, build metadata), highest-version channel selection over realistic GitHub JSON, the full download → write → SOAP path with exact bytes, every rejection path (non-zip, truncated, wrong size, HTTP errors, write failure), anti-loop guard on every automatic path, in-flight lock, 24h timer, Off / manual / force semantics incl. no-downgrade |
| `tests/test_tiletap.lua` | Tile Tap Action ([#10](https://github.com/mattstein111/control4-autoslidingdoor/issues/10)): default opens once, Cycle Mode steps Off → Auto → Hold → Off on `DO_CLICK` and `SELECT`, button links unaffected, unknown value falls back to Open Door |
| `tests/test_buttonlinks.lua` | Keypad button links: a click on Open / Off / Hold / Auto does that one thing; the tile still only opens the door ([#8](https://github.com/mattstein111/control4-autoslidingdoor/issues/8)) |
| `tests/test_history.lua` | History: four-argument `RecordHistory`, `RegisterEvents` registration, fault containment ([#4](https://github.com/mattstein111/control4-autoslidingdoor/issues/4)) |

The mock is not Director: it can't prove Composer renders something, or that a binding really fires. The hardware checks in the [manual test plan](#manual-test-plan) still apply. What it does well is catch regressions and the silent-failure classes above before a `.c4z` reaches the controller.

### Documentation

Two dealer-facing documents ship with the driver and must say the same thing:

- `README.md`: the full guide on GitHub.
- `www/documentation.html`: the Documentation tab inside Composer. It is the copy a dealer has on site, so it must stand on its own. Keep it to plain HTML and simple CSS; Composer's viewer is not a modern browser.

Write both for a dealer at the door, not for a developer: what to connect, what to click, what they should see. Developer detail belongs in this file. When a behaviour changes, update both documents and the tooltips in `driver.xml` in the same commit.

### Versioning & releases

Two version numbers, bumped together:

| Where | Form | Purpose |
|---|---|---|
| `DRIVER_VERSION` in `driver.lua` | semver string, e.g. `2.2.0` or `2.2.0-beta.1` | Shown in `Driver Version`. The auto-updater compares `"v" .. DRIVER_VERSION` against release tags |
| `<version>` in `driver.xml` | small integer, **+1 per release** | Composer uses it to decide whether to reload. Must stay small: date-style values overflow Composer's int |

**Release checklist (one commit):**

1. `DRIVER_VERSION` in `driver.lua`
2. `<version>` (+1) and `<modified>` (today) in `driver.xml`
3. `CHANGELOG.md` entry
4. `./tests/run_tests.sh` passes
5. Commit, push, then `git tag v<DRIVER_VERSION> && git push origin v<DRIVER_VERSION>`

The [release workflow](.github/workflows/release.yml) then **refuses the tag if it doesn't equal `DRIVER_VERSION`** (a mismatch would make installed drivers think they're out of date forever), runs the test suite, builds, and attaches `autoslidingdoor.c4z` to a GitHub release. Any tag containing a `-` becomes a prerelease, which only the **Beta** channel installs.

### Auto-update smoke test (on hardware)

The offline suite proves everything up to "these exact bytes were written to `C4Z_ROOT` and this exact SOAP was sent". Only a controller can prove Director reloads the driver:

1. Install release **N** (e.g. `v2.2.0-beta.1`) via Composer **from the release asset** (not a local build, so the filename and bytes match). Set `Auto Update` = **Beta**.
2. Publish **N+1** (version-only bump, e.g. `v2.2.0-beta.2`) using the checklist above; wait for the workflow to attach the asset.
3. Run **Check for Updates Now** (or toggle `Auto Update`). Lua output should show `Update available` → `Downloading` → `Downloaded … (http 302)` → `Install SOAP sent`, then a fresh init.
4. Confirm `Driver Version` = N+1, `Last Update Check` and `Latest Available Version` sensible, and bindings / properties / programming intact (tap the tile, change mode, check relays).
5. Afterwards, delete smoke-test-only GitHub releases (keep the tags).

### Manual test plan

The installable-acceptance checklist lives in the [design spec](docs/superpowers/specs/2026-05-26-auto-sliding-door-experience-button-design.md#12-manual-test-plan-run-after-each-c4z-rebuild). Run through it after any rebuild that touches behavior.

## Credits

- Patterns for the `uibutton` proxy, `<navigator_display_option>` state-icon swapping, `BUTTON_LINK` keypad-drag targets, and `RecordHistory` integration are borrowed from Control4's stock `door_relay_control` driver (ships with Composer Pro, OS 2.9+).
- The `OnDriverLateInit` + `C4:GetBoundProviderBinding` pattern for surviving driver reload is also from `door_relay_control` (module-load lines 1152–1153).
- The unlock for `C4:FileSetDir` on unsigned community drivers, which the auto-updater depends on, is the esphome handshake by Derek Miller / finitelabs — see [control4-esphome](https://github.com/finitelabs/control4-esphome).
- The auto-updater is ported from [control4-frigate](https://github.com/mattstein111/control4-frigate) (first prototyped in [control4-mqttmirror](https://github.com/mattstein111/control4-mqttmirror)), including the improvements listed in frigate #33.
- Build conventions (icon ladder, top-level `<small>`/`<large>` icon refs, hot-reload SOAP envelope, version integer scheme) live in [`Claude-Code-Setup`](https://github.com/mattstein111/Claude-Code-Setup) at `c4-conventions.md`.
