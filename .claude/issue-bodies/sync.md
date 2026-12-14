<!-- Título: `sync: <aaaa-mm-dd>`. Labels: `tipo:sync`, `estado:triagem`, `prio:*`; milestone do marco em curso. -->
### Tipo

sync

### Problema

<Quantos commits `upstream/main` tem a mais (`git rev-list --count main..upstream/main`) e o que mudou de relevante,
por exemplo batches renumerados ou colisões com trabalho nosso.>

### Resultado esperado

`main` contém `upstream/main`, por merge, e as issues de batch em aberto foram triadas de novo.

### Âmbito

`**`

### Critérios de aceitação

- [ ] O PR vem do ramo `sync/<aaaa-mm-dd>` e faz merge com `--merge`
- [ ] `python3 tools/ci_check.py --issue <n>` passa (o PR `sync/` está isento do gate e do DCO)
- [ ] A QA triou de novo as issues de batch em aberto: um batch que o original já fez fecha, e um id que mudou volta à
      triagem
