# New issues found in the law

A selection from the article-by-article round of the formalization (`Law/Acts/`), checked on 2026-12-24 against the
verdicts of the reviews. Each entry links to the article in the Diário da República and names the Lean theorem behind it.
Quotes are from the official consolidated text, snapshot 2026-12-09. Earlier findings are in the
[README](README.md#selected-findings-each-a-proved-theorem) and in [`results/REPORT.md`](results/REPORT.md).

**How were these chosen?** They come from the independent review of the first 75 of the 2 224 batches: every finding it
confirmed, except one that was later rejected, and 7 of those that depend on how the text is read. Findings confirmed
later, in the other batches, are not here. The whole list, with the verdicts, is in
[`results/FINDINGS_ACTS.md`](results/FINDINGS_ACTS.md).

**How sure are these?** Lean proves that the problem follows from the rule *as transcribed*. The review then checked each
claim against the official text. Many of the issues listed here are drafting slips whose intended meaning is clear. None
of this is legal advice.

## Confirmed

### Rates, sums and penalties

**1. Contribution rates that do not add up**  
[Código Contributivo, art. 281 n.º 1 e) iii)](https://diariodarepublica.pt/dr/legislacao-consolidada/lei/2009-34514575-48670875)  
«2012 em 19,3 % cabendo respectivamente 11,7 % e 7,7 %»  
11,7 + 7,7 = 19,4, not 19,3. Every other line of the article adds up; 7,6 would fit the sequence.  
Lean: [`Law/Acts/Lei_110_2009/P004.lean`](Law/Acts/Lei_110_2009/P004.lean): `art281_unica_soma_errada`

**2. A member of a tax-crime group is punished more than its founder**  
[RGIT, art. 89 n.ºs 1 and 3](https://diariodarepublica.pt/dr/legislacao-consolidada/lei/2001-34474475-57997893) · [compare Código Penal, art. 299](https://diariodarepublica.pt/dr/legislacao-consolidada/decreto-lei/1995-34437675-66422672)  
«Quem chefiar, dirigir ou fizer parte […] é punido com pena de prisão de 2 a 8 anos»  
Founding or promoting the group carries 1 to 5 years; merely belonging to it carries 2 to 8. In the Código Penal, members get the same 1 to 5 years as founders.  
Lean: [`Law/Acts/Lei_15_2001/P002.lean`](Law/Acts/Lei_15_2001/P002.lean): `membro_acima_do_fundador`

**3. One more affected worker can lower the maximum fine**  
[Código do Trabalho, art. 521 n.º 3](https://diariodarepublica.pt/dr/legislacao-consolidada/lei/2009-34546475-46783175) · [art. 554](https://diariodarepublica.pt/dr/legislacao-consolidada/lei/2009-34546475-46787675)  
«O disposto no n.º 1 não se aplica se […] o somatório dos valores mínimos seja igual ou superior ao quantitativo mínimo da coima aplicável»  
The rule compares only minimums. For an employer with turnover from 500 000 € to under 2 500 000 € acting with intent, the maximum is 40 UC with two workers affected and 27 UC with three. This happens in 6 of the 12 turnover and fault combinations.  
Lean: [`Law/Acts/Lei_7_2009/P006.lean`](Law/Acts/Lei_7_2009/P006.lean): `ceiling_drops_at_threshold_iff`

**4. Companies: actual and merely possible pollution damage get the same fine**  
[Código Penal, art. 279 n.ºs 1 to 3](https://diariodarepublica.pt/dr/legislacao-consolidada/decreto-lei/1995-34437675-108044764) · [art. 90-B](https://diariodarepublica.pt/dr/legislacao-consolidada/decreto-lei/1995-34437675-176314971)  
«Um mês de prisão corresponde, para as pessoas colectivas […] a 10 dias de multa»  
For a person, causing substantial damage carries up to 5 years and conduct merely liable to cause it up to 3. Converted for a legal person, both become 10 to 600 fine days.  
Lean: [`Law/Acts/DL_48_1995/P005.lean`](Law/Acts/DL_48_1995/P005.lean): `poluicao_pessoa_coletiva`

### Gaps and conflicts

**5. Accessory bans skip one sexual crime against minors**  
[Código Penal, art. 69-B](https://diariodarepublica.pt/dr/legislacao-consolidada/decreto-lei/1995-34437675-839650912) · [art. 69-C](https://diariodarepublica.pt/dr/legislacao-consolidada/decreto-lei/1995-34437675-839650913) · [art. 176-B](https://diariodarepublica.pt/dr/legislacao-consolidada/decreto-lei/1995-34437675-836759595)  
«crime previsto nos artigos 163.º a 176.º-A e 176.º-C»  
The list jumps over art. 176-B (organising travel for sexual tourism with minors), so the bans on working with minors and on having custody of them are not available for that crime.  
Lean: [`Law/Acts/DL_48_1995/P001.lean`](Law/Acts/DL_48_1995/P001.lean): `art176B_fora`; [`Law/Acts/DL_48_1995/P003.lean`](Law/Acts/DL_48_1995/P003.lean): `so_176B_fora_das_penas_acessorias`

**6. Dividends to Swiss parents: one-year refund, two-year exemption**  
[CIRC, art. 95 n.º 1](https://diariodarepublica.pt/dr/legislacao-consolidada/lei/2014-64205634-105704813) · [art. 14 n.º 8](https://diariodarepublica.pt/dr/legislacao-consolidada/lei/2014-64205634-114803041)  
«desde há pelo menos dois anos» / «o período de um ano de detenção ininterrupta»  
Tax withheld in the first year is refundable before the exemption is even available. Tax withheld between months 12 and 24 is neither exempt under n.º 8 nor refundable. Only Swiss parents that do not already qualify under art. 14 n.º 3 are affected.  
Lean: [`Law/Acts/Lei_2_2014/P003.lean`](Law/Acts/Lei_2_2014/P003.lean): `swiss_refund_gap`, `swiss_refund_before_exemption`

**7. Exit tax: two deadlines for the same payment**  
[CIRC, art. 83 n.ºs 9 and 17 b)](https://diariodarepublica.pt/dr/legislacao-consolidada/lei/2014-64205634-122178360) · [art. 104 n.º 1 b)](https://diariodarepublica.pt/dr/legislacao-consolidada/lei/2014-64205634-64210763)  
«no prazo estabelecido na alínea b) do n.º 1 do artigo 104.º» / «até à data da transferência da residência fiscal»  
A company paying exit tax in instalments that later moves outside the EU/EEA gets two different due dates for the remaining tax, and nothing says which prevails.  
Lean: [`Law/Acts/Lei_2_2014/P003.lean`](Law/Acts/Lei_2_2014/P003.lean): `subsequent_move_deadlines_conflict`

**8. Review of tax judgments: 30 days from a fact nobody names**  
[CPPT, art. 293 n.ºs 2 and 3](https://diariodarepublica.pt/dr/legislacao-consolidada/decreto-lei/1999-34577575-124780401)  
«no prazo de 30 dias a contar dos factos referidos no número anterior»  
The preceding paragraph, n.º 2, is «(Revogado.)», so the text in force no longer says when the 30 days start.  
Lean: [`Law/Acts/DL_433_1999/P004.lean`](Law/Acts/DL_433_1999/P004.lean): `revisao_sem_termo_inicial`

**9. Fuel shipped by sea: does the other State have to agree or not?**  
[CIEC, art. 55 n.º 9 b)](https://diariodarepublica.pt/dr/legislacao-consolidada/decreto-lei/2010-34478675-205648182)  
«A outro Estado-Membro ou, quando expedidos por via marítima, com o acordo desse Estado»  
Read literally, the «ou» waives the guarantee for any Member State and leaves the condition about agreement with no effect.  
Lean: [`Law/Acts/DL_73_2010/P001.lean`](Law/Acts/DL_73_2010/P001.lean): `garantia55n9_leituras`

**10. Withholding account: the differences instead of the tax on them**  
[CIRS, art. 101-A n.º 1 a) 2) and b) 2)](https://diariodarepublica.pt/dr/legislacao-consolidada/lei/2014-70048167-70052038)  
«1) O imposto considerado no apuramento […]; e 2) As diferenças […] entre o valor de reembolso e o preço de emissão»  
Item 1 posts the tax; item 2 posts the differences themselves. Read literally, 100 € of accrued discount makes 100 € payable to the State instead of 28 €.  
Lean: [`Law/Acts/Lei_82_E_2014/P002.lean`](Law/Acts/Lei_82_E_2014/P002.lean): `conta_corrente_leituras`

**11. A public-procurement rule for a case that was repealed**  
[CCP, art. 256-A n.ºs 3, 5 and 6](https://diariodarepublica.pt/dr/legislacao-consolidada/decreto-lei/2008-34455475-1167965675)  
«Nos casos previstos na alínea c)»  
Alínea c) of n.º 3 is «[Revogada.]», so n.º 6 can never apply. N.º 5 likewise still refers to the revoked subalínea i).  
Lean: [`Law/Acts/DL_18_2008/P004.lean`](Law/Acts/DL_18_2008/P004.lean): `n6_sem_aplicacao`

### References that point to the wrong place

**12. The benefit for cooperatives' education reserve cites the auditor**  
[EBF, art. 66-A n.º 7](https://diariodarepublica.pt/dr/legislacao-consolidada/decreto-lei/1989-34554075-185435100) · [Código Cooperativo, art. 70](https://diariodarepublica.pt/dr/legislacao-consolidada/lei/2015-70147380-70148955) · [art. 97](https://diariodarepublica.pt/dr/legislacao-consolidada/lei/2015-70147380-70149084)  
«reserva para educação e formação cooperativas, prevista no artigo 70.º»  
Art. 70 of the current Código Cooperativo is about the statutory auditor. The reserve is in art. 97.  
Lean: [`Law/Acts/DL_215_1989/P003.lean`](Law/Acts/DL_215_1989/P003.lean): `remissao_codigo_cooperativo`

**13. Donation receipts cite company reorganisations**  
[EBF, art. 66 n.º 1 a)](https://diariodarepublica.pt/dr/legislacao-consolidada/decreto-lei/1989-34554075-106492378) · [art. 60](https://diariodarepublica.pt/dr/legislacao-consolidada/decreto-lei/1989-34554075-131546737) · [art. 61](https://diariodarepublica.pt/dr/legislacao-consolidada/decreto-lei/1989-34554075-1159764975)  
«o donativo é concedido sem contrapartidas, de acordo com o previsto no artigo 60.º»  
Art. 60 covers company reorganisations. The notion of donation is in art. 61.  
Lean: [`Law/Acts/DL_215_1989/P003.lean`](Law/Acts/DL_215_1989/P003.lean): `remissao_donativo`

**14. An economic activity code in the wrong section**  
[EBF, art. 36-A n.º 7 g)](https://diariodarepublica.pt/dr/legislacao-consolidada/decreto-lei/1989-34554075-1000777574)  
«NACE Rev. 2, secção J, divisão 94»  
In the article's own list, section J covers divisions 58 to 63. Division 94 can only fit section R or S.  
Lean: [`Law/Acts/DL_215_1989/P002.lean`](Law/Acts/DL_215_1989/P002.lean): `divisao94_fora_de_J`

**15. The minimum capital reference leads to the one-cent share**  
[CSC, art. 279 n.º 2](https://diariodarepublica.pt/dr/legislacao-consolidada/decreto-lei/1986-34443975-67618078) · [art. 276 n.ºs 3 and 5](https://diariodarepublica.pt/dr/legislacao-consolidada/decreto-lei/1986-34443975-67618076)  
«o capital mínimo prescrito no n.º 3 do artigo 276.º»  
N.º 3 is now the minimum value of a share, 1 cent. The 50 000 € minimum capital is in n.º 5.  
Lean: [`Law/Acts/DL_262_1986/P005.lean`](Law/Acts/DL_262_1986/P005.lean): `remissao279`

**16. Registered consignees: wrong article of the new Code**  
[DL 73/2010, art. 2 n.º 2](https://diariodarepublica.pt/dr/legislacao-consolidada/decreto-lei/2010-34478675-49725175) · [CIEC, art. 28](https://diariodarepublica.pt/dr/legislacao-consolidada/decreto-lei/2010-34478675-205641635)  
«estatuto de destinatário registado, previsto no artigo 26.º do CIEC»  
Art. 26 is about production tax warehouses. The status is in art. 28.  
Lean: [`Law/Acts/DL_73_2010/P001.lean`](Law/Acts/DL_73_2010/P001.lean): `remissao_artigo26`

**17. Corporate tax annulments cite the limits on deductions**  
[CIRC, art. 103 n.º 1 a)](https://diariodarepublica.pt/dr/legislacao-consolidada/lei/2014-64205634-64210760) · [art. 90 n.ºs 9 to 12](https://diariodarepublica.pt/dr/legislacao-consolidada/lei/2014-64205634-185585834)  
«correção da liquidação nos termos dos n.os 9 e 10 do artigo 90.º»  
N.ºs 9 and 10 now limit deductions and correct nothing. The corrections are in n.ºs 11 and 12.  
Lean: [`Law/Acts/Lei_2_2014/P004.lean`](Law/Acts/Lei_2_2014/P004.lean): `annulment_crossref_stale`

**18. Inventory proceedings: references off by one paragraph**  
[CPC, art. 1102 n.º 1 b) and c)](https://diariodarepublica.pt/dr/legislacao-consolidada/lei/2013-34580575-124780430) · [art. 1097](https://diariodarepublica.pt/dr/legislacao-consolidada/lei/2013-34580575-124780425)  
«relação de bens nos termos da alínea c) do n.º 2 artigo 1097.º»  
N.º 2 c) identifies the interested persons. The list of assets is in n.º 3 c), and the sworn undertaking in n.º 3 e).  
Lean: [`Law/Acts/Lei_41_2013/P005.lean`](Law/Acts/Lei_41_2013/P005.lean): `remissoes1102_erradas`

## Depends on the reading

These follow from the literal wording. A court could reasonably read the text another way, and each entry says how.

**19. False testimony: taking an oath lowers the minimum penalty**  
[Código Penal, art. 360 n.ºs 1 and 3](https://diariodarepublica.pt/dr/legislacao-consolidada/decreto-lei/1995-34437675-49721475)  
Without an oath, the penalty is 6 months to 3 years. After an oath and a warning it is «até 5 anos», with no stated minimum, so the general one-month minimum applies. The maximum rises and the minimum falls.  
Other reading: the minimum of n.º 1 also applies after the oath, and only the maximum changes.  
Lean: [`Law/Acts/DL_48_1995/P008.lean`](Law/Acts/DL_48_1995/P008.lean): `juramento_baixa_minimos`

**20. Cash payments of exactly 3 000 €**  
[LGT, art. 63-E n.º 1](https://diariodarepublica.pt/dr/legislacao-consolidada/decreto-lei/1998-34438775-108042206) · [RGIT, art. 129 n.º 3](https://diariodarepublica.pt/dr/legislacao-consolidada/lei/2001-34474475-172792240)  
The LGT forbids cash for amounts «iguais ou superiores» to 3 000 €; the RGIT fines only transactions that «excedam» the limit. Exactly 3 000 € is forbidden but not fined by that paragraph.  
Other reading: the «limit» of the RGIT is the highest amount that the law allows in cash, so 3 000 € already exceeds it.  
Lean: [`Law/Acts/Lei_15_2001/P003.lean`](Law/Acts/Lei_15_2001/P003.lean): `numerario_no_limite_exato`

**21. Night teleworkers have no valid time for a safety visit**  
[Código do Trabalho, art. 170-A n.º 4](https://diariodarepublica.pt/dr/legislacao-consolidada/lei/2009-34546475-175393757)  
The visit must be «entre as 9 e as 19 horas, dentro do horário de trabalho». For someone who works only outside 9:00 to 19:00, no moment satisfies both.  
Other reading: the two conditions are not cumulative for someone who never works in those hours, and the time is the one «previamente acordado».  
Lean: [`Law/Acts/Lei_7_2009/P002.lean`](Law/Acts/Lei_7_2009/P002.lean): `semJanelaSST`

**22. Contested divorce: a reference not updated after new paragraphs were inserted**  
[CPC, art. 931 n.º 7](https://diariodarepublica.pt/dr/legislacao-consolidada/lei/2013-34580575-206194881)  
N.º 7 still cites «os n.os 3 e 4» for the agreement to divorce by mutual consent, which is now in n.ºs 5 and 6.  
Other reading: the reference is to the present n.ºs 5 and 6, and the rule works as before.  
Lean: [`Law/Acts/Lei_41_2013/P004.lean`](Law/Acts/Lei_41_2013/P004.lean): `art931_remissao_inverte`

**23. Killing a companion animal: the owner's complaint lowers the minimum**  
[Código Penal, art. 387 n.º 1](https://diariodarepublica.pt/dr/legislacao-consolidada/decreto-lei/1995-34437675-140550688) · [art. 212](https://diariodarepublica.pt/dr/legislacao-consolidada/decreto-lei/1995-34437675-106555901)  
Art. 387 yields to a more severe penalty. With a complaint, criminal damage (up to 3 years) applies instead: the maximum rises, but the minimum falls from 6 months to 1 month.  
Other reading: the minimum of art. 387 is kept, or «more severe» does not mean the higher maximum.  
Lean: [`Law/Acts/DL_48_1995/P009.lean`](Law/Acts/DL_48_1995/P009.lean): `queixa_baixa_minimo_morte`

**24. Possession taken by violence: the claim can expire before possession is lost**  
[Código Civil, art. 1267 n.º 2](https://diariodarepublica.pt/dr/legislacao-consolidada/decreto-lei/1966-34509075-49905375) · [art. 1282](https://diariodarepublica.pt/dr/legislacao-consolidada/decreto-lei/1966-34509075-49907075)  
The dispossessed person keeps possession until one year after the violence ends, but the action to recover it lapses one year after the taking.  
Other reading: the taking lasts while the violence lasts, so the year to sue also starts when the violence ends.  
Lean: [`Law/Acts/DL_47344_1966/P003.lean`](Law/Acts/DL_47344_1966/P003.lean): `posse_sem_acao`

**25. Refund of contributions at a rate of zero or less**  
[Código Contributivo, art. 266](https://diariodarepublica.pt/dr/legislacao-consolidada/lei/2009-34514575-43572275)  
The 8,5 % refund rate is reduced by the whole gap to the general rate (34,75 %), with no floor. At a global rate of 26,25 % or less, nothing is refunded.  
Other reading: «essa diferença» is not the whole gap between the two global rates, or the refund does not apply in the regimes with those rates.  
Lean: [`Law/Acts/Lei_110_2009/P003.lean`](Law/Acts/Lei_110_2009/P003.lean): `reembolso_positivo_iff`

## All reviewed findings

Every claim, with the reviewer's verdict and reasoning, is in [`results/acts_reviews.jsonl`](results/acts_reviews.jsonl).
