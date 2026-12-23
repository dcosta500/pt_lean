import Law.Common
import Law.Coimas.Frames
import Law.Prazos.Counting

/-!
# DL 281/2000 — sulphur content of liquid fuels (heavy fuel oil, gasoil, marine fuels), batch 007

Text: DB consolidated version (vigor shown per definition).

## Articles formalized
* [decreto] art. 2 (definitions: gasoil by NC code or ASTM D86 distillation, heavy fuel oil b i–iii with the
  n.º 2 exclusion, n.º 3 exclusions from gasoil, marine fuel categories e/f/g, passenger ship > 12 passengers,
  placing on the market without export in cargo tanks);
* art. 3 (heavy fuel oil ≤ 1 %, exemptions n.º 4 a–c with 1700 mg/Nm³, licence n.º 5);
* art. 3-A (marine fuels ≤ 3,50 % in national territory, closed-system abatement exception);
* art. 4 (gasoil ≤ 0,10 %);
* art. 4-A (limits at sea: 3,50 % / 0,50 % from 2020-01-01, passenger ships on regular EU service 1,50 % until
  2020, SECA 0,10 %, SECA designations effective 12 months after entry into force; n.º 10 d–f retention periods;
  n.º 11 prior notification; n.º 17 market ceiling for marine diesel oil);
* art. 4-B (ships in port ≤ 0,10 % with the < 2 h and shore-power exceptions; market ceiling for marine gasoil);
* art. 4-E (trials of emission-abatement methods: cumulative conditions a–g);
* art. 5 (supply-crisis derogation: ≤ 6 months, Commission approval, environment minister opinion);
* art. 7 (annual deadlines: data to DGEG by end of March, reports to the Commission by 30 June);
* art. 10 (coima frames for legal and natural persons; negligence via RGCO art. 17 n.º 4 from `Law.Coimas.Frames`);
* art. 11 (distribution of coima proceeds, mainland and autonomous regions).

## Modelling choices and readings
* Sulphur content and distillation volumes are `Rate` (milli-percent: 1 % = 1000). Emissions in mg/Nm³ (`Nat`,
  at 3 % O₂, dry). Money in `Cents`/`Nat` cents. Periods "meses" via `addMonths` (day not clamped; key order).
* Qualitative facts (NC codes, ISO 8217 category, crisis, licences, approvals, "sistemas adequados") are inputs.
* Art. 2 g) "viscosidade ou densidade" in the DMB/DMC intervals is modelled by the ISO category itself.
* Art. 4-A n.º 4 "no prazo de 12 meses após a data de entrada em vigor dessa designação": read as the 0,10 %
  limit applying from 12 months after the designation enters into force.
* Art. 4-A n.º 10 d): sample kept until the fuel is largely consumed and in any case ≥ 12 months.
* Art. 7 n.º 2 c): the 30 June deadline is for the reports on the previous calendar year (n.º 2 b).
* A notice of some months before an act is counted back from the act (`Law.Prazos.mesesAntes`): the
  last day is the corresponding one, or the end of a shorter month.

## Findings
* `crisis_strict_marine_never`, `crisis_literal_marine_unbounded`, `crisis_readings_differ`: depends
  on the reading. Art. 5 n.º 1 says that the limits of arts. 3, 3-A, 4, 4-A and 4-B «podem não ter
  aplicação em situações de crise de abastecimento»; arts. 3-A, 4-A and 4-B are on marine fuels.
  N.º 2 has a portaria fix the limit «para os fuelóleos pesados e gasóleos» and a duration of at
  most six months, and n.º 3 asks for the approval of the Commission.
  - n.º 2 is the only mechanism and leaves marine fuels out: the marine-fuel part of n.º 1 never
    operates (`crisis_strict_marine_never`);
  - n.º 1 stands alone for marine fuels: the derogation has no ceiling, no maximum duration and no
    approval (`crisis_literal_marine_unbounded`);
  - n.os 2 and 3 also apply to marine fuels, for the same reasons: n.º 2 is for the case «previsto
    no número anterior», and n.º 3 speaks of «o combustível em causa». Art. 10 n.º 1 a) i) supports
    this reading without deciding it: it punishes placing on the market «fuelóleos, gasóleos e
    combustíveis navais» above the limits of the act «ou na portaria a que se refere o n.º 2 do
    artigo 5.º». No defect. No theorem encodes this reading.

## Notes (not findings)
* Art. 4-A has paragraphs 6, 7 and 8 twice: the second run (passenger ships ≤ 1,5 % without time limit, IPTM,
  log as condition of port entry) is the pre-2014 text left in the consolidation (DB artefact); it would conflict
  with n.º 1 b) after 2020. Only the first run is encoded.
* Art. 2 defines "Óleo diesel naval" twice: e) DMB only, g) DMB and DMC. They differ exactly on DMC
  (`marine_diesel_defs_differ`), which changes the scope of the 1,5 % market ceiling of art. 4-A n.º 17. Likely
  residue of the earlier text; DMC fuel stays bound by the general marine limits either way.
* Art. 2 b) ii) and iii) do not exclude marine fuels (only b) i) does), so a marine residual fuel can also be
  "fuelóleo pesado" (`marine_residual_also_hfo`), meeting both art. 3 (1 %) and art. 3-A (3,50 %); resolved by
  speciality of art. 3-A. Art. 2 b) ii) excludes "gasóleo, tal como definido nas alíneas c) e d)" while n.º 2
  says "c) e f)"; harmless.
* Every sea limit of art. 4-A n.ºs 1–3 is within the 3,50 % of art. 3-A (`seaLimit_le_3A`).
* Art. 3 n.º 4 a) fallback (1700 mg/Nm³) equals the b) threshold. Art. 3 fixes no sulphur cap for exempt
  licensed use: the licence sets it (`exempt_licensed_any_sulphur`).
* Art. 10 n.º 2 gives natural persons one frame (1000–3740,98 €) for all offences; its maximum equals the RGCO
  default maximum, and the legal-person maxima stay under the RGCO 44 891,81 € (`frames_within_rgco`).
  Art. 10 n.º 1 c) cites art. 4-C n.º 5 (not in batch) as an input only. Art. 4-B n.º 2 still names the IPTM.
* Art. 11 n.ºs 2 and 3 each sum to 100 % (`proceeds_sum_100`); regional Estado + região = mainland Estado share.
* Art. 7: DGEG receives the data 91 days before its own deadline (`data_report_gap`).
## Left out
* Art. 13 (transitional, triaged superseded); art. 4-A n.ºs 5–9, 12–16 and 4-B n.º 2 (competence,
  procedure); art. 2 h–n, s, t beyond the encoded definitions.
-/

namespace Law.Acts.DL_281_2000.P007
open Law
open Law.Prazos (mesesAntes)

/-- Months after a date (day kept, not clamped to the month length). -/
def addMonths (t : Date) (k : Nat) : Date :=
  let m0 := t.m - 1 + k
  ⟨t.y + m0 / 12, m0 % 12 + 1, t.d⟩

/-! ## Art. 2 — definitions -/

/-- A liquid petroleum product, as seen by art. 2 n.º 1 b), c), d) and n.ºs 2–3. -/
structure Product where
  petroleumLiquid : Bool
  /-- d): intended for or used on board a ship / inland or recreational craft. -/
  marine : Bool
  /-- c) i): NC 27101925, 27101929, 27101947, 27101948, 27102017 or 27102019. -/
  ncGasoil : Bool
  /-- b) i): NC 27101951 to 27101968, 27102031, 27102035, 27102039. -/
  ncHfo : Bool
  /-- b) ii): falls in the category of heavy oils intended for use as fuel. -/
  heavyOilCategory : Bool
  /-- ASTM D86 distillation can be determined (b iii). -/
  distillable : Bool
  /-- % volume (incl. losses) distilled at 250 ºC, milli-percent. -/
  vol250 : Rate
  /-- % volume (incl. losses) distilled at 350 ºC, milli-percent. -/
  vol350 : Rate
  /-- n.º 3 a): diesel-engine fuel under DL 89/2008 art. 2 g). -/
  dieselMotorFuel : Bool
  /-- n.º 3 b): fuel for non-road mobile machinery and agricultural tractors. -/
  nonRoad : Bool

/-- Source: DL 281/2000 [decreto] art. 2 n.º 1 c) (vigor 2021-12-04). Gasoil: non-marine petroleum liquid by NC code or
<65 % at 250 ºC and ≥85 % at 350 ºC (ASTM D86), before the n.º 3 exclusions. -/
def gasoilC (p : Product) : Bool :=
  p.petroleumLiquid && !p.marine &&
    (p.ncGasoil || (p.distillable && decide (p.vol250 < 65000) && decide (85000 ≤ p.vol350)))

/-- Source: DL 281/2000 [decreto] art. 2 n.º 3 (vigor 2021-12-04). Gasoil after excluding diesel-engine fuel and
non-road / tractor fuel. -/
def isGasoil (p : Product) : Bool := gasoilC p && !p.dieselMotorFuel && !p.nonRoad

/-- Source: DL 281/2000 [decreto] art. 2 n.º 1 b) (vigor 2021-12-04). Heavy fuel oil: i) non-marine by NC code;
ii) heavy-oil category with <65 % at 250 ºC; iii) distillation not determinable; minus gasoil (n.º 2). -/
def isHfo (p : Product) : Bool :=
  p.petroleumLiquid && !gasoilC p &&
    ((!p.marine && p.ncHfo) ||
     (p.heavyOilCategory && p.distillable && decide (p.vol250 < 65000)) ||
     !p.distillable)

/-- ISO 8217 table I categories (other residual grades lumped). -/
inductive IsoCat | DMX | DMA | DMZ | DMB | DMC | residual
  deriving DecidableEq, Repr

/-- Source: DL 281/2000 [decreto] art. 2 n.º 1 e) (vigor 2021-12-04). Marine diesel oil: DMB. -/
def marineDieselE (c : IsoCat) : Bool := c == .DMB

/-- Source: DL 281/2000 [decreto] art. 2 n.º 1 g) (vigor 2021-12-04). Marine diesel oil: DMB or DMC intervals. -/
def marineDieselG (c : IsoCat) : Bool := c == .DMB || c == .DMC

/-- Source: DL 281/2000 [decreto] art. 2 n.º 1 f) (vigor 2021-12-04). Marine gasoil: DMX, DMA, DMZ. -/
def marineGasoil (c : IsoCat) : Bool := c == .DMX || c == .DMA || c == .DMZ

/-- The two definitions of "óleo diesel naval" part exactly on DMC. -/
theorem marine_diesel_defs_differ (c : IsoCat) :
    marineDieselE c ≠ marineDieselG c ↔ c = .DMC := by
  cases c <;> decide

/-- A marine residual fuel whose distillation cannot be determined is also heavy fuel oil (b iii). -/
theorem marine_residual_also_hfo (p : Product) (h1 : p.petroleumLiquid = true) (h2 : p.marine = true)
    (h3 : p.distillable = false) : isHfo p = true := by
  simp [isHfo, gasoilC, h1, h2, h3]

/-- Gasoil and heavy fuel oil never overlap (n.º 2). -/
theorem gasoil_not_hfo (p : Product) : ¬ (isGasoil p = true ∧ isHfo p = true) := by
  simp only [isGasoil, isHfo, Bool.and_eq_true, Bool.not_eq_true']
  intro ⟨⟨⟨h, _⟩, _⟩, ⟨_, h'⟩, _⟩
  simp_all

/-- Source: DL 281/2000 [decreto] art. 2 n.º 1 l) (vigor 2021-12-04). Passenger ship: more than 12 passengers,
not counting master, crew and others employed on board, nor children under one year. -/
def isPassengerShip (personsOnBoard crewAndEmployed infantsUnder1 : Nat) : Bool :=
  decide (12 < personsOnBoard - crewAndEmployed - infantsUnder1)

/-- Source: DL 281/2000 [decreto] art. 2 n.º 1 q) (vigor 2021-12-04). Placing on the market: supply to third parties
under national jurisdiction for combustion on board, except for export in ships' cargo tanks. -/
def placingOnMarket (suppliedToThirdParty forOnboardCombustion exportInCargoTanks : Bool) : Bool :=
  suppliedToThirdParty && forOnboardCombustion && !exportInCargoTanks

/-! ## Art. 3 — heavy fuel oil -/

/-- Source: DL 281/2000 [decreto] art. 3 n.º 1 (vigor 2014-11-08). 1 % by mass. -/
def hfoLimit : Rate := 1000

/-- Monthly SO₂ threshold of art. 3 n.º 4 a)–c), mg/Nm³ at 3 % O₂, dry.
Source: DL 281/2000 [decreto] art. 3 n.º 4 (vigor 2014-11-08). -/
def so2Threshold : Nat := 1700

structure HfoUse where
  sulphur : Rate
  /-- a): combustion plant > 50 MWt under DL 127/2013 chapter III. -/
  isLcp50 : Bool
  /-- a): the annex V SO₂ limits of DL 127/2013 apply to it. -/
  lcpElvApply : Bool
  meetsLcpElv : Bool
  /-- monthly average SO₂ of the installation. -/
  monthlySO2 : Nat
  /-- c): combustion in a refinery. -/
  inRefinery : Bool
  /-- c): global monthly average of the refinery (excluding a) plants, gas turbines and gas engines). -/
  refineryBubbleSO2 : Nat
  /-- n.º 5: DGEG licence with prior favourable APA opinion. -/
  licensed : Bool

/-- Source: DL 281/2000 [decreto] art. 3 n.º 4 (vigor 2014-11-08). Exemptions a), b), c). -/
def hfoExempt (u : HfoUse) : Bool :=
  (u.isLcp50 && (if u.lcpElvApply then u.meetsLcpElv else decide (u.monthlySO2 ≤ so2Threshold))) ||
  (!u.isLcp50 && decide (u.monthlySO2 ≤ so2Threshold)) ||
  (u.inRefinery && decide (u.refineryBubbleSO2 ≤ so2Threshold))

/-- Source: DL 281/2000 [decreto] art. 3 n.ºs 1, 4, 5 (vigor 2014-11-08). Lawful use: ≤ 1 %, or exempt and licensed. -/
def hfoUseLawful (u : HfoUse) : Bool :=
  decide (u.sulphur ≤ hfoLimit) || (hfoExempt u && u.licensed)

theorem exempt_licensed_any_sulphur (u : HfoUse) (h : hfoExempt u = true) (l : u.licensed = true) :
    hfoUseLawful u = true := by simp [hfoUseLawful, h, l]

theorem exemption_needs_licence (u : HfoUse) (h : hfoLimit < u.sulphur) (l : u.licensed = false) :
    hfoUseLawful u = false := by
  simp [hfoUseLawful, l]; omega

/-! ## Arts. 3-A, 4, 4-A, 4-B — limits -/

/-- Source: DL 281/2000 [decreto] art. 3-A (vigor 2014-11-08). Marine fuels in national territory ≤ 3,50 %, except fuel
supplied to ships using closed-system abatement methods. -/
def marineNationalOk (sulphur : Rate) (closedSystemAbatement : Bool) : Bool :=
  closedSystemAbatement || decide (sulphur ≤ 3500)

/-- Source: DL 281/2000 [decreto] art. 4 n.º 1 (vigor 2014-11-08). Gasoil ≤ 0,10 %. -/
def gasoilOk (sulphur : Rate) : Bool := decide (sulphur ≤ 100)

def date2020 : Date := ⟨2020, 1, 1⟩

/-- Source: DL 281/2000 [decreto] art. 4-A n.º 4 (vigor 2021-12-04). A zone designated as SECA by the IMO is a SECA
for these purposes from 12 months after the designation enters into force. -/
def secaEffective (designationInForce today : Date) : Bool := decide (addMonths designationInForce 12 ≤ today)

/-- Source: DL 281/2000 [decreto] art. 4-A n.ºs 1–3 (vigor 2021-12-04). Ceiling in Portuguese territorial sea, EEZ
and pollution-control zones: SECA 0,10 %; otherwise 0,50 % from 2020-01-01; before, 1,50 % for passenger ships on
regular EU services, else 3,50 %. -/
def seaLimit (today : Date) (inSeca passengerRegularEU : Bool) : Rate :=
  if inSeca then 100
  else if date2020 ≤ today then 500
  else if passengerRegularEU then 1500
  else 3500

/-- Source: DL 281/2000 [decreto] art. 4-B n.ºs 1, 3 (vigor 2014-11-08). The 0,10 % in-port limit applies unless the
published timetable foresees a stay under 2 h, or all engines are off on shore power at berth. -/
def portLimitApplies (inPort stayUnder2hByTimetable shorePowerAllOff : Bool) : Bool :=
  inPort && !stayUnder2hByTimetable && !shorePowerAllOff

/-- Source: DL 281/2000 [decreto] art. 4-B n.º 1 (vigor 2014-11-08). Effective ceiling for a ship (0,10 % in port). -/
def shipLimit (today : Date) (inSeca passengerRegularEU inPort under2h shorePower : Bool) : Rate :=
  if portLimitApplies inPort under2h shorePower then 100 else seaLimit today inSeca passengerRegularEU

theorem seaLimit_le_3A (t : Date) (s p : Bool) : seaLimit t s p ≤ 3500 := by
  unfold seaLimit; split <;> (try split) <;> (try split) <;> decide

theorem shipLimit_le_seaLimit (t : Date) (s p a b c : Bool) : shipLimit t s p a b c ≤ seaLimit t s p := by
  unfold shipLimit seaLimit; split <;> (try split) <;> (try split) <;> (try split) <;> decide

/-- The 2020 cliff: one day apart, the ceiling outside SECAs drops from 3,50 % (1,50 % for passenger ships) to 0,50 %. -/
theorem cliff_2020 (p : Bool) :
    seaLimit ⟨2019, 12, 31⟩ false p = (if p then 1500 else 3500) ∧ seaLimit ⟨2020, 1, 1⟩ false p = 500 := by
  cases p <;> decide

/-- Source: DL 281/2000 [decreto] art. 4-A n.º 17 (vigor 2021-12-04). Marine diesel oil placed on the national market
≤ 1,5 %. -/
def marineDieselMarketOk (sulphur : Rate) : Bool := decide (sulphur ≤ 1500)

/-- Source: DL 281/2000 [decreto] art. 4-B n.º 4 (vigor 2014-11-08). Marine gasoil placed on the national market ≤ 0,10 %. -/
def marineGasoilMarketOk (sulphur : Rate) : Bool := decide (sulphur ≤ 100)

/-- Source: DL 281/2000 [decreto] art. 4-A n.º 10 d)–f) (vigor 2021-12-04). Sample kept until the fuel is largely
consumed and ≥ 12 months from delivery; delivery note kept ≥ 3 years (supplier and on board). -/
def sampleRetentionOk (delivery largelyConsumed discarded : Date) : Bool :=
  decide (addMonths delivery 12 ≤ discarded) && decide (largelyConsumed ≤ discarded)

def deliveryNoteRetentionOk (delivery discarded : Date) : Bool := decide (addMonths delivery 36 ≤ discarded)

/-- Source: DL 281/2000 [decreto] art. 4-A n.º 11 (vigor 2021-12-04). A ship heading to a national port that uses or
carries non-compliant fuel must notify DGRM and the port administration, unless it has an approved, certified
abatement system or is a tanker carrying the fuel as cargo. -/
def mustNotify (headingToNationalPort nonCompliantFuel approvedAbatement tankerAsCargo : Bool) : Bool :=
  headingToNationalPort && nonCompliantFuel && !approvedAbatement && !tankerAsCargo

/-! ## Art. 4-E — trials -/

structure Trial where
  notified : Date
  start : Date
  /-- duration of the authorisation, months. -/
  authMonths : Nat
  tamperProofMonitoring : Bool
  equivalentReductions : Bool
  wasteManagement : Bool
  marineImpactAssessed : Bool
  /-- g): full results sent by DGRM to the Commission and published within 6 months after the end. -/
  resultsWithin6Months : Bool

/-- Source: DL 281/2000 [decreto] art. 4-E n.ºs 1–2 (vigor 2014-11-08); DL 47344/1966 [anexo] art.
279 c) (vigor 1900-01-01), counted back. During an approved trial, fuels meeting arts. 4-A and 4-B
are not mandatory if a)–g) all hold: notice ≥ 6 months before start, authorisation ≤ 18 months, … -/
def trialExempt (approvedByDGRM : Bool) (t : Trial) : Bool :=
  approvedByDGRM && decide (t.notified ≤ mesesAntes t.start 6) && decide (t.authMonths ≤ 18) &&
  t.tamperProofMonitoring && t.equivalentReductions && t.wasteManagement && t.marineImpactAssessed &&
  t.resultsWithin6Months

/-- Trials that start on 28 February: the last day of the notice is 28 August, not the 31st. -/
example :
    trialExempt true ⟨⟨2025, 8, 28⟩, ⟨2026, 2, 28⟩, 12, true, true, true, true, true⟩ = true ∧
    trialExempt true ⟨⟨2025, 8, 31⟩, ⟨2026, 2, 28⟩, 12, true, true, true, true, true⟩ = false := by
  decide

/-! ## Art. 5 — supply crisis -/

inductive Fuel | heavyFuelOil | gasoil | marine
  deriving DecidableEq, Repr

/-- Source: DL 281/2000 [decreto] art. 5 n.ºs 1–3 (vigor 2014-11-08). Strict reading: a derogation exists only through
the portaria of n.º 2 (heavy fuel oil and gasoil), ≤ 6 months, Commission approval, environment opinion. -/
def crisisStrict (crisis : Bool) (f : Fuel) (months : Nat) (approval envOpinion : Bool) : Bool :=
  crisis && (f == .heavyFuelOil || f == .gasoil) && decide (months ≤ 6) && approval && envOpinion

/-- Source: DL 281/2000 [decreto] art. 5 n.º 1 (vigor 2014-11-08). Literal reading: n.º 1 operates alone for marine
fuels (arts. 3-A, 4-A, 4-B), n.ºs 2–3 only for heavy fuel oil and gasoil. -/
def crisisLiteral (crisis : Bool) (f : Fuel) (months : Nat) (approval envOpinion : Bool) : Bool :=
  if f == .marine then crisis else crisisStrict crisis f months approval envOpinion

/-- Finding that depends on the reading: if the portaria of n.º 2 is the only mechanism and leaves
marine fuels out, no derogation exists for them, although n.º 1 covers their limits. No defect if
n.os 2 and 3 also apply to marine fuels. -/
theorem crisis_strict_marine_never (c : Bool) (m : Nat) (a e : Bool) : crisisStrict c .marine m a e = false := by
  simp [crisisStrict]

/-- Finding that depends on the reading: if n.º 1 stands alone for marine fuels, a crisis suffices
for a derogation of any duration without approval. No defect if n.os 2 and 3 also apply to them. -/
theorem crisis_literal_marine_unbounded (m : Nat) : crisisLiteral true .marine m false false = true := by
  simp [crisisLiteral]

/-- The two encoded readings differ exactly for marine fuels in a crisis. -/
theorem crisis_readings_differ (c : Bool) (f : Fuel) (m : Nat) (a e : Bool) :
    crisisStrict c f m a e ≠ crisisLiteral c f m a e ↔ (f = .marine ∧ c = true) := by
  cases f <;> cases c <;> simp [crisisStrict, crisisLiteral]

/-! ## Art. 7 — reporting deadlines -/

/-- Source: DL 281/2000 [decreto] art. 7 n.º 1 (vigor 2021-12-04). Data on year `y` due at DGEG by end of March y+1. -/
def dataDue (y : Nat) : Date := ⟨y + 1, 3, 31⟩

/-- Source: DL 281/2000 [decreto] art. 7 n.º 2 b)–c) (vigor 2021-12-04). DGEG report on year `y` to the Commission by
30 June y+1. -/
def reportDue (y : Nat) : Date := ⟨y + 1, 6, 30⟩

theorem data_report_gap (y : Nat) : (reportDue y).toDays = (dataDue y).toDays + 91 := by
  simp [reportDue, dataDue, Date.toDays]

/-! ## Art. 10 — coimas -/

inductive Offence
  | marketOverLimit | hfoGasoilUseOverLimit | marineUseOverLimit | noNotification  -- a) i–iv
  | noLicenceOrTrialBreach                                                     -- c)
  | logsDocuments | deliveryNoteSamples | refusalInformation                    -- d) i–iii
  deriving DecidableEq, Repr

/-- Source: DL 281/2000 [decreto] art. 10 n.º 1 a), c), d) (vigor 2021-12-04). Legal-person frame (min, max), cents. -/
def frameLegal : Offence → Nat × Nat
  | .marketOverLimit | .hfoGasoilUseOverLimit | .marineUseOverLimit | .noNotification => (500000, 4485000)
  | .noLicenceOrTrialBreach => (250000, 4000000)
  | .logsDocuments | .deliveryNoteSamples | .refusalInformation => (125000, 3000000)

/-- Source: DL 281/2000 [decreto] art. 10 n.º 2 (vigor 2021-12-04). Natural persons: 1000 € to 3740,98 € for every
offence. -/
def frameNatural (_ : Offence) : Nat × Nat := (100000, 374098)

def frame (natural : Bool) (o : Offence) : Nat × Nat := if natural then frameNatural o else frameLegal o

/-- Source: DL 281/2000 [decreto] art. 10 n.ºs 1–3 (vigor 2021-12-04). Admissible coima; negligence punishable, with
the maximum halved by RGCO art. 17 n.º 4 (`Law.Coimas.n4Allows`) since the act does not distinguish it. -/
def coimaAllows (natural negligent : Bool) (o : Offence) (c : Nat) : Prop :=
  (frame natural o).1 ≤ c ∧ c ≤ (frame natural o).2 ∧ (negligent = true → Law.Coimas.n4Allows (frame natural o).2 c)

theorem frames_within_rgco (o : Offence) :
    Law.Coimas.rgcoMinNat ≤ (frameNatural o).1 ∧ (frameNatural o).2 = Law.Coimas.rgcoMaxNat ∧
    (frameLegal o).2 ≤ Law.Coimas.rgcoMaxLeg ∧ (frameLegal o).1 < (frameLegal o).2 := by
  cases o <;> decide

/-- Every negligent coima frame is still non-empty (half the maximum ≥ the minimum). -/
theorem negligent_frames_nonempty (n : Bool) (o : Offence) : (frame n o).1 * 2 ≤ (frame n o).2 := by
  cases n <;> cases o <;> decide

/-! ## Art. 11 — proceeds -/

/-- Source: DL 281/2000 [decreto] art. 11 n.º 2 (vigor 2021-12-04). Estado, autuante, instrutora, aplicadora, DGEG (%). -/
def proceedsMainland : List Nat := [60, 10, 10, 10, 10]

/-- Source: DL 281/2000 [decreto] art. 11 n.º 3 (vigor 2021-12-04). Estado, autuante, instrutora, aplicadora, DGEG,
região autónoma (%). -/
def proceedsRegion : List Nat := [30, 10, 10, 10, 10, 30]

theorem proceeds_sum_100 : proceedsMainland.sum = 100 ∧ proceedsRegion.sum = 100 := by decide

end Law.Acts.DL_281_2000.P007
