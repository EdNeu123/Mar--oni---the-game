> **UPGRADE — visão anterior preservada (04/12/2026).** Este guia não é o escopo ativo. Consulte [MARE-ONI-BASE.md](MARE-ONI-BASE.md), [CHECKLIST-MARE-ONI.md](CHECKLIST-MARE-ONI.md) e [BACKLOG-UPGRADES.md](BACKLOG-UPGRADES.md). Regras antigas conflitantes são históricas, não tarefas. Conteúdo original abaixo preservado integralmente.

# MARÉ ONI — Guerras da Maré

*Guia de design, produção e retomada. Versão 1.7. Regras, tempos e volumes são hipóteses de teste.*

O [checklist da primeira guerra](#8-checklist-de-produção) orienta o início. Consulte as [regras detalhadas](#10-especificação-de-partida), os [controles e o HUD](#11-botões-câmera-e-hud), a [loja e os códigos](#12-inventário-resgate-e-loja) e os [bots](#13-bots-dificuldade-e-aprendizado) ao implementar cada sistema.

## Regra de entrega e aceite

Esta seção vale para toda implementação, revisão e correção de MARÉ ONI, com qualquer modelo ou provedor. **A entrega é definida pelo pedido do usuário, pelos parâmetros vigentes do projeto e pelas referências que ele indicou. Escolhas de implementação servem a esses critérios.**

1. **Antes de editar**, leia o pedido inteiro, as seções relevantes deste guia, o checklist e as referências aplicáveis. Registre o que precisa aparecer na entrega, o que é decisão de implementação e o que ainda depende de esclarecimento. Em caso de conflito, siga a atualização explícita mais recente do usuário e reflita a decisão no guia.
2. **Trate cada requisito como verificável.** Para cada correção, mantenha uma lista curta com requisito, referência ou trecho do guia, resultado esperado e evidência de verificação. As referências orientam escala, composição, legibilidade e comportamento, conforme o que o usuário pediu para aproveitar.
3. **Mantenha o escopo e o padrão acordados.** Componentes gerados automaticamente, blocos de teste e placeholders só contam para um marco de protótipo quando esse recorte tiver sido autorizado. Se uma restrição impedir uma parte, registre o bloqueio e o que ficou pendente. Peça decisão antes de substituir um requisito ou mudar significativamente a proposta.
4. **Verifique a experiência no uso real.** Teste as ações no Studio e confira a aparência no viewport com a câmera e nas escalas que o jogador usa. Para mapa, confira a vista geral e a vista regional, navegue por estradas, portos, fronteiras e travessias. Para HUD, confira hierarquia, legibilidade e estados reais em jogo. Um teste de script, uma contagem ou uma captura do minimapa cobre apenas o critério que demonstrou.
5. **Feche a entrega com rastreabilidade.** Compare o resultado com cada item do pedido e do checklist. Declare concluído somente o escopo que passou. Identifique claramente qualquer entrega parcial, critério pendente ou teste que não foi executado. Registre a versão, as evidências e os pontos em aberto no histórico do guia.
6. **Use o guia para orientar o trabalho.** Registre previamente as decisões que delimitam a execução. Na conclusão, documente o observado e seus limites. Qualquer item fora do padrão acordado volta para correção e fica fora do aceite final.

| Critério do projeto | Evidência mínima quando o escopo incluir esse critério |
|---|---|
| **Mapa-múndi e construção regional** | Comparação com as referências em vista geral e em zoom de partida. Verificar massas de terra, mar aberto, costas, relevo, assentamentos, fronteiras e rotas legíveis. |
| **Dominação terrestre e naval** | Demonstrar marcha em uma fronteira, embarque, travessia, desembarque e conquista. Conferir a extensão do domínio no terreno e no mapa. |
| **Identidade e HUD** | Conferir a direção de anime medieval, os biomas e o clima na cena. Demonstrar a seleção de tropas, ordens, status territorial e leitura do HUD na câmera real. |
| **Modos de 10, 28 e 50** | Registrar separadamente o que foi testado em cada escala. Um teste solo valida apenas as ações observadas naquela sessão. |

**Estado da revisão Atlas v12 + macro v1:** atlas com 20 ilhas de tamanhos e distâncias alternados, 76 províncias, tropas, Provisões, percentual de ataque, combate, captura, controle do mundo e relógio de 40 minutos. A versão 26 do Roblox demonstra a HUD macro e um ataque completo no teste solo. Cinquenta clientes, alianças, construções e fila de múltiplos ataques seguem pendentes.

## 1. O jogo

**Estratégia multiplayer de comando de tropas, em tempo real, com câmera aérea e guerra por territórios num mapa-múndi.** Cada jogador escolhe um comandante, recruta esquadrões e dá ordens de movimento, ataque, defesa e retirada. A facção vence ligando suas conquistas à base e sustentando a posse de objetivos estratégicos.

A câmera alterna entre a visão de campanha, onde aparecem fronteiras e linhas de suprimento, e a visão próxima, onde o jogador seleciona esquadrões e vê formações e animações. O comandante começa como uma unidade especial controlada pelo mesmo sistema de ordens. O projeto parte dessa câmera aérea. Controlar diretamente o comandante é uma decisão futura.

**Exemplo:** Hirotsune reúne tropas no porto e prepara uma travessia. O adversário captura o estreito atrás dele e corta a ligação com a capital. O jogador pode dividir as tropas para reabrir a linha, pedir ajuda ou recuar em segurança. Enquanto isso, Tomotsugu tenta segurar a fortaleza que vale pontos.

## 2. Modos e mapa-múndi

### Regra principal do atlas

As referências do usuário definem duas escalas de leitura. O mapa-múndi mostra continentes, ilhas distantes e mar aberto. O mapa regional aproxima fronteiras, povoações, montanhas, florestas e caminhos. Elas orientam a escala e a lógica de conquista do **atlas original** de MARÉ ONI.

![Referência de escala continental e separação por mar](referencias-mare-oni/originais/mapa-mundi-referencia.png)

![Referência de fronteiras, estradas e relevo regional](referencias-mare-oni/originais/mapa-regional-referencia.png)

![Atlas macro de 20 ilhas para 50 jogadores](referencias-mare-oni/mapa-macro-20.jpg)

- **Na mesma massa de terra:** um esquadrão pode marchar entre províncias vizinhas por estrada, passagem ou fronteira válida. A conquista terrestre depende de ocupar a província.
- **Entre massas de terra:** as rotas são marítimas e ligam ancoradouros. O jogador reúne as tropas e o navio de guerra no porto, embarca, navega e desembarca no porto de destino. Sem ponte entre ilhas, travessia rasa entre continentes ou movimento terrestre sobre mar aberto.
- **Logística futura:** fronteiras aliadas conectam o suprimento por terra. Uma ligação marítima requer portos operacionais nos dois lados e pode ser bloqueada por uma frota. Bloqueio, combate naval e captura de portos são próximos marcos de gameplay.
- **Escala do bloco inicial:** oceano de referência de 42.000 × 36.000 studs, 20 ilhas de tamanhos e distâncias alternados, 76 províncias, 42 portos de rota, 56 ligações terrestres e 21 travessias navais. As ilhas foram ampliadas para receber até 50 jogadores somando todas as frentes. A área liberada em cada modo depende dos testes com 10, 28 e 50 jogadores.


Os números representam **jogadores totais por servidor de partida**, incluindo as facções adversárias.

| Modo | Composição proposta | Províncias para testar | Escopo |
|---|---|---:|---|
| **Fronteira · 10** | 2 facções de 5 | 9–13 | Um recorte do atlas com fronteiras em terra e pelo menos uma travessia naval real. Primeiro modo a entregar. |
| **Guerra dos Clãs · 28** | 4 facções de 7 | 21–33 | Duas frentes por facção, portos, capitais e pântanos. Primeiro teste de diplomacia entre frentes. |
| **Conquista Mundial · 50** | 5 facções de 10 | 35–55 | Arquipélago com regiões conectadas, travessias marítimas, capitais e eventos regionais. Depende do teste de carga. |

Cada escala abre um recorte ou conjunto de regiões do mapa-múndi para sua quantidade de jogadores. A topologia tem ligações legíveis, capitais com mais de uma saída e rotas alternativas para atacar um centro importante. O tempo de deslocamento é mais importante que o tamanho visual. Os modos de 28 e 50 são metas de teste, com tamanho, duração e limite de unidades a validar no Studio.

### Regiões e função estratégica

| Região | Função no mapa | Arte e detalhe de produção |
|---|---|---|
| **Ilha dos Sinos** | Ilha intermediária alcançada por navio. Farol, templo e ancoradouro ligam-se por caminhos terrestres dentro da ilha. | Rocha cinza, lírios carmim, mar verde e lanternas âmbar. |
| **Pântano de Yasumasa** | Passarelas permanentes e um caminho curto disponível na maré baixa. A mudança é anunciada no mapa. | Ocre, verde-musgo, turfa e totens acima dos juncos. Use silhuetas baixas para o jogador enxergar suas tropas. |
| **Fortaleza de Kanetomo** | Três terraços com acessos distintos. O portão central concentra pressão e as escadas permitem cercar a posição. | Bordos vermelhos, calcário, madeira laqueada e bronze. Escadas e rampas precisam ser visíveis da câmera aérea. |
| **Costa de Hirotsune** | Portos de travessia. Navios partem por rotas fixas na primeira versão marítima. | Falésias claras, espuma, cordames e bandeiras verdes. |
| **Cascatas de Kiyochika** | Rotas escondidas que recompensam reconhecimento e emboscada. | Pedra violeta, água clara e bruma localizada nas bordas do mapa. |
| **Domínio de Kojiro** | Cruzamento de estradas, fortalezas e mercados onde um avanço pelo centro pode ser desviado pelos flancos. | Lacado preto, carmim, pano cru e telhados angulares. |

![Estudo visual do Pântano de Yasumasa](referencias-mare-oni/pantano-de-yasumasa.png)

![Estudo visual da Fortaleza de Kanetomo](referencias-mare-oni/fortaleza-de-kanetomo.png)

As ilustrações servem como referência de materiais e marcos. A topologia jogável vem dos testes de distância, gargalos e alternativas. O projeto começa pelo mapa regional de 10, com uma visão de campanha que pode crescer até o arquipélago.

## 3. Regras da campanha

1. **Preparação.** O servidor divide os jogadores em facções. Cada jogador começa com um comandante, um posto de recrutamento e um pequeno contingente na região inicial da facção.
2. **Expansão.** Capturar uma província exige manter pelo menos um esquadrão apto na área por um período de teste de 12 segundos. Presença inimiga pausa a captura. Unidades em retirada e reforços ainda em trânsito ficam fora da contagem.
3. **Suprimento.** Uma cadeia de províncias aliadas até a capital mantém a província abastecida. Um corte mantém a posse e os esquadrões existentes, mas suspende a receita local e o recrutamento avançado. Postos isolados continuam contestáveis. O mapa destaca onde ocorreu o corte.
4. **Economia.** Começar com um recurso de partida, **Provisões**. Todos recebem renda básica igual e províncias abastecidas dão uma renda adicional com teto de teste. Gastar em novos esquadrões, reposição ou uma melhoria temporária de posto. Os efeitos e preços ficam visíveis. Provisões zeram entre partidas.
5. **Fortificação.** Escolher um encaixe de posto ou cobertura onde a geografia justificar. O rival pode contornar ou demolir. Melhorias de partida pertencem à facção, sob regras iguais.
6. **Vitória inicial.** A cada 30 s, a facção ganha 1 ponto por objetivo estratégico abastecido. Começar com 20 minutos no modo Fronteira. Vence o maior placar. Em empate, testar uma prorrogação curta com o primeiro avanço no placar decidindo. Se persistir a igualdade, registrar empate.

**Posse de capital:** perder a capital pode cortar o abastecimento e mudar radicalmente a guerra. No protótipo, a partida continua com as tropas em campo. Projetar uma zona de reorganização da facção para evitar eliminar um jogador cedo demais. Definir nas fases de teste como repartir seus esquadrões quando alguém sair, começando por uma retirada temporária e redistribuição limitada, com registro de abuso.

## 4. Tropas, comandantes e boss

| Tipo | Papel | Resposta do adversário |
|---|---|---|
| **Infantaria** | Ocupa, mantém a linha e protege unidades leves. | Pressionar pelos flancos ou usar ataque à distância. |
| **Lanceiros** | Cobrem uma frente contra investidas. | Atacar de outro ângulo ou quebrar a formação com fogo à distância. |
| **Arqueiros** | Pressionam de trás da linha, com alcance anunciado. | Fechar distância, usar cobertura ou forçar retirada. |
| **Batedores** | Revelam caminho e detectam uma rota alternativa. | Interceptar nas travessias e manter vigilância. |
| **Cerco** | Abre muralhas e postos. | Mobilidade baixa e necessidade de escolta. |
| **Espíritos da Maré** | Unidade mítica regional, com poucos esquadrões simultâneos. | Aviso visível e contraunidade definida em teste. |

Começar com infantaria, lanceiros e arqueiros. Cada esquadrão recebe ordens em grupo, tem formação, alvo, alcance, vida e custo visíveis. Comandar em lote e usar pontos de reunião deve funcionar antes de aumentar o número de tropas. Ataque automático segue alcance e postura escolhidos. O servidor decide navegação autorizada, dano, captura e economia.

| Comandante | Identidade e paleta | Poder tático obtido em jogo |
|---|---|---|
| **Yasumasa** | Oni largo, chifres, cordas e placas cor de terra. | Investida de vanguarda com preparação visível, contida por lanceiros preparados. |
| **Hirotsune** | Elmo pontudo, cabelo prateado e lamelar verde-mar. | Onda que pressiona uma passagem, anunciada antes do avanço. |
| **Tomotsugu** | Duas tranças claras, elmo escuro e estandarte bordô. | Estandarte destruível que protege uma formação contra deslocamento. |
| **Kanetomo** | Coroa dourada, juba cobre e carmim de outono. | Folhas que atrapalham reforços numa faixa por tempo curto. |
| **Kiyochika** | Rosto de porcelana rachada, cabelo pálido e violeta frio. | Cortina de bruma que encobre uma manobra curta, com saída identificável. |
| **Kojiro** | Cabelo preto, gola vinho e placas de laca. | Postura de contra-ataque que pune avanço inimigo dentro de uma janela curta. |

Todos os poderes usam o mesmo orçamento de partida e têm aviso, alcance, resposta e recarga. Testar dois comandantes primeiro. Os outros entram depois do teste de leitura, utilidade e balanceamento.

![Yasumasa e Hirotsune](referencias-mare-oni/yasumasa-hirotsune.png)

![Tomotsugu e Kanetomo](referencias-mare-oni/tomotsugu-kanetomo.png)

![Kiyochika e Kojiro](referencias-mare-oni/kiyochika-kojiro.png)

### Formação, recrutamento e capacidade

O jogador seleciona o esquadrão inteiro. Cada esquadrão exibe vida, postura e ordem atual. No protótipo, trate o esquadrão como uma unidade lógica no servidor e represente seus integrantes visualmente. Comece com um esquadrão de infantaria e um de arqueiros por jogador. Recrutamento usa Provisões e é concluído num posto abastecido. Uma formação em retirada libera a disputa do ponto e pode se recompor no posto.

| Tropa | Capacidade de teste | Como usar |
|---|---:|---|
| Infantaria | 1 | Linha de frente e captura. Use postura de guarda para segurar um corredor. |
| Lanceiros | 1 | Protegem flancos e arqueiros. Precisam estar parados e voltados para a investida para apará-la. |
| Arqueiros | 1 | Pressionam de longe quando há linha de visão. Reposicione antes de o inimigo encostar. |
| Batedores | 1 | Revelam rotas e acompanham o movimento inimigo. Fracos em combate frontal. |
| Cavalaria | 2 | Proposta para fase posterior. Flanqueia arqueiros e pune tropas dispersas. Sofre contra lanças preparadas. |
| Cerco | 2 | Pressiona portões e fortificações. Precisa de escolta e tem giro e deslocamento lentos. |
| Espíritos da Maré | 2 | Especialistas regionais liberados por objetivo de partida. Cada variante tem um aviso e uma resposta próprios. |

Teste local com orçamento de **4 pontos de capacidade por jogador**. A capacidade limita o exército ativo, enquanto Provisões pagam o recrutamento. No primeiro teste, só infantaria, lanceiros e arqueiros ficam disponíveis. Ajuste o orçamento por modo após medir carga e legibilidade.

### Buffs dos seis capitães

Cada capitão tem **uma aura curta de comando** e o poder tático descrito acima. A aura vale para esquadrões aliados elegíveis próximos ao capitão vivo. Comece com raio de 25 studs. A unidade recebe somente uma aura por vez, escolhida pelo capitão elegível mais próximo, com o ícone da origem no painel. Ao sair do raio ou perder o capitão, perde o efeito. A aura nunca acelera captura, aumenta renda nem concede bônus de conta. Bônus, valores e recargas são alvos de playtest.

| Capitão | Aura proposta | Quando faz diferença e como responder |
|---|---|---|
| **Yasumasa · Vanguarda** | Infantaria e cavalaria recebem **+10% de velocidade** durante uma ordem explícita de investida. | Chega mais rápido ao contato. Lanceiros preparados ainda apararam a carga. |
| **Hirotsune · Mar Seguro** | Infantaria e arqueiros recebem **+15% de velocidade** em baixios marcados, onde o terreno normalmente atrasa o avanço. | Ajuda a atravessar água rasa. O adversário pode guardar o ponto de saída. |
| **Tomotsugu · Linha Firme** | Infantaria e lanceiros em guarda sofrem **20% menos deslocamento** por empurrões. | Mantém a frente no lugar. Flanquear ou destruir o estandarte ativo quebra a defesa apoiada. |
| **Kanetomo · Mãos do Outono** | Arqueiros e cerco têm **10% menos tempo de preparação** para disparar após se reposicionar. | Ajuda em avanços por etapas. Pressione o novo local antes que a escolta chegue. |
| **Kiyochika · Passo Velado** | Batedores e infantaria leve em postura furtiva são detectados a **15% menos distância**. | Facilita aproximação por cobertura. Atacar, entrar na zona ou se expor em terreno aberto encerra a furtividade. |
| **Kojiro · Disciplina** | Infantaria e lanceiros têm **10% menos tempo de recuperação** após aparar um ataque frontal. | Premia manter a formação voltada para a ameaça. Ataques pelo flanco contornam a condição do buff. |

Teste **Yasumasa contra Tomotsugu** primeiro. Coloque infantaria, lanceiros e arqueiros nas duas equipes e confira se a carga é útil pelo flanco, se lanças preparadas seguram a frente e se a retirada funciona. Verifique também troca de aura ao cruzar o raio, capitão derrotado e duas auras sobrepostas.

### Sino Afogado e eventos regionais

A cripta do Estreito abre com aviso no mapa. O guardião faz uma badalada em área marcada e fica exposto após prender o sino no chão. Esquadrões podem entrar por duas vias. Ao cair, ele deixa o Badalo. Uma escolta leva a relíquia ao farol e, como hipótese de design, pode revelar por tempo limitado uma rota marítima alternativa que continua exigindo navios. Linha de suprimento e pontuação continuam valendo enquanto ocorre a disputa. Ajustar o evento para que abandonar a frente inteira tenha um custo perceptível.

![Guardião e cripta do Sino Afogado](referencias-mare-oni/sino-afogado.png)

## 5. Arte, UI e apresentação

- **Mapa.** Anime medieval de fantasia com arquitetura inspirada no Japão, pedra, madeira, tecidos, telhas e metais trabalhados. Paletas locais têm contraste próprio. Em aproximação, use sombras em blocos e texturas legíveis. Em vista distante, deixe a posse clara com contorno, bandeira e padrão por facção.
- **Personagens e tropas.** Modelar volumes grandes e acessórios distintivos. Manter silhueta própria para cada classe. Chifres, braçadeiras, lança e estandarte precisam ler em câmera alta. Animações de marcha, formação, investida, guarda, retirada e derrota com poses claras.
- **Itens.** Definir uma ficha com silhueta, material, cor, função, origem e ícone. Exemplos: sino de bronze com pátina, estandarte de linho bordado, elmo laqueado, fragmento de pedra do pântano e medalhas de campanha.
- **Efeitos e áudio.** Ondas, poeira, folhas e névoa do tamanho da ação. Sinais de perigo e alcance permanecem iguais entre visuais do mesmo item. Criar sinais sonoros distintos para ordem, captura, ruptura de rota e boss. Usar trilha própria ou autorizada para o jogo.
- **Interface.** Barra de recursos e placar, minimapa ou mapa estratégico, painel de esquadrões, ordens, seleção, província, recrutamento e avisos de suprimento. Em toque, prever arraste para mover a câmera, pinça para zoom e botões de ordem acessíveis. Usar ícones, texto e padrões além da cor.
- **Tutorial.** Ensinar três jogadas: selecionar e mover uma tropa, capturar e recrutar, identificar e corrigir um corte logístico. Lobby com guarda-roupa, coleção e acesso à fila. Resultado com contribuição por território, escolta e apoio.

## 6. Robux, poderes, inventário e expansão

**Princípio:** venda expressão, apresentação e conteúdo opcional. O jogador competitivo recebe as mesmas opções táticas pelas regras da partida. Uma compra jamais altera atributos, alcance, visibilidade, recarga, tropas disponíveis, renda, suprimento ou placar.

| Oferta | Exemplo | Limite para preservar a disputa |
|---|---|---|
| Skin de comandante | **Yasumasa Guardião de Basalto** e **Kanetomo Corte do Outono** | Mesmo rig jogável, silhueta reconhecível e identificação de facção. |
| Aparência de tropas | Uniformes da Guarda do Porto, estandartes, escudos e velas | Mesma formação e leitura da classe na visão aérea. |
| Efeito visual de poder | **Onda de Jade** de Hirotsune ou **Lírios de Porcelana** de Tomotsugu | Mesmo aviso, duração, área, áudio funcional e visibilidade. É o visual do poder básico. |
| Apresentação | Emotes, pose de vitória, retrato animado, brasão e vinheta de fim de partida | Ativar no lobby ou resultado. Limitar efeitos durante as ordens. |
| Tema de mapa pessoal | Salão dos Lírios, diorama da Fortaleza e cenário para fotos | Personaliza o porto pessoal ou diorama. Mapas da fila disponíveis para todos. |
| Campanha opcional | Crônicas de Yasumasa com missão lateral, boss e troféu cosmético | Capítulo paralelo. Progressão principal e filas continuam abertas a todos. |

**Poderes de gameplay:** evitar venda de poder mais forte ou de acesso antecipado a uma escolha competitiva. Para lançar um novo poder lateral, liberar o mesmo kit em todas as partidas do modo e testar tempo, posição e resposta. Se quiser monetizar o tema daquele poder, vender só a animação decorativa ou o rastro alternativo. Manter a versão padrão disponível a todos.

**Inventário permanente:** skins, uniformes, efeitos, brasões, emotes e troféus por ID. Guardar origem, posse, equipamento por slot e versão do perfil. Mostrar prévia antes de comprar. Equipamento é autorizado pelo servidor. **Fragmentos de Sino** vêm de partidas concluídas e feitos. Podem comprar cosméticos conquistáveis. Provisões têm vida restrita à partida. Maestria libera poses e cores. Começar com seis slots simples: comandante, tropa, estandarte, efeito, emote e moldura.

**Primeiras vendas:** testar uma skin direta, uma coleção visual e um passe cosmético permanente depois de validar persistência. Usar o preço exibido pelo fluxo oficial e mostrar os componentes do pacote. Produtos repetíveis ficam reservados a ofertas com uma finalidade clara. Validar compra cancelada, reconexão, recibo repetido, equipamentos já possuídos e falha no armazenamento. Registrar a concessão persistente antes de confirmar recibos. [Passes da Roblox](https://create.roblox.com/docs/production/monetization/passes) · [Dados e compras no Creator Hub](https://create.roblox.com/docs/cloud-services/data-stores/player-data-purchasing)

**Expansões:** abrir novas regiões a partir de um porto comum. Cada capítulo tem travessia própria, evento e recompensa visual. Pântano amplia decisões de maré, Fortaleza amplia cerco e Costa amplia o combate naval e a diversidade de portos. Novas províncias entram na fila comum após teste. Capítulos opcionais de história e coleções visualmente ligadas às regiões entram depois, conforme o jogo base se sustentar.

## 7. Arquitetura no Roblox Studio

| Serviço / caminho | Responsabilidade |
|---|---|
| `Workspace/MundoMaritimo/MassasDeTerra`, `Oceano` e `MarcosERelevo` | Terreno, costa, água e relevo do atlas. |
| `Workspace/MundoMaritimo/Provincias`, `Portos` e `Ligacoes` | IDs, capitais, ancoradouros, rotas terrestres e navais em pastas próprias. |
| `Workspace/MareOniRuntime/Forcas` | Representações das tropas da partida atual. |
| `ServerScriptService/MareOni/GameCore` | Sessão, relógio, facções, pontuação e encerramento. |
| `ServerScriptService/MareOni/Mechanics` | Ordens, esquadrões, combate, captura, suprimento, economia e eventos. |
| `ServerScriptService/MareOni/Progression` e `Commerce` | Perfil, inventário, conquistas, catálogo pago e recibos. |
| `ReplicatedStorage/MareOni/Shared`, `MatchState` e `Remotes` | Catálogos públicos, estado para exibição e entrada de ordens. |
| `ServerStorage/MareOni` | Modelos de tropas, estruturas, comandantes e bosses. |
| `StarterPlayer/StarterPlayerScripts/MareOni` | Câmera, seleção, comandos, toque, zoom e destaque local. |
| `StarterGui/MareOniInterface/HUD` e `Screens` | Jogo estratégico durante a partida e telas de inventário, loja, mapa e resultado. |

O servidor controla a simulação. Valide dono do esquadrão, destino, fase da partida, custo e frequência de ordens. O mapa estratégico usa os mesmos IDs de província que a simulação. Prototipe movimento em grupo e atualizações por esquadrão. Teste os limites de unidades, rede, renderização e tempo de servidor antes de definir o volume de cada modo. Use ícones agregados à distância, animações reduzidas fora de foco e dados essenciais em cada atualização. Registre a versão do lugar e o teste realizado no fim de cada sessão.

## 8. Checklist de produção

### 0 · Corrigir a base do projeto

- [x] Conferir o lugar 101277486657681 e substituir a arena compacta pelo atlas marítimo. A versão 7 fica no histórico do Studio e no arquivo local de revisão.
- [ ] Criar uma base recuperável para o protótipo de estratégia. Organizar a árvore das seções de motor, mecânicas, design e UI.
- [ ] Ajustar nome e descrição da experiência para **estratégia de tropas** quando o protótipo representar a nova proposta. Revisar a visibilidade antes da liberação.

### 1 · Primeira guerra jogável, dois clientes

- [x] Montar o atlas com cinco massas de terra separadas e validar que as estradas ficam em terra e as rotas entre ilhas ficam no mar.
- [x] Testar embarcar em navio, navegar, desembarcar e retomar uma marcha terrestre após a travessia.
- [ ] Preparar o primeiro recorte competitivo com duas capitais e objetivos terrestres e marítimos.
- [ ] Implementar câmera aérea, zoom, clique, seleção em grupo, ordem de mover, cancelar e voltar à base.
- [ ] Criar esquadrões de infantaria com formação e troca de alvo. Verificar obstáculos, formação em gargalo terrestre e retirada.
- [ ] Implementar captura neutra, disputa, troca de posse e atualização das fronteiras.
- [ ] Implementar cadeia até a capital, corte e restauração de suprimento. Mostrar o motivo de um posto não produzir.
- [ ] Criar Provisões, custo de esquadrão, ponto de reunião e limite de unidades.
- [ ] Fechar uma rodada completa com placar, empate, vitória, reinício e limpeza de tropas.

**Pronto quando:** dois clientes conseguem recrutar, disputar província, cortar uma ligação e terminar a rodada vendo as mesmas informações.

### 2 · Modo Fronteira para 10

- [ ] Fazer mapa de 9–13 províncias, capitais com saídas distintas e rota de recuperação por facção.
- [ ] Adicionar lanceiros, arqueiros, Yasumasa e Tomotsugu. Testar guarda, investida, retirada, limite de esquadrões e uma aura por unidade.
- [ ] Criar HUD com minimapa, seleção de tropas, ordens, recursos, posições e avisos de suprimento.
- [ ] Testar toque e mouse, saída de jogador, ordem duplicada, entrada tardia, desempate e retorno ao lobby.
- [ ] Testar partida 5v5. Medir deslocamento até primeira disputa, tempo de rodada, unidades visíveis, desempenho e frequência de cortes que podem ser recuperados.

### 3 · Boss, arte e progressão

- [ ] Implementar Sino Afogado, aviso, comportamento, Badalo, escolta e travessia temporária. Resolver morte e desconexão do portador.
- [ ] Completar os seis comandantes, classes restantes e as respostas claras a cada poder.
- [ ] Criar guia de modelos, cores, ícones, animações de marcha, ataque e retirada. Validar as leituras em zoom próximo e distante.
- [ ] Implementar inventário, equipamento gratuito primeiro, maestria e Fragmentos de Sino.
- [ ] Integrar uma oferta paga, com prévia, confirmação, entrega persistente e checagem de neutralidade competitiva.

### 4 · Escalar para 28 e 50

- [ ] Criar mapa de 28 com mais frentes, Pântano e Fortaleza. Validar equipes, tempos e visibilidade entre regiões.
- [ ] Medir carga com os esquadrões ativos esperados no 28. Anotar gargalos de servidor, rede e câmera em telefone.
- [ ] Prototipar Costa, portos e travessia com caminhos fixos. Testar perda de suprimento durante a viagem.
- [ ] Desenhar mapa de 50 e comparar partidas, gargalos, rotas alternativas e reconexão.
- [ ] Só liberar cada tamanho quando a simulação, UI e desempenho forem aprovados sob carga representativa. Registrar a configuração testada.
- [ ] Testar porto, primeira expansão e catálogo por região após fechar a rodada de estratégia.

## 9. Registro de retomada

| Campo | Estado |
|---|---|
| Escopo confirmado | Jogo de tropas com câmera estratégica e modos de 10, 28 e 50 jogadores totais. Anime medieval com paletas por região. |
| Último estado conhecido no Studio | Place 101277486657681, revisão Atlas v12, versão 26 no histórico do Roblox. Studio com HUD macro, 20 ilhas, 76 províncias, tropas, Provisões, ataque e controle do mundo. |
| Entrega desta revisão | Atlas de 20 ilhas de tamanhos alternados, 76 províncias, seis biomas, clima regional, oceano, HUD macro com assets gerados, pings, tropas, Provisões, percentual de ataque, recrutamento, combate, captura e relógio de 40 minutos. Fontes em src e build em build/MareOni-Atlas-v9.rbxlx. |
| Próxima entrega | Validar disputa com dois clientes e depois implementar combate naval, bloqueio de portos e suprimento integrado. Medir streaming e desempenho antes de escalar. |
| Decisões por validar | Contagem de facções, tempo de partida, limites de esquadrões e autonomia de navegação. |

Referências de mecânicas: [reforços e fortificação em RISK](https://smgstudio.freshdesk.com/support/solutions/articles/11000121590-wiki-fortify), [poderes de Age of Mythology: Retold](https://www.ageofempires.com/news/age-of-mythology-retold-available-now/) e [distritos e terreno em Civilization VI](https://store.steampowered.com/news/posts/?appids=289070&enddate=1466698473).

## 10. Especificação de partida

### Estados, tempo e economia

| Regra | Valor inicial para testar | Comportamento |
|---|---|---|
| Estado da sala | Lobby, preparação, partida, prorrogação, resultado | Mostrar vagas humanas e bots. Fixar mapa e regras antes da preparação. |
| Início | 200 Provisões por jogador e dois esquadrões | Infantaria e arqueiros já existem. O reforço inicial deixa espaço para testar uma terceira ordem. |
| Receita | 20 Provisões básicas a cada 15 s, mais 5 por província abastecida atribuída ao jogador | Teto inicial de 15 adicionais por pulso. Mostrar a origem da renda. |
| Capacidade | 4 no protótipo | Um ponto por tropa leve, dois para classes pesadas. Fila reserva a capacidade. |
| Captura | 12 s de presença elegível exclusiva | Presença dos dois times pausa. Após 3 s vazia, a barra volta gradualmente. Troca da facção atacante reinicia a barra. |
| Suprimento | Caminho aliado até uma capital funcional | Recalcular quando posse, rota ou capital mudar. Linha interrompida suspende renda local e recrutamento avançado. |
| Vitória | 20 min na Fronteira, pontuação a cada 30 s | Um ponto por objetivo abastecido por pulso. Empate abre até 90 s de prorrogação. Diferença no placar encerra a prorrogação, ou fica empatado no limite. |

**Ordem de resolver eventos:** aceitar comandos validados, simular movimento e combate, resolver captura, atualizar ligações e aplicar os pulsos de renda e placar. Um objetivo recém-conquistado entra no cálculo no próximo pulso. O HUD mostra o próximo pulso para facilitar a leitura de viradas.

**Produção.** Posto básico permite infantaria, lanceiros e arqueiros. Batedores vêm com reconhecimento, cavalaria com estábulo, cerco com oficina e espírito com santuário regional. Definir filas por posto. Cancelar antes de começar devolve o custo integral. Durante recrutamento, testar devolução de 50%. Um posto perdido cancela a produção pendente e segue a mesma regra de reembolso para os dois lados.

**Território e retorno.** Cada província tem vizinhos, dono, atacante, progresso, tipo de terreno, ponto de nascimento e fonte de suprimento. No MVP, cada posse tem um jogador responsável para a renda extra, a facção controla a rota. Se esse jogador sair, o ponto mantém posse da facção e o posto fica disponível para um aliado assumir. Ao reconectar, o jogador recupera a vaga quando ela ainda estiver reservada. Bots podem assumir temporariamente a vaga em treino e casual. Em competitivo, testar reserva, pausa curta e política de derrota separadamente.

### Ordens, combate e terreno

| Tropa | Custo de teste · preparo | Postura útil | Decisão de combate |
|---|---|---|---|
| Infantaria | 65 · 8 s | Guarda ou avanço | Ocupa e protege. Aguenta pressão, mas perde mobilidade em guarda. |
| Lanceiros | 70 · 9 s | Firmar lanças | Seguram carga frontal após breve preparação. Flanco e projéteis tiram a vantagem. |
| Arqueiros | 75 · 10 s | Manter distância | Precisam de linha de visão, preparo e escolta. |
| Batedores | 50 · 6 s | Reconhecer | Descobrem rotas, tropas e posição do inimigo. Evitam frente pesada. |
| Cavalaria | 120 · 14 s | Investir ou flanquear | A carga precisa de espaço e perde força em lama ou em lanças preparadas. |
| Cerco | 145 · 18 s | Implantar | Bate em estruturas. Montagem anunciada e retirada lenta dão resposta ao rival. |
| Espírito regional | 135 · 16 s | Varia por região | Exemplo do pântano: atravessa água rasa e deixa rastros visíveis. Exige santuário ativo. |

- **Mover** preserva o destino e evita desvios para perseguir inimigos. **Ataque-movimento** permite engajar durante o avanço. **Manter** para na posição atual. **Guarda** fixa direção. **Retirada** busca um posto aliado válido. **Parar** limpa ordens.
- **Formações:** linha para frente ampla, coluna para passagem terrestre estreita, dispersa para área. Ao atravessar gargalos, o esquadrão pode apertar a coluna e voltar à formação pedida ao sair. Mostrar prévia de encaixe ao apontar terreno.
- **Ordem em fila:** com modificador, armazenar até quatro destinos no protótipo. Ao perder conexão com o destino, avisar o jogador e parar no último ponto alcançável.
- **Alvos:** inimigo visível para ataque explícito, posição conhecida para investigar. Ações em terreno bloqueado geram indicação no local. Efeito no cliente acompanha confirmação da ordem.
- **Comandante:** uma aura por esquadrão, raio inicial de 25 studs. Poder ativo com indicador de área e recarga inicial de teste em torno de 45 s. Reavaliar as seis recargas individualmente após os primeiros duelos. Se o capitão cair, sua aura termina e ele pode retornar por um posto abastecido após um intervalo. Proposta inicial de 45 s.
- **Terreno:** estrada favorece deslocamento, baixio retarda tropas comuns, pântano favorece grupos leves, cobertura interrompe linha de visão. Rotas fechadas por evento têm relógio e caminho alternativo.
- **Névoa de guerra:** visão vem de esquadrões, faróis e postos. A HUD mostra a última informação vista com marcação de tempo. Nas filas que usam névoa, enviar ao cliente apenas os dados autorizados para sua facção.
- **Contrajogo:** confira carga contra lanças em guarda, arqueiros contra bloco lento, batedor contra visão de posto, cerco contra presença de escolta e objetivos defendidos pelo flanco. O alvo é criar situações em que mudar a ordem funciona melhor que repetir o mesmo ataque.

## 11. Botões, câmera e HUD

### Comandos por plataforma

| Ação | Computador | Toque e tablet | Retorno visual |
|---|---|---|---|
| Pan e zoom | WASD e roda. Arraste com botão do meio como alternativa. | Arrastar mapa e pinçar. | Faixa de zoom e foco no minimapa. |
| Selecionar | Clique esquerdo, arraste caixa ou Shift para somar. | Toque no esquadrão ou ative seleção múltipla e toque nos grupos. | Contorno da facção, anel e cartões. |
| Mover ou atacar | Clique direito no terreno ou no inimigo. | Botão Mover ou Atacar e toque no alvo. | Linha de rota, marcador e mensagem se bloqueada. |
| Ataque-movimento | A, depois clique no destino. | Botão Avançar e toque no destino. | Marcador próprio e postura atual no cartão. |
| Guarda e parar | G para guarda, X para parar. | Botões Guarda e Parar no painel. | Cone de frente, escudo e estado da ordem. |
| Retirada e fila | R escolhe retirada. Shift ao ordenar adiciona destino. | Botão Recuar. Alternância de fila nas opções da ordem. | Rota ao posto e lista curta de destinos. |
| Poder de capitão | Q abre mira e Esc cancela. | Toque no botão, arraste a mira e confirme. | Alcance, área telegrafada, motivo de falha e recarga. |
| Grupo de controle | Ctrl+1–4 registra e 1–4 seleciona. | Quatro atalhos opcionais no painel de esquadrões. | Número do grupo e contagem de unidades. |
| Mapa estratégico | M alterna mapa. | Botão expandir minimapa. | Posse, suprimento, objetivos e alertas. |
| Comunicação | Clique em alerta ou menu de sinais. | Toque prolongado no minimapa ou botão Sinalizar. | Ping de avançar, defender, suprimento ou boss. |

Atalhos são proposta e podem mudar no teste. Ações compartilham o mesmo comportamento no teclado e no toque. Console passa por validação própria de navegação, mira e seleção antes de ser listado como plataforma testada. [Desenvolvimento multiplataforma no Creator Hub](https://create.roblox.com/docs/projects/cross-platform)

### Telas e situações que precisam existir

| Tela | Informação e operação | Estados obrigatórios |
|---|---|---|
| **Lobby e fila** | Escolher Treino, Casual ou modo disponível. Escolher mapa, dificuldade dos bots e preencher vagas. | Sala solo, busca, cancelamento, falha e partida disponível. |
| **Escolha de comandante** | Retrato, função, aura, poder ativo e três tropas recomendadas. | Prévia, seleção, trava e tempo expirado. |
| **HUD estratégico** | Topo com placar e relógio. Canto com minimapa. Base com seleção, ordens, poder e recrutamento. | Sem seleção, seleção múltipla, comando indisponível, fase de resultado. |
| **Painel de província** | Dono, progresso, renda, conexão, terreno, posto e rotas adjacentes. | Neutra, sua, aliada, inimiga, contestada e isolada. |
| **Posto** | Fila de produção, custo, tempo, capacidade e ponto de reunião. | Sem Provisões, lotado, isolado e destruído. |
| **Inventário** | Abas de coleção, filtros por comandante e botão equipar. | Carregando, vazio, não possuído, equipado, erro e perfil indisponível. |
| **Loja** | Prévia, preço, conteúdo do pacote, origem e compatibilidade. | Posse existente, cancelamento, entrega pendente e compra entregue. |
| **Resgate** | Campo de código, botão Resgatar e resultado do servidor. | Inválido, expirado, já usado, limite atingido, entregue e tente mais tarde. |
| **Mapa de campanha** | Capítulos, portos, pré-requisitos e destino. | Acessível, bloqueado, opcional comprado e já concluído. |
| **Resultado e replay** | Placar, objetivos, renda, ações de apoio e estatísticas. | Vitória, derrota, empate e reconexão. Replay detalhado entra depois. |
| **Ajustes** | Áudio, zoom, sensibilidade, texto maior, efeitos reduzidos, interface e atalhos. | Prévia, restaurar padrão e confirmar alteração persistente. |

**Legibilidade:** bordas e padrões por facção, contraste no sol e na sombra, foco de teclado, nomes legíveis, confirmações para gastar Robux por fluxo oficial. Evitar que bandeiras ou partículas cubram tropas. Posse, suprimento e avisos precisam ser entendidos sem depender só de cor ou som. O HUD de toque deve caber em tela pequena sem cobrir a área de ordem. Jogue com volumes de efeitos baixo e alto, desative tremor e teste zoom próximo e distante.

## 12. Inventário, resgate e loja

### Catálogo e perfil

| Registro | Campos essenciais |
|---|---|
| Catálogo | ID estável, nome, tipo, slot, herói ou classe, referência de arte, descrição, origem e produto ou passe associado. |
| Perfil | Versão, itens possuídos, slots equipados, Fragmentos de Sino, maestria, capítulos e preferências. |
| Histórico de concessão | Identificador da origem, item, quantidade, data, motivo e resultado. |
| Sessão de partida | Provisões, esquadrões, objetivos, cooldown e score. Reinicia ao terminar. |

O servidor valida posse, slot, classe e compatibilidade ao equipar. Itens cosméticos permanentes têm posse única. Consumíveis de PvE, se entrarem, têm quantidades separadas. A loja usa um livro de transações que suporta reconexão, reprocessamento e migração de perfil. Um produto é concedido uma vez mesmo se o recibo chegar de novo. Separar inventário de produto da exibição de loja.

### Códigos de resgate

1. O jogador abre **Inventário → Resgatar**, cola um código e recebe resposta identificável. O cliente normaliza espaços e maiúsculas para ajudar. O servidor repete a validação.
2. Cada campanha configura código, janela de validade, recompensa fixa, limite por conta, limite global opcional e requisitos. Exemplo gratuito **PRIMEIRAMARE** concede um brasão de estreia. Códigos do tutorial podem conceder Fragmentos de Sino em quantidade definida.
3. Registrar concessão com chave do jogador e ID da campanha. Duas solicitações simultâneas da mesma conta rendem uma entrega. Limitar frequência e registrar erros agregados. Manter códigos ativos e permissões administrativas no servidor.
4. Para limitar uma campanha global, reservar uma cota de forma atômica e prever reconciliação se a concessão falhar após a reserva. No primeiro lançamento, usar limite por conta e validade. Códigos promocionais são gratuitos. Compras em Robux seguem o fluxo oficial de compra.
5. Operação inclui desativar, simular, publicar horário de expiração e verificar contagem. Testar código digitado com espaço, sem distinção de caixa, já usado, vencido, duplicado, falha de persistência e reentrada.

### Produtos, funções e expansões compráveis

| Produto | O que o jogador recebe | Oferta inicial |
|---|---|---|
| Skins e uniformes | Visual de comandante, infantaria, escudos e velas com prévia | Guardião de Basalto e Guarda do Porto |
| Efeitos de poderes | Variação visual e de áudio decorativo sem alterar sinal funcional, alcance ou tempo | Onda de Jade, Lírios de Porcelana, folhas pintadas a tinta |
| Funções sociais | Mais espaços para salvar conjuntos cosméticos e decorar um salão pessoal | Passe **Salão dos Seis** com expositores, dioramas e molduras |
| Apresentação de clã | Bandeira, retratos, animação curta de entrada e vitrine de troféus | Coleção Corte do Outono |
| DLC PvE | Acesso a capítulos cooperativos opcionais, encontros e colecionáveis narrativos | **Crônicas de Yasumasa**, expedição de três atos |
| Temas de mapa pessoal | Diorama, luz e decoração para galeria ou modo foto | Pátio dos Lírios, Porto em Festa |

Acesso permanente a capítulos e salões é candidato a passe. Dados de posse e acesso são verificados no servidor antes de abrir a atividade. Variantes de poder vendidas mantêm a mesma área, direção, telegráfica, áudio de alerta e contraste. Comparar a versão paga à base em tela pequena. Arte de mapa pago fica em conteúdo PvE opcional ou galeria. O mapa competitivo e as opções de combate ficam acessíveis pela regra do jogo. A loja adota compra de resultado visível e preço mostrado pelo Roblox. [Passes oficiais](https://create.roblox.com/docs/production/monetization/passes) · [Produtos de desenvolvedor](https://create.roblox.com/docs/production/monetization/developer-products)

### Cadência de conteúdo

- **Base:** tutorial, Fronteira, dois comandantes iniciais, inventário funcional com recompensa gratuita e um pacote visual quando a entrega estiver testada.
- **Atualização Pântano:** mapas da região para a rotação após validação, evento de maré e pacote de arte. Capítulo DLC **Crônicas de Yasumasa** conta uma história paralela e oferece um troféu e desafios próprios.
- **Atualização Fortaleza:** mais terreno vertical, modalidades de cerco e cenário pessoal Corte do Outono. Capítulo opcional segue a mesma estrutura de entrada, rota, batalha e retorno.
- **Atualização Costa:** travessias, expedições cooperativas e dioramas de navios. As rotas principais continuam no progresso geral.
- **Temporadas dos clãs:** campanhas com mapa persistente por temporada. Encerrar com histórico e recompensa visual. Testar regras de fronteira e abandono antes de guardar resultados entre servidores.

## 13. Bots, dificuldade e aprendizado

O primeiro bot precisa jogar com regras completas antes de adaptar a estratégia. A lógica tem três partes: **planejamento de facção**, **escolha de objetivos** e **execução de ordens**. A facção analisa pressão, capital e risco de ruptura. Cada comandante avalia ameaças, distância, reforços e valor do ponto. A execução usa a mesma validação das ordens humanas.

### Base tática

- Começar com abertura de reconhecimento, escolha de conexão segura e preservação de uma reserva. Identificar quem ameaça a capital e quem está isolado.
- Atribuir tarefas de capturar, defender, apoiar, reconhecer, flanquear e recuar. Penalizar comandar repetidamente para o mesmo destino e abandonar uma posição sem substituto.
- Priorizar contraunidades visíveis, guarda de lanceiros, escolta de arqueiros e rotas alternativas. Reagrupar se perder um esquadrão ou se a rota de retirada fechar.
- Coordenar os bots aliados com sinais internos. Mostrar aos humanos intenções simples como **Defendendo o Farol** ou **Indo restaurar suprimento**. Permitir pedido de ajuda por ping.
- Controlar conhecimento por visão e última posição conhecida. Bots pagam os mesmos recursos, têm os mesmos limites, alcance e cooldown e jogam com a névoa da partida.

| Nível | Estilo inicial | Limitações e capacidades |
|---|---|---|
| **Fácil** | Avanço por objetivo próximo e defesa simples. | Reação deliberadamente mais lenta. Pouca troca de formação, engaja em uma frente e avisa antes de abandonar posição. |
| **Normal** | Equilíbrio entre expansão e defesa. | Reage a perda de suprimento, escolhe contraunidades básicas e retira esquadrões muito fracos. |
| **Hard** | Operações coordenadas em duas frentes. | Explora flancos, protege arqueiros, reconhece objetivo antes de avançar e prepara reserva contra contra-ataques. |
| **Extreme** | Planeja ofensivas em etapas e reage a hábitos previsíveis. | Combina pressão, falso avanço e emboscada. Prepara a captura de uma ligação antes de pressionar capital e coordena troca de objetivos com aliados. Considera o custo de errar e evita ordenar mudança só porque surgiu um alvo. |

O Extreme deve ser difícil de ler pela qualidade das decisões. Testar se vence por defender rotas, preparar composição e reagir ao terreno. Reação, frequência de comandos e orçamento de busca têm limites configuráveis para deixar as ações observáveis. A progressão de dificuldade deve aparecer em testes sem conceder informação oculta.

### Autoaprendizado mensurável

1. Começar com estratégias nomeadas e pesos escritos à mão, variáveis conforme mapa e fase. Exemplos: expansão segura, defesa por conexão, flanco de bloqueio e ataque ao objetivo. Cada plano tem pré-condições.
2. Após partidas de treino e simulações bot contra bot, registrar resumo de mapa, lado, estratégia, vitória, tempo de suprimento, perdas e custo de desvio. Usar agregados de jogo. A política não precisa aprender com chat nem registrar conteúdo pessoal.
3. Atualizar preferências entre **estratégias permitidas** por combinação de mapa e fase. Usar um seletor com exploração limitada em treino. Medir contra adversários fixos e mapas guardados para avaliar se a escolha aprendeu algo que se sustenta.
4. Rodar candidatas em simulações com sementes reproduzíveis, lados trocados e oponentes variados. Liberar um perfil novo só após comparar taxa de vitória, duração, reação, taxa de ordens e abuso de rotas. Guardar perfil anterior para retorno.
5. Dificuldades podem compartilhar a biblioteca de planos, cada uma com limites próprios. Durante uma partida pública, aplicar a política publicada e registrar resultados para avaliação posterior. Para Extreme, medir também a capacidade de recuperar posição após perder uma rota importante.

### Início com pouca gente

| Entrada | Como o jogador começa |
|---|---|
| **Treino solo imediato** | Jogador escolhe capitão, dificuldade e mapa. Bots montam os dois lados conforme configuração. |
| **Cooperativo** | Amigos ocupam vagas da mesma facção e completam o time com bots. |
| **Casual preenchido** | Fila informa a quantidade de bots, dificuldade e política de substituição. Se entrar humano depois, assumir apenas vaga autorizada em janela definida. |
| **Competitivo** | Proposta de fila humana. Testar população e regras de desconexão antes de oferecer rank persistente. |

## 14. Stack, MVC, ferramentas e pesquisa

### Arquitetura aplicada

**Model** é a simulação de esquadrões, captura, suprimento, economia, perfis e dados de mapa. **View** é HUD, mapas, ícones e efeitos. **Controller** recebe seleção e entrada, traduz ações em pedidos de ordem e liga estado replicado à interface. **Serviços** ligam regras a etapa de partida, salvamento, compras e filas. Um Script inicial conecta os módulos de servidor. Um LocalScript conecta câmera, input e telas de cliente. O código de regra deve aceitar dados explícitos e poder ser testado sem precisar montar a interface.

| Estrutura de fonte prevista | Responsabilidade |
|---|---|
| `src/server/GameCore`, `Mechanics` | Autoridade, unidades, captura, placar e logística |
| `src/server/Bots`, `Progression`, `Commerce` | Planejamento, políticas, perfil, inventário, resgate e compras |
| `src/shared` | Tipos, IDs, mensagens, catálogo e regras compartilhadas |
| `src/client/Controllers` | Câmera, seleção, entrada e roteamento de ação |
| `src/client/Views` | HUD, minimapa, telas e efeitos locais |
| `tests` | Regras isoladas e cenários reproduzíveis |
| `referencias-mare-oni` | Direção de arte e imagens, com o guia como fonte de design |

**Fluxo:** entrada → controller → pedido ao servidor → validação e execução → atualização de estado → HUD. Rojo entra primeiro num lugar de teste separado ou em modo de build para validar o mapeamento. Trazer a geometria existente para o fluxo só depois de uma cópia recuperável e da conferência da árvore. Formatar e analisar o código Luau no projeto. Testar vários clientes no Studio e medir as áreas pesadas com MicroProfiler. Manter RTK nas saídas de terminal e usar ImageGen nas peças conceituais. [Rojo](https://create.roblox.com/docs/projects/rojo) · [Roblox Studio MCP](https://create.roblox.com/docs/studio/mcp) · [MicroProfiler](https://create.roblox.com/docs/performance-optimization/microprofiler/use-microprofiler)

### O que adaptar das referências

| Referência | Aplicação própria em MARÉ ONI |
|---|---|
| **Roworld** | Barra inferior de recursos, percentual de ataque, controle do mundo, feed de eventos e fila de ataques. Análise em [REFERENCIA-ROWORLD.md](REFERENCIA-ROWORLD.md). [Vídeo local](<C:/Users/duduz/Downloads/Screen Video (1).mp4>) |
| **RISK: Global Domination** | Fortificação de territórios conectados inspira o grafo de suprimento. [SMG Studio](https://smgstudio.freshdesk.com/support/solutions/articles/11000121590-wiki-fortify) |
| **Age of Empires IV** | Pontos de reunião e expansão de opções de produção inspiram a fila simples e o envio automático a um ponto seguro. [World’s Edge](https://www.ageofempires.com/news/age-of-empires-iv-tips-to-help-you-get-started/) |
| **Age of Mythology: Retold** | Poderes com recurso e unidades míticas inspiram escolhas dos capitães e espíritos regionais. [World’s Edge](https://www.ageofempires.com/news/age-of-mythology-retold-available-now/) |
| **Civilization VI** | Distritos baseados em terreno e vizinhança inspiram postos, portos e encaixes de fortificação. [Firaxis e 2K](https://store.steampowered.com/news/posts/?appids=289070&enddate=1466698473) |
| **Total War** | Morale e flancos inspiram posição, retirada e pressão. Moral pode virar módulo futuro depois de validar recuo manual. [Manual Total War](https://r2enc.totalwar.com/en/manual/single-player/0087_enc_page_battle_play_phase_conflict_morale/) |
| **Hearts of Iron IV** | A importância da logística inspira conexões legíveis entre capital e frente. [Paradox](https://www.paradoxinteractive.com/media/press-releases/paradox-interactive/major-hearts-of-iron-iv-expansion-released) |
| **The Conquerors 3** | Comando de forças no Roblox reforça a necessidade de uma interface rápida para exércitos e produção. [Experiência oficial](https://www.roblox.com/games/8377997/The-Conquerors-3) |
| **Rise of Nations no Roblox** | Comando territorial e seleção múltipla reforçam a importância de atalhos e de um tutorial no próprio mapa. [Experiência oficial](https://www.roblox.com/games/2569453732/Rise-of-Nations) |
| **Blox Fruits** | A aventura por regiões inspira porto, descoberta e capítulos temáticos. [Experiência oficial](https://www.roblox.com/games/2753915549/Blox-Fruits) |

## 15. Critérios de produção e aceite

- [ ] **Fundação:** verificar lugar de teste, caminho das fontes, configuração das ferramentas e cópia recuperável. Comprovar que outro modelo abre o guia e identifica a próxima entrega.
- [ ] **Ordens e mapa:** dois clientes testam seleção, rota alternativa, fila de ordens, recurso, captura e resultado. Verificar desordem de mensagens, pedido inválido e nova rodada.
- [ ] **Guerra jogável solo:** bot Normal recruta, protege a capital e tenta restaurar suprimento. A tela mostra preenchimento da sala e permite começar sem esperar fila.
- [ ] **Tropas e capitães:** validar tabela de custos, posturas, alcance, identificação, raio de aura e nenhum empilhamento. Confirmar respostas possíveis para as seis habilidades.
- [ ] **Bots e dificuldade:** executar Fácil, Normal, Hard e Extreme. Comparar resultados por mapa e lado usando a mesma política de informação e recursos. Registrar perfil e regressões.
- [ ] **HUD e acessibilidade:** testar teclado, mouse, toque e tela menor. Verificar zoom, ícones, tamanho do texto, sinais sem cor, volume e efeito reduzido.
- [ ] **Persistência:** inventário, progresso, slots, reconexão e migração. Simular armazenamento fora do ar e registrar estado pendente com mensagem clara.
- [ ] **Compras e resgate:** posse, cancelamento, entrega, recibo duplicado, validade e resgate da mesma conta em outra sessão. Testar prévia, cosméticos concorrentes e acesso de DLC.
- [ ] **Escala:** subir de dois clientes para 10, depois 28 e só então 50. Medir ordens por segundo, esquadrões ativos, custo de simulação, uso de rede e fluidez do dispositivo. Reduzir efeito distante e frequência de atualização quando necessário.
- [ ] **Conteúdo:** validar mapa e evento antes de polir arte. Revisar consistência, legibilidade aérea, tamanho de arquivo, origem e licença de modelos, fontes, efeitos e áudio.
- [ ] **Operação:** versionar catálogo, políticas de bot, configuração de resgate e mapas. Definir o que acontece se loja, inventário ou partida ficar indisponível. Testar desligamento de recurso e retorno à versão anterior.
- [ ] **Lançamento:** rodada fechada com novos jogadores, corrigir obstáculos do tutorial e só disponibilizar recursos que passaram pelos cenários de aceite da etapa.

## 16. Direção visual e verificação da versão 9

### Atlas, costa, biomas e clima

- **Atlas continental:** a referência regional com estradas e relevo informa a hierarquia de leitura. Use grandes massas reconhecíveis, ilhas com contornos variados, mar aberto entre as costas e estradas sempre sobre a mesma terra.
- **CartaMundi:** representação 3D leve em escala cartográfica a partir das mesmas coordenadas do mundo. Fica fora da arena física. Moldura de metal fosco, traços de corrente, canais pontilhados, rótulos e marcas de domínio. O Studio abre enquadrado nela. No Play, selecionar uma ilha aproxima a região real.
- **Vista regional:** encostas facetadas com facetas suavizadas por paleta, faixa de areia ou rocha, arrebentação, trilhas, bosque, portos e construções de madeira. Vegetação e relevo usam cores naturais e telhados escuros. O recorte original tem Prado, Cedro, Brejo, Geada, Outono e Cinzas.
- **Oceano:** verde-petróleo em alto-mar, tons mais claros junto à costa, faixas de recife e rotas gráficas pontilhadas. A carta resume os caminhos. O servidor mantém separadas as listas terrestres e navais e verifica as travessias contra a costa.
- **Clima em jogo:** céu aberto no Prado, bruma costeira nos Cedros, névoa no Brejo, vento glacial na Geada, luz quente no Outono e nuvens de cinzas nas regiões vulcânicas. O servidor avança uma fase periódica e o cliente aplica atmosfera e cobertura de nuvens do bioma em foco. A carta usa iluminação clara e neblina baixa. Chuva, neve em partículas e efeitos no movimento são etapas futuras.
- **Escala técnica:** streaming desligado neste build de validação após falha de renderização da carta no cliente. Antes de ampliar a população, medir memória, custo de recepção e taxa de quadros. Prototipar streaming por setor com carta persistente e carregamento regional.

### HUD original

- **Topo:** brasão de losango, MARÉ ONI em serifada, nome da região e condição climática em fonte legível. Os botões Mapa-múndi e Focar região controlam a escala da câmera. Reservar espaço para a barra do Roblox.
- **Comando à esquerda:** alternância Tropas ou Navio de guerra, origem, destinos legais no contexto, ordem de movimento, embarque e desembarque. Lista com rolagem, seleção clara e aviso ambiental separado do aviso de ação. O painel pode recolher.
- **Minimapa:** costa e biomas com pontos de posse. O quadro indica a área da câmera e o mapa é navegável por clique ou toque. As cores seguem o time, e texto indica ocupação, disputa e território neutro.
- **Camada Domínio:** pressão visual moderada, cor translúcida e fronteira desenhada sobre o relevo. Pode ser escondida para avaliar o mapa sem a camada. No teste, um esquadrão desembarcado e presente sozinho consolida a ocupação em cerca de 12 segundos. Tropas em trânsito e embarcadas ficam fora da contagem. Presença dos dois lados pausa a captura. O estado de território aparece também no HUD.
- **Referência de mecânica:** no vídeo enviado, `referencias-mare-oni/originais/videoplayback.mp4`, os trechos por volta de 4:10 e 20:00 mostram áreas de influência coloridas que permitem ler a expansão sem acompanhar cada unidade. Em MARÉ ONI a área é uma província com limite vinculado ao terreno. No zoom geral, a posse aparece por marcas. No zoom regional, a cor acompanha o polígono conquistado.
- **Referências de interface:** hierarquia de recursos, seleção contextual e mapa persistente inspirados no print de estratégia. O estilo usa papel quente, dourado fosco e petróleo. [UI e UX no Creator Hub](https://create.roblox.com/docs/production/game-design/ui-ux-design) · [Design adaptativo](https://create.roblox.com/docs/production/publishing/adaptive-design)

### HUD personalizada · Atlas v12

- **Assets:** painel, papel, moldura do minimapa, brasão e placa de botão foram gerados com FLUX 3 Image Klein, enviados ao Roblox e aplicados por `ImageLabel`/placas. O manifesto com os IDs está em [custom/asset-manifest.json](custom/asset-manifest.json).
- **Estrutura:** cabeçalho com domínio Oeste/Leste e Provisões; barra inferior macro com facção, jogador, tropas/capacidade, percentual de ataque, Provisões, recrutamento, ataque e relógio; feed de eventos à esquerda; minimapa com moldura, legenda, capitais (◆), portos (○) e alertas de disputa (!). O painel lateral antigo fica oculto.
- **Pings:** o minimapa marca capitais e portos, exibe disputa por província e dispara um pulso colorido quando a posse muda. O atlas tem 20 ilhas de tamanhos e distâncias alternados, 76 províncias e 21 travessias navais.
- **Responsivo:** desktop em 1744×753; no compacto a barra macro reduz de escala, o feed é ocultado e o minimapa dá lugar à carta principal para não cobrir a área de comando.
- **Verificação:** a barra macro enviou um ataque de 63 tropas, o combate foi resolvido e a província ficou com 23 defensores; o Recrutar adicionou 25 tropas e descontou 40 Provisões. Console sem erro novo da HUD.
- **Pendente:** alvos de toque do modo compacto ficam abaixo de 44 px em alguns botões; a carta principal ainda depende da renderização do Studio para validar o enquadramento em telefone.

### HUD macro e combate v1

- **Barra inferior:** facção, jogador, tropas/capacidade, percentual de ataque, Provisões, recrutamento, ataque e relógio/meta de controle.
- **Feed:** as notícias de ataque, captura e recrutamento aparecem empilhadas à esquerda.
- **Servidor:** cada província tem dono, guarnição, terreno e renda. O jogador recebe tropas e Provisões com o tempo, recruta por 40 Provisões e ataca províncias vizinhas por terra ou mar.
- **Combate:** a fração escolhida das tropas viaja, enfrenta a guarnição com bônus de capital/porto e, se vencer, captura a província com os sobreviventes. A derrota reduz a guarnição e devolve o exército à origem.
- **Partida:** 40 minutos, meta de 79% de controle ponderado e placar Oeste/Leste.
- **Verificação:** o botão Atacar enviou 63 tropas, o combate foi resolvido e a província ficou com 23 defensores; o Recrutar adicionou 25 tropas e descontou 40 Provisões. A HUD não apresentou erro novo.
- **Pendente:** múltiplos exércitos/fila de ataques, alianças, construções/loja, cinco facções completas, 50 clientes reais e alvos de toque maiores no compacto.

### Checklist desta revisão

- [x] Validar 20 ilhas macro, 21 rotas navais em água aberta e 56 ligações terrestres.
- [x] Conferir a carta-múndi visível no Studio e no cliente, incluindo HUD, controles e minimapa.
- [x] Conferir aproximação de uma região, costa e camada pintada no relevo.
- [x] Testar marcha direta bloqueada entre ilhas, embarque, viagem, desembarque e conquista com marcador no mapa.
- [x] Aplicar os cinco assets gerados e conferir o layout compacto sem corte no iPhone 17 Pro.
- [x] Testar ataque pela barra inferior, combate, captura e recrutamento no teste solo.
- [ ] Validar a disputa com dois clientes e testar paleta e tamanho de controles em telefone.
- [ ] Otimizar replicação e renderização antes dos testes para 10, 28 e 50 jogadores.
- [ ] Ligar fronteiras conquistadas a bloqueio naval, suprimento, produção e disputa de pontuação.
