local _, RCC = ...

RCC.ConsumableActionBarPosition = RCC.ConsumableActionBarPosition or {}

local Position = RCC.ConsumableActionBarPosition
local ActionBar = RCC.ConsumableActionBar
local Shared = RCC.ConsumableSettingsShared

local ELEMENT_KEY = ActionBar.ELEMENT_KEY
local PROFILE_POSITION = "consumablesActionBarPosition"
local LAYOUT_POSITIONS = "consumablesActionBarEditModePositions"
local DEFAULT_POSITION = {
    point = "CENTER",
    relPoint = "CENTER",
    x = 0,
    y = 0,
}

local VALID_POINTS = {
    TOPLEFT = true,
    TOP = true,
    TOPRIGHT = true,
    LEFT = true,
    CENTER = true,
    RIGHT = true,
    BOTTOMLEFT = true,
    BOTTOM = true,
    BOTTOMRIGHT = true,
}

local movementProvider
local initialized = false
local pendingPositions = {}
local pendingApply = false
local editModeActive = false
local movementProfileChanged = false

local function syncSettingsPages()
    Shared.SyncPages()
end

local function normalizeCoordinate(value, fallback)
    local number = tonumber(value)

    if
        not number
        or number ~= number
        or number == math.huge
        or number == -math.huge
    then
        return fallback or 0
    end

    return number
end

local function copyPosition(position)
    if type(position) ~= "table" then return nil end

    local point = VALID_POINTS[position.point] and position.point
        or DEFAULT_POSITION.point
    local relPoint = VALID_POINTS[position.relPoint] and position.relPoint
        or DEFAULT_POSITION.relPoint

    return {
        point = point,
        relPoint = relPoint,
        x = normalizeCoordinate(position.x, DEFAULT_POSITION.x),
        y = normalizeCoordinate(position.y, DEFAULT_POSITION.y),
    }
end

local function applyPosition(position)
    if InCombatLockdown() then
        pendingApply = true

        return false
    end

    pendingApply = false
    position = copyPosition(position) or copyPosition(DEFAULT_POSITION)

    local frame = ActionBar.frame

    frame:ClearAllPoints()
    frame:SetPoint(
        position.point,
        UIParent,
        position.relPoint,
        position.x,
        position.y
    )

    return true
end

local function getDatabase()
    return RCC.settingsDB
end

local function registerEllesmereUI()
    if not C_AddOns.IsAddOnLoaded("EllesmereUI") then return false end

    local EUI = _G.EllesmereUI

    if
        not EUI
        or not EUI.MakeUnlockElement
        or not EUI.RegisterUnlockElements
    then
        return false
    end

    local element = EUI.MakeUnlockElement({
        key = ELEMENT_KEY,
        label = "Consumables Action Bar",
        group = "Ready Check Consumables",
        order = 700,
        noResize = true,

        getFrame = function()
            return ActionBar.frame
        end,

        getSize = function()
            return ActionBar.frame:GetWidth(), ActionBar.frame:GetHeight()
        end,

        isHidden = function()
            return not ActionBar.ShouldShow()
        end,

        savePos = function(_, point, relativePoint, x, y)
            local db = getDatabase()

            if not db or movementProfileChanged then return end

            db:Set(
                PROFILE_POSITION,
                copyPosition({
                    point = point,
                    relPoint = relativePoint,
                    x = x,
                    y = y,
                })
            )

            local unlockActive = EUI.IsUnlockModeActive
                and EUI:IsUnlockModeActive()

            if not unlockActive then applyPosition(db:Get(PROFILE_POSITION)) end

            syncSettingsPages()
        end,

        loadPos = function()
            local db = getDatabase()

            return db and copyPosition(db:Get(PROFILE_POSITION))
        end,

        clearPos = function()
            local db = getDatabase()

            if db and not movementProfileChanged then
                db:ResetPath(PROFILE_POSITION)
            end

            syncSettingsPages()
        end,

        applyPos = function()
            local db = getDatabase()

            if not movementProfileChanged then
                applyPosition(db and db:Get(PROFILE_POSITION))
            end
        end,
    })

    EUI:RegisterUnlockElements({ element }, "ReadyCheckConsumables")

    if EUI.RegisterUnlockModeListener then
        EUI:RegisterUnlockModeListener(Position, function(active)
            if not active then
                movementProfileChanged = false
                RCC.Profiles.ApplyPending()
            end

            syncSettingsPages()
        end)
    end

    movementProvider = "ellesmereui"

    local db = getDatabase()

    applyPosition(db and db:Get(PROFILE_POSITION))

    return true
end

local function getPositionKey()
    if movementProvider == "editmode" then
        -- The name is unavailable until the server supplies the active layout.
        return LibStub("LibEditMode"):GetActiveLayoutName()
    end

    return PROFILE_POSITION
end

local function readPosition(key)
    local db = getDatabase()

    if not key or not db then return end
    if pendingPositions[key] then return pendingPositions[key] end

    if movementProvider == "editmode" then
        return db:Get(LAYOUT_POSITIONS, key)
    end

    return db:Get(PROFILE_POSITION)
end

local function writePosition(db, key, position)
    if movementProvider == "editmode" then
        db:Set(LAYOUT_POSITIONS, key, position)
    else
        db:Set(PROFILE_POSITION, position)
    end
end

local function copyLayoutPosition(db, sourceName, destinationName)
    local position = copyPosition(readPosition(sourceName))
    pendingPositions[destinationName] = nil
    db:Set(LAYOUT_POSITIONS, destinationName, position)
end

local function getCopySourceKey(name)
    -- LibEditMode passes Blizzard's localized preset name when copying a layout.
    if not name then return nil end
    if name == LAYOUT_STYLE_MODERN then return "Modern" end
    if name == LAYOUT_STYLE_CLASSIC then return "Classic" end
    if name == LAYOUT_STYLE_GAMEPAD then return "Gamepad" end

    return name
end

local function applyStoredPosition(key)
    if not key or movementProfileChanged then return false end

    return applyPosition(readPosition(key))
end

local function registerLibEditMode()
    local lib = LibStub("LibEditMode", true)

    if not lib then return false end

    lib:AddFrame(ActionBar.frame, function(_, layoutName, point, x, y)
        local db = getDatabase()

        if not db or not layoutName or movementProfileChanged then return end

        pendingPositions[layoutName] = nil
        db:Set(
            LAYOUT_POSITIONS,
            layoutName,
            copyPosition({
                point = point,
                relPoint = point,
                x = x,
                y = y,
            })
        )
        syncSettingsPages()
    end, {
        point = DEFAULT_POSITION.point,
        x = DEFAULT_POSITION.x,
        y = DEFAULT_POSITION.y,
    }, "Consumables Action Bar")

    movementProvider = "editmode"

    lib:RegisterCallback("enter", function()
        editModeActive = true
        syncSettingsPages()
    end)

    lib:RegisterCallback("exit", function()
        editModeActive = false
        movementProfileChanged = false
        RCC.Profiles.ApplyPending()
        syncSettingsPages()
    end)

    lib:RegisterCallback("layout", function(layoutName)
        applyStoredPosition(layoutName)
        syncSettingsPages()
    end)

    lib:RegisterCallback("create", function(layoutName, _, sourceLayoutName)
        local db = getDatabase()

        if not db or not layoutName or movementProfileChanged then return end

        copyLayoutPosition(db, getCopySourceKey(sourceLayoutName), layoutName)
    end)

    lib:RegisterCallback("rename", function(oldLayoutName, newLayoutName)
        local db = getDatabase()

        if
            not db
            or not oldLayoutName
            or not newLayoutName
            or oldLayoutName == newLayoutName
            or movementProfileChanged
        then
            return
        end

        copyLayoutPosition(db, oldLayoutName, newLayoutName)
        pendingPositions[oldLayoutName] = nil
        db:ResetPath(LAYOUT_POSITIONS, oldLayoutName)
    end)

    lib:RegisterCallback("delete", function(layoutName)
        local db = getDatabase()

        if db and layoutName and not movementProfileChanged then
            pendingPositions[layoutName] = nil
            db:ResetPath(LAYOUT_POSITIONS, layoutName)
        end
    end)

    return true
end

function Position.Initialize()
    if initialized then return movementProvider end

    initialized = true

    if registerEllesmereUI() then return movementProvider end

    registerLibEditMode()

    return movementProvider
end

function Position.GetMovementProvider()
    return movementProvider
end

function Position.IsMoving()
    if movementProvider == "ellesmereui" then
        local EUI = _G.EllesmereUI

        return EUI.IsUnlockModeActive and EUI:IsUnlockModeActive() or false
    end

    return editModeActive
end

function Position.DiscardPending()
    wipe(pendingPositions)
    pendingApply = false
    movementProfileChanged = Position.IsMoving()
end

function Position.GetCurrent()
    local key = getPositionKey()
    local position = copyPosition(readPosition(key))
        or copyPosition(DEFAULT_POSITION)

    return position, key ~= nil
end

function Position.SetCurrent(values)
    if type(values) ~= "table" then return false end

    local db = getDatabase()
    local key = getPositionKey()

    if not db or not key or movementProfileChanged then return false end

    local position = copyPosition(readPosition(key))
        or copyPosition(DEFAULT_POSITION)

    if values.point ~= nil then position.point = values.point end

    if values.relPoint ~= nil then position.relPoint = values.relPoint end

    if values.x ~= nil then position.x = values.x end

    if values.y ~= nil then position.y = values.y end

    position = copyPosition(position)

    if InCombatLockdown() then
        -- An input-style switch can change the layout before combat ends.
        pendingPositions[key] = position
        return false
    end

    pendingPositions[key] = nil
    writePosition(db, key, position)
    applyPosition(position)
    syncSettingsPages()

    return true
end

function Position.ResetCurrent()
    if InCombatLockdown() then return false end

    local db = getDatabase()
    local key = getPositionKey()

    if not db or not key or movementProfileChanged then return false end

    pendingPositions[key] = nil
    writePosition(db, key, nil)
    applyPosition(DEFAULT_POSITION)
    syncSettingsPages()

    return true
end

function Position.ApplyCurrent()
    return applyStoredPosition(getPositionKey())
end

function Position.ApplyPending()
    if InCombatLockdown() then return false end

    if next(pendingPositions) then
        local db = getDatabase()

        if not db then return false end

        for key, position in pairs(pendingPositions) do
            writePosition(db, key, position)
        end

        wipe(pendingPositions)
        local applied = Position.ApplyCurrent()
        syncSettingsPages()

        return applied
    end

    if pendingApply then return Position.ApplyCurrent() end

    return true
end
