import Law.Common

/-!
# Varios batch 1921 — DL 57-A/2024, DL 52/2025, DR 47/2012, DR 1/2026, DRR 8/2015/M, DRR 35/2020/M,
# DRR 9/2025/M

## Articles formalized
* DL 57-A/2024 [corpo] art. 14: extraordinary travel support for teachers — eligibility (road distance
  ≥ 70 km, no home ownership in the school's concelho), the two tables (€ 150/300/450; € 165/335/500 in
  needy QZP schools), payment in 11 months (not August), 5-business-day duty to report changes.
* DL 57-A/2024 [corpo] art. 18: entry into force the day after publication (2024-09-13), support in force
  until 2027-07-31.
* DL 52/2025 [decreto] art. 14 n.º 2: nominative lists notified / published within 20 days of entry into force.
* DR 47/2012 [decreto] art. 5: size of the consultative council, which opinions are required and binding,
  approval of the council's rules by majority of members with the inspector-general's casting vote.
* DR 47/2012 [decreto] art. 11: base pay of 3rd / 4th-degree intermediate managers = 60 % / 50 % of the head's.
* DR 1/2026 [decreto] art. 8 n.os 3–5: non-delegable attributions (art. 5 a), c), d)); delegable 1st-degree
  responsibilities (e), f), g), ll)).
* DRR 8/2015/M [decreto] art. 16: DROTA organic decree within 45 days of entry into force.
* DRR 35/2020/M [decreto] arts. 4 n.os 3, 5 and 5 n.º 3: substitution chain of the regional director and
  sub-director.

## Modelling choices and readings
* Distances in metres (ℕ), so "superior a 200 km" means > 200 000 m; exactly 200 km falls in band a).
* Amounts in cents (`Cents`). "Carenciado" (n.º 3 / n.º 5, DL 51/2024 art. 3) is a Bool input.
* N.º 8 freezes the criteria at verification; n.º 9 still obliges the teacher to report facts that may end or
  reduce it. Both are kept: `reportDeadline` is the n.º 9 deadline; the effect of a report is not computed.
* Business days (n.º 9): Monday–Friday not in a `holiday` predicate supplied by the user; counting starts the
  day after the fact. The 20 / 45-day periods (DL 52/2025 art. 14, DRR 8/2015/M art. 16) are counted in
  calendar days from a supplied entry-into-force date; the articles themselves do not state the counting rule.
* DR 47/2012 art. 5 n.º 7: "maioria dos elementos que o integram" read as more than half of all members; the
  casting vote is read as deciding only an exact half (yes = members / 2), which can happen only when the
  membership is even (`casting_vote_irrelevant_if_odd`).
* DR 47/2012 art. 5 n.º 2 d): the number of union and employer confederations in the CPCS is an input.

## Findings
None.

## Notes (not findings)
* DL 57-A/2024: the needy-school amounts exceed 110 % of the general ones in every band
  (`needy_at_least_110pct`); amounts are monotone in distance with a cliff from 0 to € 150 at 70 km.
* The support ends 2027-07-31 and is never paid in August, so the end date costs no payment
  (`last_payment_july_2027`); under the current text (vigor 2025-09-20) at most 22 monthly payments remain
  (`payments_from_sep2025`).
* DR 1/2026 art. 8 n.º 4 and n.º 5 lists are disjoint (`delegation_lists_disjoint`).

## Left out (triaged)
Organic/competence articles (DL 52/2025 art. 4, DR 47/2012 art. 3, DR 1/2026 art. 6, DRR 8/2015/M arts. 10, 11,
DRR 9/2025/M arts. 13–18), map articles that only point to an annex (DL 52/2025 art. 9, DR 47/2012 art. 10,
DR 1/2026 art. 12, DRR 35/2020/M art. 7).
-/

namespace Law.Acts.Varios.P1921
open Law

/-! ## Calendar helpers -/

/-- A business day: Monday–Friday and not a holiday. -/
def isBusinessDay (holiday : Date → Bool) (t : Date) : Bool := t.weekday < 5 && !holiday t

/-- The `n`-th business day after `t` (counting starts the next day); `fuel` bounds the search. -/
def addBusinessDaysAux (holiday : Date → Bool) : Nat → Date → Nat → Date
  | 0, t, _ => t
  | _ + 1, t, 0 => t
  | fuel + 1, t, n + 1 =>
    let t' := t.addDays 1
    if isBusinessDay holiday t' then addBusinessDaysAux holiday fuel t' n
    else addBusinessDaysAux holiday fuel t' (n + 1)

def addBusinessDays (holiday : Date → Bool) (t : Date) (n : Nat) : Date :=
  addBusinessDaysAux holiday (7 * n + 400) t n

/-! ## DL 57-A/2024 — apoio extraordinário à deslocação -/

/-- Source: DL 57-A/2024 [corpo] art. 14 n.º 2 (vigor 2025-09-20). Eligibility: road distance ≥ 70 km and
not owner / co-owner of housing in the school's concelho (same test in n.º 3). -/
def eligible (distM : Nat) (ownsHomeInConcelho : Bool) : Bool :=
  decide (70000 ≤ distM) && !ownsHomeInConcelho

/-- Source: DL 57-A/2024 [corpo] art. 14 n.º 2 (vigor 2025-09-20). General monthly amounts: € 150 (70–200 km),
€ 300 (> 200–300 km), € 450 (> 300 km). -/
def generalAmount (distM : Nat) : Cents :=
  if distM < 70000 then 0
  else if distM ≤ 200000 then 15000
  else if distM ≤ 300000 then 30000
  else 45000

/-- Source: DL 57-A/2024 [corpo] art. 14 n.º 3 (vigor 2025-09-20). Needy QZP schools: € 165 / € 335 / € 500. -/
def needyAmount (distM : Nat) : Cents :=
  if distM < 70000 then 0
  else if distM ≤ 200000 then 16500
  else if distM ≤ 300000 then 33500
  else 50000

/-- Source: DL 57-A/2024 [corpo] art. 14 n.º 2 (vigor 2025-09-20). Monthly support: zero if not eligible;
otherwise the n.º 3 table for needy schools (n.º 5), else the n.º 2 table. -/
def monthlySupport (distM : Nat) (ownsHomeInConcelho needy : Bool) : Cents :=
  if eligible distM ownsHomeInConcelho then
    (if needy then needyAmount distM else generalAmount distM)
  else 0

/-- Source: DL 57-A/2024 [corpo] art. 18 n.º 1 (vigor 1900-01-01). In force the day after publication
(DR of 2024-09-13). -/
def entryIntoForce : Date := Date.addDays ⟨2024, 9, 13⟩ 1

/-- Source: DL 57-A/2024 [corpo] art. 18 n.º 2 (vigor 1900-01-01). The chapter III support is in force until
2027-07-31. -/
def supportEnd : Date := ⟨2027, 7, 31⟩

/-- Source: DL 57-A/2024 [corpo] art. 14 n.º 6 (vigor 2025-09-20). Paid with the salary in 11 months, never
in August; combined with art. 18 (from entry into force until 2027-07-31). -/
def paidInMonth (y m : Nat) : Bool :=
  m != 8 && decide (entryIntoForce ≤ ⟨y, m, Date.daysInMonth y m⟩) && decide ((⟨y, m, 1⟩ : Date) ≤ supportEnd)

/-- Source: DL 57-A/2024 [corpo] art. 14 n.º 6 (vigor 2025-09-20). Yearly amount: 11 monthly payments. -/
def yearlySupport (monthly : Cents) : Cents := 11 * monthly

/-- Source: DL 57-A/2024 [corpo] art. 14 n.º 9 (vigor 2025-09-20). Last day to report a fact that may end or
reduce the support: 5 business days after it occurs. -/
def reportDeadline (holiday : Date → Bool) (fact : Date) : Date := addBusinessDays holiday fact 5

/-- Number of paid months in a list of (year, month). -/
def countPaid (l : List (Nat × Nat)) : Nat := (l.filter (fun p => paidInMonth p.1 p.2)).length

/-- Months from (y, m) for `k` months. -/
def monthsFrom : Nat → Nat → Nat → List (Nat × Nat)
  | _, _, 0 => []
  | y, m, k + 1 => (y, m) :: (if m = 12 then monthsFrom (y + 1) 1 k else monthsFrom y (m + 1) k)

theorem below_70km_nothing (d : Nat) (o n : Bool) (h : d < 70000) : monthlySupport d o n = 0 := by
  unfold monthlySupport eligible; cases o <;> cases n <;> simp [Nat.not_le.mpr h]

theorem owner_nothing (d : Nat) (n : Bool) : monthlySupport d true n = 0 := by
  simp [monthlySupport, eligible]

/-- Needy-school amounts are at least 110 % of the general ones, at every distance. -/
theorem needy_at_least_110pct (d : Nat) : 10 * needyAmount d ≥ 11 * generalAmount d := by
  unfold needyAmount generalAmount
  split <;> (try split) <;> (try split) <;> decide

theorem general_monotone (d d' : Nat) (h : d ≤ d') : generalAmount d ≤ generalAmount d' := by
  unfold generalAmount
  repeat' split
  all_goals (first | decide | omega)

theorem needy_monotone (d d' : Nat) (h : d ≤ d') : needyAmount d ≤ needyAmount d' := by
  unfold needyAmount
  repeat' split
  all_goals (first | decide | omega)

/-- Cliff at 70 km: one metre less loses € 150 (€ 165 in needy schools). -/
theorem cliff_70km :
    monthlySupport 69999 false false = 0 ∧ monthlySupport 70000 false false = 15000 ∧
    monthlySupport 70000 false true = 16500 := by decide

theorem yearly_max (d : Nat) (o n : Bool) : yearlySupport (monthlySupport d o n) ≤ 550000 := by
  unfold yearlySupport monthlySupport needyAmount generalAmount
  repeat' split
  all_goals (first | decide | omega)

theorem entry_date : entryIntoForce = ⟨2024, 9, 14⟩ := by decide

/-- The end date falls just before the unpaid August: July 2027 is the last paid month. -/
theorem last_payment_july_2027 :
    paidInMonth 2027 7 = true ∧ paidInMonth 2027 8 = false ∧ paidInMonth 2027 9 = false := by decide

/-- From September 2025 (vigor of the current art. 14) onwards, 22 monthly payments remain. -/
theorem payments_from_sep2025 : countPaid (monthsFrom 2025 9 36) = 22 := by decide +kernel

/-- The first payment under the act falls in September 2024 (in force 2024-09-14). -/
theorem first_payment_sep_2024 : paidInMonth 2024 8 = false ∧ paidInMonth 2024 9 = true := by decide

example : reportDeadline (fun _ => false) ⟨2026, 12, 11⟩ = ⟨2026, 12, 18⟩ := by decide +kernel

/-! ## DL 52/2025 -/

/-- Source: DL 52/2025 [decreto] art. 14 n.º 2 (vigor 1900-01-01). Nominative lists must be notified and
published within 20 days of the decree's entry into force (calendar days; entry date is an input). -/
def listsDeadline (entry : Date) : Date := entry.addDays 20

/-! ## DR 47/2012 -/

/-- Source: DR 47/2012 [decreto] art. 5 n.º 2 (vigor 2026-03-01). Members: inspector-general, two
sub-inspectors-general, one director, two per union confederation and one per employer confederation (CPCS). -/
def councilSize (unionConfs employerConfs : Nat) : Nat := 1 + 2 + 1 + 2 * unionConfs + employerConfs

/-- Instruments of n.º 4 a)–g). -/
inductive Instrument | plan | budget | accounts | programmes | quality | training | other
  deriving DecidableEq, Repr

/-- Source: DR 47/2012 [decreto] art. 5 n.º 4 (vigor 2026-03-01). Opinion required on every listed instrument,
except as regards inspection activity. -/
def opinionRequired (_ : Instrument) (inspectionMatter : Bool) : Bool := !inspectionMatter

/-- Source: DR 47/2012 [decreto] art. 5 n.º 5 (vigor 2026-03-01). Opinions on a), d), e) are binding. -/
def opinionBinding : Instrument → Bool
  | .plan | .programmes | .quality => true
  | _ => false

/-- Source: DR 47/2012 [decreto] art. 5 n.º 7 (vigor 2026-03-01). Rules approved by a majority of the members,
the inspector-general having a casting vote (decisive on an exact half). -/
def rulesApproved (members yes : Nat) (presidentYes : Bool) : Bool :=
  decide (2 * yes > members) || (decide (2 * yes = members) && presidentYes)

theorem casting_vote_irrelevant_if_odd (members yes : Nat) (p : Bool) (h : members % 2 = 1) :
    rulesApproved members yes p = decide (2 * yes > members) := by
  unfold rulesApproved
  have : ¬ (2 * yes = members) := by omega
  simp [this]

/-- The ACT side (4 members) is outvoted by the social partners as soon as they number more than four. -/
theorem act_side_minority (u e : Nat) (h : 2 * u + e > 4) : 2 * 4 < councilSize u e := by
  unfold councilSize; omega

/-- Source: DR 47/2012 [decreto] art. 11 (vigor 2026-03-01). Base pay share of the head of service:
3rd degree (chefes de equipa) 60 %, 4th degree (coordenadores) 50 % (milli-percent). -/
def intermediatePayRate : Nat → Rate
  | 3 => 60000
  | 4 => 50000
  | _ => 0

/-- Source: DR 47/2012 [decreto] art. 11 (vigor 2026-03-01). Base pay, exact, in 10⁻⁵ cent. -/
def intermediatePay (headBase : Cents) (degree : Nat) : Int := scaled headBase (intermediatePayRate degree)

theorem third_above_fourth (b : Cents) (h : 0 < b) : intermediatePay b 4 < intermediatePay b 3 := by
  simp only [intermediatePay, scaled, intermediatePayRate]; unfold Cents at *; omega

/-! ## DR 1/2026 -/

/-- Source: DR 1/2026 [decreto] art. 8 n.º 4 (vigor 2026-12-01). The art. 5 a), c), d) attributions are not
delegable; others are delegable (n.º 2). -/
def delegable (letter : String) : Bool := !(["a", "c", "d"].contains letter)

/-- Source: DR 1/2026 [decreto] art. 8 n.º 5 (vigor 2026-12-01). Attributions e), f), g), ll) are the 1st-degree
director's responsibility, delegable to another management post. -/
def firstDegreeResponsibility : List String := ["e", "f", "g", "ll"]

theorem delegation_lists_disjoint : ∀ l ∈ firstDegreeResponsibility, delegable l = true := by decide

/-! ## DRR 8/2015/M -/

/-- Source: DRR 8/2015/M [decreto] art. 16 (vigor 1900-01-01). DROTA organic decree within 45 days of the
entry into force (calendar days; entry date is an input). -/
def drotaOrganicDeadline (entry : Date) : Date := entry.addDays 45

/-! ## DRR 35/2020/M -/

/-- Who exercises a post. -/
inductive Holder | director | subdirector | designatedIntermediate1 | none
  deriving DecidableEq, Repr

/-- Source: DRR 35/2020/M [decreto] art. 4 n.º 5 (vigor 1900-01-01). Substitute of the regional director:
the sub-director (n.º 3), failing whom a designated 1st-degree intermediate manager. -/
def directorSubstitute (subAvailable designatedAvailable : Bool) : Holder :=
  if subAvailable then .subdirector else if designatedAvailable then .designatedIntermediate1 else .none

/-- Source: DRR 35/2020/M [decreto] art. 5 n.º 3 (vigor 1900-01-01). Substitute of the sub-director:
a designated 1st-degree intermediate manager. -/
def subdirectorSubstitute (designatedAvailable : Bool) : Holder :=
  if designatedAvailable then .designatedIntermediate1 else .none

/-- Arts. 4 n.º 5 and 5 n.º 3 agree: with the sub-director absent, the director's substitute is the
sub-director's substitute. -/
theorem substitution_chains_agree (d : Bool) : directorSubstitute false d = subdirectorSubstitute d := by
  cases d <;> rfl

end Law.Acts.Varios.P1921
