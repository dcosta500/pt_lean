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
- Não acrescentes warnings novos (`unused variable` e outros) aos módulos que tocas.
- Não edites módulos fora do âmbito, nem para reutilizar uma definição: importa-a. Se ela estiver errada, abre uma
  issue `correção`.
- Uma revisão corrige o módulo no sítio e lista as correções no PR: o artigo, o que estava, o que fica e a citação
  do texto.
- O módulo formaliza o texto do batch, que é o consolidado do DRE na base. Os achados conferem-se também contra a
  última republicação do ato, se a base a tiver: uma diferença que só vem de a consolidação estar atrasada não é
  achado, mas uma observação no cabeçalho, que cita os dois textos.
