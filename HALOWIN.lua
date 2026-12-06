--[[
    HALOWIN - Blox Fruits themed client UI
    Single-file Roblox LocalScript for an experience you own/manage.
    No executor APIs, exploit hooks, remote abuse, or gameplay automation.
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
    Size = UDim2.fromOffset(780, 500),
    Position = UDim2.new(0.5, -390, 0.5, -250),
    BackgroundColor3 = C.bg,
    BorderSizePixel = 0,
    Visible = false,
}, gui)
round(main, 15)
outline(main, C.orange, 2)

local top = make("Frame", {
    Size = UDim2.new(1, 0, 0, 76),
    BackgroundColor3 = C.panel,
    BorderSizePixel = 0,
}, main)
round(top, 14)

local logo = make("ImageLabel", {
    Size = UDim2.fromOffset(55, 55),
    Position = UDim2.fromOffset(12, 10),
    BackgroundColor3 = C.bg,
    Image = CONFIG.LogoAssetId,
    ScaleType = Enum.ScaleType.Crop,
    BorderSizePixel = 0,
}, top)
round(logo, 100)
outline(logo, C.orange, 2)

label(top, "HALOWIN", UDim2.fromOffset(250, 32), UDim2.fromOffset(78, 10), C.orange, Enum.Font.GothamBlack, 25)
label(top, "BLOX FRUITS  •  HALLOWEEN EDITION", UDim2.fromOffset(300, 20), UDim2.fromOffset(80, 43), C.muted, Enum.Font.Gotham, 10)

local minimize = make("TextButton", {
    Size = UDim2.fromOffset(34, 32),
    Position = UDim2.new(1, -82, 0, 21),
    BackgroundColor3 = C.panel2,
    Text = "—",
    TextColor3 = C.orange,
    Font = Enum.Font.GothamBold,
    TextSize = 17,
    BorderSizePixel = 0,
}, top)
round(minimize, 8)

local close = make("TextButton", {
    Size = UDim2.fromOffset(34, 32),
    Position = UDim2.new(1, -42, 0, 21),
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
    Size = UDim2.fromOffset(62, 62),
    Position = UDim2.new(0, 22, 0.48, 0),
    BackgroundColor3 = C.panel,
    Image = CONFIG.LogoAssetId,
    ScaleType = Enum.ScaleType.Crop,
    BorderSizePixel = 0,
}, gui)
round(floating, 100)
outline(floating, C.orange, 2)
make("UIAspectRatioConstraint", {AspectRatio = 1}, floating)

local function toggleMenu()
    main.Visible = not main.Visible
end
floating.Activated:Connect(toggleMenu)
minimize.Activated:Connect(function()
    main.Visible = false
    floating.Visible = true
end)
close.Activated:Connect(function()
    main.Visible = false
    floating.Visible = true
    notify("HALOWIN", "Menu đã ẩn. Chạm logo tròn để mở lại.")
end)

-- Sidebar and content
local sidebar = make("Frame", {
    Size = UDim2.new(0, 178, 1, -91),
    Position = UDim2.fromOffset(10, 82),
    BackgroundColor3 = C.panel,
    BorderSizePixel = 0,
}, main)
round(sidebar, 11)

local content = make("Frame", {
    Size = UDim2.new(1, -200, 1, -91),
    Position = UDim2.fromOffset(190, 82),
    BackgroundColor3 = C.panel,
    BorderSizePixel = 0,
}, main)
round(content, 11)

local pageHeading = label(content, "HOME", UDim2.new(1, -24, 0, 38), UDim2.fromOffset(13, 7), C.orange, Enum.Font.GothamBlack, 19)
local search = make("TextBox", {
    Size = UDim2.fromOffset(190, 30),
    Position = UDim2.new(1, -204, 0, 10),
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
    Padding = UDim.new(0, 7),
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
}

for _, item in ipairs(navNames) do
    local name, icon = item[1], item[2]
    local button = make("TextButton", {
        Size = UDim2.new(1, 0, 0, 37),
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
addInfo("Home", "Lưu ý", "Các switch là trạng thái cấu hình; chúng không tự chạy hành động gameplay.")

section(pages.General, "GENERAL SETTINGS")
addToggle("General", "AutoLoad", "Auto Load", true)
addToggle("General", "AutoUseBuso", "Auto Use Buso (cấu hình)", true)
addToggle("General", "AutoUseKen", "Auto Use Ken (cấu hình)", true)
addToggle("General", "BringMob", "Bring Mob (cấu hình)", false)
addToggle("General", "AllowFastTeleport", "Allow Fast Teleport (cấu hình)", false)
addToggle("General", "BlackScreen", "Black Screen", false)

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
addToggle("Settings", "FixLag", "Fix Lag / Low Graphics", false, function(enabled)
    -- Client-side visual optimization only; restore original values when disabled.
    local cache = gui:FindFirstChild("_LagCache")
    if not cache then
        cache = Instance.new("Folder")
        cache.Name = "_LagCache"
        cache.Parent = gui
    end

    if enabled then
        for _, obj in ipairs(Lighting:GetChildren()) do
            if obj:IsA("PostEffect") then
                local marker = Instance.new("BoolValue")
                marker.Name = "Lighting_" .. obj.Name
                marker.Value = obj.Enabled
                marker.Parent = cache
                obj.Enabled = false
            end
        end
        for _, obj in ipairs(workspace:GetDescendants()) do
            if obj:IsA("BasePart") then
                local folder = Instance.new("Folder")
                folder.Name = "Part_" .. tostring(obj:GetDebugId())
                folder.Parent = cache
                local material = Instance.new("StringValue")
                material.Name = "Material"
                material.Value = obj.Material.Name
                material.Parent = folder
                local shadow = Instance.new("BoolValue")
                shadow.Name = "CastShadow"
                shadow.Value = obj.CastShadow
                shadow.Parent = folder
                obj.Material = Enum.Material.Plastic
                obj.CastShadow = false
            elseif obj:IsA("ParticleEmitter") or obj:IsA("Trail") or obj:IsA("Beam") then
                local marker = Instance.new("BoolValue")
                marker.Name = "Effect_" .. tostring(obj:GetDebugId())
                marker.Value = obj.Enabled
                marker.Parent = cache
                obj.Enabled = false
            end
        end
        notify("FIX LAG", "Đã giảm một số hiệu ứng hình ảnh.")
    else
        -- Restores objects still present. Newly streamed objects are untouched.
        for _, obj in ipairs(Lighting:GetChildren()) do
            if obj:IsA("PostEffect") then
                local marker = cache:FindFirstChild("Lighting_" .. obj.Name)
                if marker then obj.Enabled = marker.Value end
            end
        end
        -- Part/effect restoration is intentionally conservative because objects
        -- may have been removed or changed by the experience while the menu ran.
        notify("FIX LAG", "Đã tắt chế độ giảm hiệu ứng. Một số thay đổi có thể cần respawn để khôi phục.")
        cache:ClearAllChildren()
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
            local text = ""
            for _, descendant in ipairs(child:GetDescendants()) do
                if descendant:IsA("TextLabel") then text ..= " " .. descendant.Text end
            end
            child.Visible = query == "" or string.find(string.lower(text), query, 1, true) ~= nil
        end
    end
end)

-- Loading overlay
local loading = make("Frame", {
    Name = "Loading",
    Size = UDim2.fromOffset(350, 205),
    Position = UDim2.new(0.5, -175, 0.5, -102),
    BackgroundColor3 = C.bg,
    BorderSizePixel = 0,
}, gui)
round(loading, 16)
outline(loading, C.orange, 2)

local loadLogo = make("ImageLabel", {
    Size = UDim2.fromOffset(62, 62),
    Position = UDim2.new(0.5, -31, 0, 14),
    BackgroundColor3 = C.panel,
    Image = CONFIG.LogoAssetId,
    ScaleType = Enum.ScaleType.Crop,
}, loading)
round(loadLogo, 100)
outline(loadLogo, C.orange, 2)

label(loading, "HALOWIN", UDim2.new(1, 0, 0, 30), UDim2.fromOffset(0, 80), C.orange, Enum.Font.GothamBlack, 24, Enum.TextXAlignment.Center)
local loadStatus = label(loading, "Đang khởi tạo menu...", UDim2.new(1, 0, 0, 20), UDim2.fromOffset(0, 112), C.white, Enum.Font.Gotham, 11, Enum.TextXAlignment.Center)

local barBack = make("Frame", {
    Size = UDim2.new(1, -42, 0, 9),
    Position = UDim2.fromOffset(21, 145),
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

local loadTime = label(loading, "0%", UDim2.new(1, 0, 0, 20), UDim2.fromOffset(0, 158), C.muted, Enum.Font.Gotham, 10, Enum.TextXAlignment.Center)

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
floating.Visible = false
notify("HALOWIN", string.format("Tải menu thành công! (%.2fs)", os.clock() - start), 4)

print("[HALOWIN] Loaded successfully. Client UI only.")
