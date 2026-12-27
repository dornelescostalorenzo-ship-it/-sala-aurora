--!nonstrict
--[[
	Céu, luz, cor do mar e clima. Funciona em camadas: o clima muda a base, a área onde a isca está
	muda por cima e as cinemáticas mandam em tudo. Tirou a camada, o mundo volta ao que era.
]]
local Lighting = game:GetService("Lighting")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local TweenService = game:GetService("TweenService")
local UserInputService = game:GetService("UserInputService")
local C = ReplicatedStorage:WaitForChild("Compartilhado")
local Areas = require(C.Areas)
local Climas = require(C.Climas)
local Config = require(C.Config)
local Peca = require(C.Peca)
local Fx = require(script.Parent.Fx)
local Ondas = require(script.Parent.Ondas)
local Sons = require(script.Parent.Sons)

local Ambiente = {}
local rgb, hex = Color3.fromRGB, Color3.fromHex
local V3, CF = Vector3.new, CFrame.new

local PADRAO = {
	Hora = 14.2, Ambiente = rgb(140, 140, 153), Externo = rgb(158, 163, 178), Brilho = 2.4,
	Ar = rgb(199, 224, 245), ArFundo = rgb(140, 184, 230), Densidade = 0.26, Nevoa = 1.1,
	Tinta = rgb(255, 255, 255), Saturacao = 0.14, Contraste = 0.05,
	Nuvens = 0.42, NuvemCor = rgb(255, 255, 255), Frente = 0.3,
}
local DE_AREA = {
	praia = {},
	recife = { Hora = 13.6 },
	aberto = { Hora = 15, Densidade = 0.3 },
	naufragio = { Hora = 17.1, Densidade = 0.42, Nevoa = 2.6, Saturacao = -0.05 },
	gelo = { Hora = 11.5, Densidade = 0.36, Nevoa = 2, Saturacao = -0.05 },
	vulcao = { Hora = 17.6, Densidade = 0.4, Nevoa = 2.4, Tinta = rgb(255, 222, 205) },
	abismo = { Hora = 22.6, Densidade = 0.42, Nevoa = 2, Ambiente = rgb(96, 92, 140), Externo = rgb(96, 92, 140), Brilho = 1, Nuvens = 0.8, NuvemCor = rgb(60, 50, 100) },
	atlantida = { Hora = 13, Densidade = 0.32, Nevoa = 1.6, Tinta = rgb(228, 255, 245) },
	cosmico = { Hora = 23.8, Densidade = 0.2, Nevoa = 0.6, Ambiente = rgb(130, 100, 180), Externo = rgb(130, 100, 180), Brilho = 1.2, Nuvens = 0.2, NuvemCor = rgb(120, 60, 190) },
}
local DE_CLIMA = {
	tempestade = { Hora = 16.6, Ambiente = rgb(110, 114, 130), Externo = rgb(112, 118, 136), Brilho = 1.3, Ar = rgb(120, 132, 150), ArFundo = rgb(70, 80, 100), Densidade = 0.38, Nevoa = 2.4, Agua = rgb(40, 96, 116), Saturacao = -0.08, Nuvens = 0.95, NuvemCor = rgb(92, 98, 116) },
	nevasca = { Hora = 11, Ar = rgb(232, 242, 252), ArFundo = rgb(200, 220, 240), Densidade = 0.42, Nevoa = 2.8, Agua = rgb(110, 176, 205), Saturacao = -0.06, Nuvens = 0.9, NuvemCor = rgb(226, 234, 244) },
	mare = { Hora = 17.7, Ar = rgb(255, 214, 140), ArFundo = rgb(255, 160, 80), Densidade = 0.3, Nevoa = 1.8, Agua = rgb(232, 168, 60), Tinta = rgb(255, 240, 210), Saturacao = 0.25 },
	estrelas = { Hora = 23.4, Ambiente = rgb(120, 116, 168), Externo = rgb(116, 112, 168), Brilho = 1.3, Ar = rgb(96, 88, 170), ArFundo = rgb(60, 50, 130), Densidade = 0.24, Nevoa = 0.8, Agua = rgb(44, 60, 150), Nuvens = 0.15 },
	lua = { Hora = 23.9, Ambiente = rgb(140, 84, 92), Externo = rgb(140, 80, 88), Brilho = 1.4, Ar = rgb(150, 50, 56), ArFundo = rgb(90, 16, 28), Densidade = 0.32, Nevoa = 1.8, Agua = rgb(140, 26, 40), Tinta = rgb(255, 214, 210), Nuvens = 0.3, NuvemCor = rgb(140, 40, 50) },
}

--[[
	O jogo olha quase sempre para o mar (-Z): com o sol um pouco atrás da câmera (+Z) tudo aparece iluminado de frente.
	A latitude que faz isso é achada perguntando ao próprio motor, sem depender de conta de astronomia.
	frente: quanto da luz vem de trás da câmera, de 0 a 1.
]]
local latitudes: { [string]: number } = {}
local function latitude(hora: number, frente: number): number
	local chave = `{hora};{frente}`
	if latitudes[chave] then
		return latitudes[chave]
	end
	local horaAntes, antes = Lighting.ClockTime, Lighting.GeographicLatitude
	local melhor, erro = antes, math.huge
	Lighting.ClockTime = hora
	for lat = -80, 80, 8 do
		Lighting.GeographicLatitude = lat
		local d = Lighting:GetSunDirection()
		if d.Y < 0 then
			d = Lighting:GetMoonDirection()
		end
		local e = math.abs(d.Z - frente) + (if d.Y < 0.3 then 0.3 - d.Y else 0)
		if e < erro then
			melhor, erro = lat, e
		end
	end
	Lighting.ClockTime, Lighting.GeographicLatitude = horaAntes, antes
	latitudes[chave] = melhor
	return melhor
end

local camadas: { [string]: any } = {}
local ORDEM = { "clima", "area", "cena" }
local atm, cores, nuvens, ceu
local tweens = {}

local function aplicar(t: number)
	local f = table.clone(PADRAO)
	for _, nome in ORDEM do
		for k, v in camadas[nome] or {} do
			f[k] = v
		end
	end
	for _, tw in tweens do
		tw:Cancel()
	end
	table.clear(tweens)
	local info = TweenInfo.new(t, Enum.EasingStyle.Sine, Enum.EasingDirection.InOut)
	local function vai(i, props)
		if i then
			local tw = TweenService:Create(i, info, props)
			tw:Play()
			table.insert(tweens, tw)
		end
	end
	local frente = if camadas.cena then math.max(f.Frente, 0.6) else f.Frente
	vai(Lighting, { ClockTime = f.Hora, GeographicLatitude = latitude(f.Hora, frente), Ambient = f.Ambiente, OutdoorAmbient = f.Externo, Brightness = f.Brilho })
	vai(atm, { Color = f.Ar, Decay = f.ArFundo, Density = f.Densidade, Haze = f.Nevoa })
	vai(cores, { TintColor = f.Tinta, Saturation = f.Saturacao, Contrast = f.Contraste })
	Ondas.Tingir(f.Agua, 0.62, t) -- sem "Agua" na camada, o mar volta às cores de cada área
	vai(nuvens, { Cover = f.Nuvens, Color = f.NuvemCor })
end

function Ambiente.Camada(nome: string, tabela, t: number?)
	if camadas[nome] == nil and tabela == nil then
		return
	end
	camadas[nome] = tabela
	aplicar(t or 1.2)
end

local areaAtual: string? = nil
function Ambiente.Area(id: string?)
	if id == areaAtual then
		return
	end
	areaAtual = id
	if not id then
		return Ambiente.Camada("area", nil, 1.2)
	end
	local a = Areas.PorId[id]
	local t = table.clone(DE_AREA[id] or {})
	t.Ar = a.CorCeu
	t.ArFundo = a.Cor
	Ambiente.Camada("area", t, 0.9)
end

function Ambiente.Relampago(forca: number?)
	if cores then
		cores.Brightness = 0.35 * (forca or 1)
		TweenService:Create(cores, TweenInfo.new(0.45), { Brightness = 0.01 }):Play()
	end
end

-- PRECIPITAÇÃO: um punhado de peças em volta da câmera, reaproveitadas o tempo todo ------------------
local PRECIPITA = {
	tempestade = { N = 90, Forma = "bloco", Tam = V3(0.07, 3.6, 0.07), Cor = "#CFE6FF", Transp = 0.45, Vel = V3(-14, -130, 0), Caixa = V3(70, 46, 70) },
	nevasca = { N = 110, Forma = "bola", Tam = V3(0.34, 0.34, 0.34), Cor = "#FFFFFF", Transp = 0.1, Vel = V3(-16, -15, 4), Caixa = V3(64, 40, 64), Danca = 3 },
	mare = { N = 50, Forma = "bola", Tam = V3(0.3, 0.3, 0.3), Cor = "#FFD34D", Mat = Enum.Material.Neon, Transp = 0.1, Vel = V3(0, 5, 0), Caixa = V3(70, 34, 70), Danca = 2 },
	estrelas = { N = 44, Forma = "bloco", Tam = V3(0.2, 5, 0.2), Cor = "#FFF3B0", Mat = Enum.Material.Neon, Transp = 0.15, Vel = V3(-46, -60, -10), Caixa = V3(150, 90, 150), Longe = true },
	lua = { N = 60, Forma = "bola", Tam = V3(0.28, 0.28, 0.28), Cor = "#FF4B4B", Mat = Enum.Material.Neon, Transp = 0.15, Vel = V3(1, 4, 1), Caixa = V3(70, 34, 70), Danca = 2.5 },
}
local gotas, tipoGota = {}, nil

local function trocarPrecipitacao(id: string?)
	for _, g in gotas do
		g.P:Destroy()
	end
	table.clear(gotas)
	tipoGota = PRECIPITA[id or ""]
	if not tipoGota then
		return
	end
	local n = if UserInputService.TouchEnabled and not UserInputService.KeyboardEnabled then tipoGota.N // 2 else tipoGota.N
	for i = 1, n do
		local p = Peca.Nova(tipoGota.Forma, tipoGota.Tam, CF(0, -500, 0), tipoGota.Cor, { Mat = tipoGota.Mat, Transp = tipoGota.Transp, Pai = Fx.Pasta })
		table.insert(gotas, { P = p, D = V3(math.random(), math.random(), math.random()) * tipoGota.Caixa, F = math.random() * 6 })
	end
end

local relogio, proximoRaio = 0, 0
local function precipitar(dt: number)
	local d = tipoGota
	if not d or #gotas == 0 then
		return
	end
	relogio += dt
	local cam = workspace.CurrentCamera.CFrame.Position
	local canto = cam - d.Caixa / 2 + (if d.Longe then V3(0, 20, -40) else V3(0, 0, 0))
	local giro = if d.Forma == "bloco" then CFrame.lookAt(Vector3.zero, d.Vel) * CFrame.Angles(math.rad(90), 0, 0) else CF()
	local pecas, cfs = table.create(#gotas), table.create(#gotas)
	for i, g in gotas do
		g.D += d.Vel * dt
		if d.Danca then
			g.D += V3(math.sin(relogio * 1.6 + g.F) * d.Danca * dt, 0, math.cos(relogio * 1.3 + g.F) * d.Danca * dt)
		end
		-- a posição é relativa ao mundo e dá a volta na caixa em torno da câmera
		local x = (g.D.X - canto.X) % d.Caixa.X
		local y = (g.D.Y - canto.Y) % d.Caixa.Y
		local z = (g.D.Z - canto.Z) % d.Caixa.Z
		pecas[i] = g.P
		cfs[i] = CF(canto + V3(x, y, z)) * giro
	end
	workspace:BulkMoveTo(pecas, cfs, Enum.BulkMoveMode.FireCFrameChanged)
	if tipoGota == PRECIPITA.tempestade and relogio > proximoRaio then
		proximoRaio = relogio + 5 + math.random() * 8
		local x, z = cam.X + math.random(-260, 260), Config.LinhaVermelhaZ - math.random(160, 420)
		Fx.Raio(V3(x + math.random(-40, 40), 190, z), V3(x, Config.NivelAgua, z), "#F4F0FF", 2.2, 0.35, { N = 9, Abre = 0.1 })
		Ambiente.Relampago(0.7)
		task.delay(0.5, Sons.Tocar, "explosao", { Tom = 0.5, Vol = 0.5 })
	end
end

local function clima()
	local id = workspace:GetAttribute("Clima")
	if id == "" or not Climas.PorId[id or ""] then
		id = nil
	end
	Ambiente.Camada("clima", if id then DE_CLIMA[id] else nil, 3)
	Ondas.Forca = if id == "tempestade" then 2.4 elseif id == "nevasca" then 1.6 else 1
	trocarPrecipitacao(id)
	if ceu then
		ceu.MoonAngularSize = if id == "lua" then 34 else 13
	end
end

-- ENFEITES QUE SE MEXEM (hélices do moinho, cristal, planetas) ------------------------------------------
local moveis, pulsam = {}, {}
local function achar(mapa: Instance)
	for _, d in mapa:GetDescendants() do
		local gira, flutua = d:GetAttribute("Girar"), d:GetAttribute("Flutua")
		if (gira or flutua) and (d:IsA("BasePart") or d:IsA("Model")) then
			table.insert(moveis, { I = d, Base = d:GetPivot(), Gira = gira and math.rad(gira), Flutua = flutua, F = math.random() * 6, Local = d:GetAttribute("Local") == true })
		elseif d:GetAttribute("Pulsa") and d:IsA("BasePart") then
			table.insert(pulsam, { P = d, F = math.random() * 6 })
		end
	end
end
local tempo, conta = 0, 0
local function mexer(dt: number)
	conta += dt
	if conta < 1 / 30 then
		return
	end
	tempo += conta
	conta = 0
	local cam = workspace.CurrentCamera.CFrame.Position
	for _, m in moveis do
		if (m.Base.Position - cam).Magnitude < 520 then
			local cf = m.Base
			if m.Flutua then
				cf += V3(0, math.sin(tempo * 0.9 + m.F) * m.Flutua, 0)
			end
			if m.Gira then
				local a = tempo * m.Gira
				-- "Local": gira em torno do próprio eixo (hélice, portal); senão, como um pião
				cf = if m.Local then cf * CFrame.Angles(a, 0, 0) else CF(cf.Position) * CFrame.Angles(0, a, 0) * cf.Rotation
			end
			m.I:PivotTo(cf)
		end
	end
	for _, p in pulsam do
		if math.abs(p.P.Position.Z - cam.Z) < 260 then
			p.P.Transparency = 0.22 + math.sin(tempo * 1.8 + p.F) * 0.22
		end
	end
end

function Ambiente.Iniciar()
	atm = Lighting:FindFirstChildOfClass("Atmosphere")
	cores = Lighting:FindFirstChildOfClass("ColorCorrectionEffect")
	ceu = Lighting:FindFirstChildOfClass("Sky")
	nuvens = Instance.new("Clouds")
	nuvens.Cover, nuvens.Density, nuvens.Color = PADRAO.Nuvens, 0.35, PADRAO.NuvemCor
	nuvens.Parent = workspace.Terrain
	Ondas.Iniciar()
	achar(workspace:WaitForChild("Mapa"))
	workspace:GetAttributeChangedSignal("Clima"):Connect(clima)
	if (workspace:GetAttribute("Clima") or "") ~= "" then
		clima()
	end
	RunService.RenderStepped:Connect(function(dt)
		precipitar(dt)
		mexer(dt)
	end)
end

Ambiente.Hex = hex
return Ambiente
