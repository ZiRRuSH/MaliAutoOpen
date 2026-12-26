local addonName, ns = ...
local lite = ns.lite
local core = ns.core
local colors = lite.colors
local ui = {}
ns.ui = ui

local MEDIA = "Interface\\AddOns\\" .. addonName .. "\\media\\icons\\"
local ROWS, ROW_HEIGHT, TOP, FOOT, WIDTH = 12, 24, 28, 22, 302

local frame = CreateFrame("Frame", "MaliAutoOpenWindow", UIParent)
frame:SetSize(330, 360)
frame:SetPoint("CENTER")
frame:SetFrameStrata("DIALOG")
frame:SetMovable(true)
frame:EnableMouse(true)
frame:RegisterForDrag("LeftButton")
frame:SetScript("OnDragStart", frame.StartMoving)
frame:SetScript("OnDragStop", frame.StopMovingOrSizing)
frame:Hide()
lite.Panel(frame)
lite.Header(frame, "Mali AutoOpen")
tinsert(UISpecialFrames, "MaliAutoOpenWindow")

local switches = {}

local function toggle(key)
    return function(on)
        core.db[key] = on
        core.ApplyInput()
    end
end

lite.Section(frame, "Open containers", -54)
switches.keys = lite.Switch(frame, "On key presses", -78, toggle("keys"),
    "Open one container whenever you press a key outside of combat and chat.")
switches.clicks = lite.Switch(frame, "On world clicks", -104, toggle("clicks"),
    "Open one container whenever you click the game world outside of combat.")
local hint = lite.Text(frame, 10, colors.muted)
hint:SetPoint("TOPLEFT", 14, -130)
hint:SetWidth(WIDTH)
hint:SetJustifyH("LEFT")
hint:SetText("Each press or click opens one container. With both off it still learns containers and syncs.")

lite.Section(frame, "MaliFishing", -168)
switches.sync = lite.Switch(frame, "Sync with MaliFishing", -192, function(on)
    if not MaliFishingAPI then
        switches.sync:SetOn(false)
        return
    end
    core.db.sync = on
end, "Counts the containers opened here in MaliFishing's Containers data (needs MaliFishing).")

lite.Section(frame, "Interface", -228)
switches.minimap = lite.Switch(frame, "Show minimap button", -252, function(on)
    core.db.minimap = on
    ns.minimap.Apply()
end)

lite.Section(frame, "Containers to open", -288)

local menu = CreateFrame("Frame", "MaliAutoOpenMenu", frame)
menu:SetSize(WIDTH, 200)
menu:SetFrameStrata("FULLSCREEN_DIALOG")
menu:SetFrameLevel(200)
menu:SetClampedToScreen(true)
menu:EnableMouse(true)
menu:EnableMouseWheel(true)
menu:Hide()
lite.Panel(menu)
tinsert(UISpecialFrames, "MaliAutoOpenMenu")

local catcher = CreateFrame("Button", nil, UIParent)
catcher:SetAllPoints(UIParent)
catcher:SetFrameStrata("FULLSCREEN_DIALOG")
catcher:SetFrameLevel(190)
catcher:Hide()
catcher:SetScript("OnClick", function() menu:Hide() end)

local dropdown = lite.Button(frame, "Containers", WIDTH, 14, -312, function()
    menu:SetShown(not menu:IsShown())
end, false)
dropdown.mliteLabel:ClearAllPoints()
dropdown.mliteLabel:SetPoint("LEFT", 10, 0)
dropdown.mliteIcon = dropdown:CreateTexture(nil, "ARTWORK")
dropdown.mliteIcon:SetSize(12, 12)
dropdown.mliteIcon:SetPoint("RIGHT", -8, 0)
dropdown.mliteIcon:SetTexture(MEDIA .. "chevron-down")
dropdown.mliteIconTint = colors.muted
dropdown:SetEnabled(true)

menu:SetPoint("TOPLEFT", dropdown, "BOTTOMLEFT", 0, -2)

local function link(label, x)
    local button = CreateFrame("Button", nil, menu)
    button:SetSize(80, 20)
    button:SetPoint("TOPLEFT", x, -5)
    button.text = lite.Text(button, 11, colors.title)
    button.text:SetPoint("LEFT")
    button.text:SetText(label)
    button:SetScript("OnEnter", function(self) self.text:SetTextColor(colors.hover[1], colors.hover[2], colors.hover[3]) end)
    button:SetScript("OnLeave", function(self) self.text:SetTextColor(colors.title[1], colors.title[2], colors.title[3]) end)
    return button
end

local tickAll, untickAll = link("Tick all", 12), link("Untick all", 78)
local footer = lite.Text(menu, 10, colors.muted)
footer:SetPoint("BOTTOMLEFT", 12, 6)
footer:SetText("Click to tick or untick. Right-click to forget.")
local empty = lite.Text(menu, 11, colors.muted)
empty:SetPoint("TOPLEFT", 12, -TOP - 8)
empty:SetWidth(WIDTH - 24)
empty:SetJustifyH("LEFT")
empty:SetText("Nothing yet. Containers appear here after one drops from a mob and you answer the question.")

local track = menu:CreateTexture(nil, "ARTWORK")
track:SetWidth(6)
track:SetColorTexture(colors.sunken[1], colors.sunken[2], colors.sunken[3], 1)
local thumb = CreateFrame("Button", nil, menu)
thumb:SetWidth(6)
thumb.fill = thumb:CreateTexture(nil, "OVERLAY")
thumb.fill:SetAllPoints()
thumb.fill:SetColorTexture(colors.border[1], colors.border[2], colors.border[3], 1)
thumb:SetScript("OnEnter", function(self) self.fill:SetColorTexture(colors.accent[1], colors.accent[2], colors.accent[3], 1) end)
thumb:SetScript("OnLeave", function(self)
    if not self.dragging then self.fill:SetColorTexture(colors.border[1], colors.border[2], colors.border[3], 1) end
end)

local rows, entries, offset, shape = {}, {}, 0, { visible = 0, thumb = 0 }
local layout

local function sortByName(ids)
    local names = {}
    for _, id in ipairs(ids) do names[id] = (core.ItemInfo(id)):lower() end
    table.sort(ids, function(a, b)
        if names[a] ~= names[b] then return names[a] < names[b] end
        return a < b
    end)
end

local function buildEntries()
    local list, waiting, known = {}, {}, {}
    for _, id in ipairs(core.Queue()) do
        if core.db.items[id] == nil then waiting[#waiting + 1] = id end
    end
    for id in pairs(core.db.items) do known[#known + 1] = id end
    sortByName(waiting)
    sortByName(known)
    if #waiting > 0 then
        list[#list + 1] = { header = "Waiting for your answer" }
        for _, id in ipairs(waiting) do list[#list + 1] = { id = id, waiting = true } end
        if #known > 0 then list[#list + 1] = { header = "Answered" } end
    end
    for _, id in ipairs(known) do list[#list + 1] = { id = id } end
    return list
end

local function setOffset(value)
    local top = math.max(0, #entries - shape.visible)
    offset = math.floor(math.max(0, math.min(top, value)) + 0.5)
    layout()
end

local function rowClick(row, button)
    local entry = row.entry
    if not entry or not entry.id then return end
    local id = entry.id
    if entry.waiting then
        core.Decide(id, button ~= "RightButton")
    elseif button == "RightButton" then
        core.Forget(id)
    else
        core.Decide(id, not core.db.items[id])
    end
end

local function rowTooltip(row)
    local entry = row.entry
    if not entry or not entry.id then return end
    GameTooltip:SetOwner(row, "ANCHOR_RIGHT")
    GameTooltip:SetText((core.ItemInfo(entry.id)))
    if entry.waiting then
        GameTooltip:AddLine("Waiting for your answer. Click to open these, right-click to leave them.", 1, 1, 1, true)
    elseif core.db.items[entry.id] then
        GameTooltip:AddLine("Opened automatically. Click to leave them.", 1, 1, 1, true)
    else
        GameTooltip:AddLine("Left alone. Click to open them.", 1, 1, 1, true)
    end
    GameTooltip:AddLine("Right-click to forget, and you'll be asked again.", 0.55, 0.53, 0.6, true)
    GameTooltip:Show()
end

local function makeRow(index)
    local row = CreateFrame("Button", nil, menu)
    row:SetPoint("TOPLEFT", 4, -TOP - (index - 1) * ROW_HEIGHT)
    row:SetPoint("TOPRIGHT", -14, -TOP - (index - 1) * ROW_HEIGHT)
    row:SetHeight(ROW_HEIGHT)
    row:RegisterForClicks("LeftButtonUp", "RightButtonUp")
    row.highlight = row:CreateTexture(nil, "BACKGROUND")
    row.highlight:SetAllPoints()
    row.highlight:SetColorTexture(colors.raised[1], colors.raised[2], colors.raised[3], 1)
    row.highlight:Hide()
    row.box = row:CreateTexture(nil, "ARTWORK")
    row.box:SetSize(14, 14)
    row.box:SetPoint("LEFT", 8, 0)
    row.boxFill = row:CreateTexture(nil, "OVERLAY")
    row.boxFill:SetSize(12, 12)
    row.boxFill:SetPoint("CENTER", row.box, "CENTER")
    row.check = row:CreateTexture(nil, "OVERLAY", nil, 2)
    row.check:SetSize(10, 10)
    row.check:SetPoint("CENTER", row.box, "CENTER")
    row.check:SetTexture(MEDIA .. "check")
    row.check:SetVertexColor(colors.title[1], colors.title[2], colors.title[3])
    row.mark = lite.Text(row, 11, colors.accent)
    row.mark:SetPoint("CENTER", row.box, "CENTER")
    row.mark:SetText("?")
    row.icon = row:CreateTexture(nil, "ARTWORK")
    row.icon:SetSize(18, 18)
    row.icon:SetPoint("LEFT", row.box, "RIGHT", 8, 0)
    row.name = lite.Text(row, 12)
    row.name:SetPoint("LEFT", row.icon, "RIGHT", 8, 0)
    row.name:SetPoint("RIGHT", row, "RIGHT", -6, 0)
    row.name:SetJustifyH("LEFT")
    row.name:SetWordWrap(false)
    row.heading = lite.Text(row, 10, colors.muted)
    row.heading:SetPoint("LEFT", 10, 0)
    row:SetScript("OnClick", rowClick)
    row:SetScript("OnEnter", function(self)
        if self.entry and self.entry.id then self.highlight:Show() end
        rowTooltip(self)
    end)
    row:SetScript("OnLeave", function(self)
        self.highlight:Hide()
        GameTooltip:Hide()
    end)
    return row
end

for index = 1, ROWS do rows[index] = makeRow(index) end

local function paintBox(row, ticked, waiting)
    local edge = (ticked or waiting) and colors.accent or colors.border
    row.box:SetColorTexture(edge[1], edge[2], edge[3], 1)
    local fill = ticked and colors.accentFill or colors.sunken
    row.boxFill:SetColorTexture(fill[1], fill[2], fill[3], 1)
    row.check:SetShown(ticked)
    row.mark:SetShown(waiting)
end

local function paintRow(row, entry)
    row.entry = entry
    local item = entry and entry.id
    row.heading:SetShown(entry ~= nil and entry.header ~= nil)
    for _, part in ipairs({ row.box, row.boxFill, row.icon, row.name }) do part:SetShown(item ~= nil) end
    if not item then
        row.check:Hide()
        row.mark:Hide()
        row.highlight:Hide()
        if entry then row.heading:SetText(entry.header:upper()) end
        return
    end
    local name, icon = core.ItemInfo(item)
    local ticked = core.db.items[item] == true
    row.icon:SetTexture(icon)
    row.name:SetText(name)
    local color = ticked and colors.text or colors.muted
    if entry.waiting then color = colors.title end
    row.name:SetTextColor(color[1], color[2], color[3])
    paintBox(row, ticked, entry.waiting == true)
end

layout = function()
    entries = buildEntries()
    local total = #entries
    local visible = math.min(math.max(total, 2), ROWS)
    shape.visible = visible
    offset = math.floor(math.max(0, math.min(math.max(0, total - visible), offset)) + 0.5)
    menu:SetHeight(TOP + visible * ROW_HEIGHT + FOOT + 6)
    empty:SetShown(total == 0)
    for index, row in ipairs(rows) do
        local entry = entries[offset + index]
        row:SetShown(entry ~= nil and index <= visible)
        paintRow(row, entry)
    end
    local scrolling = total > ROWS
    track:SetShown(scrolling)
    thumb:SetShown(scrolling)
    if scrolling then
        local height = visible * ROW_HEIGHT
        local size = math.max(18, height * visible / total)
        local travel = height - size
        shape.thumb, shape.travel = size, travel
        track:ClearAllPoints()
        track:SetPoint("TOPRIGHT", -4, -TOP)
        track:SetHeight(height)
        thumb:SetHeight(size)
        thumb:ClearAllPoints()
        thumb:SetPoint("TOPRIGHT", -4, -TOP - travel * offset / (total - visible))
    end
end

local function dragScroll()
    local drag = thumb.dragging
    if not drag or not shape.travel or shape.travel <= 0 then return end
    local _, y = GetCursorPosition()
    local rowsAway = (drag.y - y) / menu:GetEffectiveScale() / shape.travel * (#entries - shape.visible)
    setOffset(drag.offset + rowsAway)
end

local function stopDrag()
    thumb.dragging = nil
    menu:SetScript("OnUpdate", nil)
    thumb.fill:SetColorTexture(colors.border[1], colors.border[2], colors.border[3], 1)
end

thumb:SetScript("OnMouseDown", function(self)
    local _, y = GetCursorPosition()
    self.dragging = { y = y, offset = offset }
    menu:SetScript("OnUpdate", dragScroll)
end)
thumb:SetScript("OnMouseUp", stopDrag)
menu:SetScript("OnMouseWheel", function(_, delta) setOffset(offset - delta * 2) end)

tickAll:SetScript("OnClick", function() core.SetAll(true) end)
untickAll:SetScript("OnClick", function() core.SetAll(false) end)

menu:SetScript("OnShow", function()
    catcher:Show()
    dropdown.mlitePrimary = true
    dropdown:SetEnabled(true)
    layout()
end)
menu:SetScript("OnHide", function()
    catcher:Hide()
    stopDrag()
    dropdown.mlitePrimary = false
    dropdown:SetEnabled(true)
    GameTooltip:Hide()
end)
frame:HookScript("OnHide", function() menu:Hide() end)

function ui.Entries()
    return entries
end

function ui.Refresh()
    local db = core.db
    if not db or not frame:IsShown() then return end
    local linked = MaliFishingAPI ~= nil
    for key, switch in pairs(switches) do
        switch:SetOn(db[key] and (key ~= "sync" or linked))
    end
    switches.sync:SetAlpha(linked and 1 or 0.5)
    switches.sync.label:SetText(linked and "Sync with MaliFishing" or "Sync with MaliFishing (not found)")
    local known = 0
    for _ in pairs(db.items) do known = known + 1 end
    local waiting = #core.Queue()
    dropdown.mliteLabel:SetText(known + waiting > 0 and ("Containers (" .. (known + waiting) .. ")") or "Containers")
    if menu:IsShown() then layout() end
end

function ui.Toggle()
    frame:SetShown(not frame:IsShown())
end

frame:HookScript("OnShow", ui.Refresh)
ns.fonts.Prime(frame)
ns.fonts.Prime(menu)

SLASH_MALIAUTOOPEN1 = "/mao"
SLASH_MALIAUTOOPEN2 = "/maliautoopen"
SlashCmdList["MALIAUTOOPEN"] = function(message)
    local command, rest = (message or ""):match("^%s*(%S*)%s*(.-)%s*$")
    command = command:lower()
    if command == "probe" then
        ns.probe.Run(rest:lower())
    elseif command == "status" then
        core.Status()
    elseif command == "credit" then
        core.Credit()
    elseif command == "" or command == "options" then
        ui.Toggle()
    else
        core.Print("/mao to open the window, /mao status, /mao credit, /mao probe")
    end
end
