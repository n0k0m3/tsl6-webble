# Board page

The Board page shows what only the board has: its mode (Listen-Only or Active), its warnings, live counters and exact times. A change to Active asks for a confirm, because the board then sends frames on Vehicle CAN.

## Sub-features

- `board-mode` switches between Listen-Only and Active, with a confirm for Active.
- `board-warnings` shows a bus-off lock (`&lock`) or an unconfirmed image (`&pending`).
- `board-counters` shows the frames sent (`[data-row=sent]`).

## How to get to it (user POV)

- Device tab, **Board**.
- Settings tab, row **Mode** (`set-opmode`).
- Car tab, the Mode telltale.

## Driving it with verify-tsl6-app

Preconditions:

- A run from `up.sh <run> 'mock=h2&lo'` (the board starts in Listen-Only), connected as in [Connect](./connect.md), `connect-board`.

- **Open.** Run `pw.sh <run> click '[data-id=tab-settings]'`, `pw.sh <run> click '[data-id=set-opmode]'`, then `wait-text.sh <run> '[data-page=board]' 'Mode'`.
- **Cancel keeps Listen-Only.** Run `pw.sh <run> click '[data-id=board-op]'`, `wait-text.sh <run> .dlg 'send frames on Vehicle CAN'`, `pw.sh <run> click '.dlg-btn:not(.primary)'`, then `pw.sh <run> eval '() => document.querySelector("[data-id=board-op]").getAttribute("aria-checked")'`. The result is `"false"`.
- **Confirm sets Active.** Run `pw.sh <run> click '[data-id=board-op]'`, `pw.sh <run> click .dlg-btn.primary`, then `wait-text.sh <run> '[data-page=board] .li:has([data-id=board-op]) .li-sub' '^Active$'`. The help text under the card also has the word Active, so do not wait on the whole page.
- **Proof.** Run `pw.sh <run> screenshot --filename=evidence/board-active.png`.

## Gotchas

- Without `&lo` the mock board starts in Active, so the confirm journey has nothing to switch.
- The listen-only build (`&board=esp32-generic-twai-sniffer&lo&noengine`) locks Active. Use it only for that journey.
