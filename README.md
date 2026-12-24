# pt_lean

A Lean 4 formalization of Portuguese legislation, from the official consolidated texts of the Diário da
República (DRE), snapshot 2026-12-09.

## Progress: every article done

`████████████████████` All 45 060 in-force articles with formal content (a deadline, rate, amount, penalty, majority or
threshold) are done, as of 2026-12-16: 36 316 formalized in Lean, 1 606 reviewed and found to have nothing to compute, and
the rest either only amend another act or are superseded copies. Only the first 75 of 2 224 batches have had the
independent review.

- **[New issues found in the law](ISSUES.md)**, with links to the articles in the Diário da República
- **[Every claim](results/FINDINGS_ACTS.md)** from the article-by-article round (1 191, of which 63 not reviewed)
- **[Video](video/pt_lean_21.mp4)** (52 s, in Portuguese) and its [description](video/DESCRIPTION.md)

The repository has two layers:

| Layer | What it is | Lean proves |
|---|---|---|
| `Law/` | **Substantive formalization**: rates, formulas, deadlines and conditions written as Lean definitions | properties of the rules themselves, for *all* incomes / prices / dates (monotonicity, cliffs, table consistency, which reading of ambiguous text is coherent) |
| `PtLaw/` + `Gen/` | Statutory linter over a citation graph | only that the extracted metadata satisfies the lookups Python already ran (dead references, stale numbering, …). Useful as a scanner; it formalizes no legal content |

## `Law/`: the formalization

Pure Lean 4 core (no Mathlib). Money is integer cents and rates are integer milli-percent (1 % = 1000), so
every statutory number is exact and `omega`/`decide` are complete for the linear facts involved. Every
definition cites its source as `Source: <act> [ctx] art. N n.º k (vigor …)`, transcribed from
`data/dre.sqlite3` (`python3 tools/show_article.py "<act>" <ctx>:<art>`). Each module's header lists what it
formalizes, its findings (with theorem names) and what it leaves out.

    lake build Law        # 97 modules by subject, 6 039 stated theorems; no sorry / axiom / native_decide

Each of these 97 modules was audited by an independent reviewer: numbers checked against the DB, vacuous or
definitional "findings" removed or relabelled, undisclosed modelling choices documented.

### `Law/Acts/`: article by article

This round went through the acts one article at a time, in batches (`tools/FORMALIZING.md`): 2 200 modules and about
34 000 more theorems, one folder per act. `Law.lean` does not import them yet, so name them in the build:

    lake env lean Law/Acts/Lei_7_2009/P001.lean     # one module
    lake build Law $(find Law/Acts -name '*.lean' | LC_ALL=C grep -v '[^ -~]' | sed 's/\.lean$//; s#/#.#g')   # everything with an ASCII name
    python3 tools/coverage.py                       # progress over the whole corpus
    python3 tools/coverage.py --act "DL 287/2003"   # open articles of one act

State on 2026-12-17:

- All 2 200 modules compile, with no `sorry`, `axiom` or `native_decide`. Lake cannot name the 10 modules in the three
  folders with accented names (`Regimento_da_Assembleia_da_República_1_2023`, …), so the build command below skips
  them; compile those with `lake env lean <file>`.
- 75 batches have had the independent review, which made 232 corrections. The other 2 149 have not had it, so expect
  transcription errors in them. This fork reviewed 18 of those whole, and single findings in 810.
- On 2026-12-24 the list has 1 191 claims about the law, 63 of them not reviewed; see
  [`results/REPORT_ACTS.md`](results/REPORT_ACTS.md) for their kinds and
  [`results/FINDINGS_ACTS.md`](results/FINDINGS_ACTS.md) for the list.

| Module | Law |
|---|---|
| `Law/CRP/*.lean` | Constitution: majorities, veto override, revision limits, presidential election, dissolution windows, state of exception, referendum, promulgation, Constitutional Court, Government |
| `Law/Civil/GeralObrigacoes.lean` | Código Civil: prescrição and caducidade (298–333), capacity, usury (559-A, 1146), cláusula penal, solidarity |
| `Law/Civil/ReaisContratos.lean` | Código Civil: usucapião, propriedade horizontal, arrendamento urbano (1064–1113) |
| `Law/Civil/FamiliaSucessoes.lean` | Código Civil: legítima, legal succession shares (2133–2157), inofficiosity, matrimonial regimes |
| `Law/Processo/Civil.lean` | CPC + LOSJ: alçadas, appeal admissibility (629), late-act fines (139), process forms |
| `Law/Processo/Penal.lean` | CPP: prisão preventiva (202, 215), procedural forms, deadlines |
| `Law/Processo/Administrativo.lean` | CPA (+ CPTA): business-day deadlines, decision, tacit approval, audiência, appeals |
| `Law/Penal/Frames.lean` | Código Penal general part (41, 47, 50, 58, 73, 77, 118–122) checked against **every** penalty frame in the corpus (`tools/gen_penal_frames.py`) |
| `Law/Penal/Especial.lean` | Código Penal special part: qualified/privileged pairs, art. 202 value thresholds, attempt punishability |
| `Law/Coimas/Frames.lean` | RGCO arts. 17–19 checked against **every** coima frame in the corpus (`tools/gen_coimas.py`) |
| `Law/Prazos/Counting.lean` | Counting of periods: CC 279/296, CPA 87, CPC 138, judicial holidays |
| `Law/Prazos/Corpus.lean` | 79 021 extracted deadlines (`tools/gen_prazos.py`; full list in `results/prazos_corpus.tsv`, the 2 128 the theorems use in Lean) |
| `Law/Majorias/Votes.lean`, `Law/Idades/Ages.lean` | Voting majorities and age thresholds across the corpus |
| `Law/Estrada/Codigo.lean` | Código da Estrada: speed bands, alcohol, infraction classes, points licence |
| `Law/Societario/CSC.lean` | CSC: capital, legal reserve, loss of half the capital (35), distributions, meeting majorities |
| `Law/Publico/Contratos.lean` | CCP: procedure thresholds, payment terms, penalties, guarantees |
| `Law/Publico/FinancasLocais.lean` | Lei das Finanças Locais: debt limits, municipal funds, derrama |
| `Law/Eleicoes/Hondt.lean` | Lei eleitoral da AR: D'Hondt (max–min characterisation, uniqueness, ties), seat map |
| `Law/IRS/Rates.lean`, `Law/IRS/MinimoExistencia.lean`, `Law/IRS/Deducoes.lean` | CIRS arts. 25, 53, 68–72, 78–78-F, IRS Jovem |
| `Law/IRC/Rates.lean`, `Law/IRC/Base.lean` | CIRC rates, derrama, losses (52), autonomous taxation (88), interest cap (67) |
| `Law/IVA/Rates.lean`, `Law/IVA/Regimes.lean` | CIVA rates, exemption regime (53–58), pro rata, regularisations |
| `Law/IMT/Rates.lean` | CIMT arts. 9, 12, 17 |
| `Law/Fiscal/Patrimonio.lean` | CIMI (VPT, rates, IMI familiar), AIMI, IUC |
| `Law/Fiscal/Selo.lean` | Imposto do Selo and the TGIS |
| `Law/Fiscal/RGIT.lean` | RGIT: crime thresholds, coimas, reductions for voluntary payment |
| `Law/LGT/Deadlines.lean` | LGT arts. 45–49, 57; CC 279, 326; CPPT 20 |
| `Law/EBF/Sunset.lean` | EBF arts. 2, 3 and the extension/revocation acts (`tools/gen_ebf_sunset.py`) |
| `Law/Trabalho/*.lean` | Código do Trabalho: compensation, notice, leave, working time and overtime |
| `Law/SegSocial/*.lean` | Código Contributivo: contribution rates; self-employed |
| `Law/Fiscal/CPPT.lean` | CPPT: impugnação/reclamação/oposição deadlines, guarantees (169, 199), instalments (196–200), sales (248–256) |
| `Law/Fiscal/CIEC.lean` | Excise duties: beer bands, alcohol, tobacco minimum tax, ISP |
| `Law/Fiscal/Jogo.lean` | Lei do Jogo: special gaming tax by zone and quinquennium, sanctions |
| `Law/Financeiro/RGICSF.lean`, `Law/Financeiro/CVM.lean` | Qualifying holdings, takeover bids, squeeze-out, coima frames |
| `Law/Financeiro/SegurosFundos.lean`, `Law/Financeiro/Branqueamento.lean` | Insurance and pension-fund regimes (compared); anti-money-laundering thresholds and frames |
| `Law/Insolvencia/CIRE.lean` | CIRE: PER/PEAP and plan majorities, ranking, look-back, qualification |
| `Law/Concorrencia/Lei19_2012.lean` | Merger notification thresholds, fines, leniency |
| `Law/Trabalho/LTFP.lean` | Public-sector labour law, compared with the Código do Trabalho |
| `Law/SegSocial/AcidentesTrabalho.lean`, `Law/SegSocial/Desemprego.lean` | Work-accident pensions; unemployment benefit periods and amounts |
| `Law/Estrangeiros/Lei23_2007.lean` | Visa and residence-permit chains, blue card, entry bans, crimes |
| `Law/Eleicoes/PresidenteRegioes.lean`, `Law/Eleicoes/ReferendoLocal.lean` | Presidential and regional elections; local and national referendums |
| `Law/Penal/ExecucaoPenas.lean`, `Law/Penal/JusticaMilitar.lean`, `Law/Penal/Antieconomicas.lean` | Prison leave vs parole milestones; military crimes; DL 28/1984 crimes |
| `Law/Armas/Lei5_2006.lean` | Weapons classes, licences, crimes |
| `Law/Justica/Magistrados.lean` | Judges' and prosecutors' statutes (EMJ vs EMP) |
| `Law/Militar/EMFAR.lean` | Military statute (DL 90/2015): rank ladder, age limits |
| `Law/PropriedadeIndustrial/CPI.lean` | Patents, utility models, designs, marks: terms and renewals |
| `Law/Desporto/Antidopagem.lean` | Anti-doping ineligibility periods |
| `Law/Urbanismo/RJUE.lean` | Building-permit deadline chains to tacit approval |
| `Law/Comunicacoes/Lei16_2022.lean` | Electronic communications: early-termination charge cap |
| `Law/IRS/Incidencia.lean` | CIRS incidence, mais-valias, residence, simplified regime, withholding, payments on account, deadlines |
| `Law/IRC/Regimes.lean` | CIRC transparency, impairments, depreciation, RETGS, mergers, double-taxation credit, payments |
| `Law/EBF/Beneficios.lean` | EBF substantive benefits: funds, PPR, patronage majorations, rehabilitation, interior |
| `Law/Fiscal/CIVA_LGT.lean` | CIVA and LGT remainder: deadlines, refunds, binding rulings, art. 89-A wealth table |
| `Law/Trabalho/Parentalidade.lean`, `Cessacao.lean`, `Coletivo.lean`, `Contraordenacoes.lean` | Código do Trabalho: parenthood and minors, lay-off and dismissal procedures, collective relations and strikes, art. 554 coimas (+ Lei 107/2009) |
| `Law/Processo/Declarativo.lean`, `Executiva.lean`, `Recursos.lean` | CPC: declarative procedure and interim relief, enforcement and seizure limits, appeals and special procedures |
| `Law/Processo/Penal2.lean`, `Penal3.lean` | CPP: coercive measures and habeas corpus; inquiry, special procedures, appeals, execution |
| `Law/Processo/Trabalho.lean` | Código de Processo do Trabalho |
| `Law/Civil/Familia2.lean`, `Obrigacoes2.lean` | Código Civil remainder: marriage, divorce, parentage, adoption, wills; associations, privileges, contracts, condomínio |
| `Law/Financeiro/GestaoAtivos.lean` | Regime da Gestão de Ativos (DL 27/2023) |
| `Law/Energia/SEN.lean` | Electricity system (DL 15/2022) |
| `Law/Profissoes/Ordens.lean` | OROC, OSAE and Ordem dos Advogados statutes compared |
| `Law/Saude/Medicamento.lean` | Estatuto do Medicamento |
| `Law/Penal/RegulamentoPrisional.lean` | Prison regulation (DL 51/2011) against the CEPMPL |
| `Law/Educacao/RJIES.lean` | Higher-education institutions: council composition and quotas |
| `Law/Coimas/Ambiente.lean` | Environmental contraordenações (Lei 50/2006) |
| `Law/Urbanismo/Expropriacoes.lean` | Código das Expropriações |
| `Law/CRP/LeiTribunalConstitucional.lean` | Lei do Tribunal Constitucional |

### Selected findings (each a proved theorem)

From the 97 modules by subject. The newest ones, with links to the law, are in [ISSUES.md](ISSUES.md).

- **CIRS 68 n.º 2** still says "superior a 8059 €" while the first bracket ends at 8 342 €: the average-rate
  method is undefined on (8 059, 8 342] (`avgMethodLiteral_none_iff`). Because column B is rounded, the
  statutory method is not monotone: 2 cents more income lowers tax at four thresholds (`avgTax_not_monotone`).
- **CIRS 69**: joint taxation never costs more than separate, also with the 68-A surcharge
  (`irsJoint_le_separate`), and can erase the surcharge entirely (`joint_kills_surcharge`).
- **CIRS 70**: of the readings of the garbled n.º 3 formula for `L`, only "÷ 3,6" makes the abatement
  continuous (`jumpL_zero_iff`); the n.º 4 a) cutoff creates a poverty trap exactly when IAS ≤ 519,42 €
  (`cliff_iff`).
- **CIMT 17**: one cent above 660 982 € costs +543,67 € (table a) and +13 223,48 € for young buyers (table b);
  one cent above 1 150 853 € costs +17 262,80 €. Rounded averages make the statutory tax fall with price at
  some thresholds; table a) ≤ c) for every price (`a_le_c`).
- **CIRC 87-A**: thresholds must be read on taxable profit; the "excess" reading leaves a 60 000 € cliff.
- **LGT**: prescription always ends at least ~3 years after caducity; the literal art. 46 n.º 1 reading has a
  cliff (one day over the inspection limit loses the whole suspension); without 49 n.º 3, prescription is
  unbounded.
- **EBF 3**: of the 13 benefits flagged earlier, 20, 20-A, 43-A, 44-A, 44-B and 51 have lapsed under every
  reading; 58 was extended to 31-12-2026 by Lei 20/2023 (correcting `results/ebf_sunset.md`); 16 articles
  shown in force were expressly revoked.
- **Código do Trabalho 366**: the 240 × RMMG cap is redundant under every reading (`globalCap_eq`), and the
  global cap can never bind for fixed-term contracts (`fixedTerm_cap_dead_letter`).
- **Código Contributivo**: every regime's employer + worker shares add up, but no exact per-risk cost vector
  reproduces the reduced rates (`no_exact_cost_model`); a 1-cent wage rise can lower a multi-activity
  worker's total contributions (art. 157).

- **Código Penal 77**: six current frames allow a fine above 900 days (Lei 37/2011 art. 34, DL 130/2015 art.
  21, RGIT arts. 97 and 105 n.º 5); read literally, the concurso frame then has min > max
  (`current_fine_over900_breaks_77`). Art. 121 n.º 3 is not monotone: a 23-month special period gets a longer
  absolute limit than the ordinary 2-year one (`limit121_inversion`).
- **Código Penal special part**: art. 147 (aggravated by result) has lower maxima than art. 137 in two cases
  (`inversion_147_vs_137`).
- **CPC 629 / LOSJ 44**: appeal admissibility is monotone in value and sucumbência; exact cliffs at the
  5 000 € / 30 000 € alçadas and at half the alçada (`cliff_alcada`, `cliff_sucumbencia`).
- **CCP 27**: with art. 27-A revoked, art. 27 n.º 3 inverts the procedure ladder for some contracts
  (`art27_inverts_ladder`).
- **CSC 35 vs 95**: read literally, the half-capital-loss rule conflicts with the capital-reduction rule
  (`art35b_conflicts_art95_A`).
- **AIMI 135-F**: the two readings of the joint-taxation base differ by up to exactly 4 800 €
  (`aimi_readings_gap_max`); joint ≤ separate always (`aimiJoint_le_separate`).
- **Lei das Finanças Locais 52**: on the minimum adjustment path an over-indebted municipality never returns
  to compliance (`art52_minPath_never_complies`).
- **Lei eleitoral da AR**: D'Hondt is characterised as the unique max–min allocation (`hondt_maxmin`,
  `hondt_unique`); the law has no tie-break for the last seat between lists with equal votes.
- **Deadlines corpus**: 423 "seis meses" deadlines sit exactly where CPA 87 d) and CPC 138 n.º 1 split;
  DL 138/2019 art. 62 n.º 2 "amplia" PJ reporting periods that it actually shortens (`pj_ampliacao_encurta`).

- **CPPT**: the instalment-plan guarantee (199 n.º 6) exceeds the general guarantee for 150-instalment plans
  at any rate ≥ 2,1 % (`gInst_gt_gGen_long`); arts. 169 n.º 3 and 198-A disagree exactly at 5 000 € / 10 000 €
  (`threshold_mismatch_169_198A`); the deposit required at a sale is not monotone in the price
  (`deposit_nonmono`).
- **CIRE 17-F**: the creditor-category rule read on its own is not monotone (`cat_standalone_not_monotone`);
  abstaining can help a plan pass (`perB_no_vote_helps`).
- **DL 28/1984 art. 32**: the negligent variant can be punished more heavily than the intentional one
  (`neg_inversion_32`). **Justiça Militar 79/80**: qualified damage has a lower maximum than base damage
  (`dano_qualificado_inversion`).
- **Antidopagem 81**: every admissible second sanction (≥ 29 years) exceeds the fixed 25 years for a third
  violation (`second_exceeds_third`).
- **EMJ vs EMP**: two independently written encodings of the judges' and prosecutors' disciplinary regimes
  coincide in every table (`frames_emj_eq_emp`, `presc_emj_eq_emp`, …).

- **CIRS**: the art. 60 n.º 3 extended filing deadline always falls after the art. 77 a) liquidation
  deadline (`ext60_after_liquidation`); read literally, art. 5 n.º 3 gives no exclusion to an insurance
  redemption at exactly 96 months but 1/5 at 95 (`insurance_strict_not_mono`); several art. 10 cross-references
  point to renumbered paragraphs (`stale_refs`).

### Coverage

Measured by `tools/coverage.py` over every article in force in the consolidated diplomas. An article counts as formalized
when a `Source:` line in `Law/` cites it, and as reviewed when `results/triage/` records why it has nothing to compute.

| Articles with formal content | 45 060 | 100 % |
|---|---:|---:|
| Formalized in Lean | 36 316 | 80,6 % |
| Reviewed, nothing to compute | 1 606 | 3,6 % |
| **Done** | **37 922** | **84,2 %** |
| Only amend another act (counted there) | 1 709 | 3,8 % |
| Superseded copies of another text | 5 429 | 12,0 % |
| Open | 0 | 0 % |

No act has open articles left, and 3 318 of the 3 603 acts with formal content have at least one formalized article.

These figures are not comparable with the 5,4 % reported earlier, which used another method and a smaller denominator.
The corpus generators also add shallow coverage of every penalty frame, coima frame and numeric deadline.

### Limits

Lean proves properties of the rules *as transcribed*. Transcription was checked by independent review against
the DB, but extraction, eligibility predicates (e.g. "is an SME") and parameters outside the DB (IAS, RMMG) are
inputs, not formalized. Where the statute does not say how to round, values are kept exact.

## Linter pipeline (`PtLaw/`, `Gen/`)

    python3 tools/dre_api.py catalog                 # DRE sitemap -> data/dre_api/catalog.jsonl
    python3 tools/dre_api.py fetch --limit 100000    # consolidated texts -> data/dre_api/diplomas/
    python3 tools/dre_articles.py                    # -> data/dre.sqlite3 (acts, article fragments)
    python3 tools/dre_refs.py                        # cross-references
    python3 tools/gen_lean.py                        # -> Gen/Acts, Gen/Findings, results/findings.jsonl
    lake build Gen                                   # kernel-checks every finding

- `PtLaw/Basic.lean`: the citation-graph model and predicates.
- `Gen/`: one theorem per finding.
- `results/REPORT.md`: the findings report.

## License

[MIT](LICENSE). This covers the code, formalization and reports in this repository, not the legislative texts under
`data/`, which come from the Diário da República.
