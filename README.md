# Panda's Quest

A 2D side-scrolling platformer built in Lua for the [TIC-80](https://tic80.com/) fantasy console, developed for the CS114 Fundamentals of Programming course at NUST IGIS. Inspired by classic platformers like Super Mario, players guide a panda through two levels — collecting coins, opening chests, defeating enemies, and reaching a portal to win.

## Gameplay

- **Movement:** Arrow keys (left/right), double jump (up)
- **Attack:** Z key, melee combo with a defined attack range
- **Health:** 5-point health system — reach zero and it's game over
- **Scoring:** Coins (+10 pts), chests (+50 pts), defeated enemies (+50 pts)
- **Win condition:** Reach the blue portal at the end of the level
- **Levels:**
  - *Level 1 — Looks Can Be Deceiving:* introduces core mechanics with 3 enemies and 3 coins
  - *Level 2 — Hidden Depths:* increases difficulty with varied enemy placement and layout

Enemies use a pursuit AI with collision avoidance (0.5px/frame movement, 30px detection radius). Physics runs on a fixed timestep with gravity (0.3) and tile-based collision detection.

## Folder Structure

```
Semester Project/
├── docs/                          # Report and presentation
│   ├── Panda's_Quest.pptx
│   ├── REPORT SEMESTER PROJECT FOP.docx
│   └── REPORT SEMESTER PROJECT FOP.pdf
├── game and code editor/          # TIC-80 engine
│   ├── tic80.exe
│   └── Panda's_Quest - Shortcut
├── Panda's_Quest.lua               # Game source code
├── Gameplay_level_1_and_2.mp4      # Gameplay demo video
└── README.md
```

## How to Run

1. Open the `game and code editor` folder and launch **`tic80.exe`** (the TIC-80 fantasy console).
2. Inside TIC-80, load the cartridge/game — either open `Panda's_Quest.lua` directly from TIC-80's console, or use the `Panda's_Quest - Shortcut` if it points to a pre-configured cart.
3. Once loaded, press **Run** (or the TIC-80 run command) to start the game.
4. Use the controls listed above to play.

> TIC-80 games are typically loaded from within its own editor rather than run standalone — if double-clicking the `.lua` file doesn't launch the game, open TIC-80 first and load the file from its console.

## Requirements

- TIC-80 Fantasy Console (v1.0), included in this repo under `game and code editor/`
- Lua 5.3 (bundled with TIC-80 — no separate install needed)

## Technical Notes

- **Engine:** TIC-80's built-in sprite/map rendering and input handling
- **Language:** Lua 5.3, chosen for native TIC-80 compatibility and a lightweight memory footprint (≤256KB heap)
- **Performance:** ~60 FPS on Level 1, ~58 FPS on Level 2; memory usage 148–152KB; load times 1.2–1.4s
- **Assets:** 14 sprites (8x8px), 2 tilemaps (30x17), 5 UI screens (240x136) — 6-state panda sprite set, animated coins/chests, three tile types

## Team

| Member | Role | Contributions |
|---|---|---|
| Furqan Shahid | Game Systems Engineer | Enemy AI & pathfinding, combat mechanics, physics systems, level design |
| Areesha Kamran | Gameplay Programmer | Player movement, health system, scoring system, documentation |
| Narmeen Fraz | Lead Artist & UI Designer | Character sprites, environmental assets, GUI/UX design, animations |

## Course Context

Developed for **CS114 – Fundamentals of Programming**, Institute of Geographical Information Systems (IGIS), NUST. Submitted May 24, 2025.

## Known Limitations / Future Work

- Sound effects were planned but not implemented due to time constraints
- Currently limited to two levels; multiplayer and advanced mechanics were out of scope for this iteration