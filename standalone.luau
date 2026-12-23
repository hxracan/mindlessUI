local function demo(Mindless)
	local pink = Color3.fromRGB(255, 111, 144)
	local app = Mindless.new({
		Title = "mindless",
		Icon = "",
		Accent = pink,
		Opacity = 0.81,
		Wave = 1,
	})

	local look = app:Tab("appearance")
	look:Color("accent", pink, function(color)
		app:SetAccent(color)
	end)
	look:Slider("opacity", 40, 100, 81, function(n)
		app:SetOpacity(n / 100)
	end)

	local map = app:Tab("map")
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
	camera:Slider("field of view", 40, 100, math.clamp(math.round(if workspace.CurrentCamera then workspace.CurrentCamera.FieldOfView else 70), 40, 100), setFov)

	local lighting = game:GetService("Lighting")
	local world = app:Tab("world")
	world:Toggle("shadows", lighting.GlobalShadows, function(on)
		lighting.GlobalShadows = on
	end)
	world:Slider("hour", 0, 23, math.floor(lighting.ClockTime), function(n)
		lighting.ClockTime = n
	end)
	world:Slider("brightness", 0, 10, math.clamp(math.round(lighting.Brightness), 0, 10), function(n)
		lighting.Brightness = n
	end)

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
	return make(
		"TextLabel",
		parent,
		{
			Text = text,
			TextSize = size,
			TextColor3 = white,
			BackgroundTransparency = 1,
			Font = if bold then Enum.Font.GothamBold else Enum.Font.GothamMedium,
			TextXAlignment = Enum.TextXAlignment.Left,
			TextTruncate = Enum.TextTruncate.AtEnd,
			Size = UDim2.fromScale(1, 1),
		}
	)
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

local function geometry(width, height, count)
	local w, h = math.clamp(width, 180, 1080), math.clamp(height, 120, 660)
	local rows = math.max(1, math.ceil(count / 2))
	local head = if h < 340 then 48 else 64
	local step = math.min(108, (h - head - 4) / rows)
	local cardH = math.max(1, math.min(60, step - 5))
	local cardW = math.min(218, math.floor((w - 2 * math.min(18, w * 0.025) - math.min(100, w * 0.14)) / 2))
	local slots = {}
	for i = 1, count do
		local row = math.floor((i - 1) / 2)
		local inset = math.floor(
			math.min(18, w * 0.025)
				+ math.min(34, math.max(0, (w - 2 * cardW - 110) / 4)) * math.abs(math.cos((row + 0.5) * math.pi / rows))
		)
		local x = if i % 2 == 1 then inset else w - inset - cardW
		local y = head + (h - head - step * rows) / 2 + row * step + (step - cardH) / 2
		slots[i] = { x = x, y = math.round(y) }
	end
	return w, h, cardW, cardH, slots, head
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
	local surface = opt.Surface or rgb(20, 18, 29)
	local wave = opt.Wave or 1
	local w, h, cw, ch, slots, head
	local active, gesture, hidden, dead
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
		p.Active = true
		local stroke = make("UIStroke", p, { Color = white, Transparency = 0.76, Thickness = 1 })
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
				(g.touch and g.input == input) or (
					not g.touch and input.UserInputType == Enum.UserInputType.MouseMovement
				)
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
	local hub = panel(map, 21, 6)
	local title = label(hub, opt.Title or "mindless", 17, true)
	title.TextXAlignment = Enum.TextXAlignment.Center
	if opt.Icon and opt.Icon ~= "" then
		local icon =
			make("ImageLabel", hub, { Image = opt.Icon, BackgroundTransparency = 1, ScaleType = Enum.ScaleType.Fit })
		place(icon, 9, 5, 32, 32)
		place(title, 44, 0, 95, 42)
	else
		local mark = dot(hub, 8)
		mark.Position = px(17, 21)
		skin(function()
			mark.BackgroundColor3 = accent
		end)
	end
	local sheet = panel(map, 18, 10)
	sheet.Visible = false
	local bar = box(sheet)
	local heading = label(bar, "", 17, true)
	heading.Position = px(16, 0)
	heading.Size = UDim2.new(1, -20, 1, 0)
	local close = label(sheet, "×", 26, false)
	close.TextXAlignment = Enum.TextXAlignment.Center
	local function show(item)
		if active then
			active.body.Visible = false
		end
		active = item
		sheet.Visible = item ~= nil
		if item then
			heading.Text = item.name
			item.body.Visible = true
		end
		for _, t in items do
			t.paint()
		end
	end
	tap(close, function()
		show(nil)
	end)
	local function wire(t, bend)
		local x, y = t.card.Position.X.Offset, t.card.Position.Y.Offset + ch / 2
		local sx, sy = hub.Position.X.Offset + 74, hub.Position.Y.Offset + 21
		local side = if x + cw / 2 < sx then -1 else 1
		local ex = if side == -1 then x + cw else x
		local dx, dy = ex - sx, y - sy
		local a = math.min(math.abs(dx) * 0.24, 34) * wave
		local cp = Path2DControlPoint.new
		local zero = px(0, 0)
		t.path:SetControlPoints({
			cp(px(sx, sy), zero, px(dx * 0.28, dy * 0.12)),
			cp(
				px(sx + dx * 0.48 + side * a + (bend or 0), sy + dy * 0.49),
				px(-dx * 0.06, -dy * 0.22),
				px(dx * 0.06, dy * 0.22)
			),
			cp(px(ex, y), px(-dx * 0.55, 0), zero),
		})
		t.port.Position = UDim2.fromScale(if side == -1 then 1 else 0, 0.5)
	end
	local function redraw()
		for _, t in items do
			wire(t)
		end
	end
	function ui:SetWave(value)
		wave = math.clamp(value, 0, 2)
		redraw()
	end
	local function arrange()
		for _, t in items do
			local slot = t.free or slots[t.slot]
			place(t.card, slot.x, slot.y, cw, ch)
			t.num.Visible = cw >= 144
			local pad = if t.num.Visible then 43 else 13
			place(t.caption, pad, 0, cw - pad - 24, ch)
			t.caption.TextSize = if cw < 155 then 13 else 15
			wire(t)
		end
	end
	local function layout()
		finish(true)
		for _, t in items do
			t.free = nil
		end
		local size = root.AbsoluteSize
		if size.X < 1 or size.Y < 1 then
			size = Vector2.new(360, 640)
		end
		w, h, cw, ch, slots, head = geometry(size.X, size.Y, #items)
		map.Size = px(w, h)
		place(hub, (w - 148) / 2, (head - 42) / 2, 148, 42)
		local sw, sh = math.min(338, w - 14), math.min(376, h - head - 6)
		place(sheet, (w - sw) / 2, head + (h - head - sh) / 2, sw, sh)
		place(bar, 0, 0, sw - 48, 48)
		place(close, sw - 48, 0, 48, 48)
		arrange()
	end
	function ui:Reset()
		for i, t in items do
			t.slot = i
		end
		layout()
	end
	function ui:Minimize(value)
		finish(true)
		hidden = value
		show(nil)
		for _, t in items do
			t.card.Visible = not value
			t.path.Visible = not value
		end
	end
	local function drag(handle, target, onTap)
		capture(handle, function()
			local start = target.Position
			local moved = false
			return function(d)
				moved = moved or d.Magnitude > 6
				if not moved then
					return
				end
				local size = target.AbsoluteSize
				local top = if target == hub then 0 else head
				target.Position = px(
					math.clamp(start.X.Offset + d.X, 0, math.max(0, w - size.X)),
					math.clamp(
						start.Y.Offset + d.Y,
						top,
						if target == hub then head - 42 else math.max(top, h - size.Y)
					)
				)
				if target == hub then
					redraw()
				end
			end, function(cancel)
				if cancel then
					target.Position = start
					redraw()
				elseif not moved and onTap then
					onTap()
				end
			end
		end)
	end
	drag(hub, hub, function()
		ui:Minimize(not hidden)
	end)
	drag(bar, sheet)
	link(root:GetPropertyChangedSignal("AbsoluteSize"), layout)
	layout()

	function ui:Tab(name)
		assert(#items < 8, "mindless supports up to eight nodes per map")
		local tab = { name = name, slot = #items + 1 }
		table.insert(items, tab)
		local card, stroke = panel(map, 16, 3)
		tab.card = card
		tab.path = make("Path2D", map, { Thickness = 2, ZIndex = 1, Visible = not hidden })
		card.Visible = not hidden
		tab.num = label(card, string.format("%02d", #items), 12, true)
		tab.num.Position = px(13, 0)
		tab.caption = label(card, name, 15, true)
		local symbol = label(card, "+", 18, false)
		symbol.Size = UDim2.new(0, 22, 1, 0)
		symbol.Position = UDim2.new(1, -23, 0, 0)
		tab.port = dot(card, 7)
		function tab.paint()
			local selected = active == tab
			tab.num.TextColor3 = accent
			symbol.TextColor3 = if selected then accent else muted
			symbol.Text = if selected then "−" else "+"
			stroke.Color = if selected then accent else white
			stroke.Transparency = if selected then 0.1 else 0.78
			tab.path.Color3 = if selected then accent else accent:Lerp(surface, 0.36)
			tab.port.BackgroundColor3 = accent
		end
		skin(tab.paint)
		local body = make(
			"ScrollingFrame",
			sheet,
			{
				Visible = false,
				BackgroundTransparency = 1,
				BorderSizePixel = 0,
				Position = px(10, 48),
				Size = UDim2.new(1, -20, 1, -58),
				ScrollBarThickness = 3,
				CanvasSize = px(0, 0),
				ScrollingDirection = Enum.ScrollingDirection.Y,
			}
		)
		tab.body = body
		function tab:Open()
			ui:Minimize(false)
			show(tab)
		end
		capture(card, function()
			local start = card.Position
			local moving = false
			return function(d)
				moving = moving or d.Magnitude > 7
				if not moving then
					return
				end
				card.ZIndex = 5
				card.Position =
					px(math.clamp(start.X.Offset + d.X, 0, w - cw), math.clamp(start.Y.Offset + d.Y, head, h - ch))
				wire(tab, math.sin(d.Magnitude * 0.04) * 9)
			end, function(cancel)
				card.ZIndex = 3
				if moving then
					if not cancel then
						local best, dist = tab, math.huge
						local clear = true
						for _, other in items do
							local p = other.free or slots[other.slot]
							local dx, dy = p.x - card.Position.X.Offset, p.y - card.Position.Y.Offset
							if other ~= tab and math.abs(dx) < cw + 4 and math.abs(dy) < ch + 4 then
								clear = false
							end
							local delta = Vector2.new(dx, dy).Magnitude
							if delta < dist then
								best, dist = other, delta
							end
						end
						if clear then
							tab.free = { x = card.Position.X.Offset, y = card.Position.Y.Offset }
						elseif best ~= tab then
							tab.slot, best.slot = best.slot, tab.slot
							tab.free, best.free = best.free, tab.free
						end
					end
					arrange()
				elseif not cancel then
					if active == tab then
						show(nil)
					else
						show(tab)
					end
				end
			end
		end)
		layout()
		local height = 0
		local function row(text, size)
			local r = box(body, 10)
			r.BackgroundColor3 = white
			r.BackgroundTransparency = 0.945
			r.Size = UDim2.new(1, -5, 0, size)
			r.Position = px(0, height)
			height += size + 6
			body.CanvasSize = px(0, height)
			local l = label(r, text, 14, false)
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
			local function paint()
				track.BackgroundColor3 = if value then accent else rgb(91, 86, 103)
				knob.Position = px(if value then 31 else 11, 11)
			end
			skin(paint)
			tap(r, function()
				value = not value
				paint()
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
