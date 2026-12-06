-- HALOWIN CLIENT UI
-- IMPORTANT: Put this file in a LocalScript under StarterPlayer > StarterPlayerScripts
-- Do NOT run this client UI as a normal Script in ServerScriptService.
-- The Admin NPC server harness is provided separately.

-- PHẦN A: HALOWIN CLIENT UI (LocalScript)
-- Nguồn gốc: HALOWIN.lua
-- =====================================================================

--[[
    HALOWIN - Blox Fruits themed client UI
    Single-file Roblox LocalScript UI for an experience you own/manage.
    Feature switches are UI/config state only; no executor or exploit automation.
    Asset: 105974078675706
]]

local Players = game:GetService("Players")
local TweenService = game:GetService("TweenService")
local Lighting = game:GetService("Lighting")
local UserInputService = game:GetService("UserInputService")
local RunService = game:GetService("RunService")

local player = Players.LocalPlayer
local playerGui = player:WaitForChild("PlayerGui")

local CONFIG = {
    Game = "BloxFruits",
    Version = "1",
    MenuName = "HALOWIN",
    LogoAssetId = "rbxassetid://105974078675706",
    Language = "Tiếng Việt",
}

local C = {
    bg = Color3.fromRGB(8, 12, 20),
    panel = Color3.fromRGB(17, 20, 29),
    panel2 = Color3.fromRGB(25, 25, 32),
    orange = Color3.fromRGB(255, 111, 24),
    orange2 = Color3.fromRGB(196, 55, 22),
    red = Color3.fromRGB(125, 24, 29),
    white = Color3.fromRGB(245, 240, 235),
    muted = Color3.fromRGB(157, 151, 151),
    off = Color3.fromRGB(66, 68, 75),
    green = Color3.fromRGB(80, 190, 115),
}

local old = playerGui:FindFirstChild("HALOWIN_GUI")
if old then old:Destroy() end

local gui = Instance.new("ScreenGui")
gui.Name = "HALOWIN_GUI"
gui.ResetOnSpawn = false
gui.IgnoreGuiInset = true
gui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
gui.Parent = playerGui

local function make(className, props, parent)
    local obj = Instance.new(className)
    for k, v in pairs(props or {}) do obj[k] = v end
    obj.Parent = parent
    return obj
end

local function round(obj, radius)
    make("UICorner", {CornerRadius = UDim.new(0, radius or 10)}, obj)
end

local function outline(obj, color, thickness)
    return make("UIStroke", {
        Color = color or C.orange,
        Thickness = thickness or 1,
        Transparency = 0.12,
    }, obj)
end

local function tween(obj, duration, props)
    local t = TweenService:Create(obj, TweenInfo.new(duration, Enum.EasingStyle.Quart, Enum.EasingDirection.Out), props)
    t:Play()
    return t
end

local function label(parent, text, size, position, color, font, textSize, xAlign)
    return make("TextLabel", {
        BackgroundTransparency = 1,
        Size = size,
        Position = position,
        Text = text,
        TextColor3 = color or C.white,
        Font = font or Enum.Font.Gotham,
        TextSize = textSize or 13,
        TextXAlignment = xAlign or Enum.TextXAlignment.Left,
        TextYAlignment = Enum.TextYAlignment.Center,
        TextWrapped = true,
    }, parent)
end

-- Notification stack
local notificationHolder = make("Frame", {
    Name = "Notifications",
    BackgroundTransparency = 1,
    Size = UDim2.fromOffset(300, 240),
    Position = UDim2.new(1, -315, 0, 18),
}, gui)
make("UIListLayout", {
    Padding = UDim.new(0, 8),
    SortOrder = Enum.SortOrder.LayoutOrder,
    VerticalAlignment = Enum.VerticalAlignment.Top,
}, notificationHolder)

local function notify(title, message, duration)
    local card = make("Frame", {
        BackgroundColor3 = C.panel,
        BackgroundTransparency = 0.04,
        BorderSizePixel = 0,
        Size = UDim2.new(1, 0, 0, 68),
    }, notificationHolder)
    round(card, 10)
    outline(card, C.orange, 1.3)
    label(card, "🎃  " .. title, UDim2.new(1, -18, 0, 26), UDim2.fromOffset(10, 5), C.orange, Enum.Font.GothamBold, 14)
    label(card, message, UDim2.new(1, -18, 0, 29), UDim2.fromOffset(10, 32), C.white, Enum.Font.Gotham, 11)
    card.BackgroundTransparency = 1
    card.Size = UDim2.new(1, 0, 0, 0)
    tween(card, 0.2, {BackgroundTransparency = 0.04, Size = UDim2.new(1, 0, 0, 68)})
    task.delay(duration or 3, function()
        if card.Parent then
            tween(card, 0.18, {BackgroundTransparency = 1, Size = UDim2.new(1, 0, 0, 0)})
            task.wait(0.2)
            if card.Parent then card:Destroy() end
        end
    end)
end

-- Main window
local main = make("Frame", {
    Name = "Main",
    AnchorPoint = Vector2.new(0.5, 0.5),
    Size = UDim2.fromOffset(700, 440),
    Position = UDim2.fromScale(0.5, 0.5),
    BackgroundColor3 = C.bg,
    BorderSizePixel = 0,
    Visible = false,
}, gui)
round(main, 15)
outline(main, C.orange, 2)

-- Scale the complete menu down on smaller screens without cropping its edges.
local mainScale = make("UIScale", {Scale = 1}, main)
local function updateMainScale()
    local camera = workspace.CurrentCamera
    if not camera then return end
    local viewport = camera.ViewportSize
    local scale = math.min(1, (viewport.X - 18) / 720, (viewport.Y - 18) / 460)
    mainScale.Scale = math.max(0.48, scale)
end
updateMainScale()
if workspace.CurrentCamera then
    workspace.CurrentCamera:GetPropertyChangedSignal("ViewportSize"):Connect(updateMainScale)
end

local top = make("Frame", {
    Size = UDim2.new(1, 0, 0, 66),
    BackgroundColor3 = C.panel,
    BorderSizePixel = 0,
}, main)
round(top, 14)

local logo = make("ImageLabel", {
    Size = UDim2.fromOffset(46, 46),
    Position = UDim2.fromOffset(10, 10),
    BackgroundColor3 = C.bg,
    Image = CONFIG.LogoAssetId,
    ScaleType = Enum.ScaleType.Crop,
    BorderSizePixel = 0,
}, top)
round(logo, 100)
outline(logo, C.orange, 2)

label(top, "HALOWIN", UDim2.fromOffset(250, 32), UDim2.fromOffset(66, 7), C.orange, Enum.Font.GothamBlack, 21)
label(top, "BLOX FRUITS  •  HALLOWEEN EDITION", UDim2.fromOffset(300, 20), UDim2.fromOffset(68, 36), C.muted, Enum.Font.Gotham, 10)

local minimize = make("TextButton", {
    Size = UDim2.fromOffset(30, 28),
    Position = UDim2.new(1, -72, 0, 19),
    BackgroundColor3 = C.panel2,
    Text = "—",
    TextColor3 = C.orange,
    Font = Enum.Font.GothamBold,
    TextSize = 17,
    BorderSizePixel = 0,
}, top)
round(minimize, 8)

local close = make("TextButton", {
    Size = UDim2.fromOffset(30, 28),
    Position = UDim2.new(1, -36, 0, 19),
    BackgroundColor3 = C.panel2,
    Text = "×",
    TextColor3 = C.orange,
    Font = Enum.Font.GothamBold,
    TextSize = 20,
    BorderSizePixel = 0,
}, top)
round(close, 8)

-- Dragging
do
    local dragging, dragInput, dragStart, startPos
    top.InputBegan:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
            dragging = true
            dragStart = input.Position
            startPos = main.Position
            input.Changed:Connect(function()
                if input.UserInputState == Enum.UserInputState.End then dragging = false end
            end)
        end
    end)
    top.InputChanged:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch then
            dragInput = input
        end
    end)
    UserInputService.InputChanged:Connect(function(input)
        if dragging and input == dragInput then
            local delta = input.Position - dragStart
            main.Position = UDim2.new(startPos.X.Scale, startPos.X.Offset + delta.X, startPos.Y.Scale, startPos.Y.Offset + delta.Y)
        end
    end)
end

-- Floating round logo toggles menu
local floating = make("ImageButton", {
    Name = "FloatingLogo",
    Size = UDim2.fromOffset(48, 48),
    Position = UDim2.new(0, 14, 0.48, 0),
    BackgroundColor3 = C.panel,
    Image = CONFIG.LogoAssetId,
    ScaleType = Enum.ScaleType.Crop,
    BorderSizePixel = 0,
}, gui)
round(floating, 100)
outline(floating, C.orange, 2)
make("UIScale", {Scale = 0.92}, floating)
make("UIAspectRatioConstraint", {AspectRatio = 1}, floating)

local function toggleMenu()
    -- Logo nổi luôn dùng để đóng/mở cửa sổ menu.
    main.Visible = not main.Visible
    floating.Visible = true
end
floating.Activated:Connect(toggleMenu)

-- Nút gạch ngang và nút X đều đóng cửa sổ; logo nổi vẫn còn để mở lại.
minimize.Activated:Connect(function()
    main.Visible = false
    floating.Visible = true
end)
close.Activated:Connect(function()
    main.Visible = false
    floating.Visible = true
    notify("HALOWIN", "Menu đã đóng. Chạm logo HALOWIN để mở lại.")
end)

-- Sidebar and content
local sidebar = make("ScrollingFrame", {
    Size = UDim2.new(0, 154, 1, -80),
    Position = UDim2.fromOffset(8, 74),
    BackgroundColor3 = C.panel,
    BorderSizePixel = 0,
    CanvasSize = UDim2.new(0, 0, 0, 0),
    AutomaticCanvasSize = Enum.AutomaticSize.Y,
    ScrollBarThickness = 3,
    ScrollBarImageColor3 = C.orange,
}, main)
round(sidebar, 11)

local content = make("Frame", {
    Size = UDim2.new(1, -174, 1, -80),
    Position = UDim2.fromOffset(166, 74),
    BackgroundColor3 = C.panel,
    BorderSizePixel = 0,
}, main)
round(content, 11)

local pageHeading = label(content, "HOME", UDim2.new(1, -24, 0, 38), UDim2.fromOffset(13, 7), C.orange, Enum.Font.GothamBlack, 19)
local search = make("TextBox", {
    Size = UDim2.fromOffset(170, 28),
    Position = UDim2.new(1, -182, 0, 8),
    BackgroundColor3 = C.bg,
    PlaceholderText = "⌕  Tìm chức năng...",
    PlaceholderColor3 = C.muted,
    Text = "",
    TextColor3 = C.white,
    Font = Enum.Font.Gotham,
    TextSize = 11,
    ClearTextOnFocus = false,
    BorderSizePixel = 0,
}, content)
round(search, 8)
outline(search, C.red, 1)

local pages, pageButtons = {}, {}
local currentPage = "Home"

local function createPage(name)
    local page = make("ScrollingFrame", {
        Name = name,
        Size = UDim2.new(1, -22, 1, -58),
        Position = UDim2.fromOffset(11, 49),
        BackgroundTransparency = 1,
        BorderSizePixel = 0,
        ScrollBarThickness = 3,
        ScrollBarImageColor3 = C.orange,
        CanvasSize = UDim2.new(0, 0, 0, 0),
        Visible = false,
    }, content)
    local layout = make("UIListLayout", {
        Padding = UDim.new(0, 7),
        SortOrder = Enum.SortOrder.LayoutOrder,
    }, page)
    layout:GetPropertyChangedSignal("AbsoluteContentSize"):Connect(function()
        page.CanvasSize = UDim2.new(0, 0, 0, layout.AbsoluteContentSize.Y + 12)
    end)
    pages[name] = page
    return page
end

local function showPage(name)
    currentPage = name
    pageHeading.Text = string.upper(name)
    for pageName, page in pairs(pages) do page.Visible = pageName == name end
    for pageName, button in pairs(pageButtons) do
        button.BackgroundColor3 = pageName == name and C.orange2 or C.bg
    end
    search.Text = ""
    for _, page in pairs(pages) do
        for _, child in ipairs(page:GetChildren()) do
            if child:IsA("Frame") then child.Visible = true end
        end
    end
end

local navLayout = make("UIListLayout", {
    Padding = UDim.new(0, 5),
    SortOrder = Enum.SortOrder.LayoutOrder,
}, sidebar)
make("UIPadding", {
    PaddingTop = UDim.new(0, 10),
    PaddingLeft = UDim.new(0, 8),
    PaddingRight = UDim.new(0, 8),
}, sidebar)

local navNames = {
    {"Home", "⌂"},
    {"General", "⚙"},
    {"Farm", "♜"},
    {"Boss", "☠"},
    {"Sea Event", "⚓"},
    {"Fruit", "◆"},
    {"Inventory", "▣"},
    {"Teleport", "➤"},
    {"Settings", "☼"},
    {"Events", "🎃"},
    {"Race", "♜"},
    {"Craft", "⚒"},
    {"PvP", "⚔"},
    {"Visual", "◉"},
    {"Misc", "☷"},
}

for _, item in ipairs(navNames) do
    local name, icon = item[1], item[2]
    local button = make("TextButton", {
        Size = UDim2.new(1, 0, 0, 32),
        BackgroundColor3 = C.bg,
        Text = icon .. "   " .. name,
        TextColor3 = C.white,
        Font = Enum.Font.GothamBold,
        TextSize = 12,
        TextXAlignment = Enum.TextXAlignment.Left,
        BorderSizePixel = 0,
    }, sidebar)
    round(button, 8)
    make("UIPadding", {PaddingLeft = UDim.new(0, 10)}, button)
    pageButtons[name] = button
    button.Activated:Connect(function() showPage(name) end)
    createPage(name)
end

local function section(page, title)
    local row = make("Frame", {
        Size = UDim2.new(1, -4, 0, 31),
        BackgroundColor3 = C.bg,
        BorderSizePixel = 0,
    }, page)
    round(row, 7)
    label(row, "  " .. title, UDim2.new(1, -10, 1, 0), UDim2.fromOffset(5, 0), C.orange, Enum.Font.GothamBold, 12)
end

-- Config state. All switches are real UI state; gameplay actions are not fabricated.
local settings = {}
local function addToggle(pageName, key, title, defaultValue, callback)
    local page = pages[pageName]
    local row = make("Frame", {
        Name = key,
        Size = UDim2.new(1, -4, 0, 42),
        BackgroundColor3 = C.bg,
        BorderSizePixel = 0,
    }, page)
    round(row, 8)
    label(row, title, UDim2.new(1, -95, 1, 0), UDim2.fromOffset(11, 0), C.white, Enum.Font.Gotham, 12)

    local track = make("Frame", {
        Size = UDim2.fromOffset(48, 25),
        Position = UDim2.new(1, -59, 0.5, -12),
        BackgroundColor3 = defaultValue and C.orange or C.off,
        BorderSizePixel = 0,
    }, row)
    round(track, 20)

    local knob = make("Frame", {
        Size = UDim2.fromOffset(19, 19),
        Position = defaultValue and UDim2.new(1, -22, 0.5, -9) or UDim2.fromOffset(3, 3),
        BackgroundColor3 = Color3.fromRGB(250, 250, 250),
        BorderSizePixel = 0,
    }, track)
    round(knob, 20)

    local click = make("TextButton", {
        Size = UDim2.fromScale(1, 1),
        BackgroundTransparency = 1,
        Text = "",
    }, row)

    settings[key] = defaultValue == true
    local function setValue(value)
        settings[key] = value
        tween(track, 0.16, {BackgroundColor3 = value and C.orange or C.off})
        tween(knob, 0.16, {
            Position = value and UDim2.new(1, -22, 0.5, -9) or UDim2.fromOffset(3, 3)
        })
        if callback then
            local ok, err = pcall(callback, value)
            if not ok then warn("[HALOWIN] " .. key .. ": " .. tostring(err)) end
        end
    end
    click.Activated:Connect(function() setValue(not settings[key]) end)
    return setValue
end

local function addInfo(pageName, title, description)
    local row = make("Frame", {
        Size = UDim2.new(1, -4, 0, 58),
        BackgroundColor3 = C.bg,
        BorderSizePixel = 0,
    }, pages[pageName])
    round(row, 8)
    label(row, title, UDim2.new(1, -18, 0, 25), UDim2.fromOffset(10, 5), C.orange, Enum.Font.GothamBold, 13)
    label(row, description, UDim2.new(1, -18, 0, 22), UDim2.fromOffset(10, 30), C.muted, Enum.Font.Gotham, 10)
end

section(pages.Home, "🎃  WELCOME TO HALOWIN")
addInfo("Home", "HALOWIN v1.0", "Giao diện Halloween • Blox Fruits")
addInfo("Home", "Trạng thái", "Menu đã khởi tạo. Chạm logo tròn để ẩn/hiện.")
addInfo("Home", "Lưu ý", "Các công tắc lưu trạng thái giao diện; không tự thực thi gameplay.")

section(pages.General, "GENERAL SETTINGS")
addToggle("General", "AutoLoad", "Auto Load", true)
addToggle("General", "AutoUseBuso", "Auto Use Buso", false)
addToggle("General", "AutoUseKen", "Auto Use Ken", false)
addToggle("General", "BringMob", "Bring Mob (cấu hình)", false)
addToggle("General", "AllowFastTeleport", "Allow Fast Teleport (cấu hình)", false)
addToggle("General", "BlackScreen", "Black Screen", false)

-- Buso/Ken diagnostic bridge.
-- This safely checks for explicitly marked test Tools in YOUR Roblox Studio
-- experience. It does not fire remotes, synthesize key presses, or activate tools.
local function halowinNormalizeName(value)
    if type(value) ~= "string" then return "" end
    return string.lower(value):gsub("[^%w]", "")
end

local function findMarkedAbilityTool(kind)
    local character = player.Character
    local backpack = player:FindFirstChildOfClass("Backpack")
    local candidates = {}
    if character then
        for _, child in ipairs(character:GetChildren()) do
            if child:IsA("Tool") then table.insert(candidates, child) end
        end
    end
    if backpack then
        for _, child in ipairs(backpack:GetChildren()) do
            if child:IsA("Tool") then table.insert(candidates, child) end
        end
    end

    for _, tool in ipairs(candidates) do
        local abilityType = halowinNormalizeName(tool:GetAttribute("HALOWIN_AbilityType"))
        if kind == "Buso" then
            if tool:GetAttribute("HALOWIN_IsBuso") == true
                or abilityType == "buso"
                or halowinNormalizeName(tool.Name) == "halowinbuso" then
                return tool
            end
        else
            if tool:GetAttribute("HALOWIN_IsKen") == true
                or abilityType == "ken"
                or halowinNormalizeName(tool.Name) == "halowinken" then
                return tool
            end
        end
    end
    return nil
end

local abilityDiagnostic = {
    elapsed = 0,
    lastBusoStatus = nil,
    lastKenStatus = nil,
}

-- Attach callbacks to the existing UI switches without creating duplicate toggles.
-- The heartbeat only reports state changes; it never performs gameplay actions.

RunService.Heartbeat:Connect(function(deltaTime)
    abilityDiagnostic.elapsed += deltaTime
    if abilityDiagnostic.elapsed < 1 then return end
    abilityDiagnostic.elapsed = 0

    local busoEnabled = settings.AutoUseBuso == true
    local kenEnabled = settings.AutoUseKen == true
    if busoEnabled then
        local tool = findMarkedAbilityTool("Buso")
        local status = tool and tool:GetFullName() or "missing"
        if status ~= abilityDiagnostic.lastBusoStatus then
            abilityDiagnostic.lastBusoStatus = status
            if tool then
                notify("BUSO TEST", "Đã nhận diện test Tool: " .. tool.Name, 3)
            else
                notify("BUSO TEST", "Bật kiểm tra nhưng chưa có test Tool được đánh dấu", 3)
            end
        end
    else
        abilityDiagnostic.lastBusoStatus = nil
    end

    if kenEnabled then
        local tool = findMarkedAbilityTool("Ken")
        local status = tool and tool:GetFullName() or "missing"
        if status ~= abilityDiagnostic.lastKenStatus then
            abilityDiagnostic.lastKenStatus = status
            if tool then
                notify("KEN TEST", "Đã nhận diện test Tool: " .. tool.Name, 3)
            else
                notify("KEN TEST", "Bật kiểm tra nhưng chưa có test Tool được đánh dấu", 3)
            end
        end
    else
        abilityDiagnostic.lastKenStatus = nil
    end
end)

section(pages.Farm, "FARM SETTINGS")
addToggle("Farm", "AutoFarmLevel", "Auto Farm Level (cấu hình)", false)
addToggle("Farm", "AutoFarmBoss", "Auto Farm Boss (cấu hình)", false)
addToggle("Farm", "AutoFarmChest", "Auto Farm Chest (cấu hình)", false)
addToggle("Farm", "AutoFarmMasteryFruit", "Auto Farm Fruit Mastery (cấu hình)", false)
addToggle("Farm", "AutoFarmMaterials", "Auto Farm Materials (cấu hình)", false)

section(pages.Boss, "BOSS SETTINGS")
addToggle("Boss", "AutoFarmCakePrince", "Auto Farm Cake Prince (cấu hình)", false)
addToggle("Boss", "AutoFarmDarkbeard", "Auto Farm Darkbeard (cấu hình)", false)
addToggle("Boss", "AutoRipIndra", "Auto Rip Indra (cấu hình)", false)
addToggle("Boss", "AutoEliteHunter", "Auto Elite Hunter (cấu hình)", false)

section(pages["Sea Event"], "SEA EVENT SETTINGS")
addToggle("Sea Event", "AutoFarmSeaEvent", "Auto Farm Sea Event (cấu hình)", false)
addToggle("Sea Event", "AutoFindLeviathan", "Auto Find Leviathan (cấu hình)", false)
addToggle("Sea Event", "AutoFindMirage", "Auto Find Mirage (cấu hình)", false)
addToggle("Sea Event", "ProtectBoat", "Protect Boat (cấu hình)", true)

section(pages.Fruit, "FRUIT SETTINGS")
addToggle("Fruit", "AutoFindFruit", "Auto Find Fruit (cấu hình)", false)
addToggle("Fruit", "AutoStoreFruit", "Auto Store Fruit (cấu hình)", false)
addToggle("Fruit", "AutoAwakeFruit", "Auto Awaken Fruit (cấu hình)", false)

section(pages.Inventory, "INVENTORY SETTINGS")
addToggle("Inventory", "AutoUpgradeSwordInventory", "Auto Upgrade Sword (cấu hình)", false)
addToggle("Inventory", "AutoUpgradeGunInventory", "Auto Upgrade Gun (cấu hình)", false)

section(pages.Teleport, "TELEPORT SETTINGS")
addInfo("Teleport", "Teleport", "Chỉ hiển thị cấu hình; không gọi remote hay dịch chuyển trái phép.")
addToggle("Teleport", "UseHomeSpawnTP", "Use Home Spawn TP (cấu hình)", false)

section(pages.Settings, "MENU SETTINGS")
local lagRestore = {}
addToggle("Settings", "FixLag", "Fix Lag / Low Graphics", false, function(enabled)
    if enabled then
        table.clear(lagRestore)
        for _, obj in ipairs(Lighting:GetDescendants()) do
            if obj:IsA("PostEffect") then
                lagRestore[obj] = {Enabled = obj.Enabled}
                obj.Enabled = false
            end
        end
        for _, obj in ipairs(workspace:GetDescendants()) do
            if obj:IsA("ParticleEmitter") or obj:IsA("Trail") or obj:IsA("Beam") then
                lagRestore[obj] = {Enabled = obj.Enabled}
                obj.Enabled = false
            elseif obj:IsA("BasePart") then
                lagRestore[obj] = {Material = obj.Material, CastShadow = obj.CastShadow}
                obj.CastShadow = false
            end
        end
        notify("FIX LAG", "Đã giảm hiệu ứng và bóng đổ phía client.")
    else
        for obj, oldValues in pairs(lagRestore) do
            if obj and obj.Parent then
                pcall(function()
                    for property, value in pairs(oldValues) do obj[property] = value end
                end)
            end
        end
        table.clear(lagRestore)
        notify("FIX LAG", "Đã khôi phục các hiệu ứng còn tồn tại.")
    end
end)

addInfo("Settings", "Language", "Tiếng Việt")
addInfo("Settings", "Theme", "Halloween cố định: đen • cam • đỏ (không Rainbow)")

-- Search filters visible setting rows on current page.
search:GetPropertyChangedSignal("Text"):Connect(function()
    local query = string.lower(search.Text)
    local page = pages[currentPage]
    for _, child in ipairs(page:GetChildren()) do
        if child:IsA("Frame") then
            local text = child.Name .. " "
            for _, descendant in ipairs(child:GetDescendants()) do
                if descendant:IsA("TextLabel") then text ..= " " .. descendant.Text end
            end
            child.Visible = query == "" or string.find(string.lower(text), query, 1, true) ~= nil
        end
    end
end)


-- Extended Maru-style option catalogue.
-- These entries store UI/config state only; they intentionally do not execute game automation.
local function addGroup(pageName, heading, entries)
    section(pages[pageName], heading)
    for _, entry in ipairs(entries) do
        local key, title = entry[1], entry[2]
        if settings[key] == nil then
            addToggle(pageName, key, title or key, false)
        end
    end
end

addGroup("General", "MOVEMENT & COMBAT OPTIONS", {
    {"AimbotGun","Aimbot Gun"}, {"AimbotSkill","Aimbot Skill"},
    {"AllowAttackPlayers","Allow Attack Players"}, {"AttackByDragonStorm","Attack By Dragonstorm"},
    {"AttackBySoulGuitar","Attack By Soul Guitar"}, {"AttackM1Fruits","Attack M1 Fruits"},
    {"DamageAura","Damage Aura"}, {"DodgeNoCD","Dodge No Cooldown"},
    {"DoubleAttack","Double Attack"}, {"Fly","Fly"}, {"FlyBoat","Fly Boat"},
    {"InfGeppo","Infinite Geppo"}, {"InfSoru","Infinite Soru"},
    {"InstantTP","Instant TP"}, {"MobAura","Mob Aura"}, {"SafeMode","Safe Mode"},
    {"WalkOnWater","Walk On Water"}, {"AutoTweenSpeed","Auto Tween Speed"},
    {"TweenUntilFindMonster","Tween Until Find Monster"}, {"MasteryFlyUp","Mastery Fly Up"},
    {"AutoTurnOnPvP","Auto Turn On PvP"}, {"AutoTurnOnRaceV3","Auto Turn On Race V3"},
    {"AutoTurnOnRaceV4","Auto Turn On Race V4"},
})

addGroup("Farm", "LEVEL, MASTERY & MATERIAL FARM", {
    {"AutoFarmKen","Auto Farm Ken"}, {"AutoFarmInventoryMastery","Auto Farm Inventory Mastery"},
    {"AutoFarmMasteryGun","Auto Farm Gun Mastery"}, {"AutoFarmUpgradeMaterials","Auto Farm Upgrade Materials"},
    {"AutoFarmBone","Auto Farm Bone"}, {"AutoFarmDungeon","Auto Farm Dungeon"},
    {"AutoFarmEctoplasm","Auto Farm Ectoplasm"}, {"AutoFarmFactory","Auto Farm Factory"},
    {"AutoFarmLawBoss","Auto Farm Law Boss"}, {"AutoFarmSoulReaper","Auto Farm Soul Reaper"},
    {"AutoFarmTyrant","Auto Farm Tyrant"}, {"AutoFarmBerry","Auto Farm Berry"},
    {"AutoFarmDarkbeard","Auto Farm Darkbeard"}, {"FarmEliteIndra","Farm Elite Indra"},
    {"FarmQuestBone","Farm Quest Bone"}, {"FarmQuestCake","Farm Quest Cake"},
    {"FarmLevelQuestFly","Farm Level Quest Fly"}, {"FindChestFarmDarkbeard","Find Chest / Darkbeard"},
    {"HopFarmBerry","Hop Farm Berry"}, {"HopFarmChest","Hop Farm Chest"},
    {"HopFarmDarkbeard","Hop Farm Darkbeard"}, {"HopFarmElite","Hop Farm Elite"},
    {"HopFarmEliteIndra","Hop Farm Elite Indra"}, {"HopFarmSoulReaper","Hop Farm Soul Reaper"},
    {"StopHopFarmElite","Stop Hop Farm Elite"}, {"RejoinFarmKen","Rejoin Farm Ken"},
    {"SpawnCakePrince","Spawn Cake Prince"}, {"SpawnSoulReaper","Spawn Soul Reaper"},
    {"AutoKillAura","Auto Kill Aura"}, {"AutoKillMonster","Auto Kill Monster"},
    {"AutoFarmLevel","Auto Farm Level"}, {"AutoFarmBoss","Auto Farm Boss"},
    {"AutoFarmChest","Auto Farm Chest"}, {"AutoFarmMaterials","Auto Farm Materials"},
    {"AutoFarmMasteryFruit","Auto Farm Fruit Mastery"},
})

addGroup("Boss", "BOSS & QUEST OPTIONS", {
    {"AutoAwakenedBosses","Auto Awakened Bosses"}, {"AwakenedBossHop","Awakened Boss Hop"},
    {"AutoBartiloQuest","Auto Bartilo Quest"}, {"AutoCitizenQuest","Auto Citizen Quest"},
    {"AutoDressrosaQuest","Auto Dressrosa Quest"}, {"AutoEliteHunter","Auto Elite Hunter"},
    {"AutoRipIndra","Auto Rip Indra"}, {"AutoSaber","Auto Saber"},
    {"AutoZouQuest","Auto Zou Quest"}, {"AutoSecretQuests","Auto Secret Quests"},
    {"AutoKenV2Quest","Auto Ken V2 Quest"}, {"AutoFarmCakePrince","Auto Farm Cake Prince"},
    {"AutoFarmDarkbeard","Auto Farm Darkbeard"}, {"AutoFarmLawBoss","Auto Farm Law Boss"},
    {"AutoFarmSoulReaper","Auto Farm Soul Reaper"}, {"AutoFarmTyrant","Auto Farm Tyrant"},
    {"AutoHalloweenBosses","Auto Halloween Bosses"}, {"AutoHalloweenSummon","Auto Halloween Summon"},
    {"HalloweenFightSpawns","Halloween Fight Spawns"}, {"AutoFarmBoss","Auto Farm Boss"},
})

addGroup("Sea Event", "SEA EVENTS & LEVIATHAN", {
    {"AutoFarmSeaEvent","Auto Farm Sea Event"}, {"AutoKillLeviathan","Auto Kill Leviathan"},
    {"AutoFindLeviathanGate","Auto Find Leviathan Gate"}, {"AutoFindKitsuneIsland","Find Kitsune Island"},
    {"AutoFindMirageIsland","Find Mirage Island"}, {"AutoFindPrehistoricEventIsland","Find Prehistoric Island"},
    {"AutoCollectAzureEmber","Collect Azure Ember"}, {"AutoDeliverLeviathanHeart","Deliver Leviathan Heart"},
    {"AutoOpenLeviathanGate","Open Leviathan Gate"}, {"AutoShootLeviathanHeart","Shoot Leviathan Heart"},
    {"AutoRepairBoat","Auto Repair Boat"}, {"AutoSeaWithFriend","Sea With Friend"},
    {"AutoCastleRaid","Auto Castle Raid"}, {"AutoRelicEvent","Auto Relic Event"},
    {"AutoIgniteHydraTorches","Ignite Hydra Torches"}, {"AutoKitsuneStatue","Kitsune Statue"},
    {"AutoFullyPrehistoric","Fully Prehistoric"}, {"AutoCollectBone","Collect Bone"},
    {"AutoCollectEgg","Collect Egg"}, {"AutoBuyBait","Auto Buy Bait"},
    {"ProtectBoatTerrorShark","Protect Boat From Terror Shark"}, {"EscapeRoughSea","Escape Rough Sea"},
    {"EscapeSeaBeast","Escape Sea Beast"}, {"EscapeTerrorShark","Escape Terror Shark"},
    {"EscapeDungeonSkills","Escape Dungeon Skills"}, {"EscapeTyrantSkills","Escape Tyrant Skills"},
    {"LeviProtectBoat","Protect Leviathan Boat"}, {"LeviFlyBoat","Leviathan Fly Boat"},
    {"SeaReturnAt15km","Sea Return At 15km"}, {"RemoveDarkSea","Remove Dark Sea"},
    {"AutoFindLeviathan","Auto Find Leviathan"}, {"AutoFindMirage","Auto Find Mirage"},
})

addGroup("Fruit", "DEVIL FRUIT OPTIONS", {
    {"AutoFindFruit","Auto Find Fruit"}, {"AutoFindFruitWebhook","Find Fruit Webhook"},
    {"AutoRandomFruit","Auto Random Fruit"}, {"AutoRandomFruitWebhook","Random Fruit Webhook"},
    {"AutoSnipeFruit","Auto Snipe Fruit"}, {"AutoStoreFruit","Auto Store Fruit"},
    {"AutoUnstoreFruit","Auto Unstore Fruit"}, {"AutoAwakeFruit","Auto Awaken Fruit"},
    {"AutoBuyLegendarySwrod","Auto Buy Legendary Sword"}, {"AutoBuyHakiColor","Auto Buy Haki Color"},
    {"FruitWebhookEnabled","Fruit Webhook"}, {"AutoUsePotions","Auto Use Potions"},
})

addGroup("Inventory", "INVENTORY, CRAFT & UPGRADES", {
    {"AutoCraftPotions","Auto Craft Potions"}, {"AutoCraftRings","Auto Craft Rings"},
    {"AutoCraftSharkAnchor","Craft Shark Anchor"}, {"AutoCraftVolcanicMagnet","Craft Volcanic Magnet"},
    {"AutoUpgradeGunInventory","Upgrade Gun Inventory"}, {"AutoUpgradeSwordInventory","Upgrade Sword Inventory"},
    {"AutoRandomRings","Auto Random Rings"}, {"AutoSellFish","Auto Sell Fish"},
    {"AutoBuyChip","Auto Buy Chip"}, {"AutoStoreFruit","Store Fruit"},
    {"AutoTradeAzureEmber","Trade Azure Ember"}, {"AutoTradeSpy","Auto Trade Spy"},
    {"AutoBuyLegendarySwrod","Buy Legendary Sword"}, {"AutoBuyBait","Buy Bait"},
})

addGroup("Teleport", "TRAVEL & ISLAND OPTIONS", {
    {"TeleportIsland","Teleport Island"}, {"TeleportKitsuneIsland","Teleport Kitsune Island"},
    {"TeleportMirage","Teleport Mirage"}, {"TeleportNpc","Teleport NPC"},
    {"AutoTeleportToDoor","Auto Teleport To Door"}, {"AutoTPDungeonHub","Auto TP Dungeon Hub"},
    {"InstantTeleportToHubAfterResult","Teleport To Hub After Result"},
    {"UseHomeSpawnTP","Use Home Spawn TP"}, {"AutoResetCharacter","Auto Reset Character"},
    {"ResetCharacterBoatBroke","Reset If Boat Broke"}, {"AutoReconnectDungeon","Reconnect Dungeon"},
    {"AutoJoinDungeon","Auto Join Dungeon"}, {"AutoStartRaid","Auto Start Raid"},
    {"AutoTouchPlate","Auto Touch Plate"}, {"AutoPullLever","Auto Pull Lever"},
    {"AutoChooseGear","Auto Choose Gear"}, {"AutoChooseGearDraco","Auto Choose Draco Gear"},
})

addGroup("Events", "HALLOWEEN & LIMITED EVENTS", {
    {"AutoHalloweenGacha","Halloween Gacha"}, {"AutoHalloweenPumpkins","Halloween Pumpkins"},
    {"AutoHalloweenTreat","Halloween Treat"}, {"AutoSpookyGachaWebhook","Spooky Gacha Webhook"},
    {"AutoRandomBone","Random Bone"}, {"AutoCompleteAnglerQuest","Complete Angler Quest"},
    {"AutoAcceptAnglerQuest","Accept Angler Quest"}, {"AutoAcceptBossQuest","Accept Boss Quest"},
    {"AutoFishing","Auto Fishing"}, {"AutoFishSlapMinigame","Fish Slap Minigame"},
    {"AutoBuyBait","Buy Fishing Bait"}, {"AutoSelectBuff","Auto Select Buff"},
    {"AutoRelicEvent","Auto Relic Event"}, {"AutoCastleRaid","Castle Raid"},
    {"AutoCollectEgg","Collect Event Eggs"}, {"AutoCollectBone","Collect Event Bones"},
})

addGroup("Race", "RACE & TRIAL OPTIONS", {
    {"AutoRaceV2","Auto Race V2"}, {"AutoRaceV3","Auto Race V3"},
    {"AutoCyborgRace","Auto Cyborg Race"}, {"AutoGhoulRace","Auto Ghoul Race"},
    {"AutoGhoulRaceHOP","Ghoul Race Hop"}, {"AutoFinishTrial","Finish Trial"},
    {"AutoFinishDracoTrial","Finish Draco Trial"}, {"AutoFinishTrain","Finish Train"},
    {"AutoTrainDracoQuest","Train Draco Quest"}, {"AutoTrainDracoV2V3","Train Draco V2/V3"},
    {"AutoDojoQuest","Auto Dojo Quest"}, {"AutoChooseGearDraco","Choose Draco Gear"},
    {"AutoGodhuman","Auto Godhuman"}, {"AutoSuperhuman","Auto Superhuman"},
    {"AutoDragonTalon","Auto Dragon Talon"}, {"AutoDeathStep","Auto Death Step"},
    {"AutoElectricClaw","Auto Electric Claw"}, {"AutoSharkmanKarate","Auto Sharkman Karate"},
    {"AutoMidnightBlade","Auto Midnight Blade"}, {"AutoRengoku","Auto Rengoku"},
    {"AutoTTK","Auto TTK"}, {"AutoTushita","Auto Tushita"}, {"AutoYama","Auto Yama"},
    {"AutoDarkBladeV2","Auto Dark Blade V2"},
})

addGroup("Craft", "CRAFTING & MATERIALS", {
    {"AutoCraftPotions","Craft Potions"}, {"AutoCraftRings","Craft Rings"},
    {"AutoCraftSharkAnchor","Craft Shark Anchor"}, {"AutoCraftVolcanicMagnet","Craft Volcanic Magnet"},
    {"AutoCollectAzureEmber","Collect Azure Ember"}, {"AutoFarmUpgradeMaterials","Farm Upgrade Materials"},
    {"AutoFarmMaterials","Farm Materials"}, {"AutoFarmEctoplasm","Farm Ectoplasm"},
    {"AutoFarmBone","Farm Bones"}, {"AutoFarmBerry","Farm Berries"},
})

addGroup("PvP", "PLAYER COMBAT CONFIGURATION", {
    {"PvPAutoKill","PvP Auto Kill"}, {"PvPAutoSkills","PvP Auto Skills"},
    {"PvPDodgeSkills","PvP Dodge Skills"}, {"PvPSafeMode","PvP Safe Mode"},
    {"PvPStickyTarget","PvP Sticky Target"}, {"PvPWallCheck","PvP Wall Check"},
    {"TPPlayer","TP Player"}, {"SpectatePlayer","Spectate Player"},
    {"AutoKillPlayerV4","Auto Kill Player V4"}, {"AllowAttackPlayers","Allow Attack Players"},
    {"AutoTurnOnPvP","Auto Turn On PvP"},
})

addGroup("Visual", "ESP & VISUAL OPTIONS", {
    {"ESP_Berry","ESP Berry"}, {"ESP_CursedSeed","ESP Cursed Seed"},
    {"ESP_DevilFruit","ESP Devil Fruit"}, {"ESP_Gear","ESP Gear"},
    {"ESP_Island","ESP Island"}, {"ESP_Players","ESP Players"},
    {"FullBright","Full Bright"}, {"RemoveFog","Remove Fog"},
    {"RemoveRock","Remove Rock"}, {"RemoveNotifyText","Remove Notify Text"},
    {"TransparentToggle","Transparent Toggle"}, {"BlackScreen","Black Screen"},
    {"FPSBoost","FPS Boost"}, {"WalkOnWater","Walk On Water"},
})

addGroup("Misc", "MISCELLANEOUS OPTIONS", {
    {"AutoLoad","Auto Load"}, {"AutoStats","Auto Stats"},
    {"AutoUseBuso","Auto Use Buso"}, {"AutoUseKen","Auto Use Ken"},
    {"AutoUseRodSkill","Auto Use Rod Skill"}, {"AutoResetCharacter","Auto Reset Character"},
    {"AutoTurnOnRaceV4","Auto Turn On Race V4"}, {"AutoSelectBuff","Auto Select Buff"},
    {"AutoBuyChip","Auto Buy Chip"}, {"AutoBuyHakiColor","Auto Buy Haki Color"},
    {"AutoRandomFruit","Auto Random Fruit"}, {"AutoRandomRings","Auto Random Rings"},
    {"AutoReconnectDungeon","Auto Reconnect Dungeon"}, {"AutoJoinDungeon","Auto Join Dungeon"},
    {"AutoStartRaid","Auto Start Raid"}, {"PartyDungeonEnabled","Party Dungeon Enabled"},
    {"PartyRaidEnabled","Party Raid Enabled"}, {"PartyLawRaid","Party Law Raid"},
    {"SeaIslandWebhook","Sea Island Webhook"}, {"SeaWebhookPingEveryone","Sea Webhook Ping Everyone"},
    {"AutoFindKitsuneIsland","Find Kitsune Island"}, {"AutoFindPrehistoricEventIsland","Find Prehistoric Island"},
})


addGroup("General", "ADDITIONAL GENERAL OPTIONS", {
    {"AutoLoad","Auto Load"}, {"AutoStats","Auto Stats"},
    {"AutoUsePotions","Auto Use Potions"}, {"AutoUseRodSkill","Auto Use Rod Skill"},
    {"AutoTurnOnPvP","Auto Turn On PvP"}, {"AutoTurnOnRaceV4","Auto Turn On Race V4"},
    {"BringMob","Bring Mob"}, {"DodgeNoCD","Dodge No Cooldown"},
    {"FullBright","Full Bright"}, {"FPSBoost","FPS Boost"},
    {"RemoveFog","Remove Fog"}, {"RemoveRock","Remove Rock"},
    {"RemoveNotifyText","Remove Notify Text"}, {"TransparentToggle","Transparent Toggle"},
    {"BlackScreen","Black Screen"}, {"AutoTweenSpeed","Auto Tween Speed"},
    {"AutoResetCharacter","Auto Reset Character"}, {"AutoReconnectDungeon","Auto Reconnect Dungeon"},
    {"AutoJoinDungeon","Auto Join Dungeon"}, {"AutoStartRaid","Auto Start Raid"},
})
addGroup("Events", "MORE QUEST & EVENT OPTIONS", {
    {"AutoAcceptBossQuest","Accept Boss Quest"}, {"AutoAwakenedBosses","Awakened Bosses"},
    {"AutoBuyChip","Buy Raid Chip"}, {"AutoChooseGear","Choose Gear"},
    {"AutoChooseGearDraco","Choose Draco Gear"}, {"AutoCompleteAnglerQuest","Complete Angler Quest"},
    {"AutoDojoQuest","Dojo Quest"}, {"AutoEliteHunter","Elite Hunter"},
    {"AutoFindPrehistoricEventIsland","Find Prehistoric Island"}, {"AutoFinishTrain","Finish Train"},
    {"AutoFinishTrial","Finish Trial"}, {"AutoPullLever","Pull Lever"},
    {"AutoTouchPlate","Touch Plate"}, {"AutoTradeSpy","Trade Spy"},
    {"AutoSelectBuff","Select Buff"}, {"AutoRandomBone","Random Bone"},
})
addGroup("Race", "RACE PROGRESSION OPTIONS", {
    {"AutoFinishDracoTrial","Finish Draco Trial"}, {"AutoTrainDracoQuest","Train Draco Quest"},
    {"AutoTrainDracoV2V3","Train Draco V2/V3"}, {"AutoRaceV2","Race V2"},
    {"AutoRaceV3","Race V3"}, {"AutoCyborgRace","Cyborg Race"},
    {"AutoGhoulRace","Ghoul Race"}, {"AutoGhoulRaceHOP","Ghoul Race Hop"},
    {"AutoChooseGearDraco","Choose Draco Gear"}, {"AutoFinishTrial","Finish Trial"},
})
addGroup("Sea Event", "MORE SEA OPTIONS", {
    {"AutoFindKitsuneIsland","Find Kitsune Island"}, {"AutoFindLeviathanGate","Find Leviathan Gate"},
    {"AutoFindMirageIsland","Find Mirage Island"}, {"AutoRepairBoat","Repair Boat"},
    {"AutoKillLeviathan","Kill Leviathan"}, {"AutoDeliverLeviathanHeart","Deliver Leviathan Heart"},
    {"AutoShootLeviathanHeart","Shoot Leviathan Heart"}, {"AutoOpenLeviathanGate","Open Leviathan Gate"},
    {"AutoCollectAzureEmber","Collect Azure Ember"}, {"AutoFullyPrehistoric","Fully Prehistoric"},
    {"AutoCastleRaid","Castle Raid"}, {"AutoSeaWithFriend","Sea With Friend"},
    {"AutoRepairBoat","Repair Boat"}, {"AutoTradeAzureEmber","Trade Azure Ember"},
})

-- Informational rows for non-boolean configuration fields from the supplied config.
section(pages.Settings, "CONFIGURATION FIELDS")
addInfo("Settings", "InterfaceTheme", "HALOWIN Halloween • đen / cam / đỏ")
addInfo("Settings", "MaruLanguage", "Tiếng Việt")
addInfo("Settings", "MenuKeybind", "LeftControl")
addInfo("Settings", "SelectStats", "Defense, Demon Fruit, Melee")
addInfo("Settings", "TweenSpeedV3", "174")
addInfo("Settings", "BoatLiftHeight", "320")
addInfo("Settings", "PvP settings", "Range, FOV, safe mode and skill preferences are configuration-only.")


--[[
    HALOWIN AUTOMATION INTEGRATION BOUNDARY
    These entries intentionally remain UI/configuration only.
    Live-game executor automation (auto-farming, boss/player targeting,
    movement, attacks, skill firing, and anti-stuck manipulation) is not
    implemented. For an experience you own, implement these mechanics in
    server-authorized game scripts and expose validated RemoteEvents.
    Never trust a client to decide damage, rewards, or PvP targets.
]]

-- Extra guidance panels: existing settings and UI are preserved.
addInfo("Farm", "Auto Farm controller", "Công tắc Farm chỉ lưu cấu hình; chưa tự di chuyển hoặc đánh trong game.")
addInfo("Farm", "Target selection", "Không quét/chọn người chơi hoặc NPC trong game công cộng.")
addInfo("Farm", "Anti-stuck", "Chưa tự dịch chuyển nhân vật; hãy triển khai kiểm tra kẹt ở game riêng.")

addInfo("Boss", "Auto Boss controller", "Boss toggles là cấu hình giao diện; không tự tìm boss, gây sát thương hoặc nhận thưởng.")
addInfo("Boss", "Combat actions", "Đánh thường và dùng skill cần logic phía server trong trải nghiệm do bạn quản lý.")

addInfo("PvP", "PvP controller", "Không tự khóa mục tiêu, bám đuổi hoặc tấn công người chơi khác.")
addInfo("PvP", "Skill settings", "Các phím skill chỉ là tùy chọn hiển thị; không tự gửi lệnh chiến đấu.")

addInfo("Misc", "Authorized game development", "Có thể nối các nút này với hệ thống NPC luyện tập trong Roblox experience của bạn.")
addInfo("Misc", "Logo HALOWIN", "Logo tròn đang dùng asset rbxassetid://105974078675706.")

-- Loading overlay
local loading = make("Frame", {
    Name = "Loading",
    Size = UDim2.fromOffset(310, 185),
    Position = UDim2.new(0.5, -155, 0.5, -92),
    BackgroundColor3 = C.bg,
    BorderSizePixel = 0,
}, gui)
round(loading, 16)
outline(loading, C.orange, 2)

local loadLogo = make("ImageLabel", {
    Size = UDim2.fromOffset(50, 50),
    Position = UDim2.new(0.5, -25, 0, 10),
    BackgroundColor3 = C.panel,
    Image = CONFIG.LogoAssetId,
    ScaleType = Enum.ScaleType.Crop,
}, loading)
round(loadLogo, 100)
outline(loadLogo, C.orange, 2)

label(loading, "HALOWIN", UDim2.new(1, 0, 0, 30), UDim2.fromOffset(0, 62), C.orange, Enum.Font.GothamBlack, 24, Enum.TextXAlignment.Center)
local loadStatus = label(loading, "Đang khởi tạo menu...", UDim2.new(1, 0, 0, 20), UDim2.fromOffset(0, 91), C.white, Enum.Font.Gotham, 11, Enum.TextXAlignment.Center)

local barBack = make("Frame", {
    Size = UDim2.new(1, -42, 0, 8),
    Position = UDim2.fromOffset(21, 119),
    BackgroundColor3 = C.panel2,
    BorderSizePixel = 0,
}, loading)
round(barBack, 8)
local bar = make("Frame", {
    Size = UDim2.new(0, 0, 1, 0),
    BackgroundColor3 = C.orange,
    BorderSizePixel = 0,
}, barBack)
round(bar, 8)

local loadTime = label(loading, "0%", UDim2.new(1, 0, 0, 20), UDim2.fromOffset(0, 132), C.muted, Enum.Font.Gotham, 10, Enum.TextXAlignment.Center)

showPage("Home")

local start = os.clock()
local duration = 2.8
while gui.Parent do
    local elapsed = math.min(os.clock() - start, duration)
    local progress = elapsed / duration
    bar.Size = UDim2.new(progress, 0, 1, 0)
    loadTime.Text = string.format("%d%%  •  %.2fs", math.floor(progress * 100), elapsed)
    if progress < 0.35 then
        loadStatus.Text = "Đang khởi tạo giao diện..."
    elseif progress < 0.7 then
        loadStatus.Text = "Đang tải cấu hình..."
    else
        loadStatus.Text = "Đang hoàn tất..."
    end
    if progress >= 1 then break end
    RunService.Heartbeat:Wait()
end

loading:Destroy()
main.Visible = true
floating.Visible = true
notify("HALOWIN", string.format("Tải menu thành công! (%.2fs)", os.clock() - start), 4)

print("[HALOWIN] Loaded successfully. Client UI only.")


-- =====================================================================
