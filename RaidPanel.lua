local ADDON, ns = ...

-- Lets the game's party and raid panel (markers, ready check, leave party) be moved.
-- The game keeps it at the left edge of the screen and collapses it by sliding all but
-- its arrow off that edge.

local HINT = "Shift-drag to move. Shift-right-click to reset."
local SLIDE = 200               -- how far the game slides the panel left to collapse it
local DEFAULT_Y = -140

-- x, y: top left corner of the open panel, from the top left of the screen; nil = game position
-- locked: Shift-dragging and Shift-right-clicking the panel do nothing
local db
local panel
local moving = false

-- The panel can't be touched in combat while protected frames, such as party frames
-- left in their default place, are attached to it.
local function isBlocked()
    return InCombatLockdown() and panel:IsProtected()
end

local function place(x, y, moved)
    local collapsed = panel.collapsed
    panel:ClearAllPoints()
    panel:SetPoint("TOPLEFT", UIParent, "TOPLEFT", x - (collapsed and SLIDE or 0), y)
    -- Away from the screen edge the collapsed part would still be on screen, so leave
    -- only the arrow visible and clickable.
    local tucked = moved and collapsed
    panel:SetHitRectInsets(tucked and SLIDE or 0, 0, 0, 0)
    panel.Background:SetAlpha(tucked and 0 or 1)
end

local function apply()
    if moving or not db.x then return end
    if isBlocked() then
        panel.Background:SetAlpha(1) -- the game just put it back at the edge
    else
        place(db.x, db.y, true)
    end
end

local function reset()
    if isBlocked() then
        ns.Print("The raid panel can't be moved in combat right now.")
        return
    end
    db.x, db.y = nil, nil
    place(0, DEFAULT_Y, false)
    ns.Print("Raid panel position reset.")
end

local function startMoving()
    if db.locked or not IsShiftKeyDown() then return end
    if isBlocked() then
        ns.Print("The raid panel can't be moved in combat right now.")
        return
    end
    moving = true
    panel:StartMoving()
end

local function stopMoving()
    if not moving then return end
    panel:StopMovingOrSizing()
    panel:SetUserPlaced(false)
    moving = false
    -- Keep the whole open panel on the screen.
    local x = panel:GetLeft() + (panel.collapsed and SLIDE or 0)
    local y = panel:GetTop() - UIParent:GetHeight()
    db.x = math.max(0, math.min(x, UIParent:GetWidth() - panel:GetWidth()))
    db.y = math.min(0, math.max(y, panel:GetHeight() - UIParent:GetHeight()))
    apply()
end

-- The panel's background and both arrows can be used to drag it.
local function addHandle(handle)
    handle:RegisterForDrag("LeftButton")
    handle:HookScript("OnDragStart", startMoving)
    handle:HookScript("OnDragStop", stopMoving)
    handle:HookScript("OnMouseUp", function(_, button)
        if button == "RightButton" and IsShiftKeyDown() and not db.locked then reset() end
    end)
end

local function addHint(arrow)
    arrow:HookScript("OnEnter", function(self)
        if db.locked then return end
        GameTooltip:SetOwner(self, "ANCHOR_RIGHT")
        GameTooltip:AddLine(HINT, 0.5, 0.5, 0.5)
        GameTooltip:Show()
    end)
    arrow:HookScript("OnLeave", function() GameTooltip:Hide() end)
end

table.insert(ns.options, {
    label = "Allow moving the party and raid panel",
    description = "Shift-drag the panel or its arrow. Shift-right-click resets it. Turn off to lock it.",
    get = function() return not db.locked end,
    set = function(on) db.locked = not on or nil end,
})

table.insert(ns.onLogin, function()
    ns.db.raidPanel = ns.db.raidPanel or {}
    db = ns.db.raidPanel

    panel = CompactRaidFrameManager
    if not (panel and panel.toggleButtonForward and panel.toggleButtonBack and panel.Background) then return end

    panel:SetMovable(true)
    addHandle(panel)
    for _, arrow in ipairs({ panel.toggleButtonForward, panel.toggleButtonBack }) do
        addHandle(arrow)
        addHint(arrow)
    end

    -- The game sets its own position each time the panel opens or closes.
    hooksecurefunc("CompactRaidFrameManager_Expand", apply)
    hooksecurefunc("CompactRaidFrameManager_Collapse", apply)

    local frame = CreateFrame("Frame")
    frame:RegisterEvent("PLAYER_REGEN_DISABLED") -- last chance to let go before combat
    frame:RegisterEvent("PLAYER_REGEN_ENABLED")
    frame:SetScript("OnEvent", function(_, event)
        if event == "PLAYER_REGEN_DISABLED" then stopMoving() else apply() end
    end)
    apply()
end)
