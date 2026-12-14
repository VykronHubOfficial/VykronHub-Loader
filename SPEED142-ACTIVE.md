# Loader Speed142 — ativo

Publicação autorizada da primeira opção testada: loader rápido com cache, mantendo a hub e a interface atuais. A UI226 sob demanda não é promovida.

Quando não há cache válido, cada abertura tenta a transferência direta rápida (até8s), depois outro transporte e por último partes autenticadas. O método que funcionou não é salvo como preferência; o antigo campo downloadModes é removido, preservando chave, idioma, máscara e perfis.

O cache contém somente o runtime protegido, por versão, em VykronHub/RuntimeCache142/. Cada abertura valida a licença online e obtém manifesto autenticado. SHA256, tamanho, marcador licenciado e sessão válida são conferidos antes de reutilizar o arquivo. Atualização ou corrupção levam a nova transferência. Não há uso offline que contorne licença/revogação. Índice de cache só muda após gravação e releitura completas; falha de disco não impede a transferência autorizada.

## Atualização manual

Repositório VykronHubOfficial/VykronHub-Loader, branch main. Base940ec971d733f69b0553b86b931a8fdbaf4ad58b; fonte validada test/loader-speed142, commit936cb76f1d36e843a71bc62eac1682922559501f. Destino loader.lua com bytes idênticos ao teste. A política também está em runtime-cache142.luau. Sem regeneração de Arise.lua: runtime script.lua/main e seus outros jogos permanecem intactos. Os fontes modulares da hub continuam separados do histórico de distribuição script.lua.

```powershell
python tests/cache142.py CAMINHO/luau.exe
python tests/progress140.py CAMINHO/luau.exe
python tests/ux141.py CAMINHO/luau.exe
```

Compilar loader.lua e a fonte interna; progress140.py verifica ambos. Total86 verificações:55 de cache/licença/fallback,25 de integridade/concorrência e6 de interface/diagnóstico. As partes conservam hash final e4 trabalhadores; Base64 nativo só é usado após vetor conhecido.

```lua
loadstring(game:HttpGet("https://raw.githubusercontent.com/VykronHubOfficial/VykronHub-Loader/main/loader.lua", false))()
```

Entrega: outputs/Loader-Speed142-Active/loader.lua, RELEASE142.json, LIVE142.json, ATUALIZACAO.md e Loadstring-Official.txt. Manifesto final contém commit e SHA256. Rollback: restaurar somente loader.lua de940ec971d733f69b0553b86b931a8fdbaf4ad58b por novo commit. Reexecutar o loader restaura o cache do instalador no aparelho. Não apagar licenças ou perfis; o loader antigo ignora RuntimeCache142.

## Evidência e limites

No teste Windows/GuihDadesz, abertura completa com o mesmo ACTIVE225:5747ms na primeira execução e4726ms na segunda. Medição isolada do trecho de download/conferência:908ms e130ms. A segunda transferência usa apenas manifesto167bytes, sem baixar novamente3434365bytes. As medições não representam um celular físico.

A publicação mantém a interface atual; lazy UI e TEST226 ficam somente no teste. O loader oficial será conferido em LIVE142.json. Android/iOS físico, rede móvel instável prolongada e desempenho em outros executores permanecem pendentes.
