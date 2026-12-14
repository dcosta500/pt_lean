# Contribuir

O fluxo, a verificação, os caminhos de aprovação e o tamanho dos PRs. Quem faz cada passo está em
`.claude/roles/`, e as regras entre sessões em `.claude/protocol.md`.

## 1. Fluxo de uma tarefa

1. **Issue** num dos templates (`batch`, `revisão`, `tarefa`): problema, resultado esperado, âmbito e critérios de
   aceitação. O âmbito é uma lista de caminhos entre crases, um por linha; aceita `*` e `**`.
2. **Triagem** (QA): cabe na carta? Está duplicada? O âmbito colide com uma issue em curso? Para um batch, já existe em
   `upstream/main`? Fica `estado:pronta` ou fecha com a razão.
3. **Reserva** (engenheiro): label `estado:em-curso`, a issue atribuída e o ramo `<tipo>/<n>-<slug>` criado.
4. **Plano** num comentário da issue; a implementação é feita pelo subagente `implementador` na worktree; o engenheiro
   revê o diff.
5. **PR** com `Closes #<n>`: a verificação local passa antes de abrir, e a CI passa depois.
6. **Gate** (QA) e **revisor** (subagente independente, num SHA fixo). No máximo 2 rondas de alterações; à terceira a
   issue vai ao humano pelo coordenador.
7. **Aprovação humana**, só nos caminhos sensíveis (secção 4).
8. **Merge** squash pelo engenheiro; critérios marcados na issue, que fecha com o PR.
9. **Fecho**: o engenheiro deixa na issue o inventário do que só ele sabe; o coordenador confere-o e limpa as sessões.

## 2. Verificação mecânica

Antes de abrir o PR, na worktree:

    python3 tools/batches.py check <id>     # batch e revisão: tem de dizer OK
    python3 tools/ci_check.py --issue <n>   # âmbito, construções proibidas, triagem, tamanho, sensíveis

A CI (`.github/workflows/ci.yml`) corre `tools/ci_check.py` sobre o PR e compila os módulos Lean alterados. As regras
de conteúdo Lean estão em `tools/FORMALIZING.md`.

## 3. Tamanho

- Um batch, uma revisão ou uma correção por PR.
- Teto: 1 500 linhas acrescentadas. Os ficheiros de triagem (`results/triage/`) não contam. Acima disso é preciso
  `aprovado-humano`.

## 4. Caminhos de aprovação

| Caminho | Quando | Quem aprova |
|---|---|---|
| Normal | todo o resto | gate QA e revisor |
| Sensível | o PR toca `CLAUDE.md`, `CHARTER.md`, `CONTRIBUTING.md`, `.claude/**`, `.github/**`, `tools/ci_check.py`, `tools/worktree.sh`, `lakefile.toml`, `lean-toolchain` ou `LICENSE`, ou passa o teto | gate QA, revisor e humano |

A aprovação humana é dada no chat ao coordenador. O coordenador põe a label `aprovado-humano` e deixa no PR um
comentário que cita as palavras do humano e a data. Nenhuma outra sessão põe essa label.

## 5. Git

- `main` está protegido: só se muda por PR, com a CI verde e sem force push.
- Merge sempre squash (`gh pr merge <n> --repo dcosta500/pt_lean --squash --delete-branch`). A exceção são os PRs
  `sync`, que usam `--merge` para manter a história do original.
- Uma worktree por issue em `.worktrees/<n>` (`tools/worktree.sh`). O checkout principal fica sempre em `main`.
- Ramos: `<tipo>/<n>-<slug>`, por exemplo `batch/14-dl-32-2018-003`.
- Commits em inglês, como no original, na forma `tipo(âmbito): descrição` (Conventional Commits), por exemplo
  `feat(acts): formalize batch DL_32_2018_003`, `fix(acts): correct art. 12 rate in Lei_7_2009 P003`,
  `docs(team): ...`, `ci: ...`, `chore(sync): merge upstream main`.

## 6. Sincronizar com o original

    git fetch upstream
    git switch -c sync/<aaaa-mm-dd> origin/main      # numa worktree
    git merge upstream/main

O PR leva a label `tipo:sync` e faz merge com `--merge`. Depois do merge, a QA volta a triar as issues de batch em
aberto: um batch que o original já fez fecha, e um id que mudou volta à triagem.

## 7. Contribuir para o original

Só depois de o humano o decidir (pergunta feita em luistodobom/pt_lean#1). Cada commit squash do `main` deste fork
corresponde a uma issue e passa para um ramo criado a partir de `upstream/main` com `git cherry-pick`, um PR por batch.
Os context files deste fork não vão.
