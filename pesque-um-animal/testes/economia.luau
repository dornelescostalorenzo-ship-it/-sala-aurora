--!nonstrict
-- Simula um jogador dedicado para conferir o ritmo do jogo: quando abre cada área, compra cada vara etc.
-- uso: lune run testes/economia.luau <place.rbxl> [horas] [sementes]
local fs = require("@lune/fs")
local process = require("@lune/process")
local Sim = require("./simulador")

local sim = Sim.novo({ MostrarErros = true })
sim:carregarPlace(fs.readFile(process.args[1]))
local m = sim.MundoServidor
local C = m.game:GetService("ReplicatedStorage"):FindFirstChild("Compartilhado")
local F, Areas, Varas, Treinos, Config, Animais, Formatar, Raridades =
	m:require(C.Formulas), m:require(C.Areas), m:require(C.Varas), m:require(C.Treinos), m:require(C.Config), m:require(C.Animais), m:require(C.Formatar), m:require(C.Raridades)

if process.env.COEF then
	-- experimenta outros números sem editar o jogo
	local coef = tonumber(process.env.COEF)
	F.FatorForca = function(f)
		return 1 + coef * math.log10(1 + math.max(0, f) / 25)
	end
	F.Alcance = function(id, f)
		return math.min(Varas.PorId[id].Alcance * F.FatorForca(f), Areas.DistanciaMaxima - 5)
	end
	F.ForcaPara = function(id, d)
		local fator = d / Varas.PorId[id].Alcance
		if fator <= 1 then
			return 0
		end
		return 25 * (10 ^ ((fator - 1) / coef) - 1)
	end
	local i = 0
	for x in string.gmatch(process.env.ALC, "[%d%.]+") do
		i += 1
		Varas.Lista[i].Alcance = tonumber(x)
	end
	local k = tonumber(process.env.GAN or "1")
	for _, tr in Treinos.Lista do
		tr.Ganho *= k
	end
end
local HORAS = tonumber(process.args[2]) or 30
local SEMENTES = tonumber(process.args[3]) or 6

local function jogar(semente, renascer)
	local r = m.Env.Random.new(semente)
	local rnd = function()
		return r:NextNumber()
	end
	local t, dinheiro, forca, renasc = 0, 0, 0, 0
	local vara, treino, cercado = 1, 1, 1
	local bichos = {}
	local vistos = {}
	local marcos = { area = {}, vara = { [1] = 0 }, treino = { [1] = 0 }, ren = {} }
	local renda = 0
	local pescas = 0
	local tempoTreino = 0
	local ultimoRen = 0
	local melhorRaridade = 0
	local function recalc()
		table.sort(bichos, function(a, b)
			return a > b
		end)
		local vagas = F.Vagas(cercado)
		while #bichos > vagas do
			dinheiro += table.remove(bichos) * 40 -- vende o excedente
		end
		renda = 0
		for _, b in bichos do
			renda += b
		end
	end
	local function passar(s)
		t += s
		dinheiro += renda * F.MultDinheiro(renasc) * s
	end
	while t < HORAS * 3600 do
		local v = Varas.Lista[vara]
		local alcance = F.Alcance(v.Id, forca)
		local d = F.Distancia(alcance, 0.96)
		local area = Areas.NaDistancia(d)
		if not marcos.area[area.Ordem] then
			marcos.area[area.Ordem] = t
		end
		-- compras
		local comprou = true
		while comprou do
			comprou = false
			local pv = Varas.Lista[vara + 1]
			local pt = Treinos.Lista[treino + 1]
			local pc = F.CustoCercado(cercado)
			if pv and dinheiro >= pv.Preco then
				dinheiro -= pv.Preco
				vara += 1
				marcos.vara[vara] = marcos.vara[vara] or t
				comprou = true
			elseif pt and dinheiro >= pt.Preco and (not pv or pt.Preco < pv.Preco * 0.6) then
				dinheiro -= pt.Preco
				treino += 1
				marcos.treino[treino] = marcos.treino[treino] or t
				comprou = true
			elseif pc and dinheiro >= pc and #bichos >= F.Vagas(cercado) - 1 and (not pv or pc < pv.Preco * 0.6) then
				dinheiro -= pc
				cercado += 1
				comprou = true
			end
		end
		if renascer and dinheiro >= F.CustoRenascer(renasc) and area.Ordem >= 5 and t - ultimoRen > 1200 then
			renasc += 1
			ultimoRen = t
			table.insert(marcos.ren, t)
			dinheiro, forca, vara = 0, 0, 1
			continue
		end
		local prox = Areas.Lista[area.Ordem + 1]
		local treinou = false
		if prox then
			local precisa = F.ForcaPara(v.Id, prox.Inicio / 0.97 + 1)
			if precisa then
				local ganho = Treinos.Lista[treino].Ganho * F.MultForca(renasc) * 1.9
				local seg = (precisa - forca) / ganho
				-- compara com o tempo de juntar dinheiro para a próxima vara
				local pv = Varas.Lista[vara + 1]
				local rendaTotal = renda * F.MultDinheiro(renasc) + (bichos[math.ceil(#bichos / 2)] or 1) * 40 / 8
				local segVara = pv and (pv.Preco - dinheiro) / math.max(rendaTotal, 1) or math.huge
				if seg > 0 and seg < math.min(900, math.max(60, segVara * 0.9)) then
					passar(seg + 6)
					tempoTreino += seg
					forca = precisa + 1
					treinou = true
				end
			end
		end
		if not treinou then
			local ciclo = 1.4 + (Config.EsperaMordida.Min + Config.EsperaMordida.Max) / 2 / v.Velocidade + 0.6 + 3.2
			passar(ciclo)
			pescas += 1
			local sorte = v.Sorte * F.MultSorte(renasc) * 1.1
			local id = F.Sortear(area.Id, sorte, rnd)
			local mut = F.SortearMutacao(nil, nil, rnd)
			table.insert(bichos, F.Renda(id, mut, F.SortearFator(rnd)))
			vistos[id] = true
			melhorRaridade = math.max(melhorRaridade, Raridades.PorId[Animais.PorId[id].Raridade].Ordem)
			recalc()
		end
	end
	local nv = 0
	for _ in vistos do
		nv += 1
	end
	return marcos, { renda = renda, dinheiro = dinheiro, forca = forca, vara = vara, treino = treino, cercado = cercado, renasc = renasc, pescas = pescas, vistos = nv, raridade = melhorRaridade, treinoH = tempoTreino / 3600 }
end

local function hm(s)
	if not s then
		return "   -  "
	end
	if s < 3600 then
		return string.format("%4.0fmin", s / 60)
	end
	return string.format("%5.1fh ", s / 3600)
end
for _, ren in { false, true } do
	print(ren and "\nCOM renascimento" or "SEM renascimento", HORAS .. "h")
	local soma = {}
	for s = 1, SEMENTES do
		local marcos, f = jogar(s * 7919, ren)
		local l = {}
		for i = 1, 9 do
			table.insert(l, hm(marcos.area[i]))
		end
		print(`semente {s} áreas: {table.concat(l, " ")}`)
		local lr = {}
		for i, x in marcos.ren do
			if i <= 12 then
				table.insert(lr, hm(x))
			end
		end
		print(`   vara {f.vara} treino {f.treino} cercado {f.cercado} renasc {f.renasc} [{table.concat(lr, " ")}] renda {Formatar.Numero(f.renda)}/s dinheiro {Formatar.Numero(f.dinheiro)} força {Formatar.Numero(f.forca)} pescas {f.pescas} bestiário {f.vistos}/84 raridade {f.raridade} treino {string.format("%.1f", f.treinoH)}h`)
	end
end
