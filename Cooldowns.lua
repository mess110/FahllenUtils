local ADDON, ns = ...

-- What to track. The first known spell in a list represents the whole entry, so
-- alchemists get one transmute row (Arcanite if they know it).
local TRACKED = {
    { key = "transmute", spells = {
        17187,                      -- Arcanite
        17559, 17560, 17561, 17562, -- Air to Fire, Fire to Earth, Earth to Water, Water to Air
        17563, 17564, 17565, 17566, -- Undeath to Water, Water to Undeath, Life to Earth, Earth to Life
        11480, 11479,               -- Mithril to Truesilver, Iron to Gold
    } },
    { key = "mooncloth", spells = { 18560 } },
    { key = "saltshaker", item = 15846 },
}

local KNOWN_SPELL = {}
for _, entry in ipairs(TRACKED) do
    for _, id in ipairs(entry.spells or {}) do KNOWN_SPELL[id] = true end
end

local MIN_COOLDOWN = 60             -- shorter than this is the global cooldown or similar
local MAX_COOLDOWN = 8 * 86400      -- longer than this is a bogus API value
local DISCOVER_COOLDOWN = 3600      -- other recipes are picked up at an hour or more
local WRAP = 2 ^ 32 / 1000          -- the client wraps negative start times by this much

local settled = false               -- spellbook data can be incomplete right after login
local current                       -- this character's saved record

-- True only for real, readable numbers (the client can hide values in combat).
local function readable(value)
    return not (issecretvalue and issecretvalue(value)) and type(value) == "number"
end

local function isKnown(spellID)
    local known = C_SpellBook.IsSpellKnown(spellID, Enum.SpellBookSpellBank.Player)
    if issecretvalue and issecretvalue(known) then return false end
    return known and true or false
end

-- Seconds left given a start/duration pair, 0 when ready, nil when unreadable.
local function remainingFrom(start, duration)
    if not readable(start) or not readable(duration) then return nil end
    if duration < MIN_COOLDOWN then return 0 end
    local now = GetTime()
    if start > now + WRAP / 2 then start = start - WRAP end
    return math.max(0, start + duration - now)
end

local function recipeRemaining(spellID)
    if not (C_TradeSkillUI and C_TradeSkillUI.GetRecipeCooldown) then return nil end
    local ok, left, _, charges, maxCharges = pcall(C_TradeSkillUI.GetRecipeCooldown, spellID)
    if not ok or not readable(left) then return nil end
    if readable(maxCharges) and maxCharges > 0 and readable(charges) and charges > 0 then return 0 end
    return left
end

local function spellRemaining(spellID)
    local info = C_Spell.GetSpellCooldown(spellID)
    local left = info and remainingFrom(info.startTime, info.duration)
    local recipe = recipeRemaining(spellID)
    if left and recipe then return math.max(left, recipe) end
    return left or recipe
end

local function itemRemaining(itemID)
    local get = (C_Container and C_Container.GetItemCooldown) or (C_Item and C_Item.GetItemCooldown)
    if not get then return nil end
    local start, duration = get(itemID)
    return remainingFrom(start, duration)
end

local function save(key, name, icon, remaining)
    local record = current.cooldowns[key] or { expires = 0 }
    current.cooldowns[key] = record
    record.name = name or record.name
    record.icon = icon or record.icon
    -- Profession cooldowns never end early, so a "ready" reading while a saved timer
    -- is still running means the game has not loaded the data yet: keep the timer.
    if remaining and remaining > 0 and remaining <= MAX_COOLDOWN then
        record.expires = GetServerTime() + math.ceil(remaining)
    end
    return record
end

local function saveSpell(key, spellID)
    local record = save(key, C_Spell.GetSpellName(spellID), C_Spell.GetSpellTexture(spellID), spellRemaining(spellID))
    record.recipe = spellID -- what a click in the window crafts
    return record
end

local function scan()
    for _, entry in ipairs(TRACKED) do
        local found
        if entry.item then
            if C_Item.GetItemCount(entry.item, true) > 0 then
                save(entry.key, C_Item.GetItemNameByID(entry.item) or "Salt Shaker",
                    C_Item.GetItemIconByID(entry.item), itemRemaining(entry.item))
                found = true
            end
        else
            for _, id in ipairs(entry.spells) do
                if isKnown(id) then
                    saveSpell(entry.key, id)
                    found = true
                    break
                end
            end
        end
        -- Unlearned the profession, or got rid of the item.
        local record = current.cooldowns[entry.key]
        if settled and not found and record and not record.fromWindow then
            current.cooldowns[entry.key] = nil
        end
    end
    -- Recipes picked up from the profession window earlier.
    for key, record in pairs(current.cooldowns) do
        if record.spellID then saveSpell(key, record.spellID) end
    end
    if ns.RefreshCooldownsWindow then ns.RefreshCooldownsWindow() end
end

-- True when the open profession is the player's own, not a link, guild or NPC one.
local function isOwnProfession()
    local ui = C_TradeSkillUI
    return not ((ui.IsTradeSkillLinked and ui.IsTradeSkillLinked())
        or (ui.IsTradeSkillGuild and ui.IsTradeSkillGuild())
        or (ui.IsNPCCrafting and ui.IsNPCCrafting()))
end

-- With the player's own profession window open, pick up any other recipe that is on a
-- long cooldown. This covers recipes that are new in this version of the game.
local function scanProfessionWindow()
    local ui = C_TradeSkillUI
    if not ui or not ui.GetAllRecipeIDs or not isOwnProfession() then return end
    for _, id in ipairs(ui.GetAllRecipeIDs() or {}) do
        local left = recipeRemaining(id)
        if left and left > 0 then
            local info = ui.GetRecipeInfo(id)
            if info and info.learned then
                if not KNOWN_SPELL[id] then
                    if left >= DISCOVER_COOLDOWN then
                        saveSpell("spell" .. id, id).spellID = id
                    end
                else
                    for _, entry in ipairs(TRACKED) do
                        if entry.spells and tContains(entry.spells, id) and not current.cooldowns[entry.key] then
                            saveSpell(entry.key, id).fromWindow = true
                        end
                    end
                end
            end
        end
    end
end

-- Many events can fire together, so do one scan shortly after the first of them.
local pending, windowDirty, professionOpen = false, false, false
local function requestScan()
    if pending then return end
    pending = true
    C_Timer.After(1, function()
        pending = false
        if InCombatLockdown() then return end -- PLAYER_REGEN_ENABLED asks again
        if windowDirty then
            windowDirty = false
            scanProfessionWindow()
        end
        scan()
    end)
end

table.insert(ns.onLogin, function()
    ns.db.characters = ns.db.characters or {}
    -- Characters have a first and last name here, and only the two together are unique.
    local first, last = UnitFullName("player")
    local name = first
    if last and last ~= "" and first:sub(-#last - 1) ~= " " .. last then name = first .. " " .. last end
    local characters = ns.db.characters
    if not characters[name] then
        -- Version 0.1 saved characters by first name only (those records have a realm).
        for id, char in pairs(characters) do
            if char.realm and char.name == first then
                characters[name], characters[id] = char, nil
                break
            end
        end
    end
    current = characters[name] or { cooldowns = {} }
    characters[name] = current
    current.name, current.realm = name, nil
    current.class = select(2, UnitClass("player"))

    local frame = CreateFrame("Frame")
    for _, event in ipairs({ "PLAYER_ENTERING_WORLD", "SPELLS_CHANGED", "SPELL_UPDATE_COOLDOWN",
        "BAG_UPDATE_DELAYED", "PLAYER_REGEN_ENABLED", "TRADE_SKILL_SHOW", "TRADE_SKILL_LIST_UPDATE",
        "TRADE_SKILL_CLOSE" }) do
        frame:RegisterEvent(event)
    end
    frame:SetScript("OnEvent", function(_, event)
        if event == "TRADE_SKILL_SHOW" then professionOpen = true end
        if event == "TRADE_SKILL_CLOSE" then professionOpen = false end
        if event == "TRADE_SKILL_SHOW" or event == "TRADE_SKILL_LIST_UPDATE" then windowDirty = true end
        requestScan()
    end)
    requestScan()
    C_Timer.After(10, function()
        settled = true
        requestScan()
    end)
end)

-- All saved cooldowns, soonest first. "remaining" is 0 when ready.
function ns.GetCooldownList()
    local list, now = {}, GetServerTime()
    for id, char in pairs(ns.db.characters) do
        for key, record in pairs(char.cooldowns) do
            list[#list + 1] = {
                sort = id .. key,
                character = char.name,
                class = char.class,
                isCurrent = char == current,
                name = record.name or key,
                icon = record.icon,
                expires = record.expires,
                recipe = record.recipe,
                remaining = math.max(0, record.expires - now),
            }
        end
    end
    table.sort(list, function(a, b)
        if a.remaining ~= b.remaining then return a.remaining < b.remaining end
        return a.sort < b.sort
    end)
    return list
end

-- True when a click can craft this recipe right away.
function ns.CanCraftNow(recipe)
    return professionOpen and isOwnProfession() and tContains(C_TradeSkillUI.GetAllRecipeIDs() or {}, recipe) or false
end

-- Must run directly from a mouse click: the game only lets addons craft from one, and
-- only with the profession open. So a first click may just open the profession.
function ns.CraftEntry(entry)
    if not entry.isCurrent then
        ns.Print("Log in to " .. ns.ColorName(entry) .. " to make this.")
    elseif entry.remaining > 0 then
        ns.Print(entry.name .. " is ready in " .. ns.FormatRemaining(entry.remaining) .. ".")
    elseif not entry.recipe then
        ns.Print("Use the " .. entry.name .. " from your bags. Addons can't use it from this window.")
    elseif InCombatLockdown() then
        ns.Print("You can't do that in combat.")
    elseif ns.CanCraftNow(entry.recipe) then
        C_TradeSkillUI.CraftRecipe(entry.recipe, 1)
    else
        C_TradeSkillUI.OpenRecipe(entry.recipe)
    end
end

function ns.FormatRemaining(seconds)
    if seconds <= 0 then return "|cff40ff40Ready|r" end
    local d, h = math.floor(seconds / 86400), math.floor(seconds / 3600) % 24
    local m, s = math.floor(seconds / 60) % 60, seconds % 60
    if d > 0 then return ("%dd %dh %dm"):format(d, h, m) end
    if h > 0 then return ("%dh %dm"):format(h, m) end
    return ("|cffffd100%dm %ds|r"):format(m, s)
end

function ns.ColorName(entry)
    local color = RAID_CLASS_COLORS[entry.class]
    return color and color:WrapTextInColorCode(entry.character) or entry.character
end

-- Takes the full name as the window shows it. Returns how many were removed.
function ns.ForgetCharacter(who)
    who = who:lower()
    local count = 0
    for id, char in pairs(ns.db.characters) do
        if char.name:lower() == who then
            count = count + 1
            if char == current then
                char.cooldowns = {} -- the logged-in character is simply scanned again
                requestScan()
            else
                ns.db.characters[id] = nil
            end
        end
    end
    if ns.RefreshCooldownsWindow then ns.RefreshCooldownsWindow() end
    return count
end
