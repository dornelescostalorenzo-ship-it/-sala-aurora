--!nonstrict
-- Dá vida aos animais mexendo nas juntas (cauda, asas, patas...). Não usa Animation, então não precisa de upload.
local Animador = {}
Animador.__index = Animador

local ANG, CF = CFrame.Angles, CFrame.new
local sin, cos = math.sin, math.cos

-- cada função recebe t (tempo), v (vigor: 1 parado, 2+ agitado), l (lado: 1 direita, -1 esquerda), i (número da junta)
local MOVIMENTO = {
	Cauda = function(t, v)
		return ANG(0, sin(t * 4.5 * v) * 0.34, 0)
	end,
	Nad = function(t, v, l)
		return ANG(0, 0, l * (sin(t * 4 * v) * 0.3 - 0.05))
	end,
	Cabeca = function(t, _, _, i)
		return ANG(sin(t * 1.9 + i) * 0.06, sin(t * 0.8 + i * 1.3) * 0.2, 0)
	end,
	Asa = function(t, v, l)
		return ANG(0, 0, l * (sin(t * 3.2 * v) * 0.24 * math.min(v, 2.2)))
	end,
	Garra = function(t, v, l)
		return ANG(0, l * sin(t * 2.6 * v) * 0.22, 0)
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
	Pata = function(t, v, _, i)
		if v < 1.5 then
			return CF()
		end
		return ANG(sin(t * 5 * v + i * math.pi) * 0.45, 0, 0)
	end,
}

function Animador.Novo(modelo: Model)
	local juntas = {}
	for _, d in modelo:GetDescendants() do
		local nome = d:IsA("Weld") and d:GetAttribute("Junta")
		if nome then
			for tipo, fn in MOVIMENTO do
				if string.sub(nome, 1, #tipo) == tipo then
					local resto = string.sub(nome, #tipo + 1) -- "D", "E", "3", "DF"...
					local num = tonumber(resto) or 0
					if tipo == "Pata" then
						num = if resto == "DF" or resto == "ET" then 0 else 1 -- patas em diagonal andam juntas
					end
					table.insert(juntas, { Solda = d, C0 = d.C0, Fn = fn, Lado = if resto == "E" then -1 else 1, Num = num })
					break
				end
			end
		end
	end
	return setmetatable({ Modelo = modelo, Juntas = juntas, Fase = math.random() * 20, Escala = 1 }, Animador)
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
