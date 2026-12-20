local function flingSpecificPlayer(targetName)
    local target = findPlayer(targetName); if not target then warn("[MM2] Игрок не найден"); return end
    local hrp2 = target.Character and target.Character:FindFirstChild("HumanoidRootPart"); if not hrp2 then return end
    local root = getHRP(); local dir = root and (hrp2.Position-root.Position).Unit or Vector3.new(1,0,0)
    local bv=Instance.new("BodyVelocity"); bv.MaxForce=Vector3.new(1e9,1e9,1e9); bv.Velocity=dir*CFG.flingPower+Vector3.new(0,3000,0); bv.Parent=hrp2
    task.delay(0.6,function() if bv then bv:Destroy() end end)
end

local function killSpecificPlayer(targetName)
    local target = findPlayer(targetName); if not target then return end
    local hum = target.Character and target.Character:FindFirstChildOfClass("Humanoid"); if not hum then return end
    pcall(function() hum.Health = 0 end)
end

local function tpToPlayer(targetName)
    local target = findPlayer(targetName); if not target then return end
    local root = getHRP(); local hrp2 = target.Character and target.Character:FindFirstChild("HumanoidRootPart")
    if root and hrp2 then root.CFrame = CFrame.new(hrp2.Position + Vector3.new(0,3,0)) end
end

local function tpAllToMe()
    local root = getHRP(); if not root then return end
    for _, plr in ipairs(Players:GetPlayers()) do
        if plr ~= LocalPlayer and plr.Character then
            local h = plr.Character:FindFirstChild("HumanoidRootPart")
            if h then h.CFrame = root.CFrame + Vector3.new(math.random(-5,5),0,math.random(-5,5)) end
        end
    end
end

local function killAll()
    for _, plr in ipairs(Players:GetPlayers()) do
        if plr ~= LocalPlayer and plr.Character then
            local hum = plr.Character:FindFirstChildOfClass("Humanoid")
            if hum then pcall(function() hum.Health = 0 end) end
        end
    end
end

local function tpToCoin()
    local root = getHRP(); if not root then return end
    local best, bestDist = nil, math.huge
    for _, obj in ipairs(workspace:GetDescendants()) do
        if obj:IsA("BasePart") then
            local n = obj.Name:lower()
            if n:find("coin") or n:find("token") or n:find("cash") then
                local d = (obj.Position-root.Position).Magnitude
                if d < bestDist then bestDist=d; best=obj end
            end
        end
    end
    if best then root.CFrame = CFrame.new(best.Position + Vector3.new(0,3,0)) end
end

local function buildUI()
    local gui = Instance.new("ScreenGui"); gui.Name = "MM2HubV6Mobile"; gui.ResetOnSpawn = false
    gui.Parent = LocalPlayer:WaitForChild("PlayerGui")

    local main = Instance.new("Frame"); main.Size = UDim2.new(0, 260, 0, 520); main.Position = UDim2.new(0, 10, 0, 10)
    main.BackgroundColor3 = Color3.fromRGB(15, 15, 22); main.BorderSizePixel = 0; main.Parent = gui
    Instance.new("UICorner", main).CornerRadius = UDim.new(0, 10)

    local title = Instance.new("TextLabel"); title.Size = UDim2.new(1,0,0,36); title.BackgroundColor3 = Color3.fromRGB(30,30,45)
    title.Text = "☠ MM2 HUB v6 MOBILE ☠"; title.TextColor3 = Color3.fromRGB(255,70,70); title.TextScaled = true; title.Parent = main
    Instance.new("UICorner", title).CornerRadius = UDim.new(0,10)

    local scroll = Instance.new("ScrollingFrame"); scroll.Size = UDim2.new(1,-10,1,-46); scroll.Position = UDim2.new(0,5,0,42)
    scroll.BackgroundTransparency = 1; scroll.CanvasSize = UDim2.new(0,0,0,900); scroll.ScrollBarThickness = 4; scroll.Parent = main

    local y = 0
    local function btn(text, cb, color)
        local b = Instance.new("TextButton"); b.Size = UDim2.new(1,-8,0,30); b.Position = UDim2.new(0,4,0,y)
        b.BackgroundColor3 = color or Color3.fromRGB(45,45,60); b.Text = text; b.TextColor3 = Color3.new(1,1,1); b.TextScaled = true; b.Parent = scroll
        Instance.new("UICorner", b).CornerRadius = UDim.new(0,6); b.MouseButton1Click:Connect(cb); y = y + 36; return b
    end

    local function section(text, color)
        local s = Instance.new("TextLabel"); s.Size = UDim2.new(1,-8,0,22); s.Position = UDim2.new(0,4,0,y); s.BackgroundTransparency = 1
        s.Text = text; s.TextColor3 = color; s.TextScaled = true; s.Parent = scroll; y = y + 28
    end

    section("— ДВИЖЕНИЕ —", Color3.fromRGB(120,200,255))
    btn("FLY: OFF", function() CFG.flyEnabled = not CFG.flyEnabled; if CFG.flyEnabled then startFly() else stopFly() end end)
    btn("NOCLIP: OFF", function() CFG.noclip = not CFG.noclip; if CFG.noclip then startNoclip() else stopNoclip() end end)
    btn("SPEED: OFF", function() CFG.speedBoost = not CFG.speedBoost; if CFG.speedBoost then startSpeed() else local h=getHum(); if h then h.WalkSpeed=16 end end end)
    btn("INVISIBLE: OFF", function() CFG.invisible = not CFG.invisible end)

    section("— ПОЛЁТ (КНОПКИ) —", Color3.fromRGB(120,200,255))
    local dirs = {
        {"↑ ВПЕРЁД", Vector3.new(0,0,-1)}, {"↓ НАЗАД", Vector3.new(0,0,1)},
        {"← ВЛЕВО", Vector3.new(-1,0,0)}, {"→ ВПРАВО", Vector3.new(1,0,0)},
        {"⤒ ВВЕРХ", Vector3.new(0,1,0)}, {"⤓ ВНИЗ", Vector3.new(0,-1,0)},
    }
    for _, d in ipairs(dirs) do
        btn(d[1], function()
            state.flyDir = d[2]
            if not CFG.flyEnabled then CFG.flyEnabled = true; startFly() end
        end, Color3.fromRGB(40,80,120))
    end
    btn("⏹ СТОП ПОЛЁТ", function() state.flyDir = Vector3.zero; CFG.flyEnabled = false; stopFly() end, Color3.fromRGB(120,30,30))

    section("— ФАРМ —", Color3.fromRGB(120,255,160))
    btn("AUTO FARM: OFF", function() CFG.autoFarm = not CFG.autoFarm; if CFG.autoFarm then startFarm() else stopFarm() end end)
    btn("AUTO COLLECT: ON", function() CFG.autoCollect = not CFG.autoCollect end)
    btn("AUTO PICKUP: ON", function() CFG.autoPickup = not CFG.autoPickup end)
    btn("🌀 TP TO COIN", tpToCoin, Color3.fromRGB(40,120,40))

    section("— ОРУЖИЕ —", Color3.fromRGB(255,200,100))
    btn("AUTO AIM: OFF", function() CFG.autoAimEnabled = not CFG.autoAimEnabled end)
    btn("AUTO SHOOT: OFF", function() CFG.autoShoot = not CFG.autoShoot end)
    btn("AUTO KNIFE: OFF", function() CFG.autoUseKnife = not CFG.autoUseKnife end)
    btn("AUTO ESCAPE: OFF", function() CFG.autoEscape = not CFG.autoEscape end)
    btn("AUTO DODGE PRO: OFF", function() CFG.autoDodgePro = not CFG.autoDodgePro end)
    btn("AUTO HEAL: OFF", function() CFG.autoHeal = not CFG.autoHeal end)
    btn("AUTO WIN: OFF", function() CFG.autoWin = not CFG.autoWin end)
    btn("AUTO RADIO: OFF", function() CFG.autoRadio = not CFG.autoRadio end)
    btn("AUTO REPORT: OFF", function() CFG.autoReport = not CFG.autoReport end)

    section("— АННИГИЛЯЦИЯ —", Color3.fromRGB(255,120,120))
    btn("KILL AURA: OFF", function() CFG.killAura = not CFG.killAura end)
    btn("ANNIHILATE: OFF", function() CFG.annihilate = not CFG.annihilate end, Color3.fromRGB(100,20,20))
    btn("💥 NUKE ALL", nuke, Color3.fromRGB(140,20,20))
    btn("☠ KILL ALL", killAll, Color3.fromRGB(140,0,0))
    btn("AUTO DODGE: OFF", function() CFG.autoDodge = not CFG.autoDodge end)
    btn("FREEZE ALL: OFF", function() CFG.freezeAll = not CFG.freezeAll end, Color3.fromRGB(60,60,140))

    section("— ЦЕЛЕВОЙ ИГРОК —", Color3.fromRGB(255,80,255))
    local nameBox = Instance.new("TextBox"); nameBox.Size = UDim2.new(1,-8,0,30); nameBox.Position = UDim2.new(0,4,0,y)
    nameBox.BackgroundColor3 = Color3.fromRGB(35,35,45); nameBox.Text = CFG.selectedTarget ~= "" and CFG.selectedTarget or "имя игрока..."
    nameBox.TextColor3 = Color3.new(1,1,1); nameBox.TextScaled = true; nameBox.Parent = scroll
    Instance.new("UICorner", nameBox).CornerRadius = UDim.new(0,6); y = y + 36
    local function setTarget() CFG.selectedTarget = nameBox.Text end
    btn("🎯 СТАТЬ ЦЕЛЬЮ", setTarget)
    btn("💨 ВЫКИНУТЬ", function() setTarget(); flingSpecificPlayer(nameBox.Text) end, Color3.fromRGB(120,20,120))
    btn("☠ УБИТЬ", function() setTarget(); killSpecificPlayer(nameBox.Text) end, Color3.fromRGB(120,0,0))
    btn("🌀 TP К ИГРОКУ", function() setTarget(); tpToPlayer(nameBox.Text) end, Color3.fromRGB(40,120,40))
    btn("🌀 TP ВСЕХ К СЕБЕ", tpAllToMe, Color3.fromRGB(40,120,40))

    section("— ЗАЩИТА / ВИЗУАЛ —", Color3.fromRGB(200,160,255))
    btn("GOD MODE: OFF", function() CFG.godMode = not CFG.godMode end)
    btn("ESP: ON", function() CFG.espEnabled = not CFG.espEnabled end)
    btn("FULLBRIGHT: ON", function() CFG.fullbright = not CFG.fullbright; setFullbright(CFG.fullbright) end)
    btn("ANTI-AFK: ON", function() CFG.antiAfk = not CFG.antiAfk end)

    btn("🛑 STOP ALL", function()
        stopFly(); stopNoclip(); stopFarm()
        CFG.flyEnabled=false; CFG.noclip=false; CFG.autoFarm=false; CFG.killAura=false
        CFG.autoDodge=false; CFG.autoDodgePro=false; CFG.annihilate=false; CFG.godMode=false
        CFG.speedBoost=false; CFG.espEnabled=false; CFG.autoCollect=false; CFG.autoPickup=false
        CFG.autoAimEnabled=false; CFG.autoShoot=false; CFG.autoUseKnife=false; CFG.autoEscape=false
        CFG.autoHeal=false; CFG.autoWin=false; CFG.autoRadio=false; CFG.autoReport=false
        CFG.invisible=false; CFG.freezeAll=false; state.flyDir=Vector3.zero
        local h=getHum(); if h then h.WalkSpeed=16 end
    end, Color3.fromRGB(120,30,30))

    local toggle = Instance.new("TextButton"); toggle.Size = UDim2.new(0,120,0,36); toggle.Position = UDim2.new(0,10,0,540)
    toggle.BackgroundColor3 = Color3.fromRGB(30,30,45); toggle.Text = "☠ HUB ☠"; toggle.TextColor3 = Color3.fromRGB(255,80,80)
    toggle.TextScaled = true; toggle.Parent = gui; Instance.new("UICorner", toggle).CornerRadius = UDim.new(0,8)
    toggle.MouseButton1Click:Connect(function() main.Visible = not main.Visible end)
end

buildUI()
startAntiAfk()
startAutoCollect()
startAutoPickup()
startAutoAim()
startAutoShoot()
startAutoKnife()
startAutoEscape()
startAutoDodgePro()
startAutoDodge()
startAutoHeal()
startAutoWin()
startAutoRadio()
startAutoReport()
startKillAura()
startAnnihilation()
startGodMode()
startSpeed()
startInvisible()
startFreezeAll()
setFullbright(CFG.fullbright)

LocalPlayer.CharacterAdded:Connect(function()
    task.wait(1)
    if CFG.flyEnabled then startFly() end
    if CFG.noclip then startNoclip() end
    if CFG.godMode then startGodMode() end
    if CFG.speedBoost then startSpeed() end
end)

print("[MM2] HUB v6 MOBILE загружен.")
