# Changelog

Todas as mudanças notáveis deste projeto são documentadas aqui.

O formato segue [Keep a Changelog](https://keepachangelog.com/pt-BR/1.0.0/),
e o projeto adota [Versionamento Semântico](https://semver.org/lang/pt-BR/).

## [1.1.0] - 2026-07-08

### Adicionado
- Ajuda embutida via `rgf --help` (e `rgf -h`).
- Badges no README (licença MIT, shell, plataforma).
- Este arquivo de CHANGELOG.

## [1.0.0] - 2026-07-08

### Adicionado
- Busca interativa por **conteúdo** (ripgrep) e por **nome** de arquivo/pasta (fd), alternável com `Ctrl-T`.
- Preview ao vivo com a linha do resultado destacada (bat); listagem para diretórios.
- Case ajustável com `Ctrl-S`: smart / sensitive / insensitive.
- **Blacklist** (`~/.config/rgf/ignore`) e **whitelist** (`~/.config/rgf/only`), ligáveis com `Ctrl-B` e `Ctrl-O`.
- Filtros digitados na busca: `+glob` (inclui) e `-glob` (exclui), empilháveis; ao misturar, a exclusão vence.
- Filtro cruzado com ` // ` (filtrar por nome e buscar conteúdo, ou o inverso).
- Alternância de editor com `Ctrl-E`: terminal (nano/vim, com `+linha`) ou VS Code (`code -g arquivo:linha`).
- Variáveis `RGF_TERM_EDITOR` e `RGF_CODE_CMD` para customizar os editores.
- Instalador (`install.sh`) e desinstalador (`uninstall.sh`).
- Documentação detalhada em `docs/rgf.md`.

[1.1.0]: https://github.com/<seu-usuario>/recursive-grep-finder/releases/tag/v1.1.0
[1.0.0]: https://github.com/<seu-usuario>/recursive-grep-finder/releases/tag/v1.0.0
