# Changelog

## [Unreleased]

### Fixed

- Long profile lists open vertically centered again on Retail 12.1.7.
- Fixed a login error that could prevent settings profiles from loading when
  WoW omitted realm information. Realm profiles can use the last known realm
  for that character.

## [12.1.7-32] - 2026-12-02

### Fixed

- The Consumables Action Bar now remembers separate positions for the Gamepad
  preset and custom Edit Mode layouts. Copying or renaming a layout at its
  default position preserves the positions saved for other layouts.

## [12.1.7-31] - 2026-12-01

### Added

- Added support for World of Warcraft Retail 12.1.7.
- Added Vantus Rune support for The Unbinding of Kith'ix on personal buttons,
  in the managed Vantus macro, and on the Raid Status Frame.

### Fixed

- Fixed group chat reports when Blizzard's legacy API fallbacks are disabled.
- Fixed dragging Blizzard's ready-check dialog after switching from gamepad
  back to mouse and keyboard.
- Prevented a possible Lua error when applying the Consumables Action Bar's
  frame strata.
