# pt_lean: como trabalhar aqui

**External contributors:** follow `.claude/processo.md`, part 1. If you use Claude Code, ignore the maintainers'
session team (`.claude/roles/`, `.claude/protocol.md`, part 2 of `.claude/processo.md`); `tools/FORMALIZING.md` and
`.claude/rules/` still apply.

Fork `dcosta500/pt_lean` de `luistodobom/pt_lean`: formalização em Lean 4 da legislação portuguesa consolidada (DRE).
Trabalha aqui uma equipa de sessões Claude: coordenador, engenheiro, QA e conselheiro.
O humano fala só com o coordenador.

## Ler primeiro

| O quê | Onde |
|---|---|
| O que o projeto é e não é | `CHARTER.md` |
| Regras para toda a gente: issue, fork, ramo, commits, DCO, gate | `.claude/processo.md`, parte 1 |
| O processo da equipa (sessões, worktrees, sync, merge) | `.claude/processo.md`, parte 2 |
| Regras entre sessões (reservas, mensagens, quem pergunta) | `.claude/protocol.md` |
| O teu papel | `.claude/roles/<papel>.md` |
| Como formalizar (regras de conteúdo) | `tools/FORMALIZING.md`, com os ajustes de `.claude/rules/lean.md` |
| Python | `.claude/rules/python.md` |

## GitHub

- O tracker são as issues de `dcosta500/pt_lean`. Todo o comando `gh` leva `--repo dcosta500/pt_lean`: num fork, o `gh`
  abre PRs no repositório original por omissão.
- Nada vai para o original (`upstream`): nem push, nem issues, nem PRs, nem comentários. Contribuir para lá é decisão
  só do humano (ver `.claude/processo.md`, «Contribuir para o original»).

## Setup (uma vez por máquina)

    brew install git-lfs elan-init
    git lfs pull                       # data/dre_api/, 1,2 GB
    python3 tools/dre_articles.py      # data/dre.sqlite3, de que batches.py e coverage.py precisam
    sqlite3 data/dre.sqlite3 "alter table acts add column source text default 'dre'; alter table acts add column revoked_by text;"
    lake build Law                     # cerca de 6 min a frio

O `alter table` compensa uma falha do original: `dre_articles.py` não cria as colunas `acts.source` e
`acts.revoked_by`, que `batches.py` e `coverage.py` usam (a base do autor vem de um dump que não está no repositório).
Com elas, `coverage.py` dá os mesmos números que o README.

Confere: `lean --version` diz 4.23.0 e `python3 tools/batches.py show <id>` imprime o texto dos artigos.

## Comandos

    python3 tools/coverage.py [--act "DL 287/2003"]   # progresso, artigos em aberto de um ato
    python3 tools/batches.py show <id>                # texto oficial de todos os artigos de um batch
    python3 tools/batches.py check <id>               # compila e confere o batch; tem de dizer OK
    lake env lean <ficheiro>.lean                     # compila um módulo
    python3 tools/ci_check.py --issue <n>             # as verificações da CI, localmente
    tools/worktree.sh add <issue> <ramo>              # worktree de uma issue em .worktrees/<issue>
    tools/worktree.sh rm <issue>                      # remove-a depois do merge

## Checkout principal

O checkout principal (a raiz do repositório) fica sempre em `main`, sem alterações. Ninguém edita ali: o trabalho de
cada issue faz-se na sua worktree, em `.worktrees/<issue>`.
