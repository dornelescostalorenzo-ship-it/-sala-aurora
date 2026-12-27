--!nonstrict
-- Troca a prévia do mapa por água de verdade (Terrain), em pedaços para não travar o servidor.
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Config = require(ReplicatedStorage:WaitForChild("Compartilhado").Config)

local Mar = {}

function Mar.Encher()
	local mapa = workspace:WaitForChild("Mapa")
	local terreno = workspace.Terrain
	terreno.WaterColor = Color3.fromRGB(42, 190, 205)
	terreno.WaterTransparency = 0.55
	terreno.WaterReflectance = 0.12
	terreno.WaterWaveSize = 0.18
	terreno.WaterWaveSpeed = 9
	local topo, fundo = Config.NivelAgua, -16
	local lado = 256
	for z = 0, 7 do
		for x = -4, 3 do
			local centro = Vector3.new(x * lado + lado / 2, (topo + fundo) / 2, Config.LinhaVermelhaZ - 4 - z * lado - lado / 2)
			terreno:FillBlock(CFrame.new(centro), Vector3.new(lado, topo - fundo, lado), Enum.Material.Water)
		end
		task.wait()
	end
	local previa = mapa:FindFirstChild("PreviaDoMar")
	if previa then
		previa:Destroy()
	end
	if not terreno:FindFirstChildOfClass("Clouds") then
		local nuvens = Instance.new("Clouds")
		nuvens.Cover = 0.55
		nuvens.Density = 0.35
		nuvens.Color = Color3.new(1, 1, 1)
		nuvens.Parent = terreno
	end
end

return Mar
