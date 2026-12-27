--!nonstrict
--[[
	SONS — troque aqui à vontade. Cada efeito tem uma lista de candidatos; o jogo usa o
	primeiro que carregar. Os "rbxasset://" já vêm instalados com o Roblox.
	Para usar um som seu: envie o áudio no Creator Hub e coloque "rbxassetid://NUMERO" no começo da lista.
]]
local ContentProvider = game:GetService("ContentProvider")
local SoundService = game:GetService("SoundService")
local TweenService = game:GetService("TweenService")

local Sons = {}

local PASTA = "rbxasset://sounds/"
local LISTA = {
	clique = { Vol = 0.35, Tom = 1.15, PASTA .. "clickfast.wav", PASTA .. "action_jump_land.mp3" },
	abrir = { Vol = 0.3, Tom = 1.3, PASTA .. "swoosh.wav", PASTA .. "action_jump.mp3" },
	erro = { Vol = 0.4, Tom = 0.55, PASTA .. "electronicpingshort.wav", PASTA .. "action_get_up.mp3" },
	ping = { Vol = 0.4, Tom = 1, PASTA .. "electronicpingshort.wav", PASTA .. "action_jump_land.mp3" },
	moeda = { Vol = 0.4, Tom = 1.9, PASTA .. "electronicpingshort.wav", PASTA .. "action_jump_land.mp3" },
	compra = { Vol = 0.5, Tom = 1.2, PASTA .. "victory.wav", PASTA .. "electronicpingshort.wav" },
	vitoria = { Vol = 0.6, Tom = 1, PASTA .. "victory.wav", PASTA .. "electronicpingshort.wav" },
	lancar = { Vol = 0.5, Tom = 1, PASTA .. "swordslash.wav", PASTA .. "swoosh.wav", PASTA .. "action_jump.mp3" },
	agua = { Vol = 0.55, Tom = 1, PASTA .. "impact_water.mp3" },
	aguaGrande = { Vol = 0.9, Tom = 0.6, PASTA .. "impact_water.mp3" },
	nadar = { Vol = 0.5, Tom = 0.9, PASTA .. "action_swim.mp3" },
	fisgou = { Vol = 0.7, Tom = 1.5, PASTA .. "electronicpingshort.wav", PASTA .. "action_jump.mp3" },
	pulo = { Vol = 0.4, Tom = 1.2, PASTA .. "action_jump.mp3" },
	peso = { Vol = 0.45, Tom = 0.7, PASTA .. "action_jump_land.mp3" },
	estouro = { Vol = 0.5, Tom = 1.4, PASTA .. "snap.wav", PASTA .. "snap.mp3", PASTA .. "action_jump_land.mp3" },
	explosao = { Vol = 0.8, Tom = 0.9, PASTA .. "impact_explosion_03.mp3", PASTA .. "impact_water.mp3" },
	grave = { Vol = 0.8, Tom = 0.35, PASTA .. "impact_explosion_03.mp3", PASTA .. "impact_water.mp3" },
	espada = { Vol = 0.5, Tom = 0.7, PASTA .. "unsheath.wav", PASTA .. "swoosh.wav", PASTA .. "action_jump.mp3" },
	batida = { Vol = 0.7, Tom = 0.45, PASTA .. "bass.wav", PASTA .. "action_jump_land.mp3" },
	estatica = { Vol = 0.5, Tom = 2.2, PASTA .. "impact_explosion_03.mp3", PASTA .. "impact_water.mp3" },
	alarme = { Vol = 0.6, Tom = 0.8, PASTA .. "electronicpingshort.wav", PASTA .. "action_jump.mp3" },
}

-- Músicas de fundo (biblioteca pública da Roblox). Tocam em sequência; troque os números se quiser.
local MUSICAS = { "rbxassetid://1837879082", "rbxassetid://1848354536" }
local VOLUME_MUSICA = 0.22

local escolhido: { [string]: string } = {}
local grupo: SoundGroup
local grupoMusica: SoundGroup
local musica: Sound
local calada = false

function Sons.Tocar(nome: string, o)
	local d = LISTA[nome]
	if not d or not grupo then
		return nil
	end
	o = o or {}
	local s = Instance.new("Sound")
	s.Name = nome
	s.SoundId = escolhido[nome] or d[1]
	s.Volume = d.Vol * (o.Vol or 1)
	s.PlaybackSpeed = math.clamp(d.Tom * (o.Tom or 1) * (1 + (math.random() - 0.5) * (o.Varia or 0)), 0.1, 6)
	s.SoundGroup = grupo
	s.Parent = o.Em or SoundService
	if o.Em then
		s.RollOffMaxDistance = 120
	end
	s:Play()
	task.delay(o.Dura or 4, function()
		s:Destroy()
	end)
	return s
end

-- Nota musical: 0 = tom base, 12 = uma oitava acima.
function Sons.Nota(semitom: number, vol: number?)
	return Sons.Tocar("ping", { Tom = 2 ^ (semitom / 12), Vol = vol or 1 })
end

function Sons.Acorde(notas: { number }, atraso: number, vol: number?)
	for i, n in notas do
		task.delay((i - 1) * atraso, Sons.Nota, n, vol)
	end
end

function Sons.Efeitos(ligado: boolean)
	if grupo then
		grupo.Volume = if ligado then 1 else 0
	end
end

function Sons.Musica(ligada: boolean)
	if not musica then
		return
	end
	if ligada and not musica.IsPlaying then
		musica:Play()
	elseif not ligada and musica.IsPlaying then
		musica:Pause()
	end
end

-- Abaixa a música durante as cinemáticas (0 = silêncio total, 1 = normal).
function Sons.Abafar(nivel: number, tempo: number?)
	if grupoMusica then
		calada = nivel < 1
		TweenService:Create(grupoMusica, TweenInfo.new(tempo or 0.5), { Volume = VOLUME_MUSICA * nivel }):Play()
	end
end
function Sons.Abafada(): boolean
	return calada
end

function Sons.Iniciar()
	grupo = Instance.new("SoundGroup")
	grupo.Name = "Efeitos"
	grupo.Parent = SoundService
	grupoMusica = Instance.new("SoundGroup")
	grupoMusica.Name = "Musica"
	grupoMusica.Volume = VOLUME_MUSICA
	grupoMusica.Parent = SoundService

	musica = Instance.new("Sound")
	musica.Name = "MusicaDeFundo"
	musica.SoundId = MUSICAS[1] or ""
	musica.Volume = 1
	musica.SoundGroup = grupoMusica
	musica.Parent = SoundService
	local faixa = 1
	musica.Ended:Connect(function()
		faixa = faixa % #MUSICAS + 1
		musica.SoundId = MUSICAS[faixa]
		musica:Play()
	end)

	-- descobre quais arquivos existem neste aparelho
	task.spawn(function()
		local testados = {}
		for nome, d in LISTA do
			for _, id in ipairs(d) do
				if testados[id] == nil then
					local s = Instance.new("Sound")
					s.SoundId = id
					local ok = true
					pcall(ContentProvider.PreloadAsync, ContentProvider, { s }, function(_, status)
						ok = status == Enum.AssetFetchStatus.Success
					end)
					testados[id] = ok
					s:Destroy()
				end
				if testados[id] then
					escolhido[nome] = id
					break
				end
			end
		end
	end)
end

return Sons
