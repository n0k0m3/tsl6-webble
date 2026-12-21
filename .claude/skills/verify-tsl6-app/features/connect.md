# Connect

The user taps Connect on the Device tab and picks the device in the Bluetooth list. With a board, the Car tab then shows the AP assist row. With a TSL6, the app first asks for the BLE password.

## Sub-features

- `connect-board` connects to the mock BLE board (`?mock=h2`).
- `connect-tsl6` connects to the mock TSL6 module (`?mock`) with the password `1234`.
- `disconnect` ends the link from the Device tab.

## How to get to it (user POV)

- Device tab, **Connect**.
- Device tab, **Disconnect** when connected.

## Driving it with verify-tsl6-app

Preconditions:

- A run from `up.sh <run>` for the board, or `up.sh <run> mock` for the TSL6.
- `doctor.sh <run>` prints `ok`.

- **Board.** Tap Connect. Run `pw.sh <run> click '[data-id=connect]'`, then `wait-text.sh <run> '[data-page=car]' 'AP assist' 20000`. The Car tab shows `AP assist` and, with firmware 0.6.0 on the mock, `Tesla Model Y`.
- **TSL6.** Tap Connect, type the password, tap OK. Run `pw.sh <run> click '[data-id=connect]'`, `pw.sh <run> fill .dlg-input 1234`, `pw.sh <run> click .dlg-btn.primary`, then `wait-text.sh <run> '[data-page=car]' 'Battery' 8000`.
- **Disconnect.** Run `pw.sh <run> click '[data-id=tab-me]'`, `pw.sh <run> click '[data-page=device] [data-id=disconnect]'`, then `wait-text.sh <run> '[data-page=device] [data-id=connect]' 'Connect'`.
- **Proof.** Run `pw.sh <run> screenshot --filename=evidence/connected.png`. The screenshot shows the Car tab with its rows.

## Gotchas

- The board connect takes about 2 s on the mock. Wait up to 20 s, as `test/h2-ui.mjs` does.
- `&pair` adds a pairing delay and `&nopair` makes the pairing fail. Use them only for those journeys.
