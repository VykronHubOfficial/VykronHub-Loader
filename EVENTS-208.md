# Arise — Vykron Hub TEST208

Auto Claim follows native season metadata. The current event header is Monarchs' Winter; its controls are Frost Road and Yule Tree, with native event artwork. Road claims retain the game's ClaimAll protocol. Tree claims include the actual CauldronSeason, supporting the native background-season routing without claiming a different event accidentally. Saved `candy` and `cauldron` preferences retain compatibility under the updated visible names. Ready counts still come from native Event.Shared, so zero available rewards correctly wait.

Auto Spin now includes the native `SpinView` in every SpinWheel request. It is recalculated through SpinWheelRules.View using the current account data and region rule, covering winter free spins, reward tiers and previously owned jackpot mounts. An outdated request can retry with a fresh view after its existing confirmation interval; a confirmed spin respects its receipt and animation interval. A manual paid purchase quote is never confirmed by this automation, and unavailable/invalid views wait without sending a bare spin request.

Auto Pumpkin, Auto Pumpkin King, Auto Haunted Houses, Auto Kamish and Auto Summon Kamish are removed from loaded automation and the visible Farm interface. Their source remains in the repository and prior history. See ARCHIVED-EVENTS-208.md for source paths and restoration requirements. Old profiles/imports cannot re-enable these controllers. Active raids, castle speed controls, generic boss death checks, guild teams and Arena/Titan Summon retain their shared support.

Buy follows current native shop definitions, keeping distinct offers, currencies, prices, limits and seasonal locks. The captured catalog has 30 Yule Shop offers, 31 Out of Season offers and 27 Candy Shop offers. Halloween items are shown at their actual current offers, including Snowflake offers for Wisp Stag, Death Vermillion, Eclipse Sigil and Kamish Soul; Candy Shop remains separate for remaining Soul Candy offers. The current event shop is prioritized in the shop selector. Snowflakes balances, event-shadow categories, weapon-skin categories and Skins.Weapons ownership are supported. Native release, purchase capacity, one-per-player limits and existing payment-change protections remain authoritative. Merely loading the updated shop never activates purchases for new entries.

## Atualização manual

- Fonte privada: `VykronHubOfficial/vykron-script-modular`, branch `test/events-208`, base `09a022f4aef3bcdc7afcad06b3e225dca7cb17c7`. A fonte modular `src/` é separada do histórico de distribuição `VykronHubOfficial/script.lua`.
- Build: `python tools/build.py --compile <luau-compile.exe>`; proteção: `python -u tools/protect-winter205.py <luau-compile.exe>`; testes: `python -u tools/verify-events208.py`.
- Gerados: `dist/script.lua` e `dist/script-ofuscado.lua`; somente o runtime completo licenciado com proteção Weak vira `Arise.lua`. Não usar build sem validação de key para publicação.
- Distribuição de teste: `VykronHubOfficial/VykronHub-Loader`, branch `test-arise-166`. Destinos: `Arise.lua`, `RELEASE-2.0-TEST166.json`, `EVENTS-208.md` e `loader-arise-166.lua` fixado em commit imutável.
- `tools/publish-events208.py` valida fontes permitidas, compilação, equivalência do conteúdo protegido, testes e bootstrap, e compara bytes/SHA256 dos arquivos publicados. Confere que ativo Arise, fonte main e loader de produção não foram alterados.
- Entrega local: `outputs/Arise-Events-208/{Arise.lua,RELEASE208.json,TESTS.json,Loadstring-Test208.txt,ATUALIZACAO.md}`. Fechar a Hub anterior e executar a entrada imutável de TEST208. Em Auto Claim, usar Frost Road, Yule Tree e Auto Spin. Em Inventory → Buy, escolher Yule Shop, Out of Season ou Candy Shop conforme a oferta desejada.
- Preservar perfis, configurações de duplicados, recibos de compras e leases de configurações nativas. Inventory, os dois botões do Index, Bank, duplicados com destrancamento até S, Gift Rush sem TP e a progressão Blizzard permanecem presentes.

## Validação e limites

Testes cobrem o protocolo atualizado de giro, troca de recompensa, recibos/intervalo, quote pago manual, labels e roteamento da temporada, exclusão dos controladores arquivados, 88 ofertas nativas com imagens e limites e propriedade de skins, além das regressões anteriores na fonte e no runtime protegido. Os dados nativos capturados estão em `tests/fixtures/shops208.json`.

O estado nativo foi consultado sem comprar itens, contribuir para a árvore ou invocar eventos. A consulta anterior mostrou zero resgates prontos para Frost Road/Yule Tree; isso não comprova um resgate novo. O teste do giro e o carregamento final licenciado são registrados após a publicação. Sessões prolongadas, toque físico no celular e novas recompensas sazonais prontas continuam como lacunas de validação. Preferências auxiliares de duplicados/inverno continuam fora da exportação compartilhada de configurações.

## Rollback

Entrada anterior TEST207-R2: `https://raw.githubusercontent.com/VykronHubOfficial/VykronHub-Loader/68792d86a406dbe4e08799840011b02489eef324/loader-arise-166.lua`. Fechar a Hub conectada para liberar leases e preservar recibos antes da troca. Como TEST208 desativa preferências de funções arquivadas, uma versão anterior não deve ser usada para reativá-las sem revisão. Publicar rollback em um novo commit limitado ao Arise e aos metadados de teste, preservando alterações de outros jogos.
