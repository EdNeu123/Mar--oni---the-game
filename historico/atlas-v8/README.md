# MARÉ ONI — Guerras da Maré

Abra [MARE-ONI.md](MARE-ONI.md) para conhecer o jogo, o checklist, os sistemas de loja, códigos, expansões, os bots e o registro de retomada.

## Ambiente local

- `src/server`, `src/shared`, `src/client` e `src/ui` são os pontos de entrada do projeto Rojo. São diretórios de arranque para o protótipo.
- `referencias-mare-oni` guarda a direção visual. `midia` guarda a abertura, previews e materiais de produção. A música da abertura é referência de edição local. Qualquer uso dentro do jogo depende de autorização.
- `.tools` contém Rojo, StyLua, Selene e Lune portáteis para Windows. Execute `./verificar.ps1` na raiz para conferir as versões, a estrutura e o build.
- `repositorios` recebe código de ferramentas externas. Ele fica fora do controle de versão do jogo. `build` guarda arquivos exportados localmente.

## Roblox Studio e MCP

**Place ID:** 101277486657681. **Universe ID:** 10780792968. O lugar em nuvem está na versão 8 com o atlas marítimo. O protótipo antigo está em `historico/arena-v7`. O novo projeto Rojo é um ponto de partida local. Faça um build de teste antes de conectar uma sincronização a um lugar aberto.

O MCP é servido pelo Roblox Studio. No Codex, verifique a conexão listando os lugares abertos e confirme o ID da experiência antes de editar. Em outro provedor, siga a configuração oficial do cliente, abra o projeto no Studio e habilite o servidor MCP pelo Studio. A integração depende da sessão e do cliente. [Guia oficial do MCP](https://create.roblox.com/docs/studio/mcp)

## Próxima tarefa

Abrir `build/MareOni-Atlas-v8.rbxlx` no Studio e usar Play para gerar o atlas local e testar circulação. A versão em nuvem já tem o mapa no Workspace. Depois testar duas facções ocupando fronteiras terrestres e disputando portos. Captura, combate naval e suprimento integrado são as próximas entregas.
