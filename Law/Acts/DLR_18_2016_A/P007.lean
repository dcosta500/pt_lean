import Law.Common

/-!
# DLR 18/2016/A batch 007 — Azores regime of the activity of ama (childminder)

All text read from `data/dre.sqlite3` (vigor shown by the DB: 1900-01-01, i.e. original text as
consolidated).

## Articles formalized
* art. 7: initial training (seven areas, theoretical and practical components, five-week
  experimental period with three components, evaluated by the team) and continuous training at
  least every two years of activity and always before each revalidation (`initialTrainingOk`,
  `continuousTrainingOk`).
* art. 10: 30-day decision deadline from receipt of the art. 5 n.º 2 report; refusal when
  requirements are not met (`decisionDeadline`, `licenceDecision`).
* art. 12: five-year validity, revalidation request at the latest 180 days before the five years,
  provisional licence / revocation on failed revalidation, caducity on non-revalidation
  (`expiry`, `revalidationRequestDeadline`, `revalidationOutcome`).
* art. 13: provisional licence (≤ 180 days, one extension of equal length), refusal at the end
  (`provisionalMaxDays`, `provisionalAllowed`).
* art. 15: suspension (voluntary/administrative), automatic for interruption > 6 months,
  10-day reclamação, when the suspension becomes definitive (`interruptionForcesSuspension`,
  `suspensionDefinitive`).
* art. 16: change of premises needs prior favourable opinion; request ≥ 20 days before.
* art. 20: admission age > 3 months and < 3 years, save justified exceptions; documents list
  (g) only for creche familiar).
* art. 21: cap of 4 children (own children aged 3 months–3 years counted, unpaid), 6 for siblings
  during an art. 26 substitution.
* art. 23: contracted daily period 4 h – 11 h, save exceptional adjustment.
* art. 26: substitution: +1 child over the substitute's authorised maximum (save art. 21 n.º 4),
  communication within 2 days, at most 5 days unless an exceptional justified case with
  technical opinion (`substituteCap`, `substitutionLeadsToSuspension`).
* art. 28: price table obligations (posted, 30-day written notice of changes, equal prices).
* art. 31: monthly pay (RMMGRAA × 14)/12 (`monthlyPayTimes12`, kept exact as 12 × pay).
* art. 32: 25 % deduction per child not received for reasons imputable to the ama, not for
  justified absences (`payAfterDeductionTimes48`).
* art. 35: 22 working days of interruption per year, paid.
* art. 47: coima frames a)–d) with precedence of d) only when not punishable under a)–c), halving
  for negligence and attempt, publicity for 30 days (`coimaFrame`, `frameFor`).
* art. 52: six-month adaptation period for unlicensed amas, dispensation from initial training
  subject to arts. 5 and 6 and authorisation, provisional licence during which the training must
  be done (`art52LicenceOk`).

## Comparisons with the national regime (DL 115/2015, read from the DB)
* National coima frames (arts. 29–31): 935–3 740 €, 374–1 870 €, 150–930 €; regional frames are
  lower or equal (`regional_frames_le_national`): unlicensed activity regional max 3 000 € vs
  national min 935 €.
* National decision deadline 90 days (art. 12 n.º 1) vs regional 30 days.
* National interruption > 24 months makes the authorisation lapse (art. 16 n.º 1); regionally an
  interruption > 6 months already forces suspension.

## Modelling choices and readings
* Art. 12 "cinco anos" is modelled as the same calendar day five years later (a 29 February
  emission maps to 29 February of a non-leap year, which `Date.toDays` treats as 1 March).
* Art. 47 n.º 4: `classification` reads "grave ou muito grave" as a class that the act itself has to
  give (see Findings for the other reading).

## Findings
* `publicityApplicable_never`: depends on the reading. Art. 47 n.º 4 allows publicity of the
  sanction only «Caso se trate de uma contraordenação grave ou muito grave», but neither art. 47
  nor, per a DB search, any other article of DLR 18/2016/A classifies a contraordenação as grave or
  muito grave (the national DL 115/2015 arts. 29–32 do not classify either).
  - The classification must come from this diploma: the publicity sanction never applies.
  - The gravity is assessed in the concrete case, as the coima itself is set «em função da gravidade
    da contra-ordenação» (DL 433/1982 art. 18 n.º 1): the publicity applies to the cases found grave
    or muito grave. No defect. No theorem encodes this reading.

## Notes (not findings)
* Art. 20 n.º 1 requires age strictly greater than three months; art. 21 n.º 3 counts own children
  "com idades compreendidas entre os três meses e os três anos" (read inclusive): a child of exactly
  3 months is counted but not admissible — harmless (`own_child_exactly_3_months`).
* Art. 32: with the art. 21 cap of 4 children the 25 % deductions never exceed the pay
  (`deduction_never_negative`); at 4 children not received the pay is zero.
* The experimental period (5 weeks = 35 days) fits inside one provisional licence (180 days), so
  art. 52 n.º 4 can be met at least as to the experimental component (course durations are left
  to a portaria, art. 7 n.º 5).

## Left out
* Content of documents, portaria matters (art. 7 n.os 5–7, art. 32 n.º 2 details), the despacho
  amount of art. 31 n.º 2 (a parameter), processing competence (art. 47 n.os 3, 5).
-/

namespace Law.Acts.DLR_18_2016_A.P007

open Law

/-! ### Art. 7 — training -/

/-- Source: DLR 18/2016/A [corpo] art. 7 n.º 1 (vigor 1900-01-01). The seven mandatory areas a)–g) of initial training. -/
inductive TrainingArea
  | enquadramento | desenvolvimentoInfantil | segurancaHigieneSaudeNutricao
  | primeirosSocorrosPediatricos | tecnicasPedagogicas | emergenciaCatastrofes | resolucaoConflitos
  deriving DecidableEq, Repr

/-- Source: DLR 18/2016/A [corpo] art. 7 n.º 1 (vigor 1900-01-01). All areas, for completeness checks. -/
def allAreas : List TrainingArea :=
  [.enquadramento, .desenvolvimentoInfantil, .segurancaHigieneSaudeNutricao,
   .primeirosSocorrosPediatricos, .tecnicasPedagogicas, .emergenciaCatastrofes, .resolucaoConflitos]

/-- Source: DLR 18/2016/A [corpo] art. 7 n.º 3 (vigor 1900-01-01). The experimental period lasts five weeks (35 days). -/
def experimentalPeriodDays : Nat := 5 * 7

/-- An initial-training record. -/
structure InitialTraining where
  areasCovered : List TrainingArea
  hasTheory : Bool
  hasPractice : Bool
  /-- experimental period done in a creche (or, failing one, pre-school) under a technical team -/
  experimentalInProperSetting : Bool
  experimentalDays : Nat
  /-- the three components a)–c) of n.º 3 were integrated -/
  threeComponents : Bool
  /-- evaluated (positively) by the technical-pedagogical team -/
  approvedByTeam : Bool

/-- Source: DLR 18/2016/A [corpo] art. 7 n.os 1–3 (vigor 1900-01-01). Initial training satisfies the statute. -/
def initialTrainingOk (t : InitialTraining) : Bool :=
  allAreas.all (fun a => t.areasCovered.contains a) && t.hasTheory && t.hasPractice &&
  t.experimentalInProperSetting && t.experimentalDays ≥ experimentalPeriodDays &&
  t.threeComponents && t.approvedByTeam

/-- Source: DLR 18/2016/A [corpo] art. 7 n.º 4 (vigor 1900-01-01). Continuous training at least every two years of activity and before each revalidation. -/
def continuousTrainingOk (yearsSinceLastTraining : Nat) (trainedSinceLastValidation : Bool)
    (revalidating : Bool) : Bool :=
  yearsSinceLastTraining ≤ 2 && (!revalidating || trainedSinceLastValidation)

/-! ### Art. 10 — decision -/

/-- Source: DLR 18/2016/A [corpo] art. 10 n.º 1 (vigor 1900-01-01). Decision due within 30 days of receipt of the art. 5 n.º 2 report (day index). -/
def decisionDeadline (reportReceivedDay : Nat) : Nat := reportReceivedDay + 30

/-- Source: DLR 18/2016/A [corpo] art. 10 n.º 2 (vigor 1900-01-01). Refusal when requirements of the diploma are not met. -/
def licenceDecision (requirementsMet : Bool) : Bool := requirementsMet

/-- Source: DL 115/2015 [corpo] art. 12 n.º 1 (vigor 1900-01-01). National decision deadline: 90 days from receipt of the instructed request. -/
def nationalDecisionDays : Nat := 90

theorem regional_decision_shorter (r : Nat) :
    decisionDeadline r < r + nationalDecisionDays := by
  unfold decisionDeadline nationalDecisionDays; omega

/-! ### Art. 12 — validity and revalidation -/

/-- Source: DLR 18/2016/A [corpo] art. 12 n.º 1 (vigor 1900-01-01). Validity of five years from emission or revalidation (same calendar day). -/
def expiry (issued : Date) : Date := ⟨issued.y + 5, issued.m, issued.d⟩

/-- Source: DLR 18/2016/A [corpo] art. 12 n.º 2 (vigor 1900-01-01). Latest day (as day number) to request revalidation: 180 days before the five years elapse. -/
def revalidationRequestDeadline (issued : Date) : Nat := (expiry issued).toDays - 180

inductive RevalOutcome | revalidated | provisional | revoked | lapsed
  deriving DecidableEq, Repr

/-- Source: DLR 18/2016/A [corpo] art. 12 n.os 3–4 (vigor 1900-01-01). Outcome at revalidation; failing requirements leads to provisional licence (if art. 13 conditions hold) or revocation; no revalidation means caducity. -/
def revalidationOutcome (requested : Bool) (requirementsMet : Bool) (provisionalPossible : Bool) :
    RevalOutcome :=
  if !requested then .lapsed
  else if requirementsMet then .revalidated
  else if provisionalPossible then .provisional
  else .revoked

example : revalidationRequestDeadline ⟨2020, 1, 15⟩ = Date.toDays ⟨2024, 7, 19⟩ := by decide

/-! ### Art. 13 — provisional licence -/

/-- Source: DLR 18/2016/A [corpo] art. 13 n.º 2 (vigor 1900-01-01). Provisional licence up to 180 days, extendable once by an equal period on reasoned request. -/
def provisionalMaxDays (extended : Bool) : Nat := if extended then 180 + 180 else 180

/-- Source: DLR 18/2016/A [corpo] art. 13 n.º 1 (vigor 1900-01-01). A provisional licence may issue when conditions are not all met, compliance is foreseeable and there is no risk to the children. -/
def provisionalAllowed (allConditionsMet foreseeable noRisk : Bool) : Bool :=
  !allConditionsMet && foreseeable && noRisk

/-- Source: DLR 18/2016/A [corpo] art. 13 n.º 3 (vigor 1900-01-01). Refusal if conditions are not met within the provisional period. -/
def refusedAfterProvisional (extended : Bool) (daysToComply : Option Nat) : Bool :=
  match daysToComply with
  | none => true
  | some d => d > provisionalMaxDays extended

theorem provisional_never_exceeds_360 (e : Bool) : provisionalMaxDays e ≤ 360 := by
  cases e <;> decide

theorem experimental_fits_provisional : experimentalPeriodDays ≤ provisionalMaxDays false := by decide

/-! ### Art. 15 — suspension -/

/-- Source: DLR 18/2016/A [corpo] art. 15 n.º 3 (vigor 1900-01-01). Interruption over six months forces suspension. -/
def interruptionForcesSuspension (monthsInterrupted : Nat) : Bool := monthsInterrupted > 6

/-- Source: DLR 18/2016/A [corpo] art. 15 n.º 1 (vigor 1900-01-01). Suspension is possible on justified transitory interruption or when the authority deems it advisable for the children. -/
def suspensionPossible (justifiedTransitoryInterruption authorityAdvises : Bool) (months : Nat) : Bool :=
  justifiedTransitoryInterruption || authorityAdvises || interruptionForcesSuspension months

/-- Source: DLR 18/2016/A [corpo] art. 15 n.os 4–5 (vigor 1900-01-01). Suspension becomes definitive when the reclamação (due within 10 days of notification) is dismissed, or none is filed within 10 days. -/
def suspensionDefinitive (reclamationDay : Option Nat) (reclamationUpheld : Bool) (today : Nat) : Bool :=
  match reclamationDay with
  | some d => if d ≤ 10 then !reclamationUpheld else today > 10
  | none => today > 10

/-- Source: DL 115/2015 [corpo] art. 16 n.º 1 (vigor 1900-01-01). National: interruption over 24 months makes the authorisation lapse. -/
def nationalLapseMonths : Nat := 24

theorem regional_suspension_before_national_lapse (m : Nat) (h : m > nationalLapseMonths) :
    interruptionForcesSuspension m = true := by
  unfold interruptionForcesSuspension; unfold nationalLapseMonths at h; simp; omega

/-! ### Art. 16 — premises -/

/-- Source: DLR 18/2016/A [corpo] art. 16 n.os 1–2 (vigor 1900-01-01). Change of premises allowed only with prior favourable opinion and a complete request filed at least 20 days before. -/
def premisesChangeOk (requestDay changeDay : Nat) (documentsComplete favourableOpinion : Bool) : Bool :=
  requestDay + 20 ≤ changeDay && documentsComplete && favourableOpinion

/-! ### Art. 20 — admission -/

/-- Source: DLR 18/2016/A [corpo] art. 20 n.º 1 (vigor 1900-01-01). Admission age strictly between 3 and 36 months, save justified exceptional cases (age in days and months is abstracted as months plus a flag for "more than exactly 3 months"). -/
def admissibleAge (ageMonths : Nat) (beyondExactMonth : Bool) (exceptionJustified : Bool) : Bool :=
  exceptionJustified ||
  ((ageMonths > 3 || (ageMonths = 3 && beyondExactMonth)) && ageMonths < 36)

/-- Source: DLR 18/2016/A [corpo] art. 20 n.º 3 (vigor 1900-01-01). Documents a)–f) always; g) income declaration only for creche familiar. -/
def admissionDocsOk (docsAtoF : Bool) (incomeDecl : Bool) (crecheFamiliar : Bool) : Bool :=
  docsAtoF && (!crecheFamiliar || incomeDecl)

/-! ### Art. 21 / 26 — number of children -/

/-- Source: DLR 18/2016/A [corpo] art. 21 n.º 1 (vigor 1900-01-01). Absolute cap of four children. -/
def maxChildren : Nat := 4

/-- Source: DLR 18/2016/A [corpo] art. 21 n.º 3 (vigor 1900-01-01). Own/dependent children aged 3 months–3 years (inclusive) count towards the cap. -/
def ownChildCounts (ageMonths : Nat) : Bool := 3 ≤ ageMonths && ageMonths ≤ 36

/-- Source: DLR 18/2016/A [corpo] art. 21 n.os 1–3 (vigor 1900-01-01). Occupancy within the authorised number (itself ≤ 4). -/
def withinCap (authorised paid ownCounted : Nat) : Bool :=
  authorised ≤ maxChildren && paid + ownCounted ≤ authorised

/-- Source: DLR 18/2016/A [corpo] art. 26 n.º 4 (vigor 1900-01-01). Substitute ama may take one child above her authorised maximum, save art. 21 n.º 4 (siblings: up to six). -/
def substituteCap (authorised : Nat) (siblings : Bool) : Nat :=
  if siblings then max 6 (authorised + 1) else authorised + 1

/-- Source: DLR 18/2016/A [corpo] art. 21 n.º 4 (vigor 1900-01-01). In substitution with siblings the cap may be six. -/
def siblingsSubstitutionCap : Nat := 6

theorem substitute_cap_bounds (a : Nat) (h : a ≤ maxChildren) (s : Bool) :
    substituteCap a s ≤ 6 ∧ (s = false → substituteCap a s ≤ 5) := by
  unfold substituteCap maxChildren at *; cases s <;> simp <;> omega

/-- Source: DLR 18/2016/A [corpo] art. 26 n.os 5–7 (vigor 1900-01-01). Substitution: communicate within 2 days; beyond 5 days leads to suspension unless an exceptional reasoned case with technical opinion. -/
def substitutionLeadsToSuspension (days : Nat) (exceptionalWithOpinion : Bool) : Bool :=
  days > 5 && !exceptionalWithOpinion

/-- Source: DLR 18/2016/A [corpo] art. 26 n.º 5 (vigor 1900-01-01). Communication deadline of two days. -/
def substitutionCommunicatedInTime (startDay commDay : Nat) : Bool := commDay ≤ startDay + 2

/-- Source: DLR 18/2016/A [corpo] art. 26 n.os 1–3 (vigor 1900-01-01). Substitute must be another licensed ama in own premises, known to the parents beforehand. -/
def substituteValid (licensed ownPremises knownToParents : Bool) : Bool :=
  licensed && ownPremises && knownToParents

theorem own_child_exactly_3_months :
    ownChildCounts 3 = true ∧ admissibleAge 3 false false = false := by decide

/-! ### Art. 23 — daily period -/

/-- Source: DLR 18/2016/A [corpo] art. 23 n.os 1–2 (vigor 1900-01-01). Contracted daily period 4–11 hours, save exceptional adjustment. -/
def periodOk (hours : Nat) (exceptionalAdjustment : Bool) : Bool :=
  exceptionalAdjustment || (4 ≤ hours && hours ≤ 11)

/-! ### Art. 28 — prices -/

/-- Source: DLR 18/2016/A [corpo] art. 28 n.º 1 (vigor 1900-01-01). Price obligations: table posted, changes notified in writing 30 days before, equal prices for equal services. -/
def priceObligationsOk (tablePosted : Bool) (noticeDay effectiveDay : Nat) (equalPrices : Bool) : Bool :=
  tablePosted && noticeDay + 30 ≤ effectiveDay && equalPrices

/-! ### Arts. 31, 32, 35 — pay -/

/-- Source: DLR 18/2016/A [corpo] art. 31 n.º 1 (vigor 1900-01-01). Monthly pay (RMMGRAA × 14)/12, returned ×12 to stay exact (cents × 12). -/
def monthlyPayTimes12 (rmmgraa : Cents) : Int := rmmgraa * 14

/-- Source: DLR 18/2016/A [corpo] art. 32 n.os 1–2 (vigor 1900-01-01). Deduct 25 % of monthly pay per child not received for reasons imputable to the ama (justified absences excluded); returned ×48 (pay ×12, quarters ×4) to stay exact. -/
def payAfterDeductionTimes48 (rmmgraa : Cents) (childrenNotReceivedImputable : Nat) : Int :=
  monthlyPayTimes12 rmmgraa * 4 - monthlyPayTimes12 rmmgraa * childrenNotReceivedImputable

/-- Source: DLR 18/2016/A [corpo] art. 35 n.os 1–2 (vigor 1900-01-01). 22 paid working days of interruption per year. -/
def paidInterruptionDays : Nat := 22

theorem deduction_never_negative (r : Cents) (hr : 0 ≤ r) (n : Nat) (hn : n ≤ maxChildren) :
    0 ≤ payAfterDeductionTimes48 r n := by
  unfold payAfterDeductionTimes48 monthlyPayTimes12 maxChildren at *
  have h4 : (n : Int) ≤ 4 := by omega
  have h0 : 0 ≤ r * 14 := Int.mul_nonneg hr (by decide)
  have := Int.mul_le_mul_of_nonneg_left h4 h0
  omega

theorem four_missing_zero_pay (r : Cents) : payAfterDeductionTimes48 r 4 = 0 := by
  unfold payAfterDeductionTimes48 monthlyPayTimes12; simp

/-! ### Art. 47 — coimas -/

/-- A coima frame in cents. -/
structure Frame where
  lo : Cents
  hi : Cents
  deriving DecidableEq, Repr

inductive Offence
  | unlicensed          -- a) art. 8
  | arts21to24_26_28_29 -- b)
  | spaceHygieneSafety  -- c)
  | arts15_16_19        -- d)
  deriving DecidableEq, Repr

/-- Source: DLR 18/2016/A [corpo] art. 47 n.º 1 (vigor 1900-01-01). Frames a) 300–3 000 €, b)/c) 250–1 870 €, d) 150–930 €. -/
def coimaFrame : Offence → Frame
  | .unlicensed => ⟨30000, 300000⟩
  | .arts21to24_26_28_29 => ⟨25000, 187000⟩
  | .spaceHygieneSafety => ⟨25000, 187000⟩
  | .arts15_16_19 => ⟨15000, 93000⟩

/-- Source: DLR 18/2016/A [corpo] art. 47 n.º 2 (vigor 1900-01-01). Negligence and attempt halve both bounds. -/
def frameFor (o : Offence) (negligentOrAttempt : Bool) : Frame :=
  let f := coimaFrame o
  if negligentOrAttempt then ⟨f.lo / 2, f.hi / 2⟩ else f

/-- Source: DLR 18/2016/A [corpo] art. 47 n.º 1 d) (vigor 1900-01-01). A breach of arts. 15, 16 or 19 falls under d) only if not punishable under a)–c); the most specific earlier head wins. -/
def classify (unlicensed breach21to29 spaceHygiene breach15_16_19 : Bool) : Option Offence :=
  if unlicensed then some .unlicensed
  else if breach21to29 then some .arts21to24_26_28_29
  else if spaceHygiene then some .spaceHygieneSafety
  else if breach15_16_19 then some .arts15_16_19
  else none

/-- Source: DLR 18/2016/A [corpo] art. 47 n.º 4 (vigor 1900-01-01). Publicity (30 days of edital)
only for a contraordenação grave or muito grave. The act classifies none, so, on the reading that
the classification must come from the act, it is `none` for every offence. -/
def classification (_ : Offence) : Option String := none

/-- Source: DLR 18/2016/A [corpo] art. 47 n.º 4 (vigor 1900-01-01). Publicity available iff the act
classifies the offence as grave or muito grave. -/
def publicityApplicable (o : Offence) : Bool :=
  classification o == some "grave" || classification o == some "muito grave"

/-- Source: DLR 18/2016/A [corpo] art. 47 n.º 4 (vigor 1900-01-01). Edital posted for thirty days. -/
def publicityDays : Nat := 30

/-- Finding that depends on the reading: if the classification as grave or muito grave must come
from the act, the publicity of art. 47 n.º 4 never applies, because the act classifies no offence.
If the gravity is assessed in the concrete case, it applies to the cases found grave. -/
theorem publicityApplicable_never (o : Offence) : publicityApplicable o = false := by
  cases o <;> rfl

/-- Source: DL 115/2015 [corpo] art. 29 (vigor 1900-01-01). National frame for activity without authorisation: 935–3 740 €. -/
def nationalUnlicensed : Frame := ⟨93500, 374000⟩
/-- Source: DL 115/2015 [corpo] art. 30 (vigor 1900-01-01). National frame for premises / excess children etc.: 374–1 870 €. -/
def nationalPremises : Frame := ⟨37400, 187000⟩
/-- Source: DL 115/2015 [corpo] art. 31 (vigor 1900-01-01). National frame for other obligations: 150–930 €. -/
def nationalObligations : Frame := ⟨15000, 93000⟩

/-- The regional frames are never above the national counterparts; for unlicensed activity the
regional maximum (3 000 €) lies above the national minimum (935 €) but below its maximum. -/
theorem regional_frames_le_national :
    (coimaFrame .unlicensed).lo < nationalUnlicensed.lo ∧
    (coimaFrame .unlicensed).hi < nationalUnlicensed.hi ∧
    (coimaFrame .arts21to24_26_28_29).lo < nationalPremises.lo ∧
    (coimaFrame .arts21to24_26_28_29).hi = nationalPremises.hi ∧
    coimaFrame .arts15_16_19 = nationalObligations := by decide

/-- Negligent unlicensed activity (150–1 500 €) shares its minimum with an intentional art. 15/16/19
breach (150–930 €), and negligent b) (max 935 €) exceeds the intentional d) maximum: the frames
overlap rather than nest. -/
theorem negligent_frames_overlap :
    (frameFor .unlicensed true).lo = (frameFor .arts15_16_19 false).lo ∧
    (frameFor .arts21to24_26_28_29 true).hi > (frameFor .arts15_16_19 false).hi := by decide

/-! ### Art. 52 — transitional regime -/

/-- Source: DLR 18/2016/A [corpo] art. 52 n.º 1 (vigor 1900-01-01). Unlicensed amas in activity have six months from entry into force to adapt. -/
def adaptationMonths : Nat := 6

/-- Source: DLR 18/2016/A [corpo] art. 52 n.os 2–4 (vigor 1900-01-01). Licence for a transitional ama: either full initial training, or dispensation (arts. 5 and 6 met and authorised after visit and interview) with the training done during the provisional licence (art. 13), else refusal. -/
def art52LicenceOk (hasInitialTraining arts5_6Met dispensationAuthorised : Bool)
    (trainingDoneDay : Option Nat) (provisionalExtended : Bool) : Bool :=
  hasInitialTraining ||
  (arts5_6Met && dispensationAuthorised &&
    match trainingDoneDay with
    | some d => d ≤ provisionalMaxDays provisionalExtended
    | none => false)

end Law.Acts.DLR_18_2016_A.P007
