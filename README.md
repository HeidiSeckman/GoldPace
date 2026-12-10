# GoldPace — Wipe Cost & Gold-Per-Hour Pacing HUD

**GoldPace** is a lightweight, zero-polling *World of Warcraft* add-on that tracks your live session net gold, calculates real-time gold-per-hour pacing, and shows how many full armor repairs your current purse can cover.

## Key Features
* **Zero-Polling Event Architecture:** Updates strictly on `PLAYER_MONEY` and `MERCHANT_SHOW` with zero `OnUpdate` frame loops.
* **Live Gold-Per-Hour Pacing:** Tracks session profit or wipe loss from your starting gold and calculates hourly pacing automatically.
* **Full-Repair Buffer Readout:** Reads your repair bill whenever you visit a vendor and calculates how many full repairs your current gold can cover.
* **Saved Position & Lock State:** Drag the HUD anywhere on screen and lock it in place (`GoldPaceDB` persistence across sessions).

## Slash Commands & Controls
* `/gp` — Toggle the GoldPace HUD window on or off.
* **Reset Session** — Zeroes out your starting gold and session timer before a raid night or farming run.
* **Lock / Unlock** — Toggles frame dragging.

## License
MIT License — Copyright (c) 2026 Heidi Seckman.
