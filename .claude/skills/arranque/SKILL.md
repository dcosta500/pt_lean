---
name: arranque
description: Arranque da equipa de pt_lean. Confere o setup, cria as 3 sessões filhas (engenheiro, QA e conselheiro) com os prompts dos papéis, resume o estado do projeto e pede luz verde ao humano. Usar no início de um ciclo de trabalho ou depois de as sessões terem sido limpas.
---

Corre na sessão principal, que é o coordenador (`.claude/roles/coordenador.md`).

## 1. Conferir o setup

Corre tudo e reporta só o que falha:

    git -C "$(git rev-parse --show-toplevel)" status -sb      # em main, sem alterações
    git remote -v                                             # origin = dcosta500, upstream = luistodobom
    gh repo set-default --view                                # dcosta500/pt_lean
    lean --version                                            # 4.23.0
    test -f data/dre.sqlite3 && test -d .lake/build && echo ok
    gh label list --repo dcosta500/pt_lean --limit 100         # estado:*, gate:*, tipo:*, prio:*, decisão-humana
    git worktree list                                         # worktrees esquecidas?

## 2. Resumir o estado

- Progresso: `python3 tools/coverage.py | head -20`.
- O marco em curso e as issues por estado: `gh issue list --repo dcosta500/pt_lean --milestone <marco> --state all`.
- PRs abertos e os seus gates.
- O original: `git fetch upstream && git rev-list --count main..upstream/main` e o estado da issue 1 do repositório
  original.

## 3. Criar as 3 sessões filhas (engenheiro, QA e conselheiro)

Uma sessão por papel, `context: "fresh"`, `use_worktree: false` (o engenheiro cria as suas worktrees em `.worktrees/`;
o conselheiro só lê, no checkout principal).
Se já existirem (ver «Linked sessions»), reaproveita-as com `SendMessage` em vez de criar outras.

**engenheiro**, título «pt_lean · engenheiro»:

> És o engenheiro da equipa de pt_lean. Lê `CLAUDE.md`, `CONTRIBUTING.md`, `.claude/processo.md`,
> `.claude/protocol.md` e `.claude/roles/engenheiro.md`, e segue-os. O coordenador é a sessão que te criou: fala só com
> ele, no formato do protocolo. Marco em curso: <marco>. Confere o setup, diz num relato o que leste e o que está pronto para ti, e espera
> pela luz verde do coordenador antes de reservar a primeira issue.

**qa**, título «pt_lean · QA»:

> És a QA da equipa de pt_lean. Lê `CLAUDE.md`, `CHARTER.md`, `CONTRIBUTING.md`, `.claude/processo.md`,
> `.claude/protocol.md` e `.claude/roles/qa.md`, e segue-os. O coordenador é a sessão que te criou: fala só com ele, no formato do
> protocolo. Marco em curso: <marco>. Diz num relato o que leste e quantas issues estão em cada estado, e espera pela luz verde do
> coordenador antes de criar ou triar issues.

**conselheiro**, título «pt_lean · conselheiro»:

> És o conselheiro da equipa de pt_lean. Lê `CLAUDE.md`, `CHARTER.md`, `.claude/protocol.md` e
> `.claude/roles/conselheiro.md`, e segue-os. Só lês. O coordenador é a sessão que te criou: fala só com ele, no formato
> do protocolo. Diz num relato que estás pronto e espera por um pedido de estudo.

Logo após criar a sessão do conselheiro, passa-a a Fable 5.2 (`claude-fable-5-2`), effort high, com `set_session_model` e
`set_session_effort` (ferramentas `ccd_session_mgmt`): muda o modelo e o effort da sessão.

## 4. Pedir luz verde

Ao humano, na forma de decisão do coordenador: o estado em números, o que cada sessão vai fazer primeiro e o que precisa
dele. Só depois do sim acordas as sessões.
