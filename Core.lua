local addonName, ns = ...
local core = {}
ns.core = core

local DEFAULTS = { keys = true, clicks = true, sync = true, minimap = true, angle = 2.4,
    items = {}, probe = {} }
local LOOT_GRACE = 3
local OPEN_GRACE = 3
local BLOCK_WARNING = 5
local WARNING_GAP = 300

local credits, known, queue = {}, nil, {}
local lootOpen, lootFresh, lootUntil, openUntil = false, true, 0, 0
local blockedRun, lastWarning = 0, -math.huge
local loot = { kind = "none", ids = {}, sources = {} }

function core.Print(message)
    print("|cffd6cdf2m|r|cffb06cffAutoOpen:|r " .. message)
end

local function bagCount()
    return NUM_TOTAL_EQUIPPED_BAG_SLOTS or NUM_BAG_SLOTS or 4
end

function core.Snapshot()
    local result = { entries = {}, totals = {} }
    local bags = C_Container
    if not bags then return result end
    for bag = 0, bagCount() do
        for slot = 1, bags.GetContainerNumSlots(bag) do
            local info = bags.GetContainerItemInfo(bag, slot)
            if info and info.itemID and info.hasLoot then
                local guid
                if C_Item and C_Item.GetItemGUID and ItemLocation and ItemLocation.CreateFromBagAndSlot then
                    guid = C_Item.GetItemGUID(ItemLocation:CreateFromBagAndSlot(bag, slot))
                end
                local count = info.stackCount or 1
                result.entries[bag .. ":" .. slot] = { bag = bag, slot = slot, id = info.itemID, guid = guid,
                    count = count, locked = info.isLocked }
                result.totals[info.itemID] = (result.totals[info.itemID] or 0) + count
            end
        end
    end
    return result
end

function core.Openable(entry)
    if not entry or entry.locked then return false end
    local tooltip = C_TooltipInfo and C_TooltipInfo.GetBagItem
    local data = tooltip and tooltip(entry.bag, entry.slot)
    if not data or not data.lines or not data.lines[1] then return false end
    for _, row in ipairs(data.lines) do
        local text = (row.leftText or ""):lower()
        if text == (LOCKED or "Locked"):lower() or text:find("lockpick", 1, true)
            or text:find("lockbox", 1, true) or text:find("junkbox", 1, true)
            or (LOCKPICKING and text:find(LOCKPICKING:lower(), 1, true)) then
            return false
        end
    end
    return true
end

function core.ItemInfo(id)
    local name, icon
    local info = C_Item and C_Item.GetItemInfo and { C_Item.GetItemInfo(id) } or GetItemInfo and { GetItemInfo(id) }
    if info then name, icon = info[1], info[10] end
    if not icon and C_Item and C_Item.GetItemIconByID then icon = C_Item.GetItemIconByID(id) end
    return name or ("Item " .. id), icon or "Interface\\Icons\\INV_Misc_QuestionMark"
end

local function openableId(snapshot, id)
    for _, entry in pairs(snapshot.entries) do
        if entry.id == id and core.Openable(entry) then return true end
    end
    return false
end

-- What a loot window holds, by where each item came from. Only creature loot earns credits.
function core.Classify()
    if lootFresh then
        lootFresh = false
        loot = { kind = "none", ids = {}, sources = {} }
    end
    if not (GetNumLootItems and GetLootSourceInfo) then
        loot.kind = "unknown"
        return
    end
    for slot = 1, GetNumLootItems() do
        local link = GetLootSlotLink and GetLootSlotLink(slot)
        local id = link and tonumber(link:match("item:(%d+)"))
        local result = { pcall(GetLootSourceInfo, slot) }
        if result[1] then
            for i = 2, #result, 2 do
                local kind = tostring(result[i]):match("^(%a+)")
                if kind then
                    loot.sources[kind] = (loot.sources[kind] or 0) + 1
                    if kind == "Creature" and id then
                        loot.ids[id] = true
                        loot.kind = "mob"
                    end
                end
            end
        end
    end
    if loot.kind == "none" or loot.kind == "unknown" then
        if loot.sources.Item then
            loot.kind = "container"
        elseif loot.sources.GameObject then
            loot.kind = "object"
        elseif next(loot.sources) then
            loot.kind = "other"
        elseif loot.kind == "none" then
            loot.kind = "unknown"
        end
    end
end

local function touch()
    if ns.ui then ns.ui.Refresh() end
end

local function dequeue(id)
    for index, queued in ipairs(queue) do
        if queued == id then
            table.remove(queue, index)
            return
        end
    end
end

local function ask(id)
    for _, queued in ipairs(queue) do
        if queued == id then return end
    end
    queue[#queue + 1] = id
    touch()
    ns.prompt.Check()
end

local function addCredit(id, count)
    local decision = core.db.items[id]
    if decision == false then return end
    credits[id] = (credits[id] or 0) + count
    if decision == nil then ask(id) end
end

function core.Queue()
    return queue
end

function core.Decide(id, open)
    core.db.items[id] = open and true or false
    if not open then credits[id] = nil end
    dequeue(id)
    touch()
    ns.prompt.Check()
end

function core.Dismiss(id)
    dequeue(id)
    touch()
    ns.prompt.Check()
end

function core.Forget(id)
    core.db.items[id] = nil
    credits[id] = nil
    touch()
end

function core.SetAll(open)
    for id in pairs(core.db.items) do
        core.db.items[id] = open
        if not open then credits[id] = nil end
    end
    touch()
end

function core.Scan()
    local now = core.Snapshot()
    local time = GetTime()
    if known and loot.kind == "mob" and (lootOpen or time <= lootUntil) then
        for id, total in pairs(now.totals) do
            local added = total - (known.totals[id] or 0)
            if added > 0 and loot.ids[id] and openableId(now, id) then
                addCredit(id, added)
            end
        end
    end
    for id, count in pairs(credits) do
        local total = now.totals[id] or 0
        if total == 0 then
            credits[id] = nil
        elseif count > total then
            credits[id] = total
        end
    end
    known = now
end

function core.Credit()
    local snapshot = core.Snapshot()
    for _, entry in pairs(snapshot.entries) do
        if core.Openable(entry) then
            if core.db.items[entry.id] == false then
                core.Print("You told it to leave these. Change that in the Containers menu.")
                return
            end
            addCredit(entry.id, 1)
            core.Print("Counted one " .. (core.ItemInfo(entry.id)) .. " as freshly looted.")
            return
        end
    end
    core.Print("No openable container found in your bags.")
end

function core.Pending()
    local total = 0
    for id, count in pairs(credits) do
        if core.db.items[id] then total = total + count end
    end
    return total
end

function core.Unanswered()
    local total = 0
    for id in pairs(credits) do
        if core.db.items[id] == nil then total = total + 1 end
    end
    return total
end

local BUSY_FRAMES = { "LootFrame", "MerchantFrame", "TradeFrame", "MailFrame", "BankFrame", "AuctionHouseFrame" }

function core.IsSecret(value)
    return issecretvalue ~= nil and issecretvalue(value)
end

function core.Busy()
    for _, name in ipairs(BUSY_FRAMES) do
        local frame = _G[name]
        if frame and frame.IsShown and frame:IsShown() then return true end
    end
    if not UnitChannelInfo then return false end
    local channel = UnitChannelInfo("player")
    if core.IsSecret(channel) then return true end
    return channel ~= nil
end

function core.InCombat()
    if InCombatLockdown() then return true end
    local combat = UnitAffectingCombat("player")
    if core.IsSecret(combat) then return true end
    return combat and true or false
end

local function pick(snapshot)
    for _, entry in pairs(snapshot.entries) do
        if (credits[entry.id] or 0) > 0 and core.db.items[entry.id] and core.Openable(entry) then
            return entry
        end
    end
end

function core.Use(entry, track)
    local db = core.db
    if track then
        if db.sync and MaliFishingAPI and entry.guid then
            pcall(MaliFishingAPI.ArmContainer, entry.id, entry.guid)
        end
        credits[entry.id] = math.max(0, (credits[entry.id] or 1) - 1)
        if credits[entry.id] == 0 then credits[entry.id] = nil end
    end
    openUntil = GetTime() + OPEN_GRACE
    C_Container.UseContainerItem(entry.bag, entry.slot)
end

function core.Ready()
    return core.Pending() > 0 and not core.Busy()
end

function core.Act()
    if not core.Ready() then return false end
    local entry = pick(core.Snapshot())
    if not entry then return false end
    core.Use(entry, true)
    return true
end

function core.ApplyInput()
    local db, input = core.db, ns.input
    input.Set(addonName, "keys", db.keys)
    input.Set(addonName, "clicks", db.clicks)
end

local function blocked(arg1)
    if arg1 ~= addonName then return end
    openUntil = 0
    ns.probe.Event("blocked")
    blockedRun = blockedRun + 1
    local time = GetTime()
    if blockedRun >= BLOCK_WARNING and time - lastWarning > WARNING_GAP then
        lastWarning = time
        core.Print("The game blocked " .. blockedRun .. " openings in a row. Another addon may be using the input, "
            .. "or this client needs a different route. Try /mao probe.")
    end
end

function core.Status()
    core.Print(core.Pending() .. " waiting, " .. core.Unanswered() .. " need an answer. Blocked in a row: "
        .. blockedRun .. ".")
    local parts = {}
    for kind, count in pairs(loot.sources) do parts[#parts + 1] = kind .. " x" .. count end
    table.sort(parts)
    core.Print("Last loot window: " .. loot.kind .. (#parts > 0 and (" (" .. table.concat(parts, ", ") .. ")") or "") .. ".")
end

local events = CreateFrame("Frame")
events:RegisterEvent("ADDON_LOADED")
events:RegisterEvent("PLAYER_LOGIN")
events:RegisterEvent("LOOT_READY")
events:RegisterEvent("LOOT_OPENED")
events:RegisterEvent("LOOT_CLOSED")
events:RegisterEvent("BAG_UPDATE_DELAYED")
events:RegisterEvent("PLAYER_REGEN_ENABLED")
events:RegisterEvent("GET_ITEM_INFO_RECEIVED")
events:RegisterEvent("ADDON_ACTION_BLOCKED")
events:RegisterEvent("ADDON_ACTION_FORBIDDEN")
events:SetScript("OnEvent", function(_, event, arg1)
    if event == "ADDON_LOADED" then
        if arg1 ~= addonName then return end
        MaliAutoOpenDB = MaliAutoOpenDB or {}
        local db = MaliAutoOpenDB
        for key, value in pairs(DEFAULTS) do
            if db[key] == nil then db[key] = value end
        end
        db.enabled = nil
        core.db = db
        ns.input.Register(addonName, {
            keys = db.keys,
            clicks = db.clicks,
            ready = core.Ready,
            act = core.Act,
        })
        ns.minimap.Setup()
    elseif not core.db then
        return
    elseif event == "PLAYER_LOGIN" then
        core.Scan()
        core.Print("Loaded. Type /mao to open the options.")
    elseif event == "LOOT_READY" then
        lootOpen = true
        core.Classify()
    elseif event == "LOOT_OPENED" then
        lootOpen = true
        core.Classify()
        if GetTime() <= openUntil then
            openUntil = 0
            blockedRun = 0
            ns.probe.Event("opened")
        end
    elseif event == "LOOT_CLOSED" then
        lootOpen = false
        lootFresh = true
        lootUntil = GetTime() + LOOT_GRACE
        ns.prompt.Check()
    elseif event == "BAG_UPDATE_DELAYED" then
        core.Scan()
    elseif event == "PLAYER_REGEN_ENABLED" then
        ns.prompt.Check()
    elseif event == "GET_ITEM_INFO_RECEIVED" then
        ns.prompt.Refresh()
        ns.ui.Refresh()
    else
        blocked(arg1)
    end
end)
