# Arise — TEST223 — Craft, Upgrades e janela

Publicação exclusiva de teste. O ativo permanece ACTIVE222.

Craft usa seis cartões: Dust, Cores, Keys & Sigils, Gems, Arts e Runes. A horizontal mostra até três colunas conforme a largura; a vertical mantém cartões largos em uma coluna. Os cartões abrem os controles existentes. A antiga aba Shadows de Craft deixa de ser um acesso visível; Rank Up, Reroll e Infuse passam para Upgrades, junto com Spectral Forge, com ícones e descrições. Um único formulário e os mesmos controladores são reutilizados, sem duplicar as operações.

Reroll mantém o texto do botão legível no tema e reduz o painel Activity. O conteúdo das páginas rola dentro dos limites do painel. A posição horizontal e a vertical são salvas separadamente por conta; restauram ao trocar layout e ao abrir novamente. Posições são limitadas à tela quando a resolução muda. Um arquivo separado WindowPositions protege esse estado de regravações antigas do perfil pelo launcher. O compacto de 480×600 também funciona na horizontal e preserva o tamanho expandido.

Trick or Treat e Ancient Hospital localizam os marcadores atuais da Guild Hall, com streaming limitado a uma solicitação a cada cinco segundos quando descarregados. Sem coordenadas fixas. Trick or Treat usa seu prompt nativo e deixa de viajar para Pumpkin Hollow após HalloweenMoved. Hospital conserva a janela nativa e HLRaidAction Join, bem como a identificação e repetição do portal. Não move uma partida já em andamento para a Guild Hall.

## Atualização manual

Fonte publicada: VykronHubOfficial/UI-test, main. Base anterior 29a5212b9165ed613686a8d258f642ca2bf4a53c. Snapshot de implementação baseado em VykronHubOfficial/vykron-script-modular, 39479fa16671460b8a0dbae71b89016e1344529d. A fonte src/ modular é distinta do histórico de distribuição script.lua. Novos arquivos principais: src/ui/craft-upgrades223.lua e src/dungeon/hall-events223.lua. Manifesto de ordem: build/ordem.txt. Os módulos Craft, Upgrades, navegação, troca de layout, perfil e janela também recebem os ajustes.

```powershell
python tools/build.py --compile CAMINHO/luau-compile.exe
python tools/protect-winter205.py CAMINHO/luau-compile.exe
python tools/verify-forge007.py
```

Os gerados são dist/script.lua licenciado e dist/script-ofuscado.lua protegido Weak. Distribuição: VykronHubOfficial/VykronHub-Loader, branch test/ui-forge-001, Arise.lua. O loader de teste aponta para o commit exato do pacote, com verificação de tamanho, build e licença. O teste usa perfis isolados VykronHub/UI-test/, inclusive posição, tema, automações e recibos. Horizontal e vertical do teste compartilham o mesmo perfil. Nenhuma edição no runtime ativo script.lua/main, no loader main ou no teste regular test-arise-166.

```lua
loadstring(game:HttpGet("https://raw.githubusercontent.com/VykronHubOfficial/VykronHub-Loader/test/ui-forge-001/loader-ui-test.lua"))()
```

Entrega local: outputs/Arise-Forge-UI-223/Arise.lua, RELEASE223.json, TESTS.json, LIVE223.json, ATUALIZACAO.md e Loadstring-Test.txt. Manifesto final registra commits, SHA256 e total das verificações.

Rollback: restaurar o loader-ui-test.lua e os arquivos do pacote do commit anterior 8c47aabfbac594f2db115263879cd5b51d6e6497 por novo commit no branch de teste. A fonte UI-test pode ser restaurada de 29a5212b9165ed613686a8d258f642ca2bf4a53c. O ativo222 permanece em 05838e377e2edab2dd9d13bc443c67e849ad29ea.

## Verificação e limites

craft_navigation223 testa os quatro acessos em Upgrades, ausência de Shadows e Spectral no Craft, corpo compartilhado, assets, cartões, grade horizontal, coluna vertical, navegação, contraste e clipping. window_layout223 testa compacto nos dois layouts, restauração do tamanho e posições após reiniciar. hall_events223 cobre três mundos, marcadores, streaming, passe, intervalo e isolamento da partida. hospital_replay verifica protocolo, ofertas e saída. Regressão completa e protegido: TESTS.json; compilação e equivalência literal também verificadas.

Ao vivo, os dois marcadores da Guild Hall recarregaram a partir do pivô nativo. Conferência pelo loader publicado: LIVE223.json. Entrada do Hospital durante a janela aberta, combate prolongado e toque físico Android/iOS permanecem pendentes. A promoção ao ativo aguarda a avaliação do usuário.
