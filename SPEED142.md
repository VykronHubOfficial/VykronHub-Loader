# Loader Speed142 — teste isolado

Sempre tenta a transferência direta rápida em cada abertura sem cache válido. Falha transitória ou resposta inválida tenta outro transporte e depois partes autenticadas. 401/403, revogação, 429 e cancelamento não são contornados. downloadModes é removido de loader-ui.json; idioma, máscara e chave permanecem intactos. O método usado nunca vira preferência persistente.

Cache protegido por versão em VykronHub/RuntimeCache142/. Cada abertura ainda ativa/valida a licença online. Uma consulta autenticada de manifesto confirma SHA256 e tamanho da versão atual. O cache só é usado após hash completo, marcador licenciado e sessão válida. Versão nova ou arquivo corrompido inicia nova transferência rápida. O índice só muda após gravar e reler o blob inteiro; apenas o blob anterior desta pasta pode ser removido. Falha de disco apenas desativa o cache. Uma indisponibilidade transitória do manifesto não autoriza cache offline; ainda pode seguir um download completo previamente autorizado pelo servidor, como no loader normal.

O caminho em partes mantém quatro trabalhadores e valida cada parte e o SHA256 final. Decodificação Base64 nativa é usada somente se passar por vetor conhecido, com fallback portátil. O cache é do arquivo protegido, não de uma chave ou sessão.

## Repositórios e atualização manual

VykronHubOfficial/VykronHub-Loader, branch test/loader-speed142, base main940ec971d733f69b0553b86b931a8fdbaf4ad58b. Arquivo executável loader.lua; política espelhada em runtime-cache142.luau. Não há mudança em main, no servidor ou no runtime ativo de outros jogos. O loader de teste usa o Arise225 ativo para isolar a medição de rede. A UI226 com páginas sob demanda é publicada separadamente no teste UI.

```powershell
python tests/cache142.py CAMINHO/luau.exe
python tests/progress140.py CAMINHO/luau.exe
python tests/ux141.py CAMINHO/luau.exe
```

Compilar loader.lua e sua fonte interna. Publicar apenas este branch de teste. O instalador nunca deve substituir Arise.lua. Reexecutar o loader oficial restaura a versão principal. Para reverter o teste, restaurar loader.lua da base940ec971 por novo commit. O cache não altera configurações de farm e é ignorado pelo loader antigo.

```lua
loadstring(game:HttpGet("https://raw.githubusercontent.com/VykronHubOfficial/VykronHub-Loader/test/loader-speed142/loader.lua"))()
```

## Evidência e limites

Testes de versão, corrupção, sessão revogada, throttling, cancelamento, ordem de transportes, falhas de disco e preservação das preferências em tests/cache142.py. Integridade real/concorrência em progress140.py e UI/diagnóstico em ux141.py.

Medição autenticada na GuihDadesz, Windows, sem executar o runtime recebido: primeira chamada908ms, duas requisições e3434365bytes; segunda130ms, uma consulta de manifesto167bytes e cache verificado localmente. A chave e o perfil reais não foram alterados; a medição usa pasta própria LoaderSpeed142-Test. Esses tempos não incluem montagem da hub e não representam um celular físico. Toque Android/iOS, instabilidade móvel prolongada e ganho de abertura completa permanecem pendentes.
