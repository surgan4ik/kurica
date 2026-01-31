-- [[ RIVALS BURGER V10 - WALL CHECK & HEADSHOT ]]
local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")
local LocalPlayer = Players.LocalPlayer
local Camera = workspace.CurrentCamera
local Mouse = LocalPlayer:GetMouse()

_G.Settings = {
    Aimbot = true,
    AimSmoothness = 0.2,
    Trigger = true,
    Hitboxes = true,
    HitboxSize = 6,
    TeamCheck = true,
    WallCheck = true -- Новая функция
}

-- [ ФУНКЦИЯ ПРОВЕРКИ ВИДИМОСТИ (WALL CHECK) ]
local function IsVisible(targetPart)
    if not _G.Settings.WallCheck then return true end
    
    local ray = Ray.new(Camera.CFrame.Position, (targetPart.Position - Camera.CFrame.Position).Unit * 500)
    local hit, pos = workspace:FindPartOnRayWithIgnoreList(ray, {LocalPlayer.Character, Camera})
    
    if hit and hit:IsDescendantOf(targetPart.Parent) then
        return true
    end
    return false
end

-- [ ПОИСК БЛИЖАЙШЕЙ ВИДИМОЙ ГОЛОВЫ ]
local function GetClosestVisibleHead()
    local closest = nil
    local maxDist = math.huge

    for _, plr in pairs(Players:GetPlayers()) do
        if plr ~= LocalPlayer and plr.Character and plr.Character:FindFirstChild("Head") then
            if _G.Settings.TeamCheck and plr.Team == LocalPlayer.Team then continue end
            
            local head = plr.Character.Head
            local pos, onScreen = Camera:WorldToViewportPoint(head.Position)
            
            if onScreen and IsVisible(head) then
                local dist = (Vector2.new(pos.X, pos.Y) - Vector2.new(Mouse.X, Mouse.Y)).Magnitude
                if dist < maxDist then
                    maxDist = dist
                    closest = head
                end
            end
        end
    end
    return closest
end

-- [ ГЛАВНЫЙ ЦИКЛ ]
RunService.RenderStepped:Connect(function()
    -- АИМБОТ С ПРОВЕРКОЙ СТЕН
    if _G.Settings.Aimbot and UserInputService:IsMouseButtonPressed(Enum.UserInputType.MouseButton2) then
        local targetHead = GetClosestVisibleHead()
        if targetHead then
            Camera.CFrame = Camera.CFrame:Lerp(CFrame.new(Camera.CFrame.Position, targetHead.Position), _G.Settings.AimSmoothness)
        end
    end

    -- ОБРАБОТКА ИГРОКОВ (ХИТБОКСЫ)
    for _, plr in pairs(Players:GetPlayers()) do
        if plr ~= LocalPlayer and plr.Character then
            local head = plr.Character:FindFirstChild("Head")
            if head then
                if _G.Settings.Hitboxes then
                    head.Size = Vector3.new(_G.Settings.HitboxSize, _G.Settings.HitboxSize, _G.Settings.HitboxSize)
                    head.Transparency = 0.7
                    head.CanCollide = false
                else
                    head.Size = Vector3.new(1.2, 1.2, 1.2)
                    head.Transparency = 0
                end
            end
        end
    end

    -- ТРИГГЕРБОТ С ПРОВЕРКОЙ СТЕН
    if _G.Settings.Trigger and Mouse.Target then
        local hit = Mouse.Target
        if hit and hit.Parent:FindFirstChild("Humanoid") then
            local targetPlayer = Players:GetPlayerFromCharacter(hit.Parent)
            if targetPlayer and targetPlayer ~= LocalPlayer then
                if _G.Settings.TeamCheck and targetPlayer.Team == LocalPlayer.Team then return end
                
                -- Стреляем только если цель реально видна
                if IsVisible(hit) then
                    if mouse1click then mouse1click() elseif tap then tap() end
                end
            end
        end
    end
end)

-- МОБИЛЬНАЯ КНОПКА (HEAD + WALLCHECK TOGGLE)
local MobileGui = Instance.new("ScreenGui", game:GetService("CoreGui"))
local ToggleBtn = Instance.new("TextButton", MobileGui)
ToggleBtn.Size = UDim2.new(0, 60, 0, 60)
ToggleBtn.Position = UDim2.new(0, 10, 0.4, 0)
ToggleBtn.Text = "WALL: ON"
ToggleBtn.BackgroundColor3 = Color3.fromRGB(0, 150, 255)
ToggleBtn.TextColor3 = Color3.new(1, 1, 1)
Instance.new("UICorner", ToggleBtn).CornerRadius = UDim.new(0, 30)

ToggleBtn.MouseButton1Click:Connect(function()
    _G.Settings.WallCheck = not _G.Settings.WallCheck
    ToggleBtn.Text = _G.Settings.WallCheck and "WALL: ON" or "WALL: OFF"
    ToggleBtn.BackgroundColor3 = _G.Settings.WallCheck and Color3.fromRGB(0, 150, 255) or Color3.fromRGB(200, 0, 0)
end)

