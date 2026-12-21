#!/usr/bin/env bash
# Clicks an element that should download a file, the way a user taps a Save button.
# Saves the download as evidence/<name> and prints {"download": <file name or null>, "toast": <toast text>}.
# Exit 0 in both cases: "no download" is a result to report, not a broken helper.
#   click-save.sh <run> <css selector> <name>
source "$(dirname "$0")/lib.sh"
run_name "${1:-}"; SEL="${2:?selector}"; NAME="${3:?name}"
[[ "$NAME" =~ ^[A-Za-z0-9._-]+$ ]] || { echo "name: letters, digits, dot, dash, underscore" >&2; exit 2; }
OUT_FILE="$RUN_DIR/evidence/$NAME"; rm -f "$OUT_FILE"
pw --raw run-code "async page => {
  const dl = page.waitForEvent('download', { timeout: 3000 }).then(d => d, () => null);
  await page.locator($(node -p 'JSON.stringify(process.argv[1])' "$SEL")).click();
  // The toast keeps its old text when it hides. Read it only while it shows, right after the tap.
  await page.waitForTimeout(300);
  const toast = await page.locator('#toast.show').textContent({ timeout: 500 }).catch(() => '');
  const d = await dl;
  if (!d) return { download: null, toast };
  await d.saveAs($(node -p 'JSON.stringify(process.argv[1])' "$OUT_FILE"));
  return { download: d.suggestedFilename(), toast, saved: $(node -p 'JSON.stringify(process.argv[1])' "$OUT_FILE") };
}"
