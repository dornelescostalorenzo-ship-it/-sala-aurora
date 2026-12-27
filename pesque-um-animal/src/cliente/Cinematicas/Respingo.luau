--!nonstrict
-- COMUM · um pulinho simpático para dentro da jangada.
local V3, CF, ANG, rad = Vector3.new, CFrame.new, CFrame.Angles, math.rad

return function(p)
	local base = p:CF(0, 0.1, 0)
	local jangada, por = p:Grupo(base)
	for i = -2, 2 do
		local giro = CF(i * 1.8, 0, 0) * ANG(0, rad(90), 0)
		por("cilX", V3(10.4, 1.85, 1.85), giro, if i % 2 == 0 then "#B98852" else "#A57641")
		por("cilX", V3(10.6, 1.35, 1.35), giro, "#EBCB98")
	end
	for _, z in { -3.4, 3.4 } do
		por("bloco", V3(9.6, 0.35, 0.8), CF(0, 0.95, z), "#F2E3BF")
	end
	por("cil", V3(0.4, 7.4, 0.4), CF(-4.2, 4.4, -4.2), "#8A5F35")
	por("bola", V3(0.7, 0.7, 0.7), CF(-4.2, 8.2, -4.2), "#F2503F")
	por("cunha", V3(0.14, 1.7, 2.8), CF(-2.7, 6.9, -4.2) * ANG(0, rad(-90), 0), "#F2503F")
	local empurrar = p:Boiar(jangada, base)

	p:Cam(V3(4, 7.5, 24), V3(0, 3.6, 0), 0.55, 62)
	p:Bicho(5)
	p:Por(V3(10, -14, -7))
	p:Esperar(0.22)
	for i = 1, 5 do
		p:Pedacos(V3(10, 0, -7), 2, 1.2, 0.5, { "#FFFFFF", "#CFF4FF" }, { Tempo = 0.4 })
		p:Esperar(0.05)
	end
	p:Respingo(V3(10, 0.1, -7), 1.25)
	p:Som("agua")
	p:Pular(V3(10, -5, -7), V3(0, p.Chao + 1.1, 0), 7.5, 0.8, 1)
	p:Esperar(0.35)
	p:Som("pulo")
	p:Esperar(0.45)
	p:Prender(jangada, 1.05)
	empurrar(-1.3)
	p:Som("peso")
	p:Anel(V3(0, 0.05, 0), 5, 11, 0.6, "#E9FBFF", { Mat = Enum.Material.SmoothPlastic, Larg = 0.6 })
	p:Pedacos(V3(-6, 0, 3), 5, 3, 0.45, { "#FFFFFF", "#A9E8FF" })
	p:Pedacos(V3(6, 0, 3), 5, 3, 0.45, { "#FFFFFF", "#A9E8FF" })
	p:Esperar(0.4)
end
