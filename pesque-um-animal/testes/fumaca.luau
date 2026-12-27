--!nonstrict
-- Teste de fumaça: abre o jogo com o cliente de verdade e mostra os erros.
local fs = require("@lune/fs")
local process = require("@lune/process")
local Sim = require("./simulador")
local sim = Sim.novo({ MostrarErros = true, CriadorId = 77, Adiado = process.args[2] ~= "imediato" })
sim:carregarPlace(fs.readFile(process.args[1]))
sim:iniciar()
local t0 = os.clock()
local jog, cli = sim:entrar("Ana", 77, { Tela = roblox and nil })
sim:avancar(6)
print("tempo real", os.clock() - t0, "erros", #sim.Erros)
for a, n in sim.Avisos do
	print("aviso", n, a)
end
for _, a in sim.AvisosDoJogo do
	print("jogo", a)
end
local function arvore(i, prof, max)
	if prof > max then return end
	for _, f in i:GetChildren() do
		print(string.rep("  ", prof) .. f.Name .. " (" .. f.ClassName .. ")")
		arvore(f, prof + 1, max)
	end
end
arvore(cli.JogadorLocal, 0, 3)
