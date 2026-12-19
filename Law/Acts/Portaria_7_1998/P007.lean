import Law.Common
import Law.Prazos.Counting

/-!
# Portaria 7/1998 (Regulamento dos concursos de atribuição de casas de renda económica do IASFA), batch 007

## Articles formalized
* 1: admission to the competition (IASFA beneficiaries only) and the five exclusion grounds a)-e), with the
  n.º 3 exception to a) (house awarded to the ex-spouse by court decision or divorce partition).
* 3-A: definitions; the decidable ones are encoded: e) sobrelotação (required number of rooms), c) precariedade
  (with the "idade superior a 65 anos" limb), b) agregado unititulado. a), d), f) turn on judgment and are `Bool`
  inputs of `precarious`/`housingNeed`.
* 7: inscription period (30 consecutive days from the first business day after publication), timeliness of the
  form (delivered, or registered letter posted, by the end of the period), reduction allowed only when ≤ 10 houses.
* 8: exclusion of non-conforming / unclassifiable forms (n.º 3) and false declarations (n.º 4); 5-year ban (n.º 5),
  which feeds art. 1 n.º 2 d).
* 12: complaint against the classification list within 15 days of publication; suspensive effect.
* 13: allocation by list order; acceptance/refusal in writing within 15 days of notification.
* 15: lease signed within 8 days of receipt of acceptance; exclusion if the delay is imputable to the candidate.
* 16: rent: effort rate T = 0,067 × RMC/IAS rounded to the thousandth, capped at 23 %; rent floor 1 % of IAS;
  rent ceiling = renda condicionada maximum (parameter).

## Modelling choices and readings
* Day periods are offsets on an abstract day counter. Art. 7 n.º 5 says "dias seguidos"; arts. 12, 13, 15 just
  say "dias": whether those are counted under another regime (e.g. CPA) is not settled in these articles, so the
  counter for them is left abstract (offset `k` on whatever counter applies). Art. 7: the first business day is
  located with `Law.Prazos.firstFrom` (search window `W`), and that day is read as day 1 of the 30.
* Year periods (art. 1 n.º 2 b), art. 8 n.º 5) are computed on `Date` by shifting the year (29 February edge
  case not treated).
* Art. 1 n.º 2 c): "casa própria adequada" within 30 km of the service or of the target locality: the distance
  (in km) and adequacy (3-A a), judgment) are inputs.
* Art. 3-A e): "por cada casal, por cada adulto" read as couples plus adults not in a couple. Teenagers (12-17):
  pairs of the same sex share; a teenager without a same-sex partner gets a room ("por cada pessoa de sexo
  diferente"), i.e. ⌈boys/2⌉ + ⌈girls/2⌉. Under-12s: "por cada duas pessoas" read as ⌈n/2⌉; the literal floor
  reading gives a single child no room (`literal_floor_single_child_no_room`) - a drafting looseness, noted, not
  a finding.
* Art. 16: amounts in non-negative integer cents (`Nat`); T is held in thousandths (T × 1000), rounded half-up.
  The rent is RMC × T (floored to the cent), then raised to the 1 % IAS floor and lowered to the ceiling. The
  order floor-then-ceiling only matters if the ceiling were below the floor (a parameter question).
* Art. 16 note (not a finding): n.º 2 caps the effort *rate*, n.º 3 floors the *rent*. For very low incomes the
  floor rent exceeds 23 % of RMC (`floor_rent_can_exceed_23pct`), e.g. RMC = 4 % of IAS. Rates follow Lei 81/2014
  as the article says; that law was not read in this session.
* The cap of 23 % binds exactly when the rounded T exceeds 230 thousandths (RMC above ≈ 3,43 × IAS,
  `cap_inactive_below_3IAS`, `cap_binds_at_4IAS`); the uncapped rent is monotone in RMC (`baseRent_mono`).

## Findings
None.

## Left out
* 7 n.º 1, 3, 4 (form model, receipt, representation), 8 n.º 1-2 (responsibility, reference date),
  12 n.º 3-4, 13 n.º 1 as an ordering only: organisational, mentioned in docstrings where encoded.
-/

namespace Law.Acts.Portaria_7_1998.P007

open Law

/-! ## Year shifts on dates -/

/-- Date `n` years after `d` (same month and day). -/
def plusYears (d : Date) (n : Nat) : Date := ⟨d.y + n, d.m, d.d⟩

/-! ## Art. 8 - exclusion and ban -/

/-- Source: Portaria 7/1998 [decreto] art. 8 n.º 3 e n.º 4 (vigor 1900-01-01). Exclusion: form not meeting the
conditions or with defects preventing classification (n.º 3), or false/incorrect/inexact declarations proven
after inquiry (n.º 4, without prejudice to judicial proceedings). -/
def excludedArt8 (formNonConforming defectPreventsClassification falseDeclProvenByInquiry : Bool) : Bool :=
  formNonConforming || defectPreventsClassification || falseDeclProvenByInquiry

/-- Source: Portaria 7/1998 [decreto] art. 8 n.º 5 (vigor 1900-01-01). A candidate excluded under n.º 4 on date
`excl` cannot enrol in renda económica competitions for five years: banned on `t` iff `excl ≤ t < excl + 5 y`. -/
def banYears : Nat := 5

/-- Source: Portaria 7/1998 [decreto] art. 8 n.º 5 (vigor 1900-01-01). Ban in force at date `t`
(only exclusions under n.º 4, false declarations, cause it). -/
def bannedAt (excludedForFalseDecl : Option Date) (t : Date) : Bool :=
  match excludedForFalseDecl with
  | none => false
  | some e => decide (e ≤ t) && decide (t < plusYears e banYears)

/-! ## Art. 1 - admission -/

/-- Facts about a candidate relevant to art. 1. -/
structure Candidate where
  iasfaBeneficiary : Bool
  hadIasfaHousingLoan : Bool
  /-- n.º 3: family home awarded to the ex-spouse by court decision or post-divorce partition. -/
  homeAwardedToExSpouse : Bool
  /-- n.º 2 b): date of rescission of an IASFA lease for breach of tenant duties, if any. -/
  iasfaLeaseRescission : Option Date
  /-- n.º 2 c): owns a house adequate to the household (3-A a), judgment). -/
  ownsAdequateHouse : Bool
  /-- n.º 2 c): distance (km) from that house to the service locality / the locality applied for. -/
  kmToServiceLocality : Nat
  kmToTargetLocality : Nat
  /-- n.º 2 d) / art. 8 n.º 5: date of an exclusion for false declarations, if any. -/
  excludedForFalseDecl : Option Date
  /-- n.º 2 e): unsettled financial obligations to IASFA at the opening of the competition. -/
  owesIasfa : Bool

/-- Source: Portaria 7/1998 [decreto] art. 1 n.º 2 c) (vigor 2019-09-25). Radius (km) for the own-house bar. -/
def ownHouseRadiusKm : Nat := 30

/-- Source: Portaria 7/1998 [decreto] art. 1 n.º 2 b) (vigor 2019-09-25). Look-back (years) for lease rescission. -/
def rescissionLookbackYears : Nat := 3

/-- Source: Portaria 7/1998 [decreto] art. 1 n.º 2 b) (vigor 2019-09-25). Rescission "nos três anos anteriores
ao concurso": `competition - 3 y ≤ r ≤ competition`. -/
def recentRescission (r : Option Date) (competition : Date) : Bool :=
  match r with
  | none => false
  | some r => decide (plusYears r rescissionLookbackYears ≥ competition) && decide (r ≤ competition)

/-- Source: Portaria 7/1998 [decreto] art. 1 n.º 2 a)-e) e n.º 3 (vigor 2019-09-25). Some exclusion ground
applies; the housing-loan bar a) is lifted by the ex-spouse exception of n.º 3 (only a), not c)). -/
def barred (c : Candidate) (competition : Date) : Bool :=
  (c.hadIasfaHousingLoan && !c.homeAwardedToExSpouse)
  || recentRescission c.iasfaLeaseRescission competition
  || (c.ownsAdequateHouse &&
       (decide (c.kmToServiceLocality ≤ ownHouseRadiusKm) || decide (c.kmToTargetLocality ≤ ownHouseRadiusKm)))
  || bannedAt c.excludedForFalseDecl competition
  || c.owesIasfa

/-- Source: Portaria 7/1998 [decreto] art. 1 n.º 1-3 (vigor 2019-09-25). Admission: IASFA beneficiary and
no exclusion ground. -/
def admissible (c : Candidate) (competition : Date) : Bool :=
  c.iasfaBeneficiary && !barred c competition

/-- Non-beneficiaries are never admitted, whatever else holds. -/
theorem nonBeneficiary_not_admissible (c : Candidate) (t : Date) (h : c.iasfaBeneficiary = false) :
    admissible c t = false := by
  simp [admissible, h]

/-- The n.º 3 exception lifts only the loan bar: an ex-borrower whose home went to the ex-spouse is still barred
if he owns another adequate house within 30 km. -/
theorem exception_does_not_lift_own_house (c : Candidate) (t : Date)
    (hown : c.ownsAdequateHouse = true) (hkm : c.kmToServiceLocality ≤ 30) :
    admissible c t = false := by
  have : decide (c.kmToServiceLocality ≤ ownHouseRadiusKm) = true := by
    simp [ownHouseRadiusKm]; omega
  simp [admissible, barred, hown, this]

/-- An exclusion for false declarations bars every competition opened within the following 5 years. -/
theorem false_decl_bars_within_ban (c : Candidate) (e t : Date)
    (he : c.excludedForFalseDecl = some e) (h1 : e ≤ t) (h2 : t < plusYears e 5) :
    admissible c t = false := by
  have hb : bannedAt c.excludedForFalseDecl t = true := by
    simp [bannedAt, he, banYears, h1, h2]
  simp [admissible, barred, hb]

/-! ## Art. 3-A - definitions -/

/-- Household composition for the overcrowding test (3-A e)). -/
structure Household where
  couples : Nat
  /-- adults not in a couple -/
  singleAdults : Nat
  /-- persons aged 12 to 17, by sex -/
  teenBoys : Nat
  teenGirls : Nat
  /-- persons under 12 -/
  under12 : Nat

/-- Ceiling of half. -/
def halfUp (n : Nat) : Nat := (n + 1) / 2

/-- Source: Portaria 7/1998 [decreto] art. 3-A e) (vigor 2022-11-26). Sufficient number of rooms: one common
room, one per couple, one per (single) adult, one per two same-sex teenagers (12-17), one per teenager without a
same-sex partner, one per two under-12s (rounded up). -/
def requiredRooms (h : Household) : Nat :=
  1 + h.couples + h.singleAdults + halfUp h.teenBoys + halfUp h.teenGirls + halfUp h.under12

/-- Source: Portaria 7/1998 [decreto] art. 3-A e) (vigor 2022-11-26). Sobrelotação: fewer habitable rooms
than required. -/
def overcrowded (h : Household) (habitableRooms : Nat) : Bool :=
  decide (habitableRooms < requiredRooms h)

/-- Literal floor reading of "por cada duas pessoas com menos de 12 anos". -/
def requiredRoomsFloor (h : Household) : Nat :=
  1 + h.couples + h.singleAdults + halfUp h.teenBoys + halfUp h.teenGirls + h.under12 / 2

/-- Under the literal floor reading a lone child counts for no room: a couple with one child in a 2-room home is
not overcrowded, while it is under the ceiling reading. -/
theorem literal_floor_single_child_no_room :
    let h : Household := ⟨1, 0, 0, 0, 1⟩
    requiredRoomsFloor h = 2 ∧ requiredRooms h = 3 := by decide

/-- A boy and a girl aged 12-17 need two rooms; two boys need one. -/
theorem teen_mixed_sex_two_rooms :
    requiredRooms ⟨0, 1, 1, 1, 0⟩ = 4 ∧ requiredRooms ⟨0, 1, 2, 0, 0⟩ = 3 := by decide

/-- Adding a person never lowers the requirement (monotone in each count). -/
theorem requiredRooms_mono_under12 (h : Household) :
    requiredRooms h ≤ requiredRooms { h with under12 := h.under12 + 1 } := by
  simp only [requiredRooms, halfUp]; omega

/-- Source: Portaria 7/1998 [decreto] art. 3-A b) (vigor 2022-11-26). Agregado unititulado: one or more
dependants and a single non-dependent adult. -/
def unititulado (dependants nonDependentAdults : Nat) : Bool :=
  decide (1 ≤ dependants) && decide (nonDependentAdults = 1)

/-- Grounds for having to vacate the permanent residence (3-A c)). -/
inductive VacateCause
  | insolvency | domesticViolence | municipalUrbanOperation | leaseNonRenewal | other

/-- Source: Portaria 7/1998 [decreto] art. 3-A c) (vigor 2022-11-26). Precariedade: homeless, or no alternative
housing and must vacate because of insolvency, domestic violence, a municipal urban operation, or non-renewal of
the lease where the household is unititulado, includes a person with disability, or the tenant is over 65. -/
def precarious (homeless noAlternative : Bool) (cause : VacateCause)
    (isUnititulado hasDisabledMember : Bool) (tenantAge : Nat) : Bool :=
  homeless ||
  (noAlternative &&
    match cause with
    | .insolvency | .domesticViolence | .municipalUrbanOperation => true
    | .leaseNonRenewal => isUnititulado || hasDisabledMember || decide (tenantAge > 65)
    | .other => false)

/-- A tenant aged exactly 65 does not meet the age limb ("superior a 65 anos"). -/
theorem age65_not_enough :
    precarious false true .leaseNonRenewal false false 65 = false ∧
    precarious false true .leaseNonRenewal false false 66 = true := by decide

/-- Source: Portaria 7/1998 [decreto] art. 3-A d) e f) (vigor 2022-11-26). Insalubridade/insegurança and
inadequação (barriers to the floor access, or unsuitable openings/interior areas) are judgment inputs; together
with sobrelotação and precariedade they are the housing-need situations defined. -/
def housingNeed (insalubrious accessBarriers unsuitableInterior : Bool) (sobrelotacao precariedade : Bool) : Bool :=
  insalubrious || accessBarriers || unsuitableInterior || sobrelotacao || precariedade

/-! ## Art. 7 - inscription -/

/-- Source: Portaria 7/1998 [decreto] art. 7 n.º 5 (vigor 1900-01-01). Inscription period: 30 consecutive days. -/
def inscriptionDays : Nat := 30

/-- Source: Portaria 7/1998 [decreto] art. 7 n.º 5 (vigor 1900-01-01). First day of the period: first business
day after publication (`isBusiness` the calendar of business days). -/
def inscriptionStart (isBusiness : Nat → Bool) (publication : Nat) : Nat :=
  Law.Prazos.firstFrom isBusiness Law.Prazos.W (publication + 1)

/-- Source: Portaria 7/1998 [decreto] art. 7 n.º 5 e n.º 6 (vigor 1900-01-01). Lawful length of the period: 30
days; when at most 10 houses are offered it may be reduced, but not below the legal minimum for administrative
acts (`legalMin`, parameter). -/
def lawfulPeriod (housesOffered legalMin period : Nat) : Bool :=
  if housesOffered ≤ 10 then decide (legalMin ≤ period) && decide (period ≤ inscriptionDays)
  else decide (period = inscriptionDays)

/-- Source: Portaria 7/1998 [decreto] art. 7 n.º 2 e n.º 5 (vigor 1900-01-01). Last day of the period (start day
counted as day 1). -/
def inscriptionEnd (isBusiness : Nat → Bool) (publication period : Nat) : Nat :=
  inscriptionStart isBusiness publication + period - 1

/-- How the form reaches IASFA (7 n.º 2). -/
inductive Delivery
  | byHand (day : Nat)
  | registeredLetterAR (postedDay : Nat)
  | other (day : Nat)

/-- Source: Portaria 7/1998 [decreto] art. 7 n.º 2 (vigor 1900-01-01). Timely: delivered at IASFA, or posted by
registered letter with AR, by the end of the period; any other channel is not provided for. -/
def timely (d : Delivery) (lastDay : Nat) : Bool :=
  match d with
  | .byHand day => decide (day ≤ lastDay)
  | .registeredLetterAR posted => decide (posted ≤ lastDay)
  | .other _ => false

/-- With more than 10 houses the period cannot be shortened. -/
theorem no_reduction_above_10 (n m p : Nat) (hn : 10 < n) (hp : lawfulPeriod n m p = true) : p = 30 := by
  simp [lawfulPeriod, Nat.not_le.mpr hn, inscriptionDays] at hp; exact hp

/-- The period never starts on the publication day. -/
theorem start_after_publication (b : Nat → Bool) (p : Nat) : p < inscriptionStart b p := by
  have := Law.Prazos.firstFrom_ge b Law.Prazos.W (p + 1)
  simp only [inscriptionStart]; omega

/-! ## Art. 12, 13, 15 - complaint, acceptance, lease -/

/-- Source: Portaria 7/1998 [decreto] art. 12 n.º 1 e n.º 2 (vigor 2019-09-25). Complaint in writing within 15
days of publication of the list; a timely complaint suspends the list. -/
def complaintDays : Nat := 15

/-- Source: Portaria 7/1998 [decreto] art. 12 n.º 1 e n.º 2 (vigor 2019-09-25). Complaint admissible: written
and filed by day `listPublished + 15`; it then has suspensive effect. -/
def complaintAdmissible (written : Bool) (listPublished filed : Nat) : Bool :=
  written && decide (listPublished ≤ filed) && decide (filed ≤ listPublished + complaintDays)

/-- Source: Portaria 7/1998 [decreto] art. 12 n.º 2 (vigor 2019-09-25). The list is suspended while an admissible
complaint is pending. -/
def listSuspended (admissibleComplaintPending : Bool) : Bool := admissibleComplaintPending

/-- Source: Portaria 7/1998 [decreto] art. 13 n.º 1 e n.º 2 (vigor 1900-01-01). Allocation follows the list;
the candidate must accept or refuse in writing within 15 days of notification. -/
def acceptanceDays : Nat := 15

/-- Source: Portaria 7/1998 [decreto] art. 13 n.º 2 (vigor 1900-01-01). Written declaration within 15 days. -/
def declarationTimely (written : Bool) (notified declared : Nat) : Bool :=
  written && decide (declared ≤ notified + acceptanceDays)

/-- Source: Portaria 7/1998 [decreto] art. 13 n.º 1 e art. 12 n.º 4 (vigor 2019-09-25). Allocation in list
order: rank `i` is served before rank `j` iff `i < j`; positions cannot be swapped. -/
def servedBefore (i j : Nat) : Bool := decide (i < j)

/-- Source: Portaria 7/1998 [decreto] art. 15 n.º 1 (vigor 1900-01-01). Lease signed within 8 days of receipt
of the acceptance. -/
def leaseDays : Nat := 8

/-- Source: Portaria 7/1998 [decreto] art. 15 n.º 1 e n.º 2 (vigor 1900-01-01). Exclusion: lease not signed by
day `acceptanceReceived + 8` for a reason imputable to the candidate. -/
def excludedArt15 (acceptanceReceived : Nat) (signed : Option Nat) (imputableToCandidate : Bool) : Bool :=
  let late := match signed with
    | none => true
    | some s => decide (acceptanceReceived + leaseDays < s)
  late && imputableToCandidate

/-- A delay not imputable to the candidate never excludes. -/
theorem no_exclusion_if_not_imputable (r : Nat) (s : Option Nat) : excludedArt15 r s false = false := by
  simp [excludedArt15]

/-! ## Art. 16 - rent -/

/-- Source: Portaria 7/1998 [decreto] art. 16 n.º 1 (vigor 2019-09-25). Effort rate in thousandths:
T = 0,067 × RMC/IAS rounded to the thousandth (half up), i.e. round(67 × RMC / IAS). -/
def effortRawMilli (rmc ias : Nat) : Nat := (2 * 67 * rmc + ias) / (2 * ias)

/-- Source: Portaria 7/1998 [decreto] art. 16 n.º 2 (vigor 2019-09-25). Maximum effort rate 23 % (230 ‰). -/
def maxEffortMilli : Nat := 230

/-- Source: Portaria 7/1998 [decreto] art. 16 n.º 1 e n.º 2 (vigor 2019-09-25). Applicable effort rate. -/
def effortMilli (rmc ias : Nat) : Nat := min (effortRawMilli rmc ias) maxEffortMilli

/-- Source: Portaria 7/1998 [decreto] art. 16 n.º 1 (vigor 2019-09-25). Rent before floor/ceiling: T × RMC
(cents, floored). -/
def baseRent (rmc ias : Nat) : Nat := rmc * effortMilli rmc ias / 1000

/-- Source: Portaria 7/1998 [decreto] art. 16 n.º 3 (vigor 2019-09-25). Floor: 1 % of the IAS in force. -/
def minRent (ias : Nat) : Nat := ias / 100

/-- Source: Portaria 7/1998 [decreto] art. 16 n.º 1-4 (vigor 2019-09-25). Rent: base rent, raised to the 1 % IAS
floor, lowered to the renda condicionada maximum `maxRent` (parameter, n.º 4). -/
def rent (rmc ias maxRent : Nat) : Nat := min (max (baseRent rmc ias) (minRent ias)) maxRent

/-- The applicable effort rate never exceeds 23 %. -/
theorem effort_le_23 (r i : Nat) : effortMilli r i ≤ 230 := Nat.min_le_right _ _

/-- Below 3 × IAS the 23 % cap is inactive (T ≤ 0,201). -/
theorem cap_inactive_below_3IAS (r i : Nat) (h : r ≤ 3 * i) :
    effortMilli r i = effortRawMilli r i := by
  have : effortRawMilli r i ≤ 230 := by
    simp only [effortRawMilli]
    apply Nat.div_le_of_le_mul
    have : 2 * 67 * r ≤ 2 * 67 * (3 * i) := Nat.mul_le_mul_left _ h
    omega
  simp [effortMilli, maxEffortMilli, Nat.min_eq_left this]

/-- At 4 × IAS the cap binds (raw T would be 0,268). -/
theorem cap_binds_at_4IAS : effortRawMilli (4 * 52000) 52000 = 268 ∧ effortMilli (4 * 52000) 52000 = 230 := by
  decide

/-- The rounded effort rate is monotone in RMC. -/
theorem effortMilli_mono (i : Nat) {r r' : Nat} (h : r ≤ r') : effortMilli r i ≤ effortMilli r' i := by
  simp only [effortMilli, effortRawMilli]
  have : (2 * 67 * r + i) / (2 * i) ≤ (2 * 67 * r' + i) / (2 * i) :=
    Nat.div_le_div_right (by have := Nat.mul_le_mul_left (2 * 67) h; omega)
  omega

/-- The uncapped-by-ceiling rent is monotone in RMC: a higher income never lowers the rent. -/
theorem baseRent_mono (i : Nat) {r r' : Nat} (h : r ≤ r') : baseRent r i ≤ baseRent r' i := by
  simp only [baseRent]
  exact Nat.div_le_div_right (Nat.mul_le_mul h (effortMilli_mono i h))

/-- Note (not a finding): the 1 % IAS floor can exceed 23 % of RMC. With IAS = 500 € and RMC = 20 € (4 % of IAS)
the rent is 5 €, i.e. 25 % of RMC, though the effort rate itself is 0,3 %. -/
theorem floor_rent_can_exceed_23pct :
    effortMilli 2000 50000 = 3 ∧ rent 2000 50000 1000000 = 500 ∧ 500 * 1000 > 230 * 2000 := by decide

end Law.Acts.Portaria_7_1998.P007
