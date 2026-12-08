# User test: a new user's first day

Run on a fresh simulator with `box run`, then drive it with `box ui`. Every step must pass.

1. Open the app. The hero says "4 habits left today" and "Start your streak today".
2. Tap "Morning run". The hero says "3 habits left today"; the run row shows a check.
3. Tap "Read", "Meditate" and "Drink water". The hero says "Day closed. Nice work" and the ring shows 4/4.
4. Tap "Reset today". The hero is back to "4 habits left today".
5. Check two habits, close the app and open it again. The two checks are still there.

Report: one line per step (pass or fail with what was on screen), then a one-line summary.
