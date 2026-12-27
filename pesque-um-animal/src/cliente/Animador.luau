--!nonstrict
-- Dá vida aos animais mexendo nas juntas (cauda, asas, patas...). Não usa Animation, então não precisa de upload.
local Animador = {}
Animador.__index = Animador

local ANG, CF = CFrame.Angles, CFrame.new
local sin, cos, max, min = math.sin, math.cos, math.max, math.min

-- cada função recebe t (tempo), v (vigor: 1 parado, 2+ agitado), l (lado: 1 direita, -1 esquerda), i (número da junta)
local MOVIMENTO = {
	Cauda = function(t, v, _, i)
		return ANG(0, sin(t * 4.5 * v - i * 0.7) * 0.34, 0)
	end,
	Nad = function(t, v, l)
		return ANG(0, 0, l * (sin(t * 4 * v) * 0.3 - 0.05))
	end,
	Cabeca = function(t, _, _, i)
		return ANG(sin(t * 1.9 + i) * 0.06, sin(t * 0.8 + i * 1.3) * 0.2, 0)
	end,
	Asa = function(t, v, l)
		return ANG(0, 0, l * (sin(t * 3.2 * v) * 0.24 * min(v, 2.2)))
	end,
	Orelha = function(t, v, l)
		return ANG(0, l * (0.05 + sin(t * 1.7 * v) * 0.16), 0)
	end,
	Tromba = function(t)
		return ANG(sin(t * 1.5) * 0.07, sin(t * 0.9) * 0.09, 0)
	end,
	Garra = function(t, v, l)
		return ANG(sin(t * 1.7 * v + l) * 0.08, l * sin(t * 2.6 * v) * 0.22, 0)
	end,
	Tent = function(t, v, _, i)
		return ANG(sin(t * 2.2 * v + i * 0.9) * 0.2, 0, cos(t * 1.8 * v + i * 1.4) * 0.16)
	end,
	Dorsal = function(t, v)
		return ANG(0, 0, sin(t * 3 * v) * 0.08)
	end,
	Braco = function(t, v, _, i)
		return ANG(sin(t * 2 * v + i * 1.3) * 0.12, 0, 0)
	end,
	Halo = function(t)
		return ANG(0, t * 1.6, 0)
	end,
	Orbita = function(t, v)
		return ANG(0, t * 0.9 * v, 0)
	end,
	Antena = function(t, v)
		return ANG(sin(t * 3 * v) * 0.14, 0, sin(t * 2.3) * 0.08)
	end,
	-- quatro patas: vão e vêm em diagonal quando o bicho se agita
	Pata = function(t, v, _, i)
		if v < 1.5 then
			return CF()
		end
		return ANG(sin(t * 5 * v + i * math.pi) * 0.45, 0, 0)
	end,
	-- caranguejo, camarão e aranha: cada pata sobe e avança num tempo diferente
	Patinha = function(t, v, l, i)
		local a = t * 3.4 * v + i * math.pi
		return ANG(0, sin(a) * 0.1 * min(v, 2.5), l * max(0, cos(a)) * 0.07 * min(v, 3))
	end,
}

local function ler(nome: string)
	for tipo, fn in MOVIMENTO do
		if string.sub(nome, 1, #tipo) == tipo then
			local resto = string.sub(nome, #tipo + 1) -- "D", "E", "3", "DF", "E2"...
			local lado = if string.sub(resto, 1, 1) == "E" then -1 else 1
			local num = tonumber(string.match(resto, "%d+")) or 0
			if tipo == "Pata" then
				if num > 0 then
					fn = MOVIMENTO.Patinha
					num += if lado == 1 then 0 else 1
				else
					num = if resto == "DF" or resto == "ET" then 0 else 1 -- patas em diagonal andam juntas
				end
			end
			return fn, lado, num
		end
	end
	return nil
end

function Animador.Novo(modelo: Model)
	local self = setmetatable({ Modelo = modelo, Juntas = {}, Fase = math.random() * 20, Escala = 1 }, Animador)
	self:Reler()
	if not modelo:GetAttribute("Pronto") then
		-- as peças ainda vão chegar da Fabrica
		modelo:GetAttributeChangedSignal("Pronto"):Once(function()
			self:Reler()
		end)
	end
	return self
end

function Animador:Reler()
	local juntas = {}
	for _, d in self.Modelo:GetDescendants() do
		local nome = d:IsA("Weld") and d:GetAttribute("Junta")
		if nome then
			local fn, lado, num = ler(nome)
			if fn then
				table.insert(juntas, { Solda = d, C0 = d.C0, Fn = fn, Lado = lado, Num = num })
			end
		end
	end
	self.Juntas = juntas
end

function Animador:Passo(t: number, vigor: number?)
	t += self.Fase
	local v = vigor or 1
	local e = self.Escala -- muda enquanto o animal cresce ou encolhe em cena
	for _, j in self.Juntas do
		local c = if e == 1 then j.C0 else CF(j.C0.Position * e) * j.C0.Rotation
		j.Solda.C0 = c * j.Fn(t, v, j.Lado, j.Num)
	end
end

return Animador
