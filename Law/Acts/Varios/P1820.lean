import Law.Common

/-!
# Varios batch 1820 — nursing career, SIRCA fee, CES, PDR 2020 cooperation, archive deadlines,
# Madeira regional roads

## Articles formalized (text read from `data/dre.sqlite3`)
* `DL 248/2009 [corpo] art. 19` — 90-day probation for nurses; deemed completed after an immediately
  preceding training relationship with the same body of at least that length (`probationRemaining`).
* `DL 248/2009 [corpo] art. 20` — training leave with pay: up to 15 working days a year, or IRCT terms;
  more than 15 only by the health minister on a reasoned proposal of interest to the services
  (`trainingLeaveLawful`).
* `DL 33/2017 [corpo] art. 7` — SIRCA fee: annual update by the inflation rate (`updatedFee`),
  exemption for animals from establishments in art. 5 n.º 2, with the "since birth or > 60 days"
  rule for a)/b) (`sircaExempt`). Art. 5 n.º 2 a)–d) read from the DB.
* `DL 33/2017 [corpo] art. 8` — who liquidates (slaughterhouse / DGAV on dispatch), 60-day remittance
  from the last day of the slaughter month (`remittanceDeadline`), slaughterhouse becomes principal
  debtor on failure (`slaughterhousePrincipalDebtor`).
* `DL 33/2017 [corpo] art. 13` — accessory sanctions; b)–f) at most two years from the final decision
  (`accessoryDurationOk`).
* `DL 71/2019 [decreto] art. 9` — repositioning in the nursing table: base + supplement (150 € / 200 €),
  floor at the first position of the category, nearest higher position, and the 28 € minimum increase
  of n.º 6 (`reposition`); maintained 300 € / 200 € supplements (n.º 3, n.º 4), n.º 5 base + 150 €.
* `DL 71/2019 [decreto] art. 10` — commissions kept to term without renewal (n.º 1); n.º 3 limited to
  evaluations up to 2014 inclusive (`art10_renewable`, `art10n3Applies`).
* `DL 12/2024 [corpo] art. 6` — points for the 2023/2024 biennium (6/4/3/2/0) (`points2324`) and the
  lapse of adapted evaluation systems not revised by 2026-06-30 (`adaptedSystemInForce`).
* `Lei 108/1991 [corpo] art. 4` — CES designation timetable: 15 / 30 / 30 / 15 days (`latestMeetingCall`),
  no coordinating-council opinion at the initial institution, appeal without suspensive effect.
* `Lei 108/1991 [corpo] art. 5` — loss of mandate a)–c) and the substitution procedure (`substitution`).
* `Lei 108/1991 [corpo] art. 10` — new permanent committees need two thirds of the members in office
  (`newPermanentCommitteeApproved`).
* `Portaria 313-A/2016 [decreto] art. 10` — document retention: 3 years, or longer national/state-aid
  period (`retentionYears`); n.º 1 m) / n.º 2 start-of-execution proof with possible extension.
* `Portaria 313-A/2016 [decreto] art. 11` — 30 000 € cap per beneficiary for a)/b), only for GAL;
  15 % flat rate of indirect costs on personnel costs (`indirectCosts`).
* `Portaria 313-A/2016 [decreto] art. 14` — 45 / 60 / 5 working days, 4-month lapse, 20 days to notify
  the Commission (`Art14Timeline`).
* `Portaria 313-A/2016 [decreto] art. 15` — 30 working days to submit the acceptance term (`approvalLapses`).
* `Portaria 313-A/2016 [decreto] art. 16` — start ≤ 6 months; finish ≤ 12 (a/b) or 36 (c/d) months.
* `Portaria 313-A/2016 [decreto] art. 17` — advance ≤ 20 % with 100 % guarantee, last instalment
  ≥ 20 %, ≤ 7 requests (single for a/b), 90-day / 3-month deadlines (`paymentPlanOk`).
* `Portaria 33/2023 [decreto] art. 2` — entry into force 90 days from publication (2023-01-23).
* `Portaria 33/2023 [anexo] art. 11` — the counting-form codes and the F01.04 "first to occur" rule.
* `DLR 15/1993/M [corpo] art. 5, 8, 9` — prohibitions in the road zone (48 h rule), permissions under
  authorisation (5 m clearance, deposit), prohibitions in the protection zone (distances 2 m, 50 m,
  20 m, 1 m below grade, hedges ≤ 0,90 m, fences ≤ 2 m at ≥ 1 m) and the exceptions of n.º 4.

## Modelling choices
* Money in cents, rates in milli-percent, lengths in centimetres, heights relative to a datum in cm.
* Periods expressed in working days / months are compared as elapsed counts (`Nat`); the calendar
  conversion of working days is outside these articles.
* Judgment facts ("devidamente fundamentada", "motivo justificado", "interesse para os serviços",
  "compatível com o uso público viário") are named `Bool` inputs.
* DL 71/2019 art. 9 n.º 6 ("acréscimo ... não pode ser inferior a 28 €", "para efeitos do n.º 2"):
  read as the new position exceeding the n.º 1 sum by at least 28 €; the remuneration table (anexo I)
  is a parameter (ascending list).
* Portaria 33/2023 art. 2: "90 dias a contar da data da sua publicação". Excluding the publication day
  gives 2023-04-23 (`entryIntoForce`); including it gives 2023-04-22. Both are shown.
* DLR 15/1993/M art. 9 n.º 1 d) "ficarem 1 m abaixo" is read as "at least 1 m below".

## Theorems
* `probation_cliff`: an 89-day prior training relationship counts for nothing, 90 days for everything.
* `fee_monotone`: the update never lowers the fee when inflation is non-negative (a negative rate,
  which the text does not exclude, lowers it — `fee_deflation_lowers`).
* `remittance_example`: slaughter in February 2024 → remittance by 2024-04-29.
* `nearest_ge`, `reposition_n6_gain`: the repositioned remuneration is at least the n.º 1 sum, and with
  no identity it exceeds the sum by at least 28 €.
* `points2324_monotone`, `points2324_uneven_steps`.
* `unrevised_lapsed_at_snapshot`: unrevised adapted systems had lapsed by the DB snapshot.
* `latestMeetingCall_bound`: the first CES meeting for the edital categories is called at most 60 days
  after the president takes office (assuming the edital is published when the process starts).
* `twoThirds_threshold`: with 60 members in office, 40 votes pass, 39 do not.
* `ads_readings_differ` (DLR 15/1993/M art. 9 n.º 1 l)): whether "desde que autorizadas" also governs
  signs on the buildings' own walls changes the outcome.
* `fence_band_allowed`: a fence 1,5 m from the road zone is prohibited by n.º 1 a)-style distance (when
  that distance is to the bermas) but allowed under n.º 4 a) with a favourable opinion.
* `art17_max_requests`: at most eight requests in total (seven plus the advance).

## Notes (not findings)
* Lei 108/1991 art. 5 n.º 2 also asks the entity to replace a member lost under a) **or b)**, but
  n.º 3 sends b) straight to the art. 4 n.º 3–5 procedure: the request is useless for b). Loss under
  c) has no substitution procedure in this article (may be left to the regimento).
* Portaria 33/2023 anexo art. 11 n.º 4 lists F01, F02, F04–F07: there is no F03 (numbering gap only).
* Portaria 313-A/2016 art. 14 n.º 8 makes the approval lapse 4 months after the *application* date
  when the n.º 7 condition is unmet, while the decision itself may come up to 60 working days after
  the *deadline* for applications; for early applications the lapse date can precede the decision
  deadline. Since n.º 7 conditions the decision on the same proof, nothing changes in substance.
* DLR 15/1993/M art. 9 n.º 1 skips g) and lists revoked b), c), f); n.º 5 and 7 revoked.
* Lei 108/1991 art. 15 (regulation within 90 days) and DL 33/2017 art. 14 (competence) are triaged.

## Findings
None.
-/

namespace Law.Acts.Varios.P1820

open Law

/-! ## DL 248/2009 art. 19 and 20 -/

/-- Source: DL 248/2009 [corpo] art. 19 n.º 1 (vigor 1900-01-01). Probation for nurses' open-ended
public-service contracts: 90 days. -/
def probationDays : Nat := 90

/-- Source: DL 248/2009 [corpo] art. 19 n.º 2 (vigor 1900-01-01). Days of probation still to serve:
none if the contract was immediately preceded by a public-employment relationship for nursing
training with the same body for a period ≥ 90 days. -/
def probationRemaining (immediatelyPreceded sameBody : Bool) (trainingDays : Nat) : Nat :=
  if immediatelyPreceded && sameBody && decide (probationDays ≤ trainingDays) then 0 else probationDays

/-- Cliff: 89 days of training count for nothing; 90 days dispense the whole period. -/
theorem probation_cliff :
    probationRemaining true true 89 = 90 ∧ probationRemaining true true 90 = 0 := by decide

/-- Source: DL 248/2009 [corpo] art. 20 n.º 3 e 4 (vigor 1900-01-01). Paid training leave of `days`
working days in a year is lawful: up to 15 by authorisation, or under IRCT terms, or above 15 if
granted by the health minister on a duly reasoned proposal of interest to the services. -/
def trainingLeaveLawful (days : Nat) (authorised irctAllows ministerGrants reasoned ofInterest : Bool) :
    Bool :=
  (authorised && decide (days ≤ 15)) || irctAllows ||
    (ministerGrants && reasoned && ofInterest)

theorem trainingLeave_16_needs_minister (a : Bool) :
    trainingLeaveLawful 16 a false false true true = false := by cases a <;> decide

/-! ## DL 33/2017 art. 7, 8, 13 -/

/-- The situations of DL 33/2017 art. 5 n.º 2 (read from the DB): a) own approved plan,
b) Regulation art. 19 derogation, c) autonomous regions, d) intra-EU trade / direct imports. -/
inductive Art5Situation | a | b | c | d
  deriving DecidableEq, Repr

/-- Source: DL 33/2017 [corpo] art. 7 n.º 4 e 5 (vigor 1900-01-01). An animal is exempt from the SIRCA
fee if it comes from an establishment in an art. 5 n.º 2 situation; for a) and b) only if it stayed
there since birth or for more than 60 days. -/
def sircaExempt (sit : Option Art5Situation) (sinceBirth : Bool) (daysThere : Nat) : Bool :=
  match sit with
  | none => false
  | some .a | some .b => sinceBirth || decide (60 < daysThere)
  | some _ => true

theorem sircaExempt_60_not_enough : sircaExempt (some .a) false 60 = false := by decide

/-- Source: DL 33/2017 [corpo] art. 7 n.º 3 (vigor 1900-01-01). Annual update by the previous year's
inflation rate excluding housing (INE), exact, in 10⁻⁵ cent. -/
def updatedFee (prev : Cents) (inflation : Rate) : Int := scaled prev (100000 + inflation)

theorem fee_monotone (prev : Cents) (r : Rate) (hp : 0 ≤ prev) (hr : 0 ≤ r) :
    prev * 100000 ≤ updatedFee prev r := by
  unfold updatedFee scaled
  unfold Cents Rate at *
  have : 0 ≤ prev * r := Int.mul_nonneg hp hr
  rw [Int.mul_add]; omega

theorem fee_deflation_lowers : updatedFee 1000 (-1000) < 1000 * 100000 := by decide

/-- Last day of month `m` of year `y`. -/
def lastDayOfMonth (y m : Nat) : Date := ⟨y, m, Date.daysInMonth y m⟩

/-- Source: DL 33/2017 [corpo] art. 8 n.º 2 (vigor 1900-01-01). The slaughterhouse remits the fee to
DGAV within 60 days from the last day of the month in which the slaughter service was provided. -/
def remittanceDeadline (y m : Nat) : Date := (lastDayOfMonth y m).addDays 60

theorem remittance_example : remittanceDeadline 2024 2 = ⟨2024, 4, 29⟩ := by decide +kernel

/-- Who liquidates the fee. -/
inductive Liquidator | slaughterhouse | dgav | none
  deriving DecidableEq, Repr

/-- Source: DL 33/2017 [corpo] art. 8 n.º 1 e 4 (vigor 1900-01-01). Slaughter: the slaughterhouse holder
liquidates on presentation, except for animals from art. 5 n.º 2 holdings; dispatch to other states:
DGAV liquidates with the health certification. -/
def liquidator (dispatch : Bool) (fromArt5n2 : Bool) : Liquidator :=
  if dispatch then .dgav else if fromArt5n2 then .none else .slaughterhouse

/-- Source: DL 33/2017 [corpo] art. 8 n.º 3 (vigor 1900-01-01). The slaughterhouse holder becomes
principal debtor if it fails to liquidate, or to collect and retain for remittance. -/
def slaughterhousePrincipalDebtor (liquidated collectedAndRetained : Bool) : Bool :=
  !liquidated || !collectedAndRetained

/-- Accessory sanctions of DL 33/2017 art. 13 n.º 1. -/
inductive Accessory | seizure | profBan | subsidyLoss | tenderBan | closure | licenceSuspension
  deriving DecidableEq, Repr

/-- Source: DL 33/2017 [corpo] art. 13 n.º 2 (vigor 1900-01-01). b)–f) last at most two years
(24 months) from the final conviction; a) (seizure) has no duration. -/
def accessoryDurationOk : Accessory → Nat → Bool
  | .seizure, _ => true
  | _, months => decide (months ≤ 24)

/-! ## DL 71/2019 art. 9 and 10 -/

/-- Source: DL 71/2019 [decreto] art. 9 n.º 1 (vigor 1900-01-01). Function supplements integrated
on transition: specialist nurse 150 €, head (chefia) 200 €. -/
def suppSpecialist : Cents := 15000
/-- Source: DL 71/2019 [decreto] art. 9 n.º 1 (vigor 1900-01-01). Head (chefia) supplement 200 €. -/
def suppHead : Cents := 20000
/-- Source: DL 71/2019 [decreto] art. 9 n.º 3 (vigor 1900-01-01). Direction supplement kept: 300 €. -/
def suppDirection : Cents := 30000
/-- Source: DL 71/2019 [decreto] art. 9 n.º 6 (vigor 1900-01-01). Minimum increase from the change of
position in the n.º 2 case: 28 €. -/
def minIncrease : Cents := 2800

/-- First table value `≥ x` (the table is ascending). -/
def nearestAtLeast : List Int → Int → Option Int
  | [], _ => none
  | v :: t, x => if x ≤ v then some v else nearestAtLeast t x

theorem nearest_ge (t : List Int) (x v : Int) (h : nearestAtLeast t x = some v) : x ≤ v := by
  induction t with
  | nil => simp [nearestAtLeast] at h
  | cons w t ih =>
    unfold nearestAtLeast at h
    split at h
    · cases h; assumption
    · exact ih h

/-- Source: DL 71/2019 [decreto] art. 9 n.º 1, 2 e 6 (vigor 1900-01-01). New remuneration on
transition: the sum of base pay and the integrated supplement, not below the first position of the
category; if that sum is a table value it is kept, otherwise the nearest higher position, with an
increase of at least 28 € over the sum. `none` if the table has no such position. -/
def reposition (table : List Int) (firstPos base supp : Cents) : Option Int :=
  let s := max firstPos (base + supp)
  if s ∈ table then some s else nearestAtLeast table (max s (base + supp + minIncrease))

theorem reposition_ge_sum (table : List Int) (fp base supp v : Cents)
    (h : reposition table fp base supp = some v) : base + supp ≤ v ∧ fp ≤ v := by
  unfold reposition at h
  dsimp only at h
  generalize hs : max fp (base + supp) = s at h
  have h1 : fp ≤ s := hs ▸ Int.le_max_left _ _
  have h2 : base + supp ≤ s := hs ▸ Int.le_max_right _ _
  split at h
  · cases h; exact ⟨h2, h1⟩
  · have h4 := nearest_ge _ _ _ h
    have h3 := Int.le_max_left s (base + supp + minIncrease)
    exact ⟨Int.le_trans h2 (Int.le_trans h3 h4), Int.le_trans h1 (Int.le_trans h3 h4)⟩

/-- With no identity, the n.º 6 floor guarantees at least 28 € above the n.º 1 sum. -/
theorem reposition_n6_gain (table : List Int) (fp base supp v : Cents)
    (hno : max fp (base + supp) ∉ table) (h : reposition table fp base supp = some v) :
    base + supp + minIncrease ≤ v := by
  unfold reposition at h
  dsimp only at h
  rw [if_neg hno] at h
  exact Int.le_trans (Int.le_max_right _ _) (nearest_ge _ _ _ h)

/-- Source: DL 71/2019 [decreto] art. 9 n.º 3 (vigor 1900-01-01). Subsistent-category nurses covered by
art. 8 n.º 1 who held direction functions: at cessation, base + 200 € is considered. -/
def directionCessationBase (base : Cents) : Cents := base + suppHead

/-- Source: DL 71/2019 [decreto] art. 9 n.º 4 (vigor 1900-01-01). Heads in commission keep the 200 €
supplement until a selection procedure for enfermeiro gestor is concluded (except art. 8 n.º 1). -/
def keepsHeadSupplement (coveredByArt8n1 selectionConcluded : Bool) : Option Cents :=
  if !coveredByArt8n1 && !selectionConcluded then some suppHead else none

/-- Source: DL 71/2019 [decreto] art. 9 n.º 5 (vigor 1900-01-01). Art. 8 n.º 3 transitions: base + 150 €,
not below the first specialist position. -/
def art8n3Position (firstSpecialist base : Cents) : Cents := max firstSpecialist (base + suppSpecialist)

/-- Source: DL 71/2019 [decreto] art. 10 n.º 1 (vigor 1900-01-01). Direction/head commissions are kept
until the end of their term, without renewal. -/
def art10_renewable : Bool := false

/-- Source: DL 71/2019 [decreto] art. 10 n.º 3 (vigor 1900-01-01). Lei 12-A/2008 art. 113 n.º 2 d) applies
to performance evaluations up to 2014 inclusive. -/
def art10n3Applies (evalYear : Nat) : Bool := decide (evalYear ≤ 2014)

/-! ## DL 12/2024 art. 6 -/

/-- Mentions of the 2023/2024 biennium, from highest to lowest (five levels in n.º 2). -/
inductive Mention | max | belowMax | third | fourth | lowest
  deriving DecidableEq, Repr

/-- Source: DL 12/2024 [corpo] art. 6 n.º 2 (vigor 2026-01-15). Points for the 2023/2024 biennium for
mandatory repositioning in 2025: 6 / 4 / 3 / 2 / 0. -/
def points2324 : Mention → Nat
  | .max => 6 | .belowMax => 4 | .third => 3 | .fourth => 2 | .lowest => 0

def mentionRank : Mention → Nat
  | .max => 4 | .belowMax => 3 | .third => 2 | .fourth => 1 | .lowest => 0

theorem points2324_monotone (a b : Mention) (h : mentionRank a ≤ mentionRank b) :
    points2324 a ≤ points2324 b := by
  revert h; cases a <;> cases b <;> decide

/-- Steps are uneven: top step 2 points, middle steps 1, bottom step 2. -/
theorem points2324_uneven_steps :
    points2324 .max - points2324 .belowMax = 2 ∧ points2324 .belowMax - points2324 .third = 1 ∧
    points2324 .fourth - points2324 .lowest = 2 := by decide

/-- Source: DL 12/2024 [corpo] art. 6 n.º 6 (vigor 2026-01-15). Adapted evaluation systems stay in force
until revised, revision due by 2026-06-30 on pain of lapse. -/
def adaptedRevisionDeadline : Date := ⟨2026, 6, 30⟩

/-- Source: DL 12/2024 [corpo] art. 6 n.º 6 (vigor 2026-01-15). Whether an adapted system is in force on
`today`, given the date it was revised (if any). -/
def adaptedSystemInForce (revisedOn : Option Date) (today : Date) : Bool :=
  match revisedOn with
  | some r => decide (r ≤ adaptedRevisionDeadline) || decide (today ≤ adaptedRevisionDeadline)
  | none => decide (today ≤ adaptedRevisionDeadline)

theorem unrevised_lapsed_at_snapshot : adaptedSystemInForce none snapshot = false := by decide

/-! ## Lei 108/1991 art. 4, 5, 10 -/

/-- Source: Lei 108/1991 [corpo] art. 4 n.º 1, 3 e 4 (vigor 2017-09-17). Latest day (counted from the
president's taking office) on which the meeting of candidate entities is called: start ≤ 15 days,
candidacy period 30 days from the edital, call ≤ 15 days after it ends. `startDay`/`editalDay` are the
actual days used. -/
def latestMeetingCall (editalDay : Nat) : Nat := editalDay + 30 + 15

/-- Source: Lei 108/1991 [corpo] art. 4 n.º 1 (vigor 2017-09-17). The designation process starts
within the first 15 days after taking office. -/
def startOnTime (startDay : Nat) : Bool := decide (startDay ≤ 15)

theorem latestMeetingCall_bound (s : Nat) (h : startOnTime s = true) :
    latestMeetingCall s ≤ 60 := by
  unfold startOnTime at h; unfold latestMeetingCall; simp at h; omega

/-- Source: Lei 108/1991 [corpo] art. 4 n.º 5, 6 e 7 (vigor 2017-09-17). Without consensus the president
decides after hearing the coordinating council, except at the initial institution of the CES; appeal
to the plenary has no suspensive effect. -/
def councilOpinionRequired (initialInstitution : Bool) : Bool := !initialInstitution
/-- Source: Lei 108/1991 [corpo] art. 4 n.º 7 (vigor 2017-09-17). Appeal against the president's
decision has no suspensive effect. -/
def appealSuspensive : Bool := false

/-- Grounds of loss of mandate, art. 5 n.º 1. -/
inductive LossGround | notRecognised | entityLeft | regimentRequirements | resignation
  deriving DecidableEq, Repr

/-- Substitution route. -/
inductive Route | askEntity30Days | art4Procedure | unregulated
  deriving DecidableEq, Repr

/-- Source: Lei 108/1991 [corpo] art. 5 n.º 2 e 3 (vigor 1900-01-01). Substitution: ask the entity to
replace within 30 days (resignation, a), b)); if unanswered, or for b), follow art. 4 n.º 3 to 5;
c) has no route in this article. -/
def substitution (g : LossGround) (entityAnsweredIn30 : Bool) : Route :=
  match g with
  | .entityLeft => .art4Procedure
  | .regimentRequirements => .unregulated
  | _ => if entityAnsweredIn30 then .askEntity30Days else .art4Procedure

/-- Source: Lei 108/1991 [corpo] art. 10 n.º 2 d) (vigor 2015-09-12). New permanent specialised
committees: plenary decision by two thirds of its members in office. -/
def newPermanentCommitteeApproved (votesFor membersInOffice : Nat) : Bool :=
  decide (2 * membersInOffice ≤ 3 * votesFor)

theorem twoThirds_threshold :
    newPermanentCommitteeApproved 40 60 = true ∧ newPermanentCommitteeApproved 39 60 = false := by
  decide

/-! ## Portaria 313-A/2016 art. 10, 11, 14, 15, 16, 17 -/

/-- Source: Portaria 313-A/2016 [decreto] art. 10 n.º 1 i) (vigor 2018-11-27). Document retention: three
years from closure, or the national / state-aid period if longer. -/
def retentionYears (otherPeriod : Option Nat) : Nat :=
  match otherPeriod with
  | some p => max 3 p
  | none => 3

/-- Source: Portaria 313-A/2016 [decreto] art. 10 n.º 1 m) e n.º 2 (vigor 2018-11-27). Start of physical
execution is proven by a (non-advance) payment request within the set period, unless the operation is
entirely under simplified costs; the manager may extend the period in justified cases. -/
def startProofOk (simplifiedCostsOnly requestWithinPeriod extensionGranted : Bool) : Bool :=
  simplifiedCostsOnly || requestWithinPeriod || extensionGranted

/-- Source: Portaria 313-A/2016 [decreto] art. 11 n.º 4 (vigor 2019-09-17). Support for a)/b) operations:
at most 30 000 € per beneficiary for the PDR 2020 period, only for recognised GAL. -/
def abCapOk (isRecognisedGAL : Bool) (cumulativeSupport : Cents) : Bool :=
  isRecognisedGAL && decide (cumulativeSupport ≤ 3000000)

/-- Source: Portaria 313-A/2016 [decreto] art. 11 n.º 5 (vigor 2019-09-17). Indirect costs for c)/d):
flat 15 % of personnel costs (exact, in 10⁻⁵ cent). -/
def indirectCosts (personnel : Cents) : Int := scaled personnel 15000

/-- Source: Portaria 313-A/2016 [decreto] art. 14 n.º 3, 6, 8 e 9 (vigor 1900-01-01). Timeline checks:
opinion ≤ 45 working days and decision ≤ 60 working days after the application deadline; notice to
applicants ≤ 5 working days after the decision; Commission notified ≤ 20 days after a transnational
approval. -/
structure Art14Timeline where
  opinionWD : Nat
  decisionWD : Nat
  noticeWD : Nat
  commissionDays : Nat

def Art14Timeline.ok (t : Art14Timeline) : Bool :=
  decide (t.opinionWD ≤ 45) && decide (t.decisionWD ≤ 60) && decide (t.noticeWD ≤ 5) &&
    decide (t.commissionDays ≤ 20)

/-- Source: Portaria 313-A/2016 [decreto] art. 14 n.º 7 e 8 (vigor 1900-01-01). Transnational (or
interterritorial with another managing authority) approvals lapse 4 months after the application date
if the partners' approval proofs are not presented. -/
def art14Lapses (needsOtherApproval proofsPresented : Bool) (monthsSinceApplication : Nat) : Bool :=
  needsOtherApproval && !proofsPresented && decide (4 ≤ monthsSinceApplication)

/-- Source: Portaria 313-A/2016 [decreto] art. 15 n.º 2 (vigor 1900-01-01). The approval lapses if the
acceptance term is not submitted within 30 working days, unless a justified reason not attributable to
the beneficiary is accepted by the managing authority. -/
def approvalLapses (submittedWD : Option Nat) (justifiedAccepted : Bool) : Bool :=
  !justifiedAccepted &&
    match submittedWD with
    | some d => decide (30 < d)
    | none => true

/-- Source: Portaria 313-A/2016 [decreto] art. 16 n.º 1, 2 e 3 (vigor 1900-01-01). Execution deadlines
from the acceptance term: start ≤ 6 months; finish ≤ 12 months (a/b) or 36 months (c/d), unless
extended by the manager. -/
def executionOk (isAB : Bool) (startMonths endMonths : Nat) (extended : Bool) : Bool :=
  extended || (decide (startMonths ≤ 6) && decide (endMonths ≤ (if isAB then 12 else 36)))

/-- Source: Portaria 313-A/2016 [decreto] art. 17 n.º 4, 5, 6, 7, 8 e 10 (vigor 2025-06-18). Payment plan:
advance (c/d only) ≤ 20 % of approved public expenditure with a 100 % guarantee; last instalment
≥ 20 % of total eligible expenditure; ≤ 7 non-advance requests (exactly one for a/b); last request
≤ 90 days after conclusion unless IFAP extends. -/
def paymentPlanOk (isAB : Bool) (advance guarantee approvedPublic : Cents)
    (lastInstalment totalEligible : Cents) (requests lastRequestDays : Nat) (ifapExtended : Bool) :
    Bool :=
  (if isAB then advance == 0 && requests == 1 else decide (requests ≤ 7)) &&
  decide (advance * 100 ≤ approvedPublic * 20) &&
  (advance == 0 || decide (advance ≤ guarantee)) &&
  decide (totalEligible * 20 ≤ lastInstalment * 100) &&
  (ifapExtended || decide (lastRequestDays ≤ 90))

theorem art17_max_requests (adv g ap li te : Cents) (r d : Nat) (e : Bool)
    (h : paymentPlanOk false adv g ap li te r d e = true) : r + 1 ≤ 8 := by
  unfold paymentPlanOk at h; simp at h; omega

/-- Source: Portaria 313-A/2016 [decreto] art. 17 n.º 9 (vigor 2025-06-18). In the PDR 2020 closure year
the last request is due at least three months before the closure date. -/
def closureYearOk (monthsBeforeClosure : Nat) : Bool := decide (3 ≤ monthsBeforeClosure)

/-! ## Portaria 33/2023 art. 2 and anexo art. 11 -/

/-- Source: Portaria 33/2023 [decreto] art. 2 (vigor 1900-01-01). Entry into force 90 days from the
publication (DR 2023-01-23), publication day excluded. -/
def entryIntoForce : Date := Date.addDays ⟨2023, 1, 23⟩ 90

theorem entryIntoForce_readings :
    entryIntoForce = ⟨2023, 4, 23⟩ ∧ Date.addDays ⟨2023, 1, 23⟩ 89 = ⟨2023, 4, 22⟩ := by decide

/-- Counting-form codes, Portaria 33/2023 anexo art. 11 n.º 4. -/
inductive CountForm | F01 | F02 | F04 | F05 | F06 | F07
  deriving DecidableEq, Repr

/-- Source: Portaria 33/2023 [anexo] art. 11 n.º 4 (vigor 1900-01-01). Code → starting event. -/
def countFormEvent : CountForm → String
  | .F01 => "conforme disposição legal"
  | .F02 => "data de início do procedimento"
  | .F04 => "data de conclusão do procedimento"
  | .F05 => "data de cessação da vigência"
  | .F06 => "data de extinção da entidade"
  | .F07 => "data de extinção do direito sobre o bem"

def minDate (a b : Date) : Date := if a ≤ b then a else b

/-- Source: Portaria 33/2023 [anexo] art. 11 n.º 6 a) (vigor 1900-01-01). F01.04: the first to occur
of registration of the power of attorney's extinction, 15 years after it was granted, and the moment
the data cease to be strictly necessary. -/
def f0104Start (extinctionRegistered : Option Date) (granted : Date) (noLongerNeeded : Option Date) :
    Date :=
  let fifteen : Date := ⟨granted.y + 15, granted.m, granted.d⟩
  let a := match extinctionRegistered with | some e => minDate e fifteen | none => fifteen
  match noLongerNeeded with | some n => minDate n a | none => a

theorem minDate_le_right (a b : Date) : minDate a b ≤ b := by
  unfold minDate; split
  · assumption
  · show b.key ≤ b.key; exact Nat.le_refl _

theorem minDate_le_left (a b : Date) : minDate a b ≤ a := by
  unfold minDate; split
  · show a.key ≤ a.key; exact Nat.le_refl _
  · rename_i h; show b.key ≤ a.key; exact Nat.le_of_lt (Nat.lt_of_not_le h)

/-- The 15-year limb is always an upper bound on the F01.04 start. -/
theorem f0104_le_fifteen (e n : Option Date) (g : Date) :
    f0104Start e g n ≤ ⟨g.y + 15, g.m, g.d⟩ := by
  have hle : ∀ a b c : Date, a ≤ b → b ≤ c → a ≤ c := fun a b c h1 h2 => Nat.le_trans h1 h2
  have hr : ∀ a : Date, a ≤ a := fun a => Nat.le_refl a.key
  unfold f0104Start
  cases e <;> cases n <;> simp only []
  · exact hr _
  · exact minDate_le_right _ _
  · exact minDate_le_right _ _
  · exact hle _ _ _ (minDate_le_right _ _) (minDate_le_right _ _)

/-! ## DLR 15/1993/M art. 5, 8, 9 -/

/-- Source: DLR 15/1993/M [corpo] art. 5 n.º 2 i) (vigor 2026-11-20). Staying to sell in the road zone
is prohibited unless authorised under art. 8 n.º 1 h). -/
def sellingProhibited (authorisedArt8h : Bool) : Bool := !authorisedArt8h

/-- Source: DLR 15/1993/M [corpo] art. 5 n.º 3 (vigor 2026-11-20). The regional roads directorate may
regularise the situation 48 hours after notifying the owner, or at once if the owner is unknown. -/
def mayActDirectly (ownerKnown : Bool) (hoursSinceNotice : Nat) : Bool :=
  !ownerKnown || decide (48 ≤ hoursSinceNotice)

/-- Source: DLR 15/1993/M [corpo] art. 8 n.º 1 g) (vigor 2026-11-20). Footbridges and overhead crossings
need a clearance of at least 5 m above road level (cm), plus authorisation. -/
def overheadOk (authorised : Bool) (clearanceCm : Nat) : Bool := authorised && decide (500 ≤ clearanceCm)

/-- Source: DLR 15/1993/M [corpo] art. 8 n.º 1 h) (vigor 2026-11-20). Selling allowed with authorisation
if compatible with road use and safety, and the place has permitted parking. -/
def sellingPermitted (authorised compatible hasParking : Bool) : Bool :=
  authorised && compatible && hasParking

/-- Source: DLR 15/1993/M [corpo] art. 8 n.º 3 (vigor 2026-11-20). A deposit may be required, equal to the
cost of reinstatement works. -/
def maxDeposit (reinstatementCost : Cents) : Cents := reinstatementCost

/-- Source: DLR 15/1993/M [corpo] art. 9 n.º 1 a) (vigor 2026-11-20). Fences, constructions and retaining
walls prohibited in visibility zones or less than 2 m from the bermas, ditches or kerbs. -/
def fenceProhibitedN1 (inVisibility : Bool) (distBermaCm : Nat) : Bool :=
  inVisibility || decide (distBermaCm < 200)

/-- Source: DLR 15/1993/M [corpo] art. 9 n.º 4 a) (vigor 2026-11-20). Exception (with favourable prior
opinion): trimmed hedges ≤ 0,90 m and easily removable mesh/plain-wire fences ≤ 2 m, both at ≥ 1 m from
the road zone, if harmless to the road. -/
def hedgeFenceException (opinion harmless isHedge : Bool) (heightCm distZoneCm : Nat) : Bool :=
  opinion && harmless && decide (100 ≤ distZoneCm) &&
    decide (heightCm ≤ (if isHedge then 90 else 200))

/-- A wire fence at 150 cm: caught by the 2 m rule (if the berma is at the zone limit), saved by n.º 4 a). -/
theorem fence_band_allowed :
    fenceProhibitedN1 false 150 = true ∧ hedgeFenceException true true false 180 150 = true := by
  decide

/-- Source: DLR 15/1993/M [corpo] art. 9 n.º 1 d) (vigor 2026-11-20). Panoramic points: buildings or
obstacles within 50 m of the road axis (or in visibility zones) prohibited unless the top is at least
1 m below the lowest point of the grade (heights in cm on a common datum). -/
def panoramicProhibited (panoramic inVisibility : Bool) (distAxisCm : Nat) (topCm gradeLowCm : Int) :
    Bool :=
  panoramic && (inVisibility || decide (distAxisCm ≤ 5000)) && !decide (topCm + 100 ≤ gradeLowCm)

/-- Source: DLR 15/1993/M [corpo] art. 9 n.º 1 i) e j) (vigor 2026-11-20). Planting within 2 m of the
road-zone limit (unless the directorate promotes/authorises), terrain alteration within 20 m (unless
licensed after favourable opinion); both also in visibility zones. -/
def plantingProhibited (inVisibility : Bool) (distCm : Nat) (dreAuth : Bool) : Bool :=
  !dreAuth && (inVisibility || decide (distCm < 200))
/-- Source: DLR 15/1993/M [corpo] art. 9 n.º 1 j) (vigor 2026-11-20). Terrain alteration within 20 m. -/
def earthworksProhibited (inVisibility : Bool) (distCm : Nat) (licensedWithOpinion : Bool) : Bool :=
  !licensedWithOpinion && (inVisibility || decide (distCm < 2000))

/-- Source: DLR 15/1993/M [corpo] art. 9 n.º 1 l) (vigor 2026-11-20). Advertising within 50 m (via rápida
/ via expresso) or 20 m (other regional roads) of the road-zone limit, or in visibility zones, unless
on the building's own walls or identification signs of installations of general interest
"desde que autorizadas". `authAppliesToWalls` selects whether the authorisation proviso also governs
the wall case. -/
def adProhibited (authAppliesToWalls : Bool) (expressway inVisibility onOwnWall idSign authorised : Bool)
    (distCm : Nat) : Bool :=
  let inBand := inVisibility || decide (distCm < (if expressway then 5000 else 2000))
  let excepted := (onOwnWall && (!authAppliesToWalls || authorised)) || (idSign && authorised)
  inBand && !excepted

theorem ads_readings_differ :
    adProhibited false false false true false false 500 = false ∧
    adProhibited true false false true false false 500 = true := by decide

theorem ad_band_expressway : adProhibited false true false false false false 3000 = true ∧
    adProhibited false false false false false false 3000 = false := by decide

/-- Source: DLR 15/1993/M [corpo] art. 9 n.º 4 e) (vigor 2026-11-20). Buildings set before 1993-09-05
(certified by the municipality) are excepted if later works did not worsen setbacks or safety. -/
def preexistingExcepted (opinion certified worsened : Bool) (built : Date) : Bool :=
  opinion && certified && !worsened && decide (built < (⟨1993, 9, 5⟩ : Date))

/-- Source: DLR 15/1993/M [corpo] art. 9 n.º 2 (vigor 2026-11-20). Distance of a construction measured
from its most protruding part (stairs, balconies, eaves): the minimum over the parts. -/
def constructionDistance (main : Nat) (parts : List Nat) : Nat := parts.foldl min main

theorem constructionDistance_le (m : Nat) (ps : List Nat) : constructionDistance m ps ≤ m := by
  unfold constructionDistance
  induction ps generalizing m with
  | nil => simp
  | cons p ps ih => simp only [List.foldl]; exact Nat.le_trans (ih _) (Nat.min_le_left _ _)

end Law.Acts.Varios.P1820
