import Law.Common

/-!
# DL 29/2018 (Porta de Entrada, programa de apoio ao alojamento urgente): income scale, supports, limits, alienation

## Articles formalized (DL 29/2018 [corpo])
* art. 3: n.º 1 c), j) (single-adult household, equivalence scale, average monthly income), n.º 2 (income when the
  annual figure cannot be established).
* art. 9: n.º 3 (five-year maximum duration of protocols, extension), n.º 4 (homologation of addenda).
* art. 12: n.º 2 (value of support in kind; technical support capped at 10 % of the estimated contract price).
* art. 14: n.º 3 and n.º 5 (temporary accommodation: starts at the event, 18-month limit, 36 with authorisation).
* art. 15: n.º 1 (modalities and ownership condition), n.º 2 (when acquisition/new build is open to owners),
  n.º 3 (expenses included in the works), n.º 4 (advance for complementary contracts).
* art. 15-A: n.º 2 (30-day delivery, temporary support until delivery), n.º 3 (15-year lease, same rent),
  n.º 4 and n.º 6 (what the owner may do after the lease ends), n.º 5 (rent capped by the PAA limit).
* art. 16: n.º 2 and 3 (rent comparticipation, five years), n.º 4 and 5 (works / acquisition: investment minus 180 times
  25 % of the RMM), n.º 6 and 7 (lowest of three quotes), n.º 8 (reassessment trigger), n.º 9 (owner of a let dwelling:
  50 %), n.º 10 (IAS floor, maturity and 25 % effort for acquisition loans).
* art. 17: n.º 1 a) to e), n.º 2 to 4 (reference caps, NUTS fallback, uplift of one quarter).
* art. 18: n.º 1 (municipal favourable opinion), n.º 3 (12-month lapse), n.º 4 and 5 (title for works support).
* art. 22: n.º 1 (suspension), n.º 2 (30 days to report changes).
* art. 23: n.º 1 to 7 (special alienation regime: 15 or 5 years, 15 business days, IHRU second, maximum price, sale to
  third parties, lapse and recovery after enforced sale).
* art. 25: annual report by 30 June. art. 26: 4 % management commission, balances carried over.
* art. 28: application in time (protocols after entry into force, PROHABITA agreements kept up to three years).

## Modelling choices and readings
* Money is `Cents`, percentages `Rate` (milli-percent). A percentage is rounded down to the cent (`pct`); the
  statute does not say how to round. Areas are whole m².
* Art. 3 j): weights are in hundredths. "Primeiro adulto não dependente" 1,0, others 0,7; each dependent 0,25, or 0,5
  in a single-adult household (c): exactly one non-dependent adult and at least one dependent); 0,25 per person with
  incapacity ≥ 60 %; 0,25 for the lone non-dependent adult (no other member) aged 65 or more. The RMM is
  annual / 12 divided by the weight, rounded down to the cent. A household with zero weight has RMM 0 (Lean division).
* Art. 3 n.º 2 says the monthly figure is "deduzido dos valores das subalíneas i) a iv)". Those values are scale weights
  (dimensionless), so they cannot be subtracted from an amount of money; we read "deduzido" as the same correction as
  in n.º 1 (division by the weight). Drafting slip, noted, not a finding.
* Art. 16 n.º 2: "diferença entre o valor correspondente a 25 % do rendimento médio mensal ... e o valor ... da renda" is
  read as rent minus 25 % of the RMM, floored at 0 (the support covers the part of the rent above the effort). The
  literal order (25 % RMM minus rent) would be positive only when the rent is already affordable.
* Art. 16 n.º 4 and 5: 180 × 25 % of the RMM is exactly 45 × RMM (`selfFundedPart_eq`), computed without rounding.
* Art. 17: the INE medians and the HCC price are per m², so they are multiplied by the area. In b) the higher of
  freguesia and concelho is taken; for the concelho value n.º 3's fallback (NUTS III, then NUTS II) is applied both to b)
  and e), as n.º 3 lists both even though it then says "apoio à respetiva aquisição" (slip, no rule lost since b) itself
  says "sem prejuízo do disposto no n.º 3"). n.º 2 still lists "alíneas c) a e)" although d) is revoked (harmless).
  The one-quarter uplift applies to the base limit of c) (before the art. 15 n.º 3 expenses are added).
* Art. 16 n.º 10 refers only to n.º 5 (acquisition); we apply its IAS floor and maturity limit only there. The works
  case of n.º 4 has only the reassessment of n.º 8. Life expectancy: the age of every borrower at maturity must not
  exceed it (`acquisitionLoanOk`).
* Art. 23 n.º 7 "Sem prejuízo do n.º 1" is read as an exception: comparticipation ≤ 5 000 € gives five years instead of
  fifteen (read cumulatively, n.º 7 would never change anything). Periods "a contar" end on the anniversary day
  inclusive; a missing day (29 February) falls back to the last day of the month. Business days are an input count.
* Art. 23 n.º 3: the CPI update is applied once per year from a list of annual average variation rates.
* Art. 22 n.º 2 and art. 15-A n.º 2: the text does not say how days are counted; calendar days are used.
* Art. 26: the 4 % is computed on the year's dotação, before the balances of earlier years are added.
* Art. 28: entry into force on the day after publication (art. 31) of 2018-05-04; "celebrados após a data da sua entrada
  em vigor" read strictly leaves protocols signed on 2018-05-05 itself under neither regime (`entry_day_gap`); this is a
  one-day literal gap, kept as a note. "Há menos de cinco anos" is counted back from publication.
* Art. 15-A n.º 2 gives the tenant temporary support "até a habitação lhe ser entregue"; this is the art. 14 support,
  so its 18/36-month limit still applies (`tenant_support_bounded`). Art. 9 n.º 3 lets protocols run five years while
  art. 18 n.º 3 makes candidacies lapse after 12 months (`protocol_alive_candidacy_lapsed`): consistent (protocols also
  frame execution), noted.

## Findings
None.

## Left out
Art. 3 n.º 1 a), b), d) to i), k), l) (definitions turning on judgment or other acts, used as inputs), art. 12 n.º 1 and 3
(forms of support, competence), art. 14 n.º 1, 2, 4 (purposes), art. 16 n.º 1, 11 and 12 (left to IHRU), art. 18 n.º 2,
6 and 7 (procedure), art. 22 (the reassessment itself), art. 23 n.º 9 to 11 (registration).
-/

namespace Law.Acts.DL_29_2018.P007

open Law

/-- `r` milli-percent of `x`, rounded down to the cent. -/
def pct (x : Cents) (r : Rate) : Cents := x * r / 100000

/-- Date with the day clamped to the last day of the month. -/
def clampDay (y m d : Nat) : Date := ⟨y, m, min d (Date.daysInMonth y m)⟩

/-- Same calendar day `k` years later (last day of the month if missing). -/
def addYears (t : Date) (k : Nat) : Date := clampDay (t.y + k) t.m t.d

/-- Same calendar day `k` months later (last day of the month if missing). -/
def addMonths (t : Date) (k : Nat) : Date :=
  clampDay (t.y + (t.m - 1 + k) / 12) ((t.m - 1 + k) % 12 + 1) t.d

/-! ## Art. 3: equivalence scale and average monthly income -/

/-- A household for the equivalence scale. `adultAge` is the age of the non-dependent adult (used only when he or she
lives alone). -/
structure Household where
  adults : Nat
  dependents : Nat
  disabled : Nat
  adultAge : Nat
  deriving Repr

/-- Source: DL 29/2018 [corpo] art. 3 n.º 1 c) (vigor 2023-05-30). Single-adult household: one non-dependent adult
and one or more dependents. -/
def Household.unititulado (h : Household) : Bool := h.adults == 1 && h.dependents ≥ 1

/-- Source: DL 29/2018 [corpo] art. 3 n.º 1 j) (vigor 2023-05-30). Equivalence scale, in hundredths: 1,0 first adult,
0,7 each other adult, 0,25 per dependent (0,5 in a single-adult household), +0,25 per person with incapacity ≥ 60 %,
+0,25 for a non-dependent adult aged 65 or more living alone. -/
def scaleWeight (h : Household) : Nat :=
  (if h.adults ≥ 1 then 100 + 70 * (h.adults - 1) else 0)
  + (if h.unititulado then 50 else 25) * h.dependents
  + 25 * h.disabled
  + (if h.adults == 1 && h.dependents == 0 && h.adultAge ≥ 65 then 25 else 0)

/-- Source: DL 29/2018 [corpo] art. 3 n.º 1 j) (vigor 2023-05-30). Average monthly income: one twelfth of the annual
income of the previous year, divided by the equivalence scale (rounded down to the cent). -/
def rmm (annual : Cents) (h : Household) : Cents := annual * 100 / (12 * (scaleWeight h : Int))

/-- Source: DL 29/2018 [corpo] art. 3 n.º 2 (vigor 2023-05-30). When the annual income cannot be established: total
income over the months in which it was actually received, corrected by the same scale. -/
def rmmPartial (total : Cents) (months : Nat) (h : Household) : Cents :=
  total * 100 / ((months : Int) * (scaleWeight h : Int))

/-- With twelve months of income the fallback of n.º 2 gives the same RMM as n.º 1 j). -/
theorem rmmPartial_twelve (a : Cents) (h : Household) : rmmPartial a 12 h = rmm a h := rfl

/-- Adding a dependent always raises the scale, even when it ends the +0,25 of a lone adult aged 65 or more
(1,25 becomes 1,5 as a single-adult household). -/
theorem weight_mono_dependents (h : Household) :
    scaleWeight h < scaleWeight { h with dependents := h.dependents + 1 } := by
  obtain ⟨a, d, s, g⟩ := h
  simp only [scaleWeight, Household.unititulado]
  by_cases ha : a = 1
  · subst ha; by_cases hd : d = 0
    · subst hd; by_cases hg : 65 ≤ g <;> simp [hg] <;> omega
    · have : 1 ≤ d := by omega
      simp [hd, this] <;> omega
  · simp [ha] <;> split <;> omega

/-- A dependent counts double in a single-adult household: one adult, two dependents weighs 2,0, two adults and two
dependents weigh 2,2. -/
example : scaleWeight ⟨1, 2, 0, 40⟩ = 200 ∧ scaleWeight ⟨2, 2, 0, 40⟩ = 220 ∧ scaleWeight ⟨1, 0, 0, 70⟩ = 125 := by
  decide

/-! ## Art. 9: protocols -/

/-- Source: DL 29/2018 [corpo] art. 9 n.º 3 (vigor 1900-01-01). A protocol lasts at most five years from signature,
unless IHRU approved an extension on the municipality's (or Autonomous Region's) grounds. -/
def protocolInForce (signed t : Date) (extension : Option Date) : Bool :=
  decide (signed ≤ t) &&
    (decide (t ≤ addYears signed 5) || match extension with | some e => decide (t ≤ e) | none => false)

/-- Source: DL 29/2018 [corpo] art. 9 n.º 4 (vigor 1900-01-01). Protocols need homologation by the housing minister;
an addendum needs it when it raises the global financing above the amount initially estimated. -/
def needsHomologation (isAddendum : Bool) (initialEstimate newTotal : Cents) : Bool :=
  !isAddendum || decide (newTotal > initialEstimate)

/-! ## Art. 12: support in kind -/

/-- Kinds of support in kind (art. 12 n.º 1). -/
inductive InKind where
  | rental (conditionedRent paidRent : Cents)
  | techSupportFiling
  | techSupportWorks (fixedByIHRU estimatedPrice : Cents)
  | materials (acquisitionValue : Cents)

/-- Source: DL 29/2018 [corpo] art. 12 n.º 2 (vigor 2022-10-25). Value of support in kind: rent differential;
technical support for works as fixed by IHRU up to 10 % of the estimated contract price; materials at acquisition
or book value. The technical support of subal. b) i) has no value rule (`none`). -/
def inKindValue : InKind → Option Cents
  | .rental c p => some (max 0 (c - p))
  | .techSupportFiling => none
  | .techSupportWorks f e => some (min f (pct e 10000))
  | .materials v => some v

theorem techSupport_le_ten_percent (f e : Cents) :
    ∀ v, inKindValue (.techSupportWorks f e) = some v → v ≤ pct e 10000 := by
  intro v h; simp only [inKindValue, Option.some.injEq] at h; subst h; exact Int.min_le_right _ _

/-! ## Art. 14: temporary accommodation -/

/-- Source: DL 29/2018 [corpo] art. 14 n.º 5 (vigor 2022-10-25). Maximum months of temporary-accommodation support:
18, or up to 36 in specially grounded cases authorised by IHRU. -/
def tempSupportCapMonths (speciallyAuthorised : Bool) : Nat := if speciallyAuthorised then 36 else 18

/-- Source: DL 29/2018 [corpo] art. 14 n.º 3 (vigor 2022-10-25). Support runs from the event, whatever the date of the
protocol (the protocol date is deliberately not an input), for the period fixed by IHRU within the cap of n.º 5. -/
def tempSupportCovers (event t : Date) (fixedMonths : Nat) (speciallyAuthorised : Bool) : Bool :=
  decide (event ≤ t) && decide (t ≤ addMonths event (min fixedMonths (tempSupportCapMonths speciallyAuthorised)))

/-! ## Art. 15: permanent housing -/

/-- Modalities of art. 15 n.º 1. -/
inductive Modality where
  | rent | rebuildOwn | acquireOrBuild | rebuildLetToEligible
  deriving DecidableEq

/-- Facts about the applicant relevant to art. 15. -/
structure Applicant where
  ownerOrUsufructuary : Bool      -- of the damaged dwelling, in whole or in part
  unfavourableMunicipalOpinion : Bool   -- n.º 2 a): legality or risk control
  relocationAgreement : Bool      -- n.º 2 b): agreement with the municipality
  isolatedOrOver65 : Bool         -- "isolados e ou com mais de 65 anos"
  farFromUrban : Bool
  householdSplitFavourable : Bool -- n.º 2 c): favourable opinion on splitting the household
  domesticViolenceVictims : Bool

/-- Source: DL 29/2018 [corpo] art. 15 n.º 2 (vigor 2020-11-02). Acquisition / new build (n.º 1 c)) for owners or
usufructuaries of the damaged dwelling whose rebuilding meets a), b) or c). -/
def acquisitionGroundForOwner (a : Applicant) : Bool :=
  a.unfavourableMunicipalOpinion
  || (a.relocationAgreement && a.isolatedOrOver65 && a.farFromUrban)
  || (a.householdSplitFavourable && a.domesticViolenceVictims)

/-- Source: DL 29/2018 [corpo] art. 15 n.º 1 (vigor 2020-11-02). Modality open to the applicant: rebuilding own
dwelling needs ownership or usufruct; acquisition by an owner needs a ground of n.º 2 (a non-owner, who has no
dwelling to rebuild, is not restricted by n.º 2); d) is the case of art. 15-A. -/
def modalityOpen (a : Applicant) (letToEligibleTenant : Bool) : Modality → Bool
  | .rent => true
  | .rebuildOwn => a.ownerOrUsufructuary
  | .acquireOrBuild => !a.ownerOrUsufructuary || acquisitionGroundForOwner a
  | .rebuildLetToEligible => letToEligibleTenant

/-- Source: DL 29/2018 [corpo] art. 15 n.º 3 (vigor 2020-11-02). Works charges include services (projects,
supervision, safety, with VAT and fees) and notarial and registration acts. -/
def worksCharges (works services notarialRegistry : Cents) : Cents := works + services + notarialRegistry

/-- Source: DL 29/2018 [corpo] art. 15 n.º 4 (vigor 2020-11-02). Eligible expenses of contracts complementary to the
main contract may be advanced. -/
def advanceAllowed (complementaryToMainContract eligible : Bool) : Bool := complementaryToMainContract && eligible

/-! ## Art. 15-A: owner of a let dwelling -/

/-- Source: DL 29/2018 [corpo] art. 15-A n.º 2 (vigor 2020-11-02). The owner must hand the dwelling back within 30
days after the works end. -/
def deliveredOnTime (worksEnd delivered : Date) : Bool := decide (delivered ≤ worksEnd.addDays 30)

/-- Source: DL 29/2018 [corpo] art. 15-A n.º 2 (vigor 2020-11-02). The tenant has temporary support during the works
and until delivery; it is the art. 14 support, so the art. 14 n.º 5 cap still bounds it. -/
def tenantTempSupport (worksStart delivered t : Date) (fixedMonths : Nat) (speciallyAuthorised : Bool) : Bool :=
  decide (t < delivered) && tempSupportCovers worksStart t fixedMonths speciallyAuthorised

/-- However late the delivery, the tenant's support stops at 36 months after the works start. -/
theorem tenant_support_bounded (s d t : Date) (m : Nat) (b : Bool)
    (h : tenantTempSupport s d t m b = true) : t ≤ addMonths s (min m (tempSupportCapMonths b)) := by
  simp only [tenantTempSupport, tempSupportCovers, Bool.and_eq_true, decide_eq_true_eq] at h
  exact h.2.2

/-- Source: DL 29/2018 [corpo] art. 15-A n.º 3 (vigor 2020-11-02). The lease keeps the pre-disaster conditions and runs
at least 15 years from delivery; rent is the pre-disaster rent capped by the PAA limit (n.º 5). -/
def leaseOk (delivered leaseEnd : Date) (preDisasterRent paaCap newRent : Cents) : Bool :=
  decide (addYears delivered 15 ≤ leaseEnd) && decide (newRent = min preDisasterRent paaCap)

/-- How a lease under art. 15-A ends. -/
inductive Cessation where
  | ownerInitiative | notCausedByOwner

/-- What the owner does with the dwelling afterwards. -/
inductive NextUse where
  | affordableRentalPAA | saleUnderArt23 | otherLease | other

/-- Source: DL 29/2018 [corpo] art. 15-A n.º 4 (vigor 2020-11-02). After a cessation not caused by the owner, during the
remaining term he may only let under the PAA or sell under art. 23. Source: DL 29/2018 [corpo] art. 15-A n.º 6
(vigor 2020-11-02). Termination on the owner's initiative is a definitive breach (`false`). -/
def ownerConduct (c : Cessation) (u : NextUse) (withinRemainingTerm : Bool) : Bool :=
  match c, u with
  | .ownerInitiative, _ => false
  | .notCausedByOwner, .affordableRentalPAA => true
  | .notCausedByOwner, .saleUnderArt23 => true
  | .notCausedByOwner, _ => !withinRemainingTerm

/-! ## Art. 16: amounts -/

/-- Source: DL 29/2018 [corpo] art. 16 n.º 2 (vigor 2020-11-02). Monthly rent comparticipation: the rent minus 25 % of
the RMM, never negative; renewed by 12-month periods. -/
def rentComparticipation (rmm rent : Cents) : Cents := max 0 (rent - pct rmm 25000)

/-- Source: DL 29/2018 [corpo] art. 16 n.º 3 (vigor 2020-11-02). The monthly rent comparticipation lasts at most five
years (60 months). -/
def rentSupportMonthsOk (months : Nat) : Bool := months ≤ 60

/-- When the rent exceeds the effort, the beneficiary pays exactly 25 % of the RMM. -/
theorem rent_effort_exact (rmm rent : Cents) (h : pct rmm 25000 ≤ rent) :
    rent - rentComparticipation rmm rent = pct rmm 25000 := by
  simp only [rentComparticipation, Cents] at *; omega

/-- Source: DL 29/2018 [corpo] art. 16 n.º 4 (vigor 2020-11-02). The part left to the beneficiary: 180 times 25 % of
the RMM. -/
def selfFundedPart (rmm : Cents) : Cents := 180 * (rmm * 25000) / 100000

theorem selfFundedPart_eq (rmm : Cents) : selfFundedPart rmm = 45 * rmm := by
  simp only [selfFundedPart, Cents]; omega

/-- Source: DL 29/2018 [corpo] art. 16 n.º 4 (vigor 2020-11-02). Works comparticipation: investment considered by
IHRU minus 180 × 25 % of the RMM. Source: DL 29/2018 [corpo] art. 16 n.º 5 (vigor 2020-11-02). Same for acquisition
(price or total investment). Never negative. -/
def investmentComparticipation (investment rmm : Cents) : Cents := max 0 (investment - selfFundedPart rmm)

theorem investment_antitone_rmm (inv r1 r2 : Cents) (h : r1 ≤ r2) :
    investmentComparticipation inv r2 ≤ investmentComparticipation inv r1 := by
  simp only [investmentComparticipation, selfFundedPart_eq, Cents] at *; omega

/-- No comparticipation at all once 45 months of RMM cover the investment. -/
theorem investment_zero_iff (inv rmm : Cents) :
    investmentComparticipation inv rmm = 0 ↔ inv ≤ 45 * rmm := by
  simp only [investmentComparticipation, selfFundedPart_eq, Cents]; omega

/-- Source: DL 29/2018 [corpo] art. 16 n.º 6 (vigor 2020-11-02). Three quotes are required. Source: DL 29/2018 [corpo]
art. 16 n.º 7 (vigor 2020-11-02). One is enough when the municipality declares difficulty and IHRU accepts. -/
def quotesSufficient (quotes : List Cents) (municipalityDeclaresDifficulty ihruAccepts : Bool) : Bool :=
  quotes.length ≥ 3 || (municipalityDeclaresDifficulty && ihruAccepts && quotes.length ≥ 1)

/-- Source: DL 29/2018 [corpo] art. 16 n.º 6 (vigor 2020-11-02). In any works case the comparticipation never exceeds the
lowest quote plus the art. 15 n.º 3 expenses. -/
def worksComparticipation (formula : Cents) (quotes : List Cents) (extra : Cents) : Option Cents :=
  quotes.min?.map fun q => min formula (q + extra)

theorem works_le_lowest_quote (f e c : Cents) (qs : List Cents) (q : Cents) (hq : qs.min? = some q)
    (h : worksComparticipation f qs e = some c) : c ≤ q + e := by
  simp only [worksComparticipation, hq, Option.map_some, Option.some.injEq] at h
  subst h; exact Int.min_le_right _ _

/-- Source: DL 29/2018 [corpo] art. 16 n.º 8 (vigor 2020-11-02). Reassessment is due when the beneficiaries have no
other resources and the loan instalment exceeds 25 % of the RMM. -/
def reassessmentDue (noOtherResources : Bool) (instalment rmm : Cents) : Bool :=
  noOtherResources && decide (instalment * 100 > 25 * rmm)

/-- Source: DL 29/2018 [corpo] art. 16 n.º 9 (vigor 2020-11-02). For an art. 15-A dwelling the comparticipation is at
most 50 % of the eligible expenses and at most the art. 17 n.º 1 c) reference value (price per m² × area). -/
def letDwellingCap (eligible hccPricePerM2 : Cents) (area : Nat) : Cents :=
  min (pct eligible 50000) (hccPricePerM2 * area)

/-- Source: DL 29/2018 [corpo] art. 16 n.º 10 (vigor 2020-11-02). An acquisition loan must leave the household at least
the IAS of its RMM net of existing housing loans, keep the instalment within 25 % of that net RMM, and mature before
any borrower passes the life expectancy at birth. -/
def acquisitionLoanOk (rmm ias existingHousingCharge instalment : Cents) (borrowerAges : List Nat)
    (maturityYears lifeExpectancy : Nat) : Bool :=
  let net := rmm - existingHousingCharge
  decide (instalment * 100 ≤ 25 * net) && decide (net - instalment ≥ ias) &&
    borrowerAges.all (fun a => a + maturityYears ≤ lifeExpectancy)

/-- A borrower who has reached the life expectancy cannot get any loan of positive maturity under n.º 10 (the case of
n.º 8 reassessment for elderly beneficiaries). -/
theorem no_loan_past_life_expectancy (r i e k : Cents) (ages : List Nat) (a m le : Nat)
    (ha : a ∈ ages) (hle : le ≤ a) (hm : 1 ≤ m) : acquisitionLoanOk r i e k ages m le = false := by
  have : ages.all (fun a => a + m ≤ le) = false :=
    List.all_eq_false.mpr ⟨a, ha, by simp; omega⟩
  simp [acquisitionLoanOk, this]

/-! ## Art. 17: reference values -/

/-- Source: DL 29/2018 [corpo] art. 17 n.º 3 (vigor 2023-05-30). Median value for a concelho missing from the INE data:
NUTS III, else NUTS II. -/
def medianWithFallback (concelho nuts3 nuts2 : Option Cents) : Option Cents := concelho <|> nuts3 <|> nuts2

/-- Source: DL 29/2018 [corpo] art. 17 n.º 1 b) (vigor 2023-05-30). Rent cap: higher of the freguesia and concelho
median rent per m², times the area. -/
def rentCap (freguesia concelho nuts3 nuts2 : Option Cents) (area : Nat) : Option Cents :=
  match freguesia, medianWithFallback concelho nuts3 nuts2 with
  | some f, some c => some (max f c * area)
  | some f, none => some (f * area)
  | none, some c => some (c * area)
  | none, none => none

/-- Source: DL 29/2018 [corpo] art. 17 n.º 1 a) (vigor 2023-05-30). Daily cap for hotel accommodation: RevPAR of the
NUTS II region (INE). -/
def hotelDailyCap (revparNuts2 : Cents) : Cents := revparNuts2

/-- Source: DL 29/2018 [corpo] art. 17 n.º 1 c) (vigor 2023-05-30). Works cap: HCC price per m² × area. Source: DL
29/2018 [corpo] art. 17 n.º 2 (vigor 2023-05-30). Raised by up to one quarter in exceptional cases (uplift in
milli-percent, at most 25 %) and increased by the art. 15 n.º 3 expenses. -/
def worksCap (hccPricePerM2 : Cents) (area : Nat) (uplift : Rate) (extra : Cents) : Cents :=
  let base := hccPricePerM2 * area
  base + pct base (min (max uplift 0) 25000) + extra

theorem worksCap_le (p : Cents) (a : Nat) (u e : Cents) (hp : 0 ≤ p) :
    worksCap p a u e ≤ p * a + p * a / 4 + e := by
  simp only [worksCap, pct]
  have h0 : 0 ≤ p * (a : Int) := Int.mul_nonneg hp (Int.natCast_nonneg a)
  generalize p * (a : Int) = b at *
  have hm : min (max u 0) 25000 ≤ 25000 := Int.min_le_right _ _
  have hm0 : 0 ≤ min (max u 0) 25000 := Int.le_min.mpr ⟨Int.le_max_right _ _, by decide⟩
  generalize min (max u 0) 25000 = r at *
  have : b * r ≤ b * 25000 := Int.mul_le_mul_of_nonneg_left hm h0
  simp only [Cents, Rate] at *; omega

/-- Source: DL 29/2018 [corpo] art. 17 n.º 1 e) (vigor 2023-05-30). Acquisition cap: concelho median sale value per m²
of new dwellings (with the n.º 3 fallback), times the area, plus the art. 15 n.º 3 expenses (n.º 2). -/
def acquisitionCap (concelho nuts3 nuts2 : Option Cents) (area : Nat) (extra : Cents) : Option Cents :=
  (medianWithFallback concelho nuts3 nuts2).map fun m => m * area + extra

/-- Source: DL 29/2018 [corpo] art. 17 n.º 4 (vigor 2023-05-30). A price above the reference value is replaced by the
reference value in the art. 16 formula. Source: DL 29/2018 [corpo] art. 17 n.º 1 (vigor 2023-05-30). -/
def cappedInvestmentComparticipation (price cap rmm : Cents) : Cents :=
  investmentComparticipation (min price cap) rmm

/-- The cap of art. 17 n.º 1 binds: never more than the formula applied to the reference value. -/
theorem capped_le_cap (price cap rmm : Cents) :
    cappedInvestmentComparticipation price cap rmm ≤ investmentComparticipation cap rmm := by
  simp only [cappedInvestmentComparticipation, investmentComparticipation, selfFundedPart_eq, Cents]; omega

/-! ## Art. 18: candidacies -/

/-- Source: DL 29/2018 [corpo] art. 18 n.º 1 (vigor 2022-10-25). Only candidacies with the municipality's (or
Autonomous Region's) favourable opinion are sent to IHRU. -/
def forwardedToIHRU (favourableOpinion : Bool) : Bool := favourableOpinion

/-- Source: DL 29/2018 [corpo] art. 18 n.º 3 (vigor 2022-10-25). A request lapses if its file is not sent to IHRU within
12 months of the protocol it belongs to. -/
def requestLapsed (protocol : Date) (sent : Option Date) (today : Date) : Bool :=
  match sent with
  | some s => decide (addMonths protocol 12 < s)
  | none => decide (addMonths protocol 12 < today)

/-- A protocol can be in force (art. 9 n.º 3) while every new candidacy under it has lapsed (art. 18 n.º 3). -/
theorem protocol_alive_candidacy_lapsed :
    protocolInForce ⟨2020, 1, 15⟩ ⟨2022, 3, 1⟩ none = true ∧
    requestLapsed ⟨2020, 1, 15⟩ none ⟨2022, 3, 1⟩ = true := by decide

/-- Title of the applicant to the dwelling. -/
inductive Title where
  | owner | usufructuary | coOwner | heir

/-- Source: DL 29/2018 [corpo] art. 18 n.º 4 (vigor 2022-10-25). Works support: owners qualify; usufructuaries,
co-owners and heirs need the express authorisation of the owners, co-owners or co-heirs. Source: DL 29/2018 [corpo]
art. 18 n.º 5 (vigor 2022-10-25). If authorisation is shown impossible, IHRU may, on the municipality's proposal,
fund an alternative solution (`alternativeOk`). -/
def worksSupportTitle (t : Title) (authorised authorisationImpossible municipalityProposes ihruAccepts : Bool) :
    Bool × Bool :=
  match t with
  | .owner => (true, false)
  | _ => (authorised, !authorised && authorisationImpossible && municipalityProposes && ihruAccepts)

/-! ## Art. 22: monitoring -/

/-- Source: DL 29/2018 [corpo] art. 22 n.º 1 (vigor 1900-01-01). Failure to deliver requested information suspends the
comparticipation. -/
def comparticipationSuspended (requested delivered : Bool) : Bool := requested && !delivered

/-- Source: DL 29/2018 [corpo] art. 22 n.º 2 (vigor 1900-01-01). Changes in composition or income, or other supports
received, must be reported to IHRU within 30 days. -/
def changeReportedOnTime (change reported : Date) : Bool := decide (reported ≤ change.addDays 30)

/-! ## Art. 23: special alienation regime -/

/-- Source: DL 29/2018 [corpo] art. 23 n.º 1 (vigor 2020-11-02). 15 years. Source: DL 29/2018 [corpo] art. 23 n.º 7
(vigor 2020-11-02). Five years when the comparticipation is at most 5 000 €. -/
def alienationYears (comparticipation : Cents) : Nat := if comparticipation ≤ 500000 then 5 else 15

/-- Source: DL 29/2018 [corpo] art. 23 n.º 6 (vigor 2020-11-02). The regime runs from acquisition or last use of the
works financing and lapses at the end of the period, or on dação or enforced sale for mortgage debts. -/
def alienationRegimeActive (start t : Date) (comparticipation : Cents) (enforcedSaleOrDacao : Bool) : Bool :=
  !enforcedSaleOrDacao && decide (start ≤ t) && decide (t ≤ addYears start (alienationYears comparticipation))

/-- One cent above 5 000 € triples the period. -/
theorem alienation_cliff : alienationYears 500000 = 5 ∧ alienationYears 500001 = 15 := by decide

/-- Who acquires when the holders want to sell. -/
inductive Buyer where
  | municipality | ihru | third
  deriving DecidableEq

/-- An answer: business day (counted from receipt of the notice) and whether the option is exercised. -/
abbrev Answer := Option (Nat × Bool)

/-- Source: DL 29/2018 [corpo] art. 23 n.º 2 (vigor 2020-11-02). The option is exercised only by an answer within 15
business days; silence is renunciation. -/
def exercises : Answer → Bool
  | some (d, ex) => d ≤ 15 && ex
  | none => false

/-- Source: DL 29/2018 [corpo] art. 23 n.º 4 (vigor 2020-11-02). The municipality has the first option, IHRU the second
on the same terms; otherwise a third party may buy. -/
def buyer (municipality ihru : Answer) : Buyer :=
  if exercises municipality then .municipality else if exercises ihru then .ihru else .third

/-- A late "yes" from the municipality counts as renunciation and passes the option to IHRU. -/
theorem late_answer_is_renunciation : buyer (some (16, true)) (some (3, true)) = .ihru := by decide

/-- Source: DL 29/2018 [corpo] art. 23 n.º 3 (vigor 2020-11-02). Maximum option price: final value given by IHRU minus
the comparticipation, updated by the annual average CPI variation of each year. -/
def maxOptionPrice (finalValue comparticipation : Cents) (cpiRates : List Rate) : Cents :=
  cpiRates.foldl (fun acc r => acc + pct acc r) (finalValue - comparticipation)

/-- Source: DL 29/2018 [corpo] art. 23 n.º 5 (vigor 2020-11-02). After both renounce, sale to a third party requires
paying IHRU the comparticipation and the Tax Authority the VAT reduction (possibly at the deed). -/
def thirdPartySaleAllowed (municipality ihru : Answer) (paidComparticipation paidVatReduction : Bool) : Bool :=
  buyer municipality ihru == .third && paidComparticipation && paidVatReduction

/-- Source: DL 29/2018 [corpo] art. 23 n.º 6 (vigor 2020-11-02). After an enforced sale IHRU recovers the
comparticipation from what is left once the mortgage debts and costs are paid. -/
def ihruRecovery (proceeds mortgageDebts costs comparticipation : Cents) : Cents :=
  min comparticipation (max 0 (proceeds - mortgageDebts - costs))

/-! ## Art. 25, 26: reporting and budget -/

/-- Source: DL 29/2018 [corpo] art. 25 (vigor 1900-01-01). The report on year `y` is due to the minister by 30 June of
year `y + 1`. -/
def reportOnTime (y : Nat) (submitted : Date) : Bool := decide (submitted ≤ (⟨y + 1, 6, 30⟩ : Date))

/-- Source: DL 29/2018 [corpo] art. 26 n.º 1 (vigor 1900-01-01). IHRU's management commission is 4 % of the year's
dotação; the year's funds for comparticipations are the rest plus the balances of earlier years. -/
def managementCommission (dotacao : Cents) : Cents := pct dotacao 4000

/-- Source: DL 29/2018 [corpo] art. 26 n.º 1 (vigor 1900-01-01). Funds left for comparticipations in a year. -/
def comparticipationFunds (dotacao priorBalances : Cents) : Cents :=
  dotacao - managementCommission dotacao + priorBalances

theorem commission_le (d : Cents) : managementCommission d ≤ d / 25 := by
  simp only [managementCommission, pct, Cents, Rate] at *; omega

/-! ## Art. 28: application in time -/

/-- Source: DL 29/2018 [corpo] art. 31 (vigor 1900-01-01). Entry into force on the day after publication
(Diário da República of 2018-05-04). -/
def entryIntoForce : Date := ⟨2018, 5, 5⟩

/-- Publication date of DL 29/2018 (header of the DRE record). -/
def publication : Date := ⟨2018, 5, 4⟩

/-- Source: DL 29/2018 [corpo] art. 28 n.º 1 (vigor 1900-01-01). The regime applies to candidacies in protocols signed
after the date of entry into force. -/
def regimeApplies (protocolSigned : Date) : Bool := decide (entryIntoForce < protocolSigned)

/-- Source: DL 29/2018 [corpo] art. 28 n.º 2 (vigor 1900-01-01). PROHABITA direct-financing agreements signed less than
five years before publication stay in force for at most three years from publication. -/
def prohabitaAgreementKept (signed t : Date) : Bool :=
  decide ((⟨publication.y - 5, publication.m, publication.d⟩ : Date) < signed) && decide (signed ≤ publication) &&
    decide (t ≤ addYears publication 3)

/-- Read strictly, a protocol signed on the very day of entry into force is under neither the new regime nor (being
after publication) a kept PROHABITA agreement. -/
theorem entry_day_gap (t : Date) :
    regimeApplies entryIntoForce = false ∧ prohabitaAgreementKept entryIntoForce t = false := by
  simp only [regimeApplies, prohabitaAgreementKept, entryIntoForce, publication]
  constructor
  · decide
  · simp only [Bool.and_eq_false_iff, decide_eq_false_iff_not]; left; right; decide

end Law.Acts.DL_29_2018.P007
