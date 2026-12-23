local Mindless = require(script.Parent:WaitForChild("Mindless"))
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
camera:Slider("field of view", 40, 100, math.round(workspace.CurrentCamera.FieldOfView), setFov)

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
	local e = Instance.new(class)
	e.Enabled = false
	e.Parent = script
	script.Destroying:Connect(function()
		e:Destroy()
	end)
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
