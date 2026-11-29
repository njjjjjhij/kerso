local gui = inst("ScreenGui", {
	Name = "KersoGuard", ResetOnSpawn = false, IgnoreGuiInset = true,
	ZIndexBehavior = Enum.ZIndexBehavior.Sibling, DisplayOrder = 10000,
}, PG)

local btn = inst("TextButton", {
	Name = "GuardAuto", Position = UDim2.new(0, 22, 0.36, 0),
	Size = UDim2.fromOffset(168, 48), BackgroundColor3 = C.win,
	AutoButtonColor = false, BorderSizePixel = 0, Text = "",
	ClipsDescendants = true, Parent = gui,
})
round(btn, 12)
edge(btn, C.line, 1, 0.1)
inst("UIGradient", {
	Color = ColorSequence.new({
		ColorSequenceKeypoint.new(0, Color3.fromRGB(29, 32, 38)),
		ColorSequenceKeypoint.new(1, Color3.fromRGB(18, 20, 24)),
	}),
	Rotation = 90,
}, btn)

local dot = inst("Frame", {
	Size = UDim2.fromOffset(9, 9), Position = UDim2.new(0, 14, 0, 20),
	BackgroundColor3 = C.off, BorderSizePixel = 0, Parent = btn,
})
round(dot, 5)
local dotEdge = edge(dot, C.accent, 1, 0.7)

local title = inst("TextLabel", {
	Size = UDim2.new(0, 110, 0, 14), Position = UDim2.new(0, 30, 0, 11),
	BackgroundTransparency = 1, Font = Enum.Font.GothamBlack, TextSize = 11,
	TextColor3 = C.text, TextXAlignment = Enum.TextXAlignment.Left,
	Text = "GUARD AUTO", Parent = btn,
})

local sub = inst("TextLabel", {
	Size = UDim2.new(1, -42, 0, 12), Position = UDim2.new(0, 30, 0, 25),
	BackgroundTransparency = 1, Font = Enum.Font.GothamMedium, TextSize = 9,
	TextColor3 = C.dim, TextXAlignment = Enum.TextXAlignment.Left,
	TextTruncate = Enum.TextTruncate.AtEnd, Text = "tap to arm", Parent = btn,
})

local badge = inst("TextLabel", {
	Size = UDim2.fromOffset(26, 14), Position = UDim2.new(1, -34, 0, 11),
	BackgroundTransparency = 1, Font = Enum.Font.GothamBlack, TextSize = 9,
	TextColor3 = C.dim, TextXAlignment = Enum.TextXAlignment.Right, Text = "",
	Parent = btn,
})

local bar = inst("Frame", {
	Size = UDim2.new(0, 0, 0, 2), Position = UDim2.new(0, 0, 1, -2),
	BackgroundColor3 = C.accent, BorderSizePixel = 0, Parent = btn,
})

local function paint()
	local on = G.on
	dot.BackgroundColor3 = on and C.accent or C.off
	dotEdge.Transparency = on and 0.2 or 0.65
	sub.TextColor3 = on and C.accent or C.dim
	badge.TextColor3 = on and C.accent or C.dim
	badge.Text = (on and G.blocks > 0) and tostring(G.blocks) or ""
end

local function setOn(v)
	G.on = v
	if v then
		if not G.saved then
			local h = hum()
			if h then
				G.saved = h.WalkSpeed
			end
		end
		G.lost, G.blocks = 0, 0
		G.phase = "arming"
		tw(btn, 0.14, { BackgroundColor3 = C.card })
	else
		stopAll()
		G.phase = "off"
		sub.Text = "tap to arm"
		tw(btn, 0.14, { BackgroundColor3 = C.win })
	end
	paint()
end

local drag, moved = false, 0
local startIn, startPos = Vector2.zero, UDim2.new()
bind(btn.InputBegan, function(input)
	if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
		drag, moved = true, 0
		startIn = Vector2.new(input.Position.X, input.Position.Y)
		startPos = btn.Position
	end
end)
bind(UIS.InputChanged, function(input)
	if not drag then
		return
	end
	if input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch then
		local d = Vector2.new(input.Position.X, input.Position.Y) - startIn
		moved = math.max(moved, d.Magnitude)
		if moved > 4 then
			btn.Position = UDim2.new(0, startPos.X.Offset + d.X, 0, startPos.Y.Offset + d.Y)
		end
	end
end)
bind(UIS.InputEnded, function(input)
	if not drag then
		return
	end
	if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
		drag = false
		if moved <= 4 then
			setOn(not G.on)
		end
	end
end)

task.spawn(function()
	while gui.Parent do
		if G.on then
			sub.Text = G.phase
			local pct = (G.hold > 0 and CFG.hold > 0) and math.clamp(G.hold / CFG.hold, 0, 1) or 0
			bar.Size = UDim2.new(pct, 0, 0, 2)
			badge.Text = G.blocks > 0 and tostring(G.blocks) or ""
		else
			bar.Size = UDim2.new(0, 0, 0, 2)
		end
		task.wait(0.1)
	end
end)

heartbeat = RunService.Heartbeat:Connect(onHeart)

bind(LP.CharacterAdded, function()
	task.wait(0.4)
	G.saved, G.air, G.move, G.sawBall = nil, 0, Vector3.zero, false
end)

paint()

local function unload()
	if heartbeat then
		heartbeat:Disconnect()
	end
	G.on = false
	stopAll()
	for _, c in ipairs(conns) do
		pcall(function()
			c:Disconnect()
		end)
	end
	conns = {}
	pcall(function()
		gui:Destroy()
	end)
	if _G.KersoGuard and _G.KersoGuard.unload == unload then
		_G.KersoGuard = nil
	end
end

_G.KersoGuard = {
	unload = unload,
	cfg = CFG,
	state = G,
	on = function()
		setOn(true)
	end,
	off = function()
		setOn(false)
	end,
}
