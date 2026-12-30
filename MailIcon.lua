local ADDON, ns = ...

-- Lets the minimap's "you have mail" icon be moved anywhere on screen.
-- Merged from the MailIconMover addon.

-- Known names of the mail indicator across client flavors. The first one that
-- exists wins.
local CANDIDATES = {
    "MiniMapMailFrame",                        -- classic-era clients
    "MinimapCluster.IndicatorFrame.MailFrame", -- modern clients
    "MinimapCluster.MailFrame",
    "MiniMapMailIcon",
}

local HINT = "Shift-drag to move. Shift-right-click to reset."

-- x, y: center of the icon in UIParent coordinates; nil = Blizzard position
-- locked: Shift-dragging and Shift-right-clicking the icon do nothing
local db
local frame
local original -- { parent, points = { {GetPoint(i)}, ... } }
local applying = false
local dragging = false

local function Resolve(path)
    local obj = _G
    for part in path:gmatch("[^%.]+") do
        if type(obj) ~= "table" then return nil end
        obj = obj[part]
    end
    if type(obj) == "table" and obj.GetObjectType then
        -- If we found a texture, move the frame that holds it instead.
        if obj:GetObjectType() == "Texture" then
            obj = obj:GetParent()
        end
        return obj
    end
end

local function FindFrame()
    for _, path in ipairs(CANDIDATES) do
        local f = Resolve(path)
        if f then return f end
    end
end

local function SaveOriginal()
    original = { parent = frame:GetParent(), points = {} }
    for i = 1, frame:GetNumPoints() do
        original.points[i] = { frame:GetPoint(i) }
    end
end

local function Apply()
    if not frame or applying or dragging then return end
    applying = true
    if db.x then
        -- Reparent so the icon is no longer driven by the minimap's layout
        -- (and stays visible even if the minimap cluster is moved or hidden).
        if frame:GetParent() ~= UIParent then
            frame:SetParent(UIParent)
        end
        frame:SetFrameStrata("MEDIUM")
        -- Offsets are in the frame's own scale, so convert from UIParent's.
        local ratio = UIParent:GetEffectiveScale() / frame:GetEffectiveScale()
        frame:ClearAllPoints()
        frame:SetPoint("CENTER", UIParent, "BOTTOMLEFT", db.x * ratio, db.y * ratio)
    end
    applying = false
end

local function Restore()
    if not frame or not original then return end
    applying = true
    frame:SetParent(original.parent)
    frame:ClearAllPoints()
    for _, p in ipairs(original.points) do
        frame:SetPoint(unpack(p))
    end
    applying = false
    if original.parent and original.parent.Layout then
        original.parent:Layout()
    end
end

local function Reset()
    db.x, db.y = nil, nil
    Restore()
    ns.Print("Mail icon position reset.")
end

local function SaveCenter()
    local cx, cy = frame:GetCenter()
    local ratio = frame:GetEffectiveScale() / UIParent:GetEffectiveScale()
    db.x, db.y = cx * ratio, cy * ratio
end

local function Hook()
    frame:EnableMouse(true)
    frame:SetMovable(true)
    frame:SetClampedToScreen(true)
    frame:RegisterForDrag("LeftButton")

    -- Only move while Shift is held, so the icon can't be dragged by accident.
    frame:HookScript("OnDragStart", function(self)
        if db.locked or not IsShiftKeyDown() then return end
        dragging = true
        self:StartMoving()
    end)
    frame:HookScript("OnDragStop", function(self)
        if not dragging then return end
        self:StopMovingOrSizing()
        self:SetUserPlaced(false)
        dragging = false
        SaveCenter()
        Apply()
    end)
    frame:HookScript("OnMouseUp", function(_, button)
        if button == "RightButton" and IsShiftKeyDown() and not db.locked then
            Reset()
        end
    end)
    -- Add the hint under Blizzard's "you have mail from..." tooltip.
    frame:HookScript("OnEnter", function(self)
        if not db.locked and GameTooltip:IsOwned(self) then
            GameTooltip:AddLine(HINT, 0.5, 0.5, 0.5)
            GameTooltip:Show()
        end
    end)
    frame:HookScript("OnShow", Apply)
    -- Blizzard re-anchors the icon on layout updates; put it back afterwards.
    hooksecurefunc(frame, "SetPoint", function() if not applying then Apply() end end)
    hooksecurefunc(frame, "SetParent", function() if not applying then Apply() end end)
end

local function Init()
    if frame then return true end
    frame = FindFrame()
    if not frame then return false end
    SaveOriginal()
    Hook()
    Apply()
    return true
end

local function TryInit(attempt)
    if Init() then return end
    attempt = (attempt or 0) + 1
    if attempt <= 10 then
        C_Timer.After(1, function() TryInit(attempt) end)
    else
        ns.Print("Could not find the mail icon.")
    end
end

table.insert(ns.options, {
    label = "Allow moving the mail icon",
    description = "Shift-drag moves it, Shift-right-click resets it. Turn off to lock it where it is.",
    get = function() return not db.locked end,
    set = function(on) db.locked = not on or nil end,
})

table.insert(ns.onLogin, function()
    ns.db.mailIcon = ns.db.mailIcon or {}
    db = ns.db.mailIcon

    -- The old addon is still installed and running: take over its position, and leave
    -- the icon to it for this session so the two don't fight over it.
    if MailIconMoverDB then
        db.x, db.y = MailIconMoverDB.x, MailIconMoverDB.y
        ns.Print("Copied your mail icon position. You can now remove the MailIconMover addon.")
        return
    end

    SLASH_FAHLLENUTILSMAIL1 = "/mim"
    SLASH_FAHLLENUTILSMAIL2 = "/mailiconmover"
    SlashCmdList.FAHLLENUTILSMAIL = function(input)
        if (input or ""):match("^%s*reset%s*$") then
            if Init() then Reset() end
        else
            ns.Print(HINT .. " /mim reset also resets it.")
        end
    end
    TryInit()
end)
