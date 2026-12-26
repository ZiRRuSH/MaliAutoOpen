local addonName, ns = ...
local lite = ns.lite
local prompt = {}
ns.prompt = prompt

local frame = CreateFrame("Frame", "MaliAutoOpenPrompt", UIParent)
frame:SetSize(330, 146)
frame:SetPoint("TOP", UIParent, "TOP", 0, -180)
frame:SetFrameStrata("DIALOG")
frame:SetMovable(true)
frame:EnableMouse(true)
frame:RegisterForDrag("LeftButton")
frame:SetScript("OnDragStart", frame.StartMoving)
frame:SetScript("OnDragStop", frame.StopMovingOrSizing)
frame:Hide()
lite.Panel(frame)
lite.Header(frame, "Mali AutoOpen")

local icon = frame:CreateTexture(nil, "ARTWORK")
icon:SetSize(36, 36)
icon:SetPoint("TOPLEFT", 16, -54)

local name = lite.Text(frame, 13, lite.colors.title)
name:SetPoint("TOPLEFT", icon, "TOPRIGHT", 10, -2)
name:SetPoint("RIGHT", frame, "RIGHT", -14, 0)
name:SetJustifyH("LEFT")

local question = lite.Text(frame, 12)
question:SetPoint("TOPLEFT", icon, "TOPRIGHT", 10, -20)
question:SetText("Open these automatically from now on?")

local current

function prompt.Current()
    return current
end

function prompt.Refresh()
    if not current then return end
    local itemName, itemIcon = ns.core.ItemInfo(current)
    icon:SetTexture(itemIcon)
    name:SetText(itemName)
end

local function answer(open)
    return function()
        local id = current
        current = nil
        frame:Hide()
        ns.core.Decide(id, open)
    end
end

lite.Button(frame, "Open them", 140, 16, -104, answer(true), true)
lite.Button(frame, "Leave them", 140, 174, -104, answer(false), false)

frame:SetScript("OnHide", function()
    local id = current
    if id then
        current = nil
        ns.core.Dismiss(id)
    end
end)

-- Shown outside combat and with no loot window up, one item at a time.
ns.fonts.Prime(frame)

function prompt.Check()
    if current or not ns.core.db then return end
    local queue = ns.core.Queue()
    if #queue == 0 or ns.core.InCombat() then return end
    if LootFrame and LootFrame:IsShown() then return end
    current = queue[1]
    prompt.Refresh()
    frame:Show()
end
