--!strict
-- As nove áreas do oceano. Inicio/Fim são metros (studs) a partir da linha vermelha.

export type Area = {
	Id: string,
	Ordem: number,
	Nome: string,
	Icone: string,
	Inicio: number,
	Fim: number,
	Renda: number,
	Cor: Color3,
	CorAgua: Color3,
	CorCeu: Color3,
	Frase: string,
}

local lista: { Area } = {
	{ Id = "praia", Ordem = 1, Nome = "Praia Rasa", Icone = "praia", Inicio = 0, Fim = 100, Renda = 1, Cor = Color3.fromRGB(64, 205, 215), CorAgua = Color3.fromRGB(42, 190, 205), CorCeu = Color3.fromRGB(190, 235, 255), Frase = "Água morninha, animal sossegado." },
	{ Id = "recife", Ordem = 2, Nome = "Recife de Coral", Icone = "recife", Inicio = 100, Fim = 210, Renda = 5, Cor = Color3.fromRGB(255, 120, 150), CorAgua = Color3.fromRGB(30, 170, 190), CorCeu = Color3.fromRGB(255, 225, 235), Frase = "Todo mundo aqui se veste bem." },
	{ Id = "aberto", Ordem = 3, Nome = "Mar Aberto", Icone = "aberto", Inicio = 210, Fim = 340, Renda = 25, Cor = Color3.fromRGB(45, 120, 235), CorAgua = Color3.fromRGB(18, 92, 180), CorCeu = Color3.fromRGB(175, 215, 255), Frase = "Sem chão, sem sinal, sem pressa." },
	{ Id = "naufragio", Ordem = 4, Nome = "Naufrágio Pirata", Icone = "naufragio", Inicio = 340, Fim = 490, Renda = 130, Cor = Color3.fromRGB(150, 110, 70), CorAgua = Color3.fromRGB(26, 78, 92), CorCeu = Color3.fromRGB(200, 190, 170), Frase = "O tesouro tem dono. E dentes." },
	{ Id = "gelo", Ordem = 5, Nome = "Mar Congelado", Icone = "gelo", Inicio = 490, Fim = 660, Renda = 700, Cor = Color3.fromRGB(150, 225, 255), CorAgua = Color3.fromRGB(96, 170, 205), CorCeu = Color3.fromRGB(225, 242, 255), Frase = "Leve um casaco para a isca." },
	{ Id = "vulcao", Ordem = 6, Nome = "Vulcão Submarino", Icone = "vulcao", Inicio = 660, Fim = 850, Renda = 3800, Cor = Color3.fromRGB(255, 98, 36), CorAgua = Color3.fromRGB(150, 52, 30), CorCeu = Color3.fromRGB(255, 170, 130), Frase = "O animal já vem quase assado." },
	{ Id = "abismo", Ordem = 7, Nome = "Fossa Abissal", Icone = "abismo", Inicio = 850, Fim = 1060, Renda = 21000, Cor = Color3.fromRGB(86, 60, 190), CorAgua = Color3.fromRGB(14, 10, 46), CorCeu = Color3.fromRGB(70, 60, 130), Frase = "Se algo brilhar, não é um poste." },
	{ Id = "atlantida", Ordem = 8, Nome = "Atlântida", Icone = "atlantida", Inicio = 1060, Fim = 1290, Renda = 120000, Cor = Color3.fromRGB(70, 225, 180), CorAgua = Color3.fromRGB(20, 140, 130), CorCeu = Color3.fromRGB(200, 255, 235), Frase = "Afundou, mas com classe." },
	{ Id = "cosmico", Ordem = 9, Nome = "Mar Cósmico", Icone = "cosmico", Inicio = 1290, Fim = 1540, Renda = 700000, Cor = Color3.fromRGB(205, 90, 255), CorAgua = Color3.fromRGB(58, 18, 110), CorCeu = Color3.fromRGB(110, 60, 190), Frase = "Aqui o mar esquece de acabar." },
}

local porId: { [string]: Area } = {}
for _, a in lista do
	porId[a.Id] = a
end

local Areas = { Lista = lista, PorId = porId, DistanciaMaxima = lista[#lista].Fim }

function Areas.NaDistancia(distancia: number): Area
	for _, a in lista do
		if distancia < a.Fim then
			return a
		end
	end
	return lista[#lista]
end

return Areas
