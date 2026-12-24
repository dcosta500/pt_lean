import Law.Common
import Law.Prazos.Counting
import Law.Prazos.Auxiliares

/-!
# DL 102/2010 (ambient air quality), batch 007: definitions, assessment regimes, sampling points,
# data archiving, implementation programmes, road sand/salt, reporting deadlines

## Articles formalized
DL 102/2010 [decreto] arts. 2 a) («aglomeração»), 5 (five-yearly review of zones), 7 (assessment regime for SO₂,
NO₂/NOₓ, PM, Pb, benzene, CO), 8 (ozone assessment), 9 (assessment regime for As, Cd, Ni, B(a)P), 12 (reduction of
sampling points up to 50 %), 13 (ozone sampling points), 15 (private stations' data-quality requirements, 10-year
archive), 27 (six-month deadline for implementation programmes; approving organ of municipal measures), 32 (air
quality plan only for non road-sand/salt sources), 34 n.º 4 (annual report), 35 n.ºs 1, 4 (CCDR → APA deadlines),
36 (APA → Commission deadlines; data definitive unless marked provisional).

Triaged: art. 10 (organisational), art. 18 (reference-only: every value is in annexes xii–xv).

## Modelling choices and readings
* Art. 2 a): density "superior a 500 hab/km2" is decided exactly from population and area in hectares
  (pop / (ha/100) > 500 ⇔ pop > 5·ha). "entre os 250 000 e os 50 000" is read inclusively.
* Arts. 7 and 9: the band of a zone (above LSA / between / below LIA) is computed from a representative level and
  the two thresholds (the five-year aggregation of annex iii part B / annex xviii part B is not in the text: the
  level is an input). "excedam" LSA is strict (>), "inferiores ao" LIA is strict (<), so a level equal to either
  threshold falls in the middle band. Method sufficiency per band: above LSA fixed measurements are required;
  in the middle band some measurement (fixed or indicative) combined with modelling (read with definition n):
  only below the LIA may modelling/objective estimation be used alone); below LIA any method. Under this reading
  arts. 7 n.º 3 and 9 n.º 3 coincide (`art7_eq_art9`), although art. 9 a) words the middle band as mandatory
  "medição" while art. 7 b) says "pode": a drafting difference, noted, not a finding.
* Review "pelo menos de cinco em cinco anos ... desde que antes desse período não se verifiquem alterações
  significativas": review is due at five years, or earlier on a significant change (`Bool` input).
* Art. 8 and art. 13 n.º 4 are complementary when five years of data exist (`art8_art13_complementary`).
  Art. 8 n.º 2: with fewer than five years of data, the CCDR "podem" combine short campaigns; their outcome is a
  `Bool` input.
* Art. 12: "reduzido no máximo até 50 %" ⇒ the reduced number is at least ⌈total/2⌉.
* Art. 13 n.º 1 c): "um ponto por cada dois milhões de habitantes ou ... por cada 50 000 km2": the ceiling
  reading (a started block counts) is used; the floor reading differs (e.g. 3 000 000 inhabitants: 2 vs 1,
  `art13_readings_differ`). This is a note: the directive annex (not in the DB) settles it.
* Art. 15 n.º 8: "não inferior a 10 anos" has no stated start; the period is counted from a given date (the data
  date) with CC 279 c) month arithmetic (`Law.Prazos.addMonths`).
* Art. 36 n.º 1 "nove meses após o final de cada ano" is read as a deadline (end of year + 9 months = 30 Sep);
  n.º 2 "o mais tardar num prazo de dois anos após o final do ano" = 31 Dec of year + 2.
* Reporting chain (`reporting_chain_2010_2060`): for these years, CCDR data (31 Mar) precede the APA
  transmission to the
  Commission (30 Sep), which precedes the APA annual report (31 Dec); the 30 Nov CCDR forecast precedes the
  31 Dec APA forecast.
* Arts. 34 to 36: the fixed dates and the periods after the end of a year pass from a Sunday or
  holiday to the next working day (Código Civil, art. 279 e), `passaFim`).
* The periods of months from a variable day, arts. 27 n.º 1 and 36 n.º 4, end in the same way. The
  other reading (Código do Procedimento Administrativo, art. 87 f)): the end passes from a Saturday
  too.

## Findings
None.

## Left out
Art. 2 other definitions (purely descriptive); art. 7 n.º 4, art. 9 n.ºs 4–6, art. 13 n.º 5, art. 15 n.ºs 1–4, 7,
art. 27 n.ºs 2, 4–5, art. 34 n.ºs 1–3, 5–7, art. 35 n.ºs 2–3 (competences and information content, nothing to
decide). Art. 18 n.º 1 lists CO though its title does not (noted only).
-/

namespace Law.Acts.DL_102_2010.P007

open Law
open Law.Prazos (passaFim)

/-! ## Art. 2 a) — agglomeration -/

/-- Source: DL 102/2010 [decreto] art. 2 a) (vigor 2017-05-11). «Aglomeração»: more than 250 000 inhabitants, or
between 50 000 and 250 000 with density above 500 hab/km² (area in hectares). -/
def isAgglomeration (pop areaHa : Nat) : Bool :=
  pop > 250000 || (50000 ≤ pop && pop ≤ 250000 && pop > 5 * areaHa)

/-- Below 50 000 inhabitants a zone is never an agglomeration, whatever its density. -/
theorem agglomeration_floor (pop areaHa : Nat) (h : pop < 50000) : isAgglomeration pop areaHa = false := by
  simp [isAgglomeration]; omega

/-- For a fixed area, adding inhabitants never removes agglomeration status (no gap at 250 000). -/
theorem agglomeration_mono (p q a : Nat) (hpq : p ≤ q) (h : isAgglomeration p a = true) :
    isAgglomeration q a = true := by
  simp [isAgglomeration] at *; omega

/-! ## Art. 5 — review of zones -/

/-- Source: DL 102/2010 [decreto] art. 5 n.º 2 (vigor 1900-01-01). The delimitation of zones and agglomerations is
revised every five years: the next revision year after a revision in `last`. -/
def zoneRevisionYear (last : Nat) : Nat := last + 5

/-! ## Arts. 7 and 9 — assessment regimes -/

inductive Band | aboveUpper | between | belowLower
  deriving DecidableEq, Repr

/-- Position of a level relative to the upper (LSA) and lower (LIA) assessment thresholds: "excedam" the LSA is
strict, "inferiores ao" LIA is strict; equality falls in the middle band. -/
def band (level lsa lia : Nat) : Band :=
  if level > lsa then .aboveUpper else if level < lia then .belowLower else .between

structure Methods where
  fixed : Bool
  indicative : Bool
  modelling : Bool
  objectiveEstimation : Bool

/-- Source: DL 102/2010 [decreto] art. 7 n.º 3 a)–c) (vigor 1900-01-01). Methods sufficient per band: above LSA,
fixed measurements (optionally complemented); between, measurements combined with modelling/indicative; below
LIA, modelling or objective estimation alone suffice. -/
def sufficient7 : Band → Methods → Bool
  | .aboveUpper, m => m.fixed
  | .between, m => m.fixed || m.indicative
  | .belowLower, m => m.fixed || m.indicative || m.modelling || m.objectiveEstimation

/-- Source: DL 102/2010 [decreto] art. 9 n.º 3 a)–d) (vigor 1900-01-01). As, Cd, Ni, B(a)P: measurement mandatory
between and above the thresholds (fixed above LSA; combination incl. indicative between); below LIA modelling
or objective estimation alone. -/
def sufficient9 : Band → Methods → Bool
  | .aboveUpper, m => m.fixed
  | .between, m => m.fixed || m.indicative
  | .belowLower, m => m.fixed || m.indicative || m.modelling || m.objectiveEstimation

/-- Source: DL 102/2010 [decreto] art. 7 n.ºs 1–2 (vigor 1900-01-01). The regime (based on the last five years) is
reviewed at least every five years, earlier if relevant activities change significantly. -/
def regimeReviewDue7 (lastReview now : Nat) (significantChange : Bool) : Bool :=
  significantChange || now ≥ lastReview + 5

/-- Source: DL 102/2010 [decreto] art. 9 n.ºs 1–2 (vigor 1900-01-01). Same five-yearly review for As, Cd, Ni,
B(a)P. -/
def regimeReviewDue9 (lastReview now : Nat) (significantChange : Bool) : Bool :=
  significantChange || now ≥ lastReview + 5

/-- Under the reading above the two regimes coincide. -/
theorem art7_eq_art9 (b : Band) (m : Methods) : sufficient7 b m = sufficient9 b m := by
  cases b <;> rfl

/-- What suffices in a higher band suffices in every lower band. -/
theorem sufficient7_mono (m : Methods) :
    (sufficient7 .aboveUpper m = true → sufficient7 .between m = true) ∧
    (sufficient7 .between m = true → sufficient7 .belowLower m = true) := by
  cases m with
  | mk f i mo o => cases f <;> cases i <;> cases mo <;> cases o <;> decide

/-- Modelling/objective estimation alone suffice only below the LIA. -/
theorem modelling_only_below (b : Band) (lsa lia lvl : Nat) (hb : band lvl lsa lia = b) :
    sufficient7 b ⟨false, false, true, true⟩ = true ↔ lvl < lia ∧ ¬ lvl > lsa := by
  subst hb; unfold band
  by_cases h1 : lvl > lsa <;> by_cases h2 : lvl < lia <;> simp [h1, h2, sufficient7]

/-! ## Art. 8 and art. 13 n.º 4 — ozone -/

/-- Source: DL 102/2010 [decreto] art. 8 n.ºs 1–2 (vigor 1900-01-01). Fixed measurements of ozone are required if
the long-term objective was exceeded in at least one of the last five years of measurements (`exc k`: exceeded
`k+1` years ago); with fewer than five years of data, short campaigns combined with inventories/modelling
(`campaignExceeds`) may establish the exceedance. -/
def ozoneFixedRequired (yearsOfData : Nat) (exc : Nat → Bool) (campaignExceeds : Bool) : Bool :=
  (List.range (min 5 yearsOfData)).any exc || (decide (yearsOfData < 5) && campaignExceeds)

/-- Source: DL 102/2010 [decreto] art. 13 n.º 4 (vigor 1900-01-01). Concentrations below the long-term objective in
each of the five previous years: number of fixed points set by annex x part B. -/
def ozoneReducedRegime (exc : Nat → Bool) : Bool :=
  (List.range 5).all (fun k => !exc k)

/-- With five years of data, exactly one of art. 8 n.º 1 and art. 13 n.º 4 applies. -/
theorem art8_art13_complementary (n : Nat) (hn : 5 ≤ n) (exc : Nat → Bool) (c : Bool) :
    ozoneFixedRequired n exc c = !ozoneReducedRegime exc := by
  have : min 5 n = 5 := by omega
  simp only [ozoneFixedRequired, ozoneReducedRegime, this]
  have h5 : decide (n < 5) = false := by simp; omega
  rw [h5]
  simp [List.range_succ, List.any, List.all]

/-! ## Art. 12 — reduction of sampling points -/

/-- Source: DL 102/2010 [decreto] art. 12 (vigor 1900-01-01). Where fixed data are complemented by modelling or
indicative measurements and conditions a)–c) hold, the number of points of annex vi part A may be reduced by at
most 50 %, i.e. to no fewer than ⌈total/2⌉. -/
def reductionOk12 (total reduced : Nat) (complemented a b c : Bool) : Bool :=
  if reduced ≥ total then true
  else complemented && a && b && c && decide (reduced ≥ total - total / 2)

theorem reduction12_floor (t r : Nat) (co a b c : Bool) (h : reductionOk12 t r co a b c = true) :
    2 * r ≥ t := by
  unfold reductionOk12 at h
  split at h
  · omega
  · simp at h; omega

/-! ## Art. 13 n.ºs 1 c), 2 — ozone points -/

def ceilDiv (a b : Nat) : Nat := (a + b - 1) / b

/-- Source: DL 102/2010 [decreto] art. 13 n.º 1 c) (vigor 1900-01-01). In the reduced case at least one point per
two million inhabitants or per 50 000 km², whichever gives more, and never fewer than one per zone (ceiling
reading: a started block counts). -/
def minOzonePoints (pop areaKm2 : Nat) : Nat :=
  max 1 (max (ceilDiv pop 2000000) (ceilDiv areaKm2 50000))

/-- Floor reading of the same clause ("por cada" complete block). -/
def minOzonePointsFloor (pop areaKm2 : Nat) : Nat :=
  max 1 (max (pop / 2000000) (areaKm2 / 50000))

theorem art13_readings_differ : minOzonePoints 3000000 0 = 2 ∧ minOzonePointsFloor 3000000 0 = 1 := by decide

theorem minOzonePoints_pos (p a : Nat) : 1 ≤ minOzonePoints p a := by
  unfold minOzonePoints; omega

/-- Source: DL 102/2010 [decreto] art. 13 n.º 2 (vigor 1900-01-01). NO₂ is measured in at least 50 % of the ozone
sampling points of annex x part A. -/
def no2CoverageOk (ozonePoints no2Points : Nat) : Bool := decide (2 * no2Points ≥ ozonePoints)

/-! ## Art. 15 — private stations, archive -/

inductive QualityReq | full | indicativeOnly
  deriving DecidableEq, Repr

/-- Source: DL 102/2010 [decreto] art. 15 n.ºs 5–6 (vigor 2015-03-28). Private stations required by a licensing
condition meet all data-quality requirements of annexes II and XXI; other private stations meet at least the
indicative-measurement objectives. -/
def privateStationReq (requiredByLicence : Bool) : QualityReq :=
  if requiredByLicence then .full else .indicativeOnly

/-- Source: DL 102/2010 [decreto] art. 15 n.º 6 (vigor 2015-03-28). Data of non-licensed private stations must be
validated whenever disseminated or made available. -/
def validationRequired (requiredByLicence disseminated : Bool) : Bool := !requiredByLicence && disseminated

/-- Source: DL 102/2010 [decreto] art. 15 n.º 8 (vigor 2015-03-28). Air quality data and QA/QC documentation are
kept for no less than 10 years: earliest date on which they may be discarded. -/
def archiveUntil (dataDate : Date) : Date := Law.Prazos.addMonths dataDate 120

/-- The archive period is exactly ten calendar years. -/
theorem archiveUntil_year (t : Date) (hm : 1 ≤ t.m) (hm' : t.m ≤ 12) : (archiveUntil t).y = t.y + 10 ∧
    (archiveUntil t).m = t.m := by
  simp only [archiveUntil, Law.Prazos.addMonths]
  constructor <;> omega

/-! ## Art. 27 — implementation programmes -/

/-- Source: DL 102/2010 [decreto] art. 27 n.º 1 (vigor 1900-01-01). The CCDR submit the proposed implementation
programme within six months of the publication of the portaria approving the air quality plan. -/
def programmeDeadline (portariaPublished : Date) : Date :=
  passaFim (Law.Prazos.addMonths portariaPublished 6)

/-- Six months from 15 May 2026 end on Sunday, 15 November. -/
example : programmeDeadline ⟨2026, 5, 15⟩ = ⟨2026, 11, 16⟩ := by decide +kernel

inductive MeasureOwner | municipal | supramunicipal | other
  deriving DecidableEq, Repr

inductive Approver | camaraMunicipal | associationExecutive | none
  deriving DecidableEq, Repr

/-- Source: DL 102/2010 [decreto] art. 27 n.º 3 (vigor 1900-01-01). Measures under municipal responsibility need
prior approval by the câmara municipal, or by the executive organ of the association of municipalities when
supramunicipal. -/
def priorApprover : MeasureOwner → Approver
  | .municipal => .camaraMunicipal
  | .supramunicipal => .associationExecutive
  | .other => .none

/-! ## Art. 32 — road sand/salt -/

/-- Source: DL 102/2010 [decreto] art. 32 n.ºs 1, 3 (vigor 1900-01-01). For zones listed as exceeding the PM₁₀
limits because of winter road sand/salt, an art. 25 air quality plan is drawn up only if the exceedance results
from other PM₁₀ sources. -/
def airQualityPlanRequired (exceeds listedRoadSandSalt otherSources : Bool) : Bool :=
  exceeds && (!listedRoadSandSalt || otherSources)

theorem roadSalt_only_no_plan : airQualityPlanRequired true true false = false := rfl

/-! ## Arts. 34–36 — reporting deadlines (for data of year `y`) -/

/-- Source: DL 102/2010 [decreto] art. 34 n.º 4 (vigor 2015-03-28). APA annual report by the end of the year after
the assessed year. -/
def annualReportDeadline (y : Nat) : Date := passaFim ⟨y + 1, 12, 31⟩

/-- Source: DL 102/2010 [decreto] art. 35 n.º 1 (vigor 2015-03-28). CCDR send APA the previous year's information
by the end of the first quarter. -/
def ccdrAnnualDeadline (y : Nat) : Date := passaFim ⟨y + 1, 3, 31⟩

/-- 31 March 2024 is Easter Sunday. -/
example : ccdrAnnualDeadline 2023 = ⟨2024, 4, 1⟩ := by decide +kernel

/-- Source: DL 102/2010 [decreto] art. 35 n.º 4 (vigor 2015-03-28). CCDR send APA by 30 November of year `y` the
zones and assessment regime for year `y+1`. -/
def ccdrForecastDeadline (y : Nat) : Date := passaFim ⟨y, 11, 30⟩

/-- Source: DL 102/2010 [decreto] art. 36 n.º 1 (vigor 2017-05-11). APA transmits to the Commission nine months after
the end of each year. -/
def apaAnnualDeadline (y : Nat) : Date := passaFim (Law.Prazos.addMonths ⟨y, 12, 31⟩ 9)

/-- Source: DL 102/2010 [decreto] art. 36 n.º 2 (vigor 2017-05-11). Plans and programmes at the latest two years
after the end of the year of the first exceedance. -/
def plansDeadline (firstExceedanceYear : Nat) : Date :=
  passaFim (Law.Prazos.addMonths ⟨firstExceedanceYear, 12, 31⟩ 24)

/-- Source: DL 102/2010 [decreto] art. 36 n.º 3 (vigor 2017-05-11). APA transmits by 31 December of year `y` the
zones and regime for year `y+1`. -/
def apaForecastDeadline (y : Nat) : Date := passaFim ⟨y, 12, 31⟩

/-- Source: DL 102/2010 [decreto] art. 36 n.º 4 (vigor 2017-05-11). Annex iv section D information within three
months of receipt of the Commission's request. -/
def requestDeadline (received : Date) : Date := passaFim (Law.Prazos.addMonths received 3)

/-- Three months from 15 August 2026 end on Sunday, 15 November. -/
example : requestDeadline ⟨2026, 8, 15⟩ = ⟨2026, 11, 16⟩ := by decide +kernel

/-- Source: DL 102/2010 [decreto] art. 36 n.º 5 (vigor 2017-05-11). Transmitted data are definitive unless expressly
marked provisional. -/
def isDefinitive (markedProvisional : Bool) : Bool := !markedProvisional

theorem apaAnnualDeadline_eq (y : Nat) : apaAnnualDeadline y = passaFim ⟨y + 1, 9, 30⟩ := by
  simp [apaAnnualDeadline, Law.Prazos.addMonths, Date.daysInMonth]

theorem plansDeadline_eq (y : Nat) : plansDeadline y = passaFim ⟨y + 2, 12, 31⟩ := by
  simp [plansDeadline, Law.Prazos.addMonths, Date.daysInMonth]

/-- The reporting chain is ordered for every year from 2010 to 2060. -/
theorem reporting_chain_2010_2060 : ∀ n ∈ List.range 51,
    ccdrAnnualDeadline (2010 + n) < apaAnnualDeadline (2010 + n) ∧
    apaAnnualDeadline (2010 + n) < annualReportDeadline (2010 + n) ∧
    ccdrForecastDeadline (2010 + n) < apaForecastDeadline (2010 + n) := by
  decide +kernel

end Law.Acts.DL_102_2010.P007
