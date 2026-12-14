<!-- Título: `batch: <id>`. Labels: `tipo:batch`, `estado:triagem`, `prio:*`; milestone do marco em curso. -->
### Batch

<id em results/batches.json, por exemplo DL_32_2018_003>

### Problema

<O ato, os artigos (número) e o que se sabe deles.>

### Âmbito

`Law/Acts/<slug>/P<nnn>.lean`
`results/triage/<id>.jsonl`

### Critérios de aceitação

- [ ] `python3 tools/batches.py check <id>` diz OK
- [ ] Cada artigo do batch está formalizado (com `Source:`) ou triado com um código e uma razão específica
- [ ] Cada achado cita o texto, nomeia o teorema e diz de que leitura depende
- [ ] O módulo compila em menos de um minuto, sem warnings novos
