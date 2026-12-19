import Law.Common
import Law.Prazos.Counting

/-!
# Varios batch 1876: Lei 44/2004, Lei 90/2009, Lei 43/2012 (PAEL), LO 2/2003, Portaria 1334-D/2010,
# Portaria 232/2017, Portaria 293/2018

## Articles formalized
* Lei 44/2004 art. 11: 120 days to regulate the law.
* Lei 90/2009 arts. 4 (qualifying periods), 5 (pension = 3 % of R/42 per year, best 3 of last 15 years,
  more favourable DL 187/2007 rule), 6 (30 % floor, 80 % cap), 10 n.ºs 1, 2, 5 (CGA subscribers), 11 (60 days).
* Lei 43/2012 arts. 1 (PAEL eligible debts, fund, no net-debt increase), 2 (Programme I / II), 3 (term and
  financing bounds, eligible amount, rateio), 5 (20 days / 5 days), 6 (plan duration, IMI sanction, suspension,
  cessation), 8 (5 days to the Tribunal de Contas), 10 (Programme I obligations, prior-authorisation threshold).
* LO 2/2003 arts. 15 (7500 signatories), 18 (grounds for judicial extinction), 39 (two years to adapt).
* Portaria 1334-D/2010 arts. 3 (fees), 4 (sharing), 5 (50 % for under-6s), 10 (entry into force).
* Portaria 232/2017 arts. 2 (Joker art. 5 n.º 5, art. 15 n.ºs 3 c), e), f) and 6 b)–d)) and 8 (Totosorteio
  art. 14 n.ºs 3 c)–e) and 6 b)–d)).
* Portaria 293/2018 art. 2 (course requirements: 20 trainees, coordinator, dossier kept 5 years).

## Modelling choices and readings
* Periods in "dias" are calendar days (`Date.addDays`), periods in months/years use `Law.Prazos.addMonths`.
  Entry-into-force dates of the parent acts are parameters (not read from the DB), except Portaria 1334-D/2010,
  published 2010-12-31 (header shown by `show`).
* Money in cents; `Rate` in milli-percent (100 % = 100000). Divisions truncate.
* Lei 90/2009 art. 5: annual remuneration totals are given most recent first; the last 15 entries are taken and the
  three highest summed. Art. 6 is applied to the n.º 1 amount; n.º 3 (DL 187/2007 art. 32, if more favourable) is a
  parameter amount compared afterwards. The art. 6 cap base ("a melhor das remunerações de referência") is a
  parameter `bestRef`; when it equals the reference remuneration the cap binds above 26 years and the floor below
  10 years (`floor_binds_iff`, `cap_binds_iff`). Art. 6 reads "inferior a 30 % ... e superior a 80 %" (a
  "nem" missing): read as both limits.
* Lei 90/2009 art. 10 n.º 2: the 50 % increase of P1 is capped so that P1 + P2 does not exceed the maximum; the
  original P1 is never reduced (`p1Augmented_ge`, `p1Augmented_cap`). Time units are the caller's choice.
* Lei 43/2012 art. 3 n.º 1: "montante máximo de financiamento obrigatório igual a 100 %" read as financing equal
  to 100 % of the eligible amount. Under rateio (n.º 4) the amount is bounded by the share fixed under the
  portaria (parameter) instead of the percentage bounds.
* Lei 43/2012 art. 10 n.º 1 a): the threshold is min(500 000, max(5 % of the chapter, 100 000)); the other
  bracketing of "no mínimo" gives the same number for every budget (`threshold_readings_agree`).
* Lei 43/2012 art. 6 n.º 3 refers to "alínea d) do número anterior" for the IMI maximum: kept as written (note).
* LO 2/2003 art. 18 n.º 1 d): accounts history as a list, most recent first; "cinco interpolados num período de
  10 anos" checked on every window of 10 consecutive years. b) needs 6 consecutive years; c) needs more than 6
  (`b_vs_c_six_years`).
* Portaria 1334-D/2010 art. 3: age in months. "menores de 25 anos" = under 300 months; "maiores de 25" read as
  everyone else (strictly read, age 25 would fall in no tier: `strict_age_reading_gap`, a drafting ambiguity, not a
  finding). "até 1 ano de idade" = at most 12 months. Urgent issuance (f, g) prevails over the exemption e) for
  urgent requests. Art. 5 halves whatever fee results on a first issuance to a child under 6.
* Portaria 1334-D/2010 art. 4: split of the certificate fee 50/50 per Lei 37/2006 art. 29 n.º 2 (read from the DB);
  2.5 % of the AIMA half is kept by the municipality; the municipal component is capped at 50 % of the fee.
* Prize values in cents. Amounts at or below 150 € are governed by unamended alíneas and are `outsideAmendment`.

## Findings
* `toto_5000_gap`: Totosorteio art. 14 n.º 3 (as amended by Portaria 232/2017 art. 8): d) covers
  «igual ou superior a (euro) 2.000 e inferior a (euro) 5.000», e) covers «superior a (euro) 5.000». A prize of
  exactly 5 000 € has no payment procedure (and no AML identification step) in n.º 3, whereas the Joker
  amendment (art. 2, art. 15 n.º 3 f)) and n.º 6 d) of the same article say «igual ou superior». N.º 2 of art. 14
  (read from the DB) still sends such prizes to the Departamento de Jogos, so only the procedure is missing.

## Left out
* Lei 44/2004 art. 13-A (triaged: spent rule for the 2007 bathing season).
* Lei 90/2009 art. 10 n.ºs 3–4 (reference / competence); Lei 43/2012 art. 6 n.ºs 1–2 contents of the plan
  (qualitative), art. 5 n.ºs 2–3 (procedure); LO 2/2003 art. 15 n.º 2 contents are one `Bool`.
* Portaria 293/2018 art. 2 n.ºs 4, 7, 9 (contents of documents) beyond one `Bool` each.
-/

namespace Law.Acts.Varios.P1876

open Law Law.Date

/-! ## Lei 44/2004 -/

/-- Source: Lei 44/2004 [corpo] art. 11 (vigor 1900-01-01). The Government must regulate the law within 120 days
of its entry into force. -/
def regulamentacaoDeadline (entradaEmVigor : Date) : Date := entradaEmVigor.addDays 120

/-! ## Lei 90/2009 -/

inductive Regime | geral | convergente | seguroSocialVoluntario
  deriving DecidableEq, Repr

/-- Source: Lei 90/2009 [corpo] art. 4 n.ºs 1–2 (vigor 2016-01-01). Qualifying period for the invalidity pension:
three calendar years with registered pay (general and convergent regimes), 36 months (voluntary insurance). -/
def prazoGarantiaCumprido (r : Regime) (anosCivisComRegisto mesesContribuicao : Nat) : Bool :=
  match r with
  | .geral | .convergente => anosCivisComRegisto ≥ 3
  | .seguroSocialVoluntario => mesesContribuicao ≥ 36

/-- Insertion into a list kept in decreasing order. -/
def insertDesc (x : Int) : List Int → List Int
  | [] => [x]
  | y :: ys => if x ≥ y then x :: y :: ys else y :: insertDesc x ys

def sortDesc : List Int → List Int
  | [] => []
  | x :: xs => insertDesc x (sortDesc xs)

/-- Source: Lei 90/2009 [corpo] art. 5 n.º 2 (vigor 2026-08-14). R = total of the three highest annual totals
among the last 15 years with registered pay (input: most recent first); reference remuneration = R/42. -/
def remuneracaoReferencia (anuais : List Cents) : Cents :=
  ((sortDesc (anuais.take 15)).take 3).foldl (· + ·) 0 / 42

/-- Source: Lei 90/2009 [corpo] art. 5 n.º 1 (vigor 2026-08-14). 3 % of the reference remuneration per relevant
calendar year (before the art. 6 limits). -/
def pensaoBruta (rr : Cents) (anos : Nat) : Cents := rr * 3000 * anos / 100000

/-- Source: Lei 90/2009 [corpo] art. 6 (vigor 1900-01-01). Floor 30 % of the reference remuneration, cap 80 % of
the best reference remuneration used for the statutory pension (`bestRef`). -/
def aplicarLimites (p rr bestRef : Cents) : Cents :=
  max (rr * 30000 / 100000) (min p (bestRef * 80000 / 100000))

/-- Source: Lei 90/2009 [corpo] art. 5 n.ºs 1 e 3 (vigor 2026-08-14). Pension of the general regime: art. 5 n.º 1
amount within the art. 6 limits, or the DL 187/2007 art. 32 amount (`alternativa`) if more favourable. -/
def pensao (anuais : List Cents) (anos : Nat) (bestRef alternativa : Cents) : Cents :=
  let rr := remuneracaoReferencia anuais
  max (aplicarLimites (pensaoBruta rr anos) rr bestRef) alternativa

/-- With `bestRef = rr` (taken as 100 €, the computation being linear in `rr`), the 30 % floor binds exactly below
10 years, and the 80 % cap binds exactly above 26 years (3 × 27 = 81 %); checked for 0 to 60 years. -/
theorem floor_binds_iff : ∀ anos : Fin 61,
    (pensaoBruta 10000 anos.val < 10000 * 30000 / 100000 ↔ anos.val < 10) := by decide

theorem cap_binds_iff : ∀ anos : Fin 61,
    (10000 * 80000 / 100000 < pensaoBruta 10000 anos.val ↔ 26 < anos.val) := by decide

/-- The pension is never below the more favourable DL 187/2007 amount nor below the 30 % floor. -/
theorem pensao_ge (anuais : List Cents) (anos : Nat) (b a : Cents) :
    a ≤ pensao anuais anos b a ∧
    remuneracaoReferencia anuais * 30000 / 100000 ≤ pensao anuais anos b a := by
  unfold pensao aplicarLimites
  constructor
  · exact Int.le_max_right _ _
  · exact Int.le_trans (Int.le_max_left _ _) (Int.le_max_left _ _)

/-- Source: Lei 90/2009 [corpo] art. 10 n.ºs 1–2 (vigor 2016-01-01). Arts. 5 to 9 apply to CGA subscribers enrolled
from 1993-09-01; those enrolled before get the P1 increase of n.º 2. -/
def inscritoDesde1993 (inscricao : Date) : Bool := decide (⟨1993, 9, 1⟩ ≤ inscricao)

/-- Source: Lei 90/2009 [corpo] art. 10 n.º 2 (vigor 2016-01-01). P1 service time increased by 50 %, the increase
limited so that P1 + P2 does not exceed the maximum relevant service time; no contributions on the increase. -/
def p1Augmented (p1 p2 maxTempo : Nat) : Nat := p1 + min (p1 / 2) (maxTempo - (p1 + p2))

theorem p1Augmented_ge (p1 p2 m : Nat) : p1 ≤ p1Augmented p1 p2 m := by
  unfold p1Augmented; omega

theorem p1Augmented_cap (p1 p2 m : Nat) :
    p1Augmented p1 p2 m + p2 ≤ max m (p1 + p2) := by
  unfold p1Augmented; omega

/-- Source: Lei 90/2009 [corpo] art. 10 n.º 5 (vigor 2016-01-01). The dependency supplement cannot be cumulated
with ADSE benefits for the same purpose. -/
def complementoDependenciaDevido (elegivel recebeADSEMesmoFim : Bool) : Bool := elegivel && !recebeADSEMesmoFim

/-- Source: Lei 90/2009 [corpo] art. 11 (vigor 1900-01-01). The Government must create the specialised commission
within 60 days of the law's entry into force. -/
def comissaoDeadline (entradaEmVigor : Date) : Date := entradaEmVigor.addDays 60

/-! ## Lei 43/2012 (PAEL) -/

def dataReferenciaPAEL : Date := ⟨2012, 3, 31⟩

/-- Source: Lei 43/2012 [corpo] art. 1 n.ºs 1–2 (vigor 1900-01-01). A municipal debt is covered by PAEL when it was
more than 90 days overdue and registered at DGAL at 2012-03-31, whatever its nature. -/
def dividaElegivel (vencimento : Date) (registadaDGAL : Bool) : Bool :=
  registadaDGAL && decide (vencimento.toDays + 90 < dataReferenciaPAEL.toDays)

/-- Source: Lei 43/2012 [corpo] art. 1 n.º 7 (vigor 1900-01-01). Fund available for PAEL: 1 000 000 000 € (cents). -/
def fundoPAEL : Cents := 100000000000

/-- Source: Lei 43/2012 [corpo] art. 1 n.ºs 4–5 (vigor 1900-01-01). The loan is allowed regardless of the medium/long
term debt limit, but may not raise the municipality's net debt. -/
def emprestimoAdmissivelEndividamento (endividamentoLiquidoAntes endividamentoLiquidoDepois : Cents) : Bool :=
  decide (endividamentoLiquidoDepois ≤ endividamentoLiquidoAntes)

inductive Programa | I | II
  deriving DecidableEq, Repr

/-- Source: Lei 43/2012 [corpo] art. 2 n.ºs 1–3 (vigor 1900-01-01). Programme I: financial rebalancing plan, structural
imbalance at 2011-12-31, or eligible municipality opting in; Programme II: the other municipalities with arrears of
more than 90 days at 2012-03-31; otherwise not covered. -/
def programa (planoReequilibrio desequilibrioEstrutural2011 optaPorI temAtrasos90 : Bool) : Option Programa :=
  if planoReequilibrio || desequilibrioEstrutural2011 || (temAtrasos90 && optaPorI) then some .I
  else if temAtrasos90 then some .II
  else none

/-- Source: Lei 43/2012 [corpo] art. 3 n.º 3 (vigor 1900-01-01). Eligible amount = arrears at 2012-03-31 minus the
reductions of OE 2012 art. 65 n.ºs 3–4 and the debts paid with the FRM (floored at zero). -/
def montanteElegivel (atrasos reducaoArt65 abatidoFRM : Cents) : Cents :=
  max 0 (atrasos - (reducaoArt65 + abatidoFRM))

/-- Source: Lei 43/2012 [corpo] art. 3 n.ºs 1, 2 e 4 (vigor 1900-01-01). Maximum term (years): 20 (Programme I),
14 (Programme II); no grace period. Amount: 100 % of the eligible amount (I), 50 % to 90 % (II); under rateio the
amount is bounded by the share allotted (`quotaRateio`). -/
def prazoMaximoAnos : Programa → Nat
  | .I => 20
  | .II => 14

def emprestimoAdmissivel (p : Programa) (prazoAnos : Nat) (diferimento : Bool)
    (montante elegivel : Cents) (rateio : Bool) (quotaRateio : Cents) : Bool :=
  prazoAnos ≤ prazoMaximoAnos p && !diferimento &&
  (if rateio then decide (0 < montante ∧ montante ≤ quotaRateio) else
    match p with
    | .I => decide (montante = elegivel)
    | .II => decide (elegivel * 50000 ≤ montante * 100000 ∧ montante * 100000 ≤ elegivel * 90000))

/-- Without rateio, a Programme II loan can never reach the full eligible amount that Programme I must finance. -/
theorem programaII_below_I (e m : Cents) (he : 0 < e) (t : Nat) (d : Bool) (q : Cents) :
    emprestimoAdmissivel .II t d m e false q = true → m < e := by
  intro h
  simp [emprestimoAdmissivel] at h
  unfold Cents at *
  omega

/-- Source: Lei 43/2012 [corpo] art. 5 n.º 1 (vigor 1900-01-01). Application within 20 consecutive days after the
form is published. -/
def prazoAdesao (publicacaoFormulario : Date) : Date := publicacaoFormulario.addDays 20

/-- Source: Lei 43/2012 [corpo] art. 5 n.º 4 (vigor 1900-01-01). Loan contract signed within five days of the final
decision. -/
def prazoContrato (decisaoFinal : Date) : Date := decisaoFinal.addDays 5

/-- Source: Lei 43/2012 [corpo] art. 6 n.º 1 (vigor 2021-11-19). The plan lasts as long as the loan. -/
def duracaoPlano (prazoEmprestimoAnos : Nat) : Nat := prazoEmprestimoAnos

/-- Source: Lei 43/2012 [corpo] art. 6 n.º 4 (vigor 2021-11-19). On failure to meet the rebalancing objectives the
contract may be terminated unless the municipality approves the maximum IMI rate or alternative measures of equal
effective revenue. -/
def contratoResoluvel (incumprimento aprovaIMIMaximo aprovaAlternativasIdenticas : Bool) : Bool :=
  incumprimento && !aprovaIMIMaximo && !aprovaAlternativasIdenticas

/-- Source: Lei 43/2012 [corpo] art. 6 n.ºs 6–9 (vigor 2021-11-19). The plan applies unless the loan is fully repaid
(n.º 8, final) or it is suspended: suspension needs the assembly's approval of the proposal made after the accounts
show the debt limit of Lei 73/2013 art. 52 met at 31 December, takes effect on DGAL's receipt of the communication,
and ends when the limit is breached. -/
def planoEmVigor (liquidado propostaAprovada limiteCumpridoNaProposta comunicacaoRecebidaDGAL
    limiteCumpridoAgora : Bool) : Bool :=
  !liquidado &&
  !(propostaAprovada && limiteCumpridoNaProposta && comunicacaoRecebidaDGAL && limiteCumpridoAgora)

/-- Source: Lei 43/2012 [corpo] art. 6 n.º 9 (vigor 2021-11-19). After full repayment no sanction under art. 11 may be
applied and pending proceedings are extinguished. -/
def sancaoArt11Possivel (liquidado : Bool) : Bool := !liquidado

theorem liquidado_encerra (a b c d : Bool) :
    planoEmVigor true a b c d = false ∧ sancaoArt11Possivel true = false := by
  simp [planoEmVigor, sancaoArt11Possivel]

/-- Source: Lei 43/2012 [corpo] art. 8 (vigor 1900-01-01). The contract goes to the Tribunal de Contas within five
days of signature. -/
def prazoTribunalContas (assinatura : Date) : Date := assinatura.addDays 5

/-- Source: Lei 43/2012 [corpo] art. 10 n.º 1 a) (vigor 2018-01-01). Threshold above which a new expense of a
Programme I municipality needs the assembly's prior authorisation: the lower of 500 000 € and 5 % of the budgeted
expenditure of its chapter, the latter at least 100 000 €. -/
def limiarAutorizacao (despesaCapitulo : Cents) : Cents :=
  min 50000000 (max (despesaCapitulo * 5000 / 100000) 10000000)

/-- The other bracketing (floor applied after the minimum) gives the same threshold for every budget. -/
theorem threshold_readings_agree (d : Cents) :
    limiarAutorizacao d = max (min 50000000 (d * 5000 / 100000)) 10000000 := by
  unfold limiarAutorizacao Cents; omega

/-- Source: Lei 43/2012 [corpo] art. 10 n.º 1 a) (vigor 2018-01-01). Prior authorisation of the municipal assembly
required (Programme I) for a new annual or multiannual expense above the threshold. -/
def requerAutorizacaoAM (p : Programa) (despesa despesaCapitulo : Cents) : Bool :=
  p == .I && decide (despesa > limiarAutorizacao despesaCapitulo)

/-- Source: Lei 43/2012 [corpo] art. 10 n.º 1 b)–c) (vigor 2018-01-01). Programme I: forecast documents to DGAL
during the five years after signature; no new public–private partnerships. -/
def submissaoDGALObrigatoria (p : Programa) (assinatura hoje : Date) : Bool :=
  p == .I && decide (hoje < Law.Prazos.addMonths assinatura 60)

def novaPPPPermitida (p : Programa) : Bool := p == .II

/-- Source: Lei 43/2012 [corpo] art. 10 n.ºs 2–4 (vigor 2018-01-01). The DL 38/2008 art. 15 n.ºs 2–3 obligations
apply to Programme I except for EU-funded charges (which are only communicated); no Government authorisation is
needed for unplanned charges within the plan's global limit. -/
def obrigacoesArt15Aplicam (p : Programa) (comparticipacaoFEEI : Bool) : Bool := p == .I && !comparticipacaoFEEI

def autorizacaoGovernoNecessaria (p : Programa) (previstoNoPlano : Bool) (totalTipo limiteGlobalPlano : Cents) :
    Bool :=
  p == .I && !previstoNoPlano && decide (totalTipo > limiteGlobalPlano)

/-! ## LO 2/2003 (political parties) -/

/-- Source: LO 2/2003 [corpo] art. 15 n.ºs 1–2 (vigor 1900-01-01). Registration requested by at least 7500 voters,
in writing, with all required documents and signatory data. -/
def requerimentoInscricaoValido (signatarios : Nat) (documentosCompletos : Bool) : Bool :=
  signatarios ≥ 7500 && documentosCompletos

/-- Some window of 10 consecutive years (list most recent first) with at least five years without accounts. -/
def cincoEmDez : List Bool → Bool
  | [] => false
  | l@(_ :: rest) => decide (((l.take 10).filter (· == false)).length ≥ 5) || cincoEmDez rest

/-- Three consecutive years without accounts. -/
def tresConsecutivos : List Bool → Bool
  | false :: false :: false :: _ => true
  | [] => false
  | _ :: rest => tresConsecutivos rest

/-- Source: LO 2/2003 [corpo] art. 18 n.º 1 a)–e) (vigor 2018-04-20). Grounds on which the Constitutional Court, at the
request of the Public Prosecutor, decrees extinction. `contas`: true = accounts presented, most recent first. -/
def extincaoJudicial (requerimentoMP armadoOuRacistaOuFascista : Bool) (anosSemCandidaturas anosSemListaTitulares : Nat)
    (contas : List Bool) (impossibilidadeReiteradaCitar : Bool) : Bool :=
  requerimentoMP &&
  (armadoOuRacistaOuFascista || anosSemCandidaturas ≥ 6 || anosSemListaTitulares > 6 ||
   tresConsecutivos contas || cincoEmDez contas || impossibilidadeReiteradaCitar)

/-- Six years suffice for b) but not for c). -/
theorem b_vs_c_six_years :
    extincaoJudicial true false 6 0 [] false = true ∧ extincaoJudicial true false 0 6 [] false = false := by
  decide

/-- Five years missing out of ten, never three in a row, is a ground. -/
theorem interpolados_example :
    extincaoJudicial true false 0 0 [false, true, false, false, true, false, true, false, true, true] false = true := by
  decide

/-- Source: LO 2/2003 [corpo] art. 39 (vigor 2008-05-15). Existing parties must adapt their statutes within two years
of the law's entry into force. -/
def prazoAdaptacaoEstatutos (entradaEmVigor : Date) : Date := Law.Prazos.addMonths entradaEmVigor 24

/-! ## Portaria 1334-D/2010 -/

inductive Canal | digital | presencial
  deriving DecidableEq, Repr

/-- Source: Portaria 1334-D/2010 [decreto] art. 3 n.º 1 a)–g) (vigor 2024-02-21). Fee (cents) per document of arts. 1–2;
age in months; urgent issuance only for art. 2 documents (`none` otherwise). -/
def taxaBase (c : Canal) (idadeMeses : Nat) (urgente documentoArt2 : Bool) : Option Cents :=
  let menor25 := idadeMeses < 300
  if urgente then
    if documentoArt2 then some (if menor25 then 5000 else 5300) else none
  else match c with
    | .digital => some (if menor25 then 1250 else 1500)
    | .presencial => some (if idadeMeses ≤ 12 then 0 else if menor25 then 1500 else 1800)

/-- Source: Portaria 1334-D/2010 [decreto] art. 5 (vigor 1900-01-01). First issuance to a child under 6: fee halved. -/
def taxa (c : Canal) (idadeMeses : Nat) (urgente documentoArt2 primeiraEmissao : Bool) : Option Cents :=
  (taxaBase c idadeMeses urgente documentoArt2).map fun t =>
    if primeiraEmissao && idadeMeses < 72 then t / 2 else t

/-- Source: Portaria 1334-D/2010 [decreto] art. 3 n.º 4 (vigor 2024-02-21). Autonomous change of address: 3 €. -/
def taxaAlteracaoMorada : Cents := 300

/-- Non-urgent: the digital channel is never dearer than in person, except for babies (exempt only in person). -/
theorem digital_le_presencial (a : Nat) (h : 12 < a) (u : Bool) :
    ∃ d p, taxaBase .digital a false u = some d ∧ taxaBase .presencial a false u = some p ∧ d ≤ p := by
  unfold taxaBase
  by_cases h25 : a < 300 <;> simp [h25, show ¬ a ≤ 12 by omega]

/-- Under the strict reading of "maiores/menores de 25 anos" (years), age 25 belongs to no tier. -/
theorem strict_age_reading_gap : ¬ ((25 : Nat) < 25 ∨ 25 > 25) := by decide

/-- Source: Portaria 1334-D/2010 [decreto] art. 4 n.ºs 1–3 (vigor 2024-02-21). Certificate fee split 50/50 between
municipality and AIMA (Lei 37/2006 art. 29 n.º 2); 2.5 % of the AIMA share is deducted for municipal costs. Returns
(municipality, AIMA). -/
def repartirTaxa (taxa : Cents) : Cents × Cents :=
  let aimaBruto := taxa / 2
  let deducao := aimaBruto * 2500 / 100000
  (taxa - aimaBruto + deducao, aimaBruto - deducao)

/-- Source: Lei 37/2006 [corpo] art. 29 n.º 2 (vigor 2023-10-29). 50 % of the certificate fee goes to the municipality,
50 % to AIMA when issued at the câmara municipal. -/
def quotaMunicipioLei37 : Rate := 50000

/-- Source: Portaria 1334-D/2010 [decreto] art. 4 n.º 2 (vigor 2024-02-21). Municipal component at most 50 % of the
art. 3 fee. -/
def componenteMunicipalAdmissivel (componente taxa : Cents) : Bool :=
  decide (componente * 100000 ≤ taxa * 50000)

theorem repartir_soma (t : Int) : (repartirTaxa t).1 + (repartirTaxa t).2 = t := by
  show (t - t / 2 + t / 2 * 2500 / 100000) + (t / 2 - t / 2 * 2500 / 100000) = t
  omega

/-- Source: Portaria 1334-D/2010 [decreto] art. 10 (vigor 1900-01-01). Entry into force 30 days after publication
(published 2010-12-31). -/
def entradaEmVigorPortaria : Date := (⟨2010, 12, 31⟩ : Date).addDays 30

theorem entrada_2011_01_30 : entradaEmVigorPortaria = ⟨2011, 1, 30⟩ := by decide +kernel

/-! ## Portaria 232/2017 (Joker, Totosorteio) -/

inductive Pagamento
  | outsideAmendment          -- ≤ 150 €: unamended alíneas
  | transferencia             -- transfer to the account indicated
  | transferenciaAposIdentificacao  -- at a mediator or the DJ, after AML identification
  | departamentoJogosAposIdentificacao  -- at the DJ only, after AML identification
  | semRegra                  -- no alínea covers the amount
  deriving DecidableEq, Repr

/-- Source: Portaria 232/2017 [decreto] art. 2 (vigor 1900-01-01). Joker Regulation art. 15 n.º 3 c), e), f) as
amended: payment of terminal-registered prizes by value (cents). -/
def pagamentoJoker (v : Cents) : Pagamento :=
  if v ≤ 15000 then .outsideAmendment
  else if v < 200000 then .transferencia
  else if v < 500000 then .transferenciaAposIdentificacao
  else .departamentoJogosAposIdentificacao

/-- Source: Portaria 232/2017 [decreto] art. 8 (vigor 1900-01-01). Totosorteio Regulation art. 14 n.º 3 c)–e) as
amended: e) covers only prizes «superior a» 5 000 €. -/
def pagamentoTotosorteio (v : Cents) : Pagamento :=
  if v ≤ 15000 then .outsideAmendment
  else if v < 200000 then .transferencia
  else if v < 500000 then .transferenciaAposIdentificacao
  else if v > 500000 then .departamentoJogosAposIdentificacao
  else .semRegra

/-- Finding: exactly 5 000 € has no procedure under Totosorteio art. 14 n.º 3; the two regulations agree elsewhere. -/
theorem toto_5000_gap :
    pagamentoTotosorteio 500000 = .semRegra ∧ pagamentoJoker 500000 = .departamentoJogosAposIdentificacao ∧
    ∀ v : Int, v ≠ 500000 → pagamentoTotosorteio v = pagamentoJoker v := by
  refine ⟨by decide, by decide, ?_⟩
  intro v hv
  unfold pagamentoTotosorteio pagamentoJoker
  by_cases h1 : v ≤ 15000 <;> simp [h1]
  by_cases h2 : v < 200000 <;> simp [h2]
  by_cases h3 : v < 500000 <;> simp [h3]
  have : v > 500000 := by omega
  simp [this]

inductive PagamentoOnline | outsideAmendment | contaAssociada | contaAposFormularioEMeioIdentificacao
  | contaAposIdentificacaoPessoalDJ
  deriving DecidableEq, Repr

/-- Source: Portaria 232/2017 [decreto] art. 2 (vigor 1900-01-01). Joker art. 15 n.º 6 b)–d) (also Portaria 232/2017
art. 8 for Totosorteio art. 14 n.º 6, same text): prizes of online bets. -/
def pagamentoOnline (v : Cents) : PagamentoOnline :=
  if v ≤ 15000 then .outsideAmendment
  else if v < 200000 then .contaAssociada
  else if v < 500000 then .contaAposFormularioEMeioIdentificacao
  else .contaAposIdentificacaoPessoalDJ

/-- Source: Portaria 232/2017 [decreto] art. 8 (vigor 1900-01-01). Totosorteio art. 14 n.º 6 b)–d): identical to
the Joker online rule. -/
def pagamentoOnlineTotosorteio (v : Cents) : PagamentoOnline := pagamentoOnline v

/-- Source: Portaria 232/2017 [decreto] art. 2 (vigor 1900-01-01). Joker art. 5 n.º 5: if the Departamento de Jogos so
determined and published it before bets are accepted, and no bet wins the Joker number or other categories, the
amounts go to the highest lower category with at least one winner (index in `vencedores`, ordered from 1st prize). -/
def categoriaBeneficiaria (determinadoEPublicitado : Bool) (vencedores : List Nat) : Option Nat :=
  if determinadoEPublicitado then vencedores.findIdx? (· > 0) else none

/-! ## Portaria 293/2018 -/

/-- Source: Portaria 293/2018 [decreto] art. 2 n.ºs 1–3, 8, 10 (vigor 2024-12-20). A CMTVDE training course is
compliant if it covers the five modules, its pedagogical coordinator holds the trainer certificate and is not a
trainer in the same course, it has at most 20 trainees, and every trainer is certified and judged adequate by IMT. -/
def cursoConforme (modulosCompletos coordenadorCertificado coordenadorEFormador : Bool) (formandos : Nat)
    (formadores : List (Bool × Bool)) : Bool :=
  modulosCompletos && coordenadorCertificado && !coordenadorEFormador && formandos ≤ 20 &&
  formadores.all (fun f => f.1 && f.2)

/-- Source: Portaria 293/2018 [decreto] art. 2 n.ºs 4–6 (vigor 2024-12-20). The technical-pedagogical dossier must be
kept for 5 years after the course ends. -/
def conservarDossierAte (conclusao : Date) : Date := Law.Prazos.addMonths conclusao 60

theorem curso_21_nao_conforme : cursoConforme true true false 21 [] = false := by decide

end Law.Acts.Varios.P1876
