local addonName, ns = ...
local minimap = {}
ns.minimap = minimap

local button

local function info(label, value)
    GameTooltip:AddLine("|cffd08fb0" .. label .. ":|r |cfff2b48c" .. value .. "|r", 1, 1, 1)
end

local function tip(click, does)
    GameTooltip:AddLine("|cff8787ed" .. click .. "|r|cffd6cdf2: " .. does .. "|r", 1, 1, 1)
end

local function place()
    local angle = ns.core.db.angle
    button:ClearAllPoints()
    button:SetPoint("CENTER", Minimap, "CENTER", math.cos(angle) * (Minimap:GetWidth() / 2 + 5),
        math.sin(angle) * (Minimap:GetHeight() / 2 + 5))
end

function minimap.Setup()
    if button then return end
    button = CreateFrame("Button", addonName .. "MinimapButton", Minimap)
    button:SetSize(31, 31)
    button:SetFrameLevel(Minimap:GetFrameLevel() + 8)
    button:RegisterForClicks("LeftButtonUp")
    button:RegisterForDrag("LeftButton")
    local face = button:CreateTexture(nil, "ARTWORK")
    face:SetTexture("Interface\\AddOns\\" .. addonName .. "\\media\\icon")
    face:SetSize(20, 20)
    face:SetPoint("CENTER")
    local ring = button:CreateTexture(nil, "OVERLAY")
    ring:SetTexture("Interface\\Minimap\\MiniMap-TrackingBorder")
    ring:SetSize(53, 53)
    ring:SetPoint("TOPLEFT")
    button:SetScript("OnDragStart", function(self)
        self:SetScript("OnUpdate", function()
            local x, y = GetCursorPosition()
            local scale = Minimap:GetEffectiveScale()
            local cx, cy = Minimap:GetCenter()
            ns.core.db.angle = math.atan2(y / scale - cy, x / scale - cx)
            place()
        end)
    end)
    button:SetScript("OnDragStop", function(self) self:SetScript("OnUpdate", nil) end)
    button:SetScript("OnClick", function() ns.ui.Toggle() end)
    button:SetScript("OnEnter", function(self)
        GameTooltip:SetOwner(self, "ANCHOR_LEFT")
        GameTooltip:AddLine("MaliAutoOpen")
        info("Waiting", ns.core.Pending())
        local unanswered = ns.core.Unanswered()
        if unanswered > 0 then info("Need an answer", unanswered) end
        tip("Left-click", "options")
        tip("Drag", "move")
        GameTooltip:Show()
    end)
    button:SetScript("OnLeave", function() GameTooltip:Hide() end)
    place()
    minimap.Apply()
end

function minimap.Apply()
    if button then button:SetShown(ns.core.db.minimap) end
end
