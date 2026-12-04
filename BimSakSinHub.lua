--!nocheck
--[[
    ============================================================================
    BimSakSin Hub — APEX MAP ARCHITECT & 4-PASS REMOTE COPY HUB (file.lua)
    Version: 4.8.0 (Christmas 3D Snowman Edition + Interactive Resize + Floating Toggle)
    ============================================================================
    Upgrades in v4.8.0:
    1. Christmas Royal Theme (Crimson Velvet, Champagne Gold & Frost White)
    2. 3D Animated Snowman (☃️) Logos with smooth gentle rocking, breathing scale & golden aura:
       - Placed on all 4 panel corners (Top-Left, Top-Right, Bottom-Left, Bottom-Right) & Header
       - Placed inside the Christmas Draggable Floating Toggle button
    3. Floating Toggle Button (Opens/Closes the main menu panel on click; starts closed until clicked)
    4. Interactive Bottom-Left & Bottom-Right Drag Resize Handles (smoothly resize width & height)
    5. Smart Compact Title Minimize (-): Shrinks panel neatly to fit just the hub title pill
    6. Structured Purpose-Grouped Navigation & Professional Developer Info / Donation Portal
    Upgrades in v4.7.0:
    1. Admin Smooth Camera-Analog Fly (Unlimited Speed Input + Presets + Mobile/PC Analog)
    2. Unlimited WalkSpeed / Speed Hack (Custom Speed Input + Presets + Re-apply on Respawn)
    3. Unlimited Cross-Realm / Multi-World Player Teleport (Live Player List + Streamer Preload + Instant TP + Follow/Loop TP)
    4. Unlimited-Distance Custom ESP:
       - Red ESP Name with matte black background & animated white border trace strictly hugging name text (no wide banner)
       - Yellow Distance indicator below name (scales/persists cleanly at any distance)
       - Red Body Highlight (AlwaysOnTop, DepthMode = AlwaysOnTop, zero distance limit)
    Upgrades in v4.6.0:
    1. Professional Two-Tier Panel Header ("BimSakSin Hub" + Auto-Read Version):
       - Primary title displays "BimSakSin Hub" followed dynamically by the
         current SCRIPT_META.Version badge whenever the script is updated.
       - Subtitle "CHRISTMAS EDITION ☃️  |  4-PASS ARCHITECT" positioned
         cleanly directly beneath the main hub title.
    Upgrades in v4.5.0:
    1. Zero-Metamethod Stealth Mode (Fixes 'namecallInstance detector detected'):
       - Eliminates eager hookmetamethod(game, "__namecall" / "__index") on execute.
       - Leaves Instance metamethods 100% native so namecallInstance detectors pass.
       - Lazy direct FireServer/InvokeServer hookfunction ONLY when user starts Spy.
    2. Manual-Start Remote Copy Control (Zero Auto-Remote on Map Execute):
       - Upon executing on any map, Remote Copy / Live Remote Spy starts in
         STANDBY (OFF) mode so it NEVER automatically captures or remotes on join.
       - Added dedicated "MULAI REMOTE COPY / STOP REMOTE COPY" control button
         in Tab 2 (Remote Copy & Spy) + synced toggle & status badge.
       - Anti-Detect Shields (Anti-Kick, Anti-Scan, Forced-Teleport Guard,
         cloneref isolation) still initialize silently on execute for safety.
    3. Anti-Freeze Adaptive Frame-Budget Engine (os.clock(), 7ms default) +
       Per-Item Watchdog Timeout + Chunked 4KB Static Analysis + .rbxlx Export.
    ============================================================================
]]

-- ============================================================================
-- 0. SAFE EXECUTOR ENVIRONMENT & NIL-GUARD LAYER
-- ============================================================================
local SCRIPT_META = {
    HubName = "BimSakSin Hub",
    Version = "4.9.0", -- Ubah versi di sini, judul panel menu otomatis mengikuti di belakang "BimSakSin Hub"
    Subtitle = "CHRISTMAS EDITION ☃️  |  SMART BRAIN 4-PASS ARCHITECT"
}

local DEV_INFO = {
    Creator = "BimSakSin",
    Discord = "https://discord.gg/YwMCBq22f2",
    Linktree = "https://linktr.ee/bimsaksin",
    Telegram = "https://t.me/wiisshop"
}

local function GetFormattedScriptVersion()
    local rawVer = tostring(SCRIPT_META.Version or "1.0.0")
    rawVer = string.gsub(rawVer, "^%s*[vV]?", "")
    return "v" .. rawVer
end

local SafeEnv = {}

local function SafeCall(fn, ...)
    if type(fn) ~= "function" then
        return false, "Function is nil or invalid"
    end
    return xpcall(fn, function(err)
        return tostring(err) .. "\n" .. tostring(debug and debug.traceback and debug.traceback("", 2) or "")
    end, ...)
end

local function ResolveGlobal(names)
    local env = (type(getgenv) == "function" and getgenv()) or _G or {}
    for _, name in ipairs(names) do
        local val = env[name]
        if val == nil and _G then
            val = _G[name]
        end
        if val ~= nil then
            return val
        end
    end
    return nil
end

SafeEnv.getgenv = (type(getgenv) == "function" and getgenv) or function() return _G end
SafeEnv.gethui = ResolveGlobal({"gethui", "get_hidden_gui"})
SafeEnv.protect_gui = (syn and syn.protect_gui) or ResolveGlobal({"protect_gui"})
SafeEnv.cloneref = ResolveGlobal({"cloneref", "clone_ref"})
SafeEnv.decompile = ResolveGlobal({"decompile", "decompile_script"})
SafeEnv.getgc = ResolveGlobal({"getgc", "get_gc_objects"})
SafeEnv.getconstants = (debug and debug.getconstants) or ResolveGlobal({"getconstants"})
SafeEnv.getprotos = (debug and debug.getprotos) or ResolveGlobal({"getprotos"})
SafeEnv.hookmetamethod = ResolveGlobal({"hookmetamethod", "hook_meta_method"})
SafeEnv.hookfunction = ResolveGlobal({"hookfunction", "replaceclosure"})
SafeEnv.newcclosure = ResolveGlobal({"newcclosure", "new_c_closure"}) or function(f) return f end
SafeEnv.checkcaller = ResolveGlobal({"checkcaller", "is_protosmasher_caller"}) or function() return false end
SafeEnv.getnamecallmethod = ResolveGlobal({"getnamecallmethod", "get_namecall_method"})
SafeEnv.setclipboard = ResolveGlobal({"setclipboard", "toclipboard", "set_clipboard"})
SafeEnv.writefile = ResolveGlobal({"writefile", "write_file"})
SafeEnv.readfile = ResolveGlobal({"readfile", "read_file"})
SafeEnv.isfile = ResolveGlobal({"isfile", "is_file"})
SafeEnv.makefolder = ResolveGlobal({"makefolder", "make_folder"})
SafeEnv.isfolder = ResolveGlobal({"isfolder", "is_folder"})
SafeEnv.gethiddenproperty = ResolveGlobal({"gethiddenproperty", "get_hidden_property"})
SafeEnv.getproperties = ResolveGlobal({"getproperties", "get_properties"})
SafeEnv.getscriptbytecode = ResolveGlobal({"getscriptbytecode", "get_script_bytecode"})
SafeEnv.disassemble = ResolveGlobal({"disassemble"})
SafeEnv.getupvalues = (debug and debug.getupvalues) or ResolveGlobal({"getupvalues", "get_upvalues"})
SafeEnv.getinfo = (debug and debug.getinfo) or ResolveGlobal({"getinfo"})
SafeEnv.islclosure = ResolveGlobal({"islclosure", "is_l_closure"})
SafeEnv.getconnections = ResolveGlobal({"getconnections", "get_signal_cons"})
SafeEnv.getnilinstances = ResolveGlobal({"getnilinstances", "get_nil_instances"})

local function GenerateOpaqueName(length)
    local chars = "abcdefghijklmnopqrstuvwxyzABCDEFGHIJKLMNOPQRSTUVWXYZ0123456789"
    local out = {}
    for i = 1, (length or 14) do
        local idx = math.random(1, #chars)
        out[i] = string.sub(chars, idx, idx)
    end
    return table.concat(out)
end

-- Forward-declared Config table so SafeCloneRef can check Config.UseCloneRef
local Config = nil

local function SafeCloneRef(inst)
    if not inst then return nil end
    if Config and not Config.UseCloneRef then
        return inst
    end
    if type(SafeEnv.cloneref) == "function" then
        local ok, cloned = pcall(SafeEnv.cloneref, inst)
        if ok and cloned then
            return cloned
        end
    end
    return inst
end

local function GetService(serviceName)
    local ok, svc = pcall(function()
        local raw = game:GetService(serviceName)
        return SafeCloneRef(raw)
    end)
    return ok and svc or nil
end

local Players = GetService("Players")
local HttpService = GetService("HttpService")
local RunService = GetService("RunService")
local UserInputService = GetService("UserInputService")
local TweenService = GetService("TweenService")
local CoreGui = GetService("CoreGui")
local TeleportService = GetService("TeleportService")
local ScriptContext = GetService("ScriptContext")

local LocalPlayer = Players and SafeCloneRef(Players.LocalPlayer)
if not LocalPlayer and Players then
    local waitStart = os.clock()
    while not LocalPlayer and (os.clock() - waitStart) < 5 do
        task.wait(0.1)
        LocalPlayer = SafeCloneRef(Players.LocalPlayer)
    end
end

-- ============================================================================
-- 1. SINGLETON LIFECYCLE & CLEANUP MANAGER
-- ============================================================================
local GEN_ENV = SafeEnv.getgenv()
local CLEANUP_KEY = "__MAP_TOOL_LIFECYCLE_CLEANUP"
if GEN_ENV[CLEANUP_KEY] then
    pcall(GEN_ENV[CLEANUP_KEY])
end

local Connections = {}
local ActiveThreads = {}
local GuiInstances = {}
local ProtectedGuiSet = setmetatable({}, { __mode = "k" })
local StealthGuiName = "Core_" .. GenerateOpaqueName(12)

local function TrackConnection(conn)
    if conn then
        table.insert(Connections, conn)
    end
    return conn
end

local function TrackThread(threadObj)
    if threadObj then
        table.insert(ActiveThreads, threadObj)
    end
    return threadObj
end

-- ============================================================================
-- 2. CONFIGURATION, STATE & LOGGING SYSTEM
-- ============================================================================
local CONFIG_DIR = "ApexMapArchitect"
local CONFIG_FILE = CONFIG_DIR .. "/config_v4.json"

local DefaultConfig = {
    FrameBudgetMs = 7,           -- 7ms max CPU work per frame -> prevents all UI/screen freeze
    WatchdogTimeout = 1.2,       -- 1.2s max per single item -> prevents getting stuck on 1 script/part
    EnablePass1 = true,
    EnablePass2 = true,
    EnablePass3 = true,
    EnablePass4 = true,
    LiveRemoteSpy = false,       -- Default OFF (Standby) on execute; starts ONLY when user clicks Start button
    SmartAISynth = true,
    SmartBrainAutoUnlock = true, -- Skills Otak Pintar Otomatis: buka & rekonstruksi script/property terkunci
    SmartBrainBehaviorClone = true, -- Tiru otomatis kegunaan script setiap Part/Object dalam map
    AutoRunFullCopyOnRemoteStart = true, -- Saat klik Mulai Remote Copy, langsung baca full map & export .rbxlx
    IncludeNilInstances = true,  -- Pulihkan script & remote tersembunyi di nil parent
    ZeroMetamethodMode = true,      -- Default ON: never hooks game.__namecall/__index (bypasses namecallInstance detector)
    SmartAdaptiveAntiDetect = true, -- Otak Pintar Anti-Detect: otomatis baca jenis Anti-Cheat di setiap map & sesuaikan proteksi
    ActiveTrapFirewall = true,      -- Blokir otomatis remote jebakan / flag / ban / telemetry saat meremote copy atau memakai fitur
    StealthMovementShield = true,   -- Mode Fly & WalkSpeed tanpa BodyVelocity/BodyGyro/PlatformStand & anti-property detector
    NeutralizeClientACLogs = true,  -- Isolasi/bisukan sinyal error/console trap anti-cheat map (ScriptContext.Error / LogService)
    AntiKick = false,               -- Client __namecall Kick hook disabled by default to avoid namecallInstance detector
    BlockForcedTeleport = false,    -- Client __namecall Teleport hook disabled by default to avoid namecallInstance detector
    AntiScan = true,                -- Uses gethui() + protect_gui() + cloneref() without __index/__namecall metamethod hooks
    HoneypotFilter = true,
    UseCloneRef = true,
    StealthGui = true,
    UiScale = 1.0,
    Theme = "ChristmasSnowman",
    -- Player Movement & Visual Features (v4.7.0)
    FlyEnabled = false,
    FlySpeed = 65,
    FlySmoothness = 0.18,
    FlyNoClip = false,
    WalkSpeedEnabled = false,
    WalkSpeedValue = 50,
    EspEnabled = false,
    EspShowName = true,
    EspShowDistance = true,
    EspShowBody = true,
    Services = {
        Workspace = true,
        ReplicatedStorage = true,
        ReplicatedFirst = true,
        StarterGui = true,
        StarterPack = true,
        StarterPlayer = true,
        Lighting = true,
        SoundService = true,
        Teams = true,
    }
}

local function DeepCopy(tbl)
    if type(tbl) ~= "table" then return tbl end
    local copy = {}
    for k, v in pairs(tbl) do
        copy[k] = DeepCopy(v)
    end
    return copy
end

Config = DeepCopy(DefaultConfig)

local State = {
    IsRunning = false,
    IsPaused = false,
    IsCancelled = false,
    IsRemoteCopyActive = false,  -- Explicit manual gate: false on map execute until user presses Start
    ActivePass = 0,
    PassStatus = {
        [1] = { Name = "Pass 1: Script & Module Decompile", Progress = 0, Current = 0, Total = 0, Status = "Idle", Detail = "Waiting..." },
        [2] = { Name = "Pass 2: Remote Copy & API Mapping",  Progress = 0, Current = 0, Total = 0, Status = "Idle", Detail = "Waiting..." },
        [3] = { Name = "Pass 3: AI Server Script Synth",     Progress = 0, Current = 0, Total = 0, Status = "Idle", Detail = "Waiting..." },
        [4] = { Name = "Pass 4: .rbxlx XML Full-Map Build",  Progress = 0, Current = 0, Total = 0, Status = "Idle", Detail = "Waiting..." },
    },
    Logs = {},
    RemoteLogs = {},
    MappedRemotes = {},
    Stats = {
        ScriptsDecompiled = 0,
        ScriptsCached = 0,
        RemotesMapped = 0,
        RemoteCallsCaptured = 0,
        HoneypotsQuarantined = 0,
        BlockedThreats = 0,
        ServerScriptsSynthesized = 0,
        ScriptsUnlockedByBrain = 0,
        BehaviorsReplicated = 0,
        HiddenPropsRead = 0,
        InstancesExported = 0,
        SkippedTimeouts = 0,
        ErrorsCaught = 0,
        LastExportFile = "None",
        LastElapsed = 0,
    },
    HooksInstalled = {
        Namecall = false,
        Index = false,
        DirectMethod = false,
        ErrorGuard = false,
    },
    SmartAC = {
        Scanned = false,
        IsScanning = false,
        LastScanTime = "Belum Scan",
        PlaceId = 0,
        ThreatLevel = "SCANNING...",
        DetectedModels = {},
        DetectedModelMap = {},
        ActiveCountermeasures = {},
        TrapRemotesBlocked = 0,
        ACSignalsMuted = 0,
    }
}

local OnSecurityUpdated = nil

local MAX_LOGS = 180
local MAX_REMOTE_LOGS = 220
local OnLogAdded = nil
local OnRemoteAdded = nil
local OnProgressUpdated = nil

local function AddLog(level, msg)
    local timestamp = os.date("%H:%M:%S")
    local entry = {
        Time = timestamp,
        Level = level or "INFO",
        Message = tostring(msg)
    }
    table.insert(State.Logs, entry)
    if #State.Logs > MAX_LOGS then
        table.remove(State.Logs, 1)
    end
    if level == "ERROR" then
        State.Stats.ErrorsCaught = State.Stats.ErrorsCaught + 1
    end
    if type(OnLogAdded) == "function" then
        pcall(OnLogAdded, entry)
    end
end

local function SaveConfig()
    if type(SafeEnv.writefile) ~= "function" or not HttpService then
        AddLog("WARN", "writefile/HttpService unavailable; config kept in memory.")
        return false
    end
    local ok, err = pcall(function()
        if type(SafeEnv.isfolder) == "function" and type(SafeEnv.makefolder) == "function" then
            if not SafeEnv.isfolder(CONFIG_DIR) then
                SafeEnv.makefolder(CONFIG_DIR)
            end
        end
        local encoded = HttpService:JSONEncode(Config)
        SafeEnv.writefile(CONFIG_FILE, encoded)
    end)
    if ok then
        AddLog("INFO", "Configuration saved to " .. CONFIG_FILE)
        return true
    else
        AddLog("ERROR", "Failed to save config: " .. tostring(err))
        return false
    end
end

local function LoadConfig()
    if type(SafeEnv.readfile) ~= "function" or type(SafeEnv.isfile) ~= "function" or not HttpService then
        return false
    end
    local ok, data = pcall(function()
        if SafeEnv.isfile(CONFIG_FILE) then
            local raw = SafeEnv.readfile(CONFIG_FILE)
            return HttpService:JSONDecode(raw)
        end
        return nil
    end)
    if ok and type(data) == "table" then
        for k, v in pairs(data) do
            if k == "Services" and type(v) == "table" then
                for svcName, enabled in pairs(v) do
                    if Config.Services[svcName] ~= nil then
                        Config.Services[svcName] = (enabled == true)
                    end
                end
            elseif k == "LiveRemoteSpy" then
                -- Never auto-enable LiveRemoteSpy on execute even if saved in config
                Config.LiveRemoteSpy = false
            elseif Config[k] ~= nil and type(v) == type(Config[k]) then
                Config[k] = v
            end
        end
        Config.LiveRemoteSpy = false
        State.IsRemoteCopyActive = false
        AddLog("INFO", "Loaded saved configuration from " .. CONFIG_FILE .. " (Remote Copy in Standby).")
        return true
    end
    return false
end

LoadConfig()

-- ============================================================================
-- 3. REMOTE HONEYPOT & PER-MAP ANTI-CHEAT DETECTOR (KEYWORD + HEURISTIC BRAIN)
-- ============================================================================
local HONEYPOT_KEYWORDS = {
    "anticheat", "anti_cheat", "anti-cheat", "antiexploit", "anti_exploit",
    "honeypot", "honey_pot", "honeytrap", "trap", "decoy", "bait",
    "banremote", "ban_player", "banplayer", "autobans", "permban", "shadowban",
    "kickplayer", "kick_player", "kickremote", "autokick",
    "exploit", "exploiter", "cheater", "cheat_detect", "hacker", "tamper", "inject", "executor",
    "detect", "detection", "flagplayer", "flag_player", "flagremote", "punish", "violation",
    "telemetry", "ac_log", "ac_report", "ac_flag", "ac_check", "ac_verify", "ac_ping",
    "sec_log", "sec_check", "security_log", "security_check", "serverguard",
    "integrity", "handshake_fail", "sanity_check", "sanitycheck", "watchdog", "detour",
    "adonis", "hdadmin", "kohl", "kronos", "novus", "vanguard", "byfron", "hyperion"
}

local SUSPICIOUS_AC_CONTAINERS = {
    "anticheat", "anti_cheat", "anti-cheat", "antiexploit", "security", "serverguard",
    "ac_system", "ac_remotes", "detection", "moderation", "admin_ac", "watchdog"
}

-- Populated dynamically by SmartAntiCheatEngine when scanning map scripts & remotes
local HeuristicTrapRemotes = setmetatable({}, { __mode = "k" })
local HeuristicTrapPaths = {}

local function ClassifyRemoteSecurity(remoteName, remotePath, remoteInst)
    if remoteInst then
        local safeRef = SafeCloneRef(remoteInst)
        local heuristicReason = HeuristicTrapRemotes[safeRef] or HeuristicTrapRemotes[remoteInst]
        if heuristicReason then
            return true, heuristicReason
        end
    end

    local pathStr = tostring(remotePath or "")
    if #pathStr > 0 and HeuristicTrapPaths[pathStr] then
        return true, HeuristicTrapPaths[pathStr]
    end

    local lowerName = string.lower(tostring(remoteName or ""))
    local lowerPath = string.lower(pathStr)
    local combined = lowerName .. "." .. lowerPath

    for _, kw in ipairs(HONEYPOT_KEYWORDS) do
        if string.find(combined, kw, 1, true) then
            return true, kw
        end
    end

    -- Check if parent folder/hierarchy belongs to an Anti-Cheat / Security container
    for _, folderKw in ipairs(SUSPICIOUS_AC_CONTAINERS) do
        if string.find(lowerPath, folderKw, 1, true) then
            return true, "container:" .. folderKw
        end
    end

    -- Prefix/Suffix pattern checks (e.g. AC_*, *_AC, Sec_*, Trap_*)
    if string.match(lowerName, "^ac[_%-]") or string.match(lowerName, "[_%-]ac$")
        or string.match(lowerName, "^sec[_%-]") or string.match(lowerName, "^anti[_%-]") then
        return true, "pattern:" .. lowerName
    end

    return false, nil
end

-- ============================================================================
-- 4. ANTI-FREEZE FRAME-BUDGET ENGINE & WATCHDOG SCHEDULER
-- ============================================================================
local FrameScheduler = {
    LastYield = os.clock(),
    LastUiUpdate = 0,
    SpinnerIndex = 1,
    SpinnerFrames = {"|", "/", "-", "\\"}
}

function FrameScheduler.Reset()
    FrameScheduler.LastYield = os.clock()
    FrameScheduler.LastUiUpdate = 0
end

-- Core Anti-Freeze Checkpoint:
-- Call this inside EVERY loop in Pass 1, Pass 2, Pass 3, and Pass 4.
-- Guarantees the Roblox main thread never blocks longer than FrameBudgetMs.
function FrameScheduler.Checkpoint(forceYield)
    if State.IsCancelled then
        error("EXPORT_ABORTED_BY_USER", 0)
    end

    while State.IsPaused and not State.IsCancelled do
        task.wait(0.08)
        FrameScheduler.LastYield = os.clock()
    end

    if State.IsCancelled then
        error("EXPORT_ABORTED_BY_USER", 0)
    end

    local budgetSeconds = math.clamp((tonumber(Config.FrameBudgetMs) or 7) / 1000, 0.002, 0.025)
    local now = os.clock()
    if forceYield or (now - FrameScheduler.LastYield) >= budgetSeconds then
        task.wait()
        FrameScheduler.LastYield = os.clock()
    end
end

-- Throttled 20Hz UI Progress Updater so UI updates never cause lag spikes
function FrameScheduler.ReportProgress(passNum, current, total, detail, forceUi)
    local pState = State.PassStatus[passNum]
    if not pState then return end

    pState.Current = current
    pState.Total = total
    pState.Detail = detail or pState.Detail
    if total and total > 0 then
        pState.Progress = math.clamp(current / total, 0, 1)
    else
        pState.Progress = 0
    end

    local now = os.clock()
    if forceUi or (now - FrameScheduler.LastUiUpdate) >= 0.05 then
        FrameScheduler.LastUiUpdate = now
        FrameScheduler.SpinnerIndex = (FrameScheduler.SpinnerIndex % #FrameScheduler.SpinnerFrames) + 1
        if type(OnProgressUpdated) == "function" then
            pcall(OnProgressUpdated, passNum, pState, FrameScheduler.SpinnerFrames[FrameScheduler.SpinnerIndex])
        end
    end
end

-- Per-Item Watchdog Wrapper:
-- Prevents any single decompile() or inspection call from hanging/getting stuck forever.
local function RunWithWatchdog(timeoutSec, fn, ...)
    local done = false
    local okResult = false
    local retVal = nil
    local args = {...}

    task.spawn(function()
        local ok, res = pcall(fn, table.unpack(args))
        okResult = ok
        retVal = res
        done = true
    end)

    local deadline = os.clock() + (timeoutSec or Config.WatchdogTimeout or 1.2)
    while not done do
        if State.IsCancelled then
            return false, "Cancelled"
        end
        if os.clock() >= deadline then
            State.Stats.SkippedTimeouts = State.Stats.SkippedTimeouts + 1
            return false, "WatchdogTimeout"
        end
        task.wait()
        FrameScheduler.LastYield = os.clock()
    end

    return okResult, retVal
end

-- ============================================================================
-- 5. SHARED DATA CACHE & PATH UTILITIES (O(1) INDEXING + CLONEREF ISOLATION)
-- ============================================================================
local Cache = {
    Scripts = {},            -- [Instance] = { Instance, Path, ClassName, Source, Decompiled, RemotesUsed, Requires }
    ScriptList = {},         -- Ordered array of script entries
    RemoteMap = {},          -- [Instance] = { Instance, Name, Path, ClassName, IsHoneypot, TrapReason, Callers, Listeners, SynthesizedCode }
    RemoteByName = {},       -- [string Name] = { entry1, entry2, ... } (O(1) lookup)
    SynthesizedScripts = {}, -- [InstanceTarget] = { TargetPath, ScriptName, ClassName, Source }
    CapturedPayloads = {},   -- [string RemotePath] = { LastMethod, LastArgTypes, SampleSnippet, Count }
}

local function ResetCache()
    Cache.Scripts = {}
    Cache.ScriptList = {}
    Cache.RemoteMap = {}
    Cache.RemoteByName = {}
    Cache.SynthesizedScripts = {}
    State.MappedRemotes = {}
    State.Stats.ScriptsDecompiled = 0
    State.Stats.ScriptsCached = 0
    State.Stats.RemotesMapped = 0
    State.Stats.HoneypotsQuarantined = 0
    State.Stats.ServerScriptsSynthesized = 0
    State.Stats.ScriptsUnlockedByBrain = 0
    State.Stats.BehaviorsReplicated = 0
    State.Stats.HiddenPropsRead = 0
    State.Stats.InstancesExported = 0
    State.Stats.SkippedTimeouts = 0
end

local function GetSafeFullName(inst)
    if not inst then return "nil" end
    local parts = {}
    local curr = inst
    local guard = 0
    while curr and curr ~= game and guard < 64 do
        guard = guard + 1
        local okName, name = pcall(function() return curr.Name end)
        table.insert(parts, 1, (okName and tostring(name)) or "Unknown")
        local okParent, parent = pcall(function() return curr.Parent end)
        if not okParent then break end
        curr = parent
    end
    return table.concat(parts, ".")
end

-- Cycle-Safe, Depth-Limited Value Serializer (Prevents Remote Spy Freeze on Deep Tables)
local function SafeSerializeValue(val, depth, visited)
    depth = depth or 0
    visited = visited or {}

    local vType = typeof(val)
    if vType == "nil" then
        return "nil"
    elseif vType == "boolean" or vType == "number" then
        return tostring(val)
    elseif vType == "string" then
        local trimmed = (#val > 80) and (string.sub(val, 1, 77) .. "...") or val
        return string.format("%q", trimmed)
    elseif vType == "Instance" then
        return "game." .. GetSafeFullName(val)
    elseif vType == "Vector3" then
        return string.format("Vector3.new(%.2f, %.2f, %.2f)", val.X, val.Y, val.Z)
    elseif vType == "Vector2" then
        return string.format("Vector2.new(%.2f, %.2f)", val.X, val.Y)
    elseif vType == "CFrame" then
        return string.format("CFrame.new(%.2f, %.2f, %.2f)", val.X, val.Y, val.Z)
    elseif vType == "Color3" then
        return string.format("Color3.fromRGB(%d, %d, %d)", math.floor(val.R * 255), math.floor(val.G * 255), math.floor(val.B * 255))
    elseif vType == "EnumItem" then
        return tostring(val)
    elseif vType == "table" then
        if visited[val] then
            return "{--[[CyclicRef]]}"
        end
        if depth >= 2 then
            return "{...}"
        end
        visited[val] = true
        local items = {}
        local count = 0
        for k, v in pairs(val) do
            count = count + 1
            if count > 12 then
                table.insert(items, "...+" .. tostring(count))
                break
            end
            local kStr = (type(k) == "string" and string.match(k, "^[%a_][%w_]*$")) and k or ("[" .. SafeSerializeValue(k, depth + 1, visited) .. "]")
            table.insert(items, kStr .. " = " .. SafeSerializeValue(v, depth + 1, visited))
        end
        visited[val] = nil
        return "{" .. table.concat(items, ", ") .. "}"
    end
    return "<" .. vType .. ">"
end

-- Yield-Safe Snapshot Collector: Collects descendants from selected services without freezing
local function CollectTargetServices()
    local serviceList = {}
    for svcName, enabled in pairs(Config.Services) do
        if enabled then
            local svc = GetService(svcName)
            if svc then
                table.insert(serviceList, { Name = svcName, Instance = svc })
            end
        end
    end
    return serviceList
end

local function SafeGetDescendantsYielded(rootInst, passNum, labelPrefix)
    local results = {}
    if not rootInst then return results end

    local ok, rawDesc = pcall(function()
        return rootInst:GetDescendants()
    end)

    if ok and type(rawDesc) == "table" then
        local total = #rawDesc
        for i = 1, total do
            results[i] = rawDesc[i]
            if (i % 120) == 0 then
                FrameScheduler.Checkpoint()
                if passNum then
                    FrameScheduler.ReportProgress(passNum, i, total, (labelPrefix or "Scanning ") .. tostring(i) .. "/" .. tostring(total), false)
                end
            end
        end
        return results
    end

    -- Fallback iterative BFS if GetDescendants is restricted on a service
    local queue = { rootInst }
    local head = 1
    while head <= #queue do
        local curr = queue[head]
        head = head + 1
        if curr ~= rootInst then
            table.insert(results, curr)
        end
        local okCh, children = pcall(function() return curr:GetChildren() end)
        if okCh and type(children) == "table" then
            for _, ch in ipairs(children) do
                table.insert(queue, ch)
            end
        end
        if (head % 80) == 0 then
            FrameScheduler.Checkpoint()
        end
    end
    return results
end

-- ============================================================================
-- 6. MULTI-LAYER ANTI-DETECT & SMART ADAPTIVE PER-MAP ANTI-CHEAT ENGINE
-- ============================================================================
local function IsHiddenProtectedGui(obj)
    if not obj then return false end
    if ProtectedGuiSet[obj] then return true end
    local okName, n = pcall(function() return obj.Name end)
    if okName and n == StealthGuiName then
        return true
    end
    return false
end

local SmartAntiCheatEngine = {
    WatcherStarted = false,
    LastScanClock = 0,
    OriginalPartCollide = setmetatable({}, { __mode = "k" }),
}

function SmartAntiCheatEngine.HasModel(modelKey)
    return State.SmartAC.DetectedModelMap[modelKey] == true
end

function SmartAntiCheatEngine.NotifyUi()
    if type(OnSecurityUpdated) == "function" then
        pcall(OnSecurityUpdated)
    end
end

-- Safely mute/disable non-core game anti-cheat listeners on a signal using getconnections()
function SmartAntiCheatEngine.MuteSignalConnections(signalObj, reasonLabel)
    if not signalObj or type(SafeEnv.getconnections) ~= "function" then
        return 0
    end
    local muted = 0
    local okConns, conns = pcall(SafeEnv.getconnections, signalObj)
    if okConns and type(conns) == "table" then
        for _, conn in ipairs(conns) do
            pcall(function()
                -- Never touch C closures belonging to Roblox CorePackages / CoreGui
                local isLua = true
                if type(SafeEnv.islclosure) == "function" and type(conn.Function) == "function" then
                    local okL, resL = pcall(SafeEnv.islclosure, conn.Function)
                    isLua = (okL and resL == true)
                end
                if isLua and type(conn.Disable) == "function" then
                    conn:Disable()
                    muted = muted + 1
                    State.SmartAC.ACSignalsMuted = State.SmartAC.ACSignalsMuted + 1
                end
            end)
        end
    end
    return muted
end

-- Protect local Character, Humanoid & HumanoidRootPart against property/child anti-cheat traps
function SmartAntiCheatEngine.ProtectLocalCharacter(char)
    if not char or not Config.SmartAdaptiveAntiDetect then return end
    pcall(function()
        -- Mute game-owned ChildAdded / DescendantAdded traps on Character & RootPart
        if SmartAntiCheatEngine.HasModel("BodyMoverWatcher") or Config.StealthMovementShield then
            SmartAntiCheatEngine.MuteSignalConnections(char.ChildAdded, "Char.ChildAdded")
            SmartAntiCheatEngine.MuteSignalConnections(char.DescendantAdded, "Char.DescendantAdded")
        end

        local root = char:FindFirstChild("HumanoidRootPart")
        if root then
            if SmartAntiCheatEngine.HasModel("BodyMoverWatcher") or Config.StealthMovementShield then
                SmartAntiCheatEngine.MuteSignalConnections(root.ChildAdded, "HRP.ChildAdded")
                SmartAntiCheatEngine.MuteSignalConnections(root.DescendantAdded, "HRP.DescendantAdded")
            end
        end

        local hum = char:FindFirstChildOfClass("Humanoid")
        if hum then
            if SmartAntiCheatEngine.HasModel("WalkSpeedPropertyAC") or Config.StealthMovementShield then
                SmartAntiCheatEngine.MuteSignalConnections(hum:GetPropertyChangedSignal("WalkSpeed"), "Hum.WalkSpeed")
                SmartAntiCheatEngine.MuteSignalConnections(hum:GetPropertyChangedSignal("JumpPower"), "Hum.JumpPower")
                SmartAntiCheatEngine.MuteSignalConnections(hum:GetPropertyChangedSignal("JumpHeight"), "Hum.JumpHeight")
                SmartAntiCheatEngine.MuteSignalConnections(hum:GetPropertyChangedSignal("PlatformStand"), "Hum.PlatformStand")
            end
        end

        if SmartAntiCheatEngine.HasModel("NoClipCollideAC") and Config.FlyNoClip then
            for _, part in ipairs(char:GetDescendants()) do
                if part:IsA("BasePart") then
                    SmartAntiCheatEngine.MuteSignalConnections(part:GetPropertyChangedSignal("CanCollide"), "Part.CanCollide")
                end
            end
        end
    end)
end

-- Neutralize client-side Error/Console anti-cheat traps before scanning/decompiling or remote copying
function SmartAntiCheatEngine.NeutralizeClientErrorTraps()
    if not Config.NeutralizeClientACLogs then return end
    pcall(function()
        if ScriptContext and ScriptContext.Error then
            SmartAntiCheatEngine.MuteSignalConnections(ScriptContext.Error, "ScriptContext.Error")
        end
    end)
    pcall(function()
        local LogService = GetService("LogService")
        if LogService and LogService.MessageOut then
            SmartAntiCheatEngine.MuteSignalConnections(LogService.MessageOut, "LogService.MessageOut")
        end
    end)
    pcall(function()
        if CoreGui and CoreGui.DescendantAdded then
            SmartAntiCheatEngine.MuteSignalConnections(CoreGui.DescendantAdded, "CoreGui.DescendantAdded")
        end
    end)
end

-- Analyze text/constants of a client script to fingerprint what anti-cheat model the map uses
function SmartAntiCheatEngine.InspectScriptForACSignatures(scrObj, foundMap, foundList)
    local combinedText = ""
    local scrName = ""
    local scrPath = GetSafeFullName(scrObj)
    pcall(function()
        scrName = scrObj.Name
        combinedText = string.lower(scrName .. " " .. scrPath)
    end)

    -- 1. Check direct source if readable
    local okSrc, rawSrc = pcall(function() return scrObj.Source end)
    if okSrc and type(rawSrc) == "string" and #rawSrc > 0 then
        combinedText = combinedText .. "\n" .. string.lower(string.sub(rawSrc, 1, 16384))
    elseif type(SafeEnv.getconstants) == "function" then
        -- 2. Otherwise inspect bytecode constants safely without calling decompile()
        local okC, consts = pcall(SafeEnv.getconstants, scrObj)
        if okC and type(consts) == "table" then
            local strBuf = {}
            for i = 1, math.min(#consts, 120) do
                if type(consts[i]) == "string" and #consts[i] <= 120 then
                    table.insert(strBuf, string.lower(consts[i]))
                end
            end
            if #strBuf > 0 then
                combinedText = combinedText .. "\n" .. table.concat(strBuf, " ")
            end
        end
    end

    if #combinedText == 0 then return end

    local function RegisterModel(key, displayName)
        if not foundMap[key] then
            foundMap[key] = true
            table.insert(foundList, displayName)
        end
    end

    -- Fingerprint 1: Admin / Commercial Framework Anti-Cheat
    if string.find(combinedText, "adonis", 1, true) or string.find(combinedText, "__adonis", 1, true) then
        RegisterModel("AdminFramework", "Adonis Anti-Cheat / Client Guard")
    elseif string.find(combinedText, "hdadmin", 1, true) or string.find(combinedText, "hd admin", 1, true) then
        RegisterModel("AdminFramework", "HD Admin Security Guard")
    elseif string.find(combinedText, "kohl", 1, true) or string.find(combinedText, "kronos", 1, true) or string.find(combinedText, "vanguard", 1, true) then
        RegisterModel("AdminFramework", "Framework Admin Anti-Cheat")
    elseif string.find(combinedText, "anticheat", 1, true) or string.find(combinedText, "anti_cheat", 1, true) or string.find(combinedText, "antiexploit", 1, true) then
        RegisterModel("AdminFramework", "Custom Map Anti-Cheat Script (" .. scrName .. ")")
    end

    -- Fingerprint 2: BodyMover / Fly Instance Injection Detector
    if string.find(combinedText, "bodyvelocity", 1, true) or string.find(combinedText, "bodygyro", 1, true)
        or string.find(combinedText, "bodyposition", 1, true) or string.find(combinedText, "linearvelocity", 1, true) then
        RegisterModel("BodyMoverWatcher", "Fly / BodyMover Instance Detector")
    end

    -- Fingerprint 3: Humanoid Property Lock Detector (WalkSpeed / JumpPower / PlatformStand)
    if (string.find(combinedText, "walkspeed", 1, true) or string.find(combinedText, "jumppower", 1, true) or string.find(combinedText, "platformstand", 1, true))
        and (string.find(combinedText, "kick", 1, true) or string.find(combinedText, "getpropertychangedsignal", 1, true)
        or string.find(combinedText, "anticheat", 1, true) or string.find(combinedText, "exploit", 1, true) or string.find(combinedText, "detect", 1, true)) then
        RegisterModel("WalkSpeedPropertyAC", "Humanoid WalkSpeed / PlatformStand Property AC")
    end

    -- Fingerprint 4: Teleport / Speed Magnitude Rubberband AC
    if (string.find(combinedText, "magnitude", 1, true) or string.find(combinedText, "assemblylinearvelocity", 1, true))
        and (string.find(combinedText, "teleport", 1, true) or string.find(combinedText, "speed", 1, true)
        or string.find(combinedText, "rubberband", 1, true) or string.find(combinedText, "kick", 1, true)) then
        RegisterModel("TeleportMagnitudeAC", "Velocity & Teleport Magnitude Delta AC")
    end

    -- Fingerprint 5: NoClip / CanCollide Integrity AC
    if string.find(combinedText, "cancollide", 1, true)
        and (string.find(combinedText, "noclip", 1, true) or string.find(combinedText, "getpropertychangedsignal", 1, true)
        or string.find(combinedText, "anticheat", 1, true) or string.find(combinedText, "detect", 1, true)) then
        RegisterModel("NoClipCollideAC", "NoClip / CanCollide Integrity AC")
    end

    -- Fingerprint 6: Hook / Metamethod / GC / Memory Integrity AC
    if string.find(combinedText, "__namecall", 1, true) or string.find(combinedText, "namecallinstance", 1, true)
        or string.find(combinedText, "hookfunction", 1, true) or string.find(combinedText, "getgc", 1, true)
        or string.find(combinedText, "gettotalmemoryusage", 1, true) or string.find(combinedText, "debug.info", 1, true) then
        RegisterModel("HookIntegrityAC", "Metamethod / Hook / Memory Integrity AC")
    end

    -- Fingerprint 7: GUI / CoreGui / ESP Scanner AC
    if string.find(combinedText, "coregui", 1, true) or string.find(combinedText, "preloadasync", 1, true)
        or string.find(combinedText, "highlight", 1, true) or string.find(combinedText, "billboardgui", 1, true) then
        if string.find(combinedText, "kick", 1, true) or string.find(combinedText, "detect", 1, true)
            or string.find(combinedText, "anticheat", 1, true) or string.find(combinedText, "exploit", 1, true) then
            RegisterModel("GuiScannerAC", "CoreGui / Visual ESP / PreloadAsync Scanner AC")
        end
    end

    -- Fingerprint 8: Client Punisher / Kick / Crash AC & Associated Trap Remotes
    if string.find(combinedText, ":kick(", 1, true) or string.find(combinedText, "ban", 1, true)
        or string.find(combinedText, "flag", 1, true) or string.find(combinedText, "punish", 1, true) then
        RegisterModel("ClientPunisherAC", "Client Kick / Flag / Punisher Routine")
        -- Mark any RemoteEvent/RemoteFunction referenced inside this AC script as a Heuristic Trap Remote!
        for remoteIdent in string.gmatch(combinedText, "([%w_]+)%s*:%s*fireserver") do
            local matches = Cache.RemoteByName[remoteIdent]
            if matches then
                for _, rEntry in ipairs(matches) do
                    HeuristicTrapRemotes[rEntry.Instance] = "ac_script_caller:" .. scrName
                    HeuristicTrapPaths[rEntry.Path] = "ac_script_caller:" .. scrName
                end
            end
        end
    end
end

-- Automatically configure and activate the exact countermeasures needed for the scanned map
function SmartAntiCheatEngine.AdaptCountermeasures()
    local countermeasures = {}
    local m = State.SmartAC.DetectedModelMap

    -- 1. Always enforce Zero-Metamethod Native Instance Shield if HookIntegrityAC is found or default enabled
    if Config.ZeroMetamethodMode or m["HookIntegrityAC"] then
        Config.ZeroMetamethodMode = true
        table.insert(countermeasures, "Zero-Metamethod Shield (Native __namecall/__index)")
    end

    -- 2. Always enforce gethui() + Opaque Random Identity + cloneref Isolation
    if Config.StealthGui or m["GuiScannerAC"] then
        table.insert(countermeasures, "Stealth GUI & ESP Isolation (gethui + Opaque ID)")
    end
    if Config.UseCloneRef then
        table.insert(countermeasures, "cloneref Weak-Table Reference Isolation")
    end

    -- 3. Active Remote Trap Firewall
    if Config.ActiveTrapFirewall or m["RemoteTrapAC"] or m["AdminFramework"] or m["ClientPunisherAC"] then
        table.insert(countermeasures, "Active Remote Trap Firewall (Blokir Ban/Flag/Honeypot)")
    end

    -- 4. Adaptive Stealth Movement & Physics Protection
    if Config.StealthMovementShield or m["BodyMoverWatcher"] or m["WalkSpeedPropertyAC"] or m["TeleportMagnitudeAC"] or m["NoClipCollideAC"] then
        table.insert(countermeasures, "Zero-BodyMover Stealth CFrame Fly & Anti-Property Speed")
    end

    -- 5. Client Error/Console Signal Neutralizer
    if Config.NeutralizeClientACLogs or m["ErrorLogTrapAC"] then
        SmartAntiCheatEngine.NeutralizeClientErrorTraps()
        table.insert(countermeasures, "Client Error/Console Trap Silencer")
    end

    -- 6. Protect currently spawned character immediately
    if LocalPlayer and LocalPlayer.Character then
        SmartAntiCheatEngine.ProtectLocalCharacter(LocalPlayer.Character)
    end

    State.SmartAC.ActiveCountermeasures = countermeasures
    SmartAntiCheatEngine.NotifyUi()
end

-- Full-Map Smart Anti-Cheat Fingerprint Scanner (Yielded / Zero-Freeze)
function SmartAntiCheatEngine.ScanMap(forceRescan)
    if State.SmartAC.IsScanning then return end
    if State.SmartAC.Scanned and not forceRescan and (os.clock() - SmartAntiCheatEngine.LastScanClock) < 8 then
        return
    end

    State.SmartAC.IsScanning = true
    State.SmartAC.ThreatLevel = "SCANNING MAP..."
    SmartAntiCheatEngine.NotifyUi()

    local foundMap = {}
    local foundList = {}
    local trapRemotesCount = 0

    local function RegisterModel(key, displayName)
        if not foundMap[key] then
            foundMap[key] = true
            table.insert(foundList, displayName)
        end
    end

    pcall(function()
        local scanRoots = {}
        local rootNames = { "ReplicatedStorage", "ReplicatedFirst", "StarterPlayer", "StarterGui", "Workspace" }
        for _, sName in ipairs(rootNames) do
            local svc = GetService(sName)
            if svc then table.insert(scanRoots, svc) end
        end
        if LocalPlayer then
            local pScripts = LocalPlayer:FindFirstChildOfClass("PlayerScripts")
            if pScripts then table.insert(scanRoots, pScripts) end
            local pGui = LocalPlayer:FindFirstChildOfClass("PlayerGui")
            if pGui then table.insert(scanRoots, pGui) end
        end

        local itemsChecked = 0
        local lastYield = os.clock()

        local function ProcessObject(obj)
            if not obj or IsHiddenProtectedGui(obj) then return end
            itemsChecked = itemsChecked + 1
            if (itemsChecked % 140) == 0 and (os.clock() - lastYield) >= 0.006 then
                task.wait()
                lastYield = os.clock()
            end

            local okInfo, className, objName = pcall(function()
                return obj.ClassName, obj.Name
            end)
            if not okInfo or not className then return end

            local lowerName = string.lower(tostring(objName or ""))

            -- Check folder/script/remote names for framework signatures
            if string.find(lowerName, "adonis", 1, true) then
                RegisterModel("AdminFramework", "Adonis Anti-Cheat Framework")
            elseif string.find(lowerName, "hdadmin", 1, true) then
                RegisterModel("AdminFramework", "HD Admin Security")
            elseif string.find(lowerName, "anticheat", 1, true) or string.find(lowerName, "anti_cheat", 1, true)
                or string.find(lowerName, "antiexploit", 1, true) or string.find(lowerName, "serverguard", 1, true) then
                RegisterModel("AdminFramework", "Map Anti-Cheat Module (" .. tostring(objName) .. ")")
            end

            if className == "LocalScript" or className == "ModuleScript" or className == "Script" then
                SmartAntiCheatEngine.InspectScriptForACSignatures(obj, foundMap, foundList)
            elseif className == "RemoteEvent" or className == "RemoteFunction" or className == "UnreliableRemoteEvent" then
                local rPath = GetSafeFullName(obj)
                local isTrap, trapReason = ClassifyRemoteSecurity(objName, rPath, obj)
                if isTrap then
                    trapRemotesCount = trapRemotesCount + 1
                    HeuristicTrapRemotes[SafeCloneRef(obj)] = trapReason
                    HeuristicTrapPaths[rPath] = trapReason
                    RegisterModel("RemoteTrapAC", "Remote Honey-Trap / Telemetry AC (" .. tostring(trapRemotesCount) .. " traps)")
                end
            end
        end

        for _, root in ipairs(scanRoots) do
            local okDesc, desc = pcall(function() return root:GetDescendants() end)
            if okDesc and type(desc) == "table" then
                for i = 1, #desc do
                    ProcessObject(desc[i])
                end
            end
        end

        -- Scan nil-parented scripts & remotes hidden by map anti-cheats
        if Config.IncludeNilInstances and type(SafeEnv.getnilinstances) == "function" then
            local okNil, nilList = pcall(SafeEnv.getnilinstances)
            if okNil and type(nilList) == "table" then
                for i = 1, #nilList do
                    ProcessObject(nilList[i])
                end
            end
        end

        -- Inspect live connections on Character / Humanoid / ScriptContext
        if type(SafeEnv.getconnections) == "function" then
            local okErr, errConns = pcall(SafeEnv.getconnections, ScriptContext.Error)
            if okErr and type(errConns) == "table" and #errConns > 0 then
                RegisterModel("ErrorLogTrapAC", "ScriptContext.Error Trap Listener (" .. tostring(#errConns) .. ")")
            end
            if LocalPlayer and LocalPlayer.Character then
                local hum = LocalPlayer.Character:FindFirstChildOfClass("Humanoid")
                if hum then
                    local okWs, wsConns = pcall(SafeEnv.getconnections, hum:GetPropertyChangedSignal("WalkSpeed"))
                    if okWs and type(wsConns) == "table" and #wsConns > 0 then
                        RegisterModel("WalkSpeedPropertyAC", "Humanoid WalkSpeed Signal Monitor (" .. tostring(#wsConns) .. ")")
                    end
                end
                local hrp = LocalPlayer.Character:FindFirstChild("HumanoidRootPart")
                if hrp then
                    local okChild, childConns = pcall(SafeEnv.getconnections, hrp.ChildAdded)
                    if okChild and type(childConns) == "table" and #childConns > 0 then
                        RegisterModel("BodyMoverWatcher", "HumanoidRootPart ChildAdded Watcher (" .. tostring(#childConns) .. ")")
                    end
                end
            end
        end
    end)

    -- Default baseline protection even on clean maps
    if #foundList == 0 then
        table.insert(foundList, "Standard Roblox Server/Client Validation (No Heavy Custom AC)")
    end

    State.SmartAC.Scanned = true
    State.SmartAC.IsScanning = false
    State.SmartAC.LastScanTime = os.date("%H:%M:%S")
    State.SmartAC.PlaceId = tonumber(game.PlaceId) or 0
    State.SmartAC.DetectedModelMap = foundMap
    State.SmartAC.DetectedModels = foundList

    local modelCount = 0
    for _ in pairs(foundMap) do modelCount = modelCount + 1 end
    if modelCount >= 3 then
        State.SmartAC.ThreatLevel = "HIGH AC (" .. tostring(modelCount) .. " Layer Terdeteksi — Full Stealth Aktif)"
    elseif modelCount >= 1 then
        State.SmartAC.ThreatLevel = "ACTIVE AC (" .. tostring(modelCount) .. " Layer Terdeteksi — Adaptive Shield Aktif)"
    else
        State.SmartAC.ThreatLevel = "LOW / CLEAN MAP (Baseline Stealth Aktif)"
    end

    SmartAntiCheatEngine.LastScanClock = os.clock()
    SmartAntiCheatEngine.AdaptCountermeasures()
    AddLog("INFO", string.format("[Smart Anti-Cheat] Scan selesai (%s): %d layer AC dibaca & disesuaikan otomatis!", State.SmartAC.LastScanTime, modelCount))
end

function SmartAntiCheatEngine.EnsureScannedAndAdapted()
    if not Config.SmartAdaptiveAntiDetect then return end
    if not State.SmartAC.Scanned or State.SmartAC.PlaceId ~= (tonumber(game.PlaceId) or 0) then
        SmartAntiCheatEngine.ScanMap(true)
    else
        SmartAntiCheatEngine.AdaptCountermeasures()
    end
end

-- Active Firewall check before any outgoing FireServer / InvokeServer reaches the network
function SmartAntiCheatEngine.ShouldBlockOutgoingRemote(safeRemote, method, args)
    if not Config.ActiveTrapFirewall or not safeRemote then
        return false, nil
    end
    local rName = ""
    local rPath = GetSafeFullName(safeRemote)
    pcall(function() rName = safeRemote.Name end)

    local isTrap, reason = ClassifyRemoteSecurity(rName, rPath, safeRemote)
    if isTrap then
        State.Stats.BlockedThreats = State.Stats.BlockedThreats + 1
        State.SmartAC.TrapRemotesBlocked = State.SmartAC.TrapRemotesBlocked + 1
        SmartAntiCheatEngine.NotifyUi()
        return true, reason
    end
    return false, nil
end

-- Passive background watcher for respawns & newly injected anti-cheat remotes/scripts
function SmartAntiCheatEngine.StartDynamicWatcher()
    if SmartAntiCheatEngine.WatcherStarted then return end
    SmartAntiCheatEngine.WatcherStarted = true

    if LocalPlayer then
        if LocalPlayer.Character then
            SmartAntiCheatEngine.ProtectLocalCharacter(LocalPlayer.Character)
        end
        TrackConnection(LocalPlayer.CharacterAdded:Connect(function(newChar)
            task.wait(0.15)
            SmartAntiCheatEngine.ProtectLocalCharacter(newChar)
        end))
    end

    local repStorage = GetService("ReplicatedStorage")
    if repStorage then
        TrackConnection(repStorage.DescendantAdded:Connect(function(desc)
            if not Config.SmartAdaptiveAntiDetect or IsHiddenProtectedGui(desc) then return end
            pcall(function()
                if desc:IsA("RemoteEvent") or desc:IsA("RemoteFunction") or desc:IsA("UnreliableRemoteEvent") then
                    local rPath = GetSafeFullName(desc)
                    local isTrap, reason = ClassifyRemoteSecurity(desc.Name, rPath, desc)
                    if isTrap then
                        HeuristicTrapRemotes[SafeCloneRef(desc)] = reason
                        HeuristicTrapPaths[rPath] = reason
                        State.SmartAC.DetectedModelMap["RemoteTrapAC"] = true
                        SmartAntiCheatEngine.NotifyUi()
                    end
                end
            end)
        end))
    end

    TrackThread(task.spawn(function()
        task.wait(0.35)
        if Config.SmartAdaptiveAntiDetect then
            SmartAntiCheatEngine.ScanMap(true)
        end
    end))
end

local function RecordCapturedRemoteCall(safeRemote, method, args)
    if not State.IsRemoteCopyActive then return end
    task.defer(function()
        if not State.IsRemoteCopyActive then return end
        pcall(function()
            local rPath = GetSafeFullName(safeRemote)
            local rName = safeRemote.Name
            local isTrap, trapKw = ClassifyRemoteSecurity(rName, rPath, safeRemote)
            local argTypes = {}
            local serializedArgs = {}
            for idx = 1, math.min(#args, 8) do
                argTypes[idx] = typeof(args[idx])
                serializedArgs[idx] = SafeSerializeValue(args[idx], 0, {})
            end
            local callCode = string.format(
                "%sgame.%s:%s(%s)",
                isTrap and ("-- [HONEYPOT/TRAP DETECTED: " .. tostring(trapKw) .. "] ") or "",
                rPath,
                method,
                table.concat(serializedArgs, ", ")
            )

            State.Stats.RemoteCallsCaptured = State.Stats.RemoteCallsCaptured + 1

            local payloadMeta = Cache.CapturedPayloads[rPath]
            if not payloadMeta then
                payloadMeta = {
                    LastMethod = method,
                    LastArgTypes = argTypes,
                    SampleSnippet = callCode,
                    IsHoneypot = isTrap,
                    TrapReason = trapKw,
                    Count = 0
                }
                Cache.CapturedPayloads[rPath] = payloadMeta
            end
            payloadMeta.Count = payloadMeta.Count + 1
            payloadMeta.LastMethod = method
            payloadMeta.LastArgTypes = argTypes
            payloadMeta.SampleSnippet = callCode

            local logEntry = {
                Time = os.date("%H:%M:%S"),
                Name = rName,
                Path = rPath,
                Method = method,
                IsHoneypot = isTrap,
                TrapReason = trapKw,
                ArgsPreview = table.concat(serializedArgs, ", "),
                CallCode = callCode
            }
            table.insert(State.RemoteLogs, logEntry)
            if #State.RemoteLogs > MAX_REMOTE_LOGS then
                table.remove(State.RemoteLogs, 1)
            end
            if type(OnRemoteAdded) == "function" then
                pcall(OnRemoteAdded, logEntry)
            end
        end)
    end)
end

-- Installs direct C-method hooks ONLY on RemoteEvent.FireServer / RemoteFunction.InvokeServer
-- without touching game.__namecall or game.__index (bypasses namecallInstance detectors).
local function InstallDirectRemoteMethodHooks()
    if State.HooksInstalled.DirectMethod then
        return true
    end
    if type(SafeEnv.hookfunction) ~= "function" then
        AddLog("WARN", "[Remote Copy] hookfunction tidak tersedia; gunakan Pass 2 Static Scan (0 hook).")
        return false
    end

    local hookedCount = 0

    -- 1. Hook RemoteEvent.FireServer directly (not __namecall) with Active Trap Firewall
    pcall(function()
        local dummyRE = Instance.new("RemoteEvent")
        local rawFire = dummyRE.FireServer
        local oldFire
        oldFire = SafeEnv.hookfunction(rawFire, SafeEnv.newcclosure(function(self, ...)
            if not SafeEnv.checkcaller() and typeof(self) == "Instance" then
                local safeSelf = SafeCloneRef(self)
                local blocked = SmartAntiCheatEngine.ShouldBlockOutgoingRemote(safeSelf, "FireServer", {...})
                if blocked then
                    return nil
                end
                if State.IsRemoteCopyActive and Config.LiveRemoteSpy then
                    RecordCapturedRemoteCall(safeSelf, "FireServer", {...})
                end
            end
            return oldFire(self, ...)
        end))
        dummyRE:Destroy()
        hookedCount = hookedCount + 1
    end)

    -- 2. Hook RemoteFunction.InvokeServer directly (not __namecall) with Active Trap Firewall
    pcall(function()
        local dummyRF = Instance.new("RemoteFunction")
        local rawInvoke = dummyRF.InvokeServer
        local oldInvoke
        oldInvoke = SafeEnv.hookfunction(rawInvoke, SafeEnv.newcclosure(function(self, ...)
            if not SafeEnv.checkcaller() and typeof(self) == "Instance" then
                local safeSelf = SafeCloneRef(self)
                local blocked = SmartAntiCheatEngine.ShouldBlockOutgoingRemote(safeSelf, "InvokeServer", {...})
                if blocked then
                    return nil
                end
                if State.IsRemoteCopyActive and Config.LiveRemoteSpy then
                    RecordCapturedRemoteCall(safeSelf, "InvokeServer", {...})
                end
            end
            return oldInvoke(self, ...)
        end))
        dummyRF:Destroy()
        hookedCount = hookedCount + 1
    end)

    -- 3. Hook UnreliableRemoteEvent.FireServer if supported with Active Trap Firewall
    pcall(function()
        local dummyURE = Instance.new("UnreliableRemoteEvent")
        local rawUFire = dummyURE.FireServer
        local oldUFire
        oldUFire = SafeEnv.hookfunction(rawUFire, SafeEnv.newcclosure(function(self, ...)
            if not SafeEnv.checkcaller() and typeof(self) == "Instance" then
                local safeSelf = SafeCloneRef(self)
                local blocked = SmartAntiCheatEngine.ShouldBlockOutgoingRemote(safeSelf, "FireServer", {...})
                if blocked then
                    return nil
                end
                if State.IsRemoteCopyActive and Config.LiveRemoteSpy then
                    RecordCapturedRemoteCall(safeSelf, "FireServer", {...})
                end
            end
            return oldUFire(self, ...)
        end))
        dummyURE:Destroy()
        hookedCount = hookedCount + 1
    end)

    if hookedCount > 0 then
        State.HooksInstalled.DirectMethod = true
        AddLog("INFO", string.format("[Stealth Remote] %d direct method hooks aktif (0 __namecall hook).", hookedCount))
        return true
    end
    return false
end

local function InstallSecurityAndRemoteHooks()
    -- Passive monitoring only; never modifies game.__namecall or game.__index when ZeroMetamethodMode is ON
    if not State.HooksInstalled.ErrorGuard and ScriptContext then
        pcall(function()
            State.HooksInstalled.ErrorGuard = true
        end)
    end

    if Config.ZeroMetamethodMode then
        AddLog("INFO", "[Anti-Detect] Zero-Metamethod Mode AKTIF: __namecall & __index dibiarkan 100% asli (kebal namecallInstance detector).")
        return
    end

    -- Legacy optional __namecall/__index hooks ONLY if user explicitly disables ZeroMetamethodMode
    if type(SafeEnv.hookmetamethod) ~= "function" or type(SafeEnv.getnamecallmethod) ~= "function" then
        AddLog("WARN", "hookmetamethod tidak tersedia; berjalan dalam Zero-Metamethod passive mode.")
        return
    end

    if not State.HooksInstalled.Namecall then
        local okNamecall, errNamecall = pcall(function()
            local oldNamecall
            oldNamecall = SafeEnv.hookmetamethod(game, "__namecall", SafeEnv.newcclosure(function(self, ...)
                if SafeEnv.checkcaller() then
                    return oldNamecall(self, ...)
                end

                local method = SafeEnv.getnamecallmethod()

                if Config.AntiKick and method == "Kick" and (self == LocalPlayer or (typeof(self) == "Instance" and self:IsA("Player") and self == Players.LocalPlayer)) then
                    State.Stats.BlockedThreats = State.Stats.BlockedThreats + 1
                    return nil
                end

                if Config.BlockForcedTeleport and TeleportService and (method == "Teleport" or method == "TeleportToPlaceInstance" or method == "TeleportAsync") then
                    if self == TeleportService or (typeof(self) == "Instance" and self:IsA("TeleportService")) then
                        State.Stats.BlockedThreats = State.Stats.BlockedThreats + 1
                        return nil
                    end
                end

                if Config.LiveRemoteSpy and State.IsRemoteCopyActive and (method == "FireServer" or method == "InvokeServer") then
                    if typeof(self) == "Instance" then
                        local okClass, isRemote = pcall(function()
                            return self:IsA("RemoteEvent") or self:IsA("RemoteFunction") or self:IsA("UnreliableRemoteEvent")
                        end)
                        if okClass and isRemote then
                            RecordCapturedRemoteCall(SafeCloneRef(self), method, {...})
                        end
                    end
                end

                return oldNamecall(self, ...)
            end))
        end)

        if okNamecall then
            State.HooksInstalled.Namecall = true
            AddLog("WARN", "[Legacy Mode] __namecall hook dipasang (berisiko pada map dengan namecallInstance detector).")
        else
            AddLog("WARN", "[Anti-Detect] __namecall hook dilewati: " .. tostring(errNamecall))
        end
    end
end

-- ============================================================================
-- 6B. SMART AUTO-BRAIN ENGINE (OTAK PINTAR OTOMATIS: UNLOCK & CLONE MAP LOGIC)
-- ============================================================================
local SmartBrain = {
    GcIndexed = false,
    ClosuresByScript = setmetatable({}, { __mode = "k" }),
    ClosuresBySourceName = {},
    ReferentMap = setmetatable({}, { __mode = "k" }),
    DetectedSystems = {
        HasLeaderstats = false,
        HasStages = false,
        HasCoins = false,
        Teleporters = 0,
        KillBricks = 0,
        Doors = 0,
        Collectibles = 0,
        Checkpoints = 0,
        ToolGivers = 0,
        Conveyors = 0,
    },
    B64Alphabet = "ABCDEFGHIJKLMNOPQRSTUVWXYZabcdefghijklmnopqrstuvwxyz0123456789+/"
}

function SmartBrain.Reset()
    SmartBrain.GcIndexed = false
    SmartBrain.ClosuresByScript = setmetatable({}, { __mode = "k" })
    SmartBrain.ClosuresBySourceName = {}
    SmartBrain.ReferentMap = setmetatable({}, { __mode = "k" })
    SmartBrain.DetectedSystems = {
        HasLeaderstats = false,
        HasStages = false,
        HasCoins = false,
        Teleporters = 0,
        KillBricks = 0,
        Doors = 0,
        Collectibles = 0,
        Checkpoints = 0,
        ToolGivers = 0,
        Conveyors = 0,
    }
end

-- Adaptive Frame Budget for HP (Mobile) vs PC/Laptop so UI never freezes
function SmartBrain.GetAdaptiveBudgetMs()
    local base = tonumber(Config.FrameBudgetMs) or 7
    local isMobile = false
    pcall(function()
        isMobile = UserInputService and UserInputService.TouchEnabled and (not UserInputService.KeyboardEnabled)
    end)
    if isMobile then
        return math.min(base, 5)
    end
    return base
end

-- Safe Hidden Property Reader (unlocks properties blocked on normal indexing)
function SmartBrain.ReadHiddenProp(inst, propName)
    if not inst or type(propName) ~= "string" then return false, nil end
    local okNormal, valNormal = pcall(function()
        return inst[propName]
    end)
    if okNormal and valNormal ~= nil then
        return true, valNormal
    end
    if type(SafeEnv.gethiddenproperty) == "function" then
        local okHidden, valHidden = pcall(SafeEnv.gethiddenproperty, inst, propName)
        if okHidden and valHidden ~= nil then
            State.Stats.HiddenPropsRead = State.Stats.HiddenPropsRead + 1
            return true, valHidden
        end
    end
    return false, nil
end

-- Yield-Safe Pure-Luau Base64 Encoder for Roblox XML <BinaryString>
function SmartBrain.EncodeBase64Yielded(rawBytes)
    if type(rawBytes) ~= "string" or #rawBytes == 0 then
        return ""
    end
    local alpha = SmartBrain.B64Alphabet
    local out = {}
    local len = #rawBytes
    local outIdx = 1
    for i = 1, len, 3 do
        if (i % 3072) == 1 and i > 1 then
            FrameScheduler.Checkpoint()
        end
        local b1 = string.byte(rawBytes, i) or 0
        local b2 = string.byte(rawBytes, i + 1)
        local b3 = string.byte(rawBytes, i + 2)

        local n = (b1 * 65536) + ((b2 or 0) * 256) + (b3 or 0)
        local c1 = math.floor(n / 262144) % 64 + 1
        local c2 = math.floor(n / 4096) % 64 + 1
        local c3 = math.floor(n / 64) % 64 + 1
        local c4 = n % 64 + 1

        out[outIdx] = string.sub(alpha, c1, c1)
            .. string.sub(alpha, c2, c2)
            .. (b2 and string.sub(alpha, c3, c3) or "=")
            .. (b3 and string.sub(alpha, c4, c4) or "=")
        outIdx = outIdx + 1
    end
    return table.concat(out)
end

-- Build Roblox Binary AttributesSerialize payload from inst:GetAttributes()
function SmartBrain.SerializeAttributesBase64(inst)
    local okHidden, rawBin = SmartBrain.ReadHiddenProp(inst, "AttributesSerialize")
    if okHidden and type(rawBin) == "string" and #rawBin > 0 then
        return SmartBrain.EncodeBase64Yielded(rawBin)
    end

    local okAttr, attrs = pcall(function() return inst:GetAttributes() end)
    if not okAttr or type(attrs) ~= "table" then
        return nil
    end

    local keys = {}
    for k in pairs(attrs) do
        if type(k) == "string" then
            table.insert(keys, k)
        end
    end
    if #keys == 0 then return nil end
    table.sort(keys)

    local okPack, packed = pcall(function()
        local buf = { string.pack("<I4", #keys) }
        for _, k in ipairs(keys) do
            local v = attrs[k]
            local vt = typeof(v)
            local keyPart = string.pack("<I4", #k) .. k
            if vt == "string" then
                table.insert(buf, keyPart .. "\x02" .. string.pack("<I4", #v) .. v)
            elseif vt == "boolean" then
                table.insert(buf, keyPart .. "\x03" .. (v and "\x01" or "\x00"))
            elseif vt == "number" then
                table.insert(buf, keyPart .. "\x04" .. string.pack("<d", v))
            elseif vt == "Vector3" then
                table.insert(buf, keyPart .. "\x0E" .. string.pack("<fff", v.X, v.Y, v.Z))
            elseif vt == "Vector2" then
                table.insert(buf, keyPart .. "\x0F" .. string.pack("<ff", v.X, v.Y))
            elseif vt == "Color3" then
                table.insert(buf, keyPart .. "\x10" .. string.pack("<fff", v.R, v.G, v.B))
            elseif vt == "UDim" then
                table.insert(buf, keyPart .. "\x11" .. string.pack("<fi", v.Scale, v.Offset))
            elseif vt == "UDim2" then
                table.insert(buf, keyPart .. "\x12" .. string.pack("<fifi", v.X.Scale, v.X.Offset, v.Y.Scale, v.Y.Offset))
            elseif vt == "NumberRange" then
                table.insert(buf, keyPart .. "\x15" .. string.pack("<ff", v.Min, v.Max))
            elseif vt == "BrickColor" then
                table.insert(buf, keyPart .. "\x0B" .. string.pack("<I4", v.Number))
            else
                local s = tostring(v)
                table.insert(buf, keyPart .. "\x02" .. string.pack("<I4", #s) .. s)
            end
        end
        return table.concat(buf)
    end)

    if okPack and type(packed) == "string" and #packed > 0 then
        return SmartBrain.EncodeBase64Yielded(packed)
    end
    return nil
end

-- Serialize CollectionService Tags into Roblox XML <BinaryString name="Tags">
function SmartBrain.SerializeTagsBase64(inst)
    local okTags, tags = pcall(function() return inst:GetTags() end)
    if not okTags or type(tags) ~= "table" or #tags == 0 then
        return nil
    end
    local validTags = {}
    for _, t in ipairs(tags) do
        if type(t) == "string" and #t > 0 then
            table.insert(validTags, t)
        end
    end
    if #validTags == 0 then return nil end
    return SmartBrain.EncodeBase64Yielded(table.concat(validTags, "\0"))
end

-- Index live Lua closures in GC ONCE per pipeline run (O(G) yielded, zero mobile/PC lag)
function SmartBrain.BuildGcClosureIndex()
    if SmartBrain.GcIndexed or not Config.SmartBrainAutoUnlock then
        return
    end
    SmartBrain.GcIndexed = true
    if type(SafeEnv.getgc) ~= "function" then
        return
    end

    local okGc, gcList = pcall(SafeEnv.getgc, true)
    if not okGc or type(gcList) ~= "table" then
        return
    end

    local total = #gcList
    for i = 1, total do
        if (i % 400) == 0 then
            FrameScheduler.Checkpoint()
        end
        local item = gcList[i]
        if type(item) == "function" then
            local isLuaFn = true
            if type(SafeEnv.islclosure) == "function" then
                local okL, resL = pcall(SafeEnv.islclosure, item)
                isLuaFn = (okL and resL == true)
            end
            if isLuaFn then
                pcall(function()
                    local env = getfenv(item)
                    local ownerScr = env and rawget(env, "script")
                    if typeof(ownerScr) == "Instance" then
                        local safeOwner = SafeCloneRef(ownerScr)
                        if not SmartBrain.ClosuresByScript[safeOwner] then
                            SmartBrain.ClosuresByScript[safeOwner] = {}
                        end
                        if #SmartBrain.ClosuresByScript[safeOwner] < 48 then
                            table.insert(SmartBrain.ClosuresByScript[safeOwner], item)
                        end
                    end
                    if type(SafeEnv.getinfo) == "function" then
                        local info = SafeEnv.getinfo(item)
                        if info and type(info.source) == "string" and #info.source > 1 then
                            local shortSrc = string.match(info.source, "([^%.\\/]+)$") or info.source
                            if not SmartBrain.ClosuresBySourceName[shortSrc] then
                                SmartBrain.ClosuresBySourceName[shortSrc] = {}
                            end
                            if #SmartBrain.ClosuresBySourceName[shortSrc] < 32 then
                                table.insert(SmartBrain.ClosuresBySourceName[shortSrc], item)
                            end
                        end
                    end
                end)
            end
        end
    end
end

-- Recursively inspect closure prototypes, constants, and upvalues to reconstruct locked scripts
function SmartBrain.ReconstructFromClosures(scrInst, scrPath, className)
    SmartBrain.BuildGcClosureIndex()
    local safeScr = SafeCloneRef(scrInst)
    local closures = SmartBrain.ClosuresByScript[safeScr]
    if (not closures or #closures == 0) and scrInst then
        local okN, sName = pcall(function() return scrInst.Name end)
        if okN and sName and SmartBrain.ClosuresBySourceName[sName] then
            closures = SmartBrain.ClosuresBySourceName[sName]
        end
    end

    local lines = {}
    local foundRemotes = {}
    local foundServices = {}
    local foundStrings = {}
    local foundNumbers = {}
    local funcBlocks = {}
    local visitedFn = {}

    local function InspectClosure(fn, depth)
        if type(fn) ~= "function" or visitedFn[fn] or depth > 3 then
            return
        end
        visitedFn[fn] = true

        local fnName = "anonymous_" .. tostring(#funcBlocks + 1)
        local numParams = 0
        if type(SafeEnv.getinfo) == "function" then
            pcall(function()
                local info = SafeEnv.getinfo(fn)
                if info then
                    if type(info.name) == "string" and #info.name > 0 then
                        fnName = info.name
                    end
                    numParams = tonumber(info.numparams) or 0
                end
            end)
        end

        local localConsts = {}
        if type(SafeEnv.getconstants) == "function" then
            local okC, consts = pcall(SafeEnv.getconstants, fn)
            if okC and type(consts) == "table" then
                for _, c in ipairs(consts) do
                    local ct = type(c)
                    if ct == "string" and #c > 0 and #c <= 140 then
                        table.insert(localConsts, string.format("%q", c))
                        foundStrings[c] = true
                        if Cache.RemoteByName[c] then
                            foundRemotes[c] = true
                        end
                        if c == "Workspace" or c == "Players" or c == "ReplicatedStorage" or c == "TweenService"
                            or c == "RunService" or c == "UserInputService" or c == "Lighting" or c == "SoundService" then
                            foundServices[c] = true
                        end
                    elseif ct == "number" then
                        table.insert(localConsts, tostring(c))
                        foundNumbers[tostring(c)] = true
                    end
                end
            end
        end

        local upvalueHints = {}
        if type(SafeEnv.getupvalues) == "function" then
            local okU, ups = pcall(SafeEnv.getupvalues, fn)
            if okU and type(ups) == "table" then
                for uIdx, uVal in pairs(ups) do
                    local ut = typeof(uVal)
                    if ut == "Instance" then
                        local uPath = GetSafeFullName(uVal)
                        table.insert(upvalueHints, string.format("local upval_%s = game.%s -- (%s)", tostring(uIdx), uPath, uVal.ClassName))
                        if uVal:IsA("RemoteEvent") or uVal:IsA("RemoteFunction") then
                            foundRemotes[uVal.Name] = true
                        end
                    elseif ut == "number" or ut == "boolean" or ut == "string" then
                        table.insert(upvalueHints, string.format("local upval_%s = %s", tostring(uIdx), SafeSerializeValue(uVal, 0, {})))
                    end
                end
            end
        end

        local params = {}
        for p = 1, math.min(numParams, 8) do
            table.insert(params, "arg" .. tostring(p))
        end

        local fnBody = {
            string.format("local function %s(%s)", string.gsub(fnName, "[^%w_]", "_"), table.concat(params, ", "))
        }
        for _, uLine in ipairs(upvalueHints) do
            table.insert(fnBody, "    " .. uLine)
        end
        if #localConsts > 0 then
            table.insert(fnBody, "    -- Recovered Constants: " .. table.concat(localConsts, ", "))
        end
        table.insert(fnBody, "end")
        table.insert(funcBlocks, table.concat(fnBody, "\n"))

        if type(SafeEnv.getprotos) == "function" then
            local okP, protos = pcall(SafeEnv.getprotos, fn)
            if okP and type(protos) == "table" then
                for _, subFn in ipairs(protos) do
                    InspectClosure(subFn, depth + 1)
                end
            end
        end
    end

    if closures and #closures > 0 then
        for _, fn in ipairs(closures) do
            FrameScheduler.Checkpoint()
            InspectClosure(fn, 1)
        end
    end

    -- Also check direct getconstants / getprotos on scrInst if executor supports it
    if #funcBlocks == 0 and type(SafeEnv.getconstants) == "function" then
        local okC, consts = pcall(SafeEnv.getconstants, scrInst)
        if okC and type(consts) == "table" then
            for _, c in ipairs(consts) do
                if type(c) == "string" and #c > 0 and #c <= 140 then
                    foundStrings[c] = true
                    if Cache.RemoteByName[c] then
                        foundRemotes[c] = true
                    end
                end
            end
        end
    end

    if #funcBlocks == 0 and next(foundStrings) == nil then
        return nil
    end

    table.insert(lines, "-- ============================================================================")
    table.insert(lines, "-- [SMART BRAIN UNLOCKER] Reconstructed Locked/Protected Script")
    table.insert(lines, "-- ClassName: " .. tostring(className) .. " | Path: game." .. tostring(scrPath))
    table.insert(lines, "-- ============================================================================")
    for svcName in pairs(foundServices) do
        table.insert(lines, string.format('local %s = game:GetService("%s")', svcName, svcName))
    end
    for remName in pairs(foundRemotes) do
        local rList = Cache.RemoteByName[remName]
        if rList and rList[1] then
            table.insert(lines, string.format("local %s = game.%s", string.gsub(remName, "[^%w_]", "_"), rList[1].Path))
        end
    end
    table.insert(lines, "")
    for _, block in ipairs(funcBlocks) do
        table.insert(lines, block)
        table.insert(lines, "")
    end

    local strList = {}
    for s in pairs(foundStrings) do
        table.insert(strList, string.format("%q", s))
        if #strList >= 35 then break end
    end
    if #strList > 0 then
        table.insert(lines, "-- Extracted String Table: { " .. table.concat(strList, ", ") .. " }")
    end

    return table.concat(lines, "\n")
end

-- Find destination target for Teleporter / Portal parts using ObjectValue, CFrameValue, Vector3Value, Attributes, or Paired Names
function SmartBrain.FindTeleportDestination(partOrModel)
    if not partOrModel then return nil end

    -- 1. Check child Value objects (ObjectValue, CFrameValue, Vector3Value)
    local okCh, children = pcall(function() return partOrModel:GetChildren() end)
    if okCh and type(children) == "table" then
        for _, ch in ipairs(children) do
            local okV, res = pcall(function()
                if ch:IsA("ObjectValue") and ch.Value and ch.Value:IsA("BasePart") then
                    return { Type = "PART_PATH", Path = "game." .. GetSafeFullName(ch.Value) }
                elseif ch:IsA("ObjectValue") and ch.Value and ch.Value:IsA("Model") then
                    local p = ch.Value.PrimaryPart or ch.Value:FindFirstChildWhichIsA("BasePart", true)
                    if p then return { Type = "PART_PATH", Path = "game." .. GetSafeFullName(p) } end
                elseif ch:IsA("CFrameValue") then
                    local cf = ch.Value
                    return { Type = "CFRAME", CFrameStr = string.format("CFrame.new(%.3f, %.3f, %.3f)", cf.X, cf.Y + 3, cf.Z) }
                elseif ch:IsA("Vector3Value") then
                    local v = ch.Value
                    return { Type = "CFRAME", CFrameStr = string.format("CFrame.new(%.3f, %.3f, %.3f)", v.X, v.Y + 3, v.Z) }
                end
                return nil
            end)
            if okV and res then return res end
        end
    end

    -- 2. Check Attributes (Destination, Target, TeleportTo, Exit)
    local okAttr, attrs = pcall(function() return partOrModel:GetAttributes() end)
    if okAttr and type(attrs) == "table" then
        for k, v in pairs(attrs) do
            local lk = string.lower(tostring(k))
            if string.find(lk, "dest") or string.find(lk, "target") or string.find(lk, "teleport") or string.find(lk, "exit") then
                if typeof(v) == "Vector3" then
                    return { Type = "CFRAME", CFrameStr = string.format("CFrame.new(%.3f, %.3f, %.3f)", v.X, v.Y + 3, v.Z) }
                elseif typeof(v) == "CFrame" then
                    return { Type = "CFRAME", CFrameStr = string.format("CFrame.new(%.3f, %.3f, %.3f)", v.X, v.Y + 3, v.Z) }
                end
            end
        end
    end

    -- 3. Check sibling/parent paired destination (e.g., Portal1 -> Portal2, PadA -> PadB, Entrance -> Exit)
    local parent = nil
    pcall(function() parent = partOrModel.Parent end)
    if parent then
        local myName = ""
        pcall(function() myName = partOrModel.Name end)
        local candidateNames = {}
        local baseNum = string.match(myName, "^(.-)1$")
        if baseNum then table.insert(candidateNames, baseNum .. "2") end
        local baseA = string.match(myName, "^(.-)[Aa]$")
        if baseA then table.insert(candidateNames, baseA .. "B") end
        if string.find(string.lower(myName), "entrance") then
            table.insert(candidateNames, (string.gsub(myName, "[Ee]ntrance", "Exit")))
        end
        table.insert(candidateNames, "Destination")
        table.insert(candidateNames, "Target")
        table.insert(candidateNames, "Exit")

        for _, candName in ipairs(candidateNames) do
            local found = parent:FindFirstChild(candName)
            if found and found ~= partOrModel then
                local destPart = found:IsA("BasePart") and found or found:FindFirstChildWhichIsA("BasePart", true)
                if destPart then
                    return { Type = "PART_PATH", Path = "game." .. GetSafeFullName(destPart) }
                end
            end
        end
    end

    return nil
end

-- Behavioral Purpose Replicator: generates complete runnable Luau scripts matching the original object's role
function SmartBrain.SynthesizeBehaviorForObject(inst, lockedScriptEntry)
    if not Config.SmartBrainBehaviorClone or not inst then
        return nil
    end

    local okInfo, instName, className, fullPath = pcall(function()
        return inst.Name, inst.ClassName, GetSafeFullName(inst)
    end)
    if not okInfo or not instName or not className then
        return nil
    end

    local lowerName = string.lower(instName)
    local parentName = ""
    pcall(function()
        if inst.Parent then parentName = string.lower(inst.Parent.Name) end
    end)
    local combined = lowerName .. " " .. parentName

    -- Collect Tags & Attributes context
    local tagSet = {}
    pcall(function()
        for _, t in ipairs(inst:GetTags()) do
            tagSet[string.lower(t)] = true
            combined = combined .. " " .. string.lower(t)
        end
    end)

    local attrs = {}
    pcall(function() attrs = inst:GetAttributes() or {} end)

    local hasPrompt = false
    local hasClick = false
    local hasSeat = false
    local numberVal = nil
    pcall(function()
        hasPrompt = (inst:FindFirstChildWhichIsA("ProximityPrompt", true) ~= nil)
        hasClick = (inst:FindFirstChildWhichIsA("ClickDetector", true) ~= nil)
        hasSeat = (inst:IsA("Seat") or inst:IsA("VehicleSeat") or inst:FindFirstChildWhichIsA("Seat", true) ~= nil)
        local nv = inst:FindFirstChildWhichIsA("NumberValue") or inst:FindFirstChildWhichIsA("IntValue")
        if nv then numberVal = nv.Value end
    end)

    local headerComment = table.concat({
        "-- ============================================================================",
        "-- [SMART BRAIN AUTO-REPLICATOR] Cloned Functional Behavior",
        "-- Target: game." .. fullPath .. " (" .. className .. ")",
        lockedScriptEntry and ("-- Replicated From Locked Script: " .. lockedScriptEntry.Name) or "-- Synthesized From Map Object Properties & Structure",
        "-- ============================================================================"
    }, "\n")

    -- 1. TELEPORTER / PORTAL / STAGE WARP
    if string.find(combined, "teleport") or string.find(combined, "portal") or string.find(combined, "warp")
        or tagSet["teleporter"] or tagSet["portal"] then
        local dest = SmartBrain.FindTeleportDestination(inst)
        SmartBrain.DetectedSystems.Teleporters = SmartBrain.DetectedSystems.Teleporters + 1
        local destResolveCode
        if dest and dest.Type == "PART_PATH" then
            destResolveCode = string.format("local targetPart = %s\n        local destCf = targetPart and (targetPart.CFrame * CFrame.new(0, 3.5, 0))", dest.Path)
        elseif dest and dest.Type == "CFRAME" then
            destResolveCode = string.format("local destCf = %s", dest.CFrameStr)
        else
            destResolveCode = "local destPart = obj.Parent and (obj.Parent:FindFirstChild('Destination') or obj.Parent:FindFirstChild('Exit'))\n        local destCf = (destPart and destPart:IsA('BasePart')) and (destPart.CFrame * CFrame.new(0, 3.5, 0)) or (root.CFrame * CFrame.new(0, 25, 0))"
        end

        return headerComment .. "\n" .. string.format([[
local Players = game:GetService("Players")
local obj = script.Parent
local debounce = {}

local function teleportCharacter(character)
    if not character then return end
    local plr = Players:GetPlayerFromCharacter(character)
    if not plr or debounce[plr] then return end
    local root = character:FindFirstChild("HumanoidRootPart")
    if not root then return end

    debounce[plr] = true
    %s
    if destCf then
        root.AssemblyLinearVelocity = Vector3.zero
        character:PivotTo(destCf)
        local snd = obj:FindFirstChildWhichIsA("Sound", true)
        if snd then snd:Play() end
    end
    task.delay(0.75, function()
        debounce[plr] = nil
    end)
end

local prompt = obj:FindFirstChildWhichIsA("ProximityPrompt", true)
local click = obj:FindFirstChildWhichIsA("ClickDetector", true)
if prompt then
    prompt.Triggered:Connect(function(plr)
        teleportCharacter(plr.Character)
    end)
elseif click then
    click.MouseClick:Connect(function(plr)
        teleportCharacter(plr.Character)
    end)
else
    local touchPart = obj:IsA("BasePart") and obj or obj:FindFirstChildWhichIsA("BasePart", true)
    if touchPart then
        touchPart.Touched:Connect(function(hit)
            teleportCharacter(hit.Parent)
        end)
    end
end]], destResolveCode)
    end

    -- 2. KILLBRICK / LAVA / DAMAGE / HEAL PAD
    if string.find(combined, "kill") or string.find(combined, "lava") or string.find(combined, "dead")
        or string.find(combined, "death") or string.find(combined, "acid") or string.find(combined, "spike")
        or string.find(combined, "laser") or string.find(combined, "damage") or string.find(combined, "hurt")
        or tagSet["killbrick"] or tagSet["lava"] or tagSet["damage"] then
        SmartBrain.DetectedSystems.KillBricks = SmartBrain.DetectedSystems.KillBricks + 1
        local dmgAmount = tonumber(attrs.Damage or numberVal) or 100
        local isInstantKill = (dmgAmount >= 100) or string.find(combined, "kill") or string.find(combined, "lava")
        return headerComment .. "\n" .. string.format([[
local Players = game:GetService("Players")
local obj = script.Parent
local touchPart = obj:IsA("BasePart") and obj or obj:FindFirstChildWhichIsA("BasePart", true)
local debounce = {}

if touchPart then
    touchPart.Touched:Connect(function(hit)
        local char = hit.Parent
        local hum = char and char:FindFirstChildOfClass("Humanoid")
        if not hum or hum.Health <= 0 or debounce[char] then return end
        debounce[char] = true
        if %s then
            hum.Health = 0
        else
            hum:TakeDamage(%d)
        end
        task.delay(0.35, function()
            debounce[char] = nil
        end)
    end)
end]], tostring(isInstantKill), math.floor(dmgAmount))
    end

    if string.find(combined, "heal") or string.find(combined, "medkit") or string.find(combined, "regen") or tagSet["heal"] then
        local healAmt = tonumber(attrs.Heal or numberVal) or 25
        return headerComment .. "\n" .. string.format([[
local obj = script.Parent
local touchPart = obj:IsA("BasePart") and obj or obj:FindFirstChildWhichIsA("BasePart", true)
local debounce = {}

if touchPart then
    touchPart.Touched:Connect(function(hit)
        local char = hit.Parent
        local hum = char and char:FindFirstChildOfClass("Humanoid")
        if not hum or hum.Health <= 0 or hum.Health >= hum.MaxHealth or debounce[char] then return end
        debounce[char] = true
        hum.Health = math.min(hum.MaxHealth, hum.Health + %d)
        local snd = obj:FindFirstChildWhichIsA("Sound", true)
        if snd then snd:Play() end
        task.delay(0.5, function()
            debounce[char] = nil
        end)
    end)
end]], math.floor(healAmt))
    end

    -- 3. CONVEYOR / SPEED BOOST / JUMP PAD
    if string.find(combined, "conveyor") or tagSet["conveyor"] then
        SmartBrain.DetectedSystems.Conveyors = SmartBrain.DetectedSystems.Conveyors + 1
        local beltSpeed = tonumber(attrs.Speed or numberVal) or 22
        return headerComment .. "\n" .. string.format([[
local obj = script.Parent
local belt = obj:IsA("BasePart") and obj or obj:FindFirstChildWhichIsA("BasePart", true)
if belt then
    belt.Anchored = true
    belt.AssemblyLinearVelocity = belt.CFrame.LookVector * %d
    belt:GetPropertyChangedSignal("CFrame"):Connect(function()
        belt.AssemblyLinearVelocity = belt.CFrame.LookVector * %d
    end)
end]], math.floor(beltSpeed), math.floor(beltSpeed))
    end

    if string.find(combined, "speed") or string.find(combined, "boost") or string.find(combined, "jump")
        or string.find(combined, "trampoline") or string.find(combined, "bounce") then
        local isJump = string.find(combined, "jump") or string.find(combined, "trampoline") or string.find(combined, "bounce")
        local power = tonumber(attrs.Power or attrs.Speed or numberVal) or (isJump and 95 or 48)
        return headerComment .. "\n" .. string.format([[
local obj = script.Parent
local pad = obj:IsA("BasePart") and obj or obj:FindFirstChildWhichIsA("BasePart", true)
local debounce = {}

if pad then
    pad.Touched:Connect(function(hit)
        local char = hit.Parent
        local hum = char and char:FindFirstChildOfClass("Humanoid")
        local root = char and char:FindFirstChild("HumanoidRootPart")
        if not hum or not root or debounce[char] then return end
        debounce[char] = true
        if %s then
            local vel = root.AssemblyLinearVelocity
            root.AssemblyLinearVelocity = Vector3.new(vel.X, %d, vel.Z)
        else
            local origSpeed = hum.WalkSpeed
            hum.WalkSpeed = %d
            task.delay(4, function()
                if hum and hum.Parent then hum.WalkSpeed = origSpeed end
            end)
        end
        local snd = obj:FindFirstChildWhichIsA("Sound", true)
        if snd then snd:Play() end
        task.delay(0.4, function() debounce[char] = nil end)
    end)
end]], tostring(isJump ~= nil), math.floor(power), math.floor(power))
    end

    -- 4. CHECKPOINT / OBBY STAGE SYSTEM
    if string.find(combined, "checkpoint") or string.find(combined, "stage") or inst:IsA("SpawnLocation") or tagSet["checkpoint"] then
        SmartBrain.DetectedSystems.HasLeaderstats = true
        SmartBrain.DetectedSystems.HasStages = true
        SmartBrain.DetectedSystems.Checkpoints = SmartBrain.DetectedSystems.Checkpoints + 1
        local stageNum = tonumber(attrs.Stage or numberVal or string.match(instName, "(%d+)")) or 1
        return headerComment .. "\n" .. string.format([[
local Players = game:GetService("Players")
local obj = script.Parent
local pad = obj:IsA("BasePart") and obj or obj:FindFirstChildWhichIsA("BasePart", true)
local STAGE_NUM = %d

if pad then
    pad.Touched:Connect(function(hit)
        local plr = Players:GetPlayerFromCharacter(hit.Parent)
        if not plr then return end
        if pad:IsA("SpawnLocation") then
            plr.RespawnLocation = pad
        end
        local ls = plr:FindFirstChild("leaderstats")
        local st = ls and ls:FindFirstChild("Stage")
        if st and st:IsA("IntValue") and st.Value < STAGE_NUM then
            st.Value = STAGE_NUM
            local snd = obj:FindFirstChildWhichIsA("Sound", true)
            if snd then snd:Play() end
        end
    end)
end]], math.floor(stageNum))
    end

    -- 5. COIN / CASH / GEM / COLLECTIBLE PICKUP
    if string.find(combined, "coin") or string.find(combined, "cash") or string.find(combined, "money")
        or string.find(combined, "gem") or string.find(combined, "crystal") or string.find(combined, "collect")
        or tagSet["coin"] or tagSet["collectible"] then
        SmartBrain.DetectedSystems.HasLeaderstats = true
        SmartBrain.DetectedSystems.HasCoins = true
        SmartBrain.DetectedSystems.Collectibles = SmartBrain.DetectedSystems.Collectibles + 1
        local reward = tonumber(attrs.Value or attrs.Reward or numberVal) or 10
        return headerComment .. "\n" .. string.format([[
local Players = game:GetService("Players")
local obj = script.Parent
local part = obj:IsA("BasePart") and obj or obj:FindFirstChildWhichIsA("BasePart", true)
local active = true

if part then
    part.Touched:Connect(function(hit)
        if not active then return end
        local plr = Players:GetPlayerFromCharacter(hit.Parent)
        if not plr then return end
        active = false
        local ls = plr:FindFirstChild("leaderstats")
        local cash = ls and (ls:FindFirstChild("Cash") or ls:FindFirstChild("Coins"))
        if cash and cash:IsA("IntValue") then
            cash.Value = cash.Value + %d
        end
        local snd = obj:FindFirstChildWhichIsA("Sound", true)
        if snd then snd:Play() end
        local origTrans = part.Transparency
        part.Transparency = 1
        part.CanCollide = false
        task.delay(5, function()
            if part and part.Parent then
                part.Transparency = origTrans
                part.CanCollide = true
                active = true
            end
        end)
    end)
end]], math.floor(reward))
    end

    -- 6. INTERACTIVE DOOR / GATE / BRIDGE / ELEVATOR / SPINNER
    if string.find(combined, "door") or string.find(combined, "gate") or string.find(combined, "bridge")
        or string.find(combined, "elevator") or string.find(combined, "lift") or string.find(combined, "spinner")
        or tagSet["door"] or tagSet["gate"] then
        SmartBrain.DetectedSystems.Doors = SmartBrain.DetectedSystems.Doors + 1
        local isSpinner = string.find(combined, "spinner") ~= nil
        local isElevator = string.find(combined, "elevator") ~= nil or string.find(combined, "lift") ~= nil
        if isSpinner then
            return headerComment .. "\n" .. [[
local RunService = game:GetService("RunService")
local obj = script.Parent
local part = obj:IsA("BasePart") and obj or obj:FindFirstChildWhichIsA("BasePart", true)
if part then
    part.Anchored = true
    RunService.Heartbeat:Connect(function(dt)
        if part and part.Parent then
            part.CFrame = part.CFrame * CFrame.Angles(0, math.rad(90) * dt, 0)
        end
    end)
end]]
        elseif isElevator then
            return headerComment .. "\n" .. [[
local TweenService = game:GetService("TweenService")
local obj = script.Parent
local platform = obj:IsA("BasePart") and obj or obj:FindFirstChildWhichIsA("BasePart", true)
if platform then
    platform.Anchored = true
    local startCf = platform.CFrame
    local endCf = startCf * CFrame.new(0, 24, 0)
    local info = TweenInfo.new(3.5, Enum.EasingStyle.Sine, Enum.EasingDirection.InOut)
    task.spawn(function()
        while platform and platform.Parent do
            TweenService:Create(platform, info, { CFrame = endCf }):Play()
            task.wait(4.5)
            TweenService:Create(platform, info, { CFrame = startCf }):Play()
            task.wait(4.5)
        end
    end)
end]]
        else
            return headerComment .. "\n" .. [[
local obj = script.Parent
local isOpen = false
local busy = false

local function setDoorState(openState)
    if busy then return end
    busy = true
    isOpen = openState
    for _, p in ipairs(obj:IsA("BasePart") and {obj} or obj:GetDescendants()) do
        if p:IsA("BasePart") then
            p.CanCollide = not isOpen
            p.Transparency = isOpen and 0.65 or 0
        end
    end
    local snd = obj:FindFirstChildWhichIsA("Sound", true)
    if snd then snd:Play() end
    task.wait(0.25)
    busy = false
end

local prompt = obj:FindFirstChildWhichIsA("ProximityPrompt", true)
local click = obj:FindFirstChildWhichIsA("ClickDetector", true)
if prompt then
    prompt.Triggered:Connect(function()
        setDoorState(not isOpen)
    end)
elseif click then
    click.MouseClick:Connect(function()
        setDoorState(not isOpen)
    end)
else
    local part = obj:IsA("BasePart") and obj or obj:FindFirstChildWhichIsA("BasePart", true)
    if part then
        part.Touched:Connect(function(hit)
            if hit.Parent and hit.Parent:FindFirstChildOfClass("Humanoid") and not isOpen then
                setDoorState(true)
                task.delay(3, function() setDoorState(false) end)
            end
        end)
    end
end]]
        end
    end

    -- 7. TOOL / WEAPON GIVER OR TOOL ACTIVATION
    if inst:IsA("Tool") or string.find(combined, "giver") or string.find(combined, "weapon")
        or string.find(combined, "sword") or string.find(combined, "shop") then
        SmartBrain.DetectedSystems.ToolGivers = SmartBrain.DetectedSystems.ToolGivers + 1
        if inst:IsA("Tool") then
            return headerComment .. "\n" .. [[
local tool = script.Parent
if tool and tool:IsA("Tool") then
    local cooldown = false
    tool.Activated:Connect(function()
        if cooldown then return end
        cooldown = true
        local snd = tool:FindFirstChildWhichIsA("Sound", true)
        if snd then snd:Play() end
        task.delay(0.4, function() cooldown = false end)
    end)
end]]
        else
            return headerComment .. "\n" .. [[
local Players = game:GetService("Players")
local obj = script.Parent
local debounce = {}

local function giveToolToPlayer(plr)
    if not plr or debounce[plr] then return end
    local toolTemplate = obj:FindFirstChildWhichIsA("Tool", true)
    if not toolTemplate then return end
    debounce[plr] = true
    local bp = plr:FindFirstChildOfClass("Backpack")
    if bp and not bp:FindFirstChild(toolTemplate.Name) then
        local clone = toolTemplate:Clone()
        clone.Parent = bp
    end
    task.delay(1.0, function() debounce[plr] = nil end)
end

local prompt = obj:FindFirstChildWhichIsA("ProximityPrompt", true)
local click = obj:FindFirstChildWhichIsA("ClickDetector", true)
if prompt then
    prompt.Triggered:Connect(giveToolToPlayer)
elseif click then
    click.MouseClick:Connect(giveToolToPlayer)
else
    local part = obj:IsA("BasePart") and obj or obj:FindFirstChildWhichIsA("BasePart", true)
    if part then
        part.Touched:Connect(function(hit)
            giveToolToPlayer(Players:GetPlayerFromCharacter(hit.Parent))
        end)
    end
end]]
        end
    end

    -- 8. GENERIC INTERACTIVE / LIGHT / SOUND / SEAT CONTROLLER (when a locked script existed on the object)
    if lockedScriptEntry or hasPrompt or hasClick or hasSeat then
        return headerComment .. "\n" .. [[
local obj = script.Parent
local toggled = false

local function onInteract(player)
    toggled = not toggled
    for _, d in ipairs(obj:GetDescendants()) do
        if d:IsA("Light") then
            d.Enabled = toggled
        elseif d:IsA("ParticleEmitter") or d:IsA("Fire") or d:IsA("Smoke") then
            d.Enabled = toggled
        end
    end
    local snd = obj:FindFirstChildWhichIsA("Sound", true)
    if snd then snd:Play() end
end

local prompt = obj:FindFirstChildWhichIsA("ProximityPrompt", true)
local click = obj:FindFirstChildWhichIsA("ClickDetector", true)
if prompt then
    prompt.Triggered:Connect(onInteract)
elseif click then
    click.MouseClick:Connect(onInteract)
end]]
    end

    return nil
end

-- ============================================================================
-- 7. PASS 1: FULL-MAP SCRIPT & MODULE DISCOVERY + SMART BRAIN UNLOCKER
-- ============================================================================
local function DecompileSingleScriptSafe(rawScrInst)
    local scrInst = SafeCloneRef(rawScrInst)
    if Cache.Scripts[scrInst] then
        State.Stats.ScriptsCached = State.Stats.ScriptsCached + 1
        return Cache.Scripts[scrInst]
    end

    local path = GetSafeFullName(scrInst)
    local className = "Script"
    local scrName = "Script"
    pcall(function()
        className = scrInst.ClassName
        scrName = scrInst.Name
    end)

    local sourceText = nil
    local wasDecompiled = false
    local unlockedByBrain = false

    -- 1. Try reading .Source directly if accessible
    local okDirect, directSrc = pcall(function()
        return scrInst.Source
    end)
    if okDirect and type(directSrc) == "string" and #directSrc > 0 then
        sourceText = directSrc
        wasDecompiled = true
    end

    -- 2. Try executor decompile() inside Watchdog so it NEVER freezes or gets stuck
    if not sourceText and type(SafeEnv.decompile) == "function" then
        local okDecomp, decompRes = RunWithWatchdog(Config.WatchdogTimeout, SafeEnv.decompile, scrInst)
        if okDecomp and type(decompRes) == "string" and #decompRes > 0 then
            sourceText = decompRes
            wasDecompiled = true
        elseif decompRes == "WatchdogTimeout" then
            AddLog("WARN", "[Pass 1 Watchdog] Skipped slow decompile (> " .. tostring(Config.WatchdogTimeout) .. "s): " .. path)
        end
    end

    -- 3. Smart Auto-Brain Unlocker: Reconstruct from GC Closures, Prototypes, Constants & Upvalues
    if not sourceText and Config.SmartBrainAutoUnlock then
        local okBrain, brainSrc = SafeCall(SmartBrain.ReconstructFromClosures, scrInst, path, className)
        if okBrain and type(brainSrc) == "string" and #brainSrc > 0 then
            sourceText = brainSrc
            wasDecompiled = true
            unlockedByBrain = true
            State.Stats.ScriptsUnlockedByBrain = State.Stats.ScriptsUnlockedByBrain + 1
        end
    end

    -- 4. Smart Auto-Brain Behavioral Purpose Cloner (Meniru kegunaan script asli untuk Part/Object dalam map)
    if not sourceText and Config.SmartBrainBehaviorClone then
        local parentInst = nil
        pcall(function() parentInst = scrInst.Parent end)
        if parentInst then
            local okClone, clonedBehaviorSrc = SafeCall(SmartBrain.SynthesizeBehaviorForObject, parentInst, { Name = scrName, Path = path, ClassName = className })
            if okClone and type(clonedBehaviorSrc) == "string" and #clonedBehaviorSrc > 0 then
                sourceText = clonedBehaviorSrc
                wasDecompiled = true
                unlockedByBrain = true
                State.Stats.ScriptsUnlockedByBrain = State.Stats.ScriptsUnlockedByBrain + 1
                State.Stats.BehaviorsReplicated = State.Stats.BehaviorsReplicated + 1
            end
        end
    end

    -- 5. Fallback metadata header if script is completely empty/inert
    if not sourceText then
        local constPreview = {}
        if type(SafeEnv.getconstants) == "function" then
            local okConst, consts = pcall(SafeEnv.getconstants, scrInst)
            if okConst and type(consts) == "table" then
                for i = 1, math.min(#consts, 20) do
                    if type(consts[i]) == "string" then
                        table.insert(constPreview, string.format("%q", string.sub(consts[i], 1, 60)))
                    end
                end
            end
        end
        sourceText = table.concat({
            "-- [Pass 1 Preserved Script]",
            "-- ClassName: " .. className,
            "-- Path: game." .. path,
            "-- Constants: " .. (#constPreview > 0 and table.concat(constPreview, ", ") or "None"),
        }, "\n")
    end

    local entry = {
        Instance = scrInst,
        Name = scrName,
        Path = path,
        ClassName = className,
        Source = sourceText,
        Decompiled = wasDecompiled,
        UnlockedByBrain = unlockedByBrain,
        RemotesUsed = {},
        Requires = {}
    }

    Cache.Scripts[scrInst] = entry
    table.insert(Cache.ScriptList, entry)
    if wasDecompiled then
        State.Stats.ScriptsDecompiled = State.Stats.ScriptsDecompiled + 1
    end
    return entry
end

local function RunPass1()
    State.ActivePass = 1
    State.PassStatus[1].Status = "Running"
    FrameScheduler.ReportProgress(1, 0, 1, "Collecting map services & Smart Brain index...", true)
    AddLog("INFO", "Starting Pass 1: Full-Map Script Inspection + Smart Auto-Brain Unlocker...")

    local services = CollectTargetServices()
    local scriptQueue = {}
    local seenScripts = setmetatable({}, { __mode = "k" })

    for sIdx, svcInfo in ipairs(services) do
        FrameScheduler.Checkpoint()
        FrameScheduler.ReportProgress(1, sIdx, #services, "Indexing " .. svcInfo.Name .. "...", false)
        local desc = SafeGetDescendantsYielded(svcInfo.Instance, 1, "Scanning " .. svcInfo.Name .. " ")
        for i = 1, #desc do
            local obj = desc[i]
            local okClass, isScript = pcall(function()
                return obj:IsA("LocalScript") or obj:IsA("ModuleScript") or obj:IsA("Script")
            end)
            if okClass and isScript then
                local sRef = SafeCloneRef(obj)
                if not seenScripts[sRef] then
                    seenScripts[sRef] = true
                    table.insert(scriptQueue, sRef)
                end
            end
            if (i % 150) == 0 then
                FrameScheduler.Checkpoint()
            end
        end
    end

    -- Also scan nil-parented scripts/modules if executor supports getnilinstances()
    if Config.IncludeNilInstances and type(SafeEnv.getnilinstances) == "function" then
        local okNil, nilObjs = pcall(SafeEnv.getnilinstances)
        if okNil and type(nilObjs) == "table" then
            for i = 1, #nilObjs do
                local obj = nilObjs[i]
                local okClass, isScript = pcall(function()
                    return obj:IsA("LocalScript") or obj:IsA("ModuleScript") or obj:IsA("Script")
                end)
                if okClass and isScript then
                    local sRef = SafeCloneRef(obj)
                    if not seenScripts[sRef] then
                        seenScripts[sRef] = true
                        table.insert(scriptQueue, sRef)
                    end
                end
                if (i % 200) == 0 then
                    FrameScheduler.Checkpoint()
                end
            end
        end
    end

    local totalScripts = #scriptQueue
    if totalScripts == 0 then
        State.PassStatus[1].Status = "Completed"
        FrameScheduler.ReportProgress(1, 1, 1, "No scripts found in scope.", true)
        AddLog("INFO", "Pass 1 complete: 0 scripts in selected services.")
        return
    end

    for idx = 1, totalScripts do
        FrameScheduler.Checkpoint()
        local scr = scriptQueue[idx]
        local scrName = "Unknown"
        pcall(function() scrName = scr.Name end)
        FrameScheduler.ReportProgress(1, idx, totalScripts, string.format("Reading/Unlocking [%d/%d]: %s", idx, totalScripts, scrName), false)
        DecompileSingleScriptSafe(scr)
    end

    State.PassStatus[1].Status = "Completed"
    FrameScheduler.ReportProgress(
        1,
        totalScripts,
        totalScripts,
        string.format("Done (%d read, %d unlocked by Brain)", State.Stats.ScriptsDecompiled, State.Stats.ScriptsUnlockedByBrain),
        true
    )
    AddLog("INFO", string.format("Pass 1 finished: %d/%d scripts read (%d locked scripts unlocked/cloned by Smart Brain).", State.Stats.ScriptsDecompiled, totalScripts, State.Stats.ScriptsUnlockedByBrain))
end

-- ============================================================================
-- 8. PASS 2: STEALTH REMOTE COPY & BIDIRECTIONAL API MAPPER (HONEYPOT-SAFE)
-- ============================================================================
local function RegisterRemoteInstance(rawRemoteInst)
    local remoteInst = SafeCloneRef(rawRemoteInst)
    if Cache.RemoteMap[remoteInst] then
        return Cache.RemoteMap[remoteInst]
    end

    local rName = "Remote"
    local rClass = "RemoteEvent"
    local parentPath = "game"
    pcall(function()
        rName = remoteInst.Name
        rClass = remoteInst.ClassName
        parentPath = GetSafeFullName(remoteInst.Parent)
    end)

    local rPath = GetSafeFullName(remoteInst)
    local isTrap, trapKw = false, nil
    if Config.HoneypotFilter then
        isTrap, trapKw = ClassifyRemoteSecurity(rName, rPath)
        if isTrap then
            State.Stats.HoneypotsQuarantined = State.Stats.HoneypotsQuarantined + 1
        end
    end

    local entry = {
        Instance = remoteInst,
        Name = rName,
        Path = rPath,
        ClassName = rClass,
        ParentPath = parentPath,
        IsHoneypot = isTrap,
        TrapReason = trapKw,
        Callers = {},
        Listeners = {},
        PayloadMeta = Cache.CapturedPayloads[rPath],
        SynthesizedCode = ""
    }

    Cache.RemoteMap[remoteInst] = entry
    table.insert(State.MappedRemotes, entry)

    if not Cache.RemoteByName[rName] then
        Cache.RemoteByName[rName] = {}
    end
    table.insert(Cache.RemoteByName[rName], entry)
    State.Stats.RemotesMapped = State.Stats.RemotesMapped + 1
    return entry
end

-- Chunked Static Analyzer: Scans script text in 4KB slices so huge 50,000-line scripts NEVER freeze
local function AnalyzeScriptRemotesChunked(scrEntry)
    local src = scrEntry.Source
    if type(src) ~= "string" or #src == 0 then return end

    local len = #src
    local chunkSize = 4096
    local pos = 1

    while pos <= len do
        FrameScheduler.Checkpoint()
        local slice = string.sub(src, pos, math.min(len, pos + chunkSize + 128))
        pos = pos + chunkSize

        -- Match remote calls: RemoteName:FireServer(...) / RemoteName:InvokeServer(...)
        for remoteIdent, method in string.gmatch(slice, "([%w_]+)%s*:%s*(FireServer|InvokeServer|Fire|Invoke)") do
            scrEntry.RemotesUsed[remoteIdent] = method
            local matches = Cache.RemoteByName[remoteIdent]
            if matches then
                for _, rEntry in ipairs(matches) do
                    rEntry.Callers[scrEntry.Path] = method
                end
            end
        end

        -- Match client listeners: RemoteName.OnClientEvent / RemoteName.OnClientInvoke
        for remoteIdent, hookType in string.gmatch(slice, "([%w_]+)%s*%.%s*(OnClientEvent|OnClientInvoke)") do
            scrEntry.RemotesUsed[remoteIdent] = hookType
            local matches = Cache.RemoteByName[remoteIdent]
            if matches then
                for _, rEntry in ipairs(matches) do
                    rEntry.Listeners[scrEntry.Path] = hookType
                end
            end
        end

        -- Match require(...) module dependencies without calling blocking require()
        for reqTarget in string.gmatch(slice, "require%s*%(([^%)]+)%)") do
            local cleanReq = string.gsub(reqTarget, "%s+", "")
            if #cleanReq > 0 and #cleanReq <= 120 then
                scrEntry.Requires[cleanReq] = true
            end
        end
    end
end

local function RunPass2()
    State.ActivePass = 2
    State.PassStatus[2].Status = "Running"
    FrameScheduler.ReportProgress(2, 0, 1, "Stealth-mapping full-map Remotes & APIs...", true)
    AddLog("INFO", "Starting Pass 2: Stealth Full-Map Remote Copy & Honeypot-Filtered API Mapping...")

    if #Cache.ScriptList == 0 then
        AddLog("INFO", "[Pass 2] Populating script cache first...")
        RunPass1()
        State.ActivePass = 2
        State.PassStatus[2].Status = "Running"
    end

    -- Step 2A: Discover all RemoteEvent / RemoteFunction / Bindable instances across the entire map
    local services = CollectTargetServices()
    local totalSvc = #services
    for sIdx, svcInfo in ipairs(services) do
        FrameScheduler.Checkpoint()
        FrameScheduler.ReportProgress(2, sIdx, totalSvc * 2, "Scanning Remotes in " .. svcInfo.Name .. "...", false)
        local desc = SafeGetDescendantsYielded(svcInfo.Instance, nil)
        for i = 1, #desc do
            local obj = desc[i]
            local okClass, isRemoteObj = pcall(function()
                return obj:IsA("RemoteEvent")
                    or obj:IsA("RemoteFunction")
                    or obj:IsA("UnreliableRemoteEvent")
                    or obj:IsA("BindableEvent")
                    or obj:IsA("BindableFunction")
            end)
            if okClass and isRemoteObj then
                RegisterRemoteInstance(obj)
            end
            if (i % 150) == 0 then
                FrameScheduler.Checkpoint()
            end
        end
    end

    -- Also check getnilinstances for hidden Remotes
    if Config.IncludeNilInstances and type(SafeEnv.getnilinstances) == "function" then
        local okNil, nilObjs = pcall(SafeEnv.getnilinstances)
        if okNil and type(nilObjs) == "table" then
            for i = 1, #nilObjs do
                local obj = nilObjs[i]
                local okClass, isRemoteObj = pcall(function()
                    return obj:IsA("RemoteEvent")
                        or obj:IsA("RemoteFunction")
                        or obj:IsA("UnreliableRemoteEvent")
                end)
                if okClass and isRemoteObj then
                    RegisterRemoteInstance(obj)
                end
                if (i % 200) == 0 then
                    FrameScheduler.Checkpoint()
                end
            end
        end
    end

    -- Step 2B: Bidirectional Cross-Reference against Cached Scripts (Chunked & Yielded)
    local totalScripts = #Cache.ScriptList
    for idx = 1, totalScripts do
        FrameScheduler.Checkpoint()
        local scrEntry = Cache.ScriptList[idx]
        FrameScheduler.ReportProgress(
            2,
            totalSvc + idx,
            totalSvc + math.max(totalScripts, 1),
            string.format("Mapping API [%d/%d]: %s (%d Remotes, %d Traps Isolated)", idx, totalScripts, scrEntry.Name, State.Stats.RemotesMapped, State.Stats.HoneypotsQuarantined),
            false
        )
        AnalyzeScriptRemotesChunked(scrEntry)
    end

    -- Step 2C: Sync any live captured payloads into mapped remote entries
    for _, rEntry in ipairs(State.MappedRemotes) do
        if Cache.CapturedPayloads[rEntry.Path] then
            rEntry.PayloadMeta = Cache.CapturedPayloads[rEntry.Path]
        end
        FrameScheduler.Checkpoint()
    end

    State.PassStatus[2].Status = "Completed"
    FrameScheduler.ReportProgress(
        2,
        1,
        1,
        string.format("Mapped %d Remotes (%d Traps Quarantined)", State.Stats.RemotesMapped, State.Stats.HoneypotsQuarantined),
        true
    )
    AddLog("INFO", string.format("Pass 2 finished: %d Remotes mapped, %d anti-cheat/honeypot remotes quarantined.", State.Stats.RemotesMapped, State.Stats.HoneypotsQuarantined))
end

-- ============================================================================
-- 9. PASS 3: SMART BRAIN SERVER SCRIPT SYNTHESIS & BEHAVIOR REPLICATION
-- ============================================================================
local function BuildServerHandlerForRemote(rEntry)
    if rEntry.IsHoneypot then
        return table.concat({
            "-- [Pass 3 Anti-Detect Quarantine Notice]",
            "-- Target Remote: game." .. rEntry.Path .. " (" .. rEntry.ClassName .. ")",
            "-- Status: QUARANTINED (Suspected Anti-Cheat / Honeypot Trap keyword: " .. tostring(rEntry.TrapReason) .. ")",
            "-- Server handler intentionally neutralized to protect map export."
        }, "\n")
    end

    local paramList = "player, ..."
    local typeHints = {}
    local pMeta = rEntry.PayloadMeta or Cache.CapturedPayloads[rEntry.Path]

    if pMeta and type(pMeta.LastArgTypes) == "table" and #pMeta.LastArgTypes > 0 then
        local names = { "player" }
        for idx, tName in ipairs(pMeta.LastArgTypes) do
            local cleanType = string.gsub(tostring(tName), "[^%w_]", "")
            table.insert(names, "arg" .. tostring(idx) .. "_" .. cleanType)
            table.insert(typeHints, string.format("--   arg%d: %s", idx, tostring(tName)))
        end
        paramList = table.concat(names, ", ")
    end

    local callerList = {}
    for callerPath, method in pairs(rEntry.Callers) do
        table.insert(callerList, string.format("--   Caller: game.%s (:%s)", callerPath, method))
    end
    if #callerList == 0 then
        table.insert(callerList, "--   Caller: Dynamic / Unreferenced in static scan")
    end

    -- Infer remote functional behavior from Remote name & caller context
    local lowerRName = string.lower(rEntry.Name)
    local inferredLogic = "    -- Replicated server validation & state sync"
    if string.find(lowerRName, "teleport") or string.find(lowerRName, "warp") or string.find(lowerRName, "tp") then
        inferredLogic = [[    local char = player.Character
    local root = char and char:FindFirstChild("HumanoidRootPart")
    local firstArg = select(1, ...)
    if root and typeof(firstArg) == "CFrame" then
        char:PivotTo(firstArg)
    elseif root and typeof(firstArg) == "Vector3" then
        char:PivotTo(CFrame.new(firstArg + Vector3.new(0, 3, 0)))
    elseif root and typeof(firstArg) == "Instance" and firstArg:IsA("BasePart") then
        char:PivotTo(firstArg.CFrame * CFrame.new(0, 3.5, 0))
    end]]
    elseif string.find(lowerRName, "buy") or string.find(lowerRName, "purchase") or string.find(lowerRName, "shop") or string.find(lowerRName, "equip") then
        inferredLogic = [[    local itemName = select(1, ...)
    if type(itemName) == "string" then
        local tool = game:GetService("ReplicatedStorage"):FindFirstChild(itemName, true)
        if tool and tool:IsA("Tool") then
            local bp = player:FindFirstChildOfClass("Backpack")
            if bp then tool:Clone().Parent = bp end
        end
    end]]
    elseif string.find(lowerRName, "coin") or string.find(lowerRName, "cash") or string.find(lowerRName, "reward") or string.find(lowerRName, "collect") then
        inferredLogic = [[    local amount = tonumber(select(1, ...)) or 10
    local ls = player:FindFirstChild("leaderstats")
    local stat = ls and (ls:FindFirstChild("Cash") or ls:FindFirstChild("Coins") or ls:FindFirstChild("Points"))
    if stat and stat:IsA("IntValue") then
        stat.Value = stat.Value + math.clamp(math.floor(amount), 0, 1000000)
    end]]
    elseif string.find(lowerRName, "damage") or string.find(lowerRName, "hit") or string.find(lowerRName, "attack") then
        inferredLogic = [[    local targetHum = select(1, ...)
    local dmg = tonumber(select(2, ...)) or 15
    if typeof(targetHum) == "Instance" and targetHum:IsA("Humanoid") and targetHum.Health > 0 then
        targetHum:TakeDamage(math.clamp(dmg, 0, 500))
    end]]
    end

    local lines = {
        "-- [Pass 3 Smart Brain Server Handler]",
        "-- Target Remote: game." .. rEntry.Path .. " (" .. rEntry.ClassName .. ")",
        table.concat(callerList, "\n"),
    }
    if #typeHints > 0 then
        table.insert(lines, "-- Captured Live Payload Signature:")
        table.insert(lines, table.concat(typeHints, "\n"))
    end

    table.insert(lines, string.format("local remote = game.%s", rEntry.Path))
    if rEntry.ClassName == "RemoteEvent" or rEntry.ClassName == "UnreliableRemoteEvent" then
        table.insert(lines, string.format([[
remote.OnServerEvent:Connect(function(%s)
    if not player or not player.Parent then return end
%s
end)]], paramList, inferredLogic))
    elseif rEntry.ClassName == "RemoteFunction" then
        table.insert(lines, string.format([[
remote.OnServerInvoke = function(%s)
    if not player or not player.Parent then return nil end
%s
    return { Success = true, Timestamp = os.time() }
end]], paramList, inferredLogic))
    elseif rEntry.ClassName == "BindableEvent" then
        table.insert(lines, [[
remote.Event:Connect(function(...)
    -- Synthesized server-to-server BindableEvent bridge
end)]])
    elseif rEntry.ClassName == "BindableFunction" then
        table.insert(lines, [[
remote.OnInvoke = function(...)
    return true
end]])
    end

    return table.concat(lines, "\n")
end

local function BuildServerHandlerForInteractiveObject(inst, objClass, nearbyRemote)
    -- Delegate first to SmartBrain behavioral purpose cloner for rich functional replication
    local smartBehavior = SmartBrain.SynthesizeBehaviorForObject(inst, nil)
    if smartBehavior then
        State.Stats.BehaviorsReplicated = State.Stats.BehaviorsReplicated + 1
        return smartBehavior
    end

    local fullPath = GetSafeFullName(inst)
    local remoteComment = (nearbyRemote and not nearbyRemote.IsHoneypot)
        and ("-- Linked Remote API: game." .. nearbyRemote.Path)
        or "-- Linked Remote API: Standalone Server Interaction"

    if objClass == "ProximityPrompt" then
        return table.concat({
            "-- [Pass 3 Smart Brain Interactive Handler]",
            "-- Target: game." .. fullPath,
            remoteComment,
            "local prompt = script.Parent",
            "if prompt and prompt:IsA('ProximityPrompt') then",
            "    prompt.Triggered:Connect(function(player)",
            "        if not player or not player.Character then return end",
            "        local snd = prompt.Parent and prompt.Parent:FindFirstChildWhichIsA('Sound', true)",
            "        if snd then snd:Play() end",
            "    end)",
            "end"
        }, "\n")
    elseif objClass == "ClickDetector" then
        return table.concat({
            "-- [Pass 3 Smart Brain ClickDetector Handler]",
            "-- Target: game." .. fullPath,
            remoteComment,
            "local detector = script.Parent",
            "if detector and detector:IsA('ClickDetector') then",
            "    detector.MouseClick:Connect(function(player)",
            "        if not player then return end",
            "        local snd = detector.Parent and detector.Parent:FindFirstChildWhichIsA('Sound', true)",
            "        if snd then snd:Play() end",
            "    end)",
            "end"
        }, "\n")
    elseif objClass == "Tool" then
        return table.concat({
            "-- [Pass 3 Smart Brain Tool Server Script]",
            "-- Target: game." .. fullPath,
            remoteComment,
            "local tool = script.Parent",
            "if tool and tool:IsA('Tool') then",
            "    tool.Activated:Connect(function()",
            "        local char = tool.Parent",
            "        local player = game:GetService('Players'):GetPlayerFromCharacter(char)",
            "        if not player then return end",
            "        local snd = tool:FindFirstChildWhichIsA('Sound', true)",
            "        if snd then snd:Play() end",
            "    end)",
            "end"
        }, "\n")
    elseif objClass == "Seat" or objClass == "VehicleSeat" then
        return table.concat({
            "-- [Pass 3 Smart Brain Seat Occupant Handler]",
            "-- Target: game." .. fullPath,
            remoteComment,
            "local seat = script.Parent",
            "if seat and seat:IsA('Seat') then",
            "    seat:GetPropertyChangedSignal('Occupant'):Connect(function()",
            "        local hum = seat.Occupant",
            "        local snd = seat:FindFirstChildWhichIsA('Sound', true)",
            "        if hum and snd then snd:Play() end",
            "    end)",
            "end"
        }, "\n")
    end

    return nil
end

local function RunPass3()
    State.ActivePass = 3
    State.PassStatus[3].Status = "Running"
    FrameScheduler.ReportProgress(3, 0, 1, "Smart Brain indexing map behaviors & Remotes...", true)
    AddLog("INFO", "Starting Pass 3: Smart Auto-Brain Server Script Synthesis & Behavior Cloning...")

    if not Config.SmartAISynth then
        State.PassStatus[3].Status = "Skipped"
        FrameScheduler.ReportProgress(3, 1, 1, "Skipped (Smart AI Synth disabled)", true)
        return
    end

    if #State.MappedRemotes == 0 and #Cache.ScriptList == 0 then
        RunPass2()
        State.ActivePass = 3
        State.PassStatus[3].Status = "Running"
    end

    -- Step 3A: Synthesize Server Handlers for all Mapped Remotes (O(R))
    local totalRemotes = #State.MappedRemotes
    for idx = 1, totalRemotes do
        FrameScheduler.Checkpoint()
        local rEntry = State.MappedRemotes[idx]
        FrameScheduler.ReportProgress(
            3,
            idx,
            math.max(totalRemotes, 1),
            string.format("Synthesizing Remote Handler [%d/%d]: %s", idx, totalRemotes, rEntry.Name),
            false
        )
        local synthCode = BuildServerHandlerForRemote(rEntry)
        rEntry.SynthesizedCode = synthCode
        Cache.SynthesizedScripts[rEntry.Instance] = {
            TargetInstance = rEntry.Instance,
            TargetPath = rEntry.Path,
            ScriptName = rEntry.Name .. "_ServerHandler",
            ClassName = "Script",
            Source = synthCode
        }
        State.Stats.ServerScriptsSynthesized = State.Stats.ServerScriptsSynthesized + 1
    end

    -- Step 3B: Single-Pass Yielded Scan for Interactive & Functional Map Objects (Parts, Models, Prompts, ClickDetectors, Tools, Seats, Spawns)
    local services = CollectTargetServices()
    local interactiveCandidates = {}
    for _, svcInfo in ipairs(services) do
        FrameScheduler.Checkpoint()
        local desc = SafeGetDescendantsYielded(svcInfo.Instance, nil)
        for i = 1, #desc do
            local obj = desc[i]
            local okMatch, cName = pcall(function()
                local cn = obj.ClassName
                if cn == "ProximityPrompt" or cn == "ClickDetector" or cn == "Tool" or cn == "Seat" or cn == "VehicleSeat" or cn == "SpawnLocation" then
                    return cn
                end
                if Config.SmartBrainBehaviorClone and (obj:IsA("BasePart") or obj:IsA("Model")) then
                    local hasExistingScript = (obj:FindFirstChildWhichIsA("LuaSourceContainer") ~= nil)
                    if not hasExistingScript then
                        local ln = string.lower(obj.Name)
                        if string.find(ln, "teleport") or string.find(ln, "portal") or string.find(ln, "warp")
                            or string.find(ln, "kill") or string.find(ln, "lava") or string.find(ln, "heal")
                            or string.find(ln, "conveyor") or string.find(ln, "speed") or string.find(ln, "jump")
                            or string.find(ln, "checkpoint") or string.find(ln, "coin") or string.find(ln, "cash")
                            or string.find(ln, "door") or string.find(ln, "gate") or string.find(ln, "elevator")
                            or string.find(ln, "spinner") or string.find(ln, "giver") then
                            return cn
                        end
                    end
                end
                return nil
            end)
            if okMatch and cName then
                table.insert(interactiveCandidates, { Instance = SafeCloneRef(obj), ClassName = cName })
            end
            if (i % 180) == 0 then
                FrameScheduler.Checkpoint()
            end
        end
    end

    local totalCand = #interactiveCandidates
    for idx = 1, totalCand do
        FrameScheduler.Checkpoint()
        local cand = interactiveCandidates[idx]
        local inst = cand.Instance
        local instName = ""
        pcall(function() instName = inst.Name end)

        FrameScheduler.ReportProgress(
            3,
            totalRemotes + idx,
            totalRemotes + math.max(totalCand, 1),
            string.format("Smart Brain Cloning Behavior [%d/%d]: %s", idx, totalCand, instName),
            false
        )

        if not Cache.SynthesizedScripts[inst] then
            local linkedRemote = nil
            if Cache.RemoteByName[instName] then
                linkedRemote = Cache.RemoteByName[instName][1]
            else
                local okP, pName = pcall(function() return inst.Parent and inst.Parent.Name end)
                if okP and pName and Cache.RemoteByName[pName] then
                    linkedRemote = Cache.RemoteByName[pName][1]
                end
            end

            local synthCode = BuildServerHandlerForInteractiveObject(inst, cand.ClassName, linkedRemote)
            if synthCode then
                Cache.SynthesizedScripts[inst] = {
                    TargetInstance = inst,
                    TargetPath = GetSafeFullName(inst),
                    ScriptName = instName .. "_SmartBrainServer",
                    ClassName = "Script",
                    Source = synthCode
                }
                State.Stats.ServerScriptsSynthesized = State.Stats.ServerScriptsSynthesized + 1
            end
        end
    end

    State.PassStatus[3].Status = "Completed"
    FrameScheduler.ReportProgress(
        3,
        1,
        1,
        string.format("Synthesized %d Scripts (%d Behaviors Cloned)", State.Stats.ServerScriptsSynthesized, State.Stats.BehaviorsReplicated),
        true
    )
    AddLog("INFO", string.format("Pass 3 finished: %d server scripts synthesized (%d object behaviors replicated) without freeze.", State.Stats.ServerScriptsSynthesized, State.Stats.BehaviorsReplicated))
end

-- ============================================================================
-- 10. PASS 4: ULTRA-DETAILED .RBXLX FULL-MAP XML EXPORTER (STUDIO-READY)
-- ============================================================================
local XML_ESCAPE_MAP = {
    ["&"] = "&amp;",
    ["<"] = "&lt;",
    [">"] = "&gt;",
    ['"'] = "&quot;",
    ["'"] = "&apos;"
}

local function EscapeXml(str)
    if type(str) ~= "string" then
        str = tostring(str or "")
    end
    str = string.gsub(str, "[%z\1-\8\11\12\14-\31]", "")
    return (string.gsub(str, '[&<>"\']', XML_ESCAPE_MAP))
end

local NextReferentId = 1000
local function AllocReferent(inst)
    if inst then
        local safeRef = SafeCloneRef(inst)
        local existing = SmartBrain.ReferentMap[safeRef] or SmartBrain.ReferentMap[inst]
        if existing then
            return existing
        end
        NextReferentId = NextReferentId + 1
        local refId = "RBX" .. tostring(NextReferentId)
        SmartBrain.ReferentMap[safeRef] = refId
        SmartBrain.ReferentMap[inst] = refId
        return refId
    end
    NextReferentId = NextReferentId + 1
    return "RBX" .. tostring(NextReferentId)
end

local SKIP_CLASSES = {
    Player = true,
    PlayerGui = true,
    PlayerScripts = true,
    Backpack = true,
    TerrainRegion = true,
    CoreGui = true,
    NetworkClient = true,
}

local function PackColor3Uint8(c)
    return 0xFF000000
        + math.clamp(math.floor(c.R * 255 + 0.5), 0, 255) * 65536
        + math.clamp(math.floor(c.G * 255 + 0.5), 0, 255) * 256
        + math.clamp(math.floor(c.B * 255 + 0.5), 0, 255)
end

local function FormatCFrameXml(tagName, cf)
    local x, y, z, r00, r01, r02, r10, r11, r12, r20, r21, r22 = cf:GetComponents()
    return string.format(
        '<CoordinateFrame name="%s"><X>%.4f</X><Y>%.4f</Y><Z>%.4f</Z><R00>%.5f</R00><R01>%.5f</R01><R02>%.5f</R02><R10>%.5f</R10><R11>%.5f</R11><R12>%.5f</R12><R20>%.5f</R20><R21>%.5f</R21><R22>%.5f</R22></CoordinateFrame>',
        tagName, x, y, z, r00, r01, r02, r10, r11, r12, r20, r21, r22
    )
end

local function FormatColor3Xml(tagName, c)
    return string.format('<Color3 name="%s"><R>%.4f</R><G>%.4f</G><B>%.4f</B></Color3>', tagName, c.R, c.G, c.B)
end

local function FormatVector3Xml(tagName, v)
    return string.format('<Vector3 name="%s"><X>%.4f</X><Y>%.4f</Y><Z>%.4f</Z></Vector3>', tagName, v.X, v.Y, v.Z)
end

local function AppendInstancePropertiesXml(chunks, inst, className)
    local okName, name = pcall(function() return inst.Name end)
    table.insert(chunks, string.format('<string name="Name">%s</string>', EscapeXml(okName and name or className)))

    -- Preserve Roblox Custom Attributes & CollectionService Tags on EVERY Instance
    local attrB64 = SmartBrain.SerializeAttributesBase64(inst)
    if attrB64 and #attrB64 > 0 then
        table.insert(chunks, string.format('<BinaryString name="AttributesSerialize">%s</BinaryString>', attrB64))
    end
    local tagsB64 = SmartBrain.SerializeTagsBase64(inst)
    if tagsB64 and #tagsB64 > 0 then
        table.insert(chunks, string.format('<BinaryString name="Tags">%s</BinaryString>', tagsB64))
    end

    if inst:IsA("BasePart") then
        pcall(function()
            table.insert(chunks, FormatVector3Xml("size", inst.Size))
            table.insert(chunks, FormatCFrameXml("CFrame", inst.CFrame))
            table.insert(chunks, string.format('<Color3uint8 name="Color3uint8">%d</Color3uint8>', PackColor3Uint8(inst.Color)))
            table.insert(chunks, string.format('<float name="Transparency">%.4f</float>', inst.Transparency))
            table.insert(chunks, string.format('<float name="Reflectance">%.4f</float>', inst.Reflectance))
            table.insert(chunks, string.format('<bool name="Anchored">%s</bool>', tostring(inst.Anchored)))
            table.insert(chunks, string.format('<bool name="CanCollide">%s</bool>', tostring(inst.CanCollide)))
            table.insert(chunks, string.format('<bool name="CanTouch">%s</bool>', tostring(inst.CanTouch)))
            table.insert(chunks, string.format('<bool name="CanQuery">%s</bool>', tostring(inst.CanQuery)))
            table.insert(chunks, string.format('<bool name="CastShadow">%s</bool>', tostring(inst.CastShadow)))
            table.insert(chunks, string.format('<bool name="Massless">%s</bool>', tostring(inst.Massless)))
            table.insert(chunks, string.format('<token name="Material">%d</token>', inst.Material.Value))
            table.insert(chunks, string.format('<token name="TopSurface">%d</token>', inst.TopSurface.Value))
            table.insert(chunks, string.format('<token name="BottomSurface">%d</token>', inst.BottomSurface.Value))
            table.insert(chunks, string.format('<int name="RootPriority">%d</int>', inst.RootPriority))
            if type(inst.MaterialVariant) == "string" and #inst.MaterialVariant > 0 then
                table.insert(chunks, string.format('<string name="MaterialVariant">%s</string>', EscapeXml(inst.MaterialVariant)))
            end
            if type(inst.CollisionGroup) == "string" and inst.CollisionGroup ~= "Default" then
                table.insert(chunks, string.format('<string name="CollisionGroup">%s</string>', EscapeXml(inst.CollisionGroup)))
            end
        end)

        if inst:IsA("Part") then
            pcall(function()
                table.insert(chunks, string.format('<token name="shape">%d</token>', inst.Shape.Value))
            end)
        elseif inst:IsA("MeshPart") then
            pcall(function()
                table.insert(chunks, string.format('<Content name="MeshId"><url>%s</url></Content>', EscapeXml(inst.MeshId)))
                table.insert(chunks, string.format('<Content name="TextureID"><url>%s</url></Content>', EscapeXml(inst.TextureID)))
                table.insert(chunks, string.format('<token name="RenderFidelity">%d</token>', inst.RenderFidelity.Value))
                table.insert(chunks, string.format('<token name="CollisionFidelity">%d</token>', inst.CollisionFidelity.Value))
            end)
        elseif inst:IsA("SpawnLocation") then
            pcall(function()
                table.insert(chunks, string.format('<bool name="AllowTeamChangeOnTouch">%s</bool>', tostring(inst.AllowTeamChangeOnTouch)))
                table.insert(chunks, string.format('<int name="Duration">%d</int>', inst.Duration))
                table.insert(chunks, string.format('<bool name="Enabled">%s</bool>', tostring(inst.Enabled)))
                table.insert(chunks, string.format('<bool name="Neutral">%s</bool>', tostring(inst.Neutral)))
                table.insert(chunks, string.format('<int name="TeamColor">%d</int>', inst.TeamColor.Number))
            end)
        elseif inst:IsA("VehicleSeat") then
            pcall(function()
                table.insert(chunks, string.format('<bool name="Disabled">%s</bool>', tostring(inst.Disabled)))
                table.insert(chunks, string.format('<float name="MaxSpeed">%.3f</float>', inst.MaxSpeed))
                table.insert(chunks, string.format('<float name="Torque">%.3f</float>', inst.Torque))
                table.insert(chunks, string.format('<float name="TurnSpeed">%.3f</float>', inst.TurnSpeed))
            end)
        elseif inst:IsA("Seat") then
            pcall(function()
                table.insert(chunks, string.format('<bool name="Disabled">%s</bool>', tostring(inst.Disabled)))
            end)
        end
    elseif inst:IsA("Terrain") then
        pcall(function()
            table.insert(chunks, FormatColor3Xml("WaterColor", inst.WaterColor))
            table.insert(chunks, string.format('<float name="WaterReflectance">%.4f</float>', inst.WaterReflectance))
            table.insert(chunks, string.format('<float name="WaterTransparency">%.4f</float>', inst.WaterTransparency))
            table.insert(chunks, string.format('<float name="WaterWaveSize">%.4f</float>', inst.WaterWaveSize))
            table.insert(chunks, string.format('<float name="WaterWaveSpeed">%.4f</float>', inst.WaterWaveSpeed))
            table.insert(chunks, string.format('<bool name="Decoration">%s</bool>', tostring(inst.Decoration)))
        end)
        local okGrid, gridData = SmartBrain.ReadHiddenProp(inst, "SmoothGrid")
        if okGrid and type(gridData) == "string" and #gridData > 0 then
            table.insert(chunks, string.format('<BinaryString name="SmoothGrid">%s</BinaryString>', SmartBrain.EncodeBase64Yielded(gridData)))
        end
        local okMatColors, matColors = SmartBrain.ReadHiddenProp(inst, "MaterialColors")
        if okMatColors and type(matColors) == "string" and #matColors > 0 then
            table.insert(chunks, string.format('<BinaryString name="MaterialColors">%s</BinaryString>', SmartBrain.EncodeBase64Yielded(matColors)))
        end
    elseif inst:IsA("Model") then
        pcall(function()
            table.insert(chunks, FormatCFrameXml("WorldPivotData", inst.WorldPivot))
            if inst.PrimaryPart then
                table.insert(chunks, string.format('<Ref name="PrimaryPart">%s</Ref>', AllocReferent(inst.PrimaryPart)))
            end
        end)
        if inst:IsA("Tool") then
            pcall(function()
                table.insert(chunks, FormatCFrameXml("Grip", inst.Grip))
                table.insert(chunks, string.format('<bool name="CanBeDropped">%s</bool>', tostring(inst.CanBeDropped)))
                table.insert(chunks, string.format('<bool name="RequiresHandle">%s</bool>', tostring(inst.RequiresHandle)))
                table.insert(chunks, string.format('<string name="ToolTip">%s</string>', EscapeXml(inst.ToolTip)))
                table.insert(chunks, string.format('<Content name="TextureId"><url>%s</url></Content>', EscapeXml(inst.TextureId)))
            end)
        elseif inst:IsA("Accessory") then
            pcall(function()
                table.insert(chunks, FormatCFrameXml("AttachmentPoint", inst.AttachmentPoint))
                table.insert(chunks, string.format('<token name="AccessoryType">%d</token>', inst.AccessoryType.Value))
            end)
        end
    elseif inst:IsA("Humanoid") then
        pcall(function()
            table.insert(chunks, string.format('<float name="MaxHealth">%.3f</float>', inst.MaxHealth))
            table.insert(chunks, string.format('<float name="Health">%.3f</float>', inst.Health))
            table.insert(chunks, string.format('<float name="WalkSpeed">%.3f</float>', inst.WalkSpeed))
            table.insert(chunks, string.format('<float name="JumpPower">%.3f</float>', inst.JumpPower))
            table.insert(chunks, string.format('<float name="JumpHeight">%.3f</float>', inst.JumpHeight))
            table.insert(chunks, string.format('<float name="HipHeight">%.3f</float>', inst.HipHeight))
            table.insert(chunks, string.format('<token name="RigType">%d</token>', inst.RigType.Value))
        end)
    elseif inst:IsA("Lighting") then
        pcall(function()
            table.insert(chunks, FormatColor3Xml("Ambient", inst.Ambient))
            table.insert(chunks, FormatColor3Xml("OutdoorAmbient", inst.OutdoorAmbient))
            table.insert(chunks, FormatColor3Xml("ColorShift_Bottom", inst.ColorShift_Bottom))
            table.insert(chunks, FormatColor3Xml("ColorShift_Top", inst.ColorShift_Top))
            table.insert(chunks, FormatColor3Xml("FogColor", inst.FogColor))
            table.insert(chunks, string.format('<float name="Brightness">%.4f</float>', inst.Brightness))
            table.insert(chunks, string.format('<float name="ClockTime">%.4f</float>', inst.ClockTime))
            table.insert(chunks, string.format('<float name="GeographicLatitude">%.4f</float>', inst.GeographicLatitude))
            table.insert(chunks, string.format('<float name="FogStart">%.3f</float>', inst.FogStart))
            table.insert(chunks, string.format('<float name="FogEnd">%.3f</float>', inst.FogEnd))
            table.insert(chunks, string.format('<float name="ShadowSoftness">%.4f</float>', inst.ShadowSoftness))
            table.insert(chunks, string.format('<float name="EnvironmentDiffuseScale">%.4f</float>', inst.EnvironmentDiffuseScale))
            table.insert(chunks, string.format('<float name="EnvironmentSpecularScale">%.4f</float>', inst.EnvironmentSpecularScale))
            table.insert(chunks, string.format('<float name="ExposureCompensation">%.4f</float>', inst.ExposureCompensation))
            table.insert(chunks, string.format('<bool name="GlobalShadows">%s</bool>', tostring(inst.GlobalShadows)))
        end)
    elseif inst:IsA("Atmosphere") then
        pcall(function()
            table.insert(chunks, string.format('<float name="Density">%.4f</float>', inst.Density))
            table.insert(chunks, string.format('<float name="Offset">%.4f</float>', inst.Offset))
            table.insert(chunks, FormatColor3Xml("Color", inst.Color))
            table.insert(chunks, FormatColor3Xml("Decay", inst.Decay))
            table.insert(chunks, string.format('<float name="Glare">%.4f</float>', inst.Glare))
            table.insert(chunks, string.format('<float name="Haze">%.4f</float>', inst.Haze))
        end)
    elseif inst:IsA("Sky") then
        pcall(function()
            table.insert(chunks, string.format('<Content name="SkyboxBk"><url>%s</url></Content>', EscapeXml(inst.SkyboxBk)))
            table.insert(chunks, string.format('<Content name="SkyboxDn"><url>%s</url></Content>', EscapeXml(inst.SkyboxDn)))
            table.insert(chunks, string.format('<Content name="SkyboxFt"><url>%s</url></Content>', EscapeXml(inst.SkyboxFt)))
            table.insert(chunks, string.format('<Content name="SkyboxLf"><url>%s</url></Content>', EscapeXml(inst.SkyboxLf)))
            table.insert(chunks, string.format('<Content name="SkyboxRt"><url>%s</url></Content>', EscapeXml(inst.SkyboxRt)))
            table.insert(chunks, string.format('<Content name="SkyboxUp"><url>%s</url></Content>', EscapeXml(inst.SkyboxUp)))
            table.insert(chunks, string.format('<int name="StarCount">%d</int>', inst.StarCount))
            table.insert(chunks, string.format('<bool name="CelestialBodiesShown">%s</bool>', tostring(inst.CelestialBodiesShown)))
        end)
    elseif inst:IsA("BloomEffect") then
        pcall(function()
            table.insert(chunks, string.format('<bool name="Enabled">%s</bool>', tostring(inst.Enabled)))
            table.insert(chunks, string.format('<float name="Intensity">%.4f</float>', inst.Intensity))
            table.insert(chunks, string.format('<float name="Size">%.4f</float>', inst.Size))
            table.insert(chunks, string.format('<float name="Threshold">%.4f</float>', inst.Threshold))
        end)
    elseif inst:IsA("BlurEffect") then
        pcall(function()
            table.insert(chunks, string.format('<bool name="Enabled">%s</bool>', tostring(inst.Enabled)))
            table.insert(chunks, string.format('<float name="Size">%.4f</float>', inst.Size))
        end)
    elseif inst:IsA("ColorCorrectionEffect") then
        pcall(function()
            table.insert(chunks, string.format('<bool name="Enabled">%s</bool>', tostring(inst.Enabled)))
            table.insert(chunks, string.format('<float name="Brightness">%.4f</float>', inst.Brightness))
            table.insert(chunks, string.format('<float name="Contrast">%.4f</float>', inst.Contrast))
            table.insert(chunks, string.format('<float name="Saturation">%.4f</float>', inst.Saturation))
            table.insert(chunks, FormatColor3Xml("TintColor", inst.TintColor))
        end)
    elseif inst:IsA("SunRaysEffect") then
        pcall(function()
            table.insert(chunks, string.format('<bool name="Enabled">%s</bool>', tostring(inst.Enabled)))
            table.insert(chunks, string.format('<float name="Intensity">%.4f</float>', inst.Intensity))
            table.insert(chunks, string.format('<float name="Spread">%.4f</float>', inst.Spread))
        end)
    elseif inst:IsA("SpecialMesh") or inst:IsA("FileMesh") then
        pcall(function()
            table.insert(chunks, string.format('<Content name="MeshId"><url>%s</url></Content>', EscapeXml(inst.MeshId)))
            table.insert(chunks, string.format('<Content name="TextureId"><url>%s</url></Content>', EscapeXml(inst.TextureId)))
            table.insert(chunks, FormatVector3Xml("Scale", inst.Scale))
            table.insert(chunks, FormatVector3Xml("Offset", inst.Offset))
            if inst:IsA("SpecialMesh") then
                table.insert(chunks, string.format('<token name="MeshType">%d</token>', inst.MeshType.Value))
            end
        end)
    elseif inst:IsA("SurfaceAppearance") then
        pcall(function()
            table.insert(chunks, string.format('<Content name="ColorMap"><url>%s</url></Content>', EscapeXml(inst.ColorMap)))
            table.insert(chunks, string.format('<Content name="MetalnessMap"><url>%s</url></Content>', EscapeXml(inst.MetalnessMap)))
            table.insert(chunks, string.format('<Content name="NormalMap"><url>%s</url></Content>', EscapeXml(inst.NormalMap)))
            table.insert(chunks, string.format('<Content name="RoughnessMap"><url>%s</url></Content>', EscapeXml(inst.RoughnessMap)))
            table.insert(chunks, string.format('<token name="AlphaMode">%d</token>', inst.AlphaMode.Value))
        end)
    elseif inst:IsA("Decal") or inst:IsA("Texture") then
        pcall(function()
            table.insert(chunks, string.format('<Content name="Texture"><url>%s</url></Content>', EscapeXml(inst.Texture)))
            table.insert(chunks, string.format('<token name="Face">%d</token>', inst.Face.Value))
            table.insert(chunks, string.format('<float name="Transparency">%.4f</float>', inst.Transparency))
            table.insert(chunks, FormatColor3Xml("Color3", inst.Color3))
            if inst:IsA("Texture") then
                table.insert(chunks, string.format('<float name="StudsPerTileU">%.4f</float>', inst.StudsPerTileU))
                table.insert(chunks, string.format('<float name="StudsPerTileV">%.4f</float>', inst.StudsPerTileV))
            end
        end)
    elseif inst:IsA("Light") then
        pcall(function()
            table.insert(chunks, string.format('<bool name="Enabled">%s</bool>', tostring(inst.Enabled)))
            table.insert(chunks, string.format('<float name="Brightness">%.4f</float>', inst.Brightness))
            table.insert(chunks, FormatColor3Xml("Color", inst.Color))
            table.insert(chunks, string.format('<bool name="Shadows">%s</bool>', tostring(inst.Shadows)))
            if inst:IsA("PointLight") or inst:IsA("SpotLight") or inst:IsA("SurfaceLight") then
                table.insert(chunks, string.format('<float name="Range">%.4f</float>', inst.Range))
            end
            if inst:IsA("SpotLight") or inst:IsA("SurfaceLight") then
                table.insert(chunks, string.format('<float name="Angle">%.4f</float>', inst.Angle))
                table.insert(chunks, string.format('<token name="Face">%d</token>', inst.Face.Value))
            end
        end)
    elseif inst:IsA("ParticleEmitter") then
        pcall(function()
            table.insert(chunks, string.format('<bool name="Enabled">%s</bool>', tostring(inst.Enabled)))
            table.insert(chunks, string.format('<Content name="Texture"><url>%s</url></Content>', EscapeXml(inst.Texture)))
            table.insert(chunks, string.format('<float name="Rate">%.3f</float>', inst.Rate))
            table.insert(chunks, string.format('<float name="LightEmission">%.3f</float>', inst.LightEmission))
            table.insert(chunks, string.format('<token name="EmissionDirection">%d</token>', inst.EmissionDirection.Value))
        end)
    elseif inst:IsA("Highlight") then
        pcall(function()
            table.insert(chunks, string.format('<bool name="Enabled">%s</bool>', tostring(inst.Enabled)))
            table.insert(chunks, FormatColor3Xml("FillColor", inst.FillColor))
            table.insert(chunks, string.format('<float name="FillTransparency">%.4f</float>', inst.FillTransparency))
            table.insert(chunks, FormatColor3Xml("OutlineColor", inst.OutlineColor))
            table.insert(chunks, string.format('<float name="OutlineTransparency">%.4f</float>', inst.OutlineTransparency))
            table.insert(chunks, string.format('<token name="DepthMode">%d</token>', inst.DepthMode.Value))
        end)
    elseif inst:IsA("Attachment") then
        pcall(function()
            table.insert(chunks, FormatCFrameXml("CFrame", inst.CFrame))
            table.insert(chunks, string.format('<bool name="Visible">%s</bool>', tostring(inst.Visible)))
        end)
    elseif inst:IsA("JointInstance") then
        pcall(function()
            table.insert(chunks, FormatCFrameXml("C0", inst.C0))
            table.insert(chunks, FormatCFrameXml("C1", inst.C1))
            if inst.Part0 then table.insert(chunks, string.format('<Ref name="Part0">%s</Ref>', AllocReferent(inst.Part0))) end
            if inst.Part1 then table.insert(chunks, string.format('<Ref name="Part1">%s</Ref>', AllocReferent(inst.Part1))) end
            if inst:IsA("Motor6D") then
                table.insert(chunks, string.format('<float name="MaxVelocity">%.4f</float>', inst.MaxVelocity))
            end
        end)
    elseif inst:IsA("WeldConstraint") then
        pcall(function()
            table.insert(chunks, string.format('<bool name="Enabled">%s</bool>', tostring(inst.Enabled)))
            if inst.Part0 then table.insert(chunks, string.format('<Ref name="Part0">%s</Ref>', AllocReferent(inst.Part0))) end
            if inst.Part1 then table.insert(chunks, string.format('<Ref name="Part1">%s</Ref>', AllocReferent(inst.Part1))) end
        end)
    elseif inst:IsA("ProximityPrompt") then
        pcall(function()
            table.insert(chunks, string.format('<string name="ActionText">%s</string>', EscapeXml(inst.ActionText)))
            table.insert(chunks, string.format('<string name="ObjectText">%s</string>', EscapeXml(inst.ObjectText)))
            table.insert(chunks, string.format('<float name="HoldDuration">%.3f</float>', inst.HoldDuration))
            table.insert(chunks, string.format('<float name="MaxActivationDistance">%.3f</float>', inst.MaxActivationDistance))
            table.insert(chunks, string.format('<bool name="RequiresLineOfSight">%s</bool>', tostring(inst.RequiresLineOfSight)))
            table.insert(chunks, string.format('<bool name="ClickablePrompt">%s</bool>', tostring(inst.ClickablePrompt)))
            table.insert(chunks, string.format('<bool name="Enabled">%s</bool>', tostring(inst.Enabled)))
            table.insert(chunks, string.format('<token name="KeyboardKeyCode">%d</token>', inst.KeyboardKeyCode.Value))
        end)
    elseif inst:IsA("ClickDetector") then
        pcall(function()
            table.insert(chunks, string.format('<float name="MaxActivationDistance">%.3f</float>', inst.MaxActivationDistance))
            table.insert(chunks, string.format('<Content name="CursorIcon"><url>%s</url></Content>', EscapeXml(inst.CursorIcon)))
        end)
    elseif inst:IsA("Sound") then
        pcall(function()
            table.insert(chunks, string.format('<Content name="SoundId"><url>%s</url></Content>', EscapeXml(inst.SoundId)))
            table.insert(chunks, string.format('<float name="Volume">%.3f</float>', inst.Volume))
            table.insert(chunks, string.format('<float name="PlaybackSpeed">%.3f</float>', inst.PlaybackSpeed))
            table.insert(chunks, string.format('<bool name="Looped">%s</bool>', tostring(inst.Looped)))
            table.insert(chunks, string.format('<bool name="Playing">%s</bool>', tostring(inst.Playing)))
            table.insert(chunks, string.format('<float name="RollOffMaxDistance">%.3f</float>', inst.RollOffMaxDistance))
            table.insert(chunks, string.format('<float name="RollOffMinDistance">%.3f</float>', inst.RollOffMinDistance))
        end)
    elseif inst:IsA("ValueBase") then
        pcall(function()
            local v = inst.Value
            if inst:IsA("StringValue") then
                table.insert(chunks, string.format('<string name="Value">%s</string>', EscapeXml(v)))
            elseif inst:IsA("BoolValue") then
                table.insert(chunks, string.format('<bool name="Value">%s</bool>', tostring(v)))
            elseif inst:IsA("IntValue") then
                table.insert(chunks, string.format('<int64 name="Value">%d</int64>', math.floor(tonumber(v) or 0)))
            elseif inst:IsA("NumberValue") then
                table.insert(chunks, string.format('<double name="Value">%.6f</double>', tonumber(v) or 0))
            elseif inst:IsA("Color3Value") then
                table.insert(chunks, FormatColor3Xml("Value", v))
            elseif inst:IsA("Vector3Value") then
                table.insert(chunks, FormatVector3Xml("Value", v))
            elseif inst:IsA("CFrameValue") then
                table.insert(chunks, FormatCFrameXml("Value", v))
            elseif inst:IsA("BrickColorValue") then
                table.insert(chunks, string.format('<int name="Value">%d</int>', v.Number))
            elseif inst:IsA("ObjectValue") and v then
                table.insert(chunks, string.format('<Ref name="Value">%s</Ref>', AllocReferent(v)))
            end
        end)
    elseif inst:IsA("Team") then
        pcall(function()
            table.insert(chunks, string.format('<int name="TeamColor">%d</int>', inst.TeamColor.Number))
            table.insert(chunks, string.format('<bool name="AutoAssignable">%s</bool>', tostring(inst.AutoAssignable)))
        end)
    elseif inst:IsA("LayerCollector") then
        pcall(function()
            table.insert(chunks, string.format('<bool name="Enabled">%s</bool>', tostring(inst.Enabled)))
            table.insert(chunks, string.format('<bool name="ResetOnSpawn">%s</bool>', tostring(inst.ResetOnSpawn)))
            if inst:IsA("ScreenGui") then
                table.insert(chunks, string.format('<int name="DisplayOrder">%d</int>', inst.DisplayOrder))
                table.insert(chunks, string.format('<bool name="IgnoreGuiInset">%s</bool>', tostring(inst.IgnoreGuiInset)))
            elseif inst:IsA("BillboardGui") then
                local sz = inst.Size
                table.insert(chunks, string.format('<UDim2 name="Size"><XS>%.4f</XS><XO>%d</XO><YS>%.4f</YS><YO>%d</YO></UDim2>', sz.X.Scale, sz.X.Offset, sz.Y.Scale, sz.Y.Offset))
                table.insert(chunks, FormatVector3Xml("StudsOffset", inst.StudsOffset))
                table.insert(chunks, string.format('<bool name="AlwaysOnTop">%s</bool>', tostring(inst.AlwaysOnTop)))
                table.insert(chunks, string.format('<float name="MaxDistance">%.3f</float>', inst.MaxDistance))
            elseif inst:IsA("SurfaceGui") then
                table.insert(chunks, string.format('<token name="Face">%d</token>', inst.Face.Value))
            end
        end)
    elseif inst:IsA("GuiObject") then
        pcall(function()
            local pos = inst.Position
            local sz = inst.Size
            local ap = inst.AnchorPoint
            table.insert(chunks, string.format('<UDim2 name="Position"><XS>%.4f</XS><XO>%d</XO><YS>%.4f</YS><YO>%d</YO></UDim2>', pos.X.Scale, pos.X.Offset, pos.Y.Scale, pos.Y.Offset))
            table.insert(chunks, string.format('<UDim2 name="Size"><XS>%.4f</XS><XO>%d</XO><YS>%.4f</YS><YO>%d</YO></UDim2>', sz.X.Scale, sz.X.Offset, sz.Y.Scale, sz.Y.Offset))
            table.insert(chunks, string.format('<Vector2 name="AnchorPoint"><X>%.4f</X><Y>%.4f</Y></Vector2>', ap.X, ap.Y))
            table.insert(chunks, FormatColor3Xml("BackgroundColor3", inst.BackgroundColor3))
            table.insert(chunks, string.format('<float name="BackgroundTransparency">%.4f</float>', inst.BackgroundTransparency))
            table.insert(chunks, string.format('<int name="BorderSizePixel">%d</int>', inst.BorderSizePixel))
            table.insert(chunks, string.format('<int name="ZIndex">%d</int>', inst.ZIndex))
            table.insert(chunks, string.format('<int name="LayoutOrder">%d</int>', inst.LayoutOrder))
            table.insert(chunks, string.format('<bool name="Visible">%s</bool>', tostring(inst.Visible)))
            table.insert(chunks, string.format('<bool name="ClipsDescendants">%s</bool>', tostring(inst.ClipsDescendants)))
        end)
        if inst:IsA("TextLabel") or inst:IsA("TextButton") or inst:IsA("TextBox") then
            pcall(function()
                table.insert(chunks, string.format('<string name="Text">%s</string>', EscapeXml(inst.Text)))
                table.insert(chunks, FormatColor3Xml("TextColor3", inst.TextColor3))
                table.insert(chunks, string.format('<float name="TextSize">%.2f</float>', inst.TextSize))
                table.insert(chunks, string.format('<bool name="TextWrapped">%s</bool>', tostring(inst.TextWrapped)))
                table.insert(chunks, string.format('<bool name="TextScaled">%s</bool>', tostring(inst.TextScaled)))
            end)
        elseif inst:IsA("ImageLabel") or inst:IsA("ImageButton") then
            pcall(function()
                table.insert(chunks, string.format('<Content name="Image"><url>%s</url></Content>', EscapeXml(inst.Image)))
                table.insert(chunks, FormatColor3Xml("ImageColor3", inst.ImageColor3))
                table.insert(chunks, string.format('<float name="ImageTransparency">%.4f</float>', inst.ImageTransparency))
            end)
        end
    elseif inst:IsA("UICorner") then
        pcall(function()
            local r = inst.CornerRadius
            table.insert(chunks, string.format('<UDim name="CornerRadius"><S>%.4f</S><O>%d</O></UDim>', r.Scale, r.Offset))
        end)
    elseif inst:IsA("UIStroke") then
        pcall(function()
            table.insert(chunks, FormatColor3Xml("Color", inst.Color))
            table.insert(chunks, string.format('<float name="Thickness">%.3f</float>', inst.Thickness))
            table.insert(chunks, string.format('<float name="Transparency">%.4f</float>', inst.Transparency))
        end)
    elseif inst:IsA("UIListLayout") then
        pcall(function()
            local p = inst.Padding
            table.insert(chunks, string.format('<UDim name="Padding"><S>%.4f</S><O>%d</O></UDim>', p.Scale, p.Offset))
            table.insert(chunks, string.format('<token name="FillDirection">%d</token>', inst.FillDirection.Value))
            table.insert(chunks, string.format('<token name="SortOrder">%d</token>', inst.SortOrder.Value))
        end)
    elseif inst:IsA("LuaSourceContainer") then
        local cachedScr = Cache.Scripts[SafeCloneRef(inst)] or Cache.Scripts[inst]
        local finalSource = (cachedScr and cachedScr.Source) or "-- [Empty Script]"
        table.insert(chunks, string.format('<ProtectedString name="Source"><![CDATA[%s]]></ProtectedString>', string.gsub(finalSource, "]]>", "]]]]><![CDATA[>")))
    end
end

local function SerializeTreeIterative(rootInst, chunks, counterBox, totalEstimate)
    local stack = {
        { Inst = rootInst, State = "ENTER" }
    }

    while #stack > 0 do
        FrameScheduler.Checkpoint()
        local frame = stack[#stack]
        local inst = frame.Inst

        if frame.State == "ENTER" then
            local okClass, className = pcall(function() return inst.ClassName end)
            if not okClass or not className or SKIP_CLASSES[className] or IsHiddenProtectedGui(inst) then
                table.remove(stack)
            else
                local okName, instName = pcall(function() return inst.Name end)
                counterBox.Count = counterBox.Count + 1
                if (counterBox.Count % 60) == 0 then
                    FrameScheduler.ReportProgress(
                        4,
                        counterBox.Count,
                        math.max(totalEstimate, counterBox.Count),
                        string.format("Serializing XML [%d]: %s", counterBox.Count, tostring(instName or className)),
                        false
                    )
                end

                table.insert(chunks, string.format('<Item class="%s" referent="%s"><Properties>', EscapeXml(className), AllocReferent(inst)))
                AppendInstancePropertiesXml(chunks, inst, className)
                table.insert(chunks, "</Properties>")

                local synth = Cache.SynthesizedScripts[SafeCloneRef(inst)] or Cache.SynthesizedScripts[inst]
                if synth and type(synth.Source) == "string" then
                    table.insert(chunks, string.format(
                        '<Item class="Script" referent="%s"><Properties><string name="Name">%s</string><ProtectedString name="Source"><![CDATA[%s]]></ProtectedString></Properties></Item>',
                        AllocReferent(nil),
                        EscapeXml(synth.ScriptName),
                        string.gsub(synth.Source, "]]>", "]]]]><![CDATA[>")
                    ))
                end

                frame.State = "EXIT"

                local okChildren, children = pcall(function() return inst:GetChildren() end)
                if okChildren and type(children) == "table" and #children > 0 then
                    for i = #children, 1, -1 do
                        table.insert(stack, { Inst = children[i], State = "ENTER" })
                    end
                end
            end
        else
            table.insert(chunks, "</Item>")
            table.remove(stack)
        end
    end
end

local function BuildRemoteManifestModuleXml()
    local manifestLines = {
        "-- ============================================================================",
        "-- 4-PASS SMART BRAIN REMOTE COPY & API MANIFEST (Honeypot-Filtered)",
        "-- ============================================================================",
        "local RemoteManifest = {",
        string.format("    PlaceId = %d,", tonumber(game.PlaceId) or 0),
        string.format("    JobId = %q,", tostring(game.JobId or "")),
        string.format("    ExportedAt = %q,", os.date("!%Y-%m-%dT%H:%M:%SZ")),
        string.format("    TotalScriptsRead = %d,", State.Stats.ScriptsDecompiled),
        string.format("    ScriptsUnlockedBySmartBrain = %d,", State.Stats.ScriptsUnlockedByBrain),
        string.format("    BehaviorsReplicated = %d,", State.Stats.BehaviorsReplicated),
        string.format("    TotalRemotes = %d,", State.Stats.RemotesMapped),
        string.format("    QuarantinedHoneypots = %d,", State.Stats.HoneypotsQuarantined),
        "    Remotes = {"
    }

    for idx, rEntry in ipairs(State.MappedRemotes) do
        if (idx % 50) == 0 then
            FrameScheduler.Checkpoint()
        end
        local sampleCall = (rEntry.PayloadMeta and rEntry.PayloadMeta.SampleSnippet) or ("game." .. rEntry.Path .. ":FireServer()")
        table.insert(manifestLines, string.format(
            "        { Name = %q, Class = %q, Path = %q, IsHoneypot = %s, SampleCall = %q },",
            rEntry.Name,
            rEntry.ClassName,
            rEntry.Path,
            tostring(rEntry.IsHoneypot),
            sampleCall
        ))
    end

    table.insert(manifestLines, "    }")
    table.insert(manifestLines, "}")
    table.insert(manifestLines, "return RemoteManifest")

    local src = table.concat(manifestLines, "\n")
    return string.format(
        '<Item class="ModuleScript" referent="%s"><Properties><string name="Name">_RemoteCopyManifest</string><ProtectedString name="Source"><![CDATA[%s]]></ProtectedString></Properties></Item>',
        AllocReferent(nil),
        string.gsub(src, "]]>", "]]]]><![CDATA[>")
    )
end

local function BuildStudioServerRuntimeXml()
    local runtimeLines = {
        "-- ============================================================================",
        "-- [SMART BRAIN STUDIO RUNTIME] Auto-Initializes Leaderstats & Replicated Systems",
        "-- Runs automatically when Play-tested in Roblox Studio",
        "-- ============================================================================",
        "local Players = game:GetService('Players')",
        string.format("local HAS_STAGES = %s", tostring(SmartBrain.DetectedSystems.HasStages)),
        string.format("local HAS_COINS = %s", tostring(SmartBrain.DetectedSystems.HasCoins)),
        string.format("local HAS_LEADERSTATS = %s", tostring(SmartBrain.DetectedSystems.HasLeaderstats)),
        [[
if HAS_LEADERSTATS or HAS_STAGES or HAS_COINS then
    Players.PlayerAdded:Connect(function(player)
        local ls = player:FindFirstChild("leaderstats")
        if not ls then
            ls = Instance.new("Folder")
            ls.Name = "leaderstats"
            ls.Parent = player
        end
        if HAS_STAGES and not ls:FindFirstChild("Stage") then
            local st = Instance.new("IntValue")
            st.Name = "Stage"
            st.Value = 1
            st.Parent = ls
        end
        if HAS_COINS and not ls:FindFirstChild("Cash") then
            local cash = Instance.new("IntValue")
            cash.Name = "Cash"
            cash.Value = 0
            cash.Parent = ls
        end
    end)
end]]
    }

    local runtimeSrc = table.concat(runtimeLines, "\n")
    return table.concat({
        string.format('<Item class="ServerScriptService" referent="%s"><Properties><string name="Name">ServerScriptService</string></Properties>', AllocReferent(nil)),
        string.format('<Item class="Script" referent="%s"><Properties><string name="Name">_SmartBrain_StudioRuntime</string><ProtectedString name="Source"><![CDATA[%s]]></ProtectedString></Properties></Item>', AllocReferent(nil), string.gsub(runtimeSrc, "]]>", "]]]]><![CDATA[>")),
        "</Item>"
    }, "\n")
end

local function RunPass4()
    State.ActivePass = 4
    State.PassStatus[4].Status = "Running"
    FrameScheduler.ReportProgress(4, 0, 1, "Preparing ultra-detailed .rbxlx XML buffer...", true)
    AddLog("INFO", "Starting Pass 4: Ultra-Detailed Full-Map .rbxlx XML Export (Studio-Ready)...")

    local chunks = {
        '<?xml version="1.0" encoding="utf-8"?>',
        '<roblox xmlns:xmime="http://www.w3.org/2005/05/xmlmime" xmlns:xsi="http://www.w3.org/2001/XMLSchema-instance" xsi:noNamespaceSchemaLocation="http://www.roblox.com/roblox.xsd" version="4">'
    }

    local services = CollectTargetServices()
    local counterBox = { Count = 0 }
    local estimatedTotal = math.max(#Cache.ScriptList * 12, 250)

    for _, svcInfo in ipairs(services) do
        FrameScheduler.Checkpoint()
        SerializeTreeIterative(svcInfo.Instance, chunks, counterBox, estimatedTotal)
    end

    -- Include ServerScriptService runtime so synthesized server behaviors run automatically on Play in Roblox Studio
    table.insert(chunks, BuildStudioServerRuntimeXml())

    -- Include _4PassExportData folder with full Remote Manifest & Smart Brain diagnostics
    table.insert(chunks, string.format('<Item class="Folder" referent="%s"><Properties><string name="Name">_4PassExportData</string></Properties>', AllocReferent(nil)))
    table.insert(chunks, BuildRemoteManifestModuleXml())
    table.insert(chunks, "</Item>")
    table.insert(chunks, "</roblox>")

    FrameScheduler.Checkpoint(true)
    FrameScheduler.ReportProgress(4, counterBox.Count, counterBox.Count, "Assembling XML buffer & writing .rbxlx file...", true)

    local finalXml = table.concat(chunks, "\n")
    chunks = nil

    local placeId = tostring(game.PlaceId or "0")
    local fileName = string.format("%s/MapExport_%s_%s.rbxlx", CONFIG_DIR, placeId, os.date("%Y%m%d_%H%M%S"))

    if type(SafeEnv.writefile) == "function" then
        local okWrite, errWrite = pcall(function()
            if type(SafeEnv.isfolder) == "function" and type(SafeEnv.makefolder) == "function" then
                if not SafeEnv.isfolder(CONFIG_DIR) then
                    SafeEnv.makefolder(CONFIG_DIR)
                end
            end
            SafeEnv.writefile(fileName, finalXml)
        end)
        if okWrite then
            State.Stats.LastExportFile = fileName
            AddLog("INFO", string.format("Saved %s (%.2f MB, %d instances, Studio-Ready)", fileName, #finalXml / (1024 * 1024), counterBox.Count))
        else
            AddLog("ERROR", "writefile failed: " .. tostring(errWrite))
        end
    else
        State.Stats.LastExportFile = "MemoryBuffer (" .. tostring(#finalXml) .. " bytes)"
        AddLog("WARN", "writefile unavailable on executor; XML built in memory (" .. tostring(#finalXml) .. " bytes).")
    end

    State.Stats.InstancesExported = counterBox.Count
    State.PassStatus[4].Status = "Completed"
    FrameScheduler.ReportProgress(4, counterBox.Count, counterBox.Count, string.format("Exported %d instances (.rbxlx)!", counterBox.Count), true)
end

-- ============================================================================
-- 11. ORCHESTRATOR: FULL 4-PASS & SMART REMOTE COPY .RBXLX RUNNER
-- ============================================================================
local function StartPipeline(mode)
    if State.IsRunning then
        AddLog("WARN", "Pipeline is already running.")
        return
    end

    State.IsRunning = true
    State.IsPaused = false
    State.IsCancelled = false
    FrameScheduler.Reset()

    for p = 1, 4 do
        State.PassStatus[p].Progress = 0
        State.PassStatus[p].Current = 0
        State.PassStatus[p].Total = 0
        State.PassStatus[p].Status = "Queued"
        State.PassStatus[p].Detail = "Queued..."
    end
    FrameScheduler.ReportProgress(1, 0, 1, "Queued...", true)

    TrackThread(task.spawn(function()
        local startTime = os.clock()
        local ok, err = SafeCall(function()
            ResetCache()
            SmartBrain.Reset()
            SmartAntiCheatEngine.EnsureScannedAndAdapted()

            if mode == "REMOTE_COPY_ONLY" then
                -- Full Remote Copy + Smart Brain Map & Script Reconstruction + .rbxlx Export
                RunPass1()
                RunPass2()
                RunPass3()
                RunPass4()
            else
                if Config.EnablePass1 then RunPass1() else State.PassStatus[1].Status = "Skipped" end
                if Config.EnablePass2 then RunPass2() else State.PassStatus[2].Status = "Skipped" end
                if Config.EnablePass3 then RunPass3() else State.PassStatus[3].Status = "Skipped" end
                if Config.EnablePass4 then RunPass4() else State.PassStatus[4].Status = "Skipped" end
            end
        end)

        local elapsed = os.clock() - startTime
        State.Stats.LastElapsed = elapsed
        State.IsRunning = false
        State.IsPaused = false
        State.ActivePass = 0

        if not ok then
            if tostring(err):find("EXPORT_ABORTED_BY_USER") then
                AddLog("WARN", string.format("Export cancelled by user after %.2fs.", elapsed))
            else
                AddLog("ERROR", "Pipeline error: " .. tostring(err))
            end
        else
            AddLog("INFO", string.format(
                "Pipeline selesai dalam %.2fs (0 freeze) | Unlocked: %d | Cloned Behaviors: %d | File: %s",
                elapsed,
                State.Stats.ScriptsUnlockedByBrain,
                State.Stats.BehaviorsReplicated,
                State.Stats.LastExportFile
            ))
        end

        if type(OnProgressUpdated) == "function" then
            pcall(OnProgressUpdated, 0, nil, "OK")
        end
    end))
end

-- ============================================================================
-- 12. INTERACTIVE CHRISTMAS UI HUB (STEALTH MOUNT + OPAQUE IDENTITY)
-- ============================================================================
local function CreateElement(className, props, parent)
    local inst = Instance.new(className)
    for k, v in pairs(props or {}) do
        inst[k] = v
    end
    if parent then
        inst.Parent = parent
    end
    return inst
end

local function MountGuiRoot(screenGui)
    ProtectedGuiSet[screenGui] = true
    table.insert(GuiInstances, screenGui)
    if Config.StealthGui then
        if type(SafeEnv.protect_gui) == "function" then
            pcall(SafeEnv.protect_gui, screenGui)
        end
        if type(SafeEnv.gethui) == "function" then
            local okHui, hui = pcall(SafeEnv.gethui)
            if okHui and hui then
                screenGui.Parent = hui
                return
            end
        end
    end
    if CoreGui then
        local okCore = pcall(function()
            screenGui.Parent = CoreGui
        end)
        if okCore then return end
    end
    if LocalPlayer then
        local pGui = LocalPlayer:FindFirstChildOfClass("PlayerGui")
        if pGui then
            screenGui.Parent = pGui
        end
    end
end

local Colors = {
    BgMain      = Color3.fromRGB(22, 10, 14),     -- Deep Royal Velvet Noir
    BgSidebar   = Color3.fromRGB(32, 13, 19),     -- Rich Burgundy Velvet
    BgCard      = Color3.fromRGB(44, 18, 26),     -- Warm Crimson Velvet Card
    BgCardHover = Color3.fromRGB(62, 24, 35),     -- Highlighted Velvet Crimson
    Accent      = Color3.fromRGB(245, 200, 92),   -- Champagne Gold
    AccentDark  = Color3.fromRGB(178, 34, 52),    -- Imperial Christmas Ruby
    Success     = Color3.fromRGB(34, 166, 98),    -- Emerald Pine Green
    Warning     = Color3.fromRGB(255, 196, 68),   -- Warm Candlelight Gold
    Danger      = Color3.fromRGB(214, 48, 65),    -- Crimson Berry Red
    TextPrimary = Color3.fromRGB(252, 248, 242),  -- Warm Snow Ivory
    TextMuted   = Color3.fromRGB(212, 188, 178),  -- Frosted Champagne Muted
    Border      = Color3.fromRGB(212, 168, 78),   -- Metallic Gold Trim
}

local ScreenGui = CreateElement("ScreenGui", {
    Name = StealthGuiName,
    ResetOnSpawn = false,
    ZIndexBehavior = Enum.ZIndexBehavior.Sibling,
    IgnoreGuiInset = true
})
MountGuiRoot(ScreenGui)

-- ============================================================================
-- CHRISTMAS 3D ANIMATED SNOWMAN (☃️) EMBLEM BUILDER
-- ============================================================================
local Animated3DSnowmen = {}

local function CreateChristmas3DSnowmanLogo(parent, sizePx, posUDim2, anchorVec, zIndexBase)
    local z = zIndexBase or 15
    local holder = CreateElement("Frame", {
        Size = UDim2.new(0, sizePx, 0, sizePx),
        Position = posUDim2,
        AnchorPoint = anchorVec or Vector2.new(0.5, 0.5),
        BackgroundColor3 = Color3.fromRGB(34, 12, 18),
        BorderSizePixel = 0,
        ZIndex = z
    }, parent)
    CreateElement("UICorner", { CornerRadius = UDim.new(1, 0) }, holder)

    local outerStroke = CreateElement("UIStroke", {
        Color = Color3.fromRGB(248, 208, 108),
        Thickness = 1.6
    }, holder)

    -- 3D Layered Specular Sheen (Gold + Ruby + Pine Green)
    local bgGrad = CreateElement("UIGradient", {
        Color = ColorSequence.new({
            ColorSequenceKeypoint.new(0.00, Color3.fromRGB(155, 24, 42)),
            ColorSequenceKeypoint.new(0.50, Color3.fromRGB(46, 14, 22)),
            ColorSequenceKeypoint.new(1.00, Color3.fromRGB(20, 72, 48)),
        }),
        Rotation = 45
    }, holder)

    -- Soft 3D Ground Drop Shadow under the Snowman
    local groundShadow = CreateElement("Frame", {
        Size = UDim2.new(0.62, 0, 0.16, 0),
        Position = UDim2.new(0.5, 0, 0.84, 0),
        AnchorPoint = Vector2.new(0.5, 0.5),
        BackgroundColor3 = Color3.fromRGB(8, 3, 5),
        BackgroundTransparency = 0.35,
        BorderSizePixel = 0,
        ZIndex = z + 1
    }, holder)
    CreateElement("UICorner", { CornerRadius = UDim.new(1, 0) }, groundShadow)

    -- Back 3D Depth Extrusion Layer (Gives volumetric 3D rim relief)
    local depthIcon = CreateElement("TextLabel", {
        Size = UDim2.new(1, 0, 1, 0),
        Position = UDim2.new(0.5, 1.5, 0.5, 2),
        AnchorPoint = Vector2.new(0.5, 0.5),
        BackgroundTransparency = 1,
        Text = "☃️",
        TextColor3 = Color3.fromRGB(140, 175, 215),
        TextTransparency = 0.45,
        Font = Enum.Font.GothamBlack,
        TextSize = math.floor(sizePx * 0.68),
        ZIndex = z + 2
    }, holder)

    -- Main Crisp 3D Snowman Glyph
    local frontIcon = CreateElement("TextLabel", {
        Size = UDim2.new(1, 0, 1, 0),
        Position = UDim2.new(0.5, 0, 0.5, -1),
        AnchorPoint = Vector2.new(0.5, 0.5),
        BackgroundTransparency = 1,
        Text = "☃️",
        TextColor3 = Color3.fromRGB(255, 255, 255),
        Font = Enum.Font.GothamBlack,
        TextSize = math.floor(sizePx * 0.68),
        ZIndex = z + 3
    }, holder)

    local iconScale = CreateElement("UIScale", { Scale = 1 }, frontIcon)

    -- Top-Left 3D Glass Specular Highlight Dot
    local glossDot = CreateElement("Frame", {
        Size = UDim2.new(0.24, 0, 0.14, 0),
        Position = UDim2.new(0.28, 0, 0.18, 0),
        AnchorPoint = Vector2.new(0.5, 0.5),
        Rotation = -28,
        BackgroundColor3 = Color3.fromRGB(255, 252, 245),
        BackgroundTransparency = 0.55,
        BorderSizePixel = 0,
        ZIndex = z + 4
    }, holder)
    CreateElement("UICorner", { CornerRadius = UDim.new(1, 0) }, glossDot)

    table.insert(Animated3DSnowmen, {
        Holder = holder,
        Front = frontIcon,
        Depth = depthIcon,
        Scale = iconScale,
        Gradient = bgGrad,
        Stroke = outerStroke,
        Phase = #Animated3DSnowmen * 0.85
    })

    return holder
end

-- ============================================================================
-- CHRISTMAS FLOATING TOGGLE BUTTON (CLICK TO OPEN / HIDE PANEL)
-- ============================================================================
local FloatingToggleBtn = CreateElement("TextButton", {
    Name = GenerateOpaqueName(10),
    Size = UDim2.new(0, 56, 0, 56),
    Position = UDim2.new(0, 22, 0.5, -28),
    BackgroundColor3 = Color3.fromRGB(36, 12, 18),
    Text = "",
    AutoButtonColor = false,
    BorderSizePixel = 0,
    ZIndex = 50
}, ScreenGui)
CreateElement("UICorner", { CornerRadius = UDim.new(1, 0) }, FloatingToggleBtn)
CreateElement("UIStroke", { Color = Color3.fromRGB(248, 206, 102), Thickness = 2.0 }, FloatingToggleBtn)

-- 3D Snowman Emblem inside Floating Toggle
CreateChristmas3DSnowmanLogo(FloatingToggleBtn, 46, UDim2.new(0.5, 0, 0.5, 0), Vector2.new(0.5, 0.5), 51)

-- Small Christmas Status Indicator Pill at bottom of Floating Toggle
local FloatingStateTag = CreateElement("TextLabel", {
    Size = UDim2.new(0, 48, 0, 14),
    Position = UDim2.new(0.5, 0, 1, 2),
    AnchorPoint = Vector2.new(0.5, 0),
    BackgroundColor3 = Color3.fromRGB(28, 10, 15),
    Text = "MENU",
    TextColor3 = Color3.fromRGB(248, 208, 108),
    Font = Enum.Font.GothamBlack,
    TextSize = 9,
    ZIndex = 55
}, FloatingToggleBtn)
CreateElement("UICorner", { CornerRadius = UDim.new(0, 5) }, FloatingStateTag)
CreateElement("UIStroke", { Color = Color3.fromRGB(212, 168, 78), Thickness = 1 }, FloatingStateTag)

-- ============================================================================
-- MAIN CHRISTMAS PANEL (STARTS HIDDEN UNTIL FLOATING TOGGLE CLICKED)
-- ============================================================================
local HEADER_HEIGHT = 56
local CurrentPanelWidth = 700
local CurrentPanelHeight = 468
local MIN_PANEL_WIDTH = 460
local MAX_PANEL_WIDTH = 1120
local MIN_PANEL_HEIGHT = 280
local MAX_PANEL_HEIGHT = 820

-- Wrapper container so 3D Corner Snowman emblems sit cleanly on all 4 corners without clipping
local PanelShell = CreateElement("Frame", {
    Name = GenerateOpaqueName(10),
    Size = UDim2.new(0, CurrentPanelWidth, 0, CurrentPanelHeight),
    Position = UDim2.new(0.5, -math.floor(CurrentPanelWidth / 2), 0.5, -math.floor(CurrentPanelHeight / 2)),
    BackgroundTransparency = 1,
    Visible = false, -- Hidden on execute; opens smoothly when Floating Toggle is clicked
    ZIndex = 10
}, ScreenGui)

local UiScaleObj = CreateElement("UIScale", { Scale = Config.UiScale or 1.0 }, PanelShell)

local MainFrame = CreateElement("Frame", {
    Name = GenerateOpaqueName(10),
    Size = UDim2.new(1, 0, 1, 0),
    Position = UDim2.new(0, 0, 0, 0),
    BackgroundColor3 = Colors.BgMain,
    BorderSizePixel = 0,
    ClipsDescendants = true,
    ZIndex = 11
}, PanelShell)
CreateElement("UICorner", { CornerRadius = UDim.new(0, 12) }, MainFrame)
local MainBorderStroke = CreateElement("UIStroke", { Color = Colors.Border, Thickness = 1.6 }, MainFrame)

-- Christmas Subtle Royal Velvet Gradient Backdrop
CreateElement("UIGradient", {
    Color = ColorSequence.new({
        ColorSequenceKeypoint.new(0.00, Color3.fromRGB(28, 12, 17)),
        ColorSequenceKeypoint.new(0.50, Color3.fromRGB(20, 9, 13)),
        ColorSequenceKeypoint.new(1.00, Color3.fromRGB(16, 24, 20)),
    }),
    Rotation = 135
}, MainFrame)

-- 4-Corner 3D Animated Snowman (☃️) Ornaments on every corner of the Panel
local CornerTL = CreateChristmas3DSnowmanLogo(PanelShell, 28, UDim2.new(0, 2, 0, 2), Vector2.new(0.5, 0.5), 30)
local CornerTR = CreateChristmas3DSnowmanLogo(PanelShell, 28, UDim2.new(1, -2, 0, 2), Vector2.new(0.5, 0.5), 30)
local CornerBL = CreateChristmas3DSnowmanLogo(PanelShell, 28, UDim2.new(0, 2, 1, -2), Vector2.new(0.5, 0.5), 30)
local CornerBR = CreateChristmas3DSnowmanLogo(PanelShell, 28, UDim2.new(1, -2, 1, -2), Vector2.new(0.5, 0.5), 30)

local TopBar = CreateElement("Frame", {
    Name = GenerateOpaqueName(8),
    Size = UDim2.new(1, 0, 0, HEADER_HEIGHT),
    BackgroundColor3 = Colors.BgSidebar,
    BorderSizePixel = 0,
    ZIndex = 12
}, MainFrame)
CreateElement("UIGradient", {
    Color = ColorSequence.new({
        ColorSequenceKeypoint.new(0.00, Color3.fromRGB(78, 18, 30)),
        ColorSequenceKeypoint.new(0.55, Color3.fromRGB(38, 14, 21)),
        ColorSequenceKeypoint.new(1.00, Color3.fromRGB(22, 48, 34)),
    }),
    Rotation = 0
}, TopBar)

-- Header 3D Snowman Emblem next to Title
local HeaderSnowman = CreateChristmas3DSnowmanLogo(TopBar, 34, UDim2.new(0, 32, 0.5, 0), Vector2.new(0.5, 0.5), 14)

-- Row 1: Primary Menu Title ("BimSakSin Hub") + Auto-Updated Version Tag behind it
local TitleRowContainer = CreateElement("Frame", {
    Size = UDim2.new(1, -315, 0, 22),
    Position = UDim2.new(0, 56, 0, 7),
    BackgroundTransparency = 1,
    ZIndex = 13
}, TopBar)
CreateElement("UIListLayout", {
    FillDirection = Enum.FillDirection.Horizontal,
    VerticalAlignment = Enum.VerticalAlignment.Center,
    Padding = UDim.new(0, 8),
    SortOrder = Enum.SortOrder.LayoutOrder
}, TitleRowContainer)

local HubTitleLabel = CreateElement("TextLabel", {
    Size = UDim2.new(0, 0, 1, 0),
    AutomaticSize = Enum.AutomaticSize.X,
    BackgroundTransparency = 1,
    Text = SCRIPT_META.HubName,
    TextColor3 = Colors.TextPrimary,
    Font = Enum.Font.GothamBlack,
    TextSize = 15,
    TextXAlignment = Enum.TextXAlignment.Left,
    LayoutOrder = 1,
    ZIndex = 13
}, TitleRowContainer)

local VersionBadge = CreateElement("TextLabel", {
    Size = UDim2.new(0, 0, 0, 18),
    AutomaticSize = Enum.AutomaticSize.X,
    BackgroundColor3 = Color3.fromRGB(58, 20, 28),
    Text = GetFormattedScriptVersion(),
    TextColor3 = Colors.Accent,
    Font = Enum.Font.GothamBold,
    TextSize = 11,
    LayoutOrder = 2,
    ZIndex = 13
}, TitleRowContainer)
CreateElement("UICorner", { CornerRadius = UDim.new(0, 5) }, VersionBadge)
CreateElement("UIStroke", { Color = Colors.Border, Thickness = 1 }, VersionBadge)
CreateElement("UIPadding", { PaddingLeft = UDim.new(0, 7), PaddingRight = UDim.new(0, 7) }, VersionBadge)

-- Row 2: Subtitle directly beneath "BimSakSin Hub vX.X.X"
local HubSubtitleLabel = CreateElement("TextLabel", {
    Size = UDim2.new(1, -315, 0, 16),
    Position = UDim2.new(0, 56, 0, 31),
    BackgroundTransparency = 1,
    Text = SCRIPT_META.Subtitle,
    TextColor3 = Colors.Accent,
    Font = Enum.Font.GothamSemibold,
    TextSize = 10,
    TextXAlignment = Enum.TextXAlignment.Left,
    TextTruncate = Enum.TextTruncate.AtEnd,
    ZIndex = 13
}, TopBar)

-- Bottom gold hairline divider separating header from workspace
CreateElement("Frame", {
    Size = UDim2.new(1, 0, 0, 1),
    Position = UDim2.new(0, 0, 1, -1),
    BackgroundColor3 = Colors.Border,
    BorderSizePixel = 0,
    ZIndex = 13
}, TopBar)

local HeartbeatBadge = CreateElement("TextLabel", {
    Size = UDim2.new(0, 168, 0, 24),
    Position = UDim2.new(1, -252, 0.5, -12),
    BackgroundColor3 = Colors.BgCard,
    Text = "REMOTE: STANDBY [7ms]",
    TextColor3 = Colors.Warning,
    Font = Enum.Font.GothamSemibold,
    TextSize = 10,
    ZIndex = 13
}, TopBar)
CreateElement("UICorner", { CornerRadius = UDim.new(0, 6) }, HeartbeatBadge)
CreateElement("UIStroke", { Color = Color3.fromRGB(120, 92, 42), Thickness = 1 }, HeartbeatBadge)

local MinimizeBtn = CreateElement("TextButton", {
    Size = UDim2.new(0, 28, 0, 26),
    Position = UDim2.new(1, -74, 0.5, -13),
    BackgroundColor3 = Colors.BgCard,
    Text = "-",
    TextColor3 = Colors.Accent,
    Font = Enum.Font.GothamBold,
    TextSize = 16,
    ZIndex = 14
}, TopBar)
CreateElement("UICorner", { CornerRadius = UDim.new(0, 6) }, MinimizeBtn)
CreateElement("UIStroke", { Color = Colors.Border, Thickness = 1 }, MinimizeBtn)

local CloseBtn = CreateElement("TextButton", {
    Size = UDim2.new(0, 28, 0, 26),
    Position = UDim2.new(1, -40, 0.5, -13),
    BackgroundColor3 = Colors.Danger,
    Text = "X",
    TextColor3 = Colors.TextPrimary,
    Font = Enum.Font.GothamBold,
    TextSize = 13,
    ZIndex = 14
}, TopBar)
CreateElement("UICorner", { CornerRadius = UDim.new(0, 6) }, CloseBtn)

-- ============================================================================
-- BOTTOM-LEFT & BOTTOM-RIGHT INTERACTIVE RESIZE GRIP BARS
-- ============================================================================
local ResizeGripBL = CreateElement("TextButton", {
    Name = GenerateOpaqueName(8),
    Size = UDim2.new(0, 26, 0, 26),
    Position = UDim2.new(0, 0, 1, -26),
    BackgroundColor3 = Color3.fromRGB(54, 20, 30),
    BackgroundTransparency = 0.25,
    Text = "↙",
    TextColor3 = Colors.Accent,
    Font = Enum.Font.GothamBold,
    TextSize = 13,
    ZIndex = 25
}, MainFrame)
CreateElement("UICorner", { CornerRadius = UDim.new(0, 7) }, ResizeGripBL)

local ResizeGripBR = CreateElement("TextButton", {
    Name = GenerateOpaqueName(8),
    Size = UDim2.new(0, 26, 0, 26),
    Position = UDim2.new(1, -26, 1, -26),
    BackgroundColor3 = Color3.fromRGB(54, 20, 30),
    BackgroundTransparency = 0.25,
    Text = "↘",
    TextColor3 = Colors.Accent,
    Font = Enum.Font.GothamBold,
    TextSize = 13,
    ZIndex = 25
}, MainFrame)
CreateElement("UICorner", { CornerRadius = UDim.new(0, 7) }, ResizeGripBR)

-- Dragging TopBar to move PanelShell
do
    local dragging = false
    local dragInput, dragStart, startPos
    TrackConnection(TopBar.InputBegan:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
            dragging = true
            dragStart = input.Position
            startPos = PanelShell.Position
            input.Changed:Connect(function()
                if input.UserInputState == Enum.UserInputState.End then
                    dragging = false
                end
            end)
        end
    end))
    TrackConnection(TopBar.InputChanged:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch then
            dragInput = input
        end
    end))
    TrackConnection(UserInputService.InputChanged:Connect(function(input)
        if input == dragInput and dragging then
            local delta = input.Position - dragStart
            PanelShell.Position = UDim2.new(startPos.X.Scale, startPos.X.Offset + delta.X, startPos.Y.Scale, startPos.Y.Offset + delta.Y)
        end
    end))
end

-- Interactive Bottom-Left & Bottom-Right Resize Logic
local IsMinimized = false
do
    local resizingMode = nil -- "BL" or "BR"
    local resizeInput, resizeStartMouse, startSize, startPanelPos

    local function BeginResize(mode, input)
        if IsMinimized then return end
        if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
            resizingMode = mode
            resizeStartMouse = input.Position
            startSize = PanelShell.AbsoluteSize
            startPanelPos = PanelShell.Position
            input.Changed:Connect(function()
                if input.UserInputState == Enum.UserInputState.End then
                    resizingMode = nil
                end
            end)
        end
    end

    TrackConnection(ResizeGripBL.InputBegan:Connect(function(input) BeginResize("BL", input) end))
    TrackConnection(ResizeGripBR.InputBegan:Connect(function(input) BeginResize("BR", input) end))

    TrackConnection(ResizeGripBL.InputChanged:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch then
            resizeInput = input
        end
    end))
    TrackConnection(ResizeGripBR.InputChanged:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch then
            resizeInput = input
        end
    end))

    TrackConnection(UserInputService.InputChanged:Connect(function(input)
        if not resizingMode or input ~= resizeInput then return end
        local scale = (UiScaleObj and UiScaleObj.Scale > 0) and UiScaleObj.Scale or 1
        local deltaX = (input.Position.X - resizeStartMouse.X) / scale
        local deltaY = (input.Position.Y - resizeStartMouse.Y) / scale
        local baseW = startSize.X / scale
        local baseH = startSize.Y / scale

        if resizingMode == "BR" then
            local newW = math.clamp(math.floor(baseW + deltaX), MIN_PANEL_WIDTH, MAX_PANEL_WIDTH)
            local newH = math.clamp(math.floor(baseH + deltaY), MIN_PANEL_HEIGHT, MAX_PANEL_HEIGHT)
            CurrentPanelWidth = newW
            CurrentPanelHeight = newH
            PanelShell.Size = UDim2.new(0, newW, 0, newH)
        elseif resizingMode == "BL" then
            local newW = math.clamp(math.floor(baseW - deltaX), MIN_PANEL_WIDTH, MAX_PANEL_WIDTH)
            local newH = math.clamp(math.floor(baseH + deltaY), MIN_PANEL_HEIGHT, MAX_PANEL_HEIGHT)
            local actualDeltaW = newW - baseW
            CurrentPanelWidth = newW
            CurrentPanelHeight = newH
            PanelShell.Size = UDim2.new(0, newW, 0, newH)
            PanelShell.Position = UDim2.new(
                startPanelPos.X.Scale,
                startPanelPos.X.Offset - math.floor(actualDeltaW * scale),
                startPanelPos.Y.Scale,
                startPanelPos.Y.Offset
            )
        end
    end))
end

-- Smart Title-Fitted Minimize (-) / Restore (+)
local function ComputeCompactTitleWidth()
    local titleW = HubTitleLabel.TextBounds.X
    local verW = VersionBadge.AbsoluteSize.X
    if titleW <= 0 then
        titleW = #tostring(SCRIPT_META.HubName) * 9
    end
    if verW <= 0 then
        verW = 48
    end
    -- Left Snowman (56) + Title + Gap (8) + Version + Action Buttons (88)
    return math.clamp(math.ceil(56 + titleW + 8 + verW + 88), 270, 440)
end

TrackConnection(MinimizeBtn.MouseButton1Click:Connect(function()
    IsMinimized = not IsMinimized
    if IsMinimized then
        local compactW = ComputeCompactTitleWidth()
        HubSubtitleLabel.Visible = false
        HeartbeatBadge.Visible = false
        ResizeGripBL.Visible = false
        ResizeGripBR.Visible = false
        CornerBL.Visible = false
        CornerBR.Visible = false
        TitleRowContainer.Size = UDim2.new(1, -144, 0, 22)
        TitleRowContainer.Position = UDim2.new(0, 56, 0.5, -11)
        PanelShell.Size = UDim2.new(0, compactW, 0, HEADER_HEIGHT)
        MinimizeBtn.Text = "+"
    else
        HubSubtitleLabel.Visible = true
        HeartbeatBadge.Visible = true
        ResizeGripBL.Visible = true
        ResizeGripBR.Visible = true
        CornerBL.Visible = true
        CornerBR.Visible = true
        TitleRowContainer.Size = UDim2.new(1, -315, 0, 22)
        TitleRowContainer.Position = UDim2.new(0, 56, 0, 7)
        PanelShell.Size = UDim2.new(0, CurrentPanelWidth, 0, CurrentPanelHeight)
        MinimizeBtn.Text = "-"
    end
end))

-- Floating Toggle Click & Smooth Drag Logic
local function ToggleMainPanelVisibility()
    local nextVis = not PanelShell.Visible
    PanelShell.Visible = nextVis
    FloatingStateTag.Text = nextVis and "OPEN" or "MENU"
    FloatingStateTag.TextColor3 = nextVis and Colors.Success or Colors.Accent
end

do
    local fDragging = false
    local fMoved = false
    local fDragInput, fDragStart, fStartPos

    TrackConnection(FloatingToggleBtn.InputBegan:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
            fDragging = true
            fMoved = false
            fDragStart = input.Position
            fStartPos = FloatingToggleBtn.Position
            input.Changed:Connect(function()
                if input.UserInputState == Enum.UserInputState.End then
                    fDragging = false
                    if not fMoved then
                        ToggleMainPanelVisibility()
                    end
                end
            end)
        end
    end))

    TrackConnection(FloatingToggleBtn.InputChanged:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch then
            fDragInput = input
        end
    end))

    TrackConnection(UserInputService.InputChanged:Connect(function(input)
        if input == fDragInput and fDragging then
            local delta = input.Position - fDragStart
            if delta.Magnitude > 5 then
                fMoved = true
            end
            if fMoved then
                FloatingToggleBtn.Position = UDim2.new(fStartPos.X.Scale, fStartPos.X.Offset + delta.X, fStartPos.Y.Scale, fStartPos.Y.Offset + delta.Y)
            end
        end
    end))
end

-- Smooth 3D Snowman (☃️) Gentle Sway, 3D Parallax & Shimmer Loop
local SnowmanAnimTime = 0
TrackConnection(RunService.RenderStepped:Connect(function(dt)
    SnowmanAnimTime = SnowmanAnimTime + dt
    for _, item in ipairs(Animated3DSnowmen) do
        if item.Holder and item.Holder.Parent then
            local t = (SnowmanAnimTime * 2.1) + item.Phase
            local swayRot = math.sin(t) * 9.5
            local bobY = math.cos(t * 1.4) * 1.4
            local pulseScale = 1 + (math.sin(t * 1.8) * 0.055)

            item.Front.Rotation = swayRot
            item.Front.Position = UDim2.new(0.5, 0, 0.5, -1 + bobY)
            item.Depth.Rotation = swayRot * 0.85
            item.Depth.Position = UDim2.new(0.5, 1.5 - (math.sin(t) * 1.2), 0.5, 2 + bobY)
            item.Scale.Scale = pulseScale
            item.Gradient.Rotation = (SnowmanAnimTime * 42 + (item.Phase * 45)) % 360
        end
    end
end))

-- Structured Category-Grouped Navigation Sidebar
local Sidebar = CreateElement("ScrollingFrame", {
    Size = UDim2.new(0, 168, 1, -HEADER_HEIGHT),
    Position = UDim2.new(0, 0, 0, HEADER_HEIGHT),
    BackgroundColor3 = Colors.BgSidebar,
    BorderSizePixel = 0,
    ScrollBarThickness = 2,
    ScrollBarImageColor3 = Colors.Accent,
    CanvasSize = UDim2.new(0, 0, 0, 0),
    AutomaticCanvasSize = Enum.AutomaticSize.Y
}, MainFrame)
CreateElement("UIListLayout", {
    Padding = UDim.new(0, 4),
    SortOrder = Enum.SortOrder.LayoutOrder
}, Sidebar)
CreateElement("UIPadding", {
    PaddingTop = UDim.new(0, 8),
    PaddingBottom = UDim.new(0, 10),
    PaddingLeft = UDim.new(0, 8),
    PaddingRight = UDim.new(0, 8)
}, Sidebar)

local ContentArea = CreateElement("Frame", {
    Size = UDim2.new(1, -168, 1, -HEADER_HEIGHT),
    Position = UDim2.new(0, 168, 0, HEADER_HEIGHT),
    BackgroundTransparency = 1
}, MainFrame)

local Pages = {}
local TabButtons = {}

local function SwitchTab(tabKey)
    for key, page in pairs(Pages) do
        page.Visible = (key == tabKey)
    end
    for key, btn in pairs(TabButtons) do
        if key == tabKey then
            btn.BackgroundColor3 = Colors.AccentDark
            btn.TextColor3 = Colors.TextPrimary
        else
            btn.BackgroundColor3 = Colors.BgCard
            btn.TextColor3 = Colors.TextMuted
        end
    end
end

local function CreateSidebarCategoryLabel(titleText, order)
    local catLbl = CreateElement("TextLabel", {
        Size = UDim2.new(1, 0, 0, 16),
        BackgroundTransparency = 1,
        Text = "  " .. string.upper(titleText),
        TextColor3 = Colors.Accent,
        Font = Enum.Font.GothamBlack,
        TextSize = 9,
        TextXAlignment = Enum.TextXAlignment.Left,
        LayoutOrder = order
    }, Sidebar)
    return catLbl
end

local function CreateTab(key, labelText, order)
    local btn = CreateElement("TextButton", {
        Size = UDim2.new(1, 0, 0, 30),
        BackgroundColor3 = Colors.BgCard,
        Text = "  " .. labelText,
        TextColor3 = Colors.TextMuted,
        Font = Enum.Font.GothamSemibold,
        TextSize = 11,
        TextXAlignment = Enum.TextXAlignment.Left,
        LayoutOrder = order
    }, Sidebar)
    CreateElement("UICorner", { CornerRadius = UDim.new(0, 6) }, btn)

    local page = CreateElement("ScrollingFrame", {
        Size = UDim2.new(1, -16, 1, -16),
        Position = UDim2.new(0, 8, 0, 8),
        BackgroundTransparency = 1,
        BorderSizePixel = 0,
        ScrollBarThickness = 4,
        ScrollBarImageColor3 = Colors.Accent,
        CanvasSize = UDim2.new(0, 0, 0, 0),
        AutomaticCanvasSize = Enum.AutomaticSize.Y,
        Visible = false
    }, ContentArea)
    CreateElement("UIListLayout", {
        Padding = UDim.new(0, 8),
        SortOrder = Enum.SortOrder.LayoutOrder
    }, page)
    CreateElement("UIPadding", {
        PaddingBottom = UDim.new(0, 12)
    }, page)

    TabButtons[key] = btn
    Pages[key] = page

    TrackConnection(btn.MouseButton1Click:Connect(function()
        SwitchTab(key)
    end))

    return page
end

-- Structured Navigation Categories Grouped by Purpose
CreateSidebarCategoryLabel("☃️ Map & Remote Tools", 1)
local PageExport   = CreateTab("Export",      "1. 4-Pass Map Copy",    2)
local PageRemotes  = CreateTab("Remotes",     "2. Remote Copy & Spy",  3)

CreateSidebarCategoryLabel("☃️ Player & Visuals", 4)
local PageMovement = CreateTab("Movement",    "3. Fly & WalkSpeed",    5)
local PageVisuals  = CreateTab("WorldVisual", "4. Teleport & ESP",     6)

CreateSidebarCategoryLabel("☃️ System & Developer", 7)
local PageTuning   = CreateTab("Tuning",      "5. Scope & Anti-Freeze", 8)
local PageSecurity = CreateTab("Security",    "6. Anti-Detect Shields", 9)
local PageLogs     = CreateTab("Logs",        "7. Logs & JSON Config",  10)
local PageInfo     = CreateTab("Info",        "8. Info & Support Dev",  11)

local function CreateSectionBanner(parent, titleText, subtitleText, order)
    local box = CreateElement("Frame", {
        Size = UDim2.new(1, 0, 0, 38),
        BackgroundColor3 = Colors.BgSidebar,
        LayoutOrder = order
    }, parent)
    CreateElement("UICorner", { CornerRadius = UDim.new(0, 7) }, box)
    CreateElement("UIStroke", { Color = Colors.AccentDark, Thickness = 1 }, box)

    local bar = CreateElement("Frame", {
        Size = UDim2.new(0, 3, 0, 22),
        Position = UDim2.new(0, 8, 0.5, -11),
        BackgroundColor3 = Colors.Accent,
        BorderSizePixel = 0
    }, box)
    CreateElement("UICorner", { CornerRadius = UDim.new(0, 2) }, bar)

    CreateElement("TextLabel", {
        Size = UDim2.new(1, -22, 0, 18),
        Position = UDim2.new(0, 16, 0, 3),
        BackgroundTransparency = 1,
        Text = titleText,
        TextColor3 = Colors.TextPrimary,
        Font = Enum.Font.GothamBold,
        TextSize = 12,
        TextXAlignment = Enum.TextXAlignment.Left
    }, box)

    CreateElement("TextLabel", {
        Size = UDim2.new(1, -22, 0, 14),
        Position = UDim2.new(0, 16, 0, 20),
        BackgroundTransparency = 1,
        Text = subtitleText,
        TextColor3 = Colors.TextMuted,
        Font = Enum.Font.Gotham,
        TextSize = 10,
        TextXAlignment = Enum.TextXAlignment.Left
    }, box)
    return box
end

local function CreateToggleRow(parent, labelText, initialState, order, onChanged)
    local row = CreateElement("Frame", {
        Size = UDim2.new(1, 0, 0, 34),
        BackgroundColor3 = Colors.BgCard,
        LayoutOrder = order
    }, parent)
    CreateElement("UICorner", { CornerRadius = UDim.new(0, 7) }, row)

    CreateElement("TextLabel", {
        Size = UDim2.new(1, -80, 1, 0),
        Position = UDim2.new(0, 12, 0, 0),
        BackgroundTransparency = 1,
        Text = labelText,
        TextColor3 = Colors.TextPrimary,
        Font = Enum.Font.Gotham,
        TextSize = 12,
        TextXAlignment = Enum.TextXAlignment.Left
    }, row)

    local stateVal = (initialState == true)
    local pill = CreateElement("TextButton", {
        Size = UDim2.new(0, 56, 0, 22),
        Position = UDim2.new(1, -66, 0.5, -11),
        BackgroundColor3 = stateVal and Colors.Success or Colors.Border,
        Text = stateVal and "ON" or "OFF",
        TextColor3 = Colors.TextPrimary,
        Font = Enum.Font.GothamBold,
        TextSize = 11
    }, row)
    CreateElement("UICorner", { CornerRadius = UDim.new(0, 11) }, pill)

    local function SetVisualState(newState)
        stateVal = (newState == true)
        pill.BackgroundColor3 = stateVal and Colors.Success or Colors.Border
        pill.Text = stateVal and "ON" or "OFF"
    end

    TrackConnection(pill.MouseButton1Click:Connect(function()
        SetVisualState(not stateVal)
        SafeCall(onChanged, stateVal)
    end))

    return row, SetVisualState
end

local function CreateStepperSlider(parent, labelText, minVal, maxVal, stepVal, initialVal, suffix, order, onChanged)
    local card = CreateElement("Frame", {
        Size = UDim2.new(1, 0, 0, 42),
        BackgroundColor3 = Colors.BgCard,
        LayoutOrder = order
    }, parent)
    CreateElement("UICorner", { CornerRadius = UDim.new(0, 7) }, card)

    local currentVal = initialVal
    local lbl = CreateElement("TextLabel", {
        Size = UDim2.new(1, -110, 1, 0),
        Position = UDim2.new(0, 12, 0, 0),
        BackgroundTransparency = 1,
        Text = string.format("%s: %s%s", labelText, tostring(currentVal), suffix or ""),
        TextColor3 = Colors.TextPrimary,
        Font = Enum.Font.GothamSemibold,
        TextSize = 12,
        TextXAlignment = Enum.TextXAlignment.Left
    }, card)

    local minusBtn = CreateElement("TextButton", {
        Size = UDim2.new(0, 32, 0, 26),
        Position = UDim2.new(1, -78, 0.5, -13),
        BackgroundColor3 = Colors.BgCardHover,
        Text = "-",
        TextColor3 = Colors.TextPrimary,
        Font = Enum.Font.GothamBold,
        TextSize = 14
    }, card)
    CreateElement("UICorner", { CornerRadius = UDim.new(0, 6) }, minusBtn)

    local plusBtn = CreateElement("TextButton", {
        Size = UDim2.new(0, 32, 0, 26),
        Position = UDim2.new(1, -40, 0.5, -13),
        BackgroundColor3 = Colors.AccentDark,
        Text = "+",
        TextColor3 = Colors.TextPrimary,
        Font = Enum.Font.GothamBold,
        TextSize = 14
    }, card)
    CreateElement("UICorner", { CornerRadius = UDim.new(0, 6) }, plusBtn)

    local function ApplyDelta(delta)
        local raw = currentVal + delta
        raw = math.clamp(math.floor((raw / stepVal) + 0.5) * stepVal, minVal, maxVal)
        raw = tonumber(string.format("%.2f", raw)) or raw
        currentVal = raw
        lbl.Text = string.format("%s: %s%s", labelText, tostring(currentVal), suffix or "")
        SafeCall(onChanged, currentVal)
    end

    TrackConnection(minusBtn.MouseButton1Click:Connect(function() ApplyDelta(-stepVal) end))
    TrackConnection(plusBtn.MouseButton1Click:Connect(function() ApplyDelta(stepVal) end))
    return card
end

-- ============================================================================
-- TAB 1: 4-PASS FULL-MAP EXPORT & REMOTE COPY DASHBOARD
-- ============================================================================
CreateSectionBanner(PageExport, "4-PASS MAP ARCHITECT & XML EXPORTER", "Decompile Script, Mapping Remote API, AI Server Synth & Export .rbxlx", 1)

local ControlsRow = CreateElement("Frame", {
    Size = UDim2.new(1, 0, 0, 36),
    BackgroundTransparency = 1,
    LayoutOrder = 2
}, PageExport)
CreateElement("UIListLayout", {
    FillDirection = Enum.FillDirection.Horizontal,
    Padding = UDim.new(0, 6),
    SortOrder = Enum.SortOrder.LayoutOrder
}, ControlsRow)

local StartFullBtn = CreateElement("TextButton", {
    Size = UDim2.new(0.42, -4, 1, 0),
    BackgroundColor3 = Colors.AccentDark,
    Text = "START FULL 4-PASS COPY",
    TextColor3 = Colors.TextPrimary,
    Font = Enum.Font.GothamBold,
    TextSize = 11,
    LayoutOrder = 1
}, ControlsRow)
CreateElement("UICorner", { CornerRadius = UDim.new(0, 7) }, StartFullBtn)

local StartRemoteCopyBtn = CreateElement("TextButton", {
    Size = UDim2.new(0.32, -4, 1, 0),
    BackgroundColor3 = Color3.fromRGB(45, 95, 165),
    Text = "PASS 2+3 REMOTE COPY",
    TextColor3 = Colors.TextPrimary,
    Font = Enum.Font.GothamBold,
    TextSize = 10,
    LayoutOrder = 2
}, ControlsRow)
CreateElement("UICorner", { CornerRadius = UDim.new(0, 7) }, StartRemoteCopyBtn)

local PauseBtn = CreateElement("TextButton", {
    Size = UDim2.new(0.13, -3, 1, 0),
    BackgroundColor3 = Colors.Warning,
    Text = "PAUSE",
    TextColor3 = Colors.BgMain,
    Font = Enum.Font.GothamBold,
    TextSize = 10,
    LayoutOrder = 3
}, ControlsRow)
CreateElement("UICorner", { CornerRadius = UDim.new(0, 7) }, PauseBtn)

local CancelBtn = CreateElement("TextButton", {
    Size = UDim2.new(0.13, -3, 1, 0),
    BackgroundColor3 = Colors.Danger,
    Text = "STOP",
    TextColor3 = Colors.TextPrimary,
    Font = Enum.Font.GothamBold,
    TextSize = 10,
    LayoutOrder = 4
}, ControlsRow)
CreateElement("UICorner", { CornerRadius = UDim.new(0, 7) }, CancelBtn)

TrackConnection(StartFullBtn.MouseButton1Click:Connect(function()
    StartPipeline("FULL_4_PASS")
end))

TrackConnection(StartRemoteCopyBtn.MouseButton1Click:Connect(function()
    StartPipeline("REMOTE_COPY_ONLY")
end))

TrackConnection(PauseBtn.MouseButton1Click:Connect(function()
    if not State.IsRunning then return end
    State.IsPaused = not State.IsPaused
    PauseBtn.Text = State.IsPaused and "RESUME" or "PAUSE"
    AddLog("INFO", State.IsPaused and "Pipeline paused safely." or "Pipeline resumed.")
end))

TrackConnection(CancelBtn.MouseButton1Click:Connect(function()
    if not State.IsRunning then return end
    State.IsCancelled = true
    State.IsPaused = false
    PauseBtn.Text = "PAUSE"
    AddLog("WARN", "Cancellation requested; stopping at next checkpoint...")
end))

local PassUiCards = {}
for p = 1, 4 do
    local card = CreateElement("Frame", {
        Size = UDim2.new(1, 0, 0, 56),
        BackgroundColor3 = Colors.BgCard,
        LayoutOrder = p + 2
    }, PageExport)
    CreateElement("UICorner", { CornerRadius = UDim.new(0, 7) }, card)

    local titleLbl = CreateElement("TextLabel", {
        Size = UDim2.new(0.72, 0, 0, 20),
        Position = UDim2.new(0, 10, 0, 4),
        BackgroundTransparency = 1,
        Text = State.PassStatus[p].Name,
        TextColor3 = Colors.TextPrimary,
        Font = Enum.Font.GothamBold,
        TextSize = 12,
        TextXAlignment = Enum.TextXAlignment.Left
    }, card)

    local badgeLbl = CreateElement("TextLabel", {
        Size = UDim2.new(0.25, -10, 0, 18),
        Position = UDim2.new(0.75, 0, 0, 5),
        BackgroundColor3 = Colors.BgSidebar,
        Text = "IDLE 0%",
        TextColor3 = Colors.TextMuted,
        Font = Enum.Font.GothamBold,
        TextSize = 10
    }, card)
    CreateElement("UICorner", { CornerRadius = UDim.new(0, 5) }, badgeLbl)

    local detailLbl = CreateElement("TextLabel", {
        Size = UDim2.new(1, -20, 0, 16),
        Position = UDim2.new(0, 10, 0, 23),
        BackgroundTransparency = 1,
        Text = "Waiting to start...",
        TextColor3 = Colors.TextMuted,
        Font = Enum.Font.Gotham,
        TextSize = 11,
        TextXAlignment = Enum.TextXAlignment.Left,
        TextTruncate = Enum.TextTruncate.AtEnd
    }, card)

    local barBg = CreateElement("Frame", {
        Size = UDim2.new(1, -20, 0, 6),
        Position = UDim2.new(0, 10, 1, -11),
        BackgroundColor3 = Colors.BgSidebar,
        BorderSizePixel = 0
    }, card)
    CreateElement("UICorner", { CornerRadius = UDim.new(0, 3) }, barBg)

    local barFill = CreateElement("Frame", {
        Size = UDim2.new(0, 0, 1, 0),
        BackgroundColor3 = Colors.Accent,
        BorderSizePixel = 0
    }, barBg)
    CreateElement("UICorner", { CornerRadius = UDim.new(0, 3) }, barFill)

    PassUiCards[p] = {
        Title = titleLbl,
        Badge = badgeLbl,
        Detail = detailLbl,
        Fill = barFill
    }
end

local SummaryCard = CreateElement("TextLabel", {
    Size = UDim2.new(1, 0, 0, 54),
    BackgroundColor3 = Colors.BgCard,
    Text = "Summary: Scripts: 0 | Remotes: 0 | Traps Quarantined: 0 | AI Synth: 0",
    TextColor3 = Colors.TextPrimary,
    Font = Enum.Font.GothamSemibold,
    TextSize = 11,
    TextWrapped = true,
    LayoutOrder = 7
}, PageExport)
CreateElement("UICorner", { CornerRadius = UDim.new(0, 7) }, SummaryCard)

OnProgressUpdated = function(passNum, pState, spinner)
    for p = 1, 4 do
        local st = State.PassStatus[p]
        local ui = PassUiCards[p]
        if st and ui then
            local pct = math.floor((st.Progress or 0) * 100)
            ui.Fill.Size = UDim2.new(st.Progress or 0, 0, 1, 0)
            ui.Detail.Text = st.Detail or ""

            if st.Status == "Running" then
                ui.Badge.Text = string.format("[%s] %d%%", spinner or "*", pct)
                ui.Badge.TextColor3 = Colors.Accent
                ui.Fill.BackgroundColor3 = Colors.Accent
            elseif st.Status == "Completed" then
                ui.Badge.Text = "DONE 100%"
                ui.Badge.TextColor3 = Colors.Success
                ui.Fill.BackgroundColor3 = Colors.Success
            elseif st.Status == "Skipped" then
                ui.Badge.Text = "SKIPPED"
                ui.Badge.TextColor3 = Colors.Warning
            else
                ui.Badge.Text = "IDLE 0%"
                ui.Badge.TextColor3 = Colors.TextMuted
            end
        end
    end

    SummaryCard.Text = string.format(
        "Scripts: %d (Brain Unlocked: %d) | Remotes: %d (Traps: %d) | Cloned Behaviors: %d | Instances: %d | File: %s",
        State.Stats.ScriptsDecompiled,
        State.Stats.ScriptsUnlockedByBrain,
        State.Stats.RemotesMapped,
        State.Stats.HoneypotsQuarantined,
        State.Stats.BehaviorsReplicated,
        State.Stats.InstancesExported,
        State.Stats.LastExportFile
    )
end

-- ============================================================================
-- TAB 2: REMOTE COPY & LIVE SPY EXPLORER (MANUAL START + HONEYPOT-SAFE)
-- ============================================================================
CreateSectionBanner(PageRemotes, "REMOTE COPY & LIVE TRAFFIC SPY", "Standby otomatis saat masuk map — klik tombol di bawah untuk mulai merekam", 1)

local ToggleRemoteCaptureBtn = CreateElement("TextButton", {
    Size = UDim2.new(1, 0, 0, 36),
    BackgroundColor3 = Color3.fromRGB(24, 154, 84),
    Text = "▶ MULAI REMOTE COPY (STANDBY - TIDAK OTOMATIS)",
    TextColor3 = Colors.TextPrimary,
    Font = Enum.Font.GothamBold,
    TextSize = 12,
    LayoutOrder = 2
}, PageRemotes)
CreateElement("UICorner", { CornerRadius = UDim.new(0, 7) }, ToggleRemoteCaptureBtn)

local SetRemoteSpyToggleVisual = nil

local function RefreshRemoteCopyControls()
    local isActive = (State.IsRemoteCopyActive == true)
    Config.LiveRemoteSpy = isActive

    if isActive then
        ToggleRemoteCaptureBtn.BackgroundColor3 = Colors.Danger
        ToggleRemoteCaptureBtn.Text = "⏹ STOP REMOTE COPY (SEDANG MEREMOTE)"
        HeartbeatBadge.Text = string.format("REMOTE: AKTIF [%dms]", Config.FrameBudgetMs)
        HeartbeatBadge.TextColor3 = Colors.Success
    else
        ToggleRemoteCaptureBtn.BackgroundColor3 = Color3.fromRGB(24, 154, 84)
        ToggleRemoteCaptureBtn.Text = "▶ MULAI REMOTE COPY (STANDBY - TIDAK OTOMATIS)"
        HeartbeatBadge.Text = string.format("REMOTE: STANDBY [%dms]", Config.FrameBudgetMs)
        HeartbeatBadge.TextColor3 = Colors.Warning
    end

    if type(SetRemoteSpyToggleVisual) == "function" then
        SetRemoteSpyToggleVisual(isActive)
    end
end

local function SetRemoteCopyActive(enableState)
    local nextState = (enableState == true)
    if State.IsRemoteCopyActive == nextState then
        RefreshRemoteCopyControls()
        return
    end
    State.IsRemoteCopyActive = nextState
    Config.LiveRemoteSpy = nextState
    RefreshRemoteCopyControls()
    if nextState then
        SmartAntiCheatEngine.EnsureScannedAndAdapted()
        if Config.ZeroMetamethodMode then
            InstallDirectRemoteMethodHooks()
        else
            InstallSecurityAndRemoteHooks()
        end
        AddLog("INFO", "[Remote Copy] Live Remote Capture + Smart Anti-Cheat Firewall AKTIF!")
        if Config.AutoRunFullCopyOnRemoteStart and not State.IsRunning then
            AddLog("INFO", "[Smart Brain] Membaca keseluruhan map, part, property & membuka/meniru script ke .rbxlx...")
            StartPipeline("REMOTE_COPY_ONLY")
        end
    else
        AddLog("INFO", "[Remote Copy] Live Remote Capture DIHENTIKAN (Standby).")
    end
end

TrackConnection(ToggleRemoteCaptureBtn.MouseButton1Click:Connect(function()
    SetRemoteCopyActive(not State.IsRemoteCopyActive)
end))

local _, setSpyToggle = CreateToggleRow(PageRemotes, "Status Live Remote Spy (Manual Start Only)", Config.LiveRemoteSpy, 3, function(v)
    SetRemoteCopyActive(v)
end)
SetRemoteSpyToggleVisual = setSpyToggle

CreateToggleRow(PageRemotes, "Skills Otak Pintar Otomatis (Buka & Tiru Script Terkunci)", Config.SmartBrainAutoUnlock, 4, function(v)
    Config.SmartBrainAutoUnlock = v
    Config.SmartBrainBehaviorClone = v
end)

CreateToggleRow(PageRemotes, "Auto Full-Map & Script Copy (.rbxlx) Saat Mulai Remote Copy", Config.AutoRunFullCopyOnRemoteStart, 5, function(v)
    Config.AutoRunFullCopyOnRemoteStart = v
end)

local RemoteTopActions = CreateElement("Frame", {
    Size = UDim2.new(1, 0, 0, 32),
    BackgroundTransparency = 1,
    LayoutOrder = 6
}, PageRemotes)
CreateElement("UIListLayout", {
    FillDirection = Enum.FillDirection.Horizontal,
    Padding = UDim.new(0, 6)
}, RemoteTopActions)

local CopyAllRemotesBtn = CreateElement("TextButton", {
    Size = UDim2.new(0.5, -3, 1, 0),
    BackgroundColor3 = Colors.AccentDark,
    Text = "COPY SAFE REMOTES (TRAPS EXCLUDED)",
    TextColor3 = Colors.TextPrimary,
    Font = Enum.Font.GothamBold,
    TextSize = 10
}, RemoteTopActions)
CreateElement("UICorner", { CornerRadius = UDim.new(0, 6) }, CopyAllRemotesBtn)

local ClearRemotesBtn = CreateElement("TextButton", {
    Size = UDim2.new(0.5, -3, 1, 0),
    BackgroundColor3 = Colors.BgCardHover,
    Text = "CLEAR SPY BUFFER",
    TextColor3 = Colors.TextPrimary,
    Font = Enum.Font.GothamBold,
    TextSize = 11
}, RemoteTopActions)
CreateElement("UICorner", { CornerRadius = UDim.new(0, 6) }, ClearRemotesBtn)

local RemoteListBox = CreateElement("ScrollingFrame", {
    Size = UDim2.new(1, 0, 0, 190),
    BackgroundColor3 = Colors.BgCard,
    BorderSizePixel = 0,
    ScrollBarThickness = 4,
    CanvasSize = UDim2.new(0, 0, 0, 0),
    AutomaticCanvasSize = Enum.AutomaticSize.Y,
    LayoutOrder = 7
}, PageRemotes)
CreateElement("UICorner", { CornerRadius = UDim.new(0, 7) }, RemoteListBox)
CreateElement("UIListLayout", { Padding = UDim.new(0, 4) }, RemoteListBox)
CreateElement("UIPadding", { PaddingTop = UDim.new(0, 6), PaddingLeft = UDim.new(0, 6), PaddingRight = UDim.new(0, 6) }, RemoteListBox)

OnRemoteAdded = function(entry)
    local children = RemoteListBox:GetChildren()
    local rowCount = 0
    local oldestRow = nil
    for _, ch in ipairs(children) do
        if ch:IsA("TextButton") then
            rowCount = rowCount + 1
            if not oldestRow then oldestRow = ch end
        end
    end
    if rowCount >= 60 and oldestRow then
        oldestRow:Destroy()
    end

    local labelPrefix = entry.IsHoneypot and "[TRAP-WARN] " or ""
    local rowBtn = CreateElement("TextButton", {
        Size = UDim2.new(1, 0, 0, 28),
        BackgroundColor3 = entry.IsHoneypot and Color3.fromRGB(65, 28, 35) or Colors.BgSidebar,
        Text = string.format(" %s[%s] %s (%s) -> Click to Copy", labelPrefix, entry.Time, entry.Name, entry.Method),
        TextColor3 = entry.IsHoneypot and Colors.Warning or Colors.TextPrimary,
        Font = Enum.Font.Code,
        TextSize = 11,
        TextXAlignment = Enum.TextXAlignment.Left,
        TextTruncate = Enum.TextTruncate.AtEnd
    }, RemoteListBox)
    CreateElement("UICorner", { CornerRadius = UDim.new(0, 5) }, rowBtn)

    TrackConnection(rowBtn.MouseButton1Click:Connect(function()
        if type(SafeEnv.setclipboard) == "function" then
            SafeEnv.setclipboard(entry.CallCode)
            AddLog("INFO", "Copied remote call: " .. entry.CallCode)
        else
            AddLog("INFO", "Remote call: " .. entry.CallCode)
        end
    end))
end

TrackConnection(CopyAllRemotesBtn.MouseButton1Click:Connect(function()
    local dump = {}
    local skippedTraps = 0
    for _, r in ipairs(State.MappedRemotes) do
        if r.IsHoneypot then
            skippedTraps = skippedTraps + 1
            table.insert(dump, string.format("-- [QUARANTINED ANTI-CHEAT TRAP: %s] %s (Skipped for safety)", tostring(r.TrapReason), r.Path))
        else
            local sample = (r.PayloadMeta and r.PayloadMeta.SampleSnippet) or ("game." .. r.Path .. ":FireServer()")
            table.insert(dump, string.format("-- [%s] %s\n%s", r.ClassName, r.Path, sample))
        end
    end
    local text = (#dump > 0) and table.concat(dump, "\n\n") or "-- No remotes mapped yet. Run Pass 2 or Full 4-Pass first."
    if type(SafeEnv.setclipboard) == "function" then
        SafeEnv.setclipboard(text)
        AddLog("INFO", string.format("Copied %d remotes (%d traps neutralized).", #dump, skippedTraps))
    else
        AddLog("WARN", "setclipboard unavailable on this executor.")
    end
end))

TrackConnection(ClearRemotesBtn.MouseButton1Click:Connect(function()
    State.RemoteLogs = {}
    for _, ch in ipairs(RemoteListBox:GetChildren()) do
        if ch:IsA("TextButton") then
            ch:Destroy()
        end
    end
    AddLog("INFO", "Cleared live Remote Spy buffer.")
end))

-- ============================================================================
-- TAB 5: MAP SCOPE & ANTI-FREEZE FRAME TUNING
-- ============================================================================
CreateSectionBanner(PageTuning, "ENGINE PERFORMANCE & ANTI-FREEZE TUNING", "Atur batas kerja CPU per frame, timeout watchdog & skala tampilan", 1)

CreateStepperSlider(PageTuning, "Frame Budget (Lower = Smoother FPS)", 3, 20, 1, Config.FrameBudgetMs, "ms", 2, function(val)
    Config.FrameBudgetMs = val
    RefreshRemoteCopyControls()
end)

CreateStepperSlider(PageTuning, "Watchdog Skip Timeout (Per Item)", 0.5, 4.0, 0.25, Config.WatchdogTimeout, "s", 3, function(val)
    Config.WatchdogTimeout = val
end)

CreateStepperSlider(PageTuning, "UI Scale", 0.75, 1.35, 0.05, Config.UiScale, "x", 4, function(val)
    Config.UiScale = val
    UiScaleObj.Scale = val
end)

CreateSectionBanner(PageTuning, "PIPELINE PASS & SERVICE SCOPE FILTERS", "Pilih tahapan Pass dan service Roblox yang ikut dipindai", 5)

CreateToggleRow(PageTuning, "Enable Pass 1 (Decompile Client & Module Scripts)", Config.EnablePass1, 6, function(v) Config.EnablePass1 = v end)
CreateToggleRow(PageTuning, "Enable Pass 2 (Remote Copy & API Mapping)", Config.EnablePass2, 7, function(v) Config.EnablePass2 = v end)
CreateToggleRow(PageTuning, "Enable Pass 3 (Smart AI Server Script Synth)", Config.SmartAISynth, 8, function(v)
    Config.SmartAISynth = v
    Config.EnablePass3 = v
end)
CreateToggleRow(PageTuning, "Enable Pass 4 (Full-Map .rbxlx XML Export)", Config.EnablePass4, 9, function(v) Config.EnablePass4 = v end)

local orderCounter = 10
for svcName, enabled in pairs(Config.Services) do
    CreateToggleRow(PageTuning, "Service Scope: " .. svcName, enabled, orderCounter, function(v)
        Config.Services[svcName] = v
    end)
    orderCounter = orderCounter + 1
end

-- ============================================================================
-- TAB 6: SMART ADAPTIVE ANTI-DETECT & PER-MAP ANTI-CHEAT READER
-- ============================================================================
CreateSectionBanner(PageSecurity, "SMART ADAPTIVE ANTI-CHEAT READER (AUTO PER-MAP)", "Otomatis membaca model Anti-Cheat setiap map & menyesuaikan proteksi fitur", 1)

local RescanACBtn = CreateElement("TextButton", {
    Size = UDim2.new(1, 0, 0, 34),
    BackgroundColor3 = Color3.fromRGB(26, 138, 82),
    Text = "🔍 SCAN & SESUAIKAN ANTI-CHEAT MAP SEKARANG",
    TextColor3 = Colors.TextPrimary,
    Font = Enum.Font.GothamBold,
    TextSize = 11,
    LayoutOrder = 2
}, PageSecurity)
CreateElement("UICorner", { CornerRadius = UDim.new(0, 7) }, RescanACBtn)
CreateElement("UIStroke", { Color = Colors.Border, Thickness = 1 }, RescanACBtn)

CreateToggleRow(PageSecurity, "Smart Auto-Adaptive Anti-Cheat Reader (Auto-Baca Per-Map)", Config.SmartAdaptiveAntiDetect, 3, function(v)
    Config.SmartAdaptiveAntiDetect = v
    if v then
        SmartAntiCheatEngine.ScanMap(true)
    else
        SmartAntiCheatEngine.NotifyUi()
    end
end)
CreateToggleRow(PageSecurity, "Active Trap Firewall (Blokir Otomatis Remote Ban/Flag/Honeypot)", Config.ActiveTrapFirewall, 4, function(v)
    Config.ActiveTrapFirewall = v
    if v and Config.ZeroMetamethodMode then
        InstallDirectRemoteMethodHooks()
    end
    SmartAntiCheatEngine.NotifyUi()
end)
CreateToggleRow(PageSecurity, "Stealth Movement Shield (Anti-BodyMover / Anti-WalkSpeed / Anti-TP)", Config.StealthMovementShield, 5, function(v)
    Config.StealthMovementShield = v
    if v and LocalPlayer and LocalPlayer.Character then
        SmartAntiCheatEngine.ProtectLocalCharacter(LocalPlayer.Character)
    end
    SmartAntiCheatEngine.NotifyUi()
end)
CreateToggleRow(PageSecurity, "Mute Client Error & Console AC Traps (ScriptContext / LogService)", Config.NeutralizeClientACLogs, 6, function(v)
    Config.NeutralizeClientACLogs = v
    if v then
        SmartAntiCheatEngine.NeutralizeClientErrorTraps()
    end
    SmartAntiCheatEngine.NotifyUi()
end)
CreateToggleRow(PageSecurity, "Zero-Metamethod Mode (Bypass namecallInstance Detector)", Config.ZeroMetamethodMode, 7, function(v)
    Config.ZeroMetamethodMode = v
    if v then
        AddLog("INFO", "[Anti-Detect] Zero-Metamethod Mode ON (re-execute jika sebelumnya __namecall sempat terpasang).")
    else
        InstallSecurityAndRemoteHooks()
    end
    SmartAntiCheatEngine.NotifyUi()
end)
CreateToggleRow(PageSecurity, "Remote Honeypot & Anti-Cheat Trap Quarantine", Config.HoneypotFilter, 8, function(v)
    Config.HoneypotFilter = v
end)
CreateToggleRow(PageSecurity, "cloneref Weak-Table Reference Isolation", Config.UseCloneRef, 9, function(v)
    Config.UseCloneRef = v
end)
CreateToggleRow(PageSecurity, "Stealth GUI Mounting (gethui + Opaque Random Name)", Config.StealthGui, 10, function(v)
    Config.StealthGui = v
end)
CreateToggleRow(PageSecurity, "Legacy __namecall Kick Guard (Off by default - Risky)", Config.AntiKick, 11, function(v)
    Config.AntiKick = v
end)
CreateToggleRow(PageSecurity, "Legacy __namecall Teleport Guard (Off by default - Risky)", Config.BlockForcedTeleport, 12, function(v)
    Config.BlockForcedTeleport = v
end)

local DiagCard = CreateElement("TextLabel", {
    Size = UDim2.new(1, 0, 0, 195),
    AutomaticSize = Enum.AutomaticSize.Y,
    BackgroundColor3 = Colors.BgCard,
    Text = "Memuat Smart Anti-Cheat Reader...",
    TextColor3 = Colors.TextPrimary,
    Font = Enum.Font.Code,
    TextSize = 11,
    TextWrapped = true,
    TextXAlignment = Enum.TextXAlignment.Left,
    TextYAlignment = Enum.TextYAlignment.Top,
    LayoutOrder = 13
}, PageSecurity)
CreateElement("UICorner", { CornerRadius = UDim.new(0, 7) }, DiagCard)
CreateElement("UIPadding", { PaddingTop = UDim.new(0, 10), PaddingBottom = UDim.new(0, 10), PaddingLeft = UDim.new(0, 12), PaddingRight = UDim.new(0, 12) }, DiagCard)

local function RefreshSecurityDiagnostics()
    local detectedStr = (#State.SmartAC.DetectedModels > 0)
        and ("  - " .. table.concat(State.SmartAC.DetectedModels, "\n  - "))
        or "  - Belum ada scan (klik tombol Scan di atas)"

    local shieldsStr = (#State.SmartAC.ActiveCountermeasures > 0)
        and ("  ✓ " .. table.concat(State.SmartAC.ActiveCountermeasures, "\n  ✓ "))
        or "  ✓ Baseline Zero-Metamethod & gethui Isolation"

    DiagCard.Text = string.format(
        "%s (%s) — SMART ANTI-CHEAT STATUS:\n" ..
        "• Map PlaceId: %s | Last Scan: %s\n" ..
        "• Status Ancaman Map: %s\n" ..
        "• Ancaman/Trap Diblokir: %d | Sinyal AC Dibisukan: %d\n" ..
        "• Anti-Cheat Terdeteksi di Map Ini:\n%s\n" ..
        "• Model Proteksi Otomatis yang Diaktifkan:\n%s\n" ..
        "• Environment: ZeroMetamethod=%s | cloneref=%s | gethui=%s | hookfn=%s",
        SCRIPT_META.HubName,
        GetFormattedScriptVersion(),
        tostring(game.PlaceId or 0),
        tostring(State.SmartAC.LastScanTime),
        tostring(State.SmartAC.ThreatLevel),
        State.Stats.BlockedThreats,
        State.SmartAC.ACSignalsMuted,
        detectedStr,
        shieldsStr,
        tostring(Config.ZeroMetamethodMode),
        tostring(type(SafeEnv.cloneref) == "function"),
        tostring(type(SafeEnv.gethui) == "function"),
        tostring(type(SafeEnv.hookfunction) == "function")
    )
end

OnSecurityUpdated = RefreshSecurityDiagnostics
RefreshSecurityDiagnostics()

TrackConnection(RescanACBtn.MouseButton1Click:Connect(function()
    RescanACBtn.Text = "⏳ MEMINDAI ANTI-CHEAT MAP..."
    task.spawn(function()
        SmartAntiCheatEngine.ScanMap(true)
        if RescanACBtn and RescanACBtn.Parent then
            RescanACBtn.Text = "✓ ANTI-CHEAT MAP DISESUAIKAN!"
            task.delay(1.8, function()
                if RescanACBtn and RescanACBtn.Parent then
                    RescanACBtn.Text = "🔍 SCAN & SESUAIKAN ANTI-CHEAT MAP SEKARANG"
                end
            end)
        end
    end)
end))

-- ============================================================================
-- TAB 7: ERROR CONSOLE & JSON CONFIG PERSISTENCE
-- ============================================================================
CreateSectionBanner(PageLogs, "CONSOLE DIAGNOSTICS & JSON CONFIG", "Simpan pengaturan ke JSON, salin riwayat log & pantau status sistem", 1)

local ConfigBtnRow = CreateElement("Frame", {
    Size = UDim2.new(1, 0, 0, 34),
    BackgroundTransparency = 1,
    LayoutOrder = 2
}, PageLogs)
CreateElement("UIListLayout", {
    FillDirection = Enum.FillDirection.Horizontal,
    Padding = UDim.new(0, 6)
}, ConfigBtnRow)

local SaveCfgBtn = CreateElement("TextButton", {
    Size = UDim2.new(0.34, -4, 1, 0),
    BackgroundColor3 = Colors.AccentDark,
    Text = "SAVE JSON CONFIG",
    TextColor3 = Colors.TextPrimary,
    Font = Enum.Font.GothamBold,
    TextSize = 11
}, ConfigBtnRow)
CreateElement("UICorner", { CornerRadius = UDim.new(0, 6) }, SaveCfgBtn)

local CopyLogsBtn = CreateElement("TextButton", {
    Size = UDim2.new(0.33, -4, 1, 0),
    BackgroundColor3 = Colors.BgCardHover,
    Text = "COPY LOGS",
    TextColor3 = Colors.TextPrimary,
    Font = Enum.Font.GothamBold,
    TextSize = 11
}, ConfigBtnRow)
CreateElement("UICorner", { CornerRadius = UDim.new(0, 6) }, CopyLogsBtn)

local ClearLogsBtn = CreateElement("TextButton", {
    Size = UDim2.new(0.33, -4, 1, 0),
    BackgroundColor3 = Colors.Danger,
    Text = "CLEAR LOGS",
    TextColor3 = Colors.TextPrimary,
    Font = Enum.Font.GothamBold,
    TextSize = 11
}, ConfigBtnRow)
CreateElement("UICorner", { CornerRadius = UDim.new(0, 6) }, ClearLogsBtn)

local LogConsole = CreateElement("ScrollingFrame", {
    Size = UDim2.new(1, 0, 0, 280),
    BackgroundColor3 = Colors.BgCard,
    BorderSizePixel = 0,
    ScrollBarThickness = 4,
    CanvasSize = UDim2.new(0, 0, 0, 0),
    AutomaticCanvasSize = Enum.AutomaticSize.Y,
    LayoutOrder = 3
}, PageLogs)
CreateElement("UICorner", { CornerRadius = UDim.new(0, 7) }, LogConsole)
CreateElement("UIListLayout", { Padding = UDim.new(0, 3) }, LogConsole)
CreateElement("UIPadding", { PaddingTop = UDim.new(0, 6), PaddingLeft = UDim.new(0, 8), PaddingRight = UDim.new(0, 8) }, LogConsole)

OnLogAdded = function(entry)
    local existing = 0
    local oldest = nil
    for _, ch in ipairs(LogConsole:GetChildren()) do
        if ch:IsA("TextLabel") then
            existing = existing + 1
            if not oldest then oldest = ch end
        end
    end
    if existing >= MAX_LOGS and oldest then
        oldest:Destroy()
    end

    local color = Colors.TextPrimary
    if entry.Level == "WARN" then color = Colors.Warning end
    if entry.Level == "ERROR" then color = Colors.Danger end

    local lbl = CreateElement("TextLabel", {
        Size = UDim2.new(1, 0, 0, 18),
        BackgroundTransparency = 1,
        Text = string.format("[%s][%s] %s", entry.Time, entry.Level, entry.Message),
        TextColor3 = color,
        Font = Enum.Font.Code,
        TextSize = 11,
        TextXAlignment = Enum.TextXAlignment.Left,
        TextWrapped = true,
        AutomaticSize = Enum.AutomaticSize.Y
    }, LogConsole)
    return lbl
end

TrackConnection(SaveCfgBtn.MouseButton1Click:Connect(SaveConfig))

TrackConnection(CopyLogsBtn.MouseButton1Click:Connect(function()
    local lines = {}
    for _, l in ipairs(State.Logs) do
        table.insert(lines, string.format("[%s][%s] %s", l.Time, l.Level, l.Message))
    end
    if type(SafeEnv.setclipboard) == "function" then
        SafeEnv.setclipboard(table.concat(lines, "\n"))
        AddLog("INFO", "Copied console logs to clipboard.")
    end
end))

TrackConnection(ClearLogsBtn.MouseButton1Click:Connect(function()
    State.Logs = {}
    for _, ch in ipairs(LogConsole:GetChildren()) do
        if ch:IsA("TextLabel") then ch:Destroy() end
    end
end))

TrackConnection(UserInputService.InputBegan:Connect(function(input, gp)
    if not gp and input.KeyCode == Enum.KeyCode.RightShift then
        ToggleMainPanelVisibility()
    end
end))

-- ============================================================================
-- TAB 8: PROFESSIONAL DEVELOPER INFORMATION & DONATION SUPPORT
-- ============================================================================
CreateSectionBanner(PageInfo, "INFORMASI DEVELOPER & DUKUNGAN DONASI", "Portal resmi komunitas, pembaruan script & dukungan kreator BimSakSin Hub", 1)

local CreatorOverviewCard = CreateElement("Frame", {
    Size = UDim2.new(1, 0, 0, 78),
    BackgroundColor3 = Colors.BgCard,
    LayoutOrder = 2
}, PageInfo)
CreateElement("UICorner", { CornerRadius = UDim.new(0, 8) }, CreatorOverviewCard)
CreateElement("UIStroke", { Color = Colors.Border, Thickness = 1.2 }, CreatorOverviewCard)

CreateElement("TextLabel", {
    Size = UDim2.new(1, -24, 0, 20),
    Position = UDim2.new(0, 12, 0, 8),
    BackgroundTransparency = 1,
    Text = string.format("☃️  %s %s — Official Developer Portal", SCRIPT_META.HubName, GetFormattedScriptVersion()),
    TextColor3 = Colors.Accent,
    Font = Enum.Font.GothamBold,
    TextSize = 12,
    TextXAlignment = Enum.TextXAlignment.Left
}, CreatorOverviewCard)

CreateElement("TextLabel", {
    Size = UDim2.new(1, -24, 0, 42),
    Position = UDim2.new(0, 12, 0, 28),
    BackgroundTransparency = 1,
    Text = "Terima kasih telah menggunakan BimSakSin Hub. Bergabunglah di komunitas resmi untuk mendapatkan update script terbaru, melaporkan bug, atau memberikan dukungan donasi agar developer semakin semangat berkarya.",
    TextColor3 = Colors.TextPrimary,
    Font = Enum.Font.Gotham,
    TextSize = 10,
    TextWrapped = true,
    TextXAlignment = Enum.TextXAlignment.Left,
    TextYAlignment = Enum.TextYAlignment.Top
}, CreatorOverviewCard)

local function CreateProfessionalLinkCard(parent, badgeTag, titleText, descText, urlText, btnLabel, accentColor, order)
    local card = CreateElement("Frame", {
        Size = UDim2.new(1, 0, 0, 74),
        BackgroundColor3 = Colors.BgCard,
        LayoutOrder = order
    }, parent)
    CreateElement("UICorner", { CornerRadius = UDim.new(0, 8) }, card)
    CreateElement("UIStroke", { Color = Color3.fromRGB(95, 68, 42), Thickness = 1 }, card)

    local leftStripe = CreateElement("Frame", {
        Size = UDim2.new(0, 4, 1, -16),
        Position = UDim2.new(0, 8, 0, 8),
        BackgroundColor3 = accentColor,
        BorderSizePixel = 0
    }, card)
    CreateElement("UICorner", { CornerRadius = UDim.new(0, 2) }, leftStripe)

    local tagPill = CreateElement("TextLabel", {
        Size = UDim2.new(0, 76, 0, 18),
        Position = UDim2.new(0, 20, 0, 8),
        BackgroundColor3 = Colors.BgSidebar,
        Text = badgeTag,
        TextColor3 = accentColor,
        Font = Enum.Font.GothamBlack,
        TextSize = 9
    }, card)
    CreateElement("UICorner", { CornerRadius = UDim.new(0, 4) }, tagPill)

    CreateElement("TextLabel", {
        Size = UDim2.new(1, -210, 0, 18),
        Position = UDim2.new(0, 102, 0, 8),
        BackgroundTransparency = 1,
        Text = titleText,
        TextColor3 = Colors.TextPrimary,
        Font = Enum.Font.GothamBold,
        TextSize = 12,
        TextXAlignment = Enum.TextXAlignment.Left,
        TextTruncate = Enum.TextTruncate.AtEnd
    }, card)

    CreateElement("TextLabel", {
        Size = UDim2.new(1, -135, 0, 16),
        Position = UDim2.new(0, 20, 0, 29),
        BackgroundTransparency = 1,
        Text = descText,
        TextColor3 = Colors.TextMuted,
        Font = Enum.Font.Gotham,
        TextSize = 10,
        TextXAlignment = Enum.TextXAlignment.Left,
        TextTruncate = Enum.TextTruncate.AtEnd
    }, card)

    local urlBox = CreateElement("TextBox", {
        Size = UDim2.new(1, -135, 0, 20),
        Position = UDim2.new(0, 20, 0, 47),
        BackgroundColor3 = Colors.BgSidebar,
        Text = urlText,
        TextColor3 = Colors.Accent,
        Font = Enum.Font.Code,
        TextSize = 10,
        TextXAlignment = Enum.TextXAlignment.Left,
        TextEditable = false,
        ClearTextOnFocus = false
    }, card)
    CreateElement("UICorner", { CornerRadius = UDim.new(0, 4) }, urlBox)
    CreateElement("UIPadding", { PaddingLeft = UDim.new(0, 6), PaddingRight = UDim.new(0, 6) }, urlBox)

    local copyBtn = CreateElement("TextButton", {
        Size = UDim2.new(0, 102, 0, 32),
        Position = UDim2.new(1, -112, 0.5, -16),
        BackgroundColor3 = accentColor,
        Text = btnLabel,
        TextColor3 = Colors.TextPrimary,
        Font = Enum.Font.GothamBold,
        TextSize = 10
    }, card)
    CreateElement("UICorner", { CornerRadius = UDim.new(0, 6) }, copyBtn)

    TrackConnection(copyBtn.MouseButton1Click:Connect(function()
        if type(SafeEnv.setclipboard) == "function" then
            SafeEnv.setclipboard(urlText)
            AddLog("INFO", string.format("[Info Dev] Link %s disalin ke clipboard: %s", badgeTag, urlText))
            copyBtn.Text = "✓ TERSALIN!"
            copyBtn.BackgroundColor3 = Colors.Success
            task.delay(1.8, function()
                if copyBtn and copyBtn.Parent then
                    copyBtn.Text = btnLabel
                    copyBtn.BackgroundColor3 = accentColor
                end
            end)
        else
            pcall(function()
                urlBox:CaptureFocus()
                urlBox.SelectionStart = 1
                urlBox.CursorPosition = #urlText + 1
            end)
            AddLog("INFO", string.format("[Info Dev] %s: %s", badgeTag, urlText))
        end
    end))

    return card
end

CreateProfessionalLinkCard(
    PageInfo,
    "DISCORD",
    "Official Discord Server",
    "Komunitas diskusi, pengumuman update script & bantuan teknis",
    DEV_INFO.Discord,
    "SALIN DISCORD",
    Color3.fromRGB(88, 101, 242),
    3
)

CreateProfessionalLinkCard(
    PageInfo,
    "DONASI DEV",
    "Linktr.ee — Dukungan Kreator",
    "Dukung pengembangan script melalui donasi agar terus update",
    DEV_INFO.Linktree,
    "SALIN LINKTR.EE",
    Color3.fromRGB(34, 158, 92),
    4
)

CreateProfessionalLinkCard(
    PageInfo,
    "TELEGRAM",
    "Telegram Official Contact & Info",
    "Kanal informasi resmi, kontak developer & layanan wiisshop",
    DEV_INFO.Telegram,
    "SALIN TELEGRAM",
    Color3.fromRGB(36, 152, 214),
    5
)

local CopyAllLinksBtn = CreateElement("TextButton", {
    Size = UDim2.new(1, 0, 0, 32),
    BackgroundColor3 = Colors.AccentDark,
    Text = "📋 SALIN SEMUA KONTAK & LINK DONASI DEVELOPER",
    TextColor3 = Colors.TextPrimary,
    Font = Enum.Font.GothamBold,
    TextSize = 11,
    LayoutOrder = 6
}, PageInfo)
CreateElement("UICorner", { CornerRadius = UDim.new(0, 7) }, CopyAllLinksBtn)
CreateElement("UIStroke", { Color = Colors.Border, Thickness = 1 }, CopyAllLinksBtn)

TrackConnection(CopyAllLinksBtn.MouseButton1Click:Connect(function()
    local bundleText = table.concat({
        string.format("=== %s (%s) — Official Links ===", SCRIPT_META.HubName, GetFormattedScriptVersion()),
        "Discord  : " .. DEV_INFO.Discord,
        "Linktr.ee: " .. DEV_INFO.Linktree,
        "Telegram : " .. DEV_INFO.Telegram
    }, "\n")
    if type(SafeEnv.setclipboard) == "function" then
        SafeEnv.setclipboard(bundleText)
        AddLog("INFO", "[Info Dev] Semua link resmi & donasi developer disalin ke clipboard.")
        CopyAllLinksBtn.Text = "✓ SEMUA LINK RESMI BERHASIL DISALIN!"
        CopyAllLinksBtn.BackgroundColor3 = Colors.Success
        task.delay(2.0, function()
            if CopyAllLinksBtn and CopyAllLinksBtn.Parent then
                CopyAllLinksBtn.Text = "📋 SALIN SEMUA KONTAK & LINK DONASI DEVELOPER"
                CopyAllLinksBtn.BackgroundColor3 = Colors.AccentDark
            end
        end)
    else
        AddLog("INFO", bundleText)
    end
end))

-- ============================================================================
-- 13. ADMIN SMOOTH FLY, UNLIMITED SPEED, CROSS-REALM TP & CUSTOM ESP ENGINE
-- ============================================================================
local FeatureRuntime = {
    -- 1. Admin Smooth Camera-Analog Fly
    Fly = {
        Active = false,
        CurrentVel = Vector3.zero,
        BodyGyro = nil,
        BodyVelocity = nil,
        RenderConn = nil,
        NoClipConn = nil,
        AscendHeld = false,
        DescendHeld = false,
    },
    -- 2. Unlimited WalkSpeed
    Speed = {
        Active = false,
        HeartbeatConn = nil,
        CharAddedConn = nil,
    },
    -- 3. Cross-Realm / Multi-World Player Teleport
    Teleport = {
        SelectedPlayer = nil,
        LoopFollowActive = false,
        LoopConn = nil,
        PlayerRows = {},
    },
    -- 4. Custom Unlimited-Distance ESP
    Esp = {
        Active = false,
        Entries = {}, -- [Player] = { Gui, Highlight, NameFrame, NameLabel, DistLabel, BorderGradient, Conns }
        CharAddedConns = {}, -- [Player] = RBXScriptConnection (prevents duplicate listeners on toggle)
        RenderConn = nil,
        PlayerAddedConn = nil,
        PlayerRemovingConn = nil,
    }
}

local function GetLocalCharacterAndParts()
    local lp = Players and Players.LocalPlayer
    if not lp then return nil, nil, nil end
    local char = lp.Character
    if not char then return nil, nil, nil end
    local hum = char:FindFirstChildOfClass("Humanoid")
    local root = char:FindFirstChild("HumanoidRootPart") or char.PrimaryPart or char:FindFirstChildWhichIsA("BasePart")
    return char, hum, root
end

local function CreateUnlimitedSpeedInputCard(parent, labelText, initialVal, presets, order, onValueApplied)
    local card = CreateElement("Frame", {
        Size = UDim2.new(1, 0, 0, 68),
        BackgroundColor3 = Colors.BgCard,
        LayoutOrder = order
    }, parent)
    CreateElement("UICorner", { CornerRadius = UDim.new(0, 7) }, card)

    local statusLbl = CreateElement("TextLabel", {
        Size = UDim2.new(1, -185, 0, 26),
        Position = UDim2.new(0, 12, 0, 6),
        BackgroundTransparency = 1,
        Text = string.format("%s: %s (Tanpa Batas)", labelText, tostring(initialVal)),
        TextColor3 = Colors.TextPrimary,
        Font = Enum.Font.GothamSemibold,
        TextSize = 12,
        TextXAlignment = Enum.TextXAlignment.Left
    }, card)

    local inputBox = CreateElement("TextBox", {
        Size = UDim2.new(0, 96, 0, 24),
        Position = UDim2.new(1, -172, 0, 7),
        BackgroundColor3 = Colors.BgSidebar,
        PlaceholderText = "Bebas angka...",
        PlaceholderColor3 = Colors.TextMuted,
        Text = tostring(initialVal),
        TextColor3 = Colors.Accent,
        Font = Enum.Font.GothamBold,
        TextSize = 12,
        ClearTextOnFocus = false
    }, card)
    CreateElement("UICorner", { CornerRadius = UDim.new(0, 5) }, inputBox)
    CreateElement("UIStroke", { Color = Colors.Border, Thickness = 1 }, inputBox)

    local applyBtn = CreateElement("TextButton", {
        Size = UDim2.new(0, 64, 0, 24),
        Position = UDim2.new(1, -72, 0, 7),
        BackgroundColor3 = Colors.AccentDark,
        Text = "TERAPKAN",
        TextColor3 = Colors.TextPrimary,
        Font = Enum.Font.GothamBold,
        TextSize = 10
    }, card)
    CreateElement("UICorner", { CornerRadius = UDim.new(0, 5) }, applyBtn)

    local presetRow = CreateElement("Frame", {
        Size = UDim2.new(1, -24, 0, 24),
        Position = UDim2.new(0, 12, 0, 37),
        BackgroundTransparency = 1
    }, card)
    CreateElement("UIListLayout", {
        FillDirection = Enum.FillDirection.Horizontal,
        Padding = UDim.new(0, 5),
        SortOrder = Enum.SortOrder.LayoutOrder
    }, presetRow)

    local function CommitNumber(num)
        local parsed = tonumber(num)
        if not parsed or parsed ~= parsed or parsed == math.huge or parsed == -math.huge then
            AddLog("WARN", "Masukkan angka valid untuk " .. labelText)
            return
        end
        if parsed < 0 then parsed = math.abs(parsed) end
        inputBox.Text = tostring(parsed)
        statusLbl.Text = string.format("%s: %s (Tanpa Batas)", labelText, tostring(parsed))
        SafeCall(onValueApplied, parsed)
    end

    TrackConnection(applyBtn.MouseButton1Click:Connect(function()
        CommitNumber(inputBox.Text)
    end))

    TrackConnection(inputBox.FocusLost:Connect(function()
        CommitNumber(inputBox.Text)
    end))

    for idx, pVal in ipairs(presets) do
        local pBtn = CreateElement("TextButton", {
            Size = UDim2.new(0, 58, 1, 0),
            BackgroundColor3 = Colors.BgCardHover,
            Text = tostring(pVal),
            TextColor3 = Colors.TextPrimary,
            Font = Enum.Font.GothamSemibold,
            TextSize = 10,
            LayoutOrder = idx
        }, presetRow)
        CreateElement("UICorner", { CornerRadius = UDim.new(0, 5) }, pBtn)
        TrackConnection(pBtn.MouseButton1Click:Connect(function()
            CommitNumber(pVal)
        end))
    end

    return card, CommitNumber
end

-- ----------------------------------------------------------------------------
-- MODULE 1: ADMIN SMOOTH CAMERA-ANALOG FLY (ADAPTIVE ANTI-DETECT + NO-CLIP)
-- ----------------------------------------------------------------------------
local function RestoreCharacterCollisionStates()
    local c = Players and Players.LocalPlayer and Players.LocalPlayer.Character
    if not c then return end
    for _, part in ipairs(c:GetDescendants()) do
        if part:IsA("BasePart") then
            local orig = SmartAntiCheatEngine.OriginalPartCollide[part]
            if orig ~= nil then
                pcall(function() part.CanCollide = orig end)
                SmartAntiCheatEngine.OriginalPartCollide[part] = nil
            end
        end
    end
end

local function CleanupFlyInstances()
    if FeatureRuntime.Fly.RenderConn then
        pcall(function() FeatureRuntime.Fly.RenderConn:Disconnect() end)
        FeatureRuntime.Fly.RenderConn = nil
    end
    if FeatureRuntime.Fly.NoClipConn then
        pcall(function() FeatureRuntime.Fly.NoClipConn:Disconnect() end)
        FeatureRuntime.Fly.NoClipConn = nil
    end
    if FeatureRuntime.Fly.BodyGyro then
        pcall(function() FeatureRuntime.Fly.BodyGyro:Destroy() end)
        FeatureRuntime.Fly.BodyGyro = nil
    end
    if FeatureRuntime.Fly.BodyVelocity then
        pcall(function() FeatureRuntime.Fly.BodyVelocity:Destroy() end)
        FeatureRuntime.Fly.BodyVelocity = nil
    end
    FeatureRuntime.Fly.CurrentVel = Vector3.zero
    RestoreCharacterCollisionStates()
    local _, hum, root = GetLocalCharacterAndParts()
    if hum then
        pcall(function() hum.PlatformStand = false end)
    end
    if root then
        pcall(function()
            root.AssemblyLinearVelocity = Vector3.zero
            root.AssemblyAngularVelocity = Vector3.zero
        end)
    end
end

local function ShouldUseStealthCFrameFly()
    return (Config.SmartAdaptiveAntiDetect and Config.StealthMovementShield)
        or SmartAntiCheatEngine.HasModel("BodyMoverWatcher")
        or SmartAntiCheatEngine.HasModel("WalkSpeedPropertyAC")
end

local function SetAdminFlyEnabled(enableState)
    local nextState = (enableState == true)
    Config.FlyEnabled = nextState
    FeatureRuntime.Fly.Active = nextState

    CleanupFlyInstances()
    if not nextState then
        AddLog("INFO", "[Admin Fly] Dimatikan.")
        return
    end

    SmartAntiCheatEngine.EnsureScannedAndAdapted()

    local char, hum, root = GetLocalCharacterAndParts()
    if not char or not root then
        AddLog("WARN", "[Admin Fly] Karakter belum siap, menunggu spawn...")
    else
        SmartAntiCheatEngine.ProtectLocalCharacter(char)
    end

    -- Smooth NoClip loop with original CanCollide state tracking & anti-detect signal muting
    FeatureRuntime.Fly.NoClipConn = TrackConnection(RunService.Stepped:Connect(function()
        if not FeatureRuntime.Fly.Active then return end
        local c = Players and Players.LocalPlayer and Players.LocalPlayer.Character
        if not c then return end
        if Config.FlyNoClip then
            for _, part in ipairs(c:GetDescendants()) do
                if part:IsA("BasePart") then
                    if SmartAntiCheatEngine.OriginalPartCollide[part] == nil then
                        SmartAntiCheatEngine.OriginalPartCollide[part] = part.CanCollide
                    end
                    if part.CanCollide then
                        part.CanCollide = false
                    end
                end
            end
        else
            RestoreCharacterCollisionStates()
        end
    end))

    -- Camera-Analog Smooth RenderStepped Flight Controller (Auto-Adapts Stealth CFrame vs BodyMover)
    FeatureRuntime.Fly.RenderConn = TrackConnection(RunService.RenderStepped:Connect(function(dt)
        if not FeatureRuntime.Fly.Active then return end
        local c, h, r = GetLocalCharacterAndParts()
        if not c or not r then return end

        local cam = workspace.CurrentCamera
        if not cam then return end

        local moveDir = Vector3.zero
        local forward = cam.CFrame.LookVector
        local right = cam.CFrame.RightVector
        local up = Vector3.new(0, 1, 0)

        -- 1. Keyboard WASD + Space / LeftControl / E / Q
        if not UserInputService:GetFocusedTextBox() then
            if UserInputService:IsKeyDown(Enum.KeyCode.W) then moveDir = moveDir + forward end
            if UserInputService:IsKeyDown(Enum.KeyCode.S) then moveDir = moveDir - forward end
            if UserInputService:IsKeyDown(Enum.KeyCode.D) then moveDir = moveDir + right end
            if UserInputService:IsKeyDown(Enum.KeyCode.A) then moveDir = moveDir - right end
            if UserInputService:IsKeyDown(Enum.KeyCode.Space) or UserInputService:IsKeyDown(Enum.KeyCode.E) then
                moveDir = moveDir + up
            end
            if UserInputService:IsKeyDown(Enum.KeyCode.LeftControl) or UserInputService:IsKeyDown(Enum.KeyCode.Q) then
                moveDir = moveDir - up
            end
        end

        -- 2. Mobile / Analog Thumbstick Integration (Humanoid.MoveDirection mapped to 3D Camera LookVector)
        if moveDir.Magnitude < 0.01 and h and h.MoveDirection.Magnitude > 0.01 then
            local md = h.MoveDirection
            local camFlatForward = Vector3.new(forward.X, 0, forward.Z)
            local camFlatRight = Vector3.new(right.X, 0, right.Z)
            if camFlatForward.Magnitude > 0.001 then camFlatForward = camFlatForward.Unit end
            if camFlatRight.Magnitude > 0.001 then camFlatRight = camFlatRight.Unit end

            local forwardWeight = md:Dot(camFlatForward)
            local rightWeight = md:Dot(camFlatRight)
            moveDir = (forward * forwardWeight) + (right * rightWeight)
        end

        if FeatureRuntime.Fly.AscendHeld then
            moveDir = moveDir + up
        end
        if FeatureRuntime.Fly.DescendHeld then
            moveDir = moveDir - up
        end

        if moveDir.Magnitude > 1 then
            moveDir = moveDir.Unit
        end

        local speed = tonumber(Config.FlySpeed) or 65
        local targetVel = moveDir * speed
        local smoothFactor = math.clamp((tonumber(Config.FlySmoothness) or 0.18) * (dt * 60), 0.04, 1.0)
        FeatureRuntime.Fly.CurrentVel = FeatureRuntime.Fly.CurrentVel:Lerp(targetVel, smoothFactor)

        if ShouldUseStealthCFrameFly() then
            -- ZERO-INSTANCE STEALTH FLIGHT: No BodyVelocity, No BodyGyro, No PlatformStand = true!
            -- Bypasses ChildAdded BodyMover watchers & PlatformStand property detectors across all maps.
            if FeatureRuntime.Fly.BodyGyro then
                pcall(function() FeatureRuntime.Fly.BodyGyro:Destroy() end)
                FeatureRuntime.Fly.BodyGyro = nil
            end
            if FeatureRuntime.Fly.BodyVelocity then
                pcall(function() FeatureRuntime.Fly.BodyVelocity:Destroy() end)
                FeatureRuntime.Fly.BodyVelocity = nil
            end
            pcall(function()
                r.AssemblyLinearVelocity = Vector3.zero
                r.AssemblyAngularVelocity = Vector3.zero
                local nextPos = r.Position + (FeatureRuntime.Fly.CurrentVel * dt)
                local targetLook = CFrame.lookAt(nextPos, nextPos + cam.CFrame.LookVector)
                r.CFrame = r.CFrame:Lerp(targetLook, math.clamp(smoothFactor * 1.35, 0.08, 1.0))
            end)
        else
            -- Classic BodyGyro + BodyVelocity mode when StealthMovementShield is explicitly turned OFF
            if not FeatureRuntime.Fly.BodyGyro or FeatureRuntime.Fly.BodyGyro.Parent ~= r then
                if FeatureRuntime.Fly.BodyGyro then pcall(function() FeatureRuntime.Fly.BodyGyro:Destroy() end) end
                local bg = Instance.new("BodyGyro")
                bg.P = 9e4
                bg.MaxTorque = Vector3.new(9e9, 9e9, 9e9)
                bg.CFrame = r.CFrame
                bg.Parent = r
                FeatureRuntime.Fly.BodyGyro = bg
            end

            if not FeatureRuntime.Fly.BodyVelocity or FeatureRuntime.Fly.BodyVelocity.Parent ~= r then
                if FeatureRuntime.Fly.BodyVelocity then pcall(function() FeatureRuntime.Fly.BodyVelocity:Destroy() end) end
                local bv = Instance.new("BodyVelocity")
                bv.MaxForce = Vector3.new(9e9, 9e9, 9e9)
                bv.Velocity = Vector3.zero
                bv.Parent = r
                FeatureRuntime.Fly.BodyVelocity = bv
            end

            if h then
                h.PlatformStand = true
            end

            FeatureRuntime.Fly.BodyVelocity.Velocity = FeatureRuntime.Fly.CurrentVel
            FeatureRuntime.Fly.BodyGyro.CFrame = FeatureRuntime.Fly.BodyGyro.CFrame:Lerp(cam.CFrame, math.clamp(smoothFactor * 1.35, 0.08, 1.0))
        end
    end))

    local flyModeLabel = ShouldUseStealthCFrameFly() and "Stealth Zero-BodyMover Mode" or "Classic BodyMover Mode"
    AddLog("INFO", string.format("[Admin Fly] Aktif! Speed: %s (%s).", tostring(Config.FlySpeed), flyModeLabel))
end

-- ----------------------------------------------------------------------------
-- MODULE 2: UNLIMITED WALKSPEED / SPEED HACK (ADAPTIVE ANTI-PROPERTY SHIELD)
-- ----------------------------------------------------------------------------
local function ShouldUseStealthCFrameStride()
    return (Config.SmartAdaptiveAntiDetect and Config.StealthMovementShield)
        and SmartAntiCheatEngine.HasModel("WalkSpeedPropertyAC")
end

local function ApplyWalkSpeedNow()
    local char, hum, _ = GetLocalCharacterAndParts()
    if hum then
        SmartAntiCheatEngine.ProtectLocalCharacter(char)
        if not ShouldUseStealthCFrameStride() then
            pcall(function()
                hum.WalkSpeed = tonumber(Config.WalkSpeedValue) or 16
            end)
        end
    end
end

local function SetUnlimitedWalkSpeedEnabled(enableState)
    local nextState = (enableState == true)
    Config.WalkSpeedEnabled = nextState
    FeatureRuntime.Speed.Active = nextState

    if FeatureRuntime.Speed.HeartbeatConn then
        pcall(function() FeatureRuntime.Speed.HeartbeatConn:Disconnect() end)
        FeatureRuntime.Speed.HeartbeatConn = nil
    end
    if FeatureRuntime.Speed.CharAddedConn then
        pcall(function() FeatureRuntime.Speed.CharAddedConn:Disconnect() end)
        FeatureRuntime.Speed.CharAddedConn = nil
    end

    if nextState then
        SmartAntiCheatEngine.EnsureScannedAndAdapted()
        ApplyWalkSpeedNow()
        FeatureRuntime.Speed.HeartbeatConn = TrackConnection(RunService.Heartbeat:Connect(function(dt)
            if not FeatureRuntime.Speed.Active then return end
            local _, hum, root = GetLocalCharacterAndParts()
            if not hum then return end

            local desiredSpeed = tonumber(Config.WalkSpeedValue) or 16
            if ShouldUseStealthCFrameStride() then
                -- Map has strict Humanoid.WalkSpeed AC: keep hum.WalkSpeed at native 16 and apply smooth CFrame stride!
                if root and hum.MoveDirection.Magnitude > 0.01 and desiredSpeed > 16 then
                    local extraSpeed = desiredSpeed - 16
                    pcall(function()
                        root.CFrame = root.CFrame + (hum.MoveDirection * (extraSpeed * dt))
                    end)
                end
            else
                if hum.WalkSpeed ~= desiredSpeed then
                    pcall(function()
                        hum.WalkSpeed = desiredSpeed
                    end)
                end
            end
        end))
        if LocalPlayer then
            FeatureRuntime.Speed.CharAddedConn = TrackConnection(LocalPlayer.CharacterAdded:Connect(function()
                task.wait(0.15)
                if FeatureRuntime.Speed.Active then
                    ApplyWalkSpeedNow()
                end
            end))
        end
        local spdMode = ShouldUseStealthCFrameStride() and "Stealth CFrame-Stride (WalkSpeed=16 Native)" or "Signal-Muted Direct WalkSpeed"
        AddLog("INFO", string.format("[WalkSpeed] Aktif pada kecepatan %s (%s).", tostring(Config.WalkSpeedValue), spdMode))
    else
        local _, hum, _ = GetLocalCharacterAndParts()
        if hum then
            pcall(function() hum.WalkSpeed = 16 end)
        end
        AddLog("INFO", "[WalkSpeed] Dikembalikan ke normal (16).")
    end
end

-- ----------------------------------------------------------------------------
-- MODULE 3: CROSS-REALM / MULTI-WORLD UNLIMITED-RANGE PLAYER TELEPORT
-- ----------------------------------------------------------------------------
local function ResolveTargetPlayerWorldCFrame(targetPlayer)
    if not targetPlayer or not targetPlayer.Parent then
        return nil, "Player sudah keluar dari server"
    end

    -- 1. Check active Character in Workspace (works across any sub-world/dimension inside the same Place/Instance)
    local char = targetPlayer.Character
    if char then
        local hrp = char:FindFirstChild("HumanoidRootPart")
        if hrp and hrp:IsA("BasePart") then
            return hrp.CFrame, "Character.HumanoidRootPart"
        end
        local head = char:FindFirstChild("Head")
        if head and head:IsA("BasePart") then
            return head.CFrame, "Character.Head"
        end
        local primary = char.PrimaryPart or char:FindFirstChildWhichIsA("BasePart", true)
        if primary then
            return primary.CFrame, "Character.Part"
        end
    end

    -- 2. Fallback: Search Workspace descendants for a model matching player.Name (for custom avatar/sub-world rigs)
    local modelInWs = workspace:FindFirstChild(targetPlayer.Name, true)
    if modelInWs and modelInWs:IsA("Model") then
        local part = modelInWs:FindFirstChild("HumanoidRootPart") or modelInWs.PrimaryPart or modelInWs:FindFirstChildWhichIsA("BasePart", true)
        if part then
            return part.CFrame, "WorkspaceModel." .. modelInWs.Name
        end
    end

    return nil, "Karakter pemain belum dimuat di dunia ini"
end

local function PerformAdaptiveStealthPivot(myRoot, destCf)
    if not myRoot or not destCf then return end
    local startPos = myRoot.Position
    local totalDist = (destCf.Position - startPos).Magnitude
    local useSteppedTp = (Config.SmartAdaptiveAntiDetect and Config.StealthMovementShield)
        and SmartAntiCheatEngine.HasModel("TeleportMagnitudeAC")
        and totalDist > 180 and totalDist < 12000

    if useSteppedTp then
        -- Smooth rapid micro-step interpolation to bypass single-frame Teleport Magnitude AC
        task.spawn(function()
            local steps = math.clamp(math.ceil(totalDist / 160), 2, 16)
            for s = 1, steps do
                if not myRoot or not myRoot.Parent then break end
                local alpha = s / steps
                local stepPos = startPos:Lerp(destCf.Position, alpha)
                local stepCf = CFrame.new(stepPos) * (destCf - destCf.Position)
                pcall(function()
                    myRoot.AssemblyLinearVelocity = Vector3.zero
                    myRoot.AssemblyAngularVelocity = Vector3.zero
                    local myChar = myRoot.Parent
                    if myChar and myChar:IsA("Model") then
                        myChar:PivotTo(stepCf)
                    else
                        myRoot.CFrame = stepCf
                    end
                end)
                if s < steps then
                    task.wait()
                end
            end
        end)
    else
        pcall(function()
            myRoot.AssemblyLinearVelocity = Vector3.zero
            myRoot.AssemblyAngularVelocity = Vector3.zero
            local myChar = myRoot.Parent
            if myChar and myChar:IsA("Model") then
                myChar:PivotTo(destCf)
            else
                myRoot.CFrame = destCf
            end
        end)
    end
end

local function TeleportToPlayerUnlimited(targetPlayer)
    if not targetPlayer then
        AddLog("WARN", "[Teleport] Pilih pemain tujuan terlebih dahulu.")
        return false
    end

    SmartAntiCheatEngine.EnsureScannedAndAdapted()

    local _, _, myRoot = GetLocalCharacterAndParts()
    if not myRoot then
        AddLog("WARN", "[Teleport] Karakter Anda belum siap.")
        return false
    end

    local targetCf, sourceInfo = ResolveTargetPlayerWorldCFrame(targetPlayer)
    if not targetCf then
        AddLog("WARN", string.format("[Teleport] Gagal ke %s: %s", targetPlayer.Name, tostring(sourceInfo)))
        return false
    end

    -- Pre-stream destination chunk if StreamingEnabled is active on multi-world maps (0 distance limit)
    pcall(function()
        if workspace.StreamingEnabled and LocalPlayer and LocalPlayer.RequestStreamAroundAsync then
            LocalPlayer:RequestStreamAroundAsync(targetCf.Position)
        end
    end)

    local destCf = targetCf * CFrame.new(0, 3, 2.5)
    PerformAdaptiveStealthPivot(myRoot, destCf)

    AddLog("INFO", string.format("[Teleport] Berhasil teleport ke %s (%s) via %s!", targetPlayer.DisplayName, targetPlayer.Name, sourceInfo))
    return true
end

local function SetLoopTeleportFollow(enableState)
    local nextState = (enableState == true)
    FeatureRuntime.Teleport.LoopFollowActive = nextState
    if FeatureRuntime.Teleport.LoopConn then
        pcall(function() FeatureRuntime.Teleport.LoopConn:Disconnect() end)
        FeatureRuntime.Teleport.LoopConn = nil
    end
    if nextState then
        SmartAntiCheatEngine.EnsureScannedAndAdapted()
        FeatureRuntime.Teleport.LoopConn = TrackConnection(RunService.Heartbeat:Connect(function()
            if not FeatureRuntime.Teleport.LoopFollowActive then return end
            local target = FeatureRuntime.Teleport.SelectedPlayer
            if not target or not target.Parent then return end
            local _, _, myRoot = GetLocalCharacterAndParts()
            local targetCf = ResolveTargetPlayerWorldCFrame(target)
            if myRoot and targetCf then
                pcall(function()
                    myRoot.AssemblyLinearVelocity = Vector3.zero
                    myRoot.CFrame = targetCf * CFrame.new(0, 2.5, 3)
                end)
            end
        end))
        AddLog("INFO", "[Teleport] Loop Follow / Tempel Pemain AKTIF.")
    else
        AddLog("INFO", "[Teleport] Loop Follow dimatikan.")
    end
end

-- ----------------------------------------------------------------------------
-- MODULE 4: UNLIMITED-DISTANCE CUSTOM ESP (RED NAME + MATTE BLACK/WHITE TRACE + YELLOW DISTANCE + RED BODY)
-- ----------------------------------------------------------------------------
local function DestroyPlayerEsp(plr)
    local record = FeatureRuntime.Esp.Entries[plr]
    if not record then return end
    if record.Conns then
        for _, c in ipairs(record.Conns) do
            pcall(function() c:Disconnect() end)
        end
    end
    if record.Gui then
        pcall(function() record.Gui:Destroy() end)
    end
    if record.Highlight then
        pcall(function() record.Highlight:Destroy() end)
    end
    FeatureRuntime.Esp.Entries[plr] = nil
end

local function ClearAllEsp()
    if FeatureRuntime.Esp.RenderConn then
        pcall(function() FeatureRuntime.Esp.RenderConn:Disconnect() end)
        FeatureRuntime.Esp.RenderConn = nil
    end
    if FeatureRuntime.Esp.PlayerAddedConn then
        pcall(function() FeatureRuntime.Esp.PlayerAddedConn:Disconnect() end)
        FeatureRuntime.Esp.PlayerAddedConn = nil
    end
    if FeatureRuntime.Esp.PlayerRemovingConn then
        pcall(function() FeatureRuntime.Esp.PlayerRemovingConn:Disconnect() end)
        FeatureRuntime.Esp.PlayerRemovingConn = nil
    end
    for plr, conn in pairs(FeatureRuntime.Esp.CharAddedConns) do
        pcall(function() conn:Disconnect() end)
        FeatureRuntime.Esp.CharAddedConns[plr] = nil
    end
    for plr, _ in pairs(FeatureRuntime.Esp.Entries) do
        DestroyPlayerEsp(plr)
    end
    FeatureRuntime.Esp.Entries = {}
end

local function AttachEspToCharacter(plr, char)
    if not FeatureRuntime.Esp.Active or not plr or plr == LocalPlayer or not char then return end
    DestroyPlayerEsp(plr)

    local head = char:WaitForChild("Head", 5) or char:FindFirstChild("HumanoidRootPart") or char:FindFirstChildWhichIsA("BasePart")
    if not head or not FeatureRuntime.Esp.Active then return end

    local espParent = (type(SafeEnv.gethui) == "function" and SafeEnv.gethui()) or CoreGui or (LocalPlayer and LocalPlayer:FindFirstChildOfClass("PlayerGui"))
    if not espParent then return end

    -- 1. Red Body Highlight (Visible through walls & across unlimited distance, stealth-isolated)
    local highlight = Instance.new("Highlight")
    highlight.Name = GenerateOpaqueName(8)
    highlight.Adornee = char
    highlight.FillColor = Color3.fromRGB(255, 35, 35)       -- Merah solid terang
    highlight.FillTransparency = 0.42
    highlight.OutlineColor = Color3.fromRGB(255, 80, 80)
    highlight.OutlineTransparency = 0.05
    highlight.DepthMode = Enum.HighlightDepthMode.AlwaysOnTop
    highlight.Enabled = (Config.EspShowBody == true)
    ProtectedGuiSet[highlight] = true
    if Config.StealthGui and type(SafeEnv.protect_gui) == "function" then
        pcall(SafeEnv.protect_gui, highlight)
    end
    highlight.Parent = espParent

    -- 2. BillboardGui with MaxDistance = math.huge (Unlimited visibility at any range, stealth-isolated)
    local billboard = Instance.new("BillboardGui")
    billboard.Name = GenerateOpaqueName(8)
    billboard.Adornee = head
    billboard.AlwaysOnTop = true
    billboard.MaxDistance = math.huge -- Tanpa batas jarak sama sekali
    billboard.Size = UDim2.new(0, 220, 0, 44)
    billboard.StudsOffset = Vector3.new(0, 2.6, 0)
    billboard.LightInfluence = 0
    billboard.ResetOnSpawn = false
    ProtectedGuiSet[billboard] = true
    if Config.StealthGui and type(SafeEnv.protect_gui) == "function" then
        pcall(SafeEnv.protect_gui, billboard)
    end
    billboard.Parent = espParent

    local container = Instance.new("Frame")
    container.Size = UDim2.new(1, 0, 1, 0)
    container.BackgroundTransparency = 1
    container.Parent = billboard

    local listLayout = Instance.new("UIListLayout")
    listLayout.FillDirection = Enum.FillDirection.Vertical
    listLayout.HorizontalAlignment = Enum.HorizontalAlignment.Center
    listLayout.VerticalAlignment = Enum.VerticalAlignment.Center
    listLayout.Padding = UDim.new(0, 2)
    listLayout.SortOrder = Enum.SortOrder.LayoutOrder
    listLayout.Parent = container

    -- 3. Tight Text-Hugging Name Tag ONLY (No wide banner! Strictly wraps the name letters)
    local nameWrap = Instance.new("Frame")
    nameWrap.AutomaticSize = Enum.AutomaticSize.XY
    nameWrap.Size = UDim2.new(0, 0, 0, 0)
    nameWrap.BackgroundColor3 = Color3.fromRGB(14, 14, 16) -- Hitam Doff (Matte Black)
    nameWrap.BackgroundTransparency = 0.12
    nameWrap.BorderSizePixel = 0
    nameWrap.Visible = (Config.EspShowName == true)
    nameWrap.LayoutOrder = 1
    nameWrap.Parent = container

    local nameCorner = Instance.new("UICorner")
    nameCorner.CornerRadius = UDim.new(0, 4)
    nameCorner.Parent = nameWrap

    local namePad = Instance.new("UIPadding")
    namePad.PaddingLeft = UDim.new(0, 5)
    namePad.PaddingRight = UDim.new(0, 5)
    namePad.PaddingTop = UDim.new(0, 1)
    namePad.PaddingBottom = UDim.new(0, 1)
    namePad.Parent = nameWrap

    -- Animated White & Matte-Black Smooth Moving Border strictly hugging the name text
    local nameStroke = Instance.new("UIStroke")
    nameStroke.Thickness = 1.3
    nameStroke.Color = Color3.fromRGB(255, 255, 255)
    nameStroke.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
    nameStroke.Parent = nameWrap

    local borderGradient = Instance.new("UIGradient")
    borderGradient.Color = ColorSequence.new({
        ColorSequenceKeypoint.new(0.00, Color3.fromRGB(255, 255, 255)), -- Putih terang
        ColorSequenceKeypoint.new(0.35, Color3.fromRGB(24, 24, 28)),    -- Hitam doff
        ColorSequenceKeypoint.new(0.65, Color3.fromRGB(255, 255, 255)), -- Putih terang
        ColorSequenceKeypoint.new(1.00, Color3.fromRGB(24, 24, 28)),    -- Hitam doff
    })
    borderGradient.Rotation = 0
    borderGradient.Parent = nameStroke

    local displayText = (plr.DisplayName ~= plr.Name)
        and string.format("%s (@%s)", plr.DisplayName, plr.Name)
        or plr.Name

    local nameLabel = Instance.new("TextLabel")
    nameLabel.AutomaticSize = Enum.AutomaticSize.XY
    nameLabel.Size = UDim2.new(0, 0, 0, 0)
    nameLabel.BackgroundTransparency = 1
    nameLabel.Text = displayText
    nameLabel.TextColor3 = Color3.fromRGB(255, 48, 48) -- Merah ESP Nama
    nameLabel.Font = Enum.Font.GothamMedium            -- Tidak terlalu tebal & tidak terlalu tipis
    nameLabel.TextSize = 13                            -- Ukuran pas (tidak terlalu besar/kecil)
    nameLabel.TextStrokeColor3 = Color3.fromRGB(10, 10, 12)
    nameLabel.TextStrokeTransparency = 0.25
    nameLabel.Parent = nameWrap

    -- 4. Yellow Distance Label (No banner, clean readable yellow font with matte shadow)
    local distLabel = Instance.new("TextLabel")
    distLabel.AutomaticSize = Enum.AutomaticSize.XY
    distLabel.Size = UDim2.new(0, 0, 0, 0)
    distLabel.BackgroundTransparency = 1
    distLabel.Text = "[0m]"
    distLabel.TextColor3 = Color3.fromRGB(255, 225, 45) -- Kuning Jarak
    distLabel.Font = Enum.Font.GothamMedium
    distLabel.TextSize = 12
    distLabel.TextStrokeColor3 = Color3.fromRGB(12, 12, 14)
    distLabel.TextStrokeTransparency = 0.15
    distLabel.Visible = (Config.EspShowDistance == true)
    distLabel.LayoutOrder = 2
    distLabel.Parent = container

    local entry = {
        Player = plr,
        Character = char,
        Head = head,
        Gui = billboard,
        Highlight = highlight,
        NameWrap = nameWrap,
        NameLabel = nameLabel,
        DistLabel = distLabel,
        BorderGradient = borderGradient,
        Conns = {}
    }

    local ancestryConn = char.AncestryChanged:Connect(function(_, parent)
        if not parent then
            DestroyPlayerEsp(plr)
        end
    end)
    table.insert(entry.Conns, ancestryConn)

    FeatureRuntime.Esp.Entries[plr] = entry
end

local function SetupPlayerEspTracking(plr)
    if not plr or plr == LocalPlayer then return end
    if FeatureRuntime.Esp.CharAddedConns[plr] then
        pcall(function() FeatureRuntime.Esp.CharAddedConns[plr]:Disconnect() end)
        FeatureRuntime.Esp.CharAddedConns[plr] = nil
    end
    if plr.Character then
        task.spawn(AttachEspToCharacter, plr, plr.Character)
    end
    FeatureRuntime.Esp.CharAddedConns[plr] = TrackConnection(plr.CharacterAdded:Connect(function(newChar)
        if FeatureRuntime.Esp.Active then
            task.wait(0.15)
            AttachEspToCharacter(plr, newChar)
        end
    end))
end

local function SetCustomEspEnabled(enableState)
    local nextState = (enableState == true)
    Config.EspEnabled = nextState
    FeatureRuntime.Esp.Active = nextState

    ClearAllEsp()
    if not nextState then
        AddLog("INFO", "[ESP] Dimatikan.")
        return
    end

    if Players then
        for _, plr in ipairs(Players:GetPlayers()) do
            if plr ~= LocalPlayer then
                SetupPlayerEspTracking(plr)
            end
        end
        FeatureRuntime.Esp.PlayerAddedConn = TrackConnection(Players.PlayerAdded:Connect(function(plr)
            if FeatureRuntime.Esp.Active then
                SetupPlayerEspTracking(plr)
            end
        end))
        FeatureRuntime.Esp.PlayerRemovingConn = TrackConnection(Players.PlayerRemoving:Connect(function(plr)
            if FeatureRuntime.Esp.CharAddedConns[plr] then
                pcall(function() FeatureRuntime.Esp.CharAddedConns[plr]:Disconnect() end)
                FeatureRuntime.Esp.CharAddedConns[plr] = nil
            end
            DestroyPlayerEsp(plr)
        end))
    end

    -- Smooth 60fps updater for distance calculation + rotating white/matte-black border around name text
    local rotAngle = 0
    FeatureRuntime.Esp.RenderConn = TrackConnection(RunService.RenderStepped:Connect(function(dt)
        if not FeatureRuntime.Esp.Active then return end
        rotAngle = (rotAngle + (dt * 140)) % 360

        local _, _, myRoot = GetLocalCharacterAndParts()
        local myPos = myRoot and myRoot.Position

        for plr, entry in pairs(FeatureRuntime.Esp.Entries) do
            if not plr or not plr.Parent or not entry.Character or not entry.Character.Parent then
                DestroyPlayerEsp(plr)
            else
                entry.NameWrap.Visible = (Config.EspShowName == true)
                entry.DistLabel.Visible = (Config.EspShowDistance == true)
                entry.Highlight.Enabled = (Config.EspShowBody == true)

                if entry.BorderGradient then
                    entry.BorderGradient.Rotation = rotAngle
                end

                if Config.EspShowDistance and entry.Head and entry.Head.Parent then
                    if myPos then
                        local distStuds = (entry.Head.Position - myPos).Magnitude
                        entry.DistLabel.Text = string.format("[%.0fm]", distStuds)
                    else
                        entry.DistLabel.Text = "[--m]"
                    end
                end
            end
        end
    end))

    AddLog("INFO", "[ESP] Aktif! Nama Merah (Hitam Doff + Garis Putih Bergerak), Jarak Kuning, Tubuh Merah (Tanpa Batas Jarak).")
end

-- ============================================================================
-- TAB 3 UI: PLAYER MOVEMENT (ADMIN SMOOTH FLY & UNLIMITED WALKSPEED)
-- ============================================================================
CreateSectionBanner(PageMovement, "ADMIN SMOOTH FLY (ANALOG KAMERA HALUS)", "WASD / Analog + Space/E (Naik) + Ctrl/Q (Turun) | Tanpa Batas Speed", 1)

CreateToggleRow(PageMovement, "Aktifkan Admin Smooth Fly", Config.FlyEnabled, 2, function(v)
    SetAdminFlyEnabled(v)
end)

CreateToggleRow(PageMovement, "Fly No-Clip (Tembus Dinding & Objek Map)", Config.FlyNoClip, 3, function(v)
    Config.FlyNoClip = v
end)

CreateUnlimitedSpeedInputCard(PageMovement, "Fly Speed", Config.FlySpeed, {50, 150, 350, 800, 2000}, 4, function(newSpeed)
    Config.FlySpeed = newSpeed
    AddLog("INFO", "[Admin Fly] Kecepatan Fly diatur ke: " .. tostring(newSpeed))
end)

CreateStepperSlider(PageMovement, "Kehalusan Analog Kamera (Smoothness)", 0.05, 1.0, 0.05, Config.FlySmoothness, "", 5, function(val)
    Config.FlySmoothness = val
end)

-- Mobile / Touch Vertical Altitude Controls for Fly
local FlyAltRow = CreateElement("Frame", {
    Size = UDim2.new(1, 0, 0, 30),
    BackgroundTransparency = 1,
    LayoutOrder = 6
}, PageMovement)
CreateElement("UIListLayout", {
    FillDirection = Enum.FillDirection.Horizontal,
    Padding = UDim.new(0, 6)
}, FlyAltRow)

local FlyUpBtn = CreateElement("TextButton", {
    Size = UDim2.new(0.5, -3, 1, 0),
    BackgroundColor3 = Colors.BgCardHover,
    Text = "▲ TAHAN NAIK (FLY UP)",
    TextColor3 = Colors.Accent,
    Font = Enum.Font.GothamBold,
    TextSize = 11
}, FlyAltRow)
CreateElement("UICorner", { CornerRadius = UDim.new(0, 6) }, FlyUpBtn)

local FlyDownBtn = CreateElement("TextButton", {
    Size = UDim2.new(0.5, -3, 1, 0),
    BackgroundColor3 = Colors.BgCardHover,
    Text = "▼ TAHAN TURUN (FLY DOWN)",
    TextColor3 = Colors.Warning,
    Font = Enum.Font.GothamBold,
    TextSize = 11
}, FlyAltRow)
CreateElement("UICorner", { CornerRadius = UDim.new(0, 6) }, FlyDownBtn)

TrackConnection(FlyUpBtn.MouseButton1Down:Connect(function() FeatureRuntime.Fly.AscendHeld = true end))
TrackConnection(FlyUpBtn.MouseButton1Up:Connect(function() FeatureRuntime.Fly.AscendHeld = false end))
TrackConnection(FlyUpBtn.MouseLeave:Connect(function() FeatureRuntime.Fly.AscendHeld = false end))

TrackConnection(FlyDownBtn.MouseButton1Down:Connect(function() FeatureRuntime.Fly.DescendHeld = true end))
TrackConnection(FlyDownBtn.MouseButton1Up:Connect(function() FeatureRuntime.Fly.DescendHeld = false end))
TrackConnection(FlyDownBtn.MouseLeave:Connect(function() FeatureRuntime.Fly.DescendHeld = false end))

CreateSectionBanner(PageMovement, "UNLIMITED WALKSPEED (SPEED HACK TANPA BATAS)", "Ketik angka kecepatan bebas atau pilih preset cepat", 7)

CreateToggleRow(PageMovement, "Aktifkan Unlimited WalkSpeed", Config.WalkSpeedEnabled, 8, function(v)
    SetUnlimitedWalkSpeedEnabled(v)
end)

CreateUnlimitedSpeedInputCard(PageMovement, "WalkSpeed", Config.WalkSpeedValue, {16, 50, 120, 300, 1000}, 9, function(newWalkSpeed)
    Config.WalkSpeedValue = newWalkSpeed
    if Config.WalkSpeedEnabled then
        ApplyWalkSpeedNow()
    end
    AddLog("INFO", "[WalkSpeed] Kecepatan lari diatur ke: " .. tostring(newWalkSpeed))
end)

-- ============================================================================
-- TAB 4 UI: WORLD TELEPORT & CUSTOM UNLIMITED ESP
-- ============================================================================
CreateSectionBanner(PageVisuals, "TELEPORT PEMAIN TANPA BATAS JARAK & DUNIA", "Menjangkau pemain di koordinat/sub-dunia manapun dalam map", 1)

local SelectedPlayerLbl = CreateElement("TextLabel", {
    Size = UDim2.new(1, 0, 0, 28),
    BackgroundColor3 = Colors.BgCard,
    Text = "Target Pemain: Belum dipilih (Klik nama pemain di daftar bawah)",
    TextColor3 = Colors.Accent,
    Font = Enum.Font.GothamSemibold,
    TextSize = 11,
    LayoutOrder = 2
}, PageVisuals)
CreateElement("UICorner", { CornerRadius = UDim.new(0, 6) }, SelectedPlayerLbl)

local TpActionRow = CreateElement("Frame", {
    Size = UDim2.new(1, 0, 0, 32),
    BackgroundTransparency = 1,
    LayoutOrder = 3
}, PageVisuals)
CreateElement("UIListLayout", {
    FillDirection = Enum.FillDirection.Horizontal,
    Padding = UDim.new(0, 6)
}, TpActionRow)

local TpNowBtn = CreateElement("TextButton", {
    Size = UDim2.new(0.42, -4, 1, 0),
    BackgroundColor3 = Colors.AccentDark,
    Text = "TELEPORT SEKARANG",
    TextColor3 = Colors.TextPrimary,
    Font = Enum.Font.GothamBold,
    TextSize = 11
}, TpActionRow)
CreateElement("UICorner", { CornerRadius = UDim.new(0, 6) }, TpNowBtn)

local LoopTpBtn = CreateElement("TextButton", {
    Size = UDim2.new(0.34, -4, 1, 0),
    BackgroundColor3 = Colors.BgCardHover,
    Text = "LOOP FOLLOW: OFF",
    TextColor3 = Colors.TextPrimary,
    Font = Enum.Font.GothamBold,
    TextSize = 10
}, TpActionRow)
CreateElement("UICorner", { CornerRadius = UDim.new(0, 6) }, LoopTpBtn)

local RefreshPlayersBtn = CreateElement("TextButton", {
    Size = UDim2.new(0.24, -4, 1, 0),
    BackgroundColor3 = Colors.BgCard,
    Text = "REFRESH LIST",
    TextColor3 = Colors.TextPrimary,
    Font = Enum.Font.GothamBold,
    TextSize = 10
}, TpActionRow)
CreateElement("UICorner", { CornerRadius = UDim.new(0, 6) }, RefreshPlayersBtn)

local PlayerListScroll = CreateElement("ScrollingFrame", {
    Size = UDim2.new(1, 0, 0, 120),
    BackgroundColor3 = Colors.BgCard,
    BorderSizePixel = 0,
    ScrollBarThickness = 4,
    CanvasSize = UDim2.new(0, 0, 0, 0),
    AutomaticCanvasSize = Enum.AutomaticSize.Y,
    LayoutOrder = 4
}, PageVisuals)
CreateElement("UICorner", { CornerRadius = UDim.new(0, 7) }, PlayerListScroll)
CreateElement("UIListLayout", { Padding = UDim.new(0, 4) }, PlayerListScroll)
CreateElement("UIPadding", { PaddingTop = UDim.new(0, 6), PaddingLeft = UDim.new(0, 6), PaddingRight = UDim.new(0, 6) }, PlayerListScroll)

local function RebuildTeleportPlayerList()
    for _, ch in ipairs(PlayerListScroll:GetChildren()) do
        if ch:IsA("TextButton") then
            ch:Destroy()
        end
    end
    if not Players then return end

    local _, _, myRoot = GetLocalCharacterAndParts()
    local myPos = myRoot and myRoot.Position

    local count = 0
    for _, plr in ipairs(Players:GetPlayers()) do
        if plr ~= LocalPlayer then
            count = count + 1
            local targetCf = ResolveTargetPlayerWorldCFrame(plr)
            local distStr = (myPos and targetCf)
                and string.format("%.0fm", (targetCf.Position - myPos).Magnitude)
                or "Sub-Dunia / Remote"

            local isSel = (FeatureRuntime.Teleport.SelectedPlayer == plr)
            local pBtn = CreateElement("TextButton", {
                Size = UDim2.new(1, 0, 0, 26),
                BackgroundColor3 = isSel and Colors.AccentDark or Colors.BgSidebar,
                Text = string.format(" %s (@%s)  |  Jarak: %s", plr.DisplayName, plr.Name, distStr),
                TextColor3 = Colors.TextPrimary,
                Font = Enum.Font.GothamSemibold,
                TextSize = 11,
                TextXAlignment = Enum.TextXAlignment.Left,
                TextTruncate = Enum.TextTruncate.AtEnd
            }, PlayerListScroll)
            CreateElement("UICorner", { CornerRadius = UDim.new(0, 5) }, pBtn)

            TrackConnection(pBtn.MouseButton1Click:Connect(function()
                FeatureRuntime.Teleport.SelectedPlayer = plr
                SelectedPlayerLbl.Text = string.format("Target Pemain: %s (@%s) — Siap Teleport", plr.DisplayName, plr.Name)
                RebuildTeleportPlayerList()
            end))
        end
    end

    if count == 0 then
        local emptyLbl = CreateElement("TextButton", {
            Size = UDim2.new(1, 0, 0, 26),
            BackgroundColor3 = Colors.BgSidebar,
            Text = " Tidak ada pemain lain di dalam server ini.",
            TextColor3 = Colors.TextMuted,
            Font = Enum.Font.Gotham,
            TextSize = 11,
            TextXAlignment = Enum.TextXAlignment.Left
        }, PlayerListScroll)
        CreateElement("UICorner", { CornerRadius = UDim.new(0, 5) }, emptyLbl)
    end
end

TrackConnection(TpNowBtn.MouseButton1Click:Connect(function()
    TeleportToPlayerUnlimited(FeatureRuntime.Teleport.SelectedPlayer)
end))

TrackConnection(LoopTpBtn.MouseButton1Click:Connect(function()
    local nextFollow = not FeatureRuntime.Teleport.LoopFollowActive
    SetLoopTeleportFollow(nextFollow)
    LoopTpBtn.Text = nextFollow and "LOOP FOLLOW: ON" or "LOOP FOLLOW: OFF"
    LoopTpBtn.BackgroundColor3 = nextFollow and Colors.Success or Colors.BgCardHover
end))

TrackConnection(RefreshPlayersBtn.MouseButton1Click:Connect(RebuildTeleportPlayerList))
if Players then
    TrackConnection(Players.PlayerAdded:Connect(function() task.wait(0.2); RebuildTeleportPlayerList() end))
    TrackConnection(Players.PlayerRemoving:Connect(function(plr)
        if FeatureRuntime.Teleport.SelectedPlayer == plr then
            FeatureRuntime.Teleport.SelectedPlayer = nil
            SelectedPlayerLbl.Text = "Target Pemain: Keluar dari server"
        end
        task.wait(0.1)
        RebuildTeleportPlayerList()
    end))
end
RebuildTeleportPlayerList()

CreateSectionBanner(PageVisuals, "ESP PEMAIN TANPA BATAS JARAK", "Nama Merah (Hitam Doff + Garis Putih Halus), Jarak Kuning, Tubuh Merah", 5)

CreateToggleRow(PageVisuals, "Aktifkan Master ESP (Tanpa Batas Jarak)", Config.EspEnabled, 6, function(v)
    SetCustomEspEnabled(v)
end)

CreateToggleRow(PageVisuals, "Tampilkan ESP Nama Merah (Latar Hitam Doff + Border Putih Bergerak)", Config.EspShowName, 7, function(v)
    Config.EspShowName = v
end)

CreateToggleRow(PageVisuals, "Tampilkan ESP Jarak Kuning (Meter)", Config.EspShowDistance, 8, function(v)
    Config.EspShowDistance = v
end)

CreateToggleRow(PageVisuals, "Tampilkan Highlight Tubuh Avatar Merah", Config.EspShowBody, 9, function(v)
    Config.EspShowBody = v
end)

local function CleanupAll()
    State.IsCancelled = true
    State.IsPaused = false
    State.IsRemoteCopyActive = false
    Config.LiveRemoteSpy = false
    pcall(function() SetAdminFlyEnabled(false) end)
    pcall(function() SetUnlimitedWalkSpeedEnabled(false) end)
    pcall(function() SetLoopTeleportFollow(false) end)
    pcall(function() ClearAllEsp() end)
    for _, conn in ipairs(Connections) do
        pcall(function() conn:Disconnect() end)
    end
    Connections = {}
    for _, gui in ipairs(GuiInstances) do
        pcall(function() gui:Destroy() end)
    end
    GuiInstances = {}
end

GEN_ENV[CLEANUP_KEY] = CleanupAll
TrackConnection(CloseBtn.MouseButton1Click:Connect(CleanupAll))

-- Initialize Hooks, Smart Per-Map Anti-Cheat Reader & Default View (Remote Copy starts in STANDBY / OFF)
SwitchTab("Export")
RefreshRemoteCopyControls()
InstallSecurityAndRemoteHooks()
SmartAntiCheatEngine.StartDynamicWatcher()
AddLog("INFO", string.format("%s %s (Christmas Edition ☃️) siap! Smart Anti-Cheat Reader aktif otomatis membaca proteksi map.", SCRIPT_META.HubName, GetFormattedScriptVersion()))
