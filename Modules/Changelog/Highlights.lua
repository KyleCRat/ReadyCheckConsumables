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
    ["12.1.7-31"] = function()
        return {
            {
                title = "Vantus Runes for Kith'ix",
                body = "Use either rank of Vantus Rune: Tides from your Vantus button or the RCC Vantus macro."
                    .. " The Raid Status Frame shows who has the Kith'ix buff.",
                controls = {
                    settingsButton("Macro settings", "macros"),
                },
            },
        }
    end,
}
