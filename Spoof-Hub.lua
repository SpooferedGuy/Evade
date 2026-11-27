
local Build = loadstring(game:HttpGet("https://raw.githubusercontent.com/SpooferedGuy/UI-Library-Spoof/main/Ui-Library.lua"))()

local UI = Build({
    Title = "Spoof Hub, by SpooferedGuy",
    ScriptName = "SpoofHub - Movement",
})

local MovementTab = UI.CreateTab("Movement🏃")
local EspTab = UI.CreateTab("Esp")

--==============================================
-- SERVIÇOS
--==============================================
local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")
local TweenService = game:GetService("TweenService")

local LocalPlayer = Players.LocalPlayer
local PlayerGui = LocalPlayer:WaitForChild("PlayerGui")

--==============================================
-- CONFIG
--==============================================
local Config = {
    HoldToJump = false,
    AutoJumpGui = false,
    JumpBoost = false,
    Speed = 45,
}

--==============================================
-- RESTAURAR BOTÃO ORIGINAL AUTOMATICAMENTE
--==============================================
local function restaurarBotaoPulo()
    local touchGui = PlayerGui:FindFirstChild("TouchGui")

    if not touchGui then
        return
    end

    touchGui.Enabled = true

    local botao = touchGui:FindFirstChild("JumpButton", true)

    if botao then
        botao.Visible = true
        botao.Active = true

        pcall(function()
            botao.Interactable = true
        end)
    end
end

task.spawn(function()
    while true do
        restaurarBotaoPulo()
        task.wait(0.5)
    end
end)

--==============================================
-- ESTADO DO PERSONAGEM
--==============================================
local humanoid
local root
local attachment
local velocity
local segurando = false

local function removerVelocidade()
    if velocity then
        velocity:Destroy()
        velocity = nil
    end

    if attachment then
        attachment:Destroy()
        attachment = nil
    end
end

local function configurarPersonagem(character)
    removerVelocidade()

    humanoid = character:WaitForChild("Humanoid")
    root = character:WaitForChild("HumanoidRootPart")
end

if LocalPlayer.Character then
    configurarPersonagem(LocalPlayer.Character)
end

LocalPlayer.CharacterAdded:Connect(configurarPersonagem)

--==============================================
-- DETECÇÃO DO BOTÃO ORIGINAL
--==============================================
local botaoOriginal
local conexoesBotao = {}

local function desconectarBotao()
    for _, c in ipairs(conexoesBotao) do
        c:Disconnect()
    end

    table.clear(conexoesBotao)
    botaoOriginal = nil
    segurando = false
end

local function conectarBotao(botao)
    if botaoOriginal == botao then
        return
    end

    desconectarBotao()
    botaoOriginal = botao

    table.insert(conexoesBotao, botao.InputBegan:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.Touch
            or input.UserInputType == Enum.UserInputType.MouseButton1 then
            segurando = true
        end
    end))

    table.insert(conexoesBotao, botao.InputEnded:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.Touch
            or input.UserInputType == Enum.UserInputType.MouseButton1 then
            segurando = false
        end
    end))
end

task.spawn(function()
    while true do
        if Config.HoldToJump then
            local touchGui = PlayerGui:FindFirstChild("TouchGui")

            if touchGui then
                touchGui.Enabled = true

                local botao = touchGui:FindFirstChild("JumpButton", true)

                if botao then
                    botao.Visible = true
                    botao.Active = true
                    conectarBotao(botao)
                end
            end
        elseif botaoOriginal then
            desconectarBotao()
        end

        task.wait(0.2)
    end
end)

--==============================================
-- CRIAR VELOCIDADE HORIZONTAL
--==============================================
local function criarVelocity()
    if not root then
        return
    end

    if not attachment then
        attachment = Instance.new("Attachment")
        attachment.Parent = root
    end

    if not velocity then
        velocity = Instance.new("LinearVelocity")
        velocity.Attachment0 = attachment
        velocity.RelativeTo = Enum.ActuatorRelativeTo.World
        velocity.VelocityConstraintMode = Enum.VelocityConstraintMode.Plane
        velocity.PrimaryTangentAxis = Vector3.new(1, 0, 0)
        velocity.SecondaryTangentAxis = Vector3.new(0, 0, 1)
        velocity.MaxForce = math.huge
        velocity.Parent = root
    end

    return velocity
end

--==============================================
-- LOOP PRINCIPAL
--==============================================
RunService.Heartbeat:Connect(function()
    if not humanoid or not root or humanoid.Health <= 0 then
        removerVelocidade()
        return
    end

    local devePular =
        (Config.HoldToJump and segurando)
        or Config.AutoJumpGui

    if devePular and humanoid.FloorMaterial ~= Enum.Material.Air then
        humanoid:ChangeState(Enum.HumanoidStateType.Jumping)
    end

    local aplicarBoost = Config.JumpBoost and (
        (Config.HoldToJump and segurando)
        or Config.AutoJumpGui
    )

    if aplicarBoost then
        local vel = criarVelocity()
        local camera = workspace.CurrentCamera

        if vel and camera then
            local direcao = camera.CFrame.LookVector
            local horizontal = Vector3.new(direcao.X, 0, direcao.Z)

            if horizontal.Magnitude > 0 then
                horizontal = horizontal.Unit

                vel.PlaneVelocity = Vector2.new(
                    horizontal.X * Config.Speed,
                    horizontal.Z * Config.Speed
                )
            end
        end
    else
        removerVelocidade()
    end
end)

--==============================================
-- TOGGLES DA MOVEMENT TAB
--==============================================
MovementTab.AddToggle("Auto Jump (hold jump button)", false, function(value)
    Config.HoldToJump = value

    if not value then
        segurando = false
        desconectarBotao()
    end
end)

MovementTab.AddToggle("Jump Boost", false, function(value)
    Config.JumpBoost = value

    if not value then
        removerVelocidade()
    end
end)

MovementTab.AddSlider("Speed", 1, 100, 45, function(value)
    Config.Speed = value
end)

--==============================================
-- GUI FLUTUANTE
--==============================================
local FloatingGui

local function criarGuiFlutuante()
    if FloatingGui and FloatingGui.Parent then
        return
    end

    local gui = Instance.new("ScreenGui")
    gui.Name = "SpoofHub_AutoJumpGui"
    gui.ResetOnSpawn = false
    gui.DisplayOrder = 999999
    gui.IgnoreGuiInset = true
    gui.Parent = PlayerGui

    local frame = Instance.new("Frame")
    frame.Size = UDim2.fromOffset(120, 120)
    frame.Position = UDim2.new(0, 20, 0.5, -60)
    frame.BackgroundColor3 = Color3.fromRGB(25, 25, 30)
    frame.BorderSizePixel = 0
    frame.Active = true
    frame.Parent = gui

    local cornerF = Instance.new("UICorner")
    cornerF.CornerRadius = UDim.new(0, 10)
    cornerF.Parent = frame

    local strokeF = Instance.new("UIStroke")
    strokeF.Color = Color3.fromRGB(220, 50, 50)
    strokeF.Thickness = 1.5
    strokeF.Parent = frame

    local toggle = Instance.new("TextButton")
    toggle.Size = UDim2.new(1, -16, 1, -16)
    toggle.Position = UDim2.fromOffset(8, 8)
    toggle.BackgroundColor3 = Config.AutoJumpGui
        and Color3.fromRGB(220, 50, 50)
        or Color3.fromRGB(45, 45, 55)
    toggle.BorderSizePixel = 0
    toggle.Text = Config.AutoJumpGui and "ON" or "OFF"
    toggle.Font = Enum.Font.GothamBold
    toggle.TextSize = 32
    toggle.TextColor3 = Color3.fromRGB(255, 255, 255)
    toggle.AutoButtonColor = false
    toggle.Parent = frame

    local cornerT = Instance.new("UICorner")
    cornerT.CornerRadius = UDim.new(0, 8)
    cornerT.Parent = toggle

    local function tw(obj, props)
        TweenService:Create(
            obj,
            TweenInfo.new(0.15, Enum.EasingStyle.Quad, Enum.EasingDirection.Out),
            props
        ):Play()
    end

    toggle.MouseButton1Click:Connect(function()
        Config.AutoJumpGui = not Config.AutoJumpGui

        tw(toggle, {
            BackgroundColor3 = Config.AutoJumpGui
                and Color3.fromRGB(220, 50, 50)
                or Color3.fromRGB(45, 45, 55)
        })

        toggle.Text = Config.AutoJumpGui and "ON" or "OFF"
    end)

    local dragging, dragStart, startPos, moved

    toggle.InputBegan:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseButton1
            or input.UserInputType == Enum.UserInputType.Touch then

            dragging = true
            moved = false
            dragStart = input.Position
            startPos = frame.Position
        end
    end)

    UserInputService.InputChanged:Connect(function(input)
        if dragging and (
            input.UserInputType == Enum.UserInputType.MouseMovement
            or input.UserInputType == Enum.UserInputType.Touch
        ) then
            local delta = input.Position - dragStart

            if math.abs(delta.X) > 4 or math.abs(delta.Y) > 4 then
                moved = true
            end

            if moved then
                frame.Position = UDim2.new(
                    startPos.X.Scale,
                    startPos.X.Offset + delta.X,
                    startPos.Y.Scale,
                    startPos.Y.Offset + delta.Y
                )
            end
        end
    end)

    UserInputService.InputEnded:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseButton1
            or input.UserInputType == Enum.UserInputType.Touch then
            dragging = false
        end
    end)

    FloatingGui = gui
end

MovementTab.AddButton("Open Auto Jump GUI", function()
    criarGuiFlutuante()
end)


--==============================================
-- INFINITE SLIDE - SPOOF HUB
--==============================================

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local LocalPlayer = Players.LocalPlayer

local Core = {
    steps = {},
    preSteps = {},
    hooked = false
}

function Core.module(...)
    local node = ReplicatedStorage

    for _, name in ipairs({...}) do
        node = node and node:FindFirstChild(name)
    end

    return node
end

function Core.hook()
    if Core.hooked then
        return true
    end

    local moduleScript = Core.module(
        "Objects",
        "Game",
        "Character",
        "Client",
        "Movement"
    )

    if not moduleScript then
        warn("Infinite Slide: módulo Movement não encontrado")
        return false
    end

    local ok, Movement = pcall(require, moduleScript)

    if not ok
        or type(Movement) ~= "table"
        or type(Movement.Update) ~= "function" then
        warn("Infinite Slide: não foi possível acessar Movement.Update")
        return false
    end

    local old = Movement.Update

    Movement.Update = function(self, dt, ...)
        if self.Character == LocalPlayer.Character then
            for _, fn in pairs(Core.preSteps) do
                pcall(fn, self)
            end
        end

        local results = table.pack(old(self, dt, ...))

        if self.Character ~= LocalPlayer.Character then
            return table.unpack(results, 1, results.n)
        end

        local root = self.Character:FindFirstChild("HumanoidRootPart")
        local hum = self.Character:FindFirstChildOfClass("Humanoid")

        if not root or not hum or hum.Health <= 0 then
            return table.unpack(results, 1, results.n)
        end

        local okG, grounded = pcall(function()
            return self.DataRegistry:Get("Grounded")
        end)

        local ctx = {
            char = self.Character,
            root = root,
            hum = hum,
            dt = tonumber(dt) or 1/60,
            registry = self.DataRegistry,
            grounded = okG and grounded == true,
            jumpHeld = self.JumpHeldDown == true,
            movement = self,

            jump = function()
                pcall(function()
                    self:AttemptJump()
                end)
            end
        }

        for _, fn in pairs(Core.steps) do
            pcall(fn, ctx)
        end

        return table.unpack(results, 1, results.n)
    end

    Core.hooked = true
    return true
end

--==============================================
-- CONFIGURAÇÃO
--==============================================

local IS = {
    Enabled = false,
    Boost = 8,
    Applied = nil,
    ExitUntil = 0,
    Cap = 3000,
    Jumped = false,

    SLIDES = {
        Slide = true,
        EmotingSlide = true,
        CarrySlide = true
    }
}

function IS.crouchHeld(movement)
    local ok, held = pcall(function()
        return movement.DataRegistry:Get("CrouchKey")
    end)

    return ok and held == true
end

function IS.setFriction(movement, value)
    if IS.Applied == value then
        return
    end

    IS.Applied = value

    pcall(function()
        local stats = movement.MoveStats
        stats.Modifiers = stats.Modifiers or {}
        stats.Modifiers.Friction = value
        stats:Reset()
    end)
end

function IS.exitGuard(movement)
    local cap = IS.Cap

    local ok, v = pcall(function()
        return movement.DataRegistry:Get("Velocity")
    end)

    if ok and typeof(v) == "Vector3" and v.Magnitude > cap then
        pcall(function()
            movement.DataRegistry:Set("Velocity", v.Unit * cap)
        end)
    end

    local root = movement.Character
        and movement.Character:FindFirstChild("HumanoidRootPart")

    if not root then
        return
    end

    local av = root.AssemblyLinearVelocity
    local flat = Vector3.new(av.X, 0, av.Z)
    local vy = av.Y

    if movement.JumpHeldDown == true then
        IS.Jumped = true
    end

    if not IS.Jumped and vy > 4 then
        vy = 0
    end

    if flat.Magnitude > cap / 90 then
        flat = flat.Unit * (cap / 90)
    end

    root.AssemblyLinearVelocity = Vector3.new(
        flat.X,
        vy,
        flat.Z
    )
end

--==============================================
-- ETAPA ANTERIOR DO MOVIMENTO
--==============================================

Core.preSteps.infiniteSlide = function(movement)
    if not IS.Enabled then
        return
    end

    if os.clock() < IS.ExitUntil then
        pcall(IS.exitGuard, movement)
    end

    if IS.Applied == nil or IS.crouchHeld(movement) then
        return
    end

    IS.setFriction(movement, nil)

    pcall(function()
        local stats = movement.MoveStats.MoveStats

        IS.Cap =
            (tonumber(stats.Speed) or 1500)
            * (tonumber(stats.SprintCap) or 2)
    end)

    IS.Jumped = movement.JumpHeldDown == true
    IS.ExitUntil = os.clock() + 0.4

    pcall(IS.exitGuard, movement)
end

--==============================================
-- LÓGICA DO INFINITE SLIDE
--==============================================

Core.steps.infiniteSlide = function(ctx)
    local movement = ctx.movement

    if not movement then
        return
    end

    if not IS.Enabled then
        IS.setFriction(movement, nil)
        return
    end

    local state = movement.State

    local isSlide = IS.SLIDES[state] == true

    local sliding =
        isSlide
        and IS.crouchHeld(movement)

    IS.setFriction(
        movement,
        sliding and -IS.Boost or nil
    )
end

--==============================================
-- INICIALIZAÇÃO E TOGGLE
--==============================================

local hookSuccess = Core.hook()

MovementTab.AddToggle("Infinite Slide", false, function(value)
    if value and not hookSuccess then
        warn("Infinite Slide: não foi possível ativar o hook.")
        return
    end

    IS.Enabled = value

    if not value then
        IS.Applied = nil
    end
end)

--==============================================
-- ESP HEALTH 0 - TEXT
--==============================================

local Camera = workspace.CurrentCamera
local EspAtivo = false
local EspTexts = {}

local function criarTexto(player)
    local text = Drawing.new("Text")

    text.Visible = false
    text.Color = Color3.fromRGB(255, 0, 0)
    text.Size = 18
    text.Center = true
    text.Outline = true
    text.Text = "Downed"

    EspTexts[player] = text
    return text
end

local function removerTexto(player)
    local text = EspTexts[player]

    if text then
        text.Visible = false
        text:Remove()
        EspTexts[player] = nil
    end
end

local function atualizarTexto(player)
    local character = player.Character
    local humanoid = character and character:FindFirstChildOfClass("Humanoid")

    if not character or not humanoid or humanoid.Health > 0 then
        if EspTexts[player] then
            EspTexts[player].Visible = false
        end
        return
    end

    local rootPart = character:FindFirstChild("HumanoidRootPart")
    if not rootPart then return end

    local text = EspTexts[player] or criarTexto(player)

    local pos, onScreen = Camera:WorldToViewportPoint(
        rootPart.Position + Vector3.new(0, 4, 0)
    )

    text.Position = Vector2.new(pos.X, pos.Y)
    text.Visible = onScreen and pos.Z > 0
end

EspTab.AddToggle("ESP Health = 0 Text", false, function(value)
    EspAtivo = value

    if not value then
        for player in pairs(EspTexts) do
            removerTexto(player)
        end
    end
end)

RunService:BindToRenderStep(
    "SpoofHub_HealthZeroText",
    Enum.RenderPriority.Camera.Value + 1,
    function()
        Camera = workspace.CurrentCamera
        if not Camera then return end

        if EspAtivo then
            for _, player in ipairs(Players:GetPlayers()) do
                if player ~= LocalPlayer then
                    atualizarTexto(player)
                end
            end
        end
    end
)

Players.PlayerRemoving:Connect(removerTexto)
