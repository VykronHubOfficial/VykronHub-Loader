# Teste de transferência Arise 138

Diagnóstico: Arise 2.648.741 bytes; MonsterHunters 886.152 bytes. Na Guih, entrega licenciada default/identity HTTP200 em 937/763ms. gzip explícito entregou 723.875 bytes ainda comprimidos (sem marcador legível). Isso não reproduz o timeout do amigo.

Candidato: Accept-Encoding: identity nas rotas somente de leitura; /v1/script usa a mesma seleção limitada de transportes que /v1/jogo (12s por transporte, 40s por tentativa). Pode trocar transporte em timeout nativo; respostas HTTP, inclusive 401/403/429, encerram o failover. /v1/ativar permanece separado, sem ativações concorrentes. Validação de sessão, marcador licenciado e compilação do runtime continuam obrigatórios.

39 testes simulados de rede/idioma/cancelamento/negação/corpo bruto e instalador/fonte interna compilados. Pendente: executar no PC afetado. Não aumenta zoom, muda automações nem servidor; runtime continua TEST136. Não promover loader main até aprovação.

Publicação: fonte VykronHub-Loader/test/arise-download-138/loader.lua; teste público test-quests/loader-arise-test.lua. Reexecutar main/loader.lua para rollback dos arquivos locais Loader.luau e AutoExecute.luau. Nenhum dado de licença/perfil é apagado. Não publicar este arquivo como Arise.lua.
