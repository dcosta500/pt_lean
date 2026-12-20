import Law.Common

/-!
# DL 17/2024 (execução do Orçamento do Estado para 2024), batch 021

## Articles formalized
* [decreto] 106: scope of the onerosity principle (owner, operation, n.º 5 exclusions incl. the partial j) exclusion
  "no que se refere à avaliação"), the n.º 2 bonus of up to 90 % for leases and use assignments with its three
  cumulative conditions, the n.º 3 works bonus, the n.º 6 contrapartida for occupied space with its 11 exceptions, and
  the n.º 7 disapplication of arts. 108-109 to the n.º 5 / n.º 6 situations.
* [decreto] 107: prior payment for short-term use (n.º 1), the 1 000 € per semester threshold (n.º 2), both only when
  more than 50 % of the useful area is used (unnumbered paragraph).
* [decreto] 108: information to ESTAMO by 15 February 2025 and DGO access by 15 March 2025.
* [decreto] 110: onerosity for Armed Forces operational property, with the 180 000 000 € charge cap for 2024.
* [decreto] 114: prior market consultation, announcement contents and the minimum 10-day period, the n.º 3 dispensations
  (no bids in the last 12 months, cases a)-e)), and the contents of the request (n.º 5).
* [decreto] 115: dispensations specific to leases (provisional installation, max 6 months, no renewal), the n.º 3
  dispensation from the ESTAMO valuation (rent-per-m² table, 15 m² per worker for offices, area caps), n.º 4 routing.
* [decreto] 117: validity of lease acts for public service counters (favourable AMA opinion, prior communication to
  ESTAMO), the 20-day period for the opinion, nullity (n.º 4).
* [decreto] 127: promotions need the dispatches of n.º 1 (with the n.º 3 exemption), the n.º 4 negotiation mechanism,
  the n.º 5 cumulative requirements for the mobility pay supplement, the n.º 7 limits (5 % of workers, one position;
  prize up to one monthly base pay), the n.º 9 bar on replacing a worker in upward mobility.
* [decreto] 129: the exceptional recruitment authorisation (n.º 1 a)-e)), the one-year re-authorisation (n.º 4), the
  researcher exemption (n.º 5), Camões and IEFP routes (n.º 7-8), exclusion of the local subsector (n.º 9), nullity.
* [decreto] 132: autonomous recruitment (n.º 1, 3), the exceptional finance authorisation (n.º 4), the six-month extension
  of 2023 authorisations (n.º 6), short contracts up to six months plus one six-month extension (n.º 9), nullity (n.º 11).
* [decreto] 133: open-ended replacement contracts (pay at the career base or not costlier than the replaced worker),
  no growth of headcount or staff costs, communication within 10 working days.
* [decreto] 134: operating-expense ratio ≤ 2023, operating expenses ≤ 2023 (adjusted), the n.º 5 increase route,
  exclusion of SNS hospitals.
* [decreto] 135: the "novo investimento com expressão material" threshold min(10 000 000 €, 10 % of the budget) and
  exclusion of the annex III financial companies.
* [decreto] 158: which year's data the rent support is processed on, and the retroactive top-up (n.º 3).
* [decreto] 159: the 1 481 896,74 € cap on IEFP transfers to the AML Centros Qualifica in 2024.
* [decreto] 160: the cap on Fundo Ambiental transfers to ICNF / APA / DGEG / DGT.

## Modelling choices and readings
* Money in cents, rates in milli-percent (`Law.Common`). Percentages are compared by cross-multiplication.
* Judgment facts ("particular relevância social", "situações excecionais", "relevante interesse público") and
  ministerial dispatches are `Bool` inputs.
* 106 n.º 2-3: the price is `valuation × (1 − bonus) − works`, floored at 0, in units of 10⁻⁵ cent. The text does not
  say whether the works bonus is applied before or after the percentage bonus; the subtraction after it is chosen.
* 106 n.º 1: "permuta" is not among the operations of n.º 1, so h)'s mention of it excludes nothing (kept as a note).
* 107: the unnumbered paragraph ("As condições previstas nos números anteriores aplicam-se exclusivamente ... mais de
  50 %") is read as governing n.º 1 and n.º 2. At exactly 50 % neither clause matches literally; "exclusivamente"
  settles it (conditions do not apply): `art107_exactly_half_exempt`.
* 115 n.º 3 a): the table gives no time unit for "valor/m2" (monthly rent is the natural reading); the comparison is
  made on whatever unit the input uses.
* 129 n.º 4 and 132 n.º 6: "um ano" / "seis meses" are counted as calendar months on the same day (`addMonths`;
  day overflow, e.g. 31 August + 6 months, is not normalised).
* 133 n.º 3: "10 dias úteis" is an input count of working days (no holiday calendar).
* 134 n.º 5: "o acréscimo dos gastos operacionais corrigidos da taxa de inflação" is read two ways: (A) the n.º 4
  baseline stays nominal 2023 and any increase needs the n.º 5 route; (B) only growth beyond inflation needs it.
  `art134_readings_differ` gives the cases.
* 158 n.º 1: "Até julho de 2024" is read as including July.

## Notes (not findings)
* 106 n.º 3: with the 90 % bonus and works worth at least 10 % of the valuation the money price reaches 0
  (`art106_price_can_reach_zero`); the works themselves are the consideration, so n.º 1 "sempre onerosas" still holds.
* 107 n.º 2 threshold matters only above 50 % of the area (`art107_threshold_only_above_half`).
* 115 n.º 3 a): the table is not ordered by region: offices in other AML municipalities (14,50 €) exceed Porto (14 €),
  while for warehouses Porto (5 €) exceeds other AML municipalities (3,50 €) (`art115_table_not_monotone`); Lisboa is
  the maximum in every column (`art115_lisboa_max`).
* 117: there is no tacit-opinion rule; without a favourable AMA opinion the act is null even if the 20-day period ran
  out (`art117_silence_blocks`). Whether another act supplies a tacit rule is not checked here.
* 132 n.º 9: the extension drops requirement d) (`art132_extension_drops_d`); total duration is at most 12 months.
* 134 n.º 5: the "aumento de, pelo menos, igual proporção do volume de negócios" route is exactly the n.º 1 ratio test
  (`art134_proportional_route_is_ratio_test`).
* 135 n.º 1: the formula itself is missing from the DB text ("|"); only the definitions around it are formalized.
* 158: if the 2024 data are not complete by the end of July, n.º 1 stops and n.º 3 has not started: the article says
  nothing for those months (`art158_gap_after_july`); DL 20-B/2023 / DL 103-B/2023 were not read.
* 159: the same cap (1 481 896,74 €) recurs in DL 105/2026 art. 171 (`art159_same_cap_2026`).

## Findings
* `art160_literal_cap_non_binding`, `art160_readings_differ`: art. 160 n.º 2 has a writing error in
  the amount. It authorizes transfers «até ao montante global de 4 211 632 milhões de euros», that
  is, 4,2 trillion euros; the word «milhões» is one too many. Only the writing error is claimed, not
  that the cap binds nobody, which holds only to the letter. DL 105/2026, used in the module for
  comparison, is not in the database, so the comparison is not confirmed. The act implements the
  2024 budget: the provision has no new effects today.

## Left out
* Pure organisational content: 106 n.º 8-10, 108 n.º 3-4, 114 n.º 4, 6-7 (contents of the analysis, ESTAMO opinion),
  117 n.º 3 (open list of entities, "designadamente"), 127 n.º 2, 10, 129 n.º 3, 132 n.º 2, 7-8, 10, 12, 133 n.º 4,
  134 n.º 2-3, 7-8, 135 n.º 2, 158 n.º 2, 4, 159 n.º 3, 160 n.º 1.
-/

namespace Law.Acts.DL_17_2024.P021
open Law

/-- Add `k` calendar months, same day (no day-overflow normalisation). -/
def addMonths (t : Date) (k : Nat) : Date :=
  ⟨t.y + (t.m - 1 + k) / 12, (t.m - 1 + k) % 12 + 1, t.d⟩

/-! ## Art. 106 -/

inductive Owner | state | publicBodyNonCorporate | publicCompanyFoundationAssociation | other
  deriving DecidableEq, Repr

inductive Operation | alienation | encumbrance | lease | useAssignment | exchange
  deriving DecidableEq, Repr

/-- The n.º 5 exclusions; the conditions some of them carry are fields. -/
inductive N5Case
  | igfssSocialSecurity                        -- a)
  | fefssAlienation (revenueToFEFSS : Bool)    -- b)
  | ihru                                       -- c)
  | annexIIIofDL240_2015                       -- d)
  | caparicaCPL                                -- e)
  | iasfaSocialHousing (socialHousing : Bool)  -- f)
  | ssapListed                                 -- g)
  | iapmeiPark                                 -- h)
  | issIpssComodato                            -- i)
  | foreignStatesOrIntlOrgs                    -- j) (valuation only)
  | specialLegislation                         -- k)
  deriving DecidableEq, Repr

/-- Source: DL 17/2024 [decreto] art. 106 n.º 5 (vigor 1900-01-01). Whether an n.º 5 case removes the n.º 1 onerosity
duty for the given operation (j) is handled separately: it only removes the valuation). -/
def art106n5ExcludesOnerosity : N5Case → Operation → Bool
  | .igfssSocialSecurity, _ => true
  | .fefssAlienation r, op => r && op == .alienation
  | .ihru, _ => true
  | .annexIIIofDL240_2015, _ => true
  | .caparicaCPL, _ => true
  | .iasfaSocialHousing s, op => s && op == .lease
  | .ssapListed, _ => true
  | .iapmeiPark, op => op == .exchange || op == .encumbrance || op == .lease
  | .issIpssComodato, _ => true
  | .foreignStatesOrIntlOrgs, _ => false
  | .specialLegislation, _ => true

/-- Result of n.º 1 for an operation: must it be onerous, and is the ESTAMO valuation the reference. -/
structure Art106Duty where
  onerous : Bool
  estamoValuation : Bool
  deriving DecidableEq, Repr

/-- Source: DL 17/2024 [decreto] art. 106 n.º 1 (vigor 1900-01-01). Alienation, encumbrance and lease of property of
the State or of non-corporate public bodies, and use assignment of State property, are always onerous with the ESTAMO
valuation as reference; n.º 5 exclusions apply (j) only as to valuation). -/
def art106Duty (o : Owner) (op : Operation) (exclusion : Option N5Case) : Art106Duty :=
  let inScope :=
    match op with
    | .alienation | .encumbrance | .lease => o == .state || o == .publicBodyNonCorporate
    | .useAssignment => o == .state
    | .exchange => false
  match exclusion with
  | none => ⟨inScope, inScope⟩
  | some c =>
    if art106n5ExcludesOnerosity c op then ⟨false, false⟩
    else if c == .foreignStatesOrIntlOrgs then ⟨inScope, false⟩
    else ⟨inScope, inScope⟩

/-- Source: DL 17/2024 [decreto] art. 106 n.º 2 (vigor 1900-01-01). Eligibility for the bonus: lease or use
assignment, finance dispatch on sectoral proposal, public-utility status, no commercial attributions, particular social
relevance. -/
def art106BonusEligible (op : Operation) (dispatch publicUtility nonCommercial socialRelevance : Bool) : Bool :=
  (op == .lease || op == .useAssignment) && dispatch && publicUtility && nonCommercial && socialRelevance

/-- Source: DL 17/2024 [decreto] art. 106 n.º 2 (vigor 1900-01-01). Bonus allowed: 0, or up to 90 % when eligible
(rate in milli-percent). -/
def art106BonusAllowed (eligible : Bool) (bonus : Rate) : Bool :=
  bonus == 0 || (eligible && decide (0 ≤ bonus) && decide (bonus ≤ 90000))

/-- Source: DL 17/2024 [decreto] art. 106 n.º 3 (vigor 1900-01-01). Price in 10⁻⁵ cent: valuation less the percentage
bonus, less the works the beneficiary must carry out (only "nos casos e termos" of n.º 2), floored at 0. -/
def art106Price (eligible : Bool) (valuation : Cents) (bonus : Rate) (works : Cents) : Int :=
  let b := if art106BonusAllowed eligible bonus then bonus else 0
  let w := if eligible then works else 0
  max 0 (valuation * (100000 - b) - w * 100000)

/-- Source: DL 17/2024 [decreto] art. 106 n.º 4 (vigor 1900-01-01). For the property of OE art. 83 n.º 5 the same bonus
rules apply with the IGFSS valuation as reference; the price function is the same, with that valuation. -/
def art106PriceIGFSS (eligible : Bool) (igfssValuation : Cents) (bonus : Rate) (works : Cents) : Int :=
  art106Price eligible igfssValuation bonus works

/-- Without works the bonus never takes the price below 10 % of the valuation. -/
theorem art106_floor_without_works (e : Bool) (v : Cents) (b : Rate) (hv : 0 ≤ v) :
    v * 10000 ≤ art106Price e v b 0 := by
  have key : ∀ b' : Int, b' ≤ 90000 → v * 10000 ≤ v * (100000 - b') := fun b' hb' =>
    Int.mul_le_mul_of_nonneg_left (by omega) hv
  unfold art106Price
  generalize hB : (if art106BonusAllowed e b = true then b else 0) = B
  have hB' : B ≤ 90000 := by
    subst hB
    unfold art106BonusAllowed
    unfold Rate at *
    split
    · rename_i h
      simp only [Bool.or_eq_true, Bool.and_eq_true, beq_iff_eq, decide_eq_true_eq] at h
      omega
    · omega
  have := key B hB'
  simp only [Cents, Rate] at *
  cases e <;> simp only [if_true, if_false, Bool.false_eq_true] <;> omega

theorem art106_price_can_reach_zero :
    art106Price true 1000000 90000 100000 = 0 ∧ art106Price false 1000000 90000 100000 = 100000000000 := by decide

/-- Alienation never gets the bonus, whatever the other conditions. -/
theorem art106_no_bonus_on_sale (d p n s : Bool) : art106BonusEligible .alienation d p n s = false := by
  simp [art106BonusEligible]

theorem art106_j_partial :
    art106Duty .state .lease (some .foreignStatesOrIntlOrgs) = ⟨true, false⟩ ∧
    art106Duty .state .alienation (some (.fefssAlienation true)) = ⟨false, false⟩ ∧
    art106Duty .state .lease (some (.fefssAlienation true)) = ⟨true, true⟩ ∧
    art106Duty .publicBodyNonCorporate .useAssignment none = ⟨false, false⟩ := by decide

/-- The n.º 6 special-function buildings exempt from the occupation contrapartida. -/
inductive N6Exception
  | headsOfStateOffices | presidencyServices | parliament | courts | securityForcesOperational | hospitalsHealthCentres
  | schoolsTraining | prisonsEducationCentres | culturalHeritage | diplomaticAbroad | formerPresidentsOffices
  deriving DecidableEq, Repr

/-- Source: DL 17/2024 [decreto] art. 106 n.º 6 (vigor 1900-01-01). Space occupied in State property by public services
(even without legal personality) owes a contrapartida unless it falls in one of the a)-k) exceptions. -/
def art106n6ContrapartidaDue (stateProperty occupiedByPublicService : Bool) (exc : Option N6Exception) : Bool :=
  stateProperty && occupiedByPublicService && exc.isNone

/-- Source: DL 17/2024 [decreto] art. 106 n.º 7 (vigor 1900-01-01). Arts. 108 and 109, DL 280/2007 and the OE rule on
allocation of proceeds do not apply to n.º 5 and n.º 6 situations. -/
def art106n7Arts108_109Apply (n5Situation n6Situation : Bool) : Bool := !(n5Situation || n6Situation)

/-! ## Art. 107 -/

/-- Source: DL 17/2024 [decreto] art. 107 n.º 2 (vigor 1900-01-01). The conditions of n.º 1-2 apply only to short-term
use of more than 50 % of the useful area (unnumbered paragraph). -/
def art107ConditionsApply (usedArea totalArea : Nat) : Bool := decide (totalArea < 2 * usedArea)

/-- Source: DL 17/2024 [decreto] art. 107 n.º 1 (vigor 1900-01-01). Payment before the use starts, when the conditions
apply. -/
def art107PaymentTimely (usedArea totalArea : Nat) (paid start : Date) : Bool :=
  !art107ConditionsApply usedArea totalArea || decide (paid ≤ start)

/-- Source: DL 17/2024 [decreto] art. 107 n.º 2 (vigor 1900-01-01). OE art. 5 n.os 7 and 11 apply only if the semester
total of contrapartidas exceeds 1 000 € (and the use exceeds half the area). -/
def art107OEn7n11Apply (usedArea totalArea : Nat) (semesterTotal : Cents) : Bool :=
  art107ConditionsApply usedArea totalArea && decide (100000 < semesterTotal)

theorem art107_exactly_half_exempt (a : Nat) (p s : Date) (t : Cents) :
    art107PaymentTimely a (2 * a) p s = true ∧ art107OEn7n11Apply a (2 * a) t = false := by
  simp [art107PaymentTimely, art107OEn7n11Apply, art107ConditionsApply]

theorem art107_threshold_only_above_half (u a : Nat) (t : Cents) (h : art107OEn7n11Apply u a t = true) :
    art107ConditionsApply u a = true := by
  simp only [art107OEn7n11Apply, Bool.and_eq_true] at h; exact h.1

/-! ## Art. 108 -/

/-- Source: DL 17/2024 [decreto] art. 108 n.º 1 (vigor 1900-01-01). Deadline for services to send ESTAMO the
information on real-estate operations. -/
def art108InfoDeadline : Date := ⟨2025, 2, 15⟩

/-- Source: DL 17/2024 [decreto] art. 108 n.º 2 (vigor 1900-01-01). Deadline for ESTAMO to give DGO access. -/
def art108DGOAccessDeadline : Date := ⟨2025, 3, 15⟩

theorem art108_estamo_window : art108InfoDeadline.addDays 28 = art108DGOAccessDeadline := by decide +kernel

/-! ## Art. 110 -/

/-- Source: DL 17/2024 [decreto] art. 110 n.º 2 (vigor 1900-01-01). Cap on the 2024 charge from onerosity of Armed Forces
operational property: 180 000 000 €. -/
def art110Cap : Cents := 18000000000

/-- Source: DL 17/2024 [decreto] art. 110 n.º 1 (vigor 1900-01-01). Onerosity applies; the n.º 2 cap binds only the 2024
charge. -/
def art110ChargeAllowed (year : Nat) (charge : Cents) : Bool := year != 2024 || decide (charge ≤ art110Cap)

/-! ## Art. 114 -/

inductive PropOwner | state | institute | region | municipality | seeCompany | seeCompanyFund | privateOwner
  deriving DecidableEq, Repr

inductive Acquirer | stateService | institute
  deriving DecidableEq, Repr

/-- Source: DL 17/2024 [decreto] art. 114 n.º 2 (vigor 1900-01-01). An announcement is complete when it identifies the
acquirer, the characteristics and location, gives a period of at least 10 days and an electronic channel. -/
def art114AnnouncementValid (identifiesAcquirer characteristics location electronic : Bool) (periodDays : Nat) : Bool :=
  identifiesAcquirer && characteristics && location && electronic && decide (10 ≤ periodDays)

/-- Source: DL 17/2024 [decreto] art. 114 n.º 3 (vigor 1900-01-01). The market consultation may be dispensed if no bids
came in a procedure in the last 12 months or in cases a)-e). -/
def art114Dispensable (noBidsMonthsAgo : Option Nat) (o : PropOwner) (a : Acquirer)
    (occupiedOrContiguous uniqueTechnicalFeatures : Bool) : Bool :=
  (match noBidsMonthsAgo with | some k => decide (k ≤ 12) | none => false) ||
  (o == .state && a == .institute) ||
  (o == .institute) ||
  (o == .region || o == .municipality || o == .seeCompany || o == .seeCompanyFund) ||
  occupiedOrContiguous || uniqueTechnicalFeatures

/-- Source: DL 17/2024 [decreto] art. 114 n.º 5 (vigor 1900-01-01). The request to ESTAMO carries the cost-benefit
analysis, the budget-cover declaration and, when applicable, the multi-year commitment record. -/
def art114RequestComplete (cba cover : Bool) (multiYear commitmentRecord : Bool) : Bool :=
  cba && cover && (!multiYear || commitmentRecord)

/-- A State service buying from a private owner, with no other ground, must consult the market; buying from a State
institute it need not (b)). -/
theorem art114_institute_owner_dispensed :
    art114Dispensable none .privateOwner .stateService false false = false ∧
    art114Dispensable none .institute .stateService false false = true ∧
    art114Dispensable none .state .stateService false false = false ∧
    art114Dispensable (some 13) .privateOwner .institute false false = false := by decide

/-! ## Art. 115 -/

/-- Source: DL 17/2024 [decreto] art. 115 n.º 2 (vigor 1900-01-01). Additional lease dispensations: provisional
installation or emergency/transition housing, in both cases a term of at most six months with no renewal. -/
def art115ExtraDispensation (provisionalOrEmergency : Bool) (termMonths : Nat) (renewable : Bool) : Bool :=
  provisionalOrEmergency && decide (termMonths ≤ 6) && !renewable

/-- Source: DL 17/2024 [decreto] art. 115 n.º 1 (vigor 1900-01-01). The art. 114 procedure applies to leases; with
n.º 2 the consultation is dispensable on the art. 114 grounds or the n.º 2 ones. -/
def art115ConsultationDispensable (art114Ground : Bool) (provisionalOrEmergency : Bool) (termMonths : Nat)
    (renewable : Bool) : Bool :=
  art114Ground || art115ExtraDispensation provisionalOrEmergency termMonths renewable

inductive Region | lisboa | porto | otherAML | otherAMP | algarveFunchalAveiro | rest
  deriving DecidableEq, Repr

inductive Use | housing | office | storage
  deriving DecidableEq, Repr

/-- Source: DL 17/2024 [decreto] art. 115 n.º 3 a) (vigor 1900-01-01). Ceiling of the unit value per m², in cents. -/
def art115Ceiling : Region → Use → Cents
  | .lisboa, .housing => 1100 | .lisboa, .office => 1800 | .lisboa, .storage => 600
  | .porto, .housing => 900 | .porto, .office => 1400 | .porto, .storage => 500
  | .otherAML, .housing => 900 | .otherAML, .office => 1450 | .otherAML, .storage => 350
  | .otherAMP, .housing => 700 | .otherAMP, .office => 1100 | .otherAMP, .storage => 300
  | .algarveFunchalAveiro, .housing => 700 | .algarveFunchalAveiro, .office => 700
  | .algarveFunchalAveiro, .storage => 250
  | .rest, .housing => 600 | .rest, .office => 600 | .rest, .storage => 250

/-- Source: DL 17/2024 [decreto] art. 115 n.º 3 c) (vigor 1900-01-01). Maximum gross private area in m². -/
def art115MaxArea : Use → Nat
  | .housing => 200 | .office => 500 | .storage => 1000

/-- Source: DL 17/2024 [decreto] art. 115 n.º 3 (vigor 1900-01-01). Dispensation from the ESTAMO valuation: unit value
within the table, for offices at most 15 m² per worker (b)), area within the c) cap, cumulatively. -/
def art115ValuationDispensed (r : Region) (u : Use) (unitValue : Cents) (area workers : Nat) : Bool :=
  decide (unitValue ≤ art115Ceiling r u) &&
  (u != .office || decide (area ≤ 15 * workers)) &&
  decide (area ≤ art115MaxArea u)

theorem art115_table_not_monotone :
    art115Ceiling .porto .office < art115Ceiling .otherAML .office ∧
    art115Ceiling .otherAML .storage < art115Ceiling .porto .storage ∧
    art115Ceiling .algarveFunchalAveiro .office = art115Ceiling .algarveFunchalAveiro .housing := by decide

theorem art115_lisboa_max : ∀ r u, art115Ceiling r u ≤ art115Ceiling .lisboa u := by
  intro r u; cases r <;> cases u <;> decide

/-- An office of 500 m² needs at least 34 workers to be dispensed (15 × 33 = 495 < 500). -/
theorem art115_office_workers :
    art115ValuationDispensed .lisboa .office 1800 500 33 = false ∧
    art115ValuationDispensed .lisboa .office 1800 500 34 = true := by decide

/-- Source: DL 17/2024 [decreto] art. 115 n.º 4 (vigor 1900-01-01). When the sectoral minister is competent, the ESTAMO
opinion goes to the interested service, which submits the proposal (true) instead of ESTAMO (false). -/
def art115ServiceSubmits (sectoralCompetent : Bool) : Bool := sectoralCompetent

/-! ## Art. 117 -/

/-- Source: DL 17/2024 [decreto] art. 117 n.º 1 (vigor 1900-01-01). Deadline for the AMA opinion: 20 days. -/
def art117OpinionDeadline (requested : Date) : Date := requested.addDays 20

/-- Source: DL 17/2024 [decreto] art. 117 n.º 4 (vigor 1900-01-01). Concluding, renewing or terminating a lease for a
public service counter is valid only with prior communication to ESTAMO (n.º 2) and a prior favourable AMA opinion
(n.º 1); otherwise null. -/
def art117ActValid (communicatedToESTAMO : Bool) (amaOpinion : Option Bool) : Bool :=
  communicatedToESTAMO && amaOpinion == some true

theorem art117_silence_blocks (c : Bool) : art117ActValid c none = false := by
  simp [art117ActValid]

/-! ## Art. 127 -/

/-- Source: DL 17/2024 [decreto] art. 127 n.º 1 (vigor 1900-01-01). A promotion (incl. the n.º 2 changes) proceeds with
the prior favourable sectoral dispatch and the authorisation of the Public Administration and finance members; higher
education applying DL 239/2007 is exempt (n.º 3). Regional/local bodies: their own organ (`ownOrganDispatch`). -/
def art127PromotionAllowed (regionalOrLocal higherEdDL239 sectoralDispatch apFinanceAuth ownOrganDispatch : Bool) :
    Bool :=
  if higherEdDL239 then true
  else if regionalOrLocal then ownOrganDispatch
  else sectoralDispatch && apFinanceAuth

/-- Source: DL 17/2024 [decreto] art. 127 n.º 4 (vigor 1900-01-01). Use of the LTFP art. 38 negotiation mechanism:
evidence of attraction difficulty, budget cover and the prior joint dispatch. -/
def art127NegotiationAllowed (attractionDifficulty budgetCover dispatch : Bool) : Bool :=
  attractionDifficulty && budgetCover && dispatch

/-- Source: DL 17/2024 [decreto] art. 127 n.º 5 (vigor 1900-01-01). Mobility pay supplement (also on consolidation,
n.º 6): public interest, dispatch and the four cumulative requirements a)-d). -/
def art127MobilitySupplement (publicInterest dispatch budget urgentNeed noExternalRecruitment staffDecline : Bool) :
    Bool :=
  publicInterest && dispatch && budget && urgentNeed && noExternalRecruitment && staffDecline

/-- Source: DL 17/2024 [decreto] art. 127 n.º 7 a) (vigor 1900-01-01). Management-option pay changes: at most 5 % of
all workers, each by at most one position, within the legal requirements and the initial appropriation. -/
def art127ManagementOptionOk (legalReqs withinAppropriation : Bool) (changed totalWorkers positions : Nat) : Bool :=
  legalReqs && withinAppropriation && decide (100 * changed ≤ 5 * totalWorkers) && decide (positions ≤ 1)

/-- Source: DL 17/2024 [decreto] art. 127 n.º 7 b) (vigor 1900-01-01). Performance prize up to the legal amount and up
to one monthly base pay. -/
def art127PrizeOk (legalReqs withinAppropriation : Bool) (prize legalMax monthlyBase : Cents) : Bool :=
  legalReqs && withinAppropriation && decide (prize ≤ legalMax) && decide (prize ≤ monthlyBase)

/-- Source: DL 17/2024 [decreto] art. 127 n.º 9 (vigor 1900-01-01). Upward inter-career/category mobility bars
replacing the worker in the origin career, unless the mobility happened without the origin service's agreement. -/
def art127ReplacementAllowed (upwardMobility withoutOriginAgreement : Bool) : Bool :=
  !upwardMobility || withoutOriginAgreement

/-- With 19 workers no management-option change is possible (5 % of 19 < 1); with 20, exactly one. -/
theorem art127_small_services :
    art127ManagementOptionOk true true 1 19 1 = false ∧ art127ManagementOptionOk true true 1 20 1 = true ∧
    art127ManagementOptionOk true true 2 20 1 = false := by decide

/-! ## Art. 129 -/

/-- Source: DL 17/2024 [decreto] art. 129 n.º 1 (vigor 1900-01-01). Exceptional authorisation of recruitment procedures
for candidates without an open-ended public bond (or with pay increase): exceptional grounds and requirements a)-e);
n.º 2: the administration may open them only then; n.º 9: not for the local subsector. -/
def art129ProcedureAllowed (localSubsector exceptional publicInterest noInternalStaff budgetCover infoDuties
    sectoralOpinion jointAuth : Bool) : Bool :=
  !localSubsector && exceptional && publicInterest && noInternalStaff && budgetCover && infoDuties && sectoralOpinion && jointAuth

/-- Source: DL 17/2024 [decreto] art. 129 n.º 4 (vigor 1900-01-01). One year after the authorisation without a
homologated final list, a new authorisation is needed to continue. -/
def art129NeedsReauthorisation (authorised today : Date) (homologated : Bool) : Bool :=
  !homologated && decide (addMonths authorised 12 ≤ today)

/-- Source: DL 17/2024 [decreto] art. 129 n.º 5 (vigor 1900-01-01). Fixed-term researcher hiring without the opinion,
when needed for programmes and paid exclusively from FCT transfers, project own revenue or EU/international funds. -/
def art129ResearcherExempt (publicResearchInstitution needed exclusivelyEligibleFunding : Bool) : Bool :=
  publicResearchInstitution && needed && exclusivelyEligibleFunding

/-- Source: DL 17/2024 [decreto] art. 129 n.º 7 (vigor 1900-01-01). Camões (n.º 7) and IEFP (n.º 8, also requiring
recognised training activity) may open fixed-term procedures without the opinion if a)-e) of n.º 1 hold. -/
def art129CamoesIefpAllowed (fixedTerm noOpenEndedBond neededInProjectTerm reqsAtoE iefpTrainingOk : Bool) : Bool :=
  fixedTerm && noOpenEndedBond && neededInProjectTerm && reqsAtoE && iefpTrainingOk

/-- Source: DL 17/2024 [decreto] art. 129 n.º 6 (vigor 1900-01-01). Hirings after procedures in breach are null. -/
def art129HiringValid (procedureCompliant : Bool) : Bool := procedureCompliant

theorem art129_reauth_example :
    art129NeedsReauthorisation ⟨2024, 3, 1⟩ ⟨2025, 2, 28⟩ false = false ∧
    art129NeedsReauthorisation ⟨2024, 3, 1⟩ ⟨2025, 3, 1⟩ false = true ∧
    art129NeedsReauthorisation ⟨2024, 3, 1⟩ ⟨2026, 3, 1⟩ true = false := by decide

/-! ## Art. 132 -/

/-- The n.º 3 requirements a)-f). -/
structure Art132Reqs where
  budgetProposalIncludesCost : Bool  -- a)
  staffAppropriation : Bool          -- b)
  indispensable : Bool               -- c)
  noRedeployableStaff : Bool         -- d)
  infoDuties : Bool                  -- e)
  otherLegal : Bool                  -- f)

/-- Source: DL 17/2024 [decreto] art. 132 n.º 3 (vigor 1900-01-01). All requirements, d) waived for SEE companies. -/
def art132ReqsMet (r : Art132Reqs) (seeCompany : Bool) : Bool :=
  r.budgetProposalIncludesCost && r.staffAppropriation && r.indispensable &&
  (seeCompany || r.noRedeployableStaff) && r.infoDuties && r.otherLegal

/-- Source: DL 17/2024 [decreto] art. 132 n.º 1 (vigor 1900-01-01). Autonomous recruitment: express authorisation in the
approved activity plan and budget, plus the n.º 3 requirements at the time of recruitment. -/
def art132AutonomousAllowed (authorisedInPlan : Bool) (r : Art132Reqs) (seeCompany : Bool) : Bool :=
  authorisedInPlan && art132ReqsMet r seeCompany

/-- Source: DL 17/2024 [decreto] art. 132 n.º 4 (vigor 1900-01-01). Exceptional recruitment authorised by finance after a
favourable sectoral dispatch: relevant public interest, n.º 3 requirements, and the plan approved or submitted complete
with a favourable opinion of the supervisory body. -/
def art132ExceptionalAllowed (publicInterest sectoralDispatch financeAuth : Bool) (r : Art132Reqs) (seeCompany : Bool)
    (planApproved planSubmittedComplete supervisoryFavourable : Bool) : Bool :=
  publicInterest && sectoralDispatch && financeAuth && art132ReqsMet r seeCompany &&
  (planApproved || (planSubmittedComplete && supervisoryFavourable))

/-- Source: DL 17/2024 [decreto] art. 132 n.º 6 (vigor 1900-01-01). 2023 authorisations stay valid six more months if
the selection procedure is ongoing. -/
def art132Authorisation2023Valid (originalExpiry today : Date) (selectionOngoing : Bool) : Bool :=
  decide (today ≤ originalExpiry) || (selectionOngoing && decide (today ≤ addMonths originalExpiry 6))

/-- Source: DL 17/2024 [decreto] art. 132 n.º 9 (vigor 1900-01-01). Contracts up to six months (renewals included) are
authorised by the board, outside n.º 4; an exceptional extension of at most six more months requires a), b), c), e)
and f) of n.º 3. -/
def art132ShortContractAllowed (months : Nat) (exceptionalExtension : Bool) (r : Art132Reqs) : Bool :=
  decide (months ≤ 6) ||
  (exceptionalExtension && decide (months ≤ 12) && r.budgetProposalIncludesCost && r.staffAppropriation &&
    r.indispensable && r.infoDuties && r.otherLegal)

theorem art132_short_contract_max_12 (m : Nat) (e : Bool) (r : Art132Reqs)
    (h : art132ShortContractAllowed m e r = true) : m ≤ 12 := by
  simp only [art132ShortContractAllowed, Bool.or_eq_true, Bool.and_eq_true, decide_eq_true_eq] at h
  omega

theorem art132_extension_drops_d :
    art132ShortContractAllowed 12 true ⟨true, true, true, false, true, true⟩ = true ∧
    art132AutonomousAllowed true ⟨true, true, true, false, true, true⟩ false = false := by decide

/-- Source: DL 17/2024 [decreto] art. 132 n.º 11 (vigor 1900-01-01). Hirings in breach of the article are null. -/
def art132HiringValid (compliant : Bool) : Bool := compliant

/-! ## Art. 133 -/

/-- Source: DL 17/2024 [decreto] art. 133 n.º 1 (vigor 1900-01-01). Open-ended replacement in an SEE company: same
function, worker left for a cause not attributable to the employer, permanent needs, and pay at the career base (a)) or
annualised cost not above the replaced worker's (b)). -/
def art133ReplacementAllowed (sameFunction notEmployerCause permanentNeed : Bool)
    (pay careerBase newAnnualCost oldAnnualCost : Cents) : Bool :=
  sameFunction && notEmployerCause && permanentNeed &&
  (pay == careerBase || decide (newAnnualCost ≤ oldAnnualCost))

/-- Source: DL 17/2024 [decreto] art. 133 n.º 2 (vigor 1900-01-01). No increase of headcount nor of staff costs over the
previous year, and the art. 132 n.º 3 requirements met. -/
def art133NoGrowth (headcount prevHeadcount : Nat) (staffCost prevStaffCost : Cents) (art132Reqs : Bool) : Bool :=
  decide (headcount ≤ prevHeadcount) && decide (staffCost ≤ prevStaffCost) && art132Reqs

/-- Source: DL 17/2024 [decreto] art. 133 n.º 3 (vigor 1900-01-01). Communication to DGTF within 10 working days of the
contract's effects. -/
def art133CommunicationTimely (workingDaysElapsed : Nat) : Bool := decide (workingDaysElapsed ≤ 10)

/-! ## Art. 134 -/

/-- Source: DL 17/2024 [decreto] art. 134 n.º 1 (vigor 1900-01-01). Operating-expense / turnover ratio (net of legal
impacts) not above 2023, by cross-multiplication with positive turnovers; SNS hospitals excluded (n.º 6). -/
def art134RatioOk (snsHospital : Bool) (opex turnover opex23 turnover23 : Cents) : Bool :=
  snsHospital || decide (opex * turnover23 ≤ opex23 * turnover)

/-- Source: DL 17/2024 [decreto] art. 134 n.º 4 (vigor 1900-01-01). Adjusted operating expenses not above 2023. -/
def art134OpexOk (snsHospital : Bool) (adjOpex opex23 : Cents) : Bool :=
  snsHospital || decide (adjOpex ≤ opex23)

/-- Source: DL 17/2024 [decreto] art. 134 n.º 5 (vigor 1900-01-01). Reading A: an increase over the nominal 2023 value
needs finance authorisation and either exceptional grounds or turnover growth in at least the same proportion. -/
def art134IncreaseOkA (snsHospital : Bool) (adjOpex opex23 turnover turnover23 : Cents)
    (financeAuth exceptional : Bool) : Bool :=
  art134OpexOk snsHospital adjOpex opex23 ||
  (financeAuth && (exceptional || decide (adjOpex * turnover23 ≤ opex23 * turnover)))

/-- Source: DL 17/2024 [decreto] art. 134 n.º 5 (vigor 1900-01-01). Reading B: growth up to last year's inflation
(milli-percent) is free; only growth beyond it needs the n.º 5 route. -/
def art134IncreaseOkB (snsHospital : Bool) (adjOpex opex23 turnover turnover23 : Cents) (inflation : Rate)
    (financeAuth exceptional : Bool) : Bool :=
  snsHospital || decide (adjOpex * 100000 ≤ opex23 * (100000 + inflation)) ||
  (financeAuth && (exceptional || decide (adjOpex * turnover23 ≤ opex23 * turnover)))

theorem art134_readings_differ :
    art134IncreaseOkA false 102 100 100 100 false false = false ∧
    art134IncreaseOkB false 102 100 100 100 3000 false false = true := by decide

/-- The proportional-turnover route of n.º 5 is the n.º 1 ratio test itself. -/
theorem art134_proportional_route_is_ratio_test (o o23 t t23 : Cents) :
    decide (o * t23 ≤ o23 * t) = art134RatioOk false o t o23 t23 := by
  simp [art134RatioOk]

/-! ## Art. 135 -/

/-- Source: DL 17/2024 [decreto] art. 135 n.º 1 (vigor 1900-01-01). Threshold for a "novo investimento com expressão
material": the lesser of 10 000 000 € and 10 % of the company's annual budget. -/
def art135Threshold (annualBudget : Cents) : Int := min (1000000000 * 10) annualBudget

/-- Source: DL 17/2024 [decreto] art. 135 n.º 1 (vigor 1900-01-01). A new investment (not in last year's plan, net of
EU grants) counts if its expected spending in some year reaches the threshold (compared ×10 to keep 10 % exact). -/
def art135NewMaterialInvestment (inLastYearPlan : Bool) (yearlySpendNetOfGrants : List Cents) (annualBudget : Cents) :
    Bool :=
  !inLastYearPlan && yearlySpendNetOfGrants.any (fun s => decide (art135Threshold annualBudget ≤ 10 * s))

/-- Source: DL 17/2024 [decreto] art. 135 n.º 3 (vigor 1900-01-01). Annex III financial companies are left out of the
debt-growth calculation. -/
def art135Counted (annexIIIFinancial : Bool) : Bool := !annexIIIFinancial

theorem art135_small_company_percent_binds (b : Cents) (h : b ≤ 10000000000) : art135Threshold b = b := by
  unfold art135Threshold; simp only [Cents] at *; omega

theorem art135_examples :
    art135NewMaterialInvestment false [400000000, 600000000] 5000000000 = true ∧
    art135NewMaterialInvestment false [999999999] 50000000000 = false ∧
    art135NewMaterialInvestment true [2000000000] 50000000000 = false := by decide

/-! ## Art. 158 -/

inductive RentDataBasis | data2023 | data2024 | unspecified
  deriving DecidableEq, Repr

/-- Source: DL 17/2024 [decreto] art. 158 n.º 1 (vigor 1900-01-01). For processing month `m` of 2024: on 2023 data until
July or until the 2024 data are complete (month `completedIn`), then on 2024 data (n.º 3). -/
def art158Basis (completedIn : Option Nat) (m : Nat) : RentDataBasis :=
  match completedIn with
  | some c => if c ≤ m then .data2024 else if m ≤ 7 then .data2023 else .unspecified
  | none => if m ≤ 7 then .data2023 else .unspecified

/-- Source: DL 17/2024 [decreto] art. 158 n.º 3 (vigor 1900-01-01). Retroactive top-up back to January 2024 for each
month already paid on 2023 data, only where the 2024 amount is more favourable. -/
def art158RetroTopUp (paid2023 : List (Cents × Cents)) : Int :=
  (paid2023.map (fun p => max 0 (p.2 - p.1))).foldl (· + ·) 0

theorem art158_gap_after_july : art158Basis none 8 = .unspecified ∧ art158Basis (some 9) 8 = .unspecified ∧
    art158Basis (some 5) 8 = .data2024 ∧ art158Basis (some 9) 7 = .data2023 := by decide

/-- The top-up never claws back: each month contributes a non-negative amount. -/
theorem art158_topup_nonneg (a b : Cents) : 0 ≤ art158RetroTopUp [(a, b)] := by
  simp [art158RetroTopUp]; omega

/-! ## Art. 159 -/

/-- Source: DL 17/2024 [decreto] art. 159 n.º 2 (vigor 1900-01-01). Maximum IEFP transfer to AML Centros Qualifica
outside its own and the Ministry of Education networks: 1 481 896,74 €. -/
def art159Cap : Cents := 148189674

/-- Source: DL 17/2024 [decreto] art. 159 n.º 1 (vigor 1900-01-01). Financing allowed during 2024, to centres outside
the IEFP and Ministry of Education networks with an ANQEP operating authorisation, within the cap. -/
def art159TransferAllowed (year : Nat) (outsideNetworks anqepAuthorised : Bool) (total : Cents) : Bool :=
  year == 2024 && outsideNetworks && anqepAuthorised && decide (total ≤ art159Cap)

/-- Source: DL 105/2026 [decreto] art. 171 n.º 2 (vigor 2026-05-26). The 2026 cap on the same transfer, for comparison. -/
def art159Cap2026 : Cents := 148189674

theorem art159_same_cap_2026 : art159Cap = art159Cap2026 := rfl

/-! ## Art. 160 -/

/-- Source: DL 17/2024 [decreto] art. 160 n.º 2 (vigor 1900-01-01). Literal cap: "4 211 632 milhões de euros", in cents. -/
def art160CapLiteral : Cents := 4211632 * 1000000 * 100

/-- Reading of the cap as 4 211 632 € (cents). -/
def art160CapAmountOnly : Cents := 4211632 * 100

/-- Source: DL 105/2026 [decreto] art. 172 n.º 2 (vigor 2026-05-26). The same provision in 2026: 4 211 632,00 €. -/
def art160Cap2026 : Cents := 421163200

/-- Source: DL 17/2024 [decreto] art. 160 n.º 2 (vigor 1900-01-01). Transfer of own revenue to ICNF, APA, DGEG and DGT for
PRR Climate Transition project follow-up, within the global cap. -/
def art160TransferAllowed (cap : Cents) (forPRRClimateFollowUp : Bool) (total : Cents) : Bool :=
  forPRRClimateFollowUp && decide (total ≤ cap)

/-- Finding: the amount of art. 160 n.º 2 has a writing error. The theorem proves that the printed
cap admits a transfer of a trillion euros and is a million times `art160Cap2026`; it is not claimed
that the cap has no effect, and the 2026 amount is not confirmed, because DL 105/2026 is not in the
database. -/
theorem art160_literal_cap_non_binding :
    art160TransferAllowed art160CapLiteral true (1000000000000 * 100) = true ∧
    art160CapLiteral = 1000000 * art160Cap2026 ∧ art160CapAmountOnly = art160Cap2026 := by decide

/-- With and without the word «milhões», a transfer of 5 000 000 € has a different result. -/
theorem art160_readings_differ :
    art160TransferAllowed art160CapLiteral true 500000000 = true ∧
    art160TransferAllowed art160CapAmountOnly true 500000000 = false := by decide

end Law.Acts.DL_17_2024.P021
