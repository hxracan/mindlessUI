local function demo(Mindless)
	local pink = Color3.fromRGB(255, 123, 161)
	local smoke = Color3.fromRGB(15, 16, 22)
	local app = Mindless.new({
		Title = "mindless",
		Accent = pink,
		Surface = smoke,
		Opacity = 0.48,
		Icon = "",
		UnlockMouse = true,
		Intro = true,
		LoadingSound = "",
	})
	local lighting = game:GetService("Lighting")
	local function style(k, divisor)
		return function(v)
			app:Style(k, if divisor then v / divisor else v)
		end
	end

	local home = app:Tab("home", 3)
	local world = app:Tab("visuals", 1)
	world:Section("lighting", 1)
	local shadows = world:Toggle("shadows", lighting.GlobalShadows, function(v)
		lighting.GlobalShadows = v
	end)
	local bloom = app:Own(Instance.new("BloomEffect"))
	bloom.Enabled = false
	bloom.Intensity = 0.32
	bloom.Size = 24
	bloom.Parent = lighting
	local glow = world:Toggle("bloom", false, function(v)
		bloom.Enabled = v
	end)
	local hour = world:Slider("time of day", 0, 23, math.floor(lighting.ClockTime), function(n)
		lighting.ClockTime = n
	end)
	local light = world:Slider("brightness", 0, 10, math.clamp(math.round(lighting.Brightness), 0, 10), function(n)
		lighting.Brightness = n
	end)
	world:Section("presets", 2)
	world:Button("golden hour", function()
		shadows.Set(true)
		glow.Set(true)
		hour.Set(17)
		light.Set(3)
	end)
	world:Button("reset lighting", function()
		for _, c in { shadows, glow, hour, light } do
			c.Set(c.initial)
		end
	end)

	local lens = app:Tab("camera", 5)
	lens:SingleColumn(true)
	local cam = workspace.CurrentCamera
	local fov = lens:Slider(
		"field of view",
		40,
		100,
		math.clamp(math.round(if cam then cam.FieldOfView else 70), 40, 100),
		function(n)
			if workspace.CurrentCamera then
				workspace.CurrentCamera.FieldOfView = n
			end
		end
	)
	lens:Choice({ "close", "classic", "wide" }, function(i)
		fov.Set(({ 50, 70, 90 })[i])
	end)
	lens:Button("reset lens", function()
		fov.Set(fov.initial)
	end)

	local effects = app:Tab("effects", 4)
	local film = app:Own(Instance.new("ColorCorrectionEffect"))
	film.Enabled = false
	film.Parent = lighting
	effects:Section("film", 1)
	effects:Toggle("color grading", false, function(v)
		film.Enabled = v
	end)
	effects:Slider("saturation", -100, 100, 0, function(n)
		film.Saturation = n / 100
	end)
	effects:Slider("contrast", -60, 60, 0, function(n)
		film.Contrast = n / 100
	end)
	effects:Section("bloom", 2)
	effects:Slider("bloom strength", 0, 100, 32, function(n)
		bloom.Intensity = n / 100
	end)
	effects:Slider("bloom radius", 0, 56, 24, function(n)
		bloom.Size = n
	end)

	local settings = app:Tab("ui settings", 7)
	local colors = app:Tab("themes", 2)
	settings:Section("glass", 1)
	settings:Slider("transparency", 0, 95, 52, function(n)
		app:SetOpacity(1 - n / 100)
	end)
	settings:Slider("row shade", 5, 100, 22, style("shade", 100))
	settings:Button("edit colors", function()
		colors:Open()
	end)
	settings:Slider("blur", 0, 22, 5, style("blur"))
	settings:Slider("outline", 0, 100, 36, style("outline", 100))
	settings:Section("layout", 1)
	settings:Slider("roundness", 0, 20, 6, style("radius"))
	settings:Slider("spacing", 0, 14, 2, style("spacing"))
	settings:Toggle("roomy rows", game:GetService("UserInputService").TouchEnabled, style("roomy"))
	settings:Section("feedback", 2)
	settings:Toggle("animations", true, function(v)
		app:SetMotion(v)
	end)
	settings:Slider("animation speed", 40, 200, 100, style("speed", 100))
	settings:Toggle("click sounds", true, style("sound"))
	settings:Slider("volume", 0, 100, 22, style("volume", 100))
	settings:Section("window", 2)
	settings:Button("reset style", function()
		app:ResetStyle()
	end)
	settings:Button("reset window", function()
		app:Reset()
	end)
	settings:Button("minimize", function()
		app:Minimize(true)
	end)

	local function tint(c)
		app:SetAccent(c)
	end
	local function background(c)
		app:SetSurface(c)
	end
	colors:Section("accent color", 1)
	local accent = colors:Color("accent", pink, tint, tint)
	colors:Section("panel color", 2)
	local surface = colors:Color("surface", smoke, background, background)
	colors:Section("presets", 1)
	for _, preset in
		{
			{ "rose", "ff7ba1", "0f1016" },
			{ "ice", "7cdcff", "0b1720" },
			{ "mint", "67f1c0", "10201d" },
			{ "violet", "b39cff", "141026" },
			{ "mono", "e6e8ed", "111214" },
		}
	do
		colors:Button(preset[1], function()
			accent.Set(preset[2])
			surface.Set(preset[3])
		end)
	end
	local channels = app:Tab("channels", 6)
	for bank = 1, 4 do
		channels:Section("bank " .. bank, (bank - 1) % 2 + 1)
		local switches, levels = {}, {}
		local meter = channels:Status("")
		local function render()
			local total, count = 0, 0
			for i = 1, 8 do
				if switches[i] then
					count += 1
					total += levels[i]
				end
			end
			meter.Text = string.format("%d active   ·   mix %d%%", count, math.round(total / 8))
		end
		for i = 1, 8 do
			local id = (bank - 1) * 8 + i
			local suffix = string.format("%02d", id)
			switches[i] = id % 3 ~= 0
			levels[i] = (id * 37) % 101
			channels:Toggle("channel " .. suffix, switches[i], function(on)
				switches[i] = on
				render()
			end)
			channels:Slider("level " .. suffix, 0, 100, levels[i], function(n)
				levels[i] = n
				render()
			end)
		end
		render()
	end
	local profiles = app:Tab("profiles", 8)
	app:Profiles(profiles)
	home:Section("status bar", 1)
	home:Toggle("fps and ping", false, function(on)
		app:HUD("enabled", on)
	end)
	home:Toggle("show clock", false, function(on)
		app:HUD("clock", on)
	end)
	home:Slider("bar opacity", 15, 100, 78, function(n)
		app:HUD("opacity", n / 100)
	end)
	home:Section("scene", 1)
	for _, v in { { "morning", 8, 2, 70 }, { "sunset", 17, 3, 75 }, { "midnight", 0, 1, 65 } } do
		home:Button(v[1], function()
			hour.Set(v[2])
			light.Set(v[3])
			fov.Set(v[4])
		end)
	end
	home:Button("restore scene", function()
		hour.Set(hour.initial)
		light.Set(light.initial)
		fov.Set(fov.initial)
	end)
	home:Section("quick access", 2)
	home:Button("find a setting", function()
		app:Find()
	end)
	home:Button("saved profiles", function()
		profiles:Open()
	end)
	home:Button("edit colors", function()
		colors:Open()
	end)
	home:Button("ui settings", function()
		settings:Open()
	end)
	home:Section("window", 2)
	home:Button("recenter", function()
		app:Reset()
	end)
	home:Button("replay intro", function()
		app:Intro()
	end)
	home:Button("minimize", function()
		app:Minimize(true)
	end)
	return app
end

local Input = game:GetService("UserInputService")
local Players = game:GetService("Players")
local Mindless = {}
local brain64, iconPaths
local px, rgb = UDim2.fromOffset, Color3.fromRGB
local white, muted = rgb(251, 246, 249), rgb(207, 200, 216)
local function make(class, parent, props)
	local o = Instance.new(class)
	for key, value in props do
		o[key] = value
	end
	o.Parent = parent
	return o
end
local function box(parent, radius, z)
	local o = make("Frame", parent, { BackgroundTransparency = 1, BorderSizePixel = 0, ZIndex = z or 1 })
	if radius then
		make("UICorner", o, { CornerRadius = UDim.new(0, radius) })
	end
	return o
end
local function label(parent, text, size, bold)
	return make("TextLabel", parent, {
		Text = text,
		TextSize = size,
		TextColor3 = white,
		BackgroundTransparency = 1,
		Font = if bold then Enum.Font.GothamBold else Enum.Font.GothamMedium,
		TextXAlignment = Enum.TextXAlignment.Left,
		TextTruncate = Enum.TextTruncate.AtEnd,
		TextStrokeColor3 = rgb(0, 0, 0),
		TextStrokeTransparency = 0.63,
		Size = UDim2.fromScale(1, 1),
	})
end
local function place(o, x, y, w, h)
	o.Position = px(x, y)
	o.Size = px(w, h)
end
local function dot(parent, size)
	local d = box(parent, 99, 3)
	d.BackgroundTransparency = 0
	d.Size = px(size, size)
	d.AnchorPoint = Vector2.new(0.5, 0.5)
	return d
end

function Mindless.new(options)
	local opt = options or {}
	local gui = make("ScreenGui", opt.Parent or Players.LocalPlayer:WaitForChild("PlayerGui"), {
		Name = "Mindless",
		ResetOnSpawn = false,
		ScreenInsets = Enum.ScreenInsets.CoreUISafeInsets,
		DisplayOrder = opt.DisplayOrder or 1000000,
		ZIndexBehavior = Enum.ZIndexBehavior.Sibling,
	})
	local root = box(gui)
	root.Size = UDim2.fromScale(1, 1)
	local ui, items, skins, connections = {}, {}, {}, {}
	local accent = opt.Accent or rgb(255, 111, 144)
	local opacity = math.clamp(opt.Opacity or 0.35, 0.05, 1)
	local surface = opt.Surface or rgb(15, 16, 22)
	local gesture, hidden, dead
	local function link(signal, fn)
		table.insert(connections, signal:Connect(fn))
	end
	local run = game:GetService("RunService")
	local layerParent = gui.Parent
	local watched = {}
	local mouseState
	local renderName = "mindless-" .. game:GetService("HttpService"):GenerateGUID(false)
	local modal = make("TextButton", root, {
		Name = "focus",
		Size = UDim2.fromScale(1, 1),
		Text = "",
		Modal = opt.UnlockMouse ~= false,
		Active = true,
		Selectable = false,
		AutoButtonColor = false,
		BackgroundColor3 = rgb(7, 8, 14),
		BackgroundTransparency = 0.94,
		ZIndex = 1,
	})
	local function front()
		if dead then
			return
		end
		local order = opt.DisplayOrder or 1000000
		for other in watched do
			if other.Enabled then
				order = math.max(order, other.DisplayOrder + 1)
			end
		end
		gui.DisplayOrder = math.min(2147483647, order)
	end
	local function watch(other)
		if other == gui or not other:IsA("ScreenGui") or watched[other] then
			return
		end
		if other:GetAttribute("MindlessWindow") == true then
			return
		end
		watched[other] = {
			other:GetPropertyChangedSignal("DisplayOrder"):Connect(front),
			other:GetPropertyChangedSignal("Enabled"):Connect(front),
		}
		front()
	end
	local function unwatch(other)
		if watched[other] then
			for _, c in watched[other] do
				c:Disconnect()
			end
			watched[other] = nil
		end
	end
	local function updateMouse()
		if dead or not mouseState then
			return
		end
		if Input.MouseBehavior ~= Enum.MouseBehavior.Default then
			Input.MouseBehavior = Enum.MouseBehavior.Default
		end
		if not Input.MouseIconEnabled then
			Input.MouseIconEnabled = true
		end
	end
	local function focus()
		local open = gui.Enabled and not hidden and not dead
		if not dead then
			modal.Visible = open
		end
		if open and Input.MouseEnabled and opt.UnlockMouse ~= false and not mouseState then
			mouseState = { behavior = Input.MouseBehavior, icon = Input.MouseIconEnabled }
			updateMouse()
			run:BindToRenderStep(renderName, Enum.RenderPriority.Last.Value, updateMouse)
		elseif not open and mouseState then
			run:UnbindFromRenderStep(renderName)
			Input.MouseBehavior = mouseState.behavior
			Input.MouseIconEnabled = mouseState.icon
			mouseState = nil
		end
	end
	gui:SetAttribute("MindlessWindow", true)
	link(layerParent.ChildAdded, watch)
	link(layerParent.ChildRemoved, unwatch)
	for _, other in layerParent:GetChildren() do
		watch(other)
	end
	front()

	local function skin(fn)
		table.insert(skins, fn)
		fn()
	end
	local function refresh()
		for _, fn in skins do
			fn()
		end
	end
	function ui:SetAccent(color)
		accent = color
		refresh()
	end
	function ui:SetOpacity(n)
		opacity = math.clamp(n, 0.05, 1)
		refresh()
	end
	function ui:SetSurface(color)
		surface = color
		refresh()
	end
	local function point(input)
		return Vector2.new(input.Position.X, input.Position.Y)
	end
	local function capture(o, start)
		o.Active = true
		link(o.InputBegan, function(input)
			local touch = input.UserInputType == Enum.UserInputType.Touch
			if gesture or (not touch and input.UserInputType ~= Enum.UserInputType.MouseButton1) then
				return
			end
			local origin = point(input)
			local move, finish = start(origin)
			if not move then
				return
			end
			gesture = { input = input, touch = touch, origin = origin, move = move, finish = finish }
		end)
	end
	local function finish(cancel)
		local g = gesture
		gesture = nil
		if g and g.finish then
			g.finish(cancel)
		end
	end
	link(Input.InputChanged, function(input)
		local g = gesture
		if
			g
			and (
				(g.touch and g.input == input)
				or (not g.touch and input.UserInputType == Enum.UserInputType.MouseMovement)
			)
		then
			g.move(point(input) - g.origin, point(input))
		end
	end)
	link(Input.InputEnded, function(input)
		local g = gesture
		if g and (input == g.input or (not g.touch and input.UserInputType == Enum.UserInputType.MouseButton1)) then
			finish(input.UserInputState == Enum.UserInputState.Cancel)
		end
	end)
	link(Input.WindowFocusReleased, function()
		finish(true)
	end)
	local settings = { sound = true, volume = 0.22, pitch = 1, speed = 1 }
	local clips = {}
	local function sound(which)
		if not settings.sound or settings.volume == 0 then
			return
		end
		local clip = clips[which]
		if not clip then
			clip = make(
				"Sound",
				gui,
				{ Name = which, SoundId = (opt.Sounds or {})[which] or "rbxasset://sounds/volume_slider.ogg" }
			)
			clips[which] = clip
		end
		clip.Volume = settings.volume * (if which == "tick" then 0.22 else 0.55)
		clip.PlaybackSpeed = settings.pitch * ({ tap = 1.5, open = 1.18, tick = 1.9, save = 0.93 })[which]
		clip.TimePosition = 0
		clip:Play()
	end
	local function pictogram(parent, index, centered)
		local icon = box(parent, nil, 3)
		icon.Name = "lucide"
		icon.Size = px(24, 24)
		icon.Position = if centered then UDim2.new(0.5, -12, 0.5, -12) else UDim2.new(0, 13, 0.5, -12)
		local function segment(x, y, u, v)
			local dx, dy = u - x, v - y
			local len = math.sqrt(dx * dx + dy * dy)
			if len < 0.01 then
				return
			end
			local part = box(icon, 1, 1)
			part.AnchorPoint = Vector2.new(0.5, 0.5)
			part.Position = px((x + u) / 2, (y + v) / 2)
			part.Size = px(len + 1.5, 2)
			part.Rotation = math.deg(math.atan2(dy, dx))
			part.BackgroundColor3 = white
			part.BackgroundTransparency = 0
		end
		for _, path in iconPaths[index] or iconPaths[1] do
			for i = 1, #path - 6, 6 do
				local ax, ay = path[i], path[i + 1]
				local bx, by = path[i + 6], path[i + 7]
				local x1, y1 = ax + path[i + 4], ay + path[i + 5]
				local x2, y2 = bx + path[i + 8], by + path[i + 9]
				local curved = x1 ~= ax or y1 ~= ay or x2 ~= bx or y2 ~= by
				local steps = if curved
					then math.clamp(math.ceil((math.abs(bx - ax) + math.abs(by - ay)) * 0.48), 3, 10)
					else 1
				local x0, y0 = ax, ay
				for k = 1, steps do
					local t = k / steps
					local a = 1 - t
					local u = a ^ 3 * ax + 3 * a * a * t * x1 + 3 * a * t * t * x2 + t ^ 3 * bx
					local v = a ^ 3 * ay + 3 * a * a * t * y1 + 3 * a * t * t * y2 + t ^ 3 * by
					segment(x0, y0, u, v)
					x0, y0 = u, v
				end
			end
		end
		return icon
	end

	local image
	if not opt.Icon or opt.Icon == "" then
		pcall(function()
			local buf = game:GetService("EncodingService"):Base64Decode(buffer.fromstring(brain64))
			local size = Vector2.new(96, 96)
			local img = game:GetService("AssetService"):CreateEditableImage({ Size = size })
			if img then
				img:WritePixelsBuffer(Vector2.zero, size, buf)
				image = img
			end
		end)
	end

	local function tap(o, fn)
		capture(o, function()
			local moved = false
			return function(d)
				moved = moved or d.Magnitude > 9
			end, function(cancel)
				if not cancel and not moved then
					sound("tap")
					fn()
				end
			end
		end)
	end
	local Tween = game:GetService("TweenService")
	local motion = opt.Motion ~= false
	local function animate(o, goals, duration, spring)
		if not motion then
			for k, v in goals do
				o[k] = v
			end
			return
		end
		Tween:Create(
			o,
			TweenInfo.new(
				(duration or 0.2) / settings.speed,
				if spring then Enum.EasingStyle.Back else Enum.EasingStyle.Quart,
				Enum.EasingDirection.Out
			),
			goals
		):Play()
	end
	function ui:SetMotion(on)
		motion = on
	end
	local function logo(parent, size)
		local holder = box(parent, nil, 3)
		holder.Size = px(size, size)
		if opt.Icon and opt.Icon ~= "" then
			make("ImageLabel", holder, {
				Size = UDim2.fromScale(1, 1),
				Image = opt.Icon,
				BackgroundTransparency = 1,
				ScaleType = Enum.ScaleType.Fit,
			})
		else
			if image then
				make("ImageLabel", holder, {
					Size = UDim2.fromScale(1, 1),
					ImageContent = Content.fromObject(image),
					BackgroundTransparency = 1,
				})
				return holder
			end
			local data = [=[................................................
................................................
................................................
....................ppppp.......................
..................pppppppp.ppppp................
................pppppppppppppppppp..............
................ppppppppppppppppppp.............
..........pppppppppppppdpppppppppppp............
.........ppppppppppppppdpp.ppppppppp............
.......pppppppppppppppdppp.pppppppppp...........
.......ppppppppppdddppdpp.ppppppppppp...........
......pppppppppppppdpdpp.ppppppppppppppp........
.....pppppppppppppppdpp.pppppppppppp.ppppp......
.....ppppppppppppppppp.pppppppppppp.ppppppp.....
...........pppppppppp.ppppppppppp..pppppppp.....
.....pppppp.ppppppppppppppppppp.pppppppppppp....
....pppppppp.ppppppp.ppppppppp.ppppppppppppp....
...ppppppppp.ppppppp.ppppppppp.pppppppppdppp....
..pppppdppdp.ppppppp.ppppppppppppppppdddpppp....
..ppppdpppppppppppppp.pppppppppppppppdpppppp....
..ppppdpppppppppppppppppppppp..pppppppppppppp...
.pppppddpppppppppppppppppppp.ppppppppppppp.ppp..
.ppppppdppppppppppppppppppp.ppppp.pppppp..pppp..
.pppppppppppppppp..pppppp...p...ppp.....pppppp..
.pppppppppppp...ppp.........ppppppppppppppppppp.
..pppppppppp.ppppppppppppppppppppppppppppppppp..
..ppppppppp.pppppppppppppppppppppppppppppppppp..
...ppppppp.ppppppppppppppppppppppppppppppppppp..
.....ppppppppppppppppppppppppppppppppppppppp....
......pppppppppppppppppppppppppdddppddddppp.....
......ppp.pppppppppppppppppppdddddddddddppp.....
......pp...pppppppppppppdpppddddddddddddppp.....
......pp....ppppp...pppdddddddddddddddddppp.....
.....ppp....pppp....pp...dddddddddddddd.ppp.....
.....ppp....ppp.....pp...ddddddddddddd..ppp.....
......pp....ppp.....ppp...dddddddddd....ppp.....
............ppp.....ppp.....ddd.................
............ppp.....pp......ddd.................
............ppp..............pd.................
...........pppp.............dpp.................
...........pppp.............ppp.................
............ppp...p.........ppp.................
.................pp..........pp.................
.................ppp....p.......................
.................pp.....p.......................
........................p.......................
................................................
................................................]=]
			local parts = {}
			local y = 0
			for line in data:gmatch("[^\n]+") do
				local i = 1
				while i <= 48 do
					local c = line:sub(i, i)
					local j = i + 1
					while j <= 48 and line:sub(j, j) == c do
						j += 1
					end
					if c ~= "." then
						local piece = box(holder)
						piece.BackgroundTransparency = 0
						local left, right = math.round((i - 1) * size / 48), math.round((j - 1) * size / 48)
						local a, b = math.round(y * size / 48), math.round((y + 1) * size / 48)
						place(piece, left, a, right - left, b - a)
						parts[piece] = c
					end
					i = j
				end
				y += 1
			end
			local last
			skin(function()
				if last == accent then
					return
				end
				last = accent
				local shadow = accent:Lerp(rgb(65, 13, 39), 0.37)
				for p, c in parts do
					p.BackgroundColor3 = if c == "d" then shadow else accent
				end
			end)
		end
		return holder
	end

	local function center(o)
		o.TextXAlignment = Enum.TextXAlignment.Center
		return o
	end
	local meter = box(root, 16, 2)
	meter.BackgroundTransparency = 0.22
	meter.AnchorPoint = Vector2.new(0.5, 0)
	meter.Position = UDim2.new(0.5, 0, 0, 4)
	meter.Size = px(208, 29)
	meter.Visible = false
	local stats = center(label(meter, "mindless", 12, true))
	local clock = false
	local frames, seconds = 0, 0
	skin(function()
		meter.BackgroundColor3 = surface
	end)
	function ui:HUD(key, v)
		if key == "enabled" then
			meter.Visible = v
		elseif key == "clock" then
			clock = v
		elseif key == "opacity" then
			meter.BackgroundTransparency = 1 - v
		end
	end
	link(run.Heartbeat, function(dt)
		if not meter.Visible or not gui.Enabled then
			return
		end
		frames += 1
		seconds += dt
		if seconds < 0.65 then
			return
		end
		local fps = math.round(frames / seconds)
		local ping = math.round(Players.LocalPlayer:GetNetworkPing() * 1000)
		stats.Text = (if clock then os.date("%H:%M") else "mindless")
			.. "   ·   "
			.. fps
			.. " fps   ·   "
			.. ping
			.. " ms"
		frames, seconds = 0, 0
	end)
	local selected
	local x, y, w, h
	local margin = 8
	local width, height = 574, 406
	local gap, radius, shade = 2, 6, 0.22
	local blur = make("BlurEffect", game:GetService("Lighting"), { Name = "mindless", Size = 5 })
	local window = box(root, 16, 3)
	window.Active = true
	local outline = make("UIStroke", window, { Thickness = 1, Transparency = 0.64, Color = white })
	make("UIGradient", window, { Rotation = 65, Color = ColorSequence.new(white, rgb(163, 164, 188)) })
	local header = box(window)
	header.Active = true
	local badge = logo(header, 31)
	badge.Position = px(13, 10)
	local title = label(header, opt.Title or "mindless", 18, true)
	place(title, 53, 0, 140, 51)
	local close = box(window)
	pictogram(close, 12, true)
	local reopen = box(root, 20, 3)
	reopen.Visible = false
	reopen.Size = px(48, 48)
	reopen.Position = px(10, 10)
	reopen.BackgroundTransparency = 0.22
	local mini = logo(reopen, 34)
	mini.Position = px(7, 7)
	make("UIStroke", reopen, { Color = white, Transparency = 0.6 })
	local function divider()
		local v = box(window)
		v.BackgroundColor3 = white
		v.BackgroundTransparency = 0.83
		return v
	end
	local across, down = divider(), divider()
	local nav = make("ScrollingFrame", window, {
		ScrollBarThickness = 0,
		BorderSizePixel = 0,
		BackgroundTransparency = 1,
		ScrollingDirection = Enum.ScrollingDirection.Y,
	})
	local pageTitle = label(window, "", 17, true)
	local grab = box(window, nil, 5)
	for i = 1, 2 do
		local mark = box(grab, 2)
		mark.BackgroundColor3 = white
		mark.BackgroundTransparency = 0.48
		mark.Rotation = -45
		place(mark, 9 + i * 5, 18 + i * 3, 16 - i * 4, 2)
	end
	local function sync()
		window.BackgroundColor3 = surface
		window.BackgroundTransparency = 1 - opacity
		reopen.BackgroundColor3 = surface
		blur.Enabled = gui.Enabled and not hidden and blur.Size > 0
	end
	skin(sync)
	local search = make("TextBox", window, {
		Text = "",
		PlaceholderText = "filter…",
		ClearTextOnFocus = false,
		TextColor3 = white,
		PlaceholderColor3 = muted,
		TextSize = 13,
		Font = Enum.Font.GothamMedium,
		BackgroundColor3 = rgb(0, 0, 0),
		BackgroundTransparency = 0.65,
		BorderSizePixel = 0,
		ClipsDescendants = true,
	})
	make("UICorner", search, { CornerRadius = UDim.new(0, 12) })
	local empty = center(label(window, "no matching controls", 14, false))
	local spacious = Input.TouchEnabled
	local dock = box(root, 22, 6)
	dock.Active = true
	dock.BackgroundTransparency = 0.11
	make("UIStroke", dock, { Color = white, Transparency = 0.77 })
	nav.Parent = dock
	nav.ScrollingDirection = Enum.ScrollingDirection.X
	skin(function()
		dock.BackgroundColor3 = surface
	end)
	local function arrange(t)
		local query = search.Text:lower()
		local dual = w >= 492 and not t.single
		local column = if dual then math.floor((w - 34) / 2) else w - 24
		local levels = { 0, 0 }
		local counts = 0

		for _, r in t.rows do
			local data = t.meta[r]
			local match = query == "" or string.find(data.key, query, 1, true) ~= nil
			if data.heading then
				r.Visible = query == ""
			else
				r.Visible = match and (query ~= "" or not data.section or not data.section.folded)
				if r.Visible then
					counts += 1
					if data.section then
						data.section.row.Visible = true
					end
				end
			end
		end
		local slot = 1
		local seen = 0
		for _, r in t.rows do
			if not r.Visible then
				continue
			end
			local data = t.meta[r]
			if data.heading then
				slot = if dual then (data.section.side or (if levels[1] <= levels[2] then 1 else 2)) else 1
				data.arrow.Text = if data.section.folded and query == "" then "+" else "−"
			elseif not data.section then
				slot = if dual and seen >= math.ceil(counts / 2) then 2 else 1
			end
			if not data.heading then
				seen += 1
			end
			local rh = if data.compact then (if spacious then 43 else data.compact) else data.height
			if data.heading then
				rh = if spacious then 35 else 25
			end
			place(r, if slot == 1 then 1 else column + 11, levels[slot] + 1, column, rh)
			levels[slot] += rh + gap
		end
		t.body.CanvasSize = px(0, math.max(levels[1], levels[2]) + 9)
		if selected == t then
			empty.Visible = counts == 0 and query ~= ""
			pageTitle.Text = t.name
		end
	end
	local splash
	local introId = 0
	local startup
	local function endIntro()
		if not splash then
			return
		end
		introId += 1
		local overlay = splash
		splash = nil
		if startup then
			startup:Stop()
			startup:Destroy()
			startup = nil
		end
		overlay:Destroy()
		if dead then
			return
		end
		window.Visible = not hidden
		dock.Visible = true
		window.Position = px(x, y + 12)
		animate(window, { Position = px(x, y) }, 0.28, true)
	end
	function ui:Intro()
		if dead or splash or hidden or not gui.Enabled then
			return
		end
		finish(true)
		introId += 1
		local id = introId
		window.Visible = false
		dock.Visible = false
		local cover = make(
			"TextButton",
			root,
			{
				Name = "intro",
				Text = "",
				Active = true,
				Selectable = false,
				AutoButtonColor = false,
				Size = UDim2.fromScale(1, 1),
				ZIndex = 30,
				BackgroundColor3 = rgb(15, 13, 22),
				BackgroundTransparency = 0.055,
				BorderSizePixel = 0,
			}
		)
		splash = cover
		task.delay(2, function()
			if introId == id then
				endIntro()
			end
		end)
		make("UIGradient", cover, { Rotation = 65, Color = ColorSequence.new(white, rgb(130, 123, 159)) })
		local stage = box(cover, nil, 2)
		stage.Size = px(260, 230)
		stage.AnchorPoint = Vector2.new(0.5, 0.5)
		stage.Position = UDim2.fromScale(0.5, 0.5)
		local scale = math.clamp(root.AbsoluteSize.Y / 255, 0.58, 1)
		local zoom = make("UIScale", stage, { Scale = scale * 0.84 })
		animate(zoom, { Scale = scale }, 0.48, true)
		for j = 1, 2 do
			local halo = box(stage, 100)
			halo.AnchorPoint = Vector2.new(0.5, 0.5)
			halo.Position = px(130, 78)
			halo.Size = px(90, 90)
			local line = make("UIStroke", halo, { Thickness = 1, Color = accent, Transparency = 0.67 })
			task.delay(0.12 * j, function()
				if introId ~= id then
					return
				end
				local size = 140 + j * 32
				animate(halo, { Size = px(size, size) }, 1.35)
				animate(line, { Transparency = 1 }, 1.35)
			end)
		end
		local mark = logo(stage, 112)
		mark.Position = px(74, 13)
		mark.Rotation = -7
		animate(mark, { Rotation = 0, Position = px(74, 21) }, 0.53, true)
		local caption = center(label(stage, opt.Title or "mindless", 28, true))
		place(caption, 0, 148, 260, 36)
		local bar = box(stage, 2)
		place(bar, 56, 198, 148, 3)
		bar.BackgroundColor3 = white
		bar.BackgroundTransparency = 0.8
		local fill = box(bar, 2)
		fill.BackgroundTransparency = 0
		fill.BackgroundColor3 = accent
		fill.Size = UDim2.fromScale(0, 1)
		animate(fill, { Size = UDim2.fromScale(1, 1) }, 1.85)
		local skip = center(label(cover, "tap to skip", 12, false))
		skip.TextColor3 = muted
		skip.Position = UDim2.new(0, 0, 1, -29)
		skip.Size = UDim2.new(1, 0, 0, 24)
		for j, offset in { 103, 143, 122 } do
			task.delay(0.27 + j * 0.27, function()
				if introId ~= id then
					return
				end
				local drop = dot(stage, 7)
				drop.BackgroundColor3 = accent
				drop.Position = px(offset, if j == 2 then 111 else 101)
				drop.Size = px(6, 11)
				animate(drop, { Position = px(offset, 143), Size = px(4, 5), BackgroundTransparency = 1 }, 0.53)
			end)
		end
		if settings.sound and opt.LoadingSound ~= false then
			local uri = opt.LoadingSound
			if type(uri) == "string" and uri ~= "" then
				startup = make("Sound", gui, { Name = "startup", SoundId = uri, Volume = 0.45 })
				startup:Play()
			else
				sound("open")
				task.delay(0.58, function()
					if introId == id then
						sound("save")
					end
				end)
			end
		end
		cover.Activated:Connect(endIntro)
	end

	local finder = box(root, 15, 12)
	finder.Visible = false
	finder.Active = true
	finder.BackgroundTransparency = 0.04
	make("UIStroke", finder, { Color = white, Transparency = 0.67 })
	local query = make(
		"TextBox",
		finder,
		{
			Text = "",
			TextSize = 15,
			Font = Enum.Font.GothamMedium,
			PlaceholderText = "find a setting…",
			PlaceholderColor3 = muted,
			ClearTextOnFocus = false,
			TextColor3 = white,
			TextXAlignment = Enum.TextXAlignment.Left,
			BackgroundTransparency = 1,
		}
	)
	query.Position = px(16, 0)
	query.Size = UDim2.new(1, -65, 0, 45)
	local dismiss = center(label(finder, "×", 24, false))
	dismiss.Position = UDim2.new(1, -44, 0, 0)
	dismiss.Size = px(44, 44)
	local resultRows = {}
	local chosen = 1
	local function hideFinder()
		finder.Visible = false
		query:ReleaseFocus()
	end
	local function chooseResult(i)
		local node = resultRows[i]
		if not node or not node.match then
			return
		end
		local match = node.match
		hideFinder()
		search.Text = ""
		if match.data.section then
			match.data.section.folded = false
		end
		match.tab:Open()
		arrange(match.tab)
		local scroll = match.tab.body
		scroll.CanvasPosition = Vector2.new(
			0,
			math.clamp(
				match.row.Position.Y.Offset - 30,
				0,
				math.max(0, scroll.CanvasSize.Y.Offset - scroll.Size.Y.Offset)
			)
		)
		local row = match.row
		local original = row.BackgroundTransparency
		row.BackgroundTransparency = 0.13
		animate(row, { BackgroundTransparency = original }, 0.65)
	end
	local function results()
		local limit = math.clamp(math.floor((root.AbsoluteSize.Y - 70) / 41), 1, 6)
		local needle = query.Text:lower()
		local matches = {}
		for _, tab in items do
			for _, row in tab.rows do
				local data = tab.meta[row]
				if
					not data.heading
					and data.title ~= ""
					and (tab.name:lower() .. " " .. data.key):find(needle, 1, true)
				then
					table.insert(matches, { row = row, tab = tab, data = data })
					if #matches >= limit then
						break
					end
				end
			end
			if #matches >= limit then
				break
			end
		end
		local width = math.min(414, math.max(210, root.AbsoluteSize.X - 20))
		local height = 50 + 41 * math.max(1, #matches)
		finder.Size = px(width, height)
		finder.Position = UDim2.new(0.5, -width / 2, 0.5, -height / 2)
		chosen = math.clamp(chosen, 1, math.max(1, #matches))
		for i, node in resultRows do
			local item = matches[i]
			node.match = item
			node.box.Visible = i <= math.max(1, #matches)
			node.box.BackgroundColor3 = accent
			node.box.BackgroundTransparency = if i == chosen then 0.78 else 1
			node.title.Text = if item then item.data.title else "no results"
			node.path.Text = if item then item.tab.name else ""
		end
	end
	for i = 1, 6 do
		local row = box(finder, 8)
		row.Position = px(7, 44 + (i - 1) * 41)
		row.Size = UDim2.new(1, -14, 0, 39)
		local name = label(row, "", 14, true)
		name.Position = px(9, 0)
		name.Size = UDim2.new(1, -116, 1, 0)
		local path = label(row, "", 12, false)
		path.TextXAlignment = Enum.TextXAlignment.Right
		path.TextColor3 = muted
		path.Position = UDim2.new(1, -104, 0, 0)
		path.Size = px(94, 39)
		resultRows[i] = { box = row, title = name, path = path }
		tap(row, function()
			chooseResult(i)
		end)
	end
	skin(function()
		finder.BackgroundColor3 = surface
	end)
	tap(dismiss, hideFinder)
	link(query:GetPropertyChangedSignal("Text"), function()
		chosen = 1
		results()
	end)
	link(query.FocusLost, function(enter)
		if enter and finder.Visible then
			chooseResult(chosen)
		end
	end)
	function ui:Find()
		if splash then
			endIntro()
		end
		if hidden then
			ui:Minimize(false)
		end
		finder.Visible = true
		query.Text = ""
		chosen = 1
		results()
		query:CaptureFocus()
	end
	local shortcut = make(
		"TextButton",
		dock,
		{ Text = "", BorderSizePixel = 0, AutoButtonColor = false, BackgroundTransparency = 1, Active = true }
	)
	local lens = box(shortcut, 8)
	lens.Position = UDim2.new(0.5, -9, 0.5, -10)
	lens.Size = px(14, 14)
	make("UIStroke", lens, { Thickness = 2, Color = white })
	local handle = box(shortcut, 1)
	handle.BackgroundColor3 = white
	handle.BackgroundTransparency = 0
	handle.Size = px(10, 2)
	handle.Position = UDim2.new(0.5, 2, 0.5, 5)
	handle.Rotation = 45
	link(shortcut.Activated, function()
		ui:Find()
	end)

	local function layout()
		local size = root.AbsoluteSize
		local sw, sh = size.X, size.Y
		if sw < 1 or sh < 1 then
			sw, sh = 900, 600
		end
		local pad = if sw < 500 or sh < 370 then 4 else margin
		local wide = sw >= 650 and sh >= 390
		local dh = if wide then 60 else 46
		local lastW, lastH = w, h
		w = math.min(width, math.max(190, sw - 2 * pad))
		h = math.min(height, math.max(105, sh - dh - 2 * pad - 7))
		x = math.clamp(x or (sw - w) / 2, pad, math.max(pad, sw - w - pad))
		y = math.clamp(y or (sh - h - dh - 7) / 2, pad, math.max(pad, sh - h - dh - pad - 7))
		place(window, x, y, w, h)
		local top = if h < 270 then 38 else 45
		local filter = math.min(144, math.floor(w * 0.32))
		place(header, 0, 0, w - filter - 50, top)
		place(search, w - filter - 45, (top - 26) / 2, filter, 26)
		place(close, w - 43, 0, 43, top)
		place(badge, 9, (top - 31) / 2, 31, 31)
		title.Visible = w >= 443
		place(title, 46, 0, 98, top)
		place(pageTitle, if title.Visible then 148 else 45, 0, w - filter - (if title.Visible then 200 else 94), top)
		pageTitle.TextSize = 14
		pageTitle.TextColor3 = muted
		place(across, 0, top, w, 1)
		down.Visible = false
		place(empty, 0, top, w, h - top)
		local limit = sw - pad * 2
		local step = if wide
			then math.min(81, math.floor((limit - 57) / math.max(1, #items)))
			else math.min(52, math.floor((limit - 54) / math.max(1, #items)))
		step = math.max(36, step)
		local dw = math.min(limit, #items * step + 54)
		place(dock, (sw - dw) / 2, sh - dh - pad, dw, dh)
		place(nav, 4, 0, dw - 52, dh)
		nav.CanvasSize = px(#items * step, 0)
		place(shortcut, dw - 48, 0, 45, dh)
		if finder.Visible then
			results()
		end
		place(grab, w - 33, h - 33, 33, 33)
		grab.Visible = sw > 440 and sh > 330
		for i, t in items do
			place(t.key, (i - 1) * step + 1, 3, step - 2, dh - 6)
			t.text.Visible = wide
			place(t.text, 0, 31, step - 2, 20)
			t.icon.Position = if wide then UDim2.new(0.5, -12, 0, 5) else UDim2.new(0.5, -12, 0.5, -12)
			place(t.body, 8, top + 4, w - 13, h - top - 12)
			if lastW ~= w or lastH ~= h or t == selected then
				arrange(t)
			end
		end
	end
	link(search:GetPropertyChangedSignal("Text"), function()
		if selected then
			selected.body.CanvasPosition = Vector2.new(0, 0)
			arrange(selected)
		end
	end)

	local function move(handle, resizing)
		capture(handle, function()
			local a, b, c, d = x, y, w, h
			local originalW, originalH = width, height
			return function(delta)
				if resizing then
					width = math.clamp(c + delta.X, 375, 860)
					height = math.clamp(d + delta.Y, 264, 720)
				else
					x, y = a + delta.X, b + delta.Y
				end
				layout()
			end, function(cancel)
				if cancel then
					x, y, width, height = a, b, originalW, originalH
					layout()
				end
			end
		end)
	end
	move(header, false)
	move(grab, true)
	function ui:Reset()
		width, height = 574, 406
		x, y = nil, nil
		layout()
	end
	function ui:Style(k, v)
		if k == "roomy" then
			spacious = v
			if selected then
				arrange(selected)
			end
		elseif k == "radius" then
			radius = v
		elseif k == "spacing" then
			gap = v
			layout()
		elseif k == "blur" then
			blur.Size = v
		elseif k == "shade" then
			shade = v
		elseif k == "outline" then
			outline.Transparency = 1 - v
		elseif settings[k] ~= nil then
			settings[k] = v
		end
		refresh()
	end
	function ui:Minimize(value)
		finish(true)
		endIntro()
		hideFinder()
		hidden = value
		focus()
		window.Visible = not value
		dock.Visible = true
		reopen.Visible = value
		if not value then
			window.Position = px(x, y + 8)
			animate(window, { Position = px(x, y) }, 0.23)
		end
		sync()
	end
	tap(close, function()
		ui:Minimize(true)
	end)
	tap(reopen, function()
		ui:Minimize(false)
	end)
	link(Input.InputBegan, function(input, processed)
		if not gui.Enabled or gesture then
			return
		end
		if finder.Visible then
			if input.KeyCode == Enum.KeyCode.Escape then
				hideFinder()
			elseif input.KeyCode == Enum.KeyCode.Down then
				chosen += 1
				results()
			elseif input.KeyCode == Enum.KeyCode.Up then
				chosen -= 1
				results()
			end
			return
		end
		if
			input.KeyCode == Enum.KeyCode.K
			and (Input:IsKeyDown(Enum.KeyCode.LeftControl) or Input:IsKeyDown(Enum.KeyCode.RightControl))
		then
			ui:Find()
			return
		end
		if input.KeyCode == Enum.KeyCode.RightShift and not Input:GetFocusedTextBox() then
			ui:Minimize(not hidden)
		end
	end)
	link(root:GetPropertyChangedSignal("AbsoluteSize"), function()
		finish(true)
		x, y = nil, nil
		layout()
	end)
	link(gui:GetPropertyChangedSignal("Enabled"), function()
		if not gui.Enabled then
			finish(true)
			endIntro()
			hideFinder()
		end
		sync()
		focus()
	end)
	layout()

	local fields = {}
	function ui:ResetStyle()
		for key, c in fields do
			if key:match("^ui settings/") or key:match("^themes/") then
				c.Set(c.initial)
			end
		end
	end
	local json = game:GetService("HttpService")
	local coding = game:GetService("EncodingService")
	local function finite(v)
		return type(v) == "number" and v >= 0 and v <= 1
	end
	function ui:Export()
		local values, positions = {}, {}
		for k, control in fields do
			values[k] = control.Get()
		end
		return json:JSONEncode({ version = 1, values = values, positions = positions })
	end
	function ui:Import(raw)
		if type(raw) ~= "string" or #raw > 8192 then
			return false
		end
		local ok, data = pcall(function()
			return json:JSONDecode(raw)
		end)
		if
			not ok
			or type(data) ~= "table"
			or data.version ~= 1
			or type(data.values) ~= "table"
			or type(data.positions) ~= "table"
		then
			return false
		end
		for k, control in fields do
			if not control.valid(data.values[k]) then
				return false
			end
		end
		for _, p in data.positions do
			if type(p) ~= "table" or not finite(p[1]) or not finite(p[2]) then
				return false
			end
		end
		finish(true)
		for k, control in fields do
			control.Set(data.values[k])
		end
		return true
	end
	function ui:Profiles(tab)
		tab:SingleColumn(true)
		local slot = 1
		local session = {}
		local busy = false
		local remote = game:GetService("ReplicatedStorage"):FindFirstChild("MindlessProfiles")
		local status = tab:Status(if remote then "cloud · ready" else "session only")
		local function report(msg)
			if not dead then
				status.Text = msg
			end
		end
		local function run(action)
			if busy then
				return
			end
			local id = slot
			local raw = if action == "save" then ui:Export() else nil
			local source = if remote then "cloud" else "session"
			local value
			if remote then
				busy = true
				report("working…")
				local ok, result, detail = pcall(function()
					return remote:InvokeServer(action, id, raw)
				end)
				busy = false
				if dead then
					return
				end
				if not ok or result ~= true then
					report(if detail == "wait" then "wait a moment" else "cloud unavailable")
					return
				end
				value = detail
			else
				if raw then
					session[id] = raw
				end
				value = session[id]
			end
			if action == "load" then
				if not value then
					report("empty slot")
					return
				end
				if not ui:Import(value) then
					report("incompatible config")
					return
				end
			end
			sound("save")
			report(source .. " · " .. (if raw then "saved " else "loaded ") .. id)
		end
		tab:Choice({ "slot 1", "slot 2", "slot 3" }, function(i)
			slot = i
		end)
		tab:Button("save current", function()
			run("save")
		end)
		tab:Button("load slot", function()
			run("load")
		end)
		local code = tab:Input("paste a config code")
		tab:Button("export code", function()
			code.Text = buffer.tostring(coding:Base64Encode(buffer.fromstring(ui:Export())))
			code:CaptureFocus()
			code.CursorPosition = #code.Text + 1
			code.SelectionStart = 1
			report("copy the selected code")
		end)
		tab:Button("import code", function()
			if #code.Text > 12000 then
				report("code too long")
				return
			end
			local ok, raw = pcall(function()
				return buffer.tostring(coding:Base64Decode(buffer.fromstring(code.Text)))
			end)
			if ok and ui:Import(raw) then
				report("config applied")
			else
				report("invalid code")
			end
		end)
		tab:Button("restore defaults", function()
			for _, c in fields do
				c.Set(c.initial)
			end
			ui:Reset()
			report("defaults restored")
		end)
	end

	function ui:Tab(name, index)
		local tab = { name = name, rows = {}, meta = {} }
		table.insert(items, tab)
		local key = make(
			"TextButton",
			nav,
			{ Text = "", Name = name, AutoButtonColor = false, BackgroundTransparency = 1, BorderSizePixel = 0, Active = true }
		)
		make("UICorner", key, { CornerRadius = UDim.new(0, 16) })
		tab.key = key
		local icon = pictogram(key, index or ((#items - 1) % 8 + 1), false)
		tab.icon = icon
		local text = center(label(key, name, 11, true))
		text.Position = px(43, 0)
		text.Size = UDim2.new(1, -46, 1, 0)
		tab.text = text
		local flag = box(key, 2)
		flag.Size = px(3, 14)
		flag.Position = UDim2.new(0, 0, 0.5, -7)
		flag.BackgroundTransparency = 0
		local body = make("ScrollingFrame", window, {
			Visible = false,
			BackgroundTransparency = 1,
			BorderSizePixel = 0,
			ScrollBarThickness = 3,
			ScrollingDirection = Enum.ScrollingDirection.Y,
		})
		tab.body = body
		local lift = make("UIScale", icon, { Scale = 1 })
		local function paint()
			local active = selected == tab
			key.BackgroundColor3 = accent
			key.BackgroundTransparency = if active then 0.77 else 1
			flag.Visible = active
			flag.BackgroundColor3 = accent
			text.TextColor3 = if active then white else muted
			body.ScrollBarImageColor3 = accent
			for _, p in icon:GetChildren() do
				if p:IsA("Frame") then
					p.BackgroundColor3 = if active then accent else white
				end
			end
		end
		tab.paint = paint
		skin(paint)
		link(key.MouseEnter, function()
			animate(lift, { Scale = 1.09 }, 0.2, true)
			if selected ~= tab then
				animate(key, { BackgroundTransparency = 0.9 }, 0.12)
			end
		end)
		link(key.MouseLeave, function()
			animate(lift, { Scale = 1 }, 0.17)
			if selected ~= tab then
				animate(key, { BackgroundTransparency = 1 }, 0.14)
			end
		end)
		function tab:Open()
			if selected == tab then
				return
			end
			local prior = selected
			selected = tab
			if prior then
				prior.body.Visible = false
				prior.paint()
			end
			search.Text = ""
			arrange(tab)
			body.Visible = true
			paint()
			local target = body.Position
			body.Position = px(target.X.Offset + 6, target.Y.Offset)
			animate(body, { Position = target }, 0.19)
		end
		link(key.Activated, function()
			if splash then
				endIntro()
				return
			end
			hideFinder()
			if hidden then
				ui:Minimize(false)
			end
			sound("tap")
			tab:Open()
			if motion then
				lift.Scale = 0.84
				animate(lift, { Scale = 1 }, 0.26, true)
			end
		end)
		layout()
		if not selected then
			tab:Open()
		end
		local group
		local pending = false
		local function dirty()
			if pending then
				return
			end
			pending = true
			task.defer(function()
				pending = false
				if not dead and selected == tab then
					arrange(tab)
				end
			end)
		end
		local function row(text, size, compact)
			local r = box(body, radius)
			table.insert(tab.rows, r)
			tab.meta[r] = {
				title = text,
				height = size,
				compact = compact,
				key = string.lower(text .. " " .. (if group then group.name else "")),
				section = group,
			}
			r.Size = UDim2.new(1, -8, 0, size)
			local edge = make("UIStroke", r, { Thickness = 1, Transparency = 0.89, Color = white })
			local corner = r:FindFirstChildOfClass("UICorner")
			local l = label(r, text, 13, false)
			l.Position = px(9, 0)
			l.Size = UDim2.new(1, -58, 1, 0)
			local over = false
			local function paintRow()
				corner.CornerRadius = UDim.new(0, radius)
				r.BackgroundColor3 = surface:Lerp(white, if over then 0.21 else 0.06)
				r.BackgroundTransparency = 1 - shade
				edge.Color = if over then accent else white
				edge.Transparency = if over then 0.45 else 0.95
			end
			skin(paintRow)
			link(r.MouseEnter, function()
				over = true
				paintRow()
			end)
			link(r.MouseLeave, function()
				over = false
				paintRow()
			end)
			dirty()
			return r, l
		end

		function tab:Section(text, side)
			assert(side == nil or side == 1 or side == 2, "section side must be 1 or 2")
			local r = box(body)
			local l = center(label(r, text, 12, true))
			l.Position = px(20, 0)
			l.Size = UDim2.new(1, -40, 1, 0)
			local arrow = center(label(r, "−", 14, false))
			arrow.Size = UDim2.new(0, 20, 1, 0)
			arrow.Position = UDim2.new(1, -20, 0, 0)
			local rule = box(r)
			rule.BackgroundTransparency = 0.63
			rule.BackgroundColor3 = white
			rule.Size = UDim2.new(1, 0, 0, 1)
			rule.Position = UDim2.new(0, 0, 1, -1)
			group = { name = text, side = side, row = r, folded = false }
			local section = group
			table.insert(tab.rows, r)
			tab.meta[r] = { height = 25, heading = true, key = text:lower(), section = section, arrow = arrow }
			tap(r, function()
				if search.Text ~= "" then
					search.Text = ""
					section.folded = false
				else
					section.folded = not section.folded
				end
				arrange(tab)
			end)
			dirty()
			return tab
		end
		function tab:SingleColumn(on)
			tab.single = on
			arrange(tab)
		end
		local function bind(text, get, set, valid)
			local key = name .. "/" .. (if group then group.name .. "/" else "") .. text
			assert(not fields[key], "duplicate setting: " .. key)
			local c = { Get = get, Set = set, valid = valid, initial = get() }
			fields[key] = c
			return c
		end
		function tab:Status(text)
			local _, l = row(text, 42)
			l.Size = UDim2.fromScale(1, 1)
			center(l)
			l.TextColor3 = muted
			return l
		end
		function tab:Input(placeholder)
			local r, l = row("", 46)
			l.Visible = false
			return make("TextBox", r, {
				Text = "",
				TextSize = 14,
				Font = Enum.Font.GothamMedium,
				PlaceholderText = placeholder,
				TextColor3 = white,
				PlaceholderColor3 = muted,
				ClearTextOnFocus = false,
				BackgroundTransparency = 1,
				ClipsDescendants = true,
				Position = px(9, 0),
				Size = UDim2.new(1, -18, 1, 0),
			})
		end
		function tab:Choice(options, fn)
			local r, l = row("", 46)
			l.Visible = false
			local selected = 1
			local pills = {}
			local function paint()
				for i, p in pills do
					p.BackgroundColor3 = accent
					p.BackgroundTransparency = if selected == i then 0.76 else 1
					p.TextColor3 = if selected == i then accent else muted
				end
			end
			for i, text in options do
				local b = center(label(r, text, 13, true))
				b.Position = UDim2.new((i - 1) / #options, 3, 0, 3)
				b.Size = UDim2.new(1 / #options, -6, 1, -6)
				make("UICorner", b, { CornerRadius = UDim.new(0, 8) })
				pills[i] = b
				tap(b, function()
					selected = i
					paint()
					fn(i)
				end)
			end
			skin(paint)
		end

		function tab:Button(text, fn)
			local r, l = row(text, 33, 33)
			l.Size = UDim2.new(1, -26, 1, 0)
			center(l)
			l.Font = Enum.Font.GothamBold
			local ink = box(r, 9)
			ink.Size = UDim2.fromScale(1, 1)
			ink.BackgroundTransparency = 0.85
			l.ZIndex = 2
			skin(function()
				ink.BackgroundColor3 = accent
			end)
			tap(r, function()
				ink.BackgroundTransparency = 0.56
				animate(ink, { BackgroundTransparency = 0.85 }, 0.31)
				fn()
			end)
		end
		function tab:Toggle(text, value, fn)
			local r = row(text, 29, 29)
			local track = box(r, 12)
			track.BackgroundTransparency = 0
			track.Position = UDim2.new(1, -41, 0.5, -9)
			track.Size = px(33, 18)
			local knob = dot(track, 12)
			knob.BackgroundColor3 = white
			local function paint(slide)
				local pos = px(if value then 24 else 9, 9)
				local c = if value then accent else rgb(91, 86, 103)
				if slide then
					animate(knob, { Position = pos }, 0.27, true)
					animate(track, { BackgroundColor3 = c }, 0.15)
				else
					track.BackgroundColor3 = c
					knob.Position = pos
				end
			end
			skin(paint)
			local function set(v)
				value = v
				paint(true)
				fn(value)
			end
			tap(r, function()
				set(not value)
			end)
			return bind(
				text,
				function()
					return value
				end,
				set,
				function(v)
					return type(v) == "boolean"
				end
			)
		end
		local function scrub(o, fn, commit)
			capture(o, function(p)
				body.ScrollingEnabled = false
				local function update(pos)
					local d = pos - o.AbsolutePosition
					fn(
						math.clamp(d.X / math.max(1, o.AbsoluteSize.X), 0, 1),
						math.clamp(d.Y / math.max(1, o.AbsoluteSize.Y), 0, 1)
					)
				end
				update(p)
				return function(_, pos)
					update(pos)
				end, function(cancel)
					body.ScrollingEnabled = true
					if commit and not cancel then
						commit()
					end
				end
			end)
		end
		function tab:Slider(text, lo, hi, value, fn)
			assert(hi > lo)
			local r, l = row(text, 33, 33)
			l.Size = UDim2.new(0.5, -11, 1, 0)
			local entry = make("TextBox", r, {
				Size = px(37, 23),
				Position = UDim2.new(1, -42, 0.5, -11),
				BackgroundTransparency = 0.84,
				Text = tostring(value),
				TextSize = 14,
				Font = Enum.Font.GothamBold,
				ClearTextOnFocus = true,
				BorderSizePixel = 0,
			})
			make("UICorner", entry, { CornerRadius = UDim.new(0, 7) })
			local hit = box(r)
			hit.Position = UDim2.new(0.5, 4, 0, 0)
			hit.Size = UDim2.new(0.5, -57, 1, 0)
			local track = box(hit, 3)
			track.BackgroundColor3 = white
			track.BackgroundTransparency = 0.77
			track.Size = UDim2.new(1, 0, 0, 5)
			track.Position = UDim2.new(0, 0, 0.5, -2)
			local fill = box(track, 3)
			fill.BackgroundTransparency = 0
			local knob = dot(fill, 10)
			knob.Position = UDim2.fromScale(1, 0.5)
			knob.BackgroundColor3 = white
			local halo = make("UIStroke", knob, { Thickness = 2, Transparency = 0.1 })
			skin(function()
				halo.Color = accent
				fill.BackgroundColor3 = accent
				entry.BackgroundColor3 = accent
				entry.TextColor3 = white
			end)
			local function set(v, drag, silent)
				value = math.clamp(math.round(v), lo, hi)
				entry.Text = tostring(value)
				local size = UDim2.fromScale((value - lo) / (hi - lo), 1)
				if drag then
					fill.Size = size
				else
					animate(fill, { Size = size }, 0.16)
				end
				if not silent then
					fn(value)
				end
			end
			set(value, true, true)
			link(entry.FocusLost, function()
				local v = tonumber(entry.Text)
				if v and v == v then
					set(v)
				else
					entry.Text = tostring(value)
				end
			end)
			link(hit.MouseEnter, function()
				animate(knob, { Size = px(13, 13) }, 0.16, true)
			end)
			link(hit.MouseLeave, function()
				animate(knob, { Size = px(10, 10) }, 0.18)
			end)
			scrub(hit, function(f)
				local v = math.round(lo + f * (hi - lo))
				if v ~= value then
					set(v, true)
				end
			end)
			return bind(text, function()
				return value
			end, function(v)
				set(v)
			end, function(v)
				return type(v) == "number" and v >= lo and v <= hi and v % 1 == 0
			end)
		end

		function tab:Color(text, color, commit, preview)
			local r, l = row(text, 200)
			l.Size = UDim2.new(1, -125, 0, 44)
			local hue, sat, val = color:ToHSV()
			local hex = label(r, "", 13, true)
			hex.Size = px(80, 44)
			hex.Position = UDim2.new(1, -116, 0, 0)
			local sample = dot(r, 18)
			sample.Position = UDim2.new(1, -20, 0, 22)
			local plane = box(r, 6)
			plane.Position = px(12, 44)
			plane.Size = UDim2.new(1, -24, 0, 110)
			plane.BackgroundTransparency = 0
			local wash = box(plane, 6)
			wash.Size = UDim2.fromScale(1, 1)
			wash.BackgroundColor3 = rgb(255, 255, 255)
			wash.BackgroundTransparency = 0
			make("UIGradient", wash, { Transparency = NumberSequence.new(0, 1) })
			local shade = box(plane, 6, 2)
			shade.Size = wash.Size
			shade.BackgroundColor3 = rgb(0, 0, 0)
			shade.BackgroundTransparency = 0
			make("UIGradient", shade, { Rotation = 90, Transparency = NumberSequence.new(1, 0) })
			local ring = dot(plane, 12)
			ring.BackgroundTransparency = 1
			make("UIStroke", ring, { Color = white, Thickness = 2 })
			local hit = box(r)
			hit.Position = px(12, 155)
			hit.Size = UDim2.new(1, -24, 0, 44)
			local strip = box(hit, 6)
			strip.Size = UDim2.new(1, 0, 0, 12)
			strip.Position = px(0, 16)
			strip.BackgroundColor3 = rgb(255, 255, 255)
			strip.BackgroundTransparency = 0
			local keys = {}
			for i = 0, 6 do
				keys[i + 1] = ColorSequenceKeypoint.new(i / 6, Color3.fromHSV(i / 6, 1, 1))
			end
			make("UIGradient", strip, { Color = ColorSequence.new(keys) })
			local cursor = dot(strip, 16)
			cursor.BackgroundColor3 = white
			local function paint()
				color = Color3.fromHSV(hue, sat, val)
				hex.Text = "#" .. color:ToHex():lower()
				sample.BackgroundColor3 = color
				plane.BackgroundColor3 = Color3.fromHSV(hue, 1, 1)
				ring.Position = UDim2.fromScale(sat, 1 - val)
				cursor.Position = UDim2.fromScale(hue, 0.5)
			end
			paint()
			local function update()
				paint()
				if preview then
					preview(color)
				end
			end
			local function apply()
				commit(color)
			end
			scrub(plane, function(x, y)
				sat, val = x, 1 - y
				update()
			end, apply)
			scrub(hit, function(x)
				hue = x
				update()
			end, apply)
			return bind(text, function()
				return color:ToHex()
			end, function(v)
				hue, sat, val = Color3.fromHex(v):ToHSV()
				paint()
				apply()
			end, function(v)
				return type(v) == "string" and #v == 6 and v:match("^%x+$") ~= nil
			end)
		end
		return tab
	end
	local owned = {}
	function ui:Own(instance)
		assert(not dead, "menu is closed")
		table.insert(owned, instance)
		return instance
	end
	local function cleanup()
		if dead then
			return
		end
		dead = true
		focus()
		endIntro()
		for other in watched do
			unwatch(other)
		end
		blur:Destroy()
		if image then
			image:Destroy()
		end
		gesture = nil
		for _, c in connections do
			c:Disconnect()
		end
		table.clear(connections)
		for _, instance in owned do
			instance:Destroy()
		end
		table.clear(owned)
	end
	link(gui.Destroying, cleanup)
	function ui:Destroy()
		cleanup()
		gui:Destroy()
	end
	focus()
	if opt.Intro ~= false then
		task.defer(function()
			if not dead then
				ui:Intro()
			end
		end)
	end
	return ui
end
iconPaths = {
	{
		{
			2.06,
			12.35,
			0,
			0,
			-0.08,
			-0.23,
			2.06,
			11.65,
			-0.08,
			0.23,
			1.66,
			-4.02,
			12,
			5,
			-4.35,
			0,
			4.35,
			0,
			21.94,
			11.65,
			-1.66,
			-4.02,
			0.08,
			0.23,
			21.94,
			12.35,
			0.08,
			-0.23,
			-1.66,
			4.02,
			12,
			19,
			4.35,
			0,
			-4.35,
			0,
			2.06,
			12.35,
			1.66,
			4.02,
			0,
			0,
		},
		{
			9,
			12,
			0,
			0,
			0,
			-1.66,
			12,
			9,
			-1.66,
			0,
			1.66,
			0,
			15,
			12,
			0,
			-1.66,
			0,
			1.66,
			12,
			15,
			1.66,
			0,
			-1.66,
			0,
			9,
			12,
			0,
			1.66,
			0,
			0,
		},
	},
	{
		{
			13,
			6.5,
			0,
			0,
			0,
			-0.28,
			13.5,
			6,
			-0.28,
			0,
			0.28,
			0,
			14,
			6.5,
			0,
			-0.28,
			0,
			0.28,
			13.5,
			7,
			0.28,
			0,
			-0.28,
			0,
			13,
			6.5,
			0,
			0.28,
			0,
			0,
		},
		{
			17,
			10.5,
			0,
			0,
			0,
			-0.28,
			17.5,
			10,
			-0.28,
			0,
			0.28,
			0,
			18,
			10.5,
			0,
			-0.28,
			0,
			0.28,
			17.5,
			11,
			0.28,
			0,
			-0.28,
			0,
			17,
			10.5,
			0,
			0.28,
			0,
			0,
		},
		{
			8,
			7.5,
			0,
			0,
			0,
			-0.28,
			8.5,
			7,
			-0.28,
			0,
			0.28,
			0,
			9,
			7.5,
			0,
			-0.28,
			0,
			0.28,
			8.5,
			8,
			0.28,
			0,
			-0.28,
			0,
			8,
			7.5,
			0,
			0.28,
			0,
			0,
		},
		{
			6,
			12.5,
			0,
			0,
			0,
			-0.28,
			6.5,
			12,
			-0.28,
			0,
			0.28,
			0,
			7,
			12.5,
			0,
			-0.28,
			0,
			0.28,
			6.5,
			13,
			0.28,
			0,
			-0.28,
			0,
			6,
			12.5,
			0,
			0.28,
			0,
			0,
		},
		{
			12,
			2,
			0,
			0,
			-5.5,
			0,
			2,
			12,
			0,
			-5.5,
			0,
			5.5,
			12,
			22,
			-5.5,
			0,
			0.93,
			0,
			13.65,
			20.31,
			0,
			0.94,
			0,
			-0.43,
			13.21,
			19.19,
			0.26,
			0.29,
			-0.29,
			-0.29,
			12.77,
			18.06,
			0,
			0.48,
			0,
			-0.44,
			13.25,
			16.87,
			-0.31,
			0.32,
			0.32,
			-0.31,
			14.44,
			16.39,
			-0.44,
			0,
			0,
			0,
			16.44,
			16.39,
			0,
			0,
			3.05,
			0,
			21.99,
			10.84,
			0,
			3.05,
			-0.03,
			-4.83,
			12,
			2,
			5.46,
			0,
			0,
			0,
		},
	},
	{
		{ 16, 16, 0, 0, 0, 0, 22, 16, 0, 0, 0, 0, 22, 22, 0, 0, 0, 0, 16, 22, 0, 0, 0, 0, 16, 16, 0, 0, 0, 0 },
		{ 2, 16, 0, 0, 0, 0, 8, 16, 0, 0, 0, 0, 8, 22, 0, 0, 0, 0, 2, 22, 0, 0, 0, 0, 2, 16, 0, 0, 0, 0 },
		{ 9, 2, 0, 0, 0, 0, 15, 2, 0, 0, 0, 0, 15, 8, 0, 0, 0, 0, 9, 8, 0, 0, 0, 0, 9, 2, 0, 0, 0, 0 },
		{
			5,
			16,
			0,
			0,
			0,
			0,
			5,
			13,
			0,
			0,
			0,
			-0.55,
			6,
			12,
			-0.55,
			0,
			0,
			0,
			18,
			12,
			0,
			0,
			0.55,
			0,
			19,
			13,
			0,
			-0.55,
			0,
			0,
			19,
			16,
			0,
			0,
			0,
			0,
		},
		{ 12, 12, 0, 0, 0, 0, 12, 8, 0, 0, 0, 0 },
	},
	{
		{
			9.94,
			15.5,
			0,
			0,
			-0.18,
			-0.7,
			8.5,
			14.06,
			0.7,
			0.18,
			0,
			0,
			2.37,
			12.48,
			0,
			0,
			-0.22,
			-0.06,
			2,
			12,
			0,
			0.22,
			0,
			-0.22,
			2.36,
			11.52,
			-0.21,
			0.06,
			0,
			0,
			8.5,
			9.94,
			0,
			0,
			0.7,
			-0.19,
			9.94,
			8.5,
			-0.19,
			0.7,
			0,
			0,
			11.52,
			2.37,
			0,
			0,
			0.06,
			-0.22,
			12,
			2,
			-0.22,
			0,
			0.22,
			0,
			12.48,
			2.37,
			-0.06,
			-0.22,
			0,
			0,
			14.06,
			8.5,
			0,
			0,
			0.18,
			0.7,
			15.5,
			9.94,
			-0.7,
			-0.18,
			0,
			0,
			21.63,
			11.52,
			0,
			0,
			0.22,
			0.06,
			22,
			12,
			0,
			-0.22,
			0,
			0.22,
			21.63,
			12.48,
			0.22,
			-0.06,
			0,
			0,
			15.5,
			14.06,
			0,
			0,
			-0.7,
			0.18,
			14.06,
			15.5,
			0.18,
			-0.7,
			0,
			0,
			12.48,
			21.63,
			0,
			0,
			-0.06,
			0.22,
			12,
			22,
			0.22,
			0,
			-0.22,
			0,
			11.52,
			21.63,
			0.06,
			0.22,
			0,
			0,
			9.94,
			15.5,
			0,
			0,
			0,
			0,
		},
		{ 20, 3, 0, 0, 0, 0, 20, 7, 0, 0, 0, 0 },
		{ 22, 5, 0, 0, 0, 0, 18, 5, 0, 0, 0, 0 },
		{ 4, 17, 0, 0, 0, 0, 4, 19, 0, 0, 0, 0 },
		{ 5, 18, 0, 0, 0, 0, 3, 18, 0, 0, 0, 0 },
	},
	{
		{
			14.5,
			4,
			0,
			0,
			0,
			0,
			9.5,
			4,
			0,
			0,
			0,
			0,
			7,
			7,
			0,
			0,
			0,
			0,
			4,
			7,
			0,
			0,
			-1.1,
			0,
			2,
			9,
			0,
			-1.1,
			0,
			0,
			2,
			18,
			0,
			0,
			0,
			1.1,
			4,
			20,
			-1.1,
			0,
			0,
			0,
			20,
			20,
			0,
			0,
			1.1,
			0,
			22,
			18,
			0,
			1.1,
			0,
			0,
			22,
			9,
			0,
			0,
			0,
			-1.1,
			20,
			7,
			1.1,
			0,
			0,
			0,
			17,
			7,
			0,
			0,
			0,
			0,
			14.5,
			4,
			0,
			0,
			0,
			0,
		},
		{
			9,
			13,
			0,
			0,
			0,
			-1.66,
			12,
			10,
			-1.66,
			0,
			1.66,
			0,
			15,
			13,
			0,
			-1.66,
			0,
			1.66,
			12,
			16,
			1.66,
			0,
			-1.66,
			0,
			9,
			13,
			0,
			1.66,
			0,
			0,
		},
	},
	{
		{
			11,
			4.7,
			0,
			0,
			0,
			-0.28,
			10.56,
			4.05,
			0.27,
			0.11,
			-0.26,
			-0.11,
			9.8,
			4.2,
			0.2,
			-0.2,
			0,
			0,
			6.41,
			7.59,
			0,
			0,
			-0.26,
			0.26,
			5.42,
			8,
			0.37,
			0,
			0,
			0,
			3,
			8,
			0,
			0,
			-0.55,
			0,
			2,
			9,
			0,
			-0.55,
			0,
			0,
			2,
			15,
			0,
			0,
			0,
			0.55,
			3,
			16,
			-0.55,
			0,
			0,
			0,
			5.42,
			16,
			0,
			0,
			0.37,
			0,
			6.41,
			16.41,
			-0.26,
			-0.26,
			0,
			0,
			9.8,
			19.8,
			0,
			0,
			0.2,
			0.2,
			10.56,
			19.95,
			-0.26,
			0.11,
			0.27,
			-0.11,
			11,
			19.3,
			0,
			0.28,
			0,
			0,
			11,
			4.7,
			0,
			0,
			0,
			0,
		},
		{ 16, 9, 0, 0, 1.33, 1.78, 16, 15, 1.33, -1.78, 0, 0 },
		{ 19.36, 18.36, 0, 0, 1.69, -1.68, 22, 12, 0, 2.39, 0, -2.39, 19.36, 5.64, 1.69, 1.68, 0, 0 },
	},
	{
		{ 21, 4, 0, 0, 0, 0, 14, 4, 0, 0, 0, 0 },
		{ 10, 4, 0, 0, 0, 0, 3, 4, 0, 0, 0, 0 },
		{ 21, 12, 0, 0, 0, 0, 12, 12, 0, 0, 0, 0 },
		{ 8, 12, 0, 0, 0, 0, 3, 12, 0, 0, 0, 0 },
		{ 21, 20, 0, 0, 0, 0, 16, 20, 0, 0, 0, 0 },
		{ 12, 20, 0, 0, 0, 0, 3, 20, 0, 0, 0, 0 },
		{ 14, 2, 0, 0, 0, 0, 14, 6, 0, 0, 0, 0 },
		{ 8, 10, 0, 0, 0, 0, 8, 14, 0, 0, 0, 0 },
		{ 16, 18, 0, 0, 0, 0, 16, 22, 0, 0, 0, 0 },
	},
	{
		{
			15.2,
			3,
			0,
			0,
			0.53,
			0.01,
			16.6,
			3.6,
			-0.37,
			-0.38,
			0,
			0,
			20.4,
			7.4,
			0,
			0,
			0.38,
			0.37,
			21,
			8.8,
			-0.01,
			-0.53,
			0,
			0,
			21,
			19,
			0,
			0,
			0,
			1.1,
			19,
			21,
			1.1,
			0,
			0,
			0,
			5,
			21,
			0,
			0,
			-1.1,
			0,
			3,
			19,
			0,
			1.1,
			0,
			0,
			3,
			5,
			0,
			0,
			0,
			-1.1,
			5,
			3,
			-1.1,
			0,
			0,
			0,
			15.2,
			3,
			0,
			0,
			0,
			0,
		},
		{
			17,
			21,
			0,
			0,
			0,
			0,
			17,
			14,
			0,
			0,
			0,
			-0.55,
			16,
			13,
			0.55,
			0,
			0,
			0,
			8,
			13,
			0,
			0,
			-0.55,
			0,
			7,
			14,
			0,
			-0.55,
			0,
			0,
			7,
			21,
			0,
			0,
			0,
			0,
		},
		{ 7, 3, 0, 0, 0, 0, 7, 7, 0, 0, 0, 0.55, 8, 8, -0.55, 0, 0, 0, 15, 8, 0, 0, 0, 0 },
	},
	{ { 15, 18, 0, 0, 0, 0, 9, 12, 0, 0, 0, 0, 15, 6, 0, 0, 0, 0 } },
	{ { 9, 18, 0, 0, 0, 0, 15, 12, 0, 0, 0, 0, 9, 6, 0, 0, 0, 0 } },
	{
		{
			3,
			12,
			0,
			0,
			0,
			4.97,
			12,
			21,
			-4.97,
			0,
			4.97,
			0,
			21,
			12,
			0,
			4.97,
			0,
			-4.97,
			12,
			3,
			4.97,
			0,
			-2.52,
			0.01,
			5.26,
			5.74,
			1.81,
			-1.75,
			0,
			0,
			3,
			8,
			0,
			0,
			0,
			0,
		},
		{ 3, 3, 0, 0, 0, 0, 3, 8, 0, 0, 0, 0, 8, 8, 0, 0, 0, 0 },
	},
	{ { 5, 12, 0, 0, 0, 0, 19, 12, 0, 0, 0, 0 } },
}
brain64 =
	"AAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAEAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAQAAAAEAAAABAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAEAAAABAAAAAQAAAAEAAAABAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAABAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAP8AAAH/AAABAAAAAQAAAAAAAAABAAAAAQAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAABAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAADUVVUG72d3YPhpe/T5Z3n5+Wl5+f5qfP/xaHJM/39/AgAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAA/wAAAQAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAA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+myD/fpuhP36bIP9+myD/fpthf36boX9+m2E/ftthP36bYT9+myD/fpsgv37bYP9+mqC/flrg/35aYL9+2qA/fppgP37aH78/wAAAQAAAAD/AAAB+Gh7+vlqffz6an79+mt//Ppqff37bIH9+m2D/ftthP36boT9+26E/ftvhf36bYP9+22D/ftugv35bIP900pe/flrgP37bYL9/G2C/ftrgP36an78AAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAA+2l9+vlpe/z4aYD9/G6D/fxtgv36bYP9+m6E/fxthP38b4P9+2yC/flofv36aX79+Wl9/P8AAAEAAAAA/wAAAflofv36aoH9+myE/flshf35bIT9+m2F/fpthf35boT9+m+G/flsg/35bIP9+muD/flqgv35aYH9+Gd+/flnfPwAAAAA+Wh8xftrf/z6a4L9+WuB/fltg/35bIP9+m2D/ftvhf36boX9+m6E/fpthP35bYP9+myD/flsgv36a4L9+WmB/fpogf36aH79+miA/fpmfP3/AAABAAAAAPlne/z6aX39+muB/ftrgf36bIL9+2yC/fptg/37bYP9+22D/fxshP36bIP9+myD/fpthP37bIL9+22E/fttg/35a4H90khe/fpqgf36a4H9+2qA/ftqfv37an39/Wt//wAAAAAAAAAAAAAAAAAAAAD/AAAB/wAAAQAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAD5aHv8+WmA/ftrgf36aoD9+mqC/fpthP37cIf9+3CG/ftvhP37b4X9+m6D/fttg/35aYH9+2qB/flnffz/aYMd/wD/Aflpfuv5aID9+2qC/fpqg/36a4T9+W2F/fpuh/37bYX9+WuE/fpshP35a4P9+myE/flrg/35aYH9+Wd9/PdlemIAAAAA+Wl+/Plqfv36a4L9+2yE/fpthf35a4P9+W2E/ftwhv34bYX9+26F/fpshf37bIX9+WyD/fpshP36a4L9+WiC/flogP35Z339+WZ7+/8AAAH/AAAB+2h9/Ptqfv35a4L9+22E/fttg/37bIT9+myD/ftsg/37boX9+26F/fltg/36bIT9+myD/ftsg/35aoH9+myC/ftrg/35aX791kxi/dBGXP37a4H9+mmB/ftpgP35aHz9+ml+/AAAAAAAAAAAAAAAAAAAAAAAAAAA/wAAAQAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAPlnfPz6aoD9+myC/fpuhP36boX9+m2E/fpuhP37cIb9+3KH/ftwhv36b4X9+26E/ftuhP36bYP9+26F/ftpgf36aH39/wAAAQAAAAD5a3/8+mqC/ftthP36a4T9+WuD/fpuhv36b4b9+m+F/fpthf37bYX9+22E/fprhP37aoL9+mh+/AAAAAAAAAAA+Wh+/fprgv37bYT9+26G/flrhP36bob9+W6F/fpuhf37bob9+m2F/ftvhf76bYX9+22F/ftthP36bIP9+WiB/fhogP35aH78AAAAAP8AAAH5aHz7+mqA/fprg/36bIT9+myE/ftthP36bYX9+W2F/fpvhP36boT9+W6E/fpuhP36bYP9+2yD/fltg/36a4L9+muC/flqgv35bIL90Elf/dJLYf37bID9+mqA/flpgf36aYD9+2p+/AAAAAAAAAAAAAAAAAAAAAD/AAAB/wAAAQAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAA+Gd8/fhqgP37bIL9+W2E/fpuhf37boX9+m+F/fpuhP37b4b9+26F/fxxh/37cIb9+22E/fpsg/37a4P9+2yD/fpqgv35aX79+WyCsv8A/wH3Z370+mmB/fpsg/36a4P9+WyE/ftuhv36boT9+WyF/fpshf36bYX9+WqD/fpqgf36aID9+Wd+/AAAAAD/Pz8E+Wd8/flqgv36bIT9+m2D/ftvh/35bYX9+m6F/flthf35bIX9+m6G/ftuhv36bIT9+WyD/fpshP37bIT9+mqC/flpfv35Zn38AAAAAPlqf/T6aX39+WqB/fptg/37bob9+m6G/fpthP35bYT9+myE/flrg/37boX9+22E/flqgf36bIP9+mqB/fttgv36bYP9+m2E/fttg/3TSF/90Uld/cxDV/36bIP9+2yC/ftrgf35aX79+Wh8/QAAAAAAAAAAAAAAAP8AAAH/AAAB/wAAAQAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAD3an9s+Gh7/flsgv35bYP9+2+G/fxuhP36boX9+m6F/ftwhf37cIb9+myF/dVKYP3USV791ktg/fdvg/36a4L9+mmC/fpqgv34aID9+Gh++v8A/wH0W3AZ+mmA/flqg/36bIT9+myF/fpthf36bIT9+m6G/fhshP37bob9+22F/fpshP35aoH9+mmA+/8AAAH/f38C+Wd+/flqgf36a4P9+m2E/ftuhf36bIX9+m6F/fpthP35bYX9+WuD/fpshP36a4P9+myE/fpthf35a4L9+WmB/fhpfv36aH78/39/BPppf/z6aoL9+myD/ftthf37bYb9+2yF/fpshP37boX9+22E/ftthP36a4P9+myC/ftthf37bYT9+2yD/fpug/3WS2H91Ehe/dRKYf3USWD900lg/fprgv36a4L9+22D/ftsgP36aYD9+md7/QAAAAAAAAAAAAAAAP8AAAH/AAABAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAD5aX39+2yC/fltg/36bIT9+26F/ftvhv37boX9+m2E/flthf3TSF/900pf/dRJYP3XS2D900le/dVJXv3USl79+WyF/flpgf36aYH992V8/P8A/wEAAAAA+mqB/fpqg/36a4T9+muD/fpthP35bIX9+WyE/fpthP37boT9+2+G/flrhP35bIL9+mqA/AAAAAD/AAAB+Wd+/fpogP36a4P9+myE/fpuhv36bIT9+WyF/fpthP35a4P9+muE/fpshf37a4X9+myF/ftsg/34aoL9+WiB/fhogP34Z379+Wh9/flqgv36aYL9+myE/fprgv35a4P9+muC/ftshf36bob9+22F/fpshP37bYT9+22F/ftthf36bYT90kdf/dZLYf3TSV/91Ehf/dNJX/3VSWD9+Gh+/fhqgP37aoL9+2qC/ftqgf37aH39+ml9/AAAAAAAAAAAAAAAAP8AAAH/AAABAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAPxqgP/6bYL9+22D/fpuhP38b4X9+m6G/fpwiP36bob9+2+G/dVKYP3VS2L91Upg/flshf36bYT9+2yE/fpthP36bIX9+WyE/flqgf35aH79+26C8v8A/wH4a4P5+WqB/fpshP36bIX9+W6G/fpthv36a4T9+26F/fpthv36bob9+W2G/fpshf35aYL9+meA/f9tkQcAAAAA+Wh++fppf/z6a4P9+muE/fpshf35bIb9+WyE/fpshf36bYX9+22G/fprhP35aoP9+WmD/fpqgv36aYL9+WiC/flogv36aIH9+WiA/fppgf37aYL9+mqD/fprg/35a4P9+2qF/ftthf36bIX9+m2E/fpshP76bIL9+2yE/fprg/3TSGD91Elg/dZJYP36aYH9+mmC/flrg/36a4L9+mqD/fpqgv37a4L9+2uC/fppgP37aH79+Wh9/AAAAAAAAAAAAAAAAAAAAAD/AAAB/wAAAQAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAPlqfvz6bYL9+m2D/flthf36bof9+26F/ftvh/34bIT92E5l/dRJX/3USmD9+GuC/fpshP37bYX9+myF/fpthP35bIX9+muD/fdpgf34aYD9+ml//P9mmQX4aoD8+WmB/fprgv37bIb9+m6H/fpuhv35bYX9+W6F/fpuhf36bob9+W6F/flthf36bIP9+WqA/flofvwAAAAAAAAAAPhnfv36bIT9+2uE/ftrhP34a4T9+myF/flrhf35bIT9+WyF/fprgv35aoL9+WqD/flogf36aYL9+GiA/ftpgf35aIH9+mmA/fhogP36aoH9+WmC/flqgv36a4L9+WqC/fprhP36a4T9+muD/fpsg/36a4P9+2yC/flpgv3TSWD9+GyE/ftqgf36aoH9+2mC/fprg/37bIP9+muD/fprg/36aoL9+2yD/ftpgv35aX39+mZ8/fhleE4AAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAA/39/BPtrgf37bYT9+m6F/flthv36bof9+m+G/fluhf36bYX91Uph/dNIYP35bIT9+WqD/fprhP36bYT9+W2G/flshf36bYb9+26G/flrhP34aYH9+mqD/fppgf36aYL9+muD/ftthf36bYb9+m2E/flthv36bYT9+WyE/fpthv36bIT9+m2E/fprg/36bIL++WqC/flogP34a4GWAAAAAPdmffb7bIT9+m6F/flsg/35bIT9+WqE/flshP35bIP9+WuE/fprhf36aIL9+WmD/fhpgv35aIH9+Wd+/flnfv34Z339+Wh+/PdmfPz8boLJAAAAAAAAAAD3Z38g92R+/flpgf36aYL9+mqD/fhpgv35aoL9+WqE/fppgv3RRl79+miA/ftqgf37bIP9+mqC/fprhP35aoP9+2mC/fprg/36aYH9+mqB/ftrgv36aoD9+WmA/fpoff34Z3zRAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAA+Wl++vptg/37boX9+26F/fpthv37bof9+2+H/fpthP37bYX91Ehh/dJHXv36bob9+muD/fpthf37b4f9+2+I/ftthv35aoT9+WuF/flqhP35aoT9+myE/fpshv37bIb9+m2G/fpuhv36bIb9+2+I/fpuhv36bYf9+2yF/fpthf36bIT9+GuE/flqgv35aoP9+WqD/fpqgv35aIH9+Gd9/fppgf35a4T9+muE/fpshP35a4P9+muE/flqhf36a4T9+mqD/fprg/36aYL9+GeA/flogf35aYD9+miB/fhkfP3/ZpkFAAAAAAAAAAAAAAAAAAAAAP9VVQP/AH8C/2Z/Cvlqgf35a4T9+WuD/fpqg/35bIT9+mqC/fpshf36b4f9+WmD/fprhP35aoL9+2uE/ftrhP37a4L9+2uD/ftqgf36aoL9+2mC/fppgf37aoD9+mmB/fpofv35ZXv9/1WqAwAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAA+mt//Ppsg/35bob9+m2F/ftuhv37bob9+2yF/flsg/35bIP900lf/dRKYf37bYT9+WiB/flrhP37boj9+m2H/flshP36aoT9+WuF/flqhP37bYX9+WyG/ftthf35bYb9+26H/fpthf36bIb9+3CI/flthv36bIb9+26F/fpthP35bIT9+WqD/fpqhf37a4X9+myF/ftshf36aoT9+GqD/fprg/36bIT9+muE/flshP35bIX9+WuD/flpgv36aoP9+mqB/fppgv35aoP9+mmB/fpogP36aH/8AAAAAAAAAAAAAAAA6051Dflof/z5an/8+ml//Phmfv34Z379+WiA/flrgv36bIT9+W2F/vpqhP36a4L9+WqD/fprhP36bIX9+muC/ftrg/35aYL9+mqE/fpqgv36aoT9+mqC/fppgf37aoH9+Wd+/fhngP36aYH9+2uB/ftqgv36aX79+2Z7/AAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAA+2yA/Pprg/36bYX9+m2H/fpthv37bYX9+WyE/fluhv35bIb900pg/dNLYf3URl/9+WuE/fpuhv35bYf9+WyF/fpthf37bYX9+muE/fpshf35bIT9+m2F/flqhf36bIb9+2+H/fluhf35bYb9+myG/flrg/35aYP9+muE/fpshP36bYT9+WyE/ftthv37bYb9+2yG/ftuhv36bIX9+muE/fprhf36a4T9+mmD/ftqhv37boX9+WuD/flqhP36aYP9+mmD/flqgv36aYH9+GiA/flnff0AAAAAAAAAAAAAAAD4Z3z8+mh+/fpngP35aoL9+2yE/fppgv37a4P9+WmD/fpsg/35bIP9+mqE/flqg/37aYT9+mqC/fppg/35aoT9+muF/ftrhP35aIH9+WmC/fppgf35aID9+miB/flmff36Z338AAAAAPpnfvz5a4L9+2qC/ftrg/35aID9+md8/ftqfvcAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAA+mqB/fpqgv37bIT9+myE/fpvh/36bYX9+22G/fpthf36bob9+nKK/dFHXv3USV/91Eti/eBZbP36bYb9+m2G/fpthv37bob9+WuF/fprhf36bIT9+GuE/fpqg/36bof9/G+I/flshf37bYX9+m2E/vhog/36a4P9+W2F/flrhf36bIX9+WuE/fpthf36bob9+m2G/ftshv36bIX9+myF/fpshP35aoP9+2qE/fprgv35aoT9+muE/fprg/35aIH9+WiD/fppgv35aoH992Z9/QAAAAAAAAAA+WZ99vlogP34aID9+WqB/ftrg/36a4P9+WqD/flpgf34aIL9+WqD/fppgv35aoL9+miC/fppgv36aYL9+WiB/flpgv35aIL9+mqC/fpqgv36aoL9+Wd+/flmgP35ZX39+mZ8/fhke/0AAAAAAAAAAPhnff35aYD9+2uD/fprg/36aoH9+2iA/fpofvwAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAD1Znyc+muD/fprhP36bYb9+WyF/fpthv36bob9+m6G/ftth/36bYX9+m6F/fhshv3TSmD900Ze/dJIX/36bob9+WyF/fpth/36bIX9+WyE/fpshv36bIX9+WyF/fpshf36a4b9+GqD/flshv36bIX9+myE/flqhP35a4T9+muD/flrhP36bIb9+m2G/ftwiP35bIX9+muG/fpshP36aoP9+muF/fpshf35bIX9+muF/fxshf35aoP9+m2F/fprhf36aYT9+WiC/flngP34Zn75AAAAAAAAAAD5aYL9+Wh//Plpgf35aYL9+WqC/fpqg/36aoL9+WmB/fpogf36aX/8+miA/flmff36Z4D9+mh+/flmfv34Z379+2mB/fpogf35aID9+WaA/flpgv36aYD9+2d+/fllfP34Zn39+Wh+/QAAAAD/AAAB+2p//Ppsg/36bIP9+22F/flrg/36a4P9+2qC/fpmfP0AAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAD5aH7o+mqB/flqhP35bIb9+m+H/fpvhv35bIX9+W2H/fpth/37bYX9+m2G/fpthf34bIb9+W2G/flthv36a4T9+myF/ftuh/35bIf9+W2G/fpthv36bIf9+GuE/flshP35aYP9+WmD/flqg/35aYL9+mmD/fpqhP35aYL9+WmD/fprg/35a4T9+muG/fpthf35aoP9+myF/flogv36aoP9+muG/fhpg/36a4T9+WmD/fpqhP36a4T9+WmD/fpqg/35Z4H9+GiB/fdogOcAAAAAAAAAAAAAAAD5Z337+WaA/fhngf36aYH9+muB/Pllfv36aH76/wAAAQAAAAD/AP8B/wD/Af8AAAH/AP8BAAAAAP9mmQX5Zn6q+mR++/lnf/z4ZXz9+WR9/fllff35ZX79+WV9/fpofP//AAABAAAAAAAAAAD6Z377/GuD/ftsg/36aoP9+WyE/fprhP37a4T9+mqC/flmff33Y3r7AAAAAAAAAAAAAAAAAAAAAAAAAAD2ZXuz+2mB/flshP35bYb9+3GI/fpvhv76bYb9+WyH/fpth/37bob9+3CJ/flshv35bYb9+myF/fpth/36bob9+WyF/fpthv36bYX9+myH/flrhf35a4X9+W2G/flrhP35bIX9+WiC/fhogv35aIL9+miC/fpqgvz4aID8+ml//Ppogf35Z4D9+WaA/fhmgP36aIH9+WiB/fpngf36aYL9+miC/fhngP36aYL9+miD/flogv34aIH9+WeB/flmf/z4Zn37AAAAAAAAAAAAAAAAAAAAAAAAAAD4ZXz7+mh+/Plof/z1ZX2mAAAAAAAAAAAAAAAAAAAAAAAAAAD/AP8B/39/BP9/fwIAAAAAAAAAAAAAAAAAAAAA/wAAAf8AAAH/AAAB/wAAAQAAAAD/AP8B/wAAAQAAAAAAAAAA/wAAAflnfvz5aID9+muD/fpthv37bIb9+2uD/ftrhf36aYP9+mqD/flngP35Znz8AAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAA+WmC/flqg/36bIX9+m6H/ftvif36boj9+m6H/ftwiP36b4n9+m6I/fpthv37b4j9+m6I/flshv37bob9+WqF/flshv35aoT9+m6F/fhrhf36a4X9+myG/fhqhP36aoT9+GeB/flogf35Z4H992h+/AAAAAD/f38C/wD/Af8A/wEAAAAAAAAAAAAAAAD/AP8B/wD/Af9/fwT3aH6L9md6+vpmfv74Z3/8+WV+/flmfvz7bYX3/1WqA/8A/wEAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAA////Afpqgf36Z377+Gd+/Plof/z5aID9+GZ+/flogP34aH79+mmA/fhle/35a4H6/39/Av8AAAEAAAAAAAAAAAAAAAAAAAAAAAAAAP9VqgP6aX/8+Wl//Pppg/35aYH9+myE/fpthf37bIX9+W2F/flrhP36aoP9+mqB/flofv36Z338AAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAA+mmB/flqhP37bof9+22G/fpuiP37b4j9+G6G/vpxh/76bof9+W+J/ftviP36b4n9+W2H/fpth/36bon9+m2H/fpthv36bYb9+GqE/fprhv35aYP9+muE/flohP35Z4H9+md++f9/fwIAAAAAAAAAAAAAAAAAAAAAAAAAAP8/fwT/P78E/1VVAwAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAA92+HIPlpf/z4aX/8+WiA/flogf35aYL9+mmC/fpogv36aoT9+2uE/fprhP36aoT9+2uE/fpqg/36aIH9+miB/flogP35Z379+WZ9/fhlfP35aID9+GiB/fprg/35aoP9+2yG/ftuhv37bYX9+myH/fpth/36bIX9+WyF/fprg/36a4X9+muE/flogP36aH/8AAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAA+mh//Ppqg/35bIb9+26H/ftviP37cIn9+m+I/fpviP77cIn9+3CJ/flwif37cIr9+3GJ/ftvif37b4n9+W2H/fpuh/35bIX9+WyF/fppg/37aoT9+WqC/fppgv3/AP8BAAAAAAAAAAAAAAAA+22C9/hpf/z4aoD8+meC/ftrg/37bIL9+muD/fpqgv36a4D8+mmB/flrgPr/ZpkFAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAfdofvz4aX/8+GiC/flqhP35aYP9+22F/flshf36bYb9+muF/flqhP36bIX9+W2G/fluh/35bYX9+m6H/fpthv38bob9+m2F/vlqhP36a4X9+2yE/fpqgv36a4T9+miD/fpthf37bYf9+m2F/vpviP37bof9+2+I/flvif36bYb9+26I/fpthv37bIb9+mqE/fppgv35Z3/8AAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAA92R7+vtrg/36bYb9+3CH/fhth/35bYf9+nCK/fpwif36b4j9+nKJ/vxwh/77b4n9+m2I/fluh/36bof9+W6H/flthf35a4X9+WmD/flpgf35Z4D9+2yDhAAAAAAAAAAAAAAAAPpqgv37bIT9+W2F/ftthf35a4T9+22H/flthf35bYX9+m2H/fpshf36bYT9+myE/fhpgv35aYL9+mmA/Phnfvz2Zn6f/39/BAAAAAAAAAAAAAAAAAAAAAD/AH8C+GeAefVmff36aYH9+GuC/fpshf35a4T9+WuD/fpshf35bYb9/G+I/ftvh/37b4j9+W2H/fpshf35bYb9+GyG/flthv36boj9+m2H/ftuiP35bYf9+W2G/fprhf36bYf9+mqF/flrhv36bIX9+26H/ftwiP37bYj9+m6H/fpuh/36b4j9+2+J/flviP37cIn9+W6H/fpuh/36bYf9+myG/fprhP34Z378AAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAPlmgP36bIX9+nCI/flwiv36cYv9+3GK/fpwif36cYr9+nKK/vtzif76cIn9+G6H/ftwif36bof9+m6H/flrhf35a4T9+mmC/fhlff3/AP8BAAAAAAAAAAD6aYH7+2uE/fpthv36bof9+2+H/fpuh/37bYj9+2+I/ftwiP36boj9+m+I/fpuh/37bYf9+muG/fpthv36bYb9+myE/fpshP35a4T9+GqC/flqgf35aYH9+muB/Ppsg/z5a4P9+WqC/fhpg/36bob9+W6G/flth/37boj9+W+I/ftviP36bof9+W6I/ftwif36bYf9+W6H/fpviP37b4j9+m2H/fpwif36cIn9+2+J/ftviP35bYf9+2+I/fxvif36b4n9+m+J/flth/36b4j9+nGJ/fpwh/77cIn9+3KL/fpvh/76b4n9+nCJ/ftxif36cIr9+m+I/ftwi/36cIn9+m2G/flqgv35Zn77AAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAPhkffr6a4X9+2+I/fpzif77c4z9+nSM/ft0jf37c4z9+nGK/fpyi/37cor9+3CL/fpxi/35bYb++26I/fpshv34aoP9+GR+/f9/fwIAAAAA51xzC/pqgvz7bof9+26H/fluiP35boj9+nGL/ftxiv36cIv9/HKL/fpwiP36cYr9+3GK/fpwif36bon9+2+I/fluhv35bYb9+m6I/fxviP34bIb9+WyG/fprhf35bIX9+WyF/fpshP36bYb9+2+I/fluh/35bYf9+W6I/fpuiP34boj9+XCK/fpxiv36cIn9+m+I/fpwif35b4r9+3CJ/fpwiv36cIn9+m+J/ftwiv37cov9+nGK/fpviP36bYf9+m+I/fpwi/36cor9+3GK/ftyi/36cIr9+3KL/fpxi/36cYz9+nCJ/fpwif36cYr9+3GL/fpxi/36cYr9+XCJ/fpxi/37cYv9+m+J/ftshP3zYnxYAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAD3ZX78+WuG/ftxiv37do79+3eQ/fl2j/37dY/9+3WO/ft0jf38do79+3KJ/ftuif36b4r9+3CK/fpuh/35aoP9AAAAAAAAAAD5bYRk+2qE/fltiP37cYn9+3GK/ftxiv36cIr9+nGM/fp0jP36cov9+nKL/ftzi/37c4z9+nOL/ftxjP38c4z9+nKL/ftxiv37cIn9+nGJ/ftvif36bof9+W2G/fpuiP36bof9+m6I/fpwif37cIr9+3CK/fpviv36cIn9+2+J/fpvif38cIr9+nCK/fpwiv36cIr9+nGK/ftwiv36cIr9+3GM/fpxi/36c4v++3KM/fxzjf36c439+nKL/ftyjP37cIn9+W+J/flxi/37c4v9+nKL/fpxi/36cYz9+XKM/fpyjf35c4z9+nON/ft0jf36dI39+nKN/fpyjP37dY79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AAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAADyV3b792mF/fdrhvz0YX/6AAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAABAAAAAAAAAAEAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAA3z9/CP8/fwQAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAQAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAA"
Mindless.IconLicense = [=[ISC License

Copyright (c) for portions of Lucide are held by Cole Bemis 2013-2022 as part of Feather (MIT). All other copyright (c) for Lucide are held by Lucide Contributors 2022.

Permission to use, copy, modify, and/or distribute this software for any
purpose with or without fee is hereby granted, provided that the above
copyright notice and this permission notice appear in all copies.

THE SOFTWARE IS PROVIDED "AS IS" AND THE AUTHOR DISCLAIMS ALL WARRANTIES
WITH REGARD TO THIS SOFTWARE INCLUDING ALL IMPLIED WARRANTIES OF
MERCHANTABILITY AND FITNESS. IN NO EVENT SHALL THE AUTHOR BE LIABLE FOR
ANY SPECIAL, DIRECT, INDIRECT, OR CONSEQUENTIAL DAMAGES OR ANY DAMAGES
WHATSOEVER RESULTING FROM LOSS OF USE, DATA OR PROFITS, WHETHER IN AN
ACTION OF CONTRACT, NEGLIGENCE OR OTHER TORTIOUS ACTION, ARISING OUT OF
OR IN CONNECTION WITH THE USE OR PERFORMANCE OF THIS SOFTWARE.
]=]
demo(Mindless)
