<div align="center">
  <img src="logo.png" alt="DartCounter Logo" width="160" />
  <h1>DartCounter</h1>
  <p>A fast, minimal dart score tracker for iPhone — built with SwiftUI.</p>

  ![Swift](https://img.shields.io/badge/Swift-5.0-F05138?style=flat&logo=swift&logoColor=white)
  ![SwiftUI](https://img.shields.io/badge/SwiftUI-iOS%2017.5%2B-0A84FF?style=flat&logo=apple&logoColor=white)
  ![Platform](https://img.shields.io/badge/Platform-iPhone-lightgrey?style=flat&logo=apple)
  ![License](https://img.shields.io/badge/License-MIT-green?style=flat)
  ![Status](https://img.shields.io/badge/Status-Active-brightgreen?style=flat)
</div>

---

## Overview

DartCounter is a personal dart scoring app designed for real game nights — no fluff, just fast input and clean scores. Supports 1–4 players, 301 and 501 game modes, and a smart keyboard for logging singles, doubles, triples, bull, and bullseye in seconds.

## Screenshots

> _Coming soon — run on device to see the dark UI in action._

## Features

- **1–4 players** with color-coded score cards
- **301 / 501** game modes
- **Per-dart input** — singles, doubles, triples, bull (25), bullseye (50), and misses
- **Bust detection** — auto-reverts the turn and highlights the bad round
- **Winner screen** — rounds played, total darts thrown, average score per round
- **No ads, no tracking, no accounts** — fully offline and private

## Tech Stack

| Layer | Technology |
|---|---|
| Language | Swift 5.0 |
| UI Framework | SwiftUI |
| State Management | `ObservableObject` / `@Published` |
| Persistence | None (in-memory only) |
| Minimum Target | iOS 17.5 |

## Project Structure

```
DartCounter/
├── DartCounterApp.swift   # App entry point
├── ContentView.swift      # Root navigation / transitions
├── GameState.swift        # Game logic, models, bust detection
├── SetupView.swift        # Player setup & game type picker
├── GameView.swift         # Active game screen
├── DartKeyboard.swift     # Score input keyboard
├── WinnerView.swift       # End screen with stats
└── Item.swift             # Color theme definitions
```

## Getting Started

1. Clone the repo
   ```bash
   git clone https://github.com/WilleGyr/DartCounter.git
   ```
2. Open `DartCounter.xcodeproj` in Xcode
3. Select your iPhone as the run target
4. Build & run (`⌘R`)

> Requires Xcode 15+ and an Apple Developer account for device deployment.

## Game Rules

- Players take turns throwing **3 darts per round**
- Each dart is logged individually (multiplier + segment)
- Score counts **down** from the starting value (301 or 501)
- A round that would take the score **below zero** is a **bust** — the turn is cancelled
- First player to reach exactly **0** wins

## License

MIT — do whatever you want with it.
