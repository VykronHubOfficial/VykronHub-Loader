# Arise / Vykron Hub — Refill TEST241

## Correção
Na chefrodolpho, o Limit Breaker estava ligado e queria repor Tickets pelo Dungeon Portal. Uma transação antiga kamishTeamRun em fase return tentava restaurar EXPERIÊNCIA (6 tentativas, 3 nativas), mantendo a posse das builds e impedindo qualquer próxima atividade.
Agora retornos de Kamish/guilda já encerrados liberam sua posse após três tentativas nativas sem confirmação e a janela de replicação de oito segundos. O cancelamento precisa ser salvo antes de liberar a fila. A build atual é mantida e há aviso. Nenhum pedido extra de equipe é enviado ao cancelar. O próximo farm usa sua própria build selecionada; não exige o preset do evento antigo.
Manter atual (seleção vazia) cancela o recibo anterior, em vez de reexecutá-lo. Escolher uma nova build de retorno durante a fase return atualiza a transação encerrada. Builds selecionadas para uma nova entrada continuam sendo equipadas e confirmadas normalmente. Lutas ativas, retornos dentro de uma instância e pedidos nativos ainda na janela de replicação não são liberados antecipadamente.

Inclui as funções TEST240: Teams por Andar/Tempo, A/B por castelo e Restaurar A ao reiniciar; intervalos de NPCs e cards da Trial (0 a 5 segundos, passo 0,5). Ver docs/TEAMS-TEST240.md.

## Atualização manual
Fonte VykronHubOfficial/vykron-script-modular, branch test/refill241. Código src/farm/refill-teams.lua; testes tests/refill_teams_test.py e tests/kamish_teams_test.py. Marcador src/core/panic-gate.lua. Namespace do teste isolado por build/forge-sandbox.luau e build/wrappers/sufixo0.txt.
Build `python tools/build.py --compile <luau-compile.exe>`; proteger `python tools/protect-winter205.py <luau-compile.exe>`; regressão `python tools/verify-forge007.py`. Destinos dist/script.lua e dist/script-ofuscado.lua; licença e preset Weak preservados.
Runtime VykronHubOfficial/VykronHub-Loader, branch test/refill241: Arise.lua protegido e loader-ui-test.lua fixado ao bundle por hash, com auth-ui-test.lua, launch-ui-test.lua, start-ui-test.lua e RELEASE-UI-TEST241.json. Perfil isolado VykronHub/Refill241-test/. Verificar TEST241 e blob publicado. Artefatos em outputs/Arise-Refill241.
Ativo permanece ACTIVE239. Mains da fonte/runtime/loader são conferidos antes/depois. Rollback: usar loader oficial para voltar ao ativo, preservando perfis. Para reverter teste, restaurar somente os arquivos alterados por novo commit; hashes em RELEASE241.json.

## Validação e limites
62 verificações de refill, incluindo Manter atual, falha ao salvar, retorno antigo esgotado, janela de replicação, bloqueio dentro do modo, retorno real de Kamish e seleção do próximo preset. 50 verificações de coordenação Kamish/Trial preservadas. Entrada ao vivo na chefrodolpho após correção e celular físico ainda pendentes.
