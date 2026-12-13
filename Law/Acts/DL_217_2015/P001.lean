import Law.Common

/-!
# DL 217/2015 (railway access and licensing): scope, definitions, financing, access to service facilities, licensing,
# network statements, infrastructure contract
(arts. 2, 3, 8, 9, 11, 13, 19, 20, 22, 23, 24, 27, 30)

## Articles formalized
2 (n.os 2-11: which provisions apply to which undertakings), 3 (alíneas mm, nn, oo, tt: high-speed, international freight,
international passenger, transit), 8 (n.os 4, 5: five-year balance, self-funding), 9 (n.os 1-4: which debts may be
carved out), 11 (limitation of the right of access: grounds, who may ask, one-month deadlines), 13 (n.os 3-6, 8, 11-13: service
facilities), 19 (integrity requirement with look-back windows), 20 (financial capacity), 22 (insurance, 10 000 000 EUR floor,
five-yearly review), 23 (licence validity, 5-year cap, 5 business days to report changes, lapse), 24 (revocation, suspension,
temporary licence), 27 (network statement: fee cap, languages, four-month lead), 30 (infrastructure contract: 5-year
minimum term, 30-day publication).

## Modelling choices and readings
* Dates: "no prazo de n dias" ends on `trigger + n` days (inclusive); months/years by `addMonths`/`addYears` (day clamped to
  month end). "Nos X anos anteriores ao pedido" is read as: the event date is on or before the application date and the
  application date is on or before event + X years.
* Business days (art. 13 n.º 6, art. 23 n.º 5): the statute does not define "dias úteis"; the calendar of non-working days is a
  parameter `isBusinessDay`. The count starts the day after the trigger.
* Art. 2: provisions are identified by `Prov` (chapter, article number, letter suffix 0 = none, 1 = A, ... 4 = D, optional
  paragraph). Chapter membership is supplied by the caller (the DB text of arts. 4-6 is not part of this batch). Facts such as
  "baixo volume de tráfego" are `Bool` inputs. Art. 2 n.º 8 and n.º 10 (the exemption also applies when the lines are used for the
  other kind of traffic) mean such use simply does not appear as a condition; n.º 12 (AMT may impose access requirements on excluded
  infrastructure) and n.º 1 (general scope) are not computed.
* Art. 2 n.º 2: for the chapter II exemption, the exception for undertakings under the control of another railway-service
  undertaking leaves arts. 4, 5 and 6 applicable and nothing else of chapter II.
* Art. 2 n.º 5: arts. 6 n.os 1 and 4, 10, 11, 12 and 28 remain applicable to shuttle-tunnel undertakings.
* Art. 3 mm): "separados pelo menos por uma distância superior a 200 km" is read as distance > 200 km; "circulam em média a tais
  velocidades" as average speed >= 250 km/h; the line must also be designed for >= 250 km/h.
* Art. 8 n.º 4: "equilíbrio" between revenue and costs is not defined. Main reading: revenue covers costs (>=). The strict reading
  (equality) is also defined; the five years run from a start date supplied by the caller; "condições normais" is a `Bool`.
* Art. 9: eligible debts are those contracted up to (inclusive) the earlier of the market-opening date and 2001-03-15, and only
  for public or State-controlled railway undertakings (n.º 4); the date comes from the statute, the market opening date is a parameter.
* Art. 19: grounds a), d), h) have no time window; b), c), e), f), g) have windows. Grounds a)-b), d) concern persons; c) concerns
  undertakings; e)-h) persons or undertakings. "Reconhecida gravidade" and "infração grave" are `Bool` inputs.
* Art. 20: n.º 1 states a sufficient proof; n.º 3 is read as overriding it (considerable or recurring arrears block the finding).
* Art. 22: the 10 000 000 EUR floor is n.º 2; specific higher amounts under n.º 3 are read as additional requirements (the
  required capital is the maximum), because n.º 2 says "em qualquer caso".
* Art. 24: revocation is permitted iff some ground of n.º 4 holds; suspension iff a ground holds and it is not grave enough to
  revoke (n.º 5). Whether a ground is "grave enough" is a `Bool` input. Grounds k) and l) are computed from dates, the other grounds are
  `Bool`s.
* Art. 27 n.º 6: "quatro meses antes do termo do prazo" is `deadline` minus four months (clamped to month end).

## Findings
None.

## Left out
Art. 2 n.os 1, 8, 10, 12; art. 3 all definitions other than mm), nn), oo), tt) (descriptive); art. 8 n.os 1-3; art. 9 plan content;
art. 11 n.os 7, 8 (judicial review, AMT regulation); art. 13 n.os 1, 2, 7, 9, 10 (non-discrimination, best efforts, AMT measures);
art. 20 n.os 2, 4 (documents); art. 22 n.º 5 (policy draft); art. 23 n.os 1, 2, 4; art. 24 n.os 1, 2, 9-11 (procedure);
art. 27 n.os 3-5, 7 (content); art. 30 n.os 1, 3-5, 7 (incentives, contract content).
-/

namespace Law.Acts.DL_217_2015.P001

open Law

/-! ## Helpers -/

/-- Date `k` years later; the day is clamped to the length of the target month. -/
def addYears (t : Date) (k : Nat) : Date :=
  ⟨t.y + k, t.m, min t.d (Date.daysInMonth (t.y + k) t.m)⟩

/-- Date `k` months later; the day is clamped to the length of the target month. -/
def addMonths (t : Date) (k : Nat) : Date :=
  let total := t.y * 12 + (t.m - 1) + k
  let y := total / 12
  let m := total % 12 + 1
  ⟨y, m, min t.d (Date.daysInMonth y m)⟩

/-- Date `k` months earlier; the day is clamped to the length of the target month. -/
def subMonths (t : Date) (k : Nat) : Date :=
  let total := t.y * 12 + (t.m - 1) - k
  let y := total / 12
  let m := total % 12 + 1
  ⟨y, m, min t.d (Date.daysInMonth y m)⟩

/-- Last day of a period of `n` days counted from `trigger`. -/
def lastDay (trigger : Date) (n : Nat) : Date := trigger.addDays n

/-- Walk forward day by day from `start`, counting down `n` business days (`fuel` bounds the walk). -/
def businessDaysAfterAux (isBusinessDay : Date → Bool) (start : Date) (n : Nat) : Nat → Date
  | 0 => start
  | fuel + 1 =>
    if n = 0 then start
    else
      let next := start.addDays 1
      businessDaysAfterAux isBusinessDay next (if isBusinessDay next then n - 1 else n) fuel

/-- The `n`-th business day after `trigger` (the trigger day itself is not counted). -/
def businessDaysAfter (isBusinessDay : Date → Bool) (trigger : Date) (n : Nat) : Date :=
  businessDaysAfterAux isBusinessDay trigger n (n * 400 + 400)

/-- `event` lies within the `k` years before `reference` (inclusive at both ends). -/
def withinYearsBefore (event reference : Date) (k : Nat) : Bool :=
  decide (event ≤ reference) && decide (reference ≤ addYears event k)

/-! ## Art. 2 — scope -/

/-- A provision of the decree-law: chapter, article number, letter suffix (0 none, 1 = A, ..., 4 = D) and optionally a paragraph. -/
structure Prov where
  chapter : Nat
  art : Nat
  suffix : Nat := 0
  num : Option Nat := none
  deriving DecidableEq, Repr

/-- The articles 7.º, 7.º-A, 7.º-B, 7.º-C, 7.º-D. -/
def isArt7Family (p : Prov) : Bool := p.art == 7 && p.suffix ≤ 4

/-- The articles 7.º, 7.º-A, 7.º-B, 7.º-C, 7.º-D and 8.º. -/
def isArt7to8 (p : Prov) : Bool := isArt7Family p || (p.art == 8 && p.suffix == 0)

/-- Facts about an undertaking, a line or a service that decide which exclusions of art. 2 apply. -/
structure ScopeFacts where
  /-- n.º 2: only urban, suburban or regional services on autonomous local/regional networks or networks exclusively for such services. -/
  onlyLocalUrbanRegionalServices : Bool := false
  /-- n.º 2: under direct or indirect control of an undertaking providing other (non urban/suburban/regional) rail services. -/
  controlledByOtherRailServices : Bool := false
  /-- n.º 3 a): only passenger services on autonomous local and regional infrastructure. -/
  onlyPassengerOnAutonomousLocalRegional : Bool := false
  /-- n.º 3 b): only freight on private infrastructure used exclusively by its owner for its own freight. -/
  onlyOwnFreightOnPrivateInfra : Bool := false
  /-- n.º 4: private infrastructure reserved to its owner for its own freight activities. -/
  privateInfraReservedToOwner : Bool := false
  /-- n.º 5: only road-vehicle shuttle services through undersea tunnels. -/
  onlyRoadVehicleTunnelShuttle : Bool := false
  /-- n.º 6: low-traffic local line. -/
  lowTrafficLocalLine : Bool := false
  /-- n.º 6: length of the line in km. -/
  lineLengthKm : Nat := 0
  /-- n.º 6: used for freight between a main line and origin/destination points along it. -/
  usedForFreightFromMainLine : Bool := false
  /-- n.º 6: managed by an entity other than the infrastructure manager. -/
  managedByOtherThanManager : Bool := false
  /-- n.º 6 a): used by a single freight operator. -/
  singleFreightOperator : Bool := false
  /-- n.º 6 b): essential functions exercised by a body not controlled by railway undertakings. -/
  essentialFunctionsByUncontrolledBody : Bool := false
  /-- n.º 7: an applicant has requested capacity for freight services on those lines. -/
  applicantRequestedFreightCapacity : Bool := false
  /-- n.º 9: regional low-traffic network managed by an entity other than the infrastructure manager. -/
  regionalLowTrafficNetwork : Bool := false
  /-- n.º 9: used for regional passenger services by a single railway undertaking independent of freight undertakings and not the incumbent. -/
  singleIndependentNonIncumbentPassengerRU : Bool := false
  /-- n.º 9: an applicant has requested capacity for passenger services on the network. -/
  applicantRequestedPassengerCapacity : Bool := false
  /-- n.º 11: passenger service exclusively for tourist or historical purposes. -/
  touristOrHistoricalOnly : Bool := false
  deriving Repr

/-- The conditions of n.º 6 for a freight line to be exempt from arts. 7 to 8. -/
def line6 (f : ScopeFacts) : Bool :=
  f.lowTrafficLocalLine && decide (f.lineLengthKm ≤ 100) && f.usedForFreightFromMainLine && f.managedByOtherThanManager &&
    (f.singleFreightOperator || f.essentialFunctionsByUncontrolledBody)

/-- Source: DL 217/2015 [decreto] art. 2 n.º 2 (vigor 2026-11-12). Chapter II does not apply to undertakings that only run local urban,
suburban or regional services, except that, if controlled by an undertaking with other rail services, arts. 4, 5 and 6 still apply. -/
def excludedByN2 (f : ScopeFacts) (p : Prov) : Bool :=
  f.onlyLocalUrbanRegionalServices && p.chapter == 2 &&
    !(f.controlledByOtherRailServices && (p.art == 4 || p.art == 5 || p.art == 6) && p.suffix == 0)

/-- Source: DL 217/2015 [decreto] art. 2 n.º 3 (vigor 2026-11-12). Chapter III does not apply to undertakings that only run passenger
services on autonomous local/regional infrastructure, or only freight on private infrastructure for the owner's own transport. -/
def excludedByN3 (f : ScopeFacts) (p : Prov) : Bool :=
  (f.onlyPassengerOnAutonomousLocalRegional || f.onlyOwnFreightOnPrivateInfra) && p.chapter == 3

/-- Source: DL 217/2015 [decreto] art. 2 n.º 4 (vigor 2026-11-12). Arts. 7 to 7-D, 8, 13 and chapter IV do not apply to private
infrastructure reserved to its owner for his own freight activities. -/
def excludedByN4 (f : ScopeFacts) (p : Prov) : Bool :=
  f.privateInfraReservedToOwner && (isArt7to8 p || (p.art == 13 && p.suffix == 0) || p.chapter == 4)

/-- Source: DL 217/2015 [decreto] art. 2 n.º 5 (vigor 2026-11-12). For undertakings that only run road-vehicle shuttle services through
undersea tunnels, the decree-law applies only through arts. 6 n.os 1 and 4, 10, 11, 12 and 28. -/
def excludedByN5 (f : ScopeFacts) (p : Prov) : Bool :=
  f.onlyRoadVehicleTunnelShuttle &&
    !((p.art == 6 && p.suffix == 0 && (p.num == some 1 || p.num == some 4)) ||
      ((p.art == 10 || p.art == 11 || p.art == 12 || p.art == 28) && p.suffix == 0))

/-- Source: DL 217/2015 [decreto] art. 2 n.º 6 (vigor 2026-11-12). Arts. 7 to 7-D and 8 do not apply to qualifying low-traffic freight lines. -/
def excludedByN6 (f : ScopeFacts) (p : Prov) : Bool := line6 f && isArt7to8 p

/-- Source: DL 217/2015 [decreto] art. 2 n.º 7 (vigor 2026-11-12). Arts. 7 to 7-D, 8 and chapter IV do not apply to the single freight
operator until an applicant requests capacity for freight on the n.º 6 lines. -/
def excludedByN7 (f : ScopeFacts) (p : Prov) : Bool :=
  line6 f && f.singleFreightOperator && !f.applicantRequestedFreightCapacity && (isArt7to8 p || p.chapter == 4)

/-- Source: DL 217/2015 [decreto] art. 2 n.º 9 (vigor 2026-11-12). Arts. 7 to 7-D (not 8) do not apply to regional low-traffic networks
used by a single independent non-incumbent passenger undertaking, until an applicant requests passenger capacity. -/
def excludedByN9 (f : ScopeFacts) (p : Prov) : Bool :=
  f.regionalLowTrafficNetwork && f.managedByOtherThanManager && f.singleIndependentNonIncumbentPassengerRU &&
    !f.applicantRequestedPassengerCapacity && isArt7Family p

/-- Source: DL 217/2015 [decreto] art. 2 n.º 11 (vigor 2026-11-12). Exclusively tourist or historical passenger services are outside
the scope of the whole decree-law (their vehicles still owe the national safety rules, which are not modelled here). -/
def excludedByN11 (f : ScopeFacts) : Bool := f.touristOrHistoricalOnly

/-- Source: DL 217/2015 [decreto] art. 2 n.os 2-7, 9, 11 (vigor 2026-11-12). Whether provision `p` applies to the situation `f`
(true unless some exclusion of art. 2 removes it). -/
def applies (f : ScopeFacts) (p : Prov) : Bool :=
  !(excludedByN11 f || excludedByN2 f p || excludedByN3 f p || excludedByN4 f p || excludedByN5 f p ||
    excludedByN6 f p || excludedByN7 f p || excludedByN9 f p)

/-- Tourist and historical services are outside the whole decree-law, for every provision. -/
theorem tourist_excludes_everything (f : ScopeFacts) (h : f.touristOrHistoricalOnly = true) (p : Prov) :
    applies f p = false := by
  simp [applies, excludedByN11, h]

/-- An 80 km low-traffic freight line managed by someone other than the manager and used by a single freight operator. -/
def example6 : ScopeFacts :=
  { lowTrafficLocalLine := true, lineLengthKm := 80, usedForFreightFromMainLine := true,
    managedByOtherThanManager := true, singleFreightOperator := true }

/-- A freight line under n.º 6 stays exempt from art. 7 after a freight applicant appears, but chapter IV then applies again
(n.º 7 only suspends the chapter IV exemption until the request). -/
theorem line6_after_request :
    let f : ScopeFacts := { example6 with applicantRequestedFreightCapacity := true }
    applies f ⟨4, 7, 0, none⟩ = false ∧ applies f ⟨4, 40, 0, none⟩ = true := by decide

/-- Before the request, the single freight operator is also outside chapter IV (n.º 7). -/
theorem line6_before_request :
    let f : ScopeFacts := example6
    applies f ⟨4, 7, 0, none⟩ = false ∧ applies f ⟨4, 40, 0, none⟩ = false := by decide

/-- The passenger-network exemption (n.º 9) covers arts. 7 to 7-D but, unlike n.º 6, not art. 8 nor chapter IV. -/
theorem n9_does_not_cover_art8_or_chapter4 :
    let f : ScopeFacts := { regionalLowTrafficNetwork := true, managedByOtherThanManager := true, singleIndependentNonIncumbentPassengerRU := true }
    applies f ⟨2, 7, 3, none⟩ = false ∧ applies f ⟨2, 8, 0, none⟩ = true ∧ applies f ⟨4, 40, 0, none⟩ = true := by decide

/-- A line of exactly 100 km is still within n.º 6 ("não superior a 100 km"); 101 km is not. -/
theorem line6_length_boundary :
    line6 { example6 with lineLengthKm := 100 } = true ∧ line6 { example6 with lineLengthKm := 101 } = false := by decide

/-- Shuttle-tunnel undertakings remain bound only by the listed provisions. -/
theorem tunnel_shuttle_only_listed :
    let f : ScopeFacts := { onlyRoadVehicleTunnelShuttle := true }
    applies f ⟨2, 6, 0, some 1⟩ = true ∧ applies f ⟨2, 6, 0, some 2⟩ = false ∧ applies f ⟨2, 28, 0, none⟩ = true ∧
    applies f ⟨2, 8, 0, none⟩ = false := by decide

/-- A local-services undertaking under outside control keeps arts. 4-6 of chapter II only. -/
theorem n2_controlled_keeps_independence_rules :
    let f : ScopeFacts := { onlyLocalUrbanRegionalServices := true, controlledByOtherRailServices := true }
    applies f ⟨2, 5, 0, none⟩ = true ∧ applies f ⟨2, 13, 0, none⟩ = false := by decide

/-! ## Art. 3 — definitions with a decidable test -/

/-- Source: DL 217/2015 [decreto] art. 3 al. mm) (vigor 2019-01-01). High-speed passenger service: no intermediate stops between two
places more than 200 km apart, on lines specially built for high speed designed for speeds generally >= 250 km/h, run at an
average of at least 250 km/h. -/
def isHighSpeedService (noIntermediateStops : Bool) (distanceKm : Nat) (speciallyBuiltLine : Bool) (designSpeedKmh avgSpeedKmh : Nat) : Bool :=
  noIntermediateStops && decide (200 < distanceKm) && speciallyBuiltLine && decide (250 ≤ designSpeedKmh) && decide (250 ≤ avgSpeedKmh)

/-- Source: DL 217/2015 [decreto] art. 3 al. nn) (vigor 2019-01-01). International freight service: the composition crosses at least one
Member State border and every wagon crosses at least one border (`wagonCrosses` has one entry per wagon). -/
def isInternationalFreight (compositionCrossesBorder : Bool) (wagonCrosses : List Bool) : Bool :=
  compositionCrossesBorder && wagonCrosses.all id

/-- Source: DL 217/2015 [decreto] art. 3 al. oo) (vigor 2019-01-01). International passenger service: the composition crosses at least one
border, its main purpose is carrying passengers between stations in different Member States, and every carriage crosses a border. -/
def isInternationalPassenger (compositionCrossesBorder mainPurposeBetweenMemberStates : Bool) (carriageCrosses : List Bool) : Bool :=
  compositionCrossesBorder && mainPurposeBetweenMemberStates && carriageCrosses.all id

/-- Source: DL 217/2015 [decreto] art. 3 al. tt) (vigor 2019-01-01). Transit: crossing EU territory without loading or unloading goods
or passengers. -/
def isTransit (crossesEUTerritory loadsOrUnloads : Bool) : Bool := crossesEUTerritory && !loadsOrUnloads

/-- A service at exactly 200 km is not high speed (the text says "superior a 200 km"). -/
theorem highSpeed_distance_cliff :
    isHighSpeedService true 200 true 300 260 = false ∧ isHighSpeedService true 201 true 300 260 = true := by decide

/-- An international freight composition in which one wagon never crosses a border is not international. -/
theorem freight_all_wagons_must_cross : isInternationalFreight true [true, false] = false := by decide

/-! ## Art. 8 -/

/-- Source: DL 217/2015 [decreto] art. 8 n.º 4 (vigor 2019-01-01). Main reading of "equilíbrio": the sum of the four revenue
sources (fees, commercial surpluses, private non-refundable income, State funding incl. advances) covers the costs. -/
def balanced (revenueFees surplusesOtherActivities privateNonRefundable stateFunding costs : Cents) : Bool :=
  decide (costs ≤ revenueFees + surplusesOtherActivities + privateNonRefundable + stateFunding)

/-- Source: DL 217/2015 [decreto] art. 8 n.º 4 (vigor 2019-01-01). Strict reading of "equilíbrio": revenue equals costs. -/
def balancedStrict (revenue costs : Cents) : Bool := decide (revenue = costs)

/-- Source: DL 217/2015 [decreto] art. 8 n.º 4 (vigor 2019-01-01). Last day of the period of at most five years in which the manager's
accounts must show the balance, counted from `start`. -/
def balanceDeadline (start : Date) : Date := addYears start 5

/-- Source: DL 217/2015 [decreto] art. 8 n.º 4 (vigor 2019-01-01). Breach: in normal conditions, the five years have run (today is after
the deadline) and the accounts are not balanced. -/
def balanceBreached (normalConditions : Bool) (start today : Date) (isBalanced : Bool) : Bool :=
  normalConditions && decide (balanceDeadline start < today) && !isBalanced

/-- Source: DL 217/2015 [decreto] art. 8 n.º 5 (vigor 2019-01-01). The AMT may require the manager to balance its accounts without public
funding when rail transport is able to compete with other modes (within the charging rules of arts. 31 and 32). -/
def amtMayRequireNoPublicFunding (railCanCompete : Bool) : Bool := railCanCompete

/-- Strict balance implies the covering reading when revenue is the sum of the four sources. -/
theorem strict_implies_covering (a b c d costs : Cents) (h : balancedStrict (a + b + c + d) costs = true) :
    balanced a b c d costs = true := by
  simp only [balancedStrict, balanced, decide_eq_true_eq] at h ⊢
  exact Int.le_of_eq h.symm

/-- The covering and strict readings differ exactly when revenue exceeds costs: a surplus is balanced on the first, not on the second. -/
theorem balance_readings_differ : balanced 100 0 0 0 50 = true ∧ balancedStrict 100 50 = false := by decide

/-! ## Art. 9 -/

/-- The date 2001-03-15 fixed by art. 9 n.os 3 and 4. -/
def debtCutoff : Date := ⟨2001, 3, 15⟩

/-- Source: DL 217/2015 [decreto] art. 9 n.os 3, 4 (vigor 1900-01-01). The last contracting date of debts that may be included in the
financial recovery plan: the market-opening date, and in any case no later than 2001-03-15. -/
def debtEligibilityLimit (marketOpening : Date) : Date := if marketOpening ≤ debtCutoff then marketOpening else debtCutoff

/-- Source: DL 217/2015 [decreto] art. 9 n.os 1-4 (vigor 1900-01-01). A loan (or its interest) may be included in the recovery plan and its
service carved out iff the borrower is a public or State-controlled railway undertaking and the loan was contracted on or before the
eligibility limit. -/
def debtEligible (publicOrStateControlled : Bool) (contracted marketOpening : Date) : Bool :=
  publicOrStateControlled && decide (contracted ≤ debtEligibilityLimit marketOpening)

/-- No eligible debt was contracted after 2001-03-15, whatever the market opening date. -/
theorem debtEligible_not_after_cutoff (pub : Bool) (c m : Date) (h : debtEligible pub c m = true) : c ≤ debtCutoff := by
  unfold debtEligible debtEligibilityLimit at h
  simp only [Bool.and_eq_true, decide_eq_true_eq] at h
  obtain ⟨_, h2⟩ := h
  split at h2
  · rename_i h3
    exact Nat.le_trans h2 h3
  · exact h2

/-! ## Art. 11 -/

/-- Parties that may request or ask for review in art. 11. -/
inductive Party where
  | competentTransportAuthority
  | imt
  | infrastructureManager
  | executingRailwayUndertaking
  | requestingRailwayUndertaking
  deriving DecidableEq, Repr

/-- Source: DL 217/2015 [decreto] art. 11 n.º 1 (vigor 2019-01-01). The AMT may limit the right of access to passenger services between
a given origin and destination when they are covered by one or more public service contracts and the exercise of the right may
compromise their economic balance (the latter as found by the objective analysis of n.º 2). -/
def mayLimitAccess (coveredByPublicServiceContract economicBalanceCompromised : Bool) : Bool :=
  coveredByPublicServiceContract && economicBalanceCompromised

/-- Source: DL 217/2015 [decreto] art. 11 n.º 2 (vigor 2019-01-01). Who may ask the AMT for the economic analysis: the authority that
awarded the contract, the IMT, the infrastructure manager and the undertaking executing the contract (not the applicant). -/
def mayRequestAnalysis : Party → Bool
  | .competentTransportAuthority => true
  | .imt => true
  | .infrastructureManager => true
  | .executingRailwayUndertaking => true
  | .requestingRailwayUndertaking => false

/-- Source: DL 217/2015 [decreto] art. 11 n.os 3, 4 (vigor 2019-01-01). Last day for the AMT to start consulting all relevant parties:
one month from receipt of the request for information (n.os 3 and 4 state the same deadline). -/
def consultationStartDeadline (receipt : Date) : Date := addMonths receipt 1

/-- Source: DL 217/2015 [decreto] art. 11 n.º 5 (vigor 2019-01-01). Who may ask for review of the AMT decision: the competent authority,
the manager, the executing undertaking and the undertaking requesting access (not the IMT). -/
def mayRequestReview : Party → Bool
  | .competentTransportAuthority => true
  | .imt => false
  | .infrastructureManager => true
  | .executingRailwayUndertaking => true
  | .requestingRailwayUndertaking => true

/-- Source: DL 217/2015 [decreto] art. 11 n.º 5 (vigor 2019-01-01). Last day to ask for review of the decision: one month from notification. -/
def reviewDeadline (notification : Date) : Date := addMonths notification 1

/-- Source: DL 217/2015 [decreto] art. 11 n.º 5 (vigor 2019-01-01). A review request filed on `filed` is in time. -/
def reviewInTime (notification filed : Date) : Bool := decide (filed ≤ reviewDeadline notification)

/-- Source: DL 217/2015 [decreto] art. 11 n.º 6 (vigor 2019-01-01). If the AMT finds the economic balance at risk it must indicate the
changes to the planned passenger service needed to grant the access right. -/
def mustIndicateChanges (economicBalanceAtRisk : Bool) : Bool := economicBalanceAtRisk

/-- The IMT may trigger the analysis (n.º 2 b)) but may not ask for review of the result (n.º 5), whereas the undertaking that
requests access may do the reverse. Both asymmetries follow from the lists as written. -/
theorem imt_asymmetry : mayRequestAnalysis .imt = true ∧ mayRequestReview .imt = false ∧
    mayRequestAnalysis .requestingRailwayUndertaking = false ∧ mayRequestReview .requestingRailwayUndertaking = true := by decide

/-- A request received on 31 January is answered by consultation starting at the latest on the last day of February. -/
theorem consultation_clamped : consultationStartDeadline ⟨2025, 1, 31⟩ = ⟨2025, 2, 28⟩ := by decide

/-! ## Art. 13 -/

/-- Source: DL 217/2015 [decreto] art. 13 n.º 6 (vigor 1900-01-01). Last day of the 15-business-day response period for a request for
access to a service facility, counted from the request (the calendar of business days is a parameter). -/
def responseDeadline (isBusinessDay : Date → Bool) (request : Date) : Date := businessDaysAfter isBusinessDay request 15

/-- Source: DL 217/2015 [decreto] art. 13 n.º 6 (vigor 1900-01-01). A request may be refused only if viable alternatives exist (same or
alternative route, economically acceptable conditions). -/
def mayRefuse (viableAlternativeExists : Bool) : Bool := viableAlternativeExists

/-- Source: DL 217/2015 [decreto] art. 13 n.º 3 (vigor 1900-01-01). The facility operator must be organisationally and decision-wise
independent when the facility is one of al. a), b), c), d), g), i) of annex II n.º 2 and the operator is controlled by an entity or
undertaking that also is active and holds a dominant position in the national rail transport markets served by the facility. -/
def mustBeIndependent (annexIIItem : Char) (controlledByDominantRailEntity : Bool) : Bool :=
  ['a', 'b', 'c', 'd', 'g', 'i'].contains annexIIItem && controlledByDominantRailEntity

/-- Source: DL 217/2015 [decreto] art. 13 n.º 4 (vigor 1900-01-01). Separate accounts (balance sheets and income statements) are required
for every service facility of annex II n.º 2 whose operator is controlled by such an entity (any item, unlike n.º 3). -/
def mustHaveSeparateAccounts (isAnnexIIItem2Facility controlledByEntity : Bool) : Bool := isAnnexIIItem2Facility && controlledByEntity

/-- Source: DL 217/2015 [decreto] art. 13 n.º 5 (vigor 1900-01-01). If the facility is run by, or controlled by, an infrastructure manager,
compliance with n.os 3 and 4 is deemed shown by compliance with art. 7. -/
def n34DeemedMet (runOrControlledByManager art7Complied : Bool) : Bool := runOrControlledByManager && art7Complied

/-- Source: DL 217/2015 [decreto] art. 13 n.º 8 (vigor 1900-01-01). A refusal by an operator subject to n.º 3 must be justified in writing
and indicate viable alternatives in other facilities; `ok` iff the operator is not under n.º 3 or both were done. -/
def refusalFormOk (operatorUnderN3 justifiedInWriting indicatedAlternatives : Bool) : Bool :=
  !operatorUnderN3 || (justifiedInWriting && indicatedAlternatives)

/-- Source: DL 217/2015 [decreto] art. 13 n.º 11 (vigor 1900-01-01). The owner must publicly announce that the facility is available for
lease when it has been inactive for at least two consecutive years, railway undertakings showed interest based on proven needs, and the
operator has not shown that a conversion process preventing any railway use is under way. -/
def mustAnnounceLease (inactiveSince today : Date) (interestShown conversionProven : Bool) : Bool :=
  decide (addYears inactiveSince 2 ≤ today) && interestShown && !conversionProven

/-- Source: DL 217/2015 [decreto] art. 13 n.os 12, 13 (vigor 1900-01-01). Additional services (annex II n.º 3) must be supplied to any
requesting undertaking without discrimination; ancillary services (n.º 4) need not be supplied, but if supplied to third parties they
must be supplied to any requesting railway undertaking. -/
def mustSupplyService (additionalService suppliesToThirdParties : Bool) : Bool := additionalService || suppliesToThirdParties

/-- Independence (n.º 3) is required only for the listed items, but separate accounts (n.º 4) for all of them: item `e` is a gap
between the two paragraphs. -/
theorem independence_narrower_than_accounts :
    mustBeIndependent 'e' true = false ∧ mustHaveSeparateAccounts true true = true := by decide

/-- With a weekday-only calendar (Mon-Fri) a request on Friday 2026-12-04 must be answered by Friday 2026-12-25 (15 business days; no
holidays modelled). -/
theorem response_example :
    responseDeadline (fun d => d.weekday < 5) ⟨2026, 12, 4⟩ = ⟨2026, 12, 25⟩ := by
  decide +kernel

/-! ## Art. 19 -/

/-- Facts about one person or undertaking for the integrity test; each date is the date of the event, if any. -/
structure IntegrityFacts where
  isCompany : Bool
  /-- al. a): declared bankrupt, or responsible for the bankruptcy of a company controlled or managed, by final judgment (no time limit). -/
  bankruptByFinalJudgment : Bool := false
  /-- al. b): managed a company whose bankruptcy was suspended or avoided by composition or restructuring; date of that event. -/
  managedRescuedCompany : Option Date := none
  /-- al. c): the company itself had its bankruptcy suspended or avoided; date of that event. -/
  ownRescue : Option Date := none
  /-- al. d): final conviction for abuse of trust, fraud, etc. (no time limit). -/
  convictedListedCrimes : Bool := false
  /-- al. e): final conviction for a railway administrative offence of recognised gravity; date. -/
  railwayOffence : Option Date := none
  /-- al. f): final conviction for a very serious labour administrative offence; date. -/
  labourOffence : Option Date := none
  /-- al. g): final conviction for a customs infraction; date. -/
  customsOffence : Option Date := none
  /-- al. g): intends to carry cross-border freight subject to customs legislation. -/
  crossBorderFreightIntent : Bool := false
  /-- al. h): final conviction for a serious breach of binding collective agreements (no time limit). -/
  collectiveAgreementBreach : Bool := false

/-- Source: DL 217/2015 [decreto] art. 19 n.º 2 (vigor 2019-01-01). The person or undertaking is not considered of good standing, given
the date of the licence application. -/
def notIntegrity (x : IntegrityFacts) (application : Date) : Bool :=
  let inWindow (o : Option Date) (k : Nat) : Bool :=
    match o with
    | some d => withinYearsBefore d application k
    | none => false
  x.bankruptByFinalJudgment ||
  (!x.isCompany && inWindow x.managedRescuedCompany 2) ||
  (x.isCompany && inWindow x.ownRescue 5) ||
  (!x.isCompany && x.convictedListedCrimes) ||
  inWindow x.railwayOffence 1 ||
  inWindow x.labourOffence 2 ||
  (x.crossBorderFreightIntent && inWindow x.customsOffence 5) ||
  x.collectiveAgreementBreach

/-- Source: DL 217/2015 [decreto] art. 19 n.º 1 (vigor 2019-01-01). The integrity requirement is met only if the undertaking and every
person responsible for its management (administrators, directors, managers) pass the test. -/
def integrityRequirementMet (company : IntegrityFacts) (managers : List IntegrityFacts) (application : Date) : Bool :=
  !notIntegrity company application && managers.all (fun m => !notIntegrity m application)

/-- A rescued company is barred for five years but a manager of a rescued company for only two. -/
theorem rescue_window_gap :
    let application : Date := ⟨2026, 6, 1⟩
    let event : Date := ⟨2023, 6, 1⟩
    notIntegrity { isCompany := true, ownRescue := some event } application = true ∧
    notIntegrity { isCompany := false, managedRescuedCompany := some event } application = false := by decide

/-- The railway-offence window is one year inclusive: an offence exactly one year before is caught, one day earlier is not. -/
theorem railway_offence_window :
    notIntegrity { isCompany := true, railwayOffence := some ⟨2025, 6, 1⟩ } ⟨2026, 6, 1⟩ = true ∧
    notIntegrity { isCompany := true, railwayOffence := some ⟨2025, 5, 31⟩ } ⟨2026, 6, 1⟩ = false := by decide

/-- An offence after the application date is outside every look-back window. -/
theorem future_event_not_counted (k : Nat) (e a : Date) (h : a < e) : withinYearsBefore e a k = false := by
  have : ¬ (e ≤ a) := by
    intro h'
    exact absurd (Nat.lt_of_lt_of_le h h') (Nat.lt_irrefl _)
  simp [withinYearsBefore, this]

/-- Customs convictions only matter for undertakings intending cross-border customs freight. -/
theorem customs_needs_intent :
    notIntegrity { isCompany := true, customsOffence := some ⟨2025, 1, 1⟩ } ⟨2026, 1, 1⟩ = false ∧
    notIntegrity { isCompany := true, customsOffence := some ⟨2025, 1, 1⟩, crossBorderFreightIntent := true } ⟨2026, 1, 1⟩ = true := by
  decide

/-! ## Art. 20 -/

/-- Source: DL 217/2015 [decreto] art. 20 n.os 1, 3 (vigor 1900-01-01). Financial capacity is met iff the applicant proves it can meet its
actual and potential obligations over 12 months on realistic forecasts, and there are no considerable or recurring arrears in taxes or
social security contributions arising from its activity (n.º 3 overrides n.º 1). -/
def financialCapacityMet (provesObligationsCovered12Months considerableOrRecurringArrears : Bool) : Bool :=
  provesObligationsCovered12Months && !considerableOrRecurringArrears

/-- Arrears defeat the finding whatever else is proved. -/
theorem arrears_defeat_capacity (b : Bool) : financialCapacityMet b true = false := by
  simp [financialCapacityMet]

/-! ## Art. 22 -/

/-- Source: DL 217/2015 [decreto] art. 22 n.º 2 (vigor 1900-01-01). Minimum compulsory insured capital: 10 000 000 EUR, in cents. -/
def minInsuredCapital : Cents := 1000000000

/-- Source: DL 217/2015 [decreto] art. 22 n.os 2, 3 (vigor 1900-01-01). Required capital: at least 10 000 000 EUR, and at least any higher
amount set by the IMT board for specific risks (read as additional requirements). -/
def requiredCapital (specificAmounts : List Cents) : Cents := specificAmounts.foldl max minInsuredCapital

/-- Source: DL 217/2015 [decreto] art. 22 n.os 1, 2 (vigor 1900-01-01). The insurance complies iff liability risks are covered and the
insured capital reaches the requirement. -/
def insuranceCompliant (coversRisks : Bool) (insured : Cents) (specificAmounts : List Cents) : Bool :=
  coversRisks && decide (requiredCapital specificAmounts ≤ insured)

/-- Source: DL 217/2015 [decreto] art. 22 n.º 4 (vigor 1900-01-01). The amounts must be reviewed every five years (harmonised consumer
price index as reference): date of the next review. -/
def nextReview (lastReview : Date) : Date := addYears lastReview 5

/-- The requirement never falls below 10 000 000 EUR, whatever the IMT sets (the foldl starts at the floor). -/
theorem requiredCapital_ge_min (l : List Cents) : minInsuredCapital ≤ requiredCapital l := by
  unfold requiredCapital
  suffices h : ∀ (acc : Cents), acc ≤ l.foldl max acc by exact h _
  induction l with
  | nil => intro acc; exact Int.le_refl _
  | cons x xs ih => intro acc; exact Int.le_trans (Int.le_max_left acc x) (ih (max acc x))

/-- 9 999 999.99 EUR is not enough; 10 000 000 EUR is. -/
theorem insurance_floor_cliff :
    insuranceCompliant true 999999999 [] = false ∧ insuranceCompliant true 1000000000 [] = true := by decide

/-! ## Art. 23 -/

/-- Source: DL 217/2015 [decreto] art. 23 n.º 3 (vigor 2019-01-01). A licence is issued for at most five years (renewable): the latest
possible expiry. -/
def latestExpiry (issued : Date) : Date := addYears issued 5

/-- Source: DL 217/2015 [decreto] art. 23 n.º 3 (vigor 2019-01-01). The validity period set in a licence respects the five-year cap. -/
def validityRespectsCap (issued expiry : Date) : Bool := decide (expiry ≤ latestExpiry issued)

/-- Source: DL 217/2015 [decreto] art. 23 n.º 5 (vigor 2019-01-01). Last day to tell the IMT of any change that may affect the
requirements: five business days from the day the change is verified. -/
def changeReportDeadline (isBusinessDay : Date → Bool) (change : Date) : Date := businessDaysAfter isBusinessDay change 5

/-- Source: DL 217/2015 [decreto] art. 23 n.º 6 (vigor 2019-01-01). The licence lapses on expiry of its term, on renunciation by the
holder, or on dissolution of the company. -/
def licenceLapses (today expiry : Date) (renounced dissolved : Bool) : Bool :=
  decide (expiry < today) || renounced || dissolved

/-- Source: DL 217/2015 [decreto] art. 23 n.os 1, 2 (vigor 2019-01-01). A licence is valid in Portugal if issued by the IMT or by the
competent authority of another Member State. -/
def licenceValidInPortugal (issuedByIMT issuedByOtherMemberState : Bool) : Bool := issuedByIMT || issuedByOtherMemberState

/-- Source: DL 217/2015 [decreto] art. 23 n.º 4 (vigor 2019-01-01). Renewal depends on verification of the same requirements as issue. -/
def renewalGranted (requirementsMet : Bool) : Bool := requirementsMet

/-- A licence of exactly five years passes, one day more does not. -/
theorem cap_boundary :
    validityRespectsCap ⟨2026, 1, 1⟩ ⟨2031, 1, 1⟩ = true ∧ validityRespectsCap ⟨2026, 1, 1⟩ ⟨2031, 1, 2⟩ = false := by decide

/-! ## Art. 24 -/

/-- Revocation grounds of art. 24 n.º 4 al. a) to m); the time-based al. k) and l) are in `LicenceFacts`. -/
structure LicenceFacts where
  falseStatements : Bool := false
  rescuedWithoutRealisticRecovery : Bool := false
  companyChangesEndangerSafety : Bool := false
  supervenientNonCompliance7to10 : Bool := false
  noFinancialCapacityDocuments : Bool := false
  unauthorisedInsuranceChange : Bool := false
  rollingStockSafetyConditionsBreached : Bool := false
  seriousMaintenanceFailures : Bool := false
  breachOfDutyToInform : Bool := false
  obstructionOfSupervision : Bool := false
  /-- al. k): date on which the company ceased activity, if it did. -/
  activityCeasedOn : Option Date := none
  /-- al. l): date of issue, and whether an extension of the six months was requested from the IMT. -/
  issuedOn : Option Date := none
  extensionRequested : Bool := false
  /-- al. l): the company has started activity since issue. -/
  hasOperated : Bool := false
  breachOfInternationalOrNationalRules : Bool := false

/-- Source: DL 217/2015 [decreto] art. 24 n.º 4 (vigor 2026-11-12). Some ground for revocation exists on `today`. In al. k) activity ceased
for more than six months; in al. l) six months passed since issue with no activity and no extension request. -/
def revocationGround (f : LicenceFacts) (today : Date) : Bool :=
  f.falseStatements || f.rescuedWithoutRealisticRecovery || f.companyChangesEndangerSafety ||
  f.supervenientNonCompliance7to10 || f.noFinancialCapacityDocuments || f.unauthorisedInsuranceChange ||
  f.rollingStockSafetyConditionsBreached || f.seriousMaintenanceFailures || f.breachOfDutyToInform ||
  f.obstructionOfSupervision ||
  (match f.activityCeasedOn with
   | some d => decide (addMonths d 6 < today)
   | none => false) ||
  (match f.issuedOn with
   | some d => !f.hasOperated && !f.extensionRequested && decide (addMonths d 6 < today)
   | none => false) ||
  f.breachOfInternationalOrNationalRules

/-- Source: DL 217/2015 [decreto] art. 24 n.os 4, 5 (vigor 2026-11-12). The IMT may revoke iff a ground of n.º 4 exists. -/
def mayRevoke (f : LicenceFacts) (today : Date) : Bool := revocationGround f today

/-- Source: DL 217/2015 [decreto] art. 24 n.º 5 (vigor 2026-11-12). The IMT may suspend when a ground exists but is not grave enough to
determine revocation. -/
def maySuspend (f : LicenceFacts) (today : Date) (graveEnoughToRevoke : Bool) : Bool :=
  revocationGround f today && !graveEnoughToRevoke

/-- Source: DL 217/2015 [decreto] art. 24 n.º 3 (vigor 2026-11-12). A temporary licence may be issued only after suspension or revocation
for supervenient lack of financial capacity, for at most six months: its latest expiry. -/
def temporaryLicenceLatestExpiry (issued : Date) : Date := addMonths issued 6

/-- Source: DL 217/2015 [decreto] art. 24 n.º 3 (vigor 2026-11-12). Conditions for a temporary licence of the given duration. -/
def temporaryLicenceAllowed (suspendedOrRevokedForFinancialCapacity : Bool) (issued expiry : Date) : Bool :=
  suspendedOrRevokedForFinancialCapacity && decide (expiry ≤ temporaryLicenceLatestExpiry issued)

/-- Source: DL 217/2015 [decreto] art. 24 n.º 7 (vigor 2026-11-12). Revocation or suspension may be partial when the grounds concern only
some of the licensed activities: the activities that may be affected are exactly those where the ground exists. -/
def affectedActivities (groundExists : String → Bool) (licensed : List String) : List String := licensed.filter groundExists

/-- Revocation and suspension are never both open on the same facts (suspension needs the ground not to be grave enough to revoke). -/
theorem suspend_excludes_grave (f : LicenceFacts) (t : Date) :
    maySuspend f t true = false := by
  simp [maySuspend]

/-- Suspension is available only if revocation would be: n.º 5 presupposes a n.º 4 ground. -/
theorem suspend_implies_ground (f : LicenceFacts) (t : Date) (g : Bool) (h : maySuspend f t g = true) :
    mayRevoke f t = true := by
  unfold maySuspend at h
  unfold mayRevoke
  cases hg : revocationGround f t <;> simp_all

/-- Inactivity for exactly six months is not yet a ground (al. k): "superior a seis meses"). -/
theorem inactivity_boundary :
    revocationGround { activityCeasedOn := some ⟨2026, 1, 1⟩ } ⟨2026, 7, 1⟩ = false ∧
    revocationGround { activityCeasedOn := some ⟨2026, 1, 1⟩ } ⟨2026, 7, 2⟩ = true := by decide

/-! ## Art. 27 -/

/-- Source: DL 217/2015 [decreto] art. 27 n.º 1 (vigor 2019-01-01). The fee charged for a network statement may not exceed the cost of
publishing it. -/
def statementFeeAllowed (fee publicationCost : Cents) : Bool := decide (fee ≤ publicationCost)

/-- Source: DL 217/2015 [decreto] art. 27 n.º 2 (vigor 2019-01-01). The statement must be published in at least two official EU
languages, with its content free of charge in electronic form on the manager's website. -/
def statementFormOk (officialLanguages : Nat) (freeElectronic : Bool) : Bool := decide (2 ≤ officialLanguages) && freeElectronic

/-- Source: DL 217/2015 [decreto] art. 27 n.º 6 (vigor 2019-01-01). Latest publication date: four months before the end of the period for
capacity requests. -/
def latestPublication (requestDeadline : Date) : Date := subMonths requestDeadline 4

/-- Source: DL 217/2015 [decreto] art. 27 n.º 6 (vigor 2019-01-01). Publication on `published` is in time. -/
def publishedInTime (published requestDeadline : Date) : Bool := decide (published ≤ latestPublication requestDeadline)

/-- With requests due on 2026-04-30 the statement is due by 2025-12-30 (four months back, clamped to a valid day). -/
theorem statement_lead_example : latestPublication ⟨2026, 4, 30⟩ = ⟨2025, 12, 30⟩ := by decide

/-- Clamping: four months before 2026-06-30 is 2026-02-28. -/
theorem statement_lead_clamped : latestPublication ⟨2026, 6, 30⟩ = ⟨2026, 2, 28⟩ := by decide

/-! ## Art. 30 -/

/-- Source: DL 217/2015 [decreto] art. 30 n.º 2 (vigor 1900-01-01). The contract between the IMT and the infrastructure manager must be
valid for a period of not less than five years. -/
def contractTermOk (start finish : Date) : Bool := decide (addYears start 5 ≤ finish)

/-- Source: DL 217/2015 [decreto] art. 30 n.º 6 (vigor 1900-01-01). Last day to publish the contract: 30 days from signature. -/
def contractPublicationDeadline (signed : Date) : Date := lastDay signed 30

/-- Source: DL 217/2015 [decreto] art. 30 n.º 6 (vigor 1900-01-01). Publication on `published` is in time. -/
def contractPublishedInTime (signed published : Date) : Bool := decide (published ≤ contractPublicationDeadline signed)

/-- A term ending the day before the fifth anniversary is too short. -/
theorem contract_term_boundary :
    contractTermOk ⟨2026, 1, 1⟩ ⟨2030, 12, 31⟩ = false ∧ contractTermOk ⟨2026, 1, 1⟩ ⟨2031, 1, 1⟩ = true := by decide

end Law.Acts.DL_217_2015.P001
