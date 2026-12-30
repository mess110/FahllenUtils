local ADDON, ns = ...

local ROW_HEIGHT = 26
local CONTENT_WIDTH = 458
local panel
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
    local row = CreateFrame("Button", nil, panel.content)
    row:SetHeight(ROW_HEIGHT)
    row:SetPoint("TOPLEFT", 0, -(index - 1) * ROW_HEIGHT)
    row:SetPoint("TOPRIGHT", 0, -(index - 1) * ROW_HEIGHT)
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

function ns.RefreshCooldowns()
    if not panel or not panel:IsVisible() then return end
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
    panel.content:SetHeight(math.max(1, #list * ROW_HEIGHT))
    panel.empty:SetShown(#list == 0)
end

ns.AddTab("Cooldowns", function(tabPanel)
    panel = tabPanel

    local scroll = CreateFrame("ScrollFrame", nil, panel, "UIPanelScrollFrameTemplate")
    scroll:SetPoint("TOPLEFT")
    scroll:SetPoint("BOTTOMRIGHT", -22, 0)
    panel.content = CreateFrame("Frame", nil, scroll)
    panel.content:SetSize(CONTENT_WIDTH, 1)
    scroll:SetScrollChild(panel.content)

    panel.empty = panel:CreateFontString(nil, "ARTWORK", "GameFontDisable")
    panel.empty:SetPoint("CENTER")
    panel.empty:SetWidth(CONTENT_WIDTH - 40)
    panel.empty:SetText("No cooldowns yet.\n\nLog in once on each character with a profession cooldown and it will show up here.")

    local elapsed = 0
    panel:SetScript("OnUpdate", function(_, delta)
        elapsed = elapsed + delta
        if elapsed >= 1 then
            elapsed = 0
            ns.RefreshCooldowns()
        end
    end)
    panel:SetScript("OnShow", ns.RefreshCooldowns)
end)
