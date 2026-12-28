--!nonstrict
--[[
	Constrói a fazenda, a praia e as nove áreas do oceano e salva em mapa/Mapa.rbxm.
	Só precisa rodar de novo se você quiser mudar o desenho do mapa:
	    lune run ferramentas/construir_mapa.luau
	Cada parte do mapa tem o seu arquivo na pasta ferramentas/mapa.
]]
local fs = require("@lune/fs")
local roblox = require("@lune/roblox")
local P = require("./mapa/pecas")

local DADOS = {
	Agua = -2, -- igual a Config.NivelAgua
	Linha = 2, -- igual a Config.LinhaVermelhaZ
	ZS = { 90, 160, 230, 300 }, -- centro de cada par de bases
}

local Mapa = roblox.Instance.new("Folder")
Mapa.Name = "Mapa"
P.dentro(Mapa, function()
	for _, parte in { "terreno", "praia", "bases", "oceano" } do
		local antes = P.Total
		local construir = if parte == "terreno" then require("./mapa/terreno") elseif parte == "praia" then require("./mapa/praia") elseif parte == "bases" then require("./mapa/bases") else require("./mapa/oceano")
		construir(DADOS)
		print(parte, P.Total - antes, "peças")
	end
end)

fs.writeFile("mapa/Mapa.rbxm", roblox.serializeModel({ Mapa }))
print("mapa salvo:", P.Total, "peças")
