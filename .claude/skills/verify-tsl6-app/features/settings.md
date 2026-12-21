# Settings

The Settings tab lists the scroll settings of the board. A tap on a row opens a sheet of choices. The app writes the choice at once and shows `Saved` when the board confirms it.

## Sub-features

- `settings-interval` sets the scroll interval (a list sheet).
- `settings-gap` sets the tick gap (a slider sheet with OK).
- `settings-readback` shows the written value on the Board page in milliseconds.

## How to get to it (user POV)

- Settings tab, row **Scroll interval** (`set-time`), **Tick gap** (`set-jg`), **Tick order** (`set-jj`).
- Device tab, **Board**, for the exact values.

## Driving it with verify-tsl6-app

Preconditions:

- A run from `up.sh <run>`, connected as in [Connect](./connect.md), `connect-board`.

- **Interval.** Run `pw.sh <run> click '[data-id=tab-settings]'`, `pw.sh <run> click '[data-id=set-time]'`, `pw.sh <run> click '.opt[data-v="2"]'`, then `wait-text.sh <run> '#toast.show' 'Saved'` and `wait-text.sh <run> '[data-id=set-time]' 'Every 4-6 s'`.
- **Gap.** Run `pw.sh <run> click '[data-id=set-jg]'`, `pw.sh <run> fill '[data-id=opt-range]' 2`, `pw.sh <run> click .dlg-btn.primary`, then `wait-text.sh <run> '[data-id=set-jg]' '0\.3 s'`.
- **Read back.** Run `pw.sh <run> click '[data-id=tab-me]'`, `pw.sh <run> click '[data-id=tool-board]'`, then `wait-text.sh <run> '[data-id=board-interval_ms] .val' '^5000 ms$'` and `wait-text.sh <run> '[data-id=board-gap_ms] .val' '^300 ms$'`.
- **Proof.** Screenshot the Settings tab after the writes and the Board page after the read back: `pw.sh <run> screenshot --filename=evidence/settings.png`, `pw.sh <run> screenshot --filename=evidence/board-values.png`.

## Gotchas

- The `Saved` toast goes away after about 2 s. Wait for it right after the tap.
- The row text is a summary. The Board page shows the exact value that the board holds. Prove a write with the Board page.
