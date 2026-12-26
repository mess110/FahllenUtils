local ADDON, ns = ...

local ROW_HEIGHT = 26
local WIDTH, HEIGHT = 500, 320
local window
local rows = {}

local function showRowTooltip(row)
    local entry = row.entry
    GameTooltip:SetOwner(row, "ANCHOR_RIGHT")
    GameTooltip:AddLine(entry.name)
    GameTooltip:AddLine(ns.ColorName(entry))
    if entry.remaining > 0 then
        GameTooltip:AddLine("Ready on " .. date("%a %d %b, %H:%M", entry.expires), 1, 1, 1)
    else
        GameTooltip:AddLine("Ready now", 0.25, 1, 0.25)
        if entry.isCurrent and entry.recipe then
            GameTooltip:AddLine(ns.CanCraftNow(entry.recipe) and "Click to make it"
                or "Click to open the profession, then click again to make it", 0.6, 0.6, 0.6)
        end
    end
    GameTooltip:Show()
end

local function createRow(index)
    local row = CreateFrame("Button", nil, window.content)
    row:SetHeight(ROW_HEIGHT)
    row:SetPoint("TOPLEFT", 0, -(index - 1) * ROW_HEIGHT)
    row:SetPoint("RIGHT")
    row:SetHighlightTexture("Interface\\QuestFrame\\UI-QuestTitleHighlight", "ADD")
    row:SetScript("OnClick", function(self) ns.CraftEntry(self.entry) end)
    row:SetScript("OnEnter", showRowTooltip)
    row:SetScript("OnLeave", function() GameTooltip:Hide() end)

    local stripe = row:CreateTexture(nil, "BACKGROUND")
    stripe:SetAllPoints()
    stripe:SetColorTexture(1, 1, 1, index % 2 == 0 and 0.05 or 0)

    row.icon = row:CreateTexture(nil, "ARTWORK")
    row.icon:SetSize(20, 20)
    row.icon:SetPoint("LEFT", 4, 0)

    row.character = row:CreateFontString(nil, "ARTWORK", "GameFontHighlight")
    row.character:SetPoint("LEFT", 32, 0)
    row.character:SetWidth(140)
    row.character:SetJustifyH("LEFT")
    row.character:SetWordWrap(false)

    row.time = row:CreateFontString(nil, "ARTWORK", "GameFontHighlight")
    row.time:SetPoint("RIGHT", -6, 0)
    row.time:SetWidth(95)
    row.time:SetJustifyH("RIGHT")

    row.name = row:CreateFontString(nil, "ARTWORK", "GameFontNormal")
    row.name:SetPoint("LEFT", row.character, "RIGHT", 6, 0)
    row.name:SetPoint("RIGHT", row.time, "LEFT", -6, 0)
    row.name:SetJustifyH("LEFT")
    row.name:SetWordWrap(false)
    return row
end

function ns.RefreshCooldownsWindow()
    if not window or not window:IsShown() then return end
    local list = ns.GetCooldownList()
    for index, entry in ipairs(list) do
        local row = rows[index] or createRow(index)
        rows[index] = row
        row.entry = entry
        row.icon:SetTexture(entry.icon or 134400) -- question mark
        row.character:SetText(ns.ColorName(entry))
        row.name:SetText(entry.name)
        row.time:SetText(ns.FormatRemaining(entry.remaining))
        row:Show()
    end
    for index = #list + 1, #rows do rows[index]:Hide() end
    window.content:SetHeight(math.max(1, #list * ROW_HEIGHT))
    window.empty:SetShown(#list == 0)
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
    title:SetText("Profession Cooldowns")

    local close = CreateFrame("Button", nil, window, "UIPanelCloseButton")
    close:SetPoint("TOPRIGHT", -3, -3)

    local scroll = CreateFrame("ScrollFrame", nil, window, "UIPanelScrollFrameTemplate")
    scroll:SetPoint("TOPLEFT", 10, -40)
    scroll:SetPoint("BOTTOMRIGHT", -32, 12)
    window.content = CreateFrame("Frame", nil, scroll)
    window.content:SetSize(WIDTH - 42, 1)
    scroll:SetScrollChild(window.content)

    window.empty = window:CreateFontString(nil, "ARTWORK", "GameFontDisable")
    window.empty:SetPoint("CENTER")
    window.empty:SetWidth(WIDTH - 80)
    window.empty:SetText("No cooldowns yet.\n\nLog in once on each character with a profession cooldown and it will show up here.")

    local elapsed = 0
    window:SetScript("OnUpdate", function(_, delta)
        elapsed = elapsed + delta
        if elapsed >= 1 then
            elapsed = 0
            ns.RefreshCooldownsWindow()
        end
    end)
    window:SetScript("OnShow", ns.RefreshCooldownsWindow)
end

function ns.ToggleCooldownsWindow()
    if not window then createWindow() end
    window:SetShown(not window:IsShown())
end
