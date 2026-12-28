--!nonstrict
-- De tempos em tempos o tempo muda para o servidor inteiro.
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local C = ReplicatedStorage:WaitForChild("Compartilhado")
local Climas = require(C.Climas)
local Config = require(C.Config)

local Clima = {}
local sorteio = Random.new()
local vez = 0

function Clima.Comecar(id: string, duracao: number?)
	if not Climas.PorId[id] then
		return
	end
	vez += 1
	local minha = vez
	local tempo = duracao or Config.ClimaDuracao
	workspace:SetAttribute("ClimaFim", workspace:GetServerTimeNow() + tempo)
	workspace:SetAttribute("Clima", id)
	task.delay(tempo, function()
		if vez == minha then
			workspace:SetAttribute("Clima", "")
		end
	end)
end

function Clima.Sortear(): string
	local total = 0
	for _, c in Climas.Lista do
		total += c.Peso
	end
	local x = sorteio:NextNumber() * total
	for _, c in Climas.Lista do
		x -= c.Peso
		if x <= 0 then
			return c.Id
		end
	end
	return Climas.Lista[1].Id
end

function Clima.Iniciar()
	workspace:SetAttribute("Clima", "")
	task.spawn(function()
		while true do
			task.wait(sorteio:NextNumber(Config.ClimaIntervalo.Min, Config.ClimaIntervalo.Max))
			if (workspace:GetAttribute("Clima") or "") == "" then
				Clima.Comecar(Clima.Sortear())
			end
			task.wait(Config.ClimaDuracao)
		end
	end)
end

return Clima
