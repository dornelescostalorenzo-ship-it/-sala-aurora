--!nonstrict
-- Ícones em 3D para botões e janelas (não precisam de imagem enviada). Os blocos são a reserva das malhas de Cenario/Simbolos.
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local C = ReplicatedStorage:WaitForChild("Compartilhado")
local ConstrutorVara = require(C.ConstrutorVara)
local Fabrica = require(C.Fabrica)
local Peca = require(C.Peca)
local Roupa = require(C.Roupa)

local V3, CF, ANG, rad, pi = Vector3.new, CFrame.new, CFrame.Angles, math.rad, math.pi
local BRANCO, PRETO = Color3.new(1, 1, 1), Color3.new(0, 0, 0)
local Icones = {}

local function tom(cor: string, k: number): Color3
	local c = Color3.fromHex(cor)
	return if k >= 0 then c:Lerp(BRANCO, k) else c:Lerp(PRETO, -k)
end

local P = {}
P.__index = P
function P:b(x, y, z, sx, sy, sz, cor, rx, ry, rz)
	return Peca.Nova("bloco", V3(sx, sy, sz), self.Em * CF(x, y, z) * ANG(rad(rx or 0), rad(ry or 0), rad(rz or 0)), cor, { Pai = self.M, Solda = self.Raiz })
end
function P:em(cf, fn)
	local antes = self.Em
	self.Em = antes * cf
	fn()
	self.Em = antes
end
-- octógono de frente para a câmera (eixo Z)
function P:oito(x, y, z, d, esp, cor)
	for i = 0, 3 do
		self:b(x, y, z, d, d * 0.4142, esp - i * 0.004, cor, 0, 0, i * 45)
	end
end
-- estrela de cinco pontas de frente para a câmera
function P:estrela(x, y, z, r, esp, cor)
	self:em(CF(x, y, z), function()
		for i = 0, 4 do
			for _, s in { -1, 1 } do
				Peca.Nova("cunha", V3(esp, 0.38 * r, r), self.Em * ANG(0, 0, i / 5 * pi * 2) * CFrame.fromMatrix(V3(0.19 * r * s, r / 2, 0), V3(0, 0, -s), V3(s, 0, 0), V3(0, -1, 0)), cor, { Pai = self.M, Solda = self.Raiz })
			end
		end
		self:b(0, 0, 0, 0.6 * r, 0.6 * r, esp, cor)
	end)
end

-- cada desenho cabe numa caixa de uns 4 x 4 (x para a direita de quem olha, -z para a câmera)
local DESENHO: { [string]: any } = {
	mochila = function(p)
		p:b(0, -0.1, 0, 2.7, 3, 1.5, "#E23B3B")
		p:b(0, 1.5, 0, 2.1, 0.5, 1.2, "#F25A4C")
		p:b(0, 0.75, -0.2, 2.9, 1.3, 1.5, "#FF6A5C")
		p:b(0, 0.1, -0.98, 0.5, 0.7, 0.2, "#FFE07A")
		p:b(0, -0.95, -0.85, 1.9, 1.1, 0.5, "#B92A33")
		p:b(0, -0.55, -0.95, 1.95, 0.26, 0.5, "#FFD23F")
		p:b(0, 2, 0.1, 1.1, 0.3, 0.3, "#5A3A2A")
		for _, s in { -1, 1 } do
			p:b(0.42 * s, 1.85, 0.1, 0.3, 0.5, 0.3, "#5A3A2A")
			p:b(1.55 * s, -0.7, 0, 0.5, 1.4, 1.1, "#B92A33")
		end
	end,
	livro = function(p)
		p:b(0, 0, 0.42, 3, 3.6, 0.24, "#7A35E8")
		p:b(0, 0, -0.42, 3, 3.6, 0.24, "#9A4DFF")
		p:b(0.12, 0, 0, 2.7, 3.3, 0.64, "#FFF6E0")
		p:b(-1.42, 0, 0, 0.3, 3.6, 1, "#5E22C2")
		p:b(0, 1.55, -0.55, 2.6, 0.2, 0.1, "#FFD34D")
		p:b(0, -1.55, -0.55, 2.6, 0.2, 0.1, "#FFD34D")
		-- patinha
		p:b(0.05, -0.4, -0.58, 1.1, 0.9, 0.16, "#FFD34D")
		for i = -1, 1 do
			p:b(0.05 + i * 0.55, 0.45 - math.abs(i) * 0.12, -0.58, 0.42, 0.5, 0.16, "#FFD34D")
		end
	end,
	vara = function(p)
		local v = ConstrutorVara.Criar("fazendeiro")
		v.PrimaryPart.Anchored = true
		v:PivotTo(ANG(0, 0, rad(-42)) * ANG(0, rad(90), 0) * CF(0, -3.6, 0))
		v.Parent = p.M
	end,
	estrela = function(p)
		p:estrela(0, -0.15, 0.16, 2.25, 0.5, "#E8861A")
		p:estrela(0, -0.15, 0, 1.9, 0.7, "#FFD23F")
		p:estrela(0, -0.15, -0.1, 1.1, 0.8, "#FFF0A0")
	end,
	presente = function(p)
		p:b(0, -0.6, 0, 3, 2.4, 3, "#F2373B", 0, 28)
		p:b(0, 0.85, 0, 3.4, 0.8, 3.4, "#FF6A5C", 0, 28)
		p:b(0, -0.1, 0, 0.7, 2.8, 3.46, "#FFD23F", 0, 28)
		p:b(0, -0.1, 0, 3.46, 2.8, 0.7, "#FFD23F", 0, 28)
		for _, s in { -1, 1 } do
			p:b(0.6 * s, 1.75, 0, 1.1, 0.66, 0.6, "#FFE27A", 0, 28, 28 * s)
		end
		p:b(0, 1.5, 0, 0.6, 0.6, 0.7, "#FFC21F", 0, 28)
	end,
	engrenagem = function(p)
		for i = 0, 7 do
			p:em(ANG(0, 0, i * pi / 4), function()
				p:b(0, 1.55, 0, 0.72, 0.9, 0.7, "#AEB9CE")
			end)
		end
		p:oito(0, 0, 0, 2.9, 0.8, "#C6D0E2")
		p:oito(0, 0, -0.1, 1.9, 0.9, "#8794AE")
		p:oito(0, 0, -0.2, 1, 0.9, "#3A4258")
	end,
	praia = function(p)
		p:b(0, -1.7, 0, 3.6, 0.5, 2.6, "#FFE0A0")
		p:b(0.2, -0.3, 0, 0.26, 3.2, 0.26, "#FFFFFF", 0, 0, -8)
		p:em(CF(0.4, 1.3, 0) * ANG(0, 0, rad(-8)), function()
			for i = 0, 3 do
				p:b(0, 0, 0, 3.7, 0.42, 1.53, if i % 2 == 0 then "#F2373B" else "#FFFFFF", 0, i * 45 + 10)
				p:b(0, 0.42, 0, 2.5, 0.42, 1.03, if i % 2 == 0 then "#FFFFFF" else "#F2373B", 0, i * 45 + 10)
			end
			p:b(0, 0.8, 0, 1, 0.4, 1, "#F2373B", 0, 20)
		end)
		p:b(-1.1, -1.2, -0.7, 0.8, 0.8, 0.8, "#22C7FF", 20, 30, 10)
	end,
	casa = function(p)
		p:b(0, -0.7, 0, 2.7, 2.2, 2.2, "#FFF1D6")
		for _, s in { -1, 1 } do
			p:b(0.86 * s, 0.95, 0, 2.3, 0.42, 2.7, if s > 0 then "#F2373B" else "#D82A30", 0, 0, -38 * s)
		end
		p:b(0, 0.55, 0, 1.7, 0.9, 2, "#FFE3B8")
		p:b(0, -1.2, -1.14, 0.9, 1.3, 0.16, "#8A5430")
		p:b(-0.9, -0.4, -1.14, 0.6, 0.6, 0.14, "#7FE3FF")
		p:b(0.9, -0.4, -1.14, 0.6, 0.6, 0.14, "#7FE3FF")
		p:b(0.9, 1.5, 0.3, 0.46, 1, 0.46, "#8794AE")
		p:b(0, -1.85, 0, 3.4, 0.3, 3, "#5CD03F")
	end,
	diamante = function(p)
		p:oito(0, 0.95, 0, 3.4, 0.5, "#7FF0FF")
		for i, d in { { 3.5, 0.5, 0.6 }, { 3.1, 0.6, 0.02 }, { 2.3, 0.6, -0.5 }, { 1.4, 0.6, -1 }, { 0.6, 0.6, -1.5 } } do
			p:b(0, d[3] + 0.2, 0, d[1], d[2], d[1] * 0.42, if i % 2 == 0 then "#3FC8F5" else "#6FE3FF")
		end
		p:b(-0.7, 0.4, -0.75, 0.7, 0.8, 0.1, "#E0FBFF", 0, 0, 14)
	end,
	trevo = function(p)
		for i = 0, 3 do
			p:em(ANG(0, 0, i * pi / 2 + pi / 4), function()
				p:b(-0.36, 1.05, 0, 0.95, 1.2, 0.5, "#3FCB3A", 0, 0, 24)
				p:b(0.36, 1.05, 0, 0.95, 1.2, 0.5, "#5CE04E", 0, 0, -24)
				p:b(0, 0.7, -0.24, 0.14, 1, 0.14, "#B6FF9E")
			end)
		end
		p:oito(0, 0, 0.02, 1.1, 0.5, "#4ED544")
		p:b(0.5, -1.7, 0.1, 0.32, 1.7, 0.32, "#2E9E33", 0, 0, 26)
	end,
	dinheiro = function(p)
		for i = 0, 2 do
			p:b(0, -1.1 + i * 0.95, 0, 3.4, 0.86, 2, if i % 2 == 0 then "#3FCB3A" else "#5CE04E", 0, 16 + i * 9)
			p:b(0, -1.1 + i * 0.95, 0, 1, 0.9, 2.06, "#E9FFE0", 0, 16 + i * 9)
		end
	end,
	halter = function(p)
		p:em(ANG(0, rad(24), 0) * ANG(0, 0, rad(-26)), function()
			p:b(0, 0, 0, 4.2, 0.46, 0.46, "#E4ECF7")
			p:b(0, 0, 0, 1.3, 0.6, 0.6, "#5B6680")
			for _, s in { -1, 1 } do
				for _, q in { { 0.95, 2.9, 0.62, "#F2373B" }, { 1.5, 2.2, 0.5, "#FF6A5C" }, { 1.95, 1.4, 0.42, "#FFD23F" } } do
					p:b(q[1] * s, 0, 0, q[3], q[2], q[2] * 0.62, q[4])
					p:b(q[1] * s, 0, 0, q[3] - 0.01, q[2] * 0.62, q[2], q[4])
				end
			end
		end)
	end,
	dado = function(p)
		p:em(ANG(rad(-22), rad(34), 0), function()
			p:b(0, 0, 0, 2.7, 2.7, 2.7, "#FFD23F")
			local function ponto(x, y, z, sx, sy, sz)
				p:b(x, y, z, sx, sy, sz, "#FFFFFF")
			end
			for _, q in { { -0.7, 0.7 }, { 0.7, -0.7 }, { 0, 0 } } do
				ponto(q[1], q[2], -1.36, 0.56, 0.56, 0.08)
			end
			for _, q in { { -0.65, -0.65 }, { 0.65, 0.65 }, { -0.65, 0.65 }, { 0.65, -0.65 } } do
				ponto(1.36, q[1], q[2], 0.08, 0.56, 0.56)
				ponto(-1.36, q[1], q[2], 0.08, 0.56, 0.56)
			end
			ponto(0, 1.36, 0, 0.7, 0.08, 0.7)
		end)
	end,
	ferramenta = function(p)
		p:em(ANG(0, 0, rad(38)), function()
			p:b(0, -0.5, 0, 0.6, 3.2, 0.6, "#B9713A")
			p:b(0, 1.25, 0, 2.3, 1, 1, "#8794AE")
			p:b(-1.25, 1.25, 0, 0.4, 1.2, 1.2, "#AEB9CE")
		end)
		p:em(ANG(0, 0, rad(-38)), function()
			p:b(0, -0.3, 0.8, 0.6, 3, 0.4, "#5C9BFF")
			p:b(0, 1.4, 0.8, 0.46, 1, 0.5, "#E4ECF7")
		end)
	end,
	peixe = function(p)
		p:b(-0.1, 0, 0, 2.4, 1.7, 0.9, "#22B4FF")
		p:b(-0.1, 0.1, 0, 1.6, 2.2, 0.8, "#4DC8FF")
		p:b(-1.3, 0, 0, 0.8, 1.1, 0.8, "#22B4FF")
		p:b(1.5, 0.5, 0, 1, 0.6, 0.4, "#FFC928", 0, 0, 36)
		p:b(1.5, -0.5, 0, 1, 0.6, 0.4, "#FFC928", 0, 0, -36)
		p:b(0, 1.2, 0, 1, 0.6, 0.3, "#FFC928", 0, 0, -10)
		p:b(-0.9, 0.35, -0.48, 0.5, 0.6, 0.12, "#FFFFFF")
		p:b(-0.96, 0.33, -0.54, 0.28, 0.38, 0.12, "#10131C")
	end,
	robo = function(p)
		p:b(0, -0.1, 0, 3, 2.4, 1.9, "#C6D2E6")
		p:b(0, -0.1, -0.1, 2.5, 1.9, 1.9, "#E9F0FB")
		p:b(0, 0, -1.02, 2.2, 1.2, 0.14, "#1B2236")
		for _, s in { -1, 1 } do
			p:b(0.52 * s, 0.04, -1.12, 0.52, 0.62, 0.1, "#4DE3FF")
			p:b(1.66 * s, -0.1, 0, 0.42, 1.1, 1, "#FF8A2B")
		end
		p:b(0, -0.95, -1.02, 1.3, 0.24, 0.12, "#8794AE")
		p:b(0, 1.4, 0, 0.3, 0.8, 0.3, "#8794AE")
		p:b(0, 1.95, 0, 0.72, 0.72, 0.72, "#FF5A4C")
	end,
	trofeu = function(p)
		p:b(0, 0.8, 0, 2, 1.9, 1.5, "#FFD23F")
		p:b(0, 1.75, 0, 2.4, 0.34, 1.8, "#FFE98A")
		p:b(0, -0.35, 0, 1.2, 0.6, 1, "#F2B01E")
		p:b(0, -0.9, 0, 0.5, 0.8, 0.5, "#FFD23F")
		p:b(0, -1.5, 0, 2, 0.6, 1.4, "#3A4258")
		for _, s in { -1, 1 } do
			p:b(1.35 * s, 1.15, 0, 0.7, 0.26, 0.3, "#F2B01E")
			p:b(1.35 * s, 0.25, 0, 0.7, 0.26, 0.3, "#F2B01E")
			p:b(1.6 * s, 0.7, 0, 0.26, 1.1, 0.3, "#F2B01E")
		end
		p:estrela(0, 0.75, -0.8, 0.62, 0.14, "#FFFFFF")
	end,
	cadeado = function(p)
		p:b(0, -0.6, 0, 2.7, 2.2, 1.1, "#FFC928")
		p:b(0, -0.6, -0.58, 0.6, 0.9, 0.1, "#3A2A10")
		for _, s in { -1, 1 } do
			p:b(0.8 * s, 0.9, 0, 0.44, 1.3, 0.44, "#AEB9CE")
		end
		p:b(0, 1.6, 0, 2.04, 0.44, 0.44, "#AEB9CE")
	end,
	seta = function(p)
		p:b(0, 0.9, 0, 1.5, 2, 0.8, "#FFD23F")
		p:b(0, -0.4, 0, 2.3, 2.3, 0.8, "#FFD23F", 0, 0, 45)
	end,
}

-- solto = true: ícone para o mundo, soldado numa raiz invisível (é ela que se move)
function Icones.Criar(nome: string, solto: boolean?): Model
	local m, raiz
	if solto then
		m, raiz = Peca.Modelo(nome, CF(), nil)
	else
		m = Instance.new("Model")
		m.Name = nome
	end
	local p = setmetatable({ M = m, Em = CF(), Raiz = raiz }, P)
	-- os emblemas só existem em malha; sem ela, a estrela fica no lugar
	local desenho = DESENHO[nome]
	if desenho or Fabrica.Modo == "nenhum" then
		(desenho or DESENHO.estrela)(p)
	end
	if nome ~= "vara" then
		Roupa.Vestir(m, "ic_" .. nome, { Raiz = raiz, Prioridade = 1, Uv = 0.3, Sombra = false })
	end
	return m
end

return Icones
