# LOADER-PROGRESS-140 — teste

Mantém partes de 128KiB e hash completo; baixa até quatro partes em paralelo. Após erro/cancelamento, sinaliza parada aos outros workers e limita limpeza. Continua exigindo licença e a mesma versão/índice/offset/tamanho em todas as partes.

SHA256 nativo do executor só é usado após um vetor conhecido (abc) e precisa coincidir com o manifest. Função ausente, travada (limite de 8s), incorreta ou com resultado divergente cai para SHA256 portátil. A conferência portátil informa percentual e tem limite de 120s; falhas aparecem em vermelho. Nenhuma integridade é dispensada.

Progresso: etapa 1/3, percentual, partes concluídas/total e segundos; etapa 2/3, hash rápido ou percentual portátil e segundos; etapa 3/3, arquivo conferido e abrindo Hub. O texto final de integridade não fica parado durante compilação. Diagnósticos distinguem a parte real e os estágios locais de verificação/abertura.

Testes: instalador e fonte interna compilados; 18 verificações portáteis e 25 de concorrência/hash incluindo limite de quatro, montagem fora de ordem, adulteração, negação, cancelamento, hash nativo incorreto e travado; 41 de rede e idioma. Teste portátil: python tests/progress140.py CAMINHO/luau.exe.

Medição real na Guih: 2.648.741 bytes, 22 respostas, HTTP200, hash nativo correto, transferência+verificação 2192ms. Versão 139 sequencial: 10652ms. Não mede autenticação, compilação e criação da interface; PC afetado pendente.

Fonte: VykronHub-Loader/test/loader-progress-140/loader.lua. Destino de teste: test-quests/loader-progress-test.lua. Loader ativo main permanece 034ff51e90c6cdc976f5913b45247e03879b7155. Servidor continua DELIVERY-139; runtime Arise.lua protegido TEST136 permanece intacto. Sem nova ofuscação. Este arquivo não deve ser publicado como Arise.lua.

Rollback: reexecutar main/loader.lua, que restaura os instaladores locais VykronHub/Loader.luau e AutoExecute.luau. Não apaga perfis ou dados de licença. Para retestar a versão anterior, usar loader-chunks-test.lua de fe8afd354e5c7906a10d4f5dc344cdf23c746a83.
