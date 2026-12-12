# Arise — Vykron Hub TEST210 / Active210

Relic duplicate cleanup now permits optional unlocking of excess relics through native rank SS (E, D, C, B, A, S, SS). SS+, higher and unknown labels remain excluded from unlocking. Accessories, Index marking and existing keep counts, best copies, equipment, favorites, loadouts, crafting reservations, receipts and confirmation requirements are unchanged. The independent unlock preference retains its saved value and is not automatically enabled. The interface displays Unlock duplicates ≤ SS in all three languages.

## Atualização manual

Fonte privada: VykronHubOfficial/vykron-script-modular, branch test/relic-ss-210; fontes src/sellbuy/duplicate-policy.lua e src/ui/duplicate-cleanup.lua. Fonte modular src/ separada do histórico de distribuição script.lua.

Build: python tools/build.py --compile <luau-compile.exe>; proteção licenciada Weak: python tools/protect-winter205.py <luau-compile.exe>; regressão: python tools/verify-gear209.py. Gerados dist/script.lua e dist/script-ofuscado.lua; somente o runtime protegido completo vira Arise.lua.

Teste: VykronHubOfficial/VykronHub-Loader, branch test-arise-166. Ativo autorizado pelo usuário após validação: fonte main e VykronHubOfficial/script.lua/main. Promover exatamente os bytes de teste, conferir compilação, equivalência do literal licenciado, bootstrap e SHA256. Preservar loader de produção, outros jogos, perfis e recibos.

Em Inventory → Sell → Relics, o controle Destrancar duplicadas ≤ SS continua separado da ativação de Delete Duplicates. Nenhum item deve ser destrancado/apagado só para validar a publicação.

Entrega: outputs/Arise-Relics-210, Arise.lua, RELEASE210.json, TESTS.json, Loadstring-Test210.txt e ATUALIZACAO.md. Todo o trabalho anterior de inverno/Inventory/Gear Tome e os ajustes de espaçamento de TEST209-R2 permanece incluído.

## Validação e limites

Testes verificam limites S, SS e SS+, rank desconhecido, destrancamento seguido de confirmação e venda de duplicada SS, alteração de rank antes do envio e todas as proteções anteriores. A interface licenciada é conferida após a publicação, sem habilitar limpeza ou destrancar itens no jogo. Destrancamento/venda reais de SS e uso prolongado continuam sem validação ao vivo.

## Rollback

Teste anterior: https://raw.githubusercontent.com/VykronHubOfficial/VykronHub-Loader/6242e696726e38691d796f4cc32e4a9f6334457f/loader-arise-166.lua . Rollback ativo deve usar o commit registrado como activeRollback em RELEASE210.json, por novo commit limitado aos arquivos Arise. Desligar a limpeza e aguardar recibos antes de trocar versões. Não reescrever histórico.
