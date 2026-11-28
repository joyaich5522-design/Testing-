-- EmoteWheel_Local_v2.lua
-- ONE LocalScript, no server script, no RemoteEvents.
-- Run it from StarterPlayerScripts or any executor.
-- FE-safe: emotes are played on YOUR OWN Animator (it replicates to everyone).
-- Sync detection reads other players' playing animation tracks, so it needs nothing from the server.
-- R15 rigs only (the dance/emote animation IDs below are R15).
-- Open: G or the "Emotes" pill.  Replay intro: "Reanimate" pill.

local Players = game:GetService("Players")
local TweenService = game:GetService("TweenService")
local UIS = game:GetService("UserInputService")
local RunService = game:GetService("RunService")
local Lighting = game:GetService("Lighting")
local StarterGui = game:GetService("StarterGui")

local player = Players.LocalPlayer
local playerGui = player:WaitForChild("PlayerGui")
local camera = workspace.CurrentCamera

local guiParent = playerGui
pcall(function() if gethui then guiParent = gethui() end end)
local old = guiParent:FindFirstChild("EmoteWheel")
if old then old:Destroy() end

pcall(function() StarterGui:SetCoreGuiEnabled(Enum.CoreGuiType.EmotesMenu, false) end)

-- ===== CONFIG =====
-- anim = Roblox's default R15 emote animation IDs. Add any animation ID you like.
-- dance = true  ->  other players see a Sync badge when they do it near you.
local EMOTES = {
	{ name = "Wave",    anim = 507770239, icon = "👋", color = Color3.fromRGB(80, 200, 255) },
	{ name = "Point",   anim = 507770453, icon = "👉", color = Color3.fromRGB(255, 190, 70) },
	{ name = "Cheer",   anim = 507770677, icon = "🙌", color = Color3.fromRGB(255, 105, 150) },
	{ name = "Laugh",   anim = 507770818, icon = "😂", color = Color3.fromRGB(140, 255, 130) },
	{ name = "Dance",   anim = 507771019, icon = "🕺", color = Color3.fromRGB(170, 120, 255), dance = true },
	{ name = "Dance 2", anim = 507776043, icon = "💃", color = Color3.fromRGB(255, 120, 220), dance = true },
	{ name = "Dance 3", anim = 507777268, icon = "🪩", color = Color3.fromRGB(80, 255, 200), dance = true },
	{ name = "Stop",    icon = "✋", color = Color3.fromRGB(190, 200, 225), stop = true },
}
local SYNC_RANGE = 45
local DEFAULT_ACCENT = Color3.fromRGB(110, 170, 255)
local GLASS = Color3.fromRGB(24, 28, 44)
local WHITE = Color3.new(1, 1, 1)
local C = Vector2.new(0.5, 0.5)
local N = #EMOTES

local DANCE_BY_ANIM = {}
for _, e in EMOTES do
	if e.dance then DANCE_BY_ANIM[tostring(e.anim)] = e end
end

-- ===== HELPERS =====
local function new(class, props, parent)
	local o = Instance.new(class)
	for k, v in props do o[k] = v end
	o.Parent = parent
	return o
end

local function tw(obj, t, props, style, dir)
	local tween = TweenService:Create(obj, TweenInfo.new(t, style or Enum.EasingStyle.Quint, dir or Enum.EasingDirection.Out), props)
	tween:Play()
	return tween
end

local function ring(a)
	return ColorSequence.new({
		ColorSequenceKeypoint.new(0, a),
		ColorSequenceKeypoint.new(0.5, a:Lerp(WHITE, 0.75)),
		ColorSequenceKeypoint.new(1, a),
	})
end

local function corner(parent, r) return new("UICorner", { CornerRadius = r or UDim.new(1, 0) }, parent) end

-- ===== SCENE FX =====
local blur = Lighting:FindFirstChild("EmoteWheelBlur") or Instance.new("BlurEffect")
blur.Name, blur.Size, blur.Parent = "EmoteWheelBlur", 0, Lighting

-- ===== UI BUILD =====
local gui = new("ScreenGui", { Name = "EmoteWheel", ResetOnSpawn = false, IgnoreGuiInset = true, DisplayOrder = 50, ZIndexBehavior = Enum.ZIndexBehavior.Sibling }, guiParent)

local dim = new("TextButton", { Size = UDim2.fromScale(1, 1), BackgroundColor3 = Color3.new(0, 0, 0), BackgroundTransparency = 1, Text = "", AutoButtonColor = false, Visible = false, ZIndex = 1 }, gui)

-- CanvasGroup so the whole wheel fades as one; oversized so pop-out slots never clip
local root = new("CanvasGroup", { Name = "Wheel", AnchorPoint = C, Position = UDim2.fromScale(0.5, 0.5), BackgroundTransparency = 1, GroupTransparency = 1, Visible = false, ZIndex = 2 }, gui)
local rootScale = new("UIScale", { Scale = 0.3 }, root)

local disc = new("Frame", { AnchorPoint = C, Position = UDim2.fromScale(0.5, 0.5), BackgroundColor3 = WHITE, BackgroundTransparency = 0.3, BorderSizePixel = 0 }, root)
corner(disc)
new("UIGradient", { Color = ColorSequence.new(Color3.fromRGB(58, 66, 98), Color3.fromRGB(12, 14, 24)), Rotation = 60 }, disc)
new("UIStroke", { Thickness = 1.5, Color = WHITE, Transparency = 0.78, ApplyStrokeMode = Enum.ApplyStrokeMode.Border }, disc)

local hub = new("Frame", { Name = "Hub", AnchorPoint = C, Position = UDim2.fromScale(0.5, 0.5), BackgroundColor3 = Color3.fromRGB(12, 14, 24), BackgroundTransparency = 0.15, BorderSizePixel = 0 }, root)
corner(hub)
local hubScale = new("UIScale", {}, hub)
local ringStroke = new("UIStroke", { Thickness = 3.5, Color = WHITE, ApplyStrokeMode = Enum.ApplyStrokeMode.Border }, hub)
local ringGrad = new("UIGradient", { Color = ring(DEFAULT_ACCENT) }, ringStroke)

local hubIcon = new("TextLabel", { AnchorPoint = C, Position = UDim2.fromScale(0.5, 0.3), Size = UDim2.fromScale(0.36, 0.3), BackgroundTransparency = 1, Text = "✨", TextScaled = true, Font = Enum.Font.GothamBold, TextColor3 = WHITE }, hub)
local hubIconScale = new("UIScale", {}, hubIcon)
local hubTitle = new("TextLabel", { AnchorPoint = C, Position = UDim2.fromScale(0.5, 0.57), Size = UDim2.fromScale(0.8, 0.16), BackgroundTransparency = 1, Text = "Emotes", TextScaled = true, Font = Enum.Font.GothamBold, TextColor3 = WHITE }, hub)
new("UITextSizeConstraint", { MaxTextSize = 26 }, hubTitle)

local barBox = new("Frame", { AnchorPoint = Vector2.new(0.5, 1), Position = UDim2.fromScale(0.5, 0.9), Size = UDim2.fromScale(0.34, 0.12), BackgroundTransparency = 1 }, hub)
local bars = {}
for i = 1, 5 do
	local b = new("Frame", { AnchorPoint = Vector2.new(0, 1), Position = UDim2.fromScale((i - 1) * 0.215, 1), Size = UDim2.fromScale(0.14, 0.3), BackgroundColor3 = DEFAULT_ACCENT, BorderSizePixel = 0 }, barBox)
	corner(b)
	bars[i] = b
end

local slots = {}
for i, def in EMOTES do
	local btn = new("TextButton", { Name = def.name, AnchorPoint = C, Text = "", AutoButtonColor = false, BackgroundColor3 = GLASS, BackgroundTransparency = 0.35, BorderSizePixel = 0 }, root)
	corner(btn)
	new("UIGradient", { Color = ColorSequence.new(WHITE, Color3.fromRGB(150, 158, 190)), Rotation = 90 }, btn)
	local stroke = new("UIStroke", { Thickness = 1.5, Color = WHITE, Transparency = 0.5, ApplyStrokeMode = Enum.ApplyStrokeMode.Border }, btn)
	local grad = new("UIGradient", { Color = ring(def.color) }, stroke)
	local scale = new("UIScale", {}, btn)
	local icon = new("TextLabel", { AnchorPoint = C, Position = UDim2.fromScale(0.5, 0.5), Size = UDim2.fromScale(0.5, 0.5), BackgroundTransparency = 1, Text = def.icon, TextScaled = true, Font = Enum.Font.GothamBold, TextColor3 = WHITE }, btn)
	slots[i] = { btn = btn, stroke = stroke, grad = grad, scale = scale, icon = icon, def = def, fill = def.color:Lerp(Color3.new(0, 0, 0), 0.5) }
end

-- bottom dock: Emotes + Reanimate
local dock = new("Frame", { AnchorPoint = Vector2.new(0.5, 1), Position = UDim2.new(0.5, 0, 1, -18), Size = UDim2.fromOffset(310, 46), BackgroundTransparency = 1, ZIndex = 5 }, gui)
new("UIListLayout", { FillDirection = Enum.FillDirection.Horizontal, HorizontalAlignment = Enum.HorizontalAlignment.Center, Padding = UDim.new(0, 10) }, dock)

local function pill(text, cb)
	local b = new("TextButton", { Size = UDim2.fromOffset(150, 46), BackgroundColor3 = GLASS, BackgroundTransparency = 0.2, Text = text, Font = Enum.Font.GothamMedium, TextSize = 17, TextColor3 = WHITE, AutoButtonColor = false }, dock)
	corner(b)
	new("UIStroke", { Thickness = 1.2, Color = WHITE, Transparency = 0.7, ApplyStrokeMode = Enum.ApplyStrokeMode.Border }, b)
	local s = new("UIScale", {}, b)
	b.MouseEnter:Connect(function() tw(s, 0.15, { Scale = 1.06 }) end)
	b.MouseLeave:Connect(function() tw(s, 0.15, { Scale = 1 }) end)
	b.Activated:Connect(cb)
	return b
end

-- ===== STATE =====
local diameter = 500
local isOpen, busy, demoRunning = false, false, false
local selected = nil
local usingMouse = UIS.MouseEnabled
local sweepToken = 0
local accent, targetAccent = DEFAULT_ACCENT, DEFAULT_ACCENT
local currentTrack, currentDef = nil, nil
local t = 0

local function layout()
	camera = workspace.CurrentCamera or camera
	local vp = camera.ViewportSize
	local d = math.clamp(math.min(vp.X, vp.Y) * 0.72, 300, 560)
	diameter = d
	root.Size = UDim2.fromOffset(d * 1.4, d * 1.4)
	disc.Size = UDim2.fromOffset(d, d)
	hub.Size = UDim2.fromOffset(d * 0.38, d * 0.38)
	local R, px = d * 0.355, d * 0.22
	for i, s in slots do
		local a = math.rad((i - 1) * 360 / N - 90)
		local dx, dy = math.cos(a), math.sin(a)
		s.basePos = UDim2.new(0.5, dx * R, 0.5, dy * R)
		s.outPos = UDim2.new(0.5, dx * (R + d * 0.04), 0.5, dy * (R + d * 0.04))
		s.px = px
		s.btn.Size = UDim2.fromOffset(px, px)
	end
end

local function styleSlot(s, state, dur)
	dur = dur or 0.22
	local sel, dimmed = state == "sel", state == "dim"
	tw(s.scale, dur, { Scale = sel and 1.22 or (dimmed and 0.9 or 1) }, Enum.EasingStyle.Back)
	tw(s.btn, dur, {
		Position = sel and s.outPos or s.basePos,
		BackgroundTransparency = sel and 0.15 or (dimmed and 0.55 or 0.35),
		BackgroundColor3 = sel and s.fill or GLASS,
	})
	tw(s.stroke, dur, { Thickness = sel and 3.5 or 1.5, Transparency = sel and 0 or (dimmed and 0.75 or 0.5) })
	tw(s.icon, dur, { TextTransparency = dimmed and 0.55 or 0 })
	s.sel = sel
end

local function setSelected(idx)
	selected = idx
	for i, s in slots do
		styleSlot(s, idx == nil and "neutral" or (i == idx and "sel" or "dim"))
	end
	local def = idx and slots[idx].def
	hubTitle.Text = def and def.name or "Emotes"
	hubIcon.Text = def and def.icon or "✨"
	targetAccent = def and def.color or DEFAULT_ACCENT
	hubIconScale.Scale = 0.6
	tw(hubIconScale, 0.35, { Scale = 1 }, Enum.EasingStyle.Back)
end

local function indexFromVector(dx, dy)
	local ang = math.deg(math.atan2(dy, dx)) + 90 -- 0 = up, clockwise
	ang = (ang + 180 / N) % 360
	return math.floor(ang / (360 / N)) + 1
end

-- ===== EMOTE PLAYBACK (local Animator, replicates to everyone) =====
local function getAnimator(plr)
	local c = (plr or player).Character
	local hum = c and c:FindFirstChildOfClass("Humanoid")
	return hum and hum:FindFirstChildOfClass("Animator"), hum
end

local function stopEmote()
	if currentTrack then
		pcall(function() currentTrack:Stop(0.2) end)
	end
	currentTrack, currentDef = nil, nil
end

local function playEmote(def, timePos)
	local animator = getAnimator()
	if not animator or not def.anim then return false end
	stopEmote()
	local anim = Instance.new("Animation")
	anim.AnimationId = "rbxassetid://" .. def.anim
	local ok, track = pcall(function() return animator:LoadAnimation(anim) end)
	if not ok or not track then return false end
	track.Priority = Enum.AnimationPriority.Action
	if def.dance then track.Looped = true end
	track:Play(0.2)
	if timePos then track.TimePosition = timePos end
	currentTrack, currentDef = track, def
	return true
end

local function performEmote(def)
	if def.stop then stopEmote() else playEmote(def) end
end

-- ===== OPEN / CLOSE / CONFIRM =====
local function ripple(s)
	local def = s.def
	for k = 0, 1 do
		task.delay(k * 0.09, function()
			local r = new("Frame", { AnchorPoint = C, Position = s.outPos, Size = UDim2.fromOffset(s.px, s.px), BackgroundColor3 = def.color, BackgroundTransparency = 0.45, BorderSizePixel = 0 }, root)
			corner(r)
			local st = new("UIStroke", { Thickness = 3, Color = def.color, ApplyStrokeMode = Enum.ApplyStrokeMode.Border }, r)
			tw(r, 0.38, { Size = UDim2.fromOffset(s.px * 2.1, s.px * 2.1), BackgroundTransparency = 1 })
			tw(st, 0.38, { Transparency = 1, Thickness = 0.5 })
			task.delay(0.4, function() r:Destroy() end)
		end)
	end
	tw(s.scale, 0.1, { Scale = 1.4 }, Enum.EasingStyle.Quad)
	task.delay(0.1, function() tw(s.scale, 0.2, { Scale = 1.22 }, Enum.EasingStyle.Back) end)
end

local function close()
	if not isOpen then return end
	isOpen = false
	sweepToken += 1
	demoRunning = false
	tw(rootScale, 0.16, { Scale = 0.6 }, Enum.EasingStyle.Quad, Enum.EasingDirection.In)
	tw(root, 0.16, { GroupTransparency = 1 }, Enum.EasingStyle.Quad, Enum.EasingDirection.In)
	tw(dim, 0.2, { BackgroundTransparency = 1 })
	tw(blur, 0.2, { Size = 0 })
	task.delay(0.22, function()
		if not isOpen then root.Visible, dim.Visible = false, false end
	end)
end

local function sweep()
	sweepToken += 1
	local my = sweepToken
	demoRunning = true
	for i = 1, N do
		if sweepToken ~= my or not isOpen then return end
		setSelected(i)
		task.wait(0.11)
	end
	if sweepToken == my and isOpen then
		setSelected(nil)
		demoRunning = false
	end
end

local function open(demo)
	if isOpen then return end
	isOpen, busy = true, false
	layout()
	dim.Visible, root.Visible = true, true
	rootScale.Scale, root.GroupTransparency = 0.25, 1
	selected = nil
	hubTitle.Text, hubIcon.Text, targetAccent = "Emotes", "✨", DEFAULT_ACCENT
	tw(dim, 0.25, { BackgroundTransparency = 0.55 })
	tw(blur, 0.3, { Size = 18 })
	tw(root, 0.18, { GroupTransparency = 0 })
	tw(rootScale, 0.8, { Scale = 1 }, Enum.EasingStyle.Elastic)
	for i, s in slots do
		styleSlot(s, "neutral", 0)
		s.scale.Scale = 0
		task.delay(0.035 * i, function()
			if isOpen then tw(s.scale, 0.5, { Scale = 1 }, Enum.EasingStyle.Back) end
		end)
	end
	if demo then task.delay(0.85, sweep) end
end

local function confirm(i)
	if not isOpen or busy then return end
	busy = true
	sweepToken += 1
	demoRunning = false
	setSelected(i)
	ripple(slots[i])
	task.delay(0.26, function()
		close()
		busy = false
		performEmote(slots[i].def)
	end)
end

local function toggle()
	if isOpen then
		if not busy then close() end
	else
		open(false)
	end
end

local function reanimate()
	if busy then return end
	sweepToken += 1
	isOpen, demoRunning = false, false
	root.Visible, dim.Visible = false, false
	dim.BackgroundTransparency, blur.Size = 1, 0
	open(true)
end

pill("Emotes  (G)", toggle)
pill("🔄 Reanimate", reanimate)

-- ===== INPUT =====
for i, s in slots do
	s.btn.Activated:Connect(function() confirm(i) end)
	s.btn.InputBegan:Connect(function(inp)
		if inp.UserInputType == Enum.UserInputType.Touch and isOpen and not busy then
			usingMouse = false
			if selected ~= i then setSelected(i) end
		end
	end)
end
dim.Activated:Connect(function() if not busy then close() end end)

UIS.InputBegan:Connect(function(inp, gp)
	if inp.UserInputType == Enum.UserInputType.MouseButton1 then
		-- radial flick: click anywhere while a slice is highlighted (ignores gp on purpose)
		if isOpen and not busy and usingMouse and not demoRunning and selected then confirm(selected) end
	elseif inp.KeyCode == Enum.KeyCode.G and not gp then
		toggle()
	end
end)
UIS.InputChanged:Connect(function(inp)
	if inp.UserInputType == Enum.UserInputType.MouseMovement then usingMouse = true end
end)

-- ===== SYNC BADGES (reads other players' real playing animations) =====
local badges = {}

local function findDance(plr)
	local animator = getAnimator(plr)
	if not animator then return end
	for _, tr in animator:GetPlayingAnimationTracks() do
		local a = tr.Animation
		local id = a and tostring(a.AnimationId):match("%d+")
		local def = id and DANCE_BY_ANIM[id]
		if def then return def, tr end
	end
end

local function removeBadge(p)
	local b = badges[p]
	if not b then return end
	badges[p] = nil
	tw(b.scale, 0.2, { Scale = 0 }, Enum.EasingStyle.Back, Enum.EasingDirection.In)
	task.delay(0.25, function() b.gui:Destroy() end)
end

local function syncTo(p)
	local def, tr = findDance(p)
	if def then playEmote(def, tr.TimePosition) end -- same dance, same moment in the loop
end

local function makeBadge(p, head, def)
	local bb = new("BillboardGui", { Name = "SyncBadge", Adornee = head, Size = UDim2.fromOffset(200, 48), StudsOffset = Vector3.new(0, 3.4, 0), AlwaysOnTop = true, MaxDistance = 60, LightInfluence = 0, ResetOnSpawn = false }, playerGui)
	local btn = new("TextButton", { AnchorPoint = C, Position = UDim2.fromScale(0.5, 0.5), Size = UDim2.fromScale(1, 1), BackgroundColor3 = GLASS, BackgroundTransparency = 0.25, Text = "🤝  Sync with " .. p.DisplayName, Font = Enum.Font.GothamMedium, TextColor3 = WHITE, TextScaled = true, AutoButtonColor = false }, bb)
	corner(btn)
	new("UITextSizeConstraint", { MaxTextSize = 16, MinTextSize = 9 }, btn)
	new("UIPadding", { PaddingLeft = UDim.new(0, 16), PaddingRight = UDim.new(0, 16) }, btn)
	local stroke = new("UIStroke", { Thickness = 2.5, Color = WHITE, ApplyStrokeMode = Enum.ApplyStrokeMode.Border }, btn)
	local grad = new("UIGradient", { Color = ring(def.color) }, stroke)
	local scale = new("UIScale", { Scale = 0 }, btn)
	tw(scale, 0.45, { Scale = 1 }, Enum.EasingStyle.Back)
	btn.Activated:Connect(function() syncTo(p) end)
	badges[p] = { gui = bb, scale = scale, grad = grad, def = def, phase = math.random() * 6 }
end

task.spawn(function()
	while gui.Parent do
		task.wait(0.2)
		local myChar = player.Character
		local myRoot = myChar and myChar:FindFirstChild("HumanoidRootPart")
		for _, p in Players:GetPlayers() do
			if p ~= player then
				local def = findDance(p)
				local head = p.Character and p.Character:FindFirstChild("Head")
				local near = myRoot and head and (head.Position - myRoot.Position).Magnitude <= SYNC_RANGE
				local already = def and currentDef == def and currentTrack and currentTrack.IsPlaying
				if def and near and not already then
					local b = badges[p]
					if not b or b.def ~= def or b.gui.Adornee ~= head then
						removeBadge(p)
						makeBadge(p, head, def)
					end
				else
					removeBadge(p)
				end
			end
		end
	end
end)
Players.PlayerRemoving:Connect(removeBadge)

-- walking or jumping cancels your emote (like the default one)
RunService.Heartbeat:Connect(function()
	if currentTrack then
		local _, hum = getAnimator()
		if not hum or hum.MoveDirection.Magnitude > 0.1 or hum:GetState() == Enum.HumanoidStateType.Jumping then
			stopEmote()
		end
	end
end)

-- ===== PER-FRAME: hover physics, ring spin, equalizer, badge float =====
RunService.RenderStepped:Connect(function(dt)
	t += dt

	for _, b in badges do
		b.gui.StudsOffset = Vector3.new(0, 3.4 + 0.12 * math.sin(t * 2.2 + b.phase), 0)
		b.grad.Rotation = (t * 120) % 360
	end

	if not isOpen then return end

	if usingMouse and not busy and not demoRunning then
		local v = UIS:GetMouseLocation() - camera.ViewportSize / 2
		local dist = v.Magnitude
		local idx
		if dist > diameter * 0.15 and dist < diameter * 0.62 then idx = indexFromVector(v.X, v.Y) end
		if idx ~= selected then setSelected(idx) end
	end

	accent = accent:Lerp(targetAccent, 1 - math.exp(-10 * dt))
	ringGrad.Color = ring(accent)
	ringGrad.Rotation = (t * 70) % 360
	hubScale.Scale = 1 + 0.015 * math.sin(t * 3)

	local energy = selected and 1 or 0.25
	for i, b in bars do
		local h = 0.2 + 0.8 * energy * (0.5 + 0.5 * math.sin(t * (6 + i * 1.7) + i * 1.3))
		b.Size = UDim2.fromScale(0.14, h)
		b.BackgroundColor3 = accent
	end

	if selected then slots[selected].grad.Rotation = (t * 140) % 360 end
end)

layout()
