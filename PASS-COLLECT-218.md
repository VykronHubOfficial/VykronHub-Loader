# Arise — Auto Pass Collect — TEST218

O coletor consulta PassRules.Current e IsOpen a cada ciclo, usa os dados replicados BattlePass/Battles do passe atual e descobre níveis, Premium e recompensas novas sem precisar desligar e ligar a opção. Nenhum nome ou ID de passe fica fixo no sistema. A troca de passe ou de sua definição limpa as tentativas anteriores.

Na Guih, Winter Pass/Battle15 nível120 Premium tinha167 recompensas liberadas e72 recompensas bloqueadas por stacks cheios. A coleta anterior bloqueava ClaimAll inteiro se qualquer recompensa não coubesse. Agora cada recompensa disponível usa o pedido individual nativo: Event=BattlePass, Action=Claim, Type=Free/Premium, Tier=número. O formato foi conferido no controlador nativo da tela Pass/Levels. Três pedidos foram confirmados pelos flags replicados: Free1, Premium1 e Premium2.

As recompensas cheias ou ainda indisponíveis ficam aguardando; as demais continuam. A coleta retoma quando o espaço ou a disponibilidade muda, inclusive sem trocar de passe. Premium não possuído, níveis não atingidos e recompensas já coletadas são ignorados. O contador só aumenta com confirmação replicada. Uma trava compartilhada impede sobreposição entre Auto Pass e Collection, com espera e novas tentativas por recompensa sem travar a fila inteira. Panic, desligar a opção, carregamento e encerramento são respeitados.

O validador de recompensas já existente resolve os catálogos no contexto do executor e volta a consultá-los, evitando reter tabelas antigas. A tentativa de usar PassRules.Missing diretamente revelou uma restrição de require interno no cliente; a versão final reutiliza o validador da Hub. PassRules permanece como fonte do passe e de sua disponibilidade. Não houve compras, desbloqueio de Premium, exclusões ou alteração de inventário além dos três resgates de recompensa autorizados no teste ao vivo.

## Atualização manual

Fonte privada: VykronHubOfficial/vykron-script-modular, branch test/pass-collect-218. Base main: 4c99e0b7581748179b99016b35526df5d44a82a6. Fontes: src/claim/pass218.lua, src/claim/auto-claim.lua, src/politicas/purchase-policy.lua e src/collection/runtime.lua. Manifesto: build/ordem.txt. A fonte modular é distinta do histórico da distribuição script.lua.

1. python tools/build.py --compile CAMINHO/luau-compile.exe
2. python tools/protect-winter205.py CAMINHO/luau-compile.exe
3. python tools/verify-forge007.py
4. python tools/publish-pass218.py

Gerados: dist/script.lua licenciado e dist/script-ofuscado.lua protegido Weak, com equivalência literal conferida. O artefato de distribuição dist/pass218-test-runtime.lua acrescenta o namespace de teste já existente build/forge-sandbox.luau ao protegido. Repositório de distribuição: VykronHubOfficial/VykronHub-Loader, branch test/pass-collect-218, Arise.lua e loader-ui-test.lua. O launcher exige licença Arise real e preserva perfis de teste em VykronHub/UI-test/. Os branches main de fonte, distribuição ativa e loader permanecem inalterados, assim como os testes anteriores.

Entrega local outputs/Arise-Pass-Collect-218: Arise.lua, RELEASE218.json, TESTS.json, LIVE218.json, Loadstring-Test218.txt e ATUALIZACAO.md. Commits, SHA256 e verificação remota são registrados no manifesto da entrega. Execute o loader fornecido uma vez para carregar o teste. Para retornar ao ativo, encerre a Hub de teste e execute o loader oficial normal. Não reescreva histórico nem substitua outros jogos.

## Validação e pendências

pass218_test verifica troca de passe, alteração de recompensas no mesmo passe, Premium, níveis, flags numéricos e string, capacidade, confirmação, reenvio, falhas de dados, recuperação e sobreposição de callers. pass218_integration_test exercita o botão real, o coletor completo e o fallback de contexto no fonte, protegido e artefato isolado. A suíte completa inclui a correção mobile217.

Houve confirmação de três resgates na conta GuihDadesz com o controlador fonte. A virada real de evento, uma sessão prolongada, mobile físico e o boot completo do protegido218 em jogo não foram verificados nesta sessão. O caso de troca de passe foi simulado em testes. A publicação de teste não promove esta alteração ao ativo.
