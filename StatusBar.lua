local ADDON, ns = ...

-- Hides "Status Bar 1" (its Edit Mode name): the experience, reputation or honor bar
-- that the game also brings up in battlegrounds. Status Bar 2 is left alone.

local hidden = CreateFrame("Frame")
hidden:Hide()

local originalParent

-- A hidden parent keeps the bar out of sight however often the game shows it again.
local function apply()
    local bar = MainStatusTrackingBarContainer
    if not bar or InCombatLockdown() then return end -- PLAYER_REGEN_ENABLED tries again
    if ns.db.hideStatusBar then
        if bar:GetParent() ~= hidden then
            originalParent = bar:GetParent()
            bar:SetParent(hidden)
        end
    elseif originalParent then
        bar:SetParent(originalParent)
        originalParent = nil
    end
end

table.insert(ns.options, {
    label = "Hide Status Bar 1",
    description = "The experience, reputation or honor bar, which also appears in battlegrounds.",
    get = function() return ns.db.hideStatusBar or false end,
    set = function(on)
        ns.db.hideStatusBar = on or nil
        apply()
        if InCombatLockdown() then ns.Print("Status Bar 1 will change when you leave combat.") end
    end,
})

table.insert(ns.onLogin, function()
    local frame = CreateFrame("Frame")
    frame:RegisterEvent("PLAYER_ENTERING_WORLD") -- also fires on entering a battleground
    frame:RegisterEvent("PLAYER_REGEN_ENABLED")
    frame:SetScript("OnEvent", apply)
    apply()
end)
