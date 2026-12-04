# Auto Sliding Door

A Control4 driver for an automatic sliding door that has its own motion sensors. It replaces two loose relays and a contact with **one device and three modes** the customer understands.

<table>
  <tr>
    <td align="center"><img src="www/icons/device/mode_off/experience_300.png" width="120" alt="Off"><br><b>Off</b><br>Closed<br>Opens only when asked</td>
    <td align="center"><img src="www/icons/device/mode_hold/experience_300.png" width="120" alt="Hold"><br><b>Hold</b><br>Held open</td>
    <td align="center"><img src="www/icons/device/mode_auto/experience_300.png" width="120" alt="Auto"><br><b>Auto</b><br>Opens on motion</td>
  </tr>
</table>

[![Release](https://img.shields.io/github/v/release/mattstein111/control4-autoslidingdoor)](https://github.com/mattstein111/control4-autoslidingdoor/releases/latest)
[![License](https://img.shields.io/badge/license-MIT-green)](LICENSE)
[![Control4](https://img.shields.io/badge/Control4-OS%203-orange)](https://www.control4.com/os3/)

| | |
|---|---|
| **Cost** | Free. MIT licence, no licence key. |
| **Support** | Community driver, no paid support. Report problems in [Issues](https://github.com/mattstein111/control4-autoslidingdoor/issues). |
| **Tested on** | One installation: EA-5, OS 3.4.x, one sliding door. Other controllers, OS versions and door operators are untested. |

**Contents:** [What the customer gets](#what-the-customer-gets) · [What you need](#what-you-need) · [Install](#install) · [Commissioning test](#commissioning-test) · [Know before you leave](#know-before-you-leave) · [Keypad buttons](#keypad-buttons) · [Programming](#programming) · [Properties](#properties) · [Auto Update](#auto-update) · [Troubleshooting](#troubleshooting) · [Homeowner handover](#homeowner-handover)

The same guide, shortened, is in the driver's **Documentation** tab in Composer.

---

## What the customer gets

- **One tile** in the Control4 app. A tap opens the door once, or steps through the modes if you set it that way. The icon shows the mode: gray = Off, amber = Hold, green = Auto.
- **One keypad button that does everything:** press once to open, twice for Auto, hold to keep the door open. Two lines of programming per button.
- **Or one button per function**, with LEDs that show the current mode.
- **Programming hooks** for everything else: commands, events, conditions and variables.
- **History** of door activity in the Control4 app.

## What you need

**On the Control4 side**

- Control4 OS 3 (tested on 3.4.x).
- **Two relay outputs and one contact input**, from the controller or an I/O extender, already in the project.
- The **History agent**, if you want door activity in the app.

**On the door operator**

| The operator must have | Used for |
|---|---|
| An **open / hold-open input**: a dry contact that opens the door while closed and lets it close when released | Open Door, Hold |
| A **motion-sensor enable input**: a dry contact that turns the door's own motion sensors on while closed | Auto |
| A **door position output**: a dry contact that changes when the door is open | Door state and door events (optional, recommended) |

If the operator's inputs work the other way round (open contact = active), the driver has an invert setting for each one.

**Tested with:** a sliding door operator with two dry-contact inputs (one enables automatic operation, one opens the door), driven by two Control4 relays, with the door position taken from a security panel zone.

> **Safety.** This driver only closes and opens relays. It adds no obstruction or presence sensing. The door operator's own safety devices must be installed and working, exactly as they would be without Control4.

## Install

1. **Download** `autoslidingdoor.c4z` from the [latest release](https://github.com/mattstein111/control4-autoslidingdoor/releases/latest). Don't rename the file.
2. **Add the driver** in Composer Pro and put **Auto Sliding Door** in a room, as for any third-party driver.
3. **Connect it.** In *Connections → Control/AV*:

   | Driver connection | Connect to | Needed? |
   |---|---|---|
   | **Open Door Relay** | The relay wired to the door's open / hold-open input | Yes |
   | **Arm Motion Relay** | The relay wired to the door's motion-sensor enable input | Yes |
   | **Door Contact** | The contact wired to the door's position output | Recommended. Without it `Door State` stays Unknown and the door events never fire. |
   | **Open**, **Off**, **Hold**, **Auto** | A keypad button (see [Keypad buttons](#keypad-buttons)) | Optional |

4. **Check the Properties tab.** `Contact Status` should read **Connected**. Set `Default Open Duration (s)` to how long the door should stay open for one "open" request (default 5).
5. **Show the tile:** *Room Properties → Navigator tab → Device Visibility*. Refresh Navigators.
6. **Run the commissioning test.**

Use one driver per door.

## Commissioning test

Do this at the door. It takes about three minutes.

| # | Do this | You should see |
|---|---|---|
| 1 | Look at the Properties tab | `Mode` = Off, `Contact Status` = Connected, `Door State` = Closed |
| 2 | Actions tab → **Open Door** | Door opens, then closes after the default duration. `Door State` goes Open, then Closed. |
| 3 | Actions tab → **Set Mode to Hold (Hold Open)** | Door opens and stays open. Tile turns amber. |
| 4 | Actions tab → **Set Mode to Off** | Door closes. Tile turns gray. |
| 5 | Actions tab → **Set Mode to Auto (Motion Sensors)**, then walk up to the door | Tile turns green. Door opens for you and closes behind you. |
| 6 | **Set Mode to Off**, then walk up to the door | Door stays closed. |
| 7 | Tap the tile in the Control4 app | Door opens once and closes. Mode stays Off. |

**If a step does the opposite:**

| Symptom | Set this property to Yes |
|---|---|
| Door is open in Off and closes when asked to open | `Invert Open Door Relay` |
| Motion sensors work in Off and stop in Auto | `Invert Arm Motion Relay` |
| `Door State` says Open when the door is closed | `Invert Door Contact` |

## Know before you leave

> **The door goes back to Off whenever the driver restarts.** A controller reboot, a power cut, a driver update or an automatic update all restart the driver. Both relays are released: a door in Hold closes, and a door in Auto stops responding to motion. No `Mode Changed` event fires, so programming is not told.
>
> If the door should normally be in Auto, add scheduled programming that sets the mode. See [Common jobs](#common-jobs).

- **The tile only opens the door, unless you change it.** By default a tap never changes the mode, so a guest letting themselves out cannot leave the door held open. Set `Tile Tap Action` to **Cycle Mode** and each tap steps the mode instead: Off → Auto → Hold → Off. The tile then no longer opens the door once; anyone with the app can leave the door held open.
- **Hold has no time limit by default.** Set `Hold Duration (s)` if the door should return to Off by itself.

## Keypad buttons

### One button that does everything (recommended)

In Programming, on any button (keypad, remote, or a button from another driver). Select Auto Sliding Door as the device, choose **Device Specific Command**, and pick the command from the drop-down:

| Button event | Command to add |
|---|---|
| When the button is **pressed** | Auto Sliding Door → `BUTTON_PRESSED` |
| When the button is **released** | Auto Sliding Door → `BUTTON_RELEASED` |

The driver then works out what the customer did:

| Customer does | Result |
|---|---|
| One press, door in Off | Door opens once, then closes |
| One press, door in Hold or Auto | Back to Off |
| Two quick presses | Auto |
| Press and hold | Hold (happens while the button is still down) |

No timers or variables are needed in your programming. Use the same two commands on as many buttons as you like; they all behave the same.

**Timing.** A single press acts after a short pause (0.4 s by default) while the driver waits to see if a second press is coming. Shorten `Double Click Window (ms)` for a faster response, or lengthen it if customers find the double press hard to do. `Long Press Threshold (ms)` sets how long "press and hold" is (default 1 second).

### One button per function

In Connections, connect a keypad button to the driver's **Open**, **Off**, **Hold** or **Auto** connection. A press does that one thing, with no programming.

The LED of every connected button shows the current mode: blue = Off, amber = Hold, green = Auto. Change the colours with the three `LED Color` properties.

## Programming

### Commands

In Programming, select the driver, choose **Device Specific Command**, and pick from the drop-down. The commands are listed by the names in the first column.

| Command in Programming | Same thing on the Actions tab | What it does |
|---|---|---|
| `OPEN_DEFAULT` | Open Door | Opens for `Default Open Duration`, then lets the door close. Mode does not change. |
| `OPEN_FOR_N` | Open Door for N Seconds | Same, for the number of seconds you give (1–600). Sending it again restarts the count. |
| `SET_MODE_OFF` | Set Mode to Off | Releases both relays. Cancels a pending open. |
| `SET_MODE_HOLD` | Set Mode to Hold | Holds the door open. |
| `SET_MODE_AUTO` | Set Mode to Auto | Turns the door's motion sensors on. |
| `CANCEL_OPEN` | Cancel Pending Open | Ends an Open Door early. Mode does not change. |
| `BUTTON_PRESSED` / `BUTTON_RELEASED` | On Button Pressed / Released | For the [one-button setup](#one-button-that-does-everything-recommended). |

- Setting the mode the door is already in does nothing: no event, no relay change.
- Any mode change cancels a pending Open Door.
- Open Door while in Hold is harmless; the door is already open.

The Actions tab runs the same commands at the click of a button, which is the quick way to test.

### Events

| Event | Fires when |
|---|---|
| `Mode Changed to Off` / `Hold` / `Auto` | The mode actually changes. Not at driver restart. |
| `Door Opened` / `Door Closed` | The door contact changes. Needs the Door Contact connection. |
| `Still Open` | The door has been open for `Still Open Time (s)`. Off unless you set that property. It also fires in Hold, so add a condition if you only want it when the door should be closed. |

### Conditions and variables

- **Conditions** (Conditionals tab): `Mode` = Off / Hold / Auto, and `Door State` = Open / Closed / Unknown.
- **Variables (read-only):** `MODE` and `DOOR_STATE`, with the same values. Other drivers can watch them. To change the mode, use the commands.

### Common jobs

**Door in Auto during the day, Off at night.** This also puts the door back in Auto after a restart.

```
Scheduler: every day at 7:00 AM
  Auto Sliding Door → SET_MODE_AUTO

Scheduler: every day at 10:00 PM
  Auto Sliding Door → SET_MODE_OFF
```

**Mode buttons in the Control4 app.** Add the **Custom Buttons** agent, create three buttons for the room (`Auto`, `Hold Open`, `Off`), and program each button to send the matching `SET_MODE_…` command. The tile itself stays "open once". If one tile that steps through the modes is enough, set `Tile Tap Action` to **Cycle Mode** instead.

**A warning when the door is left open.** Set `Still Open Time (s)` to 300 (5 minutes), then:

```
When Auto Sliding Door → Still Open
  If Auto Sliding Door → Mode = Off
    Announcement: "The sliding door has been open for five minutes"
```

**Doorbell opens the door.**

```
When the doorbell is pressed
  If Auto Sliding Door → Mode = Off
    Auto Sliding Door → OPEN_FOR_N, Seconds = 10
```

**A light or announcement that follows the mode.** Use the three `Mode Changed` events. They only fire on a real change, so repeated commands don't repeat the announcement.

### History

With the History agent in the project, the device's history in the Control4 app shows mode changes, `Door Opened`, `Door Closed` and `Door Still Open`, under **Locks & Sensors → Sliding Door**.

## Properties

| Property | Default | What it does |
|---|---|---|
| `Mode`, `Door State`, `Contact Status` | | Read-only status. |
| `Default Open Duration (s)` | 5 | How long Open Door and a tile tap keep the door open. 1–600. |
| `Tile Tap Action` | Open Door | What a tap on the tile does. **Open Door** opens once and leaves the mode alone. **Cycle Mode** steps Off → Auto → Hold → Off. Keypad buttons are not affected. |
| `Hold Duration (s)` | 0 | Return from Hold to Off after this long. 0 = never. Up to 3600. |
| `Still Open Time (s)` | 0 | Fire `Still Open` after the door has been open this long. 0 = off. Up to 3600. |
| `Invert Open Door Relay`, `Invert Arm Motion Relay`, `Invert Door Contact` | No | For wiring that works the other way round. See [Commissioning test](#commissioning-test). |
| `Door Contact Debounce (ms)` | 250 | Ignores contact chatter. Raise it if you get repeated Opened / Closed events. 1–1000. |
| `Long Press Threshold (ms)` | 1000 | One-button setup: how long is "press and hold". 200–3000. |
| `Double Click Window (ms)` | 400 | One-button setup: how long to wait for a second press. 100–1000. |
| `Off LED Color`, `Hold LED Color`, `Auto LED Color` | Blue, amber, green | LED colour of connected keypad buttons in each mode. |
| `Driver Version` | | Installed version, read-only. Sits with the update properties at the bottom of the tab. |
| `Auto Update` | Off | See [Auto Update](#auto-update). |
| `Latest Available Version`, `Update Download URL`, `Last Update Check` | | Read-only update status. |
| `Debug Mode` | Off | Prints what the driver is doing to the Lua Output window. |

## Auto Update

The driver can download and install its own new versions from this repository's [releases](https://github.com/mattstein111/control4-autoslidingdoor/releases). **It is Off by default, and nothing is downloaded while it is Off.**

| `Auto Update` | What happens |
|---|---|
| **Off** | No automatic checks. **Check for Updates Now** (Actions tab) tells you whether a newer stable version exists. |
| **Release** | Checks at startup and every 24 hours. Installs new stable versions. |
| **Beta** | As Release, and also installs test versions. Not for customer sites. |

What to know before turning it on:

- **An update restarts the driver, so the door returns to Off** ([Know before you leave](#know-before-you-leave)). Leave Auto Update Off on sites where that would be a problem, and update on a service visit.
- Connections, properties and programming are kept.
- The controller needs internet access to `github.com` and `api.github.com`.
- The driver file must keep the name `autoslidingdoor.c4z`.
- The driver never installs an older version, and it checks that a download is complete before replacing itself.
- `Last Update Check` shows when the driver last checked and what happened.
- **Install Latest Release (Force)** (Actions tab) reinstalls the current version to repair a bad install.

**Known issue ([#6](https://github.com/mattstein111/control4-autoslidingdoor/issues/6)):** once, after the driver updated itself, it behaved as if `Auto Update` were Off, which stops further updates. The driver now remembers the channel across a self-update and puts it back, but that protection only starts with the update *after* the first version that has it, and it is not yet confirmed on a controller. After an update, check that `Auto Update` still shows your channel; if it reads Off, set it again.

To update by hand, repeat Install steps 1 and 2 with the new file.

## Troubleshooting

First set `Debug Mode` to **On** and open the Lua Output window. Every command, relay change and button decision is printed there, prefixed `[autoslidingdoor]`.

| Symptom | Check |
|---|---|
| Nothing happens at the door | Are both relays connected in Connections? Does the relay itself click when you test it from its own driver? |
| Door does the opposite | The invert properties. See [Commissioning test](#commissioning-test). |
| `Door State` stays Unknown | `Contact Status` must read Connected. If it does, open and close the door once. |
| Door went to Off by itself | The driver restarted (reboot, power cut, update), or `Hold Duration (s)` is set. |
| Door opens a moment after a button press | Normal for the one-button setup. Shorten `Double Click Window (ms)`. |
| Double press is not recognised | Lengthen `Double Click Window (ms)`. Check that both the press and the release are programmed. |
| A `Mode Changed` event did not fire | The door was already in that mode. |
| Repeated Opened / Closed events | Raise `Door Contact Debounce (ms)`. |
| Keypad LED does not change colour | The button must be connected to one of the driver's Open / Off / Hold / Auto connections, and the keypad must support LED colours. |
| No history in the app | Add the History agent. |
| Update does not install | Read `Last Update Check`. Check `Auto Update` is not Off and the controller can reach GitHub. `HTTP 403` means GitHub's hourly limit for the site's internet address was reached; it clears within the hour. |
| A property from the release notes is missing after an automatic update | Composer Pro keeps the old property list while it stays open. Quit Composer completely and reconnect. |
| `Last Update Check` has stopped changing | Known issue [#6](https://github.com/mattstein111/control4-autoslidingdoor/issues/6). Set `Auto Update` to Off and back again. |

Still stuck? [Open an issue](https://github.com/mattstein111/control4-autoslidingdoor/issues) with the `Driver Version`, the controller model and OS version, and the Lua output.

## Homeowner handover

Text you can hand over, for the one-button setup:

> - **Press once** to open the door. It closes by itself.
> - **Press twice quickly** for automatic: the door opens when someone walks up to it.
> - **Press and hold** to keep the door open.
> - **Press once** again to go back to normal.
> - The door tile in the Control4 app opens the door once. *(If `Tile Tap Action` is Cycle Mode, write instead: each tap on the tile changes the mode.)* Gray = normal, amber = held open, green = automatic.

---

## For developers

How the driver works inside, the build, the test suite and the release process are in [CONTRIBUTING.md](CONTRIBUTING.md). Version history is in [CHANGELOG.md](CHANGELOG.md).

## License

MIT. See [LICENSE](LICENSE).
