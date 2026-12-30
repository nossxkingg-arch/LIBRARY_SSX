-- NossxHub.lua : library UI. Dipanggil lewat loadstring(game:HttpGet("RAW_URL"))()
-- API: Library:CreateWindow{Title=} -> Window
--      Window:CreateWeapon{Name,Id,Color,Model,Callback}
--      Window:CreateSound{Name,Id,Volume,Color,Preview,Callback}
--      Window:CreateToggle{Name,Default,Callback}
local Players = game:GetService("Players")
local TS = game:GetService("TweenService")
local UIS = game:GetService("UserInputService")
local RunService = game:GetService("RunService")
local SoundService = game:GetService("SoundService")
local Debris = game:GetService("Debris")

local PURPLE = Color3.fromRGB(168, 85, 247)
local DARK = Color3.fromRGB(10, 8, 16)
local MUTED = Color3.fromRGB(167, 158, 196)

local function make(class, props, parent)
	local i = Instance.new(class)
	for k, v in pairs(props) do i[k] = v end
	i.Parent = parent
	return i
end
local function round(p, r) return make("UICorner", {CornerRadius = UDim.new(0, r)}, p) end
local function outline(p, c, t, th)
	return make("UIStroke", {Color = c, Transparency = t, Thickness = th or 1, ApplyStrokeMode = Enum.ApplyStrokeMode.Border}, p)
end
local function label(props, parent)
	props.BackgroundTransparency = 1
	props.Font = props.Font or Enum.Font.GothamMedium
	props.TextColor3 = props.TextColor3 or Color3.new(1, 1, 1)
	return make("TextLabel", props, parent)
end
local function guiParent()
	local ok, p = pcall(function() return (gethui and gethui()) or game:GetService("CoreGui") end)
	if ok and p then return p end
	return Players.LocalPlayer:WaitForChild("PlayerGui")
end
local function soundId(id)
	id = tostring(id or "")
	if id:match("^%d+$") then return "rbxassetid://" .. id end
	return id
end

-- ===== Model preview =====
local function anchorAll(m)
	for _, d in ipairs(m:GetDescendants()) do
		if d:IsA("BasePart") then d.Anchored = true
		elseif d:IsA("Script") or d:IsA("LocalScript") then d:Destroy() end
	end
end
local function part(size, pos, color, parent, shape)
	return make("Part", {Size = size, CFrame = CFrame.new(pos), Color = color, Material = Enum.Material.SmoothPlastic, Anchored = true, CanCollide = false, Shape = shape or Enum.PartType.Block}, parent)
end
local function buildWeapon(item)
	local src = item.Model
	if typeof(src) == "Instance" then
		if src:IsA("Tool") then src = src:FindFirstChild("Handle") end
		if src then
			local holder
			if src:IsA("Model") then holder = src:Clone()
			else holder = Instance.new("Model"); src:Clone().Parent = holder end
			anchorAll(holder)
			return holder
		end
	end
	local m = Instance.new("Model")
	local dark = Color3.fromRGB(20, 18, 28)
	part(Vector3.new(4, 1, .9), Vector3.zero, item.Color, m)
	part(Vector3.new(2.4, .35, .35), Vector3.new(3.1, .15, 0), dark, m)
	part(Vector3.new(.8, 1.7, .8), Vector3.new(-.6, -1.2, 0), dark, m)
	part(Vector3.new(1.4, .9, .8), Vector3.new(-2.6, -.2, 0), item.Color:Lerp(dark, .5), m)
	part(Vector3.new(1.2, .3, .3), Vector3.new(.4, .65, 0), dark, m)
	return m
end
local function fitCamera(holder, vpf)
	local cf, size = holder:GetBoundingBox()
	holder.WorldPivot = cf
	local cam = vpf.CurrentCamera
	if not cam then cam = make("Camera", {FieldOfView = 40}, vpf); vpf.CurrentCamera = cam end
	local dist = math.max(size.X, size.Y, size.Z) * 1.7 + 2
	cam.CFrame = CFrame.new(cf.Position + Vector3.new(0, size.Y * .15, dist), cf.Position)
	return cf, size
end

local Library = {}

function Library:CreateWindow(cfg)
	cfg = cfg or {}
	local parent = guiParent()
	local old = parent:FindFirstChild("NossxHub")
	if old then old:Destroy() end

	local gui = make("ScreenGui", {Name = "NossxHub", ResetOnSpawn = false, IgnoreGuiInset = true, DisplayOrder = 999, ZIndexBehavior = Enum.ZIndexBehavior.Sibling}, parent)
	local Window = {Equipped = {}}
	local conns = {}
	local function connect(sig, fn) local c = sig:Connect(fn); table.insert(conns, c); return c end

	-- ===== Main =====
	local main = make("Frame", {Size = UDim2.fromOffset(980, 560), AnchorPoint = Vector2.new(.5, .5), Position = UDim2.fromScale(.5, .5), BackgroundColor3 = DARK}, gui)
	round(main, 22); outline(main, Color3.new(1, 1, 1), .85)
	make("UIGradient", {Rotation = 120, Color = ColorSequence.new(Color3.fromRGB(32, 18, 54), Color3.fromRGB(8, 6, 14))}, main)
	local mainScale = make("UIScale", {}, main)
	local function fitScale()
		local v = gui.AbsoluteSize
		return math.max(.3, math.min(1, (v.X - 20) / 980, (v.Y - 20) / 560))
	end
	local baseScale = fitScale()
	mainScale.Scale = baseScale

	local title = label({Text = cfg.Title or "NOSSX SKIN CHANGER", Font = Enum.Font.GothamBlack, TextSize = 24, Position = UDim2.fromOffset(20, 10), Size = UDim2.fromOffset(460, 40), TextXAlignment = Enum.TextXAlignment.Left}, main)
	local tg = make("UIGradient", {Color = ColorSequence.new({
		ColorSequenceKeypoint.new(0, Color3.new(1, 1, 1)),
		ColorSequenceKeypoint.new(.5, Color3.fromRGB(192, 132, 252)),
		ColorSequenceKeypoint.new(1, Color3.fromRGB(124, 58, 237)),
	})}, title)
	task.spawn(function()
		while title.Parent do
			tg.Offset = Vector2.new(-1, 0)
			local t = TS:Create(tg, TweenInfo.new(3, Enum.EasingStyle.Linear), {Offset = Vector2.new(1, 0)})
			t:Play(); t.Completed:Wait()
		end
	end)

	local line = make("Frame", {Position = UDim2.fromOffset(20, 56), Size = UDim2.new(1, -40, 0, 2), BackgroundColor3 = Color3.new(1, 1, 1), BorderSizePixel = 0}, main)
	make("UIGradient", {Color = ColorSequence.new(PURPLE, Color3.new(1, 1, 1)), Transparency = NumberSequence.new({NumberSequenceKeypoint.new(0, 0), NumberSequenceKeypoint.new(1, 1)})}, line)

	local function ctl(text, x)
		local b = make("TextButton", {Text = text, Font = Enum.Font.GothamBold, TextSize = 18, TextColor3 = Color3.new(1, 1, 1), AutoButtonColor = false, Size = UDim2.fromOffset(32, 32), Position = UDim2.new(1, x, 0, 12), BackgroundColor3 = Color3.fromRGB(36, 28, 52)}, main)
		round(b, 10); outline(b, Color3.new(1, 1, 1), .85)
		return b
	end
	local btnMin, btnX = ctl("-", -84), ctl("X", -44)
	btnX.MouseEnter:Connect(function() TS:Create(btnX, TweenInfo.new(.15), {BackgroundColor3 = Color3.fromRGB(200, 50, 60)}):Play() end)
	btnX.MouseLeave:Connect(function() TS:Create(btnX, TweenInfo.new(.15), {BackgroundColor3 = Color3.fromRGB(36, 28, 52)}):Play() end)

	-- ===== Sidebar + pages =====
	local side = make("Frame", {Position = UDim2.fromOffset(12, 70), Size = UDim2.new(0, 170, 1, -82), BackgroundTransparency = 1}, main)
	make("UIListLayout", {Padding = UDim.new(0, 8)}, side)
	local tabs = {}
	local showTab
	local function addTab(key, text, kind)
		local btn = make("TextButton", {Text = text, Font = Enum.Font.GothamBold, TextSize = 15, TextColor3 = MUTED, AutoButtonColor = false, Size = UDim2.new(1, 0, 0, 42), BackgroundColor3 = Color3.fromRGB(30, 22, 46), BackgroundTransparency = 1}, side)
		round(btn, 12)
		local page = make("ScrollingFrame", {Position = UDim2.fromOffset(194, 70), Size = UDim2.new(1, -456, 1, -82), BackgroundTransparency = 1, BorderSizePixel = 0, ScrollBarThickness = 4, ScrollBarImageColor3 = PURPLE, CanvasSize = UDim2.new(), AutomaticCanvasSize = Enum.AutomaticSize.Y, Visible = false}, main)
		if kind == "grid" then
			make("UIGridLayout", {CellSize = UDim2.fromOffset(120, 88), CellPadding = UDim2.fromOffset(8, 8), SortOrder = Enum.SortOrder.LayoutOrder}, page)
		else
			make("UIListLayout", {Padding = UDim.new(0, 8), SortOrder = Enum.SortOrder.LayoutOrder}, page)
		end
		make("UIPadding", {PaddingTop = UDim.new(0, 2), PaddingLeft = UDim.new(0, 2), PaddingRight = UDim.new(0, 6)}, page)
		tabs[key] = {btn = btn, page = page}
		btn.MouseButton1Click:Connect(function() showTab(key) end)
		return page
	end
	showTab = function(key)
		for k, t in pairs(tabs) do
			local on = k == key
			t.page.Visible = on
			TS:Create(t.btn, TweenInfo.new(.2), {BackgroundTransparency = on and 0 or 1, BackgroundColor3 = on and Color3.fromRGB(70, 40, 120) or Color3.fromRGB(30, 22, 46), TextColor3 = on and Color3.new(1, 1, 1) or MUTED}):Play()
		end
	end
	local weaponPage = addTab("weapon", "Weapon Skin", "grid")
	local soundPage = addTab("sound", "Shoot Sound", "grid")
	local miscPage -- dibuat saat CreateToggle pertama dipanggil

	-- ===== Preview panel =====
	local panel = make("Frame", {Position = UDim2.new(1, -254, 0, 70), Size = UDim2.new(0, 242, 1, -82), BackgroundTransparency = 1}, main)
	local vp = make("ViewportFrame", {Size = UDim2.new(1, 0, 1, -96), BackgroundColor3 = Color3.fromRGB(14, 10, 24), Ambient = Color3.fromRGB(170, 170, 170), LightColor = Color3.new(1, 1, 1), LightDirection = Vector3.new(-1, -1, -1)}, panel)
	round(vp, 16); outline(vp, Color3.new(1, 1, 1), .85)
	local world = make("WorldModel", {}, vp)
	local pName = label({Text = "-", Font = Enum.Font.GothamBold, TextSize = 18, Position = UDim2.new(0, 4, 1, -88), Size = UDim2.new(1, -8, 0, 24), TextXAlignment = Enum.TextXAlignment.Left}, panel)
	local pId = label({Text = "Belum ada item", TextSize = 13, TextColor3 = MUTED, Position = UDim2.new(0, 4, 1, -62), Size = UDim2.new(1, -8, 0, 18), TextXAlignment = Enum.TextXAlignment.Left}, panel)
	label({Text = "Geser preview untuk memutar", TextSize = 12, TextColor3 = Color3.fromRGB(120, 112, 150), Position = UDim2.new(0, 4, 1, -40), Size = UDim2.new(1, -8, 0, 16), TextXAlignment = Enum.TextXAlignment.Left}, panel)

	local toast = label({Text = "", Font = Enum.Font.GothamBold, TextSize = 14, TextTransparency = 1, AnchorPoint = Vector2.new(.5, 1), Position = UDim2.new(.5, 0, 1, -14), Size = UDim2.fromOffset(320, 30)}, main)
	local toastToken = 0
	local function showToast(text)
		toastToken += 1
		local mine = toastToken
		toast.Text = text
		TS:Create(toast, TweenInfo.new(.2), {TextTransparency = 0}):Play()
		task.delay(1.4, function()
			if mine == toastToken and toast.Parent then TS:Create(toast, TweenInfo.new(.3), {TextTransparency = 1}):Play() end
		end)
	end

	-- ===== Preview logic =====
	local angle, dragging, lastX, auto = 0, false, 0, true
	local spinTarget, spinCenter, orb
	local previewWeapon
	local function refreshPreview()
		world:ClearAllChildren()
		orb = nil
		local w = Window.Equipped.Weapon or previewWeapon
		if not w then return end
		local holder = buildWeapon(w)
		holder.Parent = world
		local cf, size = holder:GetBoundingBox()
		local s = Window.Equipped.Sound
		if s then
			orb = part(Vector3.new(1.6, 1.6, 1.6), cf.Position + Vector3.new(size.X / 2 + 1, .1, 0), s.Color, holder, Enum.PartType.Ball)
			orb.Material = Enum.Material.Neon
			make("PointLight", {Color = s.Color, Range = 12, Brightness = 3}, orb)
		end
		spinCenter = fitCamera(holder, vp)
		spinTarget = holder
		pName.Text = w.Name
		pId.Text = "ID " .. w.Id .. (s and ("  |  Sound: " .. s.Name) or "")
	end
	local function pulse()
		if orb and orb.Parent then
			local base = orb.Size
			orb.Size = base * 1.9
			TS:Create(orb, TweenInfo.new(.35, Enum.EasingStyle.Quad), {Size = base}):Play()
		end
	end
	connect(RunService.RenderStepped, function()
		if spinTarget and spinTarget.Parent and spinCenter then
			if auto and not dragging then angle = math.sin(os.clock() / 1.4) * .6 end
			spinTarget:PivotTo(CFrame.new(spinCenter.Position) * CFrame.Angles(math.rad(-8), angle, 0))
		end
	end)
	vp.InputBegan:Connect(function(i)
		if i.UserInputType == Enum.UserInputType.MouseButton1 or i.UserInputType == Enum.UserInputType.Touch then
			dragging = true; auto = false; lastX = i.Position.X
		end
	end)
	connect(UIS.InputChanged, function(i)
		if dragging and (i.UserInputType == Enum.UserInputType.MouseMovement or i.UserInputType == Enum.UserInputType.Touch) then
			angle += (i.Position.X - lastX) * .012
			lastX = i.Position.X
		end
	end)
	connect(UIS.InputEnded, function(i)
		if i.UserInputType == Enum.UserInputType.MouseButton1 or i.UserInputType == Enum.UserInputType.Touch then dragging = false end
	end)

	-- ===== Tile helpers =====
	local strokes = {weapon = {}, sound = {}}
	local function mark(kind, current)
		for item, s in pairs(strokes[kind]) do
			local on = item == current
			s.Color = on and PURPLE or Color3.new(1, 1, 1)
			s.Transparency = on and 0 or .85
			s.Thickness = on and 2 or 1
		end
	end
	local counter = 0
	local function newTile(page, item, kind)
		counter += 1
		local tile = make("TextButton", {Text = "", AutoButtonColor = false, BackgroundColor3 = Color3.fromRGB(20, 15, 34), LayoutOrder = counter}, page)
		round(tile, 14)
		strokes[kind][item] = outline(tile, Color3.new(1, 1, 1), .85)
		make("Frame", {Size = UDim2.new(1, -24, 0, 3), Position = UDim2.new(0, 12, 1, -3), BackgroundColor3 = item.Color, BorderSizePixel = 0}, tile)
		return tile
	end
	local function safe(fn, ...)
		if type(fn) == "function" then
			local ok, err = pcall(fn, ...)
			if not ok then warn("[NossxHub] callback error:", err) end
		end
	end

	-- ===== Public API =====
	function Window:CreateWeapon(opts)
		opts = opts or {}
		local item = {Kind = "Weapon", Name = tostring(opts.Name or "Weapon"), Id = tostring(opts.Id or ""), Color = opts.Color or PURPLE, Model = opts.Model, Callback = opts.Callback, Options = opts}
		local tile = newTile(weaponPage, item, "weapon")
		local tvp = make("ViewportFrame", {Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1, Ambient = Color3.fromRGB(170, 170, 170), LightColor = Color3.new(1, 1, 1), LightDirection = Vector3.new(-1, -1, -1), Active = false}, tile)
		local h = buildWeapon(item)
		h.Parent = tvp
		fitCamera(h, tvp)
		h:PivotTo(h.WorldPivot * CFrame.Angles(0, math.rad(-25), 0))
		local function select()
			Window.Equipped.Weapon = item
			mark("weapon", item)
			refreshPreview()
			showToast("Skin dipakai: " .. item.Name)
			safe(item.Callback, item)
		end
		tile.MouseButton1Click:Connect(select)
		if not previewWeapon then previewWeapon = item; refreshPreview() end
		return {Item = item, Select = select}
	end

	function Window:CreateSound(opts)
		opts = opts or {}
		local item = {Kind = "Sound", Name = tostring(opts.Name or "Sound"), Id = tostring(opts.Id or ""), Volume = opts.Volume or 1, Color = opts.Color or PURPLE, Callback = opts.Callback, Options = opts}
		local tile = newTile(soundPage, item, "sound")
		label({Text = "SFX", Font = Enum.Font.GothamBlack, TextSize = 22, TextColor3 = item.Color, Position = UDim2.new(0, 0, 0, 8), Size = UDim2.new(1, 0, 0, 28)}, tile)
		label({Text = item.Name, Font = Enum.Font.GothamBold, TextSize = 12, Position = UDim2.new(0, 4, 0, 42), Size = UDim2.new(1, -8, 0, 16)}, tile)
		label({Text = "ID " .. item.Id, TextSize = 11, TextColor3 = MUTED, Position = UDim2.new(0, 4, 0, 58), Size = UDim2.new(1, -8, 0, 14), TextTruncate = Enum.TextTruncate.AtEnd}, tile)
		local function select()
			Window.Equipped.Sound = item
			mark("sound", item)
			refreshPreview()
			pulse()
			if opts.Preview ~= false and item.Id ~= "" then
				local s = make("Sound", {SoundId = soundId(item.Id), Volume = item.Volume}, SoundService)
				s:Play()
				Debris:AddItem(s, 6)
			end
			showToast("Sound dipakai: " .. item.Name)
			safe(item.Callback, item)
		end
		tile.MouseButton1Click:Connect(select)
		return {Item = item, Select = select}
	end

	function Window:CreateToggle(opts)
		opts = opts or {}
		if not miscPage then
			miscPage = addTab("misc", "Misc", "list")
		end
		local state = opts.Default == true
		local row = make("Frame", {Size = UDim2.new(1, -4, 0, 40), BackgroundColor3 = Color3.fromRGB(20, 15, 34)}, miscPage)
		round(row, 12); outline(row, Color3.new(1, 1, 1), .85)
		label({Text = tostring(opts.Name or "Toggle"), TextSize = 14, Position = UDim2.fromOffset(14, 0), Size = UDim2.new(1, -80, 1, 0), TextXAlignment = Enum.TextXAlignment.Left}, row)
		local sw = make("TextButton", {Text = "", AutoButtonColor = false, Size = UDim2.fromOffset(42, 22), AnchorPoint = Vector2.new(1, .5), Position = UDim2.new(1, -12, .5, 0), BackgroundColor3 = Color3.fromRGB(50, 44, 70)}, row)
		round(sw, 11)
		local knob = make("Frame", {Size = UDim2.fromOffset(16, 16), Position = UDim2.fromOffset(3, 3), BackgroundColor3 = Color3.new(1, 1, 1)}, sw)
		round(knob, 8)
		local function set(v, silent)
			state = v
			TS:Create(sw, TweenInfo.new(.2), {BackgroundColor3 = v and PURPLE or Color3.fromRGB(50, 44, 70)}):Play()
			TS:Create(knob, TweenInfo.new(.2, Enum.EasingStyle.Quad), {Position = v and UDim2.fromOffset(23, 3) or UDim2.fromOffset(3, 3)}):Play()
			if not silent then safe(opts.Callback, v) end
		end
		set(state, true)
		sw.MouseButton1Click:Connect(function() set(not state) end)
		return {Set = function(_, v) set(v) end, Get = function() return state end}
	end

	function Window:Destroy()
		for _, c in ipairs(conns) do c:Disconnect() end
		if gui.Parent then gui:Destroy() end
	end

	-- ===== Dynamic Island =====
	local island = make("Frame", {Size = UDim2.fromOffset(150, 38), AnchorPoint = Vector2.new(.5, 0), Position = UDim2.new(.5, 0, 0, 14), BackgroundColor3 = Color3.fromRGB(9, 6, 15), Visible = false, Active = true}, gui)
	round(island, 19); outline(island, PURPLE, 0, 1.5)
	local islandScale = make("UIScale", {Scale = .3}, island)
	local dot = make("Frame", {Size = UDim2.fromOffset(8, 8), Position = UDim2.new(0, 16, .5, -4), BackgroundColor3 = PURPLE, BorderSizePixel = 0}, island)
	round(dot, 4)
	label({Text = cfg.IslandText or "Weapon Skin", Font = Enum.Font.GothamBold, TextSize = 14, Position = UDim2.fromOffset(32, 0), Size = UDim2.new(1, -40, 1, 0)}, island)

	local minimized = false
	local tInfo = TweenInfo.new(.45, Enum.EasingStyle.Quint, Enum.EasingDirection.Out)
	local function islandCenter()
		local p, s = island.AbsolutePosition, island.AbsoluteSize
		return UDim2.fromOffset(p.X + s.X / 2, p.Y + s.Y / 2)
	end
	local function minimize()
		if minimized then return end
		minimized = true
		island.Visible = true
		TS:Create(islandScale, TweenInfo.new(.45, Enum.EasingStyle.Back, Enum.EasingDirection.Out), {Scale = 1}):Play()
		TS:Create(main, tInfo, {Position = islandCenter()}):Play()
		local t = TS:Create(mainScale, tInfo, {Scale = .04})
		t:Play()
		t.Completed:Once(function() if minimized then main.Visible = false end end)
	end
	local function restore()
		if not minimized then return end
		minimized = false
		main.Visible = true
		TS:Create(main, tInfo, {Position = UDim2.fromScale(.5, .5)}):Play()
		TS:Create(mainScale, tInfo, {Scale = baseScale}):Play()
		local t = TS:Create(islandScale, TweenInfo.new(.3, Enum.EasingStyle.Quad, Enum.EasingDirection.In), {Scale = .3})
		t:Play()
		t.Completed:Once(function() if not minimized then island.Visible = false end end)
	end
	btnMin.MouseButton1Click:Connect(minimize)
	btnX.MouseButton1Click:Connect(function()
		TS:Create(islandScale, TweenInfo.new(.2), {Scale = 0}):Play()
		local t = TS:Create(mainScale, TweenInfo.new(.25, Enum.EasingStyle.Quad, Enum.EasingDirection.In), {Scale = 0})
		t:Play(); t.Completed:Wait()
		Window:Destroy()
	end)

	local idrag, imoved, startMouse, startPos
	island.InputBegan:Connect(function(i)
		if i.UserInputType == Enum.UserInputType.MouseButton1 or i.UserInputType == Enum.UserInputType.Touch then
			idrag, imoved = true, false
			startMouse, startPos = i.Position, island.Position
			i.Changed:Connect(function()
				if i.UserInputState == Enum.UserInputState.End then
					idrag = false
					if not imoved then restore() end
				end
			end)
		end
	end)
	connect(UIS.InputChanged, function(i)
		if idrag and (i.UserInputType == Enum.UserInputType.MouseMovement or i.UserInputType == Enum.UserInputType.Touch) then
			local d = i.Position - startMouse
			if d.Magnitude > 5 then imoved = true end
			if imoved then island.Position = UDim2.new(startPos.X.Scale, startPos.X.Offset + d.X, startPos.Y.Scale, startPos.Y.Offset + d.Y) end
		end
	end)
	connect(gui:GetPropertyChangedSignal("AbsoluteSize"), function()
		baseScale = fitScale()
		if not minimized then mainScale.Scale = baseScale end
	end)

	showTab("weapon")
	return Window
end

return Library
