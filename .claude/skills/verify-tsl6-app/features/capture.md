# Capture

The board records Vehicle CAN and the phone keeps what comes: the frames of the chosen IDs, the table of every ID on the bus, and a mark for each step that the user taps. **Save file** downloads one candump log with the frames, a note line per step mark, and the ID table at the end. A new **Start** asks before it replaces a capture that still holds data.

## Sub-features

- `capture-plan` records in plan mode (the default), with step marks, and saves the file.
- `capture-list` records only the typed IDs (mode "ID list"). The file still ends with the table of every ID on the bus.
- `capture-list-silent` is a list capture of an ID that does not come on the bus: 0 frames, but an ID table and step marks to save.
- `capture-restart` asks for a confirm before a new Start replaces the last capture.

## How to get to it (user POV)

- Device tab, **Capture** (`[data-id=tool-capture]`). It needs a board with firmware 0.4.0 or later and a TWAI board. `&nocap` shows the page without Capture.

## Driving it with verify-tsl6-app

Preconditions:

- A run from `up.sh <run>`, connected as in [Connect](./connect.md), `connect-board`.
- Open the page: `pw.sh <run> click '[data-id=tab-me]'`, `pw.sh <run> click '[data-id=tool-capture]'`, `wait-text.sh <run> '[data-page=capture] [data-row=state] .kv' 'Not started'`.
- The mock bus has these IDs: `118`, `129`, `257`, `3C2` (streamed in plan mode) and `400` to `40F` (in the ID table, streamed only when listed). No other ID comes, so `399` is a silent ID.

- **Plan capture.** Run `pw.sh <run> click '[data-id=cap-start]'`, then `wait-text.sh <run> '[data-page=capture] [data-row=frames] .kv' '[1-9][0-9]* \('`.
- **Mark a step.** Run `pw.sh <run> click '[data-id=cap-step-1]'`, then `wait-text.sh <run> '[data-id=cap-step-1]' '✓'` and `wait-text.sh <run> '[data-id=cap-ids]' '0x118'`.
- **Stop.** Run `pw.sh <run> click '[data-id=cap-stop]'`, then `wait-text.sh <run> '[data-page=capture] [data-row=state] .kv' 'Stopped after'`.
- **Save.** Run `click-save.sh <run> '[data-id=cap-save]' capture.log`. The download is `scrl-capture-<yyyymmdd-hhmm>.log`. In `evidence/capture.log`: the first line starts `# BLE board capture`, frame lines look like `(12.345) can0 118#...`, a line starts `# step 1 at`, and `# id ` lines follow `# ID table`.
- **List capture.** Before Start, run `pw.sh <run> select '[data-id=cap-mode]' 2` and `pw.sh <run> fill '[data-id=cap-list]' '118 0x401'`. Start, wait and stop as above. The saved file has frame lines of `118` and `401` only, and `# id ` lines for every ID on the bus.
- **Silent list capture.** Select mode 2, fill `399`, Start, wait for `wait-text.sh <run> '[data-page=capture] [data-row=ids] .kv' '[1-9]'` (the ID table came), mark step 1, Stop. The Frames row reads `0` and IDs on the bus reads `20`. `click-save.sh <run> '[data-id=cap-save]' silent.log` gives a download. The file has no `can0` line, has `# step 1 at`, and has 20 `# id ` lines.
- **Restart confirm.** After a capture that holds data (frames, ID table entries or step marks), tap Start again: `pw.sh <run> click '[data-id=cap-start]'`, then `wait-text.sh <run> .dlg 'Start a new capture'`. Cancel with `pw.sh <run> click '.dlg-btn:not(.primary)'`. The State row still reads `Stopped after`.
- **Proof.** After Stop and after Save, run `pw.sh <run> screenshot --filename=evidence/<journey>.png --full-page` and save the State, Frames, IDs rows and the toast text.

## Gotchas

- The mock sends the ID table at its first tick after Start (the IDs of that tick only), every 5 s, and at Stop (all 20 IDs).
- The page shows each update at most 2 times per second. Wait with `wait-text.sh`, not a sleep.
- `click-save.sh` waits 3 s for the download. A `null` download with the toast text is the result to report.
- `&capdrop=N` drops the link N s into a capture. The frames that came stay, and Save gives the usual `scrl-capture-<yyyymmdd-hhmm>.log`. Only a Save while the capture still runs gives `...-part.log`.
- The mock frames are made up. A file from the mock proves the page and the file layout, not a car.
