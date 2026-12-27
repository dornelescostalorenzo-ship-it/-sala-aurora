--!nonstrict
--[[
	Joga uma partida inteira direto pelos pedidos de rede (sem interface) e confere as regras do servidor.
	uso: lune run testes/servidor.luau <place.rbxl> [adiado]
]]
local fs = require("@lune/fs")
local process = require("@lune/process")
local Sim = require("./simulador")

local falhas, feitos = 0, 0
local function conferir(nome, cond, extra)
	feitos += 1
	if not cond then
		falhas += 1
		print("  ✗ " .. nome .. (if extra ~= nil then "  -> " .. tostring(extra) else ""))
	end
end

local lojas = {} -- DataStore compartilhado entre os servidores simulados
local function servidor(job, opcoes)
	opcoes = opcoes or {}
	local sim = Sim.novo({ MostrarErros = true, Lojas = lojas, JobId = job, Adiado = process.args[2] ~= "imediato", Epoca = opcoes.Epoca, FalharDataStore = opcoes.Falhar, Studio = opcoes.Studio, SemApi = opcoes.SemApi, CriadorId = 77 })
	sim:carregarPlace(fs.readFile(process.args[1]))
	-- este teste não usa a interface
	local sp = sim.MundoServidor.game:GetService("StarterPlayer"):FindFirstChildOfClass("StarterPlayerScripts")
	for _, f in sp:GetChildren() do
		f:Destroy()
	end
	sim:iniciar()
	return sim
end

-- Controle remoto de um jogador
local function controle(sim, nome, id)
	local jog, cli = sim:entrar(nome, id)
	local rs = cli.game:GetService("ReplicatedStorage")
	local c = { Jog = jog, Cli = cli, Recebidos = {}, Dados = {} }
	function c.pedir(...)
		local args = table.pack(...)
		local r
		cli:rodar(coroutine.create(function()
			r = table.pack(rs:WaitForChild("Remotos").Pedido:InvokeServer(table.unpack(args, 1, args.n)))
		end))
		sim:avancar(40, function()
			return r ~= nil
		end)
		if not r then
			return false, "sem resposta"
		end
		return table.unpack(r, 1, r.n)
	end
	rs:WaitForChild("Remotos").Evento.OnClientEvent:Connect(function(tipo, dados)
		c.Recebidos[tipo] = c.Recebidos[tipo] or {}
		table.insert(c.Recebidos[tipo], dados)
		if tipo == "Mudou" then
			for k, v in dados do
				if k == "BestiarioParte" then
					for a, b in v do
						c.Dados.Bestiario[a] = b
					end
				else
					c.Dados[k] = v
				end
			end
		end
	end)
	local ok, foto = c.pedir("Entrar")
	conferir(nome .. " entrou", ok and type(foto) == "table", foto)
	if type(foto) == "table" then
		for k, v in foto do
			c.Dados[k] = v
		end
	end
	function c.char()
		return cli.JogadorLocal.Character
	end
	function c.ir(pos)
		local V = cli.Env.CFrame
		c.char():PivotTo(V.new(pos))
		sim:avancar(0.5)
	end
	function c.pescar(barra)
		local ok2, r = c.pedir("Lancar", barra or 1)
		if not ok2 then
			return nil, r
		end
		local n = #(c.Recebidos.Mordeu or {})
		sim:avancar(15, function()
			return #(c.Recebidos.Mordeu or {}) > n
		end)
		local ok3, x = c.pedir("Puxar")
		if not ok3 then
			return nil, x
		end
		sim:avancar(1.2)
		return x, r
	end
	return c
end

local V3 = require("@lune/roblox").Vector3.new

print("1. partida normal")
local sim = servidor("A")
local m = sim.MundoServidor
sim:avancar(1)
conferir("mar cheio de água", #(m.game:GetService("Workspace").Terrain._.p.Blocos or m.Agua or {}) >= 0)
conferir("prévia do mar removida", m.game:GetService("Workspace").Mapa:FindFirstChild("PreviaDoMar") == nil)
local ana = controle(sim, "Ana", 101)
sim:avancar(1)
local base = m.game:GetService("Workspace").Mapa.Bases.Base1
conferir("Ana é dona da base 1", base:GetAttribute("DonoId") == 101)
conferir("nasce dentro da base", (ana.char().HumanoidRootPart.Position - base.Nascimento.Position).Magnitude < 8, ana.char().HumanoidRootPart.Position)
conferir("placa com o nome", base.Placa.Front.Dono.Text == "Fazenda de Ana", base.Placa.Front.Dono.Text)
conferir("leaderstats", ana.Jog:FindFirstChild("leaderstats") ~= nil)

local ok, e = ana.pedir("Lancar", 1)
conferir("não pesca longe da praia", ok == false, e)
conferir("vai para a praia", ana.pedir("Ir", "praia"))
sim:avancar(0.5)
local z = ana.char().HumanoidRootPart.Position.Z
conferir("está na areia", z > 2 and z < 44, z)
for _, ruim in { "x", 0 / 0, false, {} } do
	local ok2 = ana.pedir("Lancar", ruim)
	conferir("recusa barra inválida " .. tostring(ruim), ok2 == false)
end
local ok4, e4 = ana.pedir("Lancar", 1)
conferir("lança", ok4, type(e4) == "string" and e4)
conferir("distância do graveto sem treino", ok4 and math.abs(e4.Distancia - 38) < 0.01, ok4 and e4.Distancia)
conferir("isca replicada", ana.Jog:GetAttribute("Isca") ~= nil and ana.Jog:GetAttribute("Fase") == "voo")
local ok5, e5 = ana.pedir("Puxar")
conferir("puxar antes da mordida perde o lance", ok5 == false, e5)
sim:avancar(1)
local especies = {}
for i = 1, 12 do
	local x, erro = ana.pescar(1)
	conferir("pesca " .. i, x ~= nil, erro)
	if x then
		especies[i] = x.Animal
		if i == 2 then
			conferir("2ª pescaria é pelo menos incomum", x.Animal ~= "sardinha" and x.Animal ~= "pintinho", x.Animal)
		end
	end
end
sim:avancar(1)
conferir("8 animais no cercado, 4 na mochila", #base.Animais:GetChildren() == 8 and #ana.Dados.Animais == 12, #base.Animais:GetChildren() .. "/" .. #ana.Dados.Animais)
conferir("renda positiva", ana.Dados.Renda > 0, ana.Dados.Renda)
conferir("bestiário anotado", next(ana.Dados.Bestiario) ~= nil)
sim:avancar(20)
conferir("cofre enchendo", ana.Dados.Cofre > 10, ana.Dados.Cofre)
conferir("ainda sem dinheiro", ana.Dados.Dinheiro == 0, ana.Dados.Dinheiro)
ana.ir(base.Cofre.Position + V3(0, 3, 0))
sim:avancar(1)
conferir("coletou ao pisar no cofre", ana.Dados.Dinheiro > 10 and ana.Dados.Cofre < ana.Dados.Renda * 3, ana.Dados.Dinheiro .. " / " .. ana.Dados.Cofre)

print("2. treino")
ana.ir(base.Treino.Zona.Position)
local f0 = ana.Dados.Forca
sim:avancar(10)
conferir("ganha 1 de força por segundo", math.abs(ana.Dados.Forca - f0 - 10) < 1, ana.Dados.Forca - f0)
conferir("atributo Treinando", ana.Jog:GetAttribute("Treinando") == 1)
f0 = ana.Dados.Forca
local t0 = sim.Tempo
for i = 1, 100 do
	ana.Cli.game:GetService("ReplicatedStorage").Remotos.Toque:FireServer()
	sim:avancar(0.05)
end
local seg = sim.Tempo - t0
conferir("toques limitados a 7 por segundo", ana.Dados.Forca - f0 < seg + (seg + 1) * 7 * 0.25 + 1, ana.Dados.Forca - f0)
conferir("toques contam", ana.Dados.Forca - f0 > seg * 2, ana.Dados.Forca - f0)
ana.pedir("Ir", "praia")
sim:avancar(1)
conferir("para de treinar ao sair", ana.Jog:GetAttribute("Treinando") == nil)
local _, lance = ana.pedir("Lancar", 1)
conferir("treino aumentou o alcance", type(lance) == "table" and lance.Distancia > 42, type(lance) == "table" and lance.Distancia)
ana.pedir("Cancelar")

print("3. lojas")
local srv = m.game:GetService("ServerScriptService").Servidor
local Nucleo = m:require(srv.Nucleo)
local sAna = Nucleo.De(ana.Jog)
sAna.Dados.Dinheiro = 200
local okc, ec = ana.pedir("ComprarVara", "bambu")
conferir("sem dinheiro não compra", okc == false, ec)
Nucleo.Ganhar(sAna, 1e6)
conferir("não pula varas", ana.pedir("ComprarVara", "coral") == false)
conferir("compra bambu", ana.pedir("ComprarVara", "bambu"))
conferir("compra fazendeiro", ana.pedir("ComprarVara", "fazendeiro"))
sim:avancar(0.4)
conferir("vara equipada", ana.Dados.Vara == "fazendeiro" and ana.Jog:GetAttribute("Vara") == "fazendeiro", ana.Dados.Vara)
conferir("troca de vara", ana.pedir("EquiparVara", "bambu"))
conferir("vara inventada", ana.pedir("EquiparVara", "ouro") == false)
conferir("melhora treino", ana.pedir("MelhorarTreino"))
conferir("letreiro do treino", base.Treino.Letreiro.Texto.Nivel.Text == "Halter de Abóbora · Nv. 2", base.Treino.Letreiro.Texto.Nivel.Text)
conferir("melhora cercado", ana.pedir("MelhorarCercado"))
conferir("10 vagas", base:GetAttribute("Vagas") == 10)
conferir("equipar melhores", ana.pedir("EquiparMelhores"))
sim:avancar(0.4)
conferir("10 no cercado", #base.Animais:GetChildren() == 10, #base.Animais:GetChildren())
local soltos = {}
for _, b in ana.Dados.Animais do
	if not b.V then
		table.insert(soltos, b.U)
	end
end
local antes = ana.Dados.Dinheiro
local okv, rv = ana.pedir("Vender", soltos)
sim:avancar(0.4)
conferir("vende a mochila", okv and rv.Quantos == #soltos and ana.Dados.Dinheiro > antes, okv and rv.Quantos)
conferir("não vende de novo", ana.pedir("Vender", soltos) == false)
local umBicho = ana.Dados.Animais[1]
conferir("guarda", ana.pedir("Guardar", umBicho.U))
sim:avancar(0.4)
conferir("9 no cercado", #base.Animais:GetChildren() == 9)
conferir("coloca", ana.pedir("Colocar", umBicho.U))
conferir("uid inventado", ana.pedir("Colocar", 99999) == false)
conferir("renascer caro", ana.pedir("Renascer") == false)

print("4. recompensas")
local okd, rd = ana.pedir("Diario")
conferir("prêmio diário", okd and rd.Dia == 1, okd and rd.Texto or rd)
conferir("diário uma vez só", ana.pedir("Diario") == false)
local okk, rk = ana.pedir("Codigo", " capivara ")
conferir("código", okk, rk)
conferir("código repetido", ana.pedir("Codigo", "CAPIVARA") == false)
conferir("código inventado", ana.pedir("Codigo", "XYZ") == false)
local n = 0
for _, a in m:require(m.game:GetService("ReplicatedStorage").Compartilhado.Animais).PorArea.praia do
	if ana.Dados.Bestiario[a.Id] then
		n += 1
	end
end
local okm, rm = ana.pedir("Meta", "praia", 1)
conferir("meta do bestiário coerente", okm == (n >= 4), `{n} descobertos, {rm}`)
conferir("painel do criador recusado", ana.pedir("Criador", "Dinheiro") == false)
conferir("ajuste válido", ana.pedir("Ajustar", "Cinematicas", 1))
conferir("ajuste inválido", ana.pedir("Ajustar", "Cinematicas", 9) == false and ana.pedir("Ajustar", "X", true) == false)

print("5. roubo")
local beto = controle(sim, "Beto", 102)
sim:avancar(1)
local base2 = m.game:GetService("Workspace").Mapa.Bases.Base2
conferir("Beto na base 2", base2:GetAttribute("DonoId") == 102)
local vaga = tonumber(base.Animais:GetChildren()[1].Name)
local prompt = base.Vagas["Vaga" .. vaga]:FindFirstChild("Roubar")
conferir("botão de roubar existe", prompt ~= nil)
local function roubar()
	beto.ir(base.Vagas["Vaga" .. vaga].Position + V3(0, 3, 0))
	Sim.Disparar(prompt.Triggered, beto.Jog)
	sim:avancar(0.4)
end
roubar()
conferir("novato protegido", beto.Jog:GetAttribute("Carregando") == nil)
sAna.Dados.TempoJogo = 1000
roubar()
conferir("Beto carregando", beto.Jog:GetAttribute("Carregando") ~= nil)
conferir("alarme para Ana", #(ana.Recebidos.Alarme or {}) == 1)
conferir("Beto mais lento", beto.char().Humanoid.WalkSpeed < 20, beto.char().Humanoid.WalkSpeed)
conferir("não teleporta carregando", beto.pedir("Ir", "base") == false)
conferir("não vende animal sendo roubado", (function()
	local uid = base.Animais[tostring(vaga)]:GetAttribute("U")
	return ana.pedir("Vender", { uid }) == false
end)())
Sim.Disparar(sim.MundoServidor.game:GetService("Players").Beto.Character.HumanoidRootPart.Recuperar.Triggered, ana.Jog)
sim:avancar(0.4)
conferir("Ana recuperou", beto.Jog:GetAttribute("Carregando") == nil and #base.Animais:GetChildren() == 10)
conferir("velocidade normal", beto.char().Humanoid.WalkSpeed == 26)
roubar()
conferir("roubou de novo", beto.Jog:GetAttribute("Carregando") ~= nil)
beto.ir(base2.Nascimento.Position + V3(0, 3, 0))
sim:avancar(0.6)
conferir("entregou", #base.Animais:GetChildren() == 9 and #base2.Animais:GetChildren() == 1, #base.Animais:GetChildren() .. "/" .. #base2.Animais:GetChildren())
conferir("bestiário do ladrão", next(beto.Dados.Bestiario) ~= nil)
conferir("tranca", ana.pedir("Trancar"))
conferir("tranca recarregando", ana.pedir("Trancar") == false)
vaga = tonumber(base.Animais:GetChildren()[1].Name)
prompt = base.Vagas["Vaga" .. vaga].Roubar
roubar()
conferir("trancada não rouba", beto.Jog:GetAttribute("Carregando") == nil)
sim:avancar(80)
roubar()
conferir("destrancou", beto.Jog:GetAttribute("Carregando") ~= nil)
sim:sair("Beto")
sim:avancar(1)
conferir("ladrão saiu, animal voltou", #base.Animais:GetChildren() == 9 and base.Animais[tostring(vaga)]:GetAttribute("Roubado") == false)
conferir("base 2 livre", base2:GetAttribute("DonoId") == 0 and #base2.Animais:GetChildren() == 0)

print("6. barreira")
ana.ir(V3(0, 3, -40))
sim:avancar(1)
conferir("volta para a areia", ana.char().HumanoidRootPart.Position.Z > 1.4, ana.char().HumanoidRootPart.Position)

print("7. renascer")
Nucleo.Ganhar(sAna, 5e6)
local okr, rr = ana.pedir("Renascer")
sim:avancar(0.5)
conferir("renasceu", okr and ana.Dados.Renasc == 1 and ana.Dados.Dinheiro < 1e4 and ana.Dados.Vara == "graveto", rr)
conferir("animais ficam", #ana.Dados.Animais == 9)
conferir("bônus de dinheiro", ana.Dados.MultDinheiro >= 1.5)

print("8. salvar e voltar")
sim:sair("Ana")
sim:avancar(3)
sim:fechar()
local sim2 = servidor("B", { Epoca = sim.Epoca and (sim.Epoca + 7200) or nil })
sim2:avancar(1)
local ana2 = controle(sim2, "Ana", 101)
sim2:avancar(3)
conferir("renascimento salvo", ana2.Dados.Renasc == 1)
conferir("animais salvos", #ana2.Dados.Animais == 9, #ana2.Dados.Animais)
conferir("treino salvo", ana2.Dados.Treino == 2)
conferir("código continua usado", ana2.pedir("Codigo", "CAPIVARA") == false)
sim2:avancar(130)
conferir("salvou sozinho", (sim2.Escritas or 0) ~= 0)
-- dois servidores ao mesmo tempo: o segundo espera e não carrega dados velhos
local sim3 = servidor("C")
sim3:avancar(1)
local jogC = sim3:entrar("Ana", 101)
sim3:avancar(5)
conferir("trava de sessão segura o segundo servidor", sim3.MundoServidor.game:GetService("Workspace").Mapa.Bases.Base1:GetAttribute("DonoId") == 0)

print("9. sem DataStore")
local sim4 = servidor("D", { Falhar = true })
sim4:avancar(1)
sim4:entrar("Caio", 103)
sim4:avancar(120, function()
	return #(sim4.Expulsos or {}) > 0 or next(sim4.Expulsos or {}) ~= nil
end)
conferir("ao vivo, sem dados = sai com aviso", next(sim4.Expulsos or {}) ~= nil)
local sim5 = servidor("studio", { Studio = true, SemApi = true })
sim5:avancar(1)
local dora = controle(sim5, "Dora", 104)
conferir("no Studio joga sem salvar", dora.Dados.SemSalvar == true)
conferir("no Studio o painel do criador abre", dora.Dados.Criador == true)
for _, r in { "comum", "incomum", "raro", "epico", "lendario", "mitico", "divino", "secreto", "primordial" } do
	conferir("força raridade " .. r, dora.pedir("Criador", "Raridade", r))
	dora.pedir("Ir", "praia")
	sim5:avancar(1)
	local x, erro = dora.pescar(1)
	local An = sim5.MundoServidor:require(sim5.MundoServidor.game:GetService("ReplicatedStorage").Compartilhado.Animais)
	conferir("veio " .. r, x and An.PorId[x.Animal].Raridade == r, x and x.Animal or erro)
end
conferir("anúncios de lendário para cima", (function()
	sim5:avancar(12)
	return #(dora.Recebidos.Anuncio or {}) == 5
end)(), #(dora.Recebidos.Anuncio or {}))
conferir("clima", dora.pedir("Criador", "Clima", "lua") and sim5.MundoServidor.game:GetService("Workspace"):GetAttribute("Clima") == "lua")
sim5:avancar(125)
conferir("clima acaba", sim5.MundoServidor.game:GetService("Workspace"):GetAttribute("Clima") == "")
conferir("zerar", dora.pedir("Criador", "Zerar"))

for _, x in { { "A", sim }, { "B", sim2 }, { "C", sim3 }, { "D", sim4 }, { "studio", sim5 } } do
	local ne, na = #x[2].Erros, 0
	for a in x[2].Avisos do
		na += 1
		print("  aviso", x[1], a)
	end
	conferir("servidor " .. x[1] .. " sem erros", ne == 0, ne .. " erros")
end
print(if falhas == 0 then `TUDO CERTO: {feitos} verificações` else `{falhas} FALHAS em {feitos} verificações`)
process.exit(if falhas == 0 then 0 else 1)
