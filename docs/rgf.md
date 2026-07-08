# rgf — RipGrep + Fd + Fzf

> Nome do projeto: **rgf**, das três ferramentas que ele une — **r**ipgrep, fd e **f**zf.

Ferramenta de terminal estilo Agent Ransack: busca **texto dentro dos arquivos** (ripgrep) ou **nomes de arquivos e pastas** (fd), com preview e filtros. Interface interativa via fzf.

---

## Instalação

```bash
cp .bashrc ~/.bashrc      # backup antes: cp ~/.bashrc ~/.bashrc.bak
bash install-rgf.sh       # copia scripts p/ ~/.local/bin e cria ~/.config/rgf
source ~/.bashrc
```

Requer: `sudo apt install ripgrep fd-find fzf bat`

---

## Uso básico

Dentro de qualquer pasta:

```bash
rgf              # abre a janela
rgf "async"      # abre já buscando "async"
```

Digite e os resultados atualizam em tempo real. **Enter** abre o resultado no editor; **Esc** sai.

---

## O prompt

O prompt mostra o estado atual entre colchetes:

```
[CONT|SMART|B] term >
   │     │    │   └── editor: term (nano/vim) / code (VS Code)
   │     │    └────── listas ativas: B=blacklist  W=whitelist
   │     └─────────── case: SMART / SENS / INSENS
   └───────────────── escopo: CONT (conteúdo) / NAME (nome)
```

---

## Atalhos (dentro da janela)

| Tecla | Ação |
|---|---|
| `Ctrl-T` | Alterna escopo: conteúdo ↔ nome |
| `Ctrl-S` | Cicla case: smart → sensitive → insensitive |
| `Ctrl-B` | Liga/desliga a blacklist |
| `Ctrl-O` | Liga/desliga a whitelist |
| `Ctrl-E` | Alterna editor: terminal ↔ VS Code |
| `Enter` | Abre o resultado no editor selecionado |
| `↑ ↓` | Navega |
| `Esc` | Sai |

---

## Exemplos de digitação e resultado

Considere esta árvore:

```
src/Services/AuthService.cs        → public class AuthService { string cnpj; }
src/Controllers/UserController.cs  → public class UserController { var cnpj; }
tests/AuthTests.cs
README.md                          → Projeto usa cnpj...
logs/app.log
```

### 1. Buscar conteúdo (modo CONT, padrão)

**Digita:** `cnpj`

**Resultado:** toda linha que contém `cnpj`, com arquivo e número da linha:

```
src/Services/AuthService.cs:1:38:public class AuthService { string cnpj; }
src/Controllers/UserController.cs:1:44:public class UserController { var cnpj; }
README.md:1:13:Projeto usa cnpj...
```

### 2. Buscar por nome (aperta `Ctrl-T` → modo NAME)

**Digita:** `Auth`

**Resultado:** arquivos e pastas cujo **nome** contém `Auth`:

```
src/Services/AuthService.cs
tests/AuthTests.cs
```

### 3. Buscar por nome de pasta (modo NAME)

**Digita:** `Controllers`

**Resultado:** encontra até o diretório:

```
src/Controllers/
```

### 4. Filtro cruzado — conteúdo dentro de um tipo de arquivo (modo CONT)

Sintaxe: `alvo // filtro`, com espaços em volta do `//`.

**Digita:** `cnpj // Service`

**Resultado:** `cnpj` apenas em arquivos cujo nome contém `Service`:

```
src/Services/AuthService.cs:1:38:public class AuthService { string cnpj; }
```

### 5. Filtro cruzado — arquivos por nome que contêm um texto (modo NAME)

**Digita:** `Controller // cnpj`

**Resultado:** arquivos com `Controller` no nome **e** que contêm `cnpj`:

```
src/Controllers/UserController.cs
```

### 6. Case sensível (aperta `Ctrl-S` até aparecer `SENS`)

**Digita:** `Cnpj`

**Resultado:** só casa com `Cnpj` exato (maiúsculas importam). Se nada tiver `Cnpj` assim, a lista fica vazia. Com `SMART` ou `INSENS`, acharia `cnpj`, `CNPJ`, etc.

---

## Filtrar digitando na busca (`+` e `-`)

Além dos arquivos de config, dá para incluir/excluir globs **na própria query**, valendo só naquela busca (soma ao que está no arquivo, e vale mesmo com `Ctrl-B`/`Ctrl-O` desligados):

- `-glob` → **exclui** (blacklist na hora)
- `+glob` → **inclui só** (whitelist na hora)

### 7. Excluir na hora

**Digita:** `cnpj -logs/ -*.sql -package-lock.json`

**Resultado:** busca `cnpj`, mas sem os logs, sem `.sql` e sem o lockfile:

```
README.md:1:13:Projeto usa cnpj...
src/Services/AuthService.cs:1:38:...
src/Controllers/UserController.cs:1:44:...
```

### 8. Restringir na hora

**Digita:** `cnpj +*.cs`

**Resultado:** `cnpj` só em arquivos `.cs`:

```
src/Services/AuthService.cs:1:38:...
src/Controllers/UserController.cs:1:44:...
```

### 9. Tudo junto

**Digita:** `cnpj // Controller -*.md`

**Resultado:** `cnpj` em arquivos com `Controller` no nome, excluindo `.md`:

```
src/Controllers/UserController.cs:1:44:...
```

---

## Filtros: blacklist e whitelist

Dois arquivos em `~/.config/rgf/`, lidos a cada tecla (editar reflete na hora).

### Blacklist — `~/.config/rgf/ignore`

O que **excluir**. Sintaxe gitignore (pastas, nomes, extensões), uma por linha. Ligada com `Ctrl-B`.

```
logs/
*.log
*.sql
package-lock.json
dist/
```

**Efeito** — buscando `cnpj` com a blacklist acima:

| Sem blacklist (`Ctrl-B` off) | Com blacklist (`Ctrl-B` on) |
|---|---|
| `README.md` | `README.md` |
| `src/.../AuthService.cs` | `src/.../AuthService.cs` |
| `src/.../UserController.cs` | `src/.../UserController.cs` |
| `logs/app.log` | ~~removido~~ |
| `migrations/001.sql` | ~~removido~~ |
| `package-lock.json` | ~~removido~~ |

> `.git`, `node_modules`, `bin` e `obj` já são ignorados **sempre**, mesmo com `Ctrl-B` desligado.

### Whitelist — `~/.config/rgf/only`

Se ativa (`Ctrl-O`), busca **somente** nestes globs. Vazia = sem restrição.

```
*.cs
*.ts
```

**Efeito** — com a whitelist acima ativa, uma busca só retorna resultados em arquivos `.cs` e `.ts`, ignorando `.md`, `.json`, `.log`, etc.

---

## Editor (Ctrl-E)

`Ctrl-E` alterna onde o `Enter` abre o resultado: **terminal** (nano/vim, com `+linha`) ou **VS Code** (`code -g arquivo:linha`). O editor atual aparece no prompt.

Variáveis opcionais no `~/.bashrc`:

```bash
export RGF_TERM_EDITOR=vim      # editor de terminal (default: $EDITOR, senão nano)
export RGF_CODE_CMD=code        # comando do VS Code (default: code)
```

---

## Referência rápida

```
rgf                       abre a busca
cnpj                      conteúdo contém "cnpj"          (CONT)
cnpj // Service           "cnpj" só em arquivos *Service* (CONT + filtro)
Auth                      nome contém "Auth"              (NAME, via Ctrl-T)
Controller // cnpj        nome *Controller* que tem cnpj  (NAME + filtro)
cnpj -logs/ -*.sql        exclui globs na hora            (blacklist ad-hoc)
cnpj +*.cs                inclui só nesses globs          (whitelist ad-hoc)

Ctrl-T  conteúdo/nome     Ctrl-S  case      Enter  abrir
Ctrl-B  blacklist         Ctrl-O  whitelist Esc    sair
Ctrl-E  editor term/code
```
