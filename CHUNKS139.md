# LICENSED CHUNKS 139

Relatório LOADER-ARISE-138 do amigo: identificação e ativação HTTP200; três transportes request/http_request/http.request esgotaram 12s cada em /v1/script, mesmo com identity. O timeout não foi reproduzido na Guih.

Rotas opcionais POST /v1/script-manifest e POST /v1/script-chunk. Ambas exigem a mesma sessão/dispositivo e revalidam licença após buscar o runtime, inclusive vindo do cache. Mantém /v1/script e renovação compatíveis. Cada parte contém até 131072 bytes (base64, JSON abaixo de 176KB). Manifest informa tamanho, SHA256 e contagem. A parte exige hash exato e índice inteiro válido; mudança de versão retorna SCRIPT_CHANGED sem misturar arquivos. Não adiciona gravações em keys.json nem acessos novos; cache de código continua com os mesmos limites.

Loader teste: somente Arise usa partes; demais jogos mantêm a rota anterior. Valida índice/offset/tamanho/hash do manifest em cada resposta, decodifica base64 estritamente e confere SHA256 completo em Luau antes das verificações já existentes de licença, marcador e compilação. Mostra progresso e parte/total no diagnóstico. Reinicia uma vez se a versão mudar. Não executa arquivo incompleto. O runtime protegido continua TEST136, sem nova ofuscação.

Validação: 25 checks do serviço; 36 HTTP incluindo montagem byte a byte, recusa de hash/índice inválido e revogação durante download; 17 do loader incluindo vetores SHA, payload UTF8/binário de 2.88MB, adulteração e cancelamento; 39 de rede/idioma. Proxy, party e sharing HTTP também passaram. Pendente: PC afetado.

Publicar server.js e script-delivery.cjs em key-server/main; conferir X-Vykron-Delivery-Version: DELIVERY-139 após atualização automática. Logs [script-delivery] continuam sem key/token/corpo. Se necessário no VPS: /usr/local/bin/key-server-atualizar; systemctl is-active key-server. Rollback servidor: 12674e736dba171e702e2e612e4144ab88907633, sem restaurar dados. Loader novo só em VykronHub-Loader/test-quests/loader-chunks-test.lua até aprovação; reexecutar main/loader.lua restaura arquivos locais. Não publicar loader como Arise.lua.
