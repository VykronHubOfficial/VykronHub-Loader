# Vykron Hub / Loader KEY144 — ativo

Correção: salvar a key imediatamente após validação online, antes de download/compilação. Gravação verificada por releitura em VykronHub/license-backup.json e VykronHub/license.json. Recupera a revisão válida mais recente, inclusive se o arquivo principal estiver corrompido, ausente ou uma escrita for ignorada silenciosamente. A pasta antiga AriseStudyHub é lida como último recurso; nunca é apagada.

Chaves de outros jogos, vínculos e confirmação de inicialização são preservados. A licença continua obrigatoriamente validada online em cada abertura; backup não concede acesso offline. Não salva key recusada pelo servidor. Sessões e identidade do dispositivo continuam no fluxo existente.

Repo VykronHubOfficial/VykronHub-Loader; branch main. Fontes: loader.lua e key-store144.luau. Não gera nem muda Arise.lua: runtime atual permanece ACTIVE227. Este repositório de loader é separado de vykron-script-modular/src/ e do histórico de distribuição script.lua.

Build/checks: python tests/key_store144.py <luau.exe>; tests/progress140.py compila loader.lua e sua fonte interna. Executados também cache142.py, ux141.py, autoexecute143.py e ready-visibility.py. Total 145 checks aprovados. Nenhuma alteração na ofuscação/licença do runtime.

Loader oficial: https://raw.githubusercontent.com/VykronHubOfficial/VykronHub-Loader/refs/heads/main/loader.lua

Rollback: reexecutar o loader oficial refs/heads/main/loader.lua. Não apagar license.json, backup, device.txt ou perfis. O loader anterior ignora o backup e continua lendo o campo byGame.

Ativo autorizado explicitamente. Base de rollback do loader: f12ff8891ccf571c4ab1686b05b2a6475e1e029a. Restaurar apenas loader.lua por novo commit, preservando arquivos de key/dispositivo e perfis. Pendências: confirmar reinício em um celular físico e em executores com armazenamento restrito; gravação inexistente é detectada e informada.
