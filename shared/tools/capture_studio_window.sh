#!/usr/bin/env bash
# Record ONLY the Roblox Studio window (not the full display), so other apps can't enter the take.
# Usage: shared/tools/capture_studio_window.sh <out.mov> [seconds=60]
# Start Play in Studio first, then run this. Requires the swift toolchain (xcode-select).
set -euo pipefail
OUT="${1:?output .mov path}"; SECS="${2:-60}"
WIN_ID=$(swift -e '
import CoreGraphics
let list = CGWindowListCopyWindowInfo([.optionAll], kCGNullWindowID) as! [[String: Any]]
var best = (0, 0.0)
for w in list where (w[kCGWindowOwnerName as String] as? String) == "Roblox Studio" {
  let name = (w[kCGWindowName as String] as? String) ?? ""
  guard name.contains(".rbxl") else { continue }   // main document window only
  let b = w[kCGWindowBounds as String] as! [String: Double]
  let area = b["Width"]! * b["Height"]!
  if area > best.1 { best = (w[kCGWindowNumber as String] as! Int, area) }
}
print(best.0)')
if [ "$WIN_ID" = "0" ]; then echo "No Roblox Studio document window found" >&2; exit 1; fi
osascript -e 'tell application "Roblox Studio" to activate' >/dev/null 2>&1 || true
screencapture -x -l "$WIN_ID" -v -V "$SECS" "$OUT"
echo "window=$WIN_ID out=$OUT"
