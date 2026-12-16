import Law.Common

/-!
# DL 84/2019 (execution of the 2019 State Budget), batch 026: arts. 46 to 102

## Articles formalized
art. 46 (multi-year commitments: four economic years for contracts of up to 36 months; value limit raised to
1 000 000 € per year with national counterpart ≤ 200 000 €; 300 000 € for re-contracting a 2018 object under the
6 % / 4 % / 3 % price margins, award criterion and procedure; 2019 sectoral competences; 30-day decision for
authorizations up to 10 000 000 €; reprogramming by the sectoral member alone; central administration only),
47 (exemptions from LOE art. 60, in whole or from its n.º 2 only; 3 % margin of n.º 4; 45-day tacit approval;
20 000 € increase exception except art. 62 contracts; 2019 negotiation / direct award / urgent tender up to the EU
thresholds; art. 113 n.º 2 CCP disapplied; simplified direct award up to 10 000 € for family-farmer food),
48 (10 / 30 consecutive days for the consulted entities, then impossibility deemed shown; 10-day communication to
JurisAPP; scope of LOE art. 61), 52 (consular revenue used locally: impossibility of repatriation, or loss > 50 %;
local exchange rate when Banco de Portugal rates cause a loss > 50 %), 64 (SNS EPE replacement hiring: ≥ 120 days
absence, permanent replacement except doctors, one-for-one, no increase in headcount or staff costs; art. 157
dispensation), 66 (extension of unpaid leave: eligibility and the n.º 2 deadline), 68 (pay processing by the host
school; cleaning contracts within the chapter 03 appropriation), 73 (direct award for school design services ≥ 50 %
EU-funded, decision by 2019-12-31, up to the directive thresholds), 76 and 77 (promotion competitions: 10 years in
category, open-ended contract, more than one eligible candidate, caps, external-majority jury, by 2019-12-31),
81 (reporting deadlines to DGAL), 85 (Lojas de Cidadão: 15 years, 12 000 €/year net of space; €/m² ceilings by
zone), 87 (DGAL reporting deadlines), 88 (proportional maximum, duodecimal monthly transfers by day 16, culture
quarterly), 91 (30 days to forward invoices; proportional transfer for remaining months), 92 (deadline
2019-09-30), 96 (year-end deadlines for commitments, payment means and revenue collection), 102 (IGFSS FSE credit
lines up to 260 000 000 €, repaid by year end).

Triaged: art. 94 (organisational: monthly sending of proof of transfers, no decidable condition).

## Modelling choices and readings
* Money is `Cents`; rates are milli-percent (1 % = 1000). "não exceda, em X %, o preço ... de 2018" is
  `base · 100 000 ≤ preço2018 · (100 000 + X)` (exact, no rounding).
* Values of other acts (base limits of DL 197/99 art. 22 n.º 1 b), EU thresholds, ECPDESP art. 30 caps, the date of
  production of effects of the decree) are parameters; nothing about those acts is asserted here.
* "até" a threshold or a date is read inclusively (≤). Deemed-granted / deemed-shown rules fire on the day after the
  period ends (`addDays k < hoje`).
* Art. 46 n.os 2 and 3: when both apply the larger limit (n.º 2) is taken; "aumentado para" is applied as stated
  (not as max with the base, which is a parameter we do not know).
* Art. 46 n.º 3 a): "de 36 meses" is read literally as exactly 36 months. Contracts over 36 months fall in no band
  and cannot meet a) (`n3a_sem_escalao_acima_36`); the 36-month band is the most generous, so the margin jumps from
  6 % to none between 36 and 37 months. Not a finding: n.º 3 is an optional relief and n.º 1 also stops at 36 months.
* Art. 46 n.º 3 a) gives 6 % to a 36-month re-contract while art. 47 n.º 4 a) gives 3 % for the same 2018 object
  (`margens_46_47_diferem`); they relieve different rules (DL 197/99 value limit vs LOE art. 60 n.º 2).
* Art. 66 n.º 2 "até 31 de agosto de 2019 ou 60 dias antes do termo": reading A (adopted) is the later of the two
  dates; reading B the earlier. Under B a leave whose term ended in 2018 (covered by n.º 1) had a deadline before
  the decree was published (`n2_leitura_B_prazo_antes_publicacao`), so B empties part of n.º 1.
* Art. 76 n.º 1 / 77 n.º 1 "até serem atingidos os limites" vs n.º 3 "não exceda" / "não represente mais de 50 %":
  at exactly the cap n.º 3 allows opening and n.º 1 does not (`n77_fronteira_50`, `n76_fronteira`). We adopt n.º 3
  (the specific condition for opening). Note only: a one-unit boundary.
* Art. 81 a) "até 30 de maio de 2019 ou até 10 dias após decisão do órgão executivo": the later of the two dates.
  With a decision after 2019-06-20 the a) deadline falls after the b) deadline (`n81_a_depois_de_b`).
* Art. 88 n.º 3: "proporcional ao período desse ano" is read in days over 365 (2019 is not a leap year).
* Art. 91 n.º 3: "valor proporcional aos meses remanescentes" is annual × remaining months / 12.

## Notes (not findings)
* Art. 81 a) deadline 2019-05-30 is earlier than the decree's publication (2019-06-28, DB header)
  (`n81_a_antes_publicacao`): spent at birth unless the executive decision comes later.
* Art. 85 n.º 6: the €/m² ceilings do not say per which period (month or year); kept as a unit price.
* Art. 46 n.os 4 to 6, 47 n.os 11 b) c), 12, 13, 17, 73, 76, 77, 81, 87, 92, 96, 102 are 2019 measures; dates and
  thresholds are encoded as stated.

## Findings
None.

## Left out
Art. 46 n.os 8, 10, 12; art. 47 n.os 6, 8, 15, 16; art. 48 n.os 1, 2, 7; art. 52 n.os 1 to 3 (consignment of
revenue); art. 64 n.º 5; art. 68 n.os 1, 2, 5 to 7; art. 85 n.os 1 to 3, 5; art. 87 n.º 1 recipients; art. 88
n.os 1, 4; art. 91 n.º 1; art. 102 n.os 1, 4, 5 (competences, consignments, procedure without a decidable condition).
-/

namespace Law.Acts.DL_84_2019.P026

open Law

/-- Publication date of DL 84/2019 (DB header: Diário da República n.º 122/2019, Série I de 2019-06-28). -/
def publicacao : Date := ⟨2019, 6, 28⟩

/-- Later of two dates. -/
def laterOf (a b : Date) : Date := if a ≤ b then b else a

/-- Earlier of two dates. -/
def earlierOf (a b : Date) : Date := if a ≤ b then a else b

/-- `k` days before `t`. -/
def subDays (t : Date) (k : Nat) : Date := Date.ofDays (t.toDays - k)

/-- 100 % in milli-percent. -/
def cem : Rate := 100000

/-- `base` does not exceed `ref` by more than `m` (milli-percent). -/
def dentroMargem (base ref : Cents) (m : Rate) : Bool := decide (base * cem ≤ ref * (cem + m))

/-- Contract-formation procedures relevant to arts. 46 and 47. -/
inductive Procedimento where
  | concursoPublico
  | concursoLimitadoPreviaQualificacao
  /-- centralized acquisition under a framework agreement of ESPAP, SPMS or SUCH -/
  | acordoQuadroCentral
  | outro
  deriving DecidableEq, Repr

/-! ## Art. 46 -/

/-- Source: DL 84/2019 [decreto] art. 46 n.º 1 (vigor 1900-01-01). Time limit (economic years) of DL 197/99
art. 22 n.º 1 b): four years for contracts with execution period up to 36 months, else the base limit. -/
def limiteTemporal46 (baseAnos prazoExecMeses : Nat) : Nat :=
  if prazoExecMeses ≤ 36 then 4 else baseAnos

/-- Source: DL 84/2019 [decreto] art. 46 n.º 2 (vigor 1900-01-01). Eligibility for the 1 000 000 € yearly value
limit: majority non-reimbursable European/international funding, approved application, and a national counterpart
of at most 200 000 € in every following economic year. -/
def elegivel46n2 (maioritariamenteFundoPerdido candidaturaAprovada : Bool)
    (contrapartidaPorAno : List Cents) : Bool :=
  maioritariamenteFundoPerdido && candidaturaAprovada &&
    contrapartidaPorAno.all (fun c => decide (c ≤ 20000000))

/-- Source: DL 84/2019 [decreto] art. 46 n.º 3 a) (vigor 1900-01-01). Allowed excess (milli-percent) of the
annualized base price over the 2018 annualized contract price: 6 % at 36 months, 4 % from 24 to under 36, 3 %
under 24; no band above 36 months. -/
def margem46n3a (meses : Nat) : Option Rate :=
  if meses = 36 then some 6000
  else if 24 ≤ meses ∧ meses < 36 then some 4000
  else if meses < 24 then some 3000
  else none

/-- Source: DL 84/2019 [decreto] art. 46 n.º 3 (vigor 1900-01-01). Eligibility for the 300 000 € value limit:
same object as a contract in force in 2018 and the cumulative requirements a) price margin, b) award criterion,
c) public tender, limited tender with prequalification, or centralized framework acquisition. -/
def elegivel46n3 (identicoObjeto2018 : Bool) (meses : Nat) (precoBaseAnual preco2018Anual : Cents)
    (criterioConforme : Bool) (p : Procedimento) : Bool :=
  identicoObjeto2018 &&
  (match margem46n3a meses with
   | some m => dentroMargem precoBaseAnual preco2018Anual m
   | none => false) &&
  criterioConforme &&
  (p == .concursoPublico || p == .concursoLimitadoPreviaQualificacao || p == .acordoQuadroCentral)

/-- Source: DL 84/2019 [decreto] art. 46 n.º 2 (vigor 1900-01-01). Source: DL 84/2019 [decreto] art. 46 n.º 3
(vigor 1900-01-01). Source: DL 84/2019 [decreto] art. 46 n.º 11 (vigor 1900-01-01). Yearly value limit of DL 197/99
art. 22 n.º 1 b) for a central-administration entity: 1 000 000 € (n.º 2), else 300 000 € (n.º 3), else the base. -/
def limiteValor46 (adminCentral : Bool) (base : Cents) (n2 n3 : Bool) : Cents :=
  if !adminCentral then base
  else if n2 then 100000000 else if n3 then 30000000 else base

/-- Who asks for a multi-year charge authorization under art. 46 n.os 4 to 6. -/
inductive Requerente46 where
  /-- service or entity without payments in arrears, charges majority non-reimbursable EU/international funded -/
  | servicoSemAtrasosFundosUE
  /-- SEE company within Lei 8/2012 -/
  | empresaSEE
  /-- SNS entity or GEPAC (health / culture members) -/
  | snsOuGepac
  | outro
  deriving DecidableEq, Repr

/-- Source: DL 84/2019 [decreto] art. 46 n.º 4 (vigor 1900-01-01). Source: DL 84/2019 [decreto] art. 46 n.º 5
(vigor 1900-01-01). Source: DL 84/2019 [decreto] art. 46 n.º 6 (vigor 1900-01-01). In 2019 the sectoral member
(with delegation) is competent for the authorization of DL 127/2012 art. 11 n.º 2 for the listed requesters. -/
def competenciaSetorial46 (ano : Nat) (r : Requerente46) : Bool :=
  ano == 2019 && r != .outro

/-- Source: DL 84/2019 [decreto] art. 46 n.º 7 (vigor 1900-01-01). Deadline for authorizations up to
10 000 000 € (majority EU funded or recurrent services with the previous year's object) that depend on the
finance member: 30 days from entry of the request at DGO, if the file is complete; `none` otherwise. -/
def prazoDecisao46n7 (valor : Cents) (fundosUEouRecorrente dependeFinancas processoCompleto : Bool)
    (entradaDGO : Date) : Option Date :=
  if decide (valor ≤ 1000000000) && fundosUEouRecorrente && dependeFinancas && processoCompleto
  then some (entradaDGO.addDays 30) else none

/-- Source: DL 84/2019 [decreto] art. 46 n.º 9 (vigor 1900-01-01). A reprogramming of charges authorized under
DL 197/99 art. 22 n.º 1 needs only the sectoral member when it only stretches the expense period, the new end does
not pass the contract's authorized execution period and the total does not exceed the authorized total. -/
def soSetorial46n9 (autorizadoArt22 : Bool) (fimAntigo fimNovo fimExecucaoContrato : Date)
    (totalNovo totalAutorizado : Cents) : Bool :=
  autorizadoArt22 && decide (fimAntigo ≤ fimNovo) && decide (fimNovo ≤ fimExecucaoContrato) &&
    decide (totalNovo ≤ totalAutorizado)

/-- Contracts longer than 36 months have no price band under n.º 3 a), so cannot use the 300 000 € limit, while a
36-month contract gets the widest band. -/
theorem n3a_sem_escalao_acima_36 (m : Nat) (h : 36 < m) :
    margem46n3a m = none ∧ margem46n3a 36 = some 6000 := by
  refine ⟨?_, rfl⟩
  unfold margem46n3a
  have h1 : m ≠ 36 := by omega
  have h2 : ¬ (24 ≤ m ∧ m < 36) := by omega
  have h3 : ¬ m < 24 := by omega
  simp [h1, h2, h3]

theorem n3_inelegivel_acima_36 (o : Bool) (m : Nat) (h : 36 < m) (b r : Cents) (c : Bool) (p : Procedimento) :
    elegivel46n3 o m b r c p = false := by
  unfold elegivel46n3
  rw [(n3a_sem_escalao_acima_36 m h).1]
  simp

/-- A 36-month re-contract of a 2018 object priced 5 % above 2018 meets art. 46 n.º 3 a) but not art. 47 n.º 4 a). -/
theorem margens_46_47_diferem :
    dentroMargem 105 100 6000 = true ∧ dentroMargem 105 100 3000 = false := by decide

/-! ## Art. 47 -/

/-- The art. 60 LOE dispensations of art. 47 that turn on facts. -/
structure Aquisicao47 where
  /-- n.º 1: services with non-reimbursable European/international (e.g. NATO) funding, approved application -/
  financiamentoNaoReembolsavel : Bool
  /-- n.º 2: contract of an SEE company that is not an EPR -/
  empresaSEENaoEPR : Bool
  /-- n.º 3: multi-year charges authorized by the finance member -/
  plurianualAutorizadoFinancas : Bool
  /-- n.º 4: same object as a contract in force in 2018 -/
  identicoObjeto2018 : Bool
  precoBaseAnual : Cents
  preco2018Anual : Cents
  /-- n.º 4 b): award criterion of CCP art. 74 n.º 1 b) -/
  criterio74b : Bool
  procedimento : Procedimento
  /-- n.º 5: payment to INCM -/
  pagamentoINCM : Bool
  /-- n.º 9: global yearly increase of the entity against the previous year -/
  acrescimoAnualEntidade : Cents
  /-- n.º 9: contract of LOE art. 62 -/
  contratoArt62 : Bool
  /-- n.º 10: new entity, entity restructuring in 2018/2019, or no yearly reference -/
  semReferencial : Bool
  /-- n.º 11 a), d) to n): listed acquisition (not year-limited) -/
  listada11 : Bool
  /-- n.º 11 b), c): listed acquisition limited to 2019 -/
  listada11em2019 : Bool
  ano : Nat

/-- Source: DL 84/2019 [decreto] art. 47 n.º 4 (vigor 1900-01-01). Re-contract of a 2018 object: price ≤ 103 %
of the 2018 annualized price, CCP art. 74 n.º 1 b) criterion, public or limited tender with prequalification. -/
def recontrato47n4 (a : Aquisicao47) : Bool :=
  a.identicoObjeto2018 && dentroMargem a.precoBaseAnual a.preco2018Anual 3000 && a.criterio74b &&
    (a.procedimento == .concursoPublico || a.procedimento == .concursoLimitadoPreviaQualificacao)

/-- Source: DL 84/2019 [decreto] art. 47 n.º 1 (vigor 1900-01-01). Source: DL 84/2019 [decreto] art. 47 n.º 2
(vigor 1900-01-01). Source: DL 84/2019 [decreto] art. 47 n.º 10 (vigor 1900-01-01). Source: DL 84/2019 [decreto]
art. 47 n.º 11 (vigor 1900-01-01). Whole of LOE art. 60 disapplied. -/
def dispensaTotal47 (a : Aquisicao47) : Bool :=
  a.financiamentoNaoReembolsavel || a.empresaSEENaoEPR || a.semReferencial || a.listada11 ||
    (a.listada11em2019 && a.ano == 2019)

/-- Source: DL 84/2019 [decreto] art. 47 n.º 9 (vigor 1900-01-01). Increase up to 20 000 € against the previous
year, per entity: no prior authorization of LOE art. 60 n.os 1 to 3, except art. 62 contracts. -/
def excecao47n9 (a : Aquisicao47) : Bool :=
  decide (a.acrescimoAnualEntidade ≤ 2000000) && !a.contratoArt62

/-- Source: DL 84/2019 [decreto] art. 47 n.º 3 (vigor 1900-01-01). Source: DL 84/2019 [decreto] art. 47 n.º 5
(vigor 1900-01-01). Whether LOE art. 60 n.º 2 still applies to the acquisition. -/
def aplica60n2 (a : Aquisicao47) : Bool :=
  !(dispensaTotal47 a || a.plurianualAutorizadoFinancas || recontrato47n4 a || a.pagamentoINCM || excecao47n9 a)

/-- Whether the prior authorization of LOE art. 60 n.os 1 and 3 still applies. -/
def aplica60n1n3 (a : Aquisicao47) : Bool :=
  !(dispensaTotal47 a || excecao47n9 a)

/-- Source: DL 84/2019 [decreto] art. 47 n.º 7 (vigor 1900-01-01). Authorizations of LOE art. 60 n.º 4 and
opinions of art. 62 n.º 1 are deemed granted once 45 days from entry at DGO / DGAEP pass with no pronouncement. -/
def deferimentoTacito47 (entrada hoje : Date) (pronuncia : Bool) : Bool :=
  !pronuncia && decide (entrada.addDays 45 < hoje)

/-- Exceptional 2019 procedures of art. 47. -/
inductive Regime47 where
  /-- n.º 12: negotiation or prior consultation -/
  | negociacaoOuConsulta
  /-- n.º 13: direct award -/
  | ajusteDireto
  /-- n.º 17: urgent public tender (World Conference of Youth Ministers) -/
  | concursoUrgente
  deriving DecidableEq, Repr

/-- Source: DL 84/2019 [decreto] art. 47 n.º 12 (vigor 1900-01-01). Source: DL 84/2019 [decreto] art. 47 n.º 13
(vigor 1900-01-01). Source: DL 84/2019 [decreto] art. 47 n.º 17 (vigor 1900-01-01). The exceptional procedure
`r` may be used in 2019 for an expense listed under it, up to the EU threshold (parameter). -/
def regimeAdmissivel47 (_r : Regime47) (ano : Nat) (listada : Bool) (valor limiarEuropeu : Cents) : Bool :=
  ano == 2019 && listada && decide (valor ≤ limiarEuropeu)

/-- Source: DL 84/2019 [decreto] art. 47 n.º 14 (vigor 1900-01-01). CCP art. 113 n.º 2 limits are disapplied
for the n.º 13 a) (electronic surveillance) and c) (medical services) direct awards. -/
def afasta113n2 (alinea : Char) : Bool := alinea == 'a' || alinea == 'c'

/-- Source: DL 84/2019 [decreto] art. 47 n.º 18 (vigor 1900-01-01). Simplified direct award up to 10 000 € for
food supplied by holders of the Estatuto de Agricultor Familiar, by central or local administration. -/
def ajusteSimplificado47n18 (adminCentralOuLocal alimentar agricultorFamiliar : Bool) (valor : Cents) : Bool :=
  adminCentralOuLocal && alimentar && agricultorFamiliar && decide (valor ≤ 1000000)

/-- An art. 62 contract never benefits from the 20 000 € exception, however small the increase. -/
theorem n9_nao_cobre_art62 (a : Aquisicao47) (h : a.contratoArt62 = true) : excecao47n9 a = false := by
  simp [excecao47n9, h]

/-- Everything dispensed from LOE art. 60 n.os 1 and 3 is also dispensed from n.º 2. -/
theorem dispensa_n1n3_implica_n2 (a : Aquisicao47) (h : aplica60n1n3 a = false) : aplica60n2 a = false := by
  unfold aplica60n1n3 at h; unfold aplica60n2
  cases h1 : dispensaTotal47 a <;> cases h2 : excecao47n9 a <;> simp_all

/-! ## Art. 48 -/

/-- Source: DL 84/2019 [decreto] art. 48 n.º 3 (vigor 1900-01-01). Source: DL 84/2019 [decreto] art. 48 n.º 5
(vigor 1900-01-01). Consecutive-day period for the consulted entities: 10 days, or 30 for a global request
covering the activity plan. -/
def prazoPronuncia48 (pedidoGlobal : Bool) : Nat := if pedidoGlobal then 30 else 10

/-- Source: DL 84/2019 [decreto] art. 48 n.º 3 (vigor 1900-01-01). Impossibility of internal satisfaction is
deemed shown once the period passes from the request with no pronouncement. -/
def impossibilidadeDemonstrada48 (pedido hoje : Date) (pedidoGlobal pronuncia : Bool) : Bool :=
  !pronuncia && decide (pedido.addDays (prazoPronuncia48 pedidoGlobal) < hoje)

/-- Source: DL 84/2019 [decreto] art. 48 n.º 4 (vigor 1900-01-01). Deadline to communicate an external legal
representation contract to JurisAPP: 10 days from the contracting. -/
def prazoComunicacaoJurisAPP48 (contratacao : Date) : Date := contratacao.addDays 10

/-- Source: DL 84/2019 [decreto] art. 48 n.º 6 (vigor 1900-01-01). Source: DL 84/2019 [decreto] art. 48 n.º 8
(vigor 1900-01-01). Source: DL 84/2019 [decreto] art. 48 n.º 9 (vigor 1900-01-01). Source: DL 84/2019 [decreto]
art. 48 n.º 10 (vigor 1900-01-01). Whether LOE art. 61 n.º `k` applies: not to SEE public companies (art. 49
instead), not to information-systems work within the entity's mission, not to MNE external services; under the MAI
infrastructure programming law (Lei 10/2017) only n.os 3 and 4 apply. -/
def aplica61 (k : Nat) (empresaPublicaSEE sistemasInformacaoMissao servicoExternoMNE leiProgramacaoMAI : Bool) :
    Bool :=
  !empresaPublicaSEE && !sistemasInformacaoMissao && !servicoExternoMNE &&
    (!leiProgramacaoMAI || k == 3 || k == 4)

/-! ## Art. 52 -/

/-- Source: DL 84/2019 [decreto] art. 52 n.º 5 (vigor 1900-01-01). Source: DL 84/2019 [decreto] art. 52 n.º 6
(vigor 1900-01-01). Substantial loss: more than 50 % of the revenue. -/
def perdaSubstancial52 (perda receita : Cents) : Bool := decide (receita < perda * 2)

/-- Source: DL 84/2019 [decreto] art. 52 n.º 4 (vigor 1900-01-01). Source: DL 84/2019 [decreto] art. 52 n.º 5
(vigor 1900-01-01). Consular revenue may fund the post's operation, investment and social support in the country
of origin when repatriation is regularly impossible for reasons alien to MNE, or when external entities' exchange
rates cause it a loss over 50 %; using previous-year balances needs sectoral approval. -/
def usoLocalReceita52 (repatriacaoImpossivel perdaCambialExterna alheio usaSaldoAnterior aprovacaoSetorial : Bool)
    (perda receita : Cents) : Bool :=
  alheio && (repatriacaoImpossivel || (perdaCambialExterna && perdaSubstancial52 perda receita)) &&
    (!usaSaldoAnterior || aprovacaoSetorial)

/-- Source: DL 84/2019 [decreto] art. 52 n.º 6 (vigor 1900-01-01). Local exchange rate may be used for consular
service when Banco de Portugal rates cause a loss over 50 % of the revenue that would be collected. -/
def taxaLocal52 (alheio : Bool) (perda receitaQueSeriaArrecadada : Cents) : Bool :=
  alheio && perdaSubstancial52 perda receitaQueSeriaArrecadada

/-- Exactly half is not a substantial loss. -/
theorem metade_nao_substancial (r : Cents) : perdaSubstancial52 r (2 * r) = false := by
  simp [perdaSubstancial52]; omega

/-! ## Art. 64 -/

/-- Kind of replacement hire under art. 64 n.º 1. -/
inductive Contratacao64 where
  /-- a): fixed term of uncertain duration for an absence expected ≥ 120 days, with supporting document -/
  | termoIncerto (ausenciaPrevistaDias : Nat) (documento : Bool)
  /-- b): open-ended, replacing a worker who left definitively -/
  | semTermo (cessacaoDefinitiva : Bool)

/-- Source: DL 84/2019 [decreto] art. 64 n.º 1 (vigor 1900-01-01). Source: DL 84/2019 [decreto] art. 64 n.º 3
(vigor 1900-01-01). The top management body of the SNS EPE is competent for the replacement of a care worker;
b) does not apply to doctors. -/
def competenciaOrgao64 (funcoesAssistenciais medico : Bool) : Contratacao64 → Bool
  | .termoIncerto d doc => funcoesAssistenciais && decide (120 ≤ d) && doc
  | .semTermo c => funcoesAssistenciais && c && !medico

/-- Source: DL 84/2019 [decreto] art. 64 n.º 2 (vigor 1900-01-01). Cumulative requirements: one hire per worker
replaced, no increase in headcount nor (save the convergent-regime sickness specificity) in staff costs, and
art. 157 n.º 5 a) to d) met. -/
def requisitos64 (contratados aSubstituir efetivoAntes efetivoDepois : Nat) (encargosAntes encargosDepois : Cents)
    (ressalvaRPSC cumpre157 : Bool) : Bool :=
  decide (contratados ≤ aSubstituir) && decide (efetivoDepois ≤ efetivoAntes) &&
    (ressalvaRPSC || decide (encargosDepois ≤ encargosAntes)) && cumpre157

/-- Source: DL 84/2019 [decreto] art. 64 n.º 4 (vigor 1900-01-01). Fixed-term contracts are dispensed from
art. 157 when activity and staff costs are wholly financed by private / social-sector entities under protocols
with public entities for Government health policies. -/
def dispensa157_64 (termo financiamentoPrivadoIntegral protocolo : Bool) : Bool :=
  termo && financiamentoPrivadoIntegral && protocolo

theorem medico_sem_termo_nunca (c : Bool) (fa : Bool) :
    competenciaOrgao64 fa true (.semTermo c) = false := by
  simp [competenciaOrgao64]

/-! ## Art. 66 -/

/-- Source: DL 84/2019 [decreto] art. 66 n.º 1 (vigor 1900-01-01). An SNS-statute unpaid leave for work in an
SEE health establishment may be extended, by agreement and ministerial despacho, if it existed at the date of
production of effects or its maximum duration ended on or after 2018-01-01. -/
def prorrogavel66 (existenteNaProducaoEfeitos : Bool) (limiteDuracao : Date) (acordo despacho : Bool) : Bool :=
  (existenteNaProducaoEfeitos || decide ((⟨2018, 1, 1⟩ : Date) ≤ limiteDuracao)) && acordo && despacho

/-- Source: DL 84/2019 [decreto] art. 66 n.º 2 (vigor 1900-01-01). Deadline to request the extension, reading A:
the later of 2019-08-31 and 60 days before the end of the leave. -/
def prazoRequerimento66 (termo : Date) : Date := laterOf ⟨2019, 8, 31⟩ (subDays termo 60)

/-- Reading B of art. 66 n.º 2: the earlier of the two dates. -/
def prazoRequerimento66B (termo : Date) : Date := earlierOf ⟨2019, 8, 31⟩ (subDays termo 60)

/-- Under reading B a leave that ended on 2018-06-01 (within n.º 1) had to be requested before publication. -/
theorem n2_leitura_B_prazo_antes_publicacao :
    prorrogavel66 false ⟨2018, 6, 1⟩ true true = true ∧
    prazoRequerimento66B ⟨2018, 6, 1⟩ < publicacao ∧
    publicacao ≤ prazoRequerimento66 ⟨2018, 6, 1⟩ := by decide

/-! ## Art. 68 -/

/-- Source: DL 84/2019 [decreto] art. 68 n.º 3 (vigor 1900-01-01). Pay of staff in internal mobility paid by the
origin, or seconded to a public basic/secondary school, is processed by the host service when the origin is also
such a school. -/
def processaServicoExercicio68 (mobilidadeOuDeslocado origemEscolaPublica : Bool) : Bool :=
  mobilidadeOuDeslocado && origemEscolaPublica

/-- Source: DL 84/2019 [decreto] art. 68 n.º 4 (vigor 1900-01-01). Fixed-term part-time cleaning contracts may be
authorized while the total stays within the chapter 03 appropriation for the purpose. -/
def limpezaAutorizavel68 (encargosTotais dotacaoCap03 : Cents) : Bool := decide (encargosTotais ≤ dotacaoCap03)

/-! ## Art. 73 -/

/-- Source: DL 84/2019 [decreto] art. 73 n.º 1 (vigor 1900-01-01). Source: DL 84/2019 [decreto] art. 73 n.º 2
(vigor 1900-01-01). Direct award for school architecture/engineering design services under Portugal 2020, at least
50 % EU-funded, up to the applicable directive threshold, when the decision to contract is taken by 2019-12-31. -/
def ajusteDireto73 (financiamentoUE : Rate) (escolasPT2020 : Bool) (decisaoContratar : Date)
    (valor limiarDiretiva : Cents) : Bool :=
  decide (50000 ≤ financiamentoUE) && escolasPT2020 && decide (decisaoContratar ≤ ⟨2019, 12, 31⟩) &&
    decide (valor ≤ limiarDiretiva)

/-! ## Arts. 76 and 77 -/

/-- Source: DL 84/2019 [decreto] art. 76 n.º 2 (vigor 1900-01-01). Source: DL 84/2019 [decreto] art. 77 n.º 2
(vigor 1900-01-01). Candidate: open-ended contract with the institution and at least 10 years in the category. -/
def opositor (contratoIndeterminado : Bool) (antiguidadeAnos : Nat) : Bool :=
  contratoIndeterminado && decide (10 ≤ antiguidadeAnos)

/-- Source: DL 84/2019 [decreto] art. 76 n.º 4 (vigor 1900-01-01). Source: DL 84/2019 [decreto] art. 77 n.º 4
(vigor 1900-01-01). Jury mostly external to the institution. -/
def juriValido (externos total : Nat) : Bool := decide (total < 2 * externos)

/-- Source: DL 84/2019 [decreto] art. 76 n.º 1 (vigor 1900-01-01). Source: DL 84/2019 [decreto] art. 76 n.º 3
(vigor 1900-01-01). Polytechnic promotion competition may open by 2019-12-31 in an area with more than one eligible
candidate when coordinators do not exceed the ECPDESP art. 30 n.os 4/5 cap (parameter). -/
def podeAbrir76 (abertura : Date) (opositoresElegiveis coordenadores limite : Nat) : Bool :=
  decide (abertura ≤ ⟨2019, 12, 31⟩) && decide (1 < opositoresElegiveis) && decide (coordenadores ≤ limite)

/-- Literal art. 76 n.º 1: open only until the cap is reached. -/
def podeAbrir76n1 (coordenadores limite : Nat) : Bool := decide (coordenadores < limite)

/-- Source: DL 84/2019 [decreto] art. 77 n.º 1 (vigor 1900-01-01). Source: DL 84/2019 [decreto] art. 77 n.º 3
(vigor 1900-01-01). University promotion competition may open by 2019-12-31 in an area with more than one eligible
candidate when associate and full professors are not more than 50 % of career professors. -/
def podeAbrir77 (abertura : Date) (opositoresElegiveis associadosCatedraticos totalCarreira : Nat) : Bool :=
  decide (abertura ≤ ⟨2019, 12, 31⟩) && decide (1 < opositoresElegiveis) &&
    decide (2 * associadosCatedraticos ≤ totalCarreira)

/-- Literal art. 77 n.º 1: open only until 50 % is reached. -/
def podeAbrir77n1 (associadosCatedraticos totalCarreira : Nat) : Bool :=
  decide (2 * associadosCatedraticos < totalCarreira)

/-- At exactly 50 % n.º 3 allows opening, n.º 1 does not. -/
theorem n77_fronteira_50 (n : Nat) :
    podeAbrir77 ⟨2019, 1, 1⟩ 2 n (2 * n) = true ∧ podeAbrir77n1 n (2 * n) = false := by
  simp [podeAbrir77, podeAbrir77n1]; decide

theorem n76_fronteira (l : Nat) :
    podeAbrir76 ⟨2019, 1, 1⟩ 2 l l = true ∧ podeAbrir76n1 l l = false := by
  simp [podeAbrir76, podeAbrir76n1]; decide

/-! ## Art. 81 -/

/-- Source: DL 84/2019 [decreto] art. 81 (vigor 1900-01-01). Deadline a) for reporting permanent needs with an
inadequate bond: 2019-05-30 or 10 days after the executive body's decision, whichever is later. -/
def prazo81a (decisao : Option Date) : Date :=
  match decisao with
  | none => ⟨2019, 5, 30⟩
  | some d => laterOf ⟨2019, 5, 30⟩ (d.addDays 10)

/-- Source: DL 84/2019 [decreto] art. 81 (vigor 1900-01-01). Deadlines b) (open competitions) and c) (results). -/
def prazo81b : Date := ⟨2019, 6, 30⟩
def prazo81c : Date := ⟨2019, 9, 30⟩

theorem n81_a_antes_publicacao : prazo81a none < publicacao := by decide

/-- A decision on 2019-06-25 pushes deadline a) past deadline b). -/
theorem n81_a_depois_de_b : prazo81b < prazo81a (some ⟨2019, 6, 25⟩) := by decide

/-! ## Art. 85 -/

/-- Source: DL 84/2019 [decreto] art. 85 n.º 4 (vigor 1900-01-01). Lojas/Espaços Cidadão protocols: time limit
extended to 15 years, yearly expense per entity (excluding space occupancy) at most 12 000 €. -/
def protocoloLoja85 (anos : Nat) (despesaAnualSemEspaco : Cents) : Bool :=
  decide (anos ≤ 15) && decide (despesaAnualSemEspaco ≤ 1200000)

/-- Location zones of art. 85 n.º 6. -/
inductive Zona85 where
  | lisboa | porto | restoAML | restoAMP | restante
  deriving DecidableEq, Repr

/-- Source: DL 84/2019 [decreto] art. 85 n.º 6 (vigor 1900-01-01). Unit-price ceiling per m² (cents). -/
def tetoM2 : Zona85 → Cents
  | .lisboa => 1500
  | .porto => 1200
  | .restoAML => 1100
  | .restoAMP => 1000
  | .restante => 800

/-- Source: DL 84/2019 [decreto] art. 85 n.º 5 (vigor 1900-01-01). Source: DL 84/2019 [decreto] art. 85 n.º 6
(vigor 1900-01-01). DGTF opinion dispensed (mere communication) when the €/m² does not exceed the zone ceiling. -/
def dispensaParecerDGTF85 (z : Zona85) (valorM2 : Cents) : Bool := decide (valorM2 ≤ tetoM2 z)

/-- Ceilings strictly decrease from Lisbon to the rest of the territory. -/
theorem tetos_decrescentes :
    tetoM2 .restante < tetoM2 .restoAMP ∧ tetoM2 .restoAMP < tetoM2 .restoAML ∧
    tetoM2 .restoAML < tetoM2 .porto ∧ tetoM2 .porto < tetoM2 .lisboa := by decide

/-! ## Art. 87 -/

/-- Source: DL 84/2019 [decreto] art. 87 n.º 1 (vigor 1900-01-01). Source: DL 84/2019 [decreto] art. 87 n.º 2
(vigor 1900-01-01). Reporting to DGAL in 2019: transfer-calculation data by 20 June; INE overnight-stay data by
31 July. -/
def prazo87 (dormidasINE : Bool) : Date := if dormidasINE then ⟨2019, 7, 31⟩ else ⟨2019, 6, 20⟩

/-! ## Art. 88 -/

/-- Source: DL 84/2019 [decreto] art. 88 n.º 3 (vigor 1900-01-01). The 2019 transfer stays within the maximum
proportional to the days of effective decentralization (out of 365). -/
def dentroMaximo88 (transferido anual : Cents) (diasEfetivos : Nat) : Bool :=
  decide (transferido * 365 ≤ anual * diasEfetivos)

/-- Source: DL 84/2019 [decreto] art. 88 n.º 2 (vigor 1900-01-01). Duodecimal monthly instalment plus the
holiday/Christmas subsidies and allowances due that month (exact, units of 1/12 cent). -/
def prestacaoMensal88 (anual acrescimoMes : Cents) : Int := anual + 12 * acrescimoMes

/-- Source: DL 84/2019 [decreto] art. 88 n.º 5 (vigor 1900-01-01). Monthly transfers are due by day 16 of the
month; culture transfers are quarterly (no day fixed: `none`). -/
def prazoTransferencia88 (cultura : Bool) (ano mes : Nat) : Option Date :=
  if cultura then none else some ⟨ano, mes, 16⟩

theorem maximo88_nao_excede_anual (t a : Cents) (d : Nat) (ha : 0 ≤ a) (hd : d ≤ 365)
    (h : dentroMaximo88 t a d = true) : t ≤ a := by
  simp [dentroMaximo88] at h
  have h2 : a * (d : Int) ≤ a * 365 := Int.mul_le_mul_of_nonneg_left (by omega) ha
  have h3 : t * 365 ≤ a * 365 := Int.le_trans h h2
  exact Int.le_of_mul_le_mul_right h3 (by decide)

/-! ## Art. 91 -/

/-- Source: DL 84/2019 [decreto] art. 91 n.º 2 (vigor 1900-01-01). Deadline for the local authority to forward
the invoice to the formerly competent service: 30 days from its reception. -/
def prazoEnvioFatura91 (rececao : Date) : Date := rececao.addDays 30

/-- Source: DL 84/2019 [decreto] art. 91 n.º 3 (vigor 1900-01-01). Value transferred: proportional to the
remaining months still payable that year (exact, units of 1/12 cent). -/
def valorProporcional91 (anual : Cents) (mesesRemanescentes : Nat) : Int := anual * mesesRemanescentes

/-! ## Art. 92 -/

/-- Source: DL 84/2019 [decreto] art. 92 (vigor 1900-01-01). In the cases of Lei 50/2018 art. 4 n.º 2 b), the
procedure of a) may take place until 2019-09-30. -/
def procedimento92Tempestivo (data : Date) : Bool := decide (data ≤ ⟨2019, 9, 30⟩)

/-! ## Art. 96 -/

/-- Source: DL 84/2019 [decreto] art. 96 n.º 1 (vigor 1900-01-01). A charge may be contracted only if it can be
paid by 2020-01-05. -/
def encargoPermitido96 (pagamentoPossivelAte : Date) : Bool := decide (pagamentoPossivelAte ≤ ⟨2020, 1, 5⟩)

/-- Source: DL 84/2019 [decreto] art. 96 n.º 2 (vigor 1900-01-01). Payment means issued by 2019-12-31; a
re-emission reported to 2019-12-31 is valid if its effective value date is by 2020-01-05. -/
def emissaoValida96 (reemissao : Bool) (emissao dataValor : Date) : Bool :=
  if reemissao then decide (dataValor ≤ ⟨2020, 1, 5⟩) else decide (emissao ≤ ⟨2019, 12, 31⟩)

/-- Source: DL 84/2019 [decreto] art. 96 n.º 3 (vigor 1900-01-01). Revenue originated or authorized by
2019-12-31 and collected by 2020-01-05 counts for the 2019 budget execution. -/
def releva2019_96 (origem cobranca : Date) : Bool :=
  decide (origem ≤ ⟨2019, 12, 31⟩) && decide (cobranca ≤ ⟨2020, 1, 5⟩)

/-! ## Art. 102 -/

/-- Source: DL 84/2019 [decreto] art. 102 n.º 2 (vigor 1900-01-01). Source: DL 84/2019 [decreto] art. 102 n.º 3
(vigor 1900-01-01). IGFSS short-term credit lines for FSE-cofinanced training: at most 260 000 000 €, repaid by the
end of the 2019 budget year. -/
def linhaCredito102 (montante : Cents) (amortizacao : Date) : Bool :=
  decide (montante ≤ 26000000000) && decide (amortizacao ≤ ⟨2019, 12, 31⟩)

end Law.Acts.DL_84_2019.P026
