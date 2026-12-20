import Law.Common
import Law.Civil.GeralObrigacoes

/-!
# DL 92/2023 — rent-a-cargo (hire of goods vehicles without driver), batch 007

## Articles formalized (all `DL 92/2023 [corpo]`)
2 (scope, exclusions, 12-month presumption of long-term hire, aggregator platforms), 3 (prior communication
with a 30-day period, 5-year validity, 6-month renewal window), 6 (vehicle requirements: registration, title,
maximum age by weight and type; sub-letting; parking), 11 (contract register kept 2 years after the end),
16 (use of vehicles hired from firms in other Member States: 2 months / 30 days, 25 % of the fleet, small
fleets), 19 (coima frames), 21 (accessory interdiction ≤ 2 years), 23 (60/20/20 split of the coimas),
30 (transitional periods), 33 (production of effects).

Outside the batch, read from the DB and cited locally: art. 4 n.º 2 (minimum of six vehicles, the proviso
of art. 6 n.º 2), art. 34 (entry into force the day after publication, the start of art. 30's periods).

## Modelling choices and readings
* Day periods are counted on `Date.toDays` (calendar days; day of the trigger excluded, CC art. 279 b) style);
  a period of `k` days "has elapsed" on day `trigger + k + 1`. Whether administrative-procedure business-day
  counting applies is not decided here. Month/year periods use `Law.Civil.GeralObrigacoes.addMonths`.
* Art. 2 n.º 4 "presume-se": read as a rebuttable presumption (a Bool input `rebutted`).
* Art. 3: n.º 2 (30 days from delivery) and n.º 4 (30 days from payment of the fee) are both required
  ("sem prejuízo do disposto no n.º 4"). The 5-year validity has no stated start: it is an input.
* Art. 6 n.º 1 c): "até 6 toneladas" includes exactly 6 t; (ii) "veículos" is read as motor vehicles because
  (iii) treats heavy trailers separately. Weight in kg.
* Art. 6 n.º 2: the proviso "sem prejuízo do n.º 2 do artigo 4.º" is read as: the sub-letting firm must still
  exploit at least six vehicles.
* Art. 16 n.º 1 b) i): read per contract (≤ 30 days) and, as the civil-year cap, the aggregate days of
  hire of that vehicle in the year (≤ 30). For own-account transport (a)) only the contract cap
  (end ≤ start + 2 months) is formalized; the yearly aggregate for months is left out.
* Art. 16 n.º 2 "pelo menos um": the 25 % cap is raised to at least one vehicle for fleets of 2–3.
* Art. 19 n.º 1: for legal persons only the maximum (40 000 €) is stated; the minimum is a parameter.
* Art. 30 n.º 3 "no mesmo prazo": two readings (30 days of n.º 2 or six months of n.º 1), both encoded.

## Findings
* `fee_gap_not_sanctioned`: depends on the reading. Art. 3 n.º 4 gives the IMT 30 days «a contar da
  data do pagamento da taxa respetiva», and the activity may only start after them. Art. 19 n.º 1 b)
  punishes whoever starts «sem terem decorridos os 30 dias contados da data da comunicação», and a)
  whoever does so «sem a devida comunicação».
  - the date of the communication is that of its delivery (art. 3 n.º 2), and a) covers only its
    absence: a firm that pays late and starts after day 30 from the delivery, but before day 30 from
    the payment, breaches art. 3 n.º 4 with no offence;
  - the communication is complete only when the fee is paid: that firm falls under b), or under a).
    No defect.

## Notes (not findings)
* Art. 19 n.º 1 b) cites "n.º 1 do artigo 3.º" for the 30 days, which are in n.ºs 2 and 4; art. 30 n.º 1
  cites "artigo 2.º" for the communication and fee, which are in art. 3. Wrong cross-references that
  change nothing on the obvious reading.
* Art. 19 n.º 1 f) sanctions sub-letting "em infração ao n.º 2 do artigo 6.º", a permissive rule; only its
  proviso (art. 4 n.º 2) can be infringed.
* Art. 19 n.º 1: with no stated minimum for legal persons, if that minimum is below 1 500 € a legal person
  can be fined less than any natural person (`col_can_be_below_sing`).
* Art. 21 applies only "ao locador": offences o) and p) are committed by the national hirer, so the
  interdiction is never available for them (`no_interdiction_for_hirer`).
* Art. 3 n.º 5: a renewal filed late in the window, followed by the 30-day procedure, can end after expiry
  (`late_renewal_runs_past_expiry`); the text does not say whether the old permission continues.
* Art. 16 n.º 2 covers fleets "mais de um e menos de quatro": a single-vehicle firm may hire none for
  hire-or-reward transport (`fleet_one_none`). Art. 33 n.º 2 makes arts. 31 and 32 a) effective on
  2023-09-01, before publication (`retroactive_effects`); art. 30 n.º 2's list deadline (2023-11-12) falls
  before the decree produces effects (2024-01-10).

## Left out
Art. 3 n.º 3 (list of documents) and n.º 6 (IMT list) are informational; the content of the documents in
art. 3 n.º 3 g) (idoneidade, art. 5) and of arts. 8–12, 15 referenced by art. 19 is outside the batch.
-/

namespace Law.Acts.DL_92_2023.P007
open Law Law.Date Law.Civil.GeralObrigacoes

/-! ## Art. 2 — scope -/

/-- Who receives the vehicle. -/
inductive Hirer
  | firmHireOrReward   -- empresa de transportes por conta de outrem
  | firmOwnAccount     -- empresa, transporte por conta própria
  | personOwnAccount   -- pessoa singular, transporte por conta própria
  | other
  deriving DecidableEq, Repr

structure Rental where
  hirer : Hirer
  remunerated : Bool
  start : Date
  finish : Date
  financialLease : Bool          -- n.º 3 a)
  declaredLongTerm : Bool        -- n.º 3 b): ALD, renting, AOV, or with accessory services
  presumptionRebutted : Bool     -- n.º 4 is a presumption

/-- Source: DL 92/2023 [corpo] art. 2 n.º 4 (vigor 1900-01-01). Hire for 12 months or more is presumed long-term. -/
def presumedLongTerm (r : Rental) : Bool := decide (addMonths r.start 12 ≤ r.finish)

/-- Source: DL 92/2023 [corpo] art. 2 n.º 1 (vigor 1900-01-01). n.ºs 2–4: the decree applies to remunerated,
time-limited hire to a transport firm (either account) or to a natural person for own account, except
financial leases and long-term hire (declared, or presumed from ≥ 12 months unless rebutted). -/
def inScope (r : Rental) : Bool :=
  r.remunerated && r.hirer != .other && !r.financialLease &&
  !(r.declaredLongTerm || (presumedLongTerm r && !r.presumptionRebutted))

/-- Source: DL 92/2023 [corpo] art. 2 n.º 5 (vigor 1900-01-01). Platforms that only aggregate services and do
not set their own terms are outside the decree. -/
def platformCovered (onlyAggregator setsOwnTerms : Bool) : Bool := !(onlyAggregator && !setsOwnTerms)

/-- An 11-month hire is in scope; a 12-month one is not (unless the presumption is rebutted). -/
theorem twelve_month_cliff :
    inScope ⟨.firmOwnAccount, true, ⟨2024, 3, 1⟩, ⟨2025, 2, 28⟩, false, false, false⟩ = true ∧
    inScope ⟨.firmOwnAccount, true, ⟨2024, 3, 1⟩, ⟨2025, 3, 1⟩, false, false, false⟩ = false ∧
    inScope ⟨.firmOwnAccount, true, ⟨2024, 3, 1⟩, ⟨2025, 3, 1⟩, false, false, true⟩ = true := by decide

/-! ## Art. 3 — prior communication with a period -/

/-- Source: DL 92/2023 [corpo] art. 3 n.º 2 (vigor 1900-01-01). 30 days from delivery of the communication. -/
def periodDays : Nat := 30

/-- Source: DL 92/2023 [corpo] art. 3 n.º 4 (vigor 1900-01-01). With n.º 2: the activity may start only if
IMT has not pronounced and 30 days have elapsed both from delivery and from payment of the fee. -/
def mayStart (delivery payment t : Date) (imtPronounced : Bool) : Bool :=
  !imtPronounced && decide (delivery.toDays + periodDays < t.toDays) &&
    decide (payment.toDays + periodDays < t.toDays)

/-- When the fee is paid on or after delivery, the payment period of n.º 4 alone decides. -/
theorem payment_period_decides (d p t : Date) (h : d.toDays ≤ p.toDays) :
    mayStart d p t false = decide (p.toDays + periodDays < t.toDays) := by
  unfold mayStart periodDays
  by_cases h2 : p.toDays + 30 < t.toDays
  · have : d.toDays + 30 < t.toDays := by omega
    simp [h2, this]
  · simp [h2]

/-- Source: DL 92/2023 [corpo] art. 3 n.º 5 (vigor 1900-01-01). The permission lasts five years from its
start `g` (start not stated: input). -/
def expiry (g : Date) : Date := addYears g 5

/-- Source: DL 92/2023 [corpo] art. 3 n.º 5 (vigor 1900-01-01). Renewal communication within the six months
before expiry (window opens at `g` + 54 months). -/
def inRenewalWindow (g t : Date) : Bool := decide (addMonths g 54 ≤ t) && decide (t ≤ expiry g)

/-- A renewal filed (and paid) on the last day of the window cannot take effect before expiry: the
30-day procedure "previsto nos números anteriores" runs past it. -/
theorem late_renewal_runs_past_expiry :
    inRenewalWindow ⟨2024, 1, 10⟩ ⟨2029, 1, 10⟩ = true ∧
    expiry ⟨2024, 1, 10⟩ = ⟨2029, 1, 10⟩ ∧
    mayStart ⟨2029, 1, 10⟩ ⟨2029, 1, 10⟩ ⟨2029, 2, 9⟩ false = false := by decide

/-! ## Art. 6 — vehicles -/

inductive VKind | motor | trailer  -- trailer = reboque ou semirreboque
  deriving DecidableEq, Repr

/-- Source: DL 92/2023 [corpo] art. 6 n.º 1 c) (vigor 2026-06-21). Maximum age in years from first
registration: ≤ 6 t: 15; motor vehicles > 6 t: 10; trailers > 6 t: 15. -/
def maxAgeYears (k : VKind) (grossKg : Nat) : Nat :=
  if grossKg ≤ 6000 then 15 else match k with | .motor => 10 | .trailer => 15

structure Vehicle where
  kind : VKind
  grossKg : Nat
  registeredPT : Bool
  ownedOrLeasedOrRenting : Bool   -- n.º 1 b)
  firstRegistration : Date

/-- Source: DL 92/2023 [corpo] art. 6 n.º 1 (vigor 2026-06-21). Cumulative requirements a)–c) at date `t`. -/
def vehicleEligible (v : Vehicle) (t : Date) : Bool :=
  v.registeredPT && v.ownedOrLeasedOrRenting &&
    decide (t ≤ addYears v.firstRegistration (maxAgeYears v.kind v.grossKg))

/-- Trailers: 15 years whatever their weight; motor vehicles lose 5 years above 6 t. -/
theorem trailer_weight_irrelevant (w : Nat) : maxAgeYears .trailer w = 15 := by
  unfold maxAgeYears; split <;> rfl

theorem motor_cliff_at_6t : maxAgeYears .motor 6000 = 15 ∧ maxAgeYears .motor 6001 = 10 := by decide

/-- Source: DL 92/2023 [corpo] art. 4 n.º 2 (vigor 1900-01-01). Minimum of six vehicles exploited. -/
def minVehicles : Nat := 6

/-- Source: DL 92/2023 [corpo] art. 6 n.º 2 (vigor 2026-06-21). Sub-letting is allowed, subject to the
minimum fleet of art. 4 n.º 2. -/
def subletLawful (vehiclesExploited : Nat) : Bool := decide (minVehicles ≤ vehiclesExploited)

/-- Source: DL 92/2023 [corpo] art. 6 n.º 3 (vigor 2026-06-21). An unhired vehicle may not park on the public
road except in places specially set for it. -/
def parkingLawful (hired onPublicRoad designatedPlace : Bool) : Bool :=
  hired || !onPublicRoad || designatedPlace

/-! ## Art. 11 — contract register -/

/-- Source: DL 92/2023 [corpo] art. 11 (vigor 1900-01-01). Each contract must be kept on the register until
two years after its end. -/
def mustKeep (contractEnd t : Date) : Bool := decide (t ≤ addYears contractEnd 2)

/-- Source: DL 92/2023 [corpo] art. 11 (vigor 1900-01-01). The register follows the order of conclusion. -/
def registerOrdered : List Date → Bool
  | a :: b :: rest => decide (a ≤ b) && registerOrdered (b :: rest)
  | _ => true

/-! ## Art. 16 — vehicles hired from firms of other Member States -/

/-- Source: DL 92/2023 [corpo] art. 16 n.º 1 a) (vigor 1900-01-01). Own-account transport: contract of at most
two consecutive months. -/
def ownAccountContractOk (start finish : Date) : Bool := decide (finish ≤ addMonths start 2)

/-- Source: DL 92/2023 [corpo] art. 16 n.º 1 b) i) (vigor 1900-01-01). Hire-or-reward: contract ≤ 30
consecutive days, and (civil-year cap) total days of hire of that vehicle in the year ≤ 30. -/
def hireContractOk (start finish : Date) (daysThisYear : Nat) : Bool :=
  decide (finish.toDays ≤ start.toDays + 30) && decide (daysThisYear ≤ 30)

/-- Source: DL 92/2023 [corpo] art. 16 n.º 2 (vigor 1900-01-01). With n.º 1 b) ii) and n.º 3: maximum number of
hired vehicles = 25 % of the licensed fleet at 31 December of the previous year, but at least one for
fleets of more than one and fewer than four. -/
def maxHired (fleet : Nat) : Nat :=
  if 1 < fleet ∧ fleet < 4 then max 1 (fleet / 4) else fleet / 4

/-- Source: DL 92/2023 [corpo] art. 16 n.º 1 b) ii) (vigor 1900-01-01). "não ultrapasse 25 %". -/
def hiredCountOk (fleet hired : Nat) : Bool := decide (hired ≤ maxHired fleet)

theorem maxHired_mono (a b : Nat) (h : a ≤ b) : maxHired a ≤ maxHired b := by
  unfold maxHired
  have : a / 4 ≤ b / 4 := Nat.div_le_div_right h
  split <;> split <;> omega

/-- Without n.º 2 fleets of 2–3 could hire none; with it, exactly one. -/
theorem small_fleet_one : ∀ f, 1 < f → f < 4 → f / 4 = 0 ∧ maxHired f = 1 := by
  intro f h1 h2; unfold maxHired; simp [h1, h2]; omega

theorem fleet_one_none : maxHired 1 = 0 := by decide

/-! ## Art. 19 — coimas -/

/-- Offences of n.º 1 a)–p) and n.º 2 (parking). -/
inductive Offence
  | a | b | c | d | e | f | g | h | i | j | k | l | m | n | o | p | parking
  deriving DecidableEq, Repr

structure Frame where
  lo : Cents
  hi : Cents

/-- Source: DL 92/2023 [corpo] art. 19 n.º 1 (vigor 1900-01-01). n.º 2: frames in cents. n.º 1: natural persons
1 500–3 500 €, legal persons up to 40 000 € (minimum `colMin` not stated); parking: 60–150 € for both. -/
def frame (colMin : Cents) (legalPerson : Bool) : Offence → Frame
  | .parking => ⟨6000, 15000⟩
  | _ => if legalPerson then ⟨colMin, 4000000⟩ else ⟨150000, 350000⟩

/-- Source: DL 92/2023 [corpo] art. 19 n.º 1 b) (vigor 1900-01-01). Offence b): exercising before the 30 days
from the communication have elapsed. -/
def offenceB (delivery t : Date) : Bool := decide (t.toDays ≤ delivery.toDays + periodDays)

/-- Source: DL 92/2023 [corpo] art. 19 n.º 2 (vigor 1900-01-01). Parking offence = breach of art. 6 n.º 3. -/
def parkingOffence (hired onPublicRoad designatedPlace : Bool) : Bool :=
  !parkingLawful hired onPublicRoad designatedPlace

/-- Finding that depends on the reading: if the communication counts from its delivery, a late fee
payment opens a window where starting breaches art. 3 n.º 4 but is not offence b). No defect if it
is complete only with the payment. -/
theorem fee_gap_not_sanctioned :
    ∃ d p t : Date, mayStart d p t false = false ∧ offenceB d t = false := by
  refine ⟨⟨2024, 2, 1⟩, ⟨2024, 2, 20⟩, ⟨2024, 3, 5⟩, ?_⟩; decide

/-- In general: the gap is exactly the days after delivery+30 up to payment+30. -/
theorem fee_gap_iff (d p t : Date) :
    (mayStart d p t false = false ∧ offenceB d t = false) ↔
      (d.toDays + 30 < t.toDays ∧ t.toDays ≤ p.toDays + 30) := by
  unfold mayStart offenceB periodDays
  by_cases h1 : d.toDays + 30 < t.toDays <;> by_cases h2 : p.toDays + 30 < t.toDays <;>
    simp [h1, h2] <;> omega

/-- Legal persons have the higher maximum; but unless their minimum is ≥ 1 500 € they can be fined less than
any natural person. -/
theorem col_can_be_below_sing (colMin : Cents) (off : Offence) (ho : off ≠ .parking) :
    (frame colMin false off).hi < (frame colMin true off).hi ∧
    ((frame colMin true off).lo < (frame colMin false off).lo ↔ colMin < 150000) := by
  cases off <;> simp_all [frame]

/-! ## Art. 21 — accessory sanction -/

/-- Source: DL 92/2023 [corpo] art. 21 (vigor 1900-01-01). Interdiction of the activity, only for the lessor,
only together with an art. 19 coima, for at most two years (24 months); gravity is a judgment input. -/
def interdictionAllowed (isLessor coimaApplied seriousEnough : Bool) (months : Nat) : Bool :=
  isLessor && coimaApplied && seriousEnough && decide (months ≤ 24)

theorem no_interdiction_for_hirer (c s : Bool) (m : Nat) : interdictionAllowed false c s m = false := by
  simp [interdictionAllowed]

/-! ## Art. 23 — destination of the coimas -/

/-- Source: DL 92/2023 [corpo] art. 23 (vigor 1900-01-01). Shares in milli-percent: State 60 %, processing
entity 20 %, inspecting entity 20 %. -/
def shares : List Rate := [60000, 20000, 20000]

theorem shares_total : shares.foldl (· + ·) 0 = 100000 := by decide

/-! ## Arts. 30, 33 — transitional periods and effects -/

/-- Source: DL 92/2023 [corpo] art. 34 (vigor 1900-01-01). Entry into force the day after publication
(DR of 2023-10-12). -/
def entryIntoForce : Date := addDays ⟨2023, 10, 12⟩ 1

/-- Source: DL 92/2023 [corpo] art. 30 n.º 1 (vigor 1900-01-01). Holders of an alvará must comply (communication
and fee) within six months of entry into force. -/
def conformDeadline : Date := addMonths entryIntoForce 6

/-- Source: DL 92/2023 [corpo] art. 30 n.º 2 (vigor 1900-01-01). IMT publishes the list of alvará holders within
30 days. -/
def listDeadline : Date := addDays entryIntoForce 30

/-- Source: DL 92/2023 [corpo] art. 30 n.º 3 (vigor 1900-01-01). Copy of standard contracts to AMT "no mesmo
prazo": `nearest = true` reads the 30 days of n.º 2, otherwise the six months of n.º 1. -/
def amtDeadline (nearest : Bool) : Date := if nearest then listDeadline else conformDeadline

/-- Source: DL 92/2023 [corpo] art. 33 n.º 1 (vigor 1900-01-01). Effects 90 days after publication. -/
def effectsDate : Date := addDays ⟨2023, 10, 12⟩ 90

/-- Source: DL 92/2023 [corpo] art. 33 n.º 2 (vigor 1900-01-01). Art. 31 and art. 32 a) take effect on
2023-09-01. -/
def earlyEffectsDate : Date := ⟨2023, 9, 1⟩

theorem transitional_dates :
    entryIntoForce = ⟨2023, 10, 13⟩ ∧ listDeadline = ⟨2023, 11, 12⟩ ∧
    conformDeadline = ⟨2024, 4, 13⟩ ∧ effectsDate = ⟨2024, 1, 10⟩ := by decide +kernel

/-- The two readings of art. 30 n.º 3 differ by five months. -/
theorem amt_readings_differ : amtDeadline true = ⟨2023, 11, 12⟩ ∧ amtDeadline false = ⟨2024, 4, 13⟩ := by
  decide +kernel

/-- Art. 33 n.º 2 is retroactive; the art. 30 n.º 2 list is due before the decree produces effects. -/
theorem retroactive_effects :
    earlyEffectsDate < ⟨2023, 10, 12⟩ ∧ listDeadline < effectsDate := by decide +kernel

end Law.Acts.DL_92_2023.P007
