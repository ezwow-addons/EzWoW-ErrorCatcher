-- EzWoW window decorations. Only the controls explicitly passed by their
-- builders are styled. No frame enumeration, global hooks or update scripts.
local addon, ns = ...
local LIB_VERSION = 1
local Skin = _G.EzWoW_Skin or {}
_G.EzWoW_Skin, ns.Skin = Skin, Skin
if (Skin.version or 0) >= LIB_VERSION then return end
Skin.version = LIB_VERSION
local media = "Interface\\AddOns\\" .. addon .. "\\Libs\\EzWoWSkin\\Media\\"
local ink = { .020, .031, .043 }
local gold = { .945, .741, .341 }
local steel = { .204, .298, .357 }
local tones = {
    steel = { .35, .50, .61 }, green = { .36, .55, .21 },
    gold = { .65, .44, .13 }, blue = { .15, .53, .67 }, red = { .69, .23, .19 },
}

local function region(f, layer, order, file, color, alpha, tile)
    local t = f:CreateTexture(nil, layer, nil, order)
    local r, g, b = color[1], color[2], color[3]
    if file then
        if tile then
            t:SetTexture(media .. file, "REPEAT", "REPEAT")
            if t.SetHorizTile and t.SetVertTile then
                t:SetHorizTile(true)
                t:SetVertTile(true)
            end
        else
            t:SetTexture(media .. file)
        end
        t:SetVertexColor(r, g, b, alpha or 1)
    else
        t:SetColorTexture(r, g, b, alpha or 1)
    end
    return t
end

local function stretch(t, target, left, top, right, bottom)
    t:SetPoint("TOPLEFT", target, "TOPLEFT", left, -top)
    t:SetPoint("BOTTOMRIGHT", target, "BOTTOMRIGHT", -right, bottom)
    return t
end

local function edge(f, start, finish, x1, y1, x2, y2, width, vertical, color, alpha)
    local t = region(f, "BORDER", -3, nil, color, alpha)
    t:SetPoint(start, f, start, x1, y1)
    t:SetPoint(finish, f, finish, x2, y2)
    if vertical then t:SetWidth(width) else t:SetHeight(width) end
    return t
end

local function clearPanel(f)
    if f.SetBackdropColor then f:SetBackdropColor(0, 0, 0, 0) end
    local spec = f.GetBackdrop and f:GetBackdrop()
    if spec and spec.edgeFile and f.SetBackdropBorderColor then f:SetBackdropBorderColor(0, 0, 0, 0) end
end

-- Clip only the background. Icons, content and resize grips keep their own
-- draw layers, hit rectangles and anchors. Two 12px corners never stretch.
local function corner(f, pos, file, color)
    local t = region(f, "BACKGROUND", -6, file, color)
    t:SetPoint(pos, f, pos)
    t:SetSize(12, 12)
    if pos == "TOPLEFT" then t:SetTexCoord(0, .375, 0, .375)
    else t:SetTexCoord(.625, 1, .625, 1) end
    return t
end

function Skin.Window(f)
    if f.__ezSkinWindow then return end
    local r, g, b, a
    if f.GetBackdropColor then r, g, b, a = f:GetBackdropColor() end
    local bg = { r or .071, g or .094, b or .122 }
    clearPanel(f)
    local parts = {
        corner(f, "TOPLEFT", "cut10-tl", bg),
        corner(f, "BOTTOMRIGHT", "cut10-br", bg),
        stretch(region(f, "BACKGROUND", -6, nil, bg), f, 12, 0, 12, 0),
    }
    local left = region(f, "BACKGROUND", -6, nil, bg)
    left:SetPoint("TOPLEFT", 0, -12)
    left:SetPoint("BOTTOMLEFT", 0, 0)
    left:SetWidth(12)
    local right = region(f, "BACKGROUND", -6, nil, bg)
    right:SetPoint("TOPRIGHT", 0, 0)
    right:SetPoint("BOTTOMRIGHT", 0, 12)
    right:SetWidth(12)
    parts[4], parts[5] = left, right
    f.__ezSkinWindow = parts
    Skin.WindowAlpha(f, a or .96)

    stretch(region(f, "BACKGROUND", -5, "grid", steel, .20, true), f, 6, 6, 6, 6)
    edge(f, "BOTTOMLEFT", "BOTTOMRIGHT", 1, -6, -12, -6, 4, false, ink, .53)
    edge(f, "TOPLEFT", "TOPRIGHT", 10, 2, 2, 2, 3, false, ink)
    edge(f, "BOTTOMLEFT", "BOTTOMRIGHT", -2, -2, -10, -2, 3, false, ink)
    edge(f, "TOPLEFT", "BOTTOMLEFT", -2, -10, -2, -2, 3, true, ink)
    edge(f, "TOPRIGHT", "BOTTOMRIGHT", 2, 2, 2, 10, 3, true, ink)
    for _, side in ipairs({ "tl", "br" }) do
        local pos = side == "tl" and "TOPLEFT" or "BOTTOMRIGHT"
        local d = side == "tl" and -2 or 2
        local t = region(f, "BORDER", -2, "edge10-" .. side, ink)
        t:SetPoint(pos, f, pos, d, -d)
        t:SetSize(32, 32)
    end
    edge(f, "TOPLEFT", "TOPRIGHT", 11, -1, -1, -1, 1, false, steel, .8)
    edge(f, "BOTTOMLEFT", "BOTTOMRIGHT", 1, 1, -11, 1, 1, false, steel, .75)
end

function Skin.WindowAlpha(f, a)
    if not f.__ezSkinWindow then return false end
    for _, t in ipairs(f.__ezSkinWindow) do t:SetAlpha(a) end
    return true
end

function Skin.Rule(line)
    line:SetTexture(media .. "fade")
    line:SetVertexColor(gold[1], gold[2], gold[3], 1)
end

-- Keep the native title, portrait, close button and docking behavior.
function Skin.PortraitWindow(f)
    if f.NineSlice then f.NineSlice:Hide() end
    if f.Bg then f.Bg:Hide() end
    if f.TitleBg then f.TitleBg:Hide() end
    Skin.Window(f)
end

-- A header can be a dedicated child frame or a texture on the window.
function Skin.Header(f, line, band)
    if f.__ezSkinHeader then return end
    f.__ezSkinHeader = true
    if band then band:Hide() else clearPanel(f) end
    local bar = band or f
    local bg = { .114, .157, .192 }
    local tl = region(f, "BACKGROUND", 1, "cut10-tl", bg)
    tl:SetPoint("TOPLEFT", bar, "TOPLEFT")
    tl:SetSize(12, 12)
    tl:SetTexCoord(0, .375, 0, .375)
    stretch(region(f, "BACKGROUND", 1, nil, bg), bar, 12, 0, 0, 0)
    local tail = region(f, "BACKGROUND", 1, nil, bg)
    tail:SetPoint("TOPLEFT", bar, "TOPLEFT", 0, -12)
    tail:SetPoint("BOTTOMLEFT", bar, "BOTTOMLEFT")
    tail:SetWidth(12)
    stretch(region(f, "BACKGROUND", 2, "title", ink, .75), bar, 10, 2, 1, 2)
    local stripes = region(f, "BACKGROUND", 3, "stripes", steel, .23, true)
    stripes:SetPoint("TOPRIGHT", bar, "TOPRIGHT", -2, -2)
    stripes:SetPoint("BOTTOMRIGHT", bar, "BOTTOMRIGHT", -2, 3)
    stripes:SetWidth(92)
    Skin.Rule(line)
end

function Skin.Section(label)
    if label.__ezSkinRibbon then return end
    local parent = label:GetParent()
    local t = region(parent, "BORDER", 1, "ribbon", { 1, 1, 1 })
    t:SetPoint("LEFT", label, "LEFT", -10, 0)
    t:SetPoint("RIGHT", label, "RIGHT", 10, 0)
    t:SetHeight(20)
    label.__ezSkinRibbon = t
    if label.SetShadowColor and label.SetShadowOffset then
        label:SetShadowColor(0, 0, 0, 1)
        label:SetShadowOffset(1, -1)
    end
end

function Skin.Card(f)
    if f.__ezSkinCard then return end
    f.__ezSkinCard = true
    stretch(region(f, "BACKGROUND", -8, nil, ink, .85), f, -1, -1, -1, -1)
    edge(f, "TOPLEFT", "TOPRIGHT", 2, -1, -2, -1, 1, false, steel, .84)
    edge(f, "BOTTOMLEFT", "BOTTOMRIGHT", 1, 1, -1, 1, 2, false, ink, .52)
    local mark = region(f, "BORDER", -2, "stripes", { .72, .84, .91 }, .075, true)
    mark:SetPoint("TOPRIGHT", -2, -2)
    mark:SetSize(48, 16)
end

function Skin.Input(f)
    if f.__ezSkinInput then return end
    f.__ezSkinInput = true
    stretch(region(f, "BACKGROUND", -8, nil, ink, .77), f, -1, -1, -1, -1)
    edge(f, "TOPLEFT", "TOPRIGHT", 1, -1, -1, -1, 2, false, ink, .62)
    edge(f, "BOTTOMLEFT", "BOTTOMRIGHT", 1, 1, -1, 1, 1, false, steel, .65)
end

-- The template still controls checked, disabled and highlight textures.
function Skin.Check(b)
    local normal = b.GetNormalTexture and b:GetNormalTexture()
    if normal then normal:SetTexture(media .. "box") end
    local pushed = b.GetPushedTexture and b:GetPushedTexture()
    if pushed then pushed:SetTexture(media .. "box") end
end

local function press(b)
    if b:IsEnabled() then b.__ezSkinFace:SetAlpha(.36) end
end
local function release(b)
    b.__ezSkinFace:SetAlpha(1)
end

function Skin.Button(b, tone)
    if not b.__ezSkinFace then
        b.__ezSkinRim = stretch(region(b, "BACKGROUND", -8, nil, ink), b, -1, -1, -1, -1)
        b.__ezSkinFace = stretch(region(b, "BORDER", 1, "bevel", tones.steel), b, 1, 1, 1, 1)
        b:HookScript("OnMouseDown", press)
        b:HookScript("OnMouseUp", release)
        b:HookScript("OnLeave", release)
        b:HookScript("OnHide", release)
    end
    local c = tones[tone] or tones.steel
    b.__ezSkinFace:SetVertexColor(c[1], c[2], c[3])
end

function Skin.FlatRow(b)
    if b.__ezSkinFace then
        b.__ezSkinRim:Hide()
        b.__ezSkinFace:Hide()
    end
    if b.__ezSkinStripe then
        b.__ezSkinStripe:Hide()
        b.__ezSkinSelected:Hide()
    end
    b.__ezSkinRow = true
end

-- Rows are recycled. Keep their item-quality and hover colors underneath.
function Skin.Row(f, active)
    if not f.__ezSkinSeparator then
        f.__ezSkinSeparator = edge(f, "BOTTOMLEFT", "BOTTOMRIGHT", 3, 0, -3, 0, 1, false, ink, .60)
    end
    if active and not f.__ezSkinMark then
        local t = region(f, "BORDER", 1, "stripes", gold, .13, true)
        t:SetPoint("TOPRIGHT", -1, -1)
        t:SetPoint("BOTTOMRIGHT", -1, 1)
        t:SetWidth(32)
        f.__ezSkinMark = t
    end
    if f.__ezSkinMark then f.__ezSkinMark:SetShown(active and true or false) end
end

function Skin.Select(b, selected)
    if b.__ezSkinRow then return end
    if not b.__ezSkinFace then Skin.Button(b) end
    if selected then
        if not b.__ezSkinStripe then
            b.__ezSkinSelected = stretch(region(b, "BORDER", 1, nil, { .18, .145, .085 }), b, 1, 1, 1, 1)
            b.__ezSkinStripe = stretch(region(b, "BORDER", 2, "stripes", gold, .14, true), b, 1, 1, 1, 1)
        end
        b.__ezSkinRim:SetColorTexture(gold[1], gold[2], gold[3], 1)
        b.__ezSkinFace:Hide()
        b.__ezSkinSelected:Show()
        b.__ezSkinStripe:Show()
    else
        b.__ezSkinRim:SetColorTexture(ink[1], ink[2], ink[3], 1)
        b.__ezSkinFace:Show()
        if b.__ezSkinStripe then
            b.__ezSkinStripe:Hide()
            b.__ezSkinSelected:Hide()
        end
    end
end

function Skin.Scroll(track, thumb)
    track:SetColorTexture(.036, .055, .075, .98)
    thumb:SetTexture(media .. "bevel")
    thumb:SetVertexColor(.48, .67, .79)
end
