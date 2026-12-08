--[[  Venice Hub — نسخة مستقلة بلا مكتبات  ]]
if game.PlaceId ~= 13772394625 then return warn("داخل Blade Ball فقط") end

local Players, RS, RunService, UIS = game:GetService("Players"), game:GetService("ReplicatedStorage"), game:GetService("RunService"), game:GetService("UserInputService")
local LP = Players.LocalPlayer
local Remotes = RS:WaitForChild("Remotes", 10)
local ParryRemote = Remotes and Remotes:WaitForChild("ParryButtonPress", 10)

local CFG = { Parry=false, TTA=0.18, PingOff=0.02, Dot=0.55, Spam=3, SpamGap=0.03, OnlyMe=true, Ability=false, AbilityTTA=0.5, BallESP=false, LineESP=false, AutoUnlock=false }
local SW, SWs, EM, EMs, AB, ABs = {},{},{},{},{},{}
local R = {}
local themeParts, acc = {}, Color3.fromRGB(160,90,255)

-- ===== أدوات =====
local function findRemote(pats, excl)
    for _, o in ipairs(RS:GetDescendants()) do
        if (o:IsA("RemoteEvent") or o:IsA("RemoteFunction")) and o.Name ~= "ParryButtonPress" then
            local n = o.Name:lower(); local skip = false
            if excl then for _, e in ipairs(excl) do if n:find(e) then skip = true break end end end
            if not skip then for _, p in ipairs(pats) do if n:find(p) then return o end end end
        end
    end
end
local function resolve()
    R.sword = findRemote({"equipsword","equip_sword","swordskin"}, {"abilitybutton"})
    R.emote = findRemote({"equipemote","playemote","emote","dance"}, {"abilitybutton"})
    R.ability = findRemote({"equipabilit","equip_abilit"}, {"abilitybutton"})
    R.btn = findRemote({"abilitybutton","useabilit"})
    return (R.sword or R.emote or R.ability) ~= nil
end
local function collect(pats, arr, seen)
    for _, o in ipairs(RS:GetDescendants()) do
        if o:IsA("Folder") then
            local n = o.Name:lower()
            for _, p in ipairs(pats) do
                if n:find(p) then
                    for _, c in ipairs(o:GetChildren()) do
                        if #arr < 600 and not seen[c.Name] and #c.Name > 2 then seen[c.Name] = true; arr[#arr+1] = c.Name end
                    end
                    break
                end
            end
        end
    end
end
local function fire(r, ...) if not r then return false end; local ok = pcall(function() r:FireServer(...) end); if not ok then pcall(function() r:InvokeServer(...) end) end; return ok end
local function root() local c = LP.Character; return c and c:FindFirstChild("HumanoidRootPart") end

-- ===== بناء الواجهة =====
local C = { bg=Color3.fromRGB(16,14,22), pan=Color3.fromRGB(24,21,33), row=Color3.fromRGB(31,27,43), txt=Color3.fromRGB(235,232,245), dim=Color3.fromRGB(150,145,170) }
local function mk(cl, pr, pa) local o = Instance.new(cl); for k,v in pairs(pr) do o[k]=v end; o.Parent = pa; return o end
local function corner(o,r) mk("UICorner",{CornerRadius=UDim.new(0,r)},o) end

local holder = (gethui and gethui()) or LP:WaitForChild("PlayerGui")
local gui = mk("ScreenGui", {Name="VeniceHub", ResetOnSpawn=false, IgnoreGuiInset=true, ZIndexBehavior=Enum.ZIndexBehavior.Sibling}, holder)

local main = mk("Frame", {Size=UDim2.new(0,470,0,330), Position=UDim2.new(0.5,-235,0.5,-165), BackgroundColor3=C.bg, BorderSizePixel=0}, gui)
corner(main,12)
mk("UIStroke", {Color=Color3.fromRGB(60,50,85), Thickness=1}, main)

local top = mk("Frame", {Size=UDim2.new(1,0,0,38), BackgroundColor3=C.pan, BorderSizePixel=0}, main)
corner(top,12)
mk("Frame", {Size=UDim2.new(1,0,0,1), Position=UDim2.new(0,0,1,-1), BackgroundColor3=acc, BorderSizePixel=0}, top)
mk("TextLabel", {Text="VENICE HUB", Size=UDim2.new(1,-90,1,0), Position=UDim2.new(0,14,0,0), BackgroundTransparency=1, Font=Enum.Font.GothamBlack, TextSize=14, TextColor3=C.txt, TextXAlignment=Enum.TextXAlignment.Left}, top)
local wm = mk("TextLabel", {Text="blade ball", Size=UDim2.new(0,80,0,16), Position=UDim2.new(1,-150,0,11), BackgroundTransparency=1, Font=Enum.Font.Gotham, TextSize=11, TextColor3=acc}, top)
local closeB = mk("TextButton", {Text="✕", Size=UDim2.new(0,28,0,22), Position=UDim2.new(1,-34,0,8), BackgroundColor3=C.row, TextColor3=C.txt, Font=Enum.Font.GothamBold, TextSize=13, AutoButtonColor=false}, top)
corner(closeB,6)

local side = mk("Frame", {Size=UDim2.new(0,110,1,-46), Position=UDim2.new(0,8,0,42), BackgroundColor3=C.pan, BorderSizePixel=0}, main)
corner(side,8)
local content = mk("Frame", {Size=UDim2.new(1,-126,1,-46), Position=UDim2.new(0,118,0,42), BackgroundColor3=C.pan, BorderSizePixel=0}, main)
corner(content,8)
local scroll = mk("ScrollingFrame", {Size=UDim2.new(1,-8,1,-8), Position=UDim2.new(0,4,0,4), BackgroundTransparency=1, BorderSizePixel=0, ScrollBarThickness=3, CanvasSize=UDim2.new(0,0,0,0), AutomaticCanvasSize=Enum.AutomaticSize.Y}, content)

local pages, tabs = {}, {}
local order = {"القتال","الفتح","الرؤية","الثيمات","تشخيص"}
for i, name in ipairs(order) do
    local p = mk("ScrollingFrame", {Size=UDim2.new(1,0,1,0), BackgroundTransparency=1, BorderSizePixel=0, ScrollBarThickness=3, AutomaticCanvasSize=Enum.AutomaticSize.Y, Visible=(i==1), CanvasSize=UDim2.new(0,0,0,0)}, scroll)
    p.Parent = content
    p.Size = UDim2.new(1,-8,1,-8); p.Position = UDim2.new(0,4,0,4)
    pages[name] = p
    local t = mk("TextButton", {Text=name, Size=UDim2.new(1,-12,0,32), Position=UDim2.new(0,6,0,6+(i-1)*36), BackgroundColor3=(i==1 and acc or C.row), TextColor3=C.txt, Font=Enum.Font.GothamBold, TextSize=12, AutoButtonColor=false}, side)
    corner(t,6)
    if i==1 then table.insert(themeParts,t) end
    tabs[name] = t
    t.Activated:Connect(function()
        for n, pg in pairs(pages) do pg.Visible = (n==name) end
        for n, tb in pairs(tabs) do tb.BackgroundColor3 = (n==name and acc or C.row) end
    end)
end

-- سحب
local drag, ds, sp
top.InputBegan:Connect(function(i) if i.UserInputType==Enum.UserInputType.MouseButton1 or i.UserInputType==Enum.UserInputType.Touch then drag=true; ds=i.Position; sp=main.Position end end)
UIS.InputChanged:Connect(function(i) if drag and (i.UserInputType==Enum.UserInputType.MouseMovement or i.UserInputType==Enum.UserInputType.Touch) then local d=i.Position-ds; main.Position=UDim2.new(sp.X.Scale,sp.X.Offset+d.X,sp.Y.Scale,sp.Y.Offset+d.Y) end end)
UIS.InputEnded:Connect(function(i) if i.UserInputType==Enum.UserInputType.MouseButton1 or i.UserInputType==Enum.UserInputType.Touch then drag=false end end)

local float = mk("TextButton", {Text="V", Size=UDim2.new(0,38,0,38), Position=UDim2.new(0,20,0,110), BackgroundColor3=acc, TextColor3=Color3.new(1,1,1), Font=Enum.Font.GothamBlack, TextSize=15, Visible=false, AutoButtonColor=false}, gui)
corner(float,19)
closeB.Activated:Connect(function() main.Visible=false; float.Visible=true end)
float.Activated:Connect(function() main.Visible=true; float.Visible=false end)

-- عناصر
local function head(p, t)
    local l = mk("TextLabel", {Text=t, Size=UDim2.new(1,-16,0,22), Position=UDim2.new(0,8,0,0), BackgroundTransparency=1, Font=Enum.Font.GothamBold, TextSize=11, TextColor3=acc, TextXAlignment=Enum.TextXAlignment.Left}, p)
    return l
end
local function addLabel(p, t)
    return mk("TextLabel", {Text=t, Size=UDim2.new(1,-16,0,34), BackgroundTransparency=1, Font=Enum.Font.Gotham, TextSize=11, TextColor3=C.dim, TextWrapped=true, TextXAlignment=Enum.TextXAlignment.Left}, p)
end
local function addButton(p, t, cb)
    local b = mk("TextButton", {Text=t, Size=UDim2.new(1,-16,0,32), BackgroundColor3=C.row, TextColor3=C.txt, Font=Enum.Font.GothamBold, TextSize=12, AutoButtonColor=false}, p)
    corner(b,6); b.Activated:Connect(cb); return b
end
local function addToggle(p, t, def, cb)
    local row = mk("Frame", {Size=UDim2.new(1,-16,0,34), BackgroundColor3=C.row, BorderSizePixel=0}, p)
    corner(row,6)
    mk("TextLabel", {Text=t, Size=UDim2.new(1,-60,1,0), Position=UDim2.new(0,10,0,0), BackgroundTransparency=1, Font=Enum.Font.Gotham, TextSize=12, TextColor3=C.txt, TextXAlignment=Enum.TextXAlignment.Left}, row)
    local pill = mk("TextButton", {Text="", Size=UDim2.new(0,40,0,20), Position=UDim2.new(1,-50,0.5,-10), BackgroundColor3=(def and acc or Color3.fromRGB(50,45,65)), AutoButtonColor=false}, row)
    corner(pill,10)
    local dot = mk("Frame", {Size=UDim2.new(0,14,0,14), Position=(def and UDim2.new(1,-17,0.5,-7) or UDim2.new(0,3,0.5,-7)), BackgroundColor3=Color3.new(1,1,1), BorderSizePixel=0}, pill)
    corner(dot,7)
    local on = def
    local function paint() pill.BackgroundColor3 = on and acc or Color3.fromRGB(50,45,65); dot.Position = on and UDim2.new(1,-17,0.5,-7) or UDim2.new(0,3,0.5,-7) end
    if def then table.insert(themeParts, pill) end
    pill.Activated:Connect(function() on = not on; paint(); cb(on) end)
    return {set=function(v) on=v; paint(); cb(v) end}
end
local function addSlider(p, t, mn, mx, inc, def, cb)
    local row = mk("Frame", {Size=UDim2.new(1,-16,0,44), BackgroundColor3=C.row, BorderSizePixel=0}, p)
    corner(row,6)
    mk("TextLabel", {Text=t, Size=UDim2.new(1,-70,0,18), Position=UDim2.new(0,10,0,3), BackgroundTransparency=1, Font=Enum.Font.Gotham, TextSize=12, TextColor3=C.txt, TextXAlignment=Enum.TextXAlignment.Left}, row)
    local vl = mk("TextLabel", {Text=tostring(def), Size=UDim2.new(0,52,0,18), Position=UDim2.new(1,-62,0,3), BackgroundTransparency=1, Font=Enum.Font.GothamBold, TextSize=12, TextColor3=acc, TextXAlignment=Enum.TextXAlignment.Right}, row)
    local tr = mk("Frame", {Size=UDim2.new(1,-20,0,6), Position=UDim2.new(0,10,0,28), BackgroundColor3=Color3.fromRGB(48,43,62), BorderSizePixel=0}, row)
    corner(tr,3)
    local fl = mk("Frame", {Size=UDim2.new((def-mn)/(mx-mn),0,1,0), BackgroundColor3=acc, BorderSizePixel=0}, tr)
    corner(fl,3); table.insert(themeParts, fl)
    local hit = mk("TextButton", {Text="", Size=UDim2.new(1,0,1,16), Position=UDim2.new(0,0,0,-5), BackgroundTransparency=1}, tr)
    local val = def
    local function apply(v)
        val = math.clamp(math.round(v/inc)*inc, mn, mx)
        fl.Size = UDim2.new((val-mn)/(mx-mn),0,1,0)
        vl.Text = (inc < 1) and string.format("%.2f", val) or tostring(math.floor(val))
        cb(val)
    end
    local hold = false
    local function fromX(x) apply(mn + ((x - tr.AbsolutePosition.X)/tr.AbsoluteSize.X)*(mx-mn)) end
    hit.InputBegan:Connect(function(i) hold=true; fromX(i.Position.X) end)
    UIS.InputChanged:Connect(function(i) if hold and (i.UserInputType==Enum.UserInputType.MouseMovement or i.UserInputType==Enum.UserInputType.Touch) then fromX(i.Position.X) end end)
    UIS.InputEnded:Connect(function(i) if i.UserInputType==Enum.UserInputType.MouseButton1 or i.UserInputType==Enum.UserInputType.Touch then hold=false end end)
    return {set=apply}
end
local function addInput(p, t, ph, cb)
    local box = mk("TextBox", {Text="", PlaceholderText=ph, Size=UDim2.new(1,-16,0,30), BackgroundColor3=C.row, TextColor3=C.txt, PlaceholderColor3=C.dim, Font=Enum.Font.Gotham, TextSize=12, ClearTextOnFocus=true, TextXAlignment=Enum.TextXAlignment.Left}, p)
    corner(box,6)
    mk("UIPadding", {PaddingLeft=UDim.new(0,8)}, box)
    box.FocusLost:Connect(function() if box.Text ~= "" then cb(box.Text) end end)
    return box
end
local function sp(p, n) mk("Frame", {Size=UDim2.new(1,0,0,n), BackgroundTransparency=1}, p) end

-- ===== القتال =====
local pg = pages["القتال"]
head(pg, "AUTO PARRY"); sp(pg,2)
local ptg = addToggle(pg, "تشغيل الصدّ التلقائي", false, function(v) CFG.Parry=v end); sp(pg,4)
addSlider(pg, "نافذة الصدّ (ثانية)", 0.05, 0.6, 0.01, 0.18, function(v) CFG.TTA=v end); sp(pg,4)
addSlider(pg, "عدد ضغطات السبام", 1, 6, 1, 3, function(v) CFG.Spam=v end); sp(pg,4)
addSlider(pg, "الفاصل بين الضغطات", 0.01, 0.1, 0.01, 0.03, function(v) CFG.SpamGap=v end); sp(pg,4)
addSlider(pg, "تعويض البنق", 0, 0.12, 0.01, 0.02, function(v) CFG.PingOff=v end); sp(pg,4)
addSlider(pg, "فلتر الاتجاه", 0.2, 0.95, 0.05, 0.55, function(v) CFG.Dot=v end); sp(pg,4)
addToggle(pg, "فقط الكرات المتجهة لي", true, function(v) CFG.OnlyMe=v end); sp(pg,8)
head(pg, "مساعدات"); sp(pg,2)
addToggle(pg, "Auto Ability", false, function(v) CFG.Ability=v end); sp(pg,4)
addSlider(pg, "مسافة القدرة", 0.1, 1.2, 0.05, 0.5, function(v) CFG.AbilityTTA=v end)

-- ===== الفتح =====
pg = pages["الفتح"]
addLabel(pg, "الفتح محلي فقط: تشوفه أنت ولا يدخل مخزونك. اضغط «كشف» أول.")
local stat = addLabel(pg, "السيوف: 0 • الرقصات: 0 • القدرات: 0"); sp(pg,2)
addButton(pg, "كشف الكتالوج", function()
    table.clear(SW); table.clear(SWs); table.clear(EM); table.clear(EMs); table.clear(AB); table.clear(ABs)
    collect({"sword","blade"}, SW, SWs); collect({"emote","dance"}, EM, EMs); collect({"abilit"}, AB, ABs)
    stat.Text = ("السيوف: %d • الرقصات: %d • القدرات: %d"):format(#SW, #EM, #AB)
end); sp(pg,4)
addButton(pg, "فتح كل السيوف", function()
    if not R.sword then resolve() end
    if not R.sword then return end
    for i, n in ipairs(SW) do fire(R.sword, n); if i%20==0 then task.wait(0.2) end end
end); sp(pg,4)
addButton(pg, "فتح كل الرقصات", function()
    if not R.emote then resolve() end
    if not R.emote then return end
    for i, n in ipairs(EM) do fire(R.emote, n); if i%20==0 then task.wait(0.2) end end
end); sp(pg,4)
addButton(pg, "فتح كل القدرات", function()
    if not R.ability then resolve() end
    if not R.ability then return end
    for i, n in ipairs(AB) do fire(R.ability, n); if i%10==0 then task.wait(0.2) end end
end); sp(pg,8)
addInput(pg, "", "اسم سيف لتجهيزه", function(v) if not R.sword then resolve() end; fire(R.sword, v) end); sp(pg,4)
addInput(pg, "", "اسم رقصة لتشغيلها", function(v) if not R.emote then resolve() end; fire(R.emote, v) end)

-- ===== الرؤية =====
pg = pages["الرؤية"]
addToggle(pg, "توهج الكرة", false, function(v) CFG.BallESP=v end); sp(pg,4)
addToggle(pg, "خط على مسار الكرة", false, function(v) CFG.LineESP=v end); sp(pg,4)
addButton(pg, "مسح الرؤية", function()
    for _, o in ipairs(workspace:GetDescendants()) do if o.Name=="VH" then o:Destroy() end end
end)

-- ===== الثيمات =====
pg = pages["الثيمات"]
local themes = {["بنفسجي"]=Color3.fromRGB(160,90,255), ["نيون"]=Color3.fromRGB(60,255,150), ["أحمر"]=Color3.fromRGB(255,70,90), ["سماوي"]=Color3.fromRGB(70,180,255), ["ذهبي"]=Color3.fromRGB(240,190,80)}
for name, col in pairs(themes) do
    addButton(pg, name, function()
        acc = col
        for _, o in ipairs(themeParts) do o.BackgroundColor3 = acc end
        for n, tb in pairs(tabs) do if pages[n].Visible then tb.BackgroundColor3 = acc end end
        wm.TextColor3 = acc
    end); sp(pg,4)
end

-- ===== التشخيص =====
pg = pages["تشخيص"]
addButton(pg, "كشف الريموتات (F9)", function()
    local out = {}
    for _, o in ipairs(RS:GetDescendants()) do
        if (o:IsA("RemoteEvent") or o:IsA("RemoteFunction")) and (o.Name:lower():find("equip") or o.Name:lower():find("emote") or o.Name:lower():find("sword")) then table.insert(out, o:GetFullName()) end
    end
    print("=== ريموتات ==="); print(#out>0 and table.concat(out,"\n") or "ما لقيت")
end); sp(pg,4)
addButton(pg, "إعادة ربط الريموتات", function() resolve() end)

-- ===== المحرك =====
local function tta(b, r)
    local rel = b.Position - r.Position; local v = b.AssemblyLinearVelocity
    if v.Magnitude < 5 then return math.huge end
    local c = -rel:Dot(v.Unit); if c <= 0 then return math.huge end
    return rel.Magnitude / c
end
local lastB, lastA = 0, 0
RunService.Heartbeat:Connect(function()
    local r = root(); if not r then return end
    local f = workspace:FindFirstChild("Balls"); if not f then return end
    local best, bt = nil, math.huge
    for _, b in ipairs(f:GetChildren()) do
        if b:IsA("BasePart") then
            if CFG.BallESP and not b:FindFirstChild("VH") then
                local h = Instance.new("Highlight"); h.Name="VH"; h.FillColor=Color3.fromRGB(255,60,80); h.Parent=b
            end
            local t = tta(b, r); if t < bt then best, bt = b, t end
        end
    end
    if not best then return end
    local v = best.AssemblyLinearVelocity
    local dirOk = v.Magnitude > 0 and (r.Position - best.Position).Unit:Dot(v.Unit) >= CFG.Dot
    if CFG.Parry and ((not CFG.OnlyMe) or dirOk) and bt <= (CFG.TTA + CFG.PingOff) and tick()-lastB > 0.14 then
        lastB = tick(); local spm, gp = CFG.Spam, CFG.SpamGap
        task.spawn(function()
            for _ = 1, spm do if ParryRemote then pcall(function() ParryRemote:FireServer() end) end; task.wait(gp) end
        end)
    end
    if CFG.Ability and bt <= CFG.AbilityTTA and tick()-lastA > 0.6 then
        lastA = tick(); if not R.btn then resolve() end
        if R.btn then pcall(function() R.btn:FireServer() end) end
    end
end)

local lines = {}
RunService.RenderStepped:Connect(function()
    if not CFG.LineESP then for b,l in pairs(lines) do pcall(function() l:Remove() end) end; table.clear(lines); return end
    local f = workspace:FindFirstChild("Balls"); if not f then return end
    local r = root()
    for _, b in ipairs(f:GetChildren()) do
        if b:IsA("BasePart") and not lines[b] and Drawing then
            local ok, l = pcall(function() local d = Drawing.new("Line"); d.Thickness=2; d.Color=Color3.fromRGB(255,80,100); d.Transparency=1; return d end)
            if ok then lines[b] = l end
        end
    end
    for b, l in pairs(lines) do
        if b.Parent and r then l.From=b.Position; l.To=r.Position; l.Visible=true
        else pcall(function() l:Remove() end); lines[b]=nil end
    end
end)

task.spawn(function()
    while true do
        task.wait(8)
        if CFG.AutoUnlock then
            if not R.sword then resolve() end
            table.clear(SW); table.clear(SWs); collect({"sword","blade"}, SW, SWs)
            for i, n in ipairs(SW) do fire(R.sword, n); if i%25==0 then task.wait(0.2) end end
        end
    end
end)

resolve()
