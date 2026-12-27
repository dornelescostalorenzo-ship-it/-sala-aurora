--!strict
--[[
	CONFIG — é aqui que você ajusta o jogo sem precisar mexer no resto do código.
]]

local Config = {}

-- Identidade ---------------------------------------------------------------
Config.NomeDoJogo = "Pesque um Animal!"
Config.VersaoDados = 1 -- mude só se quiser ZERAR o progresso de todo mundo

-- Mundo --------------------------------------------------------------------
Config.NivelAgua = -2 -- altura (Y) da superfície do mar
Config.LinhaVermelhaZ = 2 -- onde fica a linha vermelha; o mar fica no lado -Z
Config.PraiaFimZ = 44 -- até onde dá para pescar (faixa de areia)
Config.LarguraPraia = 168 -- metade da largura da faixa de pesca
Config.VelocidadeAndar = 26

-- Pesca --------------------------------------------------------------------
Config.DistanciaMinima = 20
Config.EsperaMordida = { Min = 1.6, Max = 3.6 } -- segundos até o animal morder
Config.JanelaPuxar = 7 -- segundos para puxar antes de ele escapar
Config.JanelaPerfeita = 0.75 -- puxou rápido? bônus de sorte
Config.BonusPerfeito = 1.25
Config.LimiteMochila = 60
-- Garantias para quem está começando: na 2ª pescaria vem pelo menos um incomum, na 4ª um raro.
Config.PrimeirasPescas = { [2] = "incomum", [4] = "raro" } :: { [number]: string }

-- Treino -------------------------------------------------------------------
Config.ToquesPorSegundo = 7 -- toques aceitos por segundo no treino
Config.BonusToque = 0.25 -- cada toque vale 25% do ganho de 1 segundo

-- Base ---------------------------------------------------------------------
Config.VagasIniciais = 8
Config.VagasPorNivel = 2
Config.VagasMaximas = 30
Config.CofreHoras = 6 -- o cofre da base enche até X horas de renda
Config.OfflineHoras = 8 -- ganha dinheiro fora do jogo por até X horas
Config.OfflineFator = 0.35 -- 35% da renda normal enquanto está fora

-- Roubo entre jogadores (coloque false para desligar) -----------------------
Config.RouboAtivo = true
Config.RouboSegurar = 2.2 -- segundos segurando o botão
Config.RouboVelocidade = 0.62 -- velocidade do ladrão carregando
Config.TrancaDuracao = 75
Config.TrancaRecarga = 45
Config.ProtecaoNovato = 600 -- segundos de jogo com base protegida

-- Clima --------------------------------------------------------------------
Config.ClimaIntervalo = { Min = 240, Max = 420 }
Config.ClimaDuracao = 120

-- Renascimento -------------------------------------------------------------
Config.RenascerCustoBase = 4e6
Config.RenascerCustoFator = 28
Config.RenascerBonusDinheiro = 0.5
Config.RenascerBonusForca = 0.5
Config.RenascerBonusSorte = 0.12

-- Passes de Robux ----------------------------------------------------------
-- Crie os passes no Creator Hub e cole o ID aqui. Com ID 0 o passe fica escondido.
Config.Passes = {
	{ Chave = "Dinheiro2x", Id = 0, Nome = "2x Dinheiro", Descricao = "Todos os animais rendem o dobro, para sempre.", Icone = "dinheiro" },
	{ Chave = "Sorte2x", Id = 0, Nome = "2x Sorte", Descricao = "Dobra a chance de fisgar raridades altas.", Icone = "trevo" },
	{ Chave = "Forca2x", Id = 0, Nome = "2x Força", Descricao = "Treine em metade do tempo.", Icone = "halter" },
	{ Chave = "AutoPesca", Id = 0, Nome = "Pesca automática", Descricao = "Libera a pesca automática sem precisar renascer.", Icone = "robo" },
}

-- Códigos promocionais (em MAIÚSCULAS) --------------------------------------
Config.Codigos = {
	PESCADOR = { Dinheiro = 500 },
	CAPIVARA = { Dinheiro = 2500 },
	FAZENDA = { Forca = 150 },
	OCEANO = { SorteMinutos = 10 },
}

-- Recompensa diária: minutos de renda da base (com um mínimo) ----------------
Config.Diario = {
	{ Texto = "Dinheiro", Minutos = 5, Minimo = 300 },
	{ Texto = "Força", Forca = 120, MinutosTreino = 4 },
	{ Texto = "Sorte 2x · 10 min", SorteMinutos = 10 },
	{ Texto = "Dinheiro", Minutos = 15, Minimo = 1500 },
	{ Texto = "Força", Forca = 500, MinutosTreino = 10 },
	{ Texto = "Sorte 2x · 20 min", SorteMinutos = 20 },
	{ Texto = "Baú Lendário", Minutos = 60, Minimo = 15000, SorteMinutos = 30 },
}

-- Administradores do Painel do Criador (além do dono do jogo) ----------------
Config.Administradores = {} :: { number }

return Config
