# Arise / Vykron Hub — Prioridades TEST228

## Revisão atual 232: cartas no padrão de Prioridades
Cartas da Trial agora usam uma lista de uma coluna nos dois layouts, com linhas de 88px, arte nativa, nome, efeito, raridade, número e três barras de arraste. As setas e a seleção ON/OFF ficam alinhadas à direita. ON/OFF altera somente a seleção de cartas prioritárias, sem ativar o modo ou alterar Auto Cards. O arraste mantém a prévia que acompanha o ponteiro e as mesmas rotinas salvas. As barras usam cor de texto do tema e a marca de contraste persistente.

Auto Quest: o cliente observado ainda executava um catálogo anterior com 29 atividades e sem a chave quest; portanto o card não existia naquela instância. Nesta revisão o catálogo atualizado contém Auto Quest. Ao migrar uma ordem antiga sem esse card, ele é inserido após Limit Breaker; uma posição já escolhida pelo usuário permanece. O teste confirma a presença nas duas árvores de renderização. Não promover esta revisão ao ativo.

## Revisão atual 231: fila independente, Auto Quest e códigos por aba
ON/OFF de cada card agora salva somente sua participação na fila. Não altera o botão original do Limit Breaker, Auto Quest, World Boss, raids, Storm ou Farm. A função deve estar ligada em sua aba original para ficar disponível. A primeira participante disponível assume; as demais ficam pausadas, com as escolhas originais preservadas. Master OFF devolve o controle aos sistemas originais.

Auto Quest é um card separado, com build por atividade. Auto Quest e Limit Breaker obedecem a mesma ordem: a tarefa de missão pausada é guardada por proprietário e restaurada ao retomar. A troca aguarda confirmação real do equipamento. Fases internas de dano/farm do Limit Breaker também conferem a build esperada; um recibo antigo não serve como confirmação de equipamento.

Reset: a disponibilidade do Limit Breaker usa os estados do controlador nativo de reset, incluindo quadro não vazio classificado como indisponível, resgates e reset por intervalo. Antes, a fila somente reconhecia quadro vazio e podia impedir o próprio reset. Na leitura ao vivo anterior à correção, Daily e Weekly tinham quatro registros cada e estado indisponível, com Auto Reset ligado. A compra e os recibos não foram modificados; não se repetem cobranças sem a confirmação existente.

Compartilhar: Gerar código no canto superior direito gera e copia seis caracteres maiúsculos (exemplo de formato: ED34T7), usando o serviço já existente e a validade de 30 dias. Em Misc / Share Hub, o código identifica automaticamente a aba; o primeiro clique mostra uma prévia e o segundo aplica. Os códigos antigos continuam aceitos. Farm, Dungeon, Inventory, Auto Claim, Goals, Craft, Upgrades, Priorities e Misc usam escopos próprios para os campos portáveis e validados; recibos, itens privados e credenciais não são exportados. Priorities exporta ordem, participação, política e nomes de builds; o destinatário mapeia nomes únicos para seus IDs locais. Nomes ausentes ou ambíguos preservam a seleção local e aparecem na prévia como não encontrados.

Verificações específicas: tests/priority_builds229_test.py, tests/priorities228_test.py, tests/settings_share_test.py e tests/quest_reset_test.py. Incluem controles originais preservados, Auto Quest -> Limit Breaker com tarefa restaurada, confirmação de build, reset de quadro não vazio, importação entre contas, nomes duplicados, cópia automática e prévia sem mutação. A suíte consolidada e os hashes finais constam em TESTS.json e RELEASE228.json após publicar.

Publicação desta revisão: somente test/priorities228. Não promover main. Carregamento licenciado, preset Weak integral e isolamento dos arquivos de teste permanecem. Validação longa de gameplay, aparelhos físicos e reset pago até a confirmação real continuam pendentes.

Compatibilidade do compartilhamento: o teste real encontrou INVALID_PAYLOAD na lista de grupos aceitos pelo serviço. Os grupos adicionais agora usam uma extensão de dados dentro do envelope já aceito; clientes novos validam e descompactam esses grupos, e clientes anteriores os ignoram. Não houve alteração no servidor, nas sessões nem no armazenamento dos códigos. O teste de contrato confere o checksum e a lista de grupos do serviço implantado.

## Histórico das revisões anteriores

## Revisão atual: confirmação de build ao reativar
Desligar/ligar qualquer atividade invalida imediatamente a confirmação de equipamento, mesmo entre dois ciclos da fila. A próxima ativação confere a build nativa antes de liberar a atividade. Fora de uma fase delegada de dano/farm do Limit Breaker, a confirmação também verifica o equipamento atual, impedindo reutilização de um resultado antigo após troca manual. O Limit Breaker desligado não recebe autorização de execução enquanto a fila ainda processa a mudança.

tests/priority_builds229_test.py contém 80 verificações, incluindo OFF -> troca manual -> ON sem ciclo intermediário, o mesmo cenário no castelo, alteração de equipamento durante o modo e preservação da fase interna de dano do Limit Breaker. Esses cenários foram simulados com o controlador completo e respostas nativas de equipamento; a repetição prolongada com os modos reais permanece pendente. A revisão é somente de teste; main não foi promovida.

## Comportamento
Nova aba Prioridades no UP Bar vertical e na navegação horizontal. Cards por atividade, três barrinhas à esquerda para arrastar com mouse/toque, setas alternativas, filtros e restauração da ordem. A ordem e os controles são os mesmos nos dois layouts. As atividades incluem os modos registrados da hub, castelos, World Boss, Storm, quatro raids e Farm normal.

A fila começa desligada. Ao ligar, a primeira atividade ligada e disponível assume. Modos fechados, raids sem spawn, requisitos/chaves ausentes e capacidade de Tickets desconhecida não bloqueiam atividades disponíveis abaixo. Coleção, Smart Grind, Achievements, Auto Quest/Limit Breaker, Party, Guild, Gate Sigil e Arena Summon mantêm suas próprias exclusividades; a fila informa a espera e retoma quando o dono libera. Não alterar prioridades de uma transação paga em andamento.

Política de troca: concluir a partida atual (padrão) ou interromper para participar. Farm normal pode ceder imediatamente; partidas em andamento aguardam confirmação do fim no modo padrão. Replays ficam suspensos durante uma troca. O controle nativo continua responsável por entrada, combate, portais e repetição; há intervalo de 8 segundos entre pedidos de saída.

Auto Refill Tickets: Trial ou Dungeon Portal, limiar para começar, quantidade desejada ou MAX. MAX consulta a capacidade real via ExtraFunctions.GetMaxCapacity; não há limite inventado. Ao atingir a meta, libera o Refill e retoma a fila. Gastos pequenos não reiniciam o farm antes de cair abaixo do mínimo. O Refill pode funcionar pela fila sem ligar o Limit Breaker. O Refill legado do Limit Breaker também respeita a escolha de modo e meta, mantendo seus presets de time. O Portal aceita o replay nativo enquanto houver meta pendente.

## Fonte, build e publicação
Fonte: VykronHubOfficial/vykron-script-modular, branch test/priorities228, baseado na ACTIVE227 (fcfbf5a6d0c078872834838041079e1cdc24f186). A árvore src/ é independente do histórico de distribuição script.lua. Não promover a UI sob demanda TEST226 junto desta alteração.

Fontes principais: src/politicas/priorities228.lua, src/farm/priorities228.lua, src/ui/priorities228.lua. build/ordem.txt inclui os módulos. Integrações de persistência e replay permanecem nos controladores existentes. A ligação dos campos de texto dos dois layouts também devolve o valor confirmado imediatamente, evitando depender da fila de espelhamento.

Gerar: python tools/build.py --compile <luau-compile.exe>. Proteger: python tools/protect-winter205.py <luau-compile.exe>. Preset Weak integral com licença e verificação de equivalência do literal. Destinos gerados: dist/script.lua e dist/script-ofuscado.lua. Publicar o protegido como Arise.lua em VykronHubOfficial/VykronHub-Loader, branch test/priorities228.

Checks: python tools/verify-forge007.py. Testes novos incluem ordem/disponibilidade, trocas, MAX/quantidade, retorno do controle, campos compartilhados, arraste por toque, arquivo por jogador, instância atual e isolamento do pacote protegido. TESTS.json registra o resultado consolidado.

## Uso e atualização manual
Loader: https://raw.githubusercontent.com/VykronHubOfficial/VykronHub-Loader/refs/heads/test/priorities228/loader-ui-test.lua

Necessita licença Arise válida. Perfis e recibos do teste ficam em VykronHub/Priorities228-test/. A fila fica no arquivo Priorities-<UserId>.json desse diretório. O teste não altera os perfis do ativo. O launcher e a continuação por teleporte usam o mesmo namespace e branch. O runtime ativo e o loader oficial permanecem em main.

Rollback: parar o teste com VykronForgeTestStop(), quando disponível, e executar o loader oficial refs/heads/main/loader.lua?v=key144. Não apagar licenças, dispositivo nem perfis. O teste está em branch própria; não reverter arquivos de outros jogos.

## Validação pendente
Android/iOS físicos, gameplay prolongado, repetição real até MAX, transições entre todos os eventos/modos e continuação por teleporte ainda precisam de validação ao vivo. Verificação do loader será registrada após a publicação, conforme disponibilidade do cliente conectado. Sem esta observação, não afirmar que o teste foi executado no jogo.

## Revisão de apresentação e navegação
Barras de arraste com cor do texto do tema e contraste persistente; dificuldade da Trial permanece somente no Limit Breaker; seletores renomeados Build de dano e Build de farm; restauração da última página; conteúdo dos cartões do Limit Breaker limitado ao próprio painel. O AFK nativo não é desligado por este controlador sem uma atividade gerenciada ou snapshot próprio.

A saída indevida observada no castelo, configurações perdidas, expansão da vertical e desaparecimento da janela continuam sob investigação. Esta revisão não declara esses problemas resolvidos. A confirmação visual do Limit Breaker nos dois layouts permanece pendente.

## Objetivo dos castelos
Selecionar Clear entire floor desliga Repeat do checkpoint e sincroniza imediatamente o controlador e o AFK nativo. Bosses only com Repeat mantém o controle do andar escolhido; andares anteriores ainda podem avançar nativamente (incluindo entrada 999 para objetivo 1000). Target não foi alterado. Validação real de subida e repetição ainda pendente.

Teams: campo Starting floor usa o encaminhamento de entrada dos dois layouts e não é sobrescrito enquanto editado. Botão ON/OFF preserva o número e permite ignorar o limite quando desligado. Prioridades usa a arte nativa de cada modo, Ticket no refill e retrato nativo do boss de raid quando disponível; demais atividades usam símbolos próprios, sem repetir a imagem de Dungeon.

Política de troca: o botão agora abre uma lista de duas opções, marca a seleção atual e só altera a política após escolher Concluir a partida atual ou Interromper para participar. Abrir a lista não altera a configuração.

Arraste: Prioridades usa o mesmo encaminhamento de mouse/toque de Trial Cards. Ambos exibem uma prévia do card acompanhando o cursor, sem animação atrasada; rolagem de borda aumentada de 220 para 320 por segundo. A prévia é removida ao soltar/cancelar e não altera a ordem antes da confirmação.

Removida a linha duplicada de Auto Refill Tickets da apresentação do Limit Breaker; Prioridades concentra o controle visível da reposição. As builds e configurações existentes foram preservadas.

Ícones próprios de Prioridades: cabeça de formiga laranja para Dedu, coroa dourada para World Boss e raio azul-claro para Storm. Desenhados pela interface sem downloads externos, com cores preservadas nos temas.

Correção de ordem: LayoutOrder agora é propagado à árvore horizontal, movendo os cards além de atualizar a numeração. Acrescentadas 29 verificações de ordem dos cards espelhados. Os ícones desenhados foram substituídos por assets nativos: Beru/Ziru (Ant King) da Dedu, retrato de World Boss (da ilha atual quando identificada, Primal Giant como padrão) e Hurricane Token, uma recompensa nativa de Storm.

Winter Raid agora usa ItemsInfo.Snowflakes.Image (94898345914455). Storm usa o primeiro quadro da textura nativa __Assets.__Effects.__Enchants.LootAspect.1.Lightning (13780092154), conferida no cliente como 1024x1024 e Grid4x4; recorte 256x256, com tom azul-claro. Nenhuma mudança na composição da fila de Prioridades nesta revisão; a proposta de substituir Refill por Limit Breaker ainda não foi implementada.

Correção de Teams: Starting floor OFF bloqueia a troca por andar; ON exige alcançar o valor e Switch Teams ligado. OFF preserva o número. O campo e o botão possuem áreas separadas também na horizontal. Switch Teams preserva verde/vermelho independentemente do tema.

O proprietário visual dungeon-look203 também foi atualizado: ele repintava Teams em cinza e restabelecia o campo Starting floor com largura antiga. As duas apresentações agora mantêm verde/vermelho e reservam espaço para o ON/OFF.

Limit Breaker: painéis agora se posicionam a partir da borda inferior real do painel anterior, incluindo os 48px do botão Compartilhar. Corrigida também a linha de Ilha fixa, que herdava a invisibilidade do antigo Refill. Verificações de separação executadas nos dois layouts.

## Builds por prioridade e Limit Breaker
Cada card possui um seletor de time nativo na mesma linha, antes das setas. Manter atual não envia troca. A fila confirma o equipamento antes de liberar a entrada; pedidos nativos são limitados a 3 tentativas, com intervalo de 4 segundos. Times excluídos tornam a atividade indisponível até escolher outro. Teams por tempo fica pausado enquanto a fila controla a execução.

Limit Breaker substitui Auto Refill Tickets na lista, preservando a posição anteriormente atribuída ao Refill. Ele usa os controladores de missões existentes e cede para modos/eventos superiores; retoma depois. Sem missões selecionadas executáveis, resgates ou reset pendente, libera as atividades inferiores. Progressão, Collection, Smart Grind e conquistas não foram adicionadas à fila.

Build de dano e Build de farm permanecem nos mesmos campos salvos autoQuest.refillConfig.farmTeam/returnTeam, agora editados no painel de Prioridades. O seletor do card Limit Breaker usa a build de farm. Os seletores antigos ficam ocultos no Limit Breaker. A reposição continua como suporte desse sistema, acessível pelo botão Reposição de Tickets, preservando Trial/Portal, mínimo, Quantidade/MAX e escolhas salvas.

Testes novos: tests/priority_builds229_test.py cobre builds nativas confirmadas, Limit Breaker -> castelo -> Limit Breaker, espera de conclusão, pausa dos trabalhadores e preservação das preferências. A validação completa ao vivo dessas transições e o toque em aparelho físico ainda precisam de observação.

Navegação: Goals horizontal usa o mesmo troféu da vertical. Prioridades agora integra a barra inferior vertical como quinta aba, com o mesmo asset da horizontal; as outras quatro opções ficam no UP Bar. O código compartilhável de Prioridades ainda é uma proposta, não foi implementado nesta revisão.
