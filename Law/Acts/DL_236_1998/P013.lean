import Law.Common
import Law.Prazos.Counting

/-!
# DL 236/98 (water quality) — quality norms, conformity checks, derogations, action plans and reports for
# surface, ground, drinking, fish and shellfish waters; discharge licences; groundwater and dangerous substances

## Validity
DL 243/2001 art. 24 revoked section III of chapter II (arts. 20 to 31, drinking water): «A secção
III do capítulo II do Decreto-Lei n.º 236/98, de 1 de Agosto, é revogada com a entrada em vigor do
presente diploma». That was on 2003-12-25 (its art. 25 n.º 1). Of the articles below, 22, 28, 29
and 30 are in that section and are formalized as they stood before; so is art. 27, which
`art27Applies` uses. The database still gives the text of these articles, and notes the revocation
only at the heading of the section. The other articles of this module are outside it.

## Articles formalized (`DL 236/1998 [decreto]`)
7, 8, 9, 10, 11, 14, 15, 16, 17, 22, 28, 29, 30, 35, 36, 38, 43, 44, 46, 65, 67.
Triaged: 3 (definitions).

## Modelling choices and readings
* A sample is recorded by its `breach`: how far the result lies beyond the normative value, in the parameter's own
  unit (0 = the sample complies). The direction of "beyond" (above a maximum, below a minimum such as dissolved
  oxygen) is folded into this number. Percentages are compared exactly in integers (`100·k ≥ p·n`).
* 8 n.º 3 c1)/16 n.º 3 c1): «desvio superior a 50 % do valor dos parâmetros» is read as `2·breach ≤ norm`; for the
  strict parameters (temperature, pH, dissolved oxygen, microbiological) no breach at all is tolerated. c2) and c3)
  (no danger to public health, no systematic deviation of consecutive samples) are `Bool` inputs about the year's
  deviations.
* 8 n.º 4: «não são tomados em consideração no cálculo das percentagens» is read as removing the excused samples from
  the count (reading A, `art8Conforms`). The other reading counts them as compliant (B, `art8ConformsB`); B is never
  stricter (`excusedReadingB_weaker`) and the two differ (`excusedReadings_differ`). With no countable sample the test
  is vacuously met.
* The monitoring year of 8/16/35 runs from 1 October to 30 September (`inMonitoringYear`).
* Day periods (7 n.º 6, 15 n.º 5, 29 n.º 4 b), 65 n.º 9) are plain calendar days added with `Date.addDays`: these
  articles give no counting rule. Month/year periods (reports in nine months, 5 and 6 years, 4-yearly review) use
  `Law.Prazos.addMonths`. "No mês seguinte" (8 n.º 5, 16 n.º 4) ends on the last day of the next month.
* 7 n.º 3/15 n.º 3: «não poderão ser menos rigorosos» compares a fixed value with the VMA in the parameter's
  direction (`Direction`). 7 n.º 4: a parameter with no value at all in annex I may be left without a value; one
  with a VMR or VMA must be given one (n.º 1). The VMR preference itself is judgment and not modelled.
* 9 n.º 1: the four cumulative conditions of the exception (express DRA authorization, exceptional circumstances, no
  viable alternative, treatment to annex VI) plus its frame in a management plan (n.º 2) are `Bool` inputs. 17 n.º 1
  has no "circunstâncias excepcionais" condition and accepts either the category treatment scheme or mixture.
* 10 n.º 1 d): depth in centimetres (`≤ 2000` = 20 m), renewal period in days, «ultrapasse um ano» read as
  `> 365` days.
* 22 n.º 4: «para a metade / a quarta parte» is rounded up (`Nat` ceiling) — the text gives no rounding; the floor
  reading is `reducedAnalysesFloor` and the two differ (`analysisRounding_differs`). The minimum of one analysis per
  year (n.º 5) is applied after the reduction.
* 28 n.º 3: consumption in litres per day (`> 10000` = more than 10 m³/day).
* 29 n.º 4 c) «imediatamente» is the day of the authorization; a) «um mês» uses `addMonths 1`.
* 35 n.º 3 a): «frequência da amostragem seja inferior a uma amostra por mês» is read as fewer than 12 samples in the
  12-month monitoring year.
* 65 n.º 8 is an outcome function; when there is danger to health or environment the article gives no rule
  (`otherRegime`).

## Findings
None.

## Notes (not findings)
* `art28n3_literal_empty`, on a revoked article (see Validity): 28 n.º 3 said that larger private
  supplies («servindo mais de 50 pessoas ou com consumos superiores a 10 m3/dia», or within a
  commercial/industrial/service activity) «deverão cumprir o disposto no artigo anterior». Depends
  on the reading of that reference. (A) Art. 27 n.º 1 commands «cada uma delas cumprirá, para as
  componentes do sistema pelas quais é responsável, todas as disposições da presente secção»; read
  with n.º 2 («procurarão cumprir as disposições constantes na presente secção»), the reference
  gives n.º 3 its content: larger private supplies comply with the whole section, with the
  adaptations a private supply needs, and the others only «procurarão». (B) Literal, as modelled:
  art. 27 only governs systems «sob a responsabilidade de duas ou mais entidades gestoras» and a
  private supply («sob responsabilidade particular», art. 3 1)) has no entidade gestora, so the
  binding duty of n.º 3 has no content and large private supplies are left with the soft
  «procurarão cumprir» of n.º 2, exactly like small ones. The defect existed only in B.
* For the strict parameters of 8/16 c1) the 5 %/10 % tolerance is illusory: conformity needs every sample to comply
  (`strict_needs_all_samples`). This mirrors the source design, not a defect.
* 35 n.º 3 a): «ou a sua totalidade, quando a frequência ... inferior a uma amostra por mês» is redundant: with fewer
  than 20 samples 95 % already means all of them (`ninetyfive_below_20_is_all`, `art35_low_frequency_redundant`).
* 16 has no counterpart to 8 n.º 4 (excused deviations from floods, catastrophes, exceptional weather), and 35 n.º 4
  excuses only floods and natural catastrophes, not exceptional weather (`art8_vs_art16_excuse`). Different regimes.
* 9 n.º 1 says «técnica ou economicamente viáveis», 17 n.º 1 «técnica e economicamente viáveis»; both are judgment
  inputs here.
* 29 n.º 2/3 allow raising the VMA of annex VI without n.º 1's carve-out for toxic and microbiological parameters
  (`art29_emergency_reaches_toxic`); the only limit is «risco inaceitável para a saúde pública».
* 43 n.º 1 cites «a norma de qualidade fixada nos termos do número anterior» (it is the previous article); harmless.
  16 n.º 5 «0,1 (mi)g/1» is µg/l (DB rendering). 67 n.º 1's absolute ban on direct discharge is qualified by n.º 4 and
  n.º 7 (which expressly speaks of a direct discharge «autorizada de acordo com os n.os 2 e 4»).

## Left out
Communications and recipients (7 n.º 2, 8 n.º 6, 9 n.º 3, 10 n.º 4–6, 11 n.º 1, 22 n.º 1 a)–e), n.º 6, 29 n.º 5–6,
35 n.º 6, 43 n.º 5, 65 n.º 10, 67 n.º 6–7 content); sampling methods and annexes (8 n.º 1–2, 16 n.º 1–2, 22 n.º 2–3,
35 n.º 1–2, n.º 5 (annex XII table), 43 n.º 1, n.º 3 first part); 44 n.º 1 (judgment); 65 n.º 2–4 (where the norm
is measured); 67 n.º 3, n.º 6.
-/

namespace Law.Acts.DL_236_1998.P013

open Law

/-! ## Shared helpers -/

/-- Last day of the month after month `m` of year `y`. -/
def endOfNextMonth (y m : Nat) : Date :=
  let y' := if m ≥ 12 then y + 1 else y
  let m' := if m ≥ 12 then 1 else m + 1
  ⟨y', m', Date.daysInMonth y' m'⟩

/-- The 1 October – 30 September monitoring year starting in year `y`. -/
def inMonitoringYear (y : Nat) (d : Date) : Bool :=
  decide ((⟨y, 10, 1⟩ : Date) ≤ d) && decide (d ≤ (⟨y + 1, 9, 30⟩ : Date))

/-- The monitoring year a date belongs to. -/
def monitoringYearOf (d : Date) : Nat := if d.m ≥ 10 then d.y else d.y - 1

theorem daysInMonth_le_31 (y m : Nat) : Date.daysInMonth y m ≤ 31 := by
  unfold Date.daysInMonth; split <;> (try split) <;> omega

/-- Every valid date (from year 1) lies in exactly the monitoring year `monitoringYearOf`. -/
theorem monitoringYear_covers (d : Date) (hv : d.valid = true) (hy : 1 ≤ d.y) :
    inMonitoringYear (monitoringYearOf d) d = true := by
  have h31 := daysInMonth_le_31 d.y d.m
  have h9 : d.m = 9 → Date.daysInMonth d.y d.m = 30 := by intro h; rw [h]; rfl
  simp [Date.valid] at hv
  unfold inMonitoringYear monitoringYearOf
  have k1 : ∀ a b : Date, decide (a ≤ b) = decide (a.key ≤ b.key) := fun _ _ => rfl
  simp only [k1, Date.key, Bool.and_eq_true, decide_eq_true_eq]
  split <;> omega

/-- A sample result: `breach` is how far it lies beyond the normative value, in the parameter's unit
(0 = complies); `naturalCause` marks a deviation due to floods, natural catastrophes or exceptional weather. -/
structure Sample where
  breach : Nat
  naturalCause : Bool := false
  deriving Repr, DecidableEq

/-- A quality parameter: normative value, whether its value follows a «VMA» column, and whether it is one of the
strict parameters (temperature, pH, dissolved oxygen, microbiological). -/
structure Param where
  norm : Nat
  vmaColumn : Bool
  strict : Bool
  deriving Repr, DecidableEq

def complies (s : Sample) : Bool := s.breach == 0

/-- Source: DL 236/1998 [decreto] art. 8 n.º 3 c1) (vigor 1900-01-01). A non-compliant sample may deviate by at most
50 % of the parameter's value; strict parameters may not deviate at all. -/
def c1ok (p : Param) (s : Sample) : Bool :=
  if p.strict then s.breach == 0 else decide (2 * s.breach ≤ p.norm)

/-- Source: DL 236/1998 [decreto] art. 8 n.º 3 a), b) (vigor 1900-01-01). 95 % for parameters following the «VMA»
columns, 90 % otherwise. -/
def requiredPct (p : Param) : Nat := if p.vmaColumn then 95 else 90

/-- The common conformity test of 8 n.º 3 / 16 n.º 3 over a list of counted samples. -/
def conformsCore (p : Param) (healthDanger systematicDeviation : Bool) (ss : List Sample) : Bool :=
  decide (requiredPct p * ss.length ≤ 100 * (ss.filter complies).length)
    && ss.all (c1ok p) && !healthDanger && !systematicDeviation

/-! ## Art. 7, 15 — quality norms -/

/-- Whether a parameter's limit is a maximum (most) or a minimum (e.g. dissolved oxygen). -/
inductive Direction | upper | lower
  deriving DecidableEq, Repr

/-- A fixed value at least as rigorous as the reference value. -/
def atLeastAsStrict : Direction → Nat → Nat → Bool
  | .upper, fixed, ref => decide (fixed ≤ ref)
  | .lower, fixed, ref => decide (ref ≤ fixed)

/-- Source: DL 236/1998 [decreto] art. 7 n.º 1, n.º 3, n.º 4 (vigor 1900-01-01). A surface-water norm value is valid:
a parameter with a VMR or VMA in annex I must get a value, which may not be less rigorous than the VMA of its
category; a parameter with no value in annex I may be left without one. -/
def art7ValueValid (dir : Direction) (vmr vma fixed : Option Nat) : Bool :=
  match fixed with
  | none => vmr.isNone && vma.isNone
  | some f => match vma with
    | none => true
    | some v => atLeastAsStrict dir f v

/-- Source: DL 236/1998 [decreto] art. 7 n.º 6 (vigor 1900-01-01). The DRA tells the INAG of a fixed or revised
surface-water norm within 15 days. -/
def art7NoticeDeadline (fixedOn : Date) : Date := fixedOn.addDays 15

/-- Source: DL 236/1998 [decreto] art. 15 n.º 1, n.º 3, n.º 4 (vigor 1900-01-01). A groundwater norm value: same test,
always against the VMA of category A1 of surface fresh water. -/
def art15ValueValid (dir : Direction) (vmrA1 vmaA1 fixed : Option Nat) : Bool :=
  art7ValueValid dir vmrA1 vmaA1 fixed

/-- Source: DL 236/1998 [decreto] art. 15 n.º 5 (vigor 1900-01-01). The DRA tells the INAG of a fixed or revised
groundwater norm within 15 days. -/
def art15NoticeDeadline (fixedOn : Date) : Date := fixedOn.addDays 15

/-- 7 n.º 5: a stricter value set by the DRA is still valid under n.º 3. -/
theorem art7_stricter_stays_valid (dir : Direction) (vmr : Option Nat) (v f g : Nat)
    (hf : art7ValueValid dir vmr (some v) (some f) = true) (hg : atLeastAsStrict dir g f = true) :
    art7ValueValid dir vmr (some v) (some g) = true := by
  cases dir <;> simp [art7ValueValid, atLeastAsStrict] at * <;> omega

/-! ## Art. 8, 16 — conformity of surface and ground water -/

/-- Source: DL 236/1998 [decreto] art. 8 n.º 3, n.º 4 (vigor 1900-01-01). Surface water conforms over the monitoring
year: samples with naturally caused deviations are left out of the count (reading A), and the rest pass
`conformsCore`. -/
def art8Conforms (p : Param) (healthDanger systematicDeviation : Bool) (ss : List Sample) : Bool :=
  conformsCore p healthDanger systematicDeviation (ss.filter (fun s => !s.naturalCause))

/-- Reading B of 8 n.º 4: naturally caused deviations count as compliant samples. -/
def art8ConformsB (p : Param) (healthDanger systematicDeviation : Bool) (ss : List Sample) : Bool :=
  conformsCore p healthDanger systematicDeviation
    (ss.map (fun s => if s.naturalCause then { s with breach := 0 } else s))

/-- Source: DL 236/1998 [decreto] art. 16 n.º 3 (vigor 1900-01-01). Groundwater conforms over the monitoring year:
the same test, with no excuse for natural causes. -/
def art16Conforms (p : Param) (healthDanger systematicDeviation : Bool) (ss : List Sample) : Bool :=
  conformsCore p healthDanger systematicDeviation ss

/-- Source: DL 236/1998 [decreto] art. 8 n.º 5 (vigor 1900-01-01). Results for month `m` of year `y` go to the
entidades gestoras and the DRS in the following month. -/
def art8ResultsDeadline (y m : Nat) : Date := endOfNextMonth y m

/-- Source: DL 236/1998 [decreto] art. 16 n.º 4 (vigor 1900-01-01). Groundwater results likewise in the following
month. -/
def art16ResultsDeadline (y m : Nat) : Date := endOfNextMonth y m

/-- Source: DL 236/1998 [decreto] art. 16 n.º 5 (vigor 1900-01-01). Total pesticides above 0,1 µg/l (100 ng/l) must be
reported to the DGPC. -/
def art16PesticideAlert (pesticidesNgPerL : Nat) : Bool := decide (pesticidesNgPerL > 100)

/-- For strict parameters, conformity requires every counted sample to comply. -/
theorem strict_needs_all_samples (p : Param) (hs : p.strict = true) (d c : Bool) (ss : List Sample)
    (h : conformsCore p d c ss = true) : ∀ s ∈ ss, s.breach = 0 := by
  intro s hm
  simp only [conformsCore, Bool.and_eq_true, List.all_eq_true] at h
  have := h.1.1.2 s hm
  simp [c1ok, hs] at this
  exact this

/-- The arithmetic behind reading B being weaker: dropping `e` excused samples (A) passing implies counting them as
compliant (B) passes. -/
theorem excusedReadingB_weaker (pct k e n : Nat) (hk : k + e ≤ n) (hp : pct ≤ 100)
    (hA : pct * (n - e) ≤ 100 * k) : pct * n ≤ 100 * (k + e) := by
  have : pct * n = pct * (n - e) + pct * e := by
    rw [← Nat.mul_add]; congr 1; omega
  have : pct * e ≤ 100 * e := Nat.mul_le_mul_right e hp
  omega

/-- 20 samples, 10 excused by a flood, 1 of the other 10 fails (within 50 %): A rejects (9/10 < 95 %), B accepts
(19/20 = 95 %). -/
theorem excusedReadings_differ :
    let p : Param := ⟨10, true, false⟩
    let ss := List.replicate 10 ({ breach := 3, naturalCause := true } : Sample) ++
      ({ breach := 3 } : Sample) :: List.replicate 9 ({ breach := 0 } : Sample)
    art8Conforms p false false ss = false ∧ art8ConformsB p false false ss = true := by
  decide

/-- The same flood-hit series passes as surface water (art. 8) and fails as groundwater (art. 16). -/
theorem art8_vs_art16_excuse :
    let p : Param := ⟨10, true, false⟩
    let ss := List.replicate 5 ({ breach := 3, naturalCause := true } : Sample) ++
      List.replicate 15 ({ breach := 0 } : Sample)
    art8Conforms p false false ss = true ∧ art16Conforms p false false ss = false := by
  decide

/-! ## Art. 9, 14, 17 — use of water below the required category -/

/-- Surface-water categories of annex I, best first, or below A3. -/
inductive Category | A1 | A2 | A3 | belowA3
  deriving DecidableEq, Repr

/-- Source: DL 236/1998 [decreto] art. 9 n.º 1, n.º 2 (vigor 1900-01-01). Surface water may be used to produce
drinking water if it is of category A3 or better; below A3 only with express DRA authorization, exceptional
circumstances, no viable alternative, treatment (possibly mixture) to annex VI, within a management plan. -/
def art9UseAllowed (c : Category) (draAuthorized exceptional noAlternative treatedToAnnexVI inPlan : Bool) : Bool :=
  c != .belowA3 || (draAuthorized && exceptional && noAlternative && treatedToAnnexVI && inPlan)

/-- Source: DL 236/1998 [decreto] art. 14 n.º 2 (vigor 1900-01-01). Groundwater is apt as a source of drinking water
iff its quality is at least that of category A1. -/
def art14Apt (c : Category) : Bool := c == .A1

/-- Source: DL 236/1998 [decreto] art. 17 n.º 1, n.º 2 (vigor 1900-01-01). Groundwater below A1 may be used only with
express authorization, no viable alternative, and either the annex II scheme of its category or a mixture that makes
the distributed water conform to annex VI, within a management plan. -/
def art17UseAllowed (c : Category) (authorized noAlternative categoryTreatment mixtureConforms inPlan : Bool) :
    Bool :=
  art14Apt c || (authorized && noAlternative && (categoryTreatment || mixtureConforms) && inPlan)

/-- Source: DL 236/1998 [decreto] art. 17 n.º 3, n.º 4 (vigor 1900-01-01). An action plan is required for non-apt
groundwater unless the breach of the A1 limits is due to natural enrichment confirmed by the IGM. -/
def art17PlanRequired (c : Category) (naturalEnrichmentConfirmedByIGM : Bool) : Bool :=
  !art14Apt c && !naturalEnrichmentConfirmedByIGM

/-- A2/A3 water is freely usable from a surface source but needs the exception from a groundwater source. -/
theorem a2_surface_free_ground_exception :
    art9UseAllowed .A2 false false false false false = true ∧
    art17UseAllowed .A2 false false false false false = false := by decide

/-! ## Art. 10 — derogations for surface water -/

/-- Source: DL 236/1998 [decreto] art. 10 n.º 1 a)–d) (vigor 1900-01-01). A ground for derogation: floods or natural
catastrophes; exceptional weather or geography with breaches only in (O) parameters; natural enrichment beyond the
A1–A3 limits; shallow near-stagnant lakes (depth ≤ 20 m, renewal over a year, not receiving wastewater) with breaches
only in (*) parameters. -/
def art10Ground (floods exceptionalMetGeo onlyOParams naturalEnrichment : Bool)
    (lakeDepthCm renewalDays : Option Nat) (receivesWastewater onlyStarParams : Bool) : Bool :=
  floods || (exceptionalMetGeo && onlyOParams) || naturalEnrichment ||
    (match lakeDepthCm, renewalDays with
     | some dep, some ren => decide (dep ≤ 2000) && decide (ren > 365) && !receivesWastewater && onlyStarParams
     | _, _ => false)

/-- Source: DL 236/1998 [decreto] art. 10 n.º 2, n.º 3 (vigor 1900-01-01). The derogation applies when a ground
exists, the SNPC (floods) or IM (weather) confirms it where required, and the DRS grants it. -/
def art10Derogation (floods exceptionalMetGeo onlyOParams naturalEnrichment : Bool)
    (lakeDepthCm renewalDays : Option Nat) (receivesWastewater onlyStarParams : Bool)
    (snpcConfirms imConfirms drsGrants : Bool) : Bool :=
  let viaOther := naturalEnrichment ||
    (match lakeDepthCm, renewalDays with
     | some dep, some ren => decide (dep ≤ 2000) && decide (ren > 365) && !receivesWastewater && onlyStarParams
     | _, _ => false)
  drsGrants && ((floods && snpcConfirms) || (exceptionalMetGeo && onlyOParams && imConfirms) || viaOther)

/-- A confirmed and granted derogation always rests on a ground of n.º 1. -/
theorem art10_derogation_has_ground (a b o n : Bool) (dep ren : Option Nat) (w s x y g : Bool)
    (h : art10Derogation a b o n dep ren w s x y g = true) : art10Ground a b o n dep ren w s = true := by
  revert h
  cases a <;> cases b <;> cases o <;> cases n <;> cases g <;> cases x <;> cases y <;>
    simp [art10Derogation, art10Ground]

/-- d) never covers a lake receiving wastewater, whatever its depth and renewal. -/
theorem art10d_no_wastewater_lake (dep ren : Nat) (s : Bool) :
    art10Ground false false false false (some dep) (some ren) true s = false := by
  simp [art10Ground]

/-! ## Art. 11, 30, 38, 46 — annual technical reports -/

/-- Source: DL 236/1998 [decreto] art. 11 n.º 2 (vigor 1900-01-01). The surface-water report is due nine months after
the end of the period it covers. -/
def art11ReportDeadline (periodEnd : Date) : Date := Law.Prazos.addMonths periodEnd 9

/-- Source: DL 236/1998 [decreto] art. 30 n.º 2 (vigor 1900-01-01). The drinking-water report is due nine months after
the end of the period it covers. -/
def art30ReportDeadline (periodEnd : Date) : Date := Law.Prazos.addMonths periodEnd 9

/-- Source: DL 236/1998 [decreto] art. 38 n.º 2 (vigor 1900-01-01). The fish-water report is due nine months after the
end of the period it covers. -/
def art38ReportDeadline (periodEnd : Date) : Date := Law.Prazos.addMonths periodEnd 9

/-- Source: DL 236/1998 [decreto] art. 46 n.º 2 (vigor 1900-01-01). The shellfish-water report is due nine months
after the end of the period it covers. -/
def art46ReportDeadline (periodEnd : Date) : Date := Law.Prazos.addMonths periodEnd 9

/-- A monitoring year ending 30 September gives a report deadline of 30 June. -/
example : art11ReportDeadline ⟨2025, 9, 30⟩ = ⟨2026, 6, 30⟩ := by decide

/-! ## Art. 22 — drinking water: reduced analyses and reporting -/

/-- Origin of the water supplied. -/
inductive Origin | surface | underground
  deriving DecidableEq, Repr

/-- Source: DL 236/1998 [decreto] art. 22 n.º 4, n.º 5 (vigor 1900-01-01). The health authority may reduce the number
of analyses, on the entity's request, after three years of conformity with constant and significantly better results
and no degradation factor; never for systems serving fewer than 5000 inhabitants. -/
def art22ReductionEligible (threeYearsConform significantlyBetter noDegradationFactor requested : Bool)
    (inhabitants : Nat) : Bool :=
  threeYearsConform && significantlyBetter && noDegradationFactor && requested && decide (inhabitants ≥ 5000)

/-- Source: DL 236/1998 [decreto] art. 22 n.º 4 a), b), n.º 5 (vigor 1900-01-01). Analyses per year after the reduction:
half (surface) or a quarter (underground), rounded up, microbiological parameters unchanged, never fewer than one. -/
def reducedAnalyses (base : Nat) (o : Origin) (microbiological : Bool) : Nat :=
  let r := if microbiological then base else
    match o with
    | .surface => (base + 1) / 2
    | .underground => (base + 3) / 4
  max 1 r

/-- The rounding-down reading of 22 n.º 4. -/
def reducedAnalysesFloor (base : Nat) (o : Origin) (microbiological : Bool) : Nat :=
  let r := if microbiological then base else
    match o with
    | .surface => base / 2
    | .underground => base / 4
  max 1 r

/-- Source: DL 236/1998 [decreto] art. 22 n.º 7 (vigor 1900-01-01). Results and corrective measures for year `y` are
due to the health authority, the DGA and the regulator by 15 March of the next year. -/
def art22ReportDeadline (y : Nat) : Date := ⟨y + 1, 3, 15⟩

/-- 5000 inhabitants is the first eligible size. -/
theorem art22_population_cliff :
    art22ReductionEligible true true true true 4999 = false ∧
    art22ReductionEligible true true true true 5000 = true := by decide

/-- The reduction never increases the count, for any base of at least one analysis. -/
theorem reducedAnalyses_le (base : Nat) (o : Origin) (m : Bool) (h : 1 ≤ base) :
    reducedAnalyses base o m ≤ base := by
  cases o <;> cases m <;> simp [reducedAnalyses] <;> omega

/-- Under the rounding-up reading the floor of one analysis (n.º 5) only matters for a base of zero. -/
theorem minimum_redundant_with_ceiling (base : Nat) (o : Origin) (m : Bool) (h : 1 ≤ base) :
    reducedAnalyses base o m =
      (if m then base else match o with | .surface => (base + 1) / 2 | .underground => (base + 3) / 4) := by
  cases o <;> cases m <;> simp [reducedAnalyses] <;> omega

/-- The two roundings differ: 6 underground analyses become 2 (up) or 1 (down). -/
theorem analysisRounding_differs :
    reducedAnalyses 6 .underground false = 2 ∧ reducedAnalysesFloor 6 .underground false = 1 := by decide

/-! ## Art. 28 — private supplies -/

/-- Source: DL 236/1998 [decreto] art. 28 n.º 3 (vigor 1900-01-01). A private supply serving more than 50 persons,
consuming more than 10 m³/day, or part of a commercial, industrial or service activity, is bound by the previous
article (others only "procurarão cumprir", n.º 2). -/
def art28Bound (persons litresPerDay : Nat) (businessActivity : Bool) : Bool :=
  decide (persons > 50) || decide (litresPerDay > 10000) || businessActivity

/-- Source: DL 236/1998 [decreto] art. 27 n.º 1 (vigor 1900-01-01). Art. 27 applies iff two or more entidades gestoras. -/
def art27Applies (entidadesGestoras : Nat) : Bool := decide (entidadesGestoras ≥ 2)

/-- Duties a private supply bears under 28 n.º 3 read literally: those of art. 27, which need at least two entidades
gestoras; a private supply has none (art. 3 1): «sob responsabilidade particular»). -/
def art28n3LiteralDuty (persons litresPerDay : Nat) (businessActivity : Bool) : Bool :=
  art28Bound persons litresPerDay businessActivity && art27Applies 0

/-- Reading B (art. 27 binds only systems with two or more entidades gestoras): n.º 3 never imposes
anything, even on the largest private supply. Under reading A, art. 27 n.º 1 gives it content. -/
theorem art28n3_literal_empty (persons litresPerDay : Nat) (b : Bool) :
    art28n3LiteralDuty persons litresPerDay b = false := by
  simp [art28n3LiteralDuty, art27Applies]

/-- Exactly 50 persons and exactly 10 m³/day outside a business activity are not bound. -/
theorem art28_thresholds_exclusive :
    art28Bound 50 10000 false = false ∧ art28Bound 51 0 false = true ∧ art28Bound 0 10001 false = true := by decide

/-! ## Art. 29 — derogations for drinking water -/

/-- Source: DL 236/1998 [decreto] art. 29 n.º 1 (vigor 1900-01-01). A norm of annex VI may be left unmet under specific
geographic conditions or exceptional weather confirmed by the IM, except the VMA of toxic and microbiological
parameters. -/
def art29n1Derogable (isVMA toxicOrMicrobiological geographic exceptionalWeather imConfirms : Bool) : Bool :=
  !(isVMA && toxicOrMicrobiological) && (geographic || (exceptionalWeather && imConfirms))

/-- Source: DL 236/1998 [decreto] art. 29 n.º 2, n.º 3 (vigor 1900-01-01). A temporary raise of a VMA up to a fixed
maximum, in serious accidents with no other supply (n.º 2) or for a source below the categories with no adequate
treatment (n.º 3), provided there is no unacceptable risk to public health. -/
def art29RaiseAllowed (seriousAccidentNoOtherSupply poorSourceNoTreatment timeLimited unacceptableRisk : Bool)
    (newValue fixedMax : Nat) : Bool :=
  (seriousAccidentNoOtherSupply || poorSourceNoTreatment) && timeLimited && !unacceptableRisk &&
    decide (newValue ≤ fixedMax)

/-- Ground of a drinking-water derogation (29 n.º 4). -/
inductive DerogationKind | geographic | weather | raise
  deriving DecidableEq, Repr

/-- Source: DL 236/1998 [decreto] art. 29 n.º 4 a)–c) (vigor 1900-01-01). The DRS informs the DGS and the DRA within a
month (geographic), seven days (weather) or immediately (VMA raise) of the authorization. -/
def art29NoticeDeadline (authorizedOn : Date) : DerogationKind → Date
  | .geographic => Law.Prazos.addMonths authorizedOn 1
  | .weather => authorizedOn.addDays 7
  | .raise => authorizedOn

/-- The emergency raise of n.º 2 is not barred for toxic or microbiological VMAs (n.º 1's carve-out does not reach
it), while n.º 1 is. -/
theorem art29_emergency_reaches_toxic :
    art29n1Derogable true true true true true = false ∧
    art29RaiseAllowed true false true false 5 10 = true := by decide

/-! ## Art. 35, 36 — fish waters -/

/-- Source: DL 236/1998 [decreto] art. 35 n.º 3 a) (vigor 1900-01-01). For pH, BOD5, ammonia, ammoniacal nitrogen,
nitrates, residual chlorine, total zinc and soluble copper: 95 % of the samples, or all of them when fewer than one
sample a month (12 a year) is taken. -/
def art35ListedOk (n compliant : Nat) : Bool :=
  if n < 12 then compliant == n else decide (95 * n ≤ 100 * compliant)

/-- Source: DL 236/1998 [decreto] art. 35 n.º 3 b), c), n.º 4 (vigor 1900-01-01). A fish water conforms at a sampling
point: listed parameters per a), temperature and dissolved oxygen in every sample, and the mean suspended solids
within the norm; samples hit by floods or natural catastrophes are left out of the listed count. -/
def art35Conforms (listedCounted listedCompliant : Nat) (tempO2AllOk : Bool) (sstSum sstNorm sstN : Nat) : Bool :=
  art35ListedOk listedCounted listedCompliant && tempO2AllOk && decide (sstSum ≤ sstNorm * sstN)

/-- Below 20 samples, 95 % already means every sample. -/
theorem ninetyfive_below_20_is_all (n k : Nat) (hk : k ≤ n) (hn : n < 20) (h : 95 * n ≤ 100 * k) : k = n := by
  omega

/-- So the low-frequency clause of 35 n.º 3 a) changes nothing. -/
theorem art35_low_frequency_redundant (n k : Nat) (hk : k ≤ n) :
    art35ListedOk n k = decide (95 * n ≤ 100 * k) := by
  unfold art35ListedOk
  split
  · by_cases h : k = n
    · subst h; simp; omega
    · have : ¬ (95 * n ≤ 100 * k) := by omega
      simp [h, this]
  · rfl

/-- Source: DL 236/1998 [decreto] art. 36 (vigor 1900-01-01). Pollution-reduction programmes must bring fish waters
into conformity within five years of their classification. -/
def art36ConformityDeadline (classifiedOn : Date) : Date := Law.Prazos.addMonths classifiedOn 60

/-! ## Art. 43, 44 — shellfish waters -/

/-- Parameter groups of 43 n.º 2. -/
inductive ShellGroup | organohalogenMetalsBiotoxins | salinityOxygen | other
  deriving DecidableEq, Repr

/-- Source: DL 236/1998 [decreto] art. 43 n.º 2, n.º 4 (vigor 1900-01-01). Required share of compliant samples over 12
months: 100 % (organohalogens, metals, biotoxins), 95 % (salinity, dissolved oxygen), 75 % (others); 100 % for every
group when sampling was reduced below annex XIV. -/
def art43RequiredPct (g : ShellGroup) (reducedBelowAnnex : Bool) : Nat :=
  if reducedBelowAnnex then 100 else
    match g with
    | .organohalogenMetalsBiotoxins => 100
    | .salinityOxygen => 95
    | .other => 75

/-- Source: DL 236/1998 [decreto] art. 43 n.º 2, n.º 4 (vigor 1900-01-01). A shellfish water conforms for a parameter. -/
def art43Conforms (g : ShellGroup) (reducedBelowAnnex : Bool) (n compliant : Nat) : Bool :=
  decide (art43RequiredPct g reducedBelowAnnex * n ≤ 100 * compliant)

/-- Reducing sampling never relaxes the requirement. -/
theorem art43_reduction_never_relaxes (g : ShellGroup) :
    art43RequiredPct g false ≤ art43RequiredPct g true := by cases g <;> decide

/-- Source: DL 236/1998 [decreto] art. 44 n.º 2 (vigor 1900-01-01). Action programmes must bring classified shellfish
waters into conformity within six years of classification. -/
def art44ConformityDeadline (classifiedOn : Date) : Date := Law.Prazos.addMonths classifiedOn 72

/-! ## Art. 65 — discharge licences -/

/-- Source: DL 236/1998 [decreto] art. 65 n.º 1 (vigor 1900-01-01). A discharge needs a DRA licence; on agricultural
or forest soil the licence needs the DRAg's opinion. -/
def art65DischargeLawful (licensed onAgriForestSoil dragOpinion : Bool) : Bool :=
  licensed && (!onAgriForestSoil || dragOpinion)

/-- Source: DL 236/1998 [decreto] art. 65 n.º 5 (vigor 1900-01-01). Meeting the VLE through deliberate prior dilution is
unlawful and the discharge counts as non-conforming. -/
def art65DischargeConforms (meetsVLE deliberateDilution : Bool) : Bool := meetsVLE && !deliberateDilution

/-- Source: DL 236/1998 [decreto] art. 65 n.º 6 (vigor 1900-01-01). The licence is refused if the applicant declares, or
the DRA finds, that the discharge norm cannot be met. -/
def art65Refused (applicantDeclaresImpossible draFindsImpossible : Bool) : Bool :=
  applicantDeclaresImpossible || draFindsImpossible

/-- What follows a breach of the licence (65 n.º 8). -/
inductive BreachOutcome | none | notifyAndSetDeadline | prohibitAndRevoke | otherRegime
  deriving DecidableEq, Repr

/-- Source: DL 236/1998 [decreto] art. 65 n.º 8 (vigor 1900-01-01). A breach without danger to health or environment is
notified with a deadline to correct; once the deadline passes uncorrected, the discharge is prohibited and the licence
revoked. -/
def art65Outcome (respected danger deadlinePassed corrected : Bool) : BreachOutcome :=
  if respected then .none
  else if danger then .otherRegime
  else if deadlinePassed && !corrected then .prohibitAndRevoke
  else .notifyAndSetDeadline

/-- Source: DL 236/1998 [decreto] art. 65 n.º 9 (vigor 1900-01-01). The DRA sends the INAG a copy of each licence
within 30 days of issue. -/
def art65CopyDeadline (issuedOn : Date) : Date := issuedOn.addDays 30

/-- Diluted discharges never conform, whatever the measured values. -/
theorem dilution_never_conforms (m : Bool) : art65DischargeConforms m true = false := by cases m <;> rfl

/-! ## Art. 67 — groundwater and dangerous substances (lists I and II) -/

/-- Source: DL 236/1998 [decreto] art. 67 n.º 2, n.º 5 (vigor 1900-01-01). Disposal of list I/II substances may be
licensed only after the applicant shows technical precautions prevent indirect discharge, and the DRA has verified
continuous groundwater monitoring. -/
def art67DisposalLicensable (preventionDemonstrated monitoringAssured : Bool) : Bool :=
  preventionDemonstrated && monitoringAssured

/-- Source: DL 236/1998 [decreto] art. 67 n.º 1, n.º 4, n.º 5 (vigor 1900-01-01). Discharge of list I/II substances into
groundwater is forbidden unless the applicant proves the groundwater permanently unfit for any use, no harm to soil
resources, no risk of reaching other waters or ecosystems under technical precautions, and the DRA has verified
continuous monitoring. -/
def art67DischargeLicensable (permanentlyUnfit noSoilResourceHarm noRiskOtherWaters monitoringAssured : Bool) : Bool :=
  permanentlyUnfit && noSoilResourceHarm && noRiskOtherWaters && monitoringAssured

/-- Source: DL 236/1998 [decreto] art. 67 n.º 8 (vigor 1900-01-01). Licences under n.º 2 and n.º 4 are reviewed at
least every four years. -/
def art67NextReviewBy (lastReview : Date) : Date := Law.Prazos.addMonths lastReview 48

/-- Without continuous monitoring no licence of either kind can issue. -/
theorem art67_no_monitoring_no_licence (a b c d : Bool) :
    art67DisposalLicensable a false = false ∧ art67DischargeLicensable b c d false = false := by
  cases a <;> cases b <;> cases c <;> cases d <;> decide

end Law.Acts.DL_236_1998.P013
