print("1")

local cloneref = cloneref or function(o) return o end

local Players = cloneref(game:GetService("Players"))
local RunService = cloneref(game:GetService("RunService"))
local UserInputService = cloneref(game:GetService("UserInputService"))
local HttpService = cloneref(game:GetService("HttpService"))
local LocalPlayer = Players.LocalPlayer

local rgb = Color3.fromRGB
local floor = math.floor
local clamp = math.clamp
local mmin = math.min
local mmax = math.max
local huge = math.huge
local sqrt = math.sqrt
local abs = math.abs
local deg = math.deg
local atan2 = math.atan2
local newInstance = Instance.new
local fromOffset = UDim2.fromOffset
local fromScale = UDim2.fromScale
local v2 = Vector2.new
local v3 = Vector3.new
local tfind = table.find
local tclear = table.clear
local clock = os.clock
local pcall = pcall
local pairs = pairs
local ipairs = ipairs
local type = type
local typeof = typeof
local tostring = tostring

local espModule = {}

local HITBOX_HEAD = { "Bip001 Head" }
local HITBOX_BODY = { "Bip001 Spine1", "Bip001 L Thigh", "Bip001 L Calf", "Bip001 R Thigh", "Bip001 R Calf" }
local HITBOX_BONES = {
    { "Bip001 Head", "Bip001 Spine1" },
    { "Bip001 Spine1", "Bip001 L Thigh" }, { "Bip001 L Thigh", "Bip001 L Calf" },
    { "Bip001 Spine1", "Bip001 R Thigh" }, { "Bip001 R Thigh", "Bip001 R Calf" },
}

local ARMOR_DEFAULT = { rgb(60, 160, 255), rgb(40, 110, 230), rgb(20, 60, 170) }

local CHAMS_DESIGNS = {
    Chams = { Style = 0 },
}

local CHAMS_DESIGN_NAMES = {"Chams"}

local function chamsFromDesign(name, into)
    into = into or {}
    into.Design = "Chams"
    return into
end

local function entitySettings(p)
    local armor = p.armor or ARMOR_DEFAULT
    return {
        Enabled = false,
        BoxEnabled = false, BoxType = "Corner", Thickness = 1, LineColor = p.main,
        BoxGlow = false,
        BoxFill = false, BoxFillColor1 = p.fill1, BoxFillColor2 = p.fill2, BoxFillTransparency = 0.7,
        BoxFillRotation = 0, BoxFillSpeed = 2,
        Chams = false, ChamsType = "Shader",
        AdornmentTransparency = 0.55, AdornmentGlowTransparency = 0.78,
        ChamsSettings = chamsFromDesign("Chams", {
            VisibleColor = p.c1 or rgb(255, 255, 255),
            InvisibleColor = p.c2 or rgb(40, 40, 40),
            FillTransparency = 0.35,
            OutlineTransparency = 0,
        }),
        Names = false, NameType = "Display", NameColor = p.text1, NameColor2 = p.text2, NamePos = "Top",
        Distance = false, DistanceColor = p.text1, DistanceColor2 = p.text2, DistancePos = "Right",
        Tool = false, ToolColor = p.text1, ToolColor2 = p.text2, ToolPos = "Bottom",
        Flags = false, SelectedFlags = {"Walking", "Jumping", "Swimming", "Dih"},
        FlagColor1 = rgb(255, 255, 255), FlagColor2 = rgb(200, 200, 200), FlagsPos = "Right",
        HealthBar = false, HealthText = false, HealthBarPos = "Left",
        HealthHigh = p.health[1], HealthMid = p.health[2], HealthLow = p.health[3],
        ArmorBar = false, ArmorBarPos = "Left",
        ArmorHigh = armor[1], ArmorMid = armor[2], ArmorLow = armor[3],
        HeadDot = false, HeadDotColor = rgb(255, 255, 255), HeadDotSize = 20, HeadDotOutlineThickness = 1,
        Skeleton = false, SkeletonThickness = 1, SkeletonMaxDistance = 400, SkeletonColor = p.main, SkeletonColor2 = p.skel2,
        Tracers = false, TracerThickness = 1, TracerOrigin = "Bottom", TracerColor = p.main,
        TextSize = 12,
    }
end

espModule.Settings = {
    RefreshRate = 144,
    MaxDistance = 1200,
    BoxMode = "Dynamic",
    BoxSmoothing = 0,
    TextFont = "Tahoma Modern",
    FlagsFont = "Tahoma Modern",
    HealthFont = "Tahoma Modern",
    TextGradientAnimated = true,
    Enemy = entitySettings({
        c1 = rgb(255, 255, 255), c2 = rgb(180, 180, 180),
        main = rgb(255, 80, 80), fill1 = rgb(255, 80, 80), fill2 = rgb(255, 40, 40), skel2 = rgb(200, 200, 200),
        text1 = rgb(255, 255, 255), text2 = rgb(200, 200, 200),
        health = {rgb(0, 255, 100), rgb(255, 255, 0), rgb(255, 40, 40)},
        armor = {rgb(60, 160, 255), rgb(40, 110, 230), rgb(20, 60, 170)},
    }),
    Teammate = entitySettings({
        c1 = rgb(255, 255, 255), c2 = rgb(180, 180, 180),
        main = rgb(0, 180, 255), fill1 = rgb(0, 180, 255), fill2 = rgb(0, 100, 200), skel2 = rgb(100, 150, 200),
        text1 = rgb(180, 230, 255), text2 = rgb(100, 150, 200),
        health = {rgb(0, 200, 255), rgb(100, 200, 255), rgb(30, 80, 140)},
        armor = {rgb(200, 140, 255), rgb(160, 100, 230), rgb(100, 60, 170)},
    }),
    AI = entitySettings({
        c1 = rgb(255, 255, 255), c2 = rgb(180, 180, 180),
        main = rgb(255, 200, 50), fill1 = rgb(255, 200, 50), fill2 = rgb(255, 150, 0), skel2 = rgb(200, 150, 50),
        text1 = rgb(255, 255, 255), text2 = rgb(200, 200, 200),
        health = {rgb(0, 255, 100), rgb(255, 255, 0), rgb(255, 40, 40)},
        armor = {rgb(60, 160, 255), rgb(40, 110, 230), rgb(20, 60, 170)},
    }),
    Items = {
        Enabled = false, MaxDistance = 200, TextSize = 12,
        ShowNames = false, ShowDistance = false, ShowContents = false,
        Chams = false, ChamsFillTransparency = 0.3,
    },
}

espModule.Fonts = {}
espModule.FontNames = {}
espModule.FontsReady = false
espModule.CustomFlags = {}
espModule.CustomAIs = {}
espModule.CustomEntities = espModule.CustomAIs
espModule.CustomItems = {}
espModule.ChamsDesigns = CHAMS_DESIGNS
espModule.ChamsDesignNames = CHAMS_DESIGN_NAMES
espModule.ChamsPresetNames = CHAMS_DESIGN_NAMES
espModule.ChamsPresets = CHAMS_DESIGNS

local registryListeners = {}
local fontListeners = {}

local function fireRegistry()
    for _, fn in ipairs(registryListeners) do task.spawn(fn) end
end

function espModule.OnRegistryChanged(fn)
    registryListeners[#registryListeners + 1] = fn
end

function espModule.OnFontsReady(fn)
    if espModule.FontsReady then
        task.spawn(fn)
    else
        fontListeners[#fontListeners + 1] = fn
    end
end

local function sortedKeys(tbl)
    local out = {}
    for key in pairs(tbl) do out[#out + 1] = key end
    table.sort(out)
    return out
end

function espModule.GetAINames() return sortedKeys(espModule.CustomAIs) end
function espModule.GetItemNames() return sortedKeys(espModule.CustomItems) end

function espModule.GetFlagNames()
    local out = {"Walking", "Jumping", "Swimming"}
    for _, name in ipairs(sortedKeys(espModule.CustomFlags)) do out[#out + 1] = name end
    return out
end

function espModule.GetChamsDesignNames() return CHAMS_DESIGN_NAMES end
function espModule.GetChamsPresetNames() return CHAMS_DESIGN_NAMES end

function espModule:SetChamsDesign(name, target)
    local s = self.Settings
    local groups = {s.Enemy, s.Teammate, s.AI}
    if type(target) == "string" then
        groups = {s[target]}
    elseif type(target) == "table" then
        groups = {target}
    end
    for _, g in ipairs(groups) do
        if g and g.ChamsSettings then chamsFromDesign(name, g.ChamsSettings) end
    end
    return true
end

function espModule:SetChamsPreset(name, target)
    return self:SetChamsDesign(name, target)
end

function espModule:AddFlag(name, func)
    self.CustomFlags[name] = { Func = func }
    fireRegistry()
end

function espModule:RemoveFlag(name)
    self.CustomFlags[name] = nil
    fireRegistry()
end

function espModule:AddAI(name, source, options)
    if type(name) ~= "string" or name == "" or source == nil then return nil end
    self.CustomAIs[name] = { Source = source, Options = options or {}, Cache = nil, CacheAt = 0 }
    fireRegistry()
    return name
end

function espModule:AddEntity(name, source, options)
    return self:AddAI(name, source, options)
end

function espModule:AddItem(name, source, options)
    local items = self.Settings.Items
    if type(name) ~= "string" or name == "" or source == nil then return nil end
    if name == "Enabled" or name == "MaxDistance" or name == "TextSize" or name == "ShowNames"
        or name == "ShowDistance" or name == "ShowContents" or name == "Chams" or name == "ChamsFillTransparency" then
        return nil
    end
    options = options or {}
    if type(items[name]) ~= "table" then
        items[name] = { Enabled = options.Enabled == true, Color = options.Color or rgb(255, 255, 255) }
    elseif options.Color then
        items[name].Color = options.Color
    end
    self.CustomItems[name] = { Source = source, Options = options, Cache = nil, CacheAt = 0 }
    fireRegistry()
    return name
end

local fontFiles = {
    {"Tahoma", "Tahoma.ttf"}, {"Tahoma Bold", "tahoma_bold.ttf"},
    {"Tahoma Modern Bold", "Tahoma-Modern-Bold.ttf"}, {"Tahoma Modern", "Tahoma-Modern.ttf"},
    {"Comfortaa", "Comfortaa-Regular.ttf"}, {"HankenGrotesk", "HankenGrotesk-SemiBold.ttf"},
    {"Inter Medium", "Inter_28pt-Medium.ttf"}, {"Inter SemiBold", "Inter_28pt-SemiBold.ttf"},
    {"Light Modern", "Light Modern.ttf"}, {"Minecraftia", "Minecraftia-Regular.ttf"},
    {"ProggyClean", "ProggyClean.ttf"}, {"ProggyTiny", "ProggyTiny.ttf"},
    {"Rubik", "Rubik-Regular.ttf"}, {"Verdana", "Verdana-Font.ttf"},
    {"Tahoma 8px", "fs-tahoma-8px.ttf"}, {"Open Sans PX", "open-sans-px.ttf"},
    {"Smallest Pixel-7", "smallest_pixel-7.ttf"},
    {"Gojiberry Quibble", "GojiberryQuibbleFreeRegular-7OldK.ttf"},
}

for _, entry in ipairs(fontFiles) do
    espModule.FontNames[#espModule.FontNames + 1] = entry[1]
end

local fallbackFont = Font.new("rbxasset://fonts/families/GothamSSm.json")

local fontFileMap = {}
for _, entry in ipairs(fontFiles) do fontFileMap[entry[1]] = entry[2] end

local fontPending, fontFailAt = {}, {}

local function fsReady()
    return typeof(writefile) == "function"
        and typeof(isfile) == "function"
        and typeof(getcustomasset) == "function"
end

local function loadOneFont(name)
    if espModule.Fonts[name] then return true end
    local file = fontFileMap[name]
    if not file or fontPending[name] or not fsReady() then return false end
    fontPending[name] = true
    local ok, font = pcall(function()
        local path = "catware_fonts/" .. file
        if not isfile(path) then
            local url = "https://raw.githubusercontent.com/personalvalor/Catware/refs/heads/main/fonts/" .. (file:gsub(" ", "%%20"))
            local data = game:HttpGet(url)
            if type(data) ~= "string" or #data < 100 then
                error("font download failed")
            end
            writefile(path, data)
        end
        local jsonPath = "catware_fonts/" .. (name:gsub("%s", "_")) .. ".json"
        writefile(jsonPath, HttpService:JSONEncode({
            name = name,
            faces = {{
                name = "Regular",
                weight = 400,
                style = "normal",
                assetId = getcustomasset(path),
            }},
        }))
        return Font.new(getcustomasset(jsonPath), Enum.FontWeight.Regular, Enum.FontStyle.Normal)
    end)
    fontPending[name] = nil
    if ok and font then
        espModule.Fonts[name] = font
        return true
    end
    fontFailAt[name] = clock()
    return false
end

local function requestFont(name)
    if espModule.Fonts[name] or fontPending[name] or not fontFileMap[name] then return end
    local failed = fontFailAt[name]
    if failed and clock() - failed < 20 then return end
    if not fsReady() then return end
    task.spawn(loadOneFont, name)
end

local function getFont(name)
    local fonts = espModule.Fonts
    local f = fonts[name]
    if f then return f end
    requestFont(name)
    return fonts["Tahoma"] or fonts["Tahoma Modern"] or fonts["Tahoma 8px"] or fallbackFont
end

local function finishFonts()
    if not next(espModule.Fonts) then
        pcall(function()
            espModule.Fonts["Tahoma"] = Font.fromEnum(Enum.Font.Code)
            espModule.Fonts["Gojiberry Quibble"] = Font.fromEnum(Enum.Font.Code)
        end)
    end
    espModule.FontsReady = true
    for _, fn in ipairs(fontListeners) do task.spawn(fn) end
    tclear(fontListeners)
end

local function loadFonts()
    if not fsReady() then
        finishFonts()
        return
    end
    pcall(function()
        if typeof(makefolder) == "function" then
            if not (typeof(isfolder) == "function" and isfolder("catware_fonts")) then
                makefolder("catware_fonts")
            end
        end
    end)
    local s = espModule.Settings
    local order, seen = {}, {}
    local function push(n)
        if n and not seen[n] and fontFileMap[n] then
            seen[n] = true
            order[#order + 1] = n
        end
    end
    push(s.TextFont)
    push(s.FlagsFont)
    push(s.HealthFont)
    push("Tahoma")
    push("Gojiberry Quibble")
    for _, entry in ipairs(fontFiles) do push(entry[1]) end
    local left = #order
    for _, n in ipairs(order) do
        task.spawn(function()
            loadOneFont(n)
            left -= 1
            if left == 0 then finishFonts() end
        end)
    end
end

local function getTeamValue(plr)
    if not plr then return nil end
    local t = plr:GetAttribute("Team")
    if t ~= nil then return t end
    local char = plr.Character
    if char then
        t = char:GetAttribute("Team")
        if t ~= nil then return t end
    end
    if plr.Team then return plr.Team.Name end
    return nil
end

espModule.IsTeam = function(plr)
    if not plr or plr == LocalPlayer then return false end
    if game.PlaceId == 72920620366355 then
        local myTeam = getTeamValue(LocalPlayer)
        local theirTeam = getTeamValue(plr)
        if myTeam == nil or theirTeam == nil then return false end
        return myTeam == theirTeam
    end
    if plr.Team and LocalPlayer.Team and plr.Team == LocalPlayer.Team then return true end
    local character = plr.Character
    return character ~= nil and character:FindFirstChild("SquadBillboard") ~= nil
end

function espModule:SetTeamCheck(fn)
    if type(fn) == "function" then self.IsTeam = fn end
end

task.spawn(function()
    local ok, fn = pcall(function()
        return loadstring(game:HttpGet("https://raw.githubusercontent.com/personalvalor/Catware/refs/heads/main/TeamCheck.lua"))()
    end)
    if ok and type(fn) == "function" then
        local original = fn
        espModule.IsTeam = function(plr)
            if not plr or plr == LocalPlayer then return false end
            if game.PlaceId == 72920620366355 then
                local myTeam = getTeamValue(LocalPlayer)
                local theirTeam = getTeamValue(plr)
                if myTeam == nil or theirTeam == nil then return false end
                return myTeam == theirTeam
            end
            return original(plr)
        end
    end
end)

function espModule.HealthColor(t, high, mid, low)
    t = clamp(t, 0, 1)
    if t >= 0.5 then return mid:Lerp(high, (t - 0.5) * 2) end
    return low:Lerp(mid, t * 2)
end

local LAY = { flagLines = {} }
local LPOOL = {}
local FPOOL = {}
local LOFF = { Top = 0, Bottom = 0, Left = 0, Right = 0 }
local LROWS = { Left = 0, Right = 0 }
local LITEMS = {}
for i = 1, 5 do LITEMS[i] = { key = "", kind = "", side = "", slot = 0, n = 0 } end
local SIDE_OK = { Top = true, Bottom = true, Left = true, Right = true }
local LPAD = 2
local lstep = 12

local function pickSide(v, d)
    if SIDE_OK[v] then return v end
    return d
end

local function poolGet(key)
    local t = LPOOL[key]
    if not t then
        t = {}
        LPOOL[key] = t
    end
    return t
end

local function layBar(key, side, x, y, w, h)
    local r = poolGet(key)
    if side == "Left" then
        local gap, thick = 3, 1
        r.x, r.y, r.w, r.h, r.vertical = x - gap - thick - LOFF.Left, y, thick, h, true
        LOFF.Left += gap + thick
    elseif side == "Right" then
        local gap, thick = 3, 1
        r.x, r.y, r.w, r.h, r.vertical = x + w + gap + LOFF.Right, y, thick, h, true
        LOFF.Right += gap + thick
    elseif side == "Top" then
        local gap, thick = 4, 2
        r.x, r.y, r.w, r.h, r.vertical = x, y - gap - thick - LOFF.Top, w, thick, false
        LOFF.Top += gap + thick
    else
        local gap, thick = 4, 2
        r.x, r.y, r.w, r.h, r.vertical = x, y + h + gap + LOFF.Bottom, w, thick, false
        LOFF.Bottom += gap + thick
    end
    r.side = side
    LAY[key] = r
    return r.x, r.y
end

local function layText(r, side, x, y, w, h)
    if side == "Top" then
        r.x, r.y, r.ax, r.ay = x + w * 0.5, y - LPAD - LOFF.Top, 0.5, 1
        LOFF.Top += lstep
    elseif side == "Bottom" then
        r.x, r.y, r.ax, r.ay = x + w * 0.5, y + h + LPAD + LOFF.Bottom, 0.5, 0
        LOFF.Bottom += lstep
    elseif side == "Left" then
        r.x, r.y, r.ax, r.ay = x - LPAD - LOFF.Left, y - 1 + LROWS.Left * lstep, 1, 0
        LROWS.Left += 1
    else
        r.x, r.y, r.ax, r.ay = x + w + LPAD + LOFF.Right, y - 1 + LROWS.Right * lstep, 0, 0
        LROWS.Right += 1
    end
    return r
end

local function layHealth(side, cfg, x, y, w, h, size, ratio)
    local rx, ry = layBar("health", side, x, y, w, h)
    if cfg.HealthText then
        local r = poolGet("healthText")
        local ty = clamp(y + h - h * ratio - 5, y - 2, y + h - 10)
        local tx = clamp(x + w * ratio, x, x + w)
        if side == "Left" then
            r.x, r.y, r.ax, r.ay = rx - LPAD, ty, 1, 0
            LOFF.Left += 16
        elseif side == "Right" then
            r.x, r.y, r.ax, r.ay = rx + LPAD, ty, 0, 0
            LOFF.Right += 16
        elseif side == "Top" then
            r.x, r.y, r.ax, r.ay = tx, ry - LPAD, 0.5, 1
            LOFF.Top += size + 2
        else
            r.x, r.y, r.ax, r.ay = tx, ry + LPAD, 0.5, 0
            LOFF.Bottom += size + 2
        end
        LAY.healthText = r
    end
end

local function setItem(i, key, kind, side, slot, n)
    local it = LITEMS[i]
    it.key, it.kind, it.side, it.slot, it.n = key, kind, side, slot, n
end

function espModule.Layout(cfg, x, y, w, h, o)
    local size = o.size or 12
    local ratio = o.ratio or 1
    lstep = size

    LAY.health, LAY.armor, LAY.name, LAY.distance, LAY.tool, LAY.healthText = nil, nil, nil, nil, nil, nil
    LOFF.Top, LOFF.Bottom, LOFF.Left, LOFF.Right = 0, 0, 0, 0
    LROWS.Left, LROWS.Right = 0, 0

    local n = 0
    if o.health then
        n += 1
        setItem(n, "health", "healthbar", pickSide(cfg.HealthBarPos, "Left"), cfg.HealthBarSlot or 1, 1)
    end
    if o.armor then
        n += 1
        setItem(n, "armor", "bar", pickSide(cfg.ArmorBarPos, "Left"), cfg.ArmorBarSlot or 2, 2)
    end
    if cfg.Names then
        n += 1
        setItem(n, "name", "text", pickSide(cfg.NamePos, "Top"), cfg.NameSlot or 3, 3)
    end
    if cfg.Distance and not (cfg.Names and cfg.DistancePos == "Name") then
        n += 1
        setItem(n, "distance", "text", pickSide(cfg.DistancePos, "Right"), cfg.DistanceSlot or 4, 4)
    end
    if cfg.Tool then
        n += 1
        setItem(n, "tool", "text", pickSide(cfg.ToolPos, "Bottom"), cfg.ToolSlot or 5, 5)
    end

    for i = 2, n do
        local it = LITEMS[i]
        local j = i - 1
        while j >= 1 and (LITEMS[j].slot > it.slot or (LITEMS[j].slot == it.slot and LITEMS[j].n > it.n)) do
            LITEMS[j + 1] = LITEMS[j]
            j -= 1
        end
        LITEMS[j + 1] = it
    end

    for i = 1, n do
        local it = LITEMS[i]
        if it.kind == "healthbar" then
            layHealth(it.side, cfg, x, y, w, h, size, ratio)
        elseif it.kind == "bar" then
            layBar(it.key, it.side, x, y, w, h)
        elseif it.side ~= "Left" and it.side ~= "Right" then
            LAY[it.key] = layText(poolGet(it.key), it.side, x, y, w, h)
        end
    end
    for i = 1, n do
        local it = LITEMS[i]
        if it.kind == "text" and (it.side == "Left" or it.side == "Right") then
            LAY[it.key] = layText(poolGet(it.key), it.side, x, y, w, h)
        end
    end

    local fc = o.flagCount or 0
    local count = (cfg.Flags and fc > 0) and fc or 0
    local lines = LAY.flagLines
    for i = #lines, count + 1, -1 do lines[i] = nil end
    if count > 0 then
        local side = pickSide(cfg.FlagsPos, "Right")
        for i = 1, count do
            local r = FPOOL[i]
            if not r then
                r = {}
                FPOOL[i] = r
            end
            lines[i] = layText(r, side, x, y, w, h)
        end
    end

    return LAY
end

local view = {
    frame = 0, time = 0, dt = 0, fade = 1, angle = 0,
    x = 0, y = 0, z = 0, w = 0, h = 0, f = 0,
    r00 = 1, r01 = 0, r02 = 0, r10 = 0, r11 = 1, r12 = 0, r20 = 0, r21 = 0, r22 = 1,
}

local camX, camY, camZ = 0, 0, 0
local c00, c01, c02, c10, c11, c12, c20, c21, c22 = 1, 0, 0, 0, 1, 0, 0, 0, 1
local viewW, viewH, viewF = 0, 0, 0
local tan, rad = math.tan, math.rad

local function updateView(cam)
    local x, y, z, r00, r01, r02, r10, r11, r12, r20, r21, r22 = cam.CFrame:GetComponents()
    local size = cam.ViewportSize
    camX, camY, camZ = x, y, z
    c00, c01, c02, c10, c11, c12, c20, c21, c22 = r00, r01, r02, r10, r11, r12, r20, r21, r22
    viewW, viewH = size.X, size.Y
    viewF = size.Y * 0.5 / tan(rad(cam.FieldOfView) * 0.5)
    view.x, view.y, view.z = x, y, z
    view.r00, view.r01, view.r02 = r00, r01, r02
    view.r10, view.r11, view.r12 = r10, r11, r12
    view.r20, view.r21, view.r22 = r20, r21, r22
    view.w, view.h, view.f = viewW, viewH, viewF
end

local function project(px, py, pz)
    local cam = workspace.CurrentCamera
    if not cam then return nil end

    local pos, onScreen = cam:WorldToViewportPoint(Vector3.new(px, py, pz))
    if not onScreen or pos.Z < 0.05 then
        return nil
    end

    return pos.X, pos.Y, pos.Z
end

local Renderer = {}
Renderer.__index = Renderer

local textX = {
    ["0"] = 6, ["1"] = 6, ["2"] = 6, ["3"] = 6, ["4"] = 6, ["5"] = 6, ["6"] = 6, ["7"] = 6, ["8"] = 6, ["9"] = 6,
    ["A"] = 7, ["B"] = 7, ["C"] = 7, ["D"] = 7, ["E"] = 6, ["F"] = 6, ["G"] = 7, ["H"] = 7, ["I"] = 3, ["J"] = 6,
    ["K"] = 7, ["L"] = 6, ["M"] = 8, ["N"] = 7, ["O"] = 7, ["P"] = 7, ["Q"] = 7, ["R"] = 7, ["S"] = 7, ["T"] = 6,
    ["U"] = 7, ["V"] = 7, ["W"] = 9, ["X"] = 7, ["Y"] = 7, ["Z"] = 6,
    ["a"] = 6, ["b"] = 6, ["c"] = 6, ["d"] = 6, ["e"] = 6, ["f"] = 4, ["g"] = 6, ["h"] = 6, ["i"] = 3, ["j"] = 3,
    ["k"] = 6, ["l"] = 3, ["m"] = 9, ["n"] = 6, ["o"] = 6, ["p"] = 6, ["q"] = 6, ["r"] = 4, ["s"] = 6, ["t"] = 4,
    ["u"] = 6, ["v"] = 6, ["w"] = 8, ["x"] = 6, ["y"] = 6, ["z"] = 6,
    [" "] = 3, ["."] = 3, [","] = 3, ["-"] = 4, ["_"] = 6, [":"] = 3, ["/"] = 4, ["\\"] = 4, ["("] = 4, [")"] = 4,
}

function Renderer.new(parent)
    local self = setmetatable({}, Renderer)
    self.parent = parent
    self.pool = {}
    self.used = {}
    self.frame = 0
    return self
end

function Renderer:Get(class, key)
    local list = self.pool[class]
    if not list then
        list = {}
        self.pool[class] = list
    end
    local item = list[#list]
    if item then
        list[#list] = nil
        item.Visible = true
        self.used[#self.used + 1] = item
        return item
    end
    item = newInstance(class)
    item.Parent = self.parent
    item.Visible = true
    self.used[#self.used + 1] = item
    return item
end

function Renderer:Begin()
    self.frame += 1
end

function Renderer:End()
    for i = #self.used, 1, -1 do
        local item = self.used[i]
        if item._frame ~= self.frame then
            item.Visible = false
            local class = item.ClassName
            local list = self.pool[class]
            if not list then
                list = {}
                self.pool[class] = list
            end
            list[#list + 1] = item
            self.used[i] = self.used[#self.used]
            self.used[#self.used] = nil
        end
    end
end

function Renderer:Clear()
    for i = #self.used, 1, -1 do
        local item = self.used[i]
        item.Visible = false
        local class = item.ClassName
        local list = self.pool[class]
        if not list then
            list = {}
            self.pool[class] = list
        end
        list[#list + 1] = item
        self.used[i] = nil
    end
end

function Renderer:Destroy()
    self:Clear()
    for _, list in pairs(self.pool) do
        for _, item in ipairs(list) do
            item:Destroy()
        end
    end
    tclear(self.pool)
    tclear(self.used)
end

function Renderer:Line(x1, y1, x2, y2, thick, c1, c2, tr)
    local f = self:Get("Frame", "line")
    f._frame = self.frame
    local dx, dy = x2 - x1, y2 - y1
    local len = sqrt(dx * dx + dy * dy)
    if len < 0.5 then
        f.Visible = false
        return
    end
    f.BackgroundColor3 = c1
    f.BackgroundTransparency = tr
    f.BorderSizePixel = 0
    f.AnchorPoint = v2(0.5, 0.5)
    f.Size = fromOffset(len, thick)
    f.Position = fromOffset((x1 + x2) * 0.5, (y1 + y2) * 0.5)
    f.Rotation = deg(atan2(dy, dx))
    f.ZIndex = 2
end

function Renderer:Full(x, y, w, h, thick, color, tr)
    local t = thick
    self:Line(x, y, x + w, y, t, color, color, tr)
    self:Line(x + w, y, x + w, y + h, t, color, color, tr)
    self:Line(x + w, y + h, x, y + h, t, color, color, tr)
    self:Line(x, y + h, x, y, t, color, color, tr)
end

function Renderer:Corner(x, y, w, h, thick, color, tr)
    local len = mmin(w, h) * 0.25
    local t = thick
    self:Line(x, y, x + len, y, t, color, color, tr)
    self:Line(x, y, x, y + len, t, color, color, tr)
    self:Line(x + w, y, x + w - len, y, t, color, color, tr)
    self:Line(x + w, y, x + w, y + len, t, color, color, tr)
    self:Line(x, y + h, x + len, y + h, t, color, color, tr)
    self:Line(x, y + h, x, y + h - len, t, color, color, tr)
    self:Line(x + w, y + h, x + w - len, y + h, t, color, color, tr)
    self:Line(x + w, y + h, x + w, y + h - len, t, color, color, tr)
end

function Renderer:Glow(key, x, y, w, h, color, tr)
    local f = self:Get("Frame", key)
    f._frame = self.frame
    f.BackgroundColor3 = color
    f.BackgroundTransparency = tr
    f.BorderSizePixel = 0
    f.Position = fromOffset(x - 2, y - 2)
    f.Size = fromOffset(w + 4, h + 4)
    f.ZIndex = 1
end

function Renderer:Fill(key, x, y, w, h, c1, c2, ang, tr)
    local f = self:Get("Frame", key)
    f._frame = self.frame
    f.BackgroundColor3 = c1
    f.BackgroundTransparency = tr
    f.BorderSizePixel = 0
    f.Position = fromOffset(x, y)
    f.Size = fromOffset(w, h)
    f.ZIndex = 1
    local g = f:FindFirstChildOfClass("UIGradient")
    if not g then
        g = newInstance("UIGradient")
        g.Parent = f
    end
    g.Color = ColorSequence.new({
        ColorSequenceKeypoint.new(0, c1),
        ColorSequenceKeypoint.new(1, c2),
    })
    g.Rotation = ang or 0
end

function Renderer:Bar(key, x, y, w, h, ratio, vertical, high, mid, low, tr)
    local bg = self:Get("Frame", key .. "bg")
    bg._frame = self.frame
    bg.BackgroundColor3 = rgb(20, 20, 20)
    bg.BackgroundTransparency = tr * 0.5
    bg.BorderSizePixel = 0
    bg.Position = fromOffset(x, y)
    bg.Size = fromOffset(w, h)
    bg.ZIndex = 2

    local fill = self:Get("Frame", key)
    fill._frame = self.frame
    local col = espModule.HealthColor(ratio, high, mid, low)
    fill.BackgroundColor3 = col
    fill.BackgroundTransparency = tr
    fill.BorderSizePixel = 0
    fill.ZIndex = 3
    if vertical then
        local fh = h * ratio
        fill.Position = fromOffset(x, y + h - fh)
        fill.Size = fromOffset(w, fh)
    else
        fill.Position = fromOffset(x, y)
        fill.Size = fromOffset(w * ratio, h)
    end
end

function Renderer:Text(key, text, x, y, ax, ay, font, size, c1, c2, tr, grad)
    local t = self:Get("TextLabel", key)
    t._frame = self.frame
    t.BackgroundTransparency = 1
    t.Text = text
    t.TextColor3 = c1
    t.TextTransparency = tr
    t.TextStrokeTransparency = 1
    t.FontFace = font
    t.TextSize = size
    t.AnchorPoint = v2(ax, ay)
    t.Position = fromOffset(x, y)
    t.Size = fromOffset(200, size + 4)
    t.TextXAlignment = ax < 0.4 and Enum.TextXAlignment.Left or (ax > 0.6 and Enum.TextXAlignment.Right or Enum.TextXAlignment.Center)
    t.TextYAlignment = ay < 0.4 and Enum.TextYAlignment.Top or (ay > 0.6 and Enum.TextYAlignment.Bottom or Enum.TextYAlignment.Center)
    t.ZIndex = 5
    if grad and c1 ~= c2 then
        local g = t:FindFirstChildOfClass("UIGradient")
        if not g then
            g = newInstance("UIGradient")
            g.Parent = t
        end
        g.Color = ColorSequence.new({
            ColorSequenceKeypoint.new(0, c1),
            ColorSequenceKeypoint.new(1, c2),
        })
        g.Rotation = view.angle
    else
        local g = t:FindFirstChildOfClass("UIGradient")
        if g then g:Destroy() end
    end
end

function Renderer:Width(key)
    return 40
end

function Renderer:Dot(key, x, y, size, color, outline, tr)
    local f = self:Get("Frame", key)
    f._frame = self.frame
    f.BackgroundColor3 = color
    f.BackgroundTransparency = tr
    f.BorderSizePixel = 0
    f.AnchorPoint = v2(0.5, 0.5)
    f.Position = fromOffset(x, y)
    f.Size = fromOffset(size, size)
    f.ZIndex = 4
    local c = f:FindFirstChildOfClass("UICorner")
    if not c then
        c = newInstance("UICorner")
        c.CornerRadius = UDim.new(1, 0)
        c.Parent = f
    end
end

local state = {
    running = false,
    gui = nil,
    connections = {},
    players = {},
    records = {},
    itemMeta = {},
    teamVal = {},
    teamAt = {},
    last = 0,
    dead = false,
    hadEntities = false,
    hadItems = false,
    itemRenderer = nil,
    vms = {},
    vmAt = -1,
}

local BLACK = rgb(0, 0, 0)

local function restoreTransparency(rec)
    if rec.origTrans then
        for part, tr in pairs(rec.origTrans) do
            if part and part.Parent then
                part.LocalTransparencyModifier = 0
            end
        end
        rec.origTrans = nil
    end
end

local function offGlow(rec)
    if rec.glowHl and rec.ghOn then
        rec.glowHl.Enabled = false
        rec.ghOn = false
    end
end

local function clearAdornments(rec)
    offGlow(rec)
    if rec.adornments then
        for _, entry in pairs(rec.adornments) do
            if entry.fill then entry.fill:Destroy() end
            if entry.glow then
                for _, g in ipairs(entry.glow) do g:Destroy() end
            end
        end
        rec.adornments = nil
        rec.adornChar = nil
    end
    restoreTransparency(rec)
end

local function offHl(rec)
    if rec.hlOn then
        if rec.hl then rec.hl.Enabled = false end
        if rec.hlHid then rec.hlHid.Enabled = false end
        rec.hlOn = false
    end
end

local function offFill(rec)
    if rec.fillHl and rec.fillOn then
        rec.fillHl.Enabled = false
        rec.fillOn = false
    end
end

local function clearShaderParts(rec)
    if rec.shaderFolder then
        rec.shaderFolder:Destroy()
        rec.shaderFolder = nil
    end
    if rec.shaderParts then
        tclear(rec.shaderParts)
        rec.shaderParts = nil
    end
end

local function hideRecord(rec)
    if rec.hidden then return end
    rec.hidden = true
    if rec.renderer then rec.renderer:Clear() end
    offHl(rec)
    offFill(rec)
    offGlow(rec)
    clearShaderParts(rec)
    if rec.adornments then
        for _, entry in pairs(rec.adornments) do
            if entry.fill then entry.fill.Visible = false end
            if entry.glow then
                for _, g in ipairs(entry.glow) do g.Visible = false end
            end
        end
        rec.adDirty = true
    end
    restoreTransparency(rec)
end

local function dropRecord(entity)
    local rec = state.records[entity]
    if not rec then return end
    if rec.renderer then rec.renderer:Destroy() end
    if rec.hl then rec.hl:Destroy() end
    if rec.hlHid then rec.hlHid:Destroy() end
    if rec.fillHl then rec.fillHl:Destroy() end
    if rec.glowHl then rec.glowHl:Destroy() end
    clearAdornments(rec)
    clearShaderParts(rec)
    state.records[entity] = nil
end

local function newRecord(entity)
    return {
        entity = entity,
        renderer = Renderer.new(state.gui),
        character = nil,
        humanoid = nil,
        root = nil,
        parts = nil,
        adParts = nil,
        bones = nil,
        headPart = nil,
        isR15 = false,
        scanned = -1,
        owner = nil,
        ownerChar = nil,
        ownerHum = nil,
        lastPos = nil,
        verdict = nil,
        verdictAt = 0,
        searchAt = -1,
        born = 0,
        touched = 0,
        seen = 0,
        hidden = true,
        deathTime = 0,
        raidAt = 0,
        raidSkip = false,
        infoAt = 0,
        humAt = 0,
        box = { x = 0, y = 0, w = 0, h = 0 },
        d = {},
        mVal = -1,
        mStr = "",
        lastName = nil,
        adDirty = true,
        shaderParts = nil,
        shaderFolder = nil,
    }
end

local function bindCharacter(rec, character, humanoid, isVm)
    rec.character = character
    rec.humanoid = humanoid
    rec.root = character:FindFirstChild("HumanoidRootPart") or character:FindFirstChild("Torso") or character.PrimaryPart
    rec.parts = {}
    rec.adParts = {}
    rec.bones = {}
    rec.headPart = nil
    rec.isR15 = false
    rec.scanned = view.time
    clearShaderParts(rec)

    local headNames = HITBOX_HEAD
    local bodyNames = HITBOX_BODY
    for _, part in ipairs(character:GetDescendants()) do
        if part:IsA("BasePart") then
            rec.parts[#rec.parts + 1] = part
            if part.Name == "Head" or tfind(headNames, part.Name) then
                rec.headPart = part
            end
            if part.Name == "UpperTorso" or part.Name == "LowerTorso" then
                rec.isR15 = true
            end
        end
    end
end

local function rescan(rec, humanoid, isVm)
    local character = rec.character
    if not character then return end
    rec.humanoid = humanoid
    rec.scanned = view.time
    rec.parts = {}
    for _, part in ipairs(character:GetDescendants()) do
        if part:IsA("BasePart") then
            rec.parts[#rec.parts + 1] = part
            if part.Name == "Head" then
                rec.headPart = part
            end
        end
    end
end

local function staticBounds(rec, parts)
    local root = rec.root
    if not root then return nil end
    local pos = root.Position
    local sx, sy = project(pos.X, pos.Y, pos.Z)
    if not sx then return nil end
    local scale = viewF / mmax(pos.Z - camZ, 1)
    local hw, hh = 1.2 * scale, 2.4 * scale
    return sx - hw, sy - hh, sx + hw, sy + hh
end

local function dynamicBounds(parts)
    local minX, minY, maxX, maxY = huge, huge, -huge, -huge
    local any = false
    for i = 1, #parts do
        local p = parts[i]
        if p and p.Parent then
            local pos = p.Position
            local sx, sy = project(pos.X, pos.Y, pos.Z)
            if sx then
                any = true
                if sx < minX then minX = sx end
                if sy < minY then minY = sy end
                if sx > maxX then maxX = sx end
                if sy > maxY then maxY = sy end
            end
        end
    end
    if not any then return nil end
    return minX, minY, maxX, maxY
end

local BX, BY, BOK = {}, {}, {}
local EDGES = {
    {1,2},{2,3},{3,4},{4,1},
    {5,6},{6,7},{7,8},{8,5},
    {1,5},{2,6},{3,7},{4,8},
}

local function box3D(rec, now)
    local root = rec.root
    if not root then return false end
    local cf = root.CFrame
    local size = root.Size
    local hx, hy, hz = size.X * 0.5, size.Y * 0.5, size.Z * 0.5
    local corners = {
        cf * v3(-hx, -hy, -hz),
        cf * v3( hx, -hy, -hz),
        cf * v3( hx,  hy, -hz),
        cf * v3(-hx,  hy, -hz),
        cf * v3(-hx, -hy,  hz),
        cf * v3( hx, -hy,  hz),
        cf * v3( hx,  hy,  hz),
        cf * v3(-hx,  hy,  hz),
    }
    local any = false
    for i = 1, 8 do
        local p = corners[i]
        local sx, sy = project(p.X, p.Y, p.Z)
        if sx then
            BX[i], BY[i] = sx, sy
            BOK[i] = true
            any = true
        else
            BOK[i] = false
        end
    end
    return any
end

local function currentArmor(rec, character, options)
    if options and type(options.Armor) == "function" then
        local ok, val = pcall(options.Armor, character)
        if ok and type(val) == "number" then return val end
    end
    local armor = character:FindFirstChild("Armor") or character:FindFirstChild("BodyArmor")
    if armor and armor:IsA("NumberValue") then return armor.Value end
    return 0
end

local function currentTool(rec, character, options)
    if options and type(options.Tool) == "function" then
        local ok, val = pcall(options.Tool, character)
        if ok and val then return tostring(val) end
    end
    for _, c in ipairs(character:GetChildren()) do
        if c:IsA("Tool") then return c.Name end
    end
    local hand = character:FindFirstChild("RightHand") or character:FindFirstChild("Right Arm")
    if hand then
        for _, c in ipairs(hand:GetChildren()) do
            if c:IsA("Model") or c:IsA("Tool") then return c.Name end
        end
    end
    return nil
end

local function playerName(rec, plr, nameType)
    if nameType == "Display" then
        return plr.DisplayName ~= "" and plr.DisplayName or plr.Name
    end
    return plr.Name
end

local function updateFlags(rec, entity, character, humanoid, cfg)
    local flags = {}
    if cfg.Flags and cfg.SelectedFlags then
        for _, name in ipairs(cfg.SelectedFlags) do
            if name == "Walking" and humanoid and humanoid.MoveDirection.Magnitude > 0.1 then
                flags[#flags + 1] = "Walking"
            elseif name == "Jumping" and humanoid and humanoid.Jump then
                flags[#flags + 1] = "Jumping"
            elseif name == "Swimming" and humanoid and humanoid:GetState() == Enum.HumanoidStateType.Swimming then
                flags[#flags + 1] = "Swimming"
            else
                local custom = espModule.CustomFlags[name]
                if custom and type(custom.Func) == "function" then
                    local ok, res = pcall(custom.Func, entity, character, humanoid)
                    if ok and res then flags[#flags + 1] = name end
                end
            end
        end
    end
    rec.d.flags = flags
end

local function chamsHighlight(owner, field, depth)
    local hl = owner[field]
    if not hl then
        hl = newInstance("Highlight")
        hl.DepthMode = depth
        hl.Enabled = false
        hl.Parent = state.gui
        owner[field] = hl
    end
    return hl
end

local function drawChamsHl(rec, cfg, tr)
    local cs = cfg.ChamsSettings
    local vis = cs.VisibleColor or cs.Color1 or rgb(255, 255, 255)
    local hid = cs.InvisibleColor or cs.Color2 or rgb(40, 40, 40)
    local ft = 1 - ((1 - (cs.FillTransparency or 0.35)) * (1 - tr))
    local ot = 1 - ((1 - (cs.OutlineTransparency or 0)) * (1 - tr))
    local character = rec.character

    local hv = chamsHighlight(rec, "hl", Enum.HighlightDepthMode.Occluded)
    local hh = chamsHighlight(rec, "hlHid", Enum.HighlightDepthMode.AlwaysOnTop)

    if hv.Adornee ~= character then hv.Adornee = character end
    if hh.Adornee ~= character then hh.Adornee = character end

    if rec.chVis ~= vis then
        rec.chVis = vis
        hv.FillColor = vis
        hv.OutlineColor = vis
    end
    if rec.chHid ~= hid then
        rec.chHid = hid
        hh.FillColor = hid
        hh.OutlineColor = hid
    end
    if rec.chFt ~= ft then
        rec.chFt = ft
        hv.FillTransparency = ft
        hh.FillTransparency = ft
    end
    if rec.chOt ~= ot then
        rec.chOt = ot
        hv.OutlineTransparency = ot
        hh.OutlineTransparency = ot
    end
    if not rec.hlOn then
        hh.Enabled = true
        hv.Enabled = true
        rec.hlOn = true
    end
end

local function drawShaderFlat(rec, cfg, tr)
    local cs = cfg.ChamsSettings
    local vis = cs.VisibleColor or cs.Color1 or rgb(255, 255, 255)
    local hid = cs.InvisibleColor or cs.Color2 or rgb(40, 40, 40)
    local ft = cs.FillTransparency or 0.35
    local character = rec.character
    if not character then return end

    local hv = chamsHighlight(rec, "hl", Enum.HighlightDepthMode.Occluded)
    local hh = chamsHighlight(rec, "hlHid", Enum.HighlightDepthMode.AlwaysOnTop)

    if hv.Adornee ~= character then hv.Adornee = character end
    if hh.Adornee ~= character then hh.Adornee = character end

    local visTr = 1 - ((1 - ft) * (1 - tr))
    local hidTr = 1 - ((1 - (ft + 0.15)) * (1 - tr))

    if rec.chVis ~= vis then
        rec.chVis = vis
        hv.FillColor = vis
        hv.OutlineColor = vis
    end
    if rec.chHid ~= hid then
        rec.chHid = hid
        hh.FillColor = hid
        hh.OutlineColor = hid
    end
    if rec.chFt ~= visTr then
        rec.chFt = visTr
        hv.FillTransparency = visTr
        hv.OutlineTransparency = 1
    end
    if rec.chOt ~= hidTr then
        rec.chOt = hidTr
        hh.FillTransparency = hidTr
        hh.OutlineTransparency = 1
    end
    if not rec.hlOn then
        hh.Enabled = true
        hv.Enabled = true
        rec.hlOn = true
    end
end

local function drawFillHl(rec, cfg, tr)
    local hl = rec.fillHl
    if not hl then
        hl = newInstance("Highlight")
        hl.DepthMode = Enum.HighlightDepthMode.AlwaysOnTop
        hl.OutlineTransparency = 1
        hl.Parent = state.gui
        rec.fillHl = hl
        rec.fhFill, rec.fhLine, rec.fhTr = nil, nil, nil
    end
    if hl.Adornee ~= rec.character then hl.Adornee = rec.character end
    if rec.fhFill ~= cfg.BoxFillColor1 then
        rec.fhFill = cfg.BoxFillColor1
        hl.FillColor = rec.fhFill
    end
    if rec.fhLine ~= cfg.LineColor then
        rec.fhLine = cfg.LineColor
        hl.OutlineColor = rec.fhLine
    end
    local ft = 1 - ((1 - cfg.BoxFillTransparency) * (1 - tr))
    if rec.fhTr ~= ft then
        rec.fhTr = ft
        hl.FillTransparency = ft
    end
    if not rec.fillOn then
        hl.Enabled = true
        rec.fillOn = true
    end
end

local function clearAdornments(rec)
    offGlow(rec)
    if rec.adornments then
        for _, entry in pairs(rec.adornments) do
            if entry.fill then entry.fill:Destroy() end
            if entry.glow then
                for _, g in ipairs(entry.glow) do g:Destroy() end
            end
        end
        rec.adornments = nil
        rec.adornChar = nil
    end
    restoreTransparency(rec)
end

local function drawAdornments(rec, cfg, tr)
    local character = rec.character
    if not character then return end
    local fillOpacity = 1 - (cfg.AdornmentTransparency or 0.55)
    local glowOpacity = 1 - (cfg.AdornmentGlowTransparency or 0.78)
    local color = cfg.ChamsSettings and (cfg.ChamsSettings.VisibleColor or cfg.ChamsSettings.Color1) or cfg.LineColor

    if rec.adornChar ~= character or rec.adDirty then
        clearAdornments(rec)
        rec.adornments = {}
        rec.adornChar = character
        rec.adDirty = false

        for _, part in ipairs(rec.parts or {}) do
            if part and part.Parent and part.Transparency < 0.95 then
                local isHead = part.Name == "Head"
                local className = isHead and "CylinderHandleAdornment" or "BoxHandleAdornment"
                local fill = newInstance(className)
                fill.Adornee = part
                fill.AlwaysOnTop = false
                fill.ZIndex = 5
                fill.Color3 = color
                fill.Transparency = 1 - fillOpacity * (1 - tr)
                fill.Size = part.Size
                fill.Parent = state.gui

                local glowList = {}
                for g = 1, 2 do
                    local glow = newInstance(className)
                    glow.Adornee = part
                    glow.AlwaysOnTop = true
                    glow.ZIndex = 4
                    glow.Color3 = color
                    glow.Transparency = 1 - glowOpacity * (1 - tr) * (1 - (g - 1) * 0.3)
                    glow.Size = part.Size * (1 + g * 0.08)
                    glow.Parent = state.gui
                    glowList[g] = glow
                end

                rec.adornments[part] = { fill = fill, glow = glowList }
            end
        end
    else
        for part, entry in pairs(rec.adornments) do
            if entry.fill then
                entry.fill.Color3 = color
                entry.fill.Transparency = 1 - fillOpacity * (1 - tr)
                entry.fill.Visible = true
            end
            if entry.glow then
                for g, glow in ipairs(entry.glow) do
                    glow.Color3 = color
                    glow.Transparency = 1 - glowOpacity * (1 - tr) * (1 - (g - 1) * 0.3)
                    glow.Visible = true
                end
            end
        end
    end
end

local LAYOUT_OPTS = { size = 12, flagCount = 0, health = false, armor = false, ratio = 1 }

local function render(rec, cfg, dist)
    local parts = rec.parts
    if not parts or #parts == 0 then
        hideRecord(rec)
        return
    end

    local settings = espModule.Settings

    local sx1, sy1, sx2, sy2
    if settings.BoxMode == "Static" then
        sx1, sy1, sx2, sy2 = staticBounds(rec, parts)
    else
        sx1, sy1, sx2, sy2 = dynamicBounds(parts)
    end
    if not sx1 then
        hideRecord(rec)
        return
    end

    local pad = 2
    local x = floor(sx1 - pad + 0.5)
    local y = floor(sy1 - pad + 0.5)
    local w = mmax(floor(sx2 - sx1 + pad * 2 + 0.5), 8)
    local h = mmax(floor(sy2 - sy1 + pad * 2 + 0.5), 8)

    local box = rec.box
    local smooth = settings.BoxSmoothing or 0
    if box.w == 0 or smooth <= 0 or rec.hidden then
        box.x, box.y, box.w, box.h = x, y, w, h
    else
        local k = 1 - clamp(smooth, 0, 0.95)
        box.x = box.x + (x - box.x) * k
        box.y = box.y + (y - box.y) * k
        box.w = box.w + (w - box.w) * k
        box.h = box.h + (h - box.h) * k
    end
    x, y, w, h = floor(box.x + 0.5), floor(box.y + 0.5), floor(box.w + 0.5), floor(box.h + 0.5)

    rec.hidden = false
    rec.seen = view.time
    local tr = 1 - view.fade
    if rec.deathTime > 0 then
        local age = view.time - rec.deathTime
        if age > 1.2 then
            hideRecord(rec)
            return
        end
        tr = mmin(tr, age / 1.2)
    end

    local renderer = rec.renderer
    renderer:Begin()

    local textFont = getFont(settings.TextFont)
    local flagsFont = getFont(settings.FlagsFont)
    local healthFont = getFont(settings.HealthFont)
    local meters = floor(dist + 0.5)
    if rec.mVal ~= meters then
        rec.mVal = meters
        rec.mStr = meters .. "st"
    end
    local d = rec.d
    local chamsType = cfg.ChamsType or "Shader"
    local chamsOn = cfg.Chams and chamsType == "Shader"
    local gradAnimated = settings.TextGradientAnimated
    local textSize = cfg.TextSize

    if cfg.BoxFill and cfg.BoxEnabled then
        if cfg.BoxType == "3D" then
            if chamsOn then
                offFill(rec)
            else
                drawFillHl(rec, cfg, tr)
            end
        else
            offFill(rec)
            local ang = cfg.BoxFillRotation or 0
            if cfg.BoxFillSpeed and cfg.BoxFillSpeed ~= 0 then
                ang = (view.angle * (cfg.BoxFillSpeed / 100) + ang) % 360
            end
            renderer:Fill("boxfill", x, y, w, h, cfg.BoxFillColor1, cfg.BoxFillColor2, ang, 1 - ((1 - cfg.BoxFillTransparency) * (1 - tr)))
        end
    else
        offFill(rec)
    end

    if cfg.Chams then
        if chamsType == "Adornment" then
            offHl(rec)
            clearShaderParts(rec)
            drawAdornments(rec, cfg, tr)
        else
            clearAdornments(rec)
            drawShaderFlat(rec, cfg, tr)
        end
    else
        clearAdornments(rec)
        offHl(rec)
        clearShaderParts(rec)
    end

    if cfg.BoxEnabled then
        if cfg.BoxGlow then
            renderer:Glow("boxglow", x, y, w, h, cfg.LineColor, 1 - (0.65 * (1 - tr)))
        end

        local thick = mmax(1, cfg.Thickness or 1)
        if cfg.BoxType == "Full" then
            renderer:Full(x, y, w, h, thick, cfg.LineColor, tr)
        elseif cfg.BoxType == "3D" then
            if box3D(rec, view.time) then
                local lineColor = cfg.LineColor
                for i = 1, 12 do
                    local e = EDGES[i]
                    local a, b = e[1], e[2]
                    if BOK[a] and BOK[b] then
                        renderer:Line(BX[a], BY[a], BX[b], BY[b], thick, lineColor, lineColor, tr)
                    end
                end
            end
        else
            renderer:Corner(x, y, w, h, thick, cfg.LineColor, tr)
        end
    end

    if cfg.HeadDot then
        local hp = rec.headPart
        if hp and hp.Parent then
            local pos = hp.Position
            local hx, hy = project(pos.X, pos.Y, pos.Z)
            if hx then
                renderer:Dot("headdot", hx, hy, cfg.HeadDotSize, cfg.HeadDotColor, cfg.HeadDotOutlineThickness, tr)
            end
        end
    end

    local lo = LAYOUT_OPTS
    lo.size = textSize
    lo.flagCount = (cfg.Flags and d.flags) and #d.flags or 0
    lo.health = cfg.HealthBar and d.health ~= nil
    lo.armor = cfg.ArmorBar and d.armor ~= nil
    lo.ratio = d.health or 1
    local lay = espModule.Layout(cfg, x, y, w, h, lo)

    if lay.health then
        local r = lay.health
        renderer:Bar("health", r.x, r.y, r.w, r.h, d.health, r.vertical, cfg.HealthHigh, cfg.HealthMid, cfg.HealthLow, tr)
        if lay.healthText then
            local p = lay.healthText
            local hCol = espModule.HealthColor(d.health, cfg.HealthHigh, cfg.HealthMid, cfg.HealthLow)
            renderer:Text("hp", tostring(d.healthValue or 0), p.x, p.y, p.ax, p.ay, healthFont, textSize, hCol, hCol, tr, false)
        end
    end

    if lay.armor then
        local r = lay.armor
        local armRatio = clamp(d.armor / 100, 0, 1)
        renderer:Bar("armor", r.x, r.y, r.w, r.h, armRatio, r.vertical, cfg.ArmorHigh, cfg.ArmorMid, cfg.ArmorLow, tr)
    end

    if lay.name and d.name then
        local p = lay.name
        if cfg.Distance and cfg.Names and cfg.DistancePos == "Name" then
            local nw = renderer:Width("name")
            local dw = renderer:Width("dist")
            local gap = 4
            local nx, dxp, nax, dax
            if p.ax == 0.5 then
                nx = p.x - (dw + gap) * 0.5
                dxp = nx + nw * 0.5 + gap
                nax, dax = 0.5, 0
            elseif p.ax == 0 then
                nx = p.x
                dxp = p.x + nw + gap
                nax, dax = 0, 0
            else
                nx = p.x - dw - gap
                dxp = p.x
                nax, dax = 1, 1
            end
            renderer:Text("name", d.name, nx, p.y, nax, p.ay, textFont, textSize, cfg.NameColor, cfg.NameColor2, tr, gradAnimated)
            renderer:Text("dist", rec.mStr, dxp, p.y, dax, p.ay, flagsFont, textSize, cfg.DistanceColor, cfg.DistanceColor2, tr, gradAnimated)
        else
            renderer:Text("name", d.name, p.x, p.y, p.ax, p.ay, textFont, textSize, cfg.NameColor, cfg.NameColor2, tr, gradAnimated)
        end
    end

    if lay.distance then
        local p = lay.distance
        renderer:Text("dist", rec.mStr, p.x, p.y, p.ax, p.ay, flagsFont, textSize, cfg.DistanceColor, cfg.DistanceColor2, tr, gradAnimated)
    end

    if lay.tool and d.tool then
        local p = lay.tool
        renderer:Text("tool", d.tool, p.x, p.y, p.ax, p.ay, textFont, textSize, cfg.ToolColor, cfg.ToolColor2, tr, gradAnimated)
    end

    if cfg.Flags and d.flags and #d.flags > 0 then
        local lines = lay.flagLines
        for i = 1, #d.flags do
            local p = lines[i]
            if p then
                renderer:Text("flag" .. i, d.flags[i], p.x, p.y, p.ax, p.ay, flagsFont, textSize, cfg.FlagColor1, cfg.FlagColor2, tr, false)
            end
        end
    end

    if cfg.Skeleton and dist < (cfg.SkeletonMaxDistance or 400) then
        local bones = HITBOX_BONES
        for i = 1, #bones do
            local aName, bName = bones[i][1], bones[i][2]
            local aPart, bPart
            for _, p in ipairs(parts) do
                if p.Name == aName then aPart = p end
                if p.Name == bName then bPart = p end
            end
            if aPart and bPart then
                local ax, ay = project(aPart.Position.X, aPart.Position.Y, aPart.Position.Z)
                local bx, by = project(bPart.Position.X, bPart.Position.Y, bPart.Position.Z)
                if ax and bx then
                    renderer:Line(ax, ay, bx, by, cfg.SkeletonThickness or 1, cfg.SkeletonColor, cfg.SkeletonColor2 or cfg.SkeletonColor, tr)
                end
            end
        end
    end

    if cfg.Tracers then
        local origin = cfg.TracerOrigin or "Bottom"
        local ox, oy
        if origin == "Top" then
            ox, oy = viewW * 0.5, 0
        elseif origin == "Center" then
            ox, oy = viewW * 0.5, viewH * 0.5
        elseif origin == "Mouse" then
            local m = UserInputService:GetMouseLocation()
            ox, oy = m.X, m.Y
        else
            ox, oy = viewW * 0.5, viewH
        end
        local cx = x + w * 0.5
        local cy = y + h
        renderer:Line(ox, oy, cx, cy, cfg.TracerThickness or 1, cfg.TracerColor, cfg.TracerColor, tr)
    end

    renderer:End()
end

local function processEntity(entity, isPlayer, options, ownerKey)
    local settings = espModule.Settings
    local now = view.time
    local rec = state.records[entity]
    if rec then rec.touched = view.frame end

    local character
    if isPlayer then
        character = entity.Character
        if not character then
            if rec then hideRecord(rec) end
            return
        end
        if game.PlaceId == 72920620366355 then
            local remote = workspace:FindFirstChild("RemoteCharacters")
            local model = remote and (remote:FindFirstChild(entity.DisplayName) or remote:FindFirstChild(entity.Name))
            if model then character = model end
        end
    else
        character = entity
    end
    if not character or not character:IsA("Model") then
        if rec then hideRecord(rec) end
        return
    end

    local cfg
    if isPlayer then
        local isTeam = state.teamVal[entity]
        local at = state.teamAt[entity]
        if at == nil or now - at > 0.5 then
            isTeam = espModule.IsTeam(entity) and true or false
            state.teamVal[entity] = isTeam
            state.teamAt[entity] = now
        end
        cfg = isTeam and settings.Teammate or settings.Enemy
    else
        cfg = settings.AI
    end
    if options and options.UseEnemy == true then cfg = settings.Enemy end
    if options and options.UseTeammate == true then cfg = settings.Teammate end
    if not cfg.Enabled then
        if rec then hideRecord(rec) end
        return
    end

    if not rec then
        rec = newRecord(entity)
        if ownerKey then rec.owner = ownerKey end
        state.records[entity] = rec
    end
    rec.touched = view.frame

    if isPlayer then
        if now - rec.raidAt > 1 then
            rec.raidAt = now
            local inRaid = entity:FindFirstChild("InRaid")
            rec.raidSkip = inRaid ~= nil and inRaid:IsA("BoolValue") and not inRaid.Value
        end
        if rec.raidSkip then
            hideRecord(rec)
            return
        end
    end

    local humanoid = rec.humanoid
    if rec.character ~= character then
        humanoid = character:FindFirstChildOfClass("Humanoid")
        rec.humAt = now
        bindCharacter(rec, character, humanoid, false)
    else
        if now - rec.scanned > 1.5 then
            humanoid = character:FindFirstChildOfClass("Humanoid")
            rec.humAt = now
            rescan(rec, humanoid, false)
        elseif (not humanoid or humanoid.Parent ~= character) and now - rec.humAt > 0.5 then
            humanoid = character:FindFirstChildOfClass("Humanoid")
            rec.humAt = now
            rec.humanoid = humanoid
        end
    end

    if humanoid and humanoid.Health <= 0 then
        if rec.deathTime == 0 then
            rec.deathTime = now
        end
        if now - rec.deathTime > 1.2 then
            hideRecord(rec)
            return
        end
    else
        rec.deathTime = 0
    end

    if options and type(options.Alive) == "function" then
        local ok, alive = pcall(options.Alive, character)
        if ok and not alive then
            hideRecord(rec)
            return
        end
    end

    local root = rec.root
    if not root then
        hideRecord(rec)
        return
    end

    local rp = root.Position
    local dx, dy, dz = rp.X - camX, rp.Y - camY, rp.Z - camZ
    local dist = sqrt(dx * dx + dy * dy + dz * dz)
    if dist > settings.MaxDistance or -(dx * c02 + dy * c12 + dz * c22) < 0.05 then
        hideRecord(rec)
        return
    end

    local d = rec.d
    if humanoid then
        d.health = clamp(humanoid.Health / mmax(humanoid.MaxHealth, 1), 0, 1)
        d.healthValue = floor(humanoid.Health + 0.5)
    elseif options and type(options.Health) == "function" then
        local ok, hp, maxHp = pcall(options.Health, character)
        if ok and type(hp) == "number" then
            d.health = clamp(hp / mmax(maxHp or 100, 1), 0, 1)
            d.healthValue = floor(hp + 0.5)
        else
            d.health = nil
        end
    else
        d.health = nil
    end

    if now - rec.infoAt > 0.2 then
        rec.infoAt = now
        d.armor = cfg.ArmorBar and currentArmor(rec, character, options) or nil
        d.tool = cfg.Tool and currentTool(rec, character, options) or nil
        d.name = nil
        if cfg.Names then
            if options and options.Name ~= nil then
                local value = options.Name
                if type(value) == "function" then
                    local ok, res = pcall(value, character)
                    value = ok and res or character.Name
                end
                d.name = tostring(value)
            elseif isPlayer then
                d.name = playerName(rec, entity, cfg.NameType)
            else
                d.name = character.Name
            end
        end
        updateFlags(rec, entity, character, humanoid, cfg)
    end

    render(rec, cfg, dist)
end

local function resolveOwner(rec, pos)
    local now = view.time
    if rec.lastPos and (pos - rec.lastPos).Magnitude > 15 then
        rec.owner, rec.verdict, rec.verdictAt = nil, nil, 0
    end
    rec.lastPos = pos

    local owner = rec.owner
    if owner and owner.Parent then
        local char = owner.Character
        local hrp = char and char:FindFirstChild("HumanoidRootPart")
        if hrp and (hrp.Position - pos).Magnitude < 12 then return owner end
    end
    if now - rec.searchAt < 0.2 then return nil end
    rec.searchAt = now

    local best, bestDist = nil, 10
    for _, plr in ipairs(state.players) do
        local char = plr.Character
        local hrp = char and char:FindFirstChild("HumanoidRootPart")
        if hrp then
            local dd = (hrp.Position - pos).Magnitude
            if dd < bestDist then
                bestDist, best = dd, plr
            end
        end
    end
    rec.owner = best
    return best
end

local function viewmodelIsTeam(rec, owner)
    local now = view.time
    if owner then
        local mine, theirs = getTeamValue(LocalPlayer), getTeamValue(owner)
        if mine ~= nil and theirs ~= nil then
            rec.verdict = theirs == mine and "team" or "enemy"
            rec.verdictAt = now
            return theirs == mine
        end
    end
    if rec.verdict and now - rec.verdictAt < 2.5 then
        return rec.verdict == "team"
    end
    return false
end

local function viewmodelWeapon(vm)
    local fallback
    for _, c in ipairs(vm:GetChildren()) do
        if c:IsA("Model") then
            if c:FindFirstChild("Gun") or c:FindFirstChild("StateObject") then return c.Name end
            fallback = fallback or c.Name
        end
    end
    return fallback
end

local function processViewmodel(vm)
    local settings = espModule.Settings
    local now = view.time
    local rec = state.records[vm]
    if rec then rec.touched = view.frame end

    if not (settings.Enemy.Enabled or settings.Teammate.Enabled) then
        if rec then hideRecord(rec) end
        return
    end

    if not rec then
        rec = newRecord(vm)
        rec.born = now
        rec.touched = view.frame
        state.records[vm] = rec
    end

    if rec.character ~= vm or not rec.root or not rec.root.Parent then
        bindCharacter(rec, vm, nil, true)
    elseif now - rec.scanned > 1.5 then
        rescan(rec, nil, true)
    end

    local root = rec.root
    if not root or now - rec.born < 0.05 then
        hideRecord(rec)
        return
    end

    local tp = root.Position
    local owner = resolveOwner(rec, tp)

    if owner then
        local ownerChar = owner.Character
        local ownerHum = ownerChar and ownerChar:FindFirstChildOfClass("Humanoid")
        if ownerHum and ownerHum.Health <= 0 then
            if rec.deathTime == 0 then
                rec.deathTime = now
            end
            if now - rec.deathTime > 1.2 then
                hideRecord(rec)
                return
            end
        else
            rec.deathTime = 0
        end
    end

    local isTeam = viewmodelIsTeam(rec, owner)
    local cfg = isTeam and settings.Teammate or settings.Enemy
    if not cfg.Enabled then
        hideRecord(rec)
        return
    end

    local dx, dy, dz = tp.X - camX, tp.Y - camY, tp.Z - camZ
    local dist = sqrt(dx * dx + dy * dy + dz * dz)
    if dist <= 1 or dist > settings.MaxDistance or -(dx * c02 + dy * c12 + dz * c22) < 0.05 then
        hideRecord(rec)
        return
    end

    local ownerChar = owner and owner.Character
    if rec.ownerChar ~= ownerChar then
        rec.ownerChar = ownerChar
        rec.ownerHum = ownerChar and ownerChar:FindFirstChildOfClass("Humanoid")
    end
    local ownerHum = rec.ownerHum

    local d = rec.d
    if ownerHum and ownerHum.Health > 0 then
        d.health = clamp(ownerHum.Health / mmax(ownerHum.MaxHealth, 1), 0, 1)
        d.healthValue = floor(ownerHum.Health + 0.5)
    else
        d.health = nil
        d.healthValue = nil
    end

    if now - rec.infoAt > 0.2 then
        rec.infoAt = now
        d.armor = (cfg.ArmorBar and ownerChar) and currentArmor(rec, ownerChar) or nil
        d.tool = cfg.Tool and (viewmodelWeapon(vm) or "None") or nil
        d.name = nil
        if cfg.Names then
            if owner then
                d.name = playerName(rec, owner, cfg.NameType)
                rec.lastName = d.name
            elseif rec.lastName then
                d.name = rec.lastName
            else
                d.name = "Player"
            end
        end
        updateFlags(rec, owner or vm, ownerChar or vm, ownerHum, cfg)
    end

    render(rec, cfg, dist)
end

local EMPTY = {}

local function resolveList(entry)
    local source = entry.Source
    local kind = typeof(source)
    local function children(inst)
        if entry.Cache and entry.CacheInst == inst and view.time - entry.CacheAt < 0.5 then return entry.Cache end
        entry.Cache = inst:GetChildren()
        entry.CacheInst = inst
        entry.CacheAt = view.time
        return entry.Cache
    end
    if kind == "function" then
        local ok, res = pcall(source)
        if not ok then return EMPTY end
        if typeof(res) == "Instance" then return children(res) end
        if type(res) == "table" then return res end
        return EMPTY
    elseif kind == "Instance" then
        return children(source)
    elseif kind == "table" then
        return source
    end
    return EMPTY
end

function espModule:RemoveAI(name)
    if not self.CustomAIs[name] then return end
    self.CustomAIs[name] = nil
    for entity, rec in pairs(state.records) do
        if rec.owner == name then dropRecord(entity) end
    end
    fireRegistry()
end

function espModule:RemoveEntity(name)
    self:RemoveAI(name)
end

local function dropItemMeta(item)
    local meta = state.itemMeta[item]
    if not meta then return end
    if meta.hl then meta.hl:Destroy() end
    if meta.hlHid then meta.hlHid:Destroy() end
    state.itemMeta[item] = nil
end

function espModule:RemoveItem(name)
    if not self.CustomItems[name] then return end
    self.CustomItems[name] = nil
    self.Settings.Items[name] = nil
    for item, meta in pairs(state.itemMeta) do
        if meta.owner == name then dropItemMeta(item) end
    end
    fireRegistry()
end

local function setItemChams(meta, adornee, color, fillTr)
    local hv = chamsHighlight(meta, "hl", Enum.HighlightDepthMode.Occluded)
    local hh = chamsHighlight(meta, "hlHid", Enum.HighlightDepthMode.AlwaysOnTop)
    if hv.Adornee ~= adornee then hv.Adornee = adornee end
    if hh.Adornee ~= adornee then hh.Adornee = adornee end
    if meta.chColor ~= color then
        meta.chColor = color
        local hidden = color:Lerp(BLACK, 0.55)
        hv.FillColor = color
        hv.OutlineColor = color
        hh.FillColor = hidden
        hh.OutlineColor = hidden
    end
    if meta.chFt ~= fillTr then
        meta.chFt = fillTr
        hv.FillTransparency = fillTr
        hh.FillTransparency = fillTr
    end
    if not meta.chOn then
        hh.Enabled = true
        hv.Enabled = true
        meta.chOn = true
    end
end

local function clearItemChams(meta)
    if meta.chOn then
        if meta.hl then meta.hl.Enabled = false end
        if meta.hlHid then meta.hlHid.Enabled = false end
        meta.chOn = false
    end
end

local function drawItem(item, name, entry, itemCfg, cfg, limit)
    local meta = state.itemMeta[item]
    if not meta then
        meta = { ckey = {}, posAt = -1, labelAt = -1, contentsAt = -1, label = item.Name }
        state.itemMeta[item] = meta
    end
    meta.touched = view.frame
    meta.owner = name

    local now = view.time
    if now - meta.posAt > 0.5 then
        meta.posAt = now
        if item:IsA("BasePart") then
            meta.pos = item.Position
        elseif item:IsA("Model") then
            meta.pos = item:GetPivot().Position
        else
            local part = item:FindFirstChildWhichIsA("BasePart", true)
            meta.pos = part and part.Position
        end
    end

    local pos = meta.pos
    if not pos then
        clearItemChams(meta)
        return
    end

    local dx, dy, dz = pos.X - camX, pos.Y - camY, pos.Z - camZ
    local dist = sqrt(dx * dx + dy * dy + dz * dz)
    local sx, sy
    if dist <= limit then sx, sy = project(pos.X, pos.Y, pos.Z) end
    if not sx then
        clearItemChams(meta)
        return
    end

    local settings = espModule.Settings
    local renderer = state.itemRenderer
    local color = itemCfg.Color
    local tr = 1 - view.fade
    local size = cfg.TextSize
    local meters = floor(dist + 0.5)

    if cfg.ShowNames or cfg.ShowDistance then
        if cfg.ShowNames and now - meta.labelAt > 1 then
            meta.labelAt = now
            local label = item.Name
            local custom = entry.Options.Label
            if type(custom) == "function" then
                local ok, res = pcall(custom, item)
                if ok and res then label = tostring(res) end
            elseif custom ~= nil then
                label = tostring(custom)
            end
            meta.label = label
            meta.text = nil
        end
        if meta.text == nil or meta.meters ~= meters or meta.showNames ~= cfg.ShowNames or meta.showDistance ~= cfg.ShowDistance then
            meta.meters, meta.showNames, meta.showDistance = meters, cfg.ShowNames, cfg.ShowDistance
            if cfg.ShowNames and cfg.ShowDistance then
                meta.text = meta.label .. " " .. meters .. "st"
            elseif cfg.ShowNames then
                meta.text = meta.label
            else
                meta.text = meters .. "st"
            end
        end
        renderer:Text(item, meta.text, sx, sy - 12, 0.5, 0.5, getFont(cfg.ShowDistance and settings.FlagsFont or settings.TextFont), size, color, color, tr, false)
    end

    if cfg.ShowContents and type(entry.Options.Contents) == "function" then
        if now - meta.contentsAt > 0.5 then
            meta.contentsAt = now
            local ok, res = pcall(entry.Options.Contents, item)
            local text = ok and res and tostring(res) or nil
            if text and #text > 60 then text = text:sub(1, 57) .. "..." end
            meta.contents = text
        end
        if meta.contents and meta.contents ~= "" then
            renderer:Text(meta.ckey, meta.contents, sx, sy + 16, 0.5, 0.5, getFont(settings.TextFont), size - 1, color, color, tr, false)
        end
    end

    if cfg.Chams then
        setItemChams(meta, item, color, cfg.ChamsFillTransparency or 0.3)
    else
        clearItemChams(meta)
    end
end

local function processItems()
    local cfg = espModule.Settings.Items
    local limit = cfg.MaxDistance * 2.81
    state.itemRenderer:Begin()
    for name, entry in pairs(espModule.CustomItems) do
        local itemCfg = cfg[name]
        if type(itemCfg) == "table" and itemCfg.Enabled then
            local list = resolveList(entry)
            for i = 1, #list do
                local item = list[i]
                if typeof(item) == "Instance" and item.Parent then
                    drawItem(item, name, entry, itemCfg, cfg, limit)
                end
            end
        end
    end
    state.itemRenderer:End()

    if view.frame % 30 == 0 then
        for item, meta in pairs(state.itemMeta) do
            if meta.touched < view.frame - 30 or not item.Parent then dropItemMeta(item) end
        end
    end
end

local function clearItems()
    if state.itemRenderer then state.itemRenderer:Clear() end
    for item in pairs(state.itemMeta) do dropItemMeta(item) end
end

local function step()
    local settings = espModule.Settings
    local now = clock()

    view.fade = state.dead and mmax(0, view.fade - 0.05) or mmin(1, view.fade + 0.05)

    local anyEntity = settings.Enemy.Enabled or settings.Teammate.Enabled or settings.AI.Enabled
    local anyItem = settings.Items.Enabled

    if not anyEntity and state.hadEntities then
        state.hadEntities = false
        for entity in pairs(state.records) do dropRecord(entity) end
    end
    if not anyItem and state.hadItems then
        state.hadItems = false
        clearItems()
    end

    if not anyEntity and not anyItem then return end

    if now - state.last < 0.9 / clamp(settings.RefreshRate, 30, 360) then return end
    view.dt = mmin(now - state.last, 0.1)
    state.last = now

    local cam = workspace.CurrentCamera
    if not cam then return end

    updateView(cam)
    view.time = now
    view.frame += 1
    view.angle = (floor(now * 50) * 2) % 360

    if anyEntity then
        state.hadEntities = true

        if game.PlaceId == 72920620366355 then
            if now - state.vmAt > 0.25 then
                state.vmAt = now
                local folder = workspace:FindFirstChild("Viewmodels")
                state.vms = folder and folder:GetChildren() or {}
            end
            local vms = state.vms
            for i = 1, #vms do
                local vm = vms[i]
                if vm.Parent and vm.Name:sub(1, 5) ~= "Local" and vm:IsA("Model") then processViewmodel(vm) end
            end
        else
            local list = state.players
            for i = 1, #list do processEntity(list[i], true) end
        end

        if settings.AI.Enabled then
            for name, entry in pairs(espModule.CustomAIs) do
                local list = resolveList(entry)
                for i = 1, #list do
                    local ent = list[i]
                    if typeof(ent) == "Instance" and ent.Parent and ent:IsA("Model") then
                        processEntity(ent, false, entry.Options, name)
                    end
                end
            end
        end

        if view.frame % 30 == 0 then
            for entity, rec in pairs(state.records) do
                if rec.touched < view.frame - 30 or (now - rec.seen > 30 and rec.hidden) then dropRecord(entity) end
            end
        end
    end

    if anyItem then
        state.hadItems = true
        processItems()
    end
end

function espModule:Start()
    if state.running then return end
    state.running = true

    local gui = newInstance("ScreenGui")
    gui.Name = HttpService:GenerateGUID(false)
    gui.IgnoreGuiInset = true
    gui.ResetOnSpawn = false
    gui.DisplayOrder = 900
    gui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
    local parent
    if typeof(gethui) == "function" then
        local ok, ui = pcall(gethui)
        if ok and ui then parent = cloneref(ui) end
    end
    gui.Parent = parent or cloneref(game:GetService("CoreGui"))
    state.gui = gui
    state.itemRenderer = Renderer.new(gui)

    task.spawn(loadFonts)

    for _, plr in ipairs(Players:GetPlayers()) do
        if plr ~= LocalPlayer then state.players[#state.players + 1] = plr end
    end

    local function onCharacter(char)
        local hum = char:WaitForChild("Humanoid", 10)
        state.dead = false
        view.fade = 1
        if hum then
            hum.Died:Connect(function() state.dead = true end)
        end
    end
    if LocalPlayer.Character then task.spawn(onCharacter, LocalPlayer.Character) end

    state.connections[#state.connections + 1] = LocalPlayer.CharacterAdded:Connect(onCharacter)
    state.connections[#state.connections + 1] = Players.PlayerAdded:Connect(function(plr)
        if plr ~= LocalPlayer then state.players[#state.players + 1] = plr end
    end)
    state.connections[#state.connections + 1] = Players.PlayerRemoving:Connect(function(plr)
        local idx = tfind(state.players, plr)
        if idx then table.remove(state.players, idx) end
        state.teamVal[plr] = nil
        state.teamAt[plr] = nil
        dropRecord(plr)
    end)

    RunService:BindToRenderStep("CatwareESP", Enum.RenderPriority.Camera.Value + 1, step)
end

function espModule:Stop()
    if not state.running then return end
    state.running = false
    pcall(function() RunService:UnbindFromRenderStep("CatwareESP") end)
    for _, conn in ipairs(state.connections) do conn:Disconnect() end
    tclear(state.connections)
    tclear(state.players)
    tclear(state.records)
    tclear(state.itemMeta)
    tclear(state.teamVal)
    tclear(state.teamAt)
    state.vms, state.vmAt = {}, -1
    state.hadEntities, state.hadItems, state.dead = false, false, false
    view.fade = 1
    if state.gui then
        state.gui:Destroy()
        state.gui = nil
    end
    state.itemRenderer = nil
end

function espModule:Restart()
    self:Stop()
    self:Start()
end

function espModule:Destroy()
    self:Stop()
end

function espModule:Toggle()
    if state.running then self:Stop() else self:Start() end
end

function espModule:IsRunning()
    return state.running
end

function espModule:UpdateSettings(new)
    local function merge(dst, src)
        for k, v in pairs(src) do
            if type(v) == "table" and type(dst[k]) == "table" then
                merge(dst[k], v)
            else
                dst[k] = v
            end
        end
    end
    merge(self.Settings, new)
end

function espModule:GetSettings()
    return self.Settings
end

return espModule
