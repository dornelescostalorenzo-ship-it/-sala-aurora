--!nonstrict
-- COMUM · um pulo simpático do mar para dentro da jangada.
local V3, CF, ANG, rad = Vector3.new, CFrame.new, CFrame.Angles, math.rad
local LISO, NEON = Enum.Material.SmoothPlastic, Enum.Material.Neon

return function(p)
	local base = p:CF(0, 0.2, 0)
	local jangada, por = p:Grupo(base)
	if not p:Vestir(jangada, "jangada") then
		for i = -2, 2 do
			local c = if i % 2 == 0 then "#C08E56" else "#AC7C45"
			por("bloco", V3(2.05, 1.5, 11.6), CF(i * 2.2, 0, 0), c)
			por("bloco", V3(1.5, 2, 11.2), CF(i * 2.2, 0, 0), c)
			por("bloco", V3(1.35, 1.2, 11.8), CF(i * 2.2, 0, 0), "#EBCB98")
		end
		for _, z in { -3.8, 3.8 } do
			por("bloco", V3(11.8, 0.5, 1), CF(0, 1.05, z), "#F2E3BF")
		end
		por("bloco", V3(0.55, 9.6, 0.55), CF(-4.6, 5.4, -4.6), "#8A5F35")
		for i = 0, 2 do -- bandeirinha
			por("bloco", V3(1.35, 2.1 - i * 0.5, 0.2), CF(-3.6 + i * 1.3, 8.9 + (i % 2) * 0.14, -4.6), if i % 2 == 0 then "#F2503F" else "#FFFFFF")
		end
		por("bloco", V3(2.3, 2, 2.3), CF(4.1, 2, -4.1) * ANG(0, rad(18), 0), "#C98F4E") -- caixote
		por("bloco", V3(2.45, 0.4, 2.45), CF(4.1, 2, -4.1) * ANG(0, rad(18), 0), "#8A5F35")
		por("bloco", V3(1, 0.8, 1), CF(3.8, 3.3, -4) * ANG(0, rad(40), 0), "#F2503F")
		por("bloco", V3(0.9, 0.7, 0.9), CF(4.7, 3.25, -4.4) * ANG(0, rad(10), 0), "#FFC928")
	end
	local empurrar = p:Boiar(jangada, base)
	p:Escalar(jangada, 0.2, 1, 0.35)

	p:Cam(V3(5, 7.5, 20), V3(0, 3.2, 0), 0.5, 60)
	p:Bicho(6.4)
	p:Por(V3(10, -16, -9))
	-- alguma coisa vem chegando
	for i = 1, 5 do
		local q = V3(20 - i * 2, 0.15, -21 + i * 2.4)
		p:Anel(q, 0.4, 2.8, 0.45, "#E9FBFF", { Mat = LISO, Larg = 0.5, N = 10 })
		p:Pedacos(q, 3, 2.4, 0.6, { "#FFFFFF", "#CFF4FF" }, { Forma = "bloco", Tempo = 0.4 })
		p:Nota(i * 2 - 7, 0.4)
		p:Esperar(0.065)
	end
	p:Respingo(V3(10, 0.1, -9), 1.8)
	p:Som("aguaGrande", { Vol = 0.6, Tom = 1.4 })
	p:Cam(V3(-3.5, 6, 17.5), V3(0, 5.4, 0), 0.9, 62, Enum.EasingStyle.Sine)
	p:Pular(V3(10, -5, -9), V3(0, p.Chao + 1.4, 0), 9, 0.85, 1)
	p:Esperar(0.4)
	p:Som("pulo")
	p:Esperar(0.45)
	p:Prender(jangada, 1.3)
	empurrar(-1.5)
	p:Som("peso")
	p:Som("agua", { Vol = 0.6 })
	p:Tremer(0.35, 0.25)
	p:Anel(V3(0, 0.1, 0), 6, 13, 0.6, "#E9FBFF", { Mat = LISO, Larg = 0.8, N = 14 })
	p:Pedacos(V3(0, 3, 0), 16, 9, 0.6, { "#FFD23F", "#FFFFFF", "#FF8AC2" }, { Forma = "estrela", Mat = NEON, Cai = 3, Tempo = 0.9 })
	p:Esperar(0.4)
end
