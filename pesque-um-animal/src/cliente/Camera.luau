--!nonstrict
-- Câmera das pescarias e cinemáticas: movimentos suaves, seguir alvo e tremor, sem brigar com a câmera do Roblox.
local RunService = game:GetService("RunService")
local TweenService = game:GetService("TweenService")
local Players = game:GetService("Players")

local Camera = { Ativa = false }

local base = Instance.new("CFrameValue")
local campo = Instance.new("NumberValue")
campo.Value = 70
local tremor, tremorFim, tremorTempo = 0, 0, 1
local seguir: ((number) -> CFrame?)? = nil
local suavidade = 8
local tween: Tween? = nil
local sorteio = Random.new()
local vez = 0

local function cam(): Camera
	return workspace.CurrentCamera
end

local function passo(dt: number)
	if not Camera.Ativa then
		return
	end
	if seguir then
		local alvo = seguir(dt)
		if alvo then
			base.Value = base.Value:Lerp(alvo, 1 - math.exp(-suavidade * dt))
		end
	end
	local cf = base.Value
	local agora = os.clock()
	if agora < tremorFim then
		local f = tremor * (tremorFim - agora) / tremorTempo
		cf *= CFrame.new(sorteio:NextNumber(-f, f), sorteio:NextNumber(-f, f), 0) * CFrame.Angles(0, 0, sorteio:NextNumber(-f, f) * 0.03)
	end
	local c = cam()
	c.CFrame = cf
	c.FieldOfView = campo.Value
end

-- Assume o controle da câmera a partir de onde ela está.
function Camera.Tomar()
	vez += 1
	if Camera.Ativa then
		return
	end
	Camera.Ativa = true
	base.Value = cam().CFrame
	campo.Value = cam().FieldOfView
	cam().CameraType = Enum.CameraType.Scriptable
	RunService:BindToRenderStep("PescaCamera", Enum.RenderPriority.Camera.Value + 1, passo)
end

function Camera.Ir(cf: CFrame, t: number?, fov: number?, estilo: Enum.EasingStyle?, dir: Enum.EasingDirection?)
	seguir = nil
	if tween then
		tween:Cancel()
		tween = nil
	end
	if not t or t <= 0 then
		base.Value = cf
		if fov then
			campo.Value = fov
		end
		return
	end
	local info = TweenInfo.new(t, estilo or Enum.EasingStyle.Quad, dir or Enum.EasingDirection.Out)
	tween = TweenService:Create(base, info, { Value = cf })
	;(tween :: Tween):Play()
	if fov then
		TweenService:Create(campo, info, { Value = fov }):Play()
	end
end

-- fn é chamada a cada quadro e devolve para onde a câmera deve ir.
function Camera.Seguir(fn: (number) -> CFrame?, suave: number?, fov: number?)
	if tween then
		tween:Cancel()
		tween = nil
	end
	seguir = fn
	suavidade = suave or 8
	if fov then
		TweenService:Create(campo, TweenInfo.new(0.5), { Value = fov }):Play()
	end
end

function Camera.Campo(fov: number, t: number)
	TweenService:Create(campo, TweenInfo.new(t), { Value = fov }):Play()
end

function Camera.Tremer(forca: number, t: number)
	if forca >= tremor or os.clock() > tremorFim then
		tremor, tremorTempo, tremorFim = forca, t, os.clock() + t
	end
end

function Camera.Agora(): CFrame
	return if Camera.Ativa then base.Value else cam().CFrame
end

-- Volta para trás do personagem e devolve o controle ao jogador.
function Camera.Soltar(t: number?)
	if not Camera.Ativa then
		return
	end
	vez += 1
	local minha = vez
	local function fim()
		if vez ~= minha then
			return
		end
		Camera.Ativa = false
		seguir = nil
		RunService:UnbindFromRenderStep("PescaCamera")
		local c = cam()
		c.CameraType = Enum.CameraType.Custom
		c.FieldOfView = 70
		local char = Players.LocalPlayer.Character
		local hum = char and char:FindFirstChildOfClass("Humanoid")
		if hum then
			c.CameraSubject = hum
		end
	end
	local char = Players.LocalPlayer.Character
	local raiz = char and char:FindFirstChild("HumanoidRootPart")
	if raiz and t and t > 0 then
		local p = raiz.Position
		Camera.Ir(CFrame.lookAt(p + Vector3.new(0, 7.5, 13), p + Vector3.new(0, 1.5, 0)), t, 70, Enum.EasingStyle.Sine, Enum.EasingDirection.InOut)
		task.delay(t, fim)
	else
		fim()
	end
end

return Camera
