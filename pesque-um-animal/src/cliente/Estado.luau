--!nonstrict
-- Cópia local dos dados do jogador. O servidor manda só o que mudou; quem se interessa escuta aqui.
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Rede = require(ReplicatedStorage:WaitForChild("Compartilhado"):WaitForChild("Rede"))

local Estado = { Dados = {} :: any, Pronto = false }
local ouvintes: { { Chaves: { string }, Fn: () -> () } } = {}

-- Chama fn sempre que uma das chaves mudar (e uma vez agora, se já houver dados).
function Estado.Quando(chaves: { string }, fn: () -> ())
	table.insert(ouvintes, { Chaves = chaves, Fn = fn })
	if Estado.Pronto then
		task.spawn(fn)
	end
end

local function aplicar(parte)
	local mudou = {}
	for k, v in parte do
		if k == "BestiarioParte" then
			for id, r in v do
				Estado.Dados.Bestiario[id] = r
			end
			mudou.Bestiario = true
		else
			Estado.Dados[k] = v
			mudou[k] = true
		end
	end
	for _, o in ouvintes do
		for _, k in o.Chaves do
			if mudou[k] then
				task.spawn(o.Fn)
				break
			end
		end
	end
end

function Estado.Iniciar(): boolean
	local fila = {}
	Rede.Ouvir("Mudou", function(parte)
		if Estado.Pronto then
			aplicar(parte)
		else
			table.insert(fila, parte)
		end
	end)
	local ok, foto
	for tentativa = 1, 5 do
		ok, foto = Rede.Pedir("Entrar")
		if ok and type(foto) == "table" then
			break
		end
		task.wait(1.5 * tentativa)
	end
	if not ok or type(foto) ~= "table" then
		return false
	end
	Estado.Dados = foto
	Estado.Pronto = true
	for _, parte in fila do
		aplicar(parte)
	end
	for _, o in ouvintes do
		task.spawn(o.Fn)
	end
	return true
end

return Estado
