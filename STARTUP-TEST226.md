# Arise TEST226 — páginas secundárias sob demanda

O teste mantém os controladores de gameplay e a apresentação vertical. Na horizontal, as páginas independentes Craft, ShadowUpgrades, CraftSpectral, CraftSpectralSelect, CraftEvents, FarmHouses e CollectionDetails começam com um contêiner leve. O conteúdo é copiado do estado atual quando a página é aberta, uma única vez. A segunda visita reutiliza os controles existentes. Pickers e templates compartilhados permanecem imediatos porque os controladores os consultam antes da navegação.

A otimização reduz objetos, ligações de eventos e estilo no primeiro carregamento; não reduz a quantidade de funcionalidades e não muda combate, compras, ofuscação ou licença. O controle de geometria e as posições dos layouts continuam compartilhados.

## Testes e entrega

Fonte de teste: VykronHubOfficial/UI-test, main, snapshot de VykronHubOfficial/vykron-script-modular/main bff216b (arquivo SHA completo no manifesto). Ordem: build/ordem.txt. Mudança em src/ui/dual-layout216.lua e testes/startup_lazy226_test.py. src/ modular é distinto do histórico de distribuição script.lua.

```powershell
python tools/build.py --compile CAMINHO/luau-compile.exe
python tools/protect-winter205.py CAMINHO/luau-compile.exe
python tools/verify-forge007.py
```

Gerados dist/script.lua licenciado e dist/script-ofuscado.lua protegido Weak. Runtime de teste em VykronHubOfficial/VykronHub-Loader, test/ui-forge-001, Arise.lua; o loader aponta ao commit imutável do pacote. Perfis isolados VykronHub/UI-test/. A chave continua validada. Produção, loader/main, servidor, outros jogos e teste regular não são alterados. O loader rápido/cache142 é um teste separado em test/loader-speed142, que usa o runtime ativo para medir somente rede.

```lua
loadstring(game:HttpGet("https://raw.githubusercontent.com/VykronHubOfficial/VykronHub-Loader/test/ui-forge-001/loader-ui-test.lua"))()
```

Entrega: outputs/Arise-Startup-TEST226/{Arise.lua,RELEASE226.json,TESTS.json,LIVE226.json,ATUALIZACAO.md,Loadstring-Test.txt}. Manifesto inclui commits, SHA256 e total. Regressão integral fonte/protegido:7395 verificações. Cobertura: conteúdo ausente no boot, construção no primeiro acesso, navegação normal e local, reutilização em novas visitas e troca vertical/horizontal. Pickers, runas, loja e perfis também são exercitados pela regressão.

Rollback: restaurar o loader de teste e o pacote do commit c8ee5a4d8ac0aa81306468577b531722be342f6d por novo commit. Fonte UI anterior6b8d87f2cd83f1f42c498f6750b5ea93c9060bc1. Toque físico Android/iOS, sessões prolongadas e o ganho da abertura completa em celulares continuam pendentes.
