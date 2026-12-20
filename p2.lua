local function startAutoKnife()
    if state.autoKnifeConn then return end
    state.autoKnifeConn = RunService.Heartbeat:Connect(function()
        if not CFG.autoUseKnife then return end
        local c = getChar(); if not c then return end
        local tool = c:FindFirstChildOfClass("Tool"); if not tool then return end
        if not tool.Name:lower():find("knife") then return end
        for _, plr in ipairs(Players:GetPlayers()) do
            if plr ~= LocalPlayer and plr.Character then
                local hrp2 = plr.Character:FindFirstChild("HumanoidRootPart")
                if hrp2 and (hrp2.Position-getHRP().Position).Magnitude < CFG.killRange then
                    pcall(function() tool:Activate() end)
                    pcall(function() if tool:FindFirstChild("Handle") then firetouchinterest(tool.Handle, hrp2, 0); firetouchinterest(tool.Handle, hrp2, 1) end end)
                end
            end
        end
    end)
end

local function startAutoEscape()
    if state.escapeConn then return end
    state.escapeConn = RunService.Heartbeat:Connect(function()
        if not CFG.autoEscape then return end
        local root = getHRP(); if not root then return end
        for _, plr in ipairs(Players:GetPlayers()) do
            if plr ~= LocalPlayer and plr.Character then
                for _, tool in ipairs(plr.Character:GetChildren()) do
                    if tool:IsA("Tool") and tool.Name:lower():find("knife") then
                        local hrp2 = plr.Character:FindFirstChild("HumanoidRootPart")
                        if hrp2 and (hrp2.Position-root.Position).Magnitude < 40 then
                            local dir = (root.Position-hrp2.Position).Unit
                            root.CFrame = root.CFrame + dir * 25
                        end
                    end
                end
            end
        end
    end)
end

local function startAutoDodgePro()
    if state.dodgeProConn then return end
    state.dodgeProConn = RunService.Heartbeat:Connect(function()
        if not CFG.autoDodgePro then return end
        local root = getHRP(); if not root then return end
        for _, plr in ipairs(Players:GetPlayers()) do
            if plr ~= LocalPlayer and plr.Character then
                local hrp2 = plr.Character:FindFirstChild("HumanoidRootPart")
                if hrp2 then
                    for _, tool in ipairs(plr.Character:GetChildren()) do
                        if tool:IsA("Tool") and tool.Name:lower():find("knife") and (hrp2.Position-root.Position).Magnitude < 25 then
                            root.CFrame = root.CFrame + root.CFrame.RightVector * 20
                        end
                        if tool:IsA("Tool") and (tool.Name:lower():find("gun") or tool.Name:lower():find("pistol")) and (hrp2.Position-root.Position).Magnitude < 50 then
                            root.CFrame = root.CFrame + root.CFrame.RightVector * 25
                        end
                    end
                end
            end
        end
    end)
end

local function startAutoHeal()
    if state.healConn then return end
    state.healConn = RunService.Heartbeat:Connect(function()
        if not CFG.autoHeal then return end
        local h = getHum(); if h and h.Health < h.MaxHealth then h.Health = h.MaxHealth end
    end)
end

local function startAutoWin()
    if state.winConn then return end
    state.winConn = RunService.Heartbeat:Connect(function()
        if not CFG.autoWin then return end
        for _, obj in ipairs(workspace:GetDescendants()) do
            if obj:IsA("Tool") and (obj.Name:lower():find("knife") or obj.Name:lower():find("gun")) then
                local handle = obj:FindFirstChild("Handle")
                if handle then
                    local root = getHRP()
                    if root and (handle.Position-root.Position).Magnitude < 500 then
                        pcall(function() firetouchinterest(root, handle, 0); firetouchinterest(root, handle, 1) end)
                    end
                end
            end
        end
    end)
end

local function startAutoReport()
    if state.reportConn then return end
    state.reportConn = RunService.Heartbeat:Connect(function()
        if not CFG.autoReport then return end
        for _, plr in ipairs(Players:GetPlayers()) do
            if plr ~= LocalPlayer then
                pcall(function() local vu = game:GetService("VirtualUser"); vu:Button1Down(Vector2.new(0,0)); vu:Button1Up(Vector2.new(0,0)) end)
            end
        end
    end)
end

local function startAutoRadio()
    if state.radioConn then return end
    state.radioConn = RunService.Heartbeat:Connect(function()
        if not CFG.autoRadio then return end
        local c = getChar(); if not c then return end
        for _, obj in ipairs(c:GetChildren()) do
            if obj:IsA("Tool") and obj.Name:lower():find("radio") then pcall(function() obj:Activate() end) end
        end
    end)
end

local function startKillAura()
    if state.auraConn then return end
    state.auraConn = RunService.Heartbeat:Connect(function()
        if not CFG.killAura then return end
        local c = getChar(); if not c then return end
        local root = c:FindFirstChild("HumanoidRootPart"); if not root then return end
        local equipped = c:FindFirstChildOfClass("Tool"); if not equipped then return end
        for _, plr in ipairs(Players:GetPlayers()) do
            if plr ~= LocalPlayer and plr.Character then
                local hrp2 = plr.Character:FindFirstChild("HumanoidRootPart")
                if hrp2 and (hrp2.Position-root.Position).Magnitude < CFG.killRange then
                    pcall(function() if equipped:FindFirstChild("Handle") then firetouchinterest(equipped.Handle, hrp2, 0); firetouchinterest(equipped.Handle, hrp2, 1) end end)
                end
            end
        end
    end)
end

local function startAutoDodge()
    if state.dodgeConn then return end
    state.dodgeConn = RunService.Heartbeat:Connect(function()
        if not CFG.autoDodge then return end
        local root = getHRP(); if not root then return end
        for _, plr in ipairs(Players:GetPlayers()) do
            if plr ~= LocalPlayer and plr.Character then
                for _, tool in ipairs(plr.Character:GetChildren()) do
                    if tool:IsA("Tool") and tool.Name:lower():find("knife") then
                        local hrp2 = plr.Character:FindFirstChild("HumanoidRootPart")
                        if hrp2 and (hrp2.Position-root.Position).Magnitude < 20 then
                            root.CFrame = root.CFrame + root.CFrame.RightVector * 15
                        end
                    end
                end
            end
        end
    end)
end

local function startGodMode()
    if state.godConn then return end
    state.godConn = RunService.Heartbeat:Connect(function()
        if not CFG.godMode then return end
        local h = getHum(); if h then h.Health = h.MaxHealth end
    end)
end

local function startSpeed()
    if state.speedConn then return end
    state.speedConn = RunService.Heartbeat:Connect(function()
        if not CFG.speedBoost then return end
        local h = getHum(); if h then h.WalkSpeed = CFG.speedValue end
    end)
end

local function startInvisible()
    if state.invisConn then return end
    state.invisConn = RunService.Heartbeat:Connect(function()
        if not CFG.invisible then
            if state.invisApplied then
                local c = getChar()
                if c then for _, p in ipairs(c:GetDescendants()) do if p:IsA("BasePart") then p.LocalTransparencyModifier = 0 end end end
                state.invisApplied = false
            end
            return
        end
        local c = getChar()
        if c then for _, p in ipairs(c:GetDescendants()) do if p:IsA("BasePart") then p.LocalTransparencyModifier = 1 end end end
        state.invisApplied = true
    end)
end

local function startFreezeAll()
    if state.freezeConn then return end
    state.freezeConn = RunService.Heartbeat:Connect(function()
        if not CFG.freezeAll then
            if next(state.frozenPlayers) then
                for plr in pairs(state.frozenPlayers) do
                    if plr.Character then local h = plr.Character:FindFirstChild("HumanoidRootPart"); if h then h.Anchored = false end end
                end
                state.frozenPlayers = {}
            end
            return
        end
        for _, plr in ipairs(Players:GetPlayers()) do
            if plr ~= LocalPlayer and plr.Character then
                local h = plr.Character:FindFirstChild("HumanoidRootPart")
                if h then h.Anchored = true; state.frozenPlayers[plr] = true end
            end
        end
    end)
end

local function annihilateAll()
    local root = getHRP(); if not root then return end
    for _, plr in ipairs(Players:GetPlayers()) do
        if plr ~= LocalPlayer and plr.Character then
            local hrp2 = plr.Character:FindFirstChild("HumanoidRootPart")
            if hrp2 and (hrp2.Position-root.Position).Magnitude < CFG.annihRange then
                pcall(function() local bv=Instance.new("BodyVelocity"); bv.MaxForce=Vector3.new(1e8,1e8,1e8); local dir=(hrp2.Position-root.Position).Unit; bv.Velocity=dir*CFG.flingPower+Vector3.new(0,3000,0); bv.Parent=hrp2; task.delay(0.4,function() if bv then bv:Destroy() end end) end)
            end
        end
    end
end

local function startAnnihilation()
    if state.annihConn then return end
    state.annihConn = RunService.Heartbeat:Connect(function() if not CFG.annihilate then return end; annihilateAll() end)
end

local function nuke()
    local root = getHRP(); if not root then return end
    for _, plr in ipairs(Players:GetPlayers()) do
        if plr ~= LocalPlayer and plr.Character then
            local hrp2 = plr.Character:FindFirstChild("HumanoidRootPart")
            if hrp2 then
                pcall(function() local bv=Instance.new("BodyVelocity"); bv.MaxForce=Vector3.new(1e9,1e9,1e9); bv.Velocity=Vector3.new(math.random(-CFG.nukePower,CFG.nukePower),CFG.nukePower,math.random(-CFG.nukePower,CFG.nukePower)); bv.Parent=hrp2; task.delay(0.5,function() if bv then bv:Destroy() end end) end)
            end
        end
    end
end
