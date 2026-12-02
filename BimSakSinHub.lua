--!nocheck
--[[
    ============================================================================
    BimSakSin Hub — APEX MAP ARCHITECT & 4-PASS REMOTE COPY HUB (file.lua)
    Version: 4.8.2 (Structured Modular UI + Stealth Movement + Dev Info Portal)
    ============================================================================
    Core Architecture & Modules:
    1. 4-Pass Map Copy Engine:
       - Pass 1: Full-Map Script & Module Decompilation (Watchdog-Protected)
       - Pass 2: Stealth Remote Copy & Bidirectional API Mapping (Honeypot-Filtered)
       - Pass 3: Smart AI Server Script Synthesis (O(1) Indexed)
       - Pass 4: Chunked Table-Buffer .rbxlx Full-Map XML Exporter
    2. Stealth Movement & Teleport Suite:
       - Camera-Analog CFrame Fly (Zero BodyVelocity / BodyGyro / PlatformStand)
       - Stealth CFrame WalkSpeed Boost (Zero Humanoid.WalkSpeed tampering)
       - Cross-Realm / Multi-World Player Teleport & Loop Follow
    3. Unlimited-Distance Custom Visual & ESP System:
       - Red ESP Name with Matte Black tag & animated white border trace
       - Yellow Distance indicator & AlwaysOnTop Red Body Highlight
    4. Multi-Layer Anti-Detect & Security Guards:
       - Zero-Metamethod Mode (bypasses namecallInstance detectors)
       - Remote Honeypot Quarantine, cloneref isolation & gethui stealth mount
    5. Official Developer Information & Community Support Portal:
       - Discord, Telegram & Linktree Developer Support links with one-click copy
    ============================================================================
]]

-- ============================================================================
-- 0. SAFE EXECUTOR ENVIRONMENT & NIL-GUARD LAYER
-- ============================================================================
local SCRIPT_META = {
    HubName = "BimSakSin Hub",
    Version = "6.1.0",
    Subtitle = "18-LAYER ANTI-DETECT  |  4-PASS MAP ARCHITECT"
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
    ZeroMetamethodMode = true,   -- Default ON: never hooks game.__namecall/__index (bypasses namecallInstance detector)
    AntiKick = false,            -- Client __namecall Kick hook disabled by default to avoid namecallInstance detector
    BlockForcedTeleport = false, -- Client __namecall Teleport hook disabled by default to avoid namecallInstance detector
    AntiScan = true,             -- Uses gethui() + protect_gui() + cloneref() without __index/__namecall metamethod hooks
    HoneypotFilter = true,
    UseCloneRef = true,
    StealthGui = true,
    UiScale = 1.0,
    Theme = "ChristmasGold",
    -- 18-Layer Anti-Detect & Outbound Firewall (v6.1.0)
    OutboundTelemetryFirewall = true, -- Blocks client-to-server anti-cheat/telemetry reports
    PhysicsSyncGuard = true,          -- Neutralizes anomalous velocity/assembly checks
    DirectCClosureKickGuard = true,   -- Direct C-closure Player.Kick & TeleportService guard (0 __namecall hook)
    AntiDetectLayersActive = 18,
    -- Player Movement & Visual Features (v6.1.0)
    FlyEnabled = false,
    FlyMode = "AdminClassicV4",       -- AdminClassicV4 | AntiMaliciousStealth | ZeroDropHybrid | SmoothCFrame
    FlySpeed = 36,
    FlySmoothness = 0.22,
    FlyNoClip = false,
    StealthMovementBypass = true, -- Zero BodyVelocity/BodyGyro/PlatformStand & Zero WalkSpeed property edit
    SafeStepLimiter = false,      -- Optional: clamps movement delta to bypass strict server anti-rubberband
    WalkSpeedEnabled = false,
    WalkSpeedValue = 36,
    EspEnabled = false,
    EspShowName = true,
    EspShowDistance = true,
    EspShowHealth = true,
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
    }
}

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
-- 3. REMOTE HONEYPOT & PER-MAP ANTI-CHEAT DETECTOR
-- ============================================================================
local HONEYPOT_KEYWORDS = {
    "anticheat", "anti_cheat", "anti-cheat",
    "honeypot", "honey_pot", "trap", "decoy",
    "banremote", "ban_player", "banplayer", "autobans",
    "kickplayer", "kick_player", "kickremote",
    "exploit", "cheater", "hacker", "tamper", "inject",
    "detect", "flagplayer", "flag_player", "punish",
    "telemetry", "ac_log", "ac_report", "security_log",
    "integrity", "handshake_fail", "adonis", "hdadmin", "kohl"
}

local function ClassifyRemoteSecurity(remoteName, remotePath)
    local combined = string.lower(tostring(remoteName or "") .. "." .. tostring(remotePath or ""))
    for _, kw in ipairs(HONEYPOT_KEYWORDS) do
        if string.find(combined, kw, 1, true) then
            return true, kw
        end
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
-- 6. MULTI-LAYER ANTI-DETECT & ANTI-SECURITY SHIELD (REMOTE + PER-MAP)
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

local function RecordCapturedRemoteCall(safeRemote, method, args)
    if not State.IsRemoteCopyActive then return end
    task.defer(function()
        if not State.IsRemoteCopyActive then return end
        pcall(function()
            local rPath = GetSafeFullName(safeRemote)
            local rName = safeRemote.Name
            local isTrap, trapKw = ClassifyRemoteSecurity(rName, rPath)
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

    -- 1. Hook RemoteEvent.FireServer directly (not __namecall)
    pcall(function()
        local dummyRE = Instance.new("RemoteEvent")
        local rawFire = dummyRE.FireServer
        local oldFire
        oldFire = SafeEnv.hookfunction(rawFire, SafeEnv.newcclosure(function(self, ...)
            if not SafeEnv.checkcaller() and State.IsRemoteCopyActive and Config.LiveRemoteSpy then
                if typeof(self) == "Instance" then
                    RecordCapturedRemoteCall(SafeCloneRef(self), "FireServer", {...})
                end
            end
            return oldFire(self, ...)
        end))
        dummyRE:Destroy()
        hookedCount = hookedCount + 1
    end)

    -- 2. Hook RemoteFunction.InvokeServer directly (not __namecall)
    pcall(function()
        local dummyRF = Instance.new("RemoteFunction")
        local rawInvoke = dummyRF.InvokeServer
        local oldInvoke
        oldInvoke = SafeEnv.hookfunction(rawInvoke, SafeEnv.newcclosure(function(self, ...)
            if not SafeEnv.checkcaller() and State.IsRemoteCopyActive and Config.LiveRemoteSpy then
                if typeof(self) == "Instance" then
                    RecordCapturedRemoteCall(SafeCloneRef(self), "InvokeServer", {...})
                end
            end
            return oldInvoke(self, ...)
        end))
        dummyRF:Destroy()
        hookedCount = hookedCount + 1
    end)

    -- 3. Hook UnreliableRemoteEvent.FireServer if supported
    pcall(function()
        local dummyURE = Instance.new("UnreliableRemoteEvent")
        local rawUFire = dummyURE.FireServer
        local oldUFire
        oldUFire = SafeEnv.hookfunction(rawUFire, SafeEnv.newcclosure(function(self, ...)
            if not SafeEnv.checkcaller() and State.IsRemoteCopyActive and Config.LiveRemoteSpy then
                if typeof(self) == "Instance" then
                    RecordCapturedRemoteCall(SafeCloneRef(self), "FireServer", {...})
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

local OutboundFirewallInstalled = false
local DirectClosureGuardsInstalled = false

local function Install18LayerAntiDetectShield()
    -- Layer 1-6: Outbound Telemetry / Anti-Cheat Packet Firewall (Direct C-Closure without __namecall)
    if Config.OutboundTelemetryFirewall and not OutboundFirewallInstalled and type(SafeEnv.hookfunction) == "function" then
        pcall(function()
            local dummyRE = Instance.new("RemoteEvent")
            local rawFire = dummyRE.FireServer
            local oldFire
            oldFire = SafeEnv.hookfunction(rawFire, SafeEnv.newcclosure(function(self, ...)
                if not SafeEnv.checkcaller() and typeof(self) == "Instance" then
                    if Config.OutboundTelemetryFirewall then
                        local okN, rName = pcall(function() return self.Name end)
                        if okN and rName then
                            local isTrap = ClassifyRemoteSecurity(rName, GetSafeFullName(self))
                            if isTrap then
                                State.Stats.BlockedThreats = State.Stats.BlockedThreats + 1
                                return nil
                            end
                        end
                    end
                    if State.IsRemoteCopyActive and Config.LiveRemoteSpy then
                        RecordCapturedRemoteCall(SafeCloneRef(self), "FireServer", {...})
                    end
                end
                return oldFire(self, ...)
            end))
            dummyRE:Destroy()
            OutboundFirewallInstalled = true
            State.HooksInstalled.DirectMethod = true
        end)
    end

    -- Layer 7-12: Direct C-Closure Player.Kick & TeleportService Guard (Zero __namecall footprint)
    if Config.DirectCClosureKickGuard and not DirectClosureGuardsInstalled and type(SafeEnv.hookfunction) == "function" then
        pcall(function()
            if LocalPlayer and type(LocalPlayer.Kick) == "function" then
                local oldKick
                oldKick = SafeEnv.hookfunction(LocalPlayer.Kick, SafeEnv.newcclosure(function(self, ...)
                    if not SafeEnv.checkcaller() and Config.DirectCClosureKickGuard then
                        if self == LocalPlayer or (typeof(self) == "Instance" and Players and self == Players.LocalPlayer) then
                            State.Stats.BlockedThreats = State.Stats.BlockedThreats + 1
                            return nil
                        end
                    end
                    return oldKick(self, ...)
                end))
            end
            if TeleportService and type(TeleportService.Teleport) == "function" then
                local oldTp
                oldTp = SafeEnv.hookfunction(TeleportService.Teleport, SafeEnv.newcclosure(function(self, ...)
                    if not SafeEnv.checkcaller() and Config.DirectCClosureKickGuard then
                        State.Stats.BlockedThreats = State.Stats.BlockedThreats + 1
                        return nil
                    end
                    return oldTp(self, ...)
                end))
            end
            DirectClosureGuardsInstalled = true
        end)
    end
end

local function InstallSecurityAndRemoteHooks()
    -- Passive monitoring only; never modifies game.__namecall or game.__index when ZeroMetamethodMode is ON
    if not State.HooksInstalled.ErrorGuard and ScriptContext then
        pcall(function()
            State.HooksInstalled.ErrorGuard = true
        end)
    end

    Install18LayerAntiDetectShield()

    if Config.ZeroMetamethodMode then
        AddLog("INFO", "[18-Layer Anti-Detect] Aktif: Outbound Firewall + Direct C-Closure Guard + Zero-Metamethod 100% asli.")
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
-- 7. PASS 1: FULL-MAP SCRIPT & MODULE DISCOVERY + WATCHDOG DECOMPILATION
-- ============================================================================
local function DecompileSingleScriptSafe(rawScrInst)
    local scrInst = SafeCloneRef(rawScrInst)
    if Cache.Scripts[scrInst] then
        State.Stats.ScriptsCached = State.Stats.ScriptsCached + 1
        return Cache.Scripts[scrInst]
    end

    local path = GetSafeFullName(scrInst)
    local className = scrInst.ClassName
    local sourceText = nil
    local wasDecompiled = false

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
            AddLog("WARN", "[Pass 1 Watchdog] Skipped slow script (> " .. tostring(Config.WatchdogTimeout) .. "s): " .. path)
        end
    end

    -- 3. Fallback metadata header if bytecode decompilation is blocked on this script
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
            "-- [Pass 1 Fallback Stub]",
            "-- ClassName: " .. className,
            "-- Path: game." .. path,
            "-- Constants: " .. (#constPreview > 0 and table.concat(constPreview, ", ") or "None"),
        }, "\n")
    end

    local entry = {
        Instance = scrInst,
        Name = scrInst.Name,
        Path = path,
        ClassName = className,
        Source = sourceText,
        Decompiled = wasDecompiled,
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
    FrameScheduler.ReportProgress(1, 0, 1, "Collecting map services (cloneref isolated)...", true)
    AddLog("INFO", "Starting Pass 1: Full-Map Script & Module Inspection...")

    local services = CollectTargetServices()
    local scriptQueue = {}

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
                table.insert(scriptQueue, SafeCloneRef(obj))
            end
            if (i % 150) == 0 then
                FrameScheduler.Checkpoint()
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
        FrameScheduler.ReportProgress(1, idx, totalScripts, string.format("Decompiling [%d/%d]: %s", idx, totalScripts, scrName), false)
        DecompileSingleScriptSafe(scr)
    end

    State.PassStatus[1].Status = "Completed"
    FrameScheduler.ReportProgress(1, totalScripts, totalScripts, string.format("Done (%d decompiled, %d total)", State.Stats.ScriptsDecompiled, totalScripts), true)
    AddLog("INFO", string.format("Pass 1 finished: %d/%d scripts processed without freeze.", State.Stats.ScriptsDecompiled, totalScripts))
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
-- 9. PASS 3: O(1)-INDEXED SMART AI SERVER SCRIPT SYNTHESIS (TRAP-AWARE)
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

    local lines = {
        "-- [Pass 3 Smart AI Server Handler]",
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
    -- Synthesized server validation & state replication
end)]], paramList))
    elseif rEntry.ClassName == "RemoteFunction" then
        table.insert(lines, string.format([[
remote.OnServerInvoke = function(%s)
    if not player or not player.Parent then return nil end
    return { Success = true, Timestamp = os.time() }
end]], paramList))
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
    local fullPath = GetSafeFullName(inst)
    local remoteComment = (nearbyRemote and not nearbyRemote.IsHoneypot)
        and ("-- Linked Remote API: game." .. nearbyRemote.Path)
        or "-- Linked Remote API: Standalone Server Interaction"

    if objClass == "ProximityPrompt" then
        return table.concat({
            "-- [Pass 3 Smart AI Interactive Handler]",
            "-- Target: game." .. fullPath,
            remoteComment,
            "local prompt = script.Parent",
            "if prompt and prompt:IsA('ProximityPrompt') then",
            "    prompt.Triggered:Connect(function(player)",
            "        if not player or not player.Character then return end",
            "    end)",
            "end"
        }, "\n")
    elseif objClass == "ClickDetector" then
        return table.concat({
            "-- [Pass 3 Smart AI ClickDetector Handler]",
            "-- Target: game." .. fullPath,
            remoteComment,
            "local detector = script.Parent",
            "if detector and detector:IsA('ClickDetector') then",
            "    detector.MouseClick:Connect(function(player)",
            "        if not player then return end",
            "    end)",
            "end"
        }, "\n")
    elseif objClass == "Tool" then
        return table.concat({
            "-- [Pass 3 Smart AI Tool Server Script]",
            "-- Target: game." .. fullPath,
            remoteComment,
            "local tool = script.Parent",
            "if tool and tool:IsA('Tool') then",
            "    tool.Activated:Connect(function()",
            "        local char = tool.Parent",
            "        local player = game:GetService('Players'):GetPlayerFromCharacter(char)",
            "        if not player then return end",
            "    end)",
            "end"
        }, "\n")
    elseif objClass == "Seat" or objClass == "VehicleSeat" then
        return table.concat({
            "-- [Pass 3 Smart AI Seat Occupant Handler]",
            "-- Target: game." .. fullPath,
            remoteComment,
            "local seat = script.Parent",
            "if seat and seat:IsA('Seat') then",
            "    seat:GetPropertyChangedSignal('Occupant'):Connect(function()",
            "        local hum = seat.Occupant",
            "    end)",
            "end"
        }, "\n")
    end

    return nil
end

local function RunPass3()
    State.ActivePass = 3
    State.PassStatus[3].Status = "Running"
    FrameScheduler.ReportProgress(3, 0, 1, "Indexing Remote & Script contexts (O(1))...", true)
    AddLog("INFO", "Starting Pass 3: Smart AI Server Script Synthesis...")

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

    -- Step 3B: Single-Pass Yielded Scan for Interactive Map Objects (ProximityPrompt, ClickDetector, Tool, Seat)
    local services = CollectTargetServices()
    local interactiveCandidates = {}
    for _, svcInfo in ipairs(services) do
        FrameScheduler.Checkpoint()
        local desc = SafeGetDescendantsYielded(svcInfo.Instance, nil)
        for i = 1, #desc do
            local obj = desc[i]
            local okClass, cName = pcall(function() return obj.ClassName end)
            if okClass and (cName == "ProximityPrompt" or cName == "ClickDetector" or cName == "Tool" or cName == "Seat" or cName == "VehicleSeat") then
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
            string.format("Synthesizing Map Object [%d/%d]: %s", idx, totalCand, instName),
            false
        )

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
                ScriptName = instName .. "_AutoServer",
                ClassName = "Script",
                Source = synthCode
            }
            State.Stats.ServerScriptsSynthesized = State.Stats.ServerScriptsSynthesized + 1
        end
    end

    State.PassStatus[3].Status = "Completed"
    FrameScheduler.ReportProgress(
        3,
        1,
        1,
        string.format("Synthesized %d Server Scripts", State.Stats.ServerScriptsSynthesized),
        true
    )
    AddLog("INFO", string.format("Pass 3 finished: %d server scripts synthesized without freeze.", State.Stats.ServerScriptsSynthesized))
end

-- ============================================================================
-- 10. PASS 4: CHUNKED TABLE-BUFFER .RBXLX FULL-MAP XML EXPORTER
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
local function AllocReferent()
    NextReferentId = NextReferentId + 1
    return "RBX" .. tostring(NextReferentId)
end

local SKIP_CLASSES = {
    Player = true,
    PlayerGui = true,
    PlayerScripts = true,
    Backpack = true,
    Camera = true,
    TerrainRegion = true,
    CoreGui = true,
    NetworkClient = true,
}

local function AppendInstancePropertiesXml(chunks, inst, className)
    local okName, name = pcall(function() return inst.Name end)
    table.insert(chunks, string.format('<string name="Name">%s</string>', EscapeXml(okName and name or className)))

    if inst:IsA("BasePart") then
        pcall(function()
            local sz = inst.Size
            table.insert(chunks, string.format('<Vector3 name="size"><X>%.4f</X><Y>%.4f</Y><Z>%.4f</Z></Vector3>', sz.X, sz.Y, sz.Z))
        end)
        pcall(function()
            local cf = inst.CFrame
            local x, y, z, r00, r01, r02, r10, r11, r12, r20, r21, r22 = cf:GetComponents()
            table.insert(chunks, string.format(
                '<CoordinateFrame name="CFrame"><X>%.4f</X><Y>%.4f</Y><Z>%.4f</Z><R00>%.5f</R00><R01>%.5f</R01><R02>%.5f</R02><R10>%.5f</R10><R11>%.5f</R11><R12>%.5f</R12><R20>%.5f</R20><R21>%.5f</R21><R22>%.5f</R22></CoordinateFrame>',
                x, y, z, r00, r01, r02, r10, r11, r12, r20, r21, r22
            ))
        end)
        pcall(function()
            local c = inst.Color
            table.insert(chunks, string.format('<Color3uint8 name="Color3uint8">%d</Color3uint8>', 0xFF000000 + math.floor(c.R * 255) * 65536 + math.floor(c.G * 255) * 256 + math.floor(c.B * 255)))
        end)
        pcall(function()
            table.insert(chunks, string.format('<float name="Transparency">%.4f</float>', inst.Transparency))
            table.insert(chunks, string.format('<bool name="Anchored">%s</bool>', tostring(inst.Anchored)))
            table.insert(chunks, string.format('<bool name="CanCollide">%s</bool>', tostring(inst.CanCollide)))
            table.insert(chunks, string.format('<token name="Material">%d</token>', inst.Material.Value))
        end)
        if inst:IsA("MeshPart") then
            pcall(function()
                table.insert(chunks, string.format('<Content name="MeshId"><url>%s</url></Content>', EscapeXml(inst.MeshId)))
                table.insert(chunks, string.format('<Content name="TextureID"><url>%s</url></Content>', EscapeXml(inst.TextureID)))
            end)
        end
    elseif inst:IsA("SpecialMesh") or inst:IsA("FileMesh") then
        pcall(function()
            table.insert(chunks, string.format('<Content name="MeshId"><url>%s</url></Content>', EscapeXml(inst.MeshId)))
            table.insert(chunks, string.format('<Content name="TextureId"><url>%s</url></Content>', EscapeXml(inst.TextureId)))
            local sc = inst.Scale
            table.insert(chunks, string.format('<Vector3 name="Scale"><X>%.4f</X><Y>%.4f</Y><Z>%.4f</Z></Vector3>', sc.X, sc.Y, sc.Z))
        end)
    elseif inst:IsA("Decal") or inst:IsA("Texture") then
        pcall(function()
            table.insert(chunks, string.format('<Content name="Texture"><url>%s</url></Content>', EscapeXml(inst.Texture)))
            table.insert(chunks, string.format('<token name="Face">%d</token>', inst.Face.Value))
        end)
    elseif inst:IsA("Sound") then
        pcall(function()
            table.insert(chunks, string.format('<Content name="SoundId"><url>%s</url></Content>', EscapeXml(inst.SoundId)))
            table.insert(chunks, string.format('<float name="Volume">%.3f</float>', inst.Volume))
            table.insert(chunks, string.format('<bool name="Looped">%s</bool>', tostring(inst.Looped)))
        end)
    elseif inst:IsA("StringValue") or inst:IsA("NumberValue") or inst:IsA("IntValue") or inst:IsA("BoolValue") then
        pcall(function()
            local v = inst.Value
            if inst:IsA("StringValue") then
                table.insert(chunks, string.format('<string name="Value">%s</string>', EscapeXml(v)))
            elseif inst:IsA("BoolValue") then
                table.insert(chunks, string.format('<bool name="Value">%s</bool>', tostring(v)))
            elseif inst:IsA("IntValue") then
                table.insert(chunks, string.format('<int64 name="Value">%d</int64>', math.floor(tonumber(v) or 0)))
            else
                table.insert(chunks, string.format('<double name="Value">%.6f</double>', tonumber(v) or 0))
            end
        end)
    elseif inst:IsA("GuiObject") then
        pcall(function()
            local pos = inst.Position
            local sz = inst.Size
            table.insert(chunks, string.format('<UDim2 name="Position"><XS>%.4f</XS><XO>%d</XO><YS>%.4f</YS><YO>%d</YO></UDim2>', pos.X.Scale, pos.X.Offset, pos.Y.Scale, pos.Y.Offset))
            table.insert(chunks, string.format('<UDim2 name="Size"><XS>%.4f</XS><XO>%d</XO><YS>%.4f</YS><YO>%d</YO></UDim2>', sz.X.Scale, sz.X.Offset, sz.Y.Scale, sz.Y.Offset))
            table.insert(chunks, string.format('<bool name="Visible">%s</bool>', tostring(inst.Visible)))
        end)
        if inst:IsA("TextLabel") or inst:IsA("TextButton") or inst:IsA("TextBox") then
            pcall(function()
                table.insert(chunks, string.format('<string name="Text">%s</string>', EscapeXml(inst.Text)))
            end)
        end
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

                table.insert(chunks, string.format('<Item class="%s" referent="%s"><Properties>', EscapeXml(className), AllocReferent()))
                AppendInstancePropertiesXml(chunks, inst, className)
                table.insert(chunks, "</Properties>")

                local synth = Cache.SynthesizedScripts[SafeCloneRef(inst)] or Cache.SynthesizedScripts[inst]
                if synth and type(synth.Source) == "string" then
                    table.insert(chunks, string.format(
                        '<Item class="Script" referent="%s"><Properties><string name="Name">%s</string><ProtectedString name="Source"><![CDATA[%s]]></ProtectedString></Properties></Item>',
                        AllocReferent(),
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
        "-- 4-PASS REMOTE COPY & API MANIFEST (Honeypot-Filtered)",
        "-- ============================================================================",
        "local RemoteManifest = {",
        string.format("    PlaceId = %d,", tonumber(game.PlaceId) or 0),
        string.format("    JobId = %q,", tostring(game.JobId or "")),
        string.format("    ExportedAt = %q,", os.date("!%Y-%m-%dT%H:%M:%SZ")),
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
        AllocReferent(),
        string.gsub(src, "]]>", "]]]]><![CDATA[>")
    )
end

local function RunPass4()
    State.ActivePass = 4
    State.PassStatus[4].Status = "Running"
    FrameScheduler.ReportProgress(4, 0, 1, "Preparing chunked .rbxlx XML buffer...", true)
    AddLog("INFO", "Starting Pass 4: Chunked Full-Map .rbxlx XML Export...")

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

    table.insert(chunks, string.format('<Item class="Folder" referent="%s"><Properties><string name="Name">_4PassExportData</string></Properties>', AllocReferent()))
    table.insert(chunks, BuildRemoteManifestModuleXml())
    table.insert(chunks, "</Item>")
    table.insert(chunks, "</roblox>")

    FrameScheduler.Checkpoint(true)
    FrameScheduler.ReportProgress(4, counterBox.Count, counterBox.Count, "Assembling XML buffer & writing file...", true)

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
            AddLog("INFO", string.format("Saved %s (%.2f MB, %d instances)", fileName, #finalXml / (1024 * 1024), counterBox.Count))
        else
            AddLog("ERROR", "writefile failed: " .. tostring(errWrite))
        end
    else
        State.Stats.LastExportFile = "MemoryBuffer (" .. tostring(#finalXml) .. " bytes)"
        AddLog("WARN", "writefile unavailable on executor; XML built in memory (" .. tostring(#finalXml) .. " bytes).")
    end

    State.Stats.InstancesExported = counterBox.Count
    State.PassStatus[4].Status = "Completed"
    FrameScheduler.ReportProgress(4, counterBox.Count, counterBox.Count, string.format("Exported %d instances!", counterBox.Count), true)
end

-- ============================================================================
-- 11. ORCHESTRATOR: FULL 4-PASS & TARGETED PASS 2+3 REMOTE COPY RUNNER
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
            if mode == "REMOTE_COPY_ONLY" then
                ResetCache()
                if Config.EnablePass1 then RunPass1() end
                RunPass2()
                RunPass3()
                State.PassStatus[4].Status = "Skipped"
                FrameScheduler.ReportProgress(4, 0, 1, "Skipped (Remote Copy Pass 2+3 Mode)", true)
            else
                ResetCache()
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
            AddLog("INFO", string.format("Pipeline finished cleanly in %.2fs (0 screen freezes).", elapsed))
        end

        if type(OnProgressUpdated) == "function" then
            pcall(OnProgressUpdated, 0, nil, "OK")
        end
    end))
end

-- ============================================================================
-- 12. INTERACTIVE MODERN UI HUB (STEALTH MOUNT + OPAQUE IDENTITY)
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
    BgMain      = Color3.fromRGB(20, 12, 16),     -- Deep Winter Crimson-Pine
    BgSidebar   = Color3.fromRGB(46, 13, 21),     -- Rich Christmas Crimson Sidebar
    BgCard      = Color3.fromRGB(38, 16, 24),     -- Festive Cranberry Card
    BgCardHover = Color3.fromRGB(66, 22, 34),     -- Warm Holly Hover
    Accent      = Color3.fromRGB(248, 206, 98),   -- Warm Christmas Gold
    AccentDark  = Color3.fromRGB(192, 28, 48),    -- Santa Crimson Red
    Success     = Color3.fromRGB(26, 162, 94),    -- Pine Tree Evergreen
    Warning     = Color3.fromRGB(255, 196, 68),   -- Candlelight Gold
    Danger      = Color3.fromRGB(218, 46, 64),    -- Holly Berry Red
    TextPrimary = Color3.fromRGB(252, 250, 246),  -- Snow Frost White
    TextMuted   = Color3.fromRGB(216, 200, 194),  -- Frost Silver-Gold
    Border      = Color3.fromRGB(224, 178, 82),   -- Festive Champagne Gold
}

local ScreenGui = CreateElement("ScreenGui", {
    Name = StealthGuiName,
    ResetOnSpawn = false,
    ZIndexBehavior = Enum.ZIndexBehavior.Sibling,
    IgnoreGuiInset = true
})
MountGuiRoot(ScreenGui)

-- ============================================================================
-- 3D ANIMATED SNOWMAN (☃️) EMBLEM BUILDER
-- ============================================================================
local Animated3DSnowmen = {}

local function CreateAnimatedSnowmanEmblem(parent, sizePx, posUDim2, anchorVec, zIndexBase)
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

    -- 3D Layered Specular Sheen (Gold + Ruby + Frost White)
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
-- FLOATING TOGGLE BUTTON (CLICK TO OPEN / HIDE PANEL)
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
CreateAnimatedSnowmanEmblem(FloatingToggleBtn, 46, UDim2.new(0.5, 0, 0.5, 0), Vector2.new(0.5, 0.5), 51)

-- Status Indicator Pill at bottom of Floating Toggle
local FloatingStateTag = CreateElement("TextLabel", {
    Size = UDim2.new(0, 48, 0, 14),
    Position = UDim2.new(0.5, 0, 1, 2),
    AnchorPoint = Vector2.new(0.5, 0),
    BackgroundColor3 = Color3.fromRGB(28, 10, 15),
    Text = "NATAL",
    TextColor3 = Color3.fromRGB(248, 208, 108),
    Font = Enum.Font.GothamBlack,
    TextSize = 9,
    ZIndex = 55
}, FloatingToggleBtn)
CreateElement("UICorner", { CornerRadius = UDim.new(0, 5) }, FloatingStateTag)
CreateElement("UIStroke", { Color = Color3.fromRGB(212, 168, 78), Thickness = 1 }, FloatingStateTag)

-- ============================================================================
-- MAIN HUB PANEL (STARTS HIDDEN UNTIL FLOATING TOGGLE CLICKED)
-- ============================================================================
local HEADER_HEIGHT = 56
local CurrentPanelWidth = 690
local CurrentPanelHeight = 460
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

-- Subtle Layered Gradient Backdrop
CreateElement("UIGradient", {
    Color = ColorSequence.new({
        ColorSequenceKeypoint.new(0.00, Color3.fromRGB(28, 12, 17)),
        ColorSequenceKeypoint.new(0.50, Color3.fromRGB(20, 9, 13)),
        ColorSequenceKeypoint.new(1.00, Color3.fromRGB(16, 24, 20)),
    }),
    Rotation = 135
}, MainFrame)

-- 4-Corner 3D Animated Snowman (☃️) Ornaments on every corner of the Panel
local CornerTL = CreateAnimatedSnowmanEmblem(PanelShell, 28, UDim2.new(0, 2, 0, 2), Vector2.new(0.5, 0.5), 30)
local CornerTR = CreateAnimatedSnowmanEmblem(PanelShell, 28, UDim2.new(1, -2, 0, 2), Vector2.new(0.5, 0.5), 30)
local CornerBL = CreateAnimatedSnowmanEmblem(PanelShell, 28, UDim2.new(0, 2, 1, -2), Vector2.new(0.5, 0.5), 30)
local CornerBR = CreateAnimatedSnowmanEmblem(PanelShell, 28, UDim2.new(1, -2, 1, -2), Vector2.new(0.5, 0.5), 30)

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
local HeaderSnowman = CreateAnimatedSnowmanEmblem(TopBar, 34, UDim2.new(0, 32, 0.5, 0), Vector2.new(0.5, 0.5), 14)

-- Row 1: Primary Menu Title ("BimSakSin Hub") + Auto-Updated Version Tag behind it
local TitleRowContainer = CreateElement("Frame", {
    Size = UDim2.new(0, 360, 0, 22),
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
    Size = UDim2.new(0, 360, 0, 16),
    Position = UDim2.new(0, 56, 0, 31),
    BackgroundTransparency = 1,
    Text = SCRIPT_META.Subtitle,
    TextColor3 = Colors.Accent,
    Font = Enum.Font.GothamSemibold,
    TextSize = 10,
    TextXAlignment = Enum.TextXAlignment.Left,
    ZIndex = 13
}, TopBar)

-- Subtle Falling Snowflakes (❄) inside Christmas TopBar
local HeaderSnowflakes = {}
for i = 1, 8 do
    local flake = CreateElement("TextLabel", {
        Size = UDim2.new(0, 14, 0, 14),
        Position = UDim2.new((i - 0.5) / 8, 0, ((i * 37) % 100) / 100, 0),
        BackgroundTransparency = 1,
        Text = (i % 2 == 0) and "❄" or "✦",
        TextColor3 = (i % 3 == 0) and Colors.Accent or Color3.fromRGB(245, 250, 255),
        TextTransparency = 0.58,
        Font = Enum.Font.GothamBold,
        TextSize = (i % 2 == 0) and 11 or 9,
        ZIndex = 12
    }, TopBar)
    table.insert(HeaderSnowflakes, {
        Label = flake,
        BaseX = (i - 0.5) / 8,
        Speed = 0.16 + ((i % 4) * 0.045),
        Phase = i * 1.15
    })
end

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
        TitleRowContainer.Position = UDim2.new(0, 56, 0, 7)
        PanelShell.Size = UDim2.new(0, CurrentPanelWidth, 0, CurrentPanelHeight)
        MinimizeBtn.Text = "-"
    end
end))

-- Floating Toggle Click & Smooth Drag Logic
local function ToggleMainPanelVisibility()
    local nextVis = not PanelShell.Visible
    PanelShell.Visible = nextVis
    FloatingStateTag.Text = nextVis and "OPEN" or "NATAL"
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

-- Smooth 3D Snowman (☃️) Gentle Sway, 3D Parallax & Christmas Snowflake Loop
local SnowmanAnimTime = 0
TrackConnection(RunService.RenderStepped:Connect(function(dt)
    SnowmanAnimTime = SnowmanAnimTime + dt
    for idx, item in ipairs(Animated3DSnowmen) do
        -- Always animate Floating Toggle (#1); animate panel snowmen when panel is open
        if (idx == 1 or PanelShell.Visible) and item.Holder and item.Holder.Parent then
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
    if PanelShell.Visible then
        for _, sf in ipairs(HeaderSnowflakes) do
            if sf.Label and sf.Label.Parent then
                local yPos = ((SnowmanAnimTime * sf.Speed) + sf.Phase) % 1.0
                local xDrift = math.sin((SnowmanAnimTime * 1.6) + sf.Phase) * 0.025
                sf.Label.Position = UDim2.new(math.clamp(sf.BaseX + xDrift, 0.02, 0.96), 0, yPos, -4)
            end
        end
    end
end))

local Sidebar = CreateElement("ScrollingFrame", {
    Size = UDim2.new(0, 162, 1, -HEADER_HEIGHT),
    Position = UDim2.new(0, 0, 0, HEADER_HEIGHT),
    BackgroundColor3 = Colors.BgSidebar,
    BorderSizePixel = 0,
    ScrollBarThickness = 2,
    ScrollBarImageColor3 = Colors.Accent,
    CanvasSize = UDim2.new(0, 0, 0, 0),
    AutomaticCanvasSize = Enum.AutomaticSize.Y
}, MainFrame)
CreateElement("UIGradient", {
    Color = ColorSequence.new({
        ColorSequenceKeypoint.new(0.00, Color3.fromRGB(54, 15, 24)),
        ColorSequenceKeypoint.new(0.65, Color3.fromRGB(34, 13, 19)),
        ColorSequenceKeypoint.new(1.00, Color3.fromRGB(20, 44, 32)),
    }),
    Rotation = 90
}, Sidebar)
CreateElement("UIListLayout", {
    Padding = UDim.new(0, 5),
    SortOrder = Enum.SortOrder.LayoutOrder
}, Sidebar)
CreateElement("UIPadding", {
    PaddingTop = UDim.new(0, 8),
    PaddingBottom = UDim.new(0, 8),
    PaddingLeft = UDim.new(0, 8),
    PaddingRight = UDim.new(0, 8)
}, Sidebar)

local ContentArea = CreateElement("Frame", {
    Size = UDim2.new(1, -162, 1, -HEADER_HEIGHT),
    Position = UDim2.new(0, 162, 0, HEADER_HEIGHT),
    BackgroundTransparency = 1
}, MainFrame)

local Pages = {}
local TabButtons = {}
local TabStrokes = {}

local function SwitchTab(tabKey)
    for key, page in pairs(Pages) do
        page.Visible = (key == tabKey)
    end
    for key, btn in pairs(TabButtons) do
        local st = TabStrokes[key]
        if key == tabKey then
            btn.BackgroundColor3 = Colors.AccentDark
            btn.TextColor3 = Colors.TextPrimary
            if st then
                st.Color = Colors.Border
                st.Transparency = 0.1
            end
        else
            btn.BackgroundColor3 = Colors.BgCard
            btn.TextColor3 = Colors.TextMuted
            if st then
                st.Color = Color3.fromRGB(92, 42, 54)
                st.Transparency = 0.55
            end
        end
    end
end

local function CreateTab(key, labelText, order)
    local btn = CreateElement("TextButton", {
        Size = UDim2.new(1, 0, 0, 31),
        BackgroundColor3 = Colors.BgCard,
        Text = "  " .. labelText,
        TextColor3 = Colors.TextMuted,
        Font = Enum.Font.GothamSemibold,
        TextSize = 11,
        TextXAlignment = Enum.TextXAlignment.Left,
        LayoutOrder = order
    }, Sidebar)
    CreateElement("UICorner", { CornerRadius = UDim.new(0, 6) }, btn)
    local btnStroke = CreateElement("UIStroke", {
        Color = Color3.fromRGB(92, 42, 54),
        Thickness = 1,
        Transparency = 0.55
    }, btn)
    TabStrokes[key] = btnStroke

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
        Padding = UDim.new(0, 7),
        SortOrder = Enum.SortOrder.LayoutOrder
    }, page)

    TabButtons[key] = btn
    Pages[key] = page

    TrackConnection(btn.MouseButton1Click:Connect(function()
        SwitchTab(key)
    end))

    return page
end

local PageExport   = CreateTab("Export",   "1. Map Copy (4-Pass)", 1)
local PageRemotes  = CreateTab("Remotes",  "2. Remote & Spy", 2)
local PagePlayer   = CreateTab("Player",   "3. Player & Movement", 3)
local PageVisual   = CreateTab("Visual",   "4. Visual & ESP", 4)
local PageTuning   = CreateTab("Tuning",   "5. Scope & Performa", 5)
local PageSecurity = CreateTab("Security", "6. Anti-Detect & Guard", 6)
local PageLogs     = CreateTab("Logs",     "7. Log & Konfigurasi", 7)
local PageInfo     = CreateTab("Info",     "8. Info & Dukungan Dev", 8)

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
local ControlsRow = CreateElement("Frame", {
    Size = UDim2.new(1, 0, 0, 36),
    BackgroundTransparency = 1,
    LayoutOrder = 1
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
        LayoutOrder = p + 1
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
    LayoutOrder = 6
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
        "Scripts: %d | Remotes: %d (Traps Blocked: %d) | AI Synth: %d | Instances: %d | File: %s",
        State.Stats.ScriptsDecompiled,
        State.Stats.RemotesMapped,
        State.Stats.HoneypotsQuarantined,
        State.Stats.ServerScriptsSynthesized,
        State.Stats.InstancesExported,
        State.Stats.LastExportFile
    )
end

-- ============================================================================
-- TAB 2: REMOTE COPY & LIVE SPY EXPLORER (MANUAL START + HONEYPOT-SAFE)
-- ============================================================================
local ToggleRemoteCaptureBtn = CreateElement("TextButton", {
    Size = UDim2.new(1, 0, 0, 36),
    BackgroundColor3 = Color3.fromRGB(24, 154, 84),
    Text = "▶ MULAI REMOTE COPY (STANDBY - TIDAK OTOMATIS)",
    TextColor3 = Colors.TextPrimary,
    Font = Enum.Font.GothamBold,
    TextSize = 12,
    LayoutOrder = 1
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
        if Config.ZeroMetamethodMode then
            InstallDirectRemoteMethodHooks()
        else
            InstallSecurityAndRemoteHooks()
        end
        AddLog("INFO", "[Remote Copy] Live Remote Capture DIMULAI secara manual oleh user.")
    else
        AddLog("INFO", "[Remote Copy] Live Remote Capture DIHENTIKAN (Standby).")
    end
end

TrackConnection(ToggleRemoteCaptureBtn.MouseButton1Click:Connect(function()
    SetRemoteCopyActive(not State.IsRemoteCopyActive)
end))

local _, setSpyToggle = CreateToggleRow(PageRemotes, "Status Live Remote Spy (Manual Start Only)", Config.LiveRemoteSpy, 2, function(v)
    SetRemoteCopyActive(v)
end)
SetRemoteSpyToggleVisual = setSpyToggle

local RemoteTopActions = CreateElement("Frame", {
    Size = UDim2.new(1, 0, 0, 32),
    BackgroundTransparency = 1,
    LayoutOrder = 3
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
    Size = UDim2.new(1, 0, 0, 232),
    BackgroundColor3 = Colors.BgCard,
    BorderSizePixel = 0,
    ScrollBarThickness = 4,
    CanvasSize = UDim2.new(0, 0, 0, 0),
    AutomaticCanvasSize = Enum.AutomaticSize.Y,
    LayoutOrder = 4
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
-- TAB 5: SCOPE & PERFORMA (ANTI-FREEZE, PASS FILTER & SERVICE SCOPE)
-- ============================================================================
local HeaderPerfBanner = CreateElement("Frame", {
    Size = UDim2.new(1, 0, 0, 34),
    BackgroundColor3 = Colors.BgSidebar,
    LayoutOrder = 1
}, PageTuning)
CreateElement("UICorner", { CornerRadius = UDim.new(0, 7) }, HeaderPerfBanner)
CreateElement("UIStroke", { Color = Colors.AccentDark, Thickness = 1 }, HeaderPerfBanner)
CreateElement("TextLabel", {
    Size = UDim2.new(1, -20, 1, 0),
    Position = UDim2.new(0, 12, 0, 0),
    BackgroundTransparency = 1,
    Text = "1. PENGATURAN ANTI-FREEZE & SKALA TAMPILAN",
    TextColor3 = Colors.Accent,
    Font = Enum.Font.GothamBold,
    TextSize = 11,
    TextXAlignment = Enum.TextXAlignment.Left
}, HeaderPerfBanner)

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

-- Theme Selector Bar (Christmas Gold, Midnight Cyan, Emerald Matrix, Crimson Obsidian)
local ThemeBar = CreateElement("Frame", {
    Size = UDim2.new(1, 0, 0, 34),
    BackgroundColor3 = Colors.BgCard,
    LayoutOrder = 4
}, PageTuning)
CreateElement("UICorner", { CornerRadius = UDim.new(0, 7) }, ThemeBar)
CreateElement("UIListLayout", {
    FillDirection = Enum.FillDirection.Horizontal,
    Padding = UDim.new(0, 4),
    VerticalAlignment = Enum.VerticalAlignment.Center,
    HorizontalAlignment = Enum.HorizontalAlignment.Center
}, ThemeBar)

local THEME_PALETTES = {
    ChristmasGold   = { Label = "Natal Gold",    Main = Color3.fromRGB(20, 12, 16), Side = Color3.fromRGB(46, 13, 21), Card = Color3.fromRGB(38, 16, 24), Accent = Color3.fromRGB(248, 206, 98), Dark = Color3.fromRGB(192, 28, 48) },
    MidnightCyan    = { Label = "Midnight Cyan", Main = Color3.fromRGB(12, 16, 24), Side = Color3.fromRGB(18, 26, 38), Card = Color3.fromRGB(22, 32, 46), Accent = Color3.fromRGB(72, 218, 255), Dark = Color3.fromRGB(24, 118, 175) },
    EmeraldMatrix   = { Label = "Emerald Dark",  Main = Color3.fromRGB(10, 20, 16), Side = Color3.fromRGB(15, 34, 26), Card = Color3.fromRGB(20, 44, 34), Accent = Color3.fromRGB(74, 242, 152), Dark = Color3.fromRGB(22, 142, 86) },
    CrimsonObsidian = { Label = "Obsidian Red",  Main = Color3.fromRGB(14, 14, 18), Side = Color3.fromRGB(26, 20, 24), Card = Color3.fromRGB(34, 24, 28), Accent = Color3.fromRGB(255, 92, 108), Dark = Color3.fromRGB(182, 32, 48) },
}

local function ApplyUiTheme(themeKey)
    local pal = THEME_PALETTES[themeKey]
    if not pal then return end
    Config.Theme = themeKey
    MainFrame.BackgroundColor3 = pal.Main
    TopBar.BackgroundColor3 = pal.Side
    Sidebar.BackgroundColor3 = pal.Side
    MainBorderStroke.Color = pal.Accent
    VersionBadge.TextColor3 = pal.Accent
    HubSubtitleLabel.TextColor3 = pal.Accent
    AddLog("INFO", "[Theme] Tema antarmuka diterapkan: " .. pal.Label)
end

for idx, tKey in ipairs({"ChristmasGold", "MidnightCyan", "EmeraldMatrix", "CrimsonObsidian"}) do
    local pal = THEME_PALETTES[tKey]
    local tBtn = CreateElement("TextButton", {
        Size = UDim2.new(0.24, -2, 0, 24),
        BackgroundColor3 = pal.Dark,
        Text = pal.Label,
        TextColor3 = Colors.TextPrimary,
        Font = Enum.Font.GothamBold,
        TextSize = 10,
        LayoutOrder = idx
    }, ThemeBar)
    CreateElement("UICorner", { CornerRadius = UDim.new(0, 5) }, tBtn)
    TrackConnection(tBtn.MouseButton1Click:Connect(function()
        ApplyUiTheme(tKey)
    end))
end

local HeaderPassBanner = CreateElement("Frame", {
    Size = UDim2.new(1, 0, 0, 34),
    BackgroundColor3 = Colors.BgSidebar,
    LayoutOrder = 5
}, PageTuning)
CreateElement("UICorner", { CornerRadius = UDim.new(0, 7) }, HeaderPassBanner)
CreateElement("UIStroke", { Color = Colors.AccentDark, Thickness = 1 }, HeaderPassBanner)
CreateElement("TextLabel", {
    Size = UDim2.new(1, -20, 1, 0),
    Position = UDim2.new(0, 12, 0, 0),
    BackgroundTransparency = 1,
    Text = "2. FILTER TAHAPAN PIPELINE (PASS 1 - PASS 4)",
    TextColor3 = Colors.Accent,
    Font = Enum.Font.GothamBold,
    TextSize = 11,
    TextXAlignment = Enum.TextXAlignment.Left
}, HeaderPassBanner)

CreateToggleRow(PageTuning, "Enable Pass 1 (Decompile Client & Module Scripts)", Config.EnablePass1, 6, function(v) Config.EnablePass1 = v end)
CreateToggleRow(PageTuning, "Enable Pass 2 (Remote Copy & API Mapping)", Config.EnablePass2, 7, function(v) Config.EnablePass2 = v end)
CreateToggleRow(PageTuning, "Enable Pass 3 (Smart AI Server Script Synth)", Config.SmartAISynth, 8, function(v)
    Config.SmartAISynth = v
    Config.EnablePass3 = v
end)
CreateToggleRow(PageTuning, "Enable Pass 4 (Full-Map .rbxlx XML Export)", Config.EnablePass4, 9, function(v) Config.EnablePass4 = v end)

local HeaderSvcBanner = CreateElement("Frame", {
    Size = UDim2.new(1, 0, 0, 34),
    BackgroundColor3 = Colors.BgSidebar,
    LayoutOrder = 10
}, PageTuning)
CreateElement("UICorner", { CornerRadius = UDim.new(0, 7) }, HeaderSvcBanner)
CreateElement("UIStroke", { Color = Colors.AccentDark, Thickness = 1 }, HeaderSvcBanner)
CreateElement("TextLabel", {
    Size = UDim2.new(1, -20, 1, 0),
    Position = UDim2.new(0, 12, 0, 0),
    BackgroundTransparency = 1,
    Text = "3. CAKUPAN SERVICE MAP YANG DISALIN",
    TextColor3 = Colors.Accent,
    Font = Enum.Font.GothamBold,
    TextSize = 11,
    TextXAlignment = Enum.TextXAlignment.Left
}, HeaderSvcBanner)

local orderCounter = 11
for svcName, enabled in pairs(Config.Services) do
    CreateToggleRow(PageTuning, "Service Scope: " .. svcName, enabled, orderCounter, function(v)
        Config.Services[svcName] = v
    end)
    orderCounter = orderCounter + 1
end

-- ============================================================================
-- TAB 6: ANTI-DETECT & SECURITY GUARDS (MOVEMENT BYPASS + METAMETHOD + TRAP SHIELD)
-- ============================================================================
local SecMoveBanner = CreateElement("Frame", {
    Size = UDim2.new(1, 0, 0, 34),
    BackgroundColor3 = Colors.BgSidebar,
    LayoutOrder = 1
}, PageSecurity)
CreateElement("UICorner", { CornerRadius = UDim.new(0, 7) }, SecMoveBanner)
CreateElement("UIStroke", { Color = Colors.AccentDark, Thickness = 1 }, SecMoveBanner)
CreateElement("TextLabel", {
    Size = UDim2.new(1, -20, 1, 0),
    Position = UDim2.new(0, 12, 0, 0),
    BackgroundTransparency = 1,
    Text = "1. PROTEKSI GERAKAN & ANTI-RUBBERBAND (MOVEMENT BYPASS)",
    TextColor3 = Colors.Accent,
    Font = Enum.Font.GothamBold,
    TextSize = 11,
    TextXAlignment = Enum.TextXAlignment.Left
}, SecMoveBanner)

CreateToggleRow(PageSecurity, "Stealth CFrame Bypass (Tanpa BodyVelocity / WalkSpeed Hook)", Config.StealthMovementBypass, 2, function(v)
    Config.StealthMovementBypass = v
    AddLog("INFO", "[Anti-Detect Movement] Stealth CFrame Bypass: " .. tostring(v))
end)

CreateToggleRow(PageSecurity, "Anti-Rubberband Safe Limit (Maks 38 Speed agar Lolos Server)", Config.SafeStepLimiter, 3, function(v)
    Config.SafeStepLimiter = v
    AddLog("INFO", "[Anti-Detect Movement] Safe Step Limiter (<=38): " .. tostring(v))
end)

local SecCoreBanner = CreateElement("Frame", {
    Size = UDim2.new(1, 0, 0, 34),
    BackgroundColor3 = Colors.BgSidebar,
    LayoutOrder = 4
}, PageSecurity)
CreateElement("UICorner", { CornerRadius = UDim.new(0, 7) }, SecCoreBanner)
CreateElement("UIStroke", { Color = Colors.AccentDark, Thickness = 1 }, SecCoreBanner)
CreateElement("TextLabel", {
    Size = UDim2.new(1, -20, 1, 0),
    Position = UDim2.new(0, 12, 0, 0),
    BackgroundTransparency = 1,
    Text = "2. PROTEKSI METAMETHOD, HONEYPOT & STEALTH GUI",
    TextColor3 = Colors.Accent,
    Font = Enum.Font.GothamBold,
    TextSize = 11,
    TextXAlignment = Enum.TextXAlignment.Left
}, SecCoreBanner)

CreateToggleRow(PageSecurity, "Zero-Metamethod Mode (Bypass namecallInstance Detector)", Config.ZeroMetamethodMode, 5, function(v)
    Config.ZeroMetamethodMode = v
    if v then
        AddLog("INFO", "[Anti-Detect] Zero-Metamethod Mode ON (re-execute jika sebelumnya __namecall sempat terpasang).")
    else
        InstallSecurityAndRemoteHooks()
    end
end)
CreateToggleRow(PageSecurity, "Remote Honeypot & Anti-Cheat Trap Quarantine", Config.HoneypotFilter, 6, function(v)
    Config.HoneypotFilter = v
end)
CreateToggleRow(PageSecurity, "cloneref Weak-Table Reference Isolation", Config.UseCloneRef, 7, function(v)
    Config.UseCloneRef = v
end)
CreateToggleRow(PageSecurity, "Stealth GUI Mounting (gethui + Opaque Random Name)", Config.StealthGui, 8, function(v)
    Config.StealthGui = v
end)
CreateToggleRow(PageSecurity, "Legacy __namecall Kick Guard (Off by default - Risky)", Config.AntiKick, 9, function(v)
    Config.AntiKick = v
end)
CreateToggleRow(PageSecurity, "Legacy __namecall Teleport Guard (Off by default - Risky)", Config.BlockForcedTeleport, 10, function(v)
    Config.BlockForcedTeleport = v
end)
CreateToggleRow(PageSecurity, "18-Layer Outbound Telemetry & Anti-Cheat Packet Firewall", Config.OutboundTelemetryFirewall, 10, function(v)
    Config.OutboundTelemetryFirewall = v
    if v then Install18LayerAntiDetectShield() end
end)
CreateToggleRow(PageSecurity, "Direct C-Closure Kick & Forced-Teleport Shield (0 __namecall)", Config.DirectCClosureKickGuard, 10, function(v)
    Config.DirectCClosureKickGuard = v
    if v then Install18LayerAntiDetectShield() end
end)

local DiagCard = CreateElement("TextLabel", {
    Size = UDim2.new(1, 0, 0, 175),
    BackgroundColor3 = Colors.BgCard,
    Text = string.format(
        "%s (%s) — Security Status:\n• Zero-Metamethod Bypass (namecallInstance Safe): %s\n• __namecall Hook Status: DISABLED (Native Instance)\n• cloneref Isolation: %s | gethui: %s\n• Opaque GUI Name: %s\n• hookfunction: %s | decompile: %s | writefile: %s",
        SCRIPT_META.HubName,
        GetFormattedScriptVersion(),
        tostring(Config.ZeroMetamethodMode),
        tostring(type(SafeEnv.cloneref) == "function"),
        tostring(type(SafeEnv.gethui) == "function"),
        StealthGuiName,
        tostring(type(SafeEnv.hookfunction) == "function"),
        tostring(type(SafeEnv.decompile) == "function"),
        tostring(type(SafeEnv.writefile) == "function")
    ),
    TextColor3 = Colors.TextPrimary,
    Font = Enum.Font.Code,
    TextSize = 11,
    TextXAlignment = Enum.TextXAlignment.Left,
    TextYAlignment = Enum.TextYAlignment.Top,
    LayoutOrder = 11
}, PageSecurity)
CreateElement("UICorner", { CornerRadius = UDim.new(0, 7) }, DiagCard)
CreateElement("UIPadding", { PaddingTop = UDim.new(0, 10), PaddingLeft = UDim.new(0, 12) }, DiagCard)

-- ============================================================================
-- TAB 5: ERROR CONSOLE & JSON CONFIG PERSISTENCE
-- ============================================================================
local ConfigBtnRow = CreateElement("Frame", {
    Size = UDim2.new(1, 0, 0, 34),
    BackgroundTransparency = 1,
    LayoutOrder = 1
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
    Size = UDim2.new(1, 0, 0, 300),
    BackgroundColor3 = Colors.BgCard,
    BorderSizePixel = 0,
    ScrollBarThickness = 4,
    CanvasSize = UDim2.new(0, 0, 0, 0),
    AutomaticCanvasSize = Enum.AutomaticSize.Y,
    LayoutOrder = 2
}, PageLogs)
CreateElement("UICorner", { CornerRadius = UDim.new(0, 7) }, LogConsole)
CreateElement("UIListLayout", { Padding = UDim.new(0, 3) }, LogConsole)
CreateElement("UIPadding", { PaddingTop = UDim.new(0, 6), PaddingLeft = UDim.new(0, 8), PaddingRight = UDim.new(0, 8) }, LogConsole)

OnLogAdded = function(entry)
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
-- MODULE 1: STEALTH CAMERA-ANALOG FLY (ZERO BODYMOVER / PLATFORMSTAND DETECTION)
-- ----------------------------------------------------------------------------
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
    local _, hum, root = GetLocalCharacterAndParts()
    if hum then
        pcall(function()
            hum.PlatformStand = false
            hum:ChangeState(Enum.HumanoidStateType.GettingUp)
        end)
    end
    if root then
        pcall(function()
            root.AssemblyLinearVelocity = Vector3.zero
            root.AssemblyAngularVelocity = Vector3.zero
        end)
    end
end

local function SetAdminFlyEnabled(enableState)
    local nextState = (enableState == true)
    Config.FlyEnabled = nextState
    FeatureRuntime.Fly.Active = nextState

    CleanupFlyInstances()
    if not nextState then
        AddLog("INFO", "[Stealth Fly] Dimatikan.")
        return
    end

    local char, _, root = GetLocalCharacterAndParts()
    if not char or not root then
        AddLog("WARN", "[Stealth Fly] Karakter belum siap, menunggu spawn...")
    end

    -- Smooth NoClip loop if enabled
    FeatureRuntime.Fly.NoClipConn = TrackConnection(RunService.Stepped:Connect(function()
        if not FeatureRuntime.Fly.Active or not Config.FlyNoClip then return end
        local c = Players and Players.LocalPlayer and Players.LocalPlayer.Character
        if not c then return end
        for _, part in ipairs(c:GetDescendants()) do
            if part:IsA("BasePart") and part.CanCollide then
                part.CanCollide = false
            end
        end
    end))

    -- Pure CFrame Micro-Step + Gravity Neutralizer (Zero BodyVelocity/BodyGyro/PlatformStand)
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

        -- 2. Mobile / Analog Thumbstick Integration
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

        local speed = tonumber(Config.FlySpeed) or 36
        if Config.SafeStepLimiter then
            speed = math.min(speed, 38)
        end

        local targetVel = moveDir * speed
        local smoothFactor = math.clamp((tonumber(Config.FlySmoothness) or 0.22) * (dt * 60), 0.05, 1.0)
        FeatureRuntime.Fly.CurrentVel = FeatureRuntime.Fly.CurrentVel:Lerp(targetVel, smoothFactor)

        local mode = tostring(Config.FlyMode or "AdminClassicV4")
        local clampedDt = math.min(dt, 0.05)
        local stepOffset = FeatureRuntime.Fly.CurrentVel * clampedDt
        local lookFlat = Vector3.new(forward.X, 0, forward.Z)
        local baseNextPos = r.Position + stepOffset

        if mode == "AdminClassicV4" then
            -- Zero-Drop Classic V4: Full 3D camera pitch orientation + rock-solid hover lock
            r.AssemblyLinearVelocity = Vector3.new(0, 0.01, 0)
            r.AssemblyAngularVelocity = Vector3.zero
            local targetCf = CFrame.lookAt(baseNextPos, baseNextPos + forward)
            r.CFrame = r.CFrame:Lerp(targetCf, math.clamp(smoothFactor * 1.6, 0.25, 1.0))
        elseif mode == "AntiMaliciousStealth" then
            -- AntiMaliciousStealth: Micro-clamped CFrame steps with natural upright Humanoid posture
            r.AssemblyLinearVelocity = Vector3.zero
            r.AssemblyAngularVelocity = Vector3.zero
            local maxStep = math.min(stepOffset.Magnitude, 1.85)
            local safeStep = (stepOffset.Magnitude > 0.0001) and (stepOffset.Unit * maxStep) or Vector3.zero
            local targetRot = (lookFlat.Magnitude > 0.001)
                and CFrame.lookAt(r.Position + safeStep, r.Position + safeStep + lookFlat.Unit)
                or (r.CFrame + safeStep)
            r.CFrame = r.CFrame:Lerp(targetRot, math.clamp(smoothFactor * 1.25, 0.15, 0.9))
        elseif mode == "ZeroDropHybrid" then
            -- ZeroDropHybrid: Blends velocity damping with anti-gravity hover compensation
            r.AssemblyLinearVelocity = FeatureRuntime.Fly.CurrentVel * 0.12
            r.AssemblyAngularVelocity = Vector3.zero
            local targetRot = (lookFlat.Magnitude > 0.001)
                and CFrame.lookAt(baseNextPos, baseNextPos + lookFlat.Unit)
                or (r.CFrame + stepOffset)
            r.CFrame = r.CFrame:Lerp(targetRot, math.clamp(smoothFactor * 1.45, 0.2, 1.0))
        else
            -- SmoothCFrame (Default Analog Glide)
            r.AssemblyLinearVelocity = Vector3.zero
            r.AssemblyAngularVelocity = Vector3.zero
            local targetRot = (lookFlat.Magnitude > 0.001)
                and CFrame.lookAt(baseNextPos, baseNextPos + lookFlat.Unit)
                or (r.CFrame + stepOffset)
            r.CFrame = r.CFrame:Lerp(targetRot, math.clamp(smoothFactor * 1.4, 0.15, 1.0))
        end
    end))

    AddLog("INFO", string.format("[Hybrid Fly: %s] Aktif tanpa BodyMover! Speed: %s.", tostring(Config.FlyMode or "AdminClassicV4"), tostring(Config.FlySpeed)))
end

-- ----------------------------------------------------------------------------
-- MODULE 2: STEALTH UNLIMITED WALKSPEED (ZERO HUMANOID.WALKSPEED TAMPERING)
-- ----------------------------------------------------------------------------
local function ApplyWalkSpeedNow()
    local _, hum, _ = GetLocalCharacterAndParts()
    if hum and not Config.StealthMovementBypass then
        pcall(function()
            hum.WalkSpeed = tonumber(Config.WalkSpeedValue) or 16
        end)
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
        ApplyWalkSpeedNow()
        FeatureRuntime.Speed.HeartbeatConn = TrackConnection(RunService.Heartbeat:Connect(function(dt)
            if not FeatureRuntime.Speed.Active then return end
            local _, hum, root = GetLocalCharacterAndParts()
            if not hum or not root then return end

            local desiredSpeed = tonumber(Config.WalkSpeedValue) or 16
            if Config.SafeStepLimiter then
                desiredSpeed = math.min(desiredSpeed, 38)
            end

            if Config.StealthMovementBypass then
                -- Keep Humanoid.WalkSpeed native (16) so anti-cheat property listeners never trigger!
                local extraSpeed = desiredSpeed - hum.WalkSpeed
                if extraSpeed > 0 and hum.MoveDirection.Magnitude > 0.05 then
                    local clampedDt = math.min(dt, 0.05)
                    root.CFrame = root.CFrame + (hum.MoveDirection.Unit * (extraSpeed * clampedDt))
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
        AddLog("INFO", string.format("[Stealth Speed] Aktif pada %s (Anti-Detect WalkSpeed Bypass: %s).", tostring(Config.WalkSpeedValue), tostring(Config.StealthMovementBypass)))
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

local function TeleportToPlayerUnlimited(targetPlayer)
    if not targetPlayer then
        AddLog("WARN", "[Teleport] Pilih pemain tujuan terlebih dahulu.")
        return false
    end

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

    -- Zero velocity & CFrame pivot across any distance / sub-world coordinate
    pcall(function()
        myRoot.AssemblyLinearVelocity = Vector3.zero
        myRoot.AssemblyAngularVelocity = Vector3.zero
        local myChar = myRoot.Parent
        local destCf = targetCf * CFrame.new(0, 3, 2.5)
        if myChar and myChar:IsA("Model") then
            myChar:PivotTo(destCf)
        else
            myRoot.CFrame = destCf
        end
    end)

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

    -- 1. Red Body Highlight (Visible through walls & across unlimited distance)
    local highlight = Instance.new("Highlight")
    highlight.Name = GenerateOpaqueName(8)
    highlight.Adornee = char
    highlight.FillColor = Color3.fromRGB(255, 35, 35)       -- Merah solid terang
    highlight.FillTransparency = 0.42
    highlight.OutlineColor = Color3.fromRGB(255, 80, 80)
    highlight.OutlineTransparency = 0.05
    highlight.DepthMode = Enum.HighlightDepthMode.AlwaysOnTop
    highlight.Enabled = (Config.EspShowBody == true)
    highlight.Parent = espParent

    -- 2. BillboardGui with MaxDistance = math.huge (Unlimited visibility at any range, natural world perspective)
    local billboard = Instance.new("BillboardGui")
    billboard.Name = GenerateOpaqueName(8)
    billboard.Adornee = head
    billboard.AlwaysOnTop = true
    billboard.MaxDistance = math.huge -- Tanpa batas jarak sama sekali
    billboard.Size = UDim2.new(0, 230, 0, 58)
    billboard.StudsOffset = Vector3.new(0, 2.85, 0)
    billboard.LightInfluence = 0
    billboard.ResetOnSpawn = false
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

    -- 4. Real-Time HP Label (Green-to-Red dynamic health readout)
    local hpLabel = Instance.new("TextLabel")
    hpLabel.AutomaticSize = Enum.AutomaticSize.XY
    hpLabel.Size = UDim2.new(0, 0, 0, 0)
    hpLabel.BackgroundTransparency = 1
    hpLabel.Text = "HP: 100/100"
    hpLabel.TextColor3 = Color3.fromRGB(85, 255, 130)
    hpLabel.Font = Enum.Font.GothamBold
    hpLabel.TextSize = 11
    hpLabel.TextStrokeColor3 = Color3.fromRGB(12, 12, 14)
    hpLabel.TextStrokeTransparency = 0.15
    hpLabel.Visible = (Config.EspShowHealth == true)
    hpLabel.LayoutOrder = 2
    hpLabel.Parent = container

    -- 5. Yellow Distance Label (No banner, clean readable yellow font with matte shadow)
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
    distLabel.LayoutOrder = 3
    distLabel.Parent = container

    local entry = {
        Player = plr,
        Character = char,
        Head = head,
        Gui = billboard,
        Highlight = highlight,
        NameWrap = nameWrap,
        NameLabel = nameLabel,
        HpLabel = hpLabel,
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
    if plr.Character then
        task.spawn(AttachEspToCharacter, plr, plr.Character)
    end
    plr.CharacterAdded:Connect(function(newChar)
        if FeatureRuntime.Esp.Active then
            task.wait(0.15)
            AttachEspToCharacter(plr, newChar)
        end
    end)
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
                if entry.HpLabel then
                    entry.HpLabel.Visible = (Config.EspShowHealth == true)
                end
                entry.DistLabel.Visible = (Config.EspShowDistance == true)
                entry.Highlight.Enabled = (Config.EspShowBody == true)

                if entry.BorderGradient then
                    entry.BorderGradient.Rotation = rotAngle
                end

                if Config.EspShowHealth and entry.HpLabel and entry.Character then
                    local hum = entry.Character:FindFirstChildOfClass("Humanoid")
                    if hum then
                        local hp = math.max(0, math.floor(hum.Health + 0.5))
                        local maxHp = math.max(1, math.floor(hum.MaxHealth + 0.5))
                        local ratio = math.clamp(hp / maxHp, 0, 1)
                        entry.HpLabel.Text = string.format("HP: %d/%d", hp, maxHp)
                        entry.HpLabel.TextColor3 = Color3.fromRGB(
                            math.floor(255 * (1 - ratio) + 60 * ratio),
                            math.floor(245 * ratio + 65 * (1 - ratio)),
                            95
                        )
                    else
                        entry.HpLabel.Text = "HP: --"
                    end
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
-- TAB 3 UI: PLAYER & MOVEMENT (FLY, WALKSPEED & CROSS-REALM TELEPORT)
-- ============================================================================
-- SECTION 1: ADMIN SMOOTH CAMERA-ANALOG FLY
CreateSectionBanner(PagePlayer, "1. ADMIN SMOOTH FLY (ANALOG KAMERA HALUS)", "WASD / Analog + Space/E (Naik) + Ctrl/Q (Turun) | Tanpa BodyMover", 1)

CreateToggleRow(PagePlayer, "Aktifkan Admin Smooth Fly", Config.FlyEnabled, 2, function(v)
    SetAdminFlyEnabled(v)
end)

CreateToggleRow(PagePlayer, "Fly No-Clip (Tembus Dinding & Objek Map)", Config.FlyNoClip, 3, function(v)
    Config.FlyNoClip = v
end)

-- Hybrid Fly Mode Selector (4 Modes)
local FlyModeRow = CreateElement("Frame", {
    Size = UDim2.new(1, 0, 0, 32),
    BackgroundColor3 = Colors.BgCard,
    LayoutOrder = 3
}, PagePlayer)
CreateElement("UICorner", { CornerRadius = UDim.new(0, 7) }, FlyModeRow)
CreateElement("UIListLayout", {
    FillDirection = Enum.FillDirection.Horizontal,
    Padding = UDim.new(0, 4),
    VerticalAlignment = Enum.VerticalAlignment.Center,
    HorizontalAlignment = Enum.HorizontalAlignment.Center
}, FlyModeRow)

local FLY_MODES = {
    { Id = "AdminClassicV4",       Label = "Classic V4" },
    { Id = "AntiMaliciousStealth", Label = "Anti-Cheat" },
    { Id = "ZeroDropHybrid",       Label = "Zero-Drop" },
    { Id = "SmoothCFrame",         Label = "Smooth" },
}
local FlyModeBtns = {}
for idx, mInfo in ipairs(FLY_MODES) do
    local mBtn = CreateElement("TextButton", {
        Size = UDim2.new(0.24, -2, 0, 24),
        BackgroundColor3 = (Config.FlyMode == mInfo.Id) and Colors.AccentDark or Colors.BgSidebar,
        Text = mInfo.Label,
        TextColor3 = Colors.TextPrimary,
        Font = Enum.Font.GothamBold,
        TextSize = 10,
        LayoutOrder = idx
    }, FlyModeRow)
    CreateElement("UICorner", { CornerRadius = UDim.new(0, 5) }, mBtn)
    FlyModeBtns[mInfo.Id] = mBtn
    TrackConnection(mBtn.MouseButton1Click:Connect(function()
        Config.FlyMode = mInfo.Id
        for idKey, b in pairs(FlyModeBtns) do
            b.BackgroundColor3 = (idKey == mInfo.Id) and Colors.AccentDark or Colors.BgSidebar
        end
        AddLog("INFO", "[Fly Engine] Mode diubah ke: " .. mInfo.Id)
    end))
end

CreateUnlimitedSpeedInputCard(PagePlayer, "Fly Speed", Config.FlySpeed, {36, 80, 150, 350, 800}, 4, function(newSpeed)
    Config.FlySpeed = newSpeed
    AddLog("INFO", "[Admin Fly] Kecepatan Fly diatur ke: " .. tostring(newSpeed))
end)

CreateStepperSlider(PagePlayer, "Kehalusan Analog Kamera (Smoothness)", 0.05, 1.0, 0.05, Config.FlySmoothness, "", 5, function(val)
    Config.FlySmoothness = val
end)

-- Mobile / Touch Vertical Altitude Controls for Fly
local FlyAltRow = CreateElement("Frame", {
    Size = UDim2.new(1, 0, 0, 30),
    BackgroundTransparency = 1,
    LayoutOrder = 6
}, PagePlayer)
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

-- SECTION 2: UNLIMITED WALKSPEED / SPEED HACK
CreateSectionBanner(PagePlayer, "2. UNLIMITED WALKSPEED (KECEPATAN LARI)", "Ketik angka kecepatan bebas atau pilih preset cepat", 7)

CreateToggleRow(PagePlayer, "Aktifkan Unlimited WalkSpeed", Config.WalkSpeedEnabled, 8, function(v)
    SetUnlimitedWalkSpeedEnabled(v)
end)

CreateUnlimitedSpeedInputCard(PagePlayer, "WalkSpeed", Config.WalkSpeedValue, {16, 36, 80, 180, 500}, 9, function(newWalkSpeed)
    Config.WalkSpeedValue = newWalkSpeed
    if Config.WalkSpeedEnabled then
        ApplyWalkSpeedNow()
    end
    AddLog("INFO", "[WalkSpeed] Kecepatan lari diatur ke: " .. tostring(newWalkSpeed))
end)

-- SECTION 3: UNLIMITED CROSS-REALM / MULTI-WORLD PLAYER TELEPORT
CreateSectionBanner(PagePlayer, "3. TELEPORT PEMAIN (LINTAS JARAK & DUNIA)", "Menjangkau pemain di koordinat/sub-dunia manapun dalam map", 10)

local SelectedPlayerLbl = CreateElement("TextLabel", {
    Size = UDim2.new(1, 0, 0, 28),
    BackgroundColor3 = Colors.BgCard,
    Text = "Target Pemain: Belum dipilih (Klik nama pemain di daftar bawah)",
    TextColor3 = Colors.Accent,
    Font = Enum.Font.GothamSemibold,
    TextSize = 11,
    LayoutOrder = 11
}, PagePlayer)
CreateElement("UICorner", { CornerRadius = UDim.new(0, 6) }, SelectedPlayerLbl)

local TpActionRow = CreateElement("Frame", {
    Size = UDim2.new(1, 0, 0, 32),
    BackgroundTransparency = 1,
    LayoutOrder = 12
}, PagePlayer)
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
    Size = UDim2.new(1, 0, 0, 130),
    BackgroundColor3 = Colors.BgCard,
    BorderSizePixel = 0,
    ScrollBarThickness = 4,
    CanvasSize = UDim2.new(0, 0, 0, 0),
    AutomaticCanvasSize = Enum.AutomaticSize.Y,
    LayoutOrder = 13
}, PagePlayer)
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

-- ============================================================================
-- TAB 4 UI: VISUAL & ESP (DEDICATED PLAYER ESP & HIGHLIGHT CONTROLS)
-- ============================================================================
CreateSectionBanner(PageVisual, "1. MASTER KONTROL ESP PEMAIN", "Deteksi posisi seluruh pemain di dalam server tanpa batas jarak", 1)

CreateToggleRow(PageVisual, "Aktifkan Master ESP (Tanpa Batas Jarak)", Config.EspEnabled, 2, function(v)
    SetCustomEspEnabled(v)
end)

CreateSectionBanner(PageVisual, "2. KUSTOMISASI ELEMEN VISUAL ESP", "Atur tampilan label nama, jarak meter, dan highlight tubuh avatar", 3)

CreateToggleRow(PageVisual, "ESP Nama Merah (Latar Hitam Doff + Border Putih Bergerak)", Config.EspShowName, 4, function(v)
    Config.EspShowName = v
end)

CreateToggleRow(PageVisual, "ESP HP Real-Time Pemain (Indikator Darah Dinamis)", Config.EspShowHealth, 5, function(v)
    Config.EspShowHealth = v
end)

CreateToggleRow(PageVisual, "ESP Jarak Pemain (Teks Kuning dalam Meter)", Config.EspShowDistance, 6, function(v)
    Config.EspShowDistance = v
end)

CreateToggleRow(PageVisual, "Highlight Tubuh Avatar Merah (Tembus Dinding)", Config.EspShowBody, 6, function(v)
    Config.EspShowBody = v
end)

-- ============================================================================
-- TAB 8 UI: INFORMASI DEVELOPER, KOMUNITAS & DUKUNGAN DONASI
-- ============================================================================
local DEV_LINKS = {
    Discord  = "https://discord.gg/YwMCBq22f2",
    Telegram = "https://t.me/wiisshop",
    Linktree = "https://linktr.ee/bimsaksin",
}

CreateSectionBanner(PageInfo, "INFORMASI DEVELOPER & KOMUNITAS RESMI", "Kanal informasi pembaruan script, bantuan pengguna, dan dukungan developer", 1)

-- Developer & Project Overview Card
local DevProfileCard = CreateElement("Frame", {
    Size = UDim2.new(1, 0, 0, 92),
    BackgroundColor3 = Colors.BgCard,
    LayoutOrder = 2
}, PageInfo)
CreateElement("UICorner", { CornerRadius = UDim.new(0, 8) }, DevProfileCard)
CreateElement("UIStroke", { Color = Colors.Border, Thickness = 1.1 }, DevProfileCard)

CreateElement("TextLabel", {
    Size = UDim2.new(1, -24, 0, 20),
    Position = UDim2.new(0, 12, 0, 8),
    BackgroundTransparency = 1,
    Text = string.format("%s  (%s)  —  Official Developer Hub", SCRIPT_META.HubName, GetFormattedScriptVersion()),
    TextColor3 = Colors.Accent,
    Font = Enum.Font.GothamBold,
    TextSize = 12,
    TextXAlignment = Enum.TextXAlignment.Left
}, DevProfileCard)

CreateElement("TextLabel", {
    Size = UDim2.new(1, -24, 0, 16),
    Position = UDim2.new(0, 12, 0, 28),
    BackgroundTransparency = 1,
    Text = "Developer: BimSakSin   |   Status: Aktif & Terawat   |   Lisensi: Rilis Resmi",
    TextColor3 = Colors.Success,
    Font = Enum.Font.GothamSemibold,
    TextSize = 10,
    TextXAlignment = Enum.TextXAlignment.Left
}, DevProfileCard)

CreateElement("TextLabel", {
    Size = UDim2.new(1, -24, 0, 38),
    Position = UDim2.new(0, 12, 0, 46),
    BackgroundTransparency = 1,
    Text = "Terima kasih telah menggunakan script ini. Bergabunglah ke komunitas resmi untuk info update terbaru, atau dukung developer melalui donasi agar pengembangan fitur dan pembaruan anti-detect terus berlanjut.",
    TextColor3 = Colors.TextMuted,
    Font = Enum.Font.Gotham,
    TextSize = 10,
    TextWrapped = true,
    TextXAlignment = Enum.TextXAlignment.Left,
    TextYAlignment = Enum.TextYAlignment.Top
}, DevProfileCard)

local function CreateProfessionalLinkCard(parent, titleText, descText, urlText, buttonLabel, accentColor, order)
    local card = CreateElement("Frame", {
        Size = UDim2.new(1, 0, 0, 74),
        BackgroundColor3 = Colors.BgCard,
        LayoutOrder = order
    }, parent)
    CreateElement("UICorner", { CornerRadius = UDim.new(0, 8) }, card)
    CreateElement("UIStroke", { Color = Color3.fromRGB(92, 64, 42), Thickness = 1 }, card)

    local leftStripe = CreateElement("Frame", {
        Size = UDim2.new(0, 4, 1, -14),
        Position = UDim2.new(0, 8, 0, 7),
        BackgroundColor3 = accentColor,
        BorderSizePixel = 0
    }, card)
    CreateElement("UICorner", { CornerRadius = UDim.new(0, 2) }, leftStripe)

    CreateElement("TextLabel", {
        Size = UDim2.new(1, -148, 0, 18),
        Position = UDim2.new(0, 20, 0, 6),
        BackgroundTransparency = 1,
        Text = titleText,
        TextColor3 = Colors.TextPrimary,
        Font = Enum.Font.GothamBold,
        TextSize = 12,
        TextXAlignment = Enum.TextXAlignment.Left
    }, card)

    CreateElement("TextLabel", {
        Size = UDim2.new(1, -148, 0, 15),
        Position = UDim2.new(0, 20, 0, 24),
        BackgroundTransparency = 1,
        Text = descText,
        TextColor3 = Colors.TextMuted,
        Font = Enum.Font.Gotham,
        TextSize = 10,
        TextXAlignment = Enum.TextXAlignment.Left,
        TextTruncate = Enum.TextTruncate.AtEnd
    }, card)

    local urlBox = CreateElement("TextBox", {
        Size = UDim2.new(1, -148, 0, 22),
        Position = UDim2.new(0, 20, 0, 43),
        BackgroundColor3 = Colors.BgSidebar,
        Text = urlText,
        TextColor3 = Colors.Accent,
        Font = Enum.Font.Code,
        TextSize = 11,
        TextXAlignment = Enum.TextXAlignment.Left,
        TextEditable = false,
        ClearTextOnFocus = false
    }, card)
    CreateElement("UICorner", { CornerRadius = UDim.new(0, 5) }, urlBox)
    CreateElement("UIPadding", { PaddingLeft = UDim.new(0, 7), PaddingRight = UDim.new(0, 7) }, urlBox)

    local copyBtn = CreateElement("TextButton", {
        Size = UDim2.new(0, 114, 0, 32),
        Position = UDim2.new(1, -124, 0.5, -16),
        BackgroundColor3 = accentColor,
        Text = buttonLabel,
        TextColor3 = Colors.TextPrimary,
        Font = Enum.Font.GothamBold,
        TextSize = 10
    }, card)
    CreateElement("UICorner", { CornerRadius = UDim.new(0, 6) }, copyBtn)

    TrackConnection(copyBtn.MouseButton1Click:Connect(function()
        if type(SafeEnv.setclipboard) == "function" then
            SafeEnv.setclipboard(urlText)
            copyBtn.Text = "TERSALIN ✓"
            copyBtn.BackgroundColor3 = Colors.Success
            AddLog("INFO", string.format("[Info Dev] Link %s disalin ke clipboard: %s", titleText, urlText))
            task.delay(1.8, function()
                if copyBtn and copyBtn.Parent then
                    copyBtn.Text = buttonLabel
                    copyBtn.BackgroundColor3 = accentColor
                end
            end)
        else
            AddLog("INFO", string.format("[Info Dev] %s: %s", titleText, urlText))
        end
    end))

    return card
end

CreateProfessionalLinkCard(
    PageInfo,
    "Komunitas Discord Resmi",
    "Update versi terbaru, diskusi fitur, dan laporan bug",
    DEV_LINKS.Discord,
    "SALIN DISCORD",
    Color3.fromRGB(88, 101, 242),
    3
)

CreateProfessionalLinkCard(
    PageInfo,
    "Telegram Resmi (Channel & Admin)",
    "Pengumuman rilis cepat, info pembaruan, dan kontak langsung",
    DEV_LINKS.Telegram,
    "SALIN TELEGRAM",
    Color3.fromRGB(36, 152, 214),
    4
)

CreateProfessionalLinkCard(
    PageInfo,
    "Donasi & Dukungan Developer (Linktree)",
    "Dukung developer agar semakin semangat membuat & memperbarui script",
    DEV_LINKS.Linktree,
    "SALIN LINK DONASI",
    Colors.AccentDark,
    5
)

local CopyAllDevLinksBtn = CreateElement("TextButton", {
    Size = UDim2.new(1, 0, 0, 34),
    BackgroundColor3 = Colors.BgCardHover,
    Text = "SALIN SEMUA INFORMASI & LINK DEVELOPER",
    TextColor3 = Colors.Accent,
    Font = Enum.Font.GothamBold,
    TextSize = 11,
    LayoutOrder = 6
}, PageInfo)
CreateElement("UICorner", { CornerRadius = UDim.new(0, 7) }, CopyAllDevLinksBtn)
CreateElement("UIStroke", { Color = Colors.Border, Thickness = 1 }, CopyAllDevLinksBtn)

TrackConnection(CopyAllDevLinksBtn.MouseButton1Click:Connect(function()
    local bundle = table.concat({
        string.format("=== %s (%s) — Official Developer Info ===", SCRIPT_META.HubName, GetFormattedScriptVersion()),
        "Developer : BimSakSin",
        "Discord   : " .. DEV_LINKS.Discord,
        "Telegram  : " .. DEV_LINKS.Telegram,
        "Donasi Dev: " .. DEV_LINKS.Linktree
    }, "\n")
    if type(SafeEnv.setclipboard) == "function" then
        SafeEnv.setclipboard(bundle)
        CopyAllDevLinksBtn.Text = "SEMUA LINK DEVELOPER TERSALIN ✓"
        AddLog("INFO", "[Info Dev] Seluruh tautan resmi Discord, Telegram, dan Donasi Developer berhasil disalin.")
        task.delay(2.0, function()
            if CopyAllDevLinksBtn and CopyAllDevLinksBtn.Parent then
                CopyAllDevLinksBtn.Text = "SALIN SEMUA INFORMASI & LINK DEVELOPER"
            end
        end)
    else
        AddLog("INFO", bundle)
    end
end))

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

-- ============================================================================
-- 14. GLOBAL CONSOLE API (_G.BimSakSin) & COMMAND DISPATCHER
-- ============================================================================
local GlobalApi = {
    Version = SCRIPT_META.Version,
    ToggleUI = ToggleMainPanelVisibility,
    SetFly = function(enabled, speed, mode)
        if mode then Config.FlyMode = tostring(mode) end
        if speed then Config.FlySpeed = tonumber(speed) or Config.FlySpeed end
        SetAdminFlyEnabled(enabled ~= false)
    end,
    SetWalkSpeed = function(enabled, speed)
        if speed then Config.WalkSpeedValue = tonumber(speed) or Config.WalkSpeedValue end
        SetUnlimitedWalkSpeedEnabled(enabled ~= false)
    end,
    SetESP = function(enabled)
        SetCustomEspEnabled(enabled ~= false)
    end,
    TeleportTo = function(playerQuery)
        if typeof(playerQuery) == "Instance" and playerQuery:IsA("Player") then
            return TeleportToPlayerUnlimited(playerQuery)
        end
        local q = string.lower(tostring(playerQuery or ""))
        if Players and #q > 0 then
            for _, plr in ipairs(Players:GetPlayers()) do
                if plr ~= LocalPlayer and (string.find(string.lower(plr.Name), q, 1, true) or string.find(string.lower(plr.DisplayName), q, 1, true)) then
                    FeatureRuntime.Teleport.SelectedPlayer = plr
                    return TeleportToPlayerUnlimited(plr)
                end
            end
        end
        return false
    end,
    StartMapCopy = function(mode)
        StartPipeline(mode or "FULL_4_PASS")
    end,
    SaveConfig = SaveConfig,
    LoadConfig = LoadConfig,
    SetTheme = ApplyUiTheme,
    Command = function(cmdText)
        local raw = tostring(cmdText or "")
        local parts = {}
        for word in string.gmatch(raw, "%S+") do
            table.insert(parts, word)
        end
        local cmd = string.lower(parts[1] or "")
        if cmd == "fly" then
            SetAdminFlyEnabled(true)
        elseif cmd == "unfly" then
            SetAdminFlyEnabled(false)
        elseif cmd == "speed" or cmd == "ws" then
            local val = tonumber(parts[2]) or 36
            Config.WalkSpeedValue = val
            SetUnlimitedWalkSpeedEnabled(true)
        elseif cmd == "unspeed" or cmd == "unws" then
            SetUnlimitedWalkSpeedEnabled(false)
        elseif cmd == "esp" then
            SetCustomEspEnabled(true)
        elseif cmd == "unesp" then
            SetCustomEspEnabled(false)
        elseif cmd == "tp" and parts[2] then
            _G.BimSakSin.TeleportTo(parts[2])
        elseif cmd == "copy" or cmd == "export" then
            StartPipeline("FULL_4_PASS")
        elseif cmd == "ui" or cmd == "toggle" then
            ToggleMainPanelVisibility()
        elseif cmd == "save" then
            SaveConfig()
        else
            AddLog("WARN", "[Console API] Perintah tidak dikenal: " .. raw)
        end
    end,
    Destroy = CleanupAll
}

_G.BimSakSin = GlobalApi
GEN_ENV.BimSakSin = GlobalApi

-- Initialize Hooks & Default View (Remote Copy starts in STANDBY / OFF until user clicks Start)
SwitchTab("Export")
RefreshRemoteCopyControls()
InstallSecurityAndRemoteHooks()
AddLog("INFO", string.format("%s %s siap! (18-Layer Anti-Detect + Hybrid Fly + HP ESP + _G.BimSakSin API)", SCRIPT_META.HubName, GetFormattedScriptVersion()))
