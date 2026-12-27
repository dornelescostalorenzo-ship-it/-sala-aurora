--!nonstrict
-- Passes de Robux. Só valem os que tiverem ID em Config.Passes.
local MarketplaceService = game:GetService("MarketplaceService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Config = require(ReplicatedStorage:WaitForChild("Compartilhado").Config)
local Bases = require(script.Parent.Bases)
local Nucleo = require(script.Parent.Nucleo)

local Passes = {}

local function ligar(s, passe, avisar: boolean)
	s.Passes[passe.Chave] = true
	Nucleo.Mudou(s, "Passes")
	Nucleo.Recalcular(s)
	Bases.Treino(s)
	Bases.Placa(s)
	if avisar then
		Nucleo.Avisar(s.Jogador, `{passe.Icone} {passe.Nome} ativado. Obrigado!`, "ok")
	end
end

function Passes.Conferir(s)
	for _, passe in Config.Passes do
		if passe.Id > 0 then
			local ok, tem = pcall(MarketplaceService.UserOwnsGamePassAsync, MarketplaceService, s.Jogador.UserId, passe.Id)
			if ok and tem then
				ligar(s, passe, false)
			elseif not ok then
				warn("[Passes] não consegui conferir " .. passe.Nome .. ": " .. tostring(tem))
			end
		end
	end
end

MarketplaceService.PromptGamePassPurchaseFinished:Connect(function(jogador, id, comprou)
	local s = Nucleo.De(jogador)
	if comprou and s then
		for _, passe in Config.Passes do
			if passe.Id == id and not s.Passes[passe.Chave] then
				ligar(s, passe, true)
			end
		end
	end
end)

return Passes
