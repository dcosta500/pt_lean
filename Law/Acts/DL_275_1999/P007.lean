import Law.Common
import Law.Prazos.Auxiliares

/-!
# DL 275/1999 (assistência em escala / ground handling), batch 007

## Articles formalized
4 (users' committee: which aerodromes, first meeting in 3 months, yearly meeting, traffic-proportional votes with an
absolute-majority cap, 30-day silence = no objection), 7 (good standing), 9 (financial capacity: 24 and 3 months),
12 (licensing: 3-month decision, grounds for refusal, one licence per service and aerodrome), 14 (validity:
revalidation >= 1 year, lapse after 1 year without a public-domain licence), 16 (cancellation, suspension > 3 months),
20 (information duties: 60 and 30 days), 21 (self-handling, floor of two users at 2 000 000 passengers / 50 000 t),
22 (third-party handling thresholds, floor of two providers, independent provider from 2001, 25 % user, postponement
to 2002-12-31, extension to 2 000 000 / 50 000 t from 2001), 23 (traffic-threshold lists and when they take effect,
cargo-only carve-out), 24 (derogations: kinds, 3-month prior notice, 3-year and 2+2-year limits), 25 (public-service
obligations, 100 000 passengers), 27 (selection of providers: tender, who selects, 4-7 years), 30.º-A (occasional
self-handling, 5 days, notice content), 35 (accessory sanctions: which alíneas, 2 years, 48 hours), 39 (transitional
regime: 4 years, 30 days, 1 year).

## Modelling choices and readings
* Traffic is in passengers and tonnes; thresholds are ">=" as written ("igual ou superior"). Periods are whole
  months or days elapsed; "no prazo de N" is satisfied by an elapsed count <= N, and expired once it is > N.
* Art. 39 n.º 2 is the exception: the year is counted from the date of publication, and the
  authorisations lapse only after its last day, which passes from a Sunday or holiday to the next
  working day (DL 47344/1966 [anexo] arts. 279 c), e) and 296). A late licence does not undo the
  lapse. The other reading: the last day does not move.
* 4 n.º 7: votes are modelled as a list of natural numbers. Proportionality and the cap cannot both hold as soon as
  one user moved more than half of the traffic (`proporcional_e_teto_incompativeis`), so the cap must override
  proportionality; with a single voting user the cap can never be met (`teto_impossivel_um_utilizador`). Kept as a
  note: the committee exists only at large aerodromes (n.º 1) where many users are expected.
* 16 n.º 2 c) is read as automatic ("são canceladas") and as referring to the duration of the suspension imposed.
* 22 n.º 5 b): "mais de 25 %" is strict, in milli-percent.
* 23 n.º 3: a list change is published by 30 June of the year after the threshold year Y and applies "a partir do ano
  seguinte ao da publicação", so a timely change applies from Y + 2 at the latest and never before Y + 2 if published
  in Y + 1 (`alteracao_tempestiva_aplica_Y2`).
* 24 n.º 8: "prorrogável por até mais dois anos" read as one extension of at most 24 months (total cap 48 months);
  the a), c), d) derogations of n.º 7 have no total cap (`derrogacao_b_limitada`).
* 39 n.º 1: "até ao termo legal da autorização existente ou pelo prazo de quatro anos, caso ... não tenha termo ou
  tenha duração superior" is the minimum of the remaining term and 48 months.

## Findings
* 35 n.º 2 against 16 n.º 2 c) (`suspensao_longa_cancela`): depends on the reading. Art. 35 n.º 2
  allows a «suspensão das licenças de assistência em escala, por um período máximo de dois anos»,
  and art. 16 n.º 2 c) cancels the licence «quando se verifique uma suspensão das mesmas por prazo
  superior a três meses».
  - 16 n.º 2 c) as automatic and about the length of the suspension imposed, as modelled here: every
    suspension of more than three months, a temporary sanction, ends the licence, and the two years
    never work as a suspension;
  - the two rules as steps of one regime: up to three months the licence survives, above that it is
    lost and has to be requested again, and the two years are only the general ceiling of these
    sanctions (DL 433/82 art. 21 n.º 2). No defect.
* 23 n.º 5 refers to the cargo thresholds «nos n.os 1 e 6 do artigo 22.º»; n.º 6 («pode adiar a
  vigência do disposto no n.º 5») has no threshold, the 2001 cargo threshold being in n.º 7 (art. 23
  n.º 2 itself cites «os limiares do n.º 7 do artigo 22.º»). The finding is that wrong reference.
  Read literally, an aerodrome covered only by 22 n.º 7 through cargo (e.g. 60 000 t, 1 000 000
  passengers) would get no carve-out for passenger-only services from the art. 22 rules
  (`carveout_literal_omite_n7`); the module models that literal reading but does not take it as the
  law's consequence, since whoever applies the article reads n.º 7.

## Notes (not findings)
* 22 n.º 1 a) (3 000 000 / 75 000 t) is subsumed by n.º 7 from 2001 (`n1a_implica_n7`).
* DB text artefacts: 22 n.º 4 starts «O O número»; 22 n.º 8 and 24 n.º 5 read «pelos dos órgãos». 39 n.º 1 has a
  second unnumbered paragraph (30 days to request the licence title), encoded under n.º 1.
* 39 is a spent transitional rule (1999-2003); encoded for completeness.

## Left out
Procedure and competence without a decidable condition: 4 n.ºs 2-5 (consultative role, representation, secretary),
12 n.ºs 2, 4 (reasoning, appeal, extra conditions), 20 n.ºs 1, 2, 4 (yearly accounts and statistics, no deadline
day), 21 n.º 4 / 22 n.ºs 4, 8 (numbers fixed by despacho), 24 n.ºs 2-5 (content and instruction of proposals),
25 n.º 4, 27 n.ºs 2-4 (tender criteria), 30.º-A n.º 2, 35 n.º 4, 39 n.ºs 3-4.
-/

namespace Law.Acts.DL_275_1999.P007

open Law

/-! ## Traffic and thresholds (arts. 21, 22, 23) -/

structure Traffic where
  annualPax : Nat            -- passengers in the year
  annualCargoT : Nat         -- tonnes of cargo in the year
  sixMonthPax : Nat          -- six months before 1 April or 1 October of the previous year
  sixMonthCargoT : Nat
  deriving Repr

/-- Source: DL 275/1999 [decreto] art. 21 n.º 3 (vigor 2012-02-01). Large aerodrome for self-handling: >= 2 000 000 passengers or >= 50 000 t a year. -/
def selfHandlingThreshold (t : Traffic) : Bool :=
  t.annualPax ≥ 2000000 || t.annualCargoT ≥ 50000

/-- Source: DL 275/1999 [decreto] art. 22 n.º 1 a) (vigor 1900-01-01). >= 3 000 000 passengers or >= 75 000 t a year. -/
def thirdParty_n1a (t : Traffic) : Bool :=
  t.annualPax ≥ 3000000 || t.annualCargoT ≥ 75000

/-- Source: DL 275/1999 [decreto] art. 22 n.º 1 b) (vigor 1900-01-01). >= 2 000 000 passengers or >= 50 000 t in the six months before 1 April or 1 October of the previous year. -/
def thirdParty_n1b (t : Traffic) : Bool :=
  t.sixMonthPax ≥ 2000000 || t.sixMonthCargoT ≥ 50000

/-- Source: DL 275/1999 [decreto] art. 22 n.º 7 (vigor 1900-01-01). From 2001-01-01 the regime applies at >= 2 000 000 passengers or >= 50 000 t a year. -/
def thirdParty_n7 (today : Date) (t : Traffic) : Bool :=
  decide (Date.mk 2001 1 1 ≤ today) && (t.annualPax ≥ 2000000 || t.annualCargoT ≥ 50000)

/-- Source: DL 275/1999 [decreto] art. 22 n.º 1 (vigor 1900-01-01). Aerodromes open to licensed third-party handlers (n.º 1 a) or b), or n.º 7). -/
def thirdPartyOpen (today : Date) (t : Traffic) : Bool :=
  thirdParty_n1a t || thirdParty_n1b t || thirdParty_n7 today t

theorem n1a_implica_n7 (today : Date) (t : Traffic) (h : Date.mk 2001 1 1 ≤ today)
    (ha : thirdParty_n1a t = true) : thirdParty_n7 today t = true := by
  simp [thirdParty_n1a, thirdParty_n7, h] at *
  omega

/-- Ground-handling categories singled out in 21 n.º 2 / 22 n.º 2. -/
inductive Service where
  | baggage | ramp | fuelOil | freightMailPhysical | passengerOnly | other
  deriving DecidableEq, Repr

/-- Source: DL 275/1999 [decreto] art. 21 n.º 2 (vigor 2012-02-01). The categories whose number of self-handlers may be limited (also those of 22 n.º 2 for providers). -/
def limitableService : Service → Bool
  | .baggage | .ramp | .fuelOil | .freightMailPhysical => true
  | _ => false

/-- Source: DL 275/1999 [decreto] art. 23 n.º 5 (vigor 1900-01-01). A cargo threshold reached without the matching passenger threshold: passenger-only services are carved out (cargo thresholds of 21 n.º 3 and 22 n.º 1, as cited). -/
def cargoOnlyLiteral (t : Traffic) : Bool :=
  -- 21 n.º 3 / 22 n.º 1 a) / 22 n.º 1 b) cargo threshold reached without the corresponding passenger one
  (t.annualCargoT ≥ 50000 && t.annualPax < 2000000) ||
  (t.annualCargoT ≥ 75000 && t.annualPax < 3000000) ||
  (t.sixMonthCargoT ≥ 50000 && t.sixMonthPax < 2000000)

/-- The carve-out for the art. 22 rules under the literal text: only the 22 n.º 1 thresholds count (n.º 6 has none). -/
def art22CarveOutLiteral (t : Traffic) : Bool :=
  (t.annualCargoT ≥ 75000 && t.annualPax < 3000000) ||
  (t.sixMonthCargoT ≥ 50000 && t.sixMonthPax < 2000000)

/-- Source: DL 275/1999 [decreto] art. 22 n.º 3 (vigor 1900-01-01). Minimum number of third-party providers per limited service at an open aerodrome (2), subject to art. 24 derogations and the 23 n.º 5 carve-out (literal). -/
def minProviders (today : Date) (t : Traffic) (s : Service) (derogation : Bool) : Nat :=
  if thirdPartyOpen today t && limitableService s && !derogation then 2 else 0

/-- Source: DL 275/1999 [decreto] art. 23 n.º 5 (vigor 1900-01-01). Whether the art. 22 rules reach a passenger-only service, literal cross-reference. -/
def art22CoversPassengerOnlyLiteral (today : Date) (t : Traffic) : Bool :=
  thirdPartyOpen today t && !art22CarveOutLiteral t

/-- Read literally, 60 000 t and 1 000 000 passengers in 2005: covered by 22 n.º 7 only through
cargo, yet no carve-out. -/
theorem carveout_literal_omite_n7 :
    let t : Traffic := ⟨1000000, 60000, 500000, 30000⟩
    thirdParty_n1a t = false ∧ thirdParty_n1b t = false ∧
    thirdParty_n7 ⟨2005, 1, 1⟩ t = true ∧ t.annualPax < 2000000 ∧
    art22CoversPassengerOnlyLiteral ⟨2005, 1, 1⟩ t = true := by
  decide

/-- Source: DL 275/1999 [decreto] art. 21 n.º 3 (vigor 2012-02-01). Minimum number of authorised self-handlers for a limited service: 2 at large aerodromes, unless an art. 24 derogation applies. -/
def minSelfHandlers (t : Traffic) (s : Service) (derogation : Bool) : Nat :=
  if selfHandlingThreshold t && limitableService s && !derogation then 2 else 0

/-- Source: DL 275/1999 [decreto] art. 21 n.º 1 (vigor 2012-02-01). Free self-handling for a user holding the chapter II licence, unless limited (n.ºs 2-3, arts. 24, 25, 29, 31). -/
def selfHandlingFree (licensed limitedByLaw : Bool) : Bool := licensed && !limitedByLaw

/-! ## Art. 22 n.ºs 5-6 — independent provider -/

/-- Source: DL 275/1999 [decreto] art. 22 n.º 6 (vigor 1900-01-01). A postponement date is admissible only up to 2002-12-31 and with the Commission's agreement. -/
def postponementOk (newDate : Date) (commissionAgrees : Bool) : Bool :=
  commissionAgrees && decide (newDate ≤ Date.mk 2002 12 31)

/-- Source: DL 275/1999 [decreto] art. 22 n.º 5 (vigor 1900-01-01). Date from which one provider must be independent: 2001-01-01, or an admissible postponed date. -/
def independenceStart (postponed : Option Date) (commissionAgrees : Bool) : Date :=
  match postponed with
  | some d => if postponementOk d commissionAgrees then d else ⟨2001, 1, 1⟩
  | none => ⟨2001, 1, 1⟩

theorem independencia_ate_2002 (p : Option Date) (c : Bool) :
    independenceStart p c ≤ Date.mk 2002 12 31 := by
  unfold independenceStart
  split
  · split
    · rename_i hh; simp [postponementOk] at hh; exact hh.2
    · decide
  · decide

structure ProviderControl where
  byManager : Bool
  byUserMilli : Rate        -- share of passengers or cargo of the controlling user, previous year (milli-percent)
  byUser : Bool             -- controlled by such a user
  byAffiliate : Bool        -- entity controlling / controlled by the manager or that user
  deriving Repr

/-- Source: DL 275/1999 [decreto] art. 22 n.º 5 b) (vigor 1900-01-01). A user with more than 25 % of the passengers or cargo of the previous year. -/
def largeUser (shareMilli : Rate) : Bool := shareMilli > 25000

/-- Source: DL 275/1999 [decreto] art. 22 n.º 5 (vigor 1900-01-01). A provider counts as independent if not controlled by the manager, a > 25 % user, or an affiliate of either. -/
def independent (c : ProviderControl) : Bool :=
  !c.byManager && !(c.byUser && largeUser c.byUserMilli) && !c.byAffiliate

/-- Source: DL 275/1999 [decreto] art. 22 n.º 5 (vigor 1900-01-01). From the start date, at least one authorised provider must be independent. -/
def independenceRuleMet (today start : Date) (providers : List ProviderControl) : Bool :=
  !decide (start ≤ today) || providers.any independent

/-! ## Art. 4 — users' committee -/

/-- Source: DL 275/1999 [decreto] art. 4 n.º 1 (vigor 1900-01-01). A committee is required at the aerodromes of 22 n.ºs 1 and 7. -/
def committeeRequired (today : Date) (t : Traffic) : Bool := thirdPartyOpen today t

/-- Source: DL 275/1999 [decreto] art. 4 n.º 4 (vigor 1900-01-01). The first meeting is convened within three months of inclusion in the art. 23 list. -/
def firstMeetingTimely (monthsSinceListing : Nat) : Bool := monthsSinceListing ≤ 3

/-- Source: DL 275/1999 [decreto] art. 4 n.º 6 (vigor 1900-01-01). At least one ordinary meeting a year. -/
def yearlyMeetingOk (ordinaryMeetingsInYear : Nat) : Bool := ordinaryMeetingsInYear ≥ 1

/-- Source: DL 275/1999 [decreto] art. 4 n.º 7 (vigor 1900-01-01). No user holds an absolute majority (more than half) of the votes. -/
def capRespected (votes : List Nat) : Prop := ∀ v ∈ votes, 2 * v ≤ votes.foldr (· + ·) 0

/-- Source: DL 275/1999 [decreto] art. 4 n.º 7 (vigor 1900-01-01). Votes proportional to traffic units of the previous three years (two users). -/
def proportional2 (t1 t2 v1 v2 : Nat) : Prop := v1 * t2 = v2 * t1

theorem teto_impossivel_um_utilizador (v : Nat) (h : 0 < v) : ¬ capRespected [v] := by
  intro hc
  have := hc v (by simp)
  simp at this
  omega

/-- If one of two users moved more than half the traffic, proportional votes give it an absolute majority. -/
theorem proporcional_e_teto_incompativeis (t1 t2 v1 v2 : Nat) (hp : proportional2 t1 t2 v1 v2)
    (hmaj : t1 > t2) (hv : 0 < v1 + v2) : ¬ capRespected [v1, v2] := by
  intro hc
  have h1 := hc v1 (by simp)
  simp at h1
  have : v1 > v2 := by
    rcases Nat.eq_zero_or_pos v2 with h0 | h0
    · omega
    · apply Nat.lt_of_not_le
      intro hle
      have a : v1 * t2 ≤ v2 * t2 := Nat.mul_le_mul_right t2 hle
      have b : v2 * t2 < v2 * t1 := Nat.mul_lt_mul_of_pos_left hmaj h0
      unfold proportional2 at hp
      omega
  omega

inductive Opinion where | given | pending | deemedNoObjection
  deriving DecidableEq, Repr

/-- Source: DL 275/1999 [decreto] art. 4 n.º 8 (vigor 1900-01-01). No opinion within 30 days of consultation counts as no objection. -/
def committeeOpinion (given : Bool) (daysSinceConsultation : Nat) : Opinion :=
  if given then .given else if daysSinceConsultation > 30 then .deemedNoObjection else .pending

/-! ## Arts. 7, 9 — good standing and financial capacity -/

structure Holder where
  commerceBan : Bool
  bankrupt : Bool
  unfairCompetitionConviction : Bool     -- final
  prisonHealthEconomyConviction : Bool   -- final
  deriving Repr

/-- Source: DL 275/1999 [decreto] art. 7 (vigor 1900-01-01). Good standing: an authorised airport manager, or a firm with regular tax and social security status and no responsible holder in a) to d). -/
def idoneo (authorisedManager taxSSRegular : Bool) (holders : List Holder) : Bool :=
  authorisedManager ||
  (taxSSRegular && holders.all fun h =>
    !h.commerceBan && !h.bankrupt && !h.unfairCompetitionConviction && !h.prisonHealthEconomyConviction)

structure Forecast where
  realistic : Bool                     -- "previsões realistas" (judgment)
  monthsObligationsCovered : Nat       -- effective and potential obligations, at any moment
  monthsCostsCoveredNoIncome : Nat     -- fixed and operating costs from start, ignoring activity income
  deriving Repr

/-- Source: DL 275/1999 [decreto] art. 9 n.º 1 (vigor 1900-01-01). Financial capacity: obligations for 24 months and costs for 3 months without activity income, on realistic forecasts (plus any portaria requirement, n.º 2). -/
def financialCapacity (f : Forecast) (portariaRequirementsMet : Bool := true) : Bool :=
  f.realistic && f.monthsObligationsCovered ≥ 24 && f.monthsCostsCoveredNoIncome ≥ 3 && portariaRequirementsMet

/-! ## Arts. 12, 14, 16, 20 — licensing -/

/-- Source: DL 275/1999 [decreto] art. 12 n.º 1 (vigor 1900-01-01). The board decides within three months of complete instruction. -/
def decisionTimely (monthsSinceCompleteFile : Nat) : Bool := monthsSinceCompleteFile ≤ 3

/-- Source: DL 275/1999 [decreto] art. 12 n.º 3 (vigor 1900-01-01). Grounds for refusal: a requirement fails, market limitation under arts. 21, 22, 24 or 29, or missing elements more than three months after notice. -/
def refusalGround (requirementFails marketLimited : Bool) (missingElements : Bool)
    (monthsSinceNotice : Nat) : Bool :=
  requirementFails || marketLimited || (missingElements && monthsSinceNotice > 3)

/-- Source: DL 275/1999 [decreto] art. 12 n.º 5 (vigor 1900-01-01). Separate licences for different services or aerodromes: one per (service, aerodrome) pair. -/
def licencesNeeded (services aerodromes : Nat) : Nat := services * aerodromes

/-- Source: DL 275/1999 [decreto] art. 14 n.º 1 (vigor 1900-01-01). INAC's periodic revalidation intervals may not be shorter than one year. -/
def revalidationIntervalOk (months : Nat) : Bool := months ≥ 12

/-- Source: DL 275/1999 [decreto] art. 14 n.º 2 (vigor 1900-01-01). An access licence lapses one year after issue if no public-domain licence was obtained. -/
def accessLicenceLapsed (monthsSinceIssue : Nat) (hasDomainLicence : Bool) : Bool :=
  !hasDomainLicence && monthsSinceIssue ≥ 12

/-- Source: DL 275/1999 [decreto] art. 14 n.º 3 (vigor 1900-01-01). Valid while arts. 6-10 are met, the public-domain term has not ended (n.º 1) and it has not lapsed (n.º 2). -/
def licenceValid (requirementsMet domainTermEnded : Bool) (monthsSinceIssue : Nat) (hasDomainLicence : Bool) : Bool :=
  requirementsMet && !domainTermEnded && !accessLicenceLapsed monthsSinceIssue hasDomainLicence

/-- Source: DL 275/1999 [decreto] art. 16 n.º 2 (vigor 1900-01-01). Cancellation: a requirement no longer met, legal ban, suspension longer than three months, or holder's request. -/
def cancelled (requirementLost legallyBanned : Bool) (suspensionMonths : Nat) (holderRequest : Bool) : Bool :=
  requirementLost || legallyBanned || suspensionMonths > 3 || holderRequest

/-- Source: DL 275/1999 [decreto] art. 20 n.º 3 (vigor 1900-01-01). Holders notify a supervening fact affecting the licence within 60 days. -/
def holderNoticeTimely (days : Nat) : Bool := days ≤ 60

/-- Source: DL 275/1999 [decreto] art. 20 n.º 5 (vigor 1900-01-01). Managers notify INAC of public-domain licences issued (and supervening facts) within 30 days. -/
def managerNoticeTimely (days : Nat) : Bool := days ≤ 30

/-! ## Art. 35 — accessory sanctions -/

/-- Source: DL 275/1999 [decreto] art. 35 n.º 1 (vigor 2012-02-01). Interdiction of the activity (up to 2 years) for art. 33 n.º 1 a), b), e). -/
def interdictionAllowed (n : Nat) (al : Char) (months : Nat) : Bool :=
  n == 1 && al ∈ ['a', 'b', 'e'] && months ≤ 24

/-- Source: DL 275/1999 [decreto] art. 35 n.º 2 (vigor 2012-02-01). Suspension of licences (up to 2 years) for art. 33 n.º 1 c), d), g), h), r) and n.º 2 a), b), e). -/
def suspensionAllowed (n : Nat) (al : Char) (months : Nat) : Bool :=
  ((n == 1 && al ∈ ['c', 'd', 'g', 'h', 'r']) || (n == 2 && al ∈ ['a', 'b', 'e'])) && months ≤ 24

/-- Source: DL 275/1999 [decreto] art. 35 n.º 3 (vigor 2012-02-01). Offenders under art. 33 n.º 1 a) to d) lose the equipment if they do not cease within 48 hours of notice. -/
def equipmentForfeited (al : Char) (ceasedWithinHours : Option Nat) : Bool :=
  al ∈ ['a', 'b', 'c', 'd'] &&
    match ceasedWithinHours with
    | some h => h > 48
    | none => true

/-- Finding that depends on the reading: if 16 n.º 2 c) is automatic and about the length of the
suspension imposed, any suspension allowed by 35 n.º 2 that exceeds three months cancels the
licence. -/
theorem suspensao_longa_cancela (n : Nat) (al : Char) (m : Nat)
    (_ : suspensionAllowed n al m = true) (h3 : m > 3) (rl lb hr : Bool) :
    cancelled rl lb m hr = true := by
  simp [cancelled, h3]

theorem suspensao_4_meses_cancela :
    suspensionAllowed 1 'c' 4 = true ∧ cancelled false false 4 false = true := by decide

/-! ## Art. 23 — traffic lists -/

/-- Source: DL 275/1999 [decreto] art. 23 n.º 1 (vigor 1900-01-01). The first list (1998 traffic) is published within 60 days of the decree's publication. -/
def firstListTimely (daysSincePublication : Nat) : Bool := daysSincePublication ≤ 60

/-- Source: DL 275/1999 [decreto] art. 23 n.º 2 (vigor 1900-01-01). The list for the 22 n.º 7 thresholds (1999 traffic) is published by 2000-03-30. -/
def secondListTimely (pub : Date) : Bool := decide (pub ≤ Date.mk 2000 3 30)

/-- Source: DL 275/1999 [decreto] art. 23 n.º 3 (vigor 1900-01-01). A change for threshold year Y is published by 30 June of Y + 1. -/
def changeTimely (thresholdYear : Nat) (pub : Date) : Bool :=
  decide (pub ≤ Date.mk (thresholdYear + 1) 6 30)

/-- Source: DL 275/1999 [decreto] art. 23 n.º 3 (vigor 1900-01-01). The resulting rules apply from the year after publication. -/
def appliesFromYear (pub : Date) : Nat := pub.y + 1

/-- A timely change published after the threshold year applies from Y + 2. -/
theorem alteracao_tempestiva_aplica_Y2 (Y : Nat) (pub : Date)
    (ht : changeTimely Y pub = true) (hafter : pub.y > Y) : appliesFromYear pub = Y + 2 := by
  unfold changeTimely at ht
  simp only [decide_eq_true_eq] at ht
  change pub.y * 10000 + pub.m * 100 + pub.d ≤ (Y + 1) * 10000 + 6 * 100 + 30 at ht
  unfold appliesFromYear
  omega

/-! ## Art. 24 — derogations -/

inductive DerogationKind where
  | a_limitProviders | b_singleProvider | c_limitSelfHandlers | d_banSelfHandling
  deriving DecidableEq, Repr

/-- Source: DL 275/1999 [decreto] art. 24 n.º 7 (vigor 1900-01-01). Initial term of a derogation: at most 3 years for a), c), d); n.º 8: at most 2 years for b). -/
def maxInitialMonths : DerogationKind → Nat
  | .b_singleProvider => 24
  | _ => 36

/-- Source: DL 275/1999 [decreto] art. 24 n.º 8 (vigor 1900-01-01). A b) derogation may be extended once by up to 2 years; a), c), d) renewals follow n.º 7 (3 years each, no total cap). -/
def grantChainOk (k : DerogationKind) (terms : List Nat) : Bool :=
  match k with
  | .b_singleProvider => terms.length ≤ 2 && terms.all (· ≤ 24)
  | _ => terms.all (· ≤ 36)

theorem derrogacao_b_limitada (terms : List Nat) (h : grantChainOk .b_singleProvider terms = true) :
    terms.foldr (· + ·) 0 ≤ 48 := by
  simp [grantChainOk] at h
  obtain ⟨hl, hall⟩ := h
  match terms, hl with
  | [], _ => simp
  | [x], _ => have := hall x (by simp); simp; omega
  | [x, y], _ => have := hall x (by simp); have := hall y (by simp); simp; omega

/-- Source: DL 275/1999 [decreto] art. 24 n.º 6 (vigor 1900-01-01). Notification to the Commission at least three months before the derogation's planned entry into force. -/
def notificationTimely (monthsBeforeEntry : Nat) : Bool := monthsBeforeEntry ≥ 3

/-- Source: DL 275/1999 [decreto] art. 24 n.º 1 (vigor 1900-01-01). A derogation may be proposed only for specific space or capacity constraints that make opening impossible; b) and d) concern the 22 n.º 2 / 21 n.º 2 services, a) and c) the others. -/
def derogationScopeOk (spaceOrCapacityConstraint : Bool) (k : DerogationKind) (s : Service) : Bool :=
  spaceOrCapacityConstraint &&
    match k with
    | .a_limitProviders | .c_limitSelfHandlers => !limitableService s
    | .b_singleProvider | .d_banSelfHandling => limitableService s

/-! ## Art. 25 — public-service obligations -/

/-- Source: DL 275/1999 [decreto] art. 25 n.º 2 (vigor 1900-01-01). Bundling with profitable aerodromes is allowed for island aerodromes in the same region with at least 100 000 passengers each. -/
def bundlingAllowed (islandSameRegion : Bool) (annualPax : Nat) : Bool :=
  islandSameRegion && annualPax ≥ 100000

/-- Source: DL 275/1999 [decreto] art. 25 n.º 1 (vigor 1900-01-01). An obligation may be imposed where the market lacks commercial interest but the aerodrome is indispensable to a peripheral region, after hearing the regional authorities, with prior Commission approval (n.º 5). -/
def psoAllowed (noCommercialInterest indispensable regionHeard commissionApproved : Bool) : Bool :=
  noCommercialInterest && indispensable && regionHeard && commissionApproved

/-! ## Art. 27 — selection -/

inductive Selector where | manager | inac
  deriving DecidableEq, Repr

/-- Source: DL 275/1999 [decreto] art. 27 n.º 6 (vigor 1900-01-01). INAC selects if the manager (or an entity it holds or controls) provides identical, associated or competing services at any aerodrome it manages; otherwise the manager (n.º 5). -/
def selector (managerGroupCompetes : Bool) : Selector :=
  if managerGroupCompetes then .inac else .manager

/-- Source: DL 275/1999 [decreto] art. 27 n.º 1 (vigor 1900-01-01). A public tender (OJEC) is required when the number of providers is limited under 22 n.º 2 or 24 n.º 1 a), b). -/
def tenderRequired (limited22n2 : Bool) (derogation : Option DerogationKind) : Bool :=
  limited22n2 || derogation == some .a_limitProviders || derogation == some .b_singleProvider

/-- Source: DL 275/1999 [decreto] art. 27 n.º 7 (vigor 1900-01-01). Providers are selected for at least four and at most seven years. -/
def selectionTermOk (years : Nat) : Bool := 4 ≤ years && years ≤ 7

/-! ## Art. 30.º-A — occasional self-handling -/

/-- Source: DL 275/1999 [decreto] art. 30-A n.º 1 (vigor 2012-02-01). Occasional self-handling needs both an unforeseen occurrence endangering flight safety and no capable provider on site. -/
def occasionalSelfHandlingAllowed (unforeseenSafetyThreat noCapableProvider : Bool) : Bool :=
  unforeseenSafetyThreat && noCapableProvider

structure OccasionalNotice where
  userId : Bool
  occurrenceId : Bool
  dates : Bool
  reasons : Bool          -- express, unequivocal, with evidence or a justification for its absence (n.º 5)
  accessCards : Bool
  deriving Repr

/-- Source: DL 275/1999 [decreto] art. 30-A n.º 3 (vigor 2012-02-01). INAC is notified within five calendar days after the operation, with the content of n.º 4 a) to e). -/
def occasionalNoticeOk (daysAfter : Nat) (n : OccasionalNotice) : Bool :=
  daysAfter ≤ 5 && n.userId && n.occurrenceId && n.dates && n.reasons && n.accessCards

/-! ## Art. 39 — transitional regime -/

/-- Source: DL 275/1999 [decreto] art. 39 n.º 1 (vigor 1900-01-01). Automatic public-domain licence until the existing authorisation's term, capped at four years (four years if no term). -/
def transitionalLicenceMonths (remainingTermMonths : Option Nat) : Nat :=
  match remainingTermMonths with
  | some m => min m 48
  | none => 48

/-- Source: DL 275/1999 [decreto] art. 39 n.º 1 (vigor 1900-01-01). The licence title is requested within 30 days of entry into force. -/
def titleRequestTimely (days : Nat) : Bool := days ≤ 30

/-- Source: DL 275/1999 [decreto] art. 39 n.º 2 (vigor 1900-01-01). Without an activity licence within one year of publication, the existing authorisations lapse. -/
def transitionalLapsed (publication today : Date) (licenceObtained : Option Date) : Bool :=
  Law.Prazos.emFalta (Law.Prazos.passaFim (Law.Prazos.addMonths publication 12)) today
    licenceObtained

/-- Published on 23 July 1999: on 24 July 2000, a Monday, nothing has lapsed yet (23 July was a
Sunday). -/
example : [24, 25].map (fun d => transitionalLapsed ⟨1999, 7, 23⟩ ⟨2000, 7, d⟩ none) =
    [false, true] := by
  decide +kernel

theorem transitorio_max_4_anos (r : Option Nat) : transitionalLicenceMonths r ≤ 48 := by
  cases r <;> simp [transitionalLicenceMonths]; omega

end Law.Acts.DL_275_1999.P007
