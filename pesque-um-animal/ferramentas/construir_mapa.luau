--!nonstrict
--[[
	Constrói a fazenda, a praia e as nove áreas do oceano e salva em mapa/Mapa.rbxm.
	Só precisa rodar de novo se você quiser mudar o desenho do mapa:
	    lune run ferramentas/construir_mapa.luau
]]
local fs = require("@lune/fs")
local roblox = require("@lune/roblox")

local Instance, CFrame, Color3, Enum = roblox.Instance, roblox.CFrame, roblox.Color3, roblox.Enum
local V3, CF, ANG, rad = roblox.Vector3.new, CFrame.new, CFrame.Angles, math.rad
local UDim2, UDim = roblox.UDim2, roblox.UDim

local M = Enum.Material
local LISO, NEON, MADEIRA, TABUA, GRAMA, AREIA, VIDRO, METAL, TECIDO =
	M.SmoothPlastic, M.Neon, M.Wood, M.WoodPlanks, M.Grass, M.Sand, M.Glass, M.Metal, M.Fabric

-- sorteio sempre igual, para o mapa sair idêntico a cada geração
local semente = 20260
local function rnd(a, b)
	semente = (semente * 16807) % 2147483647
	local x = semente / 2147483647
	return if a then a + (b - a) * x else x
end

local function hex(c)
	return if typeof(c) == "string" then Color3.fromHex(c) else c
end

local pai -- pasta atual
local pecas = 0

local function novo(classe, nome, cf, tam, cor, mat, o)
	o = o or {}
	local p = Instance.new(classe)
	p.Name = nome
	p.Size = tam
	p.CFrame = cf
	p.Color = hex(cor)
	p.Material = mat or LISO
	p.Anchored = true
	p.CanCollide = o.Colide == true
	p.CanTouch = false
	p.CanQuery = o.Colide == true
	p.Transparency = o.Transp or 0
	p.Reflectance = o.Reflexo or 0
	p.CastShadow = o.Sombra ~= false
	p.TopSurface = Enum.SurfaceType.Smooth
	p.BottomSurface = Enum.SurfaceType.Smooth
	p.Parent = o.Pai or pai
	pecas += 1
	return p
end
local function bloco(nome, tam, cf, cor, mat, o)
	return novo("Part", nome, cf, tam, cor, mat, o)
end
local function cunha(nome, tam, cf, cor, mat, o)
	return novo("WedgePart", nome, cf, tam, cor, mat, o)
end
-- cilindro em pé: altura no Y
local function cil(nome, diam, alt, cf, cor, mat, o)
	local p = novo("Part", nome, cf * ANG(0, 0, rad(90)), V3(alt, diam, diam), cor, mat, o)
	p.Shape = Enum.PartType.Cylinder
	return p
end
local function bola(nome, diam, cf, cor, mat, o)
	local p = novo("Part", nome, cf, V3(diam, diam, diam), cor, mat, o)
	p.Shape = Enum.PartType.Ball
	return p
end
local function elip(nome, tam, cf, cor, o)
	local p = novo("Part", nome, cf, tam, cor, LISO, o)
	local m = Instance.new("SpecialMesh")
	m.MeshType = Enum.MeshType.Sphere
	m.Parent = p
	return p
end
-- barra entre dois pontos
local function barra(nome, a, b, esp, cor, mat, o)
	return novo("Part", nome, CFrame.lookAt((a + b) / 2, b, if math.abs((b - a).Unit.Y) > 0.95 then V3(1, 0, 0) else V3(0, 1, 0)), V3(esp, esp, (b - a).Magnitude), cor, mat, o)
end

local function grupo(nome, classe, onde)
	local g = Instance.new(classe or "Model")
	g.Name = nome
	g.Parent = onde or pai
	return g
end
local function dentro(g, fn)
	local antes = pai
	pai = g
	fn(g)
	pai = antes
	return g
end

-- placa com texto (SurfaceGui)
local function texto(peca, face, linhas, o)
	o = o or {}
	local g = Instance.new("SurfaceGui")
	g.Name = o.Nome or "Texto"
	g.Face = Enum.NormalId[face]
	g.SizingMode = Enum.SurfaceGuiSizingMode.PixelsPerStud
	g.PixelsPerStud = o.Ppe or 40
	g.LightInfluence = o.Luz or 0.4
	g.Parent = peca
	for i, l in linhas do
		local t = Instance.new("TextLabel")
		t.Name = l.Nome or ("Linha" .. i)
		t.BackgroundTransparency = 1
		t.Size = UDim2.fromScale(l.W or 0.92, l.H)
		t.Position = UDim2.fromScale(l.X or 0.5, l.Y)
		t.AnchorPoint = roblox.Vector2.new(0.5, 0.5)
		t.FontFace = roblox.Font.fromEnum(Enum.Font.FredokaOne)
		t.Text = l.T
		t.TextScaled = true
		t.TextColor3 = hex(l.Cor or "#FFFFFF")
		t.Parent = g
		if l.Contorno ~= false then
			local s = Instance.new("UIStroke")
			s.Color = hex(l.Contorno or "#3A2414")
			s.Thickness = l.Esp or 4
			s.Parent = t
		end
	end
	return g
end

local function luz(peca, cor, alcance, brilho)
	local l = Instance.new("PointLight")
	l.Color = hex(cor)
	l.Range = alcance
	l.Brightness = brilho or 1.5
	l.Shadows = false
	l.Parent = peca
end

local function particulas(peca, tex, cor, taxa, vida, vel, tam, o)
	o = o or {}
	local p = Instance.new("ParticleEmitter")
	p.Texture = "rbxasset://textures/particles/" .. tex .. ".dds"
	p.Color = roblox.ColorSequence.new(hex(cor), hex(o.Cor2 or cor))
	p.Rate = taxa
	p.Lifetime = roblox.NumberRange.new(vida * 0.7, vida)
	p.Speed = roblox.NumberRange.new(vel * 0.6, vel)
	p.Size = roblox.NumberSequence.new({ roblox.NumberSequenceKeypoint.new(0, tam * 0.3), roblox.NumberSequenceKeypoint.new(0.4, tam), roblox.NumberSequenceKeypoint.new(1, tam * (o.Fim or 0)) })
	p.Transparency = roblox.NumberSequence.new({ roblox.NumberSequenceKeypoint.new(0, 0.6), roblox.NumberSequenceKeypoint.new(0.3, o.Transp or 0.2), roblox.NumberSequenceKeypoint.new(1, 1) })
	p.LightEmission = o.Luz or 0
	p.SpreadAngle = roblox.Vector2.new(o.Abre or 15, o.Abre or 15)
	p.RotSpeed = roblox.NumberRange.new(-30, 30)
	p.Rotation = roblox.NumberRange.new(0, 360)
	p.Parent = peca
end

----------------------------------------------------------------------- plantas e enfeites
local function arvore(x, z, k, tom)
	k = k or 1
	local cor = tom or ({ "#5DBB4A", "#4FAE3D", "#79CC4F" })[math.floor(rnd(1, 3.99))]
	local g = grupo("Arvore")
	dentro(g, function()
		cil("Tronco", 2 * k, 8 * k, CF(x, 4 * k, z), "#8A5A33", MADEIRA)
		elip("Copa", V3(11, 9, 11) * k, CF(x, 10.5 * k, z), cor)
		elip("Copa", V3(8, 7, 8) * k, CF(x + 2.6 * k, 13.4 * k, z + 1.2 * k), cor)
		elip("Copa", V3(7.4, 6, 7.4) * k, CF(x - 3 * k, 12.6 * k, z - 1.6 * k), cor)
	end)
	return g
end
local function macieira(x, z, k)
	local g = arvore(x, z, k, "#4FAE3D")
	dentro(g, function()
		for i = 1, 6 do
			local a = i * 1.05
			bola("Maca", 1 * k, CF(x + math.sin(a) * 5.1 * k, (9.4 + (i % 3) * 1.4) * k, z + math.cos(a) * 5.1 * k), "#F0403A")
		end
	end)
end
local function coqueiro(x, z, k, giro)
	k = k or 1
	giro = giro or rnd(0, 6)
	dentro(grupo("Coqueiro"), function()
		local p = V3(x, 0, z)
		local dir = V3(math.sin(giro), 0, math.cos(giro))
		for i = 1, 6 do
			local q = V3(x, i * 3 * k, z) + dir * (i * i * 0.17 * k)
			barra("Tronco", p - V3(0, 0.3, 0), q + V3(0, 0.3, 0), (1.9 - i * 0.13) * k, if i % 2 == 0 then "#B98A54" else "#A87843", MADEIRA)
			p = q
		end
		for i = 0, 6 do
			local a = giro + i / 7 * math.pi * 2
			local d = V3(math.sin(a), 0, math.cos(a))
			local topo = p + V3(0, 0.4 * k, 0)
			local meio = topo + d * 4.2 * k + V3(0, 0.9 * k, 0)
			local fim = topo + d * 8.2 * k - V3(0, 2.6 * k, 0)
			for _, s in { { topo, meio, 2.3 }, { meio, fim, 1.9 } } do
				local c = CFrame.lookAt((s[1] + s[2]) / 2, s[2])
				elip("Folha", V3(s[3] * k, 0.4 * k, (s[2] - s[1]).Magnitude * 1.2), c, if i % 2 == 0 then "#4DBB4A" else "#3DA541")
			end
		end
		for i = 1, 3 do
			bola("Coco", 1.2 * k, CF(p + V3(math.sin(i * 2.1) * 0.9 * k, -0.5 * k, math.cos(i * 2.1) * 0.9 * k)), "#7A4A28")
		end
	end)
end
local function arbusto(x, z, k, cor)
	k = k or 1
	cor = cor or "#58B946"
	elip("Arbusto", V3(5, 3.6, 4.4) * k, CF(x, 1.2 * k, z), cor)
	elip("Arbusto", V3(3.6, 3, 3.6) * k, CF(x + 2.2 * k, 1 * k, z + 0.8 * k), cor)
end
local function flor(x, z, cor)
	cil("Caule", 0.25, 1.6, CF(x, 0.8, z), "#3E9A3A", LISO, { Sombra = false })
	elip("Petalas", V3(1.4, 0.45, 1.4), CF(x, 1.7, z), cor, { Sombra = false })
	bola("Miolo", 0.6, CF(x, 1.85, z), "#FFD23F", LISO, { Sombra = false })
end
local function pedra(x, y, z, k, cor, mat)
	local p = bloco("Pedra", V3(5, 3.4, 4.4) * k, CF(x, y, z) * ANG(rnd(-0.3, 0.3), rnd(0, 6), rnd(-0.3, 0.3)), cor or "#9AA3AD", mat or M.Slate)
	bloco("Pedra", V3(3.4, 2.6, 3.2) * k, CF(x + 2.4 * k, y - 0.4 * k, z + 1 * k) * ANG(rnd(-0.3, 0.3), rnd(0, 6), rnd(-0.3, 0.3)), cor or "#8B95A0", mat or M.Slate)
	return p
end
local function feno(x, y, z, giro, k)
	k = k or 1
	bloco("Feno", V3(5, 3, 3.4) * k, CF(x, y + 1.5 * k, z) * ANG(0, giro or 0, 0), "#EBC45C", TECIDO, { Colide = true })
	bloco("Corda", V3(0.35, 3.08, 3.48) * k, CF(x, y + 1.5 * k, z) * ANG(0, giro or 0, 0) * CF(1.2 * k, 0, 0), "#B8483A")
	bloco("Corda", V3(0.35, 3.08, 3.48) * k, CF(x, y + 1.5 * k, z) * ANG(0, giro or 0, 0) * CF(-1.2 * k, 0, 0), "#B8483A")
end
local function rolo(x, z, giro)
	local cf = CF(x, 3, z) * ANG(0, giro or 0, 0)
	local p = novo("Part", "RoloDeFeno", cf, V3(4.6, 6, 6), "#E6BC52", TECIDO, { Colide = true })
	p.Shape = Enum.PartType.Cylinder
	local q = novo("Part", "Miolo", cf, V3(4.7, 3.4, 3.4), "#CF9F3A", TECIDO)
	q.Shape = Enum.PartType.Cylinder
end
local function barril(x, y, z, k)
	k = k or 1
	cil("Barril", 3 * k, 4 * k, CF(x, y + 2 * k, z), "#9A6334", TABUA, { Colide = true })
	cil("Aro", 3.15 * k, 0.4 * k, CF(x, y + 3 * k, z), "#4A4E57", METAL)
	cil("Aro", 3.15 * k, 0.4 * k, CF(x, y + 1 * k, z), "#4A4E57", METAL)
end
local function poste(x, z)
	cil("Poste", 0.8, 11, CF(x, 5.5, z), "#6B4528", MADEIRA)
	bloco("Braco", V3(3, 0.5, 0.5), CF(x, 10.6, z), "#6B4528", MADEIRA)
	for _, l in { -1.3, 1.3 } do
		local p = bloco("Lampiao", V3(1.1, 1.6, 1.1), CF(x + l, 9.5, z), "#FFE9A6", NEON)
		p:SetAttribute("Lampiao", true)
		bloco("Tampa", V3(1.4, 0.3, 1.4), CF(x + l, 10.4, z), "#3B3F48", METAL)
	end
end
local function cercaBranca(a, b, postes)
	-- postes + duas ripas entre os pontos a e b
	local n = postes or math.max(2, math.floor((b - a).Magnitude / 9 + 0.5))
	for i = 0, n do
		local p = a:Lerp(b, i / n)
		bloco("Mourao", V3(1, 4.6, 1), CF(p + V3(0, 2.3, 0)), "#FFFFFF", MADEIRA)
	end
	for _, y in { 1.7, 3.4 } do
		local c = CFrame.lookAt((a + b) / 2 + V3(0, y, 0), b + V3(0, y, 0))
		bloco("Ripa", V3(0.45, 0.8, (b - a).Magnitude), c, "#F6F3EC", MADEIRA)
	end
end
local function parede(nome, tam, cf)
	return bloco(nome, tam, cf, "#FFFFFF", LISO, { Colide = true, Transp = 1, Sombra = false })
end

----------------------------------------------------------------------- MAPA
local Mapa = Instance.new("Folder")
Mapa.Name = "Mapa"
pai = Mapa

local AGUA = -2 -- igual a Config.NivelAgua
local LINHA = 2 -- igual a Config.LinhaVermelhaZ

-- CHÃO --------------------------------------------------------------------------
dentro(grupo("Chao", "Folder"), function()
	bloco("Grama", V3(620, 20, 440), CF(0, -10, 44 + 220), "#7BD152", GRAMA, { Colide = true, Sombra = false })
	bloco("Areia", V3(620, 20, 44), CF(0, -10, 22), "#F6DFA0", AREIA, { Colide = true, Sombra = false })
	-- a areia desce até sumir na água
	cunha("Rampa", V3(620, 12, 34), CF(0, -6, -17), "#F1D796", AREIA, { Sombra = false })
	-- borda grama/areia recortada
	for i = -12, 12 do
		elip("Recorte", V3(rnd(20, 34), 0.5, rnd(9, 15)), CF(i * 25 + rnd(-5, 5), 0.02, 45 + rnd(-2, 3)), "#7BD152", { Sombra = false })
	end
	-- estrada de terra: da praça até a areia
	bloco("Estrada", V3(26, 0.3, 306), CF(0, 0.02, 46 + 153), "#D9A766", M.Ground, { Sombra = false })
	for i = 0, 15 do
		for _, s in { -1, 1 } do
			elip("BordaEstrada", V3(rnd(4, 7), 0.4, rnd(10, 18)), CF(13 * s, 0.03, 50 + i * 20 + rnd(-4, 4)), "#D9A766", { Sombra = false })
		end
	end
	for i = 1, 26 do
		elip("Pedrinha", V3(rnd(1, 2.2), 0.35, rnd(1, 2)), CF(rnd(-11, 11), 0.18, rnd(52, 340)), "#C08F54", { Sombra = false })
	end
	bloco("Praca", V3(96, 0.36, 52), CF(0, 0.02, 362), "#E3B87B", M.Cobblestone, { Sombra = false })
	-- tufos
	for i = 1, 60 do
		local s = if rnd() < 0.5 then -1 else 1
		elip("Tufo", V3(rnd(1.6, 3), rnd(1, 1.8), rnd(1.6, 3)), CF(s * rnd(118, 290), 0.2, rnd(60, 460)), if i % 2 == 0 then "#69C043" else "#8EDC63", { Sombra = false })
	end
end)

-- PRAIA E LINHA VERMELHA ----------------------------------------------------------
dentro(grupo("Praia", "Folder"), function()
	bloco("LinhaVermelha", V3(344, 0.22, 1.8), CF(0, 0.08, LINHA), "#FF2A2A", NEON, { Sombra = false })
	for _, d in { -1.5, 1.5 } do
		bloco("BordaBranca", V3(344, 0.16, 0.5), CF(0, 0.07, LINHA + d), "#FFFFFF", LISO, { Sombra = false })
	end
	parede("Barreira", V3(620, 90, 2), CF(0, 40, LINHA - 1.6))
	-- placas de aviso com os pés na areia
	for _, x in { -132, -66, 0, 66, 132 } do
		dentro(grupo("PlacaAviso"), function()
			for _, s in { -4, 4 } do
				cil("Pe", 0.7, 7, CF(x + s, 3.5, LINHA - 0.6), "#8A5A33", MADEIRA)
			end
			local p = bloco("Placa", V3(12, 4.2, 0.6), CF(x, 6.2, LINHA - 0.6), "#E8372E", TABUA)
			bloco("Moldura", V3(12.8, 5, 0.4), CF(x, 6.2, LINHA - 0.75), "#FFFFFF", TABUA)
			texto(p, "Back", { { T = "NÃO ENTRE NA ÁGUA", H = 0.44, Y = 0.3 }, { T = "jogue a linha daqui", H = 0.3, Y = 0.72, Cor = "#FFE27A" } })
		end)
	end
	-- boias presas numa corda ao longo da linha
	for i = -10, 10 do
		if i % 4 ~= 0 then
			local x = i * 16.5
			cil("Estaca", 0.6, 3.4, CF(x, 1.7, LINHA - 0.6), "#FFFFFF", MADEIRA, { Sombra = false })
			bola("BoiaEstaca", 1.3, CF(x, 3.6, LINHA - 0.6), "#FF4B3E")
		end
	end
	-- coisas de praia
	for i, d in { { -150, 26, "#FF6B5E", "#FFFFFF" }, { -102, 20, "#3FA9F5", "#FFFFFF" }, { 104, 22, "#FFB52E", "#FFFFFF" }, { 152, 28, "#7A5CFF", "#FFFFFF" } } do
		dentro(grupo("GuardaSol"), function()
			local x, z = d[1], d[2]
			cil("Cabo", 0.5, 11, CF(x, 5.5, z) * ANG(0, 0, rad(6)), "#F2F2F2", METAL)
			for k = 0, 7 do
				local a = k / 8 * math.pi * 2
				cunha("Gomo", V3(6.6, 2.1, 7.4), CF(x - 0.6, 10.8, z) * ANG(0, a, 0) * CF(0, 0, -3.6), if k % 2 == 0 then d[3] else d[4], TECIDO, { Sombra = k == 0 })
			end
			bloco("Toalha", V3(5.4, 0.2, 9.6), CF(x + 7, 0.12, z + 2) * ANG(0, rad(12 * i), 0), d[3], TECIDO, { Sombra = false })
			bloco("Toalha", V3(1.2, 0.24, 9.6), CF(x + 7, 0.12, z + 2) * ANG(0, rad(12 * i), 0), "#FFFFFF", TECIDO, { Sombra = false })
		end)
	end
	for _, d in { { -160, 36, 1.15 }, { -122, 38, 1 }, { -52, 41, 0.95 }, { 52, 41, 1 }, { 128, 37, 1.1 }, { 163, 39, 1 } } do
		coqueiro(d[1], d[2], d[3])
	end
	bola("BolaDePraia", 3.2, CF(-86, 1.6, 30), "#FFFFFF")
	elip("FaixaBola", V3(3.3, 3.3, 1.1), CF(-86, 1.6, 30) * ANG(0.4, 0.7, 0), "#FF4B5C")
	elip("FaixaBola", V3(1.1, 3.3, 3.3), CF(-86, 1.6, 30) * ANG(0.4, 0.7, 0), "#3FA9F5")
	-- castelo de areia
	dentro(grupo("CasteloDeAreia"), function()
		local x, z = 88, 32
		bloco("Base", V3(9, 2.4, 9), CF(x, 1.2, z), "#EBCF8B", AREIA)
		for _, a in { { -4, -4 }, { 4, -4 }, { -4, 4 }, { 4, 4 } } do
			cil("Torre", 2.8, 4.4, CF(x + a[1], 2.2, z + a[2]), "#F0D798", AREIA)
			elip("Teto", V3(3, 2.4, 3), CF(x + a[1], 4.5, z + a[2]), "#EBCF8B")
		end
		cil("Torreao", 3.6, 5.4, CF(x, 3.9, z), "#F0D798", AREIA)
		cil("Mastro", 0.2, 3, CF(x, 8, z), "#FFFFFF")
		bloco("Bandeira", V3(1.8, 1.1, 0.12), CF(x + 0.9, 8.9, z), "#FF4B3E", TECIDO)
	end)
	for i = 1, 26 do
		local x, z = rnd(-165, 165), rnd(6, 42)
		if i % 3 == 0 then
			for k = 0, 4 do
				elip("EstrelaDoMar", V3(0.5, 0.25, 1.5), CF(x, 0.14, z) * ANG(0, k / 5 * math.pi * 2, 0) * CF(0, 0, -0.6), "#FF8A5C", { Sombra = false })
			end
		else
			elip("Concha", V3(1.3, 0.7, 1), CF(x, 0.25, z) * ANG(0, rnd(0, 6), 0), if i % 2 == 0 then "#FFD9E2" else "#FFF1D6", { Sombra = false })
		end
	end
	-- paredões de pedra fecham as pontas da praia
	for _, s in { -1, 1 } do
		for i = 0, 5 do
			local z = -14 + i * 13
			bloco("Penhasco", V3(rnd(22, 34), rnd(20, 36), 18), CF(s * (196 + rnd(0, 6)), rnd(4, 9), z) * ANG(rnd(-0.12, 0.12), rnd(-0.4, 0.4), rnd(-0.12, 0.12)), if i % 2 == 0 then "#B9A184" else "#A89072", M.Rock)
			elip("Musgo", V3(26, 7, 17), CF(s * (197 + rnd(0, 4)), rnd(17, 23), z), "#6CC644", { Sombra = false })
		end
		parede("Limite", V3(2, 90, 62), CF(s * 176, 40, 30))
	end
end)

-- BASES ---------------------------------------------------------------------------
local CORES = { "#F2503F", "#3F8CFF", "#FFC02E", "#9B5CFF", "#3CCB6C", "#FF7AB8", "#FF8A2B", "#22C3C9" }
local basesPasta = grupo("Bases", "Folder")

local function base(n, lado, zc)
	local cor = CORES[n]
	local origem = CFrame.lookAt(V3(20 * lado, 0, zc), V3(200 * lado, 0, zc))
	local function L(u, y, d)
		return origem * CF(u, y, -d)
	end
	local function P(u, y, d)
		return L(u, y, d).Position
	end
	local g = grupo("Base" .. n, "Model", basesPasta)
	g:SetAttribute("Numero", n)
	g:SetAttribute("Cor", hex(cor))
	dentro(g, function()
		local nucleo = parede("Nucleo", V3(1, 1, 1), origem)
		nucleo.CanCollide, nucleo.CanQuery = false, false
		g.PrimaryPart = nucleo

		-- terreno
		bloco("Gramado", V3(62, 0.4, 90), L(0, 0.05, 45), "#8FE066", GRAMA, { Sombra = false })
		bloco("Trilha", V3(12, 0.3, 14), L(0, 0.15, 6.6), "#D9A766", M.Ground, { Sombra = false })
		bloco("Curral", V3(42.6, 0.4, 74.6), L(-9.6, 0.16, 51.5), "#E2B873", M.Ground, { Sombra = false })
		bloco("CurralBorda", V3(44, 0.36, 76), L(-9.6, 0.14, 51.5), "#B98447", TABUA, { Sombra = false })

		-- cercas (com paredes invisíveis para ninguém pular)
		cercaBranca(P(-31, 0, 0), P(-31, 0, 90), 9)
		cercaBranca(P(31, 0, 0), P(31, 0, 90), 9)
		cercaBranca(P(-31, 0, 90), P(31, 0, 90), 6)
		cercaBranca(P(-31, 0, 0), P(-9, 0, 0), 2)
		cercaBranca(P(9, 0, 0), P(31, 0, 0), 2)
		parede("Muro", V3(1.4, 40, 90), L(-31, 20, 45))
		parede("Muro", V3(1.4, 40, 90), L(31, 20, 45))
		parede("Muro", V3(62, 40, 1.4), L(0, 20, 90))
		parede("Muro", V3(22.6, 40, 1.4), L(-19.7, 20, 0))
		parede("Muro", V3(22.6, 40, 1.4), L(19.7, 20, 0))

		-- portal de entrada com o nome do dono
		for _, s in { -1, 1 } do
			bloco("Pilar", V3(2.6, 15, 2.6), L(9.4 * s, 7.5, 0), cor, TABUA, { Colide = true })
			bloco("PilarBase", V3(3.6, 1.6, 3.6), L(9.4 * s, 0.8, 0), "#FFFFFF", M.Concrete)
			bola("PilarTopo", 3.2, L(9.4 * s, 16.2, 0), "#FFD34D", LISO, { Reflexo = 0.1 })
		end
		bloco("Travessa", V3(23, 1.4, 1.8), L(0, 14.2, 0), "#FFFFFF", TABUA)
		local placa = bloco("Placa", V3(18.6, 5, 0.9), L(0, 11.2, 0), "#7A4A28", TABUA)
		bloco("PlacaBorda", V3(19.6, 6, 0.6), L(0, 11.2, 0), cor, TABUA)
		for _, face in { "Front", "Back" } do
			texto(placa, face, {
				{ Nome = "Dono", T = "BASE LIVRE", H = 0.52, Y = 0.34 },
				{ Nome = "Renda", T = "esperando fazendeiro", H = 0.32, Y = 0.77, Cor = "#9CFF8A" },
			}, { Nome = face, Ppe = 36 })
		end

		-- campo de força que aparece quando a base está trancada
		local campo = bloco("CampoDeForca", V3(16.4, 14, 0.8), L(0, 7, 0), "#5CD6FF", M.ForceField, { Transp = 1, Sombra = false })
		campo.CanCollide = false

		-- vagas: 5 colunas x 6 fileiras, liberadas conforme o nível do cercado
		local vagas = grupo("Vagas", "Folder")
		for fila = 1, 6 do
			for col = 1, 5 do
				local i = (fila - 1) * 5 + col
				local cf = L(-9.6 + (col - 3) * 8.1, 0.36, 20.5 + (fila - 1) * 12.3)
				local v = cil("Vaga" .. i, 7, 0.36, cf + V3(0, 0.14, 0), "#F3D58A", TECIDO, { Pai = vagas, Sombra = false })
				v:SetAttribute("Indice", i)
				cil("Borda", 7.7, 0.3, cf, "#A9713A", TABUA, { Pai = v, Sombra = false })
			end
		end

		-- cofre: pise para receber
		local cofre = cil("Cofre", 8.4, 0.5, L(-15, 0.42, 7), "#FFD34D", LISO, { Sombra = false })
		cofre:SetAttribute("Raio", 4.6)
		cil("CofreBorda", 9.6, 0.4, L(-15, 0.32, 7), "#FFFFFF", LISO, { Sombra = false })
		-- placa de melhoria do cercado
		local mc = cil("MelhoriaCercado", 6.6, 0.5, L(-25.4, 0.42, 7), "#4DA6FF", LISO, { Sombra = false })
		mc:SetAttribute("Raio", 4)
		cil("MelhoriaBorda", 7.6, 0.4, L(-25.4, 0.32, 7), "#FFFFFF", LISO, { Sombra = false })
		-- alavanca da tranca
		dentro(grupo("Tranca"), function(t)
			local b = bloco("Botao", V3(2.2, 0.8, 2.2), L(5.4, 4, 3.4), "#FF4B3E", NEON)
			bloco("Pedestal", V3(3, 3.6, 3), L(5.4, 1.8, 3.4), "#5A6472", METAL, { Colide = true })
			bloco("Faixa", V3(3.1, 0.7, 3.1), L(5.4, 3, 3.4), "#FFD34D", LISO)
			t.PrimaryPart = b
		end)

		-- LOCAL DE TREINO, ao lado do curral
		dentro(grupo("Treino"), function(t)
			bloco("Piso", V3(17, 0.5, 34), L(21.5, 0.25, 24), "#C98F54", TABUA, { Sombra = false })
			bloco("PisoBorda", V3(18, 0.4, 35), L(21.5, 0.2, 24), cor, LISO, { Sombra = false })
			bloco("Tapete", V3(13, 0.2, 18), L(21.5, 0.56, 28), "#FFF3DC", TECIDO, { Sombra = false })
			local zona = parede("Zona", V3(17, 16, 22), L(21.5, 8, 28))
			zona.CanCollide, zona.CanQuery = false, false
			local ancora = parede("Ancora", V3(1, 1, 1), L(21.5, 0.66, 29))
			ancora.CanCollide, ancora.CanQuery = false, false
			t.PrimaryPart = ancora
			-- letreiro ao fundo
			for _, s in { -7.4, 7.4 } do
				bloco("Poste", V3(1, 13, 1), L(21.5 + s, 6.5, 41.4), "#8A5A33", MADEIRA)
			end
			local letreiro = bloco("Letreiro", V3(16.4, 5.4, 0.8), L(21.5, 11, 41.4), "#2D3A55", TABUA)
			bloco("LetreiroBorda", V3(17.4, 6.4, 0.5), L(21.5, 11, 41.6), cor, LISO)
			texto(letreiro, "Back", {
				{ Nome = "Titulo", T = "LOCAL DE TREINO", H = 0.36, Y = 0.25, Cor = "#FFD34D" },
				{ Nome = "Nivel", T = "Fardo de Feno · Nv. 1", H = 0.3, Y = 0.58 },
				{ Nome = "Ganho", T = "+1 força/s", H = 0.22, Y = 0.85, Cor = "#9CFF8A" },
			}, { Ppe = 36 })
			local mt = cil("MelhoriaTreino", 6.6, 0.5, L(21.5, 0.72, 12), "#48D96A", LISO, { Sombra = false })
			mt:SetAttribute("Raio", 4)
			cil("MelhoriaBorda", 7.6, 0.4, L(21.5, 0.62, 12), "#FFFFFF", LISO, { Sombra = false })
		end)

		-- casinha do fazendeiro
		dentro(grupo("Casa"), function()
			local x, d = 21.5, 66
			bloco("Alicerce", V3(17, 1.2, 21), L(x, 0.6, d), "#B8B2A6", M.Cobblestone, { Colide = true })
			bloco("Paredes", V3(15, 9, 19), L(x, 5.7, d), "#FFF6E3", TABUA, { Colide = true })
			for _, s in { -1, 1 } do
				bloco("Quina", V3(1, 9, 1), L(x + 7.4 * s, 5.7, d - 9.4), cor, TABUA)
				bloco("Quina", V3(1, 9, 1), L(x + 7.4 * s, 5.7, d + 9.4), cor, TABUA)
				bloco("Telhado", V3(11.4, 0.9, 22), L(x + 4.4 * s, 13, d) * ANG(0, 0, rad(-40 * s)), cor, M.RoofShingles)
			end
			-- empena
			for _, f in { -9.45, 9.45 } do
				cunha("Empena", V3(0.6, 6.4, 7.5), L(x - 3.75, 13.2, d + f) * ANG(0, rad(90), 0), "#FFF6E3", TABUA)
				cunha("Empena", V3(0.6, 6.4, 7.5), L(x + 3.75, 13.2, d + f) * ANG(0, rad(-90), 0), "#FFF6E3", TABUA)
			end
			bloco("Porta", V3(4.4, 6.8, 0.6), L(x, 4.6, d - 9.7), "#8A5A33", TABUA)
			bloco("Batente", V3(5.4, 7.6, 0.4), L(x, 4.9, d - 9.6), "#FFFFFF", LISO)
			bola("Macaneta", 0.6, L(x + 1.4, 4.4, d - 10.1), "#FFD34D")
			for _, s in { -5.2, 5.2 } do
				bloco("Janela", V3(2.8, 3, 0.5), L(x + s, 6.2, d - 9.6), "#AEE6FF", VIDRO)
				bloco("Moldura", V3(3.6, 3.8, 0.3), L(x + s, 6.2, d - 9.55), "#FFFFFF", LISO)
				bloco("Floreira", V3(3.6, 0.8, 1), L(x + s, 4.2, d - 10), "#8A5A33", MADEIRA)
				for k = -1, 1 do
					bola("Flor", 0.9, L(x + s + k * 1.1, 4.9, d - 10), if k == 0 then "#FFD34D" else "#FF6B8A")
				end
			end
			bloco("Chamine", V3(2.4, 6, 2.4), L(x + 4, 16, d + 5), "#B5523E", M.Brick)
		end)

		-- ponto de nascimento
		local sp = Instance.new("SpawnLocation")
		sp.Name = "Nascimento"
		sp.Size = V3(6, 0.4, 6)
		sp.CFrame = L(0, 0.24, 12) * ANG(0, math.pi, 0)
		sp.Anchored, sp.CanCollide, sp.CanTouch, sp.CanQuery = true, false, false, false
		sp.Transparency = 1
		sp.Neutral = true
		sp.Enabled = true
		sp.Duration = 0
		sp.Parent = g
	end)
end

local ZS = { 90, 160, 230, 300 }
for i, z in ZS do
	base(i * 2 - 1, -1, z)
	base(i * 2, 1, z)
end

-- faixa verde entre as bases
dentro(grupo("EntreBases", "Folder"), function()
	for _, s in { -1, 1 } do
		for i, z in { 125, 195, 265 } do
			for k = 0, 4 do
				arbusto(s * (28 + k * 19 + rnd(-3, 3)), z, rnd(0.8, 1.05), if (k + i) % 2 == 0 then "#58B946" else "#6CC94F")
			end
			poste(s * 16.5, z)
			flor(s * 21, z + 1.5, "#FF6B8A")
			flor(s * 23, z - 1.5, "#FFFFFF")
		end
	end
end)

-- LOJAS NO FUNDO DA PRAIA (viradas para o mar) ---------------------------------------
dentro(grupo("Lojas", "Folder"), function()
	local function barraca(nome, x, cor, titulo, sub, corPlaca)
		return dentro(grupo(nome), function(g)
			local z = 51
			bloco("Deck", V3(30, 0.7, 14), CF(x, 0.35, z), "#C98F54", TABUA, { Colide = true })
			for _, sx in { -13, 13 } do
				for _, sz in { -5.6, 5.6 } do
					cil("Coluna", 1.1, 12, CF(x + sx, 6.6, z + sz), "#A8703D", MADEIRA, { Colide = true })
				end
			end
			bloco("Fundo", V3(26, 10, 0.8), CF(x, 5.7, z + 5.8), "#E3B273", TABUA, { Colide = true })
			bloco("Balcao", V3(20, 3.6, 2.6), CF(x, 2.5, z - 1.4), "#B57A42", TABUA, { Colide = true })
			bloco("Tampo", V3(21.4, 0.6, 3.6), CF(x, 4.5, z - 1.4), "#FFF1D6", TABUA)
			-- telhado listrado
			for k = 0, 9 do
				bloco("Toldo", V3(3.3, 0.6, 10.4), CF(x - 14.85 + k * 3.3, 13.8, z - 3.6) * ANG(rad(-20), 0, 0), if k % 2 == 0 then cor else "#FFFFFF", TECIDO)
				bloco("Toldo", V3(3.3, 0.6, 8.4), CF(x - 14.85 + k * 3.3, 13.9, z + 4.6) * ANG(rad(20), 0, 0), if k % 2 == 0 then cor else "#FFFFFF", TECIDO, { Sombra = false })
			end
			local p = bloco("Letreiro", V3(24, 5.2, 0.8), CF(x, 17.6, z - 5) * ANG(rad(6), 0, 0), corPlaca, TABUA)
			bloco("LetreiroBorda", V3(25.2, 6.4, 0.5), CF(x, 17.6, z - 4.8) * ANG(rad(6), 0, 0), "#FFFFFF", LISO)
			texto(p, "Front", { { T = titulo, H = 0.56, Y = 0.34 }, { T = sub, H = 0.28, Y = 0.79, Cor = "#FFE27A" } }, { Ppe = 34 })
			local pad = cil("Ponto", 9, 0.4, CF(x, 0.24, z - 12), cor, NEON, { Sombra = false, Transp = 0.35 })
			pad:SetAttribute("Raio", 6)
			cil("PontoBorda", 10, 0.3, CF(x, 0.18, z - 12), "#FFFFFF", LISO, { Sombra = false })
			g.PrimaryPart = pad
			return z
		end)
	end
	local lv = barraca("LojaVaras", -72, "#3FA9F5", "LOJA DE VARAS", "vara nova, peixe... animal novo", "#2166B8")
	dentro(lv, function()
		for i = 0, 5 do
			local x = -82 + i * 4
			barra("VaraExposta", V3(x, 1.6, 55.6), V3(x + 1.6, 11, 56.2), 0.35, ({ "#8A5A33", "#C4CE68", "#3FA9F5", "#FF608C", "#AAE8FF", "#FF681E" })[i + 1], LISO)
		end
		bola("Isca", 1.6, CF(-79, 5.6, 49.4), "#FF4B3E")
		barril(-86, 0.7, 47, 0.9)
	end)
	local mc = barraca("Mercador", 72, "#48C95F", "MERCADO", "compro bicho, pago à vista", "#2B7F3D")
	dentro(mc, function()
		for i = 0, 3 do
			bloco("Caixote", V3(4, 2.6, 3.4), CF(64 + i * 5, 6.1, 49.6), "#B07A46", TABUA)
			for k = -1, 1 do
				elip("Fruta", V3(1.3, 1.3, 1.3), CF(64 + i * 5 + k * 1.1, 7.6, 49.4), ({ "#F0403A", "#FFB52E", "#6CC644", "#FF7AB8" })[i + 1])
			end
		end
		barril(86, 0.7, 47, 0.9)
	end)
	-- baú do prêmio diário
	dentro(grupo("Bau"), function(g)
		local x, z = 34, 51
		cil("Palco", 13, 1, CF(x, 0.5, z), "#FFFFFF", M.Marble, { Colide = true })
		cil("PalcoLuz", 11, 0.3, CF(x, 1.1, z), "#FFD34D", NEON)
		bloco("Caixa", V3(8, 3.6, 5.4), CF(x, 3, z), "#A8642F", TABUA, { Colide = true })
		local tampa = novo("Part", "Tampa", CF(x, 4.9, z), V3(8, 5.4, 5.4), "#BC7438", TABUA)
		tampa.Shape = Enum.PartType.Cylinder
		for _, s in { -3, 0, 3 } do
			bloco("Ferro", V3(0.9, 3.8, 5.7), CF(x + s, 3, z), "#FFD34D", LISO, { Reflexo = 0.15 })
			local a = novo("Part", "FerroTampa", CF(x + s, 4.9, z), V3(0.9, 5.7, 5.7), "#FFD34D", LISO, { Reflexo = 0.15 })
			a.Shape = Enum.PartType.Cylinder
		end
		bloco("Fecho", V3(1.8, 1.8, 0.6), CF(x, 4.6, z - 2.9), "#FFF3C2", LISO)
		local pad = cil("Ponto", 8, 0.4, CF(x, 0.24, z - 11), "#FFD34D", NEON, { Sombra = false, Transp = 0.35 })
		pad:SetAttribute("Raio", 5.5)
		cil("PontoBorda", 9, 0.3, CF(x, 0.18, z - 11), "#FFFFFF", LISO, { Sombra = false })
		g.PrimaryPart = pad
		local p = bloco("Letreiro", V3(12, 3, 0.6), CF(x, 10.6, z), "#C8372E", TABUA)
		texto(p, "Front", { { T = "PRÊMIO DIÁRIO", H = 0.8, Y = 0.5 } })
		barra("Haste", V3(x - 5, 1, z + 0.6), V3(x - 5, 11.6, z + 0.6), 0.6, "#8A5A33", MADEIRA)
		barra("Haste", V3(x + 5, 1, z + 0.6), V3(x + 5, 11.6, z + 0.6), 0.6, "#8A5A33", MADEIRA)
	end)
	-- painel do bestiário
	dentro(grupo("Bestiario"), function(g)
		local x, z = -34, 52
		local livro = CF(x, 6.4, z) * ANG(rad(-16), 0, 0)
		bloco("Capa", V3(15, 10, 0.7), livro, "#6A3FC9", LISO)
		for _, s in { -1, 1 } do
			local pg = bloco("Pagina", V3(6.9, 9, 0.7), livro * CF(3.55 * s, 0, -0.35) * ANG(0, rad(4 * s), 0), "#FFF8E6", LISO)
			texto(pg, "Front", if s == 1
				then { { T = "BESTIÁRIO", H = 0.24, Y = 0.2, Cor = "#6A3FC9", Contorno = false }, { T = "84 animais", H = 0.15, Y = 0.48, Cor = "#7A5A3A", Contorno = false }, { T = "9 áreas", H = 0.15, Y = 0.68, Cor = "#7A5A3A", Contorno = false } }
				else { { T = "🐷", H = 0.36, Y = 0.28, Contorno = false }, { T = "🐙", H = 0.36, Y = 0.7, Contorno = false } }, { Ppe = 30 })
		end
		bloco("Suporte", V3(3, 5, 3), CF(x, 1.6, z + 1.8), "#8A5A33", MADEIRA, { Colide = true })
		bloco("Pe", V3(9, 1, 6), CF(x, 0.5, z + 1.6), "#8A5A33", MADEIRA, { Colide = true })
		local pad = cil("Ponto", 8, 0.4, CF(x, 0.24, z - 12), "#9B5CFF", NEON, { Sombra = false, Transp = 0.35 })
		pad:SetAttribute("Raio", 5.5)
		cil("PontoBorda", 9, 0.3, CF(x, 0.18, z - 12), "#FFFFFF", LISO, { Sombra = false })
		g.PrimaryPart = pad
	end)
	-- altar do renascimento, na praça
	dentro(grupo("Altar"), function(g)
		local x, z = 0, 366
		cil("Degrau", 24, 1, CF(x, 0.5, z), "#E9E4F5", M.Marble, { Colide = true })
		cil("Degrau", 19, 1, CF(x, 1.4, z), "#D9CFF2", M.Marble, { Colide = true })
		cil("Degrau", 14, 1, CF(x, 2.3, z), "#C6B6F0", M.Marble, { Colide = true })
		for i = 0, 5 do
			local a = i / 6 * math.pi * 2
			local px, pz = x + math.sin(a) * 9.4, z + math.cos(a) * 9.4
			cil("Coluna", 1.6, 9, CF(px, 6, pz), "#FFFFFF", M.Marble)
			bola("Chama", 1.8, CF(px, 11.6, pz), ({ "#FF5C5C", "#FFD34D", "#6CFF8A", "#5CD6FF", "#9B7CFF", "#FF7AD9" })[i + 1], NEON)
		end
		local cristal = bloco("Cristal", V3(3, 6, 3), CF(x, 8, z) * ANG(rad(35), rad(45), 0), "#C79BFF", NEON, { Transp = 0.1 })
		cristal:SetAttribute("Girar", 40)
		luz(cristal, "#B48CFF", 26, 2)
		local pad = cil("Ponto", 9, 0.4, CF(x, 0.3, z - 18), "#B98CFF", NEON, { Sombra = false, Transp = 0.35 })
		pad:SetAttribute("Raio", 6)
		cil("PontoBorda", 10, 0.3, CF(x, 0.24, z - 18), "#FFFFFF", LISO, { Sombra = false })
		g.PrimaryPart = pad
	end)
end)

-- RANKINGS: três painéis na praia ----------------------------------------------------------
dentro(grupo("Rankings", "Folder"), function()
	for i, d in { { "Dinheiro", "MAIS RICOS", -134, "#2B7F3D" }, { "Forca", "MAIS FORTES", -112, "#C8372E" }, { "Raro", "MAIOR SORTE", 116, "#6A3FC9" }, { "Renascer", "RENASCIDOS", 138, "#B8791A" } } do
		dentro(grupo(d[1]), function(g)
			local cf = CF(d[3], 8, 53)
			for _, s in { -8.4, 8.4 } do
				bloco("Poste", V3(1.2, 16, 1.2), CF(d[3] + s, 8, 53.2), "#8A5A33", MADEIRA, { Colide = true })
			end
			local p = bloco("Quadro", V3(16, 13, 0.7), cf, "#2B3350", LISO)
			bloco("QuadroBorda", V3(17.2, 14.2, 0.5), cf * CF(0, 0, 0.2), d[4], TABUA)
			local topo = bloco("Topo", V3(16, 3, 0.9), cf * CF(0, 8.2, -0.05), d[4], TABUA)
			texto(topo, "Front", { { T = d[2], H = 0.8, Y = 0.5 } }, { Ppe = 34 })
			local sg = Instance.new("SurfaceGui")
			sg.Name = "Lista"
			sg.Face = Enum.NormalId.Front
			sg.SizingMode = Enum.SurfaceGuiSizingMode.PixelsPerStud
			sg.PixelsPerStud = 32
			sg.LightInfluence = 0.3
			sg.Parent = p
			g.PrimaryPart = p
		end)
	end
end)

-- CELEIRO, SILO, MOINHO E ROÇA --------------------------------------------------------------
dentro(grupo("Fazenda", "Folder"), function()
	dentro(grupo("Celeiro"), function()
		local z = 416
		bloco("Corpo", V3(52, 22, 40), CF(0, 11, z), "#D8412F", TABUA, { Colide = true })
		-- telhado de duas águas quebradas
		for _, s in { -1, 1 } do
			bloco("Telhado", V3(17, 1.4, 44), CF(21.4 * s, 27.2, z) * ANG(0, 0, rad(-58 * s)), "#5E3A34", M.RoofShingles)
			bloco("Telhado", V3(19.5, 1.4, 44), CF(8.6 * s, 37.2, z) * ANG(0, 0, rad(-24 * s)), "#6B423B", M.RoofShingles)
			bloco("Quina", V3(1.6, 22, 1.6), CF(26 * s, 11, z - 20), "#FFFFFF", LISO)
		end
		bloco("Frontao", V3(40, 13, 39.4), CF(0, 28, z), "#D8412F", TABUA)
		bloco("Frontao", V3(20, 5.4, 39.4), CF(0, 36.4, z), "#D8412F", TABUA)
		for _, s in { -1, 1 } do
			bloco("Porta", V3(9, 15, 0.8), CF(4.7 * s, 7.6, z - 20.2), "#B53424", TABUA)
			bloco("PortaX", V3(1, 17.2, 0.5), CF(4.7 * s, 7.6, z - 20.8) * ANG(0, 0, rad(30)), "#FFFFFF", LISO)
			bloco("PortaX", V3(1, 17.2, 0.5), CF(4.7 * s, 7.6, z - 20.8) * ANG(0, 0, rad(-30)), "#FFFFFF", LISO)
			bloco("PortaM", V3(0.9, 15.4, 0.6), CF(9.6 * s, 7.7, z - 20.7), "#FFFFFF", LISO)
		end
		bloco("PortaM", V3(20, 1, 0.6), CF(0, 15.4, z - 20.7), "#FFFFFF", LISO)
		bloco("PortaM", V3(0.9, 15.4, 0.6), CF(0, 7.7, z - 20.7), "#FFFFFF", LISO)
		bloco("Sotao", V3(8, 7, 0.8), CF(0, 25, z - 20.2), "#5E3A34", TABUA)
		bloco("SotaoM", V3(9.2, 8.2, 0.5), CF(0, 25, z - 20), "#FFFFFF", LISO)
		local p = bloco("Letreiro", V3(34, 5, 0.8), CF(0, 19.2, z - 20.8), "#7A2A20", TABUA)
		texto(p, "Front", { { T = "FAZENDA PESQUE UM ANIMAL", H = 0.72, Y = 0.5, Cor = "#FFE9B8" } }, { Ppe = 30 })
		-- galo dos ventos
		cil("Haste", 0.4, 6, CF(0, 44, z - 16), "#3B3F48", METAL)
		elip("Galo", V3(0.6, 2.2, 3.4), CF(0, 47.4, z - 16), "#FFD34D")
		elip("Galo", V3(0.5, 1.6, 1.4), CF(0, 48.8, z - 17.2), "#FFD34D")
	end)
	dentro(grupo("Silo"), function()
		for _, d in { { 42, 410, 40 }, { 58, 420, 32 } } do
			cil("Torre", 15, d[3], CF(d[1], d[3] / 2, d[2]), "#C9D3DE", METAL, { Colide = true })
			for k = 1, 4 do
				cil("Aro", 15.4, 0.6, CF(d[1], d[3] / 5 * k, d[2]), "#9FB0C2", METAL)
			end
			elip("Cupula", V3(15.4, 13, 15.4), CF(d[1], d[3], d[2]), "#E2503F")
		end
	end)
	dentro(grupo("Moinho"), function()
		local x, z = -52, 412
		for k = 0, 5 do
			cil("Torre", 17 - k * 1.5, 6.2, CF(x, 3 + k * 6, z), if k % 2 == 0 then "#FFF3DC" else "#F2E2C4", M.Brick, { Colide = k == 0 })
		end
		elip("Cupula", V3(12, 10, 12), CF(x, 36.5, z), "#C8503F")
		bloco("Porta", V3(4, 7, 1), CF(x, 3.5, z - 8.4), "#8A5A33", TABUA)
		local h = grupo("Helices")
		h:SetAttribute("Girar", 26)
		dentro(h, function()
			local c = CF(x, 33, z - 7.2)
			local eixo = novo("Part", "Eixo", c * ANG(0, rad(90), 0), V3(3, 2.4, 2.4), "#8A5A33", MADEIRA)
			eixo.Shape = Enum.PartType.Cylinder
			h.PrimaryPart = eixo
			for k = 0, 3 do
				local r = c * CF(0, 0, -0.6) * ANG(0, 0, rad(90 * k + 20))
				bloco("Pa", V3(0.7, 19, 0.5), r * CF(0, 10, 0), "#8A5A33", MADEIRA)
				bloco("Vela", V3(4.4, 14, 0.25), r * CF(2, 11.6, 0.1), if k % 2 == 0 then "#FFFFFF" else "#FFE3C2", TECIDO)
			end
		end)
	end)
	-- trator
	dentro(grupo("Trator"), function()
		local c = CF(33, 0, 372) * ANG(0, rad(38), 0)
		bloco("Capo", V3(4.6, 3.6, 8), c * CF(0, 5, -4), "#E23B2E", LISO, { Colide = true })
		bloco("Cabine", V3(5.4, 6, 5.6), c * CF(0, 7.4, 2.6), "#E23B2E", LISO, { Colide = true })
		bloco("Vidro", V3(5.6, 3, 4.6), c * CF(0, 8.6, 2.6), "#AEE6FF", VIDRO, { Transp = 0.2 })
		bloco("Teto", V3(6.4, 0.7, 6.6), c * CF(0, 10.8, 2.6), "#FFFFFF", LISO)
		cil("Escape", 0.8, 4, c * CF(1.2, 8.4, -5.6), "#3B3F48", METAL)
		bloco("Grade", V3(3.6, 2.4, 0.4), c * CF(0, 5, -8.1), "#FFD34D", LISO)
		for _, s in { -1, 1 } do
			for _, w in { { 3.8, 3.8, 2.6, 7.6 }, { 3.4, 2.3, -5.6, 4.6 } } do
				local r = novo("Part", "Roda", c * CF(w[1] * s, w[2], w[3]), V3(2, w[4], w[4]), "#2B2D33", M.Rubber)
				r.Shape = Enum.PartType.Cylinder
				local a = novo("Part", "Aro", c * CF(w[1] * s, w[2], w[3]), V3(2.1, w[4] * 0.55, w[4] * 0.55), "#FFD34D", LISO)
				a.Shape = Enum.PartType.Cylinder
			end
		end
	end)
	-- roças atrás das bases
	for _, s in { -1, 1 } do
		for q, zc in { 95, 165, 235, 305 } do
			local x0 = 124
			bloco("Terra", V3(56, 0.4, 54), CF(s * (x0 + 30), 0.05, zc), "#A8703D", M.Ground, { Sombra = false })
			local tipo = (q + (if s > 0 then 2 else 0) - 1) % 4 + 1
			for r = 0, 4 do
				bloco("Leira", V3(54, 0.9, 4.4), CF(s * (x0 + 30), 0.3, zc - 21 + r * 10.5), "#8F5A2E", M.Ground, { Sombra = false })
				for k = 0, 6 do
					local x, z = s * (x0 + 6 + k * 8), zc - 21 + r * 10.5
					if tipo == 1 then
						cil("Milho", 0.7, 7, CF(x, 4, z), "#6CB83E", LISO, { Sombra = false })
						elip("Espiga", V3(1.4, 3, 1.4), CF(x + 0.8, 5.2, z), "#FFD23F", { Sombra = false })
						elip("FolhaMilho", V3(4.6, 0.4, 1.3), CF(x, 3.4, z) * ANG(0, k, rad(24)), "#7ACB49", { Sombra = false })
					elseif tipo == 2 then
						elip("Abobora", V3(3.6, 2.8, 3.6), CF(x, 1.8, z), "#FF8A2B", { Sombra = false })
						elip("Talo", V3(0.6, 1.2, 0.6), CF(x, 3.3, z), "#4E8A2E", { Sombra = false })
					elseif tipo == 3 then
						elip("Repolho", V3(3.4, 2.4, 3.4), CF(x, 1.5, z), "#8FD66A", { Sombra = false })
						elip("Repolho", V3(2.2, 2, 2.2), CF(x, 2.2, z), "#B9EE96", { Sombra = false })
					else
						cil("Girassol", 0.5, 6, CF(x, 3.6, z), "#5AA83A", LISO, { Sombra = false })
						elip("Petalas", V3(3.4, 3.4, 0.6), CF(x, 7, z - 0.2), "#FFC92E", { Sombra = false })
						elip("Miolo", V3(1.7, 1.7, 0.7), CF(x, 7, z - 0.4), "#7A4A22", { Sombra = false })
					end
				end
			end
		end
		-- espantalho
		dentro(grupo("Espantalho"), function()
			local x, z = s * 154, 130
			cil("Estaca", 0.7, 9, CF(x, 4.5, z), "#8A5A33", MADEIRA)
			bloco("Bracos", V3(8, 0.7, 0.7), CF(x, 6.6, z), "#8A5A33", MADEIRA)
			bloco("Camisa", V3(4, 3.6, 1.6), CF(x, 5.8, z), "#3F7FD8", TECIDO)
			bola("Cabeca", 2.6, CF(x, 9, z), "#EBC98A", TECIDO)
			cil("Aba", 4.4, 0.3, CF(x, 10.1, z), "#D8A53E", TECIDO)
			cil("Copa", 2.3, 1.6, CF(x, 10.9, z), "#D8A53E", TECIDO)
		end)
	end
	-- pomar, feno e postes na praça
	for _, d in { { -82, 352, 1.1 }, { -96, 372, 1.2 }, { -80, 392, 1 }, { 84, 352, 1.1 }, { 98, 374, 1.2 }, { 84, 394, 1 } } do
		macieira(d[1], d[2], d[3])
	end
	feno(-26, 0, 384, 0.2)
	feno(-32, 0, 386, -0.1)
	feno(-29, 3, 385, 0.1)
	rolo(-38, 378, 0.6)
	rolo(66, 386, 1.2)
	barril(27, 0, 388)
	barril(30.6, 0, 390)
	for _, x in { -44, 44 } do
		poste(x, 341)
		poste(x, 383)
	end
	poste(-16.5, 56)
	poste(16.5, 56)
	-- arco de entrada da praia
	dentro(grupo("ArcoDaPraia"), function()
		for _, s in { -1, 1 } do
			cil("Coluna", 2, 17, CF(15.5 * s, 8.5, 57), "#A8703D", MADEIRA, { Colide = true })
			barra("Ancora", V3(15.5 * s, 12, 57), V3(10 * s, 17, 57), 1, "#A8703D", MADEIRA)
		end
		local p = bloco("Placa", V3(30, 5.4, 1), CF(0, 18.6, 57), "#2B8FD6", TABUA)
		bloco("PlacaBorda", V3(31.4, 6.8, 0.7), CF(0, 18.6, 57), "#FFFFFF", LISO)
		texto(p, "Back", { { T = "🎣 PRAIA DA PESCA 🎣", H = 0.72, Y = 0.5 } }, { Ppe = 30 })
		texto(p, "Front", { { T = "🐮 FAZENDA 🐷", H = 0.72, Y = 0.5 } }, { Ppe = 30, Nome = "Volta" })
	end)
	-- bosque e colinas em volta
	for i = 0, 15 do
		for _, s in { -1, 1 } do
			arvore(s * rnd(196, 236), 62 + i * 24 + rnd(-6, 6), rnd(1.1, 1.7))
		end
	end
	for i = 0, 11 do
		arvore(-200 + i * 36 + rnd(-8, 8), rnd(446, 470), rnd(1.2, 1.7))
	end
	for i = 0, 8 do
		for _, s in { -1, 1 } do
			elip("Colina", V3(rnd(120, 170), rnd(50, 90), rnd(100, 150)), CF(s * rnd(292, 330), rnd(-8, 2), 40 + i * 58), if i % 2 == 0 then "#6CC644" else "#5DB83B", { Sombra = false })
		end
	end
	for i = 0, 8 do
		elip("Colina", V3(rnd(120, 170), rnd(60, 110), rnd(90, 130)), CF(-300 + i * 76, rnd(-8, 2), rnd(520, 545)), if i % 2 == 0 then "#5DB83B" else "#74CC4A", { Sombra = false })
	end
	-- limites invisíveis
	for _, s in { -1, 1 } do
		parede("Limite", V3(2, 90, 330), CF(s * 112, 40, 224))
		parede("Limite", V3(66, 90, 2), CF(s * 144, 40, 59))
	end
	parede("Limite", V3(230, 90, 2), CF(0, 40, 398))
end)

-- OCEANO: cada área com a sua cara ------------------------------------------------------------
local Oceano = grupo("Oceano", "Folder")
local AREAS = {
	{ "praia", "PRAIA RASA", 0, 100, "#40CDD7", "#F1D796" },
	{ "recife", "RECIFE DE CORAL", 100, 210, "#FF7896", "#E9C7A6" },
	{ "aberto", "MAR ABERTO", 210, 340, "#2D78EB", "#3E78B8" },
	{ "naufragio", "NAUFRÁGIO PIRATA", 340, 490, "#A8763F", "#3F5E62" },
	{ "gelo", "MAR CONGELADO", 490, 660, "#96E1FF", "#A9CFE2" },
	{ "vulcao", "VULCÃO SUBMARINO", 660, 850, "#FF6224", "#4A2620" },
	{ "abismo", "FOSSA ABISSAL", 850, 1060, "#7A5CE8", "#0D0A22" },
	{ "atlantida", "ATLÂNTIDA", 1060, 1290, "#46E1B4", "#2C7F78" },
	{ "cosmico", "MAR CÓSMICO", 1290, 1540, "#CD5AFF", "#24104A" },
}
local function Z(d)
	return LINHA - d
end
local pastaArea = {}
for i, a in AREAS do
	local g = grupo(a[1], "Folder", Oceano)
	pastaArea[a[1]] = g
	dentro(g, function()
		-- fundo do mar
		local ini, fim = a[3], a[4]
		if i == 1 then
			ini = 30
		end
		bloco("Fundo", V3(1500, 2, fim - ini + 0.5), CF(0, -13, Z((ini + fim) / 2)), a[6], AREIA, { Sombra = false })
		-- fileira de boias na fronteira
		if i > 1 then
			for x = -168, 168, 24 do
				local b = CF(x, AGUA, Z(a[3]))
				elip("Boia", V3(4.4, 3.6, 4.4), b, if (x // 24) % 2 == 0 then a[5] else "#FFFFFF")
				cil("BoiaAro", 4.7, 0.7, b, "#FFFFFF", LISO, { Sombra = false })
			end
			for _, x in { -120, 0, 120 } do
				dentro(grupo("PortalArea"), function()
					for _, s in { -1, 1 } do
						cil("Mastro", 1.6, 26, CF(x + 21 * s, 10, Z(a[3])), "#FFFFFF", LISO)
						bola("MastroTopo", 3, CF(x + 21 * s, 24, Z(a[3])), a[5], NEON)
						elip("MastroBoia", V3(8, 5, 8), CF(x + 21 * s, AGUA, Z(a[3])), a[5])
					end
					local p = bloco("Faixa", V3(40, 8, 0.8), CF(x, 18, Z(a[3])), a[5], TECIDO)
					texto(p, "Back", { { T = a[2], H = 0.6, Y = 0.36 }, { T = "a partir de " .. a[3] .. " m", H = 0.28, Y = 0.8, Cor = "#FFF6D0" } }, { Ppe = 16, Luz = 0.1 })
				end)
			end
		end
	end)
end

-- 1. Praia Rasa
dentro(pastaArea.praia, function()
	for _, d in { { -128, 46, 1 }, { 96, 62, 1.1 }, { -44, 84, 0.8 } } do
		local x, z = d[1], Z(d[2])
		elip("Ilhota", V3(30, 7, 24) * d[3], CF(x, AGUA - 0.4, z), "#F6DFA0")
		elip("IlhotaGrama", V3(16, 4, 13) * d[3], CF(x, AGUA + 2.4 * d[3], z), "#7BD152")
		local antes = pai
		pai = grupo("Palmeira")
		coqueiro(x, z, 0.9 * d[3])
		pai = antes
	end
	for i, d in { { 30, 50, "#FF7AB8" }, { -82, 30, "#FFD23F" }, { 146, 34, "#3FA9F5" }, { 58, 88, "#48D96A" } } do
		for k = 0, 11 do
			local a = k / 12 * math.pi * 2
			elip("BoiaInflavel", V3(2.6, 2, 2.6), CF(d[1] + math.sin(a) * 3.4, AGUA + 0.4, Z(d[2]) + math.cos(a) * 3.4), if k % 4 < 2 then d[3] else "#FFFFFF", { Sombra = false })
		end
	end
	-- patinho gigante
	dentro(grupo("PatoInflavel"), function()
		local c = CF(-10, AGUA, Z(58)) * ANG(0, rad(150), 0)
		elip("Corpo", V3(12, 8, 15), c * CF(0, 2, 0), "#FFD84A")
		elip("Cabeca", V3(7.4, 7.4, 7.4), c * CF(0, 8.6, -4.6), "#FFD84A")
		elip("Bico", V3(4, 1.6, 4), c * CF(0, 8, -8.6), "#FF8A2B")
		elip("Rabo", V3(5, 4, 5), c * CF(0, 5, 7), "#FFD84A")
		for _, s in { -1, 1 } do
			elip("Olho", V3(1.3, 1.6, 1), c * CF(1.9 * s, 9.8, -7.6), "#1E1A28")
			elip("Asa", V3(2.4, 4, 8), c * CF(5.6 * s, 3, 1), "#FFC92E")
		end
	end)
	-- barquinho
	dentro(grupo("Barquinho"), function()
		local c = CF(78, AGUA, Z(24)) * ANG(0, rad(30), 0)
		elip("Casco", V3(7, 5, 17), c * CF(0, 0.6, 0), "#B5523E")
		elip("Interior", V3(5.6, 3, 14.6), c * CF(0, 2, 0), "#E3B273")
		bloco("Banco", V3(5.6, 0.5, 1.8), c * CF(0, 2.8, 1), "#FFF1D6", TABUA)
	end)
end)

-- corais reaproveitados em duas áreas
local function coral(x, z, k, cor)
	dentro(grupo("Coral"), function()
		local b = V3(x, AGUA - 5, z)
		for i = 1, 5 do
			local a = i / 5 * math.pi * 2 + x
			local meio = b + V3(math.sin(a) * 2.6, 7, math.cos(a) * 2.6) * k
			local topo = b + V3(math.sin(a) * 5.4, 12 + (i % 3) * 2, math.cos(a) * 5.4) * k
			barra("Ramo", b, meio, 2 * k, cor, LISO, { Sombra = false })
			barra("Ramo", meio, topo, 1.5 * k, cor, LISO)
			bola("Ponta", 2.3 * k, CF(topo), cor)
		end
	end)
end
local function coralBola(x, z, k, cor, cor2)
	elip("CoralBola", V3(12, 11, 12) * k, CF(x, AGUA, z), cor)
	for i = 1, 5 do
		local a = i * 1.25
		elip("CoralPonto", V3(2.4, 1.4, 2.4) * k, CF(x + math.sin(a) * 4 * k, AGUA + 4 * k, z + math.cos(a) * 4 * k), cor2, { Sombra = false })
	end
end
-- 2. Recife
dentro(pastaArea.recife, function()
	local cores = { "#FF6E8E", "#FFA63D", "#B06BE8", "#3FD6C2", "#FFD84A", "#FF5CA8" }
	for i = 1, 22 do
		local x, d = (if i % 2 == 0 then 1 else -1) * rnd(16, 170), rnd(108, 204)
		if i % 3 == 0 then
			coralBola(x, Z(d), rnd(0.7, 1.4), cores[i % 6 + 1], cores[(i + 2) % 6 + 1])
		else
			coral(x, Z(d), rnd(0.8, 1.5), cores[i % 6 + 1])
		end
	end
	-- anêmonas
	for i = 1, 8 do
		local x, z = rnd(-160, 160), Z(rnd(112, 200))
		for k = 0, 7 do
			local a = k / 8 * math.pi * 2
			barra("Anemona", V3(x + math.sin(a) * 1.4, AGUA - 2, z + math.cos(a) * 1.4), V3(x + math.sin(a) * 3, AGUA + 3.4, z + math.cos(a) * 3), 0.9, "#FF9DE0", LISO, { Sombra = false })
		end
	end
	-- arco de coral
	dentro(grupo("ArcoDeCoral"), function()
		for k = 0, 12 do
			local a = k / 12 * math.pi
			elip("Arco", V3(9, 9, 9), CF(-70 + math.cos(a) * 26, AGUA + math.sin(a) * 24, Z(150)), if k % 2 == 0 then "#FF8FA8" else "#FFB36B")
		end
	end)
end)

-- 3. Mar Aberto
dentro(pastaArea.aberto, function()
	dentro(grupo("Farol"), function()
		local x, z = 178, Z(262)
		for i = 0, 5 do
			pedra(x + math.sin(i) * 12, AGUA + 1, z + math.cos(i) * 12, 2.4, "#8B95A0")
		end
		cil("Base", 26, 8, CF(x, AGUA + 3, z), "#9AA3AD", M.Slate)
		for k = 0, 6 do
			cil("Torre", 14 - k * 0.9, 7.2, CF(x, 9 + k * 7, z), if k % 2 == 0 then "#FFFFFF" else "#E8372E", M.Concrete)
		end
		cil("Varanda", 13, 1.4, CF(x, 55, z), "#3B3F48", METAL)
		cil("Lampada", 7, 6, CF(x, 58.6, z), "#FFF0A8", NEON, { Transp = 0.1 })
		elip("Cupula", V3(9.4, 7, 9.4), CF(x, 62.4, z), "#E8372E")
	end)
	for _, d in { { -130, 236, "#FF6B5E", 20 }, { 70, 300, "#3FA9F5", -30 }, { -40, 322, "#FFC92E", 70 }, { 24, 226, "#9B5CFF", 140 } } do
		dentro(grupo("Veleiro"), function()
			local c = CF(d[1], AGUA, Z(d[2])) * ANG(0, rad(d[4]), 0)
			elip("Casco", V3(9, 7, 24), c * CF(0, 1, 0), "#FFFFFF")
			elip("Convés", V3(7.4, 2, 20), c * CF(0, 3.8, 0), "#D9A766")
			elip("Faixa", V3(9.2, 1.6, 24.2), c * CF(0, 2.4, 0), d[3])
			cil("Mastro", 0.9, 28, c * CF(0, 17, -1), "#8A5A33", MADEIRA)
			cunha("Vela", V3(0.4, 21, 11), c * CF(0, 18, 5), d[3], TECIDO)
			cunha("Vela", V3(0.4, 17, 7), c * CF(0, 16, -5.4) * ANG(0, math.pi, 0), "#FFFFFF", TECIDO)
		end)
	end
	-- rabo de baleia
	dentro(grupo("RaboDeBaleia"), function()
		local c = CF(-86, AGUA, Z(282)) * ANG(0, rad(-20), 0)
		elip("Tronco", V3(8, 20, 7), c * CF(0, 4, 0), "#3E78B8")
		for _, s in { -1, 1 } do
			elip("Lobo", V3(17, 7, 4), c * CF(7.6 * s, 14.6, 0) * ANG(0, 0, rad(24 * s)), "#3E78B8")
		end
	end)
	for i = 1, 10 do
		local x, z = rnd(-160, 160), Z(rnd(216, 334))
		elip("Espuma", V3(rnd(10, 20), 0.8, 3), CF(x, AGUA + 0.1, z) * ANG(0, rnd(-0.4, 0.4), 0), "#FFFFFF", { Transp = 0.35, Sombra = false })
	end
end)

-- 4. Naufrágio Pirata
dentro(pastaArea.naufragio, function()
	dentro(grupo("NavioPirata"), function()
		local c = CF(-112, AGUA - 2, Z(420)) * ANG(rad(10), rad(-62), rad(-14))
		elip("Casco", V3(30, 34, 92), c * CF(0, 2, 0), "#5A3A26")
		bloco("Conves", V3(24, 2, 78), c * CF(0, 13, 0), "#8A5A33", TABUA)
		for _, s in { -1, 1 } do
			bloco("Amurada", V3(1.6, 6, 78), c * CF(12.4 * s, 16, 0), "#6B4528", TABUA)
			for k = -3, 3 do
				local r = novo("Part", "Canhao", c * CF(15.4 * s, 10, k * 10), V3(6, 3, 3), "#23262E", METAL)
				r.Shape = Enum.PartType.Cylinder
			end
		end
		bloco("Popa", V3(24, 16, 18), c * CF(0, 21, 32), "#6B4528", TABUA)
		bloco("PopaBorda", V3(26, 2, 20), c * CF(0, 30, 32), "#E0A93A", LISO)
		for _, q in { { -18, 54 }, { 12, 62 } } do
			cil("Mastro", 2.6, q[2], c * CF(0, 13 + q[2] / 2, q[1]), "#7A4E2C", MADEIRA)
			bloco("Verga", V3(34, 1.4, 1.4), c * CF(0, q[2] * 0.72 + 12, q[1]), "#7A4E2C", MADEIRA)
			bloco("Vela", V3(30, 22, 0.6), c * CF(0, q[2] * 0.72, q[1] - 1), "#2A2530", TECIDO)
			bloco("Rasgo", V3(8, 9, 0.7), c * CF(8, q[2] * 0.72 - 8, q[1] - 1.1) * ANG(0, 0, 0.5), "#3F3A48", TECIDO)
		end
		-- caveira na vela
		local v = c * CF(0, 62 * 0.72 + 1, 10.4)
		elip("Caveira", V3(11, 10, 1.6), v, "#F4F0E4")
		bloco("Queixo", V3(6.4, 4, 1.2), v * CF(0, -5.6, 0), "#F4F0E4")
		for _, s in { -1, 1 } do
			elip("Orbita", V3(3, 3.4, 2), v * CF(2.4 * s, 0.4, -0.3), "#1A1620")
			bloco("Osso", V3(18, 1.8, 1), v * CF(0, -7, 0.4) * ANG(0, 0, rad(28 * s)), "#F4F0E4")
		end
	end)
	for i = 1, 9 do
		local x, z = rnd(-20, 170), Z(rnd(352, 480))
		if i % 3 == 0 then
			dentro(grupo("MastroPartido"), function()
				barra("Mastro", V3(x, -10, z), V3(x + 9, 26, z + 4), 2.4, "#7A4E2C", MADEIRA)
				bloco("Trapo", V3(12, 9, 0.5), CF(x + 5, 16, z + 2) * ANG(0, 0.4, 0.24), "#D8CDB4", TECIDO)
			end)
		elseif i % 3 == 1 then
			dentro(grupo("BarrilBoiando"), function()
				local r = novo("Part", "Barril", CF(x, AGUA + 0.6, z) * ANG(0, rnd(0, 3), 0.2), V3(8, 6, 6), "#9A6334", TABUA)
				r.Shape = Enum.PartType.Cylinder
			end)
		else
			dentro(grupo("TesouroIlhado"), function()
				elip("Ilha", V3(26, 8, 20), CF(x, AGUA - 0.4, z), "#E3C98A")
				bloco("Bau", V3(7, 4, 4.6), CF(x, AGUA + 5, z) * ANG(0, 0.5, 0.1), "#8A5630", TABUA)
				elip("Ouro", V3(6.4, 3, 4), CF(x, AGUA + 7, z), "#FFCB3D", { Reflexo = 0.2 })
				bloco("Pa", V3(0.5, 8, 0.5), CF(x + 6, AGUA + 6, z) * ANG(0, 0, 0.3), "#8A5A33", MADEIRA)
			end)
		end
	end
	for i = 1, 7 do
		pedra((if i % 2 == 0 then 1 else -1) * rnd(40, 170), AGUA + 1, Z(rnd(346, 484)), rnd(1.6, 3), "#5E6B70")
	end
end)

-- 5. Mar Congelado
dentro(pastaArea.gelo, function()
	local function iceberg(x, z, k)
		dentro(grupo("Iceberg"), function()
			bloco("Gelo", V3(26, 24, 22) * k, CF(x, AGUA + 2 * k, z) * ANG(rnd(-0.2, 0.2), rnd(0, 6), rnd(-0.25, 0.25)), "#DDF4FF", M.Ice, { Reflexo = 0.05 })
			bloco("Gelo", V3(16, 30, 14) * k, CF(x + 5 * k, AGUA + 12 * k, z) * ANG(0.2, rnd(0, 6), 0.24), "#C2EAFF", M.Ice)
			bloco("Gelo", V3(12, 18, 12) * k, CF(x - 8 * k, AGUA + 8 * k, z + 4 * k) * ANG(-0.2, rnd(0, 6), -0.3), "#EFFBFF", M.Ice)
			elip("Neve", V3(24, 6, 20) * k, CF(x, AGUA + 14 * k, z), "#FFFFFF")
		end)
	end
	for _, d in { { -150, 540, 1.5 }, { 140, 516, 1.3 }, { 74, 620, 1.1 }, { -64, 640, 1.2 }, { 160, 630, 1.5 }, { -110, 602, 0.9 } } do
		iceberg(d[1], Z(d[2]), d[3])
	end
	for i = 1, 16 do
		cil("Placa", rnd(14, 34), 1.4, CF(rnd(-170, 170), AGUA + 0.2, Z(rnd(500, 652))), "#F2FBFF", M.Ice)
	end
	dentro(grupo("Iglu"), function()
		local x, z = 24, Z(560)
		cil("Placa", 60, 2.4, CF(x, AGUA + 0.6, z), "#FFFFFF", M.Snow)
		elip("Cupula", V3(26, 24, 26), CF(x, AGUA + 2, z), "#EAF7FF")
		for k = 1, 3 do
			cil("Fiada", 26.2 * math.sqrt(1 - (k * 0.24) ^ 2), 0.5, CF(x, AGUA + 2 + k * 2.9, z), "#C2E3F5", LISO, { Sombra = false })
		end
		local t = novo("Part", "Tunel", CF(x, AGUA + 4, z + 14) * ANG(0, rad(90), 0), V3(10, 11, 11), "#DDF0FB", M.Snow)
		t.Shape = Enum.PartType.Cylinder
		local b = novo("Part", "Boca", CF(x, AGUA + 4, z + 19.2) * ANG(0, rad(90), 0), V3(0.4, 8, 8), "#22405E", LISO)
		b.Shape = Enum.PartType.Cylinder
		-- boneco de neve
		elip("Boneco", V3(8, 7.4, 8), CF(x + 18, AGUA + 4.6, z + 6), "#FFFFFF")
		elip("Boneco", V3(5.6, 5.4, 5.6), CF(x + 18, AGUA + 10, z + 6), "#FFFFFF")
		elip("Nariz", V3(0.9, 0.9, 3.4), CF(x + 18, AGUA + 10, z + 9.4), "#FF8A2B")
		cil("Cartola", 5, 0.5, CF(x + 18, AGUA + 12.2, z + 6), "#1E2230")
		cil("Cartola", 3.2, 3, CF(x + 18, AGUA + 13.8, z + 6), "#1E2230")
	end)
end)

-- 6. Vulcão Submarino
dentro(pastaArea.vulcao, function()
	dentro(grupo("Vulcao"), function()
		local x, z = 118, Z(770)
		for k = 0, 17 do
			cil("Cone", 106 - k * 4.8 - math.sin(k * 0.35) * 5, 5.6, CF(x, -7 + k * 4.9, z), if k % 2 == 0 then "#46302F" else "#3E2A2E", M.Basalt)
		end
		cil("Cratera", 24, 3, CF(x, 79, z), "#FF6A1F", NEON)
		for i = 0, 6 do
			local a = i / 7 * math.pi * 2
			for k = 0, 7 do
				local r0 = 13.6 + (7 - k) * 4.8
				elip("Lava", V3(5.4, 12.4, 3.4), CF(x + math.sin(a + k * 0.05) * r0, 4 + k * 9.6, z + math.cos(a + k * 0.05) * r0) * ANG(0, a, 0) * ANG(rad(-26), 0, 0), if k % 2 == 0 then "#FF7A24" else "#FFB02E", { Sombra = false })
			end
		end
		local boca = parede("Fumaca", V3(16, 1, 16), CF(x, 82, z))
		boca.CanCollide, boca.CanQuery = false, false
		particulas(boca, "smoke_main", "#5A4448", 7, 6, 14, 22, { Cor2 = "#2A2024", Fim = 1.6, Transp = 0.35 })
		particulas(boca, "fire_main", "#FFB02E", 16, 2.2, 22, 8, { Cor2 = "#FF3D1A", Luz = 1, Abre = 22 })
		luz(boca, "#FF7A24", 60, 3)
	end)
	for i = 1, 15 do
		local x, z = (if i % 4 == 0 then 1 else -1) * rnd(8, 165), Z(rnd(668, 842))
		dentro(grupo("RochaQuente"), function()
			local k = rnd(1.6, 3.6)
			pedra(x, AGUA + 1, z, k, "#3E2A2E", M.Basalt)
			elip("Brasa", V3(4, 1.6, 3.4) * k, CF(x, AGUA + 2.4 * k, z), "#FF7A24", { Sombra = false })
		end)
	end
	for i = 1, 12 do
		local p = cil("PocaDeLava", rnd(8, 18), 0.8, CF(rnd(-165, 60), AGUA + 0.1, Z(rnd(668, 842))), "#FF8A24", NEON, { Transp = 0.15, Sombra = false })
		p:SetAttribute("Pulsa", true)
	end
end)

-- 7. Fossa Abissal
dentro(pastaArea.abismo, function()
	local cores = { "#5CF0FF", "#B388FF", "#FF5CF0", "#4DFFC2" }
	for i = 1, 20 do
		local x, z = (if i % 2 == 0 then 1 else -1) * rnd(20, 172), Z(rnd(860, 1050))
		dentro(grupo("CristalAbissal"), function()
			local k, cor = rnd(0.8, 2), cores[i % 4 + 1]
			for q = 0, 3 do
				bloco("Cristal", V3(3.4, 17 - q * 3, 3.4) * k, CF(x + q * 2.2 * k - 3, AGUA + 3 * k, z + (q % 2) * 2 * k) * ANG(rnd(-0.4, 0.4), rnd(0, 6), rnd(-0.4, 0.4)), cor, NEON, { Transp = 0.12, Sombra = false })
			end
		end)
	end
	-- redemoinho gigante
	dentro(grupo("Voragem"), function()
		local x, z = -78, Z(960)
		for k = 0, 6 do
			cil("Anel", 74 - k * 11, 0.5, CF(x, AGUA + 0.15 + k * 0.1, z), if k % 2 == 0 then "#1A1040" else "#3A2A8A", LISO, { Sombra = false, Transp = 0.1 })
		end
		local g = grupo("Braco")
		g:SetAttribute("Girar", -50)
		dentro(g, function()
			local eixo = cil("Olho", 9, 0.7, CF(x, AGUA + 1, z), "#05030E", LISO, { Sombra = false })
			g.PrimaryPart = eixo
			for b = 0, 3 do
				for k = 0, 5 do
					local a, r = b / 4 * math.pi * 2 + k * 0.42, 7 + k * 5
					elip("Espuma", V3(2.6 + k * 0.5, 0.5, 8 + k * 1.4), CF(x + math.sin(a) * r, AGUA + 1, z + math.cos(a) * r) * ANG(0, a + 1.9, 0), "#8F7CFF", { Sombra = false, Transp = 0.2 })
				end
			end
		end)
	end)
	-- tentáculos
	for i, d in { { 96, 905, 1.3 }, { 120, 922, 1 }, { 92, 938, 1.15 }, { 40, 1030, 1.4 }, { 66, 1040, 1 } } do
		dentro(grupo("Tentaculo"), function()
			local p = V3(d[1], AGUA - 6, Z(d[2]))
			local ang = i * 1.3
			for k = 1, 8 do
				local t = k / 8
				local q = p + V3(math.sin(ang + t * 2.6) * 3.2, 5.6 * (1 - t * 0.35), math.cos(ang + t * 2.6) * 3.2) * d[3]
				barra("Tentaculo", p - V3(0, 0.8, 0), q, (6.4 - k * 0.66) * d[3], if k % 2 == 0 then "#3A1F66" else "#472A7A", LISO)
				elip("Ventosa", V3(2, 2, 2) * d[3] * (1.1 - t * 0.7), CF(q + V3(0, 0, 2.2 * (1 - t * 0.6)) * d[3]), "#FF8AD6", { Sombra = false })
				p = q
			end
		end)
	end
end)

-- 8. Atlântida
dentro(pastaArea.atlantida, function()
	local function coluna(x, z, alt, inclina)
		dentro(grupo("Coluna"), function()
			local c = CF(x, AGUA, z) * ANG(inclina or 0, 0, inclina or 0)
			bloco("Base", V3(9, 2.4, 9), c * CF(0, 0.8, 0), "#F2EBDB", M.Marble)
			cil("Fuste", 6, alt, c * CF(0, alt / 2 + 1.6, 0), "#FFFFFF", M.Marble)
			for k = 1, 3 do
				cil("Anel", 6.5, 0.7, c * CF(0, alt * k / 4 + 1.6, 0), "#FFD98A", LISO, { Sombra = false })
			end
			bloco("Capitel", V3(8.6, 2, 8.6), c * CF(0, alt + 2.4, 0), "#FFD34D", LISO, { Reflexo = 0.1 })
		end)
	end
	dentro(grupo("Templo"), function()
		local x, z = -104, Z(1180)
		bloco("Plataforma", V3(86, 5, 62), CF(x, AGUA + 1, z), "#EDE4D0", M.Marble)
		bloco("Degrau", V3(74, 3, 52), CF(x, AGUA + 5, z), "#F7F0E0", M.Marble)
		for k = 0, 4 do
			coluna(x - 30 + k * 15, z + 21, 28)
			coluna(x - 30 + k * 15, z - 21, 28)
		end
		bloco("Entablamento", V3(78, 5, 56), CF(x, AGUA + 35, z), "#F7F0E0", M.Marble)
		bloco("Friso", V3(79, 1.4, 57), CF(x, AGUA + 38, z), "#FFD34D", LISO)
		for _, s in { -1, 1 } do
			cunha("Frontao", V3(56, 13, 39), CF(x + 19.5 * s, AGUA + 45, z) * ANG(0, rad(-90 * s), 0), "#3FC9AE", LISO)
		end
		-- tridente dourado no centro
		cil("Tridente", 1.8, 30, CF(x, AGUA + 20, z + 27), "#FFD34D", LISO, { Reflexo = 0.2 })
		for q = -1, 1 do
			cil("Dente", 1.3, 9, CF(x + q * 4, AGUA + 38 + (if q == 0 then 2 else 0), z + 27), "#FFD34D", LISO, { Reflexo = 0.2 })
		end
		bloco("Travessa", V3(9.4, 1.6, 1.6), CF(x, AGUA + 34, z + 27), "#FFD34D", LISO, { Reflexo = 0.2 })
	end)
	for i, d in { { 40, 1090, 26, 0 }, { 84, 1120, 14, 0.2 }, { 150, 1100, 30, 0 }, { 20, 1150, 18, -0.16 }, { 120, 1168, 24, 0 }, { 60, 1210, 30, 0 }, { 164, 1210, 16, 0.24 }, { 16, 1256, 22, 0 }, { 100, 1262, 28, 0.1 }, { -30, 1100, 12, -0.3 }, { -20, 1270, 26, 0 } } do
		coluna(d[1], Z(d[2]), d[3], d[4])
	end
	for _, d in { { 130, 1240, 20 }, { 54, 1172, 15 }, { -170, 1090, 17 } } do
		dentro(grupo("Domo"), function()
			cil("BaseDomo", d[3] * 1.5, 5, CF(d[1], AGUA + 1, Z(d[2])), "#F2EBDB", M.Marble)
			elip("Domo", V3(d[3] * 1.4, d[3] * 1.5, d[3] * 1.4), CF(d[1], AGUA + 4, Z(d[2])), "#3FC9AE")
			bola("Pinaculo", 2.6, CF(d[1], AGUA + 5 + d[3] * 0.76, Z(d[2])), "#FFD34D", NEON)
		end)
	end
end)

-- 9. Mar Cósmico
dentro(pastaArea.cosmico, function()
	local function planeta(x, y, d, tam, cor, corAnel)
		dentro(grupo("Planeta"), function(g)
			g:SetAttribute("Flutua", 3)
			local p = bola("Esfera", tam, CF(x, y, Z(d)), cor, LISO)
			g.PrimaryPart = p
			elip("Mancha", V3(tam * 1.01, tam * 0.2, tam * 1.01), CF(x, y + tam * 0.18, Z(d)) * ANG(0.2, 0, 0.3), corAnel, { Sombra = false })
			if corAnel then
				for k = 0, 23 do
					local a = k / 24 * math.pi * 2
					bloco("Anel", V3(tam * 0.24, 0.5, tam * 0.3), CF(x, y, Z(d)) * ANG(0.35, 0, 0.3) * ANG(0, a, 0) * CF(0, 0, -tam * 0.86), corAnel, NEON, { Transp = 0.25, Sombra = false })
				end
			end
		end)
	end
	planeta(-120, 58, 1360, 44, "#FF8A5C", "#FFD98A")
	planeta(136, 74, 1450, 58, "#5C7BFF", "#A8E8FF")
	planeta(30, 40, 1400, 16, "#7AF0C2", "#FFFFFF")
	planeta(-60, 84, 1500, 24, "#FF7AD9", "#FFE27A")
	for i = 1, 22 do
		local k = rnd(3, 11)
		local p = bloco("Asteroide", V3(k * 1.3, k, k * 1.1), CF((if i % 2 == 0 then 1 else -1) * rnd(12, 175), rnd(4, 46), Z(rnd(1300, 1530))) * ANG(rnd(0, 6), rnd(0, 6), rnd(0, 6)), if i % 3 == 0 then "#8A6BC9" else "#5A4A8F", M.Rock, { Sombra = false })
		p:SetAttribute("Flutua", rnd(1, 3))
	end
	for i = 1, 40 do
		local cor = ({ "#FFFFFF", "#FFE66D", "#7AF0FF", "#FF9DE8" })[i % 4 + 1]
		bola("Estrela", rnd(0.8, 2.2), CF(rnd(-190, 190), rnd(3, 70), Z(rnd(1296, 1536))), cor, NEON, { Sombra = false })
	end
	-- portal no fim do mundo
	dentro(grupo("PortalFinal"), function(g)
		local c = CF(0, 44, Z(1560))
		for k = 0, 35 do
			local a = k / 36 * math.pi * 2
			bloco("Aro", V3(9.4, 7, 7), c * ANG(0, 0, a) * CF(0, 48, 0), if k % 2 == 0 then "#B388FF" else "#5CF0FF", NEON, { Sombra = false })
		end
		local v = novo("Part", "Vortice", c * ANG(0, rad(90), 0), V3(1, 92, 92), "#3A0F7A", NEON, { Transp = 0.35, Sombra = false })
		v.Shape = Enum.PartType.Cylinder
		g.PrimaryPart = v
	end)
end)

-- visão do mar no modo de edição (o servidor troca por água de verdade ao iniciar)
local previa = bloco("PreviaDoMar", V3(1500, 1, 1600), CF(0, AGUA - 0.5, Z(808)), "#2FB4D6", LISO, { Transp = 0.35, Sombra = false })
previa.Parent = Mapa

fs.writeFile("mapa/Mapa.rbxm", roblox.serializeModel({ Mapa }))
print("mapa salvo:", pecas, "peças")
