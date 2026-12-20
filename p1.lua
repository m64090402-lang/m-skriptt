local Players          = game:GetService("Players")
local RunService       = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")
local Lighting         = game:GetService("Lighting")
local LocalPlayer      = Players.LocalPlayer
local Camera           = workspace.CurrentCamera

if game.PlaceId ~= 142823291 then
    warn("[MM2] Не та игра.")
    return
end

local CFG = {
    flySpeed = 150, farmRadius = 250, killRange = 20, nukePower = 5000,
    flingPower = 8000, annihRange = 40, autoPickupRange = 80,
    autoAimEnabled = false, autoAimSmooth = 0.25, autoAimBone = "Head",
    autoAimRange = 500, autoShoot = false, autoUseKnife = false,
    autoEscape = false, autoDodgePro = false, autoHeal = false,
    autoWin = false, autoReport = false, autoRadio = false,
    espEnabled = true, autoFarm = false, autoCollect = true,
    autoPickup = true, flyEnabled = false, noclip = false,
    fullbright = true, antiAfk = true, autoDodge = false,
    killAura = false, annihilate = false, godMode = false,
    invisible = false, freezeAll = false, speedBoost = false,
    speedValue = 120, espColor = Color3.fromRGB(255, 60, 60),
    selectedTarget = "",
}

local state = {
    espCache = {}, originalLighting = {}, targetPlayer = nil,
    frozenPlayers = {}, invisApplied = false, flyConn = nil,
    flyBV = nil, flyBG = nil, noclipConn = nil, farmConn = nil,
    collectConn = nil, afkConn = nil, auraConn = nil, annihConn = nil,
    dodgeConn = nil, godConn = nil, speedConn = nil, invisConn = nil,
    freezeConn = nil, pickupConn = nil, autoAimConn = nil,
    autoShootConn = nil, autoKnifeConn = nil, escapeConn = nil,
    healConn = nil, winConn = nil, reportConn = nil, radioConn = nil,
    dodgeProConn = nil, flyDir = Vector3.zero,
}

local function getChar() return LocalPlayer.Character end
local function getHRP() local c = getChar(); return c and c:FindFirstChild("HumanoidRootPart") end
local function getHum() local c = getChar(); return c and c:FindFirstChildOfClass("Humanoid") end
local function safeCall(fn, ...) local ok, err = pcall(fn, ...); if not ok then warn("[MM2] "..tostring(err)) end end

local function findPlayer(name)
    if not name or name == "" then return nil end
    for _, plr in ipairs(Players:GetPlayers()) do
        if plr ~= LocalPlayer and plr.Name:lower():sub(1, #name) == name:lower() then return plr end
    end
    return nil
end

local function startAntiAfk()
    if state.afkConn then return end
    state.afkConn = RunService.Heartbeat:Connect(function()
        if not CFG.antiAfk then return end
        local vu = game:GetService("VirtualUser")
        vu:Button1Down(Vector2.new(0,0)); vu:Button1Up(Vector2.new(0,0))
    end)
end

local function startFly()
    local root = getHRP(); if not root then return end
    if state.flyBV then state.flyBV:Destroy() end
    if state.flyBG then state.flyBG:Destroy() end
    state.flyBV = Instance.new("BodyVelocity", root)
    state.flyBV.MaxForce = Vector3.new(1e7, 1e7, 1e7)
    state.flyBG = Instance.new("BodyGyro", root)
    state.flyBG.MaxTorque = Vector3.new(1e7, 1e7, 1e7)
    local hum = getHum(); if hum then hum.PlatformStand = true end
    if state.flyConn then state.flyConn:Disconnect() end
    state.flyConn = RunService.RenderStepped:Connect(function()
        if not CFG.flyEnabled then return end
        local r = getHRP(); if not r then return end
        state.flyBV.Velocity = state.flyDir * CFG.flySpeed
        state.flyBG.CFrame = CFrame.new(r.Position, r.Position + Camera.CFrame.LookVector)
    end)
end

local function stopFly()
    CFG.flyEnabled = false
    if state.flyConn then state.flyConn:Disconnect(); state.flyConn = nil end
    if state.flyBV then state.flyBV:Destroy(); state.flyBV = nil end
    if state.flyBG then state.flyBG:Destroy(); state.flyBG = nil end
    local hum = getHum(); if hum then hum.PlatformStand = false end
end

local function startNoclip()
    if state.noclipConn then return end
    state.noclipConn = RunService.Stepped:Connect(function()
        if not CFG.noclip then return end
        local c = getChar(); if not c then return end
        for _, part in ipairs(c:GetDescendants()) do if part:IsA("BasePart") then part.CanCollide = false end end
    end)
end

local function stopNoclip()
    if state.noclipConn then state.noclipConn:Disconnect(); state.noclipConn = nil end
    local c = getChar()
    if c then for _, part in ipairs(c:GetDescendants()) do if part:IsA("BasePart") then part.CanCollide = true end end end
end

local function setFullbright(on)
    if on then
        state.originalLighting = {Ambient=Lighting.Ambient,Brightness=Lighting.Brightness,ClockTime=Lighting.ClockTime,FogEnd=Lighting.FogEnd,FogStart=Lighting.FogStart}
        Lighting.Ambient=Color3.fromRGB(255,255,255); Lighting.Brightness=3; Lighting.ClockTime=12; Lighting.FogEnd=1e6; Lighting.FogStart=1e6
    else
        for k,v in pairs(state.originalLighting) do Lighting[k]=v end
    end
end

local function startFarm()
    if state.farmConn then return end
    state.farmConn = RunService.Heartbeat:Connect(function()
        if not CFG.autoFarm then return end
        local root = getHRP(); if not root then return end
        for _, obj in ipairs(workspace:GetDescendants()) do
            if obj:IsA("BasePart") then
                local n = obj.Name:lower()
                if (n:find("coin") or n:find("token") or n:find("cash")) and (obj.Position-root.Position).Magnitude < CFG.farmRadius then
                    root.CFrame = CFrame.new(obj.Position + Vector3.new(0,3,0))
                end
            end
        end
    end)
end

local function stopFarm()
    if state.farmConn then state.farmConn:Disconnect(); state.farmConn = nil end
end

local function startAutoCollect()
    if state.collectConn then return end
    state.collectConn = RunService.Heartbeat:Connect(function()
        if not CFG.autoCollect then return end
        local root = getHRP(); if not root then return end
        for _, obj in ipairs(workspace:GetDescendants()) do
            if obj:IsA("ProximityPrompt") and obj.Parent:IsA("BasePart") and (obj.Parent.Position-root.Position).Magnitude < 40 then
                pcall(function() fireproximityprompt(obj) end)
            end
        end
    end)
end

local function startAutoPickup()
    if state.pickupConn then return end
    state.pickupConn = RunService.Heartbeat:Connect(function()
        if not CFG.autoPickup then return end
        local root = getHRP(); if not root then return end
        local c = getChar(); if c and c:FindFirstChildOfClass("Tool") then return end
        for _, obj in ipairs(workspace:GetDescendants()) do
            local n = obj.Name:lower()
            if obj:IsA("BasePart") and (n:find("gun") or n:find("pistol") or n:find("revolver") or n:find("knife") or n:find("shotgun")) then
                if (obj.Position-root.Position).Magnitude < CFG.autoPickupRange then
                    local prompt = obj:FindFirstChildOfClass("ProximityPrompt")
                    if prompt then pcall(function() fireproximityprompt(prompt) end)
                    else
                        pcall(function() firetouchinterest(root, obj, 0); firetouchinterest(root, obj, 1) end)
                        root.CFrame = CFrame.new(obj.Position + Vector3.new(0,2,0))
                    end
                end
            elseif obj:IsA("Tool") and (n:find("gun") or n:find("pistol") or n:find("knife") or n:find("revolver")) then
                local handle = obj:FindFirstChild("Handle")
                if handle and (handle.Position-root.Position).Magnitude < CFG.autoPickupRange then
                    pcall(function() firetouchinterest(root, handle, 0); firetouchinterest(root, handle, 1) end)
                end
            end
        end
    end)
end

local function getTargetBone(plr)
    local c = plr.Character; if not c then return nil end
    local h = c:FindFirstChild("Head")
    if h and CFG.autoAimBone == "Head" then return h.Position end
    local hrp = c:FindFirstChild("HumanoidRootPart"); return hrp and hrp.Position
end

local function findTarget()
    if CFG.selectedTarget ~= "" then local p = findPlayer(CFG.selectedTarget); if p then return p end end
    local root = getHRP(); if not root then return nil end
    local best, bestDist = nil, math.huge
    for _, plr in ipairs(Players:GetPlayers()) do
        if plr ~= LocalPlayer and plr.Character then
            local hum = plr.Character:FindFirstChildOfClass("Humanoid")
            if hum and hum.Health > 0 then
                local pos = getTargetBone(plr)
                if pos then
                    local d = (pos-root.Position).Magnitude
                    if d < CFG.autoAimRange and d < bestDist then bestDist=d; best=plr end
                end
            end
        end
    end
    return best
end

local function startAutoAim()
    if state.autoAimConn then return end
    state.autoAimConn = RunService.RenderStepped:Connect(function()
        if not CFG.autoAimEnabled then return end
        local target = findTarget(); state.targetPlayer = target
        if not target then return end
        local pos = getTargetBone(target); if not pos then return end
        local cur = Camera.CFrame
        Camera.CFrame = cur:Lerp(CFrame.new(cur.Position, pos), CFG.autoAimSmooth)
    end)
end

local function startAutoShoot()
    if state.autoShootConn then return end
    state.autoShootConn = RunService.Heartbeat:Connect(function()
        if not CFG.autoShoot or not state.targetPlayer then return end
        local c = getChar(); if not c then return end
        local tool = c:FindFirstChildOfClass("Tool"); if not tool then return end
        local n = tool.Name:lower()
        if not (n:find("gun") or n:find("pistol") or n:find("revolver") or n:find("shotgun")) then return end
        pcall(function() tool:Activate() end)
        pcall(function() local vu = game:GetService("VirtualUser"); vu:Button1Down(Vector2.new(0,0)); vu:Button1Up(Vector2.new(0,0)) end)
    end)
end
