# Arise — TEST224 — Craft e contraste com transparência

Correção sobre TEST223, apenas no teste. Produção permanece ACTIVE222.

O controlador antigo não reabre mais Submenus ou ForgeMenu depois de atualizar Craft. A página de entrada usa somente os seis cartões novos. A margem da célula é arredondada para cima com um pixel de folga: os offsets de UDim são inteiros, e o cálculo anterior de três colunas virava -6 em vez de -6,67, ultrapassando a linha e fazendo o terceiro cartão cair para baixo. O painel reservava duas linhas, mas o jogo desenhava três. Agora a altura reservada corresponde à grade. Na vertical permanece uma coluna.

A opacidade altera superfícies; não reduz a transparência do texto. Em fundo translúcido, texto neutro ou escuro recebe cor clara e contorno preto. As cores semânticas continuam preservadas. Bordas de painéis e botões recebem branco com transparência de 0,12 independentemente da opacidade. O mesmo comportamento vale para a vertical e a horizontal e para elementos criados depois, incluindo Spectral Forge.

## Atualização manual

Fonte privada: VykronHubOfficial/UI-test, main, base c17f6f9abb033b9ab7d5cf6fdbaba729b4802b94. Arquivos: src/ui/abas/craft.lua, src/ui/craft-forge.lua, src/ui/craft-upgrades223.lua, src/ui/themes.lua, src/ui/classic-presentation213.lua, src/ui/forge002.lua e src/ui/forge001.lua; marcador em src/core/panic-gate.lua. Ordem em build/ordem.txt. src/ modular é distinto do histórico de distribuição script.lua.

```powershell
python tools/build.py --compile CAMINHO/luau-compile.exe
python tools/protect-winter205.py CAMINHO/luau-compile.exe
python tools/verify-forge007.py
python tools/publish-ui224.py
```

Gerados: dist/script.lua licenciado e dist/script-ofuscado.lua protegido Weak. Publicação exata em VykronHubOfficial/VykronHub-Loader, branch test/ui-forge-001, Arise.lua. O loader é fixado no commit imutável do pacote. A licença e a validação do launcher são mantidas. Perfis VykronHub/UI-test/ isolados do ativo; os dois layouts do teste compartilham configurações e preservam posições separadas. O runtime ativo script.lua/main, o fonte modular/main, loader/main e test-arise-166 não são alterados.

```lua
loadstring(game:HttpGet("https://raw.githubusercontent.com/VykronHubOfficial/VykronHub-Loader/test/ui-forge-001/loader-ui-test.lua"))()
```

Entrega: outputs/Arise-Forge-UI-224/Arise.lua, RELEASE224.json, TESTS.json, LIVE224.json, ATUALIZACAO.md e Loadstring-Test.txt. Manifesto final contém commits e SHA256.

Rollback: restaurar arquivos do pacote e loader de teste do commit 0fb7443bb4513ceadbcbb98ed76cd848dca77d9d por novo commit no mesmo branch. Fonte anterior c17f6f9abb033b9ab7d5cf6fdbaba729b4802b94. Ativo222 continua em 05838e377e2edab2dd9d13bc443c67e849ad29ea.

## Validação

craft_navigation223 agora verifica seis atualizações consecutivas para cada categoria de entrada, garantindo que os menus antigos permaneçam ocultos. Verifica também que os tamanhos com offsets inteiros cabem em quatro larguras sem quebra inesperada e que há altura para todas as linhas. opacity_contrast224 exercita seis temas, os dois layouts e opacidades de 100%, 75%, 25%, 0% e retorno a 100%, incluindo texto escuro selecionado.

A regressão completa, compilação do licenciado e protegido e equivalência literal constam em TESTS.json. Observação ao vivo e resultado do loader em LIVE224.json. Toques físicos Android/iOS, combate prolongado e a entrada do Hospital durante sua janela aberta continuam pendentes. A promoção ao ativo aguarda aprovação.
