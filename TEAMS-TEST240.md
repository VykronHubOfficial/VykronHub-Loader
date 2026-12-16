# Arise / Vykron Hub — Teams TEST240

## Uso
Dungeon → Teams → Switch by: Floor / Trocar por: Andar. Escolha as builds A e B. Configure o andar A (padrão 1) e B (padrão 950); B precisa ser maior que A. No andar A equipa A; ao alcançar ou ultrapassar B equipa B uma vez. Entrada direta acima de B equipa B. Restore A on restart / Restaurar A ao reiniciar começa ligado: quando o contador de andares volta, reconcilia a build com o andar atual. Desligado mantém B nas repetições da mesma instância. Uma nova entrada reconcilia o andar de entrada. OFF no Switch Teams impede qualquer troca. Tempo continua com os modos alternar, somente A/B e retenção em 0 segundos.

Os andares e a restauração são salvos por castelo/modo; builds A/B e o seletor de tipo continuam compartilhados entre as interfaces horizontal e vertical. Troca de Prioridades/refill mantém sua precedência. Starting floor fica oculto no tipo Andar. Nenhuma mudança é feita nos andares de entrada/saída do castelo. Tecla da build já equipada não é reenviada.

## Atualização manual
Fonte: VykronHubOfficial/vykron-script-modular, branch test/teams240. Fontes: src/dungeon/utilities-policy.lua e utilities-runtime.lua; controles: src/ui/abas/dungeon/utilidades.lua; compartilhamento: src/misc/settings-share.lua. Testes: teams240_test.py e teams235_test.py, além da regressão completa.
Gerar `python tools/build.py --compile <luau-compile.exe>`; proteger `python tools/protect-winter205.py <luau-compile.exe>`; verificar `python tools/verify-forge007.py`. Destinos dist/script.lua e dist/script-ofuscado.lua. Preset Weak e licença preservados.
Runtime: VykronHubOfficial/VykronHub-Loader, branch test/teams240, Arise.lua protegido, auth-ui-test.lua, launch-ui-test.lua, start-ui-test.lua, loader-ui-test.lua e RELEASE-UI-TEST240.json. Perfil isolado VykronHub/Teams240-test/. Loader de teste fixa o bundle por hash. Conferir TEST240 e blob remoto. Artefatos em outputs/Arise-Teams240.
Ativo não alterado: mains da fonte, runtime e loader conferidos antes/depois. Rollback: executar loader oficial; não copiar o perfil de teste para o ativo. Para reverter teste, restaurar seus arquivos por novo commit, preservando os hashes registrados em RELEASE240.json.

## Validação e limites
49 verificações novas cobrem limiares, saltos de andar, reinício na mesma instância, restore OFF, pausa, campos nas duas interfaces, persistência e validação A<B. Fluxo por tempo legado também verificado. Replay prolongado real e toque em Android/iOS físicos ainda pendentes.

## Trial: intervalos de NPCs e cards
Dungeon → Cards mostra dois seletores independentes: Teleporte nos NPCs e Seleção dos cards. Valores: 0 instantâneo; 0,5; 1; 1,5; 2; 2,5; 3; 3,5; 4; 4,5; 5 segundos. A espera de teleporte começa quando um novo inimigo é escolhido; enquanto espera não altera sua posição. Outros modos não recebem esse atraso. Não é tween nem diminui a velocidade de ataque. Cards esperam a partir da oferta nativa; prazo curto do jogo tem precedência, e o voto de reinício continua imediato. Fechamento da oferta cancela a espera.
Campos trialTeleportDelay e trialCardDelay são persistidos em dungeon.utilities e incluídos no compartilhamento da aba Dungeon. Fonte adicional: src/main/movimento.lua, src/dungeon/trial-votes.lua e src/ui/abas/dungeon/cartas.lua. trial_responsive_test.py cobre a votação atrasada, prazo curto, cancelamento e reinício. Testes automatizados cobrem os intervalos; Trial real prolongada e dispositivos físicos continuam pendentes.
