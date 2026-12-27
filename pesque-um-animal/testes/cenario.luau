--[[
	Confere o cenário de malha: lê as marcas do mapa salvo, modela cada molde nos dois detalhes e soma tudo.
	Falha se algum tipo não existir, se um vértice sair inválido ou se uma malha passar do limite do Roblox.
	  lune run testes/cenario.luau [tipo]     (com um tipo, lista só os moldes dele)
]]
local fs = require("@lune/fs")
local roblox = require("@lune/roblox")
local C = require("../ferramentas/carregar")
local Cenario = C.Exigir(C.Raiz.Cenario)
local so = require("@lune/process").args[1]

local mapa = roblox.deserializeModel(fs.readFile("mapa/Mapa.rbxm"))[1]
local moldes, copias, erros = {}, 0, 0
local grupos, porArea = 0, {}
for _, d in mapa:GetDescendants() do
	local cen = d:GetAttribute("Cen")
	if cen then
		grupos += 1
		local area = d
		while area.Parent and area.Parent ~= mapa do
			area = area.Parent
		end
		for linha in string.gmatch(cen, "[^\n]+") do
			local f = string.split(linha, ";")
			local chave = table.concat({ f[1], f[2], f[3], f[4], f[6] }, ";")
			local m = moldes[chave]
			if not m then
				m = { Tipo = f[1], V = tonumber(f[2]), C = if f[3] == "" then {} else string.split(f[3], "|"), P = if f[4] == "" then {} else string.split(f[4], ","), Longe = f[6] == "1", N = 0, Areas = {} }
				moldes[chave] = m
			end
			m.N += 1
			m.Areas[area.Name] = (m.Areas[area.Name] or 0) + 1
			copias += 1
			assert(#string.split(f[8], ",") == 12, "posição incompleta em " .. linha)
		end
	end
end

local tipos = {}
local soma = { 0, 0 } -- triângulos em cena: celular (Q1) e PC (Q2)
local pecas = { 0, 0 }
local criar = { 0, 0 }
local nm = 0
local tempo = { 0, 0 }
for chave, m in moldes do
	nm += 1
	for q = 1, 2 do
		if q == 1 or not m.Longe then
			local t0 = os.clock()
			local ok, r = pcall(Cenario.Modelar, m.Tipo, m.V, q, m.C, m.P)
			local dt = os.clock() - t0
			if not ok then
				erros += 1
				print("ERRO " .. chave .. " Q" .. q .. ": " .. tostring(r))
				continue
			end
			local tri, np = 0, 0
			for nome, malha in r do
				if malha.nT > 0 then
					tri += malha.nT
					np += math.ceil(malha.nT / 19000)
					for i = 1, malha.nP or #malha.P do
						local p = malha.P[i]
						if p and (p ~= p or vector.magnitude(p) > 1e4) then
							erros += 1
							print("VÉRTICE INVÁLIDO em " .. chave .. " / " .. nome)
							break
						end
					end
				end
			end
			for k = q, if m.Longe then 2 else q do
				soma[k] += tri * m.N
				pecas[k] += np * m.N
				criar[k] += tri
				tempo[k] += dt
				local t = tipos[m.Tipo] or { N = 0, Moldes = 0, Tri = { 0, 0 }, Criar = { 0, 0 }, Pecas = { 0, 0 } }
				tipos[m.Tipo] = t
				t.Tri[k] += tri * m.N
				t.Criar[k] += tri
				t.Pecas[k] += np * m.N
				if k == 1 then
					t.N += m.N
					t.Moldes += 1
				end
				for a, n in m.Areas do
					porArea[a] = porArea[a] or { 0, 0, 0, 0 }
					porArea[a][k] += tri * n
					porArea[a][k + 2] += np * n
				end
			end
			if so == m.Tipo then
				print(string.format("  Q%d %6d tri %2d peças x%d  %s", q, tri, np, m.N, chave))
			end
		end
	end
end
local ordem = {}
for tipo, t in tipos do
	table.insert(ordem, { tipo, t })
end
table.sort(ordem, function(a, b)
	return a[2].Tri[2] > b[2].Tri[2]
end)
if not so then
	print(string.format("%-15s %6s %6s | %9s %9s %6s | %9s %9s %6s", "tipo", "cópias", "moldes", "cena PC", "criar PC", "peças", "cena cel", "criar cel", "peças"))
	for _, x in ordem do
		local t = x[2]
		print(string.format("%-15s %6d %6d | %9d %9d %6d | %9d %9d %6d", x[1], t.N, t.Moldes, t.Tri[2], t.Criar[2], t.Pecas[2], t.Tri[1], t.Criar[1], t.Pecas[1]))
	end
	for a, n in porArea do
		print(string.format("  %-10s PC %9d tri %5d peças   celular %9d tri %5d peças", a, n[2], n[4], n[1], n[3]))
	end
end
print(string.format("%d grupos, %d cópias, %d moldes, %d erros", grupos, copias, nm, erros))
print(string.format("PC: %d tri em cena, %d peças, %d tri a criar, %.1f s no Lune", soma[2], pecas[2], criar[2], tempo[2]))
print(string.format("celular: %d tri em cena, %d peças, %d tri a criar, %.1f s no Lune", soma[1], pecas[1], criar[1], tempo[1]))
if erros > 0 then
	error(erros .. " erros no cenário")
end
