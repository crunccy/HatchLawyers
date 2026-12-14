--!strict
-- StarterPlayerScripts.Intro (2026-12-14, the pre-publish review: "a short, story-like intro cutscene ... before the
-- player can start playing"). A brand-new player (Neighbor Dave's first case not done yet) watches ~16 s once they
-- land at their firm, then plays:
--   1  a high flyover of the hub island           "A sunny island town where EVERYONE needs a lawyer..."
--   2  a golden egg on the plaza cracks + hatches  "...and the best lawyers HATCH from EGGS!"  (the real Legendary hatch
--      kit, Shared.HatchFx: cracks, god rays + implosion, shockwave rings, a light pillar, the shell shattering)
--   3  a push in on the player's own shack         "This little shack? That's YOUR law firm!"
--   4  the title card                              "HATCH A LAWYER & GET RICH!"
-- SKIP (bottom right) jumps straight to the hand-back. Everything borrowed is given back, whatever happens: the camera
-- (put behind the character, Custom), the controls, every ScreenGui that was on (and any a script turned on meanwhile),
-- the core player list, the chat window and proximity prompts. Lighting is never touched (Ambience owns it).
-- The server (CaseService) sets the player attribute IntroPlaying while it holds Dave for the intro; we fire
-- Remotes.IntroDone when it ends (the server also gives up after Config.Intro.MaxWait).
-- Every later spawn at the firm (returning players too) gets the camera turned to sit behind the character: the
-- camera kept its yaw from the hub spawn, so on half the plots it looked at the firm's front wall from outside.

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local StarterGui = game:GetService("StarterGui")
local TweenService = game:GetService("TweenService")
local ProximityPromptService = game:GetService("ProximityPromptService")

local player = Players.LocalPlayer
local Shared = ReplicatedStorage:WaitForChild("Shared")
local Config = require(Shared:WaitForChild("Config") :: ModuleScript) :: any
local Skin = require(Shared:WaitForChild("Skin") :: ModuleScript) :: any
local Sfx = require(Shared:WaitForChild("Sfx") :: ModuleScript) :: any
local EggLook = require(Shared:WaitForChild("EggLook") :: ModuleScript) :: any
local Effects = require(Shared:WaitForChild("Effects") :: ModuleScript) :: any
local SkinLook = require(Shared:WaitForChild("SkinLook") :: ModuleScript) :: any
local HatchFx = require(Shared:WaitForChild("HatchFx") :: ModuleScript) :: any

local IntroCfg = Config.Intro or { Enabled = false }
local CAM_BACK, CAM_UP = 12, 4.5 -- the gameplay camera the intro (and every firm spawn) hands back to

------------------------------------------------------------------ helpers
local function tween(o: Instance, t: number, props: { [string]: any }, style: Enum.EasingStyle?, dir: Enum.EasingDirection?): Tween
	local tw = TweenService:Create(o, TweenInfo.new(t, style or Enum.EasingStyle.Quad, dir or Enum.EasingDirection.Out), props)
	tw:Play()
	return tw
end

local function smooth(a: number): number -- ease in-out
	a = math.clamp(a, 0, 1)
	return a * a * (3 - 2 * a)
end

local function myFirm(): Model?
	local plotName = player:GetAttribute("Plot")
	local plots = workspace:FindFirstChild("Plots")
	local plot = typeof(plotName) == "string" and plots and plots:FindFirstChild(plotName)
	local firm = plot and plot:FindFirstChild("Firm")
	return if firm and firm:IsA("Model") then firm else nil
end

local function rootOf(): BasePart?
	local character = player.Character
	local root = character and character:FindFirstChild("HumanoidRootPart")
	return if root and root:IsA("BasePart") then root else nil
end

-- the camera behind the character, looking the way it faces (into the open, out of the firm's door)
local function gameplayCFrame(root: BasePart): CFrame
	local look = Vector3.new(root.CFrame.LookVector.X, 0, root.CFrame.LookVector.Z)
	look = if look.Magnitude > 1e-3 then look.Unit else Vector3.new(0, 0, -1)
	local focus = root.Position + Vector3.new(0, 1.5, 0)
	return CFrame.lookAt(focus - look * CAM_BACK + Vector3.new(0, CAM_UP, 0), focus)
end

local function settleCamera()
	local root = rootOf()
	local humanoid = player.Character and player.Character:FindFirstChildOfClass("Humanoid")
	local cam = workspace.CurrentCamera
	if not root or not cam then
		return
	end
	cam.CameraType = Enum.CameraType.Custom
	if humanoid then
		cam.CameraSubject = humanoid
	end
	cam.CFrame = gameplayCFrame(root)
end

-- the floor under a point (characters, eggs and effects ignored)
local function floorAt(p: Vector3): Vector3
	local params = RaycastParams.new()
	params.FilterType = Enum.RaycastFilterType.Exclude
	local ignore = {}
	for _, pl in Players:GetPlayers() do
		if pl.Character then
			table.insert(ignore, pl.Character)
		end
	end
	params.FilterDescendantsInstances = ignore
	local hit = workspace:Raycast(p + Vector3.new(0, 60, 0), Vector3.new(0, -140, 0), params)
	return if hit then hit.Position else p
end

-- stand a model with its feet on `floor`, its front (-Z) toward `face`
local function standAt(model: Model, floor: Vector3, face: Vector3)
	local flat = Vector3.new(face.X, floor.Y, face.Z)
	model:PivotTo(CFrame.lookAt(floor, if (flat - floor).Magnitude > 0.1 then flat else floor + Vector3.new(0, 0, -1)))
	local box, size = model:GetBoundingBox()
	model:PivotTo(model:GetPivot() + Vector3.new(0, floor.Y - (box.Position.Y - size.Y / 2), 0))
end

-- the showiest Legendary lawyer (the catalog's last), dressed on an invisible stand-in like the Shop's pictures
local function legendaryLawyer(): Model?
	local rarity = 0
	for i, tier in Config.Eggs.Skins do
		if tier.Id == "Legendary" then
			rarity = i
		end
	end
	local id: string? = nil
	for _, skin in Config.SkinCatalog do
		if skin.Rarity == rarity then
			id = skin.Id
		end
	end
	if not id then
		return nil
	end
	local base = Instance.new("Model")
	base.Name = "IntroLawyer"
	local body = Instance.new("Part")
	body.Name = "StandIn"
	body.Anchored = true
	body.Transparency = 1
	body.Size = Vector3.new(2, 5, 1)
	body.CFrame = CFrame.new(0, 2.5, 0)
	body.Parent = base
	base.PrimaryPart = body
	pcall(SkinLook.dress, base, id)
	if not base:FindFirstChild("SkinModel") then
		base:Destroy()
		return nil
	end
	for _, d in base:GetDescendants() do
		if d:IsA("BaseScript") or d:IsA("ProximityPrompt") or d:IsA("Humanoid") or d:IsA("Sound") then
			d:Destroy()
		elseif d:IsA("BasePart") then
			d.Anchored = true
			d.CanCollide = false
			d.CanQuery = false
			d.CanTouch = false
		end
	end
	base.PrimaryPart = nil
	body:Destroy()
	return base
end

------------------------------------------------------------------ the overlay
local make = Skin.make
local gui = Skin.overlay("IntroCutscene", 200)
gui.Enabled = false
-- everything sits under one NoSkin frame: StarterPlayerScripts.UISkin (the old auto-skin) repainted the SKIP button white
local uiRoot = make("Frame", { Name = "Root", Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1 })
uiRoot:SetAttribute("NoSkin", true)
uiRoot.Parent = gui

local flash = make("Frame", {
	Name = "Fade", Size = UDim2.fromScale(1, 1), BackgroundColor3 = Color3.new(0, 0, 0), BackgroundTransparency = 1,
	BorderSizePixel = 0, ZIndex = 50, Parent = uiRoot,
})
local barTop = make("Frame", {
	Name = "BarTop", Size = UDim2.new(1, 0, 0, 0), BackgroundColor3 = Color3.new(0, 0, 0), BorderSizePixel = 0,
	ZIndex = 10, Parent = uiRoot,
})
local barBottom = make("Frame", {
	Name = "BarBottom", AnchorPoint = Vector2.new(0, 1), Position = UDim2.fromScale(0, 1), Size = UDim2.new(1, 0, 0, 0),
	BackgroundColor3 = Color3.new(0, 0, 0), BorderSizePixel = 0, ZIndex = 10, Parent = uiRoot,
})
local caption = Skin.text({
	Name = "Caption", AnchorPoint = Vector2.new(0.5, 1), Position = UDim2.fromScale(0.5, 0.86),
	Size = UDim2.fromScale(0.86, 0.11), Text = "", RichText = true, TextTransparency = 1, ZIndex = 20, Parent = uiRoot,
}, 46, 4)
local captionScale = make("UIScale", { Parent = caption })
local captionStroke = caption:FindFirstChildOfClass("UIStroke")

local title = make("Frame", {
	Name = "Title", AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.42), Size = UDim2.fromScale(0.8, 0.34),
	BackgroundTransparency = 1, Visible = false, ZIndex = 20, Parent = uiRoot,
})
local titleScale = make("UIScale", { Parent = title })
local titleTop = Skin.text({
	Name = "Top", Size = UDim2.fromScale(1, 0.62), Text = "HATCH A LAWYER", ZIndex = 21, Parent = title,
}, 96, 7)
local titleBottom = Skin.text({
	Name = "Bottom", Position = UDim2.fromScale(0, 0.55), Size = UDim2.fromScale(1, 0.45), Text = "& GET RICH!",
	TextColor3 = Color3.fromRGB(255, 200, 40), ZIndex = 21, Parent = title,
}, 76, 6)
make("UIGradient", {
	Rotation = 90, Parent = titleBottom,
	Color = ColorSequence.new(Color3.fromRGB(255, 236, 120), Color3.fromRGB(255, 170, 20)),
})
local tagline = Skin.text({
	Name = "Tagline", AnchorPoint = Vector2.new(0.5, 0), Position = UDim2.fromScale(0.5, 0.62), Size = UDim2.fromScale(0.7, 0.06),
	Text = "Hatch lawyers  -  Win cases  -  Get RICH!", FontFace = Skin.Fonts.Body, TextTransparency = 1, ZIndex = 21, Parent = uiRoot,
}, 30, 3)
local taglineStroke = tagline:FindFirstChildOfClass("UIStroke")

local skip = Skin.button({
	Name = "Skip", Text = "SKIP  >>", Style = "Orange", AnchorPoint = Vector2.new(1, 1),
	Position = UDim2.new(1, -20, 1, -18), Size = UDim2.fromOffset(150, 52), TextSize = 26, ZIndex = 40, Parent = uiRoot,
})
make("UISizeConstraint", { MinSize = Vector2.new(110, 42), Parent = skip.button })

local function setCaption(rich: string?)
	if not rich then
		tween(caption, 0.25, { TextTransparency = 1 })
		if captionStroke then
			tween(captionStroke, 0.25, { Transparency = 1 })
		end
		return
	end
	caption.Text = rich
	caption.TextTransparency = 1
	if captionStroke then
		captionStroke.Transparency = 1
		tween(captionStroke, 0.3, { Transparency = 0 })
	end
	captionScale.Scale = 0.85
	tween(caption, 0.3, { TextTransparency = 0 })
	tween(captionScale, 0.45, { Scale = 1 }, Enum.EasingStyle.Back)
end

local GOLD, LIME = "#FFC828", "#7DFF3C"
local function hi(word: string, color: string): string
	return string.format('<font color="%s">%s</font>', color, word)
end

------------------------------------------------------------------ the cutscene
local playing = false
local played = false
local IntroDone = ReplicatedStorage:WaitForChild("Remotes"):WaitForChild("IntroDone", 30) :: RemoteEvent?

local function tellServer()
	if IntroDone then
		IntroDone:FireServer()
	end
end

local function play(firm: Model)
	if playing then
		return
	end
	playing, played = true, true
	local cam = workspace.CurrentCamera
	local character = player.Character
	local conns: { RBXScriptConnection } = {}
	local junk: { Instance } = {}
	local skipped = false
	local finished = false

	gui.Enabled = true
	flash.BackgroundTransparency = 0
	title.Visible = false
	tagline.TextTransparency = 1
	if taglineStroke then
		taglineStroke.Transparency = 1
	end
	caption.TextTransparency = 1
	skip.button.Visible = true

	-- borrow: every ScreenGui that's on (and keep any a script turns on meanwhile off until the end)
	local want: { [LayerCollector]: boolean } = {}
	local selfSet = false
	local function hold(x: Instance)
		if not x:IsA("LayerCollector") or x == gui then
			return
		end
		local lc = x :: LayerCollector
		want[lc] = lc.Enabled
		if lc.Enabled then
			selfSet = true
			lc.Enabled = false
			selfSet = false
		end
		table.insert(conns, lc:GetPropertyChangedSignal("Enabled"):Connect(function()
			if selfSet or finished then
				return
			end
			want[lc] = lc.Enabled
			if lc.Enabled then
				selfSet = true
				lc.Enabled = false
				selfSet = false
			end
		end))
	end
	local playerGui = player:WaitForChild("PlayerGui")
	for _, x in playerGui:GetChildren() do
		hold(x)
	end
	table.insert(conns, playerGui.ChildAdded:Connect(hold))
	local coreWas = StarterGui:GetCoreGuiEnabled(Enum.CoreGuiType.PlayerList)
	pcall(StarterGui.SetCoreGuiEnabled, StarterGui, Enum.CoreGuiType.PlayerList, false)
	local promptsWas = ProximityPromptService.Enabled
	ProximityPromptService.Enabled = false
	Skin.holdChat("Intro", true)
	-- hold the character still: this place has no PlayerModule in PlayerScripts, so the root is anchored (locally: the
	-- client owns its character's physics) and the controls are switched off too wherever a PlayerModule exists
	local controls: any = nil
	local module = player:WaitForChild("PlayerScripts"):FindFirstChild("PlayerModule")
	if module and module:IsA("ModuleScript") then
		pcall(function()
			controls = (require(module) :: any):GetControls()
			controls:Disable()
		end)
	end
	local heldRoot = rootOf()
	local rootWasAnchored = heldRoot and heldRoot.Anchored
	if heldRoot then
		heldRoot.AssemblyLinearVelocity = Vector3.zero
		heldRoot.Anchored = true
	end
	local camWas = { fov = cam.FieldOfView }

	-- give back, whatever happened (also on skip, death or an error)
	local function restore()
		if finished then
			return
		end
		finished = true
		for _, c in conns do
			c:Disconnect()
		end
		for _, j in junk do
			j:Destroy()
		end
		HatchFx.clearShakes()
		HatchFx.postEnd(0.2)
		cam.FieldOfView = camWas.fov
		settleCamera()
		for lc, on in want do
			if lc.Parent and on then
				lc.Enabled = true
			end
		end
		pcall(StarterGui.SetCoreGuiEnabled, StarterGui, Enum.CoreGuiType.PlayerList, coreWas)
		ProximityPromptService.Enabled = promptsWas
		Skin.holdChat("Intro", false)
		if controls then
			pcall(function()
				controls:Enable()
			end)
		end
		if heldRoot and heldRoot.Parent then
			heldRoot.Anchored = rootWasAnchored == true
		end
		tellServer()
		playing = false
	end

	-- the shots' anchors
	local hub = workspace:GetAttribute("HubCentre")
	local H: Vector3 = if typeof(hub) == "Vector3" then hub else Vector3.new(3600, 150, -1200)
	local F = firm:GetPivot()
	local toFirm = Vector3.new(F.Position.X - H.X, 0, F.Position.Z - H.Z)
	toFirm = if toFirm.Magnitude > 1 then toFirm.Unit else Vector3.new(0, 0, -1)
	local side = toFirm:Cross(Vector3.yAxis).Unit
	local function around(angleDeg: number, radius: number, height: number): Vector3
		local a = math.rad(angleDeg)
		local dir = toFirm * math.cos(a) + side * math.sin(a)
		return H + dir * radius + Vector3.new(0, height, 0)
	end
	task.spawn(pcall, player.RequestStreamAroundAsync, player, H, 3)

	-- the camera: each shot is a function of its own time
	cam.CameraType = Enum.CameraType.Scriptable
	cam.FieldOfView = 60
	local shot: ((number) -> CFrame)? = nil
	local shotStart = os.clock()
	local function cut(f: (number) -> CFrame)
		shot, shotStart = f, os.clock()
		cam.CFrame = f(0)
	end
	table.insert(conns, RunService.RenderStepped:Connect(function()
		if shot and not finished then
			cam.CameraType = Enum.CameraType.Scriptable
			cam.CFrame = (shot :: (number) -> CFrame)(os.clock() - shotStart) * HatchFx.shakeCFrame()
		end
	end))
	if character then
		table.insert(conns, character.AncestryChanged:Connect(function(_, parent)
			if parent == nil then
				skipped = true
			end
		end))
	end

	-- waits that stop early on a skip; returns false once skipped
	local function hold_(seconds: number): boolean
		local t = os.clock() + seconds
		while os.clock() < t do
			if skipped or finished then
				return false
			end
			task.wait()
		end
		return not skipped
	end
	local function fadeTo(alpha: number, t: number)
		tween(flash, t, { BackgroundTransparency = alpha })
		task.wait(t)
	end

	table.insert(conns, skip.button.Activated:Connect(function()
		skipped = true
	end))

	local ok, err = pcall(function()
		-- 1 the island town from above
		cut(function(t: number): CFrame
			local a = smooth(t / 5.2)
			local pos = around(150 - 50 * a, 330 - 110 * a, 165 - 70 * a)
			return CFrame.lookAt(pos, H + Vector3.new(0, 12, 0))
		end)
		tween(barTop, 0.6, { Size = UDim2.fromScale(1, 0.1) })
		tween(barBottom, 0.6, { Size = UDim2.fromScale(1, 0.1) })
		fadeTo(1, 0.7)
		Sfx.play("whoosh")
		setCaption("A sunny island town where " .. hi("EVERYONE", GOLD) .. " needs a lawyer...")
		if not hold_(4.3) then
			return
		end

		-- 2 a golden egg on the plaza hatches a Legendary - the same kit as a real Legendary hatch (Eggs.client)
		fadeTo(0, 0.25)
		local GOLD_C = Config.RarityColors.Legendary
		local tier = HatchFx.ladder("Legendary")
		local eggSpot = floorAt(H + toFirm * 34 + side * 10)
		local h = EggLook.buildHatch("Briefcase", true, 7)
		local egg: Model = if h then h.model else EggLook.build("Briefcase", true, 7, true)
		local full = if h then h.scale else egg:GetScale()
		for _, d in egg:GetDescendants() do
			if d:IsA("BasePart") then
				d.Anchored, d.CanCollide, d.CanQuery, d.CanTouch = true, false, false, false
			end
		end
		egg:ScaleTo(full * 0.01)
		egg:PivotTo(CFrame.new(eggSpot))
		egg.Parent = workspace
		table.insert(junk, egg)
		local eggMid = eggSpot + Vector3.new(0, 3.5, 0)
		local camSide = (side * 0.8 - toFirm * 0.6).Unit
		local face = CFrame.lookAt(eggSpot, eggSpot + Vector3.new(camSide.X, 0, camSide.Z))
		local wobble, jolt, jitter = 0, 0, 0
		local spinning = true
		cut(function(t: number): CFrame
			local a = smooth(t / 5)
			local pos = eggMid + camSide * (24 - 11 * a) + Vector3.new(0, 6.5 - 3 * a, 0)
			return CFrame.lookAt(pos, eggMid + Vector3.new(0, 1 + 1.5 * a, 0))
		end)
		fadeTo(1, 0.25)
		Sfx.play("eggAppear")
		HatchFx.postBegin()
		local popStart = os.clock()
		local scaleNow = full * 0.01
		local eggLive = RunService.RenderStepped:Connect(function()
			if not egg.Parent or not spinning then
				return
			end
			local p = math.clamp((os.clock() - popStart) / 0.45, 0, 1)
			local target = full * math.max(0.01, p * (1 + 0.25 * math.sin(p * math.pi))) -- a little overshoot
			if math.abs(target - scaleNow) > full * 1e-3 then
				scaleNow = target
				egg:ScaleTo(scaleNow)
			end
			jolt *= 0.86
			local t = os.clock()
			egg:PivotTo(face * CFrame.Angles(0, math.sin(t * 1.3) * 0.25, math.sin(t * 26) * wobble + jolt)
				+ Vector3.new((math.random() - 0.5) * jitter, 0, (math.random() - 0.5) * jitter))
		end)
		table.insert(conns, eggLive)
		setCaption("...and the best lawyers " .. hi("HATCH", LIME) .. " from " .. hi("EGGS!", GOLD))
		if not hold_(1.1) then
			return
		end
		-- three cracks: they spread, the egg jolts, dust + sparks fly, light leaks out
		for i = 1, 3 do
			local col = if i < 3 then Color3.new(1, 1, 1) else GOLD_C
			if h then
				for k = 1, math.min(i, #h.cracks) do
					h.cracks[k].Transparency = 0
					h.cracks[k].Color = col
				end
			end
			jolt = (if i % 2 == 1 then 1 else -1) * (0.08 + i * 0.04)
			wobble = 0.02 + i * 0.03
			Sfx.play(if i == 3 then "crack2" else "crack")
			HatchFx.dust(eggMid, Color3.fromRGB(255, 220, 120), 6 + i * 3)
			HatchFx.sparks(eggMid, col, 6 + i * 5, 14, 0.6)
			HatchFx.shake(0.5 + i * 0.35, 16, 0.01, 0.35)
			if not hold_(0.5) then
				return
			end
		end
		-- the build-up: god rays + streaks rushing in, the world dims, the egg trembles
		Sfx.play("eggShake")
		local rays = HatchFx.rays(eggMid, GOLD_C, tier.rays, 8 + tier.rays * 0.6, tier.build)
		local imp = HatchFx.implode(eggMid, GOLD_C, 9, 140)
		HatchFx.post({ cc = { Brightness = -0.12, Contrast = 0.22 }, bloom = { Intensity = 0.4 + tier.bloom * 0.3, Threshold = 1.35 } }, tier.build)
		HatchFx.shake(1.1 + tier.shake * 0.15, 22, tier.build, 0.15)
		local buildStart = os.clock()
		while os.clock() - buildStart < tier.build do
			jitter = 0.05 + (os.clock() - buildStart) / tier.build * 0.25
			if skipped then
				break
			end
			task.wait()
		end
		rays.stop(0.25)
		imp.stop()
		if skipped then
			return
		end
		-- the burst: shockwave rings, sparks, a pillar of light, the shell shatters (the Blender sim), then the lawyer
		spinning = false
		jitter = 0
		local root = CFrame.new(eggSpot) * face.Rotation
		egg:ScaleTo(full)
		egg:PivotTo(root)
		Sfx.play("eggBreak")
		Sfx.play("revealLegendary")
		local floor = CFrame.new(eggSpot)
		for r = 1, tier.rings do
			local c = if r % 2 == 0 then Color3.new(1, 1, 1) else GOLD_C
			task.delay((r - 1) * 0.08, HatchFx.ring, floor * CFrame.new(0, 0.2 + r * 0.18, 0), 8 + r * 4.5, c, 0.55 + r * 0.1, 1 + r * 0.2)
		end
		HatchFx.sparks(eggMid, GOLD_C, 30 + tier.rings * 12, 30 + tier.shake * 4, 1 + tier.rings * 0.15)
		HatchFx.pillar(eggSpot, GOLD_C, 140, 5.5, 3.2)
		HatchFx.light(eggMid, GOLD_C, 22, 2.5, 1.3)
		HatchFx.shake(tier.shake, 14, 0.01, 0.9)
		HatchFx.post({ cc = { Brightness = 0, Contrast = 0.05 } }, 0.5)
		flash.BackgroundColor3 = Color3.new(1, 1, 1)
		flash.BackgroundTransparency = 0.35
		tween(flash, 0.45, { BackgroundTransparency = 1 })
		if h then
			task.spawn(HatchFx.breakApart, h, tier.take, root, 0.25)
		else
			egg:Destroy()
		end
		-- the lawyer pops up once the shell chunks have flown clear (not inside them)
		if not hold_(0.45) then
			return
		end
		local lawyer = legendaryLawyer()
		if lawyer then
			local camPos = cam.CFrame.Position
			lawyer.Parent = workspace
			table.insert(junk, lawyer)
			standAt(lawyer, eggSpot, camPos)
			local home = lawyer:GetPivot()
			pcall(Effects.aura, lawyer, "Legendary")
			local born = os.clock()
			table.insert(conns, RunService.RenderStepped:Connect(function()
				if lawyer.Parent then
					local b = math.min(1, (os.clock() - born) / 0.4)
					lawyer:PivotTo(home + Vector3.new(0, math.sin(b * math.pi) * 1.8, 0))
				end
			end))
		end
		if not hold_(1.6) then
			return
		end
		HatchFx.postEnd(0.3)
		flash.BackgroundColor3 = Color3.new(0, 0, 0)

		-- 3 the player's own shack
		fadeTo(0, 0.25)
		local frontOf = function(x: number, y: number, z: number): Vector3
			return (F * CFrame.new(x, y, z)).Position
		end
		local door = frontOf(0, 6, 0)
		cut(function(t: number): CFrame
			local a = smooth(t / 6)
			local pos = frontOf(14 * (1 - a), 22 - 15 * a, -62 + 40 * a)
			return CFrame.lookAt(pos, door + Vector3.new(0, 2.5 * (1 - a), 0))
		end)
		fadeTo(1, 0.3)
		Sfx.play("whoosh")
		setCaption("This little shack? That's " .. hi("YOUR", GOLD) .. " law firm!")
		if not hold_(2.6) then
			return
		end

		-- 4 the title card
		setCaption(nil)
		title.Visible = true
		titleScale.Scale = 0.3
		tween(titleScale, 0.55, { Scale = 1 }, Enum.EasingStyle.Back)
		Sfx.play("stinger")
		Effects.guiBurst(uiRoot, UDim2.fromScale(0.5, 0.42), 380, Color3.fromRGB(255, 200, 40), 1.2, 19)
		task.delay(0.35, function()
			tween(tagline, 0.35, { TextTransparency = 0 })
			if taglineStroke then
				tween(taglineStroke, 0.35, { Transparency = 0 })
			end
		end)
		hold_(2.6)
	end)
	if not ok then
		warn("[Intro] stopped early:", err)
	end

	-- hand back: fade out, put everything back, fade in
	skip.button.Visible = false
	fadeTo(0, 0.3)
	shot = nil
	title.Visible = false
	tagline.TextTransparency = 1
	caption.TextTransparency = 1
	barTop.Size = UDim2.new(1, 0, 0, 0)
	barBottom.Size = UDim2.new(1, 0, 0, 0)
	restore()
	tween(flash, 0.45, { BackgroundTransparency = 1 }).Completed:Wait()
	gui.Enabled = false
end

------------------------------------------------------------------ when to play it
-- Waits (up to `seconds`) until the character stands at its firm: PlotService pivots it there after spawning it at
-- the hub.
local function waitAtFirm(seconds: number): Model?
	local deadline = os.clock() + seconds
	while os.clock() < deadline do
		local firm = myFirm()
		local spawnPoint = firm and firm:FindFirstChild("SpawnPoint")
		local root = rootOf()
		if firm and root and spawnPoint and spawnPoint:IsA("BasePart") and (root.Position - spawnPoint.Position).Magnitude < 12 then
			return firm
		end
		task.wait(0.1)
	end
	return nil
end

local function onCharacter(character: Model)
	character:WaitForChild("HumanoidRootPart", 10)
	local firm = waitAtFirm(10)
	if not firm then
		return
	end
	task.wait(0.15) -- one beat for the default camera to catch up with the teleport
	if IntroCfg.Enabled and player:GetAttribute("IntroPlaying") == true then
		if played then
			tellServer() -- (a second session asked again: we've shown it once this visit)
		else
			play(firm)
			return
		end
	end
	if not playing then
		settleCamera()
	end
end

player:GetAttributeChangedSignal("IntroPlaying"):Connect(function()
	-- the server asks after the character is in (CaseService's first tick): play now if we're already at the firm
	if player:GetAttribute("IntroPlaying") ~= true or playing then
		return
	end
	if played or not IntroCfg.Enabled then
		tellServer()
		return
	end
	local firm = waitAtFirm(5)
	if firm and player:GetAttribute("IntroPlaying") == true and not playing and not played then
		play(firm)
	end
end)

player.CharacterAdded:Connect(onCharacter)
if player.Character then
	task.spawn(onCharacter, player.Character)
end
