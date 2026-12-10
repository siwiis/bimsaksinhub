--!strict
--[[
    ================================================================================
    BimSakSin Hub (Remote-Copy) — ALL-IN-ONE EDITION v6.1 (Zero-Error / Self-Boot)
    - 100% Single-File Architecture (Built-in Auto-Loader + Teleport Re-Queue + Core)
    - 3D Glowing Crowned Skull Emblem (ViewportFrame 3D Metallic Skull + Royal Crown)
    - Hyper-Realistic Studio-Ready .rbxlx Place Serializer (120+ Classes, Binary
      AttributesSerialize, CollectionService Tags, Referent Linking, Terrain, Lighting)
    - 5-Pass Whole-Map Script Detector (Services + getscripts + getloadedmodules +
      getnilinstances + islclosure-guarded getgc Live Closure Script Harvester)
    - 6-Stage AI Pintar Cerdas Profesional (Decompiler, .Source, GC Closure/Upvalue/
      Proto Reconstructor, Module Inspector, Bytecode String Miner & Deobfuscator)
    - Zero-Footprint Ghost Stealth & 6ms Adaptive Frame-Budget Anti-Freeze Engine
    ================================================================================
]]

-- ================================================================================
-- 0. BUILT-IN ALL-IN-ONE BOOTSTRAPPER & TELEPORT PERSISTENCE GUARD
-- ================================================================================
if not game:IsLoaded() then
    pcall(function()
        game.Loaded:Wait()
    end)
end

local Players = game:GetService("Players")
local LocalPlayer = Players.LocalPlayer
while not LocalPlayer do
    task.wait(0.1)
    LocalPlayer = Players.LocalPlayer
end

local HttpService = game:GetService("HttpService")
local TweenService = game:GetService("TweenService")
local UserInputService = game:GetService("UserInputService")
local MarketplaceService = game:GetService("MarketplaceService")
local CollectionService = game:GetService("CollectionService")
local RunService = game:GetService("RunService")
local CoreGui = game:GetService("CoreGui")

local function safeGetService(serviceName: string): Instance?
    local ok, svc = pcall(function()
        return game:GetService(serviceName)
    end)
    if ok and typeof(svc) == "Instance" then
        return svc
    end
    return nil
end

-- ================================================================================
-- 1. STEALTH EXECUTOR CAPABILITY DETECTION (100% NIL-SAFE & ISOLATED FROM _G)
-- ================================================================================
local debugLib = (type(debug) == "table") and debug or nil

local Env = {
    gethui = (typeof(gethui) == "function") and gethui or nil,
    getgenv = (typeof(getgenv) == "function") and getgenv or nil,
    protect_gui = (type(syn) == "table" and typeof(syn.protect_gui) == "function") and syn.protect_gui or nil,
    writefile = (typeof(writefile) == "function") and writefile or nil,
    readfile = (typeof(readfile) == "function") and readfile or nil,
    isfile = (typeof(isfile) == "function") and isfile or nil,
    isfolder = (typeof(isfolder) == "function") and isfolder or nil,
    makefolder = (typeof(makefolder) == "function") and makefolder or nil,
    loadstring = (typeof(loadstring) == "function") and loadstring or nil,
    decompile = (typeof(decompile) == "function") and decompile or nil,
    disassemble = (typeof(disassemble) == "function") and disassemble or nil,
    getscriptbytecode = (typeof(getscriptbytecode) == "function") and getscriptbytecode or nil,
    getscripts = (typeof(getscripts) == "function") and getscripts or nil,
    getrunningscripts = (typeof(getrunningscripts) == "function") and getrunningscripts or nil,
    getnilinstances = (typeof(getnilinstances) == "function") and getnilinstances or nil,
    getloadedmodules = (typeof(getloadedmodules) == "function") and getloadedmodules or nil,
    getgc = (typeof(getgc) == "function") and getgc or nil,
    islclosure = (typeof(islclosure) == "function") and islclosure or nil,
    getsenv = (typeof(getsenv) == "function") and getsenv or nil,
    getfenv = (typeof(getfenv) == "function") and getfenv or nil,
    saveinstance = (typeof(saveinstance) == "function") and saveinstance or nil,
    setclipboard = (typeof(setclipboard) == "function") and setclipboard or nil,
    debug_info = (debugLib and typeof(debugLib.info) == "function") and debugLib.info or nil,
    getconstants = (debugLib and typeof(debugLib.getconstants) == "function") and debugLib.getconstants
        or ((typeof(getconstants) == "function") and getconstants or nil),
    getupvalues = (debugLib and typeof(debugLib.getupvalues) == "function") and debugLib.getupvalues
        or ((typeof(getupvalues) == "function") and getupvalues or nil),
    getprotos = (debugLib and typeof(debugLib.getprotos) == "function") and debugLib.getprotos
        or ((typeof(getprotos) == "function") and getprotos or nil),
    queue_on_teleport = (typeof(queue_on_teleport) == "function") and queue_on_teleport
        or (type(syn) == "table" and typeof(syn.queue_on_teleport) == "function" and syn.queue_on_teleport)
        or (type(fluxus) == "table" and typeof(fluxus.queue_on_teleport) == "function" and fluxus.queue_on_teleport)
        or nil,
}

-- ================================================================================
-- 2. STATE & PERSISTENT JSON CONFIG MANAGER
-- ================================================================================
local ROOT_FOLDER = "BimSakSinHub"
local DUMP_FOLDER = ROOT_FOLDER .. "/Dumps"
local AI_EXPORT_FOLDER = ROOT_FOLDER .. "/AI_UnlockedScripts"
local CONFIG_PATH = ROOT_FOLDER .. "/remote_copy_config.json"
local AIO_CACHE_PATHS = {
    ROOT_FOLDER .. "/BimSakSin_Hub_RemoteCopy_AIO.lua",
    "BimSakSin_Hub_RemoteCopy_AIO.lua",
    ROOT_FOLDER .. "/BimSakSin_Hub_RemoteCopy.lua",
    "BimSakSin_Hub_RemoteCopy.lua",
}

local DefaultConfig = {
    AutoCopyOnJoin = false,
    AutoRequeueTeleport = true,
    IncludeWorkspace = true,
    IncludeTerrain = true,
    IncludeLighting = true,
    IncludeReplicatedStorage = true,
    IncludeReplicatedFirst = true,
    IncludeStarterGui = true,
    IncludeStarterPack = true,
    IncludeStarterPlayer = true,
    IncludeSoundAndTeams = true,
    IncludePlayerAndNilScripts = true,
    SerializeAttributesAndTags = true,
    ExtractScripts = true,
    ExportStandaloneScripts = true,
    AIAutoDeobfuscate = true,
    AIDeepGCScan = true,
    AIBytecodeReconstruction = true,
    PreferNativeSaveInstance = false,
    FrameBudgetMs = 6,
    StealthMode = true,
}

local Config: {[string]: any} = {}
for k, v in pairs(DefaultConfig) do
    Config[k] = v
end

type ScriptEntry = {
    Id: number,
    Instance: LuaSourceContainer,
    Name: string,
    ClassName: string,
    FullPath: string,
    OriginCategory: string,
    IsNilParented: boolean,
    CachedSource: string?,
    AIReport: string?,
    UnlockMethod: string?,
}

local State = {
    IsRunning = false,
    IsScanningScripts = false,
    CancelRequested = false,
    IsMinimized = false,
    ActiveTab = "RemoteCopy",
    TotalScanned = 0,
    TotalParts = 0,
    TotalModels = 0,
    TotalScripts = 0,
    TotalBytes = 0,
    LastSavedFile = "Belum ada file",
    ScriptCatalog = {} :: {ScriptEntry},
    GCClosuresByScript = {} :: {[Instance]: {(...any) -> ...any}},
    SelectedScriptEntry = nil :: ScriptEntry?,
    Connections = {} :: {RBXScriptConnection},
}

local function ensureFolders()
    if Env.makefolder and Env.isfolder then
        pcall(function()
            if not Env.isfolder(ROOT_FOLDER) then Env.makefolder(ROOT_FOLDER) end
            if not Env.isfolder(DUMP_FOLDER) then Env.makefolder(DUMP_FOLDER) end
            if not Env.isfolder(AI_EXPORT_FOLDER) then Env.makefolder(AI_EXPORT_FOLDER) end
        end)
    end
end

local function loadConfig()
    ensureFolders()
    if Env.isfile and Env.readfile then
        local ok, raw = pcall(function()
            return Env.isfile(CONFIG_PATH) and Env.readfile(CONFIG_PATH) or nil
        end)
        if ok and type(raw) == "string" and #raw > 0 then
            local decOk, decoded = pcall(function()
                return HttpService:JSONDecode(raw)
            end)
            if decOk and type(decoded) == "table" then
                for k, defaultVal in pairs(DefaultConfig) do
                    if decoded[k] ~= nil and typeof(decoded[k]) == typeof(defaultVal) then
                        Config[k] = decoded[k]
                    end
                end
            end
        end
    end
end

local function saveConfig()
    ensureFolders()
    if Env.writefile then
        pcall(function()
            Env.writefile(CONFIG_PATH, HttpService:JSONEncode(Config))
        end)
    end
end

loadConfig()

-- ================================================================================
-- 3. LIFECYCLE, ANTI-DUPLICATE & TELEPORT PERSISTENCE (ISOLATED FROM _G)
-- ================================================================================
local StealthStore = Env.getgenv and Env.getgenv() or {}
local REGISTRY_TOKEN = "__BIMSAKSIN_STEALTH_SESSION_V6_AIO__"
if type(StealthStore[REGISTRY_TOKEN]) == "table" and typeof(StealthStore[REGISTRY_TOKEN].Destroy) == "function" then
    pcall(StealthStore[REGISTRY_TOKEN].Destroy)
end

local function registerTeleportPersistence()
    if not (Config.AutoRequeueTeleport and Env.queue_on_teleport) then
        return
    end
    local snippet = [[
        task.wait(1.0)
        if typeof(isfile) == "function" and typeof(readfile) == "function" and typeof(loadstring) == "function" then
            local candidates = {
                "BimSakSinHub/BimSakSin_Hub_RemoteCopy_AIO.lua",
                "BimSakSin_Hub_RemoteCopy_AIO.lua",
                "BimSakSinHub/BimSakSin_Hub_RemoteCopy.lua",
                "BimSakSin_Hub_RemoteCopy.lua"
            }
            for _, p in ipairs(candidates) do
                local ok, exists = pcall(isfile, p)
                if ok and exists then
                    local rOk, src = pcall(readfile, p)
                    if rOk and type(src) == "string" and #src > 100 then
                        local fn = loadstring(src)
                        if typeof(fn) == "function" then
                            task.spawn(fn)
                            break
                        end
                    end
                end
            end
        end
    ]]
    pcall(Env.queue_on_teleport, snippet)
end

registerTeleportPersistence()

local function trackConn(conn: RBXScriptConnection): RBXScriptConnection
    table.insert(State.Connections, conn)
    return conn
end

local function sanitizeFileName(name: string): string
    local clean = tostring(name):gsub("[^%w%-%_%. ]", "_")
    clean = clean:gsub("%s+", "_")
    if #clean == 0 then
        clean = "RobloxAsset"
    end
    return clean:sub(1, 52)
end

local function getPlaceInfo(): (number, string)
    local placeId = game.PlaceId or 0
    local placeName = "Place_" .. tostring(placeId)
    local ok, info = pcall(function()
        return MarketplaceService:GetProductInfo(placeId)
    end)
    if ok and type(info) == "table" and type(info.Name) == "string" and #info.Name > 0 then
        placeName = sanitizeFileName(info.Name)
    end
    return placeId, placeName
end

-- ================================================================================
-- 4. BINARY ENCODERS FOR ROBLOX STUDIO (.RBXLX ATTRIBUTES & TAGS)
-- ================================================================================
local B64_CHARS = "ABCDEFGHIJKLMNOPQRSTUVWXYZabcdefghijklmnopqrstuvwxyz0123456789+/"

local function base64Encode(data: string): string
    if #data == 0 then
        return ""
    end
    local out = {}
    local len = #data
    for i = 1, len, 3 do
        local b1 = string.byte(data, i)
        local b2 = (i + 1 <= len) and string.byte(data, i + 1) or 0
        local b3 = (i + 2 <= len) and string.byte(data, i + 2) or 0

        local n = bit32.bor(bit32.lshift(b1, 16), bit32.lshift(b2, 8), b3)
        local c1 = bit32.extract(n, 18, 6) + 1
        local c2 = bit32.extract(n, 12, 6) + 1
        local c3 = bit32.extract(n, 6, 6) + 1
        local c4 = bit32.extract(n, 0, 6) + 1

        table.insert(out, string.sub(B64_CHARS, c1, c1))
        table.insert(out, string.sub(B64_CHARS, c2, c2))
        table.insert(out, (i + 1 <= len) and string.sub(B64_CHARS, c3, c3) or "=")
        table.insert(out, (i + 2 <= len) and string.sub(B64_CHARS, c4, c4) or "=")
    end
    return table.concat(out)
end

local hasStringPack = (typeof(string.pack) == "function")

local function packUInt32LE(n: number): string
    local v = math.floor(n) % 4294967296
    if hasStringPack then
        return string.pack("<I4", v)
    end
    local b1 = v % 256
    local b2 = math.floor(v / 256) % 256
    local b3 = math.floor(v / 65536) % 256
    local b4 = math.floor(v / 16777216) % 256
    return string.char(b1, b2, b3, b4)
end

local function packInt32LE(n: number): string
    local v = math.floor(n)
    if hasStringPack then
        return string.pack("<i4", v)
    end
    if v < 0 then
        v = 4294967296 + v
    end
    return packUInt32LE(v)
end

local function packFloat32LE(n: number): string
    if hasStringPack then
        return string.pack("<f", n)
    end
    return "\0\0\0\0"
end

local function packFloat64LE(n: number): string
    if hasStringPack then
        return string.pack("<d", n)
    end
    return "\0\0\0\0\0\0\0\0"
end

-- Serializes Instance:GetAttributes() into exact Roblox Studio binary AttributesSerialize
local function serializeAttributesBinary(inst: Instance): string?
    local ok, attrs = pcall(function()
        return inst:GetAttributes()
    end)
    if not ok or type(attrs) ~= "table" then
        return nil
    end

    local keys = {}
    for k in pairs(attrs) do
        table.insert(keys, tostring(k))
    end
    if #keys == 0 then
        return nil
    end
    table.sort(keys)

    local chunks = { packUInt32LE(#keys) }
    local validCount = 0

    for _, k in ipairs(keys) do
        local val = attrs[k]
        local t = typeof(val)
        local entryChunk: string? = nil

        if t == "string" then
            entryChunk = packUInt32LE(#k) .. k .. "\x02" .. packUInt32LE(#val) .. val
        elseif t == "boolean" then
            entryChunk = packUInt32LE(#k) .. k .. "\x03" .. (val and "\x01" or "\x00")
        elseif t == "number" then
            entryChunk = packUInt32LE(#k) .. k .. "\x06" .. packFloat64LE(val)
        elseif t == "Vector3" then
            entryChunk = packUInt32LE(#k) .. k .. "\x10" .. packFloat32LE(val.X) .. packFloat32LE(val.Y) .. packFloat32LE(val.Z)
        elseif t == "Color3" then
            entryChunk = packUInt32LE(#k) .. k .. "\x13" .. packFloat32LE(val.R) .. packFloat32LE(val.G) .. packFloat32LE(val.B)
        elseif t == "UDim2" then
            entryChunk = packUInt32LE(#k) .. k .. "\x09"
                .. packFloat32LE(val.X.Scale) .. packInt32LE(val.X.Offset)
                .. packFloat32LE(val.Y.Scale) .. packInt32LE(val.Y.Offset)
        end

        if entryChunk then
            validCount += 1
            table.insert(chunks, entryChunk)
        end
    end

    if validCount == 0 then
        return nil
    end
    chunks[1] = packUInt32LE(validCount)
    return base64Encode(table.concat(chunks))
end

-- Serializes CollectionService:GetTags() into Studio-compatible Base64 Tags binary
local function serializeTagsBinary(inst: Instance): string?
    local ok, tags = pcall(function()
        return CollectionService:GetTags(inst)
    end)
    if not ok or type(tags) ~= "table" or #tags == 0 then
        return nil
    end
    return base64Encode(table.concat(tags, "\0"))
end

-- ================================================================================
-- 5. AI PINTAR CERDAS PROFESIONAL: 6-STAGE SCRIPT UNLOCKER & ANALYZER
-- ================================================================================
local AICore = {}

local function safeDebugInfo(fn: any, what: string): any
    if not Env.debug_info then
        return nil
    end
    local ok, res = pcall(Env.debug_info, fn, what)
    if ok then
        return res
    end
    return nil
end

function AICore.DecodeEscapedLiterals(src: string): string
    local decoded = src:gsub("\\(%d%d?%d?)", function(numStr)
        local n = tonumber(numStr)
        if n and n >= 32 and n <= 126 then
            return string.char(n)
        end
        return "\\" .. numStr
    end)
    decoded = decoded:gsub("\\x(%x%x)", function(hexStr)
        local n = tonumber(hexStr, 16)
        if n and n >= 32 and n <= 126 then
            return string.char(n)
        end
        return "\\x" .. hexStr
    end)
    return decoded
end

function AICore.SmartFormatLuau(rawSrc: string): string
    local text = rawSrc:gsub("\r\n", "\n")
    if Config.AIAutoDeobfuscate then
        text = AICore.DecodeEscapedLiterals(text)
    end

    local lineCount = 1
    for _ in text:gmatch("\n") do
        lineCount += 1
    end
    if #text > 400 and lineCount <= 5 then
        text = text:gsub(";%s*", ";\n")
        text = text:gsub("%s+local%s+", "\nlocal ")
        text = text:gsub("%s+function%s+", "\nfunction ")
        text = text:gsub("%s+end([%s;%)])", "\nend%1")
        text = text:gsub("%s+then%s+", " then\n")
        text = text:gsub("%s+do%s+", " do\n")
    end

    local outLines = {}
    local indent = 0
    for line in text:gmatch("([^\n]*)\n?") do
        local trimmed = line:match("^%s*(.-)%s*$") or ""
        if #trimmed > 0 then
            if trimmed:match("^end[%s;%)%],]*$")
                or trimmed:match("^else%s*$")
                or trimmed:match("^elseif%s+")
                or trimmed:match("^until%s+")
                or trimmed:match("^[%}%)]")
            then
                indent = math.max(0, indent - 1)
            end

            table.insert(outLines, string.rep("    ", indent) .. trimmed)

            local opens = 0
            if trimmed:match("%f[%w]function%f[%W]") and not trimmed:match("%f[%w]end%f[%W]") then
                opens += 1
            end
            if trimmed:match("%f[%w]then%s*$") or trimmed:match("%f[%w]do%s*$") or trimmed:match("^else%s*$") or trimmed:match("^repeat%s*$") then
                opens += 1
            end
            if trimmed:match("[%{%(]%s*$") then
                opens += 1
            end
            indent += opens
        end
    end

    return table.concat(outLines, "\n")
end

-- Deep VM Forensics: Reconstructs locked scripts from GC Closures, Upvalues, Protos, Module Exports & Bytecode
function AICore.ReconstructFromVM(inst: LuaSourceContainer): (string, string)
    local fullPath = inst.Name
    pcall(function()
        fullPath = inst:GetFullName()
    end)

    local lines = {
        "-- ============================================================================",
        "-- [BimSakSin AI Core v6.1] Deep VM & Bytecode Forensics Reconstructor",
        "-- Target Script : " .. fullPath,
        "-- ClassName     : " .. inst.ClassName,
        "-- ============================================================================",
        "",
    }

    local foundAnyData = false

    -- A. Inspect live closures captured via getgc(true) for this exact script instance
    local gcFuncs = State.GCClosuresByScript[inst]
    if type(gcFuncs) == "table" and #gcFuncs > 0 then
        foundAnyData = true
        table.insert(lines, string.format("-- [Stage 3: Live GC Closure & Proto Harvester] %d fungsi aktif ditemukan di memori VM:", #gcFuncs))
        local seenFn = {}
        local fnIdx = 0
        for _, fn in ipairs(gcFuncs) do
            if not seenFn[fn] then
                seenFn[fn] = true
                fnIdx += 1
                if fnIdx > 60 then
                    table.insert(lines, "-- ... (fungsi tambahan dipangkas demi keterbacaan)")
                    break
                end
                local fName = safeDebugInfo(fn, "n")
                if type(fName) ~= "string" or #fName == 0 then
                    fName = string.format("reconstructed_fn_%02d", fnIdx)
                end
                local nParams = tonumber(safeDebugInfo(fn, "a")) or 0
                local paramList = {}
                for p = 1, math.min(nParams, 8) do
                    table.insert(paramList, "arg" .. tostring(p))
                end

                table.insert(lines, string.format("local function %s(%s)", fName, table.concat(paramList, ", ")))

                -- Dump constants
                if Env.getconstants then
                    local cOk, consts = pcall(Env.getconstants, fn)
                    if cOk and type(consts) == "table" then
                        local constTokens = {}
                        for _, cv in ipairs(consts) do
                            if type(cv) == "string" and #cv > 0 and #cv < 90 then
                                table.insert(constTokens, string.format("%q", cv))
                            elseif type(cv) == "number" or type(cv) == "boolean" then
                                table.insert(constTokens, tostring(cv))
                            end
                            if #constTokens >= 14 then break end
                        end
                        if #constTokens > 0 then
                            table.insert(lines, "    -- [Constants]: " .. table.concat(constTokens, ", "))
                        end
                    end
                end

                -- Dump upvalues
                if Env.getupvalues then
                    local uOk, upvals = pcall(Env.getupvalues, fn)
                    if uOk and type(upvals) == "table" then
                        local upTokens = {}
                        for uIdx, uv in pairs(upvals) do
                            local uType = typeof(uv)
                            if uType == "Instance" then
                                table.insert(upTokens, string.format("up[%s]=%s(%s)", tostring(uIdx), uv.Name, uv.ClassName))
                            elseif uType == "string" or uType == "number" or uType == "boolean" then
                                table.insert(upTokens, string.format("up[%s]=%q", tostring(uIdx), tostring(uv)))
                            else
                                table.insert(upTokens, string.format("up[%s]=<%s>", tostring(uIdx), uType))
                            end
                            if #upTokens >= 10 then break end
                        end
                        if #upTokens > 0 then
                            table.insert(lines, "    -- [Upvalues]: " .. table.concat(upTokens, ", "))
                        end
                    end
                end

                table.insert(lines, "end")
                table.insert(lines, "")
            end
        end
    end

    -- B. If ModuleScript, inspect exported table structure & functions
    if inst:IsA("ModuleScript") then
        local reqOk, modResult = pcall(require, inst)
        if reqOk and modResult ~= nil then
            foundAnyData = true
            table.insert(lines, "-- [Stage 4: AI Module Export Table Dumper] Return Type: " .. typeof(modResult))
            if type(modResult) == "table" then
                table.insert(lines, "local ModuleExport = {")
                local count = 0
                for k, v in pairs(modResult) do
                    count += 1
                    if count > 100 then
                        table.insert(lines, "    -- ... (lebih dari 100 entries dipangkas)")
                        break
                    end
                    local keyStr = tostring(k)
                    if type(v) == "function" then
                        local infoName = safeDebugInfo(v, "n") or keyStr
                        local numParams = tonumber(safeDebugInfo(v, "a")) or 0
                        table.insert(lines, string.format("    [%q] = function(--[[ %d params | %s ]]) end,", keyStr, numParams, tostring(infoName)))
                        if Env.getconstants then
                            local cOk, consts = pcall(Env.getconstants, v)
                            if cOk and type(consts) == "table" and #consts > 0 then
                                local preview = {}
                                for _, cv in ipairs(consts) do
                                    if type(cv) == "string" or type(cv) == "number" then
                                        table.insert(preview, tostring(cv))
                                    end
                                    if #preview >= 10 then break end
                                end
                                if #preview > 0 then
                                    table.insert(lines, "        -- Constants: " .. table.concat(preview, ", "))
                                end
                            end
                        end
                    elseif type(v) == "string" or type(v) == "number" or type(v) == "boolean" then
                        table.insert(lines, string.format("    [%q] = %q,", keyStr, tostring(v)))
                    else
                        table.insert(lines, string.format("    [%q] = nil, -- (%s)", keyStr, typeof(v)))
                    end
                end
                table.insert(lines, "}")
                table.insert(lines, "return ModuleExport")
                table.insert(lines, "")
            end
        end
    end

    -- C. Inspect Live Script Environment (getsenv)
    if Env.getsenv then
        local envOk, senv = pcall(Env.getsenv, inst)
        if envOk and type(senv) == "table" then
            foundAnyData = true
            table.insert(lines, "-- [Live Script Environment Globals]")
            local fnCount = 0
            for k, v in pairs(senv) do
                if type(v) == "function" then
                    fnCount += 1
                    table.insert(lines, string.format("local function %s(...)", tostring(k)))
                    if Env.getconstants then
                        local cOk, consts = pcall(Env.getconstants, v)
                        if cOk and type(consts) == "table" then
                            local strList = {}
                            for _, cVal in ipairs(consts) do
                                if type(cVal) == "string" and #cVal > 0 and #cVal < 85 then
                                    table.insert(strList, string.format("%q", cVal))
                                end
                                if #strList >= 12 then break end
                            end
                            if #strList > 0 then
                                table.insert(lines, "    -- Constants: " .. table.concat(strList, ", "))
                            end
                        end
                    end
                    table.insert(lines, "end")
                    if fnCount >= 40 then break end
                end
            end
            table.insert(lines, "")
        end
    end

    -- D. Binary Luau Bytecode String & Symbol Miner (getscriptbytecode)
    if Env.getscriptbytecode then
        local bcOk, bytecode = pcall(Env.getscriptbytecode, inst)
        if bcOk and type(bytecode) == "string" and #bytecode > 0 then
            foundAnyData = true
            table.insert(lines, string.format("-- [Stage 5: Binary Luau Bytecode Miner] Ukuran Bytecode: %d bytes", #bytecode))
            local extractedStrings = {}
            local seenStr = {}
            for token in bytecode:gmatch("[%w_%./:%- ]+") do
                if #token >= 3 and #token <= 80 and not seenStr[token] then
                    seenStr[token] = true
                    table.insert(extractedStrings, token)
                    if #extractedStrings >= 65 then
                        break
                    end
                end
            end
            if #extractedStrings > 0 then
                table.insert(lines, "-- Seluruh String, Remote & Referensi di dalam Bytecode:")
                for _, s in ipairs(extractedStrings) do
                    table.insert(lines, string.format("--   • %s", s))
                end
            end
        end
    end

    if not foundAnyData then
        table.insert(lines, "-- [Catatan AI] Script ini adalah Server Script murni (ServerScriptService/ServerStorage).")
        table.insert(lines, "-- Roblox Engine tidak pernah mengirim bytecode Server Script ke client demi arsitektur jaringan.")
        return table.concat(lines, "\n"), "Server-Side Only (No Client Bytecode)"
    end

    return table.concat(lines, "\n"), "AI Deep VM, GC & Bytecode Unlocker"
end

function AICore.AnalyzeScriptSemantics(inst: LuaSourceContainer, sourceCode: string, method: string): string
    local roleTags = {}
    local remotesFound = {}
    local securityFlags = {}

    local lower = sourceCode:lower()
    if lower:find("fireserver") or lower:find("invokeserver") or lower:find("remoteevent") or lower:find("remotefunction") then
        table.insert(roleTags, "Network / Remote Bridge")
    end
    if lower:find("tweenservice") or lower:find("screengui") or lower:find("mousebutton1click") or lower:find("textlabel") then
        table.insert(roleTags, "UI / HUD Controller")
    end
    if lower:find("tycoon") or lower:find("cash") or lower:find("money") or lower:find("leaderstats") or lower:find("purchase") then
        table.insert(roleTags, "Economy / Progression System")
    end
    if lower:find("humanoid") or lower:find("walkspeed") or lower:find("jumppower") or lower:find("cframe") or lower:find("raycast") then
        table.insert(roleTags, "Character / Combat / Physics")
    end
    if lower:find("kick") or lower:find("logservice") or lower:find("getfenv") or lower:find("hookmetamethod") then
        table.insert(securityFlags, "Deteksi Anti-Cheat / Kick / Hook")
    end
    if #roleTags == 0 then
        table.insert(roleTags, "Core Module / Map Logic")
    end

    for remName in sourceCode:gmatch("([%w_]+)%s*:%s*FireServer") do
        remotesFound[remName] = true
    end
    for remName in sourceCode:gmatch("([%w_]+)%s*:%s*InvokeServer") do
        remotesFound[remName] = true
    end

    local remList = {}
    for rName in pairs(remotesFound) do
        table.insert(remList, rName)
    end

    local lineCount = 1
    for _ in sourceCode:gmatch("\n") do
        lineCount += 1
    end

    local report = {
        string.format("🤖 AI Analisis: %s (%d baris | %d bytes)", inst.Name, lineCount, #sourceCode),
        string.format("• Metode Buka : %s", method),
        string.format("• Klasifikasi : %s", table.concat(roleTags, ", ")),
        string.format("• Remote Aktif: %s", #remList > 0 and table.concat(remList, ", ") or "Tidak ada FireServer/InvokeServer langsung"),
        string.format("• Keamanan    : %s", #securityFlags > 0 and table.concat(securityFlags, "; ") or "Bersih (Tidak ada panggilan Kick/Anti-Cheat)"),
    }
    return table.concat(report, "\n")
end

-- Master 6-Stage AI Script Opener
function AICore.OpenScript(entry: ScriptEntry): (string, string, string)
    if entry.CachedSource and entry.AIReport and entry.UnlockMethod then
        return entry.CachedSource, entry.AIReport, entry.UnlockMethod
    end

    local inst = entry.Instance
    local rawSource: string? = nil
    local unlockMethod = "Direct Source"

    -- Stage 1: Native Executor Decompiler / Disassembler
    if Env.decompile then
        local ok, res = pcall(Env.decompile, inst)
        if ok and type(res) == "string" and #res > 0 and not res:match("^%-%- Failed to decompile") then
            rawSource = res
            unlockMethod = "AI + Native Decompiler"
        end
    end
    if not rawSource and Env.disassemble then
        local ok, res = pcall(Env.disassemble, inst)
        if ok and type(res) == "string" and #res > 0 then
            rawSource = res
            unlockMethod = "AI + Bytecode Disassembler"
        end
    end

    -- Stage 2: Direct .Source Property
    if not rawSource then
        local ok, src = pcall(function()
            return (inst :: any).Source
        end)
        if ok and type(src) == "string" and #src > 0 then
            rawSource = src
            unlockMethod = "Direct Source Property"
        end
    end

    -- Stage 3-5: AI Deep VM, GC Closures, Module Table & Bytecode Reconstructor
    if not rawSource and Config.AIBytecodeReconstruction then
        rawSource, unlockMethod = AICore.ReconstructFromVM(inst)
    elseif not rawSource then
        rawSource = "-- [BimSakSin AI] Script terkunci. Aktifkan 'AI Bytecode Reconstruction' di tab AI Script Reader."
        unlockMethod = "Locked"
    end

    -- Stage 6: AI Deobfuscator, Pretty-Printer & Semantic Audit
    local formattedSource = AICore.SmartFormatLuau(rawSource)
    local aiReport = AICore.AnalyzeScriptSemantics(inst, formattedSource, unlockMethod)

    entry.CachedSource = formattedSource
    entry.AIReport = aiReport
    entry.UnlockMethod = unlockMethod
    return formattedSource, aiReport, unlockMethod
end

-- ================================================================================
-- 6. 5-PASS OMNISCIENT WHOLE-MAP SCRIPT DETECTOR (INCLUDING GETGC CLOSURES)
-- ================================================================================
local function scanAllScriptsInMap(onProgress: ((number, string) -> ())?): {ScriptEntry}
    local catalog: {ScriptEntry} = {}
    local seen = {} :: {[Instance]: boolean}
    local gcMap = {} :: {[Instance]: {(...any) -> ...any}}
    local counter = 0

    local function registerScript(inst: Instance, originCat: string, isNil: boolean)
        if seen[inst] then return end
        local okIsLua, isLua = pcall(function()
            return inst:IsA("LuaSourceContainer")
        end)
        if not okIsLua or not isLua then return end

        local fullPath = "(nil)." .. tostring(inst.Name)
        pcall(function()
            fullPath = inst:GetFullName()
        end)
        if fullPath:find("BimSakSin") then return end

        seen[inst] = true
        counter += 1
        table.insert(catalog, {
            Id = counter,
            Instance = inst :: LuaSourceContainer,
            Name = inst.Name,
            ClassName = inst.ClassName,
            FullPath = fullPath,
            OriginCategory = originCat,
            IsNilParented = isNil or (inst.Parent == nil),
            CachedSource = nil,
            AIReport = nil,
            UnlockMethod = nil,
        })
    end

    -- Pass 1: All DataModel Services (safely resolved via pcall)
    local serviceNames = {
        "Workspace",
        "ReplicatedFirst",
        "ReplicatedStorage",
        "StarterGui",
        "StarterPack",
        "StarterPlayer",
        "Lighting",
        "SoundService",
        "Teams",
        "MaterialService",
    }
    local allServices: {Instance} = {}
    for _, sName in ipairs(serviceNames) do
        local svc = safeGetService(sName)
        if svc then
            table.insert(allServices, svc)
        end
    end
    if LocalPlayer then
        table.insert(allServices, LocalPlayer)
    end

    local lastYield = os.clock()
    for sIdx, svc in ipairs(allServices) do
        if onProgress then
            onProgress(sIdx / (#allServices + 4), "Pass 1/5: Memindai " .. svc.Name)
        end
        local ok, desc = pcall(function()
            return svc:GetDescendants()
        end)
        if ok and type(desc) == "table" then
            for i = 1, #desc do
                local item = desc[i]
                if typeof(item) == "Instance" then
                    registerScript(item, svc.Name, false)
                end
                if os.clock() - lastYield > 0.006 then
                    task.wait()
                    lastYield = os.clock()
                end
            end
        end
    end

    -- Pass 2: Active VM Scripts (getscripts + getrunningscripts)
    for _, getter in ipairs({Env.getscripts, Env.getrunningscripts}) do
        if getter then
            if onProgress then
                onProgress(0.68, "Pass 2/5: Memindai memori VM (getscripts)...")
            end
            local ok, list = pcall(getter)
            if ok and type(list) == "table" then
                for _, scr in ipairs(list) do
                    if typeof(scr) == "Instance" then
                        registerScript(scr, "VM_Active", scr.Parent == nil)
                    end
                    if os.clock() - lastYield > 0.006 then
                        task.wait()
                        lastYield = os.clock()
                    end
                end
            end
        end
    end

    -- Pass 3: Loaded ModuleScripts (getloadedmodules)
    if Env.getloadedmodules then
        if onProgress then
            onProgress(0.76, "Pass 3/5: Memindai ModuleScript aktif...")
        end
        local ok, mods = pcall(Env.getloadedmodules)
        if ok and type(mods) == "table" then
            for _, mod in ipairs(mods) do
                if typeof(mod) == "Instance" then
                    registerScript(mod, "LoadedModule", mod.Parent == nil)
                end
                if os.clock() - lastYield > 0.006 then
                    task.wait()
                    lastYield = os.clock()
                end
            end
        end
    end

    -- Pass 4: Hidden Nil-Parent Instances (getnilinstances)
    if Config.IncludePlayerAndNilScripts and Env.getnilinstances then
        if onProgress then
            onProgress(0.84, "Pass 4/5: Mendeteksi script tersembunyi di Nil-Parent...")
        end
        local ok, nilList = pcall(Env.getnilinstances)
        if ok and type(nilList) == "table" then
            for _, obj in ipairs(nilList) do
                if typeof(obj) == "Instance" then
                    registerScript(obj, "NilHidden", true)
                    local dOk, sub = pcall(function() return obj:GetDescendants() end)
                    if dOk and type(sub) == "table" then
                        for _, child in ipairs(sub) do
                            if typeof(child) == "Instance" then
                                registerScript(child, "NilHidden", true)
                            end
                        end
                    end
                end
                if os.clock() - lastYield > 0.006 then
                    task.wait()
                    lastYield = os.clock()
                end
            end
        end
    end

    -- Pass 5: Garbage Collector Closure Script Harvester (getgc(true) + islclosure guard)
    if Config.AIDeepGCScan and Env.getgc and Env.getfenv then
        if onProgress then
            onProgress(0.93, "Pass 5/5: AI Memanen closure & script dihapus dari Garbage Collector...")
        end
        local gcOk, gcObjects = pcall(Env.getgc, true)
        if gcOk and type(gcObjects) == "table" then
            for _, item in ipairs(gcObjects) do
                if type(item) == "function" then
                    local isLuaClosure = true
                    if Env.islclosure then
                        local lcOk, lcRes = pcall(Env.islclosure, item)
                        isLuaClosure = (lcOk and lcRes == true)
                    end
                    if isLuaClosure then
                        local envOk, fEnv = pcall(Env.getfenv, item)
                        if envOk and type(fEnv) == "table" then
                            local scr = rawget(fEnv, "script")
                            if typeof(scr) == "Instance" then
                                registerScript(scr, "GC_Recovered", scr.Parent == nil)
                                if seen[scr] then
                                    if not gcMap[scr] then
                                        gcMap[scr] = {}
                                    end
                                    table.insert(gcMap[scr], item)
                                end
                            end
                        end
                    end
                end
                if os.clock() - lastYield > 0.006 then
                    task.wait()
                    lastYield = os.clock()
                end
            end
        end
    end

    State.GCClosuresByScript = gcMap
    State.ScriptCatalog = catalog
    return catalog
end

-- ================================================================================
-- 7. HYPER-REALISTIC STUDIO-READY .RBXLX XML SERIALIZER (120+ CLASSES + REFS)
-- ================================================================================
local function escapeXml(str: string): string
    return (str:gsub("&", "&amp;")
        :gsub("<", "&lt;")
        :gsub(">", "&gt;")
        :gsub('"', "&quot;")
        :gsub("'", "&apos;"))
end

local function wrapCData(str: string): string
    local safe = str:gsub("]]>", "]]]]><![CDATA[>")
    return "<![CDATA[" .. safe .. "]]>"
end

local function formatFloat(n: number): string
    if n ~= n or n == math.huge or n == -math.huge then
        return "0"
    end
    return string.format("%.6g", n)
end

local function serializeCFrame(buf: {string}, propName: string, cf: CFrame)
    local x, y, z, r00, r01, r02, r10, r11, r12, r20, r21, r22 = cf:GetComponents()
    table.insert(buf, string.format('<CoordinateFrame name="%s">', propName))
    table.insert(buf, string.format("<X>%s</X><Y>%s</Y><Z>%s</Z>", formatFloat(x), formatFloat(y), formatFloat(z)))
    table.insert(buf, string.format("<R00>%s</R00><R01>%s</R01><R02>%s</R02>", formatFloat(r00), formatFloat(r01), formatFloat(r02)))
    table.insert(buf, string.format("<R10>%s</R10><R11>%s</R11><R12>%s</R12>", formatFloat(r10), formatFloat(r11), formatFloat(r12)))
    table.insert(buf, string.format("<R20>%s</R20><R21>%s</R21><R22>%s</R22>", formatFloat(r20), formatFloat(r21), formatFloat(r22)))
    table.insert(buf, "</CoordinateFrame>")
end

local function serializeVector3(buf: {string}, propName: string, v: Vector3)
    table.insert(buf, string.format(
        '<Vector3 name="%s"><X>%s</X><Y>%s</Y><Z>%s</Z></Vector3>',
        propName, formatFloat(v.X), formatFloat(v.Y), formatFloat(v.Z)
    ))
end

local function serializeVector2(buf: {string}, propName: string, v: Vector2)
    table.insert(buf, string.format(
        '<Vector2 name="%s"><X>%s</X><Y>%s</Y></Vector2>',
        propName, formatFloat(v.X), formatFloat(v.Y)
    ))
end

local function serializeColor3(buf: {string}, propName: string, c: Color3)
    table.insert(buf, string.format(
        '<Color3 name="%s"><R>%s</R><G>%s</G><B>%s</B></Color3>',
        propName, formatFloat(c.R), formatFloat(c.G), formatFloat(c.B)
    ))
end

local function serializeUDim2(buf: {string}, propName: string, u: UDim2)
    table.insert(buf, string.format(
        '<UDim2 name="%s"><XS>%s</XS><XO>%d</XO><YS>%s</YS><YO>%d</YO></UDim2>',
        propName, formatFloat(u.X.Scale), u.X.Offset, formatFloat(u.Y.Scale), u.Y.Offset
    ))
end

local function serializeUDim(buf: {string}, propName: string, u: UDim)
    table.insert(buf, string.format(
        '<UDim name="%s"><S>%s</S><O>%d</O></UDim>',
        propName, formatFloat(u.Scale), u.Offset
    ))
end

local function serializeRef(buf: {string}, propName: string, targetInst: Instance?, refMap: {[Instance]: string})
    if targetInst and refMap[targetInst] then
        table.insert(buf, string.format('<Ref name="%s">%s</Ref>', propName, refMap[targetInst]))
    else
        table.insert(buf, string.format('<Ref name="%s">null</Ref>', propName))
    end
end

local SUPPORTED_CLASSES = {
    -- Core Containers & 3D Parts
    Folder = true, Model = true, WorldModel = true, Configuration = true,
    Part = true, MeshPart = true, WedgePart = true, CornerWedgePart = true,
    TrussPart = true, SpawnLocation = true, Seat = true, VehicleSeat = true,
    UnionOperation = true, NegateOperation = true, Terrain = true, Camera = true,
    -- Appearance, Meshes & Textures
    SpecialMesh = true, BlockMesh = true, CylinderMesh = true,
    Decal = true, Texture = true, SurfaceAppearance = true, MaterialVariant = true,
    Shirt = true, Pants = true, ShirtGraphic = true, BodyColors = true, CharacterMesh = true,
    Accessory = true, Hat = true, Humanoid = true, HumanoidDescription = true,
    -- Lighting & Atmosphere
    PointLight = true, SpotLight = true, SurfaceLight = true,
    Atmosphere = true, Sky = true, BloomEffect = true, SunRaysEffect = true,
    ColorCorrectionEffect = true, DepthOfFieldEffect = true, BlurEffect = true,
    -- Particles, VFX & Highlights
    ParticleEmitter = true, Beam = true, Trail = true, Fire = true,
    Smoke = true, Sparkles = true, Highlight = true, SelectionBox = true,
    -- Physics, Attachments & Rigging
    Attachment = true, WeldConstraint = true, Motor6D = true, Weld = true, Snap = true,
    RopeConstraint = true, RodConstraint = true, SpringConstraint = true,
    HingeConstraint = true, AlignPosition = true, AlignOrientation = true,
    LinearVelocity = true, AngularVelocity = true, VectorForce = true,
    -- Interactive & Audio
    ProximityPrompt = true, ClickDetector = true, Dialog = true, DialogChoice = true,
    Sound = true, SoundGroup = true, ReverbSoundEffect = true, EqualizerSoundEffect = true,
    -- UI & HUD Suite
    ScreenGui = true, BillboardGui = true, SurfaceGui = true,
    Frame = true, ScrollingFrame = true, CanvasGroup = true, ViewportFrame = true,
    TextLabel = true, TextButton = true, TextBox = true,
    ImageLabel = true, ImageButton = true, VideoFrame = true,
    UICorner = true, UIStroke = true, UIGradient = true, UIPadding = true,
    UIListLayout = true, UIGridLayout = true, UITableLayout = true, UIPageLayout = true,
    UIScale = true, UIAspectRatioConstraint = true, UISizeConstraint = true, UITextSizeConstraint = true,
    -- Networking, Values, Scripts & Tools
    RemoteEvent = true, RemoteFunction = true, UnreliableRemoteEvent = true,
    BindableEvent = true, BindableFunction = true,
    IntValue = true, NumberValue = true, StringValue = true, BoolValue = true,
    ObjectValue = true, Color3Value = true, Vector3Value = true, CFrameValue = true,
    BrickColorValue = true, RayValue = true,
    LocalScript = true, ModuleScript = true, Script = true,
    Tool = true, HopperBin = true, Team = true,
    PlayerScripts = true, StarterPlayerScripts = true, StarterCharacterScripts = true,
}

-- ================================================================================
-- 8. REALISTIC STEALTH UI HUB WITH 3D GLOWING CROWNED SKULL EMBLEM
-- ================================================================================
local ScreenGui = Instance.new("ScreenGui")
ScreenGui.Name = HttpService:GenerateGUID(false):gsub("%-", "")
ScreenGui.ResetOnSpawn = false
ScreenGui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
ScreenGui.IgnoreGuiInset = true

if Env.protect_gui then
    pcall(Env.protect_gui, ScreenGui)
end

local guiMounted = false
if Env.gethui then
    local ok, parentGui = pcall(Env.gethui)
    if ok and parentGui then
        ScreenGui.Parent = parentGui
        guiMounted = true
    end
end
if not guiMounted then
    local ok = pcall(function()
        ScreenGui.Parent = CoreGui
    end)
    if not ok then
        local pGui = LocalPlayer:FindFirstChildOfClass("PlayerGui") or LocalPlayer:WaitForChild("PlayerGui", 5)
        if pGui then
            ScreenGui.Parent = pGui
        end
    end
end

-- Main Window Frame
local MainFrame = Instance.new("Frame")
MainFrame.Name = "MainContainer"
MainFrame.Size = UDim2.new(0, 640, 0, 446)
MainFrame.Position = UDim2.new(0.5, -320, 0.5, -223)
MainFrame.BackgroundColor3 = Color3.fromRGB(13, 16, 22)
MainFrame.BorderSizePixel = 0
MainFrame.ClipsDescendants = true
MainFrame.Parent = ScreenGui

Instance.new("UICorner", MainFrame).CornerRadius = UDim.new(0, 12)
local MainStroke = Instance.new("UIStroke")
MainStroke.Color = Color3.fromRGB(68, 58, 36)
MainStroke.Thickness = 1.4
MainStroke.Parent = MainFrame

-- Top Header Bar
local TopBar = Instance.new("Frame")
TopBar.Name = "TopBar"
TopBar.Size = UDim2.new(1, 0, 0, 50)
TopBar.BackgroundColor3 = Color3.fromRGB(18, 22, 31)
TopBar.BorderSizePixel = 0
TopBar.Parent = MainFrame
Instance.new("UICorner", TopBar).CornerRadius = UDim.new(0, 12)

local TopCover = Instance.new("Frame")
TopCover.Size = UDim2.new(1, 0, 0, 12)
TopCover.Position = UDim2.new(0, 0, 1, -12)
TopCover.BackgroundColor3 = Color3.fromRGB(18, 22, 31)
TopCover.BorderSizePixel = 0
TopCover.Parent = TopBar

-- ================================================================================
-- 3D GLOWING CROWNED SKULL EMBLEM (LOGO TENGKORAK 3D BERKILAU ADA MAHKOTANYA)
-- ================================================================================
local function createCrownedSkullLogo3D(parent: Instance, sizePx: number, pos: UDim2): Frame
    local holder = Instance.new("Frame")
    holder.Name = "CrownedSkull3D"
    holder.Size = UDim2.new(0, sizePx, 0, sizePx)
    holder.Position = pos
    holder.BackgroundColor3 = Color3.fromRGB(22, 26, 38)
    holder.BorderSizePixel = 0
    holder.Parent = parent
    Instance.new("UICorner", holder).CornerRadius = UDim.new(0, 10)

    local goldRing = Instance.new("UIStroke")
    goldRing.Color = Color3.fromRGB(255, 205, 65)
    goldRing.Thickness = 1.6
    goldRing.Parent = holder

    -- Shimmering metallic gold gradient aura (pcall-guarded for universal compatibility)
    local ringGrad: UIGradient? = nil
    pcall(function()
        local g = Instance.new("UIGradient")
        g.Color = ColorSequence.new({
            ColorSequenceKeypoint.new(0.0, Color3.fromRGB(255, 235, 130)),
            ColorSequenceKeypoint.new(0.5, Color3.fromRGB(255, 165, 30)),
            ColorSequenceKeypoint.new(1.0, Color3.fromRGB(120, 225, 255)),
        })
        g.Parent = goldRing
        ringGrad = g
    end)

    local vp = Instance.new("ViewportFrame")
    vp.Size = UDim2.new(1, -2, 1, -2)
    vp.Position = UDim2.new(0, 1, 0, 1)
    vp.BackgroundTransparency = 1
    vp.Ambient = Color3.fromRGB(185, 195, 220)
    vp.LightColor = Color3.fromRGB(255, 242, 200)
    vp.LightDirection = Vector3.new(-0.4, -0.8, -0.8)
    vp.Parent = holder

    local world = Instance.new("WorldModel")
    world.Parent = vp

    local cam = Instance.new("Camera")
    cam.FieldOfView = 36
    cam.CFrame = CFrame.lookAt(Vector3.new(0, 0.28, 4.6), Vector3.new(0, 0.14, 0))
    cam.Parent = vp
    vp.CurrentCamera = cam

    local skullRig = Instance.new("Model")
    skullRig.Name = "CrownedSkullModel"
    skullRig.Parent = world

    local function makePart(size: Vector3, cf: CFrame, color: Color3, mat: Enum.Material, shape: Enum.PartType?, refl: number?): Part
        local p = Instance.new("Part")
        p.Anchored = true
        p.CanCollide = false
        p.Size = size
        p.CFrame = cf
        p.Color = color
        p.Material = mat
        p.Reflectance = refl or 0.25
        if shape then
            p.Shape = shape
        end
        p.Parent = skullRig
        return p
    end

    local boneWhite = Color3.fromRGB(242, 248, 255)
    local boneShade = Color3.fromRGB(195, 210, 232)
    local socketDark = Color3.fromRGB(14, 18, 28)
    local soulGlow = Color3.fromRGB(95, 238, 255)
    local crownGold = Color3.fromRGB(255, 204, 52)
    local crownBright = Color3.fromRGB(255, 240, 125)

    -- 1. 3D Cranium Dome
    makePart(Vector3.new(1.52, 1.38, 1.56), CFrame.new(0, 0.22, 0), boneWhite, Enum.Material.SmoothPlastic, Enum.PartType.Ball, 0.35)
    -- 2. Cheekbones (Left & Right Zygomatic Arches)
    makePart(Vector3.new(0.54, 0.42, 0.56), CFrame.new(-0.48, -0.18, 0.36) * CFrame.Angles(0, 0.25, -0.15), boneShade, Enum.Material.SmoothPlastic, Enum.PartType.Ball, 0.3)
    makePart(Vector3.new(0.54, 0.42, 0.56), CFrame.new(0.48, -0.18, 0.36) * CFrame.Angles(0, -0.25, 0.15), boneShade, Enum.Material.SmoothPlastic, Enum.PartType.Ball, 0.3)
    -- 3. Upper Maxilla & Lower Mandible Jaw
    makePart(Vector3.new(0.86, 0.34, 0.72), CFrame.new(0, -0.42, 0.28), boneWhite, Enum.Material.SmoothPlastic, Enum.PartType.Block, 0.25)
    makePart(Vector3.new(0.74, 0.26, 0.64), CFrame.new(0, -0.68, 0.22), boneShade, Enum.Material.SmoothPlastic, Enum.PartType.Block, 0.25)
    -- 4. Sculpted Glowing Teeth Row
    for tx = -0.24, 0.24, 0.16 do
        makePart(Vector3.new(0.11, 0.16, 0.12), CFrame.new(tx, -0.56, 0.62), crownBright, Enum.Material.Neon, Enum.PartType.Block, 0.1)
    end
    -- 5. Eye Sockets + Glowing Soul Cores
    makePart(Vector3.new(0.40, 0.36, 0.28), CFrame.new(-0.30, 0.04, 0.62), socketDark, Enum.Material.SmoothPlastic, Enum.PartType.Ball, 0)
    makePart(Vector3.new(0.40, 0.36, 0.28), CFrame.new(0.30, 0.04, 0.62), socketDark, Enum.Material.SmoothPlastic, Enum.PartType.Ball, 0)
    makePart(Vector3.new(0.19, 0.19, 0.19), CFrame.new(-0.30, 0.04, 0.72), soulGlow, Enum.Material.Neon, Enum.PartType.Ball, 0)
    makePart(Vector3.new(0.19, 0.19, 0.19), CFrame.new(0.30, 0.04, 0.72), soulGlow, Enum.Material.Neon, Enum.PartType.Ball, 0)
    -- 6. Nasal Cavity
    makePart(Vector3.new(0.20, 0.24, 0.22), CFrame.new(0, -0.20, 0.70), socketDark, Enum.Material.SmoothPlastic, Enum.PartType.Ball, 0)

    -- 7. Royal 3D Golden Crown (Mahkota Emas Berkilau)
    local crownBaseY = 0.86
    makePart(Vector3.new(0.22, 1.06, 1.06), CFrame.new(0, crownBaseY, 0) * CFrame.Angles(0, 0, math.rad(90)), crownGold, Enum.Material.Neon, Enum.PartType.Cylinder, 0.4)
    local spikeAngles = { -0.52, -0.26, 0, 0.26, 0.52 }
    local gemColors = {
        Color3.fromRGB(255, 60, 95),
        Color3.fromRGB(60, 240, 175),
        Color3.fromRGB(255, 245, 130),
        Color3.fromRGB(70, 200, 255),
        Color3.fromRGB(255, 60, 95),
    }
    for idx, ang in ipairs(spikeAngles) do
        local sx = math.sin(ang) * 0.44
        local sz = math.cos(ang) * 0.44
        local height = (idx == 3) and 0.46 or 0.35
        makePart(
            Vector3.new(0.16, height, 0.16),
            CFrame.new(sx, crownBaseY + height * 0.55, sz) * CFrame.Angles(-0.18, -ang, 0),
            crownGold,
            Enum.Material.Neon,
            Enum.PartType.Block,
            0.45
        )
        makePart(
            Vector3.new(0.17, 0.17, 0.17),
            CFrame.new(sx * 1.08, crownBaseY + height + 0.09, sz * 1.08),
            gemColors[idx],
            Enum.Material.Neon,
            Enum.PartType.Ball,
            0.2
        )
    end

    -- Sparkling Star Glints Overlay (✦)
    local Sparkle1 = Instance.new("TextLabel")
    Sparkle1.Size = UDim2.new(0, 14, 0, 14)
    Sparkle1.Position = UDim2.new(1, -14, 0, 1)
    Sparkle1.BackgroundTransparency = 1
    Sparkle1.Font = Enum.Font.GothamBold
    Sparkle1.Text = "✦"
    Sparkle1.TextColor3 = Color3.fromRGB(255, 236, 115)
    Sparkle1.TextSize = 12
    Sparkle1.Parent = holder

    local Sparkle2 = Instance.new("TextLabel")
    Sparkle2.Size = UDim2.new(0, 12, 0, 12)
    Sparkle2.Position = UDim2.new(0, 2, 1, -13)
    Sparkle2.BackgroundTransparency = 1
    Sparkle2.Font = Enum.Font.GothamBold
    Sparkle2.Text = "✦"
    Sparkle2.TextColor3 = Color3.fromRGB(115, 230, 255)
    Sparkle2.TextSize = 10
    Sparkle2.Parent = holder

    -- Smooth 3D Turntable + Sparkle Shimmer Loop
    local startTime = os.clock()
    trackConn(RunService.RenderStepped:Connect(function()
        if not holder.Visible or not MainFrame.Visible then return end
        local t = os.clock() - startTime
        local yaw = math.sin(t * 1.5) * 0.48
        local bob = math.sin(t * 2.4) * 0.04
        cam.CFrame = CFrame.lookAt(
            Vector3.new(math.sin(yaw) * 4.6, 0.30 + bob, math.cos(yaw) * 4.6),
            Vector3.new(0, 0.14, 0)
        )
        if ringGrad then
            ringGrad.Rotation = (t * 85) % 360
        end
        Sparkle1.TextTransparency = 0.15 + 0.65 * math.abs(math.sin(t * 3.2))
        Sparkle2.TextTransparency = 0.15 + 0.65 * math.abs(math.cos(t * 2.7))
    end))

    return holder
end

-- Mount 3D Crowned Skull Logo on TopBar
createCrownedSkullLogo3D(TopBar, 38, UDim2.new(0, 10, 0.5, -19))

local TitleLabel = Instance.new("TextLabel")
TitleLabel.Size = UDim2.new(0, 295, 0, 22)
TitleLabel.Position = UDim2.new(0, 56, 0, 6)
TitleLabel.BackgroundTransparency = 1
TitleLabel.Font = Enum.Font.GothamBold
TitleLabel.Text = "BimSakSin Hub (Remote-Copy)"
TitleLabel.TextColor3 = Color3.fromRGB(255, 238, 175)
TitleLabel.TextSize = 15
TitleLabel.TextXAlignment = Enum.TextXAlignment.Left
TitleLabel.Parent = TopBar

local SubHeaderLabel = Instance.new("TextLabel")
SubHeaderLabel.Size = UDim2.new(0, 295, 0, 16)
SubHeaderLabel.Position = UDim2.new(0, 56, 0, 27)
SubHeaderLabel.BackgroundTransparency = 1
SubHeaderLabel.Font = Enum.Font.Gotham
SubHeaderLabel.Text = "All-in-One Studio .RBXLX • AI Script Unlocker v6.1"
SubHeaderLabel.TextColor3 = Color3.fromRGB(145, 175, 210)
SubHeaderLabel.TextSize = 10
SubHeaderLabel.TextXAlignment = Enum.TextXAlignment.Left
SubHeaderLabel.Parent = TopBar

local AIBadge = Instance.new("TextLabel")
AIBadge.Size = UDim2.new(0, 82, 0, 22)
AIBadge.Position = UDim2.new(1, -264, 0.5, -11)
AIBadge.BackgroundColor3 = Color3.fromRGB(38, 34, 22)
AIBadge.Font = Enum.Font.GothamBold
AIBadge.Text = "👑 AI AIO"
AIBadge.TextColor3 = Color3.fromRGB(255, 215, 85)
AIBadge.TextSize = 10
AIBadge.Parent = TopBar
Instance.new("UICorner", AIBadge).CornerRadius = UDim.new(0, 6)

local StealthBadge = Instance.new("TextLabel")
StealthBadge.Size = UDim2.new(0, 96, 0, 22)
StealthBadge.Position = UDim2.new(1, -174, 0.5, -11)
StealthBadge.BackgroundColor3 = Color3.fromRGB(18, 48, 40)
StealthBadge.Font = Enum.Font.GothamSemibold
StealthBadge.Text = "GHOST STEALTH"
StealthBadge.TextColor3 = Color3.fromRGB(65, 240, 175)
StealthBadge.TextSize = 10
StealthBadge.Parent = TopBar
Instance.new("UICorner", StealthBadge).CornerRadius = UDim.new(0, 6)

local MinBtn = Instance.new("TextButton")
MinBtn.Size = UDim2.new(0, 28, 0, 28)
MinBtn.Position = UDim2.new(1, -68, 0.5, -14)
MinBtn.BackgroundColor3 = Color3.fromRGB(30, 36, 48)
MinBtn.Font = Enum.Font.GothamBold
MinBtn.Text = "—"
MinBtn.TextColor3 = Color3.fromRGB(200, 210, 225)
MinBtn.TextSize = 13
MinBtn.Parent = TopBar
Instance.new("UICorner", MinBtn).CornerRadius = UDim.new(0, 6)

local CloseBtn = Instance.new("TextButton")
CloseBtn.Size = UDim2.new(0, 28, 0, 28)
CloseBtn.Position = UDim2.new(1, -34, 0.5, -14)
CloseBtn.BackgroundColor3 = Color3.fromRGB(58, 26, 32)
CloseBtn.Font = Enum.Font.GothamBold
CloseBtn.Text = "✕"
CloseBtn.TextColor3 = Color3.fromRGB(255, 110, 120)
CloseBtn.TextSize = 13
CloseBtn.Parent = TopBar
Instance.new("UICorner", CloseBtn).CornerRadius = UDim.new(0, 6)

-- Smooth Dragging Controller
do
    local dragging = false
    local dragStart, startPos
    trackConn(TopBar.InputBegan:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
            dragging = true
            dragStart = input.Position
            startPos = MainFrame.Position
        end
    end))
    trackConn(UserInputService.InputChanged:Connect(function(input)
        if dragging and (input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch) then
            local delta = input.Position - dragStart
            MainFrame.Position = UDim2.new(
                startPos.X.Scale,
                startPos.X.Offset + delta.X,
                startPos.Y.Scale,
                startPos.Y.Offset + delta.Y
            )
        end
    end))
    trackConn(UserInputService.InputEnded:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
            dragging = false
        end
    end))
end

-- Left Sidebar Navigation
local Sidebar = Instance.new("Frame")
Sidebar.Size = UDim2.new(0, 154, 1, -50)
Sidebar.Position = UDim2.new(0, 0, 0, 50)
Sidebar.BackgroundColor3 = Color3.fromRGB(16, 19, 27)
Sidebar.BorderSizePixel = 0
Sidebar.Parent = MainFrame

local SideList = Instance.new("UIListLayout")
SideList.Padding = UDim.new(0, 6)
SideList.SortOrder = Enum.SortOrder.LayoutOrder
SideList.HorizontalAlignment = Enum.HorizontalAlignment.Center
SideList.Parent = Sidebar

local SidePad = Instance.new("UIPadding")
SidePad.PaddingTop = UDim.new(0, 12)
SidePad.Parent = Sidebar

-- Right Content Container
local ContentArea = Instance.new("Frame")
ContentArea.Size = UDim2.new(1, -162, 1, -58)
ContentArea.Position = UDim2.new(0, 158, 0, 54)
ContentArea.BackgroundTransparency = 1
ContentArea.Parent = MainFrame

local Pages = {}
local TabButtons = {}

local function createPage(tabKey: string): ScrollingFrame
    local page = Instance.new("ScrollingFrame")
    page.Name = tabKey .. "Page"
    page.Size = UDim2.new(1, 0, 1, 0)
    page.BackgroundTransparency = 1
    page.BorderSizePixel = 0
    page.ScrollBarThickness = 4
    page.ScrollBarImageColor3 = Color3.fromRGB(85, 78, 52)
    page.CanvasSize = UDim2.new(0, 0, 0, 0)
    page.AutomaticCanvasSize = Enum.AutomaticSize.Y
    page.Visible = (tabKey == State.ActiveTab)
    page.Parent = ContentArea

    local layout = Instance.new("UIListLayout")
    layout.Padding = UDim.new(0, 8)
    layout.SortOrder = Enum.SortOrder.LayoutOrder
    layout.Parent = page

    local pad = Instance.new("UIPadding")
    pad.PaddingTop = UDim.new(0, 4)
    pad.PaddingRight = UDim.new(0, 6)
    pad.PaddingBottom = UDim.new(0, 10)
    pad.Parent = page

    Pages[tabKey] = page
    return page
end

local function switchTab(tabKey: string)
    State.ActiveTab = tabKey
    for key, page in pairs(Pages) do
        page.Visible = (key == tabKey)
    end
    for key, btn in pairs(TabButtons) do
        local isSel = (key == tabKey)
        btn.BackgroundColor3 = isSel and Color3.fromRGB(44, 38, 24) or Color3.fromRGB(22, 26, 36)
        btn.TextColor3 = isSel and Color3.fromRGB(255, 220, 105) or Color3.fromRGB(168, 178, 195)
    end
end

local function addTabButton(tabKey: string, label: string, order: number)
    local btn = Instance.new("TextButton")
    btn.LayoutOrder = order
    btn.Size = UDim2.new(0, 136, 0, 34)
    btn.BackgroundColor3 = (tabKey == State.ActiveTab) and Color3.fromRGB(44, 38, 24) or Color3.fromRGB(22, 26, 36)
    btn.Font = Enum.Font.GothamSemibold
    btn.Text = label
    btn.TextColor3 = (tabKey == State.ActiveTab) and Color3.fromRGB(255, 220, 105) or Color3.fromRGB(168, 178, 195)
    btn.TextSize = 12
    btn.Parent = Sidebar
    Instance.new("UICorner", btn).CornerRadius = UDim.new(0, 8)
    TabButtons[tabKey] = btn
    trackConn(btn.MouseButton1Click:Connect(function()
        switchTab(tabKey)
    end))
end

addTabButton("RemoteCopy", "👑 Remote-Copy", 1)
addTabButton("AIScripts", "🤖 AI Script Unlocker", 2)
addTabButton("Scope", "🗂️ Studio Scope", 3)
addTabButton("Stealth", "👻 Ghost Anti-Detect", 4)
addTabButton("Logs", "📄 Log & Studio File", 5)

local PageMain = createPage("RemoteCopy")
local PageAI = createPage("AIScripts")
local PageScope = createPage("Scope")
local PageStealth = createPage("Stealth")
local PageLogs = createPage("Logs")

local function addSectionCard(parent: Instance, height: number): Frame
    local card = Instance.new("Frame")
    card.Size = UDim2.new(1, 0, 0, height)
    card.BackgroundColor3 = Color3.fromRGB(20, 24, 33)
    card.BorderSizePixel = 0
    card.Parent = parent
    Instance.new("UICorner", card).CornerRadius = UDim.new(0, 9)
    local st = Instance.new("UIStroke")
    st.Color = Color3.fromRGB(42, 46, 58)
    st.Thickness = 1
    st.Parent = card
    return card
end

local function addToggleRow(parent: Instance, title: string, desc: string, configKey: string, onChanged: ((boolean) -> ())?)
    local card = addSectionCard(parent, 48)
    local lbl = Instance.new("TextLabel")
    lbl.Size = UDim2.new(1, -72, 0, 20)
    lbl.Position = UDim2.new(0, 12, 0, 6)
    lbl.BackgroundTransparency = 1
    lbl.Font = Enum.Font.GothamSemibold
    lbl.Text = title
    lbl.TextColor3 = Color3.fromRGB(235, 240, 250)
    lbl.TextSize = 12
    lbl.TextXAlignment = Enum.TextXAlignment.Left
    lbl.Parent = card

    local sub = Instance.new("TextLabel")
    sub.Size = UDim2.new(1, -72, 0, 16)
    sub.Position = UDim2.new(0, 12, 0, 26)
    sub.BackgroundTransparency = 1
    sub.Font = Enum.Font.Gotham
    sub.Text = desc
    sub.TextColor3 = Color3.fromRGB(136, 148, 168)
    sub.TextSize = 10
    sub.TextXAlignment = Enum.TextXAlignment.Left
    sub.Parent = card

    local pill = Instance.new("TextButton")
    pill.Size = UDim2.new(0, 46, 0, 24)
    pill.Position = UDim2.new(1, -58, 0.5, -12)
    pill.Text = ""
    pill.Parent = card
    Instance.new("UICorner", pill).CornerRadius = UDim.new(1, 0)

    local knob = Instance.new("Frame")
    knob.Size = UDim2.new(0, 18, 0, 18)
    knob.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
    knob.BorderSizePixel = 0
    knob.Parent = pill
    Instance.new("UICorner", knob).CornerRadius = UDim.new(1, 0)

    local function render()
        local active = Config[configKey] == true
        pill.BackgroundColor3 = active and Color3.fromRGB(215, 165, 38) or Color3.fromRGB(48, 56, 72)
        knob.Position = active and UDim2.new(1, -21, 0.5, -9) or UDim2.new(0, 3, 0.5, -9)
    end
    render()

    trackConn(pill.MouseButton1Click:Connect(function()
        local newVal = not (Config[configKey] == true)
        Config[configKey] = newVal
        render()
        saveConfig()
        if onChanged then
            onChanged(newVal)
        end
    end))
end

local logHistory = {}
local LogBox: TextLabel
local function appendLog(msg: string)
    local stamp = tostring(os.date("%H:%M:%S"))
    table.insert(logHistory, string.format("[%s] %s", stamp, msg))
    if #logHistory > 15 then
        table.remove(logHistory, 1)
    end
    if LogBox then
        LogBox.Text = table.concat(logHistory, "\n")
    end
end

-- ================================================================================
-- TAB 1: FULL STUDIO REMOTE-COPY DASHBOARD
-- ================================================================================
local placeId, placeName = getPlaceInfo()

local InfoCard = addSectionCard(PageMain, 74)
createCrownedSkullLogo3D(InfoCard, 56, UDim2.new(0, 10, 0.5, -28))

local PlaceHeader = Instance.new("TextLabel")
PlaceHeader.Size = UDim2.new(1, -82, 0, 22)
PlaceHeader.Position = UDim2.new(0, 74, 0, 8)
PlaceHeader.BackgroundTransparency = 1
PlaceHeader.Font = Enum.Font.GothamBold
PlaceHeader.Text = string.format("Target Map: %s (ID: %d)", placeName, placeId)
PlaceHeader.TextColor3 = Color3.fromRGB(255, 225, 115)
PlaceHeader.TextSize = 13
PlaceHeader.TextXAlignment = Enum.TextXAlignment.Left
PlaceHeader.Parent = InfoCard

local StatusSub = Instance.new("TextLabel")
StatusSub.Size = UDim2.new(1, -82, 0, 34)
StatusSub.Position = UDim2.new(0, 74, 0, 30)
StatusSub.BackgroundTransparency = 1
StatusSub.Font = Enum.Font.Gotham
StatusSub.Text = "Menyalin map 3D utuh, Referent/Weld, Attributes, Tags & membongkar seluruh script terkunci ke file .rbxlx siap Roblox Studio."
StatusSub.TextColor3 = Color3.fromRGB(168, 182, 204)
StatusSub.TextSize = 10
StatusSub.TextWrapped = true
StatusSub.TextXAlignment = Enum.TextXAlignment.Left
StatusSub.Parent = InfoCard

local ProgCard = addSectionCard(PageMain, 86)
local ProgLabel = Instance.new("TextLabel")
ProgLabel.Size = UDim2.new(1, -24, 0, 20)
ProgLabel.Position = UDim2.new(0, 12, 0, 8)
ProgLabel.BackgroundTransparency = 1
ProgLabel.Font = Enum.Font.GothamSemibold
ProgLabel.Text = "Status: Siap Eksekusi (0%)"
ProgLabel.TextColor3 = Color3.fromRGB(238, 244, 252)
ProgLabel.TextSize = 12
ProgLabel.TextXAlignment = Enum.TextXAlignment.Left
ProgLabel.Parent = ProgCard

local ProgBg = Instance.new("Frame")
ProgBg.Size = UDim2.new(1, -24, 0, 12)
ProgBg.Position = UDim2.new(0, 12, 0, 34)
ProgBg.BackgroundColor3 = Color3.fromRGB(30, 36, 48)
ProgBg.BorderSizePixel = 0
ProgBg.Parent = ProgCard
Instance.new("UICorner", ProgBg).CornerRadius = UDim.new(1, 0)

local ProgFill = Instance.new("Frame")
ProgFill.Size = UDim2.new(0, 0, 1, 0)
ProgFill.BackgroundColor3 = Color3.fromRGB(255, 202, 56)
ProgFill.BorderSizePixel = 0
ProgFill.Parent = ProgBg
Instance.new("UICorner", ProgFill).CornerRadius = UDim.new(1, 0)

local StatsRow = Instance.new("TextLabel")
StatsRow.Size = UDim2.new(1, -24, 0, 20)
StatsRow.Position = UDim2.new(0, 12, 0, 54)
StatsRow.BackgroundTransparency = 1
StatsRow.Font = Enum.Font.Gotham
StatsRow.Text = "Instances: 0  |  Parts: 0  |  Models: 0  |  Scripts: 0  |  Ukuran: 0 KB"
StatsRow.TextColor3 = Color3.fromRGB(148, 165, 188)
StatsRow.TextSize = 10
StatsRow.TextXAlignment = Enum.TextXAlignment.Left
StatsRow.Parent = ProgCard

local ActionRow = Instance.new("Frame")
ActionRow.Size = UDim2.new(1, 0, 0, 42)
ActionRow.BackgroundTransparency = 1
ActionRow.Parent = PageMain

local StartBtn = Instance.new("TextButton")
StartBtn.Size = UDim2.new(0.72, -4, 1, 0)
StartBtn.BackgroundColor3 = Color3.fromRGB(205, 152, 28)
StartBtn.Font = Enum.Font.GothamBold
StartBtn.Text = "👑 COPY FULL MAP + BONGKAR SEMUA SCRIPT (.RBXLX)"
StartBtn.TextColor3 = Color3.fromRGB(18, 20, 26)
StartBtn.TextSize = 11
StartBtn.Parent = ActionRow
Instance.new("UICorner", StartBtn).CornerRadius = UDim.new(0, 8)

local StopBtn = Instance.new("TextButton")
StopBtn.Size = UDim2.new(0.28, -4, 1, 0)
StopBtn.Position = UDim2.new(0.72, 8, 0, 0)
StopBtn.BackgroundColor3 = Color3.fromRGB(68, 34, 40)
StopBtn.Font = Enum.Font.GothamBold
StopBtn.Text = "■ STOP"
StopBtn.TextColor3 = Color3.fromRGB(255, 130, 140)
StopBtn.TextSize = 12
StopBtn.Parent = ActionRow
Instance.new("UICorner", StopBtn).CornerRadius = UDim.new(0, 8)

addToggleRow(
    PageMain,
    "Auto-Copy Otomatis Saat Masuk Map",
    "Langsung menyalin map utuh & seluruh script begitu masuk ke server baru",
    "AutoCopyOnJoin"
)

addToggleRow(
    PageMain,
    "Auto-Requeue Saat Teleport / Pindah Server",
    "Otomatis memuat ulang Hub jika file AIO disimpan di folder workspace/autoexec",
    "AutoRequeueTeleport",
    function(active)
        if active then
            registerTeleportPersistence()
            appendLog("Auto-Requeue Teleport diaktifkan.")
        end
    end
)

-- ================================================================================
-- TAB 2: AI PINTAR CERDAS PROFESIONAL (6-STAGE SCRIPT UNLOCKER)
-- ================================================================================
local AIHeaderCard = addSectionCard(PageAI, 88)
local AITitle = Instance.new("TextLabel")
AITitle.Size = UDim2.new(1, -24, 0, 20)
AITitle.Position = UDim2.new(0, 12, 0, 6)
AITitle.BackgroundTransparency = 1
AITitle.Font = Enum.Font.GothamBold
AITitle.Text = "🤖 BimSakSin AI Core — Pembobol & Pembaca Seluruh Script Map"
AITitle.TextColor3 = Color3.fromRGB(255, 222, 105)
AITitle.TextSize = 12
AITitle.TextXAlignment = Enum.TextXAlignment.Left
AITitle.Parent = AIHeaderCard

local AIScanBtn = Instance.new("TextButton")
AIScanBtn.Size = UDim2.new(0.35, -8, 0, 30)
AIScanBtn.Position = UDim2.new(0, 12, 0, 32)
AIScanBtn.BackgroundColor3 = Color3.fromRGB(36, 98, 168)
AIScanBtn.Font = Enum.Font.GothamBold
AIScanBtn.Text = "🔍 Scan Map + GC"
AIScanBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
AIScanBtn.TextSize = 10
AIScanBtn.Parent = AIHeaderCard
Instance.new("UICorner", AIScanBtn).CornerRadius = UDim.new(0, 7)

local AIUnlockAllBtn = Instance.new("TextButton")
AIUnlockAllBtn.Size = UDim2.new(0.33, -6, 0, 30)
AIUnlockAllBtn.Position = UDim2.new(0.35, 8, 0, 32)
AIUnlockAllBtn.BackgroundColor3 = Color3.fromRGB(185, 132, 24)
AIUnlockAllBtn.Font = Enum.Font.GothamBold
AIUnlockAllBtn.Text = "⚡ Bongkar Semua"
AIUnlockAllBtn.TextColor3 = Color3.fromRGB(18, 20, 26)
AIUnlockAllBtn.TextSize = 10
AIUnlockAllBtn.Parent = AIHeaderCard
Instance.new("UICorner", AIUnlockAllBtn).CornerRadius = UDim.new(0, 7)

local SearchBox = Instance.new("TextBox")
SearchBox.Size = UDim2.new(0.32, -14, 0, 30)
SearchBox.Position = UDim2.new(0.68, 6, 0, 32)
SearchBox.BackgroundColor3 = Color3.fromRGB(28, 34, 46)
SearchBox.Font = Enum.Font.Gotham
SearchBox.PlaceholderText = "Cari script..."
SearchBox.PlaceholderColor3 = Color3.fromRGB(120, 132, 152)
SearchBox.Text = ""
SearchBox.TextColor3 = Color3.fromRGB(235, 242, 252)
SearchBox.TextSize = 11
SearchBox.ClearTextOnFocus = false
SearchBox.Parent = AIHeaderCard
Instance.new("UICorner", SearchBox).CornerRadius = UDim.new(0, 7)

local AICountLabel = Instance.new("TextLabel")
AICountLabel.Size = UDim2.new(1, -24, 0, 16)
AICountLabel.Position = UDim2.new(0, 12, 0, 67)
AICountLabel.BackgroundTransparency = 1
AICountLabel.Font = Enum.Font.Gotham
AICountLabel.Text = "Total Script Terdeteksi: 0 (Services + Nil-Parent + Garbage Collector Closures)"
AICountLabel.TextColor3 = Color3.fromRGB(155, 175, 200)
AICountLabel.TextSize = 10
AICountLabel.TextXAlignment = Enum.TextXAlignment.Left
AICountLabel.Parent = AIHeaderCard

local ScriptListCard = addSectionCard(PageAI, 126)
local ScriptScroll = Instance.new("ScrollingFrame")
ScriptScroll.Size = UDim2.new(1, -12, 1, -12)
ScriptScroll.Position = UDim2.new(0, 6, 0, 6)
ScriptScroll.BackgroundTransparency = 1
ScriptScroll.BorderSizePixel = 0
ScriptScroll.ScrollBarThickness = 4
ScriptScroll.CanvasSize = UDim2.new(0, 0, 0, 0)
ScriptScroll.AutomaticCanvasSize = Enum.AutomaticSize.Y
ScriptScroll.Parent = ScriptListCard

local ScriptListLayout = Instance.new("UIListLayout")
ScriptListLayout.Padding = UDim.new(0, 4)
ScriptListLayout.SortOrder = Enum.SortOrder.LayoutOrder
ScriptListLayout.Parent = ScriptScroll

local AIViewerCard = addSectionCard(PageAI, 218)
local AIReportBox = Instance.new("TextLabel")
AIReportBox.Size = UDim2.new(1, -20, 0, 74)
AIReportBox.Position = UDim2.new(0, 10, 0, 6)
AIReportBox.BackgroundColor3 = Color3.fromRGB(15, 20, 30)
AIReportBox.Font = Enum.Font.Gotham
AIReportBox.Text = "🤖 AI Diagnostic: Klik script mana pun di daftar untuk dibongkar, didekompilasi, dan dianalisis."
AIReportBox.TextColor3 = Color3.fromRGB(130, 235, 190)
AIReportBox.TextSize = 10
AIReportBox.TextWrapped = true
AIReportBox.TextXAlignment = Enum.TextXAlignment.Left
AIReportBox.TextYAlignment = Enum.TextYAlignment.Top
AIReportBox.Parent = AIViewerCard
Instance.new("UICorner", AIReportBox).CornerRadius = UDim.new(0, 6)

local CodeScroll = Instance.new("ScrollingFrame")
CodeScroll.Size = UDim2.new(1, -20, 0, 94)
CodeScroll.Position = UDim2.new(0, 10, 0, 84)
CodeScroll.BackgroundColor3 = Color3.fromRGB(10, 13, 19)
CodeScroll.BorderSizePixel = 0
CodeScroll.ScrollBarThickness = 4
CodeScroll.CanvasSize = UDim2.new(0, 0, 0, 0)
CodeScroll.AutomaticCanvasSize = Enum.AutomaticSize.XY
CodeScroll.Parent = AIViewerCard
Instance.new("UICorner", CodeScroll).CornerRadius = UDim.new(0, 6)

local CodeViewerText = Instance.new("TextBox")
CodeViewerText.Size = UDim2.new(1, 0, 0, 94)
CodeViewerText.AutomaticSize = Enum.AutomaticSize.XY
CodeViewerText.BackgroundTransparency = 1
CodeViewerText.Font = Enum.Font.Code
CodeViewerText.MultiLine = true
CodeViewerText.TextWrapped = false
CodeViewerText.TextEditable = false
CodeViewerText.ClearTextOnFocus = false
CodeViewerText.Text = "-- Hasil pembongkaran kode sumber script akan tampil lengkap di sini..."
CodeViewerText.TextColor3 = Color3.fromRGB(224, 236, 250)
CodeViewerText.TextSize = 11
CodeViewerText.TextXAlignment = Enum.TextXAlignment.Left
CodeViewerText.TextYAlignment = Enum.TextYAlignment.Top
CodeViewerText.Parent = CodeScroll

local CopyScriptBtn = Instance.new("TextButton")
CopyScriptBtn.Size = UDim2.new(0.48, -6, 0, 26)
CopyScriptBtn.Position = UDim2.new(0, 10, 1, -32)
CopyScriptBtn.BackgroundColor3 = Color3.fromRGB(36, 56, 84)
CopyScriptBtn.Font = Enum.Font.GothamSemibold
CopyScriptBtn.Text = "📋 Copy Isi Script"
CopyScriptBtn.TextColor3 = Color3.fromRGB(145, 215, 255)
CopyScriptBtn.TextSize = 11
CopyScriptBtn.Parent = AIViewerCard
Instance.new("UICorner", CopyScriptBtn).CornerRadius = UDim.new(0, 6)

local SaveSingleScriptBtn = Instance.new("TextButton")
SaveSingleScriptBtn.Size = UDim2.new(0.52, -14, 0, 26)
SaveSingleScriptBtn.Position = UDim2.new(0.48, 4, 1, -32)
SaveSingleScriptBtn.BackgroundColor3 = Color3.fromRGB(34, 128, 92)
SaveSingleScriptBtn.Font = Enum.Font.GothamSemibold
SaveSingleScriptBtn.Text = "💾 Export Script ke .Lua"
SaveSingleScriptBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
SaveSingleScriptBtn.TextSize = 11
SaveSingleScriptBtn.Parent = AIViewerCard
Instance.new("UICorner", SaveSingleScriptBtn).CornerRadius = UDim.new(0, 6)

addToggleRow(PageAI, "AI Deep Garbage Collector (getgc) Script Harvester", "Menemukan script yang sudah dihapus/hancur namun masih aktif di memori Lua", "AIDeepGCScan")
addToggleRow(PageAI, "AI VM Closure, Upvalue & Bytecode Reconstructor", "Membongkar isi script terkunci dari constants, upvalues & bytecode biner", "AIBytecodeReconstruction")
addToggleRow(PageAI, "AI Smart Deobfuscator & Auto-Format Luau", "Terjemahkan string hex/desimal tersembunyi & rapikan kode satu baris", "AIAutoDeobfuscate")

local function renderScriptCatalog()
    for _, child in ipairs(ScriptScroll:GetChildren()) do
        if child:IsA("TextButton") then
            child:Destroy()
        end
    end

    local q = SearchBox.Text:lower()
    local shown = 0
    for idx, entry in ipairs(State.ScriptCatalog) do
        local matchQuery = (#q == 0)
            or entry.Name:lower():find(q, 1, true)
            or entry.FullPath:lower():find(q, 1, true)
            or entry.ClassName:lower():find(q, 1, true)
            or entry.OriginCategory:lower():find(q, 1, true)

        if matchQuery then
            shown += 1
            if shown <= 140 then
                local rowBtn = Instance.new("TextButton")
                rowBtn.LayoutOrder = idx
                rowBtn.Size = UDim2.new(1, -6, 0, 26)
                rowBtn.BackgroundColor3 = (State.SelectedScriptEntry == entry)
                    and Color3.fromRGB(48, 44, 28)
                    or Color3.fromRGB(25, 30, 41)
                rowBtn.Font = Enum.Font.Gotham
                local statusBadge = entry.CachedSource and "✓" or "•"
                local tag = entry.IsNilParented and "[NIL/GC]" or ("[" .. entry.ClassName .. "]")
                rowBtn.Text = string.format("  %s %s %s  —  %s", statusBadge, tag, entry.Name, entry.FullPath)
                rowBtn.TextColor3 = entry.IsNilParented
                    and Color3.fromRGB(255, 200, 105)
                    or Color3.fromRGB(220, 230, 246)
                rowBtn.TextSize = 10
                rowBtn.TextXAlignment = Enum.TextXAlignment.Left
                rowBtn.TextTruncate = Enum.TextTruncate.AtEnd
                rowBtn.Parent = ScriptScroll
                Instance.new("UICorner", rowBtn).CornerRadius = UDim.new(0, 5)

                trackConn(rowBtn.MouseButton1Click:Connect(function()
                    State.SelectedScriptEntry = entry
                    AIReportBox.Text = "⏳ AI sedang membongkar, mendekripsi & menganalisis: " .. entry.FullPath .. "..."
                    task.spawn(function()
                        local code, report, method = AICore.OpenScript(entry)
                        AIReportBox.Text = report
                        CodeViewerText.Text = code
                        appendLog(string.format("AI membuka '%s' via %s", entry.Name, method))
                        renderScriptCatalog()
                    end)
                end))
            end
        end
    end
    AICountLabel.Text = string.format("Total Script Map: %d | Ditampilkan: %d (Klik script untuk dibuka AI)", #State.ScriptCatalog, shown)
end

trackConn(AIScanBtn.MouseButton1Click:Connect(function()
    if State.IsScanningScripts then return end
    State.IsScanningScripts = true
    AIScanBtn.Text = "⏳ Memindai..."
    task.spawn(function()
        local list = scanAllScriptsInMap(function(_, status)
            AICountLabel.Text = status
        end)
        State.TotalScripts = #list
        renderScriptCatalog()
        appendLog(string.format("AI Scanner mendeteksi %d script (termasuk Nil & GC)!", #list))
        AIScanBtn.Text = "🔍 Scan Map + GC"
        State.IsScanningScripts = false
    end)
end))

trackConn(AIUnlockAllBtn.MouseButton1Click:Connect(function()
    if State.IsScanningScripts then return end
    State.IsScanningScripts = true
    AIUnlockAllBtn.Text = "⏳ Membongkar..."
    task.spawn(function()
        if #State.ScriptCatalog == 0 then
            scanAllScriptsInMap()
        end
        ensureFolders()
        local _, pName = getPlaceInfo()
        local outDir = string.format("%s/%s_Unlocked_%s", AI_EXPORT_FOLDER, pName, tostring(os.date("%H%M%S")))
        if Env.makefolder and Env.isfolder then
            pcall(function()
                if not Env.isfolder(outDir) then Env.makefolder(outDir) end
            end)
        end

        for i, entry in ipairs(State.ScriptCatalog) do
            local code, report = AICore.OpenScript(entry)
            if Env.writefile then
                local fname = string.format("%03d_%s_%s.lua", i, entry.ClassName, sanitizeFileName(entry.Name))
                pcall(Env.writefile, outDir .. "/" .. fname, string.format("--[[\n%s\nPath: %s\n]]\n\n%s", report, entry.FullPath, code))
            end
            if i % 6 == 0 then
                AICountLabel.Text = string.format("AI Membongkar & Mengekspor Script: %d / %d", i, #State.ScriptCatalog)
                task.wait()
            end
        end
        renderScriptCatalog()
        State.LastSavedFile = outDir
        appendLog(string.format("SELESAI: %d script dibongkar ke %s", #State.ScriptCatalog, outDir))
        AIUnlockAllBtn.Text = "⚡ Bongkar Semua"
        State.IsScanningScripts = false
    end)
end))

trackConn(SearchBox:GetPropertyChangedSignal("Text"):Connect(function()
    renderScriptCatalog()
end))

trackConn(CopyScriptBtn.MouseButton1Click:Connect(function()
    if Env.setclipboard and #CodeViewerText.Text > 0 then
        pcall(Env.setclipboard, CodeViewerText.Text)
        appendLog("Isi script disalin ke clipboard!")
    end
end))

trackConn(SaveSingleScriptBtn.MouseButton1Click:Connect(function()
    local entry = State.SelectedScriptEntry
    if not entry then
        appendLog("Pilih script terlebih dahulu untuk diekspor.")
        return
    end
    ensureFolders()
    local code = AICore.OpenScript(entry)
    local outPath = string.format("%s/%s_%s.lua", AI_EXPORT_FOLDER, entry.ClassName, sanitizeFileName(entry.Name))
    if Env.writefile then
        local ok = pcall(Env.writefile, outPath, code)
        if ok then
            State.LastSavedFile = outPath
            appendLog("Script diekspor ke: " .. outPath)
        end
    end
end))

-- ================================================================================
-- TAB 3: ROBLOX STUDIO SCOPE & FIDELITY SETTINGS
-- ================================================================================
addToggleRow(PageScope, "Salin Workspace 3D, Referent & Welds", "Menyalin Models, PrimaryPart, Parts, MeshParts, Welds, Beams & Particles", "IncludeWorkspace")
addToggleRow(PageScope, "Salin Terrain & Properti Air", "Menyalin WaterColor, WaterWaveSize, WaterReflectance & Decoration Terrain", "IncludeTerrain")
addToggleRow(PageScope, "Salin Lighting, Sky & Post-Processing", "Menyalin Atmosphere, Sky, SunRays, Bloom, ColorCorrection & pencahayaan", "IncludeLighting")
addToggleRow(PageScope, "Salin ReplicatedStorage & ReplicatedFirst", "Menyalin seluruh folder aset, Remotes & ModuleScript original", "IncludeReplicatedStorage")
addToggleRow(PageScope, "Salin StarterGui, StarterPack & StarterPlayer", "Menyalin antarmuka UI lengkap, Tools & StarterScripts tertata rapi", "IncludeStarterGui")
addToggleRow(PageScope, "Sertakan Studio Attributes & CollectionService Tags", "Menyimpan seluruh Custom Attributes & Tags ke format biner Roblox Studio", "SerializeAttributesAndTags")
addToggleRow(PageScope, "Sertakan Nil-Parent & GC Scripts di ServerStorage", "Menempatkan script tersembunyi ke folder rapi di dalam file .rbxlx", "IncludePlayerAndNilScripts")

-- ================================================================================
-- TAB 4: GHOST ANTI-DETECT & ANTI-FREEZE PROTECTION
-- ================================================================================
addToggleRow(PageStealth, "Ghost Stealth Container (gethui + Random GUID)", "Menyembunyikan UI & session token dari pemindaian _G dan CoreGui", "StealthMode")
addToggleRow(PageStealth, "Hybrid Native saveinstance() Mode", "Gunakan fungsi native executor jika diinginkan, atau Studio Serializer v6", "PreferNativeSaveInstance")

local PerfCard = addSectionCard(PageStealth, 102)
local PerfTitle = Instance.new("TextLabel")
PerfTitle.Size = UDim2.new(1, -24, 0, 20)
PerfTitle.Position = UDim2.new(0, 12, 0, 8)
PerfTitle.BackgroundTransparency = 1
PerfTitle.Font = Enum.Font.GothamSemibold
PerfTitle.Text = "Arsitektur Keamanan Ghost Stealth & All-in-One v6.1:"
PerfTitle.TextColor3 = Color3.fromRGB(255, 220, 105)
PerfTitle.TextSize = 12
PerfTitle.TextXAlignment = Enum.TextXAlignment.Left
PerfTitle.Parent = PerfCard

local PerfDesc = Instance.new("TextLabel")
PerfDesc.Size = UDim2.new(1, -24, 0, 68)
PerfDesc.Position = UDim2.new(0, 12, 0, 28)
PerfDesc.BackgroundTransparency = 1
PerfDesc.Font = Enum.Font.Gotham
PerfDesc.Text = "• Single-File All-in-One: Auto-Loader, Teleport Re-Queue, 3D Skull & AI Core dalam 1 file.\n• Zero _G / shared Leak: Tidak meninggalkan jejak variabel global yang bisa dipindai pemilik map.\n• Zero Console & Error Leak: Tanpa print/warn dan 100% pcall-isolated dari ScriptContext.Error.\n• 6ms Frame-Budget Engine: Menjaga FPS tetap 60 FPS agar detektor lag-spike tidak pernah aktif."
PerfDesc.TextColor3 = Color3.fromRGB(168, 182, 204)
PerfDesc.TextSize = 10
PerfDesc.TextWrapped = true
PerfDesc.TextXAlignment = Enum.TextXAlignment.Left
PerfDesc.Parent = PerfCard

-- ================================================================================
-- TAB 5: LOG & ROBLOX STUDIO FILE PATH
-- ================================================================================
local LogCard = addSectionCard(PageLogs, 250)
LogBox = Instance.new("TextLabel")
LogBox.Size = UDim2.new(1, -20, 1, -20)
LogBox.Position = UDim2.new(0, 10, 0, 10)
LogBox.BackgroundTransparency = 1
LogBox.Font = Enum.Font.Code
LogBox.Text = "[BimSakSin Hub AIO v6.1] Siap. Tekan RightShift untuk sembunyikan/tampilkan panel."
LogBox.TextColor3 = Color3.fromRGB(215, 232, 210)
LogBox.TextSize = 11
LogBox.TextWrapped = true
LogBox.TextXAlignment = Enum.TextXAlignment.Left
LogBox.TextYAlignment = Enum.TextYAlignment.Top
LogBox.Parent = LogCard

local CopyPathBtn = Instance.new("TextButton")
CopyPathBtn.Size = UDim2.new(1, 0, 0, 34)
CopyPathBtn.BackgroundColor3 = Color3.fromRGB(44, 38, 24)
CopyPathBtn.Font = Enum.Font.GothamSemibold
CopyPathBtn.Text = "📋 Salin Lokasi File .RBXLX Studio ke Clipboard"
CopyPathBtn.TextColor3 = Color3.fromRGB(255, 220, 105)
CopyPathBtn.TextSize = 12
CopyPathBtn.Parent = PageLogs
Instance.new("UICorner", CopyPathBtn).CornerRadius = UDim.new(0, 8)

trackConn(CopyPathBtn.MouseButton1Click:Connect(function()
    if Env.setclipboard then
        pcall(Env.setclipboard, State.LastSavedFile)
        appendLog("Path file Studio disalin: " .. State.LastSavedFile)
    else
        appendLog("Lokasi file: " .. State.LastSavedFile)
    end
end))

-- ================================================================================
-- 9. CORE TWO-PASS STUDIO .RBXLX & WHOLE-MAP SCRIPT ENGINE
-- ================================================================================
local function updateDashboard(pct: number, statusText: string)
    local clamped = math.clamp(pct, 0, 1)
    ProgLabel.Text = string.format("Status: %s (%d%%)", statusText, math.floor(clamped * 100))
    ProgFill.Size = UDim2.new(clamped, 0, 1, 0)
    StatsRow.Text = string.format(
        "Instances: %d  |  Parts: %d  |  Models: %d  |  Scripts: %d  |  Ukuran: %.1f KB",
        State.TotalScanned,
        State.TotalParts,
        State.TotalModels,
        State.TotalScripts,
        State.TotalBytes / 1024
    )
end

local function serializeSingleInstanceProperties(
    xmlBuf: {string},
    inst: Instance,
    refMap: {[Instance]: string},
    scriptLookup: {[Instance]: ScriptEntry}
)
    table.insert(xmlBuf, string.format('<string name="Name">%s</string>', escapeXml(inst.Name)))

    -- Serialize Custom Attributes & CollectionService Tags for authentic Roblox Studio fidelity
    if Config.SerializeAttributesAndTags then
        local attrB64 = serializeAttributesBinary(inst)
        if attrB64 then
            table.insert(xmlBuf, string.format('<BinaryString name="AttributesSerialize">%s</BinaryString>', attrB64))
        end
        local tagsB64 = serializeTagsBinary(inst)
        if tagsB64 then
            table.insert(xmlBuf, string.format('<BinaryString name="Tags">%s</BinaryString>', tagsB64))
        end
    end

    pcall(function()
        if inst:IsA("Workspace") then
            table.insert(xmlBuf, string.format("<float name=\"Gravity\">%s</float>", formatFloat(inst.Gravity)))
            table.insert(xmlBuf, string.format("<float name=\"FallenPartsDestroyHeight\">%s</float>", formatFloat(inst.FallenPartsDestroyHeight)))
            table.insert(xmlBuf, string.format("<bool name=\"StreamingEnabled\">%s</bool>", tostring(inst.StreamingEnabled)))
        elseif inst:IsA("Terrain") and Config.IncludeTerrain then
            serializeColor3(xmlBuf, "WaterColor", inst.WaterColor)
            table.insert(xmlBuf, string.format("<float name=\"WaterReflectance\">%s</float>", formatFloat(inst.WaterReflectance)))
            table.insert(xmlBuf, string.format("<float name=\"WaterTransparency\">%s</float>", formatFloat(inst.WaterTransparency)))
            table.insert(xmlBuf, string.format("<float name=\"WaterWaveSize\">%s</float>", formatFloat(inst.WaterWaveSize)))
            table.insert(xmlBuf, string.format("<float name=\"WaterWaveSpeed\">%s</float>", formatFloat(inst.WaterWaveSpeed)))
            pcall(function()
                table.insert(xmlBuf, string.format("<bool name=\"Decoration\">%s</bool>", tostring((inst :: any).Decoration)))
            end)
        elseif inst:IsA("Camera") then
            serializeCFrame(xmlBuf, "CFrame", inst.CFrame)
            serializeCFrame(xmlBuf, "Focus", inst.Focus)
            table.insert(xmlBuf, string.format("<float name=\"FieldOfView\">%s</float>", formatFloat(inst.FieldOfView)))
        elseif inst:IsA("Model") then
            State.TotalModels += 1
            local pivotOk, pivotCf = pcall(function() return inst:GetPivot() end)
            if pivotOk and typeof(pivotCf) == "CFrame" then
                serializeCFrame(xmlBuf, "WorldPivot", pivotCf)
            end
            serializeRef(xmlBuf, "PrimaryPart", inst.PrimaryPart, refMap)
        elseif inst:IsA("BasePart") then
            State.TotalParts += 1
            table.insert(xmlBuf, string.format("<bool name=\"Anchored\">%s</bool>", tostring(inst.Anchored)))
            table.insert(xmlBuf, string.format("<bool name=\"CanCollide\">%s</bool>", tostring(inst.CanCollide)))
            table.insert(xmlBuf, string.format("<bool name=\"CanTouch\">%s</bool>", tostring(inst.CanTouch)))
            table.insert(xmlBuf, string.format("<bool name=\"CanQuery\">%s</bool>", tostring(inst.CanQuery)))
            table.insert(xmlBuf, string.format("<bool name=\"CastShadow\">%s</bool>", tostring(inst.CastShadow)))
            table.insert(xmlBuf, string.format("<bool name=\"Massless\">%s</bool>", tostring(inst.Massless)))
            table.insert(xmlBuf, string.format("<int name=\"RootPriority\">%d</int>", inst.RootPriority))
            serializeColor3(xmlBuf, "Color3", inst.Color)
            table.insert(xmlBuf, string.format("<token name=\"Material\">%d</token>", inst.Material.Value))
            if #inst.MaterialVariant > 0 then
                table.insert(xmlBuf, string.format('<string name="MaterialVariant">%s</string>', escapeXml(inst.MaterialVariant)))
            end
            serializeCFrame(xmlBuf, "CFrame", inst.CFrame)
            serializeVector3(xmlBuf, "size", inst.Size)
            table.insert(xmlBuf, string.format("<float name=\"Transparency\">%s</float>", formatFloat(inst.Transparency)))
            table.insert(xmlBuf, string.format("<float name=\"Reflectance\">%s</float>", formatFloat(inst.Reflectance)))
            table.insert(xmlBuf, string.format("<token name=\"TopSurface\">%d</token>", inst.TopSurface.Value))
            table.insert(xmlBuf, string.format("<token name=\"BottomSurface\">%d</token>", inst.BottomSurface.Value))

            if inst:IsA("Part") then
                table.insert(xmlBuf, string.format("<token name=\"Shape\">%d</token>", inst.Shape.Value))
            elseif inst:IsA("MeshPart") then
                table.insert(xmlBuf, string.format('<Content name="MeshId"><url>%s</url></Content>', escapeXml(inst.MeshId)))
                table.insert(xmlBuf, string.format('<Content name="TextureID"><url>%s</url></Content>', escapeXml(inst.TextureID)))
                table.insert(xmlBuf, string.format("<bool name=\"DoubleSided\">%s</bool>", tostring(inst.DoubleSided)))
                table.insert(xmlBuf, string.format("<token name=\"CollisionFidelity\">%d</token>", inst.CollisionFidelity.Value))
                table.insert(xmlBuf, string.format("<token name=\"RenderFidelity\">%d</token>", inst.RenderFidelity.Value))
            elseif inst:IsA("SpawnLocation") then
                table.insert(xmlBuf, string.format("<bool name=\"Neutral\">%s</bool>", tostring(inst.Neutral)))
                table.insert(xmlBuf, string.format("<int name=\"TeamColor\">%d</int>", inst.TeamColor.Number))
                table.insert(xmlBuf, string.format("<float name=\"Duration\">%s</float>", formatFloat(inst.Duration)))
            elseif inst:IsA("VehicleSeat") then
                table.insert(xmlBuf, string.format("<float name=\"MaxSpeed\">%s</float>", formatFloat(inst.MaxSpeed)))
                table.insert(xmlBuf, string.format("<float name=\"Torque\">%s</float>", formatFloat(inst.Torque)))
                table.insert(xmlBuf, string.format("<float name=\"TurnSpeed\">%s</float>", formatFloat(inst.TurnSpeed)))
            end
        elseif inst:IsA("SpecialMesh") then
            table.insert(xmlBuf, string.format('<Content name="MeshId"><url>%s</url></Content>', escapeXml(inst.MeshId)))
            table.insert(xmlBuf, string.format('<Content name="TextureId"><url>%s</url></Content>', escapeXml(inst.TextureId)))
            serializeVector3(xmlBuf, "Scale", inst.Scale)
            serializeVector3(xmlBuf, "Offset", inst.Offset)
            table.insert(xmlBuf, string.format("<token name=\"MeshType\">%d</token>", inst.MeshType.Value))
        elseif inst:IsA("SurfaceAppearance") then
            table.insert(xmlBuf, string.format('<Content name="ColorMap"><url>%s</url></Content>', escapeXml(inst.ColorMap)))
            table.insert(xmlBuf, string.format('<Content name="MetalnessMap"><url>%s</url></Content>', escapeXml(inst.MetalnessMap)))
            table.insert(xmlBuf, string.format('<Content name="NormalMap"><url>%s</url></Content>', escapeXml(inst.NormalMap)))
            table.insert(xmlBuf, string.format('<Content name="RoughnessMap"><url>%s</url></Content>', escapeXml(inst.RoughnessMap)))
            table.insert(xmlBuf, string.format("<token name=\"AlphaMode\">%d</token>", inst.AlphaMode.Value))
        elseif inst:IsA("Decal") or inst:IsA("Texture") then
            table.insert(xmlBuf, string.format('<Content name="Texture"><url>%s</url></Content>', escapeXml(inst.Texture)))
            table.insert(xmlBuf, string.format("<float name=\"Transparency\">%s</float>", formatFloat(inst.Transparency)))
            table.insert(xmlBuf, string.format("<token name=\"Face\">%d</token>", inst.Face.Value))
            serializeColor3(xmlBuf, "Color3", inst.Color3)
            if inst:IsA("Texture") then
                table.insert(xmlBuf, string.format("<float name=\"StudsPerTileU\">%s</float>", formatFloat(inst.StudsPerTileU)))
                table.insert(xmlBuf, string.format("<float name=\"StudsPerTileV\">%s</float>", formatFloat(inst.StudsPerTileV)))
                table.insert(xmlBuf, string.format("<float name=\"OffsetStudsU\">%s</float>", formatFloat(inst.OffsetStudsU)))
                table.insert(xmlBuf, string.format("<float name=\"OffsetStudsV\">%s</float>", formatFloat(inst.OffsetStudsV)))
            end
        elseif inst:IsA("Attachment") then
            serializeCFrame(xmlBuf, "CFrame", inst.CFrame)
            table.insert(xmlBuf, string.format("<bool name=\"Visible\">%s</bool>", tostring(inst.Visible)))
        elseif inst:IsA("WeldConstraint") then
            serializeRef(xmlBuf, "Part0", inst.Part0, refMap)
            serializeRef(xmlBuf, "Part1", inst.Part1, refMap)
            table.insert(xmlBuf, string.format("<bool name=\"Enabled\">%s</bool>", tostring(inst.Enabled)))
        elseif inst:IsA("JointInstance") then
            serializeRef(xmlBuf, "Part0", inst.Part0, refMap)
            serializeRef(xmlBuf, "Part1", inst.Part1, refMap)
            serializeCFrame(xmlBuf, "C0", inst.C0)
            serializeCFrame(xmlBuf, "C1", inst.C1)
        elseif inst:IsA("Beam") or inst:IsA("Trail") then
            serializeRef(xmlBuf, "Attachment0", inst.Attachment0, refMap)
            serializeRef(xmlBuf, "Attachment1", inst.Attachment1, refMap)
            table.insert(xmlBuf, string.format("<bool name=\"Enabled\">%s</bool>", tostring(inst.Enabled)))
            table.insert(xmlBuf, string.format('<Content name="Texture"><url>%s</url></Content>', escapeXml(inst.Texture)))
            table.insert(xmlBuf, string.format("<float name=\"LightEmission\">%s</float>", formatFloat(inst.LightEmission)))
        elseif inst:IsA("ParticleEmitter") then
            table.insert(xmlBuf, string.format('<Content name="Texture"><url>%s</url></Content>', escapeXml(inst.Texture)))
            table.insert(xmlBuf, string.format("<bool name=\"Enabled\">%s</bool>", tostring(inst.Enabled)))
            table.insert(xmlBuf, string.format("<float name=\"Rate\">%s</float>", formatFloat(inst.Rate)))
            table.insert(xmlBuf, string.format("<float name=\"LightEmission\">%s</float>", formatFloat(inst.LightEmission)))
            table.insert(xmlBuf, string.format("<float name=\"ZOffset\">%s</float>", formatFloat(inst.ZOffset)))
        elseif inst:IsA("Highlight") then
            serializeRef(xmlBuf, "Adornee", inst.Adornee, refMap)
            table.insert(xmlBuf, string.format("<bool name=\"Enabled\">%s</bool>", tostring(inst.Enabled)))
            serializeColor3(xmlBuf, "FillColor", inst.FillColor)
            table.insert(xmlBuf, string.format("<float name=\"FillTransparency\">%s</float>", formatFloat(inst.FillTransparency)))
            serializeColor3(xmlBuf, "OutlineColor", inst.OutlineColor)
            table.insert(xmlBuf, string.format("<float name=\"OutlineTransparency\">%s</float>", formatFloat(inst.OutlineTransparency)))
        elseif inst:IsA("Light") then
            table.insert(xmlBuf, string.format("<float name=\"Brightness\">%s</float>", formatFloat(inst.Brightness)))
            serializeColor3(xmlBuf, "Color", inst.Color)
            table.insert(xmlBuf, string.format("<bool name=\"Enabled\">%s</bool>", tostring(inst.Enabled)))
            table.insert(xmlBuf, string.format("<bool name=\"Shadows\">%s</bool>", tostring(inst.Shadows)))
            if inst:IsA("PointLight") or inst:IsA("SpotLight") then
                table.insert(xmlBuf, string.format("<float name=\"Range\">%s</float>", formatFloat(inst.Range)))
            end
        elseif inst:IsA("ProximityPrompt") then
            table.insert(xmlBuf, string.format('<string name="ActionText">%s</string>', escapeXml(inst.ActionText)))
            table.insert(xmlBuf, string.format('<string name="ObjectText">%s</string>', escapeXml(inst.ObjectText)))
            table.insert(xmlBuf, string.format("<float name=\"HoldDuration\">%s</float>", formatFloat(inst.HoldDuration)))
            table.insert(xmlBuf, string.format("<float name=\"MaxActivationDistance\">%s</float>", formatFloat(inst.MaxActivationDistance)))
            table.insert(xmlBuf, string.format("<bool name=\"Enabled\">%s</bool>", tostring(inst.Enabled)))
        elseif inst:IsA("Sound") then
            table.insert(xmlBuf, string.format('<Content name="SoundId"><url>%s</url></Content>', escapeXml(inst.SoundId)))
            table.insert(xmlBuf, string.format("<float name=\"Volume\">%s</float>", formatFloat(inst.Volume)))
            table.insert(xmlBuf, string.format("<float name=\"PlaybackSpeed\">%s</float>", formatFloat(inst.PlaybackSpeed)))
            table.insert(xmlBuf, string.format("<bool name=\"Looped\">%s</bool>", tostring(inst.Looped)))
            table.insert(xmlBuf, string.format("<bool name=\"Playing\">%s</bool>", tostring(inst.Playing)))
        elseif inst:IsA("ScreenGui") then
            table.insert(xmlBuf, string.format("<bool name=\"Enabled\">%s</bool>", tostring(inst.Enabled)))
            table.insert(xmlBuf, string.format("<bool name=\"ResetOnSpawn\">%s</bool>", tostring(inst.ResetOnSpawn)))
            table.insert(xmlBuf, string.format("<bool name=\"IgnoreGuiInset\">%s</bool>", tostring(inst.IgnoreGuiInset)))
            table.insert(xmlBuf, string.format("<int name=\"DisplayOrder\">%d</int>", inst.DisplayOrder))
        elseif inst:IsA("BillboardGui") or inst:IsA("SurfaceGui") then
            serializeRef(xmlBuf, "Adornee", inst.Adornee, refMap)
            table.insert(xmlBuf, string.format("<bool name=\"Enabled\">%s</bool>", tostring(inst.Enabled)))
            table.insert(xmlBuf, string.format("<bool name=\"AlwaysOnTop\">%s</bool>", tostring(inst.AlwaysOnTop)))
            if inst:IsA("BillboardGui") then
                serializeUDim2(xmlBuf, "Size", inst.Size)
                serializeVector3(xmlBuf, "StudsOffset", inst.StudsOffset)
                table.insert(xmlBuf, string.format("<float name=\"MaxDistance\">%s</float>", formatFloat(inst.MaxDistance)))
            end
        elseif inst:IsA("GuiObject") then
            serializeVector2(xmlBuf, "AnchorPoint", inst.AnchorPoint)
            serializeUDim2(xmlBuf, "Position", inst.Position)
            serializeUDim2(xmlBuf, "Size", inst.Size)
            table.insert(xmlBuf, string.format("<float name=\"Rotation\">%s</float>", formatFloat(inst.Rotation)))
            table.insert(xmlBuf, string.format("<bool name=\"Visible\">%s</bool>", tostring(inst.Visible)))
            table.insert(xmlBuf, string.format("<int name=\"ZIndex\">%d</int>", inst.ZIndex))
            table.insert(xmlBuf, string.format("<int name=\"LayoutOrder\">%d</int>", inst.LayoutOrder))
            serializeColor3(xmlBuf, "BackgroundColor3", inst.BackgroundColor3)
            table.insert(xmlBuf, string.format("<float name=\"BackgroundTransparency\">%s</float>", formatFloat(inst.BackgroundTransparency)))
            table.insert(xmlBuf, string.format("<int name=\"BorderSizePixel\">%d</int>", inst.BorderSizePixel))
            if inst:IsA("TextLabel") or inst:IsA("TextButton") or inst:IsA("TextBox") then
                table.insert(xmlBuf, string.format('<string name="Text">%s</string>', escapeXml(inst.Text)))
                serializeColor3(xmlBuf, "TextColor3", inst.TextColor3)
                table.insert(xmlBuf, string.format("<float name=\"TextSize\">%s</float>", formatFloat(inst.TextSize)))
                table.insert(xmlBuf, string.format("<bool name=\"TextScaled\">%s</bool>", tostring(inst.TextScaled)))
                table.insert(xmlBuf, string.format("<bool name=\"TextWrapped\">%s</bool>", tostring(inst.TextWrapped)))
                table.insert(xmlBuf, string.format("<token name=\"TextXAlignment\">%d</token>", inst.TextXAlignment.Value))
                table.insert(xmlBuf, string.format("<token name=\"TextYAlignment\">%d</token>", inst.TextYAlignment.Value))
            elseif inst:IsA("ImageLabel") or inst:IsA("ImageButton") then
                table.insert(xmlBuf, string.format('<Content name="Image"><url>%s</url></Content>', escapeXml(inst.Image)))
                serializeColor3(xmlBuf, "ImageColor3", inst.ImageColor3)
                table.insert(xmlBuf, string.format("<float name=\"ImageTransparency\">%s</float>", formatFloat(inst.ImageTransparency)))
                table.insert(xmlBuf, string.format("<token name=\"ScaleType\">%d</token>", inst.ScaleType.Value))
            end
        elseif inst:IsA("UICorner") then
            serializeUDim(xmlBuf, "CornerRadius", inst.CornerRadius)
        elseif inst:IsA("UIStroke") then
            serializeColor3(xmlBuf, "Color", inst.Color)
            table.insert(xmlBuf, string.format("<float name=\"Thickness\">%s</float>", formatFloat(inst.Thickness)))
            table.insert(xmlBuf, string.format("<float name=\"Transparency\">%s</float>", formatFloat(inst.Transparency)))
        elseif inst:IsA("UIPadding") then
            serializeUDim(xmlBuf, "PaddingTop", inst.PaddingTop)
            serializeUDim(xmlBuf, "PaddingBottom", inst.PaddingBottom)
            serializeUDim(xmlBuf, "PaddingLeft", inst.PaddingLeft)
            serializeUDim(xmlBuf, "PaddingRight", inst.PaddingRight)
        elseif inst:IsA("UIListLayout") then
            serializeUDim(xmlBuf, "Padding", inst.Padding)
            table.insert(xmlBuf, string.format("<token name=\"FillDirection\">%d</token>", inst.FillDirection.Value))
            table.insert(xmlBuf, string.format("<token name=\"HorizontalAlignment\">%d</token>", inst.HorizontalAlignment.Value))
            table.insert(xmlBuf, string.format("<token name=\"VerticalAlignment\">%d</token>", inst.VerticalAlignment.Value))
        elseif inst:IsA("Lighting") then
            table.insert(xmlBuf, string.format("<float name=\"Brightness\">%s</float>", formatFloat(inst.Brightness)))
            table.insert(xmlBuf, string.format("<float name=\"ClockTime\">%s</float>", formatFloat(inst.ClockTime)))
            table.insert(xmlBuf, string.format("<float name=\"GeographicLatitude\">%s</float>", formatFloat(inst.GeographicLatitude)))
            serializeColor3(xmlBuf, "Ambient", inst.Ambient)
            serializeColor3(xmlBuf, "OutdoorAmbient", inst.OutdoorAmbient)
            serializeColor3(xmlBuf, "FogColor", inst.FogColor)
            table.insert(xmlBuf, string.format("<float name=\"FogStart\">%s</float>", formatFloat(inst.FogStart)))
            table.insert(xmlBuf, string.format("<float name=\"FogEnd\">%s</float>", formatFloat(inst.FogEnd)))
            table.insert(xmlBuf, string.format("<bool name=\"GlobalShadows\">%s</bool>", tostring(inst.GlobalShadows)))
        elseif inst:IsA("Sky") then
            table.insert(xmlBuf, string.format('<Content name="SkyboxBk"><url>%s</url></Content>', escapeXml(inst.SkyboxBk)))
            table.insert(xmlBuf, string.format('<Content name="SkyboxDn"><url>%s</url></Content>', escapeXml(inst.SkyboxDn)))
            table.insert(xmlBuf, string.format('<Content name="SkyboxFt"><url>%s</url></Content>', escapeXml(inst.SkyboxFt)))
            table.insert(xmlBuf, string.format('<Content name="SkyboxLf"><url>%s</url></Content>', escapeXml(inst.SkyboxLf)))
            table.insert(xmlBuf, string.format('<Content name="SkyboxRt"><url>%s</url></Content>', escapeXml(inst.SkyboxRt)))
            table.insert(xmlBuf, string.format('<Content name="SkyboxUp"><url>%s</url></Content>', escapeXml(inst.SkyboxUp)))
            table.insert(xmlBuf, string.format("<int name=\"StarCount\">%d</int>", inst.StarCount))
        elseif inst:IsA("Atmosphere") then
            table.insert(xmlBuf, string.format("<float name=\"Density\">%s</float>", formatFloat(inst.Density)))
            table.insert(xmlBuf, string.format("<float name=\"Offset\">%s</float>", formatFloat(inst.Offset)))
            serializeColor3(xmlBuf, "Color", inst.Color)
            serializeColor3(xmlBuf, "Decay", inst.Decay)
            table.insert(xmlBuf, string.format("<float name=\"Glare\">%s</float>", formatFloat(inst.Glare)))
            table.insert(xmlBuf, string.format("<float name=\"Haze\">%s</float>", formatFloat(inst.Haze)))
        elseif inst:IsA("BloomEffect") then
            table.insert(xmlBuf, string.format("<bool name=\"Enabled\">%s</bool>", tostring(inst.Enabled)))
            table.insert(xmlBuf, string.format("<float name=\"Intensity\">%s</float>", formatFloat(inst.Intensity)))
            table.insert(xmlBuf, string.format("<float name=\"Size\">%s</float>", formatFloat(inst.Size)))
            table.insert(xmlBuf, string.format("<float name=\"Threshold\">%s</float>", formatFloat(inst.Threshold)))
        elseif inst:IsA("ColorCorrectionEffect") then
            table.insert(xmlBuf, string.format("<bool name=\"Enabled\">%s</bool>", tostring(inst.Enabled)))
            table.insert(xmlBuf, string.format("<float name=\"Brightness\">%s</float>", formatFloat(inst.Brightness)))
            table.insert(xmlBuf, string.format("<float name=\"Contrast\">%s</float>", formatFloat(inst.Contrast)))
            table.insert(xmlBuf, string.format("<float name=\"Saturation\">%s</float>", formatFloat(inst.Saturation)))
            serializeColor3(xmlBuf, "TintColor", inst.TintColor)
        elseif inst:IsA("SunRaysEffect") then
            table.insert(xmlBuf, string.format("<bool name=\"Enabled\">%s</bool>", tostring(inst.Enabled)))
            table.insert(xmlBuf, string.format("<float name=\"Intensity\">%s</float>", formatFloat(inst.Intensity)))
            table.insert(xmlBuf, string.format("<float name=\"Spread\">%s</float>", formatFloat(inst.Spread)))
        elseif inst:IsA("Team") then
            table.insert(xmlBuf, string.format("<bool name=\"AutoAssignable\">%s</bool>", tostring(inst.AutoAssignable)))
            table.insert(xmlBuf, string.format("<int name=\"TeamColor\">%d</int>", inst.TeamColor.Number))
        elseif inst:IsA("Tool") then
            serializeCFrame(xmlBuf, "Grip", inst.Grip)
            table.insert(xmlBuf, string.format("<bool name=\"CanBeDropped\">%s</bool>", tostring(inst.CanBeDropped)))
            table.insert(xmlBuf, string.format("<bool name=\"RequiresHandle\">%s</bool>", tostring(inst.RequiresHandle)))
            table.insert(xmlBuf, string.format('<string name="ToolTip">%s</string>', escapeXml(inst.ToolTip)))
        elseif inst:IsA("ValueBase") then
            if inst:IsA("ObjectValue") then
                serializeRef(xmlBuf, "Value", inst.Value, refMap)
            else
                local valOk, v = pcall(function() return (inst :: any).Value end)
                if valOk then
                    if inst:IsA("StringValue") then
                        table.insert(xmlBuf, string.format('<string name="Value">%s</string>', escapeXml(tostring(v))))
                    elseif inst:IsA("BoolValue") then
                        table.insert(xmlBuf, string.format("<bool name=\"Value\">%s</bool>", tostring(v)))
                    elseif inst:IsA("IntValue") then
                        table.insert(xmlBuf, string.format("<int name=\"Value\">%d</int>", math.floor(tonumber(v) or 0)))
                    elseif inst:IsA("NumberValue") then
                        table.insert(xmlBuf, string.format("<double name=\"Value\">%s</double>", formatFloat(tonumber(v) or 0)))
                    elseif inst:IsA("Color3Value") and typeof(v) == "Color3" then
                        serializeColor3(xmlBuf, "Value", v)
                    elseif inst:IsA("Vector3Value") and typeof(v) == "Vector3" then
                        serializeVector3(xmlBuf, "Value", v)
                    elseif inst:IsA("CFrameValue") and typeof(v) == "CFrame" then
                        serializeCFrame(xmlBuf, "Value", v)
                    end
                end
            end
        elseif inst:IsA("LuaSourceContainer") and Config.ExtractScripts then
            local srcCode = ""
            local cached = scriptLookup[inst]
            if cached and cached.CachedSource then
                srcCode = cached.CachedSource
            else
                local fPath = inst.Name
                pcall(function() fPath = inst:GetFullName() end)
                local tempEntry: ScriptEntry = {
                    Id = 0,
                    Instance = inst :: LuaSourceContainer,
                    Name = inst.Name,
                    ClassName = inst.ClassName,
                    FullPath = fPath,
                    OriginCategory = "StudioHierarchy",
                    IsNilParented = false,
                }
                srcCode = AICore.OpenScript(tempEntry)
            end
            if inst:IsA("BaseScript") then
                table.insert(xmlBuf, string.format("<bool name=\"Disabled\">%s</bool>", tostring(inst.Disabled)))
            end
            table.insert(xmlBuf, string.format('<ProtectedString name="Source">%s</ProtectedString>', wrapCData(srcCode)))
        end
    end)
end

local function runRemoteCopy()
    if State.IsRunning then
        return
    end
    State.IsRunning = true
    State.CancelRequested = false
    State.TotalScanned = 0
    State.TotalParts = 0
    State.TotalModels = 0
    State.TotalScripts = 0
    State.TotalBytes = 0

    StartBtn.BackgroundColor3 = Color3.fromRGB(70, 64, 46)
    StartBtn.Text = "⏳ MENYALIN STUDIO MAP + MEMBONGKAR SCRIPT..."
    StartBtn.TextColor3 = Color3.fromRGB(255, 225, 115)

    ensureFolders()
    local pId, pName = getPlaceInfo()
    local timestamp = tostring(os.date("%Y%m%d_%H%M%S"))
    local baseExportName = string.format("%s_%d_%s", pName, pId, timestamp)
    local rbxlxFilePath = string.format("%s/%s_StudioReady.rbxlx", DUMP_FOLDER, baseExportName)
    local scriptsSubDir = string.format("%s/%s_AllScripts", DUMP_FOLDER, baseExportName)

    appendLog("Memulai Full Studio Clone (.rbxlx) + AI Script Unlocker: " .. pName)
    updateDashboard(0.03, "Pass 1-5: Memindai seluruh script map & GC")

    if Config.PreferNativeSaveInstance and Env.saveinstance then
        appendLog("Menjalankan hybrid native saveinstance()...")
        pcall(Env.saveinstance, {
            FileName = rbxlxFilePath,
            Decompile = true,
            NilInstances = true,
            RemovePlayerCharacters = true,
        })
    end

    -- Step 1: 5-Pass Omniscient Script Scan
    local fullCatalog = scanAllScriptsInMap(function(p, msg)
        updateDashboard(0.03 + p * 0.17, msg)
    end)
    renderScriptCatalog()
    appendLog(string.format("AI mendeteksi %d script di seluruh map & memori VM.", #fullCatalog))

    if Config.ExportStandaloneScripts and Env.makefolder and Env.isfolder then
        pcall(function()
            if not Env.isfolder(scriptsSubDir) then
                Env.makefolder(scriptsSubDir)
            end
        end)
    end

    -- Step 2: Unlock & Reconstruct every script via 6-Stage AI Core
    local scriptLookup = {} :: {[Instance]: ScriptEntry}
    local manifestLines = {
        "-- ============================================================================",
        "-- BimSakSin Hub (Remote-Copy) AIO v6.1 — Complete Unlocked Script Manifest",
        string.format("-- Place: %s (ID: %d) | Total Scripts: %d", pName, pId, #fullCatalog),
        "-- ============================================================================",
        "",
    }

    local lastYield = os.clock()
    for i, entry in ipairs(fullCatalog) do
        if State.CancelRequested then break end
        local code, report, method = AICore.OpenScript(entry)
        scriptLookup[entry.Instance] = entry
        State.TotalScripts = i

        table.insert(manifestLines, string.format("[%03d] [%s] %s | %s | Metode: %s", i, entry.OriginCategory, entry.ClassName, entry.FullPath, method))
        if Config.ExportStandaloneScripts and Env.writefile then
            local safeFile = string.format("%03d_%s_%s.lua", i, entry.ClassName, sanitizeFileName(entry.Name))
            local fileBody = string.format("--[[\n%s\nOrigin: %s\nPath  : %s\n]]\n\n%s", report, entry.OriginCategory, entry.FullPath, code)
            pcall(Env.writefile, scriptsSubDir .. "/" .. safeFile, fileBody)
        end
        if os.clock() - lastYield > 0.006 then
            updateDashboard(0.20 + (i / math.max(#fullCatalog, 1)) * 0.22, string.format("AI Membongkar Script (%d/%d)", i, #fullCatalog))
            task.wait()
            lastYield = os.clock()
        end
    end

    if Config.ExportStandaloneScripts and Env.writefile then
        pcall(Env.writefile, scriptsSubDir .. "/000_INDEX_MANIFEST.txt", table.concat(manifestLines, "\n"))
    end

    -- Step 3: Two-Pass Studio Hierarchy Traversal & Referent Mapping
    local servicesToScan: {Instance} = {}
    local function tryAddService(enabled: boolean, name: string)
        if not enabled then return end
        local svc = safeGetService(name)
        if svc then
            table.insert(servicesToScan, svc)
        end
    end

    tryAddService(Config.IncludeWorkspace, "Workspace")
    tryAddService(Config.IncludeLighting, "Lighting")
    tryAddService(true, "MaterialService")
    tryAddService(Config.IncludeReplicatedFirst, "ReplicatedFirst")
    tryAddService(Config.IncludeReplicatedStorage, "ReplicatedStorage")
    tryAddService(Config.IncludeStarterGui, "StarterGui")
    tryAddService(Config.IncludeStarterPack, "StarterPack")
    tryAddService(Config.IncludeStarterPlayer, "StarterPlayer")
    tryAddService(Config.IncludeSoundAndTeams, "SoundService")
    tryAddService(Config.IncludeSoundAndTeams, "Teams")

    local allTargets: { {inst: Instance, closing: boolean} } = {}
    local refMap = {} :: {[Instance]: string}
    local refCounter = 1000
    lastYield = os.clock()

    local function buildTraversal(rootInst: Instance)
        if State.CancelRequested then return end
        if rootInst == ScreenGui then return end
        if rootInst:IsA("Model") and Players:GetPlayerFromCharacter(rootInst) ~= nil then
            return
        end

        local cls = rootInst.ClassName
        local isService = (rootInst.Parent == game)
        if not isService and not SUPPORTED_CLASSES[cls] then
            return
        end

        refCounter += 1
        refMap[rootInst] = string.format("RBX%08d", refCounter)
        table.insert(allTargets, {inst = rootInst, closing = false})

        local okChildren, children = pcall(function()
            return rootInst:GetChildren()
        end)
        if okChildren and type(children) == "table" then
            for i = 1, #children do
                buildTraversal(children[i])
                if os.clock() - lastYield > 0.006 then
                    task.wait()
                    lastYield = os.clock()
                end
            end
        end
        table.insert(allTargets, {inst = rootInst, closing = true})
    end

    updateDashboard(0.44, "Memetakan Referent, Model & Hierarchy Roblox Studio")
    for _, svc in ipairs(servicesToScan) do
        buildTraversal(svc)
        if State.CancelRequested then break end
    end

    -- Step 4: XML Serialization with Full Referents, Attributes, Tags & Organized Vaults
    local totalNodes = math.max(#allTargets, 1)
    local xmlBuf: {string} = {
        '<?xml version="1.0" encoding="utf-8"?>',
        '<roblox xmlns:xmime="http://www.w3.org/2005/05/xmlmime" xmlns:xsi="http://www.w3.org/2001/XMLSchema-instance" xsi:noNamespaceSchemaLocation="http://www.roblox.com/roblox.xsd" version="4">',
    }

    lastYield = os.clock()
    for idx, node in ipairs(allTargets) do
        if State.CancelRequested then break end
        local inst = node.inst
        if node.closing then
            table.insert(xmlBuf, "</Item>")
        else
            State.TotalScanned += 1
            local cls = inst.ClassName
            local rbxRef = refMap[inst] or "RBX00000000"
            table.insert(xmlBuf, string.format('<Item class="%s" referent="%s">', cls, rbxRef))
            table.insert(xmlBuf, "<Properties>")
            serializeSingleInstanceProperties(xmlBuf, inst, refMap, scriptLookup)
            table.insert(xmlBuf, "</Properties>")
        end

        if os.clock() - lastYield > 0.006 then
            local progress = 0.48 + (idx / totalNodes) * 0.47
            updateDashboard(progress, "Menyusun struktur .rbxlx tertata rapi untuk Studio")
            task.wait()
            lastYield = os.clock()
        end
    end

    -- Step 5: Organize Recovered Nil-Parent, GC & Extra VM Scripts into clean ServerStorage Vault
    if Config.IncludePlayerAndNilScripts and Config.ExtractScripts then
        refCounter += 1
        table.insert(xmlBuf, string.format('<Item class="ServerStorage" referent="RBX%08d">', refCounter))
        table.insert(xmlBuf, '<Properties><string name="Name">ServerStorage</string></Properties>')

        refCounter += 1
        table.insert(xmlBuf, string.format('<Item class="Folder" referent="RBX%08d">', refCounter))
        table.insert(xmlBuf, '<Properties><string name="Name">BimSakSin_RecoveredScripts_Organized</string></Properties>')

        for _, entry in ipairs(fullCatalog) do
            if not refMap[entry.Instance] and entry.CachedSource then
                refCounter += 1
                local safeClass = (entry.ClassName == "ModuleScript") and "ModuleScript" or "LocalScript"
                table.insert(xmlBuf, string.format('<Item class="%s" referent="RBX%08d">', safeClass, refCounter))
                table.insert(xmlBuf, "<Properties>")
                table.insert(xmlBuf, string.format('<string name="Name">%s</string>', escapeXml(entry.Name)))
                table.insert(xmlBuf, string.format('<ProtectedString name="Source">%s</ProtectedString>', wrapCData(entry.CachedSource)))
                table.insert(xmlBuf, "</Properties></Item>")
            end
        end

        table.insert(xmlBuf, "</Item>")
        table.insert(xmlBuf, "</Item>")
    end

    table.insert(xmlBuf, "</roblox>")

    if not State.CancelRequested then
        updateDashboard(0.97, "Menyimpan file Studio .rbxlx lengkap ke penyimpanan")
        task.wait()
        local finalXml = table.concat(xmlBuf, "\n")
        State.TotalBytes = #finalXml

        if Env.writefile then
            local writeOk, writeErr = pcall(Env.writefile, rbxlxFilePath, finalXml)
            if writeOk then
                State.LastSavedFile = rbxlxFilePath
                updateDashboard(1.0, "Selesai! Siap Dibuka di Roblox Studio")
                appendLog(string.format("SUKSES: %d Parts, %d Models, %d Scripts -> %s", State.TotalParts, State.TotalModels, #fullCatalog, rbxlxFilePath))
            else
                updateDashboard(1.0, "Gagal menulis file")
                appendLog("Error writefile: " .. tostring(writeErr))
            end
        else
            updateDashboard(1.0, "Selesai (Preview Mode - writefile tidak tersedia)")
            appendLog("Simulasi selesai: " .. tostring(State.TotalScanned) .. " instances & " .. tostring(#fullCatalog) .. " scripts.")
        end
    else
        updateDashboard(0, "Dibatalkan")
        appendLog("Remote-Copy dihentikan.")
    end

    State.IsRunning = false
    StartBtn.BackgroundColor3 = Color3.fromRGB(205, 152, 28)
    StartBtn.Text = "👑 COPY FULL MAP + BONGKAR SEMUA SCRIPT (.RBXLX)"
    StartBtn.TextColor3 = Color3.fromRGB(18, 20, 26)
end

-- ================================================================================
-- 10. BUTTON & HOTKEY EVENT WIRING
-- ================================================================================
trackConn(StartBtn.MouseButton1Click:Connect(function()
    task.spawn(runRemoteCopy)
end))

trackConn(StopBtn.MouseButton1Click:Connect(function()
    if State.IsRunning then
        State.CancelRequested = true
        appendLog("Menghentikan proses dengan aman...")
    end
end))

trackConn(MinBtn.MouseButton1Click:Connect(function()
    State.IsMinimized = not State.IsMinimized
    local targetSize = State.IsMinimized and UDim2.new(0, 640, 0, 50) or UDim2.new(0, 640, 0, 446)
    TweenService:Create(MainFrame, TweenInfo.new(0.22, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), {
        Size = targetSize
    }):Play()
    MinBtn.Text = State.IsMinimized and "+" or "—"
end))

local function destroyHub()
    State.CancelRequested = true
    for _, conn in ipairs(State.Connections) do
        pcall(function()
            conn:Disconnect()
        end)
    end
    table.clear(State.Connections)
    if ScreenGui and ScreenGui.Parent then
        pcall(function()
            ScreenGui:Destroy()
        end)
    end
    StealthStore[REGISTRY_TOKEN] = nil
end

trackConn(CloseBtn.MouseButton1Click:Connect(destroyHub))

trackConn(UserInputService.InputBegan:Connect(function(input, gameProcessed)
    if gameProcessed then return end
    if input.KeyCode == Enum.KeyCode.RightShift then
        MainFrame.Visible = not MainFrame.Visible
    end
end))

StealthStore[REGISTRY_TOKEN] = {
    Destroy = destroyHub,
    Start = runRemoteCopy,
    ScanScripts = scanAllScriptsInMap,
}

-- Initial background index of map scripts + optional Auto-Copy on Join
task.delay(0.8, function()
    local initialScripts = scanAllScriptsInMap()
    State.TotalScripts = #initialScripts
    renderScriptCatalog()
    appendLog(string.format("AI Pre-Scan selesai: %d script terdeteksi (Services + Nil + GC).", #initialScripts))

    if Config.AutoCopyOnJoin and not State.IsRunning then
        appendLog("Auto-Copy on Join AKTIF! Menyalin map & script otomatis...")
        runRemoteCopy()
    end
end)
