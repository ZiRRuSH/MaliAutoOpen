local _, ns = ...
local lite = ns.lite
local fonts = {}
ns.fonts = fonts

local tracked = setmetatable({}, { __mode = "k" })
local rawFont = lite.Font

function lite.Font(fontString, size)
    rawFont(fontString, size)
    tracked[fontString] = size
    return fontString
end

-- Some strings render blank until their font really changes, so push each one
-- through the game font and back to the one it uses.
function fonts.Refresh()
    for fontString, size in pairs(tracked) do
        local file = fontString:GetFont()
        if file and file:find("Inter", 1, true) then
            fontString:SetFont(STANDARD_TEXT_FONT, size, "")
            fontString:SetFont(file, size, "")
        end
    end
end

-- Repaint everything the first time a window opens.
function fonts.Prime(frame)
    local primed
    frame:HookScript("OnShow", function()
        if primed then return end
        primed = true
        fonts.Refresh()
    end)
end

local events = CreateFrame("Frame")
events:RegisterEvent("PLAYER_LOGIN")
events:SetScript("OnEvent", function()
    C_Timer.After(1, fonts.Refresh)
end)
