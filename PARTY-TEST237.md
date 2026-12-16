# Arise / Vykron Hub — TEST237

## O que mudou
Play in Party ganhou um painel compartilhado nas interfaces vertical e horizontal: líder por ID do Roblox, integrantes esperados, criação/entrada automática, espera por todos e coordenação de replay compatível. A conta escolhida como líder cria o grupo; participantes só entram no grupo daquele ID, pelo PartyClient.GetRooms nativo. O início exige o grupo correto, os integrantes escolhidos e confirmação autenticada das hubs. Um estranho ou líder divergente bloqueia o início. Falhas não provocam entrada solo.

Modos integrados: Heavenly Castle, Dungeon Portal, Key Dungeon, Time Trial, Boss Rush, Infinite Mode, Infinite Castle, Labyrinth, Gift Rush, Blizzard Trial, Monarch's Gauntlet e Island Rift, quando disponíveis na configuração nativa do jogo. O Heavenly usa HeavenPartyAction e respeita HeavenPartyEnabled e o calendário do jogo. Checkpoint do Heavenly: comum (Auto), perto do menor recorde (Near) ou o andar selecionado na Dungeon. O jogo continua validando os desbloqueios dos integrantes.

## Como configurar duas contas
1. Estar no mesmo servidor e carregar o loader TEST237 nas duas contas, com suas licenças válidas.
2. Selecionar o mesmo modo na Dungeon e o mesmo líder em Play in Party.
3. Na conta líder, selecionar a outra conta em Integrantes esperados. Para grupos maiores, selecionar os mesmos integrantes nas contas (cada conta inclui a si mesma e seu líder automaticamente).
4. Ligar Criar / entrar automaticamente, Play in Party e Auto Dungeon nas duas contas. Aguardar todos fica ON por padrão.
5. A conta líder escolhe dificuldade/nível/chave nas configurações normais do modo. O participante segue a entrada iniciada pelo líder.
6. Se Aguardar todos estiver OFF, apenas os integrantes selecionados já presentes no grupo entram na barreira; ainda são necessários ao menos dois participantes confirmados. Grupos com pessoas não selecionadas não são iniciados.

Líder e integrantes ficam salvos por ID; prontidão e liberações não ficam salvas. A troca de líder não promove uma conta automaticamente: o usuário escolhe o mesmo líder nas contas. Uma party nativa de outro líder é preservada e bloqueia a automação até o usuário resolver a divergência.

## Replay e limites
A coordenação utiliza o protocolo 3 autenticado existente, com cenas semânticas e validação de geração, intenção e prazo. Novos modos usam o canal de barreira portal com job separado por modo, sem alterar o servidor de licenças. Replays compatíveis já conectados ao controlador mantêm a votação sincronizada. Desligar a coordenação permite a decisão nativa/local de replay; não desliga a criação de grupos.

Heavenly: o teste automatiza o lobby e o início do grupo. O reinício SOLO de checkpoint é bloqueado durante party; o teste aguarda o replay nativo do grupo e não envia CastleAction Join para separar os jogadores. O botão de coordenação de replay não é exibido para Heavenly. No Rift, troca de ilha/nível que exigiria sair sozinho fica aguardando o grupo. Não foi implementada uma saída coordenada para trocar de ilha.

No servidor inspecionado em GuihDadesz, HeavenPartyEnabled não estava liberado. O menu nativo anuncia capacidade 6 e HeavenPartyAction, mas a hub mostra o bloqueio e aguarda; não tenta ativar o recurso do servidor.

## Edição dos andares de velocidade
Corrigido o campo que voltava para 760. As conexões Focused e FocusLost usam agora a identidade estável do campo + nome do evento, mesmo nos executores que retornam wrappers diferentes para cada acesso ao sinal. Enquanto a pessoa edita, repaints e sincronizações do layout não substituem o rascunho pelo número salvo; ao perder foco, o número é validado e persistido. A troca de layout libera o foco antes de trocar a árvore de renderização.

O novo teste reproduz wrappers não internados, apaga 760, executa repaints, digita 900, simula blur antes de FocusLost e confirma o novo valor. Também cobre 0, texto inválido, edição vertical e recarregamento. O checkpoint de entrada continua preservado. A legenda do campo passou a “Ativar velocidade no andar” para separar a velocidade do checkpoint.

## Fonte, build e atualização manual
Fonte: VykronHubOfficial/vykron-script-modular, branch test/party237. Novos arquivos: src/dungeon/party-auto237.lua e tests/party_auto237_test.py. Entradas alteradas: party-play-policy/play, hospital-replay e hooks de Gauntlet/Rift/Blizzard; UI: src/ui/abas/dungeon/party-play.lua, src/ui/floor-rules202.lua e src/ui/dual-layout216.lua. Teste de edição: tests/floor_edit237_test.py. O build inclui o novo módulo após party-play. Sandbox: build/forge-sandbox.luau e build/wrappers/sufixo0.txt.

Gerar `python tools/build.py --compile <luau-compile.exe>`; proteger `python tools/protect-winter205.py <luau-compile.exe>`; validar `python tools/verify-forge007.py`. O preset Weak, a verificação integral do literal e a licença real são preservados. Destinos: dist/script.lua e dist/script-ofuscado.lua. Publicar somente o protegido como Arise.lua em VykronHubOfficial/VykronHub-Loader, branch test/party237. O loader de teste aponta para um commit imutável do bundle e exige autorização real. Namespace: VykronHub/Party237-test/. Ativo e teste anterior não são sobrescritos.

Rollback do teste: usar o loader oficial para retornar ao ativo; não apagar os perfis. Para rever o teste, restaurar os arquivos da branch ao commit registrado no RELEASE237.json em um novo commit. As branches main do código, runtime ativo e loader devem manter seus hashes anteriores, registrados na publicação.

## Validação
Testes cobrem líder/participante, IDs inválidos, pessoas não selecionadas, líder divergente, grupo cheio/teleportando, barreira de início, capacidade, persistência, preferências isoladas e controles nas duas árvores. Testes simulados não equivalem à confirmação de duas contas teleportando juntas. Celular físico, entrada Heavenly com a flag nativa liberada e replay prolongado em grupo permanecem pendentes.
