> **Histórico da proposta de arena.** O projeto vigente está no [guia do jogo base](MARE-ONI-BASE.md). Esta proposta é upgrade separado.

# Os Seis da Maré

*Documento de design para Roblox. Versão 0.1. Os números são parâmetros iniciais de teste.*

## 1. Conceito

**Dominação 4v4 em terceira pessoa, com partidas de oito minutos.** Cada jogador controla um dos seis personagens do anime. A equipe marca pontos ao manter santuários sob seu controle. A ponte encurta o caminho, o farol dá visão e o bosque esconde a movimentação. No meio da partida, um boss pode abrir uma rota entre os dois lados da ilha.

A primeira arena é o **Estreito dos Sinos**. É onde Tomotsugu perdeu seu exército na enchente. O guardião abaixo da ponte ainda toca o sino como se esperasse o retorno dos soldados.

## 2. Uma partida

1. **Preparação.** Cada jogador escolhe um herói. Os seis estão disponíveis para os dois times. O jogo apresenta os três objetivos durante a contagem regressiva.
2. **Abertura.** Os times saem de fortes opostos e disputam três santuários inicialmente neutros. Dividir a equipe permite pressionar mais de um ponto.
3. **Meio da partida.** Aos 3:40, um aviso marca a cripta. Aos 4:00, a maré baixa e o Sino Afogado aparece. A equipe escolhe entre disputar o boss, preparar uma interceptação ou tomar território enquanto o adversário está na cripta.
4. **Final.** Vence quem tiver mais pontos aos 8:00. Se houver empate, começa uma prorrogação de até 60 segundos. Vence quem abrir vantagem de 10 pontos ou liderar ao fim da prorrogação. Se a igualdade persistir, a partida termina empatada.

### Captura, pontuação e retorno

- **Captura.** Seis segundos de presença aliada sem oposição, inclusive para tomar um ponto inimigo. Ter mais aliados no círculo ajuda a proteger a captura, que mantém a mesma duração.
- **Disputa.** Com os dois times no círculo, a barra pausa e o ponto deixa de pontuar. Se o círculo esvaziar durante uma tentativa, o progresso recua após dois segundos. A posse só muda quando a captura termina.
- **Placar.** Cada santuário controlado e livre de disputa vale **1 ponto por segundo**. Abates criam espaço para conquistar território. Pontos acumulados ficam no placar.
- **Renascimento.** Ponto de partida de oito segundos, com retorno ao forte de origem. Cada forte tem duas saídas para facilitar o reagrupamento.

## 3. Estreito dos Sinos

| Lugar | Vantagem | Como responder |
|---|---|---|
| **A · Farol da Costa** | Altura e visão do cais. O sino de vigia pode marcar brevemente quem cruza a área exposta. | A trilha atrás dos rochedos é mais longa e fica fora do alcance do sino. |
| **B · Ponte dos Sinos** | Travessia mais rápida e acesso conveniente aos outros santuários. | Duas rampas chegam de margens diferentes, permitindo dividir a entrada. |
| **C · Bosque dos Lírios** | Ruínas escondem a aproximação e dão acesso ao flanco externo. | Três entradas levam a um pátio aberto. Quem entra para capturar precisa se expor. |
| **Cripta e comporta** | A cripta tem duas entradas. A comporta abre um túnel entre cais e bosque. | Dá para contestar por outra entrada ou esperar na saída do túnel. |

**Metas do mapa cinza:** cerca de 12 segundos de cada forte até B e de 15 a 20 segundos entre A e C pela rota externa. B precisa ser atraente, e controlar A e C precisa ser uma estratégia viável.

## 4. Combate e personagens

Todos começam com ataque básico, esquiva e uma habilidade. A especial entra quando o kit básico estiver funcionando. Investidas, ondas e controles de área têm sinais visuais para o adversário reagir.

| Herói | Papel | Habilidade principal | Especial proposta |
|---|---|---|---|
| **Yasumasa** | Abre espaço | Investida anunciada que empurra adversários para fora da zona. Errar deixa o oni exposto. | Pisão que envia duas ondas curtas, com intervalo para esquiva. |
| **Hirotsune** | Controla corredores | Onda anunciada no chão que percorre uma passagem. | Duas ondas em sequência, com a segunda em ângulo diferente. |
| **Tomotsugu** | Defende o ponto | Estandarte destrutível que protege aliados próximos contra empurrões. | Círculo de lírios que protege brevemente aliados dentro dele. |
| **Kanetomo** | Atrasa reforços | Rajada de folhas que desacelera quem atravessa uma passagem. | Marca duas faixas de terreno e ativa uma tempestade de folhas após um aviso. |
| **Kiyochika** | Flanqueia | Viaja entre duas cortinas d’água em passagens marcadas. A saída dá sinal antes da chegada. | Deixa uma imagem na primeira cortina ao atravessar, para confundir quem acompanha a entrada. |
| **Kojiro** | Duela na borda | Guarda precisa que contra-ataca e troca de posição com quem acertou o golpe. | Postura breve que permite escolher a direção da troca ao acertar o contra-ataque. |

## 5. Boss e disputa pela relíquia

O **Sino Afogado** anuncia uma onda antes de varrer a cripta. Em outra ação, bate o sino no chão e fica vulnerável enquanto tenta soltá-lo. O padrão deve permitir que uma dupla faça o boss enquanto os outros dois defendem território.

Ao cair, o guardião solta o **Badalo**. Qualquer equipe pode pegá-lo. O portador aparece no mapa e derruba a relíquia se for abatido. Encaixar o Badalo na comporta abre, por **35 segundos**, um túnel entre cais e bosque que os dois times podem usar. A entrega dá à equipe a oportunidade de atravessar primeiro se tiver preparado a escolta. Os santuários seguem pontuando durante todo o evento.

## 6. Camada estratégica

- **Rituais opcionais.** Cada time escolhe um antes da partida e pode usá-lo uma vez, a partir do minuto três. A **Névoa de Kiyochika** cobre parte da rota externa por 12 segundos. Os **Estandartes de Tomotsugu** criam duas coberturas temporárias e destrutíveis em locais marcados. [Poderes divinos em Age of Mythology: Retold](https://www.ageofempires.com/news/age-of-mythology-retold-available-now/)
- **Estruturas por terreno.** Farol recebe sino de vigia, Ponte recebe barricada baixa em uma rampa e Bosque recebe passarela sobre o brejo. Teste as estruturas prontas primeiro. Construir e reparar são decisões para depois. Diferencie a passarela externa do túnel central aberto pelo boss. [Distritos e terreno em Civilization VI](https://store.steampowered.com/news/posts/?appids=289070&enddate=1466698473)
- **Campanha de clãs.** Em uma fase futura, cada região do mapa hexagonal representa uma arena. Clãs abrem frentes em territórios vizinhos conectados ao forte. Se o inimigo tomar o estreito que liga um porto ao forte, o clã mantém o porto, mas perde a opção de atacar por ele até restabelecer a rota. Dentro da arena, os atributos dos heróis seguem as mesmas regras para todos. [Territórios e fortificação em RISK: Global Domination](https://smgstudio.freshdesk.com/support/solutions/articles/11000121590-wiki-fortify)

As primeiras regiões candidatas à campanha são o **Pântano de Yasumasa**, com travessias que a maré cobre, e a **Fortaleza de Kanetomo**, com pátios em alturas diferentes. O Estreito ensina rotação. O Pântano testa o horário das travessias. A Fortaleza testa quem controla os acessos entre andares.

## 7. Direção de arte, HUD e som

- **Visual.** Anime sombrio em azul, pedra molhada, chuva e silhuetas fortes. Use símbolos, bandeiras e contornos para identificar times, inclusive quando ambos escolhem o mesmo herói.
- **HUD.** Mostre placar, relógio, ritmo de pontuação por time e ícones A/B/C com posse, disputa e progresso. Destaque o aviso do boss, o portador do Badalo e o tempo restante da passagem.
- **Celular.** Botões separados para ataque, esquiva e habilidade. Teste se os círculos e avisos continuam legíveis durante a luta. Inclua comandos rápidos para pedir defesa, sugerir ataque ou avisar que o boss vai abrir.
- **Apresentação.** Use a linguagem da abertura na seleção de herói, com closes azuis, nomes e caligrafia. Dê sons distintos à captura, ao aviso da cripta e à abertura da comporta.

## 8. Ordem de implementação no Studio

| Etapa | Entrega | Pergunta do teste |
|---|---|---|
| **1 · Dominação 3v3** | Mapa cinza, bases, captura, HUD, placar e renascimento. | Dá para ganhar com A e C mesmo enquanto o inimigo domina B? |
| **2 · Passagem** | Comporta aberta por cronômetro no minuto quatro. | Alguém muda de rota quando ela abre? A travessia tem resposta? |
| **3 · Três heróis** | Yasumasa, Tomotsugu e Kiyochika com uma habilidade cada. | Tirar alguém do círculo, segurá-lo e flanquear são jogadas diferentes que funcionam? |
| **4 · Boss e 4v4** | Sino Afogado, Badalo, escolta e teste com equipes completas. | A luta pela relíquia cria uma decisão ou esvazia o resto do mapa? |
| **5 · Elenco e variações** | Seis kits, arte final e testes separados de ritual e estruturas. | Cada personagem tem função clara e os extras criam novas rotas? |

Nos testes, anote **tempo até a primeira luta, capturas por santuário, travessias pela rota externa, uso do túnel e vantagem no placar quando o boss aparece**. No Studio, deixe o servidor calcular captura, pontuação, renascimento e entrega do Badalo. O HUD mostra esse estado para todos.

**A jogada que resume o jogo:** o adversário segura Farol e Ponte. Tomotsugu defende o Bosque, Yasumasa escolta o Badalo até a comporta e Kiyochika cruza o túnel em direção ao Farol. Se os defensores responderem pelo cais, a Ponte pode ficar vulnerável. O time recupera espaço ao escolher por onde lutar.
