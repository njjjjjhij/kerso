--[[
	Kerso Guard | Basketball Duels
	loadstring(game:HttpGet("https://raw.githubusercontent.com/njjjjjhij/kerso/main/guard.lua"))()

	tap the GUARD AUTO button to arm. tap again to disarm.
	block = K, slide = L, steal = J (pc). mobile keeps its on screen buttons,
	the script taps the game's own block button if it finds one.
--]]

if _G.KersoGuard and type(_G.KersoGuard.unload) == "function" then
	pcall(_G.KersoGuard.unload)
end

local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local UIS = game:GetService("UserInputService")
local TweenService = game:GetService("TweenService")
local VIM = game:GetService("VirtualInputManager")
local RS = game:GetService("ReplicatedStorage")
local World = game:GetService("Workspace")

local LP = Players.LocalPlayer
local PG = LP:WaitForChild("PlayerGui")

local PLACE = 134954408729617

local function inst(class, props, parent)
	local o = Instance.new(class)
	for k, v in pairs(props or {}) do
		o[k] = v
	end
	if parent then
		o.Parent = parent
	end
	return o
end

local function round(o, r)
	return inst("UICorner", { CornerRadius = UDim.new(0, r or 6) }, o)
end

local function edge(o, color, thick, alpha)
	return inst("UIStroke", {
		Color = color,
		Thickness = thick or 1,
		Transparency = alpha or 0,
		ApplyStrokeMode = Enum.ApplyStrokeMode.Border,
	}, o)
end

local function tw(o, t, props, style, dir)
	return TweenService:Create(o, TweenInfo.new(t, style or Enum.EasingStyle.Quad, dir or Enum.EasingDirection.Out), props):Play()
end

local conns = {}
local function bind(sig, fn)
	local c = sig:Connect(fn)
	conns[#conns + 1] = c
	return c
end

local C = {
	win = Color3.fromRGB(17, 18, 22),
	card = Color3.fromRGB(24, 26, 31),
	line = Color3.fromRGB(38, 42, 49),
	text = Color3.fromRGB(233, 237, 243),
	dim = Color3.fromRGB(138, 145, 158),
	accent = Color3.fromRGB(45, 212, 191),
	bad = Color3.fromRGB(244, 92, 92),
	off = Color3.fromRGB(70, 76, 86),
}

-- tune here if you want it tighter or looser
local CFG = {
	dist = 3.2, -- how far in front of the handler you sit
	lunge = 1.7, -- how close you step when they rise
	speed = 26, -- walk speed while guarding
	face = true, -- keep your body turned at the handler
	hold = 0.22, -- how long the block is held
	cd = 0.3, -- cooldown between blocks
	airMax = 0.7, -- airborne this long with the ball = real shot (fake filter)
	key = Enum.KeyCode.K,
	gui = true, -- also tap the game's on screen block button
	remote = true, -- also try block remotes (silent fallback)
}

local G = {
	on = false,
	target = nil,
	phase = "off",
	air = 0,
	hold = 0,
	cd = 0,
	lost = 0,
	heldLast = false,
	blocks = 0,
	saved = nil,
	move = Vector3.zero,
}

local function char()
	return LP.Character
end

local function hum()
	local c = char()
	return c and c:FindFirstChildOfClass("Humanoid") or nil
end

local function root()
	local c = char()
	return c and c:FindFirstChild("HumanoidRootPart") or nil
end

local function handOf(c)
	return c:FindFirstChild("RightHand") or c:FindFirstChild("LeftHand") or c:FindFirstChild("HumanoidRootPart")
end

local function alive(p)
	local c = p and p.Character
	local h = c and c:FindFirstChildOfClass("Humanoid")
	return c, h, (c and c:FindFirstChild("HumanoidRootPart")), (h and h.Health > 0)
end

-- =========================================================
-- world reads
-- =========================================================

local ballCache, ballAt = nil, 0

local function findBall()
	if ballCache and ballCache.Parent then
		return ballCache
	end
	local t = os.clock()
	if t - ballAt < 0.5 then
		return nil
	end
	ballAt = t
	ballCache = nil
	for _, d in ipairs(World:GetDescendants()) do
		if d:IsA("BasePart") then
			local n = d.Name:lower()
			if n:find("ball") and not n:find("hitbox") and not n:find("display") then
				ballCache = d
				return d
			end
		end
	end
	for _, d in ipairs(World:GetDescendants()) do
		if d:IsA("Model") then
			local n = d.Name:lower()
			if n:find("ball") then
				local p = d.PrimaryPart or d:FindFirstChildWhichIsA("BasePart")
				if p then
					ballCache = p
					return p
				end
			end
		end
	end
end

local hoopCache, hoopAt = nil, 0

local function findHoop()
	if hoopCache and hoopCache.Parent then
		return hoopCache
	end
	local t = os.clock()
	if t - hoopAt < 1 then
		return nil
	end
	hoopAt = t
	for _, d in ipairs(World:GetDescendants()) do
		if d:IsA("BasePart") then
			local n = d.Name:lower()
			if n:find("rim") or n:find("hoop") or n:find("basket") then
				hoopCache = d
				return d
			end
		end
	end
end

local function holderOf(ball)
	if not ball then
		return nil
	end
	local best, bestD = nil, 9
	for _, p in ipairs(Players:GetPlayers()) do
		if p ~= LP then
			local c, h = alive(p)
			local hp = c and handOf(c)
			if h and hp then
				local d = (hp.Position - ball.Position).Magnitude
				if d < bestD then
					bestD = d
					best = p
				end
			end
		end
	end
	return best, bestD
end

local function nearestOpp()
	local r = root()
	if not r then
		return nil
	end
	local best, bestD = nil, 1e9
	for _, p in ipairs(Players:GetPlayers()) do
		if p ~= LP then
			local c, h, cr = alive(p)
			if h and cr then
				local d = (cr.Position - r.Position).Magnitude
				if d < bestD then
					bestD = d
					best = p
				end
			end
		end
	end
	return best
end

-- some games tag the ball with attributes when a shot starts
local function taggedShot(ball)
	if not ball then
		return false
	end
	local ok, attrs = pcall(function()
		return ball:GetAttributes()
	end)
	if not ok or not attrs then
		return false
	end
	for k, v in pairs(attrs) do
		local n = string.lower(k)
		if n:find("shot") or n:find("shoot") or n:find("release") or n:find("air") or n:find("live") then
			if v == true then
				return true
			end
			if type(v) == "number" and v > 0 then
				return true
			end
			if type(v) == "string" then
				local s = v:lower()
				if s ~= "" and s ~= "none" and s ~= "idle" and s ~= "held" and s ~= "ground" then
					return true
				end
			end
		end
	end
	return false
end

-- =========================================================
-- block inputs
-- =========================================================

local function pressKey()
	pcall(function()
		VIM:SendKeyEvent(true, CFG.key, false, game)
	end)
	task.delay(0.07, function()
		pcall(function()
			VIM:SendKeyEvent(false, CFG.key, false, game)
		end)
	end)
end

local function blockButton()
	for _, d in ipairs(PG:GetDescendants()) do
		if d:IsA("GuiButton") and d.Visible and d.AbsoluteSize.X > 4 then
			local txt = ""
			if d:IsA("TextButton") then
				txt = d.Text
			end
			local n = (d.Name .. " " .. txt):lower()
			if n:find("block") and not n:find("unblock") then
				return d
			end
		end
	end
end

local function tapButton(b)
	local pos = b.AbsolutePosition + b.AbsoluteSize * 0.5
	pcall(function()
		VIM:SendMouseButtonEvent(pos.X, pos.Y, 0, true, game, 0)
	end)
	task.wait(0.03)
	pcall(function()
		VIM:SendMouseButtonEvent(pos.X, pos.Y, 0, false, game, 0)
	end)
end

local remotes, remoteAt = nil, 0

local function blockRemotes()
	local t = os.clock()
	if remotes and t - remoteAt < 5 then
		return remotes
	end
	remoteAt = t
	remotes = {}
	for _, d in ipairs(RS:GetDescendants()) do
		if d:IsA("RemoteEvent") then
			local n = d.Name:lower()
			if n:find("block") and not n:find("unblock") then
				table.insert(remotes, d)
			end
		end
	end
	return remotes
end

local function doBlock(why)
	if G.hold > 0 or G.cd > 0 or not G.on then
		return
	end
	G.hold = CFG.hold
	G.cd = CFG.cd + CFG.hold
	G.blocks += 1
	G.phase = "block " .. why
	pressKey()
	if CFG.gui then
		local b = blockButton()
		if b then
			task.spawn(tapButton, b)
		end
	end
	if CFG.remote then
		for _, r in ipairs(blockRemotes()) do
			pcall(function()
				r:FireServer()
			end)
		end
	end
end

-- =========================================================
-- movement
-- =========================================================

local function guardSpot(tPos)
	local hoop = findHoop()
	local origin = hoop and hoop.Position or Vector3.new(tPos.X, tPos.Y, tPos.Z - 30)
	local away = Vector3.new(tPos.X - origin.X, 0, tPos.Z - origin.Z)
	if away.Magnitude < 0.5 then
		away = Vector3.new(0, 0, 1)
	end
	local want = G.air > 0 and CFG.lunge or CFG.dist
	return tPos - away.Unit * want
end

local function driveTo(point, dt)
	local r, h = root(), hum()
	if not (r and h) then
		return
	end
	local d = Vector3.new(point.X - r.Position.X, 0, point.Z - r.Position.Z)
	local m = d.Magnitude
	local dir = Vector3.zero
	if m > 0.08 then
		dir = d.Unit * math.clamp(m * 0.7, 0, 1)
	end
	G.move = G.move:Lerp(dir, math.clamp(dt * 12, 0, 1))
	h:Move(G.move)
end

local function faceTo(point, dt)
	local r, h = root(), hum()
	if not (r and h) then
		return
	end
	local flat = Vector3.new(point.X, r.Position.Y, point.Z)
	if (flat - r.Position).Magnitude < 0.25 then
		return
	end
	h.AutoRotate = false
	local goal = CFrame.lookAt(r.Position, flat)
	r.CFrame = r.CFrame:Lerp(goal, math.clamp(dt * 14, 0, 1))
end

-- =========================================================
-- main loop
-- =========================================================

local function stopAll()
	local h = hum()
	if h then
		h:Move(Vector3.zero)
		if G.saved then
			h.WalkSpeed = G.saved
			h.AutoRotate = true
			G.saved = nil
		end
	end
	G.move = Vector3.zero
	G.air = 0
	G.hold = 0
	G.cd = 0
	G.heldLast = false
	G.target = nil
end

local function step(dt)
	dt = math.clamp(dt, 0.001, 0.06)
	local r, h = root(), hum()
	if not (r and h) or h.Health <= 0 then
		return
	end
	if G.hold > 0 then
		G.hold -= dt
	end
	if G.cd > 0 then
		G.cd -= dt
	end

	local ball = findBall()
	local holder, holderD = holderOf(ball)

	-- we have the ball: hands off, play normal offense
	local meChar = char()
	local myHand = meChar and handOf(meChar)
	if ball and myHand and (myHand.Position - ball.Position).Magnitude < 5 then
		h:Move(Vector3.zero)
		G.phase = "you have it"
		G.target = nil
		G.air = 0
		return
	end

	if holder then
		G.target = holder
		G.lost = 0
	else
		G.lost += dt
		if G.lost > 0.5 then
			G.target = nearestOpp()
		end
	end

	local t = G.target
	local tc, th, tr, tAlive = alive(t)
	if not (tAlive and tr) then
		h:Move(Vector3.zero)
		G.phase = "no target"
		return
	end

	local tHand = handOf(tc) or tr
	local ballD = ball and (ball.Position - tHand.Position).Magnitude or 99
	local vel = ball and ball.AssemblyLinearVelocity or Vector3.zero
	local held = ballD < 4.2
	local state = th:GetState()
	local air = state == Enum.HumanoidStateType.Jumping or state == Enum.HumanoidStateType.Freefall or state == Enum.HumanoidStateType.FallingDown
	if air then
		G.air += dt
	else
		G.air = 0
	end

	-- keep up
	if G.saved == nil then
		G.saved = h.WalkSpeed
	end
	h.WalkSpeed = math.max(h.WalkSpeed, CFG.speed)
	driveTo(guardSpot(tr.Position), dt)
	if CFG.face then
		faceTo(tr.Position, dt)
	end

	-- read the shot
	local head = tr.Position.Y + 2.2
	local detached = ball and ballD > 4.5
	local flying = ball and (vel.Y > 5 or ball.Position.Y > head)
	local rising = ball and vel.Y > 6

	if detached and flying then
		doBlock("release")
	elseif rising then
		doBlock("rise")
	elseif taggedShot(ball) and ballD > 3.4 then
		doBlock("tag")
	elseif G.air > CFG.airMax and held then
		doBlock("air")
	end

	if G.phase:sub(1, 5) ~= "block" or G.hold <= 0 then
		if holder then
			G.phase = "on " .. holder.Name
		else
			G.phase = "waiting"
		end
	end

	G.heldLast = held
end

local acc = 0
local heartbeat
local function onHeart(dt)
	if not G.on then
		return
	end
	acc += dt
	if acc < 1 / 120 then
		return
	end
	local d = acc
	acc = 0
	pcall(step, d)
end

-- =========================================================
-- shell
-- =========================================================

local gui = inst("ScreenGui", {
	Name = "KersoGuard",
	ResetOnSpawn = false,
	IgnoreGuiInset = true,
	ZIndexBehavior = Enum.ZIndexBehavior.Sibling,
	DisplayOrder = 10000,
}, PG)

local btn = inst("TextButton", {
	Name = "GuardAuto",
	Position = UDim2.new(0, 22, 0.36, 0),
	Size = UDim2.fromOffset(172, 50),
	BackgroundColor3 = C.win,
	AutoButtonColor = false,
	BorderSizePixel = 0,
	Text = "",
	ClipsDescendants = true,
	Parent = gui,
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
	Size = UDim2.fromOffset(9, 9),
	Position = UDim2.new(0, 14, 0, 21),
	BackgroundColor3 = C.off,
	BorderSizePixel = 0,
	Parent = btn,
})
round(dot, 5)
local dotEdge = edge(dot, C.accent, 1, 0.7)

local title = inst("TextLabel", {
	Size = UDim2.new(0, 110, 0, 14),
	Position = UDim2.new(0, 30, 0, 12),
	BackgroundTransparency = 1,
	Font = Enum.Font.GothamBlack,
	TextSize = 11,
	TextColor3 = C.text,
	TextXAlignment = Enum.TextXAlignment.Left,
	Text = "GUARD AUTO",
	Parent = btn,
})

local sub = inst("TextLabel", {
	Size = UDim2.new(1, -42, 0, 12),
	Position = UDim2.new(0, 30, 0, 26),
	BackgroundTransparency = 1,
	Font = Enum.Font.GothamMedium,
	TextSize = 9,
	TextColor3 = C.dim,
	TextXAlignment = Enum.TextXAlignment.Left,
	TextTruncate = Enum.TextTruncate.AtEnd,
	Text = "tap to arm",
	Parent = btn,
})

local badge = inst("TextLabel", {
	Size = UDim2.fromOffset(26, 14),
	Position = UDim2.new(1, -34, 0, 12),
	BackgroundTransparency = 1,
	Font = Enum.Font.GothamBlack,
	TextSize = 9,
	TextColor3 = C.dim,
	TextXAlignment = Enum.TextXAlignment.Right,
	Text = "",
	Parent = btn,
})

local bar = inst("Frame", {
	Size = UDim2.new(0, 0, 0, 2),
	Position = UDim2.new(0, 0, 1, -2),
	BackgroundColor3 = C.accent,
	BorderSizePixel = 0,
	Parent = btn,
})

local function paint()
	if G.on then
		dot.BackgroundColor3 = C.accent
		dotEdge.Transparency = 0.2
		title.TextColor3 = C.text
		sub.TextColor3 = C.accent
		badge.TextColor3 = C.accent
		badge.Text = G.blocks > 0 and tostring(G.blocks) or ""
	else
		dot.BackgroundColor3 = C.off
		dotEdge.Transparency = 0.65
		title.TextColor3 = C.text
		sub.TextColor3 = C.dim
		badge.TextColor3 = C.dim
		badge.Text = ""
	end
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
		G.lost = 0
		G.blocks = 0
		G.phase = "starting"
		sub.Text = "arming..."
		tw(btn, 0.14, { BackgroundColor3 = C.card })
	else
		stopAll()
		G.phase = "off"
		sub.Text = "tap to arm"
		tw(btn, 0.14, { BackgroundColor3 = C.win })
	end
	paint()
end

-- drag + tap
local drag, moved = false, 0
local startIn, startPos = Vector2.zero, UDim2.new()
bind(btn.InputBegan, function(input)
	if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
		drag = true
		moved = 0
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

-- status refresh
task.spawn(function()
	while gui.Parent do
		if G.on then
			sub.Text = G.phase
			local pct = 0
			if G.hold > 0 and CFG.hold > 0 then
				pct = math.clamp(G.hold / CFG.hold, 0, 1)
			end
			bar.Size = UDim2.new(pct, 0, 0, 2)
			bar.BackgroundColor3 = C.accent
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
	G.saved = nil
	G.air = 0
	G.move = Vector3.zero
end)

if game.PlaceId ~= PLACE then
	title.Text = "GUARD AUTO"
	sub.Text = "other place, still works"
end

paint()

-- =========================================================
-- unload
-- =========================================================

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
