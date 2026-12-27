--!nonstrict
-- Mostra um animal ou uma vara em 3D dentro da interface (ViewportFrame).
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local C = ReplicatedStorage:WaitForChild("Compartilhado")
local ConstrutorAnimal = require(C.ConstrutorAnimal)
local ConstrutorTreino = require(C.ConstrutorTreino)
local ConstrutorVara = require(C.ConstrutorVara)

local Vitrine = {}
local girando = {}

local function quadro(o): (ViewportFrame, Camera)
	local v = Instance.new("ViewportFrame")
	v.Name = o.Nome or "Vitrine"
	v.BackgroundTransparency = 1
	v.Size = o.Tam or UDim2.fromScale(1, 1)
	v.Position = o.Pos or UDim2.new()
	v.AnchorPoint = o.Ancora or Vector2.zero
	v.ZIndex = o.Z or 1
	v.Ambient = Color3.fromRGB(190, 190, 205)
	v.LightColor = Color3.fromRGB(255, 250, 235)
	v.LightDirection = Vector3.new(-0.6, -1, 0.5)
	local cam = Instance.new("Camera")
	cam.FieldOfView = 30
	cam.Parent = v
	v.CurrentCamera = cam
	return v, cam
end

-- o: Mutacao, Fator, Silhueta, Girar (bool), Maximo (peças), Tam, Pos, Ancora, Z, Pai, Angulo
function Vitrine.Animal(animalId: string, o): ViewportFrame
	local v, cam = quadro(o)
	local m = ConstrutorAnimal.Criar(animalId, o.Mutacao, { Escala = 1, Silhueta = o.Silhueta, SemParticulas = true, Maximo = o.Maximo })
	m.Parent = v
	local centro, raio = m:GetAttribute("Centro"), m:GetAttribute("Raio")
	local dist = raio / math.sin(math.rad(15)) * (o.Folga or 0.86)
	local function olhar(a: number)
		local dir = CFrame.Angles(0, a, 0) * Vector3.new(0, 0.3, -1).Unit
		cam.CFrame = CFrame.lookAt(centro + dir * dist, centro)
	end
	local inicio = math.rad(o.Angulo or 32)
	olhar(inicio)
	if o.Girar then
		girando[v] = { Fn = olhar, A = inicio }
	end
	v.Parent = o.Pai
	return v
end

function Vitrine.Vara(varaId: string, o): ViewportFrame
	local v, cam = quadro(o)
	local m = ConstrutorVara.Criar(varaId)
	m.PrimaryPart.Anchored = true
	m.Parent = v
	-- vara inclinada para caber na moldura
	m:PivotTo(CFrame.Angles(0, 0, math.rad(o.Inclina or 38)) * CFrame.new(0, -3.9, 0))
	cam.CFrame = CFrame.lookAt(Vector3.new(0, 0, -(o.Longe or 19)), Vector3.zero)
	v.Parent = o.Pai
	return v
end

-- O peso que se levanta em cada nível do treino.
function Vitrine.Carga(nivel: number, o): ViewportFrame
	local v, cam = quadro(o)
	local m = ConstrutorTreino.Carga(nivel, CFrame.new())
	m.Parent = v
	local cf, tam = m:GetBoundingBox()
	local dist = tam.Magnitude / 2 / math.sin(math.rad(15)) * 0.92
	cam.CFrame = CFrame.lookAt(cf.Position + Vector3.new(0.45, 0.35, -1).Unit * dist, cf.Position)
	v.Parent = o.Pai
	return v
end

RunService.RenderStepped:Connect(function(dt)
	for v, g in girando do
		if not v.Parent then
			girando[v] = nil
		elseif v.Visible then
			g.A += dt * 0.7
			g.Fn(g.A)
		end
	end
end)

return Vitrine
