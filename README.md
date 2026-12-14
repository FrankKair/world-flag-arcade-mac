# World Flag Arcade for macOS

[![CI](https://github.com/FrankKair/world-flag-arcade-mac/actions/workflows/ci.yml/badge.svg?branch=main)](https://github.com/FrankKair/world-flag-arcade-mac/actions/workflows/ci.yml)

<img src="assets/screenshot-swift-ui.png" width="60%" alt="World Flag Arcade flag selection screen"/>

Match all 197 countries with their flags and capitals in one uninterrupted streak to win.

## How to play

1. Click a flag or press **1–4** in reading order from top left to bottom right.
2. Type the capital and press **Return** or click **Submit Capital**. The game ignores case, accents, spaces and punctuation. It also accepts selected alternative spellings and capitals.
3. Get both answers right to earn one point and advance automatically. Countries you complete won't repeat during the streak.

A wrong flag or capital resets your streak. Review the correct flag and listed capital, then click **Continue** or press **Return** to start a new streak.

The header shows your progress and your best streak. Your best is shared across windows and saved between launches.

## Requirements

- macOS 14 (Sonoma) or later
- Xcode Command Line Tools (`xcode-select --install`)

## Build and run

From the project directory, run the following command to build and launch the game.

```sh
swift run
```

## Run the tests

The tests use XCTest. If the standalone Command Line Tools report `no such module 'XCTest'`, install Xcode and select it under **Xcode → Settings → Locations → Command Line Tools**.

```sh
swift test
```
