import Law.Common
import Law.Prazos.Counting

/-!
# Varios — batch 1867

## Articles formalized
* DL 126-B/2011 [decreto] art. 19 (60-day deadline for the MAI organic diplomas; old rules apply meanwhile).
* DL 3/2012 [decreto] arts. 3-A, 6, 6-A, 7 (GNS: recruitment and service commission of the director-general
  and deputies; staff commission, pay band, authorisation, training indemnity; CNCS staff: 70 % cap on
  non-public workers, qualifications, pay levels, durations, automatic renewal; remuneration equiparação).
* DL 143/2012 [corpo] art. 14 (IEFP middle management pay as a percentage of the board member's pay).
* DL 71/2013 [decreto] art. 6 (transitional option for the IVA de caixa regime and exigibility of carried-over
  invoices).
* DL 86/2016 [decreto] art. 9 (transfer of pending cases to the new juízos).
* DL 27/2016 [corpo] arts. 2, 4, 6 (dairy/pig credit lines: eligibility, per-head amounts and cap, loan terms).
* DL 64/2018 [corpo] arts. 3, 5, 10, 13 (family farming: definition, recognition requirements, CNAF deadline
  and meetings, entry into force).
* DL 171/2026 [corpo] arts. 16, 17 (report to the Commission; entry into force and staggered effects).
* Lei 11/1996 [corpo] arts. 5, 5-A (pay of full-time parish council presidents; representation expenses).

Triaged (`organisational`): DL 126-B/2011 arts. 8, 9, 10, 11 (missions and attributions of ANPC, ANSR, SG,
IGAI). Triaged (`reference-only`): DL 3/2012 art. 13 (points to the annexed map of senior posts).

## Modelling choices and readings
* DL 27/2016 art. 4 n.º 1 a) "com idade superior a 24 meses" is read from the day of birth to the
  day of the request, from date to date (DL 47344/1966 [anexo] art. 279 c)): from the day after the
  one on which the 24 months end.
* Rates are milli-percent (`Rate`), money cents; percentage pay is kept exact (`scaled`, 10⁻⁵ cent).
* Dates read from the DB: DL 71/2013 publication 2013-05-30, effects 2013-10-01 (art. 8, art. 6 n.º 1
  excepted); DL 64/2018 publication 2018-08-07, entry into force 90 days later (art. 13); DL 171/2026
  publication 2026-08-26. DL 126-B/2011 has no entry-into-force article in the DB: its date is a parameter.
* DL 3/2012 art. 3-A n.º 4: the outcome depends only on whether renewal was expressly manifested; the
  "até 30 dias antes" communication deadline is a separate predicate (the text attaches no sanction to a
  late communication). Art. 6-A n.º 10: the commission ends only on a notice given at least 30 days before
  its term; any other case (no notice, late notice) renews.
* DL 71/2013 art. 6 n.º 2 b) "12.º mês posterior à data de produção de efeitos": counted in calendar months
  from October 2013, giving October 2014.
* DL 86/2016 art. 9 n.º 2 b): the 30-day limit ("apresentado até 30 dias") qualifies the requerimento only;
  the judge's own initiative is not time-limited. Same for the despachos of c) and d).
* DL 27/2016 art. 4 n.º 2: the € 15 000 cap is "expressos em equivalente subvenção-bruto", so it bounds the
  grant-equivalent (an input), not the nominal credit.
* DL 64/2018 art. 5 n.º 1 a) "idade superior a 18 anos": two readings (completed 18 years vs older than 18
  completed years); `idade_leituras_diferem_aos_18` gives the only case where they differ. The 4th IRS
  bracket value of n.º 1 b) is a parameter. Labour is measured in UTA (any common unit, `Nat`).
* Judgment facts ("reconhecida idoneidade", "competência técnica", "elevada competência profissional") are
  `Bool` inputs.

## Theorems
* `renovacao_defaults_opostos` (DL 3/2012 art. 3-A n.º 4 vs art. 6-A n.º 10: silence ends the director's
  commission, but renews the CNCS worker's).
* `cncs_niveis_fora_banda_geral` (art. 6-A n.º 4 vs art. 6 n.º 5), `cncs_niveis_ordenados`.
* `iefp_primeiro_grau_acima_segundo` (DL 143/2012 art. 14).
* `opcao_caixa_termina_vespera_efeitos`, `exigibilidade_transitoria_limite` (DL 71/2013 art. 6).
* `tesouraria_primeira_amortizacao_antes_termo` (DL 27/2016 art. 6).
* `cinquenta_por_cento_nao_basta` (DL 64/2018 art. 3 c) vs art. 5 n.º 2 b)).
* `dl64_vigor_data`, `cnaf_prazo_data`.
* `efeitos_13C_retroativos` (DL 171/2026 art. 17 n.º 2 a)).
* `remuneracao_lacunas` (Lei 11/1996 art. 5 n.º 1), `abono_art7_sem_lacunas`.

## Findings
* Lei 11/1996 art. 5 n.º 1: the brackets are "mais de 20000", "mais de 10000 e menos de 20000", "mais de 5000
  e menos de 10000", "menos de 5000": a parish with exactly 5 000, 10 000 or 20 000 electors falls in no
  bracket, so the base pay of its full-time president is undetermined (`remuneracao_lacunas`). The sister
  art. 7 n.º 1 uses "20000 ou mais" and "Restantes" and has no gap (`abono_art7_sem_lacunas`).

## Notes (not findings)
* DL 64/2018 art. 5 n.º 2 b) accepts family labour "igual ou superior a 50 %", but the same n.º 2 requires the
  holding to be an "exploração agrícola familiar", which art. 3 c) defines as family labour of "mais de 50 %".
  Exactly 50 % therefore fails (`cinquenta_por_cento_nao_basta`); the "igual" in n.º 2 b) is dead.
* DL 3/2012 art. 6-A mixes "CNCS" and "CNCSeg" for the same centre. Art. 6 n.º 5 (levels 39–47 for all GNS
  staff in commission) and art. 6-A n.º 4 (CNCS levels 27–64, all in commission per n.º 7) overlap; the special
  rule of art. 6-A governs. Art. 6 n.º 3 allows 2 or 3 years, art. 6-A n.º 8 also 1 year (special rule).
* DL 171/2026 art. 17 n.º 2 a) gives CVM art. 13.º-C n.ºs 1–2 effects from 2026-07-10, before publication
  (2026-08-26); n.º 2 b) lists the whole art. 13.º-C from 2028-01-10. Read as a) special for n.ºs 1–2.
* Lei 11/1996 art. 5 n.º 2 points to art. 4, which the DB marks as revoked.
* Spent transitional rules formalized anyway: DL 126-B/2011 art. 19, DL 71/2013 art. 6, DL 86/2016 art. 9,
  DL 64/2018 art. 10 n.º 5.

## Left out
* DL 64/2018 art. 3 a), b), d)–g) (pure definitions without threshold, used only as inputs);
  DL 3/2012 art. 7 n.ºs 1–4 (duties and incompatibility regimes by reference); DL 64/2018 art. 10 n.ºs 1–4, 6,
  8 (composition, invitations, logistics).
-/

namespace Law.Acts.Varios.P1867
open Law

/-! ## DL 126-B/2011 art. 19 -/

/-- Source: DL 126-B/2011 [decreto] art. 19 n.º 1 (vigor 1900-01-01). The organic diplomas of the merged and restructured MAI services must be approved within 60 days of entry into force (`vigor` is a parameter). -/
def mai_prazoOrganicas (vigor : Date) : Date := Date.addDays vigor 60

/-- Source: DL 126-B/2011 [decreto] art. 19 n.º 1 (vigor 1900-01-01). Whether an organic diploma approved on `aprov` met the deadline. -/
def mai_organicaTempestiva (vigor aprov : Date) : Bool := aprov ≤ mai_prazoOrganicas vigor

/-- Which rules govern a MAI service. -/
inductive RegimeOrganico | anterior | novaOrganica
  deriving DecidableEq, Repr

/-- Source: DL 126-B/2011 [decreto] art. 19 n.º 2 (vigor 1900-01-01). Until its new organic diploma enters into force, a service keeps its previous rules (whether or not the 60-day deadline was missed). -/
def mai_regime (vigorOrganica : Option Date) (d : Date) : RegimeOrganico :=
  match vigorOrganica with
  | some v => if v ≤ d then .novaOrganica else .anterior
  | none => .anterior

/-! ## DL 3/2012 (GNS) -/

/-- Senior posts of the GNS. -/
inductive CargoGNS | diretorGeral | subdiretorGeral
  deriving DecidableEq, Repr

/-- Source: DL 3/2012 [decreto] art. 3-A n.º 1 (vigor 1900-01-01). Minimum years since the degree, at the date of appointment: 12 for the director-general, 8 for a deputy. -/
def anosLicenciaturaMin : CargoGNS → Nat
  | .diretorGeral => 12
  | .subdiretorGeral => 8

/-- Source: DL 3/2012 [decreto] art. 3-A n.º 1 (vigor 1900-01-01). Eligibility: graduate, recognised good standing, technical competence and experience (judgment inputs), degree completed at least the minimum years before appointment; public-service link irrelevant. -/
def gns_recrutavel (c : CargoGNS) (licenciado idoneo competente experiente : Bool)
    (anosDesdeLicenciatura : Nat) : Bool :=
  licenciado && idoneo && competente && experiente && decide (anosLicenciaturaMin c ≤ anosDesdeLicenciatura)

/-- Source: DL 3/2012 [decreto] art. 3-A n.º 3 (vigor 1900-01-01). Service commission of three years, renewable for equal periods. -/
def gns_duracaoComissaoAnos : Nat := 3

/-- Source: DL 3/2012 [decreto] art. 3-A n.º 4 (vigor 1900-01-01). The renewal is communicated at least 30 days before the term. -/
def gns_comunicacaoTempestiva (diasAntesDoTermo : Nat) : Bool := decide (30 ≤ diasAntesDoTermo)

/-- Outcome at the end of a commission period. -/
inductive FimComissao | renova | cessa
  deriving DecidableEq, Repr

/-- Source: DL 3/2012 [decreto] art. 3-A n.º 4 (vigor 1900-01-01). The commission ends automatically at the end of the period unless the PM (or delegate) expressly manifested the intention to renew; on cessation the holder stays in current management until a successor is appointed. -/
def gns_fimComissaoDirigente (renovacaoManifestada : Bool) : FimComissao :=
  if renovacaoManifestada then .renova else .cessa

/-- Source: DL 3/2012 [decreto] art. 3-A n.º 4 (vigor 1900-01-01). After automatic cessation the holder keeps current management until the new holder is designated. -/
def gns_gestaoCorrente (renovacaoManifestada novoDesignado : Bool) : Bool :=
  gns_fimComissaoDirigente renovacaoManifestada == .cessa && !novoDesignado

/-- Source: DL 3/2012 [decreto] art. 7 n.º 5 (vigor 2017-11-07). For pay purposes the director-general is equated to senior management of 1st grade and the deputies to 2nd grade. -/
def gns_grauEquiparado : CargoGNS → Nat
  | .diretorGeral => 1
  | .subdiretorGeral => 2

/-- Source: DL 3/2012 [decreto] art. 6 n.º 5 (vigor 2017-11-07). Staff in service commission are paid at TRU levels 39 to 47. -/
def gns_nivelComissaoOk (nivel : Nat) : Bool := decide (39 ≤ nivel ∧ nivel ≤ 47)

/-- Source: DL 3/2012 [decreto] art. 6 n.º 3 (vigor 2017-11-07). Staff recruited from the armed and security forces serve for two or three years, renewable for equal periods. -/
def gns_periodoForcasOk (anos : Nat) : Bool := anos == 2 || anos == 3

/-- Source: DL 3/2012 [decreto] art. 6 n.º 4 (vigor 2017-11-07). Service commission or mobility needs the minister's authorisation, unless pay is borne by the service of origin. -/
def gns_precisaAutorizacao (remuneracaoPelaOrigem : Bool) : Bool := !remuneracaoPelaOrigem

/-- Source: DL 3/2012 [decreto] art. 6 n.º 2 (vigor 2017-11-07). Indispensable conditions for recruitment: high professional competence and valid experience (judgment inputs, from the curricula). -/
def gns_recrutamentoPessoalOk (competenciaElevada experienciaValida : Bool) : Bool :=
  competenciaElevada && experienciaValida

/-- Source: DL 3/2012 [decreto] art. 6 n.º 7 (vigor 2017-11-07). Indemnity (the cost of training borne by the State) owed when the worker leaves on own initiative within three years of the end of training. -/
def gns_indemnizacaoFormacao (custoFormacao : Cents) (iniciativaPropria : Bool) (fimFormacao cessacao : Date) : Cents :=
  if iniciativaPropria && cessacao ≤ ⟨fimFormacao.y + 3, fimFormacao.m, fimFormacao.d⟩ then custoFormacao else 0

/-- CNCS worker categories with grade. -/
inductive CategoriaCNCS
  | coordenador (grau : Fin 2)
  | consultor (grau : Fin 3)
  | tecnico (grau : Fin 5)
  | secretario
  | motorista
  deriving DecidableEq, Repr

/-- Source: DL 3/2012 [decreto] art. 6-A n.º 4 (vigor 2023-12-30). TRU levels: coordinators 58/64; consultants 47/50/53; technicians 27/30/33/36/39. Secretary and driver keep their origin pay (n.º 5): `none`. -/
def cncs_nivel : CategoriaCNCS → Option Nat
  | .coordenador g => some (#[58, 64][g]!)
  | .consultor g => some (#[47, 50, 53][g]!)
  | .tecnico g => some (#[27, 30, 33, 36, 39][g]!)
  | .secretario => none
  | .motorista => none

/-- Minimum qualification. -/
inductive Habilitacao | doze | licenciatura
  deriving DecidableEq, Repr

/-- Source: DL 3/2012 [decreto] art. 6-A n.º 3 (vigor 2023-12-30). Coordinators and consultants are recruited among graduates, technicians among holders of the 12th year; secretary and driver by mobility (n.º 5), no requirement here. -/
def cncs_habilitacaoMin : CategoriaCNCS → Option Habilitacao
  | .coordenador _ => some .licenciatura
  | .consultor _ => some .licenciatura
  | .tecnico _ => some .doze
  | _ => none

/-- Source: DL 3/2012 [decreto] art. 6-A n.º 2 (vigor 2023-12-30). Workers who are not public-service workers may not exceed 70 % of all CNCS workers at any time. -/
def cncs_quotaPrivadosOk (naoPublicos total : Nat) : Bool := decide (naoPublicos * 100 ≤ 70 * total)

/-- Source: DL 3/2012 [decreto] art. 6-A n.º 8 (vigor 2023-12-30). Designation for one, two or three years, renewable for identical periods. -/
def cncs_duracaoOk (anos : Nat) : Bool := anos == 1 || anos == 2 || anos == 3

/-- Source: DL 3/2012 [decreto] art. 6-A n.º 9 (vigor 2023-12-30). Designating a public-service worker needs the consent of the minister responsible for the worker's body. -/
def cncs_designacaoOk (trabalhadorPublico anuenciaTutelaOrigem : Bool) : Bool :=
  !trabalhadorPublico || anuenciaTutelaOrigem

/-- Source: DL 3/2012 [decreto] art. 6-A n.º 10 (vigor 2023-12-30). The commission renews automatically unless the worker or the minister expressly gave notice to end it at least 30 days before the term (`aviso` = days before the term). -/
def cncs_fimComissao (aviso : Option Nat) : FimComissao :=
  match aviso with
  | some d => if 30 ≤ d then .cessa else .renova
  | none => .renova

/-- Source: DL 3/2012 [decreto] art. 6-A n.º 11 (vigor 2023-12-30). Cessation under n.º 10 gives no indemnity to either party, save the training indemnity of art. 6 n.º 7. -/
def cncs_indemnizacaoCessacao (custoFormacao : Cents) (iniciativaPropria : Bool) (fimFormacao cessacao : Date) : Cents :=
  gns_indemnizacaoFormacao custoFormacao iniciativaPropria fimFormacao cessacao

/-- Silence at the end of the period: the director-general's commission ends, the CNCS worker's renews. -/
theorem renovacao_defaults_opostos :
    gns_fimComissaoDirigente false = .cessa ∧ cncs_fimComissao none = .renova := ⟨rfl, rfl⟩

/-- A late CNCS notice (under 30 days) does not end the commission. -/
theorem cncs_aviso_tardio_renova (d : Nat) (h : d < 30) : cncs_fimComissao (some d) = .renova := by
  simp [cncs_fimComissao]; omega

/-- Of the CNCS levels, only consultant grade 1 (47) and technician grade 5 (39) lie in the general band 39–47 of art. 6 n.º 5. -/
theorem cncs_niveis_fora_banda_geral :
    ∀ c : CategoriaCNCS,
      (match cncs_nivel c with | some n => gns_nivelComissaoOk n | none => false) = true →
      c = .consultor 0 ∨ c = .tecnico 4 := by
  intro c
  cases c with
  | coordenador g => revert g; decide
  | consultor g => revert g; decide
  | tecnico g => revert g; decide
  | secretario => decide
  | motorista => decide

/-- Every technician level is below every consultant level, which is below every coordinator level. -/
theorem cncs_niveis_ordenados (a : Fin 5) (b : Fin 3) (c : Fin 2) :
    (#[27, 30, 33, 36, 39][a]! : Nat) < #[47, 50, 53][b]! ∧ (#[47, 50, 53][b]! : Nat) < #[58, 64][c]! := by
  revert a b c; decide

/-! ## DL 143/2012 art. 14 (IEFP) -/

/-- IEFP middle-management posts still in force. -/
inductive CargoIEFP
  | delegadoRegional | subdelegadoRegional | diretorDepartamento | diretorUnidade
  | diretorCentro | subdiretorCentro | coordenadorNucleo
  deriving DecidableEq, Repr

/-- Source: DL 143/2012 [corpo] art. 14 n.ºs 1-2 (vigor 2026-07-29). Grade of each post: coordinators of núcleo 2nd grade, the others 1st grade. -/
def iefp_grau : CargoIEFP → Nat
  | .coordenadorNucleo => 2
  | _ => 1

/-- Source: DL 143/2012 [corpo] art. 14 n.º 3 (vigor 2026-07-29). Base pay as a share of the board member's base pay (milli-percent): 86, 83, 83, 61, 61, 58, 47 %. -/
def iefp_percentagem : CargoIEFP → Rate
  | .delegadoRegional => 86000
  | .subdelegadoRegional => 83000
  | .diretorDepartamento => 83000
  | .diretorUnidade => 61000
  | .diretorCentro => 61000
  | .subdiretorCentro => 58000
  | .coordenadorNucleo => 47000

/-- Source: DL 143/2012 [corpo] art. 14 n.º 3 (vigor 2026-07-29). Base pay, exact (10⁻⁵ cent), from the board member's base pay. -/
def iefp_remuneracaoBase (c : CargoIEFP) (baseVogal : Cents) : Int := scaled baseVogal (iefp_percentagem c)

/-- Source: DL 143/2012 [corpo] art. 14 n.º 4 (vigor 2026-07-29). Representation expenses: same percentages applied to the board member's representation expenses. -/
def iefp_despesasRepresentacao (c : CargoIEFP) (despVogal : Cents) : Int := scaled despVogal (iefp_percentagem c)

/-- Every 1st-grade post earns at least 58 %, strictly more than the 2nd-grade 47 %. -/
theorem iefp_primeiro_grau_acima_segundo :
    ∀ c : CargoIEFP, iefp_grau c = 1 → 58000 ≤ iefp_percentagem c ∧ iefp_percentagem .coordenadorNucleo < iefp_percentagem c := by
  intro c h; cases c <;> simp_all [iefp_grau, iefp_percentagem]

/-! ## DL 71/2013 art. 6 (IVA de caixa, transition) -/

/-- Source: DL 71/2013 [decreto] art. 8 (vigor 1900-01-01). The decree produces effects from 2013-10-01 (art. 6 n.º 1 excepted). -/
def caixa_efeitos : Date := ⟨2013, 10, 1⟩

/-- Source: DL 71/2013 [decreto] art. 6 n.º 1 (vigor 1900-01-01). Taxable persons qualifying at publication (2013-05-30) may opt for the cash regime until 2013-09-30. -/
def caixa_opcaoTransitoriaOk (reuneCondicoesNaPublicacao : Bool) (dataOpcao : Date) : Bool :=
  reuneCondicoesNaPublicacao && decide (dataOpcao ≤ ⟨2013, 9, 30⟩)

/-- A calendar month (year, month). -/
structure Mes where
  y : Nat
  m : Nat
  deriving DecidableEq, Repr

/-- Month index for comparisons. -/
def Mes.idx (t : Mes) : Nat := t.y * 12 + (t.m - 1)

/-- Source: DL 71/2013 [decreto] art. 6 n.º 2 b) (vigor 1900-01-01). The 12th month after the effects month (October 2013), i.e. October 2014. -/
def caixa_mesLimite : Mes := ⟨2014, 10⟩

/-- When tax on a carried-over invoice becomes due. -/
inductive Exigibilidade
  | noPagamento (mes : Mes)
  | mesLimite
  | primeiraDeclaracaoRegrasGerais
  deriving DecidableEq, Repr

/-- Source: DL 71/2013 [decreto] art. 6 n.ºs 2-3 (vigor 1900-01-01). For an invoice carried over from a revoked special regime and not yet (even partly) paid: if the person opted, tax is due on payment or in the 12th month after effects, whichever first; if not, it is delivered in the first return under the general rules. -/
def caixa_exigibilidadeTransitoria (optou : Bool) (mesPagamento : Option Mes) : Exigibilidade :=
  if optou then
    match mesPagamento with
    | some p => if p.idx < caixa_mesLimite.idx then .noPagamento p else .mesLimite
    | none => .mesLimite
  else .primeiraDeclaracaoRegrasGerais

/-- The option window closes the day before the decree's effects start. -/
theorem opcao_caixa_termina_vespera_efeitos : Date.addDays ⟨2013, 9, 30⟩ 1 = caixa_efeitos := by decide

/-- For an opter, tax on a carried-over invoice is never deferred past the 12th month. -/
theorem exigibilidade_transitoria_limite (p : Option Mes) :
    match caixa_exigibilidadeTransitoria true p with
    | .noPagamento q => q.idx < caixa_mesLimite.idx
    | .mesLimite => True
    | .primeiraDeclaracaoRegrasGerais => False := by
  cases p with
  | none => simp [caixa_exigibilidadeTransitoria]
  | some q =>
    simp only [caixa_exigibilidadeTransitoria, if_true]
    by_cases h : q.idx < caixa_mesLimite.idx <;> simp [h]

/-! ## DL 86/2016 art. 9 (pending cases) -/

/-- Kind of pending case. -/
inductive TipoProcesso | civel | promocaoProtecao | tutelarEducativo | criminal
  deriving DecidableEq, Repr

/-- How the transfer was triggered. -/
inductive Impulso
  | requerimento (diasAposArranque : Nat) (legitimidade : Bool)
  | oficio
  deriving DecidableEq, Repr

/-- Source: DL 86/2016 [decreto] art. 9 n.º 2 (vigor 1900-01-01). A pending case without final decision moves to the new juízo when: a) civil: a party's request within 30 days of the new juízo starting, unless the trial hearing had begun; b) promotion/protection: the judge's initiative or a request by the MP, parents, legal representative or de facto guardian within 30 days, unless the judicial debate had begun; c) youth justice: by order of the judge or MP, unless the art. 116 n.º 1 hearing had begun; d) criminal: by order of the judicial authority, unless the instructory debate or trial had begun. `faseIniciada` = the barring stage had begun at the start date. -/
def transitaProcesso (t : TipoProcesso) (decisaoFinal faseIniciada : Bool) (i : Impulso) : Bool :=
  !decisaoFinal && !faseIniciada &&
  match t, i with
  | .civel, .requerimento d leg => leg && decide (d ≤ 30)
  | .civel, .oficio => false
  | .promocaoProtecao, .requerimento d leg => leg && decide (d ≤ 30)
  | .promocaoProtecao, .oficio => true
  | .tutelarEducativo, .oficio => true
  | .tutelarEducativo, .requerimento _ _ => false
  | .criminal, .oficio => true
  | .criminal, .requerimento _ _ => false

/-- Source: DL 86/2016 [decreto] art. 9 n.º 3 (vigor 1900-01-01). Incidental causes pending final decision follow n.º 2 only if the main case already has a final decision that is res judicata. -/
def transitaIncidente (t : TipoProcesso) (principalTransitado faseIniciada : Bool) (i : Impulso) : Bool :=
  principalTransitado && transitaProcesso t false faseIniciada i

/-- Source: DL 86/2016 [decreto] art. 9 n.ºs 4-5 (vigor 1900-01-01). After res judicata in a case that did not move, later incidents and actions in the same file or by apenso belong to the new juízo; the main file goes with all its apensos. -/
def incidentePosteriorNoNovoJuizo (processoNaoTransitou decisaoTransitada : Bool) : Bool :=
  processoNaoTransitou && decisaoTransitada

/-! ## DL 27/2016 (credit lines) -/

/-- Type of pig farm. -/
inductive Suinicultura | cicloFechado | producaoLeitoes | recriaAcabamento
  deriving DecidableEq, Repr

/-- Applicant. -/
inductive Exploracao
  | bovinosLeite (entregasLeite12Meses : Bool)
  | suinos (tipo : Suinicultura) (declaracaoDez2015Entregue : Bool)
  deriving DecidableEq, Repr

/-- Source: DL 27/2016 [corpo] art. 2 n.ºs 1-2 (vigor 1900-01-01). Eligibility at the date of the request: active farm in national territory with regular tax and social-security situation; dairy farms delivered raw cow milk in the previous 12 months; pig farms (closed cycle, piglet production or rearing) delivered the December 2015 stock declaration by the publication date. -/
def credito_elegivel (e : Exploracao) (ativa territorioNacional situacaoRegularizada : Bool) : Bool :=
  ativa && territorioNacional && situacaoRegularizada &&
  match e with
  | .bovinosLeite entregas => entregas
  | .suinos _ decl => decl

/-- Source: DL 27/2016 [corpo] art. 2 n.º 3 (vigor 1900-01-01). «Linha Reestruturação»: production in the six months after the credit must not exceed the reference (milk deliveries 2nd half 2015/2016, or December 2015 stock declaration). -/
def reestruturacao_compromissoOk (referencia : Nat) (producaoMensal : Nat → Nat) : Prop :=
  ∀ k, 1 ≤ k → k ≤ 6 → producaoMensal k ≤ referencia

/-- Source: DL 27/2016 [corpo] art. 4 n.º 1 (vigor 1900-01-01). «Linha Tesouraria» amount per head (cents): € 1 200 per dairy cow over 24 months registered in SNIRA; € 1 200 per sow (closed cycle); € 250 per sow (piglet production); € 260 per piglet (rearing). -/
def tesouraria_porCabeca : Exploracao → Cents
  | .bovinosLeite _ => 120000
  | .suinos .cicloFechado _ => 120000
  | .suinos .producaoLeitoes _ => 25000
  | .suinos .recriaAcabamento _ => 26000

/-- Source: DL 27/2016 [corpo] art. 4 n.º 1 a) (vigor 1900-01-01). A dairy cow counts only if older than 24 months. -/
def bovinoConta (nascimento pedido : Date) : Bool :=
  decide (Law.Prazos.addMonths nascimento 24 < pedido)

/-- Born on 10 January 2024: the cow counts in a request of 11 January 2026. -/
example : [10, 11].map (fun d => bovinoConta ⟨2024, 1, 10⟩ ⟨2026, 1, d⟩) = [false, true] := by
  decide

/-- Source: DL 27/2016 [corpo] art. 4 n.º 1 (vigor 1900-01-01). Individual «Linha Tesouraria» amount: heads × per-head amount. -/
def tesouraria_montante (e : Exploracao) (cabecas : Nat) : Cents := cabecas * tesouraria_porCabeca e

/-- Source: DL 27/2016 [corpo] art. 4 n.º 2 (vigor 1900-01-01). Per beneficiary and per line, the guaranteed credit may not exceed € 15 000 in gross grant equivalent. -/
def credito_tetoESB_ok (esb : Cents) : Bool := decide (esb ≤ 1500000)

/-- Credit line. -/
inductive Linha | tesouraria | reestruturacao
  deriving DecidableEq, Repr

/-- Source: DL 27/2016 [corpo] art. 6 n.ºs 1-2 (vigor 1900-01-01). Maximum term from the contract: 3 years (Tesouraria), 6 years (Reestruturação), in months. -/
def linha_prazoMaxMeses : Linha → Nat
  | .tesouraria => 36
  | .reestruturacao => 72

/-- Source: DL 27/2016 [corpo] art. 6 n.ºs 1-2 (vigor 1900-01-01). A loan plan (months from the contract) is valid if the maturity is within the maximum term and the first annual equal instalment falls at most 24 months after the first drawdown, which is at or after the contract. -/
def linha_planoOk (l : Linha) (primeiraUtilizacao primeiraAmortizacao maturidade : Nat) : Bool :=
  decide (maturidade ≤ linha_prazoMaxMeses l) &&
  decide (primeiraUtilizacao ≤ primeiraAmortizacao) &&
  decide (primeiraAmortizacao ≤ primeiraUtilizacao + 24) &&
  decide (primeiraAmortizacao ≤ maturidade)

/-- In a valid Tesouraria plan, the first drawdown is no later than month 36, and if it is after month 12 the first instalment can no longer be a full 24 months after it. -/
theorem tesouraria_primeira_amortizacao_antes_termo (u a m : Nat)
    (h : linha_planoOk .tesouraria u a m = true) : u ≤ 36 ∧ a ≤ 36 ∧ (12 < u → a < u + 24) := by
  simp [linha_planoOk, linha_prazoMaxMeses] at h; omega

/-! ## DL 64/2018 (family farming) -/

/-- Source: DL 64/2018 [corpo] art. 3 c) (vigor 1900-01-01). A family farm: family labour (UTA) is more than 50 % of total labour. -/
def exploracaoFamiliar (maoObraFamiliar maoObraTotal : Nat) : Bool :=
  decide (maoObraTotal < 2 * maoObraFamiliar)

/-- Readings of "idade superior a 18 anos". -/
inductive LeituraIdade | completou18 | maisDe18Completos
  deriving DecidableEq, Repr

/-- Source: DL 64/2018 [corpo] art. 5 n.º 1 a) (vigor 2021-11-10). Age requirement under each reading (age in completed years). -/
def idadeOk : LeituraIdade → Nat → Bool
  | .completou18, a => decide (18 ≤ a)
  | .maisDe18Completos, a => decide (18 < a)

/-- Source: DL 64/2018 [corpo] art. 5 n.ºs 1-2 (vigor 2021-11-10). Recognition of the family farming statute: natural person holding a family farm (art. 3 c)); age; taxable income ≤ 4th IRS bracket value (parameter); agricultural income ≥ 20 % of taxable income; CAP base/small-farmer aid of the previous year ≤ € 5 000; holding on parcels identified in the IFAP system; family labour ≥ 50 %. -/
def estatutoAgriculturaFamiliar (leitura : LeituraIdade) (idade : Nat)
    (rendColetavel limiteQuartoEscalao rendAgricola apoioPAC : Cents)
    (parcelasIdentificadas : Bool) (maoObraFamiliar maoObraTotal : Nat) : Bool :=
  exploracaoFamiliar maoObraFamiliar maoObraTotal &&
  idadeOk leitura idade &&
  decide (rendColetavel ≤ limiteQuartoEscalao) &&
  decide (20 * rendColetavel ≤ 100 * rendAgricola) &&
  decide (apoioPAC ≤ 500000) &&
  parcelasIdentificadas &&
  decide (maoObraTotal ≤ 2 * maoObraFamiliar)

/-- At exactly 50 % family labour, art. 5 n.º 2 b) is met but the holding is not a family farm, so the statute is refused. -/
theorem cinquenta_por_cento_nao_basta (l : LeituraIdade) (i : Nat) (r q a p : Cents) (b : Bool) (f : Nat) :
    decide (2 * f ≤ 2 * f) = true ∧ estatutoAgriculturaFamiliar l i r q a p b f (2 * f) = false := by
  simp [estatutoAgriculturaFamiliar, exploracaoFamiliar]

/-- The two age readings differ exactly at 18 completed years. -/
theorem idade_leituras_diferem_aos_18 (a : Nat) :
    idadeOk .completou18 a ≠ idadeOk .maisDe18Completos a ↔ a = 18 := by
  simp [idadeOk]; omega

/-- Source: DL 64/2018 [corpo] art. 13 (vigor 1900-01-01). Entry into force 90 days after publication (DR n.º 151/2018 of 2018-08-07). -/
def dl64_vigor : Date := Date.addDays ⟨2018, 8, 7⟩ 90

/-- Source: DL 64/2018 [corpo] art. 10 n.º 5 (vigor 1900-01-01). The government representatives on the CNAF are designated within 30 days of entry into force. -/
def cnaf_prazoDesignacao : Date := Date.addDays dl64_vigor 30

/-- Source: DL 64/2018 [corpo] art. 10 n.ºs 7, 9 (vigor 1900-01-01). The CNAF meets every semester (at least two ordinary meetings a year, plus those convened by its president); members are unpaid. -/
def cnaf_reunioesAnoOk (reunioesAno : Nat) : Bool := decide (2 ≤ reunioesAno)

/-- Source: DL 64/2018 [corpo] art. 10 n.º 9 (vigor 1900-01-01). No remuneration is due for CNAF membership. -/
def cnaf_remuneracao : Cents := 0

theorem dl64_vigor_data : dl64_vigor = ⟨2018, 11, 5⟩ := by decide +kernel
theorem cnaf_prazo_data : cnaf_prazoDesignacao = ⟨2018, 12, 5⟩ := by decide +kernel

/-! ## DL 171/2026 arts. 16-17 -/

/-- Source: DL 171/2026 [corpo] art. 16 n.º 1 (vigor 1900-01-01). The Ministry of Finance reports to the Commission by 2027-12-05. -/
def votoPlural_prazoReporte : Date := ⟨2027, 12, 5⟩

/-- Source: DL 171/2026 [corpo] art. 16 n.º 1 a) (vigor 1900-01-01). Admissions to trading are counted separately up to 2026-12-04 and after that date. -/
def votoPlural_admitidaAteCorte (admissao : Date) : Bool := admissao ≤ ⟨2026, 12, 4⟩

/-- Source: DL 171/2026 [corpo] art. 17 n.º 1 (vigor 1900-01-01). Entry into force on the first day of the month after publication (2026-08-26). -/
def dl171_vigor : Date := ⟨2026, 9, 1⟩

/-- Provisions with special effects dates. -/
inductive ProvDL171
  | cvm13C_n1_2          -- CVM art. 13.º-C n.ºs 1-2
  | grupoB               -- CSC 70.º-B, rest of CVM 13.º-C, RGA 103.º-A
  | grupoC               -- CVM 26.º-J, 26.º-M, 109.º-A, 377.º-D and the other regimes listed in c)
  | dl145_2006_16A       -- DL 145/2006 art. 16.º-A
  | outra
  deriving DecidableEq, Repr

/-- Source: DL 171/2026 [corpo] art. 17 n.ºs 1-2 (vigor 1900-01-01). Date from which each provision produces effects; a) is read as special for CVM 13.º-C n.ºs 1-2 against b). -/
def dl171_efeitos : ProvDL171 → Date
  | .cvm13C_n1_2 => ⟨2026, 7, 10⟩
  | .grupoB => ⟨2028, 1, 10⟩
  | .grupoC => ⟨2030, 1, 10⟩
  | .dl145_2006_16A => ⟨2030, 1, 10⟩
  | .outra => dl171_vigor

/-- Source: DL 171/2026 [corpo] art. 17 n.º 2 d) (vigor 1900-01-01). First information under DL 145/2006 art. 16.º-A: due by 2030-03-31, by reference to 31 December of the previous year. -/
def dl145_primeiraInformacao : Date × Date := (⟨2030, 3, 31⟩, ⟨2029, 12, 31⟩)

/-- The effects of CVM 13.º-C n.ºs 1-2 start before publication and before entry into force. -/
theorem efeitos_13C_retroativos :
    dl171_efeitos .cvm13C_n1_2 < (⟨2026, 8, 26⟩ : Date) ∧ dl171_efeitos .cvm13C_n1_2 < dl171_vigor := by decide

/-! ## Lei 11/1996 arts. 5, 5-A (parish councils) -/

/-- Source: Lei 11/1996 [corpo] art. 5 n.º 1 (vigor 1900-01-01). Base pay of a full-time parish president as a share (milli-percent) of the President of the Republic's base salary, by electors: > 20000 → 25 %; > 10000 and < 20000 → 22 %; > 5000 and < 10000 → 19 %; < 5000 → 16 %. `none` where no bracket applies. -/
def remuneracaoPresidenteJunta (eleitores : Nat) : Option Rate :=
  if 20000 < eleitores then some 25000
  else if 10000 < eleitores ∧ eleitores < 20000 then some 22000
  else if 5000 < eleitores ∧ eleitores < 10000 then some 19000
  else if eleitores < 5000 then some 16000
  else none

/-- Source: Lei 11/1996 [corpo] art. 5 n.ºs 1, 3 (vigor 1900-01-01). Monthly base pay (exact, 10⁻⁵ cent); it does not accumulate with the art. 7 allowance, so a president drawing that allowance gets none. -/
def remuneracaoBaseJunta (eleitores : Nat) (vencimentoPR : Cents) (recebeAbonoArt7 : Bool) : Option Int :=
  if recebeAbonoArt7 then some 0 else (remuneracaoPresidenteJunta eleitores).map (scaled vencimentoPR)

/-- Source: Lei 11/1996 [corpo] art. 7 n.º 1 (vigor 2004-08-18). Allowance index of non-permanent presidents: ≥ 20000 → 12 %; > 5000 and < 20000 → 10 %; the rest → 9 %. -/
def abonoArt7 (eleitores : Nat) : Rate :=
  if 20000 ≤ eleitores then 12000 else if 5000 < eleitores ∧ eleitores < 20000 then 10000 else 9000

/-- Finding: the art. 5 n.º 1 brackets leave out exactly 5 000, 10 000 and 20 000 electors. -/
theorem remuneracao_lacunas (e : Nat) :
    remuneracaoPresidenteJunta e = none ↔ (e = 5000 ∨ e = 10000 ∨ e = 20000) := by
  unfold remuneracaoPresidenteJunta
  constructor
  · intro h
    by_cases h1 : 20000 < e
    · simp [h1] at h
    by_cases h2 : 10000 < e ∧ e < 20000
    · simp [h1, h2] at h
    by_cases h3 : 5000 < e ∧ e < 10000
    · simp [h1, h2, h3] at h
    by_cases h4 : e < 5000
    · simp [h1, h2, h3, h4] at h
    omega
  · rintro (rfl | rfl | rfl) <;> simp

/-- The art. 7 brackets (same law) cover every number of electors, using "20000 ou mais" and "Restantes". -/
theorem abono_art7_sem_lacunas (e : Nat) : abonoArt7 e = 12000 ∨ abonoArt7 e = 10000 ∨ abonoArt7 e = 9000 := by
  unfold abonoArt7; split <;> (try split) <;> simp

/-- Regime of a parish council member. -/
inductive RegimeJunta | tempoInteiro | meioTempo
  deriving DecidableEq, Repr

/-- Source: Lei 11/1996 [corpo] art. 5-A n.ºs 1-2 (vigor 2025-01-01). Monthly representation expenses (exact, 10⁻⁵ cent), paid 12 times a year: 30 % of base pay for the president, 20 % for members; half under meio tempo. -/
def despesasRepresentacaoJunta (presidente : Bool) (r : RegimeJunta) (base : Cents) : Int :=
  let full := scaled base (if presidente then 30000 else 20000)
  match r with
  | .tempoInteiro => full
  | .meioTempo => full / 2

/-- Source: Lei 11/1996 [corpo] art. 5-A n.º 1 (vigor 2025-01-01). Annual representation expenses: 12 payments. -/
def despesasRepresentacaoJuntaAnual (presidente : Bool) (r : RegimeJunta) (base : Cents) : Int :=
  12 * despesasRepresentacaoJunta presidente r base

end Law.Acts.Varios.P1867
