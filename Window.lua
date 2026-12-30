local ADDON, ns = ...

-- The main window. Feature files add tabs to it with ns.AddTab; they show in the
-- order they were added, and the window always opens on the first one.

local WIDTH, HEIGHT = 500, 410
local tabs = {}
local window

-- create(panel) fills the tab the first time the window opens.
function ns.AddTab(title, create)
    tabs[#tabs + 1] = { title = title, create = create }
end

local function selectTab(selected)
    for _, tab in ipairs(tabs) do
        local active = tab == selected
        tab.panel:SetShown(active)
        tab.line:SetShown(active)
        tab.button:SetNormalFontObject(active and "GameFontNormal" or "GameFontDisable")
    end
end

local function createTab(tab, previous)
    local button = CreateFrame("Button", nil, window)
    button:SetNormalFontObject("GameFontNormal")
    button:SetHighlightFontObject("GameFontHighlight")
    button:SetText(tab.title)
    button:SetSize(button:GetFontString():GetStringWidth() + 20, 24)
    if previous then
        button:SetPoint("LEFT", previous.button, "RIGHT", 4, 0)
    else
        button:SetPoint("TOPLEFT", 8, -38)
    end
    button:SetScript("OnClick", function() selectTab(tab) end)
    tab.button = button

    tab.line = button:CreateTexture(nil, "ARTWORK")
    tab.line:SetColorTexture(1, 0.82, 0)
    tab.line:SetHeight(2)
    tab.line:SetPoint("BOTTOMLEFT", 6, 0)
    tab.line:SetPoint("BOTTOMRIGHT", -6, 0)

    tab.panel = CreateFrame("Frame", nil, window)
    tab.panel:SetPoint("TOPLEFT", 10, -70)
    tab.panel:SetPoint("BOTTOMRIGHT", -10, 12)
    tab.panel:Hide()
    tab.create(tab.panel)
end

local function createWindow()
    window = CreateFrame("Frame", "FahllenUtilsWindow", UIParent, "BackdropTemplate")
    window:Hide()
    window:SetSize(WIDTH, HEIGHT)
    window:SetFrameStrata("HIGH")
    window:SetToplevel(true)
    window:SetClampedToScreen(true)
    window:SetBackdrop({
        bgFile = "Interface\\Tooltips\\UI-Tooltip-Background",
        edgeFile = "Interface\\Tooltips\\UI-Tooltip-Border",
        edgeSize = 16,
        insets = { left = 4, right = 4, top = 4, bottom = 4 },
    })
    window:SetBackdropColor(0.05, 0.05, 0.07, 0.95)
    window:SetBackdropBorderColor(0.5, 0.5, 0.5)
    tinsert(UISpecialFrames, "FahllenUtilsWindow") -- Escape closes it

    local pos = ns.db.windowPosition
    if pos then
        window:SetPoint(pos[1], UIParent, pos[2], pos[3], pos[4])
    else
        window:SetPoint("CENTER")
    end
    window:EnableMouse(true)
    window:SetMovable(true)
    window:RegisterForDrag("LeftButton")
    window:SetScript("OnDragStart", window.StartMoving)
    window:SetScript("OnDragStop", function(self)
        self:StopMovingOrSizing()
        local point, _, relativePoint, x, y = self:GetPoint()
        ns.db.windowPosition = { point, relativePoint, x, y }
    end)

    local title = window:CreateFontString(nil, "ARTWORK", "GameFontNormalLarge")
    title:SetPoint("TOPLEFT", 14, -13)
    title:SetText(ADDON)

    local close = CreateFrame("Button", nil, window, "UIPanelCloseButton")
    close:SetPoint("TOPRIGHT", -3, -3)

    for index, tab in ipairs(tabs) do createTab(tab, tabs[index - 1]) end
end

function ns.ToggleWindow()
    if not window then createWindow() end
    if not window:IsShown() then selectTab(tabs[1]) end
    window:SetShown(not window:IsShown())
end
