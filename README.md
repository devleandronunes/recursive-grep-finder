# rgf — Recursive Grep Finder

[![License: MIT](https://img.shields.io/badge/License-MIT-yellow.svg)](LICENSE)
![Shell](https://img.shields.io/badge/shell-bash-121011?logo=gnu-bash&logoColor=white)
![Platform](https://img.shields.io/badge/platform-Linux-informational)

Busca interativa no terminal, no estilo do **Agent Ransack**: encontra **texto dentro dos arquivos** (via [ripgrep](https://github.com/BurntSushi/ripgrep)) ou **nomes de arquivos e pastas** (via [fd](https://github.com/sharkdp/fd)), com preview de código e filtros black/white list. Interface interativa com [fzf](https://github.com/junegunn/fzf).

O nome vem das três ferramentas que ele une: **R**ipgrep, fd e **F**zf.

---

## Recursos

- Dois modos de busca: **conteúdo** (ripgrep) e **nome** de arquivo/pasta (fd), alternáveis na hora.
- Preview ao vivo com a linha do resultado destacada.
- Case ajustável: smart / sensitive / insensitive.
- **Blacklist** e **whitelist** por arquivo de config (`~/.config/rgf/`), ligáveis por atalho.
- Filtros digitados direto na busca: `+glob` inclui, `-glob` exclui (empilháveis).
- Filtro cruzado: filtre por nome e busque conteúdo — ou o inverso — com ` // `.
- Abre o resultado no editor do terminal (nano/vim) ou no **VS Code**, alternável por atalho.

---

## Requisitos

```bash
sudo apt install ripgrep fd-find fzf bat
```

Opcional: `code` (VS Code) para abrir resultados no editor gráfico.

---

## Instalação

```bash
git clone https://github.com/devleandronunes/recursive-grep-finder.git
cd recursive-grep-finder
bash install.sh
source ~/.bashrc
```

O `install.sh` copia os scripts para `~/.local/bin/`, cria os arquivos de config de exemplo em `~/.config/rgf/` (sem sobrescrever os seus) e garante `~/.local/bin` no `PATH`.

Para remover: `bash uninstall.sh` (mantém suas listas em `~/.config/rgf/`).

---

## Uso

Dentro de qualquer pasta:

```bash
rgf              # abre a busca interativa
rgf "async"      # abre já buscando "async"
```

O prompt mostra o estado atual:

```
[CONT|SMART|B] term >
   │     │    │   └── editor: term (nano/vim) / code (VS Code)
   │     │    └────── listas ativas: B=blacklist  W=whitelist
   │     └─────────── case: SMART / SENS / INSENS
   └───────────────── escopo: CONT (conteúdo) / NAME (nome)
```

### Atalhos

| Tecla | Ação |
|---|---|
| `Ctrl-T` | Alterna escopo: conteúdo ↔ nome |
| `Ctrl-S` | Cicla case: smart → sensitive → insensitive |
| `Ctrl-B` | Liga/desliga a blacklist |
| `Ctrl-O` | Liga/desliga a whitelist |
| `Ctrl-E` | Alterna editor: terminal ↔ VS Code |
| `Enter` | Abre o resultado no editor selecionado |
| `Esc` | Sai |

### Sintaxe da busca

```
cnpj                     conteúdo contém "cnpj"
cnpj // Service          "cnpj" só em arquivos *Service*      (filtro cruzado)
Auth                     nome contém "Auth"                    (modo NAME, Ctrl-T)
Controller // cnpj       nome *Controller* que contém cnpj     (modo NAME)
cnpj -logs/ -*.sql       exclui globs na hora                  (blacklist ad-hoc)
cnpj +*.cs               inclui só nesses globs                (whitelist ad-hoc)
cnpj +*.cs -Test*        nos .cs, menos os de teste
```

Ao misturar `+` e `-`, a exclusão vence.

---

## Configuração

Dois arquivos em `~/.config/rgf/`, lidos a cada tecla (editar reflete na hora):

- **`ignore`** — blacklist (sintaxe gitignore). Pastas, nomes, extensões.
- **`only`** — whitelist. Se ativa (`Ctrl-O`), busca só nestes globs.

As exclusões básicas (`.git`, `node_modules`, `bin`, `obj`) são sempre aplicadas, independente do `Ctrl-B`.

### Variáveis de ambiente (opcionais)

```bash
export RGF_TERM_EDITOR=vim   # editor de terminal (default: $EDITOR, senão nano)
export RGF_CODE_CMD=code     # comando do VS Code (default: code)
```

---

## Estrutura

```
recursive-grep-finder/
├── bin/                 scripts (vão para ~/.local/bin)
│   ├── rgf              executável principal
│   ├── rgf_search.sh    motor de busca (rg/fd, filtros, listas)
│   ├── rgf_preview.sh   painel de preview
│   ├── rgf_prompt.sh    indicador de estado
│   └── rgf_open.sh      abre o resultado no editor
├── config/              exemplos de ignore/only
├── docs/rgf.md          documentação detalhada com exemplos
├── install.sh
├── uninstall.sh
└── LICENSE
```

Documentação completa com mais exemplos: [`docs/rgf.md`](docs/rgf.md).

---

## Licença

MIT — veja [LICENSE](LICENSE).
