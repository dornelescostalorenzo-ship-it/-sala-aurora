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

local CORES = { ok = Kit.Cor.Dinheiro, erro = Color3.fromRGB(255, 82, 78), info = Kit.Cor.Branco, sorte = Color3.fromRGB(226, 150, 255) }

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
	Kit.Texto({ Texto = texto, Max = 28, Esp = 3.5, Cor = CORES[tipo or "info"] or CORES.info, Pai = f })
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

-- Faixa grande com o nome da área, enquanto a isca voa.
function Avisos.Area(area)
	local antiga = Kit.Topo:FindFirstChild("FaixaArea")
	if antiga then
		antiga:Destroy()
	end
	local f = Novo("Frame", { Name = "FaixaArea", AnchorPoint = Vector2.new(0.5, 0), Position = UDim2.new(0.5, 0, 0, 60), Size = UDim2.fromOffset(620, 104), BackgroundTransparency = 1, Parent = Kit.Topo })
	Kit.Texto({ Texto = `{area.Icone} {area.Nome}`, Cor = area.Cor:Lerp(Color3.new(1, 1, 1), 0.35), Max = 58, Ital = true, Esp = 5, Tam = UDim2.new(1, 0, 0, 66), Pai = f })
	Kit.Texto({ Texto = area.Frase, Max = 24, Esp = 2.5, Tam = UDim2.new(1, 0, 0, 32), Pos = UDim2.fromOffset(0, 68), Pai = f })
	local e = Novo("UIScale", { Scale = 0.5, Parent = f })
	Kit.Anima(e, 0.3, { Scale = 1 }, Enum.EasingStyle.Back)
	Sons.Tocar("ping", { Tom = 1 + area.Ordem * 0.1, Vol = 0.8 })
	task.delay(1.9, function()
		if f.Parent then
			Kit.Anima(e, 0.2, { Scale = 0.01 }, Enum.EasingStyle.Quad, Enum.EasingDirection.In)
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
		local f = Kit.Caixa({ Nome = "Anuncio", Tam = UDim2.fromOffset(640, 88), Pos = UDim2.new(0.5, 0, 0, -120), Ancora = Vector2.new(0.5, 0), Cor = cor:Lerp(Kit.Cor.Noite, 0.55), Canto = 8, Esp = 4, Pai = Kit.Topo })
		Kit.Gradiente(Color3.new(1, 1, 1), Color3.fromRGB(120, 122, 150)).Parent = f
		Kit.Vidro(f, 8, 1, 0.12)
		Kit.Filete(f, 8, 1, 0.3)
		Vitrine.Animal(a.Id, { Mutacao = d.Mutacao, Tam = UDim2.fromOffset(110, 110), Pos = UDim2.new(0, 2, 0.5, 0), Ancora = Vector2.new(0, 0.5), Maximo = 60, Pai = f })
		Kit.Texto({ Texto = `{d.Nome} pescou: {a.Nome}{if mut then " " .. mut.Icone else ""}`, Max = 29, Esp = 3, Alinhar = "Esq", Tam = UDim2.new(1, -136, 0.46, 0), Pos = UDim2.new(0, 120, 0.08, 0), Pai = f })
		Kit.Texto({ Texto = `{Formatar.Maiusculas(r.Nome)} · {Formatar.Chance(a.Chance)}`, Cor = cor:Lerp(Color3.new(1, 1, 1), 0.25), Max = 27, Ital = true, Esp = 3, Alinhar = "Esq", Tam = UDim2.new(1, -136, 0.38, 0), Pos = UDim2.new(0, 120, 0.54, 0), Pai = f })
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
	pilha = Novo("Frame", { Name = "Avisos", AnchorPoint = Vector2.new(0.5, 0), Position = UDim2.new(0.5, 0, 0, 128), Size = UDim2.fromOffset(820, 220), BackgroundTransparency = 1, Parent = Kit.Topo }, {
		Novo("UIListLayout", { Padding = UDim.new(0, 2), SortOrder = Enum.SortOrder.LayoutOrder, HorizontalAlignment = Enum.HorizontalAlignment.Center }),
	})
end

return Avisos
