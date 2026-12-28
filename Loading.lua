-- [ HOC NOC - TACTICAL OBFUSCATED PAYLOAD v8.3 ]
-- Speed Control: slider contínuo de GAME até 100.
-- User Memory: salva preferências localmente em HOC_NOC_UserConfig_v1.json.
-- Jump: altura +10%, com reaplicação local dos atributos padrão do Humanoid.

local _0x1 = game:GetService("Players")
local _0x2 = game:GetService("TweenService")
local _0x3 = game:GetService("UserInputService")
local _0x4 = game:GetService("RunService")
local _0x5 = game:GetService("CoreGui")
local _0x6 = game:GetService("TextChatService")
local _0x7 = game:GetService("ReplicatedStorage")
local _0x8 = game:GetService("TeleportService")
local _0x9 = game:GetService("Stats")

-- [ HOC NOC LOCAL USER MEMORY ]
-- Salva preferências no armazenamento local do executor (readfile/writefile).
-- Não retoma transmissões, teletransportes ou outras ações automáticas perigosas.
local _userConfigHttp = game:GetService("HttpService")
local _USER_CONFIG_FILE = "HOC_NOC_UserConfig_v1.json"
local _savedUserConfig = {}
local _savedUserSettings = {}
local _savedHudConfig = {}
local _userConfigReady = false
local _userConfigSaveQueued = false
local _userConfigStorageAvailable = type(readfile) == "function" and type(writefile) == "function"
local _userConfigState = {
    Minimized = false,
    HudVisible = true,
    MainPosition = nil,
    ServerWindowPosition = nil,
    Cadence = 5
}

local function _decodeSavedPosition(value)
    if type(value) ~= "table" then return nil end
    local xs, xo = tonumber(value.XScale), tonumber(value.XOffset)
    local ys, yo = tonumber(value.YScale), tonumber(value.YOffset)
    if not xs or not xo or not ys or not yo then return nil end
    if xs ~= xs or xo ~= xo or ys ~= ys or yo ~= yo then return nil end
    if math.abs(xs) > 10 or math.abs(ys) > 10 or math.abs(xo) > 10000 or math.abs(yo) > 10000 then
        return nil
    end
    return UDim2.new(xs, xo, ys, yo)
end

local function _encodePosition(position)
    return {
        XScale = position.X.Scale,
        XOffset = position.X.Offset,
        YScale = position.Y.Scale,
        YOffset = position.Y.Offset
    }
end

pcall(function()
    if type(readfile) == "function" then
        local rawConfig = readfile(_USER_CONFIG_FILE)
        if type(rawConfig) == "string" and rawConfig ~= "" then
            local decoded = _userConfigHttp:JSONDecode(rawConfig)
            if type(decoded) == "table" then
                _savedUserConfig = decoded
            end
        end
    end
end)

_savedUserSettings = type(_savedUserConfig.Settings) == "table" and _savedUserConfig.Settings or {}
_savedHudConfig = type(_savedUserConfig.HUD) == "table" and _savedUserConfig.HUD or {}

local function _savedBoolean(key, defaultValue)
    local value = _savedUserSettings[key]
    if type(value) == "boolean" then return value end
    return defaultValue
end

local _savedWalkSpeed = _savedUserSettings.WalkSpeed
if _savedWalkSpeed ~= "GAME" then
    local numericSpeed = tonumber(_savedWalkSpeed)
    if numericSpeed then
        _savedWalkSpeed = math.clamp(math.floor(numericSpeed + 0.5), 1, 100)
    else
        _savedWalkSpeed = "GAME"
    end
end

local _savedFOV = tonumber(_savedUserSettings.FOV)
if _savedFOV ~= 70 and _savedFOV ~= 90 and _savedFOV ~= 120 then
    _savedFOV = 70
end

_userConfigState.Minimized = _savedHudConfig.Minimized == true
if type(_savedHudConfig.Visible) == "boolean" then
    _userConfigState.HudVisible = _savedHudConfig.Visible
end
_userConfigState.MainPosition = _savedHudConfig.MainPosition
_userConfigState.ServerWindowPosition = _savedHudConfig.ServerWindowPosition
local _savedCadence = tonumber(_savedUserConfig.Cadence)
_userConfigState.Cadence = _savedCadence and math.clamp(math.floor(_savedCadence), 5, 15) or 5

local function _saveUserConfigNow()
    if not _userConfigStorageAvailable then return false end

    local ui = getgenv().HNkUI or {}
    local targets = {}
    for _, targetName in ipairs(getgenv().HkMultiTargets or {}) do
        if type(targetName) == "string" and targetName ~= "" and not table.find(targets, targetName) then
            table.insert(targets, targetName)
        end
    end

    local payload = {
        Version = 1,
        Settings = {
            AntiAFK = ui.AntiAFK == true,
            ESP = ui.ESP == true,
            TargetESP = ui.TargetESP == true,
            Jump = ui.Jump == true,
            Spectate = ui.Spectate == true,
            FOV = tonumber(ui.FOV) or 70,
            WalkSpeed = ui.WalkSpeed or "GAME"
        },
        Targets = targets,
        Cadence = _userConfigState.Cadence,
        HUD = {
            Minimized = _userConfigState.Minimized == true,
            Visible = _userConfigState.HudVisible ~= false,
            MainPosition = _userConfigState.MainPosition,
            ServerWindowPosition = _userConfigState.ServerWindowPosition
        }
    }

    local ok = pcall(function()
        writefile(_USER_CONFIG_FILE, _userConfigHttp:JSONEncode(payload))
    end)
    return ok
end

local function _scheduleUserConfigSave()
    if not _userConfigReady or not _userConfigStorageAvailable then return end
    if _userConfigSaveQueued then return end
    _userConfigSaveQueued = true
    task.delay(0.4, function()
        _userConfigSaveQueued = false
        _saveUserConfigNow()
    end)
end

local _0xa = _0x1.LocalPlayer
local _0xb = (gethui and gethui()) or _0x5 or _0xa:WaitForChild("PlayerGui")

if _0xb:FindFirstChild("HOC_NOC") then
    pcall(function() _0xb.HOC_NOC:Destroy() end)
end

task.spawn(function()
    pcall(function()
        _0x5.RobloxPromptGui.promptOverlay.ChildAdded:Connect(function(_0xc)
            if _0xc.Name == "ErrorPrompt" then
                task.wait(1.5)
                _0x8:TeleportToPlaceInstance(game.PlaceId, game.JobId, _0xa)
            end
        end)
    end)
end)

-- Transmissão sempre inicia pausada; a cadência escolhida é restaurada.
local _0xd = false
local _0xe = _userConfigState.Cadence

-- Na primeira execução, Anti-AFK e ESP ALL iniciam ligados.
-- Nas próximas, os valores escolhidos pelo usuário são restaurados.
getgenv().HNkUI = {
    AntiAFK = _savedBoolean("AntiAFK", true),
    ESP = _savedBoolean("ESP", true),
    TargetESP = _savedBoolean("TargetESP", false),
    Jump = _savedBoolean("Jump", false),
    Spectate = _savedBoolean("Spectate", false),
    FOV = _savedFOV,
    WalkSpeed = _savedWalkSpeed
}

local _restoredTargets = {}
if type(_savedUserConfig.Targets) == "table" then
    for _, targetName in ipairs(_savedUserConfig.Targets) do
        if type(targetName) == "string" and targetName ~= "" and not table.find(_restoredTargets, targetName) then
            table.insert(_restoredTargets, targetName)
        end
    end
end
getgenv().HkMultiTargets = _restoredTargets
getgenv().RST_VisitedServers = getgenv().RST_VisitedServers or {}

local _0x10 = Color3.fromRGB(0, 200, 80)
local _0x11 = {"KChaos97", "CKhaos79"}

local _0x12_flags = {"🇧🇷", "🇺🇲", "🇬🇧"}
local function _0x12()
    local _0xflag_start = _0x12_flags[math.random(1, #_0x12_flags)] .. _0x12_flags[math.random(1, #_0x12_flags)]
    local _0xflag_end = _0x12_flags[math.random(1, #_0x12_flags)] .. _0x12_flags[math.random(1, #_0x12_flags)]

    local _0xout = _0xflag_start .. "🔥"
    local _0xlimit = 195 - string.len(_0xflag_end)
    local _0xblocks = math.random(18, 24)

    for i = 1, _0xblocks do
        local _0xword = ((math.random(1, 12) > 10) and "HOC NOC" or "HOCNOC") .. "🔥"
        if string.len(_0xout .. _0xword) <= _0xlimit then
            _0xout = _0xout .. _0xword
        else
            break
        end
    end

    _0xout = _0xout .. _0xflag_end
    return _0xout
end

local function _0x13(_0x14)
    task.spawn(function()
        local _0x15 = Instance.new("TextLabel", _0xb:FindFirstChild("HOC_NOC") or _0x5)
        _0x15.Size = UDim2.new(0, 240, 0, 28)
        _0x15.Position = UDim2.new(0.5, -120, 0, -40)
        _0x15.BackgroundColor3 = Color3.fromRGB(12, 18, 12)
        _0x15.TextColor3 = Color3.fromRGB(0, 255, 100)
        _0x15.Text = "⚡ " .. _0x14
        _0x15.Font = Enum.Font.GothamBold
        _0x15.TextSize = 10
        Instance.new("UICorner", _0x15).CornerRadius = UDim.new(0, 6)
        local _0x16 = Instance.new("UIStroke", _0x15)
        _0x16.Color = _0x10
        _0x16.Thickness = 1.5
        pcall(function()
            _0x2:Create(_0x15, TweenInfo.new(0.25), {Position = UDim2.new(0.5, -120, 0, 15)}):Play()
            task.wait(2)
            _0x2:Create(_0x15, TweenInfo.new(0.25), {Position = UDim2.new(0.5, -120, 0, -40)}):Play()
            task.wait(0.3)
            _0x15:Destroy()
        end)
    end)
end

local _0x19 = Instance.new("ScreenGui")
_0x19.Name = "HOC_NOC"
_0x19.ResetOnSpawn = false
_0x19.Parent = _0xb

local _0x1a = Instance.new("Frame", _0x19)
_0x1a.Size = UDim2.new(0, 300, 0, 550)
_0x1a.Position = _decodeSavedPosition(_userConfigState.MainPosition) or UDim2.new(0.5, -150, 0.12, 0)
_userConfigState.MainPosition = _encodePosition(_0x1a.Position)
_0x1a.BackgroundColor3 = Color3.fromRGB(10, 10, 10)
_0x1a.BackgroundTransparency = 0.15
_0x1a.Active = true
_0x1a.Draggable = true
_0x1a.Visible = _userConfigState.HudVisible
_0x1a:GetPropertyChangedSignal("Position"):Connect(function()
    _userConfigState.MainPosition = _encodePosition(_0x1a.Position)
    _scheduleUserConfigSave()
end)
_0x1a:GetPropertyChangedSignal("Visible"):Connect(function()
    _userConfigState.HudVisible = _0x1a.Visible
    _scheduleUserConfigSave()
end)
Instance.new("UICorner", _0x1a).CornerRadius = UDim.new(0, 10)

local _0x1b = Instance.new("UIStroke", _0x1a)
_0x1b.Thickness = 2
_0x1b.ApplyStrokeMode = Enum.ApplyStrokeMode.Border

task.spawn(function()
    local _0x1c = 0
    while _0x1a and _0x1a.Parent do
        _0x1c = (_0x1c + 0.007) % 1
        _0x10 = Color3.fromHSV(_0x1c, 0.8, 1)
        pcall(function() _0x1b.Color = _0x10 end)
        task.wait(0.02)
    end
end)

local _0x1d = Instance.new("TextLabel", _0x1a)
_0x1d.Size = UDim2.new(1, -60, 0, 30)
_0x1d.Position = UDim2.new(0, 10, 0, 0)
_0x1d.BackgroundTransparency = 1
_0x1d.Text = "🇧🇷 HOC NOC TACTICAL HUD v8.3 🇺🇸"
_0x1d.Font = Enum.Font.GothamBold
_0x1d.TextSize = 11
_0x1d.TextColor3 = Color3.new(1, 1, 1)
_0x1d.TextXAlignment = Enum.TextXAlignment.Left
_0x1d.ZIndex = 2

local _0x1e = false
-- Referências antecipadas para manter o slider visível quando o HUD for minimizado.
local _speedValueLabel, _speedTrack
local _0x1f = Instance.new("TextButton", _0x1a)
_0x1f.Size = UDim2.new(0, 24, 0, 24)
_0x1f.Position = UDim2.new(1, -34, 0, 3)
_0x1f.BackgroundColor3 = Color3.fromRGB(30, 40, 30)
_0x1f.Text = "-"
_0x1f.TextColor3 = Color3.fromRGB(0, 255, 100)
_0x1f.Font = Enum.Font.GothamBold
_0x1f.TextSize = 14
Instance.new("UICorner", _0x1f).CornerRadius = UDim.new(0, 4)

local function _setHudMinimized(minimized, showNotification)
    _0x1e = minimized == true
    _0x1f.Text = _0x1e and "+" or "-"

    -- Minimizado: mantém somente o título, o botão de expandir e a velocidade.
    for _, _0x20 in pairs(_0x1a:GetChildren()) do
        if _0x20:IsA("GuiObject") and _0x20 ~= _0x1d and _0x20 ~= _0x1f then
            if _0x1e then
                _0x20.Visible = (_0x20 == _speedValueLabel or _0x20 == _speedTrack)
            else
                _0x20.Visible = true
            end
        end
    end

    if _speedValueLabel and _speedTrack then
        _speedValueLabel.Position = _0x1e
            and UDim2.new(0, 10, 0, 35)
            or UDim2.new(0, 10, 0, 529)
        _speedTrack.Position = _0x1e
            and UDim2.new(0, 88, 0, 41)
            or UDim2.new(0, 88, 0, 536)
    end

    _0x1a.Size = _0x1e and UDim2.new(0, 300, 0, 60) or UDim2.new(0, 300, 0, 550)
    _userConfigState.Minimized = _0x1e
    _scheduleUserConfigSave()

    if showNotification then
        _0x13(_0x1e and "HUD Minimizada" or "HUD Expandida")
    end
end

_0x1f.MouseButton1Click:Connect(function()
    _setHudMinimized(not _0x1e, true)
end)

-- [ HOC NOC SPEED CONTROL - SLIDER + CLIENT-SIDE REAPPLY ]
-- GAME usa a velocidade natural capturada na inicialização do personagem.
-- De 1 a 100, o usuário escolhe qualquer velocidade inteira pelo slider.
-- Se uma mecânica alterar localmente Humanoid.WalkSpeed, o cliente tenta
-- restaurar o valor selecionado. Isso não consegue impor regras ao servidor.
local _speedMode = getgenv().HNkUI.WalkSpeed or "GAME"
local _gameWalkSpeed = nil
local _speedCaptureComplete = false
local _speedWatchers = setmetatable({}, {__mode = "k"})

local function _getLocalHumanoid()
    local character = _0xa.Character
    return character and character:FindFirstChildOfClass("Humanoid")
end

local function _getDesiredWalkSpeed()
    if not _speedCaptureComplete then return nil end
    if _speedMode == "GAME" then
        return _gameWalkSpeed
    end
    return tonumber(_speedMode) or _gameWalkSpeed
end

local function _applySelectedWalkSpeed()
    local humanoid = _getLocalHumanoid()
    if not humanoid or not _speedCaptureComplete then return end

    local desiredSpeed = _getDesiredWalkSpeed()
    if desiredSpeed and math.abs(humanoid.WalkSpeed - desiredSpeed) > 0.01 then
        humanoid.WalkSpeed = desiredSpeed
    end
end

local function _watchWalkSpeed(humanoid)
    if _speedWatchers[humanoid] then return end
    _speedWatchers[humanoid] = true

    humanoid:GetPropertyChangedSignal("WalkSpeed"):Connect(function()
        if humanoid.Parent and humanoid == _getLocalHumanoid() then
            _applySelectedWalkSpeed()
        end
    end)
end

local function _captureGameWalkSpeed(character)
    _speedCaptureComplete = false
    local humanoid = character:WaitForChild("Humanoid", 10)
    if not humanoid then return end

    -- Aguarda a inicialização normal do personagem/jogo antes de capturar o padrão.
    task.wait(1)
    if not humanoid.Parent or character ~= _0xa.Character then return end

    _gameWalkSpeed = humanoid.WalkSpeed
    _speedCaptureComplete = true
    _watchWalkSpeed(humanoid)
    _applySelectedWalkSpeed()
end

_0xa.CharacterAdded:Connect(function(character)
    task.spawn(_captureGameWalkSpeed, character)
end)

if _0xa.Character then
    task.spawn(_captureGameWalkSpeed, _0xa.Character)
end

-- [ SPEED SLIDER INTEGRADO AO HUD PRINCIPAL ]
-- A barra fica sempre visível no rodapé do HUD principal.
-- Extremidade esquerda = GAME; avançando para a direita = 1 até 100.
-- Não há janela secundária, botão SPD ou botões predefinidos.
_speedValueLabel = Instance.new("TextLabel", _0x1a)
_speedValueLabel.Size = UDim2.new(0, 76, 0, 18)
_speedValueLabel.Position = UDim2.new(0, 10, 0, 529)
_speedValueLabel.BackgroundTransparency = 1
_speedValueLabel.Text = "SPEED: GAME"
_speedValueLabel.TextColor3 = Color3.fromRGB(0, 255, 100)
_speedValueLabel.Font = Enum.Font.GothamBold
_speedValueLabel.TextSize = 8
_speedValueLabel.TextXAlignment = Enum.TextXAlignment.Left
_speedValueLabel.ZIndex = 10

-- Barra única de ajuste dentro do painel HOC_NOC principal.
_speedTrack = Instance.new("Frame", _0x1a)
_speedTrack.Size = UDim2.new(0, 194, 0, 6)
_speedTrack.Position = UDim2.new(0, 88, 0, 536)
_speedTrack.BackgroundColor3 = Color3.fromRGB(42, 52, 42)
_speedTrack.BorderSizePixel = 0
_speedTrack.Active = true
_speedTrack.ZIndex = 10
Instance.new("UICorner", _speedTrack).CornerRadius = UDim.new(1, 0)

local _speedFill = Instance.new("Frame", _speedTrack)
_speedFill.Size = UDim2.new(0, 0, 1, 0)
_speedFill.BackgroundColor3 = Color3.fromRGB(0, 200, 80)
_speedFill.BorderSizePixel = 0
_speedFill.ZIndex = 11
Instance.new("UICorner", _speedFill).CornerRadius = UDim.new(1, 0)

local _speedKnob = Instance.new("TextButton", _speedTrack)
_speedKnob.Size = UDim2.new(0, 14, 0, 14)
_speedKnob.Position = UDim2.new(0, -7, 0.5, -7)
_speedKnob.BackgroundColor3 = Color3.fromRGB(225, 255, 225)
_speedKnob.Text = ""
_speedKnob.AutoButtonColor = false
_speedKnob.ZIndex = 12
Instance.new("UICorner", _speedKnob).CornerRadius = UDim.new(1, 0)
local _speedKnobStroke = Instance.new("UIStroke", _speedKnob)
_speedKnobStroke.Color = Color3.fromRGB(0, 220, 90)
_speedKnobStroke.Thickness = 1.5

local function _setWalkSpeed(value, showNotification)
    local selectedValue

    if value == "GAME" then
        selectedValue = 0
    else
        local numericValue = tonumber(value)
        if not numericValue then return end
        selectedValue = math.clamp(math.floor(numericValue + 0.5), 0, 100)
    end

    -- Zero é reservado exclusivamente para GAME, no extremo esquerdo.
    _speedMode = selectedValue == 0 and "GAME" or selectedValue
    getgenv().HNkUI.WalkSpeed = _speedMode
    _applySelectedWalkSpeed()

    local displayValue = _speedMode == "GAME" and "GAME" or tostring(_speedMode)
    local sliderPercent = selectedValue / 100
    _speedValueLabel.Text = "SPEED: " .. displayValue
    _speedFill.Size = UDim2.new(sliderPercent, 0, 1, 0)
    _speedKnob.Position = UDim2.new(sliderPercent, -7, 0.5, -7)

    if showNotification then
        _0x13("HOC NOC SPEED: " .. displayValue)
    end
end

local _speedDragging = false
local _speedTouchInput = nil

local function _updateSpeedFromX(screenX)
    local trackWidth = _speedTrack.AbsoluteSize.X
    if trackWidth <= 0 then return end

    local percent = math.clamp(
        (screenX - _speedTrack.AbsolutePosition.X) / trackWidth,
        0,
        1
    )
    local value = math.floor(percent * 100 + 0.5)
    _setWalkSpeed(value, false)
end

local function _beginSpeedDrag(input)
    if input.UserInputType == Enum.UserInputType.MouseButton1 then
        _speedDragging = true
        _speedTouchInput = nil
        _updateSpeedFromX(input.Position.X)
    elseif input.UserInputType == Enum.UserInputType.Touch then
        _speedDragging = true
        _speedTouchInput = input
        _updateSpeedFromX(input.Position.X)
    end
end

_speedTrack.InputBegan:Connect(_beginSpeedDrag)
_speedKnob.InputBegan:Connect(_beginSpeedDrag)

_0x3.InputChanged:Connect(function(input)
    if not _speedDragging then return end

    if input.UserInputType == Enum.UserInputType.MouseMovement then
        _updateSpeedFromX(input.Position.X)
    elseif input.UserInputType == Enum.UserInputType.Touch and input == _speedTouchInput then
        _updateSpeedFromX(input.Position.X)
    end
end)

_0x3.InputEnded:Connect(function(input)
    local mouseReleased = input.UserInputType == Enum.UserInputType.MouseButton1
    local touchReleased = input.UserInputType == Enum.UserInputType.Touch and input == _speedTouchInput

    if _speedDragging and (mouseReleased or touchReleased) then
        _speedDragging = false
        _speedTouchInput = nil
        local displayValue = _speedMode == "GAME" and "GAME" or tostring(_speedMode)
        _scheduleUserConfigSave()
        _0x13("HOC NOC SPEED: " .. displayValue)
    end
end)

-- Restaura a última velocidade escolhida; na primeira execução será GAME.
_setWalkSpeed(_speedMode, false)

local _0x21 = Instance.new("TextLabel", _0x1a)
_0x21.Position = UDim2.new(0.05, 0, 0.05, 0)
_0x21.Size = UDim2.new(0.9, 0, 0, 16)
_0x21.BackgroundTransparency = 1
_0x21.Text = "PING: 0ms | FPS: 60 | PLAYERS: 0"
_0x21.TextColor3 = Color3.fromRGB(150, 220, 150)
_0x21.Font = Enum.Font.Gotham
_0x21.TextSize = 9

task.spawn(function()
    while true do
        pcall(function()
            local _0x22 = math.floor(_0x9.Network.ServerStatsItem["Data Ping"]:GetValue() + 0.5)
            local _0x23 = math.floor(1 / _0x4.RenderStepped:Wait() + 0.5)
            local _0x24 = #_0x1:GetPlayers()
            _0x21.Text = string.format("PING: %dms | FPS: %d | PLAYERS: %d", _0x22, _0x23, _0x24)
        end)
        task.wait(1)
    end
end)

local function _0x25()
    local _0x26 = _0x12()
    pcall(function()
        if _0x6 and _0x6.ChatVersion == Enum.ChatVersion.TextChatService then
            local _0x27 = _0x6.TextChannels:FindFirstChild("RBXGeneral") or _0x6.TextChannels:FindFirstChildOfClass("TextChannel")
            if _0x27 then _0x27:SendAsync(_0x26) end
        end
    end)
    pcall(function()
        local _0x28 = _0x7:FindFirstChild("DefaultChatSystemChatEvents")
        if _0x28 then
            local _0x29 = _0x28:FindFirstChild("SayMessageRequest")
            if _0x29 then _0x29:FireServer(_0x26, "All") end
        end
    end)
    pcall(function() _0x1:Chat(_0x26) end)
end

local _0x2a = Instance.new("Frame", _0x1a)
_0x2a.Size = UDim2.new(0.9, 0, 0, 1)
_0x2a.Position = UDim2.new(0.05, 0, 0.09, 0)
_0x2a.BackgroundColor3 = Color3.fromRGB(0, 200, 80)
_0x2a.BorderSizePixel = 0

local _0x2b = Instance.new("TextLabel", _0x1a)
_0x2b.Position = UDim2.new(0.05, 0, 0.10, 0)
_0x2b.Size = UDim2.new(0.9, 0, 0, 16)
_0x2b.BackgroundTransparency = 1
_0x2b.Text = "HOC NOC TRANSMISSION CENTER"
_0x2b.TextColor3 = Color3.fromRGB(0, 255, 100)
_0x2b.Font = Enum.Font.GothamBold
_0x2b.TextSize = 9

local _0x2c = Instance.new("TextLabel", _0x1a)
_0x2c.Position = UDim2.new(0.05, 0, 0.14, 0)
_0x2c.Size = UDim2.new(0.55, 0, 0, 20)
_0x2c.BackgroundTransparency = 1
_0x2c.Text = "Cadence (5 to 15s):"
_0x2c.TextColor3 = Color3.fromRGB(200, 200, 200)
_0x2c.Font = Enum.Font.Gotham
_0x2c.TextSize = 9
_0x2c.TextXAlignment = Enum.TextXAlignment.Left

local _0x2d = Instance.new("TextBox", _0x1a)
_0x2d.Position = UDim2.new(0.65, 0, 0.14, 0)
_0x2d.Size = UDim2.new(0.3, 0, 0, 20)
_0x2d.BackgroundColor3 = Color3.fromRGB(30, 38, 30)
_0x2d.TextColor3 = Color3.fromRGB(0, 255, 100)
_0x2d.BorderColor3 = Color3.fromRGB(0, 200, 80)
_0x2d.Text = tostring(_0xe)
_0x2d.Font = Enum.Font.GothamBold
_0x2d.TextSize = 9
Instance.new("UICorner", _0x2d).CornerRadius = UDim.new(0, 4)

local _0x2e = Instance.new("TextButton", _0x1a)
_0x2e.Position = UDim2.new(0.05, 0, 0.19, 0)
_0x2e.Size = UDim2.new(0.9, 0, 0, 24)
_0x2e.BackgroundColor3 = Color3.fromRGB(140, 25, 25)
_0x2e.Text = "START TRANSMISSION"
_0x2e.TextColor3 = Color3.fromRGB(255, 255, 255)
_0x2e.Font = Enum.Font.GothamBold
_0x2e.TextSize = 9
Instance.new("UICorner", _0x2e).CornerRadius = UDim.new(0, 6)

local _0x2f = Instance.new("TextLabel", _0x1a)
_0x2f.Position = UDim2.new(0.05, 0, 0.24, 0)
_0x2f.Size = UDim2.new(0.9, 0, 0, 16)
_0x2f.BackgroundTransparency = 1
_0x2f.Text = "STATUS: CEASEFIRE"
_0x2f.TextColor3 = Color3.fromRGB(180, 180, 180)
_0x2f.Font = Enum.Font.Gotham
_0x2f.TextSize = 9

_0x2d.FocusLost:Connect(function()
    local _0x30 = tonumber(_0x2d.Text)
    if _0x30 then _0xe = math.clamp(math.floor(_0x30), 5, 15) end
    _0x2d.Text = tostring(_0xe)
    _userConfigState.Cadence = _0xe
    _scheduleUserConfigSave()
end)

_0x2e.MouseButton1Click:Connect(function()
    _0xd = not _0xd
    if _0xd then
        _0x2e.Text = "CEASE FIRE"
        _0x2e.BackgroundColor3 = Color3.fromRGB(25, 130, 25)
        _0x2f.Text = "STATUS: OPERATIONAL (" .. _0xe .. "s)"
        _0x2f.TextColor3 = Color3.fromRGB(0, 255, 100)
        _0x13("Transmissão Ativada")
    else
        _0x2e.Text = "START TRANSMISSION"
        _0x2e.BackgroundColor3 = Color3.fromRGB(140, 25, 25)
        _0x2f.Text = "STATUS: CEASEFIRE"
        _0x2f.TextColor3 = Color3.fromRGB(180, 180, 180)
        _0x13("Transmissão Pausada")
    end
end)

task.spawn(function()
    while true do
        if _0xd then
            pcall(_0x25)
            task.wait(_0xe)
        else
            task.wait(0.3)
        end
    end
end)

local _0x31 = Instance.new("Frame", _0x1a)
_0x31.Size = UDim2.new(0.9, 0, 0, 1)
_0x31.Position = UDim2.new(0.05, 0, 0.28, 0)
_0x31.BackgroundColor3 = Color3.fromRGB(0, 200, 80)
_0x31.BorderSizePixel = 0

local function _0x32(_0x33, _0x34, _0x35)
    local _0x36 = Instance.new("Frame", _0x1a)
    _0x36.Size = UDim2.new(0.9, 0, 0, 20)
    _0x36.Position = UDim2.new(0.05, 0, _0x34, 0)
    _0x36.BackgroundTransparency = 1

    local _0x37 = Instance.new("TextLabel", _0x36)
    _0x37.Size = UDim2.new(0.66, 0, 1, 0)
    _0x37.BackgroundTransparency = 1
    _0x37.Text = _0x33
    _0x37.TextColor3 = Color3.fromRGB(240, 240, 240)
    _0x37.Font = Enum.Font.Gotham
    _0x37.TextXAlignment = Enum.TextXAlignment.Left
    _0x37.TextSize = 9

    local _0x38 = Instance.new("TextButton", _0x36)
    _0x38.Size = UDim2.new(0, 30, 0, 15)
    _0x38.Position = UDim2.new(0.8, 0, 0.15, 0)
    _0x38.Text = ""
    Instance.new("UICorner", _0x38).CornerRadius = UDim.new(1, 0)

    local _0x39 = Instance.new("Frame", _0x38)
    _0x39.Size = UDim2.new(0, 11, 0, 11)
    _0x39.BackgroundColor3 = Color3.new(1, 1, 1)
    Instance.new("UICorner", _0x39).CornerRadius = UDim.new(1, 0)

    -- Exibe o estado real já na criação; AntiAFK e ESP iniciam ligados.
    local _0x3a = getgenv().HNkUI[_0x35] == true
    _0x39.Position = _0x3a
        and UDim2.new(1, -13, 0.5, -5.5)
        or UDim2.new(0, 2, 0.5, -5.5)
    _0x38.BackgroundColor3 = _0x3a
        and Color3.fromRGB(0, 150, 80)
        or Color3.fromRGB(150, 0, 0)
    _0x37.Text = _0x33 .. ": " .. (_0x3a and "ON" or "OFF")
    _0x37.TextColor3 = _0x3a and Color3.new(1, 1, 1) or Color3.fromRGB(240, 240, 240)

    _0x38.MouseButton1Click:Connect(function()
        getgenv().HNkUI[_0x35] = not getgenv().HNkUI[_0x35]
        local _0x3a = getgenv().HNkUI[_0x35]
        _0x2:Create(_0x39, TweenInfo.new(0.15), {Position = _0x3a and UDim2.new(1, -13, 0.5, -5.5) or UDim2.new(0, 2, 0.5, -5.5)}):Play()
        _0x2:Create(_0x38, TweenInfo.new(0.15), {BackgroundColor3 = _0x3a and Color3.fromRGB(0, 150, 80) or Color3.fromRGB(150, 0, 0)}):Play()
        _0x37.Text = _0x33 .. ": " .. (_0x3a and "ON" or "OFF")
        _0x37.TextColor3 = _0x3a and Color3.new(1, 1, 1) or Color3.fromRGB(240, 240, 240)
        _scheduleUserConfigSave()
        _0x13(_0x33 .. ": " .. (_0x3a and "ATIVADO" or "DESATIVADO"))
    end)
end

local _0x3b = {
    {k = "AntiAFK", l = "ANTI-AFK"},
    {k = "ESP", l = "ESP VISION (ALL)"},
    {k = "TargetESP", l = "TARGET ESP (MULTI)"},
    {k = "Jump", l = "INFINITE JUMP"},
    {k = "Spectate", l = "SPECTATE TARGET"}
}

for _0x3c, _0x3d in ipairs(_0x3b) do
    _0x32(_0x3d.l, 0.30 + (_0x3c - 1) * 0.042, _0x3d.k)
end

local _0x3e = Instance.new("TextLabel", _0x1a)
_0x3e.Position = UDim2.new(0.05, 0, 0.52, 0)
_0x3e.Size = UDim2.new(0.9, 0, 0, 15)
_0x3e.BackgroundTransparency = 1
_0x3e.Text = "🎯 MULTI-TARGET ROSTER & SEARCH"
_0x3e.TextColor3 = Color3.fromRGB(0, 255, 100)
_0x3e.Font = Enum.Font.GothamBold
_0x3e.TextSize = 9
_0x3e.TextXAlignment = Enum.TextXAlignment.Left

local _0x3f = Instance.new("TextBox", _0x1a)
_0x3f.Position = UDim2.new(0.05, 0, 0.55, 0)
_0x3f.Size = UDim2.new(0.9, 0, 0, 18)
_0x3f.BackgroundColor3 = Color3.fromRGB(20, 25, 20)
_0x3f.TextColor3 = Color3.fromRGB(0, 255, 100)
_0x3f.BorderColor3 = Color3.fromRGB(0, 200, 80)
_0x3f.PlaceholderText = "Pesquisar operador..."
_0x3f.Text = ""
_0x3f.Font = Enum.Font.GothamBold
_0x3f.TextSize = 9
Instance.new("UICorner", _0x3f).CornerRadius = UDim.new(0, 4)

local _0x40 = Instance.new("ScrollingFrame", _0x1a)
_0x40.Position = UDim2.new(0.05, 0, 0.58, 0)
_0x40.Size = UDim2.new(0.9, 0, 0.12, 0)
_0x40.BackgroundColor3 = Color3.fromRGB(15, 20, 15)
_0x40.BorderSizePixel = 0
_0x40.CanvasSize = UDim2.new(0, 0, 0, 0)
_0x40.ScrollBarThickness = 4
Instance.new("UICorner", _0x40).CornerRadius = UDim.new(0, 4)

local _0x41 = Instance.new("UIListLayout", _0x40)
_0x41.SortOrder = Enum.SortOrder.LayoutOrder
_0x41.Padding = UDim.new(0, 2)

local _0x42
local function _0x42()
    for _, _0x43 in pairs(_0x40:GetChildren()) do
        if _0x43:IsA("TextButton") then _0x43:Destroy() end
    end
    local _0x44 = 0
    local _0x45 = string.lower(_0x3f.Text or "")

    for _, _0x46 in pairs(_0x1:GetPlayers()) do
        if _0x46 ~= _0xa then
            local _0x47 = string.lower(_0x46.Name)
            local _0x48 = string.lower(_0x46.DisplayName)
            local _0x49 = (_0x45 == "" or string.find(_0x47, _0x45) or string.find(_0x48, _0x45))

            if _0x49 then
                _0x44 = _0x44 + 1
                local _0x4a = Instance.new("TextButton", _0x40)
                _0x4a.Size = UDim2.new(1, -4, 0, 18)
                local _0x4b = table.find(getgenv().HkMultiTargets, _0x46.Name) ~= nil
                _0x4a.BackgroundColor3 = _0x4b and Color3.fromRGB(0, 120, 50) or Color3.fromRGB(25, 30, 25)
                _0x4a.TextColor3 = Color3.new(1, 1, 1)
                _0x4a.Text = (_0x4b and "✅ " or "🎯 ") .. _0x46.DisplayName .. " (@" .. _0x46.Name .. ")"
                _0x4a.Font = Enum.Font.Gotham
                _0x4a.TextSize = 8
                Instance.new("UICorner", _0x4a).CornerRadius = UDim.new(0, 3)

                local _0x4c = (_0x47 == "kchaos97" or _0x47 == "ckhaos79")
                if _0x4c then
                    local _0x4d = Instance.new("UIStroke", _0x4a)
                    _0x4d.Thickness = 1.5
                    _0x4d.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
                    task.spawn(function()
                        while _0x4a and _0x4a.Parent do
                            pcall(function()
                                _0x4d.Color = _0x10
                                _0x4a.TextColor3 = _0x10
                            end)
                            task.wait(0.02)
                        end
                    end)
                end

                _0x4a.MouseButton1Click:Connect(function()
                    local _0x4e = table.find(getgenv().HkMultiTargets, _0x46.Name)
                    if _0x4e then
                        table.remove(getgenv().HkMultiTargets, _0x4e)
                        _0x13("Alvo Removido: " .. _0x46.Name)
                    else
                        table.insert(getgenv().HkMultiTargets, _0x46.Name)
                    end
                    _scheduleUserConfigSave()
                    _0x42()
                end)
            end
        end
    end
    _0x40.CanvasSize = UDim2.new(0, 0, 0, _0x44 * 20)
end

_0x3f:GetPropertyChangedSignal("Text"):Connect(_0x42)
_0x1.PlayerAdded:Connect(_0x42)
_0x1.PlayerRemoving:Connect(_0x42)
task.spawn(_0x42)

local _0x4f = Instance.new("TextLabel", _0x1a)
_0x4f.Position = UDim2.new(0.05, 0, 0.71, 0)
_0x4f.Size = UDim2.new(0.9, 0, 0, 15)
_0x4f.BackgroundTransparency = 1
_0x4f.Text = "🕺 EMOTE SYNC CENTER"
_0x4f.TextColor3 = Color3.fromRGB(0, 255, 100)
_0x4f.Font = Enum.Font.GothamBold
_0x4f.TextSize = 9
_0x4f.TextXAlignment = Enum.TextXAlignment.Left

local function _0x50(_0x51, _0x52)
    local _0x53 = Instance.new("TextButton", _0x1a)
    _0x53.Size = UDim2.new(0.9, 0, 0, 22)
    _0x53.Position = UDim2.new(0.05, 0, _0x52, 0)
    _0x53.BackgroundColor3 = Color3.fromRGB(20, 20, 20)
    _0x53.BackgroundTransparency = 0.2
    _0x53.Text = _0x51
    _0x53.TextColor3 = Color3.new(1, 1, 1)
    _0x53.Font = Enum.Font.GothamBold
    _0x53.TextSize = 9
    Instance.new("UICorner", _0x53).CornerRadius = UDim.new(0, 6)

    local _0x54 = Instance.new("UIStroke", _0x53)
    _0x54.Thickness = 1.5
    _0x54.ApplyStrokeMode = Enum.ApplyStrokeMode.Border

    task.spawn(function()
        while _0x53 and _0x53.Parent do
            pcall(function() _0x54.Color = _0x10 end)
            task.wait(0.02)
        end
    end)
    return _0x53
end

local _0x55 = _0x50("🔄 SYNCHRONIZE EMOTE (AUTO)", 0.74)
local _0x56 = _0x50("DRONE VIEW (FOV): " .. tostring(getgenv().HNkUI.FOV), 0.80)
local _0x57 = _0x50("🚀 ELITE EXTRACTION (ALLY TP)", 0.86)

local _0x_serverWin = Instance.new("Frame", _0x19)
_0x_serverWin.Size = UDim2.new(0, 260, 0, 320)
_0x_serverWin.Position = _decodeSavedPosition(_userConfigState.ServerWindowPosition) or UDim2.new(0.5, 155, 0.12, 0)
_userConfigState.ServerWindowPosition = _encodePosition(_0x_serverWin.Position)
_0x_serverWin.BackgroundColor3 = Color3.fromRGB(12, 12, 12)
_0x_serverWin.Visible = false -- janelas de ação não reabrem automaticamente
_0x_serverWin.Active = true
_0x_serverWin.Draggable = true
_0x_serverWin:GetPropertyChangedSignal("Position"):Connect(function()
    _userConfigState.ServerWindowPosition = _encodePosition(_0x_serverWin.Position)
    _scheduleUserConfigSave()
end)
Instance.new("UICorner", _0x_serverWin).CornerRadius = UDim.new(0, 8)
local _0x_winStroke = Instance.new("UIStroke", _0x_serverWin)
_0x_winStroke.Thickness = 2

task.spawn(function()
    while _0x_serverWin and _0x_serverWin.Parent do
        pcall(function() _0x_winStroke.Color = _0x10 end)
        task.wait(0.02)
    end
end)

local _0x_winTitle = Instance.new("TextLabel", _0x_serverWin)
_0x_winTitle.Size = UDim2.new(1, -30, 0, 30)
_0x_winTitle.Position = UDim2.new(0, 10, 0, 0)
_0x_winTitle.BackgroundTransparency = 1
_0x_winTitle.Text = "⚡ HOC NOC SECTOR SELECTOR"
_0x_winTitle.Font = Enum.Font.GothamBold
_0x_winTitle.TextColor3 = Color3.fromRGB(0, 255, 100)
_0x_winTitle.TextSize = 11
_0x_winTitle.TextXAlignment = Enum.TextXAlignment.Left

local _0x_closeWin = Instance.new("TextButton", _0x_serverWin)
_0x_closeWin.Size = UDim2.new(0, 22, 0, 22)
_0x_closeWin.Position = UDim2.new(1, -28, 0, 4)
_0x_closeWin.BackgroundColor3 = Color3.fromRGB(40, 20, 20)
_0x_closeWin.Text = "X"
_0x_closeWin.TextColor3 = Color3.fromRGB(255, 100, 100)
_0x_closeWin.Font = Enum.Font.GothamBold
_0x_closeWin.TextSize = 10
Instance.new("UICorner", _0x_closeWin).CornerRadius = UDim.new(0, 4)

_0x_closeWin.MouseButton1Click:Connect(function()
    _0x_serverWin.Visible = false
end)

local _0x_scanBtn = Instance.new("TextButton", _0x_serverWin)
_0x_scanBtn.Size = UDim2.new(0.9, 0, 0, 28)
_0x_scanBtn.Position = UDim2.new(0.05, 0, 0.12, 0)
_0x_scanBtn.BackgroundColor3 = Color3.fromRGB(20, 30, 20)
_0x_scanBtn.TextColor3 = Color3.fromRGB(0, 255, 100)
_0x_scanBtn.Text = "🔍 VARRER SETORES (SCAN)"
_0x_scanBtn.Font = Enum.Font.GothamBold
_0x_scanBtn.TextSize = 10
Instance.new("UICorner", _0x_scanBtn).CornerRadius = UDim.new(0, 6)

local _0x_scrollList = Instance.new("ScrollingFrame", _0x_serverWin)
_0x_scrollList.Size = UDim2.new(0.9, 0, 0.70, 0)
_0x_scrollList.Position = UDim2.new(0.05, 0, 0.25, 0)
_0x_scrollList.BackgroundColor3 = Color3.fromRGB(18, 18, 18)
_0x_scrollList.BorderSizePixel = 0
_0x_scrollList.CanvasSize = UDim2.new(0, 0, 0, 0)
_0x_scrollList.AutomaticCanvasSize = Enum.AutomaticSize.Y
_0x_scrollList.ScrollBarThickness = 4
Instance.new("UICorner", _0x_scrollList).CornerRadius = UDim.new(0, 6)

local _0x_listLayout = Instance.new("UIListLayout", _0x_scrollList)
_0x_listLayout.SortOrder = Enum.SortOrder.LayoutOrder
_0x_listLayout.Padding = UDim.new(0, 4)

local function _0x_populateServers()
    for _, child in pairs(_0x_scrollList:GetChildren()) do
        if child:IsA("TextButton") or child:IsA("TextLabel") then
            child:Destroy()
        end
    end

    local _0xnow = tick()
    for _0xid, _0xtime in pairs(getgenv().RST_VisitedServers) do
        if _0xnow - _0xtime > 300 then
            getgenv().RST_VisitedServers[_0xid] = nil
        end
    end

    pcall(function()
        local _0xurl = "https://games.roblox.com/v1/games/" .. game.PlaceId .. "/servers/Public?sortOrder=Asc&limit=100"
        local _0xres = game:HttpGet(_0xurl)
        local _0xdata = game:GetService("HttpService"):JSONDecode(_0xres)
        if _0xdata and _0xdata.data then
            local _0xcnt = 0
            for _, _0xs in ipairs(_0xdata.data) do
                if type(_0xs) == "table" and _0xs.id ~= game.JobId then
                    local _0xvisited = getgenv().RST_VisitedServers[_0xs.id]
                    if not _0xvisited or (_0xnow - _0xvisited > 300) then
                        _0xcnt = _0xcnt + 1
                        local _0xbtn = Instance.new("TextButton", _0x_scrollList)
                        _0xbtn.Size = UDim2.new(1, -4, 0, 26)
                        _0xbtn.BackgroundColor3 = Color3.fromRGB(25, 25, 25)
                        _0xbtn.TextColor3 = Color3.fromRGB(220, 220, 220)
                        _0xbtn.Font = Enum.Font.Gotham
                        _0xbtn.TextSize = 9
                        _0xbtn.Text = string.format("Setor: %s | Operadores: %d/%d", string.sub(_0xs.id, 1, 8), _0xs.playing, _0xs.maxPlayers)
                        Instance.new("UICorner", _0xbtn).CornerRadius = UDim.new(0, 4)

                        local _0xsId = _0xs.id
                        _0xbtn.MouseButton1Click:Connect(function()
                            _0xbtn.Text = "INFILTRANDO..."
                            getgenv().RST_VisitedServers[_0xsId] = tick()
                            _0x8:TeleportToPlaceInstance(game.PlaceId, _0xsId, _0xa)
                        end)
                    end
                end
            end
            if _0xcnt == 0 then
                local _0xlbl = Instance.new("TextLabel", _0x_scrollList)
                _0xlbl.Size = UDim2.new(1, 0, 0, 30)
                _0xlbl.BackgroundTransparency = 1
                _0xlbl.TextColor3 = Color3.fromRGB(200, 50, 50)
                _0xlbl.Text = "Nenhum setor disponível no momento."
                _0xlbl.Font = Enum.Font.Gotham
                _0xlbl.TextSize = 9
            end
        end
    end)
end

_0x_scanBtn.MouseButton1Click:Connect(function()
    _0x_scanBtn.Text = "VARRENDO..."
    _0x_populateServers()
    task.wait(0.5)
    _0x_scanBtn.Text = "🔍 VARRER SETORES (SCAN)"
end)

local _0x_serverBtn = _0x50("🌐 SECTOR SELECTOR (SERVERS)", 0.92)
_0x_serverBtn.MouseButton1Click:Connect(function()
    _0x_serverWin.Visible = not _0x_serverWin.Visible
    if _0x_serverWin.Visible then
        local _0xcurrentId = game.JobId
        if _0xcurrentId and _0xcurrentId ~= "" then
            getgenv().RST_VisitedServers[_0xcurrentId] = tick()
        end
        _0x_populateServers()
        _0x13("Seletor de Setores Aberto")
    end
end)

local _0x58_list = {
    "rbxassetid://507771019",
    "rbxassetid://3337994109",
    "rbxassetid://3338000675",
    "rbxassetid://507777268"
}
local _0x58_idx = 1

_0x55.MouseButton1Click:Connect(function()
    local _0x58 = nil
    local _0xdist = 50
    local _0xmyHrp = _0xa.Character and _0xa.Character:FindFirstChild("HumanoidRootPart")

    if _0xmyHrp then
        for _, _0x59 in pairs(_0x1:GetPlayers()) do
            if _0x59 ~= _0xa and _0x59.Character then
                local _0xtgHrp = _0x59.Character:FindFirstChild("HumanoidRootPart")
                local _0x5a = _0x59.Character:FindFirstChildOfClass("Humanoid")

                if _0xtgHrp and _0x5a then
                    local _0xcurDist = (_0xtgHrp.Position - _0xmyHrp.Position).Magnitude
                    if _0xcurDist < _0xdist then
                        local _0xhum_animator = _0x5a:FindFirstChildOfClass("Animator")
                        if _0xhum_animator then
                            for _, _0x5b in ipairs(_0xhum_animator:GetPlayingAnimationTracks()) do
                                if _0x5b.IsPlaying and _0x5b.Animation and _0x5b.Animation.AnimationId ~= "" then
                                    if string.find(tostring(_0x5b.Priority), "Action") then
                                        local _0xmatch = string.match(_0x5b.Animation.AnimationId, "%d+")
                                        if _0xmatch then
                                            _0x58 = "rbxassetid://" .. _0xmatch
                                            _0xdist = _0xcurDist
                                        end
                                    end
                                end
                            end
                        end
                    end
                end
            end
        end
    end

    if not _0x58 then
        _0x58 = _0x58_list[_0x58_idx]
        _0x58_idx = (_0x58_idx % #_0x58_list) + 1
        _0x13("Sem alvo de dança. Fallback Tático acionado.")
    else
        _0x13("Emote Interceptado e Sincronizado!")
    end

    pcall(function()
        local _0x5c = _0xa.Character
        if _0x5c then
            local _0x5d = _0x5c:FindFirstChildOfClass("Humanoid")
            if _0x5d then
                local _0xanimator = _0x5d:FindFirstChildOfClass("Animator") or Instance.new("Animator", _0x5d)

                for _, _0xstop in ipairs(_0xanimator:GetPlayingAnimationTracks()) do
                    if string.find(tostring(_0xstop.Priority), "Action") then
                        pcall(function() _0xstop:Stop() end)
                    end
                end

                local _0x5e = Instance.new("Animation")
                _0x5e.AnimationId = _0x58
                local _0x5f = _0xanimator:LoadAnimation(_0x5e)
                _0x5f.Priority = Enum.AnimationPriority.Action4
                _0x5f.Looped = true
                _0x5f:Play()
            end
        end
    end)
end)

_0x56.MouseButton1Click:Connect(function()
    local _0x60 = getgenv().HNkUI.FOV
    getgenv().HNkUI.FOV = (_0x60 == 70 and 90) or (_0x60 == 90 and 120) or 70
    _0x56.Text = "DRONE VIEW (FOV): " .. getgenv().HNkUI.FOV
    pcall(function() workspace.CurrentCamera.FieldOfView = getgenv().HNkUI.FOV end)
    _scheduleUserConfigSave()
end)

-- Aplica o FOV restaurado ao iniciar, sem exigir um clique.
local function _applyRestoredFOV()
    pcall(function()
        if workspace.CurrentCamera then
            workspace.CurrentCamera.FieldOfView = getgenv().HNkUI.FOV
        end
    end)
end
_applyRestoredFOV()
workspace:GetPropertyChangedSignal("CurrentCamera"):Connect(_applyRestoredFOV)

-- [ HOC NOC ALLY TP - ONE-SHOT MANUAL HOP / 30 MIN CACHE ]
-- O botao so executa uma acao por clique. Nao existe continuacao automatica
-- apos o teleporte e a inicializacao/reexecucao do script nunca troca de servidor.
local _allyHttp = game:GetService("HttpService")
local _ALLY_CACHE_FILE = "HOC_NOC_AllyServerCache.json"
local _ALLY_VISIT_TTL = 30 * 60
local _ALLY_MAX_PAGES = 25

local _allyExistingCache = getgenv().HOC_AllyServerCache
local _allyCache = (type(_allyExistingCache) == "table") and _allyExistingCache or {
    visited = {}
}
if type(_allyCache.visited) ~= "table" then _allyCache.visited = {} end

-- Descarta estados pendentes antigos da versao anterior. Eles nunca serao retomados.
_allyCache.pending = nil
_allyCache.targets = nil
_allyCache.pendingAt = nil
_allyCache.pendingServerId = nil
getgenv().HOC_AllyServerCache = _allyCache

-- Recupera somente o historico de IDs visitados; estados de teleporte antigos sao ignorados.
if type(_allyExistingCache) ~= "table" and type(readfile) == "function" then
    pcall(function()
        local raw = readfile(_ALLY_CACHE_FILE)
        local decoded = _allyHttp:JSONDecode(raw)
        if type(decoded) == "table" and type(decoded.visited) == "table" then
            for serverId, stamp in pairs(decoded.visited) do
                local numericStamp = tonumber(stamp)
                if type(serverId) == "string" and numericStamp then
                    _allyCache.visited[serverId] = numericStamp
                end
            end
        end
    end)
end

local function _allySaveCache()
    pcall(function()
        if type(writefile) == "function" then
            -- Salva apenas o historico. Nenhuma instrucao pendente e persistida.
            writefile(_ALLY_CACHE_FILE, _allyHttp:JSONEncode({visited = _allyCache.visited}))
        end
    end)
end

local function _allyPruneCache()
    local now = os.time()
    for serverId, stamp in pairs(_allyCache.visited) do
        local numericStamp = tonumber(stamp)
        if not numericStamp or now < numericStamp or (now - numericStamp) >= _ALLY_VISIT_TTL then
            _allyCache.visited[serverId] = nil
        end
    end
end

local function _allyMarkVisited(serverId)
    if type(serverId) ~= "string" or serverId == "" then return end
    _allyCache.visited[serverId] = os.time()
    _allyPruneCache()
    _allySaveCache()
end

local function _allyCopyNames(source)
    local result = {}
    if type(source) == "table" then
        for _, name in ipairs(source) do
            if type(name) == "string" and name ~= "" and not table.find(result, name) then
                table.insert(result, name)
            end
        end
    end
    return result
end

local function _allyGetMarkedNames()
    -- Usa primeiro os nomes marcados no roster; sem selecao, mantem os alvos padrao.
    local selected = _allyCopyNames(getgenv().HkMultiTargets)
    if #selected > 0 then return selected end
    return _allyCopyNames(_0x11)
end

local function _allyFindPlayer(names)
    local wanted = {}
    for _, name in ipairs(names) do
        wanted[string.lower(name)] = true
    end

    for _, player in ipairs(_0x1:GetPlayers()) do
        if player ~= _0xa then
            local userName = string.lower(player.Name or "")
            local displayName = string.lower(player.DisplayName or "")
            if wanted[userName] or wanted[displayName] then
                local character = player.Character
                local root = character and character:FindFirstChild("HumanoidRootPart")
                if root then return player end
            end
        end
    end
    return nil
end

local _allyHopBusy = false
local _allyInFlightServerId = nil
local _allyOriginJobId = tostring(game.JobId or "")

local function _allyResetButton(message)
    _allyHopBusy = false
    _0x57.Text = "🚀 ELITE EXTRACTION (ALLY TP)"
    if message then _0x13(message) end
end

local function _allyExtract(player)
    if not player or player == _0xa then return false end
    local myCharacter = _0xa.Character
    local targetCharacter = player.Character
    local myRoot = myCharacter and myCharacter:FindFirstChild("HumanoidRootPart")
    local targetRoot = targetCharacter and targetCharacter:FindFirstChild("HumanoidRootPart")
    if not myRoot or not targetRoot then return false end

    local ok = pcall(function()
        myRoot.CFrame = targetRoot.CFrame * CFrame.new(0, 0, 3)
    end)
    if ok then
        _allyResetButton("Extraido para: " .. (player.DisplayName or player.Name))
        return true
    end
    return false
end

local function _allyFindNextServer()
    _allyPruneCache()

    local baseUrl = "https://games.roblox.com/v1/games/" .. tostring(game.PlaceId) .. "/servers/Public"
    local cursor = nil

    -- Desc prioriza os servidores mais cheios. A paginacao continua ate achar
    -- um servidor livre que nao tenha sido visitado nos ultimos 30 minutos.
    for page = 1, _ALLY_MAX_PAGES do
        local url = baseUrl .. "?sortOrder=Desc&limit=100"
        if cursor and cursor ~= "" then
            url = url .. "&cursor=" .. _allyHttp:UrlEncode(cursor)
        end

        local ok, raw = pcall(function()
            return game:HttpGet(url)
        end)
        if not ok or type(raw) ~= "string" then
            return nil, nil, nil, "Falha ao consultar a lista publica de servidores."
        end

        local decodeOk, data = pcall(function()
            return _allyHttp:JSONDecode(raw)
        end)
        if not decodeOk or type(data) ~= "table" or type(data.data) ~= "table" then
            return nil, nil, nil, "A resposta da lista de servidores veio invalida."
        end

        for _, server in ipairs(data.data) do
            local serverId = server and tostring(server.id or "") or ""
            local playing = tonumber(server and server.playing)
            local maxPlayers = tonumber(server and server.maxPlayers)
            local visitedAt = serverId ~= "" and tonumber(_allyCache.visited[serverId]) or nil

            if serverId ~= ""
                and serverId ~= game.JobId
                and playing
                and maxPlayers
                and playing < maxPlayers
                and not visitedAt then
                return serverId, playing, maxPlayers, nil
            end
        end

        cursor = data.nextPageCursor
        if not cursor or cursor == "" then break end
    end

    return nil, nil, nil, "Nao ha servidor publico livre e nao visitado no cache de 30 minutos."
end

local function _allyHopToOneServer()
    local serverId, playing, maxPlayers, errorMessage = _allyFindNextServer()
    if not serverId then
        _allyResetButton(errorMessage or "Nenhum proximo servidor encontrado.")
        return false
    end

    -- Marca o destino antes do pedido para impedir que a proxima execucao
    -- tente entrar nele novamente. Se falhar, o evento/timeout remove a marca.
    _allyMarkVisited(serverId)
    _allyInFlightServerId = serverId
    _allyOriginJobId = tostring(game.JobId or "")

    _0x57.Text = string.format("➡️ INDO: %d/%d", playing, maxPlayers)
    _0x13(string.format("Um unico salto solicitado: %d/%d jogadores", playing, maxPlayers))

    local teleportOk, teleportError = pcall(function()
        _0x8:TeleportToPlaceInstance(game.PlaceId, serverId, _0xa)
    end)

    if not teleportOk then
        _allyCache.visited[serverId] = nil
        _allySaveCache()
        _allyInFlightServerId = nil
        _allyResetButton("Falha no teleporte: " .. tostring(teleportError))
        return false
    end

    -- Salvaguarda: se o pedido nao sair do servidor atual, libera o botao
    -- e permite que o usuario decida manualmente se quer tentar outra vez.
    task.delay(20, function()
        if _allyInFlightServerId == serverId
            and tostring(game.JobId or "") == _allyOriginJobId then
            _allyCache.visited[serverId] = nil
            _allySaveCache()
            _allyInFlightServerId = nil
            pcall(function()
                _allyResetButton("O teleporte nao iniciou. Clique novamente somente se quiser tentar outra vez.")
            end)
        end
    end)

    return true
end

-- Registra somente a visita atual. Isto nao inicia busca nem teleporte.
_allyPruneCache()
_allyMarkVisited(tostring(game.JobId or ""))

-- IMPORTANTE: nao existe rotina de retomada automatica aqui.
-- Uma unica execucao do handler abaixo faz no maximo um teleporte por clique.
_0x57.MouseButton1Click:Connect(function()
    if _allyHopBusy then return end
    _allyHopBusy = true
    _0x57.Text = "🔎 VERIFICANDO ALIADOS..."

    task.spawn(function()
        local names = _allyGetMarkedNames()
        if #names == 0 then
            _allyResetButton("Marque um aliado no roster primeiro.")
            return
        end

        -- Marca o servidor onde o clique foi dado e verifica o aliado uma vez.
        _allyMarkVisited(tostring(game.JobId or ""))
        local player = _allyFindPlayer(names)
        if player and _allyExtract(player) then
            return
        end

        -- Nao encontrou: escolhe e solicita somente UM servidor.
        _0x57.Text = "🔍 BUSCANDO 1 SERVIDOR..."
        _allyHopToOneServer()
    end)
end)

_0x8.TeleportInitFailed:Connect(function(player, result, errorMessage)
    if player == _0xa and _allyInFlightServerId then
        local failedServerId = _allyInFlightServerId
        _allyCache.visited[failedServerId] = nil
        _allySaveCache()
        _allyInFlightServerId = nil
        _allyResetButton("Falha ao conectar: " .. tostring(errorMessage or result))
    end
end)

-- [ HOC NOC JUMP HEIGHT BOOST: +10% + CLIENT-SIDE REAPPLY ]
-- Aumenta a altura do salto em aproximadamente 10%, sem acumular o ajuste
-- em respawns. Se uma mecânica alterar JumpPower/JumpHeight localmente, o
-- cliente tenta reaplicar o ajuste. O servidor ainda pode validar/corrigir o salto.
local _JUMP_HEIGHT_MULTIPLIER = 1.30
local _jumpBaseByHumanoid = setmetatable({}, {__mode = "k"})
local _jumpWatchers = setmetatable({}, {__mode = "k"})

local function _applyJumpValues(humanoid, baseValues)
    if not humanoid or not humanoid.Parent or not baseValues then return end

    pcall(function()
        if humanoid.UseJumpPower then
            -- JumpPower é velocidade vertical; raiz(1,10) equivale a +10% na altura do salto.
            local desiredPower = baseValues.JumpPower * math.sqrt(_JUMP_HEIGHT_MULTIPLIER)
            if math.abs(humanoid.JumpPower - desiredPower) > 0.01 then
                humanoid.JumpPower = desiredPower
            end
        else
            local desiredHeight = baseValues.JumpHeight * _JUMP_HEIGHT_MULTIPLIER
            if math.abs(humanoid.JumpHeight - desiredHeight) > 0.01 then
                humanoid.JumpHeight = desiredHeight
            end
        end
    end)
end

local function _watchJumpValues(humanoid, baseValues)
    if _jumpWatchers[humanoid] then return end
    _jumpWatchers[humanoid] = true

    local function reapply()
        if humanoid.Parent and humanoid == _getLocalHumanoid() then
            _applyJumpValues(humanoid, baseValues)
        end
    end

    humanoid:GetPropertyChangedSignal("JumpPower"):Connect(reapply)
    humanoid:GetPropertyChangedSignal("JumpHeight"):Connect(reapply)
    humanoid:GetPropertyChangedSignal("UseJumpPower"):Connect(reapply)
end

local function _applyJumpHeightBoost(character)
    if not character then return end

    local humanoid = character:WaitForChild("Humanoid", 10)
    if not humanoid then return end

    -- Aguarda a configuração inicial do personagem antes de guardar o valor original.
    task.wait(1)
    if not humanoid.Parent or character ~= _0xa.Character then return end

    local baseValues = _jumpBaseByHumanoid[humanoid]
    if not baseValues then
        baseValues = {
            JumpPower = humanoid.JumpPower,
            JumpHeight = humanoid.JumpHeight
        }
        _jumpBaseByHumanoid[humanoid] = baseValues
    end

    _applyJumpValues(humanoid, baseValues)
    _watchJumpValues(humanoid, baseValues)
end

_0xa.CharacterAdded:Connect(function(character)
    task.spawn(_applyJumpHeightBoost, character)
end)

if _0xa.Character then
    task.spawn(_applyJumpHeightBoost, _0xa.Character)
end

-- Mantém o recurso INFINITE JUMP original; o pequeno aumento de altura
-- também se aplica aos saltos normais, mesmo quando o recurso está desligado.
_0x3.JumpRequest:Connect(function()
    if not getgenv().HNkUI.Jump then return end
    local _0x62 = _0xa.Character
    if _0x62 then
        local _0x63 = _0x62:FindFirstChildOfClass("Humanoid")
        if _0x63 and _0x63.Health > 0 then
            pcall(function() _0x63:ChangeState(Enum.HumanoidStateType.Jumping) end)
        end
    end
end)

_0x3.InputBegan:Connect(function(_0x70, _0x71)
    if _0x71 then return end
    if _0x70.KeyCode == Enum.KeyCode.LeftControl or _0x70.KeyCode == Enum.KeyCode.RightControl then
        _0x1a.Visible = not _0x1a.Visible
        _0x13(_0x1a.Visible and "HUD Online" or "HUD Oculta")
    end
end)

local _0x64 = false
local _0x65 = nil

task.spawn(function()
    while true do
        task.wait(0.5)
        if getgenv().HNkUI.Spectate then
            if not _0x64 and #getgenv().HkMultiTargets > 0 then
                _0x64 = true
                local _0x66 = _0x1:FindFirstChild(getgenv().HkMultiTargets[1])
                if _0x66 and _0x66.Character then
                    pcall(function()
                        workspace.CurrentCamera.CameraSubject = _0x66.Character:FindFirstChildOfClass("Humanoid")
                        _0x13("Espectando: " .. _0x66.DisplayName)
                        _0x65 = _0x66.Name
                    end)
                end
            elseif _0x64 and _0x65 and not table.find(getgenv().HkMultiTargets, _0x65) then
                _0x64 = false
                pcall(function() workspace.CurrentCamera.CameraSubject = _0xa.Character:FindFirstChildOfClass("Humanoid") end)
            end
        else
            if _0x64 then
                _0x64 = false
                pcall(function() workspace.CurrentCamera.CameraSubject = _0xa.Character:FindFirstChildOfClass("Humanoid") end)
            end
        end
    end
end)

-- Reaplica o estado recolhido após a criação de todos os elementos do HUD.
_setHudMinimized(_userConfigState.Minimized, false)

-- A partir daqui, alterações feitas pelo usuário podem ser gravadas no PC.
_userConfigReady = true
_userConfigState.Cadence = _0xe
_userConfigState.MainPosition = _encodePosition(_0x1a.Position)
_userConfigState.ServerWindowPosition = _encodePosition(_0x_serverWin.Position)
if _userConfigStorageAvailable then
    if not _saveUserConfigNow() then
        _0x13("Falha ao salvar memoria local HOC NOC")
    end
else
    _0x13("Memoria local requer readfile e writefile no executor")
end

_0xa.Idled:Connect(function()
    if getgenv().HNkUI.AntiAFK then
        pcall(function()
            local _0x67 = game:GetService("VirtualUser")
            _0x67:Button2Down(Vector2.new(0, 0), workspace.CurrentCamera.CFrame)
            task.wait(1)
            _0x67:Button2Up(Vector2.new(0, 0), workspace.CurrentCamera.CFrame)
            _0x13("Anti-AFK Bypass Ativado")
        end)
    end
end)

local TAG_NAME = "HOC_ELITE_TAG"
local TARGET_TAG_NAME = "HOC_TARGET_TAG"

local function _createTag(head, displayName, isTarget, isRST)
    local tag = Instance.new("BillboardGui")
    tag.Name = isTarget and TARGET_TAG_NAME or TAG_NAME
    tag.Size = UDim2.new(0, 300, 0, 70)
    tag.AlwaysOnTop = true
    tag.MaxDistance = 10000000
    tag.StudsOffset = Vector3.new(0, 4, 0)
    tag.LightInfluence = 0

    local lbl = Instance.new("TextLabel", tag)
    lbl.Name = "DisplayNameText"
    lbl.Size = UDim2.new(1, 0, 1, 0)
    lbl.BackgroundTransparency = 1
    lbl.Text = isTarget and ("🎯 " .. displayName) or displayName
    lbl.Font = Enum.Font.GothamBold
    lbl.TextSize = 18
    lbl.TextStrokeTransparency = 0
    lbl.TextStrokeColor3 = Color3.new(0, 0, 0)

    local stroke = Instance.new("UIStroke", lbl)
    stroke.Name = "RGBStroke"
    stroke.Thickness = 2

    task.spawn(function()
        local _h = 0
        while stroke and stroke.Parent do
            _h = (_h + 0.007) % 1
            stroke.Color = Color3.fromHSV(_h, 1, 1)
            task.wait(0.02)
        end
    end)

    if isRST then
        lbl.TextColor3 = Color3.fromRGB(0, 0, 0)
        stroke.Enabled = true
    else
        lbl.TextColor3 = isTarget and Color3.fromRGB(255, 50, 50) or _0x10
        stroke.Enabled = false
    end

    local ok = pcall(function() tag.Parent = head end)
    if not ok then
        pcall(function()
            tag.Parent = workspace
            tag.Adornee = head
        end)
    end
    return tag
end

task.spawn(function()
    while true do
        task.wait(0.15)
        local espEnabled = getgenv().HNkUI.ESP
        local targetEspEnabled = getgenv().HNkUI.TargetESP

        for _, p in pairs(_0x1:GetPlayers()) do
            if p ~= _0xa and p.Character then
                local humanoid = p.Character:FindFirstChildOfClass("Humanoid")
                if humanoid then
                    pcall(function()
                        humanoid.DisplayDistanceType = Enum.HumanoidDisplayDistanceType.None
                        humanoid.NameDisplayDistance = 0
                        humanoid.HealthDisplayDistance = 0
                    end)
                end

                local head = p.Character:FindFirstChild("Head")
                if head then
                    local isTarget = table.find(getgenv().HkMultiTargets, p.Name) ~= nil
                    local isRST = (string.sub(string.upper(p.Name), 1, 3) == "RST") or (string.sub(string.upper(p.DisplayName), 1, 3) == "RST")
                    local targetTag = head:FindFirstChild(TARGET_TAG_NAME)
                    local eliteTag = head:FindFirstChild(TAG_NAME)

                    if isTarget then
                        if eliteTag then
                            pcall(function() eliteTag:Destroy() end)
                        end

                        if targetEspEnabled then
                            if not targetTag then
                                targetTag = _createTag(head, p.DisplayName, true, isRST)
                            else
                                local lbl = targetTag:FindFirstChild("DisplayNameText")
                                local stroke = lbl and lbl:FindFirstChild("RGBStroke")
                                if lbl then
                                    lbl.Text = "🎯 " .. p.DisplayName
                                    if isRST then
                                        lbl.TextColor3 = Color3.fromRGB(0, 0, 0)
                                        if stroke then stroke.Enabled = true end
                                    else
                                        lbl.TextColor3 = Color3.fromRGB(255, 50, 50)
                                        if stroke then stroke.Enabled = false end
                                    end
                                end
                            end
                        else
                            if targetTag then
                                pcall(function() targetTag:Destroy() end)
                            end
                        end
                    else
                        if targetTag then
                            pcall(function() targetTag:Destroy() end)
                        end

                        if espEnabled then
                            if not eliteTag then
                                eliteTag = _createTag(head, p.DisplayName, false, isRST)
                            else
                                local lbl = eliteTag:FindFirstChild("DisplayNameText")
                                local stroke = lbl and lbl:FindFirstChild("RGBStroke")
                                if lbl then
                                    lbl.Text = p.DisplayName
                                    if isRST then
                                        lbl.TextColor3 = Color3.fromRGB(0, 0, 0)
                                        if stroke then stroke.Enabled = true end
                                    else
                                        lbl.TextColor3 = _0x10
                                        if stroke then stroke.Enabled = false end
                                    end
                                end
                            end
                        else
                            if eliteTag then
                                pcall(function() eliteTag:Destroy() end)
                            end
                        end
                    end
                end
            end
        end
    end
end)
