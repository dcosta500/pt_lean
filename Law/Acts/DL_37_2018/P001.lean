import Law.Common
import Law.Prazos.Counting
import Law.Prazos.Suspensos

/-!
# DL 37/2018 (1.º Direito, programa de apoio ao acesso à habitação): definitions, exclusions, income and financing limits

## Articles formalized (DL 37/2018 [corpo])
* art. 4: c) dependent, b) single-adult household (agregado unititulado), d) disability, e) financial need, f) homeless,
  j) own and permanent housing, o) housing area of a building, p) housing development, w) habitable room.
* art. 5: a) precariousness, c) overcrowding (rooms required), e) cost overburden, and the combination of the grounds.
* art. 7: n.º 1 a) to c), n.º 2, n.º 3, n.º 4 (exclusions and their exceptions).
* art. 9: n.º 1 and 2 (average monthly income and the equivalence scale).
* art. 15: n.º 2 (value of support in kind), n.º 1 (not an eligible expense).
* art. 16: n.º 3 and 4 (financing of technical support, 2 % and EUR 4 000 000).
* art. 18: n.º 1 to 4 (limits of financing, publicity deadline).
* art. 19: n.º 1 to 6 (comparticipation base, extra for accessibility, energy, cap on combined bonuses).
* art. 20: n.º 1 to 3 (loan, interest subsidy, 30-year term).
* art. 22: n.º 3, 5, 6, 8 to 14 (release of funds).
* art. 34: n.º 1 to 4 (maximum comparticipation for own-promotion and acquisition).
* art. 36: percentages raised by 10 %.
* art. 38: n.º 3 and 4, art. 39 (rent support), art. 40 (lapse of rent support).
* art. 41: n.º 1 and 4, art. 42, 43, 47, 51, 54, 55, 56 (rehabilitation, construction, acquisition and land: limits).
* art. 58: annual publication.

## Modelling choices and readings
* Money is `Cents`, percentages are `Rate` (milli-percent, 1 % = 1000). A percentage of an amount is rounded down to the
  cent (`pct`); the statute does not say how to round.
* The IAS, the pensão social, the reference values, the INE median rents, the TRCB and the coefficient of art. 54 are
  parameters: they are not in the text.
* Art. 4 c): a person with 18 or more years, aged up to 25 or over 65, with income at most the pensão social, is a
  dependent only if the household has a non-dependent adult. In a household where every adult is such a candidate there
  is no non-dependent adult, and the candidates are then treated as non-dependent adults (otherwise the definition is
  circular).
* Art. 5 c): "uma divisão por cada duas pessoas do mesmo sexo (12 a 17) e por cada pessoa de sexo diferente" is read as
  one room per pair of same-sex adolescents, so an odd adolescent of each sex needs a room of his or her own
  (ceil(boys/2) + ceil(girls/2)). Two under-12s share regardless of sex. A couple is given as an input (their number),
  and counts one room for both adults. The common room counts among the habitable rooms.
* Art. 7: the distance of 100 km is in metres. The exceptions of n.º 2 need the municipality to confirm
  (`municipalityConfirms`), since the text says it "avalia e decide".
* Art. 9: scale weights are in hundredths. The RMM is rounded down to the cent. The disability weight uses the art. 4 d)
  definition (60 % attested).
* Art. 16 n.º 4: the limit of 4 000 000 is read as a cap on the total support when 2 % is exceeded (`techSupportAllowed`);
  `techSupportAllowedB` reads it as a cap on the excess only.
* Art. 18 n.º 2: "90 % do valor de referência ou do valor total das despesas elegíveis, se este for inferior" is read as 90 %
  of the lower of the two; the other reading (the lower of 90 % of the reference and the expenses) is `maxFinancingNewB`.
* Art. 18 n.º 4, art. 40 n.os 3 c) and 4, art. 58: periods and a fixed date for an act or a report.
  The decree does not say how they are counted, so an end on a Sunday or holiday passes to the next
  working day (Código Civil art. 279 e)).
* Art. 20 n.º 1: the loan is «sem prejuízo dos limites» of art. 18 n.os 2 and 3, so it stops at what
  the comparticipation leaves of that limit (`maxLoan`). In art. 36, which is about arts. 11 and 12,
  the limit is that of n.º 3.
* Art. 20 n.º 2: subsidy is half of the lower of TRCB and contract rate; other reading is `subsidyRateB`.
* Art. 34: the monthly effort is 25 % of (RMM minus rent or mortgage charge), reduced so that the household keeps at
  least the IAS (n.º 3; twice the IAS in n.º 4) out of what is left after the charge and the effort.
* Art. 36 and art. 39 n.º 3 and 4: "acrescidas em 10 %" may mean 10 percentage points or 10 % of the percentage. Both
  are encoded (`Reading`); the percentage-point reading is the default. In art. 39 the increases of n.º 3 and n.º 4 are
  added when both apply (the text does not say).
* Art. 39: the reference "40 % do valor mediano das rendas por m2" is applied to the median value passed in
  (no area multiplication, the text does not mention one); the cap is monthly, applied to the year as 12 times the cap.
* Art. 22 n.º 9: the two percentages apply to the same release. The works, counted from the start,
  cover 80 % of the last instalment and 100 % of all those before it.
* Art. 39 n.º 6 «no início do ano subsequente» is read as the start of the next civil year, when the
  State budget funds arrive (`paymentDate`). It may also be the next year of the contract, and then
  the support is paid as soon as the one-year period ends.
* Art. 47: the 35 % apply only to the cost of the housing areas, and the other expenses are added in
  full (`constructionMax`). In the other reading they apply to the sum (`constructionMaxB`).
* Art. 22 n.º 14: business days need a calendar, given as a function; the count is bounded by a fuel.

## Findings
* `Art7.n3_vacuous_literal`, `Art7.readings_differ`: depends on the reading. Art. 7 n.º 1 a)
  excludes who has a title to «uma habitação adequada»; n.º 3 is about another house «que não seja
  adequada» under art. 5 c) or d), and makes the non-exclusion depend on a contract.
  - to the letter of n.º 1 a), the title to such a house never excludes, so the contract required by
    n.º 3 never matters (`Art7.n3_vacuous_literal`);
  - n.º 3 assumes that n.º 1 a) also covers titles to houses that are inadequate for those reasons:
    the title excludes unless the contract is made, and n.º 3 has content
    (`titleExcludesReading2`; the two readings differ by `Art7.readings_differ`). No defect.
* `Art7.gap_at_exactly_100km`: depends on the reading of the previous point. N.º 2 speaks of a
  distance «superior a 100 km» and n.º 3 of one «inferior a 100 km». At exactly 100 km, if the house
  is not occupied by third parties and there is no domestic violence, neither exception applies.
  - if n.º 1 a) also covers inadequate houses, the owner of one at exactly 100 km is excluded, and
    cannot avoid it by the contract, as one at 99 km can, nor by the distance, as one at 101 km
    can; above 100 km, by n.º 2, the municipality decides: «cabendo, em qualquer dos casos, ao
    município competente avaliar a situação e decidir sobre a mesma»;
  - if n.º 1 a) covers only adequate houses, an inadequate one never excludes and n.º 3 is not
    needed; for an adequate one the general rule of n.º 1 applies at 100 km. No case is without an
    answer.

## Left out
Art. 4 a), g) to i), k) to n), q) to v) (names, competences, open-textured notions), art. 5 b) and d) (judgment, kept
as facts), art. 16 n.º 1 and 2, art. 19 n.º 7, art. 20 n.º 4 and 5, art. 22 n.º 1, 2, 4, 7, 15, art. 38 n.º 1 and 2
(only as a predicate), art. 40 n.º 1 and 2, art. 41 n.º 2 and 3 (n.º 3 only in part), art. 15 n.º 1 (only the
exclusion from eligible expenses), art. 39 n.º 6 (only the date).
-/

namespace Law.Acts.DL_37_2018.P001

open Law
open Law.Prazos (addMonths calendario ccEnd passaFim)

/-- `r` milli-percent of `x`, rounded down to the cent. -/
def pct (x : Cents) (r : Rate) : Cents := x * r / 100000

-- `omega` after exposing the `Cents`/`Rate` abbreviations and `pct` (omega does not recognise numerals typed as the abbreviation).
local macro "cents_omega" : tactic =>
  `(tactic| ((try simp only [pct, Cents, Rate] at *); omega))

theorem pct_mono_rate (x : Cents) (hx : 0 ≤ x) (r s : Rate) (h : r ≤ s) : pct x r ≤ pct x s := by
  unfold pct
  exact Int.ediv_le_ediv (by decide) (Int.mul_le_mul_of_nonneg_left h hx)

/-- Same day and month, `n` years later; 29 February gives 28 February in a common year. -/
def addYears (d : Date) (n : Nat) : Date := addMonths d (12 * n)

example : addYears ⟨2024, 2, 29⟩ 5 = ⟨2029, 2, 28⟩ := by decide

/-- Date reached after `k` business days, searching at most `fuel` calendar days. -/
def addBusinessDays (isBd : Date → Bool) : Nat → Nat → Date → Date
  | 0, _, d => d
  | _ + 1, 0, d => d
  | fuel + 1, k + 1, d =>
    let d' := d.addDays 1
    if isBd d' then addBusinessDays isBd fuel k d' else addBusinessDays isBd fuel (k + 1) d'

/-- The two readings of "acrescidas em 10 %": percentage points, or relative increase. -/
inductive Reading
  | percentagePoints
  | relative
  deriving DecidableEq, Repr

/-- Raise a percentage `base` by `inc` (both milli-percent) under the chosen reading. -/
def Reading.raise (r : Reading) (base inc : Rate) : Rate :=
  match r with
  | .percentagePoints => base + inc
  | .relative => base * (100000 + inc) / 100000

theorem raise_pp_ge_relative (base inc : Rate) (h1 : base ≤ 100000) (hi : 0 ≤ inc) :
    Reading.raise .relative base inc ≤ Reading.raise .percentagePoints base inc := by
  simp only [Reading.raise]
  have h3 : inc * base ≤ inc * 100000 := Int.mul_le_mul_of_nonneg_left h1 hi
  have h4 : base * (100000 + inc) ≤ (base + inc) * 100000 := by
    rw [Int.mul_add, Int.add_mul, Int.mul_comm base inc]; cents_omega
  have h2 := Int.ediv_le_ediv (c := 100000) (by decide) h4
  have h5 : (base + inc) * 100000 / 100000 = base + inc := Int.mul_ediv_cancel _ (by decide)
  cents_omega

/-! ## Article 4 -/

/-- A member of a household. Income is monthly. -/
structure Person where
  age : Nat
  monthlyIncome : Cents
  incapacityPercent : Nat
  incapacityAttested : Bool
  deriving Repr

/-- Source: DL 37/2018 [corpo] art. 4 c) (vigor 2022-10-25). Adult aged up to 25 or over 65 whose income is at most the pensão social. -/
def Person.dependentCandidate (pensaoSocial : Cents) (p : Person) : Bool :=
  decide (18 ≤ p.age) && (decide (p.age ≤ 25) || decide (65 < p.age)) && decide (p.monthlyIncome ≤ pensaoSocial)

/-- The household has an adult who is not a dependent candidate. -/
def hasNonDependentCore (pensaoSocial : Cents) (h : List Person) : Bool :=
  h.any fun p => decide (18 ≤ p.age) && !p.dependentCandidate pensaoSocial

/-- Source: DL 37/2018 [corpo] art. 4 c) (vigor 2022-10-25). Dependent: a minor, or a candidate adult in a household with a non-dependent adult. -/
def Person.isDependent (pensaoSocial : Cents) (h : List Person) (p : Person) : Bool :=
  decide (p.age < 18) || (p.dependentCandidate pensaoSocial && hasNonDependentCore pensaoSocial h)

/-- Adult who is not a dependent (art. 4 c), complement). -/
def Person.isNonDependentAdult (pensaoSocial : Cents) (h : List Person) (p : Person) : Bool :=
  decide (18 ≤ p.age) && !p.isDependent pensaoSocial h

def nonDependentAdults (ps : Cents) (h : List Person) : Nat := (h.filter (·.isNonDependentAdult ps h)).length
def dependents (ps : Cents) (h : List Person) : Nat := (h.filter (·.isDependent ps h)).length

/-- Source: DL 37/2018 [corpo] art. 4 b) (vigor 2022-10-25). Single-adult household: one or more dependents and exactly one non-dependent adult. -/
def isUnititulado (ps : Cents) (h : List Person) : Bool :=
  decide (1 ≤ dependents ps h) && decide (nonDependentAdults ps h = 1)

/-- Source: DL 37/2018 [corpo] art. 4 d) (vigor 2022-10-25). Disability: permanent incapacity of at least 60 %, proved by a medical certificate. -/
def Person.deficiencia (p : Person) : Bool := decide (60 ≤ p.incapacityPercent) && p.incapacityAttested

/-- Source: DL 37/2018 [corpo] art. 4 e) (vigor 2022-10-25). Financial need: average monthly income under 4 IAS and, for direct beneficiaries of art. 25, movable assets under 60 IAS. -/
def carenciaFinanceira (ias : Cents) (rmm : Cents) (directBeneficiaryArt25 : Bool) (movableAssets : Cents) : Bool :=
  decide (rmm < 4 * ias) && (!directBeneficiaryArt25 || decide (movableAssets < 60 * ias))

/-- Source: DL 37/2018 [corpo] art. 4 f) (vigor 2022-10-25). Homeless: without roof (public space, emergency shelter, precarious place) or without home (temporary accommodation for the purpose). -/
def semAbrigo (semTeto semCasa : Bool) : Bool := semTeto || semCasa

/-- Source: DL 37/2018 [corpo] art. 4 j) (vigor 2022-10-25). Own and permanent housing: holder (owner, superficiary, usufructuary) of the whole or a majority share, a household member who lives there with a stable organised life. -/
def habitacaoPropriaPermanente (holdsAsOwnerSuperficiaryOrUsufructuary : Bool) (shareNum shareDen : Nat)
    (holderIsHouseholdMember residesWithStableLife : Bool) : Bool :=
  holdsAsOwnerSuperficiaryOrUsufructuary && decide (shareDen < 2 * shareNum) && holderIsHouseholdMember && residesWithStableLife

/-- A fraction of a building; areas in hundredths of m2. -/
structure Fracao where
  grossArea : Nat
  privateGrossArea : Nat
  habitacional : Bool
  deriving Repr

/-- Source: DL 37/2018 [corpo] art. 4 o) (vigor 2022-10-25). Housing area of a building: sum of the gross areas of the housing fractions, or of their private gross areas when the reference is the INE median sale value per m2. -/
def areaHabitacional (useIneMedianReference : Bool) (fs : List Fracao) : Nat :=
  (fs.filter (·.habitacional)).foldl (fun acc f => acc + if useIneMedianReference then f.privateGrossArea else f.grossArea) 0

/-- Source: DL 37/2018 [corpo] art. 4 p) (vigor 2022-10-25). Housing development: housing gross areas are at least half of the total gross area. -/
def isEmpreendimentoHabitacional (housingGrossAreas : List Nat) (totalGrossArea : Nat) : Bool :=
  decide (totalGrossArea ≤ 2 * housingGrossAreas.foldl (· + ·) 0)

/-- Source: DL 37/2018 [corpo] art. 4 w) (vigor 2022-10-25). Habitable room: area of at least 4 m2 (area in hundredths of m2). -/
def isDivisaoHabitavel (areaCentiM2 : Nat) : Bool := decide (400 ≤ areaCentiM2)

/-! ## Article 5 -/

/-- A household member for the room count; `female` is the sex. -/
structure Member where
  age : Nat
  female : Bool

/-- Source: DL 37/2018 [corpo] art. 5 c) (vigor 2025-04-01). Rooms required: one common room, one per couple, one per other adult, one per two same-sex 12 to 17, one per each remaining 12 to 17 of the other sex, one per two under 12. -/
def requiredRooms (couples : Nat) (ms : List Member) : Nat :=
  let adults := (ms.filter fun m => 18 ≤ m.age).length
  let boys := (ms.filter fun m => 12 ≤ m.age && m.age ≤ 17 && !m.female).length
  let girls := (ms.filter fun m => 12 ≤ m.age && m.age ≤ 17 && m.female).length
  let kids := (ms.filter fun m => m.age < 12).length
  1 + (adults - couples) + (boys + 1) / 2 + (girls + 1) / 2 + (kids + 1) / 2

/-- Source: DL 37/2018 [corpo] art. 5 c) (vigor 2025-04-01). Overcrowding: fewer habitable rooms than required. -/
def sobrelotacao (couples : Nat) (ms : List Member) (habitableRooms : Nat) : Bool :=
  decide (habitableRooms < requiredRooms couples ms)

/-- Source: DL 37/2018 [corpo] art. 5 e) (vigor 2025-04-01). Cost overburden: monthly rent or mortgage above 40 % of the RMM. -/
def sobrecargaCustos (monthlyCharge rmm : Cents) : Bool := decide (monthlyCharge * 100000 > rmm * 40000)

/-- Source: DL 37/2018 [corpo] art. 5 a) (vigor 2025-04-01). Precariousness: homeless, or no alternative housing solution to the place used as permanent residence. -/
def precariedade (homeless noAlternativeSolution : Bool) : Bool := homeless || noAlternativeSolution

/-- Source: DL 37/2018 [corpo] art. 5 (vigor 2025-04-01). Undignified conditions: no adequate housing, permanent residence, and at least one of the listed situations (the list is "nomeadamente", so `otherSituation` is allowed). -/
def condicoesIndignas (lacksAdequateHousing residesPermanently : Bool)
    (precario insalubre sobrelotado inadequado sobrecarga otherSituation : Bool) : Bool :=
  lacksAdequateHousing && residesPermanently &&
    (precario || insalubre || sobrelotado || inadequado || sobrecarga || otherSituation)

theorem mixedSexTeensNeedMoreRooms :
    requiredRooms 0 [⟨13, false⟩, ⟨14, true⟩] = requiredRooms 0 [⟨13, false⟩, ⟨14, false⟩] + 1 := by decide

/-! ## Article 7 -/

namespace Art7

inductive TitleKind
  | propriedade
  | usufruto
  | arrendamento
  deriving DecidableEq, Repr

/-- Title to another housing. Distance is the shortest distance to the workplace, in metres. -/
structure OtherHousing where
  kind : TitleKind
  adequate : Bool
  inadequateByArt5cd : Bool
  distanceMetres : Nat
  occupiedByThirdParties : Bool
  domesticViolence : Bool
  municipalityConfirms : Bool
  contractConcluded : Bool

/-- Source: DL 37/2018 [corpo] art. 7 n.º 2 (vigor 2025-11-01). Other title is not an exclusion: workplace over 100 km away, occupied by third parties with legitimate title, or domestic violence, as assessed by the municipality. -/
def n2Exempt (h : OtherHousing) : Bool :=
  (decide (100000 < h.distanceMetres) || h.occupiedByThirdParties || h.domesticViolence) && h.municipalityConfirms

/-- Source: DL 37/2018 [corpo] art. 7 n.º 3 (vigor 2025-11-01). Property under 100 km, inadequate for art. 5 c) or d), is not an exclusion if the owner contracts affordable-rent availability with IHRU or the municipality. -/
def n3Exempt (h : OtherHousing) : Bool :=
  decide (h.kind = .propriedade) && decide (h.distanceMetres < 100000) && h.inadequateByArt5cd && h.contractConcluded

/-- Source: DL 37/2018 [corpo] art. 7 n.º 1 a) (vigor 2025-11-01). Literal reading: only a title giving the right to an adequate housing excludes, unless n.º 2 or 3 applies. -/
def titleExcludesLiteral (h : OtherHousing) : Bool := h.adequate && !n2Exempt h && !n3Exempt h

/-- Source: DL 37/2018 [corpo] art. 7 n.º 3 (vigor 2025-11-01). Alternative reading: a title to a house inadequate for art. 5 c) or d) also excludes unless the n.º 3 contract is made. -/
def titleExcludesReading2 (h : OtherHousing) : Bool :=
  (h.adequate || h.inadequateByArt5cd) && !n2Exempt h && !n3Exempt h

/-- Finding that depends on the reading: if n.º 1 a) covers only titles to adequate houses, the
contract of n.º 3 changes nothing. Under `titleExcludesReading2` n.º 3 has content. -/
theorem n3_vacuous_literal (h : OtherHousing) (hc : h.adequate = true → h.inadequateByArt5cd = false) :
    titleExcludesLiteral h = (h.adequate && !n2Exempt h) := by
  unfold titleExcludesLiteral n3Exempt
  cases hA : h.adequate <;> simp_all

theorem readings_differ : ∃ h : OtherHousing, titleExcludesLiteral h = false ∧ titleExcludesReading2 h = true :=
  ⟨⟨.propriedade, false, true, 50000, false, false, false, false⟩, by decide⟩

/-- Finding that depends on the reading: at exactly 100 km neither n.º 2 nor n.º 3 applies (house
not occupied by third parties, no domestic violence), so the rule of n.º 1 does. It matters only if
n.º 1 a) also covers inadequate houses (`titleExcludesReading2`). -/
theorem gap_at_exactly_100km (h : OtherHousing) (hd : h.distanceMetres = 100000)
    (ho : h.occupiedByThirdParties = false) (hv : h.domesticViolence = false) :
    n2Exempt h = false ∧ n3Exempt h = false := by
  simp [n2Exempt, n3Exempt, hd, ho, hv]

/-- Facts about one member of the applicant household. -/
structure Facts where
  other : Option OtherHousing
  priorGrant : Option (Cents × Date)
  dependentOrDeficient : Bool
  foreignShortStayResident : Bool

/-- Source: DL 37/2018 [corpo] art. 7 n.º 1 (vigor 2025-11-01). Exclusion of a person: title to adequate housing (a), grant of at least 20 IAS in the last 15 years unless dependent or disabled (b), short-stay foreign resident (c), or other causes set by the municipality (n.º 4). -/
def excludedPerson (ias : Cents) (applicationDate : Date) (municipalExtraCause : Bool) (f : Facts) : Bool :=
  (match f.other with | some h => titleExcludesLiteral h | none => false) ||
  (match f.priorGrant with
    | some (amount, granted) =>
      decide (20 * ias ≤ amount) && decide (granted ≤ applicationDate) &&
        decide (applicationDate ≤ addYears granted 15) && !f.dependentOrDeficient
    | none => false) ||
  f.foreignShortStayResident || municipalExtraCause

/-- Source: DL 37/2018 [corpo] art. 7 n.º 1 (vigor 2025-11-01). The person, or the household that includes such a person, is excluded. -/
def excludedHousehold (ias : Cents) (applicationDate : Date) (municipalExtraCause : Bool) (h : List Facts) : Bool :=
  h.any (excludedPerson ias applicationDate municipalExtraCause)

end Art7

/-! ## Article 9 -/

/-- Source: DL 37/2018 [corpo] art. 9 n.º 1 (vigor 2020-11-02). Equivalence scale in hundredths: 1.0 first non-dependent adult, 0.7 others, 0.25 per dependent (0.5 in a single-adult household), +0.25 per person with 60 % incapacity, +0.25 for an adult of 65 or more living alone. -/
def equivalenceScale (ps : Cents) (h : List Person) : Nat :=
  let nd := nonDependentAdults ps h
  let adultsPart := if nd = 0 then 0 else 100 + 70 * (nd - 1)
  let depPart := dependents ps h * (if isUnititulado ps h then 50 else 25)
  let disab := (h.filter (·.deficiencia)).length * 25
  let alone := if h.length = 1 then (h.filter fun p => 65 ≤ p.age && p.isNonDependentAdult ps h).length * 25 else 0
  adultsPart + depPart + disab + alone

/-- Source: DL 37/2018 [corpo] art. 9 n.º 1 (vigor 2020-11-02). RMM: one twelfth of the annual income divided by the scale, rounded down to the cent. -/
def rmmFromAnnual (annual : Nat) (scale : Nat) : Cents := ((annual * 100 / (12 * scale) : Nat) : Int)

/-- Source: DL 37/2018 [corpo] art. 9 n.º 2 (vigor 2020-11-02). RMM when the annual income cannot be fixed or has changed significantly: total income divided by the months actually earned, then by the scale. -/
def rmmFromMonths (total : Nat) (months : Nat) (scale : Nat) : Cents := ((total * 100 / (months * scale) : Nat) : Int)

/-- Source: DL 37/2018 [corpo] art. 9 (vigor 2020-11-02). RMM of the household: n.º 1 when the annual income can be fixed and is unchanged, otherwise n.º 2. -/
def rmm (ps : Cents) (h : List Person) (annualIncomeFixed significantChange : Bool)
    (annual total months : Nat) : Cents :=
  let s := equivalenceScale ps h
  if annualIncomeFixed && !significantChange then rmmFromAnnual annual s else rmmFromMonths total months s

theorem rmm_antitone_in_scale (annual s s' : Nat) (hs : 0 < s) (h : s ≤ s') :
    rmmFromAnnual annual s' ≤ rmmFromAnnual annual s := by
  unfold rmmFromAnnual
  have : annual * 100 / (12 * s') ≤ annual * 100 / (12 * s) :=
    Nat.div_le_div_left (by omega) (by omega)
  exact_mod_cast this

/-! ## Article 15 -/

/-- Source: DL 37/2018 [corpo] art. 15 n.º 2 a) (vigor 1900-01-01). In-kind technical services are valued as fixed by IHRU, up to 10 % of the contract price. -/
def inKindTechnicalValue (ihruValue contractPrice : Cents) : Cents := min ihruValue (pct contractPrice 10000)

/-- Source: DL 37/2018 [corpo] art. 15 n.º 1 (vigor 1900-01-01). The value of in-kind support (technical services and materials) is not an eligible expense. -/
def eligibleAfterInKind (totalExpenses technicalInKind materialInKind : Cents) : Cents :=
  max 0 (totalExpenses - technicalInKind - materialInKind)

theorem inKindTechnical_le_tenPercent (v p : Cents) : inKindTechnicalValue v p ≤ pct p 10000 := by
  unfold inKindTechnicalValue; cents_omega

/-! ## Article 16 -/

/-- Source: DL 37/2018 [corpo] art. 16 n.º 3 e 4 (vigor 2020-11-02). Support for technical services is up to 2 % of the annual allocation, and may exceed it up to EUR 4 000 000 in total (reading A). -/
def techSupportAllowed (annualAllocation amount : Cents) : Bool :=
  decide (amount ≤ pct annualAllocation 2000) || decide (amount ≤ 400000000)

/-- Source: DL 37/2018 [corpo] art. 16 n.º 4 (vigor 2020-11-02). Reading B: the excess over 2 % is capped at EUR 4 000 000. -/
def techSupportAllowedB (annualAllocation amount : Cents) : Bool :=
  decide (amount ≤ pct annualAllocation 2000 + 400000000)

theorem techSupport_n4_irrelevant_large (a amount : Cents) (h : 400000000 ≤ pct a 2000) :
    techSupportAllowed a amount = decide (amount ≤ pct a 2000) := by
  unfold techSupportAllowed
  by_cases h1 : amount ≤ pct a 2000
  · simp [h1]
  · have : ¬ amount ≤ 400000000 := by cents_omega
    simp [h1, this]

theorem techSupport_readings_differ : ∃ a x : Cents, techSupportAllowed a x = false ∧ techSupportAllowedB a x = true :=
  ⟨1000000000, 410000000, by decide⟩

/-! ## Article 18 -/

/-- Source: DL 37/2018 [corpo] art. 18 n.º 2 (vigor 2020-11-02). Maximum financing of acquisition, rehabilitation or construction: 90 % of the lower of the reference value and the eligible expenses. -/
def maxFinancingNew (reference eligible : Cents) : Cents := pct (min reference eligible) 90000

/-- Source: DL 37/2018 [corpo] art. 18 n.º 2 (vigor 2020-11-02). Other reading: the lower of 90 % of the reference and the total eligible expenses. -/
def maxFinancingNewB (reference eligible : Cents) : Cents := min (pct reference 90000) eligible

/-- Source: DL 37/2018 [corpo] art. 18 n.º 3 (vigor 2020-11-02). Direct beneficiaries and arts. 10 to 12: the lower of eligible expenses and reference value. -/
def maxFinancingDirect (reference eligible : Cents) : Cents := min reference eligible

theorem financingReadings (r e : Cents) (hr : 0 ≤ r) (he : 0 ≤ e) :
    maxFinancingNew r e ≤ maxFinancingNewB r e := by
  unfold maxFinancingNew maxFinancingNewB; cents_omega

theorem financingNew_le_direct (r e : Cents) (hr : 0 ≤ r) (he : 0 ≤ e) :
    maxFinancingNew r e ≤ maxFinancingDirect r e := by
  unfold maxFinancingNew maxFinancingDirect; cents_omega

/-- Source: DL 37/2018 [corpo] art. 18 n.º 4 (vigor 2020-11-02). Last day to put the publicity on
the building: three months after the acquisition or the completion of the works. -/
def publicityDeadline (acquisitionOrCompletion : Date) : Date :=
  passaFim (addMonths acquisitionOrCompletion 3)

/-- Source: DL 37/2018 [corpo] art. 18 n.º 4 (vigor 2020-11-02). No breach on the day `today`:
publicity on the site during the works (`none` when there are no works, as in a mere acquisition),
and on the building by the deadline. -/
def publicityCompliant (displayedDuringWorks : Option Bool) (acquisitionOrCompletion today : Date)
    (displayedOnBuildingDate : Option Date) : Bool :=
  displayedDuringWorks != some false &&
    (decide (today ≤ publicityDeadline acquisitionOrCompletion) ||
      match displayedOnBuildingDate with
      | some d => decide (d ≤ publicityDeadline acquisitionOrCompletion)
      | none => false)

/-- Acquisition without works on 31 October 2026. The three months end on Sunday, 31 January 2027,
and pass to Monday: without publicity, the breach is only from the 2nd of February. -/
example : publicityDeadline ⟨2026, 10, 31⟩ = ⟨2027, 2, 1⟩ ∧
    publicityCompliant none ⟨2026, 10, 31⟩ ⟨2027, 2, 1⟩ none = true ∧
    publicityCompliant none ⟨2026, 10, 31⟩ ⟨2027, 2, 2⟩ none = false := by decide +kernel

/-! ## Article 19 -/

/-- Source: DL 37/2018 [corpo] art. 19 n.º 1 (vigor 2025-04-01). Comparticipation base: eligible expenses in proportion to the housing area of the building. -/
def comparticipationBase (eligible : Cents) (housingArea totalArea : Nat) : Cents :=
  if totalArea = 0 then 0 else eligible * (housingArea : Int) / (totalArea : Int)

/-- Source: DL 37/2018 [corpo] art. 19 n.º 3 (vigor 2025-04-01). Residential units: the expenses for the whole area intended for them are considered. -/
def residentialUnitsBase (eligible : Cents) (unitsArea totalArea : Nat) : Cents :=
  comparticipationBase eligible unitsArea totalArea

theorem comparticipationBase_le (e : Cents) (h t : Nat) (he : 0 ≤ e) (hh : h ≤ t) :
    comparticipationBase e h t ≤ e := by
  unfold comparticipationBase
  split
  · exact he
  · rename_i ht
    have : e * (h : Int) ≤ e * (t : Int) := Int.mul_le_mul_of_nonneg_left (by exact_mod_cast hh) he
    have htp : (0 : Int) < t := by omega
    calc e * (h : Int) / t ≤ e * (t : Int) / t := Int.ediv_le_ediv htp this
      _ = e := Int.mul_ediv_cancel e (by omega)

/-- Source: DL 37/2018 [corpo] art. 19 n.º 4 (vigor 2025-04-01). Accessibility and sustainability expenses are added in full to the reference value, up to 10 % of the total contract price. -/
def accessibilityAddition (accessibilityAndSustainabilityExpenses contractPrice : Cents) : Cents :=
  min accessibilityAndSustainabilityExpenses (pct contractPrice 10000)

/-- Source: DL 37/2018 [corpo] art. 19 n.º 4 (vigor 2025-04-01). Reference value for the housing areas, with the accessibility and sustainability addition. -/
def referenceWithAddition (reference accessibilityAndSustainabilityExpenses contractPrice : Cents) : Cents :=
  reference + accessibilityAddition accessibilityAndSustainabilityExpenses contractPrice

/-- Source: DL 37/2018 [corpo] art. 19 n.º 5 (vigor 2025-04-01). In rehabilitation, energy-efficiency expenses are comparticipable only if the energy performance improves, shown by the final energy certificate. -/
def energyExpenseComparticipable (expense : Cents) (improvesPerformance finalCertificateAttests : Bool) : Cents :=
  if improvesPerformance && finalCertificateAttests then expense else 0

/-- Source: DL 37/2018 [corpo] art. 19 n.º 6 (vigor 2025-04-01). Combined bonuses: if two or more apply (and it is not rent for sub-letting), their total is at most 25 %. -/
def combinedBonuses (bonuses : List Rate) (isSubletRentSupport : Bool) : Rate :=
  let total := bonuses.foldl (· + ·) 0
  if 2 ≤ bonuses.length && !isSubletRentSupport then min total 25000 else total

theorem combinedBonuses_cap (bs : List Rate) (h : 2 ≤ bs.length) :
    combinedBonuses bs false ≤ 25000 := by
  unfold combinedBonuses
  have : (2 ≤ bs.length && !false) = true := by simp [h]
  rw [if_pos this]
  exact Int.min_le_right _ _

theorem single_bonus_can_exceed_cap : combinedBonuses [30000] false = 30000 := by decide

/-- Destination of the financed housing. -/
inductive Destination
  | ownPermanentHousing
  | supportedRent
  | conditionedRent
  | otherReducedRent
  | subconcessionOrUseRight (accessCostEquivalentToRent : Bool)
  | other

/-- Source: DL 37/2018 [corpo] art. 19 n.º 2 (vigor 2025-04-01). Unless the occupants already lived there, the housing is for own permanent housing, or rented under reduced rent, or subconcession/use rights with a cost equivalent to rent. -/
def destinationValid (alreadyResident : Bool) : Destination → Bool
  | .ownPermanentHousing | .supportedRent | .conditionedRent | .otherReducedRent => true
  | .subconcessionOrUseRight eq => eq
  | .other => alreadyResident

/-! ## Article 20 -/

/-- Source: DL 37/2018 [corpo] art. 20 n.º 1 (vigor 1900-01-01). The loan covers at most the part of
the eligible expenses that is not comparticipated, and what is left of `limit`, the limit of the
total financing in art. 18. -/
def maxLoan (limit eligible comparticipation : Cents) : Cents :=
  max 0 (min (eligible - comparticipation) (limit - comparticipation))

/-- Source: DL 37/2018 [corpo] art. 20 n.º 1 (vigor 1900-01-01). The general case, with the limit of
art. 18 n.º 2. -/
def maxLoanNew (reference eligible comparticipation : Cents) : Cents :=
  maxLoan (maxFinancingNew reference eligible) eligible comparticipation

/-- Source: DL 37/2018 [corpo] art. 20 n.º 1 (vigor 1900-01-01). Direct beneficiaries and arts. 10
to 12, with the limit of art. 18 n.º 3. -/
def maxLoanDirect (reference eligible comparticipation : Cents) : Cents :=
  maxLoan (maxFinancingDirect reference eligible) eligible comparticipation

/-- Expenses and reference of 100 000 €, comparticipation of 40 000 €: a loan of up to 50 000 €, and
of 60 000 € for a direct beneficiary. -/
example : maxLoanNew 10000000 10000000 4000000 = 5000000 ∧
    maxLoanDirect 10000000 10000000 4000000 = 6000000 := by decide

/-- A comparticipation within the limit and the largest loan stay together within the limit. -/
theorem maxLoan_total_le_limit (limit eligible comp : Cents) (h : comp ≤ limit) :
    comp + maxLoan limit eligible comp ≤ limit := by
  unfold maxLoan; cents_omega

/-- Source: DL 37/2018 [corpo] art. 20 n.º 2 (vigor 1900-01-01). Interest subsidy rate: half of the lower of the TRCB and the contract rate. -/
def subsidyRate (trcb contractRate : Rate) : Rate := min trcb contractRate / 2

/-- Source: DL 37/2018 [corpo] art. 20 n.º 2 (vigor 1900-01-01). Other reading: the lower of half the TRCB and the contract rate. -/
def subsidyRateB (trcb contractRate : Rate) : Rate := min (trcb / 2) contractRate

/-- Source: DL 37/2018 [corpo] art. 20 n.º 2 (vigor 1900-01-01). The subsidy lasts ten years (month index 1 to 120). -/
def subsidyActive (monthIndex : Nat) : Bool := decide (1 ≤ monthIndex) && decide (monthIndex ≤ 120)

/-- Source: DL 37/2018 [corpo] art. 20 n.º 3 (vigor 1900-01-01). Loans have a total term of at most 30 years (360 months). -/
def loanTermValid (months : Nat) : Bool := decide (months ≤ 360)

theorem subsidyRate_le_B (t c : Rate) (ht : 0 ≤ t) (hc : 0 ≤ c) : subsidyRate t c ≤ subsidyRateB t c := by
  unfold subsidyRate subsidyRateB; cents_omega

theorem subsidyRate_le_contract (t c : Rate) (ht : 0 ≤ t) (hc : 0 ≤ c) : subsidyRate t c ≤ c := by
  unfold subsidyRate; cents_omega

/-! ## Article 22 -/

/-- Source: DL 37/2018 [corpo] art. 22 n.º 5 (vigor 2025-11-01). First instalment is 25 % of the financing, and may be higher only up to the proven expenses. -/
def firstInstalmentValid (financing amount provenExpenses : Cents) : Bool :=
  decide (amount ≤ pct financing 25000) || decide (amount ≤ provenExpenses)

/-- Source: DL 37/2018 [corpo] art. 22 n.º 6 a) (vigor 2025-11-01). First phase of the advance of art. 25 beneficiaries and art. 26 d), e) entities, on signing the financing contract: 25 % of eligible expenses excluding the contract works. -/
def advancePhaseA (eligibleExcludingWorks : Cents) : Cents := pct eligibleExcludingWorks 25000

/-- Source: DL 37/2018 [corpo] art. 22 n.º 6 b) (vigor 2025-11-01). The remainder of the first instalment, on signing the works contract. -/
def advancePhaseB (financing eligibleExcludingWorks : Cents) : Cents :=
  max 0 (pct financing 25000 - advancePhaseA eligibleExcludingWorks)

/-- Source: DL 37/2018 [corpo] art. 22 n.º 8 (vigor 2025-11-01). Entities of art. 26 a) to c) with comparticipation: instalments of up to 25 % of the financing, higher only for executed works or proven expenses. -/
def instalmentValid (financing amount executedOrProven : Cents) : Bool :=
  decide (amount ≤ pct financing 25000) || decide (amount ≤ executedOrProven)

/-- Release of an instalment after the advance, for the entities of n.º 8 (art. 26 a) to c), with
comparticipation). `paid` has the instalments already paid, the last one first; with none paid,
there is still no advance. `executedWorks` are the works executed since the start, shown with the
receipts of their payment. Source: DL 37/2018 [corpo] art. 22 n.º 9 (vigor 2025-11-01): at least
80 % of the last instalment paid and 100 % of the others. -/
def nextInstalmentReleasable (paid : List Cents) (executedWorks : Cents) : Bool :=
  match paid with
  | [] => false
  | last :: others => decide (pct last 80000 + others.sum ≤ executedWorks)

/-- Two instalments of 250 000 € paid: the third needs works of 250 000 + 200 000 = 450 000 €. The
second needed 200 000 €. -/
example : nextInstalmentReleasable [25000000, 25000000] 45000000 = true ∧
    nextInstalmentReleasable [25000000, 25000000] 44999999 = false ∧
    nextInstalmentReleasable [25000000] 20000000 = true := by decide

/-- Source: DL 37/2018 [corpo] art. 22 n.º 10 (vigor 2025-11-01). The last 5 % can be released only after proven delivery of the housing. -/
def maxCumulativeRelease (financing : Cents) (deliveryProven : Bool) : Cents :=
  if deliveryProven then financing else pct financing 95000

/-- State of the works for the exceptional advance. -/
inductive WorkState
  | concludedOrAcquired
  | executionOver50
  | other
  deriving DecidableEq

/-- Source: DL 37/2018 [corpo] art. 22 n.º 12 (vigor 2025-11-01). Advance cap under Aviso 01/C02-i01/2021: 95 % if concluded or acquired, 85 % if execution is over 50 %, otherwise 25 %. -/
def advanceCap (financing : Cents) : WorkState → Cents
  | .concludedOrAcquired => pct financing 95000
  | .executionOver50 => pct financing 85000
  | .other => pct financing 25000

/-- Source: DL 37/2018 [corpo] art. 22 n.º 13 (vigor 2025-11-01). Evidence for an advance above 25 %: provisional-reception act with a declaration (works concluded) or a declaration of over 50 % execution and completion by 2026-06-30. -/
def evidenceForLargeAdvance (s : WorkState) (receptionActWithDeclaration : Bool) (declaredCompletion : Option Date) : Bool :=
  match s with
  | .concludedOrAcquired => receptionActWithDeclaration
  | .executionOver50 => match declaredCompletion with
      | some d => decide (d ≤ ⟨2026, 6, 30⟩)
      | none => false
  | .other => true

/-- Source: DL 37/2018 [corpo] art. 22 n.º 14 (vigor 2025-11-01). Deadline: 30 business days after receiving the advance, to send proofs of expenses and payments. -/
def proofDeadline (isBusinessDay : Date → Bool) (receipt : Date) : Date :=
  addBusinessDays isBusinessDay (10 * 30 + 10) 30 receipt

/-- Source: DL 37/2018 [corpo] art. 22 n.º 14 (vigor 2025-11-01). Failure to send in time is non-compliance and the amounts are recovered. -/
def proofsInTime (isBusinessDay : Date → Bool) (receipt : Date) (sent : Date) : Bool :=
  decide (sent ≤ proofDeadline isBusinessDay receipt)

/-- Source: DL 37/2018 [corpo] art. 22 n.º 3 (vigor 2025-11-01). If the use authorization was not issued when the promissory contract was made, funds are released only after it is issued. -/
def acquisitionReleaseAllowed (authorizationIssuedAtPromise authorizationIssuedNow : Bool) : Bool :=
  authorizationIssuedAtPromise || authorizationIssuedNow

/-- Source: DL 37/2018 [corpo] art. 22 n.º 11 (vigor 2025-11-01). Release depends on IHRU liquidity and proof of the expenses already made. -/
def releaseAllowed (ihruHasLiquidity previousExpensesProven : Bool) : Bool := ihruHasLiquidity && previousExpensesProven

theorem advance_within_final_cap (f : Cents) (s : WorkState) (hf : 0 ≤ f) :
    advanceCap f s ≤ maxCumulativeRelease f false := by
  unfold advanceCap maxCumulativeRelease pct
  cases s <;> simp <;> cents_omega

/-! ## Article 34 -/

/-- Monthly effort: 25 % of the RMM net of the housing charge, but leaving at least `floorIAS` times the IAS. -/
def monthlyEffort (rmm charge ias : Cents) (floorMultiple : Nat) : Cents :=
  let net := max 0 (rmm - charge)
  min (pct net 25000) (max 0 (net - floorMultiple * ias))

/-- Source: DL 37/2018 [corpo] art. 34 n.º 1 (vigor 2025-04-01). Maximum comparticipation: eligible expenses (or price or investment, n.º 2) less 180 times the monthly effort, within the reference limit; n.º 3 keeps the IAS (n.º 4: twice the IAS for Aviso 01/C02-i01/2021). -/
def maxComparticipation (base rmm charge ias referenceLimit : Cents) (aviso : Bool) : Cents :=
  min referenceLimit (max 0 (base - 180 * monthlyEffort rmm charge ias (if aviso then 2 else 1)))

theorem effort_antitone_rmm (r r' c ias : Cents) (m : Nat) (h : r ≤ r') :
    monthlyEffort r c ias m ≤ monthlyEffort r' c ias m := by
  unfold monthlyEffort
  cents_omega

theorem comparticipation_antitone_rmm (b r r' c ias L : Cents) (a : Bool) (h : r ≤ r') :
    maxComparticipation b r' c ias L a ≤ maxComparticipation b r c ias L a := by
  unfold maxComparticipation
  have := effort_antitone_rmm r r' c ias (if a then 2 else 1) h
  cents_omega

theorem effort_zero_when_poor (r c ias : Cents) (m : Nat) (h : r - c ≤ (m : Int) * ias) (hi : 0 ≤ ias) :
    monthlyEffort r c ias m = 0 := by
  unfold monthlyEffort
  cents_omega

theorem aviso_effort_le (r c ias : Cents) (hi : 0 ≤ ias) :
    monthlyEffort r c ias 2 ≤ monthlyEffort r c ias 1 := by
  unfold monthlyEffort
  cents_omega

/-! ## Article 36 -/

/-- Source: DL 37/2018 [corpo] art. 36 (vigor 1900-01-01). Maximum percentages of comparticipation are raised by 10 % (reading chosen) for rehabilitation, acquisition and rehabilitation or land and construction under arts. 11 and 12. -/
def art36Percent (r : Reading) (base : Rate) : Rate := r.raise base 10000

/-- Source: DL 37/2018 [corpo] art. 36 (vigor 1900-01-01). The loan may cover the whole part not
comparticipated, within the limit of art. 18 n.º 3. -/
def art36MaxLoan (reference eligible comparticipation : Cents) : Cents :=
  maxLoanDirect reference eligible comparticipation

theorem art36_readings_differ_at_50 :
    art36Percent .percentagePoints 50000 = 60000 ∧ art36Percent .relative 50000 = 55000 := by decide

/-! ## Articles 38 to 40 -/

/-- Entities of art. 26 (letters a to e). -/
inductive Entity26
  | a | b | c | d | e
  deriving DecidableEq

/-- Source: DL 37/2018 [corpo] art. 38 n.º 1 e 2 (vigor 1900-01-01). Entities a) and b), and c) when acting in place of the Autonomous Regions or municipalities, can ask for rent support for sub-letting. -/
def canAskSubletSupport (e : Entity26) (actingInPlaceOfRegionOrMunicipality : Bool) : Bool :=
  match e with
  | .a | .b => true
  | .c => actingInPlaceOfRegionOrMunicipality
  | _ => false

/-- Source: DL 37/2018 [corpo] art. 38 n.º 3 (vigor 1900-01-01). The lease must have an initial term of at least five years and an express authorization to sub-let. -/
def subletLeaseValid (initialTermMonths : Nat) (expressSubletAuthorization : Bool) : Bool :=
  decide (60 ≤ initialTermMonths) && expressSubletAuthorization

/-- Source: DL 37/2018 [corpo] art. 38 n.º 4 (vigor 1900-01-01). Entities of art. 26 e) can ask support for rents of rehabilitated housing if the tenancy lasts at least ten years after completion. -/
def canAskResidentRentSupport (e : Entity26) (tenancyEnd completion : Date) : Bool :=
  decide (e = .e) && decide (addYears completion 10 ≤ tenancyEnd)

/-- Source: DL 37/2018 [corpo] art. 39 n.º 5 (vigor 2022-10-25). Median rent used: parish, else municipality, else NUTS III, else NUTS II. -/
def medianReference (freguesia concelho nuts3 nuts2 : Option Cents) : Option Cents :=
  match freguesia with
  | some v => some v
  | none => match concelho with
    | some v => some v
    | none => match nuts3 with
      | some v => some v
      | none => nuts2

/-- Increase of the maximum percentages in art. 39 n.º 3 (10 %: single-adult household or disability) and n.º 4 (30 %: over 65 in precarious tenancy), added when both apply. -/
def rentIncrease (unititulado disability over65Precarious : Bool) : Rate :=
  (if unititulado || disability then 10000 else 0) + (if over65Precarious then 30000 else 0)

/-- Source: DL 37/2018 [corpo] art. 39 n.º 2 (vigor 2022-10-25). Support for one year (1 to 10): years 1 to 5 up to 50 % of the yearly rent difference, capped at 12 times 40 % of the median rent; years 6 to 10 up to 25 %, capped at 12 times 20 %; none after the tenth. -/
def annualRentSupport (r : Reading) (inc : Rate) (year : Nat) (annualDifference median : Cents) : Cents :=
  if year = 0 then 0
  else if year ≤ 5 then min (pct annualDifference (r.raise 50000 inc)) (12 * pct median (r.raise 40000 inc))
  else if year ≤ 10 then min (pct annualDifference (r.raise 25000 inc)) (12 * pct median (r.raise 20000 inc))
  else 0

/-- Source: DL 37/2018 [corpo] art. 39 n.º 2 a) (vigor 2022-10-25). In the first five years, 50 % of the deposit due on the contract may also be supported. -/
def depositSupport (deposit : Cents) : Cents := pct deposit 50000

/-- Source: DL 37/2018 [corpo] art. 39 n.º 6 (vigor 2022-10-25). Support for a one-year period is paid at the start of the year after it ends, once the State budget funds reach IHRU. -/
def paymentDate (periodEnd : Date) : Date := ⟨periodEnd.y + 1, 1, 1⟩

theorem rentSupport_steps_down (r : Reading) (inc : Rate) (d m : Cents) (hd : 0 ≤ d) (hm : 0 ≤ m) (hi : 0 ≤ inc)
    (hr : r = .percentagePoints ∨ r = .relative) :
    annualRentSupport r inc 6 d m ≤ annualRentSupport r inc 5 d m := by
  unfold annualRentSupport
  simp only [show (6 : Nat) ≠ 0 by decide, show ¬ (6 ≤ 5) by decide, show (6 ≤ 10) by decide,
    show (5 : Nat) ≠ 0 by decide, show (5 ≤ 5) by decide, if_true, if_false]
  have e1 : r.raise 25000 inc ≤ r.raise 50000 inc := by
    rcases hr with rfl | rfl <;> unfold Reading.raise <;> cents_omega
  have e2 : r.raise 20000 inc ≤ r.raise 40000 inc := by
    rcases hr with rfl | rfl <;> unfold Reading.raise <;> cents_omega
  have := pct_mono_rate d hd _ _ e1
  have := pct_mono_rate m hm _ _ e2
  cents_omega

/-- Source: DL 37/2018 [corpo] art. 40 n.º 3 c) (vigor 1900-01-01). Last day of the two months to
make a new sub-lease. -/
def newSubleaseDeadline (cessation : Date) : Date := passaFim (addMonths cessation 2)

/-- Source: DL 37/2018 [corpo] art. 40 n.º 3 c) (vigor 1900-01-01). Lapse two months after the end
of a sub-lease with no new sub-lease made in that time. The date given is the last day of the two
months: the right lapses when that day ends. -/
def lapseNoNewSublease (cessation : Date) (newSublease : Option Date) : Option Date :=
  match newSublease with
  | some d =>
      if d ≤ newSubleaseDeadline cessation then none else some (newSubleaseDeadline cessation)
  | none => some (newSubleaseDeadline cessation)

/-- Sub-lease ended on 13 October 2026: the two months end on Sunday, 13 December, and a new
sub-lease made on Monday is in time. -/
example : lapseNoNewSublease ⟨2026, 10, 13⟩ (some ⟨2026, 12, 14⟩) = none := by decide +kernel

/-- Source: DL 37/2018 [corpo] art. 40 n.º 3 b) (vigor 1900-01-01). A rent rise above the annual update coefficient (milli-percent) is a lapse event. -/
def rentRiseExceedsUpdate (oldRent newRent : Cents) (updateCoefficient : Rate) : Bool :=
  decide (oldRent + pct oldRent updateCoefficient < newRent)

def minOpt : Option Date → Option Date → Option Date
  | none, b => b
  | a, none => a
  | some a, some b => some (if a ≤ b then a else b)

/-- Source: DL 37/2018 [corpo] art. 40 n.º 3 (vigor 1900-01-01). The right lapses at the earliest of: end of the lease, a contract change raising the rent above the update, or two months after the end of a sub-lease without a new one. -/
def lapseDate (leaseEnd : Option Date) (rentRise : Option (Date × Cents × Cents)) (updateCoefficient : Rate)
    (subleaseCessation : Option Date) (newSublease : Option Date) : Option Date :=
  let b := match rentRise with
    | some (d, o, n) => if rentRiseExceedsUpdate o n updateCoefficient then some d else none
    | none => none
  let c := match subleaseCessation with
    | some cs => lapseNoNewSublease cs newSublease
    | none => none
  minOpt (minOpt leaseEnd b) c

/-- Source: DL 37/2018 [corpo] art. 40 n.º 4 (vigor 1900-01-01). The beneficiary entity reports the lapse fact to IHRU within 30 days of its occurrence. -/
def lapseReportDeadline (occurrence : Date) : Date :=
  Date.ofDays (ccEnd calendario occurrence.toDays 30)

/-- Lease ended on Friday, 13 November 2026: the 30 days end on Sunday, 13 December, and pass to
Monday. -/
example : lapseReportDeadline ⟨2026, 11, 13⟩ = ⟨2026, 12, 14⟩ := by decide +kernel

/-! ## Articles 41 to 43 -/

/-- Purposes of rehabilitation financing under art. 41 n.º 1. -/
inductive RehabPurpose
  | degradedUrbanArea
  | occupiedOrToBeAssigned
  | coOwnedFractions
  | complementaryEquipment
  | residentialUnits
  deriving DecidableEq

/-- Source: DL 37/2018 [corpo] art. 41 n.º 1 (vigor 2022-10-25). Who may be financed for which purpose (a: a, b, d, e; b: a, b, c; c: a, b; d: any; e: a, b, c). -/
def rehabFinancingAllowed (e : Entity26) : RehabPurpose → Bool
  | .degradedUrbanArea => decide (e = .a ∨ e = .b ∨ e = .d ∨ e = .e)
  | .occupiedOrToBeAssigned => decide (e = .a ∨ e = .b ∨ e = .c)
  | .coOwnedFractions => decide (e = .a ∨ e = .b)
  | .complementaryEquipment => true
  | .residentialUnits => decide (e = .a ∨ e = .b ∨ e = .c)

/-- Source: DL 37/2018 [corpo] art. 41 n.º 4 (vigor 2022-10-25). Temporary accommodation: financed
for at most 18 months, by the rent the entity pays less the rent paid by the sub-tenant, up to the
reference value. `months` is the number of the month, from 1: after the 18th there is no support,
and the first 18 keep theirs. -/
def temporaryHousingSupport (months : Nat) (rentPaidByEntity rentPaidBySubtenant reference : Cents) : Cents :=
  if months ≤ 18 then min (max 0 (rentPaidByEntity - rentPaidBySubtenant)) reference else 0

/-- Source: DL 37/2018 [corpo] art. 42 n.º 1 e 2 (vigor 2020-11-02). The reference value is the controlled-cost maximum price, which may be raised by up to 25 % in exceptional, justified cases accepted by IHRU. -/
def maxRehabReference (base : Cents) (exceptionalAccepted : Bool) : Cents :=
  if exceptionalAccepted then base + pct base 25000 else base

/-- Source: DL 37/2018 [corpo] art. 43 (vigor 1900-01-01). Rehabilitation comparticipation: at most 50 % of eligible expenses and at most 40 % of the reference value (percentages as parameters for art. 36). -/
def rehabMax (eligible reference : Cents) (pctEligible pctReference : Rate) : Cents :=
  min (pct eligible pctEligible) (pct reference pctReference)

/-- Source: DL 37/2018 [corpo] art. 43 (vigor 1900-01-01). Rehabilitation comparticipation without art. 36 (50 % and 40 %). -/
def rehabMaxArt43 (eligible reference : Cents) : Cents := rehabMax eligible reference 50000 40000

/-- Source: DL 37/2018 [corpo] art. 43 (vigor 1900-01-01). With art. 36 (arts. 11, 12), both percentages raised by 10 %. -/
def rehabMaxArt36 (rd : Reading) (eligible reference : Cents) : Cents :=
  rehabMax eligible reference (art36Percent rd 50000) (art36Percent rd 40000)

theorem rehabMax_le_reference (e r : Cents) : rehabMaxArt43 e r ≤ pct r 40000 := by
  unfold rehabMaxArt43 rehabMax; cents_omega

theorem art36_raises_rehab (rd : Reading) (e r : Cents) (he : 0 ≤ e) (hr : 0 ≤ r) :
    rehabMaxArt43 e r ≤ rehabMaxArt36 rd e r := by
  unfold rehabMaxArt43 rehabMaxArt36 rehabMax
  have h1 : pct e 50000 ≤ pct e (art36Percent rd 50000) :=
    pct_mono_rate e he _ _ (by cases rd <;> unfold art36Percent Reading.raise <;> cents_omega)
  have h2 : pct r 40000 ≤ pct r (art36Percent rd 40000) :=
    pct_mono_rate r hr _ _ (by cases rd <;> unfold art36Percent Reading.raise <;> cents_omega)
  cents_omega

/-! ## Articles 47, 51, 54, 55, 56 -/

/-- Source: DL 37/2018 [corpo] art. 47 (vigor 2019-06-29). Construction comparticipation: 35 % of the cost for the housing areas, plus the other eligible expenses. -/
def constructionMax (housingAreaCost otherEligible : Cents) : Cents := pct housingAreaCost 35000 + otherEligible

/-- The other reading: 35 % of the sum of the cost of the housing areas and the other expenses.
Source: DL 37/2018 [corpo] art. 47 (vigor 2019-06-29). -/
def constructionMaxB (housingAreaCost otherEligible : Cents) : Cents :=
  pct (housingAreaCost + otherEligible) 35000

theorem construction_readings_ordered (h o : Cents) (ho : 0 ≤ o) :
    constructionMaxB h o ≤ constructionMax h o := by
  unfold constructionMaxB constructionMax; cents_omega

/-- Source: DL 37/2018 [corpo] art. 51 (vigor 1900-01-01). Acquisition comparticipation: at most 40 % of eligible expenses and at most 30 % of the reference value. -/
def acquisitionMax (eligible reference : Cents) : Cents := min (pct eligible 40000) (pct reference 30000)

/-- Source: DL 37/2018 [corpo] art. 54 (vigor 2019-06-29). Reference for land: the maximum land value changed by the ownership coefficient (milli-percent), plus 10 % of the promotion cost for infrastructure when it applies. -/
def landReference (maxLandValue : Cents) (ownershipCoefficient : Rate) (withInfrastructure : Bool) (promotionCost : Cents) : Cents :=
  pct maxLandValue ownershipCoefficient + (if withInfrastructure then pct promotionCost 10000 else 0)

/-- Source: DL 37/2018 [corpo] art. 55 (vigor 1900-01-01). Land comparticipation: at most half of the cost, and at most 35 % of the art. 54 reference. -/
def landComparticipationMax (cost reference : Cents) : Cents := min (cost / 2) (pct reference 35000)

/-- Source: DL 37/2018 [corpo] art. 56 n.º 1 (vigor 2020-11-02). Land loan: the part of the cost
(price of the land or its infrastructure) that is not comparticipated, with the total financing
(comparticipation and loan) at most 90 % of the reference. -/
def landLoanMax (cost reference comparticipation : Cents) : Cents :=
  max 0 (min (cost - comparticipation) (pct reference 90000 - comparticipation))

/-- Land of 100 000 €, reference of 1 000 000 €, comparticipation of 50 000 €: a loan of up to the
50 000 € still to pay. -/
example : landLoanMax 10000000 100000000 5000000 = 5000000 := by decide

/-- Source: DL 37/2018 [corpo] art. 56 n.º 2 (vigor 2020-11-02). Term of at most five years from the purchase, extendable by the lender for construction in phases. -/
def landLoanTermValid (acquisition maturity : Date) (phasedConstruction lenderExtended : Bool) : Bool :=
  decide (maturity ≤ addYears acquisition 5) || (phasedConstruction && lenderExtended)

/-- With the largest comparticipation, the total passes neither the cost nor 90 % of the
reference. -/
theorem landLoan_total_le_reference (ref cost : Cents) (hr : 0 ≤ ref) (hc : 0 ≤ cost) :
    landComparticipationMax cost ref + landLoanMax cost ref (landComparticipationMax cost ref) ≤
      min cost (pct ref 90000) := by
  unfold landLoanMax landComparticipationMax; cents_omega

/-! ## Article 58 -/

/-- Source: DL 37/2018 [corpo] art. 58 (vigor 2021-03-15). IHRU publishes by 31 January each year the allocation, the percentages per type and how to apply, all three items. -/
def annualPublicationCompliant (year : Nat) (published : Date) (hasAllocation hasPercentages hasHowTo : Bool) : Bool :=
  decide (published ≤ passaFim ⟨year, 1, 31⟩) && hasAllocation && hasPercentages && hasHowTo

/-- 31 January 2027 is a Sunday: the publication on Monday is in time. -/
example : annualPublicationCompliant 2027 ⟨2027, 2, 1⟩ true true true = true := by decide +kernel

end Law.Acts.DL_37_2018.P001
