local ADDON, ns = ...

-- Fades out the menu bar and the bag bar until the mouse is over them.
-- Only their transparency changes, so this is safe in combat.

local FADE_IN, FADE_OUT = 0.15, 0.3 -- seconds
local LINGER = 0.5                  -- seconds to stay visible after the mouse leaves
local BORDER = 8                    -- the bars' border art reaches this far outside them

local BARS = {
    { key = "menu", frame = "MicroMenu", label = "Auto-hide the menu bar",
        description = "Hides the character, talents, quest log and other menu buttons until you hover over them." },
    { key = "bags", frame = "BagsBar", label = "Auto-hide the bag bar",
        description = "Hides the bag buttons until you hover over them." },
}

local driver = CreateFrame("Frame")
driver:Hide()

local function setAlpha(bar, alpha)
    if bar.alpha ~= alpha then
        bar.alpha = alpha
        _G[bar.frame]:SetAlpha(alpha)
    end
end

local function shouldShow(frame)
    if EditModeManagerFrame and EditModeManagerFrame:IsShown() then return true end
    -- The game lends the menu to other frames, such as the vehicle bar. Leave it visible there.
    local parent = frame:GetParent()
    if parent ~= UIParent and parent ~= MicroMenuContainer then return true end
    return frame:IsMouseOver(BORDER, -BORDER, -BORDER, BORDER)
end

driver:SetScript("OnUpdate", function(_, elapsed)
    for _, bar in ipairs(BARS) do
        local frame = _G[bar.frame]
        if frame and ns.db.hoverBars[bar.key] then
            local alpha = bar.alpha or 1
            if shouldShow(frame) then
                bar.linger = LINGER
                setAlpha(bar, math.min(1, alpha + elapsed / FADE_IN))
            elseif (bar.linger or 0) > 0 then
                bar.linger = bar.linger - elapsed
            else
                setAlpha(bar, math.max(0, alpha - elapsed / FADE_OUT))
            end
        end
    end
end)

local function update()
    local any = false
    for _, bar in ipairs(BARS) do
        if ns.db.hoverBars[bar.key] then
            any = true
        elseif _G[bar.frame] and bar.alpha then
            setAlpha(bar, 1)
        end
    end
    driver:SetShown(any)
end

for _, bar in ipairs(BARS) do
    table.insert(ns.options, {
        label = bar.label,
        description = bar.description,
        get = function() return ns.db.hoverBars[bar.key] or false end,
        set = function(on)
            ns.db.hoverBars[bar.key] = on or nil
            update()
        end,
    })
end

table.insert(ns.onLogin, function()
    ns.db.hoverBars = ns.db.hoverBars or {}
    update()
end)
