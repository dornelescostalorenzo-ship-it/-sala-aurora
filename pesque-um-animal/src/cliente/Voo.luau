--!nonstrict
-- O voo da isca na tela: a palavra do arremesso, os metros correndo, a sorte subindo e a placa da área.
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local C = ReplicatedStorage:WaitForChild("Compartilhado")
local Areas = require(C.Areas)
local Formatar = require(C.Formatar)
local Camera = require(script.Parent.Camera)
local Fx = require(script.Parent.Fx)
local Kit = require(script.Parent.Kit)
local Sons = require(script.Parent.Sons)

local Voo = {}
local Novo, Cor = Kit.Novo, Kit.Cor
local BRANCO = Color3.new(1, 1, 1)
local ui: any = {}
local parar: (() -> ())? = nil
local atual: any = nil -- { Dist, Sorte, Area }

-- { da barra, palavra, cor, tamanho }
local PALAVRAS = {
	{ 0.97, "MÁXIMO!!", "#FFD23F", 104 },
	{ 0.86, "ÓTIMO!", "#7CF25B", 92 },
	{ 0.6, "BOM!", "#5FD4FF", 80 },
	{ 0, "FRAQUINHO...", "#C9CEDA", 58 },
}

local function soco(alvo: GuiObject, de: number, t: number?)
	local e = alvo:FindFirstChildOfClass("UIScale")
	if e then
		e.Scale = de
		Kit.Anima(e, t or 0.28, { Scale = 1 }, Enum.EasingStyle.Back)
	end
end

-- cor da sorte: azul, rosa e dourado conforme cresce
local function corDaSorte(s: number): Color3
	return if s < 0.5 then Color3.fromRGB(110, 205, 255):Lerp(Color3.fromRGB(255, 120, 214), s * 2) else Color3.fromRGB(255, 120, 214):Lerp(Color3.fromRGB(255, 212, 60), s * 2 - 1)
end

function Voo.Soltar(barra: number)
	local d = PALAVRAS[#PALAVRAS]
	for _, p in PALAVRAS do
		if barra >= p[1] then
			d = p
			break
		end
	end
	local t = Kit.Texto({ Nome = "Palavra", Texto = d[2], Cor = Color3.fromHex(d[3]), Max = 100, Esp = 5.5, Tam = UDim2.fromOffset(700, d[4] + 20), Pos = UDim2.fromScale(0.5, 0.4), Ancora = Vector2.new(0.5, 0.5), Z = 4, Pai = ui.Quadro })
	t.Rotation = -7
	local e = Novo("UIScale", { Scale = 2.1, Parent = t })
	Kit.Anima(e, 0.2, { Scale = 1 }, Enum.EasingStyle.Quad)
	task.delay(0.62, function()
		Kit.Anima(e, 0.16, { Scale = 0.01 }, Enum.EasingStyle.Quad, Enum.EasingDirection.In)
		task.wait(0.18)
		t:Destroy()
	end)
	local n = math.floor(barra * 12)
	Sons.Acorde({ n - 5, n + 2, n + 7 }, 0.04, 0.6)
	if barra >= 0.86 then
		Camera.Tremer(if barra >= 0.97 then 0.6 else 0.3, 0.3)
		Fx.Linhas(Kit.Efeitos, d[3], { N = 30, Forca = 0.9, Dura = 0.3 })
	end
end

function Voo.Comecar(o)
	atual = { Dist = math.max(o.Distancia, 1), Sorte = o.Sorte or 1 }
	ui.Quadro.Visible = true
	ui.Placa.Visible, ui.Frase.Visible = false, false
	ui.Metros.Visible, ui.Sorte.Visible = true, atual.Sorte > 1.01
	ui.Metros.Text = "0 m"
	soco(ui.Metros, 0.3)
	if parar then
		parar()
	end
	parar = Fx.Linhas(Kit.Efeitos, "#FFFFFF", { N = 22, Forca = 0.3 + 0.4 * (o.Barra or 1), Dura = o.Voo + 0.2 })
end

-- chamada a cada quadro com a distância da isca
function Voo.Passo(d: number, area)
	if not atual or not atual.Dist then
		return
	end
	local s = math.clamp(d / atual.Dist, 0, 1)
	ui.Metros.Text = `{math.floor(d)} m`
	if atual.Sorte > 1.01 then
		ui.Sorte.Text = `SORTE {Formatar.Multiplicador(1 + (atual.Sorte - 1) * s * s)}`
		ui.Sorte.TextColor3 = corDaSorte(s)
	end
	if atual.Area ~= area then
		local primeira = atual.Area == nil
		atual.Area = area
		local clara = area.Cor:Lerp(BRANCO, 0.4)
		ui.Metros.TextColor3 = clara
		ui.Placa.Visible = true
		for id, i in ui.Icones do
			i.Visible = id == area.Id
		end
		ui.Nome.Text = Formatar.Maiusculas(area.Nome)
		ui.Nome.TextColor3 = clara
		ui.Placa.Borda.Color = clara
		for _, l in ui.Placa.Brilho:GetChildren() do
			l.UIStroke.Color = area.Cor
		end
		ui.Clarao.BackgroundColor3 = area.Cor
		ui.Clarao.BackgroundTransparency = 0
		Kit.Anima(ui.Clarao, 0.5, { BackgroundTransparency = 0.8 })
		soco(ui.Placa, if primeira then 0.4 else 1.35)
		if not primeira then
			soco(ui.Metros, 1.3)
			Sons.Nota(area.Ordem * 2 - 2, 0.9)
			Sons.Tocar("abrir", { Tom = 0.8 + area.Ordem * 0.06, Vol = 0.8 })
		end
	end
end

-- caiu na água: carimba a distância e deixa só a placa da área
function Voo.Caiu(d: number, area)
	if parar then
		parar()
		parar = nil
	end
	if not atual then
		return
	end
	Voo.Passo(d, area)
	local meu = atual
	soco(ui.Metros, 1.6, 0.35)
	soco(ui.Sorte, 1.4, 0.35)
	ui.Frase.Text = area.Frase
	ui.Frase.Position = UDim2.new(0.5, 0, 0, if meu.Sorte > 1.01 then 214 else 168)
	ui.Frase.Visible = true
	soco(ui.Frase, 0.5)
	task.delay(1.5, function()
		if atual == meu then
			for _, t in { ui.Metros, ui.Sorte } do
				Kit.Anima(t.UIScale, 0.2, { Scale = 0.01 }, Enum.EasingStyle.Quad, Enum.EasingDirection.In)
			end
			ui.Nome.Text = `{Formatar.Maiusculas(area.Nome)}  ·  {math.floor(d)} m`
			task.wait(0.22)
			if atual == meu then
				ui.Metros.Visible, ui.Sorte.Visible = false, false
				Kit.Anima(ui.Frase, 0.3, { Position = UDim2.new(0.5, 0, 0, 76) })
			end
		end
	end)
end

-- mordeu: só a placa da área continua na tela
function Voo.Mordeu()
	if atual then
		atual = {}
		ui.Metros.Visible, ui.Sorte.Visible, ui.Frase.Visible = false, false, false
	end
end

function Voo.Esconder()
	atual = nil
	if parar then
		parar()
		parar = nil
	end
	for _, n in { "Placa", "Metros", "Sorte", "Frase" } do
		ui[n].Visible = false
	end
end

function Voo.Iniciar()
	ui.Quadro = Novo("Frame", { Name = "Voo", Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1, Parent = Kit.Topo })
	local meio = Vector2.new(0.5, 0)
	ui.Placa = Kit.Caixa({ Nome = "Placa", Tam = UDim2.fromOffset(470, 52), Pos = UDim2.new(0.5, 14, 0, 16), Ancora = meio, Cor = Cor.Noite, Canto = 18, Esp = 4, Visivel = false, Pai = ui.Quadro })
	Kit.Brilho(ui.Placa, Cor.Ciano, 18, 4)
	Novo("UIScale", { Parent = ui.Placa })
	ui.Clarao = Kit.Caixa({ Nome = "Clarao", Borda = false, Canto = 18, Transp = 0.8, Pai = ui.Placa })
	-- um emblema por área, trocados na hora em que a isca passa
	ui.Icones = {}
	for _, a in Areas.Lista do
		ui.Icones[a.Id] = Kit.Icone(a.Icone, { Tam = UDim2.fromOffset(84, 84), Pos = UDim2.new(0, 14, 0.5, 0), Ancora = Vector2.new(0.5, 0.5), Z = 3, Pai = ui.Placa })
		ui.Icones[a.Id].Visible = false
	end
	ui.Nome = Kit.Texto({ Nome = "Nome", Texto = "", Max = 32, Esp = 3, Tam = UDim2.new(1, -84, 0, 42), Pos = UDim2.fromOffset(62, 5), Z = 2, Pai = ui.Placa })
	ui.Metros = Kit.Texto({ Nome = "Metros", Texto = "", Max = 94, Esp = 6, Tam = UDim2.fromOffset(700, 96), Pos = UDim2.new(0.5, 0, 0, 74), Ancora = meio, Pai = ui.Quadro })
	ui.Sorte = Kit.Texto({ Nome = "Sorte", Texto = "", Max = 44, Esp = 4.5, Tam = UDim2.fromOffset(600, 48), Pos = UDim2.new(0.5, 0, 0, 166), Ancora = meio, Pai = ui.Quadro })
	ui.Frase = Kit.Texto({ Nome = "Frase", Texto = "", Max = 25, Esp = 2.5, Tam = UDim2.fromOffset(700, 30), Pos = UDim2.new(0.5, 0, 0, 72), Ancora = meio, Pai = ui.Quadro })
	for _, n in { "Metros", "Sorte", "Frase" } do
		Novo("UIScale", { Parent = ui[n] })
		ui[n].Visible = false
	end
end

return Voo
