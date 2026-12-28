--!nonstrict
-- Recados na tela: avisos rápidos, faixa de área e anúncios de pescarias raras do servidor.
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local TextChatService = game:GetService("TextChatService")
local C = ReplicatedStorage:WaitForChild("Compartilhado")
local Animais = require(C.Animais)
local Formatar = require(C.Formatar)
local Mutacoes = require(C.Mutacoes)
local Raridades = require(C.Raridades)
local Kit = require(script.Parent.Kit)
local Sons = require(script.Parent.Sons)
local Vitrine = require(script.Parent.Vitrine)

local Avisos = {}
local Novo = Kit.Novo
local pilha: Frame
local ultimo, quando = "", 0

local CORES = { ok = Kit.Cor.Dinheiro, erro = Color3.fromRGB(255, 108, 136), info = Kit.Cor.Branco, sorte = Color3.fromRGB(255, 142, 226) }

function Avisos.Mostrar(texto: string, tipo: string?)
	if not pilha or texto == nil or texto == "" then
		return
	end
	local agora = os.clock()
	if texto == ultimo and agora - quando < 1.2 then
		return
	end
	ultimo, quando = texto, agora
	local antigos = pilha:GetChildren()
	local n = 0
	for _, a in antigos do
		if a:IsA("Frame") then
			n += 1
		end
	end
	if n >= 4 then
		for _, a in antigos do
			if a:IsA("Frame") then
				a:Destroy()
				break
			end
		end
	end
	-- letra grande com contorno grosso, direto sobre a cena
	local f = Novo("Frame", { Name = "Aviso", BackgroundTransparency = 1, Size = UDim2.new(1, 0, 0, 38), LayoutOrder = math.floor(agora * 10) % 1000000 })
	Kit.Texto({ Texto = texto, Max = 30, Esp = 3, Cor = CORES[tipo or "info"] or CORES.info, Pai = f })
	local e = Novo("UIScale", { Scale = 0.4, Parent = f })
	f.Parent = pilha
	Kit.Anima(e, 0.25, { Scale = 1 }, Enum.EasingStyle.Back)
	if tipo == "erro" then
		Sons.Tocar("erro")
	elseif tipo == "ok" then
		Sons.Tocar("ping", { Tom = 1.5, Vol = 0.7 })
	end
	task.delay(3 + #texto * 0.02, function()
		if f.Parent then
			Kit.Anima(e, 0.2, { Scale = 0.2 }, Enum.EasingStyle.Back, Enum.EasingDirection.In)
			task.wait(0.2)
			f:Destroy()
		end
	end)
end

-- ANÚNCIOS: um de cada vez --------------------------------------------------------------------
local filaAnuncios, tocando = {}, false
local function limpo(t: string): string
	return (string.gsub(string.gsub(string.gsub(t, "&", "&amp;"), "<", "&lt;"), ">", "&gt;"))
end

local function chat(texto: string)
	local canais = TextChatService:FindFirstChild("TextChannels")
	local geral = canais and canais:FindFirstChild("RBXGeneral")
	if geral then
		pcall(geral.DisplaySystemMessage, geral, texto)
	end
end

local function proximo()
	if tocando then
		return
	end
	tocando = true
	while #filaAnuncios > 0 do
		local d = table.remove(filaAnuncios, 1)
		local a = Animais.PorId[d.Animal]
		local r = Raridades.PorId[a.Raridade]
		local cor = Raridades.CorTexto(r.Id)
		local mut = d.Mutacao and Mutacoes.PorId[d.Mutacao]
		local clara = cor:Lerp(Color3.new(1, 1, 1), 0.2)
		local f = Kit.Painel({ Nome = "Anuncio", Acento = clara, Esp = 4, Luz = 1.2, Tam = UDim2.fromOffset(640, 90), Pos = UDim2.new(0.5, 0, 0, -120), Ancora = Vector2.new(0.5, 0), Canto = 20, Pai = Kit.Topo })
		Kit.Halo(f, clara, 104, UDim2.new(0, 62, 0.5, 0))
		Vitrine.Animal(a.Id, { Mutacao = d.Mutacao, Tam = UDim2.fromOffset(116, 116), Pos = UDim2.new(0, 4, 0.5, 0), Ancora = Vector2.new(0, 0.5), Pai = f })
		Kit.Texto({ Texto = `{d.Nome} pescou: {a.Nome}`, Max = 29, Esp = 2.5, Alinhar = "Esq", Tam = UDim2.new(1, if mut then -204 else -146, 0.44, 0), Pos = UDim2.new(0, 126, 0.08, 0), Pai = f })
		Kit.Texto({ Texto = `{Formatar.Maiusculas(r.Nome)}{if mut then " " .. Formatar.Maiusculas(mut.Nome) else ""} · {Formatar.Chance(a.Chance)}`, Cor = clara, Max = 27, Esp = 2.5, Alinhar = "Esq", Tam = UDim2.new(1, if mut then -204 else -146, 0.38, 0), Pos = UDim2.new(0, 126, 0.52, 0), Pai = f })
		if mut then
			Kit.Icone(mut.Icone, { Tam = UDim2.fromOffset(72, 72), Pos = UDim2.new(1, -8, 0.5, 0), Ancora = Vector2.new(1, 0.5), Pai = f })
		end
		Kit.Anima(f, 0.45, { Position = UDim2.new(0.5, 0, 0, 14) }, Enum.EasingStyle.Back)
		Sons.Acorde({ 0, 7, 12 }, 0.09, 0.6)
		chat(`<font color="#{cor:ToHex()}">[{limpo(r.Nome)}]</font> {limpo(d.Nome)} pescou <b>{limpo(a.Nome)}</b> ({Formatar.Chance(a.Chance)})`)
		task.wait(4.4)
		Kit.Anima(f, 0.3, { Position = UDim2.new(0.5, 0, 0, -130) }, Enum.EasingStyle.Quad, Enum.EasingDirection.In)
		task.wait(0.32)
		f:Destroy()
	end
	tocando = false
end

function Avisos.Anunciar(d)
	if not d or not Animais.PorId[d.Animal] then
		return
	end
	if #filaAnuncios < 5 then
		table.insert(filaAnuncios, d)
	end
	task.spawn(proximo)
end

function Avisos.Iniciar()
	pilha = Novo("Frame", { Name = "Avisos", AnchorPoint = Vector2.new(0.5, 0), Position = UDim2.new(0.5, 0, 0, if Kit.Celular then 134 else 178), Size = UDim2.fromOffset(820, 220), BackgroundTransparency = 1, Parent = Kit.Topo }, {
		Novo("UIListLayout", { Padding = UDim.new(0, 2), SortOrder = Enum.SortOrder.LayoutOrder, HorizontalAlignment = Enum.HorizontalAlignment.Center }),
	})
end

return Avisos
