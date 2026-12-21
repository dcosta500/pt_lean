import Law.Common

/-!
# DLR 32/2002/A (Azores technical and financial cooperation with local authorities), batch 007:
interest subsidies, direct-cooperation rates and the sanctions for missing school conservation works

## Articles formalized
* art. 5 (indirect cooperation): interest subsidy on the part of a municipal loan not covered by EU funding, for the
  domains of art. 4 n.º 1 a) to e), only with credit institutions that have a protocol (n.º 1); delay charges on
  PRODESA funds when the delay exceeds 90 days, under a protocol (n.º 2, 3).
* art. 10 (rates of the indirect cooperation, as a percentage of the six-month EURIBOR): 50 / 70 / 70 / 70 / 40 %.
* art. 14 (seats of juntas de freguesia): 50 % of the planned cost, capped at 250 × index 100; proportional split in a
  shared building; extra works and price revisions excluded.
* art. 15 (school buildings): eligible projects, non-cumulation, up to 75 % for calamity (n.º 2), 25 % or 50 % for
  network restructuring, or the part not covered by the EU when co-financed (n.º 3); conservation every ≤ 2 years (n.º 4).
* art. 16 (sports infrastructure): eligibility, recognition of relevance for d), PRODESA approval, non-cumulation,
  10 % of the approved cost capped by a portaria amount.
* art. 17 n.º 2 (detail plans): up to 50 % of the cost, capped at 100 × index 100.
* art. 18-A n.º 3 (exceptional aid of art. 4 n.º 3): up to 70 % of the amount invested.
* art. 34 n.º 3 (regulatory decree on the commission within 60 days of entry into force).
* art. 35 (bars on ARAAL contracts for missing periodic conservation, breach after two years, unpaid water/electricity
  bills, exception for parish seats).
* art. 39 n.º 2 (transferred competences: 70 % of the six-month EURIBOR).

## Modelling choices and readings
* Money is `Cents`, rates milli-percent; amounts are returned exactly in units of 10⁻⁵ cent (`Cents × Rate`).
* The value of "índice 100 da escala indiciária" and the portaria cap of art. 16 n.º 4 are parameters.
* "Poderá atingir" / "até" (art. 15 n.º 2, art. 17 n.º 2, art. 18-A n.º 3) is a ceiling on an amount fixed by the
  Government: encoded as a validity check of the amount fixed; art. 14 and 15 n.º 3 fix the amount, encoded as a function.
* Art. 10's interest subsidy is encoded as the subsidised share of the EURIBOR rate (`euribor × pct`, 10⁻⁵ milli-percent).
* Art. 35 n.º 1: the percentage is read as the share of the municipality's school park in which periodic conservation
  works were not carried out, as confirmed by the commission; the three alíneas are read literally ("menos de 25%",
  "menos de 75%", "mais de 75%"). Art. 35 n.º 4 excepts direct cooperation for parish seats from n.º 1 to 3.
* Art. 35 n.º 2 "decorrido o período de dois anos" is reached on the second anniversary of the last works (`Date` order).
* Art. 34 n.º 1–2 (composition and tasks of the commission) and art. 18-A n.º 1–2 (ordering and routing of applications)
  are organisational and are only cited where they condition a computable rule.

## Findings
* Art. 35 n.º 1 (depends on the reading): if the percentages of the three alíneas are the share of
  the school park where conservation is missing, a municipality whose missing share is exactly 75 %
  is under no bar at all (`exact75_no_bar`), and one with more missing conservation can be barred
  from fewer kinds of contract than one with less (`more_failure_fewer_bars`: 10 % → indirect and
  direct barred, 80 % → only collaboration barred). If the percentages of a) and b) are the share
  already conserved, and that of c) the missing one, the gradation is coherent: more missing
  conservation never means fewer bars, 75 % missing (25 % conserved) falls in b), and the defect
  disappears. `barredByConservation` encodes the first reading; no definition encodes the second.

## Notes (not findings)
* Art. 10 d) gives a rate only for "Grande reparação" of school buildings, while art. 4 n.º 1 d) (as amended, vigor
  2015-11-11) also covers construction and extension; art. 5 n.º 1 thus grants indirect cooperation for school
  construction with no rate (`indirectRate_school_construction_none`). Art. 15 offers direct cooperation for such works.
* Art. 15 n.º 3: under EU co-financing the Region covers the whole part not covered by the EU "em qualquer caso", so the
  share may exceed both 25/50 % and the 75 % ceiling for calamity of n.º 2 (`eu_share_can_exceed_calamity_ceiling`).
* Art. 39 n.º 2's 70 % equals the highest rate of art. 10 (`transferred_rate_eq_max_art10`).

## Left out
* The ordering criteria of art. 17 n.º 1 and art. 18-A n.º 1 (judgment), the content of the protocols (art. 5 n.º 3).
-/

namespace Law.Acts.DLR_32_2002_A.P007

open Law

/-! ## Domains (art. 4 n.º 1 a) to e)) -/

/-- Kind of school works under art. 4 n.º 1 d). -/
inductive SchoolWorks | construction | extension | majorRepair
  deriving DecidableEq, Repr

/-- Domains of art. 4 n.º 1 a) to e), eligible for indirect cooperation. -/
inductive Domain
  | landPlanning
  | sanitation
  | transport
  | schools (w : SchoolWorks)
  | tourismCultureSport
  deriving DecidableEq, Repr

/-! ## Art. 5 — indirect cooperation -/

/-- Facts about a municipal loan for which an interest subsidy is sought. -/
structure LoanFacts where
  domain : Domain
  /-- loan principal, cents -/
  principal : Cents
  /-- part of the investment covered by EU funding that the loan finances, cents -/
  euCovered : Cents
  /-- the credit institution has a protocol for the purpose -/
  lenderHasProtocol : Bool

/-- Source: DLR 32/2002/A [corpo] art. 5 n.º 1 (vigor 1900-01-01). Loan base on which interest is subsidised: the part
not covered by EU funding, and only with a protocol institution (domains a) to e) of art. 4 n.º 1 by construction). -/
def subsidisedPrincipal (l : LoanFacts) : Cents :=
  if l.lenderHasProtocol then max 0 (l.principal - l.euCovered) else 0

/-- Source: DLR 32/2002/A [corpo] art. 5 n.º 2 (vigor 1900-01-01). Delay charges on PRODESA funds may be covered only
when the delay exceeds 90 days and (n.º 3) a protocol between the Regional Government and the municipality exists. -/
def delayChargesEligible (delayDays : Nat) (protocol : Bool) : Bool :=
  decide (delayDays > 90) && protocol

theorem delay_90_not_enough : delayChargesEligible 90 true = false := by decide

/-! ## Art. 10 and art. 39 — rates of the interest subsidy -/

/-- Source: DLR 32/2002/A [corpo] art. 10 (vigor 1900-01-01). Percentage of the six-month EURIBOR paid by the
Region, per domain (milli-percent); `none` where art. 10 gives no rate (school construction or extension). -/
def indirectRate : Domain → Option Rate
  | .landPlanning => some 50000
  | .sanitation => some 70000
  | .transport => some 70000
  | .schools .majorRepair => some 70000
  | .schools _ => none
  | .tourismCultureSport => some 40000

/-- Source: DLR 32/2002/A [corpo] art. 10 (vigor 1900-01-01). Subsidised part of the interest rate, `euribor × pct`
(units of 10⁻⁵ milli-percent), EURIBOR taken at the date of each amortisation. -/
def subsidisedRate (d : Domain) (euribor : Rate) : Option Int :=
  (indirectRate d).map (fun p => euribor * p)

/-- Source: DLR 32/2002/A [corpo] art. 39 n.º 2 (vigor 1900-01-01). Interest subsidy for works brought into
cooperation by a transfer of competences (n.º 1): 70 % of the six-month EURIBOR. -/
def transferredRate : Rate := 70000

theorem indirectRate_school_construction_none :
    indirectRate (.schools .construction) = none ∧ indirectRate (.schools .extension) = none := by decide

theorem indirectRate_le_70 (d : Domain) (p : Rate) (h : indirectRate d = some p) : p ≤ 70000 := by
  revert h
  cases d with
  | schools w => cases w <;> simp [indirectRate] <;> intro h <;> subst h <;> decide
  | _ => simp [indirectRate] <;> intro h <;> subst h <;> decide

theorem transferred_rate_eq_max_art10 :
    indirectRate .sanitation = some transferredRate := by decide

/-- The Region never pays more than the EURIBOR itself under art. 10 (all rates ≤ 100 %). -/
theorem subsidisedRate_le_euribor (d : Domain) (e : Rate) (he : 0 ≤ e) (x : Int)
    (h : subsidisedRate d e = some x) : x ≤ e * 100000 := by
  unfold subsidisedRate at h
  cases hd : indirectRate d with
  | none => simp [hd] at h
  | some p =>
    simp [hd] at h
    have hp := indirectRate_le_70 d p hd
    subst h
    unfold Rate at *
    have : e * p ≤ e * 70000 := Int.mul_le_mul_of_nonneg_left hp he
    omega

/-! ## Art. 14 — seats of juntas de freguesia -/

/-- Facts about a parish-seat project (art. 4 n.º 1 f)). -/
structure ParishSeatFacts where
  /-- planned cost of the project, excluding extra works and price revisions, cents -/
  plannedCost : Cents
  /-- extra works and price revisions, cents (never co-financed) -/
  extraWorksAndRevisions : Cents
  /-- the seat is part of a multi-purpose building shared with other institutions -/
  sharedBuilding : Bool
  /-- the parish's proportional share of the global cost, when shared, cents -/
  parishShare : Cents

/-- Source: DLR 32/2002/A [corpo] art. 14 (vigor 1900-01-01). Direct cooperation for parish seats: 50 % of the planned
cost (the parish's proportional share in a shared building, b)), extra works and price revisions excluded (c)), capped
at 250 × index 100 (a)); result in 10⁻⁵ cent. -/
def parishSeatAmount (f : ParishSeatFacts) (index100 : Cents) : Int :=
  let base := if f.sharedBuilding then f.parishShare else f.plannedCost
  min (scaled base 50000) (250 * index100 * 100000)

/-- Extra works never change the amount (art. 14 c)). -/
theorem parishSeat_ignores_extra (f : ParishSeatFacts) (x : Cents) (i : Cents) :
    parishSeatAmount { f with extraWorksAndRevisions := x } i = parishSeatAmount f i := rfl

/-! ## Art. 15 — school buildings -/

/-- Eligible school projects of art. 15 n.º 1. -/
inductive SchoolProject
  /-- a) reconstruction or major repair after natural calamity or fire -/
  | calamity
  /-- b) construction, extension or major repair (incl. electrical/telecom/ICT works) -/
  | construction
  /-- c) sanitary facilities -/
  | sanitary
  /-- d) roofs and fences -/
  | roofsFences
  deriving DecidableEq, Repr

/-- Source: DLR 32/2002/A [corpo] art. 15 n.º 1 (vigor 1900-01-01). Direct cooperation for school buildings: the
building is municipal property and no other form of cooperation of the act is cumulated. -/
def schoolEligible (municipalProperty cumulatedOther : Bool) : Bool :=
  municipalProperty && !cumulatedOther

/-- Source: DLR 32/2002/A [corpo] art. 15 n.º 2 (vigor 1900-01-01). For a) the amount fixed by the Council of the
Regional Government is valid if it does not exceed 75 % of the global amount to invest (10⁻⁵ cent). -/
def calamityAmountValid (globalAmount : Cents) (fixedAmount : Int) : Bool :=
  decide (0 ≤ fixedAmount ∧ fixedAmount ≤ scaled globalAmount 75000)

/-- Source: DLR 32/2002/A [corpo] art. 15 n.º 3 (vigor 1900-01-01). For b) to d): 25 % of the global amount invested,
50 % when replacing school buildings under the restructuring of the school network; when co-financed by the EU, the part
not covered by the EU contribution in any case (10⁻⁵ cent). -/
def schoolAmount (globalAmount : Cents) (replacesBuildings : Bool) (euContribution : Option Cents) : Int :=
  match euContribution with
  | some eu => (globalAmount - eu) * 100000
  | none => scaled globalAmount (if replacesBuildings then 50000 else 25000)

/-- Source: DLR 32/2002/A [corpo] art. 15 n.º 4 (vigor 1900-01-01). Cooperation presupposes periodic conservation
works at intervals of no more than two years: the next works are due by the second anniversary of the last ones. -/
def conservationDue (lastWorks : Date) : Date := ⟨lastWorks.y + 2, lastWorks.m, lastWorks.d⟩

theorem eu_share_can_exceed_calamity_ceiling :
    ∃ g eu, 0 < g ∧ 0 ≤ eu ∧ schoolAmount g false (some eu) > scaled g 75000 :=
  ⟨100, 10, by decide, by decide, by decide⟩

/-! ## Art. 16 — sports infrastructure -/

/-- Sports projects of art. 16 n.º 1. -/
inductive SportsProject | syntheticTurfExisting | syntheticTurfNew | trackPoolHall | otherRelevant
  deriving DecidableEq, Repr

/-- Source: DLR 32/2002/A [corpo] art. 16 n.º 1-3 (vigor 1900-01-01). Eligibility: a listed project (d) only when the
regional member of Government for sport recognises its relevance), approved under PRODESA, not cumulated. -/
def sportsEligible (p : SportsProject) (relevanceRecognised prodesaApproved cumulatedOther : Bool) : Bool :=
  (p != .otherRelevant || relevanceRecognised) && prodesaApproved && !cumulatedOther

/-- Source: DLR 32/2002/A [corpo] art. 16 n.º 4 (vigor 1900-01-01). 10 % of the global cost approved under PRODESA,
not above the portaria amount (10⁻⁵ cent). -/
def sportsAmount (approvedCost portariaCap : Cents) : Int :=
  min (scaled approvedCost 10000) (portariaCap * 100000)

/-! ## Art. 17 and art. 18-A -/

/-- Source: DLR 32/2002/A [corpo] art. 17 n.º 2 (vigor 1900-01-01). Detail plans: the direct cooperation is valid
up to 50 % of the global cost and up to 100 × index 100 (10⁻⁵ cent). -/
def detailPlanAmountValid (globalCost index100 : Cents) (amount : Int) : Bool :=
  decide (0 ≤ amount ∧ amount ≤ scaled globalCost 50000 ∧ amount ≤ 100 * index100 * 100000)

/-- Source: DLR 32/2002/A [corpo] art. 18-A n.º 3 (vigor 1900-01-01). Exceptional aid for storms and unforeseeable
events (art. 4 n.º 3), fixed by the Council of the Regional Government after the ordering and routing of n.º 1-2:
valid up to 70 % of the global amount to invest (10⁻⁵ cent). -/
def exceptionalAidValid (globalAmount : Cents) (amount : Int) : Bool :=
  decide (0 ≤ amount ∧ amount ≤ scaled globalAmount 70000)

/-- A detail plan with a large cost is bound by the index cap, not by the 50 %. -/
theorem detailPlan_cap_binds (i : Cents) (hi : 0 < i) :
    detailPlanAmountValid (300 * i) i (scaled (300 * i) 50000) = false := by
  unfold detailPlanAmountValid scaled
  unfold Cents at *
  simp
  omega

/-! ## Art. 34 n.º 3 -/

/-- Source: DLR 32/2002/A [corpo] art. 34 n.º 3 (vigor 1900-01-01). The regulatory decree on the rules of the
monitoring commission is due within 60 days of the act's entry into force. -/
def commissionDecreeDeadline (entryIntoForce : Date) : Date := entryIntoForce.addDays 60

/-! ## Art. 35 — bars on ARAAL contracts -/

/-- How the conservation works are carried out. -/
inductive Execution | publicWorksContract | directAdministration
  deriving DecidableEq, Repr

/-- Source: DLR 32/2002/A [corpo] art. 35 n.º 2 (vigor 1900-01-01). Breach of art. 15 n.º 4: two years after the
last conservation works, the new works have not been awarded (public works contract) or actually started (direct
administration). -/
def inBreach (lastWorks today : Date) (mode : Execution) (awarded started : Bool) : Bool :=
  decide (conservationDue lastWorks ≤ today) &&
    !(match mode with
      | .publicWorksContract => awarded
      | .directAdministration => started)

/-- Kinds of ARAAL contract. -/
inductive ContractKind | indirect | direct | collaboration
  deriving DecidableEq, Repr

/-- Source: DLR 32/2002/A [corpo] art. 35 n.º 1 (vigor 1900-01-01). Literal bars for a breach of art. 15 n.º 4,
`missingShare` = share of the school park without periodic conservation as confirmed by the commission (milli-percent):
indirect below 25 %, direct below 75 %, collaboration above 75 %. -/
def barredByConservation (breach : Bool) (missingShare : Nat) : ContractKind → Bool
  | .indirect => breach && decide (missingShare < 25000)
  | .direct => breach && decide (missingShare < 75000)
  | .collaboration => breach && decide (missingShare > 75000)

/-- Source: DLR 32/2002/A [corpo] art. 35 n.º 1-4 (vigor 1900-01-01). Whether a contract may be concluded: the bars
of n.º 1, the full bar for unpaid water/electricity of 1st-cycle schools (n.º 3), except direct cooperation for parish
seats (n.º 4). -/
def contractAllowed (k : ContractKind) (parishSeat breach : Bool) (missingShare : Nat) (unpaidUtilities : Bool) : Bool :=
  (k == .direct && parishSeat) ||
    (!barredByConservation breach missingShare k && !unpaidUtilities)

/-- Number of contract kinds barred under art. 35 n.º 1. -/
def barCount (breach : Bool) (s : Nat) : Nat :=
  [ContractKind.indirect, .direct, .collaboration].countP (barredByConservation breach s ·)

/-- Finding (depends on the reading): if the percentages of art. 35 n.º 1 are the missing share, a
municipality in breach with exactly 75 % missing has no contract kind barred. If those of a) and b)
are the share already conserved, b) bars it. -/
theorem exact75_no_bar (k : ContractKind) : barredByConservation true 75000 k = false := by
  cases k <;> decide

/-- Finding (depends on the reading): if the percentages of art. 35 n.º 1 are the missing share,
more missing conservation can mean fewer bars (10 % → 2 kinds, 80 % → 1 kind). If those of a) and b)
are the share already conserved, it never does. -/
theorem more_failure_fewer_bars : barCount true 10000 = 2 ∧ barCount true 80000 = 1 := by decide

/-- Without a breach no bar applies, whatever the share. -/
theorem no_breach_no_bar (s : Nat) (k : ContractKind) : barredByConservation false s k = false := by
  cases k <;> simp [barredByConservation]

/-- Parish-seat direct cooperation survives every bar (n.º 4). -/
theorem parish_seat_always_allowed (b : Bool) (s : Nat) (u : Bool) :
    contractAllowed .direct true b s u = true := by
  simp [contractAllowed]

/-- Breach needs the two years to have elapsed. -/
theorem no_breach_before_two_years (m : Execution) (a s : Bool) :
    inBreach ⟨2020, 5, 10⟩ ⟨2022, 5, 9⟩ m a s = false := by
  cases m <;> cases a <;> cases s <;> decide

end Law.Acts.DLR_32_2002_A.P007
