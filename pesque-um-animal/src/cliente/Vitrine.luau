--!nonstrict
-- Mostra animais, varas, cargas e ícones em 3D dentro da interface (ViewportFrame).
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")
local C = ReplicatedStorage:WaitForChild("Compartilhado")
local Config = require(C.Config)
local ConstrutorAnimal = require(C.ConstrutorAnimal)
local ConstrutorTreino = require(C.ConstrutorTreino)
local ConstrutorVara = require(C.ConstrutorVara)
local Fabrica = require(C.Fabrica)

local Cenario = require(script.Parent.Cenario)
local Icones = require(script.Parent.Icones)
local Kit = require(script.Parent.Kit)

local Vitrine = {}
local girando = {}
local celular = UserInputService.TouchEnabled and not UserInputService.KeyboardEnabled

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

-- o: Mutacao, Silhueta, Girar (peça de destaque: gira e usa o modelo caprichado), Tam, Pos, Ancora, Z, Pai, Angulo
function Vitrine.Animal(animalId: string, o): ViewportFrame
	local v, cam = quadro(o)
	local detalhe = if not o.Girar then 1 elseif celular then 2 else 3
	local m = ConstrutorAnimal.Criar(animalId, o.Mutacao, { Escala = 1, Silhueta = o.Silhueta, SemParticulas = true, SemSombra = true, Detalhe = detalhe, Parado = not o.Girar, Prioridade = if o.Girar then 1 else 2 })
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

-- "Foto" de uma área do mar, com as malhas do mapa (ou as maiores peças dela, se o jogo não puder criar malhas).
function Vitrine.Area(area, o): ViewportFrame
	o.Nome = "Foto"
	local v, cam = quadro(o)
	v.Ambient = Color3.fromRGB(176, 182, 200)
	v.LightDirection = Vector3.new(-0.5, -1, -0.6)
	cam.FieldOfView = 42
	local mapa = workspace:FindFirstChild("Mapa")
	local origem = mapa and mapa:FindFirstChild("Oceano") and mapa.Oceano:FindFirstChild(area.Id)
	local z0 = Config.LinhaVermelhaZ - area.Inicio
	cam.CFrame = CFrame.lookAt(Vector3.new(0, 30, z0 + 74), Vector3.new(0, 9, z0 - 60))
	local malhas = Fabrica.Modo ~= "nenhum"
	if origem and not malhas then
		local lista = {}
		for _, p in origem:GetDescendants() do
			if p:IsA("BasePart") and p.Transparency < 0.9 and p.Name ~= "Agua" and p.Name ~= "AguaXadrez" then
				local t = p.Size
				table.insert(lista, { p, math.max(t.X, t.Y, t.Z) * (t.X + t.Y + t.Z) })
			end
		end
		table.sort(lista, function(a, b)
			return a[2] > b[2]
		end)
		for i = 1, math.min(#lista, o.Maximo or 220) do
			local c = lista[i][1]:Clone()
			for _, f in c:GetChildren() do
				if not f:IsA("DataModelMesh") then
					f:Destroy()
				end
			end
			c.Parent = v
		end
	end
	local mar = Instance.new("Part")
	mar.Anchored = true
	mar.Size = Vector3.new(1600, 1, 1600)
	mar.Position = Vector3.new(0, Config.NivelAgua - 1, z0 - 760)
	mar.Color = area.CorAgua
	mar.Material = Enum.Material.SmoothPlastic
	mar.Parent = v
	v.Parent = o.Pai
	if malhas then
		Cenario.Foto(area.Id, v, cam.CFrame, cam.FieldOfView / 2)
	end
	return v
end

-- Ícone em 3D (nomes em Icones.luau).
function Vitrine.Icone(nome: string, o): ViewportFrame
	o.Nome = o.Nome or "Icone3D"
	local v, cam = quadro(o)
	v.Ambient = Color3.fromRGB(205, 205, 220)
	local m = Icones.Criar(nome)
	m.Parent = v
	local dir = CFrame.Angles(0, math.rad(o.Angulo or -14), 0) * Vector3.new(0, 0.26, -1).Unit
	cam.CFrame = CFrame.lookAt(dir * (o.Longe or 9.6), Vector3.zero)
	v.Parent = o.Pai
	return v
end
Kit.Icone = Vitrine.Icone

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
