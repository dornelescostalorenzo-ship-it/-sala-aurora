--!native
--!nonstrict
-- Cores como vetores (r, g, b de 0 a 1): misturar, clarear e variar sem criar Color3 a cada conta.
local Tinta = {}

local vec = vector.create
local floor, clamp = math.floor, math.clamp

local memo: { [string]: vector } = {}
-- aceita "#RRGGBB", Color3 ou vetor
function Tinta.De(c): vector
	local t = type(c)
	if t == "vector" then
		return c
	elseif t == "string" then
		local v = memo[c]
		if not v then
			local n = tonumber(string.sub(c, 2), 16) :: number
			v = vec(n // 65536 / 255, n // 256 % 256 / 255, n % 256 / 255)
			memo[c] = v
		end
		return v
	end
	return vec(c.R, c.G, c.B)
end
local de = Tinta.De

function Tinta.Mistura(a: vector, b: vector, t: number): vector
	return a + (b - a) * t
end

function Tinta.HSV(c: vector): (number, number, number)
	local r, g, b = c.x, c.y, c.z
	local mx, mn = math.max(r, g, b), math.min(r, g, b)
	local d = mx - mn
	local h = 0
	if d > 1e-6 then
		if mx == r then
			h = ((g - b) / d) % 6
		elseif mx == g then
			h = (b - r) / d + 2
		else
			h = (r - g) / d + 4
		end
	end
	return h / 6, if mx > 0 then d / mx else 0, mx
end

function Tinta.DeHSV(h: number, s: number, v: number): vector
	h = (h % 1) * 6
	s, v = clamp(s, 0, 1), clamp(v, 0, 1)
	local i = floor(h)
	local f = h - i
	local p, q, t = v * (1 - s), v * (1 - s * f), v * (1 - s * (1 - f))
	if i == 0 then
		return vec(v, t, p)
	elseif i == 1 then
		return vec(q, v, p)
	elseif i == 2 then
		return vec(p, v, t)
	elseif i == 3 then
		return vec(p, q, v)
	elseif i == 4 then
		return vec(t, p, v)
	end
	return vec(v, p, q)
end

local LUZ, SOMBRA, NEVE, BRASA = vec(1, 0.985, 0.93), vec(0.1, 0.05, 0.2), vec(0.4, 0.5, 0.84), vec(0.52, 0.13, 0.03)
-- k > 0 clareia puxando para o quente; k < 0 escurece puxando para o roxo (sombra de verdade nunca é cinza),
-- no branco puxa para o azul, como sombra na neve, e no amarelo e laranja puxa para o vermelho
function Tinta.Tom(c, k: number): vector
	c = de(c)
	if k >= 0 then
		return c + (LUZ - c) * k
	end
	local w = math.min(c.x, c.y, c.z)
	w *= w
	local q = clamp(math.min(c.x, c.y * 1.6) - c.z, 0, 1)
	return c + (SOMBRA + (NEVE - SOMBRA) * w + (BRASA - SOMBRA) * q - c) * -k
end

-- variação natural: brilho e um pouco de matiz. r1 e r2 vão de 0 a 1
function Tinta.Varia(c: vector, r1: number, r2: number, forca: number): vector
	local k = (r1 - 0.5) * 2 * forca
	local m = 1 + k
	local q = (r2 - 0.5) * forca * 0.5
	return vec(clamp(c.x * m + q, 0, 1), clamp(c.y * m, 0, 1), clamp(c.z * m - q, 0, 1))
end

-- cor empacotada em um número, com 6 bits por canal: a paleta da malha fica pequena
function Tinta.Chave(c: vector): number
	local r = floor(clamp(c.x, 0, 1) * 63 + 0.5)
	local g = floor(clamp(c.y, 0, 1) * 63 + 0.5)
	local b = floor(clamp(c.z, 0, 1) * 63 + 0.5)
	return r * 4096 + g * 64 + b
end
function Tinta.Abrir(k: number): vector
	return vec(k // 4096 / 63, k // 64 % 64 / 63, k % 64 / 63)
end

return Tinta
