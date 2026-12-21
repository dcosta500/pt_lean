import Law.Common

/-!
# DL 89/2008 (fuel specifications), batch 007: arts. 4, 5, 7, 11, 13, 14, 15, 16, 18

## Articles formalized
* art. 4: 30-day period to conform GPL-carburante labelling to amendments of NP EN 16942 (n.º 3); substitution
  of analytical methods only with DGEG authorisation and at least equal accuracy and precision (n.º 4).
* art. 5: 30-day labelling period (n.º 5); ethanol vapour-pressure derogation (n.ºs 6–7): ethanol present, ethanol
  a biofuel, despacho of the DGEG director-general, prior Commission authorisation, only 1 May–30 September;
  ban on leaded petrol from 1999-07-01 (n.º 10); potassium additive concentration window 8–20 mg/kg (n.º 11).
* art. 7: non-road gas oil follows the n.º 1 (anexo V) specification (n.º 3); 30-day labelling period (n.º 6 b));
  FAME ≤ 7 % in road diesel (n.º 8); sulphur condition for non-gas-oil liquid fuels in inland/recreational craft
  (n.º 9, anexo V limit as a parameter).
* art. 11: supply-crisis regime: when the DL specifications are disapplied (n.º 1 a) and b)), and the joint portaria
  of n.º 2 (Commission decision, petrol or gas oil only, at most six months).
* art. 13: quarterly reporting deadline (end of the following quarter, n.º 4); method substitution (n.º 2); duty to
  inform DGEG when requested (n.º 7); duty to grant access and sampling to identified staff of the inspection entity
  or of entities it contracted (n.ºs 8–9).
* art. 14 b): annual fuel-quality report due 31 August of the following year.
* art. 15: the in-force offences (alíneas a)–d), f)–h), l)) and the coima frames (1 000–3 700 € natural persons,
  2 000–44 500 € legal persons); n.º 2 attempt and negligence punishable (flags).
* art. 16 n.º 3: distribution of coima proceeds 60/25/5/10 %.
* art. 18 n.º 2: scope of the specific provisions allowed in the Autonomous Regions.

Triaged: none (every article carries at least one decidable rule).

## Modelling choices and readings
* Percentages are milli-percent (`Rate`, 1 % = 1000). Concentrations in mg/kg and pressures in Pa are `Nat`.
* "no prazo de 30 dias a contar da publicação": read as 30 consecutive calendar days counted from the day after
  publication (`Date.addDays pub 30`); the DL gives no counting rule.
* Art. 5 n.º 6 "de 1 de maio a 30 de setembro" is modelled as the months 5 to 9 inclusive.
* The derogated vapour-pressure ceiling of anexo VIII is a parameter (the annex values are not used here).
* Art. 13 n.º 4: quarters are 1–4; the report on quarter 4 is due 31 March of the following year.
* Art. 15 n.º 2 only says attempt and negligence are punishable; how the frame is reduced for them is left to the
  general regime and not modelled.

## Findings
* `crisis_gpl_no_spec`, `crisis_no_portaria_no_spec`, `crisis_no_offence_a`: depends on the reading.
  In a supply crisis, art. 11 n.º 1 says that «as especificações estabelecidas neste decreto-lei não
  têm aplicação, aplicando-se o disposto no número seguinte». N.º 2 only allows a portaria with less
  strict ones «para as gasolinas ou gasóleos», «por um período que não pode exceder seis meses».
  - n.º 1 sets aside every specification of the decree-law, for every fuel: GPL (art. 4) has none
    during the crisis, petrol and gas oil have none while no portaria is in force, and the offence
    of art. 15 n.º 1 a), which is the breach of arts. 4 to 9, cannot be committed in those cases;
  - n.º 1 sets them aside only to the extent that the portaria of n.º 2 replaces them: without a
    portaria, and always for GPL, the specifications of the decree-law remain. No defect.

## Notes (not findings)
* Art. 16 n.º 1 preserves "competências atribuídas à DGEG nos n.os 1, 2, 3, 4, 6, 7, 8 e 9 do artigo 13.º", but
  n.ºs 3, 4, 6, 8 and 9 of art. 13 give competences to the inspection entity, not to DGEG. Harmless for the rule.
* Art. 16 n.º 2 makes the inspection entity also the instructing entity, so under n.º 3 it receives 25 % + 5 % = 30 %
  (`share_inspector_total`). The four shares sum to 100 % (`shares_sum`).
* Art. 15 n.º 1 l) (FAME ≤ 7 %, art. 7 n.º 8) may overlap a) if art. 7 n.º 8 is a "specification" of art. 7; both
  carry the same frame, so the overlap changes nothing.
* Art. 11 n.º 1 b) requires demonstration to the energy member only, while n.º 2 needs a joint portaria of the
  environment and energy members.

## Left out
None: no article was triaged.
-/

namespace Law.Acts.DL_89_2008.P007

open Law

/-! ## Labelling deadlines (arts. 4 n.º 3, 5 n.º 5, 7 n.º 6 b)) -/

/-- Source: DL 89/2008 [decreto] art. 4 n.º 3 (vigor 2026-10-01). Days to conform labelling to an amendment of
NP EN 16942 or its National Annex. -/
def labellingConformDays : Nat := 30

/-- Source: DL 89/2008 [decreto] art. 4 n.º 3 (vigor 2026-10-01). Last day for a supplier to conform GPL-carburante
labelling, counted from the publication of the amendment of the standard. -/
def gplLabellingDeadline (pub : Date) : Date := pub.addDays labellingConformDays

/-- Source: DL 89/2008 [decreto] art. 5 n.º 5 (vigor 2026-10-01). Last day to conform petrol labelling after an
amendment of NP EN 16942 / National Annex (same 30-day period). -/
def petrolLabellingDeadline (pub : Date) : Date := pub.addDays labellingConformDays

/-- Source: DL 89/2008 [decreto] art. 7 n.º 6 b) (vigor 2026-10-01). Last day to conform gas-oil labelling after an
amendment of NP EN 16942 / National Annex (same 30-day period). -/
def gasOilLabellingDeadline (pub : Date) : Date := pub.addDays labellingConformDays

/-- Labelling is compliant at date `t` if it follows the amended standard, or if the 30-day conformity period from
the amendment's publication has not ended yet (then the previous version is tolerated). -/
def labellingCompliant (pub t : Date) (followsAmended followsPrevious : Bool) : Bool :=
  followsAmended || (followsPrevious && decide (t ≤ pub.addDays labellingConformDays))

/-! ## Analytical methods (arts. 4 n.º 4, 13 n.º 2) -/

/-- Source: DL 89/2008 [decreto] art. 4 n.º 4 (vigor 2026-10-01). Another analytical method may be used only if DGEG
authorises it and it is shown to offer at least the same accuracy and precision as the replaced method. -/
def altMethodAllowed (dgegAuthorised accuracyAtLeast precisionAtLeast : Bool) : Bool :=
  dgegAuthorised && accuracyAtLeast && precisionAtLeast

/-- Source: DL 89/2008 [decreto] art. 13 n.º 2 (vigor 2026-10-01). Same substitution rule for the quality-control
analyses of petrol (anexo III) and gas oil (anexo V). -/
def altMethodAllowedQC (dgegAuthorised accuracyAtLeast precisionAtLeast : Bool) : Bool :=
  altMethodAllowed dgegAuthorised accuracyAtLeast precisionAtLeast

/-! ## Petrol (art. 5) -/

/-- Source: DL 89/2008 [decreto] art. 5 n.º 6 (vigor 2026-10-01). Base maximum vapour pressure that may be derogated,
in Pa (60 kPa). -/
def baseMaxVapourPressurePa : Nat := 60000

/-- Source: DL 89/2008 [decreto] art. 5 n.º 6 (vigor 2026-10-01). The derogation period, 1 May to 30 September. -/
def inDerogationPeriod (t : Date) : Bool := 5 ≤ t.m && t.m ≤ 9

/-- Source: DL 89/2008 [decreto] art. 5 n.º 6 (vigor 2026-10-01); art. 5 n.º 7. Conditions for the vapour-pressure
derogation: petrol with ethanol, the ethanol a biofuel, despacho of the DGEG director-general, preceded by
authorisation of the European Commission. -/
def derogationGranted (containsEthanol ethanolIsBiofuel despacho commissionAuthorised : Bool) : Bool :=
  containsEthanol && ethanolIsBiofuel && despacho && commissionAuthorised

/-- Source: DL 89/2008 [decreto] art. 5 n.º 7 (vigor 2026-10-01). Maximum vapour pressure (Pa) applicable on date
`t`: the anexo VIII ceiling (parameter) only when the derogation is granted and `t` is in 1 May–30 September. -/
def maxVapourPressurePa (anexoVIIICeiling : Nat) (granted : Bool) (t : Date) : Nat :=
  if granted && inDerogationPeriod t then anexoVIIICeiling else baseMaxVapourPressurePa

/-- Source: DL 89/2008 [decreto] art. 5 n.º 10 (vigor 2026-10-01). Date from which marketing leaded petrol is
prohibited. -/
def leadedBanFrom : Date := ⟨1999, 7, 1⟩

/-- Source: DL 89/2008 [decreto] art. 5 n.º 10 (vigor 2026-10-01). Whether marketing leaded petrol is lawful on `t`
(the lead-substitute additive in packaging, added by the user, is not leaded petrol). -/
def leadedPetrolMarketingLawful (t : Date) : Bool := decide (t < leadedBanFrom)

/-- Source: DL 89/2008 [decreto] art. 5 n.º 11 (vigor 2026-10-01). The lead-substitute additive must be
potassium-based and its packaging dose must give a concentration between 8 and 20 mg/kg (ASTM D 3605). -/
def additiveDoseOk (potassiumBased : Bool) (concMgPerKg : Nat) : Bool :=
  potassiumBased && 8 ≤ concMgPerKg && concMgPerKg ≤ 20

/-! ## Gas oil (art. 7) -/

inductive GasOilUse
  | road
  | nonRoadMachinery   -- incl. inland waterway vessels, agricultural and forestry tractors, recreational craft
  | colouredMarked     -- coloured and marked gas oil for the uses of CIEC art. 93 n.º 3
  deriving DecidableEq, Repr

inductive SpecSource | anexoV deriving DecidableEq, Repr

/-- Source: DL 89/2008 [decreto] art. 7 n.º 3 (vigor 2026-10-01). Non-road and coloured/marked gas oil follow the
specification of n.º 1 (anexo V), as road diesel does. -/
def gasOilSpec : GasOilUse → SpecSource
  | .road => .anexoV
  | .nonRoadMachinery => .anexoV
  | .colouredMarked => .anexoV

/-- Source: DL 89/2008 [decreto] art. 7 n.º 8 (vigor 2026-10-01). Maximum FAME content of road diesel, milli-percent
(7 %). -/
def maxFameRoadDiesel : Rate := 7000

/-- Source: DL 89/2008 [decreto] art. 7 n.º 8 (vigor 2026-10-01). Road diesel placed on the market meets the FAME
ceiling. -/
def fameOk (fame : Rate) : Bool := decide (fame ≤ maxFameRoadDiesel)

/-- Source: DL 89/2008 [decreto] art. 7 n.º 9 (vigor 2026-10-01). A liquid fuel other than gas oil may be used in
inland waterway or recreational craft only if its sulphur content does not exceed the anexo V limit (parameter). -/
def nonGasOilCraftUseAllowed (isGasOil : Bool) (sulphurMgPerKg anexoVLimit : Nat) : Bool :=
  isGasOil || decide (sulphurMgPerKg ≤ anexoVLimit)

/-! ## Supply crisis (art. 11) -/

inductive Fuel | gpl | gplCarburante | petrol | gasOil
  deriving DecidableEq, Repr

structure CrisisState where
  /-- exceptional fact causing a sudden market change hindering supply of crude or products -/
  crisis : Bool
  /-- n.º 1 a): the change seriously hinders refineries in respecting the specifications -/
  seriousForRefineries : Bool
  /-- n.º 1 b): impossibility duly demonstrated to the energy member of Government -/
  demonstrated : Bool
  /-- a joint portaria under n.º 2 is in force -/
  portariaInForce : Bool
  deriving DecidableEq, Repr

/-- Source: DL 89/2008 [decreto] art. 11 n.º 1 (vigor 1900-01-01). The DL specifications are disapplied when the
crisis exists and both a) and b) hold. -/
def dlSpecsDisapplied (s : CrisisState) : Bool := s.crisis && s.seriousForRefineries && s.demonstrated

/-- Source: DL 89/2008 [decreto] art. 11 n.º 2 (vigor 1900-01-01). Maximum duration of a crisis portaria, in months. -/
def crisisPortariaMaxMonths : Nat := 6

/-- Source: DL 89/2008 [decreto] art. 11 n.º 2 (vigor 1900-01-01). A crisis portaria is lawful if there is a supply
crisis, the Commission decided favourably, it covers only petrol or gas oil, and it lasts at most six months. -/
def crisisPortariaLawful (crisis commissionFavourable : Bool) (f : Fuel) (months : Nat) : Bool :=
  crisis && commissionFavourable && (f == .petrol || f == .gasOil) && decide (months ≤ crisisPortariaMaxMonths)

inductive Regime | dl | portaria | none
  deriving DecidableEq, Repr

/-- Source: DL 89/2008 [decreto] art. 11 n.ºs 1–2 (vigor 1900-01-01). Which specification applies to fuel `f`,
literal reading: once n.º 1 holds the DL specs are out; only petrol/gas oil can get a portaria. -/
def applicableRegime (s : CrisisState) (f : Fuel) : Regime :=
  if !dlSpecsDisapplied s then .dl
  else if s.portariaInForce && (f == .petrol || f == .gasOil) then .portaria
  else .none

/-- Finding that depends on the reading: if art. 11 n.º 1 sets aside every specification, in a
qualifying crisis GPL has none at all, portaria or not. No defect if it does so only to the extent
that the portaria of n.º 2 replaces them. -/
theorem crisis_gpl_no_spec (s : CrisisState) (h : dlSpecsDisapplied s = true) (f : Fuel)
    (hf : f = .gpl ∨ f = .gplCarburante) : applicableRegime s f = .none := by
  rcases hf with rfl | rfl <;> simp [applicableRegime, h]

/-- Under that same reading petrol and gas oil have no specification while no portaria is in
force. -/
theorem crisis_no_portaria_no_spec (s : CrisisState) (h : dlSpecsDisapplied s = true)
    (hp : s.portariaInForce = false) (f : Fuel) : applicableRegime s f = .none := by
  simp [applicableRegime, h, hp]

/-- No portaria for GPL can ever be lawful. -/
theorem portaria_never_gpl (c k : Bool) (m : Nat) :
    crisisPortariaLawful c k .gpl m = false ∧ crisisPortariaLawful c k .gplCarburante m = false := by
  simp [crisisPortariaLawful]

/-! ## Quality control (arts. 13, 14) -/

/-- Source: DL 89/2008 [decreto] art. 13 n.º 4 (vigor 2026-10-01). Deadline for the inspection entity's report to
DGEG on quarter `q` (1–4) of year `y`: the end of the following quarter. -/
def quarterReportDeadline (y q : Nat) : Date :=
  if q < 4 then ⟨y, 3 * (q + 1), Date.daysInMonth y (3 * (q + 1))⟩ else ⟨y + 1, 3, 31⟩

/-- Last day of quarter `q` of year `y`. -/
def quarterEnd (y q : Nat) : Date := ⟨y, 3 * q, Date.daysInMonth y (3 * q)⟩

/-- The reporting lag runs from 90 to 92 days after the quarter closes (90 only for Q4 before a common year). -/
theorem quarter_lag_bounds (y q : Nat) (hq : 1 ≤ q ∧ q ≤ 4) :
    90 ≤ (quarterReportDeadline y q).toDays - (quarterEnd y q).toDays ∧
    (quarterReportDeadline y q).toDays - (quarterEnd y q).toDays ≤ 92 := by
  have : q = 1 ∨ q = 2 ∨ q = 3 ∨ q = 4 := by omega
  rcases this with rfl | rfl | rfl | rfl <;>
    simp [quarterReportDeadline, quarterEnd, Date.toDays, Date.daysInMonth] <;> (try split) <;> omega

/-- Source: DL 89/2008 [decreto] art. 13 n.º 7 (vigor 2026-10-01). Operators marketing petrol or gas oil breach the
information duty if DGEG requested the information and it was refused or delayed. -/
def infoDutyBreached (marketsPetrolOrGasOil requested refusedOrDelayed : Bool) : Bool :=
  marketsPetrolOrGasOil && requested && refusedOrDelayed

/-- Source: DL 89/2008 [decreto] art. 13 n.ºs 8–9 (vigor 2026-10-01). The operator of an installation under quality
control must grant access and allow sampling to duly identified staff of the inspection entity or of an entity it
contracted for sampling. -/
def mustGrantAccess (underQualityControl identified ofInspector ofContractedEntity : Bool) : Bool :=
  underQualityControl && identified && (ofInspector || ofContractedEntity)

/-- Source: DL 89/2008 [decreto] art. 14 b) (vigor 2018-01-01). Deadline for sending to the Commission the report on
national fuel-quality data for calendar year `y`. -/
def annualQualityReportDeadline (y : Nat) : Date := ⟨y + 1, 8, 31⟩

/-! ## Contra-ordenações (arts. 15, 16) -/

inductive Offence
  | a_offSpec          -- arts. 4–9 specifications
  | b_labelling        -- art. 4 n.º 3, art. 5 n.º 5, art. 7 n.º 6 b)
  | c_information      -- art. 5 n.ºs 8–9, art. 7 n.º 6 a) and n.º 7
  | d_art8n2
  | f_art10A
  | g_infoRequest      -- art. 13 n.º 7
  | h_access           -- art. 13 n.ºs 8–9
  | l_fame             -- art. 7 n.º 8
  deriving DecidableEq, Repr

inductive Person | natural | legal deriving DecidableEq, Repr

structure Frame where
  min : Cents
  max : Cents
  deriving DecidableEq, Repr

/-- Source: DL 89/2008 [decreto] art. 15 n.º 1 (vigor 2026-10-01). Coima frame for every in-force offence:
1 000–3 700 € (natural persons), 2 000–44 500 € (legal persons). -/
def coimaFrame : Offence → Person → Frame
  | _, .natural => ⟨100000, 370000⟩
  | _, .legal => ⟨200000, 4450000⟩

inductive Culpability | intentional | negligent | attempt deriving DecidableEq, Repr

/-- Source: DL 89/2008 [decreto] art. 15 n.º 2 (vigor 2026-10-01). Attempt and negligence are punishable. -/
def punishable : Culpability → Bool
  | .intentional => true
  | .negligent => true
  | .attempt => true

/-- Art. 15 n.º 1 a) applies only when some specification regime governs the fuel. -/
def offenceA_possible (s : CrisisState) (f : Fuel) : Bool := applicableRegime s f != .none

/-- Under that same reading, in a qualifying crisis off-spec GPL cannot be the offence of art. 15
n.º 1 a). -/
theorem crisis_no_offence_a (s : CrisisState) (h : dlSpecsDisapplied s = true) :
    offenceA_possible s .gpl = false := by
  simp [offenceA_possible, crisis_gpl_no_spec s h .gpl (Or.inl rfl)]

/-- Both frames are non-empty and overlap on [2 000 €, 3 700 €]. -/
theorem frames_overlap (o : Offence) :
    (coimaFrame o .legal).min ≤ (coimaFrame o .natural).max ∧
    (coimaFrame o .natural).min < (coimaFrame o .legal).min ∧
    (coimaFrame o .natural).max < (coimaFrame o .legal).max := by
  cases o <;> decide

/-- Source: DL 89/2008 [decreto] art. 16 n.º 3 (vigor 2026-10-01). Shares (milli-percent) of coima proceeds:
State 60 %, instructing entity 25 %, inspection entity 5 %, DGEG 10 %. -/
def shareState : Rate := 60000
/-- Source: DL 89/2008 [decreto] art. 16 n.º 3 b) (vigor 2026-10-01). Instructing entity's share. -/
def shareInstructor : Rate := 25000
/-- Source: DL 89/2008 [decreto] art. 16 n.º 3 c) (vigor 2026-10-01). Inspection entity's share. -/
def shareInspector : Rate := 5000
/-- Source: DL 89/2008 [decreto] art. 16 n.º 3 d) (vigor 2026-10-01). DGEG's share. -/
def shareDGEG : Rate := 10000

theorem shares_sum : shareState + shareInstructor + shareInspector + shareDGEG = 100000 := by decide

/-- Source: DL 89/2008 [decreto] art. 16 n.º 2 (vigor 2026-10-01). The inspection entity is also the instructing
entity, so it receives both shares (in 10⁻⁵ cent). -/
def inspectorTotal (coima : Cents) : Int := scaled coima (shareInstructor + shareInspector)

theorem share_inspector_total (c : Cents) : inspectorTotal c = scaled c 30000 := by
  simp [inspectorTotal, shareInstructor, shareInspector]

/-! ## Autonomous Regions (art. 18) -/

inductive Region | continent | azores | madeira deriving DecidableEq, Repr

/-- Source: DL 89/2008 [decreto] art. 18 n.º 2 (vigor 2011-01-01). Specific provisions (to be communicated to the
Commission) may cover only the release for consumption of petrol and road/non-road gas oil with at most 10 mg/kg
sulphur in the Azores and Madeira. -/
def specificRegionalProvisionAllowed (r : Region) (petrolOrGasOil : Bool) (sulphurMgPerKg : Nat)
    (communicated : Bool) : Bool :=
  (r == .azores || r == .madeira) && petrolOrGasOil && decide (sulphurMgPerKg ≤ 10) && communicated

end Law.Acts.DL_89_2008.P007
