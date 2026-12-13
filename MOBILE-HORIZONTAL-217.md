# Arise — correção mobile da horizontal — TEST217

## Correção

Os alvos transparentes de toque da horizontal encaminhavam a ação para o botão original. A verificação de interação desse botão percorria o contêiner vertical invisível e rejeitava o toque. A política agora verifica o controle original até a raiz lógica e sua apresentação horizontal até a tela. Elementos escondidos ou com Interactable=false continuam bloqueados. Chamadas internas aos handlers continuam disponíveis; eventos físicos passam pela política.

Active, Interactable, Selectable e as propriedades de edição dos campos são sincronizados entre o controlador e a apresentação. Os alvos de toque e navegação declaram Active/Interactable=true, sem adicionar callbacks de ação em InputBegan: a ação permanece em Activated, evitando executar durante rolagem ou em duplicidade. O painel de tamanho, antes escondido pela seleção antiga de categorias, fica acessível em Misc. Arraste de tamanho e opacidade preserva o dedo que iniciou o gesto e restaura a rolagem ao terminar.

Documentação consultada: [GuiButton.Activated](https://create.roblox.com/docs/reference/engine/classes/GuiButton#Activated) e [GuiObject.Active](https://create.roblox.com/docs/reference/engine/classes/GuiObject#Active).

## Atualização manual

Fonte privada VykronHubOfficial/vykron-script-modular, branch test/mobile-horizontal-217; é distinta do histórico da distribuição script.lua. Base: 2cadde6c65089d6a72dd9918205c5bd0b833c36d. Fontes principais: src/core/ui-input-policy.lua, src/ui/dual-layout216.lua, src/ui/horizontal-layout213.lua, src/ui/forge-input006.lua, src/ui/forge-sections007.lua. Identificação de build em src/core/panic-gate.lua e src/ui/forge001.lua.

1. python tools/build.py --compile CAMINHO/luau-compile.exe
2. python tools/protect-winter205.py CAMINHO/luau-compile.exe
3. python tools/verify-forge007.py
4. python tools/publish-mobile217.py

Gerados: dist/script.lua licenciado e dist/script-ofuscado.lua protegido Weak. Para o teste, dist/mobile217-test-runtime.lua adiciona o namespace já existente build/forge-sandbox.luau ao runtime protegido. Nenhum fonte aberto da Hub é publicado. Distribuição e loader: VykronHubOfficial/VykronHub-Loader, branch test/mobile-horizontal-217. Arise.lua recebe exatamente esse artefato de teste. O lançamento valida uma licença Arise real e mantém perfis do teste em VykronHub/UI-test/. O repositório ativo VykronHubOfficial/script.lua/main, o fonte main, o loader main e os testes anteriores permanecem inalterados.

Entrega local outputs/Arise-Mobile-Horizontal-217: Arise.lua, RELEASE217.json, TESTS.json, Loadstring-Test217.txt e ATUALIZACAO.md. O manifesto registra commits imutáveis, hashes, verificação remota e rollback. Abra o loader fornecido uma vez para carregar o teste. Para retornar ao ativo, encerre o teste e execute o loader oficial normal. Não reescreva histórico nem substitua outros jogos.

## Validação

O teste mobile_buy_touch falhou antes da correção no toque ao botão de compra e passou depois. mobile_horizontal217 exercita os eventos InputBegan/InputEnded/Activated da árvore horizontal real em ambiente simulado, navegação pelas oito abas, toggle compartilhado, controles dinâmicos, estados desabilitados, ausência de ativação em gesto cancelado, arraste de tamanho/opacidade e troca de layouts. O mesmo teste roda no protegido e no artefato isolado de distribuição. A suíte completa e a equivalência literal do fonte protegido são verificadas antes da publicação.

Não havia Arise nem aparelho mobile conectado para conferência física nesta sessão. Testes simulados não substituem validação em Android/iOS, escala de tela e teclado virtual. Não houve compras, exclusões de inventário ou operações de jogo durante a verificação.
