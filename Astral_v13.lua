-- ASTRAL : angel & demon auras (R6 / R15)
-- loadstring(game:HttpGet("URL"))()

local ok, err = pcall(function()

local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local UIS = game:GetService("UserInputService")
local TweenService = game:GetService("TweenService")

local LP = Players.LocalPlayer
local PlayerGui = LP:WaitForChild("PlayerGui")

local env = (getgenv and getgenv()) or shared
if env.__ADAuraUnload then pcall(env.__ADAuraUnload) end

local Config = {
	WingAnim = true, Particles = true, Halo = true, Horns = true, Glow = true, Ground = true,
	Intensity = 1, Speed = 1, WingSize = 1, Amount = 1,
	Armor = false, ArmorMode = "ANGEL", ArmorSize = 1.08, ArmorGlow = true, ArmorDetails = true,
	Cape = true, Chains = true, WingTrails = true, WingDetails = true,
	Effects = true, ArmorBreak = true, Shake = true, FlySpeed = 50,
	Wings = true, Pose = true,
	Footprints = false, Ghost = false, Outline = false, Spirit = false, NameTitle = false, SkyTint = false, Rainbow = false, FlyZoom = true, Meditate = false,
	Fullbright = false, NoFog = false, NoShadows = false, CustomTime = false, ClockTime = 14,
	CustomFOV = false, FOV = 80, Shader = "OFF", ShaderPower = 1, DepthBlur = false, ShowFPS = false, Sky = "OFF", SkyboxId = "", Crosshair = false, AutoCycle = false, Weather = "OFF", Skin = "OFF", SkinColor = "AURA", SkinAlpha = 0, SelfOutline = false, Rings = false, SwearKick = true,
	Phone = UIS.TouchEnabled == true and UIS.KeyboardEnabled ~= true, -- lighter build for phones
}

local targetMode = "OFF"
local current = nil
local armorCurrent = nil
local conns = {}
local function track(c) table.insert(conns, c) return c end

local V3, CF, ANG, rgb = Vector3.new, CFrame.new, CFrame.Angles, Color3.fromRGB
local sin, cos, rad, pi, abs, max, min = math.sin, math.cos, math.rad, math.pi, math.abs, math.max, math.min
local rng = Random.new()

local moveParts, moveCFs = {}, {}
local function push(p, cf)
	local n = #moveParts + 1
	moveParts[n] = p
	moveCFs[n] = cf
end
local function lerp(a, b, t) return a + (b - a) * t end

---------------------------------------------------------------- SPRING PHYSICS / MOTION STATE
-- damped spring, semi-implicit Euler with small substeps (stable at low FPS)
local function newSpring(p) return {p = p or 0, v = 0} end
local function step(sp, goal, k, d, dt)
	local n = max(1, math.ceil(dt * 120))
	local h = dt / n
	for _ = 1, n do
		sp.v = sp.v + ((goal - sp.p) * k - sp.v * d) * h
		sp.p = sp.p + sp.v * h
	end
	return sp.p
end

local M = {}
local function resetMotion(root)
	M.root, M.vel, M.air, M.fall = root, V3(), false, 0
	M.speed, M.velY, M.gait, M.t = 0, 0, 0, 0
	M.drag, M.side, M.lift, M.bounce = newSpring(), newSpring(), newSpring(), newSpring()
end
resetMotion(nil)

local function updateMotion(dt, hum, root)
	if M.root ~= root then resetMotion(root) end
	local vel = root.AssemblyLinearVelocity
	if vel.Magnitude > 200 then vel = V3() end -- teleport / fling guard
	-- impacts: hard landing or sudden stop against something (measured on the raw velocity)
	local raw, prevRaw = vel, M.raw or vel
	M.raw = raw
	M.impact, M.landing = 0, 0
	if V3(prevRaw.X, 0, prevRaw.Z).Magnitude - V3(raw.X, 0, raw.Z).Magnitude > 45 then M.impact = 0.5 end
	vel = M.vel:Lerp(raw, 1 - math.exp(-18 * dt)) -- low-pass filter: smoother cape, wings and chains
	local lv = root.CFrame:VectorToObjectSpace(vel)
	local lastLv = root.CFrame:VectorToObjectSpace(M.vel)
	local air = hum.FloorMaterial == Enum.Material.Air
	if air then
		M.fall = max(M.fall, -raw.Y)
	elseif M.air then -- landing: kick the springs, then they settle by themselves
		local impact = math.clamp(M.fall / 50, 0, 1.4)
		M.landing = M.fall
		if M.fall > 75 then M.impact = math.clamp(M.fall / 110, 0.6, 1) end
		M.bounce.v = M.bounce.v - impact * 9
		M.lift.v = M.lift.v + impact * 3
		M.fall = 0
	end
	-- inertia from acceleration (start / stop / turn)
	M.drag.v = M.drag.v + math.clamp((lastLv.Z - lv.Z) / 16, -1, 1) * 1.5
	M.side.v = M.side.v + math.clamp((lastLv.X - lv.X) / 16, -1, 1) * 1.5
	M.speed = V3(vel.X, 0, vel.Z).Magnitude
	M.velY, M.vel, M.air = vel.Y, vel, air
	M.t = M.t + dt * Config.Speed
	M.gait = M.gait + dt * min(M.speed, 30) * 0.75
	step(M.drag, math.clamp(-lv.Z / 16, -0.3, 1.5), 40, 9, dt)
	step(M.side, math.clamp(-lv.X / 16, -1, 1), 35, 7, dt)
	step(M.lift, math.clamp(-vel.Y / 45, -0.35, 1.2), 30, 7, dt)
	step(M.bounce, 0, 90, 8, dt)
end

---------------------------------------------------------------- BUILD HELPERS
local function mk(aura, color, material, transparency, mesh, group, class)
	local p = Instance.new(class or "Part")
	p.Anchored = true
	p.CanCollide = false
	p.CanTouch = false
	p.CanQuery = false
	p.CastShadow = false
	p.Massless = true
	p.Color = color
	p.Material = material or Enum.Material.SmoothPlastic
	p.Transparency = 1
	p.TopSurface = Enum.SurfaceType.Smooth
	p.BottomSurface = Enum.SurfaceType.Smooth
	if mesh then
		local m = Instance.new("SpecialMesh")
		m.MeshType = mesh
		m.Parent = p
	end
	p.Parent = aura.folder
	local rec = {p = p, base = transparency or 0, neon = material == Enum.Material.Neon, group = group, fx = 1, last = 1}
	table.insert(aura.parts, rec)
	return rec
end

local function own(aura, obj, parent)
	obj.Parent = parent
	table.insert(aura.objects, obj)
	return obj
end

local function attach(aura, parent, pos)
	local a = Instance.new("Attachment")
	a.Name = "ADAura_Att"
	a.Position = pos or V3()
	return own(aura, a, parent)
end

local function emitter(aura, parent, rate, props)
	local e = Instance.new("ParticleEmitter")
	for k, v in pairs(props) do e[k] = v end
	e.Rate = 0
	e.Enabled = false
	e.Parent = parent
	table.insert(aura.emitters, {e = e, rate = rate})
	return e
end

local function NS(a, b)
	return NumberSequence.new({NumberSequenceKeypoint.new(0, a), NumberSequenceKeypoint.new(1, b)})
end
local function fadeSeq()
	return NumberSequence.new({
		NumberSequenceKeypoint.new(0, 1), NumberSequenceKeypoint.new(0.15, 0.1),
		NumberSequenceKeypoint.new(0.75, 0.4), NumberSequenceKeypoint.new(1, 1),
	})
end
local SPARK = "rbxasset://textures/particles/sparkles_main.dds"
local SMOKE = "rbxasset://textures/particles/smoke_main.dds"

-- rigid groups: static local CFrames attached to one moving base
local function rigidAdd(list, rec, cf) table.insert(list, {rec.p, cf}) end
local function rigidApply(list, base)
	for i = 1, #list do
		push(list[i][1], base * list[i][2])
	end
end

local function line(aura, list, a, b, thick, color, material, tr, group)
	local rec = mk(aura, color, material, tr, nil, group)
	rec.p.Size = V3(thick, thick, max((b - a).Magnitude, 0.01))
	rigidAdd(list, rec, CFrame.lookAt((a + b) / 2, b))
	return rec
end

local function ring(aura, list, radius, n, thick, color, material, tr, group, y)
	local recs = {}
	for i = 1, n do
		local rec = mk(aura, color, material, tr, nil, group)
		rec.p.Size = V3(2 * pi * radius / n * 1.06, thick, thick)
		rigidAdd(list, rec, ANG(0, i / n * pi * 2, 0) * CF(0, y or 0, -radius))
		recs[i] = rec
	end
	return recs
end

local updateFeatherDetail_, updateBatDetail_
---------------------------------------------------------------- TRANSIENT EFFECTS
local FX = {list = {}}
local function fxPart(color, mat, size, shape)
	if not FX.folder or not FX.folder.Parent then
		FX.folder = Instance.new("Folder")
		FX.folder.Name = "ADAuraFX"
		FX.folder.Parent = workspace
	end
	local p = Instance.new("Part")
	p.Anchored, p.CanCollide, p.CanTouch, p.CanQuery, p.CastShadow = true, false, false, false, false
	p.Color, p.Material, p.Size, p.Transparency = color, mat or Enum.Material.Neon, size, 1
	if shape then
		local m = Instance.new("SpecialMesh")
		m.MeshType = shape
		m.Parent = p
	end
	p.Parent = FX.folder
	return p
end
local function fxAdd(dur, parts, fn)
	table.insert(FX.list, {t = 0, dur = dur, parts = parts, fn = fn})
end
-- expanding ground shockwave
function FX.shockwave(pos, color, radius, dur)
	if not Config.Effects then return end
	local parts = {}
	for i = 1, 36 do parts[i] = fxPart(color, nil, V3(0.2, 0.2, 0.2)) end
	fxAdd(dur, parts, function(q)
		local r = 0.5 + (1 - (1 - q) ^ 3) * radius
		for i, p in ipairs(parts) do
			p.Size = V3(2 * pi * r / 36 * 1.05, 0.05 + 0.3 * (1 - q), 0.12)
			p.Transparency = q
			push(p, CF(pos) * ANG(0, i / 36 * pi * 2, 0) * CF(0, 0, -r))
		end
	end)
end
-- shards spiralling up around the character
function FX.spiral(root, c1, c2, dur)
	if not Config.Effects then return end
	local parts = {}
	for i = 1, 48 do parts[i] = fxPart(i % 2 == 0 and c1 or c2, nil, V3(0.12, 0.6, 0.12), Enum.MeshType.Sphere) end
	fxAdd(dur, parts, function(q)
		if not root.Parent then return end
		for i, p in ipairs(parts) do
			local k = i / #parts
			local u = math.clamp(q * 1.6 - k * 0.6, 0, 1)
			local ang = k * pi * 6 + u * 9
			local r = 4.5 * (1 - u) + 0.6
			p.Transparency = 1 - sin(u * pi)
			push(p, CF(root.Position + V3(cos(ang) * r, u * 8 - 3, sin(ang) * r)) * ANG(0.5, -ang, 0.3))
		end
	end)
end
-- column of light
function FX.pillar(pos, color, dur)
	if not Config.Effects then return end
	local parts = {fxPart(color, nil, V3(1, 14, 1), Enum.MeshType.Sphere), fxPart(Color3.new(1, 1, 1), nil, V3(0.4, 14, 0.4), Enum.MeshType.Sphere)}
	fxAdd(dur, parts, function(q)
		local w = sin(q * pi)
		parts[1].Size = V3(0.3 + w * 3.2, 14 + q * 6, 0.3 + w * 3.2)
		parts[2].Size = V3(0.1 + w * 1.1, 16, 0.1 + w * 1.1)
		parts[1].Transparency, parts[2].Transparency = 1 - w * 0.35, 1 - w * 0.6
		for _, p in ipairs(parts) do push(p, CF(pos + V3(0, 6, 0))) end
	end)
end
-- sparks and dust thrown from one point
function FX.burst(pos, color, count, tex, size, speed)
	if not Config.Particles or Config.Amount <= 0 then return end
	local p = fxPart(color, nil, V3(0.2, 0.2, 0.2))
	p.CFrame = CF(pos)
	local e = Instance.new("ParticleEmitter")
	e.Texture, e.Color, e.Size, e.Transparency = tex, ColorSequence.new(color), NS(size, 0), fadeSeq()
	e.Lifetime, e.Speed = NumberRange.new(0.4, 1), NumberRange.new(speed * 0.4, speed)
	e.SpreadAngle, e.Rate, e.Acceleration = Vector2.new(180, 180), 0, V3(0, -18, 0)
	e.LightEmission = tex == SMOKE and 0 or 1
	e.Parent = p
	e:Emit(math.floor(count * min(Config.Amount, 2)))
	fxAdd(1.2, {p}, function() end)
end
-- white-hot core flash
function FX.flash(pos, color, size)
	if not Config.Effects then return end
	local parts = {fxPart(Color3.new(1, 1, 1), nil, V3(1, 1, 1), Enum.MeshType.Sphere), fxPart(color, nil, V3(1, 1, 1), Enum.MeshType.Sphere)}
	fxAdd(0.3, parts, function(q)
		for i, p in ipairs(parts) do
			local d = 0.5 + q * size * i * 0.6
			p.Size = V3(d, d, d)
			p.Transparency = min(0.25 * i + q, 1)
			push(p, CF(pos))
		end
	end)
end
-- small metal splinters with gravity, spin and a floor
function FX.shards(pos, floor, c1, c2, count)
	if not Config.Effects then return end
	local parts, data = {}, {}
	for i = 1, count do
		local glow = i % 3 == 0
		parts[i] = fxPart(glow and c1 or c2, glow and Enum.Material.Neon or Enum.Material.Metal,
			V3(0.04, rng:NextNumber(0.08, 0.3), rng:NextNumber(0.08, 0.3)))
		local q, sp = rng:NextNumber(0, pi * 2), rng:NextNumber(6, 24)
		data[i] = {V3(cos(q) * sp, rng:NextNumber(4, 28), sin(q) * sp), rng:NextNumber(-14, 14), rng:NextNumber(-14, 14)}
	end
	local dur = 2.2
	fxAdd(dur, parts, function(q)
		local t = q * dur
		for i, p in ipairs(parts) do
			local v = data[i][1]
			local at = pos + v * t + V3(0, -45 * t * t, 0)
			local down = at.Y <= floor + 0.05
			if down then at = V3(at.X, floor + 0.05, at.Z) end
			p.Transparency = max(q * 3 - 2, 0)
			push(p, CF(at) * (down and ANG(0, data[i][2], pi / 2) or ANG(data[i][2] * t, data[i][3] * t, 0)))
		end
	end)
end
-- energy streaks shooting out of the impact point
function FX.streaks(pos, color, count)
	if not Config.Effects then return end
	local parts, dirs = {}, {}
	for i = 1, count do
		parts[i] = fxPart(color, nil, V3(0.08, 0.08, 1))
		dirs[i] = V3(rng:NextNumber(-1, 1), rng:NextNumber(-0.3, 1), rng:NextNumber(-1, 1)).Unit
	end
	fxAdd(0.4, parts, function(q)
		for i, p in ipairs(parts) do
			local a, b = pos + dirs[i] * (q * 11), pos + dirs[i] * (q * 11 + 0.2 + 3 * (1 - q))
			p.Size = V3(0.09 * (1 - q) + 0.02, 0.09 * (1 - q) + 0.02, (b - a).Magnitude)
			p.Transparency = q
			push(p, CFrame.lookAt((a + b) / 2, b))
		end
	end)
end
-- glowing cracks in the ground that slowly cool down
function FX.cracks(pos, color, radius)
	if not Config.Effects then return end
	local parts, cfs = {}, {}
	for branch = 1, 9 do
		local q = branch / 9 * pi * 2 + rng:NextNumber(-0.25, 0.25)
		local prev = pos
		for i = 1, 4 do
			local r = radius * i / 4
			local nxt = pos + V3(cos(q) * r + rng:NextNumber(-0.6, 0.6), 0, sin(q) * r + rng:NextNumber(-0.6, 0.6))
			local n = #parts + 1
			parts[n] = fxPart(color, nil, V3(0.22 - i * 0.04, 0.05, max((nxt - prev).Magnitude, 0.05)))
			cfs[n] = CFrame.lookAt((prev + nxt) / 2, nxt)
			prev = nxt
		end
	end
	fxAdd(3.2, parts, function(q)
		local shown = min(q * 20, 1) * #parts
		for i, p in ipairs(parts) do
			p.Transparency = i <= shown and max(q * 2 - 1, 0) or 1
			push(p, cfs[i])
		end
	end)
end
-- magnetic tethers that pull pieces back to the body
function FX.tethers(torso, pieces, color, dur)
	if not Config.Effects or #pieces == 0 then return end
	local parts, targets = {}, {}
	for i = 1, min(18, #pieces) do
		parts[i] = fxPart(color, nil, V3(0.05, 0.05, 1))
		targets[i] = pieces[math.floor((i - 1) / min(18, #pieces) * #pieces) + 1]
	end
	fxAdd(dur, parts, function(q)
		for i, p in ipairs(parts) do
			local rec = targets[i]
			if rec.debris and torso.Parent and rec.p.Parent then
				local a, b = torso.Position, rec.debris.cf.Position
				p.Size = V3(0.05, 0.05, max((b - a).Magnitude, 0.05))
				p.Transparency = 0.45 + 0.35 * sin(q * 30 + i)
				push(p, CFrame.lookAt((a + b) / 2, b))
			else
				p.Transparency = 1
			end
		end
	end)
end
-- short camera shake, restores the previous offset
function FX.shake(hum, power)
	if not Config.Shake or not hum or FX.shaking then return end
	FX.shaking = {hum = hum, base = hum.CameraOffset}
	fxAdd(0.45, {}, function(q)
		local k = (1 - q) * 0.45 * power
		hum.CameraOffset = FX.shaking.base + V3(rng:NextNumber(-k, k), rng:NextNumber(-k, k), 0)
		if q > 0.85 then hum.CameraOffset = FX.shaking.base end
	end)
	FX.list[#FX.list].finish = function()
		hum.CameraOffset = FX.shaking.base
		FX.shaking = nil
	end
end
function FX.update(dt)
	for i = #FX.list, 1, -1 do
		local f = FX.list[i]
		f.t = f.t + dt
		if f.t >= f.dur then
			if f.finish then f.finish() end
			for _, p in ipairs(f.parts) do p:Destroy() end
			table.remove(FX.list, i)
		else
			f.fn(f.t / f.dur)
		end
	end
end
function FX.clear()
	for _, f in ipairs(FX.list) do
		if f.finish then f.finish() end
	end
	table.clear(FX.list)
	if FX.folder then pcall(FX.folder.Destroy, FX.folder) FX.folder = nil end
end

---------------------------------------------------------------- ANGEL WINGS
local S2, E2, W2, T2 = Vector2.new(0, 0), Vector2.new(1.7, 1.5), Vector2.new(3.8, 2.4), Vector2.new(6.2, 1.8)

local function buildFeatherWings(aura)
	local white, gold, blue = rgb(248, 249, 255), rgb(255, 200, 70), rgb(150, 215, 255)
	aura.wings = {}
	for _, side in ipairs({1, -1}) do
		local feathers = {}
		local function add(a, b, ga, gb, count, a0, a1, l0, l1, width, z, color, tip, edge)
			for i = 1, count do
				local k = count == 1 and 0 or (i - 1) / (count - 1)
				local f = {
					root = a:Lerp(b, k), group = k > 0.5 and gb or ga,
					ang = rad(lerp(a0, a1, k)), len = lerp(l0, l1, k), w = width,
					z = z + i * 0.004, phase = rng:NextNumber(0, 6.28),
				}
				f.main = mk(aura, color, Enum.Material.SmoothPlastic, 0, Enum.MeshType.Sphere).p
				f.spine = mk(aura, rgb(255, 232, 170), Enum.Material.Neon, 0.35, Enum.MeshType.Sphere).p
				if tip then f.tip = mk(aura, gold, Enum.Material.Neon, 0.15, Enum.MeshType.Sphere).p end
				if edge then f.edge = mk(aura, blue, Enum.Material.Neon, 0.7, Enum.MeshType.Sphere).p end
				table.insert(feathers, f)
			end
		end
		-- primaries, secondaries, tertials, coverts
		add(W2, T2, 3, 3, 10, -78, -2, 3.0, 3.4, 0.55, 0.00, white, true, true)
		add(E2, W2, 2, 2, 9, -98, -80, 2.7, 3.1, 0.58, 0.05, white, true, true)
		add(S2, E2, 1, 1, 6, -108, -98, 1.7, 2.6, 0.55, 0.10, white, true, false)
		add(S2, E2, 1, 1, 6, -100, -85, 1.0, 1.5, 0.46, 0.22, rgb(232, 240, 255))
		add(E2, W2, 2, 2, 8, -90, -68, 1.4, 1.7, 0.46, 0.24, rgb(232, 240, 255))
		add(W2, T2, 3, 3, 7, -62, -8, 1.5, 1.3, 0.44, 0.22, rgb(232, 240, 255))
		add(S2, E2, 1, 1, 5, -80, -60, 0.6, 0.8, 0.34, 0.34, white)
		add(E2, W2, 2, 2, 7, -65, -48, 0.8, 0.9, 0.34, 0.36, white)
		add(W2, T2, 3, 3, 6, -40, -12, 0.8, 0.7, 0.3, 0.34, white)

		local bones = {}
		for _, seg in ipairs({{S2, E2, 1, 0.55}, {E2, W2, 2, 0.45}, {W2, T2, 3, 0.3}}) do
			table.insert(bones, {a = seg[1], b = seg[2], group = seg[3], w = seg[4],
				p = mk(aura, white, Enum.Material.SmoothPlastic, 0, Enum.MeshType.Sphere).p})
		end
		table.insert(aura.wings, {side = side, feathers = feathers, bones = bones, scale = 0})
	end
end

local function rot2(p, c, a)
	local d = p - c
	local ca, sa = cos(a), sin(a)
	return c + Vector2.new(d.X * ca - d.Y * sa, d.X * sa + d.Y * ca)
end

local function joint(p, group, e, w)
	local ang = 0
	if group == 3 then
		p = rot2(p, W2, w)
		ang = ang + w
	end
	if group >= 2 then
		p = rot2(p, E2, e)
		ang = ang + e
	end
	return p, ang
end

local function updateFeatherWings(aura, pivots, pose, s, t)
	for _, wing in ipairs(aura.wings) do
		local side = wing.side
		local pv = pivots[side]
		local e, w = pose[side].e, pose[side].w
		local resize = wing.scale ~= s
		wing.scale = s
		for _, f in ipairs(wing.feathers) do
			local root, add = joint(f.root, f.group, e, w)
			local energy = min(M.speed / 16, 1.5) + (M.air and 0.8 or 0)
			local flutter = 0
			if Config.WingAnim then
				local tip = min(f.len / 3.4, 1)
				flutter = sin(t * 3.2 + f.phase) * (0.022 + 0.018 * energy) * (0.5 + tip)
					+ M.bounce.p * 0.09 * tip * (0.6 + f.phase / 10)
					- M.lift.p * 0.05 * tip
			end
			local a = f.ang + add + flutter
			local dx, dy = side * cos(a), sin(a)
			local rx, ry = root.X * side * s, root.Y * s
			local len = f.len * s
			local orient = ANG(0, 0, math.atan2(-dx, dy))
			local function at(dist, dz)
				return pv * (CF(rx + dx * dist, ry + dy * dist, f.z + dz) * orient)
			end
			f.cf = at(len * 0.5, 0)
			push(f.main, f.cf)
			push(f.spine, at(len * 0.38, 0.05))
			if f.tip then push(f.tip, at(len * 0.87, 0.012)) end
			if f.edge then push(f.edge, at(len * 0.53, -0.04)) end
			if resize then
				local wd = f.w * s
				f.main.Size = V3(wd, len, 0.09)
				f.spine.Size = V3(0.05 * s, len * 0.72, 0.05)
				if f.tip then f.tip.Size = V3(wd * 0.62, len * 0.28, 0.1) end
				if f.edge then f.edge.Size = V3(wd * 1.18, len * 1.04, 0.03) end
			end
		end
		for _, b in ipairs(wing.bones) do
			local a2 = joint(b.a, b.group == 3 and 3 or b.group, e, w)
			local b2 = joint(b.b, b.group, e, w)
			local d = b2 - a2
			local mid = (a2 + b2) / 2
			local dx, dy = side * d.X, d.Y
			b.p.Size = V3(b.w * s, (d.Magnitude + 0.3) * s, 0.4 * s)
			push(b.p, pv * (CF(mid.X * side * s, mid.Y * s, 0.18) * ANG(0, 0, math.atan2(-dx, dy))))
		end
		if Config.WingDetails and wing.detail then updateFeatherDetail_(wing, pv, e, w, s) end
	end
end

---------------------------------------------------------------- DEMON WINGS
local DP = {
	S = V3(0, 0, 0), E = V3(1.9, 2.1, 0), W = V3(3.5, 2.8, 0),
	F1 = V3(7.2, 4.0, 0), F2 = V3(7.0, 0.8, 0), F3 = V3(5.2, -1.3, 0), F4 = V3(2.9, -2.0, 0),
	A = V3(0.2, -1.5, 0),
}
local BONES = {
	{"S", "E", 0.42}, {"E", "W", 0.32}, {"W", "F1", 0.2}, {"W", "F2", 0.18},
	{"W", "F3", 0.16}, {"W", "F4", 0.14},
}
local SCALLOP = {{"F1", "F2"}, {"F2", "F3"}, {"F3", "F4"}, {"F4", "A"}}

local function buildBatWings(aura)
	local black, dark, crimson, red = rgb(14, 10, 14), rgb(30, 18, 24), rgb(95, 8, 22), rgb(255, 25, 45)
	aura.wings = {}
	for _, side in ipairs({1, -1}) do
		local wing = {side = side, tris = {}, bones = {}, edges = {}, claws = {}, veins = {}}
		local function tri(color, tr)
			local a = mk(aura, color, Enum.Material.SmoothPlastic, tr, nil, nil, "WedgePart").p
			local b = mk(aura, color, Enum.Material.SmoothPlastic, tr, nil, nil, "WedgePart").p
			return {a, b}
		end
		for i = 1, 11 do
			wing.tris[i] = {outer = tri(black, 0.04), inner = tri(crimson, 0.12)}
		end
		for i = 1, #BONES do
			wing.bones[i] = mk(aura, dark, Enum.Material.SmoothPlastic, 0).p
			wing.veins[i] = mk(aura, red, Enum.Material.Neon, 0.25).p
		end
		for i = 1, 8 do wing.edges[i] = mk(aura, red, Enum.Material.Neon, 0.1).p end
		for i = 1, 6 do
			wing.claws[i] = {
				mk(aura, black, Enum.Material.SmoothPlastic, 0).p,
				mk(aura, red, Enum.Material.Neon, 0.1).p,
			}
		end
		table.insert(aura.wings, wing)
	end
end

local function segment(p, a, b, th)
	local len = (b - a).Magnitude
	p.Size = V3(th, th, max(len, 0.02))
	push(p, CFrame.lookAt((a + b) / 2, b))
end

local function triangle(pair, a, b, c, thick)
	local ab, ac, bc = b - a, c - a, c - b
	local abd, acd, bcd = ab:Dot(ab), ac:Dot(ac), bc:Dot(bc)
	if abd > acd and abd > bcd then
		c, a = a, c
	elseif acd > bcd and acd > abd then
		a, b = b, a
	end
	ab, ac, bc = b - a, c - a, c - b
	local cross = ac:Cross(ab)
	if cross.Magnitude < 1e-4 then return end
	local right = cross.Unit
	local up = bc:Cross(right).Unit
	local back = bc.Unit
	local h = max(abs(ab:Dot(up)), 0.01)
	pair[1].Size = V3(thick, h, max(abs(ab:Dot(back)), 0.01))
	push(pair[1], CFrame.fromMatrix((a + b) / 2, right, up, back))
	pair[2].Size = V3(thick, h, max(abs(ac:Dot(back)), 0.01))
	push(pair[2], CFrame.fromMatrix((a + c) / 2, -right, up, -back))
end

local function rotZ(p, c, a)
	return c + ANG(0, 0, a):VectorToWorldSpace(p - c)
end

local function updateBatWings(aura, pivots, pose, s, t)
	for _, wing in ipairs(aura.wings) do
		local side = wing.side
		local pv = pivots[side]
		local e, w = pose[side].e, pose[side].w
		local L = {}
		for k, v in pairs(DP) do L[k] = v end
		local spread = {F1 = 0.5, F2 = 0.2, F3 = -0.1, F4 = -0.35}
		local i = 0
		for _, k in ipairs({"F1", "F2", "F3", "F4"}) do
			i = i + 1
			local tremble = Config.WingAnim and (sin(t * 9 + i * 1.7 + side) * (0.012 + min(M.speed / 16, 1.5) * 0.012)
				+ M.bounce.p * 0.05 * i - M.lift.p * 0.025 * i) or 0
			L[k] = rotZ(L[k], DP.W, w * (0.6 + spread[k]) + tremble)
		end
		for _, k in ipairs({"W", "F1", "F2", "F3", "F4"}) do
			L[k] = rotZ(L[k], DP.E, e)
		end
		local P = {}
		for k, v in pairs(L) do
			P[k] = pv:PointToWorldSpace(V3(v.X * side * s, v.Y * s, 0))
		end
		local back = pv:VectorToWorldSpace(V3(0, 0, 1))

		local list = {}
		local edgePts = {}
		for _, pr in ipairs(SCALLOP) do
			local a, b = P[pr[1]], P[pr[2]]
			local m = ((a + b) / 2):Lerp(P.W, 0.2)
			table.insert(list, {P.W, a, m})
			table.insert(list, {P.W, m, b})
			table.insert(edgePts, {a, m})
			table.insert(edgePts, {m, b})
		end
		table.insert(list, {P.W, P.A, P.S})
		table.insert(list, {P.W, P.S, P.E})
		table.insert(list, {P.E, P.S, P.A})

		for n, tr in ipairs(wing.tris) do
			local v = list[n]
			triangle(tr.outer, v[1], v[2], v[3], 0.07)
			local c = (v[1] + v[2] + v[3]) / 3
			local off = back * 0.055
			triangle(tr.inner, c:Lerp(v[1], 0.74) + off, c:Lerp(v[2], 0.74) + off, c:Lerp(v[3], 0.74) + off, 0.04)
		end
		for n, b in ipairs(BONES) do
			local a, c = P[b[1]], P[b[2]]
			segment(wing.bones[n], a, c, b[3] * s)
			segment(wing.veins[n], a + back * (b[3] * s * 0.55), c + back * (b[3] * s * 0.55), 0.06 * s)
		end
		for n, ed in ipairs(wing.edges) do
			segment(ed, edgePts[n][1], edgePts[n][2], 0.07 * s)
		end
		if Config.WingDetails and wing.detail then updateBatDetail_(wing, P, back, s) end
		local up = pv.UpVector
		local out = pv.RightVector * side
		local claws = {
			{P.E, up}, {P.W, (up + out * 0.3).Unit}, {P.F1, (P.F1 - P.W).Unit},
			{P.F2, (P.F2 - P.W).Unit}, {P.F3, (P.F3 - P.W).Unit}, {P.F4, (P.F4 - P.W).Unit},
		}
		for n, c in ipairs(wing.claws) do
			local base, dir = claws[n][1], claws[n][2]
			local mid = base + dir * (0.45 * s)
			segment(c[1], base, mid, 0.18 * s)
			segment(c[2], mid, mid + (dir - up * 0.5).Unit * (0.45 * s), 0.07 * s)
		end
	end
end

---------------------------------------------------------------- HALO / HORNS / GROUND
local function buildHalo(aura)
	local gold, soft = rgb(255, 205, 75), rgb(255, 240, 185)
	aura.halo, aura.stars, aura.rays = {}, {}, {}
	ring(aura, aura.halo, 1.15, 32, 0.14, gold, Enum.Material.Neon, 0, "Halo")
	ring(aura, aura.halo, 0.88, 28, 0.04, soft, Enum.Material.Neon, 0.2, "Halo")
	ring(aura, aura.halo, 1.45, 36, 0.025, soft, Enum.Material.Neon, 0.45, "Halo")
	for i = 1, 8 do
		local r = ANG(0, i / 8 * pi * 2, 0)
		local function P(x, z) return r:VectorToWorldSpace(V3(x, 0, -1.45 + z)) end
		line(aura, aura.halo, P(0, -0.18), P(0.1, 0), 0.04, gold, Enum.Material.Neon, 0, "Halo")
		line(aura, aura.halo, P(0.1, 0), P(0, 0.18), 0.04, gold, Enum.Material.Neon, 0, "Halo")
		line(aura, aura.halo, P(0, 0.18), P(-0.1, 0), 0.04, gold, Enum.Material.Neon, 0, "Halo")
		line(aura, aura.halo, P(-0.1, 0), P(0, -0.18), 0.04, gold, Enum.Material.Neon, 0, "Halo")
		line(aura, aura.halo, P(0, -0.3), P(0, -0.8), 0.03, soft, Enum.Material.Neon, 0.6, "Halo")
	end
	for i = 1, 16 do
		local r = ANG(0, (i + 0.5) / 16 * pi * 2, 0)
		local big = i % 2 == 0
		local gem = mk(aura, big and rgb(150, 215, 255) or soft, Enum.Material.Neon, 0.05, Enum.MeshType.Sphere, "Halo")
		gem.p.Size = big and V3(0.12, 0.2, 0.12) or V3(0.08, 0.08, 0.08)
		rigidAdd(aura.halo, gem, CF(r:VectorToWorldSpace(V3(0, big and 0.1 or 0, -1.15))))
	end
	for i = 1, 6 do
		local list = {}
		line(aura, list, V3(0, -0.17, 0), V3(0, 0.17, 0), 0.04, soft, Enum.Material.Neon, 0, "Halo")
		line(aura, list, V3(-0.12, 0, 0), V3(0.12, 0, 0), 0.04, soft, Enum.Material.Neon, 0, "Halo")
		line(aura, list, V3(0, 0, -0.12), V3(0, 0, 0.12), 0.04, soft, Enum.Material.Neon, 0, "Halo")
		aura.stars[i] = list
	end
end

local function buildHorns(aura)
	aura.horns = {}
	local pts = {
		V3(0.38, 0.4, -0.1), V3(0.7, 0.72, -0.12), V3(0.98, 1.08, -0.1), V3(1.1, 1.48, -0.06),
		V3(1.04, 1.86, -0.14), V3(0.88, 2.15, -0.34), V3(0.68, 2.3, -0.58),
	}
	for _, side in ipairs({1, -1}) do
		local m = V3(side, 1, 1)
		for i = 1, #pts - 1 do
			local th = 0.38 - (i - 1) * 0.058
			local a, b = pts[i] * m, pts[i + 1] * m
			line(aura, aura.horns, a, b, th, rgb(16, 10, 12), Enum.Material.SmoothPlastic, 0, "Horns")
			local joint_ = mk(aura, rgb(16, 10, 12), Enum.Material.SmoothPlastic, 0, Enum.MeshType.Sphere, "Horns")
			joint_.p.Size = V3(th, th, th)
			rigidAdd(aura.horns, joint_, CF(a))
			local off = V3(0, 0, -th * 0.52)
			line(aura, aura.horns, a + off, b + off, 0.045, rgb(255, 25, 45), Enum.Material.Neon, 0, "Horns").pulse = true
		end
		local att = attach(aura, aura.head, pts[5] * m)
		emitter(aura, att, 7, {
			Texture = SPARK, Color = ColorSequence.new(rgb(255, 30, 40)), Size = NS(0.18, 0),
			Transparency = fadeSeq(), Lifetime = NumberRange.new(0.5, 1), Speed = NumberRange.new(0.3, 0.9),
			SpreadAngle = Vector2.new(180, 180), LightEmission = 1,
		})
	end
end

local function buildGround(aura, angel)
	aura.ground = {}
	local main = angel and rgb(255, 210, 90) or rgb(225, 15, 35)
	local second = angel and rgb(150, 215, 255) or rgb(120, 0, 30)
	local N = Enum.Material.Neon
	ring(aura, aura.ground, 4.2, 40, 0.1, main, N, 0.1, "Ground")
	ring(aura, aura.ground, 3.3, 34, 0.06, second, N, 0.25, "Ground")
	ring(aura, aura.ground, 1.7, 24, 0.05, main, N, 0.3, "Ground")
	local function polar(a, r) return V3(cos(a) * r, 0, sin(a) * r) end
	local n, step = angel and 8 or 5, angel and 3 or 2
	for i = 0, n - 1 do
		line(aura, aura.ground, polar(i / n * pi * 2, 3.3), polar((i + step) / n * pi * 2, 3.3), 0.05, main, N, 0.3, "Ground")
	end
	for i = 1, 10 do
		local a = i / 10 * pi * 2
		local cf = CF(polar(a, 3.75)) * ANG(0, -a, 0)
		local function P() return cf:PointToWorldSpace(V3(rng:NextNumber(-0.3, 0.3), 0, rng:NextNumber(-0.25, 0.25))) end
		local prev = P()
		for _ = 1, 3 do
			local nx = P()
			line(aura, aura.ground, prev, nx, 0.05, angel and rgb(255, 245, 200) or main, N, 0.1, "Ground")
			prev = nx
		end
	end
end

---------------------------------------------------------------- EXTRA EFFECTS
local function volume(aura, size)
	local rec = mk(aura, rgb(255, 255, 255), Enum.Material.SmoothPlastic, 1)
	rec.p.Size = size
	return rec.p
end

local function buildExtras(aura, angel)
	local N = Enum.Material.Neon
	aura.body = volume(aura, V3(5, 5.5, 4))
	aura.low = volume(aura, V3(7, 0.4, 7))
	if angel then
		for _, c in ipairs({rgb(255, 255, 255), rgb(255, 205, 80)}) do
			emitter(aura, aura.body, 12, {
				Texture = SPARK, Color = ColorSequence.new(c), Size = NS(0.25, 0), Transparency = fadeSeq(),
				Lifetime = NumberRange.new(1.2, 2.4), Speed = NumberRange.new(0.2, 1), LightEmission = 1,
				SpreadAngle = Vector2.new(180, 180), Acceleration = V3(0, 0.4, 0),
			})
		end
		aura.falling = {}
		for i = 1, 14 do
			local r = mk(aura, rgb(255, 250, 235), N, 0.25, Enum.MeshType.Sphere)
			r.p.Size = V3(0.18, 0.65, 0.04)
			aura.falling[i] = {rec = r, age = rng:NextNumber(0, 4), life = rng:NextNumber(3, 5),
				x = rng:NextNumber(-5, 5), z = rng:NextNumber(-1, 4)}
		end
		aura.beams = {}
		for i = 1, 4 do
			local r = mk(aura, rgb(255, 238, 180), N, 0.65, Enum.MeshType.Cylinder)
			r.fx = 0
			aura.beams[i] = {rec = r, a = i * 1.7}
		end
	else
		emitter(aura, aura.body, 14, {
			Texture = SPARK, Color = ColorSequence.new(rgb(255, 45, 30)), Size = NS(0.22, 0), Transparency = fadeSeq(),
			Lifetime = NumberRange.new(0.6, 1.3), Speed = NumberRange.new(1, 3), LightEmission = 1,
			SpreadAngle = Vector2.new(180, 180),
		})
		emitter(aura, aura.low, 9, {
			Texture = SMOKE, Color = ColorSequence.new(rgb(5, 0, 3)), Size = NS(1.2, 3.2),
			Transparency = NS(0.55, 1), Lifetime = NumberRange.new(1.5, 2.5), Speed = NumberRange.new(0.8, 2),
			LightEmission = 0, RotSpeed = NumberRange.new(-30, 30), Rotation = NumberRange.new(0, 360),
		})
		emitter(aura, aura.body, 7, {
			Texture = SMOKE, Color = ColorSequence.new(rgb(115, 0, 18)), Size = NS(1.8, 0.4),
			Transparency = NS(0.8, 1), Lifetime = NumberRange.new(0.8, 1.4), Speed = NumberRange.new(0.3, 1),
			LightEmission = 0.5, Rotation = NumberRange.new(0, 360),
		})
		emitter(aura, aura.low, 18, {
			Texture = SPARK, Color = ColorSequence.new(rgb(220, 0, 30)), Size = NS(0.28, 0), Transparency = fadeSeq(),
			Lifetime = NumberRange.new(1.2, 2.2), Speed = NumberRange.new(2, 4), LightEmission = 1,
		})
		local hl = Instance.new("Highlight")
		hl.Adornee = aura.char
		hl.DepthMode = Enum.HighlightDepthMode.Occluded
		hl.FillColor = rgb(100, 0, 15)
		hl.OutlineColor = rgb(255, 20, 40)
		hl.FillTransparency = 1
		hl.OutlineTransparency = 1
		aura.highlight = own(aura, hl, aura.folder)
		aura.waves = {}
		for i = 1, 2 do
			local list = {}
			aura.waves[i] = {list = list, recs = ring(aura, list, 1, 24, 0.12, rgb(255, 20, 45), N, 0.2), r = 1}
		end
	end

	aura.orbs = {}
	for i = 1, 6 do
		local core = mk(aura, angel and rgb(255, 250, 220) or rgb(12, 0, 8), angel and N or Enum.Material.SmoothPlastic, 0, Enum.MeshType.Sphere)
		local shell = mk(aura, angel and rgb(150, 215, 255) or rgb(255, 15, 45), N, 0.65, Enum.MeshType.Sphere)
		core.p.Size = V3(0.3, 0.3, 0.3)
		shell.p.Size = V3(0.55, 0.55, 0.55)
		aura.orbs[i] = {core, shell}
	end

	local att = attach(aura, aura.root, V3())
	local light = Instance.new("PointLight")
	light.Color = angel and rgb(255, 225, 150) or rgb(255, 20, 35)
	light.Range = 14
	light.Brightness = 0
	aura.light = own(aura, light, att)

	local bb = Instance.new("BillboardGui")
	bb.LightInfluence = 0
	bb.Adornee = attach(aura, aura.torso, V3(0, 0.6, 1.2))
	bb.Size = UDim2.fromScale(10, 10)
	aura.glowFrames = {}
	for i = 1, 6 do
		local f = Instance.new("Frame")
		f.AnchorPoint = Vector2.new(0.5, 0.5)
		f.Position = UDim2.fromScale(0.5, 0.5)
		f.Size = UDim2.fromScale(1 - (i - 1) * 0.15, 1 - (i - 1) * 0.15)
		f.BackgroundColor3 = angel and rgb(255, 236, 180) or rgb(150, 0, 20)
		f.BackgroundTransparency = 1
		f.BorderSizePixel = 0
		local c = Instance.new("UICorner")
		c.CornerRadius = UDim.new(0.5, 0)
		c.Parent = f
		f.Parent = bb
		aura.glowFrames[i] = f
	end
	aura.billboard = own(aura, bb, bb.Adornee)

	aura.flash = mk(aura, angel and rgb(255, 240, 180) or rgb(255, 10, 40), N, 0.15, Enum.MeshType.Sphere)
end

---------------------------------------------------------------- WING MICRO DETAIL
local function buildWingDetail(aura, angel)
	local metal, neon, smooth = Enum.Material.Metal, Enum.Material.Neon, Enum.Material.SmoothPlastic
	local function add(color, mat, tr, mesh)
		local r = mk(aura, color, mat, tr, mesh, "WingDetails")
		return r.p
	end
	for _, wing in ipairs(aura.wings) do
		local d = {}
		wing.detail = d
		if angel then
			d.barbs = {}
			for _, f in ipairs(wing.feathers) do
				if f.len >= 1.4 then
					local set = {f = f, shaft = add(rgb(196, 170, 120), smooth, 0, Enum.MeshType.Sphere)}
					for i = 1, 4 do
						set[i] = add(i <= 2 and rgb(222, 230, 246) or rgb(255, 255, 255), Enum.Material.Fabric, 0.05, Enum.MeshType.Sphere)
					end
					table.insert(d.barbs, set)
				end
			end
			d.plates, d.gems, d.alula = {}, {}, {}
			for i = 1, 12 do
				d.plates[i] = {add(rgb(246, 200, 92), metal, 0, Enum.MeshType.Sphere), add(rgb(238, 240, 250), metal, 0, Enum.MeshType.Sphere)}
			end
			for i = 1, 3 do d.gems[i] = add(rgb(130, 220, 255), neon, 0.05, Enum.MeshType.Sphere) end
			for i = 1, 4 do d.alula[i] = add(rgb(250, 250, 255), smooth, 0, Enum.MeshType.Sphere) end
		else
			for _, tri in ipairs(wing.tris) do
				for _, set in ipairs({tri.outer, tri.inner}) do
					for _, p in ipairs(set) do p.Material = Enum.Material.Leather end
				end
			end
			for _, b in ipairs(wing.bones) do b.Material = Enum.Material.Slate end
			d.veins, d.knuckles, d.spurs = {}, {}, {}
			for i = 1, 8 do
				d.veins[i] = {}
				for j = 1, 4 do d.veins[i][j] = add(rgb(150, 8, 30), neon, j > 2 and 0.45 or 0.2) end
			end
			for i = 1, 3 do d.knuckles[i] = {add(rgb(36, 26, 30), Enum.Material.Slate, 0, Enum.MeshType.Sphere), add(rgb(255, 30, 45), neon, 0.1, Enum.MeshType.Sphere)} end
			for i = 1, 10 do d.spurs[i] = {add(rgb(52, 40, 40), Enum.Material.Slate, 0), add(rgb(178, 160, 140), smooth, 0)} end
			d.muscle = {add(rgb(34, 16, 22), Enum.Material.Leather, 0, Enum.MeshType.Sphere), add(rgb(34, 16, 22), Enum.Material.Leather, 0, Enum.MeshType.Sphere)}
		end
	end
end

local function put(p, size, cf)
	if p.Size ~= size then p.Size = size end
	push(p, cf)
end

local function updateFeatherDetail(wing, pv, e, w, s)
	local d, side = wing.detail, wing.side
	for _, set in ipairs(d.barbs) do
		local f = set.f
		local len, wd = f.len * s, f.w * s
		local base = f.cf * CF(0, -len * 0.5, 0) -- feather root, +Y runs to the tip
		put(set.shaft, V3(0.045 * s, len * 0.9, 0.05), base * CF(0, len * 0.46, -0.06))
		for i = 1, 4 do
			local bs = i % 2 == 0 and 1 or -1
			local y = len * (0.3 + 0.17 * i)
			put(set[i], V3(wd * 0.3, len * 0.3, 0.035), base * CF(bs * wd * 0.36, y, -0.02 - i * 0.003) * ANG(0, 0, -bs * 0.32))
		end
	end
	local function W(v2_, group, z)
		local q = joint(v2_, group, e, w)
		return pv:PointToWorldSpace(V3(q.X * side * s, q.Y * s, z))
	end
	local segs = {{S2, E2, 1}, {E2, W2, 2}, {W2, T2, 3}}
	for i, pl in ipairs(d.plates) do
		local n = math.floor((i - 1) / 4) + 1
		local k = ((i - 1) % 4 + 0.5) / 4
		local sg = segs[n]
		local a, b = W(sg[1], sg[3], 0.34), W(sg[2], sg[3], 0.34)
		local mid = a:Lerp(b, k)
		local cf = CFrame.lookAt(mid, mid + (b - a), pv.LookVector * -1)
		put(pl[1], V3(0.34 - n * 0.05, 0.12, 0.55) * s, cf)
		put(pl[2], V3(0.2 - n * 0.03, 0.12, 0.34) * s, cf * CF(0, 0.07 * s, 0))
	end
	for i, g in ipairs(d.gems) do
		local sg = segs[i]
		put(g, V3(0.22, 0.22, 0.16) * s, CF(W(sg[2], sg[3], 0.5)))
	end
	for i, p in ipairs(d.alula) do -- thumb feathers at the wrist
		local root = W(W2, 2, 0.3 + i * 0.02)
		local tip = W(W2 + Vector2.new(0.5 + i * 0.2, 0.75 - i * 0.22), 2, 0.3 + i * 0.02)
		put(p, V3(0.18 * s, 0.06, (tip - root).Magnitude), CFrame.lookAt((root + tip) / 2, tip, pv.LookVector))
	end
end

local function updateBatDetail(wing, P, back, s)
	local d = wing.detail
	local function bar(p, a, b, th)
		put(p, V3(th, th, max((b - a).Magnitude, 0.02)), CFrame.lookAt((a + b) / 2, b))
	end
	-- branching veins, on both faces of the membrane
	local spans = {{P.F1, P.F2}, {P.F2, P.F3}, {P.F3, P.F4}, {P.F4, P.A}}
	for i = 1, 8 do
		local sp = spans[(i - 1) % 4 + 1]
		local off = back * (i <= 4 and 0.11 or -0.07)
		local root = P.W + off
		local goal = sp[1]:Lerp(sp[2], i <= 4 and 0.35 or 0.65) + off
		local m = root:Lerp(goal, 0.45) + (sp[2] - sp[1]) * 0.08
		local v = d.veins[i]
		bar(v[1], root, m, 0.05 * s)
		bar(v[2], m, root:Lerp(goal, 0.82), 0.035 * s)
		bar(v[3], m, root:Lerp(sp[1] + off, 0.72), 0.022 * s)
		bar(v[4], root:Lerp(goal, 0.65), root:Lerp(sp[2] + off, 0.85), 0.018 * s)
	end
	for i, key in ipairs({"S", "E", "W"}) do
		local size = (0.62 - i * 0.08) * s
		put(d.knuckles[i][1], V3(size, size, size * 0.8), CF(P[key]))
		put(d.knuckles[i][2], V3(size, size, size) * 0.3, CF(P[key] + back * size * 0.45))
	end
	local up = (P.E - P.S):Cross(back).Unit
	if up.Y < 0 then up = -up end
	for i, sp in ipairs(d.spurs) do
		local a, b = P.S, P.E
		if i > 5 then a, b = P.E, P.W end
		local base = a:Lerp(b, ((i - 1) % 5 + 0.5) / 5)
		local dir = (up + (b - a).Unit * 0.5).Unit
		local len = (0.34 + (i % 2) * 0.18) * s
		bar(sp[1], base, base + dir * len, 0.1 * s)
		bar(sp[2], base + dir * len, base + dir * (len * 1.6), 0.04 * s)
	end
	for i, m in ipairs(d.muscle) do
		local a, b = P.S, P.E
		if i == 2 then a, b = P.E, P.W end
		local c = (a + b) / 2
		put(m, V3((0.65 - i * 0.12) * s, (0.55 - i * 0.1) * s, (b - a).Magnitude * 0.85), CFrame.lookAt(c, b))
	end
end

updateFeatherDetail_, updateBatDetail_ = updateFeatherDetail, updateBatDetail

---------------------------------------------------------------- WING TRAILS
local function buildTrails(aura, angel)
	aura.trails = {}
	for _, side in ipairs({1, -1}) do
		local rec = mk(aura, rgb(255, 255, 255), Enum.Material.SmoothPlastic, 1)
		rec.p.Size = V3(0.1, 0.1, 0.1)
		local a0, a1 = Instance.new("Attachment"), Instance.new("Attachment")
		a0.Position, a1.Position = V3(0, 0.45, 0), V3(0, -0.45, 0)
		a0.Parent, a1.Parent = rec.p, rec.p
		local tr = Instance.new("Trail")
		tr.Attachment0, tr.Attachment1 = a0, a1
		tr.Color = angel and ColorSequence.new(rgb(255, 235, 160), rgb(150, 215, 255))
			or ColorSequence.new(rgb(255, 30, 40), rgb(40, 0, 10))
		tr.Transparency = NS(0.45, 1)
		tr.WidthScale = NS(1, 0)
		tr.Lifetime = 0.35
		tr.LightEmission = angel and 1 or 0.6
		tr.Enabled = false
		tr.Parent = rec.p
		aura.trails[side] = {p = rec.p, trail = tr}
	end
end

local function updateTrails(aura, pivots, pose, s)
	for _, side in ipairs({1, -1}) do
		local T, pv, e, w = aura.trails[side], pivots[side], pose[side].e, pose[side].w
		local point
		if aura.feathered then
			local tip = joint(T2 + Vector2.new(3.1, 0), 3, e, w)
			point = pv:PointToWorldSpace(V3(tip.X * side * s, tip.Y * s, 0.1))
		else
			local v = rotZ(rotZ(DP.F1, DP.W, w * 1.1), DP.E, e)
			point = pv:PointToWorldSpace(V3(v.X * side * s, v.Y * s, 0.1))
		end
		push(T.p, CF(point) * pv.Rotation)
		T.trail.Enabled = Config.Wings and Config.Particles and Config.WingTrails and aura.alpha > 0.8 and aura.age > 1
	end
end

---------------------------------------------------------------- LIFECYCLE
local function destroyAura()
	if not current then return end
	for _, o in ipairs(current.objects) do pcall(o.Destroy, o) end
	for _, rec in ipairs(current.emitters) do pcall(rec.e.Destroy, rec.e) end
	pcall(current.folder.Destroy, current.folder)
	current = nil
end

local function getRig()
	local char = LP.Character
	if not char or not char.Parent then return end
	local hum = char:FindFirstChildOfClass("Humanoid")
	local root = char:FindFirstChild("HumanoidRootPart")
	local torso = char:FindFirstChild("UpperTorso") or char:FindFirstChild("Torso")
	local head = char:FindFirstChild("Head")
	if hum and hum.Health > 0 and root and torso and head then
		return char, hum, root, torso, head
	end
end


---------------------------------------------------------------- ARMOR SYSTEM (INDEPENDENT OF AURA)
local function destroyArmor()
	if not armorCurrent then return end
	if armorCurrent.att then pcall(armorCurrent.att.Destroy, armorCurrent.att) end
	if armorCurrent.folder then pcall(armorCurrent.folder.Destroy, armorCurrent.folder) end
	armorCurrent = nil
end

local function armorPart(a, body, offset, size, color, material, shape, opacity, fine)
	if not body or not body.Parent then return end
	local class = shape == "Wedge" and "WedgePart" or "Part"
	local p = Instance.new(class)
	p.Name = "ADA_ArmorPiece"
	p.Anchored = true
	p.CanCollide = false
	p.CanTouch = false
	p.CanQuery = false
	p.CastShadow = false
	p.Massless = true
	p.Color = color
	p.Material = material or Enum.Material.Metal
	p.Transparency = 0
	p.LocalTransparencyModifier = 0
	p.TopSurface = Enum.SurfaceType.Smooth
	p.BottomSurface = Enum.SurfaceType.Smooth
	if shape == "Ball" then
		-- Part.Shape = Ball is forced uniform; a Sphere SpecialMesh on a Block part stretches to Size
		local m = Instance.new("SpecialMesh")
		m.MeshType = Enum.MeshType.Sphere
		m.Parent = p
	elseif shape == "Cylinder" then
		p.Shape = Enum.PartType.Cylinder
	end
	p.Size = size
	if p.Material == Enum.Material.Metal then
		p.Reflectance = a.mode == "ANGEL" and 0.14 or 0.04
	end
	p.Parent = a.folder
	local glow = material == Enum.Material.Neon
	table.insert(a.parts, {
		p = p, body = body, offsetPos = offset.Position, offsetRot = offset.Rotation,
		size = size, opacity = opacity or 1, fine = fine == true,
		neon = glow, material = material or Enum.Material.Metal,
		lastTransparency = 1, lastScale = -1, lastGlow = nil,
	})
	return p
end

---------------------------------------------------------------- ARMOR EXTRAS + SECONDARY MOTION
local function buildArmorExtras(a, angel, C, panel, rod, findPart, torso, waist, head)
	local metal, neon = Enum.Material.Metal, Enum.Material.Neon
	local function path(body, pts, th, color, mat, fine)
		for i = 1, #pts - 1 do rod(body, pts[i], pts[i + 1], th, color, mat, 1, fine) end
	end
	local function pulse(p)
		local rec = a.parts[#a.parts]
		if p and rec and rec.p == p then rec.pulse = rng:NextNumber(0, 6.28) end
	end
	local function spike(body, base, dir, len, th, color)
		local m1, m2 = base + dir * (len * 0.55), base + dir * len
		rod(body, base, m1, th, color, metal)
		rod(body, m1, m2, th * 0.45, C.trim, metal)
	end

	if torso then
		local w, h, d = torso.Size.X, torso.Size.Y, torso.Size.Z
		local f, b = -(d * 0.5 + 0.16), d * 0.5 + 0.12
		-- gorget and layered abdomen
		for i = -2, 2 do
			panel(torso, i * w * 0.12, h * 0.50 - abs(i) * 0.02, -d * 0.48 - 0.05, w * 0.14, 0.17, 0.09,
				i % 2 == 0 and C.primary or C.secondary, metal, "Ball", -0.25, 0, i * -0.08)
		end
		for i = 1, 3 do
			local y = -h * (0.16 + i * 0.10)
			panel(torso, 0, y, f - 0.05 - i * 0.012, w * (0.66 - i * 0.07), h * 0.11, 0.10, i % 2 == 0 and C.secondary or C.primary, metal, "Ball")
			panel(torso, 0, y - h * 0.048, f - 0.11 - i * 0.012, w * (0.42 - i * 0.05), 0.026, 0.03, C.trim, metal, nil, 0, 0, 0, 1, true)
		end
		for _, side in ipairs({-1, 1}) do
			local function P(x, y) return V3(side * w * x, h * y, f - 0.23) end
			if angel then -- symmetric golden scrollwork
				path(torso, {P(0.10, 0.16), P(0.20, 0.27), P(0.33, 0.25), P(0.35, 0.15), P(0.27, 0.11), P(0.23, 0.17)}, 0.03, C.trim, metal, true)
				path(torso, {P(0.10, 0.03), P(0.22, -0.02), P(0.30, -0.12), P(0.23, -0.17), P(0.18, -0.11)}, 0.025, C.trim, metal, true)
			else -- jagged energy cracks from the core
				for _, pts in ipairs({{P(0.06, 0.13), P(0.17, 0.22), P(0.20, 0.17), P(0.36, 0.28)},
					{P(0.06, 0.07), P(0.19, 0.01), P(0.17, -0.07), P(0.31, -0.16)}, {P(0.03, 0.03), P(0.09, -0.11), P(0.05, -0.22)}}) do
					for i = 1, #pts - 1 do pulse(rod(torso, pts[i], pts[i + 1], 0.032, C.light, neon)) end
				end
			end
			-- layered shoulder lames
			for i = 1, 3 do
				local x = side * (w * 0.55 + i * 0.09)
				panel(torso, x, h * (0.40 - i * 0.09), 0, 0.30, 0.17, d * (1.05 - i * 0.08),
					i % 2 == 0 and C.secondary or C.primary, metal, "Ball", 0, 0, side * -0.5)
				panel(torso, x + side * 0.05, h * (0.40 - i * 0.09) - 0.07, 0, 0.24, 0.035, d * (0.98 - i * 0.08),
					C.trim, metal, "Ball", 0, 0, side * -0.5)
			end
			local root = V3(side * (w * 0.60), h * 0.46, 0)
			if angel then -- feather fan
				for i = 1, 5 do
					local dir = V3(side * (0.45 + i * 0.1), 1 - i * 0.2, 0.15).Unit
					local len = 0.75 - i * 0.07
					local m = root + dir * (len * 0.5)
					local rot = CFrame.lookAt(m, m + dir)
					local rx, ry, rz = rot:ToEulerAnglesXYZ()
					panel(torso, m.X, m.Y, m.Z, 0.16, 0.05, len, C.white, Enum.Material.SmoothPlastic, "Ball", rx, ry, rz)
					rod(torso, m, root + dir * len, 0.035, C.trim, metal, 1, true)
				end
			else
				for i = -1, 1 do
					spike(torso, root + V3(0, -abs(i) * 0.08, i * d * 0.25), V3(side * 0.55, 0.8, i * 0.25).Unit, 0.75 - abs(i) * 0.18, 0.15, C.dark)
				end
			end
			-- shoulder blade guards
			panel(torso, side * w * 0.24, h * 0.18, b, w * 0.40, h * 0.46, 0.12, C.primary, metal, "Ball", 0, 0, side * 0.25)
			panel(torso, side * w * 0.24, h * 0.18, b + 0.06, w * 0.28, h * 0.32, 0.08, C.secondary, metal, "Ball", 0, 0, side * 0.25)
		end
		for i = 1, 6 do -- spine plates
			local y = h * (0.42 - i * 0.14)
			panel(torso, 0, y, b + 0.09, 0.22 - i * 0.012, h * 0.12, 0.10, C.trim, metal, "Ball")
			if angel then panel(torso, 0, y, b + 0.15, 0.06, 0.06, 0.04, C.gem, neon, "Ball", 0, 0, 0, 0.9, true)
			else spike(torso, V3(0, y, b + 0.1), V3(0, 0.45, 1).Unit, 0.34, 0.09, C.dark) end
		end
		-- sacred star (angel) / demonic sigil (demon) on the back
		local n, skip, r = angel and 8 or 3, angel and 3 or 1, w * 0.19
		for i = 0, n - 1 do
			local function Q(j) local q = j / n * pi * 2 - (angel and pi / 2 or pi / 2) return V3(cos(q) * r, h * 0.05 + sin(q) * r, b + 0.2) end
			rod(torso, Q(i), Q(i + skip), 0.025, C.light, neon, 0.9, true)
		end
	end

	-- limbs: back and side plates so armor is closed from every side
	for _, sideName in ipairs({"Left", "Right"}) do
		local sgn = sideName == "Left" and -1 or 1
		for _, info in ipairs({{sideName .. "UpperArm", 1}, {sideName .. "LowerArm", 2}, {sideName .. " Arm", 2},
			{sideName .. "UpperLeg", 3}, {sideName .. "LowerLeg", 4}, {sideName .. " Leg", 4}}) do
			local body = findPart({info[1]})
			if body then
				local w, h, d = body.Size.X, body.Size.Y, body.Size.Z
				panel(body, 0, 0, d * 0.5 + 0.03, w * 0.74, h * 0.80, 0.13, C.dark, metal, "Ball")
				panel(body, 0, h * 0.08, d * 0.5 + 0.10, w * 0.42, h * 0.52, 0.07, C.primary, metal, "Ball")
				panel(body, sgn * (w * 0.5 + 0.03), 0, 0, 0.12, h * 0.70, d * 0.62, C.secondary, metal, "Ball")
				panel(body, sgn * (w * 0.5 + 0.09), 0, 0, 0.04, h * 0.45, 0.07, C.trim, metal)
				local x = sgn * (w * 0.5 + 0.12)
				path(body, {V3(x, h * 0.20, -d * 0.18), V3(x, h * 0.07, d * 0.14), V3(x, -h * 0.07, -d * 0.14), V3(x, -h * 0.20, d * 0.18)},
					0.022, C.light, neon, true)
				if not angel and (info[2] == 2 or info[2] == 4) then
					for i = -1, 1 do spike(body, V3(sgn * w * 0.5, i * h * 0.24, d * 0.15), V3(sgn, 0.55, 0.35).Unit, 0.42 - abs(i) * 0.08, 0.1, C.dark) end
				end
			end
		end
		-- knuckles, finger guards, boot toe / heel / sole
		local hand = findPart({sideName .. "Hand"})
		if hand then
			local w, h, d = hand.Size.X, hand.Size.Y, hand.Size.Z
			for i = -1, 1 do
				panel(hand, i * w * 0.27, -h * 0.34, -(d * 0.5 + 0.08), w * 0.23, h * 0.34, 0.11, C.secondary, metal, "Ball")
				if angel then panel(hand, i * w * 0.27, -h * 0.22, -(d * 0.5 + 0.14), 0.06, 0.06, 0.04, C.trim, metal, "Ball", 0, 0, 0, 1, true)
				else spike(hand, V3(i * w * 0.27, -h * 0.3, -(d * 0.5 + 0.1)), V3(0, -0.3, -1).Unit, 0.2, 0.055, C.dark) end
			end
		end
		local foot = findPart({sideName .. "Foot"})
		if foot then
			local w, h, d = foot.Size.X, foot.Size.Y, foot.Size.Z
			panel(foot, 0, -h * 0.18, -d * 0.50, w * 0.92, h * 0.72, d * 0.44, C.secondary, metal, "Ball")
			panel(foot, 0, -h * 0.02, d * 0.46, w * 0.80, h * 0.90, 0.16, C.dark, metal, "Ball")
			panel(foot, 0, -h * 0.46, -d * 0.12, w * 1.06, 0.07, d * 1.12, C.trim, metal)
		end
	end

	if waist then -- hanging back guards
		local w, h, d = waist.Size.X, waist.Size.Y, waist.Size.Z
		for i = -1, 1 do
			panel(waist, i * w * 0.3, -h * 0.35, d * 0.5 + 0.09, w * 0.30, 0.48, 0.10, C.primary, metal, "Ball")
			panel(waist, i * w * 0.3, -h * 0.40, d * 0.5 + 0.15, 0.06, 0.34, 0.04, C.trim, metal)
		end
	end

	if head then
		-- R6 Head is 2x1x1 with a smaller visual mesh, so clamp the fitting box
		local r6 = head.Size.X > 1.5
		local w, h, d = r6 and 1.22 or head.Size.X, r6 and 1.22 or head.Size.Y, r6 and 1.22 or head.Size.Z
		local rad_, y = w * 0.56, h * 0.40
		for i = 0, 15 do -- crown band
			local q = i / 16 * pi * 2
			local x, z = sin(q) * rad_, cos(q) * rad_
			panel(head, x, y, z, rad_ * 0.42, 0.09, 0.07, angel and C.trim or C.dark, metal, nil, 0, q, 0)
			if i % 2 == 0 then
				local front = i == 8
				local len = front and 0.5 or (i % 4 == 0 and 0.32 or 0.22)
				local out = angel and 0.06 or 0.16
				local p1 = V3(x, y, z)
				local p2 = V3(x * (1 + out), y + len, z * (1 + out))
				rod(head, p1, p2, 0.055, angel and C.trim or C.secondary, metal)
				panel(head, p2.X, p2.Y, p2.Z, 0.07, 0.11, 0.07, C.gem, neon, "Ball", 0, 0, 0, 0.9)
			end
		end
		for _, side in ipairs({-1, 1}) do
			if angel then -- little head wings
				local base = V3(side * w * 0.55, h * 0.16, 0.05)
				for i = 1, 5 do
					local dir = V3(side * 0.45, 0.95 - i * 0.2, 0.3 + i * 0.1).Unit
					local len = 0.8 - i * 0.08
					local m = base + dir * (len * 0.5)
					local rx, ry, rz = CFrame.lookAt(m, m + dir):ToEulerAnglesXYZ()
					panel(head, m.X, m.Y, m.Z, 0.05, 0.14, len, C.white, Enum.Material.SmoothPlastic, "Ball", rx, ry, rz)
				end
				panel(head, base.X, base.Y, base.Z, 0.12, 0.16, 0.16, C.gem, neon, "Ball")
			else
				-- cheek / jaw mask, bone spurs and glowing eyes
				path(head, {V3(side * w * 0.52, h * 0.12, -d * 0.25), V3(side * w * 0.36, -h * 0.24, -d * 0.53), V3(side * w * 0.08, -h * 0.45, -d * 0.55)}, 0.11, C.dark, metal)
				panel(head, side * w * 0.19, h * 0.10, -(d * 0.5 + 0.06), w * 0.20, 0.06, 0.035, C.light, neon, "Ball", 0, 0, side * 0.3)
				for i = 0, 2 do
					spike(head, V3(side * w * 0.52, h * (0.05 - i * 0.2), 0.05 * i), V3(side, 0.35, 0.3).Unit, 0.38 - i * 0.08, 0.09, rgb(176, 162, 145))
				end
			end
		end
	end

	-- transformation burst
	if torso then
		local att = Instance.new("Attachment")
		att.Name = "ADAura_Att"
		att.Parent = torso
		local e = Instance.new("ParticleEmitter")
		e.Texture = angel and SPARK or SMOKE
		e.Color = ColorSequence.new(angel and rgb(255, 225, 130) or rgb(120, 0, 20), angel and rgb(150, 215, 255) or rgb(10, 0, 5))
		e.Size = angel and NS(0.45, 0) or NS(1.2, 2.4)
		e.Transparency = fadeSeq()
		e.Lifetime = NumberRange.new(0.5, 1)
		e.Speed = NumberRange.new(3, 7)
		e.SpreadAngle = Vector2.new(180, 180)
		e.LightEmission = angel and 1 or 0.3
		e.Rate = 0
		e.Parent = att
		a.att, a.burst = att, e
	end
end

local function buildCraft(a, angel, C, panel, rod, findPart, torso, waist)
	local metal, neon = Enum.Material.Metal, Enum.Material.Neon
	local leather = Enum.Material.Leather
	local strap = angel and rgb(176, 148, 112) or rgb(38, 20, 16)
	local worn = angel and metal or Enum.Material.CorrodedMetal
	local function rivet(body, x, y, z)
		panel(body, x, y, z, 0.05, 0.05, 0.05, C.trim, metal, "Ball", 0, 0, 0, 1, true)
	end
	local function jewel(body, x, y, z, sz) -- bezel, glass stone, glowing heart, four prongs
		panel(body, x, y, z, sz * 1.5, sz * 1.8, sz * 0.5, C.trim, metal, "Ball", 0, 0, 0, 1, true)
		panel(body, x, y, z - sz * 0.25, sz, sz * 1.3, sz * 0.7, C.gem, Enum.Material.Glass, "Ball", 0, 0, 0, 0.6, true)
		panel(body, x, y, z - sz * 0.2, sz * 0.45, sz * 0.6, sz * 0.4, C.light, neon, "Ball", 0, 0, 0, 1, true)
		for _, o in ipairs({{0, 0.9}, {0, -0.9}, {0.75, 0}, {-0.75, 0}}) do
			rivet(body, x + o[1] * sz, y + o[2] * sz, z - sz * 0.3)
		end
	end
	-- closed band around a segment: front, back and both sides, with rivets
	local function band(body, y, grow, th, color, mat)
		local w, d = body.Size.X + grow, body.Size.Z + grow
		for _, z in ipairs({-d / 2, d / 2}) do
			panel(body, 0, y, z, w, th, 0.06, color, mat)
			for i = -2, 2 do rivet(body, i * w * 0.21, y, z + (z < 0 and -0.04 or 0.04)) end
		end
		for _, x in ipairs({-w / 2, w / 2}) do panel(body, x, y, 0, 0.06, th, d, color, mat) end
	end

	if torso then
		local w, h, d = torso.Size.X, torso.Size.Y, torso.Size.Z
		local f = -(d * 0.5 + 0.16)
		jewel(torso, 0, h * 0.34, f - 0.20, 0.09)
		for _, side in ipairs({-1, 1}) do
			jewel(torso, side * w * 0.31, h * 0.24, f - 0.19, 0.055)
			for i = 0, 5 do -- rivet rows along the breastplate edge
				rivet(torso, side * w * (0.45 - i * 0.012), h * (0.30 - i * 0.12), f - 0.08)
			end
			-- leather harness with buckles
			panel(torso, side * w * 0.30, h * 0.50, 0, 0.17, 0.05, d * 1.25, strap, leather)
			panel(torso, side * w * 0.30, h * 0.44, f - 0.12, 0.15, 0.10, 0.05, C.trim, metal)
			panel(torso, side * w * 0.30, h * 0.44, f - 0.15, 0.08, 0.05, 0.03, C.dark, metal, nil, 0, 0, 0, 1, true)
			for i = 1, 3 do -- ribbed flank plates
				panel(torso, side * (w * 0.5 + 0.06), h * (0.05 - i * 0.13), 0, 0.10, h * 0.11, d * (1.12 - i * 0.04),
					i % 2 == 0 and C.secondary or C.primary, worn, "Ball", 0, 0, side * -0.12)
				rivet(torso, side * (w * 0.5 + 0.11), h * (0.05 - i * 0.13), -d * 0.3)
			end
		end
	end

	for _, sideName in ipairs({"Left", "Right"}) do
		local sgn = sideName == "Left" and -1 or 1
		for _, name in ipairs({"UpperArm", "LowerArm", " Arm", "UpperLeg", "LowerLeg", " Leg"}) do
			local body = findPart({sideName .. name})
			if body then
				local w, h, d = body.Size.X, body.Size.Y, body.Size.Z
				band(body, h * 0.44, 0.14, 0.075, C.trim, metal)
				band(body, -h * 0.44, 0.12, 0.06, C.dark, worn)
				band(body, -h * 0.26, 0.10, 0.07, strap, leather)
				for i = 1, 3 do -- overlapping lames
					panel(body, 0, h * (0.36 - i * 0.075), -(d * 0.5 + 0.15 + i * 0.008), w * (0.80 - i * 0.07), h * 0.10, 0.08,
						i % 2 == 0 and C.secondary or C.primary, worn, "Ball")
				end
				-- elbow / knee cop
				if name == "LowerArm" or name == "LowerLeg" or name == " Arm" or name == " Leg" then
					local r6 = name == " Arm" or name == " Leg"
					local y = r6 and 0 or h * 0.42
					local isArm = name == "LowerArm" or name == " Arm"
					local z = isArm and (d * 0.5 + 0.12) or -(d * 0.5 + 0.24)
					panel(body, 0, y, z, w * 0.62, 0.34, 0.22, C.primary, metal, "Ball")
					panel(body, 0, y, z + (isArm and 0.09 or -0.09), w * 0.34, 0.19, 0.12, C.secondary, metal, "Ball")
					panel(body, sgn * w * 0.5, y, z * 0.5, 0.14, 0.34, 0.34, C.trim, metal, "Ball")
					if angel then panel(body, 0, y, z + (isArm and 0.16 or -0.16), 0.09, 0.09, 0.07, C.gem, neon, "Ball")
					else rod(body, V3(0, y, z), V3(0, y + 0.18, z + (isArm and 0.42 or -0.38)), 0.08, C.dark, metal) end
				end
			end
		end
	end

	if waist then
		local w, h, d = waist.Size.X, waist.Size.Y, waist.Size.Z
		band(waist, h * 0.30, 0.22, 0.16, strap, leather)
		jewel(waist, 0, h * 0.20, -(d * 0.5 + 0.40), 0.08)
		for _, side in ipairs({-1, 1}) do -- belt pouches
			panel(waist, side * (w * 0.5 + 0.18), -h * 0.05, d * 0.28, 0.18, 0.30, 0.26, strap, leather)
			panel(waist, side * (w * 0.5 + 0.28), h * 0.02, d * 0.28, 0.03, 0.12, 0.28, C.trim, metal)
		end
	end
end

local function buildFiligree(a, angel, C, panel, findPart, torso, waist)
	local metal, neon = Enum.Material.Metal, Enum.Material.Neon
	if waist then -- overlapping scale skirt
		local w, h, d = waist.Size.X, waist.Size.Y, waist.Size.Z
		for row = 0, 2 do
			for i = 0, 17 do
				local q = (i + row * 0.5) / 18 * pi * 2
				local rx, rz = w * 0.54 + row * 0.035, d * 0.62 + row * 0.05
				panel(waist, sin(q) * rx, -h * 0.5 - row * 0.15, cos(q) * rz, 0.2, 0.22, 0.05,
					(i + row) % 2 == 0 and C.secondary or C.dark, metal, "Ball", 0, q, 0)
			end
		end
	end
	local function runes(body, y)
		local w, d = body.Size.X, body.Size.Z
		for i = -2, 2 do
			local x, z = i * w * 0.15, -(d * 0.5 + 0.215)
			panel(body, x, y, z, 0.02, 0.09, 0.02, C.light, neon, nil, 0, 0, i * 0.5, 0.9, true)
			panel(body, x + 0.025, y + 0.02, z, 0.05, 0.018, 0.02, C.light, neon, nil, 0, 0, -i * 0.4, 0.9, true)
		end
	end
	if torso then runes(torso, -torso.Size.Y * 0.44) end
	for _, side in ipairs({"Left", "Right"}) do
		for _, name in ipairs({"LowerArm", "LowerLeg", " Arm", " Leg"}) do
			local body = findPart({side .. name})
			if body then
				runes(body, body.Size.Y * 0.36)
				for i = 0, 6 do
					panel(body, 0, body.Size.Y * (0.24 - i * 0.08), -(body.Size.Z * 0.5 + 0.225), 0.05, 0.05, 0.03,
						angel and C.trim or C.secondary, metal, "Ball", 0, 0, 0, 1, true)
				end
			end
		end
	end
end

local function buildShards(a, C, panel, rod, torso)
	local neon = Enum.Material.Neon
	local w, h, d = torso.Size.X, torso.Size.Y, torso.Size.Z
	for i = 0, 13 do -- crystal halo behind the back
		local q = i / 14 * pi * 2
		local x, y = cos(q) * w * 0.95, h * 0.3 + sin(q) * w * 0.95
		panel(torso, x, y, d * 0.5 + 0.85, 0.11, 0.5 - (i % 2) * 0.2, 0.11, C.gem, Enum.Material.Glass, "Ball", 0, 0, q - pi / 2, 0.75)
		panel(torso, x, y, d * 0.5 + 0.85, 0.045, 0.2, 0.045, C.light, neon, "Ball", 0, 0, q - pi / 2)
		a.parts[#a.parts].pulse = q
	end
	for _, side in ipairs({-1, 1}) do -- energy veins across the chest
		local prev = V3(side * 0.06, h * 0.06, -(d * 0.5 + 0.4))
		for i = 1, 5 do
			local nxt = V3(side * (0.06 + i * w * 0.09), h * 0.06 + (i % 2 == 0 and 0.16 or -0.1), -(d * 0.5 + 0.4 - i * 0.03))
			rod(torso, prev, nxt, 0.022, C.light, neon, 1, true)
			a.parts[#a.parts].pulse = i
			prev = nxt
		end
	end
end

local CAPE_COLS, CAPE_ROWS, CAPE_LEN = 7, 7, 3.4
local function buildSecondary(a, angel, C, torso, waist)
	local metal, neon, smooth = Enum.Material.Metal, Enum.Material.Neon, Enum.Material.SmoothPlastic
	a.cape, a.chains = {}, {}
	if not torso then return end
	local function dyn(size, color, mat, shape, opacity, kind)
		local p = armorPart(a, torso, CF(), size, color, mat, shape, opacity, false)
		local rec = a.parts[#a.parts]
		rec.dyn, rec.kind = true, kind
		return p
	end
	local seg = CAPE_LEN / CAPE_ROWS
	local width = torso.Size.X * 1.05
	for c = 1, CAPE_COLS do
		local u = (c - 1) / (CAPE_COLS - 1) - 0.5
		local col = {u = u, width = width, segs = {}}
		for r = 1, CAPE_ROWS do
			local wd = width / CAPE_COLS * (1.3 + r * 0.14)
			local s = {a = newSpring(0.1), s = newSpring(0)}
			if angel then
				s.p = dyn(V3(wd, 0.07, seg * 1.65), (r + c) % 2 == 0 and C.white or C.primary, smooth, "Ball", 1, "Cape")
				if r == CAPE_ROWS then s.tip = dyn(V3(wd * 0.55, 0.08, seg * 0.6), C.trim, metal, "Ball", 1, "Cape") end
			else
				s.p = dyn(V3(wd, 0.05, seg * 1.12), (c % 2 == 0) and C.dark or C.secondary, Enum.Material.Fabric, "Block", 1, "Cape")
				if r == CAPE_ROWS then s.tip = dyn(V3(0.06, wd * 0.8, seg * (c % 2 == 0 and 1 or 0.6)), C.secondary, Enum.Material.Fabric, "Wedge", 1, "Cape") end
			end
			col.segs[r] = s
		end
		table.insert(a.cape, col)
	end
	local function chain(body, off, n, link, gem)
		local ch = {body = body, off = off, links = {}, x = newSpring(), z = newSpring(), link = link, phase = rng:NextNumber(0, 6.28)}
		for i = 1, n do ch.links[i] = dyn(V3(0.05, 0.05, link * 1.15), C.trim, metal, "Block", 1, "Chains") end
		ch.gem = dyn(V3(0.13, 0.2, 0.09), gem, neon, "Ball", 0.95, "Chains")
		table.insert(a.chains, ch)
	end
	local w, h, d = torso.Size.X, torso.Size.Y, torso.Size.Z
	local ww, wh, wd = waist.Size.X, waist.Size.Y, waist.Size.Z
	-- front tabard: cloth strip with border, hanging from the belt
	a.tabard = {body = waist, off = V3(0, wh * 0.05, -(wd * 0.5 + 0.36)), segs = {}}
	for i = 1, 4 do
		local wdt = ww * (0.34 - i * 0.015)
		a.tabard.segs[i] = {a = newSpring(0.05),
			p = dyn(V3(wdt, 0.04, 0.4), angel and C.white or C.secondary, Enum.Material.Fabric, "Block", 1, "Cape"),
			l = dyn(V3(0.04, 0.06, 0.4), C.trim, metal, "Block", 1, "Cape"),
			r = dyn(V3(0.04, 0.06, 0.4), C.trim, metal, "Block", 1, "Cape")}
	end
	a.tabard.gem = dyn(V3(0.16, 0.24, 0.08), C.gem, neon, "Ball", 0.95, "Cape")
	for _, side in ipairs({-1, 1}) do
		chain(torso, V3(side * w * 0.36, h * 0.22, -(d * 0.5 + 0.42)), 4, 0.14, C.gem)
		chain(waist, V3(side * ww * 0.45, wh * 0.1, -(wd * 0.5 + 0.34)), 6, 0.15, C.gem)
		chain(waist, V3(side * (ww * 0.5 + 0.2), wh * 0.1, 0), 5, 0.16, C.light)
	end
	-- swag chain across the chest
	local sw = {body = torso, a = V3(-w * 0.36, h * 0.24, -(d * 0.5 + 0.44)), b = V3(w * 0.36, h * 0.24, -(d * 0.5 + 0.44)), links = {}}
	for i = 1, 10 do sw.links[i] = dyn(V3(0.04, 0.04, 0.12), C.trim, metal, "Block", 1, "Chains") end
	a.swag = sw
end

local function updateSecondary(a, dt, scale)
	local t, anim = M.t, Config.WingAnim
	local torso = a.torso
	if not torso or not torso.Parent then return end
	local tcf = torso.CFrame
	local size = torso.Size
	local back = tcf.LookVector * -1
	if Config.Cape then
		local gait = sin(M.gait) * min(M.speed / 16, 1)
		for c, col in ipairs(a.cape) do
			local pos = V3(col.u * col.width, size.Y * 0.42, size.Z * 0.5 + 0.34) * scale
			for r, s in ipairs(col.segs) do
				local q = r / CAPE_ROWS
				local wind = anim and sin(t * 2.1 - r * 0.65 + c * 0.55) * (0.03 + 0.11 * min(abs(M.drag.p), 1)) * q or 0
				local goal = 0.1 + M.drag.p * 0.8 + M.lift.p * 0.75 + wind + gait * 0.1 * q - M.bounce.p * 0.2 * q
				local th = step(s.a, goal, 75 - r * 7, 11 - r * 0.6, dt)
				th = math.clamp(th, 0.07, 1.5) -- never swings into the body
				local sway = step(s.s, M.side.p * 0.45 * q + col.u * 0.22, 60 - r * 5, 9, dt)
				local dir = V3(sin(sway), -cos(th) * cos(sway), sin(th)).Unit
				local nxt = pos + dir * (CAPE_LEN / CAPE_ROWS * scale)
				local mid = (pos + nxt) / 2
				push(s.p, tcf * CFrame.lookAt(mid, nxt, V3(0, 0, 1)))
				if s.tip then push(s.tip, tcf * CFrame.lookAt(nxt, nxt + dir, V3(0, 0, 1))) end
				pos = nxt
			end
		end
	end
	local tb = a.tabard
	if tb and Config.Cape and tb.body.Parent then
		local base = tb.body.CFrame
		local pos = tb.off * scale
		for i, sg in ipairs(tb.segs) do
			local flow = anim and sin(t * 2.3 - i * 0.7) * 0.025 or 0
			local goal = 0.05 + abs(M.drag.p) * 0.3 + abs(sin(M.gait)) * min(M.speed / 16, 1) * 0.35 + M.lift.p * 0.2 + flow
			local th = math.clamp(step(sg.a, goal, 60 - i * 6, 9, dt), 0.03, 1.2) -- swings forward only
			local dir = V3(0, -cos(th), -sin(th))
			local nxt = pos + dir * (0.36 * scale)
			local cf = base * CFrame.lookAt((pos + nxt) / 2, nxt, V3(0, 0, -1))
			local half = sg.p.Size.X / 2
			push(sg.p, cf)
			push(sg.l, cf * CF(-half, 0, 0))
			push(sg.r, cf * CF(half, 0, 0))
			pos = nxt
		end
		push(tb.gem, base * CF(pos - V3(0, 0.1 * scale, 0)))
	end
	if Config.Chains then
		local down = V3(0, -1, 0)
		local yawRight = V3(tcf.RightVector.X, 0, tcf.RightVector.Z)
		yawRight = yawRight.Magnitude > 0.01 and yawRight.Unit or V3(1, 0, 0)
		for _, ch in ipairs(a.chains) do
			local idle = anim and sin(t * 1.8 + ch.phase) * 0.05 or 0
			local x = step(ch.x, M.drag.p * 0.55 + sin(M.gait + ch.phase) * min(M.speed / 16, 1) * 0.25 + M.lift.p * 0.3, 45, 4.5, dt)
			local z = step(ch.z, M.side.p * 0.5 + idle + M.bounce.p * 0.15 * (ch.off.X < 0 and -1 or 1), 45, 4.5, dt)
			local pos = ch.body.CFrame:PointToWorldSpace(ch.off * scale)
			for i, p in ipairs(ch.links) do
				local q = i / #ch.links
				local dir = (down + back * math.clamp(x * q, -0.15, 1.2) + yawRight * math.clamp(z * q, -0.8, 0.8)).Unit
				local nxt = pos + dir * (ch.link * scale)
				push(p, CFrame.lookAt((pos + nxt) / 2, nxt, tcf.LookVector))
				pos = nxt
			end
			push(ch.gem, CF(pos - V3(0, 0.08 * scale, 0)) * tcf.Rotation)
		end
		local sw = a.swag
		if sw then
			local n = #sw.links
			local sag = 0.3 - M.bounce.p * 0.12 + (anim and sin(t * 2) * 0.012 or 0)
			local function at(u)
				local k = 4 * u * (1 - u)
				local p = sw.a:Lerp(sw.b, u) * scale
				return tcf:PointToWorldSpace(p + V3(M.side.p * 0.12 * k, -sag * k * scale, 0))
			end
			for i, p in ipairs(sw.links) do
				local p1, p2 = at((i - 1) / n), at(i / n)
				push(p, CFrame.lookAt((p1 + p2) / 2, p2))
			end
		end
	end
end

local THEMES = {
	FIRE = {holy = false, primary = rgb(70, 24, 14), secondary = rgb(150, 45, 10), dark = rgb(24, 10, 8), trim = rgb(255, 150, 30), light = rgb(255, 110, 20), gem = rgb(255, 200, 60)},
	ICE = {holy = true, primary = rgb(205, 232, 250), secondary = rgb(120, 180, 225), dark = rgb(50, 90, 135), trim = rgb(230, 250, 255), light = rgb(120, 220, 255), gem = rgb(160, 240, 255)},
	STORM = {holy = true, primary = rgb(62, 72, 105), secondary = rgb(95, 110, 150), dark = rgb(25, 30, 48), trim = rgb(185, 200, 235), light = rgb(90, 150, 255), gem = rgb(190, 225, 255)},
	VOID = {holy = false, primary = rgb(20, 10, 38), secondary = rgb(55, 24, 92), dark = rgb(6, 3, 12), trim = rgb(160, 70, 255), light = rgb(255, 80, 220), gem = rgb(190, 110, 255)},
	FEMBOY = {holy = true, primary = rgb(255, 165, 210), secondary = rgb(255, 255, 255), dark = rgb(70, 45, 75), trim = rgb(255, 120, 190), light = rgb(255, 130, 195), gem = rgb(150, 220, 255)},
	NATURE = {holy = true, primary = rgb(75, 112, 62), secondary = rgb(115, 82, 48), dark = rgb(40, 55, 30), trim = rgb(205, 175, 90), light = rgb(130, 240, 110), gem = rgb(255, 140, 190)},
}

-- element ornaments welded on top of the base armor
local function buildCrest(a, mode, C, panel, rod, torso, head)
	if not THEMES[mode] or not torso then return end
	local w, h, d = torso.Size.X, torso.Size.Y, torso.Size.Z
	local neon = Enum.Material.Neon
	for _, side in ipairs({-1, 1}) do
		for i = 1, 6 do
			local base = V3(side * (w * 0.42 + i * 0.09), h * 0.52 - i * 0.05, (i % 3 - 1) * d * 0.3)
			local dir = V3(side * (0.15 + i * 0.12), 1, (i % 2 - 0.5) * 0.5).Unit
			local len = 0.95 - abs(i - 3) * 0.13
			local tip = base + dir * len
			if mode == "FIRE" then
				local bend = base + dir * (len * 0.6) + V3(-side * 0.12, 0, 0)
				rod(torso, base, bend, 0.11, C.light, neon, 0.75)
				rod(torso, bend, tip, 0.05, C.gem, neon, 0.6)
			elseif mode == "ICE" then
				rod(torso, base, tip, 0.14, C.secondary, Enum.Material.Glass, 0.7)
				rod(torso, base, tip + dir * 0.22, 0.05, C.gem, neon, 0.8)
			elseif mode == "STORM" then
				local m = base + dir * (len * 0.5) + V3(side * 0.18, 0, 0)
				rod(torso, base, m, 0.06, C.light, neon)
				rod(torso, m, m + V3(-side * 0.14, 0.05, 0), 0.05, C.gem, neon)
				rod(torso, m + V3(-side * 0.14, 0.05, 0), tip, 0.04, C.light, neon)
			elseif mode == "VOID" then
				panel(torso, tip.X, tip.Y + 0.12, tip.Z, 0.14, 0.36, 0.14, C.secondary, Enum.Material.Glass, nil, i * 0.6, i, side * 0.6, 0.85)
				panel(torso, tip.X, tip.Y + 0.12, tip.Z, 0.07, 0.16, 0.07, C.light, neon, "Ball")
			else
				rod(torso, base, tip, 0.06, C.secondary, Enum.Material.Wood)
				panel(torso, tip.X, tip.Y, tip.Z, 0.22, 0.05, 0.42, i % 2 == 0 and C.primary or C.light, Enum.Material.Grass, "Ball", 0.4, i, side * 0.5)
			end
		end
	end
	if head then -- element sigil floating above the back
		for i = 0, 15 do
			local q, q2 = i / 16 * pi * 2, (i + 1) / 16 * pi * 2
			local function P(x, r) return V3(cos(x) * r, h * 0.35 + sin(x) * r, d * 0.5 + 0.5) end
			rod(torso, P(q, w * 0.62), P(q2, w * 0.62), 0.04, C.light, neon, 0.8)
			if i % 2 == 0 then rod(torso, P(q, w * 0.66), P(q, w * 0.85), 0.035, C.gem, neon, 0.8, true) end
		end
	end
end

local Flight = {active = false, up = false, down = false, vel = V3()}

function Flight.stop()
	if not Flight.active then return end
	Flight.active, Flight.up, Flight.down = false, false, false
	for _, o in ipairs(Flight.objects) do o:Destroy() end
	if Flight.animate then
		if Flight.animate.Parent then Flight.animate.Disabled = Flight.animateWas end
		Flight.animate = nil
	end
	if Flight.hum and Flight.hum.Parent then
		for state, was in pairs(Flight.states) do Flight.hum:SetStateEnabled(state, was) end
	end
	if Flight.root and Flight.root.Parent then -- stand upright again
		local look = Flight.root.CFrame.LookVector
		local flat = V3(look.X, 0, look.Z)
		if flat.Magnitude > 0.05 then
			local pos = Flight.root.Position
			Flight.root.CFrame = CFrame.lookAt(pos, pos + flat.Unit)
		end
		Flight.root.AssemblyAngularVelocity = V3()
	end
	if Flight.root and Flight.root.Parent then
		Flight.root.AssemblyLinearVelocity = V3(Flight.vel.X * 0.3, 0, Flight.vel.Z * 0.3)
	end
end

function Flight.start(root, hum)
	Flight.stop()
	Flight.hum, Flight.dir, Flight.bank = hum, nil, 0
	-- the default Animate script plays the falling animation: switch it off while flying
	local animate = hum.Parent and hum.Parent:FindFirstChild("Animate")
	if animate and Config.Pose then
		Flight.animate, Flight.animateWas = animate, animate.Disabled
		animate.Disabled = true
	end
	-- a steeply tilted humanoid must not "trip" while flying
	Flight.states = {}
	for _, state in ipairs({Enum.HumanoidStateType.FallingDown, Enum.HumanoidStateType.Ragdoll}) do
		Flight.states[state] = hum:GetStateEnabled(state)
		hum:SetStateEnabled(state, false)
	end
	local att = Instance.new("Attachment")
	att.Name = "ADAura_Fly"
	att.Parent = root
	local lv = Instance.new("LinearVelocity")
	lv.Attachment0 = att
	lv.RelativeTo = Enum.ActuatorRelativeTo.World
	lv.ForceLimitsEnabled = true
	lv.MaxForce = 1e6
	lv.VectorVelocity = V3(0, 16, 0)
	lv.Parent = root
	local ao = Instance.new("AlignOrientation")
	ao.Mode = Enum.OrientationAlignmentMode.OneAttachment
	ao.Attachment0 = att
	ao.MaxTorque = 1e6
	ao.Responsiveness = 18
	ao.CFrame = root.CFrame.Rotation
	ao.Parent = root
	Flight.active, Flight.root, Flight.lv, Flight.ao = true, root, lv, ao
	Flight.objects = {lv, ao, att}
	Flight.vel = V3(0, 16, 0)
end

function Flight.update(dt, hum)
	if not Flight.active then return end
	local animator = Config.Pose and hum:FindFirstChildOfClass("Animator")
	if animator then
		for _, playing in ipairs(animator:GetPlayingAnimationTracks()) do playing:Stop(0.15) end
	end
	local typing = UIS:GetFocusedTextBox() ~= nil
	local up = Flight.up or (not typing and UIS:IsKeyDown(Enum.KeyCode.Space))
	local down = Flight.down or (not typing and UIS:IsKeyDown(Enum.KeyCode.LeftControl))
	local move = hum.MoveDirection
	local goal = move * Config.FlySpeed + V3(0, ((up and 1 or 0) - (down and 1 or 0)) * Config.FlySpeed * 0.6, 0)
	if goal.Magnitude < 1 then goal = V3(0, sin(M.t * 2.2) * 1.2, 0) end -- hovering bob
	Flight.vel = Flight.vel:Lerp(goal, 1 - math.exp(-4 * dt))
	Flight.lv.VectorVelocity = Flight.vel
	local look = workspace.CurrentCamera.CFrame.LookVector
	local flat = V3(look.X, 0, look.Z)
	if flat.Magnitude > 0.05 then
		local dir = flat.Unit
		local forward = Flight.vel:Dot(dir)
		local lean = math.clamp((forward - 10) / 40, 0, 1) * 0.6 - math.clamp(-forward / 100, 0, 0.2)
		local last = Flight.dir or dir
		local turn = math.clamp(last:Cross(dir).Y / max(dt, 1 / 240), -3, 3)
		local side = Flight.vel:Dot(V3(-dir.Z, 0, dir.X)) / 60
		Flight.bank = lerp(Flight.bank or 0, math.clamp(turn * 0.2 - side * 0.3, -0.4, 0.4), 1 - math.exp(-5 * dt))
		Flight.dir = dir
		Flight.ao.CFrame = CFrame.lookAt(V3(), dir) * ANG(-lean, 0, 0) * ANG(0, 0, Flight.bank)
	end
end

local function buildOutfit(a, panel, rod, torso, waist, head, findPart)
	local pink, white, dark, blue = rgb(255, 150, 205), rgb(255, 250, 253), rgb(70, 45, 75), rgb(150, 220, 255)
	local soft, neon, cloth = Enum.Material.SmoothPlastic, Enum.Material.Neon, Enum.Material.Fabric
	local function heart(body, x, y, z, sz, color)
		panel(body, x - sz * 0.22, y + sz * 0.14, z, sz * 0.56, sz * 0.56, sz * 0.25, color, neon, "Ball")
		panel(body, x + sz * 0.22, y + sz * 0.14, z, sz * 0.56, sz * 0.56, sz * 0.25, color, neon, "Ball")
		panel(body, x, y - sz * 0.08, z, sz * 0.52, sz * 0.52, sz * 0.2, color, neon, nil, 0, 0, pi / 4)
	end
	local function bow(body, x, y, z, sz, color)
		for _, side in ipairs({-1, 1}) do
			panel(body, x + side * sz * 0.45, y, z, sz * 0.8, sz * 0.48, sz * 0.22, color, soft, "Ball", 0, 0, side * 0.35)
			panel(body, x + side * sz * 0.22, y - sz * 0.48, z, sz * 0.18, sz * 0.7, sz * 0.08, color, soft, nil, 0, 0, side * 0.35)
		end
		panel(body, x, y, z - sz * 0.08, sz * 0.28, sz * 0.32, sz * 0.25, white, soft, "Ball")
	end
	if head then
		local r6 = head.Size.X > 1.5
		local w = r6 and 1.22 or head.Size.X
		for _, side in ipairs({-1, 1}) do
			-- cat ears: rounded tapering layers with a pink inside
			for i = 0, 5 do
				local k = i / 5
				panel(head, side * (w * 0.3 + k * 0.14), w * 0.5 + i * 0.09, 0, 0.42 * (1 - k * 0.82), 0.14, 0.24 * (1 - k * 0.6), white, soft, "Ball", 0, 0, -side * 0.3)
				if i < 4 then panel(head, side * (w * 0.3 + k * 0.14), w * 0.5 + i * 0.09, -0.11 + k * 0.05, 0.24 * (1 - k), 0.12, 0.05, pink, neon, "Ball", 0, 0, -side * 0.3) end
			end
			-- headphones
			panel(head, side * (w * 0.55), 0, 0, 0.22, 0.56, 0.56, pink, soft, "Ball")
			panel(head, side * (w * 0.66), 0, 0, 0.06, 0.3, 0.3, blue, neon, "Ball")
			-- blush
			panel(head, side * w * 0.27, -w * 0.12, -(w * 0.5 + 0.05), 0.2, 0.1, 0.03, rgb(255, 120, 160), neon, "Ball", 0, 0, 0, 0.6)
		end
		for i = -6, 6 do
			local q = i / 6 * 1.45
			panel(head, sin(q) * w * 0.57, cos(q) * w * 0.57, 0.12, 0.2, 0.1, 0.16, white, soft, "Ball", 0, 0, -q)
		end
		bow(head, w * 0.38, w * 0.48, -w * 0.45, 0.34, pink)
	end
	if torso then
		local w, h, d = torso.Size.X, torso.Size.Y, torso.Size.Z
		local f = -(d * 0.5 + 0.1)
		bow(torso, 0, h * 0.34, f, 0.52, pink)
		for i = -5, 5 do panel(torso, i * w * 0.085, h * 0.5, -d * 0.45, 0.17, 0.11, 0.17, i % 2 == 0 and white or pink, cloth, "Ball") end
		heart(torso, -w * 0.26, h * 0.02, f, 0.3, pink)
		heart(torso, w * 0.2, -h * 0.18, f, 0.18, blue)
		bow(torso, 0, h * 0.1, d * 0.5 + 0.12, 0.5, blue)
	end
	if waist then
		local w, h, d = waist.Size.X, waist.Size.Y, waist.Size.Z
		for i = 0, 19 do -- soft ribbon belt
			local q = i / 20 * pi * 2
			panel(waist, sin(q) * w * 0.54, -h * 0.4, cos(q) * d * 0.62, 0.3, 0.14, 0.08, i % 2 == 0 and pink or white, cloth, "Ball", 0, q, 0)
		end
		for i = 1, 14 do -- fluffy curled tail
			local u = i / 14
			local size = 0.3 + sin(u * pi) * 0.3
			panel(waist, sin(u * 3) * 0.35, -h * 0.4 - sin(u * 2.6) * 0.8 + u * u * 1.2, d * 0.55 + u * 1.5, size, size, size, i > 11 and pink or white, cloth, "Ball")
		end
	end
	for _, side in ipairs({"Left", "Right"}) do
		for _, info in ipairs({{"LowerArm", -0.05}, {" Arm", -0.22}, {"LowerLeg", 0}, {" Leg", -0.2}}) do
			local body = findPart({side .. info[1]})
			if body then
				local w, h, d = body.Size.X, body.Size.Y, body.Size.Z
				for i = 0, 3 do -- striped warmers and socks
					panel(body, 0, h * (info[2] + 0.18 - i * 0.16), 0, w + 0.08, h * 0.15, d + 0.08, i % 2 == 0 and pink or white, cloth)
				end
				heart(body, 0, h * (info[2] + 0.28), -(d * 0.5 + 0.09), 0.2, pink)
			end
		end
		local hand = findPart({side .. "Hand"})
		if hand then
			local y = -hand.Size.Y * 0.1
			local z = -(hand.Size.Z * 0.5 + 0.08)
			panel(hand, 0, y, z, 0.3, 0.24, 0.1, pink, soft, "Ball")
			for i = -1, 1 do panel(hand, i * 0.14, y + 0.18, z, 0.12, 0.13, 0.08, pink, soft, "Ball") end
		end
	end
end

local function buildArmor(mode, char)
	local theme = THEMES[mode]
	local angel = mode == "ANGEL"
	if theme then angel = theme.holy end
	local folder = Instance.new("Folder")
	folder.Name = "ADAuraArmor_" .. mode
	folder.Parent = workspace
	local a = {mode = mode, char = char, folder = folder, parts = {}, alpha = 0, age = 0, anim = 0}
	a.root = char:FindFirstChild("HumanoidRootPart")
	armorCurrent = a

	local primary = angel and rgb(244, 247, 255) or rgb(22, 18, 25)
	local secondary = angel and rgb(205, 218, 240) or rgb(55, 18, 31)
	local dark = angel and rgb(135, 151, 179) or rgb(7, 6, 11)
	local trim = angel and rgb(255, 194, 58) or rgb(148, 10, 32)
	local light = angel and rgb(145, 220, 255) or rgb(255, 28, 52)
	local gem = angel and rgb(130, 220, 255) or rgb(255, 25, 54)
	if theme then
		primary, secondary, dark = theme.primary, theme.secondary, theme.dark
		trim, light, gem = theme.trim, theme.light, theme.gem
	end
	a.color = angel and trim or light
	if theme then a.color = light end
	local metal = Enum.Material.Metal
	local smooth = Enum.Material.SmoothPlastic
	local neon = Enum.Material.Neon

	local function panel(body, x, y, z, sx, sy, sz, color, mat, shape, rx, ry, rz, opacity, fine)
		return armorPart(a, body, CF(x, y, z) * ANG(rx or 0, ry or 0, rz or 0),
			V3(max(sx, 0.025), max(sy, 0.025), max(sz, 0.025)), color, mat, shape, opacity, fine)
	end

	local function rod(body, p1, p2, thick, color, mat, opacity, fine)
		local d = p2 - p1
		if d.Magnitude < 0.025 then return end
		local mid = (p1 + p2) * 0.5
		return armorPart(a, body, CFrame.lookAt(mid, p2),
			V3(thick, thick, d.Magnitude), color, mat, "Block", opacity, fine)
	end

	local function findPart(names)
		for _, name in ipairs(names) do
			local found = char:FindFirstChild(name)
			if found and found:IsA("BasePart") then return found end
		end
	end

	local upperTorso = findPart({"UpperTorso", "Torso"})
	local lowerTorso = findPart({"LowerTorso"}) or upperTorso
	local head = findPart({"Head"})

	if mode == "FEMBOY" then
		a.torso, a.head, a.color = upperTorso, head, rgb(255, 130, 195)
		a.cape, a.chains, a.phone = {}, {}, Config.Phone
		buildOutfit(a, panel, rod, upperTorso, lowerTorso, head, findPart)
		return
	end

	if upperTorso then
		local w, h, d = upperTorso.Size.X, upperTorso.Size.Y, upperTorso.Size.Z
		local front = -(d * 0.5 + 0.16)

		-- Main breastplate, layered pectorals and central crest.
		panel(upperTorso, 0, 0, front, w * 0.94, h * 0.78, 0.16, primary, metal, "Ball")
		panel(upperTorso, -w * 0.225, h * 0.13, front - 0.085, w * 0.43, h * 0.37, 0.12, secondary, metal, "Ball", 0, 0, -0.11)
		panel(upperTorso,  w * 0.225, h * 0.13, front - 0.085, w * 0.43, h * 0.37, 0.12, secondary, metal, "Ball", 0, 0, 0.11)
		panel(upperTorso, 0, -h * 0.12, front - 0.105, w * 0.23, h * 0.43, 0.13, dark, metal, "Ball")
		panel(upperTorso, 0, -h * 0.12, front - 0.18, w * 0.075, h * 0.42, 0.045, trim, metal)
		panel(upperTorso, 0, h * 0.40, front - 0.045, w * 0.72, 0.075, 0.07, trim, metal)
		panel(upperTorso, 0, -h * 0.42, front - 0.04, w * 0.68, 0.065, 0.06, trim, metal)

		-- Raised chest seams and engraved-looking linework.
		rod(upperTorso, V3(-w * 0.39, h * 0.27, front - 0.16), V3(-w * 0.08, h * 0.04, front - 0.19), 0.035, trim, metal, 1, true)
		rod(upperTorso, V3(w * 0.39, h * 0.27, front - 0.16), V3(w * 0.08, h * 0.04, front - 0.19), 0.035, trim, metal, 1, true)
		rod(upperTorso, V3(-w * 0.34, -h * 0.20, front - 0.15), V3(-w * 0.08, -h * 0.33, front - 0.18), 0.027, light, neon, 0.9, true)
		rod(upperTorso, V3(w * 0.34, -h * 0.20, front - 0.15), V3(w * 0.08, -h * 0.33, front - 0.18), 0.027, light, neon, 0.9, true)

		-- Additional raised filigree: double borders, segmented ribs and engraved crest lines.
		for _, side in ipairs({-1, 1}) do
			rod(upperTorso, V3(side * w * 0.43, h * 0.30, front - 0.205),
				V3(side * w * 0.29, -h * 0.30, front - 0.205), 0.025, light, neon, 0.82, true)
			rod(upperTorso, V3(side * w * 0.18, h * 0.37, front - 0.20),
				V3(side * w * 0.10, h * 0.22, front - 0.22), 0.022, trim, metal, 1, true)
		end
		for i = 1, 3 do
			local yy = h * (0.30 - i * 0.13)
			panel(upperTorso, 0, yy, front - 0.205, w * (0.32 - i * 0.045), 0.025, 0.025,
				trim, metal, nil, 0, 0, 0, 1, true)
		end

		-- Chest emblem: layered diamond and a luminous core.
		panel(upperTorso, 0, h * 0.10, front - 0.245, 0.34, 0.34, 0.07, trim, metal, "Ball")
		panel(upperTorso, 0, h * 0.10, front - 0.29, 0.235, 0.235, 0.075, dark, smooth, "Ball")
		panel(upperTorso, 0, h * 0.10, front - 0.345, 0.13, 0.13, 0.07, gem, neon, "Ball", 0, 0, 0, 0.95)
		for _, sx in ipairs({-1, 1}) do
			panel(upperTorso, sx * w * 0.39, h * 0.34, front - 0.10, 0.095, 0.095, 0.055, trim, metal, "Ball", 0, 0, 0, 1, true)
			panel(upperTorso, sx * w * 0.39, -h * 0.34, front - 0.10, 0.075, 0.075, 0.05, light, neon, "Ball", 0, 0, 0, 0.8, true)
		end

		-- Shoulder pauldrons, layered rims and small studs.
		for _, side in ipairs({-1, 1}) do
			local x = side * w * 0.50
			panel(upperTorso, x, h * 0.34, 0, w * 0.37, 0.43, d * 0.92, primary, metal, "Ball")
			panel(upperTorso, x, h * 0.34, -d * 0.22, w * 0.29, 0.29, d * 0.64, secondary, metal, "Ball")
			panel(upperTorso, x, h * 0.34, -d * 0.54, 0.10, 0.10, 0.06, trim, metal, "Ball", 0, 0, 0, 1, true)
			rod(upperTorso,
				V3(x - side * w * 0.12, h * 0.48, -d * 0.40),
				V3(x + side * w * 0.12, h * 0.48, -d * 0.40),
				0.035, trim, metal, 1, true)
			if not angel then
				panel(upperTorso, x + side * w * 0.18, h * 0.46, -d * 0.08, 0.18, 0.30, 0.20, dark, metal, "Wedge", 0, 0, side * -0.55)
				panel(upperTorso, x + side * w * 0.30, h * 0.31, -d * 0.03, 0.14, 0.24, 0.16, trim, neon, "Wedge", 0, 0, side * -0.65, 0.9)
			else
				panel(upperTorso, x + side * w * 0.15, h * 0.49, -d * 0.06, 0.13, 0.18, 0.09, light, neon, "Ball", 0, 0, 0, 0.85, true)
			end
		end

		-- Back plate and collar segments.
		panel(upperTorso, 0, 0, d * 0.5 + 0.045, w * 0.76, h * 0.70, 0.12, dark, metal, "Ball")
		panel(upperTorso, 0, h * 0.48, 0, w * 0.64, 0.14, d * 0.85, trim, metal)
		panel(upperTorso, 0, h * 0.48, -d * 0.42, w * 0.45, 0.12, 0.08, primary, metal)
	end

	if lowerTorso then
		local w, h, d = lowerTorso.Size.X, lowerTorso.Size.Y, lowerTorso.Size.Z
		local front = -(d * 0.5 + 0.14)
		-- Waist guard and belt.
		panel(lowerTorso, 0, h * 0.20, front, w * 0.98, 0.20, 0.16, dark, metal, "Ball")
		panel(lowerTorso, 0, h * 0.20, front - 0.09, w * 0.92, 0.105, 0.075, trim, metal)
		panel(lowerTorso, 0, h * 0.20, front - 0.145, 0.30, 0.26, 0.10, primary, metal, "Ball")
		panel(lowerTorso, 0, h * 0.20, front - 0.22, 0.13, 0.13, 0.06, gem, neon, "Ball", 0, 0, 0, 0.95)
		for _, side in ipairs({-1, 1}) do
			panel(lowerTorso, side * w * 0.36, h * 0.20, front - 0.13, 0.12, 0.12, 0.06, light, neon, "Ball", 0, 0, 0, 0.85, true)
		end

		-- Three layered tassets over the hips.
		for _, side in ipairs({-1, 0, 1}) do
			local x = side * w * 0.29
			local width = side == 0 and w * 0.34 or w * 0.28
			panel(lowerTorso, x, -h * 0.42, front - 0.05, width, 0.42, 0.14, primary, metal, "Ball", 0, 0, side * -0.10)
			panel(lowerTorso, x, -h * 0.46, front - 0.13, width * 0.70, 0.25, 0.07, secondary, metal, "Ball", 0, 0, side * -0.10)
			panel(lowerTorso, x, -h * 0.37, front - 0.19, 0.045, 0.27, 0.035, trim, metal, nil, 0, 0, side * -0.10, 1, true)
			if not angel and side ~= 0 then
				panel(lowerTorso, x + side * width * 0.34, -h * 0.34, front - 0.08, 0.11, 0.22, 0.12, trim, neon, "Wedge", 0, 0, side * -0.35, 0.9)
			end
		end
		-- Belt rivets and tiny luminous runes.
		for i = -2, 2 do
			panel(lowerTorso, i * w * 0.16, h * 0.20, front - 0.19,
				0.065, 0.065, 0.045, light, neon, "Ball", 0, 0, 0, 0.88, true)
		end
		-- Side hip guards.
		for _, side in ipairs({-1, 1}) do
			panel(lowerTorso, side * w * 0.49, -h * 0.18, 0, 0.22, 0.42, d * 0.90, secondary, metal, "Ball", 0, side * 0.14, side * -0.08)
			panel(lowerTorso, side * w * 0.50, -h * 0.18, -d * 0.42, 0.09, 0.22, 0.06, trim, metal, "Ball", 0, 0, 0, 1, true)
		end
	end

	-- Limb armor helpers: each segment receives a fitted front plate, raised rails and cuffs.
	local function limbSet(body, isLeg)
		if not body then return end
		local w, h, d = body.Size.X, body.Size.Y, body.Size.Z
		local front = -(d * 0.5 + 0.13)
		local plateW = w * (isLeg and 0.78 or 0.76)
		local plateH = h * 0.72
		panel(body, 0, 0, front, plateW, plateH, 0.13, primary, metal, "Ball")
		panel(body, 0, 0, front - 0.085, plateW * 0.72, plateH * 0.70, 0.075, secondary, metal, "Ball")
		panel(body, 0, 0, front - 0.135, plateW * 0.10, plateH * 0.75, 0.045, trim, metal)
		for _, side in ipairs({-1, 1}) do
			panel(body, side * plateW * 0.38, 0, front - 0.11, 0.055, plateH * 0.78, 0.045, light, neon, nil, 0, 0, 0, 0.8, true)
			panel(body, side * w * 0.34, h * 0.32, front - 0.08, 0.075, 0.075, 0.05, trim, metal, "Ball", 0, 0, 0, 1, true)
			panel(body, side * w * 0.34, -h * 0.32, front - 0.08, 0.075, 0.075, 0.05, trim, metal, "Ball", 0, 0, 0, 1, true)
		end
		-- Fine diagonal engravings and paired edge rails.
		for _, side in ipairs({-1, 1}) do
			rod(body, V3(side * plateW * 0.34, h * 0.22, front - 0.17),
				V3(side * plateW * 0.12, -h * 0.20, front - 0.18),
				0.022, trim, metal, 1, true)
		end
		-- Overlapping top and bottom cuffs.
		panel(body, 0, h * 0.39, front - 0.02, w * 0.92, 0.12, d * 0.78, trim, metal, "Ball")
		panel(body, 0, -h * 0.39, front - 0.02, w * 0.90, 0.12, d * 0.78, dark, metal, "Ball")
		panel(body, 0, -h * 0.39, front - 0.09, w * 0.68, 0.055, 0.05, light, neon, nil, 0, 0, 0, 0.85, true)

		if not angel then
			for _, side in ipairs({-1, 1}) do
				panel(body, side * w * 0.42, h * 0.18, front - 0.015, 0.12, 0.24, 0.14, dark, metal, "Wedge", 0, 0, side * -0.55)
			end
		else
			panel(body, 0, h * 0.12, front - 0.18, w * 0.16, h * 0.22, 0.035, light, neon, "Ball", 0, 0, 0, 0.78, true)
		end
	end

	for _, sideName in ipairs({"Left", "Right"}) do
		local upperArm = findPart({sideName .. "UpperArm", sideName .. " Arm"})
		local lowerArm = findPart({sideName .. "LowerArm"})
		local hand = findPart({sideName .. "Hand"})
		if upperArm then limbSet(upperArm, false) end
		if lowerArm then limbSet(lowerArm, false) end
		if hand then
			local w, h, d = hand.Size.X, hand.Size.Y, hand.Size.Z
			panel(hand, 0, 0, -(d * 0.5 + 0.045), w * 0.86, h * 0.72, 0.10, dark, metal, "Ball")
			panel(hand, 0, 0, -(d * 0.5 + 0.11), w * 0.60, h * 0.55, 0.055, primary, metal, "Ball")
			panel(hand, 0, h * 0.34, -(d * 0.5 + 0.13), w * 0.42, 0.055, 0.04, trim, metal, nil, 0, 0, 0, 1, true)
		elseif upperArm and not lowerArm then
			-- R6 forearm guard offset on the lower half of the full arm.
			local w, h, d = upperArm.Size.X, upperArm.Size.Y, upperArm.Size.Z
			local y = -h * 0.28
			panel(upperArm, 0, y, -(d * 0.5 + 0.13), w * 0.88, h * 0.30, 0.13, dark, metal, "Ball")
			panel(upperArm, 0, y, -(d * 0.5 + 0.21), w * 0.65, h * 0.22, 0.065, trim, metal, "Ball")
		end

		local upperLeg = findPart({sideName .. "UpperLeg", sideName .. " Leg"})
		local lowerLeg = findPart({sideName .. "LowerLeg"})
		local foot = findPart({sideName .. "Foot"})
		if upperLeg then limbSet(upperLeg, true) end
		if lowerLeg then limbSet(lowerLeg, true) end
		if foot then
			local w, h, d = foot.Size.X, foot.Size.Y, foot.Size.Z
			panel(foot, 0, 0, -(d * 0.35 + 0.035), w * 0.88, h * 0.66, d * 0.56, primary, metal, "Ball")
			panel(foot, 0, h * 0.28, -(d * 0.42 + 0.07), w * 0.62, 0.07, d * 0.35, trim, metal, "Ball")
		elseif upperLeg and not lowerLeg then
			-- R6 shin plate on the lower portion of each full leg.
			local w, h, d = upperLeg.Size.X, upperLeg.Size.Y, upperLeg.Size.Z
			local y = -h * 0.27
			panel(upperLeg, 0, y, -(d * 0.5 + 0.13), w * 0.88, h * 0.31, 0.14, dark, metal, "Ball")
			panel(upperLeg, 0, y, -(d * 0.5 + 0.21), w * 0.64, h * 0.23, 0.065, trim, metal, "Ball")
		end
	end

	-- Knee crests on R15, or centered lower-leg ornaments on R6.
	for _, sideName in ipairs({"Left", "Right"}) do
		local knee = findPart({sideName .. "LowerLeg", sideName .. " Leg"})
		if knee then
			local w, h, d = knee.Size.X, knee.Size.Y, knee.Size.Z
			panel(knee, 0, h * 0.30, -(d * 0.5 + 0.19), w * 0.56, 0.25, 0.12, primary, metal, "Ball")
			panel(knee, 0, h * 0.30, -(d * 0.5 + 0.26), 0.15, 0.15, 0.07, gem, neon, "Ball", 0, 0, 0, 0.95)
			if not angel then
				for _, side in ipairs({-1, 1}) do
					panel(knee, side * w * 0.34, h * 0.30, -(d * 0.5 + 0.12), 0.10, 0.22, 0.11, trim, neon, "Wedge", 0, 0, side * -0.6, 0.9)
				end
			end
		end
	end

	local colors = {primary = primary, secondary = secondary, dark = dark, trim = trim, light = light, gem = gem,
		white = theme and theme.primary or rgb(248, 249, 255)}
	a.torso, a.head = upperTorso, head
	buildArmorExtras(a, angel, colors, panel, rod, findPart, upperTorso, lowerTorso, head)
	a.phone = Config.Phone
	if not Config.Phone then buildCraft(a, angel, colors, panel, rod, findPart, upperTorso, lowerTorso) end
	if not Config.Phone then buildFiligree(a, angel, colors, panel, findPart, upperTorso, lowerTorso) end
	buildSecondary(a, angel, colors, upperTorso, lowerTorso)
	buildCrest(a, mode, colors, panel, rod, upperTorso, head)
	if not Config.Phone then buildShards(a, colors, panel, rod, upperTorso) end

	-- Small helmet-like brow crest and side guards; face remains unobstructed.
	if head then
		local r6 = head.Size.X > 1.5 -- R6 Head is 2x1x1, the visible mesh is narrower
		local w, h, d = r6 and 1.22 or head.Size.X, r6 and 1.22 or head.Size.Y, r6 and 1.22 or head.Size.Z
		local front = -(d * 0.5 + 0.045)
		panel(head, 0, h * 0.43, front, w * 0.78, 0.15, 0.12, primary, metal, "Ball")
		panel(head, 0, h * 0.43, front - 0.08, w * 0.44, 0.065, 0.055, trim, metal, nil, 0, 0, 0, 1, true)
		for _, side in ipairs({-1, 1}) do
			panel(head, side * w * 0.43, 0.02, 0, 0.12, h * 0.55, d * 0.58, secondary, metal, "Ball")
			if not angel then
				panel(head, side * w * 0.43, h * 0.38, 0, 0.12, 0.25, 0.12, trim, metal, "Wedge", 0, 0, side * -0.5)
			else
				panel(head, side * w * 0.42, h * 0.38, front - 0.04, 0.07, 0.07, 0.04, light, neon, "Ball", 0, 0, 0, 0.8, true)
			end
		end
		panel(head, 0, h * 0.53, front - 0.03, 0.12, 0.10, 0.07, gem, neon, "Ball", 0, 0, 0, 0.9, true)
	end
end

-- welded pieces follow Roblox animations with no per-frame cost
local function weldTo(rec, c0)
	if rec.weld then
		rec.weld.C0 = c0
		return
	end
	local weld = Instance.new("Weld")
	weld.Part0, weld.Part1, weld.C0 = rec.body, rec.p, c0
	rec.p.CFrame = rec.body.CFrame * c0
	rec.p.Anchored = false -- before parenting: an anchored piece would anchor the whole character
	weld.Parent = rec.p
	rec.weld = weld
end

local function release(rec) -- order matters: break the joint first, only then anchor
	if rec.weld then rec.weld:Destroy() rec.weld = nil end
	rec.p.Anchored = true
end

local breakRay = RaycastParams.new()
breakRay.FilterType = Enum.RaycastFilterType.Exclude

local function shatterArmor(a, power)
	if not a or a.fading or a.broken or a.anim < 1.4 or not a.torso or not a.torso.Parent then return end
	local center = a.torso.Position
	breakRay.FilterDescendantsInstances = {a.char, a.folder, FX.folder}
	local hit = workspace:Raycast(center, V3(0, -40, 0), breakRay)
	a.broken = {t = 0, floor = hit and hit.Position.Y or center.Y - 3}
	local flying = 0
	for _, rec in ipairs(a.parts) do
		if not rec.dyn and rec.off and rec.p.Parent and rec.body.Parent then
			local chosen = rng:NextNumber() < power
			if chosen and flying < (Config.Phone and 130 or 380) then
				flying = flying + 1
				local cf = rec.body.CFrame * rec.off
				release(rec)
				local out = cf.Position - center
				out = out.Magnitude > 0.05 and out.Unit or V3(0, 1, 0)
				rec.debris = {
					cf = cf,
					v = out * rng:NextNumber(5, 16) * power + V3(0, rng:NextNumber(6, 18) * power, 0),
					w = V3(rng:NextNumber(-9, 9), rng:NextNumber(-9, 9), rng:NextNumber(-9, 9)),
				}
			elseif power >= 0.9 then
				rec.hidden = true
			end
		end
	end
	local angel = a.mode == "ANGEL"
	local theme = THEMES[a.mode]
	local hot = a.color
	local cold = theme and theme.gem or angel and rgb(150, 215, 255) or rgb(140, 0, 35)
	local plate = theme and theme.primary or angel and rgb(235, 240, 250) or rgb(30, 24, 32)
	local ground = V3(center.X, a.broken.floor + 0.08, center.Z)
	FX.flash(center, hot, 6 * power)
	FX.shards(center, a.broken.floor, hot, plate, math.floor((30 + 60 * power) * (Config.Phone and 0.35 or 1)))
	FX.streaks(center, hot, math.floor(14 + 16 * power))
	FX.cracks(ground, hot, 3 + 5 * power)
	FX.shockwave(ground + V3(0, 0.25, 0), cold, 14 * power, 1)
	FX.pillar(ground, cold, 0.55)
	FX.shake(a.char:FindFirstChildOfClass("Humanoid"), power)
	a.broken.dust = 16
	for _, rec in ipairs(a.parts) do -- red-hot edges that cool while the pieces fly
		if rec.debris and rng:NextNumber() < 0.3 then
			rec.debris.color = rec.p.Color
			rec.p.Color = hot
		end
	end
	FX.burst(center, cold, 40, SPARK, 0.6, 14)
	FX.burst(center, hot, 70, SPARK, 0.4, 24)
	FX.burst(center, rgb(120, 115, 110), 20, SMOKE, 2.2, 8)
	FX.shockwave(V3(center.X, a.broken.floor + 0.1, center.Z), a.mode == "ANGEL" and rgb(255, 225, 150) or rgb(255, 30, 40), 9 * power, 0.6)
end

-- pieces fall, bounce, rest on the floor, then fly back and weld on again
local function updateDebris(a, dt)
	local B = a.broken
	if not B then return end
	B.t = B.t + dt
	local gravity = V3(0, -(workspace.Gravity or 196.2) * 0.45, 0)
	if B.t >= 2.4 then -- magnetic pull: every piece accelerates back to its place
		if not B.called then
			B.called = true
			local pieces = {}
			local c = a.torso.Position
			for _, rec in ipairs(a.parts) do
				if rec.hidden and rec.weld then -- vanished pieces also come back from the floor
					release(rec)
					local q, r = rng:NextNumber(0, pi * 2), rng:NextNumber(2, 8)
					rec.debris = {cf = CF(c.X + cos(q) * r, B.floor + 0.1, c.Z + sin(q) * r)}
					rec.hidden = nil
				end
				local d = rec.debris
				if d then
					d.from, d.delay = d.cf, rng:NextNumber(0, 0.5)
					if d.color then rec.p.Color = d.color end
					table.insert(pieces, rec)
				end
			end
			FX.tethers(a.torso, pieces, a.color, 1.1)
			FX.shockwave(V3(c.X, B.floor + 0.1, c.Z), a.color, 8, 0.8)
		end
		local left = 0
		for _, rec in ipairs(a.parts) do
			local d = rec.debris
			if d and rec.p.Parent and rec.body.Parent then
				local x = math.clamp((B.t - 2.4 - d.delay) / 0.65, 0, 1)
				if x >= 1 then
					rec.debris = nil
					weldTo(rec, rec.off)
				else
					left = left + 1
					local k = x * x * x
					local cf = d.from:Lerp(rec.body.CFrame * rec.off, k)
					d.cf = CF(cf.Position + V3(0, sin(x * pi) * 1.6, 0)) * cf.Rotation
					push(rec.p, d.cf)
				end
			end
		end
		if left == 0 then
			a.broken = nil
			FX.flash(a.torso.Position, a.color, 4)
			FX.streaks(a.torso.Position, a.color, 22)
		end
		return
	end
	for _, rec in ipairs(a.parts) do
		local d = rec.debris
		if d and rec.p.Parent and rec.body.Parent and not d.rest then
			d.v = d.v + gravity * dt
			local pos = d.cf.Position + d.v * dt
			if pos.Y < B.floor + 0.08 then
				pos = V3(pos.X, B.floor + 0.08, pos.Z)
				d.v = V3(d.v.X * 0.55, -d.v.Y * 0.3, d.v.Z * 0.55)
				d.w = d.w * 0.5
				if B.dust > 0 and d.v.Magnitude > 3 then -- impact sparks for the first bounces
					B.dust = B.dust - 1
					FX.burst(pos, a.color, 6, SPARK, 0.18, 8)
					FX.burst(pos, rgb(130, 120, 110), 3, SMOKE, 0.9, 3)
				end
				if d.v.Magnitude < 2 then d.rest = true end
			end
			d.cf = CF(pos) * d.cf.Rotation * ANG(d.w.X * dt, d.w.Y * dt, d.w.Z * dt)
			if d.color then rec.p.Color = d.color:Lerp(rec.p.Color, max(1 - dt * 2.5, 0)) end
			push(rec.p, d.cf)
		end
	end
end

local function updateArmor(a, dt)
	a.age = a.age + dt
	updateDebris(a, dt)
	if a.anim == 0 and not a.fading and a.root then
		FX.pillar(a.root.Position - V3(0, 2.8, 0), a.color, 0.8)
	end
	if a.fading then -- the set flies back into the sky
		a.anim = max(min(a.anim, 0.75) - dt * 1.1, 0)
		a.landed = false
	else
		a.anim = min(a.anim + dt, 1.4)
	end
	local x = math.clamp(a.anim / 0.75, 0, 1)
	a.height = 60 * (1 - x * x) -- accelerating fall
	if not a.fading and not a.landed and x >= 1 and a.root and a.torso then
		a.landed = true
		local ground = a.root.Position - V3(0, 2.8, 0)
		FX.flash(a.torso.Position, a.color, 5)
		FX.shockwave(ground, a.color, 11, 0.7)
		FX.cracks(ground, a.color, 5)
		FX.streaks(a.torso.Position, a.color, 20)
		FX.burst(ground, rgb(140, 130, 120), 30, SMOKE, 2.4, 12)
		FX.shake(a.char:FindFirstChildOfClass("Humanoid"), 0.8)
	end
	if a.fading then
		a.alpha = max(a.alpha - dt * 1.2, 0)
	else
		a.alpha = min(a.alpha + dt * 2.2, 1)
	end
	if a.burst and not a.burstDone then
		a.burstDone = true
		if Config.Particles and Config.Amount > 0 then a.burst:Emit(math.floor(28 * min(Config.Amount, 2))) end
	end
	for _, rec in ipairs(a.parts) do
		if rec.p.Parent and rec.body and rec.body.Parent then
			local scale = Config.ArmorSize
			if rec.lastScale ~= scale then
				rec.p.Size = rec.size * scale
				rec.lastScale = scale
				if not rec.dyn then
					-- offsets never shrink below 1 so small scales do not sink into the body
					rec.off = CF(rec.offsetPos * max(scale, 1)) * rec.offsetRot
					rec.dirty = true
				end
			end
			if not rec.dyn and not rec.debris then
				if a.height > 0.01 then
					local up = rec.body.CFrame:VectorToObjectSpace(V3(0, a.height, 0))
					weldTo(rec, CF(up) * rec.off)
					rec.dirty = true
				elseif rec.dirty then
					weldTo(rec, rec.off)
					rec.dirty = false
				end
			end
			local visible = rec.opacity * a.alpha
			if not rec.dyn then
				visible = rec.opacity * (a.fading and a.alpha or min(a.anim * 6, 1))
				if rec.hidden then visible = 0 end
			end
			if rec.fine and not Config.ArmorDetails then visible = 0 end
			if rec.kind and not Config[rec.kind] then visible = 0 end
			if rec.dyn and not a.landed and not a.fading then visible = 0 end
			if rec.pulse then visible = visible * (0.75 + 0.25 * sin(a.age * 4 + rec.pulse)) end
			if rec.body == a.head then -- hide helmet in first person together with the head
				rec.p.LocalTransparencyModifier = a.head.LocalTransparencyModifier
			end
			local transparency = 1 - math.clamp(visible, 0, 1)
			if abs(transparency - rec.lastTransparency) > 0.004 then
				rec.p.Transparency = transparency
				rec.lastTransparency = transparency
			end
			if rec.neon and rec.lastGlow ~= Config.ArmorGlow then
				rec.lastGlow = Config.ArmorGlow
				rec.p.Material = Config.ArmorGlow and Enum.Material.Neon or Enum.Material.SmoothPlastic
			end
		end
	end
	updateSecondary(a, dt, Config.ArmorSize)
end


local ELEMENTS, ELEMENT_ORDER, buildElement
local AURA_COLORS = {ANGEL = {rgb(255, 205, 80), rgb(150, 215, 255)}, DEMON = {rgb(255, 25, 45), rgb(110, 0, 30)}}
local function transitionFX(mode, hum, root)
	local c = AURA_COLORS[mode] or (ELEMENTS[mode] and {ELEMENTS[mode].main, ELEMENTS[mode].second})
	if not c then return end
	local feet = hum.RigType == Enum.HumanoidRigType.R15 and (hum.HipHeight + root.Size.Y / 2) or 3
	local floor = root.Position - V3(0, feet - 0.15, 0)
	FX.shockwave(floor, c[1], 10, 0.8)
	FX.shockwave(floor + V3(0, 0.2, 0), c[2], 6, 1.1)
	FX.pillar(floor, c[1], 0.9)
	FX.spiral(root, c[1], c[2], 1.4)
	FX.burst(root.Position, c[2], 50, SPARK, 0.35, 18)
end

local function buildAura(mode, char, hum, root, torso, head)
	local angel = mode == "ANGEL"
	local folder = Instance.new("Folder")
	folder.Name = "ADAura_" .. mode
	folder.Parent = workspace
	current = {
		mode = mode, phone = Config.Phone, char = char, hum = hum, root = root, torso = torso, head = head, folder = folder,
		parts = {}, objects = {}, emitters = {}, alpha = 0, age = 0, t = 0, phase = 0,
		spread = 0, lift = 0, sweep = 0, amp = 0.2,
		sp = {spread = newSpring(), lift = newSpring(), sweep = newSpring(0.38), amp = newSpring(0.17)},
	}
	if ELEMENTS[mode] then -- ELEMENTS is assigned below, before the first build
		buildElement(current, mode)
		return
	end
	if angel then
		current.feathered = true
		local first = #current.parts + 1
		buildFeatherWings(current)
		for i = first, #current.parts do current.parts[i].wing = true end
		buildHalo(current)
	else
		local first = #current.parts + 1
		buildBatWings(current)
		for i = first, #current.parts do current.parts[i].wing = true end
		buildHorns(current)
	end
	buildGround(current, angel)
	buildExtras(current, angel)
	local firstDetail = #current.parts + 1
	if not Config.Phone then buildWingDetail(current, angel) end
	for i = firstDetail, #current.parts do current.parts[i].wing = true end
	buildTrails(current, angel)
end

local function animateWings(a, dt)
	local hum, root, torso = a.hum, a.root, a.torso
	local t = a.t
	local s = Config.WingSize
	-- movement state
	local vel = root.AssemblyLinearVelocity
	local speed = Vector3.new(vel.X, 0, vel.Z).Magnitude
	local air = hum.FloorMaterial == Enum.Material.Air
	local moving = speed > 1
	local spread, lift, sweep, amp, freq = 0, 0, 0.38, 0.17, 1.6
	if moving then sweep, amp, freq = 0.72, 0.22, 3.6 end
	if air and vel.Y > 2 then spread, lift, sweep, amp, freq = 1, 0.12, 0.15, 0.3, 4
	elseif air and vel.Y < -2 then spread, lift, sweep, amp, freq = 0.7, 0.42, 0.3, 0.08, 6 end
	if moving and speed > 18 and not air then sweep, amp, freq = 0.9, 0.2, 4.6 end
	if a.flying then -- strong flaps to climb, glide at speed, soft beat while hovering
		local climbing, fast = vel.Y > 6, speed > 35
		spread, lift = 1, climbing and 0.25 or 0.05
		sweep = 0.1 + min(speed / 90, 0.7)
		amp = climbing and 0.6 or fast and 0.2 or 0.42 -- wide, unhurried strokes
		freq = climbing and 4.2 or fast and 1.8 or 2.4
	end
	a.spread = step(a.sp.spread, spread, 55, 12, dt)
	a.lift = step(a.sp.lift, lift, 45, 10, dt) + M.bounce.p * 0.12
	a.sweep = step(a.sp.sweep, sweep, 40, 10, dt)
	a.amp = max(step(a.sp.amp, amp, 40, 12, dt), 0)
	if Config.WingAnim then a.phase = a.phase + dt * freq * Config.Speed end

	-- wings
	local tcf = torso.CFrame
	local pivots, pose = {}, {}
	local intro = 1 - (1 - min(a.age / 0.9, 1)) ^ 3
	for _, side in ipairs({1, -1}) do
		local ph = a.phase + (side == -1 and 0.22 or 0)
		local flap = Config.WingAnim and sin(ph) or 0
		local fold = Config.WingAnim and (0.5 + 0.5 * sin(t * 0.7 + side * 0.25)) * (1 - a.spread) or 0.25
		local yaw = a.sweep + flap * a.amp + (1 - intro) * 1.1
		local roll = a.lift + flap * a.amp * 0.45 + sin(t * 1.1 + side) * (Config.WingAnim and 0.035 or 0)
		pivots[side] = tcf * CF(side * 0.3, 0.3, torso.Size.Z / 2 + 0.22) * ANG(0, -side * yaw, 0) * ANG(0, 0, side * roll)
		local lag = Config.WingAnim and sin(ph - 0.8) or 0
		pose[side] = {
			e = -0.28 * fold + lag * a.amp * 0.3 + a.spread * 0.08 - (1 - intro) * 0.5,
			w = -0.42 * fold + lag * a.amp * 0.45 + a.spread * 0.12 - (1 - intro) * 0.8,
		}
	end
	if a.feathered then
		updateFeatherWings(a, pivots, pose, s, t)
	else
		updateBatWings(a, pivots, pose, s, t)
	end
	updateTrails(a, pivots, pose, s)
end

local rayParams = RaycastParams.new()
rayParams.FilterType = Enum.RaycastFilterType.Exclude

---------------------------------------------------------------- ELEMENTAL AURAS
local function finishAura(a, t)
	local head = a.head
	-- lights, glow, particles
	local pulse = 0.85 + sin(t * 3) * 0.15
	a.light.Brightness = Config.Glow and 1.6 * Config.Intensity * pulse * a.alpha or 0
	if a.billboard then
		a.billboard.Enabled = Config.Glow
		a.billboard.Size = UDim2.fromScale(10 * Config.WingSize, 10 * Config.WingSize)
	 end
	local gt = 1 - min(0.045 * Config.Intensity * pulse, 0.2) * a.alpha
	for _, f in ipairs(a.glowFrames or {}) do f.BackgroundTransparency = gt end

	local on = Config.Particles and a.alpha > 0.6 and targetMode == a.mode
	for _, r in ipairs(a.emitters) do
		r.e.Enabled = on and (Config.Horns or r.e.Parent.Parent ~= head)
		r.e.Rate = r.rate * Config.Amount * Config.Intensity * (Config.Phone and 0.5 or 1)
		r.e.TimeScale = math.clamp(Config.Speed, 0, 1)
		if not Config.Particles and r.had ~= false then r.e:Clear() end
		r.had = Config.Particles
	end

	-- transparency / material
	local boost = math.clamp(Config.Intensity, 0.3, 2)
	for _, rec in ipairs(a.parts) do
		local vis = (1 - rec.base) * a.alpha * rec.fx
		if rec.neon then
			vis = min(vis * (0.5 + boost * 0.5), 1)
			if rec.pulse then vis = vis * pulse end
		end
		if rec.group and not Config[rec.group] then vis = 0 end
		if rec.wing and not Config.Wings then vis = 0 end
		local tr = 1 - vis
		if abs(tr - rec.last) > 0.005 then
			rec.p.Transparency = tr
			rec.last = tr
		end
		if rec.neon and rec.glow ~= Config.Glow then
			rec.glow = Config.Glow
			rec.p.Material = Config.Glow and Enum.Material.Neon or Enum.Material.SmoothPlastic
		end
	end
end

ELEMENTS = {
	FIRE = {main = rgb(255, 110, 20), second = rgb(255, 210, 60)},
	ICE = {main = rgb(140, 215, 255), second = rgb(235, 250, 255)},
	STORM = {main = rgb(90, 140, 255), second = rgb(220, 235, 255)},
	VOID = {main = rgb(150, 50, 255), second = rgb(255, 90, 220)},
	NATURE = {main = rgb(70, 200, 80), second = rgb(255, 150, 190)},
	FEMBOY = {main = rgb(255, 130, 195), second = rgb(150, 220, 255)},
}
ELEMENT_ORDER = {"FIRE", "ICE", "STORM", "VOID", "NATURE", "FEMBOY"}

local WING_STYLE = {
	FIRE = {feathered = true, len = 1.15, width = 0.72, mat = Enum.Material.Neon, a = rgb(255, 95, 15), b = rgb(255, 205, 55), c = rgb(150, 30, 5)},
	ICE = {feathered = true, len = 1.05, width = 0.6, mat = Enum.Material.Glass, crystal = true, a = rgb(175, 225, 255), b = rgb(235, 250, 255), c = rgb(90, 160, 220)},
	STORM = {feathered = false, mat = Enum.Material.Slate, a = rgb(48, 58, 92), b = rgb(130, 190, 255), c = rgb(24, 28, 50)},
	VOID = {feathered = false, mat = Enum.Material.Glass, a = rgb(48, 16, 90), b = rgb(235, 80, 255), c = rgb(10, 3, 22)},
	NATURE = {feathered = true, len = 0.95, width = 1.35, mat = Enum.Material.Grass, a = rgb(70, 155, 60), b = rgb(175, 240, 110), c = rgb(105, 76, 44)},
}

local function addElementWings(a, mode)
	local S = WING_STYLE[mode]
	local first = #a.parts + 1
	a.feathered = S.feathered
	if S.feathered then
		buildFeatherWings(a)
		for _, wing in ipairs(a.wings) do
			for _, f in ipairs(wing.feathers) do
				f.len, f.w = f.len * S.len, f.w * S.width
				if S.crystal then
					local mesh = f.main:FindFirstChildOfClass("SpecialMesh")
					if mesh then mesh:Destroy() end
				end
			end
		end
	else
		buildBatWings(a)
	end
	if not Config.Phone then buildWingDetail(a, S.feathered) end
	for i = first, #a.parts do
		local rec = a.parts[i]
		if rec.neon then
			rec.p.Color = S.b
		else
			rec.p.Color = i % 4 == 0 and S.c or S.a
			rec.p.Material = S.mat
			rec.neon = S.mat == Enum.Material.Neon
		end
	end
	for i = first, #a.parts do a.parts[i].wing = true end
	buildTrails(a, S.feathered)
	for _, side in ipairs({1, -1}) do
		a.trails[side].trail.Color = ColorSequence.new(S.b, S.a)
	end
end

local function runeRing(a, color)
	for i = 1, 16 do
		local q = i / 16 * pi * 2
		local base = ANG(0, q, 0) * CF(0, 0, -4.75)
		local prev = V3(rng:NextNumber(-0.2, 0.2), 0, rng:NextNumber(-0.28, 0.28))
		for _ = 1, 3 do
			local nxt = V3(rng:NextNumber(-0.2, 0.2), 0, rng:NextNumber(-0.28, 0.28))
			line(a, a.ground, base:PointToWorldSpace(prev), base:PointToWorldSpace(nxt), 0.045, color, Enum.Material.Neon, 0.1, "Ground")
			prev = nxt
		end
	end
end

function buildElement(a, mode)
	local E = ELEMENTS[mode]
	local N, ball = Enum.Material.Neon, Enum.MeshType.Sphere
	local c1, c2 = E.main, E.second
	a.element = mode
	a.ground, a.orbit, a.extra = {}, {}, {}
	a.body = volume(a, V3(5, 5.5, 4))
	a.low = volume(a, V3(7, 0.4, 7))
	ring(a, a.ground, 4, 36, 0.09, c1, N, 0.15, "Ground")
	ring(a, a.ground, 2.6, 28, 0.05, c2, N, 0.3, "Ground")
	for i = 0, 5 do
		local function P(k) local q = k / 6 * pi * 2 return V3(cos(q) * 3.3, 0, sin(q) * 3.3) end
		line(a, a.ground, P(i), P(i + 2), 0.05, c2, N, 0.35, "Ground")
	end
	local function particles(parent, rate, color, size, speed, accel, tex, emission)
		emitter(a, parent, rate, {
			Texture = tex or SPARK, Color = ColorSequence.new(color), Size = NS(size, 0), Transparency = fadeSeq(),
			Lifetime = NumberRange.new(0.8, 1.8), Speed = NumberRange.new(speed * 0.5, speed), Acceleration = accel,
			SpreadAngle = Vector2.new(180, 180), LightEmission = emission or 1,
		})
	end
	local function item(color, mat, tr, mesh, size, group)
		local rec = mk(a, color, mat, tr, mesh, group)
		rec.p.Size = size
		return rec
	end
	if mode == "FIRE" then
		particles(a.low, 40, c1, 1.4, 3, V3(0, 6, 0))
		particles(a.body, 18, c2, 0.3, 2, V3(0, 3, 0))
		particles(a.low, 8, rgb(40, 30, 30), 2, 2, V3(0, 3, 0), SMOKE, 0)
		for i = 1, 16 do a.extra[i] = item(i % 2 == 0 and c1 or c2, N, 0.3, ball, V3(0.35, 1.6, 0.18)) end
		for i = 1, 12 do a.orbit[i] = item(c2, N, 0, ball, V3(0.22, 0.34, 0.22)) end
	elseif mode == "ICE" then
		particles(a.body, 30, c2, 0.22, 1, V3(0, -2, 0))
		particles(a.low, 10, c1, 1.6, 1, V3(0, 0, 0), SMOKE, 0.5)
		for i = 1, 14 do a.orbit[i] = item(c1, Enum.Material.Glass, 0.25, nil, V3(0.28, 0.9, 0.28)) end
		for i = 1, 24 do a.extra[i] = item(i % 3 == 0 and c2 or c1, Enum.Material.Ice, 0.15, nil, V3(0.3, 0.5 + (i % 4) * 0.35, 0.3), "Ground") end
	elseif mode == "STORM" then
		particles(a.body, 30, c2, 0.3, 7, V3(0, 0, 0))
		particles(a.low, 8, rgb(70, 75, 100), 2.4, 1, V3(0, 0, 0), SMOKE, 0)
		a.bolts = {timer = 0}
		for b = 1, 6 do
			a.bolts[b] = {}
			for i = 1, 6 do a.bolts[b][i] = item(b % 2 == 0 and c1 or c2, N, 0, nil, V3(0.09, 0.09, 1)) end
		end
		for i = 1, 6 do a.orbit[i] = item(c1, N, 0.1, ball, V3(0.45, 0.45, 0.45)) end
	elseif mode == "VOID" then
		particles(a.body, 25, c1, 0.4, 2, V3(0, 0, 0))
		particles(a.body, 8, rgb(10, 0, 20), 2, 1, V3(0, 0, 0), SMOKE, 0)
		for n = 1, 3 do
			local list = {}
			ring(a, list, 2.2 + n * 0.55, 40, 0.07, n % 2 == 0 and c2 or c1, N, 0.15)
			a.extra[n] = list
		end
		for i = 1, 36 do a.orbit[i] = item(i % 3 == 0 and c2 or rgb(255, 255, 255), N, 0, ball, V3(0.1, 0.1, 0.1)) end
		a.core = {item(rgb(0, 0, 0), Enum.Material.SmoothPlastic, 0, ball, V3(1.8, 1.8, 1.8)), item(c1, N, 0.75, ball, V3(2.3, 2.3, 2.3))}
	elseif mode == "FEMBOY" then
		particles(a.body, 22, c1, 0.3, 1.5, V3(0, 1, 0))
		particles(a.body, 14, c2, 0.22, 1, V3(0, 0.5, 0))
		for i = 1, 24 do a.orbit[i] = item(i % 3 == 0 and rgb(255, 255, 255) or i % 3 == 1 and c1 or c2, N, 0.05, ball, V3(0.22, 0.22, 0.22)) end
		for f = 1, 10 do -- glowing hearts on the ground
			local q = f / 10 * pi * 2
			local base = CF(cos(q) * 3.3, 0.1, sin(q) * 3.3) * ANG(0, -q - pi / 2, 0)
			for _, side in ipairs({-1, 1}) do
				rigidAdd(a.ground, item(c1, N, 0.1, ball, V3(0.34, 0.08, 0.66), "Ground"), base * CF(side * 0.13, 0, 0) * ANG(0, side * 0.65, 0))
			end
		end
	else -- NATURE
		particles(a.body, 16, c1, 0.25, 1, V3(0, 0.5, 0))
		particles(a.body, 10, c2, 0.3, 1.5, V3(0, -1, 0))
		for i = 1, 30 do a.orbit[i] = item(i % 2 == 0 and c1 or rgb(150, 220, 70), Enum.Material.Grass, 0, ball, V3(0.34, 0.06, 0.65)) end
		for f = 1, 10 do
			local q = f / 10 * pi * 2
			local at = V3(cos(q) * 3.3, 0.12, sin(q) * 3.3)
			for i = 1, 5 do
				local petal = item(c2, Enum.Material.SmoothPlastic, 0, ball, V3(0.2, 0.08, 0.42), "Ground")
				rigidAdd(a.ground, petal, CF(at) * ANG(0, i / 5 * pi * 2, 0) * ANG(0.25, 0, 0) * CF(0, 0, -0.22))
			end
			rigidAdd(a.ground, item(rgb(255, 220, 70), N, 0, ball, V3(0.18, 0.18, 0.18), "Ground"), CF(at))
		end
	end
	local att = attach(a, a.root, V3())
	local light = Instance.new("PointLight")
	light.Color, light.Range, light.Brightness = c1, 16, 0
	a.light = own(a, light, att)
	a.flash = mk(a, c2, N, 0.15, ball)
	runeRing(a, c2)
	if mode ~= "FEMBOY" then addElementWings(a, mode) end
end

local function updateElement(a, dt)
	a.age = a.age + dt
	a.t = a.t + dt * Config.Speed
	local t, mode = a.t, a.element
	local root, hum = a.root, a.hum
	local rpos = root.Position
	local feet = hum.RigType == Enum.HumanoidRigType.R15 and (hum.HipHeight + root.Size.Y / 2) or 3
	rayParams.FilterDescendantsInstances = {a.char, a.folder}
	local hit = workspace:Raycast(rpos, V3(0, -30, 0), rayParams)
	local floor = V3(rpos.X, hit and hit.Position.Y + 0.08 or rpos.Y - feet, rpos.Z)
	rigidApply(a.ground, CF(floor) * ANG(0, t * 0.4, 0))
	push(a.body, CF(rpos))
	push(a.low, CF(floor + V3(0, 0.2, 0)))
	if a.wings then animateWings(a, dt) end
	-- inertia: effects trail behind a running character
	local lag = root.CFrame:VectorToWorldSpace(V3(M.side.p, -M.bounce.p * 0.5, M.drag.p)) * 0.9
	local count = #a.orbit
	for i, rec in ipairs(a.orbit) do
		local k = i / count
		local q = t * (mode == "STORM" and 3 or 1) + k * pi * 2
		local pos, rot
		if mode == "FIRE" then
			local rise = (t * 0.45 + k * 3) % 1
			pos = V3(cos(q * 2) * (2.6 - rise), rise * 6 - 2.8, sin(q * 2) * (2.6 - rise))
			rot = ANG(0, -q, 0)
			rec.fx = 1 - rise
		elseif mode == "ICE" then
			pos = V3(cos(q * 0.6) * 3, sin(t * 1.5 + i) * 0.7 + (i % 3 - 1) * 1.1, sin(q * 0.6) * 3)
			rot = ANG(t + i, t * 0.7, rad(35))
		elseif mode == "STORM" then
			pos = V3(cos(q) * 2.8, sin(q * 2.3 + i) * 1.4, sin(q) * 2.8)
			rot = ANG(0, 0, 0)
		elseif mode == "VOID" then
			local r = 1.6 + (i % 9) * 0.32
			local w = t * (2.6 - r * 0.35) + i * 2.4
			pos = V3(cos(w) * r, sin(w) * r * 0.35 + sin(i) * 0.4, sin(w) * r)
			rot = ANG(0, 0, 0)
		else
			local h = (t * 0.18 + k * 2) % 1
			local w = h * pi * 5 + (i % 2) * pi + t * 0.6
			pos = V3(cos(w) * (2.2 + sin(h * pi)), h * 6 - 3, sin(w) * (2.2 + sin(h * pi)))
			rot = ANG(sin(t * 3 + i) * 0.6, -w, sin(t * 2 + i) * 0.5)
			rec.fx = min(h * 6, (1 - h) * 6, 1)
		end
		push(rec.p, CF(rpos + pos + lag * (0.4 + (i % 4) * 0.2)) * rot)
	end
	if mode == "FIRE" then
		for i, rec in ipairs(a.extra) do
			local q = i / #a.extra * pi * 2 - t * 0.6
			local h = 1 + abs(sin(t * 7 + i * 2.1)) * 0.9
			rec.p.Size = V3(0.35, h, 0.18)
			push(rec.p, CF(floor + V3(cos(q) * 2.8, h / 2, sin(q) * 2.8)) * ANG(0, -q, 0) * ANG(sin(t * 5 + i) * 0.25, 0, 0))
		end
	elseif mode == "ICE" then
		for i, rec in ipairs(a.extra) do
			local q = i / #a.extra * pi * 2
			local r = 3.2 + (i % 3) * 0.45
			local grow = min(a.age * 1.5, 1)
			push(rec.p, CF(floor + V3(cos(q) * r, rec.p.Size.Y * 0.4 * grow, sin(q) * r)) * ANG(0, -q, 0) * ANG(0, 0, -0.35) * ANG(0, pi / 4, 0))
		end
	elseif mode == "STORM" then
		local B = a.bolts
		B.timer = B.timer - dt * Config.Speed
		if B.timer <= 0 then -- new lightning shapes about 10 times a second
			B.timer = 0.1
			for b, bolt in ipairs(B) do
				local q = rng:NextNumber(0, pi * 2)
				local r = rng:NextNumber(1.8, 4)
				B[b].pts = {V3(cos(q) * r, rng:NextNumber(3, 6), sin(q) * r)}
				for i = 1, #bolt do
					local p = B[b].pts[i]
					B[b].pts[i + 1] = p + V3(rng:NextNumber(-0.7, 0.7), -rng:NextNumber(0.6, 1.4), rng:NextNumber(-0.7, 0.7))
				end
				local on = rng:NextNumber() < 0.65 and 1 or 0
				for _, rec in ipairs(bolt) do rec.fx = Config.Particles and on or 0 end
			end
		end
		for _, bolt in ipairs(B) do
			for i, rec in ipairs(bolt) do
				local p1, p2 = rpos + bolt.pts[i], rpos + bolt.pts[i + 1]
				rec.p.Size = V3(0.09, 0.09, (p2 - p1).Magnitude)
				push(rec.p, CFrame.lookAt((p1 + p2) / 2, p2))
			end
		end
	elseif mode == "VOID" then
		for n, list in ipairs(a.extra) do
			rigidApply(list, CF(rpos + lag * 0.3) * ANG(0, t * (n % 2 == 0 and -0.7 or 0.5), 0) * ANG(0.25 + n * 0.22, 0, n * 0.3))
		end
		local back = CF(rpos + root.CFrame.LookVector * -2.6 + V3(0, 1.8, 0) + lag)
		push(a.core[1].p, back)
		push(a.core[2].p, back)
	end
	local fq = a.age / 0.7
	if fq < 1 then
		local size = 1 + fq * 11
		a.flash.p.Size = V3(size, size, size)
		a.flash.fx = 1 - fq
		push(a.flash.p, root.CFrame)
	else
		a.flash.fx = 0
	end
	finishAura(a, t)
end


local function update(a, dt)
	if a.element then return updateElement(a, dt) end
	local angel = a.mode == "ANGEL"
	local hum, root, torso, head = a.hum, a.root, a.torso, a.head
	a.age = a.age + dt
	a.t = a.t + dt * Config.Speed
	local t = a.t
	local s = Config.WingSize

	if a.wings then animateWings(a, dt) end

	-- ground
	local rcf = root.CFrame
	local rpos = rcf.Position
	local feet = hum.RigType == Enum.HumanoidRigType.R15 and (hum.HipHeight + root.Size.Y / 2) or 3
	rayParams.FilterDescendantsInstances = {a.char, a.folder}
	local hit = workspace:Raycast(rpos, V3(0, -30, 0), rayParams)
	local floor = V3(rpos.X, hit and hit.Position.Y + 0.08 or rpos.Y - feet, rpos.Z)
	rigidApply(a.ground, CF(floor) * ANG(0, t * (angel and 0.35 or -0.45), 0))

	push(a.body, CF(rpos))
	push(a.low, CF(rpos - V3(0, feet - 0.3, 0)))

	if angel then
		local hcf = CF(head.Position + V3(0, 1.6 + sin(t * 2) * 0.08, 0))
		rigidApply(a.halo, hcf * ANG(0.1, t * 0.8, 0))
		for i, list in ipairs(a.stars) do
			local q = t * 1.4 + i / 6 * pi * 2
			rigidApply(list, hcf * CF(cos(q) * 1.85, sin(t * 3 + i) * 0.22, sin(q) * 1.85) * ANG(0, -q, t * 2))
		end
		for i, f in ipairs(a.falling) do
			f.age = f.age + dt * Config.Speed
			if f.age > f.life then
				f.age, f.x, f.z = 0, rng:NextNumber(-5, 5), rng:NextNumber(-1, 4)
			end
			local q = f.age / f.life
			local pos = rpos + rcf:VectorToWorldSpace(V3(f.x + sin(f.age * 2) * 0.5, 0, f.z))
			push(f.rec.p, CF(pos.X, rpos.Y + 4 - q * (feet + 4), pos.Z) * ANG(1.2 + sin(f.age * 3) * 0.4, f.age, sin(f.age * 2.4)))
			f.rec.fx = (Config.Particles and i <= math.ceil(14 * min(Config.Amount, 1))) and min(q * 5, (1 - q) * 4, 1) or 0
		end
		local cycle = (t % 3.5) / 1.4
		for _, b in ipairs(a.beams) do
			local v = cycle < 1 and sin(cycle * pi) or 0
			b.rec.fx = Config.Particles and v or 0
			local h = 6 + v * 7
			local q = b.a + math.floor(t / 3.5) * 2.1
			b.rec.p.Size = V3(h, 0.15 + v * 0.3, 0.15 + v * 0.3)
			push(b.rec.p, CF(floor + V3(cos(q) * 3.5, h / 2, sin(q) * 3.5)) * ANG(0, 0, pi / 2))
		end
	else
		rigidApply(a.horns, head.CFrame)
		for i, w in ipairs(a.waves) do
			local q = (t / 2.4 + i / 2) % 1
			local r = 1 + q * 7
			for n, rec in ipairs(w.recs) do
				rec.p.Size = V3(2 * pi * r / 24 * 1.05, 0.12, 0.12)
				w.list[n][2] = ANG(0, n / 24 * pi * 2, 0) * CF(0, 0, -r)
				rec.fx = Config.Particles and (1 - q) or 0
			end
			rigidApply(w.list, CF(floor + V3(0, 0.1, 0)))
		end
		a.highlight.Enabled = Config.Glow
		a.highlight.FillTransparency = 1 - min(0.18 * Config.Intensity, 0.5) * a.alpha
		a.highlight.OutlineTransparency = 1 - min(0.7 * Config.Intensity, 1) * a.alpha
	end

	local count = math.ceil(6 * min(Config.Amount, 1))
	for i, o in ipairs(a.orbs) do
		local q = t * 0.9 + i / 6 * pi * 2
		local pos = rpos + V3(cos(q) * 3.4, sin(t * 1.7 + i * 2) * 1.3 + 0.3, sin(q) * 3.4)
		push(o[1].p, CF(pos))
		push(o[2].p, CF(pos))
		o[1].fx = i <= count and 1 or 0
		o[2].fx = o[1].fx
	end

	-- transformation flash
	local fq = a.age / 0.7
	if fq < 1 then
		local size = 1 + fq * 11
		a.flash.p.Size = V3(size, size, size)
		a.flash.fx = 1 - fq
		push(a.flash.p, rcf)
	else
		a.flash.fx = 0
	end

	finishAura(a, t)
end

local Visuals
local lastWarn = 0
track(RunService.RenderStepped:Connect(function(dt)
	local good, e = pcall(function()
		dt = min(dt, 0.1)
		local char, hum, root, torso, head = getRig()
		if current and (current.char ~= char or current.torso ~= torso or current.phone ~= Config.Phone or not current.folder.Parent) then
			destroyAura()
		end
		if current then
			if current.mode ~= targetMode then
				current.alpha = max(current.alpha - dt * 3, 0)
				if current.alpha <= 0 then destroyAura() end
			else
				current.alpha = min(current.alpha + dt * 1.8, 1)
			end
		end
		if not current and targetMode ~= "OFF" and char then
			buildAura(targetMode, char, hum, root, torso, head)
			transitionFX(targetMode, hum, root)
		end
		if armorCurrent then
			local ac = armorCurrent
			if ac.char ~= char or ac.phone ~= Config.Phone or not ac.folder.Parent or (ac.torso and not ac.torso.Parent) then
				destroyArmor()
			else -- smooth cross-fade on mode change / disable
				ac.fading = not Config.Armor or ac.mode ~= Config.ArmorMode
				if ac.fading and ac.alpha <= 0 then destroyArmor() end
			end
		end
		if Config.Armor and not armorCurrent and char then
			buildArmor(Config.ArmorMode, char)
		end

		table.clear(moveParts)
		table.clear(moveCFs)
		if Flight.active and (not char or Flight.root ~= root or not current or not current.wings or targetMode ~= current.mode or not Config.Wings) then
			Flight.stop()
		end
		if char then
			updateMotion(dt, hum, root)
			if Flight.active then
				M.fall, M.impact, M.landing = 0, 0, 0 -- flying is not a crash
				Flight.update(dt, hum)
			end
			if M.landing > 30 then -- landing dust
				local ground = root.Position - V3(0, 2.8, 0)
				FX.burst(ground, rgb(150, 140, 125), 18, SMOKE, 1.8, 9)
				FX.shockwave(ground, rgb(235, 235, 245), 3 + M.landing / 15, 0.45)
				local c = current and (AURA_COLORS[current.mode] and AURA_COLORS[current.mode][1] or ELEMENTS[current.mode].main)
				if c then
					FX.cracks(ground, c, 3 + M.landing / 20)
					if Visuals then Visuals.heroLanding() end
				end
			end
			local health = hum.Health
			local damage = M.hum == hum and M.health - health or 0
			M.hum, M.health = hum, health
			if Config.ArmorBreak and armorCurrent then -- fall, crash or hit
				local power = max(M.impact, damage >= 8 and math.clamp(damage / 40, 0.35, 1) or 0)
				if power > 0 then shatterArmor(armorCurrent, power) end
			end
			if current and M.speed > 19 and os.clock() - (M.streak or 0) > 0.05 then -- speed sparks
				M.streak = os.clock()
				local c = AURA_COLORS[current.mode] and AURA_COLORS[current.mode][1] or ELEMENTS[current.mode].main
				FX.burst(root.Position - M.vel.Unit * 1.5, c, 2, SPARK, 0.3, 2)
			end
		end
		FX.update(dt)
		if Visuals then Visuals.update(dt, targetMode, char, hum, root) end
		if Flight.refresh then Flight.refresh(current ~= nil and current.wings ~= nil and current.mode == targetMode and Config.Wings) end
		if current then
			local first = #moveParts + 1
			current.flying = Flight.active
			update(current, dt)
			-- smooth grow-in / collapse: every aura piece flies out of the body and back into it
			local x = min(current.age / 0.9, 1)
			local grow = (1 - (1 - x) ^ 3) * (targetMode == current.mode and 1 or current.alpha)
			if grow < 0.999 and root then
				local center = CF(root.Position)
				for i = first, #moveParts do moveCFs[i] = center:Lerp(moveCFs[i], grow) end
			end
		end
		if armorCurrent and char then updateArmor(armorCurrent, dt) end
		if #moveParts > 0 then
			workspace:BulkMoveTo(moveParts, moveCFs, Enum.BulkMoveMode.FireCFrameChanged)
		end
	end)
	if not good and os.clock() - lastWarn > 3 then
		lastWarn = os.clock()
		warn("[ADAura] " .. tostring(e))
	end
end))

---------------------------------------------------------------- CHARACTER POSES
-- Procedural poses written into joint Transform after the Animator (PreSimulation).
-- Works with Motor6D and with AnimationConstraint (Avatar Joint Upgrade).
local Pose = {joints = {}, idle = 0, move = 0, fly = 0, age = 9, t = 0}
local JOINTS = {Neck = "neck", Waist = "waist", RootJoint = "root", Root = "root",
	LeftShoulder = "ls", RightShoulder = "rs", ["Left Shoulder"] = "ls", ["Right Shoulder"] = "rs",
	LeftHip = "lh", RightHip = "rh", ["Left Hip"] = "lh", ["Right Hip"] = "rh",
	LeftElbow = "le", RightElbow = "re", LeftKnee = "lk", RightKnee = "rk"} -- elbows and knees exist on R15 only

-- flight poses: {x = forward(+), z = outward(+)} in degrees; knees bend with negative x
local FLIGHT = { -- graceful, angel-like: open arms, raised chest, legs together
	hover = {ls = {18, 44}, rs = {18, 44}, le = {20, 0}, re = {20, 0}, lh = {4, 1}, rh = {14, 1}, lk = {-8, 0}, rk = {-36, 0}, neck = {8, 0}, waist = {6, 0}},
	fast = {ls = {-22, 34}, rs = {-22, 34}, le = {10, 0}, re = {10, 0}, lh = {-8, 1}, rh = {2, 1}, lk = {-10, 0}, rk = {-28, 0}, neck = {24, 0}, waist = {10, 0}},
	rise = {ls = {10, 122}, rs = {10, 122}, le = {16, 0}, re = {16, 0}, lh = {-4, 1}, rh = {8, 1}, lk = {-8, 0}, rk = {-22, 0}, neck = {24, 0}, waist = {11, 0}},
	fall = {ls = {12, 76}, rs = {12, 76}, le = {18, 0}, re = {18, 0}, lh = {10, 2}, rh = {18, 2}, lk = {-20, 0}, rk = {-34, 0}, neck = {-8, 0}, waist = {2, 0}},
}

-- angles in degrees: x = forward(+), z = outward(+) for arms and legs
local POSES = {
	ANGEL = {arm = {12, 28}, leg = {0, 3}, neck = 8, waist = 4, float = 0.15},
	DEMON = {arm = {18, 42}, leg = {0, 10}, neck = -14, waist = -12, float = 0},
	FIRE = {arm = {42, 30}, leg = {0, 12}, neck = -4, waist = -6, float = 0},
	ICE = {arm = {20, 14}, right = {85, 20}, leg = {0, 2}, neck = 5, waist = 3, float = 0},
	STORM = {arm = {10, 78}, leg = {0, 8}, neck = 14, waist = 7, float = 0.45},
	VOID = {arm = {8, 48}, leg = {-8, 4}, neck = -6, waist = 2, float = 0.9},
	NATURE = {arm = {40, 34}, leg = {0, 3}, neck = 3, waist = 0, float = 0, sway = 7},
	FEMBOY = {arm = {18, 24}, right = {110, 30}, leg = {0, -3}, neck = 6, waist = 2, float = 0.1, sway = 9},
}

local function findJoints(char)
	Pose.char, Pose.joints = char, {}
	for _, o in ipairs(char:GetDescendants()) do
		local key = JOINTS[o.Name]
		if key and (o:IsA("Motor6D") or o:IsA("AnimationConstraint")) then
			Pose.joints[key] = {j = o, key = key}
		end
	end
end

function Pose.restore()
	for _, r in pairs(Pose.joints) do
		if r.j.Parent and r.written and r.j.Transform == r.written then r.j.Transform = r.base end
		r.written = nil
	end
end

function Pose.summon() Pose.age = 0 end
Pose.EMOTES = {
	PRAY = {arm = {68, -16}, leg = {0, 0}, neck = -24, waist = -8, float = 0},
	BOW = {arm = {-12, 10}, leg = {0, 0}, neck = -18, waist = -48, float = 0},
	CHEER = {arm = {165, 28}, leg = {0, 8}, neck = 16, waist = 8, float = 0.3, sway = 10},
	SALUTE = {arm = {0, 6}, right = {135, 38}, leg = {0, 0}, neck = 4, waist = 3, float = 0},
}
Pose.landAge = 9
function Pose.heroLanding() Pose.landAge = 0 end

local function write(r, offset, override)
	local j = r.j
	local c0 = j:IsA("Motor6D") and j.C0 or (j.Attachment0 and j.Attachment0.CFrame) or CF()
	local rot = c0.Rotation
	local base = j.Transform
	-- if the Animator did not touch the joint since our last write, do not stack the offset
	if r.written and base == r.written then base = r.base end
	r.base = base
	-- in flight the pose replaces the animation instead of being added on top of it
	r.written = rot:Inverse() * offset * rot * (override > 0.001 and base:Lerp(CF(), override) or base)
	j.Transform = r.written
end

function Pose.update(dt, mode, char, speed, grounded, flying)
	if char ~= Pose.char then findJoints(char) end
	local P = POSES[mode]
	local on = P and Config.Pose
	if not on and Pose.idle < 0.01 and Pose.move < 0.01 and Pose.fly < 0.01 then
		Pose.restore()
		return
	end
	local k = 1 - math.exp(-6 * dt)
	Pose.t = Pose.t + dt * Config.Speed
	Pose.age = Pose.age + dt
	Pose.landAge = Pose.landAge + dt
	Pose.idle = lerp(Pose.idle, (on and grounded and speed < 2 and not flying) and 1 or 0, k)
	Pose.move = lerp(Pose.move, (on and not flying and speed >= 2) and 1 or 0, k)
	Pose.fly = lerp(Pose.fly, (on and flying) and 1 or 0, k)
	-- which kind of flight: forward speed, climb or descent
	local forward, climb = 0, 0
	if flying and Pose.root then
		local look = Pose.root.CFrame.LookVector
		local flat = V3(look.X, 0, look.Z)
		if flat.Magnitude > 0.05 then forward = Flight.vel:Dot(flat.Unit) end
		climb = Flight.vel.Y
	end
	local kf = 1 - math.exp(-4 * dt)
	local fast = math.clamp((forward - 10) / 30, 0, 1)
	Pose.fast = lerp(Pose.fast or 0, fast, kf)
	Pose.rise = lerp(Pose.rise or 0, math.clamp((climb - 5) / 14, 0, 1) * (1 - fast), kf)
	Pose.fall = lerp(Pose.fall or 0, math.clamp((-climb - 5) / 14, 0, 1) * (1 - fast), kf)
	P = P or Pose.last
	if not P then return end
	Pose.last = P
	if Config.Meditate and on then -- sit cross-legged and levitate while standing still
		P = {arm = {38, 22}, leg = {82, 34}, neck = -6, waist = 2, float = 1.7}
	end
	local emote = on and Pose.EMOTES[Pose.emote or ""]
	if emote then
		if speed > 2 or flying then Pose.emote = nil else P = emote end
	end
	local t, I, W, F = Pose.t, Pose.idle, Pose.move, Pose.fly
	local breath = sin(t * 2.1)
	local summon = on and Pose.age < 1.2 and sin(Pose.age / 1.2 * pi) or 0
	for key, r in pairs(Pose.joints) do
		if r.j.Parent then
			local x, z, lift = 0, 0, 0
			local side = (key == "ls" or key == "lh") and -1 or 1
			if key == "ls" or key == "rs" then
				local arm = key == "rs" and P.right or P.arm
				x = arm[1] * (I + W * 0.15) + breath * 2.5 * I
				z = arm[2] * (I + W * 0.3) + breath * 2 * I + sin(t * 1.3) * (P.sway or 0) * I
				x, z = x + summon * (150 - x), z + summon * (35 - z)
			elseif key == "lh" or key == "rh" then
				x, z = P.leg[1] * I, P.leg[2] * I
			elseif key == "neck" then
				x = P.neck * I + breath * I + summon * 22
			elseif key == "waist" then
				x = P.waist * I + breath * 1.5 * I + summon * 8
				z = sin(t * 1.3) * (P.sway or 0) * 0.6 * I
			elseif key == "root" then
				lift = (P.float or 0) * I * (1 + sin(t * 1.7) * 0.18) + summon * 0.6
				-- R6 has no waist joint: lean the whole torso instead
				if not Pose.joints.waist then x = P.waist * I * 0.5 end
			end
			if F > 0.001 then
				local function mix(i)
					local h = FLIGHT.hover[key]
					if not h then return 0 end
					local v = lerp(h[i], FLIGHT.rise[key][i], Pose.rise)
					v = lerp(v, FLIGHT.fall[key][i], Pose.fall)
					return lerp(v, FLIGHT.fast[key][i], Pose.fast)
				end
				local alive = sin(t * 1.5 + (key == "lk" and 1.2 or 0)) * 4 * (1 - Pose.fast * 0.5) -- slow, symmetric breathing
				if key ~= "root" then x, z = lerp(x, mix(1) + alive, F), lerp(z, mix(2), F) end
			end
			-- hero landing: deep crouch, one leg forward, then stand up
			local crouch = (on and speed < 6) and Pose.landAge < 0.8 and sin(Pose.landAge / 0.8 * pi) or 0
			if crouch > 0 then
				if key == "lh" then x = x + 62 * crouch elseif key == "rh" then x = x - 28 * crouch
				elseif key == "ls" or key == "rs" then x, z = x + 20 * crouch, z + 45 * crouch
				elseif key == "waist" then x = x - 28 * crouch
				elseif key == "neck" then x = x + 16 * crouch
				elseif key == "root" then lift = lift - 0.7 * crouch end
			end
			write(r, CF(0, lift, 0) * ANG(rad(x), 0, rad(z) * side), F)
		end
	end
end

---------------------------------------------------------------- VISUAL EXTRAS
local Lighting = game:GetService("Lighting")
Visuals = {prints = {}, ghostAt = 0, side = 1, t = 0}
local function auraColor(mode)
	local c = AURA_COLORS[mode] or (ELEMENTS[mode] and {ELEMENTS[mode].main, ELEMENTS[mode].second})
	return c and c[1], c and c[2]
end

local function extra(name, class, parent, props)
	local o = Visuals[name]
	if o and o.Parent == parent then return o end
	if o then o:Destroy() end
	o = Instance.new(class)
	for k, v in pairs(props or {}) do o[k] = v end
	o.Name = "ADAura_" .. name
	o.Parent = parent
	Visuals[name] = o
	return o
end
local function drop(name)
	if Visuals[name] then Visuals[name]:Destroy() Visuals[name] = nil end
end

local function restoreRainbow()
	if not Visuals.painted then return end
	for p, color in pairs(Visuals.painted) do
		if p.Parent then p.Color = color end
	end
	Visuals.painted = nil
end

local printRay = RaycastParams.new()
printRay.FilterType = Enum.RaycastFilterType.Exclude

-- companion: a small dragon with head, eyes, horns, flapping wings, legs and a swinging tail
function Visuals.dropPet()
	local pet = Visuals.petData
	if not pet then return end
	for _, part in ipairs(pet.all) do part.p:Destroy() end
	Visuals.petData = nil
end

local function makePet(mode, c1, c2)
	local pet = {mode = mode, all = {}, wings = {}, tail = {}, trick = 0}
	local holy = mode == "ANGEL" or mode == "ICE" or mode == "NATURE" or mode == "FEMBOY"
	local skin = c1:Lerp(holy and Color3.new(1, 1, 1) or Color3.new(0, 0, 0), 0.55)
	local function add(size, off, color, mat, shape, pivot)
		local p = fxPart(color, mat or Enum.Material.SmoothPlastic, size, shape ~= false and Enum.MeshType.Sphere or nil)
		p.Transparency = 0
		local part = {p = p, off = off, pivot = pivot}
		table.insert(pet.all, part)
		return part
	end
	add(V3(0.85, 0.75, 1.15), CF(), skin)
	add(V3(0.6, 0.5, 0.8), CF(0, -0.18, -0.05), c2)
	add(V3(0.78, 0.7, 0.72), CF(0, 0.42, -0.7), skin, nil, nil, "head")
	add(V3(0.4, 0.28, 0.45), CF(0, 0.3, -1.05), skin, nil, nil, "head")
	for _, side in ipairs({-1, 1}) do
		add(V3(0.2, 0.24, 0.1), CF(side * 0.2, 0.52, -1.02), rgb(255, 255, 255), Enum.Material.Neon, nil, "head")
		add(V3(0.09, 0.15, 0.06), CF(side * 0.2, 0.52, -1.08), rgb(15, 10, 20), nil, nil, "head")
		add(V3(0.13, 0.55, 0.13), CF(side * 0.25, 0.86, -0.55) * ANG(0.5, 0, -side * 0.35), c2, Enum.Material.Neon, nil, "head")
		add(V3(0.26, 0.42, 0.3), CF(side * 0.3, -0.42, -0.3), skin)
		add(V3(0.3, 0.45, 0.36), CF(side * 0.32, -0.4, 0.35), skin)
		for i = 1, 3 do -- wing: three membranes on a bone
			local w = add(V3(1.1 - i * 0.12, 0.06, 0.62 - i * 0.08), CF(side * (0.45 + i * 0.28), -i * 0.03, -0.15 + i * 0.24) * ANG(0, -side * i * 0.22, 0), i == 1 and c1 or c2, Enum.Material.Neon)
			w.side = side
			table.insert(pet.wings, w)
		end
	end
	if mode == "ANGEL" then
		for i = 1, 10 do
			local q = i / 10 * pi * 2
			add(V3(0.2, 0.06, 0.2), CF(cos(q) * 0.38, 1.12, -0.7 + sin(q) * 0.38), rgb(255, 225, 120), Enum.Material.Neon, nil, "head")
		end
	end
	for i = 1, 7 do
		local part = add(V3(0.46 - i * 0.05, 0.42 - i * 0.045, 0.45), CF(), i % 2 == 0 and c2 or skin)
		table.insert(pet.tail, part)
	end
	return pet
end

function Visuals.pet(dt, mode, root, c1, c2)
	local pet = Visuals.petData
	if not pet or pet.mode ~= mode or not pet.all[1].p.Parent then
		Visuals.dropPet()
		pet = makePet(mode, c1, c2)
		pet.pos = root.Position + V3(3, 2, 2)
		pet.look = root.CFrame.LookVector
		Visuals.petData = pet
	end
	local t = Visuals.t
	local moving = M.speed > 3
	-- follows the shoulder, circles around the owner now and then when idle
	pet.trick = moving and 0 or pet.trick + dt
	local circling = pet.trick % 14 > 10
	local goal
	if circling then
		local q = (pet.trick % 14 - 10) / 4 * pi * 2
		goal = root.Position + V3(cos(q) * 4.5, 2 + sin(q * 2), sin(q) * 4.5)
	else
		goal = root.CFrame:PointToWorldSpace(V3(3.2, 2 + sin(t * 2) * 0.3, moving and 2 or 0.6))
	end
	local old = pet.pos
	pet.pos = pet.pos:Lerp(goal, 1 - math.exp(-(circling and 6 or 3.5) * dt))
	if (goal - pet.pos).Magnitude > 40 then pet.pos = goal end
	local step_ = pet.pos - old
	local want = (circling or moving) and step_ or root.CFrame.LookVector
	want = V3(want.X, 0, want.Z)
	if want.Magnitude > 0.005 then pet.look = pet.look:Lerp(want.Unit, 1 - math.exp(-6 * dt)).Unit end
	local cf = CFrame.lookAt(pet.pos, pet.pos + pet.look)
	local nod = CF(0, 0.3, -0.5) * ANG(sin(t * 1.7) * 0.12, sin(t * 0.8) * (moving and 0.05 or 0.45), 0) * CF(0, -0.3, 0.5)
	local beat = sin(t * (moving and 14 or 9)) * 0.75
	for _, part in ipairs(pet.all) do
		local at = part.off
		if part.pivot == "head" then
			at = nod * at
		elseif part.side then
			at = ANG(0, 0, part.side * beat) * at
		end
		push(part.p, cf * at)
	end
	local prev = cf:PointToWorldSpace(V3(0, -0.05, 0.55))
	local back = pet.look * -1
	for i, part in ipairs(pet.tail) do
		local sway = V3(-pet.look.Z, 0, pet.look.X) * (sin(t * 4 - i * 0.7) * 0.09 * i)
		local target = prev + back * 0.26 + sway * 0.3 + V3(0, sin(i * 0.45) * 0.07 * i - 0.08, 0)
		part.at = part.at and part.at:Lerp(target, 1 - math.exp(-18 * dt)) or target
		if (part.at - prev).Magnitude > 0.34 then part.at = prev + (part.at - prev).Unit * 0.34 end
		push(part.p, CFrame.lookAt(part.at, prev + V3(0, 0.001, 0)))
		prev = part.at
	end
end

do
-- one themed little object per tick: {size, material, mesh, start height, rise, spin}
local AMBIENT = {
	ANGEL = {V3(0.28, 0.04, 0.8), "SmoothPlastic", true, 5, -6, 2},
	DEMON = {V3(0.14, 0.14, 0.6), "Neon", true, -2.6, 6, 5},
	FIRE = {V3(0.3, 0.9, 0.3), "Neon", true, -2.6, 4, 1},
	ICE = {V3(0.22, 0.22, 0.22), "Glass", false, 4, -6, 4},
	STORM = {V3(0.06, 0.06, 1.3), "Neon", false, 0.5, 0, 14},
	VOID = {V3(0.35, 0.35, 0.35), "Neon", false, -2, 5, 6},
	NATURE = {V3(0.34, 0.04, 0.6), "Grass", true, 4.5, -7, 3},
	FEMBOY = {V3(0.3, 0.3, 0.12), "Neon", true, -2, 6, 3},
}
function Visuals.ambient(mode, root, c1, c2)
	local info = AMBIENT[mode]
	if not info then return end
	local q, r = rng:NextNumber(0, pi * 2), rng:NextNumber(1.6, 4)
	local start = root.Position + V3(cos(q) * r, info[4] + rng:NextNumber(-1, 1), sin(q) * r)
	local p = fxPart(rng:NextNumber() < 0.6 and c1 or c2, Enum.Material[info[2]], info[1], info[3] and Enum.MeshType.Sphere or nil)
	fxAdd(1.6, {p}, function(k)
		p.Transparency = mode == "STORM" and (k % 0.25 < 0.12 and 0 or 1) or math.clamp(abs(k - 0.5) * 2.2 - 0.1, 0, 1)
		push(p, CF(start + V3(sin(k * 7 + q) * 0.4, info[5] * k, cos(k * 5 + q) * 0.4)) * ANG(k * info[6], q, k * info[6] * 0.6))
	end)
end

function Visuals.rings(on, root, c1, c2)
	local rings = Visuals.ringParts
	if not on then
		for _, p in ipairs(rings or {}) do p:Destroy() end
		Visuals.ringParts = nil
		return
	end
	if not rings or not rings[1].Parent then
		rings = {}
		for i = 1, 60 do rings[i] = fxPart(c1, nil, V3(0.5, 0.07, 0.07)) end
		Visuals.ringParts = rings
	end
	local t = Visuals.t
	for i, p in ipairs(rings) do
		local n = math.floor((i - 1) / 20)
		local q = (i - 1) % 20 / 20 * pi * 2
		local r = 2.6 + n * 0.45
		p.Color, p.Transparency = n == 1 and c2 or c1, 0.2
		push(p, CF(root.Position) * ANG(sin(t * 0.7 + n * 2) * 0.55, t * (n == 1 and -1.6 or 1.2), cos(t * 0.5 + n) * 0.55) * CF(cos(q) * r, 0, sin(q) * r) * ANG(0, -q - pi / 2, 0))
	end
end
end

function Visuals.update(dt, mode, char, hum, root)
	Visuals.t = Visuals.t + dt
	local t = Visuals.t
	local c1, c2 = auraColor(mode)
	local active = c1 ~= nil and char ~= nil
	if active and Config.Outline then
		local h = extra("Outline", "Highlight", char, {FillTransparency = 0.85, OutlineTransparency = 0.1})
		h.FillColor, h.OutlineColor = c2, c1
	else
		drop("Outline")
	end
	if active and Config.NameTitle and char:FindFirstChild("Head") then
		local bb = extra("Title", "BillboardGui", char.Head, {Size = UDim2.fromOffset(180, 34), StudsOffset = V3(0, 3.4, 0), MaxDistance = 90})
		local label = bb:FindFirstChild("Label")
		if not label then
			label = Instance.new("TextLabel")
			label.Name, label.Size, label.BackgroundTransparency = "Label", UDim2.fromScale(1, 1), 1
			label.Font, label.TextSize, label.TextStrokeTransparency = Enum.Font.GothamBlack, 18, 0.3
			label.Parent = bb
		end
		label.Text, label.TextColor3 = "ASTRAL • " .. mode, c1
	else
		drop("Title")
	end
	if active and Config.SkyTint then
		local cc = extra("Sky", "ColorCorrectionEffect", Lighting)
		cc.TintColor = Color3.new(1, 1, 1):Lerp(c1, 0.18)
		cc.Saturation, cc.Contrast = 0.1, 0.08
	else
		drop("Sky")
	end
	if active and Config.Spirit then
		Visuals.pet(dt, mode, root, c1, c2)
	else
		Visuals.dropPet()
	end
	if active and Config.Footprints and M.speed > 3 and hum.FloorMaterial ~= Enum.Material.Air
		and (root.Position - (Visuals.lastPrint or V3(1e5, 0, 0))).Magnitude > 2.4 then
		Visuals.lastPrint = root.Position
		Visuals.side = -Visuals.side
		printRay.FilterDescendantsInstances = {char, FX.folder}
		local from = root.CFrame:PointToWorldSpace(V3(Visuals.side * 0.55, 0, 0))
		local hit = workspace:Raycast(from, V3(0, -9, 0), printRay)
		if hit then
			local p = fxPart(c1, nil, V3(0.55, 0.05, 0.9), Enum.MeshType.Sphere)
			local cf = CF(hit.Position + V3(0, 0.04, 0)) * root.CFrame.Rotation
			fxAdd(2.5, {p}, function(q)
				p.Transparency = 0.15 + 0.85 * q
				push(p, cf)
			end)
		end
	end
	if active and Config.Ghost and M.speed > 8 and t - Visuals.ghostAt > (Config.Phone and 0.22 or 0.11) then
		Visuals.ghostAt = t
		local parts, cfs = {}, {}
		for _, o in ipairs(char:GetChildren()) do
			if o:IsA("BasePart") and o.Name ~= "HumanoidRootPart" then
				local n = #parts + 1
				parts[n], cfs[n] = fxPart(c1, Enum.Material.ForceField, o.Size), o.CFrame
			end
		end
		fxAdd(0.45, parts, function(q)
			for i, p in ipairs(parts) do
				p.Transparency = 0.25 + 0.75 * q
				push(p, cfs[i])
			end
		end)
	end
	Visuals.rings(active and Config.Rings, root, c1, c2)
	if active and Config.Effects and t - (Visuals.amb or 0) > (Config.Phone and 0.3 or 0.1) then
		Visuals.amb = t
		Visuals.ambient(mode, root, c1, c2)
	end
	if active and Config.Effects then -- living aura: ground pulse and rising light shards
		if t - (Visuals.pulse or 0) > 3.5 then
			Visuals.pulse = t
			FX.shockwave(root.Position - V3(0, 2.8, 0), c1, 6, 1.2)
		end
		if t - (Visuals.rise or 0) > (Config.Phone and 0.4 or 0.14) then
			Visuals.rise = t
			local q, r = rng:NextNumber(0, pi * 2), rng:NextNumber(2, 4.5)
			local base = root.Position + V3(cos(q) * r, -2.8, sin(q) * r)
			local p = fxPart(rng:NextNumber() < 0.5 and c1 or c2, nil, V3(0.08, 0.5, 0.08), Enum.MeshType.Sphere)
			fxAdd(1.4, {p}, function(k)
				p.Transparency = 0.1 + 0.9 * k
				push(p, CF(base + V3(0, k * 6, 0)) * ANG(0, k * 6, 0.2))
			end)
		end
	end
	if Config.Rainbow and current then
		Visuals.painted = Visuals.painted or {}
		for i, rec in ipairs(current.parts) do
			if rec.neon and rec.p.Parent then
				Visuals.painted[rec.p] = Visuals.painted[rec.p] or rec.p.Color
				rec.p.Color = Color3.fromHSV((t * 0.12 + (i % 40) / 120) % 1, 0.75, 1)
			end
		end
	else
		restoreRainbow()
	end
	local cam = workspace.CurrentCamera
	if Flight.active and Config.FlyZoom then
		Visuals.fov = Visuals.fov or cam.FieldOfView
		cam.FieldOfView = lerp(cam.FieldOfView, Visuals.fov + min(Flight.vel.Magnitude / 4, 18), 1 - math.exp(-4 * dt))
	elseif Visuals.fov then
		cam.FieldOfView = Visuals.fov
		Visuals.fov = nil
	end
end

Visuals.heroLanding = Pose.heroLanding
function Visuals.clear()
	for _, name in ipairs({"Outline", "Title", "Sky"}) do drop(name) end
	Visuals.dropPet()
	restoreRainbow()
	if Visuals.fov then workspace.CurrentCamera.FieldOfView = Visuals.fov Visuals.fov = nil end
end

track(RunService.PreSimulation:Connect(function(dt)
	local char, hum = getRig()
	if not char then return end
	Pose.root = char:FindFirstChild("HumanoidRootPart")
	local good, e = pcall(Pose.update, dt, targetMode, char, M.speed or 0, hum.FloorMaterial ~= Enum.Material.Air, Flight.active)
	if not good and os.clock() - (Pose.warned or 0) > 3 then
		Pose.warned = os.clock()
		warn("[ADAura] pose: " .. tostring(e))
	end
end))

---------------------------------------------------------------- SIGNATURE SKILLS (visual only)
local Skills = {last = -99, cooldown = 4}
local skillRay = RaycastParams.new()
skillRay.FilterType = Enum.RaycastFilterType.Exclude
local NEON = Enum.Material.Neon

-- a part that waits, then animates with its own 0..1 progress
local function actor(delay, life, part, step_)
	local total = delay + life
	fxAdd(total, {part}, function(q)
		local t = q * total - delay
		if t < 0 then part.Transparency = 1 return end
		step_(t / life)
	end)
end
local function around(floor, r, q) return floor + V3(cos(q) * r, 0, sin(q) * r) end
local count = function(n) return Config.Phone and math.ceil(n / 2) or n end

do
Skills.ANGEL = {name = "HEAVEN SWORDS", cast = function(floor)
	local n = count(12)
	for i = 1, n do
		local at = around(floor, 8, i / n * pi * 2)
		for _, piece in ipairs({{V3(0.35, 4.2, 0.12), 2.1, rgb(255, 245, 200)}, {V3(1.6, 0.25, 0.3), 4.3, rgb(255, 200, 80)}, {V3(0.25, 1.1, 0.25), 4.9, rgb(255, 200, 80)}}) do
			local p = fxPart(piece[3], NEON, piece[1])
			actor(i * 0.06, 2, p, function(q)
				local drop_ = 1 - min(q * 4, 1) ^ 2
				p.Transparency = max(q * 4 - 3, 0)
				push(p, CF(at + V3(0, piece[2] + drop_ * 30, 0)) * ANG(0, i / n * pi * 2, 0))
			end)
		end
	end
	FX.pillar(floor, rgb(255, 230, 150), 1.6)
end}

Skills.DEMON = {name = "HELL SPIKES", cast = function(floor)
	for ring_ = 1, 3 do
		local n = count(8 + ring_ * 4)
		for i = 1, n do
			local q = i / n * pi * 2 + ring_
			local at = around(floor, ring_ * 3.2, q)
			local h = rng:NextNumber(2, 3.5) + ring_ * 0.4
			local p = fxPart(i % 3 == 0 and rgb(255, 30, 40) or rgb(28, 10, 14), i % 3 == 0 and NEON or Enum.Material.Basalt, V3(0.5, h, 0.5))
			actor(ring_ * 0.16, 1.7, p, function(k)
				local up = min(k * 7, 1) - max(k * 3 - 2, 0)
				p.Transparency = up <= 0.02 and 1 or 0
				push(p, CF(at + V3(0, h * (up - 0.5), 0)) * ANG(sin(q) * 0.35, 0, -cos(q) * 0.35))
			end)
		end
	end
	FX.cracks(floor, rgb(255, 30, 40), 11)
end}

Skills.FIRE = {name = "METEOR RAIN", cast = function(floor)
	for i = 1, count(14) do
		local at = around(floor, rng:NextNumber(4, 13), rng:NextNumber(0, pi * 2))
		local from = at + V3(rng:NextNumber(-8, 8), 34, rng:NextNumber(-8, 8))
		local p = fxPart(rgb(255, 120, 20), NEON, V3(1.1, 1.1, 2.6), Enum.MeshType.Sphere)
		local hit = false
		actor(i * 0.09, 0.6, p, function(q)
			p.Transparency = 0
			push(p, CFrame.lookAt(from:Lerp(at, q), at))
			if q > 0.85 and not hit then
				hit = true
				FX.burst(at, rgb(255, 140, 30), 22, SPARK, 0.8, 16)
				FX.shockwave(at + V3(0, 0.1, 0), rgb(255, 110, 20), 4, 0.45)
			end
		end)
	end
end}

Skills.ICE = {name = "FROST NOVA", cast = function(floor)
	local n = count(54)
	for i = 1, n do
		local q = i * 2.4
		local r = 2 + i / n * 10
		local at = around(floor, r, q)
		local h = rng:NextNumber(0.8, 2.8)
		local p = fxPart(rgb(170, 225, 255), Enum.Material.Glass, V3(0.45, h, 0.45))
		actor(r * 0.05, 2, p, function(k)
			local up = min(k * 8, 1)
			p.Transparency = 0.2 + 0.8 * max(k * 3 - 2, 0)
			push(p, CF(at + V3(0, h * up * 0.4, 0)) * ANG(sin(q) * 0.5, q, -cos(q) * 0.5))
		end)
	end
	FX.shockwave(floor, rgb(200, 240, 255), 13, 0.8)
end}

Skills.STORM = {name = "THUNDERSTRIKE", cast = function(floor)
	for bolt = 1, count(8) do
		local at = around(floor, rng:NextNumber(4, 12), bolt / 8 * pi * 2)
		local prev = at
		for i = 1, 7 do
			local nxt = at + V3(rng:NextNumber(-1.2, 1.2), i * 4, rng:NextNumber(-1.2, 1.2))
			local a_, b_ = prev, nxt
			local p = fxPart(i % 2 == 0 and rgb(220, 240, 255) or rgb(90, 150, 255), NEON, V3(0.3, 0.3, (b_ - a_).Magnitude))
			actor(bolt * 0.13, 0.35, p, function(q)
				p.Transparency = (q % 0.34 < 0.22) and q * 0.8 or 1
				push(p, CFrame.lookAt((a_ + b_) / 2, b_))
			end)
			prev = nxt
		end
		actor(bolt * 0.13, 0.1, fxPart(rgb(0, 0, 0), NEON, V3(0.1, 0.1, 0.1)), function() end)
		task.delay(bolt * 0.13, function()
			FX.flash(at, rgb(120, 170, 255), 3)
			FX.cracks(at, rgb(130, 180, 255), 2.5)
		end)
	end
end}

Skills.VOID = {name = "BLACK HOLE", cast = function(floor)
	local center = floor + V3(0, 9, 0)
	local core = fxPart(rgb(0, 0, 0), Enum.Material.SmoothPlastic, V3(1, 1, 1), Enum.MeshType.Sphere)
	local halo = fxPart(rgb(170, 60, 255), NEON, V3(1, 1, 1), Enum.MeshType.Sphere)
	fxAdd(2.4, {core, halo}, function(q)
		local d = sin(min(q * 1.1, 1) * pi) * 4.5 + 0.2
		core.Size, halo.Size = V3(d, d, d), V3(d, d, d) * 1.25
		core.Transparency, halo.Transparency = 0, 0.6
		push(core, CF(center))
		push(halo, CF(center))
	end)
	for i = 1, count(70) do
		local q0, r0 = rng:NextNumber(0, pi * 2), rng:NextNumber(5, 13)
		local p = fxPart(i % 2 == 0 and rgb(170, 60, 255) or rgb(255, 80, 220), NEON, V3(0.12, 0.12, 0.7))
		actor(rng:NextNumber(0, 1), 1.3, p, function(q)
			local r, w = r0 * (1 - q), q0 + q * 7
			local pos = center + V3(cos(w) * r, (i % 7 - 3) * r * 0.18, sin(w) * r)
			p.Transparency = 1 - min(q * 5, 1)
			push(p, CFrame.lookAt(pos, center))
		end)
	end
	task.delay(2.2, function()
		FX.flash(center, rgb(190, 100, 255), 9)
		FX.streaks(center, rgb(255, 90, 220), 30)
	end)
end}

Skills.NATURE = {name = "GREAT BLOOM", cast = function(floor)
	for i = 1, count(26) do
		local q = i * 2.4
		local r = 2 + i * 0.38
		local at = around(floor, r, q)
		local h = rng:NextNumber(0.7, 2)
		local stem = fxPart(rgb(70, 150, 60), Enum.Material.Grass, V3(0.14, h, 0.14))
		actor(i * 0.04, 2.6, stem, function(k)
			local up = min(k * 5, 1)
			stem.Transparency = max(k * 4 - 3, 0)
			push(stem, CF(at + V3(0, h * (up - 0.5), 0)))
		end)
		local color = i % 2 == 0 and rgb(255, 140, 190) or rgb(255, 225, 90)
		for j = 1, 5 do
			local petal = fxPart(color, Enum.Material.SmoothPlastic, V3(0.3, 0.08, 0.6), Enum.MeshType.Sphere)
			actor(i * 0.04 + 0.35, 2.25, petal, function(k)
				local open_ = min(k * 4, 1)
				petal.Transparency = max(k * 4 - 3, 0)
				push(petal, CF(at + V3(0, h * 0.5, 0)) * ANG(0, j / 5 * pi * 2, 0) * ANG((1 - open_) * 1.4 + 0.2, 0, 0) * CF(0, 0, -0.32 * open_))
			end)
		end
	end
	FX.spiral(Skills.root, rgb(130, 240, 110), rgb(255, 150, 190), 2)
end}

do
local function ball(color, size, mat) return fxPart(color, mat or NEON, V3(size, size, size), Enum.MeshType.Sphere) end
local function seg(color, a, b, th, mat)
	local p = fxPart(color, mat or NEON, V3(th, th, max((b - a).Magnitude, 0.05)))
	return p, CFrame.lookAt((a + b) / 2, b)
end
local function show(p, cf, tr) p.Transparency = tr or 0 push(p, cf) end
local function fade(q) return max(q * 5 - 4, 0) end
-- effect that follows the caster for its whole life
local function follow(life, part, fn)
	local root = Skills.root
	actor(0, life, part, function(q)
		if root.Parent then fn(q, q * life, root.Position) end
	end)
end

Skills.more = {
	ANGEL = {
		{name = "HOLY SHIELD", cast = function()
			for i = 1, count(40) do
				local n = count(40)
				local y = 1 - (i - 0.5) / n * 2
				local r, q = math.sqrt(1 - y * y), i * 2.4
				local p = fxPart(i % 3 == 0 and rgb(255, 210, 90) or rgb(200, 235, 255), NEON, V3(1.3, 1.3, 0.08), Enum.MeshType.Sphere)
				follow(5, p, function(k, t, pos)
					local d = V3(cos(q + t) * r, y, sin(q + t) * r)
					local at = pos + d * (5 * min(k * 10, 1))
					show(p, CFrame.lookAt(at, at + d), 0.5 + fade(k) * 0.5)
				end)
			end
		end},
		{name = "LIGHT LANCE", cast = function(floor, pos, fwd)
			for i, info in ipairs({{2.4, rgb(255, 205, 90), 0.55}, {1.2, rgb(255, 240, 190), 0.2}, {0.45, rgb(255, 255, 255), 0}}) do
				local p = fxPart(info[2], NEON, V3(info[1], info[1], 1))
				actor(0.25, 1.1, p, function(q)
					local len = 70 * min(q * 4, 1)
					local w = info[1] * (1 - fade(q))
					p.Size = V3(w, w, len)
					show(p, CFrame.lookAt(pos + fwd * (2 + len / 2), pos + fwd * 80), info[3])
				end)
			end
			for i = 1, 5 do
				task.delay(0.25 + i * 0.08, function() FX.shockwave(pos + fwd * (i * 11), rgb(255, 225, 130), 3, 0.4) end)
			end
		end},
	},
	DEMON = {
		{name = "REAPER SCYTHES", cast = function()
			for n = 1, 4 do
				for i = 0, 6 do
					local p = fxPart(i == 0 and rgb(40, 20, 24) or rgb(255, 25, 40), i == 0 and Enum.Material.Metal or NEON,
						i == 0 and V3(0.18, 3.4, 0.18) or V3(0.14, 0.5 - i * 0.05, 0.8))
					follow(4, p, function(k, t, pos)
						local base = CF(pos) * ANG(0, t * 5 + n * pi / 2, 0) * CF(0, 0, -6 * min(k * 6, 1))
						local local_ = i == 0 and CF() or CF(0, 1.7 - i * i * 0.06, -i * 0.42) * ANG(-i * 0.22, 0, 0)
						show(p, base * ANG(0.35, 0, 0) * local_, fade(k))
					end)
				end
			end
		end},
		{name = "SOUL CHAINS", cast = function(floor, pos, fwd, right)
			for c = -3, 3 do
				local dir = (fwd + right * (c * 0.22)).Unit
				for i = 1, count(18) do
					local p = fxPart(i % 4 == 0 and rgb(255, 30, 45) or rgb(30, 22, 26), i % 4 == 0 and NEON or Enum.Material.Metal,
						i % 2 == 0 and V3(0.5, 0.16, 0.9) or V3(0.16, 0.5, 0.9))
					local at = pos + dir * (i * (Config.Phone and 1.8 or 0.9) + 2) + V3(0, sin(i * 0.7 + c) * 0.4, 0)
					actor(i * 0.025, 1.4 - i * 0.02, p, function(q) show(p, CFrame.lookAt(at, at + dir), fade(q)) end)
				end
				task.delay(0.5, function() FX.burst(pos + dir * 19, rgb(255, 30, 45), 18, SPARK, 0.7, 10) end)
			end
		end},
	},
	FIRE = {
		{name = "PHOENIX", cast = function(floor, pos, fwd)
			local frame = CFrame.lookAt(pos + V3(0, 2, 0), pos + V3(0, 2, 0) + fwd)
			local function bird(size, off, color, flap)
				local p = fxPart(color, NEON, size, Enum.MeshType.Sphere)
				actor(0, 2, p, function(q)
					local beat = sin(q * 28) * flap
					show(p, frame * CF(0, q * q * 8, -q * 55) * CF(off.X, off.Y + abs(off.X) * beat, off.Z), 0.1 + fade(q) * 0.9)
				end)
			end
			bird(V3(1.2, 1.1, 3), V3(), rgb(255, 150, 30), 0)
			bird(V3(0.9, 0.9, 1.1), V3(0, 0.6, -1.9), rgb(255, 220, 90), 0)
			for _, side in ipairs({-1, 1}) do
				for i = 1, 8 do bird(V3(1.5, 0.15, 2.4 - i * 0.18), V3(side * i * 0.8, 0, i * 0.25), i % 2 == 0 and rgb(255, 100, 15) or rgb(255, 190, 50), 0.45) end
			end
			for i = 1, 6 do bird(V3(0.5, 0.2, 1.8), V3((i - 3.5) * 0.4, -0.2, 2 + i % 3), rgb(255, 80, 10), 0) end
		end},
		{name = "FLAME TORNADO", cast = function()
			for i = 1, count(80) do
				local h = i / count(80)
				local p = ball(i % 3 == 0 and rgb(255, 215, 70) or rgb(255, 90, 10), 0.5 + h * 1.3)
				follow(3.5, p, function(k, t, pos)
					local q = i * 1.3 + t * (11 - h * 5)
					local r = (1.5 + h * 5) * min(k * 5, 1)
					show(p, CF(pos + V3(cos(q) * r, h * 14 - 2.5, sin(q) * r)), 0.3 + fade(k) * 0.7)
				end)
			end
		end},
	},
	ICE = {
		{name = "ICE WALL", cast = function(floor, pos, fwd, right)
			for i = -7, 7 do
				for j = 1, 2 do
					local h = 6.5 - abs(i) * 0.35 - j + rng:NextNumber(-0.5, 0.8)
					local at = floor + fwd * (7 + j * 0.9) + right * (i * 1.05 + j * 0.4)
					local p = fxPart(j == 1 and rgb(200, 235, 255) or rgb(130, 195, 245), Enum.Material.Glass, V3(1, h, 1))
					actor(abs(i) * 0.04, 4.5, p, function(q)
						local up = min(q * 12, 1) - max(q * 8 - 7, 0)
						show(p, CF(at + V3(0, h * (up - 0.5), 0)) * ANG(0.15 * (i % 3 - 1), i, 0.12 * (j * 2 - 3)), up <= 0.02 and 1 or 0.25)
					end)
				end
			end
			FX.cracks(floor + fwd * 8, rgb(190, 235, 255), 7)
		end},
		{name = "BLIZZARD", cast = function()
			for i = 1, count(110) do
				local q0, r, speed = i * 2.4, rng:NextNumber(2, 13), rng:NextNumber(0.5, 1.2)
				local p = ball(rgb(235, 248, 255), rng:NextNumber(0.1, 0.32))
				follow(5, p, function(k, t, pos)
					local h = 9 - (t * speed * 6 + i * 0.37) % 12
					show(p, CF(pos + V3(cos(q0 + t * 2) * r, h, sin(q0 + t * 2) * r)), fade(k))
				end)
			end
		end},
	},
	STORM = {
		{name = "BALL LIGHTNING", cast = function(floor, pos, fwd)
			local core = ball(rgb(215, 235, 255), 2.2)
			actor(0, 1.8, core, function(q) show(core, CF(pos + fwd * (3 + q * 45))) end)
			for i = 1, 14 do
				local p = fxPart(rgb(90, 160, 255), NEON, V3(0.14, 0.14, 2.2))
				actor(0, 1.8, p, function(q)
					local at = pos + fwd * (3 + q * 45)
					local d = V3(rng:NextNumber(-1, 1), rng:NextNumber(-1, 1), rng:NextNumber(-1, 1)).Unit
					show(p, CFrame.lookAt(at + d * 2, at + d * 4))
				end)
			end
			task.delay(1.8, function()
				FX.flash(pos + fwd * 48, rgb(130, 190, 255), 8)
				FX.streaks(pos + fwd * 48, rgb(190, 225, 255), 26)
			end)
		end},
		{name = "TEMPEST", cast = function()
			for i = 1, count(40) do
				local q0, r = i * 2.4, 3 + (i % 5) * 1.4
				local p = fxPart(rgb(65, 72, 100), Enum.Material.SmoothPlastic, V3(3, 1.2, 3), Enum.MeshType.Sphere)
				follow(4, p, function(k, t, pos) show(p, CF(pos + V3(cos(q0 + t * 3) * r, 9 + sin(i), sin(q0 + t * 3) * r)), 0.25 + fade(k) * 0.75) end)
			end
			for i = 1, 12 do
				local p = fxPart(rgb(180, 220, 255), NEON, V3(0.2, 0.2, 9))
				local q = i * 2.4
				follow(4, p, function(k, t, pos)
					local on = (t * 3 + i * 0.37) % 1 < 0.14
					local a = pos + V3(cos(q + t) * 6, 8, sin(q + t) * 6)
					show(p, CFrame.lookAt((a + a - V3(1, 9, 0)) / 2, a - V3(1, 9, 0)), on and 0 or 1)
				end)
			end
		end},
	},
	VOID = {
		{name = "PORTAL", cast = function(floor, pos, fwd)
			local frame = CFrame.lookAt(pos + fwd * 8 + V3(0, 1.5, 0), pos)
			for i = 1, count(90) do
				local rim = i % 3 == 0
				local p = fxPart(rim and rgb(255, 90, 230) or rgb(130, 40, 255), NEON, V3(0.3, 0.3, rim and 1.1 or 0.7), Enum.MeshType.Sphere)
				actor(0, 4, p, function(q)
					local open_ = min(q * 6, 1) - max(q * 8 - 7, 0)
					local u = rim and 1 or ((i * 0.137 - q * 3) % 1)
					local w = i * 0.7 + q * 14 + u * 5
					local at = frame:PointToWorldSpace(V3(cos(w) * u * 4 * open_, sin(w) * u * 5 * open_, 0))
					show(p, CF(at) * frame.Rotation * ANG(0, 0, w), open_ <= 0.02 and 1 or 0.1)
				end)
			end
			local hole = fxPart(rgb(0, 0, 0), Enum.Material.SmoothPlastic, V3(7, 9, 0.2), Enum.MeshType.Sphere)
			actor(0.3, 3.3, hole, function() show(hole, frame * CF(0, 0, 0.15)) end)
		end},
		{name = "GRAVITY LIFT", cast = function(floor)
			for i = 1, count(46) do
				local q, r = i * 2.4, rng:NextNumber(3, 13)
				local size = rng:NextNumber(0.4, 1.6)
				local p = fxPart(rgb(60, 50, 75), Enum.Material.Slate, V3(size, size * 0.8, size))
				local at = around(floor, r, q)
				actor(r * 0.04, 3.4, p, function(k)
					local up = k < 0.75 and sin(min(k * 2.2, 1) * pi / 2) or max(1 - (k - 0.75) * 8, 0)
					show(p, CF(at + V3(0, up * (3 + size * 3), 0)) * ANG(k * 4, q, k * 3), fade(k))
				end)
			end
			FX.shockwave(floor, rgb(170, 60, 255), 14, 1.2)
			task.delay(2.8, function() FX.cracks(floor, rgb(190, 90, 255), 12) FX.shake(Skills.hum, 1) end)
		end},
	},
	NATURE = {
		{name = "VINE GUARD", cast = function(floor)
			for v = 1, 8 do
				local q = v / 8 * pi * 2
				local prev = around(floor, 6, q)
				for i = 1, 9 do
					local u = i / 9
					local nxt = around(floor, 6 - u * u * 3.5, q + u * 1.6) + V3(0, sin(u * pi * 0.75) * 7, 0)
					local p, cf = seg(rgb(80, 120, 45), prev, nxt, 0.55 - u * 0.4, Enum.Material.Wood)
					local leaf = fxPart(rgb(110, 210, 80), Enum.Material.Grass, V3(0.6, 0.08, 1.1), Enum.MeshType.Sphere)
					local at = nxt
					actor(i * 0.07, 4, p, function(k) show(p, cf, fade(k)) end)
					actor(i * 0.07 + 0.2, 3.8, leaf, function(k) show(leaf, CF(at) * ANG(0.5, i * 2 + v, sin(k * 20 + i) * 0.3), fade(k)) end)
					prev = nxt
				end
			end
		end},
		{name = "BUTTERFLIES", cast = function()
			local colors = {rgb(255, 150, 200), rgb(255, 215, 80), rgb(130, 200, 255), rgb(180, 255, 140)}
			for i = 1, count(28) do
				local q0, r, h = i * 2.4, rng:NextNumber(2.5, 8), rng:NextNumber(-1, 5)
				for _, side in ipairs({-1, 1}) do
					local p = fxPart(colors[i % 4 + 1], NEON, V3(0.45, 0.04, 0.55), Enum.MeshType.Sphere)
					follow(6, p, function(k, t, pos)
						local q = q0 + t * (0.8 + (i % 3) * 0.3)
						local cf = CF(pos + V3(cos(q) * r, h + sin(t * 3 + i) * 0.8, sin(q) * r)) * ANG(0, -q, 0)
						show(p, cf * ANG(0, 0, side * sin(t * 16 + i) * 1.1) * CF(side * 0.24, 0, 0), 0.1 + fade(k) * 0.9)
					end)
				end
			end
		end},
	},
}

local function heartFx(color, sz, delay, life, path)
	for _, info in ipairs({{-0.22, 0.14, 0.56, 0}, {0.22, 0.14, 0.56, 0}, {0, -0.08, 0.5, pi / 4}}) do
		local p = fxPart(color, NEON, V3(info[3], info[3], 0.22) * sz, info[4] == 0 and Enum.MeshType.Sphere or nil)
		actor(delay, life, p, function(q)
			show(p, path(q) * CF(info[1] * sz, info[2] * sz, 0) * ANG(0, 0, info[4]), fade(q))
		end)
	end
end
Skills.FEMBOY = {name = "HEART RAIN", cast = function(floor)
	for i = 1, count(30) do
		local at = around(floor, rng:NextNumber(2, 11), rng:NextNumber(0, pi * 2))
		heartFx(i % 2 == 0 and rgb(255, 130, 195) or rgb(255, 185, 220), rng:NextNumber(0.7, 1.4), i * 0.06, 2, function(q)
			return CF(at + V3(sin(q * 9 + i) * 0.5, 16 * (1 - q) + 0.5, 0)) * ANG(0, q * 6 + i, 0)
		end)
	end
end}
Skills.more.FEMBOY = {
	{name = "BIG HEART", cast = function(floor, pos, fwd)
		heartFx(rgb(255, 120, 190), 6, 0, 2.4, function(q)
			local beat = 1 + sin(q * 30) * 0.05
			return CFrame.lookAt(pos + fwd * (6 + q * q * 25) + V3(0, 3, 0), pos) * ANG(0, 0, sin(q * 8) * 0.15) * CF(0, sin(beat) * 0.2, 0)
		end)
		for i = 1, count(24) do
			local q0 = i / count(24) * pi * 2
			heartFx(rgb(255, 180, 220), 0.6, 0.1, 1.2, function(q) return CF(pos + V3(cos(q0) * q * 12, sin(q * pi) * 3, sin(q0) * q * 12)) * ANG(0, -q0, 0) end)
		end
	end},
	{name = "RAINBOW", cast = function(floor, pos, fwd, right)
		local colors = {rgb(255, 80, 100), rgb(255, 160, 60), rgb(255, 230, 80), rgb(100, 220, 120), rgb(90, 180, 255), rgb(180, 120, 255)}
		for band, color in ipairs(colors) do
			local r = 12 - band * 0.6
			for i = 0, 23 do
				local a1, a2 = i / 24 * pi, (i + 1) / 24 * pi
				local function P(x) return floor + fwd * 8 + right * (cos(x) * r) + V3(0, sin(x) * r, 0) end
				local p, cf = seg(color, P(a1), P(a2), 0.55)
				actor(i * 0.035, 3, p, function(q) show(p, cf, 0.15 + fade(q) * 0.85) end)
			end
		end
		FX.burst(floor + fwd * 8 + right * 11, rgb(255, 255, 255), 30, SPARK, 0.6, 9)
		FX.burst(floor + fwd * 8 - right * 11, rgb(255, 255, 255), 30, SPARK, 0.6, 9)
	end},
}
end

Skills.times = {-99, -99, -99}
Skills.cooldowns = {4, 6, 8}
function Skills.list(mode)
	local first = Skills[mode]
	if type(first) ~= "table" or not Skills.more[mode] then return nil end
	return {first, Skills.more[mode][1], Skills.more[mode][2]}
end

end

function Skills.use(slot)
	local char, hum, root = getRig()
	local list = Skills.list(targetMode)
	if not char or not list or os.clock() - Skills.times[slot] < Skills.cooldowns[slot] then return end
	local skill = list[slot]
	Skills.times[slot], Skills.root, Skills.hum = os.clock(), root, hum
	skillRay.FilterDescendantsInstances = {char, FX.folder}
	local hit = workspace:Raycast(root.Position, V3(0, -60, 0), skillRay)
	local floor = hit and hit.Position or root.Position - V3(0, 3, 0)
	Pose.summon()
	FX.shockwave(floor + V3(0, 0.15, 0), auraColor(targetMode), 8, 0.6)
	FX.shake(hum, 1)
	local look = root.CFrame.LookVector
	local fwd = V3(look.X, 0, look.Z)
	fwd = fwd.Magnitude > 0.05 and fwd.Unit or V3(0, 0, -1)
	skill.cast(floor, root.Position, fwd, V3(-fwd.Z, 0, fwd.X))
end

---------------------------------------------------------------- WORLD + SHADER PRESETS (client side only)
local World = {saved = {}, timer = 0, frames = 0, since = 0}
do

-- change a property and remember the original once
local function hold(obj, prop, value)
	local t = World.saved[obj]
	if not t then t = {} World.saved[obj] = t end
	if t[prop] == nil then t[prop] = obj[prop] end
	obj[prop] = value
end
local function release(obj, prop)
	local t = World.saved[obj]
	if t and t[prop] ~= nil then
		obj[prop] = t[prop]
		t[prop] = nil
	end
end
local function set(on, obj, prop, value)
	if on then hold(obj, prop, value) else release(obj, prop) end
end

-- Roblox has no custom shaders: these are combinations of built-in post effects
local SHADERS = {
	REALISTIC = {bloom = {0.45, 24, 1.6}, color = {0.02, 0.14, 0.08, rgb(255, 247, 235)}, rays = {0.09, 0.8}},
	CINEMATIC = {bloom = {0.7, 30, 1.4}, color = {-0.03, 0.28, -0.12, rgb(255, 232, 210)}, rays = {0.06, 0.6}},
	ANIME = {bloom = {0.8, 18, 1.2}, color = {0.05, 0.18, 0.45, rgb(255, 250, 255)}, rays = {0.05, 0.5}},
	NIGHT = {bloom = {1, 32, 1}, color = {-0.08, 0.2, 0, rgb(170, 190, 255)}, rays = {0.02, 0.4}},
	DREAM = {bloom = {1.4, 44, 0.9}, color = {0.06, -0.04, 0.15, rgb(255, 225, 245)}, rays = {0.12, 1}},
	SUNSET = {bloom = {0.8, 30, 1.3}, color = {0, 0.16, 0.2, rgb(255, 196, 160)}, rays = {0.18, 0.9}},
	VIVID = {bloom = {0.5, 20, 1.5}, color = {0.02, 0.22, 0.6, rgb(255, 255, 255)}, rays = {0.07, 0.7}},
	HORROR = {bloom = {0.3, 16, 1.8}, color = {-0.14, 0.34, -0.55, rgb(205, 215, 200)}, rays = {0.01, 0.3}},
	NOIR = {bloom = {0.4, 20, 1.5}, color = {-0.02, 0.36, -1, rgb(255, 255, 255)}, rays = {0.04, 0.5}},
	FROST = {bloom = {0.9, 28, 1.2}, color = {0.03, 0.12, -0.15, rgb(200, 230, 255)}, rays = {0.08, 0.8}},
	CYBERPUNK = {bloom = {1.3, 30, 1}, color = {-0.03, 0.28, 0.35, rgb(235, 180, 255)}, rays = {0.03, 0.4}},
	GOLDEN = {bloom = {0.9, 32, 1.3}, color = {0.03, 0.16, 0.12, rgb(255, 214, 140)}, rays = {0.2, 0.9}},
	MIDNIGHT = {bloom = {0.8, 26, 1.1}, color = {-0.13, 0.3, -0.2, rgb(140, 160, 230)}, rays = {0.01, 0.3}},
	TOXIC = {bloom = {1.1, 28, 1.1}, color = {-0.02, 0.24, 0.2, rgb(190, 255, 160)}, rays = {0.04, 0.5}},
	OCEAN = {bloom = {0.7, 30, 1.3}, color = {0, 0.14, 0.1, rgb(160, 225, 255)}, rays = {0.1, 0.9}},
	SAKURA = {bloom = {1, 34, 1.1}, color = {0.04, 0.06, 0.18, rgb(255, 214, 232)}, rays = {0.1, 0.8}},
	DESERT = {bloom = {0.6, 22, 1.5}, color = {0.04, 0.2, -0.05, rgb(255, 222, 165)}, rays = {0.15, 0.7}},
	RETRO = {bloom = {0.6, 24, 1.4}, color = {0.02, 0.1, -0.3, rgb(255, 224, 180)}, rays = {0.06, 0.6}},
}
local SHADER_ORDER = {"OFF", "REALISTIC", "CINEMATIC", "ANIME", "NIGHT", "DREAM", "SUNSET", "VIVID", "HORROR", "NOIR", "FROST", "CYBERPUNK", "RETRO", "GOLDEN", "MIDNIGHT", "TOXIC", "OCEAN", "SAKURA", "DESERT"}

-- sky presets: time of day, atmosphere, stars and clouds
local SKIES = {
	SUNSET = {clock = 17.7, air = {0.34, rgb(255, 170, 120), rgb(150, 70, 90), 1.5, 2}, stars = 500, clouds = {0.6, 0.5, rgb(255, 180, 150)}},
	STARRY = {clock = 0, air = {0.22, rgb(40, 60, 120), rgb(10, 15, 40), 0, 1}, stars = 5000, clouds = {0.2, 0.2, rgb(60, 80, 130)}},
	PURPLE = {clock = 18.4, air = {0.36, rgb(190, 120, 255), rgb(60, 20, 120), 0.6, 2.2}, stars = 3000, clouds = {0.55, 0.45, rgb(180, 130, 230)}},
	BLOOD = {clock = 18, air = {0.42, rgb(190, 40, 40), rgb(60, 0, 10), 0.4, 2.5}, stars = 800, clouds = {0.75, 0.7, rgb(120, 25, 30)}},
	HEAVEN = {clock = 9.5, air = {0.3, rgb(255, 240, 205), rgb(255, 210, 130), 2.5, 1.5}, stars = 0, clouds = {0.7, 0.35, rgb(255, 250, 235)}},
	STORM = {clock = 13, air = {0.45, rgb(100, 112, 135), rgb(40, 45, 60), 0, 3}, stars = 0, clouds = {0.92, 0.8, rgb(70, 76, 92)}},
}
local SKY_ORDER = {"OFF", "SUNSET", "STARRY", "PURPLE", "BLOOD", "HEAVEN", "STORM"}

local function effect(key, class, on)
	local o = World[key]
	if not on then
		if o then o:Destroy() World[key] = nil end
		return nil
	end
	if not o or not o.Parent then
		o = Instance.new(class)
		o.Name = "ADAura_World_" .. key
		o.Parent = Lighting
		World[key] = o
	end
	return o
end

local function ours(o) return o.Name:sub(1, 7) == "ADAura_" end

-- put the game's sky back exactly where it was
local function restoreSky()
	for _, key in ipairs({"SkyObj", "Air", "Cloud"}) do
		if World[key] then World[key]:Destroy() World[key] = nil end
	end
	for o, parent in pairs(World.hidden or {}) do o.Parent = parent end
	World.hidden = nil
	if World.gameClouds then
		for _, prop in ipairs({"Cover", "Density", "Color"}) do release(World.gameClouds, prop) end
		World.gameClouds = nil
	end
	World.skyKey = nil
end

local function applySky()
	local preset = SKIES[Config.Sky]
	local id = Config.SkyboxId
	if not preset and id == "" then
		if World.skyKey then restoreSky() end
		return
	end
	local key = Config.Sky .. ":" .. id
	if World.skyKey ~= key then
		restoreSky()
		World.skyKey, World.hidden = key, {}
	end
	-- only one Sky / Atmosphere is used, so set the game's ones aside (restored later)
	for _, o in ipairs(Lighting:GetChildren()) do
		if not ours(o) and (o:IsA("Sky") or (preset and o:IsA("Atmosphere"))) then
			World.hidden[o] = Lighting
			o.Parent = nil
		end
	end
	local sky = effect("SkyObj", "Sky", true)
	sky.CelestialBodiesShown = true
	if preset then sky.StarCount = preset.stars end
	if id ~= "" then
		for _, face in ipairs({"SkyboxBk", "SkyboxDn", "SkyboxFt", "SkyboxLf", "SkyboxRt", "SkyboxUp"}) do
			sky[face] = "rbxassetid://" .. id
		end
	end
	if not preset then return end
	local air = effect("Air", "Atmosphere", true)
	air.Density = Config.NoFog and 0 or preset.air[1]
	air.Color, air.Decay, air.Glare = preset.air[2], preset.air[3], preset.air[4]
	air.Haze = Config.NoFog and 0 or preset.air[5]
	local terrain = workspace:FindFirstChildOfClass("Terrain")
	if terrain then
		local clouds = terrain:FindFirstChildOfClass("Clouds")
		if clouds and clouds ~= World.Cloud then
			World.gameClouds = clouds
			hold(clouds, "Cover", preset.clouds[1])
			hold(clouds, "Density", preset.clouds[2])
			hold(clouds, "Color", preset.clouds[3])
		else
			if not World.Cloud then
				World.Cloud = Instance.new("Clouds")
				World.Cloud.Name = "ADAura_Clouds"
				World.Cloud.Parent = terrain
			end
			World.Cloud.Cover, World.Cloud.Density, World.Cloud.Color = preset.clouds[1], preset.clouds[2], preset.clouds[3]
		end
	end
end

function World.apply()
	local full = Config.Fullbright
	set(full, Lighting, "Brightness", 2)
	set(full, Lighting, "Ambient", rgb(190, 190, 190))
	set(full, Lighting, "OutdoorAmbient", rgb(190, 190, 190))
	set(full, Lighting, "ExposureCompensation", 0)
	set(full or Config.NoShadows, Lighting, "GlobalShadows", false)
	set(Config.NoFog, Lighting, "FogStart", 100000)
	set(Config.NoFog, Lighting, "FogEnd", 100000)
	for _, o in ipairs(Lighting:GetChildren()) do
		if o:IsA("Atmosphere") and not ours(o) then
			set(Config.NoFog, o, "Density", 0)
			set(Config.NoFog, o, "Haze", 0)
		end
	end
	local preset = SKIES[Config.Sky]
	set(full or Config.CustomTime or preset ~= nil, Lighting, "ClockTime",
		Config.CustomTime and Config.ClockTime or preset and preset.clock or 14)
	applySky()
	local cam = workspace.CurrentCamera
	if not (Flight.active and Config.FlyZoom) then set(Config.CustomFOV, cam, "FieldOfView", Config.FOV) end

	local p, k = SHADERS[Config.Shader], Config.ShaderPower
	local bloom = effect("Bloom", "BloomEffect", p ~= nil)
	local color = effect("Color", "ColorCorrectionEffect", p ~= nil)
	local rays = effect("Rays", "SunRaysEffect", p ~= nil)
	if p then
		bloom.Intensity, bloom.Size, bloom.Threshold = p.bloom[1] * k, p.bloom[2], p.bloom[3]
		color.Brightness, color.Contrast, color.Saturation = p.color[1] * k, p.color[2] * k, p.color[3] * k
		color.TintColor = Color3.new(1, 1, 1):Lerp(p.color[4], min(k, 1))
		rays.Intensity, rays.Spread = p.rays[1] * k, p.rays[2]
	end
	local dof = effect("Depth", "DepthOfFieldEffect", Config.DepthBlur)
	if dof then dof.FocusDistance, dof.InFocusRadius, dof.FarIntensity, dof.NearIntensity = 20, 35, 0.35, 0 end
end

-- weather falling around your own character
local WEATHER = {
	SNOW = {color = rgb(245, 250, 255), size = 0.3, speed = 6, rate = 220, life = 9, height = 35, dir = "Bottom"},
	RAIN = {color = rgb(170, 200, 255), size = 0.12, speed = 60, rate = 500, life = 1.2, height = 35, dir = "Bottom"},
	PETALS = {color = rgb(255, 170, 205), size = 0.35, speed = 4, rate = 80, life = 9, height = 25, dir = "Bottom"},
	ASHES = {color = rgb(255, 130, 60), size = 0.2, speed = 3, rate = 120, life = 8, height = -4, dir = "Top"},
	FIREFLIES = {color = rgb(190, 255, 110), size = 0.22, speed = 1.5, rate = 50, life = 6, height = 3, dir = "Top"},
	BUBBLES = {color = rgb(170, 235, 255), size = 0.5, speed = 3, rate = 45, life = 7, height = -4, dir = "Top"},
}
World.WEATHER_ORDER = {"OFF", "SNOW", "RAIN", "PETALS", "ASHES", "FIREFLIES", "BUBBLES"}

local function weather(root)
	local w = WEATHER[Config.Weather]
	if not w or not root then
		if World.cloudPart then World.cloudPart:Destroy() World.cloudPart, World.weatherKey = nil, nil end
		return
	end
	if World.weatherKey ~= Config.Weather or not World.cloudPart or not World.cloudPart.Parent then
		if World.cloudPart then World.cloudPart:Destroy() end
		World.weatherKey = Config.Weather
		local p = fxPart(w.color, nil, V3(70, 1, 70))
		local e = Instance.new("ParticleEmitter")
		e.Texture, e.Color, e.Size = SPARK, ColorSequence.new(w.color), NS(w.size, w.size)
		e.Lifetime, e.Speed = NumberRange.new(w.life * 0.7, w.life), NumberRange.new(w.speed * 0.7, w.speed)
		e.Rate = w.rate * (Config.Phone and 0.4 or 1)
		e.EmissionDirection = Enum.NormalId[w.dir]
		e.SpreadAngle, e.LightEmission = Vector2.new(12, 12), 0.6
		e.Parent = p
		World.cloudPart = p
	end
	push(World.cloudPart, CF(root.Position + V3(0, w.height, 0)))
end

-- materials for YOUR character only; originals are restored
local SKINS = {
	FORCEFIELD = {"ForceField", 0}, NEON = {"Neon", 0}, GLASS = {"Glass", 0.4}, ICE = {"Ice", 0},
	GOLD = {"Metal", 0.35, rgb(255, 196, 50)}, CHROME = {"Metal", 0.7, rgb(215, 222, 235)},
	FOIL = {"Foil", 0.2}, MARBLE = {"Marble", 0}, WOOD = {"Wood", 0},
}
World.SKIN_ORDER = {"OFF", "FORCEFIELD", "NEON", "GLASS", "ICE", "GOLD", "CHROME", "FOIL", "MARBLE", "WOOD"}
local TINTS = {WHITE = rgb(245, 245, 250), BLACK = rgb(20, 18, 26), RED = rgb(235, 35, 55), BLUE = rgb(45, 130, 255), PINK = rgb(255, 110, 200), GREEN = rgb(60, 220, 110)}
World.TINT_ORDER = {"AURA", "WHITE", "BLACK", "RED", "BLUE", "PINK", "GREEN", "RAINBOW"}

function World.restoreSkin()
	for p, o in pairs(World.skinned or {}) do
		if p.Parent then p.Material, p.Color, p.Reflectance, p.Transparency = o[1], o[2], o[3], o[4] end
	end
	World.skinned = nil
	if World.outline then World.outline:Destroy() World.outline = nil end
end

local function skin(char)
	local info = SKINS[Config.Skin]
	if World.skinChar ~= char or (not info and World.skinned) then
		World.restoreSkin()
		World.skinChar = char
	end
	if not char then return end
	local aura = AURA_COLORS[targetMode] and AURA_COLORS[targetMode][1] or ELEMENTS[targetMode] and ELEMENTS[targetMode].main or rgb(60, 180, 255)
	local tint = TINTS[Config.SkinColor] or aura
	if Config.SkinColor == "RAINBOW" then tint = Color3.fromHSV(os.clock() * 0.2 % 1, 0.8, 1) end
	if info then
		World.skinned = World.skinned or {}
		for _, p in ipairs(char:GetDescendants()) do
			if p:IsA("BasePart") and p.Name ~= "HumanoidRootPart" then
				local o = World.skinned[p]
				if not o then o = {p.Material, p.Color, p.Reflectance, p.Transparency} World.skinned[p] = o end
				if o[4] < 1 then
					p.Material = Enum.Material[info[1]]
					p.Reflectance = info[2] < 0.3 and 0 or info[2]
					p.Color = info[3] or tint
					p.Transparency = max(Config.SkinAlpha, info[1] == "Glass" and 0.4 or o[4])
				end
			end
		end
	end
	if Config.SelfOutline then
		if not World.outline or World.outline.Parent ~= char then
			if World.outline then World.outline:Destroy() end
			World.outline = Instance.new("Highlight")
			World.outline.Name = "ADAura_SelfOutline"
			World.outline.Parent = char
		end
		World.outline.FillColor, World.outline.OutlineColor, World.outline.FillTransparency = tint, tint, 0.7
		World.outline.DepthMode = Enum.HighlightDepthMode.AlwaysOnTop
	elseif World.outline then
		World.outline:Destroy()
		World.outline = nil
	end
end

function World.update(dt)
	local char, _, root = getRig()
	weather(root)
	World.frames, World.since = World.frames + 1, World.since + dt
	if World.since >= 0.5 then
		World.fps = math.floor(World.frames / World.since + 0.5)
		World.frames, World.since = 0, 0
	end
	if World.label then
		World.label.Visible = Config.ShowFPS
		World.label.Text = "FPS " .. tostring(World.fps or "--")
	end
	World.timer = World.timer + dt
	if World.timer >= 0.1 then -- re-apply: games often overwrite lighting
		World.timer = 0
		World.apply()
		skin(char)
	end
end

function World.clear()
	restoreSky()
	World.restoreSkin()
	if World.cloudPart then World.cloudPart:Destroy() World.cloudPart = nil end
	for obj, props in pairs(World.saved) do
		for prop, value in pairs(props) do pcall(function() obj[prop] = value end) end
	end
	World.saved = {}
	for _, key in ipairs({"Bloom", "Color", "Rays", "Depth"}) do effect(key, "", false) end
end

World.SHADER_ORDER, World.SKY_ORDER = SHADER_ORDER, SKY_ORDER
end

track(RunService.RenderStepped:Connect(function(dt)
	local good, e = pcall(World.update, dt)
	if not good and os.clock() - (World.warned or 0) > 3 then
		World.warned = os.clock()
		warn("[ADAura] world: " .. tostring(e))
	end
end))

---------------------------------------------------------------- UI
local PURPLE, GOLD = rgb(22, 112, 215), rgb(66, 180, 255)
local BG, CARD, WHITE = rgb(8, 11, 18), rgb(16, 21, 33), rgb(226, 232, 244)

local function new(class, props, parent)
	local o = Instance.new(class)
	for k, v in pairs(props) do o[k] = v end
	o.Parent = parent
	return o
end
local function corner(o, r) new("UICorner", {CornerRadius = UDim.new(0, r or 8)}, o) end
local function tween(o, props, time_)
	TweenService:Create(o, TweenInfo.new(time_ or 0.22, Enum.EasingStyle.Quint, Enum.EasingDirection.Out), props):Play()
end

local old = PlayerGui:FindFirstChild("ADAuraGui")
if old then old:Destroy() end
local gui = new("ScreenGui", {Name = "ADAuraGui", ResetOnSpawn = false, DisplayOrder = 50, ZIndexBehavior = Enum.ZIndexBehavior.Sibling}, PlayerGui)

local function button(parent, props)
	local b = new("TextButton", {
		AutoButtonColor = false, BackgroundColor3 = CARD, TextColor3 = WHITE,
		Font = Enum.Font.GothamBold, TextSize = 13, BorderSizePixel = 0,
	}, parent)
	for k, v in pairs(props) do b[k] = v end
	corner(b)
	return b
end

local INK, PANEL = rgb(7, 9, 15), rgb(10, 14, 24)
local main = new("Frame", {Size = UDim2.fromOffset(580, 350), Position = UDim2.fromScale(0.5, 0.5), AnchorPoint = Vector2.new(0.5, 0.5), BackgroundColor3 = INK, BackgroundTransparency = 0.04, BorderSizePixel = 0, Active = true}, gui)
corner(main, 18)
local stroke = new("UIStroke", {Color = rgb(255, 255, 255), Thickness = 2}, main)
local strokeGradient = new("UIGradient", {Color = ColorSequence.new(PURPLE, GOLD), Rotation = 35}, stroke)
local cam = workspace.CurrentCamera
local baseScale = min(1, (cam.ViewportSize.Y - 24) / 360, (cam.ViewportSize.X - 16) / 590)
local scale = new("UIScale", {Scale = baseScale * 0.7}, main)
tween(scale, {Scale = baseScale}, 0.4)

local rail = new("Frame", {Size = UDim2.new(0, 104, 1, -16), Position = UDim2.fromOffset(8, 8), BackgroundColor3 = PANEL, BorderSizePixel = 0}, main)
corner(rail, 14)
local top = new("Frame", {Size = UDim2.new(1, -120, 0, 44), Position = UDim2.fromOffset(120, 0), BackgroundTransparency = 1, Active = true}, main)
local title = new("TextLabel", {Size = UDim2.new(1, -80, 0, 22), Position = UDim2.fromOffset(4, 6), BackgroundTransparency = 1, Text = "✦ ASTRAL", Font = Enum.Font.GothamBlack, TextSize = 18, TextColor3 = GOLD, TextXAlignment = Enum.TextXAlignment.Left}, top)
local status = new("TextLabel", {Size = UDim2.new(1, -80, 0, 14), Position = UDim2.fromOffset(4, 28), BackgroundTransparency = 1, Text = "● ACTIVE: OFF", Font = Enum.Font.Gotham, TextSize = 11, TextColor3 = rgb(150, 140, 170), TextXAlignment = Enum.TextXAlignment.Left}, top)
local minBtn = button(top, {Text = "—", Size = UDim2.fromOffset(30, 30), Position = UDim2.new(1, -74, 0, 8)})
local closeBtn = button(top, {Text = "X", Size = UDim2.fromOffset(30, 30), Position = UDim2.new(1, -38, 0, 8), BackgroundColor3 = rgb(90, 30, 45)})
local opener = button(gui, {Text = "✦ ASTRAL", Size = UDim2.fromOffset(96, 40), Position = UDim2.new(0, 12, 0.4, 0), Visible = false, TextColor3 = GOLD})
new("UIStroke", {Color = PURPLE, Thickness = 2, ApplyStrokeMode = Enum.ApplyStrokeMode.Border}, opener)

track(minBtn.Activated:Connect(function() main.Visible = false opener.Visible = true end))
track(opener.Activated:Connect(function()
	main.Visible = true
	opener.Visible = false
	scale.Scale = baseScale * 0.7
	tween(scale, {Scale = baseScale})
end))

local dragInput, dragStart, startPos, sliding
track(top.InputBegan:Connect(function(i)
	if i.UserInputType == Enum.UserInputType.MouseButton1 or i.UserInputType == Enum.UserInputType.Touch then
		dragInput, dragStart, startPos = i, i.Position, main.Position
	end
end))
track(UIS.InputChanged:Connect(function(i)
	local mouse = i.UserInputType == Enum.UserInputType.MouseMovement
	if sliding and (i == sliding.input or mouse) then sliding.set(i.Position.X) end
	if dragInput and (i == dragInput or (mouse and dragInput.UserInputType == Enum.UserInputType.MouseButton1)) then
		local d = i.Position - dragStart
		main.Position = UDim2.new(startPos.X.Scale, startPos.X.Offset + d.X, startPos.Y.Scale, startPos.Y.Offset + d.Y)
	end
end))
track(UIS.InputEnded:Connect(function(i)
	if i == dragInput or i.UserInputType == Enum.UserInputType.MouseButton1 then dragInput = nil end
	if sliding and (i == sliding.input or i.UserInputType == Enum.UserInputType.MouseButton1) then
		sliding.page.ScrollingEnabled = true
		sliding = nil
	end
end))

local holder = new("Frame", {Size = UDim2.new(1, -128, 1, -56), Position = UDim2.fromOffset(120, 48), BackgroundTransparency = 1, ClipsDescendants = true}, main)
local pages, tabs = {}, {}

local function showTab(name)
	for n, p in pairs(pages) do
		p.Visible = n == name
		tween(tabs[n], {BackgroundColor3 = n == name and PURPLE or PANEL})
	end
	pages[name].Position = UDim2.fromOffset(0, 30)
	tween(pages[name], {Position = UDim2.fromOffset(0, 0)}, 0.3)
end

local columns = {}
local railY = 8
local function railHeading(text)
	new("TextLabel", {Text = text, Size = UDim2.new(1, -16, 0, 14), Position = UDim2.fromOffset(10, railY), BackgroundTransparency = 1, TextColor3 = rgb(92, 104, 132), Font = Enum.Font.GothamBold, TextSize = 9, TextXAlignment = Enum.TextXAlignment.Left}, rail)
	railY = railY + 15
end
for _, category in ipairs({{"AURA", {"Auras", "Armor"}}, {"VISUALS", {"Visuals", "World", "Skins"}}, {"MISC", {"Chat", "Fun", "Settings"}}}) do
	railHeading(category[1])
	for _, name in ipairs(category[2]) do
		tabs[name] = button(rail, {Text = "   " .. (name == "Skins" and "Materials" or name), Size = UDim2.new(1, -12, 0, 30), Position = UDim2.fromOffset(6, railY), TextSize = 12, BackgroundColor3 = PANEL, TextXAlignment = Enum.TextXAlignment.Left})
		railY = railY + 33
		local page = new("ScrollingFrame", {Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1, BorderSizePixel = 0, ScrollBarThickness = 3, ScrollBarImageColor3 = GOLD, CanvasSize = UDim2.new(), AutomaticCanvasSize = Enum.AutomaticSize.Y, Visible = false}, holder)
		columns[name] = {weight = {0, 0}}
		for c = 1, 2 do
			local column = new("Frame", {Size = UDim2.new(0.5, -6, 0, 0), Position = UDim2.new(0.5 * (c - 1), c == 1 and 0 or 2, 0, 2), AutomaticSize = Enum.AutomaticSize.Y, BackgroundTransparency = 1}, page)
			new("UIListLayout", {Padding = UDim.new(0, 8), SortOrder = Enum.SortOrder.LayoutOrder}, column)
			columns[name][c] = column
		end
		pages[name] = page
		track(tabs[name].Activated:Connect(function() showTab(name) end))
	end
end

local order = 0
local function nextOrder() order = order + 1 return order end

-- every aura keeps its own settings
local PROFILE_KEYS = {"Intensity", "Speed", "WingSize", "Amount", "Wings", "Pose", "Halo", "Horns"}
local isProfileKey, profiles, redraws, selected = {}, {}, {}, nil
local defaults = {}
for _, key in ipairs(PROFILE_KEYS) do isProfileKey[key], defaults[key] = true, Config[key] end
local function saveProfile(key)
	if selected and isProfileKey[key] then profiles[selected][key] = Config[key] end
end
local function loadProfile(mode)
	if mode == "OFF" then return end
	selected = mode
	if not profiles[mode] then profiles[mode] = table.clone(defaults) end
	for _, key in ipairs(PROFILE_KEYS) do Config[key] = profiles[mode][key] end
	for _, draw in ipairs(redraws) do draw() end
end

local modeButtons = {}
local syncArmorButtons, profileHeader, haloRow, hornRow
local function modeColor(m)
	return ELEMENTS[m] and ELEMENTS[m].main or m == "ANGEL" and GOLD or m == "DEMON" and rgb(255, 60, 70) or rgb(150, 140, 170)
end
local function setMode(m)
	local changed = m ~= targetMode
	targetMode = m
	-- Keep the armor theme matched to the active aura.
	if m ~= "OFF" then
		Config.ArmorMode = m
		if syncArmorButtons then syncArmorButtons() end
		Config.Armor = true
		if armorCurrent and armorCurrent.mode == m and not armorCurrent.broken then
			armorCurrent.anim, armorCurrent.landed = 0, false
		end
		loadProfile(m)
		if changed then Pose.summon() end
		profileHeader.Text = "SETTINGS OF " .. m
		haloRow.Visible, hornRow.Visible = m == "ANGEL", m == "DEMON"
	end
	status.Text = "● ACTIVE: " .. m
	local color = modeColor(m)
	tween(status, {TextColor3 = color})
	tween(title, {TextColor3 = m == "OFF" and GOLD or color})
	strokeGradient.Color = ColorSequence.new(PURPLE, m == "OFF" and GOLD or color)
	for _, rec in ipairs(modeButtons) do
		tween(rec.b, {BackgroundColor3 = rec.m == m and PURPLE or CARD})
	end
end

local groups = {} -- current group box of every page
local function group(page, title_, weight)
	local col = columns[page]
	local c = col.weight[1] <= col.weight[2] and 1 or 2
	col.weight[c] = col.weight[c] + (weight or 4)
	local box = new("Frame", {Size = UDim2.new(1, 0, 0, 0), AutomaticSize = Enum.AutomaticSize.Y, BackgroundColor3 = CARD, BorderSizePixel = 0, LayoutOrder = nextOrder()}, col[c])
	corner(box, 6)
	new("UIStroke", {Color = rgb(32, 42, 64), Thickness = 1}, box)
	new("UIPadding", {PaddingTop = UDim.new(0, 6), PaddingBottom = UDim.new(0, 8), PaddingLeft = UDim.new(0, 8), PaddingRight = UDim.new(0, 8)}, box)
	new("UIListLayout", {Padding = UDim.new(0, 5), SortOrder = Enum.SortOrder.LayoutOrder}, box)
	local head = new("TextLabel", {Text = title_, Size = UDim2.new(1, 0, 0, 18), BackgroundTransparency = 1, TextColor3 = GOLD, Font = Enum.Font.GothamBold, TextSize = 11, TextXAlignment = Enum.TextXAlignment.Left, LayoutOrder = nextOrder()}, box)
	groups[page] = box
	return head
end
local function host(page)
	if not groups[page] then group(page, string.upper(page)) end
	return groups[page]
end
local function label(page, text, weight)
	return group(page, text, weight)
end
-- a two column grid of small buttons inside the current group
local function buttonGrid(page)
	local g = new("Frame", {Size = UDim2.new(1, 0, 0, 0), AutomaticSize = Enum.AutomaticSize.Y, BackgroundTransparency = 1, LayoutOrder = nextOrder()}, host(page))
	new("UIGridLayout", {CellSize = UDim2.new(0.5, -3, 0, 28), CellPadding = UDim2.fromOffset(5, 5), SortOrder = Enum.SortOrder.LayoutOrder}, g)
	return g
end

local function toggle(page, text, key)
	local b = button(host(page), {Text = "", Size = UDim2.new(1, 0, 0, 28), BackgroundTransparency = 1, LayoutOrder = nextOrder()})
	new("TextLabel", {Text = text, Size = UDim2.new(1, -46, 1, 0), Position = UDim2.fromOffset(0, 0), BackgroundTransparency = 1, TextColor3 = WHITE, Font = Enum.Font.GothamMedium, TextSize = 12, TextWrapped = true, TextXAlignment = Enum.TextXAlignment.Left}, b)
	local sw = new("Frame", {Size = UDim2.fromOffset(38, 20), Position = UDim2.new(1, -38, 0.5, -10), BorderSizePixel = 0}, b)
	corner(sw, 10)
	local knob = new("Frame", {Size = UDim2.fromOffset(16, 16), BackgroundColor3 = WHITE, BorderSizePixel = 0}, sw)
	corner(knob, 8)
	local function draw()
		tween(sw, {BackgroundColor3 = Config[key] and GOLD or rgb(65, 58, 82)})
		tween(knob, {Position = UDim2.fromOffset(Config[key] and 22 or 2, 2)})
	end
	draw()
	table.insert(redraws, draw)
	track(b.Activated:Connect(function() Config[key] = not Config[key] saveProfile(key) draw() end))
	return b
end

local function slider(page, text, key, lo, hi)
	local box = new("Frame", {Size = UDim2.new(1, 0, 0, 42), BackgroundTransparency = 1, BorderSizePixel = 0, LayoutOrder = nextOrder()}, host(page))
	corner(box)
	local label = new("TextLabel", {Size = UDim2.new(1, 0, 0, 18), Position = UDim2.fromOffset(0, 0), BackgroundTransparency = 1, TextColor3 = WHITE, Font = Enum.Font.Gotham, TextSize = 12, TextXAlignment = Enum.TextXAlignment.Left}, box)
	local hitbox = new("TextButton", {Text = "", BackgroundTransparency = 1, Size = UDim2.new(1, -12, 0, 22), Position = UDim2.fromOffset(6, 19)}, box)
	local bar = new("Frame", {Size = UDim2.new(1, 0, 0, 6), Position = UDim2.new(0, 0, 0.5, -3), BackgroundColor3 = rgb(65, 58, 82), BorderSizePixel = 0}, hitbox)
	corner(bar, 3)
	local fill = new("Frame", {BackgroundColor3 = PURPLE, BorderSizePixel = 0}, bar)
	corner(fill, 3)
	local knob = new("Frame", {Size = UDim2.fromOffset(14, 14), AnchorPoint = Vector2.new(0.5, 0.5), BackgroundColor3 = GOLD, BorderSizePixel = 0}, bar)
	corner(knob, 7)
	local function draw()
		local q = (Config[key] - lo) / (hi - lo)
		fill.Size = UDim2.fromScale(q, 1)
		knob.Position = UDim2.fromScale(q, 0.5)
		label.Text = string.format("%s: %.2f", text, Config[key])
	end
	local function set(x)
		local q = math.clamp((x - bar.AbsolutePosition.X) / max(bar.AbsoluteSize.X, 1), 0, 1)
		Config[key] = math.floor((lo + (hi - lo) * q) * 20 + 0.5) / 20
		saveProfile(key)
		draw()
	end
	draw()
	table.insert(redraws, draw)
	track(hitbox.InputBegan:Connect(function(i)
		if i.UserInputType == Enum.UserInputType.MouseButton1 or i.UserInputType == Enum.UserInputType.Touch then
			sliding = {input = i, set = set, page = pages[page]}
			pages[page].ScrollingEnabled = false
			set(i.Position.X)
		end
	end))
end

local armorModeButtons = {}
local function armorModeButton(mode, title)
	local b = button(host("Armor"), {Text = title, Size = UDim2.new(1, 0, 0, 28), LayoutOrder = nextOrder()})
	table.insert(armorModeButtons, {b = b, mode = mode})
	track(b.Activated:Connect(function()
		Config.ArmorMode = mode
		syncArmorButtons()
	end))
end

function syncArmorButtons()
	for _, rec in ipairs(armorModeButtons) do
		tween(rec.b, {BackgroundColor3 = rec.mode == Config.ArmorMode and PURPLE or CARD})
	end
end

armorModeButton("ANGEL", "ANGEL ARMOR")
armorModeButton("DEMON", "DEMON ARMOR")
for _, name in ipairs(ELEMENT_ORDER) do armorModeButton(name, name .. " ARMOR") end
syncArmorButtons()
toggle("Armor", "Enable Armor", "Armor")
toggle("Armor", "Fine Engravings & Details", "ArmorDetails")
toggle("Armor", "Armor Glow", "ArmorGlow")
slider("Armor", "Armor Scale", "ArmorSize", 0.7, 1.4)
toggle("Armor", "Break on Impact", "ArmorBreak")
local testBreak = button(host("Armor"), {Text = "TEST: BREAK ARMOR", Size = UDim2.new(1, 0, 0, 28), LayoutOrder = nextOrder()})
track(testBreak.Activated:Connect(function() shatterArmor(armorCurrent, 1) end))
toggle("Armor", "Cape", "Cape")
toggle("Armor", "Chains & Pendants", "Chains")

-- AURAS: cards on top, settings of the chosen aura below
label("Auras", "SELECT AURA", 6)
local grid = buttonGrid("Auras")
local cards = {"OFF", "ANGEL", "DEMON"}
for _, name in ipairs(ELEMENT_ORDER) do table.insert(cards, name) end
for i, mode in ipairs(cards) do
	local b = button(grid, {Text = mode, LayoutOrder = i, TextSize = 12})
	new("UIStroke", {Color = modeColor(mode), Thickness = 1.5, ApplyStrokeMode = Enum.ApplyStrokeMode.Border}, b)
	table.insert(modeButtons, {b = b, m = mode})
	track(b.Activated:Connect(function() setMode(mode) end))
end
profileHeader = label("Auras", "CHOOSE AN AURA", 9)
toggle("Auras", "Wings", "Wings")
toggle("Auras", "Character Pose Animation", "Pose")
haloRow = toggle("Auras", "Halo", "Halo")
hornRow = toggle("Auras", "Horns", "Horns")
haloRow.Visible, hornRow.Visible = false, false
slider("Auras", "Aura Intensity", "Intensity", 0.2, 2)
slider("Auras", "Animation Speed", "Speed", 0.2, 2.5)
slider("Auras", "Wing Size", "WingSize", 0.5, 1.6)
slider("Auras", "Particle Amount", "Amount", 0, 2)

toggle("Visuals", "Meditation (stand still)", "Meditate")
toggle("Visuals", "Glowing Footprints", "Footprints")
toggle("Visuals", "Ghost Trail (run)", "Ghost")
toggle("Visuals", "Outline Glow", "Outline")
toggle("Visuals", "Dragon Companion", "Spirit")
toggle("Visuals", "Energy Rings", "Rings")
toggle("Visuals", "Title Above Head", "NameTitle")
toggle("Visuals", "Sky Color Tint", "SkyTint")
toggle("Visuals", "Rainbow Aura", "Rainbow")
toggle("Visuals", "Flight Camera Zoom", "FlyZoom")
toggle("Visuals", "Wing Trails", "WingTrails")
toggle("Visuals", "Ground Circle", "Ground")
toggle("Visuals", "Particle Effects", "Particles")
toggle("Visuals", "Glow", "Glow")
toggle("Visuals", "Extra Effects", "Effects")
toggle("Visuals", "Camera Shake", "Shake")

do
label("World", "BASIC")
toggle("World", "Fullbright", "Fullbright")
toggle("World", "No Fog", "NoFog")
toggle("World", "No Shadows", "NoShadows")
toggle("World", "Custom Time", "CustomTime")
slider("World", "Time of Day", "ClockTime", 0, 24)
toggle("World", "Custom FOV", "CustomFOV")
slider("World", "Field of View", "FOV", 50, 110)
toggle("World", "FPS Counter", "ShowFPS")
label("World", "SHADERS")
local shaderGrid = buttonGrid("World")
local shaderButtons = {}
for i, name in ipairs(World.SHADER_ORDER) do
	local b = button(shaderGrid, {Text = name == "OFF" and "NO SHADER" or name, LayoutOrder = i, TextSize = 11})
	shaderButtons[name] = b
	b.BackgroundColor3 = name == Config.Shader and PURPLE or CARD
	track(b.Activated:Connect(function()
		Config.Shader = name
		for n, other in pairs(shaderButtons) do tween(other, {BackgroundColor3 = n == name and PURPLE or CARD}) end
	end))
end
slider("World", "Shader Power", "ShaderPower", 0.2, 2)
toggle("World", "Depth Blur", "DepthBlur")
label("World", "SKY")
local skyGrid = buttonGrid("World")
local skyButtons = {}
for i, name in ipairs(World.SKY_ORDER) do
	local b = button(skyGrid, {Text = name == "OFF" and "GAME SKY" or name .. " SKY", LayoutOrder = i, TextSize = 11})
	skyButtons[name] = b
	b.BackgroundColor3 = name == Config.Sky and PURPLE or CARD
	track(b.Activated:Connect(function()
		Config.Sky = name
		for n, other in pairs(skyButtons) do tween(other, {BackgroundColor3 = n == name and PURPLE or CARD}) end
	end))
end
local idBox = new("TextBox", {Size = UDim2.new(1, 0, 0, 30), BackgroundColor3 = INK, BorderSizePixel = 0, TextColor3 = WHITE, Font = Enum.Font.Gotham, TextSize = 12, ClearTextOnFocus = false, Text = "", PlaceholderText = "Skybox image ID (empty = off)", LayoutOrder = nextOrder()}, host("World"))
corner(idBox)
track(idBox.FocusLost:Connect(function()
	Config.SkyboxId = idBox.Text:match("%d+") or ""
	idBox.Text = Config.SkyboxId
end))
World.label = new("TextLabel", {Size = UDim2.fromOffset(80, 24), Position = UDim2.new(0, 12, 0.4, 46), BackgroundColor3 = BG, TextColor3 = GOLD, Font = Enum.Font.GothamBold, TextSize = 12, Visible = false}, gui)
corner(World.label)

end
do
local function action(parent, text, order_, fn)
	local b = button(parent, {Text = text, LayoutOrder = order_, TextSize = 12})
	track(b.Activated:Connect(fn))
	return b
end
label("Fun", "EMOTES (stand still, aura on)")
local emoteGrid = buttonGrid("Fun")
for i, name in ipairs({"PRAY", "BOW", "CHEER", "SALUTE"}) do
	action(emoteGrid, name, i, function() Pose.emote = name end)
end
action(emoteGrid, "STOP EMOTE", 5, function() Pose.emote = nil end)
label("Fun", "TOOLS")
local toolGrid = buttonGrid("Fun")
local auraList = {"ANGEL", "DEMON", "FIRE", "ICE", "STORM", "VOID", "NATURE", "FEMBOY"}
action(toolGrid, "RANDOM AURA", 1, function()
	local pick = auraList[math.floor(rng:NextNumber(1, #auraList + 0.999))]
	setMode(pick or "ANGEL")
end)
action(toolGrid, "PHOTO MODE", 2, function()
	Skills.photo = true
	main.Visible, opener.Visible = false, true
end)
action(toolGrid, "RESET VISUALS", 3, function()
	for _, key in ipairs({"Footprints", "Ghost", "Outline", "Spirit", "NameTitle", "SkyTint", "Rainbow", "Meditate", "Fullbright", "NoFog", "NoShadows", "CustomTime", "CustomFOV", "DepthBlur", "Crosshair", "AutoCycle"}) do
		Config[key] = false
	end
	Config.Shader, Config.Sky = "OFF", "OFF"
	for _, draw in ipairs(redraws) do draw() end
end)
toggle("Fun", "Auto Cycle Auras", "AutoCycle")
toggle("Fun", "Crosshair", "Crosshair")
track(opener.Activated:Connect(function() Skills.photo = false end))
local dot = new("Frame", {Size = UDim2.fromOffset(6, 6), Position = UDim2.fromScale(0.5, 0.5), AnchorPoint = Vector2.new(0.5, 0.5), BackgroundColor3 = WHITE, BorderSizePixel = 0, Visible = false}, gui)
corner(dot, 3)
local nextCycle, cycleIndex = 0, 0
track(RunService.RenderStepped:Connect(function()
	dot.Visible = Config.Crosshair
	if Config.AutoCycle and not Flight.active and os.clock() >= nextCycle then
		nextCycle, cycleIndex = os.clock() + 10, cycleIndex % #auraList + 1
		setMode(auraList[cycleIndex])
	end
end))

end

do
local function choices(page, key, order_, names)
	local g, list = buttonGrid(page), {}
	for i, name in ipairs(order_) do
		local b = button(g, {Text = names and names(name) or name, LayoutOrder = i, TextSize = 10, BackgroundColor3 = INK})
		list[name] = b
		track(b.Activated:Connect(function() Config[key] = name for _, draw in ipairs(redraws) do draw() end end))
	end
	table.insert(redraws, function()
		for name, b in pairs(list) do b.BackgroundColor3 = Config[key] == name and PURPLE or INK end
	end)
	for name, b in pairs(list) do b.BackgroundColor3 = Config[key] == name and PURPLE or INK end
end
label("World", "WEATHER", 6)
choices("World", "Weather", World.WEATHER_ORDER, function(n) return n == "OFF" and "NO WEATHER" or n end)
label("Skins", "MY MATERIAL", 7)
choices("Skins", "Skin", World.SKIN_ORDER, function(n) return n == "OFF" and "NORMAL" or n end)
label("Skins", "COLOR", 6)
choices("Skins", "SkinColor", World.TINT_ORDER)
slider("Skins", "Transparency", "SkinAlpha", 0, 0.9)
toggle("Skins", "My outline through walls", "SelfOutline")
end

do
local TextChatService = game:GetService("TextChatService")
local panel = new("Frame", {Size = UDim2.new(1, -8, 0, 280), BackgroundColor3 = CARD, BorderSizePixel = 0}, pages["Chat"])
corner(panel, 6)
new("UIStroke", {Color = rgb(32, 42, 64), Thickness = 1}, panel)
local log = new("ScrollingFrame", {Size = UDim2.new(1, -16, 1, -48), Position = UDim2.fromOffset(8, 6), BackgroundTransparency = 1, BorderSizePixel = 0, ScrollBarThickness = 3, CanvasSize = UDim2.new(), AutomaticCanvasSize = Enum.AutomaticSize.Y}, panel)
new("UIListLayout", {Padding = UDim.new(0, 3), SortOrder = Enum.SortOrder.LayoutOrder}, log)
local input = new("TextBox", {Size = UDim2.new(1, -94, 0, 30), Position = UDim2.new(0, 8, 1, -36), BackgroundColor3 = INK, BorderSizePixel = 0, TextColor3 = WHITE, Font = Enum.Font.Gotham, TextSize = 13, ClearTextOnFocus = false, Text = "", PlaceholderText = "Message...", TextXAlignment = Enum.TextXAlignment.Left}, panel)
corner(input)
local send = button(panel, {Text = "SEND", Size = UDim2.fromOffset(72, 30), Position = UDim2.new(1, -80, 1, -36), BackgroundColor3 = PURPLE})
local lines, byId, total = {}, {}, 0
local function add(text, color, id)
	if id and byId[id] then byId[id].Text = text return end
	total = total + 1
	local line = new("TextLabel", {Size = UDim2.new(1, -6, 0, 0), AutomaticSize = Enum.AutomaticSize.Y, BackgroundTransparency = 1, TextWrapped = true, RichText = false, Text = text, TextColor3 = color or WHITE, Font = Enum.Font.Gotham, TextSize = 12, TextXAlignment = Enum.TextXAlignment.Left, LayoutOrder = total}, log)
	table.insert(lines, {label = line, id = id})
	if id then byId[id] = line end
	if #lines > 40 then
		local oldest = table.remove(lines, 1)
		if oldest.id then byId[oldest.id] = nil end
		oldest.label:Destroy()
	end
	log.CanvasPosition = Vector2.new(0, 100000)
end
-- swear filter: checks the start of every word, so normal words like "хлеба" or "себя" pass
local ROOTS = {"хуй", "хуе", "хуё", "хуя", "хуи", "пизд", "бля", "ебат", "ебан", "ебал", "ебут", "ебуч", "еблан", "ёб", "сука", "суки", "суку", "сучк", "пидор", "пидар", "пидр", "мудак", "мудил", "гандон", "залуп", "fuck", "shit", "bitch"}
local PREFIXES = {"", "на", "по", "за", "вы", "от", "у", "до", "пере", "раз", "при", "про", "съ", "с", "о"}
local function lowerRu(text)
	local out = {}
	for _, c in utf8.codes(text) do
		if c >= 0x410 and c <= 0x42F then c = c + 32 elseif c == 0x401 then c = 0x451 end
		table.insert(out, utf8.char(c))
	end
	return string.lower(table.concat(out))
end
local function isSwear(text)
	for word in lowerRu(text):gmatch("[^%s%p%d]+") do
		for _, root in ipairs(ROOTS) do
			for _, prefix in ipairs(PREFIXES) do
				local start = prefix .. root
				if word:sub(1, #start) == start then return true end
			end
		end
	end
	return false
end
local function submit()
	local text = input.Text
	if text:match("^%s*$") then return end
	input.Text = ""
	local valid = utf8.len(text) ~= nil
	if Config.SwearKick and valid and isSwear(text) then -- the message is not sent
		LP:Kick("Ошибка 269: не матерись!")
		return
	end
	task.spawn(function()
		local good = pcall(function()
			TextChatService:WaitForChild("TextChannels", 3):WaitForChild("RBXGeneral", 3):SendAsync(text)
		end)
		if not good then add("Chat is not available in this game.", rgb(255, 110, 110)) end
	end)
end
track(send.Activated:Connect(submit))
track(input.FocusLost:Connect(function(enter) if enter then submit() end end))
local good = pcall(function()
	track(TextChatService.MessageReceived:Connect(function(message)
		local source = message.TextSource
		local name = source and source.Name or "System"
		add(name .. ": " .. message.Text, source and WHITE or rgb(120, 180, 255), message.MessageId ~= "" and message.MessageId or nil)
	end))
end)
add(good and "Roblox chat connected. Messages are filtered by Roblox." or "Chat is not available here.", GOLD)
end

toggle("Settings", "Phone Mode (less lag)", "Phone")
toggle("Settings", "Kick for swearing", "SwearKick")
toggle("Settings", "Wing Animation", "WingAnim")
toggle("Settings", "Wing Micro Detail", "WingDetails")

local function holdButton(text, y, key)
	local b = button(gui, {Text = text, Size = UDim2.fromOffset(64, 52), Position = UDim2.new(1, -170, 0.5, y), Visible = false, TextColor3 = GOLD, TextSize = 14})
	local held
	track(b.InputBegan:Connect(function(i)
		if i.UserInputType == Enum.UserInputType.MouseButton1 or i.UserInputType == Enum.UserInputType.Touch then
			held, Flight[key] = i, true
		end
	end))
	track(UIS.InputEnded:Connect(function(i)
		if held and (i == held or i.UserInputType == Enum.UserInputType.MouseButton1) then
			held, Flight[key] = nil, false
		end
	end))
	return b
end
local flyBtn = button(gui, {Text = "FLY", Size = UDim2.fromOffset(64, 40), Position = UDim2.new(1, -170, 0.5, -24), Visible = false, TextColor3 = GOLD, TextSize = 15})
new("UIStroke", {Color = PURPLE, Thickness = 2, ApplyStrokeMode = Enum.ApplyStrokeMode.Border}, flyBtn)
local upBtn, downBtn = holdButton("UP", -84, "up"), holdButton("DOWN", 24, "down")
local canFly = false
local function toggleFly()
	if Flight.active then
		Flight.stop()
	elseif canFly then
		local _, hum, root = getRig()
		if root then Flight.start(root, hum) end
	end
end
do
local skillButtons = {}
for slot = 1, 3 do
	local b = button(gui, {Text = "", Size = UDim2.fromOffset(92, 48), Position = UDim2.new(1, -270, 0.5, -84 + (slot - 1) * 54), Visible = false, TextSize = 11, TextWrapped = true, BackgroundTransparency = 0.15})
	new("UIStroke", {Color = GOLD, Thickness = 2, ApplyStrokeMode = Enum.ApplyStrokeMode.Border}, b)
	track(b.Activated:Connect(function() Skills.use(slot) end))
	skillButtons[slot] = b
end
local KEYS = {[Enum.KeyCode.G] = 1, [Enum.KeyCode.H] = 2, [Enum.KeyCode.J] = 3}
track(UIS.InputBegan:Connect(function(i, processed)
	if not processed and KEYS[i.KeyCode] then Skills.use(KEYS[i.KeyCode]) end
end))
track(RunService.RenderStepped:Connect(function()
	local list = Skills.list(targetMode)
	for slot, b in ipairs(skillButtons) do
		b.Visible = list ~= nil and not Skills.photo
		if list then
			local left = Skills.cooldowns[slot] - (os.clock() - Skills.times[slot])
			b.Text = left > 0 and tostring(math.ceil(left)) or list[slot].name
			b.TextColor3 = auraColor(targetMode)
		end
	end
end))
end
function Flight.refresh(can)
	canFly = can
	flyBtn.Visible = can
	flyBtn.Text = Flight.active and "LAND" or "FLY"
	upBtn.Visible, downBtn.Visible = Flight.active, Flight.active
end
track(flyBtn.Activated:Connect(toggleFly))
track(UIS.InputBegan:Connect(function(i, processed)
	if not processed and i.KeyCode == Enum.KeyCode.F then toggleFly() end
end))
slider("Settings", "Fly Speed", "FlySpeed", 20, 100)

local function unload()
	Flight.stop()
	targetMode = "OFF"
	for _, c in ipairs(conns) do c:Disconnect() end
	table.clear(conns)
	destroyAura()
	destroyArmor()
	Pose.restore()
	Visuals.clear()
	World.clear()
	FX.clear()
	gui:Destroy()
	env.__ADAuraUnload = nil
end
env.__ADAuraUnload = unload
track(closeBtn.Activated:Connect(unload))

showTab("Auras")
setMode("OFF")

end)

if not ok then warn("[ADAura] " .. tostring(err)) end
