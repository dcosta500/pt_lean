import Law.Common

/-!
# DL 84/2019 (execution of the 2019 State Budget), batch 028: arts. 148 to 209

## Articles formalized
art. 148 (five listed University of Lisbon properties: sale authorized at no less than the IMI valuation, proceeds
wholly for UL investment expenses, no fees or emoluments), 154 (2019 exceptional recruitment authorization: cumulative
requirements a) to e), maximum number fixed case by case, one-year re-authorization, researcher, Camões and IEFP
exceptions without the finance parecer, nullity, local subsector excluded), 157 (recruitment by public-law entities and
SPE companies: authorization in the approved PAO, replacement recruitment with tacit-approval deadlines 31 March /
30 June / 120 days, exceptional finance authorization, contracts up to six months, nullity), 158 (operating-cost ratio
not above 2018, alternative indicator kept at least to 2021, three cost aggregates not above 2018, authorized
increase), 159 n.os 1, 2, 3, 5 (new investments "com expressão material": not in last year's plan and some year's
expense ≥ 10 000 000 € or ≥ 10 % of the annual budget; contents of the proposal; annex III financial companies),
201 n.os 1, 2, 4, 5 (centralised purchases measured per entity; 2019 ANAC expense; cap on the fiscal único's pay:
20 % of the rector's/president's base pay, plus 7 % per extra organic unit when there are three or more, never above
that pay), 203 (multi-year commitment files to the MF by 2019-11-15; may stall if the DGO database is not updated).

Triaged: art. 209 (`reference-only`: it only extends the validity of provisions of other acts).

## Modelling choices and readings
* Money is `Cents`, rates milli-percent (1 % = 1000). Percentages are kept exact by cross-multiplying or with
  `Law.scaled`; the decree never says how to round.
* Despachos, pareceres, "relevante interesse público", "situações excecionais", "necessários" are `Bool` inputs.
* Art. 154 n.º 1: the authorization is limited by the text to "Durante o ano de 2019"; we keep the year as an input
  and prove nothing is authorizable outside 2019. "um ano a contar" is the same day and month of the next year
  (`umAnoDepois`; a 29 February start would give an invalid date, irrelevant for 2019 authorizations).
* Art. 154 n.º 5: "onerem exclusivamente" sources a), b) or c) is read as: every funding source is one of the three
  (a mix of them is allowed); one other source loses the exemption.
* Art. 157 n.º 3 b): the deadline is 30 June of the submission year if the PAO was submitted by 31 March, otherwise
  120 days after submission; the tacit route opens only once the deadline has passed with no pronouncement by then.
* Art. 159 n.º 2: "despesa prevista para qualquer ano ... 10 % do orçamento anual da empresa" is compared year by year
  (each year's expense against that year's budget). The pair of thresholds is equivalent to one threshold equal to
  the smaller of 10 000 000 € and 10 % of the budget (`material_iff_min`).
* Art. 201 n.º 5: "três ou mais unidades orgânicas" (the trigger) and the units "além dos Serviços Centrais e dos
  Serviços de Ação Social" (the 7 % multiplier) are taken as two inputs, since the text does not say whether SC/SAS
  count towards the three. The exempted cap is 20 % + 7 % per extra unit, never above the rector's pay.

## Findings
None.

## Notes (not findings)
* Art. 154 n.º 4: "autorização prevista no número anterior" and "a mesma disposição legal" point to n.º 3, which is
  about the parecer, not an authorization; the only authorization is the one of n.º 1, which is how it is modelled.
* Art. 157 n.º 3 b): "tenho sido submetido" is a typo for "tenha sido submetido".
* Art. 157 n.º 3 b): submitting on 31 March leaves the minister 91 days (to 30 June), submitting on 1 April leaves 120
  days (to 30 July) (`n3b_prazo_salta`): late submitters get a later tacit-approval date. Harmless asymmetry.
* Art. 201 n.º 5: the cap reaches the rector's pay only with 12 extra units (`n5_teto_atingido`).
* Art. 159 n.º 4: the debt-variation formula is "(ver documento original)" and is not formalized.
* Left out: art. 148 n.º 1 (non-application of Lei 62/2007 art. 124) and dispensations are encoded only as the closed
  list; art. 157 n.os 7 to 9, 11, 13 and art. 158 n.os 5 to 7 (procedure, SNS/liquidation adaptations, reports);
  art. 201 n.os 3, 6 (competence, purpose of a credit line).
-/

namespace Law.Acts.DL_84_2019.P028

open Law

/-! ## Art. 148 -/

/-- Source: DL 84/2019 [decreto] art. 148 n.º 1 (vigor 1900-01-01). The closed list of five UL properties (a) to e)). -/
inductive Predio148 | a | b | c | d | e
  deriving DecidableEq, Repr

/-- Source: DL 84/2019 [decreto] art. 148 n.º 2 (vigor 1900-01-01). Sale of a listed property is authorized iff the
price is at least the IMI valuation. -/
def alienacaoAutorizada (_p : Predio148) (preco valorIMI : Cents) : Bool := decide (valorIMI ≤ preco)

/-- Source: DL 84/2019 [decreto] art. 148 n.º 3 (vigor 1900-01-01). Split of the proceeds: (UL investment expenses,
anything else) — all of it goes to UL investment. -/
def afetacaoProduto (produto : Cents) : Cents × Cents := (produto, 0)

/-- Source: DL 84/2019 [decreto] art. 148 n.º 4 (vigor 1900-01-01). Fees and emoluments due by UL for the registration
under this decree: none. -/
def taxasEmolumentos148 (_valorAto : Cents) : Cents := 0

theorem n2_abaixo_IMI_proibido (p : Predio148) (preco v : Cents) (h : preco < v) :
    alienacaoAutorizada p preco v = false := by
  simp [alienacaoAutorizada]; unfold Cents at *; omega

/-! ## Art. 154 -/

/-- Inputs of an n.º 1 recruitment authorization. -/
structure Pedido154 where
  ano : Nat
  subsetorLocal : Bool
  situacaoExcecionalFundamentada : Bool
  /-- career not extinct, revised or the object of a subsistence decision… read as "eligible career" -/
  carreiraElegivel : Bool
  candidatoSemVinculoIndeterminado : Bool
  aumentoRemuneracaoBase : Bool
  interessePublico : Bool          -- a)
  impossibilidadeOcupacao : Bool   -- b)
  cabimento : Bool                 -- c)
  deveresInformacao : Bool         -- d)
  parecerTutela : Bool             -- e)
  maximoFixado : Nat
  recrutados : Nat

/-- Source: DL 84/2019 [decreto] art. 154 n.º 1 a) a e) (vigor 1900-01-01). The five cumulative requirements. -/
def requisitos154 (p : Pedido154) : Bool :=
  p.interessePublico && p.impossibilidadeOcupacao && p.cabimento && p.deveresInformacao && p.parecerTutela

/-- Source: DL 84/2019 [decreto] art. 154 n.os 1, 2 e 10 (vigor 1900-01-01). Whether the finance member may authorize
the procedure (2019 only, not the local subsector, exceptional, eligible career and candidate, a) to e), within the
maximum fixed case by case). -/
def autorizavel154 (p : Pedido154) : Bool :=
  p.ano == 2019 && !p.subsetorLocal && p.situacaoExcecionalFundamentada && p.carreiraElegivel &&
  (p.candidatoSemVinculoIndeterminado || p.aumentoRemuneracaoBase) && requisitos154 p &&
  decide (p.recrutados ≤ p.maximoFixado)

/-- Source: DL 84/2019 [decreto] art. 154 n.º 6 (vigor 1900-01-01). Hirings from an n.º 1 procedure held in breach of the
article are null. -/
def nula154 (p : Pedido154) : Bool := !autorizavel154 p

/-- One year after a date, same day and month. -/
def umAnoDepois (t : Date) : Date := ⟨t.y + 1, t.m, t.d⟩

/-- Source: DL 84/2019 [decreto] art. 154 n.os 4 e 7 (vigor 1900-01-01). After the selection methods, a new
authorization is needed when one year has elapsed since the authorization without homologation of the final list
(also for procedures pending at entry into force). -/
def precisaNovaAutorizacao (emissao hoje : Date) (homologada metodosAplicados : Bool) : Bool :=
  !homologada && metodosAplicados && decide (umAnoDepois emissao ≤ hoje)

/-- Funding source of a research contract (n.º 5). -/
inductive Fonte154 | fct | proprias | fundosEuropeus | outra
  deriving DecidableEq, Repr

/-- Source: DL 84/2019 [decreto] art. 154 n.º 5 (vigor 1900-01-01). Term research contracts without the finance
parecer: necessary for programmes/projects and charged exclusively to sources a), b) or c). -/
def investigadorSemParecer (necessario : Bool) (fontes : List Fonte154) : Bool :=
  necessario && !fontes.isEmpty && fontes.all (· != .outra)

/-- Source: DL 84/2019 [decreto] art. 154 n.º 8 (vigor 1900-01-01). Camões term recruitment without the finance
parecer: candidates without an indefinite bond, necessary within the project term, and a) to e) of n.º 1. -/
def camoesSemParecer (p : Pedido154) (necessarioNoPrazo : Bool) : Bool :=
  p.candidatoSemVinculoIndeterminado && necessarioNoPrazo && requisitos154 p

/-- Source: DL 84/2019 [decreto] art. 154 n.º 9 (vigor 1900-01-01). IEFP term recruitment of recognised trainers
without the finance parecer, under the same conditions plus recognised training activity. -/
def iefpSemParecer (p : Pedido154) (necessarioNoPrazo atividadeFormativaReconhecida : Bool) : Bool :=
  p.candidatoSemVinculoIndeterminado && atividadeFormativaReconhecida && necessarioNoPrazo && requisitos154 p

theorem n1_so_2019 (p : Pedido154) (h : p.ano ≠ 2019) : autorizavel154 p = false := by
  simp [autorizavel154, h]

theorem n10_local_excluido (p : Pedido154) (h : p.subsetorLocal = true) : autorizavel154 p = false := by
  simp [autorizavel154, h]

theorem n6_sem_parecer_nulo (p : Pedido154) (h : p.parecerTutela = false) : nula154 p = true := by
  simp [nula154, autorizavel154, requisitos154, h]

theorem n5_fonte_externa_perde (n : Bool) (fs : List Fonte154) :
    investigadorSemParecer n (Fonte154.outra :: fs) = false := by
  simp [investigadorSemParecer]

/-! ## Art. 157 -/

/-- Source: DL 84/2019 [decreto] art. 157 n.º 3 b) (vigor 1900-01-01). Deadline for the finance member to pronounce on
the PAO: 30 June if submitted by 31 March, otherwise 120 days after submission. -/
def prazoPronuncia (submissao : Date) : Date :=
  if submissao ≤ ⟨submissao.y, 3, 31⟩ then ⟨submissao.y, 6, 30⟩ else submissao.addDays 120

/-- Source: DL 84/2019 [decreto] art. 157 n.º 3 a) e b) (vigor 1900-01-01). PAO approved, or tacitly cleared: the
deadline has passed with no pronouncement on or before it. -/
def paoHabilitante (aprovado : Bool) (submissao : Option Date) (pronuncia : Option Date) (hoje : Date) : Bool :=
  aprovado ||
  match submissao with
  | none => false
  | some s =>
    let dl := prazoPronuncia s
    decide (dl < hoje) &&
    (match pronuncia with
     | none => true
     | some q => decide (dl < q))

/-- Requirements a) to d) of n.º 5. -/
structure Req157 where
  encargosOrcamentados : Bool   -- a)
  imprescindivel : Bool         -- b)
  semPessoalMobilidade : Bool   -- c)
  deveresInformacao : Bool      -- d)

/-- Source: DL 84/2019 [decreto] art. 157 n.os 1 e 2 (vigor 1900-01-01). Recruitment (or cedência, or conversion)
within management autonomy: expressly authorized in the PAO approval, supported by its cost-benefit analysis, and
a) to d) of n.º 5 met at recruitment. -/
def recrutamentoPAO (autorizadoNoPAO custoBeneficio : Bool) (r : Req157) : Bool :=
  autorizadoNoPAO && custoBeneficio && r.encargosOrcamentados && r.imprescindivel && r.semPessoalMobilidade &&
  r.deveresInformacao

/-- Source: DL 84/2019 [decreto] art. 157 n.os 3 e 4 (vigor 1900-01-01). Replacement recruitment for the same function
of a worker whose bond ended for a cause not attributable to the employer, permanent needs, pay at the career base,
PAO approved or tacitly cleared, no increase of personnel costs over the previous year, b) to d) of n.º 5. -/
def recrutamentoSubstituicao (mesmaFuncao causaNaoImputavel necessidadePermanente : Bool)
    (remuneracao baseCarreira : Cents) (paoOk : Bool) (gastosPessoal gastosPessoalAnoAnterior : Cents)
    (r : Req157) : Bool :=
  mesmaFuncao && causaNaoImputavel && necessidadePermanente && decide (remuneracao = baseCarreira) && paoOk &&
  decide (gastosPessoal ≤ gastosPessoalAnoAnterior) && r.imprescindivel && r.semPessoalMobilidade &&
  r.deveresInformacao

/-- Source: DL 84/2019 [decreto] art. 157 n.os 5 e 6 (vigor 1900-01-01). Exceptional authorization by the finance
member (also for cedências): favourable sectoral despacho, exceptional case, cost-benefit, public interest, a) to d). -/
def autorizacaoExcecional157 (despachoSetorial excecional custoBeneficio interessePublico : Bool) (r : Req157) : Bool :=
  despachoSetorial && excecional && custoBeneficio && interessePublico && r.encargosOrcamentados &&
  r.imprescindivel && r.semPessoalMobilidade && r.deveresInformacao

/-- Source: DL 84/2019 [decreto] art. 157 n.º 10 (vigor 1900-01-01). Bonds of up to six months including renewals
(Lei 4/2008): authorized by the entity's board if a), b) and d) of n.º 5 are met (c) not required). -/
def contratoCurto157 (mesesComRenovacoes : Nat) (deliberacaoOrgao : Bool) (r : Req157) : Bool :=
  decide (mesesComRenovacoes ≤ 6) && deliberacaoOrgao && r.encargosOrcamentados && r.imprescindivel &&
  r.deveresInformacao

/-- Source: DL 84/2019 [decreto] art. 157 n.º 12 (vigor 1900-01-01). A hiring is null unless it falls under one of the
routes of the article. -/
def nula157 (viaPAO viaSubstituicao viaExcecional viaCurta : Bool) : Bool :=
  !(viaPAO || viaSubstituicao || viaExcecional || viaCurta)

theorem n3b_prazo_salta :
    prazoPronuncia ⟨2019, 3, 31⟩ = ⟨2019, 6, 30⟩ ∧ prazoPronuncia ⟨2019, 4, 1⟩ = ⟨2019, 7, 30⟩ := by
  decide

theorem n3b_pronuncia_no_prazo_bloqueia (s q hoje : Date) (hq : q ≤ prazoPronuncia s) :
    paoHabilitante false (some s) (some q) hoje = false := by
  simp only [paoHabilitante, Bool.false_or]
  have : ¬ (prazoPronuncia s < q) := fun h => Nat.lt_irrefl _ (Nat.lt_of_lt_of_le h hq)
  simp [this]

/-- n.º 10 drops requirement c) of n.º 5: a short contract can be valid where the exceptional route fails. -/
theorem n10_dispensa_c :
    let r : Req157 := ⟨true, true, false, true⟩
    contratoCurto157 6 true r = true ∧ autorizacaoExcecional157 true true true true r = false := by
  decide

/-! ## Art. 158 -/

/-- Source: DL 84/2019 [decreto] art. 158 n.º 1 (vigor 1900-01-01). Operating costs / turnover not above the 2018
ratio (cross-multiplied; turnovers assumed positive). -/
def racioCumprido (gastos volume gastos2018 volume2018 : Cents) : Bool :=
  decide (gastos * volume2018 ≤ gastos2018 * volume)

/-- Source: DL 84/2019 [decreto] art. 158 n.º 2 (vigor 1900-01-01). An alternative indicator authorized for 2019 must be
kept at least in 2020 and 2021. -/
def indicadorObrigatorio (ano : Nat) : Bool := 2019 ≤ ano && ano ≤ 2021

/-- Cost aggregates of n.º 3. -/
structure Gastos158 where
  pessoal : Cents
  indemnizacoesRescisao : Cents
  encargosArt21Lei42_2016 : Cents
  valorizacoesRemuneratorias : Cents
  deslocacoesFrota : Cents
  estudosConsultoria : Cents

/-- Source: DL 84/2019 [decreto] art. 158 n.º 3 a) (vigor 1900-01-01). Personnel costs corrected of rescission
indemnities, Lei 42/2016 art. 21 charges and budget-law pay valorizations. -/
def pessoalCorrigido (g : Gastos158) : Cents :=
  g.pessoal - g.indemnizacoesRescisao - g.encargosArt21Lei42_2016 - g.valorizacoesRemuneratorias

/-- Source: DL 84/2019 [decreto] art. 158 n.os 3 e 4 (vigor 1900-01-01). Each aggregate not above 2018, unless the
increase was authorized by the finance member in the PAO (exceptional, cost-benefit). -/
def agregadosCumpridos (g g2018 : Gastos158) (acrescimoAutorizado : Bool) : Bool :=
  acrescimoAutorizado ||
  (decide (pessoalCorrigido g ≤ pessoalCorrigido g2018) && decide (g.deslocacoesFrota ≤ g2018.deslocacoesFrota) &&
   decide (g.estudosConsultoria ≤ g2018.estudosConsultoria))

/-- Source: DL 84/2019 [decreto] art. 158 n.os 1 a 4 (vigor 1900-01-01). Overall compliance: ratio (or the authorized
alternative indicator) and the three aggregates. -/
def cumpre158 (indicadorAlternativo cumpreAlternativo : Bool) (gastos volume gastos2018 volume2018 : Cents)
    (g g2018 : Gastos158) (acrescimoAutorizado : Bool) : Bool :=
  (if indicadorAlternativo then cumpreAlternativo else racioCumprido gastos volume gastos2018 volume2018) &&
  agregadosCumpridos g g2018 acrescimoAutorizado

/-- The ratio lets total costs grow with turnover; n.º 3 still caps consultancy in absolute terms. -/
theorem racio_nao_basta :
    let g18 : Gastos158 := ⟨100, 0, 0, 0, 10, 10⟩
    let g19 : Gastos158 := ⟨100, 0, 0, 0, 10, 20⟩
    racioCumprido 200 2000 100 1000 = true ∧ cumpre158 false false 200 2000 100 1000 g19 g18 false = false := by
  decide

/-! ## Art. 159 -/

/-- 10 000 000 € in cents. -/
def limiar159 : Cents := 1000000000

/-- Source: DL 84/2019 [decreto] art. 159 n.º 2 (vigor 1900-01-01). One year's planned expense is material if
≥ 10 000 000 € or ≥ 10 % of that year's company budget. -/
def anoMaterial (despesa orcamento : Cents) : Bool :=
  decide (limiar159 ≤ despesa) || decide (orcamento ≤ despesa * 10)

/-- Source: DL 84/2019 [decreto] art. 159 n.º 2 (vigor 1900-01-01). New investment with material expression: not in
last year's investment plan and material in some year (pairs of (expense, budget)). -/
def investimentoMaterial (noPlanoAnterior : Bool) (anos : List (Cents × Cents)) : Bool :=
  !noPlanoAnterior && anos.any (fun x => anoMaterial x.1 x.2)

/-- Source: DL 84/2019 [decreto] art. 159 n.º 3 (vigor 1900-01-01). The proposal must contain description, financial
plan by year, and annual physical programming. -/
def propostaCompleta (descricao planoFinanceiro programacao : Bool) : Bool :=
  descricao && planoFinanceiro && programacao

/-- Source: DL 84/2019 [decreto] art. 159 n.os 1 e 5 (vigor 1900-01-01). Debt counted for the global growth: debt of
non-annex-III companies, net of the debt of material new investments. -/
def endividamentoRelevante (anexoIII : Bool) (divida dividaInvestimentosMateriais : Cents) : Cents :=
  if anexoIII then 0 else divida - dividaInvestimentosMateriais

theorem material_iff_min (d o : Cents) :
    anoMaterial d o = true ↔ (limiar159 ≤ d ∨ o ≤ d * 10) := by
  simp [anoMaterial]

/-- For a budget under 100 M€ the 10 % test bites first: 5 M€ in a 40 M€ budget is material. -/
theorem pequena_empresa : anoMaterial 500000000 4000000000 = true := by decide

/-! ## Art. 201 -/

/-- Source: DL 84/2019 [decreto] art. 201 n.º 1 (vigor 1900-01-01). In centralised purchases the DL 197/99 arts. 17/22
limit is checked against each entity's share, not the total. -/
def dentroLimiteCentralizada (limite : Cents) (parcelas : List Cents) : Bool :=
  parcelas.all (· ≤ limite)

/-- Source: DL 84/2019 [decreto] art. 201 n.º 2 (vigor 1900-01-01). ANAC may spend on aerodrome security costs of the
Bragança–Portimão PSO route only in 2019, by board deliberation. -/
def despesaANAC (ano : Nat) (deliberacaoCA rotaOSP : Bool) : Bool := ano == 2019 && deliberacaoCA && rotaOSP

/-- Source: DL 84/2019 [decreto] art. 201 n.os 4 e 5 (vigor 1900-01-01). Cap on the fiscal único's monthly pay as a
milli-percent of the rector's/president's base pay: 20 %, or with ≥ 3 AAF organic units 20 % + 7 % per unit beyond
SC and SAS, at most 100 %. -/
def tetoFiscalRate (unidadesAAF unidadesAlemSCSAS : Nat) : Rate :=
  if 3 ≤ unidadesAAF then min 100000 (20000 + 7000 * (unidadesAlemSCSAS : Int)) else 20000

/-- Source: DL 84/2019 [decreto] art. 201 n.os 4 e 5 (vigor 1900-01-01). Pay within the cap (exact, 10⁻⁵ cent units). -/
def remuneracaoFiscalValida (remuneracao vencReitor : Cents) (uAAF uExtra : Nat) : Bool :=
  decide (remuneracao * 100000 ≤ scaled vencReitor (tetoFiscalRate uAAF uExtra))

theorem n5_nunca_acima_reitor (a e : Nat) : tetoFiscalRate a e ≤ 100000 := by
  unfold tetoFiscalRate Rate; split <;> omega

theorem n5_teto_atingido : tetoFiscalRate 13 11 = 97000 ∧ tetoFiscalRate 14 12 = 100000 := by decide

/-- Two units short of the trigger: an institution with 2 AAF units stays at 20 % whatever else. -/
theorem n5_degrau (e : Nat) (h : 1 ≤ e) : tetoFiscalRate 2 e < tetoFiscalRate 3 e := by
  unfold tetoFiscalRate Rate; simp only [show ¬ (3 ≤ 2) by decide, if_false, show 3 ≤ 3 from Nat.le_refl 3,
    if_true]; omega

/-! ## Art. 203 -/

/-- Source: DL 84/2019 [decreto] art. 203 n.º 1 (vigor 1900-01-01). Files on multi-year commitments with 2019 expense
needing finance authorization must reach the MF by 15 November 2019. -/
def remessaTempestiva (entrada : Date) : Bool := decide (entrada ≤ (⟨2019, 11, 15⟩ : Date))

/-- Source: DL 84/2019 [decreto] art. 203 n.os 1 e 2 (vigor 1900-01-01). The file must proceed if timely and the DGO
central database is updated; if the database is not updated it may be stopped (discretion `travar`). -/
def prossegue203 (entrada : Date) (bdAtualizada travar : Bool) : Bool :=
  remessaTempestiva entrada && (bdAtualizada || !travar)

theorem n2_bd_atualizada_prossegue (t : Bool) : prossegue203 ⟨2019, 11, 15⟩ true t = true := by
  cases t <;> decide

end Law.Acts.DL_84_2019.P028
