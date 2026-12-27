--!nonstrict
--[[
	Dá vida às bases: animais nos cercados, local de treino de cada nível, vagas bloqueadas,
	placas de preço, cofre e campo de força. O servidor só publica atributos; aqui vira cenário.
	Animais longe são simplificados (menos peças) para rodar bem no celular.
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
local Kit = require(script.Parent.Kit)

local V3, CF, ANG = Vector3.new, CFrame.new, CFrame.Angles
local Fazenda = {}
local eu = Players.LocalPlayer
local bases: { any } = {}
local fila: { any } = {}

local celular = UserInputService.TouchEnabled and not UserInputService.KeyboardEnabled
local PERTO, LONGE = if celular then 75 else 110, if celular then 190 else 280
local PECAS_PERTO: number? = if celular then 46 else nil
local PECAS_LONGE = if celular then 9 else 14
local RAIO_MAXIMO = 7.6 -- para os gigantes não atropelarem o vizinho

local pasta = Instance.new("Folder")
pasta.Name = "PescaFazenda"
pasta.Parent = workspace

-- PLACAS FLUTUANTES ----------------------------------------------------------------------
local function placa(adornee: BasePart, altura: number, larg: number, alt: number, distancia: number, linhas)
	local g = Kit.Novo("BillboardGui", { Name = "Placa", Size = UDim2.fromScale(larg, alt), StudsOffsetWorldSpace = V3(0, altura, 0), MaxDistance = distancia, LightInfluence = 0, Adornee = adornee })
	local textos = {}
	for _, l in linhas do
		textos[l.Nome] = Kit.Texto({ Nome = l.Nome, Texto = l.Texto or "", Cor = l.Cor, Max = 60, Esp = l.Esp or 2.5, Tam = UDim2.fromScale(1, l.H), Pos = UDim2.fromScale(0, l.Y), Pai = g })
	end
	g.Parent = adornee
	return textos, g
end

-- ANIMAIS -----------------------------------------------------------------------------------
local function desmontar(b)
	if b.Modelo then
		b.Modelo:Destroy()
		b.Modelo, b.Anim, b.Raiz = nil, nil, nil
	end
	b.Nivel = 0
end

local function montar(b, nivel: number)
	desmontar(b)
	b.Nivel = nivel
	if nivel == 0 or b.Morto then
		return
	end
	local a = Animais.PorId[b.Id]
	if not a then
		return
	end
	local escala = math.min(ConstrutorAnimal.Escala(b.Id, b.Fator), RAIO_MAXIMO * math.clamp(b.Fator, 1, 1.25) / ConstrutorAnimal.RaioBase(b.Id))
	local m = ConstrutorAnimal.Criar(b.Id, b.Mut, { Escala = escala, Maximo = if nivel == 2 then PECAS_PERTO else PECAS_LONGE, SemParticulas = nivel == 1 })
	b.Modelo, b.Raiz = m, m.PrimaryPart
	b.Pes = b.Lugar * CF(0, m:GetAttribute("Chao"), 0)
	b.Raiz.CFrame = b.Pes
	if nivel == 2 then
		b.Anim = Animador.Novo(m)
		local rar = Raridades.PorId[a.Raridade]
		local mut = b.Mut and Mutacoes.PorId[b.Mut]
		local t = placa(b.Raiz, m:GetAttribute("Topo") + 1.9, 8.4, 3, 52, {
			{ Nome = "Nome", H = 0.4, Y = 0, Texto = (if mut then mut.Icone .. " " else "") .. a.Nome },
			{ Nome = "Raridade", H = 0.28, Y = 0.39, Texto = rar.Nome, Cor = Raridades.CorTexto(rar.Id) },
			{ Nome = "Renda", H = 0.32, Y = 0.67, Cor = Kit.Cor.Dinheiro },
		})
		t.Renda.Text = Formatar.Dinheiro(Formulas.Renda(b.Id, b.Mut, b.Fator)) .. "/s"
	end
	m.Parent = pasta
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
		v.Transparency = if livre then 0 else 0.82
		local borda = v:FindFirstChild("Borda")
		if borda then
			borda.Transparency = if livre then 0 else 0.88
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
	base.Cenario = ConstrutorTreino.Cenario(nivel, base.Modelo.Treino.Ancora.CFrame, pasta)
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

-- Placas de preço só na própria base.
local function placasMinhas(base)
	if base.Placas then
		return
	end
	local m = base.Modelo
	local cofre, _ = placa(m.Cofre, 5, 11, 4.6, 130, { { Nome = "Titulo", H = 0.3, Y = 0, Texto = "COFRE" }, { Nome = "Valor", H = 0.44, Y = 0.28, Cor = Kit.Cor.Dinheiro, Esp = 3 }, { Nome = "Dica", H = 0.25, Y = 0.73, Texto = "pise para receber" } })
	local cercado, _ = placa(m.MelhoriaCercado, 4.4, 9, 3.6, 110, { { Nome = "Titulo", H = 0.42, Y = 0, Texto = "+2 VAGAS", Cor = Color3.fromRGB(160, 215, 255) }, { Nome = "Preco", H = 0.5, Y = 0.44, Cor = Kit.Cor.Dinheiro, Esp = 3 } })
	local treino, _ = placa(m.Treino.MelhoriaTreino, 4.4, 9, 3.6, 110, { { Nome = "Titulo", H = 0.42, Y = 0, Texto = "MELHORAR TREINO", Cor = Color3.fromRGB(180, 255, 190) }, { Nome = "Preco", H = 0.5, Y = 0.44, Cor = Kit.Cor.Dinheiro, Esp = 3 } })
	local tranca, _ = placa(m.Tranca.PrimaryPart, 3, 7, 2.4, 70, { { Nome = "Texto", H = 1, Y = 0, Texto = "TRANCAR BASE" } })
	-- pilha de moedas que cresce com o cofre
	local moedas = {}
	for i = 1, 24 do
		local a = i * 2.4
		local r = if i <= 9 then 2.4 elseif i <= 17 then 1.5 else 0.6
		local moeda = Peca.Nova("cil", V3(1.9, 0.34, 1.9), CF(m.Cofre.Position + V3(math.sin(a) * r, 0.45 + math.floor((i - 1) / 4) * 0.36, math.cos(a) * r)) * ANG(0.06 * (i % 3 - 1), 0, 0.05 * (i % 2)), if i % 3 == 0 then "#FFE27A" else "#FFC021", { Mat = Enum.Material.Metal, Transp = 1, Pai = pasta })
		table.insert(moedas, moeda)
	end
	base.Placas = { Cofre = cofre, Cercado = cercado, Treino = treino, Tranca = tranca, Moedas = moedas }
end

local function atualizarMinhas()
	local base = bases[Estado.Dados.Base]
	if not base then
		return
	end
	placasMinhas(base)
	local d, p = Estado.Dados, base.Placas
	p.Cofre.Valor.Text = Formatar.Dinheiro(math.floor(d.Cofre or 0))
	local teto = (d.Renda or 0) * 3600 * Config.CofreHoras
	p.Cofre.Dica.Text = if teto > 0 and d.Cofre >= teto then "CHEIO!" else "pise para receber"
	-- escala logarítmica: as primeiras moedas aparecem logo
	local cheio = if d.Cofre >= 1 and d.Renda > 0 then math.clamp(math.ceil(math.log(1 + d.Cofre / d.Renda / 6, 2) * 2.2), 1, #p.Moedas) else 0
	if cheio ~= p.Cheio then
		p.Cheio = cheio
		for i, m in p.Moedas do
			m.Transparency = if i <= cheio then 0 else 1
		end
	end
	local custo = Formulas.CustoCercado(d.Cercado)
	p.Cercado.Titulo.Text = if custo then "+2 VAGAS" else "CERCADO"
	p.Cercado.Preco.Text = if custo then Formatar.Dinheiro(custo) else "MÁXIMO"
	p.Cercado.Preco.TextColor3 = if custo and d.Dinheiro < custo then Color3.fromRGB(255, 150, 140) else Kit.Cor.Dinheiro
	local prox = Treinos.Lista[d.Treino + 1]
	p.Treino.Titulo.Text = if prox then "MELHORAR TREINO" else "TREINO"
	p.Treino.Preco.Text = if prox then Formatar.Dinheiro(prox.Preco) else "MÁXIMO"
	p.Treino.Preco.TextColor3 = if prox and d.Dinheiro < prox.Preco then Color3.fromRGB(255, 150, 140) else Kit.Cor.Dinheiro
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
			local quer = if b.Roubado then 0 elseif d < PERTO then 2 elseif d < LONGE then 1 else 0
			-- histerese: não fica trocando na divisa
			if quer < b.Nivel and not b.Roubado and d < (if b.Nivel == 2 then PERTO else LONGE) * 1.18 then
				quer = b.Nivel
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
				if b.Anim and (b.D or 999) < 80 then
					local t = agora + b.F
					-- passeia o olhar e dá uns pulinhos de vez em quando
					local pulo = math.max(0, math.sin(t * 0.7) - 0.86) * 12 * math.abs(math.sin(t * 8))
					table.insert(pecas, b.Raiz)
					table.insert(cfs, b.Pes * CF(0, pulo, 0) * ANG(0, math.sin(t * 0.45) * 0.35, 0))
					b.Anim:Passo(agora, if pulo > 0 then 2 else 1)
				end
			end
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
		local base = { Num = i, Modelo = modelo, Nucleo = modelo:WaitForChild("Nucleo"), Vagas = modelo:WaitForChild("Vagas"), Campo = modelo:WaitForChild("CampoDeForca"), Bichos = {}, Trancada = false }
		bases[i] = base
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
		end)
		modelo:GetAttributeChangedSignal("Treino"):Connect(function()
			vestirTreino(base)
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
		vestirTreino(base)
		prompts(base)
	end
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
