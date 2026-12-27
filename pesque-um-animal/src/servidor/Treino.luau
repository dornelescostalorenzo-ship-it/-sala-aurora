--!nonstrict
-- Treino: ficar no tapete ao lado da própria base dá força por segundo; tocar na tela acelera.
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local C = ReplicatedStorage:WaitForChild("Compartilhado")
local Config = require(C.Config)
local Formulas = require(C.Formulas)
local Nucleo = require(script.Parent.Nucleo)

local Treino = {}

local function naZona(s): boolean
	if not s.Mesa or s.Carregando or s.Pesca then
		return false
	end
	local raiz = Nucleo.Corpo(s.Jogador)
	if not raiz then
		return false
	end
	local zona = s.Mesa.Zona
	local p = zona.CFrame:PointToObjectSpace(raiz.Position)
	return math.abs(p.X) <= zona.Size.X / 2 and math.abs(p.Y) <= zona.Size.Y / 2 and math.abs(p.Z) <= zona.Size.Z / 2
end

function Treino.Passo(s, dt: number)
	local dentro = naZona(s)
	if dentro ~= (s.Treinando == true) then
		s.Treinando = dentro
		s.Jogador:SetAttribute("Treinando", if dentro then s.Dados.Treino else nil)
		s.Fichas = Config.ToquesPorSegundo
	end
	if dentro then
		if s.Jogador:GetAttribute("Treinando") ~= s.Dados.Treino then
			s.Jogador:SetAttribute("Treinando", s.Dados.Treino)
		end
		s.Fichas = math.min(s.Fichas + Config.ToquesPorSegundo * dt, Config.ToquesPorSegundo)
		Nucleo.GanharForca(s, Formulas.GanhoTreino(s.Dados.Treino) * s.MultForca * dt)
	end
end

function Treino.Toque(s)
	if s.Treinando and s.Fichas >= 1 then
		s.Fichas -= 1
		Nucleo.GanharForca(s, Formulas.GanhoTreino(s.Dados.Treino) * s.MultForca * Config.BonusToque)
	end
end

return Treino
