--!nonstrict
--[[
	Um único canal para cada direção:
	  cliente → servidor: Rede.Pedir("Acao", ...)      -> ok, resposta
	  servidor → cliente: Rede.Enviar(jogador, "Tipo", dados)
	  cliente ouve com:   Rede.Ouvir("Tipo", function(dados) end)
]]
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")

local Rede = {}

if RunService:IsServer() then
	local pasta = Instance.new("Folder")
	pasta.Name = "Remotos"
	local pedido = Instance.new("RemoteFunction")
	pedido.Name = "Pedido"
	pedido.Parent = pasta
	local evento = Instance.new("RemoteEvent")
	evento.Name = "Evento"
	evento.Parent = pasta
	local toque = Instance.new("RemoteEvent")
	toque.Name = "Toque"
	toque.Parent = pasta
	pasta.Parent = ReplicatedStorage

	Rede.Pedido = pedido
	Rede.Evento = evento
	Rede.Toque = toque

	function Rede.Enviar(jogador: Player, tipo: string, dados: any?)
		evento:FireClient(jogador, tipo, dados)
	end
	function Rede.EnviarTodos(tipo: string, dados: any?)
		evento:FireAllClients(tipo, dados)
	end
else
	local pasta = ReplicatedStorage:WaitForChild("Remotos")
	local pedido = pasta:WaitForChild("Pedido") :: RemoteFunction
	local evento = pasta:WaitForChild("Evento") :: RemoteEvent
	local toque = pasta:WaitForChild("Toque") :: RemoteEvent
	local ouvintes: { [string]: { (any) -> () } } = {}

	evento.OnClientEvent:Connect(function(tipo, dados)
		for _, fn in ouvintes[tipo] or {} do
			task.spawn(fn, dados)
		end
	end)

	function Rede.Ouvir(tipo: string, fn: (any) -> ())
		ouvintes[tipo] = ouvintes[tipo] or {}
		table.insert(ouvintes[tipo], fn)
	end
	-- Devolve ok, resposta. Nunca dá erro: rede caindo vira ok = false.
	function Rede.Pedir(acao: string, ...): (boolean, any)
		local certo, ok, resposta = pcall(pedido.InvokeServer, pedido, acao, ...)
		if not certo then
			return false, "Sem conexão com o servidor."
		end
		return ok == true, resposta
	end
	function Rede.Tocar()
		toque:FireServer()
	end
end

return Rede
