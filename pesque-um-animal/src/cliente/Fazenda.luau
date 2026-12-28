--!nonstrict
--[[
	Dá vida às bases: animais nos cercados, local de treino de cada nível, cor da cerca, vagas,
	placas de preço, monte de dinheiro e campo de força. O servidor só publica atributos; aqui vira cenário.
	Animais longe usam moldes mais simples (menos triângulos) para rodar bem no celular.
]]
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")
local C = ReplicatedStorage:WaitForChild("Compartilhado")
local Animais = require(C.Animais)
local Config = require(C.Config)
local ConstrutorAnimal = require(C.ConstrutorAnimal)
local ConstrutorTreino = require(C.ConstrutorTreino)
local Formatar = require(C.Formatar)
local Formulas = require(C.Formulas)
local Mutacoes = require(C.Mutacoes)
local Peca = require(C.Peca)
local Raridades = require(C.Raridades)
local Treinos = require(C.Treinos)
local Animador = require(script.Parent.Animador)
local Estado = require(script.Parent.Estado)
local Cenario = require(script.Parent.Cenario)
local Icones = require(script.Parent.Icones)
local Kit = require(script.Parent.Kit)

local V3, CF, ANG = Vector3.new, CFrame.new, CFrame.Angles
local Fazenda = {}
local eu = Players.LocalPlayer
local bases: { any } = {}
local fila: { any } = {}

local celular = UserInputService.TouchEnabled and not UserInputService.KeyboardEnabled
-- níveis de detalhe dos animais: até que distância, qual molde (ver ConstrutorAnimal) e se mexe
local DETALHE = if celular
	then { { Ate = 170, Q = 0 }, { Ate = 60, Q = 1, Anima = true }, { Ate = 24, Q = 2, Anima = true } }
	else { { Ate = 280, Q = 0 }, { Ate = 110, Q = 1, Anima = true }, { Ate = 48, Q = 2, Anima = true } }
local RAIO_MAXIMO = 5.4 -- para os gigantes não atropelarem o vizinho

local pasta = Instance.new("Folder")
pasta.Name = "PescaFazenda"
pasta.Parent = workspace

-- PLACAS FLUTUANTES ----------------------------------------------------------------------
local function placa(adornee: BasePart, altura: number, larg: number, alt: number, distancia: number, linhas)
	local g = Kit.Novo("BillboardGui", { Name = "Placa", Size = UDim2.fromScale(larg, alt), StudsOffsetWorldSpace = V3(0, altura, 0), MaxDistance = distancia, DistanceLowerLimit = distancia * 0.4, LightInfluence = 0, Adornee = adornee })
	local textos = {}
	for _, l in linhas do
		textos[l.Nome] = Kit.Texto({ Nome = l.Nome, Texto = l.Texto or "", Cor = l.Cor, Max = 60, Esp = l.Esp or 2.5, Tam = UDim2.fromScale(1, l.H), Pos = UDim2.fromScale(0, l.Y), Pai = g })
	end
	g.Parent = adornee
	return textos, g
end

-- ANIMAIS -----------------------------------------------------------------------------------
local function desmontar(b)
	if b.Novo then
		b.Novo:Destroy()
		b.Novo = nil
	end
	if b.Modelo then
		b.Modelo:Destroy()
		b.Modelo, b.Anim, b.Raiz = nil, nil, nil
	end
	b.Nivel = 0
end

local function montar(b, nivel: number)
	if nivel == 0 or b.Morto then
		desmontar(b)
		return
	end
	b.Nivel = nivel
	local a = Animais.PorId[b.Id]
	if not a then
		return
	end
	local d = DETALHE[nivel]
	local escala = math.min(ConstrutorAnimal.Escala(b.Id, b.Fator), RAIO_MAXIMO * math.clamp(b.Fator, 1, 1.25) / ConstrutorAnimal.RaioBase(b.Id))
	local m = ConstrutorAnimal.Criar(b.Id, b.Mut, { Escala = escala, Detalhe = d.Q, Parado = not d.Anima, SemParticulas = nivel < 3, Prioridade = if nivel == 3 then 2 else 3 })
	b.Pes = b.Lugar * CF(0, m:GetAttribute("Chao"), 0)
	m.PrimaryPart.CFrame = b.Pes
	if d.Anima then
		local rar = Raridades.PorId[a.Raridade]
		local mut = b.Mut and Mutacoes.PorId[b.Mut]
		local t = placa(m.PrimaryPart, m:GetAttribute("Topo") + 1.9, 7.6, 2.8, 46, {
			{ Nome = "Nome", H = 0.4, Y = 0, Texto = a.Nome },
			{ Nome = "Raridade", H = 0.28, Y = 0.39, Texto = if mut then `{rar.Nome} · {mut.Nome}` else rar.Nome, Cor = if mut then mut.Cor:Lerp(Color3.new(1, 1, 1), 0.3) else Raridades.CorTexto(rar.Id) },
			{ Nome = "Renda", H = 0.32, Y = 0.67, Cor = Kit.Cor.Dinheiro },
		})
		t.Renda.Text = Formatar.Dinheiro(Formulas.Renda(b.Id, b.Mut, b.Fator)) .. "/s"
	end
	-- o modelo antigo só sai quando o novo está pronto: a troca de detalhe não pisca
	if b.Novo then
		b.Novo:Destroy()
	end
	b.Novo = m
	local function trocar()
		if b.Novo ~= m then
			return
		end
		b.Novo = nil
		if b.Modelo then
			b.Modelo:Destroy()
		end
		b.Modelo, b.Raiz = m, m.PrimaryPart
		b.Anim = if d.Anima then Animador.Novo(m) else nil
		m.Parent = pasta
	end
	if m:GetAttribute("Pronto") then
		trocar()
	else
		m:GetAttributeChangedSignal("Pronto"):Once(trocar)
	end
end

local function novoAnimal(base, item: Instance)
	local vaga = tonumber(item.Name)
	local pad = vaga and base.Vagas:WaitForChild("Vaga" .. vaga, 10)
	if not pad or not item.Parent then
		return
	end
	local mut = item:GetAttribute("Mutacao")
	local b = {
		Item = item, Id = item:GetAttribute("Animal"), Mut = if mut ~= "" then mut else nil, Fator = item:GetAttribute("Fator") or 1,
		Lugar = CF(pad.Position + V3(0, 0.2, 0)) * base.Nucleo.CFrame.Rotation * ANG(0, math.pi, 0), Nivel = 0, Quer = 0, F = math.random() * 20,
		Roubado = item:GetAttribute("Roubado") == true,
	}
	base.Bichos[item] = b
	item:GetAttributeChangedSignal("Roubado"):Connect(function()
		b.Roubado = item:GetAttribute("Roubado") == true
		if b.Roubado then
			desmontar(b)
		end
	end)
end

local function removerAnimal(base, item: Instance)
	local b = base.Bichos[item]
	if b then
		b.Morto = true
		desmontar(b)
		base.Bichos[item] = nil
	end
end

-- BASES ----------------------------------------------------------------------------------------
local function minha(base): boolean
	return base.Num == Estado.Dados.Base
end

local function vestirVagas(base)
	local n = base.Modelo:GetAttribute("Vagas") or 0
	for _, v in base.Vagas:GetChildren() do
		local livre = (v:GetAttribute("Indice") or 99) <= n
		local malha = v:FindFirstChild("Malha") ~= nil -- a caminha de palha esconde o ladrilho
		v.Transparency = if not livre then 0.82 elseif malha then 1 else 0
		for _, p in v:GetChildren() do
			if p:IsA("MeshPart") then
				p.Transparency = if livre then 0 else 1
			elseif p.Name == "Borda" then
				p.Transparency = if not livre then 0.88 elseif malha then 1 else 0
			end
		end
	end
end

-- a cerca muda de cor a cada dois níveis: madeira, branca, azul, roxa, ouro e diamante { ripa, poste, material das malhas }
local CERCAS = {
	{ "#C27A3E", "#6E4630", "WoodPlanks" }, { "#FFF7EA", "#E8503F", "WoodPlanks" }, { "#3FC8F5", "#1F62C9", "WoodPlanks" },
	{ "#B66CFF", "#5A2BB0", "Marble" }, { "#FFD23F", "#C77E12", "Foil" }, { "#9DF3FF", "#FFFFFF", "Ice" },
}
local function pintarCerca(base, p: BasePart)
	local c = CERCAS[base.Grau or 1]
	if p.Name == "Mourao" then
		p.Color = Color3.fromHex(c[2])
		p.Material = if p:IsA("MeshPart") then (if c[3] == "WoodPlanks" then Enum.Material.Wood else (Enum.Material :: any)[c[3]]) else Enum.Material.SmoothPlastic
	elseif p.Name == "Cerca" or p.Name == "CercaX" then
		p.Color = if p.Name == "CercaX" then Color3.fromHex(c[1]):Lerp(Color3.fromHex(c[2]), 0.12) else Color3.fromHex(c[1])
		p.Material = if p:IsA("MeshPart") then (Enum.Material :: any)[c[3]] else Enum.Material.SmoothPlastic
	end
end
local function vestirCerca(base)
	local n = base.Modelo:GetAttribute("Vagas") or 0
	local nivel = math.max(1, (n - Config.VagasIniciais) // Config.VagasPorNivel + 1)
	local grau = math.clamp(math.ceil(nivel / 2), 1, #CERCAS)
	if base.Grau == grau then
		return
	end
	base.Grau = grau
	for _, p in base.Ripas do -- os blocos, mesmo os que as malhas tiraram de cena
		pintarCerca(base, p)
	end
	for _, p in base.Modelo.Cercas:GetDescendants() do
		if p:IsA("MeshPart") then
			pintarCerca(base, p)
		end
	end
end

local function vestirTreino(base)
	local nivel = base.Modelo:GetAttribute("Treino") or 1
	if base.NivelTreino == nivel then
		return
	end
	base.NivelTreino = nivel
	if base.Cenario then
		base.Cenario:Destroy()
	end
	base.Cenario = ConstrutorTreino.Cenario(nivel, base.Modelo.Treino.Ancora.CFrame, pasta, if minha(base) then 2 else 1)
end

local function prompts(base)
	-- ninguém rouba de si mesmo; de mãos cheias também não
	local pode = not minha(base) and eu:GetAttribute("Carregando") == nil and not base.Trancada
	for _, v in base.Vagas:GetChildren() do
		local p = v:FindFirstChild("Roubar")
		if p then
			p.Enabled = pode
		end
	end
end

local function trancar(base)
	local ate = base.Modelo:GetAttribute("TrancaAte") or 0
	local trancada = ate > workspace:GetServerTimeNow()
	if base.Trancada ~= trancada then
		base.Trancada = trancada
		base.Campo.Transparency = if trancada then 0.35 else 1
		base.Campo.CanCollide = trancada and not minha(base)
		prompts(base)
	end
end

-- MONTE DE DINHEIRO: maços empilhados em pirâmide em cima do cofre -----------------------------
local MACOS = {}
for y, camada in { { { -3, -1, 1, 3 }, { -1, 0, 1 } }, { { -2, 0, 2 }, { -1, 0, 1 } }, { { -1, 1 }, { -0.5, 0.5 } }, { { -1, 1 }, { 0 } }, { { 0 }, { 0 } } } do
	for _, x in camada[1] do
		for _, z in camada[2] do
			table.insert(MACOS, { V3(x * 1.16, (y - 1) * 1.02 + 0.98, z * 1.56), y * 10 + math.abs(x) + math.abs(z) })
		end
	end
end
table.sort(MACOS, function(a, b)
	return a[2] < b[2]
end)

local function vestirMonte(base)
	local n = base.Modelo:GetAttribute("Monte") or 0
	n = math.ceil(n / 30 * #MACOS)
	if n == 0 and not base.Monte then
		return
	end
	local malha = Peca.Buscar ~= nil and Peca.Buscar("nota") ~= nil
	if base.Monte and malha and not base.MonteMalha then
		base.Monte:Destroy() -- nasceu em blocos, antes de a malha ficar pronta
		base.Monte = nil
	end
	if not base.Monte then
		base.MonteMalha = malha
		local m = Instance.new("Model")
		m.Name = "Monte"
		local cf = CF(base.Modelo.Cofre.Position) * base.Nucleo.CFrame.Rotation
		base.Monte, base.Macos = m, {}
		for i, d in MACOS do
			local c = cf * CF(d[1]) * ANG(0, (i * 7 % 5 - 2) * 0.05, 0)
			base.Macos[i] = if malha then { Peca.Nova("nota", V3(2.2, 1.06, 1.5), c, "#FFFFFF", { Transp = 1, Pai = m }) } else {
				Peca.Nova("bloco", V3(2.16, 0.98, 1.46), c, if i % 2 == 0 then "#46C93C" else "#5BDB4C", { Transp = 1, Pai = m }),
				Peca.Nova("bloco", V3(0.66, 1.02, 1.5), c, "#E4FFD8", { Transp = 1, Pai = m }),
			}
		end
		if not celular then
			local h = Instance.new("Highlight")
			h.FillTransparency = 1
			h.OutlineColor = Color3.new(1, 1, 1)
			h.DepthMode = Enum.HighlightDepthMode.Occluded
			h.Parent = m
			base.Contorno = h
		end
		m.Parent = pasta
	end
	if base.Contorno then
		base.Contorno.Enabled = n > 0
	end
	for i, m in base.Macos do
		local t = if i <= n then 0 else 1
		for _, p in m do
			p.Transparency = t
		end
	end
end

-- QUEM MORA AQUI: retrato e nome em cima do portão; na própria base, uma casinha -----------------------
local function vestirDono(base)
	if base.Letreiro then
		base.Letreiro:Destroy()
		base.Letreiro = nil
	end
	if base.Casinha then
		base.Casinha:Destroy()
		base.Casinha = nil
	end
	local id = base.Modelo:GetAttribute("DonoId") or 0
	if id == 0 then
		return
	end
	local meu = id == eu.UserId
	local g = Kit.Novo("BillboardGui", { Name = "Dono", Size = UDim2.fromScale(if meu then 13 else 11, if meu then 3 else 8), StudsOffsetWorldSpace = V3(0, if meu then 7 else 9.5, 0), MaxDistance = if meu then 900 else 240, DistanceLowerLimit = 45, LightInfluence = 0, AlwaysOnTop = meu, Adornee = base.Modelo.Placa })
	if meu then
		-- uma casinha gira em cima do portão
		Kit.Texto({ Texto = "SUA BASE", Max = 60, Esp = 3, Cor = Kit.Cor.Dinheiro, Pai = g })
		base.Casinha = Icones.Criar("casa", true)
		base.Casinha.Parent = pasta
	else
		Kit.Novo("ImageLabel", { Name = "Retrato", AnchorPoint = Vector2.new(0.5, 0), Position = UDim2.fromScale(0.5, 0), Size = UDim2.fromScale(0.45, 0.62), BackgroundColor3 = base.Modelo:GetAttribute("Cor") or Kit.Cor.Azul, BorderSizePixel = 0, Image = `rbxthumb://type=AvatarHeadShot&id={id}&w=150&h=150`, Parent = g }, { Kit.Redondo(), Kit.Novo("UIAspectRatioConstraint", {}), Kit.Novo("UIStroke", { Thickness = 3, Color = Color3.new(1, 1, 1) }) })
		Kit.Texto({ Texto = base.Modelo:GetAttribute("Dono") or "", Max = 60, Esp = 3, Tam = UDim2.fromScale(1, 0.3), Pos = UDim2.fromScale(0, 0.68), Pai = g })
	end
	g.Parent = base.Modelo.Placa
	base.Letreiro = g
end

-- PLACAS AZUIS DE MELHORIA: nível atual, próximo nível e preço (o preço só na própria base) -----------------
local function escreverQuadro(quadro, titulo: string, nivel: string, preco: string?, pode: boolean)
	local gui = quadro.PrimaryPart.Texto
	gui.Titulo.Text = titulo
	gui.Nivel.Text = nivel
	gui.PrecoFundo.Visible = preco ~= nil
	if preco then
		gui.PrecoFundo.Preco.Text = preco
		gui.PrecoFundo.BackgroundColor3 = if pode then Kit.Cor.Verde else Color3.fromRGB(214, 58, 92)
	end
end

local function vestirQuadros(base)
	if minha(base) then
		return -- a própria base mostra preços: ver atualizarMinhas
	end
	local m = base.Modelo
	escreverQuadro(m.Treino.QuadroTreino, "Treino", `Nível {m:GetAttribute("Treino") or 1}`, nil, false)
	escreverQuadro(m.QuadroCercado, "Cercado", if (m:GetAttribute("Vagas") or 0) > 0 then `{m:GetAttribute("Vagas")} vagas` else "vazio", nil, false)
end

-- Placas flutuantes só na própria base.
local function placasMinhas(base)
	if base.Placas then
		return
	end
	local m = base.Modelo
	local cofre, _ = placa(m.Cofre, 5.6, 9, 3.4, 62, { { Nome = "Valor", H = 0.62, Y = 0, Cor = Kit.Cor.Dinheiro, Esp = 3.5 }, { Nome = "Dica", H = 0.34, Y = 0.64, Texto = "pise para receber" } })
	local cercado, _ = placa(m.MelhoriaCercado, 3, 6, 1.5, 46, { { Nome = "Titulo", H = 1, Y = 0, Texto = "+2 VAGAS", Cor = Color3.fromRGB(110, 215, 255) } })
	local treino, _ = placa(m.Treino.MelhoriaTreino, 3, 6.5, 1.5, 46, { { Nome = "Titulo", H = 1, Y = 0, Texto = "MELHORAR", Cor = Color3.fromRGB(125, 255, 95) } })
	local tranca, _ = placa(m.Tranca.PrimaryPart, 3, 5.5, 1.8, 40, { { Nome = "Texto", H = 1, Y = 0, Texto = "TRANCAR BASE" } })
	base.Placas = { Cofre = cofre, Cercado = cercado, Treino = treino, Tranca = tranca }
end

local function atualizarMinhas()
	local base = bases[Estado.Dados.Base]
	if not base then
		return
	end
	placasMinhas(base)
	local d, p, m = Estado.Dados, base.Placas, base.Modelo
	p.Cofre.Valor.Text = Formatar.Dinheiro(math.floor(d.Cofre or 0))
	local teto = (d.Renda or 0) * 3600 * Config.CofreHoras
	p.Cofre.Dica.Text = if teto > 0 and d.Cofre >= teto then "CHEIO!" else "pise para receber"
	local custo = Formulas.CustoCercado(d.Cercado)
	p.Cercado.Titulo.Text = if custo then "+2 VAGAS" else "NO MÁXIMO"
	escreverQuadro(m.QuadroCercado, "Mais vagas", if custo then `Nível {d.Cercado} > Nível {d.Cercado + 1}` else `Nível {d.Cercado}`, if custo then Formatar.Dinheiro(custo) else "MÁXIMO", custo == nil or d.Dinheiro >= custo)
	local prox = Treinos.Lista[d.Treino + 1]
	p.Treino.Titulo.Text = if prox then "MELHORAR" else "NO MÁXIMO"
	escreverQuadro(m.Treino.QuadroTreino, "Melhoria", if prox then `Nível {d.Treino} > Nível {d.Treino + 1}` else `Nível {d.Treino}`, if prox then Formatar.Dinheiro(prox.Preco) else "MÁXIMO", prox == nil or d.Dinheiro >= prox.Preco)
end

-- quanto falta para poder trancar de novo (só o cliente do dono precisa saber)
function Fazenda.Tranca(): (string, number)
	local base = bases[Estado.Dados.Base]
	if not base then
		return "livre", 0
	end
	local agora, ate = workspace:GetServerTimeNow(), base.Modelo:GetAttribute("TrancaAte") or 0
	if ate > agora then
		return "trancada", ate - agora
	elseif ate > 0 and ate + Config.TrancaRecarga > agora then
		return "recarga", ate + Config.TrancaRecarga - agora
	end
	return "livre", 0
end

function Fazenda.Minha()
	return bases[Estado.Dados.Base]
end

-- VENDEDORES das barracas: animais de verdade atrás do balcão ---------------------------------------
local atendentes = {}
local function vendedores()
	for _, loja in workspace:WaitForChild("Mapa"):WaitForChild("Lojas"):GetChildren() do
		local lugar = loja:FindFirstChild("Vendedor")
		local id = lugar and lugar:GetAttribute("Animal")
		if lugar and Animais.PorId[id] then
			local m = ConstrutorAnimal.Criar(id, nil, { Escala = 4.6 / ConstrutorAnimal.RaioBase(id), Detalhe = 2, SemParticulas = true })
			m.PrimaryPart.CFrame = CF(lugar.Position + V3(0, m:GetAttribute("Chao"), 0))
			m.Parent = pasta
			table.insert(atendentes, { Anim = Animador.Novo(m), Raiz = m.PrimaryPart, Pes = m.PrimaryPart.CFrame, F = math.random() * 9 })
		end
	end
end

-- CICLOS -------------------------------------------------------------------------------------------
local function referencia(): Vector3
	local char = eu.Character
	local raiz = char and char:FindFirstChild("HumanoidRootPart")
	return if raiz then raiz.Position else workspace.CurrentCamera.CFrame.Position
end

local function escolherDetalhe()
	local p = referencia()
	for _, base in bases do
		for _, b in base.Bichos do
			local d = (b.Lugar.Position - p).Magnitude
			local quer = 0
			if not b.Roubado then
				for n, q in DETALHE do
					-- folga de 18% para não ficar trocando na divisa
					if d < q.Ate * (if b.Nivel >= n then 1.18 else 1) then
						quer = n
					end
				end
			end
			if quer ~= b.Quer then
				b.Quer = quer
				table.insert(fila, b)
			end
			b.D = d
		end
	end
	if #fila > 1 then
		table.sort(fila, function(x, y)
			return (x.D or 0) < (y.D or 0)
		end)
	end
end

local contaDetalhe, contaAnim, contaTexto = 9, 0, 0
local function passo(dt: number)
	contaDetalhe += dt
	contaAnim += dt
	contaTexto += dt
	if contaDetalhe > 0.3 then
		contaDetalhe = 0
		escolherDetalhe()
	end
	-- monta poucos por quadro para não travar
	local limite = os.clock() + 0.003
	while #fila > 0 and os.clock() < limite do
		local b = table.remove(fila, 1)
		if not b.Morto and b.Quer ~= b.Nivel then
			montar(b, b.Quer)
		end
	end
	if contaAnim > 1 / 30 then
		contaAnim = 0
		local agora = os.clock()
		local pecas, cfs = {}, {}
		for _, base in bases do
			for _, b in base.Bichos do
				if b.Anim and (b.D or 999) < 70 then
					local t = agora + b.F
					-- passeia o olhar e dá uns pulinhos de vez em quando
					local pulo = math.max(0, math.sin(t * 0.7) - 0.86) * 12 * math.abs(math.sin(t * 8))
					table.insert(pecas, b.Raiz)
					table.insert(cfs, b.Pes * CF(0, pulo, 0) * ANG(0, math.sin(t * 0.45) * 0.35, 0))
					b.Anim:Passo(agora, if pulo > 0 then 2 else 1)
				end
			end
		end
		local aqui = workspace.CurrentCamera.CFrame.Position
		for _, v in atendentes do
			if (v.Pes.Position - aqui).Magnitude < 110 then
				table.insert(pecas, v.Raiz)
				table.insert(cfs, v.Pes * CF(0, math.abs(math.sin(agora * 2.2 + v.F)) * 0.28, 0) * ANG(0, math.sin(agora * 0.6 + v.F) * 0.4, 0))
				v.Anim:Passo(agora, 1)
			end
		end
		local minhaBase = bases[Estado.Dados.Base]
		if minhaBase and minhaBase.Casinha then
			table.insert(pecas, minhaBase.Casinha.PrimaryPart)
			table.insert(cfs, CF(minhaBase.Modelo.Placa.Position + V3(0, 11.6 + math.sin(agora * 2) * 0.4, 0)) * ANG(0, agora * 1.3, 0))
		end
		if #pecas > 0 then
			workspace:BulkMoveTo(pecas, cfs, Enum.BulkMoveMode.FireCFrameChanged)
		end
	end
	if contaTexto > 0.5 then
		contaTexto = 0
		for _, base in bases do
			trancar(base)
		end
		local base = bases[Estado.Dados.Base]
		if base and base.Placas then
			local fase, falta = Fazenda.Tranca()
			base.Placas.Tranca.Texto.Text = if fase == "trancada" then `TRANCADA {Formatar.Tempo(falta)}` elseif fase == "recarga" then `recarrega {Formatar.Tempo(falta)}` else "TRANCAR BASE"
		end
	end
end

function Fazenda.Iniciar()
	local raiz = workspace:WaitForChild("Mapa"):WaitForChild("Bases")
	for i = 1, 8 do
		local modelo = raiz:WaitForChild("Base" .. i, 20)
		if not modelo then
			continue
		end
		local base = { Num = i, Modelo = modelo, Nucleo = modelo:WaitForChild("Nucleo"), Vagas = modelo:WaitForChild("Vagas"), Campo = modelo:WaitForChild("CampoDeForca"), Bichos = {}, Ripas = {}, Trancada = false }
		bases[i] = base
		for _, p in modelo:WaitForChild("Cercas"):GetDescendants() do
			if p:IsA("BasePart") then
				table.insert(base.Ripas, p)
			end
		end
		local bichos = modelo:WaitForChild("Animais")
		bichos.ChildAdded:Connect(function(item)
			novoAnimal(base, item)
		end)
		bichos.ChildRemoved:Connect(function(item)
			removerAnimal(base, item)
		end)
		for _, item in bichos:GetChildren() do
			task.spawn(novoAnimal, base, item)
		end
		modelo:GetAttributeChangedSignal("Vagas"):Connect(function()
			vestirVagas(base)
			vestirCerca(base)
			vestirQuadros(base)
		end)
		modelo:GetAttributeChangedSignal("Treino"):Connect(function()
			vestirTreino(base)
			vestirQuadros(base)
		end)
		modelo:GetAttributeChangedSignal("Monte"):Connect(function()
			vestirMonte(base)
		end)
		modelo:GetAttributeChangedSignal("DonoId"):Connect(function()
			vestirDono(base)
			vestirQuadros(base)
		end)
		modelo:GetAttributeChangedSignal("TrancaAte"):Connect(function()
			trancar(base)
		end)
		base.Vagas.DescendantAdded:Connect(function(d)
			if d:IsA("ProximityPrompt") then
				prompts(base)
			end
		end)
		vestirVagas(base)
		vestirCerca(base)
		vestirTreino(base)
		vestirMonte(base)
		vestirDono(base)
		vestirQuadros(base)
		prompts(base)
	end
	-- malhas que chegam ou voltam: cerca na cor do nível, vaga no estado certo
	local function daCerca(p: BasePart, grupo: Instance)
		local modelo = grupo:FindFirstAncestorWhichIsA("Model")
		local base = modelo and bases[modelo:GetAttribute("Numero") or 0]
		if base then
			pintarCerca(base, p)
		end
	end
	Cenario.Tintas.Cerca, Cenario.Tintas.Mourao = daCerca, daCerca
	local sujas = {}
	Cenario.Ouvir(function(grupo)
		if grupo:GetAttribute("Indice") and grupo.Parent and grupo.Parent.Name == "Vagas" then
			local base = bases[(grupo.Parent.Parent :: Instance):GetAttribute("Numero") or 0]
			if base and not sujas[base] then
				sujas[base] = true
				task.defer(function()
					sujas[base] = nil
					vestirVagas(base)
				end)
			end
		end
	end)
	task.spawn(vendedores)
	eu:GetAttributeChangedSignal("Carregando"):Connect(function()
		for _, base in bases do
			prompts(base)
		end
	end)
	-- botão "Recuperar!" aparece só para o dono do animal
	workspace.DescendantAdded:Connect(function(d)
		if d:IsA("ProximityPrompt") and d.Name == "Recuperar" then
			d.Enabled = d:GetAttribute("SoPara") == eu.UserId
		end
	end)
	Estado.Quando({ "Cofre", "Renda", "Cercado", "Treino", "Dinheiro", "Base" }, atualizarMinhas)
	RunService.Heartbeat:Connect(passo)
end

return Fazenda
