<!-- Título: `revisão: <id>`. Labels: `tipo:revisão`, `estado:triagem`, `prio:*`; milestone do marco em curso. -->
### Batch

<id do batch já feito e ainda sem revisão (fora de results/acts_reviews.jsonl), por exemplo DL_10_2010_001>

### Problema

<O módulo ainda não teve revisão independente; o que se sabe dele (achados declarados, tamanho).>

### Âmbito

`Law/Acts/<slug>/P<nnn>.lean`
`results/triage/<id>.jsonl`

### Critérios de aceitação

- [ ] Cada número do módulo foi conferido com o texto do DRE
- [ ] Cada triagem foi conferida; uma regra computável triada passa a formalizada
- [ ] Cada achado foi confirmado, reclassificado como dependente da leitura ou retirado, com a razão no PR
- [ ] O PR lista cada correção: artigo, o que estava, o que fica e a citação
- [ ] `python3 tools/batches.py check <id>` diz OK
