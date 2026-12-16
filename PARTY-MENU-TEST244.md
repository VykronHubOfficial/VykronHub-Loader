# Arise / Vykron Hub — Party Menu TEST244

## Apresentação
Dungeon → Play in party segue o padrão do Limit Breaker: linha principal com ícone, título, descrição e ON/OFF; abaixo, botão explícito Configure party / Configurar grupo com seta e borda clara. O botão abre o submenu existente PlayParty, com líder, integrantes, criação/entrada, espera por todos, checkpoint Heavenly e replay dos modos compatíveis. Abrir configurações não liga a automação; ON/OFF continua independente.
O cabeçalho continua clicável por compatibilidade. O aviso de coordenação fica abaixo do botão ao ligar, com espaço próprio. Cartão com cantos arredondados, cores e fontes da hub; aplicável às interfaces vertical e horizontal pelo mesmo controle compartilhado. Não muda lógica de party, runas, build, custos nem preferências. Inclui o motor ACTIVE243.

## Atualização manual
Fonte VykronHubOfficial/vykron-script-modular, branch test/party-menu244. UI src/ui/abas/dungeon/party-play.lua; marcador src/core/panic-gate.lua; namespace de teste em build/forge-sandbox.luau e build/wrappers/sufixo0.txt.
Gerar `python tools/build.py --compile <luau-compile.exe>`; proteger `python tools/protect-winter205.py <luau-compile.exe>`. Destinos dist/script.lua e dist/script-ofuscado.lua, com licença integral e preset Weak.
Verificações direcionadas executadas: party_play_test.py, party_auto237_test.py, forge_layout004_test.py (fonte e protegido), forge_input006_test.py (fonte e protegido). Relatório dist/PARTY-MENU244-CHECKS.json: 246 verificações aprovadas. Não representa nova execução da regressão completa, pois a mudança é de apresentação.
Runtime VykronHubOfficial/VykronHub-Loader, branch test/party-menu244: Arise.lua protegido, RELEASE-UI-TEST244.json, auth-ui-test.lua, launch-ui-test.lua, start-ui-test.lua e loader-ui-test.lua fixado ao bundle por hash. Perfil isolado VykronHub/PartyMenu244-test/. Conferir TEST244 e artefato remoto. Outputs/Arise-PartyMenu244 contém RELEASE244.json, TESTS.json e Loadstring-Test.txt.
Ativo permanece ACTIVE243. Fonte, runtime e loader main são conferidos antes/depois da publicação de teste. Rollback: executar o loader oficial para voltar ao perfil oficial; não copiar o perfil de teste. Para reverter o teste, restaurar os arquivos alterados por novo commit com os hashes de RELEASE244.json.

## Limites
Toque em Android/iOS físicos e revisão visual de todos os temas ainda pendentes. O fluxo de grupo foi preservado e passou nos testes existentes.
