import Law.Common

/-!
# Portaria 50/2020 (ISP exemptions and reduced rates: recognition and control), batch 007

## Articles formalized
art. 2 (beneficiaries: listed activity, declared activity unless dispensed, regular tax and contributory situation,
no revocation for violation in the 365 days before the request), 6 (coloured and marked diesel only through the
DGADR card; card personal; cancellation on revocation or on three years of non-use), 8 (card holders' obligations:
present the card, exclusive use, NIF/name match between invoice and card, return within five working days of the
cessation of the conditions, communications), 9 (communications in writing within five working days), 12 (grounds
on which DGADR may suspend the card, including one year of non-use), 18 (losses by force majeure communicated by the
2.nd working day after the event), 25 (fishing / aquaculture vessels: DGRM or ICNF instruct, five-day deadline to send
the list to AT, licence conditions of n.os 3 and 4), 38 (refuelling registered by card within five working days;
changes to the art. 36 elements communicated), 43 (usage regimes; ineligible equipment for "conta própria" on less
than 2 ha; 150 litres per irrigated hectare for diesel pumps; n.º 4 exclusion), 46 (five-day deadline to send the
list to AT).

Triaged: none.

## Modelling choices and readings
* Working days ("dias úteis"): Monday to Friday minus a `holiday` predicate supplied by the caller (public holidays
  are not in the DB text). A step done on day `act` for a trigger on day `t` meets an "n working days" deadline iff
  `t ≤ act` and fewer than `n` working days lie strictly between `t` and `act`, i.e. `act` is no later than the n-th
  working day after `t` (`withinWorkingDays`). Art. 18 "até ao 2.º dia útil seguinte" is the same with `n = 2`.
* Arts. 25 n.º 2 and 46 say "cinco dias" without "úteis": read as calendar days (`withinCalendarDays`). Any act
  timely under a calendar-day deadline is timely under the working-day deadline of the same length
  (`calendar_implies_working`).
* Art. 2 c): a revocation counts when it happened in the 365 days preceding the request, i.e. on a day `r` with
  `r < request` and `request − r ≤ 365`. Revocations on or after the request day are not covered by c).
* Non-use periods (arts. 6 n.º 3 and 12 d)) are measured in whole months: three years = 36, one year = 12.
  Suspension (art. 12) is a power of DGADR ("pode ser suspensa"): `suspensionGround` says when it is permitted;
  cancellation (art. 6 n.º 3, "são cancelados") is mandatory.
* Judgemental facts (evidence of violation, unjustified refusal, imputability, valid licences, competence areas) are
  `Bool` inputs.
* Art. 43: area in m² (2 ha = 20 000 m²), power in CV; the pump allowance 150 L/ha is 15 mL per m², exact.
  "sem prejuízo do referido no anexo i" is an input `anexoIAllows` (anexo I is outside this batch).

## Theorems
* `cancel_nonuse_implies_suspend`, `suspend_only_window`: the 12-month suspension threshold is reached before the
  36-month cancellation threshold; months 12–35 allow suspension only.
* `revocation_window_edges`: a revocation 365 days before the request disqualifies, 366 days before does not.
* `area_cliff`: for a 100 CV tractor in "conta própria", 19 999 m² is ineligible, 20 000 m² eligible.
* `tractor_80cv_ok`: exactly 80 CV is not excluded by n.º 2 a) ("superior a 80 CV").
* `n4_excludes_aquaculture`: n.os 2 and 3 never restrict aquaculture / xávega equipment.

## Notes (not findings)
* Art. 2 refers to "disposições legais referidas no número anterior", but art. 2 has a single paragraph; the
  provisions are those listed in art. 1 (CIEC art. 89.º n.º 1 and art. 93.º n.º 3). Drafting slip, no effect.
* Art. 43 n.º 1 a) includes xávega fishing equipment in "conta própria" only; b) and c) do not mention it.
* Art. 43 n.º 2 restricts only "conta própria"; "prestador complementar" on its own < 2 ha holding is not restricted.
  Consistent with its use on third-party holdings; not treated as a loophole.
* Art. 8 c), e), g) and art. 38 n.º 2 are communications, so art. 9 gives them the five-working-day deadline; the
  trigger (the change or event) is an input.
-/

namespace Law.Acts.Portaria_50_2020.P007

open Law

/-! ## Working-day and calendar-day deadlines -/

/-- A day number (as `Date.toDays`) is a working day: Monday–Friday and not a holiday. -/
def isWorkingDay (holiday : Date → Bool) (k : Nat) : Bool :=
  decide ((k + 2) % 7 < 5) && !holiday (Date.ofDays k)

/-- Number of working days strictly between day `a` and day `a + g`. -/
def workingDaysBetween (holiday : Date → Bool) (a : Nat) : Nat → Nat
  | 0 => 0
  | g + 1 => workingDaysBetween holiday a g + (if 0 < g && isWorkingDay holiday (a + g) then 1 else 0)

/-- Source: Portaria 50/2020 [decreto] art. 9 (vigor 1900-01-01). A step done on `act` for trigger `t` meets an
"n dias úteis" deadline: `act` is not later than the n-th working day after `t`. -/
def withinWorkingDays (holiday : Date → Bool) (n : Nat) (t act : Date) : Prop :=
  t.toDays ≤ act.toDays ∧ workingDaysBetween holiday t.toDays (act.toDays - t.toDays) < n

instance (holiday : Date → Bool) (n : Nat) (t act : Date) :
    Decidable (withinWorkingDays holiday n t act) := by
  unfold withinWorkingDays; exact inferInstance

/-- Calendar-day deadline of `n` days from `t`. -/
def withinCalendarDays (n : Nat) (t act : Date) : Prop :=
  t.toDays ≤ act.toDays ∧ act.toDays ≤ t.toDays + n

instance (n : Nat) (t act : Date) : Decidable (withinCalendarDays n t act) := by
  unfold withinCalendarDays; exact inferInstance

theorem workingDaysBetween_le (holiday : Date → Bool) (a g : Nat) :
    workingDaysBetween holiday a g ≤ g - 1 := by
  induction g with
  | zero => simp [workingDaysBetween]
  | succ g ih =>
    simp only [workingDaysBetween]
    split
    · rename_i h
      have : 0 < g := by simp at h; exact h.1
      omega
    · omega

/-- A step within `n ≥ 1` calendar days is also within `n` working days. -/
theorem calendar_implies_working (holiday : Date → Bool) (n : Nat) (hn : 1 ≤ n) (t act : Date)
    (h : withinCalendarDays n t act) : withinWorkingDays holiday n t act := by
  obtain ⟨h1, h2⟩ := h
  refine ⟨h1, ?_⟩
  have := workingDaysBetween_le holiday t.toDays (act.toDays - t.toDays)
  omega

/-- Source: Portaria 50/2020 [decreto] art. 9 (vigor 1900-01-01). Communications: in writing (e-mail preferred),
within five working days of the fact communicated. -/
def communicationTimely (holiday : Date → Bool) (inWriting : Bool) (fact sent : Date) : Prop :=
  inWriting = true ∧ withinWorkingDays holiday 5 fact sent

-- 2026-12-11 is a Friday: with no holidays the fifth working day after it is Friday 2026-12-18.
example : withinWorkingDays (fun _ => false) 5 ⟨2026, 12, 11⟩ ⟨2026, 12, 18⟩ := by decide
example : ¬ withinWorkingDays (fun _ => false) 5 ⟨2026, 12, 11⟩ ⟨2026, 12, 19⟩ := by decide
-- A holiday on Tuesday 2026-12-15 pushes the end to Monday 2026-12-21.
example : withinWorkingDays (fun d => d == ⟨2026, 12, 15⟩) 5 ⟨2026, 12, 11⟩ ⟨2026, 12, 21⟩ := by decide

/-! ## Art. 2 — beneficiaries -/

/-- Inputs of an applicant for an ISP exemption or reduced rate. -/
structure Applicant where
  /-- proven use of ISP products in the activities/equipment of the provisions listed in art. 1 -/
  usesInListedActivity : Bool
  activityDeclared : Bool
  /-- declaration dispensed by law or by the nature of the exemption -/
  declarationDispensed : Bool
  taxSituationRegular : Bool
  contributorySituationRegular : Bool
  /-- dates of decisions revoking the benefit on grounds of violation of its conditions -/
  revocationsForViolation : List Date

/-- Source: Portaria 50/2020 [decreto] art. 2 c) (vigor 1900-01-01). A revocation on day `r` falls in the
365 days preceding the request on day `req`. -/
def revocationInWindow (req r : Date) : Bool :=
  decide (r.toDays < req.toDays ∧ req.toDays - r.toDays ≤ 365)

/-- Source: Portaria 50/2020 [decreto] art. 2 (vigor 1900-01-01). Eligibility for exemption or reduced rate. -/
def eligible (a : Applicant) (req : Date) : Bool :=
  a.usesInListedActivity
  && (a.activityDeclared || a.declarationDispensed)
  && a.taxSituationRegular && a.contributorySituationRegular
  && !(a.revocationsForViolation.any (revocationInWindow req))

/-- Request 2026-03-02: a revocation on 2025-03-02 (365 days before) disqualifies, one on 2025-03-01 (366 days
before) or on the request day itself does not. -/
theorem revocation_window_edges :
    revocationInWindow ⟨2026, 3, 2⟩ ⟨2025, 3, 2⟩ = true ∧
    revocationInWindow ⟨2026, 3, 2⟩ ⟨2025, 3, 1⟩ = false ∧
    revocationInWindow ⟨2026, 3, 2⟩ ⟨2026, 3, 2⟩ = false := by decide

/-! ## Art. 6 and art. 12 — card cancellation and suspension -/

/-- Source: Portaria 50/2020 [decreto] art. 6 n.º 1 (vigor 1900-01-01). A benefit through coloured and marked diesel
is only granted through the DGADR card. -/
def colouredDieselBenefitAllowed (throughCard : Bool) : Bool := throughCard

/-- Source: Portaria 50/2020 [decreto] art. 6 n.º 3 (vigor 1900-01-01). The card is cancelled when the benefit is
revoked or after non-use for three years (36 months) or more. -/
def cardCancelled (benefitRevoked : Bool) (monthsUnused : Nat) : Bool :=
  benefitRevoked || decide (36 ≤ monthsUnused)

/-- Facts on which DGADR may suspend the card. -/
structure SuspensionFacts where
  evidenceViolationOrCessation : Bool
  /-- some condition of art. 2 is not met -/
  art2ConditionUnmet : Bool
  imputableToBeneficiary : Bool
  /-- evidence that a non-holder holds or uses the card (art. 6 n.º 2: personal and non-transferable) -/
  heldOrUsedByNonHolder : Bool
  unjustifiedRefusalToCooperate : Bool
  monthsUnused : Nat

/-- Source: Portaria 50/2020 [decreto] art. 12 (vigor 1900-01-01). DGADR may suspend the card (own initiative or at
the request of the competent entities) on any of grounds a) to d). -/
def suspensionGround (f : SuspensionFacts) : Bool :=
  f.evidenceViolationOrCessation
  || (f.art2ConditionUnmet && f.imputableToBeneficiary)
  || f.heldOrUsedByNonHolder
  || f.unjustifiedRefusalToCooperate
  || decide (12 ≤ f.monthsUnused)

/-- Non-use long enough for mandatory cancellation is always a suspension ground. -/
theorem cancel_nonuse_implies_suspend (f : SuspensionFacts) (h : cardCancelled false f.monthsUnused = true) :
    suspensionGround f = true := by
  simp [cardCancelled] at h
  simp [suspensionGround]
  omega

/-- Between 12 and 35 months of non-use the card may be suspended but is not cancelled. -/
theorem suspend_only_window (m : Nat) (h1 : 12 ≤ m) (h2 : m < 36) :
    cardCancelled false m = false ∧
    suspensionGround ⟨false, false, false, false, false, m⟩ = true := by
  simp [cardCancelled, suspensionGround]; omega

/-! ## Art. 8 — obligations of card holders -/

/-- One refuelling with coloured and marked diesel. -/
structure Refuelling where
  cardPresented : Bool
  usedOnlyInAuthorisedActivityAndEquipment : Bool
  invoiceName : String
  invoiceNif : Nat
  cardName : String
  cardNif : Nat

/-- Source: Portaria 50/2020 [decreto] art. 8 a), b), d) (vigor 1900-01-01). A refuelling complies: card presented,
exclusive authorised use, invoice name and NIF match those of the card. -/
def refuellingCompliant (r : Refuelling) : Bool :=
  r.cardPresented && r.usedOnlyInAuthorisedActivityAndEquipment
  && r.invoiceName == r.cardName && r.invoiceNif == r.cardNif

/-- Source: Portaria 50/2020 [decreto] art. 8 f) (vigor 1900-01-01). The card is returned within five working days
of the cessation of the conditions of the benefit. -/
def cardReturnTimely (holiday : Date → Bool) (cessation returned : Date) : Prop :=
  withinWorkingDays holiday 5 cessation returned

/-- Source: Portaria 50/2020 [decreto] art. 8 c), e), g) (vigor 1900-01-01). Communications of relevant changes,
identification/contact data changes and card loss or anomaly follow art. 9. -/
def holderCommunicationTimely (holiday : Date → Bool) (inWriting : Bool) (event sent : Date) : Prop :=
  communicationTimely holiday inWriting event sent

/-! ## Art. 18 — losses -/

/-- Source: Portaria 50/2020 [decreto] art. 18 (vigor 1900-01-01). Losses by fortuitous event or force majeure are
communicated by the 2.nd working day following the day they occur. -/
def lossCommunicationTimely (holiday : Date → Bool) (occurred sent : Date) : Prop :=
  withinWorkingDays holiday 2 occurred sent

-- Loss on Friday 2026-12-11: deadline is Tuesday 2026-12-15.
example : lossCommunicationTimely (fun _ => false) ⟨2026, 12, 11⟩ ⟨2026, 12, 15⟩ := by
  unfold lossCommunicationTimely; decide
example : ¬ lossCommunicationTimely (fun _ => false) ⟨2026, 12, 11⟩ ⟨2026, 12, 16⟩ := by
  unfold lossCommunicationTimely; decide

/-! ## Art. 25 — fishing and aquaculture vessels -/

/-- Instructing body for vessel requests. -/
inductive InstructingBody | dgrm | icnf
  deriving DecidableEq, Repr

/-- Source: Portaria 50/2020 [decreto] art. 25 n.º 1 (vigor 1900-01-01). Requests go to DGRM or ICNF according to
their competence areas (`inIcnfArea` is an input). -/
def vesselInstructingBody (inIcnfArea : Bool) : InstructingBody :=
  if inIcnfArea then .icnf else .dgrm

/-- Source: Portaria 50/2020 [decreto] art. 25 n.º 2 (vigor 1900-01-01). After instruction, the list with proposed
decisions is sent to AT within five (calendar) days. -/
def vesselListTimely (instructionConcluded sent : Date) : Prop :=
  withinCalendarDays 5 instructionConcluded sent

/-- Fishing vessel facts. -/
structure FishingVessel where
  ownerOrOperator : Bool
  validFishingLicence : Bool
  registeredInPortugal : Bool
  firstSaleInPortugalViaDocapesca : Bool

/-- Source: Portaria 50/2020 [decreto] art. 25 n.º 3 (vigor 1900-01-01). Owners/operators with valid fishing
licences; vessels not registered in Portugal also need the first sale of fish in Portugal through DOCAPESCA. -/
def fishingExemptionRecognisable (v : FishingVessel) : Bool :=
  v.ownerOrOperator && v.validFishingLicence
  && (v.registeredInPortugal || v.firstSaleInPortugalViaDocapesca)

/-- Aquaculture vessel facts. -/
structure AquacultureVessel where
  validTAA : Bool
  /-- licence under DR 14/2000 or authorization under Decreto 44 623 -/
  validLicenceOrAuthorization : Bool
  /-- proof of ownership or legitimate holding (DL 40/2017 art. 29 n.º 1) -/
  provesTitleOrHolding : Bool
  /-- vessel attached to an inland-water establishment authorized under art. 50 of Decreto 44 623 -/
  inlandEstablishmentArt50 : Bool

/-- Source: Portaria 50/2020 [decreto] art. 25 n.º 4 (vigor 1900-01-01). ISP exemption for aquaculture vessels. -/
def aquacultureExemptionRecognisable (v : AquacultureVessel) : Bool :=
  ((v.validTAA || v.validLicenceOrAuthorization) && v.provesTitleOrHolding) || v.inlandEstablishmentArt50

/-! ## Art. 38 — rail equipment obligations -/

/-- Source: Portaria 50/2020 [decreto] art. 38 n.º 1 (vigor 1900-01-01). Refuelling of authorised equipment is
registered through the card within five working days. -/
def refuellingRegisteredTimely (holiday : Date → Bool) (refuelled registered : Date) : Prop :=
  withinWorkingDays holiday 5 refuelled registered

/-- Source: Portaria 50/2020 [decreto] art. 38 n.º 2 (vigor 1900-01-01). Changes to the art. 36 elements are
communicated to the customs office of recognition (form and deadline of art. 9). -/
def art36ChangeCommunicated (holiday : Date → Bool) (inWriting : Bool) (change sent : Date) : Prop :=
  communicationTimely holiday inWriting change sent

/-! ## Art. 43 — usage regimes and eligible equipment -/

/-- Source: Portaria 50/2020 [decreto] art. 43 n.º 1 (vigor 2022-07-22). Usage regimes. -/
inductive Regime | contaPropria | prestadorServicos | prestadorComplementar | gestaoPublicaFlorestal
  deriving DecidableEq, Repr

/-- Equipment kinds relevant to art. 43 n.º 2. -/
inductive Equipment
  | tractorLike (cv : Nat)   -- tractors, backhoes, robot machines equivalent to tractors
  | hydraulicExcavator
  | woodHarvesting
  | selfPropelledSprayer
  | selfPropelledHarvester
  | selfPropelledMower
  | selfPropelledMowerConditioner
  | combineHarvester
  | other
  deriving DecidableEq, Repr

/-- Source: Portaria 50/2020 [decreto] art. 43 n.º 2 a)-h) (vigor 2022-07-22). Equipment on the n.º 2 list. -/
def onRestrictedList : Equipment → Bool
  | .tractorLike cv => decide (80 < cv)
  | .other => false
  | _ => true

/-- Source: Portaria 50/2020 [decreto] art. 43 n.os 2 and 4 (vigor 2022-07-22). Equipment eligibility: in
"conta própria", listed equipment on less than 2 ha (20 000 m²) is ineligible, unless anexo I provides otherwise;
not applicable to aquaculture or xávega equipment. -/
def equipmentEligible (r : Regime) (aquacultureOrXavega : Bool) (anexoIAllows : Bool)
    (e : Equipment) (areaM2 : Nat) : Bool :=
  aquacultureOrXavega || anexoIAllows || r != .contaPropria || !onRestrictedList e || decide (20000 ≤ areaM2)

/-- Source: Portaria 50/2020 [decreto] art. 43 n.os 3 and 4 (vigor 2022-07-22). Diesel motor-pumps for irrigation:
150 L per irrigated hectare (= 15 mL per m²), for "conta própria" and "prestador complementar"; `none` when n.º 3 does
not give the allowance. Result in millilitres. -/
def pumpAllowanceMl (r : Regime) (aquacultureOrXavega : Bool) (irrigatedM2 : Nat) : Option Nat :=
  if aquacultureOrXavega then none
  else if r = .contaPropria ∨ r = .prestadorComplementar then some (15 * irrigatedM2)
  else none

example : pumpAllowanceMl .contaPropria false 10000 = some 150000 := by decide

theorem area_cliff :
    equipmentEligible .contaPropria false false (.tractorLike 100) 19999 = false ∧
    equipmentEligible .contaPropria false false (.tractorLike 100) 20000 = true := by decide

theorem tractor_80cv_ok (a : Nat) :
    equipmentEligible .contaPropria false false (.tractorLike 80) a = true := by
  simp [equipmentEligible, onRestrictedList]

theorem n4_excludes_aquaculture (r : Regime) (b : Bool) (e : Equipment) (a m : Nat) :
    equipmentEligible r true b e a = true ∧ pumpAllowanceMl r true m = none := by
  simp [equipmentEligible, pumpAllowanceMl]

/-! ## Art. 46 — recognition -/

/-- Source: Portaria 50/2020 [decreto] art. 46 (vigor 1900-01-01). After instruction, DGADR, DGRM and ICNF send the
list with proposed decisions to AT within five (calendar) days. -/
def recognitionListTimely (instructionConcluded sent : Date) : Prop :=
  withinCalendarDays 5 instructionConcluded sent

end Law.Acts.Portaria_50_2020.P007
