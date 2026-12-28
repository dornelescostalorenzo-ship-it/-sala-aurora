--!strict
-- Números grandes viram "1,25M"; tempos viram "3:07".

local Formatar = {}

local SUFIXOS = { "K", "M", "B", "T", "Qa", "Qi", "Sx", "Sp", "Oc", "No", "Dc" }

local function virgula(texto: string): string
	return (string.gsub(texto, "%.", ","))
end

function Formatar.Numero(n: number): string
	if n ~= n or n == math.huge then
		return "∞"
	end
	if n < 0 then
		return "-" .. Formatar.Numero(-n)
	end
	if n < 1000 then
		if n < 10 and n % 1 > 0.049 then
			return virgula(string.format("%.1f", n))
		end
		return tostring(math.floor(n + 1e-6))
	end
	local grau = 0
	while n >= 999.5 and grau < #SUFIXOS do
		n /= 1000
		grau += 1
	end
	local texto = if n >= 100 then string.format("%.0f", n) elseif n >= 10 then string.format("%.1f", n) else string.format("%.2f", n)
	if string.find(texto, "%.") then
		texto = (string.gsub(texto, "0+$", ""))
		texto = (string.gsub(texto, "%.$", ""))
	end
	return virgula(texto) .. SUFIXOS[grau]
end

function Formatar.Dinheiro(n: number): string
	return "$" .. Formatar.Numero(n)
end

-- "x1,25", "x80", "x1,2K"
function Formatar.Multiplicador(n: number): string
	if n < 100 then
		local texto = string.format(if n < 10 then "%.2f" else "%.1f", n)
		return "x" .. virgula(texto)
	end
	return "x" .. Formatar.Numero(n)
end

-- "1 em 1.200.000" fica mais impactante por extenso; acima de 10 milhões abrevia.
function Formatar.Chance(n: number): string
	n = math.floor(n + 0.5)
	if n >= 1e7 then
		return "1 em " .. Formatar.Numero(n)
	end
	local texto = tostring(n)
	local grupos = string.reverse(texto)
	grupos = (string.gsub(grupos, "(%d%d%d)", "%1."))
	texto = string.reverse(grupos)
	if string.sub(texto, 1, 1) == "." then
		texto = string.sub(texto, 2)
	end
	return "1 em " .. texto
end

function Formatar.Tempo(segundos: number): string
	local s = math.max(0, math.ceil(segundos))
	if s >= 3600 then
		return string.format("%dh%02d", math.floor(s / 3600), math.floor(s % 3600 / 60))
	end
	return string.format("%d:%02d", math.floor(s / 60), s % 60)
end

function Formatar.Peso(kg: number): string
	if kg >= 1000 then
		return Formatar.Numero(math.floor(kg / 10) / 100) .. " t"
	end
	return (if kg >= 100 then string.format("%.0f", kg) else virgula(string.format("%.1f", kg))) .. " kg"
end

-- string.upper não conhece acentos; esta conhece.
local ACENTOS = { ["á"] = "Á", ["à"] = "À", ["â"] = "Â", ["ã"] = "Ã", ["é"] = "É", ["ê"] = "Ê", ["í"] = "Í", ["ó"] = "Ó", ["ô"] = "Ô", ["õ"] = "Õ", ["ú"] = "Ú", ["ç"] = "Ç" }
function Formatar.Maiusculas(texto: string): string
	return string.upper((string.gsub(texto, utf8.charpattern, ACENTOS)))
end

return Formatar
