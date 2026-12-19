import Law.Common

/-!
# DL 70/2022 — extraordinary gas security-of-supply measures, batch 007

Decreto-Lei n.º 70/2022 (DR I série n.º 199, 2022-10-14).

## Articles formalized ([corpo])
3 (reporting on take-or-pay contracts: monthly forecasts, two-day reports, immediate notices; LNG terminal
operator on the same deadline), 4 (preference for protected clients; priority allocation of take-or-pay gas
a) > b) > c); new contracts only after ERSE opinion, ministerial approval and proof of need; tariff
pass-through capped at 50 % of the price differential for a) and b)), 5 (dominant operator: > 20 % share on any
measure, aggregation through controlled companies pro rata and group companies, list publication by end of Q1,
recalculation after one quarter, validity from the day after publication until replacement), 6 (possible
obligations; cession of ≥ 20 % of third-country take-or-pay annual volume), 7 (additional reserves: ministerial
portaria, GTG heard, ponderous reasons; example a) > 10 % of national consumption), 9 (SDEGN: > 1 million m3/year
supply-side eligibility, participation conditions, offer requirements, no withdrawal during validity, price merit
order), 15 (60-day deadline from publication for ENSE statutes), 16 (entry into force the day after publication;
art. 3 until 2027-12-31; arts. 4, 7 to 10 for two years; art. 14 until a date fixed under another act).

## Modelling choices and readings
* Shares are compared without division: a share `a / total` exceeds `k %` iff `100·a > k·total`.
  Participations (art. 5 n.º 4) are `Rate` (milli-percent, 100 % = 100000).
* Art. 5 n.º 3 "em volume ou em número de clientes … nas entradas … ou … a clientes finais ou em ambas":
  dominant iff the share exceeds 20 % on at least one of three measures (entry volume, final-sales volume,
  number of final clients). "ou em ambas" adds nothing under this disjunctive reading.
* Art. 5 n.º 4: companies dominated count "na proporção da respetiva participação"; group companies have no
  stated proportion and are counted in full (reading).
* Art. 5 n.º 7: "decorrido um trimestre" = the recalculation date is at least three calendar months after the
  previous publication (day clamped to month length). "designadamente" makes the listed triggers
  non-exhaustive, so the 5-point trigger is a Bool fact plus a decidable example, not a closed list.
* Art. 16 n.º 2 b) "pelo período de dois anos" from entry into force (2022-10-15): read as ending before
  2024-10-15. On this reading arts. 4, 7 and 9 were spent at the DB snapshot (`arts4_7_spent_at_snapshot`);
  they are still formalized, gated by `twoYearMeasuresInForce`. Art. 16 n.º 3's end date (from DL 74/2012)
  is a parameter, not read here.
* Art. 3: "dois dias após a ocorrência" read as calendar days (`Date.addDays`); the act does not say.
* Judgment calls (GTG determination, "melhores alternativas", "gravemente afetado", "coerência e justificação",
  "razões ponderosas") are Bool inputs.

## Notes (not findings)
* Art. 4 n.º 4 "O fornecimento … deve ser suprida" — gender agreement slip; meaning unaffected.
* Art. 4 n.º 5 lacks a final full stop in the DB text (artefact).
* Art. 15 "competências e objetivos que atribuídos" — drafting slip; the 60-day deadline is spent (2022-12-13).
* Art. 6 n.º 1 "nomeadamente": the list of obligations is open; only b) carries a number.

## Findings
None.

## Left out
Art. 3 n.º 4 / art. 5 n.º 9 / art. 6 n.º 2-3 / art. 9 n.º 1, 6 (information sharing, ERSE rule-making,
procedural competences), the content of the portarias referred to, the definition of protected clients
(DL 62/2020 art. 98, taken as an input).
-/

namespace Law.Acts.DL_70_2022.P007

open Law

/-! ## Art. 16 — entry into force and vigência -/

/-- Source: DL 70/2022 [corpo] art. 16 n.º 1 (vigor 2025-05-22). Publication date of the decree-law. -/
def publication : Date := ⟨2022, 10, 14⟩

/-- Source: DL 70/2022 [corpo] art. 16 n.º 1 (vigor 2025-05-22). Entry into force: the day after publication. -/
def entryIntoForce : Date := ⟨2022, 10, 15⟩

theorem entryIntoForce_day_after : publication.addDays 1 = entryIntoForce := by decide +kernel

theorem Date_le_iff (a b : Date) : a ≤ b ↔ a.key ≤ b.key := Iff.rfl
theorem Date_lt_iff (a b : Date) : a < b ↔ a.key < b.key := Iff.rfl

/-- Source: DL 70/2022 [corpo] art. 16 n.º 2 a) (vigor 2025-05-22). Art. 3 measures apply until 2027-12-31 (inclusive). -/
def art3InForce (t : Date) : Bool := decide (entryIntoForce ≤ t) && decide (t ≤ ⟨2027, 12, 31⟩)

/-- Source: DL 70/2022 [corpo] art. 16 n.º 2 b) (vigor 2025-05-22). End (exclusive) of the two-year period from entry into force. -/
def twoYearEnd : Date := ⟨2024, 10, 15⟩

/-- Source: DL 70/2022 [corpo] art. 16 n.º 2 b) (vigor 2025-05-22). Arts. 4, 7 to 10 apply for two years from entry into force. -/
def twoYearMeasuresInForce (t : Date) : Bool := decide (entryIntoForce ≤ t) && decide (t < twoYearEnd)

/-- Source: DL 70/2022 [corpo] art. 16 n.º 3 (vigor 2025-05-22). Art. 14 applies until the date fixed under
DL 74/2012 art. 4 n.º 1 (a parameter here). -/
def art14InForce (endDate t : Date) : Bool := decide (entryIntoForce ≤ t) && decide (t ≤ endDate)

/-- At the DB snapshot the art. 3 reporting duties still apply, while arts. 4 and 7 to 10 are spent. -/
theorem arts4_7_spent_at_snapshot :
    art3InForce snapshot = true ∧ twoYearMeasuresInForce snapshot = false := by decide +kernel

/-- The two-year measures always end before the art. 3 duties. -/
theorem twoYear_within_art3 (t : Date) (h : twoYearMeasuresInForce t = true) : art3InForce t = true := by
  simp only [twoYearMeasuresInForce, art3InForce, Bool.and_eq_true, decide_eq_true_eq,
    Date_le_iff, Date_lt_iff] at *
  simp only [twoYearEnd, entryIntoForce, Date.key] at *
  omega

/-! ## Art. 3 — reporting on take-or-pay contracts -/

/-- Reportable items of art. 3 n.º 1. -/
inductive ToPItem
  | forecasts        -- a) availability / restriction forecasts
  | deliveredByProducer  -- b)
  | receivedInSNG    -- c)
  | transshipped     -- d)
  deriving DecidableEq, Repr

/-- Who reports. -/
inductive Reporter
  | sngTrader      -- comercializador do SNG
  | lngTerminal    -- operador de terminal de GNL
  deriving DecidableEq, Repr

/-- When the report is due. -/
inductive Due
  | monthly
  | by (d : Date)
  | immediately
  | notRequired
  deriving DecidableEq, Repr

/-- Source: DL 70/2022 [corpo] art. 3 n.º 1 (vigor 1900-01-01). Two-day reporting deadline after the occurrence. -/
def reportDays : Nat := 2

/-- Source: DL 70/2022 [corpo] art. 3 n.º 1 a)-d), n.º 2 (vigor 1900-01-01). Due date of each report to DGEG;
a) monthly; b)-d) within two days of the occurrence; the LNG terminal operator reports c) and d) "no mesmo prazo".
Gated by the art. 16 n.º 2 a) vigência on the occurrence date. -/
def dueDate (r : Reporter) (i : ToPItem) (occurrence : Date) : Due :=
  if art3InForce occurrence = false then .notRequired else
  match r, i with
  | .sngTrader, .forecasts => .monthly
  | .sngTrader, _ => .by (occurrence.addDays reportDays)
  | .lngTerminal, .receivedInSNG => .by (occurrence.addDays reportDays)
  | .lngTerminal, .transshipped => .by (occurrence.addDays reportDays)
  | .lngTerminal, _ => .notRequired

/-- Source: DL 70/2022 [corpo] art. 3 n.º 3 (vigor 1900-01-01). Restrictions, unavailabilities or force-majeure
invocations by the producer, known or foreseeable, are reported immediately by the SNG trader. -/
def restrictionNoticeDue (knownOrForeseeable : Bool) (occurrence : Date) : Due :=
  if art3InForce occurrence && knownOrForeseeable then .immediately else .notRequired

/-- The LNG terminal operator's deadline for c) and d) coincides with the SNG trader's. -/
theorem lng_same_deadline (t : Date) (i : ToPItem) (hi : i = .receivedInSNG ∨ i = .transshipped) :
    dueDate .lngTerminal i t = dueDate .sngTrader i t := by
  rcases hi with rfl | rfl <;> unfold dueDate <;> split <;> rfl

/-! ## Art. 4 — security of supply and priority allocation -/

/-- Source: DL 70/2022 [corpo] art. 4 n.º 1 (vigor 1900-01-01). In scarcity, every SNG trader must serve client
`x` before client `y` when `x` is protected (DL 62/2020 art. 98, an input) and `y` is not; outside scarcity, or
outside the art. 16 n.º 2 b) vigência, no order is imposed. -/
def mustServeBefore (t : Date) (scarcity xProtected yProtected : Bool) : Bool :=
  twoYearMeasuresInForce t && scarcity && xProtected && !yProtected

/-- Demands of the three priority classes of art. 4 n.º 2. -/
structure Demands where
  wholesaleLastResort : Nat   -- a)
  powerPlantsPre2006 : Nat    -- b)
  contractedClients : Nat     -- c)
  deriving Repr

/-- Source: DL 70/2022 [corpo] art. 4 n.º 2 b) (vigor 1900-01-01). Power plants qualify only with a supply
contract signed before 2006-07-27. -/
def powerPlantQualifies (contractDate : Date) : Bool := decide (contractDate < ⟨2006, 7, 27⟩)

/-- Source: DL 70/2022 [corpo] art. 4 n.º 2 (vigor 1900-01-01). Priority allocation of take-or-pay gas
`avail`: a) first, then b), then c) — unless the global technical manager determines otherwise
(`gtgOverride`, in which case its allocation is used). Returns (a, b, c). -/
def allocate (avail : Nat) (dm : Demands) (gtgOverride : Option (Nat × Nat × Nat)) : Nat × Nat × Nat :=
  match gtgOverride with
  | some x => x
  | none =>
    let a := min avail dm.wholesaleLastResort
    let b := min (avail - a) dm.powerPlantsPre2006
    let c := min (avail - a - b) dm.contractedClients
    (a, b, c)

theorem allocate_total_le (avail : Nat) (dm : Demands) :
    let r := allocate avail dm none; r.1 + r.2.1 + r.2.2 ≤ avail := by
  simp only [allocate]; omega

/-- Without a GTG determination, class c) receives gas only once a) and b) are fully served. -/
theorem allocate_c_after_ab (avail : Nat) (dm : Demands)
    (h : 0 < (allocate avail dm none).2.2) :
    (allocate avail dm none).1 = dm.wholesaleLastResort ∧
    (allocate avail dm none).2.1 = dm.powerPlantsPre2006 := by
  simp only [allocate] at *; omega

/-- Source: DL 70/2022 [corpo] art. 4 n.º 4, n.º 5 (vigor 1900-01-01). A new supply contract for a)/b) when the
producer fails: needed, ERSE opinion, ministerial approval, no alternative market supplier, and a reasoned
proposal proving insufficiency of the take-or-pay contracts and no more advantageous offer. -/
def newContractAllowed (producerUnavailable needed erseOpinion ministerApproval noMarketAlternative
    reasonedProposal topInsufficient noBetterOffer : Bool) (t : Date) : Bool :=
  twoYearMeasuresInForce t && producerUnavailable && needed && erseOpinion && ministerApproval &&
    noMarketAlternative && reasonedProposal && topInsufficient && noBetterOffer

/-- Source: DL 70/2022 [corpo] art. 4 n.º 6 (vigor 1900-01-01). Pass-through cap: 50 % of the price differential. -/
def passThroughCapRate : Rate := 50000

/-- Source: DL 70/2022 [corpo] art. 4 n.º 6 (vigor 1900-01-01). Maximum cost passed to ERSE tariffs, in units of
10⁻⁵ cent: only in the cases of n.º 3 and 4, only for a) and b) consumption, only if the economic balance of the
activity is gravely affected; at most 50 % of (price differential per unit × quantity supplied). -/
def maxPassThrough (caseN3orN4 graveImbalance : Bool) (qtyAB : Nat) (diffPerUnit : Cents) : Int :=
  if caseN3orN4 && graveImbalance then scaled (diffPerUnit * qtyAB) passThroughCapRate else 0

theorem passThrough_half (q : Nat) (d : Cents) :
    2 * maxPassThrough true true q d = 100000 * (d * q) := by
  simp only [maxPassThrough, scaled, passThroughCapRate, Bool.and_self, if_true]
  generalize d * (q : Int) = x; omega

theorem passThrough_zero_without_imbalance (c : Bool) (q : Nat) (d : Cents) :
    maxPassThrough c false q d = 0 := by simp [maxPassThrough]

/-! ## Art. 5 — dominant operator -/

/-- Source: DL 70/2022 [corpo] art. 5 n.º 3 (vigor 1900-01-01). Dominance threshold: share strictly above 20 %. -/
def dominanceThresholdPct : Nat := 20

/-- An entity's position on one measure: own amount, amounts of dominated companies with the participation
held (milli-percent), and amounts of group companies. -/
structure Holding where
  own : Nat
  dominated : List (Nat × Nat)
  group : List Nat
  deriving Repr

/-- Source: DL 70/2022 [corpo] art. 5 n.º 4 (vigor 1900-01-01). Aggregated amount ×100000: own, dominated
companies pro rata to the participation, group companies in full. -/
def aggregated (h : Holding) : Nat :=
  h.own * 100000 + (h.dominated.map (fun p => p.1 * p.2)).foldr (· + ·) 0 +
    (h.group.map (· * 100000)).foldr (· + ·) 0

/-- Source: DL 70/2022 [corpo] art. 5 n.º 3 (vigor 1900-01-01). Share on one measure strictly above 20 %. -/
def exceedsOn (h : Holding) (total : Nat) : Bool :=
  decide (100 * aggregated h > dominanceThresholdPct * 100000 * total)

/-- Source: DL 70/2022 [corpo] art. 5 n.º 3 (vigor 1900-01-01). Dominant iff the share exceeds 20 % in entry
volume, in volume sold to final clients, or in number of final clients (any of them). -/
def isDominant (entry finalVol finalClients : Holding) (totEntry totFinalVol totClients : Nat) : Bool :=
  exceedsOn entry totEntry || exceedsOn finalVol totFinalVol || exceedsOn finalClients totClients

/-- Source: DL 70/2022 [corpo] art. 5 n.º 1, n.º 2 (vigor 1900-01-01). Eligible categories of dominant operator. -/
inductive Category
  | sngTrader | wholesaleLastResort | marketAgent | selfSupplyingConsumer | cogeneration
  deriving DecidableEq, Repr

/-- Exactly 20 % is not dominant. -/
theorem exactly_20_not_dominant (n : Nat) :
    exceedsOn ⟨20 * n, [], []⟩ (100 * n) = false := by
  simp [exceedsOn, aggregated, dominanceThresholdPct]; omega

/-- A 50 % participation in a company holding 41 % of the market tips an entity with nothing of its own over
the threshold (20,5 %); with 40 % it stays at 20 %, not dominant. -/
example : exceedsOn ⟨0, [(41, 50000)], []⟩ 100 = true := by decide
example : exceedsOn ⟨0, [(40, 50000)], []⟩ 100 = false := by decide

/-- Source: DL 70/2022 [corpo] art. 5 n.º 6 (vigor 1900-01-01). The annual list is due by the end of the first
quarter (31 March). -/
def listPublishedOnTime (year : Nat) (pub : Date) : Bool :=
  decide (pub.y = year) && decide (pub ≤ ⟨year, 3, 31⟩)

/-- Three calendar months after `t`, day clamped to the month length. -/
def addQuarter (t : Date) : Date :=
  let m0 := t.m + 3
  let y := if m0 > 12 then t.y + 1 else t.y
  let m := if m0 > 12 then m0 - 12 else m0
  ⟨y, m, min t.d (Date.daysInMonth y m)⟩

/-- Source: DL 70/2022 [corpo] art. 5 n.º 7 (vigor 1900-01-01). Share variation above five percentage points
(in milli-percent: 5000). -/
def variationTrigger (oldShare newShare : Rate) : Bool :=
  decide (newShare - oldShare > 5000 ∨ oldShare - newShare > 5000)

/-- Source: DL 70/2022 [corpo] art. 5 n.º 7 (vigor 1900-01-01). The list may be recalculated when a relevant
fact occurs (merger, asset acquisition/disposal, share variation above five points, or other fact liable to
change the list) and at least one quarter has elapsed since the previous publication. -/
def mayRecalculate (relevantFact : Bool) (prevPub recalc : Date) : Bool :=
  relevantFact && decide (addQuarter prevPub ≤ recalc)

theorem variation_exactly_5_no_trigger : variationTrigger 18000 23000 = false := by decide

example : mayRecalculate true ⟨2025, 3, 31⟩ ⟨2025, 6, 29⟩ = false := by decide
example : mayRecalculate true ⟨2025, 3, 31⟩ ⟨2025, 6, 30⟩ = true := by decide

/-- Source: DL 70/2022 [corpo] art. 5 n.º 8 (vigor 1900-01-01). A list governs from the day after its
publication up to the publication of the list that replaces it (`nextPub`). -/
def listGoverns (pub : Date) (nextPub : Option Date) (t : Date) : Bool :=
  decide (pub < t) && match nextPub with
    | none => true
    | some n => decide (t ≤ n)

/-- Successive lists leave no gap: any day after the first list's publication is governed by the first or
by the second list; they overlap only on the second list's publication day. -/
theorem lists_no_gap (p1 p2 t : Date) (ht : p1 < t) :
    listGoverns p1 (some p2) t = true ∨ listGoverns p2 none t = true := by
  simp only [Date_lt_iff] at ht
  simp only [listGoverns, Bool.and_eq_true, decide_eq_true_eq, Date_le_iff, Date_lt_iff, Bool.and_true]
  omega

theorem lists_overlap_only_on_pub_day (p1 p2 t : Date)
    (h : listGoverns p1 (some p2) t = true ∧ listGoverns p2 none t = true) : t.key = p2.key := by
  simp only [listGoverns, Bool.and_eq_true, decide_eq_true_eq, Date_le_iff, Date_lt_iff] at h
  omega

/-! ## Art. 6 — obligations of dominant operators -/

/-- Source: DL 70/2022 [corpo] art. 6 n.º 1 b) (vigor 1900-01-01). Minimum cession share: 20 %. -/
def minCessionRate : Rate := 20000

/-- Source: DL 70/2022 [corpo] art. 6 n.º 1 b) (vigor 1900-01-01). A capacity cession complies iff the volume
offered at auction is at least 20 % of the annual equivalent contractual volume of take-or-pay, long-term
contracts with entities of non-EU countries (other contracts do not count in the base). -/
def cessionComplies (ceded : Nat) (contracts : List (Nat × Bool × Bool)) : Bool :=
  -- each contract: (annual volume, third-country counterparty, long-term take-or-pay)
  let base : Nat := ((contracts.filter (fun c => c.2.1 && c.2.2)).map (fun c => c.1)).foldr (fun a b => a + b) 0
  decide ((ceded : Int) * 100000 ≥ minCessionRate * (base : Int))

example : cessionComplies 20 [(100, true, true), (500, false, true)] = true := by decide
example : cessionComplies 19 [(100, true, true)] = false := by decide

/-- Source: DL 70/2022 [corpo] art. 6 n.º 1, n.º 3 (vigor 1900-01-01). Obligations bind a dominant operator only
by ministerial despacho (possibly requested by the GTG on security-of-supply grounds). -/
def obligationsBind (dominant despacho : Bool) : Bool := dominant && despacho

/-! ## Art. 7 — additional security reserves -/

/-- Source: DL 70/2022 [corpo] art. 7 n.º 1 a) (vigor 1900-01-01). Traders repeatedly failing to import
represent more than 10 % of national consumption. -/
def importFailureThreshold (failingConsumption nationalConsumption : Nat) : Bool :=
  decide (100 * failingConsumption > 10 * nationalConsumption)

/-- Source: DL 70/2022 [corpo] art. 7 n.º 1, n.º 2 (vigor 1900-01-01). Additional reserves may be imposed by
portaria, after hearing the GTG, when ponderous security reasons justify it (e.g. the a)-d) situations);
gated by the two-year vigência of art. 16 n.º 2 b). -/
def additionalReservesAllowed (portaria gtgHeard ponderousReasons : Bool) (t : Date) : Bool :=
  twoYearMeasuresInForce t && portaria && gtgHeard && ponderousReasons

theorem import_exactly_10_not_enough : importFailureThreshold 10 100 = false := by decide

/-! ## Art. 9 — SDEGN -/

/-- Source: DL 70/2022 [corpo] art. 9 n.º 2 (vigor 1900-01-01). Supply-side eligibility: final consumption above
1 million m3/year, in the interconnected national gas network. -/
def sdegnEligible (annualM3 : Nat) (interconnectedNational : Bool) : Bool :=
  interconnectedNational && decide (annualM3 > 1000000)

/-- Source: DL 70/2022 [corpo] art. 9 n.º 3 (vigor 1900-01-01). Participation conditions: equipment defined by
the GTG available, and prior agreement of the trader; on top of n.º 2 eligibility and art. 16 vigência. -/
def sdegnMayParticipate (annualM3 : Nat) (interconnected equipmentAvailable traderAgreement : Bool)
    (t : Date) : Bool :=
  twoYearMeasuresInForce t && sdegnEligible annualM3 interconnected && equipmentAvailable && traderAgreement

/-- An SDEGN offer (art. 9 n.º 4). -/
structure Offer where
  price : Cents
  maxDaily : Nat
  maxTotal : Nat
  coherentWithHistory : Bool   -- n.º 4 a), judgment
  deriving Repr

/-- Source: DL 70/2022 [corpo] art. 9 n.º 4 a), c) (vigor 1900-01-01). Admissible offer: coherent with history
and identifying a daily and a global maximum volume (positive, daily not above global). -/
def offerAdmissible (o : Offer) : Bool :=
  o.coherentWithHistory && decide (0 < o.maxDaily) && decide (o.maxDaily ≤ o.maxTotal)

/-- Source: DL 70/2022 [corpo] art. 9 n.º 4 b) (vigor 1900-01-01). An offer cannot be withdrawn during the
minimum validity period (days, fixed by portaria — a parameter). -/
def mayWithdraw (minValidityDays daysSinceSubmission : Nat) : Bool :=
  decide (daysSinceSubmission ≥ minValidityDays)

/-- Source: DL 70/2022 [corpo] art. 9 n.º 5 (vigor 1900-01-01). Merit order key: lower price first; ties by
larger daily volume, then larger total volume (the precise procedure is left to the portaria; this order is a
reading). -/
def meritBefore (a b : Offer) : Bool :=
  decide (a.price < b.price) ||
  (decide (a.price = b.price) && (decide (a.maxDaily > b.maxDaily) ||
    (decide (a.maxDaily = b.maxDaily) && decide (a.maxTotal > b.maxTotal))))

theorem merit_irreflexive (a : Offer) : meritBefore a a = false := by
  simp [meritBefore]

theorem exactly_1M_not_eligible : sdegnEligible 1000000 true = false := by decide

/-! ## Art. 15 — ENSE statutes -/

/-- Source: DL 70/2022 [corpo] art. 15 (vigor 1900-01-01). ENSE must amend its statutes within 60 days of
publication. -/
def enseDeadline : Date := publication.addDays 60

theorem enseDeadline_eq : enseDeadline = ⟨2022, 12, 13⟩ := by decide +kernel

end Law.Acts.DL_70_2022.P007
