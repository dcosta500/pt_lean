import Law.Common
import Law.Prazos.Auxiliares

/-!
# Varios batch 2058: assorted portarias 2020-2023 (agri-environment cycle, artisans' support, PASPVP funding,
# coloured-diesel marking, primary-care incentive, autorização de funcionamento fees, MENAC installation,
# informal carer, extraordinary price update, taxis)

## Articles formalized
* Portaria 298/2020 art. 3 (new two-year cycle of agri-environment commitments: covered actions, PU 2021, the
  7.8.1 exclusion, surfaces that transited to action 7.1).
* Portaria 285/2020 arts. 4 (4 IAS / 1 IAS support, reduction by 2020 fair support, bar on later fair support until
  2020-12-31), 5 (10 business-day decision with suspensions, budget limit), 6 (10 business-day acceptance, lapse
  unless motivo atendível), 7 (single payment within 15 business days), 8 (regulation within 3 business days),
  11 (in force from the day after publication until 2021-02-28).
* Portaria 200/2020 art. 5 (PASPVP allocation 10 M€, 5 M€ earmarked for candidatures i) / ii) executed by 2021-12-31).
* Portaria 39/2021 arts. 6 (minimum 0,01 ml marker per litre), 12 (250 € counter-test fee on confirmation),
  13 (effects from 2022-01-01, transitional regime until 2021-12-31).
* Portaria 54/2021 arts. 4 (35 %-95 % pay band per unit, in-person team work outside working hours, extended
  opening hours, no supplements), 5 n.º 2 (regulation within 15 business days), 8 (effects until 2021-12-31).
* Portaria 39/2022 art. 1 (225 € / 111 € fees, exemption for the mera comunicação prévia of art. 23.º-A).
* Portaria 164/2022 art. 3 (installation staffing, 5-day proposal, pay kept at origin).
* Portaria 100/2022 arts. 2 (household income strictly below 1,3 IAS) and 3 (reference amount 1,1 IAS).
* Portaria 54/2023 arts. 3 (30-day request with accountant's report), 4 (15-day appraisal), 5 (15 business-day
  authorisation, effects retroactive to 2023-01-01).
* Portaria 451/2023 arts. 1 (taxi vehicle requirements), 5 (advertising), 7 (transitional deadlines).

## Modelling choices and readings
* Business days ("dias úteis"): Monday-Friday that are not holidays; holidays are a parameter `holiday`. A deadline of
  n business days from a trigger is met up to the n-th business day after it (`withinBusinessDays`).
  Plain "dias" (Portaria 54/2023 arts. 3, 4; Portaria 164/2022 art. 3 n.º 4) are counted as calendar days; whether
  CPA art. 87 turns them into business days is outside this batch.
* "Entra em vigor no dia seguinte ao da sua publicação": publication dates are those of the DRE header shown by the DB
  (285/2020: 2020-12-11; 39/2021: 2021-02-22; 54/2021: 2021-03-10; 54/2023: 2023-02-24; 451/2023: 2023-12-22).
* Portaria 285/2020 art. 4 n.º 2 «reduzido em proporção do apoio já concedido» is read as: the amount minus the 2020
  fair support already granted, floored at 0. A pro-rata reading would need a base the text does not give.
* Portaria 54/2021 art. 4 n.º 1 b): the 35 %-95 % band is checked exactly in units of 10⁻⁵ cent (`scaled`).
  The reference consult values of Portaria 207/2017 are parameters.
* Portaria 100/2022 art. 2 «não pode ser igual ou superior a 1,3» is strict: `10 * income < 13 * IAS`.
* Portaria 451/2023 art. 1 n.º 3: "idade inferior a 10 anos" = the date is before the 10th anniversary of the first
  registration (a 29 February registration has its anniversary key on 29 February, compared lexicographically).
  Art. 7 n.º 1 «devem, até 31 de dezembro de 2025, cumprir» is read as: the age rule binds vehicles licensed at entry
  into force from 2026-01-01 on.
* Portaria 39/2021 art. 12: the fee is due only on confirmation; otherwise this article imposes none.

## Findings
None.

## Notes (not findings)
* Portaria 285/2020 art. 4 n.º 3 bars later fair support only until 2020-12-31, while the portaria is in force until
  2021-02-28 (art. 11) and the decision + acceptance + payment chain takes up to 35 business days; a support granted
  in 2021 carries no bar at all (`fair_bar_spent_before_expiry`). This is a time-limited rule as drafted.
* Portaria 298/2020 art. 3 n.º 3 b) «até 2022 inclusive»: since n.º 3 applies "nos termos previstos no n.º 1" (PU
  2021 only), the 2019/2020 distinction between a) and b) never changes the outcome
  (`transited_2019_2020_same_under_pu2021`), unless "até 2022" refers to the duration of the conversion operation.
* Portaria 54/2023 art. 5 n.º 2 «As autorizações referidas nos números anteriores» refers to one paragraph only, and
  the 15 business days have no stated trigger (taken as the submission under art. 4 n.º 2). Drafting slips.
* Portaria 39/2022 art. 1: the first paragraph lacks its "1 -" number in the DB text. Portaria 285/2020 art. 11 has
  the signature and a DRE id appended in the DB text. Artefacts.
* Portaria 54/2023 art. 5 n.º 2: the update produces effects from 2023-01-01, before the portaria entered into force
  (`price_update_retroactive`).

## Left out
Portaria 54/2021 art. 4 n.º 1 c), d) (rules of Despacho 5314/2020 and DGS guidelines: Bool inputs), art. 5 n.os 1, 3
(content of the regulation and of the proposal: organisational); Portaria 164/2022 art. 3 n.os 1, 6 (material support,
discretionary termination); the content of Portaria 451/2023 art. 3 n.º 1 and DL 101/2023 art. 11 (Bool inputs);
the content allowed on the stickers of Portaria 451/2023 art. 5 n.º 2 (Bool input).
-/

namespace Law.Acts.Varios.P2058

open Law
open Law.Prazos (calendario dentroDeDiasUteis semFeriados)

/-! ## Business-day counting -/

/-- `b` is not before the trigger `a`, nor after the last of the `n` business days that follow it.
-/
def withinBusinessDays (holiday : Date → Bool) (a b : Date) (n : Nat) : Bool :=
  decide (a ≤ b) && dentroDeDiasUteis (semFeriados holiday) a n b

def noHolidays : Date → Bool := fun _ => false

/-! ## Portaria 298/2020 art. 3 -/

inductive AgriAction
  | a7_1 | a7_3 | a7_4 | a7_6 | a7_7 | a7_8_1 | a7_9 | a7_12 | other
  deriving DecidableEq, Repr

structure CycleApplicant where
  action : AgriAction
  /-- Year of the PU (pedido único) in which the candidature was submitted. -/
  puYear : Nat
  meetsEligibility : Bool
  /-- Applied under art. 21.º-A n.º 1 of Portaria 55/2015. -/
  appliedUnder21A : Bool
  thoseCommitmentsActive : Bool
  deriving Repr

/-- Source: Portaria 298/2020 [corpo] art. 3 n.º 1 (vigor 1900-01-01). Actions in which the new cycle is opened. -/
def coveredAction : AgriAction → Bool
  | .other => false
  | _ => true

/-- Source: Portaria 298/2020 [corpo] art. 3 n.º 1 (vigor 1900-01-01). Duration of the new commitment cycle, years. -/
def cycleYears : Nat := 2

/-- Source: Portaria 298/2020 [corpo] art. 3 n.º 1 e 2 (vigor 1900-01-01). New cycle granted: covered action, PU 2021,
eligibility, and not 7.8.1 for holders of still-active art. 21.º-A Portaria 55/2015 commitments. -/
def newCycleGranted (c : CycleApplicant) : Bool :=
  coveredAction c.action && c.puYear == 2021 && c.meetsEligibility &&
    !(c.action == .a7_8_1 && c.appliedUnder21A && c.thoseCommitmentsActive)

inductive OrganicOp
  | conversion711 | maintenance712
  deriving DecidableEq, Repr

/-- Source: Portaria 298/2020 [corpo] art. 3 n.º 3 (vigor 1900-01-01). A surface that transited to action 7.1 in
`transitYear` may enter the new cycle in operation `op` in `year`: 2019 → 7.1.1 until 2021; 2020 → 7.1.1 until
2022; 2017 or 2018 → 7.1.2. -/
def transitedSurfaceAllowed (transitYear : Nat) (op : OrganicOp) (year : Nat) : Bool :=
  match op with
  | .conversion711 => (transitYear == 2019 && year ≤ 2021) || (transitYear == 2020 && year ≤ 2022)
  | .maintenance712 => transitYear == 2017 || transitYear == 2018

/-- Source: Portaria 298/2020 [corpo] art. 3 n.º 3 (vigor 1900-01-01). Combined with n.º 1 (candidature in PU 2021). -/
def transitedSurfaceStarts (c : CycleApplicant) (transitYear : Nat) (op : OrganicOp) : Bool :=
  c.action == .a7_1 && newCycleGranted c && transitedSurfaceAllowed transitYear op c.puYear

/-- Under n.º 1 (PU 2021) the different end years of n.º 3 a) and b) never matter. -/
theorem transited_2019_2020_same_under_pu2021 (c : CycleApplicant) (op : OrganicOp) :
    transitedSurfaceStarts c 2019 op = transitedSurfaceStarts c 2020 op := by
  unfold transitedSurfaceStarts newCycleGranted
  cases h : c.puYear == 2021 <;> cases op <;> simp_all [transitedSurfaceAllowed]

/-- The 7.8.1 exclusion of n.º 2 bites only while the old commitments remain active. -/
theorem raças_exclusion_needs_active (c : CycleApplicant) (h : c.thoseCommitmentsActive = false) :
    newCycleGranted c = (coveredAction c.action && c.puYear == 2021 && c.meetsEligibility) := by
  simp [newCycleGranted, h]

/-! ## Portaria 285/2020 -/

inductive Recipient285
  /-- art. 3 n.º 1 -/
  | n1
  /-- art. 3 n.º 2 -/
  | n2
  deriving DecidableEq, Repr

/-- Source: Portaria 285/2020 [corpo] art. 4 n.º 1 (vigor 1900-01-01). Non-repayable support: 4 IAS (art. 3 n.º 1
recipients) or 1 IAS (art. 3 n.º 2 recipients). -/
def baseSupport (ias : Cents) : Recipient285 → Cents
  | .n1 => 4 * ias
  | .n2 => ias

/-- Source: Portaria 285/2020 [corpo] art. 4 n.º 2 (vigor 1900-01-01). Reduced by the 2020 fair-participation
support already granted (`prior2020`, 0 if none), floored at 0. -/
def support (ias prior2020 : Cents) (r : Recipient285) : Cents :=
  max 0 (baseSupport ias r - prior2020)

theorem support_bounds (ias prior : Cents) (r : Recipient285) (hp : 0 ≤ prior) :
    0 ≤ support ias prior r ∧ support ias prior r ≤ max 0 (baseSupport ias r) := by
  unfold support
  simp only [Cents] at *
  constructor <;> omega

/-- Source: Portaria 285/2020 [corpo] art. 4 n.º 3 (vigor 1900-01-01). A recipient of this support cannot afterwards
benefit from fair-participation support of the Programa de Promoção das Artes e Ofícios until 2020-12-31. -/
def fairSupportBarred (receivedThisSupport : Bool) (receivedOn d : Date) : Bool :=
  receivedThisSupport && decide (receivedOn ≤ d) && decide (d ≤ ⟨2020, 12, 31⟩)

/-- Source: Portaria 285/2020 [corpo] art. 5 n.º 3 (vigor 1900-01-01). IEFP decides within 10 business days of the
candidature; the period is suspended for `suspendedBusinessDays` (requests for elements, hearing). -/
def decisionInTime (holiday : Date → Bool) (candidature decision : Date) (suspendedBusinessDays : Nat) : Bool :=
  withinBusinessDays holiday candidature decision (10 + suspendedBusinessDays)

/-- Source: Portaria 285/2020 [corpo] art. 5 n.º 4 (vigor 1900-01-01). Candidatures are approved up to the budget
allocation. -/
def approvableWithinBudget (alreadyApproved amount allocation : Cents) : Bool :=
  decide (alreadyApproved + amount ≤ allocation)

/-- Source: Portaria 285/2020 [corpo] art. 6 (vigor 1900-01-01). The acceptance term must be returned within 10
business days of notification; otherwise the approval lapses unless IEFP accepts a motivo atendível. `returned` is
the return date if any; `asOf` is the date at which lapse is assessed. -/
def approvalLapsed (holiday : Date → Bool) (notification : Date) (returned : Option Date) (asOf : Date)
    (motivoAtendivelAccepted : Bool) : Bool :=
  !motivoAtendivelAccepted &&
    match returned with
    | some r => !withinBusinessDays holiday notification r 10
    | none => decide (notification ≤ asOf) &&
      !dentroDeDiasUteis (semFeriados holiday) notification 10 asOf

/-- From Friday, 9 January 2026: the decision and the return of the term are due by Friday the 23rd.
On Saturday the decision is late and the approval has lapsed. -/
example :
    let nenhum := fun _ : Date => false
    [⟨2026, 1, 23⟩, ⟨2026, 1, 24⟩].map (decisionInTime nenhum ⟨2026, 1, 9⟩ · 0) =
      [true, false] ∧
    [⟨2026, 1, 23⟩, ⟨2026, 1, 24⟩].map (approvalLapsed nenhum ⟨2026, 1, 9⟩ none · false) =
      [false, true] ∧
    [⟨2026, 1, 23⟩, ⟨2026, 1, 24⟩].map (fun d => approvalLapsed nenhum ⟨2026, 1, 9⟩ (some d) d
      false) = [false, true] := by
  decide +kernel

/-- Source: Portaria 285/2020 [corpo] art. 7 (vigor 1900-01-01). Payment in one instalment within 15 business days of
the return of the acceptance term. -/
def paymentInTime (holiday : Date → Bool) (termReturned payment : Date) (instalments : Nat) : Bool :=
  instalments == 1 && withinBusinessDays holiday termReturned payment 15

/-- Term returned on Friday, 9 January 2026: the last day is Friday the 30th. -/
example : [30, 31].map (fun d => paymentInTime (fun _ => false) ⟨2026, 1, 9⟩ ⟨2026, 1, d⟩ 1) =
    [true, false] := by decide +kernel

/-- Source: Portaria 285/2020 [corpo] art. 11 (vigor 1900-01-01). Entry into force: the day after publication
(published 2020-12-11). -/
def entry285 : Date := ⟨2020, 12, 12⟩

/-- Source: Portaria 285/2020 [corpo] art. 11 (vigor 1900-01-01). In force from entry until 2021-02-28. -/
def inForce285 (d : Date) : Bool := decide (entry285 ≤ d) && decide (d ≤ ⟨2021, 2, 28⟩)

/-- Source: Portaria 285/2020 [corpo] art. 8 (vigor 1900-01-01). IEFP issues the regulation within 3 business days of
entry into force. -/
def regulationInTime285 (holiday : Date → Bool) (d : Date) : Bool := withinBusinessDays holiday entry285 d 3

/-- Entry on Saturday 2020-12-12: absent holidays, the regulation is due by Wednesday 2020-12-16. -/
theorem regulation285_last_day :
    regulationInTime285 noHolidays ⟨2020, 12, 16⟩ = true ∧
    regulationInTime285 noHolidays ⟨2020, 12, 17⟩ = false := by decide

/-- The art. 4 n.º 3 bar is spent while the portaria is still in force: any support received from 2021-01-01
carries no bar. -/
theorem fair_bar_spent_before_expiry (recv d : Date) (h : (⟨2021, 1, 1⟩ : Date) ≤ recv) :
    fairSupportBarred true recv d = false := by
  have hk : 20210101 ≤ recv.key := h
  simp only [fairSupportBarred, Bool.true_and, Bool.and_eq_false_iff, decide_eq_false_iff_not]
  by_cases h1 : recv ≤ d
  · right; intro h2
    have h1' : recv.key ≤ d.key := h1
    have h2' : d.key ≤ 20201231 := h2
    omega
  · left; exact h1

/-! ## Portaria 200/2020 art. 5 -/

/-- Source: Portaria 200/2020 [decreto] art. 5 n.º 2 (vigor 2021-06-12). Total PASPVP allocation: 10 000 000 €. -/
def paspvpAllocation : Cents := 1000000000

/-- Source: Portaria 200/2020 [decreto] art. 5 n.º 2 (vigor 2021-06-12). Of which 5 000 000 € earmarked. -/
def paspvpEarmarked : Cents := 500000000

structure PaspvpCandidature where
  submittedInTime : Bool
  approved : Bool
  /-- i) approved, transfer requirements of n.º 13 not met for reasons not imputable to the candidate -/
  transferUnmetNotImputable : Bool
  /-- ii) not approved for lack of reply to EMPA requests (n.º 11), not imputable to the candidate -/
  noReplyNotImputable : Bool
  deriving Repr

/-- Source: Portaria 200/2020 [decreto] art. 5 n.º 2 (vigor 2021-06-12). Candidatures that the earmarked 5 M€ may
fund, with financial execution by 2021-12-31. -/
def earmarkEligible (c : PaspvpCandidature) (executedOn : Date) : Bool :=
  c.submittedInTime &&
    ((c.approved && c.transferUnmetNotImputable) || (!c.approved && c.noReplyNotImputable)) &&
    decide (executedOn ≤ ⟨2021, 12, 31⟩)

/-- Source: Portaria 200/2020 [decreto] art. 5 n.º 2 (vigor 2021-06-12). Earmarked spending stays within 5 M€ and total
within 10 M€. -/
def withinPaspvpAllocation (earmarkedSpent otherSpent : Cents) : Bool :=
  decide (earmarkedSpent ≤ paspvpEarmarked) && decide (earmarkedSpent + otherSpent ≤ paspvpAllocation)

/-! ## Portaria 39/2021 -/

/-- Source: Portaria 39/2021 [corpo] art. 6 (vigor 1900-01-01). At least 0,01 ml (10 µl) of marker per litre of gasóleo. -/
def markingCompliant (markerMicrolitres litres : Nat) : Bool := decide (10 * litres ≤ markerMicrolitres)

/-- Source: Portaria 39/2021 [corpo] art. 12 (vigor 1900-01-01). Counter-test requested by an own-consumption company
after inspection: 250 € due to INCM if unmarked or deficiently marked fuel is confirmed. -/
def counterTestFee (requestedAfterInspection confirmed : Bool) : Cents :=
  if requestedAfterInspection && confirmed then 25000 else 0

/-- Source: Portaria 39/2021 [corpo] art. 13 n.º 1 (vigor 1900-01-01). Effects from 2022-01-01. -/
def newMarkingRegime (d : Date) : Bool := decide ((⟨2022, 1, 1⟩ : Date) ≤ d)

/-- Source: Portaria 39/2021 [corpo] art. 13 n.º 2 (vigor 1900-01-01). The transitional regime of art. 14.º-B n.º 2
Portaria 246-A/2016 for own-consumption supplies is kept until 2021-12-31. -/
def transitionalOwnConsumption (d : Date) : Bool := decide (d ≤ ⟨2021, 12, 31⟩)

/-- No gap and no overlap between the transitional regime and the new one, for any date with month in 1..12 and day in 1..31. -/
theorem marking_regimes_partition (d : Date) (hm1 : 1 ≤ d.m) (hm : d.m ≤ 12) (hd1 : 1 ≤ d.d) (hd : d.d ≤ 31) :
    (newMarkingRegime d != transitionalOwnConsumption d) = true := by
  simp only [newMarkingRegime, transitionalOwnConsumption, LE.le, Date.key]
  by_cases h : d.y * 10000 + d.m * 100 + d.d ≤ 2021 * 10000 + 12 * 100 + 31
  · have : ¬ (2022 * 10000 + 1 * 100 + 1 ≤ d.y * 10000 + d.m * 100 + d.d) := by omega
    simp [h, this]
  · have : 2022 * 10000 + 1 * 100 + 1 ≤ d.y * 10000 + d.m * 100 + d.d := by
      have : 2022 ≤ d.y := by omega
      omega
    simp [h, this]

/-! ## Portaria 54/2021 -/

/-- Source: Portaria 54/2021 [corpo] art. 7 (vigor 1900-01-01). Entry into force the day after publication (2021-03-10). -/
def entry54_2021 : Date := ⟨2021, 3, 11⟩

/-- Source: Portaria 54/2021 [corpo] art. 8 (vigor 1900-01-01). Effects until 2021-12-31. -/
def effects54_2021 (d : Date) : Bool := decide (entry54_2021 ≤ d) && decide (d ≤ ⟨2021, 12, 31⟩)

inductive IncentiveActivity
  /-- art. 3 n.º 3 a): medical consultations -/
  | medical
  /-- art. 3 n.º 3 b): consultations of other professionals -/
  | otherProfessional
  deriving DecidableEq, Repr

/-- Source: Portaria 54/2021 [corpo] art. 4 n.º 1 b) (vigor 1900-01-01). Reference value: first consultations
(i) or nursing / other professionals' consultations (ii), per Portaria 207/2017 (parameters). -/
def referenceValue (firstConsult otherConsult : Cents) : IncentiveActivity → Cents
  | .medical => firstConsult
  | .otherProfessional => otherConsult

/-- Source: Portaria 54/2021 [corpo] art. 4 n.º 1 b) (vigor 1900-01-01). The unit pay must lie between 35 % and 95 %
of the reference value (exact, units of 10⁻⁵ cent). -/
def unitPayAllowed (ref unitPay : Cents) : Bool :=
  decide (scaled ref 35000 ≤ unitPay * 100000) && decide (unitPay * 100000 ≤ scaled ref 95000)

/-- Source: Portaria 54/2021 [corpo] art. 4 n.º 1 a) (vigor 1900-01-01). In person, by teams, outside working hours
(n.º 3: for USF, art. 23.º DL 298/2007), within the effects period of art. 8; c) and d) as inputs. -/
def activityCompliant (inPerson byTeam outsideWorkingHours despacho5314 dgsGuidelines : Bool) (d : Date) : Bool :=
  inPerson && byTeam && outsideWorkingHours && despacho5314 && dgsGuidelines && effects54_2021 d

/-- Source: Portaria 54/2021 [corpo] art. 4 n.º 1 a) e n.º 5 (vigor 1900-01-01). Team pay is per unit, independent of
time spent, and no supplement or performance compensation of DL 298/2007 is added. -/
def teamPay (unitPay : Cents) (units : Nat) : Cents := unitPay * units

/-- Source: Portaria 54/2021 [corpo] art. 4 n.º 2 (vigor 1900-01-01). Opening hours extended to 22 h on business days
and to 10 h-14 h on Saturdays (`wd`: 0 = Monday … 6 = Sunday; hours in whole hours). -/
def extendedScheduleOk (wd opensAt closesAt : Nat) : Bool :=
  if wd < 5 then decide (22 ≤ closesAt)
  else if wd == 5 then decide (opensAt ≤ 10) && decide (14 ≤ closesAt)
  else true

/-- Source: Portaria 54/2021 [corpo] art. 5 n.º 2 (vigor 1900-01-01). The ARS / ULS regulation is approved within 15
business days of entry into force. -/
def regulationInTime54 (holiday : Date → Bool) (d : Date) : Bool :=
  withinBusinessDays holiday entry54_2021 d 15

/-- In force since 11 March 2021: the last day is Thursday, 1 April. Good Friday and the weekend
after it are late. -/
example : [1, 2, 3, 4].map (fun d => regulationInTime54 (fun t => calendario.hol t.toDays)
    ⟨2021, 4, d⟩) = [true, false, false, false] := by decide +kernel

theorem unitPay_band_monotone (ref p q : Cents) (hp : unitPayAllowed ref p = true)
    (hq : unitPayAllowed ref q = true) (r : Cents) (h1 : p ≤ r) (h2 : r ≤ q) : unitPayAllowed ref r = true := by
  simp only [unitPayAllowed, scaled, Bool.and_eq_true, decide_eq_true_eq] at *
  simp only [Cents] at *
  constructor <;> omega

/-! ## Portaria 39/2022 art. 1 -/

inductive FuncAct
  | priorCommunication
  | authorisationTitle
  deriving DecidableEq, Repr

/-- Source: Portaria 39/2022 [corpo] art. 1 (vigor 2023-08-23). Fees under DL 64/2007: prior communication 225 €;
initial or replacement authorisation title 111 €; the mera comunicação prévia of reconversion or capacity increase
(art. 23.º-A Portaria 262/2011) is exempt. -/
def funcFee (act : FuncAct) (mereCommReconversionOrIncrease : Bool) : Cents :=
  if mereCommReconversionOrIncrease then 0
  else match act with
    | .priorCommunication => 22500
    | .authorisationTitle => 11100

/-! ## Portaria 164/2022 art. 3 -/

/-- Source: Portaria 164/2022 [corpo] art. 3 n.os 2 e 3 (vigor 1900-01-01). Minimum installation staff: one técnico
superior from each of the SG Finanças and SG Justiça, and two operational/technical assistants of the SG Justiça. -/
def menacMinimumStaff (tsFinancas tsJustica assistantsJustica : Nat) : Bool :=
  decide (1 ≤ tsFinancas) && decide (1 ≤ tsJustica) && decide (2 ≤ assistantsJustica)

/-- Source: Portaria 164/2022 [corpo] art. 3 n.º 4 (vigor 1900-01-01). The SG proposal is made in the five days
following entry into force (calendar days). -/
def menacProposalInTime (entry proposal : Date) : Bool :=
  decide (entry < proposal) && decide (proposal ≤ entry.addDays 5)

/-- Source: Portaria 164/2022 [corpo] art. 3 n.º 5 (vigor 1900-01-01). Staff keep the pay of their post of origin,
paid by their SG, with no additional pay or allowance. -/
def menacPay (originPay : Cents) : Cents := originPay

/-! ## Portaria 100/2022 -/

/-- Source: Portaria 100/2022 [corpo] art. 2 (vigor 1900-01-01). Resource condition: reference household income
strictly below 1,3 IAS. -/
def carerResourceCondition (income ias : Cents) : Bool := decide (10 * income < 13 * ias)

/-- Source: Portaria 100/2022 [corpo] art. 3 (vigor 2025-01-01). Reference amount of the carer subsidy: 1,1 IAS
(exact, units of 10⁻⁵ cent). -/
def carerReferenceAmount (ias : Cents) : Int := scaled ias 110000

/-- The reference amount (1,1 IAS) itself satisfies the income condition (< 1,3 IAS). -/
theorem reference_below_ceiling (ias : Cents) (h : 0 < ias) :
    carerResourceCondition (11 * ias / 10) ias = true := by
  simp only [carerResourceCondition, decide_eq_true_eq]
  simp only [Cents] at *
  omega

/-! ## Portaria 54/2023 -/

/-- Source: Portaria 54/2023 [corpo] art. 7 (vigor 1900-01-01). Entry into force the day after publication (2023-02-24). -/
def entry54_2023 : Date := ⟨2023, 2, 25⟩

/-- Source: Portaria 54/2023 [corpo] art. 3 (vigor 1900-01-01). Request within 30 days of entry into force, with a
certified accountant's report showing an unforeseen change not inherent to contract risk, net of contractual
annual updates (judgment parts are inputs). -/
def updateRequestAdmissible (request : Date) (accountantReport notDefectOfForecast notInherentRisk
    netOfAnnualUpdates : Bool) : Bool :=
  decide (entry54_2023 ≤ request) && decide (request ≤ entry54_2023.addDays 30) &&
    accountantReport && notDefectOfForecast && notInherentRisk && netOfAnnualUpdates

/-- Source: Portaria 54/2023 [corpo] art. 4 (vigor 1900-01-01). Appraisal within 15 days; if the change is
recognised, submission to the Government within the same period. -/
def appraisalInTime (received appraisedOrSubmitted : Date) : Bool :=
  decide (received ≤ appraisedOrSubmitted) && decide (appraisedOrSubmitted ≤ received.addDays 15)

/-- Source: Portaria 54/2023 [corpo] art. 5 n.º 2 (vigor 1900-01-01). Joint authorisation within 15 business days
(counted from submission). -/
def authorisationInTime (holiday : Date → Bool) (submitted authorised : Date) : Bool :=
  withinBusinessDays holiday submitted authorised 15

/-- Submitted on Friday, 9 January 2026: the last day is Friday the 30th. -/
example : [30, 31].map (fun d => authorisationInTime (fun _ => false) ⟨2026, 1, 9⟩ ⟨2026, 1, d⟩) =
    [true, false] := by decide +kernel

/-- Source: Portaria 54/2023 [corpo] art. 5 n.º 2 (vigor 1900-01-01). The updated price applies from 2023-01-01. -/
def updatedPriceApplies (d : Date) : Bool := decide ((⟨2023, 1, 1⟩ : Date) ≤ d)

theorem price_update_retroactive :
    updatedPriceApplies ⟨2023, 2, 1⟩ = true ∧ decide ((⟨2023, 2, 1⟩ : Date) < entry54_2023) = true := by decide

/-! ## Portaria 451/2023 -/

/-- Source: Portaria 451/2023 [decreto] art. 9 (vigor 1900-01-01). Entry into force the day after publication
(2023-12-22). -/
def entry451 : Date := ⟨2023, 12, 23⟩

structure TaxiVehicle where
  lightPassengerNationalPlate : Bool
  hasMeterLightAndSigns : Bool
  closedBody : Bool
  wheelbaseMm : Nat
  doors : Nat
  doorsRight : Nat
  seatsInclDriver : Nat
  seaGreenAndBlack : Bool
  /-- newly assigned to the activity -/
  isNew : Bool
  firstRegistration : Date
  deriving Repr

/-- Source: Portaria 451/2023 [decreto] art. 1 n.os 1 e 2 (vigor 1900-01-01). Licensing requirements: light
passenger car with national plate, meter, light and signs, closed body, wheelbase ≥ 2,5 m, ≥ 4 doors with ≥ 2 on
the right, up to 9 seats with the driver; the colour rule e) only for new vehicles. -/
def taxiLicensable (t : TaxiVehicle) : Bool :=
  t.lightPassengerNationalPlate && t.hasMeterLightAndSigns && t.closedBody && decide (2500 ≤ t.wheelbaseMm) &&
    decide (4 ≤ t.doors) && decide (2 ≤ t.doorsRight) && decide (t.seatsInclDriver ≤ 9) &&
    (!t.isNew || t.seaGreenAndBlack)

/-- Source: Portaria 451/2023 [decreto] art. 1 n.º 3 (vigor 1900-01-01). Under 10 years from first registration. -/
def underTenYears (firstReg d : Date) : Bool := decide (d < ⟨firstReg.y + 10, firstReg.m, firstReg.d⟩)

/-- Source: Portaria 451/2023 [decreto] art. 7 n.º 1 (vigor 2025-07-09). Vehicles licensed at entry into force must
meet the age rule by 2025-12-31: it binds them from 2026-01-01. -/
def ageRuleBinds (licensedAtEntry : Bool) (d : Date) : Bool :=
  !licensedAtEntry || decide ((⟨2025, 12, 31⟩ : Date) < d)

/-- Source: Portaria 451/2023 [decreto] art. 1 n.º 3 (vigor 1900-01-01). Age compliance on date `d`, with the art. 7
n.º 1 grace period. -/
def taxiAgeCompliant (t : TaxiVehicle) (licensedAtEntry : Bool) (d : Date) : Bool :=
  !ageRuleBinds licensedAtEntry d || underTenYears t.firstRegistration d

/-- Source: Portaria 451/2023 [decreto] art. 7 n.º 2 (vigor 2025-07-09). Licensed vehicles have 90 days from entry
into force to comply with art. 3 n.º 1 (content of art. 3 is an input). -/
def art3Deadline : Date := entry451.addDays 90

/-- Source: Portaria 451/2023 [decreto] art. 7 n.º 2 (vigor 2025-07-09). Compliance with art. 3 n.º 1 on `d`. -/
def art3Compliant (licensedAtEntry art3n1Met : Bool) (d : Date) : Bool :=
  art3n1Met || (licensedAtEntry && decide (d ≤ art3Deadline))

/-- Source: Portaria 451/2023 [decreto] art. 7 n.º 3 (vigor 2025-07-09). Vehicles licensed by the entry into force of
DL 101/2023 adapt to its art. 11 within 90 days of the publication of the tariff regulation; meanwhile metrological
control may follow the previous rules. -/
def meterAdaptationAllowedOldRules (licensedByDL101 : Bool) (tariffRegPublished d : Date) : Bool :=
  licensedByDL101 && decide (tariffRegPublished ≤ d) && decide (d ≤ tariffRegPublished.addDays 90)

/-- A taxi first registered on 2014-06-01 and licensed at entry may still run on 2025-12-31 aged 11, but not on
2026-01-01; a vehicle licensed later is out on 2025-12-31. -/
theorem age_grace_period :
    let t : TaxiVehicle := ⟨true, true, true, 2600, 4, 2, 5, false, false, ⟨2014, 6, 1⟩⟩
    taxiAgeCompliant t true ⟨2025, 12, 31⟩ = true ∧ taxiAgeCompliant t true ⟨2026, 1, 1⟩ = false ∧
    taxiAgeCompliant t false ⟨2025, 12, 31⟩ = false := by decide +kernel

theorem art3Deadline_value : art3Deadline = ⟨2024, 3, 22⟩ := by decide +kernel

inductive AdArea
  | rearMudguards | sideDoors | sideWindows | roof | windscreenTop | rearWindowTopOrBottom | other
  deriving DecidableEq, Repr

/-- Source: Portaria 451/2023 [decreto] art. 5 n.º 1 (vigor 1900-01-01). Exterior advertising only on rear mudguards,
side doors (not windows) or roof. -/
def exteriorAdAllowed : AdArea → Bool
  | .rearMudguards | .sideDoors | .roof => true
  | _ => false

/-- Source: Portaria 451/2023 [decreto] art. 5 n.os 2 e 3 (vigor 1900-01-01). Stickers on the top of the windscreen or
top/bottom of the rear window: allowed content (input), self-adhesive, height ≤ 80 mm, not obstructing the driver's
view. -/
def stickerAllowed (area : AdArea) (allowedContent selfAdhesive obstructsView : Bool) (heightMm : Nat) : Bool :=
  (area == .windscreenTop || area == .rearWindowTopOrBottom) && allowedContent && selfAdhesive &&
    decide (heightMm ≤ 80) && !obstructsView

inductive LightPosition
  | centredFrontOfPanel | lateral | other
  deriving DecidableEq, Repr

/-- Source: Portaria 451/2023 [decreto] art. 5 n.os 4 e 5 (vigor 1900-01-01). With a roof panel (annex IV model,
self-adhesive stickers), the light device is centred on the front top of the panel or lateral, visible from front
and rear, and works as in art. 2 (input). -/
def roofPanelOk (panelPerAnnexIV selfAdhesive worksPerArt2 : Bool) (pos : LightPosition)
    (visibleFrontAndRear : Bool) : Bool :=
  panelPerAnnexIV && selfAdhesive && worksPerArt2 &&
    match pos with
    | .centredFrontOfPanel => true
    | .lateral => visibleFrontAndRear
    | .other => false

end Law.Acts.Varios.P2058
