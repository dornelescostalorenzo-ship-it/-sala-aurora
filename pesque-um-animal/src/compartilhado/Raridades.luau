--!strict
-- As nove raridades, da mais comum para a mais absurda.
-- "Cinematica" é o módulo em Cliente/Cinematicas que toca quando ela é fisgada.

export type Raridade = {
	Id: string,
	Ordem: number,
	Nome: string,
	Cor: Color3,
	Cor2: Color3,
	Renda: number,
	Cinematica: string,
	Anuncia: boolean,
}

local lista: { Raridade } = {
	{ Id = "comum", Ordem = 1, Nome = "Comum", Cor = Color3.fromRGB(176, 190, 204), Cor2 = Color3.fromRGB(226, 234, 242), Renda = 1, Cinematica = "Respingo", Anuncia = false },
	{ Id = "incomum", Ordem = 2, Nome = "Incomum", Cor = Color3.fromRGB(86, 205, 92), Cor2 = Color3.fromRGB(190, 255, 150), Renda = 2.5, Cinematica = "Bolha", Anuncia = false },
	{ Id = "raro", Ordem = 3, Nome = "Raro", Cor = Color3.fromRGB(52, 148, 255), Cor2 = Color3.fromRGB(140, 220, 255), Renda = 7, Cinematica = "Geiser", Anuncia = false },
	{ Id = "epico", Ordem = 4, Nome = "Épico", Cor = Color3.fromRGB(168, 76, 255), Cor2 = Color3.fromRGB(238, 150, 255), Renda = 22, Cinematica = "Redemoinho", Anuncia = false },
	{ Id = "lendario", Ordem = 5, Nome = "Lendário", Cor = Color3.fromRGB(255, 176, 24), Cor2 = Color3.fromRGB(255, 240, 130), Renda = 80, Cinematica = "RaioDourado", Anuncia = true },
	{ Id = "mitico", Ordem = 6, Nome = "Mítico", Cor = Color3.fromRGB(255, 58, 58), Cor2 = Color3.fromRGB(255, 160, 60), Renda = 350, Cinematica = "Meteoro", Anuncia = true },
	{ Id = "divino", Ordem = 7, Nome = "Divino", Cor = Color3.fromRGB(120, 236, 255), Cor2 = Color3.fromRGB(255, 255, 255), Renda = 1800, Cinematica = "PortaoCelestial", Anuncia = true },
	{ Id = "secreto", Ordem = 8, Nome = "Secreto", Cor = Color3.fromRGB(28, 16, 40), Cor2 = Color3.fromRGB(255, 24, 72), Renda = 12000, Cinematica = "Glitch", Anuncia = true },
	{ Id = "primordial", Ordem = 9, Nome = "Primordial", Cor = Color3.fromRGB(255, 96, 220), Cor2 = Color3.fromRGB(96, 255, 240), Renda = 100000, Cinematica = "BigBang", Anuncia = true },
}

local porId: { [string]: Raridade } = {}
for _, r in lista do
	porId[r.Id] = r
end

local Raridades = { Lista = lista, PorId = porId }

-- Cor boa para TEXTO (o Secreto é quase preto, então usa a segunda cor).
function Raridades.CorTexto(id: string): Color3
	local r = porId[id]
	return if id == "secreto" then r.Cor2 else r.Cor
end

return Raridades
