--[[
    ============================================================================
    BimSakSin Hub - Universal Full-Map (.RBXLX) & Deep Script/Remote Copier v5
    + 7-Layer Stealth Anti-Protect / Anti-Detection Shield (Join & Remote Copy)
    + Anti-Freeze Pro Detail Streaming Exporter (Disk-Chunked >2GB Safe)
    Platform  : Roblox (Delta Executor - Android, iOS, PC)
    Works On  : SELURUH Map & Sub-Place Roblox (Universal Auto-Detect)
    Features  :
      1. UNIVERSAL FULL-MAP & STREAMING LOADER:
         - Otomatis berjalan di semua map Roblox (mendeteksi PlaceId & Map Name)
         - Sapuan grid StreamingEnabled (RequestStreamAroundAsync) agar seluruh
           area jauh, pulau, gedung, NPC, & script ter-load 100% sebelum di-copy
         - Menyalin seluruh Workspace, Terrain (properti + voxel), Lighting,
           ReplicatedStorage, ReplicatedFirst, StarterGui + PlayerGui aktif,
           StarterPack + Backpack, serta StarterPlayer + PlayerScripts aktif!
      2. COMPLETE & DETAILED SCRIPT DUMPER (ALL SCRIPTS IN MAP):
         - Mengambil seluruh LocalScript, ModuleScript, Script, Actor script,
           serta script tersembunyi di memori (getscripts, getloadedmodules,
           getnilinstances)
         - Menganalisis setiap script secara mendetail: lokasi penuh, daftar
           require() dependency, fungsi-fungsi internal, konstanta/upvalue/proto,
           serta setiap baris pemanggilan Remote (:FireServer / :InvokeServer)
         - Menyintesis otomatis kode Luau cerdas untuk setiap server Script di
           Part/Model/Tool agar langsung berjalan saat dibuka di Roblox Studio
      3. TWO-WAY LIVE REMOTE SPY & REMOTE-AWARE ORCHESTRATOR:
         - Merekam trafik Outgoing (Client->Server) & Incoming (Server->Client)
         - Menyisipkan ReplicatedStorage.BimSakSin_RemoteAPI_Registry &
           ServerScriptService.BimSakSin_MasterOrchestrator ke dalam .rbxlx
         - Dapat dipicu otomatis saat masuk map, lewat tombol UI, maupun lewat
           panggilan remote/global: getgenv().BimSakSinCopyMap()
      4. REMOTE COPY ANTI-FREEZE PRO DETAIL (.RBXLX STREAMING):
         - Tombol khusus Remote Copy Anti-Freeze Pro Detail dengan adaptive
           frame-budget yield (12ms) & streaming disk flush (appendfile) agar
           map raksasa (>2GB) tidak freeze/crash di Android, iOS, maupun PC
         - Dapat juga dipicu via global: getgenv().BimSakSinCopyProDetail()
      5. Menghasilkan file lengkap di workspace/BimSakSin_RBXLX_<PlaceId>/:
         - BimSakSin_FullMap_<PlaceId>.rbxlx      (File Map Studio Lengkap)
         - BimSakSin_ProDetail_<PlaceId>.rbxlx    (File Pro Detail Anti-Freeze)
         - BimSakSin_AllScripts_<PlaceId>.lua    (Seluruh Kode Script Map Lengkap)
         - BimSakSin_ScriptGuide_<PlaceId>.txt   (Dokumentasi Detail Script & API)
         - BimSakSin_RemoteReplay_<PlaceId>.lua  (Wrapper Replay Semua Remote)
    ============================================================================
]]

-- Singleton Cleanup: mencegah duplikasi hook/UI saat script dijalankan ulang
local Env = (getgenv and getgenv()) or _G
if Env.BimSakSinSmartRBXLX and type(Env.BimSakSinSmartRBXLX.Cleanup) == "function" then
    pcall(Env.BimSakSinSmartRBXLX.Cleanup)
end

local Config = {
    AutoRunOnJoin = true,              -- Otomatis copy map begitu masuk ke game mana pun
    AutoRunUseProDetail = true,        -- Gunakan mode Anti-Freeze Pro Detail saat auto-run masuk map
    AutoStreamFullMap = true,          -- Paksa muat seluruh area jauh (StreamingEnabled sweep)
    MaxStreamGridAxis = 11,            -- Kepadatan grid stream adaptif (hingga 12x12 = 144 titik)
    ReplicationWaitSeconds = 2.5,      -- Jeda awal agar UI, PlayerScripts, & remote awal siap
    IncludePlayerGuiMerge = true,      -- Gabungkan seluruh ScreenGui aktif di PlayerGui
    IncludePlayerScriptsMerge = true,  -- Gabungkan seluruh script aktif di PlayerScripts & Backpack
    IncludeNilScripts = true,          -- Sertakan script/module tersembunyi di memori (getscripts/getnil)
    IncludeTerrainVoxels = true,       -- Rekam & pulihkan bentuk Terrain (air, bukit, tanah) di Studio
    SmartSynthesizePartScripts = true, -- Buat kode Luau cerdas pada setiap Script di Part/Model/Tool
    GenerateServerOrchestrator = true, -- Buat ServerScriptService.BimSakSin_MasterOrchestrator
    EmbedRemoteRegistryModule = true,  -- Sisipkan ReplicatedStorage.BimSakSin_RemoteAPI_Registry
    RecordLiveRemotes = true,          -- Rekam trafik Outgoing & Incoming Remote secara live
    HookIncomingClientEvents = true,   -- Sadap paket masuk dari Server (.OnClientEvent)
    IgnoreNoisyRemotes = true,         -- Abaikan remote spam (kamera/mouse/footstep)
    CopyScope = "FULL_MAP_AND_SCRIPTS",-- "FULL_MAP_AND_SCRIPTS" | "DEEP_STREAM_ALL" | "SCRIPTS_AND_API_ONLY"
    ProDetailFrameBudgetMs = 12,       -- Batas waktu kerja per frame (ms) untuk mode Anti-Freeze Pro Detail
    ProDetailChunkFlushCount = 220,    -- Flush buffer XML ke disk tiap N objek agar RAM hemat (>2GB aman)
    -- 7-Layer Stealth Anti-Protect & Anti-Detection Config
    StealthAntiDetect = true,          -- Aktifkan 7-Layer Anti-Protect saat masuk map & remote copy
    BlockClientKick = true,            -- Blokir panggilan LocalPlayer:Kick() dari anti-cheat client
    BlockAntiCheatReportRemotes = true,-- Blokir remote laporan anti-cheat otomatis dari script lokal
    SilenceErrorListeners = true,      -- Nonaktifkan ScriptContext.Error / LogService spy sebelum decompile
    CloakGuiFromGameScanners = true,   -- Sembunyikan UI dari FindFirstChild/GetDescendants game script
    HumanizeStreamTiming = true,       -- Acak jeda RequestStreamAroundAsync agar tidak terdeteksi burst
    -- Luxury UI Appearance Defaults (Theme Switcher & UI Scale / Resize)
    DefaultTheme = "Obsidian Platinum",-- "Obsidian Platinum" | "Royal Gold" | "Cyber Cyan" | "Crimson Velvet" | "Emerald Phantom"
    DefaultUIScale = 1.0,              -- Skala awal UI (0.65 - 1.40) untuk Android, iOS, & PC
}

local State = {
    Alive = true,
    Minimized = false,
    IsExporting = false,
    AutoRunDone = false,
    RemoteLogs = {},
    ObservedRemotes = {},
    HookedIncoming = setmetatable({}, { __mode = "k" }),
    Connections = {},
    HookInstalled = false,
    OldNamecall = nil,
    BlockedDetections = 0,
    LastBlockedReason = "",
    ActiveGui = nil,
    StealthGuiName = "",
    LastSavedRBXLX = "",
    LastSavedProDetailRBXLX = "",
    LastSavedAllScripts = "",
    LastSavedGuide = "",
    LastSavedReplay = "",
    LastSummaryText = "",
    BootToastGui = nil,
    CurrentTheme = "Obsidian Platinum",
    UIScale = 1.0,
    CustomWidth = 470,
    CustomHeight = 508,
    ProtectedInstances = setmetatable({}, { __mode = "k" }),
    -- 6 Fitur Tambahan State & API Handles
    ActiveTab = "COPY",
    FlyEnabled = false,
    FlySpeed = 75,
    FlyUpHeld = false,
    FlyDownHeld = false,
    WalkHackEnabled = false,
    WalkSpeedValue = 65,
    JumpBoostEnabled = false,
    JumpPowerValue = 90,
    NoclipEnabled = false,
    ViewingPlayer = nil,
    MapCorners = {},
    IsSweepingCorners = false,
    ESPEnabled = false,
    ESPCharEffect = true,
    ESPNameEnabled = true,
    ESPDistEnabled = true,
    ESPObjects = {},
}

Env.BimSakSinSmartRBXLX = State

-- ============================================================================
-- 1. SERVICES & UNIVERSAL EXECUTOR CAPABILITY DETECTION
-- ============================================================================
local Players = game:GetService("Players")
local Workspace = game:GetService("Workspace")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local ReplicatedFirst = game:GetService("ReplicatedFirst")
local StarterGui = game:GetService("StarterGui")
local StarterPlayer = game:GetService("StarterPlayer")
local StarterPack = game:GetService("StarterPack")
local Lighting = game:GetService("Lighting")
local Teams = game:GetService("Teams")
local SoundService = game:GetService("SoundService")
local CollectionService = game:GetService("CollectionService")
local MarketplaceService = game:GetService("MarketplaceService")
local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")
local TweenService = game:GetService("TweenService")

local Cap = {
    decompile = (type(decompile) == "function" and decompile) or nil,
    writefile = (type(writefile) == "function" and writefile) or nil,
    appendfile = (type(appendfile) == "function" and appendfile) or nil,
    readfile = (type(readfile) == "function" and readfile) or nil,
    makefolder = (type(makefolder) == "function" and makefolder) or nil,
    isfolder = (type(isfolder) == "function" and isfolder) or nil,
    setclipboard = (type(setclipboard) == "function" and setclipboard) or (type(toclipboard) == "function" and toclipboard) or nil,
    hookmetamethod = (type(hookmetamethod) == "function" and hookmetamethod) or nil,
    getrawmetatable = (type(getrawmetatable) == "function" and getrawmetatable) or nil,
    setreadonly = (type(setreadonly) == "function" and setreadonly) or nil,
    newcclosure = (type(newcclosure) == "function" and newcclosure) or function(fn) return fn end,
    getnamecallmethod = (type(getnamecallmethod) == "function" and getnamecallmethod) or nil,
    checkcaller = (type(checkcaller) == "function" and checkcaller) or function() return false end,
    getcallingscript = (type(getcallingscript) == "function" and getcallingscript) or nil,
    getscripts = (type(getscripts) == "function" and getscripts) or nil,
    getloadedmodules = (type(getloadedmodules) == "function" and getloadedmodules) or nil,
    getnilinstances = (type(getnilinstances) == "function" and getnilinstances) or nil,
    getscriptbytecode = (type(getscriptbytecode) == "function" and getscriptbytecode) or nil,
    getconstants = (type(getconstants) == "function" and getconstants) or (debug and debug.getconstants) or nil,
    getupvalues = (type(getupvalues) == "function" and getupvalues) or (debug and debug.getupvalues) or nil,
    getprotos = (type(getprotos) == "function" and getprotos) or (debug and debug.getprotos) or nil,
    gethui = (type(gethui) == "function" and gethui) or nil,
    getconnections = (type(getconnections) == "function" and getconnections) or nil,
    hookfunction = (type(hookfunction) == "function" and hookfunction) or (type(replaceclosure) == "function" and replaceclosure) or nil,
    protect_gui = (type(protect_gui) == "function" and protect_gui)
        or (syn and type(syn.protect_gui) == "function" and syn.protect_gui)
        or nil,
    queue_on_teleport = (type(queue_on_teleport) == "function" and queue_on_teleport)
        or (syn and type(syn.queue_on_teleport) == "function" and syn.queue_on_teleport)
        or (fluxus and type(fluxus.queue_on_teleport) == "function" and fluxus.queue_on_teleport)
        or nil,
}

-- ============================================================================
-- 1B. 7-LAYER STEALTH ANTI-PROTECT & ANTI-DETECTION ENGINE (JOIN + REMOTE COPY)
-- ============================================================================
local ScriptContext = game:GetService("ScriptContext")
local LogService = game:GetService("LogService")

local function GenerateStealthGuiName()
    local chars = "abcdefghijklmnopqrstuvwxyzABCDEFGHIJKLMNOPQRSTUVWXYZ0123456789"
    local buf = { "RobloxSystemOverlay_" }
    for _ = 1, 10 do
        local idx = math.random(1, #chars)
        table.insert(buf, chars:sub(idx, idx))
    end
    return table.concat(buf)
end

State.StealthGuiName = GenerateStealthGuiName()

local SuspiciousAntiCheatRemoteTokens = {
    "anticheat", "anti_cheat", "ac_detect", "ac_flag", "ac_report",
    "banplayer", "ban_player", "banremote", "kickplayer", "kick_player",
    "flagexploit", "exploitdetect", "cheatdetect", "securityalert",
    "logcheat", "reportexploit", "tamper", "integrityfail", "honey"
}

local function IsSuspiciousAntiCheatRemote(remoteObj, argsPacked, callerScript)
    if not Config.StealthAntiDetect or not Config.BlockAntiCheatReportRemotes then
        return false
    end
    local rNameLower = (remoteObj.Name or ""):lower()
    for _, tok in ipairs(SuspiciousAntiCheatRemoteTokens) do
        if rNameLower:find(tok, 1, true) then
            return true, "Blocked AC Remote: " .. remoteObj.Name
        end
    end
    if callerScript and typeof(callerScript) == "Instance" then
        local cNameLower = callerScript.Name:lower()
        if cNameLower:find("anticheat", 1, true) or cNameLower:find("anti_cheat", 1, true) or cNameLower:find("ac_", 1, true) then
            return true, "Blocked AC Caller (" .. callerScript.Name .. ") -> " .. remoteObj.Name
        end
    end
    local count = argsPacked and (argsPacked.n or #argsPacked) or 0
    for i = 1, math.min(count, 6) do
        local v = argsPacked[i]
        if type(v) == "string" then
            local vl = v:lower()
            if vl:find("dex", 1, true) or vl:find("saveinstance", 1, true) or vl:find("decompile", 1, true)
                or vl:find("hookmetamethod", 1, true) or vl:find("getnilinstances", 1, true)
                or vl:find("bimsaksin", 1, true) or vl:find("exploit detected", 1, true) then
                return true, "Blocked AC Payload on " .. remoteObj.Name
            end
        end
    end
    return false
end

local function NeutralizeTelemetryListeners()
    if not Config.StealthAntiDetect or not Config.SilenceErrorListeners then return end
    if not Cap.getconnections then return end
    pcall(function()
        for _, conn in ipairs(Cap.getconnections(ScriptContext.Error)) do
            if conn and type(conn.Disable) == "function" then
                pcall(function() conn:Disable() end)
            end
        end
    end)
    pcall(function()
        for _, conn in ipairs(Cap.getconnections(LogService.MessageOut)) do
            if conn and type(conn.Disable) == "function" then
                pcall(function() conn:Disable() end)
            end
        end
    end)
end

local function ProtectGuiStealth(guiObj)
    if not guiObj then return nil end
    guiObj.Name = State.StealthGuiName
    if Cap.protect_gui then
        pcall(Cap.protect_gui, guiObj)
    end
    local targetParent = nil
    if Cap.gethui then
        local ok, hui = pcall(Cap.gethui)
        if ok and typeof(hui) == "Instance" then
            targetParent = hui
        end
    end
    if not targetParent then
        local okCg, cg = pcall(function() return game:GetService("CoreGui") end)
        if okCg and typeof(cg) == "Instance" then
            targetParent = cg
        end
    end
    if not targetParent and Players.LocalPlayer then
        targetParent = Players.LocalPlayer:FindFirstChildOfClass("PlayerGui") or Players.LocalPlayer:WaitForChild("PlayerGui", 5)
    end
    if targetParent then
        guiObj.Parent = targetParent
    end
    State.ActiveGui = guiObj
    return targetParent
end

local function IsOurProtectedInstance(inst)
    if typeof(inst) ~= "Instance" then return false end
    if State.ActiveGui and (inst == State.ActiveGui or inst:IsDescendantOf(State.ActiveGui)) then
        return true
    end
    if State.BootToastGui and (inst == State.BootToastGui or inst:IsDescendantOf(State.BootToastGui)) then
        return true
    end
    if State.StealthGuiName ~= "" and inst.Name == State.StealthGuiName then
        return true
    end
    if State.ProtectedInstances then
        for protInst in pairs(State.ProtectedInstances) do
            if typeof(protInst) == "Instance" and (inst == protInst or inst:IsDescendantOf(protInst)) then
                return true
            end
        end
    end
    return false
end

local function InstallAntiKickFunctionHook()
    if not Config.StealthAntiDetect or not Config.BlockClientKick then return end
    local lp = Players.LocalPlayer
    if not lp or not Cap.hookfunction or type(lp.Kick) ~= "function" then return end
    if Env.__BimSakSin_KickHooked then return end
    Env.__BimSakSin_KickHooked = true
    pcall(function()
        local oldKick
        oldKick = Cap.hookfunction(lp.Kick, Cap.newcclosure(function(self, ...)
            if self == Players.LocalPlayer and not Cap.checkcaller() then
                State.BlockedDetections += 1
                State.LastBlockedReason = "Blocked LocalPlayer:Kick()"
                return nil
            end
            return oldKick(self, ...)
        end))
    end)
end

-- Aktifkan perlindungan seketika (t = 0.00s) sebelum ReplicatedFirst anti-cheat berjalan
NeutralizeTelemetryListeners()
InstallAntiKickFunctionHook()

local function TrackConn(conn)
    if conn then
        table.insert(State.Connections, conn)
    end
    return conn
end

local function GetMapTitleSafe()
    local ok, info = pcall(function()
        return MarketplaceService:GetProductInfo(game.PlaceId)
    end)
    if ok and type(info) == "table" and info.Name then
        return tostring(info.Name)
    end
    return "RobloxMap_" .. tostring(game.PlaceId)
end

-- ============================================================================
-- 2. XML ESCAPING, PATH BUILDERS & SAFE VALUE SERIALIZER
-- ============================================================================
local function EscapeXml(str)
    local s = tostring(str or "")
    s = s:gsub("&", "&amp;")
    s = s:gsub("<", "&lt;")
    s = s:gsub(">", "&gt;")
    s = s:gsub('"', "&quot;")
    s = s:gsub("'", "&apos;")
    s = s:gsub("[%z\1-\8\11\12\14-\31]", "")
    return s
end

local function WrapCData(sourceText)
    local s = tostring(sourceText or "")
    s = s:gsub("[%z\1-\8\11\12\14-\31]", "")
    s = s:gsub("%]%]>", "]]]]><![CDATA[>")
    return "<![CDATA[" .. s .. "]]>"
end

local function GetInstancePath(inst)
    if not inst then return "nil" end
    if inst == game then return "game" end
    local parts = {}
    local curr = inst
    local guard = 0
    while curr and curr ~= game and guard < 64 do
        guard += 1
        local name = curr.Name
        local parent = curr.Parent
        if parent == game then
            table.insert(parts, 1, string.format('game:GetService("%s")', curr.ClassName))
        elseif name:match("^[%a_][%w_]*$") then
            table.insert(parts, 1, "." .. name)
        else
            local escaped = name:gsub('\\', '\\\\'):gsub('"', '\\"')
            table.insert(parts, 1, string.format('["%s"]', escaped))
        end
        curr = parent
    end
    if curr ~= game then
        table.insert(parts, 1, "<NilInstance>")
    end
    return table.concat(parts, "")
end

local function GetSlashPath(inst)
    local segs = {}
    local curr = inst
    local guard = 0
    while curr and curr ~= game and guard < 64 do
        guard += 1
        local segName = curr.Name
        if curr.Parent == game then
            segName = curr.ClassName
        end
        table.insert(segs, 1, segName)
        curr = curr.Parent
    end
    return table.concat(segs, "/")
end

local function SerializeLuaValue(val, depth, visited)
    depth = depth or 0
    visited = visited or {}
    local t = typeof(val)

    if t == "nil" then
        return "nil"
    elseif t == "boolean" then
        return tostring(val)
    elseif t == "number" then
        if val ~= val then return "0/0" end
        if val == math.huge then return "math.huge" end
        if val == -math.huge then return "-math.huge" end
        return string.format("%.6g", val)
    elseif t == "string" then
        local sample = #val > 260 and val:sub(1, 260) or val
        local escaped = sample:gsub("\\", "\\\\"):gsub("\n", "\\n"):gsub("\r", "\\r"):gsub("\t", "\\t"):gsub('"', '\\"')
        if #val > 260 then
            return string.format('"%s..."', escaped)
        end
        return string.format('"%s"', escaped)
    elseif t == "Vector3" then
        return string.format("Vector3.new(%.3f, %.3f, %.3f)", val.X, val.Y, val.Z)
    elseif t == "Vector2" then
        return string.format("Vector2.new(%.3f, %.3f)", val.X, val.Y)
    elseif t == "CFrame" then
        local c = { val:GetComponents() }
        return string.format("CFrame.new(%.3f, %.3f, %.3f, %.3f, %.3f, %.3f, %.3f, %.3f, %.3f, %.3f, %.3f, %.3f)",
            c[1], c[2], c[3], c[4], c[5], c[6], c[7], c[8], c[9], c[10], c[11], c[12])
    elseif t == "Color3" then
        return string.format("Color3.fromRGB(%d, %d, %d)",
            math.floor(val.R * 255 + 0.5), math.floor(val.G * 255 + 0.5), math.floor(val.B * 255 + 0.5))
    elseif t == "BrickColor" then
        return string.format('BrickColor.new("%s")', tostring(val))
    elseif t == "UDim2" then
        return string.format("UDim2.new(%.3f, %d, %.3f, %d)", val.X.Scale, val.X.Offset, val.Y.Scale, val.Y.Offset)
    elseif t == "UDim" then
        return string.format("UDim.new(%.3f, %d)", val.Scale, val.Offset)
    elseif t == "EnumItem" then
        return tostring(val)
    elseif t == "Instance" then
        return GetInstancePath(val)
    elseif t == "table" then
        if visited[val] or depth >= 4 then
            return "{}"
        end
        visited[val] = true
        local items = {}
        local n = 0
        for k, v in pairs(val) do
            n += 1
            if n > 30 then break end
            local keyStr = (type(k) == "string" and k:match("^[%a_][%w_]*$"))
                and (k .. " = ")
                or ("[" .. SerializeLuaValue(k, depth + 1, visited) .. "] = ")
            table.insert(items, keyStr .. SerializeLuaValue(v, depth + 1, visited))
        end
        visited[val] = nil
        return "{ " .. table.concat(items, ", ") .. " }"
    else
        return string.format('"%s"', tostring(val))
    end
end

local function SerializeArgs(argsPacked)
    local out = {}
    local count = argsPacked.n or #argsPacked
    for i = 1, count do
        table.insert(out, SerializeLuaValue(argsPacked[i], 0, {}))
    end
    return table.concat(out, ", ")
end

-- ============================================================================
-- 3. FULL-MAP STREAMING SWEEPER (MEMUAT SELURUH BAGIAN MAP SEBELUM DI-COPY)
-- ============================================================================
local function StreamEntireMapAsync(progressCb)
    local lp = Players.LocalPlayer
    if not lp or type(lp.RequestStreamAroundAsync) ~= "function" then
        return 0
    end

    local minX, minY, minZ = math.huge, math.huge, math.huge
    local maxX, maxY, maxZ = -math.huge, -math.huge, -math.huge
    local partCount = 0

    for _, obj in ipairs(Workspace:GetDescendants()) do
        if obj:IsA("BasePart") then
            local p = obj.Position
            if p.Magnitude < 25000 then
                partCount += 1
                if p.X < minX then minX = p.X end
                if p.Y < minY then minY = p.Y end
                if p.Z < minZ then minZ = p.Z end
                if p.X > maxX then maxX = p.X end
                if p.Y > maxY then maxY = p.Y end
                if p.Z > maxZ then maxZ = p.Z end
            end
        end
    end

    if partCount == 0 then
        local hrp = lp.Character and lp.Character:FindFirstChild("HumanoidRootPart")
        local center = hrp and hrp.Position or Vector3.zero
        minX, minY, minZ = center.X - 600, center.Y - 100, center.Z - 600
        maxX, maxY, maxZ = center.X + 600, center.Y + 200, center.Z + 600
    else
        minX -= 250
        minZ -= 250
        maxX += 250
        maxZ += 250
    end

    local maxAxis = math.max(4, Config.MaxStreamGridAxis or 11)
    local midY = math.clamp((minY + maxY) * 0.5, -250, 750)
    local spanX = math.max(200, maxX - minX)
    local spanZ = math.max(200, maxZ - minZ)
    local stepsX = math.clamp(math.ceil(spanX / 320), 2, maxAxis)
    local stepsZ = math.clamp(math.ceil(spanZ / 320), 2, maxAxis)

    local points = {}
    for ix = 0, stepsX do
        for iz = 0, stepsZ do
            local zOrder = (ix % 2 == 0) and iz or (stepsZ - iz)
            local jitterX = Config.HumanizeStreamTiming and math.random(-18, 18) or 0
            local jitterZ = Config.HumanizeStreamTiming and math.random(-18, 18) or 0
            local px = minX + (spanX * (ix / stepsX)) + jitterX
            local pz = minZ + (spanZ * (zOrder / stepsZ)) + jitterZ
            table.insert(points, Vector3.new(px, midY, pz))
        end
    end

    NeutralizeTelemetryListeners()
    for idx, pt in ipairs(points) do
        if not State.Alive then break end
        if progressCb then
            progressCb(string.format("Stealth Stream Map... Titik %d/%d (%.0f, %.0f, %.0f)", idx, #points, pt.X, pt.Y, pt.Z))
        end
        pcall(function()
            lp:RequestStreamAroundAsync(pt, 1.25)
        end)
        local waitDelay = Config.HumanizeStreamTiming and (0.06 + (math.random(1, 6) * 0.012)) or 0.06
        task.wait(waitDelay)
    end

    return #points
end

-- ============================================================================
-- 4. TWO-WAY LIVE REMOTE & INCOMING EVENT SPY (OUTGOING + INCOMING + SCHEMA)
-- ============================================================================
local NoisyRemotes = {
    UpdateMouse = true, MouseMoved = true, LookVector = true,
    CameraUpdate = true, CharacterSound = true, Footstep = true,
    HeartbeatPing = true, ReplicateLook = true, Ping = true,
}

local OnRemoteLogged = nil

local function EnsureObservedRecord(remoteObj, directionTag)
    local rPath = GetInstancePath(remoteObj)
    local rec = State.ObservedRemotes[rPath]
    if not rec then
        rec = {
            Name = remoteObj.Name,
            ClassName = remoteObj.ClassName,
            Path = rPath,
            SlashPath = GetSlashPath(remoteObj),
            CallCount = 0,
            OutgoingCount = 0,
            IncomingCount = 0,
            LastMethod = "",
            ArgSchemas = {},
            ReturnSchemas = {},
            LastReturnLua = nil,
            Callers = {},
            Samples = {},
        }
        State.ObservedRemotes[rPath] = rec
    end
    rec.CallCount += 1
    if directionTag == "Incoming" then
        rec.IncomingCount += 1
    else
        rec.OutgoingCount += 1
    end
    return rec
end

local function UpdateParamSchemas(schemaTable, packedValues)
    local count = packedValues.n or #packedValues
    for i = 1, math.min(count, 12) do
        local v = packedValues[i]
        local vType = typeof(v)
        local vLua = SerializeLuaValue(v, 0, {})
        local slot = schemaTable[i]
        if not slot then
            slot = { Types = {}, Samples = {} }
            schemaTable[i] = slot
        end
        slot.Types[vType] = true
        local exists = false
        for _, s in ipairs(slot.Samples) do
            if s == vLua then exists = true; break end
        end
        if not exists and #slot.Samples < 4 then
            table.insert(slot.Samples, vLua)
        end
    end
end

local function RecordRemoteTraffic(remoteObj, method, directionTag, argsPacked, returnsPacked, callerScript)
    if not State.Alive or not Config.RecordLiveRemotes then return end
    if typeof(remoteObj) ~= "Instance" then return end
    local rName = remoteObj.Name
    if Config.IgnoreNoisyRemotes and NoisyRemotes[rName] then return end

    local rec = EnsureObservedRecord(remoteObj, directionTag)
    rec.LastMethod = method

    UpdateParamSchemas(rec.ArgSchemas, argsPacked)
    if returnsPacked then
        UpdateParamSchemas(rec.ReturnSchemas, returnsPacked)
        if (returnsPacked.n or #returnsPacked) >= 1 then
            rec.LastReturnLua = SerializeLuaValue(returnsPacked[1], 0, {})
        end
    end

    local callerPath = callerScript and GetInstancePath(callerScript) or (directionTag == "Incoming" and "Server -> Client" or "Unknown")
    rec.Callers[callerPath] = true

    local argStr = SerializeArgs(argsPacked)
    local retStr = returnsPacked and SerializeArgs(returnsPacked) or nil
    local replay = (directionTag == "Incoming")
        and string.format("-- [SERVER -> CLIENT] %s.%s(%s)", rec.Path, method, argStr)
        or ((retStr and #retStr > 0)
            and string.format("-- Return: %s\nlocal res = %s:%s(%s)", retStr, rec.Path, method, argStr)
            or string.format("%s:%s(%s)", rec.Path, method, argStr))

    local sampleSig = method .. "|" .. argStr
    local dupSample = false
    for _, sm in ipairs(rec.Samples) do
        if sm.Sig == sampleSig then dupSample = true; break end
    end
    if not dupSample and #rec.Samples < 5 then
        table.insert(rec.Samples, {
            Sig = sampleSig,
            Direction = directionTag,
            Method = method,
            Args = argStr,
            Return = retStr,
            Caller = callerPath,
            Replay = replay,
        })
    end

    local entry = {
        Index = #State.RemoteLogs + 1,
        Time = os.date("%H:%M:%S"),
        Direction = directionTag,
        Name = rName,
        Method = method,
        Path = rec.Path,
        Args = argStr,
        Return = retStr,
        Caller = callerPath,
        Replay = replay,
    }
    table.insert(State.RemoteLogs, entry)
    if #State.RemoteLogs > 400 then
        table.remove(State.RemoteLogs, 1)
    end
    if OnRemoteLogged then
        task.spawn(OnRemoteLogged, entry)
    end
end

local function AttachIncomingListener(inst)
    if not Config.HookIncomingClientEvents then return end
    if State.HookedIncoming[inst] then return end
    if inst:IsA("RemoteEvent") or inst:IsA("UnreliableRemoteEvent") then
        State.HookedIncoming[inst] = true
        TrackConn(inst.OnClientEvent:Connect(function(...)
            local packed = table.pack(...)
            pcall(RecordRemoteTraffic, inst, "OnClientEvent", "Incoming", packed, nil, nil)
        end))
    elseif inst:IsA("BindableEvent") then
        State.HookedIncoming[inst] = true
        TrackConn(inst.Event:Connect(function(...)
            local packed = table.pack(...)
            pcall(RecordRemoteTraffic, inst, "Event", "Bindable", packed, nil, nil)
        end))
    end
end

local function InstallRemoteHook()
    for _, inst in ipairs(game:GetDescendants()) do
        if inst:IsA("RemoteEvent") or inst:IsA("UnreliableRemoteEvent") or inst:IsA("BindableEvent") then
            pcall(AttachIncomingListener, inst)
        end
    end
    TrackConn(game.DescendantAdded:Connect(function(inst)
        if State.Alive and (inst:IsA("RemoteEvent") or inst:IsA("UnreliableRemoteEvent") or inst:IsA("BindableEvent")) then
            pcall(AttachIncomingListener, inst)
        end
    end))

    InstallAntiKickFunctionHook()
    if State.HookInstalled then return true end
    if not Cap.getnamecallmethod then return false end

    local methodMap = {
        FireServer = { RemoteEvent = true, UnreliableRemoteEvent = true },
        InvokeServer = { RemoteFunction = true },
        Fire = { BindableEvent = true },
        Invoke = { BindableFunction = true },
    }

    local function ActiveNamecallDispatcher(self, oldNc, ...)
        local method = Cap.getnamecallmethod()
        if not Cap.checkcaller() and typeof(self) == "Instance" then
            -- Layer 1: Cloak Stealth GUI from game-script FindFirstChild / GetDescendants scans
            if Config.StealthAntiDetect and Config.CloakGuiFromGameScanners then
                if method == "FindFirstChild" or method == "FindFirstChildWhichIsA" or method == "FindFirstChildOfClass" then
                    local res = oldNc(self, ...)
                    if res and IsOurProtectedInstance(res) then
                        return nil
                    end
                    return res
                elseif method == "GetChildren" or method == "GetDescendants" then
                    local list = oldNc(self, ...)
                    if type(list) == "table" and #list > 0 then
                        local hasHidden = false
                        for i = 1, #list do
                            if IsOurProtectedInstance(list[i]) then
                                hasHidden = true
                                break
                            end
                        end
                        if hasHidden then
                            local filtered = {}
                            for i = 1, #list do
                                if not IsOurProtectedInstance(list[i]) then
                                    table.insert(filtered, list[i])
                                end
                            end
                            return filtered
                        end
                    end
                    return list
                end
            end

            -- Layer 3: Block client-side Anti-Cheat Kick attempts
            if (method == "Kick" or method == "kick") and self == Players.LocalPlayer then
                if Config.StealthAntiDetect and Config.BlockClientKick then
                    State.BlockedDetections += 1
                    State.LastBlockedReason = "Blocked __namecall Kick()"
                    return nil
                end
            end

            -- Layer 2 & 3: Stealth Two-Way Remote Spy + Anti-Cheat Self-Report Filter
            local allowedClasses = methodMap[method]
            if allowedClasses and allowedClasses[self.ClassName] then
                local argsPacked = table.pack(...)
                local caller = Cap.getcallingscript and Cap.getcallingscript() or nil
                local isAcFlag, blockReason = IsSuspiciousAntiCheatRemote(self, argsPacked, caller)
                if isAcFlag then
                    State.BlockedDetections += 1
                    State.LastBlockedReason = blockReason or ("Blocked " .. self.Name)
                    if method == "InvokeServer" or method == "Invoke" then
                        return true
                    end
                    return nil
                end

                if method == "InvokeServer" or method == "Invoke" then
                    local rets = table.pack(oldNc(self, ...))
                    xpcall(function()
                        RecordRemoteTraffic(self, method, "Outgoing", argsPacked, rets, caller)
                    end, function() end)
                    return table.unpack(rets, 1, rets.n)
                else
                    xpcall(function()
                        RecordRemoteTraffic(self, method, "Outgoing", argsPacked, nil, caller)
                    end, function() end)
                end
            end
        end
        return oldNc(self, ...)
    end

    -- Non-stacking singleton hook controller (mencegah hook berlipat saat re-execute)
    if Env.__BimSakSin_StealthHook and Env.__BimSakSin_StealthHook.Installed then
        Env.__BimSakSin_StealthHook.Dispatch = ActiveNamecallDispatcher
        State.OldNamecall = Env.__BimSakSin_StealthHook.OldNamecall
        State.HookInstalled = true
        return true
    end

    local hookCtrl = {
        Installed = false,
        OldNamecall = nil,
        Dispatch = ActiveNamecallDispatcher,
    }
    Env.__BimSakSin_StealthHook = hookCtrl

    local hookFn = Cap.newcclosure(function(self, ...)
        return hookCtrl.Dispatch(self, hookCtrl.OldNamecall, ...)
    end)

    if Cap.hookmetamethod then
        hookCtrl.OldNamecall = Cap.hookmetamethod(game, "__namecall", hookFn)
        hookCtrl.Installed = true
        State.OldNamecall = hookCtrl.OldNamecall
        State.HookInstalled = true
        return true
    elseif Cap.getrawmetatable and Cap.setreadonly then
        local mt = Cap.getrawmetatable(game)
        hookCtrl.OldNamecall = mt.__namecall
        Cap.setreadonly(mt, false)
        mt.__namecall = hookFn
        Cap.setreadonly(mt, true)
        hookCtrl.Installed = true
        State.OldNamecall = hookCtrl.OldNamecall
        State.HookInstalled = true
        return true
    end
    return false
end

-- ============================================================================
-- 5. DEEP SCRIPT DECOMPILER + BYTECODE/CONSTANTS/UPVALUES INSPECTOR
-- ============================================================================
local function ExtractScriptDiagnostics(scriptObj)
    local diag = {
        BytecodeSize = 0,
        Constants = {},
        Upvalues = {},
        ProtoCount = 0,
    }

    if Cap.getscriptbytecode and (scriptObj:IsA("LocalScript") or scriptObj:IsA("ModuleScript")) then
        local okB, bc = pcall(Cap.getscriptbytecode, scriptObj)
        if okB and type(bc) == "string" then
            diag.BytecodeSize = #bc
        end
    end

    if Cap.getconstants and (scriptObj:IsA("LocalScript") or scriptObj:IsA("ModuleScript")) then
        local okC, consts = pcall(Cap.getconstants, scriptObj)
        if okC and type(consts) == "table" then
            local seen = {}
            for _, c in ipairs(consts) do
                if type(c) == "string" and #c >= 2 and #c <= 100 and not seen[c] then
                    seen[c] = true
                    table.insert(diag.Constants, c)
                    if #diag.Constants >= 45 then break end
                end
            end
        end
    end

    if Cap.getupvalues and (scriptObj:IsA("LocalScript") or scriptObj:IsA("ModuleScript")) then
        local okU, upvs = pcall(Cap.getupvalues, scriptObj)
        if okU and type(upvs) == "table" then
            for k, v in pairs(upvs) do
                table.insert(diag.Upvalues, string.format("[%s] %s", tostring(k), typeof(v)))
                if #diag.Upvalues >= 20 then break end
            end
        end
    end

    if Cap.getprotos and (scriptObj:IsA("LocalScript") or scriptObj:IsA("ModuleScript")) then
        local okP, protos = pcall(Cap.getprotos, scriptObj)
        if okP and type(protos) == "table" then
            diag.ProtoCount = #protos
        end
    end

    return diag
end

local function DecompileSafe(scriptObj)
    local diag = ExtractScriptDiagnostics(scriptObj)
    if Cap.decompile then
        local ok, res = pcall(Cap.decompile, scriptObj)
        if ok and type(res) == "string" and #res > 12 then
            local stripped = res:gsub("%-%-[^\n]*", ""):gsub("%s+", "")
            if #stripped > 0 then
                return res, true, diag
            end
        end
    end

    if #diag.Constants > 0 then
        local lines = {
            "-- [BimSakSin Bytecode Constants Fallback]",
            string.format("-- BytecodeSize: %d bytes | Protos: %d | Strings: %d",
                diag.BytecodeSize, diag.ProtoCount, #diag.Constants),
        }
        for i, c in ipairs(diag.Constants) do
            table.insert(lines, string.format("-- [%02d] %q", i, c))
        end
        return table.concat(lines, "\n"), false, diag
    end

    return "", false, diag
end

local function IsRemoteOrBindable(inst)
    return inst:IsA("RemoteEvent")
        or inst:IsA("UnreliableRemoteEvent")
        or inst:IsA("RemoteFunction")
        or inst:IsA("BindableEvent")
        or inst:IsA("BindableFunction")
end

local function InferStaticArgumentHints(argExprText)
    if not argExprText or argExprText:match("^%s*$") then
        return "(tanpa argumen)"
    end
    local hints = {}
    local idx = 0
    for token in argExprText:gmatch("[^,]+") do
        idx += 1
        local trimmed = token:match("^%s*(.-)%s*$") or token
        local inferredType = "any"
        if trimmed:match('^["\']') then
            inferredType = "string (" .. trimmed:sub(1, 36) .. ")"
        elseif tonumber(trimmed) then
            inferredType = "number (" .. trimmed .. ")"
        elseif trimmed == "true" or trimmed == "false" then
            inferredType = "boolean (" .. trimmed .. ")"
        elseif trimmed:find("Vector3%.new") then
            inferredType = "Vector3"
        elseif trimmed:find("CFrame%.new") then
            inferredType = "CFrame"
        elseif trimmed:find("Color3%.") then
            inferredType = "Color3"
        elseif trimmed:match("^{") then
            inferredType = "table"
        elseif trimmed:lower():find("horse") or trimmed:lower():find("model") or trimmed:lower():find("part") or trimmed:lower():find("target") then
            inferredType = "Instance (" .. trimmed .. ")"
        else
            inferredType = "var (" .. trimmed:sub(1, 32) .. ")"
        end
        table.insert(hints, string.format("arg%d: %s", idx, inferredType))
        if idx >= 8 then break end
    end
    return table.concat(hints, ", ")
end

local function BuildCompleteRemoteAPIRegistry(allowedServices, decompiledClientEntries, progressCb)
    local registry = {}
    local orderedList = {}
    local seen = {}

    local function RegisterRemote(inst)
        if seen[inst] then return end
        seen[inst] = true
        local path = GetInstancePath(inst)
        local slashPath = GetSlashPath(inst)
        local liveData = State.ObservedRemotes[path]

        local entry = {
            Instance = inst,
            Name = inst.Name,
            ClassName = inst.ClassName,
            Path = path,
            SlashPath = slashPath,
            ParentName = inst.Parent and inst.Parent.Name or "nil",
            Attributes = {},
            Tags = {},
            StaticCalls = {},
            StaticListeners = {},
            LiveData = liveData,
            Direction = "Unknown",
            InferredCategory = "General API",
        }

        local okA, attrs = pcall(function() return inst:GetAttributes() end)
        if okA and type(attrs) == "table" then
            for k, v in pairs(attrs) do
                entry.Attributes[tostring(k)] = SerializeLuaValue(v, 0, {})
            end
        end
        local okT, tags = pcall(function() return CollectionService:GetTags(inst) end)
        if okT and type(tags) == "table" then
            entry.Tags = tags
        end

        local lowerAll = (path .. " " .. inst.Name):lower()
        if lowerAll:find("horse") or lowerAll:find("kuda") or lowerAll:find("catch") or lowerAll:find("lasso") or lowerAll:find("tame") or lowerAll:find("mount") or lowerAll:find("breed") then
            entry.InferredCategory = "Sistem Kuda / Catch / Kandang"
        elseif lowerAll:find("treadmill") or lowerAll:find("train") or lowerAll:find("speed") or lowerAll:find("stamina") or lowerAll:find("gym") then
            entry.InferredCategory = "Sistem Treadmill / Latihan Speed"
        elseif lowerAll:find("teleport") or lowerAll:find("warp") or lowerAll:find("world") or lowerAll:find("zone") or lowerAll:find("island") or lowerAll:find("portal") then
            entry.InferredCategory = "Sistem Teleportasi / Dunia"
        elseif lowerAll:find("shop") or lowerAll:find("buy") or lowerAll:find("sell") or lowerAll:find("cash") or lowerAll:find("coin") or lowerAll:find("reward") or lowerAll:find("daily") or lowerAll:find("claim") then
            entry.InferredCategory = "Ekonomi / Toko / Reward"
        elseif lowerAll:find("data") or lowerAll:find("profile") or lowerAll:find("inventory") or lowerAll:find("stats") or lowerAll:find("load") or lowerAll:find("save") then
            entry.InferredCategory = "Data Pemain / Inventory / Stats"
        elseif lowerAll:find("pen") or lowerAll:find("gate") or lowerAll:find("door") or lowerAll:find("lock") or lowerAll:find("base") or lowerAll:find("plot") then
            entry.InferredCategory = "Sistem Kandang / Plot / Keamanan"
        elseif lowerAll:find("ui") or lowerAll:find("notify") or lowerAll:find("alert") or lowerAll:find("effect") or lowerAll:find("vfx") or lowerAll:find("sound") then
            entry.InferredCategory = "Notifikasi UI / Efek Visual"
        end

        registry[path] = entry
        table.insert(orderedList, entry)
    end

    for _, srvEntry in ipairs(allowedServices) do
        for _, desc in ipairs(srvEntry.Service:GetDescendants()) do
            if IsRemoteOrBindable(desc) then
                RegisterRemote(desc)
            end
        end
    end
    local lp = Players.LocalPlayer
    if lp then
        for _, sub in ipairs({ lp:FindFirstChild("PlayerGui"), lp:FindFirstChild("PlayerScripts"), lp:FindFirstChild("Backpack") }) do
            if sub then
                for _, desc in ipairs(sub:GetDescendants()) do
                    if IsRemoteOrBindable(desc) then
                        RegisterRemote(desc)
                    end
                end
            end
        end
    end
    if Cap.getnilinstances then
        local okNil, nils = pcall(Cap.getnilinstances)
        if okNil and type(nils) == "table" then
            for _, inst in ipairs(nils) do
                if typeof(inst) == "Instance" and IsRemoteOrBindable(inst) then
                    RegisterRemote(inst)
                end
            end
        end
    end

    local lastBudgetTick = os.clock()
    for sIdx, item in ipairs(decompiledClientEntries) do
        if not State.Alive then break end
        if os.clock() - lastBudgetTick >= 0.012 then
            if progressCb then
                progressCb(string.format("Pass 2 - Memetakan Remote & API (%d/%d script)...", sIdx, #decompiledClientEntries))
            end
            task.wait()
            lastBudgetTick = os.clock()
        end
        local src = item.RawSource
        local scrPath = item.Path
        if src and #src > 0 then
            for _, rEntry in ipairs(orderedList) do
                local rName = rEntry.Name
                if #rName >= 3 and src:find(rName, 1, true) then
                    local escName = rName:gsub("([%^%$%(%)%%%.%[%]%*%+%-%?])", "%%%1")
                    local lineCount = 0
                    for line in src:gmatch("[^\r\n]+") do
                        lineCount += 1
                        if lineCount > 3000 then break end
                        if line:find(rName, 1, true) then
                            local cleanLine = line:match("^%s*(.-)%s*$") or line
                            local callMethod, callArgs = cleanLine:match(escName .. "%s*:%s*(FireServer|InvokeServer|Fire|Invoke)%s*(%b())")
                            if callMethod then
                                local innerArgs = callArgs:sub(2, -2)
                                table.insert(rEntry.StaticCalls, {
                                    ScriptPath = scrPath,
                                    Line = cleanLine:sub(1, 160),
                                    Method = callMethod,
                                    ArgsRaw = innerArgs,
                                    ArgHint = InferStaticArgumentHints(innerArgs),
                                })
                            end
                            local evName = cleanLine:match(escName .. "%s*%.%s*(OnClientEvent|OnClientInvoke|Event|OnInvoke)")
                            if evName then
                                table.insert(rEntry.StaticListeners, {
                                    ScriptPath = scrPath,
                                    Line = cleanLine:sub(1, 160),
                                    EventName = evName,
                                })
                            end
                        end
                    end
                end
            end
        end
    end

    for _, rEntry in ipairs(orderedList) do
        local hasOut = (#rEntry.StaticCalls > 0) or (rEntry.LiveData and rEntry.LiveData.OutgoingCount > 0)
        local hasIn = (#rEntry.StaticListeners > 0) or (rEntry.LiveData and rEntry.LiveData.IncomingCount > 0)
        if rEntry.ClassName == "BindableEvent" or rEntry.ClassName == "BindableFunction" then
            rEntry.Direction = "Internal (Bindable)"
        elseif hasOut and hasIn then
            rEntry.Direction = "Two-Way (Client <-> Server)"
        elseif hasOut then
            rEntry.Direction = "Client -> Server"
        elseif hasIn then
            rEntry.Direction = "Server -> Client"
        else
            rEntry.Direction = "Idle / Server-Only"
        end
    end

    table.sort(orderedList, function(a, b)
        return a.Path < b.Path
    end)

    return registry, orderedList
end

local function ExtractModuleScriptAPIs(decompiledClientEntries)
    local moduleApis = {}
    for _, item in ipairs(decompiledClientEntries) do
        if item.Script:IsA("ModuleScript") and item.RawSource and #item.RawSource > 0 then
            local methods = {}
            local seenM = {}
            for fnName in item.RawSource:gmatch("function%s+[%w_]+[%.%:]([%w_]+)%s*%(") do
                if not seenM[fnName] then
                    seenM[fnName] = true
                    table.insert(methods, fnName .. "()")
                end
            end
            for tblKey in item.RawSource:gmatch("([%w_]+)%s*=%s*function%s*%(") do
                if not seenM[tblKey] then
                    seenM[tblKey] = true
                    table.insert(methods, tblKey .. "()")
                end
            end

            local touchesRemote = item.RawSource:find("RemoteEvent", 1, true)
                or item.RawSource:find("RemoteFunction", 1, true)
                or item.RawSource:find("FireServer", 1, true)
                or item.RawSource:find("InvokeServer", 1, true)
                or item.Name:lower():find("api")
                or item.Name:lower():find("network")
                or item.Name:lower():find("remote")
                or item.Name:lower():find("service")
                or item.Name:lower():find("data")
                or item.Name:lower():find("config")

            if touchesRemote or #methods > 0 then
                table.insert(moduleApis, {
                    Name = item.Name,
                    Path = item.Path,
                    Methods = methods,
                    TouchesRemote = touchesRemote and true or false,
                })
            end
        end
    end
    return moduleApis
end

-- ============================================================================
-- 6. INTELLIGENT CONTEXT READER & SERVER SCRIPT SYNTHESIZER (PART/MODEL/TOOL)
-- ============================================================================
local function InspectObjectContext(scriptObj, allClientSourcesText, remoteOrderedList)
    local parent = scriptObj.Parent
    local targetRoot = parent
    if parent and parent:IsA("BasePart") and parent.Parent and parent.Parent:IsA("Model") and parent.Parent ~= Workspace then
        targetRoot = parent.Parent
    end

    local ctx = {
        ScriptName = scriptObj.Name,
        ParentName = parent and parent.Name or "Workspace",
        ParentClass = parent and parent.ClassName or "Instance",
        RootName = targetRoot and targetRoot.Name or "Root",
        Path = GetInstancePath(scriptObj),
        Prompts = {},
        ClickDetectors = {},
        Seats = {},
        Sounds = {},
        Lights = {},
        Particles = {},
        Values = {},
        Attributes = {},
        Tags = {},
        LocalRemotes = {},
        RelatedGlobalRemotes = {},
        ClientMentions = {},
        HasHumanoid = false,
        IsTool = (parent and parent:IsA("Tool")) or (targetRoot and targetRoot:IsA("Tool")) or false,
        ConveyorVelocity = nil,
    }

    local keywords = {}
    local function AddKeyword(str)
        if str and #str > 0 then
            table.insert(keywords, tostring(str):lower())
        end
    end

    AddKeyword(scriptObj.Name)
    if parent then AddKeyword(parent.Name) end
    if targetRoot then AddKeyword(targetRoot.Name) end

    if parent and parent:IsA("BasePart") then
        local vel = parent.AssemblyLinearVelocity
        if vel and vel.Magnitude > 0.5 then
            ctx.ConveyorVelocity = vel
            AddKeyword("conveyor")
        end
    end

    local scanScope = targetRoot or parent
    if scanScope then
        local okAttr, attrs = pcall(function() return scanScope:GetAttributes() end)
        if okAttr and type(attrs) == "table" then
            for k, v in pairs(attrs) do
                ctx.Attributes[tostring(k)] = v
                AddKeyword(k)
                if type(v) == "string" then AddKeyword(v) end
            end
        end
        local okTag, tags = pcall(function() return CollectionService:GetTags(scanScope) end)
        if okTag and type(tags) == "table" then
            for _, tg in ipairs(tags) do
                table.insert(ctx.Tags, tostring(tg))
                AddKeyword(tg)
            end
        end

        local nodes = scanScope:GetDescendants()
        table.insert(nodes, scanScope)
        for _, obj in ipairs(nodes) do
            if obj:IsA("ProximityPrompt") then
                table.insert(ctx.Prompts, obj)
                AddKeyword(obj.ActionText)
                AddKeyword(obj.ObjectText)
            elseif obj:IsA("ClickDetector") then
                table.insert(ctx.ClickDetectors, obj)
            elseif obj:IsA("Seat") or obj:IsA("VehicleSeat") then
                table.insert(ctx.Seats, obj)
            elseif obj:IsA("Sound") then
                table.insert(ctx.Sounds, obj)
            elseif obj:IsA("Light") then
                table.insert(ctx.Lights, obj)
            elseif obj:IsA("ParticleEmitter") or obj:IsA("Fire") or obj:IsA("Smoke") or obj:IsA("Sparkles") then
                table.insert(ctx.Particles, obj)
            elseif obj:IsA("ValueBase") then
                local okV, val = pcall(function() return obj.Value end)
                if okV then
                    ctx.Values[obj.Name] = val
                    AddKeyword(obj.Name)
                end
            elseif IsRemoteOrBindable(obj) then
                table.insert(ctx.LocalRemotes, obj)
                AddKeyword(obj.Name)
            elseif obj:IsA("Humanoid") then
                ctx.HasHumanoid = true
            end
        end
    end

    if allClientSourcesText and #allClientSourcesText > 0 then
        for _, token in ipairs({ ctx.ParentName, ctx.RootName, ctx.ScriptName }) do
            if #token >= 4 and token ~= "Part" and token ~= "Model" and token ~= "Script" and token ~= "Handle" then
                local escapedTok = token:gsub("([%^%$%(%)%%%.%[%]%*%+%-%?])", "%%%1")
                for line in allClientSourcesText:gmatch("[^\r\n]+") do
                    if line:find(escapedTok) then
                        table.insert(ctx.ClientMentions, line:sub(1, 140))
                        AddKeyword(line)
                        if #ctx.ClientMentions >= 6 then break end
                    end
                end
            end
        end
    end

    local rootLower = (ctx.RootName .. " " .. ctx.ParentName):lower()
    if #rootLower >= 4 and remoteOrderedList then
        for _, rEntry in ipairs(remoteOrderedList) do
            local rLow = rEntry.Name:lower()
            if (#rLow >= 4 and rootLower:find(rLow, 1, true)) or (#ctx.RootName >= 4 and rLow:find(ctx.RootName:lower(), 1, true)) then
                table.insert(ctx.RelatedGlobalRemotes, rEntry.Path)
                if #ctx.RelatedGlobalRemotes >= 4 then break end
            end
        end
    end

    ctx.Corpus = table.concat(keywords, " ")
    return ctx
end

local function SynthesizeSmartServerScript(scriptObj, allClientSourcesText, remoteOrderedList, diag)
    local ctx = InspectObjectContext(scriptObj, allClientSourcesText, remoteOrderedList)
    local c = ctx.Corpus

    local archetype = "InteractivePart"
    local description = "Handler interaktif otomatis (Touch / Prompt / Click / Sound / Light)"

    if ctx.IsTool then
        archetype = "ToolHandler"
        description = "Handler Tool (Equipped, Activated, Animasi/Suara/Efek saat digunakan pemain)"
    elseif c:find("door") or c:find("gate") or c:find("pen") or c:find("kandang") or c:find("fence") or c:find("pintu") or c:find("gerbang") or c:find("cage") then
        archetype = "DoorOrPenGate"
        description = "Sistem Pintu / Gerbang / Kandang (buka-tutup halus dengan TweenService + suara + auto-close)"
    elseif c:find("teleport") or c:find("portal") or c:find("warp") or c:find("world") or c:find("island") or c:find("zone") or ctx.Values["Destination"] or ctx.Attributes["Destination"] then
        archetype = "Teleporter"
        description = "Sistem Teleporter / Portal (memindahkan karakter pemain ke titik tujuan atau zona lain)"
    elseif c:find("treadmill") or c:find("train") or c:find("gym") or c:find("stamina") or c:find("walkspeed") or c:find("speed") or c:find("boost") then
        archetype = "TreadmillOrSpeedTrainer"
        description = "Sistem Treadmill / Latihan Speed (meningkatkan WalkSpeed & statistik latihan pemain)"
    elseif c:find("horse") or c:find("kuda") or c:find("wild") or c:find("catch") or c:find("lasso") or c:find("pet") or c:find("mount") or ctx.HasHumanoid then
        archetype = "HorseOrEntity"
        description = "Sistem Entitas / Kuda / NPC (interaksi tangkap/naik, status kepemilikan, & respons prompt)"
    elseif c:find("shop") or c:find("sell") or c:find("buy") or c:find("cash") or c:find("coin") or c:find("money") or c:find("collect") or c:find("chest") or c:find("reward") or c:find("dropper") then
        archetype = "EconomyOrShop"
        description = "Sistem Toko / Koin / Reward (transaksi leaderstats, pemberian item/Tool, & cooldown)"
    elseif c:find("kill") or c:find("lava") or c:find("damage") or c:find("trap") or c:find("spike") or c:find("laser") or c:find("acid") then
        archetype = "HazardDamage"
        description = "Sistem Bahaya / Damage Part (memberikan damage atau eliminasi saat disentuh)"
    elseif ctx.ConveyorVelocity or c:find("conveyor") or c:find("belt") then
        archetype = "Conveyor"
        description = "Sistem Conveyor Belt (mendorong pemain dan objek sesuai arah kecepatan)"
    elseif c:find("elevator") or c:find("lift") or c:find("platform") then
        archetype = "MovingPlatform"
        description = "Sistem Lift / Platform Bergerak (naik-turun otomatis dengan TweenService)"
    elseif #ctx.LocalRemotes > 0 then
        archetype = "RemoteProcessor"
        description = "Pemroses RemoteEvent / RemoteFunction langsung pada objek ini"
    end

    local numValue = tonumber(ctx.Values["Amount"] or ctx.Values["Reward"] or ctx.Values["Price"] or ctx.Values["Cost"] or ctx.Values["Speed"] or ctx.Values["Damage"] or ctx.Attributes["Amount"] or ctx.Attributes["Reward"] or ctx.Attributes["Speed"]) or 10
    local destVec = ctx.Values["Destination"] or ctx.Values["TargetPos"] or ctx.Attributes["Destination"]
    local destLua = (typeof(destVec) == "Vector3") and SerializeLuaValue(destVec, 0, {}) or "nil"
    local relatedRemoteStr = (#ctx.RelatedGlobalRemotes > 0) and table.concat(ctx.RelatedGlobalRemotes, ", ") or "Tidak ada remote khusus"

    local headerLines = {
        "--[[",
        "    ============================================================================",
        "    [BIMSAKSIN SMART AUTO-SYNTHESIZED SERVER SCRIPT]",
        "    Script Asli    : " .. ctx.ScriptName .. " (" .. ctx.ParentName .. " [" .. ctx.ParentClass .. "])",
        "    Lokasi Map     : " .. ctx.Path,
        "    Tipe Terdeteksi: " .. archetype,
        "    Kegunaan       : " .. description,
        "    API Terkait    : " .. relatedRemoteStr,
    }
    if diag and #diag.Constants > 0 then
        table.insert(headerLines, "    Konstanta Ditemukan: " .. table.concat(diag.Constants, ", "))
    end
    table.insert(headerLines, "    ============================================================================")
    table.insert(headerLines, "]]")
    table.insert(headerLines, "local Players = game:GetService('Players')")
    table.insert(headerLines, "local TweenService = game:GetService('TweenService')")
    table.insert(headerLines, "local ReplicatedStorage = game:GetService('ReplicatedStorage')")
    table.insert(headerLines, "local Workspace = game:GetService('Workspace')")
    table.insert(headerLines, "")
    table.insert(headerLines, "local parentObj = script.Parent")
    table.insert(headerLines, "if not parentObj then return end")
    table.insert(headerLines, "local rootModel = (parentObj:IsA('BasePart') and parentObj.Parent and parentObj.Parent:IsA('Model') and parentObj.Parent ~= Workspace) and parentObj.Parent or parentObj")
    table.insert(headerLines, "")
    table.insert(headerLines, "local function TriggerFeedback(enableFx)")
    table.insert(headerLines, "    for _, d in ipairs(rootModel:GetDescendants()) do")
    table.insert(headerLines, "        if d:IsA('Sound') then")
    table.insert(headerLines, "            pcall(function() d:Play() end)")
    table.insert(headerLines, "        elseif d:IsA('Light') or d:IsA('ParticleEmitter') or d:IsA('Fire') or d:IsA('Sparkles') then")
    table.insert(headerLines, "            if enableFx ~= nil then d.Enabled = enableFx else d.Enabled = not d.Enabled end")
    table.insert(headerLines, "        end")
    table.insert(headerLines, "    end")
    table.insert(headerLines, "end")
    table.insert(headerLines, "")
    table.insert(headerLines, "local function EnsureLeaderstats(player)")
    table.insert(headerLines, "    local ls = player:FindFirstChild('leaderstats')")
    table.insert(headerLines, "    if not ls then")
    table.insert(headerLines, "        ls = Instance.new('Folder')")
    table.insert(headerLines, "        ls.Name = 'leaderstats'")
    table.insert(headerLines, "        ls.Parent = player")
    table.insert(headerLines, "    end")
    table.insert(headerLines, "    local cash = ls:FindFirstChild('Cash')")
    table.insert(headerLines, "    if not cash then")
    table.insert(headerLines, "        cash = Instance.new('IntValue')")
    table.insert(headerLines, "        cash.Name = 'Cash'")
    table.insert(headerLines, "        cash.Value = 500")
    table.insert(headerLines, "        cash.Parent = ls")
    table.insert(headerLines, "    end")
    table.insert(headerLines, "    return ls, cash")
    table.insert(headerLines, "end")
    table.insert(headerLines, "")

    local header = table.concat(headerLines, "\n")
    local body = ""

    if archetype == "DoorOrPenGate" then
        body = [[
local isOpen = false
local busy = false
local parts = {}
local closedCFrames = {}

for _, obj in ipairs(rootModel:GetDescendants()) do
    if obj:IsA("BasePart") then
        table.insert(parts, obj)
        closedCFrames[obj] = obj.CFrame
    end
end
if rootModel:IsA("BasePart") and not closedCFrames[rootModel] then
    table.insert(parts, rootModel)
    closedCFrames[rootModel] = rootModel.CFrame
end

local function SetDoorState(openState)
    if busy then return end
    busy = true
    isOpen = openState
    TriggerFeedback(openState)
    for _, part in ipairs(parts) do
        local baseCf = closedCFrames[part]
        if baseCf then
            local targetCf = openState and (baseCf * CFrame.Angles(0, math.rad(90), 0)) or baseCf
            TweenService:Create(part, TweenInfo.new(0.45, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), {
                CFrame = targetCf
            }):Play()
            part.CanCollide = not openState
        end
    end
    task.wait(0.5)
    busy = false
end

local function ToggleDoor()
    SetDoorState(not isOpen)
    if isOpen then
        task.delay(5, function()
            if isOpen and not busy then
                SetDoorState(false)
            end
        end)
    end
end

for _, d in ipairs(rootModel:GetDescendants()) do
    if d:IsA("ProximityPrompt") then
        d.Triggered:Connect(function() ToggleDoor() end)
    elseif d:IsA("ClickDetector") then
        d.MouseClick:Connect(function() ToggleDoor() end)
    end
end
]]
    elseif archetype == "Teleporter" then
        body = string.format([[
local ConfiguredDestination = %s
local debounce = {}

local function FindDestinationCFrame()
    if typeof(ConfiguredDestination) == "Vector3" then
        return CFrame.new(ConfiguredDestination + Vector3.new(0, 3, 0))
    end
    local objVal = rootModel:FindFirstChildWhichIsA("ObjectValue", true)
    if objVal and objVal.Value and objVal.Value:IsA("BasePart") then
        return objVal.Value.CFrame + Vector3.new(0, 3, 0)
    end
    for _, candidate in ipairs(Workspace:GetDescendants()) do
        if candidate:IsA("BasePart") and candidate ~= parentObj then
            local n = candidate.Name:lower()
            if n:find("destination") or n:find("exit") or n:find("tp_target") or n:find("arrive") then
                return candidate.CFrame + Vector3.new(0, 3, 0)
            end
        end
    end
    local basePart = rootModel:IsA("BasePart") and rootModel or rootModel:FindFirstChildWhichIsA("BasePart", true)
    return basePart and (basePart.CFrame * CFrame.new(0, 5, -25)) or nil
end

local function TeleportPlayer(player)
    if not player or debounce[player.UserId] then return end
    local char = player.Character
    if not char then return end
    local targetCf = FindDestinationCFrame()
    if targetCf then
        debounce[player.UserId] = true
        TriggerFeedback(true)
        char:PivotTo(targetCf)
        task.delay(1.2, function() debounce[player.UserId] = nil end)
    end
end

for _, d in ipairs(rootModel:GetDescendants()) do
    if d:IsA("ProximityPrompt") then
        d.Triggered:Connect(TeleportPlayer)
    elseif d:IsA("ClickDetector") then
        d.MouseClick:Connect(TeleportPlayer)
    elseif d:IsA("BasePart") then
        d.Touched:Connect(function(hit)
            local plr = Players:GetPlayerFromCharacter(hit.Parent)
            if plr then TeleportPlayer(plr) end
        end)
    end
end
if rootModel:IsA("BasePart") then
    rootModel.Touched:Connect(function(hit)
        local plr = Players:GetPlayerFromCharacter(hit.Parent)
        if plr then TeleportPlayer(plr) end
    end)
end
]], destLua)
    elseif archetype == "TreadmillOrSpeedTrainer" then
        body = string.format([[
local SpeedGain = math.max(1, %d)
local activeUsers = {}

local function TrainPlayer(player)
    local char = player and player.Character
    local hum = char and char:FindFirstChildOfClass("Humanoid")
    if not hum then return end
    hum.WalkSpeed = math.clamp(hum.WalkSpeed + SpeedGain, 16, 300)
    local ls = EnsureLeaderstats(player)
    local spdStat = ls:FindFirstChild("Speed")
    if not spdStat then
        spdStat = Instance.new("IntValue")
        spdStat.Name = "Speed"
        spdStat.Value = 16
        spdStat.Parent = ls
    end
    spdStat.Value += SpeedGain
    TriggerFeedback(true)
end

local function StartTrainingLoop(player)
    if not player or activeUsers[player.UserId] then return end
    activeUsers[player.UserId] = true
    task.spawn(function()
        while activeUsers[player.UserId] and player.Parent do
            TrainPlayer(player)
            task.wait(0.6)
        end
    end)
end

local function StopTrainingLoop(player)
    if player then activeUsers[player.UserId] = nil end
end

for _, d in ipairs(rootModel:GetDescendants()) do
    if d:IsA("Seat") or d:IsA("VehicleSeat") then
        d:GetPropertyChangedSignal("Occupant"):Connect(function()
            local hum = d.Occupant
            local plr = hum and Players:GetPlayerFromCharacter(hum.Parent)
            if plr then StartTrainingLoop(plr) else table.clear(activeUsers) end
        end)
    elseif d:IsA("ProximityPrompt") then
        d.Triggered:Connect(TrainPlayer)
    elseif d:IsA("BasePart") then
        d.Touched:Connect(function(hit)
            local plr = Players:GetPlayerFromCharacter(hit.Parent)
            if plr then StartTrainingLoop(plr) end
        end)
        d.TouchEnded:Connect(function(hit)
            local plr = Players:GetPlayerFromCharacter(hit.Parent)
            if plr then StopTrainingLoop(plr) end
        end)
    end
end
]], numValue)
    elseif archetype == "HorseOrEntity" then
        body = [[
local seat = rootModel:FindFirstChildWhichIsA("Seat", true) or rootModel:FindFirstChildWhichIsA("VehicleSeat", true)
local prompt = rootModel:FindFirstChildWhichIsA("ProximityPrompt", true)
local hum = rootModel:FindFirstChildOfClass("Humanoid")

if not prompt then
    local primary = rootModel:IsA("BasePart") and rootModel or rootModel:FindFirstChildWhichIsA("BasePart", true)
    if primary then
        prompt = Instance.new("ProximityPrompt")
        prompt.ActionText = "Catch / Ride"
        prompt.ObjectText = rootModel.Name
        prompt.HoldDuration = 0.5
        prompt.MaxActivationDistance = 12
        prompt.Parent = primary
    end
end

if prompt then
    prompt.Triggered:Connect(function(player)
        local char = player.Character
        local plrHum = char and char:FindFirstChildOfClass("Humanoid")
        rootModel:SetAttribute("Owner", player.Name)
        rootModel:SetAttribute("IsTamed", true)
        TriggerFeedback(true)
        local _, cash = EnsureLeaderstats(player)
        cash.Value += 50
        if seat and plrHum then
            seat:Sit(plrHum)
        end
    end)
end

if hum then
    task.spawn(function()
        while rootModel.Parent and hum.Health > 0 do
            task.wait(math.random(4, 8))
            local rootPart = rootModel:FindFirstChild("HumanoidRootPart") or rootModel:FindFirstChildWhichIsA("BasePart")
            if rootPart and not rootPart.Anchored then
                local offset = Vector3.new(math.random(-14, 14), 0, math.random(-14, 14))
                hum:MoveTo(rootPart.Position + offset)
            end
        end
    end)
end
]]
    elseif archetype == "EconomyOrShop" then
        body = string.format([[
local ValueAmount = math.max(1, %d)
local debounce = {}

local function ProcessTransaction(player)
    if not player or debounce[player.UserId] then return end
    debounce[player.UserId] = true
    local _, cash = EnsureLeaderstats(player)
    local lowerName = rootModel.Name:lower()

    if lowerName:find("buy") or lowerName:find("shop") then
        if cash.Value >= ValueAmount then
            cash.Value -= ValueAmount
            TriggerFeedback(true)
            for _, item in ipairs(ReplicatedStorage:GetDescendants()) do
                if item:IsA("Tool") then
                    item:Clone().Parent = player:WaitForChild("Backpack")
                    break
                end
            end
        end
    else
        cash.Value += ValueAmount
        TriggerFeedback(true)
    end
    task.delay(1.0, function() debounce[player.UserId] = nil end)
end

for _, d in ipairs(rootModel:GetDescendants()) do
    if d:IsA("ProximityPrompt") then
        d.Triggered:Connect(ProcessTransaction)
    elseif d:IsA("ClickDetector") then
        d.MouseClick:Connect(ProcessTransaction)
    elseif d:IsA("BasePart") then
        d.Touched:Connect(function(hit)
            local plr = Players:GetPlayerFromCharacter(hit.Parent)
            if plr then ProcessTransaction(plr) end
        end)
    end
end
]], numValue)
    elseif archetype == "HazardDamage" then
        body = string.format([[
local DamageAmount = math.max(10, %d)
local function ApplyHazard(part)
    if not part:IsA("BasePart") then return end
    part.Touched:Connect(function(hit)
        local hum = hit.Parent and hit.Parent:FindFirstChildOfClass("Humanoid")
        if hum and hum.Health > 0 then
            hum:TakeDamage(DamageAmount)
            TriggerFeedback(true)
        end
    end)
end
ApplyHazard(rootModel)
for _, d in ipairs(rootModel:GetDescendants()) do ApplyHazard(d) end
]], math.max(numValue, 100))
    elseif archetype == "Conveyor" then
        local velLua = ctx.ConveyorVelocity and SerializeLuaValue(ctx.ConveyorVelocity, 0, {}) or "Vector3.new(0, 0, -24)"
        body = string.format([[
local ConveyorVel = %s
local function SetupConveyor(part)
    if part:IsA("BasePart") then
        part.AssemblyLinearVelocity = ConveyorVel
    end
end
SetupConveyor(rootModel)
for _, d in ipairs(rootModel:GetDescendants()) do SetupConveyor(d) end
]], velLua)
    elseif archetype == "MovingPlatform" then
        body = [[
local basePart = rootModel:IsA("BasePart") and rootModel or rootModel:FindFirstChildWhichIsA("BasePart", true)
if basePart then
    local startCf = basePart.CFrame
    local endCf = startCf * CFrame.new(0, 24, 0)
    task.spawn(function()
        while basePart.Parent do
            local up = TweenService:Create(basePart, TweenInfo.new(3, Enum.EasingStyle.Sine, Enum.EasingDirection.InOut), { CFrame = endCf })
            up:Play()
            up.Completed:Wait()
            task.wait(1.5)
            local down = TweenService:Create(basePart, TweenInfo.new(3, Enum.EasingStyle.Sine, Enum.EasingDirection.InOut), { CFrame = startCf })
            down:Play()
            down.Completed:Wait()
            task.wait(1.5)
        end
    end)
end
]]
    elseif archetype == "ToolHandler" then
        body = [[
local tool = rootModel:IsA("Tool") and rootModel or parentObj
if tool and tool:IsA("Tool") then
    local cooldown = false
    tool.Equipped:Connect(function() TriggerFeedback(true) end)
    tool.Unequipped:Connect(function() TriggerFeedback(false) end)
    tool.Activated:Connect(function()
        if cooldown then return end
        cooldown = true
        TriggerFeedback(true)
        task.delay(0.35, function() cooldown = false end)
    end)
end
]]
    elseif archetype == "RemoteProcessor" then
        body = [[
for _, r in ipairs(rootModel:GetDescendants()) do
    if r:IsA("RemoteEvent") or r:IsA("UnreliableRemoteEvent") then
        r.OnServerEvent:Connect(function(player, ...)
            EnsureLeaderstats(player)
            TriggerFeedback(true)
        end)
    elseif r:IsA("RemoteFunction") then
        r.OnServerInvoke = function(player, ...)
            EnsureLeaderstats(player)
            return true
        end
    end
end
]]
    else
        body = [[
local debounce = {}
local function OnInteract(player)
    if player then
        if debounce[player.UserId] then return end
        debounce[player.UserId] = true
        EnsureLeaderstats(player)
        rootModel:SetAttribute("LastInteractedBy", player.Name)
        task.delay(0.5, function() debounce[player.UserId] = nil end)
    end
    TriggerFeedback()
end

for _, d in ipairs(rootModel:GetDescendants()) do
    if d:IsA("ProximityPrompt") then
        d.Triggered:Connect(OnInteract)
    elseif d:IsA("ClickDetector") then
        d.MouseClick:Connect(OnInteract)
    elseif d:IsA("Seat") or d:IsA("VehicleSeat") then
        d:GetPropertyChangedSignal("Occupant"):Connect(function()
            local hum = d.Occupant
            local plr = hum and Players:GetPlayerFromCharacter(hum.Parent)
            if plr then OnInteract(plr) end
        end)
    elseif d:IsA("BasePart") and (d:FindFirstChildOfClass("TouchTransmitter") or #ctx.Sounds > 0 or #ctx.Lights > 0) then
        d.Touched:Connect(function(hit)
            local plr = Players:GetPlayerFromCharacter(hit.Parent)
            if plr then OnInteract(plr) end
        end)
    end
end
]]
    end

    return {
        Name = scriptObj.Name,
        ClassName = scriptObj.ClassName,
        Path = ctx.Path,
        Category = "Auto-Synthesized Server (" .. archetype .. ")",
        PurposeSummary = description,
        RemoteSummary = relatedRemoteStr,
        DependenciesSummary = "N/A (Server Synthesized)",
        FunctionsSummary = "TriggerFeedback, EnsureLeaderstats",
        LineCount = select(2, (header .. body):gsub("\n", "\n")) + 1,
        AnnotatedSource = header .. body,
        IsSynthesized = true,
    }
end

local function AnalyzeClientScriptMetadata(scriptObj, rawSource, diag)
    local path = GetInstancePath(scriptObj)
    local lowerSrc = (rawSource or ""):lower()
    local lowerPath = path:lower()

    local category = "Core / Utility"
    if lowerPath:find("animate") or lowerSrc:find("playanimation") or lowerSrc:find("animationid") then
        category = "Animasi Karakter / Rig"
    elseif lowerSrc:find("horse") or lowerSrc:find("wild") or lowerSrc:find("catch") or lowerSrc:find("lasso") or lowerSrc:find("pen") then
        category = "Sistem Kuda / Catch / Kandang"
    elseif lowerSrc:find("treadmill") or lowerSrc:find("stamina") or lowerSrc:find("train") then
        category = "Sistem Treadmill / Latihan Speed"
    elseif lowerSrc:find("teleport") or lowerSrc:find("world") or lowerSrc:find("portal") or lowerSrc:find("zone") then
        category = "Sistem Teleportasi / Area"
    elseif lowerSrc:find("shop") or lowerSrc:find("catalog") or lowerSrc:find("robux") or lowerSrc:find("buy") or lowerSrc:find("sell") then
        category = "Toko / Katalog / Ekonomi"
    elseif lowerSrc:find("screengui") or lowerSrc:find("playergui") or lowerSrc:find("mousebutton1") or lowerSrc:find("tweenservice") then
        category = "Kontrol UI / HUD / Menu"
    elseif lowerSrc:find("fireserver") or lowerSrc:find("invokeserver") or lowerSrc:find("onclientevent") then
        category = "Komunikasi Client-Server (Remote)"
    elseif scriptObj:IsA("ModuleScript") then
        category = "Module Data / Konfigurasi / API"
    end

    local purposes = {}
    if lowerSrc:find("fireserver") then
        table.insert(purposes, "Mengirim aksi ke server via RemoteEvent:FireServer()")
    end
    if lowerSrc:find("invokeserver") then
        table.insert(purposes, "Mengambil data/validasi server via RemoteFunction:InvokeServer()")
    end
    if lowerSrc:find("onclientevent") or lowerSrc:find("onclientinvoke") then
        table.insert(purposes, "Menerima update real-time dari server")
    end
    if lowerSrc:find("walkspeed") or lowerSrc:find("jumppower") or lowerSrc:find("bodyvelocity") or lowerSrc:find("linearvelocity") then
        table.insert(purposes, "Mengatur kecepatan gerak, lompatan, atau dorongan fisika")
    end
    if lowerSrc:find("cframe") or lowerSrc:find("pivotto") or lowerSrc:find("moveto") then
        table.insert(purposes, "Mengatur posisi / rotasi CFrame objek atau teleportasi pemain")
    end
    if lowerSrc:find("proximityprompt") or lowerSrc:find("clickdetector") or lowerSrc:find("touched") then
        table.insert(purposes, "Menangani interaksi objek di map (Prompt / Click / Touch)")
    end
    if lowerSrc:find("mousebutton1") or lowerSrc:find("tweenservice") or lowerSrc:find("textlabel") then
        table.insert(purposes, "Mengatur tampilan tombol, teks, dan animasi antarmuka UI")
    end
    if #purposes == 0 then
        table.insert(purposes, "Menyimpan struktur data, konfigurasi, atau fungsi pembantu")
    end

    local remotes = {}
    local seenR = {}
    for rName in rawSource:gmatch("([%w_]+)%s*:%s*FireServer") do
        if not seenR[rName] then seenR[rName] = true; table.insert(remotes, rName .. ":FireServer") end
    end
    for rName in rawSource:gmatch("([%w_]+)%s*:%s*InvokeServer") do
        if not seenR[rName] then seenR[rName] = true; table.insert(remotes, rName .. ":InvokeServer") end
    end
    for rName in rawSource:gmatch("([%w_]+)%s*%.%s*OnClientEvent") do
        if not seenR[rName] then seenR[rName] = true; table.insert(remotes, rName .. ".OnClientEvent") end
    end

    local deps = {}
    local seenD = {}
    for reqTarget in rawSource:gmatch("require%s*(%b())") do
        local clean = reqTarget:sub(2, -2):match("^%s*(.-)%s*$") or reqTarget
        if #clean > 0 and not seenD[clean] then
            seenD[clean] = true
            table.insert(deps, clean)
            if #deps >= 12 then break end
        end
    end

    local funcs = {}
    local seenF = {}
    for fn in rawSource:gmatch("function%s+([%w_%.%:]+)%s*%(") do
        if not seenF[fn] then
            seenF[fn] = true
            table.insert(funcs, fn .. "()")
            if #funcs >= 18 then break end
        end
    end

    local purposeSummary = table.concat(purposes, "; ")
    local remoteSummary = (#remotes > 0) and table.concat(remotes, ", ") or "Tidak memanggil Remote langsung"
    local depsSummary = (#deps > 0) and table.concat(deps, ", ") or "Tidak ada require()"
    local funcsSummary = (#funcs > 0) and table.concat(funcs, ", ") or "(Inline / Anonymous functions)"
    local lineCount = select(2, rawSource:gsub("\n", "\n")) + 1

    local headerLines = {
        "--[[",
        "    ============================================================================",
        "    [BIMSAKSIN AUTO-COPY MAP - DOKUMENTASI DETAIL SCRIPT]",
        "    Nama Script    : " .. scriptObj.Name .. " (" .. scriptObj.ClassName .. ")",
        "    Lokasi Map     : " .. path,
        "    Kategori       : " .. category,
        "    Jumlah Baris   : " .. tostring(lineCount) .. " baris",
        "    Kegunaan Utama : " .. purposeSummary,
        "    Remote Terkait : " .. remoteSummary,
        "    Dependencies   : " .. depsSummary,
        "    Daftar Fungsi  : " .. funcsSummary,
    }
    if diag and diag.BytecodeSize > 0 then
        table.insert(headerLines, string.format("    Bytecode Info  : %d bytes | Protos: %d | Upvalues: %d",
            diag.BytecodeSize, diag.ProtoCount, #diag.Upvalues))
    end
    table.insert(headerLines, "    ============================================================================")
    table.insert(headerLines, "]]")
    table.insert(headerLines, "")

    local annotatedSource = table.concat(headerLines, "\n") .. rawSource

    return {
        Name = scriptObj.Name,
        ClassName = scriptObj.ClassName,
        Path = path,
        Category = category,
        PurposeSummary = purposeSummary,
        RemoteSummary = remoteSummary,
        DependenciesSummary = depsSummary,
        FunctionsSummary = funcsSummary,
        LineCount = lineCount,
        AnnotatedSource = annotatedSource,
        IsSynthesized = false,
    }
end

-- ============================================================================
-- 7. REMOTE-AWARE MASTER ORCHESTRATOR + TERRAIN RESTORER + API REGISTRY
-- ============================================================================
local function FormatSchemaSummary(schemaTable)
    local parts = {}
    local maxIdx = 0
    for k in pairs(schemaTable) do
        if type(k) == "number" and k > maxIdx then maxIdx = k end
    end
    for i = 1, maxIdx do
        local slot = schemaTable[i]
        if slot then
            local tList = {}
            for tName in pairs(slot.Types) do table.insert(tList, tName) end
            table.sort(tList)
            local sampleStr = (#slot.Samples > 0) and (" e.g. " .. slot.Samples[1]) or ""
            table.insert(parts, string.format("arg%d: %s%s", i, table.concat(tList, "|"), sampleStr))
        end
    end
    return (#parts > 0) and table.concat(parts, ", ") or "(tidak ada argumen)"
end

local function SampleTerrainVoxelCommands()
    if not Config.IncludeTerrainVoxels then return {} end
    local terrain = Workspace:FindFirstChildOfClass("Terrain")
    if not terrain or type(terrain.ReadVoxels) ~= "function" then return {} end

    local anchors = {}
    local lp = Players.LocalPlayer
    local hrp = lp and lp.Character and lp.Character:FindFirstChild("HumanoidRootPart")
    table.insert(anchors, hrp and hrp.Position or Vector3.new(0, 10, 0))

    local sampledParts = 0
    for _, obj in ipairs(Workspace:GetDescendants()) do
        if obj:IsA("SpawnLocation") or (obj:IsA("BasePart") and obj.Size.Magnitude > 40) then
            local pos = obj.Position
            if pos.Magnitude < 20000 then
                local tooClose = false
                for _, existing in ipairs(anchors) do
                    if (existing - pos).Magnitude < 320 then
                        tooClose = true
                        break
                    end
                end
                if not tooClose then
                    table.insert(anchors, pos)
                    sampledParts += 1
                    if sampledParts >= 8 then break end
                end
            end
        end
    end

    local cmds = {}
    local seenCells = {}

    for _, center in ipairs(anchors) do
        local snapX = math.floor(center.X / 4) * 4
        local snapY = math.floor(center.Y / 4) * 4
        local snapZ = math.floor(center.Z / 4) * 4

        local region = Region3.new(
            Vector3.new(snapX - 180, snapY - 48, snapZ - 180),
            Vector3.new(snapX + 180, snapY + 72, snapZ + 180)
        ):ExpandToGrid(4)

        local ok, materials, occupancies = pcall(function()
            return terrain:ReadVoxels(region, 4)
        end)
        if ok and type(materials) == "table" then
            local size = materials.Size
            local minCorner = region.CFrame.Position - (region.Size * 0.5)
            for x = 1, size.X, 3 do
                for y = 1, size.Y, 3 do
                    for z = 1, size.Z, 3 do
                        local mat = materials[x][y][z]
                        local occ = occupancies[x][y][z]
                        if mat and mat ~= Enum.Material.Air and occ and occ > 0.35 then
                            local wx = minCorner.X + (x - 0.5) * 4
                            local wy = minCorner.Y + (y - 0.5) * 4
                            local wz = minCorner.Z + (z - 0.5) * 4
                            local cellKey = string.format("%d_%d_%d", math.floor(wx / 12), math.floor(wy / 12), math.floor(wz / 12))
                            if not seenCells[cellKey] then
                                seenCells[cellKey] = true
                                table.insert(cmds, string.format("    { CFrame.new(%.1f, %.1f, %.1f), Vector3.new(12, 12, 12), %s },",
                                    wx, wy, wz, tostring(mat)))
                                if #cmds >= 4500 then
                                    return cmds
                                end
                            end
                        end
                    end
                end
            end
        end
    end

    return cmds
end

local function BuildMasterOrchestratorCode(attrRecords, tagRecords, remoteOrderedList, terrainVoxelCmds)
    local lines = {
        "--[[",
        "    ============================================================================",
        "    BimSakSin Master Studio Orchestrator (ServerScriptService)",
        "    Kegunaan:",
        "      1. Memulihkan seluruh Custom Attributes & CollectionService Tags map asli",
        "      2. Memulihkan kontur Terrain (air, tanah, bukit) via Terrain:FillBlock()",
        "      3. Membuatkan handler khusus untuk SETIAP RemoteEvent, UnreliableRemoteEvent,",
        "         RemoteFunction, BindableEvent, dan BindableFunction yang ditemukan di map",
        "      4. Menyisipkan logika & struktur Return Value berdasarkan hasil analisis",
        "         kode sumber client serta sampel nyata dari Live Remote Spy",
        "    ============================================================================",
        "]]",
        "local Players = game:GetService('Players')",
        "local Workspace = game:GetService('Workspace')",
        "local ReplicatedStorage = game:GetService('ReplicatedStorage')",
        "local CollectionService = game:GetService('CollectionService')",
        "",
        "local function ResolvePath(pathStr)",
        "    local segs = string.split(pathStr, '/')",
        "    local curr = game",
        "    for i, seg in ipairs(segs) do",
        "        if seg ~= '' then",
        "            if i == 1 then",
        "                local ok, srv = pcall(function() return game:GetService(seg) end)",
        "                curr = (ok and srv) or curr:FindFirstChild(seg)",
        "            else",
        "                curr = curr:FindFirstChild(seg)",
        "            end",
        "            if not curr then return nil end",
        "        end",
        "    end",
        "    return curr",
        "end",
        "",
        "local SavedAttributes = {",
    }

    for _, rec in ipairs(attrRecords) do
        table.insert(lines, string.format("    { %q, %q, %s },", rec.Path, rec.Key, rec.ValueLua))
    end
    table.insert(lines, "}")
    table.insert(lines, "for _, item in ipairs(SavedAttributes) do")
    table.insert(lines, "    local inst = ResolvePath(item[1])")
    table.insert(lines, "    if inst then pcall(function() inst:SetAttribute(item[2], item[3]) end) end")
    table.insert(lines, "end")
    table.insert(lines, "")

    table.insert(lines, "local SavedTags = {")
    for _, trec in ipairs(tagRecords) do
        table.insert(lines, string.format("    { %q, %q },", trec.Path, trec.Tag))
    end
    table.insert(lines, "}")
    table.insert(lines, "for _, item in ipairs(SavedTags) do")
    table.insert(lines, "    local inst = ResolvePath(item[1])")
    table.insert(lines, "    if inst then pcall(function() CollectionService:AddTag(inst, item[2]) end) end")
    table.insert(lines, "end")
    table.insert(lines, "")

    if terrainVoxelCmds and #terrainVoxelCmds > 0 then
        table.insert(lines, "local TerrainVoxels = {")
        for _, vCmd in ipairs(terrainVoxelCmds) do
            table.insert(lines, vCmd)
        end
        table.insert(lines, "}")
        table.insert(lines, "local terrain = Workspace:FindFirstChildOfClass('Terrain')")
        table.insert(lines, "if terrain then")
        table.insert(lines, "    for idx, cell in ipairs(TerrainVoxels) do")
        table.insert(lines, "        pcall(function() terrain:FillBlock(cell[1], cell[2], cell[3]) end)")
        table.insert(lines, "        if idx % 400 == 0 then task.wait() end")
        table.insert(lines, "    end")
        table.insert(lines, "end")
        table.insert(lines, "")
    end

    table.insert(lines, "local function EnsurePlayerStats(player)")
    table.insert(lines, "    local ls = player:FindFirstChild('leaderstats')")
    table.insert(lines, "    if not ls then")
    table.insert(lines, "        ls = Instance.new('Folder')")
    table.insert(lines, "        ls.Name = 'leaderstats'")
    table.insert(lines, "        ls.Parent = player")
    table.insert(lines, "    end")
    table.insert(lines, "    for _, statName in ipairs({ 'Cash', 'Speed', 'Wins' }) do")
    table.insert(lines, "        if not ls:FindFirstChild(statName) then")
    table.insert(lines, "            local v = Instance.new('IntValue')")
    table.insert(lines, "            v.Name = statName")
    table.insert(lines, "            v.Value = (statName == 'Cash' and 1000) or (statName == 'Speed' and 16) or 0")
    table.insert(lines, "            v.Parent = ls")
    table.insert(lines, "        end")
    table.insert(lines, "    end")
    table.insert(lines, "    return ls")
    table.insert(lines, "end")
    table.insert(lines, "")
    table.insert(lines, "Players.PlayerAdded:Connect(EnsurePlayerStats)")
    table.insert(lines, "for _, plr in ipairs(Players:GetPlayers()) do EnsurePlayerStats(plr) end")
    table.insert(lines, "")
    table.insert(lines, "-- ============================================================================")
    table.insert(lines, "-- DEDICATED SERVER HANDLERS UNTUK SETIAP REMOTE & API DI DALAM MAP")
    table.insert(lines, "-- ============================================================================")

    for idx, rEntry in ipairs(remoteOrderedList) do
        local varName = string.format("remote_%03d", idx)
        local liveSchema = rEntry.LiveData and FormatSchemaSummary(rEntry.LiveData.ArgSchemas) or "Belum terekam live"
        local liveRet = (rEntry.LiveData and rEntry.LiveData.LastReturnLua) or "nil"
        local staticHint = (#rEntry.StaticCalls > 0) and rEntry.StaticCalls[1].ArgHint or "Tidak ada pemanggilan statis"
        local lowerAll = (rEntry.Path .. " " .. rEntry.Name .. " " .. staticHint .. " " .. liveSchema):lower()

        table.insert(lines, "")
        table.insert(lines, string.format("-- [%03d] %s (%s)", idx, rEntry.Path, rEntry.ClassName))
        table.insert(lines, string.format("-- Kategori  : %s | Arah: %s", rEntry.InferredCategory, rEntry.Direction))
        table.insert(lines, string.format("-- Statis    : %s", staticHint))
        table.insert(lines, string.format("-- Live Args : %s", liveSchema))
        if rEntry.ClassName == "RemoteFunction" or rEntry.ClassName == "BindableFunction" then
            table.insert(lines, string.format("-- Live Ret  : %s", liveRet))
        end

        table.insert(lines, string.format("local %s = ResolvePath(%q)", varName, rEntry.SlashPath))
        table.insert(lines, string.format("if %s then", varName))

        if rEntry.ClassName == "RemoteEvent" or rEntry.ClassName == "UnreliableRemoteEvent" then
            table.insert(lines, string.format("    %s.OnServerEvent:Connect(function(player, ...)", varName))
            table.insert(lines, "        local args = { ... }")
            table.insert(lines, "        local ls = EnsurePlayerStats(player)")
            table.insert(lines, string.format("        print('[BimSakSin RemoteEvent]', %q, player.Name, table.unpack(args))", rEntry.Name))

            if lowerAll:find("speed") or lowerAll:find("treadmill") or lowerAll:find("train") then
                table.insert(lines, "        local hum = player.Character and player.Character:FindFirstChildOfClass('Humanoid')")
                table.insert(lines, "        local gain = (type(args[1]) == 'number' and args[1]) or (type(args[2]) == 'number' and args[2]) or 2")
                table.insert(lines, "        if hum then hum.WalkSpeed = math.clamp(hum.WalkSpeed + gain, 16, 500) end")
                table.insert(lines, "        ls.Speed.Value += math.floor(gain)")
            elseif lowerAll:find("teleport") or lowerAll:find("zone") or lowerAll:find("world") or lowerAll:find("portal") then
                table.insert(lines, "        if player.Character then")
                table.insert(lines, "            for _, a in ipairs(args) do")
                table.insert(lines, "                if typeof(a) == 'Vector3' then player.Character:PivotTo(CFrame.new(a + Vector3.new(0, 3, 0))) break")
                table.insert(lines, "                elseif typeof(a) == 'CFrame' then player.Character:PivotTo(a) break")
                table.insert(lines, "                elseif typeof(a) == 'Instance' and a:IsA('BasePart') then player.Character:PivotTo(a.CFrame + Vector3.new(0, 3, 0)) break end")
                table.insert(lines, "            end")
                table.insert(lines, "        end")
            elseif lowerAll:find("horse") or lowerAll:find("catch") or lowerAll:find("lasso") or lowerAll:find("mount") or lowerAll:find("equip") then
                table.insert(lines, "        for _, a in ipairs(args) do")
                table.insert(lines, "            if typeof(a) == 'Instance' then")
                table.insert(lines, "                a:SetAttribute('Owner', player.Name)")
                table.insert(lines, "                a:SetAttribute('IsTamed', true)")
                table.insert(lines, "            end")
                table.insert(lines, "        end")
                table.insert(lines, "        ls.Cash.Value += 25")
            elseif lowerAll:find("buy") or lowerAll:find("shop") or lowerAll:find("sell") or lowerAll:find("claim") or lowerAll:find("reward") or lowerAll:find("cash") then
                table.insert(lines, "        local delta = (type(args[1]) == 'number' and args[1]) or (type(args[2]) == 'number' and args[2]) or 50")
                table.insert(lines, "        ls.Cash.Value += math.floor(delta)")
            elseif lowerAll:find("door") or lowerAll:find("gate") or lowerAll:find("pen") or lowerAll:find("lock") then
                table.insert(lines, "        for _, a in ipairs(args) do")
                table.insert(lines, "            if typeof(a) == 'Instance' and a:IsA('BasePart') then")
                table.insert(lines, "                a.CanCollide = not a.CanCollide")
                table.insert(lines, "                a.Transparency = a.CanCollide and 0 or 0.6")
                table.insert(lines, "            end")
                table.insert(lines, "        end")
            end

            if rEntry.Direction == "Two-Way (Client <-> Server)" then
                table.insert(lines, string.format("        pcall(function() %s:FireClient(player, true, table.unpack(args)) end)", varName))
            end
            table.insert(lines, "    end)")

        elseif rEntry.ClassName == "RemoteFunction" then
            table.insert(lines, string.format("    %s.OnServerInvoke = function(player, ...)", varName))
            table.insert(lines, "        local args = { ... }")
            table.insert(lines, "        local ls = EnsurePlayerStats(player)")
            table.insert(lines, string.format("        print('[BimSakSin RemoteFunction]', %q, player.Name, table.unpack(args))", rEntry.Name))

            if rEntry.LiveData and rEntry.LiveData.LastReturnLua and rEntry.LiveData.LastReturnLua ~= "nil" then
                table.insert(lines, "        -- Mengembalikan struktur data persis seperti sampel Return Value live map asli:")
                table.insert(lines, string.format("        return %s", rEntry.LiveData.LastReturnLua))
            elseif lowerAll:find("data") or lowerAll:find("inventory") or lowerAll:find("stats") or lowerAll:find("profile") or lowerAll:find("get") then
                table.insert(lines, "        return { Cash = ls.Cash.Value, Speed = ls.Speed.Value, Wins = ls.Wins.Value, Items = {}, Horses = {} }")
            else
                table.insert(lines, "        return true")
            end
            table.insert(lines, "    end")

        elseif rEntry.ClassName == "BindableFunction" then
            table.insert(lines, string.format("    if not %s.OnInvoke then", varName))
            table.insert(lines, string.format("        %s.OnInvoke = function(...) return true end", varName))
            table.insert(lines, "    end")
        end

        table.insert(lines, "end")
    end

    return table.concat(lines, "\n")
end

local function BuildRemoteRegistryModuleCode(remoteOrderedList, moduleApis)
    local lines = {
        "--[[",
        "    ============================================================================",
        "    BimSakSin Remote & API Registry (ReplicatedStorage)",
        "    Kegunaan: Berisi peta lengkap seluruh RemoteEvent, RemoteFunction,",
        "              Bindable, & ModuleScript API beserta parameter dan sampelnya.",
        "    ============================================================================",
        "]]",
        "local RemoteAPIRegistry = {",
        string.format("    PlaceId = %d,", game.PlaceId),
        string.format("    TotalRemotes = %d,", #remoteOrderedList),
        "    Remotes = {",
    }

    for _, rEntry in ipairs(remoteOrderedList) do
        local staticStr = (#rEntry.StaticCalls > 0) and rEntry.StaticCalls[1].ArgHint or ""
        local liveArgs = rEntry.LiveData and FormatSchemaSummary(rEntry.LiveData.ArgSchemas) or ""
        local liveRet = (rEntry.LiveData and rEntry.LiveData.LastReturnLua) or ""
        local sampleReplay = (rEntry.LiveData and rEntry.LiveData.Samples[1] and rEntry.LiveData.Samples[1].Replay)
            or (#rEntry.StaticCalls > 0 and rEntry.StaticCalls[1].Line)
            or (rEntry.Path .. ":FireServer()")

        table.insert(lines, "        {")
        table.insert(lines, string.format("            Name = %q,", rEntry.Name))
        table.insert(lines, string.format("            ClassName = %q,", rEntry.ClassName))
        table.insert(lines, string.format("            Path = %q,", rEntry.Path))
        table.insert(lines, string.format("            Category = %q,", rEntry.InferredCategory))
        table.insert(lines, string.format("            Direction = %q,", rEntry.Direction))
        table.insert(lines, string.format("            StaticParamHint = %q,", staticStr))
        table.insert(lines, string.format("            LiveArgSchema = %q,", liveArgs))
        table.insert(lines, string.format("            LiveReturnSample = %q,", liveRet))
        table.insert(lines, string.format("            SampleCall = %q,", sampleReplay))
        table.insert(lines, "        },")
    end
    table.insert(lines, "    },")
    table.insert(lines, "    ModuleAPIs = {")
    for _, m in ipairs(moduleApis) do
        table.insert(lines, string.format("        { Name = %q, Path = %q, Methods = %q },",
            m.Name, m.Path, table.concat(m.Methods, ", ")))
    end
    table.insert(lines, "    },")
    table.insert(lines, "}")
    table.insert(lines, "")
    table.insert(lines, "return RemoteAPIRegistry")
    return table.concat(lines, "\n")
end

local function BuildStandaloneRemoteReplayLua(remoteOrderedList, moduleApis)
    local lines = {
        "--[[",
        "    ============================================================================",
        "    BimSakSin Hub - Standalone Remote & API Replay / Inspector Script",
        "    PlaceId : " .. tostring(game.PlaceId),
        "    Total   : " .. tostring(#remoteOrderedList) .. " Remotes/Bindables & " .. tostring(#moduleApis) .. " Module APIs",
        "    ============================================================================",
        "]]",
        "",
        "local BimSakSinAPI = {}",
        "",
    }

    for idx, rEntry in ipairs(remoteOrderedList) do
        local safeFn = rEntry.Name:gsub("[^%w_]", "_")
        if safeFn == "" or safeFn:match("^%d") then safeFn = "Remote_" .. safeFn end
        safeFn = string.format("%s_%02d", safeFn, idx)

        local sampleArgs = ""
        if rEntry.LiveData and rEntry.LiveData.Samples[1] and rEntry.LiveData.Samples[1].Direction == "Outgoing" then
            sampleArgs = rEntry.LiveData.Samples[1].Args
        elseif #rEntry.StaticCalls > 0 then
            sampleArgs = rEntry.StaticCalls[1].ArgsRaw
        end

        table.insert(lines, string.format("-- [%03d] %s (%s) | %s | %s",
            idx, rEntry.Path, rEntry.ClassName, rEntry.Direction, rEntry.InferredCategory))
        if #rEntry.StaticCalls > 0 then
            table.insert(lines, "--   Static Hint : " .. rEntry.StaticCalls[1].ArgHint)
        end
        if rEntry.LiveData then
            table.insert(lines, "--   Live Schema : " .. FormatSchemaSummary(rEntry.LiveData.ArgSchemas))
            if rEntry.LiveData.LastReturnLua then
                table.insert(lines, "--   Live Return : " .. rEntry.LiveData.LastReturnLua)
            end
        end

        if rEntry.ClassName == "RemoteEvent" or rEntry.ClassName == "UnreliableRemoteEvent" then
            table.insert(lines, string.format("function BimSakSinAPI.%s(...)", safeFn))
            table.insert(lines, string.format("    local target = %s", rEntry.Path))
            table.insert(lines, string.format("    if select('#', ...) > 0 then return target:FireServer(...) end"))
            table.insert(lines, string.format("    return target:FireServer(%s)", sampleArgs))
            table.insert(lines, "end")
        elseif rEntry.ClassName == "RemoteFunction" then
            table.insert(lines, string.format("function BimSakSinAPI.%s(...)", safeFn))
            table.insert(lines, string.format("    local target = %s", rEntry.Path))
            table.insert(lines, string.format("    if select('#', ...) > 0 then return target:InvokeServer(...) end"))
            table.insert(lines, string.format("    return target:InvokeServer(%s)", sampleArgs))
            table.insert(lines, "end")
        elseif rEntry.ClassName == "BindableEvent" then
            table.insert(lines, string.format("function BimSakSinAPI.%s(...)", safeFn))
            table.insert(lines, string.format("    return %s:Fire(...)", rEntry.Path))
            table.insert(lines, "end")
        elseif rEntry.ClassName == "BindableFunction" then
            table.insert(lines, string.format("function BimSakSinAPI.%s(...)", safeFn))
            table.insert(lines, string.format("    return %s:Invoke(...)", rEntry.Path))
            table.insert(lines, "end")
        end
        table.insert(lines, "")
    end

    table.insert(lines, "return BimSakSinAPI")
    return table.concat(lines, "\n")
end

-- ============================================================================
-- 8. NATIVE .RBXLX XML SERIALIZER (FULL 3D + TERRAIN + SCRIPTS + RUNTIME MERGE)
-- ============================================================================
local ReferentCounter = 0
local ReferentMap = {}

local function GetOrCreateReferent(inst)
    if not inst then return "null" end
    if ReferentMap[inst] then
        return ReferentMap[inst]
    end
    ReferentCounter += 1
    local ref = "RBX" .. tostring(ReferentCounter)
    ReferentMap[inst] = ref
    return ref
end

local function NextReferent()
    ReferentCounter += 1
    return "RBX" .. tostring(ReferentCounter)
end

local function XmlPropString(name, val)
    return string.format('<string name="%s">%s</string>', name, EscapeXml(val))
end

local function XmlPropProtectedString(name, val)
    return string.format('<ProtectedString name="%s">%s</ProtectedString>', name, WrapCData(val))
end

local function XmlPropBool(name, val)
    return string.format('<bool name="%s">%s</bool>', name, val and "true" or "false")
end

local function XmlPropInt(name, val)
    return string.format('<int name="%s">%d</int>', name, math.floor(tonumber(val) or 0))
end

local function XmlPropFloat(name, val)
    local n = tonumber(val) or 0
    if n ~= n or n == math.huge or n == -math.huge then n = 0 end
    return string.format('<float name="%s">%.6g</float>', name, n)
end

local function XmlPropDouble(name, val)
    local n = tonumber(val) or 0
    if n ~= n or n == math.huge or n == -math.huge then n = 0 end
    return string.format('<double name="%s">%.8g</double>', name, n)
end

local function XmlPropToken(name, enumItem)
    local val = 0
    if typeof(enumItem) == "EnumItem" then
        val = enumItem.Value
    elseif type(enumItem) == "number" then
        val = enumItem
    end
    return string.format('<token name="%s">%d</token>', name, val)
end

local function XmlPropRef(name, targetInst)
    if typeof(targetInst) == "Instance" then
        return string.format('<Ref name="%s">%s</Ref>', name, GetOrCreateReferent(targetInst))
    end
    return string.format('<Ref name="%s">null</Ref>', name)
end

local function XmlPropVector3(name, v)
    if typeof(v) ~= "Vector3" then v = Vector3.zero end
    return string.format('<Vector3 name="%s"><X>%.6g</X><Y>%.6g</Y><Z>%.6g</Z></Vector3>', name, v.X, v.Y, v.Z)
end

local function XmlPropVector2(name, v)
    if typeof(v) ~= "Vector2" then v = Vector2.zero end
    return string.format('<Vector2 name="%s"><X>%.6g</X><Y>%.6g</Y></Vector2>', name, v.X, v.Y)
end

local function XmlPropCFrame(name, cf)
    if typeof(cf) ~= "CFrame" then cf = CFrame.identity end
    local x, y, z, r00, r01, r02, r10, r11, r12, r20, r21, r22 = cf:GetComponents()
    return string.format(
        '<CoordinateFrame name="%s"><X>%.6g</X><Y>%.6g</Y><Z>%.6g</Z>' ..
        '<R00>%.6g</R00><R01>%.6g</R01><R02>%.6g</R02>' ..
        '<R10>%.6g</R10><R11>%.6g</R11><R12>%.6g</R12>' ..
        '<R20>%.6g</R20><R21>%.6g</R21><R22>%.6g</R22></CoordinateFrame>',
        name, x, y, z, r00, r01, r02, r10, r11, r12, r20, r21, r22
    )
end

local function XmlPropColor3(name, c)
    if typeof(c) ~= "Color3" then c = Color3.new(1, 1, 1) end
    return string.format('<Color3 name="%s"><R>%.6g</R><G>%.6g</G><B>%.6g</B></Color3>', name, c.R, c.G, c.B)
end

local function XmlPropUDim2(name, u)
    if typeof(u) ~= "UDim2" then u = UDim2.new() end
    return string.format('<UDim2 name="%s"><XS>%.6g</XS><XO>%d</XO><YS>%.6g</YS><YO>%d</YO></UDim2>',
        name, u.X.Scale, u.X.Offset, u.Y.Scale, u.Y.Offset)
end

local function XmlPropUDim(name, u)
    if typeof(u) ~= "UDim" then u = UDim.new() end
    return string.format('<UDim name="%s"><S>%.6g</S><O>%d</O></UDim>', name, u.Scale, u.Offset)
end

local function XmlPropContent(name, url)
    local s = tostring(url or "")
    if s == "" then
        return string.format('<Content name="%s"><null></null></Content>', name)
    end
    return string.format('<Content name="%s"><url>%s</url></Content>', name, EscapeXml(s))
end

local function SafeRead(inst, propName)
    local ok, val = pcall(function() return inst[propName] end)
    if ok then return val end
    return nil
end

local function SerializeInstanceProperties(inst, scriptCache)
    local p = {}
    table.insert(p, XmlPropString("Name", inst.Name))

    if inst:IsA("LuaSourceContainer") then
        local info = scriptCache[inst]
        local code = info and info.AnnotatedSource or "-- Empty Script"
        table.insert(p, XmlPropProtectedString("Source", code))
        if inst:IsA("BaseScript") then
            local disabledFlag = (info and info.IsSynthesized) and false or (SafeRead(inst, "Disabled") == true)
            table.insert(p, XmlPropBool("Disabled", disabledFlag))
        end
        return p
    end

    if inst:IsA("Terrain") then
        table.insert(p, XmlPropColor3("WaterColor", SafeRead(inst, "WaterColor")))
        table.insert(p, XmlPropFloat("WaterReflectance", SafeRead(inst, "WaterReflectance") or 1))
        table.insert(p, XmlPropFloat("WaterTransparency", SafeRead(inst, "WaterTransparency") or 0.3))
        table.insert(p, XmlPropFloat("WaterWaveSize", SafeRead(inst, "WaterWaveSize") or 0.15))
        table.insert(p, XmlPropFloat("WaterWaveSpeed", SafeRead(inst, "WaterWaveSpeed") or 10))
        return p
    end

    if inst:IsA("BasePart") then
        table.insert(p, XmlPropCFrame("CFrame", SafeRead(inst, "CFrame")))
        table.insert(p, XmlPropVector3("size", SafeRead(inst, "Size")))
        local partCol = SafeRead(inst, "Color")
        if typeof(partCol) == "Color3" then
            table.insert(p, XmlPropColor3("Color", partCol))
            local r8 = math.clamp(math.floor(partCol.R * 255 + 0.5), 0, 255)
            local g8 = math.clamp(math.floor(partCol.G * 255 + 0.5), 0, 255)
            local b8 = math.clamp(math.floor(partCol.B * 255 + 0.5), 0, 255)
            local packedUint = 4278190080 + (r8 * 65536) + (g8 * 256) + b8
            table.insert(p, string.format('<Color3uint8 name="Color3uint8">%d</Color3uint8>', packedUint))
        end
        local bc = SafeRead(inst, "BrickColor")
        if typeof(bc) == "BrickColor" then
            table.insert(p, XmlPropInt("BrickColor", bc.Number))
        end
        table.insert(p, XmlPropToken("Material", SafeRead(inst, "Material")))
        table.insert(p, XmlPropBool("Anchored", SafeRead(inst, "Anchored") ~= false))
        table.insert(p, XmlPropBool("CanCollide", SafeRead(inst, "CanCollide") ~= false))
        table.insert(p, XmlPropBool("CanTouch", SafeRead(inst, "CanTouch") ~= false))
        table.insert(p, XmlPropBool("CanQuery", SafeRead(inst, "CanQuery") ~= false))
        table.insert(p, XmlPropBool("CastShadow", SafeRead(inst, "CastShadow") ~= false))
        table.insert(p, XmlPropFloat("Transparency", SafeRead(inst, "Transparency") or 0))
        table.insert(p, XmlPropFloat("Reflectance", SafeRead(inst, "Reflectance") or 0))
        table.insert(p, XmlPropToken("TopSurface", SafeRead(inst, "TopSurface")))
        table.insert(p, XmlPropToken("BottomSurface", SafeRead(inst, "BottomSurface")))
        local vel = SafeRead(inst, "AssemblyLinearVelocity")
        if typeof(vel) == "Vector3" and vel.Magnitude > 0.1 then
            table.insert(p, XmlPropVector3("Velocity", vel))
        end

        if inst:IsA("Part") then
            table.insert(p, XmlPropToken("shape", SafeRead(inst, "Shape")))
        elseif inst:IsA("MeshPart") then
            table.insert(p, XmlPropContent("MeshId", SafeRead(inst, "MeshId")))
            table.insert(p, XmlPropContent("TextureID", SafeRead(inst, "TextureID")))
        elseif inst:IsA("SpawnLocation") then
            table.insert(p, XmlPropBool("Neutral", SafeRead(inst, "Neutral") ~= false))
            table.insert(p, XmlPropBool("AllowTeamChangeOnTouch", SafeRead(inst, "AllowTeamChangeOnTouch") == true))
            table.insert(p, XmlPropInt("Duration", SafeRead(inst, "Duration") or 0))
        elseif inst:IsA("VehicleSeat") then
            table.insert(p, XmlPropFloat("MaxSpeed", SafeRead(inst, "MaxSpeed") or 25))
            table.insert(p, XmlPropFloat("Torque", SafeRead(inst, "Torque") or 10))
            table.insert(p, XmlPropFloat("TurnSpeed", SafeRead(inst, "TurnSpeed") or 1))
        end
        return p
    end

    if inst:IsA("Model") then
        local wp = SafeRead(inst, "WorldPivot")
        if typeof(wp) == "CFrame" then
            table.insert(p, XmlPropCFrame("WorldPivotData", wp))
        end
        local pp = SafeRead(inst, "PrimaryPart")
        if typeof(pp) == "Instance" then
            table.insert(p, XmlPropRef("PrimaryPart", pp))
        end
        if inst:IsA("Tool") then
            table.insert(p, XmlPropBool("RequiresHandle", SafeRead(inst, "RequiresHandle") ~= false))
            table.insert(p, XmlPropBool("CanBeDropped", SafeRead(inst, "CanBeDropped") ~= false))
            table.insert(p, XmlPropCFrame("Grip", SafeRead(inst, "Grip")))
            table.insert(p, XmlPropContent("TextureId", SafeRead(inst, "TextureId")))
            table.insert(p, XmlPropString("ToolTip", SafeRead(inst, "ToolTip") or ""))
        end
        return p
    end

    if inst:IsA("SurfaceAppearance") then
        table.insert(p, XmlPropContent("ColorMap", SafeRead(inst, "ColorMap")))
        table.insert(p, XmlPropContent("MetalnessMap", SafeRead(inst, "MetalnessMap")))
        table.insert(p, XmlPropContent("NormalMap", SafeRead(inst, "NormalMap")))
        table.insert(p, XmlPropContent("RoughnessMap", SafeRead(inst, "RoughnessMap")))
        table.insert(p, XmlPropToken("AlphaMode", SafeRead(inst, "AlphaMode")))
        return p
    elseif inst:IsA("Decal") then
        table.insert(p, XmlPropContent("Texture", SafeRead(inst, "Texture")))
        table.insert(p, XmlPropColor3("Color3", SafeRead(inst, "Color3")))
        table.insert(p, XmlPropFloat("Transparency", SafeRead(inst, "Transparency") or 0))
        table.insert(p, XmlPropToken("Face", SafeRead(inst, "Face")))
        if inst:IsA("Texture") then
            table.insert(p, XmlPropFloat("StudsPerTileU", SafeRead(inst, "StudsPerTileU") or 2))
            table.insert(p, XmlPropFloat("StudsPerTileV", SafeRead(inst, "StudsPerTileV") or 2))
        end
        return p
    elseif inst:IsA("SpecialMesh") then
        table.insert(p, XmlPropToken("MeshType", SafeRead(inst, "MeshType")))
        table.insert(p, XmlPropContent("MeshId", SafeRead(inst, "MeshId")))
        table.insert(p, XmlPropContent("TextureId", SafeRead(inst, "TextureId")))
        table.insert(p, XmlPropVector3("Scale", SafeRead(inst, "Scale") or Vector3.one))
        table.insert(p, XmlPropVector3("Offset", SafeRead(inst, "Offset") or Vector3.zero))
        return p
    end

    if inst:IsA("WeldConstraint") then
        table.insert(p, XmlPropRef("Part0", SafeRead(inst, "Part0")))
        table.insert(p, XmlPropRef("Part1", SafeRead(inst, "Part1")))
        return p
    elseif inst:IsA("JointInstance") then
        table.insert(p, XmlPropRef("Part0", SafeRead(inst, "Part0")))
        table.insert(p, XmlPropRef("Part1", SafeRead(inst, "Part1")))
        table.insert(p, XmlPropCFrame("C0", SafeRead(inst, "C0")))
        table.insert(p, XmlPropCFrame("C1", SafeRead(inst, "C1")))
        return p
    elseif inst:IsA("Constraint") then
        table.insert(p, XmlPropRef("Attachment0", SafeRead(inst, "Attachment0")))
        table.insert(p, XmlPropRef("Attachment1", SafeRead(inst, "Attachment1")))
        table.insert(p, XmlPropBool("Enabled", SafeRead(inst, "Enabled") ~= false))
        return p
    end

    if inst:IsA("ProximityPrompt") then
        table.insert(p, XmlPropString("ActionText", SafeRead(inst, "ActionText") or "Interact"))
        table.insert(p, XmlPropString("ObjectText", SafeRead(inst, "ObjectText") or ""))
        table.insert(p, XmlPropFloat("HoldDuration", SafeRead(inst, "HoldDuration") or 0))
        table.insert(p, XmlPropFloat("MaxActivationDistance", SafeRead(inst, "MaxActivationDistance") or 10))
        table.insert(p, XmlPropBool("RequiresLineOfSight", SafeRead(inst, "RequiresLineOfSight") ~= false))
        table.insert(p, XmlPropBool("Enabled", SafeRead(inst, "Enabled") ~= false))
        table.insert(p, XmlPropToken("KeyboardKeyCode", SafeRead(inst, "KeyboardKeyCode")))
        return p
    elseif inst:IsA("ClickDetector") then
        table.insert(p, XmlPropFloat("MaxActivationDistance", SafeRead(inst, "MaxActivationDistance") or 32))
        return p
    elseif inst:IsA("Attachment") then
        table.insert(p, XmlPropCFrame("CFrame", SafeRead(inst, "CFrame")))
        return p
    elseif inst:IsA("Animation") then
        table.insert(p, XmlPropContent("AnimationId", SafeRead(inst, "AnimationId")))
        return p
    elseif inst:IsA("Sound") then
        table.insert(p, XmlPropContent("SoundId", SafeRead(inst, "SoundId")))
        table.insert(p, XmlPropFloat("Volume", SafeRead(inst, "Volume") or 0.5))
        table.insert(p, XmlPropFloat("PlaybackSpeed", SafeRead(inst, "PlaybackSpeed") or 1))
        table.insert(p, XmlPropBool("Looped", SafeRead(inst, "Looped") == true))
        return p
    end

    if inst:IsA("Light") then
        table.insert(p, XmlPropColor3("Color", SafeRead(inst, "Color")))
        table.insert(p, XmlPropFloat("Brightness", SafeRead(inst, "Brightness") or 1))
        table.insert(p, XmlPropBool("Enabled", SafeRead(inst, "Enabled") ~= false))
        table.insert(p, XmlPropBool("Shadows", SafeRead(inst, "Shadows") == true))
        if inst:IsA("PointLight") or inst:IsA("SpotLight") or inst:IsA("SurfaceLight") then
            table.insert(p, XmlPropFloat("Range", SafeRead(inst, "Range") or 8))
        end
        return p
    elseif inst:IsA("ParticleEmitter") then
        table.insert(p, XmlPropContent("Texture", SafeRead(inst, "Texture")))
        table.insert(p, XmlPropFloat("Rate", SafeRead(inst, "Rate") or 20))
        table.insert(p, XmlPropBool("Enabled", SafeRead(inst, "Enabled") ~= false))
        return p
    end

    if inst:IsA("StringValue") then
        table.insert(p, XmlPropString("Value", SafeRead(inst, "Value") or ""))
    elseif inst:IsA("IntValue") then
        table.insert(p, XmlPropInt("Value", SafeRead(inst, "Value") or 0))
    elseif inst:IsA("NumberValue") then
        table.insert(p, XmlPropDouble("Value", SafeRead(inst, "Value") or 0))
    elseif inst:IsA("BoolValue") then
        table.insert(p, XmlPropBool("Value", SafeRead(inst, "Value") == true))
    elseif inst:IsA("Color3Value") then
        table.insert(p, XmlPropColor3("Value", SafeRead(inst, "Value")))
    elseif inst:IsA("Vector3Value") then
        table.insert(p, XmlPropVector3("Value", SafeRead(inst, "Value")))
    elseif inst:IsA("CFrameValue") then
        table.insert(p, XmlPropCFrame("Value", SafeRead(inst, "Value")))
    elseif inst:IsA("ObjectValue") then
        table.insert(p, XmlPropRef("Value", SafeRead(inst, "Value")))
    elseif inst:IsA("BrickColorValue") then
        local bc = SafeRead(inst, "Value")
        if typeof(bc) == "BrickColor" then
            table.insert(p, XmlPropInt("Value", bc.Number))
        end
    end

    if inst:IsA("LayerCollector") then
        table.insert(p, XmlPropBool("Enabled", SafeRead(inst, "Enabled") ~= false))
        table.insert(p, XmlPropBool("ResetOnSpawn", SafeRead(inst, "ResetOnSpawn") ~= false))
        if inst:IsA("ScreenGui") then
            table.insert(p, XmlPropInt("DisplayOrder", SafeRead(inst, "DisplayOrder") or 0))
            table.insert(p, XmlPropBool("IgnoreGuiInset", SafeRead(inst, "IgnoreGuiInset") == true))
        elseif inst:IsA("BillboardGui") then
            table.insert(p, XmlPropUDim2("Size", SafeRead(inst, "Size")))
            table.insert(p, XmlPropVector3("StudsOffset", SafeRead(inst, "StudsOffset")))
            table.insert(p, XmlPropFloat("MaxDistance", SafeRead(inst, "MaxDistance") or 100))
            table.insert(p, XmlPropBool("AlwaysOnTop", SafeRead(inst, "AlwaysOnTop") == true))
        end
    elseif inst:IsA("GuiObject") then
        table.insert(p, XmlPropUDim2("Position", SafeRead(inst, "Position")))
        table.insert(p, XmlPropUDim2("Size", SafeRead(inst, "Size")))
        table.insert(p, XmlPropVector2("AnchorPoint", SafeRead(inst, "AnchorPoint")))
        table.insert(p, XmlPropColor3("BackgroundColor3", SafeRead(inst, "BackgroundColor3")))
        table.insert(p, XmlPropFloat("BackgroundTransparency", SafeRead(inst, "BackgroundTransparency") or 0))
        table.insert(p, XmlPropInt("BorderSizePixel", SafeRead(inst, "BorderSizePixel") or 0))
        table.insert(p, XmlPropInt("ZIndex", SafeRead(inst, "ZIndex") or 1))
        table.insert(p, XmlPropBool("Visible", SafeRead(inst, "Visible") ~= false))
        table.insert(p, XmlPropBool("ClipsDescendants", SafeRead(inst, "ClipsDescendants") == true))

        if inst:IsA("TextLabel") or inst:IsA("TextButton") or inst:IsA("TextBox") then
            table.insert(p, XmlPropString("Text", SafeRead(inst, "Text") or ""))
            table.insert(p, XmlPropColor3("TextColor3", SafeRead(inst, "TextColor3")))
            table.insert(p, XmlPropFloat("TextSize", SafeRead(inst, "TextSize") or 14))
            table.insert(p, XmlPropBool("TextScaled", SafeRead(inst, "TextScaled") == true))
            table.insert(p, XmlPropBool("TextWrapped", SafeRead(inst, "TextWrapped") == true))
            table.insert(p, XmlPropToken("TextXAlignment", SafeRead(inst, "TextXAlignment")))
            table.insert(p, XmlPropToken("TextYAlignment", SafeRead(inst, "TextYAlignment")))
        end
        if inst:IsA("ImageLabel") or inst:IsA("ImageButton") then
            table.insert(p, XmlPropContent("Image", SafeRead(inst, "Image")))
            table.insert(p, XmlPropColor3("ImageColor3", SafeRead(inst, "ImageColor3")))
            table.insert(p, XmlPropFloat("ImageTransparency", SafeRead(inst, "ImageTransparency") or 0))
        end
        if inst:IsA("ScrollingFrame") then
            table.insert(p, XmlPropUDim2("CanvasSize", SafeRead(inst, "CanvasSize")))
            table.insert(p, XmlPropInt("ScrollBarThickness", SafeRead(inst, "ScrollBarThickness") or 6))
        end
    elseif inst:IsA("UICorner") then
        table.insert(p, XmlPropUDim("CornerRadius", SafeRead(inst, "CornerRadius")))
    elseif inst:IsA("UIStroke") then
        table.insert(p, XmlPropColor3("Color", SafeRead(inst, "Color")))
        table.insert(p, XmlPropFloat("Thickness", SafeRead(inst, "Thickness") or 1))
        table.insert(p, XmlPropFloat("Transparency", SafeRead(inst, "Transparency") or 0))
    elseif inst:IsA("UIListLayout") then
        table.insert(p, XmlPropUDim("Padding", SafeRead(inst, "Padding")))
        table.insert(p, XmlPropToken("FillDirection", SafeRead(inst, "FillDirection")))
        table.insert(p, XmlPropToken("HorizontalAlignment", SafeRead(inst, "HorizontalAlignment")))
        table.insert(p, XmlPropToken("VerticalAlignment", SafeRead(inst, "VerticalAlignment")))
    elseif inst:IsA("UIPadding") then
        table.insert(p, XmlPropUDim("PaddingTop", SafeRead(inst, "PaddingTop")))
        table.insert(p, XmlPropUDim("PaddingBottom", SafeRead(inst, "PaddingBottom")))
        table.insert(p, XmlPropUDim("PaddingLeft", SafeRead(inst, "PaddingLeft")))
        table.insert(p, XmlPropUDim("PaddingRight", SafeRead(inst, "PaddingRight")))
    end

    if inst == Lighting then
        table.insert(p, XmlPropColor3("Ambient", SafeRead(inst, "Ambient")))
        table.insert(p, XmlPropColor3("OutdoorAmbient", SafeRead(inst, "OutdoorAmbient")))
        table.insert(p, XmlPropFloat("Brightness", SafeRead(inst, "Brightness") or 2))
        table.insert(p, XmlPropFloat("ClockTime", SafeRead(inst, "ClockTime") or 14))
        table.insert(p, XmlPropFloat("GeographicLatitude", SafeRead(inst, "GeographicLatitude") or 41.73))
        table.insert(p, XmlPropBool("GlobalShadows", SafeRead(inst, "GlobalShadows") ~= false))
        table.insert(p, XmlPropColor3("FogColor", SafeRead(inst, "FogColor")))
        table.insert(p, XmlPropFloat("FogStart", SafeRead(inst, "FogStart") or 0))
        table.insert(p, XmlPropFloat("FogEnd", SafeRead(inst, "FogEnd") or 100000))
    elseif inst:IsA("Sky") then
        table.insert(p, XmlPropContent("SkyboxBk", SafeRead(inst, "SkyboxBk")))
        table.insert(p, XmlPropContent("SkyboxDn", SafeRead(inst, "SkyboxDn")))
        table.insert(p, XmlPropContent("SkyboxFt", SafeRead(inst, "SkyboxFt")))
        table.insert(p, XmlPropContent("SkyboxLf", SafeRead(inst, "SkyboxLf")))
        table.insert(p, XmlPropContent("SkyboxRt", SafeRead(inst, "SkyboxRt")))
        table.insert(p, XmlPropContent("SkyboxUp", SafeRead(inst, "SkyboxUp")))
    elseif inst:IsA("Atmosphere") then
        table.insert(p, XmlPropFloat("Density", SafeRead(inst, "Density") or 0.3))
        table.insert(p, XmlPropFloat("Offset", SafeRead(inst, "Offset") or 0))
        table.insert(p, XmlPropColor3("Color", SafeRead(inst, "Color")))
        table.insert(p, XmlPropColor3("Decay", SafeRead(inst, "Decay")))
        table.insert(p, XmlPropFloat("Glare", SafeRead(inst, "Glare") or 0))
        table.insert(p, XmlPropFloat("Haze", SafeRead(inst, "Haze") or 0))
    elseif inst:IsA("BloomEffect") then
        table.insert(p, XmlPropBool("Enabled", SafeRead(inst, "Enabled") ~= false))
        table.insert(p, XmlPropFloat("Intensity", SafeRead(inst, "Intensity") or 1))
        table.insert(p, XmlPropFloat("Size", SafeRead(inst, "Size") or 24))
        table.insert(p, XmlPropFloat("Threshold", SafeRead(inst, "Threshold") or 2))
    elseif inst:IsA("ColorCorrectionEffect") then
        table.insert(p, XmlPropBool("Enabled", SafeRead(inst, "Enabled") ~= false))
        table.insert(p, XmlPropFloat("Brightness", SafeRead(inst, "Brightness") or 0))
        table.insert(p, XmlPropFloat("Contrast", SafeRead(inst, "Contrast") or 0))
        table.insert(p, XmlPropFloat("Saturation", SafeRead(inst, "Saturation") or 0))
        table.insert(p, XmlPropColor3("TintColor", SafeRead(inst, "TintColor")))
    elseif inst:IsA("Team") then
        local tc = SafeRead(inst, "TeamColor")
        if typeof(tc) == "BrickColor" then
            table.insert(p, XmlPropInt("TeamColor", tc.Number))
        end
        table.insert(p, XmlPropBool("AutoAssignable", SafeRead(inst, "AutoAssignable") ~= false))
    elseif inst == StarterPlayer then
        table.insert(p, XmlPropFloat("CharacterWalkSpeed", SafeRead(inst, "CharacterWalkSpeed") or 16))
        table.insert(p, XmlPropFloat("CharacterJumpPower", SafeRead(inst, "CharacterJumpPower") or 50))
        table.insert(p, XmlPropBool("CharacterUseJumpPower", SafeRead(inst, "CharacterUseJumpPower") ~= false))
        table.insert(p, XmlPropFloat("CameraMaxZoomDistance", SafeRead(inst, "CameraMaxZoomDistance") or 128))
        table.insert(p, XmlPropFloat("CameraMinZoomDistance", SafeRead(inst, "CameraMinZoomDistance") or 0.5))
    end

    return p
end

-- ============================================================================
-- 9. FULL 4-PASS EXPORT PIPELINE (STREAM -> ALL SCRIPTS -> REMOTE API -> .RBXLX)
-- ============================================================================
local AllowedRootServices = {
    { Service = Workspace, ClassName = "Workspace" },
    { Service = Lighting, ClassName = "Lighting" },
    { Service = ReplicatedStorage, ClassName = "ReplicatedStorage" },
    { Service = ReplicatedFirst, ClassName = "ReplicatedFirst" },
    { Service = StarterGui, ClassName = "StarterGui" },
    { Service = StarterPack, ClassName = "StarterPack" },
    { Service = StarterPlayer, ClassName = "StarterPlayer" },
    { Service = Teams, ClassName = "Teams" },
    { Service = SoundService, ClassName = "SoundService" },
}

local SkipClassesInRBXLX = {
    Camera = true,
    TouchTransmitter = true,
    Player = true,
    CoreGui = true,
}

local function ExportFullMapToRBXLX(progressCb)
    if State.IsExporting then return end
    State.IsExporting = true
    ReferentCounter = 0
    table.clear(ReferentMap)

    local startTime = os.clock()
    local placeId = tostring(game.PlaceId)
    local mapTitle = GetMapTitleSafe()
    local scopeMode = Config.CopyScope
    local folder = "BimSakSin_RBXLX_" .. placeId
    local rbxlxFile = folder .. "/BimSakSin_FullMap_" .. placeId .. ".rbxlx"
    local allScriptsFile = folder .. "/BimSakSin_AllScripts_" .. placeId .. ".lua"
    local guideFile = folder .. "/BimSakSin_ScriptGuide_" .. placeId .. ".txt"
    local replayFile = folder .. "/BimSakSin_RemoteReplay_" .. placeId .. ".lua"

    if Cap.makefolder and Cap.isfolder and not Cap.isfolder(folder) then
        pcall(Cap.makefolder, folder)
    end

    -- STEP 0: Stream entire map chunks if enabled so far-away areas & scripts are loaded
    local streamedPoints = 0
    if (Config.AutoStreamFullMap or scopeMode == "DEEP_STREAM_ALL") and scopeMode ~= "SCRIPTS_AND_API_ONLY" then
        streamedPoints = StreamEntireMapAsync(progressCb)
    end

    -- Collect ALL scripts across services, PlayerGui, PlayerScripts, Backpack, getscripts(), getloadedmodules(), getnilinstances()
    local allScripts = {}
    local seenScripts = {}
    local scriptMetaMap = {}

    local function RegisterScriptCandidate(inst)
        if typeof(inst) ~= "Instance" or not inst:IsA("LuaSourceContainer") or seenScripts[inst] then
            return
        end
        if IsOurProtectedInstance(inst) then
            return
        end
        for _, plr in ipairs(Players:GetPlayers()) do
            if plr ~= Players.LocalPlayer and plr.Character and inst:IsDescendantOf(plr.Character) then
                return
            end
        end
        seenScripts[inst] = true
        table.insert(allScripts, inst)
    end

    local function CollectScriptsFrom(root)
        if not root then return end
        for _, inst in ipairs(root:GetDescendants()) do
            if inst:IsA("LuaSourceContainer") then
                RegisterScriptCandidate(inst)
            end
        end
    end

    for _, entry in ipairs(AllowedRootServices) do
        CollectScriptsFrom(entry.Service)
    end
    local LocalPlayer = Players.LocalPlayer
    if LocalPlayer then
        CollectScriptsFrom(LocalPlayer:FindFirstChild("PlayerGui"))
        CollectScriptsFrom(LocalPlayer:FindFirstChild("PlayerScripts"))
        CollectScriptsFrom(LocalPlayer:FindFirstChild("Backpack"))
        CollectScriptsFrom(LocalPlayer.Character)
    end

    if Config.IncludeNilScripts then
        if Cap.getscripts then
            local okS, scrs = pcall(Cap.getscripts)
            if okS and type(scrs) == "table" then
                for _, s in ipairs(scrs) do RegisterScriptCandidate(s) end
            end
        end
        if Cap.getloadedmodules then
            local okM, mods = pcall(Cap.getloadedmodules)
            if okM and type(mods) == "table" then
                for _, m in ipairs(mods) do RegisterScriptCandidate(m) end
            end
        end
        if Cap.getnilinstances then
            local okN, nils = pcall(Cap.getnilinstances)
            if okN and type(nils) == "table" then
                for _, ni in ipairs(nils) do
                    if typeof(ni) == "Instance" then
                        if ni:IsA("LuaSourceContainer") then
                            RegisterScriptCandidate(ni)
                        end
                        CollectScriptsFrom(ni)
                    end
                end
            end
        end
    end

    -- PASS 1: Decompile & inspect ALL Client Scripts & ModuleScripts in detail
    local decompiledClientEntries = {}
    local clientRawSources = {}
    local undecompiledServerScripts = {}
    local decompiledCount = 0
    local synthesizedCount = 0

    for idx, scr in ipairs(allScripts) do
        if progressCb and idx % 2 == 1 then
            progressCb(string.format("Pass 1 - Decompile & Analisa Script %d/%d: %s", idx, #allScripts, scr.Name))
        end
        if idx % 4 == 0 then task.wait() end

        local rawSrc, okDecompile, diag = DecompileSafe(scr)
        if okDecompile then
            decompiledCount += 1
            table.insert(clientRawSources, rawSrc)
            table.insert(decompiledClientEntries, {
                Script = scr,
                Name = scr.Name,
                Path = GetInstancePath(scr),
                RawSource = rawSrc,
            })
            scriptMetaMap[scr] = AnalyzeClientScriptMetadata(scr, rawSrc, diag)
        else
            if #rawSrc > 0 then
                table.insert(decompiledClientEntries, {
                    Script = scr,
                    Name = scr.Name,
                    Path = GetInstancePath(scr),
                    RawSource = rawSrc,
                })
            end
            table.insert(undecompiledServerScripts, { Script = scr, Diag = diag })
        end
    end

    -- PASS 2: Deep Remote & Module API Inspection (Static + Live Two-Way Spy)
    if progressCb then
        progressCb("Pass 2 - Memetakan Seluruh RemoteEvent, RemoteFunction & Module API...")
    end
    task.wait()
    local _, remoteOrderedList = BuildCompleteRemoteAPIRegistry(AllowedRootServices, decompiledClientEntries, progressCb)
    local moduleApis = ExtractModuleScriptAPIs(decompiledClientEntries)

    -- PASS 3: Smart-Synthesize every Server Script on Parts/Models/Tools using full context + APIs
    local combinedClientText = table.concat(clientRawSources, "\n")
    for idx, item in ipairs(undecompiledServerScripts) do
        local srvScr = item.Script
        if progressCb and idx % 2 == 1 then
            progressCb(string.format("Pass 3 - Smart AI Synthesize Script Part %d/%d: %s", idx, #undecompiledServerScripts, srvScr.Name))
        end
        if idx % 4 == 0 then task.wait() end

        if Config.SmartSynthesizePartScripts then
            synthesizedCount += 1
            scriptMetaMap[srvScr] = SynthesizeSmartServerScript(srvScr, combinedClientText, remoteOrderedList, item.Diag)
        else
            scriptMetaMap[srvScr] = {
                Name = srvScr.Name,
                ClassName = srvScr.ClassName,
                Path = GetInstancePath(srvScr),
                Category = "Server Script (Empty)",
                PurposeSummary = "Server script tidak tereplikasi",
                RemoteSummary = "-",
                DependenciesSummary = "-",
                FunctionsSummary = "-",
                LineCount = 1,
                AnnotatedSource = "-- Server script tidak tereplikasi ke client",
                IsSynthesized = false,
            }
        end
    end

    -- Build Detailed Script Guide & Complete All-Scripts Source Dump
    local guideScriptList = {}
    local allScriptsDumpLines = {
        "--[[",
        "    ============================================================================",
        "    BIMSAKSIN HUB - COMPLETE ALL-SCRIPTS SOURCE CODE DUMP",
        "    Map Name    : " .. mapTitle,
        "    PlaceId     : " .. placeId,
        "    Total Script: " .. tostring(#allScripts) .. " (" .. tostring(decompiledCount) .. " Decompiled, " .. tostring(synthesizedCount) .. " Auto-Synthesized)",
        "    ============================================================================",
        "]]",
        "",
    }

    for idx, scr in ipairs(allScripts) do
        local meta = scriptMetaMap[scr]
        if meta then
            local badge = meta.IsSynthesized and "[AUTO-SYNTHESIZED]" or "[DECOMPILED]"
            table.insert(guideScriptList, string.format(
                "[%03d] %s %s (%s) - %d baris\n      Lokasi   : %s\n      Kategori : %s\n      Kegunaan : %s\n      Remotes  : %s\n      Require  : %s\n      Fungsi   : %s",
                idx, badge, meta.Name, meta.ClassName, meta.LineCount or 0,
                meta.Path, meta.Category, meta.PurposeSummary, meta.RemoteSummary,
                meta.DependenciesSummary or "-", meta.FunctionsSummary or "-"
            ))

            table.insert(allScriptsDumpLines, string.format(
                "-- ============================================================================\n-- SCRIPT [%03d/%03d] %s %s (%s)\n-- PATH: %s\n-- ============================================================================",
                idx, #allScripts, badge, meta.Name, meta.ClassName, meta.Path
            ))
            table.insert(allScriptsDumpLines, meta.AnnotatedSource)
            table.insert(allScriptsDumpLines, "\n")
        end
    end

    -- Build Detailed Remote & API Documentation Section
    local guideRemoteList = {}
    local liveObservedCount = 0
    for idx, rEntry in ipairs(remoteOrderedList) do
        if rEntry.LiveData then liveObservedCount += 1 end
        local detail = {
            string.format("[%03d] %s (%s)", idx, rEntry.Path, rEntry.ClassName),
            string.format("      Kategori   : %s", rEntry.InferredCategory),
            string.format("      Arah       : %s", rEntry.Direction),
        }
        if #rEntry.StaticCalls > 0 then
            table.insert(detail, string.format("      Pemanggilan Statis di Client (%d ditemukan):", #rEntry.StaticCalls))
            for i = 1, math.min(#rEntry.StaticCalls, 4) do
                local sc = rEntry.StaticCalls[i]
                table.insert(detail, string.format("        - [%s] %s", sc.ScriptPath, sc.Line))
                table.insert(detail, string.format("          Parameter: %s", sc.ArgHint))
            end
        end
        if #rEntry.StaticListeners > 0 then
            table.insert(detail, string.format("      Listener Client (%d ditemukan):", #rEntry.StaticListeners))
            for i = 1, math.min(#rEntry.StaticListeners, 3) do
                local sl = rEntry.StaticListeners[i]
                table.insert(detail, string.format("        - [%s] %s", sl.ScriptPath, sl.Line))
            end
        end
        if rEntry.LiveData then
            table.insert(detail, string.format("      LIVE SPY TELEMETRY (Total: %d | Out: %d | In: %d):",
                rEntry.LiveData.CallCount, rEntry.LiveData.OutgoingCount, rEntry.LiveData.IncomingCount))
            table.insert(detail, "        - Arg Schema : " .. FormatSchemaSummary(rEntry.LiveData.ArgSchemas))
            if rEntry.LiveData.LastReturnLua then
                table.insert(detail, "        - Return Val : " .. rEntry.LiveData.LastReturnLua)
            end
            for sIdx, sm in ipairs(rEntry.LiveData.Samples) do
                table.insert(detail, string.format("        - Sample #%d [%s] (Caller: %s): %s",
                    sIdx, sm.Direction, sm.Caller, sm.Replay:gsub("\n", " | ")))
            end
        else
            table.insert(detail, "      LIVE SPY TELEMETRY : Belum terpanggil selama sesi berjalan (terpetakan secara statis)")
        end
        table.insert(guideRemoteList, table.concat(detail, "\n"))
    end

    local guideModuleApiList = {}
    for idx, m in ipairs(moduleApis) do
        table.insert(guideModuleApiList, string.format(
            "[%03d] %s\n      Lokasi : %s\n      Fungsi : %s",
            idx, m.Name, m.Path, (#m.Methods > 0 and table.concat(m.Methods, ", ") or "(Tabel Data / Konfigurasi)")
        ))
    end

    -- PASS 4: Build Native Roblox Studio .rbxlx XML Tree (unless SCRIPTS_AND_API_ONLY)
    local attrRecords = {}
    local tagRecords = {}
    local instanceCount = 0
    local rbxlxWritten = false

    if scopeMode ~= "SCRIPTS_AND_API_ONLY" then
        local xml = {
            '<?xml version="1.0" encoding="utf-8"?>',
            '<roblox xmlns:xmime="http://www.w3.org/2005/05/xmlmime" xmlns:xsi="http://www.w3.org/2001/XMLSchema-instance" xsi:noNamespaceSchemaLocation="http://www.roblox.com/roblox.xsd" version="4">',
            '  <Meta name="ExplicitAutoJoints">true</Meta>',
            '  <External>null</External>',
            '  <External>nil</External>',
        }

        local function ShouldSkipInstance(inst)
            if SkipClassesInRBXLX[inst.ClassName] then
                return true
            end
            for _, plr in ipairs(Players:GetPlayers()) do
                if plr.Character and inst == plr.Character then
                    return true
                end
            end
            if IsOurProtectedInstance(inst) then
                return true
            end
            return false
        end

        local visitedTree = {}
        local function SerializeTree(inst, depth)
            if ShouldSkipInstance(inst) or visitedTree[inst] then return end
            visitedTree[inst] = true
            instanceCount += 1
            if instanceCount % 450 == 0 then
                if progressCb then
                    progressCb(string.format("Pass 4 - Membangun .rbxlx Keseluruhan Map... (%d objek)", instanceCount))
                end
                task.wait()
            end

            local slashPath = GetSlashPath(inst)
            local okAttr, attrs = pcall(function() return inst:GetAttributes() end)
            if okAttr and type(attrs) == "table" then
                for k, v in pairs(attrs) do
                    table.insert(attrRecords, {
                        Path = slashPath,
                        Key = tostring(k),
                        ValueLua = SerializeLuaValue(v, 0, {}),
                    })
                end
            end
            local okTag, tags = pcall(function() return CollectionService:GetTags(inst) end)
            if okTag and type(tags) == "table" then
                for _, tg in ipairs(tags) do
                    table.insert(tagRecords, { Path = slashPath, Tag = tostring(tg) })
                end
            end

            local pad = string.rep("  ", depth)
            local ref = GetOrCreateReferent(inst)
            table.insert(xml, string.format('%s<Item class="%s" referent="%s">', pad, EscapeXml(inst.ClassName), ref))
            table.insert(xml, pad .. "  <Properties>")
            for _, propLine in ipairs(SerializeInstanceProperties(inst, scriptMetaMap)) do
                table.insert(xml, pad .. "    " .. propLine)
            end
            table.insert(xml, pad .. "  </Properties>")

            for _, child in ipairs(inst:GetChildren()) do
                SerializeTree(child, depth + 1)
            end

            -- Sisipkan ReplicatedStorage.BimSakSin_RemoteAPI_Registry & BimSakSin_RecoveredNilScripts di dalam ReplicatedStorage
            if inst == ReplicatedStorage then
                if Config.EmbedRemoteRegistryModule then
                    local regModCode = BuildRemoteRegistryModuleCode(remoteOrderedList, moduleApis)
                    table.insert(xml, pad .. string.format('  <Item class="ModuleScript" referent="%s">', NextReferent()))
                    table.insert(xml, pad .. "    <Properties>")
                    table.insert(xml, pad .. '      <string name="Name">BimSakSin_RemoteAPI_Registry</string>')
                    table.insert(xml, pad .. '      <ProtectedString name="Source">' .. WrapCData(regModCode) .. '</ProtectedString>')
                    table.insert(xml, pad .. "    </Properties>")
                    table.insert(xml, pad .. "  </Item>")
                end
                local orphanInRep = {}
                for _, scr in ipairs(allScripts) do
                    if not ReferentMap[scr] then
                        table.insert(orphanInRep, scr)
                    end
                end
                if #orphanInRep > 0 then
                    table.insert(xml, pad .. string.format('  <Item class="Folder" referent="%s">', NextReferent()))
                    table.insert(xml, pad .. '    <Properties><string name="Name">BimSakSin_RecoveredNilScripts</string></Properties>')
                    for _, mod in ipairs(orphanInRep) do
                        local meta = scriptMetaMap[mod]
                        local safeClass = (mod:IsA("LocalScript") or mod:IsA("ModuleScript") or mod:IsA("Script")) and mod.ClassName or "ModuleScript"
                        table.insert(xml, pad .. string.format('    <Item class="%s" referent="%s">', EscapeXml(safeClass), GetOrCreateReferent(mod)))
                        table.insert(xml, pad .. '      <Properties>')
                        table.insert(xml, pad .. '        ' .. XmlPropString("Name", mod.Name))
                        table.insert(xml, pad .. '        ' .. XmlPropProtectedString("Source", meta and meta.AnnotatedSource or ""))
                        table.insert(xml, pad .. '      </Properties>')
                        table.insert(xml, pad .. '    </Item>')
                    end
                    table.insert(xml, pad .. '  </Item>')
                end
            end

            -- Gabungkan GUI aktif dari PlayerGui ke StarterGui
            if inst == StarterGui and Config.IncludePlayerGuiMerge and LocalPlayer and LocalPlayer:FindFirstChild("PlayerGui") then
                local existingNames = {}
                for _, c in ipairs(StarterGui:GetChildren()) do
                    existingNames[c.Name] = true
                end
                for _, pguiChild in ipairs(LocalPlayer.PlayerGui:GetChildren()) do
                    if pguiChild:IsA("ScreenGui") and not existingNames[pguiChild.Name] and not IsOurProtectedInstance(pguiChild) then
                        existingNames[pguiChild.Name] = true
                        SerializeTree(pguiChild, depth + 1)
                    end
                end
            end

            -- Gabungkan Tools dari Backpack aktif ke StarterPack
            if inst == StarterPack and Config.IncludePlayerScriptsMerge and LocalPlayer and LocalPlayer:FindFirstChild("Backpack") then
                local existingTools = {}
                for _, c in ipairs(StarterPack:GetChildren()) do
                    existingTools[c.Name] = true
                end
                for _, toolChild in ipairs(LocalPlayer.Backpack:GetChildren()) do
                    if not existingTools[toolChild.Name] then
                        existingTools[toolChild.Name] = true
                        SerializeTree(toolChild, depth + 1)
                    end
                end
            end

            -- Gabungkan seluruh runtime PlayerScripts ke StarterPlayerScripts (baik saat folder sudah ada maupun belum)
            if Config.IncludePlayerScriptsMerge and LocalPlayer and LocalPlayer:FindFirstChild("PlayerScripts") then
                local sps = StarterPlayer:FindFirstChild("StarterPlayerScripts")
                if sps and inst == sps then
                    local existingPs = {}
                    for _, c in ipairs(sps:GetChildren()) do
                        existingPs[c.Name] = true
                    end
                    for _, psChild in ipairs(LocalPlayer.PlayerScripts:GetChildren()) do
                        if not existingPs[psChild.Name] and not IsOurProtectedInstance(psChild) then
                            existingPs[psChild.Name] = true
                            SerializeTree(psChild, depth + 1)
                        end
                    end
                elseif not sps and inst == StarterPlayer then
                    table.insert(xml, pad .. string.format('  <Item class="StarterPlayerScripts" referent="%s">', NextReferent()))
                    table.insert(xml, pad .. '    <Properties><string name="Name">StarterPlayerScripts</string></Properties>')
                    for _, psChild in ipairs(LocalPlayer.PlayerScripts:GetChildren()) do
                        if not IsOurProtectedInstance(psChild) then
                            SerializeTree(psChild, depth + 2)
                        end
                    end
                    table.insert(xml, pad .. '  </Item>')
                end
            end

            table.insert(xml, pad .. "</Item>")
        end

        for _, entry in ipairs(AllowedRootServices) do
            SerializeTree(entry.Service, 1)
        end

        -- Inject Remote-Aware Master Orchestrator + Terrain Voxels into ServerScriptService
        if Config.GenerateServerOrchestrator then
            local terrainVoxels = SampleTerrainVoxelCommands()
            local orchCode = BuildMasterOrchestratorCode(attrRecords, tagRecords, remoteOrderedList, terrainVoxels)
            table.insert(xml, string.format('  <Item class="ServerScriptService" referent="%s">', NextReferent()))
            table.insert(xml, '    <Properties><string name="Name">ServerScriptService</string></Properties>')
            table.insert(xml, string.format('    <Item class="Script" referent="%s">', NextReferent()))
            table.insert(xml, '      <Properties>')
            table.insert(xml, '        <string name="Name">BimSakSin_MasterOrchestrator</string>')
            table.insert(xml, '        <bool name="Disabled">false</bool>')
            table.insert(xml, '        <ProtectedString name="Source">' .. WrapCData(orchCode) .. '</ProtectedString>')
            table.insert(xml, '      </Properties>')
            table.insert(xml, '    </Item>')
            table.insert(xml, '  </Item>')
        end

        -- BimSakSin_RecoveredNilScripts sudah disisipkan rapi di dalam ReplicatedStorage

        table.insert(xml, "</roblox>")

        local rbxlxContent = table.concat(xml, "\n")
        if Cap.writefile then
            pcall(Cap.writefile, rbxlxFile, rbxlxContent)
            rbxlxWritten = true
        end
    end

    local allScriptsContent = table.concat(allScriptsDumpLines, "\n")
    local replayLuaContent = BuildStandaloneRemoteReplayLua(remoteOrderedList, moduleApis)

    local guideContent = table.concat({
        "================================================================================",
        "BIMSAKSIN HUB - PANDUAN LENGKAP KESELURUHAN MAP (.RBXLX), SCRIPT & REMOTE API",
        "================================================================================",
        "Nama Map             : " .. mapTitle,
        "PlaceId              : " .. placeId,
        "Mode Copy            : " .. scopeMode,
        "Titik Stream Map     : " .. tostring(streamedPoints),
        "Waktu Copy           : " .. os.date("%Y-%m-%d %H:%M:%S"),
        "Durasi Proses        : " .. string.format("%.2f detik", os.clock() - startTime),
        "Total Objek 3D       : " .. tostring(instanceCount),
        "Total Semua Script   : " .. tostring(#allScripts) .. " (" .. tostring(decompiledCount) .. " Decompiled, " .. tostring(synthesizedCount) .. " Auto-Synthesized)",
        "Total Remote & Bind  : " .. tostring(#remoteOrderedList) .. " (" .. tostring(liveObservedCount) .. " terekam live)",
        "Total Module API     : " .. tostring(#moduleApis),
        "File Studio (.rbxlx) : " .. (rbxlxWritten and rbxlxFile or "(Mode SCRIPTS_AND_API_ONLY)"),
        "File Semua Script    : " .. allScriptsFile,
        "File Remote Replay   : " .. replayFile,
        "",
        "================================================================================",
        "BAGIAN 1: DOKUMENTASI DETAIL SELURUH REMOTE EVENT, REMOTE FUNCTION & BINDABLE",
        "================================================================================",
        (#guideRemoteList > 0 and table.concat(guideRemoteList, "\n--------------------------------------------------------------------------------\n") or "(Tidak ada Remote ditemukan)"),
        "",
        "================================================================================",
        "BAGIAN 2: DAFTAR MODULE SCRIPT API & KONFIGURASI INTERNAL MAP",
        "================================================================================",
        (#guideModuleApiList > 0 and table.concat(guideModuleApiList, "\n--------------------------------------------------------------------------------\n") or "(Tidak ada Module API ditemukan)"),
        "",
        "================================================================================",
        "BAGIAN 3: DAFTAR LENGKAP & ANALISIS DETAIL SELURUH SCRIPT DI DALAM MAP",
        "================================================================================",
        (#guideScriptList > 0 and table.concat(guideScriptList, "\n--------------------------------------------------------------------------------\n") or "(Tidak ada script ditemukan)"),
    }, "\n")

    if Cap.writefile then
        pcall(Cap.writefile, allScriptsFile, allScriptsContent)
        pcall(Cap.writefile, guideFile, guideContent)
        pcall(Cap.writefile, replayFile, replayLuaContent)
    end

    State.LastSavedRBXLX = rbxlxWritten and rbxlxFile or allScriptsFile
    State.LastSavedAllScripts = allScriptsFile
    State.LastSavedGuide = guideFile
    State.LastSavedReplay = replayFile
    State.LastSummaryText = guideContent
    State.IsExporting = false
    State.AutoRunDone = true

    return {
        MapTitle = mapTitle,
        RBXLX = rbxlxWritten and rbxlxFile or allScriptsFile,
        AllScripts = allScriptsFile,
        Guide = guideFile,
        Replay = replayFile,
        Instances = instanceCount,
        TotalScripts = #allScripts,
        Decompiled = decompiledCount,
        Synthesized = synthesizedCount,
        Remotes = #remoteOrderedList,
        LiveRemotes = liveObservedCount,
        ModuleAPIs = #moduleApis,
        Duration = os.clock() - startTime,
    }
end

-- ============================================================================
-- 9B. REMOTE COPY ANTI-FREEZE PRO DETAIL (STREAMING DISK-CHUNKED >2GB SAFE)
-- ============================================================================
local function CreateStreamingDiskWriter(filePath)
    local writer = {
        FilePath = filePath,
        CanStreamAppend = (Cap.writefile ~= nil and Cap.appendfile ~= nil),
        ChunkBuf = {},
        ChunkItems = 0,
        ChunkBytes = 0,
        TotalBytes = 0,
        FallbackChunks = {},
    }

    if Cap.writefile then
        pcall(Cap.writefile, filePath, "")
    end

    function writer:WriteLine(line)
        local s = tostring(line)
        self.ChunkItems += 1
        self.ChunkBytes += #s + 1
        self.TotalBytes += #s + 1
        table.insert(self.ChunkBuf, s)

        if self.ChunkItems >= (Config.ProDetailChunkFlushCount or 220) or self.ChunkBytes >= 131072 then
            self:Flush()
        end
    end

    function writer:Flush()
        if #self.ChunkBuf == 0 then return end
        local payload = table.concat(self.ChunkBuf, "\n") .. "\n"
        table.clear(self.ChunkBuf)
        self.ChunkItems = 0
        self.ChunkBytes = 0

        if self.CanStreamAppend then
            local ok = pcall(Cap.appendfile, self.FilePath, payload)
            if not ok then
                self.CanStreamAppend = false
                table.insert(self.FallbackChunks, payload)
            end
        else
            table.insert(self.FallbackChunks, payload)
        end
    end

    function writer:Close()
        self:Flush()
        if not self.CanStreamAppend and Cap.writefile and #self.FallbackChunks > 0 then
            pcall(Cap.writefile, self.FilePath, table.concat(self.FallbackChunks, ""))
            table.clear(self.FallbackChunks)
        end
        return self.TotalBytes
    end

    return writer
end

local function SerializeProDetailExtraProperties(inst, props)
    -- Pro Detail tambahan (tanpa mengubah SerializeInstanceProperties lama)
    if inst:IsA("BasePart") then
        table.insert(props, XmlPropBool("Massless", SafeRead(inst, "Massless") == true))
        table.insert(props, XmlPropBool("EnableFluidForces", SafeRead(inst, "EnableFluidForces") ~= false))
        local rotVel = SafeRead(inst, "AssemblyAngularVelocity")
        if typeof(rotVel) == "Vector3" and rotVel.Magnitude > 0.1 then
            table.insert(props, XmlPropVector3("RotVelocity", rotVel))
        end
        if inst:IsA("MeshPart") then
            table.insert(props, XmlPropToken("CollisionFidelity", SafeRead(inst, "CollisionFidelity")))
            table.insert(props, XmlPropToken("RenderFidelity", SafeRead(inst, "RenderFidelity")))
            table.insert(props, XmlPropBool("DoubleSided", SafeRead(inst, "DoubleSided") == true))
        elseif inst:IsA("TrussPart") then
            table.insert(props, XmlPropToken("Style", SafeRead(inst, "Style")))
        elseif inst:IsA("Seat") then
            table.insert(props, XmlPropBool("Disabled", SafeRead(inst, "Disabled") == true))
        end
    elseif inst:IsA("Humanoid") then
        table.insert(props, XmlPropFloat("WalkSpeed", SafeRead(inst, "WalkSpeed") or 16))
        table.insert(props, XmlPropFloat("JumpPower", SafeRead(inst, "JumpPower") or 50))
        table.insert(props, XmlPropFloat("JumpHeight", SafeRead(inst, "JumpHeight") or 7.2))
        table.insert(props, XmlPropBool("UseJumpPower", SafeRead(inst, "UseJumpPower") ~= false))
        table.insert(props, XmlPropFloat("MaxHealth", SafeRead(inst, "MaxHealth") or 100))
        table.insert(props, XmlPropFloat("Health", SafeRead(inst, "Health") or 100))
        table.insert(props, XmlPropFloat("HipHeight", SafeRead(inst, "HipHeight") or 0))
        table.insert(props, XmlPropToken("RigType", SafeRead(inst, "RigType")))
    elseif inst:IsA("Highlight") then
        table.insert(props, XmlPropBool("Enabled", SafeRead(inst, "Enabled") ~= false))
        table.insert(props, XmlPropColor3("FillColor", SafeRead(inst, "FillColor")))
        table.insert(props, XmlPropFloat("FillTransparency", SafeRead(inst, "FillTransparency") or 0.5))
        table.insert(props, XmlPropColor3("OutlineColor", SafeRead(inst, "OutlineColor")))
        table.insert(props, XmlPropFloat("OutlineTransparency", SafeRead(inst, "OutlineTransparency") or 0))
    elseif inst:IsA("Beam") then
        table.insert(props, XmlPropRef("Attachment0", SafeRead(inst, "Attachment0")))
        table.insert(props, XmlPropRef("Attachment1", SafeRead(inst, "Attachment1")))
        table.insert(props, XmlPropContent("Texture", SafeRead(inst, "Texture")))
        table.insert(props, XmlPropFloat("Width0", SafeRead(inst, "Width0") or 1))
        table.insert(props, XmlPropFloat("Width1", SafeRead(inst, "Width1") or 1))
        table.insert(props, XmlPropBool("Enabled", SafeRead(inst, "Enabled") ~= false))
    elseif inst:IsA("Trail") then
        table.insert(props, XmlPropRef("Attachment0", SafeRead(inst, "Attachment0")))
        table.insert(props, XmlPropRef("Attachment1", SafeRead(inst, "Attachment1")))
        table.insert(props, XmlPropContent("Texture", SafeRead(inst, "Texture")))
        table.insert(props, XmlPropFloat("Lifetime", SafeRead(inst, "Lifetime") or 2))
        table.insert(props, XmlPropBool("Enabled", SafeRead(inst, "Enabled") ~= false))
    elseif inst:IsA("SurfaceGui") then
        table.insert(props, XmlPropToken("Face", SafeRead(inst, "Face")))
        table.insert(props, XmlPropBool("AlwaysOnTop", SafeRead(inst, "AlwaysOnTop") == true))
        table.insert(props, XmlPropFloat("PixelsPerStud", SafeRead(inst, "PixelsPerStud") or 50))
    elseif inst:IsA("UIGradient") then
        table.insert(props, XmlPropFloat("Rotation", SafeRead(inst, "Rotation") or 0))
        table.insert(props, XmlPropBool("Enabled", SafeRead(inst, "Enabled") ~= false))
    elseif inst:IsA("UIAspectRatioConstraint") then
        table.insert(props, XmlPropFloat("AspectRatio", SafeRead(inst, "AspectRatio") or 1))
    end
end

local function ExportProDetailAntiFreezeToRBXLX(progressCb)
    if State.IsExporting then return end
    State.IsExporting = true
    ReferentCounter = 0
    table.clear(ReferentMap)

    local startTime = os.clock()
    local budgetSeconds = math.max(0.006, (Config.ProDetailFrameBudgetMs or 12) / 1000)
    local lastYield = os.clock()

    local yieldTick = 0
    local function YieldIfNeeded(statusText)
        if os.clock() - lastYield >= budgetSeconds then
            yieldTick += 1
            if Config.StealthAntiDetect and yieldTick % 6 == 0 then
                pcall(function() collectgarbage("step", 240) end)
            end
            if progressCb and statusText then
                progressCb(statusText)
            end
            task.wait()
            lastYield = os.clock()
        end
    end

    local placeId = tostring(game.PlaceId)
    local mapTitle = GetMapTitleSafe()
    local folder = "BimSakSin_RBXLX_" .. placeId
    local proRbxlxFile = folder .. "/BimSakSin_ProDetail_" .. placeId .. ".rbxlx"
    local allScriptsFile = folder .. "/BimSakSin_AllScripts_" .. placeId .. ".lua"
    local guideFile = folder .. "/BimSakSin_ScriptGuide_" .. placeId .. ".txt"
    local replayFile = folder .. "/BimSakSin_RemoteReplay_" .. placeId .. ".lua"

    if Cap.makefolder and Cap.isfolder and not Cap.isfolder(folder) then
        pcall(Cap.makefolder, folder)
    end

    -- STEP 0: Full-map Streaming sweep dengan jeda frame-budget aman
    local streamedPoints = 0
    if Config.AutoStreamFullMap then
        streamedPoints = StreamEntireMapAsync(function(msg)
            if progressCb then
                progressCb("[Pro Detail Anti-Freeze] " .. msg)
            end
        end)
    end
    lastYield = os.clock()

    -- STEP 1: Kumpulkan seluruh script & module secara bertahap tanpa freeze
    local allScripts = {}
    local seenScripts = {}
    local scriptMetaMap = {}

    local function RegisterScriptCandidate(inst)
        if typeof(inst) ~= "Instance" or not inst:IsA("LuaSourceContainer") or seenScripts[inst] then
            return
        end
        if IsOurProtectedInstance(inst) then
            return
        end
        for _, plr in ipairs(Players:GetPlayers()) do
            if plr ~= Players.LocalPlayer and plr.Character and inst:IsDescendantOf(plr.Character) then
                return
            end
        end
        seenScripts[inst] = true
        table.insert(allScripts, inst)
    end

    local function CollectScriptsFrom(root, label)
        if not root then return end
        local descendants = root:GetDescendants()
        for i, inst in ipairs(descendants) do
            if not State.Alive then break end
            if inst:IsA("LuaSourceContainer") then
                RegisterScriptCandidate(inst)
            end
            if i % 250 == 0 then
                YieldIfNeeded(string.format("[Pro Detail] Scan Script di %s (%d/%d)...", label, i, #descendants))
            end
        end
    end

    for _, entry in ipairs(AllowedRootServices) do
        CollectScriptsFrom(entry.Service, entry.ClassName)
    end
    local LocalPlayer = Players.LocalPlayer
    if LocalPlayer then
        CollectScriptsFrom(LocalPlayer:FindFirstChild("PlayerGui"), "PlayerGui")
        CollectScriptsFrom(LocalPlayer:FindFirstChild("PlayerScripts"), "PlayerScripts")
        CollectScriptsFrom(LocalPlayer:FindFirstChild("Backpack"), "Backpack")
        CollectScriptsFrom(LocalPlayer.Character, "Character")
    end

    if Config.IncludeNilScripts then
        if Cap.getscripts then
            local okS, scrs = pcall(Cap.getscripts)
            if okS and type(scrs) == "table" then
                for i, s in ipairs(scrs) do
                    RegisterScriptCandidate(s)
                    if i % 100 == 0 then YieldIfNeeded("[Pro Detail] Memeriksa getscripts()...") end
                end
            end
        end
        if Cap.getloadedmodules then
            local okM, mods = pcall(Cap.getloadedmodules)
            if okM and type(mods) == "table" then
                for i, m in ipairs(mods) do
                    RegisterScriptCandidate(m)
                    if i % 100 == 0 then YieldIfNeeded("[Pro Detail] Memeriksa getloadedmodules()...") end
                end
            end
        end
        if Cap.getnilinstances then
            local okN, nils = pcall(Cap.getnilinstances)
            if okN and type(nils) == "table" then
                for i, ni in ipairs(nils) do
                    if typeof(ni) == "Instance" then
                        if ni:IsA("LuaSourceContainer") then
                            RegisterScriptCandidate(ni)
                        end
                        CollectScriptsFrom(ni, "NilInstance")
                    end
                    if i % 100 == 0 then YieldIfNeeded("[Pro Detail] Memeriksa getnilinstances()...") end
                end
            end
        end
    end

    -- PASS 1: Decompile & analisa detail seluruh script dengan frame-budget yield
    local decompiledClientEntries = {}
    local clientRawSources = {}
    local undecompiledServerScripts = {}
    local decompiledCount = 0
    local synthesizedCount = 0

    for idx, scr in ipairs(allScripts) do
        if not State.Alive then break end
        YieldIfNeeded(string.format("[Pro Detail Pass 1/4] Decompile Script %d/%d: %s", idx, #allScripts, scr.Name))

        local rawSrc, okDecompile, diag = DecompileSafe(scr)
        if okDecompile then
            decompiledCount += 1
            table.insert(clientRawSources, rawSrc)
            table.insert(decompiledClientEntries, {
                Script = scr,
                Name = scr.Name,
                Path = GetInstancePath(scr),
                RawSource = rawSrc,
            })
            scriptMetaMap[scr] = AnalyzeClientScriptMetadata(scr, rawSrc, diag)
        else
            if #rawSrc > 0 then
                table.insert(decompiledClientEntries, {
                    Script = scr,
                    Name = scr.Name,
                    Path = GetInstancePath(scr),
                    RawSource = rawSrc,
                })
            end
            table.insert(undecompiledServerScripts, { Script = scr, Diag = diag })
        end
    end

    -- PASS 2: Pemetaan RemoteEvent, RemoteFunction & Module API (Anti-Freeze)
    if progressCb then
        progressCb("[Pro Detail Pass 2/4] Memetakan RemoteEvent, RemoteFunction & API...")
    end
    task.wait()
    lastYield = os.clock()
    local _, remoteOrderedList = BuildCompleteRemoteAPIRegistry(AllowedRootServices, decompiledClientEntries, function(msg)
        if progressCb then progressCb("[Pro Detail] " .. msg) end
    end)
    local moduleApis = ExtractModuleScriptAPIs(decompiledClientEntries)

    -- PASS 3: Smart AI Server Script Synthesis untuk setiap Part/Model/Tool
    local combinedClientText = table.concat(clientRawSources, "\n")
    for idx, item in ipairs(undecompiledServerScripts) do
        if not State.Alive then break end
        local srvScr = item.Script
        YieldIfNeeded(string.format("[Pro Detail Pass 3/4] Synthesize Server Script %d/%d: %s", idx, #undecompiledServerScripts, srvScr.Name))

        if Config.SmartSynthesizePartScripts then
            synthesizedCount += 1
            scriptMetaMap[srvScr] = SynthesizeSmartServerScript(srvScr, combinedClientText, remoteOrderedList, item.Diag)
        else
            scriptMetaMap[srvScr] = {
                Name = srvScr.Name,
                ClassName = srvScr.ClassName,
                Path = GetInstancePath(srvScr),
                Category = "Server Script (Empty)",
                PurposeSummary = "Server script tidak tereplikasi",
                RemoteSummary = "-",
                DependenciesSummary = "-",
                FunctionsSummary = "-",
                LineCount = 1,
                AnnotatedSource = "-- Server script tidak tereplikasi ke client",
                IsSynthesized = false,
            }
        end
    end

    -- PASS 4: Streaming Disk-Chunked .RBXLX Writer (Anti-Freeze & Hemat RAM >2GB)
    local writer = CreateStreamingDiskWriter(proRbxlxFile)
    writer:WriteLine('<?xml version="1.0" encoding="utf-8"?>')
    writer:WriteLine('<roblox xmlns:xmime="http://www.w3.org/2005/05/xmlmime" xmlns:xsi="http://www.w3.org/2001/XMLSchema-instance" xsi:noNamespaceSchemaLocation="http://www.roblox.com/roblox.xsd" version="4">')
    writer:WriteLine('  <Meta name="ExplicitAutoJoints">true</Meta>')
    writer:WriteLine('  <External>null</External>')
    writer:WriteLine('  <External>nil</External>')

    local attrRecords = {}
    local tagRecords = {}
    local instanceCount = 0

    local function ShouldSkipInstance(inst)
        if SkipClassesInRBXLX[inst.ClassName] then
            return true
        end
        for _, plr in ipairs(Players:GetPlayers()) do
            if plr.Character and inst == plr.Character then
                return true
            end
        end
        if IsOurProtectedInstance(inst) then
            return true
        end
        return false
    end

    local visitedStreamTree = {}
    local function StreamSerializeTree(inst, depth)
        if not State.Alive or ShouldSkipInstance(inst) or visitedStreamTree[inst] then return end
        visitedStreamTree[inst] = true
        instanceCount += 1

        if instanceCount % 120 == 0 then
            local mbNow = writer.TotalBytes / (1024 * 1024)
            YieldIfNeeded(string.format("[Pro Detail Pass 4/4] Menulis Disk... %d objek (%.2f MB)", instanceCount, mbNow))
        end

        local slashPath = GetSlashPath(inst)
        local okAttr, attrs = pcall(function() return inst:GetAttributes() end)
        if okAttr and type(attrs) == "table" then
            for k, v in pairs(attrs) do
                table.insert(attrRecords, {
                    Path = slashPath,
                    Key = tostring(k),
                    ValueLua = SerializeLuaValue(v, 0, {}),
                })
            end
        end
        local okTag, tags = pcall(function() return CollectionService:GetTags(inst) end)
        if okTag and type(tags) == "table" then
            for _, tg in ipairs(tags) do
                table.insert(tagRecords, { Path = slashPath, Tag = tostring(tg) })
            end
        end

        local pad = string.rep("  ", depth)
        local ref = GetOrCreateReferent(inst)
        writer:WriteLine(string.format('%s<Item class="%s" referent="%s">', pad, EscapeXml(inst.ClassName), ref))
        writer:WriteLine(pad .. "  <Properties>")
        local propList = SerializeInstanceProperties(inst, scriptMetaMap)
        SerializeProDetailExtraProperties(inst, propList)
        for _, propLine in ipairs(propList) do
            writer:WriteLine(pad .. "    " .. propLine)
        end
        writer:WriteLine(pad .. "  </Properties>")

        for _, child in ipairs(inst:GetChildren()) do
            StreamSerializeTree(child, depth + 1)
        end

        if inst == ReplicatedStorage then
            if Config.EmbedRemoteRegistryModule then
                local regModCode = BuildRemoteRegistryModuleCode(remoteOrderedList, moduleApis)
                writer:WriteLine(pad .. string.format('  <Item class="ModuleScript" referent="%s">', NextReferent()))
                writer:WriteLine(pad .. "    <Properties>")
                writer:WriteLine(pad .. '      <string name="Name">BimSakSin_RemoteAPI_Registry</string>')
                writer:WriteLine(pad .. '      <ProtectedString name="Source">' .. WrapCData(regModCode) .. '</ProtectedString>')
                writer:WriteLine(pad .. "    </Properties>")
                writer:WriteLine(pad .. "  </Item>")
            end
            local orphanInRep = {}
            for _, scr in ipairs(allScripts) do
                if not ReferentMap[scr] then
                    table.insert(orphanInRep, scr)
                end
            end
            if #orphanInRep > 0 then
                writer:WriteLine(pad .. string.format('  <Item class="Folder" referent="%s">', NextReferent()))
                writer:WriteLine(pad .. '    <Properties><string name="Name">BimSakSin_RecoveredNilScripts</string></Properties>')
                for _, mod in ipairs(orphanInRep) do
                    local meta = scriptMetaMap[mod]
                    local safeClass = (mod:IsA("LocalScript") or mod:IsA("ModuleScript") or mod:IsA("Script")) and mod.ClassName or "ModuleScript"
                    writer:WriteLine(pad .. string.format('    <Item class="%s" referent="%s">', EscapeXml(safeClass), GetOrCreateReferent(mod)))
                    writer:WriteLine(pad .. '      <Properties>')
                    writer:WriteLine(pad .. '        ' .. XmlPropString("Name", mod.Name))
                    writer:WriteLine(pad .. '        ' .. XmlPropProtectedString("Source", meta and meta.AnnotatedSource or ""))
                    writer:WriteLine(pad .. '      </Properties>')
                    writer:WriteLine(pad .. '    </Item>')
                end
                writer:WriteLine(pad .. '  </Item>')
            end
        end

        if inst == StarterGui and Config.IncludePlayerGuiMerge and LocalPlayer and LocalPlayer:FindFirstChild("PlayerGui") then
            local existingNames = {}
            for _, c in ipairs(StarterGui:GetChildren()) do
                existingNames[c.Name] = true
            end
            for _, pguiChild in ipairs(LocalPlayer.PlayerGui:GetChildren()) do
                if pguiChild:IsA("ScreenGui") and not existingNames[pguiChild.Name] and not IsOurProtectedInstance(pguiChild) then
                    existingNames[pguiChild.Name] = true
                    StreamSerializeTree(pguiChild, depth + 1)
                end
            end
        end

        if inst == StarterPack and Config.IncludePlayerScriptsMerge and LocalPlayer and LocalPlayer:FindFirstChild("Backpack") then
            local existingTools = {}
            for _, c in ipairs(StarterPack:GetChildren()) do
                existingTools[c.Name] = true
            end
            for _, toolChild in ipairs(LocalPlayer.Backpack:GetChildren()) do
                if not existingTools[toolChild.Name] then
                    existingTools[toolChild.Name] = true
                    StreamSerializeTree(toolChild, depth + 1)
                end
            end
        end

        if Config.IncludePlayerScriptsMerge and LocalPlayer and LocalPlayer:FindFirstChild("PlayerScripts") then
            local sps = StarterPlayer:FindFirstChild("StarterPlayerScripts")
            if sps and inst == sps then
                local existingPs = {}
                for _, c in ipairs(sps:GetChildren()) do
                    existingPs[c.Name] = true
                end
                for _, psChild in ipairs(LocalPlayer.PlayerScripts:GetChildren()) do
                    if not existingPs[psChild.Name] and not IsOurProtectedInstance(psChild) then
                        existingPs[psChild.Name] = true
                        StreamSerializeTree(psChild, depth + 1)
                    end
                end
            elseif not sps and inst == StarterPlayer then
                writer:WriteLine(pad .. string.format('  <Item class="StarterPlayerScripts" referent="%s">', NextReferent()))
                writer:WriteLine(pad .. '    <Properties><string name="Name">StarterPlayerScripts</string></Properties>')
                for _, psChild in ipairs(LocalPlayer.PlayerScripts:GetChildren()) do
                    if not IsOurProtectedInstance(psChild) then
                        StreamSerializeTree(psChild, depth + 2)
                    end
                end
                writer:WriteLine(pad .. '  </Item>')
            end
        end

        writer:WriteLine(pad .. "</Item>")
    end

    for _, entry in ipairs(AllowedRootServices) do
        StreamSerializeTree(entry.Service, 1)
    end

    if Config.GenerateServerOrchestrator then
        if progressCb then
            progressCb("[Pro Detail Pass 4/4] Menyisipkan Terrain Voxels & Master Orchestrator...")
        end
        task.wait()
        local terrainVoxels = SampleTerrainVoxelCommands()
        local orchCode = BuildMasterOrchestratorCode(attrRecords, tagRecords, remoteOrderedList, terrainVoxels)
        writer:WriteLine(string.format('  <Item class="ServerScriptService" referent="%s">', NextReferent()))
        writer:WriteLine('    <Properties><string name="Name">ServerScriptService</string></Properties>')
        writer:WriteLine(string.format('    <Item class="Script" referent="%s">', NextReferent()))
        writer:WriteLine('      <Properties>')
        writer:WriteLine('        <string name="Name">BimSakSin_MasterOrchestrator</string>')
        writer:WriteLine('        <bool name="Disabled">false</bool>')
        writer:WriteLine('        <ProtectedString name="Source">' .. WrapCData(orchCode) .. '</ProtectedString>')
        writer:WriteLine('      </Properties>')
        writer:WriteLine('    </Item>')
        writer:WriteLine('  </Item>')
    end

    -- BimSakSin_RecoveredNilScripts sudah disisipkan rapi di dalam ReplicatedStorage

    writer:WriteLine("</roblox>")
    local totalBytesWritten = writer:Close()
    local totalMB = totalBytesWritten / (1024 * 1024)

    -- Tulis juga file companion AllScripts, ScriptGuide, & RemoteReplay secara bertahap
    local guideScriptList = {}
    local allScriptsDumpLines = {
        "--[[",
        "    ============================================================================",
        "    BIMSAKSIN HUB - COMPLETE ALL-SCRIPTS SOURCE CODE DUMP (PRO DETAIL)",
        "    Map Name    : " .. mapTitle,
        "    PlaceId     : " .. placeId,
        "    Total Script: " .. tostring(#allScripts) .. " (" .. tostring(decompiledCount) .. " Decompiled, " .. tostring(synthesizedCount) .. " Auto-Synthesized)",
        "    ============================================================================",
        "]]",
        "",
    }

    for idx, scr in ipairs(allScripts) do
        local meta = scriptMetaMap[scr]
        if meta then
            local badge = meta.IsSynthesized and "[AUTO-SYNTHESIZED]" or "[DECOMPILED]"
            table.insert(guideScriptList, string.format(
                "[%03d] %s %s (%s) - %d baris\n      Lokasi   : %s\n      Kategori : %s\n      Kegunaan : %s\n      Remotes  : %s\n      Require  : %s\n      Fungsi   : %s",
                idx, badge, meta.Name, meta.ClassName, meta.LineCount or 0,
                meta.Path, meta.Category, meta.PurposeSummary, meta.RemoteSummary,
                meta.DependenciesSummary or "-", meta.FunctionsSummary or "-"
            ))
            table.insert(allScriptsDumpLines, string.format(
                "-- ============================================================================\n-- SCRIPT [%03d/%03d] %s %s (%s)\n-- PATH: %s\n-- ============================================================================",
                idx, #allScripts, badge, meta.Name, meta.ClassName, meta.Path
            ))
            table.insert(allScriptsDumpLines, meta.AnnotatedSource)
            table.insert(allScriptsDumpLines, "\n")
        end
        if idx % 25 == 0 then YieldIfNeeded("[Pro Detail] Menyusun AllScripts & Guide...") end
    end

    local guideRemoteList = {}
    local liveObservedCount = 0
    for idx, rEntry in ipairs(remoteOrderedList) do
        if rEntry.LiveData then liveObservedCount += 1 end
        local detail = {
            string.format("[%03d] %s (%s)", idx, rEntry.Path, rEntry.ClassName),
            string.format("      Kategori   : %s", rEntry.InferredCategory),
            string.format("      Arah       : %s", rEntry.Direction),
        }
        if #rEntry.StaticCalls > 0 then
            table.insert(detail, string.format("      Pemanggilan Statis di Client (%d ditemukan):", #rEntry.StaticCalls))
            for i = 1, math.min(#rEntry.StaticCalls, 4) do
                local sc = rEntry.StaticCalls[i]
                table.insert(detail, string.format("        - [%s] %s", sc.ScriptPath, sc.Line))
                table.insert(detail, string.format("          Parameter: %s", sc.ArgHint))
            end
        end
        if #rEntry.StaticListeners > 0 then
            table.insert(detail, string.format("      Listener Client (%d ditemukan):", #rEntry.StaticListeners))
            for i = 1, math.min(#rEntry.StaticListeners, 3) do
                local sl = rEntry.StaticListeners[i]
                table.insert(detail, string.format("        - [%s] %s", sl.ScriptPath, sl.Line))
            end
        end
        if rEntry.LiveData then
            table.insert(detail, string.format("      LIVE SPY TELEMETRY (Total: %d | Out: %d | In: %d):",
                rEntry.LiveData.CallCount, rEntry.LiveData.OutgoingCount, rEntry.LiveData.IncomingCount))
            table.insert(detail, "        - Arg Schema : " .. FormatSchemaSummary(rEntry.LiveData.ArgSchemas))
            if rEntry.LiveData.LastReturnLua then
                table.insert(detail, "        - Return Val : " .. rEntry.LiveData.LastReturnLua)
            end
            for sIdx, sm in ipairs(rEntry.LiveData.Samples) do
                table.insert(detail, string.format("        - Sample #%d [%s] (Caller: %s): %s",
                    sIdx, sm.Direction, sm.Caller, sm.Replay:gsub("\n", " | ")))
            end
        else
            table.insert(detail, "      LIVE SPY TELEMETRY : Belum terpanggil selama sesi berjalan (terpetakan secara statis)")
        end
        table.insert(guideRemoteList, table.concat(detail, "\n"))
    end

    local guideModuleApiList = {}
    for idx, m in ipairs(moduleApis) do
        table.insert(guideModuleApiList, string.format(
            "[%03d] %s\n      Lokasi : %s\n      Fungsi : %s",
            idx, m.Name, m.Path, (#m.Methods > 0 and table.concat(m.Methods, ", ") or "(Tabel Data / Konfigurasi)")
        ))
    end

    local replayLuaContent = BuildStandaloneRemoteReplayLua(remoteOrderedList, moduleApis)
    local guideContent = table.concat({
        "================================================================================",
        "BIMSAKSIN HUB - PANDUAN LENGKAP PRO DETAIL ANTI-FREEZE (.RBXLX), SCRIPT & API",
        "================================================================================",
        "Nama Map             : " .. mapTitle,
        "PlaceId              : " .. placeId,
        "Mode Copy            : PRO_DETAIL_ANTI_FREEZE_STREAMING",
        "Titik Stream Map     : " .. tostring(streamedPoints),
        "Waktu Copy           : " .. os.date("%Y-%m-%d %H:%M:%S"),
        "Durasi Proses        : " .. string.format("%.2f detik", os.clock() - startTime),
        "Ukuran File .rbxlx   : " .. string.format("%.2f MB (%d bytes)", totalMB, totalBytesWritten),
        "Total Objek 3D       : " .. tostring(instanceCount),
        "Total Semua Script   : " .. tostring(#allScripts) .. " (" .. tostring(decompiledCount) .. " Decompiled, " .. tostring(synthesizedCount) .. " Auto-Synthesized)",
        "Total Remote & Bind  : " .. tostring(#remoteOrderedList) .. " (" .. tostring(liveObservedCount) .. " terekam live)",
        "Total Module API     : " .. tostring(#moduleApis),
        "File Pro Detail      : " .. proRbxlxFile,
        "File Semua Script    : " .. allScriptsFile,
        "File Remote Replay   : " .. replayFile,
        "",
        "================================================================================",
        "BAGIAN 1: DOKUMENTASI DETAIL SELURUH REMOTE EVENT, REMOTE FUNCTION & BINDABLE",
        "================================================================================",
        (#guideRemoteList > 0 and table.concat(guideRemoteList, "\n--------------------------------------------------------------------------------\n") or "(Tidak ada Remote ditemukan)"),
        "",
        "================================================================================",
        "BAGIAN 2: DAFTAR MODULE SCRIPT API & KONFIGURASI INTERNAL MAP",
        "================================================================================",
        (#guideModuleApiList > 0 and table.concat(guideModuleApiList, "\n--------------------------------------------------------------------------------\n") or "(Tidak ada Module API ditemukan)"),
        "",
        "================================================================================",
        "BAGIAN 3: DAFTAR LENGKAP & ANALISIS DETAIL SELURUH SCRIPT DI DALAM MAP",
        "================================================================================",
        (#guideScriptList > 0 and table.concat(guideScriptList, "\n--------------------------------------------------------------------------------\n") or "(Tidak ada script ditemukan)"),
    }, "\n")

    if Cap.writefile then
        pcall(Cap.writefile, allScriptsFile, table.concat(allScriptsDumpLines, "\n"))
        pcall(Cap.writefile, guideFile, guideContent)
        pcall(Cap.writefile, replayFile, replayLuaContent)
    end

    State.LastSavedProDetailRBXLX = proRbxlxFile
    State.LastSavedRBXLX = proRbxlxFile
    State.LastSavedAllScripts = allScriptsFile
    State.LastSavedGuide = guideFile
    State.LastSavedReplay = replayFile
    State.LastSummaryText = guideContent
    State.IsExporting = false
    State.AutoRunDone = true

    return {
        MapTitle = mapTitle,
        RBXLX = proRbxlxFile,
        TotalMB = totalMB,
        TotalBytes = totalBytesWritten,
        AllScripts = allScriptsFile,
        Guide = guideFile,
        Replay = replayFile,
        Instances = instanceCount,
        TotalScripts = #allScripts,
        Decompiled = decompiledCount,
        Synthesized = synthesizedCount,
        Remotes = #remoteOrderedList,
        LiveRemotes = liveObservedCount,
        ModuleAPIs = #moduleApis,
        Duration = os.clock() - startTime,
    }
end

-- ============================================================================
-- ============================================================================
-- ============================================================================
-- 9B. BIMSAKSIN 6-IN-1 ADMIN MOVEMENT, CROSS-WORLD TELEPORT/VIEW, CORNER SCAN & ESP ENGINE
-- ============================================================================
local FeatureAPI = {
    Fly = {},
    WalkHack = {},
    Noclip = {},
    PlayerTP = {},
    MapCorners = {},
    ESP = {},
}
State.API = FeatureAPI
Env.BimSakSinAPI = FeatureAPI

local function RegisterProtectedObj(inst)
    if typeof(inst) == "Instance" and State.ProtectedInstances then
        State.ProtectedInstances[inst] = true
    end
    return inst
end

local function GetLocalCharParts()
    local lp = Players.LocalPlayer
    if not lp then return nil, nil, nil, nil end
    local char = lp.Character
    if not char then return lp, nil, nil, nil end
    local hum = char:FindFirstChildOfClass("Humanoid")
    local hrp = char:FindFirstChild("HumanoidRootPart") or char.PrimaryPart or char:FindFirstChildWhichIsA("BasePart")
    return lp, char, hum, hrp
end

-- ----------------------------------------------------------------------------
-- FITUR 1: SMOOTH ADMIN ANALOG FLY (CAMERA-RELATIVE, UNLIMITED SPEED + API)
-- ----------------------------------------------------------------------------
local FlyBodyVel = nil
local FlyBodyGyro = nil
local FlyCurrentVel = Vector3.zero
local FlyConn = nil
local FlyCharAddedConn = nil

local function DestroyFlyMovers()
    if FlyBodyVel then
        pcall(function() FlyBodyVel:Destroy() end)
        FlyBodyVel = nil
    end
    if FlyBodyGyro then
        pcall(function() FlyBodyGyro:Destroy() end)
        FlyBodyGyro = nil
    end
    FlyCurrentVel = Vector3.zero
    local _, _, hum = GetLocalCharParts()
    if hum then
        pcall(function()
            hum.PlatformStand = false
            hum:ChangeState(Enum.HumanoidStateType.GettingUp)
        end)
    end
end

local function AttachFlyMoversToChar(char)
    if not State.FlyEnabled or not char then return end
    local hrp = char:WaitForChild("HumanoidRootPart", 5) or char:FindFirstChildWhichIsA("BasePart")
    local hum = char:FindFirstChildOfClass("Humanoid")
    if not hrp then return end

    DestroyFlyMovers()

    local bv = Instance.new("BodyVelocity")
    bv.Name = "BS_AdminFlyVel_" .. tostring(math.random(1000, 9999))
    bv.MaxForce = Vector3.new(9e9, 9e9, 9e9)
    bv.Velocity = Vector3.zero
    bv.P = 15000
    RegisterProtectedObj(bv)
    bv.Parent = hrp
    FlyBodyVel = bv

    local bg = Instance.new("BodyGyro")
    bg.Name = "BS_AdminFlyGyro_" .. tostring(math.random(1000, 9999))
    bg.MaxTorque = Vector3.new(9e9, 9e9, 9e9)
    bg.P = 20000
    bg.D = 550
    bg.CFrame = hrp.CFrame
    RegisterProtectedObj(bg)
    bg.Parent = hrp
    FlyBodyGyro = bg

    if hum then
        pcall(function()
            hum.PlatformStand = true
        end)
    end
end

local function StartFlyLoop()
    if FlyConn then return end
    FlyConn = TrackConn(RunService.RenderStepped:Connect(function(dt)
        if not State.Alive or not State.FlyEnabled then return end
        local _, char, hum, hrp = GetLocalCharParts()
        if not char or not hrp then return end

        if not FlyBodyVel or FlyBodyVel.Parent ~= hrp or not FlyBodyGyro or FlyBodyGyro.Parent ~= hrp then
            AttachFlyMoversToChar(char)
            if not FlyBodyVel or not FlyBodyGyro then return end
        end

        if hum and not hum.PlatformStand then
            hum.PlatformStand = true
        end

        local cam = Workspace.CurrentCamera
        local camCF = cam and cam.CFrame or hrp.CFrame
        local lookVec = camCF.LookVector
        local rightVec = camCF.RightVector

        -- Analog & Keyboard Camera-Relative Direction
        local moveDir = (hum and hum.MoveDirection) or Vector3.zero
        local forwardMag = 0
        local rightMag = 0

        if moveDir.Magnitude > 0.001 then
            local flatLook = Vector3.new(lookVec.X, 0, lookVec.Z)
            if flatLook.Magnitude > 0.001 then
                flatLook = flatLook.Unit
            else
                flatLook = Vector3.new(0, 0, -1)
            end
            local flatRight = Vector3.new(rightVec.X, 0, rightVec.Z)
            if flatRight.Magnitude > 0.001 then
                flatRight = flatRight.Unit
            else
                flatRight = Vector3.new(1, 0, 0)
            end
            forwardMag = moveDir:Dot(flatLook)
            rightMag = moveDir:Dot(flatRight)
        end

        -- Vertical manual ascend/descend (Keyboard + Mobile UI buttons)
        local upMag = 0
        if not UserInputService:GetFocusedTextBox() then
            if UserInputService:IsKeyDown(Enum.KeyCode.Space) or UserInputService:IsKeyDown(Enum.KeyCode.E) then
                upMag += 1
            end
            if UserInputService:IsKeyDown(Enum.KeyCode.LeftControl) or UserInputService:IsKeyDown(Enum.KeyCode.C) or UserInputService:IsKeyDown(Enum.KeyCode.Q) then
                upMag -= 1
            end
        end
        if State.FlyUpHeld then upMag += 1 end
        if State.FlyDownHeld then upMag -= 1 end

        local wishDir = (lookVec * forwardMag) + (rightVec * rightMag) + (Vector3.new(0, 1, 0) * upMag)
        if wishDir.Magnitude > 1 then
            wishDir = wishDir.Unit
        end

        local speed = math.max(0, tonumber(State.FlySpeed) or 75)
        local targetVel = wishDir * speed
        local smoothAlpha = math.clamp(dt * 14, 0.05, 1)
        FlyCurrentVel = FlyCurrentVel:Lerp(targetVel, smoothAlpha)

        if wishDir.Magnitude < 0.001 and FlyCurrentVel.Magnitude < 0.15 then
            FlyCurrentVel = Vector3.zero
        end

        FlyBodyVel.Velocity = FlyCurrentVel
        FlyBodyGyro.CFrame = CFrame.lookAt(hrp.Position, hrp.Position + lookVec)
        hrp.AssemblyLinearVelocity = Vector3.zero
        hrp.AssemblyAngularVelocity = Vector3.zero
    end))
end

local function SetFlyEnabled(enabled)
    State.FlyEnabled = (enabled == true)
    if State.FlyEnabled then
        local _, char = GetLocalCharParts()
        if char then
            AttachFlyMoversToChar(char)
        end
        StartFlyLoop()
        if not FlyCharAddedConn and Players.LocalPlayer then
            FlyCharAddedConn = TrackConn(Players.LocalPlayer.CharacterAdded:Connect(function(newChar)
                if State.Alive and State.FlyEnabled then
                    task.wait(0.15)
                    AttachFlyMoversToChar(newChar)
                end
            end))
        end
    else
        DestroyFlyMovers()
    end
    return State.FlyEnabled
end

local function SetFlySpeed(newSpeed)
    local num = tonumber(newSpeed)
    if num and num >= 0 then
        State.FlySpeed = num
    end
    return State.FlySpeed
end

FeatureAPI.Fly.SetEnabled = SetFlyEnabled
FeatureAPI.Fly.Toggle = function() return SetFlyEnabled(not State.FlyEnabled) end
FeatureAPI.Fly.SetSpeed = SetFlySpeed
FeatureAPI.Fly.GetState = function()
    return { Enabled = State.FlyEnabled, Speed = State.FlySpeed }
end
Env.BimSakSinFly = function(arg1, arg2)
    if type(arg1) == "number" then
        SetFlySpeed(arg1)
        if arg2 ~= nil then SetFlyEnabled(arg2 == true) end
    elseif type(arg1) == "boolean" then
        SetFlyEnabled(arg1)
        if type(arg2) == "number" then SetFlySpeed(arg2) end
    else
        SetFlyEnabled(not State.FlyEnabled)
    end
    return FeatureAPI.Fly.GetState()
end

-- ----------------------------------------------------------------------------
-- FITUR 2: WALKHACK / SPEED TANPA BATAS JARAK & LIMIT (+ JUMP BOOST & API)
-- ----------------------------------------------------------------------------
local DefaultWalkSpeed = 16
local DefaultJumpPower = 50
local WalkHackConn = nil

local function StartWalkHackLoop()
    if WalkHackConn then return end
    WalkHackConn = TrackConn(RunService.Heartbeat:Connect(function(dt)
        if not State.Alive then return end
        local _, char, hum, hrp = GetLocalCharParts()
        if not char or not hum or not hrp then return end

        if State.WalkHackEnabled then
            local targetSpeed = math.max(0, tonumber(State.WalkSpeedValue) or 65)
            if hum.WalkSpeed ~= targetSpeed then
                hum.WalkSpeed = targetSpeed
            end
            -- Anti-Clamp CFrame Velocity Assist untuk speed tinggi (>100) tanpa rubberband
            if not State.FlyEnabled and targetSpeed > 100 and hum.MoveDirection.Magnitude > 0.01 then
                local extraSpeed = targetSpeed - 100
                local stepVec = hum.MoveDirection.Unit * (extraSpeed * math.min(dt, 0.05))
                hrp.CFrame = hrp.CFrame + stepVec
            end
        end

        if State.JumpBoostEnabled then
            local targetJump = math.max(0, tonumber(State.JumpPowerValue) or 90)
            pcall(function()
                hum.UseJumpPower = true
                if hum.JumpPower ~= targetJump then
                    hum.JumpPower = targetJump
                end
            end)
        end
    end))
end

local function SetWalkHackEnabled(enabled)
    State.WalkHackEnabled = (enabled == true)
    local _, _, hum = GetLocalCharParts()
    if State.WalkHackEnabled then
        if hum and hum.WalkSpeed > 0 and hum.WalkSpeed <= 32 then
            DefaultWalkSpeed = hum.WalkSpeed
        end
        StartWalkHackLoop()
        if hum then
            hum.WalkSpeed = math.max(0, tonumber(State.WalkSpeedValue) or 65)
        end
    else
        if hum then
            hum.WalkSpeed = DefaultWalkSpeed
        end
    end
    return State.WalkHackEnabled
end

local function SetWalkSpeedValue(speed)
    local num = tonumber(speed)
    if num and num >= 0 then
        State.WalkSpeedValue = num
        if State.WalkHackEnabled then
            local _, _, hum = GetLocalCharParts()
            if hum then hum.WalkSpeed = num end
        end
    end
    return State.WalkSpeedValue
end

local function SetJumpBoostEnabled(enabled)
    State.JumpBoostEnabled = (enabled == true)
    local _, _, hum = GetLocalCharParts()
    if State.JumpBoostEnabled then
        StartWalkHackLoop()
        if hum then
            pcall(function()
                hum.UseJumpPower = true
                hum.JumpPower = math.max(0, tonumber(State.JumpPowerValue) or 90)
            end)
        end
    else
        if hum then
            pcall(function()
                hum.JumpPower = DefaultJumpPower
            end)
        end
    end
    return State.JumpBoostEnabled
end

local function SetJumpPowerValue(jp)
    local num = tonumber(jp)
    if num and num >= 0 then
        State.JumpPowerValue = num
        if State.JumpBoostEnabled then
            local _, _, hum = GetLocalCharParts()
            if hum then
                pcall(function()
                    hum.UseJumpPower = true
                    hum.JumpPower = num
                end)
            end
        end
    end
    return State.JumpPowerValue
end

FeatureAPI.WalkHack.SetEnabled = SetWalkHackEnabled
FeatureAPI.WalkHack.Toggle = function() return SetWalkHackEnabled(not State.WalkHackEnabled) end
FeatureAPI.WalkHack.SetSpeed = SetWalkSpeedValue
FeatureAPI.WalkHack.SetJumpEnabled = SetJumpBoostEnabled
FeatureAPI.WalkHack.SetJumpPower = SetJumpPowerValue
FeatureAPI.WalkHack.GetState = function()
    return {
        Enabled = State.WalkHackEnabled,
        Speed = State.WalkSpeedValue,
        JumpEnabled = State.JumpBoostEnabled,
        JumpPower = State.JumpPowerValue,
    }
end
Env.BimSakSinSpeed = function(arg1, arg2)
    if type(arg1) == "number" then
        SetWalkSpeedValue(arg1)
        SetWalkHackEnabled(arg2 == nil and true or (arg2 == true))
    elseif type(arg1) == "boolean" then
        SetWalkHackEnabled(arg1)
        if type(arg2) == "number" then SetWalkSpeedValue(arg2) end
    else
        SetWalkHackEnabled(not State.WalkHackEnabled)
    end
    return FeatureAPI.WalkHack.GetState()
end

-- ----------------------------------------------------------------------------
-- FITUR 3: TRUE NOCLIP (TEMBUS SEMUA OBJEK & DINDING TANPA TERHAMBAT + API)
-- ----------------------------------------------------------------------------
local NoclipConn = nil
local NoclipOriginalCollide = setmetatable({}, { __mode = "k" })

local function RestoreNoclipCollisions()
    for part, origState in pairs(NoclipOriginalCollide) do
        if typeof(part) == "Instance" and part.Parent and part:IsA("BasePart") then
            pcall(function()
                part.CanCollide = origState
            end)
        end
    end
    table.clear(NoclipOriginalCollide)
end

local function StartNoclipLoop()
    if NoclipConn then return end
    NoclipConn = TrackConn(RunService.Stepped:Connect(function()
        if not State.Alive or not State.NoclipEnabled then return end
        local _, char, hum = GetLocalCharParts()
        if not char then return end

        for _, inst in ipairs(char:GetDescendants()) do
            if inst:IsA("BasePart") and inst.CanCollide then
                if NoclipOriginalCollide[inst] == nil then
                    NoclipOriginalCollide[inst] = true
                end
                inst.CanCollide = false
            end
        end

        -- Jika sedang duduk di kendaraan/kursi, tembuskan juga seluruh part kendaraan
        if hum and hum.SeatPart then
            local seatModel = hum.SeatPart:FindFirstAncestorOfClass("Model")
            if seatModel then
                for _, inst in ipairs(seatModel:GetDescendants()) do
                    if inst:IsA("BasePart") and inst.CanCollide then
                        if NoclipOriginalCollide[inst] == nil then
                            NoclipOriginalCollide[inst] = true
                        end
                        inst.CanCollide = false
                    end
                end
            end
        end
    end))
end

local function SetNoclipEnabled(enabled)
    State.NoclipEnabled = (enabled == true)
    if State.NoclipEnabled then
        StartNoclipLoop()
    else
        RestoreNoclipCollisions()
    end
    return State.NoclipEnabled
end

FeatureAPI.Noclip.SetEnabled = SetNoclipEnabled
FeatureAPI.Noclip.Toggle = function() return SetNoclipEnabled(not State.NoclipEnabled) end
FeatureAPI.Noclip.GetState = function() return { Enabled = State.NoclipEnabled } end
Env.BimSakSinNoclip = function(arg)
    if type(arg) == "boolean" then
        return SetNoclipEnabled(arg)
    end
    return SetNoclipEnabled(not State.NoclipEnabled)
end

-- ----------------------------------------------------------------------------
-- FITUR 4: CROSS-WORLD PLAYER TELEPORT (UNLIMITED DISTANCE) & LIVE CAMERA VIEW
-- ----------------------------------------------------------------------------
local ViewStreamConn = nil
local ViewRespawnConn = nil

local function DetectPlayerWorldZone(plr)
    if not plr then return "Unknown" end
    local attrWorld = plr:GetAttribute("World") or plr:GetAttribute("Dimension") or plr:GetAttribute("Zone") or plr:GetAttribute("Map") or plr:GetAttribute("Area") or plr:GetAttribute("Stage")
    if attrWorld ~= nil and tostring(attrWorld) ~= "" then
        return tostring(attrWorld)
    end
    local char = plr.Character
    if char then
        local cWorld = char:GetAttribute("World") or char:GetAttribute("Dimension") or char:GetAttribute("Zone")
        if cWorld ~= nil and tostring(cWorld) ~= "" then
            return tostring(cWorld)
        end
        local curr = char.Parent
        local guard = 0
        while curr and curr ~= Workspace and curr ~= game and guard < 12 do
            guard += 1
            if curr:IsA("Folder") or curr:IsA("Model") then
                local low = curr.Name:lower()
                if not low:find("player", 1, true) and not low:find("character", 1, true) and not low:find("entities", 1, true) then
                    return curr.Name
                end
            end
            curr = curr.Parent
        end
        local hrp = char:FindFirstChild("HumanoidRootPart") or char.PrimaryPart
        if hrp then
            if hrp.Position.Y < -250 then
                return string.format("Underground/Core (Y=%.0f)", hrp.Position.Y)
            elseif hrp.Position.Y > 800 then
                return string.format("Sky/UpperWorld (Y=%.0f)", hrp.Position.Y)
            end
        end
    end
    if plr.Team then
        return "Team: " .. plr.Team.Name
    end
    return "Main World"
end

local function GetPlayerRootPosition(plr)
    if not plr then return nil, nil end
    local char = plr.Character
    if char then
        local hrp = char:FindFirstChild("HumanoidRootPart")
            or char.PrimaryPart
            or char:FindFirstChild("UpperTorso")
            or char:FindFirstChild("Torso")
            or char:FindFirstChild("Head")
            or char:FindFirstChildWhichIsA("BasePart")
        if hrp then
            return hrp.Position, hrp.CFrame
        end
    end
    -- Fallback jika player berada di dunia lain yang belum ter-stream penuh
    local posAttr = plr:GetAttribute("Position") or plr:GetAttribute("LastPosition") or plr:GetAttribute("SpawnPos")
    if typeof(posAttr) == "Vector3" then
        return posAttr, CFrame.new(posAttr)
    elseif typeof(posAttr) == "CFrame" then
        return posAttr.Position, posAttr
    end
    return nil, nil
end

local function FormatDistanceMeters(studs)
    if not studs or studs ~= studs then return "?m" end
    if studs >= 10000 then
        return string.format("%.1fkm", studs / 1000)
    end
    return string.format("%dm", math.floor(studs + 0.5))
end

local function ResolveTargetPlayer(playerOrName)
    if typeof(playerOrName) == "Instance" and playerOrName:IsA("Player") then
        return playerOrName
    end
    if type(playerOrName) == "string" and #playerOrName > 0 then
        local q = playerOrName:lower()
        for _, p in ipairs(Players:GetPlayers()) do
            if p ~= Players.LocalPlayer then
                if p.Name:lower() == q or p.DisplayName:lower() == q then
                    return p
                end
            end
        end
        for _, p in ipairs(Players:GetPlayers()) do
            if p ~= Players.LocalPlayer then
                if p.Name:lower():find(q, 1, true) or p.DisplayName:lower():find(q, 1, true) then
                    return p
                end
            end
        end
    end
    return nil
end

local function SafePrecisionTeleportToCFrame(targetCF)
    local lp, char, _, myHrp = GetLocalCharParts()
    if not lp or not char or not myHrp or typeof(targetCF) ~= "CFrame" then
        return false, "Karakter lokal belum siap"
    end

    local destCF = targetCF + Vector3.new(0, 3.2, 0)

    -- 1. Paksa stream area dunia/sub-map tujuan terlebih dahulu
    if type(lp.RequestStreamAroundAsync) == "function" then
        pcall(function()
            lp:RequestStreamAroundAsync(destCF.Position)
        end)
    end

    -- 2. Nolkan momentum fisika & lakukan 3-step anti-rubberband teleport
    for step = 1, 3 do
        pcall(function()
            myHrp.AssemblyLinearVelocity = Vector3.zero
            myHrp.AssemblyAngularVelocity = Vector3.zero
            if char.PrimaryPart then
                char:PivotTo(destCF)
            else
                myHrp.CFrame = destCF
            end
        end)
        if step < 3 then
            task.wait(0.04)
        end
    end

    return true, "Berhasil teleport"
end

local function TeleportToPlayer(playerOrName)
    local target = ResolveTargetPlayer(playerOrName)
    if not target then
        return false, "Pemain tidak ditemukan"
    end
    local lp = Players.LocalPlayer
    local pos, cf = GetPlayerRootPosition(target)
    if not cf and lp and type(lp.RequestStreamAroundAsync) == "function" then
        -- Coba stream ulang sekitar fokus kamera / workspace jika karakter belum ter-replikasi
        task.wait(0.15)
        pos, cf = GetPlayerRootPosition(target)
    end
    if not cf then
        return false, "Posisi karakter " .. target.DisplayName .. " belum tersedia"
    end

    local offsetCF = cf * CFrame.new(0, 1.5, 3.2)
    local ok, msg = SafePrecisionTeleportToCFrame(offsetCF)
    if ok then
        local worldName = DetectPlayerWorldZone(target)
        return true, string.format("Teleport ke %s (@%s) [%s]", target.DisplayName, target.Name, worldName)
    end
    return false, msg
end

local function StopViewPlayer()
    State.ViewingPlayer = nil
    local cam = Workspace.CurrentCamera
    local _, _, hum, hrp = GetLocalCharParts()
    if cam then
        cam.CameraType = Enum.CameraType.Custom
        if hum then
            cam.CameraSubject = hum
        elseif hrp then
            cam.CameraSubject = hrp
        end
    end
    return true
end

local function ViewPlayer(playerOrName)
    local target = ResolveTargetPlayer(playerOrName)
    if not target then
        StopViewPlayer()
        return false, "Pemain tidak ditemukan"
    end

    State.ViewingPlayer = target
    local lp = Players.LocalPlayer

    local function ApplyCameraToTarget()
        if not State.Alive or State.ViewingPlayer ~= target then return end
        local cam = Workspace.CurrentCamera
        if not cam then return end
        local tChar = target.Character
        if tChar then
            local tHum = tChar:FindFirstChildOfClass("Humanoid")
            local tRoot = tChar:FindFirstChild("HumanoidRootPart") or tChar.PrimaryPart or tChar:FindFirstChild("Head")
            if tRoot and lp and type(lp.RequestStreamAroundAsync) == "function" then
                pcall(function()
                    lp:RequestStreamAroundAsync(tRoot.Position)
                end)
            end
            cam.CameraType = Enum.CameraType.Custom
            if tHum then
                cam.CameraSubject = tHum
            elseif tRoot then
                cam.CameraSubject = tRoot
            end
        end
    end

    ApplyCameraToTarget()

    if not ViewStreamConn then
        ViewStreamConn = TrackConn(RunService.Heartbeat:Connect(function()
            if not State.Alive or not State.ViewingPlayer then return end
            local vp = State.ViewingPlayer
            if not vp or not vp.Parent then
                StopViewPlayer()
                return
            end
            local cam = Workspace.CurrentCamera
            local tChar = vp.Character
            if cam and tChar then
                local tHum = tChar:FindFirstChildOfClass("Humanoid")
                local tRoot = tChar:FindFirstChild("HumanoidRootPart") or tChar.PrimaryPart
                if tHum and cam.CameraSubject ~= tHum then
                    cam.CameraSubject = tHum
                elseif not tHum and tRoot and cam.CameraSubject ~= tRoot then
                    cam.CameraSubject = tRoot
                end
            end
        end))

        task.spawn(function()
            while State.Alive do
                if State.ViewingPlayer and State.ViewingPlayer.Parent then
                    local pos = GetPlayerRootPosition(State.ViewingPlayer)
                    local localPlr = Players.LocalPlayer
                    if pos and localPlr and type(localPlr.RequestStreamAroundAsync) == "function" then
                        pcall(function()
                            localPlr:RequestStreamAroundAsync(pos)
                        end)
                    end
                end
                task.wait(0.65)
            end
        end)
    end

    return true, string.format("Sedang melihat: %s (@%s) [%s]", target.DisplayName, target.Name, DetectPlayerWorldZone(target))
end

local function GetAllPlayersInfo()
    local list = {}
    local _, _, _, myHrp = GetLocalCharParts()
    local myPos = myHrp and myHrp.Position or nil

    for _, plr in ipairs(Players:GetPlayers()) do
        if plr ~= Players.LocalPlayer then
            local pos = GetPlayerRootPosition(plr)
            local dist = (myPos and pos) and (pos - myPos).Magnitude or nil
            local worldName = DetectPlayerWorldZone(plr)
            local hum = plr.Character and plr.Character:FindFirstChildOfClass("Humanoid")
            table.insert(list, {
                Player = plr,
                Name = plr.Name,
                DisplayName = plr.DisplayName,
                UserId = plr.UserId,
                World = worldName,
                Position = pos,
                Distance = dist,
                DistanceText = FormatDistanceMeters(dist),
                Health = hum and math.floor(hum.Health + 0.5) or 0,
                MaxHealth = hum and math.floor(hum.MaxHealth + 0.5) or 100,
            })
        end
    end

    table.sort(list, function(a, b)
        return (a.Distance or 9e12) < (b.Distance or 9e12)
    end)
    return list
end

FeatureAPI.PlayerTP.GetPlayers = GetAllPlayersInfo
FeatureAPI.PlayerTP.TeleportTo = TeleportToPlayer
FeatureAPI.PlayerTP.View = ViewPlayer
FeatureAPI.PlayerTP.StopView = StopViewPlayer
Env.BimSakSinTeleportPlayer = TeleportToPlayer
Env.BimSakSinViewPlayer = function(target)
    if target == nil or target == false then
        return StopViewPlayer()
    end
    return ViewPlayer(target)
end

-- ----------------------------------------------------------------------------
-- FITUR 5: DEEP CORNER-BY-CORNER MAP SCANNER & TELEPORT (DETAIL COPY HELPER)
-- ----------------------------------------------------------------------------
local function SnapPositionToSolidGround(rawPos, maxDrop)
    local params = RaycastParams.new()
    params.FilterType = Enum.RaycastFilterType.Exclude
    local _, myChar = GetLocalCharParts()
    if myChar then
        params.FilterDescendantsInstances = { myChar }
    end
    local origin = Vector3.new(rawPos.X, rawPos.Y + 80, rawPos.Z)
    local dir = Vector3.new(0, -(maxDrop or 650), 0)
    local hit = Workspace:Raycast(origin, dir, params)
    if hit and hit.Position then
        return hit.Position + Vector3.new(0, 3.5, 0)
    end
    return rawPos + Vector3.new(0, 4, 0)
end

local function ScanMapCornersDetailed()
    local corners = {}
    local seenKeys = {}

    local function AddCornerEntry(category, title, pathStr, posVec, detailNote)
        if typeof(posVec) ~= "Vector3" then return end
        local key = string.format("%d_%d_%d", math.floor(posVec.X / 24), math.floor(posVec.Y / 24), math.floor(posVec.Z / 24))
        if seenKeys[key] then return end
        seenKeys[key] = true

        table.insert(corners, {
            Index = #corners + 1,
            Category = category,
            Title = title,
            Path = pathStr,
            Position = posVec,
            CFrame = CFrame.new(posVec),
            Detail = detailNote or "",
        })
    end

    -- 1. Hitung Bounding Box 3D Keseluruhan Map (Workspace BaseParts)
    local minX, minY, minZ = math.huge, math.huge, math.huge
    local maxX, maxY, maxZ = -math.huge, -math.huge, -math.huge
    local partCount = 0

    for _, obj in ipairs(Workspace:GetDescendants()) do
        if obj:IsA("BasePart") and not obj:IsDescendantOf(Players.LocalPlayer and Players.LocalPlayer.Character or game) then
            local p = obj.Position
            local s = obj.Size * 0.5
            -- Abaikan baseplate tak terbatas ekstrem (> 100,000 studs) agar sudut dunia nyata akurat
            if s.X < 50000 and s.Z < 50000 then
                partCount += 1
                if p.X - s.X < minX then minX = p.X - s.X end
                if p.Y - s.Y < minY then minY = p.Y - s.Y end
                if p.Z - s.Z < minZ then minZ = p.Z - s.Z end
                if p.X + s.X > maxX then maxX = p.X + s.X end
                if p.Y + s.Y > maxY then maxY = p.Y + s.Y end
                if p.Z + s.Z > maxZ then maxZ = p.Z + s.Z end
            end
        end
    end

    if partCount > 0 and minX < maxX then
        local midX = (minX + maxX) * 0.5
        local midY = (minY + maxY) * 0.5
        local midZ = (minZ + maxZ) * 0.5

        -- 4 Sudut Utama Permukaan + Pusat + 4 Sisi Mata Angin + Puncak & Dasar Map
        local geoCorners = {
            { "CORNER-NW", "Sudut Barat Laut (North-West)", Vector3.new(minX + 12, midY, minZ + 12) },
            { "CORNER-NE", "Sudut Timur Laut (North-East)", Vector3.new(maxX - 12, midY, minZ + 12) },
            { "CORNER-SW", "Sudut Barat Daya (South-West)", Vector3.new(minX + 12, midY, maxZ - 12) },
            { "CORNER-SE", "Sudut Timur Daya (South-East)", Vector3.new(maxX - 12, midY, maxZ - 12) },
            { "CENTER",    "Titik Pusat Tengah Map",       Vector3.new(midX, midY, midZ) },
            { "EDGE-N",    "Batas Ujung Utara (North)",     Vector3.new(midX, midY, minZ + 12) },
            { "EDGE-S",    "Batas Ujung Selatan (South)",   Vector3.new(midX, midY, maxZ - 12) },
            { "EDGE-W",    "Batas Ujung Barat (West)",      Vector3.new(minX + 12, midY, midZ) },
            { "EDGE-E",    "Batas Ujung Timur (East)",      Vector3.new(maxX - 12, midY, midZ) },
            { "SKY-TOP",   "Titik Puncak Tertinggi Map",    Vector3.new(midX, maxY + 6, midZ) },
            { "DEEP-BASE", "Titik Dasar / Inti Bawah Map",  Vector3.new(midX, minY + 6, midZ) },
        }

        for _, gc in ipairs(geoCorners) do
            local snapped = (gc[1] == "SKY-TOP" or gc[1] == "DEEP-BASE") and gc[3] or SnapPositionToSolidGround(gc[3], (maxY - minY) + 300)
            AddCornerEntry(gc[1], gc[2], "Workspace.Bounds." .. gc[1], snapped, string.format("Bounds: %.0fx%.0fx%.0f", maxX - minX, maxY - minY, maxZ - minZ))
        end
    end

    -- 2. Pindai SpawnLocation, Sub-World, Folder Zona, Bangunan, & Titik Remote/Prompt
    local interestingKeywords = {
        "world", "zone", "island", "map", "area", "arena", "shop", "store", "sell", "buy",
        "portal", "teleport", "tp", "gate", "door", "cave", "mine", "boss", "lobby", "spawn",
        "secret", "vault", "bank", "lab", "base", "house", "building", "tower", "bridge", "dungeon"
    }

    local function MatchesInterestingName(nameStr)
        local low = nameStr:lower()
        for _, kw in ipairs(interestingKeywords) do
            if low:find(kw, 1, true) then
                return true
            end
        end
        return false
    end

    for _, obj in ipairs(Workspace:GetDescendants()) do
        if #corners >= 180 then break end
        if obj:IsA("SpawnLocation") then
            AddCornerEntry("SPAWN", "Spawn: " .. obj.Name, GetSlashPath(obj), obj.Position + Vector3.new(0, 3.5, 0), "SpawnLocation")
        elseif obj:IsA("ProximityPrompt") or obj:IsA("ClickDetector") then
            local parentPart = obj.Parent
            if parentPart and parentPart:IsA("Model") then
                parentPart = parentPart.PrimaryPart or parentPart:FindFirstChildWhichIsA("BasePart")
            end
            if parentPart and parentPart:IsA("BasePart") then
                local containerName = (parentPart.Parent and parentPart.Parent ~= Workspace) and (parentPart.Parent.Name .. "/" .. parentPart.Name) or parentPart.Name
                AddCornerEntry("REMOTE-SPOT", "Interaksi: " .. containerName, GetSlashPath(obj), parentPart.Position + Vector3.new(0, 3.5, 0), obj.ClassName)
            end
        elseif (obj:IsA("Model") or obj:IsA("Folder")) and MatchesInterestingName(obj.Name) then
            local targetPart = nil
            if obj:IsA("Model") then
                targetPart = obj.PrimaryPart or obj:FindFirstChildWhichIsA("BasePart", true)
            else
                targetPart = obj:FindFirstChildWhichIsA("BasePart", true)
            end
            if targetPart then
                local cat = (obj.Name:lower():find("world", 1, true) or obj.Name:lower():find("portal", 1, true) or obj.Name:lower():find("island", 1, true)) and "SUB-WORLD" or "SECTOR"
                AddCornerEntry(cat, obj.Name, GetSlashPath(obj), targetPart.Position + Vector3.new(0, 4, 0), obj.ClassName)
            end
        end
    end

    -- 3. Grid Sub-Sektor 4x4 untuk Memastikan Tidak Ada Sudut Tersembunyi yang Terlewat
    if partCount > 0 and minX < maxX then
        for gx = 0, 3 do
            for gz = 0, 3 do
                if #corners >= 220 then break end
                local sx = minX + ((maxX - minX) * (gx / 3))
                local sz = minZ + ((maxZ - minZ) * (gz / 3))
                local sy = (minY + maxY) * 0.5
                local snapped = SnapPositionToSolidGround(Vector3.new(sx, sy, sz), (maxY - minY) + 300)
                AddCornerEntry("GRID-SECTOR", string.format("Sektor Grid [%d,%d]", gx + 1, gz + 1), string.format("Workspace.Grid_%d_%d", gx + 1, gz + 1), snapped, "Grid Scan")
            end
        end
    end

    for i, c in ipairs(corners) do
        c.Index = i
    end
    State.MapCorners = corners
    return corners
end

local function TeleportToCornerEntry(entryOrIdx)
    if #State.MapCorners == 0 then
        ScanMapCornersDetailed()
    end
    local target = nil
    if type(entryOrIdx) == "table" and entryOrIdx.CFrame then
        target = entryOrIdx
    elseif type(entryOrIdx) == "number" then
        target = State.MapCorners[entryOrIdx]
    elseif type(entryOrIdx) == "string" then
        local q = entryOrIdx:lower()
        for _, c in ipairs(State.MapCorners) do
            if c.Title:lower():find(q, 1, true) or c.Category:lower():find(q, 1, true) or c.Path:lower():find(q, 1, true) then
                target = c
                break
            end
        end
    end
    if not target then
        return false, "Sudut map tidak ditemukan"
    end
    local ok, msg = SafePrecisionTeleportToCFrame(target.CFrame)
    if ok then
        return true, string.format("Teleport ke [%s] %s (%.0f, %.0f, %.0f)", target.Category, target.Title, target.Position.X, target.Position.Y, target.Position.Z)
    end
    return false, msg
end

local function SweepAllMapCornersAsync(delaySec, progressCb, autoCopyAfter)
    if State.IsSweepingCorners then
        return false, "Sweep sudut sedang berjalan"
    end
    State.IsSweepingCorners = true
    local corners = (#State.MapCorners > 0) and State.MapCorners or ScanMapCornersDetailed()
    local lp = Players.LocalPlayer
    local _, _, _, myHrp = GetLocalCharParts()
    local returnCF = myHrp and myHrp.CFrame or nil
    local stepDelay = math.clamp(tonumber(delaySec) or 0.42, 0.15, 5)

    task.spawn(function()
        for i, c in ipairs(corners) do
            if not State.Alive or not State.IsSweepingCorners then break end
            if progressCb then
                pcall(progressCb, string.format("Membaca sudut %d/%d: [%s] %s", i, #corners, c.Category, c.Title))
            end
            if lp and type(lp.RequestStreamAroundAsync) == "function" then
                pcall(function() lp:RequestStreamAroundAsync(c.Position) end)
            end
            SafePrecisionTeleportToCFrame(c.CFrame)
            task.wait(stepDelay)
        end
        if returnCF and State.Alive then
            SafePrecisionTeleportToCFrame(returnCF)
        end
        State.IsSweepingCorners = false
        if progressCb then
            pcall(progressCb, string.format("Selesai membaca %d sudut map!", #corners))
        end
        if autoCopyAfter and State.Alive then
            if Config.AutoRunUseProDetail and type(State.CopyProDetail) == "function" then
                State.CopyProDetail()
            elseif type(State.CopyNow) == "function" then
                State.CopyNow()
            end
        end
    end)
    return true, "Memulai pembacaan " .. tostring(#corners) .. " sudut map..."
end

FeatureAPI.MapCorners.Scan = ScanMapCornersDetailed
FeatureAPI.MapCorners.GetCorners = function() return State.MapCorners end
FeatureAPI.MapCorners.TeleportToIndex = TeleportToCornerEntry
FeatureAPI.MapCorners.TeleportToName = TeleportToCornerEntry
FeatureAPI.MapCorners.TeleportToVector3 = function(v3)
    if typeof(v3) ~= "Vector3" then return false, "Vector3 tidak valid" end
    return SafePrecisionTeleportToCFrame(CFrame.new(v3))
end
FeatureAPI.MapCorners.SweepAllCorners = SweepAllMapCornersAsync
Env.BimSakSinScanMapCorners = ScanMapCornersDetailed
Env.BimSakSinTeleportCorner = TeleportToCornerEntry

-- ----------------------------------------------------------------------------
-- FITUR 6: UNLIMITED-DISTANCE PLAYER ESP (RED BODY AURA + FONT-ONLY RG BACKDROP + YELLOW DIST)
-- ----------------------------------------------------------------------------
local ESPConn = nil
local ESPPlayerAddedConn = nil
local ESPPlayerRemovingConn = nil
local ESPBillboardHolder = nil

local function GetESPBillboardParent()
    if ESPBillboardHolder and ESPBillboardHolder.Parent then
        return ESPBillboardHolder
    end
    local holder = Instance.new("Folder")
    holder.Name = "BS_ESP_Holder_" .. tostring(math.random(10000, 99999))
    RegisterProtectedObj(holder)
    local targetParent = nil
    if Cap.gethui then
        local ok, hui = pcall(Cap.gethui)
        if ok and typeof(hui) == "Instance" then
            targetParent = hui
        end
    end
    if not targetParent then
        local okCg, cg = pcall(function() return game:GetService("CoreGui") end)
        if okCg and typeof(cg) == "Instance" then
            targetParent = cg
        end
    end
    if not targetParent and Players.LocalPlayer then
        targetParent = Players.LocalPlayer:FindFirstChildOfClass("PlayerGui")
    end
    if targetParent then
        holder.Parent = targetParent
        ESPBillboardHolder = holder
        return holder
    end
    return nil
end

local function DestroyPlayerESP(plr)
    local entry = State.ESPObjects[plr]
    if not entry then return end
    if entry.CharConn then
        pcall(function() entry.CharConn:Disconnect() end)
    end
    if entry.Highlight then
        pcall(function() entry.Highlight:Destroy() end)
    end
    if entry.Billboard then
        pcall(function() entry.Billboard:Destroy() end)
    end
    State.ESPObjects[plr] = nil
end

local function ClearAllESP()
    for plr in pairs(State.ESPObjects) do
        DestroyPlayerESP(plr)
    end
    table.clear(State.ESPObjects)
    if ESPBillboardHolder then
        pcall(function() ESPBillboardHolder:Destroy() end)
        ESPBillboardHolder = nil
    end
end

local function BuildESPForCharacter(plr, char)
    if not State.Alive or not State.ESPEnabled or not plr or plr == Players.LocalPlayer then return end
    local entry = State.ESPObjects[plr]
    if not entry then return end

    if entry.Highlight then
        pcall(function() entry.Highlight:Destroy() end)
        entry.Highlight = nil
    end
    if entry.Billboard then
        pcall(function() entry.Billboard:Destroy() end)
        entry.Billboard = nil
    end

    if not char or not char.Parent then return end
    local head = char:FindFirstChild("Head") or char:FindFirstChild("HumanoidRootPart") or char.PrimaryPart or char:FindFirstChildWhichIsA("BasePart")
    if not head then return end

    -- 1. Efek Karakter / Badan Pemain (Merah AlwaysOnTop tanpa batas jarak)
    local hl = Instance.new("Highlight")
    hl.Name = "BS_HL_" .. tostring(math.random(10000, 99999))
    hl.Adornee = char
    hl.DepthMode = Enum.HighlightDepthMode.AlwaysOnTop
    hl.FillColor = Color3.fromRGB(255, 28, 28)
    hl.FillTransparency = 0.44
    hl.OutlineColor = Color3.fromRGB(255, 72, 72)
    hl.OutlineTransparency = 0.04
    hl.Enabled = State.ESPCharEffect
    RegisterProtectedObj(hl)
    hl.Parent = char
    entry.Highlight = hl

    -- 2. BillboardGui Tanpa Batas Jarak & Skala Layar Tetap (Anti-Memenuhi Layar)
    local bbParent = GetESPBillboardParent()
    if not bbParent then return end

    local bb = Instance.new("BillboardGui")
    bb.Name = "BS_BB_" .. tostring(math.random(10000, 99999))
    bb.Adornee = head
    bb.AlwaysOnTop = true
    bb.MaxDistance = math.huge
    bb.Size = UDim2.fromOffset(220, 36)
    bb.StudsOffsetWorldSpace = Vector3.new(0, 2.7, 0)
    bb.ResetOnSpawn = false
    bb.Enabled = (State.ESPNameEnabled or State.ESPDistEnabled)
    RegisterProtectedObj(bb)
    bb.Parent = bbParent
    entry.Billboard = bb

    -- Nama Pemain: Font tidak terlalu tebal & tidak terlalu besar/kecil (GothamMedium 13), warna MERAH,
    -- TANPA banner kotak (BackgroundTransparency = 1), latar belakang hanya di huruf/font berwarna RG (Red-Green)!
    local nameLbl = Instance.new("TextLabel")
    nameLbl.Name = "NameFontOnly"
    nameLbl.Size = UDim2.new(1, 0, 0, 18)
    nameLbl.Position = UDim2.new(0, 0, 0, 0)
    nameLbl.BackgroundTransparency = 1
    nameLbl.BorderSizePixel = 0
    nameLbl.Font = Enum.Font.GothamMedium
    nameLbl.TextSize = 13
    nameLbl.TextColor3 = Color3.fromRGB(255, 42, 42)
    nameLbl.Text = plr.DisplayName
    nameLbl.Visible = State.ESPNameEnabled
    nameLbl.Parent = bb

    local nameStroke = Instance.new("UIStroke")
    nameStroke.ApplyStrokeMode = Enum.ApplyStrokeMode.Contextual
    nameStroke.LineJoinMode = Enum.LineJoinMode.Round
    nameStroke.Thickness = 2.0
    nameStroke.Color = Color3.fromRGB(255, 255, 255)
    nameStroke.Transparency = 0.08
    nameStroke.Parent = nameLbl

    local nameRgGrad = Instance.new("UIGradient")
    nameRgGrad.Color = ColorSequence.new({
        ColorSequenceKeypoint.new(0.0, Color3.fromRGB(255, 24, 24)),
        ColorSequenceKeypoint.new(0.5, Color3.fromRGB(28, 255, 76)),
        ColorSequenceKeypoint.new(1.0, Color3.fromRGB(255, 24, 24)),
    })
    nameRgGrad.Parent = nameStroke

    -- Jarak Pemain: Warna KUNING, font seimbang (GothamMedium 12), tanpa kotak banner, latar font RG!
    local distLbl = Instance.new("TextLabel")
    distLbl.Name = "DistFontOnly"
    distLbl.Size = UDim2.new(1, 0, 0, 16)
    distLbl.Position = UDim2.new(0, 0, 0, 18)
    distLbl.BackgroundTransparency = 1
    distLbl.BorderSizePixel = 0
    distLbl.Font = Enum.Font.GothamMedium
    distLbl.TextSize = 12
    distLbl.TextColor3 = Color3.fromRGB(255, 224, 38)
    distLbl.Text = "[0m]"
    distLbl.Visible = State.ESPDistEnabled
    distLbl.Parent = bb

    local distStroke = Instance.new("UIStroke")
    distStroke.ApplyStrokeMode = Enum.ApplyStrokeMode.Contextual
    distStroke.LineJoinMode = Enum.LineJoinMode.Round
    distStroke.Thickness = 1.8
    distStroke.Color = Color3.fromRGB(255, 255, 255)
    distStroke.Transparency = 0.08
    distStroke.Parent = distLbl

    local distRgGrad = Instance.new("UIGradient")
    distRgGrad.Color = ColorSequence.new({
        ColorSequenceKeypoint.new(0.0, Color3.fromRGB(255, 24, 24)),
        ColorSequenceKeypoint.new(0.5, Color3.fromRGB(28, 255, 76)),
        ColorSequenceKeypoint.new(1.0, Color3.fromRGB(255, 24, 24)),
    })
    distRgGrad.Parent = distStroke

    entry.NameLabel = nameLbl
    entry.DistLabel = distLbl
    entry.NameRgGrad = nameRgGrad
    entry.DistRgGrad = distRgGrad
end

local function RegisterPlayerESP(plr)
    if not plr or plr == Players.LocalPlayer then return end
    if State.ESPObjects[plr] then return end

    local entry = {}
    State.ESPObjects[plr] = entry

    if plr.Character then
        BuildESPForCharacter(plr, plr.Character)
    end

    entry.CharConn = TrackConn(plr.CharacterAdded:Connect(function(newChar)
        if State.Alive and State.ESPEnabled then
            task.wait(0.2)
            BuildESPForCharacter(plr, newChar)
        end
    end))
end

local function StartESPLoop()
    if ESPConn then return end
    local espClock = 0
    ESPConn = TrackConn(RunService.RenderStepped:Connect(function(dt)
        if not State.Alive or not State.ESPEnabled then return end
        espClock += dt
        local pulseAlpha = 0.42 + math.sin(espClock * 3.5) * 0.10
        local rgRot = (espClock * 90) % 360

        local _, _, _, myHrp = GetLocalCharParts()
        local myPos = myHrp and myHrp.Position or (Workspace.CurrentCamera and Workspace.CurrentCamera.CFrame.Position)

        for _, plr in ipairs(Players:GetPlayers()) do
            if plr ~= Players.LocalPlayer then
                local entry = State.ESPObjects[plr]
                if not entry then
                    RegisterPlayerESP(plr)
                    entry = State.ESPObjects[plr]
                end
                if entry then
                    local char = plr.Character
                    if char and (not entry.Highlight or entry.Highlight.Parent ~= char or not entry.Billboard or not entry.Billboard.Parent) then
                        BuildESPForCharacter(plr, char)
                    end

                    if entry.Highlight then
                        entry.Highlight.Enabled = State.ESPCharEffect
                        entry.Highlight.FillTransparency = pulseAlpha
                    end

                    if entry.Billboard then
                        entry.Billboard.Enabled = (State.ESPNameEnabled or State.ESPDistEnabled)
                    end

                    if entry.NameLabel then
                        entry.NameLabel.Visible = State.ESPNameEnabled
                        entry.NameLabel.Text = plr.DisplayName
                    end

                    if entry.NameRgGrad then
                        entry.NameRgGrad.Rotation = rgRot
                    end
                    if entry.DistRgGrad then
                        entry.DistRgGrad.Rotation = rgRot
                    end

                    if entry.DistLabel then
                        entry.DistLabel.Visible = State.ESPDistEnabled
                        local tPos = GetPlayerRootPosition(plr)
                        if myPos and tPos then
                            local studs = (tPos - myPos).Magnitude
                            entry.DistLabel.Text = "[" .. FormatDistanceMeters(studs) .. "]"
                            -- Jaga ukuran font tetap ringkas saat sangat jauh agar layar tidak penuh
                            if studs > 1500 then
                                entry.NameLabel.TextSize = 12
                                entry.DistLabel.TextSize = 11
                            else
                                entry.NameLabel.TextSize = 13
                                entry.DistLabel.TextSize = 12
                            end
                        else
                            entry.DistLabel.Text = "[Sub-World]"
                        end
                    end
                end
            end
        end
    end))
end

local function SetESPEnabled(enabled)
    State.ESPEnabled = (enabled == true)
    if State.ESPEnabled then
        for _, plr in ipairs(Players:GetPlayers()) do
            if plr ~= Players.LocalPlayer then
                RegisterPlayerESP(plr)
            end
        end
        if not ESPPlayerAddedConn then
            ESPPlayerAddedConn = TrackConn(Players.PlayerAdded:Connect(function(plr)
                if State.Alive and State.ESPEnabled then
                    RegisterPlayerESP(plr)
                end
            end))
        end
        if not ESPPlayerRemovingConn then
            ESPPlayerRemovingConn = TrackConn(Players.PlayerRemoving:Connect(function(plr)
                DestroyPlayerESP(plr)
            end))
        end
        StartESPLoop()
    else
        ClearAllESP()
    end
    return State.ESPEnabled
end

FeatureAPI.ESP.SetEnabled = SetESPEnabled
FeatureAPI.ESP.Toggle = function() return SetESPEnabled(not State.ESPEnabled) end
FeatureAPI.ESP.SetCharacterEffect = function(v) State.ESPCharEffect = (v == true) end
FeatureAPI.ESP.SetNameVisible = function(v) State.ESPNameEnabled = (v == true) end
FeatureAPI.ESP.SetDistanceVisible = function(v) State.ESPDistEnabled = (v == true) end
FeatureAPI.ESP.Refresh = function()
    if State.ESPEnabled then
        ClearAllESP()
        SetESPEnabled(true)
    end
end
FeatureAPI.ESP.GetState = function()
    return {
        Enabled = State.ESPEnabled,
        CharacterEffect = State.ESPCharEffect,
        NameVisible = State.ESPNameEnabled,
        DistanceVisible = State.ESPDistEnabled,
    }
end
Env.BimSakSinESP = function(arg)
    if type(arg) == "boolean" then
        return SetESPEnabled(arg)
    end
    return SetESPEnabled(not State.ESPEnabled)
end

-- 10. LUXURY GAMING UI (UI SCALE / RESIZE, LIVE THEME SWITCHER, STEALTH BOOT)
-- ============================================================================
local HttpService = game:GetService("HttpService")

local UIThemeOrder = {
    "Obsidian Platinum",
    "Royal Gold",
    "Cyber Cyan",
    "Crimson Velvet",
    "Emerald Phantom",
}

local UIThemes = {
    ["Obsidian Platinum"] = {
        MainBg          = Color3.fromRGB(12, 12, 15),
        MainTrans       = 0.06,
        SurfaceBg       = Color3.fromRGB(19, 19, 24),
        CardBg          = Color3.fromRGB(25, 25, 32),
        Accent          = Color3.fromRGB(244, 244, 250),
        AccentSoft      = Color3.fromRGB(185, 188, 200),
        AccentText      = Color3.fromRGB(12, 12, 15),
        TextPrimary     = Color3.fromRGB(244, 244, 249),
        TextSecondary   = Color3.fromRGB(205, 207, 218),
        TextMuted       = Color3.fromRGB(134, 136, 150),
        BorderStart     = Color3.fromRGB(250, 250, 255),
        BorderMid       = Color3.fromRGB(36, 36, 44),
        BorderEnd       = Color3.fromRGB(210, 214, 226),
        InnerStroke     = Color3.fromRGB(68, 70, 82),
        ProBtnBg        = Color3.fromRGB(22, 24, 31),
        ProBtnStroke    = Color3.fromRGB(215, 220, 235),
    },
    ["Royal Gold"] = {
        MainBg          = Color3.fromRGB(15, 12, 10),
        MainTrans       = 0.06,
        SurfaceBg       = Color3.fromRGB(24, 19, 15),
        CardBg          = Color3.fromRGB(32, 25, 19),
        Accent          = Color3.fromRGB(245, 204, 102),
        AccentSoft      = Color3.fromRGB(212, 168, 74),
        AccentText      = Color3.fromRGB(18, 14, 10),
        TextPrimary     = Color3.fromRGB(252, 245, 232),
        TextSecondary   = Color3.fromRGB(226, 212, 186),
        TextMuted       = Color3.fromRGB(164, 146, 118),
        BorderStart     = Color3.fromRGB(255, 222, 130),
        BorderMid       = Color3.fromRGB(54, 41, 24),
        BorderEnd       = Color3.fromRGB(218, 172, 72),
        InnerStroke     = Color3.fromRGB(92, 72, 42),
        ProBtnBg        = Color3.fromRGB(29, 23, 17),
        ProBtnStroke    = Color3.fromRGB(245, 204, 102),
    },
    ["Cyber Cyan"] = {
        MainBg          = Color3.fromRGB(10, 15, 22),
        MainTrans       = 0.06,
        SurfaceBg       = Color3.fromRGB(15, 23, 34),
        CardBg          = Color3.fromRGB(20, 31, 45),
        Accent          = Color3.fromRGB(0, 229, 255),
        AccentSoft      = Color3.fromRGB(56, 189, 248),
        AccentText      = Color3.fromRGB(8, 14, 20),
        TextPrimary     = Color3.fromRGB(236, 248, 255),
        TextSecondary   = Color3.fromRGB(194, 222, 240),
        TextMuted       = Color3.fromRGB(122, 156, 182),
        BorderStart     = Color3.fromRGB(0, 238, 255),
        BorderMid       = Color3.fromRGB(18, 46, 72),
        BorderEnd       = Color3.fromRGB(56, 189, 248),
        InnerStroke     = Color3.fromRGB(34, 78, 112),
        ProBtnBg        = Color3.fromRGB(16, 27, 40),
        ProBtnStroke    = Color3.fromRGB(0, 229, 255),
    },
    ["Crimson Velvet"] = {
        MainBg          = Color3.fromRGB(17, 10, 13),
        MainTrans       = 0.06,
        SurfaceBg       = Color3.fromRGB(26, 15, 20),
        CardBg          = Color3.fromRGB(35, 20, 26),
        Accent          = Color3.fromRGB(244, 63, 94),
        AccentSoft      = Color3.fromRGB(251, 113, 133),
        AccentText      = Color3.fromRGB(255, 245, 247),
        TextPrimary     = Color3.fromRGB(252, 238, 242),
        TextSecondary   = Color3.fromRGB(228, 194, 202),
        TextMuted       = Color3.fromRGB(168, 126, 136),
        BorderStart     = Color3.fromRGB(255, 92, 122),
        BorderMid       = Color3.fromRGB(58, 20, 30),
        BorderEnd       = Color3.fromRGB(225, 45, 78),
        InnerStroke     = Color3.fromRGB(94, 34, 48),
        ProBtnBg        = Color3.fromRGB(32, 18, 24),
        ProBtnStroke    = Color3.fromRGB(244, 63, 94),
    },
    ["Emerald Phantom"] = {
        MainBg          = Color3.fromRGB(10, 18, 15),
        MainTrans       = 0.06,
        SurfaceBg       = Color3.fromRGB(15, 27, 22),
        CardBg          = Color3.fromRGB(20, 36, 29),
        Accent          = Color3.fromRGB(16, 185, 129),
        AccentSoft      = Color3.fromRGB(52, 211, 153),
        AccentText      = Color3.fromRGB(8, 16, 13),
        TextPrimary     = Color3.fromRGB(236, 252, 245),
        TextSecondary   = Color3.fromRGB(192, 228, 214),
        TextMuted       = Color3.fromRGB(122, 166, 148),
        BorderStart     = Color3.fromRGB(52, 235, 168),
        BorderMid       = Color3.fromRGB(18, 56, 42),
        BorderEnd       = Color3.fromRGB(16, 185, 129),
        InnerStroke     = Color3.fromRGB(32, 86, 66),
        ProBtnBg        = Color3.fromRGB(16, 31, 25),
        ProBtnStroke    = Color3.fromRGB(52, 211, 153),
    },
}

local APPEARANCE_FOLDER = "BimSakSin_RBXLX_Config"
local APPEARANCE_FILE = APPEARANCE_FOLDER .. "/ui_appearance.json"

local function LoadUIAppearance()
    State.CurrentTheme = UIThemes[Config.DefaultTheme] and Config.DefaultTheme or "Obsidian Platinum"
    State.UIScale = math.clamp(tonumber(Config.DefaultUIScale) or 1.0, 0.65, 1.40)
    State.CustomWidth = 470
    State.CustomHeight = 508

    if Cap.readfile then
        local ok, raw = pcall(Cap.readfile, APPEARANCE_FILE)
        if ok and type(raw) == "string" and #raw > 0 then
            local decOk, data = pcall(function()
                return HttpService:JSONDecode(raw)
            end)
            if decOk and type(data) == "table" then
                if type(data.Theme) == "string" and UIThemes[data.Theme] then
                    State.CurrentTheme = data.Theme
                end
                if tonumber(data.Scale) then
                    State.UIScale = math.clamp(tonumber(data.Scale), 0.65, 1.40)
                end
                if tonumber(data.CustomWidth) then
                    State.CustomWidth = math.clamp(math.floor(tonumber(data.CustomWidth)), 380, 860)
                end
                if tonumber(data.CustomHeight) then
                    State.CustomHeight = math.clamp(math.floor(tonumber(data.CustomHeight)), 340, 720)
                end
            end
        end
    end
end

local function SaveUIAppearance()
    if not Cap.writefile then return end
    pcall(function()
        if Cap.makefolder and Cap.isfolder and not Cap.isfolder(APPEARANCE_FOLDER) then
            Cap.makefolder(APPEARANCE_FOLDER)
        end
        local payload = HttpService:JSONEncode({
            Theme = State.CurrentTheme,
            Scale = State.UIScale,
            CustomWidth = State.CustomWidth,
            CustomHeight = State.CustomHeight,
        })
        Cap.writefile(APPEARANCE_FILE, payload)
    end)
end

LoadUIAppearance()
local ActivePalette = UIThemes[State.CurrentTheme]

local ScreenGui = Instance.new("ScreenGui")
ScreenGui.ResetOnSpawn = false
ScreenGui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
ProtectGuiStealth(ScreenGui)

local MainFrame = Instance.new("Frame")
MainFrame.Size = UDim2.new(0, State.CustomWidth, 0, State.CustomHeight)
MainFrame.Position = UDim2.new(0.5, -math.floor(State.CustomWidth * 0.5), 0.5, -math.floor(State.CustomHeight * 0.5))
MainFrame.BackgroundColor3 = ActivePalette.MainBg
MainFrame.BackgroundTransparency = ActivePalette.MainTrans
MainFrame.BorderSizePixel = 0
MainFrame.ClipsDescendants = true
MainFrame.Parent = ScreenGui
Instance.new("UICorner", MainFrame).CornerRadius = UDim.new(0, 10)

local MainSizeConstraint = Instance.new("UISizeConstraint")
MainSizeConstraint.MinSize = Vector2.new(380, 340)
MainSizeConstraint.MaxSize = Vector2.new(860, 720)
MainSizeConstraint.Parent = MainFrame

local MainUIScale = Instance.new("UIScale")
MainUIScale.Scale = math.max(0.55, State.UIScale * 0.88)
MainUIScale.Parent = MainFrame

-- Luxury Execute Spring Entrance (halus, mewah, & bebas lag)
TweenService:Create(
    MainUIScale,
    TweenInfo.new(0.36, Enum.EasingStyle.Back, Enum.EasingDirection.Out),
    { Scale = State.UIScale }
):Play()

-- Outer Animated Luxury Border + Subtle Ambient Gloss
local Stroke = Instance.new("UIStroke")
Stroke.Thickness = 1.9
Stroke.Color = Color3.fromRGB(255, 255, 255)
Stroke.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
Stroke.Parent = MainFrame

local Grad = Instance.new("UIGradient")
Grad.Color = ColorSequence.new({
    ColorSequenceKeypoint.new(0, ActivePalette.BorderStart),
    ColorSequenceKeypoint.new(0.5, ActivePalette.BorderMid),
    ColorSequenceKeypoint.new(1, ActivePalette.BorderEnd),
})
Grad.Parent = Stroke

local TopGloss = Instance.new("Frame")
TopGloss.Name = "LuxuryTopGloss"
TopGloss.Size = UDim2.new(1, 0, 0, 56)
TopGloss.Position = UDim2.new(0, 0, 0, 0)
TopGloss.BackgroundColor3 = ActivePalette.Accent
TopGloss.BackgroundTransparency = 0.94
TopGloss.BorderSizePixel = 0
TopGloss.ZIndex = 1
TopGloss.Parent = MainFrame
Instance.new("UICorner", TopGloss).CornerRadius = UDim.new(0, 10)

local GlossGrad = Instance.new("UIGradient")
GlossGrad.Rotation = 90
GlossGrad.Transparency = NumberSequence.new({
    NumberSequenceKeypoint.new(0, 0.25),
    NumberSequenceKeypoint.new(1, 1),
})
GlossGrad.Parent = TopGloss

TrackConn(RunService.Heartbeat:Connect(function(dt)
    if State.Alive and Grad then
        Grad.Rotation = (Grad.Rotation + dt * 75) % 360
    end
end))

-- Luxury Execute Notification Pill (1x saat execute, tanpa spam tombol)
task.spawn(function()
    local toastGui = Instance.new("ScreenGui")
    toastGui.Name = State.StealthGuiName .. "_Toast"
    toastGui.ResetOnSpawn = false
    toastGui.DisplayOrder = 999
    if Cap.protect_gui then pcall(Cap.protect_gui, toastGui) end
    local toastParent = (Cap.gethui and select(2, pcall(Cap.gethui))) or ScreenGui.Parent
    if typeof(toastParent) == "Instance" then
        toastGui.Parent = toastParent
        State.BootToastGui = toastGui
    else
        toastGui:Destroy()
        return
    end

    local pill = Instance.new("Frame")
    pill.AnchorPoint = Vector2.new(0.5, 0)
    pill.Position = UDim2.new(0.5, 0, 0, -46)
    pill.Size = UDim2.fromOffset(296, 32)
    pill.BackgroundColor3 = ActivePalette.SurfaceBg
    pill.BackgroundTransparency = 0.08
    pill.BorderSizePixel = 0
    pill.Parent = toastGui
    Instance.new("UICorner", pill).CornerRadius = UDim.new(1, 0)

    local pillStroke = Instance.new("UIStroke")
    pillStroke.Thickness = 1.2
    pillStroke.Color = ActivePalette.Accent
    pillStroke.Parent = pill

    local pillDot = Instance.new("Frame")
    pillDot.AnchorPoint = Vector2.new(0, 0.5)
    pillDot.Position = UDim2.new(0, 13, 0.5, 0)
    pillDot.Size = UDim2.fromOffset(7, 7)
    pillDot.BackgroundColor3 = ActivePalette.Accent
    pillDot.BorderSizePixel = 0
    pillDot.Parent = pill
    Instance.new("UICorner", pillDot).CornerRadius = UDim.new(1, 0)

    local pillText = Instance.new("TextLabel")
    pillText.Position = UDim2.new(0, 26, 0, 0)
    pillText.Size = UDim2.new(1, -34, 1, 0)
    pillText.BackgroundTransparency = 1
    pillText.Font = Enum.Font.GothamBold
    pillText.TextSize = 11
    pillText.TextColor3 = ActivePalette.TextPrimary
    pillText.TextXAlignment = Enum.TextXAlignment.Left
    pillText.Text = "BIMSAKSIN HUB v5  •  STEALTH UI READY"
    pillText.Parent = pill

    TweenService:Create(pill, TweenInfo.new(0.38, Enum.EasingStyle.Quint, Enum.EasingDirection.Out), {
        Position = UDim2.new(0.5, 0, 0, 14)
    }):Play()

    task.wait(2.3)
    if pill and pill.Parent then
        local fadeOut = TweenService:Create(pill, TweenInfo.new(0.32, Enum.EasingStyle.Quad, Enum.EasingDirection.In), {
            Position = UDim2.new(0.5, 0, 0, -46),
            BackgroundTransparency = 1
        })
        fadeOut:Play()
        fadeOut.Completed:Wait()
    end
    if toastGui and toastGui.Parent then
        toastGui:Destroy()
    end
    State.BootToastGui = nil
end)

-- Letter-only Luxury Header (Tanpa blok solid)
local Header = Instance.new("Frame")
Header.Size = UDim2.new(1, 0, 0, 38)
Header.BackgroundTransparency = 1
Header.ZIndex = 3
Header.Parent = MainFrame

local HeaderDot = Instance.new("Frame")
HeaderDot.AnchorPoint = Vector2.new(0, 0.5)
HeaderDot.Position = UDim2.new(0, 13, 0.5, 0)
HeaderDot.Size = UDim2.fromOffset(7, 7)
HeaderDot.BackgroundColor3 = ActivePalette.Accent
HeaderDot.BorderSizePixel = 0
HeaderDot.ZIndex = 4
HeaderDot.Parent = Header
Instance.new("UICorner", HeaderDot).CornerRadius = UDim.new(1, 0)

local Title = Instance.new("TextLabel")
Title.Size = UDim2.new(1, -94, 1, 0)
Title.Position = UDim2.new(0, 26, 0, 0)
Title.BackgroundTransparency = 1
Title.Text = "BIMSAKSIN HUB v5  •  STEALTH COPIER"
Title.Font = Enum.Font.GothamBold
Title.TextSize = 12
Title.TextColor3 = ActivePalette.TextPrimary
Title.TextXAlignment = Enum.TextXAlignment.Left
Title.TextTruncate = Enum.TextTruncate.AtEnd
Title.ZIndex = 4
Title.Parent = Header

local HeaderDivider = Instance.new("Frame")
HeaderDivider.Size = UDim2.new(1, -24, 0, 1)
HeaderDivider.Position = UDim2.new(0, 12, 1, -1)
HeaderDivider.BackgroundColor3 = ActivePalette.Accent
HeaderDivider.BackgroundTransparency = 0.55
HeaderDivider.BorderSizePixel = 0
HeaderDivider.ZIndex = 3
HeaderDivider.Parent = Header

local DividerGrad = Instance.new("UIGradient")
DividerGrad.Transparency = NumberSequence.new({
    NumberSequenceKeypoint.new(0, 0.85),
    NumberSequenceKeypoint.new(0.25, 0.15),
    NumberSequenceKeypoint.new(0.75, 0.15),
    NumberSequenceKeypoint.new(1, 0.85),
})
DividerGrad.Parent = HeaderDivider

local MinBtn = Instance.new("TextButton")
MinBtn.Size = UDim2.new(0, 26, 0, 22)
MinBtn.Position = UDim2.new(1, -62, 0, 8)
MinBtn.BackgroundColor3 = ActivePalette.CardBg
MinBtn.Text = "—"
MinBtn.Font = Enum.Font.GothamBold
MinBtn.TextSize = 12
MinBtn.TextColor3 = ActivePalette.TextPrimary
MinBtn.ZIndex = 4
MinBtn.Parent = Header
Instance.new("UICorner", MinBtn).CornerRadius = UDim.new(0, 6)

local MinBtnStroke = Instance.new("UIStroke")
MinBtnStroke.Thickness = 1
MinBtnStroke.Color = ActivePalette.InnerStroke
MinBtnStroke.Transparency = 0.4
MinBtnStroke.Parent = MinBtn

local CloseBtn = Instance.new("TextButton")
CloseBtn.Size = UDim2.new(0, 26, 0, 22)
CloseBtn.Position = UDim2.new(1, -32, 0, 8)
CloseBtn.BackgroundColor3 = Color3.fromRGB(46, 20, 25)
CloseBtn.Text = "✕"
CloseBtn.Font = Enum.Font.GothamBold
CloseBtn.TextSize = 11
CloseBtn.TextColor3 = Color3.fromRGB(252, 136, 146)
CloseBtn.ZIndex = 4
CloseBtn.Parent = Header
Instance.new("UICorner", CloseBtn).CornerRadius = UDim.new(0, 6)

-- Dragging (PC + Android/iOS Touch)
do
    local dragging, dragInput, dragStart, startPos
    TrackConn(Header.InputBegan:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
            dragging = true
            dragStart = input.Position
            startPos = MainFrame.Position
            input.Changed:Connect(function()
                if input.UserInputState == Enum.UserInputState.End then dragging = false end
            end)
        end
    end))
    TrackConn(Header.InputChanged:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch then
            dragInput = input
        end
    end))
    TrackConn(UserInputService.InputChanged:Connect(function(input)
        if input == dragInput and dragging then
            local delta = input.Position - dragStart
            MainFrame.Position = UDim2.new(startPos.X.Scale, startPos.X.Offset + delta.X, startPos.Y.Scale, startPos.Y.Offset + delta.Y)
        end
    end))
end

local Body = Instance.new("Frame")
Body.Size = UDim2.new(1, -24, 1, -48)
Body.Position = UDim2.new(0, 12, 0, 40)
Body.BackgroundTransparency = 1
Body.ZIndex = 2
Body.Parent = MainFrame

local StatusLabel = Instance.new("TextLabel")
StatusLabel.Size = UDim2.new(1, 0, 0, 72)
StatusLabel.Position = UDim2.new(0, 0, 0, 0)
StatusLabel.BackgroundColor3 = ActivePalette.SurfaceBg
StatusLabel.Text = "Siap menyalin keseluruhan map & seluruh script secara otomatis di semua map Roblox..."
StatusLabel.Font = Enum.Font.Gotham
StatusLabel.TextSize = 11
StatusLabel.TextColor3 = ActivePalette.TextSecondary
StatusLabel.TextWrapped = true
StatusLabel.Parent = Body
Instance.new("UICorner", StatusLabel).CornerRadius = UDim.new(0, 7)

local StatusStroke = Instance.new("UIStroke")
StatusStroke.Thickness = 1
StatusStroke.Color = ActivePalette.InnerStroke
StatusStroke.Transparency = 0.5
StatusStroke.Parent = StatusLabel

local StatusPad = Instance.new("UIPadding")
StatusPad.PaddingLeft = UDim.new(0, 10)
StatusPad.PaddingRight = UDim.new(0, 10)
StatusPad.PaddingTop = UDim.new(0, 5)
StatusPad.PaddingBottom = UDim.new(0, 5)
StatusPad.Parent = StatusLabel

-- ============================================================================
-- LUXURY 4-TAB NAVIGATION BAR (COPY MAP | FLY & SPEED | TP & VIEW | ESP RADAR)
-- ============================================================================
local TabBar = Instance.new("Frame")
TabBar.Name = "LuxuryTabBar"
TabBar.Size = UDim2.new(1, 0, 0, 26)
TabBar.Position = UDim2.new(0, 0, 0, 77)
TabBar.BackgroundTransparency = 1
TabBar.Parent = Body

local TabContainer = Instance.new("Frame")
TabContainer.Name = "LuxuryTabContainer"
TabContainer.Size = UDim2.new(1, 0, 1, -108)
TabContainer.Position = UDim2.new(0, 0, 0, 108)
TabContainer.BackgroundTransparency = 1
TabContainer.Parent = Body

local CopyTabPage = Instance.new("Frame")
CopyTabPage.Name = "CopyTabPage"
CopyTabPage.Size = UDim2.fromScale(1, 1)
CopyTabPage.BackgroundTransparency = 1
CopyTabPage.Visible = true
CopyTabPage.Parent = TabContainer

local MoveTabPage = Instance.new("ScrollingFrame")
MoveTabPage.Name = "MoveTabPage"
MoveTabPage.Size = UDim2.fromScale(1, 1)
MoveTabPage.BackgroundTransparency = 1
MoveTabPage.BorderSizePixel = 0
MoveTabPage.ScrollBarThickness = 4
MoveTabPage.ScrollBarImageColor3 = ActivePalette.AccentSoft
MoveTabPage.AutomaticCanvasSize = Enum.AutomaticSize.Y
MoveTabPage.CanvasSize = UDim2.new(0, 0, 0, 0)
MoveTabPage.Visible = false
MoveTabPage.Parent = TabContainer

local MovePageLayout = Instance.new("UIListLayout", MoveTabPage)
MovePageLayout.Padding = UDim.new(0, 7)

local TeleportTabPage = Instance.new("Frame")
TeleportTabPage.Name = "TeleportTabPage"
TeleportTabPage.Size = UDim2.fromScale(1, 1)
TeleportTabPage.BackgroundTransparency = 1
TeleportTabPage.Visible = false
TeleportTabPage.Parent = TabContainer

local EspTabPage = Instance.new("ScrollingFrame")
EspTabPage.Name = "EspTabPage"
EspTabPage.Size = UDim2.fromScale(1, 1)
EspTabPage.BackgroundTransparency = 1
EspTabPage.BorderSizePixel = 0
EspTabPage.ScrollBarThickness = 4
EspTabPage.ScrollBarImageColor3 = ActivePalette.AccentSoft
EspTabPage.AutomaticCanvasSize = Enum.AutomaticSize.Y
EspTabPage.CanvasSize = UDim2.new(0, 0, 0, 0)
EspTabPage.Visible = false
EspTabPage.Parent = TabContainer

local EspPageLayout = Instance.new("UIListLayout", EspTabPage)
EspPageLayout.Padding = UDim.new(0, 7)

local TabButtons = {}
local TabSpecs = {
    { Id = "COPY", Label = "COPY MAP",     Page = CopyTabPage },
    { Id = "MOVE", Label = "FLY / SPEED",  Page = MoveTabPage },
    { Id = "TP",   Label = "TP & VIEW",    Page = TeleportTabPage },
    { Id = "ESP",  Label = "ESP RADAR",    Page = EspTabPage },
}

local function RefreshTabStyles()
    for _, spec in ipairs(TabSpecs) do
        local info = TabButtons[spec.Id]
        local active = (State.ActiveTab == spec.Id)
        spec.Page.Visible = active
        if info then
            info.Btn.BackgroundColor3 = active and ActivePalette.Accent or ActivePalette.CardBg
            info.Btn.TextColor3 = active and ActivePalette.AccentText or ActivePalette.TextSecondary
            info.Stroke.Color = active and ActivePalette.Accent or ActivePalette.InnerStroke
            info.Stroke.Transparency = active and 0.15 or 0.45
        end
    end
end

for idx, spec in ipairs(TabSpecs) do
    local tBtn = Instance.new("TextButton")
    tBtn.Name = "Tab_" .. spec.Id
    tBtn.Size = UDim2.new(0.25, -3, 1, 0)
    tBtn.Position = UDim2.new((idx - 1) * 0.25, (idx == 1) and 0 or 2, 0, 0)
    tBtn.BackgroundColor3 = (idx == 1) and ActivePalette.Accent or ActivePalette.CardBg
    tBtn.Font = Enum.Font.GothamBold
    tBtn.TextSize = 9
    tBtn.TextColor3 = (idx == 1) and ActivePalette.AccentText or ActivePalette.TextSecondary
    tBtn.Text = spec.Label
    tBtn.Parent = TabBar
    Instance.new("UICorner", tBtn).CornerRadius = UDim.new(0, 6)

    local tStroke = Instance.new("UIStroke")
    tStroke.Thickness = 1
    tStroke.Color = (idx == 1) and ActivePalette.Accent or ActivePalette.InnerStroke
    tStroke.Transparency = (idx == 1) and 0.15 or 0.45
    tStroke.Parent = tBtn

    TabButtons[spec.Id] = { Btn = tBtn, Stroke = tStroke }
    TrackConn(tBtn.MouseButton1Click:Connect(function()
        State.ActiveTab = spec.Id
        RefreshTabStyles()
    end))
end

-- ============================================================================
-- TAB 1: COPY MAP & REMOTE SPY (ORIGINAL CONTROLS INTACT)
-- ============================================================================
-- Scope Mode Switcher + Live Remote Search Filter
local ScopeModes = {
    { Id = "FULL_MAP_AND_SCRIPTS", Label = "MODE: FULL MAP + ALL SCRIPTS" },
    { Id = "DEEP_STREAM_ALL", Label = "MODE: STREAM SWEEP + FULL MAP" },
    { Id = "SCRIPTS_AND_API_ONLY", Label = "MODE: ALL SCRIPTS + API ONLY" },
}
local currentScopeIdx = 1

local ScopeBtn = Instance.new("TextButton")
ScopeBtn.Size = UDim2.new(0.56, -3, 0, 26)
ScopeBtn.Position = UDim2.new(0, 0, 0, 0)
ScopeBtn.BackgroundColor3 = ActivePalette.CardBg
ScopeBtn.Text = ScopeModes[1].Label
ScopeBtn.Font = Enum.Font.GothamBold
ScopeBtn.TextSize = 9
ScopeBtn.TextColor3 = ActivePalette.TextPrimary
ScopeBtn.Parent = CopyTabPage
Instance.new("UICorner", ScopeBtn).CornerRadius = UDim.new(0, 6)

local ScopeStroke = Instance.new("UIStroke")
ScopeStroke.Thickness = 1
ScopeStroke.Color = ActivePalette.InnerStroke
ScopeStroke.Transparency = 0.45
ScopeStroke.Parent = ScopeBtn

TrackConn(ScopeBtn.MouseButton1Click:Connect(function()
    currentScopeIdx = (currentScopeIdx % #ScopeModes) + 1
    Config.CopyScope = ScopeModes[currentScopeIdx].Id
    ScopeBtn.Text = ScopeModes[currentScopeIdx].Label
end))

local SearchBox = Instance.new("TextBox")
SearchBox.Size = UDim2.new(0.44, -3, 0, 26)
SearchBox.Position = UDim2.new(0.56, 3, 0, 0)
SearchBox.BackgroundColor3 = ActivePalette.SurfaceBg
SearchBox.PlaceholderText = "Filter remote..."
SearchBox.Text = ""
SearchBox.Font = Enum.Font.Gotham
SearchBox.TextSize = 10
SearchBox.TextColor3 = ActivePalette.TextPrimary
SearchBox.PlaceholderColor3 = ActivePalette.TextMuted
SearchBox.ClearTextOnFocus = false
SearchBox.Parent = CopyTabPage
Instance.new("UICorner", SearchBox).CornerRadius = UDim.new(0, 6)

local SearchStroke = Instance.new("UIStroke")
SearchStroke.Thickness = 1
SearchStroke.Color = ActivePalette.InnerStroke
SearchStroke.Transparency = 0.45
SearchStroke.Parent = SearchBox

local AntiProtectBtn = Instance.new("TextButton")
AntiProtectBtn.Size = UDim2.new(1, 0, 0, 24)
AntiProtectBtn.Position = UDim2.new(0, 0, 0, 31)
AntiProtectBtn.BackgroundColor3 = Color3.fromRGB(20, 26, 24)
AntiProtectBtn.Text = "ANTI-PROTECT SHIELD: ACTIVE (7-LAYER STEALTH | 0 BLOCKED)"
AntiProtectBtn.Font = Enum.Font.GothamBold
AntiProtectBtn.TextSize = 9
AntiProtectBtn.TextColor3 = Color3.fromRGB(165, 245, 200)
AntiProtectBtn.Parent = CopyTabPage
Instance.new("UICorner", AntiProtectBtn).CornerRadius = UDim.new(0, 6)

local function RefreshAntiProtectLabel()
    if not AntiProtectBtn or not AntiProtectBtn.Parent then return end
    if Config.StealthAntiDetect then
        AntiProtectBtn.BackgroundColor3 = Color3.fromRGB(20, 26, 24)
        AntiProtectBtn.TextColor3 = Color3.fromRGB(165, 245, 200)
        AntiProtectBtn.Text = string.format("ANTI-PROTECT SHIELD: ACTIVE (7-LAYER STEALTH | %d BLOCKED)", State.BlockedDetections)
    else
        AntiProtectBtn.BackgroundColor3 = Color3.fromRGB(36, 22, 24)
        AntiProtectBtn.TextColor3 = Color3.fromRGB(245, 160, 160)
        AntiProtectBtn.Text = "ANTI-PROTECT SHIELD: OFF (KLIK UNTUK AKTIFKAN)"
    end
end

TrackConn(AntiProtectBtn.MouseButton1Click:Connect(function()
    Config.StealthAntiDetect = not Config.StealthAntiDetect
    if Config.StealthAntiDetect then
        NeutralizeTelemetryListeners()
        InstallAntiKickFunctionHook()
    end
    RefreshAntiProtectLabel()
end))

task.spawn(function()
    local lastCount = -1
    while State.Alive do
        if State.BlockedDetections ~= lastCount then
            lastCount = State.BlockedDetections
            RefreshAntiProtectLabel()
        end
        task.wait(0.8)
    end
end)

-- ============================================================================
-- LUXURY APPEARANCE TOOLBAR: LIVE THEME SWITCHER & UI SCALE (65% - 140%)
-- ============================================================================
local AppearanceBar = Instance.new("Frame")
AppearanceBar.Name = "LuxuryAppearanceBar"
AppearanceBar.Size = UDim2.new(1, 0, 0, 28)
AppearanceBar.Position = UDim2.new(0, 0, 0, 60)
AppearanceBar.BackgroundTransparency = 1
AppearanceBar.Parent = CopyTabPage

local ThemeBtn = Instance.new("TextButton")
ThemeBtn.Name = "ThemeSwitcherBtn"
ThemeBtn.Size = UDim2.new(0.49, -3, 1, 0)
ThemeBtn.Position = UDim2.new(0, 0, 0, 0)
ThemeBtn.BackgroundColor3 = ActivePalette.CardBg
ThemeBtn.Font = Enum.Font.GothamBold
ThemeBtn.TextSize = 9
ThemeBtn.TextColor3 = ActivePalette.Accent
ThemeBtn.Text = "TEMA: " .. State.CurrentTheme:upper() .. " ▾"
ThemeBtn.TextTruncate = Enum.TextTruncate.AtEnd
ThemeBtn.Parent = AppearanceBar
Instance.new("UICorner", ThemeBtn).CornerRadius = UDim.new(0, 6)

local ThemeBtnStroke = Instance.new("UIStroke")
ThemeBtnStroke.Thickness = 1
ThemeBtnStroke.Color = ActivePalette.Accent
ThemeBtnStroke.Transparency = 0.45
ThemeBtnStroke.Parent = ThemeBtn

local ScaleGroup = Instance.new("Frame")
ScaleGroup.Name = "UIScaleControlGroup"
ScaleGroup.Size = UDim2.new(0.51, -3, 1, 0)
ScaleGroup.Position = UDim2.new(0.49, 3, 0, 0)
ScaleGroup.BackgroundColor3 = ActivePalette.SurfaceBg
ScaleGroup.BorderSizePixel = 0
ScaleGroup.Parent = AppearanceBar
Instance.new("UICorner", ScaleGroup).CornerRadius = UDim.new(0, 6)

local ScaleGroupStroke = Instance.new("UIStroke")
ScaleGroupStroke.Thickness = 1
ScaleGroupStroke.Color = ActivePalette.InnerStroke
ScaleGroupStroke.Transparency = 0.45
ScaleGroupStroke.Parent = ScaleGroup

local ScalePctLabel = Instance.new("TextLabel")
ScalePctLabel.Size = UDim2.new(0, 42, 1, 0)
ScalePctLabel.Position = UDim2.new(0, 4, 0, 0)
ScalePctLabel.BackgroundTransparency = 1
ScalePctLabel.Font = Enum.Font.GothamBold
ScalePctLabel.TextSize = 9
ScalePctLabel.TextColor3 = ActivePalette.Accent
ScalePctLabel.Text = string.format("%d%%", math.floor(State.UIScale * 100 + 0.5))
ScalePctLabel.Parent = ScaleGroup

local ScaleBtnsHolder = Instance.new("Frame")
ScaleBtnsHolder.Size = UDim2.new(1, -48, 1, -4)
ScaleBtnsHolder.Position = UDim2.new(0, 46, 0, 2)
ScaleBtnsHolder.BackgroundTransparency = 1
ScaleBtnsHolder.Parent = ScaleGroup

local ScaleRowLayout = Instance.new("UIListLayout")
ScaleRowLayout.FillDirection = Enum.FillDirection.Horizontal
ScaleRowLayout.HorizontalAlignment = Enum.HorizontalAlignment.Right
ScaleRowLayout.VerticalAlignment = Enum.VerticalAlignment.Center
ScaleRowLayout.Padding = UDim.new(0, 3)
ScaleRowLayout.Parent = ScaleBtnsHolder

local ScalePresetButtons = {}
local function SetPanelUIScale(newScale)
    local clamped = math.clamp(math.floor(newScale * 100 + 0.5) / 100, 0.65, 1.40)
    State.UIScale = clamped
    ScalePctLabel.Text = string.format("%d%%", math.floor(clamped * 100 + 0.5))
    TweenService:Create(MainUIScale, TweenInfo.new(0.16, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), {
        Scale = clamped
    }):Play()
    SaveUIAppearance()
end

local scalePresets = {
    { Text = "-",    Fn = function() SetPanelUIScale(State.UIScale - 0.05) end, W = 20 },
    { Text = "85%",  Fn = function() SetPanelUIScale(0.85) end,                 W = 30 },
    { Text = "100%", Fn = function() SetPanelUIScale(1.00) end,                 W = 34 },
    { Text = "115%", Fn = function() SetPanelUIScale(1.15) end,                 W = 34 },
    { Text = "+",    Fn = function() SetPanelUIScale(State.UIScale + 0.05) end, W = 20 },
}

for _, sp in ipairs(scalePresets) do
    local sBtn = Instance.new("TextButton")
    sBtn.Size = UDim2.new(0, sp.W, 1, 0)
    sBtn.BackgroundColor3 = ActivePalette.CardBg
    sBtn.Font = Enum.Font.GothamBold
    sBtn.TextSize = 8
    sBtn.TextColor3 = ActivePalette.TextPrimary
    sBtn.Text = sp.Text
    sBtn.Parent = ScaleBtnsHolder
    Instance.new("UICorner", sBtn).CornerRadius = UDim.new(0, 4)
    table.insert(ScalePresetButtons, sBtn)

    TrackConn(sBtn.MouseButton1Click:Connect(function()
        sp.Fn()
    end))
end

-- Responsive RemoteScroll (otomatis melebar/memanjang saat MainFrame di-resize)
local RemoteScroll = Instance.new("ScrollingFrame")
RemoteScroll.Size = UDim2.new(1, 0, 1, -172)
RemoteScroll.Position = UDim2.new(0, 0, 0, 94)
RemoteScroll.BackgroundColor3 = ActivePalette.SurfaceBg
RemoteScroll.BorderSizePixel = 0
RemoteScroll.ScrollBarThickness = 4
RemoteScroll.ScrollBarImageColor3 = ActivePalette.AccentSoft
RemoteScroll.AutomaticCanvasSize = Enum.AutomaticSize.Y
RemoteScroll.CanvasSize = UDim2.new(0, 0, 0, 0)
RemoteScroll.Parent = CopyTabPage
Instance.new("UICorner", RemoteScroll).CornerRadius = UDim.new(0, 7)

local RemoteScrollStroke = Instance.new("UIStroke")
RemoteScrollStroke.Thickness = 1
RemoteScrollStroke.Color = ActivePalette.InnerStroke
RemoteScrollStroke.Transparency = 0.5
RemoteScrollStroke.Parent = RemoteScroll

local RLayout = Instance.new("UIListLayout", RemoteScroll)
RLayout.Padding = UDim.new(0, 3)

local function ApplyRemoteFilter()
    local q = (SearchBox.Text or ""):lower()
    for _, child in ipairs(RemoteScroll:GetChildren()) do
        if child:IsA("TextButton") then
            child.Visible = (q == "") or (child.Text:lower():find(q, 1, true) ~= nil)
        end
    end
end
TrackConn(SearchBox:GetPropertyChangedSignal("Text"):Connect(ApplyRemoteFilter))

local remoteButtons = {}
OnRemoteLogged = function(entry)
    if not State.Alive or not RemoteScroll then return end
    if #remoteButtons >= 120 then
        local oldest = table.remove(remoteButtons, 1)
        if oldest and oldest.Parent then
            oldest:Destroy()
        end
    end
    local dirBadge = (entry.Direction == "Incoming") and "[IN]" or "[OUT]"
    local btn = Instance.new("TextButton")
    btn.Size = UDim2.new(1, -4, 0, 26)
    btn.BackgroundColor3 = (entry.Direction == "Incoming") and Color3.fromRGB(24, 30, 36) or ActivePalette.CardBg
    btn.Text = string.format(" #%d %s %s:%s(%s)", entry.Index, dirBadge, entry.Name, entry.Method, entry.Args:sub(1, 42))
    btn.Font = Enum.Font.Code
    btn.TextSize = 10
    btn.TextColor3 = ActivePalette.TextPrimary
    btn.TextXAlignment = Enum.TextXAlignment.Left
    btn.TextTruncate = Enum.TextTruncate.AtEnd
    local q = (SearchBox.Text or ""):lower()
    btn.Visible = (q == "") or (btn.Text:lower():find(q, 1, true) ~= nil)
    btn.Parent = RemoteScroll
    table.insert(remoteButtons, btn)
    Instance.new("UICorner", btn).CornerRadius = UDim.new(0, 4)

    TrackConn(btn.MouseButton1Click:Connect(function()
        if Cap.setclipboard then
            pcall(Cap.setclipboard, entry.Replay)
            local old = btn.Text
            btn.Text = " [COPIED] " .. entry.Name
            task.delay(0.7, function()
                if btn and btn.Parent then btn.Text = old end
            end)
        end
    end))
end

local CopyApiBtn = Instance.new("TextButton")
CopyApiBtn.Size = UDim2.new(0.42, -4, 0, 32)
CopyApiBtn.Position = UDim2.new(0, 0, 1, -72)
CopyApiBtn.BackgroundColor3 = ActivePalette.CardBg
CopyApiBtn.Text = "COPY GUIDE & API"
CopyApiBtn.Font = Enum.Font.GothamBold
CopyApiBtn.TextSize = 10
CopyApiBtn.TextColor3 = ActivePalette.TextPrimary
CopyApiBtn.Parent = CopyTabPage
Instance.new("UICorner", CopyApiBtn).CornerRadius = UDim.new(0, 6)

local CopyApiStroke = Instance.new("UIStroke")
CopyApiStroke.Thickness = 1
CopyApiStroke.Color = ActivePalette.InnerStroke
CopyApiStroke.Transparency = 0.4
CopyApiStroke.Parent = CopyApiBtn

TrackConn(CopyApiBtn.MouseButton1Click:Connect(function()
    if Cap.setclipboard and #State.LastSummaryText > 0 then
        pcall(Cap.setclipboard, State.LastSummaryText)
        CopyApiBtn.Text = "COPIED!"
        task.delay(0.9, function()
            if CopyApiBtn and CopyApiBtn.Parent then CopyApiBtn.Text = "COPY GUIDE & API" end
        end)
    end
end))

local TriggerExport
local TriggerProDetailExport
local ReExportBtn = Instance.new("TextButton")
ReExportBtn.Size = UDim2.new(0.58, -4, 0, 32)
ReExportBtn.Position = UDim2.new(0.42, 4, 1, -72)
ReExportBtn.BackgroundColor3 = ActivePalette.Accent
ReExportBtn.Text = "COPY FULL MAP + SCRIPTS"
ReExportBtn.Font = Enum.Font.GothamBold
ReExportBtn.TextSize = 10
ReExportBtn.TextColor3 = ActivePalette.AccentText
ReExportBtn.Parent = CopyTabPage
Instance.new("UICorner", ReExportBtn).CornerRadius = UDim.new(0, 6)

-- Tombol Baru: REMOTE COPY ANTI-FREEZE PRO DETAIL (.RBXLX STREAMING)
local ProDetailBtn = Instance.new("TextButton")
ProDetailBtn.Name = "ProDetailAntiFreezeBtn"
ProDetailBtn.Size = UDim2.new(1, 0, 0, 32)
ProDetailBtn.Position = UDim2.new(0, 0, 1, -34)
ProDetailBtn.BackgroundColor3 = ActivePalette.ProBtnBg
ProDetailBtn.Text = "REMOTE COPY ANTI-FREEZE PRO DETAIL (.RBXLX)"
ProDetailBtn.Font = Enum.Font.GothamBold
ProDetailBtn.TextSize = 10
ProDetailBtn.TextColor3 = ActivePalette.TextPrimary
ProDetailBtn.Parent = CopyTabPage
Instance.new("UICorner", ProDetailBtn).CornerRadius = UDim.new(0, 6)

local ProStroke = Instance.new("UIStroke")
ProStroke.Thickness = 1.2
ProStroke.Color = ActivePalette.ProBtnStroke
ProStroke.Parent = ProDetailBtn

-- ============================================================================
-- TAB 2: FITUR 1 (ADMIN ANALOG FLY), FITUR 2 (UNLIMITED WALKHACK), FITUR 3 (NOCLIP)
-- ============================================================================
local function CreateLuxurySectionCard(parent, heightPx)
    local card = Instance.new("Frame")
    card.Size = UDim2.new(1, -4, 0, heightPx)
    card.BackgroundColor3 = ActivePalette.SurfaceBg
    card.BorderSizePixel = 0
    card.Parent = parent
    Instance.new("UICorner", card).CornerRadius = UDim.new(0, 7)
    local st = Instance.new("UIStroke")
    st.Thickness = 1
    st.Color = ActivePalette.InnerStroke
    st.Transparency = 0.45
    st.Parent = card
    return card
end

-- CARD 1: SMOOTH ADMIN ANALOG FLY
local FlyCard = CreateLuxurySectionCard(MoveTabPage, 114)

local FlyTitle = Instance.new("TextLabel")
FlyTitle.Size = UDim2.new(0.62, 0, 0, 22)
FlyTitle.Position = UDim2.new(0, 10, 0, 6)
FlyTitle.BackgroundTransparency = 1
FlyTitle.Font = Enum.Font.GothamBold
FlyTitle.TextSize = 10
FlyTitle.TextXAlignment = Enum.TextXAlignment.Left
FlyTitle.TextColor3 = ActivePalette.TextPrimary
FlyTitle.Text = "1. FLY ADMIN ANALOG (KAMERA • NO LIMIT)"
FlyTitle.Parent = FlyCard

local FlyToggleBtn = Instance.new("TextButton")
FlyToggleBtn.Size = UDim2.new(0.34, -10, 0, 24)
FlyToggleBtn.Position = UDim2.new(0.66, 0, 0, 6)
FlyToggleBtn.BackgroundColor3 = ActivePalette.CardBg
FlyToggleBtn.Font = Enum.Font.GothamBold
FlyToggleBtn.TextSize = 9
FlyToggleBtn.TextColor3 = ActivePalette.TextPrimary
FlyToggleBtn.Text = "FLY: OFF"
FlyToggleBtn.Parent = FlyCard
Instance.new("UICorner", FlyToggleBtn).CornerRadius = UDim.new(0, 5)

local FlySpeedInput = Instance.new("TextBox")
FlySpeedInput.Size = UDim2.new(0.36, -6, 0, 26)
FlySpeedInput.Position = UDim2.new(0, 10, 0, 36)
FlySpeedInput.BackgroundColor3 = ActivePalette.CardBg
FlySpeedInput.Font = Enum.Font.GothamBold
FlySpeedInput.TextSize = 10
FlySpeedInput.TextColor3 = ActivePalette.Accent
FlySpeedInput.PlaceholderText = "Speed (No Limit)"
FlySpeedInput.Text = tostring(State.FlySpeed)
FlySpeedInput.ClearTextOnFocus = false
FlySpeedInput.Parent = FlyCard
Instance.new("UICorner", FlySpeedInput).CornerRadius = UDim.new(0, 5)

local function RefreshFlyUI()
    FlyToggleBtn.Text = State.FlyEnabled and "FLY: ACTIVE" or "FLY: OFF"
    FlyToggleBtn.BackgroundColor3 = State.FlyEnabled and Color3.fromRGB(22, 110, 68) or ActivePalette.CardBg
    FlyToggleBtn.TextColor3 = State.FlyEnabled and Color3.fromRGB(235, 255, 242) or ActivePalette.TextPrimary
    FlySpeedInput.Text = tostring(State.FlySpeed)
end

TrackConn(FlyToggleBtn.MouseButton1Click:Connect(function()
    SetFlyEnabled(not State.FlyEnabled)
    RefreshFlyUI()
    StatusLabel.Text = State.FlyEnabled
        and string.format("Admin Analog Fly AKTIF (Speed: %s | Arah mengikuti kamera & analog).", tostring(State.FlySpeed))
        or "Admin Analog Fly dimatikan."
end))

TrackConn(FlySpeedInput.FocusLost:Connect(function()
    local val = tonumber(FlySpeedInput.Text)
    if val and val >= 0 then
        SetFlySpeed(val)
    end
    RefreshFlyUI()
end))

local flyPresets = {
    { Txt = "-25",  Fn = function() SetFlySpeed(math.max(1, State.FlySpeed - 25)) end },
    { Txt = "+25",  Fn = function() SetFlySpeed(State.FlySpeed + 25) end },
    { Txt = "x2",   Fn = function() SetFlySpeed(math.max(10, State.FlySpeed * 2)) end },
    { Txt = "x10",  Fn = function() SetFlySpeed(math.max(10, State.FlySpeed * 10)) end },
}
for i, fp in ipairs(flyPresets) do
    local b = Instance.new("TextButton")
    b.Size = UDim2.new(0.145, -3, 0, 26)
    b.Position = UDim2.new(0.37 + (i - 1) * 0.152, 0, 0, 36)
    b.BackgroundColor3 = ActivePalette.CardBg
    b.Font = Enum.Font.GothamBold
    b.TextSize = 9
    b.TextColor3 = ActivePalette.TextPrimary
    b.Text = fp.Txt
    b.Parent = FlyCard
    Instance.new("UICorner", b).CornerRadius = UDim.new(0, 5)
    TrackConn(b.MouseButton1Click:Connect(function()
        fp.Fn()
        RefreshFlyUI()
    end))
end

-- Tombol Naik / Turun Analog (Mobile Touch + PC)
local FlyUpBtn = Instance.new("TextButton")
FlyUpBtn.Size = UDim2.new(0.48, -10, 0, 24)
FlyUpBtn.Position = UDim2.new(0, 10, 0, 70)
FlyUpBtn.BackgroundColor3 = ActivePalette.CardBg
FlyUpBtn.Font = Enum.Font.GothamBold
FlyUpBtn.TextSize = 9
FlyUpBtn.TextColor3 = ActivePalette.TextSecondary
FlyUpBtn.Text = "▲ NAIK (HOLD / SPACE)"
FlyUpBtn.Parent = FlyCard
Instance.new("UICorner", FlyUpBtn).CornerRadius = UDim.new(0, 5)

TrackConn(FlyUpBtn.InputBegan:Connect(function(inp)
    if inp.UserInputType == Enum.UserInputType.MouseButton1 or inp.UserInputType == Enum.UserInputType.Touch then
        State.FlyUpHeld = true
    end
end))
TrackConn(FlyUpBtn.InputEnded:Connect(function(inp)
    if inp.UserInputType == Enum.UserInputType.MouseButton1 or inp.UserInputType == Enum.UserInputType.Touch then
        State.FlyUpHeld = false
    end
end))

local FlyDownBtn = Instance.new("TextButton")
FlyDownBtn.Size = UDim2.new(0.48, -10, 0, 24)
FlyDownBtn.Position = UDim2.new(0.52, 0, 0, 70)
FlyDownBtn.BackgroundColor3 = ActivePalette.CardBg
FlyDownBtn.Font = Enum.Font.GothamBold
FlyDownBtn.TextSize = 9
FlyDownBtn.TextColor3 = ActivePalette.TextSecondary
FlyDownBtn.Text = "▼ TURUN (HOLD / CTRL)"
FlyDownBtn.Parent = FlyCard
Instance.new("UICorner", FlyDownBtn).CornerRadius = UDim.new(0, 5)

TrackConn(FlyDownBtn.InputBegan:Connect(function(inp)
    if inp.UserInputType == Enum.UserInputType.MouseButton1 or inp.UserInputType == Enum.UserInputType.Touch then
        State.FlyDownHeld = true
    end
end))
TrackConn(FlyDownBtn.InputEnded:Connect(function(inp)
    if inp.UserInputType == Enum.UserInputType.MouseButton1 or inp.UserInputType == Enum.UserInputType.Touch then
        State.FlyDownHeld = false
    end
end))

-- CARD 2: UNLIMITED WALKHACK / SPEED
local WalkCard = CreateLuxurySectionCard(MoveTabPage, 76)

local WalkTitle = Instance.new("TextLabel")
WalkTitle.Size = UDim2.new(0.62, 0, 0, 22)
WalkTitle.Position = UDim2.new(0, 10, 0, 6)
WalkTitle.BackgroundTransparency = 1
WalkTitle.Font = Enum.Font.GothamBold
WalkTitle.TextSize = 10
WalkTitle.TextXAlignment = Enum.TextXAlignment.Left
WalkTitle.TextColor3 = ActivePalette.TextPrimary
WalkTitle.Text = "2. WALKHACK / SPEED (TANPA BATAS LIMIT)"
WalkTitle.Parent = WalkCard

local WalkToggleBtn = Instance.new("TextButton")
WalkToggleBtn.Size = UDim2.new(0.34, -10, 0, 24)
WalkToggleBtn.Position = UDim2.new(0.66, 0, 0, 6)
WalkToggleBtn.BackgroundColor3 = ActivePalette.CardBg
WalkToggleBtn.Font = Enum.Font.GothamBold
WalkToggleBtn.TextSize = 9
WalkToggleBtn.TextColor3 = ActivePalette.TextPrimary
WalkToggleBtn.Text = "SPEED: OFF"
WalkToggleBtn.Parent = WalkCard
Instance.new("UICorner", WalkToggleBtn).CornerRadius = UDim.new(0, 5)

local WalkSpeedInput = Instance.new("TextBox")
WalkSpeedInput.Size = UDim2.new(0.36, -6, 0, 26)
WalkSpeedInput.Position = UDim2.new(0, 10, 0, 36)
WalkSpeedInput.BackgroundColor3 = ActivePalette.CardBg
WalkSpeedInput.Font = Enum.Font.GothamBold
WalkSpeedInput.TextSize = 10
WalkSpeedInput.TextColor3 = ActivePalette.Accent
WalkSpeedInput.PlaceholderText = "WalkSpeed..."
WalkSpeedInput.Text = tostring(State.WalkSpeedValue)
WalkSpeedInput.ClearTextOnFocus = false
WalkSpeedInput.Parent = WalkCard
Instance.new("UICorner", WalkSpeedInput).CornerRadius = UDim.new(0, 5)

local function RefreshWalkUI()
    WalkToggleBtn.Text = State.WalkHackEnabled and "SPEED: ACTIVE" or "SPEED: OFF"
    WalkToggleBtn.BackgroundColor3 = State.WalkHackEnabled and Color3.fromRGB(22, 110, 68) or ActivePalette.CardBg
    WalkToggleBtn.TextColor3 = State.WalkHackEnabled and Color3.fromRGB(235, 255, 242) or ActivePalette.TextPrimary
    WalkSpeedInput.Text = tostring(State.WalkSpeedValue)
end

TrackConn(WalkToggleBtn.MouseButton1Click:Connect(function()
    SetWalkHackEnabled(not State.WalkHackEnabled)
    RefreshWalkUI()
    StatusLabel.Text = State.WalkHackEnabled
        and string.format("WalkHack Unlimited AKTIF (Speed: %s | Anti-Rubberband).", tostring(State.WalkSpeedValue))
        or "WalkHack dimatikan (kecepatan normal dipulihkan)."
end))

TrackConn(WalkSpeedInput.FocusLost:Connect(function()
    local val = tonumber(WalkSpeedInput.Text)
    if val and val >= 0 then
        SetWalkSpeedValue(val)
    end
    RefreshWalkUI()
end))

local walkPresets = { 35, 100, 350, 1500 }
for i, wp in ipairs(walkPresets) do
    local b = Instance.new("TextButton")
    b.Size = UDim2.new(0.145, -3, 0, 26)
    b.Position = UDim2.new(0.37 + (i - 1) * 0.152, 0, 0, 36)
    b.BackgroundColor3 = ActivePalette.CardBg
    b.Font = Enum.Font.GothamBold
    b.TextSize = 9
    b.TextColor3 = ActivePalette.TextPrimary
    b.Text = tostring(wp)
    b.Parent = WalkCard
    Instance.new("UICorner", b).CornerRadius = UDim.new(0, 5)
    TrackConn(b.MouseButton1Click:Connect(function()
        SetWalkSpeedValue(wp)
        SetWalkHackEnabled(true)
        RefreshWalkUI()
    end))
end

-- CARD 3: TRUE NOCLIP
local NoclipCard = CreateLuxurySectionCard(MoveTabPage, 46)

local NoclipTitle = Instance.new("TextLabel")
NoclipTitle.Size = UDim2.new(0.62, 0, 1, 0)
NoclipTitle.Position = UDim2.new(0, 10, 0, 0)
NoclipTitle.BackgroundTransparency = 1
NoclipTitle.Font = Enum.Font.GothamBold
NoclipTitle.TextSize = 10
NoclipTitle.TextXAlignment = Enum.TextXAlignment.Left
NoclipTitle.TextColor3 = ActivePalette.TextPrimary
NoclipTitle.Text = "3. TRUE NOCLIP (TEMBUS SEMUA OBJEK)"
NoclipTitle.Parent = NoclipCard

local NoclipToggleBtn = Instance.new("TextButton")
NoclipToggleBtn.Size = UDim2.new(0.34, -10, 0, 28)
NoclipToggleBtn.Position = UDim2.new(0.66, 0, 0, 9)
NoclipToggleBtn.BackgroundColor3 = ActivePalette.CardBg
NoclipToggleBtn.Font = Enum.Font.GothamBold
NoclipToggleBtn.TextSize = 9
NoclipToggleBtn.TextColor3 = ActivePalette.TextPrimary
NoclipToggleBtn.Text = "NOCLIP: OFF"
NoclipToggleBtn.Parent = NoclipCard
Instance.new("UICorner", NoclipToggleBtn).CornerRadius = UDim.new(0, 5)

TrackConn(NoclipToggleBtn.MouseButton1Click:Connect(function()
    SetNoclipEnabled(not State.NoclipEnabled)
    NoclipToggleBtn.Text = State.NoclipEnabled and "NOCLIP: ACTIVE" or "NOCLIP: OFF"
    NoclipToggleBtn.BackgroundColor3 = State.NoclipEnabled and Color3.fromRGB(22, 110, 68) or ActivePalette.CardBg
    NoclipToggleBtn.TextColor3 = State.NoclipEnabled and Color3.fromRGB(235, 255, 242) or ActivePalette.TextPrimary
    StatusLabel.Text = State.NoclipEnabled
        and "True Noclip AKTIF — karakter & kendaraan tembus dinding/tanah tanpa hambatan."
        or "Noclip dimatikan (kolisi normal dipulihkan)."
end))

-- ============================================================================
-- TAB 3: FITUR 4 (CROSS-WORLD PLAYER TP + VIEW) & FITUR 5 (DEEP CORNER TP)
-- ============================================================================
local SubTpMode = "PLAYERS" -- "PLAYERS" | "CORNERS"

local TpSubBar = Instance.new("Frame")
TpSubBar.Size = UDim2.new(1, 0, 0, 26)
TpSubBar.Position = UDim2.new(0, 0, 0, 0)
TpSubBar.BackgroundTransparency = 1
TpSubBar.Parent = TeleportTabPage

local SubPlayersBtn = Instance.new("TextButton")
SubPlayersBtn.Size = UDim2.new(0.5, -3, 1, 0)
SubPlayersBtn.Position = UDim2.new(0, 0, 0, 0)
SubPlayersBtn.BackgroundColor3 = ActivePalette.Accent
SubPlayersBtn.Font = Enum.Font.GothamBold
SubPlayersBtn.TextSize = 9
SubPlayersBtn.TextColor3 = ActivePalette.AccentText
SubPlayersBtn.Text = "4. TP PEMAIN & LIVE VIEW"
SubPlayersBtn.Parent = TpSubBar
Instance.new("UICorner", SubPlayersBtn).CornerRadius = UDim.new(0, 6)

local SubCornersBtn = Instance.new("TextButton")
SubCornersBtn.Size = UDim2.new(0.5, -3, 1, 0)
SubCornersBtn.Position = UDim2.new(0.5, 3, 0, 0)
SubCornersBtn.BackgroundColor3 = ActivePalette.CardBg
SubCornersBtn.Font = Enum.Font.GothamBold
SubCornersBtn.TextSize = 9
SubCornersBtn.TextColor3 = ActivePalette.TextPrimary
SubCornersBtn.Text = "5. TP SETIAP SUDUT MAP"
SubCornersBtn.Parent = TpSubBar
Instance.new("UICorner", SubCornersBtn).CornerRadius = UDim.new(0, 6)

-- Sub-Panel 4: Player Teleport & View
local PlayersSubPanel = Instance.new("Frame")
PlayersSubPanel.Size = UDim2.new(1, 0, 1, -32)
PlayersSubPanel.Position = UDim2.new(0, 0, 0, 32)
PlayersSubPanel.BackgroundTransparency = 1
PlayersSubPanel.Visible = true
PlayersSubPanel.Parent = TeleportTabPage

local PlayerFilterBox = Instance.new("TextBox")
PlayerFilterBox.Size = UDim2.new(0.46, -3, 0, 26)
PlayerFilterBox.Position = UDim2.new(0, 0, 0, 0)
PlayerFilterBox.BackgroundColor3 = ActivePalette.SurfaceBg
PlayerFilterBox.PlaceholderText = "Cari pemain / dunia..."
PlayerFilterBox.Text = ""
PlayerFilterBox.Font = Enum.Font.Gotham
PlayerFilterBox.TextSize = 10
PlayerFilterBox.TextColor3 = ActivePalette.TextPrimary
PlayerFilterBox.PlaceholderColor3 = ActivePalette.TextMuted
PlayerFilterBox.ClearTextOnFocus = false
PlayerFilterBox.Parent = PlayersSubPanel
Instance.new("UICorner", PlayerFilterBox).CornerRadius = UDim.new(0, 6)

local RefreshPlayersBtn = Instance.new("TextButton")
RefreshPlayersBtn.Size = UDim2.new(0.24, -3, 0, 26)
RefreshPlayersBtn.Position = UDim2.new(0.46, 3, 0, 0)
RefreshPlayersBtn.BackgroundColor3 = ActivePalette.CardBg
RefreshPlayersBtn.Font = Enum.Font.GothamBold
RefreshPlayersBtn.TextSize = 9
RefreshPlayersBtn.TextColor3 = ActivePalette.TextPrimary
RefreshPlayersBtn.Text = "SCAN"
RefreshPlayersBtn.Parent = PlayersSubPanel
Instance.new("UICorner", RefreshPlayersBtn).CornerRadius = UDim.new(0, 6)

local StopViewBtn = Instance.new("TextButton")
StopViewBtn.Size = UDim2.new(0.30, -3, 0, 26)
StopViewBtn.Position = UDim2.new(0.70, 3, 0, 0)
StopViewBtn.BackgroundColor3 = Color3.fromRGB(54, 24, 28)
StopViewBtn.Font = Enum.Font.GothamBold
StopViewBtn.TextSize = 9
StopViewBtn.TextColor3 = Color3.fromRGB(255, 165, 175)
StopViewBtn.Text = "STOP VIEW"
StopViewBtn.Parent = PlayersSubPanel
Instance.new("UICorner", StopViewBtn).CornerRadius = UDim.new(0, 6)

local PlayerListScroll = Instance.new("ScrollingFrame")
PlayerListScroll.Size = UDim2.new(1, 0, 1, -32)
PlayerListScroll.Position = UDim2.new(0, 0, 0, 32)
PlayerListScroll.BackgroundColor3 = ActivePalette.SurfaceBg
PlayerListScroll.BorderSizePixel = 0
PlayerListScroll.ScrollBarThickness = 4
PlayerListScroll.ScrollBarImageColor3 = ActivePalette.AccentSoft
PlayerListScroll.AutomaticCanvasSize = Enum.AutomaticSize.Y
PlayerListScroll.CanvasSize = UDim2.new(0, 0, 0, 0)
PlayerListScroll.Parent = PlayersSubPanel
Instance.new("UICorner", PlayerListScroll).CornerRadius = UDim.new(0, 7)

local PlayerListLayout = Instance.new("UIListLayout", PlayerListScroll)
PlayerListLayout.Padding = UDim.new(0, 4)

local function RebuildPlayerListUI()
    for _, ch in ipairs(PlayerListScroll:GetChildren()) do
        if ch:IsA("Frame") then ch:Destroy() end
    end
    local q = (PlayerFilterBox.Text or ""):lower()
    local plist = GetAllPlayersInfo()
    for _, info in ipairs(plist) do
        local matchStr = (info.DisplayName .. " " .. info.Name .. " " .. info.World):lower()
        if q == "" or matchStr:find(q, 1, true) then
            local row = Instance.new("Frame")
            row.Size = UDim2.new(1, -4, 0, 34)
            row.BackgroundColor3 = ActivePalette.CardBg
            row.Parent = PlayerListScroll
            Instance.new("UICorner", row).CornerRadius = UDim.new(0, 5)

            local lbl = Instance.new("TextLabel")
            lbl.Size = UDim2.new(1, -116, 1, 0)
            lbl.Position = UDim2.new(0, 8, 0, 0)
            lbl.BackgroundTransparency = 1
            lbl.Font = Enum.Font.GothamMedium
            lbl.TextSize = 9
            lbl.TextXAlignment = Enum.TextXAlignment.Left
            lbl.TextTruncate = Enum.TextTruncate.AtEnd
            lbl.TextColor3 = ActivePalette.TextPrimary
            lbl.Text = string.format("%s (@%s)\n[%s | %s]", info.DisplayName, info.Name, info.World, info.DistanceText)
            lbl.Parent = row

            local tpBtn = Instance.new("TextButton")
            tpBtn.Size = UDim2.new(0, 48, 0, 24)
            tpBtn.Position = UDim2.new(1, -104, 0, 5)
            tpBtn.BackgroundColor3 = ActivePalette.Accent
            tpBtn.Font = Enum.Font.GothamBold
            tpBtn.TextSize = 9
            tpBtn.TextColor3 = ActivePalette.AccentText
            tpBtn.Text = "TP"
            tpBtn.Parent = row
            Instance.new("UICorner", tpBtn).CornerRadius = UDim.new(0, 4)

            local viewBtn = Instance.new("TextButton")
            viewBtn.Size = UDim2.new(0, 48, 0, 24)
            viewBtn.Position = UDim2.new(1, -52, 0, 5)
            viewBtn.BackgroundColor3 = (State.ViewingPlayer == info.Player) and Color3.fromRGB(22, 110, 68) or ActivePalette.SurfaceBg
            viewBtn.Font = Enum.Font.GothamBold
            viewBtn.TextSize = 9
            viewBtn.TextColor3 = ActivePalette.TextPrimary
            viewBtn.Text = (State.ViewingPlayer == info.Player) and "VIEWING" or "VIEW"
            viewBtn.Parent = row
            Instance.new("UICorner", viewBtn).CornerRadius = UDim.new(0, 4)

            TrackConn(tpBtn.MouseButton1Click:Connect(function()
                local ok, msg = TeleportToPlayer(info.Player)
                StatusLabel.Text = msg
            end))

            TrackConn(viewBtn.MouseButton1Click:Connect(function()
                if State.ViewingPlayer == info.Player then
                    StopViewPlayer()
                    StatusLabel.Text = "Camera View dikembalikan ke karakter sendiri."
                else
                    local ok, msg = ViewPlayer(info.Player)
                    StatusLabel.Text = msg
                end
                RebuildPlayerListUI()
            end))
        end
    end
end

TrackConn(RefreshPlayersBtn.MouseButton1Click:Connect(RebuildPlayerListUI))
TrackConn(PlayerFilterBox:GetPropertyChangedSignal("Text"):Connect(RebuildPlayerListUI))
TrackConn(StopViewBtn.MouseButton1Click:Connect(function()
    StopViewPlayer()
    StatusLabel.Text = "Camera View dihentikan — kembali ke karakter lokal."
    RebuildPlayerListUI()
end))

-- Sub-Panel 5: Deep Corner-by-Corner Map Teleport & Sweep
local CornersSubPanel = Instance.new("Frame")
CornersSubPanel.Size = UDim2.new(1, 0, 1, -32)
CornersSubPanel.Position = UDim2.new(0, 0, 0, 32)
CornersSubPanel.BackgroundTransparency = 1
CornersSubPanel.Visible = false
CornersSubPanel.Parent = TeleportTabPage

local ScanCornersBtn = Instance.new("TextButton")
ScanCornersBtn.Size = UDim2.new(0.48, -3, 0, 26)
ScanCornersBtn.Position = UDim2.new(0, 0, 0, 0)
ScanCornersBtn.BackgroundColor3 = ActivePalette.CardBg
ScanCornersBtn.Font = Enum.Font.GothamBold
ScanCornersBtn.TextSize = 9
ScanCornersBtn.TextColor3 = ActivePalette.TextPrimary
ScanCornersBtn.Text = "SCAN SEMUA SUDUT MAP"
ScanCornersBtn.Parent = CornersSubPanel
Instance.new("UICorner", ScanCornersBtn).CornerRadius = UDim.new(0, 6)

local SweepCopyBtn = Instance.new("TextButton")
SweepCopyBtn.Size = UDim2.new(0.52, -3, 0, 26)
SweepCopyBtn.Position = UDim2.new(0.48, 3, 0, 0)
SweepCopyBtn.BackgroundColor3 = ActivePalette.Accent
SweepCopyBtn.Font = Enum.Font.GothamBold
SweepCopyBtn.TextSize = 9
SweepCopyBtn.TextColor3 = ActivePalette.AccentText
SweepCopyBtn.Text = "SWEEP SUDUT + COPY MAP"
SweepCopyBtn.Parent = CornersSubPanel
Instance.new("UICorner", SweepCopyBtn).CornerRadius = UDim.new(0, 6)

local CornerFilterBox = Instance.new("TextBox")
CornerFilterBox.Size = UDim2.new(1, 0, 0, 24)
CornerFilterBox.Position = UDim2.new(0, 0, 0, 30)
CornerFilterBox.BackgroundColor3 = ActivePalette.SurfaceBg
CornerFilterBox.PlaceholderText = "Filter sudut / zona / sub-world / remote spot..."
CornerFilterBox.Text = ""
CornerFilterBox.Font = Enum.Font.Gotham
CornerFilterBox.TextSize = 10
CornerFilterBox.TextColor3 = ActivePalette.TextPrimary
CornerFilterBox.PlaceholderColor3 = ActivePalette.TextMuted
CornerFilterBox.ClearTextOnFocus = false
CornerFilterBox.Parent = CornersSubPanel
Instance.new("UICorner", CornerFilterBox).CornerRadius = UDim.new(0, 5)

local CornerListScroll = Instance.new("ScrollingFrame")
CornerListScroll.Size = UDim2.new(1, 0, 1, -60)
CornerListScroll.Position = UDim2.new(0, 0, 0, 58)
CornerListScroll.BackgroundColor3 = ActivePalette.SurfaceBg
CornerListScroll.BorderSizePixel = 0
CornerListScroll.ScrollBarThickness = 4
CornerListScroll.ScrollBarImageColor3 = ActivePalette.AccentSoft
CornerListScroll.AutomaticCanvasSize = Enum.AutomaticSize.Y
CornerListScroll.CanvasSize = UDim2.new(0, 0, 0, 0)
CornerListScroll.Parent = CornersSubPanel
Instance.new("UICorner", CornerListScroll).CornerRadius = UDim.new(0, 7)

local CornerListLayout = Instance.new("UIListLayout", CornerListScroll)
CornerListLayout.Padding = UDim.new(0, 4)

local function RebuildCornerListUI()
    for _, ch in ipairs(CornerListScroll:GetChildren()) do
        if ch:IsA("Frame") then ch:Destroy() end
    end
    local q = (CornerFilterBox.Text or ""):lower()
    local _, _, _, myHrp = GetLocalCharParts()
    local myPos = myHrp and myHrp.Position or nil

    for _, c in ipairs(State.MapCorners) do
        local matchStr = (c.Category .. " " .. c.Title .. " " .. c.Path):lower()
        if q == "" or matchStr:find(q, 1, true) then
            local distStr = myPos and FormatDistanceMeters((c.Position - myPos).Magnitude) or "?"
            local row = Instance.new("Frame")
            row.Size = UDim2.new(1, -4, 0, 34)
            row.BackgroundColor3 = ActivePalette.CardBg
            row.Parent = CornerListScroll
            Instance.new("UICorner", row).CornerRadius = UDim.new(0, 5)

            local lbl = Instance.new("TextLabel")
            lbl.Size = UDim2.new(1, -64, 1, 0)
            lbl.Position = UDim2.new(0, 8, 0, 0)
            lbl.BackgroundTransparency = 1
            lbl.Font = Enum.Font.GothamMedium
            lbl.TextSize = 9
            lbl.TextXAlignment = Enum.TextXAlignment.Left
            lbl.TextTruncate = Enum.TextTruncate.AtEnd
            lbl.TextColor3 = ActivePalette.TextPrimary
            lbl.Text = string.format("#%d [%s] %s\nXYZ: %.0f, %.0f, %.0f (%s)", c.Index, c.Category, c.Title, c.Position.X, c.Position.Y, c.Position.Z, distStr)
            lbl.Parent = row

            local tpBtn = Instance.new("TextButton")
            tpBtn.Size = UDim2.new(0, 50, 0, 24)
            tpBtn.Position = UDim2.new(1, -56, 0, 5)
            tpBtn.BackgroundColor3 = ActivePalette.Accent
            tpBtn.Font = Enum.Font.GothamBold
            tpBtn.TextSize = 9
            tpBtn.TextColor3 = ActivePalette.AccentText
            tpBtn.Text = "TP"
            tpBtn.Parent = row
            Instance.new("UICorner", tpBtn).CornerRadius = UDim.new(0, 4)

            TrackConn(tpBtn.MouseButton1Click:Connect(function()
                local ok, msg = TeleportToCornerEntry(c)
                StatusLabel.Text = msg
            end))
        end
    end
end

TrackConn(ScanCornersBtn.MouseButton1Click:Connect(function()
    local list = ScanMapCornersDetailed()
    StatusLabel.Text = string.format("Berhasil memindai %d sudut, sub-world, spawn & titik interaksi map!", #list)
    RebuildCornerListUI()
end))

TrackConn(CornerFilterBox:GetPropertyChangedSignal("Text"):Connect(RebuildCornerListUI))

TrackConn(SweepCopyBtn.MouseButton1Click:Connect(function()
    if State.IsSweepingCorners then
        State.IsSweepingCorners = false
        SweepCopyBtn.Text = "SWEEP SUDUT + COPY MAP"
        StatusLabel.Text = "Sweep sudut map dihentikan."
        return
    end
    local list = (#State.MapCorners > 0) and State.MapCorners or ScanMapCornersDetailed()
    RebuildCornerListUI()
    SweepCopyBtn.Text = "STOP SWEEP (" .. tostring(#list) .. ")"
    SweepAllMapCornersAsync(0.40, function(msg)
        StatusLabel.Text = msg
        if not State.IsSweepingCorners and SweepCopyBtn and SweepCopyBtn.Parent then
            SweepCopyBtn.Text = "SWEEP SUDUT + COPY MAP"
        end
    end, true)
end))

local function RefreshTpSubTabs()
    local isPlayers = (SubTpMode == "PLAYERS")
    PlayersSubPanel.Visible = isPlayers
    CornersSubPanel.Visible = not isPlayers
    SubPlayersBtn.BackgroundColor3 = isPlayers and ActivePalette.Accent or ActivePalette.CardBg
    SubPlayersBtn.TextColor3 = isPlayers and ActivePalette.AccentText or ActivePalette.TextPrimary
    SubCornersBtn.BackgroundColor3 = (not isPlayers) and ActivePalette.Accent or ActivePalette.CardBg
    SubCornersBtn.TextColor3 = (not isPlayers) and ActivePalette.AccentText or ActivePalette.TextPrimary
    if isPlayers then
        RebuildPlayerListUI()
    else
        if #State.MapCorners == 0 then ScanMapCornersDetailed() end
        RebuildCornerListUI()
    end
end

TrackConn(SubPlayersBtn.MouseButton1Click:Connect(function()
    SubTpMode = "PLAYERS"
    RefreshTpSubTabs()
end))
TrackConn(SubCornersBtn.MouseButton1Click:Connect(function()
    SubTpMode = "CORNERS"
    RefreshTpSubTabs()
end))

-- ============================================================================
-- TAB 4: FITUR 6 (UNLIMITED ESP RADAR: RED CHAR + FONT-ONLY RG NAME + YELLOW DIST)
-- ============================================================================
local EspMasterCard = CreateLuxurySectionCard(EspTabPage, 74)

local EspTitle = Instance.new("TextLabel")
EspTitle.Size = UDim2.new(0.62, 0, 0, 24)
EspTitle.Position = UDim2.new(0, 10, 0, 6)
EspTitle.BackgroundTransparency = 1
EspTitle.Font = Enum.Font.GothamBold
EspTitle.TextSize = 10
EspTitle.TextXAlignment = Enum.TextXAlignment.Left
EspTitle.TextColor3 = ActivePalette.TextPrimary
EspTitle.Text = "6. ESP PEMAIN UNLIMITED (INTI BUMI / ALL WORLD)"
EspTitle.Parent = EspMasterCard

local EspMasterBtn = Instance.new("TextButton")
EspMasterBtn.Size = UDim2.new(0.34, -10, 0, 26)
EspMasterBtn.Position = UDim2.new(0.66, 0, 0, 6)
EspMasterBtn.BackgroundColor3 = ActivePalette.CardBg
EspMasterBtn.Font = Enum.Font.GothamBold
EspMasterBtn.TextSize = 9
EspMasterBtn.TextColor3 = ActivePalette.TextPrimary
EspMasterBtn.Text = "ESP: OFF"
EspMasterBtn.Parent = EspMasterCard
Instance.new("UICorner", EspMasterBtn).CornerRadius = UDim.new(0, 5)

local EspSubInfo = Instance.new("TextLabel")
EspSubInfo.Size = UDim2.new(1, -20, 0, 34)
EspSubInfo.Position = UDim2.new(0, 10, 0, 35)
EspSubInfo.BackgroundTransparency = 1
EspSubInfo.Font = Enum.Font.Gotham
EspSubInfo.TextSize = 9
EspSubInfo.TextWrapped = true
EspSubInfo.TextXAlignment = Enum.TextXAlignment.Left
EspSubInfo.TextColor3 = ActivePalette.TextSecondary
EspSubInfo.Text = "Efek Karakter: MERAH | Nama: MERAH (Latar Font-Only RG, Tanpa Kotak) | Jarak: KUNING | Skala Tetap Anti-Penuh Layar."
EspSubInfo.Parent = EspMasterCard

local EspOptionsCard = CreateLuxurySectionCard(EspTabPage, 114)

local function MakeEspSubToggle(yPos, labelText, initialState, onToggle)
    local btn = Instance.new("TextButton")
    btn.Size = UDim2.new(1, -20, 0, 28)
    btn.Position = UDim2.new(0, 10, 0, yPos)
    btn.BackgroundColor3 = initialState and Color3.fromRGB(24, 52, 38) or ActivePalette.CardBg
    btn.Font = Enum.Font.GothamBold
    btn.TextSize = 9
    btn.TextColor3 = ActivePalette.TextPrimary
    btn.Text = labelText .. (initialState and " : ON" or " : OFF")
    btn.Parent = EspOptionsCard
    Instance.new("UICorner", btn).CornerRadius = UDim.new(0, 5)
    TrackConn(btn.MouseButton1Click:Connect(function()
        local newState = onToggle()
        btn.BackgroundColor3 = newState and Color3.fromRGB(24, 52, 38) or ActivePalette.CardBg
        btn.Text = labelText .. (newState and " : ON" or " : OFF")
    end))
    return btn
end

MakeEspSubToggle(8, "EFEK BADAN / KARAKTER PEMAIN (MERAH)", State.ESPCharEffect, function()
    State.ESPCharEffect = not State.ESPCharEffect
    return State.ESPCharEffect
end)

MakeEspSubToggle(42, "ESP NAMA MERAH + LATAR FONT RG (TANPA BANNER)", State.ESPNameEnabled, function()
    State.ESPNameEnabled = not State.ESPNameEnabled
    return State.ESPNameEnabled
end)

MakeEspSubToggle(76, "ESP JARAK KUNING (UNLIMITED JARAK / INTI BUMI)", State.ESPDistEnabled, function()
    State.ESPDistEnabled = not State.ESPDistEnabled
    return State.ESPDistEnabled
end)

TrackConn(EspMasterBtn.MouseButton1Click:Connect(function()
    SetESPEnabled(not State.ESPEnabled)
    EspMasterBtn.Text = State.ESPEnabled and "ESP: ACTIVE" or "ESP: OFF"
    EspMasterBtn.BackgroundColor3 = State.ESPEnabled and Color3.fromRGB(145, 28, 34) or ActivePalette.CardBg
    EspMasterBtn.TextColor3 = State.ESPEnabled and Color3.fromRGB(255, 240, 240) or ActivePalette.TextPrimary
    StatusLabel.Text = State.ESPEnabled
        and "Unlimited Player ESP AKTIF (Karakter Merah, Nama Merah RG Font-Only, Jarak Kuning)."
        or "Player ESP dimatikan."
end))

-- Tombol Copy API Lengkap untuk Seluruh 6 Fitur
local Copy6ApiBtn = Instance.new("TextButton")
Copy6ApiBtn.Size = UDim2.new(1, -4, 0, 30)
Copy6ApiBtn.BackgroundColor3 = ActivePalette.CardBg
Copy6ApiBtn.Font = Enum.Font.GothamBold
Copy6ApiBtn.TextSize = 9
Copy6ApiBtn.TextColor3 = ActivePalette.Accent
Copy6ApiBtn.Text = "COPY GLOBAL LUA API (6 FITUR TAMBAHAN)"
Copy6ApiBtn.Parent = EspTabPage
Instance.new("UICorner", Copy6ApiBtn).CornerRadius = UDim.new(0, 6)

TrackConn(Copy6ApiBtn.MouseButton1Click:Connect(function()
    local apiDoc = table.concat({
        "-- BimSakSin Hub v5 - Global Lua API (6 Fitur Tambahan)",
        "local API = getgenv().BimSakSinAPI",
        "-- 1. Fly Admin Analog (Camera-Relative, Unlimited Speed):",
        "API.Fly.SetEnabled(true) -- atau getgenv().BimSakSinFly(true, 150)",
        "API.Fly.SetSpeed(500) -- tanpa batas limit",
        "-- 2. WalkHack / Speed (Unlimited Distance & Speed):",
        "API.WalkHack.SetEnabled(true) -- atau getgenv().BimSakSinSpeed(250)",
        "API.WalkHack.SetSpeed(1000)",
        "-- 3. True Noclip (Tembus Semua Objek):",
        "API.Noclip.SetEnabled(true) -- atau getgenv().BimSakSinNoclip(true)",
        "-- 4. Cross-World Player Teleport & Live Camera View:",
        "API.PlayerTP.TeleportTo('NamaPemain') -- atau getgenv().BimSakSinTeleportPlayer('NamaPemain')",
        "API.PlayerTP.View('NamaPemain') -- atau getgenv().BimSakSinViewPlayer('NamaPemain')",
        "API.PlayerTP.StopView()",
        "-- 5. Deep Corner-by-Corner Map Scanner & Teleport:",
        "local corners = API.MapCorners.Scan() -- atau getgenv().BimSakSinScanMapCorners()",
        "API.MapCorners.TeleportToIndex(1) -- atau getgenv().BimSakSinTeleportCorner('CORNER-NW')",
        "API.MapCorners.SweepAllCorners(0.4, nil, true) -- baca semua sudut + auto copy map",
        "-- 6. Unlimited Distance Player ESP (Red Aura, Red Name RG Font-Only, Yellow Distance):",
        "API.ESP.SetEnabled(true) -- atau getgenv().BimSakSinESP(true)",
    }, "\n")
    if Cap.setclipboard then
        pcall(Cap.setclipboard, apiDoc)
        Copy6ApiBtn.Text = "API COPIED TO CLIPBOARD!"
        task.delay(1.0, function()
            if Copy6ApiBtn and Copy6ApiBtn.Parent then
                Copy6ApiBtn.Text = "COPY GLOBAL LUA API (6 FITUR TAMBAHAN)"
            end
        end)
    end
end))

-- ============================================================================
-- CORNER DRAG-RESIZE HANDLE (ANDROID / IOS TOUCH + PC MOUSE)
-- ============================================================================
local ResizeHandle = Instance.new("TextButton")
ResizeHandle.Name = "CornerResizeHandle"
ResizeHandle.AnchorPoint = Vector2.new(1, 1)
ResizeHandle.Position = UDim2.new(1, -2, 1, -2)
ResizeHandle.Size = UDim2.fromOffset(20, 20)
ResizeHandle.BackgroundTransparency = 1
ResizeHandle.Text = "◢"
ResizeHandle.Font = Enum.Font.GothamBold
ResizeHandle.TextSize = 12
ResizeHandle.TextColor3 = ActivePalette.AccentSoft
ResizeHandle.TextTransparency = 0.25
ResizeHandle.AutoButtonColor = false
ResizeHandle.ZIndex = 20
ResizeHandle.Parent = MainFrame

do
    local resizing = false
    local resizeStart = Vector2.zero
    local initialSize = Vector2.zero

    TrackConn(ResizeHandle.InputBegan:Connect(function(input)
        if State.Minimized then return end
        if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
            resizing = true
            resizeStart = Vector2.new(input.Position.X, input.Position.Y)
            initialSize = Vector2.new(MainFrame.Size.X.Offset, MainFrame.Size.Y.Offset)
            ResizeHandle.TextTransparency = 0
        end
    end))

    TrackConn(UserInputService.InputChanged:Connect(function(input)
        if not resizing then return end
        if input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch then
            local scaleFactor = math.max(0.5, MainUIScale.Scale)
            local delta = (Vector2.new(input.Position.X, input.Position.Y) - resizeStart) / scaleFactor
            local newW = math.clamp(math.floor(initialSize.X + delta.X), 380, 860)
            local newH = math.clamp(math.floor(initialSize.Y + delta.Y), 340, 720)
            MainFrame.Size = UDim2.new(0, newW, 0, newH)
            State.CustomWidth = newW
            State.CustomHeight = newH
        end
    end))

    TrackConn(UserInputService.InputEnded:Connect(function(input)
        if resizing and (input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch) then
            resizing = false
            ResizeHandle.TextTransparency = 0.25
            SaveUIAppearance()
        end
    end))
end

-- ============================================================================
-- LIVE THEME SWITCHER ENGINE (REAL-TIME LUXURY TRANSITION)
-- ============================================================================
local function ApplyLuxuryTheme(themeName)
    local pal = UIThemes[themeName]
    if not pal then return end
    State.CurrentTheme = themeName
    ActivePalette = pal

    local tw = TweenInfo.new(0.22, Enum.EasingStyle.Quad, Enum.EasingDirection.Out)
    TweenService:Create(MainFrame, tw, {
        BackgroundColor3 = pal.MainBg,
        BackgroundTransparency = pal.MainTrans,
    }):Play()

    Grad.Color = ColorSequence.new({
        ColorSequenceKeypoint.new(0, pal.BorderStart),
        ColorSequenceKeypoint.new(0.5, pal.BorderMid),
        ColorSequenceKeypoint.new(1, pal.BorderEnd),
    })

    TopGloss.BackgroundColor3 = pal.Accent
    HeaderDot.BackgroundColor3 = pal.Accent
    Title.TextColor3 = pal.TextPrimary
    HeaderDivider.BackgroundColor3 = pal.Accent

    MinBtn.BackgroundColor3 = pal.CardBg
    MinBtn.TextColor3 = pal.TextPrimary
    MinBtnStroke.Color = pal.InnerStroke

    StatusLabel.BackgroundColor3 = pal.SurfaceBg
    StatusLabel.TextColor3 = pal.TextSecondary
    StatusStroke.Color = pal.InnerStroke

    ScopeBtn.BackgroundColor3 = pal.CardBg
    ScopeBtn.TextColor3 = pal.TextPrimary
    ScopeStroke.Color = pal.InnerStroke

    SearchBox.BackgroundColor3 = pal.SurfaceBg
    SearchBox.TextColor3 = pal.TextPrimary
    SearchBox.PlaceholderColor3 = pal.TextMuted
    SearchStroke.Color = pal.InnerStroke

    ThemeBtn.BackgroundColor3 = pal.CardBg
    ThemeBtn.TextColor3 = pal.Accent
    ThemeBtn.Text = "TEMA: " .. themeName:upper() .. " ▾"
    ThemeBtnStroke.Color = pal.Accent

    ScaleGroup.BackgroundColor3 = pal.SurfaceBg
    ScaleGroupStroke.Color = pal.InnerStroke
    ScalePctLabel.TextColor3 = pal.Accent
    for _, sBtn in ipairs(ScalePresetButtons) do
        sBtn.BackgroundColor3 = pal.CardBg
        sBtn.TextColor3 = pal.TextPrimary
    end

    RemoteScroll.BackgroundColor3 = pal.SurfaceBg
    RemoteScroll.ScrollBarImageColor3 = pal.AccentSoft
    RemoteScrollStroke.Color = pal.InnerStroke

    CopyApiBtn.BackgroundColor3 = pal.CardBg
    CopyApiBtn.TextColor3 = pal.TextPrimary
    CopyApiStroke.Color = pal.InnerStroke

    TweenService:Create(ReExportBtn, tw, {
        BackgroundColor3 = pal.Accent,
        TextColor3 = pal.AccentText,
    }):Play()

    TweenService:Create(ProDetailBtn, tw, {
        BackgroundColor3 = pal.ProBtnBg,
        TextColor3 = pal.TextPrimary,
    }):Play()
    ProStroke.Color = pal.ProBtnStroke
    ResizeHandle.TextColor3 = pal.AccentSoft
    MoveTabPage.ScrollBarImageColor3 = pal.AccentSoft
    EspTabPage.ScrollBarImageColor3 = pal.AccentSoft
    PlayerListScroll.BackgroundColor3 = pal.SurfaceBg
    CornerListScroll.BackgroundColor3 = pal.SurfaceBg
    RefreshTabStyles()

    SaveUIAppearance()
end

TrackConn(ThemeBtn.MouseButton1Click:Connect(function()
    local idx = table.find(UIThemeOrder, State.CurrentTheme) or 1
    local nextIdx = (idx % #UIThemeOrder) + 1
    ApplyLuxuryTheme(UIThemeOrder[nextIdx])
end))

ApplyLuxuryTheme(State.CurrentTheme)

TriggerExport = function(optionalScope)
    if State.IsExporting then return end
    if type(optionalScope) == "string" and #optionalScope > 0 then
        Config.CopyScope = optionalScope
    end
    ReExportBtn.Active = false
    ProDetailBtn.Active = false
    ReExportBtn.Text = "MENYALIN MAP & SCRIPT..."
    task.spawn(function()
        local ok, res = pcall(function()
            return ExportFullMapToRBXLX(function(msg)
                StatusLabel.Text = msg
            end)
        end)
        if ok and res then
            StatusLabel.Text = string.format(
                "SELESAI (%.1fs) [%s]\nFolder: workspace/BimSakSin_RBXLX_%s/\n3D Objek: %d | Total Script: %d (%d Decompiled, %d Part Auto) | Remote: %d",
                res.Duration, res.MapTitle, tostring(game.PlaceId),
                res.Instances, res.TotalScripts, res.Decompiled, res.Synthesized, res.Remotes
            )
        else
            StatusLabel.Text = "Error saat menyalin map: " .. tostring(res)
        end
        ReExportBtn.Text = "COPY FULL MAP + SCRIPTS"
        ReExportBtn.Active = true
        ProDetailBtn.Active = true
    end)
end

TriggerProDetailExport = function()
    if State.IsExporting then return end
    ReExportBtn.Active = false
    ProDetailBtn.Active = false
    ProDetailBtn.Text = "PRO DETAIL ANTI-FREEZE BERJALAN..."
    task.spawn(function()
        local ok, res = pcall(function()
            return ExportProDetailAntiFreezeToRBXLX(function(msg)
                StatusLabel.Text = msg
            end)
        end)
        if ok and res then
            StatusLabel.Text = string.format(
                "PRO DETAIL SELESAI (%.1fs | %.2f MB) [%s]\nFile: workspace/BimSakSin_RBXLX_%s/BimSakSin_ProDetail_%s.rbxlx\n3D Objek: %d | Script: %d (%d Decomp, %d Auto) | Remote: %d",
                res.Duration, res.TotalMB, res.MapTitle, tostring(game.PlaceId), tostring(game.PlaceId),
                res.Instances, res.TotalScripts, res.Decompiled, res.Synthesized, res.Remotes
            )
        else
            StatusLabel.Text = "Error Pro Detail Anti-Freeze: " .. tostring(res)
        end
        ProDetailBtn.Text = "REMOTE COPY ANTI-FREEZE PRO DETAIL (.RBXLX)"
        ReExportBtn.Active = true
        ProDetailBtn.Active = true
    end)
end

-- Expose global triggers so any remote/script can initiate copy anytime
State.CopyNow = TriggerExport
Env.BimSakSinCopyMap = TriggerExport
State.CopyProDetail = TriggerProDetailExport
Env.BimSakSinCopyProDetail = TriggerProDetailExport

TrackConn(ReExportBtn.MouseButton1Click:Connect(function()
    TriggerExport()
end))

TrackConn(ProDetailBtn.MouseButton1Click:Connect(function()
    TriggerProDetailExport()
end))

-- Minimize cleanly to luxury title bar (tetap mempertahankan ukuran custom saat restore)
TrackConn(MinBtn.MouseButton1Click:Connect(function()
    State.Minimized = not State.Minimized
    MinBtn.Text = State.Minimized and "+" or "—"
    Body.Visible = not State.Minimized
    ResizeHandle.Visible = not State.Minimized
    HeaderDivider.Visible = not State.Minimized
    TweenService:Create(MainFrame, TweenInfo.new(0.2, Enum.EasingStyle.Quint, Enum.EasingDirection.Out), {
        Size = State.Minimized and UDim2.new(0, 310, 0, 38) or UDim2.new(0, State.CustomWidth, 0, State.CustomHeight)
    }):Play()
end))

State.Cleanup = function()
    State.Alive = false
    pcall(function() SetFlyEnabled(false) end)
    pcall(function() SetWalkHackEnabled(false) end)
    pcall(function() SetNoclipEnabled(false) end)
    pcall(function() StopViewPlayer() end)
    pcall(function() SetESPEnabled(false) end)
    for _, c in ipairs(State.Connections) do
        pcall(function() c:Disconnect() end)
    end
    table.clear(State.Connections)
    if ScreenGui and ScreenGui.Parent then
        ScreenGui:Destroy()
    end
    if State.BootToastGui and State.BootToastGui.Parent then
        State.BootToastGui:Destroy()
    end
end

TrackConn(CloseBtn.MouseButton1Click:Connect(function()
    State.Cleanup()
end))

-- 11. UNIVERSAL AUTO-START ENGINE (OTOMATIS JALAN DI SEMUA MAP ROBLOX)
-- ============================================================================
InstallRemoteHook()

if Config.AutoRunOnJoin then
    task.spawn(function()
        NeutralizeTelemetryListeners()
        if not game:IsLoaded() then
            StatusLabel.Text = "[Anti-Protect Active] Menunggu game:IsLoaded() selesai..."
            game.Loaded:Wait()
        end
        NeutralizeTelemetryListeners()
        local lp = Players.LocalPlayer or Players.PlayerAdded:Wait()
        InstallAntiKickFunctionHook()
        if not lp.Character then
            StatusLabel.Text = "[Anti-Protect Active] Menunggu karakter & aset map selesai dimuat..."
            lp.CharacterAdded:Wait()
        end
        task.wait(Config.ReplicationWaitSeconds)
        NeutralizeTelemetryListeners()
        if State.Alive and not State.AutoRunDone then
            if Config.AutoRunUseProDetail then
                TriggerProDetailExport()
            else
                TriggerExport()
            end
        end
    end)
end
