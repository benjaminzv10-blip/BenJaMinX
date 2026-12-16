local Players = game:GetService("Players")
local CoreGui = game:GetService("CoreGui")
local StarterGui = game:GetService("StarterGui")

local GENV = (getgenv and getgenv()) or _G

local function notify(text)
    pcall(function()
        StarterGui:SetCore("SendNotification", {
            Title = "BenJaMinZ Hub",
            Text = text,
            Duration = 4
        })
    end)
end

local okLib, PUSL = pcall(function()
    local src = game:HttpGet("https://secure.pandauth.com/pv4/lib")
    return loadstring(src)()
end)

if not okLib or type(PUSL) ~= "table" then
    warn("[Panda] Failed to load PUSL library:", PUSL)
    notify("โหลดระบบ Key ไม่สำเร็จ (ตรวจสอบอินเทอร์เน็ตหรือ Executor)")
    return
end

PUSL.configure({ serviceId = "xbenjaminx" })

local GAMES = {
    [129481103505596] = "https://vault.pandauth.com/vss/cc1cf3c8d3d52c62", -- แมพเด็กใต้
    [116750055341696] = "https://vault.pandauth.com/vss/9967c3b621b283a1", -- แมพส่องพระ
    [97907976871020] = "https://vault.pandauth.com/vss/9967c3b621b283a1", -- แมพส่องพระสุสาน
    [86473586185495] = "https://vault.pandauth.com/kvs/1e507a8e94b9d940", -- แมพตัดต้นไม้
}

local KEY_FILE = "BenJaMinZhub_key.txt"
local DISCORD_URL = "https://discord.gg/YVNckX5FkJ"

local busy = false
local sg, box

local function getParentUI()
    if gethui then
        local ok, ui = pcall(gethui)
        if ok and ui then
            return ui
        end
    end
    local okCore, _ = pcall(function()
        return CoreGui.Name
    end)
    if okCore then
        return CoreGui
    end
    local lp = Players.LocalPlayer
    return lp and lp:FindFirstChildOfClass("PlayerGui")
end

local function runHub(key)
    local url = GAMES[game.PlaceId]
    if not url then
        local lp = Players.LocalPlayer
        if lp then
            lp:Kick("Game not supported by BenJaMinZ Hub.")
        end
        return
    end

    GENV.script_key = key
    GENV.KEY = key
    script_key = key
    _G.KEY = key

    local okRun, runErr = pcall(function()
        local scriptContent = game:HttpGet(url)
        local fn, loadErr = loadstring(scriptContent)
        if not fn then
            error(loadErr)
        end
        fn()
    end)

    if not okRun then
        warn("[BenJaMinZ] Failed to run hub:", runErr)
        notify("รันสคริปต์หลักไม่สำเร็จ (เช็ก Console F9)")
    end
end

local checkKey

local function createUI(prefill)
    local parent = getParentUI()
    if not parent then
        warn("[BenJaMinZ] No valid UI parent found")
        return
    end

    local oldUI = parent:FindFirstChild("BJM_KeyUI")
    if oldUI then
        oldUI:Destroy()
    end

    sg = Instance.new("ScreenGui")
    sg.Name = "BJM_KeyUI"
    sg.ResetOnSpawn = false
    sg.Parent = parent

    local f = Instance.new("Frame", sg)
    f.Size = UDim2.new(0, 280, 0, 135)
    f.Position = UDim2.new(0.5, -140, 0.5, -67)
    f.BackgroundColor3 = Color3.fromRGB(16, 12, 24)
    f.Active = true
    f.Draggable = true
    Instance.new("UICorner", f).CornerRadius = UDim.new(0, 8)

    local st = Instance.new("UIStroke", f)
    st.Color = Color3.fromRGB(150, 70, 255)
    st.Thickness = 1.5

    local title = Instance.new("TextLabel", f)
    title.Size = UDim2.new(1, -44, 0, 30)
    title.Position = UDim2.new(0, 12, 0, 2)
    title.BackgroundTransparency = 1
    title.Text = "BenJaMinZ Hub"
    title.TextColor3 = Color3.fromRGB(190, 130, 255)
    title.TextXAlignment = Enum.TextXAlignment.Left
    title.Font = Enum.Font.GothamBold
    title.TextSize = 15

    local closeBtn = Instance.new("TextButton", f)
    closeBtn.Size = UDim2.new(0, 24, 0, 24)
    closeBtn.Position = UDim2.new(1, -30, 0, 6)
    closeBtn.BackgroundColor3 = Color3.fromRGB(45, 18, 65)
    closeBtn.Text = ""
    closeBtn.AutoButtonColor = true
    Instance.new("UICorner", closeBtn).CornerRadius = UDim.new(0, 6)

    local cStroke = Instance.new("UIStroke", closeBtn)
    cStroke.Color = Color3.fromRGB(130, 60, 210)
    cStroke.Thickness = 1

    local bar1 = Instance.new("Frame", closeBtn)
    bar1.Size = UDim2.new(0, 12, 0, 2)
    bar1.Position = UDim2.new(0.5, -6, 0.5, -1)
    bar1.BackgroundColor3 = Color3.fromRGB(235, 175, 255)
    bar1.BorderSizePixel = 0
    bar1.Rotation = 45

    local bar2 = Instance.new("Frame", closeBtn)
    bar2.Size = UDim2.new(0, 12, 0, 2)
    bar2.Position = UDim2.new(0.5, -6, 0.5, -1)
    bar2.BackgroundColor3 = Color3.fromRGB(235, 175, 255)
    bar2.BorderSizePixel = 0
    bar2.Rotation = -45

    box = Instance.new("TextBox", f)
    box.Size = UDim2.new(0.9, 0, 0, 32)
    box.Position = UDim2.new(0.05, 0, 0.28, 0)
    box.BackgroundColor3 = Color3.fromRGB(28, 20, 42)
    box.TextColor3 = Color3.fromRGB(240, 230, 255)
    box.PlaceholderColor3 = Color3.fromRGB(140, 120, 170)
    box.PlaceholderText = "Paste Key..."
    box.Text = prefill or ""
    box.ClearTextOnFocus = false
    box.Font = Enum.Font.Gotham
    box.TextSize = 13
    Instance.new("UICorner", box).CornerRadius = UDim.new(0, 6)

    local getBtn = Instance.new("TextButton", f)
    getBtn.Size = UDim2.new(0.43, 0, 0, 34)
    getBtn.Position = UDim2.new(0.05, 0, 0.62, 0)
    getBtn.BackgroundColor3 = Color3.fromRGB(55, 30, 95)
    getBtn.TextColor3 = Color3.fromRGB(230, 215, 255)
    getBtn.Text = "Get Key"
    getBtn.Font = Enum.Font.GothamBold
    getBtn.TextSize = 13
    Instance.new("UICorner", getBtn).CornerRadius = UDim.new(0, 6)

    local chkBtn = Instance.new("TextButton", f)
    chkBtn.Size = UDim2.new(0.43, 0, 0, 34)
    chkBtn.Position = UDim2.new(0.52, 0, 0.62, 0)
    chkBtn.BackgroundColor3 = Color3.fromRGB(125, 50, 230)
    chkBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
    chkBtn.Text = "Check Key"
    chkBtn.Font = Enum.Font.GothamBold
    chkBtn.TextSize = 13
    Instance.new("UICorner", chkBtn).CornerRadius = UDim.new(0, 6)

    closeBtn.MouseButton1Click:Connect(function()
        if sg then
            sg:Destroy()
            sg = nil
        end
    end)

    getBtn.MouseButton1Click:Connect(function()
        if setclipboard then
            pcall(setclipboard, DISCORD_URL)
            notify("Copy Link Discord สำเร็จแล้ว")
        else
            notify("Executor ไม่รองรับการ Copy อัตโนมัติ")
        end
    end)

    chkBtn.MouseButton1Click:Connect(function()
        checkKey(box.Text, false)
    end)
end

checkKey = function(raw, fromSaved)
    if busy then return end
    local key = tostring(raw or ""):gsub("%s+", "")
    if key == "" then
        warn("[Panda] Empty key")
        notify("กรุณาใส่ Key ก่อน")
        if not sg then createUI("") end
        return
    end

    busy = true
    local ok, res = pcall(function()
        return PUSL.validate(key)
    end)
    busy = false

    if ok and type(res) == "table" and res.success then
        if writefile then
            pcall(writefile, KEY_FILE, key)
        end
        if sg then
            sg:Destroy()
            sg = nil
        end
        runHub(key)
    else
        local detail = ok and type(res) == "table" and (res.message or res.code or res.error) or tostring(res)
        warn("[Panda] Invalid key | Detail:", detail)
        notify("Key ไม่ถูกต้องหรือหมดอายุ")
        if fromSaved and writefile then
            pcall(writefile, KEY_FILE, "")
        end
        if not sg then
            createUI("")
        elseif box then
            box.Text = ""
        end
    end
end

local envKey = tostring(GENV.script_key or GENV.KEY or script_key or ""):gsub("%s+", "")
if envKey ~= "" then
    checkKey(envKey, false)
else
    local saved = ""
    if isfile and readfile then
        local okExists, exists = pcall(isfile, KEY_FILE)
        if okExists and exists then
            local okRead, content = pcall(readfile, KEY_FILE)
            if okRead then
                saved = tostring(content or ""):gsub("%s+", "")
            end
        end
    end

    if saved ~= "" then
        checkKey(saved, true)
    else
        createUI("")
    end
end
