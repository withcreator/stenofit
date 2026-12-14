#!/bin/bash
set -eu
device=$1
mkdir -p review/redesign
# Flutter shares the generated integration test entry point across targets.
# Run this script separately from other integration suites.
stamp=$(mktemp)
flutter test integration_test/review_test.dart -d "$device" -r expanded &
runner=$!
while kill -0 "$runner" 2>/dev/null; do
  container=$(xcrun simctl get_app_container "$device" fit.steno.stenofit data 2>/dev/null || true)
  if [[ -n "$container" && -d "$container/Documents/review" ]]; then
    cp -Rp "$container/Documents/review/" review/redesign/
  fi
  sleep 0.3
done
wait "$runner"
for mode in Light Dark; do
  for screen in welcome empty today member scheduled past compact explore library muscle locked unlocked detail equipment gear train guided classic complete progress awards pro settings long; do
    file="review/redesign/$mode-$screen.png"
    [[ "$file" -nt "$stamp" ]] || { echo "Missing new capture $file" >&2; exit 1; }
  done
done
echo "Verified 48 fresh captures"
