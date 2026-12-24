import Law.Common
import Law.Prazos.Auxiliares

/-!
# DL 448/1999 (bases of the postal-service concession, CTT): term, network objectives, rent, universal-service
# costs, authorisations, fines, modification, redemption, arbitration, inventory

## Articles formalized
Base VI (term: valid until 2020-12-31), Base XV (density / minimum-offer objectives: three-year periods, the ANACOM
procedure with its 60/30/60/50 working-day deadlines and its three outcomes), Base XVI (development plan due by the end of
the 3rd quarter, covering the next three years), Base XVIII (rent: 1 % of exclusive-regime gross revenue, mandatory and
optional deductions, payment month, ICP share), Base XIX (forms of compensation, 30-day commission, routing after approval /
non-approval), Base XX (deliberations needing authorisation, tacit authorisation after 30 consecutive days, matters left to
the concessionaire), Base XXI (sub-concession: tacit authorisation after 60 consecutive days, concessionaire stays bound),
Base XXV (terminal-dues agreements communicated within 30 working days), Base XXVII (contractual fines up to 565 000 €
CPI-updated, 60/40 split), Base XXXII (90 days to agree on a revision, then arbitration), Base XXXV (redemption: public
interest, 15 years, one-year notice, takeover, indemnity = remaining years × average EBITDA of five years), Base XXXVIII
(arbitral tribunal: 20 and 10 working days, appointing authority for the third arbitrator, constitution date, six months to
decide), Base XXXIX (inventory within two years of the contract).

## Modelling choices and readings
* Money in cents (`Law.Cents`), rates in milli-percent (`Law.Rate`, 1 % = 1000). Products `Cents × Rate` are kept exact
  (units of 10⁻⁵ cent); the bases never say how to round.
* Working days ("dias úteis") are counted with a calendar predicate `isWork : Date → Bool` supplied by the user (holidays
  are outside the text); an act is on time up to the last of the `n` working days
  (`withinWorkdays`). `monFri` (Monday to Friday) is offered only as an example calendar.
* "Dias seguidos" (Bases XX, XXI) and the bare "30 dias" (Base XIX n.º 2) and "90 dias" (Base XXXII) are calendar days
  (`Date.addDays`); for Base XIX and XXXII the unit is a modelling choice. Month and year periods use `addMonths` /
  `addYears`, clamping the day to the end of the target month (modelling choice; the bases give no counting rule).
* Base XVI: "até ao 3.º trimestre de cada ano civil" is read as "by 30 September" of that year.
* Base XVIII: the rent is `1 % · revenue − deductions`, signed. N.º 2 deductions are mandatory ("serão deduzidos"),
  n.º 3 deductions optional ("podem"), so the latter enter only when a `Bool` says they are applied.
* Base XIX: whether the commission approves, whether alternative providers exist and whether the Base IV exclusives are in
  force are `Bool` inputs.
* Base XXVII: the CPI update is an index ratio `num/den` (accumulated CPI since the base value); the cap test is exact
  (`fine · den ≤ 565 000 € · num`). Gravity, damage and fault, which grade the fine below the cap, are left to judgment.
* Base XXXV: "número de anos que faltarem para o termo do prazo" is read as completed years (`yearsBetween`). The text does
  not say from which moment they are counted; we give both readings (from the notice, and from the takeover one year
  later) and show they differ (`art35_readings_differ`). The start of the concession term is an input: Base VI n.º 2,
  which would have stated it, is revoked in the DB text.

## Notes (not findings)
* Base VI: read alone, the term ended on 2020-12-31, before the DB snapshot (`art6_term_over_at_snapshot`). Whether
  another act extended it was not checked in this session.
* Base XXXV with Base VI: the takeover happens one year after the notice, so a notice after 2019-12-31 can never take
  effect before the term ends, and the indemnity on the takeover reading is then zero (`art35_late_notice_worthless`).
  Combined with the 15-year condition, redemption before the term is only possible if the term started in 2004 or earlier
  (`art35_start_after_2004_no_effective_resgate`). This follows from the 2013 amendment fixing the end date; it is a
  consequence, not an inconsistency.
* Base XV: ANACOM has 60 working days to object (n.º 5) but 50 to approve (n.º 7); the bases do not say what ANACOM's
  silence means. The longest path (objection, revision, fixing) is 150 working days (`art15_longest_path`).
* Base XIX n.os 4 and 6 overlap literally when the commission refuses, alternative providers exist and the exclusives are
  in force: n.º 4 calls for a consultation and n.º 6 for the arbitral tribunal (`art19_overlap`). We read n.º 6
  ("enquanto vigorarem os exclusivos") as the special rule.
* Base XVIII: when the deductions exceed 1 % of the revenue the rent is negative; the base does not say whether the State
  pays the difference or it is carried forward (`art18_rent_can_be_negative`).
* Base XXVII n.º 4: the 60/40 split exhausts the fine (`art27_split_exact`).

## Findings
None.

## Left out
Base XV n.os 3, 4 and 8 (factors and principles, judgment); Base XVI n.os 2 to 4 (content of the plan); Base XVIII n.º 5
percentage (fixed by despacho, a parameter); Base XIX n.º 3 (accounting); Base XXV n.os 1 and 2 (transparency principles);
Base XXVII n.os 2, 3, 5 (procedure, civil liability); Base XXXII n.º 1 (good-faith revision); Base XXXVIII n.os 6 and 7
(experts, no appeal).
-/

namespace Law.Acts.DL_448_1999.P007

open Law
open Law.Prazos (dentroDeDiasUteis porData)

def eur (n : Int) : Cents := n * 100

/-! ## Calendar helpers -/

/-- Add `k` calendar months, clamping the day to the end of the target month (modelling choice). -/
def addMonths (t : Date) (k : Nat) : Date :=
  let m0 := t.m - 1 + k
  let y := t.y + m0 / 12
  let m := m0 % 12 + 1
  ⟨y, m, min t.d (Date.daysInMonth y m)⟩

/-- Add `k` years, clamping 29 February (modelling choice). -/
def addYears (t : Date) (k : Nat) : Date :=
  ⟨t.y + k, t.m, min t.d (Date.daysInMonth (t.y + k) t.m)⟩

/-- Example calendar: Monday to Friday, no holidays. -/
def monFri (t : Date) : Bool := t.weekday < 5

/-- An act on `act` is within `n` working days counted from `start`. -/
def withinWorkdays (isWork : Date → Bool) (start act : Date) (n : Nat) : Bool :=
  decide (start ≤ act) && dentroDeDiasUteis (porData isWork) start n act

/-- A working-day period is never shorter than the same number of calendar days. -/
theorem withinWorkdays_of_calendar (isWork : Date → Bool) (a b : Date) (n : Nat) (hn : 0 < n)
    (hab : a ≤ b) (h : b.toDays ≤ a.toDays + n) : withinWorkdays isWork a b n = true := by
  have hc := List.countP_le_length (p := fun i => porData isWork (a.toDays + 1 + i))
    (l := List.range (b.toDays - 1 - a.toDays))
  rw [List.length_range] at hc
  simp only [withinWorkdays, dentroDeDiasUteis, Law.Prazos.dentroDeUteis, Law.Prazos.uteisEntre,
    hab, decide_true, Bool.true_and, decide_eq_true_eq]
  omega

/-! ## Base VI — term -/

/-- Source: DL 448/1999 [anexo] art. Base VI n.º 1 (vigor 2013-11-24). The concession contract is valid until
31 December 2020. -/
def concessionEnd : Date := ⟨2020, 12, 31⟩

/-- Source: DL 448/1999 [anexo] art. Base VI n.º 1 (vigor 2013-11-24). The contract is in force on day `t`. -/
def contractValid (t : Date) : Bool := decide (t ≤ concessionEnd)

theorem art6_term_over_at_snapshot : contractValid snapshot = false := by decide

/-! ## Base XV — density and minimum-offer objectives -/

/-- Source: DL 448/1999 [anexo] art. Base XV n.º 2 (vigor 2013-11-24). Objectives are fixed for three-year periods;
a revision before the end of a period needs exceptional circumstances. -/
def objectivesPeriodYears : Nat := 3

/-- Source: DL 448/1999 [anexo] art. Base XV n.º 2 (vigor 2013-11-24). Objectives fixed for the period starting in
year `p` may be revised in year `y` before the period ends only for exceptional circumstances. -/
def earlyRevisionAllowed (p y : Nat) (exceptional : Bool) : Bool :=
  decide (p ≤ y) && decide (y < p + objectivesPeriodYears) && exceptional

/-- Source: DL 448/1999 [anexo] art. Base XV n.º 5 (vigor 2013-11-24). ANACOM notifies its objection within 60 working
days of the concessionaire's communication. -/
def anacomObjectionWd : Nat := 60
/-- Source: DL 448/1999 [anexo] art. Base XV n.º 5 (vigor 2013-11-24). The concessionaire revises within 30 working
days (of ANACOM's notification). -/
def revisionWd : Nat := 30
/-- Source: DL 448/1999 [anexo] art. Base XV n.º 6 (vigor 2013-11-24). If the revision is still inadequate ANACOM,
after hearing users and the concessionaire, fixes the objectives within 60 working days. -/
def anacomFixingWd : Nat := 60
/-- Source: DL 448/1999 [anexo] art. Base XV n.º 7 (vigor 2013-11-24). If adequate (initial or revised), ANACOM,
after hearing users, approves within 50 working days. -/
def anacomApprovalWd : Nat := 50

inductive ObjOutcome | approvedInitial | approvedRevised | fixedByAnacom
  deriving DecidableEq, Repr

/-- Source: DL 448/1999 [anexo] art. Base XV n.os 5 a 7 (vigor 2013-11-24). Outcome of the procedure, from ANACOM's
assessment of the initial and of the revised proposal. -/
def objOutcome (initialAdequate revisedAdequate : Bool) : ObjOutcome :=
  if initialAdequate then .approvedInitial
  else if revisedAdequate then .approvedRevised
  else .fixedByAnacom

/-- Source: DL 448/1999 [anexo] art. Base XV n.os 5 a 7 (vigor 2013-11-24). Maximum length in working days of each
path (sum of the stage deadlines). -/
def objMaxWd : ObjOutcome → Nat
  | .approvedInitial => anacomApprovalWd
  | .approvedRevised => anacomObjectionWd + revisionWd + anacomApprovalWd
  | .fixedByAnacom => anacomObjectionWd + revisionWd + anacomFixingWd

theorem art15_longest_path (o : ObjOutcome) : objMaxWd o ≤ 150 ∧ objMaxWd .fixedByAnacom = 150 := by
  cases o <;> decide

/-- The objection window is longer than the approval window. -/
theorem art15_objection_window_exceeds_approval : anacomApprovalWd < anacomObjectionWd := by decide

/-! ## Base XVI — development plan -/

/-- Source: DL 448/1999 [anexo] art. Base XVI n.º 1 (vigor 1900-01-01). The plan of year `y` is due by the end of
the 3rd quarter (30 September). -/
def planDeadline (y : Nat) : Date := ⟨y, 9, 30⟩

/-- Source: DL 448/1999 [anexo] art. Base XVI n.º 1 (vigor 1900-01-01). The plan drawn up in year `y` covers the three
following years. -/
def planYears (y : Nat) : List Nat := [y + 1, y + 2, y + 3]

/-- Source: DL 448/1999 [anexo] art. Base XVI n.º 1 (vigor 1900-01-01). The plan of year `y` delivered on `d` is on
time. -/
def planOnTime (y : Nat) (d : Date) : Bool := decide (d.y = y) && decide (d ≤ planDeadline y)

/-! ## Base XVIII — rent -/

/-- Source: DL 448/1999 [anexo] art. Base XVIII n.º 1 (vigor 1900-01-01). Rent rate: 1 % of the gross operating
revenue of the services provided under exclusive regime. -/
def rentRate : Rate := 1000

/-- Source: DL 448/1999 [anexo] art. Base XVIII n.os 1 a 3 (vigor 1900-01-01). Annual rent, in 10⁻⁵ cent: 1 % of
exclusive revenue, minus the universal-service negative margins (mandatory, n.º 2) and, if applied, the exemptions,
reductions and State debts (optional, n.º 3). -/
def rentScaled (exclusiveRevenue usoNegativeMargin optionalDeductions : Cents) (applyOptional : Bool) : Int :=
  scaled exclusiveRevenue rentRate
    - (usoNegativeMargin + (if applyOptional then optionalDeductions else 0)) * 100000

/-- Source: DL 448/1999 [anexo] art. Base XVIII n.º 4 (vigor 1900-01-01). The rent is paid in the month after the
approval of the previous year's accounts; returns (year, month). -/
def rentPaymentMonth (accountsApproved : Date) : Nat × Nat :=
  if accountsApproved.m = 12 then (accountsApproved.y + 1, 1) else (accountsApproved.y, accountsApproved.m + 1)

/-- Source: DL 448/1999 [anexo] art. Base XVIII n.º 5 (vigor 1900-01-01). Share of the rent handed to ICP, at the
percentage `p` fixed by joint despacho (a parameter), in 10⁻¹⁰ cent. -/
def icpShare (rent : Int) (p : Rate) : Int := rent * p

theorem art18_rent_can_be_negative :
    rentScaled (eur 1000000) (eur 20000) 0 false < 0 := by decide

/-- Mandatory deductions reduce the rent euro for euro; the rent is never above 1 % of the revenue when deductions
are non-negative. -/
theorem art18_rent_le_gross (r u o : Cents) (b : Bool) (hu : 0 ≤ u) (ho : 0 ≤ o) :
    rentScaled r u o b ≤ scaled r rentRate := by
  unfold rentScaled scaled rentRate; unfold Cents at *; cases b <;> simp <;> omega

/-! ## Base XIX — universal-service costs -/

inductive CompForm | fund | rentDeduction | tariffs
  deriving DecidableEq, Repr

/-- Source: DL 448/1999 [anexo] art. Base XIX n.º 1 (vigor 2006-06-10). Approved unreasonable costs are compensated by
the fund, by deduction from the rent or through tariffs, alternatively or cumulatively: any non-empty combination. -/
def validCompensation (forms : List CompForm) : Bool := !forms.isEmpty

/-- Source: DL 448/1999 [anexo] art. Base XIX n.º 2 (vigor 2006-06-10). The cost demonstration is delivered with the
development plan, and the commission must decide within 30 days (calendar days, modelling choice). -/
def commissionDeadline (submitted : Date) : Date := submitted.addDays 30

inductive UsoRoute | compensateConcessionaire | consultProviders | arbitralTribunal
  deriving DecidableEq, Repr

/-- Source: DL 448/1999 [anexo] art. Base XIX n.os 4 a 6 (vigor 2006-06-10). Routes that literally apply: approval leads
to compensation (n.º 1); refusal leads to a consultation of providers (n.º 4); refusal with no alternative provider or
while the Base IV exclusives are in force leads to the arbitral tribunal (n.º 6). -/
def usoRoutes (approved alternativesExist exclusivesInForce : Bool) : List UsoRoute :=
  if approved then [.compensateConcessionaire]
  else (if alternativesExist then [.consultProviders] else [])
    ++ (if !alternativesExist || exclusivesInForce then [.arbitralTribunal] else [])

/-- Source: DL 448/1999 [anexo] art. Base XIX n.os 4 a 6 (vigor 2006-06-10). Route chosen when n.º 6 is read as the
special rule over n.º 4. -/
def usoRoute (approved alternativesExist exclusivesInForce : Bool) : UsoRoute :=
  if approved then .compensateConcessionaire
  else if !alternativesExist || exclusivesInForce then .arbitralTribunal
  else .consultProviders

/-- N.os 4 and 6 both apply when the commission refuses, alternatives exist and the exclusives are in force. -/
theorem art19_overlap : usoRoutes false true true = [.consultProviders, .arbitralTribunal] := by decide

/-- Every case has at least one route, so no gap. -/
theorem art19_no_gap (a b c : Bool) : usoRoutes a b c ≠ [] := by
  cases a <;> cases b <;> cases c <;> decide

/-- The special-rule reading always picks a route the text gives. -/
theorem art19_choice_sound (a b c : Bool) : usoRoute a b c ∈ usoRoutes a b c := by
  cases a <;> cases b <;> cases c <;> decide

/-! ## Bases XX and XXI — authorisations -/

inductive Deliberation
  | changeObject | transformMergeSplitDissolve | capitalReduction | suspendOrCeaseService | sellServiceSubsidiary
  | openOrCloseEstablishment | changeOpeningHours | other
  deriving DecidableEq, Repr

/-- Source: DL 448/1999 [anexo] art. Base XX n.os 1 e 3 (vigor 2013-11-24). Deliberations needing the grantor's
authorisation (n.º 1 a) to e)); creating or closing establishments and their hours are for the concessionaire (n.º 3). -/
def needsAuthorisation : Deliberation → Bool
  | .changeObject | .transformMergeSplitDissolve | .capitalReduction | .suspendOrCeaseService
  | .sellServiceSubsidiary => true
  | _ => false

/-- Tacit authorisation after `days` consecutive days from the request, unless refused within them. `refusal` is the
date of an express refusal, if any. Authorised on day `t`? -/
def tacitAuthorised (days : Nat) (request : Date) (refusal : Option Date) (t : Date) : Bool :=
  let end_ := request.addDays days
  match refusal with
  | some r => if r ≤ end_ then false else decide (end_ < t)
  | none => decide (end_ < t)

/-- Source: DL 448/1999 [anexo] art. Base XX n.º 2 (vigor 2013-11-24). Authorisation of a n.º 1 deliberation is tacit
if not refused within 30 consecutive days of the request. -/
def deliberationAuthorised (request : Date) (refusal : Option Date) (t : Date) : Bool :=
  tacitAuthorised 30 request refusal t

/-- Source: DL 448/1999 [anexo] art. Base XXI n.os 1 e 2 (vigor 2006-06-10). Sub-concession needs prior authorisation,
tacit if not refused within 60 consecutive days of the request. -/
def subconcessionAuthorised (request : Date) (refusal : Option Date) (t : Date) : Bool :=
  tacitAuthorised 60 request refusal t

/-- Source: DL 448/1999 [anexo] art. Base XXI n.º 3 (vigor 2006-06-10). Party bound by the concession obligations for a
sub-conceded service: the concessionaire, whether or not there is a sub-concessionaire. -/
def boundParty (_subconceded : Bool) : String := "concessionaire"

/-- A refusal within the window always blocks, whatever the day considered. -/
theorem art20_timely_refusal_blocks (days : Nat) (req r t : Date) (h : r ≤ req.addDays days) :
    tacitAuthorised days req (some r) t = false := by
  simp [tacitAuthorised, h]

/-! ## Base XXV — terminal dues -/

/-- Source: DL 448/1999 [anexo] art. Base XXV n.º 3 (vigor 2013-11-24). Terminal-dues agreements are communicated to
ANACOM within 30 working days of their conclusion. -/
def terminalDuesOnTime (isWork : Date → Bool) (concluded communicated : Date) : Bool :=
  withinWorkdays isWork concluded communicated 30

/-! ## Base XXVII — contractual fines -/

/-- Source: DL 448/1999 [anexo] art. Base XXVII n.º 1 (vigor 2013-11-24). Base ceiling of contractual fines,
565 000 €, updated yearly by the CPI. -/
def fineCapBase : Cents := eur 565000

/-- Source: DL 448/1999 [anexo] art. Base XXVII n.º 1 (vigor 2013-11-24). A fine is within the CPI-updated cap, the
accumulated index ratio being `num/den` (`den > 0`). -/
def fineWithinCap (fine : Cents) (num den : Nat) : Bool :=
  decide (0 ≤ fine) && decide (fine * den ≤ fineCapBase * num)

/-- Source: DL 448/1999 [anexo] art. Base XXVII n.º 4 (vigor 2013-11-24). 60 % of the fine to the State, in
10⁻⁵ cent. -/
def fineStateShare (fine : Cents) : Int := scaled fine 60000
/-- Source: DL 448/1999 [anexo] art. Base XXVII n.º 4 (vigor 2013-11-24). 40 % of the fine to ICP-ANACOM, in
10⁻⁵ cent. -/
def fineAnacomShare (fine : Cents) : Int := scaled fine 40000

theorem art27_split_exact (f : Cents) : fineStateShare f + fineAnacomShare f = f * 100000 := by
  unfold fineStateShare fineAnacomShare scaled; omega

/-- With no inflation (ratio 1) the cap is exactly 565 000 €. -/
theorem art27_cap_no_inflation (f : Cents) : fineWithinCap f 1 1 = true ↔ 0 ≤ f ∧ f ≤ 56500000 := by
  simp [fineWithinCap, fineCapBase, eur]

/-! ## Base XXXII — modification -/

/-- Source: DL 448/1999 [anexo] art. Base XXXII n.º 2 (vigor 1900-01-01). Without agreement within 90 days of the
communication of the change of circumstances, either party may go to the arbitral tribunal. -/
def revisionArbitrationOpen (communicated today : Date) (agreed : Bool) : Bool :=
  !agreed && decide (communicated.addDays 90 < today)

/-! ## Base XXXV — redemption -/

/-- Completed years from `a` to `b` (0 if `b` is before `a`). -/
def yearsBetween (a b : Date) : Nat :=
  if b.key < a.key then 0
  else (b.y - a.y) - (if b.m * 100 + b.d < a.m * 100 + a.d then 1 else 0)

/-- Source: DL 448/1999 [anexo] art. Base XXXV n.º 1 (vigor 2013-11-24). Redemption is allowed by notice on `notice`
if public interest justifies it and at least 15 years have passed since the start `start` of the term. -/
def resgateAllowed (publicInterest : Bool) (start notice : Date) : Bool :=
  publicInterest && decide (addYears start 15 ≤ notice)

/-- Source: DL 448/1999 [anexo] art. Base XXXV n.os 1 e 2 (vigor 2013-11-24). The grantor takes over one year after the
notice (minimum notice of one year). -/
def takeover (notice : Date) : Date := addYears notice 1

/-- Source: DL 448/1999 [anexo] art. Base XXXV n.º 2 (vigor 2013-11-24). Obligations taken over by the grantor: those
contracted before the notice, and later ones only if previously authorised. -/
def obligationTransferred (contracted notice : Date) (authorised : Bool) : Bool :=
  decide (contracted < notice) || authorised

/-- Source: DL 448/1999 [anexo] art. Base XXXV n.º 3 (vigor 2013-11-24). Indemnity × 5 (exact): remaining years times
the sum of the EBITDA of the five years before the notice (so indemnity = years × average). `from_` is the moment from
which remaining years are counted (reading). -/
def indemnityTimes5 (from_ : Date) (ebitda5 : Int) : Int := (yearsBetween from_ concessionEnd : Int) * ebitda5

/-- Reading A: remaining years counted from the notice. -/
def indemnityA5 (notice : Date) (ebitda5 : Int) : Int := indemnityTimes5 notice ebitda5
/-- Reading B: remaining years counted from the takeover. -/
def indemnityB5 (notice : Date) (ebitda5 : Int) : Int := indemnityTimes5 (takeover notice) ebitda5

theorem art35_readings_differ :
    yearsBetween ⟨2015, 6, 30⟩ concessionEnd = 5 ∧ yearsBetween (takeover ⟨2015, 6, 30⟩) concessionEnd = 4 := by
  decide

private theorem dim_le_31 (y m : Nat) : Date.daysInMonth y m ≤ 31 := by
  unfold Date.daysInMonth; split <;> (try split) <;> omega

private theorem valid_bounds (t : Date) (h : t.valid = true) : t.m ≤ 12 ∧ t.d ≤ 31 := by
  simp [Date.valid] at h
  exact ⟨h.1.1.2, Nat.le_trans h.2 (dim_le_31 _ _)⟩

/-- A notice given after 2019-12-31 takes effect after the term ends: nothing remains on the takeover reading. -/
theorem art35_late_notice_worthless (n : Date) (hv : n.valid = true) (h : (⟨2019, 12, 31⟩ : Date) < n) :
    concessionEnd < takeover n ∧ yearsBetween (takeover n) concessionEnd = 0 := by
  have hb := valid_bounds n hv
  have hk : 20191231 < n.y * 10000 + n.m * 100 + n.d := h
  have hy : 2020 ≤ n.y := by omega
  have hk2 : concessionEnd.key < (takeover n).key := by
    simp only [Date.key, concessionEnd, takeover, addYears]; omega
  exact ⟨hk2, by simp [yearsBetween, hk2]⟩

/-- If the term started in 2005 or later, any allowed redemption takes effect only after the term has ended. -/
theorem art35_start_after_2004_no_effective_resgate (s n : Date) (pi : Bool)
    (hs : 2005 ≤ s.y) (hv : n.valid = true) (h : resgateAllowed pi s n = true) :
    concessionEnd < takeover n := by
  have hb := valid_bounds n hv
  simp [resgateAllowed] at h
  have h2 : (addYears s 15).key ≤ n.key := h.2
  simp only [Date.key, addYears] at h2
  show concessionEnd.key < (takeover n).key
  simp only [Date.key, concessionEnd, takeover, addYears]
  have : 2020 ≤ n.y := by omega
  omega

/-! ## Base XXXVIII — arbitral tribunal -/

/-- Source: DL 448/1999 [anexo] art. Base XXXVIII n.º 2 (vigor 2013-11-24). The respondent appoints its arbitrator and
files its defence within 20 working days of receiving the request. -/
def respondentOnTime (isWork : Date → Bool) (received answered : Date) : Bool :=
  withinWorkdays isWork received answered 20

/-- Source: DL 448/1999 [anexo] art. Base XXXVIII n.º 3 (vigor 2013-11-24). The two arbitrators appoint the third within
10 working days of the respondent's appointment. -/
def thirdArbitratorOnTime (isWork : Date → Bool) (respondentAppointed thirdAppointed : Date) : Bool :=
  withinWorkdays isWork respondentAppointed thirdAppointed 10

/-- From Friday, 9 January 2026, each period ends on a Friday, and Saturday is late. -/
example :
    [⟨2026, 2, 20⟩, ⟨2026, 2, 21⟩].map (terminalDuesOnTime monFri ⟨2026, 1, 9⟩) = [true, false] ∧
    [⟨2026, 2, 6⟩, ⟨2026, 2, 7⟩].map (respondentOnTime monFri ⟨2026, 1, 9⟩) = [true, false] ∧
    [⟨2026, 1, 23⟩, ⟨2026, 1, 24⟩].map (thirdArbitratorOnTime monFri ⟨2026, 1, 9⟩) =
      [true, false] := by decide +kernel

inductive Appointer | partyArbitrators | presidentRelacaoLisboa
  deriving DecidableEq, Repr

/-- Source: DL 448/1999 [anexo] art. Base XXXVIII n.os 1 e 4 (vigor 2013-11-24). Who chooses the third arbitrator: the
party arbitrators by agreement, otherwise the president of the Tribunal da Relação de Lisboa on a party's request. -/
def thirdAppointer (arbitratorsAgree : Bool) : Appointer :=
  if arbitratorsAgree then .partyArbitrators else .presidentRelacaoLisboa

/-- Source: DL 448/1999 [anexo] art. Base XXXVIII n.º 5 (vigor 2013-11-24). The tribunal is constituted when the third
arbitrator has accepted and communicated it to both parties (the later communication). -/
def constitutionDate (commToA commToB : Date) : Date := if commToA ≤ commToB then commToB else commToA

/-- Source: DL 448/1999 [anexo] art. Base XXXVIII n.º 8 (vigor 2013-11-24). The award is due within six months of the
constitution date. -/
def awardDeadline (constituted : Date) : Date := addMonths constituted 6

/-! ## Base XXXIX — inventory -/

/-- Source: DL 448/1999 [anexo] art. Base XXXIX (vigor 1900-01-01). The inventory of the assets of the concession is
presented to ICP within two years of the conclusion of the contract. -/
def inventoryDeadline (contractConcluded : Date) : Date := addYears contractConcluded 2

def inventoryOnTime (contractConcluded presented : Date) : Bool :=
  decide (presented ≤ inventoryDeadline contractConcluded)

end Law.Acts.DL_448_1999.P007
