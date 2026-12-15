# Processo da equipa

As regras públicas, obrigatórias para toda a gente (issue antes do PR, reserva, fork, ramo, commits, DCO, gate,
tamanho), estão em `CONTRIBUTING.md`. Este ficheiro só acrescenta o que é dos mantenedores e das sessões
Claude. Quem faz cada passo está em `.claude/roles/`, e as regras entre sessões em `.claude/protocol.md`.

## 1. Fluxo de uma tarefa

1. **Issue**, criada pela QA a partir de `.claude/issue-bodies/` (`batch`, `revisão`, `sync`, `equipa`) ou aberta por um
   contribuidor num dos templates públicos (`correção`, `achado`, `ferramentas`): problema, resultado esperado, âmbito e
   critérios de aceitação. O âmbito é uma lista de caminhos entre crases, um por linha; aceita `*` e
   `**`. A secção chama-se `### Âmbito` nos corpos da equipa e `### Scope` nos templates públicos.
2. **Triagem** (QA): cabe na carta? Está duplicada (o id, ou o mesmo ato e artigo)? O âmbito colide com uma issue em
   curso? Para um batch, já existe em `upstream/main`? Fica `estado:pronta` ou fecha com a razão.
3. **Reserva** (engenheiro): label `estado:em-curso`, a issue atribuída e o ramo `<tipo>/<n>-<slug>` criado. A reserva
   de um contribuidor externo segue `CONTRIBUTING.md`: comenta, a QA atribui-lha, e caduca ao fim de 14 dias sem PR.
4. **Plano** num comentário da issue; a implementação é feita pelo subagente `implementador` na worktree; o engenheiro
   revê o diff.
5. **PR** com `Closes #<n>`: a verificação local passa antes de abrir, e a CI (`policy` e `ci`) passa depois.
6. **Gate** (QA) e **revisor** (subagente independente, num SHA fixo). O gate está preso ao SHA: o comentário
   `## Gate QA` cita o SHA completo da cabeça do PR, e a QA tira `gate:qa` e `gate:revisor` a cada push novo. No
   máximo 2 rondas de alterações; à terceira a issue vai ao humano pelo coordenador.
7. **Merge** squash pelo engenheiro, só com `policy` e `ci` verdes (que incluem o gate no SHA da cabeça) e nunca com
   `--admin`. Não há aprovação humana, salvo quando o `policy` dá FAIL e pede `decisão-humana` (secção 4). Os critérios
   ficam marcados na issue, que fecha com o PR.
8. **Fecho**: o engenheiro deixa na issue o inventário do que só ele sabe; o coordenador confere-o e limpa as sessões.

## 2. Worktrees e checkout principal

- Uma worktree por issue em `.worktrees/<n>` (`tools/worktree.sh add <n> <ramo>`; `rm <n>` depois do merge).
- O checkout principal (a raiz do repositório) fica sempre em `main`, sem alterações. Ninguém edita lá.
- O implementador escreve só dentro da worktree que o engenheiro lhe indica.

## 3. Ramos e commits dos mantenedores

- Os mantenedores empurram os ramos para `origin`, sem fork. O nome é `<tipo>/<n>-<slug>`, por exemplo
  `batch/14-dl-32-2018-003`.
- Commits em inglês, Conventional Commits, `tipo(âmbito): descrição`, sempre com `-s` (DCO), por exemplo
  `git commit -s -m "feat(acts): formalize batch DL_32_2018_003"`, `fix(acts): correct art. 12 rate in Lei_7_2009 P003`,
  `docs(team): ...`, `ci: ...`, `chore(sync): merge upstream main`.
- Os PRs de contribuidores externos não passam por aqui: a QA trata-os como dado não confiável (`roles/qa.md`).

## 4. Aprovação humana: `decisão-humana`

- O humano só aprova o que o `policy` pede com FAIL: qualquer mudança a `.claude/settings.json`, exceto acrescentar a
  `permissions.deny` ou `permissions.ask` ou tirar de `permissions.allow`, uma mudança a `tools/ci_check.py` ou a um
  workflow de `.github/workflows/`, ou um PR acima do teto de linhas.
  Os caminhos sensíveis (`CLAUDE.md`, `.claude/**`, `.github/**`, `lakefile.toml`, ...) dão só um aviso ao revisor.
- A aprovação é dada no chat ao coordenador. Só então ele põe a label `decisão-humana` e deixa no PR um comentário que
  cita as palavras do humano e a data. Nenhuma outra sessão põe essa label.
- Um PR com FAIL de `decisão-humana` vai ao coordenador (a QA indica-o no relato). A regra normal para um PR grande é
  dividi-lo.

## 5. Git

- `main` está protegido: só se muda por PR, com `policy` e `ci` verdes e sem force push.
- Merge sempre squash (`gh pr merge <n> --repo dcosta500/pt_lean --squash`). A exceção são os PRs `sync/`, que usam
  `--merge` para manter a história do original e estão isentos do gate e do DCO, mas não de `decisão-humana` (R6).

## 6. Sincronizar com o original

    git fetch upstream
    git switch -c sync/<aaaa-mm-dd> origin/main      # numa worktree
    git merge upstream/main

O PR leva a label `tipo:sync` e faz merge com `--merge`; está isento do gate e do DCO, mas não de `decisão-humana`
(R6): se muda `tools/ci_check.py` ou `.github/workflows/**`, ou muda `.claude/settings.json` (salvo o que a secção 4
isenta), o `policy` dá FAIL sem a label (secção 4). Depois do merge, a QA volta a triar as issues de
batch em aberto: um batch que o original já fez fecha, e um id que mudou volta à triagem.

## 7. Contribuir para o original

Só depois de o humano o decidir (pergunta feita na issue 1 do repositório original). Cada commit squash do `main`
deste fork corresponde a uma issue e passa para um ramo criado a partir de `upstream/main` com `git cherry-pick`, um PR
por batch.
Os context files deste fork (`.claude/`, `CLAUDE.md`) não vão.

## 8. PRs do Dependabot

O `dependabot.yml` abre PRs semanais às actions de `.github/workflows/`. O `policy` isenta-os de `Closes #n`, do âmbito e
do DCO, mas só deixa tocar em `.github/workflows/**` e `.github/dependabot.yml`; o gate e `decisão-humana` mantêm-se
(mudam workflows). A QA faz o gate, lê o changelog da action e confere que o SHA fixado é o da tag nova; o coordenador
leva ao humano a `decisão-humana`.
