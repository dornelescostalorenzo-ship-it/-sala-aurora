--!nonstrict
--[[
	Rankings globais (OrderedDataStore) nos painéis da praia. O valor é gravado em escala
	logarítmica porque o placar só aceita inteiros e o dinheiro passa fácil desse limite.
	Sem DataStore (Studio), mostra só quem está no servidor.
]]
local DataStoreService = game:GetService("DataStoreService")
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local C = ReplicatedStorage:WaitForChild("Compartilhado")
local Config = require(C.Config)
local Formatar = require(C.Formatar)
local Dados = require(script.Parent.Dados)
local Nucleo = require(script.Parent.Nucleo)

local Ranking = {}
local ESCALA = 1e13
local INTERVALO = 150

local QUADROS = {
	{ Nome = "Dinheiro", Ler = function(d) return d.Dinheiro end, Texto = Formatar.Dinheiro },
	{ Nome = "Forca", Ler = function(d) return d.Forca end, Texto = Formatar.Numero },
	{ Nome = "Raro", Ler = function(d) return d.Melhor.Chance or 0 end, Texto = Formatar.Chance },
	{ Nome = "Renascer", Ler = function(d) return d.Renasc end, Texto = function(n) return math.floor(n + 0.5) .. "x" end },
}

local nomes: { [number]: string } = {}
local function nomeDe(userId: number): string
	if nomes[userId] then
		return nomes[userId]
	end
	local jogador = Players:GetPlayerByUserId(userId)
	if jogador then
		nomes[userId] = jogador.DisplayName
	else
		local ok, nome = pcall(Players.GetNameFromUserIdAsync, Players, userId)
		if not ok then
			return "Jogador " .. userId
		end
		nomes[userId] = nome
	end
	return nomes[userId]
end

local function codificar(v: number): number
	return math.floor(math.log10(v + 1) * ESCALA)
end
local function decodificar(v: number): number
	return 10 ^ (v / ESCALA) - 1
end

local pasta = workspace:WaitForChild("Mapa"):WaitForChild("Rankings")
local MEDALHAS = { Color3.fromRGB(255, 211, 77), Color3.fromRGB(214, 224, 236), Color3.fromRGB(226, 150, 92) }

local function montar(quadro)
	local gui = pasta[quadro.Nome].Quadro.Lista
	quadro.Linhas = {}
	for i = 1, 10 do
		local linha = Instance.new("Frame")
		linha.Name = "Linha" .. i
		linha.Size = UDim2.new(0.94, 0, 0.085, 0)
		linha.Position = UDim2.fromScale(0.03, 0.03 + (i - 1) * 0.095)
		linha.BackgroundColor3 = if i % 2 == 0 then Color3.fromRGB(54, 63, 96) else Color3.fromRGB(63, 73, 110)
		linha.BorderSizePixel = 0
		linha.Parent = gui
		for _, t in { { "Nome", 0.04, 0.58, Enum.TextXAlignment.Left }, { "Valor", 0.62, 0.35, Enum.TextXAlignment.Right } } do
			local r = Instance.new("TextLabel")
			r.Name = t[1]
			r.BackgroundTransparency = 1
			r.Position = UDim2.fromScale(t[2], 0.1)
			r.Size = UDim2.fromScale(t[3], 0.8)
			r.Font = Enum.Font.FredokaOne
			r.TextScaled = true
			r.TextXAlignment = t[4]
			r.TextColor3 = MEDALHAS[i] or Color3.fromRGB(238, 242, 255)
			r.Text = if t[1] == "Nome" then i .. ". ..." else ""
			r.Parent = linha
		end
		quadro.Linhas[i] = linha
	end
end

local function mostrar(quadro, lista)
	for i, linha in quadro.Linhas do
		local item = lista[i]
		linha.Nome.Text = if item then `{i}. {item.Nome}` else `{i}. ...`
		linha.Valor.Text = if item then quadro.Texto(item.Valor) else ""
	end
end

local function local_(quadro)
	local lista = {}
	for jogador, s in Nucleo.Sessoes do
		local v = quadro.Ler(s.Dados)
		if v > 0 then
			table.insert(lista, { Nome = jogador.DisplayName, Valor = v })
		end
	end
	table.sort(lista, function(a, b)
		return a.Valor > b.Valor
	end)
	return lista
end

function Ranking.Salvar(s)
	if not Dados.Ativo then
		return
	end
	for _, q in QUADROS do
		local v = q.Ler(s.Dados)
		if q.Loja and v > 0 then
			pcall(q.Loja.SetAsync, q.Loja, tostring(s.Jogador.UserId), codificar(v))
		end
	end
end

function Ranking.Atualizar()
	for _, q in QUADROS do
		local lista
		if Dados.Ativo and q.Loja then
			local ok, pagina = pcall(function()
				return q.Loja:GetSortedAsync(false, 10):GetCurrentPage()
			end)
			if ok then
				lista = {}
				for _, item in pagina do
					table.insert(lista, { Nome = nomeDe(tonumber(item.key) or 0), Valor = decodificar(item.value) })
				end
			end
		end
		mostrar(q, lista or local_(q))
	end
end

function Ranking.Iniciar()
	for _, q in QUADROS do
		montar(q)
		if Dados.Ativo then
			local ok, loja = pcall(DataStoreService.GetOrderedDataStore, DataStoreService, "Top_" .. q.Nome .. "_v" .. Config.VersaoDados)
			q.Loja = if ok then loja else nil
		end
	end
	task.spawn(function()
		task.wait(8)
		while true do
			for _, s in table.clone(Nucleo.Sessoes) do
				Ranking.Salvar(s)
			end
			Ranking.Atualizar()
			task.wait(if Dados.Ativo then INTERVALO else 20)
		end
	end)
end

return Ranking
