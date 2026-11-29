--!strict
--[[
    ============================================================================
    BimSakSin Hub | Steal a Wild Horse (PlaceId: 108882317917336)
    Platform Support: Android / iOS / PC (Delta Executor & Cross-Executor Safe)
    Features Included:
      1. ESP Kuda Langka + Auto Teleport Restock, Auto Ambil, & Auto Return
      2. ESP Pemain / Teman (Nama, Jarak, & Highlight Avatar Merah Unlimited Range)
      3. Admin Smooth Analog Fly (Kiri-Kanan-Atas-Bawah-Maju + Kontrol Kecepatan)
      4. Unlimited WalkSpeed & JumpPower Controller
      5. Player / Friend Smooth Unlimited Teleport & Spectate View
      6. Zone Teleport + Auto Return ke Titik Berdiri Awal
      7. Unlimited Auto Treadmill Speed Booster (Semua Tingkat Treadmill)
      8. Auto Catch Horse & Unlock / Bypass Kandang Pemain Lain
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

-- Registry untuk mendaftarkan callback pembersih saat tombol (X) ditekan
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

--// 4. RESPONSIVE SCALE CALCULATOR (Android / iOS / PC)
local Camera = workspace.CurrentCamera
local ViewportSize = Camera and Camera.ViewportSize or Vector2.new(1280, 720)
local IsCompactDevice = UserInputService.TouchEnabled or ViewportSize.X < 760

local PANEL_WIDTH = IsCompactDevice and 340 or 440
local PANEL_HEIGHT = IsCompactDevice and 245 or 300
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
FloatingToggle.Position = UDim2.fromOffset(18, math.floor(ViewportSize.Y * 0.42))
FloatingToggle.BackgroundColor3 = Color3.fromRGB(22, 24, 29)
FloatingToggle.BackgroundTransparency = 0.24 -- Transparan elegan ala Google Glass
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

-- ViewportFrame 3D untuk Logo Kepala Kuda Beranimasi Halus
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

-- Rakit Model Kepala Kuda 3D Stylized (Proporsional & Tajam di Ukuran Kecil)
local CoatPrimary = Color3.fromRGB(238, 240, 245)
local CoatShade = Color3.fromRGB(195, 200, 210)
local ManeDark = Color3.fromRGB(24, 26, 32)
local MuzzleTone = Color3.fromRGB(65, 68, 76)
local EyeGlow = Color3.fromRGB(255, 255, 255)

-- Leher & Pangkal Kepala
AddHorsePart("Neck", Vector3.new(1.05, 1.55, 1.25), CFrame.new(0, -0.55, 0.35) * CFrame.Angles(math.rad(22), 0, 0), CoatShade)
-- Tengkorak Utama
AddHorsePart("Cranium", Vector3.new(1.15, 1.15, 1.35), CFrame.new(0, 0.32, 0.05) * CFrame.Angles(math.rad(-12), 0, 0), CoatPrimary)
-- Batang Hidung / Moncong Atas
AddHorsePart("Bridge", Vector3.new(0.84, 0.78, 1.35), CFrame.new(0, 0.02, -0.78) * CFrame.Angles(math.rad(-26), 0, 0), CoatPrimary)
-- Ujung Moncong & Rahang Bawah
AddHorsePart("Muzzle", Vector3.new(0.76, 0.62, 0.65), CFrame.new(0, -0.26, -1.28) * CFrame.Angles(math.rad(-24), 0, 0), MuzzleTone)
AddHorsePart("Jaw", Vector3.new(0.68, 0.36, 1.05), CFrame.new(0, -0.32, -0.62) * CFrame.Angles(math.rad(-18), 0, 0), CoatShade)
-- Telinga Kiri & Kanan
AddHorsePart("EarL", Vector3.new(0.22, 0.62, 0.26), CFrame.new(-0.34, 1.04, 0.26) * CFrame.Angles(math.rad(14), 0, math.rad(14)), CoatPrimary)
AddHorsePart("EarR", Vector3.new(0.22, 0.62, 0.26), CFrame.new(0.34, 1.04, 0.26) * CFrame.Angles(math.rad(14), 0, math.rad(-14)), CoatPrimary)
-- Surai (Mane) & Jambul (Forelock) Hitam Kontras
AddHorsePart("ManeTop", Vector3.new(0.34, 0.52, 0.95), CFrame.new(0, 0.88, 0.25) * CFrame.Angles(math.rad(-14), 0, 0), ManeDark)
AddHorsePart("ManeBack", Vector3.new(0.32, 1.65, 0.55), CFrame.new(0, -0.28, 0.92) * CFrame.Angles(math.rad(22), 0, 0), ManeDark)
AddHorsePart("Forelock", Vector3.new(0.30, 0.56, 0.45), CFrame.new(0, 0.62, -0.58) * CFrame.Angles(math.rad(-35), 0, 0), ManeDark)
-- Mata Kiri & Kanan
AddHorsePart("EyeL", Vector3.new(0.14, 0.22, 0.22), CFrame.new(-0.56, 0.36, -0.25), EyeGlow, Enum.Material.Neon)
AddHorsePart("EyeR", Vector3.new(0.14, 0.22, 0.22), CFrame.new(0.56, 0.36, -0.25), EyeGlow, Enum.Material.Neon)

local HorseCam = Instance.new("Camera")
HorseCam.FieldOfView = 38
HorseCam.CFrame = CFrame.lookAt(Vector3.new(2.55, 0.65, -2.55), Vector3.new(0, 0.05, -0.2))
HorseCam.Parent = HorseViewport
HorseViewport.CurrentCamera = HorseCam

MakeDraggable(FloatingToggle, FloatingToggle)

--// 8. MAIN PANEL MENU (GOOGLE GLASS TRANSPARENT + SMOOTH B&W BORDER)
local MainPanel = Instance.new("Frame")
MainPanel.Name = "MainPanel"
MainPanel.Size = UDim2.fromOffset(PANEL_WIDTH, PANEL_HEIGHT)
MainPanel.Position = UDim2.fromOffset(
    math.floor((ViewportSize.X - PANEL_WIDTH) * 0.5),
    math.floor((ViewportSize.Y - PANEL_HEIGHT) * 0.5)
)
MainPanel.BackgroundColor3 = Color3.fromRGB(24, 26, 32)
MainPanel.BackgroundTransparency = 0.22 -- Transparan ala Google Glass, teks tetap kontras & jelas
MainPanel.BorderSizePixel = 0
MainPanel.Visible = false
MainPanel.ClipsDescendants = true
MainPanel.ZIndex = 10
MainPanel.Parent = ScreenGui

local PanelCorner = Instance.new("UICorner")
PanelCorner.CornerRadius = UDim.new(0, 14)
PanelCorner.Parent = MainPanel

-- Lapisan kaca lembut di dalam panel (Google frosted glass depth)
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

-- Efek Garis Tepi Pinggir Hitam-Putih Berkeliling Halus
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

--// 9. HEADER BAR (DRAGGABLE + CENTERED TITLES + MINIMIZE & CLOSE BUTTONS)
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
TitleCenterWrap.Size = UDim2.new(1, -116, 1, -6)
TitleCenterWrap.Position = UDim2.fromOffset(58, 3)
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
TitleTextBadge.BackgroundColor3 = Color3.fromRGB(18, 18, 20) -- Hitam doff matte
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

-- Judul Utama: "BimSakSin Hub" (Putih bersih, SemiBold / tidak terlalu tebal)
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

-- Subjudul Nama Map Tepat di Bawah "BimSakSin Hub": "Steal a Wild Horse"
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

-- UIGradient Hitam-Putih Bergerak Halus Kiri - Kanan pada Nama Map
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

local MinCorner = Instance.new("UICorner")
MinCorner.CornerRadius = UDim.new(0, 6)
MinCorner.Parent = MinimizeBtn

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

local CloseCorner = Instance.new("UICorner")
CloseCorner.CornerRadius = UDim.new(0, 6)
CloseCorner.Parent = CloseBtn

-- Buat Panel Menu Dapat Digeser Lewat Header Bar
MakeDraggable(HeaderBar, MainPanel)

--// 10. CONTENT AREA (INTERACTIVE FEATURE CARDS CONTAINER)
local ContentContainer = Instance.new("ScrollingFrame")
ContentContainer.Name = "ContentContainer"
ContentContainer.Size = UDim2.new(1, -20, 1, -(HEADER_HEIGHT + 16))
ContentContainer.Position = UDim2.fromOffset(10, HEADER_HEIGHT + 8)
ContentContainer.BackgroundTransparency = 1
ContentContainer.BorderSizePixel = 0
ContentContainer.ScrollBarThickness = 3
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
ContentPad.PaddingBottom = UDim.new(0, 6)
ContentPad.Parent = ContentContainer

--// 10A. INTERACTIVE UI COMPONENT BUILDER (TOGGLE, SECTION, INPUT, ACTION BUTTONS)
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
    Card.Size = UDim2.new(1, -4, 0, IsCompactDevice and 56 or 60)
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
    SubLbl.Size = UDim2.new(1, 0, 0, 22)
    SubLbl.Position = UDim2.fromOffset(0, 22)
    SubLbl.BackgroundTransparency = 1
    SubLbl.Text = subtitleText
    SubLbl.TextColor3 = Color3.fromRGB(178, 184, 196)
    SubLbl.Font = Enum.Font.Gotham
    SubLbl.TextSize = IsCompactDevice and 10 or 11
    SubLbl.TextXAlignment = Enum.TextXAlignment.Left
    SubLbl.TextTruncate = Enum.TextTruncate.AtEnd
    SubLbl.ZIndex = 15
    SubLbl.Parent = TextBoxWrap

    -- Switch Pill Interaktif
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

-- Helper styling tombol mewah konsisten (Silver/Charcoal Metallic + Accent Glow)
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

-- Helper pembuat kartu kontrol multi-baris untuk fitur interaktif lanjutan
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

--// 10B. FITUR 1: ESP KUDA LANGKA (RGB DOFF, TRANSPARAN TUBUH, NO BANNER)
--//         + AUTO TELEPORT RESTOCK -> AUTO AMBIL -> AUTO KEMBALI KE TITIK AWAL
local RareHorseEspFolder = Instance.new("Folder")
RareHorseEspFolder.Name = "BimSakSin_RareHorseESP"
RareHorseEspFolder.Parent = ScreenGui

local RareHorseRegistry: { [Model]: {
    Billboard: BillboardGui,
    InfoLabel: TextLabel,
    Highlight: Highlight,
    HorseName: string,
    RootPart: BasePart,
} } = {}

local RareKeywords = {
    "rare", "epic", "legend", "legendary", "mythic", "mythical",
    "secret", "exotic", "golden", "rainbow", "celestial", "divine",
    "unicorn", "pegasus", "limited", "special", "event", "boss",
    "shadow", "crystal", "diamond", "frost", "blaze", "spirit",
    "langka", "mistis", "legendaris", "spesial",
}

local function GetModelRootPart(model: Model): BasePart?
    if model.PrimaryPart and model.PrimaryPart:IsA("BasePart") then
        return model.PrimaryPart
    end
    local hrp = model:FindFirstChild("HumanoidRootPart")
    if hrp and hrp:IsA("BasePart") then
        return hrp
    end
    local torso = model:FindFirstChild("Torso") or model:FindFirstChild("Body") or model:FindFirstChild("Head")
    if torso and torso:IsA("BasePart") then
        return torso
    end
    for _, desc in ipairs(model:GetDescendants()) do
        if desc:IsA("BasePart") then
            return desc
        end
    end
    return nil
end

local function IsRareHorseModel(inst: Instance): (boolean, string)
    if not inst:IsA("Model") then
        return false, ""
    end
    -- Abaikan karakter pemain
    if Players:GetPlayerFromCharacter(inst) then
        return false, ""
    end

    local root = GetModelRootPart(inst)
    if not root then
        return false, ""
    end

    local nameLower = string.lower(inst.Name)
    local rarityAttr = inst:GetAttribute("Rarity")
        or inst:GetAttribute("Tier")
        or inst:GetAttribute("HorseRarity")
        or inst:GetAttribute("Type")

    local rarityStr = rarityAttr and string.lower(tostring(rarityAttr)) or ""

    -- Cek apakah ini model kuda berdasarkan atribut, parent folder, atau nama
    local parentName = inst.Parent and string.lower(inst.Parent.Name) or ""
    local looksLikeHorse = string.find(nameLower, "horse")
        or string.find(nameLower, "pony")
        or string.find(nameLower, "foal")
        or string.find(nameLower, "stallion")
        or string.find(nameLower, "mare")
        or string.find(nameLower, "mustang")
        or string.find(nameLower, "unicorn")
        or string.find(nameLower, "pegasus")
        or string.find(parentName, "horse")
        or string.find(parentName, "wild")
        or string.find(parentName, "spawn")
        or inst:GetAttribute("HorseId") ~= nil
        or inst:GetAttribute("Breed") ~= nil

    if not looksLikeHorse and rarityStr == "" then
        return false, ""
    end

    -- Cek indikator kelangkaan (Attribute Rarity / Nama / Glow Effect)
    if rarityStr ~= "" and rarityStr ~= "common" and rarityStr ~= "normal" and rarityStr ~= "basic" then
        local label = tostring(rarityAttr) .. " | " .. inst.Name
        return true, label
    end

    for _, kw in ipairs(RareKeywords) do
        if string.find(nameLower, kw, 1, true) then
            return true, inst.Name
        end
    end

    -- Deteksi efek partikel/highlight bawaan game yang menandakan kuda langka
    for _, desc in ipairs(inst:GetDescendants()) do
        if desc:IsA("ParticleEmitter") or desc:IsA("Sparkles") or desc:IsA("PointLight") then
            if looksLikeHorse then
                return true, inst.Name
            end
        end
    end

    return false, ""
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

    -- Highlight transparan pada tubuh kuda agar siluet terlihat dari jarak mana pun
    local hl = Instance.new("Highlight")
    hl.Name = "RareHorseBodyHighlight"
    hl.Adornee = model
    hl.DepthMode = Enum.HighlightDepthMode.AlwaysOnTop
    hl.FillColor = Color3.fromRGB(165, 95, 225)
    hl.FillTransparency = 0.62 -- Transparan pada tubuh kuda
    hl.OutlineColor = Color3.fromRGB(220, 185, 255)
    hl.OutlineTransparency = 0.20
    hl.Parent = RareHorseEspFolder

    -- Billboard tanpa banner apa pun (BackgroundTransparency = 1), hanya teks nama & jarak
    local bb = Instance.new("BillboardGui")
    bb.Name = "RareHorseLabel"
    bb.Adornee = root
    bb.AlwaysOnTop = true
    bb.MaxDistance = math.huge -- Terlihat dari sejauh mana pun
    bb.Size = UDim2.fromOffset(220, 26)
    bb.StudsOffsetWorldSpace = Vector3.new(0, 3.4, 0)
    bb.LightInfluence = 0
    bb.Parent = RareHorseEspFolder

    local infoLbl = Instance.new("TextLabel")
    infoLbl.Name = "InfoText"
    infoLbl.Size = UDim2.fromScale(1, 1)
    infoLbl.BackgroundTransparency = 1 -- Tanpa banner latar belakang
    infoLbl.Text = displayName .. " [0m]"
    infoLbl.TextColor3 = Color3.fromRGB(215, 110, 145) -- RGB Doff (matang & tidak menyilaukan)
    infoLbl.TextStrokeColor3 = Color3.fromRGB(12, 12, 14)
    infoLbl.TextStrokeTransparency = 0.25 -- Outline tipis di tepi huruf agar terbaca di segala latar
    infoLbl.Font = Enum.Font.GothamSemibold -- Tebal proporsional, tidak terlalu tebal
    infoLbl.TextSize = IsCompactDevice and 11 or 12 -- Ukuran pas di layar, tidak kebesaran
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
            local isRare, label = IsRareHorseModel(desc)
            if isRare then
                AttachRareHorseESP(desc, label)
            end
        end
    end
end

-- Auto Teleport Restock Kuda Langka -> Auto Ambil -> Auto Kembali ke Titik Sebelumnya
local AutoGrabBusy = false
local ProcessedAutoGrabModels: { [Model]: boolean } = setmetatable({}, { __mode = "k" })

local function TriggerInteractOnHorse(horseModel: Model, targetRoot: BasePart)
    -- 1. Cek ProximityPrompt di sekitar tubuh kuda
    for _, desc in ipairs(horseModel:GetDescendants()) do
        if desc:IsA("ProximityPrompt") and desc.Enabled then
            pcall(function()
                if type(fireproximityprompt) == "function" then
                    fireproximityprompt(desc)
                else
                    desc:InputHoldBegin()
                    task.wait((desc.HoldDuration or 0) + 0.08)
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

    -- 2. Aktivasi Tool Laso jika sedang dipegang atau ada di Backpack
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
                        task.wait(0.08)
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

    -- 3. Sentuh TouchInterest jika mekanisme ambil menggunakan touch
    if char and targetRoot then
        local myRoot = char:FindFirstChild("HumanoidRootPart")
        if myRoot and myRoot:IsA("BasePart") and type(firetouchinterest) == "function" then
            pcall(function()
                firetouchinterest(myRoot, targetRoot, 0)
                task.wait(0.05)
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

    -- Simpan posisi & rotasi berdiri sebelumnya secara presisi
    local savedStandCFrame = myRoot.CFrame

    if AutoGrabStatusSubLabel then
        AutoGrabStatusSubLabel.Text = "Menuju: " .. horseName .. "..."
        AutoGrabStatusSubLabel.TextColor3 = Color3.fromRGB(115, 235, 165)
    end

    -- Teleport tepat ke sebelah kuda langka
    myRoot.AssemblyLinearVelocity = Vector3.zero
    myRoot.CFrame = targetRoot.CFrame * CFrame.new(0, 1.5, 2.8)
    task.wait(0.18)

    -- Lakukan percobaan ambil kuda (ProximityPrompt / Lasso / Touch)
    for attempt = 1, 4 do
        if not HubState.Alive or not HubState.FeatureStates["AutoGrab_RareHorse"] then
            break
        end
        if not horseModel:IsDescendantOf(workspace) then
            break
        end
        myRoot.AssemblyLinearVelocity = Vector3.zero
        myRoot.CFrame = targetRoot.CFrame * CFrame.new(0, 1.2, 2.2)
        TriggerInteractOnHorse(horseModel, targetRoot)
        task.wait(0.22)
    end

    -- Kembali otomatis ke titik berdiri/berpijak sebelumnya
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

-- Listener DescendantAdded: langsung menangkap kuda baru saat restock/spawn
BindConnection(workspace.DescendantAdded:Connect(function(desc: Instance)
    if not HubState.Alive then return end
    if not desc:IsA("Model") then return end

    task.defer(function()
        if not HubState.Alive or not desc:IsDescendantOf(workspace) then return end
        local isRare, label = IsRareHorseModel(desc)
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

--// 10C. FITUR 2: ESP PEMAIN / TEMAN (NAMA MERAH DOFF + LATAR HITAM DOFF DI HURUF,
--//         JARAK KUNING DOFF + LATAR HITAM DOFF DI HURUF, AVATAR MERAH UNLIMITED RANGE)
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

local function ApplyCharacterESPVisuals(plr: Player, char: Model)
    local entry = PlayerEspRegistry[plr]
    if not entry or not HubState.FeatureStates["ESP_Players"] then
        return
    end

    local head = char:WaitForChild("Head", 4) :: BasePart?
    local hrp = char:WaitForChild("HumanoidRootPart", 4) :: BasePart?
    local adorneePart = head or hrp
    if not adorneePart or not HubState.FeatureStates["ESP_Players"] then
        return
    end

    -- Highlight Merah pada seluruh tubuh avatar agar terlihat dari jarak mana pun tanpa batas
    entry.Highlight.Adornee = char
    entry.Highlight.Enabled = true

    -- Billboard skala konstan layar (UDim2.fromOffset) sehingga tetap proporsional
    -- baik saat dekat (normal) maupun jauh (tidak membesar memenuhi layar, tetap jelas)
    entry.Billboard.Adornee = adorneePart
    entry.Billboard.Enabled = true
end

local function SetupPlayerESP(plr: Player)
    if plr == LocalPlayer or not HubState.Alive then
        return
    end
    RemovePlayerESP(plr)

    -- Highlight Avatar Merah
    local hl = Instance.new("Highlight")
    hl.Name = "PlayerAvatarHighlight_" .. plr.Name
    hl.DepthMode = Enum.HighlightDepthMode.AlwaysOnTop
    hl.FillColor = Color3.fromRGB(215, 42, 48) -- Warna avatar pemain lain/teman: Merah
    hl.FillTransparency = 0.45
    hl.OutlineColor = Color3.fromRGB(255, 65, 70)
    hl.OutlineTransparency = 0.08
    hl.Enabled = false
    hl.Parent = PlayerEspFolder

    -- Billboard Tanpa Banner Kotak (Hanya Latar Belakang Hitam Doff Pas di Belakang Huruf)
    local bb = Instance.new("BillboardGui")
    bb.Name = "PlayerInfoESP_" .. plr.Name
    bb.AlwaysOnTop = true
    bb.MaxDistance = math.huge -- Jarak jangkau tidak ada limit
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

    -- Label Nama: Merah Doff + Latar Belakang Hitam Doff Hanya di Huruf
    local nameLbl = Instance.new("TextLabel")
    nameLbl.Name = "PlayerNameText"
    nameLbl.AutomaticSize = Enum.AutomaticSize.XY
    nameLbl.Size = UDim2.fromOffset(0, 0)
    nameLbl.BackgroundColor3 = Color3.fromRGB(16, 16, 18) -- Hitam doff pas di huruf
    nameLbl.BackgroundTransparency = 0.16
    nameLbl.BorderSizePixel = 0
    nameLbl.Text = plr.DisplayName ~= "" and plr.DisplayName or plr.Name
    nameLbl.TextColor3 = Color3.fromRGB(205, 58, 62) -- Merah doff (matang, tidak terlalu mencolok)
    nameLbl.Font = Enum.Font.GothamSemibold -- Tebal tidak terlalu tebal menyesuaikan
    nameLbl.TextSize = IsCompactDevice and 11 or 12
    nameLbl.LayoutOrder = 1
    nameLbl.Parent = bb

    local nameCorner = Instance.new("UICorner")
    nameCorner.CornerRadius = UDim.new(0, 3)
    nameCorner.Parent = nameLbl

    local namePad = Instance.new("UIPadding")
    namePad.PaddingLeft = UDim.new(0, 4)
    namePad.PaddingRight = UDim.new(0, 4)
    namePad.PaddingTop = UDim.new(0, 1)
    namePad.PaddingBottom = UDim.new(0, 1)
    namePad.Parent = nameLbl

    -- Label Jarak: Kuning Doff + Latar Belakang Hitam Doff Hanya di Huruf
    local distLbl = Instance.new("TextLabel")
    distLbl.Name = "PlayerDistText"
    distLbl.AutomaticSize = Enum.AutomaticSize.XY
    distLbl.Size = UDim2.fromOffset(0, 0)
    distLbl.BackgroundColor3 = Color3.fromRGB(16, 16, 18) -- Hitam doff pas di huruf
    distLbl.BackgroundTransparency = 0.16
    distLbl.BorderSizePixel = 0
    distLbl.Text = "0m"
    distLbl.TextColor3 = Color3.fromRGB(214, 182, 68) -- Kuning doff
    distLbl.Font = Enum.Font.GothamSemibold -- Tebal tidak terlalu tebal menyesuaikan
    distLbl.TextSize = IsCompactDevice and 10 or 11
    distLbl.LayoutOrder = 2
    distLbl.Parent = bb

    local distCorner = Instance.new("UICorner")
    distCorner.CornerRadius = UDim.new(0, 3)
    distCorner.Parent = distLbl

    local distPad = Instance.new("UIPadding")
    distPad.PaddingLeft = UDim.new(0, 4)
    distPad.PaddingRight = UDim.new(0, 4)
    distPad.PaddingTop = UDim.new(0, 1)
    distPad.PaddingBottom = UDim.new(0, 1)
    distPad.Parent = distLbl

    local charConn = plr.CharacterAdded:Connect(function(newChar: Model)
        if HubState.Alive and HubState.FeatureStates["ESP_Players"] then
            ApplyCharacterESPVisuals(plr, newChar)
        end
    end)

    PlayerEspRegistry[plr] = {
        Billboard = bb,
        NameLabel = nameLbl,
        DistLabel = distLbl,
        Highlight = hl,
        CharConn = charConn,
    }

    if plr.Character then
        task.spawn(ApplyCharacterESPVisuals, plr, plr.Character)
    end
end

--// 10D. FITUR 3: ADMIN SMOOTH ANALOG FLY (KIRI-KANAN-ATAS-BAWAH-MAJU, MOBILE + PC)
local FlySpeedValue = 75
local FlyBodyGyro: BodyGyro? = nil
local FlyBodyVel: BodyVelocity? = nil
local FlyVerticalInput = 0 -- +1 naik, -1 turun

-- Floating Mini Vertical Pad (Naik / Turun) khusus muncul saat Fly aktif agar nyaman di Android/iOS/PC
local FlyPadFrame = Instance.new("Frame")
FlyPadFrame.Name = "FlyVerticalPad"
FlyPadFrame.Size = UDim2.fromOffset(46, 98)
FlyPadFrame.Position = UDim2.new(1, -64, 0.5, -49)
FlyPadFrame.BackgroundColor3 = Color3.fromRGB(20, 22, 28)
FlyPadFrame.BackgroundTransparency = 0.24
FlyPadFrame.BorderSizePixel = 0
FlyPadFrame.Visible = false
FlyPadFrame.ZIndex = 19
FlyPadFrame.Parent = ScreenGui

local FlyPadCorner = Instance.new("UICorner")
FlyPadCorner.CornerRadius = UDim.new(0, 12)
FlyPadCorner.Parent = FlyPadFrame

local FlyPadStroke = Instance.new("UIStroke")
FlyPadStroke.Thickness = 1.4
FlyPadStroke.Color = Color3.fromRGB(255, 255, 255)
FlyPadStroke.Transparency = 0.65
FlyPadStroke.Parent = FlyPadFrame

local FlyUpBtn = Instance.new("TextButton")
FlyUpBtn.Size = UDim2.fromOffset(38, 40)
FlyUpBtn.Position = UDim2.fromOffset(4, 4)
FlyUpBtn.Text = "▲"
StyleLuxuryButton(FlyUpBtn, Color3.fromRGB(38, 44, 58))
FlyUpBtn.ZIndex = 20
FlyUpBtn.Parent = FlyPadFrame

local FlyDownBtn = Instance.new("TextButton")
FlyDownBtn.Size = UDim2.fromOffset(38, 40)
FlyDownBtn.Position = UDim2.fromOffset(4, 54)
FlyDownBtn.Text = "▼"
StyleLuxuryButton(FlyDownBtn, Color3.fromRGB(38, 44, 58))
FlyDownBtn.ZIndex = 20
FlyDownBtn.Parent = FlyPadFrame

BindConnection(FlyUpBtn.MouseButton1Down:Connect(function()
    FlyVerticalInput = 1
end))
BindConnection(FlyUpBtn.MouseButton1Up:Connect(function()
    if FlyVerticalInput == 1 then FlyVerticalInput = 0 end
end))
BindConnection(FlyDownBtn.MouseButton1Down:Connect(function()
    FlyVerticalInput = -1
end))
BindConnection(FlyDownBtn.MouseButton1Up:Connect(function()
    if FlyVerticalInput == -1 then FlyVerticalInput = 0 end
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

--// 10E. FITUR 4: UNLIMITED WALKSPEED & JUMPPOWER CONTROLLER
local CustomWalkSpeed = 16
local CustomJumpPower = 50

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

--// 10F. FITUR 5: PLAYER / FRIEND TELEPORT & VIEW (UNLIMITED RANGE / CROSS-WORLD)
local SelectedTargetPlayer: Player? = nil
local SpectatingTarget = false

local function GetAvailablePlayersList(): { Player }
    local list = {}
    for _, plr in ipairs(Players:GetPlayers()) do
        if plr ~= LocalPlayer then
            table.insert(list, plr)
        end
    end
    return list
end

local function SmoothTeleportToCFrame(targetCF: CFrame)
    local char = LocalPlayer.Character
    local myRoot = char and char:FindFirstChild("HumanoidRootPart") :: BasePart?
    if not myRoot then
        return
    end

    -- StreamingEnabled support: minta Roblox memuat area dunia tujuan terlebih dahulu
    pcall(function()
        LocalPlayer:RequestStreamAroundAsync(targetCF.Position)
    end)

    myRoot.AssemblyLinearVelocity = Vector3.zero
    myRoot.CFrame = targetCF

    -- Pastikan posisi terkunci halus setelah streaming dunia jauh selesai dimuat
    task.delay(0.12, function()
        if HubState.Alive and myRoot and myRoot.Parent then
            myRoot.AssemblyLinearVelocity = Vector3.zero
            myRoot.CFrame = targetCF
        end
    end)
end

local function TeleportToSelectedPlayer(plr: Player?)
    if not plr then return end
    local targetChar = plr.Character
    local targetRoot = targetChar and targetChar:FindFirstChild("HumanoidRootPart") :: BasePart?
    if targetRoot then
        SmoothTeleportToCFrame(targetRoot.CFrame * CFrame.new(0, 2, 3))
        return
    end

    -- Fallback jika karakter pemain berada di sub-dunia jauh yang belum ter-stream
    local okPos, fallbackCF = pcall(function()
        if plr.Character and plr.Character:GetPivot() then
            return plr.Character:GetPivot()
        end
        return nil
    end)
    if okPos and typeof(fallbackCF) == "CFrame" then
        SmoothTeleportToCFrame(fallbackCF * CFrame.new(0, 2, 3))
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

    -- Kembalikan kamera ke karakter lokal
    SpectatingTarget = false
    local myChar = LocalPlayer.Character
    local myHum = myChar and myChar:FindFirstChildOfClass("Humanoid")
    if myHum then
        cam.CameraSubject = myHum
    end
end

--// 10G. FITUR 6: TELEPORT KE ZONA KUDA & KEMBALI KE TITIK AWAL BERDIRI
local SavedZoneOriginCFrame: CFrame? = nil
local DiscoveredZones: { { Name: string, CFrame: CFrame } } = {}
local SelectedZoneIndex = 1

local function RefreshHorseZones()
    table.clear(DiscoveredZones)
    local seenNames: { [string]: boolean } = {}

    local function AddZoneCandidate(name: string, cf: CFrame)
        if not seenNames[name] then
            seenNames[name] = true
            table.insert(DiscoveredZones, { Name = name, CFrame = cf })
        end
    end

    -- Pindai folder zona, biome, pasture, wild area, atau spawn kuda di workspace
    for _, obj in ipairs(workspace:GetDescendants()) do
        if obj:IsA("BasePart") or obj:IsA("Model") then
            local nLower = string.lower(obj.Name)
            local pLower = obj.Parent and string.lower(obj.Parent.Name) or ""
            if string.find(nLower, "zone")
                or string.find(nLower, "biome")
                or string.find(nLower, "pasture")
                or string.find(nLower, "meadow")
                or string.find(nLower, "desert")
                or string.find(nLower, "snow")
                or string.find(nLower, "forest")
                or string.find(nLower, "volcano")
                or string.find(nLower, "island")
                or string.find(pLower, "zone")
                or string.find(pLower, "biome")
            then
                local cf: CFrame? = nil
                if obj:IsA("BasePart") then
                    cf = obj.CFrame + Vector3.new(0, (obj.Size.Y * 0.5) + 4, 0)
                elseif obj:IsA("Model") then
                    local r = GetModelRootPart(obj)
                    if r then
                        cf = r.CFrame + Vector3.new(0, 4, 0)
                    end
                end
                if cf then
                    AddZoneCandidate(obj.Name, cf)
                end
            end
        end
    end

    -- Tambahkan juga lokasi kuda liar aktif sebagai opsi zona cepat
    for _, desc in ipairs(workspace:GetDescendants()) do
        if desc:IsA("Model") and not Players:GetPlayerFromCharacter(desc) then
            local nLower = string.lower(desc.Name)
            if string.find(nLower, "horse") or string.find(nLower, "pony") or string.find(nLower, "foal") then
                local r = GetModelRootPart(desc)
                if r then
                    AddZoneCandidate("Spot: " .. desc.Name, r.CFrame * CFrame.new(0, 2, 3))
                end
            end
        end
    end

    if #DiscoveredZones == 0 then
        AddZoneCandidate("Wilderness Center", CFrame.new(0, 25, 0))
    end
    if SelectedZoneIndex > #DiscoveredZones then
        SelectedZoneIndex = 1
    end
end

--// 10H. FITUR 7: UNLIMITED AUTO TREADMILL SPEED BOOSTER (SEMUA TINGKAT TREADMILL)
local TreadmillBoostPower = 120 -- Dapat dinaikkan tanpa batas

local function IsPlayerOnTreadmill(char: Model, hrp: BasePart): (boolean, BasePart?)
    local rayParams = RaycastParams.new()
    rayParams.FilterDescendantsInstances = { char }
    rayParams.FilterType = Enum.RaycastFilterType.Exclude

    local hit = workspace:Raycast(hrp.Position, Vector3.new(0, -6.5, 0), rayParams)
    if hit and hit.Instance then
        local inst = hit.Instance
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
            then
                return true, inst
            end
            curr = curr.Parent
        end
    end
    return false, nil
end

--// 10I. FITUR 8: AUTO CATCH HORSE & UNLOCK / BYPASS KANDANG PEMAIN LAIN
local UnlockedCageParts: { [BasePart]: boolean } = setmetatable({}, { __mode = "k" })

local function ApplyCageUnlockBypass()
    if not HubState.FeatureStates["Unlock_Cages"] then
        return
    end
    for _, desc in ipairs(workspace:GetDescendants()) do
        if desc:IsA("BasePart") then
            local nLower = string.lower(desc.Name)
            local pLower = desc.Parent and string.lower(desc.Parent.Name) or ""
            if string.find(nLower, "gate")
                or string.find(nLower, "door")
                or string.find(nLower, "fence")
                or string.find(nLower, "lock")
                or string.find(nLower, "cage")
                or string.find(nLower, "pen")
                or string.find(nLower, "barrier")
                or string.find(nLower, "ranch")
                or string.find(pLower, "gate")
                or string.find(pLower, "cage")
                or string.find(pLower, "ranch")
                or string.find(pLower, "pen")
            then
                -- Jangan hilangkan lantai kandang (hanya dinding/gerbang/gembok vertikal)
                if desc.Size.Y >= 2.2 and desc.CanCollide then
                    UnlockedCageParts[desc] = true
                    desc.CanCollide = false
                    if desc.Transparency < 0.45 then
                        desc.LocalTransparencyModifier = 0.45
                    end
                end
            end
        elseif desc:IsA("ProximityPrompt") then
            local aLower = string.lower((desc.ActionText or "") .. " " .. (desc.ObjectText or "") .. " " .. desc.Name)
            if string.find(aLower, "lock") or string.find(aLower, "gate") or string.find(aLower, "open") or string.find(aLower, "steal") then
                desc.Enabled = true
                desc.HoldDuration = 0
            end
        end
    end
end

local function RestoreLockedCages()
    for part, _ in pairs(UnlockedCageParts) do
        if part and part.Parent then
            part.CanCollide = true
            part.LocalTransparencyModifier = 0
        end
    end
    table.clear(UnlockedCageParts)
end

--// 10J. SUSUN SELURUH KARTU FITUR KE DALAM PANEL MENU (TERSTRUKTUR & PROFESIONAL)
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
                    local isRare, label = IsRareHorseModel(desc)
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

-- Kartu Fitur 3: Admin Smooth Analog Fly + Speed Input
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
FlySub.Text = "Fly analog 360° halus (Kiri-Kanan-Atas-Bawah-Maju)"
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

local FlyInCorner = Instance.new("UICorner")
FlyInCorner.CornerRadius = UDim.new(0, 7)
FlyInCorner.Parent = FlySpeedInput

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
MoveSub.Text = "Atur kecepatan lari & lompatan tanpa batas"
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

-- Kartu Fitur 5: Player / Friend Unlimited Teleport & View
local PlayerTpCard = CreateCustomControlCard("PlayerTpViewCard", 94, 9)
local SelectedPlrIndex = 1

local PlrTpTitle = Instance.new("TextLabel")
PlrTpTitle.Size = UDim2.new(1, -24, 0, 20)
PlrTpTitle.Position = UDim2.fromOffset(12, 7)
PlrTpTitle.BackgroundTransparency = 1
PlrTpTitle.Text = "Teleport & View Pemain / Teman (Unlimited)"
PlrTpTitle.TextColor3 = Color3.fromRGB(248, 250, 255)
PlrTpTitle.Font = Enum.Font.GothamSemibold
PlrTpTitle.TextSize = IsCompactDevice and 12 or 13
PlrTpTitle.TextXAlignment = Enum.TextXAlignment.Left
PlrTpTitle.ZIndex = 14
PlrTpTitle.Parent = PlayerTpCard

local SelectPlrBtn = Instance.new("TextButton")
SelectPlrBtn.Size = UDim2.new(1, -24, 0, 24)
SelectPlrBtn.Position = UDim2.fromOffset(12, 29)
SelectPlrBtn.Text = "Target: Klik untuk pilih pemain..."
StyleLuxuryButton(SelectPlrBtn, Color3.fromRGB(30, 34, 44))
SelectPlrBtn.ZIndex = 15
SelectPlrBtn.Parent = PlayerTpCard

local TpToPlrBtn = Instance.new("TextButton")
TpToPlrBtn.Size = UDim2.new(0.5, -15, 0, 26)
TpToPlrBtn.Position = UDim2.fromOffset(12, 59)
TpToPlrBtn.Text = "Teleport Halus"
StyleLuxuryButton(TpToPlrBtn, Color3.fromRGB(42, 118, 175))
TpToPlrBtn.ZIndex = 15
TpToPlrBtn.Parent = PlayerTpCard

local ViewPlrBtn = Instance.new("TextButton")
ViewPlrBtn.Size = UDim2.new(0.5, -15, 0, 26)
ViewPlrBtn.Position = UDim2.new(0.5, 3, 0, 59)
ViewPlrBtn.Text = "View: OFF"
StyleLuxuryButton(ViewPlrBtn, Color3.fromRGB(52, 56, 66))
ViewPlrBtn.ZIndex = 15
ViewPlrBtn.Parent = PlayerTpCard

local function CycleTargetPlayer()
    local list = GetAvailablePlayersList()
    if #list == 0 then
        SelectedTargetPlayer = nil
        SelectPlrBtn.Text = "Target: Tidak ada pemain lain di server"
        return
    end
    if SelectedPlrIndex > #list then
        SelectedPlrIndex = 1
    end
    SelectedTargetPlayer = list[SelectedPlrIndex]
    SelectedPlrIndex += 1
    if SelectedTargetPlayer then
        SelectPlrBtn.Text = "Target: " .. SelectedTargetPlayer.DisplayName .. " (@" .. SelectedTargetPlayer.Name .. ")"
        if SpectatingTarget then
            SetSpectatePlayer(true, SelectedTargetPlayer)
        end
    end
end

BindConnection(SelectPlrBtn.MouseButton1Click:Connect(CycleTargetPlayer))

BindConnection(TpToPlrBtn.MouseButton1Click:Connect(function()
    if not SelectedTargetPlayer or not SelectedTargetPlayer.Parent then
        CycleTargetPlayer()
    end
    if SelectedTargetPlayer then
        TeleportToSelectedPlayer(SelectedTargetPlayer)
    end
end))

BindConnection(ViewPlrBtn.MouseButton1Click:Connect(function()
    if not SpectatingTarget then
        if not SelectedTargetPlayer or not SelectedTargetPlayer.Parent then
            CycleTargetPlayer()
        end
        if SelectedTargetPlayer then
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

-- Kartu Fitur 6: Teleport ke Zona Kuda + Tombol Kembali ke Titik Berdiri Awal
local ZoneTpCard = CreateCustomControlCard("ZoneTeleportCard", 94, 10)

local ZoneTitle = Instance.new("TextLabel")
ZoneTitle.Size = UDim2.new(1, -24, 0, 20)
ZoneTitle.Position = UDim2.fromOffset(12, 7)
ZoneTitle.BackgroundTransparency = 1
ZoneTitle.Text = "Teleport Zona Kuda & Auto Return"
ZoneTitle.TextColor3 = Color3.fromRGB(248, 250, 255)
ZoneTitle.Font = Enum.Font.GothamSemibold
ZoneTitle.TextSize = IsCompactDevice and 12 or 13
ZoneTitle.TextXAlignment = Enum.TextXAlignment.Left
ZoneTitle.ZIndex = 14
ZoneTitle.Parent = ZoneTpCard

local SelectZoneBtn = Instance.new("TextButton")
SelectZoneBtn.Size = UDim2.new(1, -24, 0, 24)
SelectZoneBtn.Position = UDim2.fromOffset(12, 29)
SelectZoneBtn.Text = "Zona: Klik untuk pilih zona kuda..."
StyleLuxuryButton(SelectZoneBtn, Color3.fromRGB(30, 34, 44))
SelectZoneBtn.ZIndex = 15
SelectZoneBtn.Parent = ZoneTpCard

local GoZoneBtn = Instance.new("TextButton")
GoZoneBtn.Size = UDim2.new(0.5, -15, 0, 26)
GoZoneBtn.Position = UDim2.fromOffset(12, 59)
GoZoneBtn.Text = "Auto TP ke Zona"
StyleLuxuryButton(GoZoneBtn, Color3.fromRGB(42, 118, 175))
GoZoneBtn.ZIndex = 15
GoZoneBtn.Parent = ZoneTpCard

local ReturnOriginBtn = Instance.new("TextButton")
ReturnOriginBtn.Size = UDim2.new(0.5, -15, 0, 26)
ReturnOriginBtn.Position = UDim2.new(0.5, 3, 0, 59)
ReturnOriginBtn.Text = "Balik Titik Awal"
StyleLuxuryButton(ReturnOriginBtn, Color3.fromRGB(168, 112, 42))
ReturnOriginBtn.ZIndex = 15
ReturnOriginBtn.Parent = ZoneTpCard

BindConnection(SelectZoneBtn.MouseButton1Click:Connect(function()
    if #DiscoveredZones == 0 then
        RefreshHorseZones()
    end
    SelectedZoneIndex = (SelectedZoneIndex % #DiscoveredZones) + 1
    local z = DiscoveredZones[SelectedZoneIndex]
    if z then
        SelectZoneBtn.Text = string.format("Zona (%d/%d): %s", SelectedZoneIndex, #DiscoveredZones, z.Name)
    end
end))

BindConnection(GoZoneBtn.MouseButton1Click:Connect(function()
    if #DiscoveredZones == 0 then
        RefreshHorseZones()
    end
    local z = DiscoveredZones[SelectedZoneIndex]
    local char = LocalPlayer.Character
    local myRoot = char and char:FindFirstChild("HumanoidRootPart") :: BasePart?
    if z and myRoot then
        -- Simpan titik berdiri/berpijak sebelumnya sebelum berpindah ke zona
        SavedZoneOriginCFrame = myRoot.CFrame
        SmoothTeleportToCFrame(z.CFrame)
        ReturnOriginBtn.Text = "Balik Titik Awal (Siap)"
    end
end))

BindConnection(ReturnOriginBtn.MouseButton1Click:Connect(function()
    if SavedZoneOriginCFrame then
        SmoothTeleportToCFrame(SavedZoneOriginCFrame)
        ReturnOriginBtn.Text = "Balik Titik Awal"
    end
end))

-- [KATEGORI 4: AUTOMATION & RANCH BYPASS]
CreateCategoryHeader("Automation & Ranch Bypass", 11)

-- Kartu Fitur 7: Auto Treadmill Speed Booster Unlimited (Semua Tingkat)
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
TreadSpeedInput.PlaceholderText = "Treadmill Speed (120)"
TreadSpeedInput.Text = "120"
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
        TreadToggleBtn.Text = "ON"
        TreadToggleBtn.BackgroundColor3 = Color3.fromRGB(46, 178, 110)
    else
        TreadToggleBtn.Text = "OFF"
        TreadToggleBtn.BackgroundColor3 = Color3.fromRGB(52, 56, 66)
    end
end))

-- Kartu Fitur 8A: Auto Catch Horse (Laso / Prompt Otomatis)
CreateInteractiveToggleCard(
    "Auto Catch Wild Horse",
    "Otomatis tangkap & tarik kuda liar di sekitar karakter",
    "Auto_Catch",
    13,
    function(enabled: boolean)
        -- Ditangani secara reaktif oleh background loop aman
    end
)

-- Kartu Fitur 8B: Unlock / Masuk Kandang Pemain Lain (Bypass Gembok)
CreateInteractiveToggleCard(
    "Bypass / Masuk Kandang Terkunci",
    "Buka akses masuk kandang pemain lain walau digembok",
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

--// 10K. EVENT LISTENERS & BACKGROUND WORKERS UNTUK SEMUA FITUR
BindConnection(Players.PlayerAdded:Connect(function(plr: Player)
    if HubState.Alive and HubState.FeatureStates["ESP_Players"] then
        SetupPlayerESP(plr)
    end
end))

BindConnection(Players.PlayerRemoving:Connect(function(plr: Player)
    RemovePlayerESP(plr)
    if SelectedTargetPlayer == plr then
        SelectedTargetPlayer = nil
        if SpectatingTarget then
            SetSpectatePlayer(false, nil)
            ViewPlrBtn.Text = "View: OFF"
            ViewPlrBtn.BackgroundColor3 = Color3.fromRGB(52, 56, 66)
        end
    end
end))

BindConnection(LocalPlayer.CharacterAdded:Connect(function(newChar: Model)
    task.wait(0.25)
    if not HubState.Alive then return end
    if HubState.FeatureStates["Unlimited_Stats"] then
        ApplyMovementStats()
    end
    if HubState.FeatureStates["Admin_Fly"] then
        StartAdminFly()
    end
end))

-- Background Worker: Scan ESP Kuda, Auto Catch, Auto Treadmill & Cage Bypass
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
                    if desc:IsA("Model") and not Players:GetPlayerFromCharacter(desc) then
                        local nLower = string.lower(desc.Name)
                        if string.find(nLower, "horse") or string.find(nLower, "pony") or string.find(nLower, "foal") then
                            local r = GetModelRootPart(desc)
                            if r and (r.Position - myRoot.Position).Magnitude <= 45 then
                                TriggerInteractOnHorse(desc, r)
                            end
                        end
                    end
                end
            end)
        end

        if HubState.FeatureStates["Auto_Treadmill"] then
            pcall(function()
                local char = LocalPlayer.Character
                local hrp = char and char:FindFirstChild("HumanoidRootPart") :: BasePart?
                local hum = char and char:FindFirstChildOfClass("Humanoid")
                if not char or not hrp or not hum then return end

                local onTreadmill, beltPart = IsPlayerOnTreadmill(char, hrp)
                if onTreadmill then
                    hum.WalkSpeed = TreadmillBoostPower
                    -- Simulasikan lari cepat maju di atas treadmill tanpa terpental keluar
                    hum:Move(hrp.CFrame.LookVector, false)
                    if beltPart then
                        local dir = hrp.CFrame.LookVector
                        hrp.AssemblyLinearVelocity = Vector3.new(
                            dir.X * (TreadmillBoostPower * 0.35),
                            hrp.AssemblyLinearVelocity.Y,
                            dir.Z * (TreadmillBoostPower * 0.35)
                        )
                    end
                end
            end)
        end

        task.wait(0.25)
    end
end)

-- Daftarkan Cleanup Semua Fitur saat tombol (X) ditekan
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
        local targetHeight = HubState.Minimized and HEADER_HEIGHT or PANEL_HEIGHT
        MainPanel.Size = UDim2.fromOffset(PANEL_WIDTH, math.max(36, targetHeight - 14))
        TweenService:Create(
            MainPanel,
            TweenInfo.new(0.22, Enum.EasingStyle.Quart, Enum.EasingDirection.Out),
            { Size = UDim2.fromOffset(PANEL_WIDTH, targetHeight) }
        ):Play()
    else
        MainPanel.Visible = false
    end
end

local function ToggleMinimize()
    if not HubState.Alive then return end
    HubState.Minimized = not HubState.Minimized

    if HubState.Minimized then
        -- Menciutkan panel hanya menyisakan bar judul "BimSakSin Hub"
        MapSubtitleLabel.Visible = false
        HeaderDivider.Visible = false
        ContentContainer.Visible = false
        MinimizeBtn.Text = "+"

        TweenService:Create(
            MainPanel,
            TweenInfo.new(0.22, Enum.EasingStyle.Quart, Enum.EasingDirection.Out),
            { Size = UDim2.fromOffset(PANEL_WIDTH, 42) }
        ):Play()
        HeaderBar.Size = UDim2.new(1, 0, 0, 42)
    else
        -- Memulihkan ukuran panel penuh
        HeaderBar.Size = UDim2.new(1, 0, 0, HEADER_HEIGHT)
        MapSubtitleLabel.Visible = true
        HeaderDivider.Visible = true
        MinimizeBtn.Text = "-"

        local expandTween = TweenService:Create(
            MainPanel,
            TweenInfo.new(0.24, Enum.EasingStyle.Quart, Enum.EasingDirection.Out),
            { Size = UDim2.fromOffset(PANEL_WIDTH, PANEL_HEIGHT) }
        )
        expandTween:Play()
        expandTween.Completed:Once(function()
            if HubState.Alive and not HubState.Minimized then
                ContentContainer.Visible = true
            end
        end)
    end
end

-- Full Unload & Cleanup saat menekan (X): mematikan semua fitur & menghapus UI
local function DestroyHubCompletely()
    if not HubState.Alive then return end
    HubState.Alive = false

    -- 1. Matikan semua flag fitur yang sedang aktif
    for featureKey, _ in pairs(HubState.FeatureStates) do
        HubState.FeatureStates[featureKey] = false
    end

    -- 2. Jalankan seluruh fungsi pembersih fitur (speed, ESP, auto-farm, dll)
    for _, cleanupFn in pairs(HubState.FeatureCleanups) do
        pcall(cleanupFn)
    end
    table.clear(HubState.FeatureCleanups)

    -- 3. Putuskan semua event & render loop
    for _, conn in ipairs(HubState.Connections) do
        if conn and conn.Connected then
            conn:Disconnect()
        end
    end
    table.clear(HubState.Connections)

    -- 4. Hapus seluruh elemen UI dari layar
    if ScreenGui and ScreenGui.Parent then
        ScreenGui:Destroy()
    end
end

-- Klik Floating Toggle untuk membuka / menutup panel menu
BindConnection(FloatingToggle.MouseButton1Click:Connect(function()
    SetPanelOpen(not HubState.PanelVisible)
end))

-- Hover feedback halus untuk PC & tap feedback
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

--// 12. SMOOTH ANIMATION & LIVE ESP / FLY / STATS UPDATE LOOP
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

    -- 3. Animasi kepala kuda 3D di dalam Floating Toggle (anggukan & rotasi halus)
    local yaw = math.sin(ElapsedTime * 1.6) * math.rad(16)
    local pitch = math.cos(ElapsedTime * 2.2) * math.rad(6)
    local bobY = math.sin(ElapsedTime * 2.4) * 0.07
    HorseRig:PivotTo(CFrame.new(0, bobY, 0) * CFrame.Angles(pitch, yaw, 0))

    -- Ambil posisi karakter lokal untuk kalkulasi jarak real-time & pergerakan
    local myChar = LocalPlayer.Character
    local myRoot = myChar and myChar:FindFirstChild("HumanoidRootPart") :: BasePart?
    local myHum = myChar and myChar:FindFirstChildOfClass("Humanoid")
    local originPos = myRoot and myRoot.Position or (Camera and Camera.CFrame.Position)

    -- 4. Update Admin Smooth Analog Fly (Kiri-Kanan-Atas-Bawah-Maju mengikuti analog & kamera)
    if HubState.FeatureStates["Admin_Fly"] and myRoot and myHum and FlyBodyGyro and FlyBodyVel then
        local cam = workspace.CurrentCamera
        if cam then
            local moveDir = myHum.MoveDirection -- Mendukung analog layar sentuh (Android/iOS) & WASD (PC)
            local vertical = FlyVerticalInput

            if UserInputService:IsKeyDown(Enum.KeyCode.Space) then
                vertical += 1
            end
            if UserInputService:IsKeyDown(Enum.KeyCode.LeftShift) or UserInputService:IsKeyDown(Enum.KeyCode.LeftControl) then
                vertical -= 1
            end

            -- Arahkan kemiringan kamera + input vertikal halus
            local targetVel = (moveDir * FlySpeedValue) + Vector3.new(0, vertical * FlySpeedValue, 0)
            FlyBodyVel.Velocity = FlyBodyVel.Velocity:Lerp(targetVel, math.clamp(dt * 14, 0, 1))
            FlyBodyGyro.CFrame = FlyBodyGyro.CFrame:Lerp(cam.CFrame, math.clamp(dt * 16, 0, 1))
        end
    end

    -- 5. Pertahankan Unlimited WalkSpeed & JumpPower saat aktif
    if HubState.FeatureStates["Unlimited_Stats"] and myHum and not HubState.FeatureStates["Auto_Treadmill"] then
        if myHum.WalkSpeed ~= CustomWalkSpeed then
            myHum.WalkSpeed = CustomWalkSpeed
        end
        if myHum.JumpPower ~= CustomJumpPower then
            myHum.UseJumpPower = true
            myHum.JumpPower = CustomJumpPower
        end
    end

    -- 6. Update ESP Kuda Langka (RGB Doff Smooth + Jarak Real-time)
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
                entry.Highlight.FillColor = rgbFillDoff
                entry.Highlight.OutlineColor = rgbDoffColor

                if originPos then
                    local dist = math.floor((entry.RootPart.Position - originPos).Magnitude)
                    entry.InfoLabel.Text = string.format("%s [%dm]", entry.HorseName, dist)
                end
            end
        end
    end

    -- 7. Update Jarak ESP Pemain / Teman (Unlimited Range)
    if HubState.FeatureStates["ESP_Players"] then
        for plr, entry in pairs(PlayerEspRegistry) do
            local targetChar = plr.Character
            local targetRoot = targetChar and targetChar:FindFirstChild("HumanoidRootPart") :: BasePart?
            if targetChar and targetRoot and originPos then
                local dist = math.floor((targetRoot.Position - originPos).Magnitude)
                entry.DistLabel.Text = string.format("%dm", dist)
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
