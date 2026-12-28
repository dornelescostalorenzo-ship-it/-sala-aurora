--!native
--!nonstrict
-- A forma das ondas, usada por quem modela o ladrilho de mar (Mar.luau) e por quem faz os barcos boiarem (cliente/Ondas).
-- u e w vão de 0 a 1 dentro do ladrilho e a onda se repete certinho na borda.
local sin, V = math.sin, math.pi * 2

local Mare = { Largura = 43, Alto = 0.78 } -- Alto = studs para uma onda de altura 1

function Mare.Altura(u: number, w: number, camada: number?): number
	local x, z = u * V, w * V
	if camada == 2 then
		return 0.42 * sin(x - z + 2) + 0.26 * sin(2 * x + 2 * z + 0.4) + 0.2 * sin(3 * x - 2 * z + 4) + 0.12 * sin(x + 4 * z + 1)
	end
	return 0.4 * sin(x + z) + 0.28 * sin(2 * x - z + 1.3) + 0.2 * sin(x - 3 * z + 0.7) + 0.12 * sin(3 * x + 2 * z + 2.1)
end

return Mare
