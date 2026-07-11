--[[
  Agaric.io BOT スクリプト (Roblox)
  機能:
  - 自分に吸い付くBOT (1000スコア)
  - BOTのON/OFF切り替え
  - BOTの分裂ボタン
  - BOTのフィードボタン (Eject Mass)
  - BOTのフリーズボタン (停止/再開)
  - 自分の移動速度変更スライダー
  - BOT最大数: 50
  注意: このスクリプトは**エクスプロイト**（Krnl, Synapse Xなど）での使用を想定しています。
  通常のRoblox環境では実行できません。
]]

-- プレイヤーとキャラクターの参照を取得
local player = game.Players.LocalPlayer
local character = player.Character or player.CharacterAdded:Wait()
local humanoid = character:WaitForChild("Humanoid")

-- BOTの状態を保存する変数
local botEnabled = false
local botCells = {}  -- BOTのセルを管理
local botConnections = {}  -- BOTの追従コネクションを管理
local splitCooldown = false
local feedCooldown = false
local freezeBots = false  -- BOTフリーズ状態
local MAX_BOTS = 50  -- 最大BOT数

-- GUIの作成（ScreenGui）
local screenGui = Instance.new("ScreenGui")
screenGui.Parent = player.PlayerGui
screenGui.Name = "AgaricBotGUI"
screenGui.ResetOnSpawn = false

-- メインフレーム
local frame = Instance.new("Frame")
frame.Size = UDim2.new(0, 240, 0, 340)
frame.Position = UDim2.new(0, 10, 0, 10)
frame.BackgroundColor3 = Color3.fromRGB(30, 30, 40)
frame.BackgroundTransparency = 0.2
frame.BorderSizePixel = 0
frame.Active = true
frame.Draggable = true
frame.Parent = screenGui

-- 角丸
local corner = Instance.new("UICorner")
corner.CornerRadius = UDim.new(0, 8)
corner.Parent = frame

-- タイトル
local title = Instance.new("TextLabel")
title.Size = UDim2.new(1, 0, 0, 30)
title.Position = UDim2.new(0, 0, 0, 0)
title.BackgroundTransparency = 1
title.Text = "🤖 AGARIC BOT"
title.TextColor3 = Color3.fromRGB(255, 255, 255)
title.TextScaled = true
title.Font = Enum.Font.GothamBold
title.Parent = frame

-- BOT数表示
local botCountLabel = Instance.new("TextLabel")
botCountLabel.Size = UDim2.new(0.8, 0, 0, 20)
botCountLabel.Position = UDim2.new(0.1, 0, 0, 32)
botCountLabel.BackgroundTransparency = 1
botCountLabel.Text = "BOT数: 0/50"
botCountLabel.TextColor3 = Color3.fromRGB(200, 200, 200)
botCountLabel.TextScaled = true
botCountLabel.Font = Enum.Font.Gotham
botCountLabel.Parent = frame

-- BOT ON/OFF ボタン
local botButton = Instance.new("TextButton")
botButton.Size = UDim2.new(0.3, 0, 0, 35)
botButton.Position = UDim2.new(0.03, 0, 0, 55)
botButton.BackgroundColor3 = Color3.fromRGB(60, 60, 80)
botButton.Text = "BOT: OFF"
botButton.TextColor3 = Color3.fromRGB(255, 255, 255)
botButton.TextScaled = true
botButton.Font = Enum.Font.GothamSemibold
local botCorner = Instance.new("UICorner")
botCorner.CornerRadius = UDim.new(0, 6)
botCorner.Parent = botButton
botButton.Parent = frame

-- 分裂ボタン
local splitButton = Instance.new("TextButton")
splitButton.Size = UDim2.new(0.3, 0, 0, 35)
splitButton.Position = UDim2.new(0.35, 0, 0, 55)
splitButton.BackgroundColor3 = Color3.fromRGB(200, 80, 80)
splitButton.Text = "⚡分裂"
splitButton.TextColor3 = Color3.fromRGB(255, 255, 255)
splitButton.TextScaled = true
splitButton.Font = Enum.Font.GothamSemibold
local splitCorner = Instance.new("UICorner")
splitCorner.CornerRadius = UDim.new(0, 6)
splitCorner.Parent = splitButton
splitButton.Parent = frame

-- フリーズボタン
local freezeButton = Instance.new("TextButton")
freezeButton.Size = UDim2.new(0.3, 0, 0, 35)
freezeButton.Position = UDim2.new(0.67, 0, 0, 55)
freezeButton.BackgroundColor3 = Color3.fromRGB(200, 150, 50)
freezeButton.Text = "❄️フリーズ"
freezeButton.TextColor3 = Color3.fromRGB(255, 255, 255)
freezeButton.TextScaled = true
freezeButton.Font = Enum.Font.GothamSemibold
local freezeCorner = Instance.new("UICorner")
freezeCorner.CornerRadius = UDim.new(0, 6)
freezeCorner.Parent = freezeButton
freezeButton.Parent = frame

-- フィードボタン (Eject Mass)
local feedButton = Instance.new("TextButton")
feedButton.Size = UDim2.new(0.45, 0, 0, 35)
feedButton.Position = UDim2.new(0.03, 0, 0, 95)
feedButton.BackgroundColor3 = Color3.fromRGB(80, 150, 200)
feedButton.Text = "🍽️フィード"
feedButton.TextColor3 = Color3.fromRGB(255, 255, 255)
feedButton.TextScaled = true
feedButton.Font = Enum.Font.GothamSemibold
local feedCorner = Instance.new("UICorner")
feedCorner.CornerRadius = UDim.new(0, 6)
feedCorner.Parent = feedButton
feedButton.Parent = frame

-- リセットボタン (BOT全消去)
local resetButton = Instance.new("TextButton")
resetButton.Size = UDim2.new(0.45, 0, 0, 35)
resetButton.Position = UDim2.new(0.52, 0, 0, 95)
resetButton.BackgroundColor3 = Color3.fromRGB(150, 80, 80)
resetButton.Text = "🗑️リセット"
resetButton.TextColor3 = Color3.fromRGB(255, 255, 255)
resetButton.TextScaled = true
resetButton.Font = Enum.Font.GothamSemibold
local resetCorner = Instance.new("UICorner")
resetCorner.CornerRadius = UDim.new(0, 6)
resetCorner.Parent = resetButton
resetButton.Parent = frame

-- 速度スライダーラベル
local speedLabel = Instance.new("TextLabel")
speedLabel.Size = UDim2.new(0.8, 0, 0, 20)
speedLabel.Position = UDim2.new(0.1, 0, 0, 140)
speedLabel.BackgroundTransparency = 1
speedLabel.Text = "移動速度: 16"
speedLabel.TextColor3 = Color3.fromRGB(200, 200, 200)
speedLabel.TextScaled = true
speedLabel.Font = Enum.Font.Gotham
speedLabel.Parent = frame

-- 速度スライダー
local speedSlider = Instance.new("Frame")
speedSlider.Size = UDim2.new(0.8, 0, 0, 6)
speedSlider.Position = UDim2.new(0.1, 0, 0, 165)
speedSlider.BackgroundColor3 = Color3.fromRGB(80, 80, 100)
speedSlider.BackgroundTransparency = 0.5
local sliderCorner = Instance.new("UICorner")
sliderCorner.CornerRadius = UDim.new(0, 3)
sliderCorner.Parent = speedSlider
speedSlider.Parent = frame

-- スライダーのつまみ
local sliderKnob = Instance.new("TextButton")
sliderKnob.Size = UDim2.new(0, 16, 0, 16)
sliderKnob.Position = UDim2.new(0.5, -8, -0.5, 0)
sliderKnob.BackgroundColor3 = Color3.fromRGB(255, 200, 100)
local knobCorner = Instance.new("UICorner")
knobCorner.CornerRadius = UDim.new(1, 0)
knobCorner.Parent = sliderKnob
sliderKnob.Text = ""
sliderKnob.AutoButtonColor = false
sliderKnob.Parent = speedSlider

-- 説明テキスト
local infoText = Instance.new("TextLabel")
infoText.Size = UDim2.new(0.9, 0, 0, 40)
infoText.Position = UDim2.new(0.05, 0, 0, 185)
infoText.BackgroundTransparency = 1
infoText.Text = "BOTはあなたに追従します"
infoText.TextColor3 = Color3.fromRGB(150, 150, 170)
infoText.TextScaled = true
infoText.Font = Enum.Font.Gotham
infoText.Parent = frame

-- ステータス表示
local statusLabel = Instance.new("TextLabel")
statusLabel.Size = UDim2.new(0.9, 0, 0, 25)
statusLabel.Position = UDim2.new(0.05, 0, 0, 225)
statusLabel.BackgroundTransparency = 1
statusLabel.Text = "ステータス: 待機中"
statusLabel.TextColor3 = Color3.fromRGB(100, 255, 100)
statusLabel.TextScaled = true
statusLabel.Font = Enum.Font.Gotham
statusLabel.Parent = frame

-- === 速度制御 ===
local function setWalkSpeed(speed)
    if humanoid then
        humanoid.WalkSpeed = speed
        speedLabel.Text = "移動速度: " .. math.floor(speed)
    end
end

-- スライダードラッグ処理
local dragging = false
sliderKnob.MouseButton1Down:Connect(function()
    dragging = true
end)
game:GetService("UserInputService").InputEnded:Connect(function(input)
    if input.UserInputType == Enum.UserInputType.MouseButton1 then
        dragging = false
    end
end)
game:GetService("RunService").RenderStepped:Connect(function()
    if dragging then
        local mouse = game.Players.LocalPlayer:GetMouse()
        local framePos = speedSlider.AbsolutePosition.X
        local frameSize = speedSlider.AbsoluteSize.X
        local relativeX = math.clamp((mouse.X - framePos) / frameSize, 0, 1)
        sliderKnob.Position = UDim2.new(relativeX, -8, -0.5, 0)
        local speed = 1 + relativeX * 99  -- 1～100
        setWalkSpeed(speed)
    end
end)

-- === BOT制御 ===
local function updateBotCount()
    botCountLabel.Text = "BOT数: " .. #botCells .. "/" .. MAX_BOTS
end

local function createBotFollowLogic(bot)
    -- BOTの追従ロジックを作成
    local connection
    connection = game:GetService("RunService").Heartbeat:Connect(function()
        if botEnabled and bot and bot.Parent and not freezeBots then
            local playerPos = character.HumanoidRootPart.Position
            local direction = (playerPos - bot.Position).Unit
            bot.Position = bot.Position + direction * 2
            -- プレイヤーに密着するようになるべく近づく
            if (bot.Position - playerPos).Magnitude > 3 then
                bot.Position = bot.Position + direction * 5
            end
        elseif not botEnabled or not bot.Parent then
            connection:Disconnect()
            -- コネクションをリストから削除
            for i, conn in pairs(botConnections) do
                if conn == connection then
                    table.remove(botConnections, i)
                    break
                end
            end
        end
    end)
    table.insert(botConnections, connection)
    return connection
end

local function spawnBot()
    if #botCells < MAX_BOTS then
        local bot = Instance.new("Part")
        bot.Size = Vector3.new(4, 4, 4)
        bot.Shape = Enum.PartType.Ball
        bot.BrickColor = BrickColor.Random()
        bot.Material = Enum.Material.SmoothPlastic
        bot.Anchored = false
        bot.CanCollide = false
        bot.Parent = workspace

        -- 見た目を大きく（1000スコアの見た目）
        bot.Size = Vector3.new(10, 10, 10)

        -- 追従ロジックを適用
        createBotFollowLogic(bot)

        table.insert(botCells, bot)
        updateBotCount()
        return bot
    end
    return nil
end

local function toggleBot()
    botEnabled = not botEnabled
    if botEnabled then
        botButton.Text = "BOT: ON"
        botButton.BackgroundColor3 = Color3.fromRGB(80, 200, 80)
        statusLabel.Text = "ステータス: 稼働中"
        statusLabel.TextColor3 = Color3.fromRGB(100, 255, 100)
        -- BOTをスポーン（最大50個）
        for i = 1, MAX_BOTS do
            spawnBot()
            task.wait(0.05)  -- 少し待機して負荷を軽減
        end
    else
        botButton.Text = "BOT: OFF"
        botButton.BackgroundColor3 = Color3.fromRGB(60, 60, 80)
        statusLabel.Text = "ステータス: 停止中"
        statusLabel.TextColor3 = Color3.fromRGB(255, 100, 100)
        -- BOTを削除
        for _, bot in pairs(botCells) do
            if bot and bot.Parent then
                bot:Destroy()
            end
        end
        botCells = {}
        -- コネクションをクリア
        for _, conn in pairs(botConnections) do
            conn:Disconnect()
        end
        botConnections = {}
        updateBotCount()
    end
end

botButton.MouseButton1Click:Connect(toggleBot)

-- === BOTフリーズ ===
local function toggleFreeze()
    if botEnabled then
        freezeBots = not freezeBots
        if freezeBots then
            freezeButton.Text = "🔥解除"
            freezeButton.BackgroundColor3 = Color3.fromRGB(50, 200, 50)
            statusLabel.Text = "ステータス: フリーズ中"
            statusLabel.TextColor3 = Color3.fromRGB(255, 200, 50)
            -- BOTを停止（現在位置で固定）
            for _, bot in pairs(botCells) do
                if bot and bot.Parent then
                    bot.Anchored = true
                end
            end
        else
            freezeButton.Text = "❄️フリーズ"
            freezeButton.BackgroundColor3 = Color3.fromRGB(200, 150, 50)
            statusLabel.Text = "ステータス: 稼働中"
            statusLabel.TextColor3 = Color3.fromRGB(100, 255, 100)
            -- BOTの固定を解除
            for _, bot in pairs(botCells) do
                if bot and bot.Parent then
                    bot.Anchored = false
                end
            end
        end
    end
end

freezeButton.MouseButton1Click:Connect(toggleFreeze)

-- === BOT分裂 ===
splitButton.MouseButton1Click:Connect(function()
    if botEnabled and not splitCooldown and #botCells > 0 then
        splitCooldown = true
        splitButton.BackgroundColor3 = Color3.fromRGB(100, 100, 100)
        
        -- BOTがフリーズ中なら一時的に解除
        local wasFrozen = freezeBots
        if wasFrozen then
            toggleFreeze()
        end
        
        -- 最初の5個のBOTを分裂
        local count = 0
        local botsToSplit = {}
        for i, bot in pairs(botCells) do
            if bot and bot.Parent and count < 5 then
                table.insert(botsToSplit, {index = i, bot = bot})
                count = count + 1
            end
        end
        
        for _, data in pairs(botsToSplit) do
            local bot = data.bot
            local i = data.index
            -- 分裂エフェクト: 小さなボールを周囲に放出
            for j = 1, 3 do
                if #botCells < MAX_BOTS then
                    local child = bot:Clone()
                    child.Size = bot.Size * 0.5
                    child.Position = bot.Position + Vector3.new(
                        math.random(-20, 20),
                        0,
                        math.random(-20, 20)
                    )
                    child.Parent = workspace
                    table.insert(botCells, child)
                    -- 新しい子にも追従ロジックを適用
                    createBotFollowLogic(child)
                end
            end
            bot:Destroy()
            table.remove(botCells, i)
        end
        
        updateBotCount()
        
        -- フリーズ状態を復元
        if wasFrozen then
            toggleFreeze()
        end
        
        task.wait(2)
        splitCooldown = false
        splitButton.BackgroundColor3 = Color3.fromRGB(200, 80, 80)
    end
end)

-- === BOTフィード (Eject Mass) ===
feedButton.MouseButton1Click:Connect(function()
    if botEnabled and not feedCooldown and #botCells > 0 then
        feedCooldown = true
        feedButton.BackgroundColor3 = Color3.fromRGB(100, 150, 200)
        
        -- BOTがフリーズ中なら一時的に解除
        local wasFrozen = freezeBots
        if wasFrozen then
            toggleFreeze()
        end
        
        -- 各BOTから小さなマスを放出
        for _, bot in pairs(botCells) do
            if bot and bot.Parent then
                local mass = Instance.new("Part")
                mass.Size = Vector3.new(2, 2, 2)
                mass.Shape = Enum.PartType.Ball
                mass.BrickColor = bot.BrickColor
                mass.Material = Enum.Material.SmoothPlastic
                mass.Anchored = false
                mass.CanCollide = false
                mass.Position = bot.Position + Vector3.new(
                    math.random(-5, 5),
                    0,
                    math.random(-5, 5)
                )
                mass.Parent = workspace
                
                -- 放出されたマスはプレイヤーに向かって飛ぶ
                game:GetService("RunService").Heartbeat:Connect(function()
                    if mass and mass.Parent then
                        local playerPos = character.HumanoidRootPart.Position
                        local direction = (playerPos - mass.Position).Unit
                        mass.Position = mass.Position + direction * 8
                        if (mass.Position - playerPos).Magnitude < 2 then
                            mass:Destroy()
                        end
                    end
                end)
                
                -- 自動消滅
                game:GetService("Debris"):AddItem(mass, 3)
            end
        end
        
        -- フリーズ状態を復元
        if wasFrozen then
            toggleFreeze()
        end
        
        task.wait(1.5)
        feedCooldown = false
        feedButton.BackgroundColor3 = Color3.fromRGB(80, 150, 200)
    end
end)

-- === BOTリセット ===
resetButton.MouseButton1Click:Connect(function()
    if #botCells > 0 then
        -- コネクションをクリア
        for _, conn in pairs(botConnections) do
            conn:Disconnect()
        end
        botConnections = {}
        
        for _, bot in pairs(botCells) do
            if bot and bot.Parent then
                bot:Destroy()
            end
        end
        botCells = {}
        updateBotCount()
        resetButton.BackgroundColor3 = Color3.fromRGB(100, 80, 80)
        task.wait(0.2)
        resetButton.BackgroundColor3 = Color3.fromRGB(150, 80, 80)
        
        -- BOTがONなら再スポーン
        if botEnabled then
            for i = 1, MAX_BOTS do
                spawnBot()
                task.wait(0.05)
            end
        end
    end
end)

-- === 初期化：デフォルト速度 ===
setWalkSpeed(16)
updateBotCount()
statusLabel.Text = "ステータス: 待機中"
statusLabel.TextColor3 = Color3.fromRGB(255, 255, 100)

print("🤖 Agaric BOT スクリプト読み込み完了！ (最大BOT数: " .. MAX_BOTS .. ")")
print("使用前にエクスプロイトが有効か確認してください。")

-- プレイヤーが死んだときの処理
player.CharacterAdded:Connect(function(newChar)
    character = newChar
    humanoid = character:WaitForChild("Humanoid")
    setWalkSpeed(tonumber(speedLabel.Text:match("%d+")) or 16)
end)
