--[[
	Kerso Script | Rivals
	loadstring(game:HttpGet("https://raw.githubusercontent.com/njjjjjhij/kerso/main/kerso.lua"))()
--]]

if _G.Kerso and type(_G.Kerso.unload) == "function" then
	pcall(_G.Kerso.unload)
end

local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local UIS = game:GetService("UserInputService")
local TweenService = game:GetService("TweenService")
local World = game:GetService("Workspace")

local LP = Players.LocalPlayer
local PG = LP:WaitForChild("PlayerGui")

local function cam()
	return World.CurrentCamera
end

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
	local tween = TweenService:Create(o, TweenInfo.new(t, style or Enum.EasingStyle.Quad, dir or Enum.EasingDirection.Out), props)
	tween:Play()
	return tween
end

local conns = {}
local function bind(sig, fn)
	local c = sig:Connect(fn)
	conns[#conns + 1] = c
	return c
end

local C = {
	bg = Color3.fromRGB(12, 13, 16),
	win = Color3.fromRGB(17, 18, 22),
	card = Color3.fromRGB(22, 24, 29),
	card2 = Color3.fromRGB(29, 32, 38),
	line = Color3.fromRGB(35, 38, 45),
	text = Color3.fromRGB(233, 237, 243),
	dim = Color3.fromRGB(136, 143, 155),
	accent = Color3.fromRGB(45, 212, 191),
	accent2 = Color3.fromRGB(56, 132, 255),
	off = Color3.fromRGB(62, 68, 78),
}

local COLORS = {
	Teal = Color3.fromRGB(45, 212, 191),
	Blue = Color3.fromRGB(56, 132, 255),
	Pink = Color3.fromRGB(244, 114, 182),
	Red = Color3.fromRGB(244, 92, 92),
	Lime = Color3.fromRGB(148, 226, 108),
	White = Color3.fromRGB(240, 244, 248),
}

local DEFAULTS = {
	aim = {
		on = false,
		part = "Head",
		mode = "Always",
		key = Enum.KeyCode.E,
		fov = 160,
		smooth = 12,
		pred = 0.08,
		sticky = 1,
		range = 600,
		vis = false,
		team = false,
		showFov = true,
	},
	esp = {
		on = false,
		name = true,
		hp = true,
		dst = true,
		chams = true,
		box = true,
		color = "Teal",
		range = 800,
		team = false,
	},
	mov = {
		speedOn = false,
		speed = 42,
		flyOn = false,
		flySpeed = 55,
		infJump = false,
		airOnly = false,
		jumpCd = 0.15,
	},
	rage = {
		on = false,
		fov = 420,
		range = 800,
		auto = false,
	},
	silent = {
		on = false,
		size = 2,
		range = 700,
	},
	skin = {
		on = false,
		mode = "Weapon",
		color = "Gold",
	},
}

local S = { aim = {}, esp = {}, mov = {}, rage = {}, silent = {}, skin = {} }
for group, values in pairs(DEFAULTS) do
	for k, v in pairs(values) do
		S[group][k] = v
	end
end

-- =========================================================
-- shell
-- =========================================================

local gui = inst("ScreenGui", {
	Name = "Kerso",
	ResetOnSpawn = false,
	IgnoreGuiInset = true,
	ZIndexBehavior = Enum.ZIndexBehavior.Sibling,
	DisplayOrder = 9999,
}, PG)

local icon = inst("TextButton", {
	Name = "Icon",
	AnchorPoint = Vector2.new(0.5, 0.5),
	Position = UDim2.new(0, 38, 0.5, 0),
	Size = UDim2.fromOffset(44, 44),
	BackgroundColor3 = C.win,
	AutoButtonColor = false,
	BorderSizePixel = 0,
	Text = "",
	Parent = gui,
})
round(icon, 22)
edge(icon, C.accent, 1.5, 0.2)
inst("UIGradient", {
	Color = ColorSequence.new({
		ColorSequenceKeypoint.new(0, Color3.fromRGB(30, 33, 39)),
		ColorSequenceKeypoint.new(1, Color3.fromRGB(18, 20, 24)),
	}),
	Rotation = 90,
}, icon)
local iconText = inst("TextLabel", {
	Size = UDim2.fromScale(1, 1),
	BackgroundTransparency = 1,
	Font = Enum.Font.GothamBlack,
	TextSize = 20,
	TextColor3 = C.accent,
	Text = "K",
	Parent = icon,
})

local win = inst("Frame", {
	Name = "Window",
	AnchorPoint = Vector2.new(0.5, 0.5),
	Position = UDim2.fromScale(0.5, 0.5),
	Size = UDim2.fromOffset(432, 296),
	BackgroundColor3 = C.win,
	BorderSizePixel = 0,
	Parent = gui,
})
round(win, 9)
edge(win, C.line, 1, 0)
local winScale = inst("UIScale", { Scale = 1 }, win)

local shadow = inst("Frame", {
	Size = UDim2.new(1, 14, 1, 14),
	Position = UDim2.new(0, -7, 0, -5),
	BackgroundColor3 = Color3.fromRGB(0, 0, 0),
	BackgroundTransparency = 0.65,
	BorderSizePixel = 0,
	ZIndex = 0,
	Parent = win,
})
round(shadow, 12)

local header = inst("Frame", {
	Size = UDim2.new(1, 0, 0, 30),
	BackgroundTransparency = 1,
	BorderSizePixel = 0,
	ZIndex = 2,
	Parent = win,
})
inst("TextLabel", {
	Size = UDim2.fromOffset(120, 30),
	Position = UDim2.new(0, 11, 0, 0),
	BackgroundTransparency = 1,
	Font = Enum.Font.GothamBlack,
	TextSize = 12,
	TextColor3 = C.text,
	TextXAlignment = Enum.TextXAlignment.Left,
	Text = "KERSO",
	Parent = header,
})
inst("TextLabel", {
	Size = UDim2.new(0, 90, 0, 30),
	Position = UDim2.new(0, 57, 0, 0),
	BackgroundTransparency = 1,
	Font = Enum.Font.Gotham,
	TextSize = 9,
	TextColor3 = C.dim,
	TextXAlignment = Enum.TextXAlignment.Left,
	Text = "rivals",
	Parent = header,
})
local closeBtn = inst("TextButton", {
	Size = UDim2.fromOffset(22, 22),
	Position = UDim2.new(1, -30, 0.5, -11),
	BackgroundTransparency = 1,
	Font = Enum.Font.GothamMedium,
	TextSize = 13,
	TextColor3 = C.dim,
	Text = "x",
	AutoButtonColor = false,
	Parent = header,
})
inst("Frame", {
	Size = UDim2.new(1, 0, 0, 1),
	Position = UDim2.new(0, 0, 1, -1),
	BackgroundColor3 = C.line,
	BorderSizePixel = 0,
	Parent = header,
})

local tabBar = inst("Frame", {
	Size = UDim2.new(1, -18, 0, 26),
	Position = UDim2.new(0, 9, 0, 30),
	BackgroundTransparency = 1,
	BorderSizePixel = 0,
	ZIndex = 2,
	Parent = win,
})
inst("UIListLayout", {
	FillDirection = Enum.FillDirection.Horizontal,
	SortOrder = Enum.SortOrder.LayoutOrder,
	Padding = UDim.new(0, 4),
}, tabBar)

local bodyArea = inst("Frame", {
	Size = UDim2.new(1, -18, 1, -70),
	Position = UDim2.new(0, 9, 0, 58),
	BackgroundTransparency = 1,
	BorderSizePixel = 0,
	ZIndex = 2,
	Parent = win,
})

local pages = {}

local function addTab(name)
	local b = inst("TextButton", {
		Size = UDim2.fromOffset(60, 24),
		BackgroundTransparency = 1,
		AutoButtonColor = false,
		Font = Enum.Font.GothamMedium,
		TextSize = 11,
		TextColor3 = C.dim,
		Text = name,
		Parent = tabBar,
	})
	local line = inst("Frame", {
		Size = UDim2.new(1, -16, 0, 2),
		Position = UDim2.new(0, 8, 1, -2),
		BackgroundColor3 = C.accent,
		BackgroundTransparency = 1,
		BorderSizePixel = 0,
		Parent = b,
	})
	round(line, 1)
	local p = inst("ScrollingFrame", {
		Size = UDim2.fromScale(1, 1),
		BackgroundTransparency = 1,
		BorderSizePixel = 0,
		ScrollBarThickness = 2,
		ScrollBarImageColor3 = C.off,
		ScrollBarImageTransparency = 0.4,
		CanvasSize = UDim2.new(),
		AutomaticCanvasSize = Enum.AutomaticSize.Y,
		ScrollingDirection = Enum.ScrollingDirection.Y,
		Visible = false,
		Parent = bodyArea,
	})
	inst("UIListLayout", { Padding = UDim.new(0, 6), SortOrder = Enum.SortOrder.LayoutOrder }, p)
	pages[#pages + 1] = { btn = b, line = line, page = p }
	return p
end

local function selectTab(i)
	for idx, t in ipairs(pages) do
		local on = idx == i
		t.page.Visible = on
		t.btn.TextColor3 = on and C.text or C.dim
		t.line.BackgroundTransparency = on and 0 or 1
	end
end

local unloadBtn = inst("TextButton", {
	Size = UDim2.fromOffset(52, 16),
	Position = UDim2.new(1, -64, 0, 37),
	BackgroundTransparency = 1,
	AutoButtonColor = false,
	Font = Enum.Font.Gotham,
	TextSize = 10,
	TextColor3 = C.dim,
	TextXAlignment = Enum.TextXAlignment.Right,
	Text = "unload",
	ZIndex = 3,
	Parent = win,
})

local fovRing = inst("Frame", {
	AnchorPoint = Vector2.new(0.5, 0.5),
	Position = UDim2.fromScale(0.5, 0.5),
	Size = UDim2.fromOffset(S.aim.fov * 2, S.aim.fov * 2),
	BackgroundTransparency = 1,
	BorderSizePixel = 0,
	Visible = false,
	Parent = gui,
})
round(fovRing, 9999)
edge(fovRing, C.accent, 1, 0.55)

local function refreshFov()
	local r = S.aim.fov
	if S.rage.on then
		r = S.rage.fov
	end
	fovRing.Size = UDim2.fromOffset(r * 2, r * 2)
	fovRing.Visible = (S.aim.on or S.rage.on) and S.aim.showFov
end

-- =========================================================
-- drag
-- =========================================================

local function draggable(frame, handle)
	local dragging = false
	local startInput = Vector2.zero
	local startPos = UDim2.new()
	bind(handle.InputBegan, function(input)
		if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
			dragging = true
			startInput = Vector2.new(input.Position.X, input.Position.Y)
			startPos = frame.Position
		end
	end)
	bind(UIS.InputChanged, function(input)
		if not dragging then
			return
		end
		if input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch then
			local d = Vector2.new(input.Position.X, input.Position.Y) - startInput
			frame.Position = UDim2.new(startPos.X.Scale, startPos.X.Offset + d.X, startPos.Y.Scale, startPos.Y.Offset + d.Y)
		end
	end)
	bind(UIS.InputEnded, function(input)
		if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
			dragging = false
		end
	end)
end

draggable(win, header)

local open = true
local function setOpen(state)
	open = state
	if state then
		win.Visible = true
		winScale.Scale = 0.94
		tw(winScale, 0.18, { Scale = 1 }, Enum.EasingStyle.Quint)
	else
		tw(winScale, 0.12, { Scale = 0.94 }, Enum.EasingStyle.Quad, Enum.EasingDirection.In)
		task.delay(0.12, function()
			if not open then
				win.Visible = false
			end
		end)
	end
end

bind(closeBtn.MouseButton1Click, function()
	setOpen(false)
end)
bind(closeBtn.MouseEnter, function()
	closeBtn.TextColor3 = C.text
end)
bind(closeBtn.MouseLeave, function()
	closeBtn.TextColor3 = C.dim
end)

local iconDrag = false
local iconMoved = 0
local iconStart = Vector2.zero
local iconStartPos = UDim2.new()
bind(icon.InputBegan, function(input)
	if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
		iconDrag = true
		iconMoved = 0
		iconStart = Vector2.new(input.Position.X, input.Position.Y)
		iconStartPos = icon.Position
	end
end)
bind(UIS.InputChanged, function(input)
	if not iconDrag then
		return
	end
	if input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch then
		local d = Vector2.new(input.Position.X, input.Position.Y) - iconStart
		iconMoved = math.max(iconMoved, d.Magnitude)
		icon.Position = UDim2.new(0, iconStartPos.X.Offset + d.X, 0, iconStartPos.Y.Offset + d.Y)
	end
end)
bind(UIS.InputEnded, function(input)
	if not iconDrag then
		return
	end
	if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
		iconDrag = false
		if iconMoved < 6 then
			setOpen(not open)
			tw(icon, 0.1, { Size = UDim2.fromOffset(38, 38) })
			task.delay(0.1, function()
				tw(icon, 0.16, { Size = UDim2.fromOffset(44, 44) }, Enum.EasingStyle.Back)
			end)
		end
	end
end)
bind(icon.MouseEnter, function()
	tw(iconText, 0.14, { TextColor3 = Color3.fromRGB(255, 255, 255) })
end)
bind(icon.MouseLeave, function()
	tw(iconText, 0.14, { TextColor3 = C.accent })
end)

-- =========================================================
-- widgets
-- =========================================================

local function card(parent, title)
	local c = inst("Frame", {
		Size = UDim2.new(1, 0, 0, 0),
		AutomaticSize = Enum.AutomaticSize.Y,
		BackgroundColor3 = C.card,
		BorderSizePixel = 0,
		Parent = parent,
	})
	round(c, 7)
	edge(c, C.line, 1, 0.2)
	inst("UIListLayout", { Padding = UDim.new(0, 5), SortOrder = Enum.SortOrder.LayoutOrder }, c)
	inst("UIPadding", {
		PaddingTop = UDim.new(0, 8),
		PaddingBottom = UDim.new(0, 8),
		PaddingLeft = UDim.new(0, 9),
		PaddingRight = UDim.new(0, 9),
	}, c)
	if title then
		inst("TextLabel", {
			Size = UDim2.new(1, 0, 0, 11),
			BackgroundTransparency = 1,
			Font = Enum.Font.GothamBold,
			TextSize = 9,
			TextColor3 = C.accent,
			TextXAlignment = Enum.TextXAlignment.Left,
			Text = string.upper(title),
			Parent = c,
		})
	end
	return c
end

local function row(parent, h)
	return inst("Frame", {
		Size = UDim2.new(1, 0, 0, h or 22),
		BackgroundTransparency = 1,
		BorderSizePixel = 0,
		Parent = parent,
	})
end

local function label(parent, text)
	return inst("TextLabel", {
		Size = UDim2.new(1, 0, 1, 0),
		BackgroundTransparency = 1,
		Font = Enum.Font.Gotham,
		TextSize = 11,
		TextColor3 = C.text,
		TextXAlignment = Enum.TextXAlignment.Left,
		Text = text,
		Parent = parent,
	})
end

local W = {}

function W.switch(parent, text, tbl, key, onChange)
	local r = row(parent, 22)
	local lab = label(r, text)
	lab.Size = UDim2.new(1, -36, 1, 0)
	local track = inst("TextButton", {
		Size = UDim2.fromOffset(26, 14),
		Position = UDim2.new(1, -26, 0.5, -7),
		BackgroundColor3 = C.off,
		Text = "",
		AutoButtonColor = false,
		BorderSizePixel = 0,
		Parent = r,
	})
	round(track, 7)
	local knob = inst("Frame", {
		Size = UDim2.fromOffset(10, 10),
		Position = UDim2.new(0, 2, 0.5, -5),
		BackgroundColor3 = C.text,
		BorderSizePixel = 0,
		Parent = track,
	})
	round(knob, 5)
	local function refresh(anim)
		local on = tbl[key] and true or false
		lab.TextColor3 = on and C.text or C.dim
		local pos = UDim2.new(0, on and 14 or 2, 0.5, -5)
		local col = on and C.accent or C.off
		if anim then
			tw(knob, 0.12, { Position = pos })
			tw(track, 0.15, { BackgroundColor3 = col })
		else
			knob.Position = pos
			track.BackgroundColor3 = col
		end
	end
	bind(track.MouseButton1Click, function()
		tbl[key] = not tbl[key]
		refresh(true)
		if onChange then
			onChange(tbl[key])
		end
	end)
	refresh(false)
	return r
end

function W.slider(parent, text, min, max, step, tbl, key, onChange)
	local holder = row(parent, 30)
	local top = inst("Frame", {
		Size = UDim2.new(1, 0, 0, 13),
		BackgroundTransparency = 1,
		BorderSizePixel = 0,
		Parent = holder,
	})
	local lab = label(top, text)
	lab.Size = UDim2.new(1, -64, 1, 0)
	local val = inst("TextLabel", {
		Size = UDim2.fromOffset(64, 13),
		Position = UDim2.new(1, -64, 0, 0),
		BackgroundTransparency = 1,
		Font = Enum.Font.GothamMedium,
		TextSize = 11,
		TextColor3 = C.accent,
		TextXAlignment = Enum.TextXAlignment.Right,
		Text = "0",
		Parent = top,
	})
	local track = inst("TextButton", {
		Size = UDim2.new(1, 0, 0, 3),
		Position = UDim2.new(0, 0, 0, 22),
		BackgroundColor3 = C.card2,
		Text = "",
		AutoButtonColor = false,
		BorderSizePixel = 0,
		Parent = holder,
	})
	round(track, 2)
	local fill = inst("Frame", {
		Size = UDim2.new(0, 0, 1, 0),
		BackgroundColor3 = C.accent,
		BorderSizePixel = 0,
		Parent = track,
	})
	round(fill, 2)
	local knob = inst("Frame", {
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = UDim2.new(0, 0, 0.5, 0),
		Size = UDim2.fromOffset(9, 9),
		BackgroundColor3 = C.text,
		BorderSizePixel = 0,
		Parent = track,
	})
	round(knob, 5)

	local function fmt(v)
		if step and step < 1 then
			return string.format("%.2f", v)
		end
		return tostring(math.floor(v + 0.5))
	end

	local function apply(v, fire)
		v = math.clamp(v, min, max)
		if step and step > 0 then
			v = math.floor((v - min) / step + 0.5) * step + min
			v = math.clamp(v, min, max)
		end
		tbl[key] = v
		local frac = 0
		if max > min then
			frac = (v - min) / (max - min)
		end
		fill.Size = UDim2.new(frac, 0, 1, 0)
		knob.Position = UDim2.new(frac, 0, 0.5, 0)
		val.Text = fmt(v)
		if fire and onChange then
			onChange(v)
		end
	end

	local function fromX(px)
		local w = track.AbsoluteSize.X
		if w <= 0 then
			return
		end
		local frac = math.clamp((px - track.AbsolutePosition.X) / w, 0, 1)
		apply(min + (max - min) * frac, true)
	end

	local dragging = false
	bind(track.InputBegan, function(input)
		if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
			dragging = true
			fromX(input.Position.X)
		end
	end)
	bind(UIS.InputChanged, function(input)
		if not dragging then
			return
		end
		if input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch then
			fromX(input.Position.X)
		end
	end)
	bind(UIS.InputEnded, function(input)
		if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
			dragging = false
		end
	end)

	apply(tbl[key], false)
	return holder
end

function W.dropdown(parent, text, options, tbl, key, onChange)
	local holder = inst("Frame", {
		Size = UDim2.new(1, 0, 0, 0),
		AutomaticSize = Enum.AutomaticSize.Y,
		BackgroundTransparency = 1,
		BorderSizePixel = 0,
		Parent = parent,
	})
	inst("UIListLayout", { Padding = UDim.new(0, 3), SortOrder = Enum.SortOrder.LayoutOrder }, holder)
	local top = inst("TextButton", {
		Size = UDim2.new(1, 0, 0, 22),
		BackgroundColor3 = C.card2,
		Text = "",
		AutoButtonColor = false,
		BorderSizePixel = 0,
		Parent = holder,
	})
	round(top, 5)
	local lab = label(top, text)
	lab.Position = UDim2.new(0, 8, 0, 0)
	lab.Size = UDim2.new(0.5, -8, 1, 0)
	lab.TextColor3 = C.dim
	local val = inst("TextLabel", {
		Size = UDim2.new(0.5, -8, 1, 0),
		Position = UDim2.new(0.5, 0, 0, 0),
		BackgroundTransparency = 1,
		Font = Enum.Font.GothamMedium,
		TextSize = 11,
		TextColor3 = C.accent,
		TextXAlignment = Enum.TextXAlignment.Right,
		Text = tostring(tbl[key]),
		Parent = top,
	})
	local list = inst("Frame", {
		Size = UDim2.new(1, -8, 0, 0),
		Position = UDim2.new(0, 4, 0, 0),
		AutomaticSize = Enum.AutomaticSize.Y,
		BackgroundColor3 = C.card2,
		BorderSizePixel = 0,
		Visible = false,
		Parent = holder,
	})
	round(list, 5)
	inst("UIPadding", { PaddingTop = UDim.new(0, 3), PaddingBottom = UDim.new(0, 3) }, list)
	inst("UIListLayout", { Padding = UDim.new(0, 1), SortOrder = Enum.SortOrder.LayoutOrder }, list)
	for _, opt in ipairs(options) do
		local b = inst("TextButton", {
			Size = UDim2.new(1, 0, 0, 20),
			BackgroundTransparency = 1,
			AutoButtonColor = false,
			Font = Enum.Font.Gotham,
			TextSize = 11,
			TextColor3 = C.dim,
			TextXAlignment = Enum.TextXAlignment.Left,
			Text = "   " .. opt,
			Parent = list,
		})
		bind(b.MouseEnter, function()
			b.TextColor3 = C.text
		end)
		bind(b.MouseLeave, function()
			b.TextColor3 = C.dim
		end)
		bind(b.MouseButton1Click, function()
			tbl[key] = opt
			val.Text = tostring(opt)
			list.Visible = false
			if onChange then
				onChange(opt)
			end
		end)
	end
	bind(top.MouseButton1Click, function()
		list.Visible = not list.Visible
	end)
	return holder
end

function W.keybind(parent, text, tbl, key)
	local r = inst("TextButton", {
		Size = UDim2.new(1, 0, 0, 22),
		BackgroundColor3 = C.card2,
		Text = "",
		AutoButtonColor = false,
		BorderSizePixel = 0,
		Parent = parent,
	})
	round(r, 5)
	local lab = label(r, text)
	lab.Position = UDim2.new(0, 8, 0, 0)
	lab.Size = UDim2.new(0.5, -8, 1, 0)
	lab.TextColor3 = C.dim
	local val = inst("TextLabel", {
		Size = UDim2.new(0.5, -8, 1, 0),
		Position = UDim2.new(0.5, 0, 0, 0),
		BackgroundTransparency = 1,
		Font = Enum.Font.GothamMedium,
		TextSize = 11,
		TextColor3 = C.accent,
		TextXAlignment = Enum.TextXAlignment.Right,
		Text = tostring(tbl[key]),
		Parent = r,
	})
	local awaiting = false
	bind(r.MouseButton1Click, function()
		awaiting = true
		val.Text = "press a key"
	end)
	bind(UIS.InputBegan, function(input)
		if awaiting and input.UserInputType == Enum.UserInputType.Keyboard then
			awaiting = false
			tbl[key] = input.KeyCode
			val.Text = tostring(input.KeyCode)
		end
	end)
	return r
end

function W.button(parent, text, fn)
	local b = inst("TextButton", {
		Size = UDim2.new(1, 0, 0, 24),
		BackgroundColor3 = C.card2,
		AutoButtonColor = false,
		Font = Enum.Font.GothamMedium,
		TextSize = 11,
		TextColor3 = C.text,
		Text = text,
		BorderSizePixel = 0,
		Parent = parent,
	})
	round(b, 5)
	bind(b.MouseButton1Click, fn)
	bind(b.MouseEnter, function()
		b.TextColor3 = C.accent
	end)
	bind(b.MouseLeave, function()
		b.TextColor3 = C.text
	end)
	return b
end

-- =========================================================
-- aimbot
-- =========================================================

local rayParams = RaycastParams.new()
if not pcall(function()
	rayParams.FilterType = Enum.RaycastFilterType.Exclude
end) then
	rayParams.FilterType = Enum.RaycastFilterType.Blacklist
end

local visibleTo, aimSpot

visibleTo = function(pl, part)
	if not S.aim.vis then
		return true
	end
	if not part then
		return false
	end
	local c = cam()
	if not c then
		return true
	end
	local ignore = {}
	if LP.Character then
		ignore[#ignore + 1] = LP.Character
	end
	if pl.Character then
		ignore[#ignore + 1] = pl.Character
	end
	if c then
		ignore[#ignore + 1] = c
	end
	rayParams.FilterDescendantsInstances = ignore
	local origins = { c.CFrame.Position }
	local lchar = LP.Character
	local lroot = lchar and lchar:FindFirstChild("HumanoidRootPart")
	if lroot then
		origins[#origins + 1] = lroot.Position
	end
	for _, origin in ipairs(origins) do
		local dir = part.Position - origin
		if dir.Magnitude < 0.6 then
			return true
		end
		local hit = World:Raycast(origin, dir, rayParams)
		if not hit then
			return true
		end
		local block = hit.Instance
		if block and block.Transparency and block.Transparency >= 0.85 then
			return true
		end
	end
	return false
end

aimSpot = function(pl)
	local char = pl.Character
	if not char then
		return nil
	end
	local head = char:FindFirstChild("Head")
	local torso = char:FindFirstChild("UpperTorso") or char:FindFirstChild("Torso")
	local root = char:FindFirstChild("HumanoidRootPart")
	local pick = S.aim.part
	if pick == "Head" then
		return head or torso or root
	elseif pick == "Torso" then
		return torso or root
	end
	if head and visibleTo(pl, head) then
		return head
	end
	return torso or head or root
end

local function targetOk(pl)
	if not pl or pl == LP or not pl.Parent then
		return false
	end
	local char = pl.Character
	if not char then
		return false
	end
	local hum = char:FindFirstChildOfClass("Humanoid")
	if not hum or hum.Health <= 0 then
		return false
	end
	if S.aim.team and LP.Team and pl.Team == LP.Team then
		return false
	end
	return true
end

local function inRange(part)
	local char = LP.Character
	local root = char and char:FindFirstChild("HumanoidRootPart")
	if not root then
		return true
	end
	return (part.Position - root.Position).Magnitude <= S.aim.range
end

local function screenOf(part)
	local c = cam()
	if not c then
		return nil
	end
	local sp, front = c:WorldToViewportPoint(part.Position)
	if not front then
		return nil
	end
	return Vector2.new(sp.X, sp.Y)
end

local function screenCenter()
	local c = cam()
	if not c then
		return nil
	end
	return Vector2.new(c.ViewportSize.X * 0.5, c.ViewportSize.Y * 0.5)
end

local function pickTarget()
	local c = cam()
	if not c then
		return nil
	end
	local vp = c.ViewportSize
	local center = Vector2.new(vp.X * 0.5, vp.Y * 0.5)
	local best, bestD = nil, math.huge
	for _, pl in ipairs(Players:GetPlayers()) do
		if targetOk(pl) then
			local part = aimSpot(pl)
			if part and inRange(part) then
				local sp = screenOf(part)
				if sp then
					local d = (sp - center).Magnitude
					if d <= S.aim.fov + 2 and d < bestD and visibleTo(pl, part) then
						best, bestD = pl, d
					end
				end
			end
		end
	end
	return best
end

local aimTarget = nil
local aimToggle = false
local nextScan = 0
local nextSwitch = 0
local camCF = nil
local aimPoint = nil
local aimVel = nil
local aimLose = 0

local function aimActive()
	if not S.aim.on then
		return false
	end
	local m = S.aim.mode
	if m == "Always" then
		return true
	end
	if m == "Toggle" then
		return aimToggle
	end
	return UIS:IsKeyDown(S.aim.key)
end

-- ragebot

local rageSaved = nil
local nextRageShot = 0
local rageLost = 0

local function camRelease()
	rageLost = 0
	camCF = nil
	if rageSaved == nil then
		return
	end
	local c = cam()
	if c then
		pcall(function()
			c.CameraType = rageSaved
		end)
	end
	rageSaved = nil
end

local function ragePick()
	local c = cam()
	if not c then
		return nil
	end
	local vp = c.ViewportSize
	local center = Vector2.new(vp.X * 0.5, vp.Y * 0.5)
	local best, bestD = nil, math.huge
	for _, pl in ipairs(Players:GetPlayers()) do
		if targetOk(pl) then
			local char = pl.Character
			local head = char and (char:FindFirstChild("Head") or char:FindFirstChild("UpperTorso") or char:FindFirstChild("HumanoidRootPart"))
			if head then
				local myRoot = LP.Character and LP.Character:FindFirstChild("HumanoidRootPart")
				local dist = myRoot and (head.Position - myRoot.Position).Magnitude or 0
				if dist <= S.rage.range then
					local sp, front = c:WorldToViewportPoint(head.Position)
					if front then
						local d = (Vector2.new(sp.X, sp.Y) - center).Magnitude
						if d <= S.rage.fov and d < bestD then
							best, bestD = pl, d
						end
					end
				end
			end
		end
	end
	return best
end

local function rageStep(dt)
	if not S.rage.on then
		camRelease()
		return
	end
	local c = cam()
	if not c then
		return
	end
	local pl = ragePick()
	local part = nil
	if pl then
		local char = pl.Character
		part = char and (char:FindFirstChild("Head") or char:FindFirstChild("UpperTorso") or char:FindFirstChild("HumanoidRootPart"))
	end
	if not part then
		rageLost = rageLost + math.clamp(dt or 0.016, 0, 0.1)
		if rageLost > 0.35 then
			camRelease()
		end
		return
	end
	rageLost = 0
	if rageSaved == nil then
		rageSaved = c.CameraType
	end
	if c.CameraType ~= Enum.CameraType.Scriptable then
		pcall(function()
			c.CameraType = Enum.CameraType.Scriptable
		end)
	end
	local myChar = LP.Character
	local myRoot = myChar and myChar:FindFirstChild("HumanoidRootPart")
	local subject = myRoot and (myRoot.Position + Vector3.new(0, 1.4, 0)) or c.CFrame.Position
	local goalPos = part.Position
	local dist = (c.CFrame.Position - subject).Magnitude
	if dist < 3 or dist > 14 then
		dist = 6.5
	end
	local dir = goalPos - subject
	if dir.Magnitude < 0.8 then
		dir = c.CFrame.LookVector
	else
		dir = dir.Unit
	end
	local goal = CFrame.lookAt(subject - dir * dist, goalPos)
	camCF = goal
	c.CFrame = goal
	if S.rage.auto then
		local now = os.clock()
		if now >= nextRageShot then
			nextRageShot = now + 0.1
			local tool = myChar and myChar:FindFirstChildOfClass("Tool")
			if tool then
				pcall(function()
					tool:Activate()
				end)
			end
		end
	end
end

local function updateAim(dt)
	dt = math.clamp(dt or 0.016, 0.001, 0.05)
	if not aimActive() then
		aimTarget = nil
		aimPoint = nil
		aimVel = nil
		aimLose = 0
		camCF = nil
		return
	end
	local now = os.clock()
	local part = aimTarget and aimSpot(aimTarget)
	if aimTarget then
		if not targetOk(aimTarget) or not part or not inRange(part) then
			aimLose = aimLose + dt
			if aimLose >= 0.18 then
				aimTarget, aimPoint, aimVel, aimLose = nil, nil, nil, 0
				part = nil
			end
		else
			aimLose = 0
		end
	end
	if not aimTarget and now >= nextScan then
		nextScan = now + 0.05
		aimTarget = pickTarget()
		aimPoint = nil
		aimVel = nil
		if aimTarget then
			nextSwitch = now + math.max(S.aim.sticky, 0.15)
		end
	end
	if aimTarget and now >= nextSwitch then
		nextSwitch = now + math.max(S.aim.sticky, 0.15)
		local better = pickTarget()
		local center = screenCenter()
		if better and better ~= aimTarget and center then
			local heldPart = aimSpot(aimTarget)
			local heldScreen = heldPart and screenOf(heldPart)
			local newPart = aimSpot(better)
			local newScreen = newPart and screenOf(newPart)
			if newScreen and (not heldScreen or (newScreen - center).Magnitude + 25 < (heldScreen - center).Magnitude * 0.6) then
				aimTarget = better
				aimPoint = nil
				aimVel = nil
			end
		end
	end
	if not aimTarget then
		camCF = nil
		return
	end
	part = part or aimSpot(aimTarget)
	local c = cam()
	if not part or not c then
		camCF = nil
		return
	end
	local char = aimTarget.Character
	local root = char and char:FindFirstChild("HumanoidRootPart")
	local vel = (root and root.AssemblyLinearVelocity) or part.AssemblyLinearVelocity
	if vel.Magnitude > 160 then
		vel = vel.Unit * 160
	end
	aimVel = aimVel and aimVel:Lerp(vel, math.clamp(dt * 10, 0, 1)) or vel
	local goalPos = part.Position + aimVel * math.clamp(S.aim.pred, 0, 0.4)
	aimPoint = aimPoint and aimPoint:Lerp(goalPos, math.clamp(dt * 22, 0, 1)) or goalPos
	local cur = c.CFrame
	if (aimPoint - cur.Position).Magnitude < 0.3 then
		camCF = nil
		return
	end
	local ok, goal = pcall(CFrame.lookAt, cur.Position, aimPoint)
	if not ok then
		camCF = nil
		return
	end
	local alpha = 1 - math.exp(-math.clamp(S.aim.smooth, 1, 40) * dt)
	if math.acos(math.clamp(cur.LookVector:Dot(goal.LookVector), -1, 1)) < math.rad(0.6) then
		alpha = 1
	end
	camCF = cur:Lerp(goal, math.clamp(alpha, 0, 1))
	c.CFrame = camCF
end

-- =========================================================
-- esp
-- =========================================================

local espState = {}

local function dropEsp(pl)
	local e = espState[pl]
	if not e then
		return
	end
	espState[pl] = nil
	if e.hl then
		e.hl:Destroy()
	end
	if e.tag then
		e.tag:Destroy()
	end
	if e.box then
		e.box:Destroy()
	end
end

local function hpColor(frac)
	return Color3.fromRGB(
		math.floor(255 * (1 - frac) + 80 * frac),
		math.floor(72 + 148 * frac),
		math.floor(82 + 20 * frac)
	)
end

local function buildEsp(pl)
	local char = pl.Character
	if not char then
		return
	end
	local head = char:FindFirstChild("Head")
	local root = char:FindFirstChild("HumanoidRootPart")
	local hum = char:FindFirstChildOfClass("Humanoid")
	if not head or not root or not hum then
		return
	end
	local col = COLORS[S.esp.color] or C.accent
	local hl = inst("Highlight", {
		Name = "KersoHL",
		Adornee = char,
		FillColor = col,
		FillTransparency = 0.75,
		OutlineColor = col,
		OutlineTransparency = 0.2,
		DepthMode = Enum.HighlightDepthMode.AlwaysOnTop,
		Parent = char,
	})
	local tag = inst("BillboardGui", {
		Name = "KersoTag",
		Adornee = head,
		Size = UDim2.fromOffset(160, 46),
		StudsOffset = Vector3.new(0, 1.6, 0),
		AlwaysOnTop = true,
		LightInfluence = 0,
		MaxDistance = 3000,
		ResetOnSpawn = false,
		Parent = PG,
	})
	local nameLbl = inst("TextLabel", {
		Size = UDim2.new(1, 0, 0, 14),
		BackgroundTransparency = 1,
		Font = Enum.Font.GothamMedium,
		TextSize = 12,
		TextColor3 = col,
		TextStrokeTransparency = 0.5,
		Text = pl.Name,
		Parent = tag,
	})
	local hpBack = inst("Frame", {
		Size = UDim2.new(1, -50, 0, 3),
		Position = UDim2.new(0, 25, 0, 17),
		BackgroundColor3 = Color3.fromRGB(0, 0, 0),
		BackgroundTransparency = 0.45,
		BorderSizePixel = 0,
		Parent = tag,
	})
	round(hpBack, 2)
	local hpFill = inst("Frame", {
		Size = UDim2.fromScale(1, 1),
		BackgroundColor3 = Color3.fromRGB(148, 226, 108),
		BorderSizePixel = 0,
		Parent = hpBack,
	})
	round(hpFill, 2)
	local dstLbl = inst("TextLabel", {
		Size = UDim2.new(1, 0, 0, 13),
		Position = UDim2.new(0, 0, 0, 23),
		BackgroundTransparency = 1,
		Font = Enum.Font.Gotham,
		TextSize = 11,
		TextColor3 = C.text,
		TextStrokeTransparency = 0.6,
		Text = "",
		Parent = tag,
	})
	local box = inst("BillboardGui", {
		Name = "KersoBox",
		Adornee = root,
		Size = UDim2.new(2.2, 0, 5.0, 0),
		AlwaysOnTop = true,
		LightInfluence = 0,
		MaxDistance = 3000,
		ResetOnSpawn = false,
		Parent = PG,
	})
	local outline = inst("Frame", {
		Size = UDim2.fromScale(1, 1),
		BackgroundTransparency = 1,
		BorderSizePixel = 0,
		Parent = box,
	})
	edge(outline, col, 1, 0.25)
	espState[pl] = {
		hl = hl,
		tag = tag,
		box = box,
		nameLbl = nameLbl,
		hpBack = hpBack,
		hpFill = hpFill,
		dstLbl = dstLbl,
	}
end

local espAcc = 0
local function updateEsp(dt)
	if not S.esp.on then
		if next(espState) ~= nil then
			for pl in pairs(espState) do
				dropEsp(pl)
			end
		end
		return
	end
	espAcc = espAcc + dt
	if espAcc < 0.08 then
		return
	end
	espAcc = 0
	local c = cam()
	if not c then
		return
	end
	local camPos = c.CFrame.Position
	local col = COLORS[S.esp.color] or C.accent
	for _, pl in ipairs(Players:GetPlayers()) do
		local char = pl.Character
		local hum = char and char:FindFirstChildOfClass("Humanoid")
		local root = char and char:FindFirstChild("HumanoidRootPart")
		local friendly = S.esp.team and LP.Team and pl.Team == LP.Team
		if pl == LP or not char or not hum or not root or hum.Health <= 0 or friendly then
			dropEsp(pl)
		else
			if not espState[pl] then
				buildEsp(pl)
			end
			local e = espState[pl]
			if e then
				local d = (root.Position - camPos).Magnitude
				local near = d <= S.esp.range
				e.tag.Enabled = near
				e.hl.Enabled = near
				e.box.Enabled = near and S.esp.box
				e.hl.Adornee = char
				e.hl.FillColor = col
				e.hl.OutlineColor = col
				e.hl.FillTransparency = S.esp.chams and 0.75 or 1
				e.nameLbl.Visible = S.esp.name
				e.nameLbl.Text = pl.Name
				e.nameLbl.TextColor3 = col
				e.hpBack.Visible = S.esp.hp
				local frac = math.clamp(hum.Health / math.max(hum.MaxHealth, 1), 0, 1)
				e.hpFill.Size = UDim2.fromScale(frac, 1)
				e.hpFill.BackgroundColor3 = hpColor(frac)
				e.dstLbl.Visible = S.esp.dst
				e.dstLbl.Text = string.format("%d studs", math.floor(d + 0.5))
			end
		end
	end
end

-- =========================================================
-- silent aim
-- =========================================================

local silentState = {}
local silentAcc = 0

local function dropSilent(pl)
	local e = silentState[pl]
	if not e then
		return
	end
	silentState[pl] = nil
	if e.weld then
		e.weld:Destroy()
	end
	if e.part then
		e.part:Destroy()
	end
end

local function silentStep(dt)
	if not S.silent.on then
		if next(silentState) ~= nil then
			for pl in pairs(silentState) do
				dropSilent(pl)
			end
		end
		return
	end
	silentAcc = silentAcc + dt
	if silentAcc < 0.25 then
		return
	end
	silentAcc = 0
	local size = math.clamp(S.silent.size, 1, 5) * 1.7
	local myRoot = LP.Character and LP.Character:FindFirstChild("HumanoidRootPart")
	for _, pl in ipairs(Players:GetPlayers()) do
		local char = pl.Character
		local hum = char and char:FindFirstChildOfClass("Humanoid")
		local head = char and char:FindFirstChild("Head")
		local root = char and char:FindFirstChild("HumanoidRootPart")
		local ok = pl ~= LP and char and hum and head and root and hum.Health > 0
		if ok and S.aim.team and LP.Team and pl.Team == LP.Team then
			ok = false
		end
		if ok and myRoot then
			ok = (root.Position - myRoot.Position).Magnitude <= S.silent.range
		end
		if ok then
			local e = silentState[pl]
			if not e or e.head ~= head or not e.part.Parent or e.part.Parent ~= char then
				dropSilent(pl)
				local part = inst("Part", {
					Name = "KersoHitbox",
					Size = Vector3.new(size, size, size),
					Transparency = 1,
					Material = Enum.Material.SmoothPlastic,
					CanCollide = false,
					CanTouch = false,
					Massless = true,
					CastShadow = false,
					Anchored = true,
					CFrame = head.CFrame,
					TopSurface = Enum.SurfaceType.Smooth,
					BottomSurface = Enum.SurfaceType.Smooth,
					Parent = char,
				})
				local weld = inst("Weld", { Part0 = head, Part1 = part, CFrame = CFrame.new() }, part)
				part.Anchored = false
				silentState[pl] = { part = part, weld = weld, head = head }
			else
				e.part.Size = Vector3.new(size, size, size)
			end
		else
			dropSilent(pl)
		end
	end
end

-- =========================================================
-- skin changer
-- =========================================================

local SKINS = {
	Gold = Color3.fromRGB(255, 196, 64),
	Teal = Color3.fromRGB(45, 212, 191),
	Red = Color3.fromRGB(244, 92, 92),
	Purple = Color3.fromRGB(168, 120, 255),
	White = Color3.fromRGB(240, 244, 248),
}

local BODY_PARTS = {
	Head = true,
	Torso = true,
	UpperTorso = true,
	LowerTorso = true,
	LeftHand = true,
	RightHand = true,
	LeftFoot = true,
	RightFoot = true,
	LeftUpperArm = true,
	LeftLowerArm = true,
	RightUpperArm = true,
	RightLowerArm = true,
	LeftUpperLeg = true,
	LeftLowerLeg = true,
	RightUpperLeg = true,
	RightLowerLeg = true,
}

local skinSaved = {}
local skinAcc = 0
local skinHL = nil

local function skinRestore()
	for part, old in pairs(skinSaved) do
		if part.Parent then
			part.Color = old[1]
			part.Material = old[2]
		end
	end
	skinSaved = {}
	if skinHL then
		skinHL:Destroy()
		skinHL = nil
	end
end

local function skinStep(dt)
	if not S.skin.on then
		if next(skinSaved) ~= nil then
			skinRestore()
		end
		return
	end
	local rainbow = S.skin.color == "Rainbow"
	skinAcc = skinAcc + dt
	if skinAcc < (rainbow and 0.06 or 0.4) then
		return
	end
	skinAcc = 0
	local col
	if rainbow then
		col = Color3.fromHSV((os.clock() * 0.25) % 1, 0.72, 1)
	else
		col = SKINS[S.skin.color] or SKINS.Gold
	end
	local char = LP.Character
	if not char then
		return
	end
	local mode = S.skin.mode
	local tool = char:FindFirstChildOfClass("Tool")
	if tool and (mode == "Weapon" or mode == "Both") then
		for _, d in ipairs(tool:GetDescendants()) do
			if d:IsA("BasePart") then
				if not skinSaved[d] then
					skinSaved[d] = { d.Color, d.Material }
				end
				d.Color = col
				d.Material = Enum.Material.Neon
			end
		end
	end
	if mode == "Character" or mode == "Both" then
		for _, d in ipairs(char:GetChildren()) do
			if d:IsA("BasePart") and BODY_PARTS[d.Name] then
				if not skinSaved[d] then
					skinSaved[d] = { d.Color, d.Material }
				end
				d.Color = col
			end
		end
	end
	local adornee = nil
	if (mode == "Weapon" or mode == "Both") and tool then
		adornee = tool
	elseif mode == "Character" or mode == "Both" then
		adornee = char
	end
	if adornee then
		if not skinHL or not skinHL.Parent then
			skinHL = inst("Highlight", {
				Name = "KersoSkin",
				FillTransparency = 0.35,
				OutlineTransparency = 0.15,
				DepthMode = Enum.HighlightDepthMode.AlwaysOnTop,
				Parent = gui,
			})
		end
		skinHL.Adornee = adornee
		skinHL.FillColor = col
		skinHL.OutlineColor = col
	elseif skinHL then
		skinHL.Adornee = nil
	end
end

-- =========================================================
-- movement
-- =========================================================

local flyBV = nil
local flyBG = nil

local function stopFly()
	if flyBV then
		flyBV:Destroy()
		flyBV = nil
	end
	if flyBG then
		flyBG:Destroy()
		flyBG = nil
	end
	local char = LP.Character
	local hum = char and char:FindFirstChildOfClass("Humanoid")
	if hum then
		hum.PlatformStand = false
	end
end

local function flyStep()
	if not S.mov.flyOn then
		if flyBV then
			stopFly()
		end
		return
	end
	local char = LP.Character
	local root = char and char:FindFirstChild("HumanoidRootPart")
	if not root then
		return
	end
	local hum = char:FindFirstChildOfClass("Humanoid")
	if not flyBV then
		flyBV = inst("BodyVelocity", {
			MaxForce = Vector3.new(1e5, 1e5, 1e5),
			P = 1250,
			Velocity = Vector3.zero,
			Parent = root,
		})
		flyBG = inst("BodyGyro", {
			MaxTorque = Vector3.new(4000, 4000, 0),
			P = 3000,
			D = 200,
			CFrame = root.CFrame,
			Parent = root,
		})
	elseif flyBV.Parent ~= root then
		flyBV.Parent = root
		flyBG.Parent = root
	end
	if hum then
		hum.PlatformStand = true
	end
	local c = cam()
	if not c then
		return
	end
	local look = c.CFrame.LookVector
	local right = c.CFrame.RightVector
	local move = Vector3.zero
	if UIS:IsKeyDown(Enum.KeyCode.W) then
		move = move + look
	end
	if UIS:IsKeyDown(Enum.KeyCode.S) then
		move = move - look
	end
	if UIS:IsKeyDown(Enum.KeyCode.D) then
		move = move + right
	end
	if UIS:IsKeyDown(Enum.KeyCode.A) then
		move = move - right
	end
	if UIS:IsKeyDown(Enum.KeyCode.Space) then
		move = move + Vector3.new(0, 1, 0)
	end
	if UIS:IsKeyDown(Enum.KeyCode.LeftControl) then
		move = move - Vector3.new(0, 1, 0)
	end
	if move.Magnitude > 0 then
		flyBV.Velocity = move.Unit * S.mov.flySpeed
	else
		flyBV.Velocity = Vector3.zero
	end
	flyBG.CFrame = CFrame.lookAt(root.Position, root.Position + look)
end

local function speedStep()
	if not S.mov.speedOn then
		return
	end
	local char = LP.Character
	local hum = char and char:FindFirstChildOfClass("Humanoid")
	if hum and hum.WalkSpeed ~= S.mov.speed then
		hum.WalkSpeed = S.mov.speed
	end
end

local lastJump = 0
bind(UIS.JumpRequest, function()
	if not S.mov.infJump then
		return
	end
	local now = os.clock()
	if now - lastJump < S.mov.jumpCd then
		return
	end
	local char = LP.Character
	local hum = char and char:FindFirstChildOfClass("Humanoid")
	if not hum then
		return
	end
	if S.mov.airOnly and hum.FloorMaterial ~= Enum.Material.Air then
		return
	end
	lastJump = now
	hum:ChangeState(Enum.HumanoidStateType.Jumping)
	task.delay(0.02, function()
		if hum.Parent then
			hum:ChangeState(Enum.HumanoidStateType.Jumping)
		end
	end)
end)

bind(UIS.InputBegan, function(input, processed)
	if processed or input.UserInputType ~= Enum.UserInputType.Keyboard then
		return
	end
	if input.KeyCode == S.aim.key and S.aim.mode == "Toggle" then
		aimToggle = not aimToggle
	end
end)

-- =========================================================
-- pages
-- =========================================================

local pAim = addTab("Aim")
local pVis = addTab("Visuals")
local pMov = addTab("Move")
local pSkin = addTab("Skin")
for i, t in ipairs(pages) do
	bind(t.btn.MouseButton1Click, function()
		selectTab(i)
	end)
end
selectTab(1)

local aimMain = card(pAim, "Aimbot")
W.switch(aimMain, "Enable aimbot", S.aim, "on", refreshFov)
W.dropdown(aimMain, "Aim part", { "Head", "Torso", "Auto" }, S.aim, "part")
W.dropdown(aimMain, "Activation", { "Always", "Hold", "Toggle" }, S.aim, "mode")
W.keybind(aimMain, "Aim key", S.aim, "key")

local aimTune = card(pAim, "Target")
W.slider(aimTune, "Field of view", 20, 500, 5, S.aim, "fov", refreshFov)
W.slider(aimTune, "Range", 50, 1200, 25, S.aim, "range")
W.slider(aimTune, "Smoothness", 2, 40, 1, S.aim, "smooth")
W.slider(aimTune, "Prediction", 0, 0.4, 0.01, S.aim, "pred")
W.slider(aimTune, "Sticky time", 0, 3, 0.1, S.aim, "sticky")
W.switch(aimTune, "Visible check", S.aim, "vis")
W.switch(aimTune, "Team check", S.aim, "team")
W.switch(aimTune, "Show field of view", S.aim, "showFov", refreshFov)

local rageCard = card(pAim, "Ragebot")
W.switch(rageCard, "Enable ragebot", S.rage, "on", refreshFov)
W.slider(rageCard, "Rage field of view", 40, 1200, 20, S.rage, "fov", refreshFov)
W.slider(rageCard, "Rage range", 50, 1200, 25, S.rage, "range")
W.switch(rageCard, "Auto shoot", S.rage, "auto")

local silentCard = card(pAim, "Silent aim")
W.switch(silentCard, "Enable silent aim", S.silent, "on")
W.slider(silentCard, "Hitbox size", 1, 5, 0.1, S.silent, "size")
W.slider(silentCard, "Hitbox range", 50, 900, 25, S.silent, "range")
inst("TextLabel", {
	Size = UDim2.new(1, 0, 0, 12),
	BackgroundTransparency = 1,
	Font = Enum.Font.Gotham,
	TextSize = 10,
	TextColor3 = C.dim,
	TextXAlignment = Enum.TextXAlignment.Left,
	Text = "Expands enemy head hitboxes locally",
	Parent = silentCard,
})

local espMain = card(pVis, "Player ESP")
W.switch(espMain, "Enable ESP", S.esp, "on")
W.switch(espMain, "Names", S.esp, "name")
W.switch(espMain, "Health bar", S.esp, "hp")
W.switch(espMain, "Distance", S.esp, "dst")
W.switch(espMain, "Chams", S.esp, "chams")
W.switch(espMain, "Box", S.esp, "box")

local espTune = card(pVis, "Style")
W.dropdown(espTune, "Color", { "Teal", "Blue", "Pink", "Red", "Lime", "White" }, S.esp, "color")
W.slider(espTune, "Max distance", 50, 2000, 25, S.esp, "range")
W.switch(espTune, "Team check", S.esp, "team")

local moveMain = card(pMov, "Speed")
W.switch(moveMain, "Enable speed", S.mov, "speedOn")
W.slider(moveMain, "Walk speed", 16, 200, 1, S.mov, "speed")

local flyMain = card(pMov, "Fly")
W.switch(flyMain, "Enable fly", S.mov, "flyOn")
W.slider(flyMain, "Fly speed", 10, 300, 5, S.mov, "flySpeed")
inst("TextLabel", {
	Size = UDim2.new(1, 0, 0, 12),
	BackgroundTransparency = 1,
	Font = Enum.Font.Gotham,
	TextSize = 10,
	TextColor3 = C.dim,
	TextXAlignment = Enum.TextXAlignment.Left,
	Text = "WASD to move, Space up, LeftControl down",
	Parent = flyMain,
})

local jumpMain = card(pMov, "Infinite jump")
W.switch(jumpMain, "Enable infinite jump", S.mov, "infJump")
W.switch(jumpMain, "Air only", S.mov, "airOnly")
W.slider(jumpMain, "Jump cooldown", 0, 0.6, 0.01, S.mov, "jumpCd")

local skinMain = card(pSkin, "Skin changer")
W.switch(skinMain, "Enable skin changer", S.skin, "on")
W.dropdown(skinMain, "Mode", { "Weapon", "Character", "Both" }, S.skin, "mode")
W.dropdown(skinMain, "Color", { "Gold", "Teal", "Red", "Purple", "White", "Rainbow" }, S.skin, "color")
inst("TextLabel", {
	Size = UDim2.new(1, 0, 0, 12),
	BackgroundTransparency = 1,
	Font = Enum.Font.Gotham,
	TextSize = 10,
	TextColor3 = C.dim,
	TextXAlignment = Enum.TextXAlignment.Left,
	Text = "Local visual only, others do not see it",
	Parent = skinMain,
})

local misc = card(pMov, "Session")
local unload
W.button(misc, "Unload script", function()
	unload()
end)

-- =========================================================
-- unload and start
-- =========================================================

unload = function()
	pcall(function()
		stopFly()
		local char = LP.Character
		local hum = char and char:FindFirstChildOfClass("Humanoid")
		if hum then
			hum.WalkSpeed = 16
		end
		camCF = nil
		pcall(function()
			RunService:UnbindFromRenderStep("KersoAim")
		end)
		for _, cn in ipairs(conns) do
			pcall(function()
				cn:Disconnect()
			end)
		end
		conns = {}
		camRelease()
		for pl in pairs(espState) do
			dropEsp(pl)
		end
		for pl in pairs(silentState) do
			dropSilent(pl)
		end
		skinRestore()
		if gui then
			gui:Destroy()
		end
	end)
	_G.Kerso = nil
end

bind(unloadBtn.MouseButton1Click, function()
	unload()
end)
bind(unloadBtn.MouseEnter, function()
	unloadBtn.TextColor3 = C.text
end)
bind(unloadBtn.MouseLeave, function()
	unloadBtn.TextColor3 = C.dim
end)

_G.Kerso = { unload = unload }

RunService:BindToRenderStep("KersoAim", Enum.RenderPriority.Camera.Value + 1, function(dt)
	if S.rage.on then
		rageStep(dt)
	else
		camRelease()
		updateAim(dt)
	end
end)

pcall(function()
	if RunService.PreRender then
		bind(RunService.PreRender, function()
			if not camCF then
				return
			end
			local c = cam()
			if not c then
				return
			end
			local pos = (c.CFrame.Position - camCF.Position).Magnitude
			local dot = c.CFrame.LookVector:Dot(camCF.LookVector)
			if pos > 0.08 or dot < 0.9995 then
				c.CFrame = camCF
			end
		end)
	end
end)

bind(RunService.Stepped, function()
	flyStep()
	speedStep()
end)

bind(RunService.Heartbeat, function(dt)
	updateEsp(dt)
	silentStep(dt)
	skinStep(dt)
end)

bind(Players.PlayerRemoving, function(pl)
	dropEsp(pl)
end)

refreshFov()

local curtain = inst("Frame", {
	Size = UDim2.fromScale(1, 1),
	BackgroundColor3 = C.win,
	BorderSizePixel = 0,
	ZIndex = 20,
	Parent = win,
})
round(curtain, 9)
winScale.Scale = 0.94
task.spawn(function()
	tw(winScale, 0.22, { Scale = 1 }, Enum.EasingStyle.Quint)
	task.wait(0.14)
	tw(curtain, 0.18, { BackgroundTransparency = 1 })
	task.wait(0.2)
	curtain:Destroy()
end)
