local function demo(Mindless)
	local pink = Color3.fromRGB(255, 111, 144)
	local app = Mindless.new({
		Title = "mindless",
		Icon = "",
		Accent = pink,
		Opacity = 0.81,
		Wave = 1,
		Motion = true,
		ThirdPerson = true,
		Cursor = true,
	})

	local lighting = game:GetService("Lighting")
	local world = app:Tab("visuals")
	world:Toggle("shadows", lighting.GlobalShadows, function(on)
		lighting.GlobalShadows = on
	end)
	world:Slider("hour", 0, 23, math.floor(lighting.ClockTime), function(n)
		lighting.ClockTime = n
	end)
	world:Slider("brightness", 0, 10, math.clamp(math.round(lighting.Brightness), 0, 10), function(n)
		lighting.Brightness = n
	end)

	local look = app:Tab("appearance")
	local function tint(color)
		app:SetAccent(color)
	end
	look:Color("accent", pink, tint, tint)
	look:Slider("opacity", 40, 100, 81, function(n)
		app:SetOpacity(n / 100)
	end)

	local map = app:Tab("map")
	map:Toggle("motion", true, function(on)
		app:SetMotion(on)
	end)
	map:Slider("curve", 0, 200, 100, function(n)
		app:SetWave(n / 100)
	end)
	map:Button("restore positions", function()
		app:Reset()
	end)
	map:Button("minimize", function()
		app:Minimize(true)
	end)

	local themes = app:Tab("themes")
	for _, preset in
		{
			{ "rose milk", "ff6f90", "14121d" },
			{ "sea glass", "64ebcd", "0c2126" },
			{ "moonlight", "b7a2ff", "1c1830" },
			{ "apricot", "ffbc80", "271b18" },
		}
	do
		themes:Button(preset[1], function()
			app:SetSurface(Color3.fromHex(preset[3]))
			app:SetAccent(Color3.fromHex(preset[2]))
		end)
	end

	local camera = app:Tab("camera")
	local function setFov(n)
		local cam = workspace.CurrentCamera
		if cam then
			cam.FieldOfView = n
		end
	end
	camera:Slider(
		"field of view",
		40,
		100,
		math.clamp(math.round(if workspace.CurrentCamera then workspace.CurrentCamera.FieldOfView else 70), 40, 100),
		setFov
	)

	local function effect(class)
		local e = app:Own(Instance.new(class))
		e.Enabled = false
		return e
	end
	local bloom = effect("BloomEffect")
	local glow = app:Tab("bloom")
	glow:Toggle("glow", false, function(on)
		bloom.Enabled = on
		bloom.Parent = lighting
	end)
	glow:Slider("intensity", 0, 100, math.round(bloom.Intensity * 100), function(n)
		bloom.Intensity = n / 100
	end)
	glow:Slider("radius", 0, 56, math.round(bloom.Size), function(n)
		bloom.Size = n
	end)

	local grade = effect("ColorCorrectionEffect")
	local film = app:Tab("film")
	film:Toggle("color grade", false, function(on)
		grade.Enabled = on
		grade.Parent = lighting
	end)
	film:Slider("contrast", -100, 100, 0, function(n)
		grade.Contrast = n / 100
	end)
	film:Slider("saturation", -100, 100, 0, function(n)
		grade.Saturation = n / 100
	end)

	local sky = app:Tab("sky")
	sky:Color("ambient", lighting.Ambient, function(c)
		lighting.Ambient = c
	end)
	sky:Color("outdoors", lighting.OutdoorAmbient, function(c)
		lighting.OutdoorAmbient = c
	end)
	return app
end

local Input = game:GetService("UserInputService")
local Players = game:GetService("Players")
local Mindless = {}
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
		DisplayOrder = opt.DisplayOrder or 10,
		ZIndexBehavior = Enum.ZIndexBehavior.Sibling,
	})
	local root = box(gui)
	root.Size = UDim2.fromScale(1, 1)
	local map = box(root)
	map.AnchorPoint = Vector2.new(0.5, 0.5)
	map.Position = UDim2.fromScale(0.5, 0.5)
	local ui, items, skins, connections = {}, {}, {}, {}
	local accent = opt.Accent or rgb(255, 111, 144)
	local opacity = math.clamp(opt.Opacity or 0.81, 0.4, 1)
	local surface = opt.Surface or rgb(36, 31, 43)
	local wave = opt.Wave or 1
	local w, h, cw, ch
	local gesture, hidden, dead
	local function link(signal, fn)
		table.insert(connections, signal:Connect(fn))
	end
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
		opacity = math.clamp(n, 0.4, 1)
		refresh()
	end
	function ui:SetSurface(color)
		surface = color
		refresh()
	end
	local function panel(parent, r, z)
		local p = box(parent, r, z)
		make("UIGradient", p, {
			Rotation = 75,
			Color = ColorSequence.new(rgb(255, 250, 255), rgb(184, 183, 210)),
			Transparency = NumberSequence.new(0.065, 0),
		})
		p.Active = true
		local stroke = make("UIStroke", p, { Color = white, Transparency = 0.61, Thickness = 1 })
		skin(function()
			p.BackgroundColor3 = surface
			p.BackgroundTransparency = 1 - opacity
		end)
		return p, stroke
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
	local function tap(o, fn)
		capture(o, function()
			local moved = false
			return function(d)
				moved = moved or d.Magnitude > 9
			end, function(cancel)
				if not cancel and not moved then
					fn()
				end
			end
		end)
	end
	local Run = game:GetService("RunService")
	local Tween = game:GetService("TweenService")
	local player = Players.LocalPlayer
	local motion = opt.Motion ~= false
	local page, elapsed, tickTime = 1, 0, 0
	local compact, diameter, bottom
	local saved, pointerGui, pointer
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
				duration or 0.2,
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
	local modal = make("TextButton", root, {
		Text = "",
		Modal = true,
		Selectable = false,
		AutoButtonColor = false,
		Size = px(1, 1),
		BackgroundTransparency = 1,
	})
	if Input.MouseEnabled and opt.Cursor ~= false then
		pointerGui = make("ScreenGui", gui.Parent, {
			Name = "mindless pointer",
			ResetOnSpawn = false,
			ScreenInsets = Enum.ScreenInsets.None,
			DisplayOrder = gui.DisplayOrder + 1,
		})
		pointer = box(pointerGui)
		pointer.Size = px(36, 36)
		local mini = logo(pointer, 28)
		mini.Position = px(4, 4)
		local tip = dot(pointer, 5)
		tip.BackgroundColor3 = white
		make("UIStroke", tip, { Thickness = 1, Color = surface })
	end
	local function release()
		if not saved then
			return
		end
		local s = saved
		saved = nil
		if s.camera then
			player.CameraMinZoomDistance = s.min
			player.CameraMaxZoomDistance = s.max
			player.CameraMode = s.mode
		end
		if s.mouse then
			Input.MouseBehavior = s.behavior
			Input.MouseIconEnabled = s.icon
		end
	end
	local function acquire()
		if saved then
			return
		end
		saved = {
			camera = opt.ThirdPerson ~= false,
			mouse = Input.MouseEnabled,
			mode = player.CameraMode,
			min = player.CameraMinZoomDistance,
			max = player.CameraMaxZoomDistance,
			behavior = Input.MouseBehavior,
			icon = Input.MouseIconEnabled,
		}
		if saved.camera then
			player.CameraMode = Enum.CameraMode.Classic
			player.CameraMaxZoomDistance = math.max(saved.max, 18)
			player.CameraMinZoomDistance = math.max(saved.min, 5)
		end
	end
	local hub, hubStroke = panel(map, 100, 7)
	local title = label(hub, opt.Title or "mindless", 18, true)
	title.TextXAlignment = Enum.TextXAlignment.Center
	local emblem = logo(hub, 84)

	local dock = panel(map, 28, 9)
	local buttons = {}
	local function center(o)
		o.TextXAlignment = Enum.TextXAlignment.Center
		return o
	end
	local function tool(text)
		local btn = center(label(dock, text, 14, true))
		table.insert(buttons, btn)
		link(btn.MouseEnter, function()
			animate(btn, { TextColor3 = accent })
		end)
		link(btn.MouseLeave, function()
			animate(btn, { TextColor3 = white })
		end)
		return btn
	end
	local prev = tool("‹")
	local counter = tool("1 / 2")
	local nextPage = tool("›")
	local reset = tool("↻")
	local fold = tool("−")
	prev.TextSize = 27
	nextPage.TextSize = 27
	reset.TextSize = 23
	fold.TextSize = 24
	local function hover(o, stroke)
		link(o.MouseEnter, function()
			animate(stroke, { Transparency = 0.14, Color = accent }, 0.14)
		end)
		link(o.MouseLeave, function()
			animate(stroke, { Transparency = 0.61, Color = white }, 0.24)
		end)
	end
	hover(hub, hubStroke)
	local function rewire(t)
		if not t.card.Visible then
			return
		end
		local pos = t.card.Position
		local x, y = pos.X.Offset, pos.Y.Offset + t.card.Size.Y.Offset / 2
		local sx, sy = hub.Position.X.Offset + diameter / 2, hub.Position.Y.Offset + diameter / 2
		local side = if x + cw / 2 < sx then -1 else 1
		local ex = if side == -1 then x + cw else x
		if compact and t.expanded then
			ex = x + cw / 2
			y = pos.Y.Offset
		end
		local theta = math.atan2(y - sy, ex - sx)
		sx += math.cos(theta) * diameter * 0.48
		sy += math.sin(theta) * diameter * 0.48
		local dx, dy = ex - sx, y - sy
		local len = math.max(1, math.sqrt(dx * dx + dy * dy))
		local amp = math.min(13, len * 0.085) * wave
		local cp = Path2DControlPoint.new
		local points = {}
		for j = 0, 4 do
			local f = j / 4
			local k = f * f * (3 - 2 * f)
			local wobble = math.sin(f * math.pi) * math.sin(elapsed * 2.7 + t.slot * 1.6 + f * 7.7) * amp
			local ax = sx + dx * f - dy / len * wobble
			local ay = sy + dy * k + dx / len * wobble
			local vx, vy = dx / 11, dy * f * (1 - f) * 0.55
			points[j + 1] = cp(px(ax, ay), px(-vx, -vy), px(vx, vy))
		end
		t.path:SetControlPoints(points)
		t.port.Position = if compact and t.expanded
			then UDim2.fromScale(0.5, 0)
			else UDim2.fromScale(if side == -1 then 1 else 0, 0.5)
	end
	local function redraw()
		for _, t in items do
			rewire(t)
		end
	end
	function ui:SetWave(n)
		wave = math.clamp(n, 0, 2)
		redraw()
	end
	local layout
	local function overlaps(card, other)
		local x, y = card.Position.X.Offset, card.Position.Y.Offset
		local a, b = other.Position.X.Offset, other.Position.Y.Offset
		return x < a + other.Size.X.Offset + 4
			and x + card.Size.X.Offset + 4 > a
			and y < b + other.Size.Y.Offset + 4
			and y + card.Size.Y.Offset + 4 > b
	end
	local free = {}
	local function move(handle, target, click)
		capture(handle, function()
			local origin = target.Position
			local moved = false
			local z = target.ZIndex
			local lastX = 0
			return function(d)
				if not moved and d.Magnitude < 6 then
					return
				end
				moved = true
				target.ZIndex = 11
				if motion then
					target.Rotation = math.clamp((d.X - lastX) * 0.27, -4, 4)
					lastX = d.X
				end
				local xmax = math.max(0, w - target.Size.X.Offset)
				local ymax = math.max(0, bottom - target.Size.Y.Offset)
				target.Position =
					px(math.clamp(origin.X.Offset + d.X, 0, xmax), math.clamp(origin.Y.Offset + d.Y, 0, ymax))
				redraw()
			end, function(cancel)
				target.ZIndex = z
				if moved then
					animate(target, { Rotation = 0 }, 0.36, true)
				end
				if not moved then
					if not cancel then
						click()
					end
					return
				end
				local blocked = target ~= hub and overlaps(target, hub)
				for _, other in items do
					if other.card.Visible and target ~= other.card and overlaps(target, other.card) then
						blocked = true
					end
				end
				if cancel or blocked then
					target.Position = origin
				else
					free[target] = target.Position
				end
				redraw()
			end
		end)
	end
	local function pulse(scale)
		if not motion then
			return
		end
		scale.Scale = 0.9
		animate(scale, { Scale = 1 }, 0.33, true)
	end
	local function pages()
		return math.max(1, math.ceil(#items / 4))
	end
	local function selectPage(n)
		page = (n - 1) % pages() + 1
		layout(true)
	end
	tap(prev, function()
		selectPage(page - 1)
	end)
	tap(nextPage, function()
		selectPage(page + 1)
	end)
	tap(counter, function()
		selectPage(page + 1)
	end)
	tap(reset, function()
		ui:Reset()
	end)
	tap(fold, function()
		ui:Minimize(true)
	end)
	move(hub, hub, function()
		ui:Minimize(not hidden)
	end)
	function ui:Reset()
		table.clear(free)
		layout(true)
	end
	function ui:Minimize(value)
		finish(true)
		hidden = value
		if value then
			release()
		else
			acquire()
		end
		layout(true)
	end
	layout = function(pop)
		finish(true)
		local size = root.AbsoluteSize
		if not pop then
			table.clear(free)
		end
		if size.X < 1 or size.Y < 1 then
			size = Vector2.new(1024, 700)
		end
		w = math.clamp(size.X, 220, 1280)
		h = math.clamp(size.Y, 180, 820)
		map.Size = px(w, h)
		compact = w < 800 or h < 460
		local short = h < 370
		local dh = if short then 40 else 50
		bottom = h - dh - 14
		diameter = if hidden
			then 54
			elseif compact then (if short then 48 else 64)
			else math.clamp(math.floor(w * 0.14), 105, 170)
		cw = if compact then math.min(225, math.floor((w - 28) / 2)) else math.min(342, math.floor(w * 0.34))
		ch = if short then 42 else 54
		place(hub, (w - diameter) / 2, if hidden or compact then 3 else (bottom - diameter) / 2, diameter, diameter)
		title.Visible = not hidden and not compact
		place(title, 0, diameter * 0.66, diameter, diameter * 0.19)
		title.TextSize = math.max(13, math.floor(diameter * 0.135))
		local es = diameter * (if title.Visible then 0.58 else 0.72)
		emblem.Position = px((diameter - es) / 2, if title.Visible then diameter * 0.09 else (diameter - es) / 2)

		emblem:FindFirstChildOfClass("UIScale").Scale = es / 84
		modal.Visible = not hidden
		dock.Visible = not hidden
		if pointerGui then
			pointerGui.Enabled = not hidden
		end
		local step = math.min(52, (w - 16) / 5)
		place(dock, (w - step * 5) / 2, h - dh - 6, step * 5, dh)
		for i, btn in buttons do
			place(btn, (i - 1) * step, 0, step, dh)
		end
		counter.Text = page .. " / " .. pages()
		local open
		for _, t in items do
			if t.group == page and t.expanded and not open then
				open = t
			end
		end
		if compact and open then
			for _, t in items do
				if t.group == page and t ~= open then
					t.expanded = false
				end
			end
		end
		local focus = compact and open ~= nil
		if focus then
			cw = math.min(w - 18, 360)
		end
		for _, t in items do
			local visible = not hidden and page == t.group and (not focus or t == open)
			t.card.Visible = visible
			t.path.Visible = visible
			if not visible then
				continue
			end
			local side = (t.slot - 1) % 2
			local x, y, hh
			if compact then
				if focus then
					x = (w - cw) / 2
					y = diameter + 10
					hh = math.min(t.height + ch + 10, math.max(ch + 38, bottom - y))
				else
					x = if side == 0 then 8 else w - 8 - cw
					local gap = math.max(0, (bottom - diameter - 12 - 2 * ch) / 3)
					y = diameter + 10 + gap + math.floor((t.slot - 1) / 2) * (ch + gap)
					hh = ch
				end
			else
				local inset = math.floor((w - 2 * cw - diameter) * 0.23)
				x = if side == 0 then inset else w - inset - cw
				local partner = items[t.index + (if t.slot <= 2 then 2 else -2)]
				local function desired(item)
					return if item and item.expanded then math.min(item.height + ch + 10, bottom - ch - 42) else ch
				end
				hh = desired(t)
				local other = desired(partner)
				local gap = math.clamp((bottom - hh - other) * 0.34, 18, 80)
				y = (bottom - hh - other - gap) / 2
				if t.slot > 2 then
					y += other + gap
				end
			end
			place(t.card, x, y, cw, hh)
			place(t.header, 0, 0, cw, ch)
			place(t.caption, if cw < 175 then 12 else 46, 0, cw - (if cw < 175 then 36 else 90), ch)
			t.caption.TextSize = if cw < 175 then 14 else 18
			t.glyph.Visible = cw >= 175
			t.symbol.Text = if t.expanded then "−" else "+"
			t.body.Visible = t.expanded
			t.body.Position = px(9, ch)
			t.body.Size = UDim2.new(1, -18, 1, -ch - 7)
			t.divider.Visible = t.expanded
			t.divider.Position = px(0, ch - 1)
			t.scale.Scale = 1
			if pop then
				pulse(t.scale)
				if motion and t.expanded then
					t.body.Position = px(9, ch + 11)
					animate(t.body, { Position = px(9, ch) }, 0.26)
				end
			end
			rewire(t)
		end
		if not hidden then
			local function restore(o)
				local p = free[o]
				if not p or not o.Visible then
					return
				end
				local original = o.Position
				o.Position = p
				local valid = p.X.Offset + o.Size.X.Offset <= w and p.Y.Offset + o.Size.Y.Offset <= bottom
				if o ~= hub and overlaps(o, hub) then
					valid = false
				end
				for _, t in items do
					if t.card.Visible and t.card ~= o and overlaps(o, t.card) then
						valid = false
					end
				end
				if not valid then
					o.Position = original
				end
			end
			restore(hub)
			for _, t in items do
				restore(t.card)
			end
			redraw()
		end
	end
	make("UIScale", emblem, { Scale = 1 })
	link(root:GetPropertyChangedSignal("AbsoluteSize"), function()
		layout(false)
	end)
	link(Input.InputBegan, function(input, processed)
		if gui.Enabled and not gesture and not processed and input.KeyCode == Enum.KeyCode.RightShift then
			ui:Minimize(not hidden)
		end
	end)
	local function frame(dt)
		if dead or hidden or not gui.Enabled then
			return
		end
		if Input.MouseEnabled then
			local mouse = Input:GetLastInputType() ~= Enum.UserInputType.Touch
			if mouse then
				Input.MouseBehavior = Enum.MouseBehavior.Default
			end
			if pointer then
				local p = Input:GetMouseLocation()
				pointer.Position = px(p.X, p.Y)
				pointer.Visible = mouse
				Input.MouseIconEnabled = not mouse
			end
		end
		if motion then
			elapsed += dt
			tickTime += dt
			if tickTime > 1 / 40 then
				tickTime = 0
				redraw()
				emblem.Rotation = math.sin(elapsed * 1.8) * 3
			end
		end
	end
	link(gui:GetPropertyChangedSignal("Enabled"), function()
		if pointerGui then
			pointerGui.Enabled = gui.Enabled and not hidden
		end
		if not gui.Enabled then
			finish(true)
			release()
		elseif not hidden then
			acquire()
		end
	end)
	local renderKey = "mindless-" .. game:GetService("HttpService"):GenerateGUID(false)
	Run:BindToRenderStep(renderKey, Enum.RenderPriority.Camera.Value + 1, frame)
	acquire()
	layout(false)

	local function pictogram(parent, index)
		local icon = box(parent)
		icon.Size = px(24, 24)
		icon.Position = UDim2.new(0, 13, 0.5, -12)
		local function line(points, closed)
			local path = make("Path2D", icon, { Thickness = 1.8, Color3 = white, Closed = closed or false })
			local list = {}
			for i = 1, #points, 2 do
				table.insert(list, Path2DControlPoint.new(px(points[i], points[i + 1]), px(0, 0), px(0, 0)))
			end
			path:SetControlPoints(list)
		end
		local function circle(x, y, r)
			local c = dot(icon, r * 2)
			c.BackgroundTransparency = 1
			c.Position = px(x, y)
			make("UIStroke", c, { Thickness = 1.7, Color = white })
		end
		if index == 1 then
			line({ 2, 12, 5, 8, 9, 6, 15, 6, 19, 8, 22, 12, 19, 16, 15, 18, 9, 18, 5, 16 }, true)
			circle(12, 12, 3)
		elseif index == 2 then
			circle(12, 12, 9)
			for _, p in { { 8, 9 }, { 12, 7 }, { 16, 10 }, { 10, 15 } } do
				circle(p[1], p[2], 1)
			end
		elseif index == 3 then
			line({ 6, 16, 11, 8, 18, 16 })
			circle(5, 18, 2.5)
			circle(12, 6, 2.5)
			circle(19, 18, 2.5)
		elseif index == 4 then
			line({ 12, 2, 22, 8, 12, 14, 2, 8 }, true)
			line({ 2, 12, 12, 18, 22, 12 })
			line({ 2, 16, 12, 22, 22, 16 })
		elseif index == 5 then
			line({ 2, 7, 7, 7, 9, 4, 15, 4, 17, 7, 22, 7, 22, 20, 2, 20 }, true)
			circle(12, 13, 4)
		elseif index == 6 then
			circle(12, 12, 4)
			for i = 0, 7 do
				local a = i * math.pi / 4
				local x, y = math.cos(a), math.sin(a)
				line({ 12 + x * 7, 12 + y * 7, 12 + x * 10, 12 + y * 10 })
			end
		elseif index == 7 then
			line({ 3, 4, 21, 4, 21, 20, 3, 20 }, true)
			for _, x in { 7, 17 } do
				line({ x, 4, x, 20 })
			end
		else
			line({ 2, 19, 9, 7, 13, 13, 16, 10, 22, 19 }, true)
			circle(17, 5, 2)
		end
		return icon
	end
	function ui:Tab(name)
		assert(#items < 8, "mindless supports up to eight nodes per map")
		local i = #items + 1
		local tab = {
			name = name,
			index = i,
			group = math.ceil(i / 4),
			slot = (i - 1) % 4 + 1,
			height = 0,
			expanded = i <= 2 and not compact,
		}
		table.insert(items, tab)
		local card, stroke = panel(map, 19, 3)
		tab.card = card
		tab.scale = make("UIScale", card, { Scale = 1 })
		hover(card, stroke)
		tab.path = make("Path2D", map, { Thickness = 2, ZIndex = 1 })
		tab.header = box(card)
		tab.glyph = pictogram(tab.header, i)
		tab.caption = label(tab.header, name, 18, true)
		tab.symbol = center(label(tab.header, "−", 22, false))
		tab.symbol.Size = UDim2.new(0, 36, 1, 0)
		tab.symbol.Position = UDim2.new(1, -38, 0, 0)
		tab.divider = box(card)
		tab.divider.BackgroundTransparency = 0.81
		tab.divider.BackgroundColor3 = white
		tab.divider.Size = UDim2.new(1, 0, 0, 1)
		tab.port = dot(card, 10)
		local rim = make("UIStroke", tab.port, { Thickness = 2 })
		skin(function()
			tab.path.Color3 = accent
			tab.port.BackgroundColor3 = surface
			rim.Color = accent
		end)
		local body = make("ScrollingFrame", card, {
			BackgroundTransparency = 1,
			BorderSizePixel = 0,
			ScrollBarThickness = 3,
			CanvasSize = px(0, 0),
			ScrollingDirection = Enum.ScrollingDirection.Y,
		})
		tab.body = body
		function tab:Open()
			page = tab.group
			for _, other in items do
				if other.group == page and (compact or other.slot % 2 == tab.slot % 2) then
					other.expanded = false
				end
			end
			tab.expanded = true
			if hidden then
				ui:Minimize(false)
			else
				layout(true)
			end
		end
		move(tab.header, card, function()
			if tab.expanded then
				tab.expanded = false
				layout(true)
			else
				tab:Open()
			end
		end)
		layout(false)

		local height = 0
		local function row(text, size)
			local r = box(body, 10)
			r.BackgroundColor3 = white
			r.BackgroundTransparency = 0.965
			r.Size = UDim2.new(1, -5, 0, size)
			r.Position = px(0, height)
			height += size + 6
			body.CanvasSize = px(0, height)
			tab.height = height
			layout(false)
			local l = label(r, text, 16, false)
			l.Position = px(11, 0)
			l.Size = UDim2.new(1, -88, 0, 44)
			return r, l
		end
		function tab:Button(text, fn)
			local r, l = row(text, 46)
			l.Size = UDim2.new(1, -22, 1, 0)
			l.TextXAlignment = Enum.TextXAlignment.Center
			skin(function()
				l.TextColor3 = accent
			end)
			tap(r, fn)
		end
		function tab:Toggle(text, value, fn)
			local r = row(text, 46)
			local track = box(r, 12)
			track.BackgroundTransparency = 0
			track.Position = UDim2.new(1, -53, 0, 12)
			track.Size = px(42, 22)
			local knob = dot(track, 16)
			knob.BackgroundColor3 = white
			local function paint(slide)
				local pos = px(if value then 31 else 11, 11)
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
			tap(r, function()
				value = not value
				paint(true)
				fn(value)
			end)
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
			local r = row(text, 76)
			local n = label(r, tostring(value), 14, true)
			n.Position = UDim2.new(1, -76, 0, 0)
			n.Size = px(64, 44)
			n.TextXAlignment = Enum.TextXAlignment.Right
			local hit = box(r)
			hit.Position = px(15, 34)
			hit.Size = UDim2.new(1, -30, 0, 42)
			local track = box(hit, 3)
			track.Size = UDim2.new(1, 0, 0, 4)
			track.Position = px(0, 19)
			track.BackgroundTransparency = 0.72
			local fill = box(track, 3)
			fill.BackgroundTransparency = 0
			local knob = dot(fill, 14)
			knob.Position = UDim2.fromScale(1, 0.5)
			knob.BackgroundColor3 = white
			skin(function()
				fill.BackgroundColor3 = accent
				n.TextColor3 = accent
			end)
			fill.Size = UDim2.fromScale((value - lo) / (hi - lo), 1)
			scrub(hit, function(x)
				local nextValue = math.round(lo + x * (hi - lo))
				if value == nextValue then
					return
				end
				value = nextValue
				fill.Size = UDim2.fromScale((value - lo) / (hi - lo), 1)
				n.Text = tostring(value)
				fn(value)
			end)
		end

		function tab:Color(text, color, commit, preview)
			local r = row(text, 200)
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
		end
		return tab
	end
	local owned = {}
	function ui:Own(instance)
		assert(not dead, "map is closed")
		table.insert(owned, instance)
		return instance
	end
	local function cleanup()
		if dead then
			return
		end
		dead = true
		Run:UnbindFromRenderStep(renderKey)
		release()
		if pointerGui then
			pointerGui:Destroy()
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
	return ui
end
demo(Mindless)
