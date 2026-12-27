--!nonstrict
-- Monta cada vara de pescar em peças. Eixo da vara = +Y, cabo na origem.
-- O modelo tem PrimaryPart "Cabo" e um Attachment "Ponta" de onde sai a linha.

local Varas = require(script.Parent.Varas)

local V3, CF, ANG, rad = Vector3.new, CFrame.new, CFrame.Angles, math.rad
local LISO, NEON, MADEIRA, METAL = Enum.Material.SmoothPlastic, Enum.Material.Neon, Enum.Material.Wood, Enum.Material.Metal

local ConstrutorVara = {}

local function novo(ctx, forma, tam, cf, cor, mat, transp)
	local p
	if forma == "cunha" then
		p = Instance.new("WedgePart")
	else
		p = Instance.new("Part")
		if forma == "cil" then
			p.Shape = Enum.PartType.Cylinder
		elseif forma == "bola" then
			p.Shape = Enum.PartType.Ball
		end
	end
	p.Name = forma
	p.Size = tam
	p.Color = cor
	p.Material = mat or LISO
	p.Transparency = transp or 0
	p.Anchored = false
	p.CanCollide = false
	p.CanTouch = false
	p.CanQuery = false
	p.Massless = true
	p.CastShadow = false
	p.TopSurface = Enum.SurfaceType.Smooth
	p.BottomSurface = Enum.SurfaceType.Smooth
	if forma == "elip" then
		local m = Instance.new("SpecialMesh")
		m.MeshType = Enum.MeshType.Sphere
		m.Parent = p
	end
	p.CFrame = ctx.Raiz.CFrame * cf
	local s = Instance.new("Weld")
	s.Part0 = ctx.Raiz
	s.Part1 = p
	s.C0 = cf
	s.Parent = p
	p.Parent = ctx.Modelo
	return p
end
-- cilindro em pé, do y0 ao y1
local function haste(ctx, a: Vector3, b: Vector3, esp, cor, mat)
	local meio = (a + b) / 2
	local cf = CFrame.lookAt(meio, b, V3(1, 0, 0)) * ANG(0, rad(90), 0)
	return novo(ctx, "cil", V3((b - a).Magnitude * 1.02, esp, esp), cf, cor, mat)
end

local ESTILO = {}

function ESTILO.graveto(c, v)
	novo(c, "elip", V3(0.7, 0.12, 0.4), CF(0.3, 4.2, 0) * ANG(0, 0, rad(30)), Color3.fromRGB(110, 190, 80))
	novo(c, "elip", V3(0.6, 0.12, 0.34), CF(-0.26, 2.6, 0.1) * ANG(0, 0, rad(-35)), Color3.fromRGB(90, 170, 70))
	haste(c, V3(0, 5, 0), V3(0.6, 5.8, 0.2), 0.12, v.Haste, MADEIRA)
end
function ESTILO.bambu(c, v)
	for i = 1, 6 do
		novo(c, "cil", V3(0.12, 0.42 - i * 0.03, 0.42 - i * 0.03), CF(0, i * 1.2, -(i * 1.2) ^ 2 * 0.004) * ANG(0, 0, rad(90)), v.Detalhe)
	end
end
function ESTILO.simples(c, v)
	novo(c, "cil", V3(0.3, 0.46, 0.46), CF(0, 0.95, 0) * ANG(0, 0, rad(90)), v.Detalhe)
	novo(c, "cil", V3(0.14, 0.34, 0.34), CF(0, 3, -0.03) * ANG(0, 0, rad(90)), v.Detalhe)
	novo(c, "cil", V3(0.14, 0.3, 0.3), CF(0, 5, -0.1) * ANG(0, 0, rad(90)), v.Detalhe)
end
function ESTILO.coral(c, v)
	for i, q in { { 1.6, 0.6, 0.5 }, { 2.8, -0.6, 0.45 }, { 4, 0.55, 0.4 }, { 5.4, -0.45, 0.35 } } do
		haste(c, V3(0, q[1], 0), V3(q[2], q[1] + 0.7, 0.15), 0.18, v.Haste)
		novo(c, "bola", V3(q[3], q[3], q[3]), CF(q[2], q[1] + 0.75, 0.15), if i % 2 == 0 then v.Detalhe else v.Cabo)
	end
end
function ESTILO.ancora(c, v)
	haste(c, V3(0, 0.9, 0.55), V3(0, 2, 0.55), 0.16, v.Detalhe, METAL)
	for _, s in { -1, 1 } do
		haste(c, V3(0, 0.95, 0.55), V3(0, 1.25, 0.55 + 0.45 * s), 0.16, v.Detalhe, METAL)
	end
	haste(c, V3(0, 1.75, 0.25), V3(0, 1.75, 0.85), 0.12, v.Detalhe, METAL)
	novo(c, "bola", V3(0.3, 0.3, 0.3), CF(0, 2.1, 0.55), v.Detalhe, METAL)
end
function ESTILO.cristal(c, v)
	for i, q in { { 1.4, 0.35, 25 }, { 1.9, -0.32, -30 }, { 3.4, 0.24, 35 }, { 5, -0.2, -40 } } do
		novo(c, "bloco", V3(0.24, 1.1 - i * 0.12, 0.24), CF(q[2], q[1], 0.05) * ANG(0, rad(45), 0) * ANG(0, 0, rad(-q[3])), Color3.fromRGB(190, 240, 255), Enum.Material.Ice, 0.15)
	end
	novo(c, "bola", V3(0.44, 0.44, 0.44), CF(0, 8.6, -0.3), Color3.fromRGB(200, 244, 255), NEON)
end
function ESTILO.magma(c, v)
	for i = 1, 5 do
		novo(c, "elip", V3(0.5, 0.5, 0.42) * (1.1 - i * 0.12), CF((i % 2 - 0.5) * 0.22, i * 1.25, -i * i * 0.006), v.Cabo)
	end
	novo(c, "bola", V3(0.5, 0.5, 0.5), CF(0, 8.6, -0.3), v.Detalhe, NEON)
end
function ESTILO.lanterna(c, v)
	haste(c, V3(0, 6.6, -0.18), V3(0.7, 7.3, -0.3), 0.1, v.Haste)
	local p = novo(c, "bola", V3(0.62, 0.62, 0.62), CF(0.78, 6.9, -0.3), v.Detalhe, NEON)
	local l = Instance.new("PointLight")
	l.Color = v.Detalhe
	l.Range = 12
	l.Brightness = 1.4
	l.Parent = p
	for i, q in { 1.5, 2.6, 3.8 } do
		novo(c, "elip", V3(0.36, 0.5, 0.2), CF(0, q, 0.2), Color3.fromRGB(245, 245, 255))
		novo(c, "bola", V3(0.16, 0.16, 0.16), CF(0, q, 0.32), if i == 2 then v.Detalhe else Color3.fromRGB(20, 10, 40), if i == 2 then NEON else LISO)
	end
end
function ESTILO.tridente(c, v)
	novo(c, "bloco", V3(1.7, 0.2, 0.22), CF(0, 7.4, -0.2), v.Haste, LISO)
	for x = -1, 1 do
		haste(c, V3(x * 0.75, 7.4, -0.2), V3(x * 0.75, 8.6 + (if x == 0 then 0.4 else 0), -0.2), 0.2, v.Haste, LISO)
		novo(c, "elip", V3(0.34, 0.7, 0.24), CF(x * 0.75, 8.9 + (if x == 0 then 0.4 else 0), -0.2), v.Detalhe, NEON)
	end
	novo(c, "bola", V3(0.55, 0.55, 0.55), CF(0, 6.9, -0.2), v.Detalhe, NEON)
end
function ESTILO.estelar(c, v)
	for i = 1, 6 do
		local a = i * 1.1
		novo(c, "bola", V3(0.22, 0.22, 0.22), CF(math.sin(a) * 0.42, 0.9 + i, math.cos(a) * 0.42), if i % 2 == 0 then v.Detalhe else Color3.fromRGB(140, 240, 255), NEON)
	end
	for i = 0, 4 do
		novo(c, "elip", V3(0.2, 0.75, 0.16), CF(0, 8.7, -0.3) * ANG(0, 0, i / 5 * math.pi * 2) * CF(0, 0.3, 0), v.Detalhe)
	end
end
function ESTILO.criador(c, v)
	for _, s in { -1, 1 } do
		for i, q in { { 62, 1.5 }, { 34, 1.35 }, { 8, 1 } } do
			local a = rad(q[1])
			local d = V3(math.cos(a) * s, math.sin(a), 0)
			novo(c, "elip", V3(0.36, 0.1, q[2]), CFrame.lookAt(V3(0, 1.5, 0.1) + d * q[2] * 0.5, V3(0, 1.5, 0.1) + d * q[2], V3(0, 0, 1)), if i % 2 == 1 then Color3.new(1, 1, 1) else v.Detalhe)
		end
	end
	for i = 1, 10 do
		local a = i / 10 * math.pi * 2
		novo(c, "bloco", V3(0.46, 0.1, 0.1), CF(0, 8.9, -0.3) * ANG(0, a, 0) * CF(0, 0, -0.6), v.Haste, NEON)
	end
	novo(c, "bola", V3(0.5, 0.5, 0.5), CF(0, 8.7, -0.3), v.Detalhe, NEON)
end

function ConstrutorVara.Criar(varaId: string): Model
	local v = Varas.PorId[varaId] or Varas.Lista[1]
	local modelo = Instance.new("Model")
	modelo.Name = "Vara"
	local raiz = Instance.new("Part")
	raiz.Name = "Cabo"
	raiz.Size = V3(0.2, 0.2, 0.2)
	raiz.Transparency = 1
	raiz.CanCollide = false
	raiz.CanTouch = false
	raiz.CanQuery = false
	raiz.Massless = true
	raiz.Anchored = false
	raiz.CFrame = CF()
	raiz.Parent = modelo
	modelo.PrimaryPart = raiz
	local c = { Modelo = modelo, Raiz = raiz }

	local mat = if v.Estilo == "graveto" or v.Estilo == "bambu" or v.Estilo == "ancora" then MADEIRA else LISO
	-- cabo
	haste(c, V3(0, -0.9, 0), V3(0, 0.75, 0), 0.4, v.Cabo, mat)
	novo(c, "bola", V3(0.48, 0.48, 0.48), CF(0, -0.95, 0), v.Detalhe)
	-- haste em três partes, levemente curvada para a frente
	local p = { V3(0, 0.7, 0), V3(0, 3.4, -0.03), V3(0, 6.2, -0.14), V3(0, 8.6, -0.32) }
	for i = 1, 3 do
		haste(c, p[i], p[i + 1], 0.34 - i * 0.07, v.Haste, if v.Estilo == "magma" or v.Estilo == "estelar" then NEON else mat)
	end
	-- molinete
	if v.Estilo ~= "graveto" then
		novo(c, "cil", V3(0.34, 0.72, 0.72), CF(0, 0.55, -0.42), v.Detalhe, if v.Estilo == "simples" then METAL else LISO)
		novo(c, "cil", V3(0.4, 0.4, 0.4), CF(0, 0.55, -0.42), Color3.fromRGB(245, 245, 245))
		novo(c, "bloco", V3(0.5, 0.1, 0.1), CF(0.4, 0.55, -0.42), v.Cabo)
		novo(c, "bola", V3(0.2, 0.2, 0.2), CF(0.66, 0.55, -0.42), v.Cabo)
	end
	ESTILO[v.Estilo](c, v)

	local ponta = Instance.new("Attachment")
	ponta.Name = "Ponta"
	ponta.Position = V3(0, 8.7, -0.34)
	ponta.Parent = raiz
	return modelo
end

return ConstrutorVara
