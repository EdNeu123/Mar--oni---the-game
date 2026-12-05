# MARÉ ONI — Checklist de desenvolvimento
Vigente: [base](MARE-ONI-BASE.md), [pipeline visual](PIPELINE-VISUAL.md). Marcar só com evidência; esta revisão documental não executou testes.
## 0 · Fundação
- [ ] Backup/place de teste, Rojo build, MCP, auditoria de código/HUD concorrente; confirmar custom local e manifesto.
## 1 · Guerra jogável
- [ ] 2 clientes, clique/zoom, rotas terrestres/navais, fila, reserva, custo, combate, captura e recuo.
- [ ] 4 recursos, renda, cap, domínio e contribuição separados, vitória/empate, fim/reinício.
- [ ] Validar remotes, ordens inválidas, spam, duplicação e desconexão.
## 2 · Experiência base
- [ ] Uma ilha piloto com contorno orgânico/relevo/porto, comparação de screenshots mundial/regional, depois replicar biomas e validar grafo.
- [ ] HUD final, retrato travado, recursos reais, mapa dominante, safe area/toque, assets em custom com IDs reais; sem botões removidos.
- [ ] Lobby, seleção dos seis e buffs, gestão T1/T2, treino com bot, tutorial e ajustes.
## 3 · Rápida 20
- [ ] Atlas menor, 20 inícios, party/invite/fila e teste publicado de teleporte/reconexão.
- [ ] Loja/inventário cosmético, catálogo de seis padrões canônicos, preview, persistência/recibo/falhas; seguir LOJA-SKINS-DLC.md.
- [ ] Redeem: modal, campanhas públicas editáveis sem deploy, administração autorizada, concessão idempotente no perfil, expiração, duplicação concorrente, falha/retry, propagação entre servidores e DLC interno; seguir SISTEMA-REDEEM.md.
- [ ] Conferir seis retratos com PERSONAGENS-CANONE.md; nenhuma troca de identidade ou buff por skin.
- [ ] Teste com 20, registrar humanos/bots, FPS, memória, rede, tempo de servidor e erros.
## 4 · Mundial 50
- [ ] Atlas maior, 50 inícios, equilíbrio, carga, partida completa e testes fechados.
- [ ] Testar desktop/mobile, rollback e ausência de regressões; publicação só autorizada.
## 5 · Incrementos
- [ ] Doutrinas 3×2, construções, pings/apoio, T3/T4 e polish; após core.
## 6 · Conteúdo comercial após core
- [ ] Primeira coleção de skins, verificar fidelidade e igualdade de atributos.
- [ ] DLC piloto Crônicas de Yasumasa, teste solo/coop, posse e grupo misto; demais capítulos só após aprovação. Nenhuma venda de conteúdo indisponível.
- [ ] Incrementos Redeem: bônus e features suportados, códigos individuais/direcionados, estoque global com reconciliação, painel admin e compensação automática opcional.
## Registro
04/12/2026: reescopo documental; próxima ação marco 0/1. Backup anterior preservado. 

## Tela inicial cinematográfica
- [x] Versão 37 no Studio. Atlas ilustrado, seis cenas novas a partir da arte canônica, poeira e molduras geradas.
- [x] Play no desktop confirmou atlas, os seis retratos e placa carregados, música de 15 s tocando e passagem pelos seis personagens. Trocas a cada 2,5 s pelo relógio do áudio.
- [ ] Ligar Jogar à seleção de modos e verificar toque/dispositivos móveis.
### Palco 3D do menu
- [x] Versão 39 salva no Studio. Seis modelos em ViewportFrame, efeitos distintos, ficha com lore e passivas planejadas, e vitrine de skins e DLCs.
- [x] Ciclo dos seis confirmado em Play. Layout verificado em tamanhos simulados de 390×844, 780×390 e 1366×768, com botões alinhados de 48 px de altura.
- [ ] Revisar fidelidade dos modelos ao cânone e produzir rigs articulados para ações de arma ou gestos de conjuração.
- [ ] Validar em telefone real. Seleção de modos, checkout e catálogo de produtos ainda pendentes.

### Retomada após a revisão da abertura v39 · 04/12/2026

O proprietário rejeitou a fidelidade dos capitães 3D, o enquadramento, os botões comprimidos, a ficha preta deslocada e a vitrine estática. As verificações anteriores documentam funcionamento e tamanhos simulados. O aceite visual da abertura está pendente.

- [ ] Comparar o piloto 2D de Tomotsugu com o original, com nome oculto, em desktop e telefone.
- [ ] Demonstrar olhos, tranças, sombras e transição musical em movimento. Conferir leitura da ficha no ritmo do jogador.
- [ ] Demonstrar hierarquia dos botões e uma transição comercial entre prévia de skin e capítulo DLC.
- [ ] Registrar capturas, interações no Device Emulator e retorno do proprietário sobre o piloto antes da produção em lote.

### Vitrine da abertura · v42
- Alternância entre Lírios de Porcelana e Pântano Afogado a cada 9 s, com controles de pausa e troca manual. Prévia de DLC reutiliza o estudo de cenário do projeto.
- Em Play, confirmei a troca automática e o carregamento da arte da DLC. Interação em telefone permanece pendente.

### Rejeição da rotação de capitães e da Loja · 04/12/2026

- [ ] Refazer os capitães com arte própria por pose e integração ao cenário, conforme a seção 8 do pipeline visual.
- [ ] Recriar a Loja com direção de arte, ofertas, comparação e navegação visualmente distintas. Revisar Configurações pelo mesmo padrão.
- [ ] Registrar evidências de composição, movimento e interação em desktop e telefone antes do aceite. Os testes funcionais do protótipo da Loja e de Configurações não aprovam a apresentação.


### Padrão obrigatório desde a primeira prévia · 04/12/2026

- [ ] Gerar as imagens das peças visuais necessárias, editar e integrar ao conjunto dentro do padrão estético aprovado.
- [ ] Revisar a composição no jogo. Conferir ilhas e mapas nas escalas jogáveis e, conforme o escopo, poses, botões, textos, loja, efeitos e transições.
- [ ] Testar as interações e o movimento no Studio. Validar a interface no desktop e no Device Emulator, quando aplicável, e registrar evidências.
- [ ] Apresentar a etapa como entrega somente após passar pelas verificações anteriores. A regra vale também para pilotos, protótipos e prévias.

### Menu revisado · v44 · 04/12/2026

- Loja com arte própria, comparação lado a lado da skin e prévia da DLC. Configurações com volume, mudo e movimento reduzido durante a sessão.
- Seis capitães em 2D. Cinco poses transparentes novas e Tomotsugu aprovado. Em Play, os seis assets carregaram no ciclo e o lobby ficou sem avatar físico.
- Conferidos cliques no desktop e dimensões de 390×844, 780×390 e 1366×768 por simulação de layout. Teste de toque no Device Emulator e transações reais ainda pendentes.

### Loja e Configurações em tela inteira · v46
- Substituídas as faixas esticadas por cenários gerados em 1920 × 1080. Loja com destaque à direita e navegação e oferta à esquerda. Moldura gerada aplicada ao menu e às telas internas.
- Testados em Play a comparação de skin, a aba de campanha, volume e movimento reduzido. Conferidos limites de layout em três tamanhos simulados. Teste de toque em aparelho continua pendente.
