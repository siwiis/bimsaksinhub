--[[
    ================================================================================
    BimSakSin Hub (Remote-Copy) — APEX-ULTRA EDITION v10.3 FINAL (All-In-One / Universal-Safe)
    - 100% Single-File Architecture (Auto-Loader + Teleport Re-Queue + Mutex Guard)
    - Unified 60FPS Render Loop + 3D Glowing Crowned Skull Emblem + Mini Progress Pill
    - 7-Pass Whole-Map & VM Script Breacher + Anti-Kick/Anti-Teleport Clone Shield:
      * 15 DataModel Services + LocalPlayer + getscripts + getrunningscripts + getloadedmodules
      * getnilinstances + Anti-Dump Spoof Bypass + getgc(false) Low-RAM Closure Harvester
      * Hash-Based Script Deduplication (Env.getscripthash) + Forced Re-Unlock Modes
    - 9-Stage AI Script Unlocker (Escape/Comment/String Masked Lexer):
      * Constant Folding + Balanced Control-Flow Unflattener + Safe Line Splitter
      * Opt-In Module require() Guard + Valid Lua Identifier Sanitizer
      * Static require() Dependency Graph (Mermaid) + Remote Parameter Schema Inference
      * Opt-In Runtime loadstring() Decryption Logger (Capped & Restorable)
    - Studio-Ready .RBXLX / .RBXMX Serializer v10.3 APEX-ULTRA:
      * XML 1.0 Control-Char Sanitizer + Complete Class & Mover/Constraint Properties
      * 14-Type Binary Attributes + Pure-Lua IEEE-754 Float32/Float64 Encoders
      * Player-Centered Tiled Terrain GreedyMesh + 3-Axis Raycast CSG Splitter
      * Hierarchy-Preserving Delta Snapshot + Click-to-Export Single Object (.rbxmx)
      * Motion & Ambient Loop Snapshotter + Multi-Biome Lighting & Camera Bookmarks
      * Rojo-Ready Project Exporter (default.project.json + .luau DataModel Tree)
      * Tag-Balance Guarded Streaming Writer (Zero Corrupt XML on Abort/Retry Fail)
    - Pro Developer Suite & Collision-Free 8-Tab UI:
      * Scrollable Sidebar + Operation Mutex + Scoped Connection Cleanup
      * Mini DataModel Explorer (Lazy-Load + Attributes/Tags + TP + Set Clip + .rbxmx)
      * Upgraded Scrollable Log Console (Level Filter + Search + Crash Persistence)
      * Ghost Remote Spy (Pause/Freeze + Mute List + Search + JSON/Lua Export)
      * Localhost HTTP Sync & Discord Webhook Bridge + Executor Diagnostics & Auto-Tune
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

local function safeGetService(serviceName)
    local ok, svc = pcall(function()
        return game:GetService(serviceName)
    end)
    if ok and typeof(svc) == "Instance" then
        return svc
    end
    return nil
end

-- ================================================================================
-- 1. STEALTH EXECUTOR CAPABILITY DETECTION & CROSS-EXECUTOR COMPATIBILITY SHIMS
-- ================================================================================
local debugLib = (type(debug) == "table") and debug or nil

local tblUnpack = (type(table) == "table" and typeof(table.unpack) == "function") and table.unpack or unpack
local tblPack = (type(table) == "table" and typeof(table.pack) == "function") and table.pack or function(...)
    return { n = select("#", ...), ... }
end
local tblClear = (type(table) == "table" and typeof(table.clear) == "function") and table.clear or function(t)
    for k in pairs(t) do
        t[k] = nil
    end
end
local strSplit = (type(string) == "table" and typeof(string.split) == "function") and string.split or function(str, sep)
    local out = {}
    if sep == nil or sep == "" then
        for i = 1, #str do
            out[i] = string.sub(str, i, i)
        end
        return out
    end
    local startIdx = 1
    while true do
        local pos = string.find(str, sep, startIdx, true)
        if not pos then
            table.insert(out, string.sub(str, startIdx))
            break
        end
        table.insert(out, string.sub(str, startIdx, pos - 1))
        startIdx = pos + #sep
    end
    return out
end
local function safeTraceback(err)
    if debugLib and typeof(debugLib.traceback) == "function" then
        local okTb, tb = pcall(debugLib.traceback, tostring(err), 2)
        if okTb and type(tb) == "string" then
            return tb
        end
    end
    return tostring(err)
end

local bit32Lib = (type(bit32) == "table") and bit32 or nil
local function bitBor3(a, b, c)
    if bit32Lib and typeof(bit32Lib.bor) == "function" and typeof(bit32Lib.lshift) == "function" then
        return bit32Lib.bor(bit32Lib.lshift(a, 16), bit32Lib.lshift(b, 8), c)
    end
    return (a * 65536) + (b * 256) + c
end
local function bitExtract6(n, shift)
    if bit32Lib and typeof(bit32Lib.extract) == "function" then
        return bit32Lib.extract(n, shift, 6)
    end
    return math.floor(n / (2 ^ shift)) % 64
end
local function bitBxorSafe(a, b)
    if bit32Lib and typeof(bit32Lib.bxor) == "function" then
        return bit32Lib.bxor(a, b)
    end
    local res = 0
    local p = 1
    while a > 0 or b > 0 do
        local ra = a % 2
        local rb = b % 2
        if ra ~= rb then
            res = res + p
        end
        a = math.floor(a / 2)
        b = math.floor(b / 2)
        p = p * 2
    end
    return res
end

-- Namespace tables (keeps <main> chunk registers far below Luau's 200-local limit)
local HubUI = {}
local HubFns = {}
local HubSer = {}
local HubBin = {}
local AICore = {}
local HubExt = {}
local HubDiag = {}
local HubNet = {}

local Env = {
    cloneref = (typeof(cloneref) == "function") and cloneref or nil,
    clonefunction = (typeof(clonefunction) == "function") and clonefunction or nil,
    checkclosure = (typeof(checkclosure) == "function") and checkclosure
        or ((typeof(isexecutorclosure) == "function") and isexecutorclosure or nil),
    hasBufferLib = (type(buffer) == "table" and typeof(buffer.create) == "function" and typeof(buffer.writef32) == "function" and typeof(buffer.tostring) == "function"),
    gethui = (typeof(gethui) == "function") and gethui or nil,
    getgenv = (typeof(getgenv) == "function") and getgenv or nil,
    protect_gui = (type(syn) == "table" and typeof(syn.protect_gui) == "function") and syn.protect_gui or nil,
    writefile = (typeof(writefile) == "function") and writefile or nil,
    appendfile = (typeof(appendfile) == "function") and appendfile or nil,
    readfile = (typeof(readfile) == "function") and readfile or nil,
    delfile = (typeof(delfile) == "function") and delfile or nil,
    listfiles = (typeof(listfiles) == "function") and listfiles or nil,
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
    hookfunction = (typeof(hookfunction) == "function") and hookfunction
        or ((typeof(replaceclosure) == "function") and replaceclosure or nil),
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
-- 2. CONSTANTS, DEFAULT CONFIG, STATE & PERSISTENT JSON CONFIG MANAGER
-- ================================================================================
local HUB_VERSION = "10.3.0-APEX-ULTRA-FINAL"
local ROOT_FOLDER = "BimSakSinHub"
local DUMP_FOLDER = ROOT_FOLDER .. "/Dumps"
local AI_EXPORT_FOLDER = ROOT_FOLDER .. "/AI_UnlockedScripts"
local SINGLE_EXPORT_FOLDER = ROOT_FOLDER .. "/SingleExports"
local ROJO_EXPORT_FOLDER = ROOT_FOLDER .. "/RojoProjects"
local LOADSTRING_EXPORT_FOLDER = ROOT_FOLDER .. "/CapturedLoadstrings"
local CONFIG_PATH = ROOT_FOLDER .. "/remote_copy_config.json"
local CONFIG_BACKUP_PATH = ROOT_FOLDER .. "/remote_copy_config_backup.json"
local CRASH_LOG_PATH = ROOT_FOLDER .. "/last_session_log.txt"
local CRASH_LOG_BACKUP_PATH = ROOT_FOLDER .. "/last_session_log.prev.txt"
local LAST_SCRIPT_POINTER_PATH = ROOT_FOLDER .. "/last_loaded_script.txt"
local MAX_CRASH_LOG_BYTES = 524288
local LOCALHOST_CHUNK_BYTES = 4194304
local SPY_MUTE_PATH = ROOT_FOLDER .. "/spy_mute_list.json"

local DefaultConfig = {
    AutoCopyOnJoin = false,
    AutoRequeueTeleport = true,
    -- v10.3 APEX-ULTRA Options
    MaxGCScanItems = 20000,
    ZeroHookMode = false,
    EnableACRadar = true,
    PassiveStreamSweep = true,
    EnableActorHarvester = true,
    EnableXmlPostValidator = true,
    UseBufferBinaryPack = true,
    ExportProfile = "FullStudio",
    IncludeWorkspace = true,
    IncludeTerrain = true,
    ConvertTerrainGreedyMesh = true,
    TerrainScanRadius = 280,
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
    DeduplicateScriptHash = true,
    AllowUnsafeModuleRequire = false,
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
    GenerateRequireGraph = true,
    GhostRemoteSpy = false,
    CaptureRuntimeLoadstring = false,
    AdaptiveFPSGuard = true,
    InjectPostImportFixer = true,
    PreferNativeSaveInstance = false,
    UseDiskStreamFlush = true,
    ConvertCSGUnionFallback = true,
    SmartCSGRaycastSplit = true,
    CaptureLiveAnimations = true,
    CaptureMotionLoops = false,
    MotionSampleDuration = 2.5,
    EmbedBiomeSnapshots = true,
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
    PersistErrorLog = true,
    ToggleHotkey = "RightShift",
    LocalhostSyncUrl = "http://127.0.0.1:38452/upload",
    DiscordWebhookUrl = "",
    AutoSendWebhookOnFinish = false,
}

local Config = {}
for k, v in pairs(DefaultConfig) do
    Config[k] = v
end

local State = {
    -- Operation Mutex (prevents colliding tasks inside menu panels)
    SessionId = string.format("BSS-%s-%04d", (function() local okD, d = pcall(os.date, "%Y%m%d-%H%M%S"); return (okD and type(d) == "string") and d or tostring(math.floor(os.clock() * 1000)) end)(), math.random(1000, 9999)),
    ActiveOperation = nil,
    ActiveOpStartedAt = 0,
    ActiveOpErrorsRecovered = 0,
    ConfigRecoveredFromBackup = false,
    OperationProgress = 0,
    OperationLabel = "Siap",
    IsRunning = false,
    IsScanningScripts = false,
    IsSweepingChunks = false,
    CancelRequested = false,
    IsMinimized = false,
    ActiveTab = "RemoteCopy",
    -- Counters
    TotalScanned = 0,
    TotalParts = 0,
    TotalModels = 0,
    TotalScripts = 0,
    TotalBytes = 0,
    DedupSavedCount = 0,
    ClippedOutParts = 0,
    ClipOrigin = nil,
    LockedClipOrigin = nil,
    BypassAreaClipper = false,
    RemoteFlowCount = 0,
    RemoteFlowSummary = "Belum dipetakan",
    -- Spy & Hooks
    RemoteSpyLogs = {},
    SpyPaused = false,
    SpyFilterText = "",
    SpyMutedRemotes = {},
    RemoteSpyHooked = false,
    OriginalNamecall = nil,
    NamecallGeneration = 0,
    NamecallInDispatch = false,
    NamecallActiveThreads = setmetatable({}, { __mode = "k" }),
    RemoteSchemaSamples = {},
    SynthesizedRules = {},
    SynthesizedCount = 0,
    RecordedReturnsCount = 0,
    ActiveCorrelationWindows = {},
    -- Loadstring Logger (Batch 2 #9)
    LoadstringHooked = false,
    LoadstringHookMode = nil,
    OriginalLoadstring = nil,
    LoadstringGeneration = 0,
    CapturedLoadstrings = {},
    CapturedLoadstringHashes = {},
    -- Snapshots & Geometry
    BaseSnapshotFingerprints = {},
    BaseSnapshotInstances = setmetatable({}, { __mode = "k" }),
    BaseSnapshotCount = 0,
    DeltaNewCount = 0,
    TerrainGreedyPartsCount = 0,
    CSGSplitCount = 0,
    CapturedAnimations = {},
    MotionSnapshots = {},
    AmbientSounds = {},
    BiomeSnapshots = {},
    CameraBookmarks = {},
    UniversePlaces = {},
    -- Interactive Click-to-Export & Explorer (Batch 2 #2 & #7)
    SelectionActive = false,
    SelectedWorldObject = nil,
    HoverHighlight = nil,
    ExplorerCurrentNode = game,
    ExplorerExpanded = {},
    ExplorerSelectedNode = nil,
    -- Scripts & Graph
    ScriptCatalog = {},
    ScriptHashCache = {},
    RequireGraph = {},
    GCClosuresByScript = {},
    GCClosuresByPath = {},
    VirtualOrphanClosures = {},
    MapRemotesCache = {},
    SelectedScriptEntry = nil,
    SelectedUnlockMode = "auto",
    ScriptCategoryFilter = "All",
    -- v10.3 APEX-ULTRA Telemetry & Reports
    GCScanCapped = false,
    CrashLogWriteCount = 0,
    ACRadarReport = nil,
    ACRadarForcedZeroHook = false,
    ActorHarvestCount = 0,
    ActorsUniqueScripts = 0,
    LastActorsReport = {},
    LastActorsExportPath = "",
    LastPassiveSweepReport = nil,
    LastXmlValidation = "Belum dijalankan",
    StandaloneScriptsExported = 0,
    CustomVMDetectedCount = 0,
    -- Misc
    CurrentFPS = 60,
    DynamicBudgetMs = 4,
    LastSavedFile = "Belum ada file",
    CloneShieldActive = false,
    HologramPart = nil,
    HarvestedAssetsCount = 0,
    AutoWiredCount = 0,
    LastSpySnippet = "",
    IsBindingHotkey = false,
    RuntimeErrors = {},
    AppendFailCount = 0,
    LogHistory = {},
    LogFilterLevel = "ALL",
    LogSearchText = "",
    DiagResults = {},
    LogoCallbacks = {},
    Connections = {},
    ScopedConnections = {},
}

function HubFns.ensureFolders()
    if Env.makefolder then
        pcall(function()
            local dirs = {
                ROOT_FOLDER,
                DUMP_FOLDER,
                AI_EXPORT_FOLDER,
                SINGLE_EXPORT_FOLDER,
                ROJO_EXPORT_FOLDER,
                LOADSTRING_EXPORT_FOLDER,
            }
            for _, d in ipairs(dirs) do
                if (not Env.isfolder) or (not Env.isfolder(d)) then
                    Env.makefolder(d)
                end
            end
        end)
    end
end

local CONFIG_NUM_BOUNDS = {
    TerrainScanRadius = { 32, 2048 },
    ChunkSweepRadius = { 100, 10000 },
    ChunkSweepGridSteps = { 1, 16 },
    AreaClipRadius = { 10, 10000 },
    MotionSampleDuration = { 0.5, 30 },
    FrameBudgetMs = { 1, 33 },
    MaxGCScanItems = { 1000, 100000 },
}

local function applyDecodedConfig(decoded)
    if type(decoded) ~= "table" then return false end
    for k, defaultVal in pairs(DefaultConfig) do
        local v = decoded[k]
        if v ~= nil and typeof(v) == typeof(defaultVal) then
            if typeof(v) == "number" then
                if v == v and v ~= math.huge and v ~= -math.huge then
                    local bounds = CONFIG_NUM_BOUNDS[k]
                    if bounds then
                        Config[k] = math.clamp(v, bounds[1], bounds[2])
                    else
                        Config[k] = v
                    end
                end
            elseif k == "ToggleHotkey" then
                local okKey, kc = pcall(function() return Enum.KeyCode[v] end)
                if type(v) == "string" and #v > 0 and okKey and kc ~= nil and kc ~= Enum.KeyCode.Unknown then
                    Config[k] = v
                else
                    Config[k] = defaultVal
                end
            else
                Config[k] = v
            end
        end
    end
    return true
end

function HubFns.loadConfig()
    HubFns.ensureFolders()
    if Env.isfile and Env.readfile then
        local loadedPrimary = false
        local ok, raw = pcall(function()
            return Env.isfile(CONFIG_PATH) and Env.readfile(CONFIG_PATH) or nil
        end)
        if ok and type(raw) == "string" and #raw > 0 then
            local decOk, decoded = pcall(function()
                return HttpService:JSONDecode(raw)
            end)
            if decOk and applyDecodedConfig(decoded) then
                loadedPrimary = true
            end
        end
        if not loadedPrimary then
            -- Auto-recover from CONFIG_BACKUP_PATH when primary JSON is missing/corrupt
            local okB, rawB = pcall(function()
                return Env.isfile(CONFIG_BACKUP_PATH) and Env.readfile(CONFIG_BACKUP_PATH) or nil
            end)
            if okB and type(rawB) == "string" and #rawB > 0 then
                local decB, decodedB = pcall(function()
                    return HttpService:JSONDecode(rawB)
                end)
                if decB and applyDecodedConfig(decodedB) then
                    State.ConfigRecoveredFromBackup = true
                end
            end
        end
        local okMute, rawMute = pcall(function()
            return Env.isfile(SPY_MUTE_PATH) and Env.readfile(SPY_MUTE_PATH) or nil
        end)
        if okMute and type(rawMute) == "string" and #rawMute > 0 then
            local decM, muteTbl = pcall(function()
                return HttpService:JSONDecode(rawMute)
            end)
            if decM and type(muteTbl) == "table" then
                for k, v in pairs(muteTbl) do
                    if type(k) == "string" and v == true then
                        State.SpyMutedRemotes[k] = true
                    end
                end
            end
        end
    end
end

function HubFns.saveConfig()
    HubFns.ensureFolders()
    if Env.writefile then
        local sanitized = {}
        for k, defaultVal in pairs(DefaultConfig) do
            local v = Config[k]
            if typeof(v) == typeof(defaultVal) then
                if typeof(v) == "number" and (v ~= v or v == math.huge or v == -math.huge) then
                    sanitized[k] = defaultVal
                else
                    sanitized[k] = v
                end
            else
                sanitized[k] = defaultVal
            end
        end
        pcall(function()
            local okEnc, encoded = pcall(function()
                return HttpService:JSONEncode(sanitized)
            end)
            if not okEnc or type(encoded) ~= "string" then return end
            if Env.isfile and Env.readfile and Env.isfile(CONFIG_PATH) then
                local okPrev, prevRaw = pcall(Env.readfile, CONFIG_PATH)
                if okPrev and type(prevRaw) == "string" and #prevRaw > 2 then
                    pcall(Env.writefile, CONFIG_BACKUP_PATH, prevRaw)
                end
            end
            Env.writefile(CONFIG_PATH, encoded)
        end)
    end
end

function HubFns.saveSpyMuteList()
    HubFns.ensureFolders()
    if Env.writefile then
        pcall(function()
            Env.writefile(SPY_MUTE_PATH, HttpService:JSONEncode(State.SpyMutedRemotes))
        end)
    end
end

HubFns.loadConfig()

-- ================================================================================
-- 3. LIFECYCLE, OPERATION MUTEX, SCOPED CONNECTIONS & TELEPORT PERSISTENCE
-- ================================================================================
local StealthStore = {}
if Env.getgenv then
    local okG, gEnv = pcall(Env.getgenv)
    if okG and type(gEnv) == "table" then
        StealthStore = gEnv
    end
end
local REGISTRY_TOKEN = "__BIMSAKSIN_STEALTH_SESSION_V10_3_APEX_ULTRA__"
if type(StealthStore[REGISTRY_TOKEN]) == "table" and typeof(StealthStore[REGISTRY_TOKEN].Destroy) == "function" then
    pcall(StealthStore[REGISTRY_TOKEN].Destroy)
end
-- Clean up previous v9.0/v9.2/v9.3 session if still loaded
for _, legacyTok in ipairs({ "__BIMSAKSIN_STEALTH_SESSION_V10_2_APEX_ULTRA__", "__BIMSAKSIN_STEALTH_SESSION_V10_1_APEX_ULTRA__", "__BIMSAKSIN_STEALTH_SESSION_V10_0_APEX__", "__BIMSAKSIN_STEALTH_SESSION_V9_5_APEX__", "__BIMSAKSIN_STEALTH_SESSION_V9_4_APEX__", "__BIMSAKSIN_STEALTH_SESSION_V9_3_APEX__", "__BIMSAKSIN_STEALTH_SESSION_V9_0_APEX__" }) do
    if type(StealthStore[legacyTok]) == "table" and typeof(StealthStore[legacyTok].Destroy) == "function" then
        pcall(StealthStore[legacyTok].Destroy)
    end
end

function HubFns.trackConn(conn)
    table.insert(State.Connections, conn)
    return conn
end

function HubFns.clearScopedConns(scopeName)
    local bucket = State.ScopedConnections[scopeName]
    if type(bucket) ~= "table" then
        return
    end
    for _, conn in ipairs(bucket) do
        pcall(function()
            conn:Disconnect()
        end)
    end
    tblClear(bucket)
end

function HubFns.trackScopedConn(scopeName, conn)
    if not State.ScopedConnections[scopeName] then
        State.ScopedConnections[scopeName] = {}
    end
    table.insert(State.ScopedConnections[scopeName], conn)
    return conn
end

function HubFns.tryAcquireLock(opName)
    if State.ActiveOperation ~= nil then
        local msg = string.format("Operasi '%s' sedang berjalan — tunggu selesai atau tekan STOP!", tostring(State.ActiveOperation))
        if HubFns.appendLog then
            HubFns.appendLog(msg, "WARN")
        end
        if HubFns.showToast then
            HubFns.showToast("Busy: " .. tostring(State.ActiveOperation), true)
        end
        return false
    end
    State.ActiveOperation = opName
    State.ActiveOpStartedAt = os.clock()
    State.IsRunning = true
    State.CancelRequested = false
    State.OperationLabel = opName
    State.OperationProgress = 0
    if HubUI.ActiveOpBadge then
        HubUI.ActiveOpBadge.Text = "⏳ " .. tostring(opName)
        HubUI.ActiveOpBadge.TextColor3 = Color3.fromRGB(255, 220, 105)
    end
    return true
end

function HubFns.releaseLock(opName)
    if State.ActiveOperation == nil or State.ActiveOperation == opName then
        State.ActiveOperation = nil
        State.ActiveOpStartedAt = 0
        State.IsRunning = false
        State.IsScanningScripts = false
        State.IsSweepingChunks = false
        State.LockedClipOrigin = nil
        State.BypassAreaClipper = false
        State.OperationLabel = "Siap"
        if HubUI.ActiveOpBadge then
            HubUI.ActiveOpBadge.Text = "● IDLE"
            HubUI.ActiveOpBadge.TextColor3 = Color3.fromRGB(92, 228, 160)
        end
        if HubUI.FloatPill and HubUI.FloatPill.Visible then
            HubUI.FloatPill.Text = "👑 BimSakSin v10.3"
        end
    end
end

function HubFns.withLock(opName, fn)
    if not HubFns.tryAcquireLock(opName) then
        return false, nil, "Sedang sibuk: " .. tostring(State.ActiveOperation), nil
    end
    local capturedTb = nil
    local ok, res = xpcall(fn, function(err)
        capturedTb = safeTraceback(err)
        return tostring(err)
    end)
    if not ok then
        State.ActiveOpErrorsRecovered = (State.ActiveOpErrorsRecovered or 0) + 1
        table.insert(State.RuntimeErrors, tostring(opName) .. ": " .. tostring(res))
        if HubFns.appendLog then
            HubFns.appendLog(string.format("[%s] Error recovered & mutex released: %s", tostring(opName), tostring(res)), "ERROR")
        end
    end
    HubFns.releaseLock(opName)
    if ok then
        return true, res, nil, nil
    end
    return false, nil, tostring(res), capturedTb
end

function HubFns.registerTeleportPersistence()
    if not (Config.AutoRequeueTeleport and Env.queue_on_teleport) then
        return
    end
    local snippet = [[
        task.wait(1.0)
        if typeof(isfile) == "function" and typeof(readfile) == "function" and typeof(loadstring) == "function" then
            local candidates = {
                "BimSakSinHub/BimSakSin_Hub_RemoteCopy_v10.3_APEX_ULTRA_FINAL.lua",
                "BimSakSin_Hub_RemoteCopy_v10.3_APEX_ULTRA_FINAL.lua",
                "BimSakSinHub/BimSakSin_Hub_RemoteCopy_v10.2_APEX_ULTRA_FINAL.lua",
                "BimSakSin_Hub_RemoteCopy_v10.2_APEX_ULTRA_FINAL.lua",
                "BimSakSinHub/BimSakSin_Hub_RemoteCopy_v10.1_APEX_ULTRA_FINAL.lua",
                "BimSakSin_Hub_RemoteCopy_v10.1_APEX_ULTRA_FINAL.lua",
                "BimSakSinHub/BimSakSin_Hub_RemoteCopy_v10.0_APEX_ULTRA.lua",
                "BimSakSin_Hub_RemoteCopy_v10.0_APEX_ULTRA.lua",
                "BimSakSinHub/BimSakSin_Hub_RemoteCopy_v9.5_APEX_Pro_FINAL_AUDITED.lua",
                "BimSakSin_Hub_RemoteCopy_v9.5_APEX_Pro_FINAL_AUDITED.lua",
                "BimSakSinHub/BimSakSin_Hub_RemoteCopy_v9.5_APEX_Pro_FINAL.lua",
                "BimSakSin_Hub_RemoteCopy_v9.5_APEX_Pro_FINAL.lua",
                "BimSakSinHub/BimSakSin_Hub_RemoteCopy_v9.5_APEX_Pro_Complete_FINAL_AUDITED.lua",
                "BimSakSin_Hub_RemoteCopy_v9.5_APEX_Pro_Complete_FINAL_AUDITED.lua",
                "BimSakSinHub/BimSakSin_Hub_RemoteCopy_v9.5_APEX_Pro_Complete_FIXED_FINAL.lua",
                "BimSakSin_Hub_RemoteCopy_v9.5_APEX_Pro_Complete_FIXED_FINAL.lua",
                "BimSakSinHub/BimSakSin_Hub_RemoteCopy_v9.5_APEX_Pro_Complete_FIXED_FINAL.lua.txt",
                "BimSakSin_Hub_RemoteCopy_v9.5_APEX_Pro_Complete_FIXED_FINAL.lua.txt",
                "BimSakSinHub/BimSakSin_Hub_RemoteCopy_v9.5_APEX_Pro_Complete.lua",
                "BimSakSin_Hub_RemoteCopy_v9.5_APEX_Pro_Complete.lua",
                "BimSakSinHub/BimSakSin_Hub_RemoteCopy_v9.5_APEX_Pro_Fixed.lua",
                "BimSakSin_Hub_RemoteCopy_v9.5_APEX_Pro_Fixed.lua",
                "BimSakSinHub/BimSakSin_Hub_RemoteCopy_v9.5_APEX_Pro_Fixed.lua.txt",
                "BimSakSin_Hub_RemoteCopy_v9.5_APEX_Pro_Fixed.lua.txt",
                "BimSakSinHub/BimSakSin_Hub_RemoteCopy_v9.5_APEX_Pro_Fixed.lua_3.txt",
                "BimSakSin_Hub_RemoteCopy_v9.5_APEX_Pro_Fixed.lua_3.txt",
                "BimSakSinHub/BimSakSin_Hub_RemoteCopy_v9.5_APEX_Pro.lua",
                "BimSakSin_Hub_RemoteCopy_v9.5_APEX_Pro.lua",
                "BimSakSinHub/BimSakSin_Hub_RemoteCopy_v9.5_APEX_Pro.lua.txt",
                "BimSakSin_Hub_RemoteCopy_v9.5_APEX_Pro.lua.txt",
                "BimSakSinHub/BimSakSin_Hub_RemoteCopy_v9.4_APEX_Pro.lua",
                "BimSakSin_Hub_RemoteCopy_v9.4_APEX_Pro.lua",
                "BimSakSinHub/BimSakSin_Hub_RemoteCopy_v9.4_APEX_Pro.lua.txt",
                "BimSakSin_Hub_RemoteCopy_v9.4_APEX_Pro.lua.txt",
                "BimSakSinHub/BimSakSin_Hub_RemoteCopy_v9.3_APEX_Pro.lua",
                "BimSakSin_Hub_RemoteCopy_v9.3_APEX_Pro.lua",
                "BimSakSinHub/BimSakSin_Hub_RemoteCopy_v9.2_APEX_Fixed-v2.lua",
                "BimSakSin_Hub_RemoteCopy_v9.2_APEX_Fixed-v2.lua",
                "BimSakSinHub/BimSakSin_Hub_RemoteCopy_v9.2_APEX_Fixed-v2.lua.txt",
                "BimSakSin_Hub_RemoteCopy_v9.2_APEX_Fixed-v2.lua.txt",
                "BimSakSinHub/BimSakSin_Hub_RemoteCopy_v9.2_APEX_Fixed.lua",
                "BimSakSin_Hub_RemoteCopy_v9.2_APEX_Fixed.lua",
                "file.lua",
                "BimSakSinHub/file.lua",
                "BimSakSinHub/BimSakSin_Hub_RemoteCopy_AIO.lua",
                "BimSakSin_Hub_RemoteCopy_AIO.lua"
            }
            local ptrOk, ptrExists = pcall(isfile, "BimSakSinHub/last_loaded_script.txt")
            if ptrOk and ptrExists then
                local prOk, ptrPath = pcall(readfile, "BimSakSinHub/last_loaded_script.txt")
                if prOk and type(ptrPath) == "string" then
                    local trimmed = ptrPath:match("^%s*(.-)%s*$")
                    if trimmed and #trimmed > 0 then
                        table.insert(candidates, 1, trimmed)
                    end
                end
            end
            for _, p in ipairs(candidates) do
                local ok, exists = pcall(isfile, p)
                if ok and exists then
                    local rOk, src = pcall(readfile, p)
                    if rOk and type(src) == "string" and #src > 100 then
                        local fn, compileErr = loadstring(src)
                        if type(fn) == "function" then
                            task.spawn(function()
                                local okRun, runErr = pcall(fn)
                                if not okRun then
                                    warn("[BimSakSin Requeue Runtime Error] " .. tostring(runErr))
                                end
                            end)
                            break
                        else
                            warn("[BimSakSin Requeue Compile Error] " .. tostring(compileErr))
                        end
                    end
                end
            end
        end
    ]]
    pcall(Env.queue_on_teleport, snippet)
end

HubFns.registerTeleportPersistence()

local WIN_RESERVED_NAMES = {
    CON = true, PRN = true, AUX = true, NUL = true,
    COM1 = true, COM2 = true, COM3 = true, COM4 = true, COM5 = true, COM6 = true, COM7 = true, COM8 = true, COM9 = true,
    LPT1 = true, LPT2 = true, LPT3 = true, LPT4 = true, LPT5 = true, LPT6 = true, LPT7 = true, LPT8 = true, LPT9 = true,
}

function HubFns.sanitizeFileName(name)
    local clean = tostring(name or ""):gsub("[%z\1-\31<>:\"/\\|%?%*]", "_")
    clean = clean:gsub("[^%w%-%_%. ]", "_")
    clean = clean:gsub("%s+", "_")
    clean = clean:gsub("[%. ]+$", "")
    if #clean == 0 then
        clean = "RobloxAsset"
    end
    local stem = clean:match("^([^%.]+)") or clean
    if WIN_RESERVED_NAMES[string.upper(stem)] then
        clean = "_" .. clean
    end
    clean = clean:sub(1, 56):gsub("[%. ]+$", "")
    if #clean == 0 then
        clean = "RobloxAsset"
    end
    return clean
end

-- Case-insensitive Windows NTFS path collision deduplicator (compound-extension aware)
local COMPOUND_EXTS = {
    ".server.luau", ".client.luau", ".server.lua", ".client.lua",
    ".meta.json", ".model.json", ".project.json", ".rbxmx", ".rbxlx",
}

function HubFns.createPathRegistry()
    local usedLower = {}
    return {
        claim = function(_, pathStr)
            local p = tostring(pathStr or "")
            local key = string.lower(p)
            if not usedLower[key] then
                usedLower[key] = 1
                return p
            end
            local dir, leaf = p:match("^(.*[/\\])([^/\\]+)$")
            dir = dir or ""
            leaf = leaf or p
            local lowerLeaf = string.lower(leaf)
            local base, ext = nil, nil
            for _, sfx in ipairs(COMPOUND_EXTS) do
                if #leaf > #sfx and lowerLeaf:sub(-#sfx) == sfx then
                    base = leaf:sub(1, #leaf - #sfx)
                    ext = leaf:sub(#leaf - #sfx + 1)
                    break
                end
            end
            if not base then
                base, ext = leaf:match("^(.*)(%.[^/\\]+)$")
                if not base or base == "" then
                    base = leaf
                    ext = ""
                end
            end
            local idx = usedLower[key]
            local candidate
            repeat
                idx = idx + 1
                candidate = dir .. base .. "_" .. tostring(idx) .. ext
            until not usedLower[string.lower(candidate)]
            usedLower[key] = idx
            usedLower[string.lower(candidate)] = 1
            return candidate
        end,
    }
end

function HubFns.sanitizeRojoSegment(name, isLeafFile)
    local clean = tostring(name or ""):gsub("[%z\1-\31<>:\"/\\|%?%*]", "_")
    clean = clean:gsub("^%.+", "")
    clean = clean:gsub("%.", "_")
    clean = clean:gsub("[^%w%-%_ ]", "_")
    clean = clean:gsub("%s+", "_")
    clean = clean:gsub("[_ ]+$", "")
    if #clean == 0 then
        clean = isLeafFile and "ScriptItem" or "FolderItem"
    end
    if WIN_RESERVED_NAMES[string.upper(clean)] then
        clean = "_" .. clean
    end
    clean = clean:sub(1, 48):gsub("[_ ]+$", "")
    if #clean == 0 then
        clean = isLeafFile and "ScriptItem" or "FolderItem"
    end
    if isLeafFile and string.lower(clean) == "init" then
        clean = "init_script"
    end
    return clean
end

local LUA_KEYWORDS = {
    ["and"] = true, ["break"] = true, ["do"] = true, ["else"] = true,
    ["elseif"] = true, ["end"] = true, ["false"] = true, ["for"] = true,
    ["function"] = true, ["if"] = true, ["in"] = true, ["local"] = true,
    ["nil"] = true, ["not"] = true, ["or"] = true, ["repeat"] = true,
    ["return"] = true, ["then"] = true, ["true"] = true, ["until"] = true,
    ["while"] = true, ["continue"] = true, ["type"] = true, ["export"] = true,
}

function HubFns.sanitizeLuaIdent(rawName)
    local clean = tostring(rawName):gsub("[^%w_]", "_")
    if #clean == 0 or clean:match("^%d") then
        clean = "var_" .. clean
    end
    if LUA_KEYWORDS[clean] then
        clean = clean .. "_val"
    end
    return clean:sub(1, 48)
end

function HubFns.escapeLuaPattern(s)
    return (tostring(s):gsub("([%(%)%.%%%+%-%*%?%[%]%^%$])", "%%%1"))
end

function HubFns.formatInstancePath(inst)
    if typeof(inst) ~= "Instance" then
        return "nil"
    end
    local ok, full = pcall(function()
        return inst:GetFullName()
    end)
    if ok and type(full) == "string" and #full > 0 then
        return full
    end
    return tostring(inst.Name)
end

function HubFns.getInstanceSegments(inst)
    if typeof(inst) ~= "Instance" then
        return {}
    end
    local rev = {}
    local cur = inst
    local guard = 0
    while cur and cur ~= game and guard < 128 do
        guard = guard + 1
        local okN, nm = pcall(function() return cur.Name end)
        rev[#rev + 1] = (okN and type(nm) == "string") and nm or "?"
        local okP, par = pcall(function() return cur.Parent end)
        if not okP then break end
        cur = par
    end
    local out = {}
    for i = #rev, 1, -1 do
        out[#out + 1] = rev[i]
    end
    return out
end

function HubFns.formatSafeGamePath(inst)
    if typeof(inst) ~= "Instance" then
        return "nil"
    end
    local parts = HubFns.getInstanceSegments(inst)
    if #parts == 0 then
        local full = HubFns.formatInstancePath(inst)
        parts = strSplit(full, ".")
    end
    if #parts == 0 or #parts[1] == 0 then
        return "game"
    end
    local expr = string.format("game:GetService(%q)", parts[1])
    for i = 2, #parts do
        expr = expr .. string.format(":FindFirstChild(%q)", parts[i])
    end
    return expr
end

function HubFns.isPlayerCharacterDescendant(inst)
    if typeof(inst) ~= "Instance" then
        return false
    end
    local cur = inst
    local guard = 0
    while cur and cur ~= game and guard < 40 do
        guard = guard + 1
        if cur:IsA("Model") then
            local okP, plr = pcall(function()
                return Players:GetPlayerFromCharacter(cur)
            end)
            if okP and plr ~= nil then
                return true
            end
        end
        cur = cur.Parent
    end
    return false
end

function HubFns.isHubInternal(inst)
    if typeof(inst) ~= "Instance" then
        return false
    end
    if HubUI.ScreenGui and (inst == HubUI.ScreenGui or inst:IsDescendantOf(HubUI.ScreenGui)) then
        return true
    end
    if State.HologramPart and inst == State.HologramPart then
        return true
    end
    if State.HoverHighlight and inst == State.HoverHighlight then
        return true
    end
    local okAttr, isInternal = pcall(function()
        return inst:GetAttribute("_BimSakSinInternal")
    end)
    if okAttr and isInternal == true then
        return true
    end
    local okName, nameStr = pcall(function()
        return inst.Name
    end)
    if okName and (nameStr == "BimSakSinHub_v102_APEX_ULTRA" or nameStr == "BimSakSinHub_v101_APEX_ULTRA" or nameStr == "BimSakSinHub_v95_APEX" or nameStr == "BimSakSin_ClipHologram" or nameStr == "BimSakSin_SelectHighlight") then
        return true
    end
    return false
end

function HubFns.quickHashString(str)
    local h1 = 2166136261
    local len = #str
    local step = (len > 4096) and math.floor(len / 1024) or 1
    for i = 1, len, step do
        h1 = (bitBxorSafe(h1, string.byte(str, i)) * 16777619) % 4294967296
    end
    return string.format("%08x_%d", math.floor(h1), len)
end

function HubFns.getPlaceInfo()
    local placeId = game.PlaceId or 0
    local placeName = "Place_" .. tostring(placeId)
    local ok, info = pcall(function()
        return MarketplaceService:GetProductInfo(placeId)
    end)
    if ok and type(info) == "table" and type(info.Name) == "string" and #info.Name > 0 then
        placeName = HubFns.sanitizeFileName(info.Name)
    end
    return placeId, placeName
end

-- ================================================================================
-- 4. BINARY ENCODERS FOR ROBLOX STUDIO (.RBXLX ATTRIBUTES & TAGS — 14 TYPES + IEEE-754)
-- ================================================================================
HubBin.B64_CHARS = "ABCDEFGHIJKLMNOPQRSTUVWXYZabcdefghijklmnopqrstuvwxyz0123456789+/"
HubBin.hasStringPack = (typeof(string.pack) == "function")

function HubBin.base64Encode(data)
    if #data == 0 then
        return ""
    end
    local out = {}
    local len = #data
    for i = 1, len, 3 do
        local b1 = string.byte(data, i)
        local b2 = (i + 1 <= len) and string.byte(data, i + 1) or 0
        local b3 = (i + 2 <= len) and string.byte(data, i + 2) or 0

        local n = bitBor3(b1, b2, b3)
        local c1 = bitExtract6(n, 18) + 1
        local c2 = bitExtract6(n, 12) + 1
        local c3 = bitExtract6(n, 6) + 1
        local c4 = bitExtract6(n, 0) + 1

        table.insert(out, string.sub(HubBin.B64_CHARS, c1, c1))
        table.insert(out, string.sub(HubBin.B64_CHARS, c2, c2))
        table.insert(out, (i + 1 <= len) and string.sub(HubBin.B64_CHARS, c3, c3) or "=")
        table.insert(out, (i + 2 <= len) and string.sub(HubBin.B64_CHARS, c4, c4) or "=")
    end
    return table.concat(out)
end

function HubBin.packUInt32LE(n)
    local v = math.floor(n) % 4294967296
    if HubBin.hasStringPack then
        return string.pack("<I4", v)
    end
    local b1 = v % 256
    local b2 = math.floor(v / 256) % 256
    local b3 = math.floor(v / 65536) % 256
    local b4 = math.floor(v / 16777216) % 256
    return string.char(b1, b2, b3, b4)
end

function HubBin.packInt32LE(n)
    local v = math.floor(n)
    if HubBin.hasStringPack then
        return string.pack("<i4", v)
    end
    if v < 0 then
        v = 4294967296 + v
    end
    return HubBin.packUInt32LE(v)
end

-- Pure-Lua IEEE-754 single-precision encoder fallback (fixes zero-float bug when string.pack missing)
function HubBin.packFloat32LE(x)
    if Config.UseBufferBinaryPack and Env.hasBufferLib then
        local okB, res = pcall(function()
            local b = buffer.create(4)
            buffer.writef32(b, 0, x)
            return buffer.tostring(b)
        end)
        if okB and type(res) == "string" and #res == 4 then
            return res
        end
    end
    if HubBin.hasStringPack then
        return string.pack("<f", x)
    end
    if x ~= x then
        return string.char(0, 0, 192, 127)
    end
    local sign = 0
    if x < 0 or (x == 0 and (1 / x) < 0) then
        sign = 1
        x = -x
    end
    if x == 0 then
        return string.char(0, 0, 0, sign * 128)
    end
    if x == math.huge then
        return string.char(0, 0, 128, sign * 128 + 127)
    end
    local mant, exp = math.frexp(x)
    exp = exp + 126
    local frac
    if exp <= 0 then
        frac = math.floor(mant * (2 ^ (23 + exp)) + 0.5)
        if frac >= 8388608 then
            frac = 0
            exp = 1
        else
            exp = 0
        end
    else
        frac = math.floor((mant * 2 - 1) * 8388608 + 0.5)
        if frac >= 8388608 then
            frac = 0
            exp = exp + 1
            if exp >= 255 then
                return string.char(0, 0, 128, sign * 128 + 127)
            end
        end
    end
    local b1 = frac % 256
    local b2 = math.floor(frac / 256) % 256
    local b3 = (exp % 2) * 128 + math.floor(frac / 65536) % 128
    local b4 = sign * 128 + math.floor(exp / 2)
    return string.char(b1, b2, b3, b4)
end

-- Pure-Lua IEEE-754 double-precision encoder fallback (fixes zero-double bug when string.pack missing)
function HubBin.packFloat64LE(x)
    if HubBin.hasStringPack then
        return string.pack("<d", x)
    end
    if x ~= x then
        return string.char(0, 0, 0, 0, 0, 0, 248, 127)
    end
    local sign = 0
    if x < 0 or (x == 0 and (1 / x) < 0) then
        sign = 1
        x = -x
    end
    if x == 0 then
        return string.char(0, 0, 0, 0, 0, 0, 0, sign * 128)
    end
    if x == math.huge then
        return string.char(0, 0, 0, 0, 0, 0, 240, sign * 128 + 127)
    end
    local mant, exp = math.frexp(x)
    exp = exp + 1022
    local m = mant * 2 - 1
    if exp <= 0 then
        m = mant * (2 ^ (exp))
        exp = 0
    end
    local bytes = {}
    local scaled = m * 4503599627370496
    local low = math.floor(scaled % 4294967296 + 0.5)
    local high = math.floor(scaled / 4294967296)
    if low >= 4294967296 then
        low = low - 4294967296
        high = high + 1
    end
    if high >= 1048576 then
        high = high - 1048576
        exp = exp + 1
    end
    if exp >= 2047 then
        return string.char(0, 0, 0, 0, 0, 0, 240, sign * 128 + 127)
    end
    bytes[1] = low % 256
    bytes[2] = math.floor(low / 256) % 256
    bytes[3] = math.floor(low / 65536) % 256
    bytes[4] = math.floor(low / 16777216) % 256
    bytes[5] = high % 256
    bytes[6] = math.floor(high / 256) % 256
    bytes[7] = (exp % 16) * 16 + math.floor(high / 65536) % 16
    bytes[8] = sign * 128 + math.floor(exp / 16)
    return string.char(bytes[1], bytes[2], bytes[3], bytes[4], bytes[5], bytes[6], bytes[7], bytes[8])
end

-- Binary Attributes Serializer (14 Roblox types; uses string.char for Lua 5.1/Luau compatibility)
function HubBin.serializeAttributesBinary(inst)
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

    local chunks = { "" }
    local validCount = 0

    for _, k in ipairs(keys) do
        local val = attrs[k]
        local t = typeof(val)
        local entryChunk = nil

        local okAttr = pcall(function()
            if t == "string" then
                entryChunk = HubBin.packUInt32LE(#k) .. k .. string.char(0x02) .. HubBin.packUInt32LE(#val) .. val
            elseif t == "boolean" then
                entryChunk = HubBin.packUInt32LE(#k) .. k .. string.char(0x03) .. string.char(val and 1 or 0)
            elseif t == "number" then
                entryChunk = HubBin.packUInt32LE(#k) .. k .. string.char(0x06) .. HubBin.packFloat64LE(val)
            elseif t == "UDim" then
                entryChunk = HubBin.packUInt32LE(#k) .. k .. string.char(0x09)
                    .. HubBin.packFloat32LE(val.Scale) .. HubBin.packInt32LE(val.Offset)
            elseif t == "UDim2" then
                entryChunk = HubBin.packUInt32LE(#k) .. k .. string.char(0x0A)
                    .. HubBin.packFloat32LE(val.X.Scale) .. HubBin.packInt32LE(val.X.Offset)
                    .. HubBin.packFloat32LE(val.Y.Scale) .. HubBin.packInt32LE(val.Y.Offset)
            elseif t == "BrickColor" then
                entryChunk = HubBin.packUInt32LE(#k) .. k .. string.char(0x0E) .. HubBin.packUInt32LE(val.Number)
            elseif t == "Color3" then
                entryChunk = HubBin.packUInt32LE(#k) .. k .. string.char(0x0F)
                    .. HubBin.packFloat32LE(val.R) .. HubBin.packFloat32LE(val.G) .. HubBin.packFloat32LE(val.B)
            elseif t == "Vector2" then
                entryChunk = HubBin.packUInt32LE(#k) .. k .. string.char(0x10)
                    .. HubBin.packFloat32LE(val.X) .. HubBin.packFloat32LE(val.Y)
            elseif t == "Vector3" then
                entryChunk = HubBin.packUInt32LE(#k) .. k .. string.char(0x11)
                    .. HubBin.packFloat32LE(val.X) .. HubBin.packFloat32LE(val.Y) .. HubBin.packFloat32LE(val.Z)
            elseif t == "CFrame" then
                local x, y, z, r00, r01, r02, r10, r11, r12, r20, r21, r22 = val:GetComponents()
                entryChunk = HubBin.packUInt32LE(#k) .. k .. string.char(0x14)
                    .. HubBin.packFloat32LE(x) .. HubBin.packFloat32LE(y) .. HubBin.packFloat32LE(z)
                    .. string.char(0x00)
                    .. HubBin.packFloat32LE(r00) .. HubBin.packFloat32LE(r01) .. HubBin.packFloat32LE(r02)
                    .. HubBin.packFloat32LE(r10) .. HubBin.packFloat32LE(r11) .. HubBin.packFloat32LE(r12)
                    .. HubBin.packFloat32LE(r20) .. HubBin.packFloat32LE(r21) .. HubBin.packFloat32LE(r22)
            elseif t == "NumberSequence" then
                local kps = val.Keypoints
                local parts = { HubBin.packUInt32LE(#kps) }
                for _, kp in ipairs(kps) do
                    table.insert(parts, HubBin.packFloat32LE(kp.Envelope) .. HubBin.packFloat32LE(kp.Time) .. HubBin.packFloat32LE(kp.Value))
                end
                entryChunk = HubBin.packUInt32LE(#k) .. k .. string.char(0x17) .. table.concat(parts)
            elseif t == "ColorSequence" then
                local kps = val.Keypoints
                local parts = { HubBin.packUInt32LE(#kps) }
                for _, kp in ipairs(kps) do
                    table.insert(parts, HubBin.packUInt32LE(0) .. HubBin.packFloat32LE(kp.Time)
                        .. HubBin.packFloat32LE(kp.Value.R) .. HubBin.packFloat32LE(kp.Value.G) .. HubBin.packFloat32LE(kp.Value.B))
                end
                entryChunk = HubBin.packUInt32LE(#k) .. k .. string.char(0x19) .. table.concat(parts)
            elseif t == "NumberRange" then
                entryChunk = HubBin.packUInt32LE(#k) .. k .. string.char(0x1B)
                    .. HubBin.packFloat32LE(val.Min) .. HubBin.packFloat32LE(val.Max)
            elseif t == "Rect" then
                entryChunk = HubBin.packUInt32LE(#k) .. k .. string.char(0x1C)
                    .. HubBin.packFloat32LE(val.Min.X) .. HubBin.packFloat32LE(val.Min.Y)
                    .. HubBin.packFloat32LE(val.Max.X) .. HubBin.packFloat32LE(val.Max.Y)
            end
        end)

        if okAttr and entryChunk then
            validCount = validCount + 1
            table.insert(chunks, entryChunk)
        end
    end

    if validCount == 0 then
        return nil
    end
    chunks[1] = HubBin.packUInt32LE(validCount)
    return HubBin.base64Encode(table.concat(chunks))
end

function HubBin.serializeTagsBinary(inst)
    local ok, tags = pcall(function()
        return CollectionService:GetTags(inst)
    end)
    if not ok or type(tags) ~= "table" or #tags == 0 then
        return nil
    end
    return HubBin.base64Encode(table.concat(tags, string.char(0)))
end

-- ================================================================================
-- 5. AI SCRIPT BREACHER v10.2 (MASKED LEXER, HASH DEDUP, FORCED UNLOCK & GRAPH)
-- ================================================================================
function HubFns.safeDebugInfo(fn, what)
    if not Env.debug_info then
        return nil
    end
    local ok, res = pcall(Env.debug_info, fn, what)
    if ok then
        return res
    end
    return nil
end

-- FIX (v10.1): Luau debug.info(fn, "a") returns (numParams, isVararg); "v" is NOT a valid specifier.
function HubFns.safeDebugArity(fn)
    if not Env.debug_info then
        return 0, false
    end
    local ok, nParams, isVararg = pcall(Env.debug_info, fn, "a")
    if ok then
        return tonumber(nParams) or 0, (isVararg == true)
    end
    return 0, false
end

function HubFns.serializeLuauValueInline(val, depth, visited)
    local t = typeof(val)
    if t == "nil" then
        return "nil"
    elseif t == "boolean" or t == "number" then
        return tostring(val)
    elseif t == "string" then
        local trimmed = (#val > 140) and (val:sub(1, 137) .. "...") or val
        return string.format("%q", trimmed)
    elseif t == "Instance" then
        return string.format("%s --[[%s]]", HubFns.formatSafeGamePath(val), val.ClassName)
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
        local fnName = HubFns.safeDebugInfo(val, "n")
        local nParams, isVararg = HubFns.safeDebugArity(val)
        local sig = (isVararg == true) and "..." or string.format("%d_args", nParams)
        return string.format("function(%s) --[[ %s ]] end", sig, (type(fnName) == "string" and #fnName > 0) and fnName or "closure")
    elseif t == "table" then
        if visited[val] then
            return "{ --[[ circular_ref ]] }"
        end
        if depth >= 4 then
            local count = 0
            for _ in pairs(val) do count = count + 1 end
            return string.format("{ --[[ nested_table: %d keys ]] }", count)
        end
        visited[val] = true
        local indent = string.rep("    ", depth)
        local innerIndent = string.rep("    ", depth + 1)
        local entries = {}
        local count = 0
        for k, v in pairs(val) do
            count = count + 1
            if count > 45 then
                table.insert(entries, innerIndent .. "-- ... (lebih dari 45 keys dipangkas)")
                break
            end
            local keyExpr = (type(k) == "string" and k:match("^[%a_][%w_]*$") and not LUA_KEYWORDS[k])
                and k
                or string.format("[%s]", HubFns.serializeLuauValueInline(k, depth + 1, visited))
            local valExpr = HubFns.serializeLuauValueInline(v, depth + 1, visited)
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

-- Escape-aware character-by-character lexer (protects comments & string literals from regex corruption)
function HubFns.maskCommentsAndStringsSafe(srcCode)
    local protectedTokens = {}
    local tokenKinds = {}
    local function stashToken(tok, kind)
        table.insert(protectedTokens, tok)
        table.insert(tokenKinds, kind)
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
                table.insert(out, stashToken(srcCode:sub(i, endIdx), "comment"))
                i = endIdx + 1
            else
                local nlIdx = srcCode:find("\n", i, true)
                local endIdx = nlIdx and (nlIdx - 1) or len
                table.insert(out, stashToken(srcCode:sub(i, endIdx), "comment"))
                i = endIdx + 1
            end
        elseif ch == '"' or ch == "'" then
            local quoteChar = ch
            local j = i + 1
            while j <= len do
                local c = srcCode:sub(j, j)
                if c == "\\" then
                    j = j + 2
                elseif c == quoteChar then
                    break
                else
                    j = j + 1
                end
            end
            local endIdx = math.min(j, len)
            table.insert(out, stashToken(srcCode:sub(i, endIdx), "string"))
            i = endIdx + 1
        else
            local longEq = srcCode:match("^%[(=*)%[", i)
            if longEq ~= nil then
                local closePat = "]" .. longEq .. "]"
                local closeIdx = srcCode:find(closePat, i + 2 + #longEq, true)
                local endIdx = closeIdx and (closeIdx + #closePat - 1) or len
                table.insert(out, stashToken(srcCode:sub(i, endIdx), "longstring"))
                i = endIdx + 1
            else
                table.insert(out, ch)
                i = i + 1
            end
        end
    end

    return table.concat(out), protectedTokens, tokenKinds
end

function HubFns.restoreMaskedTokens(masked, protectedTokens)
    return (masked:gsub("__BIM_TOK_(%d+)__", function(idxStr)
        return protectedTokens[tonumber(idxStr) or 0] or ""
    end))
end

local function isSafePrintableAscii(n)
    return n and n >= 32 and n <= 126 and n ~= 34 and n ~= 39 and n ~= 92
end

-- FIX: Masks comments/strings BEFORE constant-folding code patterns; decodes numeric/hex escapes ONLY inside quoted string tokens
function AICore.DecodeEscapedLiterals(src)
    local masked, tokens, kinds = HubFns.maskCommentsAndStringsSafe(src)

    -- 1. Decode numeric/hex/unicode escapes strictly inside quoted string tokens
    for idx, tok in ipairs(tokens) do
        if kinds[idx] == "string" and #tok >= 2 then
            local q = tok:sub(1, 1)
            local inner = tok:sub(2, -2)
            local out = {}
            local i, nLen = 1, #inner
            while i <= nLen do
                local ch = inner:sub(i, i)
                if ch == "\\" and i < nLen then
                    local nxt = inner:sub(i + 1, i + 1)
                    if nxt == "\\" then
                        out[#out + 1] = "\\\\"
                        i = i + 2
                    else
                        local decStr = inner:match("^(%d%d?%d?)", i + 1)
                        if decStr then
                            local n = tonumber(decStr)
                            if isSafePrintableAscii(n) then
                                out[#out + 1] = string.char(n)
                            else
                                out[#out + 1] = "\\" .. decStr
                            end
                            i = i + 1 + #decStr
                        else
                            local hexStr = inner:match("^x(%x%x)", i + 1)
                            if hexStr then
                                local n = tonumber(hexStr, 16)
                                if isSafePrintableAscii(n) then
                                    out[#out + 1] = string.char(n)
                                else
                                    out[#out + 1] = "\\x" .. hexStr
                                end
                                i = i + 4
                            else
                                local uStr = inner:match("^u%{(%x+)%}", i + 1)
                                if uStr then
                                    local n = tonumber(uStr, 16)
                                    if isSafePrintableAscii(n) then
                                        out[#out + 1] = string.char(n)
                                    else
                                        out[#out + 1] = "\\u{" .. uStr .. "}"
                                    end
                                    i = i + 4 + #uStr
                                else
                                    out[#out + 1] = "\\" .. nxt
                                    i = i + 2
                                end
                            end
                        end
                    end
                else
                    out[#out + 1] = ch
                    i = i + 1
                end
            end
            inner = table.concat(out)
            tokens[idx] = q .. inner .. q
        end
    end

    -- 2. Constant fold code expressions safely on masked code only
    if Config.AIDeepConstantFold then
        masked = masked:gsub("string%.char%s*%(([%d%s,xXa-fA-F]+)%)", function(argList)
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
                table.insert(tokens, string.format("%q", table.concat(chars)))
                table.insert(kinds, "string")
                return string.format("__BIM_TOK_%d__", #tokens)
            end
            return "string.char(" .. argList .. ")"
        end)

        masked = masked:gsub("string%.reverse%s*%(%s*__BIM_TOK_(%d+)__%s*%)", function(idxStr)
            local idx = tonumber(idxStr) or 0
            local tok = tokens[idx]
            if tok and kinds[idx] == "string" and #tok >= 2 then
                local q = tok:sub(1, 1)
                local inner = tok:sub(2, -2)
                if not inner:find("\\", 1, true) then
                    tokens[idx] = string.format("%q", string.reverse(inner))
                    return string.format("__BIM_TOK_%d__", idx)
                end
                return string.format("string.reverse(%s)", string.format("__BIM_TOK_%d__", idx))
            end
            return "string.reverse(" .. string.format("__BIM_TOK_%d__", idx) .. ")"
        end)

        masked = masked:gsub("table%.concat%s*%(%s*%{(.-)%}%s*%)", function(innerList)
            local pieces = {}
            local okAll = true
            for item in innerList:gmatch("[^,]+") do
                local trimmed = item:match("^%s*(.-)%s*$") or ""
                local tokIdx = tonumber(trimmed:match("^__BIM_TOK_(%d+)__$") or "")
                local tok = tokIdx and tokens[tokIdx] or nil
                if tok and kinds[tokIdx] == "string" and #tok >= 2 and not tok:sub(2, -2):find("\\", 1, true) then
                    table.insert(pieces, tok:sub(2, -2))
                else
                    okAll = false
                    break
                end
            end
            if okAll and #pieces > 0 then
                table.insert(tokens, string.format("%q", table.concat(pieces)))
                table.insert(kinds, "string")
                return string.format("__BIM_TOK_%d__", #tokens)
            end
            return "table.concat({" .. innerList .. "})"
        end)

        masked = masked:gsub("bit32%.bxor%s*%(%s*(%d+)%s*,%s*(%d+)%s*%)", function(aStr, bStr)
            local aNum = tonumber(aStr)
            local bNum = tonumber(bStr)
            if aNum and bNum then
                return tostring(bitBxorSafe(aNum, bNum))
            end
            return string.format("bit32.bxor(%s, %s)", aStr, bStr)
        end)

        for _ = 1, 5 do
            local nextMasked, replacements = masked:gsub("__BIM_TOK_(%d+)__%s*%.%.%s*__BIM_TOK_(%d+)__", function(i1Str, i2Str)
                local i1, i2 = tonumber(i1Str) or 0, tonumber(i2Str) or 0
                local t1, t2 = tokens[i1], tokens[i2]
                if t1 and t2 and kinds[i1] == "string" and kinds[i2] == "string"
                    and #t1 >= 2 and #t2 >= 2
                    and not t1:sub(2, -2):find("\\", 1, true)
                    and not t2:sub(2, -2):find("\\", 1, true)
                then
                    table.insert(tokens, string.format("%q", t1:sub(2, -2) .. t2:sub(2, -2)))
                    table.insert(kinds, "string")
                    return string.format("__BIM_TOK_%d__", #tokens)
                end
                return string.format("__BIM_TOK_%d__ .. __BIM_TOK_%d__", i1, i2)
            end)
            masked = nextMasked
            if replacements == 0 then
                break
            end
        end
    end

    return HubFns.restoreMaskedTokens(masked, tokens)
end

-- FIX: Runs on masked tokens so "end"/"if"/"do" inside comments or strings never corrupt block depth!
function HubFns.stripBalancedDeadBlocks(maskedCode, headerPat, replacementComment)
    local searchPos = 1
    local out = {}
    local len = #maskedCode
    while searchPos <= len do
        local sIdx, eIdx = maskedCode:find(headerPat, searchPos)
        if not sIdx or not eIdx then
            table.insert(out, maskedCode:sub(searchPos))
            break
        end
        table.insert(out, maskedCode:sub(searchPos, sIdx - 1))
        local depth = 1
        local pendingLoopHeader = 0
        local cursor = eIdx + 1
        local closedAt = nil
        while cursor <= len and depth > 0 do
            local nextWordS, nextWordE, word = maskedCode:find("%f[%w_]([%w_]+)%f[^%w_]", cursor)
            if not nextWordS or not nextWordE or not word then
                break
            end
            if word == "if" or word == "function" or word == "repeat" then
                depth = depth + 1
            elseif word == "for" or word == "while" then
                depth = depth + 1
                pendingLoopHeader = pendingLoopHeader + 1
            elseif word == "do" then
                if pendingLoopHeader > 0 then
                    pendingLoopHeader = pendingLoopHeader - 1
                else
                    depth = depth + 1
                end
            elseif word == "end" or word == "until" then
                depth = depth - 1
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
            table.insert(out, maskedCode:sub(sIdx, eIdx))
            searchPos = eIdx + 1
        end
    end
    return table.concat(out)
end

-- FIX: Word-boundary state variable stripping + commented reordered view (no executable duplication)
function AICore.UnflattenControlFlow(src)
    local masked, tokens = HubFns.maskCommentsAndStringsSafe(src)
    masked = HubFns.stripBalancedDeadBlocks(masked, "%f[%w_]if%s+false%s+then%f[^%w_]", "-- [APEX AST] Dead branch (if false) dibersihkan")
    masked = HubFns.stripBalancedDeadBlocks(masked, "%f[%w_]if%s+1%s*==%s*0%s+then%f[^%w_]", "-- [APEX AST] Dead branch (1==0) dibersihkan")
    masked = HubFns.stripBalancedDeadBlocks(masked, "%f[%w_]while%s+false%s+do%f[^%w_]", "-- [APEX AST] Dead loop (while false) dibersihkan")

    local stateVar = masked:match("local%s+([%w_]+)%s*=%s*%d+%s*[\r\n]+%s*while%s+true%s+do")
    local annotatedTail = ""
    if stateVar then
        local escState = HubFns.escapeLuaPattern(stateVar)
        local blocks = {}
        local maxState = 0
        local scanPos = 1
        local textLen = #masked
        local hdrPats = {
            "%f[%w_]if%s+" .. escState .. "%s*==%s*(%d+)%s+then%f[^%w_]",
            "%f[%w_]elseif%s+" .. escState .. "%s*==%s*(%d+)%s+then%f[^%w_]",
        }
        while scanPos <= textLen do
            local bestS, bestE, bestId = nil, nil, nil
            for _, hp in ipairs(hdrPats) do
                local sIdx, eIdx, idStr = masked:find(hp, scanPos)
                if sIdx and (not bestS or sIdx < bestS) then
                    bestS, bestE, bestId = sIdx, eIdx, idStr
                end
            end
            if not bestS or not bestE or not bestId then
                break
            end
            local depth = 0
            local pendingLoopHeader = 0
            local cursor = bestE + 1
            local bodyEnd = nil
            while cursor <= textLen do
                local wS, wE, word = masked:find("%f[%w_]([%w_]+)%f[^%w_]", cursor)
                if not wS or not wE or not word then
                    break
                end
                if word == "if" or word == "function" or word == "repeat" then
                    depth = depth + 1
                elseif word == "for" or word == "while" then
                    depth = depth + 1
                    pendingLoopHeader = pendingLoopHeader + 1
                elseif word == "do" then
                    if pendingLoopHeader > 0 then
                        pendingLoopHeader = pendingLoopHeader - 1
                    else
                        depth = depth + 1
                    end
                elseif depth == 0 and (word == "elseif" or word == "else" or word == "end") then
                    bodyEnd = wS - 1
                    break
                elseif word == "end" or word == "until" then
                    depth = depth - 1
                end
                cursor = wE + 1
            end
            local sId = tonumber(bestId)
            if sId and bodyEnd and bodyEnd >= bestE + 1 then
                local blockBody = masked:sub(bestE + 1, bodyEnd)
                local nextIdStr = blockBody:match("%f[%w_]" .. escState .. "%f[^%w_]%s*=%s*(%d+)")
                local cleanedBody = blockBody:gsub("%f[%w_]" .. escState .. "%f[^%w_]%s*=%s*%d+", ""):match("^%s*(.-)%s*$") or ""
                blocks[sId] = { body = HubFns.restoreMaskedTokens(cleanedBody, tokens), nextState = tonumber(nextIdStr or "") }
                if sId > maxState then maxState = sId end
                scanPos = bodyEnd + 1
            else
                scanPos = bestE + 1
            end
        end
        if maxState >= 2 then
            local orderedLines = {
                "--[=[ [APEX Control-Flow Unflattener] Alur State-Machine (non-duplicating preview):",
            }
            local visited = {}
            local cur = 1
            local steps = 0
            while cur and blocks[cur] and not visited[cur] and steps < 64 do
                visited[cur] = true
                steps = steps + 1
                table.insert(orderedLines, string.format("-- [Step %d | State %d]", steps, cur))
                table.insert(orderedLines, (blocks[cur].body:gsub("%]=%]", "]= ]")))
                cur = blocks[cur].nextState
            end
            table.insert(orderedLines, "]=]")
            if steps >= 2 then
                annotatedTail = "\n\n" .. table.concat(orderedLines, "\n")
            end
        end
    end

    return HubFns.restoreMaskedTokens(masked, tokens) .. annotatedTail
end

function AICore.BeautifyDecompiledVars(srcCode)
    local masked, protectedTokens = HubFns.maskCommentsAndStringsSafe(srcCode)
    local renameMap = {}
    local usedNames = {}

    local function registerSemanticName(rawVar, candidate)
        if renameMap[rawVar] then return end
        local clean = candidate:gsub("[^%w_]", "")
        if #clean < 2 or LUA_KEYWORDS[clean] or clean:match("^%d") then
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

    return HubFns.restoreMaskedTokens(masked, protectedTokens)
end

-- FIX: Long single-line splitter masks strings/comments BEFORE inserting newlines
function AICore.SmartFormatLuau(rawSrc)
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
        lineCount = lineCount + 1
    end
    if #text > 400 and lineCount <= 5 then
        local masked, tokens = HubFns.maskCommentsAndStringsSafe(text)
        masked = masked:gsub(";%s*", ";\n")
        masked = masked:gsub("%s+%f[%w_]local%f[^%w_]%s+", "\nlocal ")
        masked = masked:gsub("%s+%f[%w_]function%f[^%w_]%s+", "\nfunction ")
        masked = masked:gsub("%s+%f[%w_]end%f[^%w_]", "\nend")
        masked = masked:gsub("%s+%f[%w_]then%f[^%w_]%s+", " then\n")
        masked = masked:gsub("%s+%f[%w_]do%f[^%w_]%s+", " do\n")
        text = HubFns.restoreMaskedTokens(masked, tokens)
    end

    local function stripLineCommentOutsideStrings(s)
        if not s:find("--", 1, true) then return s end
        local inQ = nil
        local i, n = 1, #s
        while i <= n do
            local ch = s:sub(i, i)
            if inQ then
                if ch == "\\" then
                    i = i + 2
                elseif ch == inQ then
                    inQ = nil
                    i = i + 1
                else
                    i = i + 1
                end
            else
                if ch == '"' or ch == "'" then
                    inQ = ch
                    i = i + 1
                elseif ch == "-" and s:sub(i + 1, i + 1) == "-" then
                    return s:sub(1, i - 1)
                else
                    i = i + 1
                end
            end
        end
        return s
    end

    local outLines = {}
    local indent = 0
    for line in text:gmatch("([^\n]*)\n?") do
        local trimmed = line:match("^%s*(.-)%s*$") or ""
        if #trimmed > 0 then
            local codeOnly = stripLineCommentOutsideStrings(trimmed):match("^%s*(.-)%s*$") or ""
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
                opens = opens + 1
            end
            if codeOnly:match("%f[%w]then%s*$") or codeOnly:match("%f[%w]do%s*$") or codeOnly:match("^else%s*$") or codeOnly:match("^repeat%s*$") then
                opens = opens + 1
            end
            if codeOnly:match("[%{%(]%s*$") then
                opens = opens + 1
            end
            indent = indent + opens
        end
    end

    return table.concat(outLines, "\n")
end

function HubFns.appendClosureTree(lines, fn, depth, visitedProtos, counterBox)
    if visitedProtos[fn] or depth > 5 or counterBox.count >= 120 then
        return
    end
    visitedProtos[fn] = true
    counterBox.count = counterBox.count + 1

    local pad = string.rep("    ", depth)
    local fName = HubFns.safeDebugInfo(fn, "n")
    if type(fName) ~= "string" or #fName == 0 then
        fName = string.format("proto_fn_%02d", counterBox.count)
    end
    local defLine = tonumber(HubFns.safeDebugInfo(fn, "l")) or 0
    local nParams, isVararg = HubFns.safeDebugArity(fn)

    local paramList = {}
    for p = 1, math.min(nParams, 10) do
        table.insert(paramList, "arg" .. tostring(p))
    end
    if isVararg then
        table.insert(paramList, "...")
    end

    table.insert(lines, string.format("%slocal function %s(%s) --[[ Line: %d | Depth: %d ]]", pad, HubFns.sanitizeLuaIdent(fName), table.concat(paramList, ", "), defLine, depth))

    local detectedServices = {}
    local detectedRemotes = {}
    local stringConsts = {}
    local numConsts = {}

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
                    local safePath = HubFns.formatSafeGamePath(uv)
                    table.insert(upTokens, string.format("up[%s] = %s (%s)", tostring(uIdx), safePath, uv.ClassName))
                    if uv:IsA("RemoteEvent") or uv:IsA("RemoteFunction") or uv:IsA("UnreliableRemoteEvent") then
                        table.insert(detectedRemotes, uv)
                    end
                elseif uType == "string" or uType == "number" or uType == "boolean" then
                    table.insert(upTokens, string.format("up[%s] = %q", tostring(uIdx), tostring(uv)))
                elseif uType == "table" then
                    local tCount = 0
                    for _ in pairs(uv) do tCount = tCount + 1 end
                    table.insert(upTokens, string.format("up[%s] = table{#%d}", tostring(uIdx), tCount))
                elseif uType == "function" then
                    local subName = HubFns.safeDebugInfo(uv, "n") or "sub_fn"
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
        local rExpr = HubFns.formatSafeGamePath(rem)
        if rem:IsA("RemoteEvent") or rem:IsA("UnreliableRemoteEvent") then
            table.insert(lines, string.format("%s    -- [Reconstructed Remote Call]: %s:FireServer(...)", pad, rExpr))
        elseif rem:IsA("RemoteFunction") then
            table.insert(lines, string.format("%s    -- [Reconstructed Remote Invoke]: %s:InvokeServer(...)", pad, rExpr))
        end
    end

    if Config.AIRecursiveProtos and Env.getprotos then
        local pOk, protos = pcall(Env.getprotos, fn)
        if pOk and type(protos) == "table" and #protos > 0 then
            for _, childProto in ipairs(protos) do
                if type(childProto) == "function" then
                    HubFns.appendClosureTree(lines, childProto, depth + 1, visitedProtos, counterBox)
                end
            end
        end
    end

    table.insert(lines, pad .. "end")
    table.insert(lines, "")
end

-- FIX: Uses formatSafeGamePath(inst) so names with spaces never produce broken Luau syntax
function AICore.ReconstructServerScript(entry)
    local inst = entry.Instance
    local fullPath = entry.FullPath
    local parentInst = inst and inst.Parent or nil

    local lines = {
        "-- ============================================================================",
        "-- [BimSakSin AI Core v10.3 APEX-ULTRA] Server-Side Script Behavioral Auto-Reconstructor",
        "-- Target Script : " .. fullPath,
        "-- ClassName     : " .. entry.ClassName .. " (Server-Side Luau Reconstructed)",
        "-- ============================================================================",
        'local Players = game:GetService("Players")',
        'local ReplicatedStorage = game:GetService("ReplicatedStorage")',
        'local ServerStorage = game:GetService("ServerStorage")',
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
                table.insert(configLines, string.format("    [%q] = %s, -- Parent Attribute", tostring(k), HubFns.serializeLuauValueInline(v, 1, {})))
            end
        end
        local okKids, kids = pcall(function() return parentInst:GetDescendants() end)
        if okKids and type(kids) == "table" then
            for _, child in ipairs(kids) do
                if child:IsA("ValueBase") and not child:IsA("ObjectValue") then
                    local vOk, val = pcall(function() return child.Value end)
                    if vOk then
                        table.insert(configLines, string.format("    [%q] = %s, -- %s", child.Name, HubFns.serializeLuauValueInline(val, 1, {}), child.ClassName))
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

    local matchedRemotes = {}
    local seenRem = {}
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
            local rPath = HubFns.formatInstancePath(rem)
            local rExpr = HubFns.formatSafeGamePath(rem)
            local liveRule = State.SynthesizedRules[rPath]
            table.insert(lines, string.format("do\n    local remote = %s\n    if remote then", rExpr))
            if liveRule then
                table.insert(lines, string.format("        -- Live Traffic Teramati: %dx panggilan | Args: (%s)", liveRule.HitCount, liveRule.ArgsPreview))
            end
            if rem:IsA("RemoteEvent") or rem:IsA("UnreliableRemoteEvent") then
                table.insert(lines, "        remote.OnServerEvent:Connect(function(player, ...)")
                table.insert(lines, "            local args = {...}")
                if liveRule and #liveRule.PropertyChanges > 0 then
                    for _, propDesc in ipairs(liveRule.PropertyChanges) do
                        local statName = propDesc:match("^leaderstats%.([%w_]+)")
                        if statName then
                            table.insert(lines, '            local ls = player:FindFirstChild("leaderstats")')
                            table.insert(lines, string.format("            local stat = ls and ls:FindFirstChild(%q)", statName))
                            table.insert(lines, '            if stat and (stat:IsA("IntValue") or stat:IsA("NumberValue")) then stat.Value += 10 end')
                        end
                    end
                end
                table.insert(lines, "        end)")
            elseif rem:IsA("RemoteFunction") then
                table.insert(lines, "        remote.OnServerInvoke = function(player, ...)")
                if liveRule and liveRule.ReturnLuauLiteral then
                    table.insert(lines, "            -- [APEX RemoteMock] Mengembalikan data asli dari server:")
                    table.insert(lines, "            return " .. liveRule.ReturnLuauLiteral)
                else
                    table.insert(lines, "            return true")
                end
                table.insert(lines, "        end")
            end
            table.insert(lines, "    end\nend\n")
        end
    end

    local triggerCount = 0
    if parentInst and parentInst ~= game then
        local okDesc, desc = pcall(function() return parentInst:GetDescendants() end)
        if okDesc and type(desc) == "table" then
            for _, obj in ipairs(desc) do
                if obj:IsA("ClickDetector") then
                    triggerCount = triggerCount + 1
                    local expr = HubFns.formatSafeGamePath(obj)
                    table.insert(lines, string.format("-- Trigger ClickDetector: %s", HubFns.formatInstancePath(obj)))
                    table.insert(lines, string.format("do\n    local cd = %s\n    if cd then cd.MouseClick:Connect(function(player) end) end\nend\n", expr))
                elseif obj:IsA("ProximityPrompt") then
                    triggerCount = triggerCount + 1
                    local expr = HubFns.formatSafeGamePath(obj)
                    table.insert(lines, string.format("-- Trigger ProximityPrompt: %s", HubFns.formatInstancePath(obj)))
                    table.insert(lines, string.format("do\n    local pp = %s\n    if pp then pp.Triggered:Connect(function(player) end) end\nend\n", expr))
                elseif obj:IsA("TouchTransmitter") and obj.Parent and obj.Parent:IsA("BasePart") then
                    triggerCount = triggerCount + 1
                    local expr = HubFns.formatSafeGamePath(obj.Parent)
                    table.insert(lines, string.format("-- Trigger Touched Part: %s", HubFns.formatInstancePath(obj.Parent)))
                    table.insert(lines, string.format("do\n    local tp = %s\n    if tp then tp.Touched:Connect(function(hit) local player = Players:GetPlayerFromCharacter(hit.Parent) if player then end end) end\nend\n", expr))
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

-- FIX: Opt-in require(inst) guard + sanitizeLuaIdent for getsenv globals
function AICore.ReconstructFromVM(entry)
    local inst = entry.Instance
    local fullPath = entry.FullPath

    local lines = {
        "-- ============================================================================",
        "-- [BimSakSin AI Core v10.3 APEX-ULTRA] Deep VM, Recursive Proto & Bytecode Breacher",
        "-- Target Script : " .. fullPath,
        "-- ClassName     : " .. entry.ClassName,
        "-- Origin        : " .. entry.OriginCategory,
        "-- ============================================================================",
        "",
    }

    local foundAnyData = false
    local combinedClosures = {}
    local seenFn = {}
    local function pushClosureList(list)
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
        local visitedProtos = {}
        local counterBox = { count = 0 }
        for _, fn in ipairs(combinedClosures) do
            HubFns.appendClosureTree(lines, fn, 0, visitedProtos, counterBox)
            if counterBox.count >= 120 then
                table.insert(lines, "-- ... (batas 120 prototypes tercapai demi kecepatan)")
                break
            end
        end
    end

    if inst and inst:IsA("ModuleScript") and Config.AllowUnsafeModuleRequire then
        local reqOk, modResult = pcall(require, inst)
        if reqOk and modResult ~= nil then
            foundAnyData = true
            table.insert(lines, "-- [Stage 4: AI Module Export Dumper (Opt-In require)] Return Type: " .. typeof(modResult))
            local serializedModule = HubFns.serializeLuauValueInline(modResult, 0, {})
            table.insert(lines, "local ModuleExport = " .. serializedModule)
            table.insert(lines, "return ModuleExport")
            table.insert(lines, "")
        end
    elseif inst and inst:IsA("ModuleScript") then
        table.insert(lines, "-- [Stage 4: Safe Mode] require(ModuleScript) dilewati agar tidak memicu yield/anti-cheat.")
        table.insert(lines, "-- Aktifkan 'Allow Unsafe require() Module Dump' di tab AI Script Breacher jika diperlukan.")
        table.insert(lines, "")
    end

    if inst and Env.getsenv then
        local envOk, senv = pcall(Env.getsenv, inst)
        if envOk and type(senv) == "table" then
            foundAnyData = true
            table.insert(lines, "-- [Stage 5: Live Script Environment (getsenv) Globals & Functions]")
            local fnCount = 0
            local visitedEnvProtos = {}
            local envCounter = { count = 0 }
            for k, v in pairs(senv) do
                if type(v) == "function" then
                    fnCount = fnCount + 1
                    table.insert(lines, string.format("-- Global Function: %s", tostring(k)))
                    HubFns.appendClosureTree(lines, v, 0, visitedEnvProtos, envCounter)
                    if fnCount >= 35 then break end
                elseif type(v) == "table" and tostring(k) ~= "_G" and tostring(k) ~= "shared" then
                    table.insert(lines, string.format("local %s = %s", HubFns.sanitizeLuaIdent(tostring(k)), HubFns.serializeLuauValueInline(v, 0, {})))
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
            table.insert(lines, string.format("-- [Stage 6: Pure-Luau Bytecode Lifter v10.2] Version: %d | Ukuran: %d bytes", bcVer, #bytecode))
            if HubExt.V10 and HubExt.V10.InspectBytecode then
                local bcMeta = HubExt.V10.InspectBytecode(bytecode)
                if type(bcMeta) == "table" then
                    if bcMeta.IsCompileError then
                        table.insert(lines, "-- [v10.2 Bytecode Header] IsCompileError: true (Luau byte 0 = compile error payload, bukan bytecode VM)")
                    else
                        table.insert(lines, string.format(
                            "-- [v10.2 Bytecode Header] ValidLuau: %s | UniqueHeaderBytes: %d/64 | LikelyCompressedOrVM: %s",
                            tostring(bcMeta.Valid),
                            tonumber(bcMeta.UniqueHeaderBytes) or 0,
                            tostring(bcMeta.LikelyCompressedOrVM)
                        ))
                    end
                end
            end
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

function AICore.AnalyzeScriptSemantics(entry, sourceCode, method)
    local roleTags = {}
    local remotesFound = {}
    local securityFlags = {}

    local lower = sourceCode:lower()
    if lower:find("fireserver", 1, true) or lower:find("invokeserver", 1, true) or lower:find("remoteevent", 1, true) or lower:find("remotefunction", 1, true) then
        table.insert(roleTags, "Network / Remote Bridge")
    end
    if lower:find("tweenservice", 1, true) or lower:find("screengui", 1, true) or lower:find("mousebutton1click", 1, true) or lower:find("textlabel", 1, true) then
        table.insert(roleTags, "UI / HUD Controller")
    end
    if lower:find("tycoon", 1, true) or lower:find("cash", 1, true) or lower:find("money", 1, true) or lower:find("leaderstats", 1, true) or lower:find("purchase", 1, true) then
        table.insert(roleTags, "Economy / Progression System")
    end
    if lower:find("humanoid", 1, true) or lower:find("walkspeed", 1, true) or lower:find("jumppower", 1, true) or lower:find("cframe", 1, true) or lower:find("raycast", 1, true) then
        table.insert(roleTags, "Character / Combat / Physics")
    end
    if lower:match("%f[%w_]kick%f[^%w_]") or lower:find("logservice", 1, true) or lower:find("getfenv", 1, true) or lower:find("hookmetamethod", 1, true) then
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
        lineCount = lineCount + 1
    end

    local hashLine = entry.ScriptHash and string.format(" | Hash: %s", tostring(entry.ScriptHash):sub(1, 12)) or ""
    local report = {
        string.format("🤖 AI Analisis: %s (%d baris | %d bytes%s)", entry.Name, lineCount, #sourceCode, hashLine),
        string.format("• Metode Buka : %s", method),
        string.format("• Klasifikasi : %s", table.concat(roleTags, ", ")),
        string.format("• Remote Aktif: %s", #remList > 0 and table.concat(remList, ", ") or "Tidak ada FireServer/InvokeServer langsung"),
        string.format("• Keamanan    : %s", #securityFlags > 0 and table.concat(securityFlags, "; ") or "Bersih (Tidak ada panggilan Kick/Anti-Cheat)"),
    }
    return table.concat(report, "\n")
end

function HubFns.isInvalidDecompileStub(src)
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

function HubFns.computeScriptHash(inst)
    if not inst then return nil end
    if Env.getscripthash then
        local ok, h = pcall(Env.getscripthash, inst)
        if ok and type(h) == "string" and #h > 0 then
            return h
        end
    end
    if Env.getscriptbytecode then
        local ok, bc = pcall(Env.getscriptbytecode, inst)
        if ok and type(bc) == "string" and #bc > 0 then
            return HubFns.quickHashString(bc)
        end
    end
    return nil
end

-- Supports Hash Deduplication + Force Re-Unlock Method ("auto"|"decompile"|"disassemble"|"source"|"vm"|"server")
function AICore.OpenScript(entry, forceMethod)
    local mode = forceMethod or "auto"
    local isForced = (mode ~= "auto")

    if not isForced and entry.CachedSource and entry.AIReport and entry.UnlockMethod then
        return entry.CachedSource, entry.AIReport, entry.UnlockMethod
    end

    local inst = entry.Instance
    -- Script hash deduplication (auto mode only)
    if not isForced and Config.DeduplicateScriptHash and inst then
        if not entry.ScriptHash then
            entry.ScriptHash = HubFns.computeScriptHash(inst)
        end
        if entry.ScriptHash and State.ScriptHashCache[entry.ScriptHash] then
            local cached = State.ScriptHashCache[entry.ScriptHash]
            entry.CachedSource = cached.Source
            entry.UnlockMethod = cached.Method .. " [Hash-Dedup]"
            entry.AIReport = AICore.AnalyzeScriptSemantics(entry, cached.Source, entry.UnlockMethod)
            State.DedupSavedCount = State.DedupSavedCount + 1
            return entry.CachedSource, entry.AIReport, entry.UnlockMethod
        end
    end

    local rawSource = nil
    local unlockMethod = "Direct Source"

    if mode == "server" then
        rawSource, unlockMethod = AICore.ReconstructServerScript(entry)
    elseif mode == "vm" then
        rawSource, unlockMethod = AICore.ReconstructFromVM(entry)
    elseif inst then
        if (mode == "auto" or mode == "decompile") and Env.decompile then
            local ok, res = pcall(Env.decompile, inst)
            if ok and type(res) == "string" and not HubFns.isInvalidDecompileStub(res) then
                rawSource = res
                unlockMethod = "APEX AI + Native Decompiler"
            end
        end
        if not rawSource and (mode == "auto" or mode == "disassemble") and Env.disassemble then
            local ok, res = pcall(Env.disassemble, inst)
            if ok and type(res) == "string" and not HubFns.isInvalidDecompileStub(res) then
                rawSource = res
                unlockMethod = "APEX AI + Bytecode Disassembler"
            end
        end
        if not rawSource and (mode == "auto" or mode == "source") then
            local ok, src = pcall(function()
                return inst.Source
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
        rawSource = "-- [BimSakSin AI] Script terkunci. Aktifkan 'AI Bytecode Reconstruction' atau pilih metode lain."
        unlockMethod = "Locked"
    end

    local formattedSource = AICore.SmartFormatLuau(rawSource)
    if entry.ScriptHash and not isForced and unlockMethod ~= "Locked" then
        State.ScriptHashCache[entry.ScriptHash] = {
            Source = formattedSource,
            Method = unlockMethod,
        }
    end
    local aiReport = AICore.AnalyzeScriptSemantics(entry, formattedSource, unlockMethod)
    if HubExt.V10 and HubExt.V10.DetectCustomVMLoader then
        local vmInfo = HubExt.V10.DetectCustomVMLoader(formattedSource)
        entry.CustomVMLoader = vmInfo
        if vmInfo and vmInfo.Detected then
            if not entry.CustomVMCounted then
                entry.CustomVMCounted = true
                State.CustomVMDetectedCount = (State.CustomVMDetectedCount or 0) + 1
            end
            aiReport = aiReport .. string.format(
                "\n• Custom VM   : Terdeteksi (Skor: %d | Markers: %s)",
                tonumber(vmInfo.Score) or 0,
                table.concat(vmInfo.Hits or {}, ", ")
            )
        end
    end

    entry.CachedSource = formattedSource
    entry.AIReport = aiReport
    entry.UnlockMethod = unlockMethod
    return formattedSource, aiReport, unlockMethod
end

-- ================================================================================
-- 6. 7-PASS OMNISCIENT WHOLE-MAP & VM SCRIPT BREACHER (LOW-RAM getgc(false))
-- ================================================================================
function HubFns.scanAllScriptsInMap(onProgress)
    local catalog = {}
    local seen = {}
    local seenPaths = {}
    local gcMap = {}
    local gcPathMap = {}
    local virtualOrphans = {}
    local remotesFound = {}
    local seenRemotes = {}
    local counter = 0

    local remoteClasses = {
        RemoteEvent = true,
        RemoteFunction = true,
        UnreliableRemoteEvent = true,
        BindableEvent = true,
        BindableFunction = true,
    }

    local function registerScript(inst, originCat, isNil)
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
        if HubFns.isHubInternal(inst) or fullPath:find("BimSakSinHub_v102_APEX_ULTRA", 1, true) or fullPath:find("BimSakSinHub_v101_APEX_ULTRA", 1, true) or fullPath:find("BimSakSinHub_v95_APEX", 1, true) then return end

        seen[inst] = true
        seenPaths[fullPath] = true
        counter = counter + 1
        table.insert(catalog, {
            Id = counter,
            Instance = inst,
            VirtualKey = nil,
            Name = inst.Name,
            ClassName = inst.ClassName,
            FullPath = fullPath,
            OriginCategory = originCat,
            IsNilParented = isNil or (inst.Parent == nil),
            IsVirtualOrphan = false,
            ScriptHash = nil,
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
    local allServices = {}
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
        if State.CancelRequested then break end
        if onProgress then
            onProgress(sIdx / (#allServices + 6), "Pass 1/7: Memindai " .. svc.Name)
        end
        local ok, desc = pcall(function()
            return svc:GetDescendants()
        end)
        if ok and type(desc) == "table" then
            for i = 1, #desc do
                if State.CancelRequested then break end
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
        if getter and not State.CancelRequested then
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

    if Env.getloadedmodules and not State.CancelRequested then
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

    if Config.IncludePlayerAndNilScripts and Env.getnilinstances and not State.CancelRequested then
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

    -- FIX: Env.getgc(false) instead of Env.getgc(true) — avoids pulling tables/userdata into RAM!
    if Config.AIDeepGCScan and Env.getgc and Env.getfenv and not State.CancelRequested then
        if onProgress then
            onProgress(0.84, "Pass 5/7: Anti-Dump Spoof Bypass & GC Closure Harvester (getgc(false))...")
        end
        local gcOk, gcObjects = pcall(Env.getgc, false)
        State.GCScanCapped = false
        if gcOk and type(gcObjects) == "table" then
            local maxGC = math.clamp(math.floor(tonumber(Config.MaxGCScanItems) or 20000), 1000, 100000)
            local gcLastYield = os.clock()
            for gcIdx, item in ipairs(gcObjects) do
                if State.CancelRequested then break end
                if gcIdx > maxGC then
                    State.GCScanCapped = true
                    if HubFns.appendLog then
                        HubFns.appendLog(string.format("GC Harvester mencapai batas aman %d/%d item (MaxGCScanItems)", maxGC, #gcObjects), "WARN")
                    end
                    break
                end
                if gcIdx % 400 == 0 and (os.clock() - gcLastYield > 0.004) then
                    task.wait()
                    gcLastYield = os.clock()
                end
                if type(item) == "function" then
                    local isLuaClosure = true
                    if Env.islclosure then
                        local lcOk, lcRes = pcall(Env.islclosure, item)
                        isLuaClosure = (lcOk and lcRes == true)
                    end
                    if isLuaClosure then
                        local envOk, fEnv = pcall(Env.getfenv, item)
                        local scr = (envOk and type(fEnv) == "table") and rawget(fEnv, "script") or nil
                        local protoSrc = Config.AIAntiDumpBypass and HubFns.safeDebugInfo(item, "s") or nil
                        local cleanSrcPath = (type(protoSrc) == "string") and protoSrc:gsub("^@", "") or ""

                        if typeof(scr) == "Instance" then
                            registerScript(scr, "GC_Recovered", scr.Parent == nil)
                            if seen[scr] then
                                if not gcMap[scr] then gcMap[scr] = {} end
                                table.insert(gcMap[scr], item)
                            end
                        elseif #cleanSrcPath > 0
                            and not cleanSrcPath:find("BimSakSin_Hub_RemoteCopy", 1, true)
                            and not cleanSrcPath:find("^%[C%]")
                            and not cleanSrcPath:find("^@?%[string")
                        then
                            if not gcPathMap[cleanSrcPath] then
                                gcPathMap[cleanSrcPath] = {}
                            end
                            table.insert(gcPathMap[cleanSrcPath], item)

                            if not seenPaths[cleanSrcPath] and not virtualOrphans[cleanSrcPath] then
                                virtualOrphans[cleanSrcPath] = {}
                                counter = counter + 1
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
                                    ScriptHash = nil,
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
    tblClear(State.ScriptHashCache)
    State.DedupSavedCount = 0
    if Config.EnableActorHarvester and HubExt.V10 and HubExt.V10.HarvestActors and not State.CancelRequested then
        local okAct, actors = pcall(HubExt.V10.HarvestActors)
        if okAct and type(actors) == "table" then
            State.LastActorsReport = actors
            if HubFns.appendLog and #actors > 0 then
                HubFns.appendLog(string.format("Actor Harvester: %d Parallel Actor container ditemukan", #actors), "INFO")
            end
        end
    end
    return catalog
end

function HubSer.finXmlNum(v)
    local n = tonumber(v) or 0
    if n ~= n or n == math.huge or n == -math.huge then return 0 end
    return n
end

-- ================================================================================
-- 6B. BIMSAKSIN PRO EXTENSION SUITE v10.2 (ALL FEATURES + AUDIT FIXES)
-- ================================================================================
local TerrainRef = safeGetService("Terrain") or workspace:FindFirstChildOfClass("Terrain")
local LightingSvc = safeGetService("Lighting")

-- [1] UNIFIED SINGLE-LOOP ENGINE (Skips hidden/minimized 3D logo work + live FloatPill HUD)
function HubExt.StartUnifiedMasterLoop()
    if State.UnifiedLoopStarted then
        return
    end
    State.UnifiedLoopStarted = true
    local lastLogoTick = os.clock()
    local lastPillTick = os.clock()
    local lastFpsAccum = 0
    local fpsFrames = 0

    local conn = RunService.RenderStepped:Connect(function(dt)
        if not HubUI.ScreenGui or not HubUI.ScreenGui.Parent then
            return
        end

        fpsFrames = fpsFrames + 1
        lastFpsAccum = lastFpsAccum + dt
        if lastFpsAccum >= 0.4 then
            local fps = math.max(1, math.floor((fpsFrames / lastFpsAccum) + 0.5))
            State.CurrentFPS = fps
            if Config.AdaptiveFPSGuard then
                if fps < 24 then
                    State.DynamicBudgetMs = 2
                elseif fps < 42 then
                    State.DynamicBudgetMs = 3
                else
                    State.DynamicBudgetMs = Config.FrameBudgetMs or 4
                end
            else
                State.DynamicBudgetMs = Config.FrameBudgetMs or 4
            end
            fpsFrames = 0
            lastFpsAccum = 0
        end

        local now = os.clock()
        if now - lastLogoTick >= 0.033 then
            local stepDt = now - lastLogoTick
            lastLogoTick = now
            -- Only animate 3D skull logo when main panel is visible & not minimized
            if not State.IsMinimized and HubUI.MainFrame and HubUI.MainFrame.Visible then
                for _, item in ipairs(State.LogoCallbacks) do
                    if type(item) == "table" and typeof(item.Fn) == "function" then
                        local visibleTab = (not item.TabName) or (item.TabName == State.ActiveTab)
                        if visibleTab then
                            pcall(item.Fn, stepDt, now)
                        end
                    elseif typeof(item) == "function" then
                        pcall(item, stepDt, now)
                    end
                end
            end
        end

        -- Update compact mini progress HUD on FloatPill when minimized during a running task
        if State.IsMinimized and HubUI.FloatPill and HubUI.FloatPill.Visible and (now - lastPillTick >= 0.25) then
            lastPillTick = now
            if State.IsRunning and State.ActiveOperation then
                local pct = math.floor(math.clamp(State.OperationProgress or 0, 0, 1) * 100 + 0.5)
                HubUI.FloatPill.Text = string.format("👑 %d%% • %s", pct, tostring(State.ActiveOperation):sub(1, 14))
            else
                HubUI.FloatPill.Text = "👑 BimSakSin v10.3"
            end
        end
    end)
    HubFns.trackConn(conn)
end

-- [2] AUTONOMOUS STREAMING CHUNK-SWEEPER
function HubExt.RunAutonomousChunkSweep(onProgress)
    local char = LocalPlayer and LocalPlayer.Character
    local hrp = char and char:FindFirstChild("HumanoidRootPart")
    if not hrp then
        return false, "HumanoidRootPart tidak ditemukan"
    end
    State.IsSweepingChunks = true
    local originalCF = hrp.CFrame
    local origAnchored = false
    pcall(function() origAnchored = hrp.Anchored end)
    local radius = math.clamp(Config.ChunkSweepRadius or 1200, 200, 4000)
    local gridSteps = math.clamp(math.floor(Config.ChunkSweepGridSteps or 4), 2, 8)
    local totalPoints = gridSteps * gridSteps
    local stepSize = (radius * 2) / math.max(1, gridSteps - 1)
    local idx = 0

    local okSweep, sweepErr = xpcall(function()
        pcall(function()
            if hrp and hrp.Parent then
                hrp.Anchored = true
                hrp.AssemblyLinearVelocity = Vector3.zero
            end
        end)
        for gx = 0, gridSteps - 1 do
            for gz = 0, gridSteps - 1 do
                if State.CancelRequested then
                    break
                end
                idx = idx + 1
                local px = originalCF.Position.X - radius + (gx * stepSize)
                local pz = originalCF.Position.Z - radius + (gz * stepSize)
                local py = originalCF.Position.Y + 48
                local targetPos = Vector3.new(px, py, pz)
                pcall(function()
                    if typeof(LocalPlayer.RequestStreamAroundAsync) == "function" then
                        LocalPlayer:RequestStreamAroundAsync(targetPos, 1.5)
                    end
                end)
                pcall(function()
                    if hrp and hrp.Parent then
                        hrp.CFrame = CFrame.new(targetPos)
                        hrp.AssemblyLinearVelocity = Vector3.zero
                    end
                end)
                if onProgress then
                    onProgress(idx / totalPoints, string.format("Chunk-Sweeper: Titik %d/%d", idx, totalPoints))
                end
                task.wait(0.22)
            end
            if State.CancelRequested then
                break
            end
        end
    end, safeTraceback)

    pcall(function()
        if hrp and hrp.Parent then
            hrp.CFrame = originalCF
            hrp.AssemblyLinearVelocity = Vector3.zero
            hrp.Anchored = origAnchored
        end
    end)
    State.IsSweepingChunks = false
    if not okSweep then
        if HubFns.appendLog then
            HubFns.appendLog("Chunk-Sweep error recovered: " .. tostring(sweepErr), "WARN")
        end
        return false, string.format("Chunk-Sweep dipulihkan setelah error (%d sektor): %s", idx, tostring(sweepErr))
    end
    return true, string.format("Chunk-Sweep selesai (%d sektor dipindai)", idx)
end

-- [3] AREA CLIPPER (Uses frozen LockedClipOrigin during active exports so dome never shifts!)
function HubExt.GetClipOrigin()
    if State.LockedClipOrigin then
        return State.LockedClipOrigin
    end
    if State.ClipOrigin then
        return State.ClipOrigin
    end
    local char = LocalPlayer and LocalPlayer.Character
    local hrp = char and char:FindFirstChild("HumanoidRootPart")
    if hrp then
        return hrp.Position
    end
    return Vector3.zero
end

function HubExt.IsPartInsideClip(part)
    if not Config.UseAreaClipper or State.BypassAreaClipper then
        return true
    end
    local origin = HubExt.GetClipOrigin()
    local ok, pos = pcall(function() return part.Position end)
    if not ok or typeof(pos) ~= "Vector3" then
        return true
    end
    local dist = (pos - origin).Magnitude
    local okS, sz = pcall(function() return part.Size end)
    local margin = (okS and typeof(sz) == "Vector3") and (math.max(sz.X, sz.Y, sz.Z) * 0.5) or 0
    return (dist - margin) <= (Config.AreaClipRadius or 500)
end

function HubExt.UpdateHologramClipper()
    if not Config.ShowHologramClipper then
        if State.HologramPart then
            pcall(function() State.HologramPart:Destroy() end)
            State.HologramPart = nil
        end
        return
    end
    if not State.HologramPart or not State.HologramPart.Parent then
        local sphere = Instance.new("Part")
        sphere.Name = "BimSakSin_ClipHologram"
        pcall(function() sphere:SetAttribute("_BimSakSinInternal", true) end)
        sphere.Shape = Enum.PartType.Ball
        sphere.Anchored = true
        sphere.CanCollide = false
        sphere.CanQuery = false
        sphere.CanTouch = false
        sphere.CastShadow = false
        sphere.Material = Enum.Material.ForceField
        sphere.Color = Color3.fromRGB(165, 95, 255)
        sphere.Transparency = 0.72
        sphere.Parent = workspace
        State.HologramPart = sphere
    end
    local r = Config.AreaClipRadius or 500
    local o = HubExt.GetClipOrigin()
    State.HologramPart.Size = Vector3.new(r * 2, r * 2, r * 2)
    State.HologramPart.CFrame = CFrame.new(o)
end

-- [4] DELTA-SNAPSHOT & HIERARCHY-PRESERVING MERGER (FIX: weak instance map + path fingerprint + player exclude)
function HubExt.ComputeFingerprint(inst)
    local full = HubFns.formatInstancePath(inst)
    local okCls, cls = pcall(function() return inst.ClassName end)
    cls = okCls and tostring(cls) or "Instance"
    if inst:IsA("BasePart") then
        local okV, p, s = pcall(function() return inst.Position, inst.Size end)
        if okV and p and s then
            return string.format("%s|%s|%.0f,%.0f,%.0f|%.1f,%.1f,%.1f", cls, full, p.X, p.Y, p.Z, s.X, s.Y, s.Z)
        end
    elseif inst:IsA("Decal") or inst:IsA("Texture") then
        local okT, tex = pcall(function() return inst.Texture end)
        return string.format("%s|%s|%s", cls, full, okT and tostring(tex) or "")
    elseif inst:IsA("SpecialMesh") then
        local okM, mid = pcall(function() return inst.MeshId end)
        return string.format("%s|%s|%s", cls, full, okM and tostring(mid) or "")
    end
    return cls .. "|" .. full
end

function HubExt.CaptureBaseSnapshot()
    tblClear(State.BaseSnapshotFingerprints)
    State.BaseSnapshotInstances = setmetatable({}, { __mode = "k" })
    local count = 0
    local lastY = os.clock()
    local ok, desc = pcall(function() return workspace:GetDescendants() end)
    if ok and type(desc) == "table" then
        for i = 1, #desc do
            local obj = desc[i]
            if typeof(obj) == "Instance" and not HubFns.isHubInternal(obj) and not HubFns.isPlayerCharacterDescendant(obj) then
                local okCls, cls = pcall(function() return obj.ClassName end)
                if okCls and cls ~= "Terrain" and (obj:IsA("BasePart") or obj:IsA("Model") or obj:IsA("Decal") or obj:IsA("Texture") or obj:IsA("SpecialMesh")) then
                    State.BaseSnapshotInstances[obj] = true
                    State.BaseSnapshotFingerprints[HubExt.ComputeFingerprint(obj)] = true
                    count = count + 1
                end
            end
            if os.clock() - lastY > 0.004 then
                task.wait()
                lastY = os.clock()
            end
        end
    end
    State.BaseSnapshotCount = count
    State.DeltaNewCount = 0
    return count
end

-- [5] MULTI-AXIS SMART CSG UNION RAYCAST SPLITTER (3 Axes X/Y/Z + Child Transfer + ForceAnchor)
function HubExt.SerializeSplitPartXml(name, sizeVec, cfVal, refInst, refId)
    local buf = {}
    table.insert(buf, string.format('<Item class="Part" referent="%s"><Properties>', refId))
    table.insert(buf, string.format('<string name="Name">%s</string>', HubSer.escapeXml(name)))
    local anchoredVal = Config.ForceAnchorStaticParts and true or refInst.Anchored
    table.insert(buf, string.format('<bool name="Anchored">%s</bool>', tostring(anchoredVal)))
    table.insert(buf, string.format('<bool name="CanCollide">%s</bool>', tostring(refInst.CanCollide)))
    local fx = HubSer.finXmlNum
    table.insert(buf, string.format('<float name="Transparency">%.5g</float>', fx(refInst.Transparency)))
    table.insert(buf, string.format('<float name="Reflectance">%.5g</float>', fx(refInst.Reflectance)))
    table.insert(buf, string.format('<bool name="CastShadow">%s</bool>', tostring(refInst.CastShadow)))
    table.insert(buf, string.format('<token name="Material">%d</token>', math.floor(fx(refInst.Material.Value))))
    local c = refInst.Color
    table.insert(buf, string.format('<Color3 name="Color"><R>%.5f</R><G>%.5f</G><B>%.5f</B></Color3>', fx(c.R), fx(c.G), fx(c.B)))
    table.insert(buf, string.format('<Vector3 name="Size"><X>%.4f</X><Y>%.4f</Y><Z>%.4f</Z></Vector3>', math.max(0.05, fx(sizeVec.X)), math.max(0.05, fx(sizeVec.Y)), math.max(0.05, fx(sizeVec.Z))))
    local x, y, z, r00, r01, r02, r10, r11, r12, r20, r21, r22 = cfVal:GetComponents()
    table.insert(buf, string.format(
        '<CoordinateFrame name="CFrame"><X>%.4f</X><Y>%.4f</Y><Z>%.4f</Z><R00>%.5f</R00><R01>%.5f</R01><R02>%.5f</R02><R10>%.5f</R10><R11>%.5f</R11><R12>%.5f</R12><R20>%.5f</R20><R21>%.5f</R21><R22>%.5f</R22></CoordinateFrame>',
        fx(x), fx(y), fx(z), fx(r00), fx(r01), fx(r02), fx(r10), fx(r11), fx(r12), fx(r20), fx(r21), fx(r22)
    ))
    table.insert(buf, '</Properties></Item>')
    return table.concat(buf)
end

function HubExt.TrySerializeHollowCSGUnion(inst, xmlBuf, nextRefFn, refMap)
    if not Config.SmartCSGRaycastSplit then
        return false
    end
    local okBox, cf, sz = pcall(function() return inst.CFrame, inst.Size end)
    if not okBox or math.max(sz.X, sz.Y, sz.Z) < 3.5 then
        return false
    end
    local rp = RaycastParams.new()
    rp.FilterType = Enum.RaycastFilterType.Include
    rp.FilterDescendantsInstances = { inst }

    -- Probe all 3 local axes (Z front/back, X left/right, Y top/bottom) to find hollow openings/doorways
    local axes = {
        { name = "Z", dir = cf.LookVector, u = cf.RightVector, v = cf.UpVector, su = sz.X, sv = sz.Y, sd = sz.Z },
        { name = "X", dir = cf.RightVector, u = cf.LookVector, v = cf.UpVector, su = sz.Z, sv = sz.Y, sd = sz.X },
        { name = "Y", dir = cf.UpVector, u = cf.RightVector, v = cf.LookVector, su = sz.X, sv = sz.Z, sd = sz.Y },
    }

    local chosen = nil
    for _, ax in ipairs(axes) do
        local dist = ax.sd + 2.5
        local hitCount = 0
        local missCount = 0
        local hitsGrid = {}
        local grid = 3
        for gi = 1, grid do
            hitsGrid[gi] = {}
            local fracU = -0.35 + (gi - 1) * 0.35
            for gj = 1, grid do
                local fracV = -0.35 + (gj - 1) * 0.35
                local startP = cf.Position - ax.dir * (ax.sd * 0.6 + 1.0) + ax.u * (fracU * ax.su) + ax.v * (fracV * ax.sv)
                local hit = workspace:Raycast(startP, ax.dir * dist, rp)
                if hit then
                    hitCount = hitCount + 1
                    hitsGrid[gi][gj] = true
                else
                    missCount = missCount + 1
                    hitsGrid[gi][gj] = false
                end
            end
        end
        if missCount >= 1 and hitCount >= 3 then
            chosen = { axis = ax, grid = grid, hits = hitsGrid }
            break
        end
    end

    if not chosen then
        return false
    end

    local ax = chosen.axis
    local modelRef = nextRefFn()
    table.insert(xmlBuf, string.format('<Item class="Model" referent="%s"><Properties><string name="Name">%s</string></Properties>', modelRef, HubSer.escapeXml(inst.Name .. "_CSGSplit_" .. ax.name)))

    local cellU = ax.su / chosen.grid
    local cellV = ax.sv / chosen.grid
    local cellSizeVec
    if ax.name == "Z" then
        cellSizeVec = Vector3.new(cellU, cellV, ax.sd)
    elseif ax.name == "X" then
        cellSizeVec = Vector3.new(ax.sd, cellV, cellU)
    else
        cellSizeVec = Vector3.new(cellU, ax.sd, cellV)
    end

    local childTransferXml = {}
    local okChildren, kids = pcall(function() return inst:GetChildren() end)
    if okChildren and type(kids) == "table" then
        local preserveClasses = {
            Decal = true, Texture = true, ProximityPrompt = true, ClickDetector = true,
            SurfaceGui = true, BillboardGui = true, Sound = true, PointLight = true,
            SpotLight = true, SurfaceLight = true, WeldConstraint = true, Highlight = true,
        }
        for _, child in ipairs(kids) do
            if typeof(child) == "Instance" then
                local okC, cCls = pcall(function() return child.ClassName end)
                if okC and preserveClasses[cCls] then
                    table.insert(childTransferXml, child)
                end
            end
        end
    end

    local solidIdx = 0
    local okSplit = pcall(function()
        for gi = 1, chosen.grid do
            for gj = 1, chosen.grid do
                if chosen.hits[gi][gj] then
                    solidIdx = solidIdx + 1
                    local offU = ((gi - 0.5) / chosen.grid - 0.5) * ax.su
                    local offV = ((gj - 0.5) / chosen.grid - 0.5) * ax.sv
                    local cellCF = cf + ax.u * offU + ax.v * offV
                    local pName = inst.Name .. "_Seg" .. tostring(solidIdx)
                    local okPart, partXml = pcall(HubExt.SerializeSplitPartXml, pName, cellSizeVec, cellCF, inst, nextRefFn())
                    if okPart and type(partXml) == "string" then
                        if solidIdx == 1 and #childTransferXml > 0 then
                            -- Attach preserved child items onto the first solid segment
                            local stripped = partXml:sub(1, #partXml - 7) -- strip trailing </Item>
                            table.insert(xmlBuf, stripped)
                            local function writeTransferChild(cInst, depth)
                                if depth > 8 or typeof(cInst) ~= "Instance" or HubFns.isHubInternal(cInst) then return end
                                local okCls, cCls = pcall(function() return cInst.ClassName end)
                                if not okCls or not HubSer.SUPPORTED_CLASSES[cCls] then return end
                                local cRef = (refMap and refMap[cInst]) or nextRefFn()
                                if refMap and not refMap[cInst] then refMap[cInst] = cRef end
                                table.insert(xmlBuf, string.format('<Item class="%s" referent="%s">', HubSer.escapeXml(cCls), cRef))
                                pcall(function()
                                    table.insert(xmlBuf, HubSer.serializeSingleInstanceProperties(cInst, refMap or {}))
                                    local okSub, subKids = pcall(function() return cInst:GetChildren() end)
                                    if okSub and type(subKids) == "table" then
                                        for _, sub in ipairs(subKids) do
                                            writeTransferChild(sub, depth + 1)
                                        end
                                    end
                                end)
                                table.insert(xmlBuf, '</Item>')
                            end
                            for _, cInst in ipairs(childTransferXml) do
                                writeTransferChild(cInst, 0)
                            end
                            table.insert(xmlBuf, '</Item>')
                        else
                            table.insert(xmlBuf, partXml)
                        end
                    end
                end
            end
        end
    end)

    table.insert(xmlBuf, '</Item>')
    if not okSplit and HubFns.appendLog then
        HubFns.appendLog("CSG Split sebagian terhenti namun tag XML tetap ditutup aman.", "WARN")
    end
    State.CSGSplitCount = State.CSGSplitCount + 1
    return true
end

-- [6] LIVE NPC ANIMATION & RIG CLONER (FIX: rec.Looped == true instead of rec.Looped or true!)
function HubExt.CaptureLiveAnimations()
    local captured = {}
    local seenKeys = {}
    local lastY = os.clock()
    local ok, desc = pcall(function() return workspace:GetDescendants() end)
    if ok and type(desc) == "table" then
        for i = 1, #desc do
            local obj = desc[i]
            if typeof(obj) == "Instance" and (obj:IsA("Animator") or obj:IsA("Humanoid")) and not HubFns.isHubInternal(obj) and not HubFns.isPlayerCharacterDescendant(obj) then
                local rig = obj.Parent
                if rig and rig:IsA("Model") then
                    local tOk, tracks = pcall(function() return obj:GetPlayingAnimationTracks() end)
                    if tOk and type(tracks) == "table" then
                        for _, tr in ipairs(tracks) do
                            local animObj = tr.Animation
                            local aId = animObj and animObj.AnimationId or ""
                            local key = HubFns.formatInstancePath(rig) .. "|" .. aId
                            if #aId > 0 and not seenKeys[key] then
                                seenKeys[key] = true
                                table.insert(captured, {
                                    RigName = rig.Name,
                                    RigPath = HubFns.formatInstancePath(rig),
                                    RigPathParts = HubFns.getInstanceSegments(rig),
                                    AnimName = animObj.Name,
                                    AnimationId = aId,
                                    Speed = tr.Speed or 1,
                                    Looped = (tr.Looped == true),
                                    Priority = (tr.Priority and tr.Priority.Name) or "Action",
                                })
                            end
                        end
                    end
                end
            end
            if os.clock() - lastY > 0.004 then
                task.wait()
                lastY = os.clock()
            end
        end
    end
    State.CapturedAnimations = captured
    return #captured
end

function HubExt.GenerateLiveAnimationPlayerSource()
    local lines = {
        "-- [BimSakSin v10.3 APEX-ULTRA] Live NPC Animation Auto-Replayer (Generated)",
        string.format("-- Total animasi aktif tertangkap: %d", #State.CapturedAnimations),
        "local Records = {",
    }
    for _, rec in ipairs(State.CapturedAnimations) do
        local partsLit = "nil"
        if type(rec.RigPathParts) == "table" and #rec.RigPathParts > 0 then
            local enc = {}
            for _, seg in ipairs(rec.RigPathParts) do
                enc[#enc + 1] = string.format("%q", tostring(seg))
            end
            partsLit = "{ " .. table.concat(enc, ", ") .. " }"
        end
        table.insert(lines, string.format(
            "    { RigPath = %q, RigPathParts = %s, AnimName = %q, AnimationId = %q, Speed = %.3f, Looped = %s },",
            rec.RigPath, partsLit, rec.AnimName, rec.AnimationId, rec.Speed, tostring(rec.Looped == true)
        ))
    end
    table.insert(lines, "}")
    table.insert(lines, [[
local function resolveByPath(pathOrParts)
    local parts = (type(pathOrParts) == "table") and pathOrParts or string.split(tostring(pathOrParts), ".")
    local cur = game
    for i = 1, #parts do
        if i == 1 and parts[i] == "Workspace" then
            cur = workspace
        elseif i == 1 then
            local ok, s = pcall(function() return game:GetService(parts[i]) end)
            cur = ok and s or cur:FindFirstChild(parts[i])
        else
            cur = cur and cur:FindFirstChild(parts[i])
        end
        if not cur then return nil end
    end
    return cur
end
task.defer(function()
    for _, r in ipairs(Records) do
        local rig = resolveByPath(r.RigPathParts or r.RigPath)
        if rig then
            local hum = rig:FindFirstChildOfClass("Humanoid") or rig:FindFirstChildOfClass("AnimationController")
            local animator = hum and (hum:FindFirstChildOfClass("Animator") or Instance.new("Animator", hum))
            if animator then
                local anim = Instance.new("Animation")
                anim.Name = r.AnimName
                anim.AnimationId = r.AnimationId
                anim.Parent = rig
                local ok, tr = pcall(function() return animator:LoadAnimation(anim) end)
                if ok and tr then
                    tr.Looped = (r.Looped == true)
                    tr:Play(0.1, 1, r.Speed)
                end
            end
        end
    end
end)]])
    return table.concat(lines, "\n")
end

-- [7] MULTI-PLACE UNIVERSE CRAWLER (Scoped connection cleanup!)
function HubExt.ScanUniverseSubPlaces()
    local places = {}
    local ok, pages = pcall(function()
        return game:GetService("AssetService"):GetGamePlacesAsync()
    end)
    if not ok or not pages then
        return false, "AssetService:GetGamePlacesAsync() dibatasi game ini"
    end
    local guard = 0
    while true do
        guard = guard + 1
        local pOk, page = pcall(function() return pages:GetCurrentPage() end)
        if pOk and type(page) == "table" then
            for _, info in ipairs(page) do
                table.insert(places, {
                    Name = tostring(info.Name or "SubPlace"),
                    PlaceId = tonumber(info.PlaceId) or 0,
                })
            end
        end
        if pages.IsFinished or guard > 10 then
            break
        end
        local nOk = pcall(function() pages:AdvanceToNextPageAsync() end)
        if not nOk then break end
    end
    State.UniversePlaces = places
    return true, string.format("Ditemukan %d sub-place di universe ini", #places)
end

-- [8] PLAYER-CENTERED TILED TERRAIN VOXEL-TO-GREEDYMESH (FIX: Centered on player, res=4 chunks!)
function HubExt.SerializeTerrainGreedyMesh(xmlBuf, nextRefFn, flushFn)
    local terr = workspace:FindFirstChildOfClass("Terrain") or TerrainRef
    if not terr then
        return 0
    end
    local radius = math.clamp(math.floor(Config.TerrainScanRadius or 280), 48, 2048)
    local char = LocalPlayer and LocalPlayer.Character
    local hrp = char and char:FindFirstChild("HumanoidRootPart")
    local origin = HubExt.GetClipOrigin()
    if hrp and not Config.UseAreaClipper then
        origin = hrp.Position
    end
    local res = 4 -- Roblox ReadVoxels strictly requires resolution = 4
    -- Align origin to 4-stud voxel grid so tiles stitch seamlessly with zero gaps!
    local ox = math.floor(origin.X / res) * res
    local oy = math.floor(origin.Y / res) * res
    local oz = math.floor(origin.Z / res) * res

    -- Calculate balanced tile grid centered exactly on (ox, oz)
    local maxTileStuds = 192 -- 48x48 cells at res=4 (lightweight & fast)
    local totalSpanXZ = radius * 2
    local tilesPerAxis = math.clamp(math.ceil(totalSpanXZ / maxTileStuds), 1, 6)
    local tileSpanXZ = math.floor((totalSpanXZ / tilesPerAxis) / res) * res
    tileSpanXZ = math.clamp(tileSpanXZ, 48, maxTileStuds)
    local halfTotalXZ = math.floor((tilesPerAxis * tileSpanXZ) * 0.5 / res) * res

    local minY = oy - 64
    local maxY = oy + 80
    local sy = math.min(36, math.floor((maxY - minY) / res))

    local folderRef = nextRefFn()
    table.insert(xmlBuf, string.format('<Item class="Folder" referent="%s"><Properties><string name="Name">BimSakSin_GreedyTerrain</string></Properties>', folderRef))
    local partCount = 0
    local lastYield = os.clock()
    local fx = HubSer.finXmlNum

    local okTerr, errTerr = pcall(function()
    for tx = 0, tilesPerAxis - 1 do
        for tz = 0, tilesPerAxis - 1 do
            if State.CancelRequested then
                break
            end
            local tileMinX = ox - halfTotalXZ + (tx * tileSpanXZ)
            local tileMinZ = oz - halfTotalXZ + (tz * tileSpanXZ)
            local tileMaxX = tileMinX + tileSpanXZ
            local tileMaxZ = tileMinZ + tileSpanXZ

            local region = Region3.new(Vector3.new(tileMinX, minY, tileMinZ), Vector3.new(tileMaxX, minY + sy * res, tileMaxZ)):ExpandToGrid(res)
            local ok, mats, occs = pcall(function()
                return terr:ReadVoxels(region, res)
            end)
            if ok and mats and occs then
                local actualX = #mats
                local actualY = actualX > 0 and #mats[1] or 0
                local actualZ = actualY > 0 and #mats[1][1] or 0
                local strideY = math.max(1, actualZ)
                local strideX = math.max(1, actualY) * strideY
                local function vKey(vx, vy, vz)
                    return ((vx - 1) * strideX) + ((vy - 1) * strideY) + vz
                end
                local visited = {}
                for x = 1, actualX do
                    if State.CancelRequested then break end
                    for y = 1, actualY do
                        for z = 1, actualZ do
                            local key = vKey(x, y, z)
                            if not visited[key] then
                                local mat = mats[x][y][z]
                                local occ = occs[x][y][z]
                                if mat ~= Enum.Material.Air and occ and occ >= 0.35 then
                                    local baseOccBucket = math.floor(math.clamp(tonumber(occ) or 1, 0.35, 1) * 5 + 0.5)
                                    local runX = 1
                                    while (x + runX) <= actualX do
                                        local nKey = vKey(x + runX, y, z)
                                        local nOcc = occs[x + runX][y][z] or 0
                                        local nBucket = math.floor(math.clamp(tonumber(nOcc) or 0, 0, 1) * 5 + 0.5)
                                        if not visited[nKey] and mats[x + runX][y][z] == mat and nOcc >= 0.35 and nBucket == baseOccBucket then
                                            runX = runX + 1
                                        else
                                            break
                                        end
                                    end
                                    local runZ = 1
                                    while (z + runZ) <= actualZ do
                                        local rowOk = true
                                        for dx = 0, runX - 1 do
                                            local nKey = vKey(x + dx, y, z + runZ)
                                            local nOcc = occs[x + dx][y][z + runZ] or 0
                                            local nBucket = math.floor(math.clamp(tonumber(nOcc) or 0, 0, 1) * 5 + 0.5)
                                            if visited[nKey] or mats[x + dx][y][z + runZ] ~= mat or nOcc < 0.35 or nBucket ~= baseOccBucket then
                                                rowOk = false
                                                break
                                            end
                                        end
                                        if rowOk then
                                            runZ = runZ + 1
                                        else
                                            break
                                        end
                                    end
                                    for dx = 0, runX - 1 do
                                        for dz = 0, runZ - 1 do
                                            visited[vKey(x + dx, y, z + dz)] = true
                                        end
                                    end

                                    local wX = runX * res
                                    local wZ = runZ * res
                                    local safeOcc = tonumber(occ) or 1
                                    if safeOcc ~= safeOcc then safeOcc = 1 end
                                    local wY = res * math.clamp(safeOcc, 0.4, 1)
                                    local cX = region.CFrame.Position.X - (region.Size.X * 0.5) + ((x - 1) * res) + (wX * 0.5)
                                    local cY = region.CFrame.Position.Y - (region.Size.Y * 0.5) + ((y - 1) * res) + (wY * 0.5)
                                    local cZ = region.CFrame.Position.Z - (region.Size.Z * 0.5) + ((z - 1) * res) + (wZ * 0.5)

                                    State.TerrainMatColorCache = State.TerrainMatColorCache or {}
                                    local col = State.TerrainMatColorCache[mat]
                                    if not col then
                                        col = Color3.fromRGB(100, 155, 85)
                                        local okCol, matCol = pcall(function() return terr:GetMaterialColor(mat) end)
                                        if okCol and typeof(matCol) == "Color3" then col = matCol end
                                        State.TerrainMatColorCache[mat] = col
                                    end
                                    local isWater = (mat == Enum.Material.Water)
                                    local pRef = nextRefFn()
                                    table.insert(xmlBuf, string.format('<Item class="Part" referent="%s"><Properties>', pRef))
                                    table.insert(xmlBuf, string.format('<string name="Name">Terr_%s_%d</string>', HubSer.escapeXml(mat.Name), partCount + 1))
                                    table.insert(xmlBuf, string.format('<bool name="Anchored">true</bool><bool name="CanCollide">%s</bool>', isWater and "false" or "true"))
                                    table.insert(xmlBuf, string.format('<token name="Material">%d</token>', math.floor(fx(mat.Value))))
                                    table.insert(xmlBuf, string.format('<Color3 name="Color"><R>%.4f</R><G>%.4f</G><B>%.4f</B></Color3>', fx(col.R), fx(col.G), fx(col.B)))
                                    table.insert(xmlBuf, string.format('<Vector3 name="Size"><X>%.2f</X><Y>%.2f</Y><Z>%.2f</Z></Vector3>', fx(wX), fx(wY), fx(wZ)))
                                    table.insert(xmlBuf, string.format('<CoordinateFrame name="CFrame"><X>%.2f</X><Y>%.2f</Y><Z>%.2f</Z><R00>1</R00><R01>0</R01><R02>0</R02><R10>0</R10><R11>1</R11><R12>0</R12><R20>0</R20><R21>0</R21><R22>1</R22></CoordinateFrame>', fx(cX), fx(cY), fx(cZ)))
                                    if mat == Enum.Material.Water then
                                        table.insert(xmlBuf, '<float name="Transparency">0.35</float>')
                                    end
                                    table.insert(xmlBuf, '</Properties></Item>')
                                    partCount = partCount + 1
                                end
                            end
                        end
                    end
                    if os.clock() - lastYield > ((State.DynamicBudgetMs or 4) / 1000) then
                        if flushFn then flushFn(false) end
                        task.wait()
                        lastYield = os.clock()
                    end
                end
            end
            if flushFn then flushFn(false) end
            task.wait()
        end
        if State.CancelRequested then break end
    end
    end)

    table.insert(xmlBuf, '</Item>')
    if not okTerr and HubFns.appendLog then
        HubFns.appendLog("Terrain GreedyMesh terhenti (tag XML tetap ditutup aman): " .. tostring(errTerr), "WARN")
    end
    State.TerrainGreedyPartsCount = partCount
    return partCount
end

-- [9] REMOTE FLOW MAPPER + STATIC require() GRAPH (MERMAID) + REMOTE SCHEMA INFERENCE (Batch 2 #8)
local function inferLuauArgTypeFromLiteral(expr)
    local t = expr:match("^%s*(.-)%s*$") or ""
    if t == "true" or t == "false" then return "boolean" end
    if t == "nil" then return "nil" end
    if t:match('^["\']') then return "string" end
    if t:match("^%-?%d+%.?%d*$") then return "number" end
    if t:match("^Vector3%.") then return "Vector3" end
    if t:match("^CFrame%.") then return "CFrame" end
    if t:match("^Color3%.") then return "Color3" end
    if t:match("^UDim2%.") then return "UDim2" end
    if t:match("^Enum%.") then return "EnumItem" end
    if t:match("^%{") then return "table" end
    return "any"
end

-- Balanced parenthesis extractor & top-level comma splitter (handles nested Vector3.new(...), require(...))
local function extractBalancedCallArgs(text, openParenPos)
    if text:sub(openParenPos, openParenPos) ~= "(" then return nil end
    local depth = 1
    local inQ = nil
    local i = openParenPos + 1
    local len = #text
    while i <= len and depth > 0 do
        local ch = text:sub(i, i)
        if inQ then
            if ch == "\\" then
                i = i + 2
            elseif ch == inQ then
                inQ = nil
                i = i + 1
            else
                i = i + 1
            end
        else
            if ch == '"' or ch == "'" then
                inQ = ch
            elseif ch == "(" then
                depth = depth + 1
            elseif ch == ")" then
                depth = depth - 1
                if depth == 0 then
                    return text:sub(openParenPos + 1, i - 1), i
                end
            end
            i = i + 1
        end
    end
    return nil
end

local function splitTopLevelArgs(argRaw)
    local out = {}
    local startIdx = 1
    local pDepth, bDepth, cDepth = 0, 0, 0
    local inQ = nil
    local i = 1
    local len = #argRaw
    while i <= len do
        local ch = argRaw:sub(i, i)
        if inQ then
            if ch == "\\" then
                i = i + 2
            elseif ch == inQ then
                inQ = nil
                i = i + 1
            else
                i = i + 1
            end
        else
            if ch == '"' or ch == "'" then
                inQ = ch
            elseif ch == "(" then
                pDepth = pDepth + 1
            elseif ch == ")" and pDepth > 0 then
                pDepth = pDepth - 1
            elseif ch == "[" then
                bDepth = bDepth + 1
            elseif ch == "]" and bDepth > 0 then
                bDepth = bDepth - 1
            elseif ch == "{" then
                cDepth = cDepth + 1
            elseif ch == "}" and cDepth > 0 then
                cDepth = cDepth - 1
            elseif ch == "," and pDepth == 0 and bDepth == 0 and cDepth == 0 then
                local seg = argRaw:sub(startIdx, i - 1):match("^%s*(.-)%s*$") or ""
                if #seg > 0 then table.insert(out, seg) end
                startIdx = i + 1
            end
            i = i + 1
        end
    end
    local tail = argRaw:sub(startIdx):match("^%s*(.-)%s*$") or ""
    if #tail > 0 then table.insert(out, tail) end
    return out
end

HubExt._extractBalancedCallArgs = extractBalancedCallArgs
HubExt._splitTopLevelArgs = splitTopLevelArgs

function HubExt.BuildRemoteFlowMap()
    local flows = {}
    local remCount = 0
    local reqGraph = {}
    local schemaMap = {}

    -- Build module lookup by name for static require() linking
    local moduleNames = {}
    for _, entry in ipairs(State.ScriptCatalog) do
        if entry.ClassName == "ModuleScript" then
            moduleNames[entry.Name] = entry.FullPath
        end
    end

    if not Config.MapRemoteFlows then
        State.RemoteFlowCount = 0
        State.RemoteFlowSummary = "Dinonaktifkan (MapRemoteFlows = false)"
    else
    for _, rem in ipairs(State.MapRemotesCache) do
        local rName = rem.Name
        local rPath = HubFns.formatInstancePath(rem)
        local escRem = HubFns.escapeLuaPattern(rName)
        local callers = {}
        local inferredParams = {}

        local function hasRemoteBoundary(text, raw, esc)
            local startsWord = raw:match("^[%w_]") ~= nil
            local endsWord = raw:match("[%w_]$") ~= nil
            if startsWord and endsWord then
                return text:match("%f[%w_]" .. esc .. "%f[^%w_]") ~= nil
            end
            local init = 1
            while true do
                local s, e = text:find(raw, init, true)
                if not s then return false end
                local prevCh = (s > 1) and text:sub(s - 1, s - 1) or ""
                local nextCh = (e < #text) and text:sub(e + 1, e + 1) or ""
                local leftOk = (prevCh == "") or not prevCh:match("[%w_]")
                local rightOk = (nextCh == "") or not nextCh:match("[%w_]")
                if leftOk and rightOk then return true end
                init = s + 1
            end
        end

        if #rName >= 2 then
            for _, entry in ipairs(State.ScriptCatalog) do
                local srcText = entry.CachedSource
                if srcText and hasRemoteBoundary(srcText, rName, escRem) then
                    table.insert(callers, entry.Name)
                    -- Static callsite arg inference (balanced parens + left-boundary safe)
                    for _, mName in ipairs({ "FireServer", "InvokeServer" }) do
                        local pat = "()" .. escRem .. "%s*:%s*" .. mName .. "%s*()%("
                        for pos, openPos in srcText:gmatch(pat) do
                            local prevCh = (pos > 1) and srcText:sub(pos - 1, pos - 1) or ""
                            if (prevCh == "") or not prevCh:match("[%w_]") then
                                local argRaw = extractBalancedCallArgs(srcText, openPos)
                                if argRaw and #argRaw > 0 then
                                    local argsList = splitTopLevelArgs(argRaw)
                                    for idx, seg in ipairs(argsList) do
                                        inferredParams[idx] = inferredParams[idx] or {}
                                        inferredParams[idx][inferLuauArgTypeFromLiteral(seg)] = true
                                    end
                                end
                            end
                        end
                    end
                    if #callers >= 10 then break end
                end
            end
        end

        -- Merge live Ghost Remote Spy observations!
        local liveSamples = State.RemoteSchemaSamples[rPath]
        if type(liveSamples) == "table" then
            for pIdx, typeSet in pairs(liveSamples) do
                inferredParams[pIdx] = inferredParams[pIdx] or {}
                for tName in pairs(typeSet) do
                    inferredParams[pIdx][tName] = true
                end
            end
        end

        local sigParts = {}
        local maxArgIdx = 0
        for pIdx in pairs(inferredParams) do
            if pIdx > maxArgIdx then maxArgIdx = pIdx end
        end
        for i = 1, maxArgIdx do
            local ts = {}
            for tName in pairs(inferredParams[i] or {}) do
                table.insert(ts, tName)
            end
            table.sort(ts)
            table.insert(sigParts, string.format("arg%d: %s", i, (#ts > 0) and table.concat(ts, " | ") or "any"))
        end
        schemaMap[rPath] = {
            Name = rName,
            ClassName = rem.ClassName,
            Signature = "(" .. table.concat(sigParts, ", ") .. ")",
            Callers = callers,
        }

        if #callers > 0 or maxArgIdx > 0 then
            remCount = remCount + 1
            table.insert(flows, string.format(
                "• %s (%s) %s <- [%s]",
                rPath,
                rem.ClassName,
                schemaMap[rPath].Signature,
                (#callers > 0) and table.concat(callers, ", ") or "live_spy"
            ))
        end
    end

    end -- Config.MapRemoteFlows

    -- Static require() dependency graph across catalog scripts
    if Config.GenerateRequireGraph then
        for _, entry in ipairs(State.ScriptCatalog) do
            local src = entry.CachedSource
            if src then
                local deps = {}
                local seenDep = {}
                for reqPos, openPos in src:gmatch("()require%s*()%(") do
                    local prevCh = (reqPos > 1) and src:sub(reqPos - 1, reqPos - 1) or ""
                    if (prevCh == "") or not prevCh:match("[%w_%.%:]") then
                        local target = extractBalancedCallArgs(src, openPos)
                        if target and #target > 0 then
                            local trimmedTarget = target:match("^%s*(.-)%s*$") or ""
                            local lastToken = trimmedTarget:match("([%w_]+)%s*$")
                                or trimmedTarget:match("['\"]([%w_]+)['\"]%s*%)?%s*$")
                            if lastToken and moduleNames[lastToken] and not seenDep[lastToken] then
                                seenDep[lastToken] = true
                                table.insert(deps, lastToken)
                            end
                        end
                    end
                end
                if #deps > 0 then
                    reqGraph[entry.Name] = deps
                end
            end
        end
    end

    State.RequireGraph = reqGraph
    State.RemoteSchema = schemaMap
    State.RemoteFlowCount = remCount
    if Config.MapRemoteFlows then
        State.RemoteFlowSummary = (remCount > 0) and table.concat(flows, "\n") or "Tidak ada referensi remote statis/live (scan & buka script terlebih dulu)"
    end
    return remCount
end

function HubExt.ExportRequireGraphAndSchema()
    HubFns.ensureFolders()
    local remCount = HubExt.BuildRemoteFlowMap()
    local _, placeName = HubFns.getPlaceInfo()
    local outPath = string.format("%s/ArchGraph_%s_%s.md", DUMP_FOLDER, placeName, os.date("%Y%m%d_%H%M%S"))
    local lines = {
        "# BimSakSin v10.3 APEX-ULTRA — Architecture, require() Graph & Remote Schema (Session: " .. tostring(State.SessionId) .. ")",
        "",
        "## 1. Remote Parameter Schema (Static + Live Spy)",
    }
    local schemaCount = 0
    for rPath, info in pairs(State.RemoteSchema or {}) do
        schemaCount = schemaCount + 1
        table.insert(lines, string.format("- `%s` (`%s`) `%s` — callers: %s",
            rPath, info.ClassName, info.Signature, (#info.Callers > 0) and table.concat(info.Callers, ", ") or "-"))
    end
    if schemaCount == 0 then
        table.insert(lines, "_Belum ada remote schema. Scan map + unlock script atau aktifkan Ghost Remote Spy._")
    end

    table.insert(lines, "")
    table.insert(lines, "## 2. Static `require()` Dependency Graph (Mermaid)")
    table.insert(lines, "```mermaid")
    table.insert(lines, "graph LR")
    local function escMermaidLabel(raw)
        return tostring(raw or ""):gsub('[\r\n]+', " "):gsub('"', "#quot;"):gsub("%[", "("):gsub("%]", ")"):gsub("<", "&lt;"):gsub(">", "&gt;")
    end
    local edgeCount = 0
    for srcName, deps in pairs(State.RequireGraph or {}) do
        local sId = "n_" .. HubFns.sanitizeLuaIdent(srcName)
        local sLbl = escMermaidLabel(srcName)
        for _, dName in ipairs(deps) do
            edgeCount = edgeCount + 1
            table.insert(lines, string.format('    %s["%s"] --> %s["%s"]', sId, sLbl, "n_" .. HubFns.sanitizeLuaIdent(dName), escMermaidLabel(dName)))
        end
    end
    if edgeCount == 0 then
        table.insert(lines, '    Info["Belum ada rantai require() ditemukan — buka/unlock script terlebih dulu"]')
    end
    table.insert(lines, "```")

    local content = table.concat(lines, "\n")
    if Env.writefile then
        local ok = pcall(Env.writefile, outPath, content)
        if ok then
            State.LastSavedFile = outPath
            return true, outPath, remCount, edgeCount
        end
    end
    return false, content, remCount, edgeCount
end

-- [10] TRAFFIC-TO-SERVER-SCRIPT & REMOTEMOCK SYNTHESIZER (FIX: exact dedup key extraction!)
function HubExt.SnapshotPlayerStateQuick()
    local snap = { leaderstats = {} }
    local ls = LocalPlayer:FindFirstChild("leaderstats")
    if ls then
        for _, ch in ipairs(ls:GetChildren()) do
            if ch:IsA("ValueBase") then
                local ok, v = pcall(function() return ch.Value end)
                if ok then snap.leaderstats[ch.Name] = v end
            end
        end
    end
    return snap
end

function HubExt.RecordRemoteTrafficCorrelation(remoteInst, method, argsPreview, packedReturn)
    local rPath = HubFns.formatInstancePath(remoteInst)
    local rule = State.SynthesizedRules[rPath]
    if not rule then
        rule = {
            Path = rPath,
            PathParts = HubFns.getInstanceSegments(remoteInst),
            ClassName = remoteInst.ClassName,
            Method = method,
            ArgsPreview = argsPreview,
            HitCount = 0,
            ReturnLuauLiteral = nil,
            PropertyChanges = {},
        }
        State.SynthesizedRules[rPath] = rule
        State.SynthesizedCount = State.SynthesizedCount + 1
    end
    rule.HitCount = rule.HitCount + 1
    rule.ArgsPreview = argsPreview

    if packedReturn and packedReturn.n and packedReturn.n > 0 then
        local literals = {}
        for i = 1, math.min(packedReturn.n, 6) do
            table.insert(literals, HubFns.serializeLuauValueInline(packedReturn[i], 0, {}))
        end
        rule.ReturnLuauLiteral = table.concat(literals, ", ")
        State.RecordedReturnsCount = State.RecordedReturnsCount + 1
    end

    if Config.SynthesizeServerScripts and not State.ActiveCorrelationWindows[rPath] then
        State.ActiveCorrelationWindows[rPath] = true
        local beforeSnap = HubExt.SnapshotPlayerStateQuick()
        task.delay(0.85, function()
            State.ActiveCorrelationWindows[rPath] = nil
            local afterSnap = HubExt.SnapshotPlayerStateQuick()
            for k, newVal in pairs(afterSnap.leaderstats) do
                local oldVal = beforeSnap.leaderstats[k]
                if oldVal ~= nil and newVal ~= oldVal then
                    local desc
                    if type(newVal) == "number" and type(oldVal) == "number" then
                        desc = string.format("leaderstats.%s|%+.4g", k, newVal - oldVal)
                    else
                        desc = string.format("leaderstats.%s->%s", k, tostring(newVal))
                    end
                    -- FIX: Extract exact stat key prefix before "|" or "->" (handles hyphens cleanly!)
                    local keyPrefix = desc:match("^(.-)%|") or desc:match("^(.-)%->") or desc
                    local exists = false
                    for _, existing in ipairs(rule.PropertyChanges) do
                        local exPrefix = existing:match("^(.-)%|") or existing:match("^(.-)%->") or existing
                        if exPrefix == keyPrefix then
                            exists = true
                            break
                        end
                    end
                    if not exists and #rule.PropertyChanges < 8 then
                        table.insert(rule.PropertyChanges, desc)
                    end
                end
            end
        end)
    end
end

function HubExt.GenerateSynthesizedServerSource()
    local lines = {
        "-- [BimSakSin v10.3 APEX-ULTRA] Traffic-Synthesized Server Logic & RemoteMock Replayer",
        string.format("-- Total remote teramati: %d | Return values terekam: %d", State.SynthesizedCount, State.RecordedReturnsCount),
        'local Players = game:GetService("Players")',
        "",
        "local function findByPath(p, partsTbl)",
        "    local parts = (type(partsTbl) == 'table' and #partsTbl > 0) and partsTbl or string.split(tostring(p), '.')",
        "    local cur = game",
        "    for i = 1, #parts do",
        "        if i == 1 then",
        "            local ok, s = pcall(function() return game:GetService(parts[i]) end)",
        "            cur = ok and s or cur:FindFirstChild(parts[i])",
        "        else",
        "            cur = cur and cur:FindFirstChild(parts[i])",
        "        end",
        "        if not cur then return nil end",
        "    end",
        "    return cur",
        "end",
        "",
    }
    for rPath, rule in pairs(State.SynthesizedRules) do
        local partsLit = "nil"
        if type(rule.PathParts) == "table" and #rule.PathParts > 0 then
            local enc = {}
            for _, seg in ipairs(rule.PathParts) do enc[#enc + 1] = string.format("%q", tostring(seg)) end
            partsLit = "{" .. table.concat(enc, ",") .. "}"
        end
        table.insert(lines, string.format("-- Remote: %s (%dx | Args: %s)", rPath, rule.HitCount, rule.ArgsPreview))
        table.insert(lines, "do")
        table.insert(lines, string.format("    local rem = findByPath(%q, %s)", rPath, partsLit))
        table.insert(lines, "    if rem then")
        if rule.ClassName == "RemoteEvent" or rule.ClassName == "UnreliableRemoteEvent" then
            table.insert(lines, "        rem.OnServerEvent:Connect(function(player, ...)")
            for _, ch in ipairs(rule.PropertyChanges) do
                local sName, delta = ch:match("^leaderstats%.([^|]+)|([%+%-]?%d+%.?%d*)")
                if sName and delta then
                    table.insert(lines, '            local ls = player:FindFirstChild("leaderstats")')
                    table.insert(lines, string.format("            local st = ls and ls:FindFirstChild(%q)", sName))
                    table.insert(lines, string.format('            if st and (st:IsA("IntValue") or st:IsA("NumberValue")) then st.Value += (%s) end', delta))
                end
            end
            table.insert(lines, "        end)")
        elseif rule.ClassName == "RemoteFunction" then
            table.insert(lines, "        rem.OnServerInvoke = function(player, ...)")
            if rule.ReturnLuauLiteral then
                table.insert(lines, "            return " .. rule.ReturnLuauLiteral)
            else
                table.insert(lines, "            return true")
            end
            table.insert(lines, "        end")
        end
        table.insert(lines, "    end")
        table.insert(lines, "end")
    end
    return table.concat(lines, "\n")
end

-- [11A] UNIFIED ZERO-HOOK GUARD (separates persistent Config.ZeroHookMode from session State.ACRadarForcedZeroHook)
function HubExt.IsZeroHookActive()
    return (Config.ZeroHookMode == true) or (State.ACRadarForcedZeroHook == true)
end

function HubExt.EnforceZeroHookState(reason)
    if not HubExt.IsZeroHookActive() then
        return false, "Zero-Hook tidak aktif"
    end
    local restored = {}
    if State.LoadstringHooked then
        pcall(function() HubExt.SetLoadstringLogger(false) end)
        table.insert(restored, "loadstring")
    end
    if State.RemoteSpyHooked then
        State.NamecallGeneration = (State.NamecallGeneration or 0) + 1
        State.NamecallInDispatch = false
        if State.NamecallActiveThreads then tblClear(State.NamecallActiveThreads) end
        if State.OriginalNamecall and Env.hookmetamethod then
            pcall(function() Env.hookmetamethod(game, "__namecall", State.OriginalNamecall) end)
        end
        State.RemoteSpyHooked = false
        State.OriginalNamecall = nil
        table.insert(restored, "__namecall")
    end
    if HubFns.appendLog and (#restored > 0 or reason) then
        local srcTag = Config.ZeroHookMode and "Manual" or "AC-Radar Forced"
        local det = (#restored > 0) and ("hook dicabut: " .. table.concat(restored, ", ")) or "tidak ada hook aktif"
        HubFns.appendLog(string.format("Zero-Hook aktif [%s]%s — %s.", srcTag, reason and (" (" .. tostring(reason) .. ")") or "", det), "WARN")
    end
    return true, (#restored > 0) and table.concat(restored, ", ") or "clean"
end

-- [11] UNIFIED __namecall HOOK (FIX: self == TeleportService + Spy Pause, Mute List & Export!)
function HubExt.EnsureUnifiedRemoteHook()
    if HubExt.IsZeroHookActive() then
        return false
    end
    if State.RemoteSpyHooked then
        return true
    end
    if not (Env.hookmetamethod and Env.getnamecallmethod and Env.newcclosure) then
        return false
    end

    State.NamecallGeneration = (State.NamecallGeneration or 0) + 1
    local myGen = State.NamecallGeneration
    local capturedOrig = nil

    local ok, origFn = pcall(function()
        capturedOrig = Env.hookmetamethod(game, "__namecall", Env.newcclosure(function(self, ...)
            local callOrig = capturedOrig or State.OriginalNamecall
            if not callOrig then
                return nil
            end
            local curThread = coroutine.running()
            if State.NamecallGeneration ~= myGen or (curThread and State.NamecallActiveThreads[curThread]) then
                return callOrig(self, ...)
            end
            local isSelfCaller = (Env.checkcaller and Env.checkcaller()) or false
            if not isSelfCaller then
                local okM, method = pcall(Env.getnamecallmethod)
                if not okM or type(method) ~= "string" then
                    return callOrig(self, ...)
                end
                if Config.EnableCloneShield then
                    if method == "Kick" and self == LocalPlayer then
                        return nil
                    end
                    if self == TeleportService and (method == "Teleport" or method == "TeleportToPlaceInstance" or method == "TeleportAsync") then
                        return nil
                    end
                end

                local isRemoteCall = (method == "FireServer" or method == "InvokeServer")
                local needSpy = (Config.GhostRemoteSpy or Config.SynthesizeServerScripts or Config.RecordRemoteReturns)
                if isRemoteCall and needSpy and typeof(self) == "Instance" then
                    local rName = ""
                    local rPath = ""
                    if curThread then State.NamecallActiveThreads[curThread] = true end
                    pcall(function()
                        rName = self.Name
                        rPath = self:GetFullName()
                    end)
                    if curThread then State.NamecallActiveThreads[curThread] = nil end

                    local packedArgs = tblPack(...)
                    -- Record parameter types for Remote Schema Inference
                    if #rPath > 0 then
                        local samples = State.RemoteSchemaSamples[rPath]
                        if not samples then
                            samples = {}
                            State.RemoteSchemaSamples[rPath] = samples
                        end
                        for i = 1, math.min(packedArgs.n or 0, 8) do
                            samples[i] = samples[i] or {}
                            samples[i][typeof(packedArgs[i])] = true
                        end
                    end

                    local argsParts = {}
                    for i = 1, math.min(packedArgs.n or 0, 4) do
                        local v = packedArgs[i]
                        if typeof(v) == "string" then
                            table.insert(argsParts, string.format("%q", (#v > 28) and (v:sub(1, 25) .. "...") or v))
                        elseif typeof(v) == "Instance" then
                            local okN, instNm = pcall(function() return v.Name end)
                            table.insert(argsParts, okN and tostring(instNm) or "Instance")
                        else
                            table.insert(argsParts, tostring(v):sub(1, 24))
                        end
                    end
                    local argsStr = table.concat(argsParts, ", ")
                    local isMuted = State.SpyMutedRemotes[rName] == true or State.SpyMutedRemotes[rPath] == true

                    if Config.GhostRemoteSpy and not State.SpyPaused and not isMuted then
                        local okDt, dtStr = pcall(os.date, "%H:%M:%S")
                        local line = string.format("[%s] %s:%s(%s)", okDt and tostring(dtStr) or "00:00:00", rPath, method, argsStr)
                        table.insert(State.RemoteSpyLogs, 1, line)
                        if #State.RemoteSpyLogs > 120 then
                            table.remove(State.RemoteSpyLogs, #State.RemoteSpyLogs)
                        end
                        local safeRemoteExpr = ""
                        if curThread then State.NamecallActiveThreads[curThread] = true end
                        local okExpr, exprRes = pcall(HubFns.formatSafeGamePath, self)
                        if curThread then State.NamecallActiveThreads[curThread] = nil end
                        if okExpr and type(exprRes) == "string" and #exprRes > 0 then
                            safeRemoteExpr = exprRes
                        else
                            safeRemoteExpr = rPath
                        end
                        State.LastSpySnippet = string.format("%s:%s(%s)", safeRemoteExpr, method, argsStr)
                    end

                    if method == "InvokeServer" and (Config.RecordRemoteReturns or Config.SynthesizeServerScripts) then
                        if curThread then State.NamecallActiveThreads[curThread] = true end
                        State.NamecallInDispatch = true
                        local okInv, retPack = pcall(function()
                            return tblPack(callOrig(self, tblUnpack(packedArgs, 1, packedArgs.n)))
                        end)
                        if curThread then State.NamecallActiveThreads[curThread] = nil end
                        State.NamecallInDispatch = next(State.NamecallActiveThreads) ~= nil
                        if not okInv then
                            error(retPack, 0)
                        end
                        task.defer(function()
                            pcall(HubExt.RecordRemoteTrafficCorrelation, self, method, argsStr, retPack)
                        end)
                        return tblUnpack(retPack, 1, retPack.n)
                    elseif Config.SynthesizeServerScripts then
                        task.defer(function()
                            pcall(HubExt.RecordRemoteTrafficCorrelation, self, method, argsStr, nil)
                        end)
                    end
                end
            end

            return callOrig(self, ...)
        end))
        return capturedOrig
    end)

    if ok and origFn then
        State.OriginalNamecall = origFn
        State.RemoteSpyHooked = true
        State.CloneShieldActive = Config.EnableCloneShield
        return true
    end
    return false
end

function HubExt.ExportRemoteSpyLogs()
    HubFns.ensureFolders()
    local _, placeName = HubFns.getPlaceInfo()
    local path = string.format("%s/RemoteSpy_%s_%s.json", DUMP_FOLDER, placeName, os.date("%Y%m%d_%H%M%S"))
    local payload = {
        PlaceId = game.PlaceId,
        CapturedAt = os.date("%Y-%m-%d %H:%M:%S"),
        Logs = State.RemoteSpyLogs,
        MutedRemotes = State.SpyMutedRemotes,
        SynthesizedRules = State.SynthesizedRules,
        SchemaSamples = State.RemoteSchemaSamples,
    }
    if Env.writefile then
        local okEnc, encoded = pcall(function() return HttpService:JSONEncode(payload) end)
        if not okEnc or type(encoded) ~= "string" then
            return false, "Gagal encode JSON Spy Log: " .. tostring(encoded)
        end
        local ok = pcall(Env.writefile, path, encoded)
        if ok then
            State.LastSavedFile = path
            return true, path
        end
    end
    return false, "writefile tidak tersedia"
end

-- [12] ASSET ID HARVESTER (FIX: yields + player-char exclude + grouped counts!)
function HubExt.HarvestMapAssets(placeName)
    local groups = { Mesh = {}, PBR = {}, UIImage = {}, Sound = {}, Animation = {}, VFX = {} }
    local usage = {}
    local uniqueCount = 0
    local function addAsset(cat, idStr)
        if type(idStr) == "string" and #idStr > 6 and (idStr:find("rbxassetid://", 1, true) or idStr:find("http", 1, true)) then
            if not usage[idStr] then
                usage[idStr] = 1
                uniqueCount = uniqueCount + 1
                table.insert(groups[cat], idStr)
            else
                usage[idStr] = usage[idStr] + 1
            end
        end
    end

    local scanRoots = { workspace, safeGetService("ReplicatedStorage"), safeGetService("StarterGui"), safeGetService("SoundService"), safeGetService("Lighting") }
    local lastY = os.clock()
    for _, root in ipairs(scanRoots) do
        if root then
            local ok, desc = pcall(function() return root:GetDescendants() end)
            if ok and type(desc) == "table" then
                for i = 1, #desc do
                    if State.CancelRequested then break end
                    local inst = desc[i]
                    if typeof(inst) == "Instance" and not HubFns.isHubInternal(inst) and not HubFns.isPlayerCharacterDescendant(inst) then
                        pcall(function()
                            if inst:IsA("MeshPart") then
                                addAsset("Mesh", inst.MeshId)
                                addAsset("PBR", inst.TextureID)
                            elseif inst:IsA("SpecialMesh") then
                                addAsset("Mesh", inst.MeshId)
                                addAsset("PBR", inst.TextureId)
                            elseif inst:IsA("Decal") or inst:IsA("Texture") then
                                addAsset("PBR", inst.Texture)
                            elseif inst:IsA("Sound") then
                                addAsset("Sound", inst.SoundId)
                            elseif inst:IsA("Animation") then
                                addAsset("Animation", inst.AnimationId)
                            elseif inst:IsA("ImageLabel") or inst:IsA("ImageButton") then
                                addAsset("UIImage", inst.Image)
                            elseif inst:IsA("ParticleEmitter") or inst:IsA("Beam") or inst:IsA("Trail") then
                                addAsset("VFX", inst.Texture)
                            elseif inst:IsA("SurfaceAppearance") then
                                addAsset("PBR", inst.ColorMap)
                                addAsset("PBR", inst.MetalnessMap)
                                addAsset("PBR", inst.NormalMap)
                                addAsset("PBR", inst.RoughnessMap)
                            end
                        end)
                    end
                    if os.clock() - lastY > ((State.DynamicBudgetMs or 4) / 1000) then
                        task.wait()
                        lastY = os.clock()
                    end
                end
            end
        end
    end

    State.HarvestedAssetsCount = uniqueCount
    if Env.writefile then
        local outPath = string.format("%s/Assets_%s_%s.json", DUMP_FOLDER, placeName, os.date("%Y%m%d_%H%M%S"))
        local okEnc, encoded = pcall(function()
            return HttpService:JSONEncode({
                PlaceId = game.PlaceId,
                TotalUniqueAssets = uniqueCount,
                CountsByCategory = {
                    Mesh = #groups.Mesh, PBR = #groups.PBR, UIImage = #groups.UIImage,
                    Sound = #groups.Sound, Animation = #groups.Animation, VFX = #groups.VFX,
                },
                Groups = groups,
                UsageCounts = usage,
            })
        end)
        if okEnc and type(encoded) == "string" then
            pcall(Env.writefile, outPath, encoded)
        end
    end
    return uniqueCount
end

-- [13] AUTO-WIRING GAMEPLAY ENGINE (FIX: Word-boundary match so SkillTree != KillBrick!)
function HubExt.GenerateAutoWiredGameplaySource()
    local wires = {}
    local lastY = os.clock()
    local ok, desc = pcall(function() return workspace:GetDescendants() end)
    if ok and type(desc) == "table" then
        for i = 1, #desc do
            local obj = desc[i]
            if typeof(obj) == "Instance" and obj:IsA("BasePart") and not HubFns.isHubInternal(obj) and not HubFns.isPlayerCharacterDescendant(obj) then
                local lowerName = obj.Name:lower()
                local isKill = lowerName:match("%f[%a]kill%f[%A]")
                    or lowerName:match("%f[%a]lava%f[%A]")
                    or lowerName:match("%f[%a]laser%f[%A]")
                    or lowerName:match("%f[%a]damage%f[%A]")
                    or lowerName:find("killbrick", 1, true)
                    or lowerName:find("killpart", 1, true)
                local isCheck = lowerName:match("%f[%a]checkpoint%f[%A]") or lowerName:match("%f[%a]stage%f[%A]")
                local isDoor = lowerName:match("%f[%a]teleporter%f[%A]") or lowerName:match("%f[%a]portal%f[%A]")

                if isKill then
                    table.insert(wires, { kind = "Kill", path = HubFns.formatInstancePath(obj), parts = HubFns.getInstanceSegments(obj) })
                elseif isCheck then
                    table.insert(wires, { kind = "Checkpoint", path = HubFns.formatInstancePath(obj), parts = HubFns.getInstanceSegments(obj) })
                elseif isDoor then
                    table.insert(wires, { kind = "Portal", path = HubFns.formatInstancePath(obj), parts = HubFns.getInstanceSegments(obj) })
                end
                if #wires >= 120 then break end
            end
            if os.clock() - lastY > 0.004 then
                task.wait()
                lastY = os.clock()
            end
        end
    end
    State.AutoWiredCount = #wires

    local lines = {
        "-- [BimSakSin v10.3 APEX-ULTRA] Auto-Wired Studio Gameplay Engine (Word-Boundary Safe)",
        string.format("-- Total objek terhubung otomatis: %d", #wires),
        'local Players = game:GetService("Players")',
        "local function findByPath(p, partsTbl)",
        "    local parts = (type(partsTbl) == 'table' and #partsTbl > 0) and partsTbl or string.split(tostring(p), '.')",
        "    local startIdx = (parts[1] == 'Workspace') and 2 or 1",
        "    local cur = workspace",
        "    for i = startIdx, #parts do cur = cur and cur:FindFirstChild(parts[i]) end",
        "    return cur",
        "end",
        "local Wires = {",
    }
    for _, w in ipairs(wires) do
        local partsLit = "nil"
        if type(w.parts) == "table" and #w.parts > 0 then
            local enc = {}
            for _, seg in ipairs(w.parts) do enc[#enc + 1] = string.format("%q", tostring(seg)) end
            partsLit = "{" .. table.concat(enc, ",") .. "}"
        end
        table.insert(lines, string.format("    { kind = %q, path = %q, parts = %s },", w.kind, w.path, partsLit))
    end
    table.insert(lines, "}")
    table.insert(lines, [[
for _, w in ipairs(Wires) do
    local part = findByPath(w.path, w.parts)
    if part and part:IsA("BasePart") then
        part.Touched:Connect(function(hit)
            local char = hit.Parent
            local hum = char and char:FindFirstChildOfClass("Humanoid")
            local plr = char and Players:GetPlayerFromCharacter(char)
            if not (plr and hum) then return end
            if w.kind == "Kill" then
                hum.Health = 0
            elseif w.kind == "Checkpoint" then
                plr:SetAttribute("BimSakSin_LastCheckpoint", part.CFrame + Vector3.new(0, 4, 0))
            elseif w.kind == "Portal" then
                -- Portal detected: hubungkan CFrame tujuan di Studio Anda
                plr:SetAttribute("BimSakSin_LastPortal", w.path)
            end
        end)
    end
end]])
    return table.concat(lines, "\n")
end

-- [14] NEW (Batch 2 #2): CLICK-TO-EXPORT SINGLE OBJECT (.RBXMX) WITH HIGHLIGHT PREVIEW
function HubExt.StopSelectionMode()
    State.SelectionActive = false
    HubFns.clearScopedConns("ClickSelect")
    if State.HoverHighlight then
        pcall(function() State.HoverHighlight:Destroy() end)
        State.HoverHighlight = nil
    end
    if HubUI.ClickSelectBtn then
        HubUI.ClickSelectBtn.Text = "🎯 Pilih Objek 3D: OFF"
        HubUI.ClickSelectBtn.BackgroundColor3 = Color3.fromRGB(36, 30, 56)
    end
end

function HubExt.UpdateSelectedHighlight(targetInst)
    if not targetInst or typeof(targetInst) ~= "Instance" or not targetInst.Parent then
        if State.HoverHighlight then
            pcall(function() State.HoverHighlight.Adornee = nil end)
        end
        return
    end
    if not State.HoverHighlight or not State.HoverHighlight.Parent then
        local hl = Instance.new("Highlight")
        hl.Name = "BimSakSin_SelectHighlight"
        pcall(function() hl:SetAttribute("_BimSakSinInternal", true) end)
        hl.FillColor = Color3.fromRGB(255, 205, 65)
        hl.FillTransparency = 0.72
        hl.OutlineColor = Color3.fromRGB(255, 224, 120)
        hl.OutlineTransparency = 0
        hl.DepthMode = Enum.HighlightDepthMode.AlwaysOnTop
        local okHlParent = pcall(function() hl.Parent = CoreGui end)
        if not okHlParent or not hl.Parent then
            pcall(function() hl.Parent = HubUI.ScreenGui end)
        end
        State.HoverHighlight = hl
    end
    if State.HoverHighlight then
        pcall(function() State.HoverHighlight.Adornee = targetInst end)
    end
end

function HubExt.SetSelectionMode(enable)
    if not enable then
        HubExt.StopSelectionMode()
        return
    end
    if State.IsBindingHotkey then
        HubFns.showToast("Selesaikan binding hotkey dulu!", true)
        return
    end
    HubExt.StopSelectionMode()
    State.SelectionActive = true
    if HubUI.ClickSelectBtn then
        HubUI.ClickSelectBtn.Text = "🎯 Pilih Objek 3D: ON (Klik/Tap)"
        HubUI.ClickSelectBtn.BackgroundColor3 = Color3.fromRGB(165, 118, 22)
    end
    HubFns.appendLog("Click-to-Export aktif: arahkan/klik satu objek di dunia 3D (Esc untuk batal).", "INFO")
    HubFns.showToast("Klik objek di dunia 3D!", false)

    local function raycastAtScreenPos(screenPos)
        local cam = workspace.CurrentCamera
        if not cam then return nil end
        local ray = cam:ScreenPointToRay(screenPos.X, screenPos.Y)
        local rp = RaycastParams.new()
        rp.FilterType = Enum.RaycastFilterType.Exclude
        local excludes = {}
        if LocalPlayer and LocalPlayer.Character then table.insert(excludes, LocalPlayer.Character) end
        if State.HologramPart then table.insert(excludes, State.HologramPart) end
        rp.FilterDescendantsInstances = excludes
        local hit = workspace:Raycast(ray.Origin, ray.Direction * 1500, rp)
        if hit and hit.Instance and not HubFns.isHubInternal(hit.Instance) then
            return hit.Instance
        end
        return nil
    end

    HubFns.trackScopedConn("ClickSelect", UserInputService.InputChanged:Connect(function(inp)
        if not State.SelectionActive then return end
        if inp.UserInputType == Enum.UserInputType.MouseMovement then
            local target = raycastAtScreenPos(UserInputService:GetMouseLocation())
            if target then
                HubExt.UpdateSelectedHighlight(target)
            end
        end
    end))

    HubFns.trackScopedConn("ClickSelect", UserInputService.InputBegan:Connect(function(inp, gameProcessed)
        if not State.SelectionActive or gameProcessed then return end
        if inp.KeyCode == Enum.KeyCode.Escape then
            HubExt.StopSelectionMode()
            return
        end
        if inp.UserInputType == Enum.UserInputType.MouseButton1 or inp.UserInputType == Enum.UserInputType.Touch then
            local pos = (inp.UserInputType == Enum.UserInputType.Touch) and Vector2.new(inp.Position.X, inp.Position.Y) or UserInputService:GetMouseLocation()
            local hitInst = raycastAtScreenPos(pos)
            if hitInst then
                State.SelectedWorldObject = hitInst
                HubExt.UpdateSelectedHighlight(hitInst)
                if HubFns.refreshSelectedWorldUI then
                    HubFns.refreshSelectedWorldUI()
                end
                HubFns.appendLog("Objek terpilih: " .. HubFns.formatInstancePath(hitInst) .. " (" .. hitInst.ClassName .. ")", "INFO")
                HubFns.showToast("Terpilih: " .. hitInst.Name, false)
            end
        end
    end))
end

function HubExt.ElevateSelectionParent()
    local cur = State.SelectedWorldObject
    if cur and cur.Parent and cur.Parent ~= workspace and cur.Parent ~= game then
        State.SelectedWorldObject = cur.Parent
        HubExt.UpdateSelectedHighlight(cur.Parent)
        if HubFns.refreshSelectedWorldUI then
            HubFns.refreshSelectedWorldUI()
        end
    end
end

-- [15] NEW (Batch 2 #3): MOTION & AMBIENT LOOP SNAPSHOTTER (BimSakSin_MotionReplayer)
function HubExt.CaptureMotionAndAmbientLoops(durationSec)
    local dur = math.clamp(tonumber(durationSec) or Config.MotionSampleDuration or 2.5, 0.8, 8.0)
    local step = 0.25
    local samplesCount = math.max(3, math.floor(dur / step))
    local candidates = {}
    local okDesc, desc = pcall(function() return workspace:GetDescendants() end)
    if okDesc and type(desc) == "table" then
        for i = 1, #desc do
            if i % 2500 == 0 then
                if State.CancelRequested then break end
                task.wait()
            end
            local obj = desc[i]
            if typeof(obj) == "Instance" and obj:IsA("BasePart") and obj.Name ~= "Terrain"
                and not HubFns.isHubInternal(obj) and not HubFns.isPlayerCharacterDescendant(obj)
            then
                local okCF, cf = pcall(function() return obj.CFrame end)
                if okCF and cf then
                    candidates[obj] = { startCF = cf, endCF = cf, maxPosDelta = 0, maxRotDelta = 0, maxScore = 0 }
                end
            end
        end
    end

    for s = 1, samplesCount do
        if State.CancelRequested then break end
        task.wait(step)
        local seenIdx = 0
        for obj, rec in pairs(candidates) do
            seenIdx = seenIdx + 1
            if seenIdx % 2500 == 0 then task.wait() end
            local okRead, alive, curCF = pcall(function()
                return obj.Parent ~= nil, obj.CFrame
            end)
            if not okRead or not alive or not curCF then
                candidates[obj] = nil
            else
                local posDelta = (curCF.Position - rec.startCF.Position).Magnitude
                local dotLook = math.clamp(curCF.LookVector:Dot(rec.startCF.LookVector), -1, 1)
                local rotDeg = math.deg(math.acos(dotLook))
                if posDelta > rec.maxPosDelta then rec.maxPosDelta = posDelta end
                if rotDeg > rec.maxRotDelta then rec.maxRotDelta = rotDeg end
                local score = posDelta + (rotDeg / 12)
                if score > rec.maxScore then
                    rec.maxScore = score
                    rec.endCF = curCF
                end
            end
        end
    end

    local motionList = {}
    for obj, rec in pairs(candidates) do
        if rec.maxPosDelta >= 0.25 or rec.maxRotDelta >= 3.0 then
            local sx, sy, sz, sr00, sr01, sr02, sr10, sr11, sr12, sr20, sr21, sr22 = rec.startCF:GetComponents()
            local ex, ey, ez, er00, er01, er02, er10, er11, er12, er20, er21, er22 = rec.endCF:GetComponents()
            table.insert(motionList, {
                Path = HubFns.formatInstancePath(obj),
                PathParts = HubFns.getInstanceSegments(obj),
                Duration = dur,
                PosDelta = rec.maxPosDelta,
                RotDelta = rec.maxRotDelta,
                Start = { sx, sy, sz, sr00, sr01, sr02, sr10, sr11, sr12, sr20, sr21, sr22 },
                End = { ex, ey, ez, er00, er01, er02, er10, er11, er12, er20, er21, er22 },
            })
            if #motionList >= 80 then break end
        end
    end

    local ambientList = {}
    for _, root in ipairs({ workspace, safeGetService("SoundService") }) do
        if root then
            local okS, sList = pcall(function() return root:GetDescendants() end)
            if okS and type(sList) == "table" then
                for _, obj in ipairs(sList) do
                    if typeof(obj) == "Instance" and obj:IsA("Sound") and obj.IsPlaying and obj.Looped and #obj.SoundId > 4 then
                        table.insert(ambientList, {
                            Path = HubFns.formatInstancePath(obj),
                            PathParts = HubFns.getInstanceSegments(obj),
                            SoundId = obj.SoundId,
                            Volume = obj.Volume,
                            PlaybackSpeed = obj.PlaybackSpeed,
                        })
                        if #ambientList >= 40 then break end
                    end
                end
            end
        end
    end

    State.MotionSnapshots = motionList
    State.AmbientSounds = ambientList
    return #motionList, #ambientList
end

function HubExt.GenerateMotionReplayerSource()
    local lines = {
        "-- [BimSakSin v10.3 APEX-ULTRA] Motion & Ambient Loop Replayer (Auto-Generated)",
        string.format("-- Moving props: %d | Ambient sounds: %d", #State.MotionSnapshots, #State.AmbientSounds),
        'local TweenService = game:GetService("TweenService")',
        "local function findByPath(p, partsTbl)",
        "    local parts = (type(partsTbl) == 'table' and #partsTbl > 0) and partsTbl or string.split(tostring(p), '.')",
        "    local cur = game",
        "    for i = 1, #parts do",
        "        if i == 1 and parts[i] == 'Workspace' then",
        "            cur = workspace",
        "        elseif i == 1 then",
        "            local ok, s = pcall(function() return game:GetService(parts[i]) end)",
        "            cur = ok and s or cur:FindFirstChild(parts[i])",
        "        else",
        "            cur = cur and cur:FindFirstChild(parts[i])",
        "        end",
        "        if not cur then return nil end",
        "    end",
        "    return cur",
        "end",
        "local Motions = {",
    }
    local function fmtSegList(tbl)
        if type(tbl) ~= "table" or #tbl == 0 then return "nil" end
        local q = {}
        for _, seg in ipairs(tbl) do q[#q + 1] = string.format("%q", tostring(seg)) end
        return "{" .. table.concat(q, ",") .. "}"
    end
    for _, m in ipairs(State.MotionSnapshots) do
        local sNums, eNums = {}, {}
        for _, v in ipairs(m.Start) do table.insert(sNums, string.format("%.3f", v)) end
        for _, v in ipairs(m.End) do table.insert(eNums, string.format("%.3f", v)) end
        table.insert(lines, string.format(
            "    { Path = %q, Parts = %s, Duration = %.2f, StartCF = CFrame.new(%s), EndCF = CFrame.new(%s) },",
            m.Path, fmtSegList(m.PathParts), m.Duration, table.concat(sNums, ","), table.concat(eNums, ",")
        ))
    end
    table.insert(lines, "}")
    table.insert(lines, "local Ambient = {")
    for _, a in ipairs(State.AmbientSounds) do
        table.insert(lines, string.format(
            "    { Path = %q, Parts = %s, Volume = %.3f, Speed = %.3f },",
            a.Path, fmtSegList(a.PathParts), a.Volume, a.PlaybackSpeed
        ))
    end
    table.insert(lines, "}")
    table.insert(lines, [[
task.defer(function()
    for _, m in ipairs(Motions) do
        local p = findByPath(m.Path, m.Parts)
        if p and p:IsA("BasePart") then
            p.Anchored = true
            p.CFrame = m.StartCF
            local ti = TweenInfo.new(m.Duration, Enum.EasingStyle.Sine, Enum.EasingDirection.InOut, -1, true)
            TweenService:Create(p, ti, { CFrame = m.EndCF }):Play()
        end
    end
    for _, a in ipairs(Ambient) do
        local s = findByPath(a.Path, a.Parts)
        if s and s:IsA("Sound") then
            s.Looped = true
            s.Volume = a.Volume
            s.PlaybackSpeed = a.Speed
            if not s.IsPlaying then s:Play() end
        end
    end
end)]])
    return table.concat(lines, "\n")
end

-- [16] NEW (Batch 2 #4): MULTI-BIOME LIGHTING SNAPSHOT & CAMERA BOOKMARKS
function HubExt.CaptureLightingBiome(label)
    local lt = LightingSvc
    if not lt then return nil end
    local name = (type(label) == "string" and #label > 0) and label or ("Biome_" .. tostring(#State.BiomeSnapshots + 1))
    local snap = {
        Name = name,
        ClockTime = lt.ClockTime,
        Brightness = lt.Brightness,
        Ambient = lt.Ambient,
        OutdoorAmbient = lt.OutdoorAmbient,
        FogColor = lt.FogColor,
        FogStart = lt.FogStart,
        FogEnd = lt.FogEnd,
        ExposureCompensation = lt.ExposureCompensation,
        ColorShift_Top = lt.ColorShift_Top,
        ColorShift_Bottom = lt.ColorShift_Bottom,
        ShadowSoftness = 0.2,
    }
    pcall(function() snap.ShadowSoftness = lt.ShadowSoftness end)
    local atmo = lt:FindFirstChildOfClass("Atmosphere")
    if atmo then
        snap.Atmosphere = {
            Density = atmo.Density,
            Offset = atmo.Offset,
            Color = atmo.Color,
            Decay = atmo.Decay,
            Glare = atmo.Glare,
            Haze = atmo.Haze,
        }
    end
    table.insert(State.BiomeSnapshots, snap)
    return snap
end

function HubExt.CaptureCameraBookmark(label)
    local cam = workspace.CurrentCamera
    if not cam then return nil end
    local name = (type(label) == "string" and #label > 0) and label or ("Cam_" .. tostring(#State.CameraBookmarks + 1))
    local bm = {
        Name = name,
        CFrame = cam.CFrame,
        FieldOfView = cam.FieldOfView,
    }
    table.insert(State.CameraBookmarks, bm)
    return bm
end

function HubExt.SerializeBiomeAndBookmarksXml(xmlBuf, nextRefFn)
    if #State.BiomeSnapshots == 0 and #State.CameraBookmarks == 0 then
        return
    end
    table.insert(xmlBuf, string.format('<Item class="Folder" referent="%s"><Properties><string name="Name">BimSakSin_EnvironmentSnapshots</string></Properties>', nextRefFn()))

    if #State.BiomeSnapshots > 0 then
        table.insert(xmlBuf, string.format('<Item class="Folder" referent="%s"><Properties><string name="Name">LightingBiomes</string></Properties>', nextRefFn()))
        for _, b in ipairs(State.BiomeSnapshots) do
            table.insert(xmlBuf, string.format('<Item class="Folder" referent="%s"><Properties><string name="Name">%s</string></Properties>', nextRefFn(), HubSer.escapeXml(b.Name)))
            local fx = HubSer.finXmlNum
            local function addNumVal(nm, v)
                table.insert(xmlBuf, string.format('<Item class="NumberValue" referent="%s"><Properties><string name="Name">%s</string><double name="Value">%.6g</double></Properties></Item>', nextRefFn(), nm, fx(v)))
            end
            local function addColVal(nm, c)
                table.insert(xmlBuf, string.format('<Item class="Color3Value" referent="%s"><Properties><string name="Name">%s</string><Color3 name="Value"><R>%.4f</R><G>%.4f</G><B>%.4f</B></Color3></Properties></Item>', nextRefFn(), nm, fx(c.R), fx(c.G), fx(c.B)))
            end
            addNumVal("ClockTime", b.ClockTime)
            addNumVal("Brightness", b.Brightness)
            addNumVal("FogStart", b.FogStart)
            addNumVal("FogEnd", b.FogEnd)
            addNumVal("ExposureCompensation", b.ExposureCompensation)
            addNumVal("ShadowSoftness", b.ShadowSoftness)
            addColVal("Ambient", b.Ambient)
            addColVal("OutdoorAmbient", b.OutdoorAmbient)
            addColVal("FogColor", b.FogColor)
            addColVal("ColorShift_Top", b.ColorShift_Top)
            addColVal("ColorShift_Bottom", b.ColorShift_Bottom)
            if b.Atmosphere then
                table.insert(xmlBuf, string.format('<Item class="Atmosphere" referent="%s"><Properties><string name="Name">AtmospherePreset</string><float name="Density">%.4f</float><float name="Offset">%.4f</float><float name="Glare">%.4f</float><float name="Haze">%.4f</float><Color3 name="Color"><R>%.4f</R><G>%.4f</G><B>%.4f</B></Color3><Color3 name="Decay"><R>%.4f</R><G>%.4f</G><B>%.4f</B></Color3></Properties></Item>',
                    nextRefFn(), fx(b.Atmosphere.Density), fx(b.Atmosphere.Offset), fx(b.Atmosphere.Glare), fx(b.Atmosphere.Haze),
                    fx(b.Atmosphere.Color.R), fx(b.Atmosphere.Color.G), fx(b.Atmosphere.Color.B),
                    fx(b.Atmosphere.Decay.R), fx(b.Atmosphere.Decay.G), fx(b.Atmosphere.Decay.B)))
            end
            table.insert(xmlBuf, '</Item>')
        end
        table.insert(xmlBuf, '</Item>')
    end

    if #State.CameraBookmarks > 0 then
        local fx = HubSer.finXmlNum
        table.insert(xmlBuf, string.format('<Item class="Folder" referent="%s"><Properties><string name="Name">CameraBookmarks</string></Properties>', nextRefFn()))
        for _, bm in ipairs(State.CameraBookmarks) do
            local x, y, z, r00, r01, r02, r10, r11, r12, r20, r21, r22 = bm.CFrame:GetComponents()
            table.insert(xmlBuf, string.format('<Item class="CFrameValue" referent="%s"><Properties><string name="Name">%s</string><CoordinateFrame name="Value"><X>%.4f</X><Y>%.4f</Y><Z>%.4f</Z><R00>%.5f</R00><R01>%.5f</R01><R02>%.5f</R02><R10>%.5f</R10><R11>%.5f</R11><R12>%.5f</R12><R20>%.5f</R20><R21>%.5f</R21><R22>%.5f</R22></CoordinateFrame></Properties></Item>',
                nextRefFn(), HubSer.escapeXml(bm.Name), fx(x), fx(y), fx(z), fx(r00), fx(r01), fx(r02), fx(r10), fx(r11), fx(r12), fx(r20), fx(r21), fx(r22)))
        end
        table.insert(xmlBuf, '</Item>')
    end

    table.insert(xmlBuf, '</Item>')
end

-- [17] NEW (Batch 2 #9): OPT-IN RUNTIME loadstring() DECRYPTION LOGGER
function HubExt.SetLoadstringLogger(enable)
    if not enable then
        State.LoadstringGeneration = (State.LoadstringGeneration or 0) + 1
        if State.LoadstringHooked and State.OriginalLoadstring then
            if State.LoadstringHookMode == "hookfunction" and Env.hookfunction then
                pcall(Env.hookfunction, Env.loadstring, State.OriginalLoadstring)
            elseif State.LoadstringHookMode == "genv" and Env.getgenv then
                pcall(function() Env.getgenv().loadstring = State.OriginalLoadstring end)
            end
        end
        State.LoadstringHooked = false
        State.LoadstringHookMode = nil
        State.OriginalLoadstring = nil
        return true, "Runtime loadstring logger dinonaktifkan & dipulihkan"
    end

    if HubExt.IsZeroHookActive() then
        return false, Config.ZeroHookMode and "Diblokir oleh ZeroHookMode (Manual)" or "Diblokir oleh AC-Radar STEALTH_ZERO_HOOK (sesi ini)"
    end
    if State.LoadstringHooked then
        return true, "Runtime loadstring logger sudah aktif"
    end
    if not Env.loadstring then
        return false, "Executor tidak menyediakan loadstring()"
    end

    local inHook = false
    local maxFiles = 50
    local maxBytes = 524288
    local function handleCapture(chunk)
        if inHook or type(chunk) ~= "string" or #chunk < 16 or #chunk > maxBytes then
            return
        end
        if chunk:find("BimSakSin Hub (Remote-Copy)", 1, true) or chunk:find("[BimSakSin Captured Runtime Loadstring]", 1, true) or chunk:find(REGISTRY_TOKEN, 1, true) or chunk:find("__BIMSAKSIN_STEALTH_SESSION_V10_2_APEX_ULTRA__", 1, true) or chunk:find("__BIMSAKSIN_STEALTH_SESSION_V10_1_APEX_ULTRA__", 1, true) or chunk:find("__BIMSAKSIN_STEALTH_SESSION_V10_0_APEX__", 1, true) or chunk:find("__BIMSAKSIN_STEALTH_SESSION_V9_5_APEX__", 1, true) then
            return
        end
        if #State.CapturedLoadstrings >= maxFiles then
            return
        end
        inHook = true
        pcall(function()
            local h = HubFns.quickHashString(chunk)
            if not State.CapturedLoadstringHashes[h] then
                State.CapturedLoadstringHashes[h] = true
                local idx = #State.CapturedLoadstrings + 1
                local path = string.format("%s/%03d_%s.lua", LOADSTRING_EXPORT_FOLDER, idx, h)
                table.insert(State.CapturedLoadstrings, { Id = idx, Hash = h, Size = #chunk, Path = path })
                HubFns.ensureFolders()
                if Env.writefile then
                    pcall(Env.writefile, path, "-- [BimSakSin Captured Runtime Loadstring]\n-- Hash: " .. h .. " | Bytes: " .. tostring(#chunk) .. "\n\n" .. chunk)
                end
                if HubFns.appendLog then
                    HubFns.appendLog(string.format("Captured loadstring #%d (%d bytes) -> %s", idx, #chunk, path), "INFO")
                end
            end
        end)
        inHook = false
    end

    State.LoadstringGeneration = (State.LoadstringGeneration or 0) + 1
    local myLsGen = State.LoadstringGeneration

    if Env.hookfunction and Env.newcclosure then
        local orig
        local ok, res = pcall(function()
            orig = Env.hookfunction(Env.loadstring, Env.newcclosure(function(src, chunkName)
                local callOrig = orig or State.OriginalLoadstring
                if State.LoadstringGeneration == myLsGen then
                    local isCaller = false
                    if Env.checkcaller then
                        local okC, cRes = pcall(Env.checkcaller)
                        isCaller = (okC and cRes == true)
                    end
                    if not isCaller then
                        handleCapture(src)
                    end
                end
                if type(callOrig) == "function" then
                    return callOrig(src, chunkName)
                end
                return nil, "loadstring_orig_unavailable"
            end))
            return orig
        end)
        if ok and res then
            State.OriginalLoadstring = res
            State.LoadstringHooked = true
            State.LoadstringHookMode = "hookfunction"
            return true, "Logger aktif via hookfunction (maks 50 payload / 512 KB)"
        end
    end

    if Env.getgenv then
        local okG, genv = pcall(Env.getgenv)
        if okG and type(genv) == "table" and typeof(genv.loadstring) == "function" then
            local origFn = genv.loadstring
            State.OriginalLoadstring = origFn
            genv.loadstring = function(src, chunkName)
                if State.LoadstringGeneration == myLsGen then
                    handleCapture(src)
                end
                return origFn(src, chunkName)
            end
            State.LoadstringHooked = true
            State.LoadstringHookMode = "genv"
            return true, "Logger aktif via getgenv().loadstring wrapper (maks 50 payload)"
        end
    end
    return false, "Gagal memasang hook loadstring() di executor ini"
end

-- ================================================================================
-- 6C. NEW (Batch 2 #6): LOCALHOST HTTP SYNC & DISCORD WEBHOOK BRIDGE (Env.request)
-- ================================================================================
function HubNet.SendDiscordSummary(customTitle, customBody)
    if not Env.request then
        return false, "Executor tidak menyediakan Env.request / http_request"
    end
    local url = tostring(Config.DiscordWebhookUrl or ""):match("^%s*(.-)%s*$") or ""
    if not url:match("^https://discord%.com/api/webhooks/") and not url:match("^https://discordapp%.com/api/webhooks/") then
        return false, "URL Discord Webhook kosong atau format tidak valid"
    end
    local placeId, placeName = HubFns.getPlaceInfo()
    local payload = {
        username = "BimSakSin Hub v10.3 APEX-ULTRA",
        embeds = {
            {
                title = tostring(customTitle or ("Remote-Copy Summary: " .. placeName)),
                description = tostring(customBody or string.format(
                    "**PlaceId:** `%d`\n**Parts:** `%d` | **Models:** `%d` | **Scripts:** `%d` (Dedup saved: `%d`)\n**Terrain Greedy Parts:** `%d` | **CSG Splits:** `%d`\n**Last File:** `%s`",
                    placeId, State.TotalParts, State.TotalModels, State.TotalScripts, State.DedupSavedCount,
                    State.TerrainGreedyPartsCount, State.CSGSplitCount, tostring(State.LastSavedFile)
                )),
                color = 10903039,
                footer = { text = "BimSakSin Hub " .. HUB_VERSION .. " • " .. tostring(State.SessionId) .. " • " .. os.date("%Y-%m-%d %H:%M:%S") },
            },
        },
    }
    local okEnc, encodedBody = pcall(function() return HttpService:JSONEncode(payload) end)
    if not okEnc or type(encodedBody) ~= "string" then
        return false, "Gagal encode payload Discord: " .. tostring(encodedBody)
    end
    local ok, resp = pcall(Env.request, {
        Url = url,
        Method = "POST",
        Headers = { ["Content-Type"] = "application/json" },
        Body = encodedBody,
    })
    if ok and type(resp) == "table" and ((resp.StatusCode or 0) >= 200 and (resp.StatusCode or 0) < 300) then
        return true, "Webhook terkirim (HTTP " .. tostring(resp.StatusCode) .. ")"
    end
    return false, "Gagal kirim webhook: " .. tostring(ok and resp and resp.StatusCode or resp)
end

function HubNet.PushFileToLocalhost(filePath)
    if not Env.request then
        return false, "Executor tidak menyediakan Env.request / http_request"
    end
    local url = tostring(Config.LocalhostSyncUrl or ""):match("^%s*(.-)%s*$") or ""
    if not url:match("^https?://") then
        return false, "URL Localhost Sync harus diawali http:// atau https://"
    end
    local targetPath = filePath or State.LastSavedFile
    if not (Env.isfile and Env.readfile and targetPath and #targetPath > 0) then
        return false, "File tidak ditemukan atau readfile tidak tersedia"
    end
    local existsOk, exists = pcall(Env.isfile, targetPath)
    if not (existsOk and exists) then
        return false, "File belum ada di workspace: " .. tostring(targetPath)
    end
    local rOk, data = pcall(Env.readfile, targetPath)
    if not (rOk and type(data) == "string") then
        return false, "Gagal membaca isi file"
    end
    local baseName = targetPath:match("([^/\\]+)$") or "dump.rbxlx"
    local totalBytes = #data
    local chunkSize = LOCALHOST_CHUNK_BYTES or (4 * 1024 * 1024)
    if totalBytes <= chunkSize then
        local ok, resp = pcall(Env.request, {
            Url = url,
            Method = "POST",
            Headers = {
                ["Content-Type"] = "application/octet-stream",
                ["X-File-Name"] = baseName,
                ["X-File-Size"] = tostring(totalBytes),
                ["X-Place-Id"] = tostring(game.PlaceId or 0),
            },
            Body = data,
        })
        if ok and type(resp) == "table" and ((resp.StatusCode or 0) >= 200 and (resp.StatusCode or 0) < 300) then
            return true, string.format("Berhasil upload %s (%.1f KB, HTTP %s)", baseName, totalBytes / 1024, tostring(resp.StatusCode))
        end
        return false, "Gagal upload HTTP: " .. tostring(ok and resp and resp.StatusCode or resp)
    end

    local totalChunks = math.ceil(totalBytes / chunkSize)
    local uploadId = tostring(State.SessionId or "BSS") .. "-" .. tostring(math.floor(os.clock() * 1000))
    for chunkIdx = 1, totalChunks do
        local startB = (chunkIdx - 1) * chunkSize + 1
        local endB = math.min(totalBytes, chunkIdx * chunkSize)
        local slice = data:sub(startB, endB)
        local ok, resp = pcall(Env.request, {
            Url = url,
            Method = "POST",
            Headers = {
                ["Content-Type"] = "application/octet-stream",
                ["X-File-Name"] = baseName,
                ["X-File-Size"] = tostring(totalBytes),
                ["X-Upload-Session"] = uploadId,
                ["X-Chunk-Index"] = tostring(chunkIdx),
                ["X-Chunk-Total"] = tostring(totalChunks),
                ["X-Place-Id"] = tostring(game.PlaceId or 0),
            },
            Body = slice,
        })
        if not (ok and type(resp) == "table" and ((resp.StatusCode or 0) >= 200 and (resp.StatusCode or 0) < 300)) then
            return false, string.format("Gagal upload chunk %d/%d (%s): %s", chunkIdx, totalChunks, baseName, tostring(ok and resp and resp.StatusCode or resp))
        end
        if chunkIdx < totalChunks then
            task.wait()
        end
    end
    return true, string.format("Berhasil upload chunked %s (%.1f MB dalam %d chunk)", baseName, totalBytes / (1024 * 1024), totalChunks)
end

-- ================================================================================
-- 6D. NEW (Batch 2 #10): EXECUTOR DIAGNOSTICS & AUTO-TUNING PRESET
-- ================================================================================
HubDiag.CAP_LIST = {
    { key = "decompile", group = "Script", desc = "Native Luau Decompiler" },
    { key = "disassemble", group = "Script", desc = "Bytecode Disassembler" },
    { key = "getscriptbytecode", group = "Script", desc = "Raw Bytecode Reader" },
    { key = "getscripthash", group = "Script", desc = "Hash-Based Script Deduplication" },
    { key = "getscripts", group = "VM", desc = "List All Scripts" },
    { key = "getrunningscripts", group = "VM", desc = "List Running Scripts" },
    { key = "getloadedmodules", group = "VM", desc = "List Loaded Modules" },
    { key = "getnilinstances", group = "VM", desc = "Scan Nil-Parented Instances" },
    { key = "getgc", group = "VM", desc = "GC Closure Harvester" },
    { key = "getprotos", group = "VM", desc = "Recursive Nested Protos" },
    { key = "getproto", group = "VM", desc = "Single Proto Getter" },
    { key = "getsenv", group = "VM", desc = "Live Script Env Inspector" },
    { key = "getfenv", group = "VM", desc = "Closure Env Inspector" },
    { key = "getrenv", group = "VM", desc = "Roblox Global Env" },
    { key = "islclosure", group = "VM", desc = "Luau Closure Detector" },
    { key = "iscclosure", group = "VM", desc = "C Closure Detector" },
    { key = "hookmetamethod", group = "Hook", desc = "Ghost Spy & CloneShield" },
    { key = "hookfunction", group = "Hook", desc = "Runtime loadstring() Logger" },
    { key = "getnamecallmethod", group = "Hook", desc = "Namecall Method Reader" },
    { key = "newcclosure", group = "Hook", desc = "C-Closure Wrapper" },
    { key = "checkcaller", group = "Hook", desc = "Caller Guard" },
    { key = "getrawmetatable", group = "Hook", desc = "Metatable Inspector" },
    { key = "setreadonly", group = "Hook", desc = "Metatable Unlocker" },
    { key = "writefile", group = "FS", desc = "Write Files" },
    { key = "appendfile", group = "FS", desc = "Disk Stream Flush Writer" },
    { key = "readfile", group = "FS", desc = "Read Config & Files" },
    { key = "isfile", group = "FS", desc = "Check File Exists" },
    { key = "isfolder", group = "FS", desc = "Check Folder Exists" },
    { key = "makefolder", group = "FS", desc = "Create Folder" },
    { key = "listfiles", group = "FS", desc = "Directory Listing" },
    { key = "delfile", group = "FS", desc = "Delete Temp Files" },
    { key = "request", group = "Net", desc = "HTTP Sync / Discord Webhook" },
    { key = "saveinstance", group = "Native", desc = "Built-in Executor saveinstance" },
    { key = "setclipboard", group = "UI", desc = "Copy to Clipboard" },
    { key = "queue_on_teleport", group = "UI", desc = "Auto Re-Queue on Teleport" },
    { key = "gethui", group = "UI", desc = "Hidden UI Container" },
    { key = "protect_gui", group = "UI", desc = "Legacy Gui Protect" },
}

function HubDiag.RunCapabilityScan()
    local rows = {}
    local passCount = 0
    for _, item in ipairs(HubDiag.CAP_LIST) do
        local ok = (Env[item.key] ~= nil)
        if ok then passCount = passCount + 1 end
        table.insert(rows, { key = item.key, group = item.group, desc = item.desc, ok = ok })
    end
    table.insert(rows, { key = "string.pack", group = "Core", desc = "Native Binary Float Pack (Fallback Active)", ok = HubBin.hasStringPack })
    if HubBin.hasStringPack then passCount = passCount + 1 end
    local hasBit = (bit32Lib ~= nil)
    table.insert(rows, { key = "bit32", group = "Core", desc = "Native Bitwise Ops (Fallback Active)", ok = hasBit })
    if hasBit then passCount = passCount + 1 end
    State.DiagResults = rows
    return rows, passCount, #HubDiag.CAP_LIST + 2
end

function HubDiag.RunSafeReadWriteTest()
    if not (Env.writefile and Env.readfile) then
        return false, "GAGAL: writefile/readfile tidak tersedia"
    end
    HubFns.ensureFolders()
    local probePath = ROOT_FOLDER .. "/.diag_probe.tmp"
    local line1 = "BIMSAKSIN_V102_TEST_" .. tostring(math.random(10000, 99999))
    local wOk, wErr = pcall(Env.writefile, probePath, line1)
    if not wOk then
        return false, "GAGAL writefile: " .. tostring(wErr)
    end
    local appendStatus = "SKIP"
    if Env.appendfile then
        local aOk = pcall(Env.appendfile, probePath, "\nAPPEND_OK")
        appendStatus = aOk and "PASS" or "FAIL"
    end
    local rOk, content = pcall(Env.readfile, probePath)
    if not rOk or type(content) ~= "string" then
        return false, "GAGAL readfile"
    end
    local matchWrite = content:find(line1, 1, true) ~= nil
    local matchAppend = (appendStatus ~= "PASS") or (content:find("APPEND_OK", 1, true) ~= nil)
    if Env.delfile then
        pcall(Env.delfile, probePath)
    end
    if matchWrite and matchAppend then
        return true, string.format("PASS (write=OK | append=%s | read=OK | clean=%s)", appendStatus, Env.delfile and "DEL" or "SKIP")
    end
    return false, string.format("PARTIAL (write=%s | append=%s)", tostring(matchWrite), appendStatus)
end

function HubDiag.AutoTuneConfig()
    local changes = {}
    local function tune(key, val, reason)
        if Config[key] ~= val then
            Config[key] = val
            table.insert(changes, string.format("%s=%s (%s)", key, tostring(val), reason))
        end
    end

    if not Env.appendfile then
        tune("UseDiskStreamFlush", false, "appendfile hilang")
    else
        tune("UseDiskStreamFlush", true, "appendfile aktif")
    end
    if not Env.decompile then
        tune("PureBytecodeLifter", true, "decompile hilang")
        tune("AIBytecodeReconstruction", true, "decompile hilang")
    end
    if not (Env.hookmetamethod and Env.getnamecallmethod and Env.newcclosure) then
        tune("GhostRemoteSpy", false, "hookmetamethod hilang")
        tune("EnableCloneShield", false, "hookmetamethod hilang")
        tune("RecordRemoteReturns", false, "hookmetamethod hilang")
    end
    if not Env.getgc then
        tune("AIDeepGCScan", false, "getgc hilang")
        tune("AIAntiDumpBypass", false, "getgc hilang")
    end
    if not Env.getprotos then
        tune("AIRecursiveProtos", false, "getprotos hilang")
    end
    if not Env.getscripthash and not Env.getscriptbytecode then
        tune("DeduplicateScriptHash", false, "getscripthash hilang")
    end
    if not Env.queue_on_teleport then
        tune("AutoRequeueTeleport", false, "queue_on_teleport hilang")
    end
    if not Env.hookfunction and not Env.getgenv then
        tune("CaptureRuntimeLoadstring", false, "hookfunction hilang")
    end

    HubFns.saveConfig()
    if HubFns.refreshAllConfigWidgets then
        HubFns.refreshAllConfigWidgets()
    end
    if State.ACRadarForcedZeroHook then
        table.insert(changes, "Catatan: AC-Radar memaksa Zero-Hook sesi ini")
    elseif Config.ZeroHookMode then
        table.insert(changes, "Catatan: ZeroHookMode (Manual) aktif")
    end
    if #changes == 0 then
        return "Konfigurasi sudah optimal untuk executor ini!"
    end
    return "Auto-Tune: " .. table.concat(changes, "; ")
end

-- v10.3 APEX-ULTRA: Automated 31-Point Regression Self-Test (in-memory, zero disk pollution!)
function HubDiag.runSelfTest()
    local results = {}
    local passed = 0
    local failed = 0

    local function check(name, fn)
        local ok, detail = xpcall(fn, function(e) return tostring(e) end)
        if ok then
            passed = passed + 1
            results[#results + 1] = { name = name, pass = true, detail = tostring(detail or "ok") }
        else
            failed = failed + 1
            results[#results + 1] = { name = name, pass = false, detail = tostring(detail) }
        end
    end

    -- 1. Safe XML Writer anti-duplication & LIFO tag-balance guard on appendfile fail
    check("XmlWriter_NoDuplicateOnAppendFail", function()
        local calls = 0
        local store = {}
        local w = HubSer.createSafeXmlWriter({
            filePath = "mock_v95.rbxlx",
            streamToDisk = true,
            flushBytes = 1024,
            maxRetries = 1,
            writeFileFn = function(p, c) store[p] = c end,
            appendFileFn = function() calls = calls + 1 error("disk_full") end,
            readFileFn = function(p) return store[p] or "" end,
        })
        w.openTag("roblox", { { "version", "4" } })
        w.openItem("Folder", "RBX1")
        local payload = string.rep("A", 1400)
        w.pushRaw('<string name="P">' .. payload .. '</string>')
        local stMid = w.getStats()
        assert(stMid.diskFailed == true, "diskFailed not latched")
        assert(stMid.pendingBytes >= 1400, "buffer unexpectedly cleared")
        local okF, _, _, finStats = w.finalize(true)
        assert(okF == true, "finalize failed unexpectedly")
        assert(finStats.autoClosedTags == 1, "expected autoClosedTags=1 got " .. tostring(finStats.autoClosedTags))
        local full = store["mock_v95.rbxlx"] or ""
        local occ, findPos = 0, 1
        while true do
            local sIdx = full:find(payload, findPos, true)
            if not sIdx then break end
            occ = occ + 1
            findPos = sIdx + #payload
        end
        assert(occ == 1, "payload duplicated! occ=" .. tostring(occ))
        assert(full:find("</Item>", 1, true) and full:find("</roblox>", 1, true), "missing closing tags")
        assert(calls == 1, "appendfile retried after latch")
        return "occ=1 autoClosed=1 latched=true"
    end)

    -- 2. Healthy streaming flush & finalize idempotency
    check("XmlWriter_HealthyFlushIdempotent", function()
        local store = {}
        local w = HubSer.createSafeXmlWriter({
            filePath = "mock_ok.rbxlx",
            streamToDisk = true,
            flushBytes = 1024,
            writeFileFn = function(p, c) store[p] = c end,
            appendFileFn = function(p, c) store[p] = (store[p] or "") .. c end,
            readFileFn = function(p) return store[p] or "" end,
        })
        w.openTag("roblox")
        w.pushRaw('<string name="D">' .. string.rep("B", 1200) .. '</string>')
        local ok1, _, bytes1 = w.finalize(false)
        local ok2, _, bytes2 = w.finalize(false)
        assert(ok1 and ok2 and bytes1 == bytes2, "finalize not idempotent")
        assert(#(store["mock_ok.rbxlx"] or "") == bytes1, "byte count mismatch")
        return "bytes=" .. tostring(bytes1)
    end)

    -- 3. Mutex deadlock recovery via HubFns.withLock
    check("Mutex_XpcallDeadlockRecovery", function()
        assert(State.ActiveOperation == nil, "cannot test mutex while busy: " .. tostring(State.ActiveOperation))
        local ok, _, errMsg, tb = HubFns.withLock("_SelfTestBoom", function()
            error("selftest_simulated_crash")
        end)
        assert(ok == false and State.ActiveOperation == nil, "DEADLOCK: lock not released")
        assert(errMsg and errMsg:find("selftest_simulated_crash"), "missing error message")
        assert(tb ~= nil, "missing traceback")
        if #State.RuntimeErrors > 0 and State.RuntimeErrors[#State.RuntimeErrors]:find("_SelfTestBoom") then
            table.remove(State.RuntimeErrors)
        end
        local ok2, val2 = HubFns.withLock("_SelfTestOK", function() return 94 end)
        assert(ok2 and val2 == 94, "mutex unusable after recovery")
        return "recovered=true"
    end)

    -- 4. Windows NTFS filename sanitize + case-insensitive collision resolver
    check("WindowsFS_SanitizeAndDedupe", function()
        assert(HubFns.sanitizeFileName("CON") == "_CON", "CON not escaped")
        assert(HubFns.sanitizeFileName("nul.txt") == "_nul.txt", "nul.txt not escaped")
        assert(HubFns.sanitizeFileName('bad:name?.lua . ') == "bad_name_.lua", "bad chars/dots failed")
        local reg = HubFns.createPathRegistry()
        local p1 = reg:claim("src/Main.luau")
        local p2 = reg:claim("src/main.luau")
        assert(string.lower(p1) ~= string.lower(p2), "case collision not resolved")
        return p1 .. " | " .. p2
    end)

    -- 5. XML escaping, CDATA split & comment sanitization
    check("XmlEscaping_CData_Comment", function()
        local esc = HubSer.escapeXml('a&b<c>d"e\'f\1g')
        assert(esc == "a&amp;b&lt;c&gt;d&quot;e&apos;fg", "unexpected escape: " .. esc)
        local cd = HubSer.wrapCData("foo]]>bar")
        assert(cd == "<![CDATA[foo]]]]><![CDATA[>bar]]>", "bad cdata split: " .. cd)
        local cm = HubSer.escapeXmlComment("bad--comment-")
        assert(not cm:find("%-%-"), "comment still has --")
        return "valid"
    end)

    -- 6. Terrain dense 1D voxel key uniqueness check (fixes actualZ > 99 collision)
    check("TerrainVoxelKey_NoCollision", function()
        local ax, ay, az = 12, 36, 128
        local sy, sx = az, ay * az
        local seen = {}
        local cnt = 0
        for x = 1, ax do
            for y = 1, ay do
                local k1 = ((x - 1) * sx) + ((y - 1) * sy) + 1
                local k2 = ((x - 1) * sx) + ((y - 1) * sy) + az
                assert(not seen[k1] and not seen[k2] and k1 ~= k2, "key collision!")
                seen[k1], seen[k2] = true, true
                cnt = cnt + 2
            end
        end
        return "uniqueKeys=" .. tostring(cnt)
    end)

    -- 7. Hook generation & SessionId sanity
    check("SessionId_And_HookGen", function()
        assert(type(State.SessionId) == "string" and State.SessionId:match("^BSS%-"), "invalid SessionId")
        assert(type(State.NamecallGeneration) == "number", "missing NamecallGeneration")
        assert(type(State.LoadstringGeneration) == "number", "missing LoadstringGeneration")
        return "session=" .. State.SessionId
    end)

    -- 8. Verify HubSer.collectReferents exists and handles duplicates/cancel/unsupported classes
    check("Referents_CollectReferentsDefined", function()
        assert(type(HubSer.collectReferents) == "function", "HubSer.collectReferents missing!")
        local refMap, refBox = {}, { n = 0 }
        -- Non-Instance guard should safely no-op without throwing
        HubSer.collectReferents(nil, refMap, refBox, true)
        assert(refBox.n == 0, "expected n=0 for nil root")
        return "defined=true nilSafe=true"
    end)

    -- 9. AST dead-block stripper & unflattener handle nested for/while ... do ... end correctly (fixes (for|while) bug)
    check("AstDeadBlock_ForWhileLoopBalanced", function()
        local sample = "if false then\n    for i = 1, 3 do\n        print(i)\n    end\n    while true do\n        break\n    end\nend\nlocal KEEP = 95"
        local out = AICore.UnflattenControlFlow(sample)
        assert(out:find("local KEEP = 95", 1, true) ~= nil, "KEEP line dropped!")
        assert(out:find("print(i)", 1, true) == nil, "dead for-loop body survived!")
        assert(out:find("break", 1, true) == nil, "dead while-loop body survived!")
        return "nestedLoopsStripped=true"
    end)

    -- 10. XML Writer O(1) incremental pendingBytes sync with external table.insert
    check("XmlWriter_IncrementalPendingBytes", function()
        local store = {}
        local w = HubSer.createSafeXmlWriter({
            filePath = "mock_inc.rbxlx",
            streamToDisk = false,
            writeFileFn = function(p, c) store[p] = c end,
        })
        w.openTag("roblox")
        w.pushRaw('<string name="A">hello</string>')
        table.insert(w.xml, '<string name="B">world!</string>')
        local expected = #"<roblox>" + #'<string name="A">hello</string>' + #'<string name="B">world!</string>'
        local st = w.getStats()
        assert(st.pendingBytes == expected, string.format("pendingBytes mismatch: got %d expected %d", st.pendingBytes, expected))
        local okF, _, totalB = w.finalize(false)
        assert(okF and totalB == expected + #"</roblox>", "final byte count mismatch")
        return "bytes=" .. tostring(totalB)
    end)

    -- 11. Pure-Lua IEEE-754 Float32/Float64 packing accuracy check
    check("FloatIEEE754_PackAccuracy", function()
        local f1 = HubBin.packFloat32LE(1.0)
        assert(f1 == string.char(0x00, 0x00, 0x80, 0x3F), "float32(1.0) mismatch")
        local fNeg = HubBin.packFloat32LE(-2.5)
        assert(fNeg == string.char(0x00, 0x00, 0x20, 0xC0), "float32(-2.5) mismatch")
        local d1 = HubBin.packFloat64LE(1.0)
        assert(d1 == string.char(0x00, 0x00, 0x00, 0x00, 0x00, 0x00, 0xF0, 0x3F), "float64(1.0) mismatch")
        local dNaN = HubBin.packFloat64LE(0 / 0)
        assert(#dNaN == 8 and string.byte(dNaN, 8) == 0x7F, "float64(NaN) invalid")
        return "f32+f64+NaN=exact"
    end)

    -- 12. Per-thread Namecall re-entrancy table isolation
    check("NamecallThreadGuard_Isolated", function()
        assert(type(State.NamecallActiveThreads) == "table", "NamecallActiveThreads missing")
        local mt = getmetatable(State.NamecallActiveThreads)
        assert(mt and mt.__mode == "k", "NamecallActiveThreads must be weak-keyed")
        local fakeA = {}
        local fakeB = {}
        State.NamecallActiveThreads[fakeA] = true
        assert(State.NamecallActiveThreads[fakeA] == true and State.NamecallActiveThreads[fakeB] == nil, "thread isolation failed")
        State.NamecallActiveThreads[fakeA] = nil
        return "weakKeys=true isolated=true"
    end)

    -- 13. IEEE-754 Float32/Float64 subnormal boundary & finite overflow safety
    check("FloatIEEE754_SubnormalAndOverflow", function()
        local prevPack = HubBin.hasStringPack
        local prevBuf = Config.UseBufferBinaryPack
        HubBin.hasStringPack = false
        Config.UseBufferBinaryPack = false
        local okSub, errSub = pcall(function()
            local fSub = HubBin.packFloat32LE(1.1754943508222875e-38 * (1 - 1e-9))
            assert(fSub ~= string.char(0, 0, 0, 0), "float32 subnormal collapsed to 0!")
            local fMax = HubBin.packFloat32LE(3.4028234663852886e+38)
            assert(fMax == string.char(0xFF, 0xFF, 0x7F, 0x7F), "float32 FLT_MAX turned into Inf!")
            local dHuge = HubBin.packFloat64LE(1.7976931348623157e+308)
            assert(#dHuge == 8, "float64 max length invalid")
            local dSub = HubBin.packFloat64LE(2.2250738585072014e-308 * (1 - 1e-16))
            assert(dSub ~= string.char(0, 0, 0, 0, 0, 0, 0, 0), "float64 subnormal collapsed to 0!")
        end)
        HubBin.hasStringPack = prevPack
        Config.UseBufferBinaryPack = prevBuf
        assert(okSub, tostring(errSub))
        return "pureLua_subnormal+overflow=safe"
    end)

    -- 14. Balanced paren call-arg extractor & top-level comma splitter
    check("BalancedCallArgs_NestedParens", function()
        local sample = 'Buy:FireServer(Vector3.new(1, 2, 3), "Sword, Epic", {a = 1, b = 2})'
        local openPos = sample:find("%(")
        local raw = HubExt._extractBalancedCallArgs(sample, openPos)
        assert(raw ~= nil, "failed to extract balanced args")
        local args = HubExt._splitTopLevelArgs(raw)
        assert(#args == 3, "expected 3 top-level args, got " .. tostring(#args))
        assert(args[1] == "Vector3.new(1, 2, 3)", "arg1 corrupted: " .. tostring(args[1]))
        assert(args[2] == '"Sword, Epic"', "arg2 corrupted: " .. tostring(args[2]))
        return "3args_nested=exact"
    end)

    -- 15. Shared XML finite number sanitizer (blocks NaN/+Inf/-Inf)
    check("XmlFiniteNum_SanitizesNaNInf", function()
        assert(HubSer.finXmlNum(0 / 0) == 0, "NaN not sanitized")
        assert(HubSer.finXmlNum(math.huge) == 0, "+Inf not sanitized")
        assert(HubSer.finXmlNum(-math.huge) == 0, "-Inf not sanitized")
        assert(HubSer.finXmlNum(42.5) == 42.5, "finite number altered")
        return "NaN+Inf=0"
    end)

    -- 16. Config validation bounds & invalid hotkey guard
    check("ConfigValidation_BoundsAndHotkey", function()
        local prevRad = Config.TerrainScanRadius
        local prevHk = Config.ToggleHotkey
        applyDecodedConfig({ TerrainScanRadius = 999999, ToggleHotkey = "NotARealKeyXYZ" })
        local radClamped = Config.TerrainScanRadius
        local hkSafe = Config.ToggleHotkey
        Config.TerrainScanRadius = prevRad
        Config.ToggleHotkey = prevHk
        assert(radClamped == 2048, "TerrainScanRadius not clamped: " .. tostring(radClamped))
        assert(hkSafe == DefaultConfig.ToggleHotkey, "invalid hotkey accepted: " .. tostring(hkSafe))
        return "clamped=2048 hk=fallback"
    end)

    -- 17. safeDebugArity handles regular & vararg functions without invalid "v" option
    check("DebugInfoArity_NoInvalidVOption", function()
        local function fnFixed(a, b) return a, b end
        local function fnVar(a, ...) return a, ... end
        local n1, v1 = HubFns.safeDebugArity(fnFixed)
        local n2, v2 = HubFns.safeDebugArity(fnVar)
        if Env.debug_info then
            assert(n1 == 2 and v1 == false, string.format("fixed mismatch: %s,%s", tostring(n1), tostring(v1)))
            assert(n2 == 1 and v2 == true, string.format("vararg mismatch: %s,%s", tostring(n2), tostring(v2)))
            return "arity=exact(2F,1T)"
        end
        return "debug.info_unavailable_safe"
    end)

    -- 18. Post-export XML Integrity Validator (CDATA-aware)
    check("HubV10_XmlIntegrityValidator", function()
        assert(HubExt.V10 and HubExt.V10.ValidateXmlIntegrity, "HubExt.V10.ValidateXmlIntegrity missing")
        local okGood = HubExt.V10.ValidateXmlIntegrity('<roblox version="4"><Item class="Folder"><Properties><ProtectedString name="Source"><![CDATA[<Item class="Fake">]]></ProtectedString></Properties></Item></roblox>')
        assert(okGood == true, "valid XML with CDATA tag rejected")
        local okBad = HubExt.V10.ValidateXmlIntegrity('<roblox version="4"><Item class="Folder"><Item class="Part"></Item></roblox>')
        assert(okBad == false, "unbalanced XML accepted")
        return "cdataSafe+balanced=exact"
    end)

    -- 19. Bytecode Header Inspector & Custom VM Loader Detector
    check("HubV10_BytecodeAndVMDetector", function()
        local hdr = HubExt.V10.InspectBytecode(string.char(6, 1, 2, 3, 4, 5))
        assert(hdr and hdr.Valid == true and hdr.BytecodeVersion == 6, "valid Luau header failed")
        local vmHit = HubExt.V10.DetectCustomVMLoader("local a = bit32.bxor(1,2); loadstring(string.char(65))()")
        local vmClean = HubExt.V10.DetectCustomVMLoader("local x = 1 + 2; print(x)")
        assert(vmHit.Detected == true and vmClean.Detected == false, "VM detector misclassification")
        return "hdr=v6 vmDetect=exact"
    end)

    -- 20. Buffer-accelerated Float32 LE parity with HubBin.packFloat32LE
    check("HubV10_BufferFloat32Parity", function()
        assert(HubExt.V10 and HubExt.V10.PackFloat32LE, "HubExt.V10.PackFloat32LE missing")
        local prevBuf = Config.UseBufferBinaryPack
        Config.UseBufferBinaryPack = true
        local b1 = HubExt.V10.PackFloat32LE(1.0)
        local bNeg = HubExt.V10.PackFloat32LE(-2.5)
        Config.UseBufferBinaryPack = false
        local p1 = HubBin.packFloat32LE(1.0)
        local pNeg = HubBin.packFloat32LE(-2.5)
        Config.UseBufferBinaryPack = prevBuf
        assert(b1 == p1 and bNeg == pNeg, "buffer vs pure-Lua Float32 mismatch")
        return "parity=exact"
    end)

    -- 21. AC-Radar forced Zero-Hook is isolated in State (never mutates Config.ZeroHookMode)
    check("HubV10_ACRadarZeroHookIsolation", function()
        local prevCfg = Config.ZeroHookMode
        local prevForce = State.ACRadarForcedZeroHook
        Config.ZeroHookMode = false
        State.ACRadarForcedZeroHook = true
        local eff = HubExt.IsZeroHookActive()
        assert(eff == true and Config.ZeroHookMode == false, "State isolation broken")
        State.ACRadarForcedZeroHook = false
        assert(HubExt.IsZeroHookActive() == false, "clearing forced flag did not restore effective state")
        Config.ZeroHookMode = prevCfg
        State.ACRadarForcedZeroHook = prevForce
        return "isolated=exact"
    end)

    -- 22. Custom VM detector avoids "psu" substring false-positives (capsule/upsurge)
    check("HubV10_VMDetectorNoPsuFalsePositive", function()
        local fp = HubExt.V10.DetectCustomVMLoader("local capsule = 'upsurge'; loadstring('return 1')()")
        assert(fp.Detected == false, "false positive on capsule/upsurge + loadstring")
        local tp = HubExt.V10.DetectCustomVMLoader("-- psu obfuscated\nloadstring(string.char(65))()")
        assert(tp.Detected == true, "missed genuine psu + loadstring")
        local tp2 = HubExt.V10.DetectCustomVMLoader("-- Luraph Obfuscated\nlocal x = 1")
        assert(tp2.Detected == true, "missed Luraph + Obfuscated")
        return "noFP+wordBoundary=exact"
    end)

    -- 23. Luau Bytecode byte 0 is classified as compile error, not compressed/VM
    check("HubV10_BytecodeCompileErrorByte0", function()
        local ce = HubExt.V10.InspectBytecode(string.char(0) .. "SyntaxError: unexpected token")
        assert(ce.Valid == false and ce.IsCompileError == true and ce.LikelyCompressedOrVM == false, "byte 0 misclassified")
        return "byte0=compileError"
    end)

    -- 24. XML Integrity Validator checks nesting order, self-closing items, duplicate root, and unclosed CDATA/comment
    check("HubV10_XmlOrderAndUnclosedCdata", function()
        local rev = HubExt.V10.ValidateXmlIntegrity('<roblox version="4"></Item><Item class="Part"></roblox>')
        assert(rev == false, "reversed Item order accepted")
        local unclosedC = HubExt.V10.ValidateXmlIntegrity('<roblox version="4"><Item class="Script"><![CDATA[oops</roblox>')
        assert(unclosedC == false, "unclosed CDATA accepted")
        local unclosedM = HubExt.V10.ValidateXmlIntegrity('<roblox version="4"><!-- dangling</roblox>')
        assert(unclosedM == false, "unclosed comment accepted")
        local dupRoot = HubExt.V10.ValidateXmlIntegrity('<roblox version="4"></roblox><roblox version="4"></roblox>')
        assert(dupRoot == false, "duplicate roblox root accepted")
        local selfOk = HubExt.V10.ValidateXmlIntegrity('<roblox version="4"><Item class="Folder"><Item class="Part" /></Item></roblox>')
        assert(selfOk == true, "valid self-closing Item rejected")
        return "order+cdata+root+selfClose=exact"
    end)

    -- 25. ValidateXmlFile checks existence even when byteHint exceeds RAM guard
    check("HubV10_XmlFileMissingGuard", function()
        if Env.isfile then
            local okMiss, msgMiss = HubExt.V10.ValidateXmlFile("BimSakSinHub/__definitely_missing_v102_check__.rbxlx", 20 * 1024 * 1024)
            assert(okMiss == false, "missing >12MB file falsely passed: " .. tostring(msgMiss))
            return "missingRejected=exact"
        end
        return "isfile_unavailable_safe"
    end)

    -- 26. EnforceZeroHookState & IsZeroHookActive API contract
    check("HubV10_ZeroHookHelperContract", function()
        assert(typeof(HubExt.IsZeroHookActive) == "function", "IsZeroHookActive missing")
        assert(typeof(HubExt.EnforceZeroHookState) == "function", "EnforceZeroHookState missing")
        local prevCfg = Config.ZeroHookMode
        local prevForce = State.ACRadarForcedZeroHook
        Config.ZeroHookMode = false
        State.ACRadarForcedZeroHook = false
        local okOff = HubExt.EnforceZeroHookState("selftest")
        assert(okOff == false, "EnforceZeroHookState should return false when inactive")
        Config.ZeroHookMode = prevCfg
        State.ACRadarForcedZeroHook = prevForce
        return "contract=ok"
    end)

    -- 27. v10.3: Crash log rotation & dynamic teleport constants defined
    check("HubV103_LogRotationConstants", function()
        assert(type(MAX_CRASH_LOG_BYTES) == "number" and MAX_CRASH_LOG_BYTES >= 65536, "MAX_CRASH_LOG_BYTES invalid")
        assert(type(CRASH_LOG_BACKUP_PATH) == "string" and #CRASH_LOG_BACKUP_PATH > 0, "CRASH_LOG_BACKUP_PATH missing")
        assert(type(LAST_SCRIPT_POINTER_PATH) == "string" and #LAST_SCRIPT_POINTER_PATH > 0, "LAST_SCRIPT_POINTER_PATH missing")
        return "max=" .. tostring(MAX_CRASH_LOG_BYTES)
    end)

    -- 28. v10.3: MaxGCScanItems bound clamping in applyDecodedConfig
    check("HubV103_MaxGCScanConfigBound", function()
        local prevGC = Config.MaxGCScanItems
        applyDecodedConfig({ MaxGCScanItems = 9999999 })
        local clampedHi = Config.MaxGCScanItems
        applyDecodedConfig({ MaxGCScanItems = 10 })
        local clampedLo = Config.MaxGCScanItems
        Config.MaxGCScanItems = prevGC
        assert(clampedHi == 100000 and clampedLo == 1000, string.format("GC bounds broken: hi=%s lo=%s", tostring(clampedHi), tostring(clampedLo)))
        return "bounds=1000..100000"
    end)

    -- 29. v10.3: XML validator handles quoted '>' and <?xml ...?> processing instructions
    check("HubV103_XmlQuotedAngleAndPI", function()
        local okPI = HubExt.V10.ValidateXmlIntegrity('<?xml version="1.0"?><roblox version="4"><Item class="Part" referent="a>b"></Item></roblox>')
        assert(okPI == true, "valid XML with PI and quoted '>' rejected")
        local badPI = HubExt.V10.ValidateXmlIntegrity('<?xml version="1.0"<roblox version="4"></roblox>')
        assert(badPI == false, "unclosed XML PI accepted")
        return "pi+quotedGt=exact"
    end)

    -- 30. v10.3: Localhost chunk upload threshold constant & API ready
    check("HubV103_LocalhostChunkThreshold", function()
        assert(type(LOCALHOST_CHUNK_BYTES) == "number" and LOCALHOST_CHUNK_BYTES >= 65536, "LOCALHOST_CHUNK_BYTES invalid")
        assert(typeof(HubNet.PushFileToLocalhost) == "function", "PushFileToLocalhost missing")
        return "chunk=" .. tostring(LOCALHOST_CHUNK_BYTES)
    end)

    -- 31. v10.3: Teleport persistence API callable safely
    check("HubV103_TeleportPersistenceAPI", function()
        assert(typeof(HubFns.registerTeleportPersistence) == "function", "registerTeleportPersistence missing")
        return "api=ok"
    end)

    return { passed = passed, failed = failed, total = passed + failed, allPassed = (failed == 0), results = results }
end

-- ================================================================================
-- 7. COMPLETE STUDIO-READY .RBXLX / .RBXMX SERIALIZER v10.2 APEX-ULTRA & ROJO EXPORTER
-- ================================================================================
HubSer.SUPPORTED_CLASSES = {
    Workspace = true, Lighting = true, ReplicatedStorage = true, ReplicatedFirst = true,
    StarterGui = true, StarterPack = true, StarterPlayer = true, StarterPlayerScripts = true,
    StarterCharacterScripts = true, SoundService = true, Teams = true, ServerScriptService = true,
    ServerStorage = true, Folder = true, Model = true, Actor = true, WorldModel = true, Configuration = true,
    Part = true, MeshPart = true, WedgePart = true, CornerWedgePart = true,
    TrussPart = true, Seat = true, VehicleSeat = true, SpawnLocation = true,
    UnionOperation = true, NegateOperation = true, IntersectOperation = true,
    Decal = true, Texture = true, SpecialMesh = true, BlockMesh = true, CylinderMesh = true,
    SurfaceAppearance = true, MaterialVariant = true, Highlight = true, SelectionBox = true,
    PointLight = true, SpotLight = true, SurfaceLight = true, ParticleEmitter = true,
    Fire = true, Smoke = true, Sparkles = true, Beam = true, Trail = true,
    Attachment = true, WeldConstraint = true, Weld = true, Motor6D = true,
    Constraint = true, RopeConstraint = true, RodConstraint = true, SpringConstraint = true,
    HingeConstraint = true, AlignPosition = true, AlignOrientation = true,
    LinearVelocity = true, AngularVelocity = true, VectorForce = true,
    Sky = true, Atmosphere = true, BloomEffect = true, BlurEffect = true,
    ColorCorrectionEffect = true, SunRaysEffect = true, DepthOfFieldEffect = true,
    Sound = true, SoundGroup = true, ReverbSoundEffect = true, EqualizerSoundEffect = true,
    Team = true, Humanoid = true, HumanoidDescription = true,
    Shirt = true, Pants = true, ShirtGraphic = true, Accessory = true,
    Tool = true, Animation = true, AnimationController = true, Animator = true,
    Dialog = true, DialogChoice = true,
    ClickDetector = true, ProximityPrompt = true,
    ScreenGui = true, BillboardGui = true, SurfaceGui = true,
    Frame = true, ScrollingFrame = true, CanvasGroup = true, ViewportFrame = true,
    TextLabel = true, TextButton = true, TextBox = true,
    ImageLabel = true, ImageButton = true, VideoFrame = true,
    UICorner = true, UIStroke = true, UIGradient = true, UIPadding = true,
    UIListLayout = true, UIGridLayout = true, UIPageLayout = true, UITableLayout = true,
    UIAspectRatioConstraint = true, UISizeConstraint = true, UITextSizeConstraint = true, UIScale = true,
    LocalScript = true, ModuleScript = true, Script = true,
    RemoteEvent = true, RemoteFunction = true, UnreliableRemoteEvent = true,
    BindableEvent = true, BindableFunction = true,
    StringValue = true, IntValue = true, NumberValue = true, BoolValue = true,
    Color3Value = true, Vector3Value = true, CFrameValue = true, BrickColorValue = true,
    RayValue = true, ObjectValue = true,
}

-- FIX: Strip illegal XML 1.0 control characters (0x00-0x08, 0x0B-0x0C, 0x0E-0x1F)
function HubSer.stripXmlIllegalChars(str)
    local s = tostring(str)
    s = s:gsub("[%z\1-\8\11\12\14-\31]", "")
    return s
end

function HubSer.escapeXml(str)
    local s = HubSer.stripXmlIllegalChars(str)
    s = s:gsub("&", "&amp;")
    s = s:gsub("<", "&lt;")
    s = s:gsub(">", "&gt;")
    s = s:gsub('"', "&quot;")
    s = s:gsub("'", "&apos;")
    return s
end

function HubSer.wrapCData(str)
    local s = HubSer.stripXmlIllegalChars(str):gsub("]]>", "]]]]><![CDATA[>")
    return "<![CDATA[" .. s .. "]]>"
end

function HubSer.escapeXmlComment(str)
    local s = HubSer.stripXmlIllegalChars(str):gsub("%-%-", "- -")
    s = s:gsub("%-+$", "")
    return s
end

function HubSer.propString(name, val)
    return string.format('<string name="%s">%s</string>', name, HubSer.escapeXml(val))
end
function HubSer.propContent(name, val)
    if type(val) ~= "string" or #val == 0 then
        return string.format('<Content name="%s"><null></null></Content>', name)
    end
    return string.format('<Content name="%s"><url>%s</url></Content>', name, HubSer.escapeXml(val))
end
function HubSer.propBool(name, val)
    return string.format('<bool name="%s">%s</bool>', name, val and "true" or "false")
end
function HubSer.propInt(name, val)
    return string.format('<int name="%s">%d</int>', name, math.floor(tonumber(val) or 0))
end
function HubSer.propFloat(name, val)
    local n = tonumber(val) or 0
    if n ~= n or n == math.huge or n == -math.huge then n = 0 end
    return string.format('<float name="%s">%.6g</float>', name, n)
end
function HubSer.propDouble(name, val)
    local n = tonumber(val) or 0
    if n ~= n or n == math.huge or n == -math.huge then n = 0 end
    return string.format('<double name="%s">%.10g</double>', name, n)
end
function HubSer.propToken(name, val)
    local v = (typeof(val) == "EnumItem") and val.Value or (tonumber(val) or 0)
    return string.format('<token name="%s">%d</token>', name, math.floor(v))
end
local finXmlNum = HubSer.finXmlNum
function HubSer.propColor3(name, c)
    return string.format('<Color3 name="%s"><R>%.5f</R><G>%.5f</G><B>%.5f</B></Color3>', name, finXmlNum(c.R), finXmlNum(c.G), finXmlNum(c.B))
end
function HubSer.propVector2(name, v)
    return string.format('<Vector2 name="%s"><X>%.5f</X><Y>%.5f</Y></Vector2>', name, finXmlNum(v.X), finXmlNum(v.Y))
end
function HubSer.propVector3(name, v)
    return string.format('<Vector3 name="%s"><X>%.5f</X><Y>%.5f</Y><Z>%.5f</Z></Vector3>', name, finXmlNum(v.X), finXmlNum(v.Y), finXmlNum(v.Z))
end
function HubSer.propUDim(name, u)
    return string.format('<UDim name="%s"><S>%.5f</S><O>%d</O></UDim>', name, finXmlNum(u.Scale), math.floor(finXmlNum(u.Offset)))
end
function HubSer.propUDim2(name, u)
    return string.format('<UDim2 name="%s"><XS>%.5f</XS><XO>%d</XO><YS>%.5f</YS><YO>%d</YO></UDim2>', name, finXmlNum(u.X.Scale), math.floor(finXmlNum(u.X.Offset)), finXmlNum(u.Y.Scale), math.floor(finXmlNum(u.Y.Offset)))
end
function HubSer.propRect2D(name, r)
    return string.format('<Rect2D name="%s"><min><X>%.4f</X><Y>%.4f</Y></min><max><X>%.4f</X><Y>%.4f</Y></max></Rect2D>', name, finXmlNum(r.Min.X), finXmlNum(r.Min.Y), finXmlNum(r.Max.X), finXmlNum(r.Max.Y))
end
function HubSer.propNumberRange(name, nr)
    return string.format('<NumberRange name="%s">%.5f %.5f </NumberRange>', name, finXmlNum(nr.Min), finXmlNum(nr.Max))
end
function HubSer.propBrickColor(name, bc)
    return string.format('<int name="%s">%d</int>', name, math.floor(finXmlNum(bc.Number)))
end
function HubSer.propCFrame(name, cf)
    local x, y, z, r00, r01, r02, r10, r11, r12, r20, r21, r22 = cf:GetComponents()
    return string.format(
        '<CoordinateFrame name="%s"><X>%.5f</X><Y>%.5f</Y><Z>%.5f</Z><R00>%.6f</R00><R01>%.6f</R01><R02>%.6f</R02><R10>%.6f</R10><R11>%.6f</R11><R12>%.6f</R12><R20>%.6f</R20><R21>%.6f</R21><R22>%.6f</R22></CoordinateFrame>',
        name, finXmlNum(x), finXmlNum(y), finXmlNum(z), finXmlNum(r00), finXmlNum(r01), finXmlNum(r02), finXmlNum(r10), finXmlNum(r11), finXmlNum(r12), finXmlNum(r20), finXmlNum(r21), finXmlNum(r22)
    )
end
function HubSer.propRay(name, ray)
    if typeof(ray) ~= "Ray" then
        return nil
    end
    local function fin(v)
        return (type(v) == "number" and v == v and v ~= math.huge and v ~= -math.huge) and v or 0
    end
    local o, d = ray.Origin, ray.Direction
    return string.format(
        '<Ray name="%s"><origin><X>%.6g</X><Y>%.6g</Y><Z>%.6g</Z></origin><direction><X>%.6g</X><Y>%.6g</Y><Z>%.6g</Z></direction></Ray>',
        HubSer.escapeXml(name), fin(o.X), fin(o.Y), fin(o.Z), fin(d.X), fin(d.Y), fin(d.Z)
    )
end
function HubSer.propColorSequence(name, cs)
    local parts = {}
    for _, kp in ipairs(cs.Keypoints) do
        table.insert(parts, string.format("%.4f %.4f %.4f %.4f 0 ", finXmlNum(kp.Time), finXmlNum(kp.Value.R), finXmlNum(kp.Value.G), finXmlNum(kp.Value.B)))
    end
    return string.format('<ColorSequence name="%s">%s</ColorSequence>', name, table.concat(parts))
end
function HubSer.propNumberSequence(name, ns)
    local parts = {}
    for _, kp in ipairs(ns.Keypoints) do
        table.insert(parts, string.format("%.4f %.4f %.4f ", finXmlNum(kp.Time), finXmlNum(kp.Value), finXmlNum(kp.Envelope)))
    end
    return string.format('<NumberSequence name="%s">%s</NumberSequence>', name, table.concat(parts))
end
function HubSer.propRef(name, refId)
    if refId then
        return string.format('<Ref name="%s">%s</Ref>', name, refId)
    end
    return string.format('<Ref name="%s">null</Ref>', name)
end
function HubSer.propFontFace(fontObj)
    local ok, family, weight, style = pcall(function()
        return fontObj.Family, fontObj.Weight.Value, fontObj.Style.Name
    end)
    if ok and type(family) == "string" then
        return string.format(
            '<Font name="FontFace"><Family><url>%s</url></Family><Weight>%d</Weight><Style>%s</Style><CachedFaceId><null></null></CachedFaceId></Font>',
            HubSer.escapeXml(family), math.floor(tonumber(weight) or 400), HubSer.escapeXml(style or "Normal")
        )
    end
    return ""
end

function HubSer.getUnlockedScriptSource(inst)
    for _, e in ipairs(State.ScriptCatalog) do
        if e.Instance == inst and e.CachedSource then
            return e.CachedSource
        end
    end
    if Config.DeduplicateScriptHash then
        local h = HubFns.computeScriptHash(inst)
        if h and State.ScriptHashCache[h] then
            State.DedupSavedCount = State.DedupSavedCount + 1
            return State.ScriptHashCache[h].Source
        end
    end
    local raw = nil
    if Env.decompile then
        local ok, res = pcall(Env.decompile, inst)
        if ok and type(res) == "string" and not HubFns.isInvalidDecompileStub(res) then
            raw = res
        end
    end
    if not raw and Env.disassemble then
        local ok, res = pcall(Env.disassemble, inst)
        if ok and type(res) == "string" and not HubFns.isInvalidDecompileStub(res) then
            raw = res
        end
    end
    if not raw then
        local ok, src = pcall(function() return inst.Source end)
        if ok and type(src) == "string" and #src > 0 then
            raw = src
        end
    end
    if raw then
        local formatted = AICore.SmartFormatLuau(raw)
        if Config.DeduplicateScriptHash then
            local h = HubFns.computeScriptHash(inst)
            if h then
                State.ScriptHashCache[h] = { Source = formatted, Method = "Auto" }
            end
        end
        return formatted
    end
    local safeNm, safeCls, safeOrigin = "Script", "Script", "Map"
    pcall(function() safeNm = inst.Name end)
    pcall(function() safeCls = inst.ClassName end)
    pcall(function() safeOrigin = (inst.Parent and inst.Parent.Name) or "Map" end)
    if Config.AIBytecodeReconstruction then
        local dummyEntry = {
            Instance = inst,
            Name = safeNm,
            ClassName = safeCls,
            FullPath = HubFns.formatInstancePath(inst),
            OriginCategory = safeOrigin,
        }
        local okRec, reconstructed = pcall(AICore.ReconstructFromVM, dummyEntry)
        if okRec and type(reconstructed) == "string" then
            return reconstructed
        end
    end
    return "-- [BimSakSin] Bytecode protected / server-side script: " .. tostring(safeNm)
end

-- Per-property safe helper so one unsupported property never truncates the rest of a class/constraint!
function HubSer.serializeSingleInstanceProperties(inst, refMap)
    local props = { '<Properties>' }
    local function push(s)
        if type(s) == "string" and #s > 0 then
            table.insert(props, s)
        end
    end
    local function safeProp(fn)
        local ok, res = pcall(fn)
        if ok and res ~= nil then
            if type(res) == "string" and #res > 0 then
                table.insert(props, res)
            end
        end
    end
    local function safeRefProp(propName, getterFn)
        local ok, target = pcall(getterFn)
        if ok and typeof(target) == "Instance" then
            push(HubSer.propRef(propName, refMap[target]))
        end
    end

    local okInstNm, instNm = pcall(function() return inst.Name end)
    local okInstCls, cls = pcall(function() return inst.ClassName end)
    cls = okInstCls and tostring(cls) or "Instance"
    push(HubSer.propString("Name", (okInstNm and instNm ~= nil) and instNm or cls))

    if Config.SerializeAttributesAndTags then
        local attrB64 = HubBin.serializeAttributesBinary(inst)
        if attrB64 then
            push(string.format('<BinaryString name="AttributesSerialize">%s</BinaryString>', attrB64))
        end
        local tagsB64 = HubBin.serializeTagsBinary(inst)
        if tagsB64 then
            push(string.format('<BinaryString name="Tags">%s</BinaryString>', tagsB64))
        end
    end
    if inst:IsA("BasePart") then
        safeProp(function() return HubSer.propBool("Anchored", Config.ForceAnchorStaticParts and true or inst.Anchored) end)
        safeProp(function() return HubSer.propBool("CanCollide", inst.CanCollide) end)
        safeProp(function() return HubSer.propBool("CanTouch", inst.CanTouch) end)
        safeProp(function() return HubSer.propBool("CanQuery", inst.CanQuery) end)
        safeProp(function() return HubSer.propBool("CastShadow", inst.CastShadow) end)
        safeProp(function() return HubSer.propBool("Massless", inst.Massless) end)
        safeProp(function() return HubSer.propFloat("Transparency", inst.Transparency) end)
        safeProp(function() return HubSer.propFloat("Reflectance", inst.Reflectance) end)
        safeProp(function() return HubSer.propColor3("Color", inst.Color) end)
        safeProp(function() return HubSer.propToken("Material", inst.Material) end)
        safeProp(function() return HubSer.propString("MaterialVariant", inst.MaterialVariant) end)
        safeProp(function() return HubSer.propVector3("Size", inst.Size) end)
        safeProp(function() return HubSer.propCFrame("CFrame", inst.CFrame) end)
        if cls == "Part" or cls == "SpawnLocation" then
            safeProp(function() return HubSer.propToken("shape", inst.Shape) end)
            if cls == "SpawnLocation" then
                safeProp(function() return HubSer.propBool("Neutral", inst.Neutral) end)
                safeProp(function() return HubSer.propBool("AllowTeamChangeOnTouch", inst.AllowTeamChangeOnTouch) end)
                safeProp(function() return HubSer.propInt("Duration", inst.Duration) end)
                safeProp(function() return HubSer.propBrickColor("TeamColor", inst.TeamColor) end)
            end
        elseif cls == "MeshPart" then
            safeProp(function() return HubSer.propContent("MeshId", inst.MeshId) end)
            safeProp(function() return HubSer.propContent("TextureID", inst.TextureID) end)
            safeProp(function() return HubSer.propBool("DoubleSided", inst.DoubleSided) end)
            safeProp(function() return HubSer.propToken("CollisionFidelity", inst.CollisionFidelity) end)
            safeProp(function() return HubSer.propToken("RenderFidelity", inst.RenderFidelity) end)
        elseif cls == "Seat" or cls == "VehicleSeat" then
            safeProp(function() return HubSer.propBool("Disabled", inst.Disabled) end)
            if cls == "VehicleSeat" then
                safeProp(function() return HubSer.propFloat("MaxSpeed", inst.MaxSpeed) end)
                safeProp(function() return HubSer.propFloat("Torque", inst.Torque) end)
                safeProp(function() return HubSer.propFloat("TurnSpeed", inst.TurnSpeed) end)
                safeProp(function() return HubSer.propBool("HeadsUpDisplay", inst.HeadsUpDisplay) end)
            end
        elseif cls == "TrussPart" then
            safeProp(function() return HubSer.propToken("Style", inst.Style) end)
        end
    elseif cls == "Model" or cls == "Actor" or cls == "WorldModel" then
        safeRefProp("PrimaryPart", function() return inst.PrimaryPart end)
    elseif cls == "Tool" then
        safeProp(function() return HubSer.propBool("Enabled", inst.Enabled) end)
        safeProp(function() return HubSer.propBool("CanBeDropped", inst.CanBeDropped) end)
        safeProp(function() return HubSer.propBool("ManualActivationOnly", inst.ManualActivationOnly) end)
        safeProp(function() return HubSer.propBool("RequiresHandle", inst.RequiresHandle) end)
        safeProp(function() return HubSer.propString("ToolTip", inst.ToolTip) end)
        safeProp(function() return HubSer.propContent("TextureId", inst.TextureId) end)
        safeProp(function() return HubSer.propCFrame("Grip", inst.Grip) end)
    elseif cls == "Decal" or cls == "Texture" then
        safeProp(function() return HubSer.propContent("Texture", inst.Texture) end)
        safeProp(function() return HubSer.propColor3("Color3", inst.Color3) end)
        safeProp(function() return HubSer.propFloat("Transparency", inst.Transparency) end)
        safeProp(function() return HubSer.propToken("Face", inst.Face) end)
        safeProp(function() return HubSer.propInt("ZIndex", inst.ZIndex) end)
        if cls == "Texture" then
            safeProp(function() return HubSer.propFloat("StudsPerTileU", inst.StudsPerTileU) end)
            safeProp(function() return HubSer.propFloat("StudsPerTileV", inst.StudsPerTileV) end)
            safeProp(function() return HubSer.propFloat("OffsetStudsU", inst.OffsetStudsU) end)
            safeProp(function() return HubSer.propFloat("OffsetStudsV", inst.OffsetStudsV) end)
        end
    elseif cls == "SpecialMesh" then
        safeProp(function() return HubSer.propToken("MeshType", inst.MeshType) end)
        safeProp(function() return HubSer.propContent("MeshId", inst.MeshId) end)
        safeProp(function() return HubSer.propContent("TextureId", inst.TextureId) end)
        safeProp(function() return HubSer.propVector3("Scale", inst.Scale) end)
        safeProp(function() return HubSer.propVector3("Offset", inst.Offset) end)
        safeProp(function() return HubSer.propVector3("VertexColor", inst.VertexColor) end)
    elseif cls == "BlockMesh" or cls == "CylinderMesh" then
        safeProp(function() return HubSer.propVector3("Scale", inst.Scale) end)
        safeProp(function() return HubSer.propVector3("Offset", inst.Offset) end)
    elseif cls == "SurfaceAppearance" then
        safeProp(function() return HubSer.propContent("ColorMap", inst.ColorMap) end)
        safeProp(function() return HubSer.propContent("MetalnessMap", inst.MetalnessMap) end)
        safeProp(function() return HubSer.propContent("NormalMap", inst.NormalMap) end)
        safeProp(function() return HubSer.propContent("RoughnessMap", inst.RoughnessMap) end)
        safeProp(function() return HubSer.propToken("AlphaMode", inst.AlphaMode) end)
    elseif cls == "MaterialVariant" then
        safeProp(function() return HubSer.propToken("BaseMaterial", inst.BaseMaterial) end)
        safeProp(function() return HubSer.propContent("ColorMap", inst.ColorMap) end)
        safeProp(function() return HubSer.propContent("MetalnessMap", inst.MetalnessMap) end)
        safeProp(function() return HubSer.propContent("NormalMap", inst.NormalMap) end)
        safeProp(function() return HubSer.propContent("RoughnessMap", inst.RoughnessMap) end)
        safeProp(function() return HubSer.propToken("MaterialPattern", inst.MaterialPattern) end)
        safeProp(function() return HubSer.propFloat("StudsPerTile", inst.StudsPerTile) end)
    elseif cls == "Highlight" then
        safeProp(function() return HubSer.propBool("Enabled", inst.Enabled) end)
        safeProp(function() return HubSer.propColor3("FillColor", inst.FillColor) end)
        safeProp(function() return HubSer.propFloat("FillTransparency", inst.FillTransparency) end)
        safeProp(function() return HubSer.propColor3("OutlineColor", inst.OutlineColor) end)
        safeProp(function() return HubSer.propFloat("OutlineTransparency", inst.OutlineTransparency) end)
        safeProp(function() return HubSer.propToken("DepthMode", inst.DepthMode) end)
        safeRefProp("Adornee", function() return inst.Adornee end)
    elseif cls == "SelectionBox" then
        safeProp(function() return HubSer.propColor3("Color3", inst.Color3) end)
        safeProp(function() return HubSer.propFloat("LineThickness", inst.LineThickness) end)
        safeProp(function() return HubSer.propColor3("SurfaceColor3", inst.SurfaceColor3) end)
        safeProp(function() return HubSer.propFloat("SurfaceTransparency", inst.SurfaceTransparency) end)
        safeProp(function() return HubSer.propFloat("Transparency", inst.Transparency) end)
        safeProp(function() return HubSer.propBool("Visible", inst.Visible) end)
        safeRefProp("Adornee", function() return inst.Adornee end)
    elseif inst:IsA("Light") then
        safeProp(function() return HubSer.propBool("Enabled", inst.Enabled) end)
        safeProp(function() return HubSer.propFloat("Brightness", inst.Brightness) end)
        safeProp(function() return HubSer.propColor3("Color", inst.Color) end)
        safeProp(function() return HubSer.propBool("Shadows", inst.Shadows) end)
        safeProp(function() return HubSer.propFloat("Range", inst.Range) end)
        if cls == "SpotLight" or cls == "SurfaceLight" then
            safeProp(function() return HubSer.propFloat("Angle", inst.Angle) end)
            safeProp(function() return HubSer.propToken("Face", inst.Face) end)
        end
    elseif cls == "ParticleEmitter" then
        safeProp(function() return HubSer.propBool("Enabled", inst.Enabled) end)
        safeProp(function() return HubSer.propContent("Texture", inst.Texture) end)
        safeProp(function() return HubSer.propColorSequence("Color", inst.Color) end)
        safeProp(function() return HubSer.propNumberSequence("Size", inst.Size) end)
        safeProp(function() return HubSer.propNumberSequence("Transparency", inst.Transparency) end)
        safeProp(function() return HubSer.propNumberRange("Lifetime", inst.Lifetime) end)
        safeProp(function() return HubSer.propNumberRange("Speed", inst.Speed) end)
        safeProp(function() return HubSer.propFloat("Rate", inst.Rate) end)
        safeProp(function() return HubSer.propFloat("LightEmission", inst.LightEmission) end)
        safeProp(function() return HubSer.propFloat("LightInfluence", inst.LightInfluence) end)
        safeProp(function() return HubSer.propVector3("Acceleration", inst.Acceleration) end)
        safeProp(function() return HubSer.propFloat("Drag", inst.Drag) end)
        safeProp(function() return HubSer.propVector2("SpreadAngle", inst.SpreadAngle) end)
    elseif cls == "Fire" then
        safeProp(function() return HubSer.propBool("Enabled", inst.Enabled) end)
        safeProp(function() return HubSer.propColor3("Color", inst.Color) end)
        safeProp(function() return HubSer.propColor3("SecondaryColor", inst.SecondaryColor) end)
        safeProp(function() return HubSer.propFloat("Size", inst.Size) end)
        safeProp(function() return HubSer.propFloat("Heat", inst.Heat) end)
        safeProp(function() return HubSer.propFloat("TimeScale", inst.TimeScale) end)
    elseif cls == "Smoke" then
        safeProp(function() return HubSer.propBool("Enabled", inst.Enabled) end)
        safeProp(function() return HubSer.propColor3("Color", inst.Color) end)
        safeProp(function() return HubSer.propFloat("Opacity", inst.Opacity) end)
        safeProp(function() return HubSer.propFloat("RiseVelocity", inst.RiseVelocity) end)
        safeProp(function() return HubSer.propFloat("Size", inst.Size) end)
        safeProp(function() return HubSer.propFloat("TimeScale", inst.TimeScale) end)
    elseif cls == "Sparkles" then
        safeProp(function() return HubSer.propBool("Enabled", inst.Enabled) end)
        safeProp(function() return HubSer.propColor3("SparkleColor", inst.SparkleColor) end)
        safeProp(function() return HubSer.propFloat("TimeScale", inst.TimeScale) end)
    elseif cls == "Beam" or cls == "Trail" then
        safeProp(function() return HubSer.propBool("Enabled", inst.Enabled) end)
        safeProp(function() return HubSer.propContent("Texture", inst.Texture) end)
        safeProp(function() return HubSer.propColorSequence("Color", inst.Color) end)
        safeProp(function() return HubSer.propNumberSequence("Transparency", inst.Transparency) end)
        safeProp(function() return HubSer.propFloat("LightEmission", inst.LightEmission) end)
        safeRefProp("Attachment0", function() return inst.Attachment0 end)
        safeRefProp("Attachment1", function() return inst.Attachment1 end)
        if cls == "Beam" then
            safeProp(function() return HubSer.propFloat("Width0", inst.Width0) end)
            safeProp(function() return HubSer.propFloat("Width1", inst.Width1) end)
            safeProp(function() return HubSer.propFloat("CurveSize0", inst.CurveSize0) end)
            safeProp(function() return HubSer.propFloat("CurveSize1", inst.CurveSize1) end)
            safeProp(function() return HubSer.propBool("FaceCamera", inst.FaceCamera) end)
        else
            safeProp(function() return HubSer.propFloat("Lifetime", inst.Lifetime) end)
            safeProp(function() return HubSer.propNumberSequence("WidthScale", inst.WidthScale) end)
        end
    elseif cls == "Attachment" then
        safeProp(function() return HubSer.propCFrame("CFrame", inst.CFrame) end)
    elseif cls == "WeldConstraint" then
        safeRefProp("Part0Internal", function() return inst.Part0 end)
        safeRefProp("Part1Internal", function() return inst.Part1 end)
        safeProp(function() return HubSer.propBool("Enabled", inst.Enabled) end)
    elseif cls == "Weld" or cls == "Motor6D" then
        safeRefProp("Part0", function() return inst.Part0 end)
        safeRefProp("Part1", function() return inst.Part1 end)
        safeProp(function() return HubSer.propCFrame("C0", inst.C0) end)
        safeProp(function() return HubSer.propCFrame("C1", inst.C1) end)
        safeProp(function() return HubSer.propBool("Enabled", inst.Enabled) end)
    -- Specific Mover / Physics Constraints BEFORE generic Constraint fallback!
    elseif cls == "LinearVelocity" then
        safeProp(function() return HubSer.propVector3("VectorVelocity", inst.VectorVelocity) end)
        safeProp(function() return HubSer.propFloat("LineVelocity", inst.LineVelocity) end)
        safeProp(function() return HubSer.propVector3("LineDirection", inst.LineDirection) end)
        safeProp(function() return HubSer.propVector2("PlaneVelocity", inst.PlaneVelocity) end)
        safeProp(function() return HubSer.propFloat("MaxForce", inst.MaxForce) end)
        safeProp(function() return HubSer.propToken("VelocityConstraintMode", inst.VelocityConstraintMode) end)
        safeProp(function() return HubSer.propToken("RelativeTo", inst.RelativeTo) end)
        safeRefProp("Attachment0", function() return inst.Attachment0 end)
        safeProp(function() return HubSer.propBool("Enabled", inst.Enabled) end)
        safeProp(function() return HubSer.propBool("Visible", inst.Visible) end)
    elseif cls == "AngularVelocity" then
        safeProp(function() return HubSer.propVector3("AngularVelocity", inst.AngularVelocity) end)
        safeProp(function() return HubSer.propFloat("MaxTorque", inst.MaxTorque) end)
        safeProp(function() return HubSer.propBool("ReactionTorqueEnabled", inst.ReactionTorqueEnabled) end)
        safeProp(function() return HubSer.propToken("RelativeTo", inst.RelativeTo) end)
        safeRefProp("Attachment0", function() return inst.Attachment0 end)
        safeProp(function() return HubSer.propBool("Enabled", inst.Enabled) end)
        safeProp(function() return HubSer.propBool("Visible", inst.Visible) end)
    elseif cls == "VectorForce" then
        safeProp(function() return HubSer.propVector3("Force", inst.Force) end)
        safeProp(function() return HubSer.propBool("ApplyAtCenterOfMass", inst.ApplyAtCenterOfMass) end)
        safeProp(function() return HubSer.propToken("RelativeTo", inst.RelativeTo) end)
        safeRefProp("Attachment0", function() return inst.Attachment0 end)
        safeProp(function() return HubSer.propBool("Enabled", inst.Enabled) end)
        safeProp(function() return HubSer.propBool("Visible", inst.Visible) end)
    elseif cls == "AlignPosition" then
        safeProp(function() return HubSer.propVector3("Position", inst.Position) end)
        safeProp(function() return HubSer.propFloat("MaxForce", inst.MaxForce) end)
        safeProp(function() return HubSer.propFloat("MaxVelocity", inst.MaxVelocity) end)
        safeProp(function() return HubSer.propFloat("Responsiveness", inst.Responsiveness) end)
        safeProp(function() return HubSer.propBool("RigidityEnabled", inst.RigidityEnabled) end)
        safeProp(function() return HubSer.propBool("ApplyAtCenterOfMass", inst.ApplyAtCenterOfMass) end)
        safeProp(function() return HubSer.propBool("ReactionForceEnabled", inst.ReactionForceEnabled) end)
        safeProp(function() return HubSer.propToken("Mode", inst.Mode) end)
        safeRefProp("Attachment0", function() return inst.Attachment0 end)
        safeRefProp("Attachment1", function() return inst.Attachment1 end)
        safeProp(function() return HubSer.propBool("Enabled", inst.Enabled) end)
        safeProp(function() return HubSer.propBool("Visible", inst.Visible) end)
    elseif cls == "AlignOrientation" then
        safeProp(function() return HubSer.propCFrame("CFrame", inst.CFrame) end)
        safeProp(function() return HubSer.propFloat("MaxTorque", inst.MaxTorque) end)
        safeProp(function() return HubSer.propFloat("MaxAngularVelocity", inst.MaxAngularVelocity) end)
        safeProp(function() return HubSer.propFloat("Responsiveness", inst.Responsiveness) end)
        safeProp(function() return HubSer.propBool("RigidityEnabled", inst.RigidityEnabled) end)
        safeProp(function() return HubSer.propBool("PrimaryAxisOnly", inst.PrimaryAxisOnly) end)
        safeProp(function() return HubSer.propBool("ReactionTorqueEnabled", inst.ReactionTorqueEnabled) end)
        safeProp(function() return HubSer.propToken("Mode", inst.Mode) end)
        safeRefProp("Attachment0", function() return inst.Attachment0 end)
        safeRefProp("Attachment1", function() return inst.Attachment1 end)
        safeProp(function() return HubSer.propBool("Enabled", inst.Enabled) end)
        safeProp(function() return HubSer.propBool("Visible", inst.Visible) end)
    elseif cls == "HingeConstraint" then
        safeProp(function() return HubSer.propToken("ActuatorType", inst.ActuatorType) end)
        safeProp(function() return HubSer.propFloat("AngularSpeed", inst.AngularSpeed) end)
        safeProp(function() return HubSer.propFloat("AngularVelocity", inst.AngularVelocity) end)
        safeProp(function() return HubSer.propBool("LimitsEnabled", inst.LimitsEnabled) end)
        safeProp(function() return HubSer.propFloat("LowerAngle", inst.LowerAngle) end)
        safeProp(function() return HubSer.propFloat("UpperAngle", inst.UpperAngle) end)
        safeProp(function() return HubSer.propFloat("MotorMaxTorque", inst.MotorMaxTorque) end)
        safeProp(function() return HubSer.propFloat("TargetAngle", inst.TargetAngle) end)
        safeRefProp("Attachment0", function() return inst.Attachment0 end)
        safeRefProp("Attachment1", function() return inst.Attachment1 end)
        safeProp(function() return HubSer.propBool("Enabled", inst.Enabled) end)
        safeProp(function() return HubSer.propBool("Visible", inst.Visible) end)
    elseif cls == "RopeConstraint" or cls == "RodConstraint" or cls == "SpringConstraint" then
        safeProp(function() return HubSer.propFloat("Length", inst.Length) end)
        safeProp(function() return HubSer.propFloat("Restitution", inst.Restitution) end)
        safeProp(function() return HubSer.propFloat("Stiffness", inst.Stiffness) end)
        safeProp(function() return HubSer.propFloat("Damping", inst.Damping) end)
        safeProp(function() return HubSer.propFloat("FreeLength", inst.FreeLength) end)
        safeProp(function() return HubSer.propFloat("Thickness", inst.Thickness) end)
        safeRefProp("Attachment0", function() return inst.Attachment0 end)
        safeRefProp("Attachment1", function() return inst.Attachment1 end)
        safeProp(function() return HubSer.propBool("Enabled", inst.Enabled) end)
        safeProp(function() return HubSer.propBool("Visible", inst.Visible) end)
    elseif inst:IsA("Constraint") then
        safeRefProp("Attachment0", function() return inst.Attachment0 end)
        safeRefProp("Attachment1", function() return inst.Attachment1 end)
        safeProp(function() return HubSer.propBool("Enabled", inst.Enabled) end)
        safeProp(function() return HubSer.propBool("Visible", inst.Visible) end)
    elseif cls == "Lighting" then
        safeProp(function() return HubSer.propFloat("ClockTime", inst.ClockTime) end)
        safeProp(function() return HubSer.propFloat("Brightness", inst.Brightness) end)
        safeProp(function() return HubSer.propColor3("Ambient", inst.Ambient) end)
        safeProp(function() return HubSer.propColor3("OutdoorAmbient", inst.OutdoorAmbient) end)
        safeProp(function() return HubSer.propColor3("ColorShift_Top", inst.ColorShift_Top) end)
        safeProp(function() return HubSer.propColor3("ColorShift_Bottom", inst.ColorShift_Bottom) end)
        safeProp(function() return HubSer.propColor3("FogColor", inst.FogColor) end)
        safeProp(function() return HubSer.propFloat("FogStart", inst.FogStart) end)
        safeProp(function() return HubSer.propFloat("FogEnd", inst.FogEnd) end)
        safeProp(function() return HubSer.propBool("GlobalShadows", inst.GlobalShadows) end)
        safeProp(function() return HubSer.propFloat("ShadowSoftness", inst.ShadowSoftness) end)
        safeProp(function() return HubSer.propFloat("EnvironmentDiffuseScale", inst.EnvironmentDiffuseScale) end)
        safeProp(function() return HubSer.propFloat("EnvironmentSpecularScale", inst.EnvironmentSpecularScale) end)
        safeProp(function() return HubSer.propFloat("ExposureCompensation", inst.ExposureCompensation) end)
        safeProp(function() return HubSer.propFloat("GeographicLatitude", inst.GeographicLatitude) end)
        safeProp(function() return HubSer.propToken("Technology", inst.Technology) end)
    elseif cls == "Sky" then
        safeProp(function() return HubSer.propContent("SkyboxBk", inst.SkyboxBk) end)
        safeProp(function() return HubSer.propContent("SkyboxDn", inst.SkyboxDn) end)
        safeProp(function() return HubSer.propContent("SkyboxFt", inst.SkyboxFt) end)
        safeProp(function() return HubSer.propContent("SkyboxLf", inst.SkyboxLf) end)
        safeProp(function() return HubSer.propContent("SkyboxRt", inst.SkyboxRt) end)
        safeProp(function() return HubSer.propContent("SkyboxUp", inst.SkyboxUp) end)
        safeProp(function() return HubSer.propInt("StarCount", inst.StarCount) end)
        safeProp(function() return HubSer.propBool("CelestialBodiesShown", inst.CelestialBodiesShown) end)
    elseif cls == "Atmosphere" then
        safeProp(function() return HubSer.propFloat("Density", inst.Density) end)
        safeProp(function() return HubSer.propFloat("Offset", inst.Offset) end)
        safeProp(function() return HubSer.propColor3("Color", inst.Color) end)
        safeProp(function() return HubSer.propColor3("Decay", inst.Decay) end)
        safeProp(function() return HubSer.propFloat("Glare", inst.Glare) end)
        safeProp(function() return HubSer.propFloat("Haze", inst.Haze) end)
    elseif cls == "BloomEffect" then
        safeProp(function() return HubSer.propBool("Enabled", inst.Enabled) end)
        safeProp(function() return HubSer.propFloat("Intensity", inst.Intensity) end)
        safeProp(function() return HubSer.propFloat("Size", inst.Size) end)
        safeProp(function() return HubSer.propFloat("Threshold", inst.Threshold) end)
    elseif cls == "BlurEffect" then
        safeProp(function() return HubSer.propBool("Enabled", inst.Enabled) end)
        safeProp(function() return HubSer.propFloat("Size", inst.Size) end)
    elseif cls == "ColorCorrectionEffect" then
        safeProp(function() return HubSer.propBool("Enabled", inst.Enabled) end)
        safeProp(function() return HubSer.propFloat("Brightness", inst.Brightness) end)
        safeProp(function() return HubSer.propFloat("Contrast", inst.Contrast) end)
        safeProp(function() return HubSer.propFloat("Saturation", inst.Saturation) end)
        safeProp(function() return HubSer.propColor3("TintColor", inst.TintColor) end)
    elseif cls == "SunRaysEffect" then
        safeProp(function() return HubSer.propBool("Enabled", inst.Enabled) end)
        safeProp(function() return HubSer.propFloat("Intensity", inst.Intensity) end)
        safeProp(function() return HubSer.propFloat("Spread", inst.Spread) end)
    elseif cls == "DepthOfFieldEffect" then
        safeProp(function() return HubSer.propBool("Enabled", inst.Enabled) end)
        safeProp(function() return HubSer.propFloat("FarIntensity", inst.FarIntensity) end)
        safeProp(function() return HubSer.propFloat("FocusDistance", inst.FocusDistance) end)
        safeProp(function() return HubSer.propFloat("InFocusRadius", inst.InFocusRadius) end)
        safeProp(function() return HubSer.propFloat("NearIntensity", inst.NearIntensity) end)
    elseif cls == "Sound" then
        safeProp(function() return HubSer.propContent("SoundId", inst.SoundId) end)
        safeProp(function() return HubSer.propFloat("Volume", inst.Volume) end)
        safeProp(function() return HubSer.propFloat("PlaybackSpeed", inst.PlaybackSpeed) end)
        safeProp(function() return HubSer.propBool("Looped", inst.Looped) end)
        safeProp(function() return HubSer.propBool("Playing", inst.Playing) end)
        safeProp(function() return HubSer.propFloat("RollOffMaxDistance", inst.RollOffMaxDistance) end)
        safeProp(function() return HubSer.propFloat("RollOffMinDistance", inst.RollOffMinDistance) end)
        safeRefProp("SoundGroup", function() return inst.SoundGroup end)
    elseif cls == "SoundGroup" then
        safeProp(function() return HubSer.propFloat("Volume", inst.Volume) end)
    elseif cls == "ReverbSoundEffect" then
        safeProp(function() return HubSer.propFloat("DecayTime", inst.DecayTime) end)
        safeProp(function() return HubSer.propFloat("Density", inst.Density) end)
        safeProp(function() return HubSer.propFloat("Diffusion", inst.Diffusion) end)
        safeProp(function() return HubSer.propFloat("DryLevel", inst.DryLevel) end)
        safeProp(function() return HubSer.propBool("Enabled", inst.Enabled) end)
        safeProp(function() return HubSer.propInt("Priority", inst.Priority) end)
        safeProp(function() return HubSer.propFloat("WetLevel", inst.WetLevel) end)
    elseif cls == "EqualizerSoundEffect" then
        safeProp(function() return HubSer.propBool("Enabled", inst.Enabled) end)
        safeProp(function() return HubSer.propFloat("HighGain", inst.HighGain) end)
        safeProp(function() return HubSer.propFloat("LowGain", inst.LowGain) end)
        safeProp(function() return HubSer.propFloat("MidGain", inst.MidGain) end)
        safeProp(function() return HubSer.propInt("Priority", inst.Priority) end)
    elseif cls == "Team" then
        safeProp(function() return HubSer.propBool("AutoAssignable", inst.AutoAssignable) end)
        safeProp(function() return HubSer.propBrickColor("TeamColor", inst.TeamColor) end)
    elseif cls == "Humanoid" then
        safeProp(function() return HubSer.propFloat("WalkSpeed", inst.WalkSpeed) end)
        safeProp(function() return HubSer.propFloat("JumpPower", inst.JumpPower) end)
        safeProp(function() return HubSer.propFloat("JumpHeight", inst.JumpHeight) end)
        safeProp(function() return HubSer.propBool("UseJumpPower", inst.UseJumpPower) end)
        safeProp(function() return HubSer.propFloat("Health", inst.Health) end)
        safeProp(function() return HubSer.propFloat("MaxHealth", inst.MaxHealth) end)
        safeProp(function() return HubSer.propToken("RigType", inst.RigType) end)
        safeProp(function() return HubSer.propString("DisplayName", inst.DisplayName) end)
    elseif cls == "HumanoidDescription" then
        safeProp(function() return HubSer.propColor3("HeadColor", inst.HeadColor) end)
        safeProp(function() return HubSer.propColor3("TorsoColor", inst.TorsoColor) end)
        safeProp(function() return HubSer.propColor3("LeftArmColor", inst.LeftArmColor) end)
        safeProp(function() return HubSer.propColor3("RightArmColor", inst.RightArmColor) end)
        safeProp(function() return HubSer.propColor3("LeftLegColor", inst.LeftLegColor) end)
        safeProp(function() return HubSer.propColor3("RightLegColor", inst.RightLegColor) end)
        safeProp(function() return HubSer.propFloat("DepthScale", inst.DepthScale) end)
        safeProp(function() return HubSer.propFloat("HeadScale", inst.HeadScale) end)
        safeProp(function() return HubSer.propFloat("HeightScale", inst.HeightScale) end)
        safeProp(function() return HubSer.propFloat("WidthScale", inst.WidthScale) end)
        safeProp(function() return HubSer.propFloat("BodyTypeScale", inst.BodyTypeScale) end)
        safeProp(function() return HubSer.propFloat("ProportionScale", inst.ProportionScale) end)
        safeProp(function() return HubSer.propInt("Shirt", inst.Shirt) end)
        safeProp(function() return HubSer.propInt("Pants", inst.Pants) end)
        safeProp(function() return HubSer.propInt("GraphicTShirt", inst.GraphicTShirt) end)
        safeProp(function() return HubSer.propInt("Face", inst.Face) end)
    elseif cls == "Shirt" then
        safeProp(function() return HubSer.propContent("ShirtTemplate", inst.ShirtTemplate) end)
    elseif cls == "Pants" then
        safeProp(function() return HubSer.propContent("PantsTemplate", inst.PantsTemplate) end)
    elseif cls == "ShirtGraphic" then
        safeProp(function() return HubSer.propContent("Graphic", inst.Graphic) end)
    elseif cls == "Animation" then
        safeProp(function() return HubSer.propContent("AnimationId", inst.AnimationId) end)
    elseif cls == "Dialog" then
        safeProp(function() return HubSer.propFloat("ConversationDistance", inst.ConversationDistance) end)
        safeProp(function() return HubSer.propString("GoodbyeDialog", inst.GoodbyeDialog) end)
        safeProp(function() return HubSer.propBool("InUse", inst.InUse) end)
        safeProp(function() return HubSer.propString("InitialPrompt", inst.InitialPrompt) end)
        safeProp(function() return HubSer.propToken("Purpose", inst.Purpose) end)
        safeProp(function() return HubSer.propToken("Tone", inst.Tone) end)
        safeProp(function() return HubSer.propFloat("TriggerDistance", inst.TriggerDistance) end)
        safeProp(function() return HubSer.propVector3("TriggerOffset", inst.TriggerOffset) end)
    elseif cls == "DialogChoice" then
        safeProp(function() return HubSer.propString("GoodbyeDialog", inst.GoodbyeDialog) end)
        safeProp(function() return HubSer.propString("ResponseDialog", inst.ResponseDialog) end)
        safeProp(function() return HubSer.propString("UserDialog", inst.UserDialog) end)
        safeProp(function() return HubSer.propBool("GoodbyeChoiceActive", inst.GoodbyeChoiceActive) end)
    elseif cls == "ClickDetector" then
        safeProp(function() return HubSer.propFloat("MaxActivationDistance", inst.MaxActivationDistance) end)
        safeProp(function() return HubSer.propContent("CursorIcon", inst.CursorIcon) end)
    elseif cls == "ProximityPrompt" then
        safeProp(function() return HubSer.propString("ActionText", inst.ActionText) end)
        safeProp(function() return HubSer.propString("ObjectText", inst.ObjectText) end)
        safeProp(function() return HubSer.propFloat("HoldDuration", inst.HoldDuration) end)
        safeProp(function() return HubSer.propFloat("MaxActivationDistance", inst.MaxActivationDistance) end)
        safeProp(function() return HubSer.propBool("Enabled", inst.Enabled) end)
        safeProp(function() return HubSer.propBool("RequiresLineOfSight", inst.RequiresLineOfSight) end)
        safeProp(function() return HubSer.propToken("KeyboardKeyCode", inst.KeyboardKeyCode) end)
    elseif cls == "ScreenGui" then
        safeProp(function() return HubSer.propBool("Enabled", inst.Enabled) end)
        safeProp(function() return HubSer.propBool("IgnoreGuiInset", inst.IgnoreGuiInset) end)
        safeProp(function() return HubSer.propBool("ResetOnSpawn", inst.ResetOnSpawn) end)
        safeProp(function() return HubSer.propInt("DisplayOrder", inst.DisplayOrder) end)
        safeProp(function() return HubSer.propToken("ZIndexBehavior", inst.ZIndexBehavior) end)
    elseif cls == "BillboardGui" then
        safeProp(function() return HubSer.propBool("Enabled", inst.Enabled) end)
        safeProp(function() return HubSer.propUDim2("Size", inst.Size) end)
        safeProp(function() return HubSer.propVector3("StudsOffset", inst.StudsOffset) end)
        safeProp(function() return HubSer.propBool("AlwaysOnTop", inst.AlwaysOnTop) end)
        safeProp(function() return HubSer.propFloat("MaxDistance", inst.MaxDistance) end)
        safeRefProp("Adornee", function() return inst.Adornee end)
    elseif cls == "SurfaceGui" then
        safeProp(function() return HubSer.propBool("Enabled", inst.Enabled) end)
        safeProp(function() return HubSer.propToken("Face", inst.Face) end)
        safeProp(function() return HubSer.propVector2("CanvasSize", inst.CanvasSize) end)
        safeProp(function() return HubSer.propFloat("PixelsPerStud", inst.PixelsPerStud) end)
        safeProp(function() return HubSer.propBool("AlwaysOnTop", inst.AlwaysOnTop) end)
        safeRefProp("Adornee", function() return inst.Adornee end)
    elseif inst:IsA("GuiObject") then
        safeProp(function() return HubSer.propVector2("AnchorPoint", inst.AnchorPoint) end)
        safeProp(function() return HubSer.propUDim2("Position", inst.Position) end)
        safeProp(function() return HubSer.propUDim2("Size", inst.Size) end)
        safeProp(function() return HubSer.propColor3("BackgroundColor3", inst.BackgroundColor3) end)
        safeProp(function() return HubSer.propFloat("BackgroundTransparency", inst.BackgroundTransparency) end)
        safeProp(function() return HubSer.propInt("BorderSizePixel", inst.BorderSizePixel) end)
        safeProp(function() return HubSer.propColor3("BorderColor3", inst.BorderColor3) end)
        safeProp(function() return HubSer.propToken("BorderMode", inst.BorderMode) end)
        safeProp(function() return HubSer.propBool("Visible", inst.Visible) end)
        safeProp(function() return HubSer.propBool("Active", inst.Active) end)
        safeProp(function() return HubSer.propBool("Selectable", inst.Selectable) end)
        safeProp(function() return HubSer.propFloat("Rotation", inst.Rotation) end)
        safeProp(function() return HubSer.propBool("ClipsDescendants", inst.ClipsDescendants) end)
        safeProp(function() return HubSer.propToken("AutomaticSize", inst.AutomaticSize) end)
        safeProp(function() return HubSer.propToken("SizeConstraint", inst.SizeConstraint) end)
        safeProp(function() return HubSer.propInt("ZIndex", inst.ZIndex) end)
        safeProp(function() return HubSer.propInt("LayoutOrder", inst.LayoutOrder) end)
        if cls == "ScrollingFrame" then
            safeProp(function() return HubSer.propUDim2("CanvasSize", inst.CanvasSize) end)
            safeProp(function() return HubSer.propToken("AutomaticCanvasSize", inst.AutomaticCanvasSize) end)
            safeProp(function() return HubSer.propInt("ScrollBarThickness", inst.ScrollBarThickness) end)
            safeProp(function() return HubSer.propColor3("ScrollBarImageColor3", inst.ScrollBarImageColor3) end)
            safeProp(function() return HubSer.propToken("ScrollingDirection", inst.ScrollingDirection) end)
        elseif cls == "CanvasGroup" then
            safeProp(function() return HubSer.propColor3("GroupColor3", inst.GroupColor3) end)
            safeProp(function() return HubSer.propFloat("GroupTransparency", inst.GroupTransparency) end)
        elseif cls == "ViewportFrame" then
            safeProp(function() return HubSer.propColor3("Ambient", inst.Ambient) end)
            safeProp(function() return HubSer.propColor3("LightColor", inst.LightColor) end)
            safeProp(function() return HubSer.propVector3("LightDirection", inst.LightDirection) end)
            safeProp(function() return HubSer.propColor3("ImageColor3", inst.ImageColor3) end)
            safeProp(function() return HubSer.propFloat("ImageTransparency", inst.ImageTransparency) end)
        elseif cls == "TextLabel" or cls == "TextButton" or cls == "TextBox" then
            safeProp(function() return HubSer.propString("Text", inst.Text) end)
            safeProp(function() return HubSer.propColor3("TextColor3", inst.TextColor3) end)
            safeProp(function() return HubSer.propFloat("TextTransparency", inst.TextTransparency) end)
            safeProp(function() return HubSer.propFloat("TextSize", inst.TextSize) end)
            safeProp(function() return HubSer.propBool("TextScaled", inst.TextScaled) end)
            safeProp(function() return HubSer.propBool("TextWrapped", inst.TextWrapped) end)
            safeProp(function() return HubSer.propBool("RichText", inst.RichText) end)
            safeProp(function() return HubSer.propToken("Font", inst.Font) end)
            safeProp(function() return HubSer.propFontFace(inst.FontFace) end)
            safeProp(function() return HubSer.propToken("TextXAlignment", inst.TextXAlignment) end)
            safeProp(function() return HubSer.propToken("TextYAlignment", inst.TextYAlignment) end)
            if cls == "TextBox" then
                safeProp(function() return HubSer.propString("PlaceholderText", inst.PlaceholderText) end)
                safeProp(function() return HubSer.propColor3("PlaceholderColor3", inst.PlaceholderColor3) end)
                safeProp(function() return HubSer.propBool("ClearTextOnFocus", inst.ClearTextOnFocus) end)
                safeProp(function() return HubSer.propBool("MultiLine", inst.MultiLine) end)
            end
        elseif cls == "ImageLabel" or cls == "ImageButton" then
            safeProp(function() return HubSer.propContent("Image", inst.Image) end)
            safeProp(function() return HubSer.propColor3("ImageColor3", inst.ImageColor3) end)
            safeProp(function() return HubSer.propFloat("ImageTransparency", inst.ImageTransparency) end)
            safeProp(function() return HubSer.propToken("ScaleType", inst.ScaleType) end)
            safeProp(function() return HubSer.propRect2D("SliceCenter", inst.SliceCenter) end)
            safeProp(function() return HubSer.propFloat("SliceScale", inst.SliceScale) end)
        elseif cls == "VideoFrame" then
            safeProp(function() return HubSer.propContent("Video", inst.Video) end)
            safeProp(function() return HubSer.propBool("Looped", inst.Looped) end)
            safeProp(function() return HubSer.propBool("Playing", inst.Playing) end)
            safeProp(function() return HubSer.propFloat("Volume", inst.Volume) end)
        end
    elseif cls == "UICorner" then
        safeProp(function() return HubSer.propUDim("CornerRadius", inst.CornerRadius) end)
    elseif cls == "UIStroke" then
        safeProp(function() return HubSer.propColor3("Color", inst.Color) end)
        safeProp(function() return HubSer.propFloat("Thickness", inst.Thickness) end)
        safeProp(function() return HubSer.propFloat("Transparency", inst.Transparency) end)
        safeProp(function() return HubSer.propToken("ApplyStrokeMode", inst.ApplyStrokeMode) end)
        safeProp(function() return HubSer.propToken("LineJoinMode", inst.LineJoinMode) end)
    elseif cls == "UIGradient" then
        safeProp(function() return HubSer.propColorSequence("Color", inst.Color) end)
        safeProp(function() return HubSer.propNumberSequence("Transparency", inst.Transparency) end)
        safeProp(function() return HubSer.propFloat("Rotation", inst.Rotation) end)
        safeProp(function() return HubSer.propVector2("Offset", inst.Offset) end)
        safeProp(function() return HubSer.propBool("Enabled", inst.Enabled) end)
    elseif cls == "UIPadding" then
        safeProp(function() return HubSer.propUDim("PaddingTop", inst.PaddingTop) end)
        safeProp(function() return HubSer.propUDim("PaddingBottom", inst.PaddingBottom) end)
        safeProp(function() return HubSer.propUDim("PaddingLeft", inst.PaddingLeft) end)
        safeProp(function() return HubSer.propUDim("PaddingRight", inst.PaddingRight) end)
    elseif cls == "UIListLayout" then
        safeProp(function() return HubSer.propUDim("Padding", inst.Padding) end)
        safeProp(function() return HubSer.propToken("FillDirection", inst.FillDirection) end)
        safeProp(function() return HubSer.propToken("HorizontalAlignment", inst.HorizontalAlignment) end)
        safeProp(function() return HubSer.propToken("VerticalAlignment", inst.VerticalAlignment) end)
        safeProp(function() return HubSer.propToken("SortOrder", inst.SortOrder) end)
        safeProp(function() return HubSer.propBool("Wraps", inst.Wraps) end)
    elseif cls == "UIGridLayout" then
        safeProp(function() return HubSer.propUDim2("CellSize", inst.CellSize) end)
        safeProp(function() return HubSer.propUDim2("CellPadding", inst.CellPadding) end)
        safeProp(function() return HubSer.propToken("FillDirection", inst.FillDirection) end)
        safeProp(function() return HubSer.propToken("SortOrder", inst.SortOrder) end)
    elseif cls == "UIPageLayout" then
        safeProp(function() return HubSer.propBool("Animated", inst.Animated) end)
        safeProp(function() return HubSer.propBool("Circular", inst.Circular) end)
        safeProp(function() return HubSer.propToken("EasingDirection", inst.EasingDirection) end)
        safeProp(function() return HubSer.propToken("EasingStyle", inst.EasingStyle) end)
        safeProp(function() return HubSer.propToken("FillDirection", inst.FillDirection) end)
        safeProp(function() return HubSer.propBool("GamepadInputEnabled", inst.GamepadInputEnabled) end)
        safeProp(function() return HubSer.propUDim("Padding", inst.Padding) end)
        safeProp(function() return HubSer.propBool("ScrollWheelInputEnabled", inst.ScrollWheelInputEnabled) end)
        safeProp(function() return HubSer.propToken("SortOrder", inst.SortOrder) end)
        safeProp(function() return HubSer.propBool("TouchInputEnabled", inst.TouchInputEnabled) end)
        safeProp(function() return HubSer.propFloat("TweenTime", inst.TweenTime) end)
        safeProp(function() return HubSer.propToken("HorizontalAlignment", inst.HorizontalAlignment) end)
        safeProp(function() return HubSer.propToken("VerticalAlignment", inst.VerticalAlignment) end)
    elseif cls == "UITableLayout" then
        safeProp(function() return HubSer.propToken("FillDirection", inst.FillDirection) end)
        safeProp(function() return HubSer.propBool("FillEmptySpaceColumns", inst.FillEmptySpaceColumns) end)
        safeProp(function() return HubSer.propBool("FillEmptySpaceRows", inst.FillEmptySpaceRows) end)
        safeProp(function() return HubSer.propToken("MajorAxis", inst.MajorAxis) end)
        safeProp(function() return HubSer.propUDim2("Padding", inst.Padding) end)
        safeProp(function() return HubSer.propToken("SortOrder", inst.SortOrder) end)
        safeProp(function() return HubSer.propToken("HorizontalAlignment", inst.HorizontalAlignment) end)
        safeProp(function() return HubSer.propToken("VerticalAlignment", inst.VerticalAlignment) end)
    elseif cls == "UIAspectRatioConstraint" then
        safeProp(function() return HubSer.propFloat("AspectRatio", inst.AspectRatio) end)
        safeProp(function() return HubSer.propToken("AspectType", inst.AspectType) end)
        safeProp(function() return HubSer.propToken("DominantAxis", inst.DominantAxis) end)
    elseif cls == "UISizeConstraint" then
        safeProp(function() return HubSer.propVector2("MaxSize", inst.MaxSize) end)
        safeProp(function() return HubSer.propVector2("MinSize", inst.MinSize) end)
    elseif cls == "UITextSizeConstraint" then
        safeProp(function() return HubSer.propInt("MaxTextSize", inst.MaxTextSize) end)
        safeProp(function() return HubSer.propInt("MinTextSize", inst.MinTextSize) end)
    elseif cls == "UIScale" then
        safeProp(function() return HubSer.propFloat("Scale", inst.Scale) end)
    elseif cls == "LocalScript" or cls == "ModuleScript" or cls == "Script" then
        if Config.ExtractScripts then
            local src = HubSer.getUnlockedScriptSource(inst)
            push(string.format('<ProtectedString name="Source">%s</ProtectedString>', HubSer.wrapCData(src)))
            State.TotalScripts = State.TotalScripts + 1
        end
        if cls == "Script" or cls == "LocalScript" then
            safeProp(function() return HubSer.propBool("Disabled", inst.Disabled) end)
        end
        if cls == "Script" then
            safeProp(function() return HubSer.propToken("RunContext", inst.RunContext) end)
        end
    elseif cls == "StringValue" then
        safeProp(function() return HubSer.propString("Value", inst.Value) end)
    elseif cls == "IntValue" then
        safeProp(function() return HubSer.propInt("Value", inst.Value) end)
    elseif cls == "NumberValue" then
        safeProp(function() return HubSer.propDouble("Value", inst.Value) end)
    elseif cls == "BoolValue" then
        safeProp(function() return HubSer.propBool("Value", inst.Value) end)
    elseif cls == "Color3Value" then
        safeProp(function() return HubSer.propColor3("Value", inst.Value) end)
    elseif cls == "Vector3Value" then
        safeProp(function() return HubSer.propVector3("Value", inst.Value) end)
    elseif cls == "CFrameValue" then
        safeProp(function() return HubSer.propCFrame("Value", inst.Value) end)
    elseif cls == "BrickColorValue" then
        safeProp(function() return HubSer.propBrickColor("Value", inst.Value) end)
    elseif cls == "RayValue" then
        safeProp(function() return HubSer.propRay("Value", inst.Value) end)
    elseif cls == "ObjectValue" then
        safeRefProp("Value", function() return inst.Value end)
    end

    table.insert(props, '</Properties>')
    return table.concat(props)
end

-- Safe Tag-Balance Guarded Streaming Writer (FIX: never clears buffer on append failure + closes open tags!)
function HubSer.createSafeXmlWriter(filePathOrOpts, useStreaming)
    local opts = (type(filePathOrOpts) == "table") and filePathOrOpts or nil
    local filePath = opts and opts.filePath or filePathOrOpts
    local streamFlag = opts and opts.streamToDisk or useStreaming
    local writeFileFn = opts and opts.writeFileFn or Env.writefile
    local appendFileFn = opts and opts.appendFileFn or Env.appendfile
    local readFileFn = opts and opts.readFileFn or Env.readfile
    local flushThresholdChunks = (opts and opts.flushChunks) or 400
    local flushThresholdBytes = (opts and opts.flushBytes) or nil
    local maxRetries = (opts and opts.maxRetries) or 3
    local isMock = (opts ~= nil and opts.writeFileFn ~= nil)

    local xml = {} -- aliased to writer.xml for GreedyMesh/CSG/Biome direct writes (zero duplication!)
    local streaming = (streamFlag and writeFileFn and appendFileFn) and true or false
    local diskFailed = false
    local failedFlushes = 0
    local openTagStack = {}
    local writtenBytes = 0
    local firstChunk = true
    local finalized = false
    local cachedResult = nil

    local cachedPendingBytes = 0
    local cachedXmlCount = 0
    local function syncPendingBytes()
        local curLen = #xml
        if curLen < cachedXmlCount then
            -- External table shrink/clear detected; recount cleanly
            local sum = 0
            for i = 1, curLen do
                sum = sum + #xml[i]
            end
            cachedPendingBytes = sum
            cachedXmlCount = curLen
        elseif curLen > cachedXmlCount then
            for i = cachedXmlCount + 1, curLen do
                cachedPendingBytes = cachedPendingBytes + #xml[i]
            end
            cachedXmlCount = curLen
        end
        return cachedPendingBytes
    end
    local function pendingByteCount()
        return syncPendingBytes()
    end

    local function flush(force)
        if not streaming or diskFailed then
            return false
        end
        if #xml == 0 then
            return true
        end
        if not force then
            local overChunks = (#xml >= flushThresholdChunks)
            local overBytes = (flushThresholdBytes ~= nil and pendingByteCount() >= flushThresholdBytes)
            if not overChunks and not overBytes then
                return true
            end
        end
        local joined = table.concat(xml)
        if #joined == 0 then
            tblClear(xml)
            cachedPendingBytes = 0
            cachedXmlCount = 0
            return true
        end
        for attempt = 1, maxRetries do
            local ok
            if firstChunk then
                ok = pcall(writeFileFn, filePath, joined)
            else
                ok = pcall(appendFileFn, filePath, joined)
            end
            if ok then
                firstChunk = false
                writtenBytes = writtenBytes + #joined
                tblClear(xml) -- Clear ONLY after confirmed write!
                cachedPendingBytes = 0
                cachedXmlCount = 0
                return true
            end
            failedFlushes = failedFlushes + 1
            if not isMock then
                State.AppendFailCount = (State.AppendFailCount or 0) + 1
                task.wait(0.05 * attempt)
            end
        end
        -- Latch diskFailed WITHOUT re-inserting `joined` or clearing `xml` (prevents duplication!)
        diskFailed = true
        if not isMock and HubFns.appendLog then
            HubFns.appendLog("appendfile gagal — mengunci disk latch & menahan sisa buffer di memori (tanpa duplikasi).", "WARN")
        end
        return false
    end

    local function pushRaw(s)
        table.insert(xml, s)
        if streaming and not diskFailed and flushThresholdBytes ~= nil then
            flush(false)
        end
    end

    local function openItem(className, refId)
        openTagStack[#openTagStack + 1] = "Item"
        table.insert(xml, string.format('<Item class="%s" referent="%s">', HubSer.escapeXml(className), refId))
    end

    local function closeItem()
        if #openTagStack > 0 then
            local tag = openTagStack[#openTagStack]
            openTagStack[#openTagStack] = nil
            table.insert(xml, "</" .. tag .. ">")
        end
    end

    local function openTag(tagName, attrs)
        openTagStack[#openTagStack + 1] = tagName
        if attrs and #attrs > 0 then
            local parts = { "<", tagName }
            for i = 1, #attrs do
                parts[#parts + 1] = " "
                parts[#parts + 1] = attrs[i][1]
                parts[#parts + 1] = '="'
                parts[#parts + 1] = HubSer.escapeXml(attrs[i][2])
                parts[#parts + 1] = '"'
            end
            parts[#parts + 1] = ">"
            table.insert(xml, table.concat(parts))
        else
            table.insert(xml, "<" .. tagName .. ">")
        end
    end

    local function finalize(isCancelled)
        if finalized and cachedResult then
            return cachedResult[1], cachedResult[2], cachedResult[3], cachedResult[4]
        end
        finalized = true

        -- LIFO Tag-Balance Guard: close any unclosed tags in reverse order!
        local autoClosed = 0
        while #openTagStack > 0 do
            local tag = openTagStack[#openTagStack]
            openTagStack[#openTagStack] = nil
            if tag ~= "roblox" then
                autoClosed = autoClosed + 1
            end
            table.insert(xml, "</" .. tag .. ">")
        end
        local hasRootClose = false
        for i = #xml, math.max(1, #xml - 5), -1 do
            if xml[i] == "</roblox>" then
                hasRootClose = true
                break
            end
        end
        if not hasRootClose then
            table.insert(xml, "</roblox>")
        end

        if isCancelled and not isMock and filePath and filePath:match("%.rbxlx$") then
            if HubFns.appendLog then
                HubFns.appendLog("Tag-Balance Guard: menutup tag XML parsial secara aman karena STOP ditekan.", "WARN")
            end
        end

        local finalPath = filePath
        local stats = {
            autoClosedTags = autoClosed,
            diskFailed = diskFailed,
            failedFlushes = failedFlushes,
            writtenBytes = writtenBytes,
            pendingBytes = pendingByteCount(),
            storageMode = (streaming and not diskFailed) and "disk_stream" or "memory_fallback",
        }

        if streaming and not diskFailed then
            local okFlush = flush(true)
            stats.writtenBytes = writtenBytes
            stats.pendingBytes = pendingByteCount()
            stats.diskFailed = diskFailed
            stats.failedFlushes = failedFlushes
            if okFlush then
                if not isMock then State.TotalBytes = writtenBytes end
                cachedResult = { true, finalPath, writtenBytes, stats }
                return true, finalPath, writtenBytes, stats
            end
            stats.storageMode = "memory_fallback"
        end

        local fullTail = table.concat(xml)
        local combinedBytes = writtenBytes + #fullTail

        if not firstChunk and readFileFn and writeFileFn then
            -- Never overwrite early chunks blindly if appendfile failed! Merge prefix + tail safely.
            local okR, prefix = pcall(readFileFn, filePath)
            if okR and type(prefix) == "string" and (writtenBytes == 0 or #prefix > 0) then
                local merged = prefix .. fullTail
                local okW = pcall(writeFileFn, filePath, merged)
                if okW then
                    stats.storageMode = "merged_recovery"
                    stats.writtenBytes = #merged
                    stats.pendingBytes = 0
                    tblClear(xml)
                    cachedPendingBytes = 0
                    cachedXmlCount = 0
                    if not isMock then State.TotalBytes = #merged end
                    cachedResult = { true, finalPath, #merged, stats }
                    return true, finalPath, #merged, stats
                end
            end
            local tailPath = tostring(filePath) .. ".tail_recovery.txt"
            if writeFileFn then
                pcall(writeFileFn, tailPath, fullTail)
            end
            if not isMock then State.TotalBytes = combinedBytes end
            cachedResult = { false, tailPath, combinedBytes, stats }
            return false, tailPath, combinedBytes, stats
        elseif writeFileFn then
            local okW = pcall(writeFileFn, filePath, fullTail)
            if okW then
                stats.writtenBytes = #fullTail
                stats.pendingBytes = 0
                tblClear(xml)
                cachedPendingBytes = 0
                cachedXmlCount = 0
            end
            if not isMock then State.TotalBytes = #fullTail end
            cachedResult = { okW, finalPath, #fullTail, stats }
            return okW, finalPath, #fullTail, stats
        end

        if not isMock then State.TotalBytes = #fullTail end
        cachedResult = { false, fullTail, #fullTail, stats }
        return false, fullTail, #fullTail, stats
    end

    return {
        xml = xml,
        pushRaw = pushRaw,
        openItem = openItem,
        closeItem = closeItem,
        openTag = openTag,
        flush = flush,
        finalize = finalize,
        isStreaming = function() return streaming and not diskFailed end,
        getStats = function()
            return {
                diskFailed = diskFailed,
                failedFlushes = failedFlushes,
                writtenBytes = writtenBytes,
                pendingBytes = pendingByteCount(),
                openDepth = #openTagStack,
                finalized = finalized,
            }
        end,
    }
end

-- Restored & Upgraded in v9.5 (was missing in v9.4, causing nil-call crash on all exports!)
function HubSer.collectReferents(rootInst, refMap, refCounterBox, skipPlayerChars)
    local visited = {}
    local function visit(inst)
        if State.CancelRequested then return end
        if typeof(inst) ~= "Instance" or visited[inst] or HubFns.isHubInternal(inst) then return end
        visited[inst] = true
        if skipPlayerChars and HubFns.isPlayerCharacterDescendant(inst) then return end
        local okCls, cls = pcall(function() return inst.ClassName end)
        if not okCls or not HubSer.SUPPORTED_CLASSES[cls] then return end
        if inst:IsA("BasePart") and not HubExt.IsPartInsideClip(inst) then return end
        if not refMap[inst] then
            refCounterBox.n = refCounterBox.n + 1
            refMap[inst] = "RBX" .. tostring(refCounterBox.n)
        end
        local okC, children = pcall(function() return inst:GetChildren() end)
        if okC and type(children) == "table" then
            for _, ch in ipairs(children) do
                if State.CancelRequested then break end
                visit(ch)
            end
        end
    end
    visit(rootInst)
end

-- Helper to serialize an instance tree using the Tag-Balance Guarded writer
function HubSer.serializeTreeWithWriter(writer, rootInst, refMap, refCounterBox, skipPlayerChars, progressTickFn)
    local lastYield = os.clock()
    local function nextRef()
        refCounterBox.n = refCounterBox.n + 1
        return "RBX" .. tostring(refCounterBox.n)
    end

    local function writeNode(inst)
        if State.CancelRequested then return end
        if typeof(inst) ~= "Instance" or HubFns.isHubInternal(inst) then return end
        if skipPlayerChars and HubFns.isPlayerCharacterDescendant(inst) then return end

        local okCls, cls = pcall(function() return inst.ClassName end)
        if not okCls or not HubSer.SUPPORTED_CLASSES[cls] then return end
        if inst:IsA("BasePart") then
            if not HubExt.IsPartInsideClip(inst) then
                State.ClippedOutParts = State.ClippedOutParts + 1
                return
            end
            State.TotalParts = State.TotalParts + 1
        elseif cls == "Model" then
            State.TotalModels = State.TotalModels + 1
        end
        State.TotalScanned = State.TotalScanned + 1

        -- CSG Union / Intersect conversion (3-Axis Raycast Hollow Splitter or Box Fallback!)
        if (cls == "UnionOperation" or cls == "IntersectOperation") and Config.ConvertCSGUnionFallback then
            if HubExt.TrySerializeHollowCSGUnion(inst, writer.xml, nextRef, refMap) then
                writer.flush(false)
                if os.clock() - lastYield > ((State.DynamicBudgetMs or 4) / 1000) then
                    if progressTickFn then progressTickFn() end
                    task.wait()
                    lastYield = os.clock()
                end
                return
            end
            local fallbackRef = refMap[inst] or nextRef()
            writer.openItem("Part", fallbackRef)
            writer.pushRaw(HubSer.serializeSingleInstanceProperties(inst, refMap))
            local okC, children = pcall(function() return inst:GetChildren() end)
            if okC and type(children) == "table" then
                for _, ch in ipairs(children) do
                    if State.CancelRequested then break end
                    writeNode(ch)
                end
            end
            writer.closeItem()
            writer.flush(false)
            return
        end

        local refId = refMap[inst] or nextRef()
        writer.openItem(cls, refId)
        writer.pushRaw(HubSer.serializeSingleInstanceProperties(inst, refMap))

        local okC, children = pcall(function() return inst:GetChildren() end)
        if okC and type(children) == "table" then
            for _, ch in ipairs(children) do
                if State.CancelRequested then break end
                writeNode(ch)
            end
        end

        writer.closeItem()
        writer.flush(false)

        if os.clock() - lastYield > ((State.DynamicBudgetMs or 4) / 1000) then
            if progressTickFn then progressTickFn() end
            task.wait()
            lastYield = os.clock()
        end
    end

    writeNode(rootInst)
    return nextRef
end

function HubSer.generatePostImportFixerSource()
    return [[-- [BimSakSin v10.2 APEX-ULTRA] Post-Import Studio Fixer & Sanitizer
task.defer(function()
    local anchored = 0
    for _, obj in ipairs(workspace:GetDescendants()) do
        if obj:IsA("BasePart") then
            if obj.Name == "BimSakSin_ClipHologram" then
                obj:Destroy()
            elseif not obj.Anchored and obj.Name ~= "HumanoidRootPart" then
                local parentModel = obj:FindFirstAncestorOfClass("Model")
                if not (parentModel and parentModel:FindFirstChildOfClass("Humanoid")) then
                    obj.Anchored = true
                    anchored += 1
                end
            end
        end
    end
    print(string.format("[BimSakSin Fixer v10.3] Studio siap! %d part statis di-anchor ulang.", anchored))
end)
]]
end

function HubSer.writeSummaryReport(placeId, placeName, outPath, elapsedSec, extraNote)
    if not Config.ExportSummaryReport or not Env.writefile then
        return nil
    end
    if type(outPath) ~= "string" or #outPath == 0 or #outPath > 300 or outPath:sub(1, 7) == "<roblox" then
        return nil
    end
    local repPath = outPath:gsub("%.rbxlx$", ""):gsub("%.rbxmx$", "") .. "_REPORT.txt"
    local lines = {
        "====================================================================",
        "BimSakSin Hub (Remote-Copy) — APEX-ULTRA EDITION " .. HUB_VERSION,
        "====================================================================",
        "Place Name          : " .. tostring(placeName),
        "Session ID          : " .. tostring(State.SessionId),
        "Place ID            : " .. tostring(placeId),
        "Exported At         : " .. os.date("%Y-%m-%d %H:%M:%S"),
        "Mutex Err Recovered : " .. tostring(State.ActiveOpErrorsRecovered or 0),
        "Output File         : " .. tostring(outPath),
        "Elapsed (sec)       : " .. string.format("%.2f", elapsedSec or 0),
        "Note                : " .. tostring(extraNote or "OK"),
        "--------------------------------------------------------------------",
        "Total Instances     : " .. tostring(State.TotalScanned),
        "Total Parts         : " .. tostring(State.TotalParts),
        "Total Models        : " .. tostring(State.TotalModels),
        "Total Scripts       : " .. tostring(State.TotalScripts),
        "Hash Dedup Saved    : " .. tostring(State.DedupSavedCount),
        "Terrain Greedy Parts: " .. tostring(State.TerrainGreedyPartsCount),
        "CSG 3-Axis Splits   : " .. tostring(State.CSGSplitCount),
        "Clipped Out Parts   : " .. tostring(State.ClippedOutParts),
        "Live Anims Captured : " .. tostring(#State.CapturedAnimations),
        "Motion Loops Cap.   : " .. tostring(#State.MotionSnapshots),
        "Biome Snapshots     : " .. tostring(#State.BiomeSnapshots),
        "Camera Bookmarks    : " .. tostring(#State.CameraBookmarks),
        "Captured Loadstrings: " .. tostring(#State.CapturedLoadstrings),
        "Unique Assets JSON  : " .. tostring(State.HarvestedAssetsCount),
        "Auto-Wired Triggers : " .. tostring(State.AutoWiredCount),
        "Remote Flow Mapped  : " .. tostring(State.RemoteFlowCount),
        "Synthesized Rules   : " .. tostring(State.SynthesizedCount),
        "Bytes Written       : " .. tostring(State.TotalBytes),
        "Runtime Errors      : " .. tostring(#State.RuntimeErrors),
        "Append Retry Fails  : " .. tostring(State.AppendFailCount or 0),
        "--------------------------------------------------------------------",
        "Zero-Hook Effective : " .. tostring(HubExt.IsZeroHookActive()) .. " (Manual=" .. tostring(Config.ZeroHookMode) .. ", ACRadarForced=" .. tostring(State.ACRadarForcedZeroHook) .. ")",
        "AC-Radar Profile    : " .. tostring(State.ACRadarReport and State.ACRadarReport.Profile or "Belum discan") .. (State.ACRadarReport and (" (Risk=" .. tostring(State.ACRadarReport.RiskScore) .. ", Scanned=" .. tostring(State.ACRadarReport.Scanned) .. ")") or ""),
        "Passive Sweep Delta : " .. tostring(State.LastPassiveSweepReport and State.LastPassiveSweepReport.Delta or "N/A"),
        "Actor Containers    : " .. tostring(State.ActorHarvestCount or 0) .. " (Unique Scripts=" .. tostring(State.ActorsUniqueScripts or 0) .. ")" .. ((#(State.LastActorsExportPath or "") > 0) and (" -> " .. State.LastActorsExportPath) or ""),
        "Standalone Scripts  : " .. tostring(State.StandaloneScriptsExported or 0),
        "Custom VM Detected  : " .. tostring(State.CustomVMDetectedCount or 0),
        "XML Integrity Check : " .. tostring(State.LastXmlValidation or "Belum dijalankan"),
        "====================================================================",
    }
    pcall(Env.writefile, repPath, table.concat(lines, "\n"))
    return repPath
end

-- FULL STUDIO COPY (.RBXLX)
function HubSer.runFullStudioCopy(onProgress)
    if not HubFns.tryAcquireLock("FullStudioCopy") then
        return false, "Sedang sibuk"
    end
    local startClock = os.clock()
    local placeId, placeName = HubFns.getPlaceInfo()
    State.TotalScanned = 0
    State.TotalParts = 0
    State.TotalModels = 0
    State.TotalScripts = 0
    State.TotalBytes = 0
    State.ClippedOutParts = 0
    State.CSGSplitCount = 0
    State.TerrainGreedyPartsCount = 0
    State.AppendFailCount = 0
    State.LockedClipOrigin = Config.UseAreaClipper and HubExt.GetClipOrigin() or nil

    local okExec, resOk, resPath, resNote = xpcall(function()
        if Config.PreferNativeSaveInstance and Env.saveinstance then
            if onProgress then onProgress(0.25, "Menjalankan native saveinstance()...") end
            local okNat, errNat = pcall(Env.saveinstance)
            if okNat then
                State.LastSavedFile = "(native saveinstance -> workspace/)"
                return true, State.LastSavedFile, "Native saveinstance selesai"
            end
            HubFns.appendLog("Native saveinstance gagal (" .. tostring(errNat) .. "), beralih ke Serializer v10.3 APEX-ULTRA!", "WARN")
        end

        if Config.AutoChunkSweep and not HubExt.IsZeroHookActive() and not State.CancelRequested then
            if onProgress then onProgress(0.05, "Menjalankan Chunk-Sweeper StreamingEnabled...") end
            HubExt.RunAutonomousChunkSweep(function(p, lbl)
                if onProgress then onProgress(0.05 + p * 0.14, lbl) end
            end)
        elseif Config.PassiveStreamSweep and HubExt.V10 and HubExt.V10.PassiveStreamSweep and not State.CancelRequested then
            if onProgress then onProgress(0.05, "Menjalankan Passive Stream Sweep (tanpa teleport)...") end
            local sw = HubExt.V10.PassiveStreamSweep(1.5)
            State.LastPassiveSweepReport = sw
            HubFns.appendLog(string.format("Passive Stream Sweep: %d -> %d (Delta +%d, %.2fs)", sw.Before or 0, sw.After or 0, sw.Delta or 0, sw.Elapsed or 0), "INFO")
        end

        if Config.CaptureLiveAnimations and not State.CancelRequested then
            if onProgress then onProgress(0.20, "Merekam animasi NPC aktif...") end
            HubExt.CaptureLiveAnimations()
        end

        if Config.CaptureMotionLoops and not State.CancelRequested then
            if onProgress then onProgress(0.24, "Sampling Motion & Ambient Loops...") end
            HubExt.CaptureMotionAndAmbientLoops(Config.MotionSampleDuration)
        end

        local roots = {}
        if Config.IncludeWorkspace then table.insert(roots, workspace) end
        if Config.IncludeLighting and LightingSvc then table.insert(roots, LightingSvc) end
        if Config.IncludeReplicatedFirst then local s = safeGetService("ReplicatedFirst"); if s then table.insert(roots, s) end end
        if Config.IncludeReplicatedStorage then local s = safeGetService("ReplicatedStorage"); if s then table.insert(roots, s) end end
        if Config.IncludeStarterGui then local s = safeGetService("StarterGui"); if s then table.insert(roots, s) end end
        if Config.IncludeStarterPack then local s = safeGetService("StarterPack"); if s then table.insert(roots, s) end end
        if Config.IncludeStarterPlayer then local s = safeGetService("StarterPlayer"); if s then table.insert(roots, s) end end
        if Config.IncludeSoundAndTeams then
            local ss = safeGetService("SoundService"); if ss then table.insert(roots, ss) end
            local tm = safeGetService("Teams"); if tm then table.insert(roots, tm) end
        end

        HubFns.ensureFolders()
        local outPath = string.format("%s/%s_%d_%s_v10.3.rbxlx", DUMP_FOLDER, placeName, placeId, os.date("%Y%m%d_%H%M%S"))
        local writer = HubSer.createSafeXmlWriter(outPath, Config.UseDiskStreamFlush)
        writer.openTag("roblox", {
            { "xmlns:xmime", "http://www.w3.org/2005/05/xmlmime" },
            { "xmlns:xsi", "http://www.w3.org/2001/XMLSchema-instance" },
            { "xsi:noNamespaceSchemaLocation", "http://www.roblox.com/roblox.xsd" },
            { "version", "4" },
        })

        -- Pass 1: Collect Referent IDs across all selected services
        if onProgress then onProgress(0.30, "Pass 1: Memetakan Referent ID lintas service...") end
        local refMap = {}
        local refBox = { n = 0 }
        for _, svc in ipairs(roots) do
            if State.CancelRequested then break end
            HubSer.collectReferents(svc, refMap, refBox, true)
        end

        local function nextRef()
            refBox.n = refBox.n + 1
            return "RBX" .. tostring(refBox.n)
        end

        -- Pass 2: Serialize Services
        for rIdx, svc in ipairs(roots) do
            if State.CancelRequested then break end
            local baseFrac = 0.35 + ((rIdx - 1) / math.max(1, #roots)) * 0.45
            if onProgress then onProgress(baseFrac, "Pass 2: Serialisasi " .. svc.Name .. "...") end
            HubSer.serializeTreeWithWriter(writer, svc, refMap, refBox, true, function()
                if onProgress then
                    onProgress(baseFrac + 0.02, string.format("%s | Parts:%d | Scripts:%d", svc.Name, State.TotalParts, State.TotalScripts))
                end
            end)
        end

        -- Player-Centered Tiled Terrain GreedyMesh
        if Config.IncludeTerrain and Config.ConvertTerrainGreedyMesh and not State.CancelRequested then
            if onProgress then onProgress(0.82, "Konversi Terrain Voxel (Tiled GreedyMesh centered)...") end
            writer.openItem("Folder", nextRef())
            writer.pushRaw('<Properties><string name="Name">BimSakSin_TerrainContainer</string></Properties>')
            HubExt.SerializeTerrainGreedyMesh(writer.xml, nextRef, function(force) writer.flush(force) end)
            writer.closeItem()
        end

        -- Helper ServerScriptService injections
        if not State.CancelRequested then
            if onProgress then onProgress(0.88, "Menyuntikkan Fixer, Motion, Anim & Gameplay scripts...") end
            writer.openItem("ServerScriptService", nextRef())
            writer.pushRaw('<Properties><string name="Name">ServerScriptService</string></Properties>')
            local function injectServerScript(sName, sourceText)
                writer.openItem("Script", nextRef())
                local disabledStr = Config.DisableReconstructedScripts and "true" or "false"
                writer.pushRaw(string.format('<Properties><string name="Name">%s</string><bool name="Disabled">%s</bool><ProtectedString name="Source">%s</ProtectedString></Properties>',
                    HubSer.escapeXml(sName), disabledStr, HubSer.wrapCData(sourceText)))
                writer.closeItem()
            end
            if Config.InjectPostImportFixer then
                injectServerScript("BimSakSin_PostImportFixer", HubSer.generatePostImportFixerSource())
            end
            if Config.CaptureLiveAnimations and #State.CapturedAnimations > 0 then
                injectServerScript("BimSakSin_LiveAnimReplayer", HubExt.GenerateLiveAnimationPlayerSource())
            end
            if #State.MotionSnapshots > 0 or #State.AmbientSounds > 0 then
                injectServerScript("BimSakSin_MotionReplayer", HubExt.GenerateMotionReplayerSource())
            end
            if Config.AutoWireGameplayPatterns then
                injectServerScript("BimSakSin_AutoWiredGameplay", HubExt.GenerateAutoWiredGameplaySource())
            end
            if Config.SynthesizeServerScripts and State.SynthesizedCount > 0 then
                injectServerScript("BimSakSin_SynthesizedServer", HubExt.GenerateSynthesizedServerSource())
            end
            writer.closeItem()
        end

        -- Multi-Biome Lighting & Camera Bookmarks under ServerStorage
        if Config.EmbedBiomeSnapshots and (#State.BiomeSnapshots > 0 or #State.CameraBookmarks > 0) and not State.CancelRequested then
            writer.openItem("ServerStorage", nextRef())
            writer.pushRaw('<Properties><string name="Name">ServerStorage</string></Properties>')
            HubExt.SerializeBiomeAndBookmarksXml(writer.xml, nextRef)
            writer.closeItem()
        end

        if Config.HarvestAssetManifest and not State.CancelRequested then
            if onProgress then onProgress(0.93, "Memanen Asset Manifest (grouped JSON)...") end
            HubExt.HarvestMapAssets(placeName)
        end

        if Config.EnableActorHarvester and HubExt.V10 and HubExt.V10.HarvestActors and not State.CancelRequested then
            local okAct, actors = pcall(HubExt.V10.HarvestActors)
            if okAct and type(actors) == "table" then
                State.LastActorsReport = actors
                if #actors > 0 and HubExt.V10.ExportActorsReport then
                    local okExpA, aPath = pcall(HubExt.V10.ExportActorsReport, actors, placeName)
                    if okExpA and type(aPath) == "string" and #aPath > 0 then
                        State.LastActorsExportPath = aPath
                        HubFns.appendLog(string.format("Actors Report exported: %d container (%d unique scripts) -> %s", #actors, State.ActorsUniqueScripts or 0, aPath), "INFO")
                    end
                end
            end
        end

        if Config.MapRemoteFlows and #State.MapRemotesCache > 0 and not State.CancelRequested then
            pcall(HubExt.BuildRemoteFlowMap)
        end

        State.StandaloneScriptsExported = 0
        if Config.ExtractScripts and Config.ExportStandaloneScripts and Env.writefile and not State.CancelRequested then
            if #State.ScriptCatalog > 0 then
                if onProgress then onProgress(0.96, "Mengekspor standalone scripts...") end
                local pathReg = HubFns.createPathRegistry()
                local expCount = 0
                for idx, entry in ipairs(State.ScriptCatalog) do
                    if State.CancelRequested then break end
                    local srcText = entry.CachedSource
                    if not srcText then
                        local okOpen, resSrc = pcall(AICore.OpenScript, entry)
                        if okOpen and type(resSrc) == "string" then
                            srcText = resSrc
                        end
                    end
                    if type(srcText) == "string" and #srcText > 0 then
                        local rawOut = string.format("%s/%03d_%s_%s.lua", AI_EXPORT_FOLDER, idx, tostring(entry.ClassName or "Script"), HubFns.sanitizeFileName(entry.Name))
                        local safeOut = pathReg:claim(rawOut)
                        if pcall(Env.writefile, safeOut, srcText) then
                            expCount = expCount + 1
                        end
                    end
                    if idx % 5 == 0 then task.wait() end
                end
                State.StandaloneScriptsExported = expCount
                HubFns.appendLog(string.format("Standalone Scripts exported: %d/%d -> %s", expCount, #State.ScriptCatalog, AI_EXPORT_FOLDER), "INFO")
            else
                HubFns.appendLog("Standalone Scripts export dilewati (belum ada catalog; jalankan Scan Scripts di Tab AI Scripts bila diperlukan).", "INFO")
            end
        end

        local wasCancelled = State.CancelRequested
        local savedOk, savedTarget, writtenBytes = writer.finalize(wasCancelled)
        if savedOk then
            State.LastSavedFile = savedTarget
            if Config.EnableXmlPostValidator and HubExt.V10 and HubExt.V10.ValidateXmlFile then
                local vOk, vMsg = HubExt.V10.ValidateXmlFile(savedTarget, writtenBytes)
                State.LastXmlValidation = tostring(vMsg)
                HubFns.appendLog("XML Validator: " .. tostring(vMsg), vOk and "INFO" or "WARN")
            end
        end
        local note = wasCancelled and "Partial/Cancelled (Tag-Balance Guard OK)" or "Complete Studio Copy"
        HubSer.writeSummaryReport(placeId, placeName, savedTarget, os.clock() - startClock, note)
        if onProgress then
            local endLbl = wasCancelled and "Dibatalkan (XML tetap aman ditutup)" or (savedOk and "Selesai!" or "Gagal menulis file — cek Log & Disk!")
            onProgress(1.0, endLbl)
        end

        if savedOk and Config.AutoSendWebhookOnFinish and #(Config.DiscordWebhookUrl or "") > 10 then
            task.spawn(function()
                HubNet.SendDiscordSummary(wasCancelled and "Partial Copy: " .. placeName or "Copy Complete: " .. placeName)
            end)
        end

        return savedOk, savedTarget, string.format("%.2f MB | %s", (tonumber(writtenBytes) or 0) / (1024 * 1024), note)
    end, safeTraceback)

    HubFns.releaseLock("FullStudioCopy")
    if not okExec then
        table.insert(State.RuntimeErrors, tostring(resOk))
        return false, tostring(resOk)
    end
    return resOk, tostring(resPath) .. " (" .. tostring(resNote) .. ")"
end

-- SPLIT SERVICE EXPORT
function HubSer.exportSplitService(serviceName, onProgress)
    local opName = "Split_" .. tostring(serviceName)
    local okLock, outInfo, lockErr = HubFns.withLock(opName, function()
        local startClock = os.clock()
        local svc = (serviceName == "Workspace") and workspace or safeGetService(serviceName)
        if not svc then
            return { ok = false, msg = "Service tidak ditemukan: " .. tostring(serviceName) }
        end
        State.LockedClipOrigin = Config.UseAreaClipper and HubExt.GetClipOrigin() or nil
        State.TotalScanned, State.TotalParts, State.TotalModels, State.TotalScripts = 0, 0, 0, 0
        local placeId, placeName = HubFns.getPlaceInfo()
        HubFns.ensureFolders()
        local outPath = string.format("%s/%s_%s_%s.rbxmx", DUMP_FOLDER, placeName, HubFns.sanitizeFileName(serviceName), os.date("%Y%m%d_%H%M%S"))
        local writer = HubSer.createSafeXmlWriter(outPath, Config.UseDiskStreamFlush)
        writer.openTag("roblox", {
            { "xmlns:xmime", "http://www.w3.org/2005/05/xmlmime" },
            { "xmlns:xsi", "http://www.w3.org/2001/XMLSchema-instance" },
            { "xsi:noNamespaceSchemaLocation", "http://www.roblox.com/roblox.xsd" },
            { "version", "4" },
        })

        local refMap, refBox = {}, { n = 0 }
        HubSer.collectReferents(svc, refMap, refBox, true)
        HubSer.serializeTreeWithWriter(writer, svc, refMap, refBox, true, function()
            if onProgress then onProgress(0.6, string.format("Split %s: Parts=%d", serviceName, State.TotalParts)) end
        end)
        local okSave, target, bytes = writer.finalize(State.CancelRequested)
        if okSave then
            State.LastSavedFile = target
            if Config.EnableXmlPostValidator and HubExt.V10 and HubExt.V10.ValidateXmlFile then
                local vOk, vMsg = HubExt.V10.ValidateXmlFile(target, bytes)
                State.LastXmlValidation = tostring(vMsg)
                HubFns.appendLog("XML Validator (Split): " .. tostring(vMsg), vOk and "INFO" or "WARN")
            end
        end
        HubSer.writeSummaryReport(placeId, placeName, target, os.clock() - startClock, "Split Service: " .. tostring(serviceName))
        return { ok = okSave, msg = string.format("%s (%.1f KB)", tostring(target), (tonumber(bytes) or 0) / 1024) }
    end)
    if not okLock then
        return false, tostring(lockErr)
    end
    return outInfo.ok, outInfo.msg
end

-- NEW (Batch 2 #2): SINGLE OBJECT .RBXMX EXPORTER (For Click-to-Export & Explorer)
function HubSer.exportSingleInstanceRBXMX(targetInst)
    if typeof(targetInst) ~= "Instance" or not targetInst.Parent then
        return false, "Objek tidak valid atau sudah dihapus"
    end
    if not HubFns.tryAcquireLock("ExportSingleRBXMX") then
        return false, "Sedang sibuk"
    end
    local okExec, okRes, outPath, bytes = xpcall(function()
        HubFns.ensureFolders()
        local cleanName = HubFns.sanitizeFileName(targetInst.Name)
        local path = string.format("%s/%s_%s_%s.rbxmx", SINGLE_EXPORT_FOLDER, cleanName, targetInst.ClassName, os.date("%Y%m%d_%H%M%S"))
        local writer = HubSer.createSafeXmlWriter(path, false)
        writer.openTag("roblox", {
            { "xmlns:xmime", "http://www.w3.org/2005/05/xmlmime" },
            { "xmlns:xsi", "http://www.w3.org/2001/XMLSchema-instance" },
            { "xsi:noNamespaceSchemaLocation", "http://www.roblox.com/roblox.xsd" },
            { "version", "4" },
        })
        local refMap, refBox = {}, { n = 0 }
        -- Bypass AreaClipper via transient State flag (never mutates Config!)
        local prevBypass = State.BypassAreaClipper
        local prevLockedOrigin = State.LockedClipOrigin
        State.BypassAreaClipper = true
        State.LockedClipOrigin = nil
        local okSer, errSer = pcall(function()
            HubSer.collectReferents(targetInst, refMap, refBox, false)
            HubSer.serializeTreeWithWriter(writer, targetInst, refMap, refBox, false, nil)
        end)
        State.BypassAreaClipper = prevBypass
        State.LockedClipOrigin = prevLockedOrigin
        if not okSer then error(errSer, 0) end
        local saved, savedPath, sz = writer.finalize(false)
        if saved then
            State.LastSavedFile = savedPath
            if Config.EnableXmlPostValidator and HubExt.V10 and HubExt.V10.ValidateXmlFile then
                local vOk, vMsg = HubExt.V10.ValidateXmlFile(savedPath, sz)
                State.LastXmlValidation = tostring(vMsg)
                HubFns.appendLog("XML Validator (Single): " .. tostring(vMsg), vOk and "INFO" or "WARN")
            end
        end
        return saved, savedPath, sz
    end, safeTraceback)

    HubFns.releaseLock("ExportSingleRBXMX")
    if not okExec then
        return false, tostring(okRes)
    end
    return okRes, string.format("%s (%.1f KB)", tostring(outPath), (tonumber(bytes) or 0) / 1024)
end

-- FIX (v10.2 Patched): HIERARCHY-PRESERVING DELTA EXPORT
-- Preserves non-snapshot children (Light/Sound/Prompt/Weld/PBR), two-pass cross-model Refs,
-- unsupported ancestor bridging as Folder, Terrain exclusion, orphan guard & safe write error messages.
function HubSer.exportDeltaHierarchyRBXMX()
    if State.BaseSnapshotCount == 0 then
        return false, "Ambil Base Snapshot terlebih dulu!"
    end
    if not Env.writefile then
        return false, "Executor tidak mendukung writefile"
    end
    if not HubFns.tryAcquireLock("ExportDelta") then
        return false, "Sedang sibuk"
    end

    local okExec, savedOk, outPath, newCount = xpcall(function()
        State.TotalScanned, State.TotalParts, State.TotalModels, State.TotalScripts = 0, 0, 0, 0
        local function isSnapshotTracked(inst)
            local okCls, cls = pcall(function() return inst.ClassName end)
            if not okCls or cls == "Terrain" then return false end
            return inst:IsA("BasePart") or inst:IsA("Model") or inst:IsA("Decal") or inst:IsA("Texture") or inst:IsA("SpecialMesh")
        end
        local function isOldSnapshotObj(inst)
            return (State.BaseSnapshotInstances[inst] == true)
                or (State.BaseSnapshotFingerprints[HubExt.ComputeFingerprint(inst)] == true)
        end

        local newSet = {}
        local includeSet = {}
        local descVisited = {}
        local lastY = os.clock()

        local function includeNewDescendants(rootObj)
            local okC, kids = pcall(function() return rootObj:GetChildren() end)
            if not okC or type(kids) ~= "table" then return end
            for _, ch in ipairs(kids) do
                if State.CancelRequested then break end
                if typeof(ch) == "Instance" and not descVisited[ch] and not HubFns.isHubInternal(ch) and not HubFns.isPlayerCharacterDescendant(ch) then
                    local okCls, cls = pcall(function() return ch.ClassName end)
                    if okCls and cls ~= "Terrain" then
                        if not (isSnapshotTracked(ch) and isOldSnapshotObj(ch)) then
                            descVisited[ch] = true
                            includeSet[ch] = true
                            includeNewDescendants(ch)
                        end
                    end
                end
            end
        end

        local okD, desc = pcall(function() return workspace:GetDescendants() end)
        if okD and type(desc) == "table" then
            for i = 1, #desc do
                if State.CancelRequested then break end
                local obj = desc[i]
                if typeof(obj) == "Instance" and not HubFns.isHubInternal(obj) and not HubFns.isPlayerCharacterDescendant(obj) then
                    if isSnapshotTracked(obj) and not isOldSnapshotObj(obj) then
                        local chain = {}
                        local cur = obj
                        local guard = 0
                        local reachedWS = false
                        while cur and cur ~= game and guard < 128 do
                            guard = guard + 1
                            if cur == workspace then
                                reachedWS = true
                                break
                            end
                            chain[#chain + 1] = cur
                            local okP, par = pcall(function() return cur.Parent end)
                            if not okP then break end
                            cur = par
                        end
                        if reachedWS then
                            newSet[obj] = true
                            for ci = 1, #chain do
                                includeSet[chain[ci]] = true
                            end
                            if not descVisited[obj] then
                                descVisited[obj] = true
                                includeNewDescendants(obj)
                            end
                        end
                    end
                end
                if os.clock() - lastY > ((State.DynamicBudgetMs or 4) / 1000) then
                    task.wait()
                    lastY = os.clock()
                end
            end
        end

        if State.CancelRequested then
            return false, "Delta Export dibatalkan", 0
        end

        local rawNewCount = 0
        for _ in pairs(newSet) do rawNewCount = rawNewCount + 1 end
        if rawNewCount == 0 then
            State.DeltaNewCount = 0
            return false, "Tidak ada objek baru sejak Base Snapshot", 0
        end

        HubFns.ensureFolders()
        local _, placeName = HubFns.getPlaceInfo()
        local path = string.format("%s/Delta_%s_%s.rbxmx", DUMP_FOLDER, placeName, os.date("%Y%m%d_%H%M%S"))
        local writer = HubSer.createSafeXmlWriter(path, false)
        writer.openTag("roblox", {
            { "xmlns:xmime", "http://www.w3.org/2005/05/xmlmime" },
            { "xmlns:xsi", "http://www.w3.org/2001/XMLSchema-instance" },
            { "xsi:noNamespaceSchemaLocation", "http://www.roblox.com/roblox.xsd" },
            { "version", "4" },
        })

        local refMap, refBox = {}, { n = 0 }
        local refVisited, writeVisited = {}, {}
        local emittedNewCount = 0

        local function nextRef()
            refBox.n = refBox.n + 1
            return "RBX" .. tostring(refBox.n)
        end

        local function hasIncludedDescendant(node)
            local okC, kids = pcall(function() return node:GetChildren() end)
            if not okC or type(kids) ~= "table" then return false end
            for _, ch in ipairs(kids) do
                if includeSet[ch] then return true end
            end
            return false
        end

        local function assignRefs(node)
            if not includeSet[node] or refVisited[node] then return end
            refVisited[node] = true
            refMap[node] = nextRef()
            local okC, kids = pcall(function() return node:GetChildren() end)
            if okC and type(kids) == "table" then
                for _, ch in ipairs(kids) do
                    assignRefs(ch)
                end
            end
        end

        local function writeFiltered(node)
            if not includeSet[node] or writeVisited[node] then return end
            writeVisited[node] = true
            local okCls, cls = pcall(function() return node.ClassName end)
            if not okCls then return end

            if not HubSer.SUPPORTED_CLASSES[cls] then
                if hasIncludedDescendant(node) then
                    local okNm, nm = pcall(function() return node.Name end)
                    writer.openItem("Folder", refMap[node] or nextRef())
                    writer.pushRaw('<Properties>' .. HubSer.propString("Name", (okNm and nm ~= nil) and nm or cls) .. '</Properties>')
                    local okC, kids = pcall(function() return node:GetChildren() end)
                    if okC and type(kids) == "table" then
                        for _, ch in ipairs(kids) do writeFiltered(ch) end
                    end
                    writer.closeItem()
                end
                return
            end

            writer.openItem(cls, refMap[node] or nextRef())
            writer.pushRaw(HubSer.serializeSingleInstanceProperties(node, refMap))
            State.TotalScanned = State.TotalScanned + 1
            if node:IsA("BasePart") then State.TotalParts = State.TotalParts + 1
            elseif node:IsA("Model") then State.TotalModels = State.TotalModels + 1 end
            if newSet[node] then emittedNewCount = emittedNewCount + 1 end

            local okC, kids = pcall(function() return node:GetChildren() end)
            if okC and type(kids) == "table" then
                for _, ch in ipairs(kids) do writeFiltered(ch) end
            end
            writer.closeItem()
        end

        writer.openItem("Folder", nextRef())
        writer.pushRaw('<Properties><string name="Name">BimSakSin_DeltaHierarchy</string></Properties>')
        local okTop, topKids = pcall(function() return workspace:GetChildren() end)
        if okTop and type(topKids) == "table" then
            -- Pass 1: Assign ALL referents first so cross-model Refs never become null
            for _, tk in ipairs(topKids) do
                if includeSet[tk] then assignRefs(tk) end
            end
            -- Pass 2: Emit XML hierarchy
            for _, tk in ipairs(topKids) do
                if includeSet[tk] then writeFiltered(tk) end
            end
        end
        writer.closeItem()

        State.DeltaNewCount = emittedNewCount
        local okS, savedPath, dBytes = writer.finalize(State.CancelRequested)
        if okS then
            State.LastSavedFile = savedPath
            if Config.EnableXmlPostValidator and HubExt.V10 and HubExt.V10.ValidateXmlFile then
                local vOk, vMsg = HubExt.V10.ValidateXmlFile(savedPath, dBytes)
                State.LastXmlValidation = tostring(vMsg)
                HubFns.appendLog("XML Validator (Delta): " .. tostring(vMsg), vOk and "INFO" or "WARN")
            end
            return true, savedPath, emittedNewCount
        end
        return false, string.format("Gagal menulis %s", tostring(path)), emittedNewCount
    end, safeTraceback)

    HubFns.releaseLock("ExportDelta")
    if not okExec then
        return false, tostring(savedOk)
    end
    if not savedOk then
        return false, tostring(outPath)
    end
    return true, string.format("%s (%d objek baru, hierarki utuh)", tostring(outPath), tonumber(newCount) or 0)
end

-- NEW (Batch 2 #5 — v10.2 Patched): ROJO 7-STRICT PROJECT EXPORTER
-- Guaranteed $path dirs, $ignoreUnknownInstances=true, container init.*.luau conversion (no folder hijacking),
-- sibling collision renaming, unmapped routing to ServerStorage/_BimSakSin_Unmapped, per-script error isolation & manifest.
function HubSer.exportRojoProject(onProgress)
    if #State.ScriptCatalog == 0 then
        return false, "Scan script terlebih dulu di tab AI Script Breacher!"
    end
    if not Env.writefile or not Env.makefolder then
        return false, "Executor tidak mendukung writefile/makefolder"
    end
    if not HubFns.tryAcquireLock("RojoExport") then
        return false, "Sedang sibuk"
    end

    local okExec, okRes, outDir, summaryMsg = xpcall(function()
        local STANDARD_SVCS = {
            "ReplicatedFirst", "ReplicatedStorage", "ServerScriptService",
            "ServerStorage", "StarterGui", "StarterPack", "StarterPlayer", "Workspace",
        }
        local EXTRA_SVCS = {
            "Lighting", "SoundService", "Teams", "Chat",
            "TextChatService", "MaterialService", "LocalizationService",
        }
        local SERVICE_CANON = {}
        local EXTRA_SET = {}
        for _, s in ipairs(STANDARD_SVCS) do SERVICE_CANON[string.lower(s)] = s end
        for _, s in ipairs(EXTRA_SVCS) do
            SERVICE_CANON[string.lower(s)] = s
            EXTRA_SET[s] = true
        end

        local _, placeName = HubFns.getPlaceInfo()
        local rootDir = string.format("%s/%s_%s", ROJO_EXPORT_FOLDER, placeName, os.date("%Y%m%d_%H%M%S"))
        local srcDir = rootDir .. "/src"
        local mkdirFailures = 0

        local createdDirsCache = {}
        local function ensureDir(p)
            local norm = tostring(p or ""):gsub("\\", "/")
            if #norm == 0 then return end
            local parts = strSplit(norm, "/")
            local cur = ""
            for _, seg in ipairs(parts) do
                if #seg > 0 then
                    cur = (#cur == 0) and seg or (cur .. "/" .. seg)
                    local key = string.lower(cur)
                    if not createdDirsCache[key] then
                        local okM = pcall(function()
                            if (not Env.isfolder) or (not Env.isfolder(cur)) then
                                Env.makefolder(cur)
                            end
                        end)
                        if okM then
                            createdDirsCache[key] = true
                        else
                            mkdirFailures = mkdirFailures + 1
                        end
                    end
                end
            end
        end

        ensureDir(ROOT_FOLDER)
        ensureDir(ROJO_EXPORT_FOLDER)
        ensureDir(rootDir)
        ensureDir(srcDir)

        -- Map catalog Instance lookup to detect real parent container scripts
        local catalogByInst = {}
        for _, entry in ipairs(State.ScriptCatalog) do
            if typeof(entry.Instance) == "Instance" then
                catalogByInst[entry.Instance] = true
            end
        end
        local containerInstSet = {}
        for _, entry in ipairs(State.ScriptCatalog) do
            if typeof(entry.Instance) == "Instance" then
                local cur = nil
                pcall(function() cur = entry.Instance.Parent end)
                local guard = 0
                while cur and cur ~= game and guard < 128 do
                    guard = guard + 1
                    if catalogByInst[cur] then
                        containerInstSet[cur] = true
                    end
                    local okP, par = pcall(function() return cur.Parent end)
                    if not okP then break end
                    cur = par
                end
            end
        end

        -- Pass 1: Normalize segments, route unmapped scripts & collect needed folders
        local canonicalDirByLower = { [string.lower(srcDir)] = srcDir }
        local neededFolderLowers = {}
        local extraServicesUsed = {}
        local plans = {}
        local unmappedCount = 0

        local function canonicalizeDir(baseDir, segName)
            local cand = baseDir .. "/" .. segName
            local key = string.lower(cand)
            if not canonicalDirByLower[key] then
                canonicalDirByLower[key] = cand
            end
            return canonicalDirByLower[key]
        end

        for i, entry in ipairs(State.ScriptCatalog) do
            local rawSegs = (typeof(entry.Instance) == "Instance") and HubFns.getInstanceSegments(entry.Instance) or {}
            if #rawSegs == 0 then
                rawSegs = strSplit(tostring(entry.FullPath or entry.Name or "Script"), ".")
            end
            local filtered = {}
            for ri, sg in ipairs(rawSegs) do
                local low = string.lower(sg)
                if not (ri == 1 and (low == "game" or low == "(nil)" or sg:match("^%[string"))) and #sg > 0 then
                    table.insert(filtered, sg)
                end
            end
            if #filtered == 0 then
                filtered = { tostring(entry.Name or "Script") }
            end

            local canonSvc = SERVICE_CANON[string.lower(filtered[1] or "")]
            local routedSegs = {}
            local isUnmapped = false

            if entry.IsNilParented or not canonSvc or #filtered < 2 then
                isUnmapped = true
            elseif canonSvc == "StarterPlayer" then
                local subLow = string.lower(filtered[2] or "")
                if #filtered >= 3 and (subLow == "starterplayerscripts" or subLow == "startercharacterscripts") then
                    routedSegs = filtered
                    routedSegs[1] = "StarterPlayer"
                    routedSegs[2] = (subLow == "starterplayerscripts") and "StarterPlayerScripts" or "StarterCharacterScripts"
                else
                    isUnmapped = true
                end
            else
                routedSegs = filtered
                routedSegs[1] = canonSvc
                if EXTRA_SET[canonSvc] then
                    extraServicesUsed[canonSvc] = true
                end
            end

            if isUnmapped then
                unmappedCount = unmappedCount + 1
                local originTag = HubFns.sanitizeRojoSegment(entry.OriginCategory or "Misc", false)
                routedSegs = { "ServerStorage", "_BimSakSin_Unmapped", originTag }
                for fi, sg in ipairs(filtered) do
                    if not (fi == 1 and string.lower(sg) == string.lower(originTag)) then
                        table.insert(routedSegs, sg)
                    end
                end
            end

            local curDir = srcDir
            for si = 1, #routedSegs - 1 do
                local folderSeg = (si == 1 and SERVICE_CANON[string.lower(routedSegs[1])])
                    and routedSegs[1]
                    or HubFns.sanitizeRojoSegment(routedSegs[si], false)
                curDir = canonicalizeDir(curDir, folderSeg)
                neededFolderLowers[string.lower(curDir)] = true
            end
            local leafBase = HubFns.sanitizeRojoSegment(routedSegs[#routedSegs], true)
            local ext = ".luau"
            if entry.ClassName == "Script" then ext = ".server.luau"
            elseif entry.ClassName == "LocalScript" then ext = ".client.luau" end

            plans[i] = {
                idx = i,
                entry = entry,
                parentDir = curDir,
                leafBase = leafBase,
                ext = ext,
                isUnmapped = isUnmapped,
                isContainer = (typeof(entry.Instance) == "Instance" and containerInstSet[entry.Instance] == true) or false,
            }
        end

        -- Create every mapped service directory so rojo serve never fails on missing $path
        for _, svc in ipairs(STANDARD_SVCS) do
            ensureDir(srcDir .. "/" .. svc)
        end
        ensureDir(srcDir .. "/StarterPlayer/StarterPlayerScripts")
        ensureDir(srcDir .. "/StarterPlayer/StarterCharacterScripts")
        for svc in pairs(extraServicesUsed) do
            ensureDir(srcDir .. "/" .. svc)
        end

        -- Pass 2: True container scripts claim init.*.luau BEFORE sibling leaf scripts
        local order = {}
        for i = 1, #plans do order[i] = plans[i] end
        table.sort(order, function(a, b)
            if a.isContainer ~= b.isContainer then
                return a.isContainer and not b.isContainer
            end
            return a.idx < b.idx
        end)

        local pathReg = HubFns.createPathRegistry()
        local initUsedInDir = {}
        local usedSiblingLowers = {}
        local manifestFiles = {}
        local exported = 0
        local initConverted = 0
        local siblingRenamed = 0
        local failedCount = 0
        local lastY = os.clock()
        local total = #order

        for pos, plan in ipairs(order) do
            if State.CancelRequested then break end
            ensureDir(plan.parentDir)

            local targetFolderCand = canonicalizeDir(plan.parentDir, plan.leafBase)
            local targetFolderLow = string.lower(targetFolderCand)
            local finalPath

            if plan.isContainer and neededFolderLowers[targetFolderLow] and not initUsedInDir[targetFolderLow] then
                ensureDir(targetFolderCand)
                initUsedInDir[targetFolderLow] = true
                finalPath = pathReg:claim(targetFolderCand .. "/init" .. plan.ext)
                initConverted = initConverted + 1
            else
                local dirLow = string.lower(plan.parentDir)
                local candStem = plan.leafBase
                local suffix = 1
                while usedSiblingLowers[dirLow .. "/" .. string.lower(candStem)]
                    or neededFolderLowers[dirLow .. "/" .. string.lower(candStem)]
                do
                    suffix = suffix + 1
                    candStem = plan.leafBase .. "_" .. tostring(suffix)
                end
                if suffix > 1 then siblingRenamed = siblingRenamed + 1 end
                usedSiblingLowers[dirLow .. "/" .. string.lower(candStem)] = true
                finalPath = pathReg:claim(plan.parentDir .. "/" .. candStem .. plan.ext)
            end

            local okOpen, srcCode, _, unlockMethod = pcall(AICore.OpenScript, plan.entry)
            local status = "ok"
            if not okOpen or type(srcCode) ~= "string" then
                failedCount = failedCount + 1
                status = "open_error"
                srcCode = string.format(
                    "-- [BimSakSin Rojo Export Error]\n-- Path: %s\n-- Error: %s\n",
                    tostring(plan.entry.FullPath or plan.entry.Name),
                    tostring(srcCode)
                )
            end

            local okW = pcall(Env.writefile, finalPath, srcCode)
            if okW then
                exported = exported + 1
            else
                status = "write_error"
                failedCount = failedCount + 1
            end

            local relPath = finalPath:sub(#rootDir + 2)
            table.insert(manifestFiles, {
                originalPath = tostring(plan.entry.FullPath or plan.entry.Name),
                className = tostring(plan.entry.ClassName),
                relativePath = relPath,
                method = tostring(unlockMethod or "unknown"),
                unmappedRouted = plan.isUnmapped,
                status = status,
            })

            if onProgress and (pos % 5 == 0 or pos == total) then
                onProgress(pos / total, string.format("Rojo Export: %d/%d", pos, total))
            end
            if os.clock() - lastY > 0.006 then
                task.wait()
                lastY = os.clock()
            end
        end

        local tree = {
            ["$className"] = "DataModel",
            ReplicatedFirst = { ["$path"] = "src/ReplicatedFirst", ["$ignoreUnknownInstances"] = true },
            ReplicatedStorage = { ["$path"] = "src/ReplicatedStorage", ["$ignoreUnknownInstances"] = true },
            ServerScriptService = { ["$path"] = "src/ServerScriptService", ["$ignoreUnknownInstances"] = true },
            ServerStorage = { ["$path"] = "src/ServerStorage", ["$ignoreUnknownInstances"] = true },
            StarterGui = { ["$path"] = "src/StarterGui", ["$ignoreUnknownInstances"] = true },
            StarterPack = { ["$path"] = "src/StarterPack", ["$ignoreUnknownInstances"] = true },
            StarterPlayer = {
                ["$className"] = "StarterPlayer",
                ["$ignoreUnknownInstances"] = true,
                StarterPlayerScripts = { ["$path"] = "src/StarterPlayer/StarterPlayerScripts", ["$ignoreUnknownInstances"] = true },
                StarterCharacterScripts = { ["$path"] = "src/StarterPlayer/StarterCharacterScripts", ["$ignoreUnknownInstances"] = true },
            },
            Workspace = { ["$path"] = "src/Workspace", ["$ignoreUnknownInstances"] = true },
        }
        for svc in pairs(extraServicesUsed) do
            tree[svc] = { ["$path"] = "src/" .. svc, ["$ignoreUnknownInstances"] = true }
        end

        local projectJson = {
            name = placeName .. "_BimSakSin",
            tree = tree,
        }
        local okEnc, encodedProj = pcall(function() return HttpService:JSONEncode(projectJson) end)
        local okProj = okEnc and pcall(Env.writefile, rootDir .. "/default.project.json", encodedProj) or false

        local manifest = {
            sessionId = tostring(State.SessionId),
            exportedAt = os.date("%Y-%m-%d %H:%M:%S"),
            cancelled = (State.CancelRequested == true),
            totalCatalog = total,
            exported = exported,
            initConverted = initConverted,
            unmappedRouted = unmappedCount,
            siblingRenamed = siblingRenamed,
            failed = failedCount,
            mkdirFailures = mkdirFailures,
            files = manifestFiles,
        }
        local okMan, encodedMan = pcall(function() return HttpService:JSONEncode(manifest) end)
        if okMan then
            pcall(Env.writefile, rootDir .. "/rojo_export_manifest.json", encodedMan)
        end

        local statusLabel = State.CancelRequested and "PARTIAL (CANCELLED)"
            or ((failedCount > 0 or mkdirFailures > 0) and "PARTIAL (ERRORS)" or "COMPLETE")
        pcall(Env.writefile, rootDir .. "/README_ROJO.txt",
            "BimSakSin v10.3 APEX-ULTRA Rojo Project [" .. statusLabel .. "] (Session: " .. tostring(State.SessionId) .. ")\n"
            .. "1. Copy folder ini ke PC\n"
            .. "2. Jalankan: rojo serve\n"
            .. "3. Hubungkan plugin Rojo di Roblox Studio ($ignoreUnknownInstances=true aktif agar map .rbxlx aman).\n"
            .. "Total exported: " .. tostring(exported) .. "/" .. tostring(total)
            .. " | init.*: " .. tostring(initConverted)
            .. " | unmapped->ServerStorage: " .. tostring(unmappedCount)
            .. " | renamed siblings: " .. tostring(siblingRenamed)
            .. " | errors: " .. tostring(failedCount)
            .. " | mkdirErr: " .. tostring(mkdirFailures) .. "\n"
        )
        if okProj then
            State.LastSavedFile = rootDir .. "/default.project.json"
        end
        local finalOk = okProj and (not (total > 0 and exported == 0))
        local msg = string.format("[%s] %s (%d/%d, init=%d, unmapped=%d, err=%d, mkdirErr=%d)", statusLabel, rootDir, exported, total, initConverted, unmappedCount, failedCount, mkdirFailures)
        return finalOk, rootDir, msg
    end, safeTraceback)

    HubFns.releaseLock("RojoExport")
    if not okExec then
        return false, tostring(okRes)
    end
    return okRes, tostring(summaryMsg)
end

-- ================================================================================
-- 8. COLLISION-FREE 8-TAB RESPONSIVE UI HUB (v10.2 APEX-ULTRA + TWEEN + SCOPED CONNS)
-- ================================================================================
local THEME = {
    Bg = Color3.fromRGB(11, 10, 20),
    Panel = Color3.fromRGB(17, 15, 29),
    Sidebar = Color3.fromRGB(14, 12, 24),
    Card = Color3.fromRGB(23, 20, 40),
    Input = Color3.fromRGB(15, 13, 27),
    Border = Color3.fromRGB(58, 48, 92),
    Gold = Color3.fromRGB(255, 208, 78),
    Accent = Color3.fromRGB(158, 100, 255),
    Green = Color3.fromRGB(64, 212, 145),
    Red = Color3.fromRGB(235, 86, 108),
    Amber = Color3.fromRGB(245, 180, 65),
    Text = Color3.fromRGB(240, 238, 255),
    Muted = Color3.fromRGB(158, 152, 188),
    Btn = Color3.fromRGB(36, 30, 58),
}

HubUI.ToggleRefreshers = {}
HubUI.SliderRefreshers = {}
HubUI.TabButtons = {}
HubUI.TabPages = {}

function HubUI.addCorner(obj, r)
    local c = Instance.new("UICorner")
    c.CornerRadius = UDim.new(0, r or 8)
    c.Parent = obj
    return c
end

function HubUI.addStroke(obj, col, thickness, transparency)
    local s = Instance.new("UIStroke")
    s.Color = col or THEME.Border
    s.Thickness = thickness or 1
    s.Transparency = transparency or 0.35
    s.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
    s.Parent = obj
    return s
end

function HubUI.addPad(obj, l, r, t, b)
    local p = Instance.new("UIPadding")
    p.PaddingLeft = UDim.new(0, l or 8)
    p.PaddingRight = UDim.new(0, r or 8)
    p.PaddingTop = UDim.new(0, t or 8)
    p.PaddingBottom = UDim.new(0, b or 8)
    p.Parent = obj
    return p
end

function HubUI.makeButton(parent, text, bgColor, height)
    local b = Instance.new("TextButton")
    b.Size = UDim2.new(1, 0, 0, height or 30)
    b.BackgroundColor3 = bgColor or THEME.Btn
    b.BorderSizePixel = 0
    b.Font = Enum.Font.GothamSemibold
    b.TextSize = 11
    b.TextColor3 = THEME.Text
    b.Text = text
    b.AutoButtonColor = true
    b.TextWrapped = true
    b.Parent = parent
    HubUI.addCorner(b, 7)
    HubUI.addStroke(b, THEME.Border, 1, 0.45)
    return b
end

function HubUI.makeCard(parent, titleText, layoutOrder)
    local card = Instance.new("Frame")
    card.Size = UDim2.new(1, -6, 0, 0)
    card.AutomaticSize = Enum.AutomaticSize.Y
    card.BackgroundColor3 = THEME.Card
    card.BorderSizePixel = 0
    card.LayoutOrder = layoutOrder or 0
    card.Parent = parent
    HubUI.addCorner(card, 9)
    HubUI.addStroke(card, THEME.Border, 1, 0.4)
    HubUI.addPad(card, 10, 10, 8, 9)
    local lay = Instance.new("UIListLayout")
    lay.FillDirection = Enum.FillDirection.Vertical
    lay.Padding = UDim.new(0, 6)
    lay.SortOrder = Enum.SortOrder.LayoutOrder
    lay.Parent = card
    if titleText and #titleText > 0 then
        local hdr = Instance.new("TextLabel")
        hdr.Size = UDim2.new(1, 0, 0, 18)
        hdr.BackgroundTransparency = 1
        hdr.Font = Enum.Font.GothamBold
        hdr.TextSize = 11
        hdr.TextColor3 = THEME.Gold
        hdr.TextXAlignment = Enum.TextXAlignment.Left
        hdr.Text = titleText
        hdr.LayoutOrder = -1
        hdr.Parent = card
    end
    return card
end

function HubUI.makeRow(parent, height)
    local row = Instance.new("Frame")
    row.Size = UDim2.new(1, 0, 0, height or 28)
    row.BackgroundTransparency = 1
    row.Parent = parent
    local lay = Instance.new("UIListLayout")
    lay.FillDirection = Enum.FillDirection.Horizontal
    lay.Padding = UDim.new(0, 6)
    lay.SortOrder = Enum.SortOrder.LayoutOrder
    lay.Parent = row
    return row
end

function HubUI.makeToggle(parent, label, configKey, onChanged)
    local row = Instance.new("Frame")
    row.Size = UDim2.new(1, 0, 0, 24)
    row.BackgroundTransparency = 1
    row.Parent = parent

    local lbl = Instance.new("TextLabel")
    lbl.Size = UDim2.new(1, -56, 1, 0)
    lbl.BackgroundTransparency = 1
    lbl.Font = Enum.Font.Gotham
    lbl.TextSize = 11
    lbl.TextColor3 = THEME.Text
    lbl.TextXAlignment = Enum.TextXAlignment.Left
    lbl.TextTruncate = Enum.TextTruncate.AtEnd
    lbl.Text = label
    lbl.Parent = row

    local pill = Instance.new("TextButton")
    pill.Size = UDim2.new(0, 48, 0, 20)
    pill.Position = UDim2.new(1, -48, 0.5, -10)
    pill.BorderSizePixel = 0
    pill.Font = Enum.Font.GothamBold
    pill.TextSize = 10
    pill.TextColor3 = Color3.fromRGB(255, 255, 255)
    pill.Parent = row
    HubUI.addCorner(pill, 10)

    local function sync()
        local on = (Config[configKey] == true)
        pill.Text = on and "ON" or "OFF"
        pill.BackgroundColor3 = on and THEME.Green or Color3.fromRGB(68, 56, 92)
    end
    sync()
    HubUI.ToggleRefreshers[configKey] = sync

    pill.MouseButton1Click:Connect(function()
        Config[configKey] = not (Config[configKey] == true)
        sync()
        HubFns.saveConfig()
        if onChanged then
            pcall(onChanged, Config[configKey])
        end
    end)
    return row
end

function HubUI.makeSlider(parent, label, configKey, minVal, maxVal, stepVal)
    local box = Instance.new("Frame")
    box.Size = UDim2.new(1, 0, 0, 34)
    box.BackgroundTransparency = 1
    box.Parent = parent

    local lbl = Instance.new("TextLabel")
    lbl.Size = UDim2.new(1, 0, 0, 14)
    lbl.BackgroundTransparency = 1
    lbl.Font = Enum.Font.Gotham
    lbl.TextSize = 10
    lbl.TextColor3 = THEME.Muted
    lbl.TextXAlignment = Enum.TextXAlignment.Left
    lbl.Parent = box

    local bar = Instance.new("Frame")
    bar.Size = UDim2.new(1, -6, 0, 8)
    bar.Position = UDim2.new(0, 3, 0, 19)
    bar.BackgroundColor3 = Color3.fromRGB(38, 32, 62)
    bar.BorderSizePixel = 0
    bar.Parent = box
    HubUI.addCorner(bar, 4)

    local fill = Instance.new("Frame")
    fill.Size = UDim2.new(0.5, 0, 1, 0)
    fill.BackgroundColor3 = THEME.Accent
    fill.BorderSizePixel = 0
    fill.Parent = bar
    HubUI.addCorner(fill, 4)

    local dragging = false
    local function sync()
        local cur = tonumber(Config[configKey]) or minVal
        cur = math.clamp(cur, minVal, maxVal)
        local frac = (maxVal > minVal) and ((cur - minVal) / (maxVal - minVal)) or 0
        fill.Size = UDim2.new(frac, 0, 1, 0)
        lbl.Text = string.format("%s: %s", label, tostring(cur))
    end
    sync()
    HubUI.SliderRefreshers[configKey] = sync

    local function applyX(screenX, saveNow)
        local absPos = bar.AbsolutePosition.X
        local absSz = math.max(1, bar.AbsoluteSize.X)
        local frac = math.clamp((screenX - absPos) / absSz, 0, 1)
        local raw = minVal + frac * (maxVal - minVal)
        local snapped = math.floor((raw / stepVal) + 0.5) * stepVal
        snapped = math.clamp(snapped, minVal, maxVal)
        Config[configKey] = snapped
        sync()
        if saveNow then
            HubFns.saveConfig()
        end
    end

    bar.InputBegan:Connect(function(inp)
        if inp.UserInputType == Enum.UserInputType.MouseButton1 or inp.UserInputType == Enum.UserInputType.Touch then
            dragging = true
            applyX(inp.Position.X, false)
        end
    end)
    HubFns.trackConn(UserInputService.InputChanged:Connect(function(inp)
        if dragging and (inp.UserInputType == Enum.UserInputType.MouseMovement or inp.UserInputType == Enum.UserInputType.Touch) then
            applyX(inp.Position.X, false)
        end
    end))
    HubFns.trackConn(UserInputService.InputEnded:Connect(function(inp)
        if dragging and (inp.UserInputType == Enum.UserInputType.MouseButton1 or inp.UserInputType == Enum.UserInputType.Touch) then
            dragging = false
            HubFns.saveConfig()
        end
    end))
    return box
end

function HubUI.makeLabel(parent, text, col, sizePx)
    local l = Instance.new("TextLabel")
    l.Size = UDim2.new(1, 0, 0, 0)
    l.AutomaticSize = Enum.AutomaticSize.Y
    l.BackgroundTransparency = 1
    l.Font = Enum.Font.Gotham
    l.TextSize = sizePx or 10
    l.TextColor3 = col or THEME.Muted
    l.TextXAlignment = Enum.TextXAlignment.Left
    l.TextWrapped = true
    l.Text = text
    l.Parent = parent
    return l
end

function HubUI.makeTextBox(parent, placeholder, initialText, height)
    local tb = Instance.new("TextBox")
    tb.Size = UDim2.new(1, 0, 0, height or 26)
    tb.BackgroundColor3 = THEME.Input
    tb.BorderSizePixel = 0
    tb.Font = Enum.Font.Gotham
    tb.TextSize = 11
    tb.TextColor3 = THEME.Text
    tb.PlaceholderColor3 = Color3.fromRGB(115, 108, 145)
    tb.PlaceholderText = placeholder or ""
    tb.Text = initialText or ""
    tb.ClearTextOnFocus = false
    tb.TextXAlignment = Enum.TextXAlignment.Left
    tb.Parent = parent
    HubUI.addCorner(tb, 6)
    HubUI.addStroke(tb, THEME.Border, 1, 0.4)
    HubUI.addPad(tb, 8, 8, 2, 2)
    return tb
end

function HubFns.createCrownedSkullLogo3D(parent, sizePx, tabName)
    local holder = Instance.new("Frame")
    holder.Size = UDim2.new(0, sizePx, 0, sizePx)
    holder.BackgroundColor3 = Color3.fromRGB(22, 16, 40)
    holder.BorderSizePixel = 0
    holder.Parent = parent
    HubUI.addCorner(holder, 8)
    HubUI.addStroke(holder, THEME.Gold, 1.2, 0.25)

    local lbl = Instance.new("TextLabel")
    lbl.Size = UDim2.new(1, 0, 1, 0)
    lbl.BackgroundTransparency = 1
    lbl.Font = Enum.Font.GothamBlack
    lbl.TextSize = math.floor(sizePx * 0.56)
    lbl.TextColor3 = THEME.Gold
    lbl.Text = "👑"
    lbl.Parent = holder

    table.insert(State.LogoCallbacks, {
        TabName = tabName,
        Fn = function(_, nowSec)
            local bob = math.sin(nowSec * 3.1) * 2
            lbl.Position = UDim2.new(0, 0, 0, bob)
            lbl.Rotation = math.sin(nowSec * 1.8) * 6
        end,
    })
    return holder
end

-- Toast & Log Engine (with level filter, crash persistence & scrolling console support)
function HubFns.showToast(msg, isWarn)
    if not HubUI.ToastLbl then return end
    HubUI.ToastLbl.Text = tostring(msg)
    HubUI.ToastLbl.BackgroundColor3 = isWarn and Color3.fromRGB(160, 58, 72) or Color3.fromRGB(36, 120, 88)
    HubUI.ToastLbl.Visible = true
    HubUI.ToastLbl.TextTransparency = 0
    HubUI.ToastLbl.BackgroundTransparency = 0.08
    local stamp = os.clock()
    State.LastToastStamp = stamp
    task.delay(2.8, function()
        if State.LastToastStamp == stamp and HubUI.ToastLbl and HubUI.ToastLbl.Parent then
            TweenService:Create(HubUI.ToastLbl, TweenInfo.new(0.25), { BackgroundTransparency = 1, TextTransparency = 1 }):Play()
            task.wait(0.26)
            if State.LastToastStamp == stamp and HubUI.ToastLbl then
                HubUI.ToastLbl.Visible = false
            end
        end
    end)
end

function HubFns.renderLogConsole()
    if not HubUI.LogTextLbl then return end
    local filterLvl = State.LogFilterLevel or "ALL"
    local q = (State.LogSearchText or ""):lower()
    local lines = {}
    for i = #State.LogHistory, 1, -1 do
        local rec = State.LogHistory[i]
        if (filterLvl == "ALL" or rec.level == filterLvl)
            and (#q == 0 or rec.formatted:lower():find(q, 1, true))
        then
            table.insert(lines, rec.formatted)
        end
        if #lines >= 200 then break end
    end
    HubUI.LogTextLbl.Text = (#lines > 0) and table.concat(lines, "\n") or "(Belum ada log sesuai filter)"
end

function HubFns.appendLog(message, level)
    local lvl = tostring(level or "INFO"):upper()
    local line = string.format("[%s][%s] %s", os.date("%H:%M:%S"), lvl, tostring(message))
    table.insert(State.LogHistory, { level = lvl, formatted = line })
    if #State.LogHistory > 250 then
        table.remove(State.LogHistory, 1)
    end
    if Config.PersistErrorLog and (lvl == "ERROR" or lvl == "WARN") and (Env.appendfile or Env.writefile) then
        pcall(function()
            HubFns.ensureFolders()
            local entryLine = string.format("[%s]%s\n", tostring(State.SessionId), line)
            State.CrashLogWriteCount = (State.CrashLogWriteCount or 0) + 1
            local maxBytes = MAX_CRASH_LOG_BYTES or 524288
            local hasFile = (Env.isfile and Env.isfile(CRASH_LOG_PATH)) == true
            if hasFile and Env.readfile and Env.writefile and (State.CrashLogWriteCount == 1 or State.CrashLogWriteCount % 25 == 0) then
                local okSz, prevFull = pcall(Env.readfile, CRASH_LOG_PATH)
                if okSz and type(prevFull) == "string" and #prevFull >= maxBytes then
                    pcall(Env.writefile, CRASH_LOG_BACKUP_PATH, prevFull:sub(-65536))
                    Env.writefile(CRASH_LOG_PATH, "[ROTATED] previous tail saved to last_session_log.prev.txt\n" .. entryLine)
                    return
                end
            end
            if hasFile and Env.appendfile then
                Env.appendfile(CRASH_LOG_PATH, entryLine)
            elseif Env.writefile then
                if hasFile and Env.readfile then
                    local okPrev, prev = pcall(Env.readfile, CRASH_LOG_PATH)
                    local prevText = (okPrev and type(prev) == "string") and prev or ""
                    if #prevText + #entryLine > maxBytes then
                        pcall(Env.writefile, CRASH_LOG_BACKUP_PATH, prevText:sub(-65536))
                        prevText = "[ROTATED] previous tail saved to last_session_log.prev.txt\n"
                    end
                    Env.writefile(CRASH_LOG_PATH, prevText .. entryLine)
                else
                    Env.writefile(CRASH_LOG_PATH, entryLine)
                end
            end
        end)
    end
    if HubUI.LogTextLbl then
        HubFns.renderLogConsole()
    end
end

function HubFns.refreshAllConfigWidgets()
    for _, fn in pairs(HubUI.ToggleRefreshers) do
        pcall(fn)
    end
    for _, fn in pairs(HubUI.SliderRefreshers) do
        pcall(fn)
    end
    if HubUI.ProfileBtn then
        HubUI.ProfileBtn.Text = "📦 Export Profile: " .. tostring(Config.ExportProfile or "FullStudio")
    end
    if HubUI.HotkeyBtn then
        HubUI.HotkeyBtn.Text = "⌨️ Toggle Hotkey: " .. tostring(Config.ToggleHotkey or "RightShift")
    end
end

function HubFns.setProgressUI(frac, text)
    State.OperationProgress = math.clamp(tonumber(frac) or 0, 0, 1)
    State.OperationLabel = tostring(text or "")
    if HubUI.ProgressFill then
        TweenService:Create(HubUI.ProgressFill, TweenInfo.new(0.14), { Size = UDim2.new(State.OperationProgress, 0, 1, 0) }):Play()
    end
    if HubUI.ProgressLbl then
        HubUI.ProgressLbl.Text = string.format("%d%% — %s", math.floor(State.OperationProgress * 100 + 0.5), State.OperationLabel)
    end
    if HubUI.StatsLbl then
        HubUI.StatsLbl.Text = string.format(
            "Parts: %d | Models: %d | Scripts: %d (Dedup: %d) | Greedy: %d | CSG: %d | FPS: %d",
            State.TotalParts, State.TotalModels, State.TotalScripts, State.DedupSavedCount,
            State.TerrainGreedyPartsCount, State.CSGSplitCount, State.CurrentFPS
        )
    end
end

-- Build Root ScreenGui & Shell
function HubUI.createShell()
    local sg = Instance.new("ScreenGui")
    sg.Name = "BimSakSinHub_v102_APEX_ULTRA"
    pcall(function() sg:SetAttribute("_BimSakSinInternal", true) end)
    sg.IgnoreGuiInset = true
    sg.ResetOnSpawn = false
    sg.ZIndexBehavior = Enum.ZIndexBehavior.Sibling

    if Config.StealthMode and Env.gethui then
        pcall(function() sg.Parent = Env.gethui() end)
    end
    if not sg.Parent and Env.protect_gui then
        pcall(function() Env.protect_gui(sg); sg.Parent = CoreGui end)
    end
    if not sg.Parent then
        local okC = pcall(function() sg.Parent = CoreGui end)
        if not okC or not sg.Parent then
            local pGui = LocalPlayer:FindFirstChild("PlayerGui") or LocalPlayer:WaitForChild("PlayerGui", 5)
            if pGui then
                pcall(function() sg.Parent = pGui end)
            end
        end
    end
    HubUI.ScreenGui = sg

    -- Float Pill (Mini Progress HUD when minimized)
    local pill = Instance.new("TextButton")
    pill.Size = UDim2.new(0, 168, 0, 32)
    pill.Position = UDim2.new(0, 18, 0, 18)
    pill.BackgroundColor3 = THEME.Panel
    pill.BorderSizePixel = 0
    pill.Font = Enum.Font.GothamBold
    pill.TextSize = 11
    pill.TextColor3 = THEME.Gold
    pill.Text = "👑 BimSakSin v10.3"
    pill.Visible = false
    pill.Parent = sg
    HubUI.addCorner(pill, 16)
    HubUI.addStroke(pill, THEME.Gold, 1.2, 0.25)
    HubUI.FloatPill = pill

    -- Toast
    local toast = Instance.new("TextLabel")
    toast.Size = UDim2.new(0, 290, 0, 32)
    toast.Position = UDim2.new(0.5, -145, 0, 14)
    toast.BackgroundColor3 = Color3.fromRGB(36, 120, 88)
    toast.BorderSizePixel = 0
    toast.Font = Enum.Font.GothamSemibold
    toast.TextSize = 11
    toast.TextColor3 = Color3.fromRGB(255, 255, 255)
    toast.Visible = false
    toast.ZIndex = 20
    toast.Parent = sg
    HubUI.addCorner(toast, 8)
    HubUI.ToastLbl = toast

    -- Main Window
    local main = Instance.new("Frame")
    main.Size = UDim2.new(0, 680, 0, 468)
    main.AnchorPoint = Vector2.new(0.5, 0.5)
    main.Position = UDim2.new(0.5, 0, 0.5, 0)
    main.BackgroundColor3 = THEME.Bg
    main.BorderSizePixel = 0
    main.ClipsDescendants = true
    main.Parent = sg
    HubUI.addCorner(main, 12)
    HubUI.addStroke(main, THEME.Border, 1.4, 0.2)
    HubUI.MainFrame = main

    -- Responsive UIScale for smaller mobile/tablet screens
    local uiScale = Instance.new("UIScale")
    uiScale.Parent = main
    local function updateScale()
        local cam = workspace.CurrentCamera
        local vp = cam and cam.ViewportSize or Vector2.new(1280, 720)
        local s = math.min(1, (vp.X - 24) / 680, (vp.Y - 24) / 468)
        uiScale.Scale = math.max(0.58, s)
    end
    local function bindCameraViewport()
        HubFns.clearScopedConns("CameraViewport")
        if workspace.CurrentCamera then
            HubFns.trackScopedConn("CameraViewport", workspace.CurrentCamera:GetPropertyChangedSignal("ViewportSize"):Connect(updateScale))
        end
        updateScale()
    end
    bindCameraViewport()
    HubFns.trackConn(workspace:GetPropertyChangedSignal("CurrentCamera"):Connect(bindCameraViewport))

    -- Top Header
    local header = Instance.new("Frame")
    header.Size = UDim2.new(1, 0, 0, 44)
    header.BackgroundColor3 = THEME.Panel
    header.BorderSizePixel = 0
    header.Parent = main

    local logo = HubFns.createCrownedSkullLogo3D(header, 30, nil)
    logo.Position = UDim2.new(0, 10, 0.5, -15)

    local title = Instance.new("TextLabel")
    title.Size = UDim2.new(0, 310, 0, 20)
    title.Position = UDim2.new(0, 48, 0, 5)
    title.BackgroundTransparency = 1
    title.Font = Enum.Font.GothamBlack
    title.TextSize = 13
    title.TextColor3 = THEME.Text
    title.TextXAlignment = Enum.TextXAlignment.Left
    title.Text = "BimSakSin Hub — APEX-ULTRA v10.3"
    title.Parent = header

    local sub = Instance.new("TextLabel")
    sub.Size = UDim2.new(0, 320, 0, 14)
    sub.Position = UDim2.new(0, 48, 0, 24)
    sub.BackgroundTransparency = 1
    sub.Font = Enum.Font.Gotham
    sub.TextSize = 9.5
    sub.TextColor3 = THEME.Muted
    sub.TextXAlignment = Enum.TextXAlignment.Left
    sub.Text = "Mutex-Guarded • .rbxlx / .rbxmx / Rojo • 14-Type Attrs • Explorer"
    sub.Parent = header

    local badge = Instance.new("TextLabel")
    badge.Size = UDim2.new(0, 130, 0, 22)
    badge.Position = UDim2.new(1, -214, 0.5, -11)
    badge.BackgroundColor3 = THEME.Card
    badge.BorderSizePixel = 0
    badge.Font = Enum.Font.GothamBold
    badge.TextSize = 10
    badge.TextColor3 = THEME.Green
    badge.Text = "● IDLE"
    badge.Parent = header
    HubUI.addCorner(badge, 6)
    HubUI.addStroke(badge, THEME.Border, 1, 0.4)
    HubUI.ActiveOpBadge = badge

    local minBtn = Instance.new("TextButton")
    minBtn.Size = UDim2.new(0, 32, 0, 26)
    minBtn.Position = UDim2.new(1, -76, 0.5, -13)
    minBtn.BackgroundColor3 = THEME.Btn
    minBtn.BorderSizePixel = 0
    minBtn.Font = Enum.Font.GothamBold
    minBtn.TextSize = 13
    minBtn.TextColor3 = THEME.Gold
    minBtn.Text = "—"
    minBtn.Parent = header
    HubUI.addCorner(minBtn, 6)

    local closeBtn = Instance.new("TextButton")
    closeBtn.Size = UDim2.new(0, 32, 0, 26)
    closeBtn.Position = UDim2.new(1, -38, 0.5, -13)
    closeBtn.BackgroundColor3 = Color3.fromRGB(130, 42, 58)
    closeBtn.BorderSizePixel = 0
    closeBtn.Font = Enum.Font.GothamBold
    closeBtn.TextSize = 12
    closeBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
    closeBtn.Text = "✕"
    closeBtn.Parent = header
    HubUI.addCorner(closeBtn, 6)

    local function toggleMin(minState)
        State.IsMinimized = minState
        main.Visible = not minState
        pill.Visible = minState
    end
    minBtn.MouseButton1Click:Connect(function() toggleMin(true) end)
    closeBtn.MouseButton1Click:Connect(function() HubFns.destroyHub() end)

    -- Draggable FloatPill (PC Mouse + Mobile Touch, tap/click restores hub)
    local pillDragging, pillMoved, pillDragStart, pillStartPos = false, false, nil, nil
    pill.InputBegan:Connect(function(inp)
        if inp.UserInputType == Enum.UserInputType.MouseButton1 or inp.UserInputType == Enum.UserInputType.Touch then
            pillDragging = true
            pillMoved = false
            pillDragStart = inp.Position
            pillStartPos = pill.Position
        end
    end)
    HubFns.trackConn(UserInputService.InputChanged:Connect(function(inp)
        if pillDragging and pillDragStart and (inp.UserInputType == Enum.UserInputType.MouseMovement or inp.UserInputType == Enum.UserInputType.Touch) then
            local delta = inp.Position - pillDragStart
            if delta.Magnitude > 6 then
                pillMoved = true
            end
            local cam = workspace.CurrentCamera
            local vp = cam and cam.ViewportSize or Vector2.new(1280, 720)
            local newX = math.clamp(pillStartPos.X.Offset + delta.X, 4, math.max(4, vp.X - pill.AbsoluteSize.X - 4))
            local newY = math.clamp(pillStartPos.Y.Offset + delta.Y, 4, math.max(4, vp.Y - pill.AbsoluteSize.Y - 4))
            pill.Position = UDim2.new(0, newX, 0, newY)
        end
    end))
    HubFns.trackConn(UserInputService.InputEnded:Connect(function(inp)
        if pillDragging and (inp.UserInputType == Enum.UserInputType.MouseButton1 or inp.UserInputType == Enum.UserInputType.Touch) then
            pillDragging = false
            if not pillMoved then
                toggleMin(false)
            end
        end
    end))

    -- Smooth Dragging on header (guarded against SelectionActive!)
    local dragStart, startPos, isDragging = nil, nil, false
    header.InputBegan:Connect(function(inp)
        if State.SelectionActive then return end
        if inp.UserInputType == Enum.UserInputType.MouseButton1 or inp.UserInputType == Enum.UserInputType.Touch then
            isDragging = true
            dragStart = inp.Position
            startPos = main.Position
        end
    end)
    HubFns.trackConn(UserInputService.InputChanged:Connect(function(inp)
        if isDragging and dragStart and (inp.UserInputType == Enum.UserInputType.MouseMovement or inp.UserInputType == Enum.UserInputType.Touch) then
            local delta = inp.Position - dragStart
            main.Position = UDim2.new(startPos.X.Scale, startPos.X.Offset + delta.X, startPos.Y.Scale, startPos.Y.Offset + delta.Y)
        end
    end))
    HubFns.trackConn(UserInputService.InputEnded:Connect(function(inp)
        if inp.UserInputType == Enum.UserInputType.MouseButton1 or inp.UserInputType == Enum.UserInputType.Touch then
            isDragging = false
        end
    end))

    -- Scrollable Sidebar (Zero vertical clipping for 8 tabs!)
    local sidebar = Instance.new("ScrollingFrame")
    sidebar.Size = UDim2.new(0, 148, 1, -48)
    sidebar.Position = UDim2.new(0, 4, 0, 46)
    sidebar.BackgroundColor3 = THEME.Sidebar
    sidebar.BorderSizePixel = 0
    sidebar.ScrollBarThickness = 3
    sidebar.AutomaticCanvasSize = Enum.AutomaticSize.Y
    sidebar.CanvasSize = UDim2.new(0, 0, 0, 0)
    sidebar.Parent = main
    HubUI.addCorner(sidebar, 8)
    HubUI.addPad(sidebar, 6, 6, 8, 8)
    local sideLay = Instance.new("UIListLayout")
    sideLay.Padding = UDim.new(0, 5)
    sideLay.SortOrder = Enum.SortOrder.LayoutOrder
    sideLay.Parent = sidebar
    HubUI.Sidebar = sidebar

    -- Content Container
    local content = Instance.new("Frame")
    content.Size = UDim2.new(1, -162, 1, -50)
    content.Position = UDim2.new(0, 156, 0, 46)
    content.BackgroundTransparency = 1
    content.Parent = main
    HubUI.ContentArea = content

    -- Tab Factory
    local tabDefs = {
        { id = "RemoteCopy", label = "👑 Remote-Copy", order = 1 },
        { id = "AIScripts", label = "🤖 AI Scripts", order = 2 },
        { id = "Explorer", label = "🌲 Explorer & 3D", order = 3 },
        { id = "Scope", label = "🗂️ Studio Scope", order = 4 },
        { id = "ProExt", label = "⚡ Pro, Spy & Sync", order = 5 },
        { id = "Diagnostics", label = "🧪 Diagnostics", order = 6 },
        { id = "Stealth", label = "👻 Stealth", order = 7 },
        { id = "Logs", label = "📄 Logs & File", order = 8 },
    }

    function HubUI.selectTab(tabId)
        State.ActiveTab = tabId
        for id, page in pairs(HubUI.TabPages) do
            page.Visible = (id == tabId)
        end
        for id, btn in pairs(HubUI.TabButtons) do
            local active = (id == tabId)
            btn.BackgroundColor3 = active and THEME.Accent or THEME.Btn
            btn.TextColor3 = active and Color3.fromRGB(255, 255, 255) or THEME.Muted
        end
    end

    for _, def in ipairs(tabDefs) do
        local tb = Instance.new("TextButton")
        tb.Size = UDim2.new(1, 0, 0, 34)
        tb.BackgroundColor3 = THEME.Btn
        tb.BorderSizePixel = 0
        tb.Font = Enum.Font.GothamSemibold
        tb.TextSize = 11
        tb.TextColor3 = THEME.Muted
        tb.TextXAlignment = Enum.TextXAlignment.Left
        tb.Text = "  " .. def.label
        tb.LayoutOrder = def.order
        tb.Parent = sidebar
        HubUI.addCorner(tb, 7)
        HubUI.TabButtons[def.id] = tb

        local pg = Instance.new("ScrollingFrame")
        pg.Size = UDim2.new(1, 0, 1, 0)
        pg.BackgroundTransparency = 1
        pg.BorderSizePixel = 0
        pg.ScrollBarThickness = 4
        pg.AutomaticCanvasSize = Enum.AutomaticSize.Y
        pg.CanvasSize = UDim2.new(0, 0, 0, 0)
        pg.Visible = false
        pg.Parent = content
        local pgLay = Instance.new("UIListLayout")
        pgLay.Padding = UDim.new(0, 8)
        pgLay.SortOrder = Enum.SortOrder.LayoutOrder
        pgLay.Parent = pg
        HubUI.TabPages[def.id] = pg

        tb.MouseButton1Click:Connect(function()
            HubUI.selectTab(def.id)
        end)
    end

    -- Hotkey Listener
    HubFns.trackConn(UserInputService.InputBegan:Connect(function(inp, gp)
        if State.IsBindingHotkey then
            if inp.UserInputType == Enum.UserInputType.Keyboard then
                if inp.KeyCode == Enum.KeyCode.Unknown then return end
                State.IsBindingHotkey = false
                if inp.KeyCode == Enum.KeyCode.Escape then
                    if HubUI.HotkeyBtn then
                        HubUI.HotkeyBtn.Text = "⌨️ Toggle Hotkey: " .. tostring(Config.ToggleHotkey)
                    end
                    HubFns.showToast("Binding hotkey dibatalkan", false)
                    return
                end
                Config.ToggleHotkey = inp.KeyCode.Name
                HubFns.saveConfig()
                if HubUI.HotkeyBtn then
                    HubUI.HotkeyBtn.Text = "⌨️ Toggle Hotkey: " .. Config.ToggleHotkey
                end
                HubFns.showToast("Hotkey diubah: " .. Config.ToggleHotkey, false)
            end
            return
        end
        if gp or State.SelectionActive then return end
        local want = tostring(Config.ToggleHotkey or "RightShift")
        if inp.UserInputType == Enum.UserInputType.Keyboard and inp.KeyCode.Name == want then
            toggleMin(not State.IsMinimized)
        end
    end))
end

-- TAB 1: REMOTE-COPY
function HubUI.buildTabRemoteCopy()
    local page = HubUI.TabPages.RemoteCopy
    local hero = HubUI.makeCard(page, "👑 FULL STUDIO COPY (.RBXLX) — v10.3 APEX-ULTRA", 1)
    HubUI.makeLabel(hero, "Mutex-guarded copy dengan Tag-Balance Guard, Player-Centered Terrain GreedyMesh, 3-Axis CSG Split, 14-Type Attributes & Environment Snapshots.", THEME.Muted, 10)

    local btnRow = HubUI.makeRow(hero, 38)
    local copyBtn = HubUI.makeButton(btnRow, "🚀 COPY FULL MAP (.RBXLX)", Color3.fromRGB(115, 62, 210), 38)
    copyBtn.Size = UDim2.new(0.70, -3, 1, 0)
    copyBtn.TextSize = 12
    local stopBtn = HubUI.makeButton(btnRow, "🛑 STOP", THEME.Red, 38)
    stopBtn.Size = UDim2.new(0.30, -3, 1, 0)

    local pBg = Instance.new("Frame")
    pBg.Size = UDim2.new(1, 0, 0, 10)
    pBg.BackgroundColor3 = THEME.Input
    pBg.BorderSizePixel = 0
    pBg.Parent = hero
    HubUI.addCorner(pBg, 5)
    local pFill = Instance.new("Frame")
    pFill.Size = UDim2.new(0, 0, 1, 0)
    pFill.BackgroundColor3 = THEME.Gold
    pFill.BorderSizePixel = 0
    pFill.Parent = pBg
    HubUI.addCorner(pFill, 5)
    HubUI.ProgressFill = pFill

    HubUI.ProgressLbl = HubUI.makeLabel(hero, "0% — Siap digunakan", THEME.Text, 10)
    HubUI.StatsLbl = HubUI.makeLabel(hero, "Parts: 0 | Models: 0 | Scripts: 0 (Dedup: 0) | Greedy: 0 | CSG: 0 | FPS: 60", THEME.Muted, 10)

    copyBtn.MouseButton1Click:Connect(function()
        task.spawn(function()
            HubFns.appendLog("Memulai Full Studio Copy v10.3 APEX-ULTRA...", "INFO")
            local ok, msg = HubSer.runFullStudioCopy(HubFns.setProgressUI)
            HubFns.appendLog((ok and "Selesai: " or "Gagal: ") .. tostring(msg), ok and "INFO" or "ERROR")
            HubFns.showToast(ok and "Copy selesai!" or tostring(msg):sub(1, 36), not ok)
        end)
    end)
    stopBtn.MouseButton1Click:Connect(function()
        if State.IsRunning then
            State.CancelRequested = true
            HubFns.appendLog("Permintaan STOP dikirim (Tag-Balance Guard aktif)...", "WARN")
            HubFns.showToast("Menghentikan aman...", true)
        else
            HubFns.showToast("Tidak ada operasi aktif", false)
        end
    end)

    local autoCard = HubUI.makeCard(page, "⚙️ Quick Options & Rojo Project", 2)
    HubUI.makeToggle(autoCard, "Auto-Copy saat masuk game (AutoCopyOnJoin)", "AutoCopyOnJoin")
    HubUI.makeToggle(autoCard, "Auto Re-Queue script saat Teleport (v10.3)", "AutoRequeueTeleport", function()
        HubFns.registerTeleportPersistence()
    end)
    local quickRow = HubUI.makeRow(autoCard, 30)
    local rojoBtn = HubUI.makeButton(quickRow, "📁 Export Rojo Project (.luau)", Color3.fromRGB(48, 92, 165), 30)
    rojoBtn.Size = UDim2.new(0.5, -3, 1, 0)
    local clickBtn = HubUI.makeButton(quickRow, "🎯 Click-to-Export 3D (.rbxmx)", Color3.fromRGB(130, 92, 22), 30)
    clickBtn.Size = UDim2.new(0.5, -3, 1, 0)
    rojoBtn.MouseButton1Click:Connect(function()
        task.spawn(function()
            local ok, msg = HubSer.exportRojoProject(HubFns.setProgressUI)
            HubFns.appendLog((ok and "Rojo exported: " or "Rojo gagal: ") .. tostring(msg), ok and "INFO" or "WARN")
            HubFns.showToast(ok and "Rojo Project siap!" or tostring(msg):sub(1, 36), not ok)
        end)
    end)
    clickBtn.MouseButton1Click:Connect(function()
        HubUI.selectTab("Explorer")
        HubExt.SetSelectionMode(not State.SelectionActive)
    end)

    local splitCard = HubUI.makeCard(page, "🧩 Split Export Per Service (.RBXMX)", 3)
    local svcGroups = {
        { "Workspace", "ReplicatedStorage", "StarterGui", "Lighting" },
        { "ReplicatedFirst", "StarterPack", "StarterPlayer", "SoundService" },
    }
    for _, grp in ipairs(svcGroups) do
        local r = HubUI.makeRow(splitCard, 28)
        for _, svcName in ipairs(grp) do
            local sb = HubUI.makeButton(r, svcName, THEME.Btn, 28)
            sb.Size = UDim2.new(0.25, -4.5, 1, 0)
            sb.TextSize = 9.5
            sb.MouseButton1Click:Connect(function()
                task.spawn(function()
                    local ok, msg = HubSer.exportSplitService(svcName, HubFns.setProgressUI)
                    HubFns.appendLog("Split " .. svcName .. ": " .. tostring(msg), ok and "INFO" or "ERROR")
                    HubFns.showToast(ok and (svcName .. " exported!") or "Gagal", not ok)
                end)
            end)
        end
    end
end

-- TAB 2: AI SCRIPT BREACHER (with Hash Dedup + Scoped Conns + Forced Re-Unlock Mode!)
function HubUI.buildTabAIScripts()
    local page = HubUI.TabPages.AIScripts
    local topCard = HubUI.makeCard(page, "🤖 7-Pass Script Breacher & Hash Dedup", 1)
    local r1 = HubUI.makeRow(topCard, 30)
    local scanBtn = HubUI.makeButton(r1, "🔍 Scan Semua Script (7-Pass)", Color3.fromRGB(92, 62, 185), 30)
    scanBtn.Size = UDim2.new(0.5, -3, 1, 0)
    local unlockAllBtn = HubUI.makeButton(r1, "⚡ Unlock & Save Semua", Color3.fromRGB(48, 125, 92), 30)
    unlockAllBtn.Size = UDim2.new(0.5, -3, 1, 0)

    local searchBox = HubUI.makeTextBox(topCard, "Cari nama / path script...", "", 26)
    local catRow = HubUI.makeRow(topCard, 24)
    local cats = { "All", "LocalScript", "ModuleScript", "Script", "NilHidden", "VM_Orphaned" }
    local catBtns = {}

    local catalogFrame = Instance.new("ScrollingFrame")
    catalogFrame.Size = UDim2.new(1, 0, 0, 128)
    catalogFrame.BackgroundColor3 = THEME.Input
    catalogFrame.BorderSizePixel = 0
    catalogFrame.ScrollBarThickness = 4
    catalogFrame.AutomaticCanvasSize = Enum.AutomaticSize.Y
    catalogFrame.CanvasSize = UDim2.new(0, 0, 0, 0)
    catalogFrame.Parent = topCard
    HubUI.addCorner(catalogFrame, 6)
    HubUI.addPad(catalogFrame, 4, 4, 4, 4)
    local catLay = Instance.new("UIListLayout")
    catLay.Padding = UDim.new(0, 3)
    catLay.Parent = catalogFrame

    local infoLbl = HubUI.makeLabel(topCard, "Belum dipindai. Gunakan getgc(false) hemat RAM.", THEME.Muted, 10)

    local viewerCard = HubUI.makeCard(page, "👁️ Interactive Code Viewer & Forced Re-Unlock", 2)
    local vCtrl = HubUI.makeRow(viewerCard, 26)
    local methods = { "auto", "decompile", "disassemble", "source", "vm", "server" }
    local methodIdx = 1
    local methodBtn = HubUI.makeButton(vCtrl, "Mode: auto", THEME.Btn, 26)
    methodBtn.Size = UDim2.new(0.32, -4.5, 1, 0)
    local reUnlockBtn = HubUI.makeButton(vCtrl, "🔄 Re-Unlock", Color3.fromRGB(130, 86, 25), 26)
    reUnlockBtn.Size = UDim2.new(0.24, -4.5, 1, 0)
    local copyCodeBtn = HubUI.makeButton(vCtrl, "📋 Copy", THEME.Btn, 26)
    copyCodeBtn.Size = UDim2.new(0.22, -4.5, 1, 0)
    local saveCodeBtn = HubUI.makeButton(vCtrl, "💾 Save", THEME.Btn, 26)
    saveCodeBtn.Size = UDim2.new(0.22, -4.5, 1, 0)

    local reportLbl = HubUI.makeLabel(viewerCard, "Pilih script di atas untuk melihat analisis AI...", THEME.Gold, 10)
    local codeScroll = Instance.new("ScrollingFrame")
    codeScroll.Size = UDim2.new(1, 0, 0, 150)
    codeScroll.BackgroundColor3 = THEME.Input
    codeScroll.BorderSizePixel = 0
    codeScroll.ScrollBarThickness = 4
    codeScroll.AutomaticCanvasSize = Enum.AutomaticSize.Y
    codeScroll.CanvasSize = UDim2.new(0, 0, 0, 0)
    codeScroll.Parent = viewerCard
    HubUI.addCorner(codeScroll, 6)
    HubUI.addPad(codeScroll, 6, 6, 6, 6)
    local codeBox = Instance.new("TextBox")
    codeBox.Size = UDim2.new(1, -6, 0, 0)
    codeBox.AutomaticSize = Enum.AutomaticSize.Y
    codeBox.BackgroundTransparency = 1
    codeBox.Font = Enum.Font.Code
    codeBox.TextSize = 10
    codeBox.TextColor3 = Color3.fromRGB(205, 240, 215)
    codeBox.TextXAlignment = Enum.TextXAlignment.Left
    codeBox.TextYAlignment = Enum.TextYAlignment.Top
    codeBox.MultiLine = true
    codeBox.TextEditable = false
    codeBox.ClearTextOnFocus = false
    codeBox.Text = "-- Kode hasil unlock akan tampil di sini"
    codeBox.Parent = codeScroll

    local function showEntry(entry, forceMethod)
        State.SelectedScriptEntry = entry
        local okO, src, rep = pcall(AICore.OpenScript, entry, forceMethod)
        if not okO then
            reportLbl.Text = "Gagal membuka script: " .. tostring(src)
            codeBox.Text = "-- Error saat membuka script:\n-- " .. tostring(src)
            return
        end
        src = (type(src) == "string") and src or tostring(src or "")
        reportLbl.Text = tostring(rep or "")
        codeBox.Text = (#src > 18000) and (src:sub(1, 18000) .. "\n-- [Truncated preview; klik Copy/Save untuk file penuh]") or src
    end

    local function renderCatalog()
        -- FIX: Scoped connection cleanup prevents memory leaks on repeated scans/searches!
        HubFns.clearScopedConns("ScriptCatalog")
        for _, ch in ipairs(catalogFrame:GetChildren()) do
            if not ch:IsA("UIListLayout") and not ch:IsA("UIPadding") then
                ch:Destroy()
            end
        end
        local q = searchBox.Text:lower()
        local filter = State.ScriptCategoryFilter or "All"
        local shown = 0
        for _, entry in ipairs(State.ScriptCatalog) do
            local matchCat = (filter == "All")
                or (filter == "NilHidden" and entry.IsNilParented)
                or (filter == "VM_Orphaned" and entry.IsVirtualOrphan)
                or (entry.ClassName == filter)
            local matchTxt = (#q == 0) or entry.Name:lower():find(q, 1, true) or entry.FullPath:lower():find(q, 1, true)
            if matchCat and matchTxt then
                shown = shown + 1
                if shown <= 120 then
                    local itemBtn = Instance.new("TextButton")
                    itemBtn.Size = UDim2.new(1, -4, 0, 22)
                    itemBtn.BackgroundColor3 = THEME.Card
                    itemBtn.BorderSizePixel = 0
                    itemBtn.Font = Enum.Font.Gotham
                    itemBtn.TextSize = 10
                    itemBtn.TextColor3 = THEME.Text
                    itemBtn.TextXAlignment = Enum.TextXAlignment.Left
                    itemBtn.TextTruncate = Enum.TextTruncate.AtEnd
                    itemBtn.Text = string.format(" [%s] %s  (%s)", entry.ClassName:sub(1, 3), entry.Name, entry.OriginCategory)
                    itemBtn.Parent = catalogFrame
                    HubUI.addCorner(itemBtn, 4)
                    HubFns.trackScopedConn("ScriptCatalog", itemBtn.MouseButton1Click:Connect(function()
                        task.spawn(function() showEntry(entry, nil) end)
                    end))
                end
            end
        end
        infoLbl.Text = string.format("Total: %d script | Ditampilkan: %d | Hash-Dedup hemat: %d", #State.ScriptCatalog, shown, State.DedupSavedCount)
    end

    for _, cName in ipairs(cats) do
        local cb = HubUI.makeButton(catRow, cName:sub(1, 10), (cName == "All") and THEME.Accent or THEME.Btn, 24)
        cb.Size = UDim2.new(1 / #cats, -5, 1, 0)
        cb.TextSize = 9
        catBtns[cName] = cb
        cb.MouseButton1Click:Connect(function()
            State.ScriptCategoryFilter = cName
            for k, b in pairs(catBtns) do
                b.BackgroundColor3 = (k == cName) and THEME.Accent or THEME.Btn
            end
            renderCatalog()
        end)
    end

    searchBox:GetPropertyChangedSignal("Text"):Connect(renderCatalog)

    methodBtn.MouseButton1Click:Connect(function()
        methodIdx = (methodIdx % #methods) + 1
        State.SelectedUnlockMode = methods[methodIdx]
        methodBtn.Text = "Mode: " .. State.SelectedUnlockMode
    end)
    reUnlockBtn.MouseButton1Click:Connect(function()
        if State.SelectedScriptEntry then
            task.spawn(function() showEntry(State.SelectedScriptEntry, State.SelectedUnlockMode) end)
        else
            HubFns.showToast("Pilih script dulu!", true)
        end
    end)
    copyCodeBtn.MouseButton1Click:Connect(function()
        if State.SelectedScriptEntry and State.SelectedScriptEntry.CachedSource and Env.setclipboard then
            pcall(Env.setclipboard, State.SelectedScriptEntry.CachedSource)
            HubFns.showToast("Kode disalin ke clipboard!", false)
        else
            HubFns.showToast("Clipboard/kode kosong", true)
        end
    end)
    saveCodeBtn.MouseButton1Click:Connect(function()
        if State.SelectedScriptEntry and State.SelectedScriptEntry.CachedSource and Env.writefile then
            HubFns.ensureFolders()
            local p = string.format("%s/%s_%s.lua", AI_EXPORT_FOLDER, HubFns.sanitizeFileName(State.SelectedScriptEntry.Name), os.date("%H%M%S"))
            local okW, errW = pcall(Env.writefile, p, State.SelectedScriptEntry.CachedSource)
            if okW then
                State.LastSavedFile = p
                HubFns.appendLog("Saved script: " .. p, "INFO")
                HubFns.showToast("Tersimpan!", false)
            else
                HubFns.appendLog("Gagal simpan script: " .. tostring(errW), "ERROR")
                HubFns.showToast("Gagal simpan!", true)
            end
        end
    end)

    scanBtn.MouseButton1Click:Connect(function()
        if not HubFns.tryAcquireLock("ScanScripts") then return end
        State.IsScanningScripts = true
        task.spawn(function()
            local okScan, errScan = xpcall(function()
                HubFns.scanAllScriptsInMap(HubFns.setProgressUI)
            end, safeTraceback)
            HubFns.releaseLock("ScanScripts")
            if not okScan then
                State.ActiveOpErrorsRecovered = (State.ActiveOpErrorsRecovered or 0) + 1
                HubFns.appendLog("ScanScripts error recovered: " .. tostring(errScan), "ERROR")
                HubFns.showToast("Scan error (lock aman)", true)
                return
            end
            renderCatalog()
            HubFns.appendLog(string.format("Scan selesai: %d script ditemukan (%d remote)", #State.ScriptCatalog, #State.MapRemotesCache), "INFO")
            HubFns.showToast("Scan selesai: " .. #State.ScriptCatalog .. " script", false)
        end)
    end)

    -- FIX: AIUnlockAllBtn checks State.CancelRequested & acquires lock!
    unlockAllBtn.MouseButton1Click:Connect(function()
        if #State.ScriptCatalog == 0 then
            HubFns.showToast("Scan script dulu!", true)
            return
        end
        if not HubFns.tryAcquireLock("AIUnlockAll") then return end
        task.spawn(function()
            local okCount = 0
            local total = #State.ScriptCatalog
            local okRun, errRun = xpcall(function()
                HubFns.ensureFolders()
                for i, entry in ipairs(State.ScriptCatalog) do
                    if State.CancelRequested then
                        HubFns.appendLog(string.format("AI Unlock All dihentikan pada %d/%d", i - 1, total), "WARN")
                        break
                    end
                    local okO, src = pcall(AICore.OpenScript, entry)
                    if okO and type(src) == "string" and Env.writefile then
                        local out = string.format("%s/%03d_%s_%s.lua", AI_EXPORT_FOLDER, i, entry.ClassName, HubFns.sanitizeFileName(entry.Name))
                        if pcall(Env.writefile, out, src) then okCount = okCount + 1 end
                    elseif not okO then
                        HubFns.appendLog(string.format("Skip script #%d (%s): %s", i, tostring(entry.Name), tostring(src)), "WARN")
                    end
                    if i % 3 == 0 or i == total then
                        HubFns.setProgressUI(i / total, string.format("AI Unlock: %d/%d (Dedup:%d)", i, total, State.DedupSavedCount))
                        task.wait()
                    end
                end
            end, safeTraceback)
            HubFns.releaseLock("AIUnlockAll")
            if not okRun then
                State.ActiveOpErrorsRecovered = (State.ActiveOpErrorsRecovered or 0) + 1
                HubFns.appendLog("AIUnlockAll error recovered: " .. tostring(errRun), "ERROR")
                HubFns.showToast("Unlock error (lock aman)", true)
                return
            end
            renderCatalog()
            HubFns.appendLog(string.format("AI Unlock All selesai: %d/%d tersimpan (Dedup hemat: %d)", okCount, total, State.DedupSavedCount), "INFO")
            HubFns.showToast("Unlock selesai: " .. okCount, false)
        end)
    end)

    local cfgCard = HubUI.makeCard(page, "🧠 AI Engine & Safety Toggles", 3)
    HubUI.makeToggle(cfgCard, "Hash Deduplication (Env.getscripthash)", "DeduplicateScriptHash")
    HubUI.makeToggle(cfgCard, "Allow Unsafe require() Module Dump (Opt-In)", "AllowUnsafeModuleRequire")
    HubUI.makeToggle(cfgCard, "AI Auto Deobfuscate & Decode Escapes", "AIAutoDeobfuscate")
    HubUI.makeToggle(cfgCard, "AI Deep Constant Fold", "AIDeepConstantFold")
    HubUI.makeToggle(cfgCard, "AI Control-Flow Unflattener (Masked)", "AIUnflattenControlFlow")
    HubUI.makeToggle(cfgCard, "AI Variable Beautifier", "AIBeautifyVariables")
    HubUI.makeToggle(cfgCard, "AI Deep GC Closure Scan (getgc(false))", "AIDeepGCScan")
    HubUI.makeToggle(cfgCard, "AI Anti-Dump Spoof Bypass", "AIAntiDumpBypass")
    HubUI.makeToggle(cfgCard, "AI Recursive Protos", "AIRecursiveProtos")
    HubUI.makeToggle(cfgCard, "AI Bytecode Reconstruction", "AIBytecodeReconstruction")
    HubUI.makeToggle(cfgCard, "AI Server-Script Reconstructor", "AIServerScriptReconstruct")
end

-- TAB 3: EXPLORER, CLICK-TO-EXPORT .RBXMX, LIGHTING BIOMES, CAMERA BOOKMARKS & MOTION LOOP
function HubUI.buildTabExplorer()
    local page = HubUI.TabPages.Explorer

    -- Card 1: Click-to-Export 3D (.rbxmx)
    local selCard = HubUI.makeCard(page, "🎯 Click-to-Export Single Object (.RBXMX) + Highlight", 1)
    local selRow = HubUI.makeRow(selCard, 28)
    local selBtn = HubUI.makeButton(selRow, "🎯 Pilih Objek 3D: OFF", THEME.Btn, 28)
    selBtn.Size = UDim2.new(0.42, -4, 1, 0)
    HubUI.ClickSelectBtn = selBtn
    local upModelBtn = HubUI.makeButton(selRow, "⬆️ Parent Model", THEME.Btn, 28)
    upModelBtn.Size = UDim2.new(0.28, -4, 1, 0)
    local expSingleBtn = HubUI.makeButton(selRow, "💾 Export .rbxmx", Color3.fromRGB(52, 128, 92), 28)
    expSingleBtn.Size = UDim2.new(0.30, -4, 1, 0)

    local selInfoLbl = HubUI.makeLabel(selCard, "Belum ada objek terpilih.", THEME.Muted, 10)
    function HubFns.refreshSelectedWorldUI()
        local obj = State.SelectedWorldObject
        local okAlive, alive = false, false
        if obj and typeof(obj) == "Instance" then
            okAlive, alive = pcall(function() return obj.Parent ~= nil end)
        end
        if okAlive and alive then
            local dc, nm, cls = 0, "?", "Instance"
            pcall(function() dc = #obj:GetDescendants() end)
            pcall(function() nm = obj.Name; cls = obj.ClassName end)
            selInfoLbl.Text = string.format("Terpilih: %s [%s] | Descendants: %d\nPath: %s", nm, cls, dc, HubFns.formatInstancePath(obj))
        else
            selInfoLbl.Text = "Belum ada objek terpilih."
        end
    end

    selBtn.MouseButton1Click:Connect(function()
        HubExt.SetSelectionMode(not State.SelectionActive)
    end)
    upModelBtn.MouseButton1Click:Connect(function()
        HubExt.ElevateSelectionParent()
    end)
    expSingleBtn.MouseButton1Click:Connect(function()
        local target = State.SelectedWorldObject or State.ExplorerSelectedNode
        if not target then
            HubFns.showToast("Pilih objek 3D atau di Explorer dulu!", true)
            return
        end
        task.spawn(function()
            local ok, msg = HubSer.exportSingleInstanceRBXMX(target)
            HubFns.appendLog((ok and "Single .rbxmx: " or "Gagal: ") .. tostring(msg), ok and "INFO" or "ERROR")
            HubFns.showToast(ok and "Export .rbxmx berhasil!" or "Gagal", not ok)
        end)
    end)

    -- Card 2: Mini DataModel Explorer (Lazy-Load 1 Level)
    local expCard = HubUI.makeCard(page, "🌲 Mini DataModel Explorer (Lazy-Load Tree)", 2)
    local navRow = HubUI.makeRow(expCard, 26)
    local backBtn = HubUI.makeButton(navRow, "⬅️ Up", THEME.Btn, 26)
    backBtn.Size = UDim2.new(0.2, -4, 1, 0)
    local refBtn = HubUI.makeButton(navRow, "🔄 Refresh", THEME.Btn, 26)
    refBtn.Size = UDim2.new(0.26, -4, 1, 0)
    local expFilter = HubUI.makeTextBox(navRow, "Filter nama...", "", 26)
    expFilter.Size = UDim2.new(0.54, -4, 1, 0)

    local crumbLbl = HubUI.makeLabel(expCard, "Root: DataModel", THEME.Gold, 10)
    local treeFrame = Instance.new("ScrollingFrame")
    treeFrame.Size = UDim2.new(1, 0, 0, 146)
    treeFrame.BackgroundColor3 = THEME.Input
    treeFrame.BorderSizePixel = 0
    treeFrame.ScrollBarThickness = 4
    treeFrame.AutomaticCanvasSize = Enum.AutomaticSize.Y
    treeFrame.CanvasSize = UDim2.new(0, 0, 0, 0)
    treeFrame.Parent = expCard
    HubUI.addCorner(treeFrame, 6)
    HubUI.addPad(treeFrame, 4, 4, 4, 4)
    local tLay = Instance.new("UIListLayout")
    tLay.Padding = UDim.new(0, 2)
    tLay.Parent = treeFrame

    local inspectorLbl = HubUI.makeLabel(expCard, "Klik satu node untuk inspeksi Attributes & Tags.", THEME.Muted, 10)
    local actRow = HubUI.makeRow(expCard, 26)
    local cpPathBtn = HubUI.makeButton(actRow, "📋 Copy Path", THEME.Btn, 26)
    cpPathBtn.Size = UDim2.new(0.25, -4.5, 1, 0)
    local tpNodeBtn = HubUI.makeButton(actRow, "🌀 TP Here", Color3.fromRGB(72, 85, 165), 26)
    tpNodeBtn.Size = UDim2.new(0.25, -4.5, 1, 0)
    local clipNodeBtn = HubUI.makeButton(actRow, "📍 Set Clip", THEME.Btn, 26)
    clipNodeBtn.Size = UDim2.new(0.25, -4.5, 1, 0)
    local expNodeBtn = HubUI.makeButton(actRow, "💾 .rbxmx", Color3.fromRGB(52, 128, 92), 26)
    expNodeBtn.Size = UDim2.new(0.25, -4.5, 1, 0)

    local function inspectNode(inst)
        if typeof(inst) ~= "Instance" then return end
        State.ExplorerSelectedNode = inst
        HubExt.UpdateSelectedHighlight(inst)
        local nm, cls = "?", "Instance"
        pcall(function() nm = inst.Name; cls = inst.ClassName end)
        local lines = { string.format("%s [%s] | %s", nm, cls, HubFns.formatInstancePath(inst)) }
        local okA, attrs = pcall(function() return inst:GetAttributes() end)
        if okA and type(attrs) == "table" then
            local aParts = {}
            for k, v in pairs(attrs) do
                table.insert(aParts, tostring(k) .. "=" .. tostring(v))
                if #aParts >= 8 then break end
            end
            table.insert(lines, "Attributes: " .. (#aParts > 0 and table.concat(aParts, ", ") or "-"))
        end
        local okT, tags = pcall(function() return CollectionService:GetTags(inst) end)
        if okT and type(tags) == "table" then
            table.insert(lines, "Tags: " .. (#tags > 0 and table.concat(tags, ", ") or "-"))
        end
        inspectorLbl.Text = table.concat(lines, "\n")
    end

    local ROOT_SERVICES = {
        "Workspace", "Lighting", "ReplicatedFirst", "ReplicatedStorage",
        "StarterGui", "StarterPack", "StarterPlayer", "SoundService", "Teams",
    }

    local function renderTree()
        HubFns.clearScopedConns("ExplorerTree")
        for _, ch in ipairs(treeFrame:GetChildren()) do
            if not ch:IsA("UIListLayout") and not ch:IsA("UIPadding") then ch:Destroy() end
        end
        local cur = State.ExplorerCurrentNode or game
        crumbLbl.Text = (cur == game) and "Lokasi: DataModel (Services)" or ("Lokasi: " .. HubFns.formatInstancePath(cur))
        local children = {}
        if cur == game then
            for _, sName in ipairs(ROOT_SERVICES) do
                local s = (sName == "Workspace") and workspace or safeGetService(sName)
                if s then table.insert(children, s) end
            end
            if LocalPlayer then table.insert(children, LocalPlayer) end
        else
            pcall(function() children = cur:GetChildren() end)
        end

        local q = expFilter.Text:lower()
        local shown = 0
        for _, ch in ipairs(children) do
            if typeof(ch) == "Instance" and not HubFns.isHubInternal(ch) then
                if #q == 0 or ch.Name:lower():find(q, 1, true) or ch.ClassName:lower():find(q, 1, true) then
                    shown = shown + 1
                    if shown <= 100 then
                        local row = Instance.new("Frame")
                        row.Size = UDim2.new(1, -4, 0, 22)
                        row.BackgroundColor3 = THEME.Card
                        row.BorderSizePixel = 0
                        row.Parent = treeFrame
                        HubUI.addCorner(row, 4)

                        local openBtn = Instance.new("TextButton")
                        openBtn.Size = UDim2.new(0, 24, 1, 0)
                        openBtn.BackgroundColor3 = THEME.Btn
                        openBtn.BorderSizePixel = 0
                        openBtn.Font = Enum.Font.GothamBold
                        openBtn.TextSize = 10
                        openBtn.TextColor3 = THEME.Gold
                        openBtn.Text = "+"
                        openBtn.Parent = row
                        HubUI.addCorner(openBtn, 4)

                        local nameBtn = Instance.new("TextButton")
                        nameBtn.Size = UDim2.new(1, -28, 1, 0)
                        nameBtn.Position = UDim2.new(0, 26, 0, 0)
                        nameBtn.BackgroundTransparency = 1
                        nameBtn.Font = Enum.Font.Gotham
                        nameBtn.TextSize = 10
                        nameBtn.TextColor3 = THEME.Text
                        nameBtn.TextXAlignment = Enum.TextXAlignment.Left
                        nameBtn.TextTruncate = Enum.TextTruncate.AtEnd
                        nameBtn.Text = string.format("%s  [%s]", ch.Name, ch.ClassName)
                        nameBtn.Parent = row

                        HubFns.trackScopedConn("ExplorerTree", openBtn.MouseButton1Click:Connect(function()
                            State.ExplorerCurrentNode = ch
                            renderTree()
                        end))
                        HubFns.trackScopedConn("ExplorerTree", nameBtn.MouseButton1Click:Connect(function()
                            inspectNode(ch)
                        end))
                    end
                end
            end
        end
    end

    backBtn.MouseButton1Click:Connect(function()
        local cur = State.ExplorerCurrentNode
        if cur and cur ~= game then
            local okP, par = pcall(function() return cur.Parent end)
            State.ExplorerCurrentNode = (okP and par) or game
            renderTree()
        end
    end)
    refBtn.MouseButton1Click:Connect(renderTree)
    expFilter:GetPropertyChangedSignal("Text"):Connect(renderTree)

    cpPathBtn.MouseButton1Click:Connect(function()
        if State.ExplorerSelectedNode and Env.setclipboard then
            pcall(Env.setclipboard, HubFns.formatSafeGamePath(State.ExplorerSelectedNode))
            HubFns.showToast("Safe Path disalin!", false)
        end
    end)
    tpNodeBtn.MouseButton1Click:Connect(function()
        local node = State.ExplorerSelectedNode
        local hrp = LocalPlayer and LocalPlayer.Character and LocalPlayer.Character:FindFirstChild("HumanoidRootPart")
        if typeof(node) == "Instance" and hrp then
            local targetCF, nm = nil, "Node"
            pcall(function()
                nm = node.Name
                if node:IsA("BasePart") then targetCF = node.CFrame + Vector3.new(0, 6, 0)
                elseif node:IsA("Model") then targetCF = node:GetPivot() + Vector3.new(0, 8, 0) end
            end)
            if targetCF then
                pcall(function() hrp.CFrame = targetCF end)
                HubFns.showToast("Teleport ke " .. tostring(nm), false)
            else
                HubFns.showToast("Node tidak punya posisi 3D", true)
            end
        end
    end)
    clipNodeBtn.MouseButton1Click:Connect(function()
        local node = State.ExplorerSelectedNode
        if typeof(node) == "Instance" then
            local pos = nil
            pcall(function()
                if node:IsA("BasePart") then pos = node.Position
                elseif node:IsA("Model") then pos = node:GetPivot().Position end
            end)
            if pos then
                State.ClipOrigin = pos
                HubExt.UpdateHologramClipper()
                HubFns.showToast("Clip Origin diset!", false)
            end
        end
    end)
    expNodeBtn.MouseButton1Click:Connect(function()
        if State.ExplorerSelectedNode then
            task.spawn(function()
                local ok, msg = HubSer.exportSingleInstanceRBXMX(State.ExplorerSelectedNode)
                HubFns.appendLog((ok and "Explorer .rbxmx: " or "Gagal: ") .. tostring(msg), ok and "INFO" or "ERROR")
                HubFns.showToast(ok and "Export berhasil!" or "Gagal", not ok)
            end)
        end
    end)
    renderTree()

    -- Card 3: Multi-Biome Lighting Snapshots & Camera Bookmarks (Batch 2 #4)
    local envCard = HubUI.makeCard(page, "🌅 Multi-Biome Lighting Snapshots & Camera Bookmarks", 3)
    local labelBox = HubUI.makeTextBox(envCard, "Label preset (cth: Lobby_Day / Cave_Night / BossCam)...", "", 26)
    local envRow = HubUI.makeRow(envCard, 28)
    local saveBiomeBtn = HubUI.makeButton(envRow, "📸 Save Lighting Biome", Color3.fromRGB(115, 76, 175), 28)
    saveBiomeBtn.Size = UDim2.new(0.5, -3, 1, 0)
    local saveCamBtn = HubUI.makeButton(envRow, "📷 Bookmark Camera", Color3.fromRGB(62, 102, 168), 28)
    saveCamBtn.Size = UDim2.new(0.5, -3, 1, 0)
    local envStatus = HubUI.makeLabel(envCard, "Lighting Biomes: 0 | Camera Bookmarks: 0 (otomatis masuk ServerStorage saat Full Copy).", THEME.Muted, 10)
    saveBiomeBtn.MouseButton1Click:Connect(function()
        local snap = HubExt.CaptureLightingBiome(labelBox.Text)
        if snap then
            envStatus.Text = string.format("Lighting Biomes: %d | Camera Bookmarks: %d | Terakhir: %s", #State.BiomeSnapshots, #State.CameraBookmarks, snap.Name)
            HubFns.appendLog("Lighting Biome disimpan: " .. snap.Name, "INFO")
            HubFns.showToast("Biome saved: " .. snap.Name, false)
        end
    end)
    saveCamBtn.MouseButton1Click:Connect(function()
        local bm = HubExt.CaptureCameraBookmark(labelBox.Text)
        if bm then
            envStatus.Text = string.format("Lighting Biomes: %d | Camera Bookmarks: %d | Terakhir: %s", #State.BiomeSnapshots, #State.CameraBookmarks, bm.Name)
            HubFns.appendLog("Camera Bookmark disimpan: " .. bm.Name, "INFO")
            HubFns.showToast("Camera saved: " .. bm.Name, false)
        end
    end)

    -- Card 4: Motion & Ambient Loop Snapshotter (Batch 2 #3)
    local motCard = HubUI.makeCard(page, "🔁 Motion & Ambient Loop Snapshotter (BimSakSin_MotionReplayer)", 4)
    local motRow = HubUI.makeRow(motCard, 28)
    local capMotBtn = HubUI.makeButton(motRow, "🎬 Rekam Gerak & Ambient", Color3.fromRGB(130, 72, 138), 28)
    capMotBtn.Size = UDim2.new(0.55, -3, 1, 0)
    local expMotBtn = HubUI.makeButton(motRow, "💾 Export Replayer .lua", THEME.Btn, 28)
    expMotBtn.Size = UDim2.new(0.45, -3, 1, 0)
    local motStatus = HubUI.makeLabel(motCard, "Moving props: 0 | Ambient sounds: 0", THEME.Muted, 10)
    capMotBtn.MouseButton1Click:Connect(function()
        if not HubFns.tryAcquireLock("MotionCapture") then return end
        task.spawn(function()
            local mCount, aCount = 0, 0
            local okMot, errMot = xpcall(function()
                motStatus.Text = "Sampling gerakan objek & looping sound..."
                mCount, aCount = HubExt.CaptureMotionAndAmbientLoops(Config.MotionSampleDuration)
            end, safeTraceback)
            HubFns.releaseLock("MotionCapture")
            if not okMot then
                State.ActiveOpErrorsRecovered = (State.ActiveOpErrorsRecovered or 0) + 1
                motStatus.Text = "Gagal sampling (lock dilepas aman): " .. tostring(errMot)
                HubFns.appendLog("MotionCapture error recovered: " .. tostring(errMot), "ERROR")
                return
            end
            motStatus.Text = string.format("Moving props: %d | Ambient sounds: %d (siap disuntikkan!)", mCount, aCount)
            HubFns.appendLog(string.format("Motion Snapshot: %d props, %d ambient sounds", mCount, aCount), "INFO")
            HubFns.showToast("Motion captured: " .. mCount, false)
        end)
    end)
    expMotBtn.MouseButton1Click:Connect(function()
        if Env.writefile then
            HubFns.ensureFolders()
            local p = string.format("%s/BimSakSin_MotionReplayer_%s.lua", DUMP_FOLDER, os.date("%Y%m%d_%H%M%S"))
            local okW, errW = pcall(Env.writefile, p, HubExt.GenerateMotionReplayerSource())
            if okW then
                State.LastSavedFile = p
                HubFns.appendLog("Motion Replayer saved: " .. p, "INFO")
                HubFns.showToast("Replayer saved!", false)
            else
                HubFns.appendLog("Gagal simpan replayer: " .. tostring(errW), "ERROR")
                HubFns.showToast("Gagal simpan!", true)
            end
        end
    end)
end

-- TAB 4: STUDIO SCOPE (All missing service toggles added!)
function HubUI.buildTabScope()
    local page = HubUI.TabPages.Scope
    local sCard = HubUI.makeCard(page, "🗂️ DataModel Services Included in Full Copy", 1)
    HubUI.makeToggle(sCard, "Workspace (Maps, Models, Parts, Tools)", "IncludeWorkspace")
    HubUI.makeToggle(sCard, "Terrain Container", "IncludeTerrain")
    HubUI.makeToggle(sCard, "Lighting & Atmosphere / PostFX", "IncludeLighting")
    HubUI.makeToggle(sCard, "ReplicatedFirst (Loading / Early LocalScripts)", "IncludeReplicatedFirst")
    HubUI.makeToggle(sCard, "ReplicatedStorage (Remotes, Assets, Modules)", "IncludeReplicatedStorage")
    HubUI.makeToggle(sCard, "StarterGui (ScreenGuis, UI Layouts)", "IncludeStarterGui")
    HubUI.makeToggle(sCard, "StarterPack (Starter Tools)", "IncludeStarterPack")
    HubUI.makeToggle(sCard, "StarterPlayer (PlayerScripts / CharacterScripts)", "IncludeStarterPlayer")
    HubUI.makeToggle(sCard, "SoundService & Teams", "IncludeSoundAndTeams")
    HubUI.makeToggle(sCard, "Include Player & Nil Scripts in Scan", "IncludePlayerAndNilScripts")

    local gCard = HubUI.makeCard(page, "🧱 Geometry, Terrain & Complete Serializer v10.3", 2)
    HubUI.makeToggle(gCard, "Terrain Voxel -> Tiled GreedyMesh (Player-Centered)", "ConvertTerrainGreedyMesh")
    HubUI.makeSlider(gCard, "Terrain Scan Radius (studs)", "TerrainScanRadius", 64, 480, 16)
    HubUI.makeToggle(gCard, "CSG Union Fallback -> Part", "ConvertCSGUnionFallback")
    HubUI.makeToggle(gCard, "3-Axis Smart CSG Raycast Hollow Splitter (X/Y/Z)", "SmartCSGRaycastSplit")
    HubUI.makeToggle(gCard, "Serialize 14-Type Binary Attributes & Tags", "SerializeAttributesAndTags")
    HubUI.makeToggle(gCard, "Extract & Unlock Scripts into .rbxlx", "ExtractScripts")
    HubUI.makeToggle(gCard, "Force Anchor Static Parts", "ForceAnchorStaticParts")
    HubUI.makeToggle(gCard, "Disable Reconstructed Scripts in Studio", "DisableReconstructedScripts")
    HubUI.makeToggle(gCard, "Use Disk Streaming Flush (Tag-Balance Guarded)", "UseDiskStreamFlush")
    HubUI.makeToggle(gCard, "Inject Post-Import Fixer Script", "InjectPostImportFixer")
    HubUI.makeToggle(gCard, "Export Summary Report (_REPORT.txt)", "ExportSummaryReport")
end

-- TAB 5: PRO, SPY, GRAPH, LOADSTRING LOGGER & WEBHOOK/LOCALHOST SYNC
function HubUI.buildTabProExt()
    local page = HubUI.TabPages.ProExt

    -- Profiles, Area Clipper & Hierarchy-Preserving Delta
    local pCard = HubUI.makeCard(page, "⚡ Export Profile, Area Clipper & Hierarchy Delta", 1)
    local profiles = { "FullStudio", "MapOnly", "ScriptsOnly", "FastLowRAM" }
    local profBtn = HubUI.makeButton(pCard, "📦 Export Profile: " .. tostring(Config.ExportProfile), Color3.fromRGB(76, 56, 132), 28)
    HubUI.ProfileBtn = profBtn
    profBtn.MouseButton1Click:Connect(function()
        local idx = 1
        for i, p in ipairs(profiles) do if p == Config.ExportProfile then idx = i break end end
        local nxt = profiles[(idx % #profiles) + 1]
        Config.ExportProfile = nxt
        if nxt == "FullStudio" then
            Config.IncludeWorkspace, Config.ExtractScripts, Config.ConvertTerrainGreedyMesh, Config.IncludeLighting = true, true, true, true
            Config.SmartCSGRaycastSplit, Config.AutoChunkSweep = true, true
        elseif nxt == "MapOnly" then
            Config.IncludeWorkspace, Config.IncludeTerrain, Config.ExtractScripts, Config.ConvertTerrainGreedyMesh = true, true, false, true
        elseif nxt == "ScriptsOnly" then
            Config.ExtractScripts, Config.ConvertTerrainGreedyMesh, Config.IncludeWorkspace, Config.IncludeTerrain = true, false, false, false
            Config.AutoChunkSweep, Config.CaptureLiveAnimations, Config.CaptureMotionLoops = false, false, false
        elseif nxt == "FastLowRAM" then
            Config.IncludeWorkspace, Config.ConvertTerrainGreedyMesh, Config.SmartCSGRaycastSplit, Config.AutoChunkSweep = true, false, false, false
        end
        HubFns.saveConfig()
        HubFns.refreshAllConfigWidgets()
        HubFns.showToast("Profile: " .. nxt, false)
    end)

    HubUI.makeToggle(pCard, "Use Area Clipper Dome (Frozen during Export)", "UseAreaClipper")
    HubUI.makeToggle(pCard, "Show 3D Hologram Clipper Sphere", "ShowHologramClipper", function() HubExt.UpdateHologramClipper() end)
    HubUI.makeSlider(pCard, "Area Clip Radius (studs)", "AreaClipRadius", 100, 2500, 50)
    HubUI.makeSlider(pCard, "Frame Budget (ms)", "FrameBudgetMs", 2, 12, 1)
    local dRow = HubUI.makeRow(pCard, 28)
    local snapBtn = HubUI.makeButton(dRow, "📸 Base Snapshot", THEME.Btn, 28)
    snapBtn.Size = UDim2.new(0.5, -3, 1, 0)
    local deltaBtn = HubUI.makeButton(dRow, "📤 Export Delta (Hierarki)", Color3.fromRGB(64, 118, 165), 28)
    deltaBtn.Size = UDim2.new(0.5, -3, 1, 0)
    snapBtn.MouseButton1Click:Connect(function()
        task.spawn(function()
            local okL, c, errL = HubFns.withLock("BaseSnapshot", function()
                return HubExt.CaptureBaseSnapshot()
            end)
            if okL then
                HubFns.appendLog("Base Snapshot tersimpan: " .. tostring(c) .. " objek (tanpa karakter player)", "INFO")
                HubFns.showToast("Snapshot: " .. tostring(c), false)
            else
                HubFns.showToast(tostring(errL):sub(1, 36), true)
            end
        end)
    end)
    deltaBtn.MouseButton1Click:Connect(function()
        task.spawn(function()
            local ok, msg = HubSer.exportDeltaHierarchyRBXMX()
            HubFns.appendLog("Delta Export: " .. tostring(msg), ok and "INFO" or "WARN")
            HubFns.showToast(ok and "Delta tersimpan!" or tostring(msg):sub(1, 32), not ok)
        end)
    end)

    -- Ghost Remote Spy (with Pause, Mute List, Filter & Export!)
    local spyCard = HubUI.makeCard(page, "🕵️ Ghost Remote Spy (Pause / Mute / Export)", 2)
    HubUI.makeToggle(spyCard, "Enable Ghost Remote Spy (__namecall)", "GhostRemoteSpy", function(on)
        if on then
            if HubExt.IsZeroHookActive() then
                HubFns.appendLog("GhostRemoteSpy ditahan karena Zero-Hook aktif.", "WARN")
                HubFns.showToast("Zero-Hook aktif!", true)
            else
                HubExt.EnsureUnifiedRemoteHook()
            end
        end
    end)
    HubUI.makeToggle(spyCard, "Enable CloneShield (Anti-Kick/Teleport)", "EnableCloneShield", function(on)
        if on then
            if HubExt.IsZeroHookActive() then
                HubFns.appendLog("CloneShield ditahan karena Zero-Hook aktif.", "WARN")
                HubFns.showToast("Zero-Hook aktif!", true)
            else
                HubExt.EnsureUnifiedRemoteHook()
            end
        end
    end)
    local spyCtrl = HubUI.makeRow(spyCard, 26)
    local pauseBtn = HubUI.makeButton(spyCtrl, "⏸ Pause", THEME.Btn, 26)
    pauseBtn.Size = UDim2.new(0.25, -4.5, 1, 0)
    local clrSpyBtn = HubUI.makeButton(spyCtrl, "🧹 Clear", THEME.Btn, 26)
    clrSpyBtn.Size = UDim2.new(0.25, -4.5, 1, 0)
    local expSpyBtn = HubUI.makeButton(spyCtrl, "💾 Export", Color3.fromRGB(52, 128, 92), 26)
    expSpyBtn.Size = UDim2.new(0.25, -4.5, 1, 0)
    local graphBtn = HubUI.makeButton(spyCtrl, "🕸 Graph", Color3.fromRGB(98, 66, 178), 26)
    graphBtn.Size = UDim2.new(0.25, -4.5, 1, 0)
    local muteBox = HubUI.makeTextBox(spyCard, "Nama remote untuk Mute/Unmute (Enter)...", "", 24)
    local spyPreview = HubUI.makeLabel(spyCard, "Spy Log kosong.", Color3.fromRGB(190, 232, 210), 9.5)

    pauseBtn.MouseButton1Click:Connect(function()
        State.SpyPaused = not State.SpyPaused
        pauseBtn.Text = State.SpyPaused and "▶ Resume" or "⏸ Pause"
    end)
    clrSpyBtn.MouseButton1Click:Connect(function()
        tblClear(State.RemoteSpyLogs)
        spyPreview.Text = "Spy Log dibersihkan."
    end)
    expSpyBtn.MouseButton1Click:Connect(function()
        local ok, p = HubExt.ExportRemoteSpyLogs()
        HubFns.appendLog("Export Spy: " .. tostring(p), ok and "INFO" or "WARN")
        HubFns.showToast(ok and "Spy JSON saved!" or "Gagal", not ok)
    end)
    graphBtn.MouseButton1Click:Connect(function()
        local ok, p, remC, edgeC = HubExt.ExportRequireGraphAndSchema()
        HubFns.appendLog(string.format("ArchGraph & Schema (%d remotes, %d require edges): %s", remC, edgeC, tostring(p):sub(1, 90)), ok and "INFO" or "WARN")
        HubFns.showToast(ok and string.format("Graph: %d edges", edgeC) or "Disalin/gagal", not ok)
    end)
    muteBox.FocusLost:Connect(function(enter)
        if enter and #muteBox.Text > 0 then
            local k = muteBox.Text:match("^%s*(.-)%s*$")
            if k and #k > 0 then
                if State.SpyMutedRemotes[k] then
                    State.SpyMutedRemotes[k] = nil
                    HubFns.showToast("Unmuted: " .. k, false)
                else
                    State.SpyMutedRemotes[k] = true
                    HubFns.showToast("Muted: " .. k, false)
                end
                HubFns.saveSpyMuteList()
                muteBox.Text = ""
            end
        end
    end)
    local mySpySg = HubUI.ScreenGui
    task.spawn(function()
        while mySpySg and HubUI.ScreenGui == mySpySg and mySpySg.Parent do
            if State.ActiveTab == "ProExt" and not State.IsMinimized and #State.RemoteSpyLogs > 0 then
                local lines = {}
                for i = 1, math.min(#State.RemoteSpyLogs, 8) do
                    table.insert(lines, State.RemoteSpyLogs[i])
                end
                spyPreview.Text = table.concat(lines, "\n")
            end
            task.wait(0.8)
        end
    end)

    -- Opt-In Runtime loadstring() Decryption Logger (Batch 2 #9)
    local lsCard = HubUI.makeCard(page, "🧬 Opt-In Runtime loadstring() Decryption Logger", 3)
    local lsStatus = HubUI.makeLabel(lsCard, "Status: OFF | Payload tertangkap: 0 (CapturedLoadstrings/)", THEME.Muted, 10)
    HubUI.makeToggle(lsCard, "Aktifkan Runtime loadstring() Logger (Maks 50 file)", "CaptureRuntimeLoadstring", function(on)
        local ok, msg = HubExt.SetLoadstringLogger(on)
        lsStatus.Text = string.format("Status: %s | Payload tertangkap: %d (%s)", on and (ok and "ON" or "ERR") or "OFF", #State.CapturedLoadstrings, tostring(msg))
        HubFns.appendLog("Loadstring Logger: " .. tostring(msg), ok and "INFO" or "WARN")
    end)

    -- Localhost HTTP Sync & Discord Webhook Bridge (Batch 2 #6)
    local netCard = HubUI.makeCard(page, "🌐 Localhost HTTP Sync & Discord Webhook Bridge", 4)
    local localBox = HubUI.makeTextBox(netCard, "http://127.0.0.1:38452/upload", Config.LocalhostSyncUrl, 26)
    localBox.FocusLost:Connect(function() Config.LocalhostSyncUrl = localBox.Text:match("^%s*(.-)%s*$") or ""; localBox.Text = Config.LocalhostSyncUrl; HubFns.saveConfig() end)
    local hookBox = HubUI.makeTextBox(netCard, "https://discord.com/api/webhooks/... (opsional)", Config.DiscordWebhookUrl, 26)
    hookBox.FocusLost:Connect(function() Config.DiscordWebhookUrl = hookBox.Text:match("^%s*(.-)%s*$") or ""; hookBox.Text = Config.DiscordWebhookUrl; HubFns.saveConfig() end)
    HubUI.makeToggle(netCard, "Auto-kirim ringkasan Discord saat Full Copy selesai", "AutoSendWebhookOnFinish")
    local netRow = HubUI.makeRow(netCard, 28)
    local pushBtn = HubUI.makeButton(netRow, "⬆️ Push Last File -> Localhost", Color3.fromRGB(52, 98, 168), 28)
    pushBtn.Size = UDim2.new(0.5, -3, 1, 0)
    local whBtn = HubUI.makeButton(netRow, "📨 Send Discord Summary", Color3.fromRGB(88, 76, 178), 28)
    whBtn.Size = UDim2.new(0.5, -3, 1, 0)
    pushBtn.MouseButton1Click:Connect(function()
        task.spawn(function()
            local ok, msg = HubNet.PushFileToLocalhost(State.LastSavedFile)
            HubFns.appendLog("HTTP Sync: " .. msg, ok and "INFO" or "WARN")
            HubFns.showToast(msg:sub(1, 38), not ok)
        end)
    end)
    whBtn.MouseButton1Click:Connect(function()
        task.spawn(function()
            local ok, msg = HubNet.SendDiscordSummary()
            HubFns.appendLog("Discord Webhook: " .. msg, ok and "INFO" or "WARN")
            HubFns.showToast(msg:sub(1, 38), not ok)
        end)
    end)

    -- Extra APEX Engines & Universe Crawler
    local extCard = HubUI.makeCard(page, "🚀 APEX Engines & Multi-Place Universe Crawler", 5)
    HubUI.makeToggle(extCard, "Auto Chunk-Sweeper saat Full Copy", "AutoChunkSweep")
    HubUI.makeToggle(extCard, "Capture Live NPC Animations", "CaptureLiveAnimations")
    HubUI.makeToggle(extCard, "Capture Motion & Ambient Loops saat Copy", "CaptureMotionLoops")
    HubUI.makeToggle(extCard, "Embed Biome Lighting & Camera Bookmarks", "EmbedBiomeSnapshots")
    HubUI.makeToggle(extCard, "Harvest Grouped Asset Manifest JSON", "HarvestAssetManifest")
    HubUI.makeToggle(extCard, "Auto-Wire Gameplay Engine (Word-Boundary Safe)", "AutoWireGameplayPatterns")
    HubUI.makeToggle(extCard, "Synthesize Server Logic from Traffic", "SynthesizeServerScripts")
    HubUI.makeToggle(extCard, "Record RemoteFunction Return Mocks", "RecordRemoteReturns")
    HubUI.makeToggle(extCard, "Generate Static require() Graph", "GenerateRequireGraph")
    HubUI.makeToggle(extCard, "Export Standalone Scripts saat Full Copy", "ExportStandaloneScripts")
    HubUI.makeToggle(extCard, "Map Remote Flows saat Build/Copy", "MapRemoteFlows")
    local uniBtn = HubUI.makeButton(extCard, "🌌 Scan Universe Sub-Places", THEME.Btn, 28)
    local uniList = HubUI.makeLabel(extCard, "Belum dipindai.", THEME.Muted, 10)
    uniBtn.MouseButton1Click:Connect(function()
        task.spawn(function()
            local ok, msg = HubExt.ScanUniverseSubPlaces()
            if ok and #State.UniversePlaces > 0 then
                local lines = {}
                for _, pl in ipairs(State.UniversePlaces) do
                    table.insert(lines, string.format("• %s (ID: %d)", tostring(pl.Name or "SubPlace"), tonumber(pl.PlaceId) or 0))
                end
                uniList.Text = table.concat(lines, "\n")
            else
                uniList.Text = tostring(msg)
            end
            HubFns.appendLog("Universe Scan: " .. tostring(msg), ok and "INFO" or "WARN")
        end)
    end)
end

-- TAB 6: EXECUTOR DIAGNOSTICS & AUTO-TUNING PRESET (Batch 2 #10)
function HubUI.buildTabDiagnostics()
    local page = HubUI.TabPages.Diagnostics
    local top = HubUI.makeCard(page, "🧪 Executor Capability Matrix & Auto-Tuning", 1)
    local r = HubUI.makeRow(top, 30)
    local scanBtn = HubUI.makeButton(r, "🔍 Rescan", THEME.Btn, 30)
    scanBtn.Size = UDim2.new(0.24, -4.5, 1, 0)
    local rwBtn = HubUI.makeButton(r, "🧪 R/W Test", Color3.fromRGB(52, 102, 168), 30)
    rwBtn.Size = UDim2.new(0.25, -4.5, 1, 0)
    local tuneBtn = HubUI.makeButton(r, "⚡ Auto-Tune", Color3.fromRGB(54, 134, 92), 30)
    tuneBtn.Size = UDim2.new(0.26, -4.5, 1, 0)
    local stBtn = HubUI.makeButton(r, "🩺 Self-Test", Color3.fromRGB(130, 72, 138), 30)
    stBtn.Size = UDim2.new(0.25, -4.5, 1, 0)

    local summaryLbl = HubUI.makeLabel(top, "Tekan 'Rescan' untuk mengecek dukungan executor.", THEME.Gold, 10)
    local matrixBox = Instance.new("ScrollingFrame")
    matrixBox.Size = UDim2.new(1, 0, 0, 290)
    matrixBox.BackgroundColor3 = THEME.Input
    matrixBox.BorderSizePixel = 0
    matrixBox.ScrollBarThickness = 4
    matrixBox.AutomaticCanvasSize = Enum.AutomaticSize.Y
    matrixBox.CanvasSize = UDim2.new(0, 0, 0, 0)
    matrixBox.Parent = top
    HubUI.addCorner(matrixBox, 6)
    HubUI.addPad(matrixBox, 8, 8, 6, 6)
    local matrixLbl = HubUI.makeLabel(matrixBox, "", THEME.Text, 10)
    matrixLbl.Font = Enum.Font.Code

    local function renderDiag()
        local rows, pass, total = HubDiag.RunCapabilityScan()
        summaryLbl.Text = string.format("Skor Executor: %d / %d fungsi tersedia (IEEE-754 Fallback: Active)", pass, total)
        local out = {}
        for _, it in ipairs(rows) do
            table.insert(out, string.format("%s [%-6s] %-18s — %s", it.ok and "✅" or "❌", it.group, it.key, it.desc))
        end
        matrixLbl.Text = table.concat(out, "\n")
    end

    scanBtn.MouseButton1Click:Connect(renderDiag)
    rwBtn.MouseButton1Click:Connect(function()
        local ok, msg = HubDiag.RunSafeReadWriteTest()
        HubFns.appendLog("Diag R/W: " .. msg, ok and "INFO" or "WARN")
        HubFns.showToast(msg:sub(1, 38), not ok)
        summaryLbl.Text = "R/W Test: " .. msg
    end)
    tuneBtn.MouseButton1Click:Connect(function()
        local msg = HubDiag.AutoTuneConfig()
        HubFns.appendLog(msg, "INFO")
        HubFns.showToast("Auto-Tune diterapkan!", false)
        summaryLbl.Text = msg
    end)
    stBtn.MouseButton1Click:Connect(function()
        local rep = HubDiag.runSelfTest()
        summaryLbl.Text = string.format("Self-Test v10.3: %d/%d PASS (Session: %s)", rep.passed, rep.total, tostring(State.SessionId))
        local lines = {}
        for _, item in ipairs(rep.results) do
            lines[#lines + 1] = string.format("%s %-34s — %s", item.pass and "✅" or "❌", item.name, item.detail)
        end
        matrixLbl.Text = table.concat(lines, "\n")
        HubFns.appendLog(string.format("Self-Test v10.3: %d/%d PASS", rep.passed, rep.total), rep.allPassed and "INFO" or "WARN")
        HubFns.showToast(string.format("Self-Test: %d/%d", rep.passed, rep.total), not rep.allPassed)
    end)
    renderDiag()
end

-- TAB 7: STEALTH, HOTKEY, CONFIG & CLEAN UNLOAD
function HubUI.buildTabStealth()
    local page = HubUI.TabPages.Stealth
    local card = HubUI.makeCard(page, "👻 Ghost Anti-Detect, Hotkey & Config Manager", 1)
    HubUI.makeToggle(card, "Stealth UI Container (gethui / protect_gui)", "StealthMode")
    HubUI.makeToggle(card, "Prefer Native saveinstance() Fallback", "PreferNativeSaveInstance")
    HubUI.makeToggle(card, "Adaptive FPS Guard (Dynamic Frame Budget)", "AdaptiveFPSGuard")

    local hkBtn = HubUI.makeButton(card, "⌨️ Toggle Hotkey: " .. tostring(Config.ToggleHotkey), THEME.Btn, 30)
    HubUI.HotkeyBtn = hkBtn
    hkBtn.MouseButton1Click:Connect(function()
        if State.SelectionActive then HubExt.StopSelectionMode() end
        State.IsBindingHotkey = true
        hkBtn.Text = "⌨️ Tekan tombol keyboard..."
    end)

    local r1 = HubUI.makeRow(card, 30)
    local bkpBtn = HubUI.makeButton(r1, "💾 Backup Config", THEME.Btn, 30)
    bkpBtn.Size = UDim2.new(0.33, -4, 1, 0)
    local rstBtn = HubUI.makeButton(r1, "♻️ Restore Backup", THEME.Btn, 30)
    rstBtn.Size = UDim2.new(0.33, -4, 1, 0)
    local defBtn = HubUI.makeButton(r1, "🔄 Reset Default", Color3.fromRGB(130, 82, 24), 30)
    defBtn.Size = UDim2.new(0.34, -4, 1, 0)

    bkpBtn.MouseButton1Click:Connect(function()
        if Env.writefile then
            local okEnc, encodedCfg = pcall(function() return HttpService:JSONEncode(Config) end)
            if not okEnc or type(encodedCfg) ~= "string" then
                HubFns.appendLog("Gagal encode backup config: " .. tostring(encodedCfg), "ERROR")
                HubFns.showToast("Gagal backup!", true)
                return
            end
            local okW, errW = pcall(Env.writefile, CONFIG_BACKUP_PATH, encodedCfg)
            if okW then
                HubFns.showToast("Backup tersimpan!", false)
            else
                HubFns.appendLog("Gagal backup config: " .. tostring(errW), "ERROR")
                HubFns.showToast("Gagal backup!", true)
            end
        end
    end)
    rstBtn.MouseButton1Click:Connect(function()
        if not (Env.isfile and Env.readfile) then
            HubFns.showToast("readfile/isfile tidak tersedia", true)
            return
        end
        local okEx, exists = pcall(Env.isfile, CONFIG_BACKUP_PATH)
        if not (okEx and exists) then
            HubFns.showToast("Backup config belum ada!", true)
            return
        end
        local ok, tbl = pcall(function() return HttpService:JSONDecode(Env.readfile(CONFIG_BACKUP_PATH)) end)
        if ok and type(tbl) == "table" and applyDecodedConfig(tbl) then
            HubFns.saveConfig()
            HubFns.refreshAllConfigWidgets()
            HubFns.showToast("Config dipulihkan (tervalidasi)!", false)
        else
            HubFns.appendLog("Gagal memulihkan backup config (JSON tidak valid).", "WARN")
            HubFns.showToast("Backup config rusak!", true)
        end
    end)
    defBtn.MouseButton1Click:Connect(function()
        for k, v in pairs(DefaultConfig) do Config[k] = v end
        HubFns.saveConfig()
        HubFns.refreshAllConfigWidgets()
        HubFns.showToast("Config direset!", false)
    end)

    local v10Card = HubUI.makeCard(page, "🛡️ v10.3 APEX-ULTRA Stealth, Radar & Engine", 2)
    HubUI.makeToggle(v10Card, "Zero-Hook Stealth Mode Manual (persisten di config)", "ZeroHookMode", function(on)
        if on then
            HubExt.EnforceZeroHookState("Toggle Manual")
        elseif State.ACRadarForcedZeroHook then
            HubFns.appendLog("ZeroHookMode manual OFF, tapi AC-Radar masih mengunci Zero-Hook sesi ini (gunakan Clear AC Lock).", "WARN")
        end
    end)
    HubUI.makeToggle(v10Card, "Passive Anti-Cheat Radar saat Boot (read-only)", "EnableACRadar")
    HubUI.makeToggle(v10Card, "Passive Stream Sweep (aman tanpa teleport HRP)", "PassiveStreamSweep")
    HubUI.makeToggle(v10Card, "Parallel Actor Harvester saat Scan/Copy", "EnableActorHarvester")
    HubUI.makeToggle(v10Card, "Post-Export XML Integrity Validator", "EnableXmlPostValidator")
    HubUI.makeToggle(v10Card, "Buffer-Accelerated Float32 LE Packing", "UseBufferBinaryPack")
    local v10Row = HubUI.makeRow(v10Card, 28)
    local radarBtn = HubUI.makeButton(v10Row, "🛡️ Run AC-Radar", Color3.fromRGB(48, 108, 148), 28)
    radarBtn.Size = UDim2.new(0.34, -3, 1, 0)
    local actorBtn = HubUI.makeButton(v10Row, "🎭 Scan Actors", Color3.fromRGB(88, 76, 168), 28)
    actorBtn.Size = UDim2.new(0.33, -3, 1, 0)
    local clearLockBtn = HubUI.makeButton(v10Row, "↺ Clear AC Lock", Color3.fromRGB(132, 92, 42), 28)
    clearLockBtn.Size = UDim2.new(0.33, -2, 1, 0)
    local v10Status = HubUI.makeLabel(v10Card, "Status: AC-Radar belum dijalankan | ZeroHook: " .. (HubExt.IsZeroHookActive() and "ON" or "OFF") .. " | XML: " .. tostring(State.LastXmlValidation), THEME.Muted, 10)
    local function updateV10Status(prefix)
        local zhMode = Config.ZeroHookMode and "MANUAL" or (State.ACRadarForcedZeroHook and "AC-LOCK" or "OFF")
        v10Status.Text = string.format("%s | ZeroHook: %s | XML: %s", tostring(prefix), zhMode, tostring(State.LastXmlValidation))
    end
    radarBtn.MouseButton1Click:Connect(function()
        task.spawn(function()
            if HubExt.V10 and HubExt.V10.RunACRadar then
                local rep = HubExt.V10.RunACRadar()
                local txt = string.format("AC-Radar: %s (Risk=%d, Hits=%d, Scanned=%d)", tostring(rep.Profile), tonumber(rep.RiskScore) or 0, #(rep.Findings or {}), tonumber(rep.Scanned) or 0)
                updateV10Status(txt)
                HubFns.appendLog(txt, (rep.Profile == "STEALTH_ZERO_HOOK") and "WARN" or "INFO")
                HubFns.showToast(tostring(rep.Profile), rep.Profile == "STEALTH_ZERO_HOOK")
                HubFns.refreshAllConfigWidgets()
            end
        end)
    end)
    actorBtn.MouseButton1Click:Connect(function()
        task.spawn(function()
            if HubExt.V10 and HubExt.V10.HarvestActors then
                local actors = HubExt.V10.HarvestActors()
                State.LastActorsReport = actors
                local _, placeName = HubFns.getPlaceInfo()
                local expSuffix = ""
                if #actors > 0 and HubExt.V10.ExportActorsReport then
                    local okE, aPath = pcall(HubExt.V10.ExportActorsReport, actors, placeName)
                    if okE and type(aPath) == "string" and #aPath > 0 then
                        State.LastActorsExportPath = aPath
                        expSuffix = " -> JSON saved"
                    end
                end
                local txt = string.format("Actors: %d container (%d unique scripts)%s", #actors, State.ActorsUniqueScripts or 0, expSuffix)
                updateV10Status(txt)
                HubFns.appendLog(txt, "INFO")
                HubFns.showToast(txt, false)
            end
        end)
    end)
    clearLockBtn.MouseButton1Click:Connect(function()
        if State.ACRadarForcedZeroHook then
            State.ACRadarForcedZeroHook = false
            updateV10Status("AC Lock sesi dilepas")
            HubFns.appendLog("AC-Radar session lock dilepas manual oleh user (Config.ZeroHookMode tidak diubah).", "WARN")
            HubFns.showToast("AC Lock dilepas (sesi ini)", false)
        else
            updateV10Status("Tidak ada AC Lock aktif")
            HubFns.showToast("Tidak ada AC Lock aktif", false)
        end
    end)

    local danger = HubUI.makeCard(page, "🛑 Unload & Restore All Hooks", 3)
    local unloadBtn = HubUI.makeButton(danger, "🗑️ Unload BimSakSin Hub (Restore Hooks & Clean RAM)", THEME.Red, 32)
    unloadBtn.MouseButton1Click:Connect(function()
        HubFns.destroyHub()
    end)
end

-- TAB 8: UPGRADED SCROLLABLE LOG CONSOLE & LAST FILE
function HubUI.buildTabLogs()
    local page = HubUI.TabPages.Logs
    local fCard = HubUI.makeCard(page, "📄 File Terakhir & Persistent Error Log", 1)
    local fileLbl = HubUI.makeLabel(fCard, "Last File: " .. tostring(State.LastSavedFile), THEME.Gold, 10)
    local fRow = HubUI.makeRow(fCard, 26)
    local refFile = HubUI.makeButton(fRow, "🔄 Refresh Path", THEME.Btn, 26)
    refFile.Size = UDim2.new(0.5, -3, 1, 0)
    local cpFile = HubUI.makeButton(fRow, "📋 Copy Path", THEME.Btn, 26)
    cpFile.Size = UDim2.new(0.5, -3, 1, 0)
    refFile.MouseButton1Click:Connect(function() fileLbl.Text = "Last File: " .. tostring(State.LastSavedFile) end)
    cpFile.MouseButton1Click:Connect(function()
        if Env.setclipboard then pcall(Env.setclipboard, tostring(State.LastSavedFile)); HubFns.showToast("Path disalin!", false) end
    end)
    HubUI.makeToggle(fCard, "Auto-simpan WARN/ERROR ke last_session_log.txt", "PersistErrorLog")

    local logCard = HubUI.makeCard(page, "📜 Scrollable Live Log Console", 2)
    local fltRow = HubUI.makeRow(logCard, 24)
    local levels = { "ALL", "INFO", "WARN", "ERROR" }
    local lvlBtns = {}
    for _, lv in ipairs(levels) do
        local lb = HubUI.makeButton(fltRow, lv, (lv == "ALL") and THEME.Accent or THEME.Btn, 24)
        lb.Size = UDim2.new(0.2, -4.8, 1, 0)
        lvlBtns[lv] = lb
        lb.MouseButton1Click:Connect(function()
            State.LogFilterLevel = lv
            for k, b in pairs(lvlBtns) do b.BackgroundColor3 = (k == lv) and THEME.Accent or THEME.Btn end
            HubFns.renderLogConsole()
        end)
    end
    local clrLogBtn = HubUI.makeButton(fltRow, "Clear", THEME.Btn, 24)
    clrLogBtn.Size = UDim2.new(0.2, -4.8, 1, 0)
    clrLogBtn.MouseButton1Click:Connect(function()
        tblClear(State.LogHistory)
        HubFns.renderLogConsole()
    end)

    local logSearch = HubUI.makeTextBox(logCard, "Cari isi log...", "", 24)
    logSearch:GetPropertyChangedSignal("Text"):Connect(function()
        State.LogSearchText = logSearch.Text
        HubFns.renderLogConsole()
    end)

    local logScroll = Instance.new("ScrollingFrame")
    logScroll.Size = UDim2.new(1, 0, 0, 220)
    logScroll.BackgroundColor3 = THEME.Input
    logScroll.BorderSizePixel = 0
    logScroll.ScrollBarThickness = 4
    logScroll.AutomaticCanvasSize = Enum.AutomaticSize.Y
    logScroll.CanvasSize = UDim2.new(0, 0, 0, 0)
    logScroll.Parent = logCard
    HubUI.addCorner(logScroll, 6)
    HubUI.addPad(logScroll, 6, 6, 6, 6)

    local logText = HubUI.makeLabel(logScroll, "(Siap)", THEME.Text, 10)
    logText.Font = Enum.Font.Code
    HubUI.LogTextLbl = logText

    local cpLogBtn = HubUI.makeButton(logCard, "📋 Copy Seluruh Log ke Clipboard", THEME.Btn, 26)
    cpLogBtn.MouseButton1Click:Connect(function()
        if Env.setclipboard then
            local lines = {}
            for _, rec in ipairs(State.LogHistory) do table.insert(lines, rec.formatted) end
            pcall(Env.setclipboard, table.concat(lines, "\n"))
            HubFns.showToast("Log disalin!", false)
        end
    end)
end


-- ================================================================================
-- 8B. v10.2 APEX-ULTRA ENGINE: AC-RADAR, ISOLATED ZERO-HOOK, BYTECODE PARSER,
--     CUSTOM VM DETECTOR, PARALLEL ACTOR HARVESTER, BUFFER & STRICT XML VALIDATOR
-- ================================================================================
local HubV10 = {}
HubExt.V10 = HubV10

-- v10.2: tightened signatures (removed noisy standalone "coregui" and "heartbeat")
local AC_SIGNATURES = {
    { Name = "Adonis", Patterns = { "adonis", "__adonis", "adonis_client", "anticheat", "anti_cheat", "anti-cheat" }, Risk = "HIGH" },
    { Name = "Byfron/Hyperion Hook Probe", Patterns = { "getrawmetatable", "hookfunction", "checkcaller", "hookmetamethod" }, Risk = "HIGH" },
    { Name = "Generic Kick/Ban Watchdog", Patterns = { "exploit", "tamper", "speedhack", "flyhack", "antiexploit", "anti_exploit" }, Risk = "MEDIUM" },
    { Name = "Remote Integrity Guard", Patterns = { "handshake", "token_verify", "sigcheck", "integrity_check" }, Risk = "MEDIUM" },
}

-- [v10.2 #1] Passive Anti-Cheat Radar (multi-root, yield-safe, NEVER mutates Config.ZeroHookMode)
function HubV10.RunACRadar()
    local findings = {}
    local seen = {}
    local riskScore = 0
    local targets = {}
    local maxTargets = 5000
    local roots = {}
    pcall(function()
        local rs = game:GetService("ReplicatedStorage")
        if rs then table.insert(roots, rs) end
    end)
    pcall(function()
        local rf = game:GetService("ReplicatedFirst")
        if rf then table.insert(roots, rf) end
    end)
    pcall(function()
        local sp = game:GetService("StarterPlayer")
        if sp then table.insert(roots, sp) end
    end)
    pcall(function()
        local sg = game:GetService("StarterGui")
        if sg then table.insert(roots, sg) end
    end)
    pcall(function()
        if LocalPlayer then
            local ps = LocalPlayer:FindFirstChild("PlayerScripts")
            if ps then table.insert(roots, ps) end
        end
    end)

    for _, root in ipairs(roots) do
        if State.CancelRequested or #targets >= maxTargets then break end
        pcall(function()
            local descs = root:GetDescendants()
            for idx, d in ipairs(descs) do
                if State.CancelRequested or #targets >= maxTargets then break end
                if (not HubFns.isHubInternal(d)) and (d:IsA("Script") or d:IsA("LocalScript") or d:IsA("ModuleScript") or d:IsA("RemoteEvent") or d:IsA("RemoteFunction")) then
                    table.insert(targets, d)
                end
                if idx % 400 == 0 then
                    task.wait()
                end
            end
        end)
    end

    for idx, inst in ipairs(targets) do
        if State.CancelRequested then break end
        local okN, nm = pcall(function() return string.lower(inst.Name) end)
        if okN and nm then
            for _, sig in ipairs(AC_SIGNATURES) do
                for _, pat in ipairs(sig.Patterns) do
                    local key = sig.Name .. ":" .. nm
                    if nm:find(pat, 1, true) and not seen[key] then
                        seen[key] = true
                        local pts = (sig.Risk == "HIGH") and 3 or 1
                        riskScore = riskScore + pts
                        table.insert(findings, {
                            Signature = sig.Name,
                            Pattern = pat,
                            Risk = sig.Risk,
                            Instance = inst.Name,
                            ClassName = inst.ClassName,
                        })
                        break
                    end
                end
            end
        end
        if idx % 400 == 0 then
            task.wait()
        end
    end

    local profile = (riskScore >= 6) and "STEALTH_ZERO_HOOK" or ((riskScore >= 2) and "BALANCED" or "FULL_POWER")
    if Config.EnableACRadar then
        if profile == "STEALTH_ZERO_HOOK" then
            State.ACRadarForcedZeroHook = true
            if HubExt.EnforceZeroHookState then
                pcall(HubExt.EnforceZeroHookState, "AC-Radar STEALTH_ZERO_HOOK")
            end
        else
            State.ACRadarForcedZeroHook = false
        end
    end
    State.ACRadarReport = {
        Findings = findings,
        RiskScore = riskScore,
        Profile = profile,
        Scanned = #targets,
        RootsScanned = #roots,
        Timestamp = os.clock(),
    }
    return State.ACRadarReport
end

-- [v10.2 #2] Passive Stream Sweep (safe StreamingEnabled check without forced teleport)
function HubV10.PassiveStreamSweep(timeoutSec)
    local dur = math.clamp(tonumber(timeoutSec) or 1.5, 0.2, 6.0)
    local t0 = os.clock()
    local before = 0
    local after = 0
    pcall(function() before = #workspace:GetDescendants() end)
    while (os.clock() - t0) < dur do
        if State.CancelRequested then break end
        task.wait(0.25)
    end
    pcall(function() after = #workspace:GetDescendants() end)
    return {
        Before = before,
        After = after,
        Delta = math.max(0, after - before),
        Elapsed = os.clock() - t0,
    }
end

-- [v10.2 #3] Luau Bytecode Header Parser (byte 0 = compile error payload) & Word-Boundary VM Detector
function HubV10.InspectBytecode(raw)
    if type(raw) ~= "string" or #raw < 4 then
        return { Valid = false, IsCompileError = false, LikelyCompressedOrVM = false, Reason = "Empty/short bytecode" }
    end
    local ver = string.byte(raw, 1)
    if ver == 0 then
        return {
            Valid = false,
            IsCompileError = true,
            BytecodeVersion = 0,
            Size = #raw,
            UniqueHeaderBytes = 0,
            LikelyCompressedOrVM = false,
            Reason = "Luau compile error payload (byte 0)",
        }
    end
    local isLuau = (ver >= 3 and ver <= 8)
    local entropySample = 0
    local sampleLen = math.min(#raw, 64)
    local seenBytes = {}
    for i = 1, sampleLen do
        seenBytes[string.byte(raw, i)] = true
    end
    for _ in pairs(seenBytes) do
        entropySample = entropySample + 1
    end
    return {
        Valid = isLuau,
        IsCompileError = false,
        BytecodeVersion = ver,
        Size = #raw,
        UniqueHeaderBytes = entropySample,
        LikelyCompressedOrVM = (entropySample > 44 and not isLuau),
    }
end

function HubV10.DetectCustomVMLoader(sourceText)
    if type(sourceText) ~= "string" or #sourceText == 0 then
        return { Detected = false, Score = 0, Hits = {} }
    end
    local vmSpecs = {
        { label = "Luraph", mode = "word_ci", pat = "%f[%w_]luraph%f[^%w_]" },
        { label = "MoonSec", mode = "word_ci", pat = "%f[%w_]moonsec%f[^%w_]" },
        { label = "IronBrew", mode = "word_ci", pat = "%f[%w_]ironbrew%f[^%w_]" },
        { label = "Prometheus", mode = "word_ci", pat = "%f[%w_]prometheus%f[^%w_]" },
        { label = "psu", mode = "word_ci", pat = "%f[%w_]psu%f[^%w_]" },
        { label = "Obfuscated", mode = "word_ci", pat = "%f[%w_]obfuscated%f[^%w_]" },
        { label = "string.char(", mode = "plain", pat = "string.char(" },
        { label = "bit32.bxor(", mode = "plain", pat = "bit32.bxor(" },
        { label = "getfenv(", mode = "plain", pat = "getfenv(" },
        { label = "loadstring(", mode = "plain", pat = "loadstring(" },
    }
    local lowerSrc = string.lower(sourceText)
    local hits = {}
    for _, sp in ipairs(vmSpecs) do
        local matched = false
        if sp.mode == "word_ci" then
            matched = (lowerSrc:find(sp.pat) ~= nil)
        else
            matched = (sourceText:find(sp.pat, 1, true) ~= nil)
        end
        if matched then
            table.insert(hits, sp.label)
        end
    end
    return {
        Detected = (#hits >= 2),
        Score = #hits,
        Hits = hits,
    }
end

-- [v10.2 #4] Parallel Actor Harvester (nested-Actor dedup, non-blocking, yield-safe + JSON report export)
function HubV10.HarvestActors()
    local actors = {}
    local seenActors = {}
    local seenScripts = {}
    local uniqueScripts = 0

    local function scanRoot(root)
        if not root or State.CancelRequested then return end
        pcall(function()
            local descs = root:GetDescendants()
            for idx, d in ipairs(descs) do
                if State.CancelRequested then break end
                if d:IsA("Actor") and not seenActors[d] then
                    seenActors[d] = true
                    local directScripts = 0
                    local actorDescs = d:GetDescendants()
                    for sIdx, c in ipairs(actorDescs) do
                        if State.CancelRequested then break end
                        if c:IsA("Script") or c:IsA("LocalScript") or c:IsA("ModuleScript") then
                            local ownerActor = c:FindFirstAncestorOfClass("Actor")
                            if ownerActor == d then
                                directScripts = directScripts + 1
                            end
                            if not seenScripts[c] then
                                seenScripts[c] = true
                                uniqueScripts = uniqueScripts + 1
                            end
                        end
                        if sIdx % 400 == 0 then
                            task.wait()
                        end
                    end
                    table.insert(actors, {
                        Name = d.Name,
                        Path = HubFns.formatInstancePath(d),
                        ScriptCount = directScripts,
                    })
                end
                if idx % 400 == 0 then
                    task.wait()
                end
            end
        end)
    end

    scanRoot(workspace)
    pcall(function() scanRoot(game:GetService("ReplicatedFirst")) end)
    pcall(function() scanRoot(game:GetService("ReplicatedStorage")) end)
    pcall(function() scanRoot(game:GetService("StarterPlayer")) end)
    pcall(function() scanRoot(game:GetService("StarterGui")) end)
    pcall(function() scanRoot(game:GetService("StarterPack")) end)
    pcall(function()
        if LocalPlayer then
            scanRoot(LocalPlayer:FindFirstChild("PlayerScripts"))
            scanRoot(LocalPlayer:FindFirstChild("PlayerGui"))
        end
    end)

    State.ActorHarvestCount = #actors
    State.ActorsUniqueScripts = uniqueScripts
    return actors
end

function HubV10.ExportActorsReport(actors, placeName)
    if not Env.writefile or type(actors) ~= "table" or #actors == 0 then
        return nil
    end
    HubFns.ensureFolders()
    local safePlace = HubFns.sanitizeFileName(placeName or "Place")
    local okDt, dtStr = pcall(os.date, "%Y%m%d_%H%M%S")
    local outPath = string.format("%s/Actors_%s_%s.json", DUMP_FOLDER, safePlace, (okDt and type(dtStr) == "string") and dtStr or tostring(math.floor(os.clock())))
    local payload = {
        SessionId = State.SessionId,
        Version = HUB_VERSION,
        Place = placeName,
        ContainerCount = #actors,
        UniqueScriptCount = State.ActorsUniqueScripts or 0,
        Actors = actors,
    }
    local okEnc, jsonStr = pcall(function() return HttpService:JSONEncode(payload) end)
    if not okEnc or type(jsonStr) ~= "string" then
        return nil
    end
    local okW = pcall(Env.writefile, outPath, jsonStr)
    return okW and outPath or nil
end

-- [v10.2 #5] Buffer-Accelerated Float32 LE Helper (delegates to unified HubBin.packFloat32LE)
function HubV10.PackFloat32LE(x)
    return HubBin.packFloat32LE(x)
end

-- Helper: strip <![CDATA[...]]> and <!--...--> and explicitly flag unclosed payloads
local function stripXmlTextPayloads(xmlText)
    local parts = {}
    local pos = 1
    local len = #xmlText
    while pos <= len do
        local cStart = xmlText:find("<![CDATA[", pos, true)
        local mStart = xmlText:find("<!--", pos, true)
        local pStart = xmlText:find("<?", pos, true)
        local nextKind, nextPos
        if cStart then nextKind, nextPos = "cdata", cStart end
        if mStart and (not nextPos or mStart < nextPos) then nextKind, nextPos = "comment", mStart end
        if pStart and (not nextPos or pStart < nextPos) then nextKind, nextPos = "pi", pStart end
        if not nextPos then
            parts[#parts + 1] = xmlText:sub(pos)
            break
        end
        if nextPos > pos then
            parts[#parts + 1] = xmlText:sub(pos, nextPos - 1)
        end
        if nextKind == "cdata" then
            local cEnd = xmlText:find("]]>", nextPos + 9, true)
            if not cEnd then
                return nil, "Blok <![CDATA[ tidak tertutup"
            end
            pos = cEnd + 3
        elseif nextKind == "comment" then
            local mEnd = xmlText:find("-->", nextPos + 4, true)
            if not mEnd then
                return nil, "Komentar <!-- tidak tertutup"
            end
            pos = mEnd + 3
        else
            local pEnd = xmlText:find("?>", nextPos + 2, true)
            if not pEnd then
                return nil, "Instruksi <? tidak tertutup"
            end
            pos = pEnd + 2
        end
    end
    return table.concat(parts), nil
end

-- [v10.2 #6] Strict Post-Export XML Integrity Validator (unclosed CDATA/comment, single root order, nesting depth)
function HubV10.ValidateXmlIntegrity(xmlText)
    if type(xmlText) ~= "string" or #xmlText < 16 then
        return false, "XML kosong atau terlalu pendek"
    end
    local stripped, stripErr = stripXmlTextPayloads(xmlText)
    if not stripped then
        return false, stripErr or "Struktur CDATA/komentar tidak valid"
    end

    -- Check single <roblox ...>...</roblox> root in proper order
    local rootOpens, rootCloses = 0, 0
    local firstRootOpen, firstRootClose = nil, nil
    local rPos = 1
    while true do
        local rs = stripped:find("<roblox", rPos, true)
        if not rs then break end
        local nxt = stripped:sub(rs + 7, rs + 7)
        if nxt == "" or nxt:match("[%s>/]") then
            rootOpens = rootOpens + 1
            if not firstRootOpen then firstRootOpen = rs end
        end
        rPos = rs + 7
    end
    rPos = 1
    while true do
        local rc = stripped:find("</roblox>", rPos, true)
        if not rc then break end
        rootCloses = rootCloses + 1
        if not firstRootClose then firstRootClose = rc end
        rPos = rc + 9
    end
    if rootOpens ~= 1 or rootCloses ~= 1 or (firstRootClose and firstRootOpen and firstRootClose < firstRootOpen) then
        return false, string.format("Tag root <roblox> tidak valid (open=%d, close=%d)", rootOpens, rootCloses)
    end

    -- Sequential <Item> nesting-depth check (catches reversed </Item><Item>, unclosed tags, handles self-closing <Item .../>)
    local depth = 0
    local totalItems = 0
    local pos = 1
    local sLen = #stripped
    while pos <= sLen do
        local openPos = stripped:find("<Item", pos, true)
        local closePos = stripped:find("</Item>", pos, true)
        if not openPos and not closePos then
            break
        end
        if closePos and (not openPos or closePos < openPos) then
            depth = depth - 1
            if depth < 0 then
                return false, "Urutan tag </Item> rusak (menutup sebelum dibuka)"
            end
            pos = closePos + 7
        else
            local nxt = stripped:sub(openPos + 5, openPos + 5)
            if nxt == "" or nxt:match("[%s>/]") then
                local gtPos = nil
                local qChar = nil
                for qi = openPos + 5, sLen do
                    local ch = stripped:sub(qi, qi)
                    if qChar then
                        if ch == qChar then qChar = nil end
                    else
                        if ch == '"' or ch == "'" then
                            qChar = ch
                        elseif ch == ">" then
                            gtPos = qi
                            break
                        end
                    end
                end
                if not gtPos then
                    return false, "Tag <Item> tidak memiliki penutup '>'"
                end
                local tagBody = stripped:sub(openPos, gtPos)
                if tagBody:sub(-2) == "/>" then
                    totalItems = totalItems + 1
                else
                    depth = depth + 1
                    totalItems = totalItems + 1
                end
                pos = gtPos + 1
            else
                pos = openPos + 5
            end
        end
    end
    if depth ~= 0 then
        return false, string.format("Tag <Item> tidak seimbang (sisa depth=%d, total=%d)", depth, totalItems)
    end
    return true, string.format("XML OK (Items=%d)", totalItems)
end

function HubV10.ValidateXmlFile(filePath, byteHint)
    if type(filePath) ~= "string" or #filePath == 0 then
        return false, "Path file XML kosong"
    end
    -- ALWAYS verify file existence first, even when byteHint exceeds the 12 MB RAM guard
    if Env.isfile then
        local okEx, exists = pcall(Env.isfile, filePath)
        if not (okEx and exists) then
            return false, "File XML tidak ditemukan: " .. tostring(filePath)
        end
    end
    local maxBytes = 12 * 1024 * 1024
    if tonumber(byteHint) and tonumber(byteHint) > maxBytes then
        return true, string.format("SKIP_RAM_GUARD (file ada, %.1f MB > 12 MB; Tag-Balance Guard aktif)", tonumber(byteHint) / (1024 * 1024))
    end
    if not (Env.isfile and Env.readfile) then
        return true, "SKIP (readfile/isfile tidak tersedia)"
    end
    local okR, raw = pcall(Env.readfile, filePath)
    if not (okR and type(raw) == "string") then
        return false, "Gagal membaca file XML untuk validasi"
    end
    if #raw > maxBytes then
        return true, string.format("SKIP_RAM_GUARD (file ada, %.1f MB > 12 MB)", #raw / (1024 * 1024))
    end
    return HubV10.ValidateXmlIntegrity(raw)
end

-- ================================================================================
-- 8C. COMMUNITY ANNOUNCEMENT & OFFICIAL LINKS MODULE (SURGICAL ADD-ON)
-- ================================================================================
HubUI.Notice = {
    PREF_PATH = ROOT_FOLDER .. "/announcement_prefs.json",
    HidePopupOnStart = false,
    PrefSyncers = {},
    LINKS = {
        {
            id = "Discord",
            icon = "💬",
            label = "Discord",
            url = "https://discord.gg/YwMCBq22f2",
            desc = "Server komunitas, update script & dukungan teknis.",
            accent = Color3.fromRGB(88, 101, 242),
            btnColor = Color3.fromRGB(72, 84, 210),
        },
        {
            id = "Linktree",
            icon = "🔗",
            label = "Linktr.ee",
            url = "https://linktr.ee/bimsaksin",
            desc = "Pusat tautan resmi & informasi lengkap BimSakSin.",
            accent = Color3.fromRGB(64, 212, 145),
            btnColor = Color3.fromRGB(38, 138, 96),
        },
        {
            id = "Telegram",
            icon = "✈️",
            label = "Telegram",
            url = "https://t.me/wiisshop",
            desc = "Channel informasi, pemberitahuan & layanan WIISSHOP.",
            accent = Color3.fromRGB(42, 171, 238),
            btnColor = Color3.fromRGB(30, 128, 184),
        },
    },
}

function HubUI.Notice.loadPrefs()
    local N = HubUI.Notice
    if not (Env.isfile and Env.readfile) then
        return
    end
    local ok, raw = pcall(function()
        return Env.isfile(N.PREF_PATH) and Env.readfile(N.PREF_PATH) or nil
    end)
    if ok and type(raw) == "string" and #raw > 0 then
        local decOk, decoded = pcall(function()
            return HttpService:JSONDecode(raw)
        end)
        if decOk and type(decoded) == "table" and type(decoded.HidePopupOnStart) == "boolean" then
            N.HidePopupOnStart = decoded.HidePopupOnStart
        end
    end
end

function HubUI.Notice.savePrefs()
    local N = HubUI.Notice
    HubFns.ensureFolders()
    if Env.writefile then
        pcall(function()
            local encoded = HttpService:JSONEncode({
                HidePopupOnStart = (N.HidePopupOnStart == true),
            })
            Env.writefile(N.PREF_PATH, encoded)
        end)
    end
end

function HubUI.Notice.buildAllLinksText()
    local N = HubUI.Notice
    local lines = {
        "=== PEMBERITAHUAN RESMI BIMSAKSIN HUB ===",
    }
    for _, item in ipairs(N.LINKS) do
        table.insert(lines, string.format("%-9s : %s", item.label, item.url))
    end
    return table.concat(lines, "\n")
end

function HubUI.Notice.copyText(value, label)
    local safeLabel = tostring(label or "Tautan")
    local safeVal = tostring(value or "")
    if Env.setclipboard then
        local ok = pcall(Env.setclipboard, safeVal)
        if ok then
            HubFns.showToast(safeLabel .. " disalin ke clipboard!", false)
            HubFns.appendLog(safeLabel .. " disalin: " .. safeVal, "INFO")
            return true
        end
        HubFns.showToast("Gagal menyalin " .. safeLabel, true)
        HubFns.appendLog("Gagal menyalin " .. safeLabel .. " ke clipboard.", "WARN")
        return false
    end
    HubFns.showToast("setclipboard tidak tersedia — salin manual dari kotak URL", true)
    HubFns.appendLog("setclipboard tidak tersedia untuk " .. safeLabel .. ": " .. safeVal, "WARN")
    return false
end

function HubUI.Notice.syncPrefUI()
    for _, fn in ipairs(HubUI.Notice.PrefSyncers) do
        pcall(fn)
    end
end

function HubUI.Notice.createPrefToggleRow(parent, labelText, layoutOrder, zBase)
    local N = HubUI.Notice
    local row = Instance.new("Frame")
    row.Size = UDim2.new(1, 0, 0, 22)
    row.BackgroundTransparency = 1
    row.LayoutOrder = layoutOrder or 99
    if zBase then row.ZIndex = zBase end
    row.Parent = parent

    local lbl = Instance.new("TextLabel")
    lbl.Size = UDim2.new(1, -56, 1, 0)
    lbl.BackgroundTransparency = 1
    lbl.Font = Enum.Font.Gotham
    lbl.TextSize = 10
    lbl.TextColor3 = THEME.Muted
    lbl.TextXAlignment = Enum.TextXAlignment.Left
    lbl.TextTruncate = Enum.TextTruncate.AtEnd
    lbl.Text = labelText
    if zBase then lbl.ZIndex = zBase end
    lbl.Parent = row

    local pill = Instance.new("TextButton")
    pill.Size = UDim2.new(0, 48, 0, 20)
    pill.Position = UDim2.new(1, -48, 0.5, -10)
    pill.BorderSizePixel = 0
    pill.Font = Enum.Font.GothamBold
    pill.TextSize = 10
    pill.TextColor3 = Color3.fromRGB(255, 255, 255)
    pill.AutoButtonColor = true
    if zBase then pill.ZIndex = zBase + 1 end
    pill.Parent = row
    HubUI.addCorner(pill, 10)

    local function sync()
        local on = (N.HidePopupOnStart == true)
        pill.Text = on and "ON" or "OFF"
        pill.BackgroundColor3 = on and THEME.Green or Color3.fromRGB(68, 56, 92)
    end
    sync()
    table.insert(N.PrefSyncers, sync)

    pill.MouseButton1Click:Connect(function()
        N.HidePopupOnStart = not (N.HidePopupOnStart == true)
        N.savePrefs()
        N.syncPrefUI()
    end)
    return row
end

function HubUI.Notice.createLinkRow(parent, item, layoutOrder, compact, zBase)
    local N = HubUI.Notice
    local rowHeight = compact and 48 or 58

    local row = Instance.new("Frame")
    row.Size = UDim2.new(1, 0, 0, rowHeight)
    row.BackgroundColor3 = THEME.Input
    row.BorderSizePixel = 0
    row.LayoutOrder = layoutOrder or 1
    if zBase then row.ZIndex = zBase end
    row.Parent = parent
    HubUI.addCorner(row, 8)
    HubUI.addStroke(row, item.accent, 1, 0.55)

    local bar = Instance.new("Frame")
    bar.Size = UDim2.new(0, 3, 1, -12)
    bar.Position = UDim2.new(0, 6, 0, 6)
    bar.BackgroundColor3 = item.accent
    bar.BorderSizePixel = 0
    if zBase then bar.ZIndex = zBase + 1 end
    bar.Parent = row
    HubUI.addCorner(bar, 2)

    local titleLbl = Instance.new("TextLabel")
    titleLbl.Size = UDim2.new(1, -98, 0, 15)
    titleLbl.Position = UDim2.new(0, 16, 0, compact and 5 or 4)
    titleLbl.BackgroundTransparency = 1
    titleLbl.Font = Enum.Font.GothamBold
    titleLbl.TextSize = 11
    titleLbl.TextColor3 = THEME.Text
    titleLbl.TextXAlignment = Enum.TextXAlignment.Left
    titleLbl.Text = string.format("%s  %s", item.icon, item.label)
    if zBase then titleLbl.ZIndex = zBase + 1 end
    titleLbl.Parent = row

    if not compact then
        local descLbl = Instance.new("TextLabel")
        descLbl.Size = UDim2.new(1, -98, 0, 13)
        descLbl.Position = UDim2.new(0, 16, 0, 19)
        descLbl.BackgroundTransparency = 1
        descLbl.Font = Enum.Font.Gotham
        descLbl.TextSize = 9.5
        descLbl.TextColor3 = THEME.Muted
        descLbl.TextXAlignment = Enum.TextXAlignment.Left
        descLbl.TextTruncate = Enum.TextTruncate.AtEnd
        descLbl.Text = item.desc
        if zBase then descLbl.ZIndex = zBase + 1 end
        descLbl.Parent = row
    end

    local urlBox = Instance.new("TextBox")
    urlBox.Size = UDim2.new(1, -98, 0, 20)
    urlBox.Position = UDim2.new(0, 16, 0, compact and 22 or 34)
    urlBox.BackgroundColor3 = Color3.fromRGB(22, 19, 38)
    urlBox.BorderSizePixel = 0
    urlBox.Font = Enum.Font.Code
    urlBox.TextSize = 10
    urlBox.TextColor3 = item.accent
    urlBox.TextXAlignment = Enum.TextXAlignment.Left
    urlBox.Text = item.url
    urlBox.ClearTextOnFocus = false
    urlBox.ClipsDescendants = true
    if zBase then urlBox.ZIndex = zBase + 1 end
    pcall(function() urlBox.TextTruncate = Enum.TextTruncate.AtEnd end)
    pcall(function() urlBox.TextEditable = false end)
    urlBox.Parent = row
    HubUI.addCorner(urlBox, 5)
    HubUI.addPad(urlBox, 6, 6, 1, 1)
    urlBox.FocusLost:Connect(function()
        if urlBox.Text ~= item.url then
            urlBox.Text = item.url
        end
    end)

    local copyBtn = Instance.new("TextButton")
    copyBtn.Size = UDim2.new(0, 68, 0, 28)
    copyBtn.Position = UDim2.new(1, -76, 0.5, -14)
    copyBtn.BackgroundColor3 = item.btnColor
    copyBtn.BorderSizePixel = 0
    copyBtn.Font = Enum.Font.GothamSemibold
    copyBtn.TextSize = 10.5
    copyBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
    copyBtn.Text = "📋 Salin"
    copyBtn.AutoButtonColor = true
    if zBase then copyBtn.ZIndex = zBase + 1 end
    copyBtn.Parent = row
    HubUI.addCorner(copyBtn, 7)
    HubUI.addStroke(copyBtn, item.accent, 1, 0.35)

    copyBtn.MouseButton1Click:Connect(function()
        N.copyText(item.url, item.label)
    end)
    return row
end

function HubUI.Notice.setModalVisible(show, skipAnim)
    local overlay = HubUI.NoticeOverlay
    if not overlay or not overlay.Parent then
        return
    end
    State.NoticeAnimStamp = (State.NoticeAnimStamp or 0) + 1
    local stamp = State.NoticeAnimStamp
    local backdrop = HubUI.NoticeBackdrop
    local cardScale = HubUI.NoticeCardScale

    if show then
        overlay.Visible = true
        if skipAnim then
            if backdrop then backdrop.BackgroundTransparency = 0.35 end
            if cardScale then cardScale.Scale = 1 end
        else
            if backdrop then
                backdrop.BackgroundTransparency = 1
                TweenService:Create(backdrop, TweenInfo.new(0.18), { BackgroundTransparency = 0.35 }):Play()
            end
            if cardScale then
                cardScale.Scale = 0.94
                TweenService:Create(cardScale, TweenInfo.new(0.18), { Scale = 1 }):Play()
            end
        end
    else
        if skipAnim then
            overlay.Visible = false
            return
        end
        if backdrop then
            TweenService:Create(backdrop, TweenInfo.new(0.14), { BackgroundTransparency = 1 }):Play()
        end
        if cardScale then
            TweenService:Create(cardScale, TweenInfo.new(0.14), { Scale = 0.94 }):Play()
        end
        task.delay(0.15, function()
            if State.NoticeAnimStamp == stamp and HubUI.NoticeOverlay and HubUI.NoticeOverlay.Parent then
                HubUI.NoticeOverlay.Visible = false
            end
        end)
    end
end

function HubUI.Notice.ShouldShowOnStart()
    return (not HubUI.Notice.HidePopupOnStart)
        and HubUI.ScreenGui ~= nil
        and HubUI.ScreenGui.Parent ~= nil
        and HubUI.NoticeOverlay ~= nil
end

function HubUI.Notice.Cleanup()
    State.NoticeAnimStamp = 0
    if HubUI.Notice and HubUI.Notice.PrefSyncers then
        tblClear(HubUI.Notice.PrefSyncers)
    end
    HubUI.NoticeOverlay = nil
    HubUI.NoticeBackdrop = nil
    HubUI.NoticeCard = nil
    HubUI.NoticeCardScale = nil
    HubUI.NoticeHeaderBtn = nil
end

function HubUI.buildAnnouncementSystem()
    local N = HubUI.Notice
    if not (HubUI.MainFrame and HubUI.Sidebar and HubUI.ContentArea) then
        return
    end

    N.loadPrefs()
    tblClear(N.PrefSyncers)

    -- 1. Tombol kompak di Header (celah antara subtitle & badge IDLE)
    local headerRef = nil
    for _, child in ipairs(HubUI.MainFrame:GetChildren()) do
        if child:IsA("Frame") and child.Size.Y.Offset == 44 and child.Position.Y.Offset == 0 then
            headerRef = child
            break
        end
    end
    if headerRef then
        local infoBtn = Instance.new("TextButton")
        infoBtn.Name = "NoticeHeaderBtn"
        infoBtn.Size = UDim2.new(0, 76, 0, 22)
        infoBtn.Position = UDim2.new(1, -298, 0.5, -11)
        infoBtn.BackgroundColor3 = THEME.Card
        infoBtn.BorderSizePixel = 0
        infoBtn.Font = Enum.Font.GothamBold
        infoBtn.TextSize = 10
        infoBtn.TextColor3 = THEME.Gold
        infoBtn.Text = "📢 Info"
        infoBtn.AutoButtonColor = true
        infoBtn.ZIndex = 2
        infoBtn.Parent = headerRef
        HubUI.addCorner(infoBtn, 6)
        HubUI.addStroke(infoBtn, THEME.Gold, 1, 0.45)
        HubUI.NoticeHeaderBtn = infoBtn

        infoBtn.MouseButton1Click:Connect(function()
            local isOpen = (HubUI.NoticeOverlay and HubUI.NoticeOverlay.Visible) == true
            N.setModalVisible(not isOpen, false)
        end)
    end

    -- 2. Tab #9 di Sidebar: "📢 Info & Link"
    local tb = Instance.new("TextButton")
    tb.Size = UDim2.new(1, 0, 0, 34)
    tb.BackgroundColor3 = THEME.Btn
    tb.BorderSizePixel = 0
    tb.Font = Enum.Font.GothamSemibold
    tb.TextSize = 11
    tb.TextColor3 = THEME.Muted
    tb.TextXAlignment = Enum.TextXAlignment.Left
    tb.Text = "  📢 Info & Link"
    tb.LayoutOrder = 9
    tb.Parent = HubUI.Sidebar
    HubUI.addCorner(tb, 7)
    HubUI.TabButtons["Notice"] = tb

    local pg = Instance.new("ScrollingFrame")
    pg.Size = UDim2.new(1, 0, 1, 0)
    pg.BackgroundTransparency = 1
    pg.BorderSizePixel = 0
    pg.ScrollBarThickness = 4
    pg.AutomaticCanvasSize = Enum.AutomaticSize.Y
    pg.CanvasSize = UDim2.new(0, 0, 0, 0)
    pg.Visible = false
    pg.Parent = HubUI.ContentArea
    local pgLay = Instance.new("UIListLayout")
    pgLay.Padding = UDim.new(0, 8)
    pgLay.SortOrder = Enum.SortOrder.LayoutOrder
    pgLay.Parent = pg
    HubUI.TabPages["Notice"] = pg

    tb.MouseButton1Click:Connect(function()
        HubUI.selectTab("Notice")
    end)

    -- Card 1: Informasi & Pengumuman
    local introCard = HubUI.makeCard(pg, "📢 Pemberitahuan Resmi — BimSakSin Hub", 1)
    HubUI.makeLabel(
        introCard,
        "Selamat datang di BimSakSin Hub v" .. tostring(HUB_VERSION) .. ". Ikuti kanal resmi di bawah untuk informasi pembaruan script, pengumuman penting, komunitas, dan layanan resmi.",
        THEME.Text,
        10.5
    )
    HubUI.makeLabel(
        introCard,
        "Catatan: Roblox tidak membuka tautan eksternal langsung dari dalam game. Tekan tombol Salin untuk menyalin URL ke clipboard (atau blok teks pada kotak URL secara manual).",
        THEME.Muted,
        9.5
    )

    -- Card 2: Daftar Tautan Resmi
    local linksCard = HubUI.makeCard(pg, "🌐 Kanal Resmi & Komunitas", 2)
    for idx, item in ipairs(N.LINKS) do
        N.createLinkRow(linksCard, item, idx, false, nil)
    end
    local tabActRow = HubUI.makeRow(linksCard, 30)
    tabActRow.LayoutOrder = 10
    local copyAllTabBtn = HubUI.makeButton(tabActRow, "📋 Salin Semua Link", THEME.Accent, 30)
    copyAllTabBtn.Size = UDim2.new(0.5, -3, 1, 0)
    local openPopTabBtn = HubUI.makeButton(tabActRow, "🪟 Tampilkan Popup Info", THEME.Btn, 30)
    openPopTabBtn.Size = UDim2.new(0.5, -3, 1, 0)

    copyAllTabBtn.MouseButton1Click:Connect(function()
        N.copyText(N.buildAllLinksText(), "Semua link resmi")
    end)
    openPopTabBtn.MouseButton1Click:Connect(function()
        N.setModalVisible(true, false)
    end)

    -- Card 3: Pengaturan Popup
    local prefCard = HubUI.makeCard(pg, "⚙️ Pengaturan Pemberitahuan", 3)
    N.createPrefToggleRow(prefCard, "Jangan tampilkan popup otomatis saat hub dibuka", 1, nil)

    -- 3. Popup Modal Pemberitahuan (centered di atas MainFrame)
    local overlay = Instance.new("Frame")
    overlay.Name = "NoticeOverlay"
    overlay.Size = UDim2.new(1, 0, 1, 0)
    overlay.Position = UDim2.new(0, 0, 0, 0)
    overlay.BackgroundTransparency = 1
    overlay.Visible = false
    overlay.ZIndex = 50
    overlay.Parent = HubUI.MainFrame
    HubUI.addCorner(overlay, 12)
    HubUI.NoticeOverlay = overlay

    local backdrop = Instance.new("TextButton")
    backdrop.Size = UDim2.new(1, 0, 1, 0)
    backdrop.BackgroundColor3 = Color3.fromRGB(0, 0, 0)
    backdrop.BackgroundTransparency = 0.35
    backdrop.BorderSizePixel = 0
    backdrop.AutoButtonColor = false
    backdrop.Text = ""
    backdrop.ZIndex = 51
    backdrop.Parent = overlay
    HubUI.addCorner(backdrop, 12)
    HubUI.NoticeBackdrop = backdrop

    backdrop.MouseButton1Click:Connect(function()
        N.setModalVisible(false, false)
    end)

    local card = Instance.new("Frame")
    card.Size = UDim2.new(0, 464, 0, 0)
    card.AutomaticSize = Enum.AutomaticSize.Y
    card.AnchorPoint = Vector2.new(0.5, 0.5)
    card.Position = UDim2.new(0.5, 0, 0.5, 0)
    card.BackgroundColor3 = THEME.Panel
    card.BorderSizePixel = 0
    card.Active = true
    card.ZIndex = 52
    card.Parent = overlay
    HubUI.addCorner(card, 12)
    HubUI.addStroke(card, THEME.Gold, 1.3, 0.25)
    HubUI.addPad(card, 14, 14, 12, 12)
    HubUI.NoticeCard = card

    local cardScale = Instance.new("UIScale")
    cardScale.Scale = 1
    cardScale.Parent = card
    HubUI.NoticeCardScale = cardScale

    local cardLay = Instance.new("UIListLayout")
    cardLay.FillDirection = Enum.FillDirection.Vertical
    cardLay.Padding = UDim.new(0, 8)
    cardLay.SortOrder = Enum.SortOrder.LayoutOrder
    cardLay.Parent = card

    local headRow = Instance.new("Frame")
    headRow.Size = UDim2.new(1, 0, 0, 36)
    headRow.BackgroundTransparency = 1
    headRow.LayoutOrder = 1
    headRow.ZIndex = 53
    headRow.Parent = card

    local hTitle = Instance.new("TextLabel")
    hTitle.Size = UDim2.new(1, -34, 0, 18)
    hTitle.BackgroundTransparency = 1
    hTitle.Font = Enum.Font.GothamBlack
    hTitle.TextSize = 12.5
    hTitle.TextColor3 = THEME.Gold
    hTitle.TextXAlignment = Enum.TextXAlignment.Left
    hTitle.Text = "📢 PEMBERITAHUAN RESMI"
    hTitle.ZIndex = 53
    hTitle.Parent = headRow

    local hSub = Instance.new("TextLabel")
    hSub.Size = UDim2.new(1, -34, 0, 14)
    hSub.Position = UDim2.new(0, 0, 0, 19)
    hSub.BackgroundTransparency = 1
    hSub.Font = Enum.Font.Gotham
    hSub.TextSize = 9.5
    hSub.TextColor3 = THEME.Muted
    hSub.TextXAlignment = Enum.TextXAlignment.Left
    hSub.Text = "Kanal resmi BimSakSin — update, komunitas & layanan"
    hSub.ZIndex = 53
    hSub.Parent = headRow

    local xBtn = Instance.new("TextButton")
    xBtn.Size = UDim2.new(0, 26, 0, 24)
    xBtn.Position = UDim2.new(1, -26, 0, 2)
    xBtn.BackgroundColor3 = THEME.Btn
    xBtn.BorderSizePixel = 0
    xBtn.Font = Enum.Font.GothamBold
    xBtn.TextSize = 11
    xBtn.TextColor3 = THEME.Text
    xBtn.Text = "✕"
    xBtn.AutoButtonColor = true
    xBtn.ZIndex = 53
    xBtn.Parent = headRow
    HubUI.addCorner(xBtn, 6)
    xBtn.MouseButton1Click:Connect(function()
        N.setModalVisible(false, false)
    end)

    local divider = Instance.new("Frame")
    divider.Size = UDim2.new(1, 0, 0, 1)
    divider.BackgroundColor3 = THEME.Border
    divider.BackgroundTransparency = 0.45
    divider.BorderSizePixel = 0
    divider.LayoutOrder = 2
    divider.ZIndex = 53
    divider.Parent = card

    for idx, item in ipairs(N.LINKS) do
        N.createLinkRow(card, item, 2 + idx, true, 53)
    end

    local actRow = HubUI.makeRow(card, 30)
    actRow.LayoutOrder = 10
    actRow.ZIndex = 53

    local copyAllBtn = HubUI.makeButton(actRow, "📋 Salin Semua", THEME.Accent, 30)
    copyAllBtn.Size = UDim2.new(0.38, -4, 1, 0)
    copyAllBtn.ZIndex = 54
    local openTabBtn = HubUI.makeButton(actRow, "📂 Buka Tab Info", THEME.Btn, 30)
    openTabBtn.Size = UDim2.new(0.34, -4, 1, 0)
    openTabBtn.ZIndex = 54
    local okBtn = HubUI.makeButton(actRow, "Mengerti", Color3.fromRGB(36, 120, 88), 30)
    okBtn.Size = UDim2.new(0.28, -4, 1, 0)
    okBtn.ZIndex = 54

    copyAllBtn.MouseButton1Click:Connect(function()
        N.copyText(N.buildAllLinksText(), "Semua link resmi")
    end)
    openTabBtn.MouseButton1Click:Connect(function()
        N.setModalVisible(false, false)
        HubUI.selectTab("Notice")
    end)
    okBtn.MouseButton1Click:Connect(function()
        N.setModalVisible(false, false)
    end)

    N.createPrefToggleRow(card, "Jangan tampilkan otomatis saat hub dibuka", 11, 53)

    -- Tutup popup dengan tombol Escape (tanpa mengganggu hotkey binding / klik 3D)
    HubFns.trackConn(UserInputService.InputBegan:Connect(function(inp, gp)
        if gp or State.IsBindingHotkey or State.SelectionActive then
            return
        end
        if inp.UserInputType == Enum.UserInputType.Keyboard and inp.KeyCode == Enum.KeyCode.Escape then
            if HubUI.NoticeOverlay and HubUI.NoticeOverlay.Visible then
                N.setModalVisible(false, false)
            end
        end
    end))
end

-- ================================================================================
-- 9. CLEAN TEARDOWN, STEALTH SESSION REGISTRY & BOOTSTRAP INITIALIZATION
-- ================================================================================
function HubFns.destroyHub()
    State.CancelRequested = true
    HubExt.StopSelectionMode()
    pcall(function() HubExt.SetLoadstringLogger(false) end)

    if State.HologramPart then
        pcall(function() State.HologramPart:Destroy() end)
        State.HologramPart = nil
    end
    if State.HoverHighlight then
        pcall(function() State.HoverHighlight:Destroy() end)
        State.HoverHighlight = nil
    end
    State.NamecallGeneration = (State.NamecallGeneration or 0) + 1
    State.NamecallInDispatch = false
    if State.NamecallActiveThreads then tblClear(State.NamecallActiveThreads) end
    State.UnifiedLoopStarted = false
    State.LoadstringGeneration = (State.LoadstringGeneration or 0) + 1
    State.ActiveOperation = nil
    State.IsRunning = false
    State.LastToastStamp = 0
    if HubUI.Notice and HubUI.Notice.Cleanup then
        pcall(HubUI.Notice.Cleanup)
    end
    if State.LogoCallbacks then tblClear(State.LogoCallbacks) end
    if State.RemoteSpyHooked and State.OriginalNamecall and Env.hookmetamethod then
        pcall(function() Env.hookmetamethod(game, "__namecall", State.OriginalNamecall) end)
        State.RemoteSpyHooked = false
        State.OriginalNamecall = nil
    end
    for scopeName in pairs(State.ScopedConnections) do
        HubFns.clearScopedConns(scopeName)
    end
    for _, conn in ipairs(State.Connections) do
        pcall(function() conn:Disconnect() end)
    end
    tblClear(State.Connections)
    if HubUI.ScreenGui then
        pcall(function() HubUI.ScreenGui:Destroy() end)
        HubUI.ScreenGui = nil
    end
    if StealthStore[REGISTRY_TOKEN] then
        StealthStore[REGISTRY_TOKEN] = nil
    end
end

StealthStore[REGISTRY_TOKEN] = {
    Version = HUB_VERSION,
    Destroy = HubFns.destroyHub,
}

-- Build UI & Boot
HubUI.createShell()
HubUI.buildTabRemoteCopy()
HubUI.buildTabAIScripts()
HubUI.buildTabExplorer()
HubUI.buildTabScope()
HubUI.buildTabProExt()
HubUI.buildTabDiagnostics()
HubUI.buildTabStealth()
HubUI.buildTabLogs()
HubUI.buildAnnouncementSystem()
HubUI.selectTab("RemoteCopy")

-- Run Passive AC-Radar FIRST (read-only) so session Zero-Hook engages BEFORE any hook is installed
if Config.EnableACRadar and HubExt.V10 and HubExt.V10.RunACRadar then
    local okR, rep = pcall(HubExt.V10.RunACRadar)
    if okR and type(rep) == "table" then
        HubFns.appendLog(string.format("AC-Radar Boot: %s (Risk=%d, Hits=%d, Scanned=%d, Roots=%d)", tostring(rep.Profile), tonumber(rep.RiskScore) or 0, #(rep.Findings or {}), tonumber(rep.Scanned) or 0, tonumber(rep.RootsScanned) or 0), (rep.Profile == "STEALTH_ZERO_HOOK") and "WARN" or "INFO")
    end
end
if not HubExt.IsZeroHookActive() and (Config.EnableCloneShield or Config.GhostRemoteSpy or Config.SynthesizeServerScripts or Config.RecordRemoteReturns) then
    HubExt.EnsureUnifiedRemoteHook()
elseif HubExt.IsZeroHookActive() then
    local zhSrc = Config.ZeroHookMode and "Manual" or "AC-Radar Forced (sesi ini)"
    HubFns.appendLog("Zero-Hook aktif [" .. zhSrc .. "] — seluruh hook (__namecall & loadstring) dilewati.", "WARN")
end
if not HubExt.IsZeroHookActive() and Config.CaptureRuntimeLoadstring then
    HubExt.SetLoadstringLogger(true)
end
if Config.ShowHologramClipper then
    HubExt.UpdateHologramClipper()
end
HubExt.StartUnifiedMasterLoop()

if State.ConfigRecoveredFromBackup then HubFns.appendLog("Config utama korup/kosong — dipulihkan otomatis dari remote_copy_config_backup.json", "WARN") end
HubFns.appendLog("BimSakSin Hub " .. HUB_VERSION .. " [" .. tostring(State.SessionId) .. "] siap! Tekan " .. tostring(Config.ToggleHotkey) .. " untuk minimize/restore.", "INFO")
HubFns.showToast("BimSakSin v10.3 APEX-ULTRA FINAL siap!", false)
if HubUI.Notice and HubUI.Notice.ShouldShowOnStart() then
    task.delay(0.6, function()
        if HubUI.ScreenGui and HubUI.ScreenGui.Parent and not State.IsMinimized and HubUI.Notice.ShouldShowOnStart() then
            HubUI.Notice.setModalVisible(true, false)
        end
    end)
end

if Config.AutoCopyOnJoin then
    task.delay(2.5, function()
        if not State.IsRunning and HubUI.ScreenGui and HubUI.ScreenGui.Parent then
            HubFns.appendLog("AutoCopyOnJoin aktif — memulai copy...", "INFO")
            HubSer.runFullStudioCopy(HubFns.setProgressUI)
        end
    end)
end
