---
name: verify-tsl6-app
description: Start the TSL6 web app (public/) with its mock BLE board or mock TSL6 module, drive it in an isolated headless Chrome the way a user taps it, and save proof (screenshots, page text, saved files). Use to reproduce a UI bug, to prove a UI change, or to check a page of the app before a PR.
---

# Verify the TSL6 web app

The app is static files in `public/`. No build step. A user opens it in Chrome on a phone and connects over Web Bluetooth. For verification, a query string puts a mock behind the real connect path:

- `?mock=h2` is the mock BLE board (firmware `scrl-ble-board`). The board pages (Board, Board firmware, Capture) need it.
- `?mock` is the mock TSL6 module. It asks for the BLE password `1234`.

The README lists more mock options (`&nocap`, `&capdrop=N`, `&lo`, `&pending` and others). The mocks answer from the notes of the app. They prove the wiring of the app, not a real module, board or Bluetooth stack.

All helpers are in `scripts/` next to this file. Run them from the repository root. Each one takes a run name first (letters, digits, dashes). One run = one server, one browser session `vtsl6-<run>`, and one folder `~/.cache/verify-tsl6-app/<run>/` (set `VERIFY_TSL6_HOME` to move it). The browser session name is the same for all folders, so use a run name only once for your user, also with another `VERIFY_TSL6_HOME`.

Requirements: `node`, `curl`, `playwright-cli` on `PATH` (`npm install -g @playwright/cli`; checked with 0.1.22), and Chrome at the `chrome` channel (`/usr/bin/google-chrome`). `doctor.sh` stops when `playwright-cli` is missing.

## Launch

```sh
S=.claude/skills/verify-tsl6-app/scripts
$S/up.sh r1                 # the app with the mock board
$S/up.sh r2 mock            # the app with the mock TSL6 module
$S/up.sh r3 'mock=h2&nocap' # any query string
```

`up.sh` starts `scripts/serve.mjs` on a free port of 127.0.0.1, opens a headless Chrome of its own with `playwright-cli`, and loads the app. It sends every release lookup (GitHub, the flash sites) to a local `{}` answer, so no run goes to the network. Ready is the line `ready <url> session vtsl6-<run> evidence <folder>`, printed after the tab bar (`#tabs .tab`) shows. The app then shows **Connect** on the Device tab and is not connected.

Two runs with different names work side by side. They share no port, no browser and no folder. Never drive a session that your run did not start, and never attach to the shared agent Chrome for this skill.

## Doctor

```sh
$S/doctor.sh r1
```

Read only. Exit 0 and one `ok` line when the server pid runs, `/__verify` on the port answers with this checkout's `public/` and that pid, and the browser shows the app URL with its tab bar (`#tabs .tab`). The line also gives the commit and `+changes` when the working tree differs from it. Run it first whenever a step acts strangely.

## Drive

`pw.sh <run> <playwright-cli command>` runs one command on the run's browser. Targets are CSS selectors on the `data-id`, `data-row` and `data-page` attributes of the app. Do not use snapshot refs in scripts: they change on each render.

| Helper | Use |
| --- | --- |
| `$S/pw.sh r1 click '[data-id=connect]'` | Tap a control. Also `fill <sel> <text>`, `select <sel> <value>`, `eval '<js>'`, `screenshot --filename=evidence/<name>.png`, `snapshot` |
| `$S/wait-text.sh r1 '<sel>' '<regexp>' [ms]` | Wait until the text of an element matches, then print it. Exit 1 with the last text on timeout. Use it after each tap that changes state, not a fixed sleep |
| `$S/click-save.sh r1 '<sel>' <name>` | Tap a control that should download a file. Prints `{"download": <file name or null>, "toast": <toast text>}` and saves the file as `evidence/<name>`. A `null` download is a result, not a helper failure |

Common handles:

- Tabs: `[data-id=tab-status]` (Car), `[data-id=tab-settings]`, `[data-id=tab-me]` (Device).
- Connect: `[data-id=connect]` on the Device tab. With `?mock`, a password box `.dlg-input` follows.
- Tools: `[data-id=tool-<id>]`. Capture, Board, Board firmware, Log and Reset are on the Device tab. Shortcuts, BLE buttons and Ambient light are on the Settings tab.
- Dialogs: `.dlg` is the box, `.dlg-btn.primary` is OK or the main action, `.dlg-btn:not(.primary)` is Cancel.
- Toast: `#toast.show` while it shows, for about 2 s. `#toast` keeps its old text after it hides, so wait on `#toast.show`.

The feature map in [`features/README.md`](features/README.md) has the recipe for each feature. Read the feature file before you drive it.

## Evidence

Put proof in `~/.cache/verify-tsl6-app/<run>/evidence/`:

- A screenshot after each state that the proof needs: `$S/pw.sh r1 screenshot --filename=evidence/<step>.png`.
- The page text that shows the state: the output of `wait-text.sh` or `pw.sh r1 eval '() => document.querySelector("<sel>").innerText'`, saved to `evidence/<step>.txt`.
- Each saved file from `click-save.sh`, and its content checks (for example `grep -c '^# id ' evidence/capture.log`).

Proof standards:

- Drive the user path: taps, typed text, choices. Do not call app functions or set state from `eval`. Use `eval` only to read.
- Record the action and the state after it, not only the last screen.
- Check side effects too. A Save proof opens the saved file. A settings proof reads the value back on a second view, for example the Board page.
- The mock board is the only stand-in. It sits where Web Bluetooth would be. Say "checked on the mock board" in the report. It does not prove a real board.

## Cleanup

```sh
$S/down.sh r1
```

It closes the run's browser session and stops the server pid that `up.sh` wrote, after it checks that `/__verify` on the run's port answers with that pid. It stops a run of this checkout, or a run whose checkout no longer exists. It refuses a run of another checkout. It removes the server files and the browser scratch, and keeps `evidence/`. Run it after every run, also after a failed one. Never kill by process name. Remove `~/.cache/verify-tsl6-app/<run>/` yourself when nobody needs the proof any more.

## Helpers

| Script | Invocation |
| --- | --- |
| `scripts/up.sh` | `up.sh <run> [query]`, query default `mock=h2` |
| `scripts/doctor.sh` | `doctor.sh <run>` |
| `scripts/pw.sh` | `pw.sh <run> <playwright-cli command> [args]` |
| `scripts/wait-text.sh` | `wait-text.sh <run> <selector> <regexp> [timeout ms, default 8000]` |
| `scripts/click-save.sh` | `click-save.sh <run> <selector> <name>` |
| `scripts/down.sh` | `down.sh <run>` |
| `scripts/serve.mjs` | `node serve.mjs [port]`. `up.sh` starts it. Use it alone only to serve `public/` to another browser |

`scripts/lib.sh` holds the shared shell code. The helpers source it.

The repository test `test/h2-ui.mjs` drives the same mocks with fixed scenarios. Use this skill for a new proof or a reproduction, and that test for the regression suite.
