# Regras Lean

A regra de conteúdo é `tools/FORMALIZING.md`, do original: o que formalizar e o que triar, as citações `Source:`, os
teoremas, os achados, o cabeçalho do módulo e as construções proibidas. Aqui ficam só os ajustes desta equipa.

## Ajustes

- Ignora o «Repo root» de `FORMALIZING.md`: a raiz é a tua worktree.
- `FORMALIZING.md` proíbe comandos git e `lake build` porque, no original, vários agentes partilham um checkout. Aqui
  cada issue tem a sua worktree. Mesmo assim, o implementador não usa git, e ninguém corre `lake build` sem argumentos
  numa worktree (compila tudo e leva minutos): basta `lake env lean <ficheiro>` e `batches.py check`.
- Um módulo de `Law/Acts/` compila em menos de um minuto. Acima disso, divide as provas ou usa `decide` em tabelas
  mais pequenas; nunca subas `maxHeartbeats` para 0.
- Não edites módulos fora do âmbito, nem para reutilizar uma definição: importa-a. Se ela estiver errada, abre uma
  issue `correção`.
- Uma revisão corrige o módulo no sítio e lista as correções no PR: o artigo, o que estava, o que fica e a citação
  do texto.
- O módulo formaliza o texto do batch, que é o consolidado do DRE na base. Os achados conferem-se também contra a
  última republicação do ato, se a base a tiver: uma diferença que só vem de a consolidação estar atrasada não é
  achado, mas uma observação no cabeçalho, que cita os dois textos.

## Estilo e legibilidade

`FORMALIZING.md` diz o que formalizar e o que triar. Esta secção diz como se escreve o que se formaliza. As regras
vêm do parecer da issue 9 e das decisões do humano de 2026-12-14.

### Âmbito

- **Obrigatórias no código novo:** valem para as linhas que o PR acrescenta ou muda. As linhas que não mudas nunca dão
  FAIL por estilo. Decisão do humano: «É obrigatório para o código novo. O código original reformula-se à parte».
- **O código original** reformula-se só em issues `tipo:estilo`, nunca misturado com correções (`CHARTER.md`). Uma
  issue dessas também pode dividir provas, definições e módulos acima dos tetos, sem mudar nenhum enunciado. Numa
  revisão, o estilo corrige-se apenas nas declarações que ela já toca por um erro de conteúdo.
- **`Source:` e cabeçalho:** cabem em «comentários só quando necessários». Decisão do humano: «Sim, com teto».
- **Blocos de código:** decisão do humano: «eu nao quero blocos de código enormes... Nem é por não caberem no PR, é por
  ser mesmo má pratica ter funções (ou análogo) de 1500 linhas ou assim». Os tetos estão em «Tetos».
- **Língua dos nomes:** decisão do humano: «Termo da lei + inglês». Os nomes dos conceitos jurídicos usam o termo do
  artigo, em português sem acentos (`coima`, `dilacao`, `moldura89`); os auxiliares genéricos e os sufixos ficam em
  inglês (`isLeap`, `_mono`); um conceito tem uma só língua em cada módulo. Isto ajusta o «Definitions and docstrings
  in English» de `FORMALIZING.md`: as docstrings e o cabeçalho continuam em inglês, com as citações da lei em
  português; só os nomes dos conceitos jurídicos seguem o artigo. «Coima» e «multa» são coisas diferentes: não as
  traduzas as duas por `fine`.

### Quem verifica

- **`ci_check`:** só nas linhas acrescentadas ou mudadas; uma linha movida não conta. Uma declaração conta como mudada
  se mudou por dentro ou nos atributos. Mudar só a docstring, ou só apagar linhas, não conta.
- **Compilador, no `ci`:** falha com os warnings que o PR acrescenta aos módulos Lean que muda (F4). Os que já existiam
  não bloqueiam ninguém, exceto `declaration uses 'sorry'`, que falha sempre nesses módulos.
- **Revisor:** o que nenhum dos dois verifica.

### Tetos

Só no código novo ou mudado. Acima do teto, parte-se em lemas ou definições auxiliares com nome.

| O quê | Teto |
|---|---|
| Prova de um `theorem` | 30 linhas |
| `def`, `structure`, `inductive` | 40 linhas |
| Módulo `.lean` novo, ou que o PR faz crescer | 1 500 linhas (o limite do linter `longFile` do Mathlib); acima disso, ficheiros que se importam |
| `Source:` | 400 caracteres |
| Linha | 100 caracteres |

O `ci_check` verifica os tetos de prova e de definição só nas declarações acrescentadas ou mudadas, e os de `Source:`
e de linha só nas linhas acrescentadas ou mudadas. Um `example` conta como prova e uma `class` como `structure`; uma
`instance` não tem teto.

### Nomes

- **N1.** Tipos em `UpperCamelCase`, funções e valores em `lowerCamelCase`, teoremas em `snake_case`.
  - Bom: `structure Excecao`, `def acessoPortoValido`, `theorem membro_acima_do_fundador`.
  - Mau: `theorem allBefore` (`Law/Civil/Familia2.lean`), `abbrev counts_as_disclosed` (`DL_56_2018/P006.lean`).
  - Verifica: `ci_check` (o compilador não tem linter de nomes).
- **N2.** O nome diz o que a coisa é; o número do artigo só desambigua.
  - Bom: `tratadoComoMenor`, `margemTresMeses`, `pena88n1`.
  - Mau: `r1425_1` (`Law/Civil/ReaisContratos.lean:740`), `c88`, `negl`, `disp`.
  - Verifica: `ci_check` nos nomes de 1 a 3 letras, seguidas ou não de dígitos; o resto, o revisor.
- **N3.** O teorema tem o nome da afirmação, com os sufixos habituais (`_mono`, `_iff`, `_le`).
  - Bom: `excecao_falha`, `ccEnd_mono`.
  - Mau: `wf`, `months1`, `F_add3`.
  - Verifica: o revisor.
- **N4.** Identificadores só em ASCII.
  - Bom: `Excecao`, `dilacao`.
  - Mau: `ónusCumprido`, `renovacao_recomeça`.
  - Verifica: `ci_check`.

### Comentários e docstrings

- **C1.** Cada definição que codifica um artigo leva `Source:` (obrigatória, até 400 caracteres) e uma frase, sem
  parafrasear o artigo.
  - Bom: `tratadoComoMenor` (`DR_84_2007/P001.lean:94`).
  - Mau: a docstring de 907 caracteres numa linha de `DL_61_2013/P002.lean:563`.
  - Verifica: `ci_check` (o teto de cada `Source:`, e que o módulo de `Law/Acts/` tem pelo menos uma); a presença já é
    contada por `batches.py check`; em cada definição, o revisor.
- **C2.** A docstring diz o que o código não diz (a leitura escolhida, a citação, o sentido de um campo). Se repete o
  nome, apaga-se.
  - Bom: `/-- The other reading of DR 13 n.º 4: … -/`.
  - Mau: `/-- A conviction. -/ structure Condenacao`, `/-- A date. -/ def dt`.
  - Verifica: o revisor. Não ligues o `linter.missingDocs`: pede uma docstring por construtor e por campo.
- **C3.** Um teorema leva docstring se for um achado ou se a afirmação não se lê de relance.
  - Bom: `/-- **Finding.** For tax crimes a mere member faces more than the founder… -/`.
  - Mau: uma docstring que repete o enunciado de um lema auxiliar.
  - Verifica: o revisor.
- **C4.** `--` só para um passo não óbvio; nunca código comentado, `TODO` ou `#eval` de depuração.
  - Bom: `-- a Wednesday` (`Law/Common.lean:86`).
  - Mau: `-- #eval addMonths d 3`.
  - Verifica: `ci_check`.
- **C5.** O cabeçalho `/-! -/` tem as quatro secções de `FORMALIZING.md` e não repete as docstrings. A dos achados tem o
  título `## Findings`, o único que `tools/findings_acts.py` lê.
  - Bom: `DR_84_2007/P001.lean`.
  - Mau: `Law/Prazos/Counting.lean` (prosa longa por teorema); 24 módulos sem secção de achados.
  - Verifica: `ci_check` nas secções e no título dos achados; o revisor no conteúdo.

### Formatação

- **F1.** Linhas até 100 caracteres.
  - Bom: um enunciado longo partido antes dos 100 caracteres, com a continuação indentada 4 espaços:

        theorem prazo_dentro_da_margem (fim v : Date) :
            margemTresMeses fim v → estadiaMaisQueMargem fim v := by
  - Mau: `Lei_15_2001/P002.lean` (160 linhas acima de 100, uma com 190).
  - Verifica: `ci_check`.
- **F2.** Indentação de 2 espaços (4 na continuação do enunciado), `by` no fim da linha, sem tabs nem espaços finais.
  - Bom: `margem_vs_lei` (`DR_84_2007/P001.lean:141`).
  - Mau: uma linha com tab ou com espaços no fim.
  - Verifica: `ci_check` nos tabs e nos espaços finais; o revisor no resto.
- **F3.** Um tático por linha; `;` e `<;>` só em fechos de uma linha.
  - Bom: `cases p <;> decide` (`Lei_15_2001/P002.lean:202`).
  - Mau: `cases q with | mk a b c' d => cases a <;> cases b <;> cases c' <;> cases d <;> simp […]`
    (`DL_123_2009/P002.lean:198`).
  - Verifica: `ci_check`, só como aviso; o revisor.
- **F4.** Sem warnings novos (`unused variable` e outros) nos módulos que tocas, sem desligar linters. Contam só os
  módulos Lean que o PR muda (os `.lean` de `Law/`, `PtLaw/` e `Gen/`, mais `Law.lean` e `PtLaw.lean`), e só os
  warnings sem par na base (o mesmo texto, no mesmo sítio da mesma declaração). Um módulo novo, ou com o caminho
  mudado, não pode ter nenhum. `declaration uses 'sorry'` falha sempre, mesmo que já lá estivesse.
  - Bom: uma revisão que não acrescenta warnings ao módulo.
  - Mau: `set_option linter.constructorNameAsVariable false`.
  - Verifica: o `ci`; o revisor, só nos linters desligados.
- **F5.** Sem `set_option maxHeartbeats` nem `maxRecDepth`; se for inevitável, com um comentário `--` que o justifique
  na mesma linha ou na anterior.
  - Bom: a maioria dos módulos, que não os usa.
  - Mau: `set_option maxHeartbeats 4000000` sem comentário.
  - Verifica: `ci_check`.

### Provas e módulos

- **P1.** Uma prova tem até 30 linhas; um `def`, `structure` ou `inductive` tem até 40. Acima disso, divide-se em lemas
  ou definições auxiliares com nome.
  - Bom: `excecao_falha` (dois `have` e um `simp`).
  - Mau: `sem_tentativa` (`DL_48_1995/P004.lean:667`, 65 linhas).
  - Verifica: `ci_check`.
- **P2.** Um batch é um módulo, pela ordem: imports, cabeçalho, `namespace`, secções `/-! ### Art. … -/` pela ordem do
  diploma, `end`. Um módulo novo, ou que o PR faz crescer, tem até 1 500 linhas.
  - Bom: `DR_84_2007/P001.lean`.
  - Mau: `Law/Coimas/Frames.lean` (9 321 linhas).
  - Verifica: `ci_check` nos imports, no `namespace` e no teto; o revisor na ordem das secções.
- **P3.** Importa em vez de redefinir; um módulo de `Law/Acts/` não importa outro.
  - Bom: `open Law.Prazos (addMonths …)`.
  - Mau: `def addMonths` redefinido em 4 módulos (por exemplo `DL_123_2009/P002.lean:62`).
  - Verifica: `ci_check` no import entre `Law/Acts/`; o revisor na redefinição.
