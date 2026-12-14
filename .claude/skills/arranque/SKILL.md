---
name: arranque
description: Arranque da equipa de pt_lean. Confere o setup, cria as sessões filhas (engenheiro e QA) com os prompts dos papéis, resume o estado do projeto e pede luz verde ao humano. Usar no início de um ciclo de trabalho ou depois de as sessões terem sido limpas.
---

Corre na sessão principal, que é o coordenador (`.claude/roles/coordenador.md`).

## 1. Conferir o setup

Corre tudo e reporta só o que falha:

    git -C /Users/diogo/Documents/pt_lean status -sb          # em main, sem alterações
    git remote -v                                             # origin = dcosta500, upstream = luistodobom
    gh repo set-default --view                                # dcosta500/pt_lean
    lean --version                                            # 4.23.0
    test -f data/dre.sqlite3 && test -d .lake/build && echo ok
    gh label list --repo dcosta500/pt_lean --limit 100         # estado:*, gate:*, tipo:*, prio:*, aprovado-humano
    git worktree list                                         # worktrees esquecidas?

## 2. Resumir o estado

- Progresso: `python3 tools/coverage.py | head -20`.
- O marco em curso e as issues por estado: `gh issue list --repo dcosta500/pt_lean --milestone <marco> --state all`.
- PRs abertos e os seus gates.
- O original: `git fetch upstream && git rev-list --count main..upstream/main` e o estado de luistodobom/pt_lean#1.

## 3. Criar as sessões filhas

Uma sessão por papel, `context: "fresh"`, `use_worktree: false` (o engenheiro cria as suas worktrees em `.worktrees/`).
Se já existirem (ver «Linked sessions»), reaproveita-as com `SendMessage` em vez de criar outras.

**engenheiro**, título «pt_lean · engenheiro»:

> És o engenheiro da equipa de pt_lean. Lê `CLAUDE.md`, `CONTRIBUTING.md`, `.claude/protocol.md` e
> `.claude/roles/engenheiro.md`, e segue-os. O coordenador é a sessão que te criou: fala só com ele, no formato do
> protocolo. Marco em curso: <marco>. Confere o setup, diz num relato o que leste e o que está pronto para ti, e espera
> pela luz verde do coordenador antes de reservar a primeira issue.

**qa**, título «pt_lean · QA»:

> És a QA da equipa de pt_lean. Lê `CLAUDE.md`, `CHARTER.md`, `CONTRIBUTING.md`, `.claude/protocol.md` e
> `.claude/roles/qa.md`, e segue-os. O coordenador é a sessão que te criou: fala só com ele, no formato do protocolo.
> Marco em curso: <marco>. Diz num relato o que leste e quantas issues estão em cada estado, e espera pela luz verde do
> coordenador antes de criar ou triar issues.

## 4. Pedir luz verde

Ao humano, na forma de decisão do coordenador: o estado em números, o que cada sessão vai fazer primeiro e o que precisa
dele. Só depois do sim acordas as sessões.
