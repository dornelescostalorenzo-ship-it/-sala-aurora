--!nonstrict
--[[
	Simulador de Roblox para testes fora do Studio (roda no Lune).

	• Valida toda propriedade lida/escrita contra a base de reflexão oficial da API.
	• Tem um DataModel para o servidor e um para cada cliente, com replicação entre eles.
	• Relógio virtual: minutos de jogo passam em segundos de teste.
	• Qualquer erro em qualquer thread fica registrado em sim.Erros.
]]
local luau = require("@lune/luau")
local roblox = require("@lune/roblox")
local serde = require("@lune/serde")

local db = roblox.getReflectionDatabase()
local tipo = typeof
local V3, CF, Cor = roblox.Vector3, roblox.CFrame, roblox.Color3
local V2, U2 = roblox.Vector2, roblox.UDim2

local Simulador = {}
Simulador.__index = Simulador

---------------------------------------------------------------------- CLASSES
local classes = {}
local function classe(nome)
	local c = classes[nome]
	if c then
		return c
	end
	local d = db:GetClass(nome)
	if not d then
		error("Unable to create an Instance of type \"" .. tostring(nome) .. "\"", 0)
	end
	local pai = d.Superclass and classe(d.Superclass) or nil
	c = { Nome = nome, Pai = pai, Props = {}, Padrao = {}, Marcas = {}, Eh = { [nome] = true } }
	if pai then
		for k, v in pai.Props do
			c.Props[k] = v
		end
		for k, v in pai.Padrao do
			c.Padrao[k] = v
		end
		for k in pai.Eh do
			c.Eh[k] = true
		end
	end
	for k, p in d.Properties do
		local obsoleta = table.find(p.Tags, "Deprecated") ~= nil
		c.Props[k] = { Tipo = tostring(p.Datatype), Acesso = p.Scriptability, Obsoleta = obsoleta }
	end
	for k, v in d.DefaultProperties do
		c.Padrao[k] = v
	end
	if c.Eh.BasePart and c.Padrao.Material == nil then
		c.Padrao.Material = roblox.Enum.Material.Plastic
	end
	for _, t in d.Tags do
		c.Marcas[t] = true
	end
	classes[nome] = c
	return c
end
Simulador.Classe = classe

local eventos = {
	Instance = { "ChildAdded", "ChildRemoved", "DescendantAdded", "DescendantRemoving", "AncestryChanged", "AttributeChanged", "Changed", "Destroying" },
	BasePart = { "Touched", "TouchEnded" },
	Humanoid = { "Died", "Running", "Jumping", "StateChanged", "HealthChanged", "MoveToFinished", "Seated", "FreeFalling", "Swimming", "Touched" },
	Players = { "PlayerAdded", "PlayerRemoving" },
	Player = { "CharacterAdded", "CharacterRemoving", "CharacterAppearanceLoaded", "Chatted", "Idled" },
	RunService = { "Heartbeat", "Stepped", "RenderStepped", "PreRender", "PreAnimation", "PreSimulation", "PostSimulation" },
	RemoteEvent = { "OnServerEvent", "OnClientEvent" },
	UnreliableRemoteEvent = { "OnServerEvent", "OnClientEvent" },
	BindableEvent = { "Event" },
	GuiObject = { "InputBegan", "InputChanged", "InputEnded", "MouseEnter", "MouseLeave", "SelectionGained", "SelectionLost" },
	GuiButton = { "Activated", "MouseButton1Click", "MouseButton1Down", "MouseButton1Up" },
	TextBox = { "Focused", "FocusLost" },
	UserInputService = { "InputBegan", "InputChanged", "InputEnded", "LastInputTypeChanged", "TouchTap", "JumpRequest", "WindowFocused", "WindowFocusReleased" },
	ProximityPrompt = { "Triggered", "TriggerEnded", "PromptShown", "PromptHidden", "PromptButtonHoldBegan", "PromptButtonHoldEnded" },
	ClickDetector = { "MouseClick" },
	Tween = { "Completed" },
	TweenBase = { "Completed" },
	Sound = { "Ended", "Loaded", "Stopped", "Played", "DidLoop", "Paused", "Resumed" },
	MarketplaceService = { "PromptGamePassPurchaseFinished", "PromptProductPurchaseFinished" },
	Camera = { "InterpolationFinished" },
	Tool = { "Activated", "Deactivated", "Equipped", "Unequipped" },
	CollectionService = {},
	GuiService = { "MenuOpened", "MenuClosed" },
}
local eventoDe = {}
local function temEvento(c, nome)
	local chave = c.Nome
	local e = eventoDe[chave]
	if not e then
		e = {}
		local k = c
		while k do
			for _, n in eventos[k.Nome] or {} do
				e[n] = true
			end
			k = k.Pai
		end
		eventoDe[chave] = e
	end
	return e[nome]
end

---------------------------------------------------------------------- SINAIS
local Conexao = { __type = "RBXScriptConnection" }
Conexao.__index = Conexao
function Conexao:Disconnect()
	self.Connected = false
	local i = table.find(self._s._c, self)
	if i then
		table.remove(self._s._c, i)
	end
end

local Sinal = { __type = "RBXScriptSignal" }
Sinal.__index = function(_, k)
	return Sinal[k] or error(tostring(k) .. " is not a valid member of RBXScriptSignal", 2)
end
local function novoSinal(mundo, nome)
	return setmetatable({ _m = mundo, _n = nome, _c = {} }, Sinal)
end
function Sinal:Connect(fn)
	assert(type(fn) == "function", "Attempt to connect failed: Passed value is not a function")
	local con = setmetatable({ Connected = true, _s = self, _f = fn }, Conexao)
	table.insert(self._c, con)
	return con
end
function Sinal:Once(fn)
	local con
	con = self:Connect(function(...)
		con:Disconnect()
		fn(...)
	end)
	return con
end
function Sinal:Wait()
	local th = coroutine.running()
	local m = self._m
	local con
	con = self:Connect(function(...)
		con:Disconnect()
		m:rodar(th, ...)
	end)
	return coroutine.yield()
end
local function disparar(sinal, ...)
	if #sinal._c == 0 then
		return
	end
	local m = sinal._m
	for _, con in table.clone(sinal._c) do
		if con.Connected then
			if m.Adiado then
				table.insert(m._fila, { con, table.pack(...) })
			else
				m:rodar(coroutine.create(con._f), ...)
			end
		end
	end
end
Simulador.Disparar = disparar

---------------------------------------------------------------------- VALORES
local inst = {} -- metatable de Instance
local ehInst
local function typeofSim(v)
	if type(v) == "table" then
		local mt = getmetatable(v)
		if mt == inst then
			return "Instance"
		elseif type(mt) == "table" and rawget(mt, "__type") then
			return rawget(mt, "__type")
		end
		return "table"
	end
	return tipo(v)
end
Simulador.typeof = typeofSim
function ehInst(v)
	return type(v) == "table" and getmetatable(v) == inst
end

local function finito(n)
	return n == n and n ~= math.huge and n ~= -math.huge
end
local function finitoV3(v)
	return finito(v.X) and finito(v.Y) and finito(v.Z)
end

local simples = {
	Bool = "boolean", Vector3 = "Vector3", Vector2 = "Vector2", CFrame = "CFrame", OptionalCFrame = "CFrame", Color3 = "Color3",
	Color3uint8 = "Color3", UDim = "UDim", UDim2 = "UDim2", Rect = "Rect", BrickColor = "BrickColor", NumberRange = "NumberRange",
	NumberSequence = "NumberSequence", ColorSequence = "ColorSequence", Font = "Font", PhysicalProperties = "PhysicalProperties",
	Faces = "Faces", Axes = "Axes", Ray = "Ray", Region3 = "Region3", Content = "Content",
}
local function converter(valor, dt, onde)
	local t = typeofSim(valor)
	if dt:sub(1, 5) == "Enum." then
		local nome = dt:sub(6)
		if t == "EnumItem" then
			if tostring(valor.EnumType) ~= nome and tostring(valor.EnumType) ~= dt then
				error(`{onde}: esperava {dt}, recebi {valor}`, 0)
			end
			return valor
		elseif t == "string" then
			return roblox.Enum[nome][valor]
		elseif t == "number" then
			for _, item in roblox.Enum[nome]:GetEnumItems() do
				if item.Value == valor then
					return item
				end
			end
		end
	elseif dt == "Float32" or dt == "Float64" or dt == "Int32" or dt == "Int64" then
		if t == "number" then
			if valor ~= valor then
				error(`{onde}: NaN`, 0)
			end
			return valor
		end
	elseif dt == "String" or dt == "ContentId" or dt == "BinaryString" then
		if t == "string" then
			return valor
		elseif t == "number" then
			return tostring(valor)
		end
	elseif dt == "Ref" then
		if valor == nil or t == "Instance" then
			return valor
		end
	elseif simples[dt] then
		if simples[dt] == t then
			if t == "CFrame" and not (finitoV3(valor.Position) and finitoV3(valor.LookVector)) then
				error(`{onde}: CFrame com NaN/inf ({valor})`, 0)
			elseif t == "Vector3" and not finitoV3(valor) and not onde:find("Force") and not onde:find("Torque") then
				error(`{onde}: Vector3 com NaN/inf ({valor})`, 0)
			end
			return valor
		elseif valor == nil and (dt == "OptionalCFrame" or dt == "PhysicalProperties") then
			return nil
		end
	else
		return valor
	end
	error(`{onde}: Unable to assign property. {dt} expected, got {t}`, 0)
end

local tiposAtributo = {}
for t in ("string boolean number UDim UDim2 BrickColor Color3 Vector2 Vector3 CFrame NumberSequence ColorSequence NumberRange Rect Font EnumItem"):gmatch("%S+") do
	tiposAtributo[t] = true
end

---------------------------------------------------------------------- INSTÂNCIAS
local metodos = {} -- por classe
local lerEspecial, escreverEspecial = {}, {}

local function metodoDe(c, nome)
	while c do
		local m = metodos[c.Nome]
		if m and m[nome] then
			return m[nome]
		end
		c = c.Pai
	end
	return nil
end
local function especialDe(tabela, c, nome)
	while c do
		local m = tabela[c.Nome]
		if m and m[nome] then
			return m[nome]
		end
		c = c.Pai
	end
	return nil
end
Simulador.Metodos = metodos
Simulador.LerEspecial = lerEspecial
Simulador.EscreverEspecial = escreverEspecial

local contador = 0
local function novaInst(mundo, nomeClasse, nome)
	contador += 1
	local c = classe(nomeClasse)
	return setmetatable({
		_ = { c = c, m = mundo, p = { Name = nome or nomeClasse }, f = {}, a = {}, t = {}, s = {}, id = contador, pai = nil },
	}, inst)
end

local function caminho(i)
	local partes = {}
	while i and not i._.raiz do
		table.insert(partes, 1, i._.p.Name)
		i = i._.pai
	end
	return table.concat(partes, ".")
end

local function sinalDe(i, nome)
	local s = i._.s[nome]
	if not s then
		s = novoSinal(i._.m, nome)
		i._.s[nome] = s
	end
	return s
end
local function avisar(i, nome, ...)
	local s = i._.s[nome]
	if s then
		disparar(s, ...)
	end
end

local function lerProp(i, k)
	local d = i._
	local p = d.p
	local v = p[k]
	if v ~= nil then
		return v
	end
	return d.c.Padrao[k]
end

function inst.__index(i, k)
	local d = rawget(i, "_")
	local c = d.c
	if k == "Parent" then
		return d.pai
	elseif k == "ClassName" then
		return c.Nome
	end
	local esp = especialDe(lerEspecial, c, k)
	if esp then
		return esp(i)
	end
	local prop = c.Props[k]
	if prop and prop.Acesso ~= "None" and prop.Acesso ~= "Write" then
		if prop.Obsoleta then
			d.m:avisar(`propriedade obsoleta lida: {c.Nome}.{k}`)
		end
		return lerProp(i, k)
	end
	local m = metodoDe(c, k)
	if m then
		return m
	end
	if temEvento(c, k) then
		return sinalDe(i, k)
	end
	for _, f in d.f do
		if f._.p.Name == k then
			return f
		end
	end
	error(`{k} is not a valid member of {c.Nome} "{caminho(i)}"`, 2)
end

local function definirPai(i, novo)
	local d = i._
	if d.pai == novo then
		return
	end
	if d.destruido and novo ~= nil then
		error(`The Parent property of {d.p.Name} is locked, current parent: NULL, new parent {novo._.p.Name}`, 0)
	end
	if novo == i then
		error(`Attempt to set {caminho(i)} as its own parent`, 0)
	end
	local x = novo
	while x do
		if x == i then
			error(`Attempt to set parent of {caminho(i)} to {caminho(novo)} would result in circular reference`, 0)
		end
		x = x._.pai
	end
	local m = d.m
	local velho = d.pai
	local desc = { i }
	do
		local n = 1
		while n <= #desc do
			for _, f in desc[n]._.f do
				table.insert(desc, f)
			end
			n += 1
		end
	end
	if velho then
		local a = velho
		while a do
			if a._.s.DescendantRemoving then
				for _, x2 in desc do
					avisar(a, "DescendantRemoving", x2)
				end
			end
			a = a._.pai
		end
		table.remove(velho._.f, table.find(velho._.f, i) :: number)
		avisar(velho, "ChildRemoved", i)
	end
	d.pai = novo
	if novo then
		table.insert(novo._.f, i)
		avisar(novo, "ChildAdded", i)
		local a = novo
		while a do
			if a._.s.DescendantAdded then
				for _, x2 in desc do
					avisar(a, "DescendantAdded", x2)
				end
			end
			a = a._.pai
		end
	end
	for _, x2 in desc do
		if x2._.s.AncestryChanged then
			avisar(x2, "AncestryChanged", i, novo)
		end
	end
	if d.s["prop:Parent"] then
		disparar(d.s["prop:Parent"])
	end
	if m.AoMudarPai then
		m.AoMudarPai(i, velho, novo)
	end
end

local function escreverProp(i, k, v, forcado)
	local d = i._
	local antigo = lerProp(i, k)
	if antigo == v and d.p[k] ~= nil then
		return
	end
	d.p[k] = v
	if d.s["prop:" .. k] then
		disparar(d.s["prop:" .. k])
	end
	if d.s.Changed then
		disparar(d.s.Changed, k)
	end
	if d.m.AoMudarProp and not forcado then
		d.m.AoMudarProp(i, k, v)
	end
end
Simulador.EscreverProp = escreverProp

function inst.__newindex(i, k, v)
	local d = rawget(i, "_")
	local c = d.c
	if k == "Parent" then
		if v ~= nil and not ehInst(v) then
			error(`invalid argument #3 to Parent (Instance expected, got {typeofSim(v)})`, 2)
		end
		if v and v._.m ~= d.m then
			error("TESTE: instância de outro mundo usada como Parent", 2)
		end
		local ok, e = pcall(definirPai, i, v)
		if not ok then
			error(e, 2)
		end
		return
	end
	if d.c.Nome == "RemoteFunction" or d.c.Nome == "BindableFunction" or d.c.Nome == "MarketplaceService" or d.c.Nome == "ProximityPromptService" then
		if k == "OnServerInvoke" or k == "OnClientInvoke" or k == "OnInvoke" or k == "ProcessReceipt" then
			rawset(d, k, v)
			return
		end
	end
	local prop = c.Props[k]
	if not prop or prop.Acesso == "None" then
		error(`{k} is not a valid member of {c.Nome} "{caminho(i)}"`, 2)
	end
	if prop.Acesso == "Read" then
		error(`Unable to assign property {k}. Property is read only ({c.Nome})`, 2)
	end
	if prop.Obsoleta then
		d.m:avisar(`propriedade obsoleta usada: {c.Nome}.{k}`)
	end
	local ok, r = pcall(converter, v, prop.Tipo, `{c.Nome}.{k}`)
	if not ok then
		error(r, 2)
	end
	if r ~= nil and ehInst(r) and r._.m ~= d.m then
		error("TESTE: referência a instância de outro mundo em " .. c.Nome .. "." .. k, 2)
	end
	if k == "Size" and c.Eh.BasePart then
		if r.X > 2048 or r.Y > 2048 or r.Z > 2048 then
			d.m:avisar(`Part.Size acima de 2048: {r}`)
		end
		if r.X <= 0 or r.Y <= 0 or r.Z <= 0 then
			d.m:avisar(`Part.Size <= 0: {r} em {caminho(i)}`)
		end
		r = V3.new(math.clamp(r.X, 0.001, 2048), math.clamp(r.Y, 0.001, 2048), math.clamp(r.Z, 0.001, 2048))
	end
	local esp = especialDe(escreverEspecial, c, k)
	if esp then
		esp(i, r)
		return
	end
	escreverProp(i, k, r)
end
inst.__tostring = function(i)
	return i._.p.Name
end
inst.__type = "Instance"

local function descendentes(i, lista)
	lista = lista or {}
	for _, f in i._.f do
		table.insert(lista, f)
		descendentes(f, lista)
	end
	return lista
end
Simulador.Descendentes = descendentes

local I = {}
metodos.Instance = I
function I:IsA(n)
	return self._.c.Eh[n] == true
end
function I:GetFullName()
	return caminho(self)
end
function I:GetChildren()
	return table.clone(self._.f)
end
function I:GetDescendants()
	return descendentes(self)
end
function I:FindFirstChild(nome, rec)
	assert(type(nome) == "string", "Argument 1 missing or nil")
	for _, f in self._.f do
		if f._.p.Name == nome then
			return f
		end
	end
	if rec then
		for _, f in descendentes(self) do
			if f._.p.Name == nome then
				return f
			end
		end
	end
	return nil
end
function I:FindFirstChildOfClass(n)
	for _, f in self._.f do
		if f._.c.Nome == n then
			return f
		end
	end
	return nil
end
function I:FindFirstChildWhichIsA(n, rec)
	for _, f in self._.f do
		if f._.c.Eh[n] then
			return f
		end
	end
	if rec then
		for _, f in descendentes(self) do
			if f._.c.Eh[n] then
				return f
			end
		end
	end
	return nil
end
function I:FindFirstAncestor(nome)
	local a = self._.pai
	while a do
		if a._.p.Name == nome then
			return a
		end
		a = a._.pai
	end
	return nil
end
function I:FindFirstAncestorOfClass(n)
	local a = self._.pai
	while a do
		if a._.c.Nome == n then
			return a
		end
		a = a._.pai
	end
	return nil
end
function I:FindFirstAncestorWhichIsA(n)
	local a = self._.pai
	while a do
		if a._.c.Eh[n] then
			return a
		end
		a = a._.pai
	end
	return nil
end
function I:IsDescendantOf(o)
	if o == nil then
		return self._.pai == nil
	end
	local a = self._.pai
	while a do
		if a == o then
			return true
		end
		a = a._.pai
	end
	return false
end
function I:IsAncestorOf(o)
	return o:IsDescendantOf(self)
end
function I:WaitForChild(nome, limite)
	local f = self:FindFirstChild(nome)
	if f then
		return f
	end
	local m = self._.m
	local inicio = m.Sim.Tempo
	local avisou = false
	while true do
		m.Env.task.wait()
		f = self:FindFirstChild(nome)
		if f then
			return f
		end
		if limite and m.Sim.Tempo - inicio >= limite then
			return nil
		end
		if not limite and not avisou and m.Sim.Tempo - inicio > 5 then
			avisou = true
			m:erro(`Infinite yield possible on '{caminho(self)}:WaitForChild("{nome}")'`)
		end
	end
end
function I:Destroy()
	local d = self._
	if d.destruido then
		return
	end
	avisar(self, "Destroying")
	definirPai(self, nil)
	d.destruido = true
	for _, f in table.clone(d.f) do
		f:Destroy()
	end
	if not d.m.Adiado then
		for _, s in d.s do
			for _, con in table.clone(s._c) do
				con.Connected = false
			end
			table.clear(s._c)
		end
	else
		local sinais = d.s
		table.insert(d.m._limpar, sinais)
	end
	if d.m.AoDestruir then
		d.m.AoDestruir(self)
	end
end
function I:ClearAllChildren()
	for _, f in table.clone(self._.f) do
		f:Destroy()
	end
end
function I:Clone()
	if lerProp(self, "Archivable") == false then
		return nil
	end
	local mapa = {}
	local function copiar(o)
		if lerProp(o, "Archivable") == false then
			return nil
		end
		local n = novaInst(o._.m, o._.c.Nome)
		mapa[o] = n
		for k, v in o._.p do
			n._.p[k] = v
		end
		for k, v in o._.a do
			n._.a[k] = v
		end
		for k, v in o._.t do
			n._.t[k] = v
		end
		n._.fonte = o._.fonte
		n._.geo = o._.geo
		for _, f in o._.f do
			local nf = copiar(f)
			if nf then
				nf._.pai = n
				table.insert(n._.f, nf)
			end
		end
		return n
	end
	local novo = copiar(self)
	for _, n in mapa do
		for k, v in n._.p do
			if ehInst(v) and mapa[v] then
				n._.p[k] = mapa[v]
			end
		end
	end
	return novo
end
function I:GetAttribute(n)
	return self._.a[n]
end
function I:GetAttributes()
	return table.clone(self._.a)
end
function I:SetAttribute(n, v)
	assert(type(n) == "string" and n:match("^[%w_]+$") and #n <= 100, "nome de atributo inválido: " .. tostring(n))
	if v ~= nil and not tiposAtributo[typeofSim(v)] then
		error(`{typeofSim(v)} is not a supported attribute type ({n})`, 2)
	end
	if type(v) == "number" and v ~= v then
		error("atributo NaN: " .. n, 2)
	end
	if self._.a[n] == v then
		return
	end
	self._.a[n] = v
	if self._.s["atr:" .. n] then
		disparar(self._.s["atr:" .. n])
	end
	avisar(self, "AttributeChanged", n)
	if self._.m.AoMudarAtributo then
		self._.m.AoMudarAtributo(self, n, v)
	end
end
function I:GetAttributeChangedSignal(n)
	return sinalDe(self, "atr:" .. n)
end
function I:GetPropertyChangedSignal(n)
	if n ~= "Parent" and not self._.c.Props[n] then
		error(`{n} is not a valid property name.`, 2)
	end
	return sinalDe(self, "prop:" .. n)
end
function I:AddTag(t)
	if not self._.t[t] then
		self._.t[t] = true
		self._.m:tagMudou(self, t, true)
	end
end
function I:RemoveTag(t)
	if self._.t[t] then
		self._.t[t] = nil
		self._.m:tagMudou(self, t, false)
	end
end
function I:HasTag(t)
	return self._.t[t] == true
end
function I:GetTags()
	local l = {}
	for t in self._.t do
		table.insert(l, t)
	end
	return l
end
function I:GetDebugId()
	return tostring(self._.id)
end

---------------------------------------------------------------------- PEÇAS E MODELOS
local function noMundo3D(i)
	local a = i._.pai
	while a do
		local n = a._.c.Nome
		if n == "Workspace" or n == "WorldModel" then
			return true
		end
		a = a._.pai
	end
	return false
end

-- CFrame real de uma peça, resolvendo Weld/Motor6D quando ela está num mundo físico
local function cframeDe(p, prof)
	prof = prof or 0
	local j = p._.junta
	if j and prof < 40 and j._.pai and lerProp(j, "Enabled") ~= false and noMundo3D(p) then
		local p0 = lerProp(j, "Part0")
		if p0 and p0 ~= p then
			local base = cframeDe(p0, prof + 1)
			local c0, c1 = lerProp(j, "C0"), lerProp(j, "C1")
			local tr = j._.transform or CF.identity
			return base * c0 * tr * c1:Inverse()
		end
	end
	return lerProp(p, "CFrame")
end
Simulador.CFrameDe = cframeDe

lerEspecial.BasePart = {
	CFrame = function(i)
		return cframeDe(i)
	end,
	Position = function(i)
		return cframeDe(i).Position
	end,
	Orientation = function(i)
		local x, y, z = cframeDe(i):ToEulerAnglesYXZ()
		return V3.new(math.deg(x), math.deg(y), math.deg(z))
	end,
	AssemblyLinearVelocity = function(i)
		return i._.vel or V3.zero
	end,
	AssemblyRootPart = function(i)
		return i
	end,
}
escreverEspecial.BasePart = {
	CFrame = function(i, v)
		escreverProp(i, "CFrame", v)
	end,
	Position = function(i, v)
		local cf = cframeDe(i)
		escreverProp(i, "CFrame", CF.new(v) * (cf - cf.Position))
	end,
	Orientation = function(i, v)
		escreverProp(i, "CFrame", CF.new(cframeDe(i).Position) * CF.fromEulerAnglesYXZ(math.rad(v.X), math.rad(v.Y), math.rad(v.Z)))
	end,
	AssemblyLinearVelocity = function(i, v)
		i._.vel = v
	end,
}
local function ligarJunta(i)
	local p1 = lerProp(i, "Part1")
	if i._.p1antiga and i._.p1antiga._.junta == i then
		i._.p1antiga._.junta = nil
	end
	i._.p1antiga = p1
	if p1 and lerProp(i, "Part0") then
		p1._.junta = i
	end
end
escreverEspecial.JointInstance = {
	Part0 = function(i, v)
		escreverProp(i, "Part0", v)
		ligarJunta(i)
	end,
	Part1 = function(i, v)
		escreverProp(i, "Part1", v)
		ligarJunta(i)
	end,
}
lerEspecial.Motor6D = {
	Transform = function(i)
		return i._.transform or CF.identity
	end,
}
escreverEspecial.Motor6D = {
	Transform = function(i, v)
		i._.transform = v
	end,
}
lerEspecial.Attachment = {
	WorldCFrame = function(i)
		local pai = i._.pai
		return (pai and pai:IsA("BasePart") and cframeDe(pai) or CF.identity) * lerProp(i, "CFrame")
	end,
	WorldPosition = function(i)
		local pai = i._.pai
		return ((pai and pai:IsA("BasePart") and cframeDe(pai) or CF.identity) * lerProp(i, "CFrame")).Position
	end,
	Position = function(i)
		return lerProp(i, "CFrame").Position
	end,
}
escreverEspecial.Attachment = {
	Position = function(i, v)
		local cf = lerProp(i, "CFrame")
		escreverProp(i, "CFrame", CF.new(v) * (cf - cf.Position))
	end,
	WorldPosition = function(i, v)
		local pai = i._.pai
		local base = pai and pai:IsA("BasePart") and cframeDe(pai) or CF.identity
		escreverProp(i, "CFrame", CF.new(base:PointToObjectSpace(v)))
	end,
	WorldCFrame = function(i, v)
		local pai = i._.pai
		local base = pai and pai:IsA("BasePart") and cframeDe(pai) or CF.identity
		escreverProp(i, "CFrame", base:ToObjectSpace(v))
	end,
}
metodos.PVInstance = {
	GetPivot = function(i)
		if i:IsA("BasePart") then
			return cframeDe(i)
		end
		local pp = lerProp(i, "PrimaryPart")
		if pp then
			return cframeDe(pp)
		end
		local wp = i._.p.WorldPivotData
		if wp then
			return wp
		end
		local n, soma = 0, V3.zero
		for _, d in descendentes(i) do
			if d:IsA("BasePart") then
				n += 1
				soma += cframeDe(d).Position
			end
		end
		return CF.new(n > 0 and soma / n or V3.zero)
	end,
	PivotTo = function(i, alvo)
		assert(typeofSim(alvo) == "CFrame", "PivotTo: CFrame expected")
		converter(alvo, "CFrame", "PivotTo")
		if i:IsA("BasePart") then
			i.CFrame = alvo
			return
		end
		local atual = i:GetPivot()
		local delta = alvo * atual:Inverse()
		local pecas = {}
		for _, d in descendentes(i) do
			if d:IsA("BasePart") then
				table.insert(pecas, { d, delta * cframeDe(d) })
			end
		end
		for _, par in pecas do
			if not (par[1]._.junta and noMundo3D(par[1])) then
				escreverProp(par[1], "CFrame", par[2])
			else
				par[1]._.p.CFrame = par[2]
			end
		end
		i._.p.WorldPivotData = alvo
	end,
}
metodos.Model = {
	GetExtentsSize = function(i)
		local _, s = i:GetBoundingBox()
		return s
	end,
	GetBoundingBox = function(i)
		local piv = i:GetPivot()
		local mn, mx = V3.one * 1e9, V3.one * -1e9
		for _, d in descendentes(i) do
			if d:IsA("BasePart") then
				local cf, s = piv:ToObjectSpace(cframeDe(d)), lerProp(d, "Size") / 2
				for sx = -1, 1, 2 do
					for sy = -1, 1, 2 do
						for sz = -1, 1, 2 do
							local p = cf * V3.new(s.X * sx, s.Y * sy, s.Z * sz)
							mn = mn:Min(p)
							mx = mx:Max(p)
						end
					end
				end
			end
		end
		return piv * CF.new((mn + mx) / 2), mx - mn
	end,
	MoveTo = function(i, p)
		i:PivotTo(CF.new(p))
	end,
	GetScale = function(i)
		return i._.escala or 1
	end,
}
metodos.BasePart = {
	GetMass = function()
		return 1
	end,
	SetNetworkOwner = function() end,
	ApplyImpulse = function() end,
	GetTouchingParts = function()
		return {}
	end,
}
metodos.Terrain = {
	FillBlock = function(i, cf, tam, mat)
		assert(typeofSim(cf) == "CFrame" and typeofSim(tam) == "Vector3" and typeofSim(mat) == "EnumItem", "FillBlock: argumentos")
		i._.blocos = i._.blocos or {}
		table.insert(i._.blocos, { cf, tam, mat })
	end,
	FillRegion = function() end,
	Clear = function(i)
		i._.blocos = {}
	end,
	SetMaterialColor = function() end,
}
metodos.ParticleEmitter = {
	Emit = function(i, n)
		assert(type(n) == "number" or n == nil)
		i._.emitidas = (i._.emitidas or 0) + (n or 16)
	end,
	Clear = function() end,
}
metodos.Trail = { Clear = function() end }
metodos.Sound = {
	Play = function(i)
		i._.tocou = (i._.tocou or 0) + 1
		escreverProp(i, "Playing", true, true)
		i._.m.SonsTocados = (i._.m.SonsTocados or 0) + 1
	end,
	Stop = function(i)
		escreverProp(i, "Playing", false, true)
	end,
	Pause = function(i)
		escreverProp(i, "Playing", false, true)
	end,
	Resume = function() end,
}
lerEspecial.Sound = {
	IsLoaded = function()
		return true
	end,
	IsPlaying = function(i)
		return lerProp(i, "Playing") == true
	end,
	TimeLength = function()
		return 2
	end,
	PlaybackLoudness = function()
		return 0
	end,
}

---------------------------------------------------------------------- GUI
lerEspecial.LayerCollector = {
	AbsoluteSize = function(i)
		return i._.m.Tela or V2.new(1280, 720)
	end,
	AbsolutePosition = function()
		return V2.zero
	end,
}
lerEspecial.GuiObject = {
	AbsoluteSize = function(i)
		return i._.m:tamanhoGui(i)
	end,
	AbsolutePosition = function(i)
		local _, p = i._.m:tamanhoGui(i)
		return p
	end,
}
metodos.GuiObject = {
	TweenPosition = function()
		error("TESTE: use TweenService", 2)
	end,
}
metodos.TextBox = {
	CaptureFocus = function() end,
	ReleaseFocus = function(i, enter)
		disparar(sinalDe(i, "FocusLost"), enter == true)
	end,
	IsFocused = function()
		return false
	end,
}

---------------------------------------------------------------------- HUMANOIDE
local function hrpDe(h)
	return h._.pai and h._.pai:FindFirstChild("HumanoidRootPart")
end
lerEspecial.Humanoid = {
	MoveDirection = function(i)
		return i._.dir or V3.zero
	end,
	RootPart = function(i)
		return hrpDe(i)
	end,
	FloorMaterial = function()
		return roblox.Enum.Material.Grass
	end,
}
escreverEspecial.Humanoid = {
	Health = function(i, v)
		local antes = lerProp(i, "Health") or 100
		escreverProp(i, "Health", v)
		if v <= 0 and antes > 0 then
			avisar(i, "Died")
		end
	end,
}
metodos.Humanoid = {
	MoveTo = function(i, p)
		i._.alvo = p
	end,
	Move = function(i, d)
		i._.dir = d
	end,
	UnequipTools = function() end,
	EquipTool = function() end,
	GetState = function()
		return roblox.Enum.HumanoidStateType.Running
	end,
	ChangeState = function() end,
	SetStateEnabled = function() end,
	TakeDamage = function(i, n)
		i.Health = (lerProp(i, "Health") or 100) - n
	end,
	GetAppliedDescription = function() end,
}

---------------------------------------------------------------------- MUNDOS
local Mundo = {}
Mundo.__index = Mundo

function Mundo:avisar(texto)
	self.Sim.Avisos[texto] = (self.Sim.Avisos[texto] or 0) + 1
end
function Mundo:erro(texto)
	table.insert(self.Sim.Erros, `[{self.Nome} t={string.format("%.2f", self.Sim.Tempo)}] {texto}`)
	if self.Sim.MostrarErros then
		print("ERRO", self.Sim.Erros[#self.Sim.Erros])
	end
end
function Mundo:rodar(th, ...)
	if self._mortas[th] then
		return
	end
	if coroutine.status(th) == "dead" then
		return
	end
	self._prof += 1
	local ok, e = coroutine.resume(th, ...)
	self._prof -= 1
	if not ok then
		self:erro(tostring(e) .. "\n" .. debug.traceback(th))
	end
	if self._prof == 0 then
		self:esvaziar()
	end
end
function Mundo:esvaziar()
	if self._esvaziando then
		return
	end
	self._esvaziando = true
	local n = 0
	while #self._fila > 0 do
		n += 1
		if n > 200 then
			self:erro("Maximum event re-entrancy depth exceeded (fila de eventos não termina)")
			table.clear(self._fila)
			break
		end
		local lote = self._fila
		self._fila = {}
		for _, e in lote do
			if e[1] == "thread" then
				self:rodar(e[2], table.unpack(e[3], 1, e[3].n))
			elseif e[1].Connected then
				self:rodar(coroutine.create(e[1]._f), table.unpack(e[2], 1, e[2].n))
			end
		end
	end
	for _, sinais in self._limpar do
		for _, s in sinais do
			for _, con in table.clone(s._c) do
				con.Connected = false
			end
			table.clear(s._c)
		end
	end
	table.clear(self._limpar)
	self._esvaziando = false
end
function Mundo:dormir(ate, th, tipoEspera, args)
	local lista = self._esperas
	local item = { ate, th, tipoEspera, args, self.Sim.Tempo }
	local a, b = 1, #lista + 1
	while a < b do
		local m = (a + b) // 2
		if lista[m][1] <= ate then
			a = m + 1
		else
			b = m
		end
	end
	table.insert(lista, a, item)
end
function Mundo:acordar()
	local agora = self.Sim.Tempo + 1e-9
	local lista = self._esperas
	local n = 0
	while lista[n + 1] and lista[n + 1][1] <= agora do
		n += 1
	end
	if n == 0 then
		return
	end
	local prontos = table.move(lista, 1, n, 1, {})
	self._esperas = table.move(lista, n + 1, #lista, 1, {})
	for _, item in prontos do
		if item[3] == "wait" then
			self:rodar(item[2], self.Sim.Tempo - item[5])
		else
			self:rodar(item[2], table.unpack(item[4], 1, item[4].n))
		end
	end
end
function Mundo:tagMudou(i, tag, entrou)
	local s = (entrou and self._tagEntrou or self._tagSaiu)[tag]
	if s then
		disparar(s, i)
	end
	if self.AoMudarTag then
		self.AoMudarTag(i, tag, entrou)
	end
end
-- tamanho aproximado de um GuiObject (sem UIListLayout), suficiente para o código do jogo
function Mundo:tamanhoGui(i)
	local pai = i._.pai
	local ps, pp
	if pai and pai:IsA("GuiObject") then
		ps, pp = self:tamanhoGui(pai)
	else
		ps, pp = self.Tela or V2.new(1280, 720), V2.zero
	end
	local s, p, a = lerProp(i, "Size") or U2.new(), lerProp(i, "Position") or U2.new(), lerProp(i, "AnchorPoint") or V2.zero
	local w, h = ps.X * s.X.Scale + s.X.Offset, ps.Y * s.Y.Scale + s.Y.Offset
	return V2.new(w, h), V2.new(pp.X + ps.X * p.X.Scale + p.X.Offset - a.X * w, pp.Y + ps.Y * p.Y.Scale + p.Y.Offset - a.Y * h)
end

---------------------------------------------------------------------- AMBIENTE LUAU
local Aleatorio = { __type = "Random" }
Aleatorio.__index = Aleatorio
local function misturar(s)
	-- mulberry32
	s = (s + 0x6D2B79F5) % 4294967296
	local t = bit32.bxor(s, bit32.rshift(s, 15))
	local a, b = t, bit32.bor(1, s)
	t = (((a % 65536) * b) + ((bit32.rshift(a, 16) * b) % 65536) * 65536) % 4294967296
	local u = bit32.bxor(t, bit32.rshift(t, 7))
	local c = bit32.bor(61, t)
	local m = (((u % 65536) * c) + ((bit32.rshift(u, 16) * c) % 65536) * 65536) % 4294967296
	t = bit32.bxor(t, (t + m) % 4294967296)
	return s, bit32.bxor(t, bit32.rshift(t, 14)) / 4294967296
end
function Aleatorio:NextNumber(a, b)
	local s, r = misturar(self._s)
	local s2, r2 = misturar(s)
	self._s = s2
	local v = (r + r2 / 4294967296) % 1
	if a then
		return a + (b - a) * v
	end
	return v
end
function Aleatorio:NextInteger(a, b)
	assert(a <= b, "NextInteger: intervalo vazio")
	return math.floor(a + self:NextNumber() * (b - a + 1))
end
function Aleatorio:NextUnitVector()
	local z = self:NextNumber(-1, 1)
	local t = self:NextNumber(0, math.pi * 2)
	local r = math.sqrt(1 - z * z)
	return V3.new(r * math.cos(t), r * math.sin(t), z)
end
function Aleatorio:Shuffle(t)
	for i = #t, 2, -1 do
		local j = self:NextInteger(1, i)
		t[i], t[j] = t[j], t[i]
	end
end
function Aleatorio:Clone()
	return setmetatable({ _s = self._s }, Aleatorio)
end

local InfoTween = { __type = "TweenInfo" }
InfoTween.__index = InfoTween

local ParamsRaio = { __type = "RaycastParams" }
ParamsRaio.__index = ParamsRaio
function ParamsRaio:AddToFilter() end

local estilos = {}
do
	local pi = math.pi
	estilos.Linear = function(x)
		return x
	end
	estilos.Sine = function(x)
		return 1 - math.cos(x * pi / 2)
	end
	estilos.Quad = function(x)
		return x * x
	end
	estilos.Cubic = function(x)
		return x ^ 3
	end
	estilos.Quart = function(x)
		return x ^ 4
	end
	estilos.Quint = function(x)
		return x ^ 5
	end
	estilos.Exponential = function(x)
		return x == 0 and 0 or 2 ^ (10 * x - 10)
	end
	estilos.Circular = function(x)
		return 1 - math.sqrt(math.max(0, 1 - x * x))
	end
	estilos.Back = function(x)
		return 2.70158 * x ^ 3 - 1.70158 * x * x
	end
	estilos.Elastic = function(x)
		if x == 0 or x == 1 then
			return x
		end
		return -(2 ^ (10 * x - 10)) * math.sin((x * 10 - 10.75) * (2 * pi) / 3)
	end
	estilos.Bounce = function(x)
		x = 1 - x
		local r
		if x < 1 / 2.75 then
			r = 7.5625 * x * x
		elseif x < 2 / 2.75 then
			x -= 1.5 / 2.75
			r = 7.5625 * x * x + 0.75
		elseif x < 2.5 / 2.75 then
			x -= 2.25 / 2.75
			r = 7.5625 * x * x + 0.9375
		else
			x -= 2.625 / 2.75
			r = 7.5625 * x * x + 0.984375
		end
		return 1 - r
	end
end
local function curva(a, estilo, direcao)
	local f = estilos[estilo.Name] or estilos.Linear
	if direcao.Name == "In" then
		return f(a)
	elseif direcao.Name == "Out" then
		return 1 - f(1 - a)
	end
	if a < 0.5 then
		return f(a * 2) / 2
	end
	return 1 - f((1 - a) * 2) / 2
end
local function interpolar(a, b, t)
	local tp = typeofSim(a)
	if tp == "number" then
		return a + (b - a) * t
	elseif tp == "Vector3" or tp == "Vector2" or tp == "CFrame" or tp == "Color3" or tp == "UDim2" then
		return a:Lerp(b, t)
	elseif tp == "UDim" then
		return roblox.UDim.new(a.Scale + (b.Scale - a.Scale) * t, math.round(a.Offset + (b.Offset - a.Offset) * t))
	elseif tp == "boolean" or tp == "EnumItem" then
		return t >= 1 and b or a
	end
	error("TweenService: tipo não suportado " .. tp)
end

metodos.TweenService = {
	GetValue = function(_, a, estilo, direcao)
		return curva(a, estilo, direcao)
	end,
	Create = function(s, alvo, info, metas)
		assert(ehInst(alvo), "TweenService:Create: Instance expected, got " .. typeofSim(alvo))
		assert(typeofSim(info) == "TweenInfo", "TweenService:Create: TweenInfo expected")
		assert(type(metas) == "table", "TweenService:Create: tabela de metas")
		for k, v in metas do
			local p = alvo._.c.Props[k] or error(`TweenService:Create no property named '{k}' for object '{alvo._.p.Name}' ({alvo._.c.Nome})`, 2)
			local tp = typeofSim(v)
			local ok = converter(v, p.Tipo, "Tween " .. k)
			assert(ok ~= nil)
			if tp == "ColorSequence" or tp == "NumberSequence" or tp == "string" or tp == "Font" then
				error(`TweenService:Create property named '{k}' cannot be tweened due to type`, 2)
			end
		end
		local t = novaInst(s._.m, "Tween")
		t._.alvo, t._.info, t._.metas = alvo, info, metas
		return t
	end,
}
metodos.TweenBase = {
	Play = function(t)
		local m = t._.m
		local ini = {}
		for k in t._.metas do
			ini[k] = t._.alvo[k]
		end
		t._.ini, t._.t0, t._.rodando = ini, m.Sim.Tempo, true
		m._tweens[t] = true
		-- um tween novo cancela o anterior na mesma propriedade
		for outro in m._tweens do
			if outro ~= t and outro._.alvo == t._.alvo then
				for k in t._.metas do
					if outro._.metas[k] ~= nil then
						outro._.ignorar = outro._.ignorar or {}
						outro._.ignorar[k] = true
					end
				end
			end
		end
	end,
	Cancel = function(t)
		if t._.rodando then
			t._.rodando = false
			t._.m._tweens[t] = nil
			disparar(sinalDe(t, "Completed"), roblox.Enum.PlaybackState.Cancelled)
		end
	end,
	Pause = function(t)
		t._.m._tweens[t] = nil
	end,
}
function Mundo:tweens()
	local agora = self.Sim.Tempo
	local prontos = {}
	for t in self._tweens do
		table.insert(prontos, t)
	end
	table.sort(prontos, function(a, b)
		return a._.id < b._.id
	end)
	for _, t in prontos do
		local d = t._
		local info = d.info
		local passado = agora - d.t0 - info.DelayTime
		if passado >= 0 and not d.alvo._.destruido then
			local ciclo = info.Time * (info.Reverses and 2 or 1)
			local total = ciclo * (info.RepeatCount + 1)
			local fim = info.RepeatCount >= 0 and passado >= total
			local a
			if fim then
				a = info.Reverses and 0 or 1
			else
				local x = info.Time > 0 and (passado % ciclo) / info.Time or 1
				a = x > 1 and 2 - x or x
			end
			local c = curva(a, info.EasingStyle, info.EasingDirection)
			for k, v in d.metas do
				if not (d.ignorar and d.ignorar[k]) then
					d.alvo[k] = interpolar(d.ini[k], v, c)
				end
			end
			if fim then
				d.rodando = false
				self._tweens[t] = nil
				disparar(sinalDe(t, "Completed"), roblox.Enum.PlaybackState.Completed)
			end
		elseif d.alvo._.destruido then
			self._tweens[t] = nil
		end
	end
	self:esvaziar()
end

metodos.RunService = {
	IsServer = function(i)
		return i._.m.Servidor
	end,
	IsClient = function(i)
		return not i._.m.Servidor
	end,
	IsStudio = function(i)
		return i._.m.Sim.Studio
	end,
	IsRunning = function()
		return true
	end,
	BindToRenderStep = function(i, nome, prioridade, fn)
		assert(not i._.m.Servidor, "RenderStepped só no cliente")
		assert(type(nome) == "string" and type(prioridade) == "number" and type(fn) == "function")
		i._.m._render[nome] = { prioridade, fn }
	end,
	UnbindFromRenderStep = function(i, nome)
		if not i._.m._render[nome] then
			i._.m:erro("UnbindFromRenderStep: nada ligado com o nome " .. nome)
		end
		i._.m._render[nome] = nil
	end,
}
metodos.Debris = {
	AddItem = function(i, x, t)
		assert(ehInst(x), "Debris: Instance expected")
		local m = i._.m
		m.Env.task.delay(t or 10, function()
			x:Destroy()
		end)
	end,
}
metodos.HttpService = {
	GenerateGUID = function(_, chaves)
		local s = ("xxxxxxxx-xxxx-4xxx-yxxx-xxxxxxxxxxxx"):gsub("[xy]", function()
			return string.format("%x", math.random(0, 15))
		end)
		return chaves == false and s or "{" .. s .. "}"
	end,
	JSONEncode = function(_, v)
		return serde.encode("json", v)
	end,
	JSONDecode = function(_, s)
		return serde.decode("json", s)
	end,
}
metodos.CollectionService = {
	GetTagged = function(i, tag)
		local l = {}
		for _, d in descendentes(i._.m.game) do
			if d._.t[tag] then
				table.insert(l, d)
			end
		end
		return l
	end,
	AddTag = function(_, x, t)
		x:AddTag(t)
	end,
	RemoveTag = function(_, x, t)
		x:RemoveTag(t)
	end,
	HasTag = function(_, x, t)
		return x:HasTag(t)
	end,
	GetInstanceAddedSignal = function(i, tag)
		local m = i._.m
		m._tagEntrou[tag] = m._tagEntrou[tag] or novoSinal(m, tag)
		return m._tagEntrou[tag]
	end,
	GetInstanceRemovedSignal = function(i, tag)
		local m = i._.m
		m._tagSaiu[tag] = m._tagSaiu[tag] or novoSinal(m, tag)
		return m._tagSaiu[tag]
	end,
}
metodos.Workspace = {
	BulkMoveTo = function(_, pecas, cfs)
		assert(#pecas == #cfs, "BulkMoveTo: listas de tamanhos diferentes")
		for i, p in pecas do
			p.CFrame = cfs[i]
		end
	end,
	GetServerTimeNow = function(i)
		return i._.m.Sim.Epoca + i._.m.Sim.Tempo
	end,
	Raycast = function(i, origem, dir)
		-- só o chão, no nível 0
		if dir.Y < 0 and origem.Y > 0 and origem.Y + dir.Y < 0 then
			local t = origem.Y / -dir.Y
			return { Position = origem + dir * t, Normal = V3.yAxis, Instance = i, Distance = dir.Magnitude * t, Material = roblox.Enum.Material.Grass }
		end
		return nil
	end,
	GetPartBoundsInBox = function()
		return {}
	end,
}
-- posição do sol pela conta da biblioteca G3D (aproximação: aqui só importa ter uma luz coerente)
local function sol(l, lua: boolean)
	local a = 2 * math.pi * l.ClockTime / 24 + (if lua then math.pi else 0)
	local s = V3.new(math.sin(a), -math.cos(a), 0)
	local g = math.rad(23.5 - l.GeographicLatitude)
	return CF.fromAxisAngle(V3.new(-s.Y, s.X, 0), g) * s
end
metodos.Lighting = {
	GetSunDirection = function(i)
		return sol(i, false)
	end,
	GetMoonDirection = function(i)
		return sol(i, true)
	end,
}
metodos.WorldRoot = {
	GetPartBoundsInBox = function()
		return {}
	end,
}
metodos.Players = {
	GetPlayers = function(i)
		local l = {}
		for _, f in i._.f do
			if f._.c.Nome == "Player" then
				table.insert(l, f)
			end
		end
		return l
	end,
	GetPlayerByUserId = function(i, id)
		for _, p in i:GetPlayers() do
			if p._.p.UserId == id then
				return p
			end
		end
		return nil
	end,
	GetPlayerFromCharacter = function(i, c)
		for _, p in i:GetPlayers() do
			if p._.p.Character == c then
				return p
			end
		end
		return nil
	end,
	GetUserThumbnailAsync = function()
		return "rbxasset://textures/ui/GuiImagePlaceholder.png", true
	end,
	GetNameFromUserIdAsync = function(_, id)
		return "Jogador" .. id
	end,
}
lerEspecial.Players = {
	LocalPlayer = function(i)
		return i._.m.JogadorLocal
	end,
	MaxPlayers = function()
		return 8
	end,
}
metodos.Player = {
	Kick = function(i, msg)
		i._.m.Sim.Expulsos[i._.p.Name] = msg or true
		i._.m.Sim:sair(i._.p.Name)
	end,
	LoadCharacter = function(i)
		i._.m.Sim:nascer(i)
	end,
	LoadCharacterAsync = function(i)
		i._.m.Sim:nascer(i)
	end,
	GetNetworkPing = function()
		return 0.05
	end,
	IsInGroup = function()
		return false
	end,
	GetRankInGroup = function()
		return 0
	end,
	GetMouse = function(i)
		return { X = 640, Y = 360 }
	end,
	RequestStreamAroundAsync = function() end,
	DistanceFromCharacter = function()
		return 0
	end,
}
metodos.UserInputService = {
	GetMouseLocation = function(i)
		return i._.m.Mouse or V2.new(640, 360)
	end,
	IsKeyDown = function()
		return false
	end,
	IsMouseButtonPressed = function()
		return false
	end,
	GetLastInputType = function(i)
		return i._.m.Toque and roblox.Enum.UserInputType.Touch or roblox.Enum.UserInputType.MouseButton1
	end,
	GetFocusedTextBox = function()
		return nil
	end,
}
lerEspecial.UserInputService = {
	TouchEnabled = function(i)
		return i._.m.Toque == true
	end,
	KeyboardEnabled = function(i)
		return not i._.m.Toque
	end,
	MouseEnabled = function(i)
		return not i._.m.Toque
	end,
	GamepadEnabled = function()
		return false
	end,
}
metodos.ContextActionService = {
	BindAction = function(i, nome, fn)
		i._.m._acoes[nome] = fn
	end,
	BindActionAtPriority = function(i, nome, fn)
		i._.m._acoes[nome] = fn
	end,
	UnbindAction = function(i, nome)
		i._.m._acoes[nome] = nil
	end,
}
metodos.GuiService = {
	GetGuiInset = function()
		return V2.new(0, 58), V2.zero
	end,
	IsTenFootInterface = function()
		return false
	end,
}
metodos.StarterGui = {
	SetCore = function() end,
	SetCoreGuiEnabled = function() end,
	GetCoreGuiEnabled = function()
		return true
	end,
}
metodos.SoundService = {
	PlayLocalSound = function(_, s)
		assert(ehInst(s) and s:IsA("Sound"))
	end,
}
metodos.ContentProvider = { PreloadAsync = function() end }
metodos.TextService = {
	GetTextSize = function(_, texto, tam, _, limite)
		return V2.new(math.min(#texto * tam * 0.5, limite and limite.X or 1e5), tam)
	end,
}
metodos.MarketplaceService = {
	UserOwnsGamePassAsync = function(i, _, id)
		assert(type(id) == "number" and id > 0, "id de passe inválido")
		return i._.m.Sim.PassesComprados[id] == true
	end,
	PromptGamePassPurchase = function() end,
	GetProductInfo = function()
		return { PriceInRobux = 99, Name = "Passe" }
	end,
}
metodos.BadgeService = {
	AwardBadge = function() end,
}
metodos.Camera = {
	WorldToViewportPoint = function(i, p)
		local cf = lerProp(i, "CFrame")
		local l = cf:PointToObjectSpace(p)
		local tela = i._.m.Tela or V2.new(1280, 720)
		local f = 1 / math.tan(math.rad(lerProp(i, "FieldOfView")) / 2)
		local z = -l.Z
		local zz = math.max(z, 0.01)
		local x = (l.X * f / zz) * tela.Y / 2 + tela.X / 2
		local y = (-l.Y * f / zz) * tela.Y / 2 + tela.Y / 2
		return V3.new(x, y, z), z > 0 and x >= 0 and x <= tela.X and y >= 0 and y <= tela.Y
	end,
	ViewportPointToRay = function(i, x, y)
		local tela = i._.m.Tela or V2.new(1280, 720)
		local cf = lerProp(i, "CFrame")
		local f = math.tan(math.rad(lerProp(i, "FieldOfView")) / 2)
		local d = V3.new((x - tela.X / 2) / (tela.Y / 2) * f, -(y - tela.Y / 2) / (tela.Y / 2) * f, -1)
		return { Origin = cf.Position, Direction = cf:VectorToWorldSpace(d).Unit }
	end,
	ScreenPointToRay = function(i, x, y)
		return i:ViewportPointToRay(x, y)
	end,
}
metodos.Camera.WorldToScreenPoint = metodos.Camera.WorldToViewportPoint
lerEspecial.Camera = {
	ViewportSize = function(i)
		return i._.m.Tela or V2.new(1280, 720)
	end,
}
metodos.TextChatService = {}
metodos.TextChannel = {
	DisplaySystemMessage = function(i, txt)
		assert(type(txt) == "string")
		table.insert(i._.m.Sim.Chat, txt)
	end,
	SendAsync = function() end,
}

---------------------------------------------------------------------- DATA STORE
local Loja = {}
Loja.__index = Loja
local function clonar(v)
	if type(v) == "table" then
		local n = {}
		for k, x in v do
			n[k] = clonar(x)
		end
		return n
	end
	return v
end
local function conferirSalvavel(v, onde, vistos)
	vistos = vistos or {}
	local t = typeofSim(v)
	if t == "table" then
		assert(not vistos[v], "DataStore: tabela cíclica em " .. onde)
		vistos[v] = true
		local n, temTexto, temNumero = 0, false, false
		for k, x in v do
			if type(k) == "number" then
				temNumero = true
				n += 1
			elseif type(k) == "string" then
				temTexto = true
			else
				error("DataStore: chave inválida em " .. onde, 0)
			end
			conferirSalvavel(x, onde .. "." .. tostring(k), vistos)
		end
		assert(not (temTexto and temNumero), "DataStore: tabela mista em " .. onde)
		assert(not temNumero or n == #v, "DataStore: vetor com buracos em " .. onde)
	elseif t == "number" then
		assert(v == v and v ~= math.huge and v ~= -math.huge, "DataStore: número inválido em " .. onde)
	elseif t ~= "string" and t ~= "boolean" and t ~= "nil" then
		error(`DataStore: tipo {t} não pode ser salvo em {onde}`, 0)
	end
end
function Loja:_demora()
	local sim = self._m.Sim
	if sim.FalharDataStore then
		error("502: API Services rejected request with error. HTTP 500", 0)
	end
	self._m.Env.task.wait(0.05)
end
function Loja:GetAsync(k)
	self:_demora()
	return clonar(self._d[k])
end
function Loja:SetAsync(k, v)
	assert(#k <= 50, "chave longa")
	conferirSalvavel(v, "raiz")
	self:_demora()
	self._d[k] = clonar(v)
	self._m.Sim.Escritas += 1
end
function Loja:UpdateAsync(k, fn)
	assert(#k <= 50, "chave longa")
	self:_demora()
	local novo = fn(clonar(self._d[k]))
	if novo == nil then
		return nil
	end
	conferirSalvavel(novo, "raiz")
	assert(#serde.encode("json", novo) < 4e6, "dado acima de 4 MB")
	self._d[k] = clonar(novo)
	self._m.Sim.Escritas += 1
	return clonar(novo)
end
function Loja:RemoveAsync(k)
	self._d[k] = nil
end
function Loja:GetSortedAsync(cresc, n)
	self:_demora()
	local l = {}
	for k, v in self._d do
		assert(type(v) == "number" and v % 1 == 0, "OrderedDataStore só aceita inteiros")
		table.insert(l, { key = k, value = v })
	end
	table.sort(l, function(a, b)
		if cresc then
			return a.value < b.value
		end
		return a.value > b.value
	end)
	while #l > n do
		table.remove(l)
	end
	return {
		GetCurrentPage = function()
			return l
		end,
		IsFinished = true,
	}
end
metodos.DataStoreService = {
	GetDataStore = function(i, nome)
		if i._.m.Sim.SemApi then
			error("You must publish this place to the web to access DataStore.", 0)
		end
		local s = i._.m.Sim
		s.Lojas[nome] = s.Lojas[nome] or {}
		return setmetatable({ _d = s.Lojas[nome], _m = i._.m }, Loja)
	end,
	GetOrderedDataStore = function(i, nome)
		return i:GetDataStore("ord:" .. nome)
	end,
	GetRequestBudgetForRequestType = function()
		return 100
	end,
}

---------------------------------------------------------------------- REMOTES
local function copiarArgs(sim, de, para, v, prof)
	prof = prof or 0
	assert(prof < 40, "Remote: tabela profunda demais/cíclica")
	local t = typeofSim(v)
	if t == "Instance" then
		if v._.m == para then
			return v
		end
		return sim:traduzir(v, para)
	elseif t == "table" then
		local n = {}
		local temNumero, temTexto, cont = false, false, 0
		for k, x in v do
			if type(k) == "number" then
				temNumero = true
				cont += 1
			elseif type(k) == "string" then
				temTexto = true
			else
				error(`Remote: chave do tipo {typeofSim(k)} vira texto na rede`, 0)
			end
			n[k] = copiarArgs(sim, de, para, x, prof + 1)
		end
		assert(not (temNumero and temTexto), "Remote: tabela mista perde dados na rede")
		assert(not temNumero or cont == #v, "Remote: vetor com buracos perde dados na rede")
		return n
	elseif t == "function" or t == "thread" then
		error("Remote: função/thread não passa pela rede", 0)
	end
	return v
end
local function pacote(sim, de, para, ...)
	local a = table.pack(...)
	for i = 1, a.n do
		a[i] = copiarArgs(sim, de, para, a[i])
	end
	return a
end
metodos.RemoteEvent = {
	FireServer = function(i, ...)
		local m = i._.m
		assert(not m.Servidor, "FireServer só no cliente")
		local sim = m.Sim
		local srv = sim.MundoServidor
		local a = pacote(sim, m, srv, ...)
		local jog = sim:traduzir(m.JogadorLocal, srv)
		local rem = sim:traduzir(i, srv)
		table.insert(sim.ParaServidor, function()
			if jog and rem and jog._.pai then
				disparar(sinalDe(rem, "OnServerEvent"), jog, table.unpack(a, 1, a.n))
			end
		end)
	end,
	FireClient = function(i, jog, ...)
		local m = i._.m
		assert(m.Servidor, "FireClient só no servidor")
		assert(ehInst(jog) and jog._.c.Nome == "Player", "FireClient: player argument must be a Player object")
		local sim = m.Sim
		local alvo = sim.Clientes[jog._.p.Name]
		if not alvo then
			return
		end
		local a = pacote(sim, m, alvo, ...)
		alvo:receber(function()
			local rem = sim:traduzir(i, alvo)
			if rem then
				disparar(sinalDe(rem, "OnClientEvent"), table.unpack(a, 1, a.n))
			else
				alvo:erro("RemoteEvent ainda não replicado: " .. caminho(i))
			end
		end)
	end,
	FireAllClients = function(i, ...)
		local m = i._.m
		for _, p in m.game:GetService("Players"):GetPlayers() do
			i:FireClient(p, ...)
		end
	end,
}
metodos.UnreliableRemoteEvent = metodos.RemoteEvent
metodos.RemoteFunction = {
	InvokeServer = function(i, ...)
		local m = i._.m
		local sim = m.Sim
		local srv = sim.MundoServidor
		local a = pacote(sim, m, srv, ...)
		local jog = sim:traduzir(m.JogadorLocal, srv)
		local rem = sim:traduzir(i, srv)
		local th = coroutine.running()
		table.insert(sim.ParaServidor, function()
			srv:rodar(coroutine.create(function()
				local cb = rawget(rem._, "OnServerInvoke")
				local r
				if cb then
					r = table.pack(pcall(cb, jog, table.unpack(a, 1, a.n)))
					if not r[1] then
						srv:erro(tostring(r[2]))
					end
				else
					srv:erro("OnServerInvoke ausente em " .. caminho(rem))
					r = { false, "sem callback", n = 2 }
				end
				local b = r[1] and pacote(sim, srv, m, table.unpack(r, 2, r.n)) or { n = 0 }
				m:receber(function()
					m:rodar(th, table.unpack(b, 1, b.n))
				end)
			end))
		end)
		return coroutine.yield()
	end,
}
metodos.BindableEvent = {
	Fire = function(i, ...)
		disparar(sinalDe(i, "Event"), ...)
	end,
}

---------------------------------------------------------------------- DATAMODEL
local servicos = {
	"Workspace", "Players", "Lighting", "ReplicatedStorage", "ReplicatedFirst", "ServerScriptService", "ServerStorage", "StarterGui",
	"StarterPack", "StarterPlayer", "SoundService", "TextChatService", "RunService", "TweenService", "Debris", "HttpService",
	"CollectionService", "UserInputService", "ContextActionService", "GuiService", "DataStoreService", "MarketplaceService",
	"ContentProvider", "TextService", "BadgeService", "ProximityPromptService", "Teams", "MaterialService", "MessagingService",
	"MemoryStoreService", "TeleportService", "AnalyticsService", "PolicyService", "PhysicsService", "HapticService", "VRService",
	"SocialService", "LocalizationService", "GroupService", "AssetService", "AvatarEditorService", "PathfindingService", "Chat",
}
metodos.DataModel = {
	BindToClose = function(i, fn)
		table.insert(i._.m._fechar, fn)
	end,
	IsLoaded = function()
		return true
	end,
}
lerEspecial.DataModel = {
	CreatorId = function(i)
		return i._.m.Sim.CriadorId
	end,
	CreatorType = function()
		return roblox.Enum.CreatorType.User
	end,
	PlaceId = function()
		return 1
	end,
	JobId = function(i)
		return i._.m.Sim.JobId
	end,
	PrivateServerOwnerId = function()
		return 0
	end,
	PlaceVersion = function()
		return 1
	end,
	GameId = function()
		return 1
	end,
}
metodos.ServiceProvider = {
	GetService = function(i, nome)
		for _, f in i._.f do
			if f._.c.Nome == nome then
				return f
			end
		end
		if db:GetClass(nome) and db:GetClass(nome).Tags and table.find(db:GetClass(nome).Tags, "Service") then
			local s = novaInst(i._.m, nome)
			s._.pai = i
			table.insert(i._.f, s)
			return s
		end
		error(`'{nome}' is not a valid Service name`, 2)
	end,
	FindService = function(i, nome)
		return i:GetService(nome)
	end,
}

local creaveis -- classes que Instance.new aceita
---------------------------------------------------------------------- MALHAS (EditableMesh)
local MalhaEditavel = { __type = "EditableMesh" }
MalhaEditavel.__index = MalhaEditavel
local function tresIds(ids, lista, onde)
	if type(ids) ~= "table" or #ids ~= 3 then
		error(onde .. ": esperava 3 ids", 3)
	end
	for _, id in ids do
		if lista[id] == nil then
			error(`{onde}: id inválido {tostring(id)}`, 3)
		end
	end
end
local function ponto3(v, onde)
	local t = type(v)
	if t == "vector" then
		if v ~= v then
			error(onde .. ": NaN", 3)
		end
		return v
	end
	if typeofSim(v) ~= "Vector3" or not finitoV3(v) then
		error(onde .. ": Vector3 esperado", 3)
	end
	return vector.create(v.X, v.Y, v.Z)
end
function MalhaEditavel:_vivo()
	if self._morta then
		error("The EditableMesh has been destroyed", 3)
	end
end
function MalhaEditavel:AddVertex(p)
	self:_vivo()
	table.insert(self.P, ponto3(p, "AddVertex"))
	if #self.P > 60000 then
		error("EditableMesh: limite de 60000 vértices", 2)
	end
	return #self.P
end
function MalhaEditavel:AddNormal(n)
	self:_vivo()
	table.insert(self.N, ponto3(n, "AddNormal"))
	return #self.N
end
function MalhaEditavel:AddColor(c, alfa)
	self:_vivo()
	if typeofSim(c) ~= "Color3" or type(alfa) ~= "number" then
		error("AddColor: Color3 e alpha esperados", 2)
	end
	table.insert(self.C, vector.create(c.R, c.G, c.B))
	return #self.C
end
function MalhaEditavel:AddUV(uv)
	self:_vivo()
	if typeofSim(uv) ~= "Vector2" then
		error("AddUV: Vector2 esperado", 2)
	end
	table.insert(self.U, uv)
	return #self.U
end
function MalhaEditavel:AddTriangle(a, b, c)
	self:_vivo()
	tresIds({ a, b, c }, self.P, "AddTriangle")
	if a == b or b == c or a == c then
		error("AddTriangle: vértices repetidos", 2)
	end
	table.insert(self.F, { a, b, c })
	if #self.F > 20000 then
		error("EditableMesh: limite de 20000 triângulos", 2)
	end
	return #self.F
end
for _, d in { { "SetFaceNormals", "N", "fn" }, { "SetFaceColors", "C", "fc" }, { "SetFaceUVs", "U", "fu" } } do
	MalhaEditavel[d[1]] = function(self, f, ids)
		self:_vivo()
		if not self.F[f] then
			error(d[1] .. ": face inválida", 2)
		end
		tresIds(ids, self[d[2]], d[1])
		self.F[f][d[3]] = { ids[1], ids[2], ids[3] }
	end
end
function MalhaEditavel:Destroy()
	if not self._morta then
		self._morta = true
		self._m._malhasVivas -= 1
	end
end
-- geometria pronta: { P, N, C (por canto), Tam }
Simulador.Geometrias = {}
local function congelar(em)
	if em._geo and em._geo.F == #em.F then
		return em._geo
	end
	local lo, hi = vector.create(1e9, 1e9, 1e9), vector.create(-1e9, -1e9, -1e9)
	for _, p in em.P do
		lo, hi = vector.min(lo, p), vector.max(hi, p)
	end
	local geo = { Em = em, F = #em.F, Tam = V3.new(math.max(hi.x - lo.x, 0.001), math.max(hi.y - lo.y, 0.001), math.max(hi.z - lo.z, 0.001)), Meio = (lo + hi) / 2 }
	table.insert(Simulador.Geometrias, geo)
	geo.Id = #Simulador.Geometrias
	em._geo = geo
	return geo
end
local ConteudoSim = { __type = "Content" }
ConteudoSim.__index = ConteudoSim
Simulador.Conteudo = {
	fromObject = function(o)
		if typeofSim(o) ~= "EditableMesh" then
			error("Content.fromObject: esperava EditableMesh, recebi " .. typeofSim(o), 2)
		end
		return setmetatable({ Object = o, Geo = congelar(o) }, ConteudoSim)
	end,
	fromUri = roblox.Content and roblox.Content.fromUri,
	none = roblox.Content and roblox.Content.none,
}
local function dormirUmPouco(m, t)
	m:dormir(m.Sim.Tempo + t, coroutine.running(), "wait")
	coroutine.yield()
end
metodos.AssetService = {
	CreateEditableMesh = function(self)
		local m = self._.m
		if m.Sim.SemMalhas then
			error("EditableMesh APIs are not enabled for this experience", 2)
		end
		-- o cliente tem um orçamento pequeno de malhas abertas ao mesmo tempo
		if (m._malhasVivas or 0) >= 8 then
			return nil
		end
		m._malhasVivas = (m._malhasVivas or 0) + 1
		m._picoMalhas = math.max(m._picoMalhas or 0, m._malhasVivas)
		return setmetatable({ _m = m, P = {}, N = {}, C = {}, U = {}, F = {} }, MalhaEditavel)
	end,
	CreateDataModelContentAsync = function(self, c)
		local m = self._.m
		if m.Sim.SemConteudo then
			error("CreateDataModelContentAsync is not enabled", 2)
		end
		assert(typeofSim(c) == "Content", "CreateDataModelContentAsync: Content esperado")
		dormirUmPouco(m, m.Sim.TempoAssar)
		return setmetatable({ Geo = c.Geo, Fixo = true }, ConteudoSim)
	end,
	CreateMeshPartAsync = function(self, c)
		local m = self._.m
		assert(typeofSim(c) == "Content" and c.Geo, "CreateMeshPartAsync: Content esperado")
		dormirUmPouco(m, m.Sim.TempoAssar)
		if not c.Fixo and c.Object._morta then
			error("CreateMeshPartAsync: EditableMesh destruído", 2)
		end
		local p = novaInst(m, "MeshPart")
		p._.p.Size = c.Geo.Tam
		p._.geo = c.Geo
		return p
	end,
}

local function podeCriar(c)
	return not c.Marcas.NotCreatable and not c.Marcas.Service
end

function Simulador:_novoMundo(nome, servidor)
	local m = setmetatable({
		Nome = nome, Servidor = servidor, Sim = self, _fila = {}, _esperas = {}, _mortas = setmetatable({}, { __mode = "k" }), _prof = 0,
		_tweens = {}, _render = {}, _fechar = {}, _tagEntrou = {}, _tagSaiu = {}, _limpar = {}, _acoes = {}, _receber = {}, _modulos = {},
		Adiado = self.Adiado, Saida = {},
	}, Mundo)
	m.game = novaInst(m, "DataModel", "game")
	m.game._.raiz = true
	for _, s in servicos do
		local i = novaInst(m, s)
		i._.pai = m.game
		table.insert(m.game._.f, i)
	end
	local ws = m.game:GetService("Workspace")
	local terreno = novaInst(m, "Terrain")
	terreno._.pai = ws
	table.insert(ws._.f, terreno)
	ws._.p.Terrain = terreno
	if not servidor then
		local cam = novaInst(m, "Camera")
		cam._.p.CFrame = CF.new(0, 20, 20)
		cam._.p.FieldOfView = 70
		cam._.pai = ws
		table.insert(ws._.f, cam)
		ws._.p.CurrentCamera = cam
	end
	-- canal de chat padrão
	local canais = novaInst(m, "Folder", "TextChannels")
	canais._.pai = m.game:GetService("TextChatService")
	table.insert(canais._.pai._.f, canais)
	local geral = novaInst(m, "TextChannel", "RBXGeneral")
	geral._.pai = canais
	table.insert(canais._.f, geral)
	m:_criarAmbiente()
	return m
end

function Mundo:receber(fn)
	table.insert(self._receber, fn)
end

function Mundo:_criarAmbiente()
	local m = self
	local sim = self.Sim
	local tarefa = {}
	function tarefa.wait(t)
		m:dormir(sim.Tempo + math.max(t or 0, 1e-6), coroutine.running(), "wait")
		return coroutine.yield()
	end
	local function comoThread(f)
		if type(f) == "thread" then
			return f
		end
		assert(type(f) == "function", "task: function or thread expected, got " .. typeofSim(f))
		return coroutine.create(f)
	end
	function tarefa.spawn(f, ...)
		local th = comoThread(f)
		m:rodar(th, ...)
		return th
	end
	function tarefa.defer(f, ...)
		local th = comoThread(f)
		table.insert(m._fila, { "thread", th, table.pack(...) })
		return th
	end
	function tarefa.delay(t, f, ...)
		assert(type(t) == "number", "task.delay: number expected")
		local th = comoThread(f)
		m:dormir(sim.Tempo + math.max(t, 1e-6), th, "delay", table.pack(...))
		return th
	end
	function tarefa.cancel(th)
		assert(type(th) == "thread", "task.cancel: thread expected, got " .. typeofSim(th))
		if coroutine.status(th) == "dead" then
			return
		end
		m._mortas[th] = true
		for i, e in m._esperas do
			if e[2] == th then
				table.remove(m._esperas, i)
				break
			end
		end
		if coroutine.status(th) == "suspended" then
			pcall(coroutine.close, th)
		end
	end
	local Inst = {
		new = function(c, pai)
			local k = classe(c)
			if not podeCriar(k) then
				error(`Unable to create an Instance of type "{c}"`, 2)
			end
			local i = novaInst(m, c)
			if pai ~= nil then
				i.Parent = pai
			end
			return i
		end,
		fromExisting = function(o)
			local n = novaInst(m, o._.c.Nome)
			for a, b in o._.p do
				n._.p[a] = b
			end
			return n
		end,
	}
	local vazio = {}
	local env = {
		game = m.game, Game = m.game, workspace = m.game:GetService("Workspace"), Workspace = m.game:GetService("Workspace"),
		Instance = Inst, typeof = typeofSim, task = tarefa, Enum = roblox.Enum,
		Vector3 = V3, Vector2 = V2, CFrame = CF, Color3 = Cor, UDim2 = U2, UDim = roblox.UDim, Rect = roblox.Rect, Font = roblox.Font,
		BrickColor = roblox.BrickColor, NumberRange = roblox.NumberRange, NumberSequence = roblox.NumberSequence, Ray = roblox.Ray,
		NumberSequenceKeypoint = roblox.NumberSequenceKeypoint, ColorSequence = roblox.ColorSequence, Region3 = roblox.Region3,
		ColorSequenceKeypoint = roblox.ColorSequenceKeypoint, PhysicalProperties = roblox.PhysicalProperties, Faces = roblox.Faces,
		Axes = roblox.Axes, Content = Simulador.Conteudo,
		Random = {
			new = function(s)
				return setmetatable({ _s = math.floor((s or math.random(1, 2147483646)) % 4294967296) }, Aleatorio)
			end,
		},
		TweenInfo = {
			new = function(t, estilo, dir, rep, rev, atraso)
				local i = {
					Time = t or 1, EasingStyle = estilo or roblox.Enum.EasingStyle.Quad, EasingDirection = dir or roblox.Enum.EasingDirection.Out,
					RepeatCount = rep or 0, Reverses = rev or false, DelayTime = atraso or 0,
				}
				assert(typeofSim(i.EasingStyle) == "EnumItem" and typeofSim(i.EasingDirection) == "EnumItem" and type(i.Time) == "number" and type(i.Reverses) == "boolean", "TweenInfo.new: argumentos")
				return setmetatable(i, InfoTween)
			end,
		},
		RaycastParams = {
			new = function()
				return setmetatable({ FilterDescendantsInstances = {}, FilterType = roblox.Enum.RaycastFilterType.Exclude, IgnoreWater = false }, ParamsRaio)
			end,
		},
		OverlapParams = {
			new = function()
				return setmetatable({ FilterDescendantsInstances = {}, MaxParts = 0 }, ParamsRaio)
			end,
		},
		DateTime = {
			now = function()
				local t = sim.Epoca + sim.Tempo
				return { UnixTimestamp = math.floor(t), UnixTimestampMillis = math.floor(t * 1000) }
			end,
		},
		math = math, string = string, table = table, coroutine = coroutine, bit32 = bit32, utf8 = utf8, buffer = buffer,
		debug = debug, vector = vector,
		os = {
			-- com sim.Lentidao, o relógio também anda durante o quadro (tempo real de CPU × Lentidao)
			clock = function()
				if sim.Lentidao > 0 then
					return sim.Tempo + 1000 + math.min((os.clock() - sim._inicioQuadro) * sim.Lentidao, 5)
				end
				return sim.Tempo + 1000
			end,
			time = function(t)
				if t then
					return os.time(t)
				end
				return math.floor(sim.Epoca + sim.Tempo)
			end,
			date = function(f, t)
				return os.date(f, t or math.floor(sim.Epoca + sim.Tempo))
			end,
			difftime = function(a, b)
				return a - b
			end,
		},
		tick = function()
			return sim.Epoca + sim.Tempo
		end,
		time = function()
			return sim.Tempo
		end,
		print = function(...)
			local t = table.pack(...)
			for i = 1, t.n do
				t[i] = tostring(t[i])
			end
			table.insert(m.Saida, table.concat(t, " "))
			if sim.Verboso then
				print("[" .. m.Nome .. "]", table.concat(t, " "))
			end
		end,
		warn = function(...)
			local t = table.pack(...)
			for i = 1, t.n do
				t[i] = tostring(t[i])
			end
			table.insert(sim.AvisosDoJogo, "[" .. m.Nome .. "] " .. table.concat(t, " "))
			if sim.Verboso then
				print("[AVISO " .. m.Nome .. "]", table.concat(t, " "))
			end
		end,
		assert = assert, error = error, pcall = pcall, xpcall = xpcall, select = select, next = next, pairs = pairs, ipairs = ipairs,
		tostring = tostring, tonumber = tonumber, type = type, unpack = table.unpack, setmetatable = setmetatable, getmetatable = getmetatable,
		rawget = rawget, rawset = rawset, rawequal = rawequal, rawlen = rawlen, newproxy = newproxy, _VERSION = _VERSION,
		shared = {}, _G = {},
		settings = function()
			return vazio
		end,
	}
	-- type() de Instance no Roblox é "userdata"
	env.type = function(v)
		if ehInst(v) then
			return "userdata"
		end
		return type(v)
	end
	env.require = function(alvo)
		return m:require(alvo)
	end
	m.Env = env
end

function Mundo:carregar(script)
	local fonte = script._.fonte or lerProp(script, "Source")
	assert(fonte, "script sem código: " .. caminho(script))
	local env = setmetatable({ script = script }, {
		__index = function(_, k)
			local v = self.Env[k]
			if v == nil then
				error(`variável global inexistente: {tostring(k)}`, 2)
			end
			return v
		end,
	})
	return luau.load(luau.compile(fonte, { optimizationLevel = 2, debugLevel = 1 }), { debugName = caminho(script), environment = env, injectGlobals = false, codegenEnabled = true })
end
function Mundo:require(alvo)
	assert(ehInst(alvo) and alvo._.c.Nome == "ModuleScript", "Attempted to call require with invalid argument(s): " .. typeofSim(alvo))
	local cache = self._modulos[alvo]
	if cache then
		if cache == "carregando" then
			error("Requested module was required recursively: " .. caminho(alvo), 2)
		end
		return cache[1]
	end
	self._modulos[alvo] = "carregando"
	local fn = self:carregar(alvo)
	local r = table.pack(fn())
	if r.n ~= 1 then
		error("Module code did not return exactly one value: " .. caminho(alvo), 2)
	end
	self._modulos[alvo] = { r[1] }
	return r[1]
end
function Mundo:executar(script)
	local fn = self:carregar(script)
	self:rodar(coroutine.create(fn))
end

---------------------------------------------------------------------- CARREGAR O PLACE
local function importar(m, orig, destino)
	-- orig: Instance do Lune -> cria equivalente no mundo
	local mapa = {}
	local pendentes = {}
	local function copiar(o, pai)
		local n = novaInst(m, o.ClassName, o.Name)
		mapa[o] = n
		for k, p in n._.c.Props do
			if p.Acesso ~= "None" and k ~= "Name" and k ~= "Parent" and k ~= "ClassName" and k ~= "Archivable" and not p.Obsoleta then
				local ok, v = pcall(function()
					return (o :: any)[k]
				end)
				if ok and v ~= nil then
					if p.Tipo == "Ref" then
						table.insert(pendentes, { n, k, v })
					elseif v ~= n._.c.Padrao[k] then
						n._.p[k] = v
					end
				end
			end
		end
		if o:IsA("LuaSourceContainer") then
			n._.fonte = (o :: any).Source
			n._.p.Source = nil
		end
		for k, v in o:GetAttributes() do
			n._.a[k] = v
		end
		for _, t in o:GetTags() do
			n._.t[t] = true
		end
		n._.pai = pai
		table.insert(pai._.f, n)
		for _, f in o:GetChildren() do
			copiar(f, n)
		end
		return n
	end
	for _, f in orig:GetChildren() do
		if f.ClassName ~= "Terrain" and f.ClassName ~= "Camera" then
			copiar(f, destino)
		end
	end
	for _, r in pendentes do
		if mapa[r[3]] then
			r[1]._.p[r[2]] = mapa[r[3]]
			if r[1]:IsA("JointInstance") and (r[2] == "Part1" or r[2] == "Part0") then
				ligarJunta(r[1])
			end
		end
	end
end
Simulador.Importar = importar

local replicados = { "Workspace", "ReplicatedStorage", "ReplicatedFirst", "Lighting", "StarterGui", "StarterPlayer", "StarterPack", "Players", "SoundService", "Teams" }

function Simulador.novo(opcoes)
	opcoes = opcoes or {}
	local self = setmetatable({
		Tempo = 0, Epoca = opcoes.Epoca or 1780000000, Erros = {}, Avisos = {}, AvisosDoJogo = {}, Chat = {}, Lojas = opcoes.Lojas or {},
		Escritas = 0, Studio = opcoes.Studio == true, CriadorId = opcoes.CriadorId or 1, JobId = opcoes.JobId or "job-1", ParaServidor = {},
		Clientes = {}, Expulsos = {}, PassesComprados = {}, Verboso = opcoes.Verboso, MostrarErros = opcoes.MostrarErros,
		_mapas = {}, SemApi = opcoes.SemApi, FalharDataStore = opcoes.FalharDataStore,
		SemMalhas = opcoes.SemMalhas, SemConteudo = opcoes.SemConteudo, TempoAssar = opcoes.TempoAssar or 0.02, Lentidao = opcoes.Lentidao or 0, _inicioQuadro = os.clock(),
		Adiado = opcoes.Adiado ~= false,
	}, Simulador)
	self.MundoServidor = self:_novoMundo("servidor", true)
	return self
end

function Simulador:carregarPlace(conteudo)
	local jogo = roblox.deserializePlace(conteudo)
	local m = self.MundoServidor
	for _, s in jogo:GetChildren() do
		local ok, destino = pcall(function()
			return m.game:GetService(s.ClassName)
		end)
		if ok then
			for k, p in destino._.c.Props do
				if p.Acesso == "ReadWrite" and k ~= "Name" and not p.Obsoleta and p.Tipo ~= "Ref" then
					local ok2, v = pcall(function()
						return (s :: any)[k]
					end)
					if ok2 and v ~= nil then
						destino._.p[k] = v
					end
				end
			end
			importar(m, s, destino)
		end
	end
	self:_ligarReplicacao()
end

function Simulador:traduzir(i, para)
	if i._.m == para then
		return i
	end
	if para.Servidor then
		return i._.origem
	end
	if i._.m.Servidor then
		local mapa = self._mapas[para]
		return mapa and mapa[i]
	end
	-- cliente -> outro cliente
	return i._.origem and self:traduzir(i._.origem, para)
end

function Simulador:_replicada(i)
	local a = i
	while a do
		if a._.replica ~= nil and a._.pai == i._.m.game then
			return true
		end
		a = a._.pai
	end
	return false
end

function Simulador:_espelhar(i, cliente, paiCliente)
	-- cria no cliente uma cópia de i e de toda a sua árvore
	local mapa = self._mapas[cliente]
	if mapa[i] then
		return mapa[i]
	end
	local refs = {}
	local function copiar(o, pai)
		if o._.c.Nome == "Terrain" then
			mapa[o] = cliente.game:GetService("Workspace")._.p.Terrain
			return mapa[o]
		end
		local n = novaInst(cliente, o._.c.Nome)
		n._.origem = o
		mapa[o] = n
		for k, v in o._.p do
			if ehInst(v) then
				table.insert(refs, { n, k, v })
			else
				n._.p[k] = v
			end
		end
		for k, v in o._.a do
			n._.a[k] = v
		end
		for t in o._.t do
			n._.t[t] = true
		end
		n._.fonte = o._.fonte
		n._.pai = pai
		table.insert(pai._.f, n)
		for _, f in o._.f do
			if not (o._.c.Nome == "Player" and (f._.c.Nome == "PlayerGui" or f._.c.Nome == "Backpack") and o._.p.Name ~= cliente.Nome) then
				copiar(f, n)
			end
		end
		return n
	end
	local n = copiar(i, paiCliente)
	for _, r in refs do
		local alvo = mapa[r[3]]
		if alvo then
			r[1]._.p[r[2]] = alvo
			if r[1]:IsA("JointInstance") then
				ligarJunta(r[1])
			end
		else
			cliente._refsPendentes = cliente._refsPendentes or {}
			table.insert(cliente._refsPendentes, r)
		end
	end
	return n
end

function Simulador:_ligarReplicacao()
	local srv = self.MundoServidor
	for _, nome in replicados do
		srv.game:GetService(nome)._.replica = true
	end
	srv.AoMudarPai = function(i, _, novo)
		for _, cli in self.Clientes do
			local dentro = novo ~= nil and self:_replicada(i)
			cli:receber(function()
				local mapa = self._mapas[cli]
				local c = mapa[i]
				if dentro then
					local pc = i._.pai and mapa[i._.pai]
					if c and c._.destruido then
						return
					end
					if not c then
						if pc and i._.pai then
							local n = self:_espelhar(i, cli, pc)
							cli:_anunciar(n, pc)
						end
					elseif pc and c._.pai ~= pc then
						definirPai(c, pc)
					end
				elseif c and not c._.destruido then
					c:Destroy()
					mapa[i] = nil
				end
			end)
		end
	end
	srv.AoDestruir = function(i)
		for _, cli in self.Clientes do
			cli:receber(function()
				local mapa = self._mapas[cli]
				local c = mapa[i]
				if c then
					mapa[i] = nil
					c:Destroy()
				end
			end)
		end
	end
	srv.AoMudarProp = function(i, k, v)
		if next(self.Clientes) == nil then
			return
		end
		for _, cli in self.Clientes do
			do -- a posição vinda do dono entra direto em _.p, então aqui só passam mudanças do servidor
				cli:receber(function()
					local c = self._mapas[cli][i]
					if c and not c._.destruido then
						local valor = v
						if ehInst(v) then
							valor = self._mapas[cli][v]
							if valor == nil then
								return
							end
						end
						escreverProp(c, k, valor)
						if c:IsA("JointInstance") and (k == "Part1" or k == "Part0") then
							ligarJunta(c)
						end
						if k == "Character" and valor then
							avisar(c, "CharacterAdded", valor)
						end
						if k == "Playing" and v then
							cli.SonsTocados = (cli.SonsTocados or 0) + 1
						end
					end
				end)
			end
		end
	end
	srv.AoMudarAtributo = function(i, n, v)
		for _, cli in self.Clientes do
			cli:receber(function()
				local c = self._mapas[cli][i]
				if c and not c._.destruido then
					c:SetAttribute(n, v)
				end
			end)
		end
	end
	srv.AoMudarTag = function(i, t, entrou)
		for _, cli in self.Clientes do
			cli:receber(function()
				local c = self._mapas[cli][i]
				if c and not c._.destruido then
					if entrou then
						c:AddTag(t)
					else
						c:RemoveTag(t)
					end
				end
			end)
		end
	end
end
function Mundo:_anunciar(n, pai)
	-- dispara os eventos de criação de uma árvore recém-replicada
	avisar(pai, "ChildAdded", n)
	local lista = { n }
	descendentes(n, lista)
	local a = pai
	while a do
		if a._.s.DescendantAdded then
			for _, x in lista do
				avisar(a, "DescendantAdded", x)
			end
		end
		a = a._.pai
	end
	for _, x in lista do
		for t in x._.t do
			self:tagMudou(x, t, true)
		end
		if x._.c.Nome == "Player" then
			avisar(self.game:GetService("Players"), "PlayerAdded", x)
		end
	end
end

---------------------------------------------------------------------- PERSONAGENS E JOGADORES
local function peca(m, nome, tam, pos, pai)
	local p = novaInst(m, "Part", nome)
	p._.p.Size = tam
	p._.p.CFrame = CF.new(pos)
	p.Parent = pai
	return p
end
local function motor(m, nome, p0, p1, c0, c1)
	local j = novaInst(m, "Motor6D", nome)
	j._.p.C0, j._.p.C1 = c0, c1
	j._.p.Part0, j._.p.Part1 = p0, p1
	j.Parent = p1
	ligarJunta(j)
	return j
end

function Simulador:nascer(jog)
	local m = self.MundoServidor
	local velho = jog._.p.Character
	if velho then
		avisar(jog, "CharacterRemoving", velho)
		velho:Destroy()
	end
	local ws = m.game:GetService("Workspace")
	local c = novaInst(m, "Model", jog._.p.Name)
	local ponto = jog._.p.RespawnLocation
	local cf
	if ponto and ponto._.pai then
		cf = cframeDe(ponto) + V3.new(0, 3.5, 0)
	else
		local s
		for _, d in descendentes(ws) do
			if d._.c.Nome == "SpawnLocation" and lerProp(d, "Enabled") then
				s = d
				break
			end
		end
		cf = s and cframeDe(s) + V3.new(0, 3.5, 0) or CF.new(0, 5, 0)
	end
	local v = V3.new
	local hrp = peca(m, "HumanoidRootPart", v(2, 2, 1), cf.Position, c)
	hrp._.p.CFrame = cf
	hrp._.p.Transparency = 1
	hrp._.dono = jog._.p.Name
	local r15 = {
		{ "LowerTorso", v(2, 0.4, 1), "Root", "HumanoidRootPart", CF.new(0, -1, 0), CF.new(0, -0.2, 0) },
		{ "UpperTorso", v(2, 1.6, 1), "Waist", "LowerTorso", CF.new(0, 0.2, 0), CF.new(0, -0.8, 0) },
		{ "Head", v(1.2, 1.2, 1.2), "Neck", "UpperTorso", CF.new(0, 0.8, 0), CF.new(0, -0.6, 0) },
		{ "RightUpperArm", v(1, 1.17, 1), "RightShoulder", "UpperTorso", CF.new(1, 0.56, 0), CF.new(-0.5, 0.4, 0) },
		{ "RightLowerArm", v(1, 1.05, 1), "RightElbow", "RightUpperArm", CF.new(0, -0.33, 0), CF.new(0, 0.26, 0) },
		{ "RightHand", v(1, 0.3, 1), "RightWrist", "RightLowerArm", CF.new(0, -0.5, 0), CF.new(0, 0.12, 0) },
		{ "LeftUpperArm", v(1, 1.17, 1), "LeftShoulder", "UpperTorso", CF.new(-1, 0.56, 0), CF.new(0.5, 0.4, 0) },
		{ "LeftLowerArm", v(1, 1.05, 1), "LeftElbow", "LeftUpperArm", CF.new(0, -0.33, 0), CF.new(0, 0.26, 0) },
		{ "LeftHand", v(1, 0.3, 1), "LeftWrist", "LeftLowerArm", CF.new(0, -0.5, 0), CF.new(0, 0.12, 0) },
		{ "RightUpperLeg", v(1, 1.22, 1), "RightHip", "LowerTorso", CF.new(0.5, -0.2, 0), CF.new(0, 0.42, 0) },
		{ "RightLowerLeg", v(1, 1.19, 1), "RightKnee", "RightUpperLeg", CF.new(0, -0.4, 0), CF.new(0, 0.38, 0) },
		{ "RightFoot", v(1, 0.3, 1), "RightAnkle", "RightLowerLeg", CF.new(0, -0.55, 0), CF.new(0, 0.1, 0) },
		{ "LeftUpperLeg", v(1, 1.22, 1), "LeftHip", "LowerTorso", CF.new(-0.5, -0.2, 0), CF.new(0, 0.42, 0) },
		{ "LeftLowerLeg", v(1, 1.19, 1), "LeftKnee", "LeftUpperLeg", CF.new(0, -0.4, 0), CF.new(0, 0.38, 0) },
		{ "LeftFoot", v(1, 0.3, 1), "LeftAnkle", "LeftLowerLeg", CF.new(0, -0.55, 0), CF.new(0, 0.1, 0) },
	}
	for _, d in r15 do
		local p = peca(m, d[1], d[2], cf.Position, c)
		motor(m, d[3], c:FindFirstChild(d[4]), p, d[5], d[6])
	end
	local garra = novaInst(m, "Attachment", "RightGripAttachment")
	garra._.p.CFrame = CF.new(0, -0.15, 0) * CF.Angles(-math.pi / 2, 0, 0)
	garra.Parent = c:FindFirstChild("RightHand")
	local h = novaInst(m, "Humanoid")
	h._.p.Health, h._.p.MaxHealth, h._.p.WalkSpeed = 100, 100, 16
	h._.p.RigType = roblox.Enum.HumanoidRigType.R15
	h.Parent = c
	local an = novaInst(m, "Animator")
	an.Parent = h
	c._.p.PrimaryPart = hrp
	c.Parent = ws
	escreverProp(jog, "Character", c)
	avisar(jog, "CharacterAdded", c)
	m:esvaziar()
	h._.s.Died = h._.s.Died or novoSinal(m, "Died")
	h._.s.Died:Connect(function()
		m.Env.task.wait(3)
		if jog._.pai and lerProp(m.game:GetService("Players"), "CharacterAutoLoads") ~= false then
			self:nascer(jog)
		end
	end)
	return c
end

function Simulador:entrar(nome, id, opcoes)
	opcoes = opcoes or {}
	local srv = self.MundoServidor
	local cli = self:_novoMundo(nome, false)
	cli.Tela = opcoes.Tela or V2.new(1280, 720)
	cli.Toque = opcoes.Toque
	self._mapas[cli] = {}
	local mapa = self._mapas[cli]
	-- estado inicial
	for _, s in replicados do
		local de, para = srv.game:GetService(s), cli.game:GetService(s)
		mapa[de] = para
		para._.origem = de
		for k, v in de._.p do
			if not ehInst(v) then
				para._.p[k] = v
			end
		end
		for k, v in de._.a do
			para._.a[k] = v
		end
		for _, f in de._.f do
			if f._.c.Nome ~= "Camera" then
				self:_espelhar(f, cli, para)
			end
		end
	end
	for _, r in cli._refsPendentes or {} do
		if mapa[r[3]] then
			r[1]._.p[r[2]] = mapa[r[3]]
		end
	end
	self.Clientes[nome] = cli
	local jog = novaInst(srv, "Player", nome)
	jog._.p.UserId, jog._.p.DisplayName = id, nome
	jog._.p.LocaleId = "pt-br"
	local gui = novaInst(srv, "PlayerGui")
	gui._.pai = jog
	table.insert(jog._.f, gui)
	local ps = novaInst(srv, "PlayerScripts")
	ps._.pai = jog
	table.insert(jog._.f, ps)
	jog._.pai = srv.game:GetService("Players")
	table.insert(jog._.pai._.f, jog)
	local espelho = self:_espelhar(jog, cli, mapa[jog._.pai])
	cli.JogadorLocal = espelho
	for outroNome, outro in self.Clientes do
		if outroNome ~= nome then
			outro:receber(function()
				local pc = self._mapas[outro][jog._.pai]
				if pc and jog._.pai then
					local n = self:_espelhar(jog, outro, pc)
					outro:_anunciar(n, pc)
				end
			end)
		end
	end
	avisar(srv.game:GetService("Players"), "PlayerAdded", jog)
	srv:esvaziar()
	if lerProp(srv.game:GetService("Players"), "CharacterAutoLoads") ~= false then
		srv:rodar(coroutine.create(function()
			self:nascer(jog)
		end))
	end
	-- scripts do cliente
	local function rodarEm(pasta, destino)
		for _, f in pasta._.f do
			local n = f:Clone()
			n.Parent = destino
			local function ligar(x)
				if x._.c.Nome == "LocalScript" and lerProp(x, "Enabled") ~= false then
					cli:executar(x)
				end
				for _, y in table.clone(x._.f) do
					ligar(y)
				end
			end
			ligar(n)
		end
	end
	cli:receber(function()
		local sp = cli.game:GetService("StarterPlayer"):FindFirstChildOfClass("StarterPlayerScripts")
		if sp then
			rodarEm(sp, espelho:FindFirstChildOfClass("PlayerScripts"))
		end
	end)
	return jog, cli
end

function Simulador:sair(nome)
	local cli = self.Clientes[nome]
	if not cli then
		return
	end
	local srv = self.MundoServidor
	local jogs = srv.game:GetService("Players")
	local jog = jogs:FindFirstChild(nome)
	self.Clientes[nome] = nil
	if jog then
		avisar(jogs, "PlayerRemoving", jog)
		srv:esvaziar()
		if jog._.p.Character then
			jog._.p.Character:Destroy()
		end
		jog:Destroy()
	end
end

function Simulador:iniciar()
	-- roda os scripts do servidor
	local srv = self.MundoServidor
	for _, d in descendentes(srv.game:GetService("ServerScriptService")) do
		if d._.c.Nome == "Script" and lerProp(d, "Enabled") ~= false then
			srv:executar(d)
		end
	end
end

function Simulador:fechar()
	local srv = self.MundoServidor
	for _, fn in srv._fechar do
		srv:rodar(coroutine.create(fn))
	end
end

---------------------------------------------------------------------- PASSO
local function andar(m, dt, dono)
	-- anda em linha reta até o alvo de Humanoid:MoveTo
	for _, p in m.game:GetService("Players"):GetPlayers() do
		if dono == nil or p._.p.Name == dono then
			local c = p._.p.Character
			local h = c and c:FindFirstChildOfClass("Humanoid")
			local hrp = c and c:FindFirstChild("HumanoidRootPart")
			if h and hrp and h._.alvo and not lerProp(hrp, "Anchored") then
				local cf = lerProp(hrp, "CFrame")
				local d = (h._.alvo - cf.Position) * V3.new(1, 0, 1)
				local passo = (lerProp(h, "WalkSpeed") or 16) * dt
				if d.Magnitude <= passo then
					h._.alvo = nil
					h._.dir = V3.zero
					escreverProp(hrp, "CFrame", cf + d)
					avisar(h, "MoveToFinished", true)
				else
					h._.dir = d.Unit
					local np = cf.Position + d.Unit * passo
					escreverProp(hrp, "CFrame", CF.lookAt(np, np + d))
				end
			end
		end
	end
end

function Simulador:passo(dt)
	self._inicioQuadro = os.clock()
	dt = dt or 1 / 30
	self.Tempo += dt
	local srv = self.MundoServidor
	-- rede: cliente -> servidor
	local lote = self.ParaServidor
	self.ParaServidor = {}
	for _, fn in lote do
		fn()
		srv:esvaziar()
	end
	local mundos = { srv }
	for _, c in self.Clientes do
		table.insert(mundos, c)
	end
	for _, m in mundos do
		-- rede: servidor -> cliente
		if not m.Servidor then
			local r = m._receber
			m._receber = {}
			for _, fn in r do
				fn()
			end
			m:esvaziar()
		end
		m:tweens()
		local rs = m.game:GetService("RunService")
		if not m.Servidor then
			local l = {}
			for nome, x in m._render do
				table.insert(l, { x[1], x[2], nome })
			end
			table.sort(l, function(a, b)
				if a[1] == b[1] then
					return a[3] < b[3]
				end
				return a[1] < b[1]
			end)
			for _, x in l do
				if m._render[x[3]] then
					m:rodar(coroutine.create(x[2]), dt)
				end
			end
			avisar(rs, "PreRender", dt)
			avisar(rs, "RenderStepped", dt)
		end
		avisar(rs, "PreAnimation", dt)
		avisar(rs, "PreSimulation", dt)
		avisar(rs, "Stepped", self.Tempo, dt)
		m:esvaziar()
		if not m.Servidor then
			andar(m, dt, m.Nome)
			-- o personagem é do cliente: a posição vai para o servidor
			local c = m.JogadorLocal and m.JogadorLocal._.p.Character
			local hrp = c and c:FindFirstChild("HumanoidRootPart")
			if hrp and hrp._.origem and not hrp._.origem._.destruido and not hrp._.origem._.p.Anchored then
				local cf = hrp._.p.CFrame
				if m._ultimoCF ~= cf then
					m._ultimoCF = cf
					local alvo = hrp._.origem
					-- não devolve ao próprio dono
					alvo._.p.CFrame = cf
					for nome, outro in self.Clientes do
						if nome ~= m.Nome then
							outro:receber(function()
								local x = self._mapas[outro][alvo]
								if x then
									escreverProp(x, "CFrame", cf)
								end
							end)
						end
					end
				end
			end
		end
		avisar(rs, "PostSimulation", dt)
		avisar(rs, "Heartbeat", dt)
		m:esvaziar()
		m:acordar()
		m:esvaziar()
	end
end
-- avança s segundos de jogo; cond() opcional para parar antes
function Simulador:avancar(s, cond, dt)
	dt = dt or 1 / 30
	local fim = self.Tempo + s
	while self.Tempo < fim - 1e-9 do
		self:passo(dt)
		if cond and cond() then
			return true
		end
	end
	return cond == nil
end

---------------------------------------------------------------------- EXPORTAR PARA RENDER
local function num(n)
	return math.floor(n * 1000 + 0.5) / 1000
end
local function corHex(c)
	return string.format("#%02x%02x%02x", math.clamp(math.round(c.R * 255), 0, 255), math.clamp(math.round(c.G * 255), 0, 255), math.clamp(math.round(c.B * 255), 0, 255))
end
function Simulador.exportarPecas(raiz, filtro)
	local saida = {}
	local lista = { raiz }
	descendentes(raiz, lista)
	for _, d in lista do
		if d:IsA("BasePart") and d._.c.Nome ~= "Terrain" and (not filtro or filtro(d)) then
			local tr = lerProp(d, "Transparency") or 0
			if tr < 0.999 or d:FindFirstChildOfClass("SurfaceGui") or d:FindFirstChildOfClass("BillboardGui") then
				local cf = cframeDe(d)
				local s = lerProp(d, "Size")
				local x, y, z, a, b, c, d1, e, f, g, h, i2 = cf:GetComponents()
				local item = {
					c = d._.c.Nome, s = { num(s.X), num(s.Y), num(s.Z) }, m = lerProp(d, "Material").Name, k = corHex(lerProp(d, "Color")),
					t = num(tr), cf = { num(x), num(y), num(z), a, b, c, d1, e, f, g, h, i2 },
					f = d._.c.Props.Shape and lerProp(d, "Shape").Name or nil, mg = d._.geo and d._.geo.Id or nil, r = lerProp(d, "Reflectance") > 0 and num(lerProp(d, "Reflectance")) or nil,
				}
				for _, me in d._.f do
					if me._.c.Nome == "SpecialMesh" then
						local e2, o = lerProp(me, "Scale"), lerProp(me, "Offset")
						item.me = { lerProp(me, "MeshType").Name, num(e2.X), num(e2.Y), num(e2.Z), num(o.X), num(o.Y), num(o.Z) }
					elseif me._.c.Nome == "PointLight" and lerProp(me, "Enabled") ~= false then
						item.l = { corHex(lerProp(me, "Color")), num(lerProp(me, "Range")), num(lerProp(me, "Brightness")) }
					end
				end
				local dono = d._.pai
				local realce = dono and dono:FindFirstChildOfClass("Highlight")
				if realce and lerProp(realce, "Enabled") ~= false then
					item.h = corHex(lerProp(realce, "OutlineColor"))
				end
				for _, g2 in d._.f do
					if g2._.c.Nome == "SurfaceGui" or g2._.c.Nome == "BillboardGui" then
						item.g = item.g or {}
						table.insert(item.g, Simulador.exportarGui(g2))
					end
				end
				table.insert(saida, item)
			end
		end
	end
	return saida
end

-- Grava geometrias de MeshPart: 28 bytes por canto (posição e normal em f32, cor em 4 bytes), com o centro na origem.
-- usadas = { [id] = true }; devolve os bytes e o índice { id → deslocamento, cantos, tamanho original }
function Simulador.exportarGeometrias(usadas): (buffer, { [string]: any })
	local total, indice = 0, {}
	for i, g in Simulador.Geometrias do
		if usadas[i] then
			indice[tostring(i)] = { o = total, n = g.F * 3, t = { g.Tam.X, g.Tam.Y, g.Tam.Z } }
			total += g.F * 84
		end
	end
	local b, o = buffer.create(total), 0
	local cima, branco = vector.create(0, 1, 0), vector.create(1, 1, 1)
	for i, g in Simulador.Geometrias do
		if not usadas[i] then
			continue
		end
		local em = g.Em
		for j = 1, g.F do
			local f = em.F[j]
			for k = 1, 3 do
				local p, n, c = em.P[f[k]] - g.Meio, f.fn and em.N[f.fn[k]] or cima, f.fc and em.C[f.fc[k]] or branco
				buffer.writef32(b, o, p.x)
				buffer.writef32(b, o + 4, p.y)
				buffer.writef32(b, o + 8, p.z)
				buffer.writef32(b, o + 12, n.x)
				buffer.writef32(b, o + 16, n.y)
				buffer.writef32(b, o + 20, n.z)
				buffer.writeu8(b, o + 24, math.round(c.x * 255))
				buffer.writeu8(b, o + 25, math.round(c.y * 255))
				buffer.writeu8(b, o + 26, math.round(c.z * 255))
				o += 28
			end
		end
	end
	return b, indice
end

local function valorJson(v)
	local t = typeofSim(v)
	if t == "Color3" then
		return corHex(v)
	elseif t == "UDim2" then
		return { v.X.Scale, v.X.Offset, v.Y.Scale, v.Y.Offset }
	elseif t == "UDim" then
		return { v.Scale, v.Offset }
	elseif t == "Vector2" then
		return { v.X, v.Y }
	elseif t == "Vector3" then
		return { v.X, v.Y, v.Z }
	elseif t == "EnumItem" then
		return v.Name
	elseif t == "Font" then
		return { v.Family, v.Weight.Name, v.Style.Name }
	elseif t == "ColorSequence" then
		local l = {}
		for _, k in v.Keypoints do
			table.insert(l, { k.Time, corHex(k.Value) })
		end
		return l
	elseif t == "NumberSequence" then
		local l = {}
		for _, k in v.Keypoints do
			table.insert(l, { k.Time, k.Value })
		end
		return l
	elseif t == "Rect" then
		return { v.Min.X, v.Min.Y, v.Max.X, v.Max.Y }
	elseif t == "string" or t == "number" or t == "boolean" then
		return v
	elseif t == "NumberRange" then
		return { v.Min, v.Max }
	end
	return nil
end
function Simulador.exportarGui(g)
	local saida = { c = g._.c.Nome, p = {}, f = {} }
	for k, v in g._.c.Padrao do
		if g._.c.Props[k] and g._.c.Props[k].Acesso ~= "None" and g._.p[k] == nil and (k == "Size" or k == "BackgroundColor3" or k == "BackgroundTransparency" or k == "BorderSizePixel" or k == "TextSize" or k == "ScrollBarThickness" or k == "TextColor3" or k == "CanvasSize") then
			saida.p[k] = valorJson(v)
		end
	end
	for k, v in g._.p do
		local j = valorJson(v)
		if j ~= nil then
			saida.p[k] = j
		end
	end
	if g._.c.Nome == "ViewportFrame" then
		local cam = g._.p.CurrentCamera
		saida.v = { pecas = Simulador.exportarPecas(g) }
		if cam then
			local cf = lerProp(cam, "CFrame")
			saida.v.cam = { cf:GetComponents() }
			saida.v.fov = lerProp(cam, "FieldOfView")
		end
		return saida
	end
	for _, f in g._.f do
		if not f:IsA("LuaSourceContainer") and not f:IsA("Sound") then
			table.insert(saida.f, Simulador.exportarGui(f))
		end
	end
	return saida
end
Simulador.EhInstancia = ehInst
Simulador.Ler = lerProp

return Simulador
