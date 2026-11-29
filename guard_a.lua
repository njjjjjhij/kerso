--[[ Kerso Guard | Basketball Duels
loadstring(game:HttpGet("https://raw.githubusercontent.com/njjjjjhij/kerso/main/guard.lua"))()
tap GUARD AUTO to arm, tap again to stop, drag to move it.
Locks your 1v1 matchup, stays in front, blocks only on defense. ]]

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

local function inst(cls, props, parent)
	local o = Instance.new(cls)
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
	return inst("UIStroke", { Color = color, Thickness = thick or 1, Transparency = alpha or 0, ApplyStrokeMode = Enum.ApplyStrokeMode.Border }, o)
end

local function tw(o, t, props)
	return TweenService:Create(o, TweenInfo.new(t, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), props):Play()
end

local conns = {}
local function bind(sig, fn)
	local c = sig:Connect(fn)
	conns[#conns + 1] = c
	return c
end

local C = {
	win = Color3.fromRGB(17, 18, 22), card = Color3.fromRGB(24, 26, 31),
	line = Color3.fromRGB(38, 42, 49), text = Color3.fromRGB(233, 237, 243),
	dim = Color3.fromRGB(138, 145, 158), accent = Color3.fromRGB(45, 212, 191),
	off = Color3.fromRGB(70, 76, 86),
}

-- tune here
local CFG = {
	dist = 3.2, -- sit this far in front of them
	lunge = 1.7, -- step in this close when they rise
	speed = 26, -- how fast you track them
	face = true, -- keep your body turned at them
	hold = 0.22, -- block hold time
	cd = 0.3, -- cooldown between blocks
	airMax = 1, -- no ball visible: airborne this long = shot
	reach = 9, -- do not bother blocking from further than this
	key = Enum.KeyCode.K,
	gui = true, -- also tap the game on screen block button
	remote = true, -- also try block remotes
	lock = true, -- stay on the same 1v1 matchup
	defOnly = true, -- only block while they have the ball
}

local G = {
	on = false, target = nil, lock = nil, phase = "off", air = 0, hold = 0,
	cd = 0, lost = 0, blocks = 0, saved = nil, move = Vector3.zero,
	onDef = false, sawBall = false,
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

local ballCache, ballAt = nil, 0
local function findBall()
	if ballCache and ballCache.Parent then
		return ballCache
	end
	if os.clock() - ballAt < 0.5 then
		return nil
	end
	ballAt = os.clock()
	ballCache = nil
	for _, d in ipairs(World:GetDescendants()) do
		local n = d.Name:lower()
		if n:find("ball") and not n:find("hitbox") and not n:find("display") then
			local p = (d:IsA("BasePart") and d) or (d:IsA("Model") and (d.PrimaryPart or d:FindFirstChildWhichIsA("BasePart")))
			if p then
				ballCache = p
				return p
			end
		end
	end
end

local hoopCache, hoopAt = nil, 0
local function findHoop()
	if hoopCache and hoopCache.Parent then
		return hoopCache
	end
	if os.clock() - hoopAt < 1 then
		return nil
	end
	hoopAt = os.clock()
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
					bestD, best = d, p
				end
			end
		end
	end
	return best
end

local function aliveOpps()
	local list = {}
	for _, p in ipairs(Players:GetPlayers()) do
		if p ~= LP then
			local c, h = alive(p)
			if h and h.Health > 0 then
				table.insert(list, p)
			end
		end
	end
	return list
end

local function nearestOpp()
	local r = root()
	if not r then
		return nil
	end
	local best, bestD = nil, 1e9
	for _, p in ipairs(aliveOpps()) do
		local c, h, cr = alive(p)
		if cr then
			local d = (cr.Position - r.Position).Magnitude
			if d < bestD then
				bestD, best = d, p
			end
		end
	end
	return best
end

-- if the game tags the ball when a shot starts, use it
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
		if n:find("shot") or n:find("shoot") or n:find("release") or n:find("live") then
			if v == true or (type(v) == "number" and v > 0) then
				return true
			end
			if type(v) == "string" then
				local s = v:lower()
				if s ~= "" and s ~= "none" and s ~= "idle" and s ~= "held" then
					return true
				end
			end
		end
	end
	return false
end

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
			local txt = d:IsA("TextButton") and d.Text or ""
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
	if remotes and os.clock() - remoteAt < 5 then
		return remotes
	end
	remoteAt = os.clock()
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

local function guardSpot(tPos)
	local hoop = findHoop()
	local away
	if hoop then
		away = Vector3.new(tPos.X - hoop.Position.X, 0, tPos.Z - hoop.Position.Z)
	else
		local r = root()
		local me = r and r.Position or tPos
		away = Vector3.new(me.X - tPos.X, 0, me.Z - tPos.Z)
	end
	if away.Magnitude < 0.5 then
		away = Vector3.new(0, 0, 1)
	end
	local want = G.air > 0 and CFG.lunge or CFG.dist
	return tPos - away.Unit * want
end

-- move by writing the root position ourselves: no controller can overwrite it
local function driveTo(point, dt, facePoint)
	local r, h = root(), hum()
	if not (r and h) then
		return
	end
	local pos = r.Position
	local d = Vector3.new(point.X - pos.X, 0, point.Z - pos.Z)
	local m = d.Magnitude
	local dir = Vector3.zero
	if m > 0.12 then
		local sp = m > 7 and CFG.speed * 1.6 or CFG.speed
		local np = pos + d.Unit * math.min(m, sp * dt)
		dir = d.Unit * math.clamp(m * 0.7, 0, 1)
		local look = facePoint and Vector3.new(facePoint.X, np.Y, facePoint.Z)
		if CFG.face and look and (look - np).Magnitude > 0.2 then
			h.AutoRotate = false
			r.CFrame = CFrame.lookAt(np, look)
		else
			r.CFrame = CFrame.new(np) * r.CFrame.Rotation
		end
	end
	h:Move(dir)
	local v = r.AssemblyLinearVelocity
	r.AssemblyLinearVelocity = Vector3.new(0, v.Y, 0)
end

local function halt()
	local r, h = root(), hum()
	if r then
		local v = r.AssemblyLinearVelocity
		r.AssemblyLinearVelocity = Vector3.new(0, v.Y, 0)
	end
	if h then
		h:Move(Vector3.zero)
	end
end

-- last resort ball finder: anything small leaving their hands going up
local oparams = OverlapParams.new()
oparams.FilterType = Enum.RaycastFilterType.Exclude
oparams.MaxParts = 30
local shotAt = 0
local function shotThing(tr)
	if os.clock() - shotAt < 0.05 then
		return false
	end
	shotAt = os.clock()
	local mc = char()
	oparams.FilterDescendantsInstances = mc and { mc } or {}
	local center = tr.Position + Vector3.new(0, 2.5, 0)
	local ok, parts = pcall(function()
		return World:GetPartBoundsInRadius(center, CFG.reach, oparams)
	end)
	if not ok or not parts then
		return false
	end
	for _, p in ipairs(parts) do
		if p.AssemblyLinearVelocity.Y > 9 and p.Size.Magnitude < 16 then
			return true
		end
	end
	return false
end

local function stopAll()
	halt()
	local h = hum()
	if h and G.saved then
		h.WalkSpeed = G.saved
		h.AutoRotate = true
		G.saved = nil
	end
	G.move = Vector3.zero
	G.air, G.hold, G.cd = 0, 0, 0
	G.target, G.lock, G.onDef = nil, nil, false
end

local function step(dt)
	dt = math.clamp(dt, 0.001, 0.06)
	local r, h = root(), hum()
	if not (r and h) or h.Health <= 0 then
		return
	end
	G.hold = math.max(G.hold - dt, 0)
	G.cd = math.max(G.cd - dt, 0)

	local ball = findBall()
	if ball then
		G.sawBall = true
	end
	local holder = holderOf(ball)

	local meChar = char()
	local myHand = meChar and handOf(meChar)
	if ball and myHand and (myHand.Position - ball.Position).Magnitude < 5 then
		halt()
		G.phase = "you have it"
		G.target, G.air = nil, 0
		return
	end

	if holder then
		G.target, G.lock, G.lost = holder, holder, 0
	else
		G.lost += dt
		local keep = G.target
		local kc, kh = alive(keep)
		if not (kc and kh) then
			keep = nil
		end
		if not keep then
			local opps = aliveOpps()
			if #opps == 1 then
				keep = opps[1]
			elseif CFG.lock and G.lock then
				local lc, lh = alive(G.lock)
				if lc and lh then
					keep = G.lock
				end
			end
			keep = keep or nearestOpp()
		end
		G.target = keep
		if keep then
			G.lost = 0
		end
	end

	local t = G.target
	local tc, th, tr, tAlive = alive(t)
	if not (tAlive and tr) then
		halt()
		G.phase = "no target"
		return
	end

	local tHand = handOf(tc) or tr
	local ballD = ball and (ball.Position - tHand.Position).Magnitude or 99
	local vel = ball and ball.AssemblyLinearVelocity or Vector3.zero
	local held = ballD < 4.2
	local st = th:GetState()
	local air = st == Enum.HumanoidStateType.Jumping or st == Enum.HumanoidStateType.Freefall or st == Enum.HumanoidStateType.FallingDown
	G.air = air and (G.air + dt) or 0

	if G.saved == nil then
		G.saved = h.WalkSpeed
	end
	h.WalkSpeed = math.max(h.WalkSpeed, CFG.speed)
	driveTo(guardSpot(tr.Position), dt, tr.Position)

	-- defense only: they have to be holding the ball
	local onDef = (holder ~= nil and holder == t) or (not G.sawBall)
	G.onDef = onDef

	local head = tr.Position.Y + 2.2
	local detached = ball and ballD > 4.5
	local flying = ball and (vel.Y > 5 or ball.Position.Y > head)
	local rising = ball and vel.Y > 6
	local reach = (tr.Position - r.Position).Magnitude

	-- only a real release counts: the ball leaves their hands and goes up.
	-- a pump fake keeps the ball in hand, so nothing fires.
	if onDef and reach < CFG.reach then
		if (ball and (rising or (detached and flying))) or taggedShot(ball) or shotThing(tr) then
			doBlock("release")
		elseif not ball and G.air > CFG.airMax and held then
			doBlock("air")
		end
	end

	if G.phase:sub(1, 5) ~= "block" or G.hold <= 0 then
		if onDef then
			G.phase = "def " .. t.Name
		elseif holder then
			G.phase = "watch " .. t.Name
		else
			G.phase = "guard " .. t.Name
		end
	end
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
