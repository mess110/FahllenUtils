local ADDON, ns = ...

-- Each feature file adds a function here; they run once saved variables are loaded.
ns.onLogin = {}

function ns.Print(msg)
    print("|cff33ccffFahllenUtils|r: " .. msg)
end

local frame = CreateFrame("Frame")
frame:RegisterEvent("PLAYER_LOGIN")
frame:SetScript("OnEvent", function()
    FahllenUtilsDB = FahllenUtilsDB or {}
    ns.db = FahllenUtilsDB
    ns.db.minimap = ns.db.minimap or {}
    for _, fn in ipairs(ns.onLogin) do fn() end
end)

SLASH_FAHLLENUTILS1 = "/futils"
SLASH_FAHLLENUTILS2 = "/fahllenutils"
SlashCmdList.FAHLLENUTILS = function(msg)
    local cmd, rest = strtrim(msg or ""):match("^(%S*)%s*(.-)$")
    cmd = cmd:lower()
    if cmd == "" then
        ns.ToggleCooldownsWindow()
    elseif cmd == "minimap" then
        ns.ToggleMinimapButton()
    elseif cmd == "forget" and rest ~= "" then
        local count = ns.ForgetCharacter(rest)
        ns.Print(count > 0 and ("Forgot " .. rest .. ".") or ("No saved character named " .. rest .. "."))
    else
        ns.Print("/futils - open the cooldown window")
        ns.Print("/futils minimap - show or hide the minimap button")
        ns.Print("/futils forget First Last - remove a character, using its full name")
        ns.Print("/mim reset - put the mail icon back on the minimap")
    end
end
