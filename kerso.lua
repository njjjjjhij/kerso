--[[
	Kerso Script | Rivals
	Loader:
		loadstring(game:HttpGet("https://raw.githubusercontent.com/njjjjjhij/kerso/main/kerso.lua"))()

	Floating K icon opens and closes the menu, drag it anywhere.
	Running the script again replaces the previous copy.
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

local function camera()
	return World.CurrentCamera
end

local function new(class, props, parent)
	local inst = Instance.new(class)
	for k, v in pairs(props or {}) do
		inst[k] = v
	end
	if parent then
		inst.Parent = parent
	end
	return inst
end

local function corner(inst, r)
	return new("UICorner", { CornerRadius = UDim.new(0, r or 6) }, inst)
end

local function stroke(inst, color, thick, trans)
	return new("UIStroke", {
		Color = color,
		Thickness = thick or 1,
		Transparency = trans or 0,
		ApplyStrokeMode = Enum.ApplyStrokeMode.Border,
	}, inst)
end

local function tw(inst, t, props, style, dir)
	local tween = TweenService:Create(
		inst,
		TweenInfo.new(t, style or Enum.EasingStyle.Quad, dir or Enum.EasingDirection.Out),
		props
	)
	tween:Play()
	return tween
end

local conns = {}
local function bind(signal, fn)
	local c = signal:Connect(fn)
	table.insert(conns, c)
	return c
end

local C = {
	bg = Color3.fromRGB(15, 16, 18),
	panel = Color3.fromRGB(22, 23, 26),
	row = Color3.fromRGB(28, 29, 33),
	rowHi = Color3.fromRGB(38, 40, 46),
	accent = Color3.fromRGB(0, 206, 190),
	accent2 = Color3.fromRGB(255, 108, 168),
	text = Color3.fromRGB(232, 236, 240),
	dim = Color3.fromRGB(140, 146, 156),
	off = Color3.fromRGB(72, 76, 85),
	line = Color3.fromRGB(44, 47, 53),
}

local COLORS = {
	Teal = Color3.fromRGB(0, 206, 190),
	Pink = Color3.fromRGB(255, 108, 168),
	Red = Color3.fromRGB(255, 74, 74),
	Lime = Color3.fromRGB(140, 240, 90),
	White = Color3.fromRGB(240, 244, 248),
	Purple = Color3.fromRGB(178, 132, 255),
}

local DEFAULTS = {
	aim = {
		on = false,
		part = "Head",
		mode = "Hold",
		key = Enum.KeyCode.E,
		fov = 170,
		smooth = 14,
		pred = 0.08,
		sticky = 0.45,
		range = 500,
		vis = true,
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
		range = 600,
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
}

local S = { aim = {}, esp = {}, mov = {} }
for group, values in pairs(DEFAULTS) do
	for k, v in pairs(values) do
		S[group][k] = v
	end
end

-- =========================================================
-- GUI shell
-- =========================================================

local gui = new("ScreenGui", {
	Name = "KersoScript",
	ResetOnSpawn = false,
	IgnoreGuiInset = true,
	ZIndexBehavior = Enum.ZIndexBehavior.Sibling,
	DisplayOrder = 9999,
}, PG)

local icon = new("TextButton", {
	Name = "KersoIcon",
	AnchorPoint = Vector2.new(0.5, 0.5),
	Position = UDim2.new(0, 44, 0.5, 0),
	Size = UDim2.fromOffset(52, 52),
	BackgroundColor3 = C.accent,
	AutoButtonColor = false,
	BorderSizePixel = 0,
	Text = "",
	Parent = gui,
})
corner(icon, 26)
local iconGrad = new("UIGradient", {
	Color = ColorSequence.new({
		ColorSequenceKeypoint.new(0, C.accent),
		ColorSequenceKeypoint.new(1, C.accent2),
	}),
	Rotation = 45,
}, icon)
local iconStroke = stroke(icon, Color3.fromRGB(255, 255, 255), 1.5, 0.25)
local iconText = new("TextLabel", {
	Size = UDim2.fromScale(1, 1),
	BackgroundTransparency = 1,
	Font = Enum.Font.GothamBlack,
	TextSize = 24,
	TextColor3 = Color3.fromRGB(255, 255, 255),
	Text = "K",
	Parent = icon,
})
local iconShadow = new("Frame", {
	AnchorPoint = Vector2.new(0.5, 0.5),
	Position = UDim2.new(0.5, 0, 0.5, 0),
	Size = UDim2.fromScale(1, 1),
	BackgroundColor3 = C.accent,
	BackgroundTransparency = 1,
	BorderSizePixel = 0,
	ZIndex = -1,
	Parent = icon,
})
corner(iconShadow, 26)
stroke(iconShadow, C.accent, 2, 0.5)

TweenService:Create(iconShadow, TweenInfo.new(1.2, Enum.EasingStyle.Sine, Enum.EasingDirection.InOut, -1, true), {
	Size = UDim2.fromScale(1.45, 1.45),
	BackgroundTransparency = 0.55,
}):Play()

local win = new("Frame", {
	Name = "Window",
	AnchorPoint = Vector2.new(0.5, 0.5),
	Position = UDim2.fromScale(0.5, 0.5),
	Size = UDim2.fromOffset(560, 360),
	BackgroundColor3 = C.bg,
	BorderSizePixel = 0,
	Parent = gui,
})
corner(win, 10)
stroke(win, C.line, 1, 0)

local winScale = new("UIScale", { Scale = 1 }, win)

local header = new("Frame", {
	Size = UDim2.new(1, 0, 0, 34),
	BackgroundColor3 = C.accent,
	BorderSizePixel = 0,
	Parent = win,
})
corner(header, 10)

local titleName = new("TextLabel", {
	Size = UDim2.new(0, 200, 1, 0),
	Position = UDim2.new(0, 12, 0, 0),
	BackgroundTransparency = 1,
	Font = Enum.Font.Code,
	TextSize = 15,
	TextColor3 = Color3.fromRGB(8, 12, 12),
	TextXAlignment = Enum.TextXAlignment.Left,
	Text = "KERSO",
	Parent = header,
})

local titleSub = new("TextLabel", {
	Size = UDim2.new(0, 200, 1, 0),
	Position = UDim2.new(0, 74, 0, 0),
	BackgroundTransparency = 1,
	Font = Enum.Font.Code,
	TextSize = 11,
	TextColor3 = Color3.fromRGB(8, 12, 12),
	TextTransparency = 0.35,
	TextXAlignment = Enum.TextXAlignment.Left,
	Text = "// rivals",
	Parent = header,
})

local closeBtn = new("TextButton", {
	Size = UDim2.fromOffset(20, 20),
	Position = UDim2.new(1, -26, 0.5, -10),
	BackgroundTransparency = 1,
	Font = Enum.Font.Code,
	TextSize = 15,
	TextColor3 = Color3.fromRGB(8, 12, 12),
	Text = "x",
	AutoButtonColor = false,
	Parent = header,
})

local loadBar = new("Frame", {
	Size = UDim2.new(0, 0, 0, 2),
	Position = UDim2.new(0, 0, 1, -2),
	BackgroundColor3 = Color3.fromRGB(255, 255, 255),
	BackgroundTransparency = 0.25,
	BorderSizePixel = 0,
	Parent = header,
})

local body = new("ScrollingFrame", {
	Size = UDim2.new(1, -14, 1, -46),
	Position = UDim2.new(0, 7, 0, 40),
	BackgroundTransparency = 1,
	BorderSizePixel = 0,
	ScrollBarThickness = 3,
	ScrollBarImageColor3 = C.dim,
	CanvasSize = UDim2.new(0, 0, 0, 0),
	AutomaticCanvasSize = Enum.AutomaticSize.Y,
	ScrollingDirection = Enum.ScrollingDirection.Y,
	Parent = win,
})

local grid = new("Frame", {
	Size = UDim2.new(1, -4, 0, 0),
	AutomaticSize = Enum.AutomaticSize.Y,
	BackgroundTransparency = 1,
	BorderSizePixel = 0,
	Parent = body,
})
new("UIListLayout", {
	FillDirection = Enum.FillDirection.Horizontal,
	SortOrder = Enum.SortOrder.LayoutOrder,
	Padding = UDim.new(0, 6),
}, grid)

local colLeft = new("Frame", {
	Size = UDim2.new(0.5, -3, 0, 0),
	AutomaticSize = Enum.AutomaticSize.Y,
	BackgroundTransparency = 1,
	BorderSizePixel = 0,
	Parent = grid,
})
new("UIListLayout", { SortOrder = Enum.SortOrder.LayoutOrder, Padding = UDim.new(0, 6) }, colLeft)

local colRight = new("Frame", {
	Size = UDim2.new(0.5, -3, 0, 0),
	AutomaticSize = Enum.AutomaticSize.Y,
	BackgroundTransparency = 1,
	BorderSizePixel = 0,
	Parent = grid,
})
new("UIListLayout", { SortOrder = Enum.SortOrder.LayoutOrder, Padding = UDim.new(0, 6) }, colRight)

local fovCircle = new("Frame", {
	AnchorPoint = Vector2.new(0.5, 0.5),
	Position = UDim2.fromScale(0.5, 0.5),
	Size = UDim2.fromOffset(S.aim.fov * 2, S.aim.fov * 2),
	BackgroundTransparency = 1,
	BorderSizePixel = 0,
	Visible = false,
	Parent = gui,
})
corner(fovCircle, 9999)
local fovStroke = stroke(fovCircle, C.accent, 1.5, 0.45)

local function refreshFov()
	fovCircle.Size = UDim2.fromOffset(S.aim.fov * 2, S.aim.fov * 2)
	fovCircle.Visible = S.aim.on and S.aim.showFov
end

-- =========================================================
-- Drag handling
-- =========================================================

local function draggable(frame, handle)
	local dragging = false
	local startInput = Vector2.zero
	local startPos = UDim2.new()
	bind(handle.InputBegan, function(input)
		if input.UserInputType == Enum.UserInputType.MouseButton1
			or input.UserInputType == Enum.UserInputType.Touch then
			dragging = true
			startInput = Vector2.new(input.Position.X, input.Position.Y)
			startPos = frame.Position
		end
	end)
	bind(UIS.InputChanged, function(input)
		if not dragging then
			return
		end
		if input.UserInputType == Enum.UserInputType.MouseMovement
			or input.UserInputType == Enum.UserInputType.Touch then
			local d = Vector2.new(input.Position.X, input.Position.Y) - startInput
			frame.Position = UDim2.new(
				startPos.X.Scale,
				startPos.X.Offset + d.X,
				startPos.Y.Scale,
				startPos.Y.Offset + d.Y
			)
		end
	end)
	bind(UIS.InputEnded, function(input)
		if input.UserInputType == Enum.UserInputType.MouseButton1
			or input.UserInputType == Enum.UserInputType.Touch then
			dragging = false
		end
	end)
end

draggable(win, header)

local winOpen = true
local function setOpen(state)
	winOpen = state
	if state then
		win.Visible = true
		winScale.Scale = 0.9
		tw(winScale, 0.24, { Scale = 1 }, Enum.EasingStyle.Back, Enum.EasingDirection.Out)
		tw(win, 0.16, { BackgroundTransparency = 0 })
	else
		tw(winScale, 0.14, { Scale = 0.9 }, Enum.EasingStyle.Quad, Enum.EasingDirection.In)
		task.delay(0.14, function()
			if not winOpen then
				win.Visible = false
			end
		end)
	end
end

bind(closeBtn.MouseButton1Click, function()
	setOpen(false)
end)

local iconDrag = false
local iconMoved = 0
local iconStart = Vector2.zero
local iconStartPos = UDim2.new()
bind(icon.InputBegan, function(input)
	if input.UserInputType == Enum.UserInputType.MouseButton1
		or input.UserInputType == Enum.UserInputType.Touch then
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
	if input.UserInputType == Enum.UserInputType.MouseMovement
		or input.UserInputType == Enum.UserInputType.Touch then
		local d = Vector2.new(input.Position.X, input.Position.Y) - iconStart
		iconMoved = math.max(iconMoved, d.Magnitude)
		icon.Position = UDim2.new(0, iconStartPos.X.Offset + d.X, 0, iconStartPos.Y.Offset + d.Y)
	end
end)
bind(UIS.InputEnded, function(input)
	if not iconDrag then
		return
	end
	if input.UserInputType == Enum.UserInputType.MouseButton1
		or input.UserInputType == Enum.UserInputType.Touch then
		iconDrag = false
		if iconMoved < 6 then
			setOpen(not winOpen)
			tw(icon, 0.12, { Size = UDim2.fromOffset(46, 46) })
			task.delay(0.12, function()
				tw(icon, 0.18, { Size = UDim2.fromOffset(52, 52) }, Enum.EasingStyle.Back, Enum.EasingDirection.Out)
			end)
		end
	end
end)

bind(icon.MouseEnter, function()
	tw(icon, 0.15, { Size = UDim2.fromOffset(58, 58) }, Enum.EasingStyle.Quad, Enum.EasingDirection.Out)
	iconText.TextColor3 = Color3.fromRGB(255, 255, 255)
end)
bind(icon.MouseLeave, function()
	tw(icon, 0.15, { Size = UDim2.fromOffset(52, 52) })
end)

-- =========================================================
-- Widgets
-- =========================================================

local W = {}

function W.toggle(parent, text, tbl, key, onChange)
	local holder = new("Frame", {
		Size = UDim2.new(1, 0, 0, 20),
		BackgroundTransparency = 1,
		BorderSizePixel = 0,
		Parent = parent,
	})
	local lab = new("TextLabel", {
		Size = UDim2.new(1, -22, 1, 0),
		BackgroundTransparency = 1,
		Font = Enum.Font.Code,
		TextSize = 12,
		TextColor3 = C.text,
		TextXAlignment = Enum.TextXAlignment.Left,
		Text = text,
		Parent = holder,
	})
	local btn = new("TextButton", {
		Size = UDim2.fromOffset(18, 18),
		Position = UDim2.new(1, -18, 0.5, -9),
		BackgroundTransparency = 1,
		Font = Enum.Font.Code,
		TextSize = 13,
		AutoButtonColor = false,
		Parent = holder,
	})
	local function refresh()
		btn.Text = tbl[key] and "-" or "+"
		btn.TextColor3 = tbl[key] and C.accent or C.off
		lab.TextColor3 = tbl[key] and C.accent or C.text
	end
	bind(btn.MouseButton1Click, function()
		tbl[key] = not tbl[key]
		refresh()
		if onChange then
			onChange(tbl[key])
		end
	end)
	refresh()
	return holder
end

function W.slider(parent, text, min, max, step, tbl, key, onChange)
	local holder = new("Frame", {
		Size = UDim2.new(1, 0, 0, 34),
		BackgroundTransparency = 1,
		BorderSizePixel = 0,
		Parent = parent,
	})
	local top = new("Frame", {
		Size = UDim2.new(1, 0, 0, 14),
		BackgroundTransparency = 1,
		BorderSizePixel = 0,
		Parent = holder,
	})
	local lab = new("TextLabel", {
		Size = UDim2.new(1, -52, 1, 0),
		BackgroundTransparency = 1,
		Font = Enum.Font.Code,
		TextSize = 12,
		TextColor3 = C.text,
		TextXAlignment = Enum.TextXAlignment.Left,
		Text = text,
		Parent = top,
	})
	local val = new("TextLabel", {
		Size = UDim2.fromOffset(52, 14),
		Position = UDim2.new(1, -52, 0, 0),
		BackgroundTransparency = 1,
		Font = Enum.Font.Code,
		TextSize = 12,
		TextColor3 = C.accent,
		TextXAlignment = Enum.TextXAlignment.Right,
		Text = "0",
		Parent = top,
	})
	local track = new("TextButton", {
		Size = UDim2.new(1, 0, 0, 4),
		Position = UDim2.new(0, 0, 0, 24),
		BackgroundColor3 = Color3.fromRGB(48, 50, 57),
		Text = "",
		AutoButtonColor = false,
		BorderSizePixel = 0,
		Parent = holder,
	})
	corner(track, 2)
	local fill = new("Frame", {
		Size = UDim2.new(0, 0, 1, 0),
		BackgroundColor3 = C.accent,
		BorderSizePixel = 0,
		Parent = track,
	})
	corner(fill, 2)
	local knob = new("Frame", {
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = UDim2.new(0, 0, 0.5, 0),
		Size = UDim2.fromOffset(10, 10),
		BackgroundColor3 = Color3.fromRGB(240, 244, 248),
		BorderSizePixel = 0,
		Parent = track,
	})
	corner(knob, 5)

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

	local drag = false
	bind(track.InputBegan, function(input)
		if input.UserInputType == Enum.UserInputType.MouseButton1
			or input.UserInputType == Enum.UserInputType.Touch then
			drag = true
			fromX(input.Position.X)
		end
	end)
	bind(UIS.InputChanged, function(input)
		if not drag then
			return
		end
		if input.UserInputType == Enum.UserInputType.MouseMovement
			or input.UserInputType == Enum.UserInputType.Touch then
			fromX(input.Position.X)
		end
	end)
	bind(UIS.InputEnded, function(input)
		if input.UserInputType == Enum.UserInputType.MouseButton1
			or input.UserInputType == Enum.UserInputType.Touch then
			drag = false
		end
	end)

	apply(tbl[key], false)
	return holder
end

function W.dropdown(parent, text, options, tbl, key, onChange)
	local holder = new("Frame", {
		Size = UDim2.new(1, 0, 0, 0),
		AutomaticSize = Enum.AutomaticSize.Y,
		BackgroundTransparency = 1,
		BorderSizePixel = 0,
		Parent = parent,
	})
	new("UIListLayout", { SortOrder = Enum.SortOrder.LayoutOrder, Padding = UDim.new(0, 2) }, holder)

	local top = new("Frame", {
		Size = UDim2.new(1, 0, 0, 20),
		BackgroundColor3 = Color3.fromRGB(40, 42, 48),
		BorderSizePixel = 0,
		Parent = holder,
	})
	corner(top, 4)
	new("TextLabel", {
		Size = UDim2.new(0.55, -8, 1, 0),
		Position = UDim2.new(0, 6, 0, 0),
		BackgroundTransparency = 1,
		Font = Enum.Font.Code,
		TextSize = 12,
		TextColor3 = C.text,
		TextXAlignment = Enum.TextXAlignment.Left,
		Text = text,
		Parent = top,
	})
	local val = new("TextButton", {
		Size = UDim2.new(0.45, -6, 1, 0),
		Position = UDim2.new(0.55, 0, 0, 0),
		BackgroundTransparency = 1,
		Font = Enum.Font.Code,
		TextSize = 12,
		TextColor3 = C.accent,
		TextXAlignment = Enum.TextXAlignment.Right,
		Text = tostring(tbl[key]),
		AutoButtonColor = false,
		Parent = top,
	})

	local list = new("Frame", {
		Size = UDim2.new(1, -6, 0, 0),
		Position = UDim2.new(0, 6, 0, 0),
		AutomaticSize = Enum.AutomaticSize.Y,
		BackgroundColor3 = Color3.fromRGB(30, 31, 36),
		BorderSizePixel = 0,
		Visible = false,
		Parent = holder,
	})
	corner(list, 4)
	new("UIPadding", {
		PaddingTop = UDim.new(0, 2),
		PaddingBottom = UDim.new(0, 2),
	}, list)
	new("UIListLayout", { SortOrder = Enum.SortOrder.LayoutOrder, Padding = UDim.new(0, 1) }, list)

	for _, opt in ipairs(options) do
		local b = new("TextButton", {
			Size = UDim2.new(1, 0, 0, 18),
			BackgroundTransparency = 1,
			Font = Enum.Font.Code,
			TextSize = 12,
			TextColor3 = C.dim,
			TextXAlignment = Enum.TextXAlignment.Left,
			Text = "  " .. opt,
			AutoButtonColor = false,
			Parent = list,
		})
		bind(b.MouseButton1Click, function()
			tbl[key] = opt
			val.Text = tostring(opt)
			list.Visible = false
			if onChange then
				onChange(opt)
			end
		end)
	end

	bind(val.MouseButton1Click, function()
		list.Visible = not list.Visible
	end)
	return holder
end

function W.keybind(parent, text, tbl, key, onChange)
	local holder = new("Frame", {
		Size = UDim2.new(1, 0, 0, 20),
		BackgroundColor3 = Color3.fromRGB(40, 42, 48),
		BorderSizePixel = 0,
		Parent = parent,
	})
	corner(holder, 4)
	new("TextLabel", {
		Size = UDim2.new(0.55, -8, 1, 0),
		Position = UDim2.new(0, 6, 0, 0),
		BackgroundTransparency = 1,
		Font = Enum.Font.Code,
		TextSize = 12,
		TextColor3 = C.text,
		TextXAlignment = Enum.TextXAlignment.Left,
		Text = text,
		Parent = holder,
	})
	local val = new("TextButton", {
		Size = UDim2.new(0.45, -6, 1, 0),
		Position = UDim2.new(0.55, 0, 0, 0),
		BackgroundTransparency = 1,
		Font = Enum.Font.Code,
		TextSize = 12,
		TextColor3 = C.accent,
		TextXAlignment = Enum.TextXAlignment.Right,
		Text = tostring(tbl[key]),
		AutoButtonColor = false,
		Parent = holder,
	})
	local awaiting = false
	bind(val.MouseButton1Click, function()
		awaiting = true
		val.Text = "..."
	end)
	bind(UIS.InputBegan, function(input)
		if awaiting and input.UserInputType == Enum.UserInputType.Keyboard then
			awaiting = false
			tbl[key] = input.KeyCode
			val.Text = tostring(input.KeyCode)
			if onChange then
				onChange(input.KeyCode)
			end
		end
	end)
	return holder
end

function W.button(parent, text, fn)
	local b = new("TextButton", {
		Size = UDim2.new(1, 0, 0, 22),
		BackgroundColor3 = Color3.fromRGB(40, 42, 48),
		Font = Enum.Font.Code,
		TextSize = 12,
		TextColor3 = C.text,
		Text = text,
		AutoButtonColor = false,
		BorderSizePixel = 0,
		Parent = parent,
	})
	corner(b, 4)
	bind(b.MouseButton1Click, fn)
	return b
end

-- =========================================================
-- Panels
-- =========================================================

local panels = {}

local function makePanel(col, title)
	local panel = new("Frame", {
		Size = UDim2.new(1, 0, 0, 0),
		AutomaticSize = Enum.AutomaticSize.Y,
		BackgroundColor3 = C.panel,
		BorderSizePixel = 0,
		Parent = col,
	})
	corner(panel, 8)
	stroke(panel, C.line, 1, 0.1)
	new("UIListLayout", { SortOrder = Enum.SortOrder.LayoutOrder }, panel)

	local head = new("Frame", {
		Size = UDim2.new(1, 0, 0, 26),
		BackgroundColor3 = C.accent,
		BorderSizePixel = 0,
		Parent = panel,
	})
	corner(head, 8)
	new("TextLabel", {
		Size = UDim2.new(1, -28, 1, 0),
		Position = UDim2.new(0, 9, 0, 0),
		BackgroundTransparency = 1,
		Font = Enum.Font.Code,
		TextSize = 13,
		TextColor3 = Color3.fromRGB(8, 12, 12),
		TextXAlignment = Enum.TextXAlignment.Left,
		Text = title,
		Parent = head,
	})
	local collapse = new("TextButton", {
		Size = UDim2.fromOffset(20, 20),
		Position = UDim2.new(1, -24, 0.5, -10),
		BackgroundTransparency = 1,
		Font = Enum.Font.Code,
		TextSize = 15,
		TextColor3 = Color3.fromRGB(8, 12, 12),
		Text = "-",
		AutoButtonColor = false,
		Parent = head,
	})

	local content = new("Frame", {
		Size = UDim2.new(1, 0, 0, 0),
		AutomaticSize = Enum.AutomaticSize.Y,
		BackgroundTransparency = 1,
		BorderSizePixel = 0,
		Parent = panel,
	})
	new("UIPadding", {
		PaddingTop = UDim.new(0, 6),
		PaddingBottom = UDim.new(0, 6),
		PaddingLeft = UDim.new(0, 6),
		PaddingRight = UDim.new(0, 6),
	}, content)
	new("UIListLayout", { SortOrder = Enum.SortOrder.LayoutOrder, Padding = UDim.new(0, 4) }, content)

	bind(collapse.MouseButton1Click, function()
		content.Visible = not content.Visible
		collapse.Text = content.Visible and "-" or "+"
	end)

	table.insert(panels, panel)
	return content
end

local function featureBlock(parent, title, tbl, key, onChange)
	local wrap = new("Frame", {
		Size = UDim2.new(1, 0, 0, 0),
		AutomaticSize = Enum.AutomaticSize.Y,
		BackgroundColor3 = C.row,
		BorderSizePixel = 0,
		Parent = parent,
	})
	corner(wrap, 5)
	new("UIListLayout", { SortOrder = Enum.SortOrder.LayoutOrder, Padding = UDim.new(0, 3) }, wrap)
	new("UIPadding", {
		PaddingTop = UDim.new(0, 3),
		PaddingBottom = UDim.new(0, 3),
		PaddingLeft = UDim.new(0, 6),
		PaddingRight = UDim.new(0, 4),
	}, wrap)

	local top = new("Frame", {
		Size = UDim2.new(1, 0, 0, 20),
		BackgroundTransparency = 1,
		BorderSizePixel = 0,
		Parent = wrap,
	})
	local lab = new("TextLabel", {
		Size = UDim2.new(1, -44, 1, 0),
		BackgroundTransparency = 1,
		Font = Enum.Font.Code,
		TextSize = 12,
		TextColor3 = C.text,
		TextXAlignment = Enum.TextXAlignment.Left,
		Text = title,
		Parent = top,
	})
	local arrow = new("TextButton", {
		Size = UDim2.fromOffset(16, 16),
		Position = UDim2.new(1, -34, 0.5, -8),
		BackgroundTransparency = 1,
		Font = Enum.Font.Code,
		TextSize = 12,
		TextColor3 = C.dim,
		Text = ">",
		AutoButtonColor = false,
		Parent = top,
	})
	local tog = new("TextButton", {
		Size = UDim2.fromOffset(16, 16),
		Position = UDim2.new(1, -16, 0.5, -8),
		BackgroundTransparency = 1,
		Font = Enum.Font.Code,
		TextSize = 13,
		TextColor3 = C.off,
		Text = "+",
		AutoButtonColor = false,
		Parent = top,
	})

	local settings = new("Frame", {
		Size = UDim2.new(1, 0, 0, 0),
		AutomaticSize = Enum.AutomaticSize.Y,
		BackgroundTransparency = 1,
		BorderSizePixel = 0,
		Visible = false,
		Parent = wrap,
	})
	new("UIListLayout", { SortOrder = Enum.SortOrder.LayoutOrder, Padding = UDim.new(0, 3) }, settings)
	new("UIPadding", { PaddingTop = UDim.new(0, 3), PaddingBottom = UDim.new(0, 2) }, settings)

	local function refresh()
		tog.Text = tbl[key] and "-" or "+"
		tog.TextColor3 = tbl[key] and C.accent or C.off
		lab.TextColor3 = tbl[key] and C.accent or C.text
	end

	bind(tog.MouseButton1Click, function()
		tbl[key] = not tbl[key]
		refresh()
		if onChange then
			onChange(tbl[key])
		end
	end)
	bind(arrow.MouseButton1Click, function()
		settings.Visible = not settings.Visible
		arrow.Text = settings.Visible and "v" or ">"
	end)

	refresh()
	return settings
end

-- =========================================================
-- Systems: aimbot
-- =========================================================

local rayParams = RaycastParams.new()
if not pcall(function()
	rayParams.FilterType = Enum.RaycastFilterType.Exclude
end) then
	rayParams.FilterType = Enum.RaycastFilterType.Blacklist
end

local function visibleToCam(pl, part)
	if not S.aim.vis then
		return true
	end
	local cam = camera()
	if not cam then
		return true
	end
	local ignore = {}
	if LP.Character then
		table.insert(ignore, LP.Character)
	end
	if pl.Character then
		table.insert(ignore, pl.Character)
	end
	rayParams.FilterDescendantsInstances = ignore
	local origin = cam.CFrame.Position
	local hit = World:Raycast(origin, part.Position - origin, rayParams)
	return hit == nil
end

local function aimPart(pl)
	local c = pl.Character
	if not c then
		return nil
	end
	local head = c:FindFirstChild("Head")
	local torso = c:FindFirstChild("UpperTorso") or c:FindFirstChild("Torso")
	if S.aim.part == "Head" then
		return head or torso or c:FindFirstChild("HumanoidRootPart")
	elseif S.aim.part == "Torso" then
		return torso or c:FindFirstChild("HumanoidRootPart")
	end
	if head and visibleToCam(pl, head) then
		return head
	end
	return torso or head or c:FindFirstChild("HumanoidRootPart")
end

local function statOK(pl)
	if not pl or not pl.Parent or pl == LP then
		return false
	end
	local c = pl.Character
	if not c then
		return false
	end
	local hum = c:FindFirstChildOfClass("Humanoid")
	if not hum or hum.Health <= 0 then
		return false
	end
	if S.aim.team and LP.Team and pl.Team == LP.Team then
		return false
	end
	return true
end

local aimTarget = nil
local stickyUntil = 0
local aimToggle = false

local function aimHeld()
	if S.aim.mode == "Toggle" then
		return aimToggle
	end
	return UIS:IsKeyDown(S.aim.key)
end

local function targetScreen(pl)
	local cam = camera()
	if not cam then
		return nil
	end
	local part = aimPart(pl)
	if not part then
		return nil
	end
	local sp, onScreen = cam:WorldToViewportPoint(part.Position)
	if not onScreen then
		return nil
	end
	return Vector2.new(sp.X, sp.Y), part
end

local function validTarget(pl)
	if not statOK(pl) then
		return false
	end
	local cam = camera()
	if not cam then
		return false
	end
	local myChar = LP.Character
	local myHRP = myChar and myChar:FindFirstChild("HumanoidRootPart")
	local part = aimPart(pl)
	if not part then
		return false
	end
	if myHRP and (part.Position - myHRP.Position).Magnitude > S.aim.range then
		return false
	end
	local screenPos = targetScreen(pl)
	if not screenPos then
		return false
	end
	local vp = cam.ViewportSize
	local center = Vector2.new(vp.X * 0.5, vp.Y * 0.5)
	return (screenPos - center).Magnitude <= S.aim.fov * 1.5
end

local function pickTarget()
	local cam = camera()
	if not cam then
		return nil
	end
	local vp = cam.ViewportSize
	local center = Vector2.new(vp.X * 0.5, vp.Y * 0.5)
	local best, bestScore = nil, math.huge
	for _, pl in ipairs(Players:GetPlayers()) do
		if statOK(pl) then
			local screenPos, part = targetScreen(pl)
			if screenPos and part then
				local myHRP = LP.Character and LP.Character:FindFirstChild("HumanoidRootPart")
				local ok = true
				if myHRP and (part.Position - myHRP.Position).Magnitude > S.aim.range then
					ok = false
				end
				if ok then
					local score = (screenPos - center).Magnitude
					if score <= S.aim.fov and score < bestScore and visibleToCam(pl, part) then
						best, bestScore = pl, score
					end
				end
			end
		end
	end
	return best
end

local function updateAim(dt)
	if not S.aim.on or not aimHeld() then
		if os.clock() > stickyUntil then
			aimTarget = nil
		end
		return
	end
	local now = os.clock()
	if aimTarget and validTarget(aimTarget) then
		stickyUntil = now + S.aim.sticky
	else
		if now > stickyUntil then
			aimTarget = pickTarget()
			stickyUntil = now + S.aim.sticky
		end
	end
	if not aimTarget then
		return
	end
	local part = aimPart(aimTarget)
	local cam = camera()
	if not part or not cam then
		return
	end
	local goalPos = part.Position + part.AssemblyLinearVelocity * S.aim.pred
	local goal = CFrame.lookAt(cam.CFrame.Position, goalPos)
	local alpha = 1 - math.exp(-math.max(S.aim.smooth, 1) * math.max(dt, 0.004))
	cam.CFrame = cam.CFrame:Lerp(goal, math.clamp(alpha, 0, 1))
end

-- =========================================================
-- Systems: ESP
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
		math.floor(70 + 150 * frac),
		math.floor(80 + 20 * frac)
	)
end

local function buildEsp(pl)
	local c = pl.Character
	if not c then
		return
	end
	local head = c:FindFirstChild("Head")
	local hrp = c:FindFirstChild("HumanoidRootPart")
	local hum = c:FindFirstChildOfClass("Humanoid")
	if not head or not hrp or not hum then
		return
	end
	local col = COLORS[S.esp.color] or C.accent

	local hl = new("Highlight", {
		Name = "KersoHL",
		Adornee = c,
		FillColor = col,
		FillTransparency = 0.72,
		OutlineColor = col,
		OutlineTransparency = 0.15,
		DepthMode = Enum.HighlightDepthMode.AlwaysOnTop,
		Parent = c,
	})

	local tag = new("BillboardGui", {
		Name = "KersoTag",
		Adornee = head,
		Size = UDim2.fromOffset(180, 52),
		StudsOffset = Vector3.new(0, 1.7, 0),
		AlwaysOnTop = true,
		LightInfluence = 0,
		MaxDistance = 3000,
		ResetOnSpawn = false,
		Parent = PG,
	})
	local nameLbl = new("TextLabel", {
		Size = UDim2.new(1, 0, 0, 16),
		BackgroundTransparency = 1,
		Font = Enum.Font.Code,
		TextSize = 13,
		TextColor3 = col,
		TextStrokeTransparency = 0.4,
		Text = pl.Name,
		Parent = tag,
	})
	local hpBack = new("Frame", {
		Size = UDim2.new(1, -44, 0, 4),
		Position = UDim2.new(0, 22, 0, 19),
		BackgroundColor3 = Color3.fromRGB(0, 0, 0),
		BackgroundTransparency = 0.4,
		BorderSizePixel = 0,
		Parent = tag,
	})
	corner(hpBack, 2)
	local hpFill = new("Frame", {
		Size = UDim2.fromScale(1, 1),
		BackgroundColor3 = Color3.fromRGB(140, 230, 120),
		BorderSizePixel = 0,
		Parent = hpBack,
	})
	corner(hpFill, 2)
	local dstLbl = new("TextLabel", {
		Size = UDim2.new(1, 0, 0, 14),
		Position = UDim2.new(0, 0, 0, 26),
		BackgroundTransparency = 1,
		Font = Enum.Font.Code,
		TextSize = 12,
		TextColor3 = C.text,
		TextStrokeTransparency = 0.5,
		Text = "",
		Parent = tag,
	})

	local box = new("BillboardGui", {
		Name = "KersoBox",
		Adornee = hrp,
		Size = UDim2.new(2.4, 0, 5.2, 0),
		AlwaysOnTop = true,
		LightInfluence = 0,
		MaxDistance = 3000,
		ResetOnSpawn = false,
		Parent = PG,
	})
	local outline = new("Frame", {
		Size = UDim2.fromScale(1, 1),
		BackgroundTransparency = 1,
		BorderSizePixel = 0,
		Parent = box,
	})
	stroke(outline, col, 1.5, 0.15)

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

local function espClearAll()
	for pl in pairs(espState) do
		dropEsp(pl)
	end
end

local espAcc = 0
local function updateEsp(dt)
	if not S.esp.on then
		if next(espState) ~= nil then
			espClearAll()
		end
		return
	end
	espAcc = espAcc + dt
	if espAcc < 0.08 then
		return
	end
	espAcc = 0
	local cam = camera()
	if not cam then
		return
	end
	local camPos = cam.CFrame.Position
	local col = COLORS[S.esp.color] or C.accent

	for _, pl in ipairs(Players:GetPlayers()) do
		local c = pl.Character
		local hum = c and c:FindFirstChildOfClass("Humanoid")
		local hrp = c and c:FindFirstChild("HumanoidRootPart")
		local friendly = S.esp.team and LP.Team and pl.Team == LP.Team
		if pl == LP or not c or not hum or not hrp or hum.Health <= 0 or friendly then
			dropEsp(pl)
		else
			if not espState[pl] then
				buildEsp(pl)
			end
			local e = espState[pl]
			if e then
				local d = (hrp.Position - camPos).Magnitude
				local inRange = d <= S.esp.range
				e.tag.Enabled = inRange
				e.hl.Enabled = inRange
				e.box.Enabled = inRange and S.esp.box
				e.hl.Adornee = c
				e.hl.FillColor = col
				e.hl.OutlineColor = col
				e.hl.FillTransparency = S.esp.chams and 0.72 or 1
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
-- Systems: movement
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
	local c = LP.Character
	local hum = c and c:FindFirstChildOfClass("Humanoid")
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
	local c = LP.Character
	local hrp = c and c:FindFirstChild("HumanoidRootPart")
	if not hrp then
		return
	end
	local hum = c:FindFirstChildOfClass("Humanoid")
	if not flyBV then
		flyBV = new("BodyVelocity", {
			MaxForce = Vector3.new(1e5, 1e5, 1e5),
			P = 1250,
			Velocity = Vector3.zero,
			Parent = hrp,
		})
		flyBG = new("BodyGyro", {
			MaxTorque = Vector3.new(4000, 4000, 0),
			P = 3000,
			D = 200,
			CFrame = hrp.CFrame,
			Parent = hrp,
		})
	elseif flyBV.Parent ~= hrp then
		flyBV.Parent = hrp
		flyBG.Parent = hrp
	end
	if hum then
		hum.PlatformStand = true
	end

	local cam = camera()
	if not cam then
		return
	end
	local cf = cam.CFrame
	local look = cf.LookVector
	local right = cf.RightVector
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
	flyBG.CFrame = CFrame.lookAt(hrp.Position, hrp.Position + look)
end

local function speedStep()
	if not S.mov.speedOn then
		return
	end
	local c = LP.Character
	local hum = c and c:FindFirstChildOfClass("Humanoid")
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
	local c = LP.Character
	local hum = c and c:FindFirstChildOfClass("Humanoid")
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
	if processed then
		return
	end
	if input.UserInputType ~= Enum.UserInputType.Keyboard then
		return
	end
	if input.KeyCode == S.aim.key and S.aim.mode == "Toggle" then
		aimToggle = not aimToggle
	end
end)

-- =========================================================
-- Panel wiring
-- =========================================================

local unload

local pAim = makePanel(colLeft, "Aimbot")
local aimBody = featureBlock(pAim, "Aimbot", S.aim, "on", refreshFov)
W.dropdown(aimBody, "Aim Part", { "Head", "Torso", "Auto" }, S.aim, "part")
W.dropdown(aimBody, "Activation", { "Hold", "Toggle" }, S.aim, "mode")
W.keybind(aimBody, "Aim Key", S.aim, "key")
W.slider(aimBody, "FOV", 30, 500, 5, S.aim, "fov", refreshFov)
W.slider(aimBody, "Smoothness", 2, 40, 1, S.aim, "smooth")
W.slider(aimBody, "Prediction", 0, 0.4, 0.01, S.aim, "pred")
W.slider(aimBody, "Sticky Time", 0, 2, 0.05, S.aim, "sticky")
W.slider(aimBody, "Range", 50, 1200, 25, S.aim, "range")
W.toggle(aimBody, "Visible Check", S.aim, "vis")
W.toggle(aimBody, "Team Check", S.aim, "team")
W.toggle(aimBody, "Show FOV", S.aim, "showFov", refreshFov)

local pEsp = makePanel(colLeft, "Visuals")
local espBody = featureBlock(pEsp, "Player ESP", S.esp, "on")
W.toggle(espBody, "Names", S.esp, "name")
W.toggle(espBody, "Health Bar", S.esp, "hp")
W.toggle(espBody, "Distance", S.esp, "dst")
W.toggle(espBody, "Chams", S.esp, "chams")
W.toggle(espBody, "Box", S.esp, "box")
W.dropdown(espBody, "Color", { "Teal", "Pink", "Red", "Lime", "White", "Purple" }, S.esp, "color")
W.slider(espBody, "Max Distance", 50, 2000, 25, S.esp, "range")
W.toggle(espBody, "Team Check", S.esp, "team")

local pMove = makePanel(colRight, "Movement")
local speedBody = featureBlock(pMove, "Speed", S.mov, "speedOn")
W.slider(speedBody, "Walk Speed", 16, 200, 1, S.mov, "speed")

local flyBody = featureBlock(pMove, "Fly", S.mov, "flyOn")
W.slider(flyBody, "Fly Speed", 10, 300, 5, S.mov, "flySpeed")
new("TextLabel", {
	Size = UDim2.new(1, 0, 0, 26),
	BackgroundTransparency = 1,
	Font = Enum.Font.Code,
	TextSize = 11,
	TextColor3 = C.dim,
	TextWrapped = true,
	Text = "WASD move, Space up, LeftControl down",
	Parent = flyBody,
})

local jumpBody = featureBlock(pMove, "Infinite Jump", S.mov, "infJump")
W.toggle(jumpBody, "Air Only", S.mov, "airOnly")
W.slider(jumpBody, "Jump Cooldown", 0, 0.6, 0.01, S.mov, "jumpCd")
new("TextLabel", {
	Size = UDim2.new(1, 0, 0, 26),
	BackgroundTransparency = 1,
	Font = Enum.Font.Code,
	TextSize = 11,
	TextColor3 = C.dim,
	TextWrapped = true,
	Text = "Jump again in mid air, no cooldown",
	Parent = jumpBody,
})

local pMisc = makePanel(colRight, "Misc")
W.button(pMisc, "Unload UI", function()
	unload()
end)

-- =========================================================
-- Unload
-- =========================================================

unload = function()
	pcall(function()
		stopFly()
		local c = LP.Character
		local hum = c and c:FindFirstChildOfClass("Humanoid")
		if hum then
			hum.WalkSpeed = 16
		end
		pcall(function()
			RunService:UnbindFromRenderStep("KersoAim")
		end)
		for _, cn in ipairs(conns) do
			pcall(function()
				cn:Disconnect()
			end)
		end
		conns = {}
		for pl in pairs(espState) do
			dropEsp(pl)
		end
		if gui then
			gui:Destroy()
		end
	end)
	_G.Kerso = nil
end


_G.Kerso = { unload = unload }

-- =========================================================
-- Start
-- =========================================================

RunService:BindToRenderStep("KersoAim", Enum.RenderPriority.Camera.Value + 1, function(dt)
	updateAim(dt)
end)

bind(RunService.Stepped, function()
	flyStep()
	speedStep()
end)

bind(RunService.Heartbeat, function(dt)
	updateEsp(dt)
end)

bind(Players.PlayerRemoving, function(pl)
	dropEsp(pl)
end)

refreshFov()

-- load animation
local curtain = new("Frame", {
	Size = UDim2.fromScale(1, 1),
	BackgroundColor3 = C.bg,
	BackgroundTransparency = 0,
	BorderSizePixel = 0,
	ZIndex = 20,
	Parent = win,
})
corner(curtain, 10)
winScale.Scale = 0.9

task.spawn(function()
	tw(winScale, 0.38, { Scale = 1 }, Enum.EasingStyle.Back, Enum.EasingDirection.Out)
	tw(loadBar, 0.6, { Size = UDim2.new(1, 0, 0, 2) }, Enum.EasingStyle.Quad, Enum.EasingDirection.Out)
	task.wait(0.5)
	tw(curtain, 0.24, { BackgroundTransparency = 1 })
	tw(loadBar, 0.24, { BackgroundTransparency = 1 })
	task.wait(0.32)
	curtain:Destroy()
	loadBar:Destroy()
end)
