print('2')

local cloneref = cloneref or function(object) return object end

local Players = cloneref(game:GetService("Players"))
local RunService = cloneref(game:GetService("RunService"))
local UserInputService = cloneref(game:GetService("UserInputService"))
local HttpService = cloneref(game:GetService("HttpService"))
local TextService = cloneref(game:GetService("TextService"))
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
local rad = math.rad
local tan = math.tan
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
local envTable = (typeof(getgenv) == "function" and getgenv()) or _G

local espModule = {}

local PLACE_ATTRIBUTE_TEAMS = 72920620366355
local PLACE_BONE_HITBOXES = 107950040366711

local KEY_COLORS = {
    [0] = rgb(255, 0, 255),
    [1] = rgb(0, 255, 255),
    [2] = rgb(0, 0, 255),
}

local HITBOX_HEAD = { "Bip001 Head" }
local HITBOX_BODY = { "Bip001 Spine1", "Bip001 L Thigh", "Bip001 L Calf", "Bip001 R Thigh", "Bip001 R Calf" }
local HITBOX_BONES = {
    { "Bip001 Head", "Bip001 Spine1" },
    { "Bip001 Spine1", "Bip001 L Thigh" }, { "Bip001 L Thigh", "Bip001 L Calf" },
    { "Bip001 Spine1", "Bip001 R Thigh" }, { "Bip001 R Thigh", "Bip001 R Calf" },
}

local ARMOR_DEFAULT = { rgb(60, 160, 255), rgb(40, 110, 230), rgb(20, 60, 170) }

local CHAMS_DESIGNS = {
    Neon = { Style = 0, Brightness = 1.1, Contrast = 1.1, Bloom = 0.4, BloomSpread = 3.0, Speed = 1.5, Scale = 3.0 },
    Matrix = { Style = 1, Brightness = 1.2, Contrast = 1.0, Bloom = 0.5, BloomSpread = 3.5, Speed = 1.2, Scale = 2.5 },
    Frost = { Style = 2, Brightness = 1.1, Contrast = 1.1, Bloom = 0.4, BloomSpread = 3.0, Speed = 1.2, Scale = 3.0 },
    Lava = { Style = 3, Brightness = 1.1, Contrast = 1.0, Bloom = 0.55, BloomSpread = 3.0, Speed = 1.0, Scale = 3.0 },
    Cyber = { Style = 4, Brightness = 1.15, Contrast = 1.1, Bloom = 0.4, BloomSpread = 3.0, Speed = 0.8, Scale = 2.2 },
    Aurora = { Style = 5, Brightness = 1.1, Contrast = 1.05, Bloom = 0.45, BloomSpread = 3.0, Speed = 1.0, Scale = 2.8 },
    Plasma = { Style = 6, Brightness = 1.1, Contrast = 1.0, Bloom = 0.4, BloomSpread = 3.0, Speed = 1.2, Scale = 2.6 },
    Galaxy = { Style = 7, Brightness = 1.15, Contrast = 1.1, Bloom = 0.4, BloomSpread = 3.0, Speed = 0.7, Scale = 3.0 },
    Pulse = { Style = 8, Brightness = 1.1, Contrast = 1.0, Bloom = 0.5, BloomSpread = 3.0, Speed = 1.0, Scale = 2.0 },
    Ripple = { Style = 9, Brightness = 1.1, Contrast = 1.05, Bloom = 0.4, BloomSpread = 3.0, Speed = 1.0, Scale = 2.4 },
    Stripes = { Style = 10, Brightness = 1.1, Contrast = 1.0, Bloom = 0.35, BloomSpread = 3.0, Speed = 0.9, Scale = 3.0 },
    Gradient = { Style = 11, Brightness = 1.05, Contrast = 1.0, Bloom = 0.35, BloomSpread = 3.0, Speed = 0.8, Scale = 2.0 },
    Waves = { Style = 12, Brightness = 1.1, Contrast = 1.05, Bloom = 0.4, BloomSpread = 3.0, Speed = 1.0, Scale = 2.6 },
    Solid = { Style = 13, Brightness = 1.05, Contrast = 1.0, Bloom = 0.3, BloomSpread = 2.5, Speed = 0.6, Scale = 2.0 },
}

local CHAMS_DESIGN_NAMES = { "Neon", "Matrix", "Frost", "Lava", "Cyber", "Aurora", "Plasma", "Galaxy", "Pulse", "Ripple", "Stripes", "Gradient", "Waves", "Solid" }

local function chamsFromDesign(name, into)
    local design = CHAMS_DESIGNS[name] or CHAMS_DESIGNS.Neon
    into = into or {}
    into.Design = CHAMS_DESIGNS[name] and name or "Neon"
    into.Brightness = design.Brightness
    into.Contrast = design.Contrast
    into.Bloom = design.Bloom
    into.BloomSpread = design.BloomSpread
    into.Speed = design.Speed
    into.Scale = design.Scale
    return into
end

local function entitySettings(preset)
    local armor = preset.armor or ARMOR_DEFAULT
    return {
        Enabled = false,
        BoxEnabled = false, BoxType = "Corner", Thickness = 1, LineColor = preset.main,
        BoxGlow = false,
        BoxFill = false, BoxFillColor1 = preset.fill1, BoxFillColor2 = preset.fill2, BoxFillTransparency = 0.7,
        BoxFillRotation = 0, BoxFillSpeed = 2,
        Chams = false, ChamsKey = preset.key, ChamsType = "Adornment",
        AdornmentTransparency = 0.55, AdornmentGlowTransparency = 0.78,
        ChamsSettings = chamsFromDesign(preset.design, {
            Color1 = preset.c1 or rgb(12, 120, 110),
            Color2 = preset.c2 or rgb(48, 220, 245),
            Color3 = preset.c3 or rgb(195, 85, 235),
            ColorCount = 3,
        }),
        Names = false, NameType = "Display", NameColor = preset.text1, NameColor2 = preset.text2, NamePos = "Top",
        Distance = false, DistanceColor = preset.text1, DistanceColor2 = preset.text2, DistancePos = "Right",
        Tool = false, ToolColor = preset.text1, ToolColor2 = preset.text2, ToolPos = "Bottom",
        Flags = false, SelectedFlags = { "Walking", "Jumping", "Swimming", "Dih" },
        FlagColor1 = rgb(255, 255, 255), FlagColor2 = rgb(200, 200, 200), FlagsPos = "Right",
        HealthBar = false, HealthText = false, HealthBarPos = "Left",
        HealthBarThickness = 0.5, HealthBarOutline = 0.8,
        HealthHigh = preset.health[1], HealthMid = preset.health[2], HealthLow = preset.health[3],
        ArmorBar = false, ArmorBarPos = "Left",
        ArmorBarThickness = 0.5, ArmorBarOutline = 0.8,
        ArmorHigh = armor[1], ArmorMid = armor[2], ArmorLow = armor[3],
        BarGap = 2,
        HeadDot = false, HeadDotColor = rgb(255, 255, 255), HeadDotSize = 20, HeadDotOutlineThickness = 1,
        Skeleton = false, SkeletonThickness = 1, SkeletonMaxDistance = 400, SkeletonColor = preset.main, SkeletonColor2 = preset.skel2,
        Tracers = false, TracerThickness = 1, TracerOrigin = "Bottom", TracerColor = preset.main,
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
        key = 0, design = "Neon",
        c1 = rgb(255, 80, 80), c2 = rgb(255, 40, 40), c3 = rgb(200, 0, 0),
        main = rgb(255, 80, 80), fill1 = rgb(255, 80, 80), fill2 = rgb(255, 40, 40), skel2 = rgb(200, 200, 200),
        text1 = rgb(255, 255, 255), text2 = rgb(200, 200, 200),
        health = { rgb(0, 255, 100), rgb(255, 255, 0), rgb(255, 40, 40) },
        armor = { rgb(60, 160, 255), rgb(40, 110, 230), rgb(20, 60, 170) },
    }),
    Teammate = entitySettings({
        key = 1, design = "Frost",
        c1 = rgb(0, 180, 255), c2 = rgb(0, 100, 200), c3 = rgb(0, 50, 100),
        main = rgb(0, 180, 255), fill1 = rgb(0, 180, 255), fill2 = rgb(0, 100, 200), skel2 = rgb(100, 150, 200),
        text1 = rgb(180, 230, 255), text2 = rgb(100, 150, 200),
        health = { rgb(0, 200, 255), rgb(100, 200, 255), rgb(30, 80, 140) },
        armor = { rgb(200, 140, 255), rgb(160, 100, 230), rgb(100, 60, 170) },
    }),
    AI = entitySettings({
        key = 2, design = "Lava",
        c1 = rgb(255, 200, 50), c2 = rgb(255, 150, 0), c3 = rgb(255, 100, 0),
        main = rgb(255, 200, 50), fill1 = rgb(255, 200, 50), fill2 = rgb(255, 150, 0), skel2 = rgb(200, 150, 50),
        text1 = rgb(255, 255, 255), text2 = rgb(200, 200, 200),
        health = { rgb(0, 255, 100), rgb(255, 255, 0), rgb(255, 40, 40) },
        armor = { rgb(60, 160, 255), rgb(40, 110, 230), rgb(20, 60, 170) },
    }),
    Items = {
        Enabled = false, MaxDistance = 200, TextSize = 12,
        ShowNames = false, ShowDistance = false, ShowContents = false,
        Chams = false, ChamsFillTransparency = 0.3,
    },
}

espModule.Fonts = {}
espModule.FontNames = {}
espModule.FontStatus = {}
espModule.FontsReady = false
espModule.CustomFlags = {}
espModule.CustomAIs = {}
espModule.CustomEntities = espModule.CustomAIs
espModule.CustomItems = {}
espModule.ChamsDesigns = CHAMS_DESIGNS
espModule.ChamsDesignNames = CHAMS_DESIGN_NAMES
espModule.ChamsPresetNames = CHAMS_DESIGN_NAMES
espModule.ChamsPresets = CHAMS_DESIGNS
espModule.KeyColors = KEY_COLORS

local registryListeners = {}
local fontListeners = {}

local debugEnabled = false
local logLines = {}
local LOG_LIMIT = 200

local function log(level, message)
    local line = "[Catware][" .. level .. "] " .. message
    logLines[#logLines + 1] = line
    if #logLines > LOG_LIMIT then table.remove(logLines, 1) end
    if level == "ERROR" or level == "WARN" then
        warn(line)
    elseif debugEnabled then
        print(line)
    end
end

function espModule:SetDebug(enabled)
    debugEnabled = enabled ~= false
    log("INFO", "debug output " .. (debugEnabled and "on" or "off"))
end

function espModule:GetLog()
    return table.clone(logLines)
end

local function fireRegistry()
    for _, callback in ipairs(registryListeners) do task.spawn(callback) end
end

function espModule.OnRegistryChanged(callback)
    registryListeners[#registryListeners + 1] = callback
end

function espModule.OnFontsReady(callback)
    if espModule.FontsReady then
        task.spawn(callback)
    else
        fontListeners[#fontListeners + 1] = callback
    end
end

local function sortedKeys(source)
    local out = {}
    for key in pairs(source) do out[#out + 1] = key end
    table.sort(out)
    return out
end

function espModule.GetAINames() return sortedKeys(espModule.CustomAIs) end
function espModule.GetItemNames() return sortedKeys(espModule.CustomItems) end

function espModule.GetFlagNames()
    local out = { "Walking", "Jumping", "Swimming" }
    for _, name in ipairs(sortedKeys(espModule.CustomFlags)) do out[#out + 1] = name end
    return out
end

function espModule.GetChamsDesignNames() return CHAMS_DESIGN_NAMES end
function espModule.GetChamsPresetNames() return CHAMS_DESIGN_NAMES end

function espModule:AddDesign(name, design)
    if type(name) ~= "string" or name == "" or type(design) ~= "table" then return false end
    local style = clamp(floor((tonumber(design.Style) or 0) + 0.5), 0, 13)
    if not CHAMS_DESIGNS[name] then
        CHAMS_DESIGN_NAMES[#CHAMS_DESIGN_NAMES + 1] = name
    end
    CHAMS_DESIGNS[name] = {
        Style = style,
        Brightness = tonumber(design.Brightness) or 1.1,
        Contrast = tonumber(design.Contrast) or 1.0,
        Bloom = tonumber(design.Bloom) or 0.4,
        BloomSpread = tonumber(design.BloomSpread) or 3.0,
        Speed = tonumber(design.Speed) or 1.0,
        Scale = tonumber(design.Scale) or 3.0,
    }
    return true
end

function espModule:LoadDesigns(source)
    if type(source) ~= "string" or source == "" then return false, "empty source" end
    local code = source
    if source:match("^https?://") then
        local ok, response = pcall(function() return game:HttpGet(source) end)
        if not ok or type(response) ~= "string" then return false, "download failed" end
        code = response
    end
    local chunk, compileError = loadstring(code)
    if not chunk then return false, tostring(compileError) end
    local ok, result = pcall(chunk)
    if not ok then return false, tostring(result) end
    if type(result) ~= "table" then return false, "script must return a table" end

    local count = 0
    for key, design in pairs(result) do
        local name = key
        if type(key) == "number" and type(design) == "table" then name = design.Name end
        if type(name) == "string" and self:AddDesign(name, design) then count += 1 end
    end
    if count == 0 then return false, "no designs found" end
    fireRegistry()
    return true, count
end

function espModule:SetChamsDesign(name, target)
    if not CHAMS_DESIGNS[name] then return false end
    local settings = self.Settings
    local groups = { settings.Enemy, settings.Teammate, settings.AI }
    if type(target) == "string" then
        groups = { settings[target] }
    elseif type(target) == "table" then
        groups = { target }
    end
    for _, group in ipairs(groups) do
        if group and group.ChamsSettings then chamsFromDesign(name, group.ChamsSettings) end
    end
    return true
end

function espModule:SetChamsPreset(name, target)
    return self:SetChamsDesign(name, target)
end

function espModule:AddFlag(name, callback)
    self.CustomFlags[name] = { Func = callback }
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

local RESERVED_ITEM_KEYS = {
    Enabled = true, MaxDistance = true, TextSize = true, ShowNames = true,
    ShowDistance = true, ShowContents = true, Chams = true, ChamsFillTransparency = true,
}

function espModule:AddItem(name, source, options)
    local items = self.Settings.Items
    if type(name) ~= "string" or name == "" or source == nil then return nil end
    if RESERVED_ITEM_KEYS[name] then return nil end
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

local FONT_DIR = "catware_fonts"
local FONT_URL = "https://raw.githubusercontent.com/personalvalor/Catware/refs/heads/main/fonts/"
local FONT_HEADERS = { "\0\1\0\0", "true", "OTTO", "ttcf" }
local FONT_WORKERS = 4
local FONT_MAX_ATTEMPTS = 3
local FONT_RETRY_DELAY = 20
local PROBE_TEXT = "Catware ESP 0123456789 WMwm"
local EXECUTOR_FUNCTIONS = { "writefile", "readfile", "isfile", "isfolder", "makefolder", "getcustomasset" }

local fontFiles = {
    { "Tahoma", "Tahoma.ttf" }, { "Tahoma Bold", "tahoma_bold.ttf" },
    { "Tahoma Modern Bold", "Tahoma-Modern-Bold.ttf" }, { "Tahoma Modern", "Tahoma-Modern.ttf" },
    { "Comfortaa", "Comfortaa-Regular.ttf" }, { "HankenGrotesk", "HankenGrotesk-SemiBold.ttf" },
    { "Inter Medium", "Inter_28pt-Medium.ttf" }, { "Inter SemiBold", "Inter_28pt-SemiBold.ttf" },
    { "Light Modern", "Light Modern.ttf" }, { "Minecraftia", "Minecraftia-Regular.ttf" },
    { "ProggyClean", "ProggyClean.ttf" }, { "ProggyTiny", "ProggyTiny.ttf" },
    { "Rubik", "Rubik-Regular.ttf" }, { "Verdana", "Verdana-Font.ttf" },
    { "Tahoma 8px", "fs-tahoma-8px.ttf" }, { "Open Sans PX", "open-sans-px.ttf" },
    { "Smallest Pixel-7", "smallest_pixel-7.ttf" },
    { "Gojiberry Quibble", "GojiberryQuibbleFreeRegular-7OldK.ttf" },
}

local fontFileMap = {}
for _, entry in ipairs(fontFiles) do
    espModule.FontNames[#espModule.FontNames + 1] = entry[1]
    fontFileMap[entry[1]] = entry[2]
end

local fallbackFont = Font.new("rbxasset://fonts/families/GothamSSm.json")
local fontPending, fontFailAt = {}, {}

local function fontStatus(name)
    local status = espModule.FontStatus[name]
    if not status then
        status = { state = "idle", stage = "-", reason = "", attempts = 0, bytes = 0, width = 0 }
        espModule.FontStatus[name] = status
    end
    return status
end

local function hasFunction(name)
    return typeof(envTable[name]) == "function"
end

local function fsReady()
    return hasFunction("writefile") and hasFunction("isfile") and hasFunction("getcustomasset")
end

local function httpGetAvailable()
    local ok, result = pcall(function() return typeof(game.HttpGet) == "function" end)
    return ok and result
end

local function checkFontData(data)
    if type(data) ~= "string" then
        return false, "response was " .. typeof(data) .. " instead of a string"
    end
    if #data < 256 then
        return false, ("only %d bytes received: %q"):format(#data, data:sub(1, 60))
    end
    if not tfind(FONT_HEADERS, data:sub(1, 4)) then
        local preview = (data:sub(1, 60):gsub("[^%g ]", "."))
        return false, ("not a ttf/otf, file starts with %q"):format(preview)
    end
    return true
end

local function buildFont(name, status)
    local file = fontFileMap[name]
    local path = FONT_DIR .. "/" .. file

    local needsDownload = true
    if isfile(path) then
        if hasFunction("readfile") then
            local readOk, cached = pcall(readfile, path)
            local valid, why = false, "readfile failed"
            if readOk then valid, why = checkFontData(cached) end
            if valid then
                needsDownload = false
                status.bytes = #cached
            else
                log("WARN", name .. ": cached file is bad (" .. tostring(why) .. "), downloading again")
            end
        else
            needsDownload = false
        end
    end

    if needsDownload then
        local url = FONT_URL .. (file:gsub(" ", "%%20"))
        local getOk, data = pcall(function() return game:HttpGet(url) end)
        if not getOk then return nil, "download", data end
        local valid, why = checkFontData(data)
        if not valid then return nil, "validate", why end
        local writeOk, writeError = pcall(writefile, path, data)
        if not writeOk then return nil, "write", writeError end
        status.bytes = #data
    end

    local assetOk, fileAsset = pcall(getcustomasset, path)
    if not assetOk or type(fileAsset) ~= "string" or fileAsset == "" then
        return nil, "asset", tostring(fileAsset)
    end

    local jsonPath = FONT_DIR .. "/" .. (name:gsub("%s", "_")) .. ".json"
    local encoded = HttpService:JSONEncode({
        name = name,
        faces = { {
            name = "Regular",
            weight = 400,
            style = "normal",
            assetId = fileAsset,
        } },
    })
    local jsonWriteOk, jsonWriteError = pcall(writefile, jsonPath, encoded)
    if not jsonWriteOk then return nil, "family", jsonWriteError end

    local familyOk, familyAsset = pcall(getcustomasset, jsonPath)
    if not familyOk or type(familyAsset) ~= "string" or familyAsset == "" then
        return nil, "family", tostring(familyAsset)
    end

    local fontOk, font = pcall(Font.new, familyAsset, Enum.FontWeight.Regular, Enum.FontStyle.Normal)
    if not fontOk or not font then return nil, "font", tostring(font) end
    return font
end

local function measureWidths(font)
    local params = newInstance("GetTextBoundsParams")
    params.Text = PROBE_TEXT
    params.Size = 18
    params.Width = 10000
    params.Font = font
    local custom = TextService:GetTextBoundsAsync(params)
    params.Font = fallbackFont
    local base = TextService:GetTextBoundsAsync(params)
    return custom.X, base.X
end

local function markFailed(name, status, stage, reason)
    status.state, status.stage, status.reason = "failed", stage, tostring(reason)
    status.attempts += 1
    fontFailAt[name] = clock()
    log("ERROR", ("font '%s' failed at %s (attempt %d): %s"):format(name, stage, status.attempts, tostring(reason)))
end

local function verifyFont(name, font)
    local status = fontStatus(name)
    local ok, customWidth, baseWidth = pcall(measureWidths, font)
    if not ok then
        espModule.Fonts[name] = nil
        markFailed(name, status, "render", customWidth)
        return
    end
    status.width = customWidth
    if customWidth == baseWidth then
        status.reason = "renders at the same width as the fallback font"
        log("WARN", name .. " measures identical to the fallback font, roblox may have rejected the file")
    else
        log("INFO", ("font '%s' ok (%d bytes, probe width %d)"):format(name, status.bytes, customWidth))
    end
end

local function loadFont(name)
    if espModule.Fonts[name] then return true end
    if fontPending[name] or not fontFileMap[name] then return false end

    fontPending[name] = true
    local status = fontStatus(name)
    status.state = "loading"

    local ok, font, stage, reason = pcall(buildFont, name, status)
    fontPending[name] = nil
    if not ok then font, stage, reason = nil, "internal", font end

    if not font then
        markFailed(name, status, stage or "unknown", reason)
        return false
    end

    espModule.Fonts[name] = font
    status.state, status.stage, status.reason = "loaded", "done", ""
    task.spawn(verifyFont, name, font)
    return true
end

local function requestFont(name)
    if espModule.Fonts[name] or fontPending[name] or not fontFileMap[name] then return end
    local status = fontStatus(name)
    if status.attempts >= FONT_MAX_ATTEMPTS then return end
    local failedAt = fontFailAt[name]
    if failedAt and clock() - failedAt < FONT_RETRY_DELAY then return end
    if not fsReady() then return end
    task.spawn(loadFont, name)
end

local function getFont(name)
    local fonts = espModule.Fonts
    local font = fonts[name]
    if font then return font end
    requestFont(name)
    return fonts["Tahoma"] or fonts["Tahoma Modern"] or fonts["Tahoma 8px"] or fallbackFont
end

local function finishFonts()
    if not next(espModule.Fonts) then
        log("WARN", "no custom fonts loaded, falling back to built-in fonts")
        pcall(function()
            espModule.Fonts["Tahoma"] = Font.fromEnum(Enum.Font.Code)
            espModule.Fonts["Gojiberry Quibble"] = Font.fromEnum(Enum.Font.Code)
        end)
    end
    espModule.FontsReady = true
    for _, callback in ipairs(fontListeners) do task.spawn(callback) end
    tclear(fontListeners)
end

local function missingFunctions()
    local missing = {}
    for _, name in ipairs(EXECUTOR_FUNCTIONS) do
        if not hasFunction(name) then missing[#missing + 1] = name end
    end
    if not httpGetAvailable() then missing[#missing + 1] = "game:HttpGet" end
    return missing
end

local function loadFonts()
    if not fsReady() then
        log("ERROR", "executor is missing file functions: " .. table.concat(missingFunctions(), ", "))
        finishFonts()
        return
    end

    pcall(function()
        if hasFunction("makefolder") and not (hasFunction("isfolder") and isfolder(FONT_DIR)) then
            makefolder(FONT_DIR)
        end
    end)

    local settings = espModule.Settings
    local order, seen = {}, {}
    local function queue(name)
        if name and not seen[name] and fontFileMap[name] then
            seen[name] = true
            order[#order + 1] = name
        end
    end
    queue(settings.TextFont)
    queue(settings.FlagsFont)
    queue(settings.HealthFont)
    queue("Tahoma")
    queue("Gojiberry Quibble")
    for _, entry in ipairs(fontFiles) do queue(entry[1]) end

    local nextIndex, activeWorkers = 0, FONT_WORKERS
    local function worker()
        while true do
            nextIndex += 1
            local name = order[nextIndex]
            if not name then break end
            if not loadFont(name) then
                task.wait(0.5)
                loadFont(name)
            end
        end
        activeWorkers -= 1
        if activeWorkers == 0 then finishFonts() end
    end
    for _ = 1, FONT_WORKERS do task.spawn(worker) end
end

function espModule:RetryFonts()
    for name, status in pairs(self.FontStatus) do
        if status.state == "failed" then
            status.attempts = 0
            fontFailAt[name] = nil
            task.spawn(loadFont, name)
        end
    end
end

function espModule:PrintFontReport()
    local lines = {}
    local missing = missingFunctions()
    lines[#lines + 1] = "[Catware] font report"
    lines[#lines + 1] = "  executor functions missing: " .. (#missing > 0 and table.concat(missing, ", ") or "none")
    lines[#lines + 1] = "  fonts ready flag: " .. tostring(self.FontsReady)
    for _, name in ipairs(self.FontNames) do
        local status = fontStatus(name)
        lines[#lines + 1] = ("  %-20s %-8s stage=%-9s tries=%d bytes=%d %s"):format(
            name, status.state, status.stage, status.attempts, status.bytes, status.reason
        )
    end
    local report = table.concat(lines, "\n")
    print(report)
    return report
end

local function getTeamValue(player)
    if not player then return nil end
    local team = player:GetAttribute("Team")
    if team ~= nil then return team end
    local character = player.Character
    if character then
        team = character:GetAttribute("Team")
        if team ~= nil then return team end
    end
    if player.Team then return player.Team.Name end
    return nil
end

local function attributeTeamCheck(player)
    local mine, theirs = getTeamValue(LocalPlayer), getTeamValue(player)
    if mine == nil or theirs == nil then return false end
    return mine == theirs
end

local customTeamCheck = false

espModule.IsTeam = function(player)
    if not player or player == LocalPlayer then return false end
    if game.PlaceId == PLACE_ATTRIBUTE_TEAMS then return attributeTeamCheck(player) end
    if player.Team and LocalPlayer.Team and player.Team == LocalPlayer.Team then return true end
    local character = player.Character
    return character ~= nil and character:FindFirstChild("SquadBillboard") ~= nil
end

function espModule:SetTeamCheck(callback)
    if type(callback) == "function" then
        customTeamCheck = true
        self.IsTeam = callback
    end
end

task.spawn(function()
    local ok, remoteCheck = pcall(function()
        return loadstring(game:HttpGet("https://raw.githubusercontent.com/personalvalor/Catware/refs/heads/main/TeamCheck.lua"))()
    end)
    if customTeamCheck then return end
    if ok and type(remoteCheck) == "function" then
        espModule.IsTeam = function(player)
            if not player or player == LocalPlayer then return false end
            if game.PlaceId == PLACE_ATTRIBUTE_TEAMS then return attributeTeamCheck(player) end
            return remoteCheck(player)
        end
    elseif not ok then
        log("WARN", "remote team check failed to load: " .. tostring(remoteCheck))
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
local lineStep = 12

local function pickSide(value, default)
    if SIDE_OK[value] then return value end
    return default
end

local function poolGet(key)
    local entry = LPOOL[key]
    if not entry then
        entry = {}
        LPOOL[key] = entry
    end
    return entry
end

local function layBar(key, side, x, y, w, h, thick, outline, gap)
    local r = poolGet(key)
    local advance = gap + thick + outline * 2
    if side == "Left" then
        r.x, r.y, r.w, r.h, r.vertical = x - LOFF.Left - gap - outline - thick, y, thick, h, true
        LOFF.Left += advance
    elseif side == "Right" then
        r.x, r.y, r.w, r.h, r.vertical = x + w + LOFF.Right + gap + outline, y, thick, h, true
        LOFF.Right += advance
    elseif side == "Top" then
        r.x, r.y, r.w, r.h, r.vertical = x, y - LOFF.Top - gap - outline - thick, w, thick, false
        LOFF.Top += advance
    else
        r.x, r.y, r.w, r.h, r.vertical = x, y + h + LOFF.Bottom + gap + outline, w, thick, false
        LOFF.Bottom += advance
    end
    r.side = side
    LAY[key] = r
    return r.x, r.y
end

local function layText(r, side, x, y, w, h)
    if side == "Top" then
        r.x, r.y, r.ax, r.ay = x + w * 0.5, y - LPAD - LOFF.Top, 0.5, 1
        LOFF.Top += lineStep
    elseif side == "Bottom" then
        r.x, r.y, r.ax, r.ay = x + w * 0.5, y + h + LPAD + LOFF.Bottom, 0.5, 0
        LOFF.Bottom += lineStep
    elseif side == "Left" then
        r.x, r.y, r.ax, r.ay = x - LPAD - LOFF.Left, y - 1 + LROWS.Left * lineStep, 1, 0
        LROWS.Left += 1
    else
        r.x, r.y, r.ax, r.ay = x + w + LPAD + LOFF.Right, y - 1 + LROWS.Right * lineStep, 0, 0
        LROWS.Right += 1
    end
    return r
end

local function layHealth(side, config, x, y, w, h, size, ratio, thick, outline, gap)
    local rx, ry = layBar("health", side, x, y, w, h, thick, outline, gap)
    if not config.HealthText then return end
    local r = poolGet("healthText")
    local textY = clamp(y + h - h * ratio - 5, y - 2, y + h - 10)
    local textX = clamp(x + w * ratio, x, x + w)
    if side == "Left" then
        r.x, r.y, r.ax, r.ay = rx - outline - LPAD, textY, 1, 0
        LOFF.Left += 16
    elseif side == "Right" then
        r.x, r.y, r.ax, r.ay = rx + thick + outline + LPAD, textY, 0, 0
        LOFF.Right += 16
    elseif side == "Top" then
        r.x, r.y, r.ax, r.ay = textX, ry - outline - LPAD, 0.5, 1
        LOFF.Top += size + 2
    else
        r.x, r.y, r.ax, r.ay = textX, ry + thick + outline + LPAD, 0.5, 0
        LOFF.Bottom += size + 2
    end
    LAY.healthText = r
end

local function setItem(index, key, kind, side, slot, order)
    local item = LITEMS[index]
    item.key, item.kind, item.side, item.slot, item.n = key, kind, side, slot, order
end

function espModule.Layout(config, x, y, w, h, options)
    local size = options.size or 12
    local ratio = options.ratio or 1
    lineStep = size

    LAY.health, LAY.armor, LAY.name, LAY.distance, LAY.tool, LAY.healthText = nil, nil, nil, nil, nil, nil
    LOFF.Top, LOFF.Bottom, LOFF.Left, LOFF.Right = 0, 0, 0, 0
    LROWS.Left, LROWS.Right = 0, 0

    local count = 0
    if options.health then
        count += 1
        setItem(count, "health", "healthbar", pickSide(config.HealthBarPos, "Left"), config.HealthBarSlot or 1, 1)
    end
    if options.armor then
        count += 1
        setItem(count, "armor", "bar", pickSide(config.ArmorBarPos, "Left"), config.ArmorBarSlot or 2, 2)
    end
    if config.Names then
        count += 1
        setItem(count, "name", "text", pickSide(config.NamePos, "Top"), config.NameSlot or 3, 3)
    end
    if config.Distance and not (config.Names and config.DistancePos == "Name") then
        count += 1
        setItem(count, "distance", "text", pickSide(config.DistancePos, "Right"), config.DistanceSlot or 4, 4)
    end
    if config.Tool then
        count += 1
        setItem(count, "tool", "text", pickSide(config.ToolPos, "Bottom"), config.ToolSlot or 5, 5)
    end

    for i = 2, count do
        local item = LITEMS[i]
        local j = i - 1
        while j >= 1 and (LITEMS[j].slot > item.slot or (LITEMS[j].slot == item.slot and LITEMS[j].n > item.n)) do
            LITEMS[j + 1] = LITEMS[j]
            j -= 1
        end
        LITEMS[j + 1] = item
    end

    local gap = config.BarGap or 2
    for i = 1, count do
        local item = LITEMS[i]
        if item.kind == "healthbar" then
            layHealth(item.side, config, x, y, w, h, size, ratio,
                mmax(1, floor(config.HealthBarThickness or 2)), mmax(0, floor(config.HealthBarOutline or 1)), gap)
        elseif item.kind == "bar" then
            layBar(item.key, item.side, x, y, w, h,
                mmax(1, floor(config.ArmorBarThickness or 2)), mmax(0, floor(config.ArmorBarOutline or 1)), gap)
        elseif item.side ~= "Left" and item.side ~= "Right" then
            LAY[item.key] = layText(poolGet(item.key), item.side, x, y, w, h)
        end
    end
    for i = 1, count do
        local item = LITEMS[i]
        if item.kind == "text" and (item.side == "Left" or item.side == "Right") then
            LAY[item.key] = layText(poolGet(item.key), item.side, x, y, w, h)
        end
    end

    local flagCount = options.flagCount or 0
    local total = (config.Flags and flagCount > 0) and flagCount or 0
    local lines = LAY.flagLines
    for i = #lines, total + 1, -1 do lines[i] = nil end
    if total > 0 then
        local side = pickSide(config.FlagsPos, "Right")
        for i = 1, total do
            local slot = FPOOL[i]
            if not slot then
                slot = {}
                FPOOL[i] = slot
            end
            lines[i] = layText(slot, side, x, y, w, h)
        end
    end

    return LAY
end

local SHADER_VERTEX = [[
struct VSOut {
	float4 pos : SV_POSITION;
	float2 uv  : TEXCOORD0;
};

VSOut main(uint id : SV_VertexID) {
	VSOut o;
	o.uv  = float2((id << 1) & 2, id & 2);
	o.pos = float4(o.uv * float2(2.0, -2.0) + float2(-1.0, 1.0), 0.0, 1.0);
	return o;
}
]]

local SHADER_PIXEL = [[
Texture2D    Scene  : register(t0);
SamplerState Linear : register(s0);

cbuffer Params : register(b0) {
	float  time;
	float2 resolution;
	float2 mouse;
};

cbuffer User : register(b1) {
	float3 g0_color1;
	float3 g0_color2;
	float3 g0_color3;
	float  g0_colorCount;
	float  g0_brightness;
	float  g0_contrast;
	float  g0_glowIntensity;
	float  g0_glowSpread;
	float  g0_speed;
	float  g0_scale;
	float  g0_style;
	float  g0_enabled;

	float3 g1_color1;
	float3 g1_color2;
	float3 g1_color3;
	float  g1_colorCount;
	float  g1_brightness;
	float  g1_contrast;
	float  g1_glowIntensity;
	float  g1_glowSpread;
	float  g1_speed;
	float  g1_scale;
	float  g1_style;
	float  g1_enabled;

	float3 g2_color1;
	float3 g2_color2;
	float3 g2_color3;
	float  g2_colorCount;
	float  g2_brightness;
	float  g2_contrast;
	float  g2_glowIntensity;
	float  g2_glowSpread;
	float  g2_speed;
	float  g2_scale;
	float  g2_style;
	float  g2_enabled;

	float  ui_x;
	float  ui_y;
	float  ui_w;
	float  ui_h;
	float  ui_on;
};

struct Grp {
	float3 c1;
	float3 c2;
	float3 c3;
	float cc;
	float br;
	float ct;
	float gi;
	float gs;
	float sp;
	float sc;
	float st;
	float en;
};

Grp getGrp(int i) {
	Grp g;
	if (i == 0) {
		g.c1 = g0_color1; g.c2 = g0_color2; g.c3 = g0_color3; g.cc = g0_colorCount;
		g.br = g0_brightness; g.ct = g0_contrast; g.gi = g0_glowIntensity; g.gs = g0_glowSpread;
		g.sp = g0_speed; g.sc = g0_scale; g.st = g0_style; g.en = g0_enabled;
	} else if (i == 1) {
		g.c1 = g1_color1; g.c2 = g1_color2; g.c3 = g1_color3; g.cc = g1_colorCount;
		g.br = g1_brightness; g.ct = g1_contrast; g.gi = g1_glowIntensity; g.gs = g1_glowSpread;
		g.sp = g1_speed; g.sc = g1_scale; g.st = g1_style; g.en = g1_enabled;
	} else {
		g.c1 = g2_color1; g.c2 = g2_color2; g.c3 = g2_color3; g.cc = g2_colorCount;
		g.br = g2_brightness; g.ct = g2_contrast; g.gi = g2_glowIntensity; g.gs = g2_glowSpread;
		g.sp = g2_speed; g.sc = g2_scale; g.st = g2_style; g.en = g2_enabled;
	}
	return g;
}

float hash21(float2 p) {
	p = frac(p * float2(127.1, 311.7));
	p += dot(p, p + 34.23);
	return frac(p.x * p.y);
}

float noise2D(float2 p) {
	float2 i = floor(p);
	float2 f = frac(p);
	f = f * f * (3.0 - 2.0 * f);
	float a = hash21(i);
	float b = hash21(i + float2(1.0, 0.0));
	float c = hash21(i + float2(0.0, 1.0));
	float d = hash21(i + float2(1.0, 1.0));
	return lerp(lerp(a, b, f.x), lerp(c, d, f.x), f.y);
}

float3 palette(float x, Grp g) {
	x = saturate(x);
	if (g.cc < 1.5) {
		return g.c1 * lerp(0.15, 1.0, x);
	}
	if (g.cc < 2.5) {
		return lerp(g.c1, g.c2, x);
	}
	float3 a = lerp(g.c1, g.c2, saturate(x * 2.0));
	return lerp(a, g.c3, saturate((x - 0.5) * 2.0));
}

float3 glowCol(Grp g) {
	if (g.cc > 2.5) return g.c3;
	if (g.cc > 1.5) return g.c2;
	return g.c1;
}

float keyAmount(float3 c, int k) {
	float3 key;
	if (k == 0) key = float3(1.0, 0.0, 1.0);
	else if (k == 1) key = float3(0.0, 1.0, 1.0);
	else key = float3(0.0, 0.0, 1.0);
	float3 d = abs(c - key);
	float err = max(d.x, max(d.y, d.z));
	return 1.0 - smoothstep(0.04, 0.12, err);
}

float3 cleanKey(float3 c, int k, float remove) {
	if (k == 2) {
		float e2 = max(c.b - max(c.r, c.g), 0.0);
		c.b -= e2 * remove;
		return c;
	}
	if (k == 0) {
		float e0 = max(min(c.r, c.b) - c.g, 0.0);
		c.r -= e0 * remove;
		c.b -= e0 * remove;
		return c;
	}
	float e1 = max(min(c.g, c.b) - c.r, 0.0);
	c.g -= e1 * remove;
	c.b -= e1 * remove;
	return c;
}

float2 patNeon(float2 p, float t) {
	float w = sin(p.x * 1.3 + p.y * 0.9 + t) * 0.5 + sin(p.y * 2.1 - p.x * 0.7 - t * 1.3) * 0.5;
	float v = 0.5 + 0.5 * sin((p.x * 0.8 + p.y * 1.2) * 2.0 + w * 1.6 - t * 0.8);
	return float2(smoothstep(0.0, 1.0, v), smoothstep(0.88, 1.0, v) * 0.3);
}

float2 patMatrix(float2 p, float t) {
	float2 q = float2(p.x * 2.0, p.y);
	float h = hash21(float2(floor(q.x), 7.0));
	float y = frac(q.y * 0.35 - t * (0.18 + h * 0.3) + h * 9.0);
	float fx = frac(q.x);
	float mask = smoothstep(0.0, 0.15, fx) * smoothstep(1.0, 0.85, fx);
	float v = saturate(pow(y, 2.2) * lerp(0.5, 1.0, mask) + 0.08);
	return float2(v, smoothstep(0.9, 1.0, y) * mask * 0.35);
}

float2 patFrost(float2 p, float t) {
	float a = noise2D(p * 0.9 + float2(t * 0.15, -t * 0.1));
	float b = noise2D(p * 2.1 - float2(t * 0.2, t * 0.12) + a * 1.5);
	float v = smoothstep(0.15, 0.85, a * 0.6 + b * 0.4);
	return float2(v, smoothstep(0.82, 0.98, b) * 0.25);
}

float2 patLava(float2 p, float t) {
	float n = noise2D(float2(p.x * 1.1, p.y * 1.4 - t * 0.9));
	float n2 = noise2D(p * 2.0 + float2(0.0, -t * 1.3) + n);
	float v = saturate(n * 0.65 + n2 * 0.45 + sin(p.y * 1.4 - t * 1.2) * 0.12 + 0.05);
	v = smoothstep(0.1, 0.9, v);
	return float2(v, smoothstep(0.8, 1.0, v) * 0.25);
}

float2 patCyber(float2 uv, float2 p, float t) {
	float sweep = smoothstep(0.0, 1.0, 0.5 + 0.5 * sin(p.y * 2.4 - t * 2.0));
	float lines = 0.5 + 0.5 * sin(uv.y * resolution.y * 0.9);
	float gx = smoothstep(0.93, 0.98, frac(p.x * 3.0));
	float gy = smoothstep(0.93, 0.98, frac(p.y * 3.0));
	float v = saturate(0.25 + sweep * 0.55 + lines * 0.1);
	return float2(v, max(gx, gy) * 0.2 + smoothstep(0.9, 1.0, sweep) * 0.2);
}

float2 patAurora(float2 p, float t) {
	float w = noise2D(p * 0.7 + float2(t * 0.2, -t * 0.1));
	float c = p.x * 1.2 + p.y * 0.7 + w * 2.0;
	float k1 = pow(saturate(1.0 - abs(sin(c * 3.14159 + t * 0.4))), 2.0);
	float k2 = pow(saturate(1.0 - abs(sin(c * 5.5 - t * 0.6))), 3.0);
	float v = saturate(k1 * 0.7 + k2 * 0.4 + w * 0.25);
	return float2(v, smoothstep(0.7, 1.0, k1 * k2) * 0.3);
}

float2 patPlasma(float2 p, float t) {
	float v = sin(p.x * 1.7 + t) + sin(p.y * 2.1 - t * 1.2) + sin((p.x + p.y) * 1.3 + t * 0.7);
	v += sin(length(p + float2(sin(t * 0.5), cos(t * 0.4)) * 2.0) * 2.5);
	return float2(smoothstep(0.0, 1.0, v * 0.125 + 0.5), 0.0);
}

float2 patGalaxy(float2 p, float t) {
	float a = noise2D(p * 0.8 + t * 0.05);
	float b = noise2D(p * 1.7 - t * 0.08 + a);
	float v = smoothstep(0.1, 0.9, a * 0.55 + b * 0.55);
	float s = hash21(floor(p * 14.0));
	float star = step(0.985, s) * (0.6 + 0.4 * sin(t * 3.0 + s * 50.0));
	return float2(v, star);
}

float2 patPulse(float2 p, float t) {
	float v = 0.5 + 0.5 * sin(t * 2.0 + p.y * 0.8);
	v = lerp(0.2, 1.0, smoothstep(0.0, 1.0, v));
	return float2(v, smoothstep(0.9, 1.0, v) * 0.2);
}

float2 patRipple(float2 p, float t) {
	float d = length(p - float2(2.5, 1.5));
	float v = 0.5 + 0.5 * sin(d * 3.0 - t * 2.5);
	return float2(smoothstep(0.0, 1.0, v), smoothstep(0.92, 1.0, v) * 0.25);
}

float2 patStripes(float2 p, float t) {
	float f = frac((p.x + p.y) * 0.9 - t * 0.35);
	float tri = 1.0 - abs(f * 2.0 - 1.0);
	return float2(smoothstep(0.0, 1.0, tri), smoothstep(0.92, 1.0, tri) * 0.2);
}

float2 patGradient(float2 p, float t) {
	float v = 0.5 + 0.5 * sin(p.y * 0.9 + p.x * 0.25 - t * 0.6);
	return float2(v, 0.0);
}

float2 patWaves(float2 p, float t) {
	float y = p.y + sin(p.x * 1.6 + t) * 0.35 + sin(p.x * 3.1 - t * 1.4) * 0.12;
	float v = 0.5 + 0.5 * sin(y * 3.2 - t * 0.9);
	return float2(smoothstep(0.0, 1.0, v), smoothstep(0.9, 1.0, v) * 0.25);
}

float2 patSolid(float2 p, float t) {
	return float2(0.7 + 0.2 * sin(p.y * 1.5 - t), 0.0);
}

float3 evalPattern(float2 uv, Grp g) {
	float t = time * g.sp;
	float aspect = resolution.x / max(resolution.y, 1.0);
	float2 p = uv * float2(aspect, 1.0) * g.sc;
	int st = (int)(g.st + 0.5);
	float2 r;
	if (st == 0) r = patNeon(p, t);
	else if (st == 1) r = patMatrix(p, t);
	else if (st == 2) r = patFrost(p, t);
	else if (st == 3) r = patLava(p, t);
	else if (st == 4) r = patCyber(uv, p, t);
	else if (st == 5) r = patAurora(p, t);
	else if (st == 6) r = patPlasma(p, t);
	else if (st == 7) r = patGalaxy(p, t);
	else if (st == 8) r = patPulse(p, t);
	else if (st == 9) r = patRipple(p, t);
	else if (st == 10) r = patStripes(p, t);
	else if (st == 11) r = patGradient(p, t);
	else if (st == 12) r = patWaves(p, t);
	else r = patSolid(p, t);
	float3 col = palette(r.x, g) + glowCol(g) * r.y;
	return pow(max(col, 0.0), g.ct) * g.br;
}

float4 main(float4 pos : SV_Position, float2 uv : TEXCOORD0) : SV_TARGET {
	float3 src = Scene.Sample(Linear, uv).rgb;
	if (ui_on > 0.5) {
		float px = uv.x * resolution.x;
		float py = uv.y * resolution.y;
		if (px >= ui_x && px <= ui_x + ui_w && py >= ui_y && py <= ui_y + ui_h) {
			return float4(src, 1.0);
		}
	}
	float3 outc = src;
	float2 texelBase = 1.0 / max(resolution, float2(1.0, 1.0));

	for (int k = 0; k < 3; k++) {
		Grp g = getGrp(k);
		if (g.en > 0.5) {
			float mk = keyAmount(src, k);
			float bl = 0.0;
			if (mk < 0.98 && g.gi > 0.001 && g.gs > 0.01) {
				float2 texel = g.gs * texelBase;
				[unroll]
				for (int i = 0; i < 8; i++) {
					float ang = float(i) * 0.7853982;
					float2 dir = float2(cos(ang), sin(ang));
					bl += keyAmount(Scene.SampleLevel(Linear, uv + dir * texel, 0).rgb, k);
				}
				bl *= 0.125;
			}
			outc = cleanKey(outc, k, saturate(mk));
			if (mk > 0.001) {
				outc = lerp(outc, evalPattern(uv, g), mk);
			}
			float edge = bl * (1.0 - mk) * smoothstep(0.15, 0.75, bl);
			outc += glowCol(g) * edge * (g.gi * 1.1);
		}
	}

	return float4(outc, 1.0);
}
]]

local view = {
    frame = 0, time = 0, dt = 0, fade = 1, angle = 0,
    x = 0, y = 0, z = 0, w = 0, h = 0, f = 0,
}

local camX, camY, camZ = 0, 0, 0
local c00, c01, c02, c10, c11, c12, c20, c21, c22 = 1, 0, 0, 0, 1, 0, 0, 0, 1
local viewW, viewH, viewF = 0, 0, 0

local function updateView(camera)
    local x, y, z, r00, r01, r02, r10, r11, r12, r20, r21, r22 = camera.CFrame:GetComponents()
    local size = camera.ViewportSize
    camX, camY, camZ = x, y, z
    c00, c01, c02, c10, c11, c12, c20, c21, c22 = r00, r01, r02, r10, r11, r12, r20, r21, r22
    viewW, viewH = size.X, size.Y
    viewF = size.Y * 0.5 / tan(rad(camera.FieldOfView) * 0.5)
    view.x, view.y, view.z = x, y, z
    view.w, view.h, view.f = viewW, viewH, viewF
end

local function project(px, py, pz)
    local ox, oy, oz = px - camX, py - camY, pz - camZ
    local depth = -(ox * c02 + oy * c12 + oz * c22)
    if depth < 0.05 then return nil end
    local scale = viewF / depth
    return viewW * 0.5 + (ox * c00 + oy * c10 + oz * c20) * scale,
        viewH * 0.5 - (ox * c01 + oy * c11 + oz * c21) * scale,
        depth
end

local Renderer = {}
Renderer.__index = Renderer

local textX = {
    [0] = Enum.TextXAlignment.Left, [0.5] = Enum.TextXAlignment.Center, [1] = Enum.TextXAlignment.Right,
}
local textY = {
    [0] = Enum.TextYAlignment.Top, [0.5] = Enum.TextYAlignment.Center, [1] = Enum.TextYAlignment.Bottom,
}

local BLACK = Color3.new(0, 0, 0)
local WHITE = Color3.new(1, 1, 1)
local CORNER_SIGNS = { { 0, 0 }, { 1, 0 }, { 0, 1 }, { 1, 1 } }
local ANCHOR_CENTER = v2(0.5, 0.5)
local ANCHOR_ORIGIN = v2(0, 0)
local ANCHOR_BL = v2(0, 1)
local UD_ZERO = UDim2.new()
local UD_BL = fromScale(0, 1)
local UD_FULL = fromScale(1, 1)
local ROUND = UDim.new(1, 0)
local cseq = ColorSequence.new
local cskp = ColorSequenceKeypoint.new

local function addStroke(parent, thickness)
    local stroke = newInstance("UIStroke")
    stroke.Color = BLACK
    stroke.Thickness = thickness or 1
    stroke.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
    stroke.LineJoinMode = Enum.LineJoinMode.Miter
    stroke.Parent = parent
    return stroke
end

local function buildLine(root)
    local frame = newInstance("Frame")
    frame.AnchorPoint = ANCHOR_CENTER
    frame.BorderSizePixel = 0
    frame.ZIndex = 3
    frame.Visible = false
    frame.Parent = root
    local gradient = newInstance("UIGradient")
    gradient.Parent = frame
    return { f = frame, s = addStroke(frame), g = gradient, shown = false }
end

local function buildText(root)
    local label = newInstance("TextLabel")
    label.BackgroundTransparency = 1
    label.BorderSizePixel = 0
    label.AutomaticSize = Enum.AutomaticSize.XY
    label.Size = UD_ZERO
    label.TextColor3 = WHITE
    label.TextStrokeTransparency = 1
    label.ZIndex = 5
    label.Visible = false
    label.Parent = root
    local stroke = newInstance("UIStroke")
    stroke.Color = BLACK
    stroke.Thickness = 1
    stroke.ApplyStrokeMode = Enum.ApplyStrokeMode.Contextual
    stroke.LineJoinMode = Enum.LineJoinMode.Round
    stroke.Parent = label
    local gradient = newInstance("UIGradient")
    gradient.Parent = label
    return { root = label, grad = gradient, stroke = stroke }
end

local BAR_BG = rgb(15, 15, 15)

local function buildBar(root)
    local container = newInstance("Frame")
    container.BackgroundColor3 = BAR_BG
    container.BorderSizePixel = 0
    container.ZIndex = 3
    container.Visible = false
    container.Parent = root
    local stroke = addStroke(container)
    local fill = newInstance("Frame")
    fill.BackgroundColor3 = WHITE
    fill.BorderSizePixel = 0
    fill.ZIndex = 4
    fill.Parent = container
    local gradient = newInstance("UIGradient")
    gradient.Parent = fill
    return { root = container, stroke = stroke, fill = fill, grad = gradient }
end

local function buildFill(root)
    local frame = newInstance("Frame")
    frame.BackgroundColor3 = WHITE
    frame.BorderSizePixel = 0
    frame.ZIndex = 1
    frame.Visible = false
    frame.Parent = root
    local gradient = newInstance("UIGradient")
    gradient.Parent = frame
    return { root = frame, grad = gradient }
end

local GLOW_SLICE = Rect.new(21, 21, 79, 79)

local function buildGlow(root)
    local image = newInstance("ImageLabel")
    image.Image = "rbxassetid://110204605000367"
    image.ScaleType = Enum.ScaleType.Slice
    image.SliceCenter = GLOW_SLICE
    image.BackgroundTransparency = 1
    image.BorderSizePixel = 0
    image.ZIndex = 0
    image.Visible = false
    image.Parent = root
    return { root = image }
end

local function buildDot(root)
    local frame = newInstance("Frame")
    frame.AnchorPoint = ANCHOR_CENTER
    frame.BorderSizePixel = 0
    frame.ZIndex = 6
    frame.Visible = false
    frame.Parent = root
    local corner = newInstance("UICorner")
    corner.CornerRadius = ROUND
    corner.Parent = frame
    local stroke = newInstance("UIStroke")
    stroke.Color = BLACK
    stroke.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
    stroke.Enabled = false
    stroke.Parent = frame
    return { root = frame, stroke = stroke }
end

local ONE_PX = fromOffset(1, 1)

local function createBar(parent, color, anchor, position, zIndex)
    local bar = newInstance("Frame")
    bar.Size = ONE_PX
    bar.Position = position
    bar.AnchorPoint = anchor
    bar.BackgroundColor3 = color
    bar.BorderSizePixel = 0
    bar.ZIndex = zIndex
    bar.Parent = parent
    return bar
end

local function ensureCorner(self)
    if self.cornerBox then return end
    local box = newInstance("Frame")
    box.Name = "CornerBox"
    box.BackgroundTransparency = 1
    box.BorderSizePixel = 0
    box.Visible = false
    box.ZIndex = 2
    box.Parent = self.root
    local bars = {}
    for i = 1, 4 do
        local xs, ys = CORNER_SIGNS[i][1], CORNER_SIGNS[i][2]
        local anchor = v2(xs, ys)
        local position = fromScale(xs, ys)
        bars[i] = {
            outlineH = createBar(box, BLACK, anchor, position, 1),
            outlineV = createBar(box, BLACK, anchor, position, 1),
            colorH = createBar(box, WHITE, anchor, position, 2),
            colorV = createBar(box, WHITE, anchor, position, 2),
            xs = xs, ys = ys,
        }
    end
    self.cornerBox, self.cornerBars = box, bars
end

local FULL_LAYOUT = { { true, true }, { true, false }, { false, true }, { false, false } }

local function ensureFull(self)
    if self.fullBox then return end
    local box = newInstance("Frame")
    box.Name = "FullBox"
    box.BackgroundTransparency = 1
    box.BorderSizePixel = 0
    box.Visible = false
    box.ZIndex = 2
    box.Parent = self.root
    local bars = {}
    for i = 1, 4 do
        bars[i] = {
            outline = createBar(box, BLACK, ANCHOR_ORIGIN, UD_ZERO, 1),
            color = createBar(box, WHITE, ANCHOR_ORIGIN, UD_ZERO, 2),
            isHorizontal = FULL_LAYOUT[i][1], isStart = FULL_LAYOUT[i][2],
        }
    end
    self.fullBox, self.fullBars = box, bars
end

function Renderer.new(parent)
    local root = newInstance("Frame")
    root.Name = "R"
    root.BackgroundTransparency = 1
    root.BorderSizePixel = 0
    root.Size = UD_FULL
    root.Parent = parent
    return setmetatable({
        root = root, lines = {}, keyed = {}, keyList = {},
        nLine = 0, hiLine = 0, frame = 0,
        cornerShown = false, fullShown = false, cornerFrame = -1, fullFrame = -1,
    }, Renderer)
end

function Renderer:Begin()
    self.frame += 1
    self.nLine = 0
end

function Renderer:End()
    local lines = self.lines
    for i = self.nLine + 1, self.hiLine do
        local line = lines[i]
        if line.shown then
            line.f.Visible = false
            line.shown = false
        end
    end
    self.hiLine = self.nLine

    local frame = self.frame
    if self.cornerShown and self.cornerFrame ~= frame then
        self.cornerBox.Visible = false
        self.cornerShown = false
    end
    if self.fullShown and self.fullFrame ~= frame then
        self.fullBox.Visible = false
        self.fullShown = false
    end

    local list = self.keyList
    for i = 1, #list do
        local entry = list[i]
        if entry.touched ~= frame and entry.shown then
            entry.root.Visible = false
            entry.shown = false
        end
    end

    if frame % 600 == 0 then
        local keep = {}
        for i = 1, #list do
            local entry = list[i]
            if frame - entry.touched > 900 then
                self.keyed[entry.key] = nil
                entry.root:Destroy()
            else
                keep[#keep + 1] = entry
            end
        end
        self.keyList = keep
    end
end

function Renderer:Clear()
    self:Begin()
    self:End()
end

function Renderer:Destroy()
    self.root:Destroy()
end

function Renderer:Keyed(key, build)
    local entry = self.keyed[key]
    if not entry then
        entry = build(self.root)
        entry.key = key
        entry.shown = false
        self.keyed[key] = entry
        self.keyList[#self.keyList + 1] = entry
    end
    entry.touched = self.frame
    if not entry.shown then
        entry.root.Visible = true
        entry.shown = true
    end
    return entry
end

function Renderer:Width(key)
    local entry = self.keyed[key]
    if not entry or not entry.shown then return 0 end
    return entry.root.TextBounds.X
end

function Renderer:Corner(x, y, w, h, thick, color, transparency)
    ensureCorner(self)
    local box = self.cornerBox
    self.cornerFrame = self.frame
    if not self.cornerShown then
        box.Visible = true
        self.cornerShown = true
    end
    if self.cx ~= x or self.cy ~= y then
        self.cx, self.cy = x, y
        box.Position = fromOffset(x, y)
    end
    if self.cw ~= w or self.ch ~= h then
        self.cw, self.ch = w, h
        box.Size = fromOffset(w, h)
    end
    local maxAllowed = mmin(64, floor(mmin(w, h) * 0.46))
    local length = clamp(floor(mmin(w, h) * 0.38), 5, mmax(5, maxAllowed))
    if self.cLen == length and self.cThick == thick and self.cColor == color and self.cTr == transparency then return end
    self.cLen, self.cThick, self.cColor, self.cTr = length, thick, color, transparency
    for i = 1, 4 do
        local corner = self.cornerBars[i]
        local sx, sy = corner.xs, corner.ys
        local ox = sx == 0 and -1 or 1
        local oy = sy == 0 and -1 or 1
        local base = fromScale(sx, sy)
        local outlineBase = base + fromOffset(ox, oy)

        corner.colorH.Size = fromOffset(length, thick)
        corner.colorH.Position = base
        corner.colorH.BackgroundColor3 = color
        corner.colorH.BackgroundTransparency = transparency

        corner.outlineH.Size = fromOffset(length + 2, thick + 2)
        corner.outlineH.Position = outlineBase
        corner.outlineH.BackgroundTransparency = transparency

        corner.colorV.Size = fromOffset(thick, length)
        corner.colorV.Position = base
        corner.colorV.BackgroundColor3 = color
        corner.colorV.BackgroundTransparency = transparency

        corner.outlineV.Size = fromOffset(thick + 2, length + 2)
        corner.outlineV.Position = outlineBase
        corner.outlineV.BackgroundTransparency = transparency
    end
end

function Renderer:Full(x, y, w, h, thick, color, transparency)
    ensureFull(self)
    local box = self.fullBox
    self.fullFrame = self.frame
    if not self.fullShown then
        box.Visible = true
        self.fullShown = true
    end
    if self.fx ~= x or self.fy ~= y then
        self.fx, self.fy = x, y
        box.Position = fromOffset(x, y)
    end
    if self.fw == w and self.fh == h and self.fThick == thick and self.fColor == color and self.fTr == transparency then return end
    self.fw, self.fh, self.fThick, self.fColor, self.fTr = w, h, thick, color, transparency
    box.Size = fromOffset(w, h)
    for i = 1, 4 do
        local side = self.fullBars[i]
        if side.isHorizontal then
            side.color.Size = fromOffset(w, thick)
            side.color.Position = fromOffset(0, side.isStart and 0 or (h - thick))
            side.outline.Size = fromOffset(w + 2, thick + 2)
            side.outline.Position = fromOffset(-1, side.isStart and -1 or (h - thick - 1))
        else
            side.color.Size = fromOffset(thick, h)
            side.color.Position = fromOffset(side.isStart and 0 or (w - thick), 0)
            side.outline.Size = fromOffset(thick + 2, h + 2)
            side.outline.Position = fromOffset(side.isStart and -1 or (w - thick - 1), -1)
        end
        side.color.BackgroundColor3 = color
        side.color.BackgroundTransparency = transparency
        side.outline.BackgroundTransparency = transparency
    end
end

function Renderer:Line(ax, ay, bx, by, thickness, color1, color2, transparency, outline)
    local index = self.nLine + 1
    self.nLine = index
    local line = self.lines[index]
    if not line then
        line = buildLine(self.root)
        self.lines[index] = line
    end
    local dx, dy = bx - ax, by - ay
    local length = mmax(sqrt(dx * dx + dy * dy), 1)
    local cx, cy = (ax + bx) * 0.5, (ay + by) * 0.5
    local rotation = deg(atan2(dy, dx))
    local frame = line.f
    if line.cx ~= cx or line.cy ~= cy then
        line.cx, line.cy = cx, cy
        frame.Position = fromOffset(cx, cy)
    end
    if line.len ~= length or line.th ~= thickness then
        line.len, line.th = length, thickness
        frame.Size = fromOffset(length, thickness)
    end
    if line.rot ~= rotation then
        line.rot = rotation
        frame.Rotation = rotation
    end
    if line.c1 ~= color1 or line.c2 ~= color2 then
        line.c1, line.c2 = color1, color2
        if color1 == color2 then
            frame.BackgroundColor3 = color1
            line.g.Enabled = false
        else
            frame.BackgroundColor3 = WHITE
            line.g.Color = cseq(color1, color2)
            line.g.Enabled = true
        end
    end
    if line.tr ~= transparency then
        line.tr = transparency
        frame.BackgroundTransparency = transparency
        line.s.Transparency = transparency
    end
    local wantOutline = outline ~= false
    if line.outlineOn ~= wantOutline then
        line.outlineOn = wantOutline
        line.s.Enabled = wantOutline
    end
    if not line.shown then
        line.shown = true
        frame.Visible = true
    end
end

function Renderer:Text(key, text, x, y, ax, ay, font, size, color1, color2, transparency, animated)
    local entry = self:Keyed(key, buildText)
    local label = entry.root
    if entry.text ~= text then
        entry.text = text
        label.Text = text
    end
    if entry.x ~= x or entry.y ~= y or entry.ax ~= ax or entry.ay ~= ay then
        if entry.ax ~= ax or entry.ay ~= ay then
            label.AnchorPoint = v2(ax, ay)
            label.TextXAlignment = textX[ax] or Enum.TextXAlignment.Center
            label.TextYAlignment = textY[ay] or Enum.TextYAlignment.Center
        end
        entry.x, entry.y, entry.ax, entry.ay = x, y, ax, ay
        label.Position = fromOffset(x, y)
    end
    if entry.font ~= font or entry.size ~= size then
        entry.font, entry.size = font, size
        label.FontFace = font
        label.TextSize = size
    end
    if entry.c1 ~= color1 or entry.c2 ~= color2 then
        entry.c1, entry.c2 = color1, color2
        if color1 == color2 then
            label.TextColor3 = color1
            entry.grad.Enabled = false
        else
            label.TextColor3 = WHITE
            entry.grad.Color = cseq(color1, color2)
            entry.grad.Enabled = true
        end
    end
    if entry.grad.Enabled then
        local rotation = animated and view.angle or 0
        if entry.rot ~= rotation then
            entry.rot = rotation
            entry.grad.Rotation = rotation
        end
    end
    if entry.tr ~= transparency then
        entry.tr = transparency
        label.TextTransparency = transparency
        if entry.stroke then entry.stroke.Transparency = transparency end
    end
end

function Renderer:Bar(key, x, y, w, h, fillRatio, vertical, high, mid, low, transparency, outline)
    local bar = self:Keyed(key, buildBar)
    local root, fill = bar.root, bar.fill
    if bar.x ~= x or bar.y ~= y then
        bar.x, bar.y = x, y
        root.Position = fromOffset(x, y)
    end
    if bar.w ~= w or bar.h ~= h then
        bar.w, bar.h = w, h
        root.Size = fromOffset(w, h)
    end
    fillRatio = clamp(fillRatio, 0, 1)
    if bar.vertical ~= vertical then
        bar.vertical = vertical
        bar.ratio = nil
        if vertical then
            fill.AnchorPoint = ANCHOR_BL
            fill.Position = UD_BL
            bar.grad.Rotation = 90
        else
            fill.AnchorPoint = ANCHOR_ORIGIN
            fill.Position = UD_ZERO
            bar.grad.Rotation = 0
        end
    end
    if bar.ratio ~= fillRatio then
        bar.ratio = fillRatio
        fill.Size = vertical and fromScale(1, fillRatio) or fromScale(fillRatio, 1)
    end
    if bar.high ~= high or bar.mid ~= mid or bar.low ~= low then
        bar.high, bar.mid, bar.low = high, mid, low
        bar.grad.Color = cseq({
            cskp(0, high),
            cskp(0.5, mid),
            cskp(1, low),
        })
    end
    if bar.outline ~= outline then
        bar.outline = outline
        if outline > 0 then
            bar.stroke.Thickness = outline
            bar.stroke.Enabled = true
        else
            bar.stroke.Enabled = false
        end
    end
    if bar.tr ~= transparency then
        bar.tr = transparency
        root.BackgroundTransparency = transparency
        fill.BackgroundTransparency = transparency
        bar.stroke.Transparency = transparency
    end
end

function Renderer:Fill(key, x, y, w, h, color1, color2, rotation, transparency)
    local entry = self:Keyed(key, buildFill)
    local root = entry.root
    if entry.x ~= x or entry.y ~= y then
        entry.x, entry.y = x, y
        root.Position = fromOffset(x, y)
    end
    if entry.w ~= w or entry.h ~= h then
        entry.w, entry.h = w, h
        root.Size = fromOffset(w, h)
    end
    if entry.c1 ~= color1 or entry.c2 ~= color2 then
        entry.c1, entry.c2 = color1, color2
        entry.grad.Color = cseq(color1, color2)
    end
    rotation = rotation or 0
    if entry.rot ~= rotation then
        entry.rot = rotation
        entry.grad.Rotation = rotation
    end
    if entry.tr ~= transparency then
        entry.tr = transparency
        root.BackgroundTransparency = transparency
    end
end

function Renderer:Glow(key, x, y, w, h, color, transparency)
    local entry = self:Keyed(key, buildGlow)
    local root = entry.root
    if entry.x ~= x or entry.y ~= y then
        entry.x, entry.y = x, y
        root.Position = fromOffset(x - 21, y - 21)
    end
    if entry.w ~= w or entry.h ~= h then
        entry.w, entry.h = w, h
        root.Size = fromOffset(w + 42, h + 41)
    end
    if entry.color ~= color then
        entry.color = color
        root.ImageColor3 = color
    end
    if entry.tr ~= transparency then
        entry.tr = transparency
        root.ImageTransparency = transparency
    end
end

function Renderer:Dot(key, x, y, size, color, outlineThickness, transparency)
    local entry = self:Keyed(key, buildDot)
    local root = entry.root
    if entry.x ~= x or entry.y ~= y then
        entry.x, entry.y = x, y
        root.Position = fromOffset(x, y)
    end
    if entry.size ~= size then
        entry.size = size
        root.Size = fromOffset(size, size)
    end
    if entry.color ~= color then
        entry.color = color
        root.BackgroundColor3 = color
    end
    if outlineThickness and outlineThickness > 0 then
        if not entry.strokeOn then
            entry.strokeOn = true
            entry.stroke.Enabled = true
        end
        if entry.outline ~= outlineThickness then
            entry.outline = outlineThickness
            entry.stroke.Thickness = outlineThickness
        end
        if entry.strokeTr ~= transparency then
            entry.strokeTr = transparency
            entry.stroke.Transparency = transparency
        end
    elseif entry.strokeOn then
        entry.strokeOn = false
        entry.stroke.Enabled = false
    end
    if entry.tr ~= transparency then
        entry.tr = transparency
        root.BackgroundTransparency = transparency
    end
end

local state = {
    running = false,
    gui = nil,
    connections = {},
    players = {},
    records = {},
    itemMeta = {},
    itemRenderer = nil,
    viewmodels = {},
    viewmodelAt = -1,
    last = 0,
    hadEntities = false,
    hadItems = false,
    dead = false,
    shader = nil,
    shaderParams = {},
    shaderRetry = 0,
    pushAt = 0,
    useSig = -1,
    teamValue = {},
    teamAt = {},
    use = { [0] = false, [1] = false, [2] = false },
}

local PARAM_NAMES = {}
for k = 0, 2 do
    local prefix = "g" .. k .. "_"
    PARAM_NAMES[k] = {
        c1 = prefix .. "color1", c2 = prefix .. "color2", c3 = prefix .. "color3", cc = prefix .. "colorCount",
        br = prefix .. "brightness", ct = prefix .. "contrast", gi = prefix .. "glowIntensity", gs = prefix .. "glowSpread",
        sp = prefix .. "speed", sc = prefix .. "scale", st = prefix .. "style", en = prefix .. "enabled",
    }
end

local function setShaderParam(name, value)
    local cache = state.shaderParams
    if cache[name] ~= value then
        cache[name] = value
        local shader = state.shader
        if shader then pcall(shader.Set, shader, name, value) end
    end
end

local function getMenuBounds()
    local stardust = envTable.Stardust
    if type(stardust) == "table" and stardust.win and stardust.win.root then
        local root = stardust.win.root
        if root.Visible then
            local position = root.AbsolutePosition
            local size = root.AbsoluteSize
            return position.X, position.Y, size.X, size.Y
        end
    end
    return nil
end

local function pushSettings()
    if not state.shader then return end
    local settings = espModule.Settings
    for k = 0, 2 do
        local group = (k == 0 and settings.Enemy) or (k == 1 and settings.Teammate) or settings.AI
        local chams = group.ChamsSettings
        local design = CHAMS_DESIGNS[chams.Design] or CHAMS_DESIGNS.Neon
        local names = PARAM_NAMES[k]
        setShaderParam(names.c1, chams.Color1)
        setShaderParam(names.c2, chams.Color2)
        setShaderParam(names.c3, chams.Color3)
        setShaderParam(names.cc, clamp(floor((chams.ColorCount or 3) + 0.5), 1, 3))
        setShaderParam(names.br, chams.Brightness)
        setShaderParam(names.ct, chams.Contrast)
        setShaderParam(names.gi, chams.Bloom)
        setShaderParam(names.gs, chams.BloomSpread)
        setShaderParam(names.sp, chams.Speed)
        setShaderParam(names.sc, chams.Scale)
        setShaderParam(names.st, design.Style)
        setShaderParam(names.en, state.use[k] and 1 or 0)
    end
end

local function pushBounds()
    if not state.shader then return end
    local mx, my, mw, mh = getMenuBounds()
    if mx then
        setShaderParam("ui_on", 1)
        setShaderParam("ui_x", mx)
        setShaderParam("ui_y", my)
        setShaderParam("ui_w", mw)
        setShaderParam("ui_h", mh)
    else
        setShaderParam("ui_on", 0)
    end
end

local function ensureShader()
    if state.shader then return end
    if clock() < state.shaderRetry then return end
    if typeof(Drawing) ~= "table" and typeof(Drawing) ~= "userdata" then
        state.shaderRetry = clock() + 3
        return
    end
    local ok, shader = pcall(function()
        return Drawing.new("Shader")
    end)
    if not ok or not shader then
        state.shaderRetry = clock() + 3
        return
    end
    local built, buildError = pcall(function()
        shader.Vertex = SHADER_VERTEX
        shader.Pixel = SHADER_PIXEL
        shader:Create()
    end)
    if not built then
        log("WARN", "shader failed to build: " .. tostring(buildError))
        pcall(function() shader:Remove() end)
        state.shaderRetry = clock() + 3
        return
    end
    state.shader = shader
    state.shaderParams = {}
    pushSettings()
    pushBounds()
end

local function destroyShader()
    if state.shader then
        pcall(function() state.shader:Remove() end)
        state.shader = nil
        state.shaderParams = {}
    end
end

local function restoreTransparency(record)
    if record.origTrans then
        for object, value in pairs(record.origTrans) do
            if object and object.Parent then
                if object:IsA("BasePart") then
                    object.LocalTransparencyModifier = value
                else
                    object.Transparency = value
                end
            end
        end
        record.origTrans = nil
    end
    record.trList = nil
end

local function offGlow(record)
    if record.glowHl and record.ghOn then
        record.glowHl.Enabled = false
        record.ghOn = false
    end
end

local function clearAdornments(record)
    offGlow(record)
    if record.adornments then
        for _, entry in pairs(record.adornments) do
            if entry.fill then entry.fill:Destroy() end
            if entry.glow then
                for _, layer in ipairs(entry.glow) do layer:Destroy() end
            end
        end
        record.adornments = nil
        record.adornChar = nil
    end
    restoreTransparency(record)
end

local function offHighlight(record)
    if record.hl and record.hlOn then
        record.hl.Enabled = false
        record.hlOn = false
    end
end

local function offFill(record)
    if record.fillHl and record.fillOn then
        record.fillHl.Enabled = false
        record.fillOn = false
    end
end

local function hideRecord(record)
    if record.hidden then return end
    record.hidden = true
    if record.renderer then record.renderer:Clear() end
    offHighlight(record)
    offFill(record)
    offGlow(record)
    if record.adornments then
        for _, entry in pairs(record.adornments) do
            if entry.fill then entry.fill.Visible = false end
            if entry.glow then
                for _, layer in ipairs(entry.glow) do layer.Visible = false end
            end
        end
        record.adDirty = true
    end
    restoreTransparency(record)
end

local function dropRecord(entity)
    local record = state.records[entity]
    if not record then return end
    if record.renderer then record.renderer:Destroy() end
    if record.hl then record.hl:Destroy() end
    if record.fillHl then record.fillHl:Destroy() end
    if record.glowHl then record.glowHl:Destroy() end
    clearAdornments(record)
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
        lastName = nil,
        deathTime = 0,
        infoAt = -10,
        raidAt = -10,
        raidSkip = false,
        humAt = -10,
        adDirty = true,
        mVal = -1,
        mStr = "",
        d = {},
        box = { x = 0, y = 0, w = 0, h = 0 },
    }
end

local R15 = { "HumanoidRootPart", "Head", "UpperTorso", "LowerTorso", "LeftUpperLeg", "LeftLowerLeg", "LeftFoot", "RightUpperLeg", "RightLowerLeg", "RightFoot", "LeftUpperArm", "LeftLowerArm", "LeftHand", "RightUpperArm", "RightLowerArm", "RightHand" }
local R6 = { "HumanoidRootPart", "Head", "Torso", "Left Arm", "Right Arm", "Left Leg", "Right Leg" }
local VIEWMODEL_PARTS = { "head", "torso", "arm1", "arm2", "leg1", "leg2", "shoulder1", "shoulder2", "hip1", "hip2" }

local R15_BONES = {
    { "Head", "UpperTorso" }, { "UpperTorso", "LowerTorso" }, { "LowerTorso", "LeftUpperLeg" }, { "LowerTorso", "RightUpperLeg" },
    { "LeftUpperLeg", "LeftLowerLeg" }, { "RightUpperLeg", "RightLowerLeg" }, { "UpperTorso", "LeftUpperArm" }, { "UpperTorso", "RightUpperArm" },
    { "LeftUpperArm", "LeftLowerArm" }, { "RightUpperArm", "RightLowerArm" },
}
local R6_BONES = {
    { "Head", "Torso" }, { "Torso", "Left Leg" }, { "Torso", "Right Leg" }, { "Torso", "Left Arm" }, { "Torso", "Right Arm" },
}

local function collectParts(character, names, out)
    for i = 1, #names do
        local found = character:FindFirstChild(names[i])
        if found then
            if found:IsA("BasePart") and found.Transparency < 0.95 then
                out[#out + 1] = found
            else
                for _, descendant in ipairs(found:GetDescendants()) do
                    if descendant:IsA("BasePart") and descendant.Transparency < 0.95 and descendant.Name ~= "Base" then
                        out[#out + 1] = descendant
                    end
                end
            end
        end
    end
end

local function collectAnyParts(character, out)
    for _, descendant in ipairs(character:GetDescendants()) do
        if descendant:IsA("BasePart") and descendant.Transparency < 0.95 and descendant.Name ~= "Base" and not descendant:FindFirstAncestorOfClass("Accessory") then
            out[#out + 1] = descendant
            if #out >= 40 then break end
        end
    end
end

local function buildBones(record, pairsList)
    if #pairsList == 0 then
        record.boneParts, record.boneIdx = nil, nil
        return
    end
    local parts, indices, map = {}, {}, {}
    for i = 1, #pairsList do
        local a, b = pairsList[i][1], pairsList[i][2]
        if not map[a] then
            parts[#parts + 1] = a
            map[a] = #parts
        end
        if not map[b] then
            parts[#parts + 1] = b
            map[b] = #parts
        end
        indices[#indices + 1] = map[a]
        indices[#indices + 1] = map[b]
    end
    record.boneParts, record.boneIdx = parts, indices
end

local function viewmodelPart(character, name)
    local found = character:FindFirstChild(name)
    if not found then return nil end
    if found:IsA("BasePart") then return found end
    return found:FindFirstChildWhichIsA("BasePart", true)
end

local function bindCharacter(record, character, humanoid, isViewmodel)
    record.character = character
    record.humanoid = humanoid
    record.parts = {}
    record.boneParts, record.boneIdx = nil, nil
    record.isR15 = false
    local bonePairs = {}
    local hitboxHead

    if isViewmodel then
        collectParts(character, VIEWMODEL_PARTS, record.parts)
        if #record.parts == 0 then
            collectAnyParts(character, record.parts)
        end
        local torso = character:FindFirstChild("torso")
        if torso then
            record.root = torso:IsA("BasePart") and torso or torso:FindFirstChildWhichIsA("BasePart", true)
        end
        if not record.root then
            record.root = character:FindFirstChildWhichIsA("BasePart", true)
        end
        local head, torsoPart = viewmodelPart(character, "head"), viewmodelPart(character, "torso")
        if torsoPart then
            local others = { head, viewmodelPart(character, "arm1"), viewmodelPart(character, "arm2"), viewmodelPart(character, "leg1"), viewmodelPart(character, "leg2") }
            for i = 1, 5 do
                if others[i] then bonePairs[#bonePairs + 1] = { torsoPart, others[i] } end
            end
        end
    elseif game.PlaceId == PLACE_BONE_HITBOXES then
        local found = {}
        for i = 1, #HITBOX_HEAD do
            local part = character:FindFirstChild(HITBOX_HEAD[i], true)
            if part and part:IsA("BasePart") then
                found[HITBOX_HEAD[i]] = part
                hitboxHead = hitboxHead or part
                record.parts[#record.parts + 1] = part
            end
        end
        for i = 1, #HITBOX_BODY do
            local part = character:FindFirstChild(HITBOX_BODY[i], true)
            if part and part:IsA("BasePart") then
                found[HITBOX_BODY[i]] = part
                record.parts[#record.parts + 1] = part
            end
        end
        if #record.parts == 0 then
            collectAnyParts(character, record.parts)
        end
        record.root = found["Bip001 Spine1"]
            or hitboxHead
            or character.PrimaryPart
            or character:FindFirstChildWhichIsA("BasePart", true)
        for i = 1, #HITBOX_BONES do
            local pa, pb = found[HITBOX_BONES[i][1]], found[HITBOX_BONES[i][2]]
            if pa and pb then bonePairs[#bonePairs + 1] = { pa, pb } end
        end
    else
        record.isR15 = character:FindFirstChild("UpperTorso") ~= nil
        local names = record.isR15 and R15 or R6
        for i = 1, #names do
            local part = character:FindFirstChild(names[i])
            if part and part:IsA("BasePart") then record.parts[#record.parts + 1] = part end
        end
        if #record.parts == 0 then
            collectAnyParts(character, record.parts)
        end
        record.root = character:FindFirstChild("HumanoidRootPart")
            or character:FindFirstChild("Torso")
            or character:FindFirstChild("UpperTorso")
            or character.PrimaryPart
            or character:FindFirstChildWhichIsA("BasePart", true)
        local list = record.isR15 and R15_BONES or R6_BONES
        for i = 1, #list do
            local a = character:FindFirstChild(list[i][1])
            local b = character:FindFirstChild(list[i][2])
            if a and b and a:IsA("BasePart") and b:IsA("BasePart") then
                bonePairs[#bonePairs + 1] = { a, b }
            end
        end
    end
    buildBones(record, bonePairs)

    record.adParts = {}
    for i = 1, #record.parts do
        local part = record.parts[i]
        if part.Name ~= "HumanoidRootPart" then record.adParts[#record.adParts + 1] = part end
    end

    local head = hitboxHead or character:FindFirstChild("Head") or character:FindFirstChild("head")
    if head then
        record.headPart = head:IsA("BasePart") and head or head:FindFirstChildWhichIsA("BasePart", true)
    else
        record.headPart = nil
    end
    record.scanned = view.time
end

local function playerName(player, nameType)
    if nameType == "Username" then return player.Name end
    if nameType == "Both" then return player.DisplayName .. " (@" .. player.Name .. ")" end
    return player.DisplayName
end

local function currentArmor(character, options)
    if options and type(options.Armor) == "function" then
        local ok, value = pcall(options.Armor, character)
        if ok and type(value) == "number" then return value end
    end
    local armor = character:FindFirstChild("Armor")
    if armor and armor:IsA("NumberValue") and armor.Value > 0 then return armor.Value end
    return 100
end

local function currentTool(character, options)
    if options and type(options.Tool) == "function" then
        local ok, value = pcall(options.Tool, character)
        if ok and value then return tostring(value) end
    end
    local tool = character:FindFirstChildOfClass("Tool")
    return tool and tool.Name or "None"
end

local function updateFlags(record, entity, character, humanoid, config)
    local data = record.d
    local flags = data.flags
    if not flags then
        flags = {}
        data.flags = flags
    else
        tclear(flags)
    end
    if not config.Flags then return end
    local selected = config.SelectedFlags
    if humanoid then
        if tfind(selected, "Walking") and humanoid.MoveDirection.Magnitude > 0 then
            flags[#flags + 1] = "Walking"
        end
        local ok, humanoidState = pcall(humanoid.GetState, humanoid)
        if ok then
            if tfind(selected, "Jumping") and (humanoidState == Enum.HumanoidStateType.Freefall or humanoidState == Enum.HumanoidStateType.Jumping) then
                flags[#flags + 1] = "Jumping"
            end
            if tfind(selected, "Swimming") and humanoidState == Enum.HumanoidStateType.Swimming then
                flags[#flags + 1] = "Swimming"
            end
        end
    end
    for name, custom in pairs(espModule.CustomFlags) do
        if tfind(selected, name) then
            local ok, result = pcall(custom.Func, entity, character, humanoid)
            if ok and result then flags[#flags + 1] = name end
        end
    end
end

local SX = { -1, 1, -1, 1, -1, 1, -1, 1 }
local SY = { -1, -1, 1, 1, -1, -1, 1, 1 }
local SZ = { -1, -1, -1, -1, 1, 1, 1, 1 }
local EDGES = { { 1, 2 }, { 2, 4 }, { 4, 3 }, { 3, 1 }, { 5, 6 }, { 6, 8 }, { 8, 7 }, { 7, 5 }, { 1, 5 }, { 2, 6 }, { 3, 7 }, { 4, 8 } }
local BX, BY, BOK = {}, {}, {}
local BPX, BPY, BPOK = {}, {}, {}
local FLAG_KEYS = {}

local function dynamicBounds(parts)
    local x1, y1, x2, y2 = huge, huge, -huge, -huge
    local any = false
    local halfW, halfH, focal = viewW * 0.5, viewH * 0.5, viewF
    for i = 1, #parts do
        local part = parts[i]
        if part.Parent then
            local px, py, pz, r00, r01, r02, r10, r11, r12, r20, r21, r22 = part.CFrame:GetComponents()
            local size = part.Size
            local hx, hy, hz = size.X * 0.5, size.Y * 0.5, size.Z * 0.5
            local ox, oy, oz = px - camX, py - camY, pz - camZ
            local cx = ox * c00 + oy * c10 + oz * c20
            local cy = ox * c01 + oy * c11 + oz * c21
            local cd = -(ox * c02 + oy * c12 + oz * c22)

            local ax1 = (r00 * c00 + r10 * c10 + r20 * c20) * hx
            local ay1 = (r00 * c01 + r10 * c11 + r20 * c21) * hx
            local ad1 = -(r00 * c02 + r10 * c12 + r20 * c22) * hx
            local ax2 = (r01 * c00 + r11 * c10 + r21 * c20) * hy
            local ay2 = (r01 * c01 + r11 * c11 + r21 * c21) * hy
            local ad2 = -(r01 * c02 + r11 * c12 + r21 * c22) * hy
            local ax3 = (r02 * c00 + r12 * c10 + r22 * c20) * hz
            local ay3 = (r02 * c01 + r12 * c11 + r22 * c21) * hz
            local ad3 = -(r02 * c02 + r12 * c12 + r22 * c22) * hz

            for s = 1, 8 do
                local s1, s2, s3 = SX[s], SY[s], SZ[s]
                local depth = cd + s1 * ad1 + s2 * ad2 + s3 * ad3
                if depth >= 0.05 then
                    local scale = focal / depth
                    local sx = halfW + (cx + s1 * ax1 + s2 * ax2 + s3 * ax3) * scale
                    local sy = halfH - (cy + s1 * ay1 + s2 * ay2 + s3 * ay3) * scale
                    any = true
                    if sx < x1 then x1 = sx end
                    if sy < y1 then y1 = sy end
                    if sx > x2 then x2 = sx end
                    if sy > y2 then y2 = sy end
                end
            end
        end
    end
    if not any then return nil end
    return x1, y1, x2, y2
end

local function staticBounds(record, parts)
    local root = record.root
    if not root or not root.Parent then return nil end
    local minY, maxY = huge, -huge
    for i = 1, #parts do
        local part = parts[i]
        if part.Parent then
            local _, py, _, _, _, _, r10, r11, r12 = part.CFrame:GetComponents()
            local size = part.Size
            local extent = abs(r10) * size.X * 0.5 + abs(r11) * size.Y * 0.5 + abs(r12) * size.Z * 0.5
            if py - extent < minY then minY = py - extent end
            if py + extent > maxY then maxY = py + extent end
        end
    end
    if minY == huge then return nil end
    local rootPosition = root.Position
    local tx, ty = project(rootPosition.X, maxY, rootPosition.Z)
    local bx, by = project(rootPosition.X, minY, rootPosition.Z)
    if not tx or not bx then return nil end
    local height = by - ty
    if height < 2 then return nil end
    local width = height * 0.55
    local centerX = (tx + bx) * 0.5
    return centerX - width * 0.5, ty, centerX + width * 0.5, by
end

local function box3D(record, now)
    local character, root = record.character, record.root
    if not character or not root or not root.Parent then return false end
    if not record.bbOff or record.bbChar ~= character or now - record.bbAt > 1 then
        local ok, cframe, size = pcall(function() return character:GetBoundingBox() end)
        if not ok or not cframe then return false end
        record.bbSize = size
        record.bbOff = root.CFrame:ToObjectSpace(cframe)
        record.bbAt = now
        record.bbChar = character
    end
    local cframe = root.CFrame * record.bbOff
    local size = record.bbSize
    local hx, hy, hz = size.X * 0.5, size.Y * 0.5, size.Z * 0.5
    local ox, oy, oz, r00, r01, r02, r10, r11, r12, r20, r21, r22 = cframe:GetComponents()
    for s = 1, 8 do
        local lx, ly, lz = hx * SX[s], hy * SY[s], hz * SZ[s]
        local sx, sy = project(
            ox + r00 * lx + r01 * ly + r02 * lz,
            oy + r10 * lx + r11 * ly + r12 * lz,
            oz + r20 * lx + r21 * ly + r22 * lz
        )
        if sx then
            BX[s], BY[s], BOK[s] = sx, sy, true
        else
            BOK[s] = false
        end
    end
    return true
end

local GLOW_LAYERS = 4
local ROT_X = CFrame.Angles(rad(90), 0, 0)

local function makeAdornEntry(part)
    local lowerName = part.Name:lower()
    local isHead = lowerName == "head" or (part.Parent and part.Parent.Name:lower() == "head")
    local className = isHead and "CylinderHandleAdornment" or "BoxHandleAdornment"

    local glow = {}
    for i = 1, GLOW_LAYERS do
        local layer = newInstance(className)
        layer.Adornee = part
        layer.AlwaysOnTop = true
        layer.ZIndex = GLOW_LAYERS - i + 1
        if isHead then layer.CFrame = ROT_X end
        layer.Parent = state.gui
        glow[i] = layer
    end

    local fill = newInstance(className)
    fill.Adornee = part
    fill.AlwaysOnTop = true
    fill.ZIndex = GLOW_LAYERS + 1
    if isHead then fill.CFrame = ROT_X end
    fill.Parent = state.gui

    return { fill = fill, glow = glow, isHead = isHead, sz = nil, seen = 0 }
end

local function updateAdornEntry(entry, part, color1, color2, adornTransparency, glowOpacity, transparency)
    local fill = entry.fill
    local size = part.Size
    entry.sz = size
    local visibility = 1 - transparency
    if entry.isHead then
        local radius = mmax(size.X, size.Z) * 0.52
        local height = size.Y * 1.05
        fill.Radius = radius
        fill.InnerRadius = 0
        fill.Height = height
        for i = 1, GLOW_LAYERS do
            local layer = entry.glow[i]
            local pad = i * 0.055
            local layerScale = (GLOW_LAYERS - i + 1) / GLOW_LAYERS
            layer.Radius = radius + pad
            layer.InnerRadius = 0
            layer.Height = height + pad * 2
            layer.Color3 = color2
            layer.Transparency = 1 - (glowOpacity * layerScale * visibility)
            layer.Visible = true
        end
    else
        fill.Size = size
        for i = 1, GLOW_LAYERS do
            local layer = entry.glow[i]
            local pad = i * 0.11
            local layerScale = (GLOW_LAYERS - i + 1) / GLOW_LAYERS
            layer.Size = size + v3(pad, pad, pad)
            layer.Color3 = color2
            layer.Transparency = 1 - (glowOpacity * layerScale * visibility)
            layer.Visible = true
        end
    end
    fill.Color3 = color1
    fill.Transparency = adornTransparency
    fill.Visible = true
end

local function drawAdornments(record, config, transparency)
    local chams = config.ChamsSettings
    local color1, color2 = chams.Color1, chams.Color2
    local fillOpacity = 1 - (config.AdornmentTransparency or 0.55)
    local glowOpacity = 1 - (config.AdornmentGlowTransparency or 0.78)
    local adornTransparency = 1 - (fillOpacity * (1 - transparency))

    if record.adornChar ~= record.character or not record.adornments then
        clearAdornments(record)
        record.adornChar = record.character
        record.adornments = {}
        record.adDirty = true
        record.adScan = nil
    end

    local dirty = record.adDirty or record.adC1 ~= color1 or record.adC2 ~= color2 or record.adFill ~= adornTransparency or record.adGlow ~= glowOpacity or record.adFade ~= transparency
    local scanChanged = record.adScan ~= record.scanned
    local stamp = record.adStamp or 0
    if scanChanged then
        stamp += 1
        record.adStamp = stamp
        record.adScan = record.scanned
    end

    local adornments = record.adornments
    local parts = record.adParts
    if parts then
        for i = 1, #parts do
            local part = parts[i]
            if part.Parent then
                local entry = adornments[part]
                if not entry then
                    entry = makeAdornEntry(part)
                    adornments[part] = entry
                end
                entry.seen = stamp
                if dirty or entry.sz ~= part.Size then
                    updateAdornEntry(entry, part, color1, color2, adornTransparency, glowOpacity, transparency)
                end
            end
        end
    end

    if scanChanged then
        for part, entry in pairs(adornments) do
            if entry.seen ~= stamp then
                entry.fill:Destroy()
                for _, layer in ipairs(entry.glow) do layer:Destroy() end
                adornments[part] = nil
            end
        end
    end

    record.adDirty = false
    record.adC1, record.adC2, record.adFill, record.adGlow, record.adFade = color1, color2, adornTransparency, glowOpacity, transparency
end

local function drawShaderHighlight(record, config)
    local keyColor = KEY_COLORS[config.ChamsKey or 0]
    local highlight = record.hl
    if not highlight then
        highlight = newInstance("Highlight")
        highlight.DepthMode = Enum.HighlightDepthMode.AlwaysOnTop
        highlight.FillTransparency = 0
        highlight.OutlineTransparency = 1
        highlight.Parent = state.gui
        record.hl = highlight
        record.hlKey = nil
    end
    if record.hlKey ~= keyColor then
        record.hlKey = keyColor
        highlight.FillColor = keyColor
        highlight.OutlineColor = keyColor
    end
    if highlight.Adornee ~= record.character then highlight.Adornee = record.character end
    if not record.hlOn then
        highlight.Enabled = true
        record.hlOn = true
    end
end

local function drawFillHighlight(record, config, transparency)
    local highlight = record.fillHl
    if not highlight then
        highlight = newInstance("Highlight")
        highlight.DepthMode = Enum.HighlightDepthMode.AlwaysOnTop
        highlight.OutlineTransparency = 1
        highlight.Parent = state.gui
        record.fillHl = highlight
        record.fhFill, record.fhLine, record.fhTr = nil, nil, nil
    end
    if highlight.Adornee ~= record.character then highlight.Adornee = record.character end
    if record.fhFill ~= config.BoxFillColor1 then
        record.fhFill = config.BoxFillColor1
        highlight.FillColor = record.fhFill
    end
    if record.fhLine ~= config.LineColor then
        record.fhLine = config.LineColor
        highlight.OutlineColor = record.fhLine
    end
    local fillTransparency = 1 - ((1 - config.BoxFillTransparency) * (1 - transparency))
    if record.fhTr ~= fillTransparency then
        record.fhTr = fillTransparency
        highlight.FillTransparency = fillTransparency
    end
    if not record.fillOn then
        highlight.Enabled = true
        record.fillOn = true
    end
end

local LAYOUT_OPTIONS = { size = 12, flagCount = 0, health = false, armor = false, ratio = 1 }

local function render(record, config, distance)
    local parts = record.parts
    if not parts or #parts == 0 then
        hideRecord(record)
        return
    end

    local settings = espModule.Settings

    local sx1, sy1, sx2, sy2
    if settings.BoxMode == "Static" then
        sx1, sy1, sx2, sy2 = staticBounds(record, parts)
    else
        sx1, sy1, sx2, sy2 = dynamicBounds(parts)
    end
    if not sx1 then
        hideRecord(record)
        return
    end

    local pad = 2
    local x = floor(sx1 - pad + 0.5)
    local y = floor(sy1 - pad + 0.5)
    local w = mmax(floor(sx2 - sx1 + pad * 2 + 0.5), 8)
    local h = mmax(floor(sy2 - sy1 + pad * 2 + 0.5), 8)

    local box = record.box
    local smoothing = settings.BoxSmoothing or 0
    if box.w == 0 or smoothing <= 0 or record.hidden then
        box.x, box.y, box.w, box.h = x, y, w, h
    else
        local k = 1 - clamp(smoothing, 0, 0.95)
        box.x = box.x + (x - box.x) * k
        box.y = box.y + (y - box.y) * k
        box.w = box.w + (w - box.w) * k
        box.h = box.h + (h - box.h) * k
    end
    x, y, w, h = floor(box.x + 0.5), floor(box.y + 0.5), floor(box.w + 0.5), floor(box.h + 0.5)

    record.hidden = false
    record.seen = view.time
    local transparency = 1 - view.fade
    if record.deathTime > 0 then
        local age = view.time - record.deathTime
        if age > 1.2 then
            hideRecord(record)
            return
        end
        transparency = mmin(transparency, age / 1.2)
    end

    local renderer = record.renderer
    renderer:Begin()

    local textFont = getFont(settings.TextFont)
    local flagsFont = getFont(settings.FlagsFont)
    local healthFont = getFont(settings.HealthFont)
    local meters = floor(distance + 0.5)
    if record.mVal ~= meters then
        record.mVal = meters
        record.mStr = meters .. "st"
    end
    local data = record.d
    local chamsOn = config.Chams and state.shader ~= nil
    local chamsType = config.ChamsType or "Shader"
    local gradientAnimated = settings.TextGradientAnimated
    local textSize = config.TextSize

    if config.BoxFill and config.BoxEnabled then
        if config.BoxType == "3D" then
            if chamsOn and chamsType == "Shader" then
                offFill(record)
            else
                drawFillHighlight(record, config, transparency)
            end
        else
            offFill(record)
            local angle = config.BoxFillRotation or 0
            if config.BoxFillSpeed and config.BoxFillSpeed ~= 0 then
                angle = (view.angle * (config.BoxFillSpeed / 100) + angle) % 360
            end
            renderer:Fill("boxfill", x, y, w, h, config.BoxFillColor1, config.BoxFillColor2, angle, 1 - ((1 - config.BoxFillTransparency) * (1 - transparency)))
        end
    else
        offFill(record)
    end

    if config.Chams then
        if chamsType == "Adornment" then
            offHighlight(record)
            drawAdornments(record, config, transparency)
        elseif chamsType == "Shader" and state.shader then
            clearAdornments(record)
            drawShaderHighlight(record, config)
        else
            clearAdornments(record)
            offHighlight(record)
        end
    else
        clearAdornments(record)
        offHighlight(record)
    end

    if config.BoxEnabled then
        if config.BoxGlow then
            renderer:Glow("boxglow", x, y, w, h, config.LineColor, 1 - (0.65 * (1 - transparency)))
        end

        local thick = mmax(1, config.Thickness or 1)
        if config.BoxType == "Full" then
            renderer:Full(x, y, w, h, thick, config.LineColor, transparency)
        elseif config.BoxType == "3D" then
            if box3D(record, view.time) then
                local lineColor = config.LineColor
                for i = 1, 12 do
                    local edge = EDGES[i]
                    local a, b = edge[1], edge[2]
                    if BOK[a] and BOK[b] then
                        renderer:Line(BX[a], BY[a], BX[b], BY[b], thick, lineColor, lineColor, transparency)
                    end
                end
            end
        else
            renderer:Corner(x, y, w, h, thick, config.LineColor, transparency)
        end
    end

    if config.HeadDot then
        local headPart = record.headPart
        if headPart and headPart.Parent then
            local position = headPart.Position
            local hx, hy = project(position.X, position.Y, position.Z)
            if hx then
                renderer:Dot("headdot", hx, hy, config.HeadDotSize, config.HeadDotColor, config.HeadDotOutlineThickness, transparency)
            end
        end
    end

    local options = LAYOUT_OPTIONS
    options.size = textSize
    options.flagCount = (config.Flags and data.flags) and #data.flags or 0
    options.health = config.HealthBar and data.health ~= nil
    options.armor = config.ArmorBar and data.armor ~= nil
    options.ratio = data.health or 1
    local layout = espModule.Layout(config, x, y, w, h, options)

    if layout.health then
        local slot = layout.health
        local outline = mmax(0, floor(config.HealthBarOutline or 1))
        renderer:Bar("health", slot.x, slot.y, slot.w, slot.h, data.health, slot.vertical, config.HealthHigh, config.HealthMid, config.HealthLow, transparency, outline)
        if layout.healthText then
            local textSlot = layout.healthText
            local healthColor = espModule.HealthColor(data.health, config.HealthHigh, config.HealthMid, config.HealthLow)
            renderer:Text("hp", tostring(data.healthValue or 0), textSlot.x, textSlot.y, textSlot.ax, textSlot.ay, healthFont, textSize, healthColor, healthColor, transparency, false)
        end
    end

    if layout.armor then
        local slot = layout.armor
        local outline = mmax(0, floor(config.ArmorBarOutline or 1))
        local ratio = clamp(data.armor / 100, 0, 1)
        renderer:Bar("armor", slot.x, slot.y, slot.w, slot.h, ratio, slot.vertical, config.ArmorHigh, config.ArmorMid, config.ArmorLow, transparency, outline)
    end

    if layout.name and data.name then
        local slot = layout.name
        if config.Distance and config.Names and config.DistancePos == "Name" then
            local nameWidth = renderer:Width("name")
            local distWidth = renderer:Width("dist")
            local gap = 4
            local nameX, distX, nameAnchor, distAnchor
            if slot.ax == 0.5 then
                nameX = slot.x - (distWidth + gap) * 0.5
                distX = nameX + nameWidth * 0.5 + gap
                nameAnchor, distAnchor = 0.5, 0
            elseif slot.ax == 0 then
                nameX = slot.x
                distX = slot.x + nameWidth + gap
                nameAnchor, distAnchor = 0, 0
            else
                nameX = slot.x - distWidth - gap
                distX = slot.x
                nameAnchor, distAnchor = 1, 1
            end
            renderer:Text("name", data.name, nameX, slot.y, nameAnchor, slot.ay, textFont, textSize, config.NameColor, config.NameColor2, transparency, gradientAnimated)
            renderer:Text("dist", record.mStr, distX, slot.y, distAnchor, slot.ay, flagsFont, textSize, config.DistanceColor, config.DistanceColor2, transparency, gradientAnimated)
        else
            renderer:Text("name", data.name, slot.x, slot.y, slot.ax, slot.ay, textFont, textSize, config.NameColor, config.NameColor2, transparency, gradientAnimated)
        end
    end

    if layout.distance then
        local slot = layout.distance
        renderer:Text("dist", record.mStr, slot.x, slot.y, slot.ax, slot.ay, flagsFont, textSize, config.DistanceColor, config.DistanceColor2, transparency, gradientAnimated)
    end

    if layout.tool and data.tool then
        local slot = layout.tool
        renderer:Text("tool", data.tool, slot.x, slot.y, slot.ax, slot.ay, textFont, textSize, config.ToolColor, config.ToolColor2, transparency, gradientAnimated)
    end

    local flagLines = layout.flagLines
    for i = 1, #flagLines do
        local slot = flagLines[i]
        local flagKey = FLAG_KEYS[i]
        if not flagKey then
            flagKey = "flag" .. i
            FLAG_KEYS[i] = flagKey
        end
        renderer:Text(flagKey, data.flags[i], slot.x, slot.y, slot.ax, slot.ay, flagsFont, textSize, config.FlagColor1, config.FlagColor2, transparency, gradientAnimated)
    end

    if config.Tracers then
        local fromX, fromY
        local origin = config.TracerOrigin
        if origin == "Bottom" then
            fromX, fromY = viewW * 0.5, viewH
        elseif origin == "Top" then
            fromX, fromY = viewW * 0.5, 0
        elseif origin == "Mouse" then
            local mouse = UserInputService:GetMouseLocation()
            fromX, fromY = mouse.X, mouse.Y
        else
            fromX, fromY = viewW * 0.5, viewH * 0.5
        end
        renderer:Line(fromX, fromY, x + w * 0.5, y + h, config.TracerThickness or 1, config.TracerColor, config.TracerColor, transparency)
    end

    if config.Skeleton and record.boneParts and distance <= (config.SkeletonMaxDistance or 400) and h >= 24 then
        local boneParts, boneIndices = record.boneParts, record.boneIdx
        for i = 1, #boneParts do
            local part = boneParts[i]
            if part.Parent then
                local position = part.Position
                local sx, sy = project(position.X, position.Y, position.Z)
                if sx then
                    BPX[i], BPY[i], BPOK[i] = sx, sy, true
                else
                    BPOK[i] = false
                end
            else
                BPOK[i] = false
            end
        end
        local thickness = config.SkeletonThickness or 1
        local outlined = h >= 70
        local color1, color2 = config.SkeletonColor, config.SkeletonColor2
        for i = 1, #boneIndices, 2 do
            local a, b = boneIndices[i], boneIndices[i + 1]
            if BPOK[a] and BPOK[b] then
                renderer:Line(BPX[a], BPY[a], BPX[b], BPY[b], thickness, color1, color2, transparency, outlined)
            end
        end
    end

    renderer:End()
end

local function processEntity(entity, isPlayer, options, ownerKey)
    local settings = espModule.Settings
    local now = view.time
    local record = state.records[entity]

    local character
    if isPlayer then
        character = entity.Character
        if game.PlaceId == PLACE_BONE_HITBOXES then
            local remote = workspace:FindFirstChild("RemotePlayers")
            local model = remote and (remote:FindFirstChild(entity.DisplayName) or remote:FindFirstChild(entity.Name))
            if model then character = model end
        end
    else
        character = entity
    end
    if not character or not character:IsA("Model") then
        if record then hideRecord(record) end
        return
    end

    local config
    if isPlayer then
        local isTeam = state.teamValue[entity]
        local checkedAt = state.teamAt[entity]
        if checkedAt == nil or now - checkedAt > 0.5 then
            isTeam = espModule.IsTeam(entity) and true or false
            state.teamValue[entity] = isTeam
            state.teamAt[entity] = now
        end
        config = isTeam and settings.Teammate or settings.Enemy
    else
        config = settings.AI
    end
    if options and options.UseEnemy == true then config = settings.Enemy end
    if options and options.UseTeammate == true then config = settings.Teammate end
    if not config.Enabled then
        if record then hideRecord(record) end
        return
    end

    if not record then
        record = newRecord(entity)
        if ownerKey then record.owner = ownerKey end
        state.records[entity] = record
    end
    record.touched = view.frame

    if isPlayer then
        if now - record.raidAt > 1 then
            record.raidAt = now
            local inRaid = entity:FindFirstChild("InRaid")
            record.raidSkip = inRaid ~= nil and inRaid:IsA("BoolValue") and not inRaid.Value
        end
        if record.raidSkip then
            hideRecord(record)
            return
        end
    end

    local humanoid = record.humanoid
    if record.character ~= character then
        humanoid = character:FindFirstChildOfClass("Humanoid")
        record.humAt = now
        bindCharacter(record, character, humanoid, false)
    elseif now - record.scanned > 1.5 then
        humanoid = character:FindFirstChildOfClass("Humanoid")
        record.humAt = now
        bindCharacter(record, character, humanoid, false)
    elseif (not humanoid or humanoid.Parent ~= character) and now - record.humAt > 0.5 then
        humanoid = character:FindFirstChildOfClass("Humanoid")
        record.humAt = now
        record.humanoid = humanoid
    end

    if humanoid and humanoid.Health <= 0 then
        if record.deathTime == 0 then
            record.deathTime = now
        end
        if now - record.deathTime > 1.2 then
            hideRecord(record)
            return
        end
    else
        record.deathTime = 0
    end

    if options and type(options.Alive) == "function" then
        local ok, alive = pcall(options.Alive, character)
        if ok and not alive then
            hideRecord(record)
            return
        end
    end

    local root = record.root
    if not root then
        hideRecord(record)
        return
    end

    local rootPosition = root.Position
    local dx, dy, dz = rootPosition.X - camX, rootPosition.Y - camY, rootPosition.Z - camZ
    local distance = sqrt(dx * dx + dy * dy + dz * dz)
    if distance > settings.MaxDistance or -(dx * c02 + dy * c12 + dz * c22) < 0.05 then
        hideRecord(record)
        return
    end

    local data = record.d
    if humanoid then
        data.health = clamp(humanoid.Health / mmax(humanoid.MaxHealth, 1), 0, 1)
        data.healthValue = floor(humanoid.Health + 0.5)
    elseif options and type(options.Health) == "function" then
        local ok, health, maxHealth = pcall(options.Health, character)
        if ok and type(health) == "number" then
            data.health = clamp(health / mmax(maxHealth or 100, 1), 0, 1)
            data.healthValue = floor(health + 0.5)
        else
            data.health = nil
        end
    else
        data.health = nil
    end

    if now - record.infoAt > 0.2 then
        record.infoAt = now
        data.armor = config.ArmorBar and currentArmor(character, options) or nil
        data.tool = config.Tool and currentTool(character, options) or nil
        data.name = nil
        if config.Names then
            if options and options.Name ~= nil then
                local value = options.Name
                if type(value) == "function" then
                    local ok, result = pcall(value, character)
                    value = ok and result or character.Name
                end
                data.name = tostring(value)
            elseif isPlayer then
                data.name = playerName(entity, config.NameType)
            else
                data.name = character.Name
            end
        end
        updateFlags(record, entity, character, humanoid, config)
    end

    render(record, config, distance)
end

local function resolveOwner(record, position)
    local now = view.time
    if record.lastPos and (position - record.lastPos).Magnitude > 15 then
        record.owner, record.verdict, record.verdictAt = nil, nil, 0
    end
    record.lastPos = position

    local owner = record.owner
    if owner and owner.Parent then
        local character = owner.Character
        local root = character and character:FindFirstChild("HumanoidRootPart")
        if root and (root.Position - position).Magnitude < 12 then return owner end
    end
    if now - record.searchAt < 0.2 then return nil end
    record.searchAt = now

    local best, bestDistance = nil, 10
    for _, player in ipairs(state.players) do
        local character = player.Character
        local root = character and character:FindFirstChild("HumanoidRootPart")
        if root then
            local gap = (root.Position - position).Magnitude
            if gap < bestDistance then
                bestDistance, best = gap, player
            end
        end
    end
    record.owner = best
    return best
end

local function viewmodelIsTeam(record, owner)
    local now = view.time
    if owner then
        local mine, theirs = getTeamValue(LocalPlayer), getTeamValue(owner)
        if mine ~= nil and theirs ~= nil then
            record.verdict = theirs == mine and "team" or "enemy"
            record.verdictAt = now
            return theirs == mine
        end
    end
    if record.verdict and now - record.verdictAt < 2.5 then
        return record.verdict == "team"
    end
    return false
end

local function viewmodelWeapon(viewmodel)
    local fallback
    for _, child in ipairs(viewmodel:GetChildren()) do
        if child:IsA("Model") then
            if child:FindFirstChild("Gun") or child:FindFirstChild("StateObject") then return child.Name end
            fallback = fallback or child.Name
        end
    end
    return fallback
end

local function processViewmodel(viewmodel)
    local settings = espModule.Settings
    local now = view.time
    local record = state.records[viewmodel]
    if record then record.touched = view.frame end

    if not (settings.Enemy.Enabled or settings.Teammate.Enabled) then
        if record then hideRecord(record) end
        return
    end

    if not record then
        record = newRecord(viewmodel)
        record.born = now
        record.touched = view.frame
        state.records[viewmodel] = record
    end

    if record.character ~= viewmodel or not record.root or not record.root.Parent then
        bindCharacter(record, viewmodel, nil, true)
    elseif now - record.scanned > 1.5 then
        bindCharacter(record, record.character, record.humanoid, true)
    end

    local root = record.root
    if not root or now - record.born < 0.05 then
        hideRecord(record)
        return
    end

    local targetPosition = root.Position
    local owner = resolveOwner(record, targetPosition)

    if owner then
        local ownerCharacter = owner.Character
        local ownerHumanoid = ownerCharacter and ownerCharacter:FindFirstChildOfClass("Humanoid")
        if ownerHumanoid and ownerHumanoid.Health <= 0 then
            if record.deathTime == 0 then
                record.deathTime = now
            end
            if now - record.deathTime > 1.2 then
                hideRecord(record)
                return
            end
        else
            record.deathTime = 0
        end
    end

    local isTeam = viewmodelIsTeam(record, owner)
    local config = isTeam and settings.Teammate or settings.Enemy
    if not config.Enabled then
        hideRecord(record)
        return
    end

    local dx, dy, dz = targetPosition.X - camX, targetPosition.Y - camY, targetPosition.Z - camZ
    local distance = sqrt(dx * dx + dy * dy + dz * dz)
    if distance <= 1 or distance > settings.MaxDistance or -(dx * c02 + dy * c12 + dz * c22) < 0.05 then
        hideRecord(record)
        return
    end

    local ownerCharacter = owner and owner.Character
    if record.ownerChar ~= ownerCharacter then
        record.ownerChar = ownerCharacter
        record.ownerHum = ownerCharacter and ownerCharacter:FindFirstChildOfClass("Humanoid")
    end
    local ownerHumanoid = record.ownerHum

    local data = record.d
    if ownerHumanoid and ownerHumanoid.Health > 0 then
        data.health = clamp(ownerHumanoid.Health / mmax(ownerHumanoid.MaxHealth, 1), 0, 1)
        data.healthValue = floor(ownerHumanoid.Health + 0.5)
    else
        data.health = nil
        data.healthValue = nil
    end

    if now - record.infoAt > 0.2 then
        record.infoAt = now
        data.armor = (config.ArmorBar and ownerCharacter) and currentArmor(ownerCharacter) or nil
        data.tool = config.Tool and (viewmodelWeapon(viewmodel) or "None") or nil
        data.name = nil
        if config.Names then
            if owner then
                data.name = playerName(owner, config.NameType)
                record.lastName = data.name
            elseif record.lastName then
                data.name = record.lastName
            else
                data.name = "Player"
            end
        end
        updateFlags(record, owner or viewmodel, ownerCharacter or viewmodel, ownerHumanoid, config)
    end

    render(record, config, distance)
end

local EMPTY = {}

local function resolveList(entry)
    local source = entry.Source
    local kind = typeof(source)
    local function children(instance)
        if entry.Cache and entry.CacheInst == instance and view.time - entry.CacheAt < 0.5 then return entry.Cache end
        entry.Cache = instance:GetChildren()
        entry.CacheInst = instance
        entry.CacheAt = view.time
        return entry.Cache
    end
    if kind == "function" then
        local ok, result = pcall(source)
        if not ok then return EMPTY end
        if typeof(result) == "Instance" then return children(result) end
        if type(result) == "table" then return result end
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
    for entity, record in pairs(state.records) do
        if record.owner == name then dropRecord(entity) end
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

local function setChamHighlight(meta, key, adornee)
    local highlight = meta[key]
    if not highlight then
        highlight = newInstance("Highlight")
        highlight.DepthMode = Enum.HighlightDepthMode.AlwaysOnTop
        highlight.FillColor = KEY_COLORS[2]
        highlight.FillTransparency = 0
        highlight.OutlineColor = KEY_COLORS[2]
        highlight.OutlineTransparency = 1
        highlight.Parent = state.gui
        meta[key] = highlight
    end
    if highlight.Adornee ~= adornee then
        highlight.Adornee = adornee
    end
    if not highlight.Enabled then highlight.Enabled = true end
end

local function clearHighlight(meta, key)
    local highlight = meta[key]
    if highlight and highlight.Enabled then highlight.Enabled = false end
end

local function drawItem(item, name, entry, itemConfig, config, limit)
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

    local position = meta.pos
    if not position then
        clearHighlight(meta, "hl")
        return
    end

    local dx, dy, dz = position.X - camX, position.Y - camY, position.Z - camZ
    local distance = sqrt(dx * dx + dy * dy + dz * dz)
    local sx, sy
    if distance <= limit then sx, sy = project(position.X, position.Y, position.Z) end
    if not sx then
        clearHighlight(meta, "hl")
        return
    end

    local settings = espModule.Settings
    local renderer = state.itemRenderer
    local color = itemConfig.Color
    local transparency = 1 - view.fade
    local size = config.TextSize
    local meters = floor(distance + 0.5)

    if config.ShowNames or config.ShowDistance then
        if config.ShowNames and now - meta.labelAt > 1 then
            meta.labelAt = now
            local label = item.Name
            local custom = entry.Options.Label
            if type(custom) == "function" then
                local ok, result = pcall(custom, item)
                if ok and result then label = tostring(result) end
            elseif custom ~= nil then
                label = tostring(custom)
            end
            meta.label = label
            meta.text = nil
        end
        if meta.text == nil or meta.meters ~= meters or meta.showNames ~= config.ShowNames or meta.showDistance ~= config.ShowDistance then
            meta.meters, meta.showNames, meta.showDistance = meters, config.ShowNames, config.ShowDistance
            if config.ShowNames and config.ShowDistance then
                meta.text = meta.label .. " " .. meters .. "st"
            elseif config.ShowNames then
                meta.text = meta.label
            else
                meta.text = meters .. "st"
            end
        end
        renderer:Text(item, meta.text, sx, sy - 12, 0.5, 0.5, getFont(config.ShowDistance and settings.FlagsFont or settings.TextFont), size, color, color, transparency, false)
    end

    if config.ShowContents and type(entry.Options.Contents) == "function" then
        if now - meta.contentsAt > 0.5 then
            meta.contentsAt = now
            local ok, result = pcall(entry.Options.Contents, item)
            local text = ok and result and tostring(result) or nil
            if text and #text > 60 then text = text:sub(1, 57) .. "..." end
            meta.contents = text
        end
        if meta.contents and meta.contents ~= "" then
            renderer:Text(meta.ckey, meta.contents, sx, sy + 16, 0.5, 0.5, getFont(settings.TextFont), size - 1, color, color, transparency, false)
        end
    end

    if config.Chams and state.shader then
        setChamHighlight(meta, "hl", item)
    else
        clearHighlight(meta, "hl")
    end
end

local function processItems()
    local config = espModule.Settings.Items
    local limit = config.MaxDistance * 2.81
    state.itemRenderer:Begin()
    for name, entry in pairs(espModule.CustomItems) do
        local itemConfig = config[name]
        if type(itemConfig) == "table" and itemConfig.Enabled then
            local list = resolveList(entry)
            for i = 1, #list do
                local item = list[i]
                if typeof(item) == "Instance" and item.Parent then
                    drawItem(item, name, entry, itemConfig, config, limit)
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

    local use = state.use
    use[0] = settings.Enemy.Enabled and settings.Enemy.Chams and settings.Enemy.ChamsType == "Shader"
    use[1] = settings.Teammate.Enabled and settings.Teammate.Chams and settings.Teammate.ChamsType == "Shader"
    use[2] = (settings.AI.Enabled and settings.AI.Chams and settings.AI.ChamsType == "Shader") or (settings.Items.Enabled and settings.Items.Chams)
    local signature = (use[0] and 1 or 0) + (use[1] and 2 or 0) + (use[2] and 4 or 0)
    if signature ~= 0 then
        ensureShader()
        if state.shader then
            if signature ~= state.useSig or now - state.pushAt > 0.1 then
                state.useSig = signature
                state.pushAt = now
                pushSettings()
            end
            pushBounds()
        end
    elseif state.shader then
        destroyShader()
        state.useSig = -1
    end

    if not anyEntity and not anyItem then return end

    if now - state.last < 0.9 / clamp(settings.RefreshRate, 30, 360) then return end
    view.dt = mmin(now - state.last, 0.1)
    state.last = now

    local camera = workspace.CurrentCamera
    if not camera then return end

    updateView(camera)
    view.time = now
    view.frame += 1
    view.angle = (floor(now * 50) * 2) % 360

    if anyEntity then
        state.hadEntities = true

        if game.PlaceId == PLACE_ATTRIBUTE_TEAMS then
            if now - state.viewmodelAt > 0.25 then
                state.viewmodelAt = now
                local folder = workspace:FindFirstChild("Viewmodels")
                state.viewmodels = folder and folder:GetChildren() or {}
            end
            local viewmodels = state.viewmodels
            for i = 1, #viewmodels do
                local viewmodel = viewmodels[i]
                if viewmodel.Parent and viewmodel.Name:sub(1, 5) ~= "Local" and viewmodel:IsA("Model") then
                    processViewmodel(viewmodel)
                end
            end
        else
            local list = state.players
            for i = 1, #list do processEntity(list[i], true) end
        end

        if settings.AI.Enabled then
            for name, entry in pairs(espModule.CustomAIs) do
                local list = resolveList(entry)
                for i = 1, #list do
                    local entity = list[i]
                    if typeof(entity) == "Instance" and entity.Parent and entity:IsA("Model") then
                        processEntity(entity, false, entry.Options, name)
                    end
                end
            end
        end

        if view.frame % 30 == 0 then
            for entity, record in pairs(state.records) do
                if record.touched < view.frame - 30 or (now - record.seen > 30 and record.hidden) then
                    dropRecord(entity)
                end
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
        local ok, container = pcall(gethui)
        if ok and container then parent = cloneref(container) end
    end
    gui.Parent = parent or cloneref(game:GetService("CoreGui"))
    state.gui = gui
    state.itemRenderer = Renderer.new(gui)

    task.spawn(loadFonts)

    for _, player in ipairs(Players:GetPlayers()) do
        if player ~= LocalPlayer then state.players[#state.players + 1] = player end
    end

    local function onCharacter(character)
        local humanoid = character:WaitForChild("Humanoid", 10)
        state.dead = false
        view.fade = 1
        if humanoid then
            humanoid.Died:Connect(function() state.dead = true end)
        end
    end
    if LocalPlayer.Character then task.spawn(onCharacter, LocalPlayer.Character) end

    state.connections[#state.connections + 1] = LocalPlayer.CharacterAdded:Connect(onCharacter)
    state.connections[#state.connections + 1] = Players.PlayerAdded:Connect(function(player)
        if player ~= LocalPlayer then state.players[#state.players + 1] = player end
    end)
    state.connections[#state.connections + 1] = Players.PlayerRemoving:Connect(function(player)
        local index = tfind(state.players, player)
        if index then table.remove(state.players, index) end
        state.teamValue[player] = nil
        state.teamAt[player] = nil
        dropRecord(player)
    end)

    RunService:BindToRenderStep("CatwareESP", Enum.RenderPriority.Camera.Value + 1, step)
end

function espModule:Stop()
    if not state.running then return end
    state.running = false
    pcall(function() RunService:UnbindFromRenderStep("CatwareESP") end)
    for _, connection in ipairs(state.connections) do connection:Disconnect() end
    tclear(state.connections)
    tclear(state.players)
    for entity in pairs(state.records) do dropRecord(entity) end
    tclear(state.records)
    for item in pairs(state.itemMeta) do dropItemMeta(item) end
    tclear(state.itemMeta)
    tclear(state.teamValue)
    tclear(state.teamAt)
    state.viewmodels, state.viewmodelAt = {}, -1
    state.hadEntities, state.hadItems, state.dead = false, false, false
    state.useSig = -1
    view.fade = 1
    destroyShader()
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
    local function merge(destination, source)
        for key, value in pairs(source) do
            if type(value) == "table" and type(destination[key]) == "table" then
                merge(destination[key], value)
            else
                destination[key] = value
            end
        end
    end
    merge(self.Settings, new)
end

function espModule:GetSettings()
    return self.Settings
end

return espModule
