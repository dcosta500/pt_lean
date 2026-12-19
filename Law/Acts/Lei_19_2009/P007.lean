import Law.Common

/-!
# Lei 19/2009 (worker participation in cross-border mergers), selected articles

## Articles formalized
* 3: when the special (negotiated / standard-rules) regime replaces the national participation regime
  (n.º 2 a) > 500 average workers over six months and a participation regime; b) lower participation level
  or no equal rights for workers abroad; n.º 3 level measured as the proportion of worker representatives).
* 5: composition of the grupo especial de negociação (GEN): one seat per 10 % of the workforce per Member
  State, at least one seat for a State below 10 %, supplementary seats capped at 20 % of the n.º 1 seats and
  filled by decreasing workforce.
* 8: one member one vote; double absolute majority (members and workers represented); reinforced 2/3 + 2/3 +
  two-States majority for a reduction of participation where participation covers >= 25 % of workers;
  definition of reduction (n.º 4); equal split of represented workers (n.ºs 6-7).
* 9: negotiation period of six months from the communication, extendable by agreement up to six more.
* 13: 2/3 + 2/3 + two-States majority to not open / terminate negotiations.
* 14: standard rules: worker seats equal to the highest proportion in any participating company; one-third
  cap after negotiation (unless agreed otherwise); cases of application (n.º 3 a)-c), 1/3 coverage); choice of
  modality, default the one covering most workers.
* 21: designation of national GEN members (alíneas a)-e) of n.º 3, 2/3 and 5 % union thresholds, n.ºs 4-5),
  election (n.º 6: 100 or 10 % signatures; triggered by no designation or a request of 1/3 of workers),
  part-time workers counted in full (n.º 9).
* 24: three-year window for subsequent mergers.
* 31: entry into force 30 days after publication (publication date 2009-05-12 from the DB header).

## Modelling choices and readings
* Proportions are pairs `(num, den)` compared by cross-multiplication; counts are `Nat`.
* 3 n.º 2: the alíneas a) and b) are listed with no connector. `specialRegimeDisj` (either suffices) and
  `specialRegimeConj` (both needed) are both given; `art3_readings_differ` shows they differ. Note only.
* 5 n.ºs 1-2: "um representante por cada 10 %" is read literally as `⌊10·n/N⌋` seats, with n.º 2 giving one
  seat to a State below 10 % (`seatsFloor`). The alternative "10 % or fraction" reading is `seatsCeil`.
  `art5_readings_differ` (15 %: 1 vs 2 seats) and `art5_floor_cliff` (1 % and 19 % both get one seat).
  Under `seatsCeil` n.º 2 is redundant (`art5_ceil_n2_redundant`).
* 5 n.º 4: the 20 % cap is computed on "o número de membros resultante da aplicação do disposto no n.º 1".
  Under the floor reading this base excludes the n.º 2 seats, so with eleven States of about 9 % each the base
  is 0 and no supplementary seat is allowed (`art5_floor_base_zero`); under the ceiling reading the base is the
  whole GEN. We give both bases (`baseN1`, `baseAll`). Note, not a finding (depends on the contested seat reading).
* 5 n.º 3: how many supplementary members are "necessários" depends on who already sits; it is an input.
  n.º 5 selection: a candidate is seated iff fewer than `cap` candidates employ strictly more workers; ties at
  the cut-off are not resolved by the text (note).
* 8 n.º 2: "maioria absoluta dos votos que correspondam a membros que representem a maioria absoluta dos
  trabalhadores" is read as: yes votes > half the members AND yes voters represent > half the workers.
  "Dois terços" is read as `≥ 2/3` (cross-multiplied).
* 9: months are added with end-of-month clamping (`addMonths`); the statute does not state a counting rule.
* 14 n.º 1: the number of worker seats "igual à mais elevada das proporções" is rounded up (`ceilDiv`) since the
  statute does not say how to round a fractional seat; `art14_cap_bites_iff` shows the n.º 2 one-third cap
  overrides n.º 1 exactly when the highest proportion exceeds 1/3 (an express exception, not a conflict).
* 14 n.º 5: a tie between modalities covering the same number of workers is not resolved (note).
* 21 n.º 6: "pelo menos, 100 ou 10 %" is read as either threshold sufficing: `art21_candidacy_iff_min`.
* 24: "por um período de três anos subsequente" is read as mergers on dates strictly before the third
  anniversary (Feb 29 clamped to Feb 28).
* 31: "30 dias após a sua publicação" read as publication date + 30 days.

## Findings
None.

## Left out
* 5 n.º 7 / 8 n.ºs 8-10 / 21 n.ºs 1-2, 7-8: reference dates, minutes, experts, information, election procedure
  (reference to the Código do Trabalho), indication of represented workers: no decidable rule.
* 14 n.º 6: duty of mutual information.
-/

namespace Law.Acts.Lei_19_2009.P007

open Law

/-! ## Art. 3 -/

/-- A participation level: proportion `num/den` of worker representatives in the relevant organ. -/
structure Level where
  num : Nat
  den : Nat
  deriving Repr, DecidableEq

/-- `a < b` as proportions (dens assumed positive). -/
def Level.lt (a b : Level) : Bool := a.num * b.den < b.num * a.den

/-- Inputs about a participating company for art. 3 n.º 2 a). -/
structure Company where
  avgWorkers6m : Nat        -- average workers in the six months before publication of the draft terms
  hasParticipation : Bool   -- managed under a worker-participation regime
  level : Level             -- art. 3 n.º 3 proportion
  deriving Repr

/-- Source: Lei 19/2009 [corpo] art. 3 n.º 2 a) (vigor 1900-01-01). Some company with > 500 average workers
over six months and a participation regime. -/
def condA (cs : List Company) : Bool :=
  cs.any (fun c => decide (c.avgWorkers6m > 500) && c.hasParticipation)

/-- Source: Lei 19/2009 [corpo] art. 3 n.º 2 b), n.º 3 (vigor 1900-01-01). National regime gives a lower level
(proportion of worker representatives) than some participating company, or not the same rights abroad. -/
def condB (national : Level) (equalRightsAbroad : Bool) (cs : List Company) : Bool :=
  cs.any (fun c => national.lt c.level) || !equalRightsAbroad

/-- Source: Lei 19/2009 [corpo] art. 3 n.ºs 1-2 (vigor 1900-01-01). Special regime applies (disjunctive reading). -/
def specialRegimeDisj (seatInPT : Bool) (national : Level) (eqAbroad : Bool) (cs : List Company) : Bool :=
  seatInPT && (condA cs || condB national eqAbroad cs)

/-- Source: Lei 19/2009 [corpo] art. 3 n.ºs 1-2 (vigor 1900-01-01). Special regime applies (conjunctive reading). -/
def specialRegimeConj (seatInPT : Bool) (national : Level) (eqAbroad : Bool) (cs : List Company) : Bool :=
  seatInPT && (condA cs && condB national eqAbroad cs)

/-- The two readings of the unconnected alíneas differ: a 600-worker company with participation, national
regime equal to it and with equal rights abroad. -/
theorem art3_readings_differ :
    let cs := [⟨600, true, ⟨1, 3⟩⟩, ⟨100, false, ⟨0, 1⟩⟩]
    specialRegimeDisj true ⟨1, 3⟩ true cs = true ∧ specialRegimeConj true ⟨1, 3⟩ true cs = false := by
  decide

/-- 500 average workers exactly is not enough ("superior a 500"). -/
theorem art3_500_not_enough : condA [⟨500, true, ⟨1, 2⟩⟩] = false := by decide

/-! ## Art. 5 -/

/-- Source: Lei 19/2009 [corpo] art. 5 n.ºs 1-2 (vigor 1900-01-01). Seats of a State with `n` of `N` workers:
one per full 10 % (literal reading), at least one if the State is below 10 % and has workers. -/
def seatsFloor (N n : Nat) : Nat :=
  if n = 0 then 0 else max 1 (10 * n / N)

/-- Source: Lei 19/2009 [corpo] art. 5 n.º 1 (vigor 1900-01-01). n.º 1 seats alone, literal reading. -/
def seatsN1Floor (N n : Nat) : Nat := 10 * n / N

/-- Alternative reading of art. 5 n.º 1: one seat per 10 % or fraction thereof. -/
def seatsCeil (N n : Nat) : Nat := (10 * n + N - 1) / N

theorem art5_readings_differ : seatsFloor 100 15 = 1 ∧ seatsCeil 100 15 = 2 := by decide

/-- Under the literal reading a State with 1 % and one with 19 % get the same single seat. -/
theorem art5_floor_cliff : seatsFloor 100 1 = 1 ∧ seatsFloor 100 19 = 1 ∧ seatsFloor 100 20 = 2 := by decide

/-- Under the ceiling reading n.º 2 adds nothing: any State with workers already has a seat. -/
theorem art5_ceil_n2_redundant (N n : Nat) (hn : 0 < n) (hN : n ≤ N) : 1 ≤ seatsCeil N n := by
  unfold seatsCeil
  have hN0 : 0 < N := by omega
  exact (Nat.le_div_iff_mul_le hN0).2 (by omega)

/-- Source: Lei 19/2009 [corpo] art. 5 n.ºs 1, 4 (vigor 1900-01-01). Base for the 20 % cap: n.º 1 seats only. -/
def baseN1 (states : List Nat) : Nat :=
  let N := states.foldl (· + ·) 0
  (states.map (seatsN1Floor N)).foldl (· + ·) 0

/-- Alternative base: all seats from n.ºs 1-2. -/
def baseAll (states : List Nat) : Nat :=
  let N := states.foldl (· + ·) 0
  (states.map (seatsFloor N)).foldl (· + ·) 0

/-- Source: Lei 19/2009 [corpo] art. 5 n.ºs 3-4 (vigor 1900-01-01). Supplementary members: those needed,
at most 20 % of the base (`s·100 ≤ 20·base`). -/
def supplementary (needed base : Nat) : Nat := min needed (base / 5)

theorem supplementary_cap (needed base : Nat) : supplementary needed base * 100 ≤ 20 * base := by
  unfold supplementary; have := Nat.min_le_right needed (base / 5); omega

/-- Eleven States with 91 workers each and one with 1 (about 9 % each): under the literal reading the n.º 1
base is 0, so no supplementary member at all, although the GEN has 12 members. -/
theorem art5_floor_base_zero :
    let st := [91, 91, 91, 91, 91, 91, 91, 91, 91, 91, 91, 1]
    baseN1 st = 0 ∧ baseAll st = 12 ∧ supplementary 3 (baseN1 st) = 0 ∧
      supplementary 3 (baseAll st) = 2 := by decide

/-- A candidate for a supplementary seat (n.º 5). -/
structure Candidate where
  company : Nat
  state : Nat
  workers : Nat
  deriving Repr, DecidableEq

/-- Source: Lei 19/2009 [corpo] art. 5 n.º 5 (vigor 1900-01-01). Seated iff fewer than `cap` candidates employ
strictly more workers (decreasing order of workforce). -/
def seated (cands : List Candidate) (cap : Nat) (c : Candidate) : Bool :=
  decide (c ∈ cands) && decide ((cands.filter (fun d => decide (d.workers > c.workers))).length < cap)

/-- Source: Lei 19/2009 [corpo] art. 5 n.º 6 (vigor 1900-01-01). Workers of a company represented by a
supplementary member are not counted for the n.ºs 1-2 seats. -/
def countedForStateSeats (stateWorkers suppWorkers : Nat) : Nat := stateWorkers - suppWorkers

theorem art5_n5_example :
    let cs := [⟨1, 1, 900⟩, ⟨2, 2, 500⟩, ⟨3, 3, 100⟩]
    seated cs 2 ⟨1, 1, 900⟩ = true ∧ seated cs 2 ⟨2, 2, 500⟩ = true ∧ seated cs 2 ⟨3, 3, 100⟩ = false := by
  decide

/-! ## Art. 8 and 13 -/

/-- A GEN member: State of origin, workers represented (after n.ºs 5-7), and vote. -/
structure Member where
  state : Nat
  workers : Nat
  yes : Bool
  deriving Repr

def yesMembers (ms : List Member) : Nat := (ms.filter (·.yes)).length
def yesWorkers (ms : List Member) : Nat := ((ms.filter (·.yes)).map (·.workers)).foldl (· + ·) 0
def totalWorkers (ms : List Member) : Nat := (ms.map (·.workers)).foldl (· + ·) 0
def yesStates (ms : List Member) : Nat := ((ms.filter (·.yes)).map (·.state)).eraseDups.length

/-- Source: Lei 19/2009 [corpo] art. 8 n.ºs 1-2 (vigor 1900-01-01). One vote per member; absolute majority of
members which also represent an absolute majority of workers. -/
def ordinaryMajority (ms : List Member) : Bool :=
  decide (2 * yesMembers ms > ms.length) && decide (2 * yesWorkers ms > totalWorkers ms)

/-- Source: Lei 19/2009 [corpo] art. 8 n.º 3 (vigor 1900-01-01). Also art. 13: 2/3 of members, representing
2/3 of the workers, including members representing workers in at least two Member States. -/
def reinforcedMajority (ms : List Member) : Bool :=
  decide (3 * yesMembers ms ≥ 2 * ms.length) && decide (3 * yesWorkers ms ≥ 2 * totalWorkers ms) &&
    decide (yesStates ms ≥ 2)

/-- Source: Lei 19/2009 [corpo] art. 8 n.º 4 (vigor 1900-01-01). Reduction: the resulting company's proportion
of worker members is below the highest proportion in any participating company. -/
def isReduction (result : Level) (participants : List Level) : Bool :=
  participants.any (fun p => result.lt p)

/-- Source: Lei 19/2009 [corpo] art. 8 n.ºs 2-4 (vigor 1900-01-01). Approval of an agreement: the reinforced
majority is needed when it reduces participation and participation covers >= 25 % of all workers. -/
def agreementApproved (ms : List Member) (result : Level) (participants : List Level)
    (coveredWorkers allWorkers : Nat) : Bool :=
  if isReduction result participants && decide (100 * coveredWorkers ≥ 25 * allWorkers)
  then reinforcedMajority ms else ordinaryMajority ms

/-- Source: Lei 19/2009 [corpo] art. 13 (vigor 1900-01-01). Decision not to open / to end negotiations,
accepting the standard rules of subsection III. -/
def decideNotToNegotiate (ms : List Member) : Bool := reinforcedMajority ms

/-- Source: Lei 19/2009 [corpo] art. 8 n.ºs 6-7 (vigor 1900-01-01). Equal split of the workers of an
unrepresented entity (or of a company with several members in a State) among `k` members: each share
(exact as a rational `w/k`; we give the floor and remainder). -/
def equalShare (w k : Nat) : Nat × Nat := (w / k, w % k)

/-- The reinforced majority implies the ordinary one whenever there are members and workers. -/
theorem reinforced_implies_ordinary (ms : List Member) (h1 : 0 < ms.length) (h2 : 0 < totalWorkers ms)
    (h : reinforcedMajority ms = true) : ordinaryMajority ms = true := by
  simp [reinforcedMajority, ordinaryMajority] at *
  omega

/-- Under the reinforced rule, an equal level is not a reduction (n.º 4 compares with the highest level only
from below). -/
theorem no_reduction_at_max (l : Level) : isReduction l [l] = false := by
  simp [isReduction, Level.lt]

/-- Witness: all members of one State voting yes satisfy the ordinary majority but not the reinforced one. -/
theorem two_states_bites :
    let ms : List Member := [⟨1, 400, true⟩, ⟨1, 400, true⟩, ⟨1, 400, true⟩, ⟨2, 300, false⟩]
    ordinaryMajority ms = true ∧ reinforcedMajority ms = false := by decide

/-! ## Art. 9 -/

/-- Months added with end-of-month clamping (modelling choice; the statute gives no counting rule). -/
def addMonths (t : Date) (k : Nat) : Date :=
  let m0 := t.m - 1 + k
  let y := t.y + m0 / 12
  let m := m0 % 12 + 1
  ⟨y, m, min t.d (Date.daysInMonth y m)⟩

/-- Source: Lei 19/2009 [corpo] art. 9 n.ºs 1-2 (vigor 1900-01-01). End of the negotiation period: six months
from the communication of the GEN's constitution, plus an agreed extension of at most six months. -/
def negotiationEnd (communication : Date) (agreedExt : Nat) : Date :=
  addMonths communication (6 + min agreedExt 6)

/-- The period never exceeds twelve months whatever extension is agreed. -/
theorem negotiation_max (c : Date) (e : Nat) :
    negotiationEnd c e = addMonths c (6 + min e 6) ∧ 6 + min e 6 ≤ 12 := by
  exact ⟨rfl, by omega⟩

example : negotiationEnd ⟨2024, 8, 31⟩ 0 = ⟨2025, 2, 28⟩ := by decide

/-! ## Art. 14 -/

def ceilDiv (a b : Nat) : Nat := (a + b - 1) / b

/-- Source: Lei 19/2009 [corpo] art. 14 n.º 1 (vigor 1900-01-01). Worker seats in a board of `board` members:
the highest proportion in any participating company (fractional seat rounded up). -/
def seatsStandard (board : Nat) (highest : Level) : Nat := ceilDiv (highest.num * board) highest.den

/-- Source: Lei 19/2009 [corpo] art. 14 n.º 2 (vigor 1900-01-01). After negotiation, at most 1/3 of the
administration organ, unless a higher proportion is agreed. -/
def seatsAfterNegotiation (board : Nat) (highest : Level) (agreedHigher : Bool) : Nat :=
  if agreedHigher then seatsStandard board highest else min (seatsStandard board highest) (board / 3)

/-- Source: Lei 19/2009 [corpo] art. 14 n.º 3 (vigor 1900-01-01). The standard rules apply: a) parties so
decide; b) no agreement within art. 9's period and each company's organ accepts; c) participation covering
>= 1/3 of all workers, or less but the GEN so decides. -/
def standardRulesApply (partiesDecide noAgreementInTime organsAccept : Bool)
    (coveredWorkers allWorkers : Nat) (genDecides : Bool) : Bool :=
  partiesDecide || (noAgreementInTime && organsAccept) ||
    (decide (3 * coveredWorkers ≥ allWorkers) || genDecides)

/-- Source: Lei 19/2009 [corpo] art. 14 n.ºs 4-5 (vigor 1900-01-01). Modality: GEN's choice, else the one
covering the most workers (first among ties; ties not resolved by the text). -/
def modality (genChoice : Option Nat) (mods : List (Nat × Nat)) : Option Nat :=
  match genChoice with
  | some m => some m
  | none => (mods.foldl (fun acc x => match acc with
      | none => some x
      | some a => if x.2 > a.2 then some x else some a) none).map (·.1)

/-- The one-third cap of n.º 2 changes the n.º 1 result iff `⌈p·B⌉ > ⌊B/3⌋`, e.g. a 1/2 parity regime on a
board of 12 gives 6 seats under n.º 1 but 4 after negotiation. -/
theorem art14_cap_bites_iff (B : Nat) (l : Level) :
    seatsAfterNegotiation B l false < seatsStandard B l ↔ B / 3 < seatsStandard B l := by
  unfold seatsAfterNegotiation; simp; omega

theorem art14_parity_example :
    seatsStandard 12 ⟨1, 2⟩ = 6 ∧ seatsAfterNegotiation 12 ⟨1, 2⟩ false = 4 := by decide

/-- A proportion of at most 1/3 is never cut by the n.º 2 cap when the board is a multiple of 3. -/
theorem art14_cap_harmless (k : Nat) (l : Level) (hd : 0 < l.den) (h : 3 * l.num ≤ l.den) :
    seatsAfterNegotiation (3 * k) l false = seatsStandard (3 * k) l := by
  unfold seatsAfterNegotiation seatsStandard ceilDiv
  simp only [Bool.false_eq_true, if_false]
  have h1 : (l.num * (3 * k) + l.den - 1) / l.den ≤ 3 * k / 3 := by
    rw [show 3 * k / 3 = k by omega]
    apply (Nat.div_le_iff_le_mul_add_pred hd).2
    have : l.num * (3 * k) ≤ l.den * k := by
      rw [Nat.mul_left_comm, ← Nat.mul_assoc]
      exact Nat.mul_le_mul_right k h
    omega
  exact Nat.min_eq_left h1

theorem art14_c_threshold : standardRulesApply false false false 33 100 false = false ∧
    standardRulesApply false false false 34 100 false = true := by decide

/-! ## Art. 21 -/

/-- Source: Lei 19/2009 [corpo] art. 21 n.º 3 a)-e) (vigor 1900-01-01). Which designation route applies. -/
inductive Route
  | ctAndUnions      -- a)-c): workers' committees (with unions, or alone)
  | unionsTwoThirds  -- d): no committees; unions jointly representing >= 2/3
  | unionsFivePct    -- e): unions each representing 5 %
  | none
  deriving Repr, DecidableEq

/-- Source: Lei 19/2009 [corpo] art. 21 n.º 3 (vigor 1900-01-01). Route given whether there are workers'
committees, the workers jointly represented by the agreeing unions, and whether each of them has 5 %. -/
def route (haveCommittees : Bool) (unionsJoint total : Nat) (eachFivePct : Bool) : Route :=
  if haveCommittees then .ctAndUnions
  else if 3 * unionsJoint ≥ 2 * total then .unionsTwoThirds
  else if eachFivePct then .unionsFivePct
  else .none

/-- Source: Lei 19/2009 [corpo] art. 21 n.ºs 4-5 (vigor 1900-01-01). A union may take part in designation if it
represents >= 5 % of the workers in national territory, or acts by mandate of unions jointly reaching 5 %. -/
def unionMayDesignate (own jointMandators total : Nat) : Bool :=
  decide (20 * own ≥ total) || decide (20 * jointMandators ≥ total)

/-- Source: Lei 19/2009 [corpo] art. 21 n.º 6 (vigor 1900-01-01). Election is held when there is no designation
or at least 1/3 of the workers request it. -/
def electionHeld (designated : Bool) (requesting total : Nat) : Bool :=
  !designated || decide (3 * requesting ≥ total)

/-- Source: Lei 19/2009 [corpo] art. 21 n.ºs 6, 9 (vigor 1900-01-01). A candidacy is valid if presented by at
least 100 or 10 % of the workers in national territory (part-timers counted in full). -/
def candidacyValid (signatures fullTime partTime : Nat) : Bool :=
  decide (signatures ≥ 100) || decide (10 * signatures ≥ fullTime + partTime)

/-- The effective threshold is the smaller of 100 and ⌈N/10⌉. -/
theorem art21_candidacy_iff_min (s ft pt : Nat) :
    candidacyValid s ft pt = true ↔ s ≥ min 100 ((ft + pt + 9) / 10) := by
  simp [candidacyValid]; omega

/-- Above 1 000 workers the 10 % alternative never helps. -/
theorem art21_large_100_binding (s N : Nat) (hN : 1000 ≤ N) :
    candidacyValid s N 0 = true ↔ s ≥ 100 := by
  simp [candidacyValid]; omega

/-! ## Art. 24 -/

def addYears (t : Date) (k : Nat) : Date :=
  ⟨t.y + k, t.m, min t.d (Date.daysInMonth (t.y + k) t.m)⟩

/-- Source: Lei 19/2009 [corpo] art. 24 (vigor 1900-01-01). A merger in national territory involving the
resulting company is subject to this chapter if it has a participation regime and the merger falls within three
years after the cross-border merger. -/
def subsequentCovered (hasParticipation : Bool) (crossBorder later : Date) : Bool :=
  hasParticipation && decide (crossBorder ≤ later) && decide (later < addYears crossBorder 3)

example : subsequentCovered true ⟨2020, 2, 29⟩ ⟨2023, 2, 27⟩ = true ∧
    subsequentCovered true ⟨2020, 2, 29⟩ ⟨2023, 2, 28⟩ = false := by decide

/-! ## Art. 31 -/

/-- Publication date shown in the DB header ("Série I de 2009-05-12"). -/
def publication : Date := ⟨2009, 5, 12⟩

/-- Source: Lei 19/2009 [corpo] art. 31 (vigor 1900-01-01). Entry into force 30 days after publication. -/
def entryIntoForce : Date := publication.addDays 30

theorem entryIntoForce_value : entryIntoForce = ⟨2009, 6, 11⟩ := by decide +kernel

end Law.Acts.Lei_19_2009.P007
