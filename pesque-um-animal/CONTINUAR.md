# Pesque um Animal — passagem de bastão

Leia este arquivo antes de mexer. Responda em português, direto e sem enrolação.

## O que é
Jogo de Roblox: fazenda estilo "Roube um Ovo" com um oceano no lugar do túnel.
O jogador não entra no mar (linha vermelha). Pesca animais; a distância do lançamento
depende da vara e da força treinada. Local de treino ao lado de cada base, com melhorias.
Áreas, raridades com escada "1 em 2, 1 em 3...", uma animação diferente por raridade e bestiário.

## Pedido visual do dono
Nada com cara de "feito por IA": milhares de polígonos, formas variadas e texturas,
no estilo dos vídeos de referência e do outro jogo dele, exceto o lobby principal daquele.
(O link da outra conversa não abriu; o estilo foi inferido. Peça prints ou o nome do jogo.)

## Onde está
- Repositório: dornelescostalorenzo-ship-it/-sala-aurora, branch claude/vibrant-thompson-wcntr4,
  pasta pesque-um-animal/.
- `src/` (servidor, cliente, compartilhado), `ferramentas/` (gera o mapa), `mapa/Mapa.rbxm`, `testes/`.
- `pesque-um-animal.rbxl`: o jogo pronto (vem no zip, não está no repositório).

## Comandos (precisa de Rojo e Lune)
    lune run ferramentas/construir_mapa.luau
    rojo build default.project.json -o pesque-um-animal.rbxl
    lune run testes/servidor.luau pesque-um-animal.rbxl
    lune run testes/fumaca.luau pesque-um-animal.rbxl
    lune run testes/economia.luau pesque-um-animal.rbxl
    lune run testes/cenario.luau

## Estado
- Testes do servidor: 134/134 na última rodada. Economia e cenário não foram repetidos
  depois das últimas mudanças.
- NUNCA foi aberto no Roblox Studio. Tudo foi conferido em um simulador próprio.
- As malhas são criadas em tempo de execução (EditableMesh). Ao abrir o .rbxl local funciona;
  publicado, exige "Allow Mesh / Image APIs" (dono com identidade verificada). Sem isso,
  aparecem blocos de reserva, ou é preciso gerar assets permanentes.
- IDs de sons e texturas não foram verificados.

## Falta
1. Testar no Studio.
2. Acabamento: nomes sobrepostos na base cheia, materiais dos penhascos por estilo,
   forcado sobre a placa de treino, mutação dourada escura, chapéu cobrindo o olho da sardinha.
3. README em português: abrir/publicar, passes e IDs, salvar dados (API), Config,
   códigos (PESCADOR, CAPIVARA, FAZENDA, OCEANO), painel do criador.
