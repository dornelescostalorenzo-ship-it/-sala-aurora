--!nonstrict
--[[
	As oito bases: quem é dono de qual, placa da entrada, cofre e a vitrine de animais.
	O servidor só publica ATRIBUTOS; quem desenha os animais e o local de treino é o cliente.
]]
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local C = ReplicatedStorage:WaitForChild("Compartilhado")
local Animais = require(C.Animais)
local Config = require(C.Config)
local Formatar = require(C.Formatar)
local Formulas = require(C.Formulas)
local Rede = require(C.Rede)
local Treinos = require(C.Treinos)
local Nucleo = require(script.Parent.Nucleo)

local Bases = {}
Bases.Lista = {} :: { any }

local pasta = workspace:WaitForChild("Mapa"):WaitForChild("Bases")

for i = 1, #pasta:GetChildren() do
	local modelo = pasta:WaitForChild("Base" .. i)
	local bichos = Instance.new("Folder")
	bichos.Name = "Animais"
	bichos.Parent = modelo
	modelo:SetAttribute("DonoId", 0)
	modelo:SetAttribute("Dono", "")
	modelo:SetAttribute("Treino", 1)
	modelo:SetAttribute("Vagas", 0)
	modelo:SetAttribute("TrancaAte", 0)
	modelo:SetAttribute("Monte", 0)
	Bases.Lista[i] = {
		Numero = i,
		Modelo = modelo,
		Nucleo = modelo.Nucleo,
		Bichos = bichos,
		Zona = modelo.Treino.Zona,
		Cofre = modelo.Cofre,
		Sessao = nil,
	}
end

local function escrever(base, dono: string, renda: string)
	for _, face in { "Front", "Back" } do
		local gui = base.Modelo.Placa:FindFirstChild(face)
		if gui then
			gui.Dono.Text = dono
			gui.Renda.Text = renda
		end
	end
end

local function letreiroTreino(base, nivel: number, mult: number)
	local t = Treinos.Lista[nivel]
	local gui = base.Modelo.Treino.Letreiro.Texto
	gui.Nivel.Text = `{t.Nome} · Nv. {nivel}`
	gui.Ganho.Text = `+{Formatar.Numero(t.Ganho * mult)} força/s`
end

function Bases.Placa(s)
	if s.Mesa then
		escrever(s.Mesa, "Fazenda de " .. s.Jogador.DisplayName, Formatar.Dinheiro(s.Renda) .. " por segundo")
	end
end

function Bases.Treino(s)
	if s.Mesa then
		s.Mesa.Modelo:SetAttribute("Treino", s.Dados.Treino)
		letreiroTreino(s.Mesa, s.Dados.Treino, s.MultForca)
	end
end

function Bases.Vagas(s)
	if s.Mesa then
		s.Mesa.Modelo:SetAttribute("Vagas", Formulas.Vagas(s.Dados.Cercado))
	end
end

-- Botão "Roubar" em cada vaga ocupada -----------------------------------------------------
local function prompt(base, vaga: number, bicho)
	if not Config.RouboAtivo then
		return
	end
	local peca = base.Modelo.Vagas:FindFirstChild("Vaga" .. vaga)
	if not peca then
		return
	end
	local p = peca:FindFirstChild("Roubar")
	if not bicho then
		if p then
			p:Destroy()
		end
		return
	end
	if not p then
		p = Instance.new("ProximityPrompt")
		p.Name = "Roubar"
		p.ActionText = "Roubar"
		p.HoldDuration = Config.RouboSegurar
		p.MaxActivationDistance = 9
		p.RequiresLineOfSight = false
		p.UIOffset = Vector2.new(0, -40)
		p.Parent = peca
		p.Triggered:Connect(function(jogador)
			if Bases.AoRoubar then
				Bases.AoRoubar(jogador, base, vaga)
			end
		end)
	end
	p.ObjectText = Animais.PorId[bicho.A].Nome
	p.Enabled = true
end

-- Publica os animais do cercado como pastas com atributos (uma por vaga).
function Bases.Sincronizar(s)
	local base = s.Mesa
	if not base then
		return
	end
	local porVaga = {}
	for _, b in s.Dados.Animais do
		if b.V then
			porVaga[b.V] = b
		end
	end
	for _, item in base.Bichos:GetChildren() do
		local vaga = tonumber(item.Name)
		local b = porVaga[vaga]
		if not b or item:GetAttribute("U") ~= b.U then
			item:Destroy()
			prompt(base, vaga, nil)
		end
	end
	for vaga, b in porVaga do
		local item = base.Bichos:FindFirstChild(tostring(vaga))
		if not item then
			item = Instance.new("Folder")
			item.Name = tostring(vaga)
			item:SetAttribute("U", b.U)
			item:SetAttribute("Animal", b.A)
			item:SetAttribute("Mutacao", b.M or "")
			item:SetAttribute("Fator", b.F)
			item.Parent = base.Bichos
			prompt(base, vaga, b)
		end
		item:SetAttribute("Roubado", s.Roubados[b.U] ~= nil)
	end
	Bases.Placa(s)
end

-- DONOS --------------------------------------------------------------------------------------
function Bases.Atribuir(s): boolean
	for _, base in Bases.Lista do
		if not base.Sessao then
			base.Sessao = s
			s.Mesa = base
			s.Base = base.Numero
			base.Modelo:SetAttribute("DonoId", s.Jogador.UserId)
			base.Modelo:SetAttribute("Dono", s.Jogador.DisplayName)
			base.Modelo:SetAttribute("TrancaAte", 0)
			s.Jogador:SetAttribute("Base", base.Numero)
			s.Jogador.RespawnLocation = base.Modelo.Nascimento
			Bases.Vagas(s)
			Bases.Treino(s)
			Bases.Sincronizar(s)
			return true
		end
	end
	return false
end

function Bases.Soltar(s)
	local base = s.Mesa
	if not base then
		return
	end
	s.Mesa = nil
	base.Sessao = nil
	for _, item in base.Bichos:GetChildren() do
		prompt(base, tonumber(item.Name), nil)
		item:Destroy()
	end
	base.Modelo:SetAttribute("DonoId", 0)
	base.Modelo:SetAttribute("Dono", "")
	base.Modelo:SetAttribute("Vagas", 0)
	base.Modelo:SetAttribute("Treino", 1)
	base.Modelo:SetAttribute("TrancaAte", 0)
	base.Modelo:SetAttribute("Monte", 0)
	escrever(base, "BASE LIVRE", "esperando fazendeiro")
	letreiroTreino(base, 1, 1)
end

-- POSIÇÕES ------------------------------------------------------------------------------------
-- dentro da cerca (é o que a tranca protege)
function Bases.Dentro(base, ponto: Vector3): boolean
	local p = base.Nucleo.CFrame:PointToObjectSpace(ponto)
	return p.X >= -31 and p.X <= 12.5 and p.Z <= -5 and p.Z >= -90
end
-- em qualquer canto do lote, contando o local de treino (basta pisar aqui para entregar um animal roubado)
function Bases.NoLote(base, ponto: Vector3): boolean
	local p = base.Nucleo.CFrame:PointToObjectSpace(ponto)
	return math.abs(p.X) <= 31 and p.Z <= 1 and p.Z >= -91
end

function Bases.Levar(s, destino: string)
	local raiz = Nucleo.Corpo(s.Jogador)
	if not raiz or not s.Mesa then
		return
	end
	local cf
	if destino == "praia" then
		local x = math.clamp(s.Mesa.Nucleo.Position.X * 0.6, -14, 14) + math.random(-4, 4)
		cf = CFrame.lookAt(Vector3.new(x, 3.2, Config.LinhaVermelhaZ + 14), Vector3.new(x, 3.2, -50))
	else
		cf = s.Mesa.Modelo.Nascimento.CFrame + Vector3.new(0, 3, 0)
	end
	s.Jogador.Character:PivotTo(cf)
	raiz.AssemblyLinearVelocity = Vector3.zero
end

-- Tira visitantes de dentro da base (usado pela tranca).
function Bases.Expulsar(base)
	for _, jogador in Players:GetPlayers() do
		local s = Nucleo.De(jogador)
		if s and s ~= base.Sessao then
			local raiz = Nucleo.Corpo(jogador)
			if raiz and Bases.Dentro(base, raiz.Position) then
				jogador.Character:PivotTo(base.Nucleo.CFrame * CFrame.new(-9.5 + math.random(-5, 5), 3.2, 5))
				Nucleo.Avisar(jogador, "🔒 A base foi trancada e você foi colocado para fora.", "erro")
			end
		end
	end
end

function Bases.Trancada(base): boolean
	return (base.Modelo:GetAttribute("TrancaAte") or 0) > workspace:GetServerTimeNow()
end

-- COFRE -------------------------------------------------------------------------------------------
-- Tamanho do monte de dinheiro (0 a 30) que todo mundo vê. Escala logarítmica: os primeiros maços aparecem logo.
local function monte(s)
	local n = 0
	if s.Renda > 0 and s.Dados.Cofre >= 1 then
		n = math.clamp(math.ceil(math.log(1 + s.Dados.Cofre / s.Renda / 6, 2) * 2.7), 1, 30)
	end
	if s.Mesa.Modelo:GetAttribute("Monte") ~= n then
		s.Mesa.Modelo:SetAttribute("Monte", n)
	end
end

function Bases.Render(s, segundos: number)
	local teto = s.Renda * 3600 * Config.CofreHoras
	if s.Renda > 0 and s.Dados.Cofre < teto then
		s.Dados.Cofre = math.min(teto, s.Dados.Cofre + s.Renda * segundos)
		Nucleo.Mudou(s, "Cofre")
	end
	if s.Mesa then
		monte(s)
	end
end

function Bases.ConferirCofre(s)
	local base = s.Mesa
	if not base or s.Dados.Cofre < 1 then
		return
	end
	local raiz = Nucleo.Corpo(s.Jogador)
	if not raiz then
		return
	end
	local d = (raiz.Position - base.Cofre.Position) * Vector3.new(1, 0, 1)
	if d.Magnitude <= base.Cofre:GetAttribute("Raio") and math.abs(raiz.Position.Y - base.Cofre.Position.Y) < 12 then
		local valor = math.floor(s.Dados.Cofre)
		s.Dados.Cofre -= valor
		Nucleo.Mudou(s, "Cofre")
		Nucleo.Ganhar(s, valor)
		monte(s)
		Rede.Enviar(s.Jogador, "Coletou", valor)
	end
end

return Bases
