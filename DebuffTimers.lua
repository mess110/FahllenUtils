local ADDON, ns = ...

-- With the debuff frame's Icon Wrap set to Up in Edit Mode, the game also moves the
-- timers above the icons. This keeps them below, as they are with Icon Wrap set to Down.

-- Each debuff's slot has room for the icon and its timer, so only their places inside
-- the slot change. The rows stay where the game put them.
local function place(container, auras, below)
    if not (container.isHorizontal and container.addIconsToTop) then return end
    local iconPoint = below and "TOP" or "BOTTOM"
    local timerSide = below and "BOTTOM" or "TOP"
    for _, aura in ipairs(auras) do
        aura.Icon:ClearAllPoints()
        aura.Icon:SetPoint(iconPoint, aura, iconPoint)
        aura.Duration:ClearAllPoints()
        aura.Duration:SetPoint(iconPoint, aura.Icon, timerSide)
    end
end

local function getContainer()
    local container = DebuffFrame and DebuffFrame.AuraContainer
    return container and container.UpdateGridLayout and container
end

-- On unless it was turned off.
local function isEnabled() return not ns.db.debuffTimersAbove end

table.insert(ns.options, {
    label = "Keep debuff timers below the icons",
    description = "Only matters when the debuff frame's Icon Wrap is set to Up in Edit Mode.",
    get = isEnabled,
    set = function(on)
        ns.db.debuffTimersAbove = not on or nil
        local container = getContainer()
        if container then place(container, DebuffFrame.auraFrames or {}, on) end
    end,
})

table.insert(ns.onLogin, function()
    local container = getContainer()
    if not container then return end
    -- The game redoes the layout whenever debuffs or Edit Mode settings change.
    hooksecurefunc(container, "UpdateGridLayout", function(self, auras)
        if isEnabled() then place(self, auras, true) end
    end)
    if isEnabled() then place(container, DebuffFrame.auraFrames or {}, true) end
end)
