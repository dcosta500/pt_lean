import Law.Common

/-!
# Varios 2075: assorted Portarias 2020-2023 (ERS fee exemption, CO2 surcharge, contributory index, Legionella,
pension age 2023, IHRU and AD&C structures, Xylella-type containment, ISP rates 2022-2023, fertilisers,
variety examinations, special-education support, pre-packaged goods)

## Articles formalized
* Portaria 126/2020 art. 1: ERS registration fee / regulatory contribution exemption for temporary COVID-19 health
  structures, until the end of 2021.
* Portaria 277/2020 art. 2: CO2 surcharge rate for 2021 (23,921 EUR/t).
* Portaria 303-A/2020 art. 2: correction factor of the Indexante Contributivo for 2021 (-10 %).
* Portaria 8/2021 art. 3: electronic filing; declaration deemed filed on submission, void if detected errors are not
  corrected within 30 days.
* Portaria 25/2021 art. 3: Legionella - 48-hour communication in high-risk situations (systems a) and b)),
  prevention programme for systems c) and d).
* Portaria 307/2021 art. 1: normal pension age in 2023 (66 years and 4 months).
* Portaria 114-A/2021 [anexo] art. 1: IHRU structure ceilings (9 first-level units, at most 21 second-level, at most
  8 third-level of which 2 are created by the text), recruitment of local-team heads (3 years' experience).
* Portaria 308/2021 art. 4: containment measures (uprooting threshold, transport ban, apiary window 1 Mar-30 Jun,
  execution until 30 Nov, replanting condition and its waiver, ban on host plants in public green areas).
* Portaria 128-A/2022 art. 2 and 4, Portaria 141-B/2022 art. 2 and 4: reduced ISP rates and their 7-day windows.
* Portaria 167-C/2022 art. 4: window 1 Jul - 31 Aug 2022.
* Portaria 185/2022 art. 2: the decidable definitions (elementar / composto / binário by number of primary
  macronutrients, organomineral thresholds, adubo orgânico, inert materials > 2 mm, C/N ratio).
* Portaria 247/2022 art. 2: which pre-amendment version of Directives 2003/90 and 2003/91 applies to an
  unfinished examination, by start date; application dates of n.º 3 and n.º 4; yearly reporting duty of n.º 5.
* Portaria 65-B/2023 art. 2: ISP rates and their road-service earmarked part.
* Portaria 92-A/2023 art. 1: extension of the art. 34 Portaria 70/2021 period by at most 12 months.
* Portaria 150/2023 art. 1-3: age window 6-18 on 15 September, 836,60 EUR monthly support, meal and transport
  subsidies by distance band, financing by reference to the whole school year.
* Portaria 164/2023 art. 1: deadlines extended to 31 Dec 2023, for 2023 only.
* Portaria 439/2023 [anexo] art. 1: AD&C núcleo / área ceilings (27 including the 8 created by the text; 4 áreas).
* Portaria 374/2023 [anexo] art. 1: scope of the metrological control (5 g/mL to 10 kg/L).

## Triaged
* Portaria 277/2020 art. 3: per-product surcharge table is "(ver documento original)" (data-gap).

## Modelling choices and readings
* Money in cents; the CO2 rate (three decimals of a euro) in milli-euros per tonne; ISP rates in cents per 1000 l;
  percentages in milli-percent (`Rate`).
* Facts left to judgment (COVID-response purpose, technical competence, DGAV authorisation, risk classification of
  anexo I) are `Bool` inputs. Entry-into-force dates not stated in the batch are parameters.
* Portaria 8/2021 art. 3 n.º 2: the 30-day correction period is read as running from submission.
* Portaria 308/2021 art. 4 n.º 1 a): the share is of plants that both show visible symptoms and have at least a
  third of the canopy infected; «mais de 50 %» is strict.
* Portaria 150/2023 art. 3 n.º 1 b): the five transport amounts are read in column order (zona periférica, 1.º-4.º
  escalão). Escalão distances are measured beyond the 3 km peripheral zone; «até 5 km» inclusive, «entre 5 km e
  10 km» / «entre 10 km e 15 km» read with exclusive lower and inclusive upper bound.
* Portaria 247/2022 art. 2 n.º 1: an examination started before 2022-01-01 literally falls under a) to f) at once;
  each alínea is read as applying to the starting dates not caught by an earlier alínea (the earliest cutoff
  wins), i.e. the version in force when the examination started.

## Notes (not findings)
* Portaria 128-A/2022 and 141-B/2022 both state reduction + fixed rate relative to Portaria 301-A/2018; the two
  imply the same base rates (526,64 and 343,15 EUR per 1000 l) - `ispBase_consistent_gasoline`,
  `ispBase_consistent_diesel`. The two windows are disjoint (`isp_windows_disjoint`).
* Portaria 150/2023 art. 3: the peripheral-zone transport amount (78,83 EUR) is higher than the 1.º and 2.º escalões
  (`transport_not_monotone`); this may be a column-layout artefact of the DB table and is not claimed as a finding.
  The bands overlap at exactly 5 km and 10 km beyond the zone; the two readings differ there
  (`transport_boundary_readings_differ`). Kept as a drafting note.
* Portaria 247/2022 art. 2 n.º 1: the overlap of alíneas a)-f) is shown in `variety_alineas_overlap`.
* Portaria 114-A/2021: with the 2 third-level units created by n.º 6, at most 6 more can be created
  (`ihru_discretionary_third_level`); Portaria 439/2023: at most 19 núcleos beyond the 8 created by the statutes.

## Left out
The project-team ceiling of Portaria 439/2023 n.º 8 (DL 140/2013 art. 9 n.º 2, not read) is a parameter;
procedural steps of Portaria 8/2021 n.º 1, lists of unit names, the anexo I measures of Portaria 25/2021 and the
qualitative definitions of Portaria 185/2022 art. 2 that turn on judgment.
-/

namespace Law.Acts.Varios.P2075

open Law

/-! ## Portaria 126/2020 art. 1 -/

/-- Source: Portaria 126/2020 [corpo] art. 1 n.º 1 (vigor 1900-01-01). A structure qualifies when created or
temporarily dedicated to health care in the COVID-19 response (judgment inputs); owner irrelevant (n.º 2). -/
def covidStructureQualifies (extraordinaryTemporary temporarilyDedicated covidResponse : Bool) : Bool :=
  (extraordinaryTemporary || temporarilyDedicated) && covidResponse

/-- Source: Portaria 126/2020 [corpo] art. 1 n.º 2 (vigor 1900-01-01). The exemption from the ERS registration fee
and the regulatory contribution holds until the end of 2021. -/
def ersExempt (extraordinaryTemporary temporarilyDedicated covidResponse : Bool) (d : Date) : Bool :=
  covidStructureQualifies extraordinaryTemporary temporarilyDedicated covidResponse &&
    decide (d ≤ (⟨2021, 12, 31⟩ : Date))

theorem ersExempt_ends_2022 (a b c : Bool) (d : Date) (h : d.y ≥ 2022) : ersExempt a b c d = false := by
  have hk : ¬ d ≤ (⟨2021, 12, 31⟩ : Date) := by
    show ¬ (d.key ≤ Date.key ⟨2021, 12, 31⟩)
    unfold Date.key; simp only; omega
  simp [ersExempt, hk]

/-! ## Portaria 277/2020 art. 2 -/

/-- Source: Portaria 277/2020 [corpo] art. 2 (vigor 1900-01-01). CO2 surcharge rate fixed for 2021, in
milli-euros per tonne of CO2 (23,921 EUR/t); no value is set for other years. -/
def co2SurchargeRate (year : Nat) : Option Int := if year = 2021 then some 23921 else none

/-- Surcharge on `t` tonnes in 2021, in milli-euros (the per-product factors of art. 3 are missing). -/
def co2Surcharge2021 (tonnes : Nat) : Int := 23921 * tonnes

/-! ## Portaria 303-A/2020 art. 2 -/

/-- Source: Portaria 303-A/2020 [corpo] art. 2 (vigor 1900-01-01). Correction factor of the Indexante Contributivo
for 2021: minus 10 % (milli-percent). -/
def icCorrectionFactor (year : Nat) : Option Rate := if year = 2021 then some (-10000) else none

/-- Applying the 2021 factor to a base amount (exact, units of 10⁻⁵ cent). -/
def icCorrected2021 (base : Cents) : Int := base * 100000 + scaled base (-10000)

theorem icCorrected2021_is_90pct (b : Cents) : icCorrected2021 b = b * 90000 := by
  unfold icCorrected2021 scaled; simp only [Cents] at *; omega

/-! ## Portaria 8/2021 art. 3 -/

/-- Status of an electronically submitted declaration. -/
inductive DeclStatus | filedOn (d : Date) | void
  deriving DecidableEq, Repr

/-- Source: Portaria 8/2021 [decreto] art. 3 n.º 2 (vigor 1900-01-01). Filed on the submission date, provided
detected errors are corrected within 30 days (from submission); n.º 3: otherwise void. `correctedOn = none`
means never corrected. -/
def declStatus (submitted : Date) (errorsDetected : Bool) (correctedOn : Option Date) : DeclStatus :=
  if !errorsDetected then .filedOn submitted
  else match correctedOn with
    | some c => if c.toDays ≤ submitted.toDays + 30 then .filedOn submitted else .void
    | none => .void

theorem declStatus_never_shifts_date (s : Date) (e : Bool) (c : Option Date) :
    declStatus s e c = .filedOn s ∨ declStatus s e c = .void := by
  unfold declStatus
  cases e <;> simp
  cases c with
  | none => simp
  | some c => by_cases h : c.toDays ≤ s.toDays + 30 <;> simp [h]

/-! ## Portaria 25/2021 art. 3 -/

/-- Systems of Lei 52/2018 art. 2 n.º 1 by alínea. -/
inductive LegionellaSystem | a | b | c | d | other
  deriving DecidableEq, Repr

/-- Source: Portaria 25/2021 [decreto] art. 3 n.º 3 (vigor 2021-02-03). In a high-risk situation (anexo I
classification, input), those responsible for systems a) and b) must communicate to the local health authority. -/
def mustCommunicate (s : LegionellaSystem) (highRisk : Bool) : Bool :=
  highRisk && (s == .a || s == .b)

/-- Source: Portaria 25/2021 [decreto] art. 3 n.º 3 (vigor 2021-02-03). The communication is on time when made
within 48 hours of knowledge of the situation (hours as indices). -/
def communicationOnTime (knowledgeHour sentHour : Nat) : Bool :=
  decide (knowledgeHour ≤ sentHour ∧ sentHour ≤ knowledgeHour + 48)

/-- Source: Portaria 25/2021 [decreto] art. 3 n.º 5 (vigor 2021-02-03). Systems c) and d) must apply a
prevention, control, maintenance and cleaning programme (and keep a record, n.º 7). -/
def mustApplyProgramme (s : LegionellaSystem) : Bool := s == .c || s == .d

theorem legionella_duties_disjoint (s : LegionellaSystem) (h : Bool) :
    !(mustCommunicate s h && mustApplyProgramme s) := by
  cases s <;> cases h <;> rfl

/-! ## Portaria 307/2021 art. 1 -/

/-- Source: Portaria 307/2021 [corpo] art. 1 (vigor 1900-01-01). Normal pension age of the general regime in 2023,
in months: 66 years and 4 months. -/
def normalPensionAgeMonths2023 : Nat := 66 * 12 + 4

/-- Source: Portaria 307/2021 [corpo] art. 1 (vigor 1900-01-01). Reaching the normal age in 2023. -/
def reachesNormalAge2023 (ageMonths : Nat) : Bool := decide (ageMonths ≥ normalPensionAgeMonths2023)

/-! ## Portaria 114-A/2021 [anexo] art. 1 -/

/-- Source: Portaria 114-A/2021 [anexo] art. 1 n.º 2-6, 9 (vigor 2024-01-01). A configuration of the IHRU
structure is lawful when it has the 9 first-level units, at most 21 second-level units including the Observatório
(n.º 9), and at most 8 third-level units including the 2 created by n.º 6. -/
def ihruStructureValid (firstLevel secondLevel thirdLevel : Nat) (hasObservatorio : Bool) : Bool :=
  decide (firstLevel = 9) && decide (1 ≤ secondLevel ∧ secondLevel ≤ 21) && hasObservatorio &&
    decide (2 ≤ thirdLevel ∧ thirdLevel ≤ 8)

theorem ihru_discretionary_third_level (f s t : Nat) (o : Bool) (h : ihruStructureValid f s t o = true) :
    t - 2 ≤ 6 := by
  simp [ihruStructureValid] at h; omega

/-- Source: Portaria 114-A/2021 [anexo] art. 1 n.º 7 (vigor 2024-01-01). Heads of local management teams: public
employees with an indefinite-term relationship, technical competence and aptitude (judgment), and at least three
years of related professional experience. -/
def localTeamHeadEligible (indefinitePublicEmployee competent apt : Bool) (relatedExperienceYears : Nat) : Bool :=
  indefinitePublicEmployee && competent && apt && decide (relatedExperienceYears ≥ 3)

/-! ## Portaria 308/2021 art. 4 -/

/-- Source: Portaria 308/2021 [corpo] art. 4 n.º 1 a) (vigor 2026-07-21). The whole orchard parcel must be
uprooted and destroyed when more than 50 % of its plants show visible symptoms with at least a third of the canopy
infected. -/
def mustUproot (affectedPlants totalPlants : Nat) : Bool := decide (2 * affectedPlants > totalPlants)

/-- Source: Portaria 308/2021 [corpo] art. 4 n.º 2 (vigor 2026-07-21). The uprooting is executed from the first
observation of symptoms until 30 November of the same calendar year. -/
def uprootWindow (firstSymptoms d : Date) : Bool :=
  decide (firstSymptoms ≤ d) && decide (d ≤ (⟨firstSymptoms.y, 11, 30⟩ : Date))

/-- Source: Portaria 308/2021 [corpo] art. 4 n.º 1 d) (vigor 2026-07-21). Moving host plants or parts out of the
contaminated zone is forbidden unless expressly authorised by the regional DGAV services. -/
def hostTransportOutAllowed (dgavAuthorisation : Bool) : Bool := dgavAuthorisation

/-- Source: Portaria 308/2021 [corpo] art. 4 n.º 1 e) (vigor 2026-07-21). Introducing or moving apiaries inside
infected orchards is forbidden from 1 March to 30 June of each year. -/
def apiaryBanned (insideInfectedOrchard : Bool) (d : Date) : Bool :=
  insideInfectedOrchard && decide ((⟨d.y, 3, 1⟩ : Date) ≤ d) && decide (d ≤ (⟨d.y, 6, 30⟩ : Date))

/-- Source: Portaria 308/2021 [corpo] art. 4 n.º 3-4 (vigor 2026-07-21). (Re)planting orchards is allowed when
the bordering zones are planted with non-host crops, a requirement waived when the orchard is not bounded by host
orchards. -/
def plantingAllowed (borderedByHostOrchards borderNonHostPlanted : Bool) : Bool :=
  !borderedByHostOrchards || borderNonHostPlanted

/-- Source: Portaria 308/2021 [corpo] art. 4 n.º 5 (vigor 2026-07-21). Host plants may not be planted in public
gardens or road dividers in contaminated zones. -/
def publicHostPlantingAllowed (publicGardenOrDivider inContaminatedZone : Bool) : Bool :=
  !(publicGardenOrDivider && inContaminatedZone)

theorem uproot_exactly_half_not_enough (n : Nat) : mustUproot n (2 * n) = false := by
  simp [mustUproot]

/-! ## ISP rates 2022 (Portaria 128-A/2022, 141-B/2022, 167-C/2022) -/

/-- Fuel category of the ISP articles. -/
inductive Fuel | gasoline | diesel
  deriving DecidableEq, Repr

/-- Source: Portaria 128-A/2022 [corpo] art. 2 n.º 1-2 (vigor 1900-01-01). Reduction (cents per 1000 l) relative
to Portaria 301-A/2018 and the resulting rate, mainland. -/
def isp128A : Fuel → Cents × Cents
  | .gasoline => (3672, 48992)
  | .diesel => (4717, 29598)

/-- Source: Portaria 141-B/2022 [corpo] art. 2 n.º 1-2 (vigor 1900-01-01). Reduction and resulting rate (cents per
1000 l), mainland. -/
def isp141B : Fuel → Cents × Cents
  | .gasoline => (18294, 34370)
  | .diesel => (17478, 16837)

/-- Source: Portaria 128-A/2022 [corpo] art. 4 (vigor 1900-01-01). In force 28 March 2022, effects until
3 April 2022. -/
def window128A (d : Date) : Bool := decide ((⟨2022, 3, 28⟩ : Date) ≤ d) && decide (d ≤ (⟨2022, 4, 3⟩ : Date))

/-- Source: Portaria 141-B/2022 [corpo] art. 4 (vigor 1900-01-01). In force 9 May 2022, effects until 15 May 2022. -/
def window141B (d : Date) : Bool := decide ((⟨2022, 5, 9⟩ : Date) ≤ d) && decide (d ≤ (⟨2022, 5, 15⟩ : Date))

/-- Source: Portaria 167-C/2022 [corpo] art. 4 (vigor 1900-01-01). In force 1 July 2022, effects until
31 August 2022. -/
def window167C (d : Date) : Bool := decide ((⟨2022, 7, 1⟩ : Date) ≤ d) && decide (d ≤ (⟨2022, 8, 31⟩ : Date))

/-- Reduced mainland ISP rate set by these two Portarias on a date, if any. -/
def reducedIspRate (f : Fuel) (d : Date) : Option Cents :=
  if window128A d then some (isp128A f).2 else if window141B d then some (isp141B f).2 else none

theorem ispBase_consistent_gasoline :
    (isp128A .gasoline).1 + (isp128A .gasoline).2 = (isp141B .gasoline).1 + (isp141B .gasoline).2 := by decide

theorem ispBase_consistent_diesel :
    (isp128A .diesel).1 + (isp128A .diesel).2 = (isp141B .diesel).1 + (isp141B .diesel).2 := by decide

theorem isp_windows_disjoint (d : Date) : !(window128A d && window141B d) := by
  simp only [window128A, window141B, LE.le, Date.key]
  by_cases h1 : 2022 * 10000 + 3 * 100 + 28 ≤ d.y * 10000 + d.m * 100 + d.d <;>
  by_cases h2 : d.y * 10000 + d.m * 100 + d.d ≤ 2022 * 10000 + 4 * 100 + 3 <;>
  by_cases h3 : 2022 * 10000 + 5 * 100 + 9 ≤ d.y * 10000 + d.m * 100 + d.d <;>
  simp [h1, h2, h3] <;> omega

/-! ## Portaria 185/2022 art. 2 -/

/-- Source: Portaria 185/2022 [decreto] art. 2 n.º 1 g) (vigor 1900-01-01). Elementar: exactly one declared primary
macronutrient (N, P, K). -/
def aduboElementar (primaryCount : Nat) : Bool := primaryCount == 1
/-- Source: Portaria 185/2022 [decreto] art. 2 n.º 1 f) (vigor 1900-01-01). Composto: at least two primary
macronutrients declared. -/
def aduboComposto (primaryCount : Nat) : Bool := decide (primaryCount ≥ 2)
/-- Source: Portaria 185/2022 [decreto] art. 2 n.º 1 d) (vigor 1900-01-01). Binário: exactly two. -/
def aduboBinario (primaryCount : Nat) : Bool := primaryCount == 2

theorem binario_is_composto_not_elementar (n : Nat) (h : aduboBinario n = true) :
    aduboComposto n = true ∧ aduboElementar n = false := by
  simp [aduboBinario, aduboComposto, aduboElementar] at *; omega

/-- Source: Portaria 185/2022 [decreto] art. 2 n.º 1 n) (vigor 1900-01-01). Organomineral: at least 25 % organic
matter (12 % for fluid fertiliser) and 1 % organic nitrogen, with no organic-synthesis nitrogen (milli-percent). -/
def organomineral (fluid : Bool) (organicMatter organicN : Rate) (hasSyntheticN : Bool) : Bool :=
  decide (organicMatter ≥ (if fluid then 12000 else 25000)) && decide (organicN ≥ 1000) && !hasSyntheticN

/-- Source: Portaria 185/2022 [decreto] art. 2 n.º 1 m) (vigor 1900-01-01). Adubo orgânico: all nutrients of
vegetable and/or animal origin. -/
def aduboOrganico (nutrientsTotal nutrientsOrganicOrigin : Nat) : Bool := nutrientsOrganicOrigin == nutrientsTotal

/-- Source: Portaria 185/2022 [decreto] art. 2 n.º 1 jj) (vigor 1900-01-01). Anthropogenic inert materials:
glass, metal or plastic fragments of size above 2 mm (size in hundredths of a mm). -/
def inertAnthropogenic (glassMetalPlastic : Bool) (sizeCentiMm : Nat) : Bool :=
  glassMetalPlastic && decide (sizeCentiMm > 200)

/-- Source: Portaria 185/2022 [decreto] art. 2 n.º 1 mm) (vigor 1900-01-01). C/N ratio as the exact pair
(total organic carbon, total nitrogen); `cnAtMost c n k` decides C/N ≤ k without division. -/
def cnAtMost (carbon nitrogen k : Nat) : Bool := decide (carbon ≤ k * nitrogen)

/-! ## Portaria 247/2022 art. 2 -/

/-- Implementing directives amending Directives 2003/90/CE and 2003/91/CE, in order. -/
inductive Amendment | d2021_746 | d2022_905 | d2023_1438 | d2024_2963 | d2025_1079 | d2025_2449
  deriving DecidableEq, Repr

/-- Source: Portaria 247/2022 [decreto] art. 2 n.º 1 a)-f) (vigor 2026-07-01). For an unfinished examination,
the version to apply is the one before the returned amendment (earliest cutoff after the start date wins);
`none` = current version (started on or after 1 July 2026, or examination concluded). -/
def versionBefore (start : Date) (concluded : Bool) : Option Amendment :=
  if concluded then none
  else if start < (⟨2022, 1, 1⟩ : Date) then some .d2021_746
  else if start < (⟨2023, 1, 1⟩ : Date) then some .d2022_905
  else if start < (⟨2024, 1, 1⟩ : Date) then some .d2023_1438
  else if start < (⟨2025, 6, 1⟩ : Date) then some .d2024_2963
  else if start < (⟨2026, 1, 1⟩ : Date) then some .d2025_1079
  else if start < (⟨2026, 7, 1⟩ : Date) then some .d2025_2449
  else none

/-- An examination started in 2021 literally satisfies every alínea a)-f) (each says only "started before X"). -/
theorem variety_alineas_overlap :
    let s : Date := ⟨2021, 6, 1⟩
    s < (⟨2022, 1, 1⟩ : Date) ∧ s < (⟨2023, 1, 1⟩ : Date) ∧ s < (⟨2026, 7, 1⟩ : Date) := by decide

/-- Source: Portaria 247/2022 [decreto] art. 2 n.º 3 (vigor 2026-07-01). The listed anexo points apply from
1 September 2022. -/
def n3Applies (d : Date) : Bool := decide ((⟨2022, 9, 1⟩ : Date) ≤ d)

/-- Source: Portaria 247/2022 [decreto] art. 2 n.º 4 (vigor 2026-07-01). The listed anexo III points apply only
from 1 September 2022 to 31 August 2029. -/
def n4Applies (d : Date) : Bool := n3Applies d && decide (d ≤ (⟨2029, 8, 31⟩ : Date))

/-- Source: Portaria 247/2022 [decreto] art. 2 n.º 5 (vigor 2026-07-01). DGAV must report to the Commission and
Member States by 31 December of each year, while the derogations run (until 31 December 2030). -/
def reportDue (year : Nat) : Option Date := if year ≤ 2030 then some ⟨year, 12, 31⟩ else none

/-! ## Portaria 65-B/2023 art. 2 -/

/-- Source: Portaria 65-B/2023 [corpo] art. 2 n.º 1-4 (vigor 1900-01-01). Mainland ISP rate and the road-service
earmarked part included in it (cents per 1000 l). -/
def isp65B : Fuel → Cents × Cents
  | .gasoline => (45983, 8700)
  | .diesel => (31147, 11100)

/-- Part of the 2023 rate not earmarked to the road service. -/
def isp65BNonEarmarked (f : Fuel) : Cents := (isp65B f).1 - (isp65B f).2

theorem isp65B_earmark_within_rate (f : Fuel) : 0 < isp65BNonEarmarked f := by
  cases f <;> decide

/-! ## Portaria 92-A/2023 art. 1 -/

/-- Source: Portaria 92-A/2023 [corpo] art. 1 (vigor 1900-01-01). The extension of the period of art. 34 of
Portaria 70/2021 is lawful when it lasts at most 12 months. -/
def extensionLawful (extensionMonths : Nat) : Bool := decide (extensionMonths ≤ 12)

/-! ## Portaria 150/2023 -/

/-- Completed years of age on date `d` for someone born on `b`. -/
def ageOn (b d : Date) : Nat :=
  if d.m < b.m ∨ (d.m = b.m ∧ d.d < b.d) then d.y - b.y - 1 else d.y - b.y

/-- Source: Portaria 150/2023 [corpo] art. 1 (vigor 1900-01-01). Free education support covers pupils aged
between 6 and 18 on 15 September of the school year starting in `schoolYear`. -/
def supportEligible (birth : Date) (schoolYear : Nat) : Bool :=
  let a := ageOn birth ⟨schoolYear, 9, 15⟩
  decide (6 ≤ a ∧ a ≤ 18)

/-- Source: Portaria 150/2023 [corpo] art. 2 (vigor 2026-08-08). Monthly financial support per pupil:
836,60 EUR. -/
def monthlySupport : Cents := 83660

/-- Support over `months` months for an eligible pupil. -/
def supportFor (eligible : Bool) (months : Nat) : Cents := if eligible then monthlySupport * months else 0

/-- Distance band for the transport subsidy. -/
inductive Band | peripheral | e1 | e2 | e3 | e4
  deriving DecidableEq, Repr

/-- Source: Portaria 150/2023 [corpo] art. 3 n.º 2 (vigor 2026-08-08). Band from the distance to school in
metres: up to 3 km peripheral; beyond it, up to 5 km 1.º, 5-10 km 2.º, 10-15 km 3.º, over 15 km 4.º
(lower bound exclusive, upper inclusive). -/
def band (metres : Nat) : Band :=
  if metres ≤ 3000 then .peripheral
  else
    let beyond := metres - 3000
    if beyond ≤ 5000 then .e1 else if beyond ≤ 10000 then .e2 else if beyond ≤ 15000 then .e3 else .e4

/-- The alternative reading where «entre 5 km e 10 km» includes its lower bound (5 km goes to 2.º). -/
def bandAlt (metres : Nat) : Band :=
  if metres ≤ 3000 then .peripheral
  else
    let beyond := metres - 3000
    if beyond < 5000 then .e1 else if beyond < 10000 then .e2 else if beyond ≤ 15000 then .e3 else .e4

/-- Source: Portaria 150/2023 [corpo] art. 3 n.º 1 b) (vigor 2026-08-08). Monthly transport subsidy per pupil. -/
def transportSubsidy : Band → Cents
  | .peripheral => 7883
  | .e1 => 5003
  | .e2 => 6160
  | .e3 => 7981
  | .e4 => 9828

/-- Source: Portaria 150/2023 [corpo] art. 3 n.º 1 a) (vigor 2026-08-08). Monthly meal subsidy per pupil:
108,02 EUR. -/
def mealSubsidy : Cents := 10802

/-- Source: Portaria 150/2023 [corpo] art. 3 n.º 3-4 (vigor 2026-08-08). Transport (for pupils who need it) and
meal financing are computed by reference to the whole school year (`schoolYearMonths` is an input). -/
def yearSubsidies (needsTransport : Bool) (metres schoolYearMonths : Nat) : Cents :=
  (mealSubsidy + (if needsTransport then transportSubsidy (band metres) else 0)) * schoolYearMonths

theorem transport_not_monotone :
    transportSubsidy (band 3000) > transportSubsidy (band 8000) ∧
    transportSubsidy (band 3000) > transportSubsidy (band 13000) := by decide

theorem transport_boundary_readings_differ :
    transportSubsidy (band 8000) ≠ transportSubsidy (bandAlt 8000) ∧
    transportSubsidy (band 13000) ≠ transportSubsidy (bandAlt 13000) := by decide

theorem transport_escaloes_monotone (m n : Nat) (h0 : 3000 < m) (h : m ≤ n) :
    transportSubsidy (band m) ≤ transportSubsidy (band n) := by
  unfold band
  simp only [show ¬ m ≤ 3000 from by omega, show ¬ n ≤ 3000 from by omega, if_false]
  by_cases a1 : m - 3000 ≤ 5000 <;> by_cases a2 : m - 3000 ≤ 10000 <;> by_cases a3 : m - 3000 ≤ 15000 <;>
  by_cases b1 : n - 3000 ≤ 5000 <;> by_cases b2 : n - 3000 ≤ 10000 <;> by_cases b3 : n - 3000 ≤ 15000 <;>
  simp [a1, a2, a3, b1, b2, b3, transportSubsidy] <;> omega

/-! ## Portaria 164/2023 art. 1 -/

/-- Source: Portaria 164/2023 [corpo] art. 1 (vigor 1900-01-01). For 2023 only, the deadlines of Portaria 79/2022
art. 10 n.º 11 and art. 11 n.º 10 b) run until 31 December 2023; other years keep the original deadline. -/
def extendedDeadline (year : Nat) (original : Date) : Date :=
  if year = 2023 then ⟨2023, 12, 31⟩ else original

/-! ## Portaria 439/2023 [anexo] art. 1 -/

/-- Source: Portaria 439/2023 [anexo] art. 1 n.º 3-8 (vigor 1900-01-01). Lawful configuration: at most 27 núcleos
including the 8 created by n.º 3 and 4, at most 4 áreas, project teams within the DL 140/2013 limit (parameter). -/
def adcStructureValid (nucleos areas teams teamLimit : Nat) : Bool :=
  decide (8 ≤ nucleos ∧ nucleos ≤ 27) && decide (areas ≤ 4) && decide (teams ≤ teamLimit)

theorem adc_discretionary_nucleos (n a t l : Nat) (h : adcStructureValid n a t l = true) : n - 8 ≤ 19 := by
  simp [adcStructureValid] at h; omega

/-! ## Portaria 374/2023 [anexo] art. 1 -/

/-- Source: Portaria 374/2023 [anexo] art. 1 (vigor 1900-01-01). Pre-packaged products with nominal quantity from
5 g or 5 mL to 10 kg or 10 L (quantity in g or mL) fall under the regulation. -/
def prepackagedInScope (nominalGramsOrMl : Nat) : Bool := decide (5 ≤ nominalGramsOrMl ∧ nominalGramsOrMl ≤ 10000)

end Law.Acts.Varios.P2075
