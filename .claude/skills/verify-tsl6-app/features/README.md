# TSL6 app verification map

This folder is the recipe source for the user-facing features of the TSL6 web app. Read this index, then the feature file, then drive with the helpers of `../SKILL.md`.

## Baseline preconditions

- Start a run with `up.sh <run>` (mock board) or `up.sh <run> mock` (mock TSL6 module). Each run has its own server, browser session and folder.
- `doctor.sh <run>` prints `ok`.
- The app is on the Device tab and not connected. Nothing else holds state: the mocks start fresh on each page load, and each run has a fresh browser profile.

## Driving conventions

- Start each recipe from the baseline unless its preconditions say otherwise. A `goto` of the app URL (`pw.sh <run> reload`) gives a fresh mock.
- Use the `data-id`, `data-row` and `data-page` handles. Not text positions, not snapshot refs.
- After each tap that changes state, wait for the new state with `wait-text.sh`. No fixed sleeps.
- Read with `eval`. Never set state with it.

## Proof and skip reporting

- Capture the action and the state after it: a screenshot and the page text, in `evidence/`.
- A Save proof opens the saved file. A settings proof reads the value back on a second view.
- Name the feature file and the journey with each proof.
- When a journey cannot run, report the command, the output and the missing precondition. Never report a journey as passed through another path.

## Feature entry contract

Each feature file has an H1 title and one paragraph on what the user sees, then these four H2 sections in this order: `Sub-features`, `How to get to it (user POV)`, `Driving it with verify-tsl6-app`, `Gotchas`.

## Features

- [Connect](./connect.md) connects to the mock board or the mock TSL6 module.
- [Capture](./capture.md) records Vehicle CAN on the board, marks the steps, and saves the candump file.
- [Settings](./settings.md) changes a scroll setting and reads it back on the Board page.
- [Board page](./board.md) shows the board mode and asks for a confirm before Active.
