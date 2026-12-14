# Carta do projeto

A triagem usa esta carta para aceitar ou recusar trabalho. O que ela não resolve vai ao humano.

## O que é

- A formalização em Lean 4 core (sem Mathlib) das regras computáveis da legislação portuguesa consolidada: prazos,
  taxas, montantes, penas e coimas, maiorias, idades e limiares. A fonte é só o texto oficial do DRE em
  `data/dre.sqlite3` (snapshot de 2026-12-09).
- A triagem dos artigos sem nada para computar e os teoremas que dizem algo ao leitor sobre a lei, incluindo os
  achados (incoerências, lacunas, erros).
- A revisão independente dos módulos já escritos.

## Objetivo da equipa

Aumentar a cobertura e a qualidade de forma que cada contribuição possa seguir para o original tal como está: as
convenções do original, um batch ou uma revisão por PR, e nada que só faça sentido neste fork.

## Trabalho aceite

| Tipo | O que é | Âmbito típico |
|---|---|---|
| `batch` | Formalizar ou triar todos os artigos de um batch em aberto de `results/batches.json` | `Law/Acts/<slug>/P<nnn>.lean`, `results/triage/<id>.jsonl` |
| `revisão` | Rever um batch feito e ainda sem revisão independente, e corrigir o que estiver errado | o módulo e a triagem desse batch |
| `correção` | Um erro concreto numa formalização existente | os ficheiros do erro |
| `ferramentas` | Scripts, CI e verificações da equipa | `tools/`, `.github/` |
| `sync` | Trazer o `main` do original para este fork | o que o original mudou |
| `equipa` | Context files: carta, contribuição, protocolo, papéis, agentes, regras | `CLAUDE.md`, `CHARTER.md`, `CONTRIBUTING.md`, `.claude/` |

## O que não é

- Não é aconselhamento jurídico, nem uma base de dados de legislação.
- Não usa outra fonte para a lei além de `data/dre.sqlite3`, e não preenche números de memória.
- Não muda os dados, o snapshot nem o pipeline DRE (`data/`, `tools/dre_*.py`, `tools/gen_*.py`, `Gen/`, `PtLaw/`).
- Não reorganiza o código do original: renomear, reformatar ou refatorar módulos existentes afasta o fork e dificulta
  contribuir. Uma correção mexe só no que está errado.
- Não acrescenta Mathlib nem muda o toolchain (`lean-toolchain`, `lakefile.toml`).
- Não corre `tools/batches.py plan`, que renumera os batches em aberto e afasta este fork do original.
- Não edita os ficheiros que o autor do original gera ou cura: `results/batches.json`, `results/coverage.json`,
  `results/REPORT*.md`, `results/acts_reviews.jsonl`, `ISSUES.md`, `README.md`.

## Riscos conhecidos

- O autor do original continua a fazer batches pela ordem de `results/batches.json`. Um batch nosso pode ser feito lá
  ao mesmo tempo. A triagem confere `upstream/main` antes de aceitar um batch, e a ordem do humano decide de que ponta
  da fila trabalhamos.
- Se o original voltar a correr `plan`, os ids dos batches em aberto mudam. O `sync` deteta-o e as issues afetadas
  voltam à triagem.
