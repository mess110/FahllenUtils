local ADDON, ns = ...

local dbIcon = LibStub("LibDBIcon-1.0")

table.insert(ns.onLogin, function()
    local launcher = LibStub("LibDataBroker-1.1"):NewDataObject(ADDON, {
        type = "launcher",
        text = ADDON,
        icon = "Interface\\Icons\\INV_Misc_PocketWatch_01",
        OnClick = function() ns.ToggleCooldownsWindow() end,
        OnTooltipShow = function(tooltip)
            tooltip:AddLine(ADDON)
            for _, entry in ipairs(ns.GetCooldownList()) do
                tooltip:AddDoubleLine(ns.ColorName(entry) .. "  " .. entry.name,
                    ns.FormatRemaining(entry.remaining), 1, 0.82, 0, 1, 1, 1)
            end
            tooltip:AddLine("Click to open or close the window", 0.6, 0.6, 0.6)
        end,
    })
    dbIcon:Register(ADDON, launcher, ns.db.minimap)
end)

function ns.ToggleMinimapButton()
    local hide = not ns.db.minimap.hide
    ns.db.minimap.hide = hide
    if hide then dbIcon:Hide(ADDON) else dbIcon:Show(ADDON) end
    ns.Print("Minimap button " .. (hide and "hidden." or "shown."))
end
