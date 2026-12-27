--!nonstrict
--[[
	A ESCADA DA SORTE: "1 em 2", "1 em 3", "1 em 5"... Uma silhueta preta sai do mar e, a cada raridade
	que passa, vira um bicho maior: a câmera recua, o céu escurece e a tela grita. Quanto mais raro,
	mais tempo ela continua subindo, até travar no animal sorteado.
]]
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local C = ReplicatedStorage:WaitForChild("Compartilhado")
local Animais = require(C.Animais)
local ConstrutorAnimal = require(C.ConstrutorAnimal)
local Formatar = require(C.Formatar)
local Formulas = require(C.Formulas)
local Raridades = require(C.Raridades)
local Fx = require(script.Parent.Fx)
local Kit = require(script.Parent.Kit)
local Sons = require(script.Parent.Sons)

local Escada = {}
local Novo = Kit.Novo
local V3, CF, ANG = Vector3.new, CFrame.new, CFrame.Angles
local NEON = Enum.Material.Neon

-- Menor "1 em X" de cada raridade: sai do bestiário, então acompanha qualquer mudança nas chances.
local MINIMA: { [string]: number } = {}
for _, a in Animais.Lista do
	MINIMA[a.Raridade] = math.min(MINIMA[a.Raridade] or math.huge, a.Chance)
end

local DEGRAUS = { 2, 3, 5, 9, 18, 40, 80, 160, 300, 550, 1200, 2700, 5500, 14000, 35000, 80000, 200000, 500000, 1.1e6, 3e6, 1e7, 2.5e7, 6e7 }
-- por raridade: tamanho da silhueta, grito e quanto o céu já escureceu (0 a 1)
local RAIO = { 3.8, 4.5, 5.4, 6.5, 7.8, 9.2, 10.8, 12.6, 14.5 }
local GRITO = { "", "BOA!", "GRANDE!", "ENORME!!", "GIGANTE!!", "TITÂNICO!!!", "DIVINO!!!", "IMPOSSÍVEL!!!", "O QUÊ?!?!" }

function Escada.Faixa(chance: number)
	local melhor = Raridades.Lista[1]
	for _, r in Raridades.Lista do
		if chance >= (MINIMA[r.Id] or math.huge) then
			melhor = r
		end
	end
	return melhor
end

-- Degraus até o animal: todos abaixo da chance dele e, no fim, a chance exata.
function Escada.Degraus(chance: number): { number }
	local lista = {}
	for _, d in DEGRAUS do
		if d < chance then
			table.insert(lista, d)
		end
	end
	table.insert(lista, chance)
	return lista
end

local function candidatos(areaId: string, raridade: string): { string }
	local opcoes = {}
	for _, a in Animais.Sorteio[areaId] or Animais.Lista do
		if a.Raridade == raridade then
			table.insert(opcoes, a.Id)
		end
	end
	if #opcoes == 0 then
		for _, a in Animais.Lista do
			if a.Raridade == raridade then
				table.insert(opcoes, a.Id)
			end
		end
	end
	return opcoes
end
-- uma sombra qualquer dessa raridade, de preferência uma que já esteja modelada
local function sombra(areaId: string, raridade: string): string
	local opcoes, prontas = candidatos(areaId, raridade), {}
	for _, id in opcoes do
		if ConstrutorAnimal.MelhorPronto(id, nil, 1) == 1 then
			table.insert(prontas, id)
		end
	end
	if #prontas > 0 then
		opcoes = prontas
	end
	return opcoes[math.random(#opcoes)]
end
-- Enquanto a isca voa: deixa pronta uma sombra de cada raridade.
function Escada.Aquecer(areaId: string)
	for _, r in Raridades.Lista do
		local opcoes = candidatos(areaId, r.Id)
		ConstrutorAnimal.Preparar(opcoes[math.random(#opcoes)], nil, 1, 3)
	end
end

-- céu de cada degrau: azul de praia → roxo → espaço
local function ceu(ordem: number, cor: Color3)
	local s = math.clamp((ordem - 1) / 6, 0, 1)
	local noite = Color3.fromRGB(16, 10, 40)
	return {
		Hora = 14 + s * 9.6, Brilho = 2.2 - s * 1.1, Densidade = 0.3 + s * 0.1, Nevoa = 1.4 + s, Nuvens = 0.4 - s * 0.3,
		Ambiente = Color3.fromRGB(140, 140, 153):Lerp(cor:Lerp(noite, 0.5), 0.2 + s * 0.4), Externo = Color3.fromRGB(150, 155, 172):Lerp(cor:Lerp(noite, 0.45), 0.2 + s * 0.45),
		Ar = Color3.fromRGB(180, 210, 240):Lerp(cor, 0.25 + s * 0.3):Lerp(noite, s * 0.35), ArFundo = cor:Lerp(noite, 0.2 + s * 0.45), Agua = cor:Lerp(noite, 0.35 + s * 0.35), Contraste = 0.05 + s * 0.1,
	}
end

--[[ palco: a cena; o: Area (id), Rapida (bool), Pular (função → true se o jogador tocou)
	Termina com a silhueta mergulhando (raridades comuns) ou num clarão que emenda na cinemática. ]]
function Escada.Subir(p, o)
	local animal = p.Animal
	local final = p.Raridade
	local degraus = Escada.Degraus(animal.Chance)
	local pesoReal = Formulas.Peso(animal.Id, p.Fator)
	local quadro = Novo("Frame", { Name = "Escada", Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1, ZIndex = 5, Parent = Kit.Efeitos })
	local sombraTela = Novo("Frame", { Name = "Vinheta", Size = UDim2.fromScale(1, 0.4), BackgroundColor3 = Color3.new(0, 0, 0), BackgroundTransparency = 0, BorderSizePixel = 0, Parent = quadro }, {
		Novo("UIGradient", { Rotation = 90, Transparency = NumberSequence.new(0.35, 1) }),
	})
	local numero = Kit.Texto({ Nome = "Numero", Texto = "", Max = 100, Ital = true, Esp = 7, Tam = UDim2.fromScale(0.9, 0.17), Pos = UDim2.fromScale(0.5, 0.13), Ancora = Vector2.new(0.5, 0.5), Z = 3, Pai = quadro })
	local pulsa = Novo("UIScale", { Parent = numero })
	local degrade = Novo("UIGradient", { Rotation = 90, Parent = numero })
	numero.TextColor3 = Color3.new(1, 1, 1)
	local peso = Kit.Texto({ Nome = "Peso", Texto = "", Max = 46, Ital = true, Esp = 5, Tam = UDim2.fromScale(0.5, 0.08), Pos = UDim2.fromScale(0.5, 0.245), Ancora = Vector2.new(0.5, 0.5), Z = 3, Pai = quadro })
	local grito = Kit.Texto({ Nome = "Grito", Texto = "", Max = 88, Ital = true, Esp = 7, Tam = UDim2.fromScale(0.42, 0.18), Pos = UDim2.fromScale(0.77, 0.52), Ancora = Vector2.new(0.5, 0.5), Z = 4, Pai = quadro })
	local pulsaGrito = Novo("UIScale", { Parent = grito })

	local atual, raios, halo, soltar = 0, nil, nil, nil
	local lado, meio = 1, V3(0, 6, 0)
	local function pular(): boolean
		return o.Pular ~= nil and o.Pular()
	end
	local function esperar(t: number)
		local fim = os.clock() + t
		while os.clock() < fim and not pular() do
			task.wait()
		end
	end

	-- a silhueta nova nasce no lugar da antiga, por cima de uma auréola de raios
	local function crescer(ordem: number, id: string, cor: Color3)
		local r = RAIO[ordem]
		local cor2 = Raridades.Lista[ordem].Cor2
		local primeira = atual == 0
		p.Vigor = 1.6 + ordem * 0.15
		p:Bicho(r, true, id, if id == animal.Id then nil else 1)
		meio = V3(0, 1.6 + r * 0.95, 0)
		local pes = meio - V3(0, p.Meio.Y, 0)
		if primeira then
			p:Por(pes - V3(0, r * 2 + 3, 0), 24)
			p:Voar(pes, 0.3, Enum.EasingStyle.Back, nil, 24)
			p:Respingo(V3(0, 0.1, 0), 1.5)
			p:Som("agua")
		else
			p:Por(pes, 24 * lado)
			p:Escalar(p.Raiz, 0.5, 1, 0.34)
		end
		p.Flutua = 0.25
		p:Contorno(cor:Lerp(Color3.new(1, 1, 1), 0.25), 0)
		if raios then
			raios.Parent:Destroy()
			halo:Destroy()
		end
		raios = p:Raios(p:CF(0, meio.Y, -r * 0.9 - 2), 16, r * 2.3, cor, cor2, 0.3)
		p:Escalar(raios, 0.3, 1, 0.4)
		p:Girar(raios, V3(0, 0, 0.5 * lado))
		halo = p:Peca("cilX", V3(0.3, r * 1.9, r * 1.9), p:CF(0, meio.Y, -r * 0.9 - 1.2) * ANG(0, math.rad(90), 0), cor2:Lerp(Color3.new(1, 1, 1), 0.35), { Mat = NEON, Transp = 0.12 })
		-- câmera: recua a cada raridade e troca de lado
		local d = 9.5 + r * 1.62
		p:Cam(V3(d * 0.2 * lado, meio.Y * 0.72 + 1, d), V3(d * 0.05 * lado, meio.Y * 0.98, 0), if primeira then 0.4 else 0.3, 62 + ordem, Enum.EasingStyle.Back)
		p:Anel(V3(0, 0.3, 0), r * 0.6, r * 2.5 + 3, 0.6, cor, { Larg = 0.8 + ordem * 0.12, N = 26 })
		if ordem >= 2 then
			p:Anel(meio, r * 0.7, r * 1.9, 0.4, cor2, { Giro = ANG(math.rad(90), 0, 0), Larg = 0.5, N = 30 })
			p:Pedacos(meio, 6 + ordem * (if p.Leve then 1 else 2), 5 + ordem * 1.3, 0.45 + ordem * 0.06, { cor, cor2, "#FFFFFF" }, { Forma = "bloco", Mat = NEON, Tempo = 0.8, Cai = meio.Y })
			p:Tremer(0.12 * ordem, 0.3)
			p:Clarao(cor, 0.25, math.max(0.82 - ordem * 0.06, 0.4))
			p:Ceu(ceu(ordem, cor), 0.35)
		end
		if ordem == 6 then
			p:Planetas({ { -52, 34, -78, 10, "#FF9A5A", "#FFD9A0", "#FFFFFF" }, { 46, 46, -84, 7, "#5AC8FF", "#E4FBFF" }, { 74, 20, -70, 6, "#B889FF", "#FFD1F5", "#FFFFFF" } })
		end
		if soltar then
			soltar()
			soltar = nil
		end
		if ordem >= 4 then
			soltar = p:Linhas(cor:Lerp(Color3.new(1, 1, 1), 0.5), { N = 14 + ordem * 2, Forca = 0.2 + ordem * 0.06, Z = 2, Dura = 12 })
		end
		grito.Text = GRITO[ordem]
		if GRITO[ordem] ~= "" then
			grito.TextColor3 = cor:Lerp(Color3.new(1, 1, 1), 0.15)
			grito.Position = UDim2.fromScale(0.5 + 0.29 * lado, 0.5 + (ordem % 3) * 0.05)
			grito.Rotation = -9 * lado
			pulsaGrito.Scale = 0.2
			Kit.Anima(pulsaGrito, 0.28, { Scale = 1 }, Enum.EasingStyle.Back)
		end
		lado = -lado
	end

	for i, chance in degraus do
		local ultimo = i == #degraus
		if not ultimo and pular() then
			continue
		end
		local r = if ultimo then final else Escada.Faixa(chance)
		local cor = Raridades.CorTexto(r.Id)
		local subiu = r.Ordem > atual
		if ultimo then
			-- suspense: o número treme até o animal sorteado ficar pronto
			local fim = os.clock() + 3
			while ConstrutorAnimal.MelhorPronto(animal.Id, p.Mutacao, p.Detalhe) ~= p.Detalhe and os.clock() < fim do
				numero.Rotation = math.random(-3, 3)
				task.wait()
			end
			numero.Rotation = 0
		end
		numero.Text = Formatar.Maiusculas(if ultimo and r.Id == "secreto" then "1 em ????" else Formatar.Chance(chance))
		degrade.Color = ColorSequence.new(cor:Lerp(Color3.new(1, 1, 1), if r.Ordem == 1 then 0.8 else 0.55), cor)
		peso.Text = if ultimo and r.Id == "secreto" then "??? kg" else Formatar.Peso(math.max(0.1, pesoReal * (i / #degraus) ^ 2.4))
		pulsa.Scale = if subiu then 1.45 else 1.2
		Kit.Anima(pulsa, 0.16, { Scale = 1 })
		Sons.Nota(i * 1.25 - 4, 0.8)
		if subiu then
			crescer(r.Ordem, if ultimo then animal.Id else sombra(o.Area, r.Id), cor)
			atual = r.Ordem
			if atual >= 3 then
				Sons.Tocar("espada", { Tom = 1 + atual * 0.08, Vol = 0.5 })
				Sons.Tocar("batida", { Tom = 1.3 - atual * 0.07, Vol = 0.4 + atual * 0.06 })
			end
		elseif p.Raiz then
			if ultimo then -- mesma raridade: a sombra vira o bicho certo
				crescer(r.Ordem, animal.Id, cor)
			else
				p:Escalar(p.Raiz, 1.1, 1, 0.16, Enum.EasingStyle.Quad)
			end
		end
		if not ultimo then
			local proxima = Escada.Faixa(degraus[i + 1])
			-- segura um instante antes de trocar de raridade
			esperar(if o.Rapida then 0.05 elseif proxima.Ordem > r.Ordem and r.Ordem >= 2 then 0.42 elseif subiu then 0.24 else 0.13)
		end
	end

	-- travou!
	Kit.Anima(pulsa, 0.14, { Scale = 1.25 })
	Kit.Tremer(numero)
	Sons.Tocar("batida", { Tom = 1.4 })
	esperar(if o.Rapida then 0.25 else 0.4 + math.min(final.Ordem, 6) * 0.07)
	if soltar then
		soltar()
	end
	if final.Ordem >= 3 and not o.Rapida and not pular() then
		local vidro = if final.Ordem >= 5 then p:Vidro(0.5, 0.45, "#FFFFFF") else nil
		p:Som("explosao", { Tom = 1.5, Vol = 0.5 })
		if vidro then
			p:Som("estouro", { Tom = 0.8, Vol = 1.3 })
		end
		p:Impacto(Raridades.CorTexto(final.Id), if final.Ordem >= 5 then 4 else 2)
		if vidro then
			vidro:Destroy()
		end
	elseif p.Raiz then
		-- mergulha de volta e deixa a surpresa para a cinemática
		Kit.Anima(pulsa, 0.2, { Scale = 0.2 }, Enum.EasingStyle.Back, Enum.EasingDirection.In)
		p:Contorno(nil)
		p:Voar(V3(0, -RAIO[final.Ordem] * 2 - 3, 0), 0.22, Enum.EasingStyle.Back, Enum.EasingDirection.In)
		p:Escalar(raios, 1, 0.05, 0.2, Enum.EasingStyle.Quad)
		Kit.Anima(sombraTela, 0.2, { BackgroundTransparency = 1 })
		task.wait(0.2)
		p:Respingo(V3(0, 0.1, 0), 1.2)
	end
	quadro:Destroy()
	if raios then
		raios.Parent:Destroy()
		halo:Destroy()
	end
	p:Guardar()
end

return Escada
