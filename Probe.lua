local addonName, ns = ...
local probe = {}
ns.probe = probe

local ROUTES = { "timer", "input", "slash" }
local ROUTE_SET = { timer = true, input = true, slash = true }
local TASK = addonName .. "-probe"
local waiting, armed

local function target()
    local snapshot = ns.core.Snapshot()
    for _, entry in pairs(snapshot.entries) do
        if ns.core.Openable(entry) then return entry end
    end
end

local function finish(route, result)
    if waiting ~= route then return end
    waiting = nil
    ns.core.db.probe[route] = result
    ns.core.Print("Probe " .. route .. ": " .. result)
    if result == "worked" then
        ns.core.Print("That route works, so the routes after it don't need testing.")
    end
end

function probe.Event(kind)
    if waiting then
        finish(waiting, kind == "opened" and "worked" or "blocked")
    end
end

local function fire(route)
    local entry = target()
    if not entry then
        waiting = nil
        ns.core.Print("No openable container found in your bags. Loot a clam or similar first.")
        return
    end
    ns.core.Use(entry, false)
    C_Timer.After(2, function() finish(route, "no result (nothing opened, nothing blocked)") end)
end

local function runInput(route)
    armed = true
    ns.input.Register(TASK, {
        keys = true,
        clicks = true,
        ready = function() return armed end,
        act = function()
            armed = false
            ns.input.Set(TASK, "keys", false)
            ns.input.Set(TASK, "clicks", false)
            fire(route)
            return true
        end,
    })
    ns.core.Print("Now press any key or click the world once.")
end

function probe.Run(which)
    if InCombatLockdown() then
        ns.core.Print("Not in combat.")
        return
    end
    if LootFrame and LootFrame:IsShown() then
        ns.core.Print("Close the loot window first.")
        return
    end
    local db = ns.core.db
    if which == "reset" then
        wipe(db.probe)
        ns.core.Print("Probe results cleared.")
        return
    end
    local route = which
    if not route or route == "" then
        for _, name in ipairs(ROUTES) do
            if not db.probe[name] then route = name break end
        end
        route = route or ROUTES[1]
    end
    if not ROUTE_SET[route] then
        ns.core.Print("Use /mao probe, /mao probe slash, timer or input, or /mao probe reset.")
        return
    end
    if not target() then
        ns.core.Print("No openable container found in your bags. Loot a clam or similar first.")
        return
    end
    waiting = route
    if route == "slash" then
        fire(route)
    elseif route == "timer" then
        ns.core.Print("Trying from a timer in half a second.")
        C_Timer.After(0.5, function() fire(route) end)
    else
        runInput(route)
    end
end
