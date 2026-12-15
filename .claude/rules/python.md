# Regras Python

- Só a biblioteca padrão do Python 3, como os scripts do original em `tools/`.
- Segue o estilo do ficheiro que editas; não reformates o que não mudas.
- Caminhos relativos à raiz do repositório, como os outros scripts, para que corram em qualquer worktree.
- `python3 -m py_compile <ficheiro>` antes do PR.
- Um script que fala com o GitHub usa o `gh` e `--repo dcosta500/pt_lean`, nunca um token lido do disco.
- Uma função tem até 50 linhas e um ficheiro até 800, no código novo ou mudado. Acima disso, parte-se em funções ou
  módulos com nome.
