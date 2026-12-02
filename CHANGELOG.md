# Changelog

## [Unreleased]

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

## [12.1.5-29] - 2026-10-13

### Added

- Update highlights with settings you can change directly, a full changelog in
  Settings, and an account-wide option to turn future update popups off. Use
  `/changelog` to browse the latest notes from all participating addons.
- Added optional Invisibility Potion buttons to both personal displays, with
  preferred items, counts, and cooldowns. Supports all ranks of Hushed Zephyr,
  Silent Footfalls, and Void-Shrouded Tincture. Existing Tincture preferences
  move from Combat Potion to the new button.
- Added optional Glide buttons to both personal displays for Goblin Glider Kits
  and collected parasol toys, with preferred choices and cooldowns. Off by default.
- Chat Report settings now let you choose individual report types for automatic
  and manual reports, and toggle the bench-aware Everyone Ready announcement.

### Changed

- Consumables Frame buttons now use only the four open-event choices, without
  a separate Enabled column. Previously disabled buttons remain unchecked, and
  update highlights offer the same event choices.
