--!strict
--[[
    ============================================================================
    BimSakSin Map & API Code Inspector
    Target Game : Steal a Wild Horse (PlaceId: 108882317917336)
    Purpose     : Menelusuri struktur Workspace, RemoteEvent/RemoteFunction,
                  argumen live saat Treadmill/Catch/Steal aktif, & ModuleScripts
    ============================================================================
]]

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local UserInputService = game:GetService("UserInputService")
local CoreGui = game:GetService("CoreGui")

local LocalPlayer = Players.LocalPlayer

--// Safe GUI Parent
local function GetSafeGuiParent(): Instance
    local okH, hui = pcall(function()
        return type(gethui) == "function" and gethui() or nil
    end)
    if okH and typeof(hui) == "Instance" then
        return hui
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
local Connections: { RBXScriptConnection } = {}
local function Bind(conn: RBXScriptConnection)
    table.insert(Connections, conn)
    return conn
end

--// Format Value Helper
local function SerializeArg(val: any, depth: number?): string
    local d = depth or 0
    local t = typeof(val)
    if t == "string" then
        return string.format("%q", val)
    elseif t == "number" or t == "boolean" or t == "nil" then
        return tostring(val)
    elseif t == "Instance" then
        return string.format("Instance<%s>(%s)", val.ClassName, val:GetFullName())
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
            count += 1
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
local MapScanLines: { string } = {}
local RemoteLogLines: { string } = {}
local ScriptDumpLines: { string } = {}
local ActiveTab = "MAP"
local SpyEnabled = true
local IgnoreNoisyRemotes = true

--// Scanner 1: Struktur Workspace & ReplicatedStorage
local function RunFullMapScan()
    table.clear(MapScanLines)
    table.insert(MapScanLines, string.format("=== PLACE INFO ===
PlaceId: %d | JobId: %s", game.PlaceId, game.JobId))

    local char = LocalPlayer.Character
    local hrp = char and char:FindFirstChild("HumanoidRootPart") :: BasePart?
    if hrp then
        table.insert(MapScanLines, string.format("PlayerPos: Vector3(%.1f, %.1f, %.1f)", hrp.Position.X, hrp.Position.Y, hrp.Position.Z))
    end

    table.insert(MapScanLines, "
=== WORKSPACE TOP-LEVEL ===")
    for _, child in ipairs(workspace:GetChildren()) do
        if not Players:GetPlayerFromCharacter(child) then
            table.insert(MapScanLines, string.format("- [%s] %s (%d children)", child.ClassName, child.Name, #child:GetChildren()))
        end
    end

    table.insert(MapScanLines, "
=== REMOTES (ReplicatedStorage & Workspace) ===")
    local remoteCount = 0
    for _, container in ipairs({ ReplicatedStorage, workspace }) do
        for _, inst in ipairs(container:GetDescendants()) do
            if inst:IsA("RemoteEvent") or inst:IsA("RemoteFunction") then
                remoteCount += 1
                table.insert(MapScanLines, string.format("[%s] %s", inst.ClassName, inst:GetFullName()))
            end
        end
    end
    if remoteCount == 0 then
        table.insert(MapScanLines, "(Tidak ada Remote terdeteksi)")
    end

    table.insert(MapScanLines, "
=== OBJEK PENTING (Treadmill / Horse / Stall / Zone / Prompt) ===")
    local keywords = {
        "treadmill", "speed", "train", "workout", "belt",
        "horse", "wild", "steal", "catch", "lasso", "stall",
        "pen", "ranch", "plot", "cage", "gate", "lock", "zone", "biome"
    }
    local loggedPaths: { [string]: boolean } = {}
    local objCount = 0

    for _, inst in ipairs(workspace:GetDescendants()) do
        if objCount >= 180 then break end
        local fullPath = inst:GetFullName()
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
                objCount += 1
                local posStr = ""
                if inst:IsA("Model") then
                    local okP, cf = pcall(function() return inst:GetPivot() end)
                    if okP and typeof(cf) == "CFrame" then
                        posStr = string.format(" @ (%.1f, %.1f, %.1f)", cf.Position.X, cf.Position.Y, cf.Position.Z)
                    end
                elseif inst:IsA("ProximityPrompt") then
                    posStr = string.format(" [Action=%q | Object=%q]", inst.ActionText, inst.ObjectText)
                end

                local attrs = inst:GetAttributes()
                local attrParts = {}
                for k, v in pairs(attrs) do
                    table.insert(attrParts, tostring(k) .. "=" .. tostring(v))
                end
                local attrStr = #attrParts > 0 and (" {" .. table.concat(attrParts, ", ") .. "}") or ""

                table.insert(MapScanLines, string.format("[%s] %s%s%s", inst.ClassName, fullPath, posStr, attrStr))
            end
        end
    end
end

--// Scanner 2: LocalScripts & ModuleScripts
local function RunScriptScan()
    table.clear(ScriptDumpLines)
    table.insert(ScriptDumpLines, "=== CLIENT & SHARED SCRIPTS ===")
    local containers: { Instance } = {
        ReplicatedStorage,
        LocalPlayer:FindFirstChildOfClass("PlayerScripts") or LocalPlayer,
        LocalPlayer:FindFirstChildOfClass("PlayerGui") or LocalPlayer,
    }
    if LocalPlayer.Character then
        table.insert(containers, LocalPlayer.Character)
    end

    local found = 0
    for _, root in ipairs(containers) do
        for _, inst in ipairs(root:GetDescendants()) do
            if inst:IsA("LocalScript") or inst:IsA("ModuleScript") then
                found += 1
                local canDecompile = type(decompile) == "function"
                local preview = ""
                if canDecompile then
                    local lower = string.lower(inst.Name)
                    if string.find(lower, "tread") or string.find(lower, "horse") or string.find(lower, "steal")
                        or string.find(lower, "catch") or string.find(lower, "speed") or string.find(lower, "client")
                        or string.find(lower, "main") or string.find(lower, "game") then
                        local okD, src = pcall(decompile, inst)
                        if okD and type(src) == "string" and #src > 0 then
                            local snippet = string.sub(src, 1, 900)
                            preview = "
--- SOURCE PREVIEW (" .. inst.Name .. ") ---
" .. snippet .. "
-----------------------------------
"
                        end
                    end
                end
                table.insert(ScriptDumpLines, string.format("[%s] %s%s", inst.ClassName, inst:GetFullName(), preview))
            end
        end
    end
    if found == 0 then
        table.insert(ScriptDumpLines, "(Tidak ada LocalScript/ModuleScript terbaca)")
    end
end

--// Live Remote Spy Hook (__namecall)
local NoisyPatterns = { "ping", "heartbeat", "mouse", "look", "camera", "animate", "replicate", "syncpos", "step" }

local function IsNoisyRemote(name: string): boolean
    if not IgnoreNoisyRemotes then return false end
    local l = string.lower(name)
    for _, pat in ipairs(NoisyPatterns) do
        if string.find(l, pat, 1, true) then
            return true
        end
    end
    return false
end

local function RecordRemoteCall(method: string, selfObj: Instance, args: { any })
    if not Alive or not SpyEnabled then return end
    if IsNoisyRemote(selfObj.Name) then return end

    local argStrings = {}
    for i = 1, #args do
        table.insert(argStrings, SerializeArg(args[i], 0))
    end
    local entry = string.format("[%s] %s(%s)", method, selfObj:GetFullName(), table.concat(argStrings, ", "))
    table.insert(RemoteLogLines, entry)
    if #RemoteLogLines > 120 then
        table.remove(RemoteLogLines, 1)
    end
end

local HookInstalled = false
pcall(function()
    if type(hookmetamethod) == "function" and type(getnamecallmethod) == "function" then
        local oldNamecall
        oldNamecall = hookmetamethod(game, "__namecall", function(self, ...)
            local method = getnamecallmethod()
            if (method == "FireServer" or method == "InvokeServer") and typeof(self) == "Instance" then
                if self:IsA("RemoteEvent") or self:IsA("RemoteFunction") then
                    local packed = { ... }
                    task.spawn(RecordRemoteCall, method, self, packed)
                end
            end
            return oldNamecall(self, ...)
        end)
        HookInstalled = true
    end
end)

--// Build Compact Gaming Inspector UI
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
Main.Size = UDim2.fromOffset(PanelW, PanelH)
Main.Position = UDim2.fromOffset(math.floor((VP.X - PanelW) * 0.5), math.floor((VP.Y - PanelH) * 0.5))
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
HeaderTitle.Size = UDim2.new(1, -90, 1, 0)
HeaderTitle.Position = UDim2.fromOffset(12, 0)
HeaderTitle.BackgroundTransparency = 1
HeaderTitle.Text = "BimSakSin • Map & Code Inspector (108882317917336)"
HeaderTitle.TextColor3 = Color3.fromRGB(0, 224, 255)
HeaderTitle.Font = Enum.Font.GothamBlack
HeaderTitle.TextSize = Compact and 11 or 13
HeaderTitle.TextXAlignment = Enum.TextXAlignment.Left
HeaderTitle.TextTruncate = Enum.TextTruncate.AtEnd
HeaderTitle.Parent = Header

local CloseBtn = Instance.new("TextButton")
CloseBtn.Size = UDim2.fromOffset(26, 26)
CloseBtn.Position = UDim2.new(1, -34, 0.5, -13)
CloseBtn.BackgroundColor3 = Color3.fromRGB(220, 45, 85)
CloseBtn.Text = "×"
CloseBtn.TextColor3 = Color3.new(1, 1, 1)
CloseBtn.Font = Enum.Font.GothamBlack
CloseBtn.TextSize = 16
CloseBtn.Parent = Header
Instance.new("UICorner", CloseBtn).CornerRadius = UDim.new(0, 6)

-- Dragging
do
    local dragging = false
    local dragStart = Vector3.zero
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
            Main.Position = UDim2.fromOffset(startPos.X.Offset + d.X, startPos.Y.Offset + d.Y)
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
TabBar.Position = UDim2.fromOffset(10, 50)
TabBar.BackgroundTransparency = 1
TabBar.Parent = Main

local function MakeTabBtn(text: string, xFrac: number, wFrac: number): TextButton
    local b = Instance.new("TextButton")
    b.Size = UDim2.new(wFrac, -4, 1, 0)
    b.Position = UDim2.new(xFrac, 2, 0, 0)
    b.BackgroundColor3 = Color3.fromRGB(24, 30, 46)
    b.Text = text
    b.TextColor3 = Color3.fromRGB(240, 246, 255)
    b.Font = Enum.Font.GothamBold
    b.TextSize = 11
    b.Parent = TabBar
    Instance.new("UICorner", b).CornerRadius = UDim.new(0, 6)
    return b
end

local TabMapBtn = MakeTabBtn("1. Map & Remotes", 0.0, 0.34)
local TabSpyBtn = MakeTabBtn("2. Live Remote Spy", 0.34, 0.33)
local TabScrBtn = MakeTabBtn("3. Scripts & Code", 0.67, 0.33)

-- Output Scrollbox
local OutputScroll = Instance.new("ScrollingFrame")
OutputScroll.Size = UDim2.new(1, -20, 1, -128)
OutputScroll.Position = UDim2.fromOffset(10, 84)
OutputScroll.BackgroundColor3 = Color3.fromRGB(8, 10, 16)
OutputScroll.BorderSizePixel = 0
OutputScroll.ScrollBarThickness = 4
OutputScroll.ScrollBarImageColor3 = Color3.fromRGB(0, 224, 255)
OutputScroll.AutomaticCanvasSize = Enum.AutomaticSize.Y
OutputScroll.CanvasSize = UDim2.fromOffset(0, 0)
OutputScroll.Parent = Main
Instance.new("UICorner", OutputScroll).CornerRadius = UDim.new(0, 8)

local OutputText = Instance.new("TextLabel")
OutputText.Size = UDim2.new(1, -14, 0, 0)
OutputText.Position = UDim2.fromOffset(7, 6)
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

local RescanBtn = MakeTabBtn("Scan Ulang", 0.0, 0.32)
RescanBtn.Parent = ActionBar
RescanBtn.BackgroundColor3 = Color3.fromRGB(28, 72, 132)

local SpyToggleBtn = MakeTabBtn(HookInstalled and "Spy: ON" or "Spy: N/A", 0.32, 0.32)
SpyToggleBtn.Parent = ActionBar
SpyToggleBtn.BackgroundColor3 = HookInstalled and Color3.fromRGB(24, 148, 92) or Color3.fromRGB(60, 64, 76)

local CopyAllBtn = MakeTabBtn("Copy Semua Hasil", 0.64, 0.36)
CopyAllBtn.Parent = ActionBar
CopyAllBtn.BackgroundColor3 = Color3.fromRGB(210, 44, 88)

local function RefreshView()
    TabMapBtn.BackgroundColor3 = (ActiveTab == "MAP") and Color3.fromRGB(0, 145, 185) or Color3.fromRGB(24, 30, 46)
    TabSpyBtn.BackgroundColor3 = (ActiveTab == "SPY") and Color3.fromRGB(0, 145, 185) or Color3.fromRGB(24, 30, 46)
    TabScrBtn.BackgroundColor3 = (ActiveTab == "SCR") and Color3.fromRGB(0, 145, 185) or Color3.fromRGB(24, 30, 46)

    if ActiveTab == "MAP" then
        OutputText.Text = table.concat(MapScanLines, "
")
    elseif ActiveTab == "SPY" then
        if #RemoteLogLines == 0 then
            OutputText.Text = HookInstalled
                and "Live Remote Spy AKTIF.
Sekarang naiklah ke Treadmill atau coba Catch/Steal kuda, lalu lihat Remote & argumen aslinya muncul di sini..."
                or "Executor tidak mendukung hookmetamethod untuk Live Spy, gunakan tab [1. Map & Remotes] dan [3. Scripts & Code]."
        else
            OutputText.Text = table.concat(RemoteLogLines, "
")
        end
    else
        OutputText.Text = table.concat(ScriptDumpLines, "
")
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
    if not HookInstalled then return end
    SpyEnabled = not SpyEnabled
    SpyToggleBtn.Text = SpyEnabled and "Spy: ON" or "Spy: OFF"
    SpyToggleBtn.BackgroundColor3 = SpyEnabled and Color3.fromRGB(24, 148, 92) or Color3.fromRGB(60, 64, 76)
end))

Bind(CopyAllBtn.MouseButton1Click:Connect(function()
    local fullReport = table.concat({
        table.concat(MapScanLines, "
"),
        "
=== LIVE REMOTE SPY LOGS ===",
        table.concat(RemoteLogLines, "
"),
        "
" .. table.concat(ScriptDumpLines, "
"),
    }, "
")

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
    task.delay(2.5, function()
        if Alive and CopyAllBtn then
            CopyAllBtn.Text = "Copy Semua Hasil"
        end
    end)
end))

Bind(CloseBtn.MouseButton1Click:Connect(function()
    Alive = false
    SpyEnabled = false
    for _, c in ipairs(Connections) do
        if c and c.Connected then c:Disconnect() end
    end
    table.clear(Connections)
    if ScreenGui and ScreenGui.Parent then
        ScreenGui:Destroy()
    end
end))

-- Jalankan pemindaian awal
RunFullMapScan()
RunScriptScan()
RefreshView()

-- Refresh tampilan log spy berkala jika tab SPY sedang dibuka
task.spawn(function()
    while Alive do
        if ActiveTab == "SPY" then
            RefreshView()
        end
        task.wait(0.6)
    end
end)
