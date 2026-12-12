# Arise — Vykron Hub TEST209-R2 · Gear Tome

The Gear Tome panel combines the approved equipped-accessory preview and stock/EXP tiles. Its dark card has the native Gear Tome image, a clear explanation that every equipped accessory receives EXP, actual accessory images and levels, stock and EXP-per-tome values, an explicit green ON/red OFF state, a quantity field with minus/plus, presets 1/10/100 and a compact status strip.

The equipment strip reads `Equips.Acessorys` and `Inventory.Acessorys`, resolves native `Acessories` artwork, supports all equipped entries through horizontal scrolling and displays no sample equipment when empty. Images are retained when the equipment signature is unchanged, avoiding stock-refresh blinking. The Tome asset and EXP come from `ItemsInfo.GearTome`; stock comes from the loaded inventory, with zero distinguished from unavailable data.

The existing use controller is unchanged. Amount remains 1–1000, using the normal account profile, with no item request merely from opening the panel or changing quantity. Saving failure rolls back the edited value. Existing inventory eligibility, purchase/use coordination, bounded retry receipts, review confirmation and Blizzard hold remain in force. The panel expands only when pending-use review is present. Angular skin fills are kept beneath the content, with a separate numeric input-surface guard for readable editing.

The collapsible Farm category, Misc icon-size setting and prior TEST208 event/shop/spin/archive work remain installed. This delivery changes presentation and quantity controls; it does not add Grand Gear Tome usage or per-accessory targeting.

## Atualização manual

- Fonte privada: `VykronHubOfficial/vykron-script-modular`, branch `test/gear-tome-209`, base `155950a0a3750d8a5eac86d13c1a184c1633ae55`. O código modular `src/` é separado do histórico de distribuição `VykronHubOfficial/script.lua`.
- Fonte visual principal: `src/ui/gear-tome209.lua`; integração: `src/ui/abas/misc/limit-break.lua` e `build/ordem.txt`. Motor de uso preservado: `src/sellbuy/gear-tomes-and-limit-break.lua`.
- Build: `python tools/build.py --compile <luau-compile.exe>`; proteção: `python -u tools/protect-winter205.py <luau-compile.exe>`; testes: `python -u tools/verify-gear209.py`.
- Gerados: `dist/script.lua`, `dist/script-ofuscado.lua`. Publicar somente o runtime completo licenciado com proteção Weak como `Arise.lua`.
- Distribuição de teste: `VykronHubOfficial/VykronHub-Loader`, branch `test-arise-166`, `Arise.lua`, `RELEASE-2.0-TEST166.json`, `GEAR-TOME-209.md` e `loader-arise-166.lua` fixado em commit imutável. O publicador confere compilação, testes, conteúdo protegido equivalente, bootstrap e bytes/SHA256 remotos.
- Entrega local: `outputs/Arise-Gear-Tome-209/{Arise.lua,RELEASE209.json,TESTS.json,Loadstring-Test209.txt,ATUALIZACAO.md}`. Fechar a Hub anterior e executar a entrada de TEST209. Abrir Farm → Gear Tome; configurar Tomos por uso e ligar Auto usar quando desejar.
- Preservar os perfis por conta e recibos de uso pendentes. A quantidade e o estado ON/OFF anteriores são mantidos. Abrir o novo painel não liga a automação.
- Ativo Arise, main da fonte, loader de produção, outros jogos e validação de licença não fazem parte desta publicação.

## Validação e limites

Testes executam o painel real na fonte e no runtime protegido: estado ON/OFF, quantidade/presets/limites, persistência, ativos nativos, imagens e níveis equipados, estoque zero, atualização sem recriar imagens e revisão pendente. A regressão do motor cobre pausa e retomada no Blizzard, recibos e coordenação de compras.

A captura de tela pelo recurso de controle visual ficou indisponível nesta sessão. O carregamento final e a leitura do inventário serão conferidos no jogo e registrados após a publicação. Toque físico no celular, fidelidade visual por captura e uso prolongado permanecem pendentes. Não consumir tomos apenas para validar a nova aparência.

## Rollback

Entrada anterior TEST209: `https://raw.githubusercontent.com/VykronHubOfficial/VykronHub-Loader/a74ec30a12982c5e81f8c338ec095464ecb55753/loader-arise-166.lua`. Desligar Auto usar e aguardar recibos pendentes antes de trocar a versão. Preservar arquivos e leases. Publicar rollback em um novo commit limitado ao Arise e metadados de teste, sem reescrever histórico ou reverter mudanças de outros jogos.

## Compact spacing revision

TEST209-R2 removes hidden Farm sections from portrait spacing and reflows on visibility changes. Gate Sigil has a 32px two-line status instead of 64px, compact cooldown and row. Gear Tome shrinks from 430px to 352px, retaining equipped assets, controls and pending review (396px). Additional sources: src/ui/abas/farm/categorias.lua and gate-sigil.lua. First publication preserved in outputs/Arise-Gear-Tome-209-first-publication.
