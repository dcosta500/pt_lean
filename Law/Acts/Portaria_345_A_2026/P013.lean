import Law.Common
import Law.Prazos.Counting

/-!
# Portaria 345-A/2026 (Regulamento dos Programas de Apoio às Artes), batch 013

Decreto art. 2; anexo arts. 7, 8, 9, 10, 11, 12, 13, 15, 19, 20, 24, 26, 27, 30, 32, 33, 34, 37, 38, 44, 46, 49, 50.

## Articles formalized
* decreto art. 2: 2026 majorations fixed in the avisos (n.º 1); transitional 10-consecutive-day lead of the aviso
  instead of art. 27 n.º 4 until 1 November 2026 (n.º 2); art. 37 extended to ongoing quadrennial renewals of
  entities seated in the Autonomous Regions (n.º 3).
* art. 7: opening in the civil year before the start (n.º 1), two/four-year modalities (n.º 2), running costs up
  to 60 % of the requested support unless the aviso sets another limit (n.º 4).
* art. 8: weighted final score of the sustained programme, 45/20/20/7,5/7,5, 0–20 scale, 60 % threshold.
* art. 9: single renewal of the quadrennial support, request window, necessary conditions (≥ 80 % evaluation).
* art. 10: projects up to 18 months; at least one opening per year; contracting 15 working days before start.
* art. 11: complementary support: preselected elsewhere, or at least 80 % of the cost secured.
* art. 12: weighted final score of the project programme, 60/30/10, 60 % threshold, default weights (n.º 3).
* art. 13: multi-year partnership contracts at least three months before the activities start (n.º 7).
* art. 15: new creators: 12-month limit and the access exclusions of n.ºs 4–5.
* art. 19: Saber Fazer: 24-month limit, limited competition among Rede members, exclusion of n.º 7.
* art. 20: opening only after the amount is fixed; application period of at least 15 working days.
* art. 24: simplified procedure decision within 30 working days.
* art. 26: register update within 30 working days of knowing of the change.
* art. 27: minimum application periods (30 / 15 working days) and 15-working-day lead of the aviso.
* art. 30: five working days to complete an application, else not admitted.
* art. 32: plenary deliberation deadline fixed by DGARTES at no more than 90 working days; change of area/region
  only with the applicant's express consent.
* art. 33: Declaração de Interesse Cultural: who gets it, issue deadline, 18-month validity.
* art. 34: definitive decision without pronouncements; plenary within 15 working days otherwise.
* art. 37: majoration rate between 5 % and 15 %, applied to the amount or level.
* art. 38: five working days for documents, 15 working days to sign, caducidade unless justified.
* art. 44: evaluation timeline (30 / 10 / 15 working days).
* art. 46: renewal opinion within 30 working days.
* art. 49: renewal contract: availability by the next quadrennial opening, 30 working days to sign, one extension,
  caducidade.
* art. 50: payment suspension grounds, 10-working-day hearing, suspension until regularised.

Triaged: none.

## Modelling choices and readings
* Days are day numbers (`Date.toDays`). "n dias úteis" after a trigger is `addC C.biz s n` for an arbitrary calendar
  `C` (start day excluded, only business days counted); "dias consecutivos" are calendar days.
* A lead time in "dias úteis" (arts. 10 n.º 2, 27 n.º 4) is counted back from the later act: there
  are at least n working days from the day of the earlier one, which counts, to the eve.
* Scores: art. 8's PF is kept exact as `40 × PF` (max 4000 = 100 %), art. 12's as `20 × PF` (max 2000 = 100 %).
* Decreto art. 2 n.º 2 "não é aplicável até 1 de novembro de 2026" is read on the formal opening date of the
  concurso, with 1 November itself still in the transitional period (inclusive "até").
* Art. 9 n.º 2 is read in months from the start of the support: request allowed from month 24 to
  `48 − 18 = 30`. The conditions of n.º 3 are introduced by «nomeadamente», so they are necessary, not sufficient;
  the director-general's decision stays a `Bool` input.
* Art. 38 n.º 4: documents are late when not submitted within the five working days of n.º 3; signing is late when
  not done within 15 working days of the contract being sent.
* Judgment calls ("fundamentadas", "motivo devidamente fundamentado e aceite", "causa imputável") are `Bool` inputs.
* A notice due some months or years before an act is counted back from the act
  (`Law.Prazos.mesesAntes`): the last day is the corresponding one, or the end of that month.

## Findings
None.

## Notes (not findings)
* Art. 27 n.º 1 does not list the Saber Fazer programme; its minimum period comes from art. 20 n.º 2 b) (also 15).
* Art. 24 n.º 3 (30 working days) and art. 44 n.º 3 (notification of the draft report) state no trigger / no
  deadline respectively; art. 24 is modelled with the trigger (submission) as an input.
* Art. 49 n.º 6 allows one extension without fixing its length; it is an input bounded by DGARTES's authorisation.
* Art. 37 n.º 1 puts the 5–15 % band in the declaração anual; decreto art. 2 n.º 1 moves the 2026 rates to the
  avisos. Whether the band binds those avisos is a reading (`majorationSetter`); nothing is computed on it.
* Art. 7 n.º 1 «até ao final do terceiro trimestre desse ano» is a purpose clause, not a deadline; it is not
  formalized beyond the year of opening.
* Art. 8 n.º 6: a candidate needs at least 3/20 on criterion a) (`art8_a_needs_three`), and under art. 12's default
  weights at least 7/20 on criterion a) (`art12_a_needs_seven`).

## Left out
* Aims, definitions and scope: arts. 13 n.ºs 1 to 6 (partnership agreements), 15 n.ºs 2 and 3, 19
  n.ºs 1, 2, 4 and 5, 33 n.ºs 2 to 4.
* Contents of documents: arts. 7 n.º 3 (description of the artistic project), 26 n.ºs 1 to 3 (the
  platform and the register), 38 n.ºs 1 and 2 (the contract), 46 n.º 1 and 49 n.ºs 1 and 4.
* What the aviso details: arts. 8 n.º 2, 12 n.º 2, 15 n.º 6, 20 n.º 2 a) and c) to j) (content of
  the announcement), 27 n.ºs 2 and 3 and 37 n.º 2.
* How the applications are examined, ordered and recorded: arts. 8 n.º 5, 12 n.º 6, 24 n.ºs 1 and 2,
  30 n.º 1, 32 n.ºs 1 to 3, 5, 6, 8 and 9, 34 n.ºs 2 and 4 and 46 n.º 3.
* What follows a decision: arts. 33 n.º 6 and 44 n.ºs 1, 5 and 6 (follow-up and publication), 38
  n.º 5 (the lapse is declared by despacho, after the hearing) and 49 n.º 7 (use of the amount
  freed).
-/

namespace Law.Acts.Portaria_345_A_2026.P013

open Law Law.Prazos

/-- `n` working days after day `s` (start excluded). -/
def bd (C : Cal) (s n : Nat) : Nat := addC C.biz s n

/-! ## Programmes -/

inductive Programme
  | sustentado | projetos | parceria | novosCriadores | saberFazer
  deriving DecidableEq, Repr

/-! ## Art. 7 — sustained support -/

inductive Modality | bienal | quadrienal
  deriving DecidableEq, Repr

/-- Source: Portaria 345-A/2026 [anexo] art. 7 n.º 2 (vigor 1900-01-01). Years of support per modality
(before any renewal under art. 9). -/
def modalityYears : Modality → Nat
  | .bienal => 2
  | .quadrienal => 4

/-- Source: Portaria 345-A/2026 [anexo] art. 7 n.º 1 (vigor 1900-01-01). The sustained programme opens in the
civil year before the year in which the support starts. -/
def art7OpeningYearOk (openingYear startYear : Nat) : Bool := openingYear + 1 == startYear

/-- Source: Portaria 345-A/2026 [anexo] art. 7 n.º 4 (vigor 1900-01-01). Running costs eligible up to 60 % of the
requested support, or another limit fixed in the aviso (in milli-percent). -/
def art7RunningCostsOk (requested running : Cents) (avisoLimit : Option Rate) : Bool :=
  let lim := avisoLimit.getD 60000
  decide (running * 100000 ≤ requested * lim)

/-! ## Art. 8 — sustained programme score -/

/-- Source: Portaria 345-A/2026 [anexo] art. 8 n.º 3 (vigor 1900-01-01). Each criterion is scored 0 to 20. -/
def scoreOk (x : Nat) : Bool := x ≤ 20

/-- Source: Portaria 345-A/2026 [anexo] art. 8 n.ºs 1 e 4 (vigor 1900-01-01).
`PF = [(a×45)+(b×20)+(c×20)+(d×7,5)+(e×7,5)] ÷ 20`, returned as `40 × PF` (percent). -/
def art8PF40 (a b c d e : Nat) : Nat := 90 * a + 40 * b + 40 * c + 15 * d + 15 * e

/-- Source: Portaria 345-A/2026 [anexo] art. 8 n.º 6 (vigor 1900-01-01). Support only for a final score of at
least 60 %. -/
def art8Eligible (a b c d e : Nat) : Bool := decide (60 * 40 ≤ art8PF40 a b c d e)

theorem art8_range (a b c d e : Nat) (ha : a ≤ 20) (hb : b ≤ 20) (hc : c ≤ 20) (hd : d ≤ 20) (he : e ≤ 20) :
    art8PF40 a b c d e ≤ 100 * 40 := by unfold art8PF40; omega

theorem art8_full_is_100 : art8PF40 20 20 20 20 20 = 100 * 40 := rfl

/-- Twelve out of twenty on every criterion is exactly the 60 % threshold. -/
theorem art8_all_twelve_eligible : art8Eligible 12 12 12 12 12 = true ∧ art8Eligible 11 12 12 12 12 = false := by
  decide

/-- The activity plan (criterion a)) needs at least 3/20 even with full marks elsewhere. -/
theorem art8_a_needs_three (a b c d e : Nat) (hb : b ≤ 20) (hc : c ≤ 20) (hd : d ≤ 20) (he : e ≤ 20)
    (h : art8Eligible a b c d e = true) : 3 ≤ a := by
  simp [art8Eligible, art8PF40] at h; omega

theorem art8_mono (a b c d e a' b' c' d' e' : Nat) (h1 : a ≤ a') (h2 : b ≤ b') (h3 : c ≤ c') (h4 : d ≤ d')
    (h5 : e ≤ e') (h : art8Eligible a b c d e = true) : art8Eligible a' b' c' d' e' = true := by
  simp [art8Eligible, art8PF40] at *; omega

/-! ## Art. 9 — renewal of the quadrennial support -/

/-- Source: Portaria 345-A/2026 [anexo] art. 9 n.º 2 (vigor 1900-01-01). Renewal may be requested after two years
of support and until one year and six months before its term (months since the start of a 48-month support). -/
def art9RequestWindow (month : Nat) : Bool := 24 ≤ month && month ≤ 48 - 18

theorem art9_window_nonempty : (List.range 49).filter art9RequestWindow = [24, 25, 26, 27, 28, 29, 30] := by
  decide

structure RenewalCase where
  modality : Modality
  priorRenewals : Nat
  requestMonth : Nat
  evaluationPct : Nat        -- comissão de acompanhamento global evaluation, percent
  newFourYearPlan : Bool     -- n.º 3 b)
  structureMaintained : Bool -- n.º 3 c) principles unchanged
  changesJustified : Bool    -- n.º 3 c) "desde que fundamentadas"
  directorGrants : Bool      -- n.º 1 despacho on the renewal commission's proposal

/-- Source: Portaria 345-A/2026 [anexo] art. 9 n.ºs 1–3 (vigor 1900-01-01). Necessary conditions for the single
renewal, for an equal period, of a quadrennial support. -/
def art9RenewalNecessary (r : RenewalCase) : Bool :=
  r.modality == .quadrienal && r.priorRenewals == 0 && art9RequestWindow r.requestMonth &&
  decide (80 ≤ r.evaluationPct) && r.newFourYearPlan && (r.structureMaintained || r.changesJustified)

/-- Source: Portaria 345-A/2026 [anexo] art. 9 n.º 1 (vigor 1900-01-01). Renewal is granted by despacho; the listed
conditions are necessary only ("nomeadamente"). -/
def art9Renewed (r : RenewalCase) : Bool := art9RenewalNecessary r && r.directorGrants

/-- Source: Portaria 345-A/2026 [anexo] art. 9 n.º 1 (vigor 1900-01-01). Renewal is "por igual período". -/
def art9RenewedYears : Nat := modalityYears .quadrienal

theorem art9_biennial_never (r : RenewalCase) (h : r.modality = .bienal) : art9Renewed r = false := by
  simp [art9Renewed, art9RenewalNecessary, h]

theorem art9_second_never (r : RenewalCase) (h : 0 < r.priorRenewals) : art9Renewed r = false := by
  have : (r.priorRenewals == 0) = false := by simp; omega
  simp [art9Renewed, art9RenewalNecessary, this]

/-! ## Art. 10 / 15 / 19 — execution limits -/

/-- Source: Portaria 345-A/2026 [anexo] art. 10 n.º 1 (vigor 1900-01-01) (18 months); art. 15 n.º 1 (12 months);
art. 19 n.º 3 g) (24 months). Maximum execution period in months, per programme. -/
def maxExecutionMonths : Programme → Option Nat
  | .projetos => some 18
  | .novosCriadores => some 12
  | .saberFazer => some 24
  | _ => none

def executionOk (p : Programme) (months : Nat) : Bool :=
  match maxExecutionMonths p with
  | some m => months ≤ m
  | none => true

/-- Source: Portaria 345-A/2026 [anexo] art. 10 n.º 2 (vigor 1900-01-01). At least one opening per
year. -/
def art10OpeningsOk (openingsInYear : Nat) : Bool := 1 ≤ openingsInYear

/-- Contracting at least 15 working days before the activities start, counted back from the start:
«até 15 dias úteis antes do início das atividades a apoiar».

Source: Portaria 345-A/2026 [anexo] art. 10 n.º 2 (vigor 1900-01-01); DL 4/2015 [anexo] art. 87 b),
c) (vigor 1900-01-01), counted back. -/
def art10ContractOk (C : Cal) (contract start : Nat) : Bool := bd C (contract - 1) 15 < start

/-- For activities that start on Friday 20 March 2026, Sunday the 1st is too late and Friday 27
February is in time. -/
example :
    let contracted := fun day : Date => art10ContractOk pt day.toDays (Date.toDays ⟨2026, 3, 20⟩)
    contracted ⟨2026, 3, 1⟩ = false ∧ contracted ⟨2026, 2, 27⟩ = true := by decide +kernel

/-! ## Art. 11 — complementary support -/

/-- Source: Portaria 345-A/2026 [anexo] art. 11 (vigor 1900-01-01). Eligible if preselected by a competition in a
programme recognised by DGARTES, or if at least 80 % of the total cost is secured. -/
def art11Eligible (preselectedRecognised : Bool) (totalCost secured : Cents) : Bool :=
  preselectedRecognised || decide (totalCost * 80 ≤ secured * 100)

/-! ## Art. 12 — project programme score -/

/-- Source: Portaria 345-A/2026 [anexo] art. 12 n.ºs 1, 3, 4 e 5 (vigor 1900-01-01). Default formula
`PF = [(a×60)+(b×30)+(c×10)] ÷ 20` as `20 × PF`, with «cada critério [...] pontuado de 0 a 20»; the
aviso may set other weights per domain (n.º 3). -/
def art12PF20 (a b c : Nat) : Nat := 60 * a + 30 * b + 10 * c

/-- Source: Portaria 345-A/2026 [anexo] art. 12 n.ºs 7–8 (vigor 1900-01-01). 60 % threshold; may be disapplied to
complementary support for projects preselected by competition. -/
def art12Eligible (complementaryWaived : Bool) (a b c : Nat) : Bool :=
  complementaryWaived || decide (60 * 20 ≤ art12PF20 a b c)

theorem art12_range (a b c : Nat) (ha : a ≤ 20) (hb : b ≤ 20) (hc : c ≤ 20) : art12PF20 a b c ≤ 100 * 20 := by
  unfold art12PF20; omega

theorem art12_a_needs_seven (a b c : Nat) (hb : b ≤ 20) (hc : c ≤ 20) (h : art12Eligible false a b c = true) :
    7 ≤ a := by
  simp [art12Eligible, art12PF20] at h; omega

/-! ## Art. 13 — partnership -/

/-- Source: Portaria 345-A/2026 [anexo] art. 13 n.º 7 (vigor 1900-01-01); DL 47344/1966 [anexo] art.
279 c) (vigor 1900-01-01), counted back. Multi-year partnership support is contracted at least three
months before the activities start. -/
def art13ContractOk (plurianual : Bool) (contract start : Date) : Bool :=
  !plurianual || decide (contract ≤ mesesAntes start 3)

/-- Contract of 30 November for a start on 28 February: the last day was 28 November. -/
example : art13ContractOk true ⟨2026, 11, 30⟩ ⟨2027, 2, 28⟩ = false := by decide

/-! ## Art. 15 — new creators -/

structure NewCreatorApp where
  months : Nat
  schoolContext : Bool          -- n.º 4
  inSustainedDirection : Bool   -- n.º 5 first part
  alreadySupportedSameArea : Bool -- n.º 5 second part

/-- Source: Portaria 345-A/2026 [anexo] art. 15 n.ºs 1, 4 e 5 (vigor 1900-01-01). Admissibility to the new
creators / first works programme. -/
def art15Admissible (x : NewCreatorApp) : Bool :=
  executionOk .novosCriadores x.months && !x.schoolContext && !x.inSustainedDirection &&
  !x.alreadySupportedSameArea

/-! ## Art. 19 / 20 — Saber Fazer -/

/-- Source: Portaria 345-A/2026 [anexo] art. 19 n.ºs 3 g), 6 e 7 (vigor 1900-01-01). Limited competition among
Rede members; no recreational handmade works without link to traditional practices; 24-month limit. -/
def art19Eligible (reteMember recreationalNoTradition : Bool) (months : Nat) : Bool :=
  reteMember && !recreationalNoTradition && executionOk .saberFazer months

/-- Source: Portaria 345-A/2026 [anexo] art. 20 n.ºs 1 e 2 b) (vigor 1900-01-01). The line opens only after the
amount is fixed by despacho; the application period is at least 15 working days. -/
def art20OpeningOk (C : Cal) (amountFixed : Bool) (periodStart periodEnd : Nat) : Bool :=
  amountFixed && decide (bd C periodStart 15 ≤ periodEnd)

/-! ## Art. 27 and decreto art. 2 n.º 2 — aviso -/

/-- Source: Portaria 345-A/2026 [anexo] art. 27 n.º 1 (vigor 1900-01-01); art. 20 n.º 2 b) for Saber Fazer.
Minimum application period in working days. -/
def minApplicationDays : Programme → Nat
  | .sustentado => 30
  | _ => 15

def applicationPeriodOk (C : Cal) (p : Programme) (periodStart periodEnd : Nat) : Bool :=
  bd C periodStart (minApplicationDays p) ≤ periodEnd

/-- The aviso is published at least 15 working days before the application period starts, counted
back from the start.

Source: Portaria 345-A/2026 [anexo] art. 27 n.º 4 (vigor 1900-01-01); DL 4/2015 [anexo] art. 87 b),
c) (vigor 1900-01-01), counted back. -/
def art27LeadOk (C : Cal) (publication opening : Nat) : Bool := bd C (publication - 1) 15 < opening

/-- For a period that starts on Friday 19 March 2027, Sunday 28 February is too late and Friday the
26th is in time. -/
example :
    let published := fun day : Date => art27LeadOk pt day.toDays (Date.toDays ⟨2027, 3, 19⟩)
    published ⟨2027, 2, 28⟩ = false ∧ published ⟨2027, 2, 26⟩ = true := by decide +kernel

/-- Source: Portaria 345-A/2026 [decreto] art. 2 n.º 2 (vigor 1900-01-01). Until 1 November 2026 the lead of
art. 27 n.º 4 does not apply; the aviso is published 10 consecutive days before the formal opening. -/
def transitionEnd : Date := ⟨2026, 11, 1⟩

def leadOk (C : Cal) (publication opening : Nat) : Bool :=
  if opening ≤ transitionEnd.toDays then publication + 10 ≤ opening
  else art27LeadOk C publication opening

/-- The transitional lead is never stricter than the permanent one. -/
theorem lead_transitional_weaker (C : Cal) (p o : Nat) (h : art27LeadOk C p o = true) : p + 10 ≤ o := by
  simp [art27LeadOk, bd] at h
  have := addC_ge C.biz (p - 1) 15
  omega

theorem leadOk_of_art27 (C : Cal) (p o : Nat) (h : art27LeadOk C p o = true) : leadOk C p o = true := by
  have := lead_transitional_weaker C p o h
  unfold leadOk; split <;> simp_all

/-! ## Art. 24, 26, 30, 32, 34 — procedural deadlines -/

/-- Source: Portaria 345-A/2026 [anexo] art. 24 n.º 3 (vigor 1900-01-01). Simplified procedure: decision notified
within 30 working days (trigger: submission, not stated in the text). -/
def art24DecisionOnTime (C : Cal) (submitted notified : Nat) : Bool := notified ≤ bd C submitted 30

/-- Source: Portaria 345-A/2026 [anexo] art. 26 n.º 4 (vigor 1900-01-01). Register updated within 30 working days
after knowledge of the change. -/
def art26UpdateOnTime (C : Cal) (known updated : Nat) : Bool := updated ≤ bd C known 30

/-- Source: Portaria 345-A/2026 [anexo] art. 30 n.º 2 (vigor 1900-01-01). An incomplete application is admitted
to appraisal only if completed within five working days of notification. -/
def art30Admitted (C : Cal) (complete : Bool) (notified : Nat) (completedOn : Option Nat) : Bool :=
  complete || match completedOn with
    | some d => d ≤ bd C notified 5
    | none => false

/-- Source: Portaria 345-A/2026 [anexo] art. 32 n.º 7 (vigor 1900-01-01). DGARTES fixes the deliberation period,
at most 90 working days. -/
def art32PeriodOk (fixedDays : Nat) : Bool := fixedDays ≤ 90

/-- Source: Portaria 345-A/2026 [anexo] art. 32 n.º 4 (vigor 1900-01-01). A change to area, domain or region
proposed by the commission needs the applicant's express agreement. -/
def art32ChangeApplies (proposed expressAgreement : Bool) : Bool := proposed && expressAgreement

/-- Source: Portaria 345-A/2026 [anexo] art. 34 n.ºs 1 e 3 (vigor 1900-01-01). Without pronouncements the draft
becomes definitive; with them, an extraordinary plenary within 15 working days of their receipt. -/
inductive Art34Outcome | definitive | plenaryBy (day : Nat)
  deriving DecidableEq, Repr

def art34Next (C : Cal) (pronouncements : Bool) (received : Nat) : Art34Outcome :=
  if pronouncements then .plenaryBy (bd C received 15) else .definitive

/-! ## Art. 33 — Declaração de Interesse Cultural -/

/-- Source: Portaria 345-A/2026 [anexo] art. 33 n.º 1 (vigor 1900-01-01). Issued, within 15 working days of the
final decision, to projects with at least 60 % of the maximum score and no support. `pf` in percent. -/
def art33Issued (pfPct : Nat) (funded : Bool) : Bool := decide (60 ≤ pfPct) && !funded

def art33IssueBy (C : Cal) (finalDecision : Nat) : Nat := bd C finalDecision 15

/-- Source: Portaria 345-A/2026 [anexo] art. 33 n.º 5 (vigor 1900-01-01). Valid 18 months from issue. -/
def art33Valid (issued day : Date) : Bool := decide (day.key ≤ (addMonths issued 18).key)

/-- Every holder of a Declaração under the art. 8 programme met the art. 8 n.º 6 support threshold and was left
unfunded: the declaration is exactly "eligible but not funded". -/
theorem art33_iff_eligible_unfunded (a b c d e : Nat) (funded : Bool) (hpf : art8PF40 a b c d e % 40 = 0) :
    art33Issued (art8PF40 a b c d e / 40) funded = (art8Eligible a b c d e && !funded) := by
  simp only [art33Issued, art8Eligible]
  congr 1; apply decide_eq_decide.mpr; omega

/-! ## Art. 37 and decreto art. 2 n.ºs 1, 3 — majorations -/

/-- Source: Portaria 345-A/2026 [anexo] art. 37 n.º 1 (vigor 1900-01-01). Insularity majoration between 5 % and
15 % (milli-percent). -/
def art37RateOk (r : Rate) : Bool := decide (5000 ≤ r ∧ r ≤ 15000)

/-- Source: Portaria 345-A/2026 [anexo] art. 37 n.º 3 (vigor 1900-01-01). Majoration on the support amount or the
funding level, exact in units of 10⁻⁵ cent. -/
def art37Majorated (base : Cents) (r : Rate) : Int := base * 100000 + scaled base r

theorem art37_bounds (base : Cents) (r : Rate) (hb : 0 ≤ base) (h : art37RateOk r = true) :
    base * 105000 ≤ art37Majorated base r ∧ art37Majorated base r ≤ base * 115000 := by
  simp only [art37RateOk, art37Majorated, scaled, decide_eq_true_eq] at *
  have h1 := Int.mul_le_mul_of_nonneg_left h.1 hb
  have h2 := Int.mul_le_mul_of_nonneg_left h.2 hb
  unfold Cents Rate at *
  constructor <;> omega

inductive RateSetter | declaracaoAnual | avisoAbertura
  deriving DecidableEq, Repr

/-- Source: Portaria 345-A/2026 [decreto] art. 2 n.º 1 (vigor 1900-01-01); Portaria 345-A/2026 [anexo] art. 37
n.º 1 (vigor 1900-01-01). For programmes of the 2026 declaração anual the rates are set in the avisos. -/
def majorationSetter (declarationYear : Nat) : RateSetter :=
  if declarationYear = 2026 then .avisoAbertura else .declaracaoAnual

/-- Source: Portaria 345-A/2026 [decreto] art. 2 n.º 3 (vigor 1900-01-01). Art. 37 applies to ongoing renewals of
quadrennial sustained supports of entities seated in the Azores or Madeira, at the conditions of the 2026
quadrennial aviso. -/
def art2n3Applies (ongoingAtEntry : Bool) (m : Modality) (seatedInRA : Bool) : Bool :=
  ongoingAtEntry && m == .quadrienal && seatedInRA

/-! ## Art. 38 — formalisation -/

/-- Source: Portaria 345-A/2026 [anexo] art. 38 n.ºs 3–4 (vigor 1900-01-01). Documents within five working days of
the notification of the homologated decision (unless already held); signature within 15 working days of the
contract being sent; otherwise caducidade, save a justified reason accepted by DGARTES. -/
def art38Caduca (C : Cal) (notified : Nat) (docsAlreadyHeld : Bool) (docsOn : Option Nat)
    (sent : Nat) (signedOn : Option Nat) (justifiedAccepted : Bool) : Bool :=
  let docsLate := !docsAlreadyHeld && (match docsOn with | some d => decide (bd C notified 5 < d) | none => true)
  let signLate := match signedOn with | some d => decide (bd C sent 15 < d) | none => true
  !justifiedAccepted && (docsLate || signLate)

theorem art38_justified_saves (C : Cal) (n : Nat) (h : Bool) (d : Option Nat) (s : Nat) (g : Option Nat) :
    art38Caduca C n h d s g true = false := by simp [art38Caduca]

/-! ## Art. 44 / 46 — evaluation and renewal opinion -/

/-- Source: Portaria 345-A/2026 [anexo] art. 44 n.ºs 2–4 (vigor 1900-01-01). Draft report within 30 working days of
the final report; pronouncement within 10 working days of notification; final report within 15 working days after
the pronouncement or the end of its period. -/
def art44DraftBy (C : Cal) (finalReport : Nat) : Nat := bd C finalReport 30
def art44PronounceBy (C : Cal) (draftNotified : Nat) : Nat := bd C draftNotified 10
def art44ApproveBy (C : Cal) (draftNotified : Nat) (pronounced : Option Nat) : Nat :=
  match pronounced with
  | some p => bd C p 15
  | none => bd C (art44PronounceBy C draftNotified) 15

/-- An early pronouncement never pushes the approval deadline later. -/
theorem art44_early_no_later (C : Cal) (n p : Nat) (hp : p ≤ art44PronounceBy C n) :
    art44ApproveBy C n (some p) ≤ art44ApproveBy C n none := by
  simp only [art44ApproveBy, bd]; exact addC_mono_s C.biz hp 15

/-- Source: Portaria 345-A/2026 [anexo] art. 46 n.º 2 (vigor 1900-01-01). Opinion of the monitoring commission
within 30 working days of the request. -/
def art46OpinionBy (C : Cal) (requested : Nat) : Nat := bd C requested 30

/-! ## Art. 49 — renewal contract -/

/-- Source: Portaria 345-A/2026 [anexo] art. 49 n.º 2 (vigor 1900-01-01). The instrument is made available at the
latest on the opening date of the next quadrennial competition. -/
def art49AvailableOk (available nextOpening : Nat) : Bool := available ≤ nextOpening

/-- Source: Portaria 345-A/2026 [anexo] art. 49 n.ºs 3 e 6 (vigor 1900-01-01). 30 working days to sign, extendable
once (length not fixed in the text) on a justified request made before the end, if DGARTES authorises. -/
def art49SignBy (C : Cal) (available : Nat) (extensionDays : Option Nat) : Nat :=
  match extensionDays with
  | some k => bd C (bd C available 30) k
  | none => bd C available 30

/-- Source: Portaria 345-A/2026 [anexo] art. 49 n.ºs 5 e 8 (vigor 1900-01-01). Caducidade on express renunciation,
or on failure to sign in time for a cause imputable to the beneficiary; a hearing is due except on renunciation. -/
def art49Caduca (C : Cal) (available : Nat) (extensionDays : Option Nat) (signedOn : Option Nat)
    (imputable renounced : Bool) : Bool :=
  renounced || (imputable && match signedOn with
    | some d => decide (art49SignBy C available extensionDays < d)
    | none => true)

def art49HearingDue (renounced : Bool) : Bool := !renounced

theorem art49_extension_later (C : Cal) (a k : Nat) : art49SignBy C a none ≤ art49SignBy C a (some k) := by
  simp only [art49SignBy, bd]; have := addC_ge C.biz (addC C.biz a 30) k; omega

/-! ## Art. 50 — payment suspension -/

structure Art50Breach where
  infoNotProvided : Bool   -- n.º 1 a)
  infoNotUpdated : Bool    -- n.º 1 b)
  irregularities : Bool    -- n.º 1 c)

/-- Source: Portaria 345-A/2026 [anexo] art. 50 n.ºs 1–3 (vigor 1900-01-01). Grounds for suspension; hearing of 10
working days; after it, if not cured (or decision maintained), payments stay suspended until regularisation. -/
def art50Ground (b : Art50Breach) : Bool := b.infoNotProvided || b.infoNotUpdated || b.irregularities

def art50HearingEnd (C : Cal) (notified : Nat) : Nat := bd C notified 10

def art50Suspended (C : Cal) (b : Art50Breach) (notified today : Nat) (curedBy : Option Nat) : Bool :=
  art50Ground b && decide (art50HearingEnd C notified < today) &&
    (match curedBy with | some d => decide (today < d) | none => true)

theorem art50_no_ground (C : Cal) (b : Art50Breach) (n t : Nat) (c : Option Nat) (h : art50Ground b = false) :
    art50Suspended C b n t c = false := by simp [art50Suspended, h]

end Law.Acts.Portaria_345_A_2026.P013
