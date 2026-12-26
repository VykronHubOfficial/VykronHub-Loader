# Arise — catálogo informativo no teste original

Repositório: VykronHubOfficial/UI-test, branch main. Base anterior: 97ba2948fa5f2fdc328d5d56588344504b5389f2 (TEST226). Esta integração usa os componentes existentes da Hub e não cria outra janela de prévia.

Os cartões The Frozen Throne, Champion Trials e Boundless Castle entram no seletor de Dungeon. Frozen Throne fica em Eventos; os outros dois em Mundo. Essas categorias são escolhas da interface. Os cartões abrem informações e preservam o modo de automação selecionado. São identificados por CatalogId, separados de ModeId; não entram na fila de gameplay. Idiomas PT/EN/ES, volta ao scroll anterior e contador real dos cartões são cobertos.

O registro MODES-CLIENT-OBSERVATIONS285.json contém o que foi efetivamente visto no cliente. Champion Trials: The Fang's Hollow, The Brood Nest e The Red Gate, incluindo chefes, requisitos visíveis, selos e receitas exibidas. No Fang's Hollow foram observados 15 quartos, objetivo de atrair os ataques de Kasaka aos marcadores, penalidade de tempo ao sofrer dano, preservação do selo após derrota e retorno ao checkpoint do quarto 9. A origem da seleção de Play Again não foi estabelecida. Os dados de menu não equivalem à validação de vitória, de drops ou de crafting.

## Arquivos e atualização manual

- src/ui/abas/dungeon/mode-catalog285.lua: dados informativos traduzidos.
- src/ui/abas/dungeon/mode-grid.lua: integração aos cartões e painel de detalhes existentes.
- build/ordem.txt: catálogo carregado imediatamente antes da grade.
- docs/MODES-CLIENT-OBSERVATIONS285.json: observações completas, com limitações.

O teste visual independente anterior permanece separado. O pacote do teste original é recomposto como VYKRON-ARISE-FORGE-TEST285, mantendo licença, proteção Weak e perfis VykronHub/UI-test/. O loader test/ui-forge-001/loader-ui-test.lua aponta para um pacote imutável com este identificador e valida tamanho/manifesto. Entrada, combate, habilidades e replay automatizados dos três modos não foram implementados. O ativo e o servidor de keys não são alterados.

## Verificação

```powershell
python tests/mode_catalog285_test.py --luau CAMINHO/luau.exe --compile CAMINHO/luau-compile.exe
python tests/dungeon_mode_grid_test.py CAMINHO/luau.exe
```

Compilação dos dois módulos, catálogo, integração e navegação no ambiente simulado passaram. A regressão existente passou 114 verificações. Abertura real desta integração, layouts em todas as telas, toque, assets dedicados e automação de gameplay permanecem não validados.

Composição: python tools/build.py --compile CAMINHO/luau-compile.exe, seguida de python tools/protect-winter205.py CAMINHO/luau-compile.exe. O literal licenciado é comparado byte a byte antes da proteção; o artefato final também é compilado. Verificação: tools/verify-mode-catalog285.py. O pacote público recebe somente dist/script-ofuscado.lua como Arise.lua, nunca o dist/script.lua privado.

Runtime: VykronHubOfficial/VykronHub-Loader, test/ui-forge-001, Arise.lua e RELEASE-UI-TEST285.json. Fontes: VykronHubOfficial/UI-test/main. O README contém o link de teste original. Não usar a prévia independente para validar a integração completa.

Rollback do teste público: restaurar o loader-ui-test.lua e os arquivos alterados do commit bb37246ee23b81482cb3f24361c64878e39455c2 por novo commit na mesma branch de teste. Para retirar também o catálogo dos fontes, a base original era 97ba2948fa5f2fdc328d5d56588344504b5389f2. Os arquivos fonte modulares são distintos do Arise.lua gerado. Mouse/toque físico, Android/Delta, abertura real do novo pacote e sessões prolongadas não foram validados nesta entrega.
