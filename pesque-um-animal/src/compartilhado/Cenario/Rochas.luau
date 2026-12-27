--!native
--!nonstrict
--[[
	Pedras, paredões e cristais. O paredão ("parede") é um módulo que se repete ao longo de cada degrau do terreno:
	P = { largura, altura, estilo, aba, grama }, com a face virada para -Z, o pé em y = 0 e a borda de cima em y = altura.
	Paleta: parede clara, parede escura, topo, franja.
]]
local Malha = require(script.Parent.Parent.Malha)
local Obra = require(script.Parent.Obra)
local Tinta = Malha.Tinta

local vec, cross, dot, mag, unit = vector.create, vector.cross, vector.dot, vector.magnitude, vector.normalize
local sin, cos, pi, max, min, floor, abs = math.sin, math.cos, math.pi, math.max, math.min, math.floor, math.abs
local tom, varia, cor, mistura = Tinta.Tom, Tinta.Varia, Tinta.De, Tinta.Mistura
local X, Y, Z = vec(1, 0, 0), vec(0, 1, 0), vec(0, 0, 1)
local No, Em, por = Obra.No, Obra.Em, Malha.Por

local T = {}

-- PEDRA de jardim: três facetadas, com musgo. Paleta: pedra, pedra 2, musgo ("" = sem)
function T.pedra(o, v)
	local R = o.R
	local c, c2 = o:Cor(1, "#A9B0BC"), o:Cor(2, "#8E96A6")
	local musgo = if o.C[3] == "" then nil else o:Cor(3, "#6FC44A")
	o:Rocha("Slate", vec(0, 1.1, 0), 2.6, 2, 2.2, c, musgo, 0.13)
	o:Rocha("Slate", vec(2.7, 0.7, 1.1), 1.6, 1.3, 1.5, c2, nil, 0.15)
	o:Rocha("Slate", vec(-2.1, 0.45, 1.3), 1.05, 0.85, 1, tom(c, 0.1), nil, 0.15)
	if v ~= 1 then
		o:Rocha("Slate", vec(-1.6, 0.6, -1.5), 1.3, 1.1, 1.1, c2, musgo, 0.15)
	end
	for i = 1, o:N(5, 2) do
		local a = i * 2.2
		local s = 0.22 + R() * 0.25
		o:Rocha("Slate", vec(sin(a) * 3.1, 0.1, cos(a) * 2.7), s, s * 0.8, s, tom(c, (R() - 0.5) * 0.3), nil, 0.2)
	end
	if musgo then
		o:Capim("Grass", vec(-2.6, 0, -0.9), 0.7, 1.1, 0.2, o:N(8, 3), cor("#3C9A30"), cor("#8FE04A"))
		o:Capim("Grass", vec(1.3, 0, 2.1), 0.6, 0.9, 0.2, o:N(7, 3), cor("#3C9A30"), cor("#8FE04A"))
	end
end

-- CRISTAIS em leque com lascas no pé. Paleta: cor, "neon" para acender
function T.cristal(o, v)
	local R = o.R
	local c = o:Cor(1, "#8FDCFF")
	local aceso = o.C[2] == "neon"
	local vidro = o:De(if aceso then "Glass0.15" else "Ice")
	local n = o:N(9, 6)
	for i = 1, n do
		local a = i * 2.399963 + v
		local k = (i - 1) / n
		local d = vec(sin(a), 0, cos(a))
		local h = 13.4 * (1 - k * 0.74) * (0.9 + R() * 0.2)
		local r = 1.75 * (1 - k * 0.62)
		local dir = unit(Y + d * (0.1 + k * 0.62))
		local p = d * (0.4 + k * 2.6) - Y * 0.8
		local tinta = mistura(c, tom(c, if i % 2 == 0 then 0.4 else -0.2), 0.6)
		vidro:Cristal(p, dir, r, h, tinta, if i % 3 == 0 then 5 else 6, R)
		if aceso then
			-- miolo de luz, com o contorno de vidro em volta
			o:De("Neon"):Cristal(p, dir, r * 0.52, h * 0.93, if i % 2 == 0 then tom(c, 0.35) else c, 4, R)
		end
	end
	for i = 1, o:N(12, 5) do
		local a = i * 1.9
		local d = vec(sin(a), 0, cos(a))
		vidro:Cristal(d * (2.6 + R() * 2) - Y * 0.2, unit(Y + d * (0.4 + R())), 0.3 + R() * 0.2, 1 + R() * 1.3, tom(c, 0.2), 4, R)
	end
	o:Rocha("Slate", vec(0, -0.3, 0), 3.4, 0.9, 3.2, tom(c, -0.55), nil, 0.14)
end

--------------------------------------------------------------------------------------------------- bordas de cima
-- capim que escorre da beirada: três camadas de lâminas largas e touceiras em cima
local function franjaVerde(o, L, H, aba, c0, c1, mat)
	local R = o.R
	local m = o:De(mat or "Grass")
	local passo = o:N(0.95, 1.9)
	for camada = 1, o:N(3, 2) do
		local n = floor(L / passo)
		for i = 0, n do
			local x = -L / 2 + (i + (camada % 2) * 0.5 + (R() - 0.5) * 0.4) * L / n
			local comp = (if camada == 1 then 2.4 + R() * R() * 5.4 else 1.5 + R() * 1.8) * (1 - (camada - 1) * 0.12)
			local y = H + 0.42 - (3 - camada) * 0.36
			local z = -(aba - 0.2 + camada * 0.16)
			local luz = 0.15 + camada * 0.18 + R() * 0.35
			local f = unit(vec((R() - 0.5) * 0.36, -1, -0.1))
			local nn = unit(vec(0, 0.12, -1))
			nn = unit(nn - f * dot(nn, f))
			m:Lasca(vec(max(-L / 2 + 0.2, min(L / 2 - 0.2, x)), y, z), f, nn, comp, passo * (1.5 + R() * 0.6), 0.32, 0.26, mistura(c0, c1, luz), mistura(c0, c1, max(0, luz - 0.3)), true)
		end
	end
	for i = 1, floor(L / o:N(3.4, 9)) do
		o:Capim(mat or "Grass", vec((R() - 0.5) * (L - 1.5), H + 0.3, -(aba - 0.7) + R() * 0.6), 0.6, 1.1 + R() * 0.6, 0.26, o:N(7, 4), c0, tom(c1, 0.1), unit(vec(0, 1, -0.35)))
	end
end

-- neve com pingentes de gelo
local function franjaNeve(o, L, H, aba, c0, c1)
	local R = o.R
	local m = o:De("Snow")
	local n = floor(L / o:N(1.5, 3))
	local ant
	for i = 0, n do
		local x = -L / 2 + i / n * L
		local d = 1.4 + (0.5 + 0.5 * sin(i * 1.7 + R())) * 1.5 + R() * 0.6
		if i == 0 or i == n then
			d = 1.9
		end
		local a = { vec(x, H + 0.5, -aba + 0.9), vec(x, H + 0.55, -aba - 0.25), vec(x, H + 0.1, -aba - 0.72), vec(x, H - d * 0.7, -aba - 0.6), vec(x, H - d, -aba - 0.05) }
		if ant then
			for k = 1, 4 do
				m:Quad(ant[k], a[k], a[k + 1], ant[k + 1], mistura(c1, c0, k * 0.14), mistura(c1, c0, k * 0.2 + 0.1))
			end
		end
		ant = a
	end
	local g = o:De("Ice")
	for i = 1, floor(L / o:N(1.5, 3.4)) do
		local x = (R() - 0.5) * (L - 1)
		local comp = 1.4 + R() * R() * 6
		g:Cone(vec(x, H - 1.5, -aba - 0.2 + R() * 0.4), -Y, 0.24 + comp * 0.05, comp, cor("#D8F3FF"), cor("#8FD0F5"), 5)
	end
end

-- lava que transborda: língua grossa acesa com casca escura em cima
local function franjaLava(o, L, H, aba, c1)
	local R = o.R
	local n, casca = o:De("Neon"), o:De("Basalt")
	local passos = floor(L / o:N(1.7, 3.2))
	for i = 0, passos - 1 do
		local w = L / passos
		local x = -L / 2 + (i + 0.5) * w
		local comp = 1.6 + R() * R() * 7
		local q = Em(x, H + 0.2, -aba - 0.1)
		if (i * 7) % 3 ~= 1 then
			local larg = w * (0.4 + R() * 0.25)
			n:Tubo({ q[1] + Z * 0.9, q[1] - Z * 0.2, q[1] - Y * comp * 0.6 - Z * 0.3, q[1] - Y * comp - Z * 0.24 }, { larg * 0.5, larg * 0.5, larg * 0.36, larg * 0.5 }, if i % 2 == 0 then c1 else tom(c1, 0.35), { Lados = 6, Bico = larg * 0.4 })
		end
		casca:Talha(Malha.Cantos(q, w * 1.04, 1.3 + R() * 0.9, 1.4, 0.3, R), 0.3, varia(cor("#33252A"), R(), R(), 0.2))
	end
end

--------------------------------------------------------------------------------------------------- estilos de paredão
local ESTILO = {}

-- raízes, cipós e pedras cravadas que quebram a regularidade
local function enfeitarRocha(o, L, H, c0, c1, verde0, verde1)
	local R = o.R
	for i = 1, o:N(5, 2) do
		local s = 0.9 + R() * 1.3
		o:Rocha("Slate", vec((R() - 0.5) * (L - 5), 1 + R() * (H - 5), -0.5), s * 1.3, s, s * 0.9, mistura(c1, cor("#A9A4A0"), 0.45 + R() * 0.3), nil, 0.16)
	end
	-- cipós
	local g = o:De("Grass")
	for i = 1, o:N(4, 1) do
		local x = (R() - 0.5) * (L - 4)
		local comp = H * (0.35 + R() * 0.4)
		local pts = Malha.Bezier(vec(x, H - 1.4, -1.5), vec(x + R() - 0.5, H - comp * 0.4, -1.9), vec(x + (R() - 0.5) * 2.4, H - comp * 0.7, -1.3), vec(x + (R() - 0.5) * 2, H - comp, -1.5), 7)
		g:Tubo(pts, 0.13, tom(verde0, -0.1), { Lados = 4, Fecha = false })
		for k = 2, #pts do
			for _, s in { -1, 1 } do
				g:Lasca(pts[k], unit(vec(s * 0.8, -0.55, -0.2)), unit(vec(0, 0.2, -1)), 0.85, 0.62, 0.12, 0.1, verde0, verde1, true)
			end
		end
	end
end

function ESTILO.barro(o, L, H, aba, c0, c1, topo, franja)
	local R = o.R
	o:Alvenaria("Rock", Em(L / 2, 0, 0, 0, 180, 0), L, H - 0.6, c0, c1, { Fora = 1.05, Alt = { 2.5, 4.2 }, Larg = { 3.2, 7.4 }, Treme = 0.34, Folga = 0.1, Chanfro = 0.5, Varia = 0.09 })
	-- prateleiras: lajes que saltam da parede com capim em cima
	for i = 1, o:N(3, 1) do
		local w = 4 + R() * 4
		local x, y = (R() - 0.5) * (L - w - 1), H * (0.2 + 0.2 * i) + R()
		o:De("Rock"):Talha(Malha.Cantos(Em(x, y, -1.1), w, 1.5, 2.4, 0.4, R), 0.42, varia(tom(c0, 0.05), R(), R(), 0.08), { Sem = { ["Z+"] = true } })
		o:Capim("Grass", vec(x, y + 0.7, -1.4), w * 0.32, 1.3, 0.24, o:N(12, 4), franja, tom(topo, 0.25))
	end
	enfeitarRocha(o, L, H, c0, c1, franja, tom(topo, 0.2))
	franjaVerde(o, L, H, aba, franja, tom(topo, 0.24))
end

function ESTILO.coral(o, L, H, aba, c0, c1, topo, franja)
	local R = o.R
	o:Alvenaria("Limestone", Em(L / 2, 0, 0, 0, 180, 0), L, H - 0.6, c0, c1, { Fora = 1.2, Alt = { 2.8, 4.8 }, Larg = { 3, 6 }, Treme = 0.6, Folga = 0.06, Chanfro = 0.85, Varia = 0.1 })
	local cores = { "#FF9F3D", "#FFD84A", "#B066F0", "#35D9C4", "#FF5F86" }
	for i = 1, o:N(13, 5) do
		-- leques, tubos e cérebros grudados na pedra
		local x, y = (R() - 0.5) * (L - 3), 1.5 + R() * (H - 5)
		local c = cor(cores[i % 5 + 1])
		if i % 3 == 0 then
			o:De("Sandstone"):Bola(Em(x, y, -0.9), 1.3, 1.1, 1, function(a, b)
				return tom(c, 0.16 * sin(a * 16 + sin(b * 12) * 2))
			end, { U = o:N(14, 8), V = o:N(9, 5) })
		elseif i % 3 == 1 then
			for k = 1, 4 do
				local p = vec(x + (k - 2.5) * 0.8, y + (k % 2) * 0.5, -0.8)
				o:De("Sandstone"):Tubo({ p, p + vec((k - 2.5) * 0.1, 0.5, -0.9), p + vec((k - 2.5) * 0.2, 1.6 + (k % 3) * 0.5, -1.2) }, { 0.34, 0.4, 0.52 }, if k % 2 == 0 then c else tom(c, 0.16), { Lados = 7 })
				o:De("SmoothPlastic"):Bola(Em(p.x + (k - 2.5) * 0.2, p.y + 1.62 + (k % 3) * 0.5, p.z - 1.2), 0.36, 0.05, 0.36, tom(c, -0.6), { U = 7, V = 3, De = 0 })
			end
		else
			for k = -2, 2 do
				local d = unit(vec(k * 0.42, 1, -0.7))
				o:De("Sandstone"):Tubo({ vec(x, y, -0.6), vec(x, y, -0.6) + d * 1.5, vec(x, y, -0.6) + d * 2.6 + Y * 0.3 }, { 0.3, 0.22, 0.1 }, c, { Lados = 5 })
			end
		end
	end
	franjaVerde(o, L, H, aba, franja, tom(topo, 0.3))
end

function ESTILO.calcario(o, L, H, aba, c0, c1, topo, franja)
	local R = o.R
	o:Alvenaria("Limestone", Em(L / 2, 0, 0, 0, 180, 0), L, H - 0.6, c0, c1, { Fora = 0.9, Alt = { 3.6, 6.4 }, Larg = { 2.6, 5.2 }, Treme = 0.4, Folga = 0.08, Chanfro = 0.55, Varia = 0.05 })
	enfeitarRocha(o, L, H, c0, c1, franja, tom(topo, 0.2))
	franjaVerde(o, L, H, aba, franja, tom(topo, 0.24))
end

function ESTILO.pirata(o, L, H, aba, c0, c1, topo, franja)
	local R = o.R
	o:Alvenaria("Rock", Em(L / 2, 0, 0, 0, 180, 0), L, H - 0.6, c0, c1, { Fora = 1.4, Alt = { 2.4, 5.2 }, Larg = { 3, 8 }, Treme = 0.6, Folga = 0.08, Chanfro = 0.5, Varia = 0.12 })
	-- tábuas de naufrágio pregadas e correntes
	for i = 1, o:N(5, 2) do
		local x, y = (R() - 0.5) * (L - 8), 2 + R() * (H - 8)
		o:Tabua("WoodPlanks", Em(x, y, -1.5, 0, 180, 60 + R() * 60), 1.3, 6 + R() * 4, 0.4, cor("#8A5A36"), { Pregos = 0.7, Veios = 3, Treme = 0.16 })
	end
	enfeitarRocha(o, L, H, c0, c1, franja, topo)
	franjaVerde(o, L, H, aba, franja, tom(topo, 0.16))
end

-- colunas de prismas em pé (gelo, basalto, cristal), cada uma com sua altura e recuo
local function colunas(o, mat, L, H, c0, c1, op)
	local R = o.R
	local m = o:De(mat)
	local passo = op.Passo or 2.6
	local lados = op.Lados or 6
	for fila = 1, 2 do
		local n = floor(L / passo)
		for i = 0, n do
			local x = -L / 2 + (i + (fila - 1) * 0.5) * L / n
			if x <= L / 2 + 0.01 then
				local r = passo * (0.6 + R() * 0.16)
				local h = if fila == 1 then H - 0.3 else H * (0.24 + R() * 0.62)
				local z = if fila == 1 then 0.6 - R() * 0.7 else -0.9 - R() * 0.9
				local c = varia(mistura(c0, c1, R()), R(), R(), 0.08)
				local giro = R() * 0.5
				local incl = op.Inclina and (R() - 0.5) * op.Inclina or 0
				-- só as faces da frente aparecem
				for k = 0, lados - 1 do
					local a0, a1 = k / lados * 2 * pi + giro, (k + 1) / lados * 2 * pi + giro
					if cos((a0 + a1) / 2) < 0.35 then
						local s = tom(c, ((k * 5) % 7) / 7 * 0.34 - 0.2)
						local function P(a, y, rr)
							return vec(x + sin(a) * rr + incl * y, y, z + cos(a) * rr)
						end
						m:Quad(P(a0, 0, r * 1.06), P(a1, 0, r * 1.06), P(a1, h - r * 0.3, r), P(a0, h - r * 0.3, r), tom(s, -0.16), s)
						m:Quad(P(a0, h - r * 0.3, r), P(a1, h - r * 0.3, r), P(a1, h, r * 0.72), P(a0, h, r * 0.72), tom(s, 0.2))
						if fila == 2 or op.Topo then
							m:Tri(vec(x + incl * h, h + (op.Bico or 0) * r, z), P(a0, h, r * 0.72), P(a1, h, r * 0.72), tom(c, 0.3))
						end
						-- rachaduras na horizontal
						if o.Q >= 2 and op.Risca and R() < 0.6 then
							local y = h * (0.2 + R() * 0.6)
							m:Quad(P(a0, y, r * 1.05), P(a1, y, r * 1.05), P(a1, y + 0.18, r * 1.05), P(a0, y + 0.18, r * 1.05), tom(c, -0.4))
						end
					end
				end
			end
		end
	end
end

function ESTILO.gelo(o, L, H, aba, c0, c1, topo, franja)
	local R = o.R
	colunas(o, "Glacier", L, H, c0, c1, { Passo = o:N(2.9, 4.4), Lados = 5, Inclina = 0.05, Topo = true, Bico = 0.5 })
	for i = 1, o:N(6, 2) do
		local x = (R() - 0.5) * (L - 4)
		o:De("Ice"):Cristal(vec(x, R() * H * 0.4, -1.2), unit(vec((R() - 0.5) * 0.9, 1, -0.7)), 0.7 + R() * 0.5, 4 + R() * 4, tom(c1, 0.1), 6, R)
	end
	franjaNeve(o, L, H, aba, cor("#B8DDF4"), topo)
end

function ESTILO.basalto(o, L, H, aba, c0, c1, topo, franja)
	local R = o.R
	-- a luz da lava vaza entre as colunas
	o:De("Neon"):Quad(vec(L / 2, 0, -0.15), vec(-L / 2, 0, -0.15), vec(-L / 2, H * 0.94, -0.15), vec(L / 2, H * 0.94, -0.15), franja)
	colunas(o, "Basalt", L, H, tom(c0, 0.06), c1, { Passo = o:N(2.8, 4.2), Lados = 6, Topo = true, Risca = true })
	local n = o:De("Neon")
	for i = 1, o:N(6, 2) do
		-- veios de lava descendo
		local x = (R() - 0.5) * (L - 3)
		local pts = {}
		local y = H - 1
		local px = x
		while y > H * 0.1 do
			table.insert(pts, vec(px, y, -2.1 - R() * 0.3))
			y -= 1.4 + R() * 1.4
			px += (R() - 0.5) * 1.5
		end
		if #pts > 2 then
			n:Tubo(pts, function(t)
				return 0.34 - 0.26 * t
			end, if i % 2 == 0 then franja else tom(franja, 0.4), { Lados = 4 })
		end
	end
	franjaLava(o, L, H, aba, franja)
end

function ESTILO.abismo(o, L, H, aba, c0, c1, topo, franja)
	local R = o.R
	colunas(o, "Slate", L, H, c0, c1, { Passo = o:N(3.4, 5), Lados = 5, Inclina = 0.12, Topo = true, Bico = 1.1 })
	local n = o:De("Neon")
	for i = 1, o:N(16, 6) do
		-- anêmonas e pontos de luz
		local x, y = (R() - 0.5) * (L - 2), 1 + R() * (H - 4)
		local c = if i % 3 == 0 then cor("#5CF0FF") elseif i % 3 == 1 then cor("#FF5CF0") else franja
		local r = 0.14 + R() * 0.22
		n:Bola(Em(x, y, -2.2), r, r, r, c, { U = 6, V = 4 })
	end
	for i = 1, o:N(7, 3) do
		local x, y = (R() - 0.5) * (L - 4), R() * H * 0.7
		local c = if i % 2 == 0 then cor("#B388FF") else cor("#5CF0FF")
		o:De("Glass0.2"):Cristal(vec(x, y, -1.4), unit(vec((R() - 0.5) * 1.2, 0.7, -0.9)), 0.5 + R() * 0.4, 3 + R() * 3, c, 6, R)
	end
	franjaVerde(o, L, H, aba, topo, tom(franja, 0.2), "Fabric")
end

function ESTILO.atlantida(o, L, H, aba, c0, c1, topo, franja)
	local R = o.R
	o:Alvenaria("Marble", Em(L / 2, 0, 0, 0, 180, 0), L, H - 4.4, c0, c1, { Fora = 0.42, Alt = { 3.2, 3.6 }, Larg = { 5, 7 }, Treme = 0.07, Folga = 0.12, Chanfro = 0.34, Varia = 0.05 })
	-- cornija com faixa dourada em grega
	local ouro = cor("#FFCB3D")
	local mm, g = o:De("Marble"), o:De("Metal")
	mm:Caixa(Em(0, H - 3.9, -0.9), L, 1, 1.9, c0, 0.2)
	mm:Caixa(Em(0, H - 0.9, -1), L, 1.2, 2.2, tom(c0, 0.1), 0.2)
	g:Caixa(Em(0, H - 2.4, -0.4), L, 1.9, 0.8, tom(ouro, -0.12), 0)
	local n = floor(L / 3)
	for i = 0, n - 1 do
		local x = -L / 2 + (i + 0.5) * L / n
		local e = 0.24
		for _, b in { { -1, 0, e, 1.5 }, { 0, 0.63, 2.2, e }, { 0.95, 0.12, e, 1.2 }, { 0.32, -0.36, 1.2, e }, { -0.2, 0, e, 0.9 } } do
			g:Caixa(Em(x + b[1], H - 2.4 + b[2], -0.9), b[3], b[4], 0.34, ouro, 0.05)
		end
	end
	-- meia-coluna e nicho
	for _, x in { -L * 0.3, L * 0.3 } do
		mm:Torno(Em(x, 0, -0.4), { { 1.9, 0 }, { 1.9, 1 }, { 1.45, 1.4 }, { 1.3, H * 0.4 }, { 1.12, H - 5.6 }, { 1.7, H - 4.9 }, { 1.7, H - 4.3 } }, o:N(20, 10), function(_, a)
			return tom(c0, if floor(a * 20 + 0.5) % 2 == 0 then 0.12 else -0.14)
		end, {
			Treme = function(i, j)
				return if i >= 3 and i <= 5 then (if j % 2 == 0 then 1 else 0.9) else 1
			end,
		})
	end
	franjaVerde(o, L, H, aba, franja, tom(topo, 0.3))
end

function ESTILO.cosmico(o, L, H, aba, c0, c1, topo, franja)
	local R = o.R
	colunas(o, "Slate", L, H, c0, c1, { Passo = o:N(3, 4.6), Lados = 6, Inclina = 0.08, Topo = true, Bico = 1.3 })
	local n = o:De("Neon")
	for i = 1, o:N(12, 5) do
		local c = ({ "#FFFFFF", "#7AF0FF", "#FF9DE8", "#FFE66D" })[i % 4 + 1]
		local s = 0.3 + R() * 0.4
		n:Recorte(Em((R() - 0.5) * (L - 2), 2 + R() * (H - 5), -2.3, 0, 180, R() * 70), Malha.Estrela(4, s, s * 0.32), 0.1, cor(c), { SemFundo = true })
	end
	for i = 1, o:N(7, 3) do
		local c = ({ "#FF7AE8", "#7A8CFF", "#5CF0FF" })[i % 3 + 1]
		o:De("Glass0.2"):Cristal(vec((R() - 0.5) * (L - 4), R() * H * 0.7, -1.3), unit(vec((R() - 0.5) * 1.2, 0.8, -0.9)), 0.6 + R() * 0.4, 3.4 + R() * 3.4, cor(c), 6, R)
	end
	franjaVerde(o, L, H, aba, franja, tom(topo, 0.35), "Foil")
end

-- de muito longe: só o relevo em facetas e a franja em dentes, umas cem faces por módulo
local EM_PE = { gelo = true, basalto = true, abismo = true, cosmico = true }
local function deLonge(o, estilo, L, H, aba, c0, c1, topo, franja)
	local R = o.R
	local m = o:De("SmoothPlastic")
	local pe = EM_PE[estilo]
	local nx, ny = if pe then 12 else 6, if pe then 2 else max(2, floor(H / 8 + 0.5))
	local g = {}
	for j = 0, ny do
		g[j] = {}
		for i = 0, nx do
			local ponta = i == 0 or i == nx
			local x = -L / 2 + i / nx * L + (if ponta then 0 else (R() - 0.5) * L / nx * 0.5)
			local y = j / ny * (H - 0.5) + (if j == 0 or j == ny then 0 else (R() - 0.5) * H / ny * 0.5)
			g[j][i] = vec(x, y, if ponta then -0.8 elseif pe then -0.2 - (i % 2) * 1.5 else -0.2 - R() * 1.5)
		end
	end
	for j = 0, ny - 1 do
		for i = 0, nx - 1 do
			local a, b, c, d = g[j][i + 1], g[j][i], g[j + 1][i], g[j + 1][i + 1]
			local k = mistura(c0, c1, if (i + j) % 2 == 0 then 0.15 else 0.8)
			m:Tri(a, b, c, varia(k, R(), R(), 0.1))
			m:Tri(a, c, d, varia(k, R(), R(), 0.1))
		end
	end
	local f = o:De(if estilo == "basalto" then "Neon" elseif estilo == "gelo" then "Snow" else "Grass")
	local n = 10
	for i = 0, n - 1 do
		local x0, x1 = -L / 2 + i / n * L, -L / 2 + (i + 1) / n * L
		local z = -aba - 0.2
		local c = varia(if estilo == "gelo" then topo else mistura(franja, topo, R() * 0.6), R(), R(), 0.08)
		if estilo == "basalto" then
			c = franja
		end
		f:Quad(vec(x1, H - 1, z), vec(x0, H - 1, z), vec(x0, H + 0.4, z + 0.2), vec(x1, H + 0.4, z + 0.2), c)
		f:Tri(vec(x1, H - 1, z), vec((x0 + x1) / 2 + R() - 0.5, H - 2 - R() * 3.6, z + 0.3), vec(x0, H - 1, z), c)
	end
end

function T.parede(o)
	local p = o.P
	local L, H = tonumber(p[1]) :: number, tonumber(p[2]) :: number
	if o.Q == 0 then
		return deLonge(o, p[3] or "barro", L, H, tonumber(p[4] or "1.3"), o:Cor(1, "#CC8E52"), o:Cor(2, "#BD7E43"), o:Cor(3, "#5FCB35"), o:Cor(4, "#4DB429"))
	end
	ESTILO[p[3] or "barro"](o, L, H, tonumber(p[4] or "1.3"), o:Cor(1, "#CC8E52"), o:Cor(2, "#BD7E43"), o:Cor(3, "#5FCB35"), o:Cor(4, "#4DB429"))
end

return T
