import Law.Common
import Law.Prazos.Auxiliares

/-!
# DLR 1-A/2020/M (Madeira budget 2020), arts. 7–78 (batch 007)

## Articles formalized
* art. 7 — net-debt increase: ceiling of n.º 1 (an input: the amount resulting from the second amendment to the
  State Budget 2020), plus at most 158 700 000 € of new loans for the new Hospital Central (n.º 2), plus the
  unused 2019 balances (n.º 3).
* art. 8 — gross borrowing ceiling = sum of a)–d); maximum term 50 years.
* art. 10 — prior authorisation (n.os 1, 2) and prior favourable opinion (n.º 3) of the finance member for
  financing and derivatives; acts without them are ineffective (n.º 4).
* art. 11 n.º 1 — active Treasury operations up to 250 M€, interest capitalisation included, treasury
  applications and restructurings excluded.
* art. 22 — budget freezes ("cativações"): rates per economic classification (n.º 1), purposes excluded (n.º 2),
  SESARAM excluded from c) (n.º 3), automatic release of EU-cofinanced items once the application is approved
  (n.º 4).
* art. 23 — management balances of SFAs: delivery by 30-04-2021, waiver request by 28-02-2021, entities in the
  general-government perimeter excluded (n.º 4).
* art. 26 — expenditure authorisation ladder in public procurement (100 k€ … 7,5 M€, Council unlimited); not for
  public enterprises in the perimeter (n.º 2).
* art. 27 — higher ceilings for expenses itemised in approved activity plans (150 k€ / 300 k€); changes keep the
  competence while their cost is ≤ 10 % of the initial ceiling (n.os 2, 3).
* art. 28 — multi-year commitments: prior finance authorisation (n.º 1), ladder 500 k€ / 1 M€ / unlimited
  (n.º 2), ISS-RAM (n.º 3), own governing body when no arrears and only own or EU revenue (n.º 4).
* art. 31 — commitments above 300 k€ need prior finance authorisation; SESARAM dispensed up to 500 k€; ISS-RAM
  outside n.º 1.
* art. 38 — health contract-programmes: favourable finance opinion, at most 3 years, effective on signature.
* art. 43 — 2020 recruitment map approved per semester, by day 15 of the 2nd month of the semester.
* art. 45 — extension of mobility / public-interest assignments to 31-12-2020 unless expressly opposed.
* art. 47 n.os 1, 2, 3, 6 — acts needing the finance member's prior opinion or a communication; nullity.
* art. 49 — fixed-term teachers: no expiry compensation if re-hired by 31 December of the following school year;
  payment only from 1 January of that school year.
* art. 50 — transitional incentive for doctors in shortage specialties (eligibility, non-cumulation, weekly rest,
  30-day deadline for the joint order).
* art. 51 — service contracts: global cap at 2019 spending (n.º 1), per-contract caps (n.º 2), waiver (n.º 3),
  new contracts (n.º 4), monthly communication (n.º 5), exemptions (n.os 7, 8), nullity (n.º 14).
* art. 55 — SITEPR reporting: quarterly; failure freezes / retains 10 % and blocks HR/procurement files.
* art. 57 — 2020 island allowance ("subsídio de insularidade"): six bands, 140 € floor for bands a)–c).
* art. 66 — arrears on leases/concessions: recovery duty beyond 90 days; quarterly reports.
* art. 69 — exceptional use of treasury balances; earmarked sums replaced by 31-12-2020.
* art. 75 — 2020 collections deposited by 31-01-2021 may be referred to 31-12-2020.
* art. 78 — DLR 30/2013/M: exceptional regime extended to 31-12-2020; waiting period two years for requests from
  01-01-2020.

## Modelling choices and readings
* art. 7: the n.º 3 balances are read as raising the aggregate ceiling (n.os 1 + 2); the hospital loans are also
  capped on their own at 158,7 M€. The n.º 1 amount comes from another law and is an input.
* art. 10: an entity outside the perimeter with negative equity borrowing more than one year from a bank needs
  both the n.º 2 authorisation and the n.º 3 opinion (`overlap_n2_n3`).
* art. 22: which purpose of n.º 2 applies, and whether a rubric falls in an exception of n.º 1, are inputs.
* art. 27 n.º 2: "custo total" of the changes is compared with 10 % of the initial ceiling, not with the contract.
* art. 45 n.º 2 covers assignments that ended on 31-12-2019 regardless of whether they existed at entry into force.
* art. 49: the contract's school year is identified by its start year `s` (s/s+1); "ano letivo seguinte" is
  (s+1)/(s+2), whose 31 December is 31-12-(s+1) and whose 1 January is 01-01-(s+2).
* art. 57: band by monthly base pay; the rate applies to the annual base pay incl. holiday and Christmas pay
  (DLR 42-A/2016/M art. 59 n.º 7, read from the DB), modelled as an input `annual`; result rounded down to the
  cent. The pro-rating by time served (n.º 4) is left out (it is a full-year model).
* art. 51 n.º 5: "nos primeiros 10 dias úteis" is modelled by the working-day index of the communication.
* arts. 23 n.º 2, 43 and 50 n.º 3: a last day on a Sunday or holiday passes to the next working day
  (Código Civil, art. 279 e), `passaFim`). The dates of arts. 49 and 75 do not pass: the first
  bounds the window without compensation, and payment starts the day after; the second closes the
  accounts.

## Left out
Art. 67 (superseded — a programme to approve in 2020, no computable rule).

## Notes (not findings)
* art. 57 has notches at each band edge: one cent more of monthly pay can lower the allowance (at 750 € from
  210 € to 157,50 €; at 2 800 € from 196 € to 98 €) (`insularity_notch_750`, `insularity_notch_2800`). This is the
  ordinary effect of whole-income bands, also present in the 2017 table of DLR 42-A/2016/M art. 59 n.º 9.
* art. 28 n.º 2 c) gives unlimited competence to the regional secretaries but does not list the Vice-President,
  who under art. 26 ranks above them (`vp_absent_from_art28`).
* art. 23 n.º 4 excludes entities inside the perimeter from n.os 1–3; whether any SFA remains outside the
  perimeter is a fact, not text.
* art. 51 n.º 2 ("idêntico objeto ou contraparte") and n.º 4 ("diferente objeto e contraparte") are exact
  complements (`n2_n4_partition`).
* art. 45: an assignment whose maximum term ended between 01-01-2020 and the entry into force is covered by
  neither n.º 1 (not "existentes") nor n.º 2 (not 31-12-2019) (`mobility_gap`). Entry date is an input.
* arts. 43, 45, 47, 50, 57, 69, 75 are by their own text limited to 2020; arts. 23, 75 run into early 2021.

Findings: none.

Left out: art. 11 n.º 2, art. 22 n.os 5–8, art. 47 n.os 4–5, art. 51 n.os 6, 9–11, art. 55 n.os 5–7 (competence,
scope and reporting duties with no decidable condition beyond those modelled).

## Findings
None.
-/

namespace Law.Acts.DLR_1_A_2020_M.P007

open Law
open Law.Prazos (passaFim)

/-! ## Art. 7 — net debt -/

/-- Source: DLR 1-A/2020/M [decreto] art. 7 n.º 2 (vigor 2020-08-11). Cap on the net-debt increase from new loans
for the new Hospital Central da Madeira: 158 700 000 €. -/
def hospitalLoanCap : Cents := 15870000000

/-- Source: DLR 1-A/2020/M [decreto] art. 7 n.º 1, n.º 2 e n.º 3 (vigor 2020-08-11). The net-debt increase is
lawful when the general increase plus the hospital loans stays within the n.º 1 amount plus the hospital cap plus
the unused 2019 balances, and the hospital loans alone stay within 158,7 M€. -/
def netDebtIncreaseLawful (general hospital n1Amount unused2019 : Cents) : Bool :=
  decide (general + hospital ≤ n1Amount + hospitalLoanCap + unused2019) && decide (hospital ≤ hospitalLoanCap)

/-- Hospital loans cannot be used to exceed the hospital cap, whatever the other headroom. -/
theorem hospital_cap_binding (g h a u : Cents) (hh : h > hospitalLoanCap) :
    netDebtIncreaseLawful g h a u = false := by
  simp only [netDebtIncreaseLawful, Bool.and_eq_false_iff, decide_eq_false_iff_not]
  unfold hospitalLoanCap Cents at *
  right; omega

/-! ## Art. 8 — borrowing -/

/-- Source: DLR 1-A/2020/M [decreto] art. 8 (vigor 1900-01-01). Maximum term of loans: 50 years. -/
def maxLoanTermYears : Nat := 50

/-- Source: DLR 1-A/2020/M [decreto] art. 8 a) a d) (vigor 1900-01-01). Gross borrowing ceiling: art. 7 increase
+ regularisation of overdue debt + amortisations of the year + other debt-reducing operations (market cost). -/
def borrowingCeiling (art7Increase regularisation amortisations otherReductions : Cents) : Cents :=
  art7Increase + regularisation + amortisations + otherReductions

/-- Source: DLR 1-A/2020/M [decreto] art. 8 (vigor 1900-01-01). A loan is authorised when its term is at most 50
years and the total contracted stays within the ceiling. -/
def loanAuthorised (termYears : Nat) (totalContracted ceiling : Cents) : Bool :=
  decide (termYears ≤ maxLoanTermYears) && decide (totalContracted ≤ ceiling)

/-- With non-negative refinancing items, gross borrowing may exceed the net increase of art. 7. -/
theorem ceiling_ge_net (a b c d : Cents) (hb : 0 ≤ b) (hc : 0 ≤ c) (hd : 0 ≤ d) :
    a ≤ borrowingCeiling a b c d := by
  unfold borrowingCeiling Cents at *; omega

/-! ## Art. 10 — financing of public entities -/

/-- Kind of entity for art. 10. -/
inductive Entity10
  | inPerimeter            -- integrated in the general government in national accounts
  | regionalSEEOutside     -- regional public-enterprise sector, outside the perimeter
  | otherPublicOutside     -- other public entity outside the perimeter
  deriving DecidableEq, Repr

/-- An operation under art. 10. -/
structure Op10 where
  derivative : Bool
  fromCreditInstitution : Bool
  termMonths : Nat
  deriving Repr

/-- Source: DLR 1-A/2020/M [decreto] art. 10 n.º 1 e n.º 2 (vigor 1900-01-01). Prior authorisation of the finance
member: any financing or derivative of a perimeter entity; credit-institution financing of a SEE entity outside the
perimeter with negative equity. -/
def needsAuthorisation (e : Entity10) (negativeEquity : Bool) (o : Op10) : Bool :=
  match e with
  | .inPerimeter => true
  | .regionalSEEOutside => !o.derivative && o.fromCreditInstitution && negativeEquity
  | .otherPublicOutside => false

/-- Source: DLR 1-A/2020/M [decreto] art. 10 n.º 3 (vigor 1900-01-01). Prior favourable opinion: financing for more
than one year, or derivatives, by public entities outside the perimeter. -/
def needsOpinion (e : Entity10) (o : Op10) : Bool :=
  match e with
  | .inPerimeter => false
  | _ => o.derivative || decide (o.termMonths > 12)

/-- Source: DLR 1-A/2020/M [decreto] art. 10 n.º 4 (vigor 1900-01-01). The act is effective only if every required
authorisation / opinion was obtained. -/
def effective10 (e : Entity10) (neg : Bool) (o : Op10) (authorised favourableOpinion : Bool) : Bool :=
  (!needsAuthorisation e neg o || authorised) && (!needsOpinion e o || favourableOpinion)

theorem overlap_n2_n3 :
    needsAuthorisation .regionalSEEOutside true ⟨false, true, 24⟩ = true ∧
    needsOpinion .regionalSEEOutside ⟨false, true, 24⟩ = true := by decide

/-- Short-term non-bank financing of a SEE entity outside the perimeter needs nothing, even with negative equity. -/
theorem short_nonbank_free : effective10 .regionalSEEOutside true ⟨false, false, 6⟩ false false = true := by
  decide

/-! ## Art. 11 — active Treasury operations -/

/-- Source: DLR 1-A/2020/M [decreto] art. 11 n.º 1 (vigor 2020-08-11). Ceiling on active operations: 250 M€. -/
def activeOpsCap : Cents := 25000000000

/-- An active operation: amount, capitalised interest, and whether it is a treasury application or a restructuring
/ consolidation of credits (not counted). -/
structure ActiveOp where
  amount : Cents
  capitalisedInterest : Cents
  excluded : Bool

/-- Source: DLR 1-A/2020/M [decreto] art. 11 n.º 1 (vigor 2020-08-11). Amount counted against the ceiling. -/
def countedActive : List ActiveOp → Cents
  | [] => 0
  | o :: os => (if o.excluded then 0 else o.amount + o.capitalisedInterest) + countedActive os

/-- Source: DLR 1-A/2020/M [decreto] art. 11 n.º 1 (vigor 2020-08-11). Operations are within the authorisation. -/
def activeOpsWithin (ops : List ActiveOp) : Bool := decide (countedActive ops ≤ activeOpsCap)

/-- Capitalised interest counts: 249 M€ lent plus 2 M€ capitalised exceeds the ceiling. -/
theorem interest_counts : activeOpsWithin [⟨24900000000, 200000000, false⟩] = false := by decide

/-! ## Art. 22 — budget freezes -/

/-- Economic classification for art. 22 n.º 1. -/
inductive Rubric22
  | overtime | otherAllowances | goodsAndServices | currentTransfers | subsidies | capitalGoods
  | capitalTransfers | other
  deriving DecidableEq, Repr

/-- Source: DLR 1-A/2020/M [decreto] art. 22 n.º 1 a) a g) (vigor 1900-01-01). Freeze rate (milli-percent);
`inException` covers the exceptions inside each line (island allowance, SFA staff and health transfers,
concession subsidies, cofinanced projects). -/
def freezeRate (r : Rubric22) (inException : Bool) : Rate :=
  if inException then 0 else
  match r with
  | .overtime => 45000
  | .otherAllowances => 25000
  | .goodsAndServices => 25000
  | .currentTransfers => 25000
  | .subsidies => 35000
  | .capitalGoods => 25000
  | .capitalTransfers => 25000
  | .other => 0

/-- Source: DLR 1-A/2020/M [decreto] art. 22 n.º 1, n.º 2, n.º 3 e n.º 4 (vigor 1900-01-01). Frozen amount
(rounded down to the cent): zero for the purposes of n.º 2, for SESARAM goods and services (n.º 3), and for
EU-cofinanced items with approved application (n.º 4). -/
def frozenAmount (r : Rubric22) (appropriation : Cents) (inException excludedPurposeN2 isSESARAM
    euCofinancedApproved : Bool) : Cents :=
  if excludedPurposeN2 || (isSESARAM && r == .goodsAndServices) || euCofinancedApproved then 0
  else scaled appropriation (freezeRate r inException) / 100000

theorem freeze_rate_max (r : Rubric22) (e : Bool) : freezeRate r e ≤ 45000 := by
  cases e <;> cases r <;> decide

theorem frozen_le_appropriation (r : Rubric22) (a : Cents) (e x s u : Bool) (ha : 0 ≤ a) :
    0 ≤ frozenAmount r a e x s u ∧ frozenAmount r a e x s u ≤ a := by
  unfold frozenAmount scaled
  split
  · unfold Cents at *; constructor <;> omega
  · have h1 := freeze_rate_max r e
    have h0 : 0 ≤ freezeRate r e := by cases e <;> cases r <;> decide
    unfold Cents Rate at *
    constructor
    · exact Int.ediv_nonneg (Int.mul_nonneg ha h0) (by decide)
    · have : a * freezeRate r e ≤ a * 100000 := Int.mul_le_mul_of_nonneg_left (by omega) ha
      omega

/-! ## Art. 23 — management balances -/

/-- Source: DLR 1-A/2020/M [decreto] art. 23 n.º 1 (vigor 1900-01-01). Delivery deadline: 30-04-2021. -/
def balanceDeliveryDeadline : Date := ⟨2021, 4, 30⟩

/-- Source: DLR 1-A/2020/M [decreto] art. 23 n.º 2 (vigor 1900-01-01). Waiver request deadline: 28-02-2021. -/
def waiverRequestDeadline : Date := passaFim ⟨2021, 2, 28⟩

/-- 28 February 2021 is a Sunday. -/
example : waiverRequestDeadline = ⟨2021, 3, 1⟩ := by decide +kernel

/-- Source: DLR 1-A/2020/M [decreto] art. 23 n.º 1, n.º 2 e n.º 4 (vigor 1900-01-01). An SFA must deliver its
own-revenue balance unless it is inside the perimeter (n.º 4) or a waiver requested by 28-02-2021 was granted. -/
def mustDeliverBalance (inPerimeter : Bool) (waiverRequest : Option Date) (waiverGranted : Bool) : Bool :=
  !inPerimeter &&
    !(waiverGranted && match waiverRequest with
      | some t => decide (t ≤ waiverRequestDeadline)
      | none => false)

/-- Source: DLR 1-A/2020/M [decreto] art. 23 n.º 1 (vigor 1900-01-01). Compliance: either no duty, or delivery by
30-04-2021. -/
def balanceCompliant (inPerimeter : Bool) (req : Option Date) (granted : Bool) (delivered : Option Date) : Bool :=
  !mustDeliverBalance inPerimeter req granted ||
    match delivered with
    | some t => decide (t ≤ balanceDeliveryDeadline)
    | none => false

/-- A waiver granted on a late request (2 March 2021) does not release the duty. -/
theorem late_waiver_ineffective : mustDeliverBalance false (some ⟨2021, 3, 2⟩) true = true := by
  decide +kernel

/-! ## Arts. 26–28 — competence to authorise expenditure -/

/-- Authorising bodies. -/
inductive Authority
  | directorRegional | sfaBoard | secretary | vicePresident | president | council
  deriving DecidableEq, Repr

/-- Source: DLR 1-A/2020/M [decreto] art. 26 n.º 1 a) a f) (vigor 1900-01-01). Procurement authorisation ceiling
(`none` = unlimited). -/
def procurementLimit : Authority → Option Cents
  | .directorRegional => some 10000000
  | .sfaBoard => some 20000000
  | .secretary => some 375000000
  | .vicePresident => some 500000000
  | .president => some 750000000
  | .council => none

/-- Source: DLR 1-A/2020/M [decreto] art. 26 n.º 1 e n.º 2 (vigor 1900-01-01). Competence under art. 26 (not
applicable to public enterprises inside the perimeter). -/
def mayAuthoriseProcurement (a : Authority) (amount : Cents) (publicEnterpriseInPerimeter : Bool) : Bool :=
  !publicEnterpriseInPerimeter &&
    match procurementLimit a with
    | some l => decide (amount ≤ l)
    | none => true

/-- Source: DLR 1-A/2020/M [decreto] art. 27 n.º 1 (vigor 1900-01-01). Ceiling for expenses itemised in approved
activity plans (only directors and SFA boards). -/
def planLimit : Authority → Option Cents
  | .directorRegional => some 15000000
  | .sfaBoard => some 30000000
  | _ => none

/-- Source: DLR 1-A/2020/M [decreto] art. 27 n.º 2 e n.º 3 (vigor 1900-01-01). The initially competent body keeps
competence for changes, variants, price revisions and additional contracts whose cost is ≤ 10 % of its ceiling;
beyond that the body competent for the total decides. -/
def keepsCompetenceForChanges (a : Authority) (changesCost : Cents) : Bool :=
  match planLimit a with
  | some l => decide (changesCost * 10 ≤ l)
  | none => false

/-- A director can end up authorising 165 k€ of plan expenses: 150 k€ plus 15 k€ of changes. -/
theorem plan_total_reaches_110pct :
    planLimit .directorRegional = some 15000000 ∧ keepsCompetenceForChanges .directorRegional 1500000 = true ∧
    keepsCompetenceForChanges .directorRegional 1500001 = false := by decide

/-- Plan-itemised expenses get 1,5× the art. 26 ceiling for both bodies. -/
theorem plan_limits_1_5x :
    (∀ a, a = Authority.directorRegional ∨ a = Authority.sfaBoard →
      ∃ l p, procurementLimit a = some l ∧ planLimit a = some p ∧ 2 * p = 3 * l) := by
  intro a h
  rcases h with rfl | rfl
  · exact ⟨10000000, 15000000, rfl, rfl, by decide⟩
  · exact ⟨20000000, 30000000, rfl, rfl, by decide⟩

/-- Source: DLR 1-A/2020/M [decreto] art. 28 n.º 2 a) a c) (vigor 1900-01-01). Ceiling for expenses of approved
multi-year plans: `some (some l)` = up to l, `some none` = unlimited, `none` = not competent. -/
def multiYearLimit : Authority → Option (Option Cents)
  | .directorRegional => some (some 50000000)
  | .sfaBoard => some (some 100000000)
  | .secretary => some none
  | .president => some none
  | _ => none

/-- Source: DLR 1-A/2020/M [decreto] art. 28 n.º 1, n.º 3 e n.º 4 (vigor 1900-01-01). Who must give the prior
authorisation for a multi-year commitment. -/
inductive MultiYearAuthoriser | financeMember | financeAfterTutelaOpinion | ownGoverningBody
  deriving DecidableEq, Repr

/-- Source: DLR 1-A/2020/M [decreto] art. 28 n.º 1, n.º 3 e n.º 4 (vigor 1900-01-01). Own body when the entity has
no arrears and only own or EU-cofinancing revenue is involved; ISS-RAM: finance member after favourable tutela
opinion; otherwise the finance member. -/
def multiYearAuthoriser (isISS hasArrears onlyOwnOrEURevenue : Bool) : MultiYearAuthoriser :=
  if !hasArrears && onlyOwnOrEURevenue then .ownGoverningBody
  else if isISS then .financeAfterTutelaOpinion
  else .financeMember

/-- Source: DLR 1-A/2020/M [decreto] art. 28 n.º 2 (vigor 1900-01-01). Competence to authorise multi-year plan
expenses, given the n.º 1 authorisation. -/
def mayAuthoriseMultiYear (a : Authority) (amount : Cents) (priorAuth : Bool) : Bool :=
  priorAuth && match multiYearLimit a with
    | some (some l) => decide (amount ≤ l)
    | some none => true
    | none => false

/-- Ranking inversion: the Vice-President has a higher procurement ceiling than a secretary (art. 26), but is not
listed in art. 28 n.º 2, where secretaries are unlimited. -/
theorem vp_absent_from_art28 :
    mayAuthoriseProcurement .vicePresident 450000000 false = true ∧
    mayAuthoriseProcurement .secretary 450000000 false = false ∧
    mayAuthoriseMultiYear .vicePresident 1 true = false ∧
    mayAuthoriseMultiYear .secretary 1000000000000 true = true := by decide

/-! ## Art. 31 — commitments above 300 k€ -/

/-- Kind of entity for art. 31. -/
inductive Entity31 | sesaram | issRam | other
  deriving DecidableEq, Repr

/-- Source: DLR 1-A/2020/M [decreto] art. 31 n.º 1, n.º 2 e n.º 3 (vigor 1900-01-01). Prior finance authorisation
for commitments above 300 k€; SESARAM dispensed up to 500 k€; ISS-RAM outside n.º 1. -/
def needsPriorAuth31 (e : Entity31) (amount : Cents) : Bool :=
  match e with
  | .issRam => false
  | .sesaram => decide (amount > 50000000)
  | .other => decide (amount > 30000000)

theorem threshold_strict_300k : needsPriorAuth31 .other 30000000 = false ∧
    needsPriorAuth31 .other 30000001 = true := by decide

/-- SESARAM's 300–500 k€ band. -/
theorem sesaram_band (x : Cents) (h1 : 30000000 < x) (h2 : x ≤ 50000000) :
    needsPriorAuth31 .sesaram x = false ∧ needsPriorAuth31 .other x = true := by
  simp only [needsPriorAuth31, decide_eq_false_iff_not, decide_eq_true_eq]; unfold Cents at *; omega

/-! ## Art. 38 — health contract-programmes -/

/-- Source: DLR 1-A/2020/M [decreto] art. 38 n.º 2 (vigor 1900-01-01). Maximum duration of multi-year charges. -/
def contractProgrammeMaxYears : Nat := 3

/-- Source: DLR 1-A/2020/M [decreto] art. 38 n.º 1 e n.º 2 (vigor 1900-01-01). A contract-programme of the
continuing-care network may be concluded after a favourable finance opinion, with charges over at most 3 years. -/
def contractProgrammeLawful (favourableOpinion : Bool) (years : Nat) : Bool :=
  favourableOpinion && decide (years ≤ contractProgrammeMaxYears)

/-- Source: DLR 1-A/2020/M [decreto] art. 38 n.º 2 (vigor 1900-01-01). Effective on signature; publication in the
JORAM is a duty but not a condition of effectiveness. -/
def contractProgrammeEffective (signed _published : Bool) : Bool := signed

theorem effective_before_publication : contractProgrammeEffective true false = true := rfl

/-! ## Art. 43 — recruitment map -/

/-- Semester of 2020. -/
inductive Semester | first | second
  deriving DecidableEq, Repr

/-- Source: DLR 1-A/2020/M [decreto] art. 43 (vigor 1900-01-01). Approval deadline of the 2020 consolidated
recruitment map: day 15 of the 2nd month of the semester. -/
def recruitmentMapDeadline : Semester → Date
  | .first => passaFim ⟨2020, 2, 15⟩
  | .second => passaFim ⟨2020, 8, 15⟩

/-- 15 February 2020 is a Saturday; 15 August is a Saturday and a holiday. -/
example : [Semester.first, .second].map recruitmentMapDeadline =
    [⟨2020, 2, 15⟩, ⟨2020, 8, 17⟩] := by
  decide +kernel

/-- Source: DLR 1-A/2020/M [decreto] art. 43 (vigor 1900-01-01). Approval on time. -/
def recruitmentMapOnTime (s : Semester) (approved : Date) : Bool := decide (approved ≤ recruitmentMapDeadline s)

/-! ## Art. 45 — extension of mobility -/

/-- A mobility or public-interest assignment. -/
structure Mobility where
  existedAtEntry : Bool
  maxEnd : Date
  bodiesOppose : Bool
  workerConsentWasNeeded : Bool
  workerOpposes : Bool

/-- Source: DLR 1-A/2020/M [decreto] art. 45 n.º 1 e n.º 2 (vigor 1900-01-01). Eligible: existing at entry into
force with maximum term ending in 2020, or ending on 31-12-2019. -/
def mobilityEligible (m : Mobility) : Bool :=
  (m.existedAtEntry && m.maxEnd.y == 2020) || m.maxEnd == ⟨2019, 12, 31⟩

/-- Source: DLR 1-A/2020/M [decreto] art. 45 n.º 3 (vigor 1900-01-01). Express opposition by the bodies, or by the
worker where the worker's consent was needed to constitute it. -/
def mobilityOpposed (m : Mobility) : Bool := m.bodiesOppose || (m.workerConsentWasNeeded && m.workerOpposes)

/-- Source: DLR 1-A/2020/M [decreto] art. 45 n.º 1 a n.º 3 (vigor 1900-01-01). End date after the automatic
extension. -/
def mobilityEnd (m : Mobility) : Date :=
  if mobilityEligible m && !mobilityOpposed m then ⟨2020, 12, 31⟩ else m.maxEnd

/-- A worker whose consent was not needed cannot block the extension. -/
theorem worker_opposition_irrelevant :
    mobilityEnd ⟨true, ⟨2020, 6, 30⟩, false, false, true⟩ = ⟨2020, 12, 31⟩ := by decide

/-- An assignment that ended on 15-01-2020, before entry into force, is not extended, while one that ended on
31-12-2019 is. -/
theorem mobility_gap :
    mobilityEnd ⟨false, ⟨2020, 1, 15⟩, false, false, false⟩ = ⟨2020, 1, 15⟩ ∧
    mobilityEnd ⟨false, ⟨2019, 12, 31⟩, false, false, false⟩ = ⟨2020, 12, 31⟩ := by decide

/-! ## Art. 47 — budget-balance measures -/

/-- Acts listed in art. 47 n.º 1 (prior opinion) and n.º 2 (communication). -/
inductive Act47
  | senior2ndOrMiddleAppointment         -- 1 a)
  | organicDiploma                       -- 1 b)
  | multidisciplinaryTeam                -- 1 c)
  | missionStructure (raisesSpending : Bool)                          -- 1 d)
  | interestAssignmentInPerimeter (raisesHeadcount managerOrDirector : Bool)  -- 1 e)
  | externalMobility (costBorneByOrigin : Bool)                     -- 1 f)
  | returnFromUnpaidLeave (noRightToPost : Bool)                    -- 1 g)
  | recruitmentInternal (raisedHeadcount : Bool)                    -- 2 a)
  | mobilityIntoRegion (raisedHeadcount : Bool)                     -- 2 b)
  | teacherNonTeachingMobility                                      -- 2 c)
  | interestAssignmentSEEOutside (managerOrDirector : Bool)         -- 2 d)
  | other
  deriving DecidableEq, Repr

/-- Source: DLR 1-A/2020/M [decreto] art. 47 n.º 1 a) a g) (vigor 1900-01-01). Acts needing the prior opinion of
the finance and public-administration member in 2020. -/
def needsPriorOpinion47 : Act47 → Bool
  | .senior2ndOrMiddleAppointment => true
  | .organicDiploma => true
  | .multidisciplinaryTeam => true
  | .missionStructure s => s
  | .interestAssignmentInPerimeter h m => h && !m
  | .externalMobility c => c
  | .returnFromUnpaidLeave n => n
  | _ => false

/-- Source: DLR 1-A/2020/M [decreto] art. 47 n.º 2 a) a d) (vigor 1900-01-01). Acts to be communicated. -/
def needsCommunication47 : Act47 → Bool
  | .recruitmentInternal h => h
  | .mobilityIntoRegion h => h
  | .teacherNonTeachingMobility => true
  | .interestAssignmentSEEOutside m => !m
  | _ => false

/-- Source: DLR 1-A/2020/M [decreto] art. 47 n.º 6 (vigor 1900-01-01). Acts in breach of n.os 1–2 are null. -/
def act47Valid (a : Act47) (opinionObtained communicated : Bool) : Bool :=
  (!needsPriorOpinion47 a || opinionObtained) && (!needsCommunication47 a || communicated)

/-- Source: DLR 1-A/2020/M [decreto] art. 47 n.º 3 (vigor 1900-01-01). In 2020, mobility between direct (and
indirect) regional services requires transfer of the art. 21 n.º 3 appropriation. -/
def intraRegionalMobilityLawful (transferMade : Bool) : Bool := transferMade

/-- No act needs both an opinion and a communication. -/
theorem opinion_comm_disjoint (a : Act47) :
    !(needsPriorOpinion47 a && needsCommunication47 a) = true := by
  cases a <;> simp [needsPriorOpinion47, needsCommunication47]

/-! ## Art. 49 — teachers' expiry compensation -/

/-- Source: DLR 1-A/2020/M [decreto] art. 49 n.º 1 (vigor 1900-01-01). Last date for a new contract that removes
the expiry compensation, for a contract of school year s/(s+1): 31 December of the following school year. -/
def rehireDeadline (s : Nat) : Date := ⟨s + 1, 12, 31⟩

/-- Source: DLR 1-A/2020/M [decreto] art. 49 n.º 1 (vigor 1900-01-01). Compensation is due unless a new contract
is concluded by the deadline. -/
def compensationDue (s : Nat) (newContract : Option Date) : Bool :=
  match newContract with
  | some t => !decide (t ≤ rehireDeadline s)
  | none => true

/-- Source: DLR 1-A/2020/M [decreto] art. 49 n.º 2 (vigor 1900-01-01). Earliest payment date: 1 January of the
following school year. -/
def compensationPaymentFrom (s : Nat) : Date := ⟨s + 2, 1, 1⟩

/-- Payment starts the day after the rehire window closes (2019/2020 contract). -/
theorem payment_follows_window : (rehireDeadline 2019).addDays 1 = compensationPaymentFrom 2019 := by decide +kernel

/-! ## Art. 50 — incentive for shortage medical specialties -/

/-- Source: DLR 1-A/2020/M [decreto] art. 50 n.º 1 (vigor 1900-01-01). The incentive applies until 31-12-2020. -/
def incentiveEnd : Date := ⟨2020, 12, 31⟩

/-- Source: DLR 1-A/2020/M [decreto] art. 50 n.º 3 (vigor 1900-01-01). Deadline for the joint order: 30 days from
publication (DR of 2020-01-31). -/
def jointOrderDeadline : Date := passaFim ((⟨2020, 1, 31⟩ : Date).addDays 30)

/-- Source: DLR 1-A/2020/M [decreto] art. 50 n.º 1, n.º 4 e n.º 6 (vigor 1900-01-01). Entitlement for production
on date `d`: exceptional and justified case, doctor in a medical career, shortage specialty, effective service at
SESARAM, work beyond normal hours (n.º 7 includes legal urgent/emergent hours), weekly rest respected, and no other
shortage incentive. -/
def incentiveDue (d : Date) (exceptionalJustified medicalCareer shortageSpecialty atSESARAM beyondNormalHours
    weeklyRestRespected otherShortageIncentive : Bool) : Bool :=
  decide (d ≤ incentiveEnd) && exceptionalJustified && medicalCareer && shortageSpecialty && atSESARAM &&
    beyondNormalHours && weeklyRestRespected && !otherShortageIncentive

/-- The 30th day is Sunday, 1 March 2020. -/
theorem joint_order_deadline_value : jointOrderDeadline = ⟨2020, 3, 2⟩ := by decide +kernel

theorem not_cumulable (d : Date) (a b c e f g : Bool) : incentiveDue d a b c e f g true = false := by
  simp [incentiveDue]

/-! ## Art. 51 — service contracts -/

/-- Source: DLR 1-A/2020/M [decreto] art. 51 n.º 1 e n.º 3 (vigor 2020-08-11). Global cap: non-cofinanced service
spending in 2020 may not exceed that paid in 2019, unless a waiver was granted. -/
def globalServicesCapOk (nonCofinanced2020 paid2019 : Cents) (waiver : Bool) : Bool :=
  waiver || decide (nonCofinanced2020 ≤ paid2019)

/-- A 2020 service contract under art. 51. -/
structure ServiceContract where
  sameObjectOrCounterparty : Bool      -- identical object or counterparty of a 2019 contract
  value2020 : Cents
  value2019Aggregate : Cents           -- n.º 2 a): aggregated per counterparty and acquirer
  unitPriceDeterminable : Bool
  unit2020 : Cents
  unit2019 : Cents
  exemptN7 : Bool                      -- n.º 7 a)–h)
  exemptN8 : Bool                      -- n.º 8 a)–b)
  waiverN3 : Bool
  exceedsN1 : Bool
  authorisedN4 : Bool

/-- Source: DLR 1-A/2020/M [decreto] art. 51 n.º 2, n.º 3, n.º 4, n.º 7, n.º 8 e n.º 14 (vigor 2020-08-11). The
contract is valid (not null) when exempt under n.º 7, or when it respects n.º 2 (renewals / same object or
counterparty) and n.º 4 (new contracts beyond the n.º 1 limit need prior authorisation), each unless exempted by
n.º 8 or, for n.º 2, waived under n.º 3. -/
def serviceContractValid (c : ServiceContract) : Bool :=
  c.exemptN7 ||
    ((!c.sameObjectOrCounterparty || c.exemptN8 || c.waiverN3 ||
        (decide (c.value2020 ≤ c.value2019Aggregate) &&
          (!c.unitPriceDeterminable || decide (c.unit2020 ≤ c.unit2019)))) &&
     (c.sameObjectOrCounterparty || c.exemptN8 || !c.exceedsN1 || c.authorisedN4))

/-- Source: DLR 1-A/2020/M [decreto] art. 51 n.º 5 (vigor 2020-08-11). The monthly communication to the finance
member is due within the first 10 working days of the following month. -/
def communicationOnTime (workingDayOfNextMonth : Nat) : Bool :=
  decide (1 ≤ workingDayOfNextMonth) && decide (workingDayOfNextMonth ≤ 10)

/-- n.º 2 ("idêntico objeto ou contraparte") and n.º 4 ("diferente objeto e contraparte") partition all contracts:
a non-exempt contract is always checked by exactly one of them. -/
theorem n2_n4_partition (sameObj sameParty : Bool) :
    (sameObj || sameParty) = !(!sameObj && !sameParty) := by
  cases sameObj <;> cases sameParty <;> rfl

/-- A renewal 1 cent above its 2019 value is null unless exempted or waived. -/
theorem renewal_over_2019_null :
    serviceContractValid ⟨true, 100001, 100000, false, 0, 0, false, false, false, false, false⟩ = false := by
  decide

/-! ## Art. 55 — SITEPR reporting -/

/-- Source: DLR 1-A/2020/M [decreto] art. 55 n.º 3 (vigor 1900-01-01). SITEPR uploads are quarterly: four a year. -/
def sitepUploadsPerYear : Nat := 12 / 3

/-- Source: DLR 1-A/2020/M [decreto] art. 55 n.º 4 a) (vigor 1900-01-01). Freeze / retention rate: 10 %. -/
def sitepSanctionRate : Rate := 10000

/-- Source: DLR 1-A/2020/M [decreto] art. 55 n.º 4 a) (vigor 1900-01-01). Amount frozen (appropriations) or
retained (transfers) in each month following non-compliance; rounded down to the cent. -/
def sitepSanction (compliant : Bool) (monthlyBase : Cents) : Cents :=
  if compliant then 0 else scaled monthlyBase sitepSanctionRate / 100000

/-- Source: DLR 1-A/2020/M [decreto] art. 55 n.º 4 b) (vigor 1900-01-01). HR and procurement files addressed to the
finance department are not processed while the entity is in breach. -/
def filesProcessed (compliant : Bool) : Bool := compliant

theorem sitep_sanction_tenth (b : Cents) (hb : 0 ≤ b) :
    0 ≤ sitepSanction false b ∧ sitepSanction false b * 10 ≤ b := by
  simp only [sitepSanction, scaled, sitepSanctionRate, Cents] at *
  constructor <;> omega

/-! ## Art. 57 — island allowance 2020 -/

/-- Source: DLR 1-A/2020/M [decreto] art. 57 n.º 1 a) a f) (vigor 1900-01-01). Rate (milli-percent) by monthly base
pay band (cents). -/
def insularityRate (monthly : Cents) : Rate :=
  if monthly ≤ 75000 then 2000
  else if monthly ≤ 92000 then 1500
  else if monthly ≤ 140000 then 1000
  else if monthly ≤ 190000 then 750
  else if monthly ≤ 280000 then 500
  else 250

/-- Source: DLR 1-A/2020/M [decreto] art. 57 n.º 2 (vigor 1900-01-01). Floor of 140 € for bands a) to c). -/
def insularityFloor : Cents := 14000

/-- Source: DLR 1-A/2020/M [decreto] art. 57 n.º 1 e n.º 2 (vigor 1900-01-01). Allowance: band rate on the annual
base pay (`annual`, incl. holiday and Christmas pay), rounded down to the cent, with the 140 € floor for pay up to
1 400 €. -/
def insularityAllowance (monthly annual : Cents) : Cents :=
  let base := scaled annual (insularityRate monthly) / 100000
  if monthly ≤ 140000 then max base insularityFloor else base

/-- Source: DLR 42-A/2016/M [decreto] art. 59 n.º 7 (vigor 2016-12-30). The annual base includes holiday and
Christmas pay: 14 monthly payments. -/
def annualFromMonthly (m : Cents) : Cents := 14 * m

/-- Shorthand: allowance for a full year at monthly pay `m`. -/
def allowanceFullYear (m : Cents) : Cents := insularityAllowance m (annualFromMonthly m)

theorem insularity_rate_antitone (a b : Cents) (h : a ≤ b) : insularityRate b ≤ insularityRate a := by
  unfold insularityRate Rate Cents at *
  repeat' split
  all_goals omega

theorem insularity_notch_750 : allowanceFullYear 75000 = 21000 ∧ allowanceFullYear 75001 = 15750 := by decide

theorem insularity_notch_2800 : allowanceFullYear 280000 = 19600 ∧ allowanceFullYear 280001 = 9800 := by decide

/-- The 140 € floor binds at the bottom of band c) (920,01 €) and is lost at 1 400,01 €. -/
theorem insularity_floor_binds : allowanceFullYear 92001 = 14000 ∧ allowanceFullYear 140001 = 14700 := by decide

/-- Every worker in bands a)–c) gets at least 140 €. -/
theorem floor_bands_ac (m a : Cents) (h : m ≤ 140000) : insularityFloor ≤ insularityAllowance m a := by
  simp only [insularityAllowance, h, if_true]; exact Int.le_max_right _ _

/-! ## Art. 66 — arrears on leases and concessions -/

/-- Source: DLR 1-A/2020/M [decreto] art. 66 n.º 2 (vigor 1900-01-01). Recovery proceedings are due when arrears
exceed 90 days and no voluntary settlement was concluded. -/
def mustStartRecovery (daysOverdue : Nat) (voluntaryAgreement : Bool) : Bool :=
  decide (daysOverdue > 90) && !voluntaryAgreement

/-- Source: DLR 1-A/2020/M [decreto] art. 66 n.º 3 (vigor 1900-01-01). Quarterly reports: four a year. -/
def patrimonyReportsPerYear : Nat := 12 / 3

theorem recovery_strict_at_90 : mustStartRecovery 90 false = false ∧ mustStartRecovery 91 false = true := by
  decide

/-! ## Art. 69 — treasury balances -/

/-- Source: DLR 1-A/2020/M [decreto] art. 69 (vigor 1900-01-01). Earmarked balances used must be replaced by the
end of the 2020 economic year. -/
def earmarkedRepaymentDeadline : Date := ⟨2020, 12, 31⟩

/-- Source: DLR 1-A/2020/M [decreto] art. 69 (vigor 1900-01-01). Use is lawful when exceptional, in the public
interest, with no delay to third parties, and, for earmarked balances, replaced by 31-12-2020. -/
def balanceUseLawful (publicInterest noDelay earmarked : Bool) (repaidOn : Option Date) : Bool :=
  publicInterest && noDelay &&
    (!earmarked || match repaidOn with
      | some t => decide (t ≤ earmarkedRepaymentDeadline)
      | none => false)

theorem earmarked_repaid_2021_unlawful : balanceUseLawful true true true (some ⟨2021, 1, 1⟩) = false := by
  decide

/-! ## Art. 75 — collections -/

/-- Source: DLR 1-A/2020/M [decreto] art. 75 (vigor 1900-01-01). Revenue collected in 2020 and deposited by
31-01-2021 may be referred to 31-12-2020. -/
def mayReferTo2020 (collectionYear : Nat) (deposit : Date) : Bool :=
  collectionYear == 2020 && decide (deposit ≤ ⟨2021, 1, 31⟩)

theorem feb_deposit_not_referred : mayReferTo2020 2020 ⟨2021, 2, 1⟩ = false := by decide

/-! ## Art. 78 — DLR 30/2013/M -/

/-- Source: DLR 30/2013/M [decreto] art. 2 n.º 4 (vigor 2013-12-10). Original cut-off: contracts concluded until
31-12-2016. -/
def originalContractCutoff : Date := ⟨2016, 12, 31⟩

/-- Source: DLR 1-A/2020/M [decreto] art. 78 n.º 1 (vigor 1900-01-01). The exceptional regime is extended to
contracts concluded until 31-12-2020. -/
def inExceptionalRegime (concluded : Date) : Bool := decide (concluded ≤ ⟨2020, 12, 31⟩)

/-- Source: DLR 30/2013/M [decreto] art. 3 n.º 1 (vigor 2013-12-10). Original waiting period before release of the
guarantee: one year (also n.os 4 and 5). -/
def originalWaitYears : Nat := 1

/-- Source: DLR 1-A/2020/M [decreto] art. 78 n.º 2 e n.º 3 (vigor 1900-01-01). Waiting period (years) under DLR
30/2013/M art. 3 n.os 1, 4, 5: two years for requests made from 01-01-2020. -/
def waitYears (request : Date) : Nat :=
  if (⟨2020, 1, 1⟩ : Date) ≤ request then 2 else originalWaitYears

theorem request_date_cliff : waitYears ⟨2019, 12, 31⟩ = 1 ∧ waitYears ⟨2020, 1, 1⟩ = 2 := by decide

theorem extension_gap : inExceptionalRegime ⟨2018, 6, 1⟩ = true ∧
    decide ((⟨2018, 6, 1⟩ : Date) ≤ originalContractCutoff) = false := by decide

end Law.Acts.DLR_1_A_2020_M.P007
