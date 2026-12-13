# Arise — Gear Tome e Grand Gear Tome — TEST219

## Gear Tome

O painel Gear Tome existente, nas duas interfaces, possui modos Gear Tome, Grand e Ambos. Ambos usa a ordem definida pelo jogador: os dois botões de prioridade trocam a primeira e a segunda posição. O motor escolhe o primeiro tomo com estoque e com algum acessório equipado que ainda possa evoluir com esse tipo. Sem estoque ou no limite daquele tipo, verifica o próximo. Não há troca automática para outro tipo quando o modo selecionado é individual.

Ícone, nome, estoque e EXP acompanham o tipo ativo; os botões também mostram o estoque dos dois itens. A quantidade por uso e o Auto usar continuam os existentes. O comum permanece como padrão em perfis antigos. Grand e Ambos só são usados depois de selecionados. Modo e ordem são salvos por conta. Os controles novos utilizam Activated e foram exercitados por evento de toque na árvore horizontal.

Dados nativos conferidos na Guih: GearTomeGrand, imagem140316018481033,5000 EXP e GearTier2. O limite é consultado por ExtraFunctions.AccMaxExp(player,level,true) para Grand e false para comum. Não há limite150/200 fixo no código: a Guih possui bônus de acessórios e retornou163/213. A seleção respeita esses limites reais.

O pedido nativo preserva Event=UseItem, Action=Use e Amount, alterando Name para o tomo escolhido. Recibos persistem item e estoque anterior. Uma queda no estoque comum não confirma uso Grand. Recibos antigos sem item continuam pertencendo ao Gear Tome comum. Enquanto um uso aguarda confirmação, trocar modo ou prioridade é bloqueado; desligar Auto usar continua disponível. Recuperação manual, esperas e tentativas limitadas permanecem. Compras dos dois tomos compartilham a coordenação, inclusive porque a troca de Grand consome tomos comuns.

## Trocas de cores

Verificação somente de leitura na Exchange Shop atual:

- 35 Legendary Core →1 Mythical Core.
- 1 Mythical Core →5 Legendary Cores.
- 15 Mythical Cores →1 Monarch Core, limite10 por jogador.
- 100 Shadow Cores →1 Monarch Shadow Core, limite40 por jogador.

Os IDs internos são diferentes dos nomes de raridade: UpgMythic é Legendary, UpgMonarch é Mythical e UpgSovereign é Monarch. Craft/Cores já reconhecia a direção Mythical→Monarch pelo catálogo nativo e mantém o título origem→destino. Agora também reconhece a oferta nativa de Monarch Shadow Core, e os ícones do grupo incluem os cores novos. A direção Monarch→Mythical não existe no catálogo atual e não foi inventada. Preços, limites, imagens e quantidades vêm das ofertas do jogo. As trocas não são ativadas por esta atualização; proteção contra ciclos e recibos existentes permanecem.

## Atualização manual

Fonte privada: VykronHubOfficial/vykron-script-modular, branch test/grand-tome-219. Base main:3f34976fcfdcbde227cefe6f9ce44c4861727e70. Fontes principais: src/sellbuy/gear-tomes-and-limit-break.lua, src/ui/gear-tome209.lua, src/politicas/limit-break-update-policy.lua, src/core/carregar-perfil.lua, src/core/panic-gate.lua, src/ui/forge001.lua e src/ui/abas/craft.lua. Esta fonte modular src/ é distinta do histórico da distribuição script.lua.

1. python tools/build.py --compile CAMINHO/luau-compile.exe
2. python tools/protect-winter205.py CAMINHO/luau-compile.exe
3. python tools/verify-forge007.py
4. python tools/publish-grand219.py

Gerados: dist/script.lua licenciado e dist/script-ofuscado.lua protegido Weak, com equivalência literal conferida. O artefato de teste dist/grand219-test-runtime.lua acrescenta o namespace build/forge-sandbox.luau ao protegido. Distribuição de teste: VykronHubOfficial/VykronHub-Loader, branch test/grand-tome-219, Arise.lua e loader-ui-test.lua. O launcher exige licença Arise real e mantém perfis em VykronHub/UI-test/. A distribuição ativa script.lua/main, o fonte main, o loader main, os outros jogos e os testes anteriores permanecem inalterados.

Entrega local outputs/Arise-Grand-Gear-Tome-219: Arise.lua, RELEASE219.json, TESTS.json, LIVE219.json, Loadstring-Test219.txt e ATUALIZACAO.md. Commits, SHA256 e verificação remota ficam no manifesto. Execute o loader fornecido para carregar o teste. Para voltar ao ativo, encerre o teste e execute o loader oficial. Não reescreva histórico nem copie perfis de teste sobre os ativos.

## Validação e pendências

grand_tome219 testa modo individual, prioridade nos dois sentidos, estoque, limite nativo, confirmação pelo item correto, recibo legado, mudança durante gravação e conflito com compras. grand_tome219_ui testa seleção pelo toque, modo Ambos, ordem, estoque/EXP/ícone, gravação, rollback e bloqueio durante recibo pendente, em fonte, protegido e artefato isolado. core_exchange219 verifica somente ofertas nativas e seus nomes, preços, limites e retorno. A suíte completa preserva os testes do Auto Pass218 e do mobile217.

Não houve consumo de Grand Gear Tome nem troca de cores na conta para validar esta versão. A leitura de metadados, preços e limites foi feita no jogo; envio, confirmação e prioridade foram simulados. Uso prolongado, consumo real e validação física Android/iOS ficam pendentes. O ativo continua na218 até promoção explícita.
