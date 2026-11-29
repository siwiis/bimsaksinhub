--[[
    ============================================================================
    BimSakSin Map & API Code Inspector (Universal Delta Android/iOS/PC Safe)
    Target Game : Steal a Wild Horse (PlaceId: 108882317917336)
    Version     : v2.0 (Pure Luau - Zero Type Syntax Errors + Live Watcher)
    ============================================================================
]]

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local UserInputService = game:GetService("UserInputService")
local CoreGui = game:GetService("CoreGui")

local LocalPlayer = Players.LocalPlayer
if not LocalPlayer then
    Players:GetPropertyChangedSignal("LocalPlayer"):Wait()
    LocalPlayer = Players.LocalPlayer
end

--// Universal Polyfills (Anti "attempt to call a nil value" di semua Executor)
local SafeWait = (type(task) == "table" and type(task.wait) == "function") and task.wait or wait

local function SafeSpawn(fn, ...)
    local args = { ... }
    if type(task) == "table" and type(task.spawn) == "function" then
        return task.spawn(function()
            fn(unpack(args))
        end)
    else
        local co = coroutine.create(function()
            fn(unpack(args))
        end)
        return coroutine.resume(co)
    end
end

local function SafeDelay(sec, fn)
    if type(task) == "table" and type(task.delay) == "function" then
        return task.delay(sec, fn)
    else
        return SafeSpawn(function()
            SafeWait(sec)
            fn()
        end)
    end
end

local function SafeClear(tbl)
    if type(table.clear) == "function" then
        table.clear(tbl)
    else
        for k in pairs(tbl) do
            tbl[k] = nil
        end
    end
end

local function FromOffset(x, y)
    return UDim2.new(0, x, 0, y)
end

--// Safe GUI Parent Resolver
local function GetSafeGuiParent()
    if type(gethui) == "function" then
        local okH, hui = pcall(gethui)
        if okH and typeof(hui) == "Instance" then
            return hui
        end
    end

    local okC, cg = pcall(function()
        local f = Instance.new("Folder")
        f.Parent = CoreGui
        f:Destroy()
        return CoreGui
    end)
    if okC and cg then
        return cg
    end

    return LocalPlayer:WaitForChild("PlayerGui")
end

local GUI_NAME = "BimSakSin_MapInspector_108882317917336"
local GuiParent = GetSafeGuiParent()
local OldGui = GuiParent:FindFirstChild(GUI_NAME)
if OldGui then
    OldGui:Destroy()
end

local Alive = true
local Connections = {}
local function Bind(conn)
    if conn then
        table.insert(Connections, conn)
    end
    return conn
end

--// Safe Value Serializer
local function SerializeArg(val, depth)
    local d = depth or 0
    local t = typeof(val)
    if t == "string" then
        return string.format("%q", val)
    elseif t == "number" or t == "boolean" or t == "nil" then
        return tostring(val)
    elseif t == "Instance" then
        local okName, fullName = pcall(function()
            return val:GetFullName()
        end)
        return string.format("Instance<%s>(%s)", val.ClassName, okName and fullName or val.Name)
    elseif t == "Vector3" then
        return string.format("Vector3(%.1f, %.1f, %.1f)", val.X, val.Y, val.Z)
    elseif t == "CFrame" then
        local p = val.Position
        return string.format("CFrame(%.1f, %.1f, %.1f)", p.X, p.Y, p.Z)
    elseif t == "table" then
        if d >= 2 then
            return "{...}"
        end
        local parts = {}
        local count = 0
        for k, v in pairs(val) do
            count = count + 1
            if count > 8 then
                table.insert(parts, "...")
                break
            end
            table.insert(parts, tostring(k) .. "=" .. SerializeArg(v, d + 1))
        end
        return "{" .. table.concat(parts, ", ") .. "}"
    end
    return string.format("<%s:%s>", t, tostring(val))
end

--// Data Storage
local MapScanLines = {}
local RemoteLogLines = {}
local ScriptDumpLines = {}
local ActiveTab = "MAP"
local SpyEnabled = true
local IgnoreNoisyRemotes = true

local function PushLiveLog(line)
    if not Alive then return end
    table.insert(RemoteLogLines, line)
    if #RemoteLogLines > 140 then
        table.remove(RemoteLogLines, 1)
    end
end

--// Scanner 1: Struktur Workspace & ReplicatedStorage
local function RunFullMapScan()
    SafeClear(MapScanLines)
    table.insert(MapScanLines, string.format("=== PLACE INFO ===\nPlaceId: %d | JobId: %s", game.PlaceId, tostring(game.JobId)))

    local char = LocalPlayer.Character
    local hrp = char and char:FindFirstChild("HumanoidRootPart")
    if hrp and hrp:IsA("BasePart") then
        table.insert(MapScanLines, string.format("PlayerPos: Vector3(%.1f, %.1f, %.1f)", hrp.Position.X, hrp.Position.Y, hrp.Position.Z))
    end

    table.insert(MapScanLines, "\n=== WORKSPACE TOP-LEVEL ===")
    for _, child in ipairs(workspace:GetChildren()) do
        if not Players:GetPlayerFromCharacter(child) then
            table.insert(MapScanLines, string.format("- [%s] %s (%d children)", child.ClassName, child.Name, #child:GetChildren()))
        end
    end

    table.insert(MapScanLines, "\n=== REMOTES (ReplicatedStorage & Workspace) ===")
    local remoteCount = 0
    local containers = { ReplicatedStorage, workspace }
    for _, container in ipairs(containers) do
        for _, inst in ipairs(container:GetDescendants()) do
            if inst:IsA("RemoteEvent") or inst:IsA("RemoteFunction") or inst:IsA("BindableEvent") then
                remoteCount = remoteCount + 1
                local okFull, fullP = pcall(function() return inst:GetFullName() end)
                table.insert(MapScanLines, string.format("[%s] %s", inst.ClassName, okFull and fullP or inst.Name))
            end
        end
    end
    if remoteCount == 0 then
        table.insert(MapScanLines, "(Tidak ada RemoteEvent/RemoteFunction publik)")
    end

    table.insert(MapScanLines, "\n=== OBJEK PENTING (Treadmill / Horse / Stall / Zone / Prompt) ===")
    local keywords = {
        "treadmill", "speed", "train", "workout", "belt",
        "horse", "wild", "steal", "catch", "lasso", "stall",
        "pen", "ranch", "plot", "cage", "gate", "lock", "zone", "biome"
    }
    local loggedPaths = {}
    local objCount = 0

    for _, inst in ipairs(workspace:GetDescendants()) do
        if objCount >= 200 then break end
        local okFull, fullPath = pcall(function() return inst:GetFullName() end)
        if okFull and type(fullPath) == "string" then
            local lowerPath = string.lower(fullPath)
            local matched = false

            if inst:IsA("ProximityPrompt") or inst:IsA("ClickDetector") then
                matched = true
            else
                for _, kw in ipairs(keywords) do
                    if string.find(lowerPath, kw, 1, true) then
                        matched = true
                        break
                    end
                end
            end

            if matched and not loggedPaths[fullPath] then
                if inst:IsA("Model") or inst:IsA("Folder") or inst:IsA("ProximityPrompt") or inst:IsA("Seat") or inst:IsA("VehicleSeat") then
                    loggedPaths[fullPath] = true
                    objCount = objCount + 1
                    local posStr = ""
                    if inst:IsA("Model") then
                        local okP, cf = pcall(function() return inst:GetPivot() end)
                        if okP and typeof(cf) == "CFrame" then
                            posStr = string.format(" @ (%.1f, %.1f, %.1f)", cf.Position.X, cf.Position.Y, cf.Position.Z)
                        end
                    elseif inst:IsA("ProximityPrompt") then
                        posStr = string.format(" [Action=%q | Object=%q]", tostring(inst.ActionText), tostring(inst.ObjectText))
                    end

                    local attrStr = ""
                    if type(inst.GetAttributes) == "function" then
                        local okA, attrs = pcall(function() return inst:GetAttributes() end)
                        if okA and type(attrs) == "table" then
                            local attrParts = {}
                            for k, v in pairs(attrs) do
                                table.insert(attrParts, tostring(k) .. "=" .. tostring(v))
                            end
                            if #attrParts > 0 then
                                attrStr = " {" .. table.concat(attrParts, ", ") .. "}"
                            end
                        end
                    end

                    table.insert(MapScanLines, string.format("[%s] %s%s%s", inst.ClassName, fullPath, posStr, attrStr))
                end
            end
        end
    end
end

--// Scanner 2: LocalScripts & ModuleScripts
local function RunScriptScan()
    SafeClear(ScriptDumpLines)
    table.insert(ScriptDumpLines, "=== CLIENT & SHARED SCRIPTS ===")
    local containers = { ReplicatedStorage }
    local ps = LocalPlayer:FindFirstChildOfClass("PlayerScripts")
    local pg = LocalPlayer:FindFirstChildOfClass("PlayerGui")
    if ps then table.insert(containers, ps) end
    if pg then table.insert(containers, pg) end
    if LocalPlayer.Character then table.insert(containers, LocalPlayer.Character) end

    local found = 0
    local canDecompile = (type(decompile) == "function")
    for _, root in ipairs(containers) do
        for _, inst in ipairs(root:GetDescendants()) do
            if inst:IsA("LocalScript") or inst:IsA("ModuleScript") then
                found = found + 1
                local okFull, fullP = pcall(function() return inst:GetFullName() end)
                local preview = ""
                if canDecompile then
                    local lower = string.lower(inst.Name)
                    if string.find(lower, "tread", 1, true) or string.find(lower, "horse", 1, true) or string.find(lower, "steal", 1, true)
                        or string.find(lower, "catch", 1, true) or string.find(lower, "speed", 1, true) or string.find(lower, "client", 1, true)
                        or string.find(lower, "main", 1, true) or string.find(lower, "game", 1, true) then
                        local okD, src = pcall(decompile, inst)
                        if okD and type(src) == "string" and #src > 0 then
                            local snippet = string.sub(src, 1, 900)
                            preview = "\n--- SOURCE (" .. inst.Name .. ") ---\n" .. snippet .. "\n-----------------------------\n"
                        end
                    end
                end
                table.insert(ScriptDumpLines, string.format("[%s] %s%s", inst.ClassName, okFull and fullP or inst.Name, preview))
            end
        end
    end
    if found == 0 then
        table.insert(ScriptDumpLines, "(Tidak ada LocalScript/ModuleScript terbaca)")
    end
end

--// Live Watcher (Leaderstats + Attributes + Remote Spy)
local NoisyPatterns = { "ping", "heartbeat", "mouse", "look", "camera", "animate", "replicate", "syncpos", "step" }

local function IsNoisyRemote(name)
    if not IgnoreNoisyRemotes then return false end
    local l = string.lower(tostring(name))
    for _, pat in ipairs(NoisyPatterns) do
        if string.find(l, pat, 1, true) then
            return true
        end
    end
    return false
end

local function WatchPlayerStats()
    local ls = LocalPlayer:FindFirstChild("leaderstats")
    if ls then
        for _, valObj in ipairs(ls:GetChildren()) do
            if valObj:IsA("ValueBase") then
                Bind(valObj.Changed:Connect(function(newVal)
                    if SpyEnabled then
                        PushLiveLog(string.format("[STAT] leaderstats.%s = %s", valObj.Name, tostring(newVal)))
                    end
                end))
            end
        end
    end
    Bind(LocalPlayer.AttributeChanged:Connect(function(attrName)
        if SpyEnabled then
            PushLiveLog(string.format("[ATTR] LocalPlayer.%s = %s", tostring(attrName), tostring(LocalPlayer:GetAttribute(attrName))))
        end
    end))
end
WatchPlayerStats()

local HookInstalled = false
pcall(function()
    if type(hookmetamethod) == "function" and type(getnamecallmethod) == "function" then
        local oldNamecall
        oldNamecall = hookmetamethod(game, "__namecall", function(self, ...)
            local method = getnamecallmethod()
            if (method == "FireServer" or method == "InvokeServer") and typeof(self) == "Instance" then
                if self:IsA("RemoteEvent") or self:IsA("RemoteFunction") then
                    if Alive and SpyEnabled and not IsNoisyRemote(self.Name) then
                        local packed = { ... }
                        SafeSpawn(function()
                            local argStrings = {}
                            for i = 1, #packed do
                                table.insert(argStrings, SerializeArg(packed[i], 0))
                            end
                            local okF, fName = pcall(function() return self:GetFullName() end)
                            PushLiveLog(string.format("[%s] %s(%s)", method, okF and fName or self.Name, table.concat(argStrings, ", ")))
                        end)
                    end
                end
            end
            return oldNamecall(self, ...)
        end)
        HookInstalled = true
    end
end)

--// Build Gaming Inspector UI (100% Pure ASCII Safe)
local Camera = workspace.CurrentCamera
local VP = Camera and Camera.ViewportSize or Vector2.new(1280, 720)
local Compact = UserInputService.TouchEnabled or VP.X < 760
local PanelW = Compact and math.clamp(VP.X - 24, 340, 460) or 560
local PanelH = Compact and math.clamp(VP.Y - 40, 310, 410) or 440

local ScreenGui = Instance.new("ScreenGui")
ScreenGui.Name = GUI_NAME
ScreenGui.ResetOnSpawn = false
ScreenGui.IgnoreGuiInset = true
ScreenGui.DisplayOrder = 1000
ScreenGui.Parent = GuiParent

local Main = Instance.new("Frame")
Main.Size = FromOffset(PanelW, PanelH)
Main.Position = FromOffset(math.floor((VP.X - PanelW) * 0.5), math.floor((VP.Y - PanelH) * 0.5))
Main.BackgroundColor3 = Color3.fromRGB(11, 14, 22)
Main.BorderSizePixel = 0
Main.Parent = ScreenGui
Instance.new("UICorner", Main).CornerRadius = UDim.new(0, 12)

local Stroke = Instance.new("UIStroke")
Stroke.Thickness = 2
Stroke.Color = Color3.fromRGB(0, 224, 255)
Stroke.Parent = Main

-- Header (Draggable)
local Header = Instance.new("Frame")
Header.Size = UDim2.new(1, 0, 0, 44)
Header.BackgroundColor3 = Color3.fromRGB(16, 20, 32)
Header.BorderSizePixel = 0
Header.Parent = Main
Instance.new("UICorner", Header).CornerRadius = UDim.new(0, 12)

local HeaderTitle = Instance.new("TextLabel")
HeaderTitle.Size = UDim2.new(1, -50, 1, 0)
HeaderTitle.Position = FromOffset(12, 0)
HeaderTitle.BackgroundTransparency = 1
HeaderTitle.Text = "BimSakSin - Map & Code Inspector (108882317917336)"
HeaderTitle.TextColor3 = Color3.fromRGB(0, 224, 255)
HeaderTitle.Font = Enum.Font.GothamBlack
HeaderTitle.TextSize = Compact and 11 or 13
HeaderTitle.TextXAlignment = Enum.TextXAlignment.Left
HeaderTitle.TextTruncate = Enum.TextTruncate.AtEnd
HeaderTitle.Parent = Header

local CloseBtn = Instance.new("TextButton")
CloseBtn.Size = FromOffset(26, 26)
CloseBtn.Position = UDim2.new(1, -34, 0.5, -13)
CloseBtn.BackgroundColor3 = Color3.fromRGB(220, 45, 85)
CloseBtn.Text = "X"
CloseBtn.TextColor3 = Color3.new(1, 1, 1)
CloseBtn.Font = Enum.Font.GothamBlack
CloseBtn.TextSize = 14
CloseBtn.Parent = Header
Instance.new("UICorner", CloseBtn).CornerRadius = UDim.new(0, 6)

-- Dragging
do
    local dragging = false
    local dragStart = Vector3.new(0, 0, 0)
    local startPos = Main.Position
    Bind(Header.InputBegan:Connect(function(inp)
        if inp.UserInputType == Enum.UserInputType.MouseButton1 or inp.UserInputType == Enum.UserInputType.Touch then
            dragging = true
            dragStart = inp.Position
            startPos = Main.Position
        end
    end))
    Bind(UserInputService.InputChanged:Connect(function(inp)
        if dragging and (inp.UserInputType == Enum.UserInputType.MouseMovement or inp.UserInputType == Enum.UserInputType.Touch) then
            local d = inp.Position - dragStart
            Main.Position = FromOffset(startPos.X.Offset + d.X, startPos.Y.Offset + d.Y)
        end
    end))
    Bind(UserInputService.InputEnded:Connect(function(inp)
        if inp.UserInputType == Enum.UserInputType.MouseButton1 or inp.UserInputType == Enum.UserInputType.Touch then
            dragging = false
        end
    end))
end

-- Tabs Row
local TabBar = Instance.new("Frame")
TabBar.Size = UDim2.new(1, -20, 0, 28)
TabBar.Position = FromOffset(10, 50)
TabBar.BackgroundTransparency = 1
TabBar.Parent = Main

local function MakeTabBtn(text, xFrac, wFrac, parentObj)
    local b = Instance.new("TextButton")
    b.Size = UDim2.new(wFrac, -4, 1, 0)
    b.Position = UDim2.new(xFrac, 2, 0, 0)
    b.BackgroundColor3 = Color3.fromRGB(24, 30, 46)
    b.Text = text
    b.TextColor3 = Color3.fromRGB(240, 246, 255)
    b.Font = Enum.Font.GothamBold
    b.TextSize = 11
    b.Parent = parentObj
    Instance.new("UICorner", b).CornerRadius = UDim.new(0, 6)
    return b
end

local TabMapBtn = MakeTabBtn("1. Map & Remotes", 0.0, 0.34, TabBar)
local TabSpyBtn = MakeTabBtn("2. Live Spy & Stats", 0.34, 0.33, TabBar)
local TabScrBtn = MakeTabBtn("3. Scripts & Code", 0.67, 0.33, TabBar)

-- Output Scrollbox
local OutputScroll = Instance.new("ScrollingFrame")
OutputScroll.Size = UDim2.new(1, -20, 1, -128)
OutputScroll.Position = FromOffset(10, 84)
OutputScroll.BackgroundColor3 = Color3.fromRGB(8, 10, 16)
OutputScroll.BorderSizePixel = 0
OutputScroll.ScrollBarThickness = 4
OutputScroll.ScrollBarImageColor3 = Color3.fromRGB(0, 224, 255)
OutputScroll.AutomaticCanvasSize = Enum.AutomaticSize.Y
OutputScroll.CanvasSize = FromOffset(0, 0)
OutputScroll.Parent = Main
Instance.new("UICorner", OutputScroll).CornerRadius = UDim.new(0, 8)

local OutputText = Instance.new("TextLabel")
OutputText.Size = UDim2.new(1, -14, 0, 0)
OutputText.Position = FromOffset(7, 6)
OutputText.AutomaticSize = Enum.AutomaticSize.Y
OutputText.BackgroundTransparency = 1
OutputText.Text = "Memindai map..."
OutputText.TextColor3 = Color3.fromRGB(225, 236, 255)
OutputText.Font = Enum.Font.Code
OutputText.TextSize = Compact and 10 or 11
OutputText.TextXAlignment = Enum.TextXAlignment.Left
OutputText.TextYAlignment = Enum.TextYAlignment.Top
OutputText.TextWrapped = true
OutputText.Parent = OutputScroll

-- Bottom Action Buttons
local ActionBar = Instance.new("Frame")
ActionBar.Size = UDim2.new(1, -20, 0, 30)
ActionBar.Position = UDim2.new(0, 10, 1, -38)
ActionBar.BackgroundTransparency = 1
ActionBar.Parent = Main

local RescanBtn = MakeTabBtn("Scan Ulang", 0.0, 0.32, ActionBar)
RescanBtn.BackgroundColor3 = Color3.fromRGB(28, 72, 132)

local SpyToggleBtn = MakeTabBtn("Spy: ON", 0.32, 0.32, ActionBar)
SpyToggleBtn.BackgroundColor3 = Color3.fromRGB(24, 148, 92)

local CopyAllBtn = MakeTabBtn("Copy Semua Hasil", 0.64, 0.36, ActionBar)
CopyAllBtn.BackgroundColor3 = Color3.fromRGB(210, 44, 88)

local function RefreshView()
    TabMapBtn.BackgroundColor3 = (ActiveTab == "MAP") and Color3.fromRGB(0, 145, 185) or Color3.fromRGB(24, 30, 46)
    TabSpyBtn.BackgroundColor3 = (ActiveTab == "SPY") and Color3.fromRGB(0, 145, 185) or Color3.fromRGB(24, 30, 46)
    TabScrBtn.BackgroundColor3 = (ActiveTab == "SCR") and Color3.fromRGB(0, 145, 185) or Color3.fromRGB(24, 30, 46)

    if ActiveTab == "MAP" then
        OutputText.Text = table.concat(MapScanLines, "\n")
    elseif ActiveTab == "SPY" then
        if #RemoteLogLines == 0 then
            OutputText.Text = "Live Spy & Stat Watcher AKTIF.\nSekarang naiklah ke Treadmill atau coba Catch/Steal kuda, lalu lihat Remote & perubahan stat muncul di sini..."
        else
            OutputText.Text = table.concat(RemoteLogLines, "\n")
        end
    else
        OutputText.Text = table.concat(ScriptDumpLines, "\n")
    end
end

Bind(TabMapBtn.MouseButton1Click:Connect(function()
    ActiveTab = "MAP"
    RefreshView()
end))
Bind(TabSpyBtn.MouseButton1Click:Connect(function()
    ActiveTab = "SPY"
    RefreshView()
end))
Bind(TabScrBtn.MouseButton1Click:Connect(function()
    ActiveTab = "SCR"
    RefreshView()
end))

Bind(RescanBtn.MouseButton1Click:Connect(function()
    RunFullMapScan()
    RunScriptScan()
    RefreshView()
end))

Bind(SpyToggleBtn.MouseButton1Click:Connect(function()
    SpyEnabled = not SpyEnabled
    SpyToggleBtn.Text = SpyEnabled and "Spy: ON" or "Spy: OFF"
    SpyToggleBtn.BackgroundColor3 = SpyEnabled and Color3.fromRGB(24, 148, 92) or Color3.fromRGB(60, 64, 76)
end))

Bind(CopyAllBtn.MouseButton1Click:Connect(function()
    local fullReport = table.concat({
        table.concat(MapScanLines, "\n"),
        "\n=== LIVE REMOTE SPY & STAT LOGS ===",
        table.concat(RemoteLogLines, "\n"),
        "\n" .. table.concat(ScriptDumpLines, "\n"),
    }, "\n")

    local copied = false
    pcall(function()
        if type(setclipboard) == "function" then
            setclipboard(fullReport)
            copied = true
        elseif type(toclipboard) == "function" then
            toclipboard(fullReport)
            copied = true
        end
    end)

    pcall(function()
        if type(writefile) == "function" then
            writefile("StealAWildHorse_108882317917336_Dump.txt", fullReport)
        end
    end)

    CopyAllBtn.Text = copied and "Tersalin! Paste di Chat" or "Tersimpan ke Workspace"
    SafeDelay(2.5, function()
        if Alive and CopyAllBtn then
            CopyAllBtn.Text = "Copy Semua Hasil"
        end
    end)
end))

Bind(CloseBtn.MouseButton1Click:Connect(function()
    Alive = false
    SpyEnabled = false
    for _, c in ipairs(Connections) do
        if c and c.Connected then
            c:Disconnect()
        end
    end
    SafeClear(Connections)
    if ScreenGui and ScreenGui.Parent then
        ScreenGui:Destroy()
    end
end))

-- Jalankan pemindaian awal
RunFullMapScan()
RunScriptScan()
RefreshView()

-- Refresh tampilan log spy berkala jika tab SPY sedang dibuka
SafeSpawn(function()
    while Alive do
        if ActiveTab == "SPY" then
            RefreshView()
        end
        SafeWait(0.6)
    end
end)
