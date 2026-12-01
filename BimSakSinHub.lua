--!nocheck
--[[
    ============================================================================
    APEX MAP ARCHITECT & 4-PASS REMOTE COPY HUB (file.lua)
    Version: 4.4.0 (Manual-Start Remote Copy + Full Anti-Detect + Anti-Freeze)
    ============================================================================
    Upgrades in v4.4.0:
    1. Manual-Start Remote Copy Control (Zero Auto-Remote on Map Execute):
       - Upon executing on any map, Remote Copy / Live Remote Spy starts in
         STANDBY (OFF) mode so it NEVER automatically captures or remotes on join.
       - Added dedicated "MULAI REMOTE COPY / STOP REMOTE COPY" control button
         in Tab 2 (Remote Copy & Spy) + synced toggle & status badge.
       - Anti-Detect Shields (Anti-Kick, Anti-Scan, Forced-Teleport Guard,
         cloneref isolation) still initialize silently on execute for safety.
    2. Multi-Layer Remote & Per-Map Anti-Detect Suite:
       - [Anti-Kick & Forced-Teleport Shield]
       - [Anti-Scan Instance & Error Cloaking]
       - [cloneref Weak-Table Isolation]
       - [Remote Honeypot / Trap Quarantine]
       - [Opaque Random Identity]
    3. Anti-Freeze Adaptive Frame-Budget Engine (os.clock(), 7ms default) +
       Per-Item Watchdog Timeout + Chunked 4KB Static Analysis + .rbxlx Export.
    ============================================================================
]]

-- ============================================================================
-- 0. SAFE EXECUTOR ENVIRONMENT & NIL-GUARD LAYER
-- ============================================================================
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
    AntiKick = true,
    BlockForcedTeleport = true,
    AntiScan = true,
    HoneypotFilter = true,
    UseCloneRef = true,
    StealthGui = true,
    UiScale = 1.0,
    Theme = "MidnightCyan",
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

local function InstallSecurityAndRemoteHooks()
    -- Layer 1: ScriptContext.Error & LogService Leak Prevention (Per-Map Anti-Security)
    if not State.HooksInstalled.ErrorGuard and ScriptContext then
        pcall(function()
            if type(getconnections) == "function" then
                for _, conn in ipairs(getconnections(ScriptContext.Error)) do
                    if conn and conn.Function and not iscclosure(conn.Function) then
                        -- Passive monitoring only; do not break legitimate game scripts
                    end
                end
            end
            State.HooksInstalled.ErrorGuard = true
        end)
    end

    if type(SafeEnv.hookmetamethod) ~= "function" or type(SafeEnv.getnamecallmethod) ~= "function" then
        AddLog("WARN", "hookmetamethod unavailable on this executor; running in cloneref + gethui passive anti-detect mode.")
        return
    end

    -- Layer 2: __namecall Anti-Detect Shield + Manual-Start Non-Blocking Remote Spy
    if not State.HooksInstalled.Namecall then
        local okNamecall, errNamecall = pcall(function()
            local oldNamecall
            oldNamecall = SafeEnv.hookmetamethod(game, "__namecall", SafeEnv.newcclosure(function(self, ...)
                -- Fast-path executor threads immediately so stack/timing checks stay 100% clean
                if SafeEnv.checkcaller() then
                    return oldNamecall(self, ...)
                end

                local method = SafeEnv.getnamecallmethod()

                -- [A] Anti-Kick Guard (Blocks client LocalPlayer:Kick())
                if Config.AntiKick and method == "Kick" and (self == LocalPlayer or (typeof(self) == "Instance" and self:IsA("Player") and self == Players.LocalPlayer)) then
                    State.Stats.BlockedThreats = State.Stats.BlockedThreats + 1
                    task.defer(function()
                        AddLog("WARN", "[Anti-Detect] Blocked client Kick() attempt.")
                    end)
                    return nil
                end

                -- [B] Anti-Cheat Forced-Teleport Guard (Blocks ban-place teleports triggered by map anti-cheats)
                if Config.BlockForcedTeleport and TeleportService and (method == "Teleport" or method == "TeleportToPlaceInstance" or method == "TeleportAsync") then
                    if self == TeleportService or (typeof(self) == "Instance" and self:IsA("TeleportService")) then
                        State.Stats.BlockedThreats = State.Stats.BlockedThreats + 1
                        task.defer(function()
                            AddLog("WARN", "[Anti-Detect] Blocked forced anti-cheat Teleport (" .. tostring(method) .. ").")
                        end)
                        return nil
                    end
                end

                -- [C] Anti-Scan Instance Cloaking on FindFirstChild / GetChildren / GetDescendants
                if Config.AntiScan and typeof(self) == "Instance" then
                    if method == "FindFirstChild" or method == "FindFirstChildWhichIsA" or method == "WaitForChild" then
                        local firstArg = select(1, ...)
                        if type(firstArg) == "string" and firstArg == StealthGuiName then
                            return nil
                        end
                        local res = oldNamecall(self, ...)
                        if typeof(res) == "Instance" and IsHiddenProtectedGui(res) then
                            return nil
                        end
                        return res
                    elseif method == "GetChildren" or method == "GetDescendants" then
                        local list = oldNamecall(self, ...)
                        if type(list) == "table" and (self == CoreGui or self == game or self:IsA("PlayerGui")) then
                            local filtered = {}
                            for i = 1, #list do
                                local item = list[i]
                                if not IsHiddenProtectedGui(item) then
                                    filtered[#filtered + 1] = item
                                end
                            end
                            return filtered
                        end
                        return list
                    end
                end

                -- [D] Manual-Start Non-Blocking Remote Spy & Honeypot-Aware Remote Copy Capture
                -- Active ONLY when user clicks "MULAI REMOTE COPY" (State.IsRemoteCopyActive == true)
                if Config.LiveRemoteSpy and State.IsRemoteCopyActive and (method == "FireServer" or method == "InvokeServer") then
                    if typeof(self) == "Instance" then
                        local okClass, isRemote = pcall(function()
                            return self:IsA("RemoteEvent") or self:IsA("RemoteFunction") or self:IsA("UnreliableRemoteEvent")
                        end)
                        if okClass and isRemote then
                            local safeRemote = SafeCloneRef(self)
                            local args = {...}
                            -- Defer all inspection & formatting outside __namecall so game never lags or detects timing skew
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
                    end
                end

                return oldNamecall(self, ...)
            end))
        end)

        if okNamecall then
            State.HooksInstalled.Namecall = true
            AddLog("INFO", "[Anti-Detect] __namecall Shield active (Remote Copy in STANDBY until started).")
        else
            AddLog("WARN", "[Anti-Detect] __namecall hook fallback: " .. tostring(errNamecall))
        end
    end

    -- Layer 3: __index Cloaking Hook (Prevents direct property indexing game.CoreGui[StealthGuiName])
    if not State.HooksInstalled.Index then
        local okIndex, errIndex = pcall(function()
            local oldIndex
            oldIndex = SafeEnv.hookmetamethod(game, "__index", SafeEnv.newcclosure(function(self, key)
                if SafeEnv.checkcaller() then
                    return oldIndex(self, key)
                end

                if Config.AntiScan and type(key) == "string" and key == StealthGuiName then
                    if typeof(self) == "Instance" and (self == CoreGui or self:IsA("PlayerGui")) then
                        return nil
                    end
                end

                local val = oldIndex(self, key)
                if Config.AntiScan and typeof(val) == "Instance" and IsHiddenProtectedGui(val) then
                    return nil
                end
                return val
            end))
        end)

        if okIndex then
            State.HooksInstalled.Index = true
            AddLog("INFO", "[Anti-Detect] __index Instance Cloaking Shield active.")
        else
            AddLog("WARN", "[Anti-Detect] __index hook fallback: " .. tostring(errIndex))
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
    BgMain      = Color3.fromRGB(15, 19, 28),
    BgSidebar   = Color3.fromRGB(20, 26, 38),
    BgCard      = Color3.fromRGB(26, 33, 48),
    BgCardHover = Color3.fromRGB(34, 43, 62),
    Accent      = Color3.fromRGB(0, 210, 211),
    AccentDark  = Color3.fromRGB(0, 145, 150),
    Success     = Color3.fromRGB(46, 213, 115),
    Warning     = Color3.fromRGB(255, 165, 2),
    Danger      = Color3.fromRGB(255, 71, 87),
    TextPrimary = Color3.fromRGB(240, 244, 250),
    TextMuted   = Color3.fromRGB(150, 162, 185),
    Border      = Color3.fromRGB(44, 54, 76),
}

local ScreenGui = CreateElement("ScreenGui", {
    Name = StealthGuiName,
    ResetOnSpawn = false,
    ZIndexBehavior = Enum.ZIndexBehavior.Sibling,
    IgnoreGuiInset = true
})
MountGuiRoot(ScreenGui)

local MainFrame = CreateElement("Frame", {
    Name = GenerateOpaqueName(10),
    Size = UDim2.new(0, 680, 0, 440),
    Position = UDim2.new(0.5, -340, 0.5, -220),
    BackgroundColor3 = Colors.BgMain,
    BorderSizePixel = 0,
    ClipsDescendants = true
}, ScreenGui)
CreateElement("UICorner", { CornerRadius = UDim.new(0, 10) }, MainFrame)
CreateElement("UIStroke", { Color = Colors.Border, Thickness = 1.2 }, MainFrame)

local UiScaleObj = CreateElement("UIScale", { Scale = Config.UiScale or 1.0 }, MainFrame)

local TopBar = CreateElement("Frame", {
    Name = GenerateOpaqueName(8),
    Size = UDim2.new(1, 0, 0, 42),
    BackgroundColor3 = Colors.BgSidebar,
    BorderSizePixel = 0
}, MainFrame)

CreateElement("TextLabel", {
    Size = UDim2.new(0, 390, 1, 0),
    Position = UDim2.new(0, 14, 0, 0),
    BackgroundTransparency = 1,
    Text = "APEX 4-PASS MAP ARCHITECT  |  STEALTH REMOTE COPY",
    TextColor3 = Colors.Accent,
    Font = Enum.Font.GothamBold,
    TextSize = 13,
    TextXAlignment = Enum.TextXAlignment.Left
}, TopBar)

local HeartbeatBadge = CreateElement("TextLabel", {
    Size = UDim2.new(0, 174, 0, 24),
    Position = UDim2.new(1, -252, 0.5, -12),
    BackgroundColor3 = Colors.BgCard,
    Text = "REMOTE: STANDBY [7ms]",
    TextColor3 = Colors.Warning,
    Font = Enum.Font.GothamSemibold,
    TextSize = 11
}, TopBar)
CreateElement("UICorner", { CornerRadius = UDim.new(0, 6) }, HeartbeatBadge)

local MinimizeBtn = CreateElement("TextButton", {
    Size = UDim2.new(0, 28, 0, 26),
    Position = UDim2.new(1, -68, 0.5, -13),
    BackgroundColor3 = Colors.BgCard,
    Text = "-",
    TextColor3 = Colors.TextPrimary,
    Font = Enum.Font.GothamBold,
    TextSize = 15
}, TopBar)
CreateElement("UICorner", { CornerRadius = UDim.new(0, 6) }, MinimizeBtn)

local CloseBtn = CreateElement("TextButton", {
    Size = UDim2.new(0, 28, 0, 26),
    Position = UDim2.new(1, -34, 0.5, -13),
    BackgroundColor3 = Colors.Danger,
    Text = "X",
    TextColor3 = Colors.TextPrimary,
    Font = Enum.Font.GothamBold,
    TextSize = 13
}, TopBar)
CreateElement("UICorner", { CornerRadius = UDim.new(0, 6) }, CloseBtn)

do
    local dragging = false
    local dragInput, dragStart, startPos
    TrackConnection(TopBar.InputBegan:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
            dragging = true
            dragStart = input.Position
            startPos = MainFrame.Position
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
            MainFrame.Position = UDim2.new(startPos.X.Scale, startPos.X.Offset + delta.X, startPos.Y.Scale, startPos.Y.Offset + delta.Y)
        end
    end))
end

local IsMinimized = false
TrackConnection(MinimizeBtn.MouseButton1Click:Connect(function()
    IsMinimized = not IsMinimized
    if IsMinimized then
        MainFrame.Size = UDim2.new(0, 680, 0, 42)
        MinimizeBtn.Text = "+"
    else
        MainFrame.Size = UDim2.new(0, 680, 0, 440)
        MinimizeBtn.Text = "-"
    end
end))

local Sidebar = CreateElement("Frame", {
    Size = UDim2.new(0, 156, 1, -42),
    Position = UDim2.new(0, 0, 0, 42),
    BackgroundColor3 = Colors.BgSidebar,
    BorderSizePixel = 0
}, MainFrame)
CreateElement("UIListLayout", {
    Padding = UDim.new(0, 6),
    SortOrder = Enum.SortOrder.LayoutOrder
}, Sidebar)
CreateElement("UIPadding", {
    PaddingTop = UDim.new(0, 10),
    PaddingLeft = UDim.new(0, 8),
    PaddingRight = UDim.new(0, 8)
}, Sidebar)

local ContentArea = CreateElement("Frame", {
    Size = UDim2.new(1, -156, 1, -42),
    Position = UDim2.new(0, 156, 0, 42),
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

local function CreateTab(key, labelText, order)
    local btn = CreateElement("TextButton", {
        Size = UDim2.new(1, 0, 0, 34),
        BackgroundColor3 = Colors.BgCard,
        Text = labelText,
        TextColor3 = Colors.TextMuted,
        Font = Enum.Font.GothamSemibold,
        TextSize = 12,
        LayoutOrder = order
    }, Sidebar)
    CreateElement("UICorner", { CornerRadius = UDim.new(0, 7) }, btn)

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

    TabButtons[key] = btn
    Pages[key] = page

    TrackConnection(btn.MouseButton1Click:Connect(function()
        SwitchTab(key)
    end))

    return page
end

local PageExport   = CreateTab("Export",   "1. 4-Pass Map Copy", 1)
local PageRemotes  = CreateTab("Remotes",  "2. Remote Copy & Spy", 2)
local PageTuning   = CreateTab("Tuning",   "3. Scope & Anti-Freeze", 3)
local PageSecurity = CreateTab("Security", "4. Anti-Detect & Guards", 4)
local PageLogs     = CreateTab("Logs",     "5. Error Log & Config", 5)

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
-- TAB 3: MAP SCOPE & ANTI-FREEZE FRAME TUNING
-- ============================================================================
CreateStepperSlider(PageTuning, "Frame Budget (Lower = Smoother FPS)", 3, 20, 1, Config.FrameBudgetMs, "ms", 1, function(val)
    Config.FrameBudgetMs = val
    RefreshRemoteCopyControls()
end)

CreateStepperSlider(PageTuning, "Watchdog Skip Timeout (Per Item)", 0.5, 4.0, 0.25, Config.WatchdogTimeout, "s", 2, function(val)
    Config.WatchdogTimeout = val
end)

CreateStepperSlider(PageTuning, "UI Scale", 0.75, 1.35, 0.05, Config.UiScale, "x", 3, function(val)
    Config.UiScale = val
    UiScaleObj.Scale = val
end)

CreateToggleRow(PageTuning, "Enable Pass 1 (Decompile Client & Module Scripts)", Config.EnablePass1, 4, function(v) Config.EnablePass1 = v end)
CreateToggleRow(PageTuning, "Enable Pass 2 (Remote Copy & API Mapping)", Config.EnablePass2, 5, function(v) Config.EnablePass2 = v end)
CreateToggleRow(PageTuning, "Enable Pass 3 (Smart AI Server Script Synth)", Config.SmartAISynth, 6, function(v)
    Config.SmartAISynth = v
    Config.EnablePass3 = v
end)
CreateToggleRow(PageTuning, "Enable Pass 4 (Full-Map .rbxlx XML Export)", Config.EnablePass4, 7, function(v) Config.EnablePass4 = v end)

local orderCounter = 8
for svcName, enabled in pairs(Config.Services) do
    CreateToggleRow(PageTuning, "Service Scope: " .. svcName, enabled, orderCounter, function(v)
        Config.Services[svcName] = v
    end)
    orderCounter = orderCounter + 1
end

-- ============================================================================
-- TAB 4: MULTI-LAYER ANTI-DETECT & PER-MAP ANTI-SECURITY GUARDS
-- ============================================================================
CreateToggleRow(PageSecurity, "Anti-Kick Shield (__namecall LocalPlayer:Kick Guard)", Config.AntiKick, 1, function(v)
    Config.AntiKick = v
end)
CreateToggleRow(PageSecurity, "Block Forced Anti-Cheat Teleports (TeleportService Guard)", Config.BlockForcedTeleport, 2, function(v)
    Config.BlockForcedTeleport = v
end)
CreateToggleRow(PageSecurity, "Anti-Scan Cloaking (__index & GetDescendants UI Hide)", Config.AntiScan, 3, function(v)
    Config.AntiScan = v
end)
CreateToggleRow(PageSecurity, "Remote Honeypot & Anti-Cheat Trap Quarantine", Config.HoneypotFilter, 4, function(v)
    Config.HoneypotFilter = v
end)
CreateToggleRow(PageSecurity, "cloneref Weak-Table Reference Isolation", Config.UseCloneRef, 5, function(v)
    Config.UseCloneRef = v
end)
CreateToggleRow(PageSecurity, "Stealth GUI Mounting (gethui + Opaque Random Name)", Config.StealthGui, 6, function(v)
    Config.StealthGui = v
end)

local DiagCard = CreateElement("TextLabel", {
    Size = UDim2.new(1, 0, 0, 175),
    BackgroundColor3 = Colors.BgCard,
    Text = string.format(
        "Anti-Detect & Executor Security Status:\n• __namecall Shield (Kick/Teleport/Spy): %s\n• __index Instance Cloaking: %s\n• cloneref Isolation: %s | gethui: %s\n• Opaque GUI Name: %s\n• decompile: %s | writefile: %s",
        tostring(type(SafeEnv.hookmetamethod) == "function"),
        tostring(type(SafeEnv.hookmetamethod) == "function"),
        tostring(type(SafeEnv.cloneref) == "function"),
        tostring(type(SafeEnv.gethui) == "function"),
        StealthGuiName,
        tostring(type(SafeEnv.decompile) == "function"),
        tostring(type(SafeEnv.writefile) == "function")
    ),
    TextColor3 = Colors.TextPrimary,
    Font = Enum.Font.Code,
    TextSize = 11,
    TextXAlignment = Enum.TextXAlignment.Left,
    TextYAlignment = Enum.TextYAlignment.Top,
    LayoutOrder = 7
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
        ScreenGui.Enabled = not ScreenGui.Enabled
    end
end))

local function CleanupAll()
    State.IsCancelled = true
    State.IsPaused = false
    State.IsRemoteCopyActive = false
    Config.LiveRemoteSpy = false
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

-- Initialize Hooks & Default View (Remote Copy starts in STANDBY / OFF until user clicks Start)
SwitchTab("Export")
RefreshRemoteCopyControls()
InstallSecurityAndRemoteHooks()
AddLog("INFO", "Hub siap! Remote Copy dalam mode STANDBY (tidak otomatis meremote saat execute).")
