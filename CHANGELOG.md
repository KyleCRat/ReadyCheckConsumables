# Changelog

## [Unreleased]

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

## [12.1.5-30] - 2026-11-12

### Changed

- The Consumables Action Bar now defaults to Medium frame strata, matching
  Blizzard's action bars. A Frame Strata setting lets you adjust its layering.
- The changelog window now highlights the selected addon more clearly.
- Fleeting flasks and potions can now be right-clicked to prefer their regular
  rank-2 counterpart, even when you only have fleeting items. Matching fleeting
  items still take priority while available.
