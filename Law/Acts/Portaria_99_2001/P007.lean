import Law.Common

/-!
# Portaria 99/2001 (RURIS, early retirement aid) — Regulamento, arts. 3–14, 16, 17, 19

Formalized (all from the annex, vigor 1900-01-01 in the DB):
* art. 3 — definitions: professional capacity, residence in the area, UDE (1200 € of standard gross margin),
  economic dimension, dependent spouse.
* art. 4 — access conditions of the transferring farmer (ages 55–65, 10 years of activity, contributions,
  minimum area, ≤ 15 % area increase in 12 months, transfer of the whole holding; tenant case n.º 2–3;
  split holdings n.º 4).
* art. 5 — farmer commitments: cease by 65, old-age pension request deadline, cessation window
  (after the contract, within 6 months of approval, one extension ≤ 6 months).
* art. 6 — self-consumption reserve (≤ 10 % of area, ≤ 1 ha; irrigated/vineyard/orchard/olive ≤ 0,25 ha).
* art. 7 — joint aid to farmer and spouse.
* art. 8 — agricultural transferee conditions (age < 50 with exceptions; legal persons).
* art. 9 — agricultural transferee commitments (8 UDE within 2 years, 10 years without dimension loss).
* art. 10 — non-agricultural transferee (10 years, afforestation or agro-ecological reserves).
* art. 11 — amount: base 4500/3600/5700 €, +1200 € once for a young first installation (not for a 1st-degree
  relative taking by lease), +390 €/ha irrigated etc., +96 €/ha dry; monthly cap 725/900 €; 10 years;
  survivors; complement to old-age pension; split among co-holders.
* art. 12–13 — aid to family members and workers: conditions, 291 €/month, until 65, max 2 per holding.
* art. 14 n.º 3 — application at the latest 8 months before turning 65.
* art. 16 — contract within 20 days of approval.
* art. 17 — payment start (≤ 2 months after communication), due from the month after confirmation,
  suspension when the January declaration is missing.
* art. 19 — transferee sanction: 10 % of aid received, minimum 2000 €; RURIS ban for the rest of the aid
  period, never less than 5 years.

Modelling choices:
* Ages and periods in whole months (`Nat`), money in cents, areas in square metres (1 ha = 10 000 m²).
* Art. 3 n.º 1 a): the three sub-items are read as alternatives (any one suffices); the text lists them without
  a connective.
* Art. 11 per-hectare premiums on fractional areas: `390 €/ha × m² / 10 000`, truncated to the cent (the text
  does not round). Monthly instalment = min(annual / 12, cap).
* Art. 11 n.º 7–8: the deductions are floored at 0 (a pension above the aid leaves no complement).
* Art. 17 n.º 4: whether a late declaration lifts the suspension is not said; we only encode that the month of
  January of a year without declaration onward is suspended within that year.
* External facts (prazo de garantia, minimum area of annex I, standard gross margins, environmental norms,
  approval of projects) are inputs.

Notes (not findings):
* Art. 13 n.º 2: since art. 12 b) requires age ≥ 55 at cessation, the 10-year cap never binds; payment ends at
  65 (`worker_tenYearCap_redundant`).
* Art. 14 n.º 3 tightens art. 4 n.º 1 b): the effective age window at application is [55 y, 64 y 4 m]
  (`applicationWindow`).
* Art. 6: the 1 ha ceiling bites only on holdings above 10 ha (`autoconsumo_oneHa_binds_iff`).
* Art. 19: the 2000 € floor governs whenever aid received is at most 20 000 € (to the cent, `sanction_floor_iff`).
* Art. 7 n.º 2 a) dates the spouse's age at cessation, art. 4 n.º 1 b) gives no date for the farmer (read as the
  application date).

Findings: none.
Left out: art. 9 n.º 2 (DRA visit, organisational) beyond its date; art. 14 n.º 1–2 (forms).
-/

namespace Law.Acts.Portaria_99_2001.P007
open Law

/-! ## Art. 3 — definitions -/

/-- Source: Portaria 99/2001 [anexo] art. 3 n.º 1 a) (vigor 1900-01-01). Adequate professional capacity:
qualification (i), recognised training course (ii) or ≥ 3 years farming in the 5 years before application (iii). -/
def capacidadeProfissional (degreeInAgri trainingCourse : Bool) (monthsFarmingInLast60 : Nat) : Bool :=
  degreeInAgri || trainingCourse || decide (36 ≤ monthsFarmingInLast60)

/-- Source: Portaria 99/2001 [anexo] art. 3 n.º 1 b) (vigor 1900-01-01). Residence in the area of the holding:
same or neighbouring municipality, or within 20 km (distance in metres). -/
def residenciaNaArea (sameConcelho neighbouringConcelho : Bool) (distanceMetres : Nat) : Bool :=
  sameConcelho || neighbouringConcelho || decide (distanceMetres ≤ 20000)

/-- Source: Portaria 99/2001 [anexo] art. 3 n.º 1 c) (vigor 1900-01-01). One UDE = 1200 € of standard gross margin. -/
def ude : Cents := 120000

/-- Source: Portaria 99/2001 [anexo] art. 3 n.º 1 d) (vigor 1900-01-01). Economic dimension = total standard gross
margin / 1200 € (exact predicate form: dimension ≥ k UDE). -/
def dimensaoAtLeast (margemBrutaPadrao : Cents) (k : Nat) : Bool := decide ((k : Int) * ude ≤ margemBrutaPadrao)

/-- Source: Portaria 99/2001 [anexo] art. 3 n.º 1 e) (vigor 1900-01-01). Dependent spouse: lives with and depends
on the farmer; never dependent if paid work, any pension, unemployment or analogous benefit, or other regular income. -/
def conjugeACargo (livesWith dependsEconomically paidActivity pension unemployment analogousBenefit
    otherRegularIncome : Bool) : Bool :=
  livesWith && dependsEconomically &&
    !(paidActivity || pension || unemployment || analogousBenefit || otherRegularIncome)

/-! ## Art. 4 — access of the transferring farmer -/

/-- Age 55 years in months. -/
def age55 : Nat := 55 * 12
/-- Age 65 years in months. -/
def age65 : Nat := 65 * 12

inductive Transfer | venda | arrendamento | doacao
  deriving DecidableEq, Repr

/-- Who takes over the holding (art. 4 n.º 1 g). -/
structure Taker where
  isSpouse : Bool
  meetsArt8 : Bool       -- agricultural transferee meeting art. 8
  commitsArt10 : Bool    -- non-agricultural user committing to art. 10
  deriving Repr

structure Farmer where
  ageMonths : Nat
  monthsActivity : Nat
  socialSecurityFarmer : Bool
  contributionsRegular : Bool
  monthsContributed : Nat
  guaranteeAt70 : Bool          -- contributions allow completing the prazo de garantia at 70
  invalidityPension : Bool      -- requested or receives invalidity pension from farming
  areaM2 : Nat
  areaM2_12mAgo : Nat
  inheritance : Bool
  inEmparcelamento : Bool
  wholeHoldingTransferred : Bool
  commitsArt5 : Bool
  deriving Repr

/-- Source: Portaria 99/2001 [anexo] art. 4 n.º 1 f) (vigor 1900-01-01). No area increase above 15 % in the
12 months before application, except by inheritance. -/
def areaIncreaseOk (now before : Nat) (inheritance : Bool) : Bool :=
  inheritance || decide (now * 100 ≤ before * 115)

/-- Source: Portaria 99/2001 [anexo] art. 4 n.º 1 g) (vigor 1900-01-01). Future use of the holding: a non-spouse
agricultural transferee meeting art. 8, or (outside emparcelamento perimeters) a non-spouse committing to art. 10. -/
def takerOk (inEmparcelamento : Bool) (t : Taker) : Bool :=
  !t.isSpouse && (t.meetsArt8 || (!inEmparcelamento && t.commitsArt10))

/-- Source: Portaria 99/2001 [anexo] art. 4 n.º 1 (vigor 1900-01-01). Access conditions a)–h);
`minAreaM2` is the annex I minimum (input). -/
def farmerEligible (minAreaM2 : Nat) (f : Farmer) (t : Taker) : Bool :=
  decide (120 ≤ f.monthsActivity) &&
  decide (age55 ≤ f.ageMonths) && decide (f.ageMonths < age65) &&
  f.socialSecurityFarmer && f.contributionsRegular && decide (60 ≤ f.monthsContributed) && f.guaranteeAt70 &&
  !f.invalidityPension &&
  decide (minAreaM2 ≤ f.areaM2) &&
  areaIncreaseOk f.areaM2 f.areaM2_12mAgo f.inheritance &&
  f.wholeHoldingTransferred && takerOk f.inEmparcelamento t &&
  f.commitsArt5

/-- Source: Portaria 99/2001 [anexo] art. 4 n.º 2 (vigor 1900-01-01). Tenant farmer: the rural lease must be
resolved and the owner either a) manages (meeting art. 8) or transfers to an art. 8 farmer, or b) (not in
emparcelamento perimeters, n.º 3) uses the land per art. 10 or transfers to someone who does. -/
def tenantExtraOk (leaseResolved ownerArt8Route ownerArt10Route inEmparcelamento : Bool) : Bool :=
  leaseResolved && (ownerArt8Route || (!inEmparcelamento && ownerArt10Route))

/-- Source: Portaria 99/2001 [anexo] art. 4 n.º 2 (vigor 1900-01-01). Order of preference: route a) before b). -/
def tenantRoute (ownerArt8Route ownerArt10Route inEmparcelamento : Bool) : Option Char :=
  if ownerArt8Route then some 'a'
  else if ownerArt10Route && !inEmparcelamento then some 'b' else none

/-- Source: Portaria 99/2001 [anexo] art. 4 n.º 4 (vigor 1900-01-01). With several transferees, each resulting
holding must reach the annex I minimum area. -/
def splitOk (minAreaM2 : Nat) (parts : List Nat) : Bool := parts.all (fun a => decide (minAreaM2 ≤ a))

/-- Source: Portaria 99/2001 [anexo] art. 14 n.º 3 (vigor 1900-01-01). Application at the latest 8 months before
the beneficiary turns 65. -/
def applicationInTime (ageMonthsAtApplication : Nat) : Bool := decide (ageMonthsAtApplication + 8 ≤ age65)

/-- Art. 14 n.º 3 tightens art. 4 n.º 1 b): the usable age window at application is [660, 772] months. -/
theorem applicationWindow (a : Nat) :
    (decide (age55 ≤ a) && decide (a < age65) && applicationInTime a) = true ↔ 660 ≤ a ∧ a ≤ 772 := by
  simp [applicationInTime, age55, age65]; omega

/-! ## Art. 5 — commitments of the farmer -/

/-- Local month arithmetic on dates (day clamped to month end). -/
def addMonths (t : Date) (k : Nat) : Date :=
  let idx := t.y * 12 + (t.m - 1) + k
  let y := idx / 12
  let m := idx % 12 + 1
  ⟨y, m, min t.d (Date.daysInMonth y m)⟩

/-- Source: Portaria 99/2001 [anexo] art. 5 n.º 2 (vigor 1900-01-01). Cessation must come after the aid contract
and within 6 months of approval; `extensionMonths` is the single extension of n.º 3 (0 if none). -/
def cessationInWindow (approval contract cessation : Date) (extensionMonths : Nat) : Bool :=
  decide (contract ≤ cessation) && decide (cessation ≤ addMonths approval (6 + extensionMonths))

/-- Source: Portaria 99/2001 [anexo] art. 5 n.º 3 (vigor 1900-01-01). The extension is granted once only and for
at most 6 months. -/
def extensionOk (extensionsGranted extensionMonths : Nat) : Bool :=
  decide (extensionsGranted ≤ 1) && decide (extensionMonths ≤ 6) &&
    (decide (extensionsGranted = 1) || decide (extensionMonths = 0))

/-- Source: Portaria 99/2001 [anexo] art. 5 n.º 1 a) (vigor 1900-01-01). Definitive cessation before turning 65
(ages in months). -/
def ceasesBy65 (ageMonthsAtCessation : Nat) : Bool := decide (ageMonthsAtCessation < age65)

/-- Source: Portaria 99/2001 [anexo] art. 5 n.º 1 c) (vigor 1900-01-01). Month (absolute index) by which the
old-age pension must be requested: 3 months before meeting its conditions (`condMonth`), unless the application is
approved in that period (or later), then in the month right after approval. -/
def pensionRequestDeadline (condMonth approvalMonth : Nat) : Nat :=
  if condMonth ≤ approvalMonth + 3 then approvalMonth + 1 else condMonth - 3

/-- Source: Portaria 99/2001 [anexo] art. 5 n.º 1 (vigor 1900-01-01). Commitments a)–d): cease by 65, no
invalidity pension request, pension request on time, January honour declarations each year. -/
def farmerCommitmentsKept (ageMonthsAtCessation : Nat) (requestedInvalidity : Bool)
    (condMonth approvalMonth pensionRequestMonth : Nat) (allJanuaryDeclarations : Bool) : Bool :=
  ceasesBy65 ageMonthsAtCessation && !requestedInvalidity &&
  decide (pensionRequestMonth ≤ pensionRequestDeadline condMonth approvalMonth) && allJanuaryDeclarations

/-! ## Art. 6 — self-consumption reserve -/

/-- Source: Portaria 99/2001 [anexo] art. 6 (vigor 1900-01-01). Outside emparcelamento perimeters, up to 10 % of
the agricultural area, max 1 ha, with irrigated/vineyard/orchard/olive land ≤ 0,25 ha in total (m²). -/
def autoconsumoOk (inEmparcelamento : Bool) (areaM2 reservedM2 reservedIntensiveM2 : Nat) : Bool :=
  if inEmparcelamento then decide (reservedM2 = 0)
  else decide (reservedM2 * 10 ≤ areaM2) && decide (reservedM2 ≤ 10000) &&
       decide (reservedIntensiveM2 ≤ reservedM2) && decide (reservedIntensiveM2 ≤ 2500)

/-- The 1 ha ceiling restricts the reserve beyond the 10 % rule exactly for holdings above 10 ha. -/
theorem autoconsumo_oneHa_binds_iff (areaM2 : Nat) :
    (∃ r, r * 10 ≤ areaM2 ∧ 10000 < r) ↔ 100010 ≤ areaM2 := by
  constructor
  · rintro ⟨r, h1, h2⟩; omega
  · intro h; exact ⟨10001, by omega, by omega⟩

/-! ## Art. 7 — joint aid with spouse -/

structure Spouse where
  ageMonthsAtCessation : Nat
  worksOnHolding : Bool
  ceasesSimultaneously : Bool
  socialSecuritySpouse : Bool
  contributionsRegular : Bool
  monthsContributed : Nat
  guaranteeAt70 : Bool
  invalidityPension : Bool
  halfTimeLast4Years : Bool
  commitsArt5 : Bool
  deriving Repr

/-- Source: Portaria 99/2001 [anexo] art. 7 n.º 1 (vigor 1900-01-01). Joint aid: farmer meets art. 4, spouse works
on the holding, both cease simultaneously and the spouse meets n.º 2 a)–e). -/
def jointEligible (farmerOk : Bool) (s : Spouse) : Bool :=
  farmerOk && s.worksOnHolding && s.ceasesSimultaneously &&
  decide (age55 ≤ s.ageMonthsAtCessation) && decide (s.ageMonthsAtCessation < age65) &&
  s.socialSecuritySpouse && s.contributionsRegular && decide (60 ≤ s.monthsContributed) && s.guaranteeAt70 &&
  !s.invalidityPension && s.halfTimeLast4Years && s.commitsArt5

/-! ## Art. 8–10 — transferees -/

/-- Source: Portaria 99/2001 [anexo] art. 8 n.º 1 b) (vigor 1900-01-01). Age under 50, unless the transferee owns
at least half of the land received, or > 50 % of the resulting holding lies in an emparcelamento perimeter and the
transfer serves the consolidation. -/
def cessionarioAgeOk (ageMonths : Nat) (ownsHalfLand : Bool) (emparcelamentoPctAbove50 servesEmparcelamento : Bool) :
    Bool :=
  decide (ageMonths < 50 * 12) || ownsHalfLand || (emparcelamentoPctAbove50 && servesEmparcelamento)

/-- Source: Portaria 99/2001 [anexo] art. 8 n.º 2 (vigor 1900-01-01). Agricultural transferee (n.º 1 a)–d)); for a
legal person, a) and b) are checked on the manager responsible for the holding. -/
def cessionarioAgricolaOk (capacity ageOk residence commitsArt9 : Bool) : Bool :=
  capacity && ageOk && residence && commitsArt9

/-- Source: Portaria 99/2001 [anexo] art. 9 n.º 1 c) (vigor 1900-01-01). If the new holding has under 8 UDE it must
reach 8 UDE within 2 years (24 months) of installation. -/
def udeCommitmentKept (marginAtInstall marginAt24 : Cents) (monthsToReach : Nat) : Bool :=
  dimensaoAtLeast marginAtInstall 8 || (dimensaoAtLeast marginAt24 8 && decide (monthsToReach ≤ 24))

/-- Source: Portaria 99/2001 [anexo] art. 9 n.º 2 (vigor 1900-01-01). The DRA control visit falls at the end of the
2-year period of n.º 1 c). -/
def visitDate (installation : Date) : Date := addMonths installation 24

/-- Source: Portaria 99/2001 [anexo] art. 9 n.º 1 (vigor 1900-01-01). Commitments: take over on the cessation date,
meet minimum environment/hygiene/welfare norms, the 8 UDE rule, and keep farming ≥ 10 years without loss of economic
dimension (a transfer to an art. 8-qualified person with RURIS manager approval, n.º 3, keeps the commitment). -/
def cessionarioCommitmentsKept (takeoverOnCessation minimumNorms udeOk : Bool) (yearsFarmed : Nat)
    (dimensionNeverDecreased transferredToQualifiedApproved : Bool) : Bool :=
  takeoverOnCessation && minimumNorms && udeOk && dimensionNeverDecreased &&
    (decide (10 ≤ yearsFarmed) || transferredToQualifiedApproved)

/-- Source: Portaria 99/2001 [anexo] art. 10 (vigor 1900-01-01). Non-agricultural transferee: use the land ≥ 10 years
for afforestation under an approved RURIS project, or for agro-ecological reserves. -/
def cessionarioNaoAgricolaOk (yearsCommitted : Nat) (afforestationApproved agroEcoReserve : Bool) : Bool :=
  decide (10 ≤ yearsCommitted) && (afforestationApproved || agroEcoReserve)

/-! ## Art. 11 — amount of the farmer's aid -/

inductive Case | semConjuge | comConjugeACargo | conjunta  -- conjunta = art. 7
  deriving DecidableEq, Repr

/-- Source: Portaria 99/2001 [anexo] art. 11 n.º 1 (vigor 1900-01-01). Annual base: 4500 € with dependent spouse,
3600 € without, 5700 € for the joint aid of art. 7. -/
def baseAnual : Case → Cents
  | .comConjugeACargo => 450000
  | .semConjuge => 360000
  | .conjunta => 570000

/-- Source: Portaria 99/2001 [anexo] art. 11 n.º 2 (vigor 1900-01-01). +1200 € once if the transferee is a young
farmer in first installation (Portaria 533-B/2000); n.º 3: for a 1st-degree relative only by sale or donation. -/
def majoracao (youngFirstInstallation firstDegreeRelative : Bool) (how : Transfer) : Cents :=
  if youngFirstInstallation && (!firstDegreeRelative || how != .arrendamento) then 120000 else 0

/-- Source: Portaria 99/2001 [anexo] art. 11 n.º 4 (vigor 1900-01-01). Complementary premium: 390 €/ha/year of
irrigated, vineyard, orchard or olive land and 96 €/ha/year of dry land (areas in m², truncated to the cent). -/
def premioComplementar (intensiveM2 dryM2 : Nat) : Cents :=
  ((39000 * intensiveM2 + 9600 * dryM2) / 10000 : Nat)

/-- Source: Portaria 99/2001 [anexo] art. 11 n.º 1 (vigor 1900-01-01). Annual aid = base + increase + premium. -/
def ajudaAnual (c : Case) (young rel : Bool) (how : Transfer) (intensiveM2 dryM2 : Nat) : Cents :=
  baseAnual c + majoracao young rel how + premioComplementar intensiveM2 dryM2

/-- Source: Portaria 99/2001 [anexo] art. 11 n.º 5 (vigor 1900-01-01). Monthly cap: 725 €, or 900 € for art. 7. -/
def capMensal : Case → Cents
  | .conjunta => 90000
  | _ => 72500

/-- Source: Portaria 99/2001 [anexo] art. 11 n.º 5 (vigor 1900-01-01). Monthly instalment = min(annual/12, cap). -/
def prestacaoMensal (c : Case) (young rel : Bool) (how : Transfer) (intensiveM2 dryM2 : Nat) : Cents :=
  min (ajudaAnual c young rel how intensiveM2 dryM2 / 12) (capMensal c)

/-- Source: Portaria 99/2001 [anexo] art. 11 n.º 6 (vigor 1900-01-01). Payment for at most 10 years (120 months). -/
def maxMonthsFarmer : Nat := 120

/-- Source: Portaria 99/2001 [anexo] art. 11 n.º 7 (vigor 1900-01-01). On the beneficiary's death the aid continues
to the spouse, minor 1st-degree descendants or other dependants, less any survivor's pension. -/
def ajudaSobrevivente (monthly survivorPensionMonthly : Cents) (hasEligibleSurvivor : Bool) : Cents :=
  if hasEligibleSurvivor then max 0 (monthly - survivorPensionMonthly) else 0

/-- Source: Portaria 99/2001 [anexo] art. 11 n.º 8 (vigor 1900-01-01). Once on an old-age pension the aid becomes a
complement equal to annual aid minus the annual pension (including the additional amount). -/
def complementoReforma (annualAid annualPension : Cents) : Cents := max 0 (annualAid - annualPension)

/-- Source: Portaria 99/2001 [anexo] art. 11 n.º 9 (vigor 1900-01-01). Share of a co-holder, in proportion to area
(only if all co-holders meet the access conditions). -/
def quotaCoTitular (allEligible : Bool) (total : Cents) (myM2 totalM2 : Nat) : Cents :=
  if allEligible && totalM2 ≠ 0 then total * myM2 / totalM2 else 0

/-- The monthly instalment never exceeds the cap. -/
theorem prestacao_le_cap (c : Case) (y r : Bool) (h : Transfer) (i d : Nat) :
    prestacaoMensal c y r h i d ≤ capMensal c := Int.min_le_right _ _

/-- Without complementary premium, the cap never binds (max 6900 €/year = 575 €/month < 725 €). -/
theorem cap_needs_premium (c : Case) (y r : Bool) (h : Transfer) :
    ajudaAnual c y r h 0 0 / 12 < capMensal c := by
  cases c <;> cases y <;> cases r <;> cases h <;> decide

/-- A 1st-degree relative taking over by lease never gets the 1200 € increase (art. 11 n.º 3). -/
theorem relative_lease_no_increase (y : Bool) : majoracao y true .arrendamento = 0 := by
  cases y <;> rfl

/-! ## Art. 12–13 — family members and workers -/

structure Worker where
  isSpouse : Bool
  worksOnHoldingAtCessation : Bool
  ageMonthsAtCessation : Nat
  halfTimeLast5Years : Bool
  fullTimeMonthsOnHoldingLast48 : Nat
  socialSecurityEmployee : Bool
  contributionsRegular : Bool
  monthsContributed : Nat
  guaranteeAt65 : Bool
  invalidityPension : Bool
  commitsArt5 : Bool
  deriving Repr

/-- Source: Portaria 99/2001 [anexo] art. 12 (vigor 1900-01-01). Family members (not the spouse) and workers:
conditions a)–g). -/
def workerEligible (w : Worker) : Bool :=
  !w.isSpouse && w.worksOnHoldingAtCessation &&
  decide (age55 ≤ w.ageMonthsAtCessation) && decide (w.ageMonthsAtCessation < age65) &&
  w.halfTimeLast5Years && decide (24 ≤ w.fullTimeMonthsOnHoldingLast48) &&
  w.socialSecurityEmployee && w.contributionsRegular && decide (60 ≤ w.monthsContributed) && w.guaranteeAt65 &&
  !w.invalidityPension && w.commitsArt5

/-- Source: Portaria 99/2001 [anexo] art. 13 n.º 1 (vigor 1900-01-01). Worker aid: 291 € per month. -/
def ajudaTrabalhadorMensal : Cents := 29100

/-- Source: Portaria 99/2001 [anexo] art. 13 n.º 2 (vigor 1900-01-01). Payment months: at most 10 years and until 65. -/
def workerPaymentMonths (ageMonthsAtCessation : Nat) : Nat := min 120 (age65 - ageMonthsAtCessation)

/-- Source: Portaria 99/2001 [anexo] art. 13 n.º 4 (vigor 1900-01-01). At most two beneficiaries per holding. -/
def workersPerHoldingOk (n : Nat) : Bool := decide (n ≤ 2)

/-- Art. 13 n.º 2: given art. 12 b), the 10-year cap is never the binding limit. -/
theorem worker_tenYearCap_redundant (a : Nat) (h : age55 ≤ a) : workerPaymentMonths a = age65 - a := by
  simp [workerPaymentMonths, age55, age65] at *; omega

/-! ## Art. 16–17 — contract and payment -/

/-- Source: Portaria 99/2001 [anexo] art. 16 (vigor 1900-01-01). Contract IFADAP–beneficiaries–transferee within
20 days of approval. -/
def contractDeadline (approval : Date) : Date := approval.addDays 20

/-- Source: Portaria 99/2001 [anexo] art. 17 n.º 2 (vigor 1900-01-01). Payment starts within two months of the
DRA's communication to IFADAP that the beneficiary has ceased. -/
def paymentStartDeadline (communication : Date) : Date := addMonths communication 2

/-- Source: Portaria 99/2001 [anexo] art. 17 n.º 3 (vigor 1900-01-01). Aid due from the month after the DRA's
confirmation of cessation (absolute month index). -/
def firstDueMonth (confirmationMonth : Nat) : Nat := confirmationMonth + 1

/-- Source: Portaria 99/2001 [anexo] art. 17 n.º 4 (vigor 1900-01-01). A month (`year`, `month` 1–12) is suspended
when the January declaration of art. 5 n.º 1 d) for that year was not presented. -/
def suspended (declaredInJanuary : Nat → Bool) (year _month : Nat) : Bool := !declaredInJanuary year

/-! ## Art. 19 — transferee sanctions -/

/-- Source: Portaria 99/2001 [anexo] art. 19 (vigor 1900-01-01). Indemnity to the State: 10 % of the aid received
by the beneficiary so far, minimum 2000 €. -/
def indemnizacaoCessionario (aidReceived : Cents) : Cents := max (aidReceived / 10) 200000

/-- Source: Portaria 99/2001 [anexo] art. 19 (vigor 1900-01-01). RURIS ban: the rest of the aid period of the
transferor, never less than 5 years (months). -/
def interdicaoMonths (remainingAidMonths : Nat) : Nat := max remainingAidMonths 60

/-- The 2000 € floor is the amount due exactly when aid received is at most 20 000 €. -/
theorem sanction_floor_iff (x : Cents) (hx : 0 ≤ x) : indemnizacaoCessionario x = 200000 ↔ x < 2000010 := by
  unfold indemnizacaoCessionario Cents at *; omega

end Law.Acts.Portaria_99_2001.P007
