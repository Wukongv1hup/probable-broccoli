--[[
    HALOWIN ADMIN NPC TEST HARNESS
    Dành cho Roblox experience do bạn sở hữu / được phép chỉnh sửa.

    Đặt file này dưới dạng Script trong ServerScriptService.
    Tạo Model bot tên "HALOWIN_TestBot" trong Workspace:
      - Có Humanoid và HumanoidRootPart
    Gắn CollectionService tag "HALOWIN_Target" cho các NPC mục tiêu:
      - Mỗi NPC có Humanoid và HumanoidRootPart
    Chỉ NPC có tag HALOWIN_Target mới có thể bị bot nhắm tới.
    Script KHÔNG điều khiển nhân vật người chơi, không nhắm PvP,
    không tương tác với Blox Fruits hoặc executor bên ngoài experience.
]]

local Players = game:GetService("Players")
local CollectionService = game:GetService("CollectionService")
local PathfindingService = game:GetService("PathfindingService")
local RunService = game:GetService("RunService")

local CONFIG = {
    BotName = "HALOWIN_TestBot",
    TargetTag = "HALOWIN_Target",

    EnabledAtStart = false,
    ScanInterval = 0.75,
    MaxTargetDistance = 180,
    AttackDistance = 5.5,
    AttackDamage = 8,
    AttackCooldown = 0.65,

    SkillEnabled = true,
    SkillRadius = 12,
    SkillDamage = 18,
    SkillCooldown = 5,

    RepathInterval = 1.25,
    StuckCheckInterval = 2,
    StuckDistanceThreshold = 1.5,
    MaxPathRetries = 3,

    -- Bot dừng nếu có người chơi quá gần để tránh va chạm ngoài ý muốn.
    PauseNearPlayers = true,
    PlayerSafeDistance = 10,
}

local bot = workspace:WaitForChild(CONFIG.BotName)
local botHumanoid = bot:WaitForChild("Humanoid")
local botRoot = bot:WaitForChild("HumanoidRootPart")

local running = CONFIG.EnabledAtStart
local currentTarget = nil
local lastAttack = 0
local lastSkill = 0
local lastScan = 0
local lastPath = 0
local lastStuckCheck = 0
local lastPosition = botRoot.Position
local stuckCount = 0
local activePath = nil
local waypointIndex = 0
local connections = {}

local function getHumanoidAndRoot(model)
    if not model or not model:IsA("Model") then
        return nil, nil
    end
    local humanoid = model:FindFirstChildOfClass("Humanoid")
    local root = model:FindFirstChild("HumanoidRootPart")
    if humanoid and root and humanoid.Health > 0 then
        return humanoid, root
    end
    return nil, nil
end

local function isValidTarget(model)
    if not model or model == bot then
        return false
    end
    if not CollectionService:HasTag(model, CONFIG.TargetTag) then
        return false
    end
    local humanoid, root = getHumanoidAndRoot(model)
    return humanoid ~= nil and root ~= nil
end

local function nearestTarget()
    local best, bestDistance = nil, CONFIG.MaxTargetDistance
    for _, candidate in ipairs(CollectionService:GetTagged(CONFIG.TargetTag)) do
        if isValidTarget(candidate) then
            local _, root = getHumanoidAndRoot(candidate)
            local distance = (root.Position - botRoot.Position).Magnitude
            if distance < bestDistance then
                best = candidate
                bestDistance = distance
            end
        end
    end
    return best, bestDistance
end

local function playerTooClose()
    if not CONFIG.PauseNearPlayers then
        return false
    end
    for _, player in ipairs(Players:GetPlayers()) do
        local character = player.Character
        local _, root = getHumanoidAndRoot(character)
        if root and (root.Position - botRoot.Position).Magnitude < CONFIG.PlayerSafeDistance then
            return true
        end
    end
    return false
end

local function clearPath()
    activePath = nil
    waypointIndex = 0
end

local function computePath(destination)
    local path = PathfindingService:CreatePath({
        AgentRadius = 2,
        AgentHeight = 5,
        AgentCanJump = true,
        AgentCanClimb = true,
        WaypointSpacing = 4,
    })

    local ok = pcall(function()
        path:ComputeAsync(botRoot.Position, destination)
    end)

    if not ok or path.Status ~= Enum.PathStatus.Success then
        clearPath()
        return false
    end

    activePath = path
    waypointIndex = 2
    return true
end

local function moveAlongPath()
    if not activePath then
        return
    end

    local waypoints = activePath:GetWaypoints()
    local waypoint = waypoints[waypointIndex]
    if not waypoint then
        clearPath()
        return
    end

    if waypoint.Action == Enum.PathWaypointAction.Jump then
        botHumanoid.Jump = true
    end

    botHumanoid:MoveTo(waypoint.Position)
    local distance = (botRoot.Position - waypoint.Position).Magnitude
    if distance < 3 then
        waypointIndex += 1
        if waypointIndex > #waypoints then
            clearPath()
        end
    end
end

local function attackTarget(target)
    if not isValidTarget(target) then
        return
    end

    local targetHumanoid, targetRoot = getHumanoidAndRoot(target)
    local distance = (targetRoot.Position - botRoot.Position).Magnitude
    if distance > CONFIG.AttackDistance then
        return
    end

    local now = os.clock()
    if now - lastAttack >= CONFIG.AttackCooldown then
        lastAttack = now
        targetHumanoid:TakeDamage(CONFIG.AttackDamage)
    end

    if CONFIG.SkillEnabled and now - lastSkill >= CONFIG.SkillCooldown then
        lastSkill = now
        for _, candidate in ipairs(CollectionService:GetTagged(CONFIG.TargetTag)) do
            if isValidTarget(candidate) then
                local humanoid, root = getHumanoidAndRoot(candidate)
                if (root.Position - botRoot.Position).Magnitude <= CONFIG.SkillRadius then
                    humanoid:TakeDamage(CONFIG.SkillDamage)
                end
            end
        end
    end
end

local function resetMovement()
    botHumanoid:MoveTo(botRoot.Position)
    clearPath()
    stuckCount = 0
    lastPosition = botRoot.Position
end

local function setEnabled(value)
    running = value == true
    if not running then
        currentTarget = nil
        resetMovement()
    end
end

-- Simple server-side control switch:
-- set script attribute "Enabled" to true/false from Studio or another trusted server script.
script:SetAttribute("Enabled", running)
script:GetAttributeChangedSignal("Enabled"):Connect(function()
    setEnabled(script:GetAttribute("Enabled"))
end)

local function step()
    if not running or botHumanoid.Health <= 0 then
        return
    end

    if playerTooClose() then
        resetMovement()
        return
    end

    local now = os.clock()

    if not isValidTarget(currentTarget) or now - lastScan >= CONFIG.ScanInterval then
        lastScan = now
        currentTarget = nearestTarget()
        clearPath()
    end

    if not currentTarget then
        resetMovement()
        return
    end

    local targetHumanoid, targetRoot = getHumanoidAndRoot(currentTarget)
    if not targetHumanoid or not targetRoot then
        currentTarget = nil
        clearPath()
        return
    end

    local distance = (targetRoot.Position - botRoot.Position).Magnitude
    if distance <= CONFIG.AttackDistance then
        clearPath()
        botHumanoid:MoveTo(botRoot.Position)
        attackTarget(currentTarget)
    else
        if now - lastPath >= CONFIG.RepathInterval or not activePath then
            lastPath = now
            local ok = computePath(targetRoot.Position)
            if not ok then
                stuckCount += 1
            end
        end
        moveAlongPath()
    end

    if now - lastStuckCheck >= CONFIG.StuckCheckInterval then
        lastStuckCheck = now
        local moved = (botRoot.Position - lastPosition).Magnitude
        if moved < CONFIG.StuckDistanceThreshold and distance > CONFIG.AttackDistance then
            stuckCount += 1
            clearPath()
            botHumanoid.Jump = true
            if stuckCount >= CONFIG.MaxPathRetries then
                -- Recovery: stop current move and force a fresh path next cycle.
                botHumanoid:MoveTo(botRoot.Position)
                lastPath = 0
                stuckCount = 0
            end
        else
            stuckCount = 0
        end
        lastPosition = botRoot.Position
    end
end

local heartbeatConnection = RunService.Heartbeat:Connect(function()
    -- Throttle AI work; Heartbeat is only used as a stable server update loop.
    step()
end)
table.insert(connections, heartbeatConnection)

botHumanoid.Died:Connect(function()
    setEnabled(false)
end)

script.Destroying:Connect(function()
    setEnabled(false)
    for _, connection in ipairs(connections) do
        connection:Disconnect()
    end
end)

print("[HALOWIN] Admin NPC test harness loaded. Enabled =", running)
print("[HALOWIN] Add CollectionService tag '" .. CONFIG.TargetTag .. "' to test NPC models.")
