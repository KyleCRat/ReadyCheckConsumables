local _, RCC = ...

-- Curate a few useful changes, not a second full changelog. Keep the release
-- key aligned with the generated notes; unmatched releases simply have no cards.
local function settingsButton(text, destination)
    return {
        type = "button",
        options = {
            text = text,

            onClick = function()
                return RCC.OpenSettings(
                    RCC.settingsCategories[destination]:GetID()
                )
            end,
        },
    }
end

RCC.ChangelogHighlights = {
    ["12.1.7-32"] = function()
        return {
            {
                title = "Action Bar positions for Gamepad and custom layouts",
                body = "Move the Consumables Action Bar in Blizzard Edit Mode to save its position for the active layout."
                    .. " For exact placement, adjust the anchor and X/Y offsets in Action Bar settings.",
                controls = {
                    settingsButton("Action Bar settings", "actionBar"),
                },
            },
        }
    end,
}
