> **Referência histórica de mecânica.** O layout vigente, modos e economia estão em [MARE-ONI-BASE.md](MARE-ONI-BASE.md); propostas antigas de barra inferior/10–28 ou 5 facções não prevalecem.

# Roworld → MARÉ ONI

Referência analisada: [Screen Video (1).mp4](<C:/Users/duduz/Downloads/Screen Video (1).mp4>), 7:03, 1920×1080.

## O que o vídeo mostra

- Partida mundial de **50 jogadores**, com relógio de **40:00** e meta de **79% de controle do mundo**.
- Cada território tem nome, nação, tropas e uma leitura visual de fronteira; o mapa é a interface principal.
- O rodapé concentra o jogador: nação, % de terra, tropas atuais/capacidade, **percentual de ataque** (10/25/35/50/75), ouro, construção, unidades e loja.
- O topo central mostra **World Control**, posição no ranking e tempo restante; o canto superior direito mostra a posição global.
- O canto esquerdo é um **feed de eventos** ("tropas desembarcaram", alianças, ataques).
- O canto direito é uma **fila de ataques** em andamento.
- Clicar em um território abre um **popup contextual** com dono, tropas, terreno, ouro e ações.
- O loop é macro: escolher alvo, enviar uma fração das tropas, esperar o deslocamento, resolver a batalha, capturar e expandir o controle.

## O que adaptar para MARÉ ONI

1. **Mapa como tela principal.** Reduzir o painel fixo e levar recursos/comando para uma barra inferior.
2. **Tropas e ouro/provisões** como recursos persistentes da partida, com capacidade e renda.
3. **Percentual de ataque** antes de enviar uma força; o jogador escolhe quanto deixar na defesa.
4. **Controle do mundo** por províncias ponderadas, com meta e relógio de partida.
5. **Feed de eventos e fila de ataques** para o jogador entender o que aconteceu sem abrir menus.
6. **Popup de província** ancorado ao alvo, em vez de um cartão fixo distante.
7. **Pings de leitura** no mapa: capital, porto, disputa e captura recente.

## O que manter do MARÉ ONI

- Ilhas, travessias navais e portos.
- Comandantes, auras e poderes táticos.
- Suprimento, cerco e domínio territorial.
- Direção de arte de anime medieval marítima, papel quente, dourado fosco e petróleo.
- Vinte ilhas de tamanhos e distâncias alternados, com 76 províncias e 21 travessias.

## O que não copiar

- Mapa-múndi real.
- Estética pixelada e a quantidade de moedas/lojas do Roworld.
- Alianças e construções antes de o núcleo de ataque, captura e controle estar estável.
- Números fictícios de HUD sem sistemas reais por trás.

## Proposta de HUD v2

- **Barra inferior:** facção e jogador, % de domínio, tropas/capacidade, seletor de ataque, Provisões/Ouro, exército selecionado e ações.
- **Topo central:** relógio, meta de controle e três primeiras facções.
- **Esquerda:** feed curto de eventos.
- **Direita:** fila de ataques com origem, destino e ETA.
- **Mapa:** popup de província, pings e minimapa recolhível.
- **Comando:** o painel esquerdo atual vira um detalhe contextual, não a base da HUD.

## Proposta de mecânicas, em fases

1. **Dados de província:** tropas, dono, renda, terreno e ligações.
2. **Jogador:** tropas totais, capacidade, Provisões/Ouro, % de domínio e fila de exército.
3. **Ordem de ataque:** alvo, fração enviada, travessia terrestre/naval, tempo e custo.
4. **Resolução:** combate, captura, recuo e atualização de fronteiras.
5. **Partida:** 40 minutos, meta de controle, ranking e fim de rodada.
6. **Camada social:** pings de equipe, alianças e fila de ataques visível.
7. **Construção e loja:** somente depois do núcleo validado.

## Primeira implementação (place v26)

O modelo de esquadrão único foi substituído pelo primeiro núcleo macro:

- cada província tem dono, guarnição, terreno e renda;
- o jogador tem tropas/capacidade, Provisões, percentual de ataque e recrutamento;
- ataques terrestres e navais viajam, resolvem combate e capturam ou recuam;
- a HUD inferior concentra tropas, ataque, Provisões, recrutamento e controle;
- relógio de 40 minutos, meta de 79% e placar Oeste/Leste;
- pings de capital, porto, disputa e pulso de captura no minimapa.

Ainda não implementados: múltiplos exércitos/fila de ataques, alianças, construções/loja, cinco facções completas, 50 clientes reais e validação de toque no compacto.
