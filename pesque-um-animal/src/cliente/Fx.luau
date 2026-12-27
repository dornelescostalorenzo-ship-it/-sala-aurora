--!nonstrict
-- Efeitos rápidos reaproveitados: respingo, anéis, raios, explosões de partículas e textos flutuantes.
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local TweenService = game:GetService("TweenService")
local C = ReplicatedStorage:WaitForChild("Compartilhado")
local Peca = require(C.Peca)
local Kit = require(script.Parent.Kit)

local Fx = {}
local V3, CF, ANG = Vector3.new, CFrame.new, CFrame.Angles
local NEON = Enum.Material.Neon
local sorteio = Random.new()

local pasta = Instance.new("Folder")
pasta.Name = "PescaFx"
pasta.Parent = workspace
Fx.Pasta = pasta

local function cor(c)
	return if type(c) == "string" then Color3.fromHex(c) else c
end
Fx.CorDe = cor

function Fx.Anima(i: Instance, t: number, props, estilo: Enum.EasingStyle?, dir: Enum.EasingDirection?, atraso: number?): Tween
	local tw = TweenService:Create(i, TweenInfo.new(t, estilo or Enum.EasingStyle.Quad, dir or Enum.EasingDirection.Out, 0, false, atraso or 0), props)
	tw:Play()
	return tw
end
local Anima = Fx.Anima

function Fx.Sumir(i: Instance, t: number)
	task.delay(t, function()
		i:Destroy()
	end)
end

-- Anel deitado que cresce e some (ondas na água, impacto).
function Fx.Anel(pos: Vector3, r0: number, r1: number, t: number, c, o)
	o = o or {}
	local fino = (o.Larg or 0.7) * 1.4 / r1
	local forma = if fino < 0.075 then "anelfino" elseif fino < 0.16 then "anel" else "anelgrosso"
	if Peca.Buscar and Peca.Buscar(forma) then
		local alto = math.max(o.Alt or 0.25, (o.Larg or 0.7) * 0.7)
		local cf = CF(pos) * (o.Giro or CF())
		local p = Peca.Nova(forma, V3(r0 * 2, alto, r0 * 2), cf, c, { Mat = o.Mat or NEON, Transp = o.Transp or 0.1, Pai = o.Pai or pasta })
		Anima(p, t, { CFrame = cf * CF(0, o.Sobe or 0, 0), Size = V3(r1 * 2, alto * (o.AltFim or 0.4), r1 * 2), Transparency = 1 }, o.Estilo)
		Fx.Sumir(p, t + 0.05)
		return p
	end
	local n = o.N or 20
	local m, raiz = Peca.Modelo("Anel", CF(pos) * (o.Giro or CF()), o.Pai or pasta)
	local pecas = {}
	for i = 0, n - 1 do
		local a = i / n * math.pi * 2
		local cf0 = ANG(0, a, 0) * CF(0, 0, -r0)
		local p = Peca.Nova("bloco", V3(math.max(r0 * 6.4 / n, 0.1), o.Alt or 0.25, o.Larg or 0.7), raiz.CFrame * cf0, c, { Mat = o.Mat or NEON, Transp = o.Transp or 0.1, Pai = m })
		Anima(p, t, {
			CFrame = raiz.CFrame * ANG(0, a, 0) * CF(0, o.Sobe or 0, -r1), Size = V3(r1 * 6.4 / n, (o.Alt or 0.25) * (o.AltFim or 0.4), (o.Larg or 0.7) * 1.4), Transparency = 1,
		}, o.Estilo)
		table.insert(pecas, p)
	end
	Fx.Sumir(m, t + 0.05)
	return m
end

-- Gotas ou pedaços voando em arco. Forma: gota (padrão), bloco (vira caco facetado), moeda, pixel (cubo mesmo)...
local TROCA = { bloco = { "caco", "caco2", "caco3" }, pixel = { "bloco" } }
function Fx.Pedacos(pos: Vector3, n: number, forca: number, tam: number, cores, o)
	o = o or {}
	local formas = TROCA[o.Forma] or { o.Forma or "gota" }
	for i = 1, n do
		local a, alto = sorteio:NextNumber(0, math.pi * 2), sorteio:NextNumber(0.5, 1)
		local dir = V3(math.sin(a) * sorteio:NextNumber(0.25, 1), 0, math.cos(a) * sorteio:NextNumber(0.25, 1))
		local k = tam * sorteio:NextNumber(0.6, 1.3)
		local p = Peca.Nova(formas[i % #formas + 1], if o.Forma == "moeda" then V3(k, k * 0.22, k) else V3(k, k, k), CF(pos), cores[(i - 1) % #cores + 1], { Mat = o.Mat, Transp = o.Transp or 0, Pai = o.Pai or pasta })
		local t = (o.Tempo or 0.8) * sorteio:NextNumber(0.75, 1.15)
		local topo = pos + dir * forca * 0.55 + V3(0, forca * alto * (o.Alto or 1), 0)
		local fim = pos + dir * forca - V3(0, o.Cai or 1.5, 0)
		Anima(p, t * 0.45, { CFrame = CF(topo) * ANG(a, a * 2, 0) }, Enum.EasingStyle.Quad, Enum.EasingDirection.Out)
		Anima(p, t * 0.55, { CFrame = CF(fim) * ANG(a * 3, a, a), Size = p.Size * 0.4 }, Enum.EasingStyle.Quad, Enum.EasingDirection.In, t * 0.45)
		Fx.Sumir(p, t + 0.05)
	end
end

-- Coroa de água: blocos que saltam em volta, uma coluna no meio, gotas e um anel.
function Fx.Respingo(pos: Vector3, k: number, c, o)
	o = o or {}
	c = c or "#E9FBFF"
	local pai = o.Pai or pasta
	Fx.Anel(pos + V3(0, 0.1, 0), 0.6 * k, 4.6 * k, 0.7, c, { Larg = 0.6 * k, Mat = Enum.Material.SmoothPlastic, Transp = 0.15, N = 16, Pai = o.Pai })
	Fx.Pedacos(pos, math.floor(6 + 4 * k), 4.4 * k, 0.5 * math.sqrt(k), { c, "#FFFFFF", "#A9E8FF" }, { Forma = "bloco", Pai = o.Pai })
	if Peca.Buscar and Peca.Buscar("coroa") and Peca.Buscar("jorro") then
		local volta = CF(pos) * ANG(0, sorteio:NextNumber(0, 6), 0)
		local p = Peca.Nova("coroa", V3(1.6 * k, 0.3, 1.6 * k), volta, c, { Transp = 0.06, Pai = pai })
		Anima(p, 0.22, { Size = V3(5.6 * k, 4 * k, 5.6 * k), CFrame = volta * CF(0, 1.7 * k, 0) })
		Anima(p, 0.34, { Size = V3(8.6 * k, 0.2, 8.6 * k), CFrame = volta * CF(0, -0.1, 0) }, Enum.EasingStyle.Quad, Enum.EasingDirection.In, 0.22)
		Fx.Sumir(p, 0.57)
		p = Peca.Nova("jorro", V3(1.4 * k, 0.4, 1.4 * k), volta, "#FFFFFF", { Transp = 0.06, Pai = pai })
		Anima(p, 0.28, { Size = V3(1.7 * k, 5.4 * k, 1.7 * k), CFrame = volta * CF(0, 2.6 * k, 0) })
		Anima(p, 0.32, { Size = V3(2.8 * k, 0.2, 2.8 * k), CFrame = volta * CF(0, -0.1, 0) }, Enum.EasingStyle.Quad, Enum.EasingDirection.In, 0.28)
		Fx.Sumir(p, 0.61)
		return
	end
	local n = 9
	for i = 0, n - 1 do
		local g = CF(pos) * ANG(0, i / n * math.pi * 2, 0)
		local alt = (2.4 + (i * 5 % 3) * 0.7) * k
		local p = Peca.Nova("bloco", V3(0.9 * k, 0.4, 0.35 * k), g * CF(0, 0, -0.9 * k), if i % 2 == 0 then c else "#FFFFFF", { Transp = 0.08, Pai = pai })
		Anima(p, 0.2, { Size = V3(0.8 * k, alt, 0.35 * k), CFrame = g * CF(0, alt * 0.42, -1.5 * k) * ANG(-0.42, 0, 0) })
		Anima(p, 0.3, { Size = V3(0.5 * k, 0.2, 0.3 * k), CFrame = g * CF(0, -0.2, -2.6 * k) * ANG(-1.2, 0, 0) }, Enum.EasingStyle.Quad, Enum.EasingDirection.In, 0.2)
		Fx.Sumir(p, 0.52)
	end
	for i, d in { { 1.5, 3.4 }, { 0.8, 5 } } do
		local p = Peca.Nova("bloco", V3(d[1], 0.5, d[1]) * k, CF(pos) * ANG(0, i * 0.8, 0), if i == 1 then c else "#FFFFFF", { Transp = 0.1, Pai = pai })
		Anima(p, 0.22, { Size = V3(d[1] * 0.8, d[2], d[1] * 0.8) * k, CFrame = CF(pos + V3(0, d[2] / 2 * k, 0)) * ANG(0, i * 0.8 + 1, 0) })
		Anima(p, 0.3, { Size = V3(d[1] * 1.3, 0.2, d[1] * 1.3) * k, CFrame = CF(pos) * ANG(0, i * 0.8 + 2, 0), Transparency = 1 }, Enum.EasingStyle.Quad, Enum.EasingDirection.In, 0.22)
		Fx.Sumir(p, 0.56)
	end
end

-- Estouro de partículas num ponto (texturas que já vêm no Roblox).
function Fx.Estouro(pos: Vector3, tex: string, n: number, o)
	local base = Peca.Nova("bloco", V3(0.2, 0.2, 0.2), CF(pos), "#FFFFFF", { Transp = 1, Pai = o.Pai or pasta })
	local e = Peca.Particulas(base, tex, o)
	e:Emit(n)
	Fx.Sumir(base, (o.Vida or 1) + 0.2)
	return base
end

-- Raio elétrico em ziguezague entre dois pontos.
function Fx.Raio(a: Vector3, b: Vector3, c, esp: number, t: number, o)
	o = o or {}
	local m = Instance.new("Folder")
	m.Name = "Raio"
	local n = o.N or 7
	local anterior = a
	local abre = (b - a).Magnitude * (o.Abre or 0.08)
	for i = 1, n do
		local alvo = a:Lerp(b, i / n)
		if i < n then
			alvo += V3(sorteio:NextNumber(-abre, abre), sorteio:NextNumber(-abre, abre) * 0.4, sorteio:NextNumber(-abre, abre))
		end
		if (alvo - anterior).Magnitude > 0.05 then
			local p = Peca.Barra(anterior, alvo, esp, c, { Mat = NEON, Pai = m })
			Anima(p, t, { Transparency = 1, Size = V3(esp * 0.2, esp * 0.2, p.Size.Z) }, Enum.EasingStyle.Quad, Enum.EasingDirection.In)
			-- galhos finos que saem para os lados
			if i > 1 and i < n and i % 2 == 0 then
				local de = anterior
				for g = 1, 2 do
					local para = de + (alvo - anterior) * (0.6 / g) + V3(sorteio:NextNumber(-1, 1), sorteio:NextNumber(-0.4, 0.1), sorteio:NextNumber(-0.6, 0.6)) * (abre * 1.8 / g)
					if (para - de).Magnitude > 0.05 then
						local q = Peca.Barra(de, para, esp * 0.5 / g, c, { Mat = NEON, Pai = m })
						Anima(q, t * 0.8, { Transparency = 1 }, Enum.EasingStyle.Quad, Enum.EasingDirection.In)
					end
					de = para
				end
			end
		end
		anterior = alvo
	end
	m.Parent = o.Pai or pasta
	Fx.Sumir(m, t)
	return m
end

-- Linhas de velocidade em volta da tela. o: N, Forca (0 a 1), Z, Dura. Devolve a função que apaga tudo.
function Fx.Linhas(pai: Instance, c, o): () -> ()
	o = o or {}
	local quadro = Kit.Novo("Frame", { Name = "Linhas", Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1, ZIndex = o.Z or 6, Parent = pai })
	local n, forca = o.N or 24, o.Forca or 0.6
	local w, h = Kit.Medida()
	local lista = {}
	for i = 1, n do
		lista[i] = Kit.Novo("Frame", { Name = "Linha", AnchorPoint = Vector2.new(0.5, 0.5), BackgroundColor3 = cor(c), BorderSizePixel = 0, ZIndex = o.Z or 6, Parent = quadro }, {
			Kit.Novo("UIGradient", { Transparency = NumberSequence.new({ NumberSequenceKeypoint.new(0, 1), NumberSequenceKeypoint.new(0.55, 1 - forca * 0.6), NumberSequenceKeypoint.new(1, 1 - forca) }) }),
		})
	end
	local viva = true
	local function sortear()
		for i, f in lista do
			local a = (i + sorteio:NextNumber(-0.4, 0.4)) / n * math.pi * 2
			local dx, dy = math.cos(a), math.sin(a)
			-- distância do centro até a borda nessa direção
			local borda = math.min(w / 2 / math.max(math.abs(dx), 0.001), h / 2 / math.max(math.abs(dy), 0.001)) * 1.06
			local comp = borda * sorteio:NextNumber(0.24, 0.52)
			local m = borda - comp / 2
			f.Position = UDim2.fromOffset(math.round(w / 2 + dx * m), math.round(h / 2 + dy * m))
			f.Size = UDim2.fromOffset(math.round(comp), math.round(sorteio:NextNumber(2, 9) * (0.6 + forca)))
			f.Rotation = math.deg(a)
		end
	end
	sortear()
	local function parar()
		viva = false
		quadro:Destroy()
	end
	task.spawn(function()
		local fim = os.clock() + (o.Dura or 8)
		while viva and quadro.Parent and os.clock() < fim do
			task.wait(0.045)
			if viva then
				sortear()
			end
		end
		if viva then
			parar()
		end
	end)
	return parar
end

-- Texto que sobe e some no mundo ("+$120", "PERFEITO!").
function Fx.Texto(pos: Vector3, texto: string, c: Color3, o)
	o = o or {}
	local base = Peca.Nova("bloco", V3(0.2, 0.2, 0.2), CF(pos), c, { Transp = 1, Pai = pasta })
	local g = Instance.new("BillboardGui")
	g.Size = UDim2.fromScale(o.Larg or 10, o.Alt or 2.4)
	g.AlwaysOnTop = true
	g.LightInfluence = 0
	g.Adornee = base
	local r = Kit.Texto({ Texto = texto, Cor = c, Max = 100, Esp = 3, Pai = g })
	g.Parent = base
	Anima(base, o.Tempo or 1.1, { CFrame = CF(pos + V3(0, o.Sobe or 4, 0)) })
	Anima(r, 0.4, { TextTransparency = 1 }, nil, nil, (o.Tempo or 1.1) - 0.4)
	Anima(r:FindFirstChildOfClass("UIStroke"), 0.4, { Transparency = 1 }, nil, nil, (o.Tempo or 1.1) - 0.4)
	Fx.Sumir(base, (o.Tempo or 1.1) + 0.05)
end

return Fx
