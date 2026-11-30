--[[
    ============================================================================
    BimSakSin Hub - Universal Full-Map (.RBXLX) & Deep Script/Remote Copier v4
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
      4. Menghasilkan 4 file lengkap di workspace/BimSakSin_RBXLX_<PlaceId>/:
         - BimSakSin_FullMap_<PlaceId>.rbxlx      (File Map Studio Lengkap)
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
    AutoStreamFullMap = true,          -- Paksa muat seluruh area jauh (StreamingEnabled sweep)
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
    LastSavedRBXLX = "",
    LastSavedAllScripts = "",
    LastSavedGuide = "",
    LastSavedReplay = "",
    LastSummaryText = "",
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
}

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

    local midY = math.clamp((minY + maxY) * 0.5, -200, 600)
    local spanX = math.max(200, maxX - minX)
    local spanZ = math.max(200, maxZ - minZ)
    local stepsX = math.clamp(math.ceil(spanX / 350), 2, 6)
    local stepsZ = math.clamp(math.ceil(spanZ / 350), 2, 6)

    local points = {}
    for ix = 0, stepsX do
        for iz = 0, stepsZ do
            local px = minX + (spanX * (ix / stepsX))
            local pz = minZ + (spanZ * (iz / stepsZ))
            table.insert(points, Vector3.new(px, midY, pz))
        end
    end

    for idx, pt in ipairs(points) do
        if not State.Alive then break end
        if progressCb then
            progressCb(string.format("Streaming Seluruh Map... Titik %d/%d (%.0f, %.0f, %.0f)", idx, #points, pt.X, pt.Y, pt.Z))
        end
        pcall(function()
            lp:RequestStreamAroundAsync(pt, 1.5)
        end)
        task.wait(0.06)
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

    if State.HookInstalled then return true end
    if not Cap.getnamecallmethod then return false end

    local methodMap = {
        FireServer = { RemoteEvent = true, UnreliableRemoteEvent = true },
        InvokeServer = { RemoteFunction = true },
        Fire = { BindableEvent = true },
        Invoke = { BindableFunction = true },
    }

    local hookFn = Cap.newcclosure(function(self, ...)
        local method = Cap.getnamecallmethod()
        local allowedClasses = methodMap[method]
        if allowedClasses and not Cap.checkcaller() and typeof(self) == "Instance" and allowedClasses[self.ClassName] then
            local argsPacked = table.pack(...)
            local caller = Cap.getcallingscript and Cap.getcallingscript() or nil
            if method == "InvokeServer" or method == "Invoke" then
                local rets = table.pack(State.OldNamecall(self, ...))
                pcall(RecordRemoteTraffic, self, method, "Outgoing", argsPacked, rets, caller)
                return table.unpack(rets, 1, rets.n)
            else
                pcall(RecordRemoteTraffic, self, method, "Outgoing", argsPacked, nil, caller)
            end
        end
        return State.OldNamecall(self, ...)
    end)

    if Cap.hookmetamethod then
        State.OldNamecall = Cap.hookmetamethod(game, "__namecall", hookFn)
        State.HookInstalled = true
        return true
    elseif Cap.getrawmetatable and Cap.setreadonly then
        local mt = Cap.getrawmetatable(game)
        State.OldNamecall = mt.__namecall
        Cap.setreadonly(mt, false)
        mt.__namecall = hookFn
        Cap.setreadonly(mt, true)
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

local function BuildCompleteRemoteAPIRegistry(allowedServices, decompiledClientEntries)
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

    for _, item in ipairs(decompiledClientEntries) do
        local src = item.RawSource
        local scrPath = item.Path
        if src and #src > 0 then
            for _, rEntry in ipairs(orderedList) do
                local rName = rEntry.Name
                if #rName >= 2 and src:find(rName, 1, true) then
                    local escName = rName:gsub("([%^%$%(%)%%%.%[%]%*%+%-%?])", "%%%1")
                    for line in src:gmatch("[^\r\n]+") do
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

    local lp = Players.LocalPlayer
    local hrp = lp and lp.Character and lp.Character:FindFirstChild("HumanoidRootPart")
    local center = hrp and hrp.Position or Vector3.new(0, 10, 0)

    local snapX = math.floor(center.X / 4) * 4
    local snapY = math.floor(center.Y / 4) * 4
    local snapZ = math.floor(center.Z / 4) * 4

    local region = Region3.new(
        Vector3.new(snapX - 160, snapY - 40, snapZ - 160),
        Vector3.new(snapX + 160, snapY + 60, snapZ + 160)
    ):ExpandToGrid(4)

    local ok, materials, occupancies = pcall(function()
        return terrain:ReadVoxels(region, 4)
    end)
    if not ok or type(materials) ~= "table" then return {} end

    local size = materials.Size
    local minCorner = region.CFrame.Position - (region.Size * 0.5)
    local cmds = {}

    for x = 1, size.X, 2 do
        for y = 1, size.Y, 2 do
            for z = 1, size.Z, 2 do
                local mat = materials[x][y][z]
                local occ = occupancies[x][y][z]
                if mat and mat ~= Enum.Material.Air and occ and occ > 0.35 then
                    local wx = minCorner.X + (x - 0.5) * 4
                    local wy = minCorner.Y + (y - 0.5) * 4
                    local wz = minCorner.Z + (z - 0.5) * 4
                    table.insert(cmds, string.format("    { CFrame.new(%.1f, %.1f, %.1f), Vector3.new(8, 8, 8), %s },",
                        wx, wy, wz, tostring(mat)))
                    if #cmds >= 1200 then
                        return cmds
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
        table.insert(lines, "    for _, cell in ipairs(TerrainVoxels) do")
        table.insert(lines, "        pcall(function() terrain:FillBlock(cell[1], cell[2], cell[3]) end)")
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
        table.insert(p, XmlPropColor3("Color3uint8", SafeRead(inst, "Color")))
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
        if inst.Name == "BimSakSin_SmartAutoCopy_UI" then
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
    local _, remoteOrderedList = BuildCompleteRemoteAPIRegistry(AllowedRootServices, decompiledClientEntries)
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
            if inst.Name == "BimSakSin_SmartAutoCopy_UI" then
                return true
            end
            return false
        end

        local function SerializeTree(inst, depth)
            if ShouldSkipInstance(inst) then return end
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

            -- Sisipkan ReplicatedStorage.BimSakSin_RemoteAPI_Registry
            if inst == ReplicatedStorage and Config.EmbedRemoteRegistryModule then
                local regModCode = BuildRemoteRegistryModuleCode(remoteOrderedList, moduleApis)
                table.insert(xml, pad .. string.format('  <Item class="ModuleScript" referent="%s">', NextReferent()))
                table.insert(xml, pad .. "    <Properties>")
                table.insert(xml, pad .. '      <string name="Name">BimSakSin_RemoteAPI_Registry</string>')
                table.insert(xml, pad .. '      <ProtectedString name="Source">' .. WrapCData(regModCode) .. '</ProtectedString>')
                table.insert(xml, pad .. "    </Properties>")
                table.insert(xml, pad .. "  </Item>")
            end

            -- Gabungkan GUI aktif dari PlayerGui ke StarterGui
            if inst == StarterGui and Config.IncludePlayerGuiMerge and LocalPlayer and LocalPlayer:FindFirstChild("PlayerGui") then
                local existingNames = {}
                for _, c in ipairs(StarterGui:GetChildren()) do
                    existingNames[c.Name] = true
                end
                for _, pguiChild in ipairs(LocalPlayer.PlayerGui:GetChildren()) do
                    if pguiChild:IsA("ScreenGui") and not existingNames[pguiChild.Name] and pguiChild.Name ~= "BimSakSin_SmartAutoCopy_UI" then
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

            -- Gabungkan seluruh runtime PlayerScripts ke StarterPlayerScripts di dalam StarterPlayer
            if inst == StarterPlayer and Config.IncludePlayerScriptsMerge and LocalPlayer and LocalPlayer:FindFirstChild("PlayerScripts") then
                local sps = StarterPlayer:FindFirstChild("StarterPlayerScripts")
                if not sps then
                    table.insert(xml, pad .. string.format('  <Item class="StarterPlayerScripts" referent="%s">', NextReferent()))
                    table.insert(xml, pad .. '    <Properties><string name="Name">StarterPlayerScripts</string></Properties>')
                    for _, psChild in ipairs(LocalPlayer.PlayerScripts:GetChildren()) do
                        SerializeTree(psChild, depth + 2)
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

        -- Save Hidden Loaded Modules & Nil Scripts into ReplicatedStorage/BimSakSin_RecoveredNilScripts
        local orphanModules = {}
        for _, scr in ipairs(allScripts) do
            if not ReferentMap[scr] then
                table.insert(orphanModules, scr)
            end
        end
        if #orphanModules > 0 then
            table.insert(xml, string.format('  <Item class="Folder" referent="%s">', NextReferent()))
            table.insert(xml, '    <Properties><string name="Name">BimSakSin_RecoveredNilScripts</string></Properties>')
            for _, mod in ipairs(orphanModules) do
                local meta = scriptMetaMap[mod]
                local safeClass = (mod:IsA("LocalScript") or mod:IsA("ModuleScript") or mod:IsA("Script")) and mod.ClassName or "ModuleScript"
                table.insert(xml, string.format('    <Item class="%s" referent="%s">', EscapeXml(safeClass), GetOrCreateReferent(mod)))
                table.insert(xml, '      <Properties>')
                table.insert(xml, XmlPropString("Name", mod.Name))
                table.insert(xml, XmlPropProtectedString("Source", meta and meta.AnnotatedSource or ""))
                table.insert(xml, '      </Properties>')
                table.insert(xml, '    </Item>')
            end
            table.insert(xml, '  </Item>')
        end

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
-- 10. GAMING UI (MATTE BLACK/WHITE ANIMATED BORDER, SCOPE MODE, SEARCH, ZERO SPAM)
-- ============================================================================
local ParentGui = (Cap.gethui and Cap.gethui()) or game:GetService("CoreGui") or (Players.LocalPlayer and Players.LocalPlayer:WaitForChild("PlayerGui"))

local ScreenGui = Instance.new("ScreenGui")
ScreenGui.Name = "BimSakSin_SmartAutoCopy_UI"
ScreenGui.ResetOnSpawn = false
ScreenGui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
ScreenGui.Parent = ParentGui

local MainFrame = Instance.new("Frame")
MainFrame.Size = UDim2.new(0, 455, 0, 355)
MainFrame.Position = UDim2.new(0.5, -227, 0.5, -177)
MainFrame.BackgroundColor3 = Color3.fromRGB(14, 14, 17)
MainFrame.BorderSizePixel = 0
MainFrame.ClipsDescendants = true
MainFrame.Parent = ScreenGui
Instance.new("UICorner", MainFrame).CornerRadius = UDim.new(0, 8)

local Stroke = Instance.new("UIStroke")
Stroke.Thickness = 1.8
Stroke.Color = Color3.fromRGB(255, 255, 255)
Stroke.Parent = MainFrame

local Grad = Instance.new("UIGradient")
Grad.Color = ColorSequence.new({
    ColorSequenceKeypoint.new(0, Color3.fromRGB(245, 245, 245)),
    ColorSequenceKeypoint.new(0.5, Color3.fromRGB(28, 28, 34)),
    ColorSequenceKeypoint.new(1, Color3.fromRGB(245, 245, 245)),
})
Grad.Parent = Stroke

TrackConn(RunService.Heartbeat:Connect(function(dt)
    if State.Alive and Grad then
        Grad.Rotation = (Grad.Rotation + dt * 90) % 360
    end
end))

-- Letter-only Header (Tanpa blok solid)
local Header = Instance.new("Frame")
Header.Size = UDim2.new(1, 0, 0, 36)
Header.BackgroundTransparency = 1
Header.Parent = MainFrame

local Title = Instance.new("TextLabel")
Title.Size = UDim2.new(1, -80, 1, 0)
Title.Position = UDim2.new(0, 12, 0, 0)
Title.BackgroundTransparency = 1
Title.Text = "BIMSAKSIN UNIVERSAL MAP & SCRIPT COPIER v4"
Title.Font = Enum.Font.GothamBold
Title.TextSize = 12
Title.TextColor3 = Color3.fromRGB(242, 242, 247)
Title.TextXAlignment = Enum.TextXAlignment.Left
Title.Parent = Header

local MinBtn = Instance.new("TextButton")
MinBtn.Size = UDim2.new(0, 26, 0, 22)
MinBtn.Position = UDim2.new(1, -60, 0, 7)
MinBtn.BackgroundColor3 = Color3.fromRGB(26, 26, 32)
MinBtn.Text = "-"
MinBtn.Font = Enum.Font.GothamBold
MinBtn.TextSize = 14
MinBtn.TextColor3 = Color3.fromRGB(230, 230, 235)
MinBtn.Parent = Header
Instance.new("UICorner", MinBtn).CornerRadius = UDim.new(0, 5)

local CloseBtn = Instance.new("TextButton")
CloseBtn.Size = UDim2.new(0, 26, 0, 22)
CloseBtn.Position = UDim2.new(1, -30, 0, 7)
CloseBtn.BackgroundColor3 = Color3.fromRGB(40, 22, 25)
CloseBtn.Text = "X"
CloseBtn.Font = Enum.Font.GothamBold
CloseBtn.TextSize = 12
CloseBtn.TextColor3 = Color3.fromRGB(245, 130, 130)
CloseBtn.Parent = Header
Instance.new("UICorner", CloseBtn).CornerRadius = UDim.new(0, 5)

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
Body.Size = UDim2.new(1, -24, 1, -46)
Body.Position = UDim2.new(0, 12, 0, 38)
Body.BackgroundTransparency = 1
Body.Parent = MainFrame

local StatusLabel = Instance.new("TextLabel")
StatusLabel.Size = UDim2.new(1, 0, 0, 92)
StatusLabel.Position = UDim2.new(0, 0, 0, 0)
StatusLabel.BackgroundColor3 = Color3.fromRGB(20, 20, 25)
StatusLabel.Text = "Siap menyalin keseluruhan map & seluruh script secara otomatis di semua map Roblox..."
StatusLabel.Font = Enum.Font.Gotham
StatusLabel.TextSize = 11
StatusLabel.TextColor3 = Color3.fromRGB(215, 215, 225)
StatusLabel.TextWrapped = true
StatusLabel.Parent = Body
Instance.new("UICorner", StatusLabel).CornerRadius = UDim.new(0, 6)

-- Scope Mode Switcher + Live Remote Search Filter
local ScopeModes = {
    { Id = "FULL_MAP_AND_SCRIPTS", Label = "MODE: FULL MAP + ALL SCRIPTS" },
    { Id = "DEEP_STREAM_ALL", Label = "MODE: STREAM SWEEP + FULL MAP" },
    { Id = "SCRIPTS_AND_API_ONLY", Label = "MODE: ALL SCRIPTS + API ONLY" },
}
local currentScopeIdx = 1

local ScopeBtn = Instance.new("TextButton")
ScopeBtn.Size = UDim2.new(0.56, -3, 0, 26)
ScopeBtn.Position = UDim2.new(0, 0, 0, 98)
ScopeBtn.BackgroundColor3 = Color3.fromRGB(25, 25, 32)
ScopeBtn.Text = ScopeModes[1].Label
ScopeBtn.Font = Enum.Font.GothamBold
ScopeBtn.TextSize = 9
ScopeBtn.TextColor3 = Color3.fromRGB(235, 235, 242)
ScopeBtn.Parent = Body
Instance.new("UICorner", ScopeBtn).CornerRadius = UDim.new(0, 5)

TrackConn(ScopeBtn.MouseButton1Click:Connect(function()
    currentScopeIdx = (currentScopeIdx % #ScopeModes) + 1
    Config.CopyScope = ScopeModes[currentScopeIdx].Id
    ScopeBtn.Text = ScopeModes[currentScopeIdx].Label
end))

local SearchBox = Instance.new("TextBox")
SearchBox.Size = UDim2.new(0.44, -3, 0, 26)
SearchBox.Position = UDim2.new(0.56, 3, 0, 98)
SearchBox.BackgroundColor3 = Color3.fromRGB(22, 22, 28)
SearchBox.PlaceholderText = "Filter remote..."
SearchBox.Text = ""
SearchBox.Font = Enum.Font.Gotham
SearchBox.TextSize = 10
SearchBox.TextColor3 = Color3.fromRGB(235, 235, 242)
SearchBox.PlaceholderColor3 = Color3.fromRGB(130, 130, 145)
SearchBox.ClearTextOnFocus = false
SearchBox.Parent = Body
Instance.new("UICorner", SearchBox).CornerRadius = UDim.new(0, 5)

local RemoteScroll = Instance.new("ScrollingFrame")
RemoteScroll.Size = UDim2.new(1, 0, 0, 134)
RemoteScroll.Position = UDim2.new(0, 0, 0, 130)
RemoteScroll.BackgroundColor3 = Color3.fromRGB(18, 18, 22)
RemoteScroll.BorderSizePixel = 0
RemoteScroll.ScrollBarThickness = 4
RemoteScroll.AutomaticCanvasSize = Enum.AutomaticSize.Y
RemoteScroll.CanvasSize = UDim2.new(0, 0, 0, 0)
RemoteScroll.Parent = Body
Instance.new("UICorner", RemoteScroll).CornerRadius = UDim.new(0, 6)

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

OnRemoteLogged = function(entry)
    if not State.Alive or not RemoteScroll then return end
    local dirBadge = (entry.Direction == "Incoming") and "[IN]" or "[OUT]"
    local btn = Instance.new("TextButton")
    btn.Size = UDim2.new(1, -4, 0, 26)
    btn.BackgroundColor3 = (entry.Direction == "Incoming") and Color3.fromRGB(24, 30, 36) or Color3.fromRGB(26, 26, 33)
    btn.Text = string.format(" #%d %s %s:%s(%s)", entry.Index, dirBadge, entry.Name, entry.Method, entry.Args:sub(1, 42))
    btn.Font = Enum.Font.Code
    btn.TextSize = 10
    btn.TextColor3 = Color3.fromRGB(220, 230, 240)
    btn.TextXAlignment = Enum.TextXAlignment.Left
    btn.TextTruncate = Enum.TextTruncate.AtEnd
    local q = (SearchBox.Text or ""):lower()
    btn.Visible = (q == "") or (btn.Text:lower():find(q, 1, true) ~= nil)
    btn.Parent = RemoteScroll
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
CopyApiBtn.Position = UDim2.new(0, 0, 1, -32)
CopyApiBtn.BackgroundColor3 = Color3.fromRGB(30, 30, 38)
CopyApiBtn.Text = "COPY GUIDE & API"
CopyApiBtn.Font = Enum.Font.GothamBold
CopyApiBtn.TextSize = 10
CopyApiBtn.TextColor3 = Color3.fromRGB(235, 235, 242)
CopyApiBtn.Parent = Body
Instance.new("UICorner", CopyApiBtn).CornerRadius = UDim.new(0, 6)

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
local ReExportBtn = Instance.new("TextButton")
ReExportBtn.Size = UDim2.new(0.58, -4, 0, 32)
ReExportBtn.Position = UDim2.new(0.42, 4, 1, -32)
ReExportBtn.BackgroundColor3 = Color3.fromRGB(240, 240, 245)
ReExportBtn.Text = "COPY FULL MAP + SCRIPTS"
ReExportBtn.Font = Enum.Font.GothamBold
ReExportBtn.TextSize = 10
ReExportBtn.TextColor3 = Color3.fromRGB(14, 14, 17)
ReExportBtn.Parent = Body
Instance.new("UICorner", ReExportBtn).CornerRadius = UDim.new(0, 6)

TriggerExport = function(optionalScope)
    if State.IsExporting then return end
    if type(optionalScope) == "string" and #optionalScope > 0 then
        Config.CopyScope = optionalScope
    end
    ReExportBtn.Active = false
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
    end)
end

-- Expose global trigger so any remote/script can initiate full map + script copy anytime
State.CopyNow = TriggerExport
Env.BimSakSinCopyMap = TriggerExport

TrackConn(ReExportBtn.MouseButton1Click:Connect(function()
    TriggerExport()
end))

-- Minimize cleanly to title bar
TrackConn(MinBtn.MouseButton1Click:Connect(function()
    State.Minimized = not State.Minimized
    MinBtn.Text = State.Minimized and "+" or "-"
    Body.Visible = not State.Minimized
    TweenService:Create(MainFrame, TweenInfo.new(0.18, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), {
        Size = State.Minimized and UDim2.new(0, 310, 0, 36) or UDim2.new(0, 455, 0, 355)
    }):Play()
end))

State.Cleanup = function()
    State.Alive = false
    for _, c in ipairs(State.Connections) do
        pcall(function() c:Disconnect() end)
    end
    table.clear(State.Connections)
    if ScreenGui and ScreenGui.Parent then
        ScreenGui:Destroy()
    end
end

TrackConn(CloseBtn.MouseButton1Click:Connect(function()
    State.Cleanup()
end))

-- ============================================================================
-- 11. UNIVERSAL AUTO-START ENGINE (OTOMATIS JALAN DI SEMUA MAP ROBLOX)
-- ============================================================================
InstallRemoteHook()

if Config.AutoRunOnJoin then
    task.spawn(function()
        if not game:IsLoaded() then
            StatusLabel.Text = "Menunggu game:IsLoaded() selesai..."
            game.Loaded:Wait()
        end
        local lp = Players.LocalPlayer or Players.PlayerAdded:Wait()
        if not lp.Character then
            StatusLabel.Text = "Menunggu karakter & aset map selesai dimuat..."
            lp.CharacterAdded:Wait()
        end
        task.wait(Config.ReplicationWaitSeconds)
        if State.Alive and not State.AutoRunDone then
            TriggerExport()
        end
    end)
end
