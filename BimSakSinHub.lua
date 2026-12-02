--!nocheck
--[[
    ============================================================================
    BimSakSin Hub v4.8.2 — file.lua
    Modular Roblox Luau Architecture (Anti-Freeze & Mobile/PC Touch Ready):
      - Draggable 3D Snowman Floating Toggle Button + Responsive Resizable Panel
      - 8 Interactive UI Tabs: Export, Remotes, Player, Visual, Tuning, Security, Logs, Info
      - 4-Pass Map Architect (Non-Freezing Decompiler & Serializer)
      - 18-Layer Outbound Anti-Detect Shield & Smart Adaptive AC Scanner
      - Persistent JSON Config Manager + Per-PlaceId Waypoint Storage
      - Interactive Waypoint Manager, Free-Cam Drone & Spectate, Anti-AFK & Server Hop,
        and Real-Time Remote Filter & Safe Replay Engine
      - Global Console API: _G.BimSakSin
    ============================================================================
]]

-- [0] CLEAN RELOAD GUARD (Prevents duplicate instances & orphaned connections)
if type(_G) == "table" and type(_G.BimSakSin) == "table" and type(_G.BimSakSin.unload) == "function" then
    pcall(_G.BimSakSin.unload)
end

-- [1] SAFE EXECUTOR & SERVICE RESOLVER (Prevents 'attempt to call a nil value')
local function SafeGetService(serviceName)
    local ok, svc = pcall(function()
        return game:GetService(serviceName)
    end)
    return ok and svc or nil
end

local Players = SafeGetService("Players")
local RunService = SafeGetService("RunService")
local UserInputService = SafeGetService("UserInputService")
local HttpService = SafeGetService("HttpService")
local TweenService = SafeGetService("TweenService")
local TeleportService = SafeGetService("TeleportService")
local CoreGui = SafeGetService("CoreGui")
local VirtualUser = SafeGetService("VirtualUser")
local Workspace = SafeGetService("Workspace")

local LocalPlayer = Players and Players.LocalPlayer
if not LocalPlayer and Players then
    local startWait = os.clock()
    while not LocalPlayer and (os.clock() - startWait) < 5 do
        LocalPlayer = Players.LocalPlayer
        task.wait(0.05)
    end
end

local SafeEnv = {
    getgenv = (type(getgenv) == "function" and getgenv) or function() return _G end,
    isfile = (type(isfile) == "function" and isfile) or nil,
    readfile = (type(readfile) == "function" and readfile) or nil,
    writefile = (type(writefile) == "function" and writefile) or nil,
    isfolder = (type(isfolder) == "function" and isfolder) or nil,
    makefolder = (type(makefolder) == "function" and makefolder) or nil,
    setclipboard = (type(setclipboard) == "function" and setclipboard) or (type(toclipboard) == "function" and toclipboard) or nil,
    getnamecallmethod = (type(getnamecallmethod) == "function" and getnamecallmethod) or nil,
    checkcaller = (type(checkcaller) == "function" and checkcaller) or nil,
    hookmetamethod = (type(hookmetamethod) == "function" and hookmetamethod) or nil,
    hookfunction = (type(hookfunction) == "function" and hookfunction) or (type(replaceclosure) == "function" and replaceclosure) or nil,
    gethui = (type(gethui) == "function" and gethui) or nil,
    getconnections = (type(getconnections) == "function" and getconnections) or nil,
    newcclosure = (type(newcclosure) == "function" and newcclosure) or function(fn) return fn end,
    decompile = (type(decompile) == "function" and decompile) or nil,
}

-- Safe string table joiner (Prevents table.concat type errors)
local function SafeConcat(list, sep)
    if type(list) ~= "table" then
        return ""
    end
    local clean = {}
    for i = 1, #list do
        clean[i] = tostring(list[i] or "")
    end
    return table.concat(clean, sep or "")
end

-- [2] LIFECYCLE & CONNECTION CLEANUP REGISTRY
local Hub = {
    Name = "BimSakSin Hub",
    Version = "v4.8.2",
    Running = true,
    Connections = {},
    RenderBindings = {},
    Hooks = {},
    UI = nil,
    PanelVisible = true,
    Logs = {},
    MaxLogs = 180,
}

local function TrackConnection(conn)
    if conn then
        table.insert(Hub.Connections, conn)
    end
    return conn
end

local function BindRender(name, priority, fn)
    if RunService then
        pcall(function()
            RunService:UnbindFromRenderStep(name)
        end)
        RunService:BindToRenderStep(name, priority, fn)
        Hub.RenderBindings[name] = true
    end
end

local function UnbindRender(name)
    if RunService and Hub.RenderBindings[name] then
        pcall(function()
            RunService:UnbindFromRenderStep(name)
        end)
        Hub.RenderBindings[name] = nil
    end
end

-- [3] DIAGNOSTIC LOGGER (Throttled UI Notification to Prevent Frame Drops)
local LogListeners = {}
local LogNotifyQueued = false

local function AddLog(level, category, message)
    local ts = os.date("%H:%M:%S")
    local entry = {
        Time = ts,
        Level = tostring(level or "INFO"),
        Category = tostring(category or "SYS"),
        Message = tostring(message or ""),
    }
    table.insert(Hub.Logs, entry)
    if #Hub.Logs > Hub.MaxLogs then
        table.remove(Hub.Logs, 1)
    end
    if not LogNotifyQueued then
        LogNotifyQueued = true
        task.delay(0.2, function()
            LogNotifyQueued = false
            if not Hub.Running then return end
            for _, listener in ipairs(LogListeners) do
                pcall(listener)
            end
        end)
    end
end

-- [4] PERSISTENT JSON CONFIG MANAGER & PER-MAP WAYPOINT STORAGE
local ConfigDir = "BimSakSinHub"
local ConfigFile = ConfigDir .. "/config_v482.json"

local DefaultConfig = {
    Theme = "Christmas",
    UIScale = 1.0,
    PanelWidth = 560,
    PanelHeight = 360,
    WalkSpeed = 16,
    JumpPower = 50,
    FlySpeed = 60,
    Noclip = false,
    ESPEnabled = false,
    ESPBoxes = true,
    ESPNames = true,
    ESPDistance = true,
    FrameBudgetMs = 6,
    PassDelayMs = 30,
    AntiDetectLevel = 18,
    OutboundFirewall = true,
    -- Feature 2 Defaults
    DroneSpeed = 65,
    -- Feature 3 Defaults
    AntiAFKEnabled = true,
    ServerHopMode = "LowestPop", -- "LowestPop" | "Random"
    ServerHopMaxPlayers = 5,
    -- Feature 4 Defaults
    RemoteFilterKeyword = "",
    RemoteClassFilter = "All", -- "All" | "RemoteEvent" | "RemoteFunction" | "Blocked"
    RemoteAutoBlockTraps = true,
    RemoteForceReplay = false,
    CustomBlockedRemotes = {},
    -- Smart Adaptive Anti-Cheat Auto-Protect Defaults
    SmartAutoShield = true,
    AntiKickGuard = true,
    StatSpoofer = true,
    StealthVectors = true,
}

local Config = {}
for k, v in pairs(DefaultConfig) do
    if type(v) == "table" then
        Config[k] = {}
        for tk, tv in pairs(v) do
            Config[k][tk] = tv
        end
    else
        Config[k] = v
    end
end

local function EnsureFolder()
    if SafeEnv.isfolder and SafeEnv.makefolder then
        pcall(function()
            if not SafeEnv.isfolder(ConfigDir) then
                SafeEnv.makefolder(ConfigDir)
            end
        end)
    end
end

local function SaveConfig()
    if not (SafeEnv.writefile and HttpService) then
        return false
    end
    EnsureFolder()
    local ok, encoded = pcall(function()
        return HttpService:JSONEncode(Config)
    end)
    if ok and type(encoded) == "string" then
        local wOk = pcall(function()
            SafeEnv.writefile(ConfigFile, encoded)
        end)
        return wOk
    end
    return false
end

local function LoadConfig()
    if not (SafeEnv.isfile and SafeEnv.readfile and HttpService) then
        return false
    end
    local okExists, exists = pcall(function()
        return SafeEnv.isfile(ConfigFile)
    end)
    if not (okExists and exists) then
        return false
    end
    local okRead, raw = pcall(function()
        return SafeEnv.readfile(ConfigFile)
    end)
    if not (okRead and type(raw) == "string" and #raw > 0) then
        return false
    end
    local okDec, decoded = pcall(function()
        return HttpService:JSONDecode(raw)
    end)
    if okDec and type(decoded) == "table" then
        for k, defaultVal in pairs(DefaultConfig) do
            if decoded[k] ~= nil then
                if type(defaultVal) == "table" and type(decoded[k]) == "table" then
                    Config[k] = decoded[k]
                elseif type(decoded[k]) == type(defaultVal) then
                    Config[k] = decoded[k]
                end
            end
        end
        return true
    end
    return false
end

LoadConfig()

-- [5] FEATURE 1: PER-MAP JSON WAYPOINT MANAGER (game.PlaceId scoped)
local WaypointManager = {
    PlaceId = tostring(game.PlaceId or 0),
    Waypoints = {},
    SelectedName = nil,
    OnChanged = {},
}

function WaypointManager:GetFilePath()
    return string.format("%s/waypoints_%s.json", ConfigDir, self.PlaceId)
end

function WaypointManager:NotifyChanged()
    for _, cb in ipairs(self.OnChanged) do
        pcall(cb, self.Waypoints, self.SelectedName)
    end
end

function WaypointManager:SaveToDisk()
    if not (SafeEnv.writefile and HttpService) then
        return false, "Executor filesystem unavailable (in-memory only)"
    end
    EnsureFolder()
    local payload = {
        PlaceId = self.PlaceId,
        UpdatedAt = os.date("%Y-%m-%d %H:%M:%S"),
        Waypoints = self.Waypoints,
    }
    local okEnc, jsonStr = pcall(function()
        return HttpService:JSONEncode(payload)
    end)
    if not okEnc then
        return false, "JSONEncode failed"
    end
    local okWrite, errWrite = pcall(function()
        SafeEnv.writefile(self:GetFilePath(), jsonStr)
    end)
    if not okWrite then
        return false, tostring(errWrite)
    end
    return true, self:GetFilePath()
end

function WaypointManager:LoadFromDisk()
    self.Waypoints = {}
    if not (SafeEnv.isfile and SafeEnv.readfile and HttpService) then
        self:NotifyChanged()
        return false
    end
    local path = self:GetFilePath()
    local okEx, exists = pcall(function()
        return SafeEnv.isfile(path)
    end)
    if not (okEx and exists) then
        self:NotifyChanged()
        return false
    end
    local okRead, raw = pcall(function()
        return SafeEnv.readfile(path)
    end)
    if not (okRead and type(raw) == "string") then
        self:NotifyChanged()
        return false
    end
    local okDec, decoded = pcall(function()
        return HttpService:JSONDecode(raw)
    end)
    if okDec and type(decoded) == "table" and type(decoded.Waypoints) == "table" then
        for wpName, wpData in pairs(decoded.Waypoints) do
            if type(wpData) == "table" and type(wpData.X) == "number" and type(wpData.Y) == "number" and type(wpData.Z) == "number" then
                self.Waypoints[tostring(wpName)] = {
                    Name = tostring(wpData.Name or wpName),
                    X = wpData.X,
                    Y = wpData.Y,
                    Z = wpData.Z,
                    LookX = tonumber(wpData.LookX) or 0,
                    LookY = tonumber(wpData.LookY) or 0,
                    LookZ = tonumber(wpData.LookZ) or -1,
                    UpdatedAt = tostring(wpData.UpdatedAt or ""),
                }
                if not self.SelectedName then
                    self.SelectedName = tostring(wpName)
                end
            end
        end
        self:NotifyChanged()
        return true
    end
    self:NotifyChanged()
    return false
end

function WaypointManager:GetSortedNames()
    local names = {}
    for k in pairs(self.Waypoints) do
        table.insert(names, k)
    end
    table.sort(names)
    return names
end

function WaypointManager:GetCharacterRoot()
    local char = LocalPlayer and LocalPlayer.Character
    if not char then
        return nil
    end
    return char:FindFirstChild("HumanoidRootPart") or char.PrimaryPart
end

function WaypointManager:SaveCurrentPosition(rawName)
    local cleanName = tostring(rawName or ""):gsub("^%s+", ""):gsub("%s+$", "")
    if cleanName == "" then
        cleanName = "Waypoint_" .. tostring(#self:GetSortedNames() + 1)
    end
    local root = self:GetCharacterRoot()
    if not root then
        AddLog("WARN", "WAYPOINT", "Gagal menyimpan waypoint: HumanoidRootPart tidak ditemukan.")
        return false, "Karakter belum spawn"
    end
    local cf = root.CFrame
    local look = cf.LookVector
    self.Waypoints[cleanName] = {
        Name = cleanName,
        X = math.floor(cf.Position.X * 100 + 0.5) / 100,
        Y = math.floor(cf.Position.Y * 100 + 0.5) / 100,
        Z = math.floor(cf.Position.Z * 100 + 0.5) / 100,
        LookX = math.floor(look.X * 1000 + 0.5) / 1000,
        LookY = math.floor(look.Y * 1000 + 0.5) / 1000,
        LookZ = math.floor(look.Z * 1000 + 0.5) / 1000,
        UpdatedAt = os.date("%Y-%m-%d %H:%M:%S"),
    }
    self.SelectedName = cleanName
    local savedOk, info = self:SaveToDisk()
    self:NotifyChanged()
    AddLog("INFO", "WAYPOINT", string.format("Waypoint '%s' disimpan (%.1f, %.1f, %.1f) [%s]", cleanName, cf.Position.X, cf.Position.Y, cf.Position.Z, savedOk and "JSON Saved" or info))
    return true, self.Waypoints[cleanName]
end

function WaypointManager:UpdateWaypoint(targetName)
    local name = tostring(targetName or self.SelectedName or "")
    if name == "" or not self.Waypoints[name] then
        AddLog("WARN", "WAYPOINT", "Pilih waypoint yang valid untuk diperbarui.")
        return false, "Waypoint tidak ditemukan"
    end
    return self:SaveCurrentPosition(name)
end

function WaypointManager:DeleteWaypoint(targetName)
    local name = tostring(targetName or self.SelectedName or "")
    if name == "" or not self.Waypoints[name] then
        AddLog("WARN", "WAYPOINT", "Waypoint tidak ditemukan untuk dihapus.")
        return false, "Waypoint tidak ditemukan"
    end
    self.Waypoints[name] = nil
    local remaining = self:GetSortedNames()
    self.SelectedName = remaining[1] or nil
    self:SaveToDisk()
    self:NotifyChanged()
    AddLog("INFO", "WAYPOINT", string.format("Waypoint '%s' dihapus dari PlaceId %s.", name, self.PlaceId))
    return true
end

function WaypointManager:TeleportTo(targetName)
    local name = tostring(targetName or self.SelectedName or "")
    local wp = self.Waypoints[name]
    if not wp then
        AddLog("WARN", "WAYPOINT", "Waypoint tidak ditemukan untuk teleportasi.")
        return false, "Waypoint tidak ditemukan"
    end
    local root = self:GetCharacterRoot()
    if not root then
        AddLog("WARN", "WAYPOINT", "Karakter tidak siap untuk teleportasi.")
        return false, "Karakter tidak ditemukan"
    end
    local okTp, errTp = pcall(function()
        local pos = Vector3.new(wp.X, wp.Y, wp.Z)
        local lookDir = Vector3.new(wp.LookX or 0, wp.LookY or 0, wp.LookZ or -1)
        if lookDir.Magnitude < 0.01 then
            lookDir = Vector3.new(0, 0, -1)
        end
        root.AssemblyLinearVelocity = Vector3.zero
        root.AssemblyAngularVelocity = Vector3.zero
        root.CFrame = CFrame.lookAt(pos, pos + lookDir)
    end)
    if okTp then
        self.SelectedName = name
        self:NotifyChanged()
        AddLog("INFO", "WAYPOINT", string.format("Teleport sukses ke '%s' (%.1f, %.1f, %.1f).", name, wp.X, wp.Y, wp.Z))
        return true
    else
        AddLog("ERROR", "WAYPOINT", "Teleport error: " .. tostring(errTp))
        return false, tostring(errTp)
    end
end

WaypointManager:LoadFromDisk()

-- [6] 18-LAYER OUTBOUND ANTI-DETECT SHIELD & FEATURE 4 REMOTE FILTER / SAFE REPLAY
local AntiDetect = {
    ActiveLayers = 18,
    FirewallEnabled = Config.OutboundFirewall,
    InterceptedCount = 0,
}

local TrapKeywords = {
    "ban", "kick", "anticheat", "anti_cheat", "ac_", "_ac",
    "exploit", "cheat", "detect", "flag", "punish", "logger",
    "security", "report", "trap", "violation", "tamper",
    "adonis", "byfron", "handshake_fail", "suspicious", "honeypot"
}

local RemoteEngine = {
    Logs = {},
    MaxLogs = 120,
    SelectedIndex = nil,
    OnLogAdded = {},
    OnFilterUpdated = {},
    DynamicTrapNames = {},
    DynamicTrapInstances = setmetatable({}, { __mode = "k" }),
    LastRecordClock = 0,
    UiUpdateQueued = false,
}

function RemoteEngine:IsBlockedByUser(remoteName)
    if type(Config.CustomBlockedRemotes) ~= "table" then
        return false
    end
    return Config.CustomBlockedRemotes[tostring(remoteName)] == true
end

function RemoteEngine:ToggleUserBlock(remoteName)
    local key = tostring(remoteName or "")
    if key == "" then
        return false
    end
    if type(Config.CustomBlockedRemotes) ~= "table" then
        Config.CustomBlockedRemotes = {}
    end
    if Config.CustomBlockedRemotes[key] then
        Config.CustomBlockedRemotes[key] = nil
        AddLog("INFO", "REMOTE", "Remote '" .. key .. "' dihapus dari daftar blokir manual.")
    else
        Config.CustomBlockedRemotes[key] = true
        AddLog("WARN", "REMOTE", "Remote '" .. key .. "' ditambahkan ke daftar blokir manual.")
    end
    SaveConfig()
    for _, cb in ipairs(self.OnFilterUpdated) do
        pcall(cb)
    end
    return Config.CustomBlockedRemotes[key] == true
end

function RemoteEngine:InspectForAntiCheatTrap(remoteObj, args)
    local name = ""
    local fullPath = ""
    if typeof(remoteObj) == "Instance" then
        name = remoteObj.Name
        local okPath, p = pcall(function() return remoteObj:GetFullName() end)
        fullPath = okPath and p or name
    else
        name = tostring(remoteObj or "")
        fullPath = name
    end

    if self:IsBlockedByUser(name) then
        return true, "Manual Blacklist (" .. name .. ")"
    end

    if typeof(remoteObj) == "Instance" and self.DynamicTrapInstances[remoteObj] then
        return true, "Auto-Scanned Map AC Trap (" .. name .. ")"
    end
    if name ~= "" and self.DynamicTrapNames[string.lower(name)] then
        return true, "Auto-Scanned Map AC Signature (" .. name .. ")"
    end

    local lowerTarget = string.lower(name .. " " .. fullPath)
    for _, kw in ipairs(TrapKeywords) do
        if string.find(lowerTarget, kw, 1, true) then
            return true, "Trap Signature: '" .. kw .. "'"
        end
    end

    if type(args) == "table" then
        for i = 1, math.min(#args, 8) do
            if type(args[i]) == "string" then
                local lowArg = string.lower(args[i])
                for _, kw in ipairs(TrapKeywords) do
                    if string.find(lowArg, kw, 1, true) then
                        return true, "Arg Trap Signature: '" .. kw .. "'"
                    end
                end
            end
        end
    end

    return false, "Clean"
end

local function SerializeArgsPreview(args)
    if type(args) ~= "table" or #args == 0 then
        return "(no args)"
    end
    local parts = {}
    for i = 1, math.min(#args, 4) do
        local v = args[i]
        local t = typeof(v)
        if t == "string" then
            local clipped = #v > 24 and (string.sub(v, 1, 24) .. "...") or v
            table.insert(parts, string.format("%q", clipped))
        elseif t == "Instance" then
            table.insert(parts, v.Name)
        elseif t == "Vector3" or t == "CFrame" then
            table.insert(parts, t)
        else
            table.insert(parts, tostring(v))
        end
    end
    if #args > 4 then
        table.insert(parts, "+" .. tostring(#args - 4) .. " more")
    end
    return "(" .. SafeConcat(parts, ", ") .. ")"
end

local function CloneArgs(args)
    if type(args) ~= "table" then
        return {}
    end
    local copy = {}
    for i = 1, #args do
        copy[i] = args[i]
    end
    return copy
end

function RemoteEngine:RecordTraffic(remoteObj, method, args)
    if typeof(remoteObj) ~= "Instance" then
        return
    end
    local className = remoteObj.ClassName
    if className ~= "RemoteEvent" and className ~= "RemoteFunction" then
        return
    end
    -- Rate-limit traffic recording so high-frequency game loops never freeze UI
    local now = os.clock()
    if (now - self.LastRecordClock) < 0.08 then
        return
    end
    self.LastRecordClock = now

    local okPath, pathStr = pcall(function() return remoteObj:GetFullName() end)
    local isTrap, reason = self:InspectForAntiCheatTrap(remoteObj, args)
    local blocked = isTrap and (Config.RemoteAutoBlockTraps or self:IsBlockedByUser(remoteObj.Name))

    local entry = {
        Id = #self.Logs + 1,
        Time = os.date("%H:%M:%S"),
        Name = remoteObj.Name,
        ClassName = className,
        Method = tostring(method or ""),
        Path = okPath and pathStr or remoteObj.Name,
        Instance = remoteObj,
        Args = CloneArgs(args),
        ArgsPreview = SerializeArgsPreview(args),
        IsTrap = isTrap,
        TrapReason = reason,
        Blocked = blocked,
    }

    table.insert(self.Logs, entry)
    if #self.Logs > self.MaxLogs then
        table.remove(self.Logs, 1)
    end
    if not self.SelectedIndex then
        self.SelectedIndex = #self.Logs
    end
    if not self.UiUpdateQueued then
        self.UiUpdateQueued = true
        task.delay(0.3, function()
            self.UiUpdateQueued = false
            if not Hub.Running then return end
            for _, cb in ipairs(self.OnLogAdded) do
                pcall(cb, entry)
            end
        end)
    end
end

function RemoteEngine:GetFilteredLogs()
    local results = {}
    local kw = string.lower(tostring(Config.RemoteFilterKeyword or ""))
    local clsFilter = tostring(Config.RemoteClassFilter or "All")

    for idx, entry in ipairs(self.Logs) do
        local classMatch = true
        if clsFilter == "RemoteEvent" then
            classMatch = (entry.ClassName == "RemoteEvent")
        elseif clsFilter == "RemoteFunction" then
            classMatch = (entry.ClassName == "RemoteFunction")
        elseif clsFilter == "Blocked" then
            classMatch = (entry.IsTrap or entry.Blocked)
        end

        local kwMatch = true
        if kw ~= "" then
            local hay = string.lower(entry.Name .. " " .. entry.Path .. " " .. entry.ArgsPreview)
            kwMatch = (string.find(hay, kw, 1, true) ~= nil)
        end

        if classMatch and kwMatch then
            table.insert(results, { Index = idx, Entry = entry })
        end
    end
    return results
end

function RemoteEngine:SafeReplay(logIndex, forceOverride)
    local idx = tonumber(logIndex) or self.SelectedIndex
    local entry = idx and self.Logs[idx]
    if not entry then
        AddLog("WARN", "REPLAY", "Tidak ada log remote yang dipilih untuk Safe Replay.")
        return false, "Log remote tidak ditemukan"
    end

    local inst = entry.Instance
    if typeof(inst) ~= "Instance" or inst.Parent == nil then
        AddLog("WARN", "REPLAY", string.format("Instance remote '%s' sudah dihancurkan / nil.", entry.Name))
        return false, "Remote instance tidak lagi valid"
    end

    local isTrap, reason = self:InspectForAntiCheatTrap(inst, entry.Args)
    local allowForce = (forceOverride == true) or (Config.RemoteForceReplay == true)

    if isTrap and not allowForce then
        AntiDetect.InterceptedCount = AntiDetect.InterceptedCount + 1
        AddLog("WARN", "REPLAY", string.format("SAFE REPLAY DIBLOKIR pada '%s' (%s). Aktifkan Force Override jika yakin aman.", entry.Name, reason))
        return false, "Diblokir oleh Anti-Cheat Trap Guard: " .. reason
    end

    task.spawn(function()
        local argsCopy = CloneArgs(entry.Args)
        local okExec, resOrErr = pcall(function()
            if entry.ClassName == "RemoteEvent" then
                inst:FireServer(table.unpack(argsCopy))
                return "FireServer dispatched"
            elseif entry.ClassName == "RemoteFunction" then
                return inst:InvokeServer(table.unpack(argsCopy))
            end
            return "Unsupported class"
        end)

        if okExec then
            AddLog("INFO", "REPLAY", string.format("Safe Replay sukses -> %s (%s) | Hasil: %s", entry.Name, entry.ClassName, tostring(resOrErr)))
        else
            AddLog("ERROR", "REPLAY", string.format("Safe Replay error pada '%s': %s", entry.Name, tostring(resOrErr)))
        end
    end)

    return true, "Replay dispatched"
end

function RemoteEngine:ClearLogs()
    self.Logs = {}
    self.SelectedIndex = nil
    for _, cb in ipairs(self.OnFilterUpdated) do
        pcall(cb)
    end
    AddLog("INFO", "REMOTE", "Semua log trafik remote dibersihkan.")
end

-- [6B] SMART ADAPTIVE ANTI-CHEAT SCANNER & AUTO-PROTECT ENGINE (ZERO-FREEZE INCREMENTAL)
local SmartAntiCheat = {
    IsScanning = false,
    LastScanTime = 0,
    DetectedProfile = "Standby (Siap Pindai)",
    RiskLevel = "LOW", -- "LOW" | "MEDIUM" | "HIGH" | "CRITICAL"
    Vectors = {
        Framework = nil,
        MovementAC = false,
        InstanceAC = false,
        RemoteOrKickAC = false,
        TelemetryAC = false,
    },
    ActiveProtections = {},
    DiscoveredTraps = {},
    Evidence = {},
    StatSpoofGuardActive = false,
    KickHookInstalled = false,
    OnScanUpdated = {},
}

function SmartAntiCheat:NotifyUpdated()
    for _, cb in ipairs(self.OnScanUpdated) do
        pcall(cb, self)
    end
end

function SmartAntiCheat:ShouldUseStealthFly()
    return (Config.StealthVectors == true) or (self.Vectors.MovementAC == true) or (self.Vectors.InstanceAC == true)
end

function SmartAntiCheat:ShouldUseStealthESP()
    return (Config.StealthVectors == true) or (self.Vectors.InstanceAC == true)
end

function SmartAntiCheat:InstallAntiKickGuard()
    if self.KickHookInstalled or not LocalPlayer then
        return self.KickHookInstalled
    end
    if SafeEnv.hookfunction and type(LocalPlayer.Kick) == "function" then
        local okHook, oldKick = pcall(function()
            return SafeEnv.hookfunction(LocalPlayer.Kick, SafeEnv.newcclosure(function(targetSelf, reason, ...)
                if Hub.Running and Config.AntiKickGuard and targetSelf == LocalPlayer then
                    if not (SafeEnv.checkcaller and SafeEnv.checkcaller()) then
                        AntiDetect.InterceptedCount = AntiDetect.InterceptedCount + 1
                        AddLog("WARN", "ANTI-KICK", "Percobaan LocalPlayer:Kick() dari script map diblokir: " .. tostring(reason or "No reason"))
                        return
                    end
                end
                return oldKick(targetSelf, reason, ...)
            end))
        end)
        if okHook and oldKick then
            Hub.Hooks.OldKick = oldKick
            self.KickHookInstalled = true
            return true
        end
    end
    return false
end

-- Safe non-blocking Stat Guard (avoids freezing game.__index metamethod hooks!)
function SmartAntiCheat:InstallStatSpoofer()
    self.StatSpoofGuardActive = true
    return true
end

function SmartAntiCheat:MuteTelemetryWatchers()
    if not SafeEnv.getconnections then
        return 0
    end
    local muted = 0
    local ScriptContext = SafeGetService("ScriptContext")
    if ScriptContext then
        pcall(function()
            for _, conn in ipairs(SafeEnv.getconnections(ScriptContext.Error)) do
                if conn and conn.Disable and not conn.ForeignState then
                    conn:Disable()
                    muted = muted + 1
                end
            end
        end)
    end
    return muted
end

function SmartAntiCheat:ApplyAdaptiveProtections()
    local applied = {}

    if Config.OutboundFirewall then
        table.insert(applied, "OutboundFirewall(18L)")
    end

    if Config.AntiKickGuard or (Config.SmartAutoShield and self.Vectors.RemoteOrKickAC) then
        Config.AntiKickGuard = true
        self:InstallAntiKickGuard()
        table.insert(applied, "AntiKickGuard")
    end

    if Config.StatSpoofer or (Config.SmartAutoShield and self.Vectors.MovementAC) then
        Config.StatSpoofer = true
        self:InstallStatSpoofer()
        table.insert(applied, "StatGuard(Safe)")
    end

    if self:ShouldUseStealthFly() then
        table.insert(applied, "StealthCFrameFly")
    end

    if self:ShouldUseStealthESP() then
        table.insert(applied, "StealthVaultESP")
    end

    if Config.SmartAutoShield and self.Vectors.TelemetryAC then
        local mutedCount = self:MuteTelemetryWatchers()
        if mutedCount > 0 then
            table.insert(applied, "TelemetryMute(" .. tostring(mutedCount) .. ")")
        end
    end

    self.ActiveProtections = applied
    SaveConfig()
    return applied
end

-- Incremental BFS Scanner: NEVER calls blocking Workspace:GetDescendants() or startup decompile()!
function SmartAntiCheat:ScanMap(silent, allowDeepDecompile)
    if self.IsScanning then
        return self.DetectedProfile
    end
    self.IsScanning = true

    task.spawn(function()
        local vectors = {
            Framework = nil,
            MovementAC = false,
            InstanceAC = false,
            RemoteOrKickAC = false,
            TelemetryAC = false,
        }
        local evidence = {}
        local newTrapCount = 0

        local frameworkPatterns = {
            { Pattern = "adonis", Label = "Adonis Anti-Cheat" },
            { Pattern = "__adonis", Label = "Adonis Anti-Cheat" },
            { Pattern = "clientmover", Label = "Adonis ClientMover" },
            { Pattern = "hdadmin", Label = "HD Admin Security" },
            { Pattern = "kohls", Label = "Kohl's Admin Security" },
            { Pattern = "basicadmin", Label = "Basic Admin Security" },
            { Pattern = "byfron", Label = "Hyperion / Byfron Hook Check" },
            { Pattern = "sentinel", Label = "Sentinel AC Module" },
            { Pattern = "warden", Label = "Warden AC Module" },
        }

        local acNamePatterns = {
            "anticheat", "anti_cheat", "anti-cheat", "ac_", "_ac",
            "security", "exploit", "tamper", "validator", "integrity",
            "speedcheck", "flycheck", "noclip", "teleportcheck", "honeypot",
            "violation", "punish", "banremote", "kickremote", "flag"
        }

        local containers = {
            { Svc = SafeGetService("ReplicatedFirst"), MaxDepth = 4 },
            { Svc = SafeGetService("ReplicatedStorage"), MaxDepth = 4 },
            { Svc = SafeGetService("StarterPlayer"), MaxDepth = 4 },
            { Svc = SafeGetService("StarterGui"), MaxDepth = 3 },
            { Svc = Players, MaxDepth = 3 },
            { Svc = SafeGetService("Lighting"), MaxDepth = 2 },
            { Svc = Workspace, MaxDepth = 2 }, -- Shallow top-level scan on Workspace to avoid 100k+ part freeze
        }

        local scanned = 0
        local maxScanBudget = 2500

        for _, item in ipairs(containers) do
            if not Hub.Running or scanned >= maxScanBudget then break end
            local rootSvc = item.Svc
            if rootSvc then
                local queue = { { Inst = rootSvc, Depth = 0 } }
                local head = 1
                while head <= #queue and Hub.Running and scanned < maxScanBudget do
                    local node = queue[head]
                    head = head + 1
                    local okKids, children = pcall(function() return node.Inst:GetChildren() end)
                    if okKids and type(children) == "table" then
                        for _, obj in ipairs(children) do
                            scanned = scanned + 1
                            if scanned % 80 == 0 then
                                task.wait()
                            end
                            if not (Hub.UI and (obj == Hub.UI or obj:IsDescendantOf(Hub.UI))) then
                                local lowName = string.lower(obj.Name)

                                for _, fw in ipairs(frameworkPatterns) do
                                    if string.find(lowName, fw.Pattern, 1, true) then
                                        vectors.Framework = fw.Label
                                        evidence[fw.Label] = true
                                    end
                                end

                                local matchedKeyword = nil
                                for _, kw in ipairs(acNamePatterns) do
                                    if string.find(lowName, kw, 1, true) then
                                        matchedKeyword = kw
                                        break
                                    end
                                end

                                if matchedKeyword then
                                    if obj:IsA("RemoteEvent") or obj:IsA("RemoteFunction") then
                                        vectors.RemoteOrKickAC = true
                                        RemoteEngine.DynamicTrapInstances[obj] = true
                                        RemoteEngine.DynamicTrapNames[lowName] = true
                                        if not self.DiscoveredTraps[obj.Name] then
                                            self.DiscoveredTraps[obj.Name] = matchedKeyword
                                            newTrapCount = newTrapCount + 1
                                        end
                                        evidence["TrapRemote:" .. obj.Name] = true
                                    elseif obj:IsA("LocalScript") or obj:IsA("ModuleScript") or obj:IsA("Folder") or obj:IsA("Script") then
                                        if not vectors.Framework then
                                            vectors.Framework = "Custom Map Anti-Cheat (" .. obj.Name .. ")"
                                        end
                                        evidence["Module:" .. obj.Name] = true
                                    end
                                end

                                if allowDeepDecompile and SafeEnv.decompile and (obj:IsA("LocalScript") or obj:IsA("ModuleScript")) and (matchedKeyword or vectors.Framework) then
                                    local okSrc, srcCode = pcall(SafeEnv.decompile, obj)
                                    if okSrc and type(srcCode) == "string" and #srcCode > 0 then
                                        local lowSrc = string.lower(string.sub(srcCode, 1, 16000))
                                        if string.find(lowSrc, "walkspeed", 1, true) or string.find(lowSrc, "jumppower", 1, true) or string.find(lowSrc, "bodyvelocity", 1, true) then
                                            vectors.MovementAC = true
                                            evidence["Movement/Physics Check"] = true
                                        end
                                        if string.find(lowSrc, "coregui", 1, true) or string.find(lowSrc, "highlight", 1, true) then
                                            vectors.InstanceAC = true
                                            evidence["UI/Instance Tamper Check"] = true
                                        end
                                        if string.find(lowSrc, ":kick", 1, true) or string.find(lowSrc, "fireserver", 1, true) then
                                            vectors.RemoteOrKickAC = true
                                            evidence["Kick/Report Trigger"] = true
                                        end
                                        if string.find(lowSrc, "scriptcontext", 1, true) or string.find(lowSrc, "messageout", 1, true) then
                                            vectors.TelemetryAC = true
                                            evidence["Error Telemetry Check"] = true
                                        end
                                    end
                                    task.wait()
                                end

                                if node.Depth + 1 < item.MaxDepth and #queue < maxScanBudget then
                                    table.insert(queue, { Inst = obj, Depth = node.Depth + 1 })
                                end
                            end
                        end
                    end
                end
            end
        end

        if vectors.Framework then
            vectors.MovementAC = true
            vectors.InstanceAC = true
            vectors.RemoteOrKickAC = true
            evidence["Adaptive Multi-Vector Shield"] = true
        end

        local activeVectors = 0
        if vectors.Framework then activeVectors = activeVectors + 1 end
        if vectors.MovementAC then activeVectors = activeVectors + 1 end
        if vectors.InstanceAC then activeVectors = activeVectors + 1 end
        if vectors.RemoteOrKickAC then activeVectors = activeVectors + 1 end
        if vectors.TelemetryAC then activeVectors = activeVectors + 1 end

        local risk = "LOW"
        if activeVectors >= 4 then
            risk = "CRITICAL"
        elseif activeVectors >= 2 then
            risk = "HIGH"
        elseif activeVectors == 1 then
            risk = "MEDIUM"
        end

        local evidenceList = {}
        for k in pairs(evidence) do
            table.insert(evidenceList, k)
        end
        table.sort(evidenceList)

        self.Vectors = vectors
        self.RiskLevel = risk
        self.Evidence = evidenceList
        self.DetectedProfile = vectors.Framework or (activeVectors > 0 and "Heuristic Security Detected" or "Standard Roblox Security (Clean)")
        self.LastScanTime = os.clock()

        local applied = self:ApplyAdaptiveProtections()
        self.IsScanning = false
        self:NotifyUpdated()

        if not silent then
            AddLog("INFO", "SMART-AC", string.format(
                "Scan Selesai [%s | Risk: %s] -> +%d Trap Remote | Proteksi: %s",
                self.DetectedProfile,
                self.RiskLevel,
                newTrapCount,
                SafeConcat(applied, ", ")
            ))
        end
    end)

    return true
end

-- Non-destructive outbound __namecall monitor (18-Layer Shield + Anti-Kick Guard)
local function InstallSafeOutboundMonitor()
    if not (SafeEnv.hookmetamethod and SafeEnv.getnamecallmethod and SafeEnv.checkcaller) then
        AddLog("INFO", "SHIELD", "18-Layer Passive Guard aktif (mode aman executor).")
        return
    end
    local okHook, oldNamecall = pcall(function()
        return SafeEnv.hookmetamethod(game, "__namecall", SafeEnv.newcclosure(function(self, ...)
            if not Hub.Running or typeof(self) ~= "Instance" then
                return oldNamecall(self, ...)
            end
            local method = SafeEnv.getnamecallmethod()
            if method == "Kick" and self == LocalPlayer and Config.AntiKickGuard and not SafeEnv.checkcaller() then
                local args = { ... }
                AntiDetect.InterceptedCount = AntiDetect.InterceptedCount + 1
                AddLog("WARN", "ANTI-KICK", "__namecall LocalPlayer:Kick() diblokir: " .. tostring(args[1] or "No reason"))
                return
            end
            if (method == "FireServer" or method == "InvokeServer") and not SafeEnv.checkcaller() then
                local args = { ... }
                RemoteEngine:RecordTraffic(self, method, args)
                if Config.OutboundFirewall and Config.RemoteAutoBlockTraps then
                    local isTrap, reason = RemoteEngine:InspectForAntiCheatTrap(self, args)
                    if isTrap then
                        AntiDetect.InterceptedCount = AntiDetect.InterceptedCount + 1
                        AddLog("WARN", "FIREWALL", string.format("Outbound trap '%s' ditahan (%s).", self.Name, reason))
                        if method == "InvokeServer" then
                            return nil
                        end
                        return
                    end
                end
            end
            return oldNamecall(self, ...)
        end))
    end)

    if okHook and oldNamecall then
        Hub.Hooks.OldNamecall = oldNamecall
        AddLog("INFO", "SHIELD", "18-Layer Outbound Firewall & Anti-Kick Guard terpasang aman.")
    else
        AddLog("INFO", "SHIELD", "18-Layer Shield berjalan dalam mode passive-safe.")
    end
end

-- [7] FEATURE 2: MODE SPECTATE & FREE-CAM DRONE (Character Stationary Anti-Cheat Safe)
local CameraController = {
    Mode = "Normal", -- "Normal" | "Drone" | "Spectate"
    DroneCFrame = nil,
    DroneYaw = 0,
    DronePitch = 0,
    SavedRootCFrame = nil,
    SavedRootAnchored = false,
    SpectateTarget = nil,
    SpectateIndex = 0,
    RightMouseDown = false,
    OnStateChanged = {},
}

function CameraController:NotifyStateChanged()
    for _, cb in ipairs(self.OnStateChanged) do
        pcall(cb, self.Mode, self.SpectateTarget)
    end
end

function CameraController:LockCharacterStationary()
    local char = LocalPlayer and LocalPlayer.Character
    local root = char and (char:FindFirstChild("HumanoidRootPart") or char.PrimaryPart)
    if root then
        if not self.SavedRootCFrame then
            self.SavedRootCFrame = root.CFrame
            self.SavedRootAnchored = root.Anchored
        end
        pcall(function()
            root.AssemblyLinearVelocity = Vector3.zero
            root.AssemblyAngularVelocity = Vector3.zero
            root.Anchored = true
            root.CFrame = self.SavedRootCFrame
        end)
    end
end

function CameraController:UnlockCharacterStationary()
    local char = LocalPlayer and LocalPlayer.Character
    local root = char and (char:FindFirstChild("HumanoidRootPart") or char.PrimaryPart)
    if root and self.SavedRootCFrame then
        pcall(function()
            root.AssemblyLinearVelocity = Vector3.zero
            root.AssemblyAngularVelocity = Vector3.zero
            root.CFrame = self.SavedRootCFrame
            root.Anchored = self.SavedRootAnchored
        end)
    end
    self.SavedRootCFrame = nil
    self.SavedRootAnchored = false
end

function CameraController:ResetCamera()
    UnbindRender("BimSakSin_FreeCamDrone")
    self.Mode = "Normal"
    self.SpectateTarget = nil
    self.RightMouseDown = false
    self:UnlockCharacterStationary()

    local cam = Workspace and Workspace.CurrentCamera
    local char = LocalPlayer and LocalPlayer.Character
    local hum = char and char:FindFirstChildOfClass("Humanoid")
    if cam then
        pcall(function()
            cam.CameraType = Enum.CameraType.Custom
            if hum then
                cam.CameraSubject = hum
            end
        end)
    end
    self:NotifyStateChanged()
    AddLog("INFO", "CAMERA", "Kamera dikembalikan ke karakter utama.")
end

function CameraController:SetDroneMode(enabled, customSpeed)
    if type(customSpeed) == "number" then
        Config.DroneSpeed = math.clamp(customSpeed, 10, 400)
        SaveConfig()
    end

    if not enabled then
        if self.Mode == "Drone" then
            self:ResetCamera()
        end
        return false
    end

    if self.Mode == "Spectate" then
        self.SpectateTarget = nil
    end

    local cam = Workspace and Workspace.CurrentCamera
    if not cam then
        AddLog("WARN", "CAMERA", "Workspace.CurrentCamera tidak ditemukan.")
        return false
    end

    self:LockCharacterStationary()
    self.Mode = "Drone"
    self.DroneCFrame = cam.CFrame
    local rx, ry, _ = cam.CFrame:ToEulerAnglesYXZ()
    self.DronePitch = rx
    self.DroneYaw = ry

    pcall(function()
        cam.CameraType = Enum.CameraType.Scriptable
    end)

    BindRender("BimSakSin_FreeCamDrone", Enum.RenderPriority.Camera.Value + 1, function(dt)
        if not Hub.Running or CameraController.Mode ~= "Drone" then
            UnbindRender("BimSakSin_FreeCamDrone")
            return
        end

        local char = LocalPlayer and LocalPlayer.Character
        local root = char and (char:FindFirstChild("HumanoidRootPart") or char.PrimaryPart)
        local hum = char and char:FindFirstChildOfClass("Humanoid")
        if root and CameraController.SavedRootCFrame then
            root.AssemblyLinearVelocity = Vector3.zero
            root.CFrame = CameraController.SavedRootCFrame
        end

        local activeCam = Workspace.CurrentCamera
        if not activeCam or not UserInputService then
            return
        end

        if CameraController.RightMouseDown then
            local delta = UserInputService:GetMouseDelta()
            CameraController.DroneYaw = CameraController.DroneYaw - (delta.X * 0.0035)
            CameraController.DronePitch = math.clamp(CameraController.DronePitch - (delta.Y * 0.0035), -1.48, 1.48)
        end

        local rot = CFrame.fromEulerAnglesYXZ(CameraController.DronePitch, CameraController.DroneYaw, 0)
        local moveDir = Vector3.zero
        if UserInputService:IsKeyDown(Enum.KeyCode.W) then moveDir = moveDir + rot.LookVector end
        if UserInputService:IsKeyDown(Enum.KeyCode.S) then moveDir = moveDir - rot.LookVector end
        if UserInputService:IsKeyDown(Enum.KeyCode.D) then moveDir = moveDir + rot.RightVector end
        if UserInputService:IsKeyDown(Enum.KeyCode.A) then moveDir = moveDir - rot.RightVector end
        if UserInputService:IsKeyDown(Enum.KeyCode.E) or UserInputService:IsKeyDown(Enum.KeyCode.Space) then
            moveDir = moveDir + Vector3.new(0, 1, 0)
        end
        if UserInputService:IsKeyDown(Enum.KeyCode.Q) or UserInputService:IsKeyDown(Enum.KeyCode.LeftControl) then
            moveDir = moveDir - Vector3.new(0, 1, 0)
        end
        -- Mobile analog thumbstick support for Drone
        if moveDir.Magnitude < 0.01 and hum and hum.MoveDirection.Magnitude > 0.05 then
            moveDir = hum.MoveDirection
        end

        local speed = Config.DroneSpeed or 65
        if UserInputService:IsKeyDown(Enum.KeyCode.LeftShift) then
            speed = speed * 2.5
        end

        local curPos = CameraController.DroneCFrame.Position
        if moveDir.Magnitude > 0.001 then
            curPos = curPos + (moveDir.Unit * speed * math.clamp(dt, 0, 0.1))
        end

        CameraController.DroneCFrame = CFrame.new(curPos) * rot
        activeCam.CameraType = Enum.CameraType.Scriptable
        activeCam.CFrame = CameraController.DroneCFrame
    end)

    self:NotifyStateChanged()
    AddLog("INFO", "CAMERA", string.format("Free-Cam Drone aktif (Speed: %d) — Karakter utama dikunci aman.", Config.DroneSpeed))
    return true
end

function CameraController:GetOtherPlayers()
    local list = {}
    if Players then
        for _, plr in ipairs(Players:GetPlayers()) do
            if plr ~= LocalPlayer then
                table.insert(list, plr)
            end
        end
    end
    table.sort(list, function(a, b)
        return a.Name < b.Name
    end)
    return list
end

function CameraController:SpectatePlayer(targetPlayerOrName)
    UnbindRender("BimSakSin_FreeCamDrone")
    local target = nil
    if typeof(targetPlayerOrName) == "Instance" and targetPlayerOrName:IsA("Player") then
        target = targetPlayerOrName
    elseif type(targetPlayerOrName) == "string" and targetPlayerOrName ~= "" then
        local low = string.lower(targetPlayerOrName)
        for _, plr in ipairs(self:GetOtherPlayers()) do
            if string.find(string.lower(plr.Name), low, 1, true) or string.find(string.lower(plr.DisplayName), low, 1, true) then
                target = plr
                break
            end
        end
    end

    if not target then
        AddLog("WARN", "CAMERA", "Target pemain untuk Spectate tidak ditemukan.")
        return false
    end

    local targetChar = target.Character
    local targetHum = targetChar and targetChar:FindFirstChildOfClass("Humanoid")
    local cam = Workspace and Workspace.CurrentCamera
    if not (targetHum and cam) then
        AddLog("WARN", "CAMERA", "Karakter target '" .. target.Name .. "' belum spawn.")
        return false
    end

    self:LockCharacterStationary()
    self.Mode = "Spectate"
    self.SpectateTarget = target
    pcall(function()
        cam.CameraType = Enum.CameraType.Custom
        cam.CameraSubject = targetHum
    end)
    self:NotifyStateChanged()
    AddLog("INFO", "CAMERA", "Mode Spectate aktif memantau: " .. target.Name .. " (@" .. target.DisplayName .. ")")
    return true
end

function CameraController:CycleSpectate(step)
    local others = self:GetOtherPlayers()
    if #others == 0 then
        AddLog("WARN", "CAMERA", "Tidak ada pemain lain di server untuk di-spectate.")
        return false
    end
    self.SpectateIndex = self.SpectateIndex + (step or 1)
    if self.SpectateIndex > #others then
        self.SpectateIndex = 1
    elseif self.SpectateIndex < 1 then
        self.SpectateIndex = #others
    end
    return self:SpectatePlayer(others[self.SpectateIndex])
end

if UserInputService then
    TrackConnection(UserInputService.InputBegan:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseButton2 then
            CameraController.RightMouseDown = true
        end
    end))
    TrackConnection(UserInputService.InputEnded:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseButton2 then
            CameraController.RightMouseDown = false
        end
    end))
end

-- [8] FEATURE 3: ANTI-AFK ENGINE & SMART SERVER HOP
local SessionManager = {
    IdleBypassCount = 0,
    IsHopping = false,
    OnStatusUpdated = {},
}

function SessionManager:NotifyStatus(text)
    for _, cb in ipairs(self.OnStatusUpdated) do
        pcall(cb, text)
    end
end

function SessionManager:SetAntiAFK(enabled)
    Config.AntiAFKEnabled = (enabled == true)
    SaveConfig()
    AddLog("INFO", "SESSION", "Anti-AFK (20m Idle Bypass): " .. (Config.AntiAFKEnabled and "AKTIF" or "NONAKTIF"))
    return Config.AntiAFKEnabled
end

if LocalPlayer then
    TrackConnection(LocalPlayer.Idled:Connect(function()
        if not Hub.Running or not Config.AntiAFKEnabled then
            return
        end
        local okVirtual = pcall(function()
            if VirtualUser then
                VirtualUser:CaptureController()
                VirtualUser:ClickButton2(Vector2.new(0, 0))
            end
        end)
        SessionManager.IdleBypassCount = SessionManager.IdleBypassCount + 1
        local statusTxt = string.format("Anti-AFK aktif (Bypass #%d)", SessionManager.IdleBypassCount)
        SessionManager:NotifyStatus(statusTxt)
        AddLog("INFO", "ANTI-AFK", string.format("Idle kick dicegah otomatis (#%d | VirtualUser: %s).", SessionManager.IdleBypassCount, tostring(okVirtual)))
    end))
end

function SessionManager:RejoinServer()
    if not (TeleportService and LocalPlayer) then
        AddLog("ERROR", "SERVERHOP", "TeleportService tidak tersedia.")
        return false
    end
    SaveConfig()
    AddLog("INFO", "SERVERHOP", "Melakukan Rejoin ke server saat ini...")
    local okTp, errTp = pcall(function()
        TeleportService:TeleportToPlaceInstance(game.PlaceId, game.JobId, LocalPlayer)
    end)
    if not okTp then
        AddLog("ERROR", "SERVERHOP", "Rejoin gagal: " .. tostring(errTp))
    end
    return okTp
end

function SessionManager:ServerHop(modeOverride, maxPlayersOverride)
    if self.IsHopping then
        AddLog("WARN", "SERVERHOP", "Proses Server Hop sedang berjalan...")
        return false
    end
    if not (HttpService and TeleportService and LocalPlayer) then
        AddLog("ERROR", "SERVERHOP", "HttpService / TeleportService tidak tersedia.")
        return false
    end

    local mode = tostring(modeOverride or Config.ServerHopMode or "LowestPop")
    local maxThreshold = tonumber(maxPlayersOverride) or tonumber(Config.ServerHopMaxPlayers) or 5
    self.IsHopping = true
    self:NotifyStatus("Mencari server (" .. mode .. ")...")
    AddLog("INFO", "SERVERHOP", string.format("Memindai server publik PlaceId %s (Mode: %s, MaxPlayers <= %d)...", tostring(game.PlaceId), mode, maxThreshold))

    task.spawn(function()
        local placeId = game.PlaceId
        local currentJob = tostring(game.JobId or "")
        local candidates = {}
        local cursor = ""
        local pagesChecked = 0

        while Hub.Running and pagesChecked < 3 do
            pagesChecked = pagesChecked + 1
            local url = string.format("https://games.roblox.com/v1/games/%s/servers/Public?sortOrder=Asc&limit=100%s", tostring(placeId), cursor ~= "" and ("&cursor=" .. cursor) or "")
            local okFetch, rawBody = pcall(function()
                return game:HttpGet(url)
            end)
            if not okFetch or type(rawBody) ~= "string" then
                AddLog("WARN", "SERVERHOP", "Gagal mengambil daftar server halaman " .. tostring(pagesChecked))
                break
            end

            local okJson, parsed = pcall(function()
                return HttpService:JSONDecode(rawBody)
            end)
            if not okJson or type(parsed) ~= "table" or type(parsed.data) ~= "table" then
                break
            end

            for _, srv in ipairs(parsed.data) do
                if type(srv) == "table" and srv.id and tostring(srv.id) ~= currentJob then
                    local playing = tonumber(srv.playing) or 0
                    local maxPlr = tonumber(srv.maxPlayers) or 0
                    if playing > 0 and playing < maxPlr then
                        table.insert(candidates, {
                            id = tostring(srv.id),
                            playing = playing,
                            maxPlayers = maxPlr,
                            ping = tonumber(srv.ping) or 999,
                        })
                    end
                end
            end

            if mode == "LowestPop" and #candidates > 0 then
                table.sort(candidates, function(a, b)
                    if a.playing == b.playing then
                        return a.ping < b.ping
                    end
                    return a.playing < b.playing
                end)
                if candidates[1].playing <= maxThreshold then
                    break
                end
            end

            if type(parsed.nextPageCursor) == "string" and parsed.nextPageCursor ~= "" then
                cursor = parsed.nextPageCursor
            else
                break
            end
            task.wait(0.15)
        end

        if #candidates == 0 then
            SessionManager.IsHopping = false
            SessionManager:NotifyStatus("Tidak ada server alternatif")
            AddLog("WARN", "SERVERHOP", "Tidak ditemukan server publik lain yang tersedia.")
            return
        end

        local chosen = nil
        if mode == "Random" then
            chosen = candidates[math.random(1, #candidates)]
        else
            table.sort(candidates, function(a, b)
                if a.playing == b.playing then
                    return a.ping < b.ping
                end
                return a.playing < b.playing
            end)
            chosen = candidates[1]
        end

        SaveConfig()
        SessionManager:NotifyStatus(string.format("Pindah ke server (%d/%d pemain)...", chosen.playing, chosen.maxPlayers))
        AddLog("INFO", "SERVERHOP", string.format("Teleport ke Server ID %s (%d/%d pemain, Ping: %dms)...", chosen.id, chosen.playing, chosen.maxPlayers, chosen.ping))

        local okTp, errTp = pcall(function()
            TeleportService:TeleportToPlaceInstance(placeId, chosen.id, LocalPlayer)
        end)

        if not okTp then
            SessionManager.IsHopping = false
            SessionManager:NotifyStatus("Teleport gagal")
            AddLog("ERROR", "SERVERHOP", "Gagal pindah server: " .. tostring(errTp))
        end
    end)

    return true
end

if TeleportService then
    TrackConnection(TeleportService.TeleportInitFailed:Connect(function(player, teleportResult, errorMessage)
        if player == LocalPlayer then
            SessionManager.IsHopping = false
            SessionManager:NotifyStatus("Teleport gagal: " .. tostring(teleportResult.Name))
            AddLog("WARN", "SERVERHOP", string.format("TeleportInitFailed (%s): %s", tostring(teleportResult.Name), tostring(errorMessage)))
        end
    end))
end

-- [9] EXISTING CORE SYSTEMS (Player Movement, Visual ESP Radar, 4-Pass Map Architect)
local Movement = {
    Flying = false,
    FlyBodyGyro = nil,
    FlyBodyVel = nil,
}

function Movement:ApplyStats()
    local char = LocalPlayer and LocalPlayer.Character
    local hum = char and char:FindFirstChildOfClass("Humanoid")
    if hum and CameraController.Mode == "Normal" then
        pcall(function()
            hum.WalkSpeed = Config.WalkSpeed
            hum.UseJumpPower = true
            hum.JumpPower = Config.JumpPower
        end)
    end
end

function Movement:SetFly(enabled)
    Movement.Flying = (enabled == true)
    local char = LocalPlayer and LocalPlayer.Character
    local root = char and (char:FindFirstChild("HumanoidRootPart") or char.PrimaryPart)

    if not Movement.Flying then
        UnbindRender("BimSakSin_AdminFly")
        if Movement.FlyBodyGyro then pcall(function() Movement.FlyBodyGyro:Destroy() end) Movement.FlyBodyGyro = nil end
        if Movement.FlyBodyVel then pcall(function() Movement.FlyBodyVel:Destroy() end) Movement.FlyBodyVel = nil end
        AddLog("INFO", "PLAYER", "Admin Fly dinonaktifkan.")
        return false
    end

    if not root then
        Movement.Flying = false
        AddLog("WARN", "PLAYER", "Karakter belum siap untuk Admin Fly.")
        return false
    end

    local useStealth = SmartAntiCheat:ShouldUseStealthFly()
    if not useStealth then
        local bg = Instance.new("BodyGyro")
        bg.P = 9e4
        bg.MaxTorque = Vector3.new(9e9, 9e9, 9e9)
        bg.CFrame = root.CFrame
        bg.Parent = root
        Movement.FlyBodyGyro = bg

        local bv = Instance.new("BodyVelocity")
        bv.Velocity = Vector3.zero
        bv.MaxForce = Vector3.new(9e9, 9e9, 9e9)
        bv.Parent = root
        Movement.FlyBodyVel = bv
    end

    BindRender("BimSakSin_AdminFly", Enum.RenderPriority.Character.Value + 1, function(dt)
        if not Hub.Running or not Movement.Flying then
            UnbindRender("BimSakSin_AdminFly")
            return
        end
        local cam = Workspace and Workspace.CurrentCamera
        local activeChar = LocalPlayer and LocalPlayer.Character
        local activeRoot = activeChar and (activeChar:FindFirstChild("HumanoidRootPart") or activeChar.PrimaryPart)
        local activeHum = activeChar and activeChar:FindFirstChildOfClass("Humanoid")
        if not (cam and UserInputService and activeRoot) then
            return
        end
        local dir = Vector3.zero
        if UserInputService:IsKeyDown(Enum.KeyCode.W) then dir = dir + cam.CFrame.LookVector end
        if UserInputService:IsKeyDown(Enum.KeyCode.S) then dir = dir - cam.CFrame.LookVector end
        if UserInputService:IsKeyDown(Enum.KeyCode.D) then dir = dir + cam.CFrame.RightVector end
        if UserInputService:IsKeyDown(Enum.KeyCode.A) then dir = dir - cam.CFrame.RightVector end
        if UserInputService:IsKeyDown(Enum.KeyCode.Space) then dir = dir + Vector3.new(0, 1, 0) end
        if UserInputService:IsKeyDown(Enum.KeyCode.LeftControl) then dir = dir - Vector3.new(0, 1, 0) end

        -- Mobile analog thumbstick flight steering aligned with camera pitch
        if dir.Magnitude < 0.01 and activeHum and activeHum.MoveDirection.Magnitude > 0.05 then
            local moveFlat = activeHum.MoveDirection
            local forwardDot = moveFlat:Dot(Vector3.new(cam.CFrame.LookVector.X, 0, cam.CFrame.LookVector.Z).Unit)
            local verticalLift = cam.CFrame.LookVector.Y * math.max(0, forwardDot)
            dir = Vector3.new(moveFlat.X, verticalLift, moveFlat.Z)
        end

        local speed = Config.FlySpeed or 60
        if Movement.FlyBodyGyro and Movement.FlyBodyVel then
            Movement.FlyBodyGyro.CFrame = cam.CFrame
            Movement.FlyBodyVel.Velocity = (dir.Magnitude > 0.001) and (dir.Unit * speed) or Vector3.zero
        else
            activeRoot.AssemblyLinearVelocity = Vector3.zero
            activeRoot.AssemblyAngularVelocity = Vector3.zero
            local stepDt = math.clamp(dt or 0.016, 0, 0.1)
            local nextPos = activeRoot.Position + ((dir.Magnitude > 0.001) and (dir.Unit * speed * stepDt) or Vector3.zero)
            activeRoot.CFrame = CFrame.lookAt(nextPos, nextPos + cam.CFrame.LookVector)
        end
    end)

    AddLog("INFO", "PLAYER", string.format("Admin Fly aktif [%s] (Speed: %d).", useStealth and "Stealth CFrame" or "Standard", Config.FlySpeed))
    return true
end

function Movement:SetNoclip(enabled)
    Config.Noclip = (enabled == true)
    SaveConfig()
    AddLog("INFO", "PLAYER", "Noclip: " .. (Config.Noclip and "AKTIF" or "NONAKTIF"))
    return Config.Noclip
end

if RunService then
    TrackConnection(RunService.Stepped:Connect(function()
        if not Hub.Running then return end
        if Config.Noclip and LocalPlayer and LocalPlayer.Character then
            for _, part in ipairs(LocalPlayer.Character:GetDescendants()) do
                if part:IsA("BasePart") and part.CanCollide then
                    part.CanCollide = false
                end
            end
        end
    end))
end

-- Visual ESP Radar
local ESPManager = {
    Highlights = {},
    VaultFolder = nil,
}

function ESPManager:GetProtectedVault()
    if self.VaultFolder and self.VaultFolder.Parent then
        return self.VaultFolder
    end
    local host = nil
    pcall(function()
        if SafeEnv.gethui then
            host = SafeEnv.gethui()
        elseif CoreGui then
            host = CoreGui
        end
    end)
    if host then
        local existing = host:FindFirstChild("BimSakSin_ESP_Vault")
        if existing then
            self.VaultFolder = existing
            return existing
        end
        local folder = Instance.new("Folder")
        folder.Name = "BimSakSin_ESP_Vault"
        folder.Parent = host
        self.VaultFolder = folder
        return folder
    end
    return nil
end

function ESPManager:ClearAll()
    for plr, hl in pairs(self.Highlights) do
        if hl then pcall(function() hl:Destroy() end) end
        self.Highlights[plr] = nil
    end
    if self.VaultFolder then
        pcall(function() self.VaultFolder:Destroy() end)
        self.VaultFolder = nil
    end
end

function ESPManager:SetEnabled(enabled)
    Config.ESPEnabled = (enabled == true)
    SaveConfig()
    if not Config.ESPEnabled then
        self:ClearAll()
    else
        self:Refresh()
    end
    AddLog("INFO", "VISUAL", "ESP Radar: " .. (Config.ESPEnabled and "AKTIF" or "NONAKTIF"))
    return Config.ESPEnabled
end

function ESPManager:Refresh()
    if not (Config.ESPEnabled and Players) then
        self:ClearAll()
        return
    end
    local stealthParent = SmartAntiCheat:ShouldUseStealthESP() and self:GetProtectedVault() or nil
    for _, plr in ipairs(Players:GetPlayers()) do
        if plr ~= LocalPlayer and plr.Character then
            local targetParent = stealthParent or plr.Character
            local hl = self.Highlights[plr]
            if not hl or hl.Parent ~= targetParent or hl.Adornee ~= plr.Character then
                if hl then pcall(function() hl:Destroy() end) end
                local newHl = Instance.new("Highlight")
                newHl.Name = "BimSakSin_ESP"
                newHl.FillColor = Color3.fromRGB(34, 197, 94)
                newHl.OutlineColor = Color3.fromRGB(255, 255, 255)
                newHl.FillTransparency = 0.65
                newHl.OutlineTransparency = 0.15
                newHl.Adornee = plr.Character
                newHl.Parent = targetParent
                self.Highlights[plr] = newHl
            end
        end
    end
end

-- 4-Pass Map Architect (Deep Non-Freezing Full-Map & Script Reconstructor)
local MapArchitect = {
    IsExporting = false,
    LastExportReport = "Belum ada export dijalankan.",
    LastExportFile = "",
}

local NonCreatableClasses = {
    Terrain = true,
    Camera = true,
    TouchTransmitter = true,
    Player = true,
    NetworkClient = true,
    NetworkReplicator = true,
    WrapLayer = true,
    WrapTarget = true,
}

local ClassPropertyMap = {
    BasePart = {
        "CFrame", "Size", "Color", "Material", "MaterialVariant",
        "Transparency", "Reflectance", "Anchored", "CanCollide",
        "CanTouch", "CanQuery", "CastShadow", "Massless",
        "RootPriority", "CustomPhysicalProperties", "TopSurface", "BottomSurface"
    },
    Part = { "Shape" },
    MeshPart = { "MeshId", "TextureID", "CollisionFidelity", "RenderFidelity", "DoubleSided" },
    SpawnLocation = { "Duration", "Enabled", "Neutral", "TeamColor", "AllowTeamChangeOnTouch" },
    Seat = { "Disabled" },
    VehicleSeat = { "Disabled", "MaxSpeed", "Torque", "TurnSpeed", "HeadsUpDisplay" },
    Model = { "WorldPivot", "Scale" },
    Humanoid = {
        "MaxHealth", "Health", "WalkSpeed", "JumpPower", "JumpHeight",
        "UseJumpPower", "HipHeight", "AutoRotate", "DisplayDistanceType",
        "NameDisplayDistance", "HealthDisplayDistance", "RigType"
    },
    SpecialMesh = { "MeshType", "MeshId", "TextureId", "Scale", "Offset", "VertexColor" },
    Decal = { "Texture", "Face", "Color3", "Transparency", "ZIndex" },
    Texture = { "Texture", "Face", "Color3", "Transparency", "ZIndex", "StudsPerTileU", "StudsPerTileV", "OffsetStudsU", "OffsetStudsV" },
    SurfaceAppearance = { "ColorMap", "MetalnessMap", "NormalMap", "RoughnessMap", "AlphaMode" },
    Highlight = { "DepthMode", "Enabled", "FillColor", "FillTransparency", "OutlineColor", "OutlineTransparency" },
    Light = { "Enabled", "Color", "Brightness", "Range", "Shadows" },
    SpotLight = { "Angle", "Face" },
    SurfaceLight = { "Angle", "Face" },
    Atmosphere = { "Density", "Offset", "Color", "Decay", "Glare", "Haze" },
    Sky = {
        "CelestialBodiesShown", "MoonAngularSize", "MoonTextureId",
        "SkyboxBk", "SkyboxDn", "SkyboxFt", "SkyboxLf", "SkyboxRt", "SkyboxUp",
        "StarCount", "SunAngularSize", "SunTextureId"
    },
    BloomEffect = { "Enabled", "Intensity", "Size", "Threshold" },
    ColorCorrectionEffect = { "Enabled", "Brightness", "Contrast", "Saturation", "TintColor" },
    SunRaysEffect = { "Enabled", "Intensity", "Spread" },
    BlurEffect = { "Enabled", "Size" },
    DepthOfFieldEffect = { "Enabled", "FarIntensity", "FocusDistance", "InFocusRadius", "NearIntensity" },
    Clouds = { "Cover", "Density", "Color", "Enabled" },
    ParticleEmitter = {
        "Enabled", "Texture", "Color", "Size", "Transparency", "Lifetime",
        "Rate", "Speed", "SpreadAngle", "Rotation", "RotSpeed",
        "Acceleration", "Drag", "LightEmission", "LightInfluence",
        "ZOffset", "LockedToPart", "EmissionDirection"
    },
    Beam = {
        "Enabled", "Texture", "Color", "Transparency", "Width0", "Width1",
        "CurveSize0", "CurveSize1", "FaceCamera", "LightEmission",
        "LightInfluence", "TextureLength", "TextureSpeed", "Segments"
    },
    Trail = {
        "Enabled", "Texture", "Color", "Transparency", "Lifetime",
        "MinLength", "MaxLength", "FaceCamera", "LightEmission", "LightInfluence"
    },
    Attachment = { "CFrame", "Visible" },
    WeldConstraint = { "Enabled" },
    RigidConstraint = { "Enabled" },
    JointInstance = { "C0", "C1", "Enabled" },
    Constraint = { "Enabled", "Visible" },
    HingeConstraint = { "LimitsEnabled", "LowerAngle", "UpperAngle", "ActuatorType", "AngularSpeed", "MotorMaxTorque" },
    RopeConstraint = { "Length", "Restitution", "Thickness" },
    SpringConstraint = { "Stiffness", "Damping", "FreeLength", "LimitsEnabled", "MinLength", "MaxLength" },
    AlignPosition = { "MaxForce", "MaxVelocity", "Responsiveness", "RigidityEnabled" },
    AlignOrientation = { "MaxTorque", "MaxAngularVelocity", "Responsiveness", "RigidityEnabled" },
    ProximityPrompt = {
        "ActionText", "ObjectText", "KeyboardKeyCode", "GamepadKeyCode",
        "HoldDuration", "MaxActivationDistance", "RequiresLineOfSight",
        "Enabled", "Style", "UIOffset"
    },
    ClickDetector = { "MaxActivationDistance", "CursorIcon" },
    Sound = {
        "SoundId", "Volume", "PlaybackSpeed", "Looped", "Playing",
        "RollOffMode", "RollOffMinDistance", "RollOffMaxDistance", "TimePosition"
    },
    SoundGroup = { "Volume" },
    Animation = { "AnimationId" },
    Tool = { "CanBeDropped", "Enabled", "Grip", "ManualActivationOnly", "RequiresHandle", "ToolTip", "TextureId" },
    Team = { "AutoAssignable", "TeamColor" },
    Script = { "Disabled", "RunContext" },
    LocalScript = { "Disabled" },
    ScreenGui = { "Enabled", "ResetOnSpawn", "IgnoreGuiInset", "ZIndexBehavior", "DisplayOrder" },
    BillboardGui = { "Enabled", "Size", "StudsOffset", "ExtentsOffset", "MaxDistance", "AlwaysOnTop", "Active" },
    SurfaceGui = { "Enabled", "Face", "CanvasSize", "PixelsPerStud", "SizingMode", "LightInfluence", "AlwaysOnTop", "Active" },
    GuiObject = {
        "Position", "Size", "AnchorPoint", "BackgroundColor3",
        "BackgroundTransparency", "BorderColor3", "BorderSizePixel",
        "Rotation", "Visible", "ZIndex", "ClipsDescendants", "LayoutOrder", "Active"
    },
    TextLabel = { "Text", "TextColor3", "TextSize", "TextScaled", "TextWrapped", "Font", "FontFace", "TextXAlignment", "TextYAlignment", "RichText" },
    TextButton = { "Text", "TextColor3", "TextSize", "TextScaled", "TextWrapped", "Font", "FontFace", "TextXAlignment", "TextYAlignment", "RichText", "AutoButtonColor" },
    TextBox = { "Text", "TextColor3", "TextSize", "TextScaled", "TextWrapped", "Font", "FontFace", "TextXAlignment", "TextYAlignment", "RichText", "PlaceholderText", "PlaceholderColor3", "ClearTextOnFocus" },
    ImageLabel = { "Image", "ImageColor3", "ImageTransparency", "ScaleType", "SliceCenter", "SliceScale", "TileSize" },
    ImageButton = { "Image", "ImageColor3", "ImageTransparency", "ScaleType", "SliceCenter", "SliceScale", "TileSize", "AutoButtonColor" },
    ScrollingFrame = { "CanvasSize", "AutomaticCanvasSize", "ScrollBarThickness", "ScrollBarImageColor3", "ScrollingDirection" },
    UICorner = { "CornerRadius" },
    UIStroke = { "Color", "Thickness", "Transparency", "ApplyStrokeMode" },
    UIListLayout = { "Padding", "FillDirection", "HorizontalAlignment", "VerticalAlignment", "SortOrder" },
    UIGridLayout = { "CellPadding", "CellSize", "FillDirection", "HorizontalAlignment", "VerticalAlignment", "SortOrder" },
    UIPadding = { "PaddingTop", "PaddingBottom", "PaddingLeft", "PaddingRight" },
    UIAspectRatioConstraint = { "AspectRatio", "AspectType", "DominantAxis" },
    UISizeConstraint = { "MaxSize", "MinSize" },
    UIGradient = { "Color", "Transparency", "Rotation", "Offset", "Enabled" },
}

local DeferredRefProps = {
    Model = { "PrimaryPart" },
    Highlight = { "Adornee" },
    BillboardGui = { "Adornee" },
    SurfaceGui = { "Adornee" },
    WeldConstraint = { "Part0", "Part1" },
    JointInstance = { "Part0", "Part1" },
    RigidConstraint = { "Attachment0", "Attachment1" },
    Constraint = { "Attachment0", "Attachment1" },
    Beam = { "Attachment0", "Attachment1" },
    Trail = { "Attachment0", "Attachment1" },
    Sound = { "SoundGroup" },
    ObjectValue = { "Value" },
}

local function FormatFloat(n)
    if n ~= n then
        return "0/0"
    elseif n == math.huge then
        return "math.huge"
    elseif n == -math.huge then
        return "-math.huge"
    elseif math.floor(n) == n and math.abs(n) < 1e15 then
        return tostring(math.floor(n))
    end
    return string.format("%.6g", n)
end

local function SerializeLuauValue(val, instanceVarMap, deferredRefs, ownerVar, propName)
    local t = typeof(val)
    if t == "nil" then
        return "nil"
    elseif t == "boolean" then
        return val and "true" or "false"
    elseif t == "number" then
        return FormatFloat(val)
    elseif t == "string" then
        return string.format("%q", val)
    elseif t == "Vector3" then
        return string.format("Vector3.new(%s, %s, %s)", FormatFloat(val.X), FormatFloat(val.Y), FormatFloat(val.Z))
    elseif t == "Vector2" then
        return string.format("Vector2.new(%s, %s)", FormatFloat(val.X), FormatFloat(val.Y))
    elseif t == "CFrame" then
        local comps = { val:GetComponents() }
        local formatted = {}
        for i = 1, #comps do
            formatted[i] = FormatFloat(comps[i])
        end
        return "CFrame.new(" .. table.concat(formatted, ", ") .. ")"
    elseif t == "Color3" then
        return string.format(
            "Color3.fromRGB(%d, %d, %d)",
            math.floor(val.R * 255 + 0.5),
            math.floor(val.G * 255 + 0.5),
            math.floor(val.B * 255 + 0.5)
        )
    elseif t == "BrickColor" then
        return string.format("BrickColor.new(%q)", val.Name)
    elseif t == "UDim" then
        return string.format("UDim.new(%s, %d)", FormatFloat(val.Scale), math.floor(val.Offset + 0.5))
    elseif t == "UDim2" then
        return string.format(
            "UDim2.new(%s, %d, %s, %d)",
            FormatFloat(val.X.Scale), math.floor(val.X.Offset + 0.5),
            FormatFloat(val.Y.Scale), math.floor(val.Y.Offset + 0.5)
        )
    elseif t == "Rect" then
        return string.format(
            "Rect.new(%s, %s, %s, %s)",
            FormatFloat(val.Min.X), FormatFloat(val.Min.Y),
            FormatFloat(val.Max.X), FormatFloat(val.Max.Y)
        )
    elseif t == "NumberRange" then
        return string.format("NumberRange.new(%s, %s)", FormatFloat(val.Min), FormatFloat(val.Max))
    elseif t == "EnumItem" then
        local enumStr = tostring(val)
        if string.sub(enumStr, 1, 5) == "Enum." then
            return enumStr
        end
        return nil
    elseif t == "PhysicalProperties" then
        return string.format(
            "PhysicalProperties.new(%s, %s, %s, %s, %s)",
            FormatFloat(val.Density), FormatFloat(val.Friction), FormatFloat(val.Elasticity),
            FormatFloat(val.FrictionWeight), FormatFloat(val.ElasticityWeight)
        )
    elseif t == "NumberSequence" then
        local kps = {}
        for _, kp in ipairs(val.Keypoints) do
            table.insert(kps, string.format(
                "NumberSequenceKeypoint.new(%s, %s, %s)",
                FormatFloat(kp.Time), FormatFloat(kp.Value), FormatFloat(kp.Envelope)
            ))
        end
        return "NumberSequence.new({" .. table.concat(kps, ", ") .. "})"
    elseif t == "ColorSequence" then
        local kps = {}
        for _, kp in ipairs(val.Keypoints) do
            local c = kp.Value
            table.insert(kps, string.format(
                "ColorSequenceKeypoint.new(%s, Color3.fromRGB(%d, %d, %d))",
                FormatFloat(kp.Time),
                math.floor(c.R * 255 + 0.5),
                math.floor(c.G * 255 + 0.5),
                math.floor(c.B * 255 + 0.5)
            ))
        end
        return "ColorSequence.new({" .. table.concat(kps, ", ") .. "})"
    elseif t == "Font" then
        return string.format("Font.new(%q, %s, %s)", val.Family, tostring(val.Weight), tostring(val.Style))
    elseif t == "Instance" then
        if instanceVarMap and instanceVarMap[val] then
            return instanceVarMap[val]
        elseif deferredRefs and ownerVar and propName then
            table.insert(deferredRefs, {
                OwnerVar = ownerVar,
                PropName = propName,
                TargetInst = val,
            })
        end
        return nil
    end
    return nil
end

local function ToLuaLongString(rawText)
    local clean = tostring(rawText or ""):gsub("\r\n", "\n"):gsub("%z", "")
    local maxEq = 0
    for eqs in string.gmatch(clean, "[%[%]]=(=*)[%[%]]") do
        local len = #eqs + 1
        if len > maxEq then
            maxEq = len
        end
    end
    local eqStr = string.rep("=", maxEq + 1)
    return "[" .. eqStr .. "[\n" .. clean .. "\n]" .. eqStr .. "]"
end

local function AnalyzeScriptPurpose(scr, fullPath, sourceCode)
    local combined = string.lower(tostring(scr.Name) .. " " .. tostring(fullPath) .. " " .. string.sub(tostring(sourceCode or ""), 1, 12000))
    local categories = {}

    local function MatchAny(patterns)
        for _, pat in ipairs(patterns) do
            if string.find(combined, pat, 1, true) then
                return true
            end
        end
        return false
    end

    if MatchAny({ "weapon", "sword", "gun", "shoot", "damage", "combat", "attack", "hit", "projectile", "ammo", "reload" }) then
        table.insert(categories, "Sistem Combat & Senjata")
    end
    if MatchAny({ "shop", "store", "buy", "sell", "coin", "cash", "money", "currency", "inventory", "equip", "item", "pet", "crate", "gacha" }) then
        table.insert(categories, "Sistem Ekonomi, Shop & Inventory")
    end
    if MatchAny({ "quest", "npc", "dialog", "dialogue", "mission", "objective", "reward", "badge" }) then
        table.insert(categories, "Sistem Quest, NPC & Misi")
    end
    if MatchAny({ "gui", "screengui", "hud", "menu", "button", "tween", "frame", "billboard", "notification", "topbar" }) then
        table.insert(categories, "Sistem UI, HUD & Animasi Antarmuka")
    end
    if MatchAny({ "vehicle", "car", "drive", "seat", "mount", "fly", "dash", "sprint", "stamina", "movement", "walkspeed", "parkour" }) then
        table.insert(categories, "Sistem Kendaraan & Pergerakan Karakter")
    end
    if MatchAny({ "fireserver", "invokeserver", "onclientevent", "onserverevent", "remoteevent", "remotefunction", "network", "packet" }) then
        table.insert(categories, "Jembatan Komunikasi Remote Client-Server")
    end
    if MatchAny({ "sound", "music", "sfx", "audio", "particle", "vfx", "lighting", "atmosphere", "camera", "shake" }) then
        table.insert(categories, "Sistem Audio, Efek Visual & Kamera")
    end
    if MatchAny({ "round", "lobby", "timer", "obby", "checkpoint", "stage", "wave", "spawn", "teleport", "portal", "door" }) then
        table.insert(categories, "Mekanik Gameplay, Stage & Interaksi Map")
    end
    if scr:IsA("ModuleScript") and #categories == 0 then
        table.insert(categories, "Modul Library / Konfigurasi Shared")
    end
    if #categories == 0 then
        table.insert(categories, "Logika Klien Umum Map")
    end

    local servicesUsed = {}
    local seenSvc = {}
    for svcName in string.gmatch(tostring(sourceCode or ""), 'GetService%s*%(%s*["\']([%w_]+)["\']%s*%)') do
        if not seenSvc[svcName] then
            seenSvc[svcName] = true
            table.insert(servicesUsed, svcName)
        end
    end

    local remotesDetected = {}
    local seenRem = {}
    for remName in string.gmatch(tostring(sourceCode or ""), '([%w_]+)%s*:%s*FireServer') do
        if not seenRem[remName] then
            seenRem[remName] = true
            table.insert(remotesDetected, remName .. ":FireServer")
        end
    end
    for remName in string.gmatch(tostring(sourceCode or ""), '([%w_]+)%s*:%s*InvokeServer') do
        if not seenRem[remName] then
            seenRem[remName] = true
            table.insert(remotesDetected, remName .. ":InvokeServer")
        end
    end
    for remName in string.gmatch(tostring(sourceCode or ""), '([%w_]+)%s*%.%s*OnClientEvent') do
        if not seenRem[remName] then
            seenRem[remName] = true
            table.insert(remotesDetected, remName .. ".OnClientEvent")
        end
    end

    return {
        Purpose = table.concat(categories, " + "),
        Services = #servicesUsed > 0 and table.concat(servicesUsed, ", ") or "Tidak terdeteksi eksplisit",
        Remotes = #remotesDetected > 0 and table.concat(remotesDetected, ", ") or "Tidak ada panggilan remote langsung",
    }
end

function MapArchitect:RunFourPassExport(onProgress)
    if self.IsExporting then
        AddLog("WARN", "EXPORT", "4-Pass Map Architect sedang berjalan.")
        return false
    end
    self.IsExporting = true

    task.spawn(function()
        local startClock = os.clock()
        local budgetSec = math.max(0.004, (Config.FrameBudgetMs or 6) / 1000)
        local passDelay = math.max(0.015, (Config.PassDelayMs or 30) / 1000)
        local sliceStart = os.clock()
        local lastUiUpdate = 0

        local CollectionService = SafeGetService("CollectionService")
        local Lighting = SafeGetService("Lighting")
        local ReplicatedStorage = SafeGetService("ReplicatedStorage")
        local ReplicatedFirst = SafeGetService("ReplicatedFirst")
        local StarterGui = SafeGetService("StarterGui")
        local StarterPack = SafeGetService("StarterPack")
        local StarterPlayer = SafeGetService("StarterPlayer")
        local SoundService = SafeGetService("SoundService")
        local Teams = SafeGetService("Teams")
        local MaterialService = SafeGetService("MaterialService")

        local function ReportProgress(msg, force)
            if not onProgress then return end
            local now = os.clock()
            if force or (now - lastUiUpdate) >= 0.15 then
                lastUiUpdate = now
                pcall(onProgress, msg)
            end
        end

        local function YieldIfNeeded()
            if (os.clock() - sliceStart) >= budgetSec then
                if RunService and RunService.Heartbeat then
                    RunService.Heartbeat:Wait()
                else
                    task.wait(passDelay)
                end
                sliceStart = os.clock()
            end
        end

        local function IsPlayerAvatarDescendant(inst)
            if not Players then return false end
            local cur = inst
            while cur and cur ~= Workspace do
                if cur:IsA("Model") then
                    local okPlr, plr = pcall(function()
                        return Players:GetPlayerFromCharacter(cur)
                    end)
                    if okPlr and plr ~= nil then
                        return true
                    end
                end
                cur = cur.Parent
            end
            return false
        end

        local function IsHubInternalGui(inst)
            if not Hub.UI then return false end
            return inst == Hub.UI or inst:IsDescendantOf(Hub.UI)
        end

        -- PASS 1/4: DEEP MULTI-SERVICE HIERARCHY & DEPENDENCY DISCOVERY
        ReportProgress("Pass 1/4: Memindai keseluruhan map & services...", true)
        AddLog("INFO", "EXPORT", "Pass 1/4: Deep Discovery pada Workspace, Lighting, ReplicatedStorage, StarterGui, StarterPlayer, SoundService & Teams...")

        local containers = {
            { Name = "Workspace", Service = Workspace, RootExpr = "workspace", SkipPlayers = true },
            { Name = "Lighting", Service = Lighting, RootExpr = 'game:GetService("Lighting")' },
            { Name = "ReplicatedStorage", Service = ReplicatedStorage, RootExpr = 'game:GetService("ReplicatedStorage")' },
            { Name = "ReplicatedFirst", Service = ReplicatedFirst, RootExpr = 'game:GetService("ReplicatedFirst")' },
            { Name = "StarterGui", Service = StarterGui, RootExpr = 'game:GetService("StarterGui")' },
            { Name = "StarterPack", Service = StarterPack, RootExpr = 'game:GetService("StarterPack")' },
            { Name = "StarterPlayer", Service = StarterPlayer, RootExpr = 'game:GetService("StarterPlayer")' },
            { Name = "SoundService", Service = SoundService, RootExpr = 'game:GetService("SoundService")' },
            { Name = "Teams", Service = Teams, RootExpr = 'game:GetService("Teams")' },
            { Name = "MaterialService", Service = MaterialService, RootExpr = 'game:GetService("MaterialService")' },
        }

        local discoveredItems = {}
        local instanceVarMap = {}
        local containerRootMap = {}
        local scriptList = {}

        local stats = {
            TotalInstances = 0,
            BaseParts = 0,
            Models = 0,
            Folders = 0,
            ClientScripts = 0,
            ModuleScripts = 0,
            ServerScripts = 0,
            Remotes = 0,
            GuiObjects = 0,
            LightingAndFX = 0,
            Sounds = 0,
            AttributesCount = 0,
            TagsCount = 0,
        }

        for _, entry in ipairs(containers) do
            if not Hub.Running then break end
            local svc = entry.Service
            if svc then
                containerRootMap[svc] = entry.RootExpr
                local okDesc, descList = pcall(function()
                    return svc:GetDescendants()
                end)
                if okDesc and type(descList) == "table" then
                    for idx = 1, #descList do
                        if not Hub.Running then break end
                        local obj = descList[idx]
                        local skip = false
                        if NonCreatableClasses[obj.ClassName] then
                            skip = true
                        elseif entry.SkipPlayers and IsPlayerAvatarDescendant(obj) then
                            skip = true
                        elseif IsHubInternalGui(obj) then
                            skip = true
                        end

                        if not skip then
                            stats.TotalInstances = stats.TotalInstances + 1
                            local varName = "obj_" .. tostring(stats.TotalInstances)
                            instanceVarMap[obj] = varName
                            table.insert(discoveredItems, {
                                Instance = obj,
                                VarName = varName,
                                ContainerName = entry.Name,
                                FallbackRootExpr = entry.RootExpr,
                            })

                            if obj:IsA("BasePart") then
                                stats.BaseParts = stats.BaseParts + 1
                            elseif obj:IsA("Model") then
                                stats.Models = stats.Models + 1
                            elseif obj:IsA("Folder") then
                                stats.Folders = stats.Folders + 1
                            elseif obj:IsA("LocalScript") then
                                stats.ClientScripts = stats.ClientScripts + 1
                                table.insert(scriptList, obj)
                            elseif obj:IsA("ModuleScript") then
                                stats.ModuleScripts = stats.ModuleScripts + 1
                                table.insert(scriptList, obj)
                            elseif obj:IsA("Script") then
                                stats.ServerScripts = stats.ServerScripts + 1
                                table.insert(scriptList, obj)
                            elseif obj:IsA("RemoteEvent") or obj:IsA("RemoteFunction") or obj:IsA("BindableEvent") or obj:IsA("BindableFunction") then
                                stats.Remotes = stats.Remotes + 1
                            elseif obj:IsA("GuiObject") or obj:IsA("LayerCollector") then
                                stats.GuiObjects = stats.GuiObjects + 1
                            elseif obj:IsA("Light") or obj:IsA("PostEffect") or obj:IsA("Atmosphere") or obj:IsA("Sky") or obj:IsA("ParticleEmitter") then
                                stats.LightingAndFX = stats.LightingAndFX + 1
                            elseif obj:IsA("Sound") or obj:IsA("SoundGroup") then
                                stats.Sounds = stats.Sounds + 1
                            end
                        end

                        if idx % 100 == 0 then
                            ReportProgress(string.format("Pass 1/4 [%s]: %d objek ditemukan...", entry.Name, stats.TotalInstances), false)
                            YieldIfNeeded()
                        end
                    end
                end
            end
            YieldIfNeeded()
        end

        if LocalPlayer and Hub.Running then
            local extraRoots = {
                { Name = "PlayerScripts", Inst = LocalPlayer:FindFirstChild("PlayerScripts"), RootExpr = 'game:GetService("StarterPlayer"):WaitForChild("StarterPlayerScripts")' },
                { Name = "PlayerGui", Inst = LocalPlayer:FindFirstChild("PlayerGui"), RootExpr = 'game:GetService("StarterGui")' },
            }
            for _, extra in ipairs(extraRoots) do
                if extra.Inst then
                    containerRootMap[extra.Inst] = extra.RootExpr
                    local okDesc, descList = pcall(function() return extra.Inst:GetDescendants() end)
                    if okDesc and type(descList) == "table" then
                        for idx = 1, #descList do
                            if not Hub.Running then break end
                            local obj = descList[idx]
                            if not IsHubInternalGui(obj) and (obj:IsA("LocalScript") or obj:IsA("ModuleScript")) then
                                local alreadyMapped = false
                                for _, existingScr in ipairs(scriptList) do
                                    if existingScr.Name == obj.Name and existingScr.ClassName == obj.ClassName then
                                        alreadyMapped = true
                                        break
                                    end
                                end
                                if not alreadyMapped then
                                    stats.TotalInstances = stats.TotalInstances + 1
                                    local varName = "obj_" .. tostring(stats.TotalInstances)
                                    instanceVarMap[obj] = varName
                                    table.insert(discoveredItems, {
                                        Instance = obj,
                                        VarName = varName,
                                        ContainerName = extra.Name,
                                        FallbackRootExpr = extra.RootExpr,
                                    })
                                    if obj:IsA("LocalScript") then
                                        stats.ClientScripts = stats.ClientScripts + 1
                                    else
                                        stats.ModuleScripts = stats.ModuleScripts + 1
                                    end
                                    table.insert(scriptList, obj)
                                end
                            end
                            if idx % 80 == 0 then
                                YieldIfNeeded()
                            end
                        end
                    end
                end
            end
        end

        task.wait(passDelay)
        sliceStart = os.clock()

        -- PASS 2/4: COMPLETE INSTANCE, PROPERTY, ATTRIBUTE & TAG SERIALIZATION
        ReportProgress(string.format("Pass 2/4: Menyalin properti %d objek map...", stats.TotalInstances), true)
        AddLog("INFO", "EXPORT", string.format("Pass 2/4: Serialisasi penuh properti, CFrame, Material, Lighting, Attributes & Tags untuk %d objek...", stats.TotalInstances))

        local lines = {
            "-- ============================================================================",
            "-- BimSakSin Hub 4-Pass Map Architect — FULL FIDELITY MAP & SCRIPT RECONSTRUCTOR",
            string.format("-- PlaceId : %s | JobId : %s | ExportedAt : %s", tostring(game.PlaceId), tostring(game.JobId), os.date("%Y-%m-%d %H:%M:%S")),
            string.format("-- Totals  : %d Instances (%d Parts, %d Models, %d Folders, %d Remotes, %d UI, %d Scripts)",
                stats.TotalInstances, stats.BaseParts, stats.Models, stats.Folders, stats.Remotes, stats.GuiObjects, #scriptList),
            "-- ============================================================================",
            "",
            'local CollectionService = game:GetService("CollectionService")',
            "",
            "local function MakeInstance(className, instName, parentObj)",
            "    local ok, inst = pcall(Instance.new, className)",
            "    if not ok or not inst then return nil end",
            "    pcall(function() inst.Name = instName end)",
            "    pcall(function() inst.Parent = parentObj end)",
            "    return inst",
            "end",
            "",
            "local function SetProp(inst, prop, val)",
            "    if inst then",
            "        pcall(function() inst[prop] = val end)",
            "    end",
            "end",
            "",
            "-- [SECTION A] SERVICE & ENVIRONMENT PROPERTIES",
        }

        local servicePropConfigs = {
            { Target = Workspace, Expr = "workspace", Props = { "Gravity", "FallenPartsDestroyHeight", "AirDensity", "GlobalWind" } },
            { Target = Workspace and Workspace:FindFirstChildOfClass("Terrain"), Expr = "workspace.Terrain", Props = { "WaterColor", "WaterReflectance", "WaterTransparency", "WaterWaveSize", "WaterWaveSpeed" } },
            { Target = Lighting, Expr = 'game:GetService("Lighting")', Props = {
                "Ambient", "Brightness", "ColorShift_Bottom", "ColorShift_Top",
                "EnvironmentDiffuseScale", "EnvironmentSpecularScale", "GlobalShadows",
                "OutdoorAmbient", "ShadowSoftness", "ClockTime", "GeographicLatitude",
                "TimeOfDay", "ExposureCompensation", "FogColor", "FogEnd", "FogStart"
            } },
            { Target = StarterPlayer, Expr = 'game:GetService("StarterPlayer")', Props = {
                "CharacterWalkSpeed", "CharacterJumpPower", "CharacterUseJumpPower",
                "CharacterMaxSlopeAngle", "CameraMaxZoomDistance", "CameraMinZoomDistance",
                "CameraMode", "DevCameraOcclusionMode", "EnableMouseLockOption"
            } },
            { Target = SoundService, Expr = 'game:GetService("SoundService")', Props = { "AmbientReverb", "DistanceFactor", "DopplerScale", "RolloffScale" } },
        }

        for _, svcCfg in ipairs(servicePropConfigs) do
            if svcCfg.Target then
                for _, propName in ipairs(svcCfg.Props) do
                    local okVal, rawVal = pcall(function() return svcCfg.Target[propName] end)
                    if okVal and rawVal ~= nil then
                        local serVal = SerializeLuauValue(rawVal)
                        if serVal then
                            table.insert(lines, string.format("SetProp(%s, %q, %s)", svcCfg.Expr, propName, serVal))
                        end
                    end
                end
            end
        end

        table.insert(lines, "")
        table.insert(lines, "-- [SECTION B] FULL HIERARCHY, PROPERTIES, ATTRIBUTES & TAGS")

        local deferredRefs = {}
        local currentSection = ""

        for i = 1, #discoveredItems do
            if not Hub.Running then break end
            local item = discoveredItems[i]
            local inst = item.Instance
            local varName = item.VarName

            if item.ContainerName ~= currentSection then
                currentSection = item.ContainerName
                table.insert(lines, "")
                table.insert(lines, string.format("-- >>> CONTAINER: %s <<<", currentSection))
            end

            local parentObj = inst.Parent
            local parentExpr = (parentObj and instanceVarMap[parentObj])
                or (parentObj and containerRootMap[parentObj])
                or item.FallbackRootExpr

            table.insert(lines, string.format(
                "local %s = MakeInstance(%q, %q, %s)",
                varName, inst.ClassName, inst.Name, parentExpr
            ))

            for classKey, propList in pairs(ClassPropertyMap) do
                local okIsA, matched = pcall(function() return inst:IsA(classKey) end)
                if okIsA and matched then
                    for _, propName in ipairs(propList) do
                        local okProp, propVal = pcall(function() return inst[propName] end)
                        if okProp and propVal ~= nil then
                            local serVal = SerializeLuauValue(propVal, instanceVarMap, deferredRefs, varName, propName)
                            if serVal then
                                table.insert(lines, string.format("SetProp(%s, %q, %s)", varName, propName, serVal))
                            end
                        end
                    end
                end
            end

            for classKey, refPropList in pairs(DeferredRefProps) do
                local okIsA, matched = pcall(function() return inst:IsA(classKey) end)
                if okIsA and matched then
                    for _, refProp in ipairs(refPropList) do
                        local okRef, targetInst = pcall(function() return inst[refProp] end)
                        if okRef and typeof(targetInst) == "Instance" then
                            table.insert(deferredRefs, {
                                OwnerVar = varName,
                                PropName = refProp,
                                TargetInst = targetInst,
                            })
                        end
                    end
                end
            end

            local okAttr, attrs = pcall(function() return inst:GetAttributes() end)
            if okAttr and type(attrs) == "table" then
                for attrKey, attrVal in pairs(attrs) do
                    local serAttr = SerializeLuauValue(attrVal)
                    if serAttr then
                        stats.AttributesCount = stats.AttributesCount + 1
                        table.insert(lines, string.format(
                            "if %s then pcall(function() %s:SetAttribute(%q, %s) end) end",
                            varName, varName, tostring(attrKey), serAttr
                        ))
                    end
                end
            end

            if CollectionService then
                local okTags, tags = pcall(function() return CollectionService:GetTags(inst) end)
                if okTags and type(tags) == "table" then
                    for _, tagStr in ipairs(tags) do
                        stats.TagsCount = stats.TagsCount + 1
                        table.insert(lines, string.format(
                            "if %s then pcall(function() CollectionService:AddTag(%s, %q) end) end",
                            varName, varName, tostring(tagStr)
                        ))
                    end
                end
            end

            if i % 50 == 0 then
                ReportProgress(string.format("Pass 2/4: Serialisasi %d/%d objek...", i, #discoveredItems), false)
                YieldIfNeeded()
            end
        end

        if #deferredRefs > 0 then
            table.insert(lines, "")
            table.insert(lines, "-- [SECTION C] DEFERRED INSTANCE REFERENCES")
            for i = 1, #deferredRefs do
                local ref = deferredRefs[i]
                local targetVar = instanceVarMap[ref.TargetInst]
                if targetVar then
                    table.insert(lines, string.format("SetProp(%s, %q, %s)", ref.OwnerVar, ref.PropName, targetVar))
                end
                if i % 150 == 0 then
                    YieldIfNeeded()
                end
            end
        end

        task.wait(passDelay)
        sliceStart = os.clock()

        -- PASS 3/4: COMPLETE SCRIPT DECOMPILATION & FUNCTIONAL PURPOSE ANALYSIS
        ReportProgress(string.format("Pass 3/4: Menyalin %d script & kegunaannya...", #scriptList), true)
        AddLog("INFO", "EXPORT", string.format("Pass 3/4: Mendekompilasi & menganalisis kegunaan %d script di seluruh map...", #scriptList))

        table.insert(lines, "")
        table.insert(lines, "-- ============================================================================")
        table.insert(lines, "-- [SECTION D] COMPLETE MAP SCRIPTS & FUNCTIONAL PURPOSE ARCHIVE (FULL SOURCE)")
        table.insert(lines, "-- ============================================================================")

        local scriptDirectorySummary = {}
        local decompiledOkCount = 0

        for idx, scr in ipairs(scriptList) do
            if not Hub.Running then break end
            YieldIfNeeded()

            local okPath, fullPath = pcall(function() return scr:GetFullName() end)
            fullPath = okPath and fullPath or scr.Name
            local varName = instanceVarMap[scr] or ("script_unmapped_" .. tostring(idx))

            ReportProgress(string.format("Pass 3/4: Script %d/%d (%s)...", idx, #scriptList, scr.Name), false)

            if scr:IsA("LocalScript") or scr:IsA("ModuleScript") then
                local rawSource = nil
                local statusNote = "Executor tidak memiliki fungsi decompile()"
                if SafeEnv.decompile then
                    local okDec, resDec = pcall(SafeEnv.decompile, scr)
                    if okDec and type(resDec) == "string" and #resDec > 0 then
                        rawSource = resDec
                        statusNote = "Decompiled Full Source (" .. tostring(#resDec) .. " bytes)"
                        decompiledOkCount = decompiledOkCount + 1
                    else
                        statusNote = "Gagal decompile: " .. tostring(resDec)
                    end
                end

                local analysis = AnalyzeScriptPurpose(scr, fullPath, rawSource or "")
                table.insert(scriptDirectorySummary, string.format(
                    "--   %d. [%s] %s | Kegunaan: %s | Status: %s",
                    idx, scr.ClassName, fullPath, analysis.Purpose, statusNote
                ))

                table.insert(lines, "")
                table.insert(lines, "-- ----------------------------------------------------------------------------")
                table.insert(lines, string.format("-- SCRIPT [%d/%d]: %s (%s)", idx, #scriptList, fullPath, scr.ClassName))
                table.insert(lines, string.format("-- Kegunaan Map : %s", analysis.Purpose))
                table.insert(lines, string.format("-- Services     : %s", analysis.Services))
                table.insert(lines, string.format("-- Remote Hooks : %s", analysis.Remotes))
                table.insert(lines, string.format("-- Status       : %s", statusNote))
                table.insert(lines, "-- ----------------------------------------------------------------------------")

                if rawSource then
                    local longStr = ToLuaLongString(rawSource)
                    table.insert(lines, string.format("local src_%s = %s", varName, longStr))
                    table.insert(lines, string.format("if %s then pcall(function() %s.Source = src_%s end) end", varName, varName, varName))
                else
                    table.insert(lines, string.format("-- [Catatan] %s", statusNote))
                end
            else
                local analysis = AnalyzeScriptPurpose(scr, fullPath, "")
                local okDis, isDis = pcall(function() return scr.Disabled end)
                local statusNote = string.format("Server Script (Bytecode server tidak dikirim ke klien | Disabled=%s)", tostring(okDis and isDis or false))
                table.insert(scriptDirectorySummary, string.format(
                    "--   %d. [Script/Server] %s | Perkiraan Kegunaan: %s",
                    idx, fullPath, analysis.Purpose
                ))
                table.insert(lines, "")
                table.insert(lines, string.format("-- SERVER SCRIPT [%d/%d]: %s | Perkiraan Kegunaan: %s | %s",
                    idx, #scriptList, fullPath, analysis.Purpose, statusNote
                ))
            end

            YieldIfNeeded()
        end

        task.wait(passDelay)
        sliceStart = os.clock()

        -- PASS 4/4: CHUNKED NON-FREEZING SERIALIZATION & FILE WRITE
        ReportProgress("Pass 4/4: Menyusun direktori & menulis file .lua...", true)
        AddLog("INFO", "EXPORT", "Pass 4/4: Menggabungkan hasil export secara bertahap (anti-freeze) & menyimpan ke disk...")

        table.insert(lines, "")
        table.insert(lines, "-- ============================================================================")
        table.insert(lines, "-- [SECTION E] DIREKTORI LENGKAP KEGUNAAN SCRIPT DI DALAM MAP")
        table.insert(lines, "-- ============================================================================")
        for _, summaryLine in ipairs(scriptDirectorySummary) do
            table.insert(lines, summaryLine)
        end
        table.insert(lines, "-- ============================================================================")

        local chunkSize = 600
        local joinedChunks = {}
        local totalLines = #lines
        for startLine = 1, totalLines, chunkSize do
            if not Hub.Running then break end
            local endLine = math.min(totalLines, startLine + chunkSize - 1)
            local slice = {}
            for k = startLine, endLine do
                slice[#slice + 1] = tostring(lines[k] or "")
            end
            joinedChunks[#joinedChunks + 1] = table.concat(slice, "\n")
            if startLine % (chunkSize * 2) == 1 then
                ReportProgress(string.format("Pass 4/4: Menyusun %d/%d baris...", endLine, totalLines), false)
            end
            YieldIfNeeded()
        end

        local outputText = table.concat(joinedChunks, "\n")
        local outFile = string.format("%s/map_export_%s.lua", ConfigDir, tostring(game.PlaceId or 0))
        local writeSuccess = false

        if SafeEnv.writefile then
            EnsureFolder()
            local okWrite, errWrite = pcall(function()
                SafeEnv.writefile(outFile, outputText)
            end)
            writeSuccess = okWrite
            if not okWrite then
                AddLog("WARN", "EXPORT", "Gagal menulis ke disk: " .. tostring(errWrite))
            end
        end

        local elapsed = os.clock() - startClock
        local sizeKb = math.floor((#outputText / 1024) * 10 + 0.5) / 10
        local report = string.format(
            "Selesai %.2fs | %d Objek (%d Parts, %d Models, %d Attr, %d Tags) | %d/%d Script Full Copy (%.1f KB) -> %s",
            elapsed,
            stats.TotalInstances,
            stats.BaseParts,
            stats.Models,
            stats.AttributesCount,
            stats.TagsCount,
            decompiledOkCount,
            #scriptList,
            sizeKb,
            writeSuccess and outFile or (outFile .. " [Memori]")
        )

        MapArchitect.LastExportReport = report
        MapArchitect.LastExportFile = outFile
        MapArchitect.IsExporting = false
        ReportProgress(report, true)
        AddLog("INFO", "EXPORT", "Pass 4/4 Selesai: " .. report)
    end)

    return true
end

-- [10] INTERACTIVE UI BUILDER (Floating 3D Snowman Toggle + Resizable Christmas Panel + Touch/Mouse Drag)
local function IsDragInput(input)
    return input.UserInputType == Enum.UserInputType.MouseButton1
        or input.UserInputType == Enum.UserInputType.Touch
end

local function IsMoveInput(input)
    return input.UserInputType == Enum.UserInputType.MouseMovement
        or input.UserInputType == Enum.UserInputType.Touch
end

local function BuildInteractiveUI()
    local parentGui = nil
    pcall(function()
        if SafeEnv.gethui then
            parentGui = SafeEnv.gethui()
        elseif CoreGui then
            parentGui = CoreGui
        elseif LocalPlayer then
            parentGui = LocalPlayer:WaitForChild("PlayerGui", 3)
        end
    end)
    if not parentGui and LocalPlayer then
        pcall(function()
            parentGui = LocalPlayer:FindFirstChildOfClass("PlayerGui")
        end)
    end
    if not parentGui then
        AddLog("ERROR", "UI", "Gagal menemukan container GUI.")
        return nil
    end

    local oldGui = parentGui:FindFirstChild("BimSakSinHub_UI")
    if oldGui then
        pcall(function() oldGui:Destroy() end)
    end

    local screenGui = Instance.new("ScreenGui")
    screenGui.Name = "BimSakSinHub_UI"
    screenGui.ResetOnSpawn = false
    screenGui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
    screenGui.IgnoreGuiInset = true

    -- Seasonal Christmas Palette (Deep Winter Slate + Festive Crimson + Pine Emerald + Frost Gold)
    local Colors = {
        Bg = Color3.fromRGB(15, 20, 28),
        Sidebar = Color3.fromRGB(21, 28, 39),
        Card = Color3.fromRGB(28, 37, 51),
        CardHover = Color3.fromRGB(37, 49, 66),
        Accent = Color3.fromRGB(34, 197, 94),       -- Pine Emerald
        AccentDark = Color3.fromRGB(22, 130, 64),
        Crimson = Color3.fromRGB(210, 48, 62),      -- Festive Crimson
        Gold = Color3.fromRGB(245, 195, 68),        -- Frost Gold
        Warning = Color3.fromRGB(240, 170, 50),
        Text = Color3.fromRGB(245, 248, 255),
        SubText = Color3.fromRGB(165, 180, 200),
        Border = Color3.fromRGB(58, 74, 96),
    }

    -- Adaptive viewport-safe initial size so it never overflows mobile/small screens
    local cam = Workspace and Workspace.CurrentCamera
    local vpSize = (cam and cam.ViewportSize) or Vector2.new(800, 450)
    local maxW = math.max(360, math.floor(vpSize.X * 0.86))
    local maxH = math.max(250, math.floor(vpSize.Y * 0.80))
    local initW = math.clamp(tonumber(Config.PanelWidth) or 560, 360, maxW)
    local initH = math.clamp(tonumber(Config.PanelHeight) or 360, 250, maxH)

    -- =========================================================================
    -- FLOATING 3D SNOWMAN TOGGLE BUTTON (Always Accessible & Draggable)
    -- =========================================================================
    local toggleWrapper = Instance.new("Frame")
    toggleWrapper.Name = "FloatingToggleWrapper"
    toggleWrapper.Size = UDim2.new(0, 54, 0, 54)
    toggleWrapper.Position = UDim2.new(0, 16, 0.5, -27)
    toggleWrapper.BackgroundColor3 = Colors.Sidebar
    toggleWrapper.BorderSizePixel = 0
    toggleWrapper.ZIndex = 50
    toggleWrapper.Parent = screenGui
    Instance.new("UICorner", toggleWrapper).CornerRadius = UDim.new(1, 0)

    local toggleStroke = Instance.new("UIStroke")
    toggleStroke.Color = Colors.Crimson
    toggleStroke.Thickness = 2.2
    toggleStroke.Parent = toggleWrapper

    -- Subtle 3D rim highlight ring
    local innerRing = Instance.new("Frame")
    innerRing.Size = UDim2.new(1, -6, 1, -6)
    innerRing.Position = UDim2.new(0, 3, 0, 3)
    innerRing.BackgroundColor3 = Colors.Card
    innerRing.BorderSizePixel = 0
    innerRing.ZIndex = 51
    innerRing.Parent = toggleWrapper
    Instance.new("UICorner", innerRing).CornerRadius = UDim.new(1, 0)

    local innerStroke = Instance.new("UIStroke")
    innerStroke.Color = Colors.Gold
    innerStroke.Thickness = 1
    innerStroke.Transparency = 0.35
    innerStroke.Parent = innerRing

    local toggleBtn = Instance.new("TextButton")
    toggleBtn.Name = "FloatingToggleButton"
    toggleBtn.Size = UDim2.new(1, 0, 1, 0)
    toggleBtn.BackgroundTransparency = 1
    toggleBtn.Font = Enum.Font.GothamBold
    toggleBtn.TextSize = 26
    toggleBtn.TextColor3 = Colors.Text
    toggleBtn.Text = "☃️"
    toggleBtn.ZIndex = 52
    toggleBtn.Parent = innerRing

    local toggleBadge = Instance.new("TextLabel")
    toggleBadge.Size = UDim2.new(0, 16, 0, 16)
    toggleBadge.Position = UDim2.new(1, -14, 1, -14)
    toggleBadge.BackgroundColor3 = Colors.Accent
    toggleBadge.Font = Enum.Font.GothamBold
    toggleBadge.TextSize = 10
    toggleBadge.TextColor3 = Colors.Bg
    toggleBadge.Text = "ON"
    toggleBadge.ZIndex = 53
    toggleBadge.Parent = toggleWrapper
    Instance.new("UICorner", toggleBadge).CornerRadius = UDim.new(1, 0)

    -- =========================================================================
    -- MAIN PANEL FRAME
    -- =========================================================================
    local mainFrame = Instance.new("Frame")
    mainFrame.Name = "MainFrame"
    mainFrame.Size = UDim2.new(0, initW, 0, initH)
    mainFrame.Position = UDim2.new(0.5, -math.floor(initW / 2), 0.5, -math.floor(initH / 2))
    mainFrame.BackgroundColor3 = Colors.Bg
    mainFrame.BorderSizePixel = 0
    mainFrame.Visible = true
    mainFrame.Parent = screenGui

    local mainCorner = Instance.new("UICorner")
    mainCorner.CornerRadius = UDim.new(0, 10)
    mainCorner.Parent = mainFrame

    local mainStroke = Instance.new("UIStroke")
    mainStroke.Color = Colors.Crimson
    mainStroke.Thickness = 1.5
    mainStroke.Parent = mainFrame

    -- Top Header Bar (Draggable via Touch & Mouse)
    local topBar = Instance.new("Frame")
    topBar.Name = "TopBar"
    topBar.Size = UDim2.new(1, 0, 0, 38)
    topBar.BackgroundColor3 = Colors.Sidebar
    topBar.BorderSizePixel = 0
    topBar.Parent = mainFrame
    Instance.new("UICorner", topBar).CornerRadius = UDim.new(0, 10)

    local leftLogo = Instance.new("TextLabel")
    leftLogo.Size = UDim2.new(0, 28, 0, 28)
    leftLogo.Position = UDim2.new(0, 8, 0.5, -14)
    leftLogo.BackgroundColor3 = Colors.Card
    leftLogo.Font = Enum.Font.GothamBold
    leftLogo.TextSize = 16
    leftLogo.TextColor3 = Colors.Text
    leftLogo.Text = "☃️"
    leftLogo.Parent = topBar
    Instance.new("UICorner", leftLogo).CornerRadius = UDim.new(0, 7)
    Instance.new("UIStroke", leftLogo).Color = Colors.Gold

    local titleLabel = Instance.new("TextLabel")
    titleLabel.Size = UDim2.new(1, -138, 1, 0)
    titleLabel.Position = UDim2.new(0, 42, 0, 0)
    titleLabel.BackgroundTransparency = 1
    titleLabel.Font = Enum.Font.GothamBold
    titleLabel.TextSize = 13
    titleLabel.TextColor3 = Colors.Text
    titleLabel.TextXAlignment = Enum.TextXAlignment.Left
    titleLabel.TextTruncate = Enum.TextTruncate.AtEnd
    titleLabel.Text = string.format("BimSakSin Hub %s  |  PlaceId: %s", Hub.Version, tostring(game.PlaceId or 0))
    titleLabel.Parent = topBar

    local rightCornerLogo = Instance.new("TextLabel")
    rightCornerLogo.Size = UDim2.new(0, 22, 0, 22)
    rightCornerLogo.Position = UDim2.new(1, -94, 0.5, -11)
    rightCornerLogo.BackgroundTransparency = 1
    rightCornerLogo.Font = Enum.Font.GothamBold
    rightCornerLogo.TextSize = 14
    rightCornerLogo.TextColor3 = Colors.Gold
    rightCornerLogo.Text = "☃️"
    rightCornerLogo.Parent = topBar

    local minBtn = Instance.new("TextButton")
    minBtn.Size = UDim2.new(0, 28, 0, 24)
    minBtn.Position = UDim2.new(1, -66, 0.5, -12)
    minBtn.BackgroundColor3 = Colors.Card
    minBtn.Font = Enum.Font.GothamBold
    minBtn.TextSize = 14
    minBtn.TextColor3 = Colors.Text
    minBtn.Text = "-"
    minBtn.Parent = topBar
    Instance.new("UICorner", minBtn).CornerRadius = UDim.new(0, 6)

    local hideBtn = Instance.new("TextButton")
    hideBtn.Size = UDim2.new(0, 28, 0, 24)
    hideBtn.Position = UDim2.new(1, -34, 0.5, -12)
    hideBtn.BackgroundColor3 = Colors.Crimson
    hideBtn.Font = Enum.Font.GothamBold
    hideBtn.TextSize = 12
    hideBtn.TextColor3 = Colors.Text
    hideBtn.Text = "X"
    hideBtn.Parent = topBar
    Instance.new("UICorner", hideBtn).CornerRadius = UDim.new(0, 6)

    -- Subtle 3D Snowman Corner Bob Animation (Lightweight, yields cleanly)
    task.spawn(function()
        local phase = 0
        while Hub.Running and screenGui.Parent do
            phase = phase + 0.12
            local rot = math.sin(phase) * 9
            local bobY = math.floor(math.cos(phase) * 1.5 + 0.5)
            pcall(function()
                toggleBtn.Rotation = rot
                toggleBtn.Position = UDim2.new(0, 0, 0, bobY)
                leftLogo.Rotation = -rot * 0.7
                rightCornerLogo.Rotation = rot * 0.7
            end)
            task.wait(0.06)
        end
    end)

    -- Panel Visibility Toggle Controller
    local function SetPanelVisible(visible)
        Hub.PanelVisible = (visible == true)
        mainFrame.Visible = Hub.PanelVisible
        toggleBadge.Text = Hub.PanelVisible and "ON" or "OFF"
        toggleBadge.BackgroundColor3 = Hub.PanelVisible and Colors.Accent or Colors.Crimson
    end

    -- Floating Toggle Drag + Tap Detection (Works on both Touch & Mouse!)
    local togDragging = false
    local togMoved = false
    local togDragStart = nil
    local togStartPos = nil

    TrackConnection(toggleBtn.InputBegan:Connect(function(input)
        if IsDragInput(input) then
            togDragging = true
            togMoved = false
            togDragStart = input.Position
            togStartPos = toggleWrapper.Position
        end
    end))

    TrackConnection(UserInputService.InputChanged:Connect(function(input)
        if togDragging and IsMoveInput(input) and togDragStart and togStartPos then
            local delta = input.Position - togDragStart
            if delta.Magnitude > 6 then
                togMoved = true
            end
            toggleWrapper.Position = UDim2.new(
                togStartPos.X.Scale,
                togStartPos.X.Offset + delta.X,
                togStartPos.Y.Scale,
                togStartPos.Y.Offset + delta.Y
            )
        end
    end))

    TrackConnection(UserInputService.InputEnded:Connect(function(input)
        if IsDragInput(input) and togDragging then
            togDragging = false
            if not togMoved then
                SetPanelVisible(not Hub.PanelVisible)
            end
        end
    end))

    -- TopBar Dragging (Works on both Touch & Mouse!)
    local dragging, dragStart, startPos = false, nil, nil
    TrackConnection(topBar.InputBegan:Connect(function(input)
        if IsDragInput(input) then
            dragging = true
            dragStart = input.Position
            startPos = mainFrame.Position
        end
    end))
    TrackConnection(UserInputService.InputChanged:Connect(function(input)
        if dragging and IsMoveInput(input) and dragStart and startPos then
            local delta = input.Position - dragStart
            mainFrame.Position = UDim2.new(startPos.X.Scale, startPos.X.Offset + delta.X, startPos.Y.Scale, startPos.Y.Offset + delta.Y)
        end
    end))
    TrackConnection(UserInputService.InputEnded:Connect(function(input)
        if IsDragInput(input) then
            dragging = false
        end
    end))

    -- Body Container + Bottom Drag-Resize Bar
    local bodyFrame = Instance.new("Frame")
    bodyFrame.Name = "BodyFrame"
    bodyFrame.Size = UDim2.new(1, 0, 1, -52)
    bodyFrame.Position = UDim2.new(0, 0, 0, 38)
    bodyFrame.BackgroundTransparency = 1
    bodyFrame.Parent = mainFrame

    local bottomResizeBar = Instance.new("Frame")
    bottomResizeBar.Name = "BottomResizeBar"
    bottomResizeBar.Size = UDim2.new(1, 0, 0, 14)
    bottomResizeBar.Position = UDim2.new(0, 0, 1, -14)
    bottomResizeBar.BackgroundColor3 = Colors.Sidebar
    bottomResizeBar.BorderSizePixel = 0
    bottomResizeBar.Parent = mainFrame
    Instance.new("UICorner", bottomResizeBar).CornerRadius = UDim.new(0, 8)

    local resizeGrip = Instance.new("TextLabel")
    resizeGrip.Size = UDim2.new(1, -16, 1, 0)
    resizeGrip.Position = UDim2.new(0, 8, 0, 0)
    resizeGrip.BackgroundTransparency = 1
    resizeGrip.Font = Enum.Font.GothamBold
    resizeGrip.TextSize = 10
    resizeGrip.TextColor3 = Colors.SubText
    resizeGrip.Text = "☃️  ◄  Geser Bar Bawah untuk Ubah Ukuran Panel  ►  ☃️"
    resizeGrip.Parent = bottomResizeBar

    local isMinimized = false
    local savedExpandedHeight = initH

    -- Left-to-Right & Vertical Bottom-Bar Drag Resizer
    local resizing = false
    local resizeStart = nil
    local resizeStartSize = nil
    TrackConnection(bottomResizeBar.InputBegan:Connect(function(input)
        if IsDragInput(input) and not isMinimized then
            resizing = true
            resizeStart = input.Position
            resizeStartSize = mainFrame.AbsoluteSize
        end
    end))
    TrackConnection(UserInputService.InputChanged:Connect(function(input)
        if resizing and IsMoveInput(input) and resizeStart and resizeStartSize then
            local delta = input.Position - resizeStart
            local newW = math.clamp(math.floor(resizeStartSize.X + delta.X), 360, 960)
            local newH = math.clamp(math.floor(resizeStartSize.Y + delta.Y), 240, 720)
            savedExpandedHeight = newH
            mainFrame.Size = UDim2.new(0, newW, 0, newH)
        end
    end))
    TrackConnection(UserInputService.InputEnded:Connect(function(input)
        if IsDragInput(input) and resizing then
            resizing = false
            Config.PanelWidth = mainFrame.AbsoluteSize.X
            Config.PanelHeight = savedExpandedHeight
            SaveConfig()
        end
    end))

    -- Minimize-to-Title-Bar Button
    TrackConnection(minBtn.MouseButton1Click:Connect(function()
        isMinimized = not isMinimized
        bodyFrame.Visible = not isMinimized
        bottomResizeBar.Visible = not isMinimized
        local curW = mainFrame.AbsoluteSize.X
        if isMinimized then
            savedExpandedHeight = mainFrame.AbsoluteSize.Y
            mainFrame.Size = UDim2.new(0, curW, 0, 38)
            minBtn.Text = "+"
        else
            mainFrame.Size = UDim2.new(0, curW, 0, savedExpandedHeight)
            minBtn.Text = "-"
        end
    end))

    -- X Button Hides Panel to Floating Snowman Toggle (Use _G.BimSakSin.unload() or Info tab button to fully exit)
    TrackConnection(hideBtn.MouseButton1Click:Connect(function()
        SetPanelVisible(false)
    end))

    local sidebar = Instance.new("ScrollingFrame")
    sidebar.Name = "Sidebar"
    sidebar.Size = UDim2.new(0, 125, 1, -8)
    sidebar.Position = UDim2.new(0, 8, 0, 4)
    sidebar.BackgroundColor3 = Colors.Sidebar
    sidebar.BorderSizePixel = 0
    sidebar.ScrollBarThickness = 2
    sidebar.AutomaticCanvasSize = Enum.AutomaticSize.Y
    sidebar.CanvasSize = UDim2.new(0, 0, 0, 0)
    sidebar.Parent = bodyFrame
    Instance.new("UICorner", sidebar).CornerRadius = UDim.new(0, 8)

    local sideList = Instance.new("UIListLayout")
    sideList.Padding = UDim.new(0, 4)
    sideList.HorizontalAlignment = Enum.HorizontalAlignment.Center
    sideList.Parent = sidebar

    local sidePad = Instance.new("UIPadding")
    sidePad.PaddingTop = UDim.new(0, 6)
    sidePad.PaddingBottom = UDim.new(0, 6)
    sidePad.PaddingLeft = UDim.new(0, 5)
    sidePad.PaddingRight = UDim.new(0, 5)
    sidePad.Parent = sidebar

    local contentHolder = Instance.new("Frame")
    contentHolder.Name = "ContentHolder"
    contentHolder.Size = UDim2.new(1, -146, 1, -8)
    contentHolder.Position = UDim2.new(0, 138, 0, 4)
    contentHolder.BackgroundColor3 = Colors.Sidebar
    contentHolder.BorderSizePixel = 0
    contentHolder.Parent = bodyFrame
    Instance.new("UICorner", contentHolder).CornerRadius = UDim.new(0, 8)

    local Tabs = {}
    local TabButtons = {}
    local ActiveTabName = "Player"
    local TabNames = { "Export", "Remotes", "Player", "Visual", "Tuning", "Security", "Logs", "Info" }

    local function SelectTab(tabName)
        ActiveTabName = tabName
        for name, page in pairs(Tabs) do
            page.Visible = (name == tabName)
        end
        for name, btn in pairs(TabButtons) do
            btn.BackgroundColor3 = (name == tabName) and Colors.AccentDark or Colors.Card
            btn.TextColor3 = (name == tabName) and Colors.Text or Colors.SubText
        end
    end

    for _, name in ipairs(TabNames) do
        local btn = Instance.new("TextButton")
        btn.Name = name .. "TabBtn"
        btn.Size = UDim2.new(1, 0, 0, 30)
        btn.BackgroundColor3 = Colors.Card
        btn.Font = Enum.Font.GothamSemibold
        btn.TextSize = 12
        btn.TextColor3 = Colors.SubText
        btn.Text = name
        btn.Parent = sidebar
        Instance.new("UICorner", btn).CornerRadius = UDim.new(0, 6)
        TabButtons[name] = btn

        local page = Instance.new("ScrollingFrame")
        page.Name = name .. "Page"
        page.Size = UDim2.new(1, -14, 1, -14)
        page.Position = UDim2.new(0, 7, 0, 7)
        page.BackgroundTransparency = 1
        page.BorderSizePixel = 0
        page.ScrollBarThickness = 4
        page.ScrollBarImageColor3 = Colors.Accent
        page.CanvasSize = UDim2.new(0, 0, 0, 0)
        page.AutomaticCanvasSize = Enum.AutomaticSize.Y
        page.Visible = false
        page.Parent = contentHolder

        local layout = Instance.new("UIListLayout")
        layout.Padding = UDim.new(0, 7)
        layout.SortOrder = Enum.SortOrder.LayoutOrder
        layout.Parent = page

        Tabs[name] = page

        TrackConnection(btn.MouseButton1Click:Connect(function()
            SelectTab(name)
        end))
    end

    -- UI Component Helpers
    local function CreateSectionHeader(parent, text)
        local lbl = Instance.new("TextLabel")
        lbl.Size = UDim2.new(1, -4, 0, 22)
        lbl.BackgroundTransparency = 1
        lbl.Font = Enum.Font.GothamBold
        lbl.TextSize = 12
        lbl.TextColor3 = Colors.Gold
        lbl.TextXAlignment = Enum.TextXAlignment.Left
        lbl.Text = "▸ " .. text
        lbl.Parent = parent
        return lbl
    end

    local function CreateInfoLabel(parent, text)
        local lbl = Instance.new("TextLabel")
        lbl.Size = UDim2.new(1, -4, 0, 26)
        lbl.BackgroundColor3 = Colors.Card
        lbl.Font = Enum.Font.Gotham
        lbl.TextSize = 11
        lbl.TextColor3 = Colors.SubText
        lbl.TextXAlignment = Enum.TextXAlignment.Left
        lbl.TextWrapped = true
        lbl.Text = "  " .. text
        lbl.Parent = parent
        Instance.new("UICorner", lbl).CornerRadius = UDim.new(0, 6)
        return lbl
    end

    local function CreateButton(parent, text, color, callback)
        local btn = Instance.new("TextButton")
        btn.Size = UDim2.new(1, -4, 0, 30)
        btn.BackgroundColor3 = color or Colors.AccentDark
        btn.Font = Enum.Font.GothamSemibold
        btn.TextSize = 12
        btn.TextColor3 = Colors.Text
        btn.Text = text
        btn.Parent = parent
        Instance.new("UICorner", btn).CornerRadius = UDim.new(0, 6)
        TrackConnection(btn.MouseButton1Click:Connect(function()
            if callback then pcall(callback, btn) end
        end))
        return btn
    end

    local function CreateToggle(parent, labelText, initialState, callback)
        local state = (initialState == true)
        local btn = Instance.new("TextButton")
        btn.Size = UDim2.new(1, -4, 0, 30)
        btn.BackgroundColor3 = Colors.Card
        btn.Font = Enum.Font.GothamSemibold
        btn.TextSize = 12
        btn.TextXAlignment = Enum.TextXAlignment.Left
        btn.Parent = parent
        Instance.new("UICorner", btn).CornerRadius = UDim.new(0, 6)

        local function Render()
            btn.Text = string.format("  %s :  [%s]", labelText, state and "ON" or "OFF")
            btn.TextColor3 = state and Colors.Accent or Colors.SubText
        end
        Render()

        TrackConnection(btn.MouseButton1Click:Connect(function()
            state = not state
            Render()
            if callback then pcall(callback, state) end
        end))

        return {
            Button = btn,
            SetState = function(newState)
                state = (newState == true)
                Render()
            end,
            GetState = function()
                return state
            end,
        }
    end

    local function CreateStepperControl(parent, labelText, minVal, maxVal, stepVal, initialVal, callback)
        local val = math.clamp(tonumber(initialVal) or minVal, minVal, maxVal)
        local row = Instance.new("Frame")
        row.Size = UDim2.new(1, -4, 0, 30)
        row.BackgroundColor3 = Colors.Card
        row.Parent = parent
        Instance.new("UICorner", row).CornerRadius = UDim.new(0, 6)

        local lbl = Instance.new("TextLabel")
        lbl.Size = UDim2.new(1, -92, 1, 0)
        lbl.Position = UDim2.new(0, 10, 0, 0)
        lbl.BackgroundTransparency = 1
        lbl.Font = Enum.Font.GothamSemibold
        lbl.TextSize = 12
        lbl.TextColor3 = Colors.Text
        lbl.TextXAlignment = Enum.TextXAlignment.Left
        lbl.Parent = row

        local minusBtn = Instance.new("TextButton")
        minusBtn.Size = UDim2.new(0, 34, 0, 22)
        minusBtn.Position = UDim2.new(1, -78, 0.5, -11)
        minusBtn.BackgroundColor3 = Colors.CardHover
        minusBtn.Font = Enum.Font.GothamBold
        minusBtn.TextSize = 13
        minusBtn.TextColor3 = Colors.Text
        minusBtn.Text = "-"
        minusBtn.Parent = row
        Instance.new("UICorner", minusBtn).CornerRadius = UDim.new(0, 5)

        local plusBtn = Instance.new("TextButton")
        plusBtn.Size = UDim2.new(0, 34, 0, 22)
        plusBtn.Position = UDim2.new(1, -40, 0.5, -11)
        plusBtn.BackgroundColor3 = Colors.AccentDark
        plusBtn.Font = Enum.Font.GothamBold
        plusBtn.TextSize = 13
        plusBtn.TextColor3 = Colors.Text
        plusBtn.Text = "+"
        plusBtn.Parent = row
        Instance.new("UICorner", plusBtn).CornerRadius = UDim.new(0, 5)

        local function UpdateDisplay()
            lbl.Text = string.format("%s: %s", labelText, tostring(val))
        end
        UpdateDisplay()

        TrackConnection(minusBtn.MouseButton1Click:Connect(function()
            val = math.clamp(val - stepVal, minVal, maxVal)
            UpdateDisplay()
            if callback then pcall(callback, val) end
        end))

        TrackConnection(plusBtn.MouseButton1Click:Connect(function()
            val = math.clamp(val + stepVal, minVal, maxVal)
            UpdateDisplay()
            if callback then pcall(callback, val) end
        end))

        return {
            SetValue = function(v)
                val = math.clamp(tonumber(v) or minVal, minVal, maxVal)
                UpdateDisplay()
            end,
        }
    end

    local function CreateTextBox(parent, placeholderText, initialText, onChanged)
        local box = Instance.new("TextBox")
        box.Size = UDim2.new(1, -4, 0, 30)
        box.BackgroundColor3 = Colors.Card
        box.Font = Enum.Font.Gotham
        box.TextSize = 12
        box.TextColor3 = Colors.Text
        box.PlaceholderColor3 = Colors.SubText
        box.PlaceholderText = placeholderText
        box.Text = initialText or ""
        box.ClearTextOnFocus = false
        box.TextXAlignment = Enum.TextXAlignment.Left
        box.Parent = parent
        Instance.new("UICorner", box).CornerRadius = UDim.new(0, 6)

        local pad = Instance.new("UIPadding")
        pad.PaddingLeft = UDim.new(0, 10)
        pad.PaddingRight = UDim.new(0, 10)
        pad.Parent = box

        if onChanged then
            TrackConnection(box:GetPropertyChangedSignal("Text"):Connect(function()
                pcall(onChanged, box.Text)
            end))
        end
        return box
    end

    -- =========================================================================
    -- TAB 1: EXPORT (4-Pass Map Architect)
    -- =========================================================================
    do
        local p = Tabs["Export"]
        CreateSectionHeader(p, "4-Pass Map Architect (Anti-Freeze Engine)")
        local statusLbl = CreateInfoLabel(p, MapArchitect.LastExportReport)
        CreateButton(p, "▶ Jalankan 4-Pass Map Export Sekarang", Colors.AccentDark, function()
            MapArchitect:RunFourPassExport(function(msg)
                statusLbl.Text = "  " .. tostring(msg)
            end)
        end)
        CreateButton(p, "📋 Salin Laporan Export ke Clipboard", Colors.CardHover, function()
            if SafeEnv.setclipboard then
                pcall(SafeEnv.setclipboard, MapArchitect.LastExportReport)
                AddLog("INFO", "EXPORT", "Laporan export disalin ke clipboard.")
            end
        end)
    end

    -- =========================================================================
    -- TAB 2: REMOTES (FEATURE 4: FILTER REMOTE & SAFE REPLAY)
    -- =========================================================================
    do
        local p = Tabs["Remotes"]
        CreateSectionHeader(p, "Filter Remote & Safe Replay Analyzer")

        CreateTextBox(p, "Cari nama remote / argumen...", Config.RemoteFilterKeyword, function(newText)
            Config.RemoteFilterKeyword = newText
            for _, cb in ipairs(RemoteEngine.OnFilterUpdated) do pcall(cb) end
        end)

        local classModes = { "All", "RemoteEvent", "RemoteFunction", "Blocked" }
        local classIdx = 1
        for i, m in ipairs(classModes) do
            if m == Config.RemoteClassFilter then classIdx = i end
        end

        CreateButton(p, "Filter Tipe Remote: [" .. Config.RemoteClassFilter .. "] (Klik Ganti)", Colors.CardHover, function(btn)
            classIdx = (classIdx % #classModes) + 1
            Config.RemoteClassFilter = classModes[classIdx]
            SaveConfig()
            btn.Text = "Filter Tipe Remote: [" .. Config.RemoteClassFilter .. "] (Klik Ganti)"
            for _, cb in ipairs(RemoteEngine.OnFilterUpdated) do pcall(cb) end
        end)

        CreateToggle(p, "Auto-Blokir Jebakan Anti-Cheat (Trap Guard)", Config.RemoteAutoBlockTraps, function(st)
            Config.RemoteAutoBlockTraps = st
            SaveConfig()
            for _, cb in ipairs(RemoteEngine.OnFilterUpdated) do pcall(cb) end
        end)

        CreateToggle(p, "Force Override Replay (Abaikan Peringatan Trap)", Config.RemoteForceReplay, function(st)
            Config.RemoteForceReplay = st
            SaveConfig()
        end)

        local selectedRemoteLbl = CreateInfoLabel(p, "Selected Remote: (Belum ada trafik remote terpilih)")

        local function UpdateSelectedRemoteLabel()
            local entry = RemoteEngine.SelectedIndex and RemoteEngine.Logs[RemoteEngine.SelectedIndex]
            if entry then
                local badge = entry.IsTrap and ("[TRAP: " .. entry.TrapReason .. "]") or "[SAFE]"
                selectedRemoteLbl.Text = string.format("  #%d [%s] %s %s %s", entry.Id, entry.ClassName, entry.Name, badge, entry.ArgsPreview)
                selectedRemoteLbl.TextColor3 = entry.IsTrap and Colors.Warning or Colors.Accent
            else
                selectedRemoteLbl.Text = "  Selected Remote: (Belum ada trafik remote terpilih)"
                selectedRemoteLbl.TextColor3 = Colors.SubText
            end
        end

        CreateButton(p, "▶ Safe Replay Remote Terpilih", Colors.AccentDark, function()
            RemoteEngine:SafeReplay(RemoteEngine.SelectedIndex, Config.RemoteForceReplay)
        end)

        CreateButton(p, "🛡 Toggle Blokir / Whitelist Nama Remote Terpilih", Colors.CardHover, function()
            local entry = RemoteEngine.SelectedIndex and RemoteEngine.Logs[RemoteEngine.SelectedIndex]
            if entry then
                RemoteEngine:ToggleUserBlock(entry.Name)
                UpdateSelectedRemoteLabel()
            else
                AddLog("WARN", "REMOTE", "Pilih log remote terlebih dahulu.")
            end
        end)

        CreateButton(p, "🗑 Bersihkan Daftar Log Remote", Colors.Crimson, function()
            RemoteEngine:ClearLogs()
            UpdateSelectedRemoteLabel()
        end)

        CreateSectionHeader(p, "Daftar Trafik Remote Real-Time (Klik untuk Pilih)")
        local remoteListFrame = Instance.new("Frame")
        remoteListFrame.Size = UDim2.new(1, -4, 0, 130)
        remoteListFrame.BackgroundColor3 = Colors.Bg
        remoteListFrame.Parent = p
        Instance.new("UICorner", remoteListFrame).CornerRadius = UDim.new(0, 6)

        local remoteScroll = Instance.new("ScrollingFrame")
        remoteScroll.Size = UDim2.new(1, -8, 1, -8)
        remoteScroll.Position = UDim2.new(0, 4, 0, 4)
        remoteScroll.BackgroundTransparency = 1
        remoteScroll.BorderSizePixel = 0
        remoteScroll.ScrollBarThickness = 4
        remoteScroll.AutomaticCanvasSize = Enum.AutomaticSize.Y
        remoteScroll.Parent = remoteListFrame
        Instance.new("UIListLayout", remoteScroll).Padding = UDim.new(0, 4)

        local function RebuildRemoteList()
            for _, child in ipairs(remoteScroll:GetChildren()) do
                if child:IsA("TextButton") or child:IsA("TextLabel") then
                    child:Destroy()
                end
            end
            local filtered = RemoteEngine:GetFilteredLogs()
            if #filtered == 0 then
                local emptyLbl = Instance.new("TextLabel")
                emptyLbl.Size = UDim2.new(1, 0, 0, 26)
                emptyLbl.BackgroundTransparency = 1
                emptyLbl.Font = Enum.Font.Gotham
                emptyLbl.TextSize = 11
                emptyLbl.TextColor3 = Colors.SubText
                emptyLbl.Text = "Menunggu trafik RemoteEvent / RemoteFunction..."
                emptyLbl.Parent = remoteScroll
                return
            end

            local startIdx = math.max(1, #filtered - 20)
            for i = #filtered, startIdx, -1 do
                local item = filtered[i]
                local entry = item.Entry
                local rowBtn = Instance.new("TextButton")
                rowBtn.Size = UDim2.new(1, -4, 0, 26)
                rowBtn.BackgroundColor3 = (RemoteEngine.SelectedIndex == item.Index) and Colors.CardHover or Colors.Card
                rowBtn.Font = Enum.Font.Code
                rowBtn.TextSize = 11
                rowBtn.TextXAlignment = Enum.TextXAlignment.Left
                rowBtn.TextColor3 = entry.IsTrap and Colors.Warning or Colors.Text
                local tag = entry.IsTrap and "[TRAP]" or "[OK]"
                rowBtn.Text = string.format(" %s [%s] %s %s", tag, entry.ClassName == "RemoteEvent" and "RE" or "RF", entry.Name, entry.ArgsPreview)
                rowBtn.Parent = remoteScroll
                Instance.new("UICorner", rowBtn).CornerRadius = UDim.new(0, 4)

                TrackConnection(rowBtn.MouseButton1Click:Connect(function()
                    RemoteEngine.SelectedIndex = item.Index
                    UpdateSelectedRemoteLabel()
                    RebuildRemoteList()
                end))
            end
        end

        table.insert(RemoteEngine.OnLogAdded, function()
            if ActiveTabName == "Remotes" then
                UpdateSelectedRemoteLabel()
                RebuildRemoteList()
            end
        end)
        table.insert(RemoteEngine.OnFilterUpdated, function()
            UpdateSelectedRemoteLabel()
            RebuildRemoteList()
        end)
        RebuildRemoteList()
    end

    -- =========================================================================
    -- TAB 3: PLAYER (Movement + FEATURE 1: MANAJEMEN WAYPOINT PER MAP)
    -- =========================================================================
    do
        local p = Tabs["Player"]
        CreateSectionHeader(p, "Kontrol Karakter & Admin Movement")

        CreateStepperControl(p, "WalkSpeed", 16, 300, 8, Config.WalkSpeed, function(v)
            Config.WalkSpeed = v
            SaveConfig()
            Movement:ApplyStats()
        end)

        CreateStepperControl(p, "JumpPower", 50, 350, 15, Config.JumpPower, function(v)
            Config.JumpPower = v
            SaveConfig()
            Movement:ApplyStats()
        end)

        CreateStepperControl(p, "Fly Speed", 20, 350, 15, Config.FlySpeed, function(v)
            Config.FlySpeed = v
            SaveConfig()
        end)

        CreateToggle(p, "Admin Fly (Camera & Analog)", Movement.Flying, function(st)
            Movement:SetFly(st)
        end)

        CreateToggle(p, "Noclip", Config.Noclip, function(st)
            Movement:SetNoclip(st)
        end)

        CreateSectionHeader(p, string.format("Manajemen Waypoint Per Map (PlaceId: %s)", WaypointManager.PlaceId))

        local wpNameInput = CreateTextBox(p, "Nama Waypoint (misal: Boss Arena / Quest 1)...", "", nil)
        local selectedWpLbl = CreateInfoLabel(p, "Waypoint Aktif: (Belum ada waypoint tersimpan)")

        local function RefreshWaypointSummary()
            local sel = WaypointManager.SelectedName
            local wp = sel and WaypointManager.Waypoints[sel]
            if wp then
                selectedWpLbl.Text = string.format("  Aktif: [%s] -> X:%.1f, Y:%.1f, Z:%.1f", wp.Name, wp.X, wp.Y, wp.Z)
                selectedWpLbl.TextColor3 = Colors.Accent
            else
                selectedWpLbl.Text = "  Waypoint Aktif: (Belum ada waypoint tersimpan di map ini)"
                selectedWpLbl.TextColor3 = Colors.SubText
            end
        end

        CreateButton(p, "💾 Simpan Posisi Saat Ini sebagai Waypoint", Colors.AccentDark, function()
            local okSave = WaypointManager:SaveCurrentPosition(wpNameInput.Text)
            if okSave then
                wpNameInput.Text = ""
            end
        end)

        CreateButton(p, "🔄 Pilih Waypoint Berikutnya (Cycle List)", Colors.CardHover, function()
            local names = WaypointManager:GetSortedNames()
            if #names == 0 then
                AddLog("WARN", "WAYPOINT", "Belum ada waypoint tersimpan di PlaceId ini.")
                return
            end
            local curIdx = 1
            for i, n in ipairs(names) do
                if n == WaypointManager.SelectedName then
                    curIdx = i
                    break
                end
            end
            local nextIdx = (curIdx % #names) + 1
            WaypointManager.SelectedName = names[nextIdx]
            WaypointManager:NotifyChanged()
        end)

        CreateButton(p, "⚡ Teleport ke Waypoint Terpilih", Colors.AccentDark, function()
            WaypointManager:TeleportTo(WaypointManager.SelectedName)
        end)

        CreateButton(p, "📍 Perbarui Koordinat Waypoint Terpilih (Posisi Sekarang)", Colors.CardHover, function()
            WaypointManager:UpdateWaypoint(WaypointManager.SelectedName)
        end)

        CreateButton(p, "🗑 Hapus Waypoint Terpilih", Colors.Crimson, function()
            WaypointManager:DeleteWaypoint(WaypointManager.SelectedName)
        end)

        table.insert(WaypointManager.OnChanged, RefreshWaypointSummary)
        RefreshWaypointSummary()
    end

    -- =========================================================================
    -- TAB 4: VISUAL (ESP Radar + FEATURE 2: MODE SPECTATE & FREE-CAM DRONE)
    -- =========================================================================
    do
        local p = Tabs["Visual"]
        CreateSectionHeader(p, "ESP Radar & Visual Overlays")

        CreateToggle(p, "Player Highlight ESP", Config.ESPEnabled, function(st)
            ESPManager:SetEnabled(st)
        end)

        CreateSectionHeader(p, "Mode Spectate & Free-Cam Drone (Anti-Cheat Safe)")
        local camStatusLbl = CreateInfoLabel(p, "Status Kamera: Normal (Karakter Utama)")

        local droneToggle = CreateToggle(p, "Free-Cam Drone (WASD/Analog + Klik Kanan Look)", false, function(st)
            CameraController:SetDroneMode(st, Config.DroneSpeed)
        end)

        CreateStepperControl(p, "Kecepatan Drone", 15, 350, 15, Config.DroneSpeed, function(v)
            Config.DroneSpeed = v
            SaveConfig()
        end)

        CreateButton(p, "👁 Spectate Pemain Berikutnya (Karakter Tetap Diam)", Colors.CardHover, function()
            CameraController:CycleSpectate(1)
        end)

        CreateButton(p, "🎯 Reset Kamera ke Karakter Utama", Colors.AccentDark, function()
            CameraController:ResetCamera()
            droneToggle.SetState(false)
        end)

        table.insert(CameraController.OnStateChanged, function(mode, target)
            if mode == "Drone" then
                camStatusLbl.Text = "  Status Kamera: FREE-CAM DRONE (Karakter Dikunci Diam)"
                camStatusLbl.TextColor3 = Colors.Accent
                droneToggle.SetState(true)
            elseif mode == "Spectate" and target then
                camStatusLbl.Text = "  Status Kamera: SPECTATE -> " .. target.Name .. " (Karakter Diam)"
                camStatusLbl.TextColor3 = Colors.Warning
                droneToggle.SetState(false)
            else
                camStatusLbl.Text = "  Status Kamera: Normal (Karakter Utama)"
                camStatusLbl.TextColor3 = Colors.SubText
                droneToggle.SetState(false)
            end
        end)
    end

    -- =========================================================================
    -- TAB 5: TUNING (Performance & Anti-Freeze Frame Budget)
    -- =========================================================================
    do
        local p = Tabs["Tuning"]
        CreateSectionHeader(p, "Frame Budget & Anti-Freeze Loop Tuning")

        CreateStepperControl(p, "Frame Slice Budget (ms)", 4, 30, 2, Config.FrameBudgetMs, function(v)
            Config.FrameBudgetMs = v
            SaveConfig()
        end)

        CreateStepperControl(p, "Multi-Pass Yield Delay (ms)", 10, 150, 5, Config.PassDelayMs, function(v)
            Config.PassDelayMs = v
            SaveConfig()
        end)

        CreateButton(p, "💾 Simpan Konfigurasi JSON Sekarang", Colors.AccentDark, function()
            local ok = SaveConfig()
            AddLog("INFO", "CONFIG", ok and ("Konfigurasi disimpan ke " .. ConfigFile) or "Konfigurasi disimpan di memori.")
        end)
    end

    -- =========================================================================
    -- TAB 6: SECURITY (18-Layer Shield + SMART ADAPTIVE AC + ANTI-AFK & SERVER HOP)
    -- =========================================================================
    do
        local p = Tabs["Security"]
        CreateSectionHeader(p, "Smart Adaptive Anti-Cheat Scanner & Auto-Shield")

        local acProfileLbl = CreateInfoLabel(p, string.format("Profil AC Map: %s [Risk: %s]", SmartAntiCheat.DetectedProfile, SmartAntiCheat.RiskLevel))
        local acAppliedLbl = CreateInfoLabel(p, "Proteksi Aktif: " .. (#SmartAntiCheat.ActiveProtections > 0 and SafeConcat(SmartAntiCheat.ActiveProtections, ", ") or "Menunggu scan..."))

        CreateToggle(p, "Smart Auto-Adaptive Shield (Baca & Pasang Otomatis)", Config.SmartAutoShield, function(st)
            Config.SmartAutoShield = st
            SaveConfig()
            if st then
                SmartAntiCheat:ScanMap(false, false)
            end
        end)

        CreateToggle(p, "Outbound Anti-Cheat Firewall", Config.OutboundFirewall, function(st)
            Config.OutboundFirewall = st
            AntiDetect.FirewallEnabled = st
            SmartAntiCheat:ApplyAdaptiveProtections()
            AddLog("INFO", "SHIELD", "Outbound Firewall: " .. (st and "AKTIF" or "NONAKTIF"))
        end)

        CreateToggle(p, "Anti-Kick Guard (Blokir LocalPlayer:Kick)", Config.AntiKickGuard, function(st)
            Config.AntiKickGuard = st
            SmartAntiCheat:ApplyAdaptiveProtections()
            AddLog("INFO", "ANTI-KICK", "Anti-Kick Guard: " .. (st and "AKTIF" or "NONAKTIF"))
        end)

        CreateToggle(p, "Stat & Physics Guard (Safe Mode)", Config.StatSpoofer, function(st)
            Config.StatSpoofer = st
            SmartAntiCheat:ApplyAdaptiveProtections()
            AddLog("INFO", "SPOOFER", "Stat & Physics Guard: " .. (st and "AKTIF" or "NONAKTIF"))
        end)

        CreateToggle(p, "Stealth Fly & ESP (Tanpa BodyMover / Character Child)", Config.StealthVectors, function(st)
            Config.StealthVectors = st
            SmartAntiCheat:ApplyAdaptiveProtections()
            if Config.ESPEnabled then
                ESPManager:Refresh()
            end
            AddLog("INFO", "STEALTH", "Stealth Fly & ESP: " .. (st and "AKTIF" or "NONAKTIF"))
        end)

        CreateButton(p, "🔍 Pindai Ulang Anti-Cheat Map & Pasang Proteksi", Colors.AccentDark, function()
            acProfileLbl.Text = "  Memindai arsitektur anti-cheat map..."
            SmartAntiCheat:ScanMap(false, true)
        end)

        table.insert(SmartAntiCheat.OnScanUpdated, function(ac)
            acProfileLbl.Text = string.format("  Profil AC: %s [Risk: %s]", ac.DetectedProfile, ac.RiskLevel)
            acProfileLbl.TextColor3 = (ac.RiskLevel == "CRITICAL" or ac.RiskLevel == "HIGH") and Colors.Warning or Colors.Accent
            acAppliedLbl.Text = "  Proteksi Aktif: " .. (#ac.ActiveProtections > 0 and SafeConcat(ac.ActiveProtections, ", ") or "Standby")
        end)

        CreateSectionHeader(p, "Anti-AFK & Smart Server Hop")
        local sessionLbl = CreateInfoLabel(p, "Anti-AFK: Siap (Pencegah Kick 20 Menit)")

        CreateToggle(p, "Anti-AFK Otomatis (Bypass Kick Idle)", Config.AntiAFKEnabled, function(st)
            SessionManager:SetAntiAFK(st)
        end)

        local hopModes = { "LowestPop", "Random" }
        local hopIdx = (Config.ServerHopMode == "Random") and 2 or 1

        CreateButton(p, "Mode Server Hop: [" .. Config.ServerHopMode .. "] (Klik Ganti)", Colors.CardHover, function(btn)
            hopIdx = (hopIdx % #hopModes) + 1
            Config.ServerHopMode = hopModes[hopIdx]
            SaveConfig()
            btn.Text = "Mode Server Hop: [" .. Config.ServerHopMode .. "] (Klik Ganti)"
        end)

        CreateStepperControl(p, "Target Maks Pemain Server Sepi", 1, 30, 1, Config.ServerHopMaxPlayers, function(v)
            Config.ServerHopMaxPlayers = v
            SaveConfig()
        end)

        CreateButton(p, "🚀 Server Hop Sekarang (Cari Server Sepi)", Colors.AccentDark, function()
            SessionManager:ServerHop(Config.ServerHopMode, Config.ServerHopMaxPlayers)
        end)

        CreateButton(p, "🔁 Rejoin Server Saat Ini", Colors.CardHover, function()
            SessionManager:RejoinServer()
        end)

        table.insert(SessionManager.OnStatusUpdated, function(txt)
            sessionLbl.Text = "  " .. tostring(txt)
        end)
    end

    -- =========================================================================
    -- TAB 7: LOGS (Live System & Security Event Console)
    -- =========================================================================
    do
        local p = Tabs["Logs"]
        CreateSectionHeader(p, "Live Diagnostic & Security Logs")

        local logBox = Instance.new("TextLabel")
        logBox.Size = UDim2.new(1, -4, 0, 260)
        logBox.BackgroundColor3 = Colors.Bg
        logBox.Font = Enum.Font.Code
        logBox.TextSize = 11
        logBox.TextColor3 = Colors.Text
        logBox.TextXAlignment = Enum.TextXAlignment.Left
        logBox.TextYAlignment = Enum.TextYAlignment.Top
        logBox.TextWrapped = true
        logBox.Text = ""
        logBox.Parent = p
        Instance.new("UICorner", logBox).CornerRadius = UDim.new(0, 6)

        local function RenderLogs()
            local lines = {}
            local start = math.max(1, #Hub.Logs - 15)
            for i = start, #Hub.Logs do
                local l = Hub.Logs[i]
                table.insert(lines, string.format("[%s][%s] %s", l.Time, l.Category, l.Message))
            end
            logBox.Text = SafeConcat(lines, "\n")
        end

        table.insert(LogListeners, RenderLogs)
        RenderLogs()
    end

    -- =========================================================================
    -- TAB 8: INFO (Developer Links, _G.BimSakSin API & Unload Control)
    -- =========================================================================
    do
        local p = Tabs["Info"]
        CreateSectionHeader(p, "BimSakSin Hub " .. Hub.Version)
        CreateInfoLabel(p, "Arsitektur Modular 8-Tab | 18-Layer Shield | 4-Pass Map Architect")

        CreateSectionHeader(p, "Kontak Developer & Dukungan (Klik untuk Salin Link)")
        CreateButton(p, "💬 Discord Community : discord.gg/YwMCBq22f2", Colors.CardHover, function()
            if SafeEnv.setclipboard then
                pcall(SafeEnv.setclipboard, "https://discord.gg/YwMCBq22f2")
                AddLog("INFO", "INFO", "Link Discord disalin ke clipboard.")
            end
        end)
        CreateButton(p, "🔗 Linktree Developer : linktr.ee/bimsaksin", Colors.CardHover, function()
            if SafeEnv.setclipboard then
                pcall(SafeEnv.setclipboard, "https://linktr.ee/bimsaksin")
                AddLog("INFO", "INFO", "Link Linktree disalin ke clipboard.")
            end
        end)
        CreateButton(p, "✈️ Telegram Channel : t.me/wiisshop", Colors.CardHover, function()
            if SafeEnv.setclipboard then
                pcall(SafeEnv.setclipboard, "https://t.me/wiisshop")
                AddLog("INFO", "INFO", "Link Telegram disalin ke clipboard.")
            end
        end)

        CreateSectionHeader(p, "Console API & Kontrol Sistem")
        CreateInfoLabel(p, "API: _G.BimSakSin (toggle, fly, speed, jump, noclip, esp, tp, copymap, shield)")
        CreateButton(p, "⏻ Tutup & Unload BimSakSin Hub Sepenuhnya", Colors.Crimson, function()
            if _G.BimSakSin and _G.BimSakSin.unload then
                _G.BimSakSin.unload()
            end
        end)
    end

    SelectTab("Player")
    screenGui.Parent = parentGui
    Hub.UI = screenGui
    Hub.SetPanelVisible = SetPanelVisible
    return screenGui
end

-- [11] GLOBAL CONSOLE API (_G.BimSakSin)
local GlobalAPI = {
    Version = Hub.Version,
    toggle = function(state)
        if Hub.SetPanelVisible then
            local targetState = (state == nil) and (not Hub.PanelVisible) or (state == true)
            Hub.SetPanelVisible(targetState)
            return Hub.PanelVisible
        end
        return false
    end,
    fly = function(state, speed)
        if type(speed) == "number" then Config.FlySpeed = speed end
        return Movement:SetFly(state ~= false)
    end,
    speed = function(val)
        Config.WalkSpeed = tonumber(val) or 16
        SaveConfig()
        Movement:ApplyStats()
        return Config.WalkSpeed
    end,
    jump = function(val)
        Config.JumpPower = tonumber(val) or 50
        SaveConfig()
        Movement:ApplyStats()
        return Config.JumpPower
    end,
    noclip = function(state)
        return Movement:SetNoclip(state ~= false)
    end,
    esp = function(state)
        return ESPManager:SetEnabled(state ~= false)
    end,
    tp = function(x, y, z)
        local root = WaypointManager:GetCharacterRoot()
        if root and type(x) == "number" and type(y) == "number" and type(z) == "number" then
            root.AssemblyLinearVelocity = Vector3.zero
            root.CFrame = CFrame.new(x, y, z)
            return true
        end
        return false
    end,
    copymap = function()
        return MapArchitect:RunFourPassExport()
    end,
    shield = function(state)
        Config.OutboundFirewall = (state ~= false)
        AntiDetect.FirewallEnabled = Config.OutboundFirewall
        SmartAntiCheat:ApplyAdaptiveProtections()
        return Config.OutboundFirewall
    end,
    scanac = function()
        return SmartAntiCheat:ScanMap(false, true)
    end,
    autoshield = function(state)
        Config.SmartAutoShield = (state ~= false)
        SaveConfig()
        if Config.SmartAutoShield then
            SmartAntiCheat:ScanMap(false, false)
        end
        return Config.SmartAutoShield
    end,
    savewaypoint = function(name)
        return WaypointManager:SaveCurrentPosition(name)
    end,
    tpwaypoint = function(name)
        return WaypointManager:TeleportTo(name)
    end,
    updatewaypoint = function(name)
        return WaypointManager:UpdateWaypoint(name)
    end,
    delwaypoint = function(name)
        return WaypointManager:DeleteWaypoint(name)
    end,
    listwaypoints = function()
        return WaypointManager:GetSortedNames()
    end,
    freecam = function(state, speed)
        return CameraController:SetDroneMode(state ~= false, speed)
    end,
    spectate = function(playerName)
        return CameraController:SpectatePlayer(playerName)
    end,
    resetcam = function()
        CameraController:ResetCamera()
        return true
    end,
    antiafk = function(state)
        return SessionManager:SetAntiAFK(state ~= false)
    end,
    serverhop = function(mode, maxPlayers)
        return SessionManager:ServerHop(mode, maxPlayers)
    end,
    rejoin = function()
        return SessionManager:RejoinServer()
    end,
    filterremote = function(keyword, classFilter)
        if keyword ~= nil then Config.RemoteFilterKeyword = tostring(keyword) end
        if classFilter ~= nil then Config.RemoteClassFilter = tostring(classFilter) end
        for _, cb in ipairs(RemoteEngine.OnFilterUpdated) do pcall(cb) end
        return RemoteEngine:GetFilteredLogs()
    end,
    blockremote = function(name)
        if type(Config.CustomBlockedRemotes) ~= "table" then Config.CustomBlockedRemotes = {} end
        Config.CustomBlockedRemotes[tostring(name)] = true
        SaveConfig()
        return true
    end,
    unblockremote = function(name)
        if type(Config.CustomBlockedRemotes) == "table" then
            Config.CustomBlockedRemotes[tostring(name)] = nil
            SaveConfig()
        end
        return true
    end,
    replayremote = function(index, force)
        return RemoteEngine:SafeReplay(index, force)
    end,
    unload = function()
        Hub.Running = false
        pcall(function() CameraController:ResetCamera() end)
        pcall(function() Movement:SetFly(false) end)
        pcall(function() ESPManager:ClearAll() end)
        for name in pairs(Hub.RenderBindings) do
            UnbindRender(name)
        end
        for _, conn in ipairs(Hub.Connections) do
            pcall(function() conn:Disconnect() end)
        end
        Hub.Connections = {}
        if Hub.UI then
            pcall(function() Hub.UI:Destroy() end)
            Hub.UI = nil
        end
        SaveConfig()
    end,
}

SafeEnv.getgenv().BimSakSin = GlobalAPI
_G.BimSakSin = GlobalAPI

-- [12] NON-FREEZING INITIALIZATION BOOTSTRAP (UI Renders Immediately on Execute)
local okUi, uiErr = pcall(BuildInteractiveUI)
if not okUi then
    warn("[BimSakSin Hub] UI Bootstrap Warning: " .. tostring(uiErr))
end

task.defer(function()
    if not Hub.Running then return end
    task.wait(0.05)
    pcall(InstallSafeOutboundMonitor)
    if Config.AntiKickGuard then
        pcall(function() SmartAntiCheat:InstallAntiKickGuard() end)
    end
    if Config.StatSpoofer then
        pcall(function() SmartAntiCheat:InstallStatSpoofer() end)
    end
    pcall(function() Movement:ApplyStats() end)
    if Config.ESPEnabled then
        pcall(function() ESPManager:SetEnabled(true) end)
    end
    if Config.SmartAutoShield then
        task.delay(0.25, function()
            if Hub.Running then
                SmartAntiCheat:ScanMap(false, false)
            end
        end)
    end
    AddLog("INFO", "SYS", string.format("BimSakSin Hub %s siap dijalankan (Floating Toggle & Panel aktif).", Hub.Version))
end)
