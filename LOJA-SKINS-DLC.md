# MARÉ ONI — Skins, loja e DLCs
*Planejamento de monetização e conteúdo. Nomes, quantidades, preços e janelas de lançamento são propostas; nenhum produto já publicado.*
## 1. Princípios
Os seis heróis canônicos são gratuitos e acessíveis desde a primeira partida. Buff deriva de heroId, não skinId. Todos os mapas e regras de PvP 20/50 acessíveis sem pagamento. Cosméticos preservam legibilidade e identificação da facção; não alteram atributos, visibilidade, alcance, tempos, renda, tropas, capacidade, doutrinas, matchmaking ou acesso ao tutorial. DLCs oferecem campanhas opcionais PvE/coop, desafios e história, não vantagem nas filas comuns. Planejar agora, lançar conteúdo pago só após loja, persistência e core validados. Sem loot boxes pagas, apostas ou falsa escassez.
## 2. Skins — catálogo proposto
O padrão visual gratuito é a [arte canônica](PERSONAGENS-CANONE.md). Cada skin é derivação do MESMO herói, nunca substituição do rosto/personagem. Nomes são sugestões criativas.
| Herói | Skin 1 (variante temática) | Skin 2 (premium futura) |
|---|---|---|
| Yasumasa | Guardião de Basalto — placas negras e bronze | Colosso do Pântano — bronze oxidado, musgo e cordas |
| Hirotsune | Vigia da Maré de Jade — lamelar verde-mar | Espectro da Tempestade — prata e azul glacial |
| Tomotsugu | General dos Lírios de Porcelana — branco frio e bordô | Estandarte Abissal — negro azulado e carmim |
| Kanetomo | Corte do Outono — ouro envelhecido e folhas cobre | Asura do Sol Poente — laca rubra e ouro |
| Kiyochika | Véu da Lua — prata e violeta | Rakshasa da Cascata — porcelana, jade pálido e água |
| Kojiro | Soberano da Lua Carmesim — laca negra e vermelho | Lâmina do Santuário — carmim, marfim e ouro fosco |
Escopo do primeiro catálogo: 6 padrões gratuitos, 2 skins opcionais de teste (Tomotsugu e Yasumasa, propostas), 1 bandeira, 1 moldura e 1 recompensa cosmética gratuita; demais skins somente após aprovação visual. Cada skin pode ter retrato, banner, ícone, variante de traje/armadura caso haja modelo, pose e efeito decorativo. Não vender modelo 3D prometido se jogo só usa retrato.
### Categorias adicionais
Aparências de tropas, velas, bandeiras, brasões, molduras da HUD/retrato, efeitos de captura, vinheta de vitória e emotes no lobby. Efeitos não podem encobrir rota, alvo ou aviso nem substituir sinal funcional. Equipamento por slot, preview em escala real, possibilidade de voltar ao padrão gratuito.
## 3. DLCs — Crônicas dos Seis
Cada capítulo oferece um recorte próprio do atlas, narrativa curta, objetivos territoriais, variantes de terreno e recompensa cosmética vinculada. Reusar motor macro, bots, UI e assets; não construir um segundo jogo. Solo ou coop com amigos em sessão separada; tamanho de grupo e duração definidos em playtest. Recompensas não alteram PvP. Mapas competitivos que reutilizem biomas desses capítulos continuam gratuitos.
| DLC candidata | Conteúdo | Recompensa visual sugerida |
|---|---|---|
| 01 · Crônicas de Yasumasa: Pântano Afogado | capturar passarelas e portos, defender rotas e enfrentar maré | Guardião de Basalto, brasão do pântano |
| 02 · Tomotsugu: O Sino Afogado | reconquistar Estreito dos Sinos, proteger santuários, recuperar Badalo; boss apenas se validado | retrato dos Lírios, estandarte |
| 03 · Hirotsune: A Tempestade das Marés | expedição naval, portos, tempestades e resgate de rota | vela de jade, moldura marítima |
| 04 · Kanetomo: Corte do Outono | campanha de fortalezas, cercos e rotas alternativas | Corte do Outono, bandeira dourada |
| 05 · Kiyochika: Véu das Cascatas | reconhecimento, névoa e caminhos ocultos | Véu da Lua, brasão violeta |
| 06 · Kojiro: Luz Sagrada Carmesim | defesa de santuário e reconquista de províncias | Soberano da Lua Carmesim, pose de vitória |
Cada DLC: página com resumo, arte, capítulos, duração estimada só após teste, modo e número de amigos, conteúdo incluído, requisitos de acesso, recompensa exata e preço real. Prévia/primeira missão gratuita candidata. Se grupo contém membro sem acesso, explicar e oferecer fila gratuita; não cobrar automaticamente nem dividir grupo silenciosamente. Reentrada e progresso persistente, dificuldade comum a todos e retomada por capítulo. Acesso pago permanente via passe da experiência, verificação de posse no servidor antes de entrar/teleportar; não abrir DLC apenas por flag do cliente. Sem prometer DLC inédita como se já existisse.
## 4. Loja, inventário e fluxo
Menu principal → Loja → Skins / Coleções / Tropas e bandeiras / DLCs → selecionar → preview → preço e conteúdo oficial → confirmação Roblox → verificação servidor → posse durável → equipar no inventário. Filtros por herói, categoria, obtido/novo; catálogo de disponíveis separado do roadmap. Inventário: equipado, padrão, possuído, indisponível; trocar antes da partida. DLC: adquirido, não adquirido, em desenvolvimento (sem venda), disponível, concluído. Não exibir produto fictício comprável.
Catálogo estável: itemId, heroId opcional, skinId, slot, title, description, rarity (visual apenas), assetRefs, entitlementType, entitlementId, bundleContents, releaseState, version. Perfil: ownedItems, equippedBySlot, chapterProgress, fragments, processedReceipts, version. Separar dados da rodada dos dados permanentes. Fragmentos de Sino conquistados por jogo podem resgatar cosméticos fixos; nunca comprar força. 
### Resgate de códigos
Adicionar botão Resgatar código no lobby e Loja/Inventário, com campanhas gratuitas e GrantService compartilhado. [SISTEMA-REDEEM.md](SISTEMA-REDEEM.md) define recompensas, administração e proteção de concorrência. DLC concedida por código é direito interno, não posse de passe; autorização aceita passe válido OU direito interno vigente. Bônus de conta/PvE não afetam PvP.
## 5. Monetização Roblox
Passes: acesso permanente a DLC ou coleção fixa; confirmar com UserOwnsGamePassAsync no servidor, inclusive reentrada/compra externa. Developer Products: somente quando repetição fizer sentido; ProcessReceipt valida jogador, productId e purchaseId, atualiza perfil de forma idempotente e durável antes de PurchaseGranted; falha retorna NotProcessedYet. Não conceder por PromptProductPurchaseFinished. Usar preço retornado pelo fluxo oficial e tratamento de indisponibilidade. Não inventar IDs, preços ou descontos; catálogo em configuração privada/servidor, IDs reais após criação autorizada. Documentação: [Passes](https://create.roblox.com/docs/production/monetization/passes), [Developer Products](https://create.roblox.com/docs/production/monetization/developer-products), [MarketplaceService](https://create.roblox.com/docs/reference/engine/classes/MarketplaceService).
## 6. Fases e aceite
Base: catálogo, preview, seis padrões, inventário, persistência, UI loja, resgate de códigos e DLCs planejadas, sem bloquear partidas por compras. Após estabilidade 20/50: primeira coleção de skins, compra/posse verificadas e testes. Depois: protótipo DLC Yasumasa, teste PvE/coop, liberar acesso apenas com conteúdo pronto. Demais capítulos conforme avaliação. Preços em Robux definidos pelo proprietário após teste; não fixar valores arbitrários. 
Aceite: verificar fidelidade dos seis e skins, diferenças apenas cosméticas, autorização de equipar, preço real, compra cancelada, recibo duplicado, falha DataStore, reentrada, dono de passe, acesso DLC, grupo misto, recompensas e rollback. Comparar resultados de partida com skin padrão versus paga; os atributos devem ser iguais. Registrar arquivos em custom/, IDs reais e capturas no Studio. Nenhum item pago ou DLC fica publicável sem aprovação e teste.
