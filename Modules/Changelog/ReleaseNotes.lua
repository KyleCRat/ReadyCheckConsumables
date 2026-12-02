-- Generated from CHANGELOG.md; do not edit by hand.
local _, addon = ...

addon.ReleaseNotes = {
    version = "12.1.7-31",
    date = "2026-12-01",
    notes = {
        { kind = "heading", text = "Added" },
        { kind = "bullet", text = "Added support for World of Warcraft Retail 12.1.7." },
        { kind = "bullet", text = "Added Vantus Rune support for The Unbinding of Kith'ix on personal buttons, in the managed Vantus macro, and on the Raid Status Frame." },
        { kind = "heading", text = "Fixed" },
        { kind = "bullet", text = "Fixed group chat reports when Blizzard's legacy API fallbacks are disabled." },
        { kind = "bullet", text = "Fixed dragging Blizzard's ready-check dialog after switching from gamepad back to mouse and keyboard." },
        { kind = "bullet", text = "Prevented a possible Lua error when applying the Consumables Action Bar's frame strata." },
    },
}
