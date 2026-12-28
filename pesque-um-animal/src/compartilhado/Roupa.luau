--!nonstrict
--[[
	Troca os blocos de um modelo pela malha do catálogo assim que ela fica pronta. Se o jogo não puder criar malhas,
	os blocos ficam. Peças com luz ou partículas continuam no lugar, só que invisíveis.
	  Roupa.Vestir(modelo, tipo, { V, C, P, Q (detalhe), CF (onde), Raiz (solda nela), Prioridade, Uv, Sombra, Pronto(pecas) })
]]
local UserInputService = game:GetService("UserInputService")
local Catalogo = require(script.Parent.Cenario)
local Fabrica = require(script.Parent.Fabrica)

local Roupa = {}
local celular = UserInputService.TouchEnabled and not UserInputService.KeyboardEnabled

function Roupa.Vestir(m: Model, tipo: string, o)
	if Fabrica.Modo == "nenhum" then
		return
	end
	local v, q = o.V or 1, if celular then 1 else (o.Q or 2)
	local cores = o.C
	local vivo = true
	m.Destroying:Connect(function()
		vivo = false
	end)
	local chave = `roupa;{tipo};{v};{q};{if cores then table.concat(cores, "|") else ""}`
	Fabrica.Quando(Fabrica.Molde(chave, o.Prioridade or 2, function()
		return Catalogo.Modelar(tipo, v, q, cores, o.P)
	end, { Uv = o.Uv or 0.25 }), function(molde)
		if not molde or not vivo then
			return
		end
		local raiz: BasePart? = o.Raiz
		for _, p in m:GetDescendants() do
			if p:IsA("BasePart") and p ~= raiz then
				if p:FindFirstChildWhichIsA("ParticleEmitter") or p:FindFirstChildWhichIsA("Light") then
					p.Transparency = 1
					p.CastShadow = false
				else
					p:Destroy()
				end
			end
		end
		local cf = if raiz then raiz.CFrame else (o.CF or CFrame.identity)
		local pecas = Fabrica.Clonar(molde, cf, 1, nil, raiz == nil)
		for i, p in pecas do
			p.CastShadow = o.Sombra ~= false and p.CastShadow
			if raiz then
				p.Massless = true
				local s = Instance.new("Weld")
				s.Part0, s.Part1, s.C0 = raiz, p, CFrame.new(molde.Pecas[i].Pos)
				s.Parent = p
			end
			p.Parent = m
		end
		if o.Pronto then
			o.Pronto(pecas)
		end
	end)
end

return Roupa
