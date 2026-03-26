_G.AutoFarmTree = true

local Players = game:GetService("Players")
local player = Players.LocalPlayer

--// CHARACTER
local function getChar()
    return player.Character or player.CharacterAdded:Wait()
end

local function getRoot()
    return getChar():WaitForChild("HumanoidRootPart")
end

--// CHECK TREE
local function isTreeAlive(tree)
    if not tree or tree.Parent == nil then return false end

    local part = tree:FindFirstChild("HumanoidRootPart")
        or tree.PrimaryPart
        or tree:FindFirstChildWhichIsA("BasePart")

    if not part then return false end
    if part.Position.Y < -5 then return false end
    if part.Transparency > 0.8 then return false end

    return true
end

--// FIND TREE
local function getNearestTree()
    local root = getRoot()
    local closest, dist = nil, math.huge

    for _, v in ipairs(workspace:GetDescendants()) do
        if v:IsA("Model") and v.Name == "Small Tree" and isTreeAlive(v) then
            
            local part = v:FindFirstChild("HumanoidRootPart")
                or v.PrimaryPart
                or v:FindFirstChildWhichIsA("BasePart")

            if part then
                local d = (part.Position - root.Position).Magnitude
                if d < dist then
                    dist = d
                    closest = part
                end
            end
        end
    end

    return closest
end

--// TP + เริ่มบินวน
local RunService = game:GetService("RunService")
local angle = 0

local function orbitTree(target)
    local root = getRoot()
    
    angle += 0.15 -- ความเร็วหมุน
    
    local radius = 6 -- ระยะห่างจากต้นไม้
    local height = 4 -- ความสูง
    
    local offset = Vector3.new(
        math.cos(angle) * radius,
        height,
        math.sin(angle) * radius
    )

    local pos = target.Position + offset
    
    -- หันหน้าหาต้นไม้ตลอด
    root.CFrame = CFrame.new(pos, target.Position)
end

--// ATTACK
local vu = game:GetService("VirtualUser")
local function attack()
    vu:CaptureController()
    vu:Button1Down(Vector2.new(0,0))
    vu:Button1Up(Vector2.new(0,0))
end

--// LOOP
task.spawn(function()
    while _G.AutoFarmTree do
        
        local tree = getNearestTree()
        
        if tree then
            -- วาร์ปครั้งแรก
            getChar():PivotTo(CFrame.new(tree.Position + Vector3.new(0,5,0)))
            
            -- บินวน + ตี
            for i = 1, 200 do
                if not tree or tree.Parent == nil then break end
                
                orbitTree(tree)
                attack()
                
                task.wait() -- เร็วสุด
            end
        else
            task.wait(0.5)
        end
        
        task.wait()
    end
end)
