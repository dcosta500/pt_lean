import Law.Common

/-!
# Varios 2007: DL 336/2007 (seats and their anchorages), DL 175/2008 (FINOVA), DL 230/2008 (transitional
rent), DL 131/2009 (postponement of acts for lawyers), DL 200/2009 (Totoloto first-prize fund), DL 317/2009
(qualified holdings in e-money institutions), DL 97/2012 (IVDP), DL 158/2014 (VAT special regime, transition),
DL 175/2014 (Lisbon metro concession: opinions), DL 84/2014 (HFAR) and DL 45/2015 (protection of federations)

## Validity
DL 91/2018 [decreto] art. 3 n.º 1 revoked the regime approved by DL 317/2009, from 2018-11-13
(art. 4). The DB still prints art. 33-G of its annex as in force. For that article this module
formalizes the text before the revocation.

## Articles formalized
* DL 336/2007 [anexo] art. 16 (seat orientation by the <10° angle of the symmetry planes; individual / double /
  row by number of places), art. 19 (reference height >= 1 m; rear H point at most 72 mm higher unless the rear
  seat is tested for that position; which tests apply under annex X, XIV and XV).
* DL 175/2008 art. 3 (100 M EUR = 100 000 units of 1 000 EUR; minimum subscription of one unit; public
  subscribers; capital change by majority of participants), art. 4 (admissible assets; liquidity only accessory;
  securities of maturity <= 12 months), art. 7 (council composition, renewable three-year mandates, at least one
  meeting per quarter, council approval of participations above 5 M EUR and of operations benefiting the
  manager), art. 9 (31 May to the IGF, 30 June to the council, 30 days to the Government after approval;
  operations outside the council's competence approved by the manager), art. 20 (approval by 15 July; sending
  within 30 days of approval).
* DL 230/2008 art. 4 (regime of Portaria 437/2001 n.º 5 kept at most until 2012).
* DL 131/2009 art. 2 (minimum postponement 2 months / 1 month in the first / second month after birth; 2 weeks /
  1 week in urgent cases; none with arguidos under CPP 201/202 measures), art. 3 (5 / 2 consecutive days after a
  death, by relationship), art. 4 (proof with the communication when possible, otherwise within 10 days).
* DL 200/2009 art. 4 (5 M EUR advance; 1 M EUR minimum first prize; repayment from 2012-01-01 at >= 0,3 % of the
  weekly fund value, until fully repaid).
* DL 317/2009 [anexo] art. 33-G (prior notice of acquisition, of increases reaching 20 / 30 / 50 % or making the
  institution a subsidiary, and of decreases below those thresholds or ceasing to be qualified / subsidiary;
  15 days to report completion; BdP answers within 30 business days after a fall below 10 %).
* DL 97/2012 art. 6 (president supplies omissions after a supplementary period of >= 5 days, if serious harm),
  art. 10 (harvest communiqué presented by 31 July), art. 14 (60 % of coimas always to the State).
* DL 158/2014 art. 5 (early registration window until 2014-12-31 for the regime applying from 2015-01-01;
  automatic coverage of those under the art. 4 n.º 2 regime on 2014-12-31).
* DL 175/2014 art. 7 (concessionaire's opinion within 25 m; tacit favourable opinion / authorisation after 30
  days; concessionaire's 30 days from complete file; dossier when there is interference).
* DL 84/2014 art. 6 (rank requirements, three-year terms, rotation among branches), art. 7 (three-year term of
  department heads), art. 8 (30 / 60 days from entry into force), art. 13 (designation within 30 days; current
  management meanwhile), art. 14 (old regulations meanwhile; cost bearers until 2014-12-31; transitional rank
  rule of n.º 4).
* DL 45/2015 art. 6 (authorisation when there is a risk of association; binding opinion within 10 days, tacitly
  granted otherwise; only issuing costs charged).

## Modelling choices and readings
* Dates are `Law.Date`; entry-into-force dates are parameters. «N dias» are calendar days (`Date.addDays`), a
  deadline is met on or before `start + N`. Months / years: local `addMonths` / `addYears` (day clamped).
  The 30 business days of DL 317/2009 art. 33-G n.º 6 are kept as a count of elapsed business days (no holiday
  calendar in the library).
* Money in cents, rates in milli-percent. Lengths in mm (DL 336/2007) and cm (DL 175/2014); angles in tenths of a
  degree.
* DL 131/2009 art. 2: «primeiro mês após o nascimento» = [birth, birth + 1 month), «segundo mês» = [birth + 1
  month, birth + 2 months). Art. 3: «Nos cinco dias consecutivos ao falecimento» = the N days after the day of
  death (death < act <= death + N). Kinship and affinity are treated alike, as the text does.
* DL 175/2008 art. 3 n.º 3 «por maioria dos seus participantes» read as a majority by head count (the text does
  not say by units).  «pelo menos uma vez por trimestre» read as calendar quarters.
* DL 97/2012 art. 10 n.º 1 d): «até 31 de julho» read as qualifying the president's presentation.
* DL 230/2008 art. 4: «no máximo até 2012» read as including the year 2012.
* DL 84/2014 art. 14 n.º 4 does not repeat the «médicos» requirement of art. 6 n.º 2; both readings are encoded
  (`keepDoctor`) and `transitional_readings_differ` shows the case where they part. «habilitado com o Curso de
  Promoção a Oficial General» is read as qualifying only CMG / coronel.

## Notes (not findings)
* DL 336/2007 art. 16 e): a forward- or rearward-aligned seat that cannot be used while the vehicle moves falls
  under none of i)-iii) (iii is defined by alignment only); `orientation` returns `none` there. Art. 16 v)
  «400 m» is obviously 400 mm (drafting / DB slip; not used by any encoded rule).
* DL 336/2007 art. 19 n.º 3 b) has no counterpart of n.º 2 b) iii) (meeting annex XV is that very test).
* DL 131/2009 art. 4 n.º 1 mentions proof of pregnancy, but art. 2 gives a right only after the birth: the
  reference is dead but harmless.
* DL 175/2008 art. 3 n.º 3 (capital change by majority of participants) and art. 7 n.º 5 b) (council deliberates
  on capital changes) are both encoded; the council includes one representative of each participant.
  Art. 9 p) speaks of the ROC's «relatório», art. 20 n.º 1 of its «certificação»; art. 9 r) and art. 20 n.º 3 name
  the same ministries in a different order.
* DL 84/2014 art. 13: nothing follows if the direction is designated after the 30 days; former holders simply stay
  in current management. Art. 14 n.º 2-3 say nothing about who pays after 2014 (`none`).
* DL 45/2015 art. 6 n.º 3: 10 days counted as calendar days by the convention above (CPA rules not applied).

## Findings
None.

## Left out
Pure definitions of DL 336/2007 art. 16 with no decidable content (a-d, i-u, x); DL 175/2008 art. 7 n.º 3
(chair after QREN), art. 9 a)-o) (task list); DL 97/2012 art. 10 n.º 1 a)-c), e)-i), n.º 2-3, art. 14 n.º 1-2
except f), n.º 3; DL 84/2014 art. 7 n.º 1-2, art. 14 n.º 5; DL 175/2014 art. 7 n.º 5.
-/

namespace Law.Acts.Varios.P2007

open Law

/-! ## Date helpers -/

/-- Add `k` calendar months, keeping the day and clamping to the month's length. -/
def addMonths (t : Date) (k : Nat) : Date :=
  let m0 := t.m - 1 + k
  let y := t.y + m0 / 12
  let m := m0 % 12 + 1
  ⟨y, m, min t.d (Date.daysInMonth y m)⟩

/-- Add `k` calendar years (same day; 29 Feb clamps to 28 Feb). -/
def addYears (t : Date) (k : Nat) : Date := addMonths t (12 * k)

/-- A tacit outcome arises once `days` have run from `start` with nothing communicated. -/
def tacitAfter (days : Nat) (start today : Date) (communicated : Bool) : Bool :=
  !communicated && decide (start.addDays days < today)

theorem no_tacit_within_period (n : Nat) (s t : Date) (c : Bool) (h : t ≤ s.addDays n) :
    tacitAfter n s t c = false := by
  unfold tacitAfter
  have : ¬ (s.addDays n < t) := by
    unfold LE.le LT.lt Date.instLE Date.instLT at *; simp at *; omega
  simp [this]

/-! ## DL 336/2007 art. 16 and 19 (seats) -/

/-- Which way a seat points along the vehicle's axis. -/
inductive Facing | forward | rearward
  deriving DecidableEq, Repr

inductive Orientation | forwardFacing | rearwardFacing | sideFacing
  deriving DecidableEq, Repr

/-- Source: DL 336/2007 [anexo] art. 16 e) (vigor 1900-01-01). Forward / rearward facing: usable while moving and
the seat's vertical symmetry plane at less than 10° to the vehicle's; side facing: alignment fitting neither.
`angleTenths` is the absolute angle between the two planes in tenths of a degree. -/
def orientation (usableWhileMoving : Bool) (facing : Facing) (angleTenths : Nat) : Option Orientation :=
  if angleTenths < 100 then
    if usableWhileMoving then
      some (match facing with | .forward => .forwardFacing | .rearward => .rearwardFacing)
    else none
  else some .sideFacing

/-- At 10° exactly the seat is side facing (the bound is strict). -/
theorem ten_degrees_is_side (u : Bool) (f : Facing) : orientation u f 100 = some .sideFacing := by
  simp [orientation]

inductive SeatKind | individual | double | row
  deriving DecidableEq, Repr

/-- Source: DL 336/2007 [anexo] art. 16 f) g) h) (vigor 1900-01-01). Kind of an interconnected seat unit by the
number of seated places side by side (unconnected neighbours count as separate units). -/
def seatKind (places : Nat) : Option SeatKind :=
  if places = 0 then none
  else if places = 1 then some .individual
  else if places = 2 then some .double
  else some .row

theorem seatKind_total (n : Nat) (h : 0 < n) : seatKind n ≠ none := by
  unfold seatKind; split <;> (try split) <;> (try split) <;> simp_all <;> omega

/-- A forward-facing seat being installed in a vehicle type. -/
structure FwdSeatInstall where
  approvedArt17 : Bool
  referenceHeightMm : Nat
  hPointMm : Int
  rearHPointMm : Option Int        -- H point of the seat immediately behind, if any
  rearTestedForPosition : Bool     -- rear seat tested and approved for that position
  deriving Repr

/-- Source: DL 336/2007 [anexo] art. 19 n.º 1 (vigor 1900-01-01). Approved under art. 17, reference height of at
least 1 m, and the seat behind no more than 72 mm higher at the H point unless it is tested and approved for that
position. -/
def installOk (s : FwdSeatInstall) : Bool :=
  s.approvedArt17 && decide (1000 ≤ s.referenceHeightMm) &&
    match s.rearHPointMm with
    | none => true
    | some r => decide (r - s.hPointMm ≤ 72) || s.rearTestedForPosition

/-- Facts deciding which tests apply to a seat. -/
structure TestFacts where
  reachableUnrestrained : Bool     -- forward-facing seats directly behind
  reachableRestrained : Bool
  rearThreePointBeltFull : Bool    -- rear seat with 3-point belt fully meeting Dir. 76/115/CEE
  meetsAnnexXV : Bool
  deriving Repr

/-- Source: DL 336/2007 [anexo] art. 19 n.º 2 (vigor 1900-01-01). Annex X: test 1 unless no unrestrained passenger
can hit the back; test 2 unless no restrained passenger can, the rear seat has a full 3-point belt, or annex XV is
met. -/
def annexXTests (f : TestFacts) : Bool × Bool :=
  (f.reachableUnrestrained,
   f.reachableRestrained && !f.rearThreePointBeltFull && !f.meetsAnnexXV)

/-- Source: DL 336/2007 [anexo] art. 19 n.º 3 (vigor 1900-01-01). Annexes XIV and XV: the annex XIV test unless no
unrestrained passenger can hit the back; the annex XV test unless no restrained passenger can or the rear seat has
a full 3-point belt. -/
def annexXIVXVTests (f : TestFacts) : Bool × Bool :=
  (f.reachableUnrestrained, f.reachableRestrained && !f.rearThreePointBeltFull)

/-- Whenever annex X test 2 applies, the annex XV test applies too (n.º 3 exempts in fewer cases). -/
theorem annexX_test2_implies_annexXV (f : TestFacts) (h : (annexXTests f).2 = true) :
    (annexXIVXVTests f).2 = true := by
  simp [annexXTests, annexXIVXVTests] at *; simp_all

/-! ## DL 175/2008 (FINOVA) -/

/-- Source: DL 175/2008 [corpo] art. 3 n.º 1 (vigor 1900-01-01). Initial capital 100 M EUR in 100 000 units. -/
def initialCapital : Cents := 100000000 * 100
/-- Source: DL 175/2008 [corpo] art. 3 n.º 1 (vigor 1900-01-01). Number of initial units. -/
def initialUnits : Nat := 100000
/-- Source: DL 175/2008 [corpo] art. 3 n.º 4 (vigor 1900-01-01). Unit value 1 000 EUR. -/
def unitValue : Cents := 1000 * 100

theorem capital_matches_units : initialCapital = (initialUnits : Int) * unitValue := by decide

/-- Source: DL 175/2008 [corpo] art. 3 n.º 2 n.º 4 (vigor 1900-01-01). A subscription is valid if made by a national
public entity devoted to supporting business modernisation / innovation, for at least one unit at 1 000 EUR. -/
def subscriptionOk (publicInnovationEntity : Bool) (units : Nat) (paid : Cents) : Bool :=
  publicInnovationEntity && decide (1 ≤ units) && decide (paid = (units : Int) * unitValue)

/-- Source: DL 175/2008 [corpo] art. 3 n.º 3 (vigor 1900-01-01). Capital increase / reduction by a majority of the
participants (head count). -/
def capitalChangeApproved (votesFor participants : Nat) : Bool := decide (2 * votesFor > participants)

/-- Asset classes of art. 4 n.º 1. -/
inductive Asset
  | equity | bonds | credits | fundUnits | fcgm | fgtc | guarantees | options | publicDebt
  | security (maturityMonths : Nat) | deposit | depositCertificate
  deriving DecidableEq, Repr

/-- Source: DL 175/2008 [corpo] art. 4 n.º 2 (vigor 1900-01-01). Liquidity: securities maturing within 12 months,
deposits in credit institutions and deposit certificates. -/
def isLiquidity : Asset → Bool
  | .security m => decide (m ≤ 12)
  | .deposit | .depositCertificate => true
  | _ => false

/-- Source: DL 175/2008 [corpo] art. 4 n.º 1 (vigor 1900-01-01). Admissible in the portfolio: classes a)-i), and
liquidity (al. j) only on an accessory basis (judgment input); credits only to companies within FINOVA's aims. -/
def admissible (a : Asset) (accessory creditWithinAims : Bool) : Bool :=
  match a with
  | .security _ | .deposit | .depositCertificate => isLiquidity a && accessory
  | .credits => creditWithinAims
  | _ => true

theorem long_security_not_admissible (acc c : Bool) : admissible (.security 13) acc c = false := by
  simp [admissible, isLiquidity]

/-- Source: DL 175/2008 [corpo] art. 7 n.º 1 (vigor 1900-01-01). Council size: PO manager (chair), one per public
participant, the manager's president, representatives of other financing PO. -/
def councilSize (participants otherPO : Nat) : Nat := 1 + participants + 1 + otherPO

/-- Source: DL 175/2008 [corpo] art. 7 n.º 2 (vigor 1900-01-01). Renewable three-year mandates, unpaid. -/
def mandateEnd (start : Date) : Date := addYears start 3

/-- Source: DL 175/2008 [corpo] art. 7 n.º 4 (vigor 1900-01-01). At least one ordinary meeting in each quarter of
year `y`. -/
def meetsQuarterly (y : Nat) (meetings : List Date) : Bool :=
  [1, 2, 3, 4].all fun q => meetings.any fun d => d.y == y && (d.m - 1) / 3 + 1 == q

inductive Approver | conselhoGeral | sociedadeGestora
  deriving DecidableEq, Repr

/-- Source: DL 175/2008 [corpo] art. 7 n.º 5 e) f) (vigor 1900-01-01). Source: DL 175/2008 [corpo] art. 9 f)
(vigor 2015-05-16). The council approves participations above 5 M EUR and operations where the manager is a
beneficiary; the manager approves the other operations within the aims. -/
def approver (amount : Cents) (managerBeneficiary : Bool) : Approver :=
  if managerBeneficiary || decide (amount > 5000000 * 100) then .conselhoGeral else .sociedadeGestora

theorem exactly_five_million_by_manager : approver (5000000 * 100) false = .sociedadeGestora := by decide
theorem above_five_million_by_council : approver (5000000 * 100 + 1) false = .conselhoGeral := by decide

/-- Source: DL 175/2008 [corpo] art. 9 p) (vigor 2015-05-16). Reports and accounts to the IGF by 31 May. -/
def igfDeadline (y : Nat) : Date := ⟨y, 5, 31⟩
/-- Source: DL 175/2008 [corpo] art. 9 q) (vigor 2015-05-16). Submission to the council by 30 June. -/
def councilSubmissionDeadline (y : Nat) : Date := ⟨y, 6, 30⟩
/-- Source: DL 175/2008 [corpo] art. 20 n.º 2 (vigor 2015-05-16). Council approval by 15 July. -/
def approvalDeadline (y : Nat) : Date := ⟨y, 7, 15⟩
/-- Source: DL 175/2008 [corpo] art. 9 r) (vigor 2015-05-16). Source: DL 175/2008 [corpo] art. 20 n.º 3 (vigor
2015-05-16). Approved accounts sent to the Government within 30 days of approval. -/
def governmentDeadline (approval : Date) : Date := approval.addDays 30

/-- The yearly steps are in order: IGF, council submission, approval. -/
theorem accounts_chain_ordered (y : Nat) :
    igfDeadline y < councilSubmissionDeadline y ∧ councilSubmissionDeadline y < approvalDeadline y := by
  constructor <;>
    (show Date.key _ < Date.key _; simp only [Date.key, igfDeadline, councilSubmissionDeadline, approvalDeadline];
     omega)

/-- Source: DL 175/2008 [corpo] art. 20 n.º 1 (vigor 2015-05-16). Submission to the council is complete only with
the IGF opinion and the ROC certification. -/
def submissionComplete (igfOpinion rocCertification : Bool) : Bool := igfOpinion && rocCertification

/-! ## DL 230/2008 art. 4 -/

/-- Source: DL 230/2008 [decreto] art. 4 (vigor 1900-01-01). A municipality under Portaria 437/2001 n.º 5 at the
entry into force keeps that regime in year `y` only up to 2012. -/
def keepsTransitionalRent (coveredAtEntry : Bool) (y : Nat) : Bool := coveredAtEntry && decide (y ≤ 2012)

/-! ## DL 131/2009 (postponement of procedural acts) -/

inductive Delay | months (n : Nat) | weeks (n : Nat)
  deriving DecidableEq, Repr

/-- Source: DL 131/2009 [corpo] art. 2 (vigor 2018-06-30). Minimum postponement for a lawyer in case of maternity /
paternity: act due in the first month after birth >= 2 months, in the second month >= 1 month; urgent cases 2 weeks
/ 1 week; no right with arguidos under the measures of CPP arts. 201-202. -/
def birthPostponement (birth act : Date) (urgent detainedArguido : Bool) : Option Delay :=
  if detainedArguido then none
  else if birth ≤ act ∧ act < addMonths birth 1 then
    some (if urgent then .weeks 2 else .months 2)
  else if addMonths birth 1 ≤ act ∧ act < addMonths birth 2 then
    some (if urgent then .weeks 1 else .months 1)
  else none

/-- The cliff at one month: born 31 Jan 2024, act on 28 Feb gets two months, on 29 Feb one month. -/
theorem birth_month_cliff :
    birthPostponement ⟨2024, 1, 31⟩ ⟨2024, 2, 28⟩ false false = some (.months 2) ∧
    birthPostponement ⟨2024, 1, 31⟩ ⟨2024, 2, 29⟩ false false = some (.months 1) := by decide

/-- Relationship to the deceased (kinship or affinity alike). -/
inductive Relation
  | spouseNotSeparated | partner | straight (degree : Nat) | collateral (degree : Nat) | other
  deriving DecidableEq, Repr

/-- Source: DL 131/2009 [corpo] art. 3 (vigor 2018-06-30). Days of the postponement window: 5 for a spouse not
separated, partner or 1st-degree straight line; 2 for other straight-line or 2nd-degree collateral relatives. -/
def deathWindowDays : Relation → Nat
  | .spouseNotSeparated => 5
  | .partner => 5
  | .straight 0 => 0
  | .straight 1 => 5
  | .straight _ => 2
  | .collateral 2 => 2
  | _ => 0

/-- Source: DL 131/2009 [corpo] art. 3 (vigor 2018-06-30). The lawyer may obtain postponement of an act falling in
the consecutive days following the death. -/
def deathPostponement (r : Relation) (death act : Date) : Bool :=
  decide (0 < deathWindowDays r) && decide (death < act) && decide (act ≤ death.addDays (deathWindowDays r))

theorem grandparent_shorter (n : Nat) :
    deathWindowDays (.straight (n + 2)) < deathWindowDays (.straight 1) := by
  simp [deathWindowDays]

theorem third_degree_collateral_none : deathWindowDays (.collateral 3) = 0 := by decide

/-- Source: DL 131/2009 [corpo] art. 4 (vigor 1900-01-01). Proof goes with the communication when possible;
otherwise within the 10 following days. -/
def proofTimely (possibleAtCommunication : Bool) (communication proof : Date) : Bool :=
  if possibleAtCommunication then decide (proof ≤ communication)
  else decide (proof ≤ communication.addDays 10)

/-! ## DL 200/2009 art. 4 (Totoloto) -/

/-- Source: DL 200/2009 [corpo] art. 4 n.º 1 (vigor 2021-09-07). Amount taken from the restructuring fund. -/
def advance : Cents := 5000000 * 100
/-- Source: DL 200/2009 [corpo] art. 4 n.º 1 (vigor 2021-09-07). Guaranteed minimum first prize 1 M EUR. -/
def minFirstPrize : Cents := 1000000 * 100

/-- Source: DL 200/2009 [corpo] art. 4 n.º 1 (vigor 2021-09-07). First prize paid: the computed prize topped up to
the guaranteed minimum. -/
def firstPrizePaid (computed : Cents) : Cents := max computed minFirstPrize

theorem first_prize_at_least_min (c : Cents) : minFirstPrize ≤ firstPrizePaid c := by
  unfold firstPrizePaid; exact Int.le_max_right _ _

/-- Source: DL 200/2009 [corpo] art. 4 n.º 3 (vigor 2021-09-07). Repayment begins on 1 January 2012. -/
def repaymentStart : Date := ⟨2012, 1, 1⟩

/-- Source: DL 200/2009 [corpo] art. 4 n.º 3 (vigor 2021-09-07). Minimum weekly repayment, exact in 10^-5 cent:
0,3 % of the weekly fund value, capped at what is still owed; nothing is due before 2012. -/
def minWeeklyRepayment (week : Date) (fundWeekly outstanding : Cents) : Int :=
  if week < repaymentStart then 0 else min (scaled fundWeekly 300) (outstanding * 100000)

/-- Source: DL 200/2009 [corpo] art. 4 n.º 3 (vigor 2021-09-07). A weekly repayment complies if it is at least the
minimum and does not exceed what is owed. -/
def repaymentOk (week : Date) (fundWeekly outstanding paid : Cents) : Bool :=
  decide (paid ≤ outstanding) && decide (minWeeklyRepayment week fundWeekly outstanding ≤ paid * 100000)

/-- Paying off the whole balance always complies once the minimum is capped. -/
theorem full_payoff_ok (w : Date) (f o : Cents) (h : 0 ≤ o) : repaymentOk w f o o = true := by
  unfold repaymentOk minWeeklyRepayment
  unfold Cents at *
  split <;> simp <;> omega

/-! ## DL 317/2009 art. 33-G (qualified holdings) -/

/-- Source: DL 317/2009 [anexo] art. 33-G n.º 2 (vigor 2012-12-08). Thresholds 20 %, 30 %, 50 %. -/
def thresholds : List Rate := [20000, 30000, 50000]

/-- Source: DL 317/2009 [anexo] art. 33-G n.º 1 n.º 2 (vigor 2012-12-08). Prior notice to the BdP: acquiring a
qualified holding, or increasing one so that capital or votes reach or pass a threshold, or the institution
becomes a subsidiary. Percentages before / after of capital and of votes. -/
def increaseNeedsNotice (wasQualified qualifiedAfter becomesSubsidiary : Bool)
    (capBefore capAfter voteBefore voteAfter : Rate) : Bool :=
  (!wasQualified && qualifiedAfter) ||
  (wasQualified && (becomesSubsidiary ||
    thresholds.any fun t => (decide (capBefore < t) && decide (t ≤ capAfter)) ||
                            (decide (voteBefore < t) && decide (t ≤ voteAfter))))

/-- Source: DL 317/2009 [anexo] art. 33-G n.º 5 (vigor 2012-12-08). Prior notice of ceasing to hold a qualified
holding, falling below a threshold of n.º 2, or the institution ceasing to be a subsidiary. -/
def decreaseNeedsNotice (wasQualified qualifiedAfter ceasesSubsidiary : Bool)
    (capBefore capAfter voteBefore voteAfter : Rate) : Bool :=
  wasQualified && (!qualifiedAfter || ceasesSubsidiary ||
    thresholds.any fun t => (decide (capAfter < t) && decide (t ≤ capBefore)) ||
                            (decide (voteAfter < t) && decide (t ≤ voteBefore)))

theorem crossing_20_needs_notice :
    increaseNeedsNotice true true false 19000 29000 0 0 = true := by decide
theorem within_band_no_notice :
    increaseNeedsNotice true true false 21000 29000 21000 29000 = false := by decide

/-- Source: DL 317/2009 [anexo] art. 33-G n.º 4 n.º 7 (vigor 2012-12-08). Completion of a notified acquisition,
increase or decrease reported within 15 days. -/
def completionDeadline (act : Date) : Date := act.addDays 15

/-- Source: DL 317/2009 [anexo] art. 33-G n.º 6 (vigor 2012-12-08). After a fall below 10 % of capital or votes,
the BdP tells the holder within 30 business days whether the holding is still qualified. -/
def bdpAnswerDue (capAfter voteAfter : Rate) (businessDaysElapsed : Nat) : Bool :=
  (decide (capAfter < 10000) || decide (voteAfter < 10000)) && decide (businessDaysElapsed ≤ 30)

/-! ## DL 97/2012 (IVDP) -/

/-- Source: DL 97/2012 [corpo] art. 6 b) (vigor 1900-01-01). The president supplies an omission of the
interprofessional council after a supplementary period of at least five days has run, if serious harm to the
RDD is recognised. -/
def presidentMaySupply (omission : Bool) (supplementaryDays : Nat) (periodElapsed seriousHarm : Bool) : Bool :=
  omission && decide (5 ≤ supplementaryDays) && periodElapsed && seriousHarm

/-- Source: DL 97/2012 [corpo] art. 10 n.º 1 d) (vigor 1900-01-01). The harvest communiqué is presented by the
president by 31 July of its year, for ratification by the council. -/
def communiqueInTime (presented : Date) : Bool := decide (presented ≤ ⟨presented.y, 7, 31⟩)

/-- Source: DL 97/2012 [corpo] art. 14 n.º 2 f) (vigor 1900-01-01). 60 % of the coima product always goes to the
State; the IVDP's percentage, fixed elsewhere, fits in the remaining 40 %. -/
def ivdpCoimaShareValid (ivdpShare : Rate) : Bool := decide (0 ≤ ivdpShare) && decide (ivdpShare + 60000 ≤ 100000)

theorem ivdp_share_at_most_40 (s : Rate) (h : ivdpCoimaShareValid s = true) : s ≤ 40000 := by
  unfold ivdpCoimaShareValid at h
  simp only [Bool.and_eq_true, decide_eq_true_eq] at h
  unfold Rate at *; omega

/-! ## DL 158/2014 art. 5 -/

/-- Source: DL 158/2014 [decreto] art. 5 n.º 1 (vigor 1900-01-01). Non-established taxable persons supplying
telecom / broadcasting / electronic services to non-taxable persons in the Community may register electronically
from the entry into force until 31 December 2014 for the regime applying from 1 January 2015. -/
def earlyRegistrationOk (nonEstablished b2cServices : Bool) (entry reg : Date) : Bool :=
  nonEstablished && b2cServices && decide (entry ≤ reg) && decide (reg ≤ ⟨2014, 12, 31⟩)

/-- Source: DL 158/2014 [decreto] art. 5 n.º 2 (vigor 1900-01-01). Those under the art. 4 n.º 2 regime on
31 December 2014 are automatically covered by the art. 3 regime. -/
def automaticallyCovered (underArt4n2On20141231 : Bool) : Bool := underArt4n2On20141231

/-! ## DL 175/2014 art. 7 (metro opinions) -/

/-- Source: DL 175/2014 [decreto] art. 7 n.º 3 (vigor 1900-01-01). Urban operations, excavations, reconstruction /
enlargement or land reshaping need the concessionaire's prior opinion if less than 25 m (2 500 cm) from its
infrastructure. -/
def concessionaireOpinionRequired (works : Bool) (distanceCm : Nat) : Bool := works && decide (distanceCm < 2500)

/-- Source: DL 175/2014 [decreto] art. 7 n.º 6 (vigor 1900-01-01). The municipal / AMTL opinions of n.º 1 and the
municipal authorisation of n.º 2 are favourable if no deliberation is communicated within 30 days of receipt. -/
def tacitFavourable (received today : Date) (communicated : Bool) : Bool := tacitAfter 30 received today communicated

/-- Source: DL 175/2014 [decreto] art. 7 n.º 7 (vigor 1900-01-01). The concessionaire gives its opinion within 30
days of receiving all elements. -/
def concessionaireDeadline (allElements : Date) : Date := allElements.addDays 30

/-- Source: DL 175/2014 [decreto] art. 7 n.º 4 (vigor 1900-01-01). With effective interference, the project must
include the description, the interaction study and the instrumentation plan. -/
def dossierComplete (interference description study plan : Bool) : Bool :=
  !interference || (description && study && plan)

/-! ## DL 84/2014 (HFAR) -/

inductive Rank
  | comodoro | brigadeiroGeneral | contraAlmirante | majorGeneral | capMarGuerra | coronel | other
  deriving DecidableEq, Repr

inductive Branch | marinha | exercito | forcaAerea
  deriving DecidableEq, Repr

structure Officer where
  military : Bool
  doctor : Bool
  rank : Rank
  cpog : Bool       -- Curso de Promoção a Oficial General
  deriving Repr

/-- Source: DL 84/2014 [corpo] art. 6 n.º 2 (vigor 1900-01-01). Director: military doctor, comodoro or
brigadeiro-general. -/
def directorEligible (o : Officer) : Bool :=
  o.military && o.doctor && (o.rank == .comodoro || o.rank == .brigadeiroGeneral)

/-- Source: DL 84/2014 [corpo] art. 6 n.º 2 (vigor 1900-01-01). Clinical director: military doctor, coronel or CMG. -/
def clinicalDirectorEligible (o : Officer) : Bool :=
  o.military && o.doctor && (o.rank == .coronel || o.rank == .capMarGuerra)

/-- Source: DL 84/2014 [corpo] art. 6 n.º 2 (vigor 1900-01-01). Subdirectors: military, coronel or CMG. -/
def subdirectorEligible (o : Officer) : Bool :=
  o.military && (o.rank == .coronel || o.rank == .capMarGuerra)

/-- Source: DL 84/2014 [corpo] art. 14 n.º 4 (vigor 1900-01-01). Until the comodoro / brigadeiro-general post is
created, the director may be a contra-almirante, major-general, or a CMG / coronel with the CPOG. `keepDoctor`
selects whether the doctor requirement of art. 6 n.º 2 still applies. -/
def directorEligibleNow (postCreated keepDoctor : Bool) (o : Officer) : Bool :=
  if postCreated then directorEligible o
  else o.military && (!keepDoctor || o.doctor) &&
    (o.rank == .contraAlmirante || o.rank == .majorGeneral ||
      ((o.rank == .capMarGuerra || o.rank == .coronel) && o.cpog))

theorem transitional_readings_differ :
    directorEligibleNow false false ⟨true, false, .contraAlmirante, false⟩ = true ∧
    directorEligibleNow false true ⟨true, false, .contraAlmirante, false⟩ = false := by decide

/-- Source: DL 84/2014 [corpo] art. 6 n.º 5 n.º 6 (vigor 1900-01-01). Direction members serve three-year terms
(comissão normal). -/
def directionTermEnd (start : Date) : Date := addYears start 3

/-- Source: DL 84/2014 [corpo] art. 6 n.º 5 n.º 6 n.º 8 (vigor 1900-01-01). Successive holders of a post are drawn
from the branches in rotation: three consecutive holders come from three different branches. -/
def rotationOk : List Branch → Bool
  | a :: b :: c :: rest => a != b && b != c && a != c && rotationOk (b :: c :: rest)
  | [a, b] => a != b
  | _ => true

theorem same_branch_twice_fails : rotationOk [.marinha, .marinha] = false := by decide

/-- Source: DL 84/2014 [corpo] art. 7 n.º 3 (vigor 1900-01-01). Department heads (possibly civilians) serve
three-year terms. -/
def deptHeadTermEnd (start : Date) : Date := addYears start 3

/-- Source: DL 84/2014 [corpo] art. 8 n.º 1 (vigor 1900-01-01). Decreto regulamentar within 30 days of entry into
force. -/
def decretoRegulamentarDeadline (entry : Date) : Date := entry.addDays 30

/-- Source: DL 84/2014 [corpo] art. 8 n.º 2 (vigor 1900-01-01). Internal regulation homologated within 60 days of
entry into force. -/
def internalRegulationDeadline (entry : Date) : Date := entry.addDays 60

inductive HolderStatus | fullMandate | currentManagement | ceased
  deriving DecidableEq, Repr

/-- Source: DL 84/2014 [corpo] art. 13 n.º 1 (vigor 1900-01-01). Former direction holders of HFAR/PL and HMR1: the
mandate ends at the entry into force; they stay in current management until the new direction is designated. -/
def formerHolderStatus (entry today : Date) (designation : Option Date) : HolderStatus :=
  if today < entry then .fullMandate
  else match designation with
    | some d => if d ≤ today then .ceased else .currentManagement
    | none => .currentManagement

/-- Source: DL 84/2014 [corpo] art. 13 n.º 1 (vigor 1900-01-01). The direction is designated within 30 days of the
entry into force. -/
def designationDeadline (entry : Date) : Date := entry.addDays 30

/-- Source: DL 84/2014 [corpo] art. 14 n.º 1 (vigor 1900-01-01). Old regulations apply until the art. 8
regulations enter into force, insofar as not contrary to the decree-law. -/
def oldRegulationApplies (newRegsInForce contrary : Bool) : Bool := !newRegsInForce && !contrary

inductive Payer | staffBranch | hfarPLBudget | marinhaAndForcaAerea | marinhaAndExercito | marinha
  deriving DecidableEq, Repr

inductive OpsUnit | hfarPLorCEIP | aeroSubaquaticCentres | umt | utita
  deriving DecidableEq, Repr

/-- Source: DL 84/2014 [corpo] art. 14 n.º 2 (vigor 1900-01-01). Until 31 Dec 2014 staff costs stay with the
staff's branch, except those already in the HFAR/PL budget. -/
def staffCostPayer (inPLBudget : Bool) (d : Date) : Option Payer :=
  if d ≤ ⟨2014, 12, 31⟩ then some (if inPLBudget then .hfarPLBudget else .staffBranch) else none

/-- Source: DL 84/2014 [corpo] art. 14 n.º 3 (vigor 1900-01-01). Until 31 Dec 2014, operation and maintenance
costs by unit. -/
def opsCostPayer (u : OpsUnit) (d : Date) : Option Payer :=
  if d ≤ ⟨2014, 12, 31⟩ then
    some (match u with
      | .hfarPLorCEIP => .hfarPLBudget
      | .aeroSubaquaticCentres => .marinhaAndForcaAerea
      | .umt => .marinhaAndExercito
      | .utita => .marinha)
  else none

/-! ## DL 45/2015 art. 6 -/

/-- Source: DL 45/2015 [corpo] art. 6 n.º 2 (vigor 1900-01-01). Promotion creating a risk of association with the
federation's exclusive activities needs its authorisation (judgment input). -/
def needsFederationAuthorisation (riskOfAssociation : Bool) : Bool := riskOfAssociation

/-- Source: DL 45/2015 [corpo] art. 6 n.º 3 (vigor 1900-01-01). The binding opinion is due within 10 days, or it is
tacitly granted. -/
def opinionTacitlyGranted (request today : Date) (issued : Bool) : Bool := tacitAfter 10 request today issued

/-- Source: DL 45/2015 [corpo] art. 6 n.º 3 (vigor 1900-01-01). The applicant pays nothing but the issuing costs. -/
def applicantCharge (issuingCosts : Cents) : Cents := issuingCosts

/-- Source: DL 45/2015 [corpo] art. 6 n.º 4 (vigor 1900-01-01). Events outside public spaces follow, with
adaptations, Lei 5/2007 art. 32 and n.º 3: same opinion rule. -/
def offPublicSpaceOpinionTacitlyGranted (request today : Date) (issued : Bool) : Bool :=
  opinionTacitlyGranted request today issued

end Law.Acts.Varios.P2007
