--!nonstrict
--[[
	ADEREÇOS: as malhas das cinemáticas e dos efeitos. Cada uma é esculpida uma vez na Fábrica e clonada depois.
	  Adereco.Aquecer(raridade)       pede as malhas daquela cinemática (o Revelar chama assim que sabe o resultado)
	  Adereco.Vestir(raiz, nome, o)   solda a malha na raiz de um grupo; devolve as peças, ou nil se ainda não ficou pronta
	  Adereco.Solto(nome, cf, o, pai) o mesmo, com as peças ancoradas
	Quem recebe nil monta a versão em blocos, então a cena nunca para por causa de uma malha.
]]
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local UserInputService = game:GetService("UserInputService")
local C = ReplicatedStorage:WaitForChild("Compartilhado")
local Catalogo = require(C.Cenario)
local Fabrica = require(C.Fabrica)
local Peca = require(C.Peca)
local Raridades = require(C.Raridades)

local Adereco = {}
local celular = UserInputService.TouchEnabled and not UserInputService.KeyboardEnabled
local Q = if celular then 1 else 2

-- formas soltas (Peca.Nova): uma malha branca, tingida em cada uso
local FORMAS = {
	anelfino = { "fx_anel", 1 }, anel = { "fx_anel", 2 }, anelgrosso = { "fx_anel", 3 }, coroa = { "fx_coroa" }, jorro = { "fx_jorro" }, gota = { "fx_gota" },
	caco = { "fx_caco", 1 }, caco2 = { "fx_caco", 2 }, caco3 = { "fx_caco", 3 }, tufo = { "fx_tufo" }, moeda = { "fx_moeda" }, chama = { "fx_chama" },
	pena = { "fx_pena" }, estrela = { "fx_estrela" }, degrau = { "fx_degrau" }, peixe = { "fx_peixe" }, nota = { "fx_nota" },
}
-- objetos: { tipo, variante, cores ("raridade" = as duas cores dela), medidas }
local TROCAVEL = { "#FF0000", "#0000FF" } -- os raios nascem em vermelho e azul e são tingidos na hora
local NOMES = {
	jangada = { "cena_jangada" }, vitoria = { "cena_vitoria" }, botao = { "cena_vitoria", 2 },
	circulo = { "cena_circulo", 1, "raro" }, jato = { "cena_jato", 1, "raro" }, fitas = { "cena_fitas", 1, { "#9FE4FF", "#FFFFFF", "#3F8CFF" }, { "3", "0.8", "12.2", "7.2", "0.2" } },
	olho = { "cena_olho", 1, "epico" }, cristal = { "cena_cristal", 1, "epico" }, lasca = { "cena_cristal", 2, "epico" },
	bau = { "cena_bau" }, tampa = { "cena_tampa" },
	meteoro = { "cena_meteoro" }, cratera = { "cena_cratera" }, ovo = { "cena_ovo" }, petala1 = { "cena_petala", 1 }, petala2 = { "cena_petala", 2 },
	arco = { "cena_arco", 1, "divino" }, folha1 = { "cena_folha", 1, "divino" }, folha2 = { "cena_folha", 2, "divino" }, asas = { "cena_asas", 1, "divino" }, aureola = { "cena_aureola" },
	rasgo = { "cena_rasgo" },
	galaxia = { "cena_galaxia" }, iris = { "cena_iris" }, fitasiris = { "cena_fitas", 1, { "#FF6666", "#66FFA3", "#A366FF" }, { "3", "0.4", "2.8", "10.4", "0.18" } },
	planeta1 = { "planeta", 2, { "#FF9A5A", "#FFD9A0" } }, planeta2 = { "planeta", 4, { "#5AC8FF", "#E4FBFF" } }, planeta3 = { "planeta", 1, { "#B889FF", "#FFD1F5" } },
	raios = { "cena_raios", 1, TROCAVEL, { "18" } },
}
local CENAS = {
	comum = { "jangada" }, incomum = { "vitoria", "botao" }, raro = { "circulo", "jato", "fitas" }, epico = { "olho", "cristal", "lasca" }, lendario = { "bau", "tampa" },
	mitico = { "meteoro", "cratera", "ovo", "petala1", "petala2" }, divino = { "arco", "folha1", "folha2", "asas", "aureola" }, secreto = { "rasgo" },
	primordial = { "galaxia", "iris", "fitasiris", "planeta1", "planeta2", "planeta3" },
}

local function hex(c: Color3): string
	return string.format("#%02X%02X%02X", math.round(c.R * 255), math.round(c.G * 255), math.round(c.B * 255))
end
local function pedir(chave: string, d, prioridade: number)
	local tipo, v, cores, p = d[1], d[2] or 1, d[3], d[4]
	if type(cores) == "string" then
		cores = { hex(Raridades.CorTexto(cores)), hex(Raridades.PorId[cores].Cor2) }
	end
	return Fabrica.Molde("adereco;" .. chave, prioridade, function()
		return Catalogo.Modelar(tipo, v, Q, cores, p)
	end, { Uv = 0.25, Fixo = string.sub(tipo, 1, 3) == "fx_" or chave == "raios" })
end

-- molde pronto ou nil (e deixa pedido para a próxima)
function Adereco.Pegar(nome: string)
	if Fabrica.Modo == "nenhum" then
		return nil
	end
	local p = pedir(nome, NOMES[nome] or FORMAS[nome], 2)
	return if p.Estado == "pronto" then p.Molde else nil
end

function Adereco.Aquecer(raridade: string, prioridade: number?)
	if Fabrica.Modo == "nenhum" then
		return
	end
	for _, nome in CENAS[raridade] or {} do
		pedir(nome, NOMES[nome], prioridade or 1)
	end
end

local function clonar(nome: string, o)
	local molde = Adereco.Pegar(nome)
	if not molde then
		return nil
	end
	local escala: any = o.Escala or 1
	local cf = o.CF or CFrame.identity
	local lista = Fabrica.Clonar(molde, cf, escala, nil, true)
	for _, p in lista do
		if celular or o.Sombra == false then
			p.CastShadow = false
		end
		if o.Tinge then -- vermelho vira a primeira cor, azul vira a segunda; o miolo clareado continua mais claro
			local a, b = p.Color, o.Tinge
			local forte = if a.R > a.B then b[1] else b[2]
			p.Color = forte:Lerp(Color3.new(1, 1, 1), if a.G > 0.1 then 0.4 else 0)
		end
	end
	return lista, molde, escala, cf
end
-- o: CF (dentro da raiz), Escala (número ou Vector3), Tinge { cor1, cor2 }, Sombra
function Adereco.Vestir(raiz: BasePart, nome: string, o): { BasePart }?
	local lista, molde, escala, cf = clonar(nome, o or {})
	if not lista then
		return nil
	end
	for i, p in lista do
		local s = Instance.new("Weld")
		s.Part0, s.Part1, s.C0 = raiz, p, cf * CFrame.new(molde.Pecas[i].Pos * escala)
		p.Anchored = false
		p.CFrame = raiz.CFrame * s.C0
		s.Parent = p
		p.Parent = raiz.Parent
	end
	return lista
end
function Adereco.Solto(nome: string, cf: CFrame, o, pai: Instance): { BasePart }?
	o = o or {}
	o.CF = cf
	local lista = clonar(nome, o)
	for _, p in lista or {} do
		p.Parent = pai
	end
	return lista
end

function Adereco.Iniciar()
	Peca.Buscar = function(forma: string): MeshPart?
		if not FORMAS[forma] then
			return nil
		end
		local molde = Adereco.Pegar(forma)
		return if molde and molde.Pecas[1] then molde.Pecas[1].Parte else nil
	end
	for nome, d in FORMAS do
		pedir(nome, d, 2)
	end
	pedir("raios", NOMES.raios, 2)
	-- no computador, deixa todas as cinemáticas prontas quando a fábrica ficar livre
	if not celular then
		for _, r in Raridades.Lista do
			Adereco.Aquecer(r.Id, 3)
		end
	end
end

return Adereco
