-- Nameplates: the minimap button (1.1.0). Click: a menu (enemy and friendly plates
-- on or off, cast bars, auras, enemy cooldowns); right-click: the page; drag: round
-- the minimap, the angle saved. AutoLazy's tray takes it in like any other minimap button.
local _, NP = ...
if not NP.db then return end -- no ClassicAPI: Core.lua said so
local db = NP.db
local RADIUS = 80 -- UNVERIFIED with a square minimap (Tweaks): there the tray holds it

local button = CreateFrame("Button", "Nameplates_Minimap", Minimap)

local function Place()
    local angle = math.rad(db.minimapAngle)
    button:ClearAllPoints()
    button:SetPoint("CENTER", Minimap, "CENTER", RADIUS * math.cos(angle), RADIUS * math.sin(angle))
end

-- While dragged only: the angle from the minimap's centre to the pointer.
local function Drag()
    local x, y = GetCursorPosition()
    local scale, cx, cy = Minimap:GetEffectiveScale(), Minimap:GetCenter()
    db.minimapAngle = math.floor(math.deg(math.atan2(y / scale - cy, x / scale - cx)) + 0.5)
    Place()
end

-- Enemy and friendly plates as the client's own options keep them: the saved
-- NAMEPLATES_ON and FRIENDNAMEPLATES_ON, applied by UpdateNameplates (OctoWoW
-- FrameXML Options/Functions.lua:298, Options.lua:1159). 1.12 has no cvar for enemy
-- plates (ClassicAPI Options/Panel.lua:285).
-- UNVERIFIED: whether the V and Shift-V keys write those two; if not, a tick can be
-- stale after a key, and the next pick sets it right.
local function Enemies() return NAMEPLATES_ON end
local function Friends() return FRIENDNAMEPLATES_ON end
local function Plates(which)
    if which == "enemy" then NAMEPLATES_ON = not NAMEPLATES_ON or nil else FRIENDNAMEPLATES_ON = not FRIENDNAMEPLATES_ON or nil end
    UpdateNameplates()
end

-- Our own parts go through the page's setting, so the page and the plates follow.
local function Is(key) return db[key] end
local function Flip(key) Settings.SetValue("Nameplates_" .. key, not db[key]) end
local function Menu(_, root)
    root:CreateTitle("Nameplates")
    root:CreateCheckbox("Enemy plates", Enemies, Plates, "enemy")
    root:CreateCheckbox("Friendly plates", Friends, Plates, "friend")
    root:CreateDivider()
    root:CreateCheckbox("Cast bars", Is, Flip, "casts")
    root:CreateCheckbox("Auras", Is, Flip, "auras")
    root:CreateCheckbox("Enemy cooldowns", Is, Flip, "cooldowns")
    root:CreateDivider()
    root:CreateButton("Settings", NP.OpenPage)
end

button:SetSize(32, 32)
button:SetFrameStrata("MEDIUM")
button:RegisterForClicks("LeftButtonUp", "RightButtonUp")
button:RegisterForDrag("LeftButton")
local icon = button:CreateTexture(nil, "BACKGROUND")
icon:SetSize(20, 20)
icon:SetPoint("CENTER", button, "CENTER", 0, 1)
icon:SetTexture("Interface\\AddOns\\Nameplates\\media\\Nameplates-Icon") -- a skull with its health bar over it
local border = button:CreateTexture(nil, "OVERLAY")
border:SetSize(54, 54)
border:SetPoint("TOPLEFT", button, "TOPLEFT", 0, 0)
border:SetTexture("Interface\\Minimap\\MiniMap-TrackingBorder")
button:SetHighlightTexture("Interface\\Minimap\\UI-Minimap-ZoomButton-Highlight")
-- The button by GetMouseButtonClicked: ClassicAPI's chained OnClick may call the
-- handler with no arguments (seen in play, 2026-11-23).
button:SetScript("OnClick", function()
    GameTooltip:Hide()
    if GetMouseButtonClicked() == "RightButton" then NP.OpenPage() else MenuUtil.CreateContextMenu(button, Menu) end
end)
button:SetScript("OnEnter", function()
    GameTooltip:SetOwner(this, "ANCHOR_LEFT")
    GameTooltip:SetText("Nameplates")
    GameTooltip:AddLine("Click: plates on or off, cast bars, auras. Right-click: settings. Drag: move.", 1, 1, 1)
    GameTooltip:Show()
end)
button:SetScript("OnLeave", function() GameTooltip:Hide() end)
button:SetScript("OnDragStart", function() GameTooltip:Hide(); this:SetScript("OnUpdate", Drag) end)
button:SetScript("OnDragStop", function() this:SetScript("OnUpdate", nil) end)
button:SetScript("OnHide", function() this:SetScript("OnUpdate", nil) end)
Place()

-- The page's switch.
function NP.MinimapButton() button:SetShown(db.minimap) end
NP.MinimapButton()
