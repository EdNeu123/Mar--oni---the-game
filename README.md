# MARÉ ONI — Guerras da Maré

Comece por [MARE-ONI-BASE.md](MARE-ONI-BASE.md) — jogo base vigente para 20/50 jogadores. [Checklist](CHECKLIST-MARE-ONI.md) · [Referências](REFERENCIAS-BASE.md) · [Pipeline visual obrigatório](PIPELINE-VISUAL.md) · [Pesquisa](PESQUISA-GAMEPLAY.md). [MARE-ONI.md](MARE-ONI.md) é UPGRADE; [Backlog](BACKLOG-UPGRADES.md) preserva ideias.

[Cânone visual dos seis](PERSONAGENS-CANONE.md) · [Plano de loja, skins e DLCs](LOJA-SKINS-DLC.md) · [Sistema de resgate (Redeem)](SISTEMA-REDEEM.md).

## Ambiente local

- `src/server`, `src/shared`, `src/client` e `src/ui` são os pontos de entrada do projeto Rojo. São diretórios de arranque para o protótipo.
- `referencias-mare-oni` guarda a direção visual. `midia` guarda a abertura, previews e materiais de produção. A música da abertura é referência de edição local. Qualquer uso dentro do jogo depende de autorização.
- `.tools` contém Rojo, StyLua, Selene e Lune portáteis para Windows. Execute `./verificar.ps1` na raiz para conferir as versões, a estrutura e o build.
- `repositorios` recebe código de ferramentas externas. Ele fica fora do controle de versão do jogo. `build` guarda arquivos exportados localmente.

## Imagens conceituais com NVIDIA

As imagens geradas ficam em `custom/` (local: `D:\projetos roblox\Maré oni\custom`). Siga o [pipeline visual](PIPELINE-VISUAL.md) e valide importação/IDs e screenshots no Studio. O pipeline usa o modelo **FLUX 3 Image Klein** da NVIDIA e lê a credencial `NVIDIA_API_KEY` do ambiente do usuário; a chave não é gravada no repositório.

```powershell
# Listar os presets visuais do MARÉ ONI
python tools/nvidia_imagegen.py --list

# Gerar um retrato, uma região e o HUD
python tools/nvidia_imagegen.py --preset comandante-yasumasa,pantano-yasumasa,hud-estrategico

# Gerar todo o catálogo (consome cota e tempo)
python tools/nvidia_imagegen.py --preset all --continue-on-error

# Prompt avulso
python tools/nvidia_imagegen.py --prompt "descrição da imagem" --name minha-imagem
```

Cada imagem recebe um `.json` ao lado com prompt, modelo, dimensões, hash e ID da requisição. O catálogo editável fica em [tools/mare-oni-image-prompts.json](tools/mare-oni-image-prompts.json); o executor, em [tools/nvidia_imagegen.py](tools/nvidia_imagegen.py).

## HUD personalizada

Os assets do painel, papel, minimapa, brasão e botões foram gerados pela API, enviados ao Roblox e aplicados em [HudPolish.client.luau](src/client/HudPolish.client.luau). O manifesto com os IDs fica em [custom/asset-manifest.json](custom/asset-manifest.json).

O histórico do place v26 (não layout vigente) usa uma barra inferior com facção, jogador, tropas/capacidade, percentual de ataque, Provisões, recrutamento, ataque e relógio/meta de controle. O servidor mantém guarnições por província, renda, combate, captura e controle do mundo. O minimapa marca capitais, portos e disputas. O lugar foi salvo na versão 26.

## Roblox Studio e MCP

**Place ID:** 101277486657681. **Universe ID:** 10780792968. O lugar em nuvem está na versão 26 do Roblox, correspondente à revisão Atlas v12 + macro v1, com 20 ilhas, 76 províncias, tropas, Provisões, ataque, captura, HUD macro e pings no minimapa. O protótipo antigo está em `historico/arena-v7`. O novo projeto Rojo é um ponto de partida local. Faça um build de teste antes de conectar uma sincronização a um lugar aberto.

O MCP é servido pelo Roblox Studio. No Codex, verifique a conexão listando os lugares abertos e confirme o ID da experiência antes de editar. Em outro provedor, siga a configuração oficial do cliente, abra o projeto no Studio e habilite o servidor MCP pelo Studio. A integração depende da sessão e do cliente. [Guia oficial do MCP](https://create.roblox.com/docs/studio/mcp)

## Próxima tarefa

Validar o núcleo macro com dois clientes no place de teste, seguir o checklist base, corrigir ilha piloto e HUD com assets reais, depois modos 20/50. Doutrinas e construções extras após loop estável.
