--[[
    SVCLUTCHER HUB :: RIVALS  —  "matrix skid edition"
    aimbot / silent aim / ragebot / triggerbot / esp / fly / noclip / hitbox
]]

if getgenv().SVC_LOADED then pcall(function() getgenv().SVC_KILL() end) end
getgenv().SVC_LOADED = true

local Players      = game:GetService("Players")
local RunService   = game:GetService("RunService")
local UIS          = game:GetService("UserInputService")
local TweenService = game:GetService("TweenService")
local Lighting     = game:GetService("Lighting")
local TeleportService = game:GetService("TeleportService")
local StarterGui   = game:GetService("StarterGui")
local VIM          = game:GetService("VirtualInputManager")

local LP     = Players.LocalPlayer
local Camera = workspace.CurrentCamera

local function notify(text, dur)
    pcall(function()
        StarterGui:SetCore("SendNotification", {Title = "SVCLUTCHER HUB", Text = text, Duration = dur or 6})
    end)
end

local function guiParent()
    local ok, h = pcall(function() return gethui and gethui() end)
    if ok and h then return h end
    return LP:WaitForChild("PlayerGui")
end

--// ---------------- framework ----------------
local WindUI
for _, url in ipairs({
    "https://github.com/Footagesus/WindUI/releases/latest/download/main.lua",
    "https://raw.githubusercontent.com/Footagesus/WindUI/main/dist/main.lua",
}) do
    local ok, res = pcall(function() return loadstring(game:HttpGet(url))() end)
    if ok and type(res) == "table" then WindUI = res break end
end
if not WindUI then notify("WindUI didn't load. Internet or executor.", 10) return end

pcall(function()
    WindUI:AddTheme({
        Name = "MatrixSkid", Accent = "#00FF41", Text = "#C9FFC9", SubText = "#6BCB77",
        Placeholder = "#2E7D32", Background = "#040804", SecondaryBackground = "#071207",
        Stroke = "#0F3D0F", Dark = true,
    })
end)

local function mkWindow(theme)
    return WindUI:CreateWindow({
        Title = "SVCLUTCHER HUB", Author = "RIVALS | matrix skid edition",
        Icon = "terminal", Folder = "SVCLUTCHER", Size = UDim2.fromOffset(640, 500),
        Transparent = true, Theme = theme, SideBarWidth = 195, HasOutline = false, Resizable = true,
    })
end
local Window
if not pcall(function() Window = mkWindow("MatrixSkid") end) then Window = mkWindow("Dark") end

pcall(function()
    Window:EditOpenButton({
        Title = "SVCLUTCHER", Icon = "terminal",
        CornerRadius = UDim2.fromOffset(12, 12),
        Color = ColorSequence.new(Color3.fromRGB(0, 255, 65), Color3.fromRGB(0, 90, 20)),
    })
end)

--// ---------------- matrix rain ----------------
local GLYPHS = "アイウエオカキクケコサシスセソタチツテトナニヌネノ0123456789"
local Rain = {on = false}
local function rndStr(n)
    local t = {}
    for i = 1, n do local p = math.random(#GLYPHS) t[i] = GLYPHS:sub(p, p) end
    return table.concat(t)
end
function Rain:Start()
    if self.on then return end
    self.on = true
    local g = Instance.new("ScreenGui")
    g.Name = "SVC_Rain"; g.IgnoreGuiInset = true; g.DisplayOrder = 1
    g.ResetOnSpawn = false; g.Parent = guiParent(); self.gui = g
    self.thread = task.spawn(function()
        while self.on and self.gui do
            local l = Instance.new("TextLabel")
            l.BackgroundTransparency = 1; l.Font = Enum.Font.Code
            l.TextSize = math.random(13, 16); l.TextColor3 = Color3.fromRGB(0, 255, 65)
            l.TextTransparency = math.random(25, 65) / 100
            l.TextXAlignment = Enum.TextXAlignment.Center
            l.Text = rndStr(math.random(16, 34)); l.Size = UDim2.fromOffset(16, 340)
            l.Position = UDim2.new(math.random(0, 100) / 100, 0, -0.45, 0)
            l.Parent = self.gui
            TweenService:Create(l, TweenInfo.new(math.random(45, 95) / 10, Enum.EasingStyle.Linear), {
                Position = UDim2.new(l.Position.X.Scale, 0, 1.25, 0),
            }):Play()
            task.delay(math.random(45, 95) / 10, function() l:Destroy() end)
            task.wait(math.random(2, 7) / 100)
        end
    end)
end
function Rain:Stop()
    self.on = false
    if self.thread then task.cancel(self.thread) self.thread = nil end
    if self.gui then self.gui:Destroy() self.gui = nil end
end

--// ---------------- shared ----------------
local Aim   = {on = false, key = "E", fov = 160, smooth = 25, part = "Head", team = false, always = false, hold = false}
local Silent= {on = false, fov = 250, chance = 100, team = false, part = "Head", filter = "Fire,Shoot,FireWeapon,Attack,Swing,Melee", strict = true}
local Rage  = {on = false, fov = 400, autoFire = false}
local Trig  = {on = false, radius = 14, delay = 60}
local ESP   = {on = false, box = false, name = false, dist = false, health = false, chams = false, tracer = false}
local Fly   = {on = false, speed = 60, bv = nil}
local Move  = {speed = 16, jump = 50, infJump = false, noclip = false}
local HB    = {on = false, mult = 1.8}

local function getChar(plr)
    local c = plr.Character
    if not c then return end
    local h = c:FindFirstChildOfClass("Humanoid")
    if h and h.Health > 0 then return c, h end
end

local function aimPart(char, which)
    if which == "Head" then return char:FindFirstChild("Head") end
    if which == "Torso" then
        return char:FindFirstChild("UpperTorso") or char:FindFirstChild("Torso") or char:FindFirstChild("HumanoidRootPart")
    end
    return char:FindFirstChild("HumanoidRootPart")
end

local function isEnemy(plr, teamCheck)
    if plr == LP then return false end
    if teamCheck and plr.Team and LP.Team and plr.Team == LP.Team then return false end
    return true
end

local function pickTarget(fov, which, teamCheck)
    local cam = workspace.CurrentCamera
    local center = Vector2.new(cam.ViewportSize.X / 2, cam.ViewportSize.Y / 2)
    local best, bestD = nil, math.huge
    for _, plr in ipairs(Players:GetPlayers()) do
        local char = getChar(plr)
        if char and isEnemy(plr, teamCheck) then
            local part = aimPart(char, which)
            if part then
                local sp, vis = cam:WorldToViewportPoint(part.Position)
                if vis then
                    local d = (Vector2.new(sp.X, sp.Y) - center).Magnitude
                    if d <= fov and d < bestD then best, bestD = plr, d end
                end
            end
        end
    end
    return best
end

local function click()
    local x, y = workspace.CurrentCamera.ViewportSize.X / 2, workspace.CurrentCamera.ViewportSize.Y / 2
    pcall(function()
        VIM:SendMouseButtonEvent(x, y, 0, true, game, 1)
        task.wait(0.02)
        VIM:SendMouseButtonEvent(x, y, 0, false, game, 1)
    end)
end

--// ---------------- silent aim (namecall hook) ----------------
local hookOK = false
local function installSilent()
    local ok = pcall(function()
        local mt = getrawmetatable(game)
        local old = mt.__namecall
        setreadonly(mt, false)
        mt.__namecall = newcclosure(function(self, ...)
            local method = getnamecallmethod()
            if method == "FireServer" and Silent.on and not Silent.busy then
                local okRun, err = pcall(function()
                    local name = tostring(self.Name)
                    local pass = true
                    if Silent.strict then
                        pass = false
                        for token in string.gmatch(Silent.filter, "[^,%s]+") do
                            if name:lower():find(token:lower(), 1, true) then pass = true break end
                        end
                    end
                    if not pass then return end
                    if math.random(100) > Silent.chance then return end

                    local target = pickTarget(Silent.fov, Silent.part, Silent.team)
                    if not target then return end
                    local char = getChar(target)
                    local part = char and aimPart(char, Silent.part)
                    if not part then return end

                    local origin = workspace.CurrentCamera.CFrame.Position
                    local dest = part.Position
                    local args = table.pack(...)
                    for i = 1, args.n do
                        local v = args[i]
                        local tv = typeof(v)
                        if tv == "CFrame" then
                            args[i] = CFrame.new(v.Position, dest)
                        elseif tv == "Vector3" then
                            local dir = dest - origin
                            if dir.Magnitude > 0.1 then
                                if v.Magnitude <= 2 then
                                    args[i] = dir.Unit
                                elseif v.Magnitude < 4000 then
                                    args[i] = v + (dir.Unit * 0.001)
                                end
                            end
                        end
                    end
                    Silent.busy = true
                    local ret = old(self, table.unpack(args, 1, args.n))
                    Silent.busy = false
                    return ret
                end)
                if okRun then return end
            end
            return old(self, ...)
        end)
        setreadonly(mt, true)
    end)
    hookOK = ok
end

--// ---------------- ESP ----------------
local espGui, espTracked = nil, {}
local function espGuiMake()
    if espGui then return end
    espGui = Instance.new("ScreenGui")
    espGui.Name = "SVC_ESP"; espGui.IgnoreGuiInset = true
    espGui.DisplayOrder = 5; espGui.ResetOnSpawn = false
    espGui.Parent = guiParent()
end

local function espClean(plr)
    local t = espTracked[plr]
    if not t then return end
    for _, o in pairs(t) do pcall(function() o:Destroy() end) end
    espTracked[plr] = nil
end
local function espCleanAll()
    for p in pairs(espTracked) do espClean(p) end
end

local function espBuild(plr)
    local char = plr.Character
    if not char then return end
    espGuiMake()
    local e = {}
    if ESP.chams then
        local hl = Instance.new("Highlight")
        hl.FillColor = Color3.fromRGB(0, 255, 65)
        hl.FillTransparency = 0.6
        hl.OutlineColor = Color3.fromRGB(150, 255, 170)
        hl.DepthMode = Enum.HighlightDepthMode.AlwaysOnTop
        hl.Adornee = char
        hl.Parent = char
        e.hl = hl
    end
    if ESP.box then
        local b = Instance.new("Frame")
        b.BackgroundTransparency = 1; b.BorderSizePixel = 0; b.Parent = espGui
        local s = Instance.new("UIStroke")
        s.Color = Color3.fromRGB(0, 255, 65); s.Thickness = 1; s.Transparency = 0.1; s.Parent = b
        e.box = b
    end
    if ESP.tracer then
        local tr = Instance.new("Frame")
        tr.AnchorPoint = Vector2.new(0, 0.5)
        tr.BackgroundColor3 = Color3.fromRGB(0, 255, 65)
        tr.BackgroundTransparency = 0.35
        tr.BorderSizePixel = 0
        tr.Parent = espGui
        e.tracer = tr
    end
    if ESP.health then
        local bg = Instance.new("Frame")
        bg.BackgroundColor3 = Color3.new(0, 0, 0); bg.BackgroundTransparency = 0.5
        bg.BorderSizePixel = 0; bg.Parent = espGui
        local f = Instance.new("Frame")
        f.BackgroundColor3 = Color3.fromRGB(0, 255, 65); f.BorderSizePixel = 0
        f.AnchorPoint = Vector2.new(0, 1); f.Parent = bg
        e.hpBg, e.hpFill = bg, f
    end
    if ESP.name then
        local l = Instance.new("TextLabel")
        l.BackgroundTransparency = 1; l.Font = Enum.Font.Code; l.TextSize = 13
        l.TextColor3 = Color3.fromRGB(180, 255, 190)
        l.TextXAlignment = Enum.TextXAlignment.Center
        l.Parent = espGui
        e.lbl = l
    end
    espTracked[plr] = e
end

local function espStep()
    local cam = workspace.CurrentCamera
    for _, plr in ipairs(Players:GetPlayers()) do
        if plr == LP then continue end
        local char = plr.Character
        local hum = char and char:FindFirstChildOfClass("Humanoid")
        local hrp = char and char:FindFirstChild("HumanoidRootPart")
        local head = char and char:FindFirstChild("Head")
        if not (hum and hrp and head) or hum.Health <= 0 then
            if espTracked[plr] then espClean(plr) end
            continue
        end
        if not espTracked[plr] then espBuild(plr) end
        local t = espTracked[plr]
        if not t then continue end

        local top, tv = cam:WorldToViewportPoint(head.Position + Vector3.new(0, 0.7, 0))
        local bot, bv = cam:WorldToViewportPoint(hrp.Position - Vector3.new(0, 2.7, 0))
        if not (tv or bv) then
            for _, o in pairs(t) do if o:IsA("GuiObject") then o.Visible = false end end
            continue
        end

        local h = math.max(bot.Y - top.Y, 14)
        local w = h * 0.5
        local x = top.X - w / 2

        if t.box then
            t.box.Visible = true
            t.box.Position = UDim2.fromOffset(x, top.Y)
            t.box.Size = UDim2.fromOffset(w, h)
        end
        if t.hpBg then
            t.hpBg.Visible = true
            t.hpBg.Position = UDim2.fromOffset(x - 5, top.Y)
            t.hpBg.Size = UDim2.fromOffset(3, h)
            t.hpFill.Size = UDim2.new(1, 0, math.clamp(hum.Health / hum.MaxHealth, 0, 1), 0)
        end
        if t.tracer then
            local origin = Vector2.new(cam.ViewportSize.X / 2, cam.ViewportSize.Y)
            local delta = Vector2.new(top.X, top.Y) - origin
            t.tracer.Visible = true
            t.tracer.Position = UDim2.fromOffset(origin.X, origin.Y)
            t.tracer.Size = UDim2.fromOffset(math.max(delta.Magnitude, 1), 1)
            t.tracer.Rotation = math.deg(math.atan2(delta.Y, delta.X))
        end
        if t.lbl then
            t.lbl.Visible = true
            local d = LP.Character and (LP.Character:GetPivot().Position - hrp.Position).Magnitude or 0
            t.lbl.Text = ESP.dist and ("%s [%dm]"):format(plr.Name, math.floor(d)) or plr.Name
            t.lbl.Position = UDim2.fromOffset(x - 45, top.Y - 16)
            t.lbl.Size = UDim2.fromOffset(w + 90, 14)
        end
    end
end

--// ---------------- hitbox ----------------
local hbStore = {}
local function hbApply(plr)
    local char = plr.Character
    if not char or plr == LP then return end
    local s = hbStore[plr] or {}
    hbStore[plr] = s
    for _, n in ipairs({"Head", "HumanoidRootPart", "UpperTorso", "Torso"}) do
        local p = char:FindFirstChild(n)
        if p and p:IsA("BasePart") and not s[p] then
            s[p] = p.Size
            p.Size = p.Size * HB.mult
        end
    end
end
local function hbRestore()
    for _, s in pairs(hbStore) do
        for part, size in pairs(s) do pcall(function() part.Size = size end) end
    end
    hbStore = {}
end

--// ---------------- character plumbing ----------------
local function applyChar()
    local char = LP.Character or LP.CharacterAdded:Wait()
    local hum = char:WaitForChild("Humanoid")
    hum.WalkSpeed = Move.speed
    hum.UseJumpPower = true
    hum.JumpPower = Move.jump
end

--// ---------------- fly ----------------
local function flyOn()
    local char = LP.Character
    local hrp = char and char:FindFirstChild("HumanoidRootPart")
    local hum = char and char:FindFirstChildOfClass("Humanoid")
    if not (hrp and hum) then return end
    hum.PlatformStand = true
    local bv = Instance.new("BodyVelocity")
    bv.MaxForce = Vector3.new(9e9, 9e9, 9e9)
    bv.Velocity = Vector3.zero
    bv.Parent = hrp
    Fly.bv = bv
end
local function flyOff()
    if Fly.bv then Fly.bv:Destroy() Fly.bv = nil end
    local hum = LP.Character and LP.Character:FindFirstChildOfClass("Humanoid")
    if hum then hum.PlatformStand = false end
end

--// ---------------- loops ----------------
local fovGui, fovCircle
local function fovMake()
    if fovGui then return end
    fovGui = Instance.new("ScreenGui")
    fovGui.Name = "SVC_FOV"; fovGui.IgnoreGuiInset = true
    fovGui.DisplayOrder = 4; fovGui.ResetOnSpawn = false
    fovGui.Parent = guiParent()
    fovCircle = Instance.new("Frame")
    fovCircle.AnchorPoint = Vector2.new(0.5, 0.5)
    fovCircle.Position = UDim2.fromScale(0.5, 0.5)
    fovCircle.BackgroundTransparency = 1
    fovCircle.Parent = fovGui
    local s = Instance.new("UIStroke")
    s.Color = Color3.fromRGB(0, 255, 65); s.Thickness = 1; s.Transparency = 0.35; s.Parent = fovCircle
    local c = Instance.new("UICorner")
    c.CornerRadius = UDim.new(1, 0); c.Parent = fovCircle
end
local function fovRefresh()
    if not fovCircle then return end
    local f = Rage.on and Rage.fov or Aim.fov
    fovCircle.Size = UDim2.fromOffset(f * 2, f * 2)
    fovCircle.Visible = Aim.on or Rage.on
end

local lastTrig = 0
local lastFire = 0

RunService.RenderStepped:Connect(function()
    local cam = workspace.CurrentCamera
    local ok, err = pcall(function()
        -- aimbot / ragebot camera
        if (Aim.on or Rage.on) and (Aim.always or Rage.on or Aim.hold) then
            local fov = Rage.on and Rage.fov or Aim.fov
            local target = pickTarget(fov, Aim.part, Aim.team)
            if target then
                local char = getChar(target)
                local part = char and aimPart(char, Aim.part)
                if part then
                    local goal = CFrame.new(cam.CFrame.Position, part.Position)
                    local alpha = 1 - math.clamp((Rage.on and 0 or Aim.smooth) / 100, 0, 0.98)
                    cam.CFrame = cam.CFrame:Lerp(goal, alpha)
                end
            end
        end

        -- triggerbot / rage autofire
        if (Trig.on or (Rage.on and Rage.autoFire)) and tick() - lastTrig > Trig.delay / 1000 then
            local fov = Trig.on and Trig.radius or (Rage.on and Rage.fov or 0)
            local target = pickTarget(fov, Aim.part, Aim.team)
            if target then
                lastTrig = tick()
                click()
            end
        end

        -- fly
        if Fly.on and Fly.bv and Fly.bv.Parent then
            local dir = Vector3.zero
            if UIS:IsKeyDown(Enum.KeyCode.W) then dir += cam.CFrame.LookVector end
            if UIS:IsKeyDown(Enum.KeyCode.S) then dir -= cam.CFrame.LookVector end
            if UIS:IsKeyDown(Enum.KeyCode.A) then dir -= cam.CFrame.RightVector end
            if UIS:IsKeyDown(Enum.KeyCode.D) then dir += cam.CFrame.RightVector end
            if UIS:IsKeyDown(Enum.KeyCode.Space) then dir += Vector3.yAxis end
            if UIS:IsKeyDown(Enum.KeyCode.LeftControl) then dir -= Vector3.yAxis end
            if dir.Magnitude > 0 then dir = dir.Unit end
            Fly.bv.Velocity = dir * Fly.speed
        end

        if ESP.on then espStep() end
    end)
end)

-- noclip loop
task.spawn(function()
    while getgenv().SVC_LOADED do
        if Move.noclip and LP.Character then
            for _, p in ipairs(LP.Character:GetDescendants()) do
                if p:IsA("BasePart") then p.CanCollide = false end
            end
        end
        task.wait(0.15)
    end
end)

UIS.InputBegan:Connect(function(input, gp)
    if gp then return end
    if Aim.key and input.KeyCode == Enum.KeyCode[Aim.key] then Aim.hold = true end
end)
UIS.InputEnded:Connect(function(input)
    if Aim.key and input.KeyCode == Enum.KeyCode[Aim.key] then Aim.hold = false end
end)
UIS.JumpRequest:Connect(function()
    if Move.infJump and LP.Character then
        local hum = LP.Character:FindFirstChildOfClass("Humanoid")
        if hum then hum:ChangeState(Enum.HumanoidStateType.Jumping) end
    end
end)
UIS.InputBegan:Connect(function(input, gp)
    if gp then return end
    if Move.infJump and input.KeyCode == Enum.KeyCode.Space and LP.Character then
        local hum = LP.Character:FindFirstChildOfClass("Humanoid")
        if hum then hum:ChangeState(Enum.HumanoidStateType.Jumping) end
    end
end)

LP.CharacterAdded:Connect(function()
    task.wait(1)
    if getgenv().SVC_LOADED then applyChar() end
    if Fly.on then task.wait(0.2) flyOn() end
    if HB.on then for _, p in ipairs(Players:GetPlayers()) do hbApply(p) end end
end)
Players.PlayerAdded:Connect(function(p)
    if HB.on then
        p.CharacterAdded:Connect(function() task.wait(1) if HB.on then hbApply(p) end end)
    end
end)

--// ================= UI =================
local TabHome = Window:Tab({Title = "Lobby (Read This)", Icon = "house"})
local TabAim  = Window:Tab({Title = "Aimbot (Union Job)", Icon = "crosshair"})
local TabSil  = Window:Tab({Title = "Silent Aim (Whisper)", Icon = "ghost"})
local TabRage = Window:Tab({Title = "Ragebot (No Chill)", Icon = "flame"})
local TabEsp  = Window:Tab({Title = "ESP (Wall X-Ray)", Icon = "eye"})
local TabMove = Window:Tab({Title = "Movement (Gravity Denier)", Icon = "wind"})
local TabWorld= Window:Tab({Title = "World (Lighting Crimes)", Icon = "sun"})
local TabMisc = Window:Tab({Title = "Junk Drawer", Icon = "wrench"})

-- HOME
local HomeS = TabHome:Section({Title = "SVCLUTCHER HUB :: RIVALS"})
HomeS:Paragraph({
    Title = "how to not get clipped",
    Desc  = "Aimbot moves your camera. Silent aim rewrites the shot on the way out — nobody sees it, which is the whole point. ESP is cosmetic info. Everything is client-side, so expect the server to disagree occasionally.",
})
HomeS:Toggle({
    Title = "Matrix Rain",
    Desc  = "Green characters behind the window. Pure aura, zero gameplay.",
    Value = false,
    Callback = function(v) if v then Rain:Start() else Rain:Stop() end end,
})
HomeS:Button({
    Title = "PANIC (Everything Off)",
    Desc  = "Kills every feature in one click, including fly and noclip, and puts your body back.",
    Icon  = "power",
    Callback = function()
        Aim.on, Aim.hold, Aim.always = false, false, false
        Silent.on = false
        Rage.on, Rage.autoFire = false, false
        Trig.on = false
        ESP.on, ESP.box, ESP.name, ESP.dist, ESP.health, ESP.chams, ESP.tracer = false, false, false, false, false, false, false
        espCleanAll()
        Fly.on = false flyOff()
        Move.noclip = false
        HB.on = false hbRestore()
        if fovCircle then fovCircle.Visible = false end
        notify("All off. Vanilla again, sadly.", 5)
    end,
})

-- AIMBOT
local AimS = TabAim:Section({Title = "Camera Aim"})
AimS:Toggle({
    Title = "Enable Aimbot",
    Desc  = "Drags your camera at the closest body in the circle. Very eager intern energy.",
    Value = false,
    Callback = function(v) Aim.on = v fovMake() fovRefresh() end,
})
AimS:Keybind({
    Title = "Hold Key",
    Desc  = "Aim only while held. Ignored if Always On is checked.",
    Value = "E",
    Callback = function(k) Aim.key = k end,
})
AimS:Toggle({
    Title = "Always On",
    Desc  = "No key. Your crosshair now has opinions.",
    Value = false,
    Callback = function(v) Aim.always = v end,
})
AimS:Slider({
    Title = "FOV (pixels)",
    Desc  = "Bigger circle = bigger lies. Past 250 people start squinting.",
    Value = {min = 30, max = 600, default = 160},
    Callback = function(v) Aim.fov = v fovRefresh() end,
})
AimS:Slider({
    Title = "Smoothness",
    Desc  = "0 = robotic snap. 90 = 'bro how'. 25 keeps it believable.",
    Value = {min = 0, max = 95, default = 25},
    Callback = function(v) Aim.smooth = v end,
})
AimS:Dropdown({
    Title = "Target Part",
    Desc  = "Head for clips, Torso for honesty.",
    Values = {"Head", "Torso", "Root"},
    Value = "Head",
    Callback = function(v) Aim.part = v end,
})
AimS:Toggle({
    Title = "Team Check",
    Desc  = "Won't shoot your own squad. Usually. No promises.",
    Value = false,
    Callback = function(v) Aim.team = v end,
})

-- SILENT AIM
local SilS = TabSil:Section({Title = "Shot Rewriter"})
SilS:Toggle({
    Title = "Enable Silent Aim",
    Desc  = "Hooks the fire remote and bends the shot to the nearest body. Your camera stays wherever you left it.",
    Value = false,
    Callback = function(v)
        Silent.on = v
        if v and not hookOK then
            installSilent()
            if hookOK then notify("Namecall hooked. Shots are now lies.", 6)
            else notify("Hook failed — executor doesn't support it.", 8) end
        end
    end,
})
SilS:Slider({
    Title = "Silent FOV",
    Desc  = "How far off-target a shot can start and still get corrected. Keep it under 300 or it looks fake.",
    Value = {min = 20, max = 700, default = 250},
    Callback = function(v) Silent.fov = v end,
})
SilS:Slider({
    Title = "Hit Chance %",
    Desc  = "Below 100 so your kills don't look scripted. 80 is a good alibi.",
    Value = {min = 0, max = 100, default = 100},
    Callback = function(v) Silent.chance = v end,
})
SilS:Dropdown({
    Title = "Target Part",
    Desc  = "Where the rewrite points.",
    Values = {"Head", "Torso", "Root"},
    Value = "Head",
    Callback = function(v) Silent.part = v end,
})
SilS:Toggle({
    Title = "Team Check",
    Desc  = "Skips teammates. Turn off in FFA.",
    Value = false,
    Callback = function(v) Silent.team = v end,
})
SilS:Toggle({
    Title = "Strict Remote Filter",
    Desc  = "Only rewrites remotes matching the name list below. Off = rewrite every CFrame it sees and pray.",
    Value = true,
    Callback = function(v) Silent.strict = v end,
})
SilS:Input({
    Title = "Remote Names",
    Desc = "Comma separated. Add Rivals' real fire remote here if silent aim does nothing.",
    Value = "Fire,Shoot,FireWeapon,Attack,Swing,Melee",
    Callback = function(v) Silent.filter = v end,
})

-- RAGEBOT
local RageS = TabRage:Section({Title = "Unreasonable Mode"})
RageS:Toggle({
    Title = "Enable Ragebot",
    Desc  = "Huge FOV, zero smoothing, always on. Your camera becomes a security guard with a quota.",
    Value = false,
    Callback = function(v) Rage.on = v fovMake() fovRefresh() end,
})
RageS:Slider({
    Title = "Rage FOV",
    Desc  = "Lock radius. 400 covers most of the screen.",
    Value = {min = 100, max = 900, default = 400},
    Callback = function(v) Rage.fov = v fovRefresh() end,
})
RageS:Toggle({
    Title = "Auto Fire",
    Desc  = "Clicks for you the moment anything is in the circle. Pair with silent aim and a stack of excuses.",
    Value = false,
    Callback = function(v) Rage.autoFire = v end,
})

local TrigS = TabRage:Section({Title = "Triggerbot"})
TrigS:Toggle({
    Title = "Enable Triggerbot",
    Desc  = "Fires when a body is under the crosshair. Small radius, big results.",
    Value = false,
    Callback = function(v) Trig.on = v end,
})
TrigS:Slider({
    Title = "Radius (pixels)",
    Desc  = "How forgiving the crosshair is. 10-20 is subtle, 40 is a machine.",
    Value = {min = 2, max = 80, default = 14},
    Callback = function(v) Trig.radius = v end,
})
TrigS:Slider({
    Title = "Delay (ms)",
    Desc  = "Gap between shots. Too low and you dump the mag into a wall.",
    Value = {min = 20, max = 400, default = 60},
    Callback = function(v) Trig.delay = v end,
})

-- ESP
local EspS = TabEsp:Section({Title = "Wall X-Ray"})
EspS:Toggle({
    Title = "Enable ESP",
    Desc  = "Master switch. Nothing draws until this is on.",
    Value = false,
    Callback = function(v)
        ESP.on = v
        if not v then espCleanAll() end
    end,
})
EspS:Toggle({
    Title = "Boxes",
    Desc  = "Green rectangles. The classic.",
    Value = false,
    Callback = function(v) ESP.box = v espCleanAll() end,
})
EspS:Toggle({
    Title = "Chams (Glow)",
    Desc  = "Paints bodies green through geometry. Works when boxes don't.",
    Value = false,
    Callback = function(v) ESP.chams = v espCleanAll() end,
})
EspS:Toggle({
    Title = "Names",
    Desc  = "So you know exactly who you're about to embarrass.",
    Value = false,
    Callback = function(v) ESP.name = v espCleanAll() end,
})
EspS:Toggle({
    Title = "Distance",
    Desc  = "Meters next to the name. Appends to Names.",
    Value = false,
    Callback = function(v) ESP.dist = v espCleanAll() end,
})
EspS:Toggle({
    Title = "Health Bars",
    Desc  = "Green bar, empties as you work.",
    Value = false,
    Callback = function(v) ESP.health = v espCleanAll() end,
})
EspS:Toggle({
    Title = "Tracers",
    Desc  = "Lines from the bottom of your screen. Looks like a 2014 cheat, which is a compliment.",
    Value = false,
    Callback = function(v) ESP.tracer = v espCleanAll() end,
})

-- MOVEMENT
local MoveS = TabMove:Section({Title = "Body Mods"})
MoveS:Slider({
    Title = "WalkSpeed",
    Desc  = "Rivals runs 16. Above 45 the server starts side-eyeing you.",
    Value = {min = 16, max = 200, default = 16},
    Callback = function(v)
        Move.speed = v
        local hum = LP.Character and LP.Character:FindFirstChildOfClass("Humanoid")
        if hum then hum.WalkSpeed = v end
    end,
})
MoveS:Slider({
    Title = "JumpPower",
    Desc  = "50 is stock. 120 gets you on roofs you shouldn't own.",
    Value = {min = 50, max = 400, default = 50},
    Callback = function(v)
        Move.jump = v
        local hum = LP.Character and LP.Character:FindFirstChildOfClass("Humanoid")
        if hum then hum.UseJumpPower = true hum.JumpPower = v end
    end,
})
MoveS:Toggle({
    Title = "Infinite Jump",
    Desc  = "Gravity files a complaint, gets ignored.",
    Value = false,
    Callback = function(v) Move.infJump = v end,
})
MoveS:Toggle({
    Title = "Fly",
    Desc  = "WASD to move, Space up, LeftCtrl down. Camera-relative, obviously.",
    Value = false,
    Callback = function(v)
        Fly.on = v
        if v then flyOn() else flyOff() end
    end,
})
MoveS:Slider({
    Title = "Fly Speed",
    Desc  = "60 is a gentle drift. 250 is a physics error.",
    Value = {min = 10, max = 400, default = 60},
    Callback = function(v) Fly.speed = v end,
})
MoveS:Toggle({
    Title = "Noclip",
    Desc  = "Walls become suggestions. Turn off before you fall through the map.",
    Value = false,
    Callback = function(v) Move.noclip = v end,
})

-- WORLD
local WorldS = TabWorld:Section({Title = "Lighting Crimes"})
local lightStore
WorldS:Toggle({
    Title = "Fullbright",
    Desc  = "Deletes the mood lighting. You're here to win, not vibe.",
    Value = false,
    Callback = function(v)
        if v then
            lightStore = {
                Brightness = Lighting.Brightness, Ambient = Lighting.Ambient,
                OutdoorAmbient = Lighting.OutdoorAmbient, ClockTime = Lighting.ClockTime,
                FogEnd = Lighting.FogEnd,
            }
            Lighting.Brightness = 3
            Lighting.Ambient = Color3.fromRGB(180, 180, 180)
            Lighting.OutdoorAmbient = Color3.fromRGB(180, 180, 180)
            Lighting.ClockTime = 14
            Lighting.FogEnd = 100000
        elseif lightStore then
            for k, v2 in pairs(lightStore) do pcall(function() Lighting[k] = v2 end) end
            lightStore = nil
        end
    end,
})
WorldS:Toggle({
    Title = "Hitbox Expander",
    Desc  = "Inflates everyone else like a balloon. Client-side, so your shots get fatter, the server doesn't care.",
    Value = false,
    Callback = function(v)
        HB.on = v
        if v then
            for _, p in ipairs(Players:GetPlayers()) do hbApply(p) end
            notify("Hitboxes are now fictional.", 5)
        else
            hbRestore()
        end
    end,
})
WorldS:Slider({
    Title = "Hitbox Multiplier",
    Desc  = "1.8 is polite. 3 is a lawsuit.",
    Value = {min = 1, max = 5, default = 18},
    Callback = function(v)
        HB.mult = v / 10
        if HB.on then
            hbRestore()
            for _, p in ipairs(Players:GetPlayers()) do hbApply(p) end
        end
    end,
})
WorldS:Slider({
    Title = "Camera FOV",
    Desc  = "Visual only. Wider view, same aim.",
    Value = {min = 70, max = 120, default = 70},
    Callback = function(v) workspace.CurrentCamera.FieldOfView = v end,
})

-- MISC
local MiscS = TabMisc:Section({Title = "Junk Drawer"})
MiscS:Toggle({
    Title = "Anti-AFK",
    Desc  = "Nudges you every minute so Roblox doesn't kick you for existing.",
    Value = false,
    Callback = function(v)
        getgenv().SVC_AFK = v
        if v then
            task.spawn(function()
                local vu = game:GetService("VirtualUser")
                while getgenv().SVC_AFK do
                    vu:CaptureController()
                    vu:ClickButton2(Vector2.new())
                    task.wait(55)
                end
            end)
        end
    end,
})
MiscS:Button({
    Title = "Rejoin Server",
    Desc  = "Teleports you back into the same instance. Faster than the leave button.",
    Callback = function()
        pcall(function()
            TeleportService:TeleportToPlaceInstance(game.PlaceId, game.JobId, LP)
        end)
    end,
})
MiscS:Button({
    Title = "Hop Server",
    Desc  = "Jumps to a random public server. For when the lobby is full of better players.",
    Callback = function()
        task.spawn(function()
            local ok = pcall(function()
                local url = ("https://games.roblox.com/v1/games/%d/servers/Public?limit=100"):format(game.PlaceId)
                local res = game:HttpGet(url)
                local data = game:GetService("HttpService"):JSONDecode(res)
                local list = {}
                for _, s in ipairs(data.data or {}) do
                    if s.id ~= game.JobId and s.playing < s.maxPlayers then table.insert(list, s.id) end
                end
                if #list > 0 then
                    TeleportService:TeleportToPlaceInstance(game.PlaceId, list[math.random(#list)], LP)
                else
                    notify("No open servers found.", 5)
                end
            end)
            if not ok then notify("Hop failed.", 5) end
        end)
    end,
})
MiscS:Button({
    Title = "Copy Job ID",
    Desc  = "For the Discord ticket nobody reads.",
    Callback = function()
        pcall(function() setclipboard(game.JobId) end)
        notify("Job ID copied.", 4)
    end,
})

--// ---------------- boot ----------------
task.spawn(function()
    while not LP.Character do task.wait(0.2) end
    applyChar()
end)

notify("SVCLUTCHER HUB loaded. E to aim, silent aim is in its own tab.", 7)

getgenv().SVC_KILL = function()
    getgenv().SVC_AFK = false
    pcall(function() Rain:Stop() end)
    pcall(function() espCleanAll() end)
    pcall(function() flyOff() end)
    pcall(function() hbRestore() end)
    pcall(function() Window:Destroy() end)
    getgenv().SVC_LOADED = false
end
