--!nonstrict
--[[
	Caixa de ferramentas do construtor do mapa: blocos, penhascos quadriculados, árvores de bloco,
	cercas em X, placas. Estilo: tudo reto, duas cores que se alternam e topo de grama com franja.
]]
local roblox = require("@lune/roblox")

local Instance, CFrame, Color3, Enum = roblox.Instance, roblox.CFrame, roblox.Color3, roblox.Enum
local V3, CF, ANG, rad = roblox.Vector3.new, CFrame.new, CFrame.Angles, math.rad
local UDim2, UDim = roblox.UDim2, roblox.UDim
local M = Enum.Material
local LISO, NEON = M.SmoothPlastic, M.Neon

local P = { Total = 0, Malhas = 0 }

-- sorteio sempre igual, para o mapa sair idêntico a cada geração
local semente = 20260
function P.rnd(a, b)
	semente = (semente * 16807) % 2147483647
	local x = semente / 2147483647
	return if a then a + (b - a) * x else x
end
local rnd = P.rnd

local function hex(c)
	return if typeof(c) == "string" then Color3.fromHex(c) else c
end
P.hex = hex

-- clareia (k > 0) ou escurece (k < 0)
function P.tom(c, k)
	c = hex(c)
	local alvo = if k > 0 then 1 else 0
	k = math.abs(k)
	return Color3.new(c.R + (alvo - c.R) * k, c.G + (alvo - c.G) * k, c.B + (alvo - c.B) * k)
end

local pai -- pasta atual
function P.pai()
	return pai
end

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
	P.Total += 1
	return p
end
P.novo = novo

function P.bloco(nome, tam, cf, cor, mat, o)
	return novo("Part", nome, cf, tam, cor, mat, o)
end
function P.cunha(nome, tam, cf, cor, mat, o)
	return novo("WedgePart", nome, cf, tam, cor, mat, o)
end
function P.canto(nome, tam, cf, cor, mat, o)
	return novo("CornerWedgePart", nome, cf, tam, cor, mat, o)
end
-- cilindro em pé: altura no Y
function P.cil(nome, diam, alt, cf, cor, mat, o)
	local p = novo("Part", nome, cf * ANG(0, 0, rad(90)), V3(alt, diam, diam), cor, mat, o)
	p.Shape = Enum.PartType.Cylinder
	return p
end
function P.bola(nome, diam, cf, cor, mat, o)
	local p = novo("Part", nome, cf, V3(diam, diam, diam), cor, mat, o)
	p.Shape = Enum.PartType.Ball
	return p
end
-- volume arredondado "de bloquinho": três caixas cruzadas. Os pequenos viram um bloco só.
function P.vol(nome, tam, cf, cor, o)
	local menor = math.min(tam.X, tam.Y, tam.Z)
	if menor < 2.6 or (o and o.Um) then
		return novo("Part", nome, cf, tam * 0.9, cor, o and o.Mat or LISO, o)
	end
	local a = novo("Part", nome, cf, V3(tam.X, tam.Y * 0.7, tam.Z * 0.7), cor, o and o.Mat or LISO, o)
	novo("Part", nome, cf, V3(tam.X * 0.7, tam.Y, tam.Z * 0.7), P.tom(cor, 0.05), o and o.Mat or LISO, o)
	novo("Part", nome, cf, V3(tam.X * 0.7, tam.Y * 0.7, tam.Z), P.tom(cor, -0.05), o and o.Mat or LISO, o)
	return a
end
-- barra entre dois pontos
function P.barra(nome, a, b, esp, cor, mat, o)
	local cima = if math.abs((b - a).Unit.Y) > 0.95 then V3(1, 0, 0) else V3(0, 1, 0)
	return novo("Part", nome, CFrame.lookAt((a + b) / 2, b, cima), V3(esp, o and o.Alt or esp, (b - a).Magnitude), cor, mat, o)
end
function P.parede(nome, tam, cf)
	return P.bloco(nome, tam, cf, "#FFFFFF", LISO, { Colide = true, Transp = 1, Sombra = false })
end

function P.grupo(nome, classe, onde)
	local g = Instance.new(classe or "Model")
	g.Name = nome
	g.Parent = onde or pai
	return g
end
function P.dentro(g, fn)
	local antes = pai
	pai = g
	fn(g)
	pai = antes
	return g
end

local bloco, cunha, dentro, grupo, tom = P.bloco, P.cunha, P.dentro, P.grupo, P.tom

---------------------------------------------------------------------------------- marcas de malha
--[[
	Os blocos daqui são a reserva. Um grupo MARCADO também diz quais malhas do catálogo (Compartilhado.Cenario)
	entram no lugar dele quando o jogo abre; quem troca é src/cliente/Cenario.luau.
	Atributo "Cen": uma linha por malha, com tipo;variante;cores;medidas;escala;detalhe;tinta;posição e giro.
]]
local alvo -- grupo que está recebendo marcas
local sv = 777
function P.variante(n) -- sorteio próprio, para não mudar o resto do mapa
	sv = (sv * 16807) % 2147483647
	return sv % n + 1
end
function P.giro()
	return CFrame.Angles(0, P.variante(3600) / 3600 * math.pi * 2, 0)
end
-- o: V (variante), C (cores), P (medidas), S (escala: número ou Vector3), T (cor das partes tingidas),
-- Longe (sempre no detalhe baixo), Em (grupo)
function P.malha(tipo, cf, o)
	o = o or {}
	local s = o.S or 1
	local n = {}
	for i, x in { cf:GetComponents() } do
		n[i] = string.format(if i <= 3 then "%.2f" else "%.4f", x):gsub("%.?0+$", "")
	end
	local e = if type(s) == "number" then string.format("%.3f", s) else string.format("%.3f,%.3f,%.3f", s.X, s.Y, s.Z)
	local linha = table.concat({ tipo, o.V or 1, table.concat(o.C or {}, "|"), table.concat(o.P or {}, ","), e, if o.Longe then 1 else 0, o.T or "", table.concat(n, ",") }, ";")
	local g = o.Em or alvo
	local antes = g:GetAttribute("Cen")
	g:SetAttribute("Cen", if antes then antes .. "\n" .. linha else linha)
	P.Malhas += 1
end
local marcado
function P.marcado(nome, fn, onde)
	local g = grupo(nome, nil, onde)
	local antes = alvo
	alvo = g
	dentro(g, fn)
	alvo = antes
	return g
end
marcado = P.marcado
-- marca avulsa, sem blocos de reserva
function P.so(nome, tipo, cf, o)
	return P.marcado(nome, function()
		P.malha(tipo, cf, o)
	end)
end
-- peça que continua aparecendo depois da troca
function P.fica(p)
	p:SetAttribute("Fica", true)
	return p
end

---------------------------------------------------------------------------------- textos
P.Fonte = roblox.Font.new("rbxasset://fonts/families/Montserrat.json", Enum.FontWeight.Heavy, Enum.FontStyle.Normal)
P.FonteItalica = roblox.Font.new("rbxasset://fonts/families/Montserrat.json", Enum.FontWeight.Heavy, Enum.FontStyle.Italic)

local function rotulo(l, i, g)
	local alvo = g
	if l.Fundo then
		local q = Instance.new("Frame")
		q.Name = (l.Nome or "Linha" .. i) .. "Fundo"
		q.BackgroundColor3 = hex(l.Fundo)
		q.BorderSizePixel = 0
		q.Size = UDim2.fromScale(l.W or 0.92, l.H)
		q.Position = UDim2.fromScale(l.X or 0.5, l.Y)
		q.AnchorPoint = roblox.Vector2.new(0.5, 0.5)
		q.Parent = g
		local r = Instance.new("UICorner")
		r.CornerRadius = UDim.new(0.16, 0)
		r.Parent = q
		local s = Instance.new("UIStroke")
		s.Color = hex("#0C0E18")
		s.Thickness = l.Esp or 4
		s.Parent = q
		alvo = q
	end
	local t = Instance.new("TextLabel")
	t.Name = l.Nome or ("Linha" .. i)
	t.BackgroundTransparency = 1
	t.Size = if l.Fundo then UDim2.fromScale(0.9, 0.78) else UDim2.fromScale(l.W or 0.92, l.H)
	t.Position = if l.Fundo then UDim2.fromScale(0.5, 0.5) else UDim2.fromScale(l.X or 0.5, l.Y)
	t.AnchorPoint = roblox.Vector2.new(0.5, 0.5)
	t.FontFace = if l.Italico then P.FonteItalica else P.Fonte
	t.Text = l.T
	t.TextScaled = true
	t.TextColor3 = hex(l.Cor or "#FFFFFF")
	t.Parent = alvo
	if l.Contorno ~= false then
		local s = Instance.new("UIStroke")
		s.Color = hex(l.Contorno or "#101018")
		s.Thickness = l.Esp or 4
		s.LineJoinMode = Enum.LineJoinMode.Round
		s.Parent = t
	end
	return t
end

-- placa com texto (SurfaceGui). linhas = { {T, H, Y, X?, W?, Cor?, Nome?, Contorno?, Fundo?, Italico?} }
function P.texto(peca, face, linhas, o)
	o = o or {}
	local g = Instance.new("SurfaceGui")
	g.Name = o.Nome or "Texto"
	g.Face = Enum.NormalId[face]
	g.SizingMode = Enum.SurfaceGuiSizingMode.PixelsPerStud
	g.PixelsPerStud = o.Ppe or 40
	g.LightInfluence = o.Luz or 0.2
	g.Parent = peca
	for i, l in linhas do
		rotulo(l, i, g)
	end
	return g
end

-- letreiro flutuante, igual aos das lojas dos vídeos
function P.flutuante(peca, altura, larg, alt, linhas, distancia)
	local g = Instance.new("BillboardGui")
	g.Name = "Rotulo"
	g.Size = UDim2.fromScale(larg, alt)
	g.StudsOffsetWorldSpace = V3(0, altura, 0)
	g.MaxDistance = distancia or 170
	g.LightInfluence = 0
	g.Parent = peca
	for i, l in linhas do
		rotulo(l, i, g)
	end
	return g
end

function P.luz(peca, cor, alcance, brilho)
	local l = Instance.new("PointLight")
	l.Color = hex(cor)
	l.Range = alcance
	l.Brightness = brilho or 1.5
	l.Shadows = false
	l.Parent = peca
end

function P.particulas(peca, tex, cor, taxa, vida, vel, tam, o)
	o = o or {}
	local NS, NK = roblox.NumberSequence.new, roblox.NumberSequenceKeypoint.new
	local p = Instance.new("ParticleEmitter")
	p.Texture = "rbxasset://textures/particles/" .. tex .. ".dds"
	p.Color = roblox.ColorSequence.new(hex(cor), hex(o.Cor2 or cor))
	p.Rate = taxa
	p.Lifetime = roblox.NumberRange.new(vida * 0.7, vida)
	p.Speed = roblox.NumberRange.new(vel * 0.6, vel)
	p.Size = NS({ NK(0, tam * 0.3), NK(0.4, tam), NK(1, tam * (o.Fim or 0)) })
	p.Transparency = NS({ NK(0, 0.6), NK(0.3, o.Transp or 0.2), NK(1, 1) })
	p.LightEmission = o.Luz or 0
	p.SpreadAngle = roblox.Vector2.new(o.Abre or 15, o.Abre or 15)
	p.RotSpeed = roblox.NumberRange.new(-30, 30)
	p.Rotation = roblox.NumberRange.new(0, 360)
	p.Parent = peca
end

---------------------------------------------------------------------------------- chão e penhascos
-- plaquinhas alternadas em cima de um piso que já existe
function P.xadrez(nome, x0, x1, z0, z1, y, passo, cor, o)
	o = o or {}
	local nx, nz = math.max(1, math.floor((x1 - x0) / passo + 0.5)), math.max(1, math.floor((z1 - z0) / passo + 0.5))
	local tx, tz = (x1 - x0) / nx, (z1 - z0) / nz
	for i = 0, nx - 1 do
		for j = 0, nz - 1 do
			if (i + j + (o.Par or 0)) % 2 == 0 then
				local x, z = x0 + (i + 0.5) * tx, z0 + (j + 0.5) * tz
				if not o.Fora or not o.Fora(x, z) then
					bloco(nome, V3(tx, o.Esp or 0.12, tz), CF(x, y, z), cor, o.Mat, { Sombra = false })
				end
			end
		end
	end
end

local NORMAL = { N = V3(0, 0, -1), S = V3(0, 0, 1), L = V3(1, 0, 0), O = V3(-1, 0, 0) }

--[[
	Degrau de terreno: caixa de x0..x1, z0..z1 e altura y0..y1.
	c = { parede1, parede2, topo, franja }; faces = "NO" etc. (quais lados aparecem e ganham xadrez)
	N olha para o mar (-Z), S para o fundo (+Z), L para +X, O para -X.
]]
function P.degrau(x0, x1, z0, z1, y0, y1, c, faces, o)
	o = o or {}
	local cx, cz, lx, lz, alt = (x0 + x1) / 2, (z0 + z1) / 2, x1 - x0, z1 - z0, y1 - y0
	bloco("Penhasco", V3(lx, alt, lz), CF(cx, (y0 + y1) / 2, cz), c[1], o.Mat, { Colide = true, Sombra = o.Sombra ~= false })
	local e = o.Aba or 1.3 -- quanto a grama passa da parede
	local gt = o.Grama or 2.6
	local ex0, ex1 = if string.find(faces, "O") then e else 0, if string.find(faces, "L") then e else 0
	local ez0, ez1 = if string.find(faces, "N") then e else 0, if string.find(faces, "S") then e else 0
	if gt > 0 then
		bloco("Topo", V3(lx + ex0 + ex1, gt, lz + ez0 + ez1), CF(cx + (ex1 - ex0) / 2, y1 - gt / 2 + 0.35, cz + (ez1 - ez0) / 2), c[3], o.MatTopo, { Colide = true, Sombra = true })
	end
	local passo = o.Passo or 9
	for f in string.gmatch(faces, ".") do
	P.marcado("Paredao", function()
		local n = NORMAL[f]
		-- a malha começa onde a parede aparece (acima da água, do chão ou do degrau vizinho)
		local pe = math.max(y0, o.Pe and o.Pe[f] or if y0 < 0 then 0 else y0)
		local altM = math.floor((y1 - pe) * 10 + 0.5) / 10
		local comp = if n.X ~= 0 then lz else lx
		local centro = V3(cx, (y0 + y1) / 2, cz) + V3(n.X * lx / 2, 0, n.Z * lz / 2)
		local cf = CFrame.lookAt(centro, centro + n)
		-- módulos de malha: largura 36 esticada para fechar a conta
		local nm = math.max(1, math.floor(comp / 36 + 0.5))
		for i = 0, if altM > 1.5 then nm - 1 else -1 do
			P.malha("parede", cf * CF(-comp / 2 + (i + 0.5) * comp / nm, alt / 2 - altM, 0), {
				V = (i + (o.Giro or 0)) % (if o.Longe then 1 else 2) + 1, C = { c[1], c[2], c[3], c[4] or c[3] },
				P = { 36, altM, o.Estilo or "barro", e, gt }, S = V3(comp / nm / 36, 1, 1), Longe = o.Longe,
			})
		end
		local nx, ny = math.max(1, math.floor(comp / passo + 0.5)), math.max(1, math.floor(alt / passo + 0.5))
		local tx, ty = comp / nx, alt / ny
		for i = 0, nx - 1 do
			for j = 0, ny - 1 do
				if (i + j) % 2 == 0 then
					bloco("Xadrez", V3(tx, ty, 0.6), cf * CF(-comp / 2 + (i + 0.5) * tx, -alt / 2 + (j + 0.5) * ty, 0), c[2], o.Mat, { Sombra = false })
				end
			end
		end
		-- franja: a grama escorre pela parede em blocos de tamanhos diferentes
		if gt > 0 and o.Franja ~= false then
			local nf = math.max(1, math.floor(comp / (passo * 0.62)))
			for i = 0, nf - 1 do
				if rnd() < (o.Chance or 0.62) then
					local larg, queda = passo * rnd(0.28, 0.56), rnd(1.2, passo * 0.62)
					bloco("Franja", V3(larg, queda, 1), cf * CF(-comp / 2 + (i + 0.5) * comp / nf, alt / 2 - gt + 0.5 - queda / 2 + 0.2, -(e - 0.62)), c[4] or c[3], o.MatFranja or o.MatTopo, { Sombra = false })
				end
			end
		end
	end)
	end
end

---------------------------------------------------------------------------------- plantas de bloco
-- copa = duas cores que se alternam
local function tom2(c, k)
	return "#" .. tom(c, k):ToHex()
end
P.tomHex = tom2
local COPAS = {
	{ "#5FC63A", "#4DB02C", Malha = { "#2E8A2C", "#84D94A" } },
	{ "#4FBF4A", "#3EA83C", Malha = { "#1F7F3C", "#66CC5C" } },
	{ "#7AD048", "#66BC38", Malha = { "#4A9426", "#A8E65A" } },
}
function P.arvore(x, y, z, k, cores)
	k = k or 1
	local c = cores or COPAS[math.floor(rnd(1, 3.99))]
	local g = CF(x, y, z) * ANG(0, rad(math.floor(rnd(0, 4)) * 90 + rnd(-8, 8)), 0)
	return P.marcado("Arvore", function()
		P.malha("arvore", CF(x, y, z) * P.giro(), { V = P.variante(3), S = k, C = c.Malha or { tom2(c[2], -0.3), tom2(c[1], 0.24) } })
		bloco("Tronco", V3(2.2, 7, 2.2) * k, g * CF(0, 3.5 * k, 0), "#8A5530")
		bloco("Raiz", V3(3.4, 1.2, 3.4) * k, g * CF(0, 0.6 * k, 0), "#744526", nil, { Sombra = false })
		bloco("Copa", V3(12, 4.4, 9) * k, g * CF(0, 8.4 * k, 0), c[1])
		bloco("Copa", V3(9, 5.4, 12) * k, g * CF(0, 8.8 * k, 0), c[2])
		bloco("Copa", V3(8.6, 4, 8.6) * k, g * CF(0.6 * k, 12.6 * k, -0.4 * k), c[1])
		bloco("Copa", V3(4.8, 2.6, 4.8) * k, g * CF(-0.4 * k, 15.6 * k, 0.5 * k), tom(c[1], 0.1))
	end)
end
function P.pinheiro(x, y, z, k, cores)
	k = k or 1
	local c = cores or { "#2F8F46", "#267A3A" }
	local g = CF(x, y, z) * ANG(0, rnd(0, 1.5), 0)
	return P.marcado("Pinheiro", function()
		P.malha("pinheiro", CF(x, y, z) * P.giro(), { V = P.variante(2), S = k, C = c.Malha or { "#1C6B34", "#4FB055" }, Longe = y > 50 })
		bloco("Tronco", V3(2, 5, 2) * k, g * CF(0, 2.5 * k, 0), "#6B4226")
		for i = 0, 4 do
			local l = (11 - i * 2.2) * k
			bloco("Copa", V3(l, 2.7 * k, l), g * CF(0, (5.4 + i * 2.7) * k, 0) * ANG(0, rad(i * 22), 0), c[i % 2 + 1])
		end
		bloco("Copa", V3(1.2, 2, 1.2) * k, g * CF(0, 19 * k, 0), if cores and cores[3] then cores[3] else c[1])
	end)
end
function P.arbusto(x, y, z, k, cor, folhas)
	k = k or 1
	cor = cor or "#52B83A"
	P.marcado("Arbusto", function()
		local v = P.variante(3)
		P.malha("arbusto", CF(x, y, z) * P.giro(), { V = v, S = k, C = if folhas then folhas else { "#2C8230", "#86DB52", ({ "#FFFFFF", "#FF8AC2", "#FFD23F" })[v] } })
		bloco("Arbusto", V3(5.4, 2.8, 3.8) * k, CF(x, y + 1.4 * k, z), cor)
		bloco("Arbusto", V3(3.4, 3.8, 2.8) * k, CF(x + 0.7 * k, y + 1.9 * k, z + 0.4 * k), tom(cor, 0.1), nil, { Sombra = false })
	end)
end
function P.flor(x, y, z, cor)
	P.marcado("Flor", function()
	P.malha("flor", CF(x, y, z) * P.giro(), { C = { cor, "#FFD23F" } })
	bloco("Caule", V3(0.3, 1.6, 0.3), CF(x, y + 0.8, z), "#3E9A3A", nil, { Sombra = false })
	bloco("Petalas", V3(1.5, 0.5, 0.6), CF(x, y + 1.8, z), cor, nil, { Sombra = false })
	bloco("Petalas", V3(0.6, 0.52, 1.5), CF(x, y + 1.8, z), cor, nil, { Sombra = false })
	bloco("Miolo", V3(0.55, 0.7, 0.55), CF(x, y + 1.85, z), "#FFD23F", nil, { Sombra = false })
	end)
end
-- moita de capim solta: só existe em malha
function P.capim(x, y, z, k)
	P.so("Capim", "capim", CF(x, y, z) * P.giro(), { V = P.variante(3), S = k or 1 })
end
function P.cogumelo(x, y, z, k, cor)
	P.marcado("Cogumelo", function()
	P.malha("cogumelo", CF(x, y, z) * P.giro(), { S = k, C = { cor or "#F0403A", "#FFFFFF", "#FFF3DC" } })
	bloco("Pe", V3(1.6, 2.6, 1.6) * k, CF(x, y + 1.3 * k, z), "#FFF3DC")
	bloco("Chapeu", V3(5, 1.6, 5) * k, CF(x, y + 3.2 * k, z), cor or "#F0403A")
	bloco("Chapeu", V3(3.4, 1.3, 3.4) * k, CF(x, y + 4.5 * k, z), tom(cor or "#F0403A", 0.1), nil, { Sombra = false })
	for _, q in { { 1.6, 0.6, 1.7 }, { -1.5, 0.2, 1.2 }, { 0.3, 0.7, -1.6 }, { -0.5, 1.9, 0.4 } } do
		bloco("Pinta", V3(1, 0.5, 1) * k, CF(x + q[1] * k, y + (3.4 + q[2] * 0.75) * k, z + q[3] * k), "#FFFFFF", nil, { Sombra = false })
	end
	end)
end
function P.pedra(x, y, z, k, cor, cor2)
	k = k or 1
	local musgo = if cor then "" else nil
	cor = cor or "#A9B0BC"
	P.marcado("Pedras", function()
		P.malha("pedra", CF(x, y, z) * P.giro(), { V = P.variante(2), S = k, C = { cor, cor2 or tom2(cor, -0.14), musgo } })
		bloco("Pedra", V3(5, 3.2, 4.2) * k, CF(x, y + 1.4 * k, z) * ANG(0, rnd(0, 3), 0), cor)
		bloco("Pedra", V3(3, 2.2, 3) * k, CF(x + 2.8 * k, y + 0.9 * k, z + 1.2 * k) * ANG(0, rnd(0, 3), 0), cor2 or tom(cor, -0.08), nil, { Sombra = false })
	end)
end
function P.palmeira(x, y, z, k, giro)
	k = k or 1
	giro = giro or rnd(0, 6)
	return P.marcado("Coqueiro", function()
		P.malha("palmeira", CF(x, y, z) * ANG(0, giro, 0), { V = P.variante(2), S = k })
		local dir = V3(math.sin(giro), 0, math.cos(giro))
		local p = V3(x, y, z)
		for i = 1, 6 do
			local q = V3(x, y + i * 3 * k, z) + dir * (i * i * 0.16 * k)
			P.barra("Tronco", p - V3(0, 0.2, 0), q + V3(0, 0.2, 0), (2 - i * 0.12) * k, if i % 2 == 0 then "#C08A50" else "#A87440")
			p = q
		end
		for i = 0, 5 do
			local a = giro + i / 6 * math.pi * 2
			local d = V3(math.sin(a), 0, math.cos(a))
			local t0 = p + V3(0, 0.5 * k, 0)
			local t1 = t0 + d * 4 * k + V3(0, 0.9 * k, 0)
			local t2 = t1 + d * 3.4 * k - V3(0, 1.7 * k, 0)
			for q, s in { { t0, t1, 2.6 }, { t1, t2, 2 } } do
				bloco("Folha", V3(s[3] * k, 0.5 * k, (s[2] - s[1]).Magnitude + 0.5 * k), CFrame.lookAt((s[1] + s[2]) / 2, s[2]), if (i + q) % 2 == 0 then "#5CCB3F" else "#46B030")
			end
		end
		for i = 1, 3 do
			bloco("Coco", V3(1.2, 1.2, 1.2) * k, CF(p + V3(math.sin(i * 2.1) * 1.1 * k, -0.4 * k, math.cos(i * 2.1) * 1.1 * k)), "#7A4A28", nil, { Sombra = false })
		end
	end)
end

---------------------------------------------------------------------------------- objetos de fazenda
-- cerca com travas em X entre dois pontos (altura fixa); cor da madeira e dos mourões
function P.cercaX(a, b, paineis, madeira, poste, o)
	o = o or {}
	local h = o.Alt or 4.6
	madeira, poste = madeira or "#D07A30", poste or "#6B4332"
	for i = 0, paineis do
		if not (o.SemPonta and (i == 0 or i == paineis)) then
			local p = a:Lerp(b, i / paineis)
			marcado("Moirao", function()
				P.malha("mourao", CF(p) * P.giro(), { V = P.variante(2), P = { h + 0.7 }, C = { "#F4F1EC", "T_Wood" }, T = "@Mourao" })
				bloco("Mourao", V3(1.3, h + 0.7, 1.3), CF(p + V3(0, (h + 0.7) / 2, 0)), poste)
			end)
		end
	end
	for i = 0, paineis - 1 do
		local p, q = a:Lerp(b, i / paineis), a:Lerp(b, (i + 1) / paineis)
		marcado("Painel", function()
		local comp = (q - p).Magnitude
		P.malha("cerca", CFrame.lookAt((p + q) / 2, (p + q) / 2 + (q - p):Cross(V3(0, 1, 0))), { V = P.variante(2), P = { 13, h }, S = V3(comp / 13, 1, 1), C = { "#F4F1EC", "T_WoodPlanks" }, T = "@Cerca" })
		P.barra("Cerca", p + V3(0, h - 0.3, 0), q + V3(0, h - 0.3, 0), 0.55, madeira, nil, { Alt = 0.85 })
		P.barra("Cerca", p + V3(0, 1, 0), q + V3(0, 1, 0), 0.55, madeira, nil, { Alt = 0.85, Sombra = false })
		P.barra("CercaX", p + V3(0, 1.3, 0), q + V3(0, h - 0.6, 0), 0.4, tom(madeira, -0.1), nil, { Alt = 0.6, Sombra = false })
		P.barra("CercaX", p + V3(0, h - 0.6, 0), q + V3(0, 1.3, 0), 0.36, tom(madeira, -0.1), nil, { Alt = 0.6, Sombra = false })
		end)
	end
end
function P.feno(x, y, z, giro, k)
	k = k or 1
	local c = CF(x, y + 1.5 * k, z) * ANG(0, giro or 0, 0)
	P.marcado("Feno", function()
		P.malha("feno", CF(x, y, z) * ANG(0, giro or 0, 0), { S = k })
		bloco("Feno", V3(5, 3, 3.4) * k, c, "#F0C64E", nil, { Colide = true })
		for _, s in { -1.3, 1.3 } do
			bloco("Corda", V3(0.4, 3.1, 3.5) * k, c * CF(s * k, 0, 0), "#C8503F", nil, { Sombra = false })
		end
	end)
end
function P.barril(x, y, z, k)
	k = k or 1
	P.marcado("Barril", function()
		P.malha("barril", CF(x, y, z) * P.giro(), { S = k })
		P.cil("Barril", 3 * k, 4 * k, CF(x, y + 2 * k, z), "#B0703A", nil, { Colide = true })
		for _, h in { 0.8, 3.2 } do
			P.cil("Aro", 3.2 * k, 0.5 * k, CF(x, y + h * k, z), "#4A4E57", nil, { Sombra = false })
		end
	end)
end
function P.caixote(x, y, z, k, giro)
	local c = CF(x, y + 2 * k, z) * ANG(0, giro or 0, 0)
	P.marcado("Caixote", function()
		P.malha("caixote", CF(x, y, z) * ANG(0, giro or 0, 0), { S = k })
		bloco("Caixote", V3(4, 4, 4) * k, c, "#C98A4B", nil, { Colide = true })
		for _, s in { -1.7, 1.7 } do
			bloco("Ripa", V3(4.2, 0.6, 4.2) * k, c * CF(0, s * k, 0), "#A86C36", nil, { Sombra = false })
		end
	end)
end
function P.poste(x, y, z)
	P.marcado("PosteDeLuz", function()
	P.malha("poste", CF(x, y, z))
	bloco("PostePe", V3(1.8, 1.2, 1.8), CF(x, y + 0.6, z), "#3E4558")
	bloco("Poste", V3(0.8, 11, 0.8), CF(x, y + 5.5, z), "#4A526A")
	bloco("Braco", V3(3.6, 0.5, 0.6), CF(x, y + 10.8, z), "#3E4558", nil, { Sombra = false })
	for _, l in { -1.4, 1.4 } do
		local p = bloco("Lampiao", V3(1.1, 1.5, 1.1), CF(x + l, y + 9.6, z), "#FFE9A6", NEON, { Sombra = false })
		p:SetAttribute("Lampiao", true)
	end
	end)
end
-- anel de luz no chão com um disco no meio (ponto de interação)
function P.anel(x, y, z, raio, cor)
	-- aro de luz: um disco neon e, por cima, um disco claro um pouco menor
	P.cil("Anel", raio * 2 + 0.9, 0.3, CF(x, y, z), cor, Enum.Material.Neon, { Sombra = false })
	P.cil("AnelMeio", raio * 2 - 0.9, 0.34, CF(x, y + 0.02, z), tom(cor, 0.62), nil, { Sombra = false })
end
-- nuvem de blocos
function P.nuvem(x, y, z, k)
	return P.marcado("Nuvem", function()
		P.malha("nuvem", CF(x, y, z), { V = P.variante(3), S = k, Longe = true })
		for i, q in { { 0, 0, 30, 9, 16 }, { -15, -2, 18, 7, 13 }, { 16, -2, 20, 7, 14 }, { -5, 6, 16, 8, 11 }, { 8, 5, 13, 6, 10 } } do
			bloco("Nuvem", V3(q[3], q[4], q[5]) * k, CF(x + q[1] * k, y + q[2] * k, z + (i % 2) * 2 * k), if i % 2 == 0 then "#F4FAFF" else "#FFFFFF", nil, { Sombra = false })
		end
	end)
end

return P
