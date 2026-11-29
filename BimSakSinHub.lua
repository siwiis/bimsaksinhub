--!strict
--[[
    ============================================================================
    BimSakSin Hub | Steal a Wild Horse (PlaceId: 108882317917336)
    Platform Support: Android / iOS / PC (Delta Executor & Cross-Executor Safe)
    Version: v4.0 (Full Functional Overhaul + Resizable Panel + Stealable Spots)
    Features Included:
      1. ESP Kuda Langka (RGB Doff, Tanpa Banner, Tubuh Transparan)
         + Auto TP Restock, Auto Ambil, & Auto Kembali ke Titik Berdiri Awal
      2. ESP Pemain / Teman (Nama Merah Doff, Jarak Kuning Doff, Avatar Merah)
      3. Admin Smooth 3D Analog Fly (Kiri-Kanan-Atas-Bawah-Maju + Speed Control)
      4. Unlimited WalkSpeed & JumpPower (+ Anti-Reset & Velocity Assist)
      5. Teleport & View Pemain / Teman (Daftar Interaktif, Unlimited / Cross-World)
      6. Auto Teleport Zone & Teleport ke Setiap Titik Kuda yang Ingin Dicuri
         + Tombol Balik ke Titik Berdiri Awal
      7. Auto Treadmill Speed Unlimited (Berfungsi di Semua Tingkat Treadmill)
      8. Auto Catch Wild Horse & Bypass / Masuk Kandang Pemain Lain yang Digembok
      9. Informasi Komunitas Resmi & Dukungan Donasi Developer
    ============================================================================
]]

--// 1. SERVICES & CACHED REFERENCES
local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local TweenService = game:GetService("TweenService")
local UserInputService = game:GetService("UserInputService")
local CoreGui = game:GetService("CoreGui")

local LocalPlayer = Players.LocalPlayer

--// 2. LIFECYCLE & STATE MANAGER
local HubState = {
    Alive = true,
    PanelVisible = false,
    Minimized = false,
    Connections = {},
    FeatureCleanups = {},
    FeatureStates = {},
}

local function BindConnection(conn: RBXScriptConnection): RBXScriptConnection
    table.insert(HubState.Connections, conn)
    return conn
end

local function RegisterFeatureCleanup(id: string, cleanupFn: () -> ())
    HubState.FeatureCleanups[id] = cleanupFn
end

--// 3. SAFE PARENT RESOLVER (Delta Executor Android/iOS/PC Compatible)
local function GetSafeGuiParent(): Instance
    local okHidden, hiddenUi = pcall(function()
        if type(gethui) == "function" then
            return gethui()
        end
        return nil
    end)
    if okHidden and typeof(hiddenUi) == "Instance" then
        return hiddenUi
    end

    local okCore, coreTarget = pcall(function()
        local probe = Instance.new("Folder")
        probe.Parent = CoreGui
        probe:Destroy()
        return CoreGui
    end)
    if okCore and coreTarget then
        return coreTarget
    end

    return LocalPlayer:WaitForChild("PlayerGui")
end

-- Bersihkan instance lama jika script di-execute ulang
local GUI_NAME = "BimSakSinHub_StealAWildHorse"
local GuiParent = GetSafeGuiParent()
local ExistingGui = GuiParent:FindFirstChild(GUI_NAME)
if ExistingGui then
    ExistingGui:Destroy()
end

--// 4. RESPONSIVE & RESIZABLE PANEL DIMENSIONS (Android / iOS / PC)
local Camera = workspace.CurrentCamera
local ViewportSize = Camera and Camera.ViewportSize or Vector2.new(1280, 720)
local IsCompactDevice = UserInputService.TouchEnabled or ViewportSize.X < 760

local MIN_PANEL_WIDTH = 310
local MIN_PANEL_HEIGHT = 220
local MAX_PANEL_WIDTH = math.max(420, ViewportSize.X - 18)
local MAX_PANEL_HEIGHT = math.max(320, ViewportSize.Y - 26)

local CurrentPanelWidth = IsCompactDevice and math.clamp(ViewportSize.X - 28, 330, 430) or 520
local CurrentPanelHeight = IsCompactDevice and math.clamp(ViewportSize.Y - 46, 290, 380) or 420
local HEADER_HEIGHT = IsCompactDevice and 56 or 64
local TOGGLE_SIZE = IsCompactDevice and 54 or 60

--// 5. ROOT SCREENGUI
local ScreenGui = Instance.new("ScreenGui")
ScreenGui.Name = GUI_NAME
ScreenGui.ResetOnSpawn = false
ScreenGui.IgnoreGuiInset = true
ScreenGui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
ScreenGui.DisplayOrder = 999
ScreenGui.Parent = GuiParent

--// 6. UNIVERSAL SMOOTH DRAGGABLE ENGINE (Touch + Mouse Safe)
local function MakeDraggable(dragHandle: GuiObject, targetFrame: GuiObject)
    local dragging = false
    local dragInput: InputObject? = nil
    local dragStart: Vector3 = Vector3.zero
    local startPos: UDim2 = targetFrame.Position

    local function UpdatePosition(input: InputObject)
        if not HubState.Alive then return end
        local delta = input.Position - dragStart
        local screen = Camera and Camera.ViewportSize or Vector2.new(1280, 720)
        local absSize = targetFrame.AbsoluteSize

        local newX = math.clamp(startPos.X.Offset + delta.X, 6, math.max(6, screen.X - absSize.X - 6))
        local newY = math.clamp(startPos.Y.Offset + delta.Y, 6, math.max(6, screen.Y - absSize.Y - 6))

        targetFrame.Position = UDim2.fromOffset(newX, newY)
    end

    BindConnection(dragHandle.InputBegan:Connect(function(input: InputObject)
        if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
            dragging = true
            dragStart = input.Position
            startPos = targetFrame.Position

            local stateConn
            stateConn = input.Changed:Connect(function()
                if input.UserInputState == Enum.UserInputState.End then
                    dragging = false
                    if stateConn then
                        stateConn:Disconnect()
                    end
                end
            end)
        end
    end))

    BindConnection(dragHandle.InputChanged:Connect(function(input: InputObject)
        if input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch then
            dragInput = input
        end
    end))

    BindConnection(UserInputService.InputChanged:Connect(function(input: InputObject)
        if dragging and input == dragInput then
            UpdatePosition(input)
        end
    end))
end

--// 7. FLOATING TOGGLE BUTTON (3D ANIMATED HORSE HEAD LOGO)
local FloatingToggle = Instance.new("TextButton")
FloatingToggle.Name = "FloatingToggle"
FloatingToggle.Size = UDim2.fromOffset(TOGGLE_SIZE, TOGGLE_SIZE)
FloatingToggle.Position = UDim2.fromOffset(16, math.floor(ViewportSize.Y * 0.42))
FloatingToggle.BackgroundColor3 = Color3.fromRGB(22, 24, 29)
FloatingToggle.BackgroundTransparency = 0.24
FloatingToggle.Text = ""
FloatingToggle.AutoButtonColor = false
FloatingToggle.ZIndex = 20
FloatingToggle.Parent = ScreenGui

local ToggleCorner = Instance.new("UICorner")
ToggleCorner.CornerRadius = UDim.new(1, 0)
ToggleCorner.Parent = FloatingToggle

local ToggleStroke = Instance.new("UIStroke")
ToggleStroke.Thickness = 2
ToggleStroke.Color = Color3.fromRGB(255, 255, 255)
ToggleStroke.Transparency = 0.15
ToggleStroke.Parent = FloatingToggle

local ToggleStrokeGrad = Instance.new("UIGradient")
ToggleStrokeGrad.Color = ColorSequence.new({
    ColorSequenceKeypoint.new(0.0, Color3.fromRGB(255, 255, 255)),
    ColorSequenceKeypoint.new(0.5, Color3.fromRGB(25, 25, 28)),
    ColorSequenceKeypoint.new(1.0, Color3.fromRGB(255, 255, 255)),
})
ToggleStrokeGrad.Parent = ToggleStroke

local HorseViewport = Instance.new("ViewportFrame")
HorseViewport.Name = "Horse3DLogo"
HorseViewport.Size = UDim2.new(1, -8, 1, -8)
HorseViewport.Position = UDim2.fromOffset(4, 4)
HorseViewport.BackgroundTransparency = 1
HorseViewport.Ambient = Color3.fromRGB(210, 215, 225)
HorseViewport.LightColor = Color3.fromRGB(255, 255, 255)
HorseViewport.LightDirection = Vector3.new(-1, -1.2, -1)
HorseViewport.ZIndex = 21
HorseViewport.Parent = FloatingToggle

local HorseWorld = Instance.new("WorldModel")
HorseWorld.Parent = HorseViewport

local HorseRig = Instance.new("Model")
HorseRig.Name = "HorseHead3D"
HorseRig.Parent = HorseWorld

local function AddHorsePart(
    name: string,
    size: Vector3,
    cf: CFrame,
    color: Color3,
    material: Enum.Material?,
    shape: Enum.PartType?
): Part
    local part = Instance.new("Part")
    part.Name = name
    part.Size = size
    part.CFrame = cf
    part.Color = color
    part.Material = material or Enum.Material.SmoothPlastic
    part.Shape = shape or Enum.PartType.Block
    part.Anchored = true
    part.CanCollide = false
    part.CastShadow = false
    part.Parent = HorseRig
    return part
end

local CoatPrimary = Color3.fromRGB(238, 240, 245)
local CoatShade = Color3.fromRGB(195, 200, 210)
local ManeDark = Color3.fromRGB(24, 26, 32)
local MuzzleTone = Color3.fromRGB(65, 68, 76)
local EyeGlow = Color3.fromRGB(255, 255, 255)

AddHorsePart("Neck", Vector3.new(1.05, 1.55, 1.25), CFrame.new(0, -0.55, 0.35) * CFrame.Angles(math.rad(22), 0, 0), CoatShade)
AddHorsePart("Cranium", Vector3.new(1.15, 1.15, 1.35), CFrame.new(0, 0.32, 0.05) * CFrame.Angles(math.rad(-12), 0, 0), CoatPrimary)
AddHorsePart("Bridge", Vector3.new(0.84, 0.78, 1.35), CFrame.new(0, 0.02, -0.78) * CFrame.Angles(math.rad(-26), 0, 0), CoatPrimary)
AddHorsePart("Muzzle", Vector3.new(0.76, 0.62, 0.65), CFrame.new(0, -0.26, -1.28) * CFrame.Angles(math.rad(-24), 0, 0), MuzzleTone)
AddHorsePart("Jaw", Vector3.new(0.68, 0.36, 1.05), CFrame.new(0, -0.32, -0.62) * CFrame.Angles(math.rad(-18), 0, 0), CoatShade)
AddHorsePart("EarL", Vector3.new(0.22, 0.62, 0.26), CFrame.new(-0.34, 1.04, 0.26) * CFrame.Angles(math.rad(14), 0, math.rad(14)), CoatPrimary)
AddHorsePart("EarR", Vector3.new(0.22, 0.62, 0.26), CFrame.new(0.34, 1.04, 0.26) * CFrame.Angles(math.rad(14), 0, math.rad(-14)), CoatPrimary)
AddHorsePart("ManeTop", Vector3.new(0.34, 0.52, 0.95), CFrame.new(0, 0.88, 0.25) * CFrame.Angles(math.rad(-14), 0, 0), ManeDark)
AddHorsePart("ManeBack", Vector3.new(0.32, 1.65, 0.55), CFrame.new(0, -0.28, 0.92) * CFrame.Angles(math.rad(22), 0, 0), ManeDark)
AddHorsePart("Forelock", Vector3.new(0.30, 0.56, 0.45), CFrame.new(0, 0.62, -0.58) * CFrame.Angles(math.rad(-35), 0, 0), ManeDark)
AddHorsePart("EyeL", Vector3.new(0.14, 0.22, 0.22), CFrame.new(-0.56, 0.36, -0.25), EyeGlow, Enum.Material.Neon)
AddHorsePart("EyeR", Vector3.new(0.14, 0.22, 0.22), CFrame.new(0.56, 0.36, -0.25), EyeGlow, Enum.Material.Neon)

local HorseCam = Instance.new("Camera")
HorseCam.FieldOfView = 38
HorseCam.CFrame = CFrame.lookAt(Vector3.new(2.55, 0.65, -2.55), Vector3.new(0, 0.05, -0.2))
HorseCam.Parent = HorseViewport
HorseViewport.CurrentCamera = HorseCam

MakeDraggable(FloatingToggle, FloatingToggle)

--// 8. MAIN PANEL MENU (GOOGLE GLASS TRANSPARENT + SMOOTH B&W BORDER + RESIZABLE)
local MainPanel = Instance.new("Frame")
MainPanel.Name = "MainPanel"
MainPanel.Size = UDim2.fromOffset(CurrentPanelWidth, CurrentPanelHeight)
MainPanel.Position = UDim2.fromOffset(
    math.floor((ViewportSize.X - CurrentPanelWidth) * 0.5),
    math.floor((ViewportSize.Y - CurrentPanelHeight) * 0.5)
)
MainPanel.BackgroundColor3 = Color3.fromRGB(24, 26, 32)
MainPanel.BackgroundTransparency = 0.22
MainPanel.BorderSizePixel = 0
MainPanel.Visible = false
MainPanel.ClipsDescendants = true
MainPanel.ZIndex = 10
MainPanel.Parent = ScreenGui

local PanelCorner = Instance.new("UICorner")
PanelCorner.CornerRadius = UDim.new(0, 14)
PanelCorner.Parent = MainPanel

local GlassTint = Instance.new("Frame")
GlassTint.Name = "GlassTint"
GlassTint.Size = UDim2.fromScale(1, 1)
GlassTint.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
GlassTint.BackgroundTransparency = 0.94
GlassTint.BorderSizePixel = 0
GlassTint.ZIndex = 10
GlassTint.Parent = MainPanel

local GlassTintGrad = Instance.new("UIGradient")
GlassTintGrad.Rotation = 135
GlassTintGrad.Transparency = NumberSequence.new({
    NumberSequenceKeypoint.new(0.0, 0.88),
    NumberSequenceKeypoint.new(0.5, 0.96),
    NumberSequenceKeypoint.new(1.0, 0.90),
})
GlassTintGrad.Parent = GlassTint

local PanelBorder = Instance.new("UIStroke")
PanelBorder.Name = "AnimatedBWBorder"
PanelBorder.Thickness = 2.2
PanelBorder.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
PanelBorder.Color = Color3.fromRGB(255, 255, 255)
PanelBorder.Transparency = 0.05
PanelBorder.Parent = MainPanel

local BorderFlowGradient = Instance.new("UIGradient")
BorderFlowGradient.Color = ColorSequence.new({
    ColorSequenceKeypoint.new(0.00, Color3.fromRGB(255, 255, 255)),
    ColorSequenceKeypoint.new(0.25, Color3.fromRGB(20, 20, 22)),
    ColorSequenceKeypoint.new(0.50, Color3.fromRGB(255, 255, 255)),
    ColorSequenceKeypoint.new(0.75, Color3.fromRGB(20, 20, 22)),
    ColorSequenceKeypoint.new(1.00, Color3.fromRGB(255, 255, 255)),
})
BorderFlowGradient.Parent = PanelBorder

--// 9. HEADER BAR (DRAGGABLE + CENTERED TITLES + SIZE PRESET / MINIMIZE / CLOSE)
local HeaderBar = Instance.new("Frame")
HeaderBar.Name = "HeaderBar"
HeaderBar.Size = UDim2.new(1, 0, 0, HEADER_HEIGHT)
HeaderBar.Position = UDim2.fromOffset(0, 0)
HeaderBar.BackgroundColor3 = Color3.fromRGB(16, 18, 22)
HeaderBar.BackgroundTransparency = 0.42
HeaderBar.BorderSizePixel = 0
HeaderBar.ZIndex = 12
HeaderBar.Parent = MainPanel

local HeaderDivider = Instance.new("Frame")
HeaderDivider.Name = "HeaderDivider"
HeaderDivider.Size = UDim2.new(1, -24, 0, 1)
HeaderDivider.Position = UDim2.new(0, 12, 1, -1)
HeaderDivider.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
HeaderDivider.BackgroundTransparency = 0.82
HeaderDivider.BorderSizePixel = 0
HeaderDivider.ZIndex = 13
HeaderDivider.Parent = HeaderBar

-- Container Judul di Tengah Header
local TitleCenterWrap = Instance.new("Frame")
TitleCenterWrap.Name = "TitleCenterWrap"
TitleCenterWrap.Size = UDim2.new(1, -150, 1, -6)
TitleCenterWrap.Position = UDim2.fromOffset(75, 3)
TitleCenterWrap.BackgroundTransparency = 1
TitleCenterWrap.ZIndex = 13
TitleCenterWrap.Parent = HeaderBar

local TitleLayout = Instance.new("UIListLayout")
TitleLayout.FillDirection = Enum.FillDirection.Vertical
TitleLayout.HorizontalAlignment = Enum.HorizontalAlignment.Center
TitleLayout.VerticalAlignment = Enum.VerticalAlignment.Center
TitleLayout.Padding = UDim.new(0, 3)
TitleLayout.Parent = TitleCenterWrap

-- Pill Latar Belakang Hitam Doff Pas di Belakang Huruf "BimSakSin Hub"
local TitleTextBadge = Instance.new("Frame")
TitleTextBadge.Name = "TitleTextBadge"
TitleTextBadge.AutomaticSize = Enum.AutomaticSize.XY
TitleTextBadge.Size = UDim2.fromOffset(0, 0)
TitleTextBadge.BackgroundColor3 = Color3.fromRGB(18, 18, 20)
TitleTextBadge.BackgroundTransparency = 0.14
TitleTextBadge.BorderSizePixel = 0
TitleTextBadge.LayoutOrder = 1
TitleTextBadge.ZIndex = 14
TitleTextBadge.Parent = TitleCenterWrap

local BadgeCorner = Instance.new("UICorner")
BadgeCorner.CornerRadius = UDim.new(0, 6)
BadgeCorner.Parent = TitleTextBadge

local BadgePadding = Instance.new("UIPadding")
BadgePadding.PaddingLeft = UDim.new(0, 10)
BadgePadding.PaddingRight = UDim.new(0, 10)
BadgePadding.PaddingTop = UDim.new(0, 2)
BadgePadding.PaddingBottom = UDim.new(0, 2)
BadgePadding.Parent = TitleTextBadge

local BadgeStroke = Instance.new("UIStroke")
BadgeStroke.Thickness = 1
BadgeStroke.Color = Color3.fromRGB(255, 255, 255)
BadgeStroke.Transparency = 0.84
BadgeStroke.Parent = TitleTextBadge

local HubTitleLabel = Instance.new("TextLabel")
HubTitleLabel.Name = "HubTitleLabel"
HubTitleLabel.AutomaticSize = Enum.AutomaticSize.XY
HubTitleLabel.Size = UDim2.fromOffset(0, 0)
HubTitleLabel.BackgroundTransparency = 1
HubTitleLabel.Text = "BimSakSin Hub"
HubTitleLabel.TextColor3 = Color3.fromRGB(255, 255, 255)
HubTitleLabel.Font = Enum.Font.GothamSemibold
HubTitleLabel.TextSize = IsCompactDevice and 15 or 17
HubTitleLabel.ZIndex = 15
HubTitleLabel.Parent = TitleTextBadge

local MapSubtitleLabel = Instance.new("TextLabel")
MapSubtitleLabel.Name = "MapSubtitleLabel"
MapSubtitleLabel.AutomaticSize = Enum.AutomaticSize.XY
MapSubtitleLabel.Size = UDim2.fromOffset(0, 0)
MapSubtitleLabel.BackgroundTransparency = 1
MapSubtitleLabel.Text = "Steal a Wild Horse"
MapSubtitleLabel.TextColor3 = Color3.fromRGB(255, 255, 255)
MapSubtitleLabel.Font = Enum.Font.GothamSemibold
MapSubtitleLabel.TextSize = IsCompactDevice and 12 or 13
MapSubtitleLabel.LayoutOrder = 2
MapSubtitleLabel.ZIndex = 14
MapSubtitleLabel.Parent = TitleCenterWrap

local MapShimmerGradient = Instance.new("UIGradient")
MapShimmerGradient.Color = ColorSequence.new({
    ColorSequenceKeypoint.new(0.00, Color3.fromRGB(115, 118, 125)),
    ColorSequenceKeypoint.new(0.35, Color3.fromRGB(255, 255, 255)),
    ColorSequenceKeypoint.new(0.50, Color3.fromRGB(255, 255, 255)),
    ColorSequenceKeypoint.new(0.65, Color3.fromRGB(95, 98, 105)),
    ColorSequenceKeypoint.new(1.00, Color3.fromRGB(235, 238, 245)),
})
MapShimmerGradient.Offset = Vector2.new(-0.8, 0)
MapShimmerGradient.Parent = MapSubtitleLabel

-- Tombol Kiri Atas: Quick Size Switcher (Kecil / Sedang / Besar)
local SizeCycleBtn = Instance.new("TextButton")
SizeCycleBtn.Name = "SizeCycleBtn"
SizeCycleBtn.Size = UDim2.fromOffset(44, 24)
SizeCycleBtn.Position = UDim2.new(0, 12, 0.5, -12)
SizeCycleBtn.BackgroundColor3 = Color3.fromRGB(40, 44, 54)
SizeCycleBtn.BackgroundTransparency = 0.22
SizeCycleBtn.Text = "⤢ Size"
SizeCycleBtn.TextColor3 = Color3.fromRGB(235, 240, 250)
SizeCycleBtn.Font = Enum.Font.GothamSemibold
SizeCycleBtn.TextSize = 10
SizeCycleBtn.AutoButtonColor = false
SizeCycleBtn.ZIndex = 16
SizeCycleBtn.Parent = HeaderBar
Instance.new("UICorner", SizeCycleBtn).CornerRadius = UDim.new(0, 6)

-- Tombol Kontrol Kanan Atas: Minimize (-) dan Close (X)
local ControlsHolder = Instance.new("Frame")
ControlsHolder.Name = "ControlsHolder"
ControlsHolder.Size = UDim2.fromOffset(56, 26)
ControlsHolder.Position = UDim2.new(1, -64, 0.5, -13)
ControlsHolder.BackgroundTransparency = 1
ControlsHolder.ZIndex = 15
ControlsHolder.Parent = HeaderBar

local MinimizeBtn = Instance.new("TextButton")
MinimizeBtn.Name = "MinimizeBtn"
MinimizeBtn.Size = UDim2.fromOffset(24, 24)
MinimizeBtn.Position = UDim2.fromOffset(0, 1)
MinimizeBtn.BackgroundColor3 = Color3.fromRGB(45, 48, 56)
MinimizeBtn.BackgroundTransparency = 0.25
MinimizeBtn.Text = "-"
MinimizeBtn.TextColor3 = Color3.fromRGB(245, 245, 248)
MinimizeBtn.Font = Enum.Font.GothamBold
MinimizeBtn.TextSize = 16
MinimizeBtn.AutoButtonColor = false
MinimizeBtn.ZIndex = 16
MinimizeBtn.Parent = ControlsHolder
Instance.new("UICorner", MinimizeBtn).CornerRadius = UDim.new(0, 6)

local CloseBtn = Instance.new("TextButton")
CloseBtn.Name = "CloseBtn"
CloseBtn.Size = UDim2.fromOffset(24, 24)
CloseBtn.Position = UDim2.fromOffset(30, 1)
CloseBtn.BackgroundColor3 = Color3.fromRGB(185, 48, 58)
CloseBtn.BackgroundTransparency = 0.2
CloseBtn.Text = "×"
CloseBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
CloseBtn.Font = Enum.Font.GothamBold
CloseBtn.TextSize = 16
CloseBtn.AutoButtonColor = false
CloseBtn.ZIndex = 16
CloseBtn.Parent = ControlsHolder
Instance.new("UICorner", CloseBtn).CornerRadius = UDim.new(0, 6)

MakeDraggable(HeaderBar, MainPanel)

--// 9B. INTERACTIVE CORNER RESIZE HANDLE (TARIK POJOK KANAN BAWAH UNTUK KECIL/BESARKAN PANEL)
local ResizeHandle = Instance.new("TextButton")
ResizeHandle.Name = "ResizeHandle"
ResizeHandle.Size = UDim2.fromOffset(24, 24)
ResizeHandle.Position = UDim2.new(1, -24, 1, -24)
ResizeHandle.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
ResizeHandle.BackgroundTransparency = 0.88
ResizeHandle.Text = "◢"
ResizeHandle.TextColor3 = Color3.fromRGB(235, 240, 250)
ResizeHandle.Font = Enum.Font.GothamBold
ResizeHandle.TextSize = 13
ResizeHandle.AutoButtonColor = false
ResizeHandle.ZIndex = 18
ResizeHandle.Parent = MainPanel
Instance.new("UICorner", ResizeHandle).CornerRadius = UDim.new(0, 6)

local function ApplyPanelDimensions(newW: number, newH: number)
    local screen = Camera and Camera.ViewportSize or Vector2.new(1280, 720)
    local maxW = math.max(MIN_PANEL_WIDTH, screen.X - 16)
    local maxH = math.max(MIN_PANEL_HEIGHT, screen.Y - 22)

    CurrentPanelWidth = math.clamp(math.floor(newW), MIN_PANEL_WIDTH, maxW)
    CurrentPanelHeight = math.clamp(math.floor(newH), MIN_PANEL_HEIGHT, maxH)

    if not HubState.Minimized then
        MainPanel.Size = UDim2.fromOffset(CurrentPanelWidth, CurrentPanelHeight)
    else
        MainPanel.Size = UDim2.fromOffset(CurrentPanelWidth, 42)
    end

    -- Pastikan panel tidak keluar batas layar setelah diperbesar
    local pos = MainPanel.Position
    local clampedX = math.clamp(pos.X.Offset, 6, math.max(6, screen.X - CurrentPanelWidth - 6))
    local clampedY = math.clamp(pos.Y.Offset, 6, math.max(6, screen.Y - MainPanel.AbsoluteSize.Y - 6))
    MainPanel.Position = UDim2.fromOffset(clampedX, clampedY)
end

do
    local resizing = false
    local resizeInput: InputObject? = nil
    local resizeStartPos: Vector3 = Vector3.zero
    local startW = CurrentPanelWidth
    local startH = CurrentPanelHeight

    BindConnection(ResizeHandle.InputBegan:Connect(function(input: InputObject)
        if HubState.Minimized then return end
        if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
            resizing = true
            resizeStartPos = input.Position
            startW = CurrentPanelWidth
            startH = CurrentPanelHeight

            local endConn
            endConn = input.Changed:Connect(function()
                if input.UserInputState == Enum.UserInputState.End then
                    resizing = false
                    if endConn then endConn:Disconnect() end
                end
            end)
        end
    end))

    BindConnection(ResizeHandle.InputChanged:Connect(function(input: InputObject)
        if input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch then
            resizeInput = input
        end
    end))

    BindConnection(UserInputService.InputChanged:Connect(function(input: InputObject)
        if resizing and input == resizeInput and not HubState.Minimized then
            local delta = input.Position - resizeStartPos
            ApplyPanelDimensions(startW + delta.X, startH + delta.Y)
        end
    end))
end

local SizePresetIndex = 2
BindConnection(SizeCycleBtn.MouseButton1Click:Connect(function()
    if HubState.Minimized then return end
    local screen = Camera and Camera.ViewportSize or Vector2.new(1280, 720)
    SizePresetIndex = (SizePresetIndex % 3) + 1
    if SizePresetIndex == 1 then
        -- Mode Ringkas
        ApplyPanelDimensions(330, 250)
        SizeCycleBtn.Text = "⤢ S"
    elseif SizePresetIndex == 2 then
        -- Mode Sedang
        ApplyPanelDimensions(IsCompactDevice and 390 or 500, IsCompactDevice and 320 or 400)
        SizeCycleBtn.Text = "⤢ M"
    else
        -- Mode Besar (Lega & Detail)
        ApplyPanelDimensions(math.min(screen.X - 24, 620), math.min(screen.Y - 34, 520))
        SizeCycleBtn.Text = "⤢ L"
    end
end))

--// 10. CONTENT AREA (INTERACTIVE FEATURE CARDS CONTAINER)
local ContentContainer = Instance.new("ScrollingFrame")
ContentContainer.Name = "ContentContainer"
ContentContainer.Size = UDim2.new(1, -20, 1, -(HEADER_HEIGHT + 24))
ContentContainer.Position = UDim2.fromOffset(10, HEADER_HEIGHT + 6)
ContentContainer.BackgroundTransparency = 1
ContentContainer.BorderSizePixel = 0
ContentContainer.ScrollBarThickness = 4
ContentContainer.ScrollBarImageColor3 = Color3.fromRGB(220, 225, 235)
ContentContainer.CanvasSize = UDim2.fromOffset(0, 0)
ContentContainer.AutomaticCanvasSize = Enum.AutomaticSize.Y
ContentContainer.ZIndex = 12
ContentContainer.Parent = MainPanel

local ContentLayout = Instance.new("UIListLayout")
ContentLayout.FillDirection = Enum.FillDirection.Vertical
ContentLayout.HorizontalAlignment = Enum.HorizontalAlignment.Center
ContentLayout.Padding = UDim.new(0, 8)
ContentLayout.Parent = ContentContainer

local ContentPad = Instance.new("UIPadding")
ContentPad.PaddingTop = UDim.new(0, 2)
ContentPad.PaddingBottom = UDim.new(0, 12)
ContentPad.Parent = ContentContainer

--// 10A. INTERACTIVE UI COMPONENT BUILDERS
local function CreateCategoryHeader(categoryTitle: string, layoutOrder: number)
    local HeaderWrap = Instance.new("Frame")
    HeaderWrap.Name = "Category_" .. categoryTitle
    HeaderWrap.Size = UDim2.new(1, -4, 0, 22)
    HeaderWrap.BackgroundTransparency = 1
    HeaderWrap.LayoutOrder = layoutOrder
    HeaderWrap.ZIndex = 13
    HeaderWrap.Parent = ContentContainer

    local LineLeft = Instance.new("Frame")
    LineLeft.Size = UDim2.new(0, 14, 0, 1)
    LineLeft.Position = UDim2.new(0, 2, 0.5, 0)
    LineLeft.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
    LineLeft.BackgroundTransparency = 0.72
    LineLeft.BorderSizePixel = 0
    LineLeft.ZIndex = 13
    LineLeft.Parent = HeaderWrap

    local CatLabel = Instance.new("TextLabel")
    CatLabel.AutomaticSize = Enum.AutomaticSize.XY
    CatLabel.Size = UDim2.fromOffset(0, 0)
    CatLabel.Position = UDim2.new(0, 22, 0.5, -7)
    CatLabel.BackgroundTransparency = 1
    CatLabel.Text = string.upper(categoryTitle)
    CatLabel.TextColor3 = Color3.fromRGB(210, 218, 232)
    CatLabel.Font = Enum.Font.GothamBold
    CatLabel.TextSize = IsCompactDevice and 10 or 11
    CatLabel.ZIndex = 14
    CatLabel.Parent = HeaderWrap

    return HeaderWrap
end

local function CreateInteractiveToggleCard(
    titleText: string,
    subtitleText: string,
    stateKey: string,
    layoutOrder: number,
    onToggleChanged: (enabled: boolean) -> ()
)
    HubState.FeatureStates[stateKey] = false

    local Card = Instance.new("Frame")
    Card.Name = stateKey .. "_Card"
    Card.Size = UDim2.new(1, -4, 0, IsCompactDevice and 58 or 62)
    Card.BackgroundColor3 = Color3.fromRGB(18, 20, 26)
    Card.BackgroundTransparency = 0.30
    Card.BorderSizePixel = 0
    Card.LayoutOrder = layoutOrder
    Card.ZIndex = 13
    Card.Parent = ContentContainer

    local CardCorner = Instance.new("UICorner")
    CardCorner.CornerRadius = UDim.new(0, 10)
    CardCorner.Parent = Card

    local CardStroke = Instance.new("UIStroke")
    CardStroke.Thickness = 1
    CardStroke.Color = Color3.fromRGB(255, 255, 255)
    CardStroke.Transparency = 0.85
    CardStroke.Parent = Card

    local TextBoxWrap = Instance.new("Frame")
    TextBoxWrap.Size = UDim2.new(1, -68, 1, -10)
    TextBoxWrap.Position = UDim2.fromOffset(12, 5)
    TextBoxWrap.BackgroundTransparency = 1
    TextBoxWrap.ZIndex = 14
    TextBoxWrap.Parent = Card

    local TitleLbl = Instance.new("TextLabel")
    TitleLbl.Size = UDim2.new(1, 0, 0, 20)
    TitleLbl.Position = UDim2.fromOffset(0, 2)
    TitleLbl.BackgroundTransparency = 1
    TitleLbl.Text = titleText
    TitleLbl.TextColor3 = Color3.fromRGB(248, 250, 255)
    TitleLbl.Font = Enum.Font.GothamSemibold
    TitleLbl.TextSize = IsCompactDevice and 12 or 13
    TitleLbl.TextXAlignment = Enum.TextXAlignment.Left
    TitleLbl.TextTruncate = Enum.TextTruncate.AtEnd
    TitleLbl.ZIndex = 15
    TitleLbl.Parent = TextBoxWrap

    local SubLbl = Instance.new("TextLabel")
    SubLbl.Name = "StatusSubLabel"
    SubLbl.Size = UDim2.new(1, 0, 0, 24)
    SubLbl.Position = UDim2.fromOffset(0, 22)
    SubLbl.BackgroundTransparency = 1
    SubLbl.Text = subtitleText
    SubLbl.TextColor3 = Color3.fromRGB(178, 184, 196)
    SubLbl.Font = Enum.Font.Gotham
    SubLbl.TextSize = IsCompactDevice and 10 or 11
    SubLbl.TextXAlignment = Enum.TextXAlignment.Left
    SubLbl.TextWrapped = true
    SubLbl.ZIndex = 15
    SubLbl.Parent = TextBoxWrap

    local SwitchBtn = Instance.new("TextButton")
    SwitchBtn.Name = "SwitchBtn"
    SwitchBtn.Size = UDim2.fromOffset(44, 24)
    SwitchBtn.Position = UDim2.new(1, -56, 0.5, -12)
    SwitchBtn.BackgroundColor3 = Color3.fromRGB(52, 56, 66)
    SwitchBtn.Text = ""
    SwitchBtn.AutoButtonColor = false
    SwitchBtn.ZIndex = 15
    SwitchBtn.Parent = Card

    local SwitchCorner = Instance.new("UICorner")
    SwitchCorner.CornerRadius = UDim.new(1, 0)
    SwitchCorner.Parent = SwitchBtn

    local Knob = Instance.new("Frame")
    Knob.Name = "Knob"
    Knob.Size = UDim2.fromOffset(18, 18)
    Knob.Position = UDim2.fromOffset(3, 3)
    Knob.BackgroundColor3 = Color3.fromRGB(235, 238, 245)
    Knob.BorderSizePixel = 0
    Knob.ZIndex = 16
    Knob.Parent = SwitchBtn

    local KnobCorner = Instance.new("UICorner")
    KnobCorner.CornerRadius = UDim.new(1, 0)
    KnobCorner.Parent = Knob

    local function SetVisualState(isOn: boolean)
        HubState.FeatureStates[stateKey] = isOn
        TweenService:Create(SwitchBtn, TweenInfo.new(0.18, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), {
            BackgroundColor3 = isOn and Color3.fromRGB(46, 178, 110) or Color3.fromRGB(52, 56, 66)
        }):Play()
        TweenService:Create(Knob, TweenInfo.new(0.18, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), {
            Position = isOn and UDim2.fromOffset(23, 3) or UDim2.fromOffset(3, 3)
        }):Play()
        TweenService:Create(CardStroke, TweenInfo.new(0.18), {
            Color = isOn and Color3.fromRGB(80, 220, 145) or Color3.fromRGB(255, 255, 255),
            Transparency = isOn and 0.45 or 0.85
        }):Play()
        task.spawn(function()
            pcall(onToggleChanged, isOn)
        end)
    end

    BindConnection(SwitchBtn.MouseButton1Click:Connect(function()
        if not HubState.Alive then return end
        SetVisualState(not HubState.FeatureStates[stateKey])
    end))

    return {
        Card = Card,
        SubLabel = SubLbl,
        SetState = SetVisualState,
    }
end

local function StyleLuxuryButton(btn: TextButton, accentColor: Color3?)
    local baseCol = accentColor or Color3.fromRGB(36, 40, 48)
    btn.BackgroundColor3 = baseCol
    btn.BackgroundTransparency = 0.14
    btn.TextColor3 = Color3.fromRGB(248, 250, 255)
    btn.Font = Enum.Font.GothamSemibold
    btn.TextSize = IsCompactDevice and 11 or 12
    btn.AutoButtonColor = false

    local corner = Instance.new("UICorner")
    corner.CornerRadius = UDim.new(0, 7)
    corner.Parent = btn

    local stroke = Instance.new("UIStroke")
    stroke.Thickness = 1
    stroke.Color = Color3.fromRGB(255, 255, 255)
    stroke.Transparency = 0.78
    stroke.Parent = btn

    BindConnection(btn.MouseEnter:Connect(function()
        TweenService:Create(btn, TweenInfo.new(0.14), { BackgroundTransparency = 0.0 }):Play()
        TweenService:Create(stroke, TweenInfo.new(0.14), { Transparency = 0.45 }):Play()
    end))
    BindConnection(btn.MouseLeave:Connect(function()
        TweenService:Create(btn, TweenInfo.new(0.14), { BackgroundTransparency = 0.14 }):Play()
        TweenService:Create(stroke, TweenInfo.new(0.14), { Transparency = 0.78 }):Play()
    end))
end

local function CreateCustomControlCard(cardName: string, heightPx: number, layoutOrder: number): Frame
    local Card = Instance.new("Frame")
    Card.Name = cardName
    Card.Size = UDim2.new(1, -4, 0, heightPx)
    Card.BackgroundColor3 = Color3.fromRGB(18, 20, 26)
    Card.BackgroundTransparency = 0.30
    Card.BorderSizePixel = 0
    Card.LayoutOrder = layoutOrder
    Card.ZIndex = 13
    Card.Parent = ContentContainer

    local CardCorner = Instance.new("UICorner")
    CardCorner.CornerRadius = UDim.new(0, 10)
    CardCorner.Parent = Card

    local CardStroke = Instance.new("UIStroke")
    CardStroke.Thickness = 1
    CardStroke.Color = Color3.fromRGB(255, 255, 255)
    CardStroke.Transparency = 0.85
    CardStroke.Parent = Card

    return Card
end

--// 10B. SHARED ENTITY & HORSE DETECTION HELPERS (ROBUST MULTI-PATTERN SCANNER)
local function GetModelRootPart(model: Model): BasePart?
    if model.PrimaryPart and model.PrimaryPart:IsA("BasePart") then
        return model.PrimaryPart
    end
    local hrp = model:FindFirstChild("HumanoidRootPart")
    if hrp and hrp:IsA("BasePart") then
        return hrp
    end
    local torso = model:FindFirstChild("Torso")
        or model:FindFirstChild("UpperTorso")
        or model:FindFirstChild("Body")
        or model:FindFirstChild("Head")
    if torso and torso:IsA("BasePart") then
        return torso
    end
    for _, desc in ipairs(model:GetDescendants()) do
        if desc:IsA("BasePart") and desc.Size.Magnitude > 0.5 then
            return desc
        end
    end
    return nil
end

local HorseBreedOrTypeWords = {
    "horse", "pony", "foal", "stallion", "mare", "mustang", "unicorn",
    "pegasus", "arabian", "clydesdale", "thoroughbred", "friesian",
    "andalusian", "palomino", "appaloosa", "shire", "percheron",
    "bronco", "colt", "filly", "steed", "mount", "kuda",
}

local RareKeywords = {
    "rare", "epic", "legend", "legendary", "mythic", "mythical",
    "secret", "exotic", "golden", "rainbow", "celestial", "divine",
    "unicorn", "pegasus", "limited", "special", "event", "boss",
    "shadow", "crystal", "diamond", "frost", "blaze", "spirit",
    "godly", "void", "galaxy", "cosmic", "mutat", "shiny",
    "langka", "mistis", "legendaris", "spesial",
}

local function ExtractOverheadMetadata(model: Model): (string, string)
    local overheadName = ""
    local overheadRarity = ""
    for _, desc in ipairs(model:GetDescendants()) do
        if desc:IsA("TextLabel") and desc.Visible and desc.Text ~= "" then
            local clean = string.gsub(desc.Text, "<[^>]+>", "")
            local lower = string.lower(clean)
            for _, rkw in ipairs(RareKeywords) do
                if string.find(lower, rkw, 1, true) then
                    overheadRarity = clean
                    break
                end
            end
            if overheadName == "" and #clean >= 2 and #clean <= 42 and not string.find(clean, "%$") then
                overheadName = clean
            end
        end
    end
    return overheadName, overheadRarity
end

local function InspectHorseModel(inst: Instance): (boolean, boolean, string)
    if not inst:IsA("Model") then
        return false, false, ""
    end
    if Players:GetPlayerFromCharacter(inst) then
        return false, false, ""
    end
    local root = GetModelRootPart(inst)
    if not root then
        return false, false, ""
    end

    local nameLower = string.lower(inst.Name)
    local parentName = inst.Parent and string.lower(inst.Parent.Name) or ""
    local grandParentName = (inst.Parent and inst.Parent.Parent) and string.lower(inst.Parent.Parent.Name) or ""

    local rarityAttr = inst:GetAttribute("Rarity")
        or inst:GetAttribute("Tier")
        or inst:GetAttribute("HorseRarity")
        or inst:GetAttribute("Mutation")
        or inst:GetAttribute("Variant")

    for _, valObj in ipairs(inst:GetChildren()) do
        if valObj:IsA("StringValue") then
            local vName = string.lower(valObj.Name)
            if vName == "rarity" or vName == "tier" or vName == "mutation" then
                rarityAttr = valObj.Value
            end
        end
    end

    local overheadName, overheadRarity = ExtractOverheadMetadata(inst)
    local rarityStr = rarityAttr and string.lower(tostring(rarityAttr)) or string.lower(overheadRarity)

    local isHorse = false
    for _, word in ipairs(HorseBreedOrTypeWords) do
        if string.find(nameLower, word, 1, true) or string.find(string.lower(overheadName), word, 1, true) then
            isHorse = true
            break
        end
    end

    if not isHorse then
        if string.find(parentName, "horse")
            or string.find(parentName, "wild")
            or string.find(parentName, "animal")
            or string.find(parentName, "pen")
            or string.find(parentName, "stable")
            or string.find(grandParentName, "horse")
            or string.find(grandParentName, "wild")
            or inst:GetAttribute("HorseId") ~= nil
            or inst:GetAttribute("Breed") ~= nil
            or inst:GetAttribute("Income") ~= nil
            or inst:GetAttribute("CashPerSec") ~= nil
        then
            isHorse = true
        end
    end

    -- Cek juga model dengan Humanoid/AnimationController + ProximityPrompt Catch/Steal
    if not isHorse and (inst:FindFirstChildOfClass("Humanoid") or inst:FindFirstChildOfClass("AnimationController")) then
        for _, d in ipairs(inst:GetDescendants()) do
            if d:IsA("ProximityPrompt") then
                local pText = string.lower((d.ActionText or "") .. " " .. (d.ObjectText or "") .. " " .. d.Name)
                if string.find(pText, "catch") or string.find(pText, "steal") or string.find(pText, "tame") or string.find(pText, "grab") then
                    isHorse = true
                    break
                end
            end
        end
    end

    if not isHorse then
        return false, false, ""
    end

    local displayTitle = overheadName ~= "" and overheadName or inst.Name
    local isRare = false

    if rarityStr ~= "" and rarityStr ~= "common" and rarityStr ~= "normal" and rarityStr ~= "basic" then
        isRare = true
        local tag = rarityAttr and tostring(rarityAttr) or overheadRarity
        if tag ~= "" and not string.find(string.lower(displayTitle), string.lower(tag), 1, true) then
            displayTitle = "[" .. tag .. "] " .. displayTitle
        end
    end

    if not isRare then
        local combined = nameLower .. " " .. string.lower(displayTitle)
        for _, kw in ipairs(RareKeywords) do
            if string.find(combined, kw, 1, true) then
                isRare = true
                break
            end
        end
    end

    if not isRare then
        for _, desc in ipairs(inst:GetDescendants()) do
            if desc:IsA("ParticleEmitter") or desc:IsA("Sparkles") or desc:IsA("PointLight") then
                isRare = true
                break
            end
        end
    end

    return true, isRare, displayTitle
end

--// 10C. FITUR 1: ESP KUDA LANGKA + AUTO TP RESTOCK, AUTO AMBIL, & AUTO KEMBALI
local RareHorseEspFolder = Instance.new("Folder")
RareHorseEspFolder.Name = "BimSakSin_RareHorseESP"
RareHorseEspFolder.Parent = ScreenGui

local RareHorseRegistry: { [Model]: {
    Billboard: BillboardGui,
    InfoLabel: TextLabel,
    Highlight: Highlight?,
    HorseName: string,
    RootPart: BasePart,
} } = {}

local function CountActiveHighlights(): number
    local total = 0
    for _, inst in ipairs(ScreenGui:GetDescendants()) do
        if inst:IsA("Highlight") and inst.Enabled then
            total += 1
        end
    end
    return total
end

local function ClearAllRareHorseESP()
    for model, entry in pairs(RareHorseRegistry) do
        if entry.Billboard then entry.Billboard:Destroy() end
        if entry.Highlight then entry.Highlight:Destroy() end
        RareHorseRegistry[model] = nil
    end
    RareHorseEspFolder:ClearAllChildren()
end

local function AttachRareHorseESP(model: Model, displayName: string)
    if RareHorseRegistry[model] or not HubState.Alive then
        return
    end
    local root = GetModelRootPart(model)
    if not root then
        return
    end

    -- Jaga agar jumlah Highlight tidak menembus batas 31 instance engine Roblox
    local hl: Highlight? = nil
    if CountActiveHighlights() < 28 then
        local newHl = Instance.new("Highlight")
        newHl.Name = "RareHorseBodyHighlight"
        newHl.Adornee = model
        newHl.DepthMode = Enum.HighlightDepthMode.AlwaysOnTop
        newHl.FillColor = Color3.fromRGB(165, 95, 225)
        newHl.FillTransparency = 0.62
        newHl.OutlineColor = Color3.fromRGB(220, 185, 255)
        newHl.OutlineTransparency = 0.20
        newHl.Parent = RareHorseEspFolder
        hl = newHl
    end

    local bb = Instance.new("BillboardGui")
    bb.Name = "RareHorseLabel"
    bb.Adornee = root
    bb.AlwaysOnTop = true
    bb.MaxDistance = math.huge
    bb.Size = UDim2.fromOffset(230, 26)
    bb.StudsOffsetWorldSpace = Vector3.new(0, 3.4, 0)
    bb.LightInfluence = 0
    bb.Parent = RareHorseEspFolder

    local infoLbl = Instance.new("TextLabel")
    infoLbl.Name = "InfoText"
    infoLbl.Size = UDim2.fromScale(1, 1)
    infoLbl.BackgroundTransparency = 1
    infoLbl.Text = displayName .. " [0m]"
    infoLbl.TextColor3 = Color3.fromRGB(215, 110, 145)
    infoLbl.TextStrokeColor3 = Color3.fromRGB(12, 12, 14)
    infoLbl.TextStrokeTransparency = 0.25
    infoLbl.Font = Enum.Font.GothamSemibold
    infoLbl.TextSize = IsCompactDevice and 11 or 12
    infoLbl.Parent = bb

    RareHorseRegistry[model] = {
        Billboard = bb,
        InfoLabel = infoLbl,
        Highlight = hl,
        HorseName = displayName,
        RootPart = root,
    }
end

local function ScanWorkspaceForRareHorses()
    if not HubState.FeatureStates["ESP_RareHorse"] then
        return
    end
    for _, desc in ipairs(workspace:GetDescendants()) do
        if desc:IsA("Model") and not RareHorseRegistry[desc] then
            local _, isRare, label = InspectHorseModel(desc)
            if isRare then
                AttachRareHorseESP(desc, label)
            end
        end
    end
end

local AutoGrabBusy = false
local ProcessedAutoGrabModels: { [Model]: boolean } = setmetatable({}, { __mode = "k" })

local function TriggerInteractOnHorse(horseModel: Model, targetRoot: BasePart)
    -- 1. Trigger seluruh ProximityPrompt di kuda maupun parent terdekatnya
    local searchScopes: { Instance } = { horseModel }
    if horseModel.Parent and horseModel.Parent ~= workspace then
        table.insert(searchScopes, horseModel.Parent)
    end

    for _, scope in ipairs(searchScopes) do
        for _, desc in ipairs(scope:GetDescendants()) do
            if desc:IsA("ProximityPrompt") and desc.Enabled then
                pcall(function()
                    desc.MaxActivationDistance = math.max(desc.MaxActivationDistance, 30)
                    if type(fireproximityprompt) == "function" then
                        fireproximityprompt(desc)
                    else
                        desc:InputHoldBegin()
                        task.wait((desc.HoldDuration or 0) + 0.06)
                        desc:InputHoldEnd()
                    end
                end)
            elseif desc:IsA("ClickDetector") then
                pcall(function()
                    if type(fireclickdetector) == "function" then
                        fireclickdetector(desc)
                    end
                end)
            end
        end
    end

    -- 2. Equip & aktifkan Lasso / Rope jika tersedia
    local char = LocalPlayer.Character
    local backpack = LocalPlayer:FindFirstChildOfClass("Backpack")
    if char then
        local equippedTool = char:FindFirstChildOfClass("Tool")
        if not equippedTool and backpack then
            for _, tool in ipairs(backpack:GetChildren()) do
                if tool:IsA("Tool") then
                    local tLower = string.lower(tool.Name)
                    if string.find(tLower, "lasso") or string.find(tLower, "laso") or string.find(tLower, "rope") or string.find(tLower, "catch") then
                        tool.Parent = char
                        equippedTool = tool
                        task.wait(0.06)
                        break
                    end
                end
            end
        end
        if equippedTool then
            pcall(function()
                equippedTool:Activate()
            end)
        end
    end

    -- 3. TouchInterest fallback
    if char and targetRoot then
        local myRoot = char:FindFirstChild("HumanoidRootPart")
        if myRoot and myRoot:IsA("BasePart") and type(firetouchinterest) == "function" then
            pcall(function()
                firetouchinterest(myRoot, targetRoot, 0)
                task.wait(0.04)
                firetouchinterest(myRoot, targetRoot, 1)
            end)
        end
    end
end

local AutoGrabStatusSubLabel: TextLabel? = nil

local function ExecuteAutoGrabSequence(horseModel: Model, horseName: string)
    if AutoGrabBusy or not HubState.Alive or not HubState.FeatureStates["AutoGrab_RareHorse"] then
        return
    end
    local targetRoot = GetModelRootPart(horseModel)
    if not targetRoot or not targetRoot:IsDescendantOf(workspace) then
        return
    end

    local char = LocalPlayer.Character
    local myRoot = char and char:FindFirstChild("HumanoidRootPart") :: BasePart?
    if not myRoot then
        return
    end

    AutoGrabBusy = true
    ProcessedAutoGrabModels[horseModel] = true

    local savedStandCFrame = myRoot.CFrame

    if AutoGrabStatusSubLabel then
        AutoGrabStatusSubLabel.Text = "Menuju: " .. horseName .. "..."
        AutoGrabStatusSubLabel.TextColor3 = Color3.fromRGB(115, 235, 165)
    end

    pcall(function()
        LocalPlayer:RequestStreamAroundAsync(targetRoot.Position)
    end)

    for _ = 1, 5 do
        if not HubState.Alive or not HubState.FeatureStates["AutoGrab_RareHorse"] then
            break
        end
        if not horseModel:IsDescendantOf(workspace) then
            break
        end
        myRoot.AssemblyLinearVelocity = Vector3.zero
        myRoot.CFrame = targetRoot.CFrame * CFrame.new(0, 1.2, 2.0)
        TriggerInteractOnHorse(horseModel, targetRoot)
        task.wait(0.20)
    end

    if myRoot and myRoot.Parent then
        myRoot.AssemblyLinearVelocity = Vector3.zero
        myRoot.CFrame = savedStandCFrame
    end

    if AutoGrabStatusSubLabel then
        AutoGrabStatusSubLabel.Text = HubState.FeatureStates["AutoGrab_RareHorse"]
            and "Aktif • Menunggu restock kuda langka..."
            or "TP restock, ambil kuda & kembali ke posisi asal"
        AutoGrabStatusSubLabel.TextColor3 = Color3.fromRGB(178, 184, 196)
    end

    AutoGrabBusy = false
end

BindConnection(workspace.DescendantAdded:Connect(function(desc: Instance)
    if not HubState.Alive then return end
    if not desc:IsA("Model") then return end

    task.defer(function()
        if not HubState.Alive or not desc:IsDescendantOf(workspace) then return end
        local _, isRare, label = InspectHorseModel(desc)
        if isRare then
            if HubState.FeatureStates["ESP_RareHorse"] then
                AttachRareHorseESP(desc, label)
            end
            if HubState.FeatureStates["AutoGrab_RareHorse"] and not ProcessedAutoGrabModels[desc] then
                ExecuteAutoGrabSequence(desc, label)
            end
        end
    end)
end))

--// 10D. FITUR 2: ESP PEMAIN / TEMAN (SELF-HEALING STREAMING + UNLIMITED RANGE)
local PlayerEspFolder = Instance.new("Folder")
PlayerEspFolder.Name = "BimSakSin_PlayerESP"
PlayerEspFolder.Parent = ScreenGui

local PlayerEspRegistry: { [Player]: {
    Billboard: BillboardGui,
    NameLabel: TextLabel,
    DistLabel: TextLabel,
    Highlight: Highlight,
    CharConn: RBXScriptConnection?,
} } = {}

local function RemovePlayerESP(plr: Player)
    local entry = PlayerEspRegistry[plr]
    if entry then
        if entry.Billboard then entry.Billboard:Destroy() end
        if entry.Highlight then entry.Highlight:Destroy() end
        if entry.CharConn and entry.CharConn.Connected then
            entry.CharConn:Disconnect()
        end
        PlayerEspRegistry[plr] = nil
    end
end

local function ClearAllPlayerESP()
    for plr, _ in pairs(PlayerEspRegistry) do
        RemovePlayerESP(plr)
    end
    PlayerEspFolder:ClearAllChildren()
end

local function BindCharacterToPlayerESP(plr: Player, char: Model?)
    local entry = PlayerEspRegistry[plr]
    if not entry then return end

    if not char or not char.Parent or not HubState.FeatureStates["ESP_Players"] then
        entry.Highlight.Enabled = false
        entry.Billboard.Enabled = false
        return
    end

    local head = char:FindFirstChild("Head") :: BasePart?
    local hrp = char:FindFirstChild("HumanoidRootPart") :: BasePart?
    local adorneePart = head or hrp or char.PrimaryPart

    entry.Highlight.Adornee = char
    entry.Highlight.Enabled = true

    if adorneePart then
        entry.Billboard.Adornee = adorneePart
        entry.Billboard.Enabled = true
    end
end

local function SetupPlayerESP(plr: Player)
    if plr == LocalPlayer or not HubState.Alive then
        return
    end
    RemovePlayerESP(plr)

    local hl = Instance.new("Highlight")
    hl.Name = "PlayerAvatarHighlight_" .. plr.Name
    hl.DepthMode = Enum.HighlightDepthMode.AlwaysOnTop
    hl.FillColor = Color3.fromRGB(215, 42, 48)
    hl.FillTransparency = 0.42
    hl.OutlineColor = Color3.fromRGB(255, 65, 70)
    hl.OutlineTransparency = 0.06
    hl.Enabled = false
    hl.Parent = PlayerEspFolder

    local bb = Instance.new("BillboardGui")
    bb.Name = "PlayerInfoESP_" .. plr.Name
    bb.AlwaysOnTop = true
    bb.MaxDistance = math.huge
    bb.Size = UDim2.fromOffset(180, 38)
    bb.StudsOffsetWorldSpace = Vector3.new(0, 2.35, 0)
    bb.LightInfluence = 0
    bb.Enabled = false
    bb.Parent = PlayerEspFolder

    local StackLayout = Instance.new("UIListLayout")
    StackLayout.FillDirection = Enum.FillDirection.Vertical
    StackLayout.HorizontalAlignment = Enum.HorizontalAlignment.Center
    StackLayout.VerticalAlignment = Enum.VerticalAlignment.Center
    StackLayout.Padding = UDim.new(0, 2)
    StackLayout.Parent = bb

    local nameLbl = Instance.new("TextLabel")
    nameLbl.Name = "PlayerNameText"
    nameLbl.AutomaticSize = Enum.AutomaticSize.XY
    nameLbl.Size = UDim2.fromOffset(0, 0)
    nameLbl.BackgroundColor3 = Color3.fromRGB(16, 16, 18)
    nameLbl.BackgroundTransparency = 0.16
    nameLbl.BorderSizePixel = 0
    nameLbl.Text = plr.DisplayName ~= "" and plr.DisplayName or plr.Name
    nameLbl.TextColor3 = Color3.fromRGB(205, 58, 62)
    nameLbl.Font = Enum.Font.GothamSemibold
    nameLbl.TextSize = IsCompactDevice and 11 or 12
    nameLbl.LayoutOrder = 1
    nameLbl.Parent = bb
    Instance.new("UICorner", nameLbl).CornerRadius = UDim.new(0, 3)

    local namePad = Instance.new("UIPadding")
    namePad.PaddingLeft = UDim.new(0, 4)
    namePad.PaddingRight = UDim.new(0, 4)
    namePad.PaddingTop = UDim.new(0, 1)
    namePad.PaddingBottom = UDim.new(0, 1)
    namePad.Parent = nameLbl

    local distLbl = Instance.new("TextLabel")
    distLbl.Name = "PlayerDistText"
    distLbl.AutomaticSize = Enum.AutomaticSize.XY
    distLbl.Size = UDim2.fromOffset(0, 0)
    distLbl.BackgroundColor3 = Color3.fromRGB(16, 16, 18)
    distLbl.BackgroundTransparency = 0.16
    distLbl.BorderSizePixel = 0
    distLbl.Text = "0m"
    distLbl.TextColor3 = Color3.fromRGB(214, 182, 68)
    distLbl.Font = Enum.Font.GothamSemibold
    distLbl.TextSize = IsCompactDevice and 10 or 11
    distLbl.LayoutOrder = 2
    distLbl.Parent = bb
    Instance.new("UICorner", distLbl).CornerRadius = UDim.new(0, 3)

    local distPad = Instance.new("UIPadding")
    distPad.PaddingLeft = UDim.new(0, 4)
    distPad.PaddingRight = UDim.new(0, 4)
    distPad.PaddingTop = UDim.new(0, 1)
    distPad.PaddingBottom = UDim.new(0, 1)
    distPad.Parent = distLbl

    local charConn = plr.CharacterAdded:Connect(function(newChar: Model)
        task.wait(0.1)
        if HubState.Alive and HubState.FeatureStates["ESP_Players"] then
            BindCharacterToPlayerESP(plr, newChar)
        end
    end)

    PlayerEspRegistry[plr] = {
        Billboard = bb,
        NameLabel = nameLbl,
        DistLabel = distLbl,
        Highlight = hl,
        CharConn = charConn,
    }

    BindCharacterToPlayerESP(plr, plr.Character)
end

--// 10E. FITUR 3: TRUE 3D CAMERA-ORIENTED SMOOTH ANALOG FLY
local FlySpeedValue = 75
local FlyBodyGyro: BodyGyro? = nil
local FlyBodyVel: BodyVelocity? = nil
local FlyVerticalInput = 0

local FlyPadFrame = Instance.new("Frame")
FlyPadFrame.Name = "FlyVerticalPad"
FlyPadFrame.Size = UDim2.fromOffset(48, 102)
FlyPadFrame.Position = UDim2.new(1, -64, 0.5, -51)
FlyPadFrame.BackgroundColor3 = Color3.fromRGB(20, 22, 28)
FlyPadFrame.BackgroundTransparency = 0.24
FlyPadFrame.BorderSizePixel = 0
FlyPadFrame.Visible = false
FlyPadFrame.ZIndex = 19
FlyPadFrame.Parent = ScreenGui
Instance.new("UICorner", FlyPadFrame).CornerRadius = UDim.new(0, 12)

local FlyPadStroke = Instance.new("UIStroke")
FlyPadStroke.Thickness = 1.4
FlyPadStroke.Color = Color3.fromRGB(255, 255, 255)
FlyPadStroke.Transparency = 0.65
FlyPadStroke.Parent = FlyPadFrame

local FlyUpBtn = Instance.new("TextButton")
FlyUpBtn.Size = UDim2.fromOffset(40, 42)
FlyUpBtn.Position = UDim2.fromOffset(4, 4)
FlyUpBtn.Text = "▲"
StyleLuxuryButton(FlyUpBtn, Color3.fromRGB(38, 44, 58))
FlyUpBtn.ZIndex = 20
FlyUpBtn.Parent = FlyPadFrame

local FlyDownBtn = Instance.new("TextButton")
FlyDownBtn.Size = UDim2.fromOffset(40, 42)
FlyDownBtn.Position = UDim2.fromOffset(4, 56)
FlyDownBtn.Text = "▼"
StyleLuxuryButton(FlyDownBtn, Color3.fromRGB(38, 44, 58))
FlyDownBtn.ZIndex = 20
FlyDownBtn.Parent = FlyPadFrame

BindConnection(FlyUpBtn.InputBegan:Connect(function(inp)
    if inp.UserInputType == Enum.UserInputType.MouseButton1 or inp.UserInputType == Enum.UserInputType.Touch then
        FlyVerticalInput = 1
    end
end))
BindConnection(FlyUpBtn.InputEnded:Connect(function(inp)
    if inp.UserInputType == Enum.UserInputType.MouseButton1 or inp.UserInputType == Enum.UserInputType.Touch then
        if FlyVerticalInput == 1 then FlyVerticalInput = 0 end
    end
end))
BindConnection(FlyDownBtn.InputBegan:Connect(function(inp)
    if inp.UserInputType == Enum.UserInputType.MouseButton1 or inp.UserInputType == Enum.UserInputType.Touch then
        FlyVerticalInput = -1
    end
end))
BindConnection(FlyDownBtn.InputEnded:Connect(function(inp)
    if inp.UserInputType == Enum.UserInputType.MouseButton1 or inp.UserInputType == Enum.UserInputType.Touch then
        if FlyVerticalInput == -1 then FlyVerticalInput = 0 end
    end
end))

local function StopAdminFly()
    HubState.FeatureStates["Admin_Fly"] = false
    FlyVerticalInput = 0
    FlyPadFrame.Visible = false

    if FlyBodyGyro then
        FlyBodyGyro:Destroy()
        FlyBodyGyro = nil
    end
    if FlyBodyVel then
        FlyBodyVel:Destroy()
        FlyBodyVel = nil
    end

    local char = LocalPlayer.Character
    local hum = char and char:FindFirstChildOfClass("Humanoid")
    if hum then
        hum.PlatformStand = false
        hum:ChangeState(Enum.HumanoidStateType.GettingUp)
    end
end

local function StartAdminFly()
    local char = LocalPlayer.Character
    local hrp = char and char:FindFirstChild("HumanoidRootPart") :: BasePart?
    local hum = char and char:FindFirstChildOfClass("Humanoid")
    if not hrp or not hum then
        return
    end

    StopAdminFly()
    HubState.FeatureStates["Admin_Fly"] = true
    FlyPadFrame.Visible = true
    hum.PlatformStand = true

    local bg = Instance.new("BodyGyro")
    bg.Name = "BimSakSin_FlyGyro"
    bg.P = 9e4
    bg.D = 1200
    bg.MaxTorque = Vector3.new(9e9, 9e9, 9e9)
    bg.CFrame = hrp.CFrame
    bg.Parent = hrp
    FlyBodyGyro = bg

    local bv = Instance.new("BodyVelocity")
    bv.Name = "BimSakSin_FlyVel"
    bv.MaxForce = Vector3.new(9e9, 9e9, 9e9)
    bv.Velocity = Vector3.zero
    bv.Parent = hrp
    FlyBodyVel = bv
end

--// 10F. FITUR 4: UNLIMITED WALKSPEED & JUMPPOWER (+ VELOCITY ASSIST)
local CustomWalkSpeed = 65
local CustomJumpPower = 110

local function ApplyMovementStats()
    if not HubState.Alive or not HubState.FeatureStates["Unlimited_Stats"] then
        return
    end
    local char = LocalPlayer.Character
    local hum = char and char:FindFirstChildOfClass("Humanoid")
    if hum then
        hum.WalkSpeed = CustomWalkSpeed
        hum.UseJumpPower = true
        hum.JumpPower = CustomJumpPower
    end
end

local function ResetMovementStats()
    local char = LocalPlayer.Character
    local hum = char and char:FindFirstChildOfClass("Humanoid")
    if hum then
        hum.WalkSpeed = 16
        hum.JumpPower = 50
    end
end

--// 10G. FITUR 5: MULTI-STAGE SMOOTH CROSS-WORLD TELEPORT & VIEW ENGINE
local SelectedTargetPlayer: Player? = nil
local SpectatingTarget = false

local function SmoothTeleportToCFrame(targetCF: CFrame)
    local char = LocalPlayer.Character
    local myRoot = char and char:FindFirstChild("HumanoidRootPart") :: BasePart?
    local myHum = char and char:FindFirstChildOfClass("Humanoid")
    if not myRoot then
        return
    end

    pcall(function()
        LocalPlayer:RequestStreamAroundAsync(targetCF.Position)
    end)

    if myHum then
        myHum.Sit = false
    end

    for _ = 1, 3 do
        if not HubState.Alive or not myRoot or not myRoot.Parent then break end
        myRoot.AssemblyLinearVelocity = Vector3.zero
        myRoot.AssemblyAngularVelocity = Vector3.zero
        myRoot.CFrame = targetCF
        task.wait(0.05)
    end
end

local function ResolvePlayerTargetCFrame(plr: Player): CFrame?
    local targetChar = plr.Character
    if targetChar then
        local hrp = targetChar:FindFirstChild("HumanoidRootPart") :: BasePart?
        if hrp then
            return hrp.CFrame * CFrame.new(0, 2.2, 3.2)
        end
        local okPivot, pivotCF = pcall(function()
            return targetChar:GetPivot()
        end)
        if okPivot and typeof(pivotCF) == "CFrame" then
            return pivotCF * CFrame.new(0, 2.2, 3.2)
        end
    end
    return nil
end

local function TeleportToSelectedPlayer(plr: Player?)
    if not plr then return end
    local cf = ResolvePlayerTargetCFrame(plr)
    if cf then
        SmoothTeleportToCFrame(cf)
    end
end

local function SetSpectatePlayer(enable: boolean, plr: Player?)
    SpectatingTarget = enable
    local cam = workspace.CurrentCamera
    if not cam then return end

    if enable and plr and plr.Character then
        local targetHum = plr.Character:FindFirstChildOfClass("Humanoid")
        if targetHum then
            cam.CameraSubject = targetHum
            return
        end
    end

    SpectatingTarget = false
    local myChar = LocalPlayer.Character
    local myHum = myChar and myChar:FindFirstChildOfClass("Humanoid")
    if myHum then
        cam.CameraSubject = myHum
    end
end

--// 10H. FITUR 6: AUTO TELEPORT ZONE + TELEPORT KE SETIAP TITIK KUDA DICURI + AUTO RETURN
local SavedOriginCFrame: CFrame? = nil
local DiscoveredZones: { { Name: string, CFrame: CFrame } } = {}
local DiscoveredStealHorses: { { Name: string, Info: string, CFrame: CFrame, Model: Model } } = {}

local function ScanAllMapZones(): { { Name: string, CFrame: CFrame } }
    local results: { { Name: string, CFrame: CFrame } } = {}
    local seen: { [string]: boolean } = {}

    local function PushZone(name: string, cf: CFrame)
        local key = string.lower(name)
        if not seen[key] then
            seen[key] = true
            table.insert(results, { Name = name, CFrame = cf })
        end
    end

    -- 1. Pindai Folder/Model/Part zona, biome, pulau, pasture, ranch, lobby di workspace
    for _, obj in ipairs(workspace:GetDescendants()) do
        if obj:IsA("BasePart") or obj:IsA("Model") or obj:IsA("Folder") then
            local nLower = string.lower(obj.Name)
            local pLower = obj.Parent and string.lower(obj.Parent.Name) or ""
            if string.find(nLower, "zone")
                or string.find(nLower, "biome")
                or string.find(nLower, "pasture")
                or string.find(nLower, "meadow")
                or string.find(nLower, "desert")
                or string.find(nLower, "snow")
                or string.find(nLower, "ice")
                or string.find(nLower, "forest")
                or string.find(nLower, "jungle")
                or string.find(nLower, "volcano")
                or string.find(nLower, "lava")
                or string.find(nLower, "island")
                or string.find(nLower, "sky")
                or string.find(nLower, "celestial")
                or string.find(nLower, "canyon")
                or string.find(nLower, "beach")
                or string.find(nLower, "spawn")
                or string.find(pLower, "zones")
                or string.find(pLower, "biomes")
            then
                if obj:IsA("BasePart") and obj.Size.Magnitude >= 15 then
                    PushZone(obj.Name, CFrame.new(obj.Position + Vector3.new(0, (obj.Size.Y * 0.5) + 4, 0)))
                elseif obj:IsA("Model") then
                    local r = GetModelRootPart(obj)
                    if r then
                        PushZone(obj.Name, CFrame.new(r.Position + Vector3.new(0, 4, 0)))
                    end
                elseif obj:IsA("Folder") then
                    local firstPart = obj:FindFirstChildWhichIsA("BasePart", true)
                    if firstPart then
                        PushZone(obj.Name, CFrame.new(firstPart.Position + Vector3.new(0, (firstPart.Size.Y * 0.5) + 4, 0)))
                    end
                end
            end
        end
    end

    -- 2. Jika nama zona custom belum terdeteksi cukup banyak, kelompokkan area spawn/tanah besar
    if #results < 2 then
        for _, obj in ipairs(workspace:GetChildren()) do
            if (obj:IsA("Model") or obj:IsA("Folder")) and not Players:GetPlayerFromCharacter(obj) then
                local part = obj:FindFirstChildWhichIsA("BasePart", true)
                if part and part.Size.Magnitude > 25 then
                    PushZone("Area: " .. obj.Name, CFrame.new(part.Position + Vector3.new(0, (part.Size.Y * 0.5) + 4, 0)))
                end
            end
        end
    end

    if #results == 0 then
        PushZone("Titik Tengah Map", CFrame.new(0, 25, 0))
    end

    DiscoveredZones = results
    return results
end

local function ScanAllStealableHorseSpots(): { { Name: string, Info: string, CFrame: CFrame, Model: Model } }
    local results: { { Name: string, Info: string, CFrame: CFrame, Model: Model } } = {}
    local myChar = LocalPlayer.Character
    local myRoot = myChar and myChar:FindFirstChild("HumanoidRootPart") :: BasePart?
    local origin = myRoot and myRoot.Position

    for _, desc in ipairs(workspace:GetDescendants()) do
        if desc:IsA("Model") then
            local isHorse, isRare, label = InspectHorseModel(desc)
            if isHorse then
                local r = GetModelRootPart(desc)
                if r then
                    local distStr = origin and (tostring(math.floor((r.Position - origin).Magnitude)) .. "m") or "?m"
                    local tag = isRare and "★ " or ""
                    local locType = (desc.Parent and string.find(string.lower(desc.Parent.Name), "wild")) and "Liar" or "Kandang/Spot"
                    table.insert(results, {
                        Name = tag .. label,
                        Info = string.format("%s%s • %s • %s", tag, label, locType, distStr),
                        CFrame = r.CFrame * CFrame.new(0, 1.8, 2.4),
                        Model = desc,
                    })
                end
            end
        end
    end

    -- Urutkan dari jarak terdekat agar mudah dipilih
    if origin then
        table.sort(results, function(a, b)
            return (a.CFrame.Position - origin).Magnitude < (b.CFrame.Position - origin).Magnitude
        end)
    end

    DiscoveredStealHorses = results
    return results
end

--// 10I. FITUR 7: UNLIMITED AUTO TREADMILL SPEED BOOSTER (SEMUA TINGKAT)
local TreadmillBoostPower = 150

local function DetectTreadmillUnderOrNearPlayer(char: Model, hrp: BasePart, hum: Humanoid): (boolean, BasePart?)
    -- 1. Cek jika duduk/terpasang pada stasiun treadmill
    if hum.SeatPart then
        local sName = string.lower(hum.SeatPart.Name .. " " .. (hum.SeatPart.Parent and hum.SeatPart.Parent.Name or ""))
        if string.find(sName, "treadmill") or string.find(sName, "run") or string.find(sName, "train") or string.find(sName, "speed") then
            return true, hum.SeatPart
        end
    end

    -- 2. Raycast ke bawah kaki karakter
    local rayParams = RaycastParams.new()
    rayParams.FilterDescendantsInstances = { char }
    rayParams.FilterType = Enum.RaycastFilterType.Exclude

    local hit = workspace:Raycast(hrp.Position, Vector3.new(0, -8, 0), rayParams)
    if hit and hit.Instance then
        local inst = hit.Instance
        -- Cek conveyor belt (part yang memiliki AssemblyLinearVelocity dorong ke belakang)
        if inst.AssemblyLinearVelocity.Magnitude > 0.5 then
            return true, inst
        end
        local curr: Instance? = inst
        while curr and curr ~= workspace do
            local nLower = string.lower(curr.Name)
            if string.find(nLower, "treadmill")
                or string.find(nLower, "run")
                or string.find(nLower, "train")
                or string.find(nLower, "speed")
                or string.find(nLower, "track")
                or string.find(nLower, "gym")
                or string.find(nLower, "belt")
                or string.find(nLower, "machine")
            then
                return true, inst
            end
            curr = curr.Parent
        end
    end

    return false, nil
end

--// 10J. FITUR 8: BYPASS / UNLOCK KANDANG PEMAIN LAIN (CANCOLLIDE + CANTOUCH OFF)
local UnlockedCageStates: { [BasePart]: { CanCollide: boolean, CanTouch: boolean, Mod: number } } = {}

local function ApplyCageUnlockBypass()
    if not HubState.FeatureStates["Unlock_Cages"] then
        return
    end
    local char = LocalPlayer.Character
    local myRoot = char and char:FindFirstChild("HumanoidRootPart") :: BasePart?
    local footY = myRoot and (myRoot.Position.Y - 2.6) or -9999

    for _, desc in ipairs(workspace:GetDescendants()) do
        if desc:IsA("BasePart") then
            local nLower = string.lower(desc.Name)
            local pLower = desc.Parent and string.lower(desc.Parent.Name) or ""
            local gpLower = (desc.Parent and desc.Parent.Parent) and string.lower(desc.Parent.Parent.Name) or ""

            local isBarrierName = string.find(nLower, "gate")
                or string.find(nLower, "door")
                or string.find(nLower, "fence")
                or string.find(nLower, "lock")
                or string.find(nLower, "padlock")
                or string.find(nLower, "cage")
                or string.find(nLower, "pen")
                or string.find(nLower, "barrier")
                or string.find(nLower, "shield")
                or string.find(nLower, "laser")
                or string.find(nLower, "forcefield")
                or string.find(nLower, "glass")
                or string.find(pLower, "gate")
                or string.find(pLower, "cage")
                or string.find(pLower, "fence")
                or string.find(pLower, "door")
                or string.find(pLower, "lock")
                or string.find(gpLower, "ranch")
                or string.find(gpLower, "plot")

            -- Pastikan bukan lantai pijakan (jangan hilangkan bagian bawah kaki)
            local isVerticalOrAboveFeet = (desc.Position.Y + (desc.Size.Y * 0.5)) > footY
                and not (desc.Size.X > 18 and desc.Size.Z > 18 and desc.Size.Y < 2.5)

            if isBarrierName and isVerticalOrAboveFeet and (desc.CanCollide or desc.CanTouch) then
                if not UnlockedCageStates[desc] then
                    UnlockedCageStates[desc] = {
                        CanCollide = desc.CanCollide,
                        CanTouch = desc.CanTouch,
                        Mod = desc.LocalTransparencyModifier,
                    }
                end
                desc.CanCollide = false
                desc.CanTouch = false -- Matikan trigger anti-intruder / teleport-out saat masuk kandang terkunci
                if desc.Transparency < 0.45 then
                    desc.LocalTransparencyModifier = 0.45
                end
            end
        elseif desc:IsA("ProximityPrompt") then
            local aLower = string.lower((desc.ActionText or "") .. " " .. (desc.ObjectText or "") .. " " .. desc.Name)
            if string.find(aLower, "lock")
                or string.find(aLower, "gate")
                or string.find(aLower, "open")
                or string.find(aLower, "steal")
                or string.find(aLower, "unlock")
            then
                desc.Enabled = true
                desc.HoldDuration = 0
            end
        end
    end
end

local function RestoreLockedCages()
    for part, orig in pairs(UnlockedCageStates) do
        if part and part.Parent then
            part.CanCollide = orig.CanCollide
            part.CanTouch = orig.CanTouch
            part.LocalTransparencyModifier = orig.Mod
        end
    end
    table.clear(UnlockedCageStates)
end

--// 10K. SUSUN SELURUH KARTU FITUR KE DALAM PANEL MENU (TERSTRUKTUR & INTERAKTIF)

-- [KATEGORI 1: ESP & AUTO RARE]
CreateCategoryHeader("ESP & Auto Rare", 1)

CreateInteractiveToggleCard(
    "ESP Kuda Langka",
    "Nama & jarak RGB doff tanpa banner + highlight tubuh transparan",
    "ESP_RareHorse",
    2,
    function(enabled: boolean)
        if enabled then
            ScanWorkspaceForRareHorses()
        else
            ClearAllRareHorseESP()
        end
    end
)

local AutoGrabCardObj = CreateInteractiveToggleCard(
    "Auto TP & Ambil Kuda Langka",
    "TP restock, ambil kuda & kembali ke posisi asal",
    "AutoGrab_RareHorse",
    3,
    function(enabled: boolean)
        if AutoGrabStatusSubLabel then
            AutoGrabStatusSubLabel.Text = enabled
                and "Aktif • Menunggu restock kuda langka..."
                or "TP restock, ambil kuda & kembali ke posisi asal"
        end
        if enabled then
            for _, desc in ipairs(workspace:GetDescendants()) do
                if desc:IsA("Model") and not ProcessedAutoGrabModels[desc] then
                    local _, isRare, label = InspectHorseModel(desc)
                    if isRare then
                        ExecuteAutoGrabSequence(desc, label)
                        break
                    end
                end
            end
        end
    end
)
AutoGrabStatusSubLabel = AutoGrabCardObj.SubLabel

CreateInteractiveToggleCard(
    "ESP Pemain / Teman",
    "Nama merah doff, jarak kuning doff & avatar merah tanpa batas",
    "ESP_Players",
    4,
    function(enabled: boolean)
        if enabled then
            for _, plr in ipairs(Players:GetPlayers()) do
                if plr ~= LocalPlayer then
                    SetupPlayerESP(plr)
                end
            end
        else
            ClearAllPlayerESP()
        end
    end
)

-- [KATEGORI 2: MOVEMENT & ADMIN FLY]
CreateCategoryHeader("Movement & Admin Fly", 5)

local FlyCard = CreateCustomControlCard("AdminFlyCard", 88, 6)
HubState.FeatureStates["Admin_Fly"] = false

local FlyTitle = Instance.new("TextLabel")
FlyTitle.Size = UDim2.new(1, -74, 0, 20)
FlyTitle.Position = UDim2.fromOffset(12, 7)
FlyTitle.BackgroundTransparency = 1
FlyTitle.Text = "Admin Smooth Analog Fly"
FlyTitle.TextColor3 = Color3.fromRGB(248, 250, 255)
FlyTitle.Font = Enum.Font.GothamSemibold
FlyTitle.TextSize = IsCompactDevice and 12 or 13
FlyTitle.TextXAlignment = Enum.TextXAlignment.Left
FlyTitle.ZIndex = 14
FlyTitle.Parent = FlyCard

local FlySub = Instance.new("TextLabel")
FlySub.Size = UDim2.new(1, -74, 0, 18)
FlySub.Position = UDim2.fromOffset(12, 26)
FlySub.BackgroundTransparency = 1
FlySub.Text = "Fly 3D mengikuti kamera & analog (Kiri-Kanan-Atas-Bawah)"
FlySub.TextColor3 = Color3.fromRGB(178, 184, 196)
FlySub.Font = Enum.Font.Gotham
FlySub.TextSize = IsCompactDevice and 10 or 11
FlySub.TextXAlignment = Enum.TextXAlignment.Left
FlySub.ZIndex = 14
FlySub.Parent = FlyCard

local FlyToggleBtn = Instance.new("TextButton")
FlyToggleBtn.Size = UDim2.fromOffset(54, 24)
FlyToggleBtn.Position = UDim2.new(1, -66, 0, 10)
FlyToggleBtn.Text = "OFF"
StyleLuxuryButton(FlyToggleBtn, Color3.fromRGB(52, 56, 66))
FlyToggleBtn.ZIndex = 15
FlyToggleBtn.Parent = FlyCard

local FlySpeedInput = Instance.new("TextBox")
FlySpeedInput.Size = UDim2.new(0.52, -14, 0, 28)
FlySpeedInput.Position = UDim2.fromOffset(12, 50)
FlySpeedInput.BackgroundColor3 = Color3.fromRGB(14, 16, 22)
FlySpeedInput.BackgroundTransparency = 0.15
FlySpeedInput.PlaceholderText = "Fly Speed (Default: 75)"
FlySpeedInput.Text = "75"
FlySpeedInput.TextColor3 = Color3.fromRGB(240, 244, 255)
FlySpeedInput.Font = Enum.Font.GothamSemibold
FlySpeedInput.TextSize = 11
FlySpeedInput.ClearTextOnFocus = false
FlySpeedInput.ZIndex = 15
FlySpeedInput.Parent = FlyCard
Instance.new("UICorner", FlySpeedInput).CornerRadius = UDim.new(0, 7)

local ApplyFlySpeedBtn = Instance.new("TextButton")
ApplyFlySpeedBtn.Size = UDim2.new(0.48, -14, 0, 28)
ApplyFlySpeedBtn.Position = UDim2.new(0.52, 2, 0, 50)
ApplyFlySpeedBtn.Text = "Set Fly Speed"
StyleLuxuryButton(ApplyFlySpeedBtn, Color3.fromRGB(42, 92, 168))
ApplyFlySpeedBtn.ZIndex = 15
ApplyFlySpeedBtn.Parent = FlyCard

BindConnection(ApplyFlySpeedBtn.MouseButton1Click:Connect(function()
    local num = tonumber(FlySpeedInput.Text)
    if num and num > 0 then
        FlySpeedValue = num
        FlySub.Text = "Kecepatan Fly diatur ke: " .. tostring(FlySpeedValue)
    end
end))

BindConnection(FlyToggleBtn.MouseButton1Click:Connect(function()
    local nextState = not HubState.FeatureStates["Admin_Fly"]
    if nextState then
        StartAdminFly()
        FlyToggleBtn.Text = "ON"
        FlyToggleBtn.BackgroundColor3 = Color3.fromRGB(46, 178, 110)
    else
        StopAdminFly()
        FlyToggleBtn.Text = "OFF"
        FlyToggleBtn.BackgroundColor3 = Color3.fromRGB(52, 56, 66)
    end
end))

-- Kartu Fitur 4: Unlimited WalkSpeed & JumpPower
local MoveCard = CreateCustomControlCard("UnlimitedStatsCard", 94, 7)
HubState.FeatureStates["Unlimited_Stats"] = false

local MoveTitle = Instance.new("TextLabel")
MoveTitle.Size = UDim2.new(1, -74, 0, 20)
MoveTitle.Position = UDim2.fromOffset(12, 7)
MoveTitle.BackgroundTransparency = 1
MoveTitle.Text = "Unlimited WalkSpeed & Jump"
MoveTitle.TextColor3 = Color3.fromRGB(248, 250, 255)
MoveTitle.Font = Enum.Font.GothamSemibold
MoveTitle.TextSize = IsCompactDevice and 12 or 13
MoveTitle.TextXAlignment = Enum.TextXAlignment.Left
MoveTitle.ZIndex = 14
MoveTitle.Parent = MoveCard

local MoveSub = Instance.new("TextLabel")
MoveSub.Size = UDim2.new(1, -74, 0, 18)
MoveSub.Position = UDim2.fromOffset(12, 26)
MoveSub.BackgroundTransparency = 1
MoveSub.Text = "Kecepatan lari & lompat tanpa batas (+ Anti-Reset)"
MoveSub.TextColor3 = Color3.fromRGB(178, 184, 196)
MoveSub.Font = Enum.Font.Gotham
MoveSub.TextSize = IsCompactDevice and 10 or 11
MoveSub.TextXAlignment = Enum.TextXAlignment.Left
MoveSub.ZIndex = 14
MoveSub.Parent = MoveCard

local MoveToggleBtn = Instance.new("TextButton")
MoveToggleBtn.Size = UDim2.fromOffset(54, 24)
MoveToggleBtn.Position = UDim2.new(1, -66, 0, 10)
MoveToggleBtn.Text = "OFF"
StyleLuxuryButton(MoveToggleBtn, Color3.fromRGB(52, 56, 66))
MoveToggleBtn.ZIndex = 15
MoveToggleBtn.Parent = MoveCard

local WsInput = Instance.new("TextBox")
WsInput.Size = UDim2.new(0.34, -10, 0, 28)
WsInput.Position = UDim2.fromOffset(12, 54)
WsInput.BackgroundColor3 = Color3.fromRGB(14, 16, 22)
WsInput.BackgroundTransparency = 0.15
WsInput.PlaceholderText = "Speed"
WsInput.Text = "65"
WsInput.TextColor3 = Color3.fromRGB(240, 244, 255)
WsInput.Font = Enum.Font.GothamSemibold
WsInput.TextSize = 11
WsInput.ClearTextOnFocus = false
WsInput.ZIndex = 15
WsInput.Parent = MoveCard
Instance.new("UICorner", WsInput).CornerRadius = UDim.new(0, 7)

local JpInput = Instance.new("TextBox")
JpInput.Size = UDim2.new(0.34, -10, 0, 28)
JpInput.Position = UDim2.new(0.34, 6, 0, 54)
JpInput.BackgroundColor3 = Color3.fromRGB(14, 16, 22)
JpInput.BackgroundTransparency = 0.15
JpInput.PlaceholderText = "Jump"
JpInput.Text = "110"
JpInput.TextColor3 = Color3.fromRGB(240, 244, 255)
JpInput.Font = Enum.Font.GothamSemibold
JpInput.TextSize = 11
JpInput.ClearTextOnFocus = false
JpInput.ZIndex = 15
JpInput.Parent = MoveCard
Instance.new("UICorner", JpInput).CornerRadius = UDim.new(0, 7)

local ApplyStatsBtn = Instance.new("TextButton")
ApplyStatsBtn.Size = UDim2.new(0.32, -12, 0, 28)
ApplyStatsBtn.Position = UDim2.new(0.68, 2, 0, 54)
ApplyStatsBtn.Text = "Terapkan"
StyleLuxuryButton(ApplyStatsBtn, Color3.fromRGB(42, 92, 168))
ApplyStatsBtn.ZIndex = 15
ApplyStatsBtn.Parent = MoveCard

BindConnection(ApplyStatsBtn.MouseButton1Click:Connect(function()
    local ws = tonumber(WsInput.Text)
    local jp = tonumber(JpInput.Text)
    if ws and ws >= 0 then CustomWalkSpeed = ws end
    if jp and jp >= 0 then CustomJumpPower = jp end
    MoveSub.Text = string.format("Speed: %s | Jump: %s", tostring(CustomWalkSpeed), tostring(CustomJumpPower))
    if HubState.FeatureStates["Unlimited_Stats"] then
        ApplyMovementStats()
    end
end))

BindConnection(MoveToggleBtn.MouseButton1Click:Connect(function()
    local nextState = not HubState.FeatureStates["Unlimited_Stats"]
    HubState.FeatureStates["Unlimited_Stats"] = nextState
    if nextState then
        local ws = tonumber(WsInput.Text)
        local jp = tonumber(JpInput.Text)
        if ws and ws >= 0 then CustomWalkSpeed = ws end
        if jp and jp >= 0 then CustomJumpPower = jp end
        ApplyMovementStats()
        MoveToggleBtn.Text = "ON"
        MoveToggleBtn.BackgroundColor3 = Color3.fromRGB(46, 178, 110)
    else
        ResetMovementStats()
        MoveToggleBtn.Text = "OFF"
        MoveToggleBtn.BackgroundColor3 = Color3.fromRGB(52, 56, 66)
    end
end))

-- [KATEGORI 3: TELEPORT & WORLD NAVIGATION]
CreateCategoryHeader("Teleport & World Navigation", 8)

-- Kartu Fitur 5: Interactive Player / Friend Teleport & View
local PlayerTpCard = CreateCustomControlCard("PlayerTpViewCard", 156, 9)

local PlrTpTitle = Instance.new("TextLabel")
PlrTpTitle.Size = UDim2.new(1, -86, 0, 20)
PlrTpTitle.Position = UDim2.fromOffset(12, 7)
PlrTpTitle.BackgroundTransparency = 1
PlrTpTitle.Text = "Teleport & View Pemain / Teman"
PlrTpTitle.TextColor3 = Color3.fromRGB(248, 250, 255)
PlrTpTitle.Font = Enum.Font.GothamSemibold
PlrTpTitle.TextSize = IsCompactDevice and 12 or 13
PlrTpTitle.TextXAlignment = Enum.TextXAlignment.Left
PlrTpTitle.ZIndex = 14
PlrTpTitle.Parent = PlayerTpCard

local RefreshPlrBtn = Instance.new("TextButton")
RefreshPlrBtn.Size = UDim2.fromOffset(66, 22)
RefreshPlrBtn.Position = UDim2.new(1, -78, 0, 7)
RefreshPlrBtn.Text = "Refresh"
StyleLuxuryButton(RefreshPlrBtn, Color3.fromRGB(45, 52, 66))
RefreshPlrBtn.ZIndex = 15
RefreshPlrBtn.Parent = PlayerTpCard

local SelectedPlrStatus = Instance.new("TextLabel")
SelectedPlrStatus.Size = UDim2.new(1, -24, 0, 16)
SelectedPlrStatus.Position = UDim2.fromOffset(12, 27)
SelectedPlrStatus.BackgroundTransparency = 1
SelectedPlrStatus.Text = "Target terpilih: Belum dipilih"
SelectedPlrStatus.TextColor3 = Color3.fromRGB(168, 210, 255)
SelectedPlrStatus.Font = Enum.Font.Gotham
SelectedPlrStatus.TextSize = 11
SelectedPlrStatus.TextXAlignment = Enum.TextXAlignment.Left
SelectedPlrStatus.ZIndex = 14
SelectedPlrStatus.Parent = PlayerTpCard

local PlayerListScroll = Instance.new("ScrollingFrame")
PlayerListScroll.Size = UDim2.new(1, -24, 0, 68)
PlayerListScroll.Position = UDim2.fromOffset(12, 46)
PlayerListScroll.BackgroundColor3 = Color3.fromRGB(12, 14, 18)
PlayerListScroll.BackgroundTransparency = 0.28
PlayerListScroll.BorderSizePixel = 0
PlayerListScroll.ScrollBarThickness = 3
PlayerListScroll.CanvasSize = UDim2.fromOffset(0, 0)
PlayerListScroll.AutomaticCanvasSize = Enum.AutomaticSize.Y
PlayerListScroll.ZIndex = 14
PlayerListScroll.Parent = PlayerTpCard
Instance.new("UICorner", PlayerListScroll).CornerRadius = UDim.new(0, 7)

local PlrListLayout = Instance.new("UIListLayout")
PlrListLayout.Padding = UDim.new(0, 3)
PlrListLayout.Parent = PlayerListScroll

local PlrListPad = Instance.new("UIPadding")
PlrListPad.PaddingTop = UDim.new(0, 3)
PlrListPad.PaddingBottom = UDim.new(0, 3)
PlrListPad.PaddingLeft = UDim.new(0, 4)
PlrListPad.PaddingRight = UDim.new(0, 4)
PlrListPad.Parent = PlayerListScroll

local TpToPlrBtn = Instance.new("TextButton")
TpToPlrBtn.Size = UDim2.new(0.5, -15, 0, 26)
TpToPlrBtn.Position = UDim2.fromOffset(12, 120)
TpToPlrBtn.Text = "Teleport Halus"
StyleLuxuryButton(TpToPlrBtn, Color3.fromRGB(42, 118, 175))
TpToPlrBtn.ZIndex = 15
TpToPlrBtn.Parent = PlayerTpCard

local ViewPlrBtn = Instance.new("TextButton")
ViewPlrBtn.Size = UDim2.new(0.5, -15, 0, 26)
ViewPlrBtn.Position = UDim2.new(0.5, 3, 0, 120)
ViewPlrBtn.Text = "View: OFF"
StyleLuxuryButton(ViewPlrBtn, Color3.fromRGB(52, 56, 66))
ViewPlrBtn.ZIndex = 15
ViewPlrBtn.Parent = PlayerTpCard

local function RebuildPlayerSelectorList()
    for _, child in ipairs(PlayerListScroll:GetChildren()) do
        if child:IsA("TextButton") then
            child:Destroy()
        end
    end

    local myChar = LocalPlayer.Character
    local myRoot = myChar and myChar:FindFirstChild("HumanoidRootPart") :: BasePart?
    local origin = myRoot and myRoot.Position

    local count = 0
    for _, plr in ipairs(Players:GetPlayers()) do
        if plr ~= LocalPlayer then
            count += 1
            local distText = "Jauh/Sub-World"
            local tRoot = plr.Character and plr.Character:FindFirstChild("HumanoidRootPart") :: BasePart?
            if origin and tRoot then
                distText = tostring(math.floor((tRoot.Position - origin).Magnitude)) .. "m"
            end

            local itemBtn = Instance.new("TextButton")
            itemBtn.Size = UDim2.new(1, -4, 0, 22)
            itemBtn.Text = string.format("  %s (@%s) [%s]", plr.DisplayName, plr.Name, distText)
            itemBtn.TextXAlignment = Enum.TextXAlignment.Left
            StyleLuxuryButton(
                itemBtn,
                (SelectedTargetPlayer == plr) and Color3.fromRGB(46, 128, 92) or Color3.fromRGB(28, 32, 40)
            )
            itemBtn.TextSize = 11
            itemBtn.ZIndex = 15
            itemBtn.Parent = PlayerListScroll

            BindConnection(itemBtn.MouseButton1Click:Connect(function()
                SelectedTargetPlayer = plr
                SelectedPlrStatus.Text = "Target terpilih: " .. plr.DisplayName .. " (@" .. plr.Name .. ")"
                if SpectatingTarget then
                    SetSpectatePlayer(true, plr)
                end
                RebuildPlayerSelectorList()
            end))
        end
    end

    if count == 0 then
        SelectedPlrStatus.Text = "Target terpilih: Belum ada pemain lain"
    end
end

BindConnection(RefreshPlrBtn.MouseButton1Click:Connect(RebuildPlayerSelectorList))

BindConnection(TpToPlrBtn.MouseButton1Click:Connect(function()
    if SelectedTargetPlayer and SelectedTargetPlayer.Parent then
        TeleportToSelectedPlayer(SelectedTargetPlayer)
    else
        RebuildPlayerSelectorList()
    end
end))

BindConnection(ViewPlrBtn.MouseButton1Click:Connect(function()
    if not SpectatingTarget then
        if SelectedTargetPlayer and SelectedTargetPlayer.Parent then
            SetSpectatePlayer(true, SelectedTargetPlayer)
            ViewPlrBtn.Text = "View: ON"
            ViewPlrBtn.BackgroundColor3 = Color3.fromRGB(46, 178, 110)
        end
    else
        SetSpectatePlayer(false, nil)
        ViewPlrBtn.Text = "View: OFF"
        ViewPlrBtn.BackgroundColor3 = Color3.fromRGB(52, 56, 66)
    end
end))

-- Kartu Fitur 6: Auto Teleport Zone & Teleport ke Setiap Titik Kuda yang Ingin Dicuri + Auto Return
local ZoneAndStealCard = CreateCustomControlCard("ZoneAndStealHorseCard", 214, 10)
HubState.FeatureStates["Auto_Teleport_Zone"] = false

local ZoneMainTitle = Instance.new("TextLabel")
ZoneMainTitle.Size = UDim2.new(1, -86, 0, 20)
ZoneMainTitle.Position = UDim2.fromOffset(12, 7)
ZoneMainTitle.BackgroundTransparency = 1
ZoneMainTitle.Text = "Auto TP Zone & Titik Kuda Dicuri"
ZoneMainTitle.TextColor3 = Color3.fromRGB(248, 250, 255)
ZoneMainTitle.Font = Enum.Font.GothamSemibold
ZoneMainTitle.TextSize = IsCompactDevice and 12 or 13
ZoneMainTitle.TextXAlignment = Enum.TextXAlignment.Left
ZoneMainTitle.ZIndex = 14
ZoneMainTitle.Parent = ZoneAndStealCard

local ScanSpotsBtn = Instance.new("TextButton")
ScanSpotsBtn.Size = UDim2.fromOffset(66, 22)
ScanSpotsBtn.Position = UDim2.new(1, -78, 0, 7)
ScanSpotsBtn.Text = "Scan"
StyleLuxuryButton(ScanSpotsBtn, Color3.fromRGB(45, 52, 66))
ScanSpotsBtn.ZIndex = 15
ScanSpotsBtn.Parent = ZoneAndStealCard

-- Tab Switcher: [Zona Map] vs [Titik Kuda Dicuri]
local TabZonesBtn = Instance.new("TextButton")
TabZonesBtn.Size = UDim2.new(0.5, -15, 0, 24)
TabZonesBtn.Position = UDim2.fromOffset(12, 31)
TabZonesBtn.Text = "Zona Map (0)"
StyleLuxuryButton(TabZonesBtn, Color3.fromRGB(42, 92, 168))
TabZonesBtn.ZIndex = 15
TabZonesBtn.Parent = ZoneAndStealCard

local TabHorsesBtn = Instance.new("TextButton")
TabHorsesBtn.Size = UDim2.new(0.5, -15, 0, 24)
TabHorsesBtn.Position = UDim2.new(0.5, 3, 0, 31)
TabHorsesBtn.Text = "Titik Kuda Dicuri (0)"
StyleLuxuryButton(TabHorsesBtn, Color3.fromRGB(32, 36, 46))
TabHorsesBtn.ZIndex = 15
TabHorsesBtn.Parent = ZoneAndStealCard

local SpotListScroll = Instance.new("ScrollingFrame")
SpotListScroll.Size = UDim2.new(1, -24, 0, 84)
SpotListScroll.Position = UDim2.fromOffset(12, 60)
SpotListScroll.BackgroundColor3 = Color3.fromRGB(12, 14, 18)
SpotListScroll.BackgroundTransparency = 0.28
SpotListScroll.BorderSizePixel = 0
SpotListScroll.ScrollBarThickness = 3
SpotListScroll.CanvasSize = UDim2.fromOffset(0, 0)
SpotListScroll.AutomaticCanvasSize = Enum.AutomaticSize.Y
SpotListScroll.ZIndex = 14
SpotListScroll.Parent = ZoneAndStealCard
Instance.new("UICorner", SpotListScroll).CornerRadius = UDim.new(0, 7)

local SpotListLayout = Instance.new("UIListLayout")
SpotListLayout.Padding = UDim.new(0, 3)
SpotListLayout.Parent = SpotListScroll

local SpotListPad = Instance.new("UIPadding")
SpotListPad.PaddingTop = UDim.new(0, 3)
SpotListPad.PaddingBottom = UDim.new(0, 3)
SpotListPad.PaddingLeft = UDim.new(0, 4)
SpotListPad.PaddingRight = UDim.new(0, 4)
SpotListPad.Parent = SpotListScroll

local SpotStatusLabel = Instance.new("TextLabel")
SpotStatusLabel.Size = UDim2.new(1, -24, 0, 16)
SpotStatusLabel.Position = UDim2.fromOffset(12, 148)
SpotStatusLabel.BackgroundTransparency = 1
SpotStatusLabel.Text = "Klik item di atas untuk TP (titik awal otomatis tersimpan)"
SpotStatusLabel.TextColor3 = Color3.fromRGB(178, 184, 196)
SpotStatusLabel.Font = Enum.Font.Gotham
SpotStatusLabel.TextSize = 10
SpotStatusLabel.TextXAlignment = Enum.TextXAlignment.Left
SpotStatusLabel.ZIndex = 14
SpotStatusLabel.Parent = ZoneAndStealCard

-- Baris Bawah: [Auto TP Zone: OFF] dan [Balik ke Titik Awal]
local AutoZoneLoopBtn = Instance.new("TextButton")
AutoZoneLoopBtn.Size = UDim2.new(0.5, -15, 0, 28)
AutoZoneLoopBtn.Position = UDim2.fromOffset(12, 174)
AutoZoneLoopBtn.Text = "Auto TP Zone: OFF"
StyleLuxuryButton(AutoZoneLoopBtn, Color3.fromRGB(48, 54, 66))
AutoZoneLoopBtn.ZIndex = 15
AutoZoneLoopBtn.Parent = ZoneAndStealCard

local ReturnOriginBtn = Instance.new("TextButton")
ReturnOriginBtn.Size = UDim2.new(0.5, -15, 0, 28)
ReturnOriginBtn.Position = UDim2.new(0.5, 3, 0, 174)
ReturnOriginBtn.Text = "Balik Titik Awal"
StyleLuxuryButton(ReturnOriginBtn, Color3.fromRGB(168, 112, 42))
ReturnOriginBtn.ZIndex = 15
ReturnOriginBtn.Parent = ZoneAndStealCard

local ActiveSpotTab = "ZONES" -- "ZONES" atau "HORSES"

local function SaveCurrentStandingOrigin()
    local char = LocalPlayer.Character
    local myRoot = char and char:FindFirstChild("HumanoidRootPart") :: BasePart?
    if myRoot then
        SavedOriginCFrame = myRoot.CFrame
        ReturnOriginBtn.Text = "Balik Titik Awal (Tersimpan)"
    end
end

local function PopulateSpotListUI()
    for _, child in ipairs(SpotListScroll:GetChildren()) do
        if child:IsA("TextButton") then
            child:Destroy()
        end
    end

    TabZonesBtn.Text = string.format("Zona Map (%d)", #DiscoveredZones)
    TabHorsesBtn.Text = string.format("Titik Kuda Dicuri (%d)", #DiscoveredStealHorses)

    TabZonesBtn.BackgroundColor3 = (ActiveSpotTab == "ZONES") and Color3.fromRGB(42, 92, 168) or Color3.fromRGB(32, 36, 46)
    TabHorsesBtn.BackgroundColor3 = (ActiveSpotTab == "HORSES") and Color3.fromRGB(156, 68, 88) or Color3.fromRGB(32, 36, 46)

    if ActiveSpotTab == "ZONES" then
        for idx, z in ipairs(DiscoveredZones) do
            local btn = Instance.new("TextButton")
            btn.Size = UDim2.new(1, -4, 0, 23)
            btn.Text = string.format("  [%d] %s  →  TP", idx, z.Name)
            btn.TextXAlignment = Enum.TextXAlignment.Left
            StyleLuxuryButton(btn, Color3.fromRGB(28, 34, 44))
            btn.TextSize = 11
            btn.ZIndex = 15
            btn.Parent = SpotListScroll

            BindConnection(btn.MouseButton1Click:Connect(function()
                SaveCurrentStandingOrigin()
                SmoothTeleportToCFrame(z.CFrame)
                SpotStatusLabel.Text = "Tiba di Zona: " .. z.Name
                SpotStatusLabel.TextColor3 = Color3.fromRGB(115, 235, 165)
            end))
        end
    else
        for idx, h in ipairs(DiscoveredStealHorses) do
            local btn = Instance.new("TextButton")
            btn.Size = UDim2.new(1, -4, 0, 23)
            btn.Text = string.format("  %d. %s", idx, h.Info)
            btn.TextXAlignment = Enum.TextXAlignment.Left
            StyleLuxuryButton(btn, Color3.fromRGB(38, 28, 36))
            btn.TextSize = 11
            btn.ZIndex = 15
            btn.Parent = SpotListScroll

            BindConnection(btn.MouseButton1Click:Connect(function()
                SaveCurrentStandingOrigin()
                local targetCF = h.CFrame
                if h.Model and h.Model:IsDescendantOf(workspace) then
                    local freshRoot = GetModelRootPart(h.Model)
                    if freshRoot then
                        targetCF = freshRoot.CFrame * CFrame.new(0, 1.5, 2.2)
                    end
                end
                SmoothTeleportToCFrame(targetCF)
                SpotStatusLabel.Text = "TP ke Kuda: " .. h.Name .. " (Tekan Balik Titik Awal setelah ambil)"
                SpotStatusLabel.TextColor3 = Color3.fromRGB(115, 235, 165)
            end))
        end
    end
end

local function RefreshAllZonesAndHorses()
    ScanAllMapZones()
    ScanAllStealableHorseSpots()
    PopulateSpotListUI()
end

BindConnection(ScanSpotsBtn.MouseButton1Click:Connect(RefreshAllZonesAndHorses))

BindConnection(TabZonesBtn.MouseButton1Click:Connect(function()
    ActiveSpotTab = "ZONES"
    if #DiscoveredZones == 0 then ScanAllMapZones() end
    PopulateSpotListUI()
end))

BindConnection(TabHorsesBtn.MouseButton1Click:Connect(function()
    ActiveSpotTab = "HORSES"
    ScanAllStealableHorseSpots()
    PopulateSpotListUI()
end))

BindConnection(AutoZoneLoopBtn.MouseButton1Click:Connect(function()
    local nextState = not HubState.FeatureStates["Auto_Teleport_Zone"]
    HubState.FeatureStates["Auto_Teleport_Zone"] = nextState
    if nextState then
        SaveCurrentStandingOrigin()
        if #DiscoveredZones == 0 then ScanAllMapZones() end
        AutoZoneLoopBtn.Text = "Auto TP Zone: ON"
        AutoZoneLoopBtn.BackgroundColor3 = Color3.fromRGB(46, 178, 110)
        SpotStatusLabel.Text = "Auto TP Zone berjalan keliling setiap zona..."
        SpotStatusLabel.TextColor3 = Color3.fromRGB(115, 235, 165)
    else
        AutoZoneLoopBtn.Text = "Auto TP Zone: OFF"
        AutoZoneLoopBtn.BackgroundColor3 = Color3.fromRGB(48, 54, 66)
        SpotStatusLabel.Text = "Auto TP Zone dimatikan."
        SpotStatusLabel.TextColor3 = Color3.fromRGB(178, 184, 196)
    end
end))

BindConnection(ReturnOriginBtn.MouseButton1Click:Connect(function()
    if SavedOriginCFrame then
        HubState.FeatureStates["Auto_Teleport_Zone"] = false
        AutoZoneLoopBtn.Text = "Auto TP Zone: OFF"
        AutoZoneLoopBtn.BackgroundColor3 = Color3.fromRGB(48, 54, 66)
        SmoothTeleportToCFrame(SavedOriginCFrame)
        SpotStatusLabel.Text = "Berhasil kembali ke titik berdiri awal!"
        SpotStatusLabel.TextColor3 = Color3.fromRGB(245, 210, 110)
        ReturnOriginBtn.Text = "Balik Titik Awal"
    else
        SpotStatusLabel.Text = "Belum ada titik awal tersimpan."
    end
end))

-- [KATEGORI 4: AUTOMATION & RANCH BYPASS]
CreateCategoryHeader("Automation & Ranch Bypass", 11)

-- Kartu Fitur 7: Auto Treadmill Speed Booster Unlimited
local TreadmillCard = CreateCustomControlCard("AutoTreadmillCard", 88, 12)
HubState.FeatureStates["Auto_Treadmill"] = false

local TreadTitle = Instance.new("TextLabel")
TreadTitle.Size = UDim2.new(1, -74, 0, 20)
TreadTitle.Position = UDim2.fromOffset(12, 7)
TreadTitle.BackgroundTransparency = 1
TreadTitle.Text = "Auto Treadmill Speed (Unlimited)"
TreadTitle.TextColor3 = Color3.fromRGB(248, 250, 255)
TreadTitle.Font = Enum.Font.GothamSemibold
TreadTitle.TextSize = IsCompactDevice and 12 or 13
TreadTitle.TextXAlignment = Enum.TextXAlignment.Left
TreadTitle.ZIndex = 14
TreadTitle.Parent = TreadmillCard

local TreadSub = Instance.new("TextLabel")
TreadSub.Size = UDim2.new(1, -74, 0, 18)
TreadSub.Position = UDim2.fromOffset(12, 26)
TreadSub.BackgroundTransparency = 1
TreadSub.Text = "Boost lari cepat di semua tingkat treadmill tanpa limit"
TreadSub.TextColor3 = Color3.fromRGB(178, 184, 196)
TreadSub.Font = Enum.Font.Gotham
TreadSub.TextSize = IsCompactDevice and 10 or 11
TreadSub.TextXAlignment = Enum.TextXAlignment.Left
TreadSub.ZIndex = 14
TreadSub.Parent = TreadmillCard

local TreadToggleBtn = Instance.new("TextButton")
TreadToggleBtn.Size = UDim2.fromOffset(54, 24)
TreadToggleBtn.Position = UDim2.new(1, -66, 0, 10)
TreadToggleBtn.Text = "OFF"
StyleLuxuryButton(TreadToggleBtn, Color3.fromRGB(52, 56, 66))
TreadToggleBtn.ZIndex = 15
TreadToggleBtn.Parent = TreadmillCard

local TreadSpeedInput = Instance.new("TextBox")
TreadSpeedInput.Size = UDim2.new(0.52, -14, 0, 28)
TreadSpeedInput.Position = UDim2.fromOffset(12, 50)
TreadSpeedInput.BackgroundColor3 = Color3.fromRGB(14, 16, 22)
TreadSpeedInput.BackgroundTransparency = 0.15
TreadSpeedInput.PlaceholderText = "Treadmill Speed (150)"
TreadSpeedInput.Text = "150"
TreadSpeedInput.TextColor3 = Color3.fromRGB(240, 244, 255)
TreadSpeedInput.Font = Enum.Font.GothamSemibold
TreadSpeedInput.TextSize = 11
TreadSpeedInput.ClearTextOnFocus = false
TreadSpeedInput.ZIndex = 15
TreadSpeedInput.Parent = TreadmillCard
Instance.new("UICorner", TreadSpeedInput).CornerRadius = UDim.new(0, 7)

local SetTreadBtn = Instance.new("TextButton")
SetTreadBtn.Size = UDim2.new(0.48, -14, 0, 28)
SetTreadBtn.Position = UDim2.new(0.52, 2, 0, 50)
SetTreadBtn.Text = "Set Treadmill Speed"
StyleLuxuryButton(SetTreadBtn, Color3.fromRGB(42, 92, 168))
SetTreadBtn.ZIndex = 15
SetTreadBtn.Parent = TreadmillCard

BindConnection(SetTreadBtn.MouseButton1Click:Connect(function()
    local val = tonumber(TreadSpeedInput.Text)
    if val and val > 0 then
        TreadmillBoostPower = val
        TreadSub.Text = "Treadmill Boost Speed: " .. tostring(TreadmillBoostPower)
    end
end))

BindConnection(TreadToggleBtn.MouseButton1Click:Connect(function()
    local nextState = not HubState.FeatureStates["Auto_Treadmill"]
    HubState.FeatureStates["Auto_Treadmill"] = nextState
    if nextState then
        local val = tonumber(TreadSpeedInput.Text)
        if val and val > 0 then TreadmillBoostPower = val end
        TreadToggleBtn.Text = "ON"
        TreadToggleBtn.BackgroundColor3 = Color3.fromRGB(46, 178, 110)
    else
        TreadToggleBtn.Text = "OFF"
        TreadToggleBtn.BackgroundColor3 = Color3.fromRGB(52, 56, 66)
        ResetMovementStats()
    end
end))

-- Kartu Fitur 8A: Auto Catch Wild Horse
CreateInteractiveToggleCard(
    "Auto Catch Wild Horse",
    "Otomatis tangkap & tarik kuda liar/curian di sekitar karakter",
    "Auto_Catch",
    13,
    function(enabled: boolean)
        -- Dijalankan oleh background worker
    end
)

-- Kartu Fitur 8B: Bypass / Masuk Kandang Terkunci
CreateInteractiveToggleCard(
    "Bypass / Masuk Kandang Terkunci",
    "Tembus gerbang & matikan trigger gembok kandang pemain lain",
    "Unlock_Cages",
    14,
    function(enabled: boolean)
        if enabled then
            ApplyCageUnlockBypass()
        else
            RestoreLockedCages()
        end
    end
)

-- [KATEGORI 5: INFORMASI KOMUNITAS & DUKUNGAN DEVELOPER]
CreateCategoryHeader("Komunitas & Dukungan Dev", 15)

local InfoCard = CreateCustomControlCard("CommunityInfoCard", 136, 16)

local InfoBannerText = Instance.new("TextLabel")
InfoBannerText.Size = UDim2.new(1, -24, 0, 34)
InfoBannerText.Position = UDim2.fromOffset(12, 8)
InfoBannerText.BackgroundTransparency = 1
InfoBannerText.Text = "Jangan lupa gabung komunitas resmi kita & beri dukungan dev script biar semangat ke linktr.ee donasi 😁"
InfoBannerText.TextColor3 = Color3.fromRGB(242, 245, 255)
InfoBannerText.Font = Enum.Font.GothamSemibold
InfoBannerText.TextSize = IsCompactDevice and 10 or 11
InfoBannerText.TextWrapped = true
InfoBannerText.TextXAlignment = Enum.TextXAlignment.Left
InfoBannerText.ZIndex = 14
InfoBannerText.Parent = InfoCard

local CopyStatusLbl = Instance.new("TextLabel")
CopyStatusLbl.Size = UDim2.new(1, -24, 0, 16)
CopyStatusLbl.Position = UDim2.fromOffset(12, 43)
CopyStatusLbl.BackgroundTransparency = 1
CopyStatusLbl.Text = "Klik tombol di bawah untuk menyalin tautan resmi:"
CopyStatusLbl.TextColor3 = Color3.fromRGB(168, 210, 255)
CopyStatusLbl.Font = Enum.Font.Gotham
CopyStatusLbl.TextSize = IsCompactDevice and 10 or 11
CopyStatusLbl.TextXAlignment = Enum.TextXAlignment.Left
CopyStatusLbl.ZIndex = 14
CopyStatusLbl.Parent = InfoCard

local function CopyLinkToClipboard(labelName: string, url: string)
    local copied = false
    pcall(function()
        if type(setclipboard) == "function" then
            setclipboard(url)
            copied = true
        elseif type(toclipboard) == "function" then
            toclipboard(url)
            copied = true
        end
    end)
    if copied then
        CopyStatusLbl.Text = "Tersalin (" .. labelName .. "): " .. url
        CopyStatusLbl.TextColor3 = Color3.fromRGB(115, 235, 165)
    else
        CopyStatusLbl.Text = labelName .. ": " .. url
        CopyStatusLbl.TextColor3 = Color3.fromRGB(245, 210, 110)
    end
end

local DiscordBtn = Instance.new("TextButton")
DiscordBtn.Size = UDim2.new(0.49, -13, 0, 28)
DiscordBtn.Position = UDim2.fromOffset(12, 64)
DiscordBtn.Text = "Discord Resmi"
StyleLuxuryButton(DiscordBtn, Color3.fromRGB(88, 101, 242))
DiscordBtn.ZIndex = 15
DiscordBtn.Parent = InfoCard

local TelegramBtn = Instance.new("TextButton")
TelegramBtn.Size = UDim2.new(0.49, -13, 0, 28)
TelegramBtn.Position = UDim2.new(0.51, 1, 0, 64)
TelegramBtn.Text = "Telegram WiisShop"
StyleLuxuryButton(TelegramBtn, Color3.fromRGB(36, 148, 212))
TelegramBtn.ZIndex = 15
TelegramBtn.Parent = InfoCard

local DonateBtn = Instance.new("TextButton")
DonateBtn.Size = UDim2.new(1, -24, 0, 30)
DonateBtn.Position = UDim2.fromOffset(12, 98)
DonateBtn.Text = "Linktr.ee Donasi Dev (BimSakSin)"
StyleLuxuryButton(DonateBtn, Color3.fromRGB(46, 168, 108))
DonateBtn.ZIndex = 15
DonateBtn.Parent = InfoCard

BindConnection(DiscordBtn.MouseButton1Click:Connect(function()
    CopyLinkToClipboard("Discord", "https://discord.gg/YwMCBq22f2")
end))
BindConnection(TelegramBtn.MouseButton1Click:Connect(function()
    CopyLinkToClipboard("Telegram", "https://t.me/wiisshop")
end))
BindConnection(DonateBtn.MouseButton1Click:Connect(function()
    CopyLinkToClipboard("Donasi Dev", "https://linktr.ee/bimsaksin")
end))

--// 10L. EVENT LISTENERS & BACKGROUND WORKERS
BindConnection(Players.PlayerAdded:Connect(function(plr: Player)
    if HubState.Alive then
        if HubState.FeatureStates["ESP_Players"] then
            SetupPlayerESP(plr)
        end
        RebuildPlayerSelectorList()
    end
end))

BindConnection(Players.PlayerRemoving:Connect(function(plr: Player)
    RemovePlayerESP(plr)
    if SelectedTargetPlayer == plr then
        SelectedTargetPlayer = nil
        SelectedPlrStatus.Text = "Target terpilih: Pemain keluar server"
        if SpectatingTarget then
            SetSpectatePlayer(false, nil)
            ViewPlrBtn.Text = "View: OFF"
            ViewPlrBtn.BackgroundColor3 = Color3.fromRGB(52, 56, 66)
        end
    end
    RebuildPlayerSelectorList()
end))

BindConnection(LocalPlayer.CharacterAdded:Connect(function()
    task.wait(0.25)
    if not HubState.Alive then return end
    if HubState.FeatureStates["Unlimited_Stats"] then
        ApplyMovementStats()
    end
    if HubState.FeatureStates["Admin_Fly"] then
        StartAdminFly()
    end
end))

-- Worker 1: Auto Teleport Zone Loop
task.spawn(function()
    local zoneCycleIdx = 1
    while HubState.Alive do
        if HubState.FeatureStates["Auto_Teleport_Zone"] then
            if #DiscoveredZones == 0 then
                pcall(ScanAllMapZones)
            end
            if #DiscoveredZones > 0 then
                if zoneCycleIdx > #DiscoveredZones then
                    zoneCycleIdx = 1
                end
                local targetZone = DiscoveredZones[zoneCycleIdx]
                if targetZone then
                    SpotStatusLabel.Text = string.format("Auto Zone (%d/%d): %s", zoneCycleIdx, #DiscoveredZones, targetZone.Name)
                    SmoothTeleportToCFrame(targetZone.CFrame)
                end
                zoneCycleIdx += 1
            end
            task.wait(2.2)
        else
            task.wait(0.35)
        end
    end
end)

-- Worker 2: Scan ESP Kuda, Auto Catch & Cage Bypass
task.spawn(function()
    while HubState.Alive do
        if HubState.FeatureStates["ESP_RareHorse"] then
            pcall(ScanWorkspaceForRareHorses)
        end

        if HubState.FeatureStates["Unlock_Cages"] then
            pcall(ApplyCageUnlockBypass)
        end

        if HubState.FeatureStates["Auto_Catch"] then
            pcall(function()
                local char = LocalPlayer.Character
                local myRoot = char and char:FindFirstChild("HumanoidRootPart") :: BasePart?
                if not myRoot then return end

                for _, desc in ipairs(workspace:GetDescendants()) do
                    if desc:IsA("Model") then
                        local isHorse, _, _ = InspectHorseModel(desc)
                        if isHorse then
                            local r = GetModelRootPart(desc)
                            if r and (r.Position - myRoot.Position).Magnitude <= 50 then
                                TriggerInteractOnHorse(desc, r)
                            end
                        end
                    end
                end
            end)
        end

        task.wait(0.3)
    end
end)

-- Inisialisasi daftar awal pemain & zona secara non-blocking
task.defer(function()
    if HubState.Alive then
        RebuildPlayerSelectorList()
        RefreshAllZonesAndHorses()
    end
end)

RegisterFeatureCleanup("AllESPAndAutoFeatures", function()
    ClearAllRareHorseESP()
    ClearAllPlayerESP()
    StopAdminFly()
    ResetMovementStats()
    SetSpectatePlayer(false, nil)
    RestoreLockedCages()
    AutoGrabBusy = false
end)

--// 11. INTERACTION LOGIC (TOGGLE, MINIMIZE "-", CLOSE "X" FULL CLEANUP)
local function SetPanelOpen(open: boolean)
    if not HubState.Alive then return end
    HubState.PanelVisible = open

    if open then
        MainPanel.Visible = true
        local targetHeight = HubState.Minimized and 42 or CurrentPanelHeight
        MainPanel.Size = UDim2.fromOffset(CurrentPanelWidth, math.max(36, targetHeight - 14))
        TweenService:Create(
            MainPanel,
            TweenInfo.new(0.22, Enum.EasingStyle.Quart, Enum.EasingDirection.Out),
            { Size = UDim2.fromOffset(CurrentPanelWidth, targetHeight) }
        ):Play()
        if not HubState.Minimized then
            RebuildPlayerSelectorList()
        end
    else
        MainPanel.Visible = false
    end
end

local function ToggleMinimize()
    if not HubState.Alive then return end
    HubState.Minimized = not HubState.Minimized

    if HubState.Minimized then
        MapSubtitleLabel.Visible = false
        HeaderDivider.Visible = false
        ContentContainer.Visible = false
        ResizeHandle.Visible = false
        SizeCycleBtn.Visible = false
        MinimizeBtn.Text = "+"

        TweenService:Create(
            MainPanel,
            TweenInfo.new(0.22, Enum.EasingStyle.Quart, Enum.EasingDirection.Out),
            { Size = UDim2.fromOffset(CurrentPanelWidth, 42) }
        ):Play()
        HeaderBar.Size = UDim2.new(1, 0, 0, 42)
    else
        HeaderBar.Size = UDim2.new(1, 0, 0, HEADER_HEIGHT)
        MapSubtitleLabel.Visible = true
        HeaderDivider.Visible = true
        SizeCycleBtn.Visible = true
        MinimizeBtn.Text = "-"

        local expandTween = TweenService:Create(
            MainPanel,
            TweenInfo.new(0.24, Enum.EasingStyle.Quart, Enum.EasingDirection.Out),
            { Size = UDim2.fromOffset(CurrentPanelWidth, CurrentPanelHeight) }
        )
        expandTween:Play()
        expandTween.Completed:Once(function()
            if HubState.Alive and not HubState.Minimized then
                ContentContainer.Visible = true
                ResizeHandle.Visible = true
            end
        end)
    end
end

local function DestroyHubCompletely()
    if not HubState.Alive then return end
    HubState.Alive = false

    for featureKey, _ in pairs(HubState.FeatureStates) do
        HubState.FeatureStates[featureKey] = false
    end

    for _, cleanupFn in pairs(HubState.FeatureCleanups) do
        pcall(cleanupFn)
    end
    table.clear(HubState.FeatureCleanups)

    for _, conn in ipairs(HubState.Connections) do
        if conn and conn.Connected then
            conn:Disconnect()
        end
    end
    table.clear(HubState.Connections)

    if ScreenGui and ScreenGui.Parent then
        ScreenGui:Destroy()
    end
end

BindConnection(FloatingToggle.MouseButton1Click:Connect(function()
    SetPanelOpen(not HubState.PanelVisible)
end))

BindConnection(MinimizeBtn.MouseEnter:Connect(function()
    TweenService:Create(MinimizeBtn, TweenInfo.new(0.15), { BackgroundTransparency = 0.05 }):Play()
end))
BindConnection(MinimizeBtn.MouseLeave:Connect(function()
    TweenService:Create(MinimizeBtn, TweenInfo.new(0.15), { BackgroundTransparency = 0.25 }):Play()
end))

BindConnection(CloseBtn.MouseEnter:Connect(function()
    TweenService:Create(CloseBtn, TweenInfo.new(0.15), { BackgroundTransparency = 0.0 }):Play()
end))
BindConnection(CloseBtn.MouseLeave:Connect(function()
    TweenService:Create(CloseBtn, TweenInfo.new(0.15), { BackgroundTransparency = 0.2 }):Play()
end))

BindConnection(MinimizeBtn.MouseButton1Click:Connect(ToggleMinimize))
BindConnection(CloseBtn.MouseButton1Click:Connect(DestroyHubCompletely))

--// 12. REAL-TIME HEARTBEAT & RENDER LOOP (FLY 3D + TREADMILL + STATS + ESP)
BindConnection(RunService.Heartbeat:Connect(function(dt: number)
    if not HubState.Alive then return end

    local myChar = LocalPlayer.Character
    local myRoot = myChar and myChar:FindFirstChild("HumanoidRootPart") :: BasePart?
    local myHum = myChar and myChar:FindFirstChildOfClass("Humanoid")
    if not myChar or not myRoot or not myHum then return end

    -- A. True 3D Camera-Oriented Analog Fly (Kiri-Kanan-Atas-Bawah-Maju mengikuti analog + kamera)
    if HubState.FeatureStates["Admin_Fly"] and FlyBodyGyro and FlyBodyVel then
        local cam = workspace.CurrentCamera
        if cam then
            local moveDir = myHum.MoveDirection
            local forwardAmount = 0
            local rightAmount = 0

            if moveDir.Magnitude > 0.01 then
                local flatLook = Vector3.new(cam.CFrame.LookVector.X, 0, cam.CFrame.LookVector.Z)
                local flatRight = Vector3.new(cam.CFrame.RightVector.X, 0, cam.CFrame.RightVector.Z)
                if flatLook.Magnitude > 0.001 then flatLook = flatLook.Unit end
                if flatRight.Magnitude > 0.001 then flatRight = flatRight.Unit end

                forwardAmount = moveDir:Dot(flatLook)
                rightAmount = moveDir:Dot(flatRight)
            end

            local vertical = FlyVerticalInput
            if UserInputService:IsKeyDown(Enum.KeyCode.Space) then
                vertical += 1
            end
            if UserInputService:IsKeyDown(Enum.KeyCode.LeftShift) or UserInputService:IsKeyDown(Enum.KeyCode.LeftControl) then
                vertical -= 1
            end

            -- Terbang 3D persis sesuai arah kamera (menengok ke atas/bawah + maju akan naik/turun mulus)
            local wishVel = (cam.CFrame.LookVector * (forwardAmount * FlySpeedValue))
                + (cam.CFrame.RightVector * (rightAmount * FlySpeedValue))
                + Vector3.new(0, vertical * FlySpeedValue, 0)

            FlyBodyVel.Velocity = FlyBodyVel.Velocity:Lerp(wishVel, math.clamp(dt * 15, 0, 1))
            FlyBodyGyro.CFrame = FlyBodyGyro.CFrame:Lerp(cam.CFrame, math.clamp(dt * 18, 0, 1))
        end
    end

    -- B. Auto Treadmill Speed Unlimited (Berfungsi di semua tingkat treadmill setiap frame)
    if HubState.FeatureStates["Auto_Treadmill"] then
        local onTreadmill, beltPart = DetectTreadmillUnderOrNearPlayer(myChar, myRoot, myHum)
        if onTreadmill then
            myHum.WalkSpeed = TreadmillBoostPower
            local look = myRoot.CFrame.LookVector
            myHum:Move(look, false)

            -- Lawan dorongan mundur conveyor treadmill sambil menjaga posisi stabil di belt
            local beltVel = beltPart and beltPart.AssemblyLinearVelocity or Vector3.zero
            myRoot.AssemblyLinearVelocity = Vector3.new(
                (-beltVel.X * 0.85) + (look.X * math.min(TreadmillBoostPower * 0.25, 35)),
                myRoot.AssemblyLinearVelocity.Y,
                (-beltVel.Z * 0.85) + (look.Z * math.min(TreadmillBoostPower * 0.25, 35))
            )
        end
    end

    -- C. Unlimited WalkSpeed & JumpPower Enforcement + Speed Assist
    if HubState.FeatureStates["Unlimited_Stats"] and not HubState.FeatureStates["Auto_Treadmill"] then
        myHum.WalkSpeed = CustomWalkSpeed
        myHum.UseJumpPower = true
        myHum.JumpPower = CustomJumpPower

        -- Velocity assist halus jika game membatasi WalkSpeed di atas 16
        if CustomWalkSpeed > 20 and myHum.MoveDirection.Magnitude > 0.05 and not HubState.FeatureStates["Admin_Fly"] then
            local extraSpeed = CustomWalkSpeed - 16
            myRoot.CFrame = myRoot.CFrame + (myHum.MoveDirection * (extraSpeed * dt * 0.85))
        end
    end
end))

local ElapsedTime = 0
BindConnection(RunService.RenderStepped:Connect(function(dt: number)
    if not HubState.Alive then return end
    ElapsedTime += dt

    -- 1. Animasi garis tepi hitam-putih berkeliling halus pada panel & floating toggle
    local borderAngle = (ElapsedTime * 68) % 360
    BorderFlowGradient.Rotation = borderAngle
    ToggleStrokeGrad.Rotation = -borderAngle

    -- 2. Animasi warna hitam-putih bergerak halus kiri - kanan pada "Steal a Wild Horse"
    if MainPanel.Visible and MapSubtitleLabel.Visible then
        local wave = math.sin(ElapsedTime * 1.85) * 0.72
        MapShimmerGradient.Offset = Vector2.new(wave, 0)
    end

    -- 3. Animasi kepala kuda 3D di dalam Floating Toggle
    local yaw = math.sin(ElapsedTime * 1.6) * math.rad(16)
    local pitch = math.cos(ElapsedTime * 2.2) * math.rad(6)
    local bobY = math.sin(ElapsedTime * 2.4) * 0.07
    HorseRig:PivotTo(CFrame.new(0, bobY, 0) * CFrame.Angles(pitch, yaw, 0))

    local myChar = LocalPlayer.Character
    local myRoot = myChar and myChar:FindFirstChild("HumanoidRootPart") :: BasePart?
    local originPos = myRoot and myRoot.Position or (Camera and Camera.CFrame.Position)

    -- 4. Update ESP Kuda Langka (RGB Doff Smooth + Jarak Real-time)
    if HubState.FeatureStates["ESP_RareHorse"] then
        local hue = (ElapsedTime * 0.22) % 1
        local rgbDoffColor = Color3.fromHSV(hue, 0.58, 0.86)
        local rgbFillDoff = Color3.fromHSV(hue, 0.52, 0.80)

        for model, entry in pairs(RareHorseRegistry) do
            if not model or not model:IsDescendantOf(workspace) or not entry.RootPart or not entry.RootPart.Parent then
                if entry.Billboard then entry.Billboard:Destroy() end
                if entry.Highlight then entry.Highlight:Destroy() end
                RareHorseRegistry[model] = nil
            else
                entry.InfoLabel.TextColor3 = rgbDoffColor
                if entry.Highlight then
                    entry.Highlight.FillColor = rgbFillDoff
                    entry.Highlight.OutlineColor = rgbDoffColor
                end
                if originPos then
                    local dist = math.floor((entry.RootPart.Position - originPos).Magnitude)
                    entry.InfoLabel.Text = string.format("%s [%dm]", entry.HorseName, dist)
                end
            end
        end
    end

    -- 5. Update ESP Pemain / Teman (Self-Healing Re-bind + Unlimited Distance)
    if HubState.FeatureStates["ESP_Players"] then
        for plr, entry in pairs(PlayerEspRegistry) do
            local targetChar = plr.Character
            if targetChar and targetChar.Parent then
                if entry.Highlight.Adornee ~= targetChar or not entry.Highlight.Enabled then
                    BindCharacterToPlayerESP(plr, targetChar)
                end
                local targetRoot = targetChar:FindFirstChild("HumanoidRootPart") :: BasePart?
                if targetRoot and originPos then
                    local dist = math.floor((targetRoot.Position - originPos).Magnitude)
                    entry.DistLabel.Text = string.format("%dm", dist)
                end
            else
                entry.Highlight.Enabled = false
                entry.Billboard.Enabled = false
            end
        end
    end
end))

--// 13. API EXPORT UNTUK PENAMBAHAN FITUR TAHAP BERIKUTNYA
local BimSakSinAPI = {
    MainPanel = MainPanel,
    ContentContainer = ContentContainer,
    State = HubState,
    BindConnection = BindConnection,
    RegisterFeatureCleanup = RegisterFeatureCleanup,
    CreateInteractiveToggleCard = CreateInteractiveToggleCard,
    Destroy = DestroyHubCompletely,
}

return BimSakSinAPI
