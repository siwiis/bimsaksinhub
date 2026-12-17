--!strict
--[[
    ================================================================================
    BimSakSin Hub (Remote-Copy) — ALL-IN-ONE EDITION v9.2 APEX-PRO (Zero-Error / Self-Boot / Audited & Hardened)
    - 100% Single-File Architecture (Built-in Auto-Loader + Teleport Re-Queue + Core)
    - Unified 60FPS Render Loop + 3D Glowing Crowned Skull Emblem + Mobile Float Pill
    - 7-Pass Omniscient Whole-Map & VM Script Breacher + Anti-Kick/Anti-Teleport Shield:
      * 16 DataModel Services + getscripts + getrunningscripts + getloadedmodules
      * getnilinstances + Anti-Dump Spoof Bypass (debug.info "s" Path + getgc(true))
      * Virtual Orphaned/Destroyed Closure Harvester + Recursive debug.getprotos Tree
    - 9-Stage APEX AI Script Unlocker, Control-Flow Unflattener & Pure-Luau Lifter:
      * Multi-Decompiler Cascade + Control-Flow State-Machine Unflattener
      * Pure-Luau Bytecode Lifter Fallback + Escape-Safe Lexer + Constant Folding
      * Server-Side Behavioral Auto-Reconstructor + RemoteFunction Return-Value Mock Engine
    - Studio-Ready .rbxlx Serializer v9.0 APEX:
      * Raycast Doorway/Arch CSG Geometry Splitter + UI Font/FontFace Preservation
      * Live NPC Animation & Rig Cloner + Multi-Place Universe Crawler & Auto-Hopper
      * Live Interactive Sliders + Zero-OOM appendfile Streaming + Terrain GreedyMesh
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
local TeleportService = game:GetService("TeleportService")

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
    appendfile = (typeof(appendfile) == "function") and appendfile or nil,
    readfile = (typeof(readfile) == "function") and readfile or nil,
    request = (typeof(request) == "function") and request
        or (typeof(http_request) == "function" and http_request)
        or (type(syn) == "table" and typeof(syn.request) == "function" and syn.request)
        or nil,
    isfile = (typeof(isfile) == "function") and isfile or nil,
    isfolder = (typeof(isfolder) == "function") and isfolder or nil,
    makefolder = (typeof(makefolder) == "function") and makefolder or nil,
    loadstring = (typeof(loadstring) == "function") and loadstring or nil,
    decompile = (typeof(decompile) == "function") and decompile or nil,
    disassemble = (typeof(disassemble) == "function") and disassemble or nil,
    getscriptbytecode = (typeof(getscriptbytecode) == "function") and getscriptbytecode or nil,
    getscripthash = (typeof(getscripthash) == "function") and getscripthash or nil,
    getscripts = (typeof(getscripts) == "function") and getscripts or nil,
    getrunningscripts = (typeof(getrunningscripts) == "function") and getrunningscripts or nil,
    getnilinstances = (typeof(getnilinstances) == "function") and getnilinstances or nil,
    getloadedmodules = (typeof(getloadedmodules) == "function") and getloadedmodules or nil,
    getgc = (typeof(getgc) == "function") and getgc or nil,
    getrenv = (typeof(getrenv) == "function") and getrenv or nil,
    islclosure = (typeof(islclosure) == "function") and islclosure or nil,
    iscclosure = (typeof(iscclosure) == "function") and iscclosure or nil,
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
    getproto = (debugLib and typeof(debugLib.getproto) == "function") and debugLib.getproto
        or ((typeof(getproto) == "function") and getproto or nil),
    hookmetamethod = (typeof(hookmetamethod) == "function") and hookmetamethod or nil,
    getnamecallmethod = (typeof(getnamecallmethod) == "function") and getnamecallmethod or nil,
    newcclosure = (typeof(newcclosure) == "function") and newcclosure or nil,
    checkcaller = (typeof(checkcaller) == "function") and checkcaller or nil,
    getrawmetatable = (typeof(getrawmetatable) == "function") and getrawmetatable or nil,
    setreadonly = (typeof(setreadonly) == "function") and setreadonly or nil,
    queue_on_teleport = (typeof(queue_on_teleport) == "function") and queue_on_teleport
        or (type(syn) == "table" and typeof(syn.queue_on_teleport) == "function" and syn.queue_on_teleport)
        or (type(fluxus) == "table" and typeof(fluxus.queue_on_teleport) == "function" and fluxus.queue_on_teleport)
        or nil,
}

-- ================================================================================
-- 2. STATE, FORWARD DECLARATIONS & PERSISTENT JSON CONFIG MANAGER
-- ================================================================================
local ROOT_FOLDER = "BimSakSinHub"
local DUMP_FOLDER = ROOT_FOLDER .. "/Dumps"
local AI_EXPORT_FOLDER = ROOT_FOLDER .. "/AI_UnlockedScripts"
local CONFIG_PATH = ROOT_FOLDER .. "/remote_copy_config.json"
local CONFIG_BACKUP_PATH = ROOT_FOLDER .. "/remote_copy_config_backup.json"

-- Forward Declarations (Fixes Bug #1: Out-of-order local function references)
local refreshMiniRadar: () -> ()
local renderScriptCatalog: () -> ()
local showToast: (msg: string, isError: boolean?) -> ()
local exportSingleServiceRBXLX: (serviceName: string) -> ()
local serializeColor3Uint8: (buf: {string}, propName: string, c: Color3) -> ()
local serializeCFrame: (buf: {string}, propName: string, cf: CFrame) -> ()
local serializeVector3: (buf: {string}, propName: string, v: Vector3) -> ()
local serializeColor3: (buf: {string}, propName: string, c: Color3) -> ()
local escapeXml: (str: string) -> string
local formatFloat: (n: number) -> string
local wrapCData: (str: string) -> string

local DefaultConfig = {
    AutoCopyOnJoin = false,
    AutoRequeueTeleport = true,
    ExportProfile = "FullStudio",
    IncludeWorkspace = true,
    IncludeTerrain = true,
    ConvertTerrainGreedyMesh = true,
    TerrainScanRadius = 320,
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
    AIDeepConstantFold = true,
    AIUnflattenControlFlow = true,
    AIBeautifyVariables = true,
    AIDeepGCScan = true,
    AIAntiDumpBypass = true,
    AIRecursiveProtos = true,
    AIBytecodeReconstruction = true,
    AIServerScriptReconstruct = true,
    AutoChunkSweep = true,
    ChunkSweepRadius = 1200,
    ChunkSweepGridSteps = 4,
    SynthesizeServerScripts = true,
    RecordRemoteReturns = true,
    UseAreaClipper = false,
    AreaClipRadius = 500,
    MapRemoteFlows = true,
    GhostRemoteSpy = false,
    AdaptiveFPSGuard = true,
    InjectPostImportFixer = true,
    PreferNativeSaveInstance = false,
    UseDiskStreamFlush = true,
    ConvertCSGUnionFallback = true,
    SmartCSGRaycastSplit = true,
    CaptureLiveAnimations = true,
    HarvestAssetManifest = true,
    AutoWireGameplayPatterns = true,
    EnableCloneShield = true,
    ShowHologramClipper = false,
    PureBytecodeLifter = true,
    FrameBudgetMs = 4,
    StealthMode = true,
    ForceAnchorStaticParts = true,
    DisableReconstructedScripts = true,
    ExportSummaryReport = true,
    ToggleHotkey = "RightShift",
}

local Config: {[string]: any} = {}
for k, v in pairs(DefaultConfig) do
    Config[k] = v
end

type ScriptEntry = {
    Id: number,
    Instance: LuaSourceContainer?,
    VirtualKey: string?,
    Name: string,
    ClassName: string,
    FullPath: string,
    OriginCategory: string,
    IsNilParented: boolean,
    IsVirtualOrphan: boolean,
    CachedSource: string?,
    AIReport: string?,
    UnlockMethod: string?,
}

-- Forward Declaration (Fixes ExportDeltaBtn calling serializeSingleInstanceProperties before definition)
local serializeSingleInstanceProperties: (
    xmlBuf: {string},
    inst: Instance,
    refMap: {[Instance]: string},
    scriptLookup: {[Instance]: ScriptEntry}
) -> ()

type SynthesizedRule = {
    RemotePath: string,
    RemoteName: string,
    Method: string,
    ArgsPreview: string,
    ReturnLuauLiteral: string?,
    SpawnedItems: {string},
    PropertyChanges: {string},
    HitCount: number,
}

type CapturedAnimRecord = {
    RigPath: string,
    AnimationId: string,
    Speed: number,
    Looped: boolean,
}

type UniversePlaceEntry = {
    PlaceId: number,
    Name: string,
}

local State = {
    IsRunning = false,
    IsScanningScripts = false,
    IsSweepingChunks = false,
    CancelRequested = false,
    IsMinimized = false,
    ActiveTab = "RemoteCopy",
    TotalScanned = 0,
    TotalParts = 0,
    TotalModels = 0,
    TotalScripts = 0,
    TotalBytes = 0,
    ClippedOutParts = 0,
    ClipOrigin = nil :: Vector3?,
    RemoteFlowCount = 0,
    RemoteFlowSummary = "Belum dipetakan",
    RemoteSpyLogs = {} :: {string},
    RemoteSpyHooked = false,
    OriginalNamecall = nil :: any,
    SynthesizedRules = {} :: {[string]: SynthesizedRule},
    SynthesizedCount = 0,
    RecordedReturnsCount = 0,
    ActiveCorrelationWindows = {} :: {[string]: boolean},
    BaseSnapshotFingerprints = {} :: {[string]: boolean},
    BaseSnapshotCount = 0,
    DeltaNewCount = 0,
    TerrainGreedyPartsCount = 0,
    CSGSplitCount = 0,
    CapturedAnimations = {} :: {CapturedAnimRecord},
    UniversePlaces = {} :: {UniversePlaceEntry},
    CurrentFPS = 60,
    DynamicBudgetMs = 4,
    LastSavedFile = "Belum ada file",
    ScriptCatalog = {} :: {ScriptEntry},
    GCClosuresByScript = {} :: {[Instance]: {(...any) -> ...any}},
    GCClosuresByPath = {} :: {[string]: {(...any) -> ...any}},
    VirtualOrphanClosures = {} :: {[string]: {(...any) -> ...any}},
    MapRemotesCache = {} :: {Instance},
    SelectedScriptEntry = nil :: ScriptEntry?,
    CloneShieldActive = false,
    HologramPart = nil :: BasePart?,
    HarvestedAssetsCount = 0,
    AutoWiredCount = 0,
    ScriptCategoryFilter = "All",
    LastSpySnippet = "",
    IsBindingHotkey = false,
    RuntimeErrors = {} :: {string},
    AppendFailCount = 0,
    LogoCallbacks = {} :: {() -> ()},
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
local REGISTRY_TOKEN = "__BIMSAKSIN_STEALTH_SESSION_V9_0_APEX__"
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
                "BimSakSinHub/BimSakSin_Hub_RemoteCopy_v9_APEX.lua",
                "BimSakSin_Hub_RemoteCopy_v9_APEX.lua",
                "BimSakSinHub/BimSakSin_Hub_RemoteCopy_v9_APEX.lua.txt",
                "BimSakSin_Hub_RemoteCopy_v9_APEX.lua.txt",
                "file.lua",
                "BimSakSinHub/file.lua",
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
-- 5. APEX AI SCRIPT BREACHER & 9-STAGE VM / PROTO / UNFLATTENER / RECONSTRUCTOR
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

local function formatInstancePath(inst: Instance): string
    local ok, full = pcall(function()
        return inst:GetFullName()
    end)
    if ok and type(full) == "string" and #full > 0 then
        return full
    end
    return tostring(inst.Name)
end

local function serializeLuauValueInline(val: any, depth: number, visited: {[any]: boolean}): string
    local t = typeof(val)
    if t == "nil" then
        return "nil"
    elseif t == "boolean" or t == "number" then
        return tostring(val)
    elseif t == "string" then
        local trimmed = (#val > 140) and (val:sub(1, 137) .. "...") or val
        return string.format("%q", trimmed)
    elseif t == "Instance" then
        return string.format("game.%s --[[%s]]", formatInstancePath(val), val.ClassName)
    elseif t == "Vector3" then
        return string.format("Vector3.new(%.4g, %.4g, %.4g)", val.X, val.Y, val.Z)
    elseif t == "Vector2" then
        return string.format("Vector2.new(%.4g, %.4g)", val.X, val.Y)
    elseif t == "CFrame" then
        local p = val.Position
        return string.format("CFrame.new(%.4g, %.4g, %.4g)", p.X, p.Y, p.Z)
    elseif t == "Color3" then
        return string.format("Color3.fromRGB(%d, %d, %d)", math.floor(val.R * 255 + 0.5), math.floor(val.G * 255 + 0.5), math.floor(val.B * 255 + 0.5))
    elseif t == "UDim2" then
        return string.format("UDim2.new(%.4g, %d, %.4g, %d)", val.X.Scale, val.X.Offset, val.Y.Scale, val.Y.Offset)
    elseif t == "EnumItem" then
        return tostring(val)
    elseif t == "function" then
        local fnName = safeDebugInfo(val, "n")
        local nParams = tonumber(safeDebugInfo(val, "a")) or 0
        local isVararg = safeDebugInfo(val, "v")
        local sig = (isVararg == true) and "..." or string.format("%d_args", nParams)
        return string.format("function(%s) --[[ %s ]] end", sig, (type(fnName) == "string" and #fnName > 0) and fnName or "closure")
    elseif t == "table" then
        if visited[val] then
            return "{ --[[ circular_ref ]] }"
        end
        if depth >= 4 then
            local count = 0
            for _ in pairs(val) do count += 1 end
            return string.format("{ --[[ nested_table: %d keys ]] }", count)
        end
        visited[val] = true
        local indent = string.rep("    ", depth)
        local innerIndent = string.rep("    ", depth + 1)
        local entries = {}
        local count = 0
        for k, v in pairs(val) do
            count += 1
            if count > 45 then
                table.insert(entries, innerIndent .. "-- ... (lebih dari 45 keys dipangkas)")
                break
            end
            local keyExpr = (type(k) == "string" and k:match("^[%a_][%w_]*$"))
                and k
                or string.format("[%s]", serializeLuauValueInline(k, depth + 1, visited))
            local valExpr = serializeLuauValueInline(v, depth + 1, visited)
            table.insert(entries, string.format("%s%s = %s,", innerIndent, keyExpr, valExpr))
        end
        visited[val] = nil
        if #entries == 0 then
            return "{}"
        end
        return "{\n" .. table.concat(entries, "\n") .. "\n" .. indent .. "}"
    end
    return string.format("nil --[[ %s ]]", t)
end

-- Stage 2: Constant-Folding & Anti-Obfuscation Literal Decoder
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
    decoded = decoded:gsub("\\u%{(%x+)%}", function(hexStr)
        local n = tonumber(hexStr, 16)
        if n and n >= 32 and n <= 126 then
            return string.char(n)
        end
        return "\\u{" .. hexStr .. "}"
    end)

    if Config.AIDeepConstantFold then
        decoded = decoded:gsub("string%.char%s*%(([%d%s,xXa-fA-F]+)%)", function(argList)
            local chars = {}
            local valid = true
            for numTok in argList:gmatch("[^,%s]+") do
                local n = tonumber(numTok)
                if n and n >= 32 and n <= 126 then
                    table.insert(chars, string.char(n))
                else
                    valid = false
                    break
                end
            end
            if valid and #chars > 0 then
                return string.format("%q", table.concat(chars))
            end
            return "string.char(" .. argList .. ")"
        end)

        decoded = decoded:gsub("string%.reverse%s*%((['\"])(.-)%1%)", function(_, inner)
            return string.format("%q", string.reverse(inner))
        end)

        decoded = decoded:gsub("table%.concat%s*%(%s*%{(.-)%}%s*%)", function(innerList)
            local pieces = {}
            local okAll = true
            for item in innerList:gmatch("[^,]+") do
                local trimmed = item:match("^%s*(.-)%s*$") or ""
                local qStr = trimmed:match('^"(.-)"$') or trimmed:match("^'(.-)'$")
                if qStr ~= nil then
                    table.insert(pieces, qStr)
                else
                    okAll = false
                    break
                end
            end
            if okAll and #pieces > 0 then
                return string.format("%q", table.concat(pieces))
            end
            return "table.concat({" .. innerList .. "})"
        end)

        decoded = decoded:gsub("bit32%.bxor%s*%(%s*(%d+)%s*,%s*(%d+)%s*%)", function(aStr, bStr)
            local aNum = tonumber(aStr)
            local bNum = tonumber(bStr)
            if aNum and bNum then
                return tostring(bit32.bxor(aNum, bNum))
            end
            return string.format("bit32.bxor(%s, %s)", aStr, bStr)
        end)

        for _ = 1, 5 do
            local nextDecoded, replacements = decoded:gsub('"([^"\\]*)"%s*%.%.%s*"([^"\\]*)"', function(s1, s2)
                return '"' .. s1 .. s2 .. '"'
            end)
            decoded = nextDecoded
            if replacements == 0 then
                break
            end
        end
    end

    return decoded
end

-- [NEW FEATURE #5] AI Decompiler Dead-Code & Control-Flow Unflattener (APEX AST Cleaner)
local function stripBalancedDeadBlocks(codeText: string, headerPat: string, replacementComment: string): string
    local searchPos = 1
    local out = {}
    local len = #codeText
    while searchPos <= len do
        local sIdx, eIdx = codeText:find(headerPat, searchPos)
        if not sIdx or not eIdx then
            table.insert(out, codeText:sub(searchPos))
            break
        end
        table.insert(out, codeText:sub(searchPos, sIdx - 1))
        local depth = 1
        local cursor = eIdx + 1
        local closedAt: number? = nil
        while cursor <= len and depth > 0 do
            local nextWordS, nextWordE, word = codeText:find("%f[%w_]([%w_]+)%f[^%w_]", cursor)
            if not nextWordS or not nextWordE or not word then
                break
            end
            if word == "if" or word == "for" or word == "while" or word == "function" or word == "repeat" then
                depth += 1
            elseif word == "do" then
                local prefix = codeText:sub(math.max(1, nextWordS - 48), nextWordS - 1)
                if not prefix:match("%f[%w](for|while)%f[%W][^\n]*$") then
                    depth += 1
                end
            elseif word == "end" or word == "until" then
                depth -= 1
                if depth == 0 then
                    closedAt = nextWordE
                    break
                end
            end
            cursor = nextWordE + 1
        end
        if closedAt then
            table.insert(out, replacementComment)
            searchPos = closedAt + 1
        else
            table.insert(out, codeText:sub(sIdx, eIdx))
            searchPos = eIdx + 1
        end
    end
    return table.concat(out)
end

function AICore.UnflattenControlFlow(src: string): string
    local text = src
    -- 1. Depth-balanced dead opaque predicate removal (safe with nested if/for/while blocks)
    text = stripBalancedDeadBlocks(text, "%f[%w_]if%s+false%s+then%f[^%w_]", "-- [APEX AST] Dead branch (if false) dibersihkan")
    text = stripBalancedDeadBlocks(text, "%f[%w_]if%s+1%s*==%s*0%s+then%f[^%w_]", "-- [APEX AST] Dead branch (1==0) dibersihkan")
    text = stripBalancedDeadBlocks(text, "%f[%w_]while%s+false%s+do%f[^%w_]", "-- [APEX AST] Dead loop (while false) dibersihkan")

    -- 2. Detect & annotate state-machine dispatcher loops: while true do if state == N then ... state = M end end
    local stateVar = text:match("local%s+([%w_]+)%s*=%s*%d+%s*[\r\n]+%s*while%s+true%s+do")
    if stateVar then
        local blocks: {[number]: {body: string, nextState: number?}} = {}
        local maxState = 0
        for stateIdStr, blockBody in text:gmatch("if%s+" .. stateVar .. "%s*==%s*(%d+)%s+then(.-)%s*else") do
            local sId = tonumber(stateIdStr)
            if sId then
                local nextIdStr = blockBody:match(stateVar .. "%s*=%s*(%d+)")
                local cleanedBody = blockBody:gsub(stateVar .. "%s*=%s*%d+", ""):match("^%s*(.-)%s*$") or ""
                blocks[sId] = { body = cleanedBody, nextState = tonumber(nextIdStr or "") }
                if sId > maxState then maxState = sId end
            end
        end
        if maxState >= 2 then
            local orderedLines = {
                "-- [APEX Control-Flow Unflattener] State-machine dispatcher berhasil diluruskan:",
            }
            local visited: {[number]: boolean} = {}
            local cur: number? = 1
            local steps = 0
            while cur and blocks[cur] and not visited[cur] and steps < 64 do
                visited[cur] = true
                steps += 1
                table.insert(orderedLines, string.format("-- [Step %d | State %d]", steps, cur))
                table.insert(orderedLines, blocks[cur].body)
                cur = blocks[cur].nextState
            end
            if steps >= 2 then
                text = text .. "\n\n" .. table.concat(orderedLines, "\n")
            end
        end
    end

    return text
end

-- Escape-aware character-by-character lexer so escaped quotes (\") never break variable beautification
local function maskCommentsAndStringsSafe(srcCode: string): (string, {string})
    local protectedTokens: {string} = {}
    local function stashToken(tok: string): string
        table.insert(protectedTokens, tok)
        return string.format("__BIM_TOK_%d__", #protectedTokens)
    end

    local out = {}
    local len = #srcCode
    local i = 1
    while i <= len do
        local ch = srcCode:sub(i, i)
        local two = srcCode:sub(i, i + 1)
        if two == "--" then
            local longOpen = srcCode:match("^%-%-%[(=*)%[", i)
            if longOpen ~= nil then
                local closePat = "]" .. longOpen .. "]"
                local closeIdx = srcCode:find(closePat, i + 4 + #longOpen, true)
                local endIdx = closeIdx and (closeIdx + #closePat - 1) or len
                table.insert(out, stashToken(srcCode:sub(i, endIdx)))
                i = endIdx + 1
            else
                local nlIdx = srcCode:find("\n", i, true)
                local endIdx = nlIdx and (nlIdx - 1) or len
                table.insert(out, stashToken(srcCode:sub(i, endIdx)))
                i = endIdx + 1
            end
        elseif ch == '"' or ch == "'" then
            local quoteChar = ch
            local j = i + 1
            while j <= len do
                local c = srcCode:sub(j, j)
                if c == "\\" then
                    j += 2
                elseif c == quoteChar then
                    break
                else
                    j += 1
                end
            end
            local endIdx = math.min(j, len)
            table.insert(out, stashToken(srcCode:sub(i, endIdx)))
            i = endIdx + 1
        else
            local longEq = srcCode:match("^%[(=*)%[", i)
            if longEq ~= nil then
                local closePat = "]" .. longEq .. "]"
                local closeIdx = srcCode:find(closePat, i + 2 + #longEq, true)
                local endIdx = closeIdx and (closeIdx + #closePat - 1) or len
                table.insert(out, stashToken(srcCode:sub(i, endIdx)))
                i = endIdx + 1
            else
                table.insert(out, ch)
                i += 1
            end
        end
    end

    return table.concat(out), protectedTokens
end

function AICore.BeautifyDecompiledVars(srcCode: string): string
    local masked, protectedTokens = maskCommentsAndStringsSafe(srcCode)

    local renameMap: {[string]: string} = {}
    local usedNames: {[string]: number} = {}
    local keywords: {[string]: boolean} = {
        ["and"] = true, ["break"] = true, ["do"] = true, ["else"] = true,
        ["elseif"] = true, ["end"] = true, ["false"] = true, ["for"] = true,
        ["function"] = true, ["if"] = true, ["in"] = true, ["local"] = true,
        ["nil"] = true, ["not"] = true, ["or"] = true, ["repeat"] = true,
        ["return"] = true, ["then"] = true, ["true"] = true, ["until"] = true,
        ["while"] = true, ["continue"] = true, ["type"] = true, ["export"] = true,
    }

    local function registerSemanticName(rawVar: string, candidate: string)
        if renameMap[rawVar] then return end
        local clean = candidate:gsub("[^%w_]", "")
        if #clean < 2 or keywords[clean] or clean:match("^%d") then
            return
        end
        local count = (usedNames[clean] or 0) + 1
        usedNames[clean] = count
        renameMap[rawVar] = (count == 1) and clean or (clean .. tostring(count))
    end

    for varName, rhs in masked:gmatch("local%s+([vup]_?u?_?%d+)%s*=%s*([^\n;]+)") do
        local svcMatch = rhs:match("GetService%s*%(%s*__BIM_TOK_(%d+)__")
        if svcMatch then
            local tok = protectedTokens[tonumber(svcMatch) or 0] or ""
            local svcName = tok:match("[\"']([%w_]+)[\"']")
            if svcName then
                registerSemanticName(varName, svcName .. "Svc")
            end
        elseif rhs:match("LocalPlayer") then
            registerSemanticName(varName, "localPlayer")
        elseif rhs:match("%.Character") then
            registerSemanticName(varName, "characterModel")
        elseif rhs:match("HumanoidRootPart") then
            registerSemanticName(varName, "rootPart")
        elseif rhs:match("Humanoid") then
            registerSemanticName(varName, "humanoidObj")
        elseif rhs:match("Instance%.new%s*%(%s*__BIM_TOK_(%d+)__") then
            local idx = tonumber(rhs:match("Instance%.new%s*%(%s*__BIM_TOK_(%d+)__") or "0") or 0
            local clsRaw = (protectedTokens[idx] or ""):match("[\"']([%w_]+)[\"']")
            if clsRaw then
                registerSemanticName(varName, clsRaw:sub(1, 1):lower() .. clsRaw:sub(2) .. "Inst")
            end
        elseif rhs:match("WaitForChild%s*%(%s*__BIM_TOK_(%d+)__")
            or rhs:match("FindFirstChild%s*%(%s*__BIM_TOK_(%d+)__")
            or rhs:match("FindFirstChildOfClass%s*%(%s*__BIM_TOK_(%d+)__")
            or rhs:match("FindFirstChildWhichIsA%s*%(%s*__BIM_TOK_(%d+)__")
        then
            local idx = tonumber(rhs:match("__BIM_TOK_(%d+)__") or "0") or 0
            local childRaw = (protectedTokens[idx] or ""):match("[\"']([%w_]+)[\"']")
            if childRaw then
                registerSemanticName(varName, childRaw:sub(1, 1):lower() .. childRaw:sub(2) .. "Ref")
            end
        elseif rhs:match("CFrame%.new") or rhs:match("CFrame%.Angles") then
            registerSemanticName(varName, "targetCFrame")
        elseif rhs:match("Vector3%.new") then
            registerSemanticName(varName, "targetVec3")
        elseif rhs:match("TweenInfo%.new") then
            registerSemanticName(varName, "tweenInfo")
        end
    end

    for rawVar, semanticName in pairs(renameMap) do
        masked = masked:gsub("%f[%w_]" .. rawVar .. "%f[^%w_]", semanticName)
    end

    masked = masked:gsub("__BIM_TOK_(%d+)__", function(idxStr)
        return protectedTokens[tonumber(idxStr) or 0] or ""
    end)
    return masked
end

function AICore.SmartFormatLuau(rawSrc: string): string
    local text = rawSrc:gsub("\r\n", "\n")
    if Config.AIAutoDeobfuscate then
        text = AICore.DecodeEscapedLiterals(text)
    end
    if Config.AIUnflattenControlFlow then
        text = AICore.UnflattenControlFlow(text)
    end
    if Config.AIBeautifyVariables then
        text = AICore.BeautifyDecompiledVars(text)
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
            local codeOnly = trimmed:gsub("%s*%-%-.*$", ""):match("^%s*(.-)%s*$") or ""
            if codeOnly:match("^end[%s;%)%],]*$")
                or codeOnly:match("^else%s*$")
                or codeOnly:match("^elseif%s+")
                or codeOnly:match("^until%s+")
                or codeOnly:match("^[%}%)]")
            then
                indent = math.max(0, indent - 1)
            end

            table.insert(outLines, string.rep("    ", indent) .. trimmed)

            local opens = 0
            if codeOnly:match("%f[%w]function%f[%W]") and not codeOnly:match("%f[%w]end%f[%W]") then
                opens += 1
            end
            if codeOnly:match("%f[%w]then%s*$") or codeOnly:match("%f[%w]do%s*$") or codeOnly:match("^else%s*$") or codeOnly:match("^repeat%s*$") then
                opens += 1
            end
            if codeOnly:match("[%{%(]%s*$") then
                opens += 1
            end
            indent += opens
        end
    end

    return table.concat(outLines, "\n")
end

-- Recursive Prototype, Constant & Upvalue Tree Dumper
local function appendClosureTree(
    lines: {string},
    fn: (...any) -> ...any,
    depth: number,
    visitedProtos: {[any]: boolean},
    counterBox: {count: number}
)
    if visitedProtos[fn] or depth > 5 or counterBox.count >= 120 then
        return
    end
    visitedProtos[fn] = true
    counterBox.count += 1

    local pad = string.rep("    ", depth)
    local fName = safeDebugInfo(fn, "n")
    if type(fName) ~= "string" or #fName == 0 then
        fName = string.format("proto_fn_%02d", counterBox.count)
    end
    local defLine = tonumber(safeDebugInfo(fn, "l")) or 0
    local nParams = tonumber(safeDebugInfo(fn, "a")) or 0
    local isVararg = (safeDebugInfo(fn, "v") == true)

    local paramList = {}
    for p = 1, math.min(nParams, 10) do
        table.insert(paramList, "arg" .. tostring(p))
    end
    if isVararg then
        table.insert(paramList, "...")
    end

    table.insert(lines, string.format("%slocal function %s(%s) --[[ Line: %d | Depth: %d ]]", pad, fName, table.concat(paramList, ", "), defLine, depth))

    local detectedServices: {string} = {}
    local detectedRemotes: {Instance} = {}
    local stringConsts: {string} = {}
    local numConsts: {string} = {}

    if Env.getconstants then
        local cOk, consts = pcall(Env.getconstants, fn)
        if cOk and type(consts) == "table" then
            for _, cv in ipairs(consts) do
                if type(cv) == "string" and #cv > 0 and #cv < 110 then
                    table.insert(stringConsts, string.format("%q", cv))
                    if cv == "ReplicatedStorage" or cv == "Workspace" or cv == "Players" or cv == "TweenService" or cv == "RunService" or cv == "UserInputService" then
                        table.insert(detectedServices, cv)
                    end
                elseif type(cv) == "number" or type(cv) == "boolean" then
                    table.insert(numConsts, tostring(cv))
                end
            end
        end
    end

    if #stringConsts > 0 then
        local slice = {}
        for i = 1, math.min(#stringConsts, 22) do table.insert(slice, stringConsts[i]) end
        table.insert(lines, pad .. "    -- [String Constants]: " .. table.concat(slice, ", "))
    end
    if #numConsts > 0 then
        local slice = {}
        for i = 1, math.min(#numConsts, 16) do table.insert(slice, numConsts[i]) end
        table.insert(lines, pad .. "    -- [Numeric/Bool Constants]: " .. table.concat(slice, ", "))
    end

    if Env.getupvalues then
        local uOk, upvals = pcall(Env.getupvalues, fn)
        if uOk and type(upvals) == "table" then
            local upTokens = {}
            for uIdx, uv in pairs(upvals) do
                local uType = typeof(uv)
                if uType == "Instance" then
                    local instPath = formatInstancePath(uv)
                    table.insert(upTokens, string.format("up[%s] = game.%s (%s)", tostring(uIdx), instPath, uv.ClassName))
                    if uv:IsA("RemoteEvent") or uv:IsA("RemoteFunction") or uv:IsA("UnreliableRemoteEvent") then
                        table.insert(detectedRemotes, uv)
                    end
                elseif uType == "string" or uType == "number" or uType == "boolean" then
                    table.insert(upTokens, string.format("up[%s] = %q", tostring(uIdx), tostring(uv)))
                elseif uType == "table" then
                    local tCount = 0
                    for _ in pairs(uv) do tCount += 1 end
                    table.insert(upTokens, string.format("up[%s] = table{#%d}", tostring(uIdx), tCount))
                elseif uType == "function" then
                    local subName = safeDebugInfo(uv, "n") or "sub_fn"
                    table.insert(upTokens, string.format("up[%s] = fn(%s)", tostring(uIdx), tostring(subName)))
                end
                if #upTokens >= 14 then break end
            end
            if #upTokens > 0 then
                table.insert(lines, pad .. "    -- [Upvalues]: " .. table.concat(upTokens, " | "))
            end
        end
    end

    for _, svcName in ipairs(detectedServices) do
        table.insert(lines, string.format("%s    local %s = game:GetService(%q)", pad, svcName, svcName))
    end
    for _, rem in ipairs(detectedRemotes) do
        local rPath = formatInstancePath(rem)
        if rem:IsA("RemoteEvent") or rem:IsA("UnreliableRemoteEvent") then
            table.insert(lines, string.format("%s    -- [Reconstructed Remote Call]: game.%s:FireServer(...)", pad, rPath))
        elseif rem:IsA("RemoteFunction") then
            table.insert(lines, string.format("%s    -- [Reconstructed Remote Invoke]: game.%s:InvokeServer(...)", pad, rPath))
        end
    end

    if Config.AIRecursiveProtos and Env.getprotos then
        local pOk, protos = pcall(Env.getprotos, fn)
        if pOk and type(protos) == "table" and #protos > 0 then
            for _, childProto in ipairs(protos) do
                if type(childProto) == "function" then
                    appendClosureTree(lines, childProto, depth + 1, visitedProtos, counterBox)
                end
            end
        end
    end

    table.insert(lines, pad .. "end")
    table.insert(lines, "")
end

-- Stage 7: Server-Side Script Behavioral Auto-Reconstructor
function AICore.ReconstructServerScript(entry: ScriptEntry): (string, string)
    local inst = entry.Instance
    local fullPath = entry.FullPath
    local parentInst = inst and inst.Parent or nil

    local lines = {
        "-- ============================================================================",
        "-- [BimSakSin AI Core v9.0 APEX] Server-Side Script Behavioral Auto-Reconstructor",
        "-- Target Script : " .. fullPath,
        "-- ClassName     : " .. entry.ClassName .. " (Server-Side Luau Reconstructed)",
        "-- ============================================================================",
        "local Players = game:GetService(\"Players\")",
        "local ReplicatedStorage = game:GetService(\"ReplicatedStorage\")",
        "local ServerStorage = game:GetService(\"ServerStorage\")",
        "",
    }

    local keywords = {}
    for word in entry.Name:lower():gmatch("[%a]+") do
        if #word >= 3 and word ~= "script" and word ~= "server" and word ~= "main" and word ~= "handler" and word ~= "manager" then
            keywords[word] = true
        end
    end
    if parentInst then
        for word in parentInst.Name:lower():gmatch("[%a]+") do
            if #word >= 3 and word ~= "workspace" and word ~= "serverscriptservice" and word ~= "folder" and word ~= "model" then
                keywords[word] = true
            end
        end
    end

    local configLines = {}
    if parentInst then
        local okAttrs, attrs = pcall(function() return parentInst:GetAttributes() end)
        if okAttrs and type(attrs) == "table" then
            for k, v in pairs(attrs) do
                table.insert(configLines, string.format("    [%q] = %s, -- Parent Attribute", tostring(k), serializeLuauValueInline(v, 1, {})))
            end
        end
        local okKids, kids = pcall(function() return parentInst:GetDescendants() end)
        if okKids and type(kids) == "table" then
            for _, child in ipairs(kids) do
                if child:IsA("ValueBase") and not child:IsA("ObjectValue") then
                    local vOk, val = pcall(function() return (child :: any).Value end)
                    if vOk then
                        table.insert(configLines, string.format("    [%q] = %s, -- %s", child.Name, serializeLuauValueInline(val, 1, {}), child.ClassName))
                    end
                end
                if #configLines >= 30 then break end
            end
        end
    end

    if #configLines > 0 then
        table.insert(lines, "local ScriptConfig = {")
        for _, cl in ipairs(configLines) do
            table.insert(lines, cl)
        end
        table.insert(lines, "}")
        table.insert(lines, "")
    end

    local matchedRemotes: {Instance} = {}
    local seenRem: {[Instance]: boolean} = {}
    for _, rem in ipairs(State.MapRemotesCache) do
        local rLower = rem.Name:lower()
        local isMatch = false
        for kw in pairs(keywords) do
            if rLower:find(kw, 1, true) then
                isMatch = true
                break
            end
        end
        if isMatch and not seenRem[rem] then
            seenRem[rem] = true
            table.insert(matchedRemotes, rem)
        end
    end

    if #matchedRemotes > 0 then
        table.insert(lines, "-- [AI Cross-Referenced Remotes terhubung dengan Server Script ini]:")
        for _, rem in ipairs(matchedRemotes) do
            local rPath = formatInstancePath(rem)
            local liveRule = State.SynthesizedRules[rPath]
            table.insert(lines, string.format("do\n    local remote = game.%s", rPath))
            if liveRule then
                table.insert(lines, string.format("    -- Live Traffic Teramati: %dx panggilan | Args: (%s)", liveRule.HitCount, liveRule.ArgsPreview))
            end
            if rem:IsA("RemoteEvent") or rem:IsA("UnreliableRemoteEvent") then
                table.insert(lines, "    remote.OnServerEvent:Connect(function(player, ...)")
                table.insert(lines, "        local args = {...}")
                if liveRule and #liveRule.PropertyChanges > 0 then
                    for _, propDesc in ipairs(liveRule.PropertyChanges) do
                        local statName = propDesc:match("^leaderstats%.([%w_]+)")
                        if statName then
                            table.insert(lines, string.format("        local ls = player:FindFirstChild(\"leaderstats\")"))
                            table.insert(lines, string.format("        local stat = ls and ls:FindFirstChild(%q)", statName))
                            table.insert(lines, "        if stat and (stat:IsA(\"IntValue\") or stat:IsA(\"NumberValue\")) then stat.Value += 10 end")
                        end
                    end
                end
                table.insert(lines, "    end)")
            elseif rem:IsA("RemoteFunction") then
                table.insert(lines, "    remote.OnServerInvoke = function(player, ...)")
                if liveRule and liveRule.ReturnLuauLiteral then
                    table.insert(lines, "        -- [APEX RemoteMock] Mengembalikan data asli dari server:")
                    table.insert(lines, "        return " .. liveRule.ReturnLuauLiteral)
                else
                    table.insert(lines, "        return true")
                end
                table.insert(lines, "    end")
            end
            table.insert(lines, "end")
            table.insert(lines, "")
        end
    end

    local triggerCount = 0
    if parentInst and parentInst ~= game then
        local okDesc, desc = pcall(function() return parentInst:GetDescendants() end)
        if okDesc and type(desc) == "table" then
            for _, obj in ipairs(desc) do
                if obj:IsA("ClickDetector") then
                    triggerCount += 1
                    table.insert(lines, string.format("-- Trigger ClickDetector terdeteksi: %s", formatInstancePath(obj)))
                    table.insert(lines, string.format("game.%s.MouseClick:Connect(function(player)\n    -- Server click handler\nend)\n", formatInstancePath(obj)))
                elseif obj:IsA("ProximityPrompt") then
                    triggerCount += 1
                    table.insert(lines, string.format("-- Trigger ProximityPrompt terdeteksi: %s", formatInstancePath(obj)))
                    table.insert(lines, string.format("game.%s.Triggered:Connect(function(player)\n    -- Server prompt handler\nend)\n", formatInstancePath(obj)))
                elseif obj:IsA("TouchTransmitter") and obj.Parent and obj.Parent:IsA("BasePart") then
                    triggerCount += 1
                    table.insert(lines, string.format("-- Trigger Touched terdeteksi pada Part: %s", formatInstancePath(obj.Parent)))
                    table.insert(lines, string.format("game.%s.Touched:Connect(function(hit)\n    local player = Players:GetPlayerFromCharacter(hit.Parent)\n    if player then end\nend)\n", formatInstancePath(obj.Parent)))
                end
                if triggerCount >= 12 then break end
            end
        end
    end

    if #matchedRemotes == 0 and triggerCount == 0 and #configLines == 0 then
        table.insert(lines, "-- [Server-Side Service Script] Mengelola state global server / leaderstats / loop server.")
        table.insert(lines, "Players.PlayerAdded:Connect(function(player)")
        table.insert(lines, "    -- Inisialisasi data pemain pada server")
        table.insert(lines, "end)")
    end

    return table.concat(lines, "\n"), "AI Server-Side Behavioral Reconstructor"
end

-- Stage 3-6: Deep VM, Recursive Proto, Module Table & Bytecode Forensics Reconstructor
function AICore.ReconstructFromVM(entry: ScriptEntry): (string, string)
    local inst = entry.Instance
    local fullPath = entry.FullPath

    local lines = {
        "-- ============================================================================",
        "-- [BimSakSin AI Core v9.0 APEX] Deep VM, Recursive Proto & Bytecode Breacher",
        "-- Target Script : " .. fullPath,
        "-- ClassName     : " .. entry.ClassName,
        "-- Origin        : " .. entry.OriginCategory,
        "-- ============================================================================",
        "",
    }

    local foundAnyData = false

    local combinedClosures: {(...any) -> ...any} = {}
    local seenFn: {[any]: boolean} = {}
    local function pushClosureList(list: {(...any) -> ...any}?)
        if type(list) ~= "table" then return end
        for _, fn in ipairs(list) do
            if type(fn) == "function" and not seenFn[fn] then
                seenFn[fn] = true
                table.insert(combinedClosures, fn)
            end
        end
    end

    if inst then
        pushClosureList(State.GCClosuresByScript[inst])
    end
    pushClosureList(State.GCClosuresByPath[fullPath])
    if entry.VirtualKey then
        pushClosureList(State.VirtualOrphanClosures[entry.VirtualKey])
    end

    if #combinedClosures > 0 then
        foundAnyData = true
        table.insert(lines, string.format("-- [Stage 3: Recursive VM Closure & Proto Harvester] %d root closures (+ nested protos):", #combinedClosures))
        local visitedProtos: {[any]: boolean} = {}
        local counterBox = { count = 0 }
        for _, fn in ipairs(combinedClosures) do
            appendClosureTree(lines, fn, 0, visitedProtos, counterBox)
            if counterBox.count >= 120 then
                table.insert(lines, "-- ... (batas 120 prototypes tercapai demi kecepatan)")
                break
            end
        end
    end

    if inst and inst:IsA("ModuleScript") then
        local reqOk, modResult = pcall(require, inst)
        if reqOk and modResult ~= nil then
            foundAnyData = true
            table.insert(lines, "-- [Stage 4: AI Deep Recursive Module Export Dumper] Return Type: " .. typeof(modResult))
            local serializedModule = serializeLuauValueInline(modResult, 0, {})
            table.insert(lines, "local ModuleExport = " .. serializedModule)
            table.insert(lines, "return ModuleExport")
            table.insert(lines, "")
        end
    end

    if inst and Env.getsenv then
        local envOk, senv = pcall(Env.getsenv, inst)
        if envOk and type(senv) == "table" then
            foundAnyData = true
            table.insert(lines, "-- [Stage 5: Live Script Environment (getsenv) Globals & Functions]")
            local fnCount = 0
            local visitedEnvProtos: {[any]: boolean} = {}
            local envCounter = { count = 0 }
            for k, v in pairs(senv) do
                if type(v) == "function" then
                    fnCount += 1
                    table.insert(lines, string.format("-- Global Function: %s", tostring(k)))
                    appendClosureTree(lines, v, 0, visitedEnvProtos, envCounter)
                    if fnCount >= 35 then break end
                elseif type(v) == "table" and tostring(k) ~= "_G" and tostring(k) ~= "shared" then
                    table.insert(lines, string.format("local %s = %s", sanitizeFileName(tostring(k)), serializeLuauValueInline(v, 0, {})))
                end
            end
            table.insert(lines, "")
        end
    end

    if inst and Env.getscriptbytecode then
        local bcOk, bytecode = pcall(Env.getscriptbytecode, inst)
        if bcOk and type(bytecode) == "string" and #bytecode > 0 then
            foundAnyData = true
            local bcVer = string.byte(bytecode, 1) or 0
            table.insert(lines, string.format("-- [Stage 6: Pure-Luau Bytecode Lifter v9.0] Version: %d | Ukuran: %d bytes", bcVer, #bytecode))
            local extractedStrings = {}
            local seenStr = {}
            local detectedServices = {}
            local detectedMethods = {}
            local detectedAssets = {}
            local knownServices = {
                Workspace = true, Players = true, ReplicatedStorage = true, ReplicatedFirst = true,
                StarterGui = true, StarterPack = true, StarterPlayer = true, Lighting = true,
                TweenService = true, RunService = true, UserInputService = true, HttpService = true,
                MarketplaceService = true, CollectionService = true, SoundService = true, ContextActionService = true,
            }
            local knownCalls = {
                FireServer = true, InvokeServer = true, Connect = true, WaitForChild = true,
                FindFirstChild = true, GetService = true, Create = true, Play = true,
                Clone = true, Destroy = true, Raycast = true, SetAttribute = true, GetAttribute = true,
            }

            for token in bytecode:gmatch("[%w_%./:%- ]+") do
                local cleanTok = token:match("^%s*(.-)%s*$") or ""
                if #cleanTok >= 3 and #cleanTok <= 100 and not seenStr[cleanTok] then
                    seenStr[cleanTok] = true
                    table.insert(extractedStrings, cleanTok)
                    if knownServices[cleanTok] then
                        table.insert(detectedServices, cleanTok)
                    elseif knownCalls[cleanTok] then
                        table.insert(detectedMethods, cleanTok)
                    elseif cleanTok:find("rbxassetid://", 1, true) or cleanTok:find("http", 1, true) then
                        table.insert(detectedAssets, cleanTok)
                    end
                    if #extractedStrings >= 110 then
                        break
                    end
                end
            end

            if Config.PureBytecodeLifter and (#detectedServices > 0 or #detectedMethods > 0) then
                table.insert(lines, "-- [Lifted Pseudo-Luau Boilerplate dari Bytecode Constants]:")
                for _, svcName in ipairs(detectedServices) do
                    table.insert(lines, string.format("local %s = game:GetService(%q)", svcName, svcName))
                end
                if #detectedMethods > 0 then
                    table.insert(lines, "-- Metode VM terdeteksi: " .. table.concat(detectedMethods, ", "))
                end
                if #detectedAssets > 0 then
                    table.insert(lines, "-- Asset IDs terdeteksi: " .. table.concat(detectedAssets, ", "))
                end
                table.insert(lines, "")
            end

            if #extractedStrings > 0 then
                table.insert(lines, "-- Tabel Konstanta String & Identifier di dalam Bytecode:")
                for _, s in ipairs(extractedStrings) do
                    table.insert(lines, string.format("--   • %s", s))
                end
            end
        end
    end

    if not foundAnyData then
        if Config.AIServerScriptReconstruct and (entry.ClassName == "Script" or entry.OriginCategory == "ServerScriptService") then
            return AICore.ReconstructServerScript(entry)
        end
        table.insert(lines, "-- [Catatan AI] Script ini adalah Server Script murni tanpa bytecode client.")
        table.insert(lines, "-- Aktifkan 'AI Server-Script Behavioral Auto-Reconstructor' untuk membongkar logikanya.")
        return table.concat(lines, "\n"), "Server-Side Protected (No Client Bytecode)"
    end

    return table.concat(lines, "\n"), "APEX AI VM, Recursive Proto & Bytecode Breacher"
end

function AICore.AnalyzeScriptSemantics(entry: ScriptEntry, sourceCode: string, method: string): string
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
        string.format("🤖 AI Analisis: %s (%d baris | %d bytes)", entry.Name, lineCount, #sourceCode),
        string.format("• Metode Buka : %s", method),
        string.format("• Klasifikasi : %s", table.concat(roleTags, ", ")),
        string.format("• Remote Aktif: %s", #remList > 0 and table.concat(remList, ", ") or "Tidak ada FireServer/InvokeServer langsung"),
        string.format("• Keamanan    : %s", #securityFlags > 0 and table.concat(securityFlags, "; ") or "Bersih (Tidak ada panggilan Kick/Anti-Cheat)"),
    }
    return table.concat(report, "\n")
end

local function isInvalidDecompileStub(src: string): boolean
    if #src == 0 then return true end
    local head = src:sub(1, 140):lower()
    if head:find("failed to decompile", 1, true)
        or head:find("unable to decompile", 1, true)
        or head:find("no bytecode", 1, true)
        or head:find("decompiler is not", 1, true)
    then
        return true
    end
    return false
end

function AICore.OpenScript(entry: ScriptEntry): (string, string, string)
    if entry.CachedSource and entry.AIReport and entry.UnlockMethod then
        return entry.CachedSource, entry.AIReport, entry.UnlockMethod
    end

    local inst = entry.Instance
    local rawSource: string? = nil
    local unlockMethod = "Direct Source"

    if inst then
        if Env.decompile then
            local ok, res = pcall(Env.decompile, inst)
            if ok and type(res) == "string" and not isInvalidDecompileStub(res) then
                rawSource = res
                unlockMethod = "APEX AI + Native Decompiler"
            end
        end
        if not rawSource and Env.disassemble then
            local ok, res = pcall(Env.disassemble, inst)
            if ok and type(res) == "string" and not isInvalidDecompileStub(res) then
                rawSource = res
                unlockMethod = "APEX AI + Bytecode Disassembler"
            end
        end
        if not rawSource then
            local ok, src = pcall(function()
                return (inst :: any).Source
            end)
            if ok and type(src) == "string" and #src > 0 then
                rawSource = src
                unlockMethod = "Direct Source Property"
            end
        end
    end

    if not rawSource and Config.AIBytecodeReconstruction then
        rawSource, unlockMethod = AICore.ReconstructFromVM(entry)
    elseif not rawSource then
        rawSource = "-- [BimSakSin AI] Script terkunci. Aktifkan 'AI Bytecode Reconstruction' di tab AI Script Breacher."
        unlockMethod = "Locked"
    end

    local formattedSource = AICore.SmartFormatLuau(rawSource)
    local aiReport = AICore.AnalyzeScriptSemantics(entry, formattedSource, unlockMethod)

    entry.CachedSource = formattedSource
    entry.AIReport = aiReport
    entry.UnlockMethod = unlockMethod
    return formattedSource, aiReport, unlockMethod
end

-- ================================================================================
-- 6. 7-PASS OMNISCIENT WHOLE-MAP & VM SCRIPT BREACHER (INCLUDING SPOOFED & ORPHANED)
-- ================================================================================
local function scanAllScriptsInMap(onProgress: ((number, string) -> ())?): {ScriptEntry}
    local catalog: {ScriptEntry} = {}
    local seen = {} :: {[Instance]: boolean}
    local seenPaths = {} :: {[string]: boolean}
    local gcMap = {} :: {[Instance]: {(...any) -> ...any}}
    local gcPathMap = {} :: {[string]: {(...any) -> ...any}}
    local virtualOrphans = {} :: {[string]: {(...any) -> ...any}}
    local remotesFound: {Instance} = {}
    local seenRemotes = {} :: {[Instance]: boolean}
    local counter = 0

    local remoteClasses: {[string]: boolean} = {
        RemoteEvent = true,
        RemoteFunction = true,
        UnreliableRemoteEvent = true,
        BindableEvent = true,
        BindableFunction = true,
    }

    local function registerScript(inst: Instance, originCat: string, isNil: boolean)
        if remoteClasses[inst.ClassName] and not seenRemotes[inst] then
            seenRemotes[inst] = true
            table.insert(remotesFound, inst)
        end
        if seen[inst] then return end
        local okIsLua, isLua = pcall(function()
            return inst:IsA("LuaSourceContainer")
        end)
        if not okIsLua or not isLua then return end

        local fullPath = "(nil)." .. tostring(inst.Name)
        pcall(function()
            fullPath = inst:GetFullName()
        end)
        if fullPath:find("BimSakSin", 1, true) then return end

        seen[inst] = true
        seenPaths[fullPath] = true
        counter += 1
        table.insert(catalog, {
            Id = counter,
            Instance = inst :: LuaSourceContainer,
            VirtualKey = nil,
            Name = inst.Name,
            ClassName = inst.ClassName,
            FullPath = fullPath,
            OriginCategory = originCat,
            IsNilParented = isNil or (inst.Parent == nil),
            IsVirtualOrphan = false,
            CachedSource = nil,
            AIReport = nil,
            UnlockMethod = nil,
        })
    end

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
        "Chat",
        "LocalizationService",
        "TextChatService",
        "JointsService",
        "TweenService",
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
            onProgress(sIdx / (#allServices + 6), "Pass 1/7: Memindai " .. svc.Name)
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
                if os.clock() - lastYield > 0.004 then
                    task.wait()
                    lastYield = os.clock()
                end
            end
        end
    end

    for _, getter in ipairs({Env.getscripts, Env.getrunningscripts}) do
        if getter then
            if onProgress then
                onProgress(0.56, "Pass 2/7: Memindai memori VM (getscripts & running)...")
            end
            local ok, list = pcall(getter)
            if ok and type(list) == "table" then
                for _, scr in ipairs(list) do
                    if typeof(scr) == "Instance" then
                        registerScript(scr, "VM_Active", scr.Parent == nil)
                    end
                    if os.clock() - lastYield > 0.004 then
                        task.wait()
                        lastYield = os.clock()
                    end
                end
            end
        end
    end

    if Env.getloadedmodules then
        if onProgress then
            onProgress(0.65, "Pass 3/7: Memindai seluruh ModuleScript aktif di VM...")
        end
        local ok, mods = pcall(Env.getloadedmodules)
        if ok and type(mods) == "table" then
            for _, mod in ipairs(mods) do
                if typeof(mod) == "Instance" then
                    registerScript(mod, "LoadedModule", mod.Parent == nil)
                end
                if os.clock() - lastYield > 0.004 then
                    task.wait()
                    lastYield = os.clock()
                end
            end
        end
    end

    if Config.IncludePlayerAndNilScripts and Env.getnilinstances then
        if onProgress then
            onProgress(0.74, "Pass 4/7: Membongkar script tersembunyi di Nil-Parent...")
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
                if os.clock() - lastYield > 0.004 then
                    task.wait()
                    lastYield = os.clock()
                end
            end
        end
    end

    if Config.AIDeepGCScan and Env.getgc and Env.getfenv then
        if onProgress then
            onProgress(0.84, "Pass 5/7: Anti-Dump Spoof Bypass & GC Closure Harvester...")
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
                        local scr = (envOk and type(fEnv) == "table") and rawget(fEnv, "script") or nil
                        local protoSrc = Config.AIAntiDumpBypass and safeDebugInfo(item, "s") or nil
                        local cleanSrcPath = (type(protoSrc) == "string") and protoSrc:gsub("^@", "") or ""

                        if typeof(scr) == "Instance" then
                            registerScript(scr, "GC_Recovered", scr.Parent == nil)
                            if seen[scr] then
                                if not gcMap[scr] then gcMap[scr] = {} end
                                table.insert(gcMap[scr], item)
                            end
                        elseif #cleanSrcPath > 0
                            and not cleanSrcPath:find("BimSakSin", 1, true)
                            and not cleanSrcPath:find("^%[C%]")
                            and not cleanSrcPath:find("^@?%[string")
                        then
                            if not gcPathMap[cleanSrcPath] then
                                gcPathMap[cleanSrcPath] = {}
                            end
                            table.insert(gcPathMap[cleanSrcPath], item)

                            if not seenPaths[cleanSrcPath] and not virtualOrphans[cleanSrcPath] then
                                virtualOrphans[cleanSrcPath] = {}
                                counter += 1
                                local shortName = cleanSrcPath:match("([^%.]+)$") or "OrphanedClosure"
                                table.insert(catalog, {
                                    Id = counter,
                                    Instance = nil,
                                    VirtualKey = cleanSrcPath,
                                    Name = shortName,
                                    ClassName = "LocalScript",
                                    FullPath = cleanSrcPath,
                                    OriginCategory = "VM_Orphaned",
                                    IsNilParented = true,
                                    IsVirtualOrphan = true,
                                    CachedSource = nil,
                                    AIReport = nil,
                                    UnlockMethod = nil,
                                })
                            end
                            if virtualOrphans[cleanSrcPath] then
                                table.insert(virtualOrphans[cleanSrcPath], item)
                            end
                        end
                    end
                end
                if os.clock() - lastYield > 0.004 then
                    task.wait()
                    lastYield = os.clock()
                end
            end
        end
    end

    if onProgress then
        onProgress(0.95, "Pass 6-7/7: Mengindeks Prototype Tree & Remote Bridges...")
    end

    State.GCClosuresByScript = gcMap
    State.GCClosuresByPath = gcPathMap
    State.VirtualOrphanClosures = virtualOrphans
    State.MapRemotesCache = remotesFound
    State.ScriptCatalog = catalog
    return catalog
end

-- ================================================================================
-- 6B. HUBEXT APEX SUITE v9.0:
--     [1] Unified Single-Loop 60FPS Render + Adaptive FPS-Guard
--     [2] Autonomous Chunk-Sweeper (StreamingEnabled Conqueror)
--     [3] Traffic-to-Server-Script Synthesizer + RemoteFunction Return Mock Engine
--     [4] Terrain Voxel-to-GreedyMesh 3D Part Converter
--     [5] Raycast CSG Union Doorway/Arch Splitter (SmartGeometryRebuilder)
--     [6] Live NPC Animation & Rig Cloner (VFXAndRigCloner)
--     [7] Multi-Place Universe Crawler & Auto-Hopper
-- ================================================================================
local HubExt = {}
local RemoteSpyBoxRef: TextLabel? = nil
local FPSStatusLabelRef: TextLabel? = nil
local SnapshotStatusRef: TextLabel? = nil

-- [1] Unified Master Loop (Fixes Bug #2: Single RenderStepped + Heartbeat Throttle)
function HubExt.StartUnifiedEngineLoop()
    local accumTime = 0
    local frames = 0
    trackConn(RunService.RenderStepped:Connect(function(dt: number)
        for _, cb in ipairs(State.LogoCallbacks) do
            pcall(cb)
        end
        if dt <= 0 or dt > 1 then return end
        frames += 1
        accumTime += dt
        if accumTime >= 0.5 then
            local fps = math.clamp(math.floor((frames / accumTime) + 0.5), 1, 240)
            State.CurrentFPS = fps
            frames = 0
            accumTime = 0

            local baseBudget = tonumber(Config.FrameBudgetMs) or 4
            if Config.AdaptiveFPSGuard then
                if fps >= 50 then
                    State.DynamicBudgetMs = baseBudget
                elseif fps >= 35 then
                    State.DynamicBudgetMs = math.min(baseBudget, 2.5)
                else
                    State.DynamicBudgetMs = 1.5
                end
            else
                State.DynamicBudgetMs = baseBudget
            end

            if FPSStatusLabelRef then
                FPSStatusLabelRef.Text = string.format(
                    "⚡ FPS: %d | Budget: %.1fms | Rules: %d | MockReturns: %d",
                    State.CurrentFPS,
                    State.DynamicBudgetMs,
                    State.SynthesizedCount,
                    State.RecordedReturnsCount
                )
            end
        end
    end))
end

function HubExt.GetBudgetSeconds(): number
    local ms = Config.AdaptiveFPSGuard and State.DynamicBudgetMs or (tonumber(Config.FrameBudgetMs) or 4)
    return math.clamp(ms, 1, 20) / 1000
end

-- [2] Autonomous Chunk-Sweeper (StreamingEnabled Conqueror)
function HubExt.RunAutonomousChunkSweep(onProgress: ((number, string) -> ())?): number
    if State.IsSweepingChunks then
        return 0
    end
    State.IsSweepingChunks = true
    local sweptPoints = 0

    local center = Vector3.new(0, 30, 0)
    local char = LocalPlayer and LocalPlayer.Character
    if char then
        local hrp = char:FindFirstChild("HumanoidRootPart")
        if hrp and hrp:IsA("BasePart") then
            center = hrp.Position
        end
    end

    local radius = math.clamp(tonumber(Config.ChunkSweepRadius) or 1200, 200, 6000)
    local steps = math.clamp(math.floor(tonumber(Config.ChunkSweepGridSteps) or 4), 2, 8)
    local points: {Vector3} = {}

    local okWsDesc, wsDesc = pcall(function() return workspace:GetDescendants() end)
    if okWsDesc and type(wsDesc) == "table" then
        for _, inst in ipairs(wsDesc) do
            if typeof(inst) == "Instance" then
                if inst:IsA("SpawnLocation") then
                    table.insert(points, inst.Position + Vector3.new(0, 15, 0))
                elseif inst.Parent == workspace and inst:IsA("Model") then
                    local okP, cf = pcall(function() return inst:GetPivot() end)
                    if okP and typeof(cf) == "CFrame" and (cf.Position - center).Magnitude <= radius * 1.5 then
                        table.insert(points, cf.Position + Vector3.new(0, 20, 0))
                    end
                end
            end
            if #points >= 16 then break end
        end
    end

    local half = radius
    local stepSize = (half * 2) / math.max(steps - 1, 1)
    for gx = 0, steps - 1 do
        for gz = 0, steps - 1 do
            local px = center.X - half + gx * stepSize
            local pz = center.Z - half + gz * stepSize
            table.insert(points, Vector3.new(px, center.Y + 25, pz))
        end
    end

    local prevFocus: BasePart? = nil
    pcall(function()
        prevFocus = (LocalPlayer :: any).ReplicationFocus
    end)

    local focusAnchor = Instance.new("Part")
    focusAnchor.Name = HttpService:GenerateGUID(false):gsub("%-", "")
    focusAnchor.Anchored = true
    focusAnchor.CanCollide = false
    focusAnchor.CanTouch = false
    focusAnchor.CanQuery = false
    focusAnchor.Transparency = 1
    focusAnchor.Size = Vector3.new(1, 1, 1)
    focusAnchor.Parent = workspace

    local totalPts = math.max(#points, 1)
    for idx, pt in ipairs(points) do
        if State.CancelRequested then break end
        sweptPoints += 1
        if onProgress then
            onProgress(idx / totalPts, string.format("Anti-StreamOut Sweeper: Zona (%d/%d) [%.0f, %.0f]", idx, totalPts, pt.X, pt.Z))
        end
        pcall(function()
            focusAnchor.CFrame = CFrame.new(pt)
            ;(LocalPlayer :: any).ReplicationFocus = focusAnchor
        end)
        pcall(function()
            if typeof((LocalPlayer :: any).RequestStreamAroundAsync) == "function" then
                (LocalPlayer :: any):RequestStreamAroundAsync(pt, 0.35)
            end
        end)
        task.wait(0.06)
    end

    pcall(function()
        ;(LocalPlayer :: any).ReplicationFocus = prevFocus
    end)
    pcall(function()
        focusAnchor:Destroy()
    end)

    State.IsSweepingChunks = false
    return sweptPoints
end

-- [3] Area Clipper (Spatial Radius Map Cropper)
function HubExt.GetClipOrigin(): Vector3
    if State.ClipOrigin then
        return State.ClipOrigin
    end
    local char = LocalPlayer and LocalPlayer.Character
    if char then
        local hrp = char:FindFirstChild("HumanoidRootPart")
        if hrp and hrp:IsA("BasePart") then
            return hrp.Position
        end
    end
    local cam = workspace.CurrentCamera
    if cam then
        return cam.CFrame.Position
    end
    return Vector3.new(0, 0, 0)
end

function HubExt.SetClipOriginToPlayer(): Vector3
    local pos = HubExt.GetClipOrigin()
    local char = LocalPlayer and LocalPlayer.Character
    if char then
        local hrp = char:FindFirstChild("HumanoidRootPart")
        if hrp and hrp:IsA("BasePart") then
            pos = hrp.Position
        end
    end
    State.ClipOrigin = pos
    return pos
end

function HubExt.IsInstanceWithinClip(inst: Instance): boolean
    if not Config.UseAreaClipper then
        return true
    end
    local radius = math.max(tonumber(Config.AreaClipRadius) or 500, 50)
    local origin = HubExt.GetClipOrigin()

    if inst:IsA("Terrain") or inst:IsA("Camera") or inst:IsA("Sky") or inst:IsA("Atmosphere") then
        return true
    end
    if inst:IsA("BasePart") then
        local dist = (inst.Position - origin).Magnitude
        if dist > radius then
            State.ClippedOutParts += 1
            return false
        end
        return true
    end
    if inst:IsA("Model") then
        local okBB, cf, size = pcall(function()
            return inst:GetBoundingBox()
        end)
        if okBB and typeof(cf) == "CFrame" and typeof(size) == "Vector3" then
            local halfDiag = size.Magnitude * 0.5
            local dist = (cf.Position - origin).Magnitude
            if dist - halfDiag > radius then
                return false
            end
        end
    end
    return true
end

-- [4] Delta-Snapshot & Multi-Stage Merger
function HubExt.ComputeFingerprint(inst: Instance): string
    local path = inst.Name
    pcall(function() path = inst:GetFullName() end)
    if inst:IsA("BasePart") then
        local p = inst.Position
        local s = inst.Size
        return string.format("%s|%s|%.1f,%.1f,%.1f|%.1f,%.1f,%.1f", inst.ClassName, path, p.X, p.Y, p.Z, s.X, s.Y, s.Z)
    end
    return string.format("%s|%s", inst.ClassName, path)
end

function HubExt.CaptureBaseSnapshot(): number
    local fpMap: {[string]: boolean} = {}
    local count = 0
    local lastYield = os.clock()
    local roots = {
        safeGetService("Workspace"),
        safeGetService("ReplicatedStorage"),
        safeGetService("StarterGui"),
    }
    for _, root in ipairs(roots) do
        if root then
            local ok, desc = pcall(function() return root:GetDescendants() end)
            if ok and type(desc) == "table" then
                for _, item in ipairs(desc) do
                    local okPath, fullP = pcall(function() return item:GetFullName() end)
                    if typeof(item) == "Instance" and (not okPath or not tostring(fullP):find("BimSakSin", 1, true)) then
                        local fp = HubExt.ComputeFingerprint(item)
                        if not fpMap[fp] then
                            fpMap[fp] = true
                            count += 1
                        end
                    end
                    if os.clock() - lastYield > HubExt.GetBudgetSeconds() then
                        task.wait()
                        lastYield = os.clock()
                    end
                end
            end
        end
    end
    State.BaseSnapshotFingerprints = fpMap
    State.BaseSnapshotCount = count
    State.DeltaNewCount = 0
    if SnapshotStatusRef then
        SnapshotStatusRef.Text = string.format("📸 Base Snapshot: %d objek terkunci (Mainkan/upgrade lalu klik Export Delta)", count)
    end
    return count
end

function HubExt.ScanDeltaDiff(): number
    if State.BaseSnapshotCount == 0 then
        return 0
    end
    local newCount = 0
    local lastYield = os.clock()
    local roots = {
        safeGetService("Workspace"),
        safeGetService("ReplicatedStorage"),
        safeGetService("StarterGui"),
    }
    for _, root in ipairs(roots) do
        if root then
            local ok, desc = pcall(function() return root:GetDescendants() end)
            if ok and type(desc) == "table" then
                for _, item in ipairs(desc) do
                    local okPath, fullP = pcall(function() return item:GetFullName() end)
                    if typeof(item) == "Instance" and (not okPath or not tostring(fullP):find("BimSakSin", 1, true)) then
                        local fp = HubExt.ComputeFingerprint(item)
                        if not State.BaseSnapshotFingerprints[fp] then
                            newCount += 1
                        end
                    end
                    if os.clock() - lastYield > HubExt.GetBudgetSeconds() then
                        task.wait()
                        lastYield = os.clock()
                    end
                end
            end
        end
    end
    State.DeltaNewCount = newCount
    if SnapshotStatusRef then
        SnapshotStatusRef.Text = string.format("🧬 Delta Terdeteksi: +%d objek baru sejak Base Snapshot (%d base)", newCount, State.BaseSnapshotCount)
    end
    return newCount
end

-- [NEW FEATURE #2] Raycast CSG Union Doorway / Arch Splitter (SmartGeometryRebuilder)
function HubExt.TrySerializeHollowCSGUnion(xmlBuf: {string}, inst: BasePart, refCounter: number, refMap: {[Instance]: string}?): (boolean, number)
    if not (Config.SmartCSGRaycastSplit and (inst:IsA("UnionOperation") or inst:IsA("NegateOperation"))) then
        return false, refCounter
    end
    local size = inst.Size
    if size.X < 5 or size.Y < 6 then
        return false, refCounter
    end

    local cf = inst.CFrame
    local params = RaycastParams.new()
    params.FilterType = Enum.RaycastFilterType.Include
    params.FilterDescendantsInstances = { inst }

    -- Probe center-bottom doorway opening vs top header and left/right pillars
    local centerOrigin = cf:PointToWorldSpace(Vector3.new(0, -size.Y * 0.15, size.Z * 0.65))
    local centerDir = cf:VectorToWorldSpace(Vector3.new(0, 0, -size.Z * 1.3))
    local hitCenter = workspace:Raycast(centerOrigin, centerDir, params)

    local leftOrigin = cf:PointToWorldSpace(Vector3.new(-size.X * 0.36, 0, size.Z * 0.65))
    local hitLeft = workspace:Raycast(leftOrigin, centerDir, params)

    local rightOrigin = cf:PointToWorldSpace(Vector3.new(size.X * 0.36, 0, size.Z * 0.65))
    local hitRight = workspace:Raycast(rightOrigin, centerDir, params)

    local topOrigin = cf:PointToWorldSpace(Vector3.new(0, size.Y * 0.36, size.Z * 0.65))
    local hitTop = workspace:Raycast(topOrigin, centerDir, params)

    -- Hollow center with solid side pillars & top lintel -> split into 3 passable Parts!
    if hitCenter == nil and hitLeft ~= nil and hitRight ~= nil and hitTop ~= nil then
        local pillarW = size.X * 0.24
        local lintelH = size.Y * 0.24
        local pillarH = size.Y - lintelH

        local segments = {
            {
                name = inst.Name .. "_LeftPillar",
                subSize = Vector3.new(pillarW, pillarH, size.Z),
                subCf = cf * CFrame.new(-(size.X * 0.5 - pillarW * 0.5), -lintelH * 0.5, 0),
            },
            {
                name = inst.Name .. "_RightPillar",
                subSize = Vector3.new(pillarW, pillarH, size.Z),
                subCf = cf * CFrame.new((size.X * 0.5 - pillarW * 0.5), -lintelH * 0.5, 0),
            },
            {
                name = inst.Name .. "_TopLintel",
                subSize = Vector3.new(size.X, lintelH, size.Z),
                subCf = cf * CFrame.new(0, size.Y * 0.5 - lintelH * 0.5, 0),
            },
        }

        local wrapperRef = refMap and refMap[inst] or nil
        if not wrapperRef then
            refCounter += 1
            wrapperRef = string.format("RBX%08d", refCounter)
        end
        table.insert(xmlBuf, string.format('<Item class="Model" referent="%s">', wrapperRef))
        table.insert(xmlBuf, string.format('<Properties><string name="Name">%s_SmartCSG</string></Properties>', escapeXml(inst.Name)))

        for _, seg in ipairs(segments) do
            refCounter += 1
            State.TotalParts += 1
            table.insert(xmlBuf, string.format('<Item class="Part" referent="RBX%08d"><Properties>', refCounter))
            table.insert(xmlBuf, string.format('<string name="Name">%s</string>', escapeXml(seg.name)))
            table.insert(xmlBuf, string.format("<bool name=\"Anchored\">%s</bool>", tostring(inst.Anchored)))
            table.insert(xmlBuf, string.format("<bool name=\"CanCollide\">%s</bool>", tostring(inst.CanCollide)))
            serializeColor3Uint8(xmlBuf, "Color3uint8", inst.Color)
            table.insert(xmlBuf, string.format("<token name=\"Material\">%d</token>", inst.Material.Value))
            serializeCFrame(xmlBuf, "CFrame", seg.subCf)
            serializeVector3(xmlBuf, "size", seg.subSize)
            table.insert(xmlBuf, string.format("<float name=\"Transparency\">%s</float>", formatFloat(inst.Transparency)))
            table.insert(xmlBuf, "</Properties></Item>")
        end

        table.insert(xmlBuf, "</Item>")
        State.CSGSplitCount += 1
        return true, refCounter
    end

    return false, refCounter
end

-- [NEW FEATURE #3] Full Animation, Sound & Rig Live-Capture (VFXAndRigCloner)
function HubExt.CaptureLiveAnimations(): {CapturedAnimRecord}
    local records: {CapturedAnimRecord} = {}
    local seenRigAnim: {[string]: boolean} = {}
    if not Config.CaptureLiveAnimations then
        State.CapturedAnimations = records
        return records
    end

    local ws = safeGetService("Workspace")
    if not ws then
        return records
    end
    local okDesc, desc = pcall(function() return ws:GetDescendants() end)
    if not okDesc or type(desc) ~= "table" then
        return records
    end

    for _, inst in ipairs(desc) do
        if typeof(inst) == "Instance" and (inst:IsA("Animator") or inst:IsA("Humanoid") or inst:IsA("AnimationController")) then
            local rigModel = inst:FindFirstAncestorOfClass("Model")
            if rigModel and Players:GetPlayerFromCharacter(rigModel) == nil and not formatInstancePath(rigModel):find("BimSakSin", 1, true) then
                local okTracks, tracks = pcall(function()
                    return (inst :: any):GetPlayingAnimationTracks()
                end)
                if okTracks and type(tracks) == "table" then
                    for _, trk in ipairs(tracks) do
                        local animObj = trk and trk.Animation
                        if animObj and type(animObj.AnimationId) == "string" and #animObj.AnimationId > 0 then
                            local rigPath = formatInstancePath(rigModel)
                            local key = rigPath .. "|" .. animObj.AnimationId
                            if not seenRigAnim[key] then
                                seenRigAnim[key] = true
                                table.insert(records, {
                                    RigPath = rigPath,
                                    AnimationId = animObj.AnimationId,
                                    Speed = tonumber(trk.Speed) or 1,
                                    Looped = (trk.Looped == true),
                                })
                            end
                        end
                    end
                end
            end
        end
        if #records >= 90 then break end
    end

    State.CapturedAnimations = records
    return records
end

function HubExt.GenerateLiveAnimationPlayerSource(placeName: string, placeId: number): string
    local lines = {
        "-- ============================================================================",
        "-- BimSakSin Hub v9.0 APEX — Live NPC Animation & Rig Cloner",
        string.format("-- Place: %s (ID: %d) | Captured Animation Tracks: %d", placeName, placeId, #State.CapturedAnimations),
        "-- Otomatis memutar ulang animasi idle/aksi NPC & Rig saat Play-Test di Studio!",
        "-- ============================================================================",
        "local function resolvePath(pathStr: string): Instance?",
        "    local segs = string.split(pathStr, \".\")",
        "    local cur: Instance? = game",
        "    for i, s in ipairs(segs) do",
        "        if i == 1 then",
        "            local ok, svc = pcall(function() return game:GetService(s) end)",
        "            cur = (ok and svc) or game:FindFirstChild(s)",
        "        elseif cur then",
        "            cur = cur:FindFirstChild(s)",
        "        end",
        "        if not cur then return nil end",
        "    end",
        "    return cur",
        "end",
        "",
    }

    for idx, rec in ipairs(State.CapturedAnimations) do
        table.insert(lines, string.format("do -- [%02d] %s", idx, rec.RigPath))
        table.insert(lines, string.format("    local rig = resolvePath(%q)", rec.RigPath))
        table.insert(lines, "    if rig then")
        table.insert(lines, "        local animCtrl = rig:FindFirstChildOfClass(\"Humanoid\") or rig:FindFirstChildOfClass(\"AnimationController\")")
        table.insert(lines, "        if animCtrl then")
        table.insert(lines, "            local animator = animCtrl:FindFirstChildOfClass(\"Animator\") or Instance.new(\"Animator\", animCtrl)")
        table.insert(lines, "            local anim = Instance.new(\"Animation\")")
        table.insert(lines, string.format("            anim.AnimationId = %q", rec.AnimationId))
        table.insert(lines, "            local ok, track = pcall(function() return animator:LoadAnimation(anim) end)")
        table.insert(lines, "            if ok and track then")
        table.insert(lines, string.format("                track.Looped = %s", tostring(rec.Looped or true)))
        table.insert(lines, string.format("                track:Play(0.1, 1, %.2f)", rec.Speed))
        table.insert(lines, "            end")
        table.insert(lines, "        end")
        table.insert(lines, "    end")
        table.insert(lines, "end")
    end

    return table.concat(lines, "\n")
end

-- [NEW FEATURE #4] Multi-Place Universe Crawler & Sub-Place Teleporter
function HubExt.ScanUniverseSubPlaces(): {UniversePlaceEntry}
    local list: {UniversePlaceEntry} = {}
    local assetSvc = safeGetService("AssetService")
    if assetSvc and typeof((assetSvc :: any).GetGamePlacesAsync) == "function" then
        local okPages, pages = pcall(function()
            return (assetSvc :: any):GetGamePlacesAsync()
        end)
        if okPages and pages then
            while true do
                local okCur, items = pcall(function() return pages:GetCurrentPage() end)
                if okCur and type(items) == "table" then
                    for _, entry in ipairs(items) do
                        if type(entry) == "table" and entry.PlaceId then
                            table.insert(list, {
                                PlaceId = tonumber(entry.PlaceId) or 0,
                                Name = tostring(entry.Name or ("SubPlace_" .. tostring(entry.PlaceId))),
                            })
                        end
                    end
                end
                if pages.IsFinished or #list >= 30 then
                    break
                end
                local okNext = pcall(function() pages:AdvanceToNextPageAsync() end)
                if not okNext then break end
            end
        end
    end
    if #list == 0 then
        local curId, curName = getPlaceInfo()
        table.insert(list, { PlaceId = curId, Name = curName .. " (Current Place)" })
    end
    State.UniversePlaces = list
    return list
end

-- [5] Terrain Voxel-to-GreedyMesh 3D Part Converter
local TERRAIN_MATERIAL_COLORS: {[Enum.Material]: Color3} = {
    [Enum.Material.Grass] = Color3.fromRGB(91, 154, 76),
    [Enum.Material.Sand] = Color3.fromRGB(226, 204, 152),
    [Enum.Material.Rock] = Color3.fromRGB(118, 118, 122),
    [Enum.Material.Ground] = Color3.fromRGB(116, 94, 72),
    [Enum.Material.Snow] = Color3.fromRGB(240, 244, 250),
    [Enum.Material.Ice] = Color3.fromRGB(165, 215, 245),
    [Enum.Material.Water] = Color3.fromRGB(52, 132, 196),
    [Enum.Material.Mud] = Color3.fromRGB(92, 74, 58),
    [Enum.Material.Slate] = Color3.fromRGB(88, 92, 98),
    [Enum.Material.Concrete] = Color3.fromRGB(158, 158, 162),
    [Enum.Material.Brick] = Color3.fromRGB(162, 84, 68),
    [Enum.Material.Cobblestone] = Color3.fromRGB(128, 124, 118),
    [Enum.Material.WoodPlanks] = Color3.fromRGB(152, 112, 74),
    [Enum.Material.Sandstone] = Color3.fromRGB(196, 158, 112),
    [Enum.Material.Basalt] = Color3.fromRGB(54, 56, 62),
    [Enum.Material.CrackedLava] = Color3.fromRGB(225, 86, 34),
    [Enum.Material.Glacier] = Color3.fromRGB(185, 230, 255),
    [Enum.Material.LeafyGrass] = Color3.fromRGB(78, 142, 62),
    [Enum.Material.Salt] = Color3.fromRGB(245, 245, 248),
    [Enum.Material.Limestone] = Color3.fromRGB(214, 206, 186),
    [Enum.Material.Pavement] = Color3.fromRGB(136, 138, 142),
}

function HubExt.SerializeTerrainGreedyMesh(xmlBuf: {string}, refCounterStart: number, onProgress: ((number, string) -> ())?): (number, number)
    local refCounter = refCounterStart
    local terrain = workspace:FindFirstChildOfClass("Terrain")
    if not terrain then
        return refCounter, 0
    end

    local origin = HubExt.GetClipOrigin()
    local radius = math.clamp(tonumber(Config.TerrainScanRadius) or 320, 80, 800)
    local res = 4

    local minV = Vector3.new(
        math.floor((origin.X - radius) / res) * res,
        math.floor((origin.Y - 56) / res) * res,
        math.floor((origin.Z - radius) / res) * res
    )
    local maxV = Vector3.new(
        math.ceil((origin.X + radius) / res) * res,
        math.ceil((origin.Y + 120) / res) * res,
        math.ceil((origin.Z + radius) / res) * res
    )

    local maxCellsXZ = 56
    local maxCellsY = 44
    local sx = math.min(math.floor((maxV.X - minV.X) / res), maxCellsXZ)
    local sy = math.min(math.floor((maxV.Y - minV.Y) / res), maxCellsY)
    local sz = math.min(math.floor((maxV.Z - minV.Z) / res), maxCellsXZ)
    if sx <= 0 or sy <= 0 or sz <= 0 then
        return refCounter, 0
    end

    local region = Region3.new(minV, minV + Vector3.new(sx * res, sy * res, sz * res))
    local okRead, materials, occupancies = pcall(function()
        return terrain:ReadVoxels(region, res)
    end)
    if not okRead or type(materials) ~= "table" or type(occupancies) ~= "table" then
        return refCounter, 0
    end

    local visited: {[number]: boolean} = {}
    local function cellIdx(x: number, y: number, z: number): number
        return ((x - 1) * sy + (y - 1)) * sz + z
    end

    local function isSolidSame(x: number, y: number, z: number, targetMat: Enum.Material): boolean
        if x < 1 or x > sx or y < 1 or y > sy or z < 1 or z > sz then
            return false
        end
        if visited[cellIdx(x, y, z)] then
            return false
        end
        local mat = materials[x][y][z]
        local occ = occupancies[x][y][z]
        return mat == targetMat and occ >= 0.35
    end

    refCounter += 1
    table.insert(xmlBuf, string.format('<Item class="Folder" referent="RBX%08d">', refCounter))
    table.insert(xmlBuf, '<Properties><string name="Name">BimSakSin_Terrain_GreedyMesh</string></Properties>')

    local createdParts = 0
    local lastYield = os.clock()

    for x = 1, sx do
        if State.CancelRequested then break end
        if onProgress and (x % 6 == 0) then
            onProgress(x / sx, string.format("Terrain GreedyMesh: Layer %d/%d (%d Parts)", x, sx, createdParts))
        end
        for y = 1, sy do
            for z = 1, sz do
                local idx = cellIdx(x, y, z)
                if not visited[idx] then
                    local mat = materials[x][y][z]
                    local occ = occupancies[x][y][z]
                    if mat ~= Enum.Material.Air and occ >= 0.35 then
                        local w = 1
                        while isSolidSame(x, y, z + w, mat) do
                            w += 1
                        end
                        local h = 1
                        local canGrowY = true
                        while canGrowY and (y + h <= sy) do
                            for dz = 0, w - 1 do
                                if not isSolidSame(x, y + h, z + dz, mat) then
                                    canGrowY = false
                                    break
                                end
                            end
                            if canGrowY then
                                h += 1
                            end
                        end
                        local d = 1
                        local canGrowX = true
                        while canGrowX and (x + d <= sx) do
                            for dy = 0, h - 1 do
                                for dz = 0, w - 1 do
                                    if not isSolidSame(x + d, y + dy, z + dz, mat) then
                                        canGrowX = false
                                        break
                                    end
                                end
                                if not canGrowX then break end
                            end
                            if canGrowX then
                                d += 1
                            end
                        end

                        for dx = 0, d - 1 do
                            for dy = 0, h - 1 do
                                for dz = 0, w - 1 do
                                    visited[cellIdx(x + dx, y + dy, z + dz)] = true
                                end
                            end
                        end

                        local partSize = Vector3.new(d * res, h * res, w * res)
                        local partPos = minV + Vector3.new(
                            (x - 1) * res + partSize.X * 0.5,
                            (y - 1) * res + partSize.Y * 0.5,
                            (z - 1) * res + partSize.Z * 0.5
                        )
                        local col = TERRAIN_MATERIAL_COLORS[mat] or Color3.fromRGB(122, 128, 120)
                        local isWater = (mat == Enum.Material.Water)

                        createdParts += 1
                        refCounter += 1
                        table.insert(xmlBuf, string.format('<Item class="Part" referent="RBX%08d">', refCounter))
                        table.insert(xmlBuf, "<Properties>")
                        table.insert(xmlBuf, string.format('<string name="Name">Terrain_%s_%d</string>', tostring(mat.Name), createdParts))
                        table.insert(xmlBuf, "<bool name=\"Anchored\">true</bool>")
                        table.insert(xmlBuf, string.format("<bool name=\"CanCollide\">%s</bool>", tostring(not isWater)))
                        table.insert(xmlBuf, string.format("<Color3 name=\"Color3\"><R>%.4f</R><G>%.4f</G><B>%.4f</B></Color3>", col.R, col.G, col.B))
                        serializeColor3Uint8(xmlBuf, "Color3uint8", col)
                        table.insert(xmlBuf, string.format("<token name=\"Material\">%d</token>", mat.Value))
                        table.insert(xmlBuf, string.format("<float name=\"Transparency\">%s</float>", isWater and "0.45" or "0"))
                        table.insert(xmlBuf, "<CoordinateFrame name=\"CFrame\">")
                        table.insert(xmlBuf, string.format("<X>%.3f</X><Y>%.3f</Y><Z>%.3f</Z>", partPos.X, partPos.Y, partPos.Z))
                        table.insert(xmlBuf, "<R00>1</R00><R01>0</R01><R02>0</R02><R10>0</R10><R11>1</R11><R12>0</R12><R20>0</R20><R21>0</R21><R22>1</R22>")
                        table.insert(xmlBuf, "</CoordinateFrame>")
                        table.insert(xmlBuf, string.format("<Vector3 name=\"size\"><X>%.3f</X><Y>%.3f</Y><Z>%.3f</Z></Vector3>", partSize.X, partSize.Y, partSize.Z))
                        table.insert(xmlBuf, "</Properties></Item>")
                    end
                end
            end
        end
        if os.clock() - lastYield > HubExt.GetBudgetSeconds() then
            task.wait()
            lastYield = os.clock()
        end
    end

    table.insert(xmlBuf, "</Item>")
    State.TerrainGreedyPartsCount = createdParts
    return refCounter, createdParts
end

-- [6] RemoteEvent & RemoteFunction Flow Mapper + Traffic-to-Server-Script Synthesizer
function HubExt.BuildRemoteFlowMap(catalog: {ScriptEntry}): (string, number)
    local remotes: {Instance} = {}
    local seen: {[Instance]: boolean} = {}
    local remoteClasses: {[string]: boolean} = {
        RemoteEvent = true,
        RemoteFunction = true,
        UnreliableRemoteEvent = true,
        BindableEvent = true,
        BindableFunction = true,
    }

    local searchRoots = {
        safeGetService("ReplicatedStorage"),
        safeGetService("Workspace"),
        safeGetService("StarterGui"),
        safeGetService("StarterPlayer"),
    }
    for _, root in ipairs(searchRoots) do
        if root then
            local ok, desc = pcall(function() return root:GetDescendants() end)
            if ok and type(desc) == "table" then
                for _, item in ipairs(desc) do
                    if remoteClasses[item.ClassName] and not seen[item] then
                        seen[item] = true
                        table.insert(remotes, item)
                    end
                end
            end
        end
    end
    if Env.getnilinstances then
        local okNil, nilList = pcall(Env.getnilinstances)
        if okNil and type(nilList) == "table" then
            for _, item in ipairs(nilList) do
                if typeof(item) == "Instance" and remoteClasses[item.ClassName] and not seen[item] then
                    seen[item] = true
                    table.insert(remotes, item)
                end
            end
        end
    end

    local reportLines = {
        "-- ============================================================================",
        "-- BimSakSin Hub v9.0 APEX — RemoteEvent & Network Topology Flow Map",
        string.format("-- Total Remotes Terdeteksi: %d | Total Script Dianalisis: %d", #remotes, #catalog),
        "-- ============================================================================",
        "",
    }

    for idx, rem in ipairs(remotes) do
        local fullPath = rem.Name
        pcall(function() fullPath = rem:GetFullName() end)
        local callers: {string} = {}
        for _, entry in ipairs(catalog) do
            local srcText = entry.CachedSource
            if srcText and #srcText > 0 and srcText:find(rem.Name, 1, true) then
                local dirTag = "Ref"
                if srcText:find(":FireServer", 1, true) or srcText:find(":InvokeServer", 1, true) then
                    dirTag = "Client->Server"
                elseif srcText:find(".OnClientEvent", 1, true) or srcText:find(".OnClientInvoke", 1, true) then
                    dirTag = "Server->Client"
                elseif srcText:find(".OnServerEvent", 1, true) or srcText:find(":FireClient", 1, true) then
                    dirTag = "ServerHandler"
                end
                table.insert(callers, string.format("%s [%s]", entry.FullPath, dirTag))
            end
        end
        table.insert(reportLines, string.format("[%02d] (%s) %s", idx, rem.ClassName, fullPath))
        if #callers > 0 then
            for _, c in ipairs(callers) do
                table.insert(reportLines, "      -> " .. c)
            end
        else
            table.insert(reportLines, "      -> (Belum terhubung statis / dipanggil dinamis via variabel)")
        end
    end

    State.RemoteFlowCount = #remotes
    State.RemoteFlowSummary = string.format("%d Remotes dipetakan", #remotes)
    return table.concat(reportLines, "\n"), #remotes
end

function HubExt.GenerateSynthesizedServerSource(placeName: string, placeId: number): string
    local lines = {
        "-- ============================================================================",
        "-- BimSakSin Hub v9.0 APEX — Traffic-to-Server-Script & RemoteMock Synthesizer",
        string.format("-- Place: %s (ID: %d) | Reconstructed Rules: %d | Mock Returns: %d", placeName, placeId, State.SynthesizedCount, State.RecordedReturnsCount),
        "-- Otomatis dipasang di ServerScriptService agar tombol & GUI Shop/Inventory berjalan!",
        "-- ============================================================================",
        "local ReplicatedStorage = game:GetService(\"ReplicatedStorage\")",
        "local Players = game:GetService(\"Players\")",
        "",
        "local function findRemoteByPath(pathStr)",
        "    local parts = string.split(pathStr, \".\")",
        "    local cur: Instance? = game",
        "    for idx, seg in ipairs(parts) do",
        "        if idx == 1 then",
        "            local okSvc, svc = pcall(function() return game:GetService(seg) end)",
        "            cur = (okSvc and svc) or game:FindFirstChild(seg)",
        "        elseif cur then",
        "            cur = cur:FindFirstChild(seg)",
        "        end",
        "        if not cur then return nil end",
        "    end",
        "    return cur",
        "end",
        "",
    }

    local ruleIdx = 0
    for _, rule in pairs(State.SynthesizedRules) do
        ruleIdx += 1
        table.insert(lines, string.format("-- [%02d] Remote: %s (%s) | Terpanggil %dx | Contoh Args: (%s)",
            ruleIdx, rule.RemotePath, rule.Method, rule.HitCount, rule.ArgsPreview))
        if #rule.SpawnedItems > 0 then
            table.insert(lines, "--      Reaksi Workspace: Memunculkan -> " .. table.concat(rule.SpawnedItems, ", "))
        end
        if #rule.PropertyChanges > 0 then
            table.insert(lines, "--      Reaksi Properti : Mengubah -> " .. table.concat(rule.PropertyChanges, ", "))
        end

        table.insert(lines, string.format("do\n    local rem = findRemoteByPath(%q)", rule.RemotePath))
        if rule.Method == "FireServer" then
            table.insert(lines, "    if rem and rem:IsA(\"RemoteEvent\") then")
            table.insert(lines, "        rem.OnServerEvent:Connect(function(player, ...)")
            table.insert(lines, string.format("            -- Reconstructed server handler for %s", rule.RemoteName))
            for _, propDesc in ipairs(rule.PropertyChanges) do
                local statName, deltaExpr = propDesc:match("^leaderstats%.([%w_]+)|([%+%-]?%d+%.?%d*)")
                if not statName then
                    statName = propDesc:match("^leaderstats%.([%w_]+)")
                end
                if statName then
                    table.insert(lines, string.format("            local ls = player:FindFirstChild(\"leaderstats\")"))
                    table.insert(lines, string.format("            local st = ls and ls:FindFirstChild(%q)", statName))
                    local numDelta = tonumber(deltaExpr or "")
                    if numDelta and numDelta ~= 0 then
                        if numDelta < 0 then
                            table.insert(lines, string.format("            if st and (st:IsA(\"IntValue\") or st:IsA(\"NumberValue\")) and st.Value >= %s then st.Value -= %s end", tostring(math.abs(numDelta)), tostring(math.abs(numDelta))))
                        else
                            table.insert(lines, string.format("            if st and (st:IsA(\"IntValue\") or st:IsA(\"NumberValue\")) then st.Value += %s end", tostring(numDelta)))
                        end
                    else
                        table.insert(lines, "            if st and (st:IsA(\"IntValue\") or st:IsA(\"NumberValue\")) then st.Value += 10 end")
                    end
                end
            end
            table.insert(lines, "        end)")
            table.insert(lines, "    end")
        elseif rule.Method == "InvokeServer" then
            table.insert(lines, "    if rem and rem:IsA(\"RemoteFunction\") then")
            table.insert(lines, "        rem.OnServerInvoke = function(player, ...)")
            if rule.ReturnLuauLiteral then
                table.insert(lines, "            -- [APEX RemoteMockEngine] Memutar ulang return-value asli server:")
                table.insert(lines, "            return " .. rule.ReturnLuauLiteral)
            else
                table.insert(lines, "            return true")
            end
            table.insert(lines, "        end")
            table.insert(lines, "    end")
        end
        table.insert(lines, "end\n")
    end

    if ruleIdx == 0 then
        table.insert(lines, "-- Belum ada interaksi Remote yang terekam sebelum ekspor.")
        table.insert(lines, "-- Tip: Aktifkan 'Traffic-to-Server Synthesizer' / 'Ghost Remote Spy', buka Shop/Inventory 15 detik, lalu klik Copy Full Map.")
    end

    return table.concat(lines, "\n")
end

local function formatSpyArg(val: any): string
    local t = typeof(val)
    if t == "string" then
        local trimmed = (#val > 42) and (val:sub(1, 39) .. "...") or val
        return string.format("%q", trimmed)
    elseif t == "Instance" then
        local ok, p = pcall(function() return val:GetFullName() end)
        return ok and p or val.Name
    elseif t == "Vector3" then
        return string.format("Vector3(%.1f, %.1f, %.1f)", val.X, val.Y, val.Z)
    elseif t == "CFrame" then
        return string.format("CFrame(%.1f, %.1f, %.1f)", val.Position.X, val.Position.Y, val.Position.Z)
    elseif t == "table" then
        local n = 0
        for _ in pairs(val) do n += 1 end
        return string.format("table{#%d}", n)
    end
    return tostring(val)
end

local function formatSnippetArg(val: any): string
    local t = typeof(val)
    if t == "nil" then
        return "nil"
    elseif t == "boolean" or t == "number" then
        return tostring(val)
    elseif t == "string" then
        return string.format("%q", val)
    elseif t == "Vector3" then
        return string.format("Vector3.new(%.3f, %.3f, %.3f)", val.X, val.Y, val.Z)
    elseif t == "Vector2" then
        return string.format("Vector2.new(%.3f, %.3f)", val.X, val.Y)
    elseif t == "CFrame" then
        return string.format("CFrame.new(%.3f, %.3f, %.3f)", val.Position.X, val.Position.Y, val.Position.Z)
    elseif t == "Color3" then
        return string.format("Color3.fromRGB(%d, %d, %d)", math.floor(val.R * 255 + 0.5), math.floor(val.G * 255 + 0.5), math.floor(val.B * 255 + 0.5))
    elseif t == "Instance" then
        local okP, p = pcall(function() return val:GetFullName() end)
        if okP and type(p) == "string" and #p > 0 then
            local parts = string.split(p, ".")
            local expr = string.format('game:GetService(%q)', parts[1])
            for i = 2, #parts do
                expr ..= string.format(':FindFirstChild(%q)', parts[i])
            end
            return expr
        end
        return string.format("nil --[[ Instance: %s ]]", val.Name)
    elseif t == "table" then
        local okSer, lit = pcall(serializeLuauValueInline, val, 1, {})
        if okSer and type(lit) == "string" then
            return lit
        end
    end
    return string.format("nil --[[ %s: %s ]]", t, tostring(val))
end

local function buildRemoteSnippet(remoteInst: Instance, method: string, packedArgs: any): string
    local fullPath = formatInstancePath(remoteInst)
    local parts = string.split(fullPath, ".")
    local expr = (#parts > 0 and #parts[1] > 0) and string.format('game:GetService(%q)', parts[1]) or "game"
    for i = 2, #parts do
        expr ..= string.format(':FindFirstChild(%q)', parts[i])
    end
    local argList: {string} = {}
    local n = (type(packedArgs) == "table" and tonumber(packedArgs.n)) or 0
    for i = 1, math.min(n, 8) do
        table.insert(argList, formatSnippetArg(packedArgs[i]))
    end
    if n > 8 then
        table.insert(argList, "--[[ ...argumen lainnya dipotong ]]")
    end
    return string.format(
        "local remote = %s\nif remote then\n    remote:%s(%s)\nend",
        expr,
        method,
        table.concat(argList, ", ")
    )
end

local function pushSpyLog(line: string)
    table.insert(State.RemoteSpyLogs, line)
    if #State.RemoteSpyLogs > 45 then
        table.remove(State.RemoteSpyLogs, 1)
    end
    if RemoteSpyBoxRef then
        RemoteSpyBoxRef.Text = table.concat(State.RemoteSpyLogs, "\n")
    end
end

function HubExt.RecordRemoteTrafficCorrelation(remoteInst: Instance, method: string, argsPreview: string, returnLiteral: string?)
    if not Config.SynthesizeServerScripts then
        return
    end
    local fullPath = remoteInst.Name
    pcall(function() fullPath = remoteInst:GetFullName() end)

    local rule = State.SynthesizedRules[fullPath]
    if not rule then
        rule = {
            RemotePath = fullPath,
            RemoteName = remoteInst.Name,
            Method = method,
            ArgsPreview = argsPreview,
            ReturnLuauLiteral = nil,
            SpawnedItems = {},
            PropertyChanges = {},
            HitCount = 0,
        }
        State.SynthesizedRules[fullPath] = rule
        State.SynthesizedCount += 1
    end
    rule.HitCount += 1
    if #argsPreview > 0 then
        rule.ArgsPreview = argsPreview
    end
    if returnLiteral and #returnLiteral > 0 then
        if not rule.ReturnLuauLiteral then
            State.RecordedReturnsCount += 1
        end
        rule.ReturnLuauLiteral = returnLiteral
    end

    if State.ActiveCorrelationWindows[fullPath] then
        return
    end
    State.ActiveCorrelationWindows[fullPath] = true

    local spawnedSet: {[string]: boolean} = {}
    for _, existing in ipairs(rule.SpawnedItems) do spawnedSet[existing] = true end

    local propSet: {[string]: boolean} = {}
    for _, existing in ipairs(rule.PropertyChanges) do
        local keyPrefix = existing:match("^([^%-]+)") or existing
        propSet[keyPrefix] = true
    end

    local wsConn = workspace.DescendantAdded:Connect(function(desc)
        if typeof(desc) == "Instance" then
            local okFn, dPath = pcall(function() return desc:GetFullName() end)
            if okFn and type(dPath) == "string" and not dPath:find("BimSakSin", 1, true) then
                local tag = desc.ClassName .. ":" .. desc.Name
                if not spawnedSet[tag] and #rule.SpawnedItems < 8 then
                    spawnedSet[tag] = true
                    table.insert(rule.SpawnedItems, tag)
                end
            end
        end
    end)

    local statConns: {RBXScriptConnection} = {}
    local initialStats: {[string]: number} = {}
    local ls = LocalPlayer and LocalPlayer:FindFirstChild("leaderstats")
    if ls then
        for _, st in ipairs(ls:GetChildren()) do
            if st:IsA("IntValue") or st:IsA("NumberValue") then
                initialStats[st.Name] = st.Value
                local c = st.Changed:Connect(function(newVal: number)
                    local oldVal = initialStats[st.Name]
                    if type(oldVal) == "number" and type(newVal) == "number" and newVal ~= oldVal then
                        local delta = newVal - oldVal
                        initialStats[st.Name] = newVal
                        local signStr = (delta > 0) and ("+" .. tostring(delta)) or tostring(delta)
                        local keyPrefix = "leaderstats." .. st.Name
                        local pTag = string.format("%s|%s", keyPrefix, signStr)
                        if not propSet[keyPrefix] and #rule.PropertyChanges < 8 then
                            propSet[keyPrefix] = true
                            table.insert(rule.PropertyChanges, pTag)
                        end
                    end
                end)
                table.insert(statConns, c)
            elseif st:IsA("ValueBase") then
                local c = st.Changed:Connect(function(newVal)
                    local keyPrefix = "leaderstats." .. st.Name
                    local pTag = keyPrefix .. "->" .. tostring(newVal)
                    if not propSet[keyPrefix] and #rule.PropertyChanges < 8 then
                        propSet[keyPrefix] = true
                        table.insert(rule.PropertyChanges, pTag)
                    end
                end)
                table.insert(statConns, c)
            end
        end
    end

    task.delay(0.55, function()
        State.ActiveCorrelationWindows[fullPath] = nil
        pcall(function() wsConn:Disconnect() end)
        for _, c in ipairs(statConns) do
            pcall(function() c:Disconnect() end)
        end
    end)
end

-- [NEW FEATURE #1] Unified Remote Hook + RemoteFunction Return-Value Recorder
function HubExt.EnsureUnifiedRemoteHook(): boolean
    if State.RemoteSpyHooked then
        return true
    end
    if not (Env.hookmetamethod and Env.getnamecallmethod) then
        return false
    end

    local wrapClosure = Env.newcclosure or function(fn) return fn end
    local okHook, oldNc = pcall(function()
        return Env.hookmetamethod(game, "__namecall", wrapClosure(function(self: any, ...: any)
            local method = Env.getnamecallmethod and Env.getnamecallmethod() or ""
            if State.CloneShieldActive and Config.EnableCloneShield then
                local isOwnCall = Env.checkcaller and Env.checkcaller() or false
                if not isOwnCall then
                    if self == LocalPlayer and method == "Kick" then
                        return nil
                    elseif typeof(self) == "Instance" and self.ClassName == "TeleportService"
                        and (method == "Teleport" or method == "TeleportAsync" or method == "TeleportToPlaceInstance")
                    then
                        return nil
                    end
                end
            end

            if (Config.GhostRemoteSpy or Config.SynthesizeServerScripts)
                and typeof(self) == "Instance"
                and (method == "FireServer" or method == "InvokeServer")
            then
                local isOwnCall = Env.checkcaller and Env.checkcaller() or false
                if not isOwnCall then
                    local packed = table.pack(...)
                    local previewParts: {string} = {}
                    for i = 1, math.min(packed.n, 4) do
                        table.insert(previewParts, formatSpyArg(packed[i]))
                    end
                    if packed.n > 4 then
                        table.insert(previewParts, "...")
                    end
                    local argsStr = table.concat(previewParts, ", ")

                    if method == "InvokeServer" and Config.RecordRemoteReturns then
                        local results = table.pack(State.OriginalNamecall(self, ...))
                        local retVal = results[1]
                        local retLiteral: string? = nil
                        if retVal ~= nil then
                            local okSer, lit = pcall(serializeLuauValueInline, retVal, 1, {})
                            if okSer and type(lit) == "string" then
                                retLiteral = lit
                            end
                        end
                        if Config.GhostRemoteSpy then
                            local stamp = tostring(os.date("%H:%M:%S"))
                            State.LastSpySnippet = buildRemoteSnippet(self, method, packed)
                            pushSpyLog(string.format("[%s] %s:InvokeServer(%s) -> %s", stamp, self.Name, argsStr, formatSpyArg(retVal)))
                        end
                        if Config.SynthesizeServerScripts then
                            task.spawn(HubExt.RecordRemoteTrafficCorrelation, self, method, argsStr, retLiteral)
                        end
                        return table.unpack(results, 1, results.n)
                    else
                        if Config.GhostRemoteSpy then
                            local stamp = tostring(os.date("%H:%M:%S"))
                            State.LastSpySnippet = buildRemoteSnippet(self, method, packed)
                            pushSpyLog(string.format("[%s] %s:%s(%s)", stamp, self.Name, method, argsStr))
                        end
                        if Config.SynthesizeServerScripts then
                            task.spawn(HubExt.RecordRemoteTrafficCorrelation, self, method, argsStr, nil)
                        end
                    end
                end
            end
            return State.OriginalNamecall(self, ...)
        end))
    end)

    if okHook and oldNc then
        State.OriginalNamecall = oldNc
        State.RemoteSpyHooked = true
        return true
    end
    return false
end

function HubExt.SetGhostRemoteSpy(enabled: boolean): boolean
    if not enabled then
        Config.GhostRemoteSpy = false
        return false
    end
    local ok = HubExt.EnsureUnifiedRemoteHook()
    if ok then
        Config.GhostRemoteSpy = true
        pushSpyLog("[GhostSpy] AKTIF — Memantau FireServer, InvokeServer & Return-Values.")
        return true
    else
        Config.GhostRemoteSpy = false
        pushSpyLog("[GhostSpy] Executor tidak mendukung hookmetamethod; mode pasif aktif.")
        return false
    end
end

function HubExt.EnableCloneShield()
    if State.CloneShieldActive then return end
    State.CloneShieldActive = true
    HubExt.EnsureUnifiedRemoteHook()
end

function HubExt.DisableCloneShield()
    State.CloneShieldActive = false
end

function HubExt.UpdateHologramClipper(visible: boolean)
    if not visible then
        if State.HologramPart then
            pcall(function() State.HologramPart:Destroy() end)
            State.HologramPart = nil
        end
        return
    end
    local origin = HubExt.GetClipOrigin()
    local radius = math.max(tonumber(Config.AreaClipRadius) or 500, 50)
    local holo = State.HologramPart
    if not holo or not holo.Parent then
        local p = Instance.new("Part")
        p.Name = "BimSakSin_HologramClipperDome"
        p.Shape = Enum.PartType.Cylinder
        p.Anchored = true
        p.CanCollide = false
        p.CanTouch = false
        p.CanQuery = false
        p.CastShadow = false
        p.Material = Enum.Material.ForceField
        p.Color = Color3.fromRGB(255, 205, 65)
        p.Transparency = 0.72
        p.Parent = workspace
        State.HologramPart = p
        holo = p
    end
    if holo then
        holo.Size = Vector3.new(260, radius * 2, radius * 2)
        holo.CFrame = CFrame.new(origin) * CFrame.Angles(0, 0, math.rad(90))
    end
end

function HubExt.HarvestMapAssets(placeName: string, placeId: number): (string, number)
    local assetEntries: { {Type: string, Id: string, Path: string} } = {}
    local seenIds: {[string]: boolean} = {}
    local function pushAsset(assetType: string, rawId: string?, inst: Instance)
        if type(rawId) ~= "string" or #rawId == 0 or seenIds[rawId] then return end
        seenIds[rawId] = true
        table.insert(assetEntries, {
            Type = assetType,
            Id = rawId,
            Path = formatInstancePath(inst),
        })
    end

    local roots = {
        safeGetService("Workspace"),
        safeGetService("ReplicatedStorage"),
        safeGetService("StarterGui"),
        safeGetService("StarterPack"),
        safeGetService("Lighting"),
        safeGetService("SoundService"),
    }
    for _, root in ipairs(roots) do
        if root then
            local okDesc, desc = pcall(function() return root:GetDescendants() end)
            if okDesc and type(desc) == "table" then
                for _, item in ipairs(desc) do
                    if typeof(item) == "Instance" then
                        pcall(function()
                            if item:IsA("MeshPart") then
                                pushAsset("MeshId", item.MeshId, item)
                                pushAsset("TextureID", item.TextureID, item)
                            elseif item:IsA("SpecialMesh") then
                                pushAsset("MeshId", item.MeshId, item)
                                pushAsset("TextureId", item.TextureId, item)
                            elseif item:IsA("SurfaceAppearance") then
                                pushAsset("PBR_ColorMap", item.ColorMap, item)
                                pushAsset("PBR_MetalnessMap", item.MetalnessMap, item)
                                pushAsset("PBR_NormalMap", item.NormalMap, item)
                                pushAsset("PBR_RoughnessMap", item.RoughnessMap, item)
                            elseif item:IsA("Decal") or item:IsA("Texture") then
                                pushAsset("DecalTexture", item.Texture, item)
                            elseif item:IsA("ImageLabel") or item:IsA("ImageButton") then
                                pushAsset("UIImage", item.Image, item)
                            elseif item:IsA("Sound") then
                                pushAsset("SoundId", item.SoundId, item)
                            elseif item:IsA("Animation") then
                                pushAsset("AnimationId", item.AnimationId, item)
                            elseif item:IsA("ParticleEmitter") or item:IsA("Beam") or item:IsA("Trail") then
                                pushAsset("VFXTexture", item.Texture, item)
                            elseif item:IsA("Sky") then
                                pushAsset("Skybox", item.SkyboxBk, item)
                                pushAsset("Skybox", item.SkyboxFt, item)
                                pushAsset("Skybox", item.SkyboxLf, item)
                                pushAsset("Skybox", item.SkyboxRt, item)
                                pushAsset("Skybox", item.SkyboxUp, item)
                                pushAsset("Skybox", item.SkyboxDn, item)
                            end
                        end)
                    end
                end
            end
        end
    end

    State.HarvestedAssetsCount = #assetEntries
    local payload = {
        PlaceName = placeName,
        PlaceId = placeId,
        TotalUniqueAssets = #assetEntries,
        Assets = assetEntries,
    }
    local okJson, jsonStr = pcall(function()
        return HttpService:JSONEncode(payload)
    end)
    return (okJson and jsonStr or "{}"), #assetEntries
end

function HubExt.GenerateAutoWiredGameplaySource(placeName: string, placeId: number): (string, number)
    local killParts: {string} = {}
    local checkpoints: { {num: number, path: string} } = {}
    local doors: {string} = {}
    local tycoonButtons: { {name: string, path: string, price: number} } = {}

    local ws = safeGetService("Workspace")
    if ws then
        local okDesc, desc = pcall(function() return ws:GetDescendants() end)
        if okDesc and type(desc) == "table" then
            for _, inst in ipairs(desc) do
                if typeof(inst) == "Instance" and not formatInstancePath(inst):find("BimSakSin", 1, true) then
                    local lowerName = inst.Name:lower()
                    if inst:IsA("BasePart") then
                        if lowerName:find("kill", 1, true) or lowerName:find("lava", 1, true) or lowerName:find("laser", 1, true) or lowerName:find("damage", 1, true) then
                            if #killParts < 80 then
                                table.insert(killParts, formatInstancePath(inst))
                            end
                        end
                        local stageNum = tonumber(lowerName:match("stage[%s_%-]*(%d+)") or lowerName:match("checkpoint[%s_%-]*(%d+)") or lowerName:match("^(%d+)$"))
                        if stageNum and (lowerName:find("stage", 1, true) or lowerName:find("checkpoint", 1, true) or (inst.Parent and inst.Parent.Name:lower():find("checkpoint", 1, true))) then
                            table.insert(checkpoints, { num = stageNum, path = formatInstancePath(inst) })
                        end
                        if (lowerName:find("buy", 1, true) or lowerName:find("button", 1, true) or lowerName:find("dropper", 1, true) or lowerName:find("upgrader", 1, true))
                            and inst:FindFirstChildOfClass("TouchTransmitter") ~= nil
                        then
                            local priceAttr = inst:GetAttribute("Price") or inst:GetAttribute("Cost")
                            local parsedPrice = tonumber(priceAttr) or tonumber(inst.Name:match("%$(%d+)") or inst.Name:match("(%d+)")) or 50
                            if #tycoonButtons < 60 then
                                table.insert(tycoonButtons, { name = inst.Name, path = formatInstancePath(inst), price = parsedPrice })
                            end
                        end
                    end
                    if (inst:IsA("ProximityPrompt") or inst:IsA("ClickDetector")) and inst.Parent then
                        local pLower = inst.Parent.Name:lower()
                        if pLower:find("door", 1, true) or pLower:find("gate", 1, true) or pLower:find("pintu", 1, true) then
                            if #doors < 40 then
                                table.insert(doors, formatInstancePath(inst))
                            end
                        end
                    end
                end
            end
        end
    end

    table.sort(checkpoints, function(a, b) return a.num < b.num end)
    local totalWired = #killParts + #checkpoints + #doors + #tycoonButtons
    State.AutoWiredCount = totalWired

    local lines = {
        "-- ============================================================================",
        "-- BimSakSin Hub v9.0 APEX — Auto-Wired Obby, Door & Tycoon Gameplay Engine",
        string.format("-- Place: %s (ID: %d) | Auto-Wired Elements: %d", placeName, placeId, totalWired),
        "-- ============================================================================",
        "local Players = game:GetService(\"Players\")",
        "",
        "local function resolvePath(pathStr: string): Instance?",
        "    local segs = string.split(pathStr, \".\")",
        "    local cur: Instance? = game",
        "    for i, s in ipairs(segs) do",
        "        if i == 1 then",
        "            local ok, svc = pcall(function() return game:GetService(s) end)",
        "            cur = (ok and svc) or game:FindFirstChild(s)",
        "        elseif cur then",
        "            cur = cur:FindFirstChild(s)",
        "        end",
        "        if not cur then return nil end",
        "    end",
        "    return cur",
        "end",
        "",
    }

    if #killParts > 0 then
        table.insert(lines, "-- [1] Auto-Wired KillBricks / Lava Parts (" .. tostring(#killParts) .. ")")
        for _, kp in ipairs(killParts) do
            table.insert(lines, string.format("do local p = resolvePath(%q) if p and p:IsA(\"BasePart\") then p.Touched:Connect(function(hit) local h = hit.Parent and hit.Parent:FindFirstChildOfClass(\"Humanoid\") if h then h.Health = 0 end end) end end", kp))
        end
        table.insert(lines, "")
    end

    if #checkpoints > 0 then
        table.insert(lines, "-- [2] Auto-Wired Obby Checkpoints (" .. tostring(#checkpoints) .. ")")
        table.insert(lines, "Players.PlayerAdded:Connect(function(plr)")
        table.insert(lines, "    local ls = plr:FindFirstChild(\"leaderstats\") or Instance.new(\"Folder\", plr)")
        table.insert(lines, "    ls.Name = \"leaderstats\"")
        table.insert(lines, "    local stg = ls:FindFirstChild(\"Stage\") or Instance.new(\"IntValue\", ls)")
        table.insert(lines, "    stg.Name = \"Stage\"")
        table.insert(lines, "end)")
        for _, cp in ipairs(checkpoints) do
            table.insert(lines, string.format("do local p = resolvePath(%q) if p and p:IsA(\"BasePart\") then p.Touched:Connect(function(hit) local plr = Players:GetPlayerFromCharacter(hit.Parent) local stg = plr and plr:FindFirstChild(\"leaderstats\") and plr.leaderstats:FindFirstChild(\"Stage\") if stg and stg:IsA(\"IntValue\") and stg.Value == %d then stg.Value = %d end end) end end", cp.path, math.max(0, cp.num - 1), cp.num))
        end
        table.insert(lines, "")
    end

    if #doors > 0 then
        table.insert(lines, "-- [3] Auto-Wired Interactive Doors (" .. tostring(#doors) .. ")")
        for _, dp in ipairs(doors) do
            table.insert(lines, string.format("do local trig = resolvePath(%q) if trig and trig.Parent and trig.Parent:IsA(\"BasePart\") then local door = trig.Parent local open = false local function toggle() open = not open door.CanCollide = not open door.Transparency = open and 0.7 or 0 end if trig:IsA(\"ProximityPrompt\") then trig.Triggered:Connect(toggle) elseif trig:IsA(\"ClickDetector\") then trig.MouseClick:Connect(toggle) end end end", dp))
        end
        table.insert(lines, "")
    end

    if #tycoonButtons > 0 then
        table.insert(lines, "-- [4] Auto-Wired Tycoon Purchase Buttons (" .. tostring(#tycoonButtons) .. ")")
        for _, tb in ipairs(tycoonButtons) do
            table.insert(lines, string.format("do local btn = resolvePath(%q) if btn and btn:IsA(\"BasePart\") then local bought = false btn.Touched:Connect(function(hit) if bought then return end local plr = Players:GetPlayerFromCharacter(hit.Parent) local ls = plr and plr:FindFirstChild(\"leaderstats\") local cash = ls and (ls:FindFirstChild(\"Cash\") or ls:FindFirstChild(\"Money\")) if cash and (cash:IsA(\"IntValue\") or cash:IsA(\"NumberValue\")) and cash.Value >= %d then bought = true cash.Value -= %d btn.Transparency = 1 btn.CanCollide = false end end) end end", tb.path, tb.price, tb.price))
        end
        table.insert(lines, "")
    end

    return table.concat(lines, "\n"), totalWired
end

function HubExt.RestoreHooks()
    Config.GhostRemoteSpy = false
    Config.SynthesizeServerScripts = false
    if State.RemoteSpyHooked and State.OriginalNamecall and Env.hookmetamethod then
        pcall(function()
            Env.hookmetamethod(game, "__namecall", State.OriginalNamecall)
        end)
        State.RemoteSpyHooked = false
        State.OriginalNamecall = nil
    end
end

function HubExt.GeneratePostImportFixerSource(placeName: string, placeId: number): string
    return string.format([=[-- ============================================================================
-- BimSakSin Hub v9.0 APEX — Roblox Studio Post-Import Auto-Fixer & Playability Guard
-- Target Map : %s (PlaceId: %d)
-- ============================================================================
local PostFixer = {}

function PostFixer.Run(options: {AnchorStaticParts: boolean?, FixLighting: boolean?, SafeDisableBrokenClientScripts: boolean?}?)
    local opts = options or {}
    local fixLighting = (opts.FixLighting ~= false)
    local anchorStatic = (opts.AnchorStaticParts == true)
    local disableBrokenClient = (opts.SafeDisableBrokenClientScripts == true)
    local fixedCount = 0

    if fixLighting then
        local Lighting = game:GetService("Lighting")
        if Lighting.Brightness <= 0.1 then
            Lighting.Brightness = 2
            fixedCount += 1
        end
        if Lighting.Ambient == Color3.new(0, 0, 0) and Lighting.OutdoorAmbient == Color3.new(0, 0, 0) then
            Lighting.OutdoorAmbient = Color3.fromRGB(128, 128, 128)
            fixedCount += 1
        end
    end

    for _, inst in ipairs(workspace:GetDescendants()) do
        if inst:IsA("Model") and not inst.PrimaryPart then
            local candidate = inst:FindFirstChild("HumanoidRootPart")
                or inst:FindFirstChild("PrimaryPart")
                or inst:FindFirstChildWhichIsA("BasePart")
            if candidate and candidate:IsA("BasePart") then
                inst.PrimaryPart = candidate
                fixedCount += 1
            end
        elseif anchorStatic and inst:IsA("BasePart") and not inst.Anchored then
            local hasJoint = inst:FindFirstChildWhichIsA("JointInstance") ~= nil
                or inst:FindFirstChildWhichIsA("WeldConstraint") ~= nil
            if not hasJoint then
                inst.Anchored = true
                fixedCount += 1
            end
        end
    end

    if disableBrokenClient then
        for _, svcName in ipairs({"Workspace", "StarterPlayer", "StarterGui", "StarterPack", "ReplicatedFirst"}) do
            local svc = game:FindFirstChild(svcName)
            if svc then
                for _, scr in ipairs(svc:GetDescendants()) do
                    if scr:IsA("LocalScript") and scr.Source:find("BimSakSin AI Core", 1, true) then
                        scr.Disabled = true
                        fixedCount += 1
                    end
                end
            end
        end
    end

    local vault = game:GetService("ServerStorage"):FindFirstChild("BimSakSin_RecoveredScripts_Organized")
    if vault then
        for _, child in ipairs(vault:GetChildren()) do
            if child:IsA("LuaSourceContainer") and child.Name == "" then
                child.Name = "RecoveredScript_" .. tostring(fixedCount + 1)
                fixedCount += 1
            end
        end
    end

    print(string.format("[BimSakSin PostImportFixer v9.0 APEX] Selesai! %d perbaikan otomatis diterapkan pada Studio.", fixedCount))
    return fixedCount
end

return PostFixer
]=], placeName, placeId)
end

-- ================================================================================
-- 7. HYPER-REALISTIC STUDIO-READY .RBXLX XML SERIALIZER (120+ CLASSES + FONTFACE)
-- ================================================================================
escapeXml = function(str: string): string
    return (str:gsub("&", "&amp;")
        :gsub("<", "&lt;")
        :gsub(">", "&gt;")
        :gsub('"', "&quot;")
        :gsub("'", "&apos;"))
end

wrapCData = function(str: string): string
    local safe = str:gsub("]]>", "]]]]><![CDATA[>")
    return "<![CDATA[" .. safe .. "]]>"
end

formatFloat = function(n: number): string
    if n ~= n or n == math.huge or n == -math.huge then
        return "0"
    end
    return string.format("%.6g", n)
end

serializeCFrame = function(buf: {string}, propName: string, cf: CFrame)
    local x, y, z, r00, r01, r02, r10, r11, r12, r20, r21, r22 = cf:GetComponents()
    table.insert(buf, string.format('<CoordinateFrame name="%s">', propName))
    table.insert(buf, string.format("<X>%s</X><Y>%s</Y><Z>%s</Z>", formatFloat(x), formatFloat(y), formatFloat(z)))
    table.insert(buf, string.format("<R00>%s</R00><R01>%s</R01><R02>%s</R02>", formatFloat(r00), formatFloat(r01), formatFloat(r02)))
    table.insert(buf, string.format("<R10>%s</R10><R11>%s</R11><R12>%s</R12>", formatFloat(r10), formatFloat(r11), formatFloat(r12)))
    table.insert(buf, string.format("<R20>%s</R20><R21>%s</R21><R22>%s</R22>", formatFloat(r20), formatFloat(r21), formatFloat(r22)))
    table.insert(buf, "</CoordinateFrame>")
end

serializeVector3 = function(buf: {string}, propName: string, v: Vector3)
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

serializeColor3 = function(buf: {string}, propName: string, c: Color3)
    table.insert(buf, string.format(
        '<Color3 name="%s"><R>%s</R><G>%s</G><B>%s</B></Color3>',
        propName, formatFloat(c.R), formatFloat(c.G), formatFloat(c.B)
    ))
end

serializeColor3Uint8 = function(buf: {string}, propName: string, c: Color3)
    local r = math.clamp(math.floor(c.R * 255 + 0.5), 0, 255)
    local g = math.clamp(math.floor(c.G * 255 + 0.5), 0, 255)
    local b = math.clamp(math.floor(c.B * 255 + 0.5), 0, 255)
    local packed = 4278190080 + (r * 65536) + (g * 256) + b
    table.insert(buf, string.format('<Color3uint8 name="%s">%d</Color3uint8>', propName, packed))
end

local function serializeNumberSequence(buf: {string}, propName: string, seq: NumberSequence)
    local parts = {}
    for _, kp in ipairs(seq.Keypoints) do
        table.insert(parts, string.format("%s %s %s", formatFloat(kp.Time), formatFloat(kp.Value), formatFloat(kp.Envelope)))
    end
    table.insert(buf, string.format('<NumberSequence name="%s">%s </NumberSequence>', propName, table.concat(parts, " ")))
end

local function serializeColorSequence(buf: {string}, propName: string, seq: ColorSequence)
    local parts = {}
    for _, kp in ipairs(seq.Keypoints) do
        table.insert(parts, string.format("%s %s %s %s 0", formatFloat(kp.Time), formatFloat(kp.Value.R), formatFloat(kp.Value.G), formatFloat(kp.Value.B)))
    end
    table.insert(buf, string.format('<ColorSequence name="%s">%s </ColorSequence>', propName, table.concat(parts, " ")))
end

local function serializeNumberRange(buf: {string}, propName: string, nr: NumberRange)
    table.insert(buf, string.format('<NumberRange name="%s">%s %s </NumberRange>', propName, formatFloat(nr.Min), formatFloat(nr.Max)))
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
    Folder = true, Model = true, WorldModel = true, Configuration = true,
    Part = true, MeshPart = true, WedgePart = true, CornerWedgePart = true,
    TrussPart = true, SpawnLocation = true, Seat = true, VehicleSeat = true,
    UnionOperation = true, NegateOperation = true, Terrain = true, Camera = true,
    SpecialMesh = true, BlockMesh = true, CylinderMesh = true,
    Decal = true, Texture = true, SurfaceAppearance = true, MaterialVariant = true,
    Shirt = true, Pants = true, ShirtGraphic = true, BodyColors = true, CharacterMesh = true,
    Accessory = true, Hat = true, Humanoid = true, HumanoidDescription = true,
    PointLight = true, SpotLight = true, SurfaceLight = true,
    Atmosphere = true, Sky = true, BloomEffect = true, SunRaysEffect = true,
    ColorCorrectionEffect = true, DepthOfFieldEffect = true, BlurEffect = true,
    ParticleEmitter = true, Beam = true, Trail = true, Fire = true,
    Smoke = true, Sparkles = true, Highlight = true, SelectionBox = true,
    Attachment = true, WeldConstraint = true, Motor6D = true, Weld = true, Snap = true,
    RopeConstraint = true, RodConstraint = true, SpringConstraint = true,
    HingeConstraint = true, AlignPosition = true, AlignOrientation = true,
    LinearVelocity = true, AngularVelocity = true, VectorForce = true,
    ProximityPrompt = true, ClickDetector = true, Dialog = true, DialogChoice = true,
    Sound = true, SoundGroup = true, ReverbSoundEffect = true, EqualizerSoundEffect = true,
    ScreenGui = true, BillboardGui = true, SurfaceGui = true,
    Frame = true, ScrollingFrame = true, CanvasGroup = true, ViewportFrame = true,
    TextLabel = true, TextButton = true, TextBox = true,
    ImageLabel = true, ImageButton = true, VideoFrame = true,
    UICorner = true, UIStroke = true, UIGradient = true, UIPadding = true,
    UIListLayout = true, UIGridLayout = true, UITableLayout = true, UIPageLayout = true,
    UIScale = true, UIAspectRatioConstraint = true, UISizeConstraint = true, UITextSizeConstraint = true,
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
-- 8. REALISTIC STEALTH UI HUB WITH 3D GLOWING CROWNED SKULL EMBLEM & SLIDERS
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

local AutoUIScale = Instance.new("UIScale")
AutoUIScale.Parent = MainFrame
local function updateResponsiveScale()
    local cam = workspace.CurrentCamera
    if not cam then return end
    local vp = cam.ViewportSize
    local scaleX = (vp.X - 20) / 640
    local scaleY = (vp.Y - 20) / 446
    AutoUIScale.Scale = math.clamp(math.min(scaleX, scaleY, 1.0), 0.56, 1.0)
end
local activeCamConn: RBXScriptConnection? = nil
local function bindCameraViewport()
    if activeCamConn then
        pcall(function() activeCamConn:Disconnect() end)
        activeCamConn = nil
    end
    updateResponsiveScale()
    local cam = workspace.CurrentCamera
    if cam then
        activeCamConn = trackConn(cam:GetPropertyChangedSignal("ViewportSize"):Connect(updateResponsiveScale))
    end
end
bindCameraViewport()
trackConn(workspace:GetPropertyChangedSignal("CurrentCamera"):Connect(bindCameraViewport))

local FloatPill = Instance.new("TextButton")
FloatPill.Name = "BimSakSinFloatPill"
FloatPill.Size = UDim2.new(0, 140, 0, 32)
FloatPill.Position = UDim2.new(0, 14, 0.5, -16)
FloatPill.BackgroundColor3 = Color3.fromRGB(22, 26, 38)
FloatPill.Font = Enum.Font.GothamBold
FloatPill.Text = "👑 BimSakSin v9"
FloatPill.TextColor3 = Color3.fromRGB(255, 220, 105)
FloatPill.TextSize = 11
FloatPill.Visible = false
FloatPill.Parent = ScreenGui
Instance.new("UICorner", FloatPill).CornerRadius = UDim.new(1, 0)
local pillStroke = Instance.new("UIStroke")
pillStroke.Color = Color3.fromRGB(255, 205, 65)
pillStroke.Thickness = 1.4
pillStroke.Parent = FloatPill

local ToastFrame = Instance.new("Frame")
ToastFrame.Name = "BimSakSinToast"
ToastFrame.Size = UDim2.new(0, 300, 0, 36)
ToastFrame.Position = UDim2.new(1, -314, 1, -50)
ToastFrame.BackgroundColor3 = Color3.fromRGB(20, 26, 36)
ToastFrame.BorderSizePixel = 0
ToastFrame.Visible = false
ToastFrame.ZIndex = 50
ToastFrame.Parent = ScreenGui
Instance.new("UICorner", ToastFrame).CornerRadius = UDim.new(0, 8)
local ToastStroke = Instance.new("UIStroke")
ToastStroke.Color = Color3.fromRGB(92, 210, 128)
ToastStroke.Thickness = 1.2
ToastStroke.Parent = ToastFrame

local ToastLabel = Instance.new("TextLabel")
ToastLabel.Size = UDim2.new(1, -18, 1, 0)
ToastLabel.Position = UDim2.new(0, 9, 0, 0)
ToastLabel.BackgroundTransparency = 1
ToastLabel.Font = Enum.Font.GothamSemibold
ToastLabel.Text = ""
ToastLabel.TextColor3 = Color3.fromRGB(240, 245, 255)
ToastLabel.TextSize = 11
ToastLabel.TextTruncate = Enum.TextTruncate.AtEnd
ToastLabel.TextXAlignment = Enum.TextXAlignment.Left
ToastLabel.ZIndex = 51
ToastLabel.Parent = ToastFrame

local toastToken = 0
showToast = function(msg: string, isError: boolean?)
    toastToken += 1
    local myToken = toastToken
    ToastStroke.Color = isError and Color3.fromRGB(235, 78, 86) or Color3.fromRGB(92, 210, 128)
    ToastLabel.Text = (isError and "⚠ " or "✓ ") .. tostring(msg)
    ToastFrame.Visible = true
    task.delay(2.8, function()
        if toastToken == myToken and ToastFrame and ToastFrame.Parent then
            ToastFrame.Visible = false
        end
    end)
end

do
    local pillDragging = false
    local pillMoved = false
    local pStart, pOrigin
    trackConn(FloatPill.InputBegan:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
            pillDragging = true
            pillMoved = false
            pStart = input.Position
            pOrigin = FloatPill.Position
        end
    end))
    trackConn(UserInputService.InputChanged:Connect(function(input)
        if pillDragging and (input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch) then
            local delta = input.Position - pStart
            if delta.Magnitude > 5 then
                pillMoved = true
            end
            FloatPill.Position = UDim2.new(pOrigin.X.Scale, pOrigin.X.Offset + delta.X, pOrigin.Y.Scale, pOrigin.Y.Offset + delta.Y)
        end
    end))
    trackConn(UserInputService.InputEnded:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
            pillDragging = false
        end
    end))
    trackConn(FloatPill.MouseButton1Click:Connect(function()
        if not pillMoved then
            MainFrame.Visible = true
            FloatPill.Visible = false
        end
    end))
end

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

-- 3D Glowing Crowned Skull Emblem (Registered into single unified RenderStepped loop)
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

    makePart(Vector3.new(1.52, 1.38, 1.56), CFrame.new(0, 0.22, 0), boneWhite, Enum.Material.SmoothPlastic, Enum.PartType.Ball, 0.35)
    makePart(Vector3.new(0.54, 0.42, 0.56), CFrame.new(-0.48, -0.18, 0.36) * CFrame.Angles(0, 0.25, -0.15), boneShade, Enum.Material.SmoothPlastic, Enum.PartType.Ball, 0.3)
    makePart(Vector3.new(0.54, 0.42, 0.56), CFrame.new(0.48, -0.18, 0.36) * CFrame.Angles(0, -0.25, 0.15), boneShade, Enum.Material.SmoothPlastic, Enum.PartType.Ball, 0.3)
    makePart(Vector3.new(0.86, 0.34, 0.72), CFrame.new(0, -0.42, 0.28), boneWhite, Enum.Material.SmoothPlastic, Enum.PartType.Block, 0.25)
    makePart(Vector3.new(0.74, 0.26, 0.64), CFrame.new(0, -0.68, 0.22), boneShade, Enum.Material.SmoothPlastic, Enum.PartType.Block, 0.25)
    for tx = -0.24, 0.24, 0.16 do
        makePart(Vector3.new(0.11, 0.16, 0.12), CFrame.new(tx, -0.56, 0.62), crownBright, Enum.Material.Neon, Enum.PartType.Block, 0.1)
    end
    makePart(Vector3.new(0.40, 0.36, 0.28), CFrame.new(-0.30, 0.04, 0.62), socketDark, Enum.Material.SmoothPlastic, Enum.PartType.Ball, 0)
    makePart(Vector3.new(0.40, 0.36, 0.28), CFrame.new(0.30, 0.04, 0.62), socketDark, Enum.Material.SmoothPlastic, Enum.PartType.Ball, 0)
    makePart(Vector3.new(0.19, 0.19, 0.19), CFrame.new(-0.30, 0.04, 0.72), soulGlow, Enum.Material.Neon, Enum.PartType.Ball, 0)
    makePart(Vector3.new(0.19, 0.19, 0.19), CFrame.new(0.30, 0.04, 0.72), soulGlow, Enum.Material.Neon, Enum.PartType.Ball, 0)
    makePart(Vector3.new(0.20, 0.24, 0.22), CFrame.new(0, -0.20, 0.70), socketDark, Enum.Material.SmoothPlastic, Enum.PartType.Ball, 0)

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

    local startTime = os.clock()
    table.insert(State.LogoCallbacks, function()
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
    end)

    return holder
end

createCrownedSkullLogo3D(TopBar, 38, UDim2.new(0, 10, 0.5, -19))

local TitleLabel = Instance.new("TextLabel")
TitleLabel.Size = UDim2.new(0, 305, 0, 22)
TitleLabel.Position = UDim2.new(0, 56, 0, 6)
TitleLabel.BackgroundTransparency = 1
TitleLabel.Font = Enum.Font.GothamBold
TitleLabel.Text = "BimSakSin Hub (Remote-Copy)"
TitleLabel.TextColor3 = Color3.fromRGB(255, 238, 175)
TitleLabel.TextSize = 15
TitleLabel.TextXAlignment = Enum.TextXAlignment.Left
TitleLabel.Parent = TopBar

local SubHeaderLabel = Instance.new("TextLabel")
SubHeaderLabel.Size = UDim2.new(0, 305, 0, 16)
SubHeaderLabel.Position = UDim2.new(0, 56, 0, 27)
SubHeaderLabel.BackgroundTransparency = 1
SubHeaderLabel.Font = Enum.Font.Gotham
SubHeaderLabel.Text = "APEX v9.0 • 9-Stage AI Breacher, RemoteMock & .RBXLX"
SubHeaderLabel.TextColor3 = Color3.fromRGB(145, 175, 210)
SubHeaderLabel.TextSize = 10
SubHeaderLabel.TextXAlignment = Enum.TextXAlignment.Left
SubHeaderLabel.Parent = TopBar

local AIBadge = Instance.new("TextLabel")
AIBadge.Size = UDim2.new(0, 86, 0, 22)
AIBadge.Position = UDim2.new(1, -268, 0.5, -11)
AIBadge.BackgroundColor3 = Color3.fromRGB(48, 36, 18)
AIBadge.Font = Enum.Font.GothamBold
AIBadge.Text = "🔥 APEX v9"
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
addTabButton("AIScripts", "🤖 AI Script Breacher", 2)
addTabButton("Scope", "🗂️ Studio Scope", 3)
addTabButton("Stealth", "👻 Ghost Anti-Detect", 4)
addTabButton("ProExt", "⚡ Ultra Pro & Spy", 5)
addTabButton("Logs", "📄 Log & Studio File", 6)

local PageMain = createPage("RemoteCopy")
local PageAI = createPage("AIScripts")
local PageScope = createPage("Scope")
local PageStealth = createPage("Stealth")
local PageProExt = createPage("ProExt")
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

local ToggleRefreshers: {() -> ()} = {}
local SliderRefreshers: {() -> ()} = {}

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
    table.insert(ToggleRefreshers, render)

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

-- [NEW FEATURE #6] Interactive Live Slider Component for Radius & Budget Tuning
local function addSliderRow(parent: Instance, title: string, unit: string, configKey: string, minVal: number, maxVal: number, stepVal: number, onChanged: ((number) -> ())?)
    local card = addSectionCard(parent, 54)
    local curVal = math.clamp(tonumber(Config[configKey]) or minVal, minVal, maxVal)

    local lbl = Instance.new("TextLabel")
    lbl.Size = UDim2.new(0.68, -12, 0, 18)
    lbl.Position = UDim2.new(0, 12, 0, 6)
    lbl.BackgroundTransparency = 1
    lbl.Font = Enum.Font.GothamSemibold
    lbl.Text = title
    lbl.TextColor3 = Color3.fromRGB(235, 240, 250)
    lbl.TextSize = 11
    lbl.TextXAlignment = Enum.TextXAlignment.Left
    lbl.Parent = card

    local valLbl = Instance.new("TextLabel")
    valLbl.Size = UDim2.new(0.32, -12, 0, 18)
    valLbl.Position = UDim2.new(0.68, 0, 0, 6)
    valLbl.BackgroundTransparency = 1
    valLbl.Font = Enum.Font.GothamBold
    valLbl.Text = string.format("%s %s", tostring(curVal), unit)
    valLbl.TextColor3 = Color3.fromRGB(255, 215, 85)
    valLbl.TextSize = 11
    valLbl.TextXAlignment = Enum.TextXAlignment.Right
    valLbl.Parent = card

    local track = Instance.new("TextButton")
    track.Size = UDim2.new(1, -24, 0, 12)
    track.Position = UDim2.new(0, 12, 0, 31)
    track.BackgroundColor3 = Color3.fromRGB(32, 38, 52)
    track.Text = ""
    track.AutoButtonColor = false
    track.Parent = card
    Instance.new("UICorner", track).CornerRadius = UDim.new(1, 0)

    local fill = Instance.new("Frame")
    fill.BackgroundColor3 = Color3.fromRGB(215, 165, 38)
    fill.BorderSizePixel = 0
    fill.Parent = track
    Instance.new("UICorner", fill).CornerRadius = UDim.new(1, 0)

    local knob = Instance.new("Frame")
    knob.Size = UDim2.new(0, 16, 0, 16)
    knob.AnchorPoint = Vector2.new(0.5, 0.5)
    knob.BackgroundColor3 = Color3.fromRGB(255, 245, 200)
    knob.BorderSizePixel = 0
    knob.Parent = track
    Instance.new("UICorner", knob).CornerRadius = UDim.new(1, 0)

    local function applyValue(newRaw: number)
        local snapped = math.floor(((newRaw - minVal) / stepVal) + 0.5) * stepVal + minVal
        local clamped = math.clamp(snapped, minVal, maxVal)
        if stepVal >= 1 then
            clamped = math.floor(clamped + 0.5)
        else
            clamped = math.floor(clamped * 10 + 0.5) / 10
        end
        Config[configKey] = clamped
        local alpha = (clamped - minVal) / math.max(maxVal - minVal, 0.0001)
        fill.Size = UDim2.new(alpha, 0, 1, 0)
        knob.Position = UDim2.new(alpha, 0, 0.5, 0)
        valLbl.Text = string.format("%s %s", tostring(clamped), unit)
        if onChanged then
            onChanged(clamped)
        end
    end

    applyValue(curVal)
    table.insert(SliderRefreshers, function()
        applyValue(tonumber(Config[configKey]) or minVal)
    end)

    local sliding = false
    local function updateFromX(absX: number)
        local posX = track.AbsolutePosition.X
        local widthX = math.max(track.AbsoluteSize.X, 1)
        local alpha = math.clamp((absX - posX) / widthX, 0, 1)
        applyValue(minVal + alpha * (maxVal - minVal))
    end

    trackConn(track.InputBegan:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
            sliding = true
            updateFromX(input.Position.X)
        end
    end))
    trackConn(UserInputService.InputChanged:Connect(function(input)
        if sliding and (input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch) then
            updateFromX(input.Position.X)
        end
    end))
    trackConn(UserInputService.InputEnded:Connect(function(input)
        if sliding and (input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch) then
            sliding = false
            saveConfig()
        end
    end))
end

local logHistory = {}
local LogBox: TextLabel
local function appendLog(msg: string)
    local stamp = tostring(os.date("%H:%M:%S"))
    table.insert(logHistory, string.format("[%s] %s", stamp, msg))
    if #logHistory > 18 then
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
StatusSub.Text = "Menyalin map 3D utuh, Smart CSG Splitter, Live Animations & 9-Stage APEX AI Breacher ke .rbxlx."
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
    "Otomatis memuat ulang Hub jika file.lua disimpan di folder workspace/autoexec",
    "AutoRequeueTeleport",
    function(active)
        if active then
            registerTeleportPersistence()
            appendLog("Auto-Requeue Teleport diaktifkan.")
        end
    end
)

local SplitCard = addSectionCard(PageMain, 62)
local SplitTitle = Instance.new("TextLabel")
SplitTitle.Size = UDim2.new(1, -24, 0, 18)
SplitTitle.Position = UDim2.new(0, 12, 0, 6)
SplitTitle.BackgroundTransparency = 1
SplitTitle.Font = Enum.Font.GothamSemibold
SplitTitle.Text = "Split Export per Service (Modular Dump — Aman untuk Map Besar)"
SplitTitle.TextColor3 = Color3.fromRGB(255, 222, 110)
SplitTitle.TextSize = 10
SplitTitle.TextXAlignment = Enum.TextXAlignment.Left
SplitTitle.Parent = SplitCard

local SplitBtnRow = Instance.new("Frame")
SplitBtnRow.Size = UDim2.new(1, -24, 0, 26)
SplitBtnRow.Position = UDim2.new(0, 12, 0, 28)
SplitBtnRow.BackgroundTransparency = 1
SplitBtnRow.Parent = SplitCard

local SplitLayout = Instance.new("UIListLayout")
SplitLayout.FillDirection = Enum.FillDirection.Horizontal
SplitLayout.Padding = UDim.new(0, 6)
SplitLayout.Parent = SplitBtnRow

for _, svcDef in ipairs({
    { Name = "Workspace", Label = "🗺 Workspace", Color = Color3.fromRGB(42, 92, 148) },
    { Name = "ReplicatedStorage", Label = "📦 RepStorage", Color = Color3.fromRGB(72, 62, 138) },
    { Name = "StarterGui", Label = "🖥 StarterGui", Color = Color3.fromRGB(46, 108, 78) },
    { Name = "Lighting", Label = "☀ Lighting", Color = Color3.fromRGB(132, 94, 34) },
}) do
    local sb = Instance.new("TextButton")
    sb.Size = UDim2.new(0.25, -5, 1, 0)
    sb.BackgroundColor3 = svcDef.Color
    sb.Font = Enum.Font.GothamBold
    sb.Text = svcDef.Label
    sb.TextColor3 = Color3.fromRGB(240, 245, 255)
    sb.TextSize = 10
    sb.Parent = SplitBtnRow
    Instance.new("UICorner", sb).CornerRadius = UDim.new(0, 6)
    trackConn(sb.MouseButton1Click:Connect(function()
        exportSingleServiceRBXLX(svcDef.Name)
    end))
end

-- ================================================================================
-- TAB 2: APEX AI SCRIPT BREACHER (9-STAGE UNLOCKER & VM RECONSTRUCTOR)
-- ================================================================================
local AIHeaderCard = addSectionCard(PageAI, 88)
local AITitle = Instance.new("TextLabel")
AITitle.Size = UDim2.new(1, -24, 0, 20)
AITitle.Position = UDim2.new(0, 12, 0, 6)
AITitle.BackgroundTransparency = 1
AITitle.Font = Enum.Font.GothamBold
AITitle.Text = "🔥 BimSakSin AI Core v9.0 — 7-Pass Whole-Map & VM Script Breacher"
AITitle.TextColor3 = Color3.fromRGB(255, 222, 105)
AITitle.TextSize = 12
AITitle.TextXAlignment = Enum.TextXAlignment.Left
AITitle.Parent = AIHeaderCard

local AIScanBtn = Instance.new("TextButton")
AIScanBtn.Size = UDim2.new(0.35, -8, 0, 30)
AIScanBtn.Position = UDim2.new(0, 12, 0, 32)
AIScanBtn.BackgroundColor3 = Color3.fromRGB(36, 98, 168)
AIScanBtn.Font = Enum.Font.GothamBold
AIScanBtn.Text = "🔍 7-Pass Deep Scan"
AIScanBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
AIScanBtn.TextSize = 10
AIScanBtn.Parent = AIHeaderCard
Instance.new("UICorner", AIScanBtn).CornerRadius = UDim.new(0, 7)

local AIUnlockAllBtn = Instance.new("TextButton")
AIUnlockAllBtn.Size = UDim2.new(0.33, -6, 0, 30)
AIUnlockAllBtn.Position = UDim2.new(0.35, 8, 0, 32)
AIUnlockAllBtn.BackgroundColor3 = Color3.fromRGB(185, 132, 24)
AIUnlockAllBtn.Font = Enum.Font.GothamBold
AIUnlockAllBtn.Text = "⚡ Bobol Semua"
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
AICountLabel.Text = "Total Script Terdeteksi: 0 (16 Services + Nil + Orphaned VM + GC Protos)"
AICountLabel.TextColor3 = Color3.fromRGB(155, 175, 200)
AICountLabel.TextSize = 10
AICountLabel.TextXAlignment = Enum.TextXAlignment.Left
AICountLabel.Parent = AIHeaderCard

local FilterBar = Instance.new("Frame")
FilterBar.Size = UDim2.new(1, 0, 0, 26)
FilterBar.BackgroundTransparency = 1
FilterBar.Parent = PageAI

local FilterLayout = Instance.new("UIListLayout")
FilterLayout.FillDirection = Enum.FillDirection.Horizontal
FilterLayout.Padding = UDim.new(0, 4)
FilterLayout.Parent = FilterBar

local FILTER_CATEGORIES = { "All", "Remotes", "Shop/Economy", "Anti-Cheat", "Nil/Orphan" }
local FilterButtons: {[string]: TextButton} = {}
local function refreshFilterButtons()
    for cat, btn in pairs(FilterButtons) do
        local active = (State.ScriptCategoryFilter == cat)
        btn.BackgroundColor3 = active and Color3.fromRGB(205, 152, 28) or Color3.fromRGB(28, 34, 46)
        btn.TextColor3 = active and Color3.fromRGB(18, 20, 26) or Color3.fromRGB(200, 212, 232)
    end
end
for _, catName in ipairs(FILTER_CATEGORIES) do
    local fb = Instance.new("TextButton")
    fb.Size = UDim2.new(0.2, -3, 1, 0)
    fb.Font = Enum.Font.GothamSemibold
    fb.Text = catName
    fb.TextSize = 9
    fb.Parent = FilterBar
    Instance.new("UICorner", fb).CornerRadius = UDim.new(0, 5)
    FilterButtons[catName] = fb
    trackConn(fb.MouseButton1Click:Connect(function()
        State.ScriptCategoryFilter = catName
        refreshFilterButtons()
        renderScriptCatalog()
    end))
end
refreshFilterButtons()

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
AIReportBox.Text = "🤖 APEX AI Breacher: Klik script mana pun (termasuk yang terkunci, Nil, atau Server) untuk dibobol!"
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
CodeViewerText.Size = UDim2.new(0, 0, 0, 0)
CodeViewerText.AutomaticSize = Enum.AutomaticSize.XY
CodeViewerText.BackgroundTransparency = 1
CodeViewerText.Font = Enum.Font.Code
CodeViewerText.MultiLine = true
CodeViewerText.TextWrapped = false
CodeViewerText.TextEditable = false
CodeViewerText.ClearTextOnFocus = false
CodeViewerText.Text = "-- Hasil pembobolan & rekonstruksi kode sumber script akan tampil lengkap di sini..."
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

addToggleRow(PageAI, "AI Control-Flow Unflattener & Dead-Code Cleaner", "Luruskan loop state-machine (while true do if state==N) & hapus dead branch", "AIUnflattenControlFlow")
addToggleRow(PageAI, "AI Anti-Dump Spoof Bypass (debug.info Path + Nil-Env)", "Lacak script yang menghapus diri & mengosongkan getfenv().script = nil", "AIAntiDumpBypass")
addToggleRow(PageAI, "AI Recursive Proto & Upvalue Tree Miner (getprotos)", "Membongkar seluruh nested closure & child function tersembunyi hingga 5 level", "AIRecursiveProtos")
addToggleRow(PageAI, "AI Deep Garbage Collector (getgc) Script Harvester", "Memanen closure aktif di memori VM dari script yang sudah di-Destroy", "AIDeepGCScan")
addToggleRow(PageAI, "AI Server-Script Behavioral Auto-Reconstructor", "Rekonstruksi logika Server Script murni dari Remote, Prompt & Configuration", "AIServerScriptReconstruct")
addToggleRow(PageAI, "AI Constant Folding (string.char / reverse / hex)", "Bongkar obfuscator string.char(...), hex \\x, unicode \\u & terbalik otomatis", "AIDeepConstantFold")

renderScriptCatalog = function()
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

        local cat = State.ScriptCategoryFilter
        local hay = (entry.Name .. " " .. entry.FullPath .. " " .. entry.OriginCategory .. " " .. (entry.CachedSource or "")):lower()
        local matchCat = (cat == "All")
            or (cat == "Remotes" and (hay:find("remote", 1, true) ~= nil or hay:find("fireserver", 1, true) ~= nil or hay:find("invokeserver", 1, true) ~= nil))
            or (cat == "Shop/Economy" and (hay:find("shop", 1, true) ~= nil or hay:find("buy", 1, true) ~= nil or hay:find("coin", 1, true) ~= nil or hay:find("cash", 1, true) ~= nil or hay:find("inventory", 1, true) ~= nil or hay:find("purchase", 1, true) ~= nil or hay:find("price", 1, true) ~= nil))
            or (cat == "Anti-Cheat" and (hay:find("kick", 1, true) ~= nil or hay:find("cheat", 1, true) ~= nil or hay:find("anticheat", 1, true) ~= nil or hay:find("detect", 1, true) ~= nil or hay:find("ban", 1, true) ~= nil or hay:find("tamper", 1, true) ~= nil))
            or (cat == "Nil/Orphan" and (entry.IsNilParented or entry.IsVirtualOrphan))

        if matchQuery and matchCat then
            shown += 1
            if shown <= 160 then
                local rowBtn = Instance.new("TextButton")
                rowBtn.LayoutOrder = idx
                rowBtn.Size = UDim2.new(1, -6, 0, 26)
                rowBtn.BackgroundColor3 = (State.SelectedScriptEntry == entry)
                    and Color3.fromRGB(48, 44, 28)
                    or Color3.fromRGB(25, 30, 41)
                rowBtn.Font = Enum.Font.Gotham
                local statusBadge = entry.CachedSource and "✓" or "•"
                local tag = entry.IsVirtualOrphan and "[ORPHAN]"
                    or (entry.IsNilParented and "[NIL/GC]" or ("[" .. entry.ClassName .. "]"))
                rowBtn.Text = string.format("  %s %s %s  —  %s", statusBadge, tag, entry.Name, entry.FullPath)
                rowBtn.TextColor3 = (entry.IsNilParented or entry.IsVirtualOrphan)
                    and Color3.fromRGB(255, 200, 105)
                    or Color3.fromRGB(220, 230, 246)
                rowBtn.TextSize = 10
                rowBtn.TextXAlignment = Enum.TextXAlignment.Left
                rowBtn.TextTruncate = Enum.TextTruncate.AtEnd
                rowBtn.Parent = ScriptScroll
                Instance.new("UICorner", rowBtn).CornerRadius = UDim.new(0, 5)

                trackConn(rowBtn.MouseButton1Click:Connect(function()
                    State.SelectedScriptEntry = entry
                    AIReportBox.Text = "⏳ APEX AI sedang membobol, mendekripsi & merekonstruksi: " .. entry.FullPath .. "..."
                    task.spawn(function()
                        local code, report, method = AICore.OpenScript(entry)
                        AIReportBox.Text = report
                        CodeViewerText.Text = code
                        appendLog(string.format("AI membobol '%s' via %s", entry.Name, method))
                        renderScriptCatalog()
                    end)
                end))
            end
        end
    end
    AICountLabel.Text = string.format("Total Script Map: %d | Ditampilkan: %d (Klik script untuk dibobol AI)", #State.ScriptCatalog, shown)
end

trackConn(AIScanBtn.MouseButton1Click:Connect(function()
    if State.IsScanningScripts or State.IsRunning then
        appendLog("Tunggu proses penyalinan/pemindaian selesai terlebih dahulu.")
        return
    end
    State.IsScanningScripts = true
    AIScanBtn.Text = "⏳ 7-Pass Scan..."
    task.spawn(function()
        local list = scanAllScriptsInMap(function(_, status)
            AICountLabel.Text = status
        end)
        State.TotalScripts = #list
        renderScriptCatalog()
        appendLog(string.format("APEX 7-Pass Scanner mendeteksi %d script (Services + Nil + Orphaned + GC)!", #list))
        AIScanBtn.Text = "🔍 7-Pass Deep Scan"
        State.IsScanningScripts = false
    end)
end))

trackConn(AIUnlockAllBtn.MouseButton1Click:Connect(function()
    if State.IsScanningScripts or State.IsRunning then
        appendLog("Tunggu proses penyalinan/pemindaian selesai terlebih dahulu.")
        return
    end
    State.IsScanningScripts = true
    AIUnlockAllBtn.Text = "⏳ Membobol..."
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

        local masterBundle = {
            "-- ============================================================================",
            "-- BimSakSin Hub v9.0 APEX — MASTER BUNDLE SELURUH SCRIPT MAP TERBOBOL",
            string.format("-- Place: %s | Total Scripts: %d", pName, #State.ScriptCatalog),
            "-- ============================================================================",
            "",
        }

        for i, entry in ipairs(State.ScriptCatalog) do
            local code, report, method = AICore.OpenScript(entry)
            local headerBlock = string.format("--[[ ==========================================================================\n[%03d] %s | Metode: %s\n%s\nPath: %s\n========================================================================== ]]\n\n%s", i, entry.Name, method, report, entry.FullPath, code)
            table.insert(masterBundle, headerBlock)
            table.insert(masterBundle, "\n\n")
            if Env.writefile then
                local fname = string.format("%03d_%s_%s.lua", i, entry.ClassName, sanitizeFileName(entry.Name))
                pcall(Env.writefile, outDir .. "/" .. fname, headerBlock)
            end
            if i % 6 == 0 then
                AICountLabel.Text = string.format("APEX AI Membobol & Mengekspor Script: %d / %d", i, #State.ScriptCatalog)
                task.wait()
            end
        end

        if Env.writefile then
            pcall(Env.writefile, outDir .. "/000_ALL_UNLOCKED_SCRIPTS_MASTER.lua", table.concat(masterBundle, ""))
        end

        renderScriptCatalog()
        State.LastSavedFile = outDir
        appendLog(string.format("SELESAI: %d script dibobol + Master Bundle ke %s", #State.ScriptCatalog, outDir))
        AIUnlockAllBtn.Text = "⚡ Bobol Semua"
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
        showToast("Script disalin ke clipboard!", false)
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
            showToast("Script disimpan: " .. entry.Name, false)
        end
    end
end))

-- ================================================================================
-- TAB 3: ROBLOX STUDIO SCOPE & FIDELITY SETTINGS
-- ================================================================================
addToggleRow(PageScope, "Salin Workspace 3D, Referent & Welds", "Menyalin Models, PrimaryPart, Parts, MeshParts, Welds, Beams & Particles", "IncludeWorkspace")
addToggleRow(PageScope, "Smart CSG Union Raycast Doorway Splitter", "Deteksi otomatis kusen pintu/terowongan UnionOperation agar bisa dilewati", "SmartCSGRaycastSplit")
addToggleRow(PageScope, "Live NPC Animation & Rig Cloner", "Tangkap animasi aktif di Workspace & putar otomatis saat Play-Test Studio", "CaptureLiveAnimations")
addToggleRow(PageScope, "Salin Terrain & Properti Air", "Menyalin WaterColor, WaterWaveSize, WaterReflectance & Decoration Terrain", "IncludeTerrain")
addToggleRow(PageScope, "Terrain Voxel-to-GreedyMesh 3D Parts", "Konversi voxel gunung/tebing/air Terrain menjadi Part 3D akurat di Studio", "ConvertTerrainGreedyMesh")
addSliderRow(PageScope, "Radius Scan Terrain GreedyMesh", "stud", "TerrainScanRadius", 80, 800, 20)
addToggleRow(PageScope, "Salin Lighting, Sky & Post-Processing", "Menyalin Atmosphere, Sky, SunRays, Bloom, ColorCorrection & pencahayaan", "IncludeLighting")
addToggleRow(PageScope, "Salin ReplicatedStorage & ReplicatedFirst", "Menyalin seluruh folder aset, Remotes & ModuleScript original", "IncludeReplicatedStorage")
addToggleRow(PageScope, "Salin StarterGui, StarterPack & StarterPlayer", "Menyalin antarmuka UI lengkap (dengan Font), Tools & StarterScripts", "IncludeStarterGui")
addToggleRow(PageScope, "Sertakan Studio Attributes & CollectionService Tags", "Menyimpan seluruh Custom Attributes & Tags ke format biner Roblox Studio", "SerializeAttributesAndTags")
addToggleRow(PageScope, "Sertakan Nil-Parent, Orphaned & GC Scripts di ServerStorage", "Menempatkan seluruh script tersembunyi ke folder rapi di dalam file .rbxlx", "IncludePlayerAndNilScripts")
addToggleRow(PageScope, "Force Anchor Static Parts (.rbxlx)", "Otomatis set Anchored=true pada BasePart tanpa Joint/Weld agar map tidak runtuh saat Play", "ForceAnchorStaticParts")
addToggleRow(PageScope, "Smart Disable Reconstructed LocalScripts", "Set Disabled=true otomatis pada LocalScript hasil rekonstruksi AI agar Output Studio bersih", "DisableReconstructedScripts")
addToggleRow(PageScope, "Export Summary Report (_REPORT.txt)", "Buat ringkasan statistik part, metode decompile & error di sebelah file .rbxlx", "ExportSummaryReport")

-- ================================================================================
-- TAB 4: GHOST ANTI-DETECT & UNLOAD CONTROL
-- ================================================================================
addToggleRow(PageStealth, "Ghost Stealth Container (gethui + Random GUID)", "Menyembunyikan UI & session token dari pemindaian _G dan CoreGui", "StealthMode")
addToggleRow(PageStealth, "Hybrid Native saveinstance() Mode", "Gunakan fungsi native executor jika diinginkan, atau Studio Serializer v9", "PreferNativeSaveInstance")

local PerfCard = addSectionCard(PageStealth, 114)
local PerfTitle = Instance.new("TextLabel")
PerfTitle.Size = UDim2.new(1, -24, 0, 20)
PerfTitle.Position = UDim2.new(0, 12, 0, 8)
PerfTitle.BackgroundTransparency = 1
PerfTitle.Font = Enum.Font.GothamSemibold
PerfTitle.Text = "Arsitektur Keamanan Ghost Stealth & APEX Breacher v9.0:"
PerfTitle.TextColor3 = Color3.fromRGB(255, 220, 105)
PerfTitle.TextSize = 12
PerfTitle.TextXAlignment = Enum.TextXAlignment.Left
PerfTitle.Parent = PerfCard

local PerfDesc = Instance.new("TextLabel")
PerfDesc.Size = UDim2.new(1, -24, 0, 80)
PerfDesc.Position = UDim2.new(0, 12, 0, 28)
PerfDesc.BackgroundTransparency = 1
PerfDesc.Font = Enum.Font.Gotham
PerfDesc.Text = "• Single-File All-in-One: Auto-Loader, 7-Pass Breacher, RemoteMock & Smart CSG Splitter.\n• Zero _G / shared Leak: Tidak meninggalkan jejak variabel global yang bisa dipindai pemilik map.\n• Unified 1-Loop Engine: Seluruh animasi 3D & FPS Guard berjalan dalam 1 loop hemat CPU.\n• 4ms Frame-Budget Engine: Menjaga FPS tetap 60 FPS agar detektor lag-spike tidak pernah aktif."
PerfDesc.TextColor3 = Color3.fromRGB(168, 182, 204)
PerfDesc.TextSize = 10
PerfDesc.TextWrapped = true
PerfDesc.TextXAlignment = Enum.TextXAlignment.Left
PerfDesc.Parent = PerfCard

local ConfigCard = addSectionCard(PageStealth, 78)
local HotkeyBtn = Instance.new("TextButton")
HotkeyBtn.Size = UDim2.new(1, -24, 0, 28)
HotkeyBtn.Position = UDim2.new(0, 12, 0, 8)
HotkeyBtn.BackgroundColor3 = Color3.fromRGB(36, 48, 72)
HotkeyBtn.Font = Enum.Font.GothamSemibold
HotkeyBtn.Text = "⌨ Hotkey Toggle UI: " .. tostring(Config.ToggleHotkey) .. " (Klik untuk ubah)"
HotkeyBtn.TextColor3 = Color3.fromRGB(255, 224, 120)
HotkeyBtn.TextSize = 10
HotkeyBtn.Parent = ConfigCard
Instance.new("UICorner", HotkeyBtn).CornerRadius = UDim.new(0, 6)

local ResetCfgBtn = Instance.new("TextButton")
ResetCfgBtn.Size = UDim2.new(0.33, -10, 0, 26)
ResetCfgBtn.Position = UDim2.new(0, 12, 0, 42)
ResetCfgBtn.BackgroundColor3 = Color3.fromRGB(96, 56, 38)
ResetCfgBtn.Font = Enum.Font.GothamSemibold
ResetCfgBtn.Text = "↺ Reset Default"
ResetCfgBtn.TextColor3 = Color3.fromRGB(255, 232, 210)
ResetCfgBtn.TextSize = 10
ResetCfgBtn.Parent = ConfigCard
Instance.new("UICorner", ResetCfgBtn).CornerRadius = UDim.new(0, 6)

local ExportCfgBtn = Instance.new("TextButton")
ExportCfgBtn.Size = UDim2.new(0.33, -8, 0, 26)
ExportCfgBtn.Position = UDim2.new(0.34, 4, 0, 42)
ExportCfgBtn.BackgroundColor3 = Color3.fromRGB(36, 98, 128)
ExportCfgBtn.Font = Enum.Font.GothamSemibold
ExportCfgBtn.Text = "⬇ Export JSON"
ExportCfgBtn.TextColor3 = Color3.fromRGB(220, 245, 255)
ExportCfgBtn.TextSize = 10
ExportCfgBtn.Parent = ConfigCard
Instance.new("UICorner", ExportCfgBtn).CornerRadius = UDim.new(0, 6)

local ImportCfgBtn = Instance.new("TextButton")
ImportCfgBtn.Size = UDim2.new(0.33, -10, 0, 26)
ImportCfgBtn.Position = UDim2.new(0.67, 0, 0, 42)
ImportCfgBtn.BackgroundColor3 = Color3.fromRGB(46, 108, 68)
ImportCfgBtn.Font = Enum.Font.GothamSemibold
ImportCfgBtn.Text = "⬆ Import JSON"
ImportCfgBtn.TextColor3 = Color3.fromRGB(220, 255, 225)
ImportCfgBtn.TextSize = 10
ImportCfgBtn.Parent = ConfigCard
Instance.new("UICorner", ImportCfgBtn).CornerRadius = UDim.new(0, 6)

local function refreshAllConfigWidgets()
    for _, refresh in ipairs(ToggleRefreshers) do pcall(refresh) end
    for _, refresh in ipairs(SliderRefreshers) do pcall(refresh) end
    HotkeyBtn.Text = "⌨ Hotkey Toggle UI: " .. tostring(Config.ToggleHotkey) .. " (Klik untuk ubah)"
    pcall(HubExt.UpdateHologramClipper, Config.ShowHologramClipper == true)
    pcall(HubExt.SetGhostRemoteSpy, Config.GhostRemoteSpy == true)
end

trackConn(HotkeyBtn.MouseButton1Click:Connect(function()
    State.IsBindingHotkey = true
    HotkeyBtn.Text = "⌨ Tekan tombol keyboard mana saja..."
end))

trackConn(ResetCfgBtn.MouseButton1Click:Connect(function()
    for k, v in pairs(DefaultConfig) do Config[k] = v end
    saveConfig()
    refreshAllConfigWidgets()
    appendLog("Config direset ke DefaultConfig.")
    showToast("Config direset ke default!", false)
end))

trackConn(ExportCfgBtn.MouseButton1Click:Connect(function()
    ensureFolders()
    local okEnc, jsonStr = pcall(function() return HttpService:JSONEncode(Config) end)
    if okEnc and type(jsonStr) == "string" then
        if Env.writefile then pcall(Env.writefile, CONFIG_BACKUP_PATH, jsonStr) end
        if Env.setclipboard then pcall(Env.setclipboard, jsonStr) end
        appendLog("Backup Config JSON diekspor ke: " .. CONFIG_BACKUP_PATH)
        showToast("Config JSON diekspor & disalin!", false)
    else
        showToast("Gagal encode Config JSON!", true)
    end
end))

trackConn(ImportCfgBtn.MouseButton1Click:Connect(function()
    if not (Env.isfile and Env.readfile) then
        showToast("Executor tidak mendukung readfile!", true)
        return
    end
    local okR, rawCfg = pcall(function()
        return Env.isfile(CONFIG_BACKUP_PATH) and Env.readfile(CONFIG_BACKUP_PATH) or nil
    end)
    if not okR or type(rawCfg) ~= "string" then
        appendLog("File backup tidak ditemukan: " .. CONFIG_BACKUP_PATH)
        showToast("Backup JSON tidak ditemukan!", true)
        return
    end
    local okD, dec = pcall(function() return HttpService:JSONDecode(rawCfg) end)
    if okD and type(dec) == "table" then
        for k, defVal in pairs(DefaultConfig) do
            if dec[k] ~= nil and typeof(dec[k]) == typeof(defVal) then
                Config[k] = dec[k]
            end
        end
        saveConfig()
        refreshAllConfigWidgets()
        appendLog("Config JSON berhasil diimpor & diterapkan.")
        showToast("Config JSON diimpor!", false)
    else
        appendLog("ERROR: Format backup JSON tidak valid.")
        showToast("Format JSON tidak valid!", true)
    end
end))

-- [Fixes Bug #4] Dedicated Full Unload Button (while ✕ minimizes safely to FloatPill)
local UnloadBtn = Instance.new("TextButton")
UnloadBtn.Size = UDim2.new(1, 0, 0, 36)
UnloadBtn.BackgroundColor3 = Color3.fromRGB(128, 34, 44)
UnloadBtn.Font = Enum.Font.GothamBold
UnloadBtn.Text = "🛑 UNLOAD & HAPUS TOTAL HUB DARI MEMORI"
UnloadBtn.TextColor3 = Color3.fromRGB(255, 225, 230)
UnloadBtn.TextSize = 11
UnloadBtn.Parent = PageStealth
Instance.new("UICorner", UnloadBtn).CornerRadius = UDim.new(0, 8)

-- ================================================================================
-- TAB 5: ULTRA PRO EXTENSIONS (CHUNK-SWEEPER, REMOTEMOCK, SLIDERS, UNIVERSE & SPY)
-- ================================================================================
local ProfileCard = addSectionCard(PageProExt, 112)
local ProfileTitle = Instance.new("TextLabel")
ProfileTitle.Size = UDim2.new(1, -24, 0, 18)
ProfileTitle.Position = UDim2.new(0, 12, 0, 6)
ProfileTitle.BackgroundTransparency = 1
ProfileTitle.Font = Enum.Font.GothamBold
ProfileTitle.Text = "🎛️ Profil Ekspor, Chunk-Sweeper & Delta-Snapshot Merger"
ProfileTitle.TextColor3 = Color3.fromRGB(255, 222, 105)
ProfileTitle.TextSize = 12
ProfileTitle.TextXAlignment = Enum.TextXAlignment.Left
ProfileTitle.Parent = ProfileCard

local ProfileBtn = Instance.new("TextButton")
ProfileBtn.Size = UDim2.new(0.46, -8, 0, 24)
ProfileBtn.Position = UDim2.new(0, 12, 0, 26)
ProfileBtn.BackgroundColor3 = Color3.fromRGB(44, 38, 24)
ProfileBtn.Font = Enum.Font.GothamSemibold
ProfileBtn.Text = "Profil: " .. tostring(Config.ExportProfile)
ProfileBtn.TextColor3 = Color3.fromRGB(255, 220, 105)
ProfileBtn.TextSize = 11
ProfileBtn.Parent = ProfileCard
Instance.new("UICorner", ProfileBtn).CornerRadius = UDim.new(0, 6)

local ClipCenterBtn = Instance.new("TextButton")
ClipCenterBtn.Size = UDim2.new(0.54, -16, 0, 24)
ClipCenterBtn.Position = UDim2.new(0.46, 4, 0, 26)
ClipCenterBtn.BackgroundColor3 = Color3.fromRGB(32, 64, 96)
ClipCenterBtn.Font = Enum.Font.GothamSemibold
ClipCenterBtn.Text = "📍 Set Pusat Clipper ke Karakter"
ClipCenterBtn.TextColor3 = Color3.fromRGB(175, 225, 255)
ClipCenterBtn.TextSize = 10
ClipCenterBtn.Parent = ProfileCard
Instance.new("UICorner", ClipCenterBtn).CornerRadius = UDim.new(0, 6)

local CaptureBaseBtn = Instance.new("TextButton")
CaptureBaseBtn.Size = UDim2.new(0.48, -8, 0, 24)
CaptureBaseBtn.Position = UDim2.new(0, 12, 0, 54)
CaptureBaseBtn.BackgroundColor3 = Color3.fromRGB(34, 88, 76)
CaptureBaseBtn.Font = Enum.Font.GothamSemibold
CaptureBaseBtn.Text = "📸 Capture Base Snapshot"
CaptureBaseBtn.TextColor3 = Color3.fromRGB(175, 255, 225)
CaptureBaseBtn.TextSize = 10
CaptureBaseBtn.Parent = ProfileCard
Instance.new("UICorner", CaptureBaseBtn).CornerRadius = UDim.new(0, 6)

local MergeDeltaBtn = Instance.new("TextButton")
MergeDeltaBtn.Size = UDim2.new(0.25, -6, 0, 24)
MergeDeltaBtn.Position = UDim2.new(0.48, 4, 0, 54)
MergeDeltaBtn.BackgroundColor3 = Color3.fromRGB(115, 76, 32)
MergeDeltaBtn.Font = Enum.Font.GothamSemibold
MergeDeltaBtn.Text = "🧬 Cek Delta"
MergeDeltaBtn.TextColor3 = Color3.fromRGB(255, 230, 165)
MergeDeltaBtn.TextSize = 10
MergeDeltaBtn.Parent = ProfileCard
Instance.new("UICorner", MergeDeltaBtn).CornerRadius = UDim.new(0, 6)

local ExportDeltaBtn = Instance.new("TextButton")
ExportDeltaBtn.Size = UDim2.new(0.27, -14, 0, 24)
ExportDeltaBtn.Position = UDim2.new(0.73, 2, 0, 54)
ExportDeltaBtn.BackgroundColor3 = Color3.fromRGB(46, 108, 68)
ExportDeltaBtn.Font = Enum.Font.GothamSemibold
ExportDeltaBtn.Text = "💾 Export Delta"
ExportDeltaBtn.TextColor3 = Color3.fromRGB(215, 255, 225)
ExportDeltaBtn.TextSize = 10
ExportDeltaBtn.Parent = ProfileCard
Instance.new("UICorner", ExportDeltaBtn).CornerRadius = UDim.new(0, 6)

local FPSStatusLabel = Instance.new("TextLabel")
FPSStatusLabel.Size = UDim2.new(1, -24, 0, 14)
FPSStatusLabel.Position = UDim2.new(0, 12, 0, 81)
FPSStatusLabel.BackgroundTransparency = 1
FPSStatusLabel.Font = Enum.Font.Gotham
FPSStatusLabel.Text = "⚡ FPS: 60 | Budget: 4.0ms | Rules: 0 | MockReturns: 0"
FPSStatusLabel.TextColor3 = Color3.fromRGB(130, 235, 190)
FPSStatusLabel.TextSize = 10
FPSStatusLabel.TextXAlignment = Enum.TextXAlignment.Left
FPSStatusLabel.Parent = ProfileCard
FPSStatusLabelRef = FPSStatusLabel

local SnapshotStatusLabel = Instance.new("TextLabel")
SnapshotStatusLabel.Size = UDim2.new(1, -24, 0, 14)
SnapshotStatusLabel.Position = UDim2.new(0, 12, 0, 95)
SnapshotStatusLabel.BackgroundTransparency = 1
SnapshotStatusLabel.Font = Enum.Font.Gotham
SnapshotStatusLabel.Text = "📸 Base Snapshot: Belum direkam (Cocok untuk Tycoon/Upgrade bertahap)"
SnapshotStatusLabel.TextColor3 = Color3.fromRGB(165, 185, 210)
SnapshotStatusLabel.TextSize = 9
SnapshotStatusLabel.TextXAlignment = Enum.TextXAlignment.Left
SnapshotStatusLabel.Parent = ProfileCard
SnapshotStatusRef = SnapshotStatusLabel

-- Interactive Live Sliders for Radius & Frame Budget
addSliderRow(PageProExt, "Radius Area Clipper (Crop Map)", "stud", "AreaClipRadius", 100, 3000, 50, function()
    if Config.ShowHologramClipper then
        HubExt.UpdateHologramClipper(true)
    end
    if refreshMiniRadar then
        refreshMiniRadar()
    end
end)

addSliderRow(PageProExt, "Radius Chunk-Sweeper (Anti-StreamOut)", "stud", "ChunkSweepRadius", 300, 5000, 100)
addSliderRow(PageProExt, "Frame Budget Anti-Freeze", "ms", "FrameBudgetMs", 1, 16, 1)

local profileCycle = {"FullStudio", "AreaClip", "ScriptsOnly", "LitePreview"}
trackConn(ProfileBtn.MouseButton1Click:Connect(function()
    local curIdx = 1
    for i, p in ipairs(profileCycle) do
        if p == Config.ExportProfile then
            curIdx = i
            break
        end
    end
    local nextProf = profileCycle[(curIdx % #profileCycle) + 1]
    Config.ExportProfile = nextProf
    if nextProf == "FullStudio" then
        Config.IncludeWorkspace = true
        Config.UseAreaClipper = false
        Config.ExtractScripts = true
    elseif nextProf == "AreaClip" then
        Config.IncludeWorkspace = true
        Config.UseAreaClipper = true
        HubExt.SetClipOriginToPlayer()
    elseif nextProf == "ScriptsOnly" then
        Config.IncludeWorkspace = false
        Config.IncludeTerrain = false
        Config.ExtractScripts = true
        Config.ExportStandaloneScripts = true
    elseif nextProf == "LitePreview" then
        Config.IncludeWorkspace = true
        Config.UseAreaClipper = true
        Config.AreaClipRadius = 250
        Config.ExportStandaloneScripts = false
    end
    ProfileBtn.Text = "Profil: " .. nextProf
    saveConfig()
    appendLog("Profil ekspor diubah ke: " .. nextProf)
end))

trackConn(ClipCenterBtn.MouseButton1Click:Connect(function()
    local pos = HubExt.SetClipOriginToPlayer()
    Config.UseAreaClipper = true
    saveConfig()
    if Config.ShowHologramClipper then
        HubExt.UpdateHologramClipper(true)
    end
    if refreshMiniRadar then
        refreshMiniRadar()
    end
    appendLog(string.format("Pusat Area Clipper dikunci di (%.1f, %.1f, %.1f) | Radius: %d stud", pos.X, pos.Y, pos.Z, Config.AreaClipRadius))
end))

trackConn(CaptureBaseBtn.MouseButton1Click:Connect(function()
    task.spawn(function()
        local count = HubExt.CaptureBaseSnapshot()
        appendLog(string.format("Base Snapshot terkunci: %d objek tercatat.", count))
    end)
end))

trackConn(MergeDeltaBtn.MouseButton1Click:Connect(function()
    task.spawn(function()
        if State.BaseSnapshotCount == 0 then
            appendLog("Capture Base Snapshot terlebih dahulu sebelum mengecek delta!")
            return
        end
        local diff = HubExt.ScanDeltaDiff()
        appendLog(string.format("Delta Scan selesai: +%d objek baru terdeteksi sejak Base Snapshot!", diff))
    end)
end))

trackConn(ExportDeltaBtn.MouseButton1Click:Connect(function()
    task.spawn(function()
        if State.IsRunning or State.IsScanningScripts then
            appendLog("Tunggu proses aktif selesai sebelum mengekspor Delta.")
            return
        end
        if State.BaseSnapshotCount == 0 then
            appendLog("Capture Base Snapshot terlebih dahulu sebelum mengekspor Delta!")
            return
        end
        ensureFolders()
        local pId, pName = getPlaceInfo()
        local deltaPath = string.format("%s/%s_%d_%s_DeltaMerge.rbxlx", DUMP_FOLDER, pName, pId, tostring(os.date("%Y%m%d_%H%M%S")))
        local deltaXml = {
            '<?xml version="1.0" encoding="utf-8"?>',
            '<roblox xmlns:xmime="http://www.w3.org/2005/05/xmlmime" xmlns:xsi="http://www.w3.org/2001/XMLSchema-instance" xsi:noNamespaceSchemaLocation="http://www.roblox.com/roblox.xsd" version="4">',
            '<Item class="Workspace" referent="RBX00000001"><Properties><string name="Name">Workspace</string></Properties>',
            '<Item class="Folder" referent="RBX00000002"><Properties><string name="Name">BimSakSin_DeltaMerge_Upgrades</string></Properties>',
        }
        local deltaRef = 100
        local exportedCount = 0
        local lastYield = os.clock()
        local ws = safeGetService("Workspace")
        if ws then
            local okDesc, desc = pcall(function() return ws:GetDescendants() end)
            if okDesc and type(desc) == "table" then
                local emptyRefMap = {} :: {[Instance]: string}
                local emptyScriptLookup = {} :: {[Instance]: ScriptEntry}
                for _, item in ipairs(desc) do
                    local okP, fPath = pcall(function() return item:GetFullName() end)
                    if typeof(item) == "Instance"
                        and (item:IsA("BasePart") or item:IsA("Decal") or item:IsA("Texture") or item:IsA("SpecialMesh"))
                        and (not okP or not tostring(fPath):find("BimSakSin", 1, true))
                    then
                        local fp = HubExt.ComputeFingerprint(item)
                        if not State.BaseSnapshotFingerprints[fp] then
                            deltaRef += 1
                            exportedCount += 1
                            local dClass = (Config.ConvertCSGUnionFallback and (item.ClassName == "UnionOperation" or item.ClassName == "NegateOperation"))
                                and "Part" or item.ClassName
                            table.insert(deltaXml, string.format('<Item class="%s" referent="RBX%08d"><Properties>', dClass, deltaRef))
                            serializeSingleInstanceProperties(deltaXml, item, emptyRefMap, emptyScriptLookup)
                            table.insert(deltaXml, "</Properties></Item>")
                        end
                    end
                    if os.clock() - lastYield > HubExt.GetBudgetSeconds() then
                        task.wait()
                        lastYield = os.clock()
                    end
                end
            end
        end
        table.insert(deltaXml, "</Item></Item></roblox>")
        if exportedCount == 0 then
            appendLog("Tidak ada objek Part baru untuk diekspor pada Delta Merge.")
            return
        end
        if Env.writefile then
            local okW, errW = pcall(Env.writefile, deltaPath, table.concat(deltaXml, "\n"))
            if okW then
                State.LastSavedFile = deltaPath
                if SnapshotStatusRef then
                    SnapshotStatusRef.Text = string.format("💾 Delta Exported: +%d Parts baru disimpan ke %s", exportedCount, deltaPath)
                end
                appendLog(string.format("SUKSES Delta Merge: +%d Parts baru -> %s", exportedCount, deltaPath))
                showToast(string.format("Delta Exported (+%d Parts)!", exportedCount), false)
            else
                appendLog("Gagal menyimpan Delta Merge: " .. tostring(errW))
            end
        end
    end)
end))

addToggleRow(PageProExt, "Autonomous Chunk-Sweeper (StreamingEnabled)", "Otomatis menyapu grid koordinat map agar area jauh terekam 100% utuh", "AutoChunkSweep")
addToggleRow(PageProExt, "Traffic-to-Server-Script & RemoteMock Synthesizer", "Rekam RemoteEvent & Return-Value InvokeServer agar Shop/Inventory jalan di Studio", "SynthesizeServerScripts", function(active)
    if active then
        HubExt.EnsureUnifiedRemoteHook()
        appendLog("Traffic-to-Server & RemoteMock Synthesizer aktif merekam interaksi.")
    end
end)
addToggleRow(PageProExt, "RemoteFunction Return-Value Sniffer (Mock Data)", "Sadap balasan data asli server saat InvokeServer dipanggil", "RecordRemoteReturns")
addToggleRow(PageProExt, "AI Semantic Variable Beautifier", "Ubah nama variabel hasil dekompilasi (v1, u1, p1) menjadi nama semantik", "AIBeautifyVariables")
addToggleRow(PageProExt, "Area Clipper (Crop Map Radius Karakter)", "Hanya salin Part/Model di dalam radius AreaClipRadius agar map raksasa ringan", "UseAreaClipper")
addToggleRow(PageProExt, "Adaptive FPS-Guard Anti-Freeze", "Jaga budget waktu frame agar game tetap 60 FPS tanpa lag-spike", "AdaptiveFPSGuard")
addToggleRow(PageProExt, "Auto-Inject Studio Post-Import Playability Fixer", "Sematkan modul perbaikan otomatis Lighting/PrimaryPart/Vault di .rbxlx", "InjectPostImportFixer")
addToggleRow(PageProExt, "3D Holographic Clipper Dome (Workspace Visual)", "Tampilkan kubah holografis radius Area Clipper langsung di dunia game", "ShowHologramClipper", function(active)
    HubExt.UpdateHologramClipper(active)
end)
addToggleRow(PageProExt, "Pure-Luau Bytecode Lifter (Decompiler Fallback)", "Bongkar konstanta, service & pseudo-Luau langsung dari bytecode biner", "PureBytecodeLifter")
addToggleRow(PageProExt, "Zero-OOM Disk Streaming Flush (appendfile)", "Tulis XML bertahap ke penyimpanan agar map >50.000 Part bebas crash RAM", "UseDiskStreamFlush")
addToggleRow(PageProExt, "CSG UnionOperation -> Studio Part Fallback", "Konversi Union/NegateOperation agar bangunan CSG tidak bolong di Studio", "ConvertCSGUnionFallback")
addToggleRow(PageProExt, "Asset ID Harvester (000_ASSET_MANIFEST.json)", "Kumpulkan semua MeshId, PBR Texture, SoundId & AnimationId ke manifest JSON", "HarvestAssetManifest")
addToggleRow(PageProExt, "Auto-Wiring Obby, Door & Tycoon Synthesizer", "Otomatis pasang script KillBrick, Checkpoint, Pintu & Tombol Tycoon di Studio", "AutoWireGameplayPatterns")
addToggleRow(PageProExt, "Anti-Kick & Anti-Teleport Clone Shield", "Blokir panggilan Kick & Teleport jebakan anti-dump selama pemindaian aktif", "EnableCloneShield")
addToggleRow(PageProExt, "Ghost Remote Spy (Live Traffic Monitor)", "Pantau FireServer/InvokeServer secara diam-diam di panel bawah", "GhostRemoteSpy", function(active)
    HubExt.SetGhostRemoteSpy(active)
end)

-- [NEW FEATURE #4] Multi-Place Universe Crawler & Sub-Place Teleporter Card
do
    local UniverseCard = addSectionCard(PageProExt, 118)
    local UniverseHeader = Instance.new("TextLabel")
    UniverseHeader.Size = UDim2.new(0.62, -12, 0, 20)
    UniverseHeader.Position = UDim2.new(0, 10, 0, 6)
    UniverseHeader.BackgroundTransparency = 1
    UniverseHeader.Font = Enum.Font.GothamBold
    UniverseHeader.Text = "🌐 Multi-Place Universe Crawler"
    UniverseHeader.TextColor3 = Color3.fromRGB(255, 222, 105)
    UniverseHeader.TextSize = 11
    UniverseHeader.TextXAlignment = Enum.TextXAlignment.Left
    UniverseHeader.Parent = UniverseCard

    local ScanUniverseBtn = Instance.new("TextButton")
    ScanUniverseBtn.Size = UDim2.new(0.38, -10, 0, 20)
    ScanUniverseBtn.Position = UDim2.new(0.62, 0, 0, 6)
    ScanUniverseBtn.BackgroundColor3 = Color3.fromRGB(36, 98, 168)
    ScanUniverseBtn.Font = Enum.Font.GothamBold
    ScanUniverseBtn.Text = "🔎 Scan Sub-Places"
    ScanUniverseBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
    ScanUniverseBtn.TextSize = 10
    ScanUniverseBtn.Parent = UniverseCard
    Instance.new("UICorner", ScanUniverseBtn).CornerRadius = UDim.new(0, 5)

    local UniverseScroll = Instance.new("ScrollingFrame")
    UniverseScroll.Size = UDim2.new(1, -20, 0, 82)
    UniverseScroll.Position = UDim2.new(0, 10, 0, 30)
    UniverseScroll.BackgroundColor3 = Color3.fromRGB(11, 14, 20)
    UniverseScroll.BorderSizePixel = 0
    UniverseScroll.ScrollBarThickness = 4
    UniverseScroll.CanvasSize = UDim2.new(0, 0, 0, 0)
    UniverseScroll.AutomaticCanvasSize = Enum.AutomaticSize.Y
    UniverseScroll.Parent = UniverseCard
    Instance.new("UICorner", UniverseScroll).CornerRadius = UDim.new(0, 6)

    local UniverseListLayout = Instance.new("UIListLayout")
    UniverseListLayout.Padding = UDim.new(0, 4)
    UniverseListLayout.SortOrder = Enum.SortOrder.LayoutOrder
    UniverseListLayout.Parent = UniverseScroll

    trackConn(ScanUniverseBtn.MouseButton1Click:Connect(function()
        ScanUniverseBtn.Text = "⏳ Scanning..."
        task.spawn(function()
            local places = HubExt.ScanUniverseSubPlaces()
            for _, ch in ipairs(UniverseScroll:GetChildren()) do
                if ch:IsA("TextButton") then ch:Destroy() end
            end
            for idx, pl in ipairs(places) do
                local pBtn = Instance.new("TextButton")
                pBtn.LayoutOrder = idx
                pBtn.Size = UDim2.new(1, -6, 0, 24)
                pBtn.BackgroundColor3 = Color3.fromRGB(24, 30, 42)
                pBtn.Font = Enum.Font.Gotham
                pBtn.Text = string.format("  🚀 [%d] %s  (Klik Teleport & Auto-Copy)", pl.PlaceId, pl.Name)
                pBtn.TextColor3 = Color3.fromRGB(175, 225, 255)
                pBtn.TextSize = 10
                pBtn.TextXAlignment = Enum.TextXAlignment.Left
                pBtn.Parent = UniverseScroll
                Instance.new("UICorner", pBtn).CornerRadius = UDim.new(0, 5)

                trackConn(pBtn.MouseButton1Click:Connect(function()
                    if pl.PlaceId > 0 and pl.PlaceId ~= game.PlaceId then
                        Config.AutoCopyOnJoin = true
                        Config.AutoRequeueTeleport = true
                        saveConfig()
                        registerTeleportPersistence()
                        appendLog(string.format("Teleport ke Sub-Place %s (%d) + Auto-Copy aktif...", pl.Name, pl.PlaceId))
                        pcall(function()
                            TeleportService:Teleport(pl.PlaceId, LocalPlayer)
                        end)
                    else
                        appendLog("Anda sudah berada di Place ini.")
                    end
                end))
            end
            appendLog(string.format("Universe Crawler menemukan %d sub-place dalam game ini.", #places))
            ScanUniverseBtn.Text = "🔎 Scan Sub-Places"
        end)
    end))
end

-- Interactive 2D Top-Down Mini-Radar Card
do
    local RadarCard = addSectionCard(PageProExt, 126)
    local RadarHeader = Instance.new("TextLabel")
    RadarHeader.Size = UDim2.new(0.66, -12, 0, 20)
    RadarHeader.Position = UDim2.new(0, 10, 0, 6)
    RadarHeader.BackgroundTransparency = 1
    RadarHeader.Font = Enum.Font.GothamBold
    RadarHeader.Text = "📡 Interactive 2D Top-Down Map Radar"
    RadarHeader.TextColor3 = Color3.fromRGB(255, 222, 105)
    RadarHeader.TextSize = 11
    RadarHeader.TextXAlignment = Enum.TextXAlignment.Left
    RadarHeader.Parent = RadarCard

    local RefreshRadarBtn = Instance.new("TextButton")
    RefreshRadarBtn.Size = UDim2.new(0.34, -10, 0, 20)
    RefreshRadarBtn.Position = UDim2.new(0.66, 0, 0, 6)
    RefreshRadarBtn.BackgroundColor3 = Color3.fromRGB(36, 98, 168)
    RefreshRadarBtn.Font = Enum.Font.GothamBold
    RefreshRadarBtn.Text = "🔄 Scan Radar"
    RefreshRadarBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
    RefreshRadarBtn.TextSize = 10
    RefreshRadarBtn.Parent = RadarCard
    Instance.new("UICorner", RefreshRadarBtn).CornerRadius = UDim.new(0, 5)

    local RadarCanvas = Instance.new("Frame")
    RadarCanvas.Size = UDim2.new(1, -20, 0, 90)
    RadarCanvas.Position = UDim2.new(0, 10, 0, 30)
    RadarCanvas.BackgroundColor3 = Color3.fromRGB(10, 14, 21)
    RadarCanvas.BorderSizePixel = 0
    RadarCanvas.ClipsDescendants = true
    RadarCanvas.Parent = RadarCard
    Instance.new("UICorner", RadarCanvas).CornerRadius = UDim.new(0, 6)

    refreshMiniRadar = function()
        for _, ch in ipairs(RadarCanvas:GetChildren()) do
            if ch:IsA("GuiObject") then ch:Destroy() end
        end
        local origin = HubExt.GetClipOrigin()
        local range = math.max(tonumber(Config.AreaClipRadius) or 500, 150)

        local centerDot = Instance.new("Frame")
        centerDot.Size = UDim2.new(0, 8, 0, 8)
        centerDot.AnchorPoint = Vector2.new(0.5, 0.5)
        centerDot.Position = UDim2.new(0.5, 0, 0.5, 0)
        centerDot.BackgroundColor3 = Color3.fromRGB(255, 215, 70)
        centerDot.BorderSizePixel = 0
        centerDot.Parent = RadarCanvas
        Instance.new("UICorner", centerDot).CornerRadius = UDim.new(1, 0)

        local plotted = 0
        for _, obj in ipairs(workspace:GetChildren()) do
            if obj:IsA("Model") or obj:IsA("BasePart") then
                local pos: Vector3? = nil
                if obj:IsA("BasePart") then
                    pos = obj.Position
                else
                    local okP, cf = pcall(function() return obj:GetPivot() end)
                    if okP and typeof(cf) == "CFrame" then pos = cf.Position end
                end
                if pos then
                    local dx = (pos.X - origin.X) / (range * 2)
                    local dz = (pos.Z - origin.Z) / (range * 2)
                    if math.abs(dx) <= 0.48 and math.abs(dz) <= 0.48 then
                        plotted += 1
                        local blip = Instance.new("Frame")
                        blip.Size = UDim2.new(0, 5, 0, 5)
                        blip.AnchorPoint = Vector2.new(0.5, 0.5)
                        blip.Position = UDim2.new(0.5 + dx, 0, 0.5 + dz, 0)
                        blip.BackgroundColor3 = obj:IsA("Model") and Color3.fromRGB(80, 225, 185) or Color3.fromRGB(120, 175, 245)
                        blip.BorderSizePixel = 0
                        blip.Parent = RadarCanvas
                        Instance.new("UICorner", blip).CornerRadius = UDim.new(1, 0)
                        if plotted >= 65 then break end
                    end
                end
            end
        end
    end

    trackConn(RefreshRadarBtn.MouseButton1Click:Connect(function()
        refreshMiniRadar()
        if Config.ShowHologramClipper then
            HubExt.UpdateHologramClipper(true)
        end
        appendLog("2D Top-Down Radar diperbarui di sekitar posisi karakter.")
    end))
end

do
    local SpyCard = addSectionCard(PageProExt, 128)
    local SpyHeader = Instance.new("TextLabel")
    SpyHeader.Size = UDim2.new(0.36, -10, 0, 22)
    SpyHeader.Position = UDim2.new(0, 10, 0, 6)
    SpyHeader.BackgroundTransparency = 1
    SpyHeader.Font = Enum.Font.GothamBold
    SpyHeader.Text = "👻 Ghost Spy & Flow"
    SpyHeader.TextColor3 = Color3.fromRGB(255, 222, 105)
    SpyHeader.TextSize = 10
    SpyHeader.TextTruncate = Enum.TextTruncate.AtEnd
    SpyHeader.TextXAlignment = Enum.TextXAlignment.Left
    SpyHeader.Parent = SpyCard

    local MapRemoteBtn = Instance.new("TextButton")
    MapRemoteBtn.Size = UDim2.new(0.20, -4, 0, 22)
    MapRemoteBtn.Position = UDim2.new(0.36, 0, 0, 6)
    MapRemoteBtn.BackgroundColor3 = Color3.fromRGB(36, 98, 168)
    MapRemoteBtn.Font = Enum.Font.GothamBold
    MapRemoteBtn.Text = "🗺 Flow"
    MapRemoteBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
    MapRemoteBtn.TextSize = 10
    MapRemoteBtn.Parent = SpyCard
    Instance.new("UICorner", MapRemoteBtn).CornerRadius = UDim.new(0, 5)

    local CopySpyBtn = Instance.new("TextButton")
    CopySpyBtn.Size = UDim2.new(0.19, -4, 0, 22)
    CopySpyBtn.Position = UDim2.new(0.56, 2, 0, 6)
    CopySpyBtn.BackgroundColor3 = Color3.fromRGB(48, 56, 74)
    CopySpyBtn.Font = Enum.Font.GothamSemibold
    CopySpyBtn.Text = "📋 Log"
    CopySpyBtn.TextColor3 = Color3.fromRGB(210, 230, 255)
    CopySpyBtn.TextSize = 10
    CopySpyBtn.Parent = SpyCard
    Instance.new("UICorner", CopySpyBtn).CornerRadius = UDim.new(0, 5)

    local CopySnippetBtn = Instance.new("TextButton")
    CopySnippetBtn.Size = UDim2.new(0.25, -12, 0, 22)
    CopySnippetBtn.Position = UDim2.new(0.75, 4, 0, 6)
    CopySnippetBtn.BackgroundColor3 = Color3.fromRGB(46, 108, 68)
    CopySnippetBtn.Font = Enum.Font.GothamBold
    CopySnippetBtn.Text = "⚡ Snippet"
    CopySnippetBtn.TextColor3 = Color3.fromRGB(220, 255, 225)
    CopySnippetBtn.TextSize = 10
    CopySnippetBtn.Parent = SpyCard
    Instance.new("UICorner", CopySnippetBtn).CornerRadius = UDim.new(0, 5)

    local SpyScroll = Instance.new("ScrollingFrame")
    SpyScroll.Size = UDim2.new(1, -20, 0, 90)
    SpyScroll.Position = UDim2.new(0, 10, 0, 32)
    SpyScroll.BackgroundColor3 = Color3.fromRGB(11, 14, 20)
    SpyScroll.BorderSizePixel = 0
    SpyScroll.ScrollBarThickness = 4
    SpyScroll.CanvasSize = UDim2.new(0, 0, 0, 0)
    SpyScroll.AutomaticCanvasSize = Enum.AutomaticSize.XY
    SpyScroll.Parent = SpyCard
    Instance.new("UICorner", SpyScroll).CornerRadius = UDim.new(0, 6)

    local RemoteSpyBox = Instance.new("TextLabel")
    RemoteSpyBox.Size = UDim2.new(0, 0, 0, 0)
    RemoteSpyBox.AutomaticSize = Enum.AutomaticSize.XY
    RemoteSpyBox.BackgroundTransparency = 1
    RemoteSpyBox.Font = Enum.Font.Code
    RemoteSpyBox.Text = "[GhostSpy] Aktifkan toggle di atas untuk memantau RemoteEvent, atau klik 'Map Flow'."
    RemoteSpyBox.TextColor3 = Color3.fromRGB(175, 235, 195)
    RemoteSpyBox.TextSize = 10
    RemoteSpyBox.TextXAlignment = Enum.TextXAlignment.Left
    RemoteSpyBox.TextYAlignment = Enum.TextYAlignment.Top
    RemoteSpyBox.Parent = SpyScroll
    RemoteSpyBoxRef = RemoteSpyBox

    trackConn(MapRemoteBtn.MouseButton1Click:Connect(function()
        if #State.ScriptCatalog == 0 then
            scanAllScriptsInMap()
        end
        local flowText, remCount = HubExt.BuildRemoteFlowMap(State.ScriptCatalog)
        RemoteSpyBox.Text = flowText
        appendLog(string.format("Remote Flow Mapper selesai: %d RemoteEvent/Function dipetakan.", remCount))
    end))

    trackConn(CopySpyBtn.MouseButton1Click:Connect(function()
        if Env.setclipboard and #RemoteSpyBox.Text > 0 then
            pcall(Env.setclipboard, RemoteSpyBox.Text)
            appendLog("Log Remote Spy / Flow Map disalin ke clipboard!")
            showToast("Log Ghost Spy disalin!", false)
        end
    end))

    trackConn(CopySnippetBtn.MouseButton1Click:Connect(function()
        if #State.LastSpySnippet == 0 then
            appendLog("Belum ada traffic Remote yang tertangkap untuk dibuat snippet.")
            showToast("Belum ada panggilan Remote!", true)
            return
        end
        if Env.setclipboard then
            pcall(Env.setclipboard, State.LastSpySnippet)
            appendLog("Snippet FireServer/InvokeServer disalin ke clipboard!")
            showToast("Snippet Remote disalin!", false)
        else
            appendLog("Executor tidak mendukung setclipboard().")
            showToast("setclipboard tidak tersedia!", true)
        end
    end))
end

-- ================================================================================
-- TAB 6: LOG & ROBLOX STUDIO FILE PATH
-- ================================================================================
do
    local LogCard = addSectionCard(PageLogs, 250)
    LogBox = Instance.new("TextLabel")
    LogBox.Size = UDim2.new(1, -20, 1, -20)
    LogBox.Position = UDim2.new(0, 10, 0, 10)
    LogBox.BackgroundTransparency = 1
    LogBox.Font = Enum.Font.Code
    LogBox.Text = "[BimSakSin Hub APEX v9.0] Siap. Tekan RightShift atau ✕ untuk sembunyikan ke Floating Pill."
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
            showToast("Path file disalin ke clipboard!", false)
        else
            appendLog("Lokasi file: " .. State.LastSavedFile)
        end
    end))
end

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

serializeSingleInstanceProperties = function(
    xmlBuf: {string},
    inst: Instance,
    refMap: {[Instance]: string},
    scriptLookup: {[Instance]: ScriptEntry}
)
    table.insert(xmlBuf, string.format('<string name="Name">%s</string>', escapeXml(inst.Name)))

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
            local shouldAnchor = inst.Anchored
            if Config.ForceAnchorStaticParts and not shouldAnchor then
                local hasJoint = false
                local okJ, joints = pcall(function() return inst:GetJoints() end)
                if okJ and type(joints) == "table" and #joints > 0 then
                    hasJoint = true
                elseif inst:FindFirstChildWhichIsA("JointInstance") or inst:FindFirstChildWhichIsA("WeldConstraint") then
                    hasJoint = true
                end
                if not hasJoint then
                    shouldAnchor = true
                end
            end
            table.insert(xmlBuf, string.format("<bool name=\"Anchored\">%s</bool>", tostring(shouldAnchor)))
            table.insert(xmlBuf, string.format("<bool name=\"CanCollide\">%s</bool>", tostring(inst.CanCollide)))
            table.insert(xmlBuf, string.format("<bool name=\"CanTouch\">%s</bool>", tostring(inst.CanTouch)))
            table.insert(xmlBuf, string.format("<bool name=\"CanQuery\">%s</bool>", tostring(inst.CanQuery)))
            table.insert(xmlBuf, string.format("<bool name=\"CastShadow\">%s</bool>", tostring(inst.CastShadow)))
            table.insert(xmlBuf, string.format("<bool name=\"Massless\">%s</bool>", tostring(inst.Massless)))
            serializeColor3Uint8(xmlBuf, "Color3uint8", inst.Color)
            table.insert(xmlBuf, string.format("<token name=\"Material\">%d</token>", inst.Material.Value))
            pcall(function()
                if type((inst :: any).MaterialVariant) == "string" and #(inst :: any).MaterialVariant > 0 then
                    table.insert(xmlBuf, string.format('<string name="MaterialVariant">%s</string>', escapeXml((inst :: any).MaterialVariant)))
                end
            end)
            table.insert(xmlBuf, string.format("<float name=\"Reflectance\">%s</float>", formatFloat(inst.Reflectance)))
            table.insert(xmlBuf, string.format("<float name=\"Transparency\">%s</float>", formatFloat(inst.Transparency)))
            serializeCFrame(xmlBuf, "CFrame", inst.CFrame)
            serializeVector3(xmlBuf, "size", inst.Size)
            serializeVector3(xmlBuf, "Velocity", inst.AssemblyLinearVelocity)
            serializeVector3(xmlBuf, "RotVelocity", inst.AssemblyAngularVelocity)
            table.insert(xmlBuf, string.format("<token name=\"TopSurface\">%d</token>", inst.TopSurface.Value))
            table.insert(xmlBuf, string.format("<token name=\"BottomSurface\">%d</token>", inst.BottomSurface.Value))
            pcall(function()
                local cg = (inst :: any).CollisionGroup
                if type(cg) == "string" and #cg > 0 then
                    table.insert(xmlBuf, string.format('<string name="CollisionGroup">%s</string>', escapeXml(cg)))
                end
            end)

            if inst:IsA("Part") then
                table.insert(xmlBuf, string.format("<token name=\"shape\">%d</token>", inst.Shape.Value))
            elseif inst:IsA("MeshPart") then
                table.insert(xmlBuf, string.format('<Content name="MeshId"><url>%s</url></Content>', escapeXml(inst.MeshId)))
                table.insert(xmlBuf, string.format('<Content name="TextureID"><url>%s</url></Content>', escapeXml(inst.TextureID)))
                table.insert(xmlBuf, string.format("<bool name=\"DoubleSided\">%s</bool>", tostring(inst.DoubleSided)))
                pcall(function()
                    table.insert(xmlBuf, string.format("<token name=\"RenderFidelity\">%d</token>", (inst :: any).RenderFidelity.Value))
                    table.insert(xmlBuf, string.format("<token name=\"CollisionFidelity\">%d</token>", (inst :: any).CollisionFidelity.Value))
                end)
            elseif inst:IsA("TrussPart") then
                table.insert(xmlBuf, string.format("<token name=\"Style\">%d</token>", inst.Style.Value))
            elseif inst:IsA("SpawnLocation") then
                table.insert(xmlBuf, string.format("<int name=\"TeamColor\">%d</int>", inst.TeamColor.Number))
                table.insert(xmlBuf, string.format("<bool name=\"Neutral\">%s</bool>", tostring(inst.Neutral)))
                table.insert(xmlBuf, string.format("<int name=\"Duration\">%d</int>", inst.Duration))
            elseif inst:IsA("VehicleSeat") then
                table.insert(xmlBuf, string.format("<float name=\"MaxSpeed\">%s</float>", formatFloat(inst.MaxSpeed)))
                table.insert(xmlBuf, string.format("<float name=\"Torque\">%s</float>", formatFloat(inst.Torque)))
                table.insert(xmlBuf, string.format("<float name=\"TurnSpeed\">%s</float>", formatFloat(inst.TurnSpeed)))
            end
        elseif inst:IsA("SpecialMesh") then
            table.insert(xmlBuf, string.format("<token name=\"MeshType\">%d</token>", inst.MeshType.Value))
            table.insert(xmlBuf, string.format('<Content name="MeshId"><url>%s</url></Content>', escapeXml(inst.MeshId)))
            table.insert(xmlBuf, string.format('<Content name="TextureId"><url>%s</url></Content>', escapeXml(inst.TextureId)))
            serializeVector3(xmlBuf, "Scale", inst.Scale)
            serializeVector3(xmlBuf, "Offset", inst.Offset)
            serializeVector3(xmlBuf, "VertexColor", inst.VertexColor)
        elseif inst:IsA("Decal") or inst:IsA("Texture") then
            table.insert(xmlBuf, string.format('<Content name="Texture"><url>%s</url></Content>', escapeXml(inst.Texture)))
            serializeColor3(xmlBuf, "Color3", inst.Color3)
            table.insert(xmlBuf, string.format("<float name=\"Transparency\">%s</float>", formatFloat(inst.Transparency)))
            table.insert(xmlBuf, string.format("<token name=\"Face\">%d</token>", inst.Face.Value))
            if inst:IsA("Texture") then
                table.insert(xmlBuf, string.format("<float name=\"StudsPerTileU\">%s</float>", formatFloat(inst.StudsPerTileU)))
                table.insert(xmlBuf, string.format("<float name=\"StudsPerTileV\">%s</float>", formatFloat(inst.StudsPerTileV)))
            end
        elseif inst:IsA("SurfaceAppearance") then
            table.insert(xmlBuf, string.format('<Content name="ColorMap"><url>%s</url></Content>', escapeXml(inst.ColorMap)))
            table.insert(xmlBuf, string.format('<Content name="MetalnessMap"><url>%s</url></Content>', escapeXml(inst.MetalnessMap)))
            table.insert(xmlBuf, string.format('<Content name="NormalMap"><url>%s</url></Content>', escapeXml(inst.NormalMap)))
            table.insert(xmlBuf, string.format('<Content name="RoughnessMap"><url>%s</url></Content>', escapeXml(inst.RoughnessMap)))
            table.insert(xmlBuf, string.format("<token name=\"AlphaMode\">%d</token>", inst.AlphaMode.Value))
        elseif inst:IsA("Shirt") then
            table.insert(xmlBuf, string.format('<Content name="ShirtTemplate"><url>%s</url></Content>', escapeXml(inst.ShirtTemplate)))
        elseif inst:IsA("Pants") then
            table.insert(xmlBuf, string.format('<Content name="PantsTemplate"><url>%s</url></Content>', escapeXml(inst.PantsTemplate)))
        elseif inst:IsA("ShirtGraphic") then
            table.insert(xmlBuf, string.format('<Content name="Graphic"><url>%s</url></Content>', escapeXml(inst.Graphic)))
        elseif inst:IsA("BodyColors") then
            table.insert(xmlBuf, string.format("<int name=\"HeadColor\">%d</int>", inst.HeadColor.Number))
            table.insert(xmlBuf, string.format("<int name=\"TorsoColor\">%d</int>", inst.TorsoColor.Number))
            table.insert(xmlBuf, string.format("<int name=\"LeftArmColor\">%d</int>", inst.LeftArmColor.Number))
            table.insert(xmlBuf, string.format("<int name=\"RightArmColor\">%d</int>", inst.RightArmColor.Number))
            table.insert(xmlBuf, string.format("<int name=\"LeftLegColor\">%d</int>", inst.LeftLegColor.Number))
            table.insert(xmlBuf, string.format("<int name=\"RightLegColor\">%d</int>", inst.RightLegColor.Number))
        elseif inst:IsA("Humanoid") then
            table.insert(xmlBuf, string.format("<float name=\"Health\">%s</float>", formatFloat(inst.Health)))
            table.insert(xmlBuf, string.format("<float name=\"MaxHealth\">%s</float>", formatFloat(inst.MaxHealth)))
            table.insert(xmlBuf, string.format("<float name=\"WalkSpeed\">%s</float>", formatFloat(inst.WalkSpeed)))
            table.insert(xmlBuf, string.format("<float name=\"JumpPower\">%s</float>", formatFloat(inst.JumpPower)))
            table.insert(xmlBuf, string.format("<float name=\"JumpHeight\">%s</float>", formatFloat(inst.JumpHeight)))
            table.insert(xmlBuf, string.format("<bool name=\"UseJumpPower\">%s</bool>", tostring(inst.UseJumpPower)))
            table.insert(xmlBuf, string.format("<token name=\"RigType\">%d</token>", inst.RigType.Value))
            table.insert(xmlBuf, string.format("<float name=\"HipHeight\">%s</float>", formatFloat(inst.HipHeight)))
        elseif inst:IsA("Light") then
            serializeColor3(xmlBuf, "Color", inst.Color)
            table.insert(xmlBuf, string.format("<float name=\"Brightness\">%s</float>", formatFloat(inst.Brightness)))
            table.insert(xmlBuf, string.format("<bool name=\"Enabled\">%s</bool>", tostring(inst.Enabled)))
            table.insert(xmlBuf, string.format("<bool name=\"Shadows\">%s</bool>", tostring(inst.Shadows)))
            if inst:IsA("PointLight") then
                table.insert(xmlBuf, string.format("<float name=\"Range\">%s</float>", formatFloat(inst.Range)))
            elseif inst:IsA("SpotLight") or inst:IsA("SurfaceLight") then
                table.insert(xmlBuf, string.format("<float name=\"Range\">%s</float>", formatFloat(inst.Range)))
                table.insert(xmlBuf, string.format("<float name=\"Angle\">%s</float>", formatFloat(inst.Angle)))
                table.insert(xmlBuf, string.format("<token name=\"Face\">%d</token>", inst.Face.Value))
            end
        elseif inst:IsA("Lighting") then
            serializeColor3(xmlBuf, "Ambient", inst.Ambient)
            serializeColor3(xmlBuf, "OutdoorAmbient", inst.OutdoorAmbient)
            serializeColor3(xmlBuf, "ColorShift_Top", inst.ColorShift_Top)
            serializeColor3(xmlBuf, "ColorShift_Bottom", inst.ColorShift_Bottom)
            serializeColor3(xmlBuf, "FogColor", inst.FogColor)
            table.insert(xmlBuf, string.format("<float name=\"FogStart\">%s</float>", formatFloat(inst.FogStart)))
            table.insert(xmlBuf, string.format("<float name=\"FogEnd\">%s</float>", formatFloat(inst.FogEnd)))
            table.insert(xmlBuf, string.format("<float name=\"Brightness\">%s</float>", formatFloat(inst.Brightness)))
            table.insert(xmlBuf, string.format("<float name=\"ClockTime\">%s</float>", formatFloat(inst.ClockTime)))
            table.insert(xmlBuf, string.format("<float name=\"GeographicLatitude\">%s</float>", formatFloat(inst.GeographicLatitude)))
            table.insert(xmlBuf, string.format("<float name=\"ExposureCompensation\">%s</float>", formatFloat(inst.ExposureCompensation)))
            table.insert(xmlBuf, string.format("<bool name=\"GlobalShadows\">%s</bool>", tostring(inst.GlobalShadows)))
            table.insert(xmlBuf, string.format("<float name=\"EnvironmentDiffuseScale\">%s</float>", formatFloat(inst.EnvironmentDiffuseScale)))
            table.insert(xmlBuf, string.format("<float name=\"EnvironmentSpecularScale\">%s</float>", formatFloat(inst.EnvironmentSpecularScale)))
        elseif inst:IsA("Atmosphere") then
            table.insert(xmlBuf, string.format("<float name=\"Density\">%s</float>", formatFloat(inst.Density)))
            table.insert(xmlBuf, string.format("<float name=\"Offset\">%s</float>", formatFloat(inst.Offset)))
            serializeColor3(xmlBuf, "Color", inst.Color)
            serializeColor3(xmlBuf, "Decay", inst.Decay)
            table.insert(xmlBuf, string.format("<float name=\"Glare\">%s</float>", formatFloat(inst.Glare)))
            table.insert(xmlBuf, string.format("<float name=\"Haze\">%s</float>", formatFloat(inst.Haze)))
        elseif inst:IsA("Sky") then
            table.insert(xmlBuf, string.format('<Content name="SkyboxBk"><url>%s</url></Content>', escapeXml(inst.SkyboxBk)))
            table.insert(xmlBuf, string.format('<Content name="SkyboxDn"><url>%s</url></Content>', escapeXml(inst.SkyboxDn)))
            table.insert(xmlBuf, string.format('<Content name="SkyboxFt"><url>%s</url></Content>', escapeXml(inst.SkyboxFt)))
            table.insert(xmlBuf, string.format('<Content name="SkyboxLf"><url>%s</url></Content>', escapeXml(inst.SkyboxLf)))
            table.insert(xmlBuf, string.format('<Content name="SkyboxRt"><url>%s</url></Content>', escapeXml(inst.SkyboxRt)))
            table.insert(xmlBuf, string.format('<Content name="SkyboxUp"><url>%s</url></Content>', escapeXml(inst.SkyboxUp)))
            table.insert(xmlBuf, string.format("<bool name=\"CelestialBodiesShown\">%s</bool>", tostring(inst.CelestialBodiesShown)))
        elseif inst:IsA("BloomEffect") then
            table.insert(xmlBuf, string.format("<bool name=\"Enabled\">%s</bool>", tostring(inst.Enabled)))
            table.insert(xmlBuf, string.format("<float name=\"Intensity\">%s</float>", formatFloat(inst.Intensity)))
            table.insert(xmlBuf, string.format("<float name=\"Size\">%s</float>", formatFloat(inst.Size)))
            table.insert(xmlBuf, string.format("<float name=\"Threshold\">%s</float>", formatFloat(inst.Threshold)))
        elseif inst:IsA("SunRaysEffect") then
            table.insert(xmlBuf, string.format("<bool name=\"Enabled\">%s</bool>", tostring(inst.Enabled)))
            table.insert(xmlBuf, string.format("<float name=\"Intensity\">%s</float>", formatFloat(inst.Intensity)))
            table.insert(xmlBuf, string.format("<float name=\"Spread\">%s</float>", formatFloat(inst.Spread)))
        elseif inst:IsA("ColorCorrectionEffect") then
            table.insert(xmlBuf, string.format("<bool name=\"Enabled\">%s</bool>", tostring(inst.Enabled)))
            table.insert(xmlBuf, string.format("<float name=\"Brightness\">%s</float>", formatFloat(inst.Brightness)))
            table.insert(xmlBuf, string.format("<float name=\"Contrast\">%s</float>", formatFloat(inst.Contrast)))
            table.insert(xmlBuf, string.format("<float name=\"Saturation\">%s</float>", formatFloat(inst.Saturation)))
            serializeColor3(xmlBuf, "TintColor", inst.TintColor)
        elseif inst:IsA("BlurEffect") then
            table.insert(xmlBuf, string.format("<bool name=\"Enabled\">%s</bool>", tostring(inst.Enabled)))
            table.insert(xmlBuf, string.format("<float name=\"Size\">%s</float>", formatFloat(inst.Size)))
        elseif inst:IsA("ParticleEmitter") then
            table.insert(xmlBuf, string.format('<Content name="Texture"><url>%s</url></Content>', escapeXml(inst.Texture)))
            serializeColorSequence(xmlBuf, "Color", inst.Color)
            serializeNumberSequence(xmlBuf, "Size", inst.Size)
            serializeNumberSequence(xmlBuf, "Transparency", inst.Transparency)
            serializeNumberRange(xmlBuf, "Lifetime", inst.Lifetime)
            serializeNumberRange(xmlBuf, "Speed", inst.Speed)
            table.insert(xmlBuf, string.format("<float name=\"Rate\">%s</float>", formatFloat(inst.Rate)))
            table.insert(xmlBuf, string.format("<bool name=\"Enabled\">%s</bool>", tostring(inst.Enabled)))
        elseif inst:IsA("Beam") then
            table.insert(xmlBuf, string.format('<Content name="Texture"><url>%s</url></Content>', escapeXml(inst.Texture)))
            serializeColorSequence(xmlBuf, "Color", inst.Color)
            serializeNumberSequence(xmlBuf, "Transparency", inst.Transparency)
            table.insert(xmlBuf, string.format("<float name=\"Width0\">%s</float>", formatFloat(inst.Width0)))
            table.insert(xmlBuf, string.format("<float name=\"Width1\">%s</float>", formatFloat(inst.Width1)))
            serializeRef(xmlBuf, "Attachment0", inst.Attachment0, refMap)
            serializeRef(xmlBuf, "Attachment1", inst.Attachment1, refMap)
            table.insert(xmlBuf, string.format("<bool name=\"Enabled\">%s</bool>", tostring(inst.Enabled)))
        elseif inst:IsA("Trail") then
            table.insert(xmlBuf, string.format('<Content name="Texture"><url>%s</url></Content>', escapeXml(inst.Texture)))
            serializeColorSequence(xmlBuf, "Color", inst.Color)
            serializeNumberSequence(xmlBuf, "Transparency", inst.Transparency)
            table.insert(xmlBuf, string.format("<float name=\"Lifetime\">%s</float>", formatFloat(inst.Lifetime)))
            serializeRef(xmlBuf, "Attachment0", inst.Attachment0, refMap)
            serializeRef(xmlBuf, "Attachment1", inst.Attachment1, refMap)
            table.insert(xmlBuf, string.format("<bool name=\"Enabled\">%s</bool>", tostring(inst.Enabled)))
        elseif inst:IsA("Highlight") then
            table.insert(xmlBuf, string.format("<bool name=\"Enabled\">%s</bool>", tostring(inst.Enabled)))
            serializeColor3(xmlBuf, "FillColor", inst.FillColor)
            table.insert(xmlBuf, string.format("<float name=\"FillTransparency\">%s</float>", formatFloat(inst.FillTransparency)))
            serializeColor3(xmlBuf, "OutlineColor", inst.OutlineColor)
            table.insert(xmlBuf, string.format("<float name=\"OutlineTransparency\">%s</float>", formatFloat(inst.OutlineTransparency)))
        elseif inst:IsA("Attachment") then
            serializeCFrame(xmlBuf, "CFrame", inst.CFrame)
        elseif inst:IsA("WeldConstraint") then
            serializeRef(xmlBuf, "Part0", inst.Part0, refMap)
            serializeRef(xmlBuf, "Part1", inst.Part1, refMap)
            table.insert(xmlBuf, string.format("<bool name=\"Enabled\">%s</bool>", tostring(inst.Enabled)))
        elseif inst:IsA("JointInstance") then
            serializeRef(xmlBuf, "Part0", inst.Part0, refMap)
            serializeRef(xmlBuf, "Part1", inst.Part1, refMap)
            serializeCFrame(xmlBuf, "C0", inst.C0)
            serializeCFrame(xmlBuf, "C1", inst.C1)
        elseif inst:IsA("Constraint") then
            serializeRef(xmlBuf, "Attachment0", inst.Attachment0, refMap)
            serializeRef(xmlBuf, "Attachment1", inst.Attachment1, refMap)
            table.insert(xmlBuf, string.format("<bool name=\"Enabled\">%s</bool>", tostring(inst.Enabled)))
            table.insert(xmlBuf, string.format("<bool name=\"Visible\">%s</bool>", tostring(inst.Visible)))
        elseif inst:IsA("ProximityPrompt") then
            table.insert(xmlBuf, string.format('<string name="ActionText">%s</string>', escapeXml(inst.ActionText)))
            table.insert(xmlBuf, string.format('<string name="ObjectText">%s</string>', escapeXml(inst.ObjectText)))
            table.insert(xmlBuf, string.format("<float name=\"HoldDuration\">%s</float>", formatFloat(inst.HoldDuration)))
            table.insert(xmlBuf, string.format("<float name=\"MaxActivationDistance\">%s</float>", formatFloat(inst.MaxActivationDistance)))
            table.insert(xmlBuf, string.format("<bool name=\"Enabled\">%s</bool>", tostring(inst.Enabled)))
        elseif inst:IsA("ClickDetector") then
            table.insert(xmlBuf, string.format("<float name=\"MaxActivationDistance\">%s</float>", formatFloat(inst.MaxActivationDistance)))
            table.insert(xmlBuf, string.format('<Content name="CursorIcon"><url>%s</url></Content>', escapeXml(inst.CursorIcon)))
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
            pcall(function()
                table.insert(xmlBuf, string.format("<token name=\"ZIndexBehavior\">%d</token>", inst.ZIndexBehavior.Value))
            end)
        elseif inst:IsA("BillboardGui") then
            table.insert(xmlBuf, string.format("<bool name=\"Enabled\">%s</bool>", tostring(inst.Enabled)))
            serializeUDim2(xmlBuf, "Size", inst.Size)
            serializeVector3(xmlBuf, "StudsOffset", inst.StudsOffset)
            table.insert(xmlBuf, string.format("<float name=\"MaxDistance\">%s</float>", formatFloat(inst.MaxDistance)))
            table.insert(xmlBuf, string.format("<bool name=\"AlwaysOnTop\">%s</bool>", tostring(inst.AlwaysOnTop)))
        elseif inst:IsA("SurfaceGui") then
            table.insert(xmlBuf, string.format("<bool name=\"Enabled\">%s</bool>", tostring(inst.Enabled)))
            table.insert(xmlBuf, string.format("<token name=\"Face\">%d</token>", inst.Face.Value))
            serializeVector2(xmlBuf, "CanvasSize", inst.CanvasSize)
        elseif inst:IsA("GuiObject") then
            serializeUDim2(xmlBuf, "Position", inst.Position)
            serializeUDim2(xmlBuf, "Size", inst.Size)
            serializeVector2(xmlBuf, "AnchorPoint", inst.AnchorPoint)
            serializeColor3(xmlBuf, "BackgroundColor3", inst.BackgroundColor3)
            table.insert(xmlBuf, string.format("<float name=\"BackgroundTransparency\">%s</float>", formatFloat(inst.BackgroundTransparency)))
            serializeColor3(xmlBuf, "BorderColor3", inst.BorderColor3)
            table.insert(xmlBuf, string.format("<int name=\"BorderSizePixel\">%d</int>", inst.BorderSizePixel))
            table.insert(xmlBuf, string.format("<bool name=\"Visible\">%s</bool>", tostring(inst.Visible)))
            table.insert(xmlBuf, string.format("<int name=\"ZIndex\">%d</int>", inst.ZIndex))
            table.insert(xmlBuf, string.format("<int name=\"LayoutOrder\">%d</int>", inst.LayoutOrder))
            table.insert(xmlBuf, string.format("<bool name=\"ClipsDescendants\">%s</bool>", tostring(inst.ClipsDescendants)))
            if inst:IsA("TextLabel") or inst:IsA("TextButton") or inst:IsA("TextBox") then
                table.insert(xmlBuf, string.format('<string name="Text">%s</string>', escapeXml(inst.Text)))
                serializeColor3(xmlBuf, "TextColor3", inst.TextColor3)
                table.insert(xmlBuf, string.format("<float name=\"TextSize\">%s</float>", formatFloat(inst.TextSize)))
                table.insert(xmlBuf, string.format("<bool name=\"TextScaled\">%s</bool>", tostring(inst.TextScaled)))
                table.insert(xmlBuf, string.format("<bool name=\"TextWrapped\">%s</bool>", tostring(inst.TextWrapped)))
                pcall(function()
                    table.insert(xmlBuf, string.format("<bool name=\"RichText\">%s</bool>", tostring((inst :: any).RichText)))
                end)
                table.insert(xmlBuf, string.format("<token name=\"TextXAlignment\">%d</token>", inst.TextXAlignment.Value))
                table.insert(xmlBuf, string.format("<token name=\"TextYAlignment\">%d</token>", inst.TextYAlignment.Value))
                pcall(function()
                    serializeColor3(xmlBuf, "TextStrokeColor3", (inst :: any).TextStrokeColor3)
                    table.insert(xmlBuf, string.format("<float name=\"TextStrokeTransparency\">%s</float>", formatFloat((inst :: any).TextStrokeTransparency)))
                end)
                -- [Fixes Bug #3] Preserve Font & FontFace in Studio .rbxlx
                pcall(function()
                    table.insert(xmlBuf, string.format("<token name=\"Font\">%d</token>", inst.Font.Value))
                end)
                pcall(function()
                    local ff = (inst :: any).FontFace
                    if ff and type(ff.Family) == "string" then
                        table.insert(xmlBuf, string.format(
                            '<Font name="FontFace"><Family><url>%s</url></Family><Weight>%d</Weight><Style>%s</Style></Font>',
                            escapeXml(ff.Family),
                            ff.Weight.Value,
                            tostring(ff.Style.Name)
                        ))
                    end
                end)
            elseif inst:IsA("ImageLabel") or inst:IsA("ImageButton") then
                table.insert(xmlBuf, string.format('<Content name="Image"><url>%s</url></Content>', escapeXml(inst.Image)))
                serializeColor3(xmlBuf, "ImageColor3", inst.ImageColor3)
                table.insert(xmlBuf, string.format("<float name=\"ImageTransparency\">%s</float>", formatFloat(inst.ImageTransparency)))
                table.insert(xmlBuf, string.format("<token name=\"ScaleType\">%d</token>", inst.ScaleType.Value))
                pcall(function()
                    local sc = (inst :: any).SliceCenter
                    if typeof(sc) == "Rect" then
                        table.insert(xmlBuf, string.format(
                            '<Rect2D name="SliceCenter"><min><X>%s</X><Y>%s</Y></min><max><X>%s</X><Y>%s</Y></max></Rect2D>',
                            formatFloat(sc.Min.X), formatFloat(sc.Min.Y), formatFloat(sc.Max.X), formatFloat(sc.Max.Y)
                        ))
                    end
                    table.insert(xmlBuf, string.format("<float name=\"SliceScale\">%s</float>", formatFloat((inst :: any).SliceScale)))
                end)
            elseif inst:IsA("ScrollingFrame") then
                serializeUDim2(xmlBuf, "CanvasSize", inst.CanvasSize)
                table.insert(xmlBuf, string.format("<int name=\"ScrollBarThickness\">%d</int>", inst.ScrollBarThickness))
                table.insert(xmlBuf, string.format("<token name=\"AutomaticCanvasSize\">%d</token>", inst.AutomaticCanvasSize.Value))
            end
            if inst:IsA("GuiButton") then
                pcall(function()
                    table.insert(xmlBuf, string.format("<bool name=\"AutoButtonColor\">%s</bool>", tostring(inst.AutoButtonColor)))
                end)
            end
        elseif inst:IsA("UICorner") then
            serializeUDim(xmlBuf, "CornerRadius", inst.CornerRadius)
        elseif inst:IsA("UIStroke") then
            serializeColor3(xmlBuf, "Color", inst.Color)
            table.insert(xmlBuf, string.format("<float name=\"Thickness\">%s</float>", formatFloat(inst.Thickness)))
            table.insert(xmlBuf, string.format("<float name=\"Transparency\">%s</float>", formatFloat(inst.Transparency)))
        elseif inst:IsA("UIGradient") then
            serializeColorSequence(xmlBuf, "Color", inst.Color)
            serializeNumberSequence(xmlBuf, "Transparency", inst.Transparency)
            table.insert(xmlBuf, string.format("<float name=\"Rotation\">%s</float>", formatFloat(inst.Rotation)))
        elseif inst:IsA("UIPadding") then
            serializeUDim(xmlBuf, "PaddingTop", inst.PaddingTop)
            serializeUDim(xmlBuf, "PaddingBottom", inst.PaddingBottom)
            serializeUDim(xmlBuf, "PaddingLeft", inst.PaddingLeft)
            serializeUDim(xmlBuf, "PaddingRight", inst.PaddingRight)
        elseif inst:IsA("UIListLayout") then
            serializeUDim(xmlBuf, "Padding", inst.Padding)
            table.insert(xmlBuf, string.format("<token name=\"FillDirection\">%d</token>", inst.FillDirection.Value))
            table.insert(xmlBuf, string.format("<token name=\"SortOrder\">%d</token>", inst.SortOrder.Value))
            table.insert(xmlBuf, string.format("<token name=\"HorizontalAlignment\">%d</token>", inst.HorizontalAlignment.Value))
            table.insert(xmlBuf, string.format("<token name=\"VerticalAlignment\">%d</token>", inst.VerticalAlignment.Value))
        elseif inst:IsA("UIGridLayout") then
            serializeUDim2(xmlBuf, "CellPadding", inst.CellPadding)
            serializeUDim2(xmlBuf, "CellSize", inst.CellSize)
            table.insert(xmlBuf, string.format("<token name=\"SortOrder\">%d</token>", inst.SortOrder.Value))
        elseif inst:IsA("UIAspectRatioConstraint") then
            table.insert(xmlBuf, string.format("<float name=\"AspectRatio\">%s</float>", formatFloat(inst.AspectRatio)))
        elseif inst:IsA("UIScale") then
            table.insert(xmlBuf, string.format("<float name=\"Scale\">%s</float>", formatFloat(inst.Scale)))
        elseif inst:IsA("ValueBase") then
            if inst:IsA("StringValue") then
                table.insert(xmlBuf, string.format('<string name="Value">%s</string>', escapeXml(inst.Value)))
            elseif inst:IsA("IntValue") then
                table.insert(xmlBuf, string.format("<int64 name=\"Value\">%d</int64>", inst.Value))
            elseif inst:IsA("NumberValue") then
                table.insert(xmlBuf, string.format("<double name=\"Value\">%s</double>", formatFloat(inst.Value)))
            elseif inst:IsA("BoolValue") then
                table.insert(xmlBuf, string.format("<bool name=\"Value\">%s</bool>", tostring(inst.Value)))
            elseif inst:IsA("Color3Value") then
                serializeColor3(xmlBuf, "Value", inst.Value)
            elseif inst:IsA("Vector3Value") then
                serializeVector3(xmlBuf, "Value", inst.Value)
            elseif inst:IsA("CFrameValue") then
                serializeCFrame(xmlBuf, "Value", inst.Value)
            elseif inst:IsA("ObjectValue") then
                serializeRef(xmlBuf, "Value", inst.Value, refMap)
            end
        elseif inst:IsA("Team") then
            table.insert(xmlBuf, string.format("<int name=\"TeamColor\">%d</int>", inst.TeamColor.Number))
            table.insert(xmlBuf, string.format("<bool name=\"AutoAssignable\">%s</bool>", tostring(inst.AutoAssignable)))
        elseif inst:IsA("LuaSourceContainer") and Config.ExtractScripts then
            local entry = scriptLookup[inst]
            local srcCode: string
            local unlockMethod: string
            if entry then
                srcCode, _, unlockMethod = AICore.OpenScript(entry)
            else
                local tempEntry: ScriptEntry = {
                    Id = 0,
                    Instance = inst :: LuaSourceContainer,
                    VirtualKey = nil,
                    Name = inst.Name,
                    ClassName = inst.ClassName,
                    FullPath = formatInstancePath(inst),
                    OriginCategory = "Inline",
                    IsNilParented = false,
                    IsVirtualOrphan = false,
                }
                srcCode, _, unlockMethod = AICore.OpenScript(tempEntry)
            end
            if Config.DisableReconstructedScripts and inst:IsA("LocalScript") then
                local isReconstructed = (unlockMethod ~= "Direct Source Property" and unlockMethod ~= "APEX AI + Native Decompiler")
                    or srcCode:find("BimSakSin AI Core", 1, true) ~= nil
                if isReconstructed then
                    table.insert(xmlBuf, '<bool name="Disabled">true</bool>')
                end
            end
            table.insert(xmlBuf, string.format('<ProtectedString name="Source">%s</ProtectedString>', wrapCData(srcCode)))
        end
    end)
end

exportSingleServiceRBXLX = function(serviceName: string)
    if State.IsRunning or State.IsScanningScripts then
        appendLog("Tunggu proses aktif selesai sebelum Split Export.")
        showToast("Tunggu proses aktif selesai!", true)
        return
    end
    local svc = safeGetService(serviceName)
    if not svc then
        appendLog("Service tidak ditemukan: " .. serviceName)
        showToast("Service tidak ditemukan!", true)
        return
    end
    State.IsRunning = true
    State.CancelRequested = false
    task.spawn(function()
        local okRun, runErr = xpcall(function()
            ensureFolders()
            local pId, pName = getPlaceInfo()
            local outPath = string.format("%s/%s_%d_%s_Split_%s.rbxlx", DUMP_FOLDER, pName, pId, tostring(os.date("%Y%m%d_%H%M%S")), serviceName)
            appendLog(string.format("Memulai Split Export untuk '%s'...", serviceName))
            updateDashboard(0.1, "Split Export: Mengindeks " .. serviceName .. "...")

            local refMap = {} :: {[Instance]: string}
            local refCounter = 0
            local scriptLookup = {} :: {[Instance]: ScriptEntry}
            for _, entry in ipairs(State.ScriptCatalog) do
                if entry.Instance then
                    scriptLookup[entry.Instance] = entry
                end
            end

            local lastYield = os.clock()
            local function indexRefs(root: Instance)
                local stack: {Instance} = { root }
                while #stack > 0 do
                    if State.CancelRequested then return end
                    local curr = table.remove(stack) :: Instance
                    refCounter += 1
                    refMap[curr] = string.format("RBX%08d", refCounter)
                    local okC, ch = pcall(function() return curr:GetChildren() end)
                    if okC and type(ch) == "table" then
                        for i = #ch, 1, -1 do
                            local c = ch[i]
                            if typeof(c) == "Instance"
                                and SUPPORTED_CLASSES[c.ClassName]
                                and c ~= ScreenGui
                                and not c.Name:find("BimSakSin", 1, true)
                                and Players:GetPlayerFromCharacter(c) == nil
                            then
                                table.insert(stack, c)
                            end
                        end
                    end
                    if os.clock() - lastYield > HubExt.GetBudgetSeconds() then
                        task.wait()
                        lastYield = os.clock()
                    end
                end
            end
            indexRefs(svc)

            local xml = {
                '<?xml version="1.0" encoding="utf-8"?>',
                '<roblox xmlns:xmime="http://www.w3.org/2005/05/xmlmime" xmlns:xsi="http://www.w3.org/2001/XMLSchema-instance" xsi:noNamespaceSchemaLocation="http://www.roblox.com/roblox.xsd" version="4">',
                "<External>null</External>",
                "<External>nil</External>",
            }
            local totalEst = math.max(refCounter, 1)
            local scanned = 0
            local function serNode(inst: Instance)
                if State.CancelRequested then return end
                local exportClass = inst.ClassName
                if Config.ConvertCSGUnionFallback and (exportClass == "UnionOperation" or exportClass == "NegateOperation") then
                    exportClass = "Part"
                end
                if not SUPPORTED_CLASSES[exportClass] then return end
                local rid = refMap[inst]
                if not rid then
                    refCounter += 1
                    rid = string.format("RBX%08d", refCounter)
                    refMap[inst] = rid
                end
                scanned += 1
                if scanned % 150 == 0 then
                    updateDashboard(0.15 + (scanned / totalEst) * 0.78, "Split Export " .. serviceName .. ": " .. inst.Name)
                end
                table.insert(xml, string.format('<Item class="%s" referent="%s"><Properties>', exportClass, rid))
                serializeSingleInstanceProperties(xml, inst, refMap, scriptLookup)
                table.insert(xml, "</Properties>")
                local okC, ch = pcall(function() return inst:GetChildren() end)
                if okC and type(ch) == "table" then
                    for _, c in ipairs(ch) do
                        if typeof(c) == "Instance"
                            and c ~= ScreenGui
                            and not c.Name:find("BimSakSin", 1, true)
                            and Players:GetPlayerFromCharacter(c) == nil
                        then
                            serNode(c)
                        end
                    end
                end
                table.insert(xml, "</Item>")
                if os.clock() - lastYield > HubExt.GetBudgetSeconds() then
                    task.wait()
                    lastYield = os.clock()
                end
            end
            serNode(svc)
            table.insert(xml, "</roblox>")

            if State.CancelRequested then
                updateDashboard(0, "Split Export dibatalkan")
                appendLog("Split Export " .. serviceName .. " dibatalkan.")
                return
            end

            if Env.writefile then
                local content = table.concat(xml, "\n")
                local okW, errW = pcall(Env.writefile, outPath, content)
                if okW then
                    State.LastSavedFile = outPath
                    updateDashboard(1, "Split Export selesai: " .. serviceName)
                    appendLog(string.format("SUKSES Split Export %s (%.2f MB) -> %s", serviceName, #content / 1048576, outPath))
                    showToast("Split Export " .. serviceName .. " selesai!", false)
                else
                    appendLog("ERROR Split Export " .. serviceName .. ": " .. tostring(errW))
                    showToast("Gagal Split Export " .. serviceName, true)
                end
            else
                appendLog("WARNING: Executor tidak mendukung writefile().")
                showToast("writefile() tidak tersedia!", true)
            end
        end, function(err)
            return debug.traceback(tostring(err), 2)
        end)
        if not okRun then
            local msg = "Split Export error (" .. serviceName .. "): " .. tostring(runErr):sub(1, 200)
            table.insert(State.RuntimeErrors, msg)
            appendLog(msg)
            showToast("Split Export gagal! Cek Tab Log.", true)
        end
        State.IsRunning = false
    end)
end

local function executeFullStudioRemoteCopy()
    if State.IsRunning or State.IsScanningScripts then
        appendLog("Proses penyalinan/pemindaian sedang berjalan!")
        return
    end

    State.IsRunning = true
    State.CancelRequested = false
    State.TotalScanned = 0
    State.TotalParts = 0
    State.TotalModels = 0
    State.TotalScripts = 0
    State.TotalBytes = 0
    State.ClippedOutParts = 0
    State.TerrainGreedyPartsCount = 0
    State.CSGSplitCount = 0
    State.HarvestedAssetsCount = 0
    State.AutoWiredCount = 0
    State.AppendFailCount = 0
    table.clear(State.RuntimeErrors)
    StartBtn.Text = "⏳ MENYALIN & MEMBONGKAR..."

    if Config.EnableCloneShield then
        HubExt.EnableCloneShield()
    end

    task.spawn(function()
        local okRun, runErr = xpcall(function()
        ensureFolders()
        local pId, pName = getPlaceInfo()
        local timestamp = tostring(os.date("%Y%m%d_%H%M%S"))
        local baseFileName = string.format("%s_%d_%s_StudioFull", pName, pId, timestamp)
        local rbxlxPath = string.format("%s/%s.rbxlx", DUMP_FOLDER, baseFileName)

        appendLog(string.format("Memulai Full Studio Remote-Copy APEX v9.0 untuk '%s'...", pName))
        updateDashboard(0.02, "Menginisialisasi Studio Engine...")

        if Config.PreferNativeSaveInstance and Env.saveinstance then
            appendLog("Mode Native saveinstance() aktif, memanggil serializer native...")
            pcall(Env.saveinstance, {
                FilePath = DUMP_FOLDER .. "/" .. baseFileName,
                Decompile = true,
                NilInstances = true,
                RemovePlayerCharacters = true,
                IsolateStarterPlayer = true,
            })
        end

        if Config.AutoChunkSweep and Config.IncludeWorkspace and not Config.UseAreaClipper then
            appendLog("Menjalankan Autonomous Chunk-Sweeper (StreamingEnabled Conqueror)...")
            local swept = HubExt.RunAutonomousChunkSweep(function(pct, msg)
                updateDashboard(0.02 + pct * 0.14, msg)
            end)
            appendLog(string.format("Chunk-Sweeper selesai: %d zona grid berhasil dimuat penuh.", swept))
        end

        if Config.CaptureLiveAnimations then
            local anims = HubExt.CaptureLiveAnimations()
            if #anims > 0 then
                appendLog(string.format("VFXAndRigCloner: %d track animasi NPC/Rig aktif berhasil direkam!", #anims))
            end
        end

        updateDashboard(0.16, "Menjalankan 7-Pass Whole-Map & VM Script Breacher...")
        local catalog = scanAllScriptsInMap(function(pct, status)
            updateDashboard(0.16 + pct * 0.16, status)
        end)
        State.TotalScripts = #catalog
        renderScriptCatalog()
        appendLog(string.format("7-Pass Breacher mengindeks %d script (Services + Nil + Orphaned VM + GC).", #catalog))

        local scriptLookup = {} :: {[Instance]: ScriptEntry}
        for _, entry in ipairs(catalog) do
            if entry.Instance then
                scriptLookup[entry.Instance] = entry
            end
        end

        if Config.ExtractScripts and #catalog > 0 then
            for i, entry in ipairs(catalog) do
                if State.CancelRequested then break end
                AICore.OpenScript(entry)
                if i % 5 == 0 or i == #catalog then
                    updateDashboard(0.32 + (i / #catalog) * 0.16, string.format("APEX AI Membobol Script (%d/%d): %s", i, #catalog, entry.Name))
                    task.wait()
                end
            end
            renderScriptCatalog()
        end

        if Config.MapRemoteFlows then
            local flowReport, remCount = HubExt.BuildRemoteFlowMap(catalog)
            if Env.writefile then
                pcall(Env.writefile, string.format("%s/%s_RemoteFlowMap.txt", DUMP_FOLDER, baseFileName), flowReport)
            end
            appendLog(string.format("Remote Flow Mapper memetakan %d RemoteEvent/Function.", remCount))
        end

        if Config.HarvestAssetManifest then
            local manifestJson, assetTotal = HubExt.HarvestMapAssets(pName, pId)
            if Env.writefile then
                pcall(Env.writefile, string.format("%s/%s_ASSET_MANIFEST.json", DUMP_FOLDER, baseFileName), manifestJson)
            end
            appendLog(string.format("Asset ID Harvester: %d Mesh/Texture/Sound/Anim ID diekspor ke JSON.", assetTotal))
        end

        local servicesToClone: { {svc: Instance, className: string} } = {}
        local function addServiceTarget(svcName: string, enabled: boolean)
            if not enabled then return end
            local svc = safeGetService(svcName)
            if svc then
                table.insert(servicesToClone, { svc = svc, className = svc.ClassName })
            end
        end

        addServiceTarget("Workspace", Config.IncludeWorkspace)
        addServiceTarget("Lighting", Config.IncludeLighting)
        addServiceTarget("ReplicatedFirst", Config.IncludeReplicatedFirst)
        addServiceTarget("ReplicatedStorage", Config.IncludeReplicatedStorage)
        addServiceTarget("StarterGui", Config.IncludeStarterGui)
        addServiceTarget("StarterPack", Config.IncludeStarterPack)
        addServiceTarget("StarterPlayer", Config.IncludeStarterPlayer)
        addServiceTarget("SoundService", Config.IncludeSoundAndTeams)
        addServiceTarget("Teams", Config.IncludeSoundAndTeams)

        updateDashboard(0.50, "Pass 1/2: Memetakan Referent ID (PrimaryPart, Welds, Attachments)...")
        local refMap = {} :: {[Instance]: string}
        local refCounter = 0
        local lastYield = os.clock()

        local function registerReferents(root: Instance)
            local stack: {Instance} = { root }
            while #stack > 0 do
                if State.CancelRequested then return end
                local curr = table.remove(stack) :: Instance
                refCounter += 1
                refMap[curr] = string.format("RBX%08d", refCounter)

                local ok, children = pcall(function()
                    return curr:GetChildren()
                end)
                if ok and type(children) == "table" then
                    for i = #children, 1, -1 do
                        local child = children[i]
                        if typeof(child) == "Instance"
                            and SUPPORTED_CLASSES[child.ClassName]
                            and child ~= ScreenGui
                            and not child.Name:find("BimSakSin", 1, true)
                            and Players:GetPlayerFromCharacter(child) == nil
                        then
                            table.insert(stack, child)
                        end
                    end
                end

                if os.clock() - lastYield > HubExt.GetBudgetSeconds() then
                    task.wait()
                    lastYield = os.clock()
                end
            end
        end

        for _, target in ipairs(servicesToClone) do
            registerReferents(target.svc)
        end

        local totalEstimated = math.max(refCounter, 1)
        updateDashboard(0.56, string.format("Pass 2/2: Serializing %d Instances ke Studio .RBXLX...", totalEstimated))

        local xml = {
            '<?xml version="1.0" encoding="utf-8"?>',
            '<roblox xmlns:xmime="http://www.w3.org/2005/05/xmlmime" xmlns:xsi="http://www.w3.org/2001/XMLSchema-instance" xsi:noNamespaceSchemaLocation="http://www.roblox.com/roblox.xsd" version="4">',
            "<External>null</External>",
            "<External>nil</External>",
        }

        local canStreamToDisk = (Config.UseDiskStreamFlush == true and Env.writefile ~= nil and Env.appendfile ~= nil)
        local streamInitialized = false
        local function writeChunkWithRetry(path: string, data: string, isAppend: boolean): (boolean, any)
            local writer = isAppend and Env.appendfile or Env.writefile
            if not writer then
                return false, "Writer function nil"
            end
            local lastErr: any = nil
            for attempt = 1, 3 do
                local ok, err = pcall(writer, path, data)
                if ok then
                    return true, nil
                end
                lastErr = err
                task.wait(0.05 * attempt)
            end
            return false, lastErr
        end

        local function flushXmlChunk(forceFinal: boolean?)
            if not canStreamToDisk then
                return
            end
            if not forceFinal and #xml < 2400 then
                return
            end
            local chunkStr = table.concat(xml, "\n") .. "\n"
            table.clear(xml)
            local okW, errW = writeChunkWithRetry(rbxlxPath, chunkStr, streamInitialized)
            if okW then
                streamInitialized = true
                State.TotalBytes += #chunkStr
            else
                State.AppendFailCount += 1
                local errMsg = string.format("Disk stream chunk gagal (#%d): %s", State.AppendFailCount, tostring(errW))
                table.insert(State.RuntimeErrors, errMsg)
                appendLog("ERROR " .. errMsg)
                showToast("Gagal menulis chunk .rbxlx! Cek Tab Log.", true)
            end
        end

        local function serializeNode(inst: Instance, isRootService: boolean)
            if State.CancelRequested then return end

            if not isRootService and not HubExt.IsInstanceWithinClip(inst) then
                return
            end

            -- [NEW FEATURE #2] Raycast CSG Union Doorway / Arch Splitter
            if not isRootService and (inst:IsA("UnionOperation") or inst:IsA("NegateOperation")) then
                local wasSplit, nextRef = HubExt.TrySerializeHollowCSGUnion(xml, inst, refCounter, refMap)
                refCounter = nextRef
                if wasSplit then
                    State.TotalScanned += 1
                    flushXmlChunk(false)
                    return
                end
            end

            local exportClass = inst.ClassName
            if Config.ConvertCSGUnionFallback and (exportClass == "UnionOperation" or exportClass == "NegateOperation") then
                exportClass = "Part"
            end
            if not SUPPORTED_CLASSES[exportClass] then
                return
            end

            local refId = refMap[inst]
            if not refId then
                refCounter += 1
                refId = string.format("RBX%08d", refCounter)
                refMap[inst] = refId
            end

            State.TotalScanned += 1
            if State.TotalScanned % 160 == 0 then
                updateDashboard(0.56 + (State.TotalScanned / totalEstimated) * 0.34, "Menyalin: " .. inst.Name)
            end

            table.insert(xml, string.format('<Item class="%s" referent="%s">', exportClass, refId))
            table.insert(xml, "<Properties>")
            serializeSingleInstanceProperties(xml, inst, refMap, scriptLookup)
            table.insert(xml, "</Properties>")

            if isRootService and inst.ClassName == "Workspace" and Config.IncludeTerrain and Config.ConvertTerrainGreedyMesh then
                appendLog("Mengonversi Terrain Voxel ke 3D GreedyMesh Parts...")
                local nextRef, greedyCount = HubExt.SerializeTerrainGreedyMesh(xml, refCounter, function(pct, msg)
                    updateDashboard(0.56 + pct * 0.12, msg)
                end)
                refCounter = nextRef
                if greedyCount > 0 then
                    appendLog(string.format("Terrain GreedyMesh selesai: %d Part 3D akurat dibuat.", greedyCount))
                end
            end

            local ok, children = pcall(function()
                return inst:GetChildren()
            end)
            if ok and type(children) == "table" then
                for _, child in ipairs(children) do
                    if typeof(child) == "Instance"
                        and child ~= ScreenGui
                        and not child.Name:find("BimSakSin", 1, true)
                        and Players:GetPlayerFromCharacter(child) == nil
                    then
                        serializeNode(child, false)
                    end
                end
            end

            table.insert(xml, "</Item>")
            flushXmlChunk(false)

            if os.clock() - lastYield > HubExt.GetBudgetSeconds() then
                task.wait()
                lastYield = os.clock()
            end
        end

        for _, target in ipairs(servicesToClone) do
            serializeNode(target.svc, true)
        end

        -- Inject ServerStorage Vault for Nil-Parented, Orphaned VM & Reconstructed Server Scripts
        if Config.IncludePlayerAndNilScripts and Config.ExtractScripts then
            refCounter += 1
            table.insert(xml, string.format('<Item class="ServerStorage" referent="RBX%08d">', refCounter))
            table.insert(xml, '<Properties><string name="Name">ServerStorage</string></Properties>')

            refCounter += 1
            table.insert(xml, string.format('<Item class="Folder" referent="RBX%08d">', refCounter))
            table.insert(xml, '<Properties><string name="Name">BimSakSin_RecoveredScripts_Organized</string></Properties>')

            local categoryGroups: {[string]: {ScriptEntry}} = {}
            for _, entry in ipairs(catalog) do
                if entry.IsNilParented or entry.IsVirtualOrphan or entry.OriginCategory == "VM_Active" or entry.OriginCategory == "GC_Recovered" then
                    local grpName = sanitizeFileName(entry.OriginCategory)
                    if not categoryGroups[grpName] then
                        categoryGroups[grpName] = {}
                    end
                    table.insert(categoryGroups[grpName], entry)
                end
            end

            for grpName, entries in pairs(categoryGroups) do
                refCounter += 1
                table.insert(xml, string.format('<Item class="Folder" referent="RBX%08d">', refCounter))
                table.insert(xml, string.format('<Properties><string name="Name">%s</string></Properties>', escapeXml(grpName)))

                for _, entry in ipairs(entries) do
                    refCounter += 1
                    local srcCode = AICore.OpenScript(entry)
                    local sClass = (entry.ClassName == "Script" or entry.ClassName == "LocalScript" or entry.ClassName == "ModuleScript")
                        and entry.ClassName or "LocalScript"
                    table.insert(xml, string.format('<Item class="%s" referent="RBX%08d">', sClass, refCounter))
                    table.insert(xml, "<Properties>")
                    table.insert(xml, string.format('<string name="Name">%s</string>', escapeXml(entry.Name)))
                    table.insert(xml, string.format('<ProtectedString name="Source">%s</ProtectedString>', wrapCData(srcCode)))
                    table.insert(xml, "</Properties></Item>")
                end

                table.insert(xml, "</Item>")
            end

            if Config.InjectPostImportFixer then
                refCounter += 1
                local fixerSrc = HubExt.GeneratePostImportFixerSource(pName, pId)
                table.insert(xml, string.format('<Item class="ModuleScript" referent="RBX%08d">', refCounter))
                table.insert(xml, "<Properties>")
                table.insert(xml, '<string name="Name">BimSakSin_PostImportAutoFixer</string>')
                table.insert(xml, string.format('<ProtectedString name="Source">%s</ProtectedString>', wrapCData(fixerSrc)))
                table.insert(xml, "</Properties></Item>")
            end

            table.insert(xml, "</Item></Item>")
        end

        -- Inject ServerScriptService for Synthesized Remote Handlers, Live Animations & Auto-Wired Gameplay
        if Config.SynthesizeServerScripts or Config.AutoWireGameplayPatterns or #State.CapturedAnimations > 0 then
            refCounter += 1
            table.insert(xml, string.format('<Item class="ServerScriptService" referent="RBX%08d">', refCounter))
            table.insert(xml, '<Properties><string name="Name">ServerScriptService</string></Properties>')

            if Config.SynthesizeServerScripts then
                refCounter += 1
                local synthSrc = HubExt.GenerateSynthesizedServerSource(pName, pId)
                table.insert(xml, string.format('<Item class="Script" referent="RBX%08d">', refCounter))
                table.insert(xml, "<Properties>")
                table.insert(xml, '<string name="Name">BimSakSin_SynthesizedRemoteServer</string>')
                table.insert(xml, '<bool name="Disabled">false</bool>')
                table.insert(xml, string.format('<ProtectedString name="Source">%s</ProtectedString>', wrapCData(synthSrc)))
                table.insert(xml, "</Properties></Item>")
            end

            if #State.CapturedAnimations > 0 then
                refCounter += 1
                local animPlayerSrc = HubExt.GenerateLiveAnimationPlayerSource(pName, pId)
                table.insert(xml, string.format('<Item class="Script" referent="RBX%08d">', refCounter))
                table.insert(xml, "<Properties>")
                table.insert(xml, '<string name="Name">BimSakSin_LiveNPCAnimationPlayer</string>')
                table.insert(xml, '<bool name="Disabled">false</bool>')
                table.insert(xml, string.format('<ProtectedString name="Source">%s</ProtectedString>', wrapCData(animPlayerSrc)))
                table.insert(xml, "</Properties></Item>")
            end

            if Config.AutoWireGameplayPatterns then
                local wiredSrc, wiredCount = HubExt.GenerateAutoWiredGameplaySource(pName, pId)
                if wiredCount > 0 then
                    refCounter += 1
                    table.insert(xml, string.format('<Item class="Script" referent="RBX%08d">', refCounter))
                    table.insert(xml, "<Properties>")
                    table.insert(xml, '<string name="Name">BimSakSin_AutoWiredGameplayEngine</string>')
                    table.insert(xml, '<bool name="Disabled">false</bool>')
                    table.insert(xml, string.format('<ProtectedString name="Source">%s</ProtectedString>', wrapCData(wiredSrc)))
                    table.insert(xml, "</Properties></Item>")
                    appendLog(string.format("Auto-Wiring Gameplay: %d elemen (Obby/Door/Tycoon/KillBrick) otomatis dihidupkan!", wiredCount))
                end
            end

            table.insert(xml, "</Item>")
        end

        table.insert(xml, "</roblox>")

        if State.CancelRequested then
            updateDashboard(0, "Dibatalkan oleh pengguna")
            appendLog("Proses penyalinan dihentikan oleh pengguna.")
            State.IsRunning = false
            StartBtn.Text = "👑 COPY FULL MAP + BONGKAR SEMUA SCRIPT (.RBXLX)"
            return
        end

        updateDashboard(0.94, "Menulis File Roblox Studio (.rbxlx) & Bundle Script...")
        local finalBytes = 0
        if canStreamToDisk then
            flushXmlChunk(true)
            finalBytes = State.TotalBytes
        else
            local finalXml = table.concat(xml, "\n")
            finalBytes = #finalXml
            State.TotalBytes = finalBytes
            if Env.writefile then
                local ok, err = pcall(Env.writefile, rbxlxPath, finalXml)
                if not ok then
                    appendLog("ERROR menulis .rbxlx: " .. tostring(err))
                    State.IsRunning = false
                    StartBtn.Text = "👑 COPY FULL MAP + BONGKAR SEMUA SCRIPT (.RBXLX)"
                    return
                end
            end
        end

        if Env.writefile then
            State.LastSavedFile = rbxlxPath
            if State.AppendFailCount > 0 then
                appendLog(string.format("PERINGATAN: %d chunk gagal ditulis saat streaming! File mungkin tidak lengkap: %s", State.AppendFailCount, rbxlxPath))
            else
                appendLog(string.format("SUKSES! File Studio disimpan: %s (%.2f MB)", rbxlxPath, finalBytes / 1048576))
            end
            if State.CSGSplitCount > 0 then
                appendLog(string.format("Smart CSG Splitter: %d pintu/lengkungan UnionOperation dipecah jadi passable Parts.", State.CSGSplitCount))
            end
            if State.ClippedOutParts > 0 then
                appendLog(string.format("Area Clipper aktif: %d Part di luar radius %d stud dipangkas.", State.ClippedOutParts, Config.AreaClipRadius))
            end

            if Config.ExportStandaloneScripts and #catalog > 0 then
                local scriptDir = string.format("%s/%s_Scripts", DUMP_FOLDER, baseFileName)
                if Env.makefolder and Env.isfolder then
                    pcall(function()
                        if not Env.isfolder(scriptDir) then Env.makefolder(scriptDir) end
                    end)
                end

                local masterParts = {
                    "-- ============================================================================",
                    "-- BimSakSin Hub v9.0 APEX — MASTER BUNDLE SELURUH SCRIPT MAP",
                    string.format("-- Place: %s (ID: %d) | Total Scripts: %d", pName, pId, #catalog),
                    "-- ============================================================================",
                    "",
                }

                for i, entry in ipairs(catalog) do
                    local code, report, method = AICore.OpenScript(entry)
                    local header = string.format("--[[ ==========================================================================\n[%03d] %s | Metode: %s\n%s\nPath: %s\n========================================================================== ]]\n\n%s", i, entry.Name, method, report, entry.FullPath, code)
                    table.insert(masterParts, header)
                    table.insert(masterParts, "\n\n")
                    local sPath = string.format("%s/%03d_%s_%s.lua", scriptDir, i, entry.ClassName, sanitizeFileName(entry.Name))
                    pcall(Env.writefile, sPath, header)
                    if i % 10 == 0 then
                        task.wait()
                    end
                end

                pcall(Env.writefile, scriptDir .. "/000_ALL_UNLOCKED_SCRIPTS_MASTER.lua", table.concat(masterParts, ""))
                appendLog(string.format("Seluruh %d script + Master Bundle diekspor ke: %s", #catalog, scriptDir))
            end

            if Config.ExportSummaryReport then
                local methodCounts: {[string]: number} = {}
                for _, entry in ipairs(catalog) do
                    local m = entry.UnlockMethod or "Unknown"
                    methodCounts[m] = (methodCounts[m] or 0) + 1
                end
                local repLines = {
                    "=== BimSakSin Hub APEX v9.2 — EXPORT SUMMARY REPORT ===",
                    string.format("Place: %s (ID: %d)", pName, pId),
                    string.format("Output: %s (%.2f MB)", rbxlxPath, finalBytes / 1048576),
                    string.format("Total Instances Scanned: %d", State.TotalScanned),
                    string.format("Total Parts: %d | Models: %d | Scripts: %d", State.TotalParts, State.TotalModels, #catalog),
                    string.format("CSGSplitCount: %d | TerrainGreedyPartsCount: %d", State.CSGSplitCount, State.TerrainGreedyPartsCount),
                    string.format("HarvestedAssets: %d | AutoWired: %d | LiveAnims: %d", State.HarvestedAssetsCount, State.AutoWiredCount, #State.CapturedAnimations),
                    string.format("ForceAnchorStaticParts: %s | DisableReconstructedScripts: %s", tostring(Config.ForceAnchorStaticParts), tostring(Config.DisableReconstructedScripts)),
                    string.format("AppendFileFailures: %d", State.AppendFailCount),
                    "",
                    "--- Breakdown Metode Decompile/Unlock Script ---",
                }
                for methodName, count in pairs(methodCounts) do
                    table.insert(repLines, string.format("- %s: %d", methodName, count))
                end
                table.insert(repLines, "")
                table.insert(repLines, "--- Daftar Error Tertangkap ---")
                if #State.RuntimeErrors == 0 then
                    table.insert(repLines, "(Tidak ada error)")
                else
                    for _, e in ipairs(State.RuntimeErrors) do
                        table.insert(repLines, "- " .. e)
                    end
                end
                local repPath = string.format("%s/%s_REPORT.txt", DUMP_FOLDER, baseFileName)
                pcall(Env.writefile, repPath, table.concat(repLines, "\n"))
                appendLog("Summary Report disimpan: " .. repPath)
            end
        else
            appendLog("WARNING: Executor tidak mendukung writefile().")
        end

        updateDashboard(1, State.AppendFailCount > 0 and "Selesai dengan peringatan chunk (cek Log)" or "Selesai! Siap Dibuka Langsung di Roblox Studio")
        if State.AppendFailCount > 0 then
            showToast(string.format("Selesai, tapi %d chunk gagal!", State.AppendFailCount), true)
        else
            showToast(string.format("Export selesai (%.2f MB)!", finalBytes / 1048576), false)
        end
        end, function(err)
            return debug.traceback(tostring(err), 2)
        end)
        if not okRun then
            local errTxt = "ERROR Engine tertangkap aman: " .. tostring(runErr):sub(1, 220)
            table.insert(State.RuntimeErrors, errTxt)
            appendLog(errTxt)
            updateDashboard(0, "Terhenti karena error executor (lihat Tab Log)")
            showToast("Engine error! Cek Tab Log.", true)
        end
        if not Config.EnableCloneShield then
            HubExt.DisableCloneShield()
        end
        State.IsRunning = false
        StartBtn.Text = "👑 COPY FULL MAP + BONGKAR SEMUA SCRIPT (.RBXLX)"
    end)
end

-- ================================================================================
-- 10. EVENT WIRING & STEALTH CLEANUP REGISTRY
-- ================================================================================
trackConn(StartBtn.MouseButton1Click:Connect(executeFullStudioRemoteCopy))

trackConn(StopBtn.MouseButton1Click:Connect(function()
    if State.IsRunning or State.IsSweepingChunks then
        State.CancelRequested = true
        appendLog("Permintaan STOP dikirim...")
    end
end))

trackConn(MinBtn.MouseButton1Click:Connect(function()
    State.IsMinimized = not State.IsMinimized
    if State.IsMinimized then
        MainFrame.Size = UDim2.new(0, 640, 0, 50)
        Sidebar.Visible = false
        ContentArea.Visible = false
    else
        MainFrame.Size = UDim2.new(0, 640, 0, 446)
        Sidebar.Visible = true
        ContentArea.Visible = true
    end
end))

local function destroyHub()
    State.CancelRequested = true
    HubExt.RestoreHooks()
    HubExt.DisableCloneShield()
    HubExt.UpdateHologramClipper(false)
    for _, conn in ipairs(State.Connections) do
        pcall(function()
            conn:Disconnect()
        end)
    end
    table.clear(State.Connections)
    table.clear(State.LogoCallbacks)
    table.clear(ToggleRefreshers)
    table.clear(SliderRefreshers)
    if ScreenGui then
        pcall(function()
            ScreenGui:Destroy()
        end)
    end
end

-- [Fixes Bug #4] CloseBtn (✕) hides safely to FloatPill; UnloadBtn completely destroys Hub
trackConn(CloseBtn.MouseButton1Click:Connect(function()
    MainFrame.Visible = false
    FloatPill.Visible = true
end))

trackConn(UnloadBtn.MouseButton1Click:Connect(destroyHub))

trackConn(UserInputService.InputBegan:Connect(function(input, gameProcessed)
    if State.IsBindingHotkey and input.UserInputType == Enum.UserInputType.Keyboard and input.KeyCode ~= Enum.KeyCode.Unknown then
        State.IsBindingHotkey = false
        Config.ToggleHotkey = input.KeyCode.Name
        saveConfig()
        HotkeyBtn.Text = "⌨ Hotkey Toggle UI: " .. tostring(Config.ToggleHotkey) .. " (Klik untuk ubah)"
        appendLog("Hotkey Toggle UI diubah ke: " .. input.KeyCode.Name)
        showToast("Hotkey diubah ke " .. input.KeyCode.Name, false)
        return
    end
    local targetKey = (Enum.KeyCode :: any)[Config.ToggleHotkey] or Enum.KeyCode.RightShift
    if not gameProcessed and input.KeyCode == targetKey then
        local nextVisible = not MainFrame.Visible
        MainFrame.Visible = nextVisible
        FloatPill.Visible = not nextVisible
    end
end))

StealthStore[REGISTRY_TOKEN] = {
    Destroy = destroyHub,
    Version = "9.2.0-APEX",
}

HubExt.StartUnifiedEngineLoop()
if Config.GhostRemoteSpy or Config.SynthesizeServerScripts then
    HubExt.EnsureUnifiedRemoteHook()
end
if Config.ShowHologramClipper then
    HubExt.UpdateHologramClipper(true)
end
refreshMiniRadar()

appendLog("BimSakSin Hub APEX v9.2 siap digunakan (Patched + Split Export + Filter + Snippet + Report + Config JSON + Hotkey).")
if Config.AutoCopyOnJoin then
    task.delay(1.8, executeFullStudioRemoteCopy)
end
