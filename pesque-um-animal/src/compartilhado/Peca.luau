--!nonstrict
--[[
	Atalho para criar peças decorativas (sem colisão). Usado pelos cenários e pelas cinemáticas.
	Formas simples: bloco, cil (em pé), cilX (deitado), bola, elip, cunha.
	Formas em malha: as da tabela RESERVA. No cliente, Peca.Buscar(forma) entrega o MeshPart pronto para clonar;
	enquanto ele não existe, entra a forma simples indicada aqui.
]]

local V3, CF, ANG, rad = Vector3.new, CFrame.new, CFrame.Angles, math.rad

local Peca = { Buscar = nil :: ((string) -> MeshPart?)? }
local RESERVA = {
	gota = "bola", caco = "bloco", caco2 = "bloco", caco3 = "bloco", tufo = "bloco", moeda = "cil", chama = "bloco", pena = "bloco",
	estrela = "bloco", degrau = "bloco", nota = "bloco", peixe = "bloco", coroa = "bloco", jorro = "bloco",
}
Peca.Reserva = RESERVA

local function cor(c)
	return if type(c) == "string" then Color3.fromHex(c) else c
end

--[[ opções: Mat, Transp, Reflexo, Sombra, Nome, Pai, Solda (peça base: vira peça soldada, com CF relativo a ela) ]]
function Peca.Nova(forma: string, tam: Vector3, cf: CFrame, c, o): BasePart
	o = o or {}
	local p: any
	local molde = Peca.Buscar and Peca.Buscar(forma)
	if molde then
		p = molde:Clone()
	else
		forma = RESERVA[forma] or forma
	end
	if molde then
		p.Reflectance = 0
	elseif forma == "cunha" then
		p = Instance.new("WedgePart")
	else
		p = Instance.new("Part")
		if forma == "cil" or forma == "cilX" then
			p.Shape = Enum.PartType.Cylinder
		elseif forma == "bola" then
			p.Shape = Enum.PartType.Ball
		end
	end
	p.Name = o.Nome or forma
	-- "cil" fica em pé (altura no Y); "cilX" fica deitado no eixo X
	if forma == "cil" then
		p.Size = V3(tam.Y, tam.X, tam.Z)
		cf *= ANG(0, 0, rad(90))
	else
		p.Size = tam
	end
	p.Color = cor(c)
	p.Material = o.Mat or Enum.Material.SmoothPlastic
	p.Transparency = o.Transp or 0
	p.Reflectance = o.Reflexo or 0
	p.CanCollide = false
	p.CanTouch = false
	p.CanQuery = false
	p.Massless = true
	p.CastShadow = o.Sombra == true
	if not molde then
		p.TopSurface = Enum.SurfaceType.Smooth
		p.BottomSurface = Enum.SurfaceType.Smooth
	end
	if forma == "elip" then
		local m = Instance.new("SpecialMesh")
		m.MeshType = Enum.MeshType.Sphere
		m.Parent = p
	end
	if o.Solda then
		p.Anchored = false
		p.CFrame = o.Solda.CFrame * cf
		local s = Instance.new("Weld")
		s.Part0 = o.Solda
		s.Part1 = p
		s.C0 = cf
		s.Parent = p
	else
		p.Anchored = true
		p.CFrame = cf
	end
	p.Parent = o.Pai
	return p
end

-- Modelo com raiz invisível e ancorada: mover a raiz move tudo que estiver soldado nela.
function Peca.Modelo(nome: string, cf: CFrame?, pai: Instance?): (Model, BasePart)
	local m = Instance.new("Model")
	m.Name = nome
	local r = Instance.new("Part")
	r.Name = "Raiz"
	r.Size = V3(0.2, 0.2, 0.2)
	r.Transparency = 1
	r.Anchored = true
	r.CanCollide = false
	r.CanTouch = false
	r.CanQuery = false
	r.CastShadow = false
	r.CFrame = cf or CF()
	r.Parent = m
	m.PrimaryPart = r
	m.Parent = pai
	return m, r
end

-- Barra entre dois pontos.
function Peca.Barra(a: Vector3, b: Vector3, esp: number, c, o): BasePart
	local d = b - a
	local cima = if math.abs(d.Unit.Y) > 0.95 then V3(1, 0, 0) else V3(0, 1, 0)
	return Peca.Nova("bloco", V3(esp, esp, d.Magnitude), CFrame.lookAt((a + b) / 2, b, cima), c, o)
end

function Peca.Luz(p: BasePart, c, alcance: number, brilho: number?): PointLight
	local l = Instance.new("PointLight")
	l.Color = cor(c)
	l.Range = alcance
	l.Brightness = brilho or 1.5
	l.Shadows = false
	l.Parent = p
	return l
end

-- Partículas com texturas que já vêm no Roblox ("sparkles_main", "smoke_main", "fire_main").
function Peca.Particulas(pai: Instance, tex: string, o): ParticleEmitter
	local p = Instance.new("ParticleEmitter")
	p.Texture = "rbxasset://textures/particles/" .. tex .. ".dds"
	p.Color = ColorSequence.new(cor(o.Cor), cor(o.Cor2 or o.Cor))
	p.Rate = o.Taxa or 0
	p.Enabled = (o.Taxa or 0) > 0
	p.Lifetime = NumberRange.new((o.Vida or 1) * 0.6, o.Vida or 1)
	p.Speed = NumberRange.new((o.Vel or 4) * 0.5, o.Vel or 4)
	local t = o.Tam or 1
	p.Size = NumberSequence.new({ NumberSequenceKeypoint.new(0, t * (o.Ini or 0.4)), NumberSequenceKeypoint.new(0.35, t), NumberSequenceKeypoint.new(1, t * (o.Fim or 0)) })
	p.Transparency = NumberSequence.new({ NumberSequenceKeypoint.new(0, o.Transp or 0), NumberSequenceKeypoint.new(0.6, (o.Transp or 0) * 0.5 + 0.2), NumberSequenceKeypoint.new(1, 1) })
	p.LightEmission = o.Luz or 0
	p.LightInfluence = if (o.Luz or 0) > 0 then 0 else 1
	p.SpreadAngle = Vector2.new(o.Abre or 180, o.Abre or 180)
	p.Rotation = NumberRange.new(0, 360)
	p.RotSpeed = NumberRange.new(-(o.Gira or 90), o.Gira or 90)
	p.Acceleration = o.Acel or Vector3.zero
	p.Drag = o.Arrasto or 0
	p.EmissionDirection = Enum.NormalId.Top
	if o.Preso then
		p.LockedToPart = true
	end
	p.Parent = pai
	return p
end

return Peca
