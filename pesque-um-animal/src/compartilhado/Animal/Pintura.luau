--!native
--!strict
--[[
	PINTURA das mutações: troca a paleta inteira do animal mantendo claro e escuro, e às vezes o material.
	Cor(c, p) recebe a cor original (e o ponto, quando PorLugar) e devolve a nova.
	Olhos, dentes de vidro e gemas (material "Glass0") ficam como estão.
]]
local Tinta = require(script.Parent.Parent.Malha.Tinta)
local hsv, de = Tinta.HSV, Tinta.DeHSV

export type Pintura = { Cor: (vector, vector?) -> vector, PorLugar: boolean?, Material: string?, Reflexo: number? }

local MUTACAO: { [string]: Pintura } = {
	dourada = { Material = "Foil", Reflexo = 0.12, Cor = function(c)
		local h, s, v = hsv(c)
		return de(0.118 + (h - 0.5) * 0.03, 0.6 + s * 0.3, 0.46 + v * 0.54)
	end },
	diamante = { Material = "Glass0", Reflexo = 0.2, Cor = function(c)
		local _, s, v = hsv(c)
		return de(0.51, 0.1 + s * 0.42, 0.66 + v * 0.34)
	end },
	arcoiris = { PorLugar = true, Cor = function(c, p)
		-- as cores correm pelo corpo, da cabeça à cauda
		local _, s, v = hsv(c)
		local q = p :: vector
		return de(q.z * 0.12 + q.y * 0.08 + 0.5, 0.52 + s * 0.24, 0.66 + v * 0.34)
	end },
	sombria = { Cor = function(c)
		local h, s, v = hsv(c)
		return de(0.75 + (h - 0.5) * 0.06, 0.5 + s * 0.2, 0.05 + v * v * 0.3)
	end },
	eletrica = { Cor = function(c)
		local _, s, v = hsv(c)
		-- claro vira amarelo aceso; escuro vira azul de tempestade
		if v < 0.34 then
			return de(0.63, 0.7, 0.12 + v * 0.7)
		end
		return de(0.155 - s * 0.035, 0.3 + s * 0.55, 0.5 + v * 0.5)
	end },
	estelar = { Cor = function(c)
		local h, s, v = hsv(c)
		return de(0.66 + h * 0.2, 0.5 + s * 0.25, 0.2 + v * 0.66)
	end },
	congelada = { Material = "Ice", Reflexo = 0.06, Cor = function(c)
		local _, s, v = hsv(c)
		return de(0.545, 0.16 + s * 0.36, 0.6 + v * 0.4)
	end },
	sangrenta = { Cor = function(c)
		local _, s, v = hsv(c)
		return de(0.985 + s * 0.02, 0.66 + s * 0.28, 0.14 + v * 0.72)
	end },
}

return MUTACAO
