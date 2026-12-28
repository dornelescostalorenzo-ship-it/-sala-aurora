-- Carrega os módulos de src/compartilhado direto no Lune, sem Roblox. Serve para modelar e medir fora do Studio.
local fs = require("@lune/fs")
local luau = require("@lune/luau")
local roblox = require("@lune/roblox")

local RAIZ = "src/compartilhado"
local nos, carregados, pastas, fontes = {}, {}, {}, {}

local function varrer(c)
	pastas[c] = true
	for _, n in fs.readDir(c) do
		local f = c .. "/" .. n
		if fs.isDir(f) then
			varrer(f)
		elseif string.sub(n, -5) == ".luau" then
			fontes[f] = fs.readFile(f)
		end
	end
end
varrer(RAIZ)

local function no(caminho: string)
	if nos[caminho] then
		return nos[caminho]
	end
	local n = setmetatable({ _caminho = caminho }, {
		__index = function(_, k)
			if k == "Parent" then
				return no((string.gsub(caminho, "/[^/]+$", "")))
			end
			local c = caminho .. "/" .. k
			assert(pastas[c] or fontes[c .. ".luau"], "não existe: " .. c)
			return no(c)
		end,
	})
	nos[caminho] = n
	return n
end

local function exigir(n)
	local c = n._caminho
	if carregados[c] then
		return carregados[c].v
	end
	local arq = if pastas[c] then c .. "/init.luau" else c .. ".luau"
	local env = setmetatable({ script = n, require = exigir, vector = vector, Vector3 = roblox.Vector3, CFrame = roblox.CFrame, Color3 = roblox.Color3, Enum = roblox.Enum }, { __index = getfenv(1) })
	local f = luau.load(luau.compile(fontes[arq], { optimizationLevel = 2, debugLevel = 1 }), { debugName = arq, environment = env, injectGlobals = true, codegenEnabled = true })
	local v = f()
	carregados[c] = { v = v }
	return v
end

return { Raiz = no(RAIZ), Exigir = exigir }
