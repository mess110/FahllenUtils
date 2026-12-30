local ADDON, ns = ...

-- One checkbox per entry in ns.options. Feature files add theirs as
-- { label, description, get = function() return bool end, set = function(on) end }.

local ROW_HEIGHT = 46
local boxes = {}

function ns.RefreshOptions()
    for _, box in ipairs(boxes) do box:SetChecked(box.option.get()) end
end

local function createRow(panel, option, index)
    local box = CreateFrame("CheckButton", nil, panel, "UICheckButtonTemplate")
    box:SetSize(26, 26)
    box:SetPoint("TOPLEFT", 4, -4 - (index - 1) * ROW_HEIGHT)
    box:SetScript("OnClick", function(self) option.set(self:GetChecked() and true or false) end)
    box.option = option
    boxes[index] = box

    local label = panel:CreateFontString(nil, "ARTWORK", "GameFontHighlight")
    label:SetPoint("TOPLEFT", box, "TOPRIGHT", 6, -6)
    label:SetText(option.label)

    local description = panel:CreateFontString(nil, "ARTWORK", "GameFontDisableSmall")
    description:SetPoint("TOPLEFT", label, "BOTTOMLEFT", 0, -4)
    description:SetJustifyH("LEFT")
    description:SetText(option.description)
end

ns.AddTab("Options", function(panel)
    for index, option in ipairs(ns.options) do createRow(panel, option, index) end
    panel:SetScript("OnShow", ns.RefreshOptions)
end)
