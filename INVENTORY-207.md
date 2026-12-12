# Arise — Vykron Hub TEST207 · Inventory

Inventory replaces the visible Sell / Buy name. Sell uses the Bank's two-column category navigation: Shadows, Weapons, Relics and Accessories. Existing shadow/weapon sale controls retain their own settings; switching categories never changes automation. Buy and Bank retain their existing controls. Internal SellBuy identifiers remain for saved navigation compatibility.

Each category now has exactly two buttons: Auto Destroy and Auto Lock. Each button displays the confirmed native state: green ON when all discovered types are marked, red OFF when no types are marked, and amber PARTIAL when only some are marked. Clicking ON removes every available marking; clicking OFF or PARTIAL marks all discovered types. APPLYING and WAITING remain distinct from completed states, and a running operation prevents overlapping input. These are one-shot Index operations affecting future drops; existing inventory locks are unchanged. Requests are serialized and confirmed against native settings; an unresolved toggle is not blindly repeated. Opening the panel sends no marking requests. Accessories use the same verified native Index protocol.

Delete Duplicates appears within Relics and Accessories. Its switch now activates directly and opens the preview; the separate review path remains available. Keep count, equipped items, saved loadouts, favorites, crafting reservations and enhanced items retain protection.

Relics adds a separate **Unlock duplicates ≤ S** option, OFF by default. Only excess copies classified by native ExtraFunctions.GetGrade and GetRankInfo as E, D, C, B, A or S can be unlocked. SS and every higher/unknown rank stay locked. The best copies remain protected. A persisted unlock receipt precedes the native `RelicAction / Lock=false` request; the worker waits for inventory confirmation, then recomputes eligibility before selling. A failed or unconfirmed unlock does not permit a sale or repeated unlock. Stop, equipment, reservations and rank changes are checked again immediately before sending. No inventory was unlocked to test this option live.

The supplied Exchange Shop video and a live native catalog query identified 24 offers. The dynamic catalog already supplies all 24; Buy now adds an Exchange shortcut, native shop artwork fallback and balances for its payment materials. The audit includes Grand Gear Tome, Monarch Dust, Monarch Core, Monarch Shadow Core, dungeon runes, gems and both conversion directions. Distinct native offer IDs remain distinct. No purchase was made for this audit.

## Atualização manual

- Fonte privada: `VykronHubOfficial/vykron-script-modular`, branch `test/inventory-207`, base `ecea8f83f8f7d5a6c1e00c628ef7dabae515f7e0`. Esta é a árvore modular `src/`, separada do histórico de distribuição `script.lua`.
- Gerar: `python tools/build.py --compile <luau-compile.exe>`, depois `python -u tools/protect-winter205.py <luau-compile.exe>`. Validar com `python -u tools/verify-inventory207.py`.
- Origem gerada: `dist/script.lua`; runtime licenciado com proteção Weak: `dist/script-ofuscado.lua`. Publicar somente este último como `Arise.lua`.
- Distribuição de teste: `VykronHubOfficial/VykronHub-Loader`, branch `test-arise-166`, arquivos `Arise.lua`, `RELEASE-2.0-TEST166.json`, `INVENTORY-207.md` e entrada `loader-arise-166.lua` fixada em commit imutável.
- `tools/publish-inventory207.py` verifica fontes permitidas, compilação, testes, equivalência do conteúdo licenciado, bytes e SHA256 do artefato remoto, bootstrap e a entrada imutável. Registros locais: `outputs/Arise-Inventory-207/{RELEASE207.json,TESTS.json,Arise.lua,Loadstring-Test207.txt,ATUALIZACAO.md}`.
- Fechar a Hub anterior e executar o loadstring de TEST207. Abrir Inventory → Sell → categoria. Em Relics, ligar Unlock duplicates ≤ S somente para permitir o destrancamento das cópias excedentes elegíveis; ligar o interruptor principal para a limpeza. Não é preciso mudar Lock OFF do Index para usar essa função.
- Preservar os perfis por conta, incluindo `DuplicateCleanup-<id>.json` e recibos pendentes. A opção de destrancamento é salva nesse perfil auxiliar; não faz parte da exportação compartilhada de configurações.
- O ativo, a fonte main, o loader de produção, outros jogos e a validação de licença não fazem parte desta publicação.

## Validação e limites

Testes executam o código real de planejamento, recibos, UI, Index e lojas, incluindo S/SS, espera antes da venda, proteção da melhor cópia, equipamento, craft, Stop, mudança de rank e falha de confirmação. O catálogo de 24 ofertas está preservado em `tests/fixtures/exchange207.json`.

Durante a investigação, a conta Supera confirmou 111 relíquias removidas e nenhuma cópia restante elegível; os duplicados remanescentes estavam trancados ou equipados. Esse resultado pertence à limpeza previamente instalada, não valida o novo destrancamento automático. Não realizar exclusões extras apenas para validar layout. Toque físico em celular, uso prolongado e o ciclo destrancar/apagar de TEST207 com uma cópia real permanecem pendentes até uso do operador.

O Event Altar (Giant Raid/Nightmare Kamish) foi auditado, mas sua reorganização não está incluída nesta alteração de Inventory. O Gauntlet e o Arena/Titan Summon permanecem nos seus fluxos atuais.

## Rollback

Entrada anterior TEST206-R2: `https://raw.githubusercontent.com/VykronHubOfficial/VykronHub-Loader/d1bff764ab3bce9343475c77b4ab4b60fb8c5ae5/loader-arise-166.lua`. Desligar a limpeza e aguardar recibos antes de trocar de versão. Preservar o perfil e nunca apagar recibos para forçar nova solicitação. Reverter a distribuição com um novo commit limitado ao Arise e metadados de teste, sem reescrever o histórico compartilhado.
