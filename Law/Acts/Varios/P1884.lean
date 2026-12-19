import Law.Common

/-!
# Varios batch 1884 — DL 224/2006 (teachers unfit for teaching), DL 276/2007 (inspection services),
# DL 273/2009 (sports development programme contracts), DL 14/2011 (justice modernisation fund),
# DL 70/2011 (non-validity of 1974 decrees), DL 1/2013 (BAS, special eviction procedure),
# DL 50/2013 (alcoholic beverages)

## Articles formalized (text read from `data/dre.sqlite3`)
* `DL 224/2006 [decreto]` art. 18 (30-day term for the joint order of art. 8 n.º 2).
* `DL 276/2007 [corpo]` art. 8 (ordinary vs extraordinary actions, annual plan by 30 November of the
  previous year), art. 15 (homologation / delegation, external effect, 60-day information duty,
  participation to the Public Prosecutor after homologation), art. 20 (impediments: kinship, previous
  functions < 3 years or accumulation, lodging).
* `DL 273/2009 [corpo]` art. 16 (40 % threshold, restitution of the excess), art. 18 (multi-year
  contracts up to 4 years, annual revision on expected revenue drop), art. 20 (certification unless
  support < 50 000 €), art. 21 (revision rights, 30-day answer), art. 22 (duodecimal addendum, at most
  three months, offset or restitution), art. 26 (cessation grounds, 30-day notification).
* `DL 14/2011 [corpo]` art. 5 (revenue shares 50 % / 5 % / 50 %, quarterly transfer, carry-over),
  art. 9 (regulation within 30 days of entry into force, beneficiaries).
* `DL 1/2013 [corpo]` art. 12 (10-day proof of the execution fee; silence = desistance of the payment
  claim), art. 22 n.º 3 (0,2 UC fee; other numbers point to RCP table II), art. 26 (procedure value).
* `DL 50/2013 [decreto]` art. 2 (beverage classification), art. 3 (prohibitions), art. 6 (closure of
  at most 12 hours), art. 8 (gravity of the infractions), art. 9 (accessory sanctions, ≤ 2 years),
  art. 11 (transitional survival of Portaria 390/2002).

## Modelling choices
* Calendar-day terms use `Date.addDays` from the trigger day (trigger not counted). No counting rule
  outside these articles is applied. Where an article gives no trigger (DL 224/2006 art. 18) or the
  trigger is the act's entry into force (DL 14/2011 art. 9), it is an input date.
* Money in cents, rates in milli-percent; the UC is a parameter (in cents). The 0,2 UC fee is kept
  exact as `uc * 2` tenths of a cent.
* DL 1/2013 art. 26: "renda de dois anos e meio" read with a monthly rent → 30 monthly rents.
* DL 50/2013 art. 3 n.º 4 d): "entre as 0 e as 8 horas" read on minute-of-day `m < 480` (8:00 itself
  outside the ban); the boundary minute is a reading, not a finding. "Menores", "notoriamente
  embriagado", "aparente possuir anomalia psíquica" are Bool inputs. The spirit-drink threshold of
  art. 2 c) (fixed by Reg. (CE) 110/2008, not in the DB text) is a parameter.
* DL 50/2013 art. 8: only gravity is encoded; the RJCE amounts are outside the batch.

## Theorems
* `art15_effect_iff_delegation` (DL 276/2007): the director's decision has immediate external effect
  exactly when homologation was delegated.
* `art20_collateral_cutoff`: collateral kin of the 3rd degree bar the inspector, the 4th does not;
  `art20_previous_cutoff`: the bar on former workplaces ends after exactly three years.
* `art16_restitution_zero_iff` (DL 273/2009); `art20_cliff`: certification required at 50 000 €
  exactly, waived one cent below; `art22_total_le_quarter`: the duodecimal addendum never pays more
  than a quarter of the previous year's amount; `art22_settles`.
* `art5_shares_le_whole` (DL 14/2011).
* `art26_monotone` (DL 1/2013).
* `art3_health_restaurant_banned_all_day`: a restaurant inside a health establishment is banned at
  every hour, even though restaurants are exempt from the night ban; `art3_fuel_restaurant_allowed`:
  a restaurant in a motorway service station is never banned by n.º 4 (n.º 6 + d) i)).
* `art8_consumption_not_listed`: the consumption ban of art. 3 n.º 2 is not a contraordenação under
  art. 8 (see notes).

## Notes (not findings)
* DL 14/2011 art. 5 n.º 2 still names alínea d) of n.º 1, which is revoked; harmless (no transfer
  rule is lost for a live alínea). It gives no transfer timing for a), b) and e).
* DL 50/2013 art. 8 n.º 1 lists n.ºs 1, 4, 7 and 9 of art. 3, not n.º 2 (consumption by minors or
  drunk persons): that ban carries no coima under art. 8. A policy choice (the targets are the
  sellers), not an inconsistency.
* DL 276/2007 art. 15 n.ºs 5 and 7 tie forwarding and participation to *ministerial* homologation;
  under delegation (n.º 2) the director homologates. Read as covering delegated homologation too.
* DL 273/2009 art. 16 n.º 4 "violação do presente artigo" read as exceeding the contractual cap.

## Left out (triage)
* DL 70/2011 arts. 3, 4, 19: lists of 1974 decree-laws declared no longer in force.

## Findings
None.
-/

namespace Law.Acts.Varios.P1884

open Law

/-! ## DL 224/2006 — art. 18 -/

/-- Source: DL 224/2006 [decreto] art. 18 (vigor 1900-01-01). The joint order of art. 8 n.º 2 is
approved within 30 days; the article states no trigger, so `start` is an input. -/
def dl224_art18_deadline (start : Date) : Date := start.addDays 30

/-! ## DL 276/2007 — arts. 8, 15, 20 -/

inductive Form | auditoria | inspeccao | inquerito | sindicancia | averiguacoes
  deriving DecidableEq, Repr

inductive Kind | ordinaria | extraordinaria deriving DecidableEq, Repr

/-- How an action came about. -/
structure ActionOrigin where
  /-- In the annual plan prepared by the head of the service and approved by the minister. -/
  inApprovedPlan : Bool
  /-- Ordered by despacho of the minister or of the head of the service. -/
  byDespacho : Bool
  deriving DecidableEq, Repr

/-- Source: DL 276/2007 [corpo] art. 8 n.ºs 3–4 (vigor 1900-01-01). Ordinary if in the approved annual
plan, extraordinary if ordered by despacho; otherwise not an inspection action of art. 8. -/
def art8_kind (o : ActionOrigin) : Option Kind :=
  if o.inApprovedPlan then some .ordinaria
  else if o.byDespacho then some .extraordinaria else none

/-- Source: DL 276/2007 [corpo] art. 8 n.º 3 (vigor 1900-01-01). The plan for year `y` is prepared
"até 30 de Novembro do ano anterior". -/
def art8_planDeadline (y : Nat) : Date := ⟨y - 1, 11, 30⟩

/-- Source: DL 276/2007 [corpo] art. 8 n.º 3 (vigor 1900-01-01). The plan was prepared in time. -/
def art8_planTimely (y : Nat) (prepared : Date) : Bool := decide (prepared ≤ art8_planDeadline y)

/-- Source: DL 276/2007 [corpo] art. 15 n.ºs 1–3 (vigor 1900-01-01). The head of service's decision
on the final report acquires external effect immediately only if the minister delegated
homologation; otherwise it awaits ministerial homologation. -/
def art15_immediateEffect (delegated : Bool) : Bool := delegated

/-- Source: DL 276/2007 [corpo] art. 15 n.º 2 (vigor 1900-01-01). Under delegation the reports must
still be reported to the minister. -/
def art15_mustInformTutela (delegated : Bool) : Bool := delegated

/-- Source: DL 276/2007 [corpo] art. 15 n.º 6 (vigor 1900-01-01). Public entities inspected must
report the measures adopted within 60 days of receiving the report. -/
def art15_infoDeadline (received : Date) : Date := received.addDays 60

/-- Source: DL 276/2007 [corpo] art. 15 n.º 7 (vigor 1900-01-01). Facts relevant to criminal or
contraordenação action are reported to the competent bodies, when they exist and after homologation. -/
def art15_mustParticipate (relevantFacts homologated : Bool) : Bool := relevantFacts && homologated

/-- Source: DL 276/2007 [corpo] art. 15 n.º 8 (vigor 1900-01-01). Reports go to the Tribunal de Contas
when the minister so decides and they contain matter of interest to it. -/
def art15_sendToTC (ministerDecides relevantToTC : Bool) : Bool := ministerDecides && relevantToTC

theorem art15_effect_iff_delegation (d : Bool) : art15_immediateEffect d = true ↔ d = true := by
  simp [art15_immediateEffect]

/-- Kinship of a person working at the inspected entity. -/
inductive Kin
  | recta (degree : Nat)       -- line recta, consanguinity or affinity
  | colateral (degree : Nat)   -- collateral line
  | none
  deriving DecidableEq, Repr

/-- Situation of an inspector w.r.t. the inspected entity. -/
structure InspCase where
  /-- Closest kinship (parentesco or afinidade) of someone working at the entity. -/
  kin : Kin
  /-- Years since the inspector last worked there (`none` = never). -/
  yearsSinceWorked : Option Nat
  /-- Currently works there in accumulation. -/
  accumulation : Bool
  deriving DecidableEq, Repr

/-- Source: DL 276/2007 [corpo] art. 20 n.º 2 a) (vigor 1900-01-01). Kinship bar: any degree of the
line recta, up to the 3rd degree of the collateral line. -/
def art20_kinBar : Kin → Bool
  | .recta _ => true
  | .colateral g => decide (g ≤ 3)
  | .none => false

/-- Source: DL 276/2007 [corpo] art. 20 n.º 2 b) (vigor 1900-01-01). Former workplace "há menos de
três anos" (years as completed years, a modelling choice), or accumulation. -/
def art20_workBar (c : InspCase) : Bool :=
  c.accumulation || (match c.yearsSinceWorked with | some y => decide (y < 3) | none => false)

/-- Source: DL 276/2007 [corpo] art. 20 n.º 2 a)–b) (vigor 1900-01-01). The inspector may not carry
out inspection or disciplinary actions at that entity. -/
def art20_barred (c : InspCase) : Bool := art20_kinBar c.kin || art20_workBar c

/-- Source: DL 276/2007 [corpo] art. 20 n.º 2 c) (vigor 1900-01-01). Lodging (paid or free) in an
establishment owned by officers of an entity under inspection is forbidden. -/
def art20_lodgingForbidden (ownedByOfficers underInspection : Bool) : Bool :=
  ownedByOfficers && underInspection

theorem art20_collateral_cutoff :
    art20_kinBar (.colateral 3) = true ∧ art20_kinBar (.colateral 4) = false := by decide

theorem art20_previous_cutoff :
    art20_barred ⟨.none, some 2, false⟩ = true ∧ art20_barred ⟨.none, some 3, false⟩ = false := by
  decide

/-! ## DL 273/2009 — arts. 16, 18, 20, 21, 22, 26 -/

/-- Source: DL 273/2009 [corpo] art. 16 n.º 1 (vigor 2019-03-27). Remuneration caps may be set when
public support under programme contracts is at least 40 % of the annual budget. -/
def art16_capAllowed (support budget : Cents) : Bool := decide (100 * support ≥ 40 * budget)

/-- Source: DL 273/2009 [corpo] art. 16 n.º 4 (vigor 2019-03-27). Restitution owed: the part of the
IRS-taxable remuneration (n.º 2) exceeding the contractual cap. -/
def art16_restitution (paid cap : Cents) : Cents := max 0 (paid - cap)

theorem art16_restitution_zero_iff (paid cap : Cents) :
    art16_restitution paid cap = 0 ↔ paid ≤ cap := by
  unfold art16_restitution; unfold Cents at *; omega

/-- Source: DL 273/2009 [corpo] art. 18 n.º 1 (vigor 2019-03-27). A programme contract may run for
more than one economic year, up to four years. -/
def art18_durationOk (years : Nat) : Bool := decide (1 ≤ years ∧ years ≤ 4)

/-- Source: DL 273/2009 [corpo] art. 18 n.º 2 (vigor 2019-03-27). Annual revision of a multi-year
contract, at the grantor's initiative, when a drop in its own revenue is expected. -/
def art18_revisable (years : Nat) (grantorInitiative revenueDropExpected : Bool) : Bool :=
  decide (years > 1) && grantorInitiative && revenueDropExpected

/-- Source: DL 273/2009 [corpo] art. 20 n.º 1 (vigor 1900-01-01). Accounts must be certified by a
ROC unless the support estimated for the year is below 50 000 €. -/
def art20_certRequired (estimatedSupport : Cents) : Bool := !decide (estimatedSupport < 5000000)

theorem art20_cliff : art20_certRequired 5000000 = true ∧ art20_certRequired 4999999 = false := by
  decide

/-- Source: DL 273/2009 [corpo] art. 21 n.ºs 1–2 (vigor 1900-01-01). Revision is possible under the
contract's own terms, by agreement, and always on a supervening unforeseen change making execution
excessively onerous for the beneficiary or manifestly unsuited to the public interest. -/
def art21_revisionAllowed (contractTerms agreement unforeseenChange onerousOrUnsuited : Bool) : Bool :=
  contractTerms || agreement || (unforeseenChange && onerousOrUnsuited)

/-- Source: DL 273/2009 [corpo] art. 21 n.º 4 (vigor 1900-01-01). Answer to a revision proposal at
most 30 days after receiving it. -/
def art21_answerDeadline (received : Date) : Date := received.addDays 30

/-- Source: DL 273/2009 [corpo] art. 22 n.º 2 (vigor 1900-01-01). The addendum lasts at most three
months. -/
def art22_durationOk (months : Nat) : Bool := decide (months ≤ 3)

/-- Source: DL 273/2009 [corpo] art. 22 n.º 1 (vigor 1900-01-01). Total paid under an addendum of
`months` months: one twelfth of the previous year's amount per month (exact, ×12 units). -/
def art22_paidTimes12 (prevYear : Cents) (months : Nat) : Int := prevYear * (min months 3)

/-- Source: DL 273/2009 [corpo] art. 22 n.º 3 (vigor 1900-01-01). Amounts paid are offset against the
new contract, or restituted in full if no new contract is signed: returns (offset, restitution). -/
def art22_settle (paid : Cents) (newContract : Bool) : Cents × Cents :=
  if newContract then (paid, 0) else (0, paid)

theorem art22_total_le_quarter (prev : Cents) (m : Nat) (h : 0 ≤ prev) :
    art22_paidTimes12 prev m ≤ 3 * prev := by
  unfold art22_paidTimes12; unfold Cents at *
  have : (min m 3 : Nat) ≤ 3 := Nat.min_le_right _ _
  have h2 : ((min m 3 : Nat) : Int) ≤ 3 := by exact_mod_cast this
  have := Int.mul_le_mul_of_nonneg_left h2 h
  omega

theorem art22_settles (p : Cents) (b : Bool) : (art22_settle p b).1 + (art22_settle p b).2 = p := by
  cases b <;> simp [art22_settle]

inductive CessGround
  | concluded          -- a)
  | impossible         -- b) not imputable to the executing entity
  | resolution         -- c)
  | missingDocuments   -- d)
  deriving DecidableEq, Repr

/-- Source: DL 273/2009 [corpo] art. 26 n.º 1 (vigor 2019-03-27). Ground b) requires the cause not
to be imputable to the executing entity and the impossibility to be objective and definitive; the
others apply as stated. -/
def art26_ceases (g : CessGround) (imputable objectiveDefinitive : Bool) : Bool :=
  match g with
  | .impossible => !imputable && objectiveDefinitive
  | _ => true

/-- Source: DL 273/2009 [corpo] art. 26 n.º 2 (vigor 2019-03-27). Notification to the other parties
within 30 days of knowing the ground. -/
def art26_notifyDeadline (known : Date) : Date := known.addDays 30

/-! ## DL 14/2011 — arts. 5, 9 -/

/-- Source: DL 14/2011 [corpo] art. 5 n.º 1 a), b), e) (vigor 2026-05-26). Shares of the Fund (in
milli-percent): 50 % of the court-fee surcharge on large litigants, 5 % of the State's share of road
coimas, 50 % of sales of forfeited goods; c) is a percentage set by portaria (input). -/
structure FundBases where
  surchargeLargeLitigants : Cents
  stateRoadCoimas : Cents
  recoveredTax : Cents
  forfeitedSales : Cents

def art5_share_a : Rate := 50000
def art5_share_b : Rate := 5000
def art5_share_e : Rate := 50000

/-- Source: DL 14/2011 [corpo] art. 5 n.º 1 (vigor 2026-05-26). Fund revenue from a)–c), e), in
10⁻⁵ cent, with `rateC` the portaria percentage for c); f)–h) are added as `other` (cents). -/
def art5_revenue (b : FundBases) (rateC : Rate) (other : Cents) : Int :=
  scaled b.surchargeLargeLitigants art5_share_a + scaled b.stateRoadCoimas art5_share_b +
  scaled b.recoveredTax rateC + scaled b.forfeitedSales art5_share_e + other * 100000

/-- Source: DL 14/2011 [corpo] art. 5 n.º 2 (vigor 2026-05-26). Revenue c) is transferred at the end
of each quarter of its economic year (quarter `q` ∈ 1..4 ends on the last day of month 3q). -/
def art5_transferDate (y q : Nat) : Date :=
  ⟨y, 3 * q, Date.daysInMonth y (3 * q)⟩

/-- Source: DL 14/2011 [corpo] art. 5 n.º 3 (vigor 2026-05-26). Year-end balances carry over. -/
def art5_openingBalance (prevClosing : Cents) : Cents := prevClosing

theorem art5_shares_le_whole (b : FundBases) (h1 : 0 ≤ b.surchargeLargeLitigants)
    (h2 : 0 ≤ b.stateRoadCoimas) (h3 : 0 ≤ b.forfeitedSales) :
    scaled b.surchargeLargeLitigants art5_share_a ≤ b.surchargeLargeLitigants * 100000 ∧
    scaled b.stateRoadCoimas art5_share_b ≤ b.stateRoadCoimas * 100000 ∧
    scaled b.forfeitedSales art5_share_e ≤ b.forfeitedSales * 100000 := by
  simp only [scaled, art5_share_a, art5_share_b, art5_share_e]; unfold Cents at *; omega

/-- Source: DL 14/2011 [corpo] art. 9 n.º 1 (vigor 1900-01-01). Regulation approved within 30 days
of the act's entry into force (`inForce` an input). -/
def dl14_art9_deadline (inForce : Date) : Date := inForce.addDays 30

inductive MJBody | servico | organismo | orgaoConsultivo | outraEstrutura | external
  deriving DecidableEq, Repr

/-- Source: DL 14/2011 [corpo] art. 9 n.º 3 (vigor 1900-01-01). Beneficiaries: services, bodies,
consultative organs and other structures of the Ministry of Justice. -/
def art9_eligible : MJBody → Bool
  | .external => false
  | _ => true

/-! ## DL 1/2013 — arts. 12, 22, 26 -/

inductive PaymentClaim | proceeds | desisted deriving DecidableEq, Repr

/-- Source: DL 1/2013 [corpo] art. 12 n.ºs 1–2 (vigor 2023-10-07). After the BAS notifies the
eviction decision, the applicant has 10 days to file proof of the execution fee; otherwise the
payment claim is treated as withdrawn. -/
def art12_deadline (notified : Date) : Date := notified.addDays 10

/-- Source: DL 1/2013 [corpo] art. 12 n.ºs 2–3 (vigor 2023-10-07). Outcome of the payment claim
given the date proof was filed (`none` = never). -/
def art12_outcome (notified : Date) (filed : Option Date) : PaymentClaim :=
  match filed with
  | some d => if d ≤ art12_deadline notified then .proceeds else .desisted
  | none => .desisted

/-- Source: DL 1/2013 [corpo] art. 22 n.º 3 (vigor 2023-10-07). Fee for the request of immediate
entry into the dwelling, paid by the applicant: 0,2 UC, kept exact as the numerator over 10
(`uc` in cents, result in tenths of a cent). n.ºs 1, 2 and 4 point to RCP table II. -/
def art22_entryFeeTimes10 (uc : Cents) : Int := uc * 2

/-- Source: DL 1/2013 [corpo] art. 26 (vigor 1900-01-01). Value of the special eviction procedure:
two and a half years of rent (30 monthly rents) plus rent in arrears. -/
def art26_value (monthlyRent arrears : Cents) : Cents := 30 * monthlyRent + arrears

theorem art26_monotone (r r' a a' : Cents) (hr : r ≤ r') (ha : a ≤ a') :
    art26_value r a ≤ art26_value r' a' := by
  unfold art26_value; unfold Cents at *; omega

/-! ## DL 50/2013 — arts. 2, 3, 6, 8, 9, 11 -/

inductive Bev | nonAlcoholic | naoEspirituosa | espirituosa deriving DecidableEq, Repr

/-- Source: DL 50/2013 [decreto] art. 2 b)–c) (vigor 1900-01-01). Classification by alcoholic
strength in 0,1 % vol units: above 0,5 % vol and below the spirit threshold (parameter, from Reg.
(CE) 110/2008) is "não espirituosa"; spirits (or equiparadas) as defined there. -/
def art2_classify (abv spiritThreshold : Nat) (spiritByDefinition : Bool) : Bev :=
  if spiritByDefinition || abv ≥ spiritThreshold then .espirituosa
  else if abv > 5 then .naoEspirituosa else .nonAlcoholic

/-- Source: DL 50/2013 [decreto] art. 2 a) (vigor 1900-01-01). Alcoholic beverages (beer, wine and the
other listed categories, spirits, and non-spirit drinks of c)). -/
def art2_alcoholic (listedCategory : Bool) (b : Bev) : Bool := listedCategory || b != .nonAlcoholic

/-- The buyer / consumer. -/
structure Person where
  minor : Bool
  notoriouslyDrunk : Bool
  apparentPsychicAnomaly : Bool
  deriving DecidableEq, Repr

/-- Source: DL 50/2013 [decreto] art. 3 n.º 1 (vigor 2015-07-01). Protected persons: minors, the
notoriously drunk, persons apparently with a psychic anomaly. -/
def art3_protected (p : Person) : Bool := p.minor || p.notoriouslyDrunk || p.apparentPsychicAnomaly

/-- How the drink is supplied. -/
structure Supply where
  facultar : Bool       -- given, with or without commercial aim
  sale : Bool
  makeAvailableCommercial : Bool
  publicPlace : Bool    -- public place or place open to the public
  deriving DecidableEq, Repr

/-- Source: DL 50/2013 [decreto] art. 3 n.º 1 (vigor 2015-07-01). Supply to a protected person in a
public place or place open to the public is forbidden. -/
def art3_n1_banned (s : Supply) (p : Person) : Bool :=
  s.publicPlace && (s.facultar || s.sale || s.makeAvailableCommercial) && art3_protected p

/-- Source: DL 50/2013 [decreto] art. 3 n.º 2 (vigor 2015-07-01). Protected persons may not consume
in public places or places open to the public. -/
def art3_n2_banned (publicPlace : Bool) (p : Person) : Bool := publicPlace && art3_protected p

inductive Venue
  | healthRestaurant   -- canteen, bar, restaurant open to the public inside a health establishment
  | vendingMachine
  | fuelStation        -- station on motorway / outside localities, incl. shops (n.º 6)
  | fuelRestaurant     -- restaurant/bar in such a station's buildings (excluded by n.º 6)
  | restaurant         -- d) i)
  | portAirportAirside -- d) ii)
  | nightlife          -- d) iii)
  | otherShop
  deriving DecidableEq, Repr

/-- Source: DL 50/2013 [decreto] art. 3 n.º 4 d) (vigor 2015-07-01). Night ban 0h–8h (minute of day
`m < 480`) except restaurants/bars, airside port/airport shops and nightlife venues. -/
def art3_nightBan (v : Venue) (m : Nat) : Bool :=
  decide (m < 480) &&
    match v with
    | .restaurant | .fuelRestaurant | .healthRestaurant | .portAirportAirside | .nightlife => false
    | _ => true

/-- Source: DL 50/2013 [decreto] art. 3 n.º 4 a)–d) (vigor 2015-07-01) and n.º 6. Supply, sale and
consumption banned in health-establishment restaurants, vending machines, motorway/out-of-town fuel
stations (incl. convenience shops, excluding restaurants), and at night. -/
def art3_n4_banned (v : Venue) (m : Nat) : Bool :=
  match v with
  | .healthRestaurant | .vendingMachine | .fuelStation => true
  | _ => art3_nightBan v m

/-- Source: DL 50/2013 [decreto] art. 3 n.º 5 (vigor 2015-07-01). For a vending-machine breach the
owner of the machine and the holder of the space are jointly liable. -/
def art3_n5_jointlyLiable (v : Venue) : Bool := v == .vendingMachine

/-- Source: DL 50/2013 [decreto] art. 3 n.ºs 7–8 (vigor 2015-07-01). In a show venue drinks must be
served in light, non-blunt containers, except fixed artistic venues with restaurant activity, fairs
with a reserved restaurant area, and delimited tasting areas. -/
def art3_lightContainerRequired (showVenue fixedArtisticWithRestaurant fairReservedArea tasting : Bool) :
    Bool :=
  showVenue && !(fixedArtisticWithRestaurant || fairReservedArea || tasting)

/-- Source: DL 50/2013 [decreto] art. 3 n.º 9 (vigor 2015-07-01). Restaurants, nightlife venues and the
n.º 8 venues may let drinks out of the licensed space only in light, non-blunt containers. -/
def art3_n9_takeawayOk (outsideLicensedSpace lightContainer : Bool) : Bool :=
  !outsideLicensedSpace || lightContainer

theorem art3_health_restaurant_banned_all_day (m : Nat) : art3_n4_banned .healthRestaurant m = true :=
  rfl

theorem art3_fuel_restaurant_allowed (m : Nat) : art3_n4_banned .fuelRestaurant m = false := by
  simp [art3_n4_banned, art3_nightBan]

theorem art3_night_boundary : art3_n4_banned .otherShop 479 = true ∧ art3_n4_banned .otherShop 480 = false := by
  decide

/-- Source: DL 50/2013 [decreto] art. 6 n.ºs 2–3 (vigor 1900-01-01). Provisional closure by the
inspecting authority, at most 12 hours, only if indispensable for evidence, seizure or
identification, or on flagrante delicto with serious danger of continuation. -/
def art6_closureOk (hours : Nat) (indispensable flagranteDanger : Bool) : Bool :=
  decide (hours ≤ 12) && (indispensable || flagranteDanger)

inductive Grav | grave | muitoGrave deriving DecidableEq, Repr

/-- Provision of art. 3 / art. 4 breached. -/
inductive Breach | art3 (n : Nat) | art4 deriving DecidableEq, Repr

/-- Source: DL 50/2013 [decreto] art. 8 n.ºs 1–2 (vigor 2021-07-28). Very serious economic
contraordenação: art. 3 n.ºs 1, 4, 7, 9; serious: art. 4; anything else is not listed. -/
def art8_gravity : Breach → Option Grav
  | .art3 n => if n = 1 ∨ n = 4 ∨ n = 7 ∨ n = 9 then some .muitoGrave else none
  | .art4 => some .grave

theorem art8_consumption_not_listed : art8_gravity (.art3 2) = none := by decide

/-- Source: DL 50/2013 [decreto] art. 9 (vigor 1900-01-01). Accessory sanctions for the art. 8
infractions: loss of the sale proceeds; interdiction of the related activity up to two years
(`months ≤ 24`). -/
def art9_sanctionOk (b : Breach) (interdictionMonths : Nat) : Bool :=
  (art8_gravity b).isSome && decide (interdictionMonths ≤ 24)

/-- Source: DL 50/2013 [decreto] art. 11 (vigor 1900-01-01). Portaria 390/2002 stays in force until
the art. 5 regulation is published, except where contrary to this decree-law — in particular no
exception may benefit anyone under 18. -/
def art11_portariaRuleApplies (art5RegPublished contrary exceptionForUnder18 : Bool) : Bool :=
  !art5RegPublished && !contrary && !exceptionForUnder18

end Law.Acts.Varios.P1884
