import Law.Common
import Law.Prazos.Counting
import Law.Prazos.Auxiliares
import Law.Coimas.Frames

/-!
# DL 135/2009 (bathing waters), batch 007: arts. 4, 5, 6, 7, 8, 11, 15, 17, 19, 20, 22

## Articles formalized
* art. 4: yearly identification calendar — APA identification by 30 November of the previous year (n.º 2),
  regional proposal first for the Autonomous Regions (n.º 3), public consultation 2 January – 2 February (n.º 4),
  portaria by 1 March (n.º 6); water-use titles for bathing only on identified waters (n.º 7).
* art. 5: municipal season proposals by 30 November (n.º 2); default season 1 June – 30 September (n.º 5);
  off-season operation of concessions: request to the Capitão do Porto, tacit grant after 10 days, refusal only on
  the ground of beach interdiction, no fee (n.ºs 6–8); off-season duties (n.º 9).
* art. 6: monitoring within four days of the calendar date (n.º 2); choice of sampling point (n.º 3); definition of
  short-term pollution (n.º 8) and disregard-with-replacement of its samples (n.º 7); suspension of the calendar in
  abnormal situations (n.º 9) reported at the latest with the annual report (n.º 10, art. 20 n.º 1).
* art. 7: dataset rules — 16 samples, or 12 in the special circumstances of anexo II n.º 2 (n.º 3); 3 or 4 seasons
  (n.º 2 c)); fewer seasons under n.º 4 a)–c) and n.º 5; grouping/division conditions (n.º 6); five-yearly review
  (n.º 7).
* art. 8: the four classes (n.º 1), the 2015 target (n.º 2), temporary «má» conformity with measures (n.º 3).
* art. 11: abnormal situation (at most once every four years on average, n.º 1 b)); competent entities (n.º 2).
* art. 15: prohibition where the delegado de saúde interdicts (n.º 1); permanent advice against bathing — optional
  for «má» (n.º 6) and «aceitável» unless i)–iii) cumulatively (n.ºs 3, 7, 8), mandatory after five consecutive «má»
  years (n.º 5), always covering a full season (n.º 4).
* art. 17: which on-site items are due (n.º 1 a)–f)); three-year classification history online (n.º 2 b)); who
  signals advice/interdiction (n.ºs 3–4).
* art. 19: coima 55 € – 550 €, halved for negligence and attempt; 60/20/20 split of the proceeds.
* art. 20: report to the Commission by 31 December (n.º 1); list notified before the season (n.º 2).
* art. 22: transitional evaluation before the first season after entry into force; the five-year cycle of art. 7
  n.º 7 runs from it.

Triaged: none.

## Modelling choices and readings
* Dates are `Law.Date`; day counts use `Date.toDays`. Art. 6 n.º 2 "no prazo máximo de quatro dias a contar da data
  indicada" is read as calendar days with the start day excluded: the sample is on time iff it is taken from the
  scheduled day to four days after it.
* Art. 5 n.º 7: the 10-day period for the Capitão do Porto is counted under the CPA regime (`Law.Prazos.cpaEnd`,
  business days, start excluded) for any holiday calendar; the tacit grant arises on the first day after that end.
* Art. 7 n.º 4 / n.º 5 "menos de três ou quatro épocas balneares" is read as fewer than three seasons (three or four
  being the standard of n.º 2 c)).
* Art. 15 n.º 3 b) iii): the improvement programme counts only once submitted to the prior APA appraisal of n.º 8.
* Judgment calls ("adequadas", "inviável", "despesas desproporcionadas", "maior afluência", "causas claramente
  identificáveis") are `Bool` inputs. "cerca de 72 horas" is modelled as an expected duration of at most 72 h.
* Arts. 4 n.os 2 and 6, 5 n.º 2, 6 n.º 10 and 20 n.º 1: a last day on a Sunday or holiday passes to
  the next working day (Código Civil, art. 279 e), `passaFim`). The public consultation of art. 4
  n.º 4 lasts from one date to the other and does not pass.

## Findings
* `n7_readings_differ`, `n7_n5_threshold_idle_under_n3`: depends on the reading. Art. 7 n.º 3 says
  the datasets «devem consistir sempre em pelo menos 16 amostras ou, nas circunstâncias especiais
  referidas no n.º 2 do anexo ii, em 12 amostras», while n.º 5 («Pode também ser efetuada uma
  avaliação») accepts a dataset with «pelo menos, oito amostras, no caso de águas balneares com
  épocas balneares que não ultrapassem as oito semanas», which is a special circumstance of anexo II
  n.º 2 a). The readings differ exactly for short-season waters assessed on fewer than three seasons
  with 8 to 11 samples.
  - the «sempre» of n.º 3 also governs n.º 5: 12 samples are always needed and the threshold of
    eight is never operative;
  - n.º 5 is a special rule, with its own minimum of eight samples for short seasons. No defect.
    Unlike n.º 4, n.º 5 does not repeat «desde que a obrigação estabelecida no número anterior seja
    respeitada».

## Notes (not findings)
* Art. 4 n.º 2 calls the 30 November act the "identificação anual", but n.ºs 4–6 show it is a proposal later put to
  consultation and approved by portaria; the calendar is consistent
  (`art4_timeline_ordered_2010_2060`).
* Art. 19 n.º 1 only punishes bathing where the delegado de saúde regional interdicted it; bathing against an APA
  desaconselhamento (art. 15 n.ºs 2–7) or a temporary interdiction by another entity under art. 11 n.º 2 is not
  covered by this article (`art19_only_delegado`). Other acts were not read.
* Art. 20 n.º 1 "relativamente à época balnear anterior" is ambiguous between the season that just ended and the one
  before; the season is an input.
* Art. 8 n.º 2's 2015 target is spent as a deadline but still states the minimum class; kept as a predicate.

## Left out
Duties of conduct, competence and information with no decidable condition beyond what is encoded:
art. 4 n.ºs 1, 5; art. 5 n.ºs 1, 3; art. 6 n.ºs 1, 4–6, 11; art. 7 n.ºs 1, 2 a), b), d); art. 11
n.ºs 3–5; art. 15 n.ºs 2, 9; art. 17 n.ºs 2 a), c)–e), 5.
-/

namespace Law.Acts.DL_135_2009.P007

open Law
open Law.Prazos (passaFim)

/-- Inclusive date window. -/
def within (lo hi d : Date) : Bool := decide (lo ≤ d) && decide (d ≤ hi)

/-! ## Art. 4 — identification calendar -/

/-- Source: DL 135/2009 [decreto] art. 4 n.º 2 (vigor 2012-05-24). APA identifies the bathing waters for season `y`
by 30 November of the preceding year. -/
def identificationDeadline (y : Nat) : Date := passaFim ⟨y - 1, 11, 30⟩

/-- 30 November 2025 is a Sunday, and 1 December a holiday. -/
example : identificationDeadline 2026 = ⟨2025, 12, 2⟩ := by decide +kernel

/-- Source: DL 135/2009 [decreto] art. 4 n.º 4 (vigor 2012-05-24). Public consultation on the proposal for season
`y`: from 2 January to 2 February. -/
def consultationStart (y : Nat) : Date := ⟨y, 1, 2⟩
def consultationEnd (y : Nat) : Date := ⟨y, 2, 2⟩

/-- Source: DL 135/2009 [decreto] art. 4 n.º 6 (vigor 2012-05-24). The approving portaria is published by 1 March. -/
def portariaDeadline (y : Nat) : Date := passaFim ⟨y, 3, 1⟩

/-- 1 March 2026 is a Sunday. -/
example : portariaDeadline 2026 = ⟨2026, 3, 2⟩ := by decide +kernel

/-- Source: DL 135/2009 [decreto] art. 4 n.º 3 (vigor 2012-05-24). For waters of the Autonomous Regions the APA
procedure must be preceded by the proposal of the regional hydrographic region. -/
def identificationProcedureOk (autonomousRegion regionalProposalFirst : Bool) : Bool :=
  !autonomousRegion || regionalProposalFirst

/-- Source: DL 135/2009 [decreto] art. 4 n.º 7 (vigor 2012-05-24). A water-use title for bathing may only concern
zones of identified bathing waters. -/
def bathingTitleAllowed (zoneIdentified : Bool) : Bool := zoneIdentified

/-- The four milestones are strictly ordered for every season year from 2010 to 2060. -/
theorem art4_timeline_ordered_2010_2060 : ∀ n ∈ List.range 51,
    identificationDeadline (2010 + n) < consultationStart (2010 + n) ∧
    consultationStart (2010 + n) < consultationEnd (2010 + n) ∧
    consultationEnd (2010 + n) < portariaDeadline (2010 + n) := by
  decide +kernel

/-- The consultation lasts 32 days (both ends included). -/
theorem art4_consultation_days (y : Nat) :
    (consultationEnd y).toDays - (consultationStart y).toDays + 1 = 32 := by
  simp [consultationEnd, consultationStart, Date.toDays]

/-! ## Art. 5 — bathing season -/

/-- Source: DL 135/2009 [decreto] art. 5 n.º 2 (vigor 2014-08-08). Municipal proposals of season duration for
season `y` are due by 30 November of the preceding year (same day as the art. 4 n.º 2 identification). -/
def seasonProposalDeadline (y : Nat) : Date := passaFim ⟨y - 1, 11, 30⟩

/-- Source: DL 135/2009 [decreto] art. 5 n.ºs 4–5 (vigor 2014-08-08). The season of a water: the one fixed by the
portaria of art. 4 n.º 6, or failing that 1 June to 30 September. -/
def season (y : Nat) (fixedByPortaria : Option (Date × Date)) : Date × Date :=
  match fixedByPortaria with
  | some p => p
  | none => (⟨y, 6, 1⟩, ⟨y, 9, 30⟩)

def inSeason (y : Nat) (fixed : Option (Date × Date)) (d : Date) : Bool :=
  within (season y fixed).1 (season y fixed).2 d

theorem art5_proposal_same_day_as_identification (y : Nat) :
    seasonProposalDeadline y = identificationDeadline y := rfl

/-- The default season is 122 days long. -/
theorem art5_default_season_length (y : Nat) :
    (season y none).2.toDays - (season y none).1.toDays + 1 = 122 := by
  simp [season, Date.toDays]

/-- The default season starts after the art. 4 n.º 6 portaria deadline, from 2010 to 2060. -/
theorem art5_default_season_after_portaria_2010_2060 : ∀ n ∈ List.range 51,
    portariaDeadline (2010 + n) < (season (2010 + n) none).1 := by
  decide +kernel

/-- Source: DL 135/2009 [decreto] art. 5 n.º 7 (vigor 2014-08-08). Last day for the Capitão do Porto to decide on a
request received on day `r` (day numbers of `Date.toDays`): 10 days, counted under the CPA regime. -/
def decisionDeadline (C : Prazos.Cal) (r : Nat) : Nat := Prazos.cpaEnd C false r 10

/-- Outcome of an off-season operation request. -/
inductive Outcome | grantedExpressly | grantedTacitly | refused | pending
  deriving DecidableEq, Repr

/-- Source: DL 135/2009 [decreto] art. 5 n.ºs 6–7 (vigor 2014-08-08). State on day `today` of a request received on
day `r`, given an express decision `(day, granted?)` if any. Refusal is lawful only on the ground of interdiction of
the beach; an unlawful refusal is treated as `none` (no valid decision). After the deadline without a valid decision,
the request is tacitly granted. -/
def requestState (C : Prazos.Cal) (r today : Nat) (beachInterdicted : Bool) (decision : Option (Nat × Bool)) :
    Outcome :=
  let valid : Option (Nat × Bool) :=
    match decision with
    | some (d, g) => if d ≤ decisionDeadline C r && d ≤ today && (g || beachInterdicted) then some (d, g) else none
    | none => none
  match valid with
  | some (_, true) => .grantedExpressly
  | some (_, false) => .refused
  | none => if decisionDeadline C r < today then .grantedTacitly else .pending

/-- Source: DL 135/2009 [decreto] art. 5 n.º 8 (vigor 2014-08-08). No fee or emolument for the request. -/
def requestFee : Cents := 0

/-- Without an interdiction of the beach the request can never end refused. -/
theorem art5_no_refusal_without_interdiction (C : Prazos.Cal) (r t : Nat) (dec : Option (Nat × Bool)) :
    requestState C r t false dec ≠ .refused := by
  unfold requestState
  rcases dec with _ | ⟨d, _ | _⟩ <;> (repeat' split) <;> simp_all

/-- The decision period never ends before ten calendar days, whatever the holiday calendar. -/
theorem art5_deadline_ge_ten (C : Prazos.Cal) (r : Nat) : r + 10 ≤ decisionDeadline C r := by
  unfold decisionDeadline Prazos.cpaEnd
  simp only [Bool.false_eq_true, ↓reduceIte]
  exact Nat.le_trans (Prazos.addC_ge _ _ _) (Prazos.roll_ge _ _)

/-- Source: DL 135/2009 [decreto] art. 5 n.º 9 (vigor 2014-08-08). Duties outside the season: no quality analysis
and no surveillance or rescue obligation, but signage of their absence is mandatory if a concession operates. -/
structure OffSeasonDuties where
  qualityAnalysis : Bool
  surveillanceAndRescue : Bool
  absenceSignage : Bool
  deriving DecidableEq, Repr

def duties (inSeasonNow concessionOperating : Bool) : OffSeasonDuties :=
  if inSeasonNow then ⟨true, concessionOperating, false⟩
  else ⟨false, false, concessionOperating⟩

/-! ## Art. 6 — monitoring -/

/-- Source: DL 135/2009 [decreto] art. 6 n.º 2 (vigor 2012-05-24). A sample is on time iff it is taken within four
days counted from the date in the sampling calendar. -/
def sampleOnTime (scheduled taken : Date) : Bool :=
  decide (scheduled.toDays ≤ taken.toDays) && decide (taken.toDays ≤ scheduled.toDays + 4)

/-- Source: DL 135/2009 [decreto] art. 6 n.º 3 (vigor 2012-05-24). The sampling point must be where the largest
attendance is expected or, per the profile, where pollution risk is highest. -/
def samplingPointOk (largestAttendance highestRisk : Bool) : Bool := largestAttendance || highestRisk

/-- Source: DL 135/2009 [decreto] art. 6 n.º 8 (vigor 2012-05-24). Short-term pollution: column-A microbiological
contamination, clearly identifiable causes, expected to affect quality for no more than about 72 hours, and with APA
forecasting and mitigation procedures in place. -/
def shortTermPollution (microbiologicalColA clearCauses apaProcedures : Bool) (expectedHours : Nat) : Bool :=
  microbiologicalColA && clearCauses && decide (expectedHours ≤ 72) && apaProcedures

/-- Source: DL 135/2009 [decreto] art. 6 n.º 7 (vigor 2012-05-24). A sample taken during short-term pollution may be
disregarded, but then must be replaced by a sample taken according to anexo II. Returns whether the dataset is still
complete for that slot. -/
def slotFilled (duringShortPollution disregarded replaced : Bool) : Bool :=
  !(duringShortPollution && disregarded) || replaced

/-- Source: DL 135/2009 [decreto] art. 6 n.ºs 9–10 (vigor 2012-05-24). In an abnormal situation the
calendar is suspended; the suspension must be reported to the Commission at the latest with the
annual report of art. 20, due 31 December (art. 20 n.º 1). -/
def suspensionReportOk (y : Nat) (reportedOn : Date) : Bool :=
  decide (reportedOn ≤ passaFim ⟨y, 12, 31⟩)

/-- 31 December 2023 is a Sunday. -/
example : [⟨2024, 1, 2⟩, ⟨2024, 1, 3⟩].map (suspensionReportOk 2023) = [true, false] := by
  decide +kernel

/-! ## Art. 7 — assessment datasets -/

/-- Source: DL 135/2009 [anexo2] art. Anexo II n.º 2 (vigor 1900-01-01). Special circumstances: season of at most
eight weeks, or a region subject to special geographical constraints. -/
def specialCircumstances (seasonWeeks : Nat) (geoConstraints : Bool) : Bool :=
  decide (seasonWeeks ≤ 8) || geoConstraints

/-- Source: DL 135/2009 [decreto] art. 7 n.º 3 (vigor 1900-01-01). Minimum dataset size: 16, or 12 in the special
circumstances of anexo II n.º 2. -/
def minSamples (special : Bool) : Nat := if special then 12 else 16

/-- Assessment input. -/
structure Dataset where
  seasons : Nat           -- number of seasons covered
  samples : Nat
  seasonWeeks : Nat
  geoConstraints : Bool
  firstIdentified : Bool  -- n.º 4 a)
  changed : Bool          -- n.º 4 b) (dataset then only post-change samples)
  assessedUnder236 : Bool -- n.º 4 c)
  deriving Repr

def Dataset.special (x : Dataset) : Bool := specialCircumstances x.seasonWeeks x.geoConstraints
def Dataset.n3 (x : Dataset) : Bool := decide (minSamples x.special ≤ x.samples)

/-- Source: DL 135/2009 [decreto] art. 7 n.º 2 c) (vigor 1900-01-01). Standard dataset: last season plus two or
three earlier ones, with the n.º 3 size. -/
def standardOk (x : Dataset) : Bool := decide (3 ≤ x.seasons ∧ x.seasons ≤ 4) && x.n3

/-- Source: DL 135/2009 [decreto] art. 7 n.º 4 (vigor 1900-01-01). Fewer seasons, n.º 3 respected, and one of a)–c). -/
def n4Ok (x : Dataset) : Bool :=
  decide (x.seasons < 3) && x.n3 && (x.firstIdentified || x.changed || x.assessedUnder236)

/-- Source: DL 135/2009 [decreto] art. 7 n.º 5 (vigor 1900-01-01). Fewer seasons, season ≤ 8 weeks, ≥ 8 samples.
Reading B: n.º 5 is an exception to n.º 3. -/
def n5OkB (x : Dataset) : Bool := decide (x.seasons < 3) && decide (x.seasonWeeks ≤ 8) && decide (8 ≤ x.samples)

/-- Reading A: the «sempre» of n.º 3 also binds n.º 5. -/
def n5OkA (x : Dataset) : Bool := n5OkB x && x.n3

def admissibleA (x : Dataset) : Bool := standardOk x || n4Ok x || n5OkA x
def admissibleB (x : Dataset) : Bool := standardOk x || n4Ok x || n5OkB x

/-- Under reading A (n.º 3 also governs n.º 5) the 8-sample threshold of n.º 5 is never the binding
one. -/
theorem n7_n5_threshold_idle_under_n3 (x : Dataset) (h : x.n3 = true) : 8 ≤ x.samples := by
  simp only [Dataset.n3, minSamples, decide_eq_true_eq] at h
  split at h <;> omega

/-- **Finding that depends on the reading.** The two readings of art. 7 n.ºs 3/5 differ exactly for
short-season waters assessed on fewer than three seasons with 8 to 11 samples. No defect if n.º 5 is
a special rule with its own minimum. -/
theorem n7_readings_differ (x : Dataset) :
    admissibleA x ≠ admissibleB x ↔ (x.seasons < 3 ∧ x.seasonWeeks ≤ 8 ∧ 8 ≤ x.samples ∧ x.samples < 12) := by
  obtain ⟨s, n, w, g, a, b, c⟩ := x
  simp only [admissibleA, admissibleB, standardOk, n4Ok, n5OkA, n5OkB, Dataset.n3, Dataset.special,
    specialCircumstances, minSamples]
  by_cases h1 : s < 3 <;> by_cases h2 : w ≤ 8 <;> by_cases h3 : 8 ≤ n <;>
    by_cases h5 : 12 ≤ n <;> by_cases h6 : 16 ≤ n <;>
    cases g <;> simp [h1, h2, h3, h5, h6] <;> omega

/-- Source: DL 135/2009 [decreto] art. 7 n.º 6 (vigor 1900-01-01). Bathing waters may be grouped or divided only if
contiguous, similarly classified in each of the four previous years, and with common (or no) risk factors. -/
def groupingAllowed (contiguous : Bool) (similarClassLast4 : Bool) (commonRiskFactors : Bool) : Bool :=
  contiguous && similarClassLast4 && commonRiskFactors

/-! ## Art. 22 and art. 7 n.º 7 — five-yearly review -/

/-- Source: DL 135/2009 [decreto] art. 25 (vigor 1900-01-01). Entry into force: 1 November 2009. -/
def entryIntoForce : Date := ⟨2009, 11, 1⟩

/-- Source: DL 135/2009 [decreto] art. 22 n.º 1 (vigor 1900-01-01). The transitional evaluation is due before the
start of the first season after entry into force. -/
def transitionalEvalOk (firstSeasonStart evalDate : Date) : Bool :=
  decide (entryIntoForce < firstSeasonStart) && decide (evalDate < firstSeasonStart)

/-- Source: DL 135/2009 [decreto] art. 7 n.º 7 (vigor 1900-01-01) and art. 22 n.º 2 (vigor 1900-01-01). The technical
commission reviews the use of 3/4 seasons every five years, counted from the transitional evaluation year. -/
def reviewDue (evalYear y : Nat) : Bool := decide (evalYear < y) && (y - evalYear) % 5 == 0

/-! ## Art. 8 — classification -/

/-- Source: DL 135/2009 [decreto] art. 8 n.º 1 (vigor 2012-05-24). The four quality classes, in increasing order. -/
inductive Quality | ma | aceitavel | boa | excelente
  deriving DecidableEq, Repr

def Quality.rank : Quality → Nat
  | .ma => 0 | .aceitavel => 1 | .boa => 2 | .excelente => 3

/-- Source: DL 135/2009 [decreto] art. 8 n.ºs 2–3 (vigor 2012-05-24). From the end of the 2015 season a water must be
at least «aceitável»; a «má» water still conforms if management measures a)–d) apply from the following season. -/
def conforms (seasonYear : Nat) (q : Quality) (measuresA_D : Bool) : Bool :=
  seasonYear < 2015 || decide (1 ≤ q.rank) || measuresA_D

/-! ## Art. 11 — exceptional circumstances -/

/-- Source: DL 135/2009 [decreto] art. 11 n.º 1 b) (vigor 2012-05-24). Abnormal situation: an event with
repercussions on quality expected, on average, no more than once every four years (`k` expected events in `n` years). -/
def abnormal (affectsQuality : Bool) (k n : Nat) : Bool := affectsQuality && decide (4 * k ≤ n)

inductive Entity | apa | autarquias | delegado | protecaoCivil | autoridadeMaritima
  deriving DecidableEq, Repr

/-- Source: DL 135/2009 [decreto] art. 11 n.º 2 (vigor 2012-05-24). Entities competent for the measures: a) short-term
pollution; b) abnormal situations (autarquias only collaborate). -/
def competent (shortPollution : Bool) : List Entity :=
  if shortPollution then [.apa, .autarquias] else [.apa, .delegado, .protecaoCivil, .autoridadeMaritima]

/-! ## Art. 15 — restrictions -/

/-- Source: DL 135/2009 [decreto] art. 15 n.º 1 (vigor 2012-05-24). Bathing is not allowed where the regional health
delegate interdicted it. -/
def bathingAllowed (interdictedByDelegado : Bool) : Bool := !interdictedByDelegado

/-- Number of consecutive «má» years at the head of a history (most recent first). -/
def consecutiveMa : List Quality → Nat
  | .ma :: t => consecutiveMa t + 1
  | _ => 0

/-- Source: DL 135/2009 [decreto] art. 15 n.º 5 (vigor 2012-05-24). Mandatory permanent advice against bathing after
five consecutive «má» years. -/
def permanentAdviceMandatory (hist : List Quality) : Bool := decide (5 ≤ consecutiveMa hist)

/-- Inputs for art. 15 n.ºs 3, 6, 7, 8. -/
structure AdviceInputs where
  inviableOrDisproportionate : Bool  -- n.º 6
  noRisk : Bool                      -- n.º 3 b) i)
  bathingUseInIGT : Bool             -- n.º 3 b) ii)
  programApplied : Bool              -- n.º 3 b) iii)
  programAppraisedByAPA : Bool       -- n.º 8

/-- Source: DL 135/2009 [decreto] art. 15 n.ºs 3, 5–8 (vigor 2012-05-24). APA may permanently advise against bathing:
«má» after five years or earlier if reaching «aceitável» is inviable/disproportionate; «aceitável» unless i)–iii)
hold cumulatively (programme previously appraised by APA). -/
def permanentAdviceAllowed (hist : List Quality) (i : AdviceInputs) : Bool :=
  match hist with
  | .ma :: _ => permanentAdviceMandatory hist || i.inviableOrDisproportionate
  | .aceitavel :: _ => !(i.noRisk && i.bathingUseInIGT && i.programApplied && i.programAppraisedByAPA)
  | _ => false

/-- Source: DL 135/2009 [decreto] art. 15 n.º 4 (vigor 2012-05-24). A permanent advice covers a complete season. -/
def adviceCovers (y : Nat) (fixed : Option (Date × Date)) (adviceYear : Nat) (d : Date) : Bool :=
  adviceYear == y && inSeason y fixed d

/-- Whatever is mandatory is allowed (n.º 5 is consistent with n.º 3 a)). -/
theorem art15_mandatory_allowed (hist : List Quality) (i : AdviceInputs) (h : permanentAdviceMandatory hist = true) :
    permanentAdviceAllowed hist i = true := by
  match hist, h with
  | .ma :: t, h' => simp [permanentAdviceAllowed, h']
  | [], h => simp [permanentAdviceMandatory, consecutiveMa] at h
  | .aceitavel :: _, h => simp [permanentAdviceMandatory, consecutiveMa] at h
  | .boa :: _, h => simp [permanentAdviceMandatory, consecutiveMa] at h
  | .excelente :: _, h => simp [permanentAdviceMandatory, consecutiveMa] at h

/-- «Boa» and «excelente» waters can never be permanently advised against under art. 15. -/
theorem art15_good_never (q : Quality) (t : List Quality) (i : AdviceInputs) (hq : 2 ≤ q.rank) :
    permanentAdviceAllowed (q :: t) i = false := by
  cases q <;> simp [Quality.rank] at hq <;> rfl

/-! ## Art. 17 — public information -/

inductive Item | a | b | c | d | e | f
  deriving DecidableEq, Repr

/-- Source: DL 135/2009 [decreto] art. 17 n.º 1 (vigor 2012-05-24). On-site items due during the season: for an
identified bathing water a), b), e), plus c) if subject to short-term pollution and d) during an abnormal situation;
for a surface water with sporadic, unidentified bathing, f). -/
def itemsDue (inSeasonNow identified sporadicSurface shortPollutionSubject abnormalOngoing : Bool) : List Item :=
  if !inSeasonNow then []
  else if identified then
    [Item.a, .b, .e] ++ (if shortPollutionSubject then [.c] else []) ++ (if abnormalOngoing then [.d] else [])
  else if sporadicSurface then [.f] else []

/-- Source: DL 135/2009 [decreto] art. 17 n.º 2 b) (vigor 2012-05-24). Online classification history: the last three
years (`y-3 .. y-1` for publication in year `y`). -/
def historyYears (y : Nat) : List Nat := [y - 3, y - 2, y - 1]

inductive Signaller | titleHolder | apaAndDelegado
  deriving DecidableEq, Repr

inductive Informer | apaAndMaritime | apaAndSEPNA
  deriving DecidableEq, Repr

/-- Source: DL 135/2009 [decreto] art. 17 n.ºs 3–4 (vigor 2012-05-24). Who places the signs of advice/interdiction:
the title holder in zones under a water-use title (informed by APA with the Autoridade Marítima for coastal and
transitional zones, or with SEPNA for inland ones); otherwise APA and the regional health delegate. -/
def signalling (titled inland : Bool) : Signaller × Option Informer :=
  if titled then (.titleHolder, some (if inland then .apaAndSEPNA else .apaAndMaritime))
  else (.apaAndDelegado, none)

/-! ## Art. 19 — contra-ordenação -/

/-- Source: DL 135/2009 [decreto] art. 19 n.ºs 1–2 (vigor 1900-01-01). Coima frame (cents) for bathing where the
regional health delegate interdicted it: 55 € to 550 €, both limits halved for negligence or attempt. -/
def coimaFrame (negligenceOrAttempt : Bool) : Nat × Nat :=
  if negligenceOrAttempt then (2750, 27500) else (5500, 55000)

/-- Source: DL 135/2009 [decreto] art. 19 n.º 1 (vigor 1900-01-01). Only bathing in waters interdicted by the
delegado de saúde regional is a contra-ordenação under this article. -/
def offence (bathed interdictedByDelegado : Bool) : Bool := bathed && interdictedByDelegado

/-- Source: DL 135/2009 [decreto] art. 19 n.º 4 (vigor 1900-01-01). Allocation of the proceeds (in units of 1/100
cent of a coima `c` in cents): 60 % State, 20 % autuante, 20 % deciding authority. -/
def allocation (c : Nat) : Nat × Nat × Nat := (60 * c, 20 * c, 20 * c)

theorem art19_allocation_total (c : Nat) :
    (allocation c).1 + (allocation c).2.1 + (allocation c).2.2 = 100 * c := by
  simp [allocation]; omega

/-- Both frames lie inside the RGCO art. 17 n.º 1 default limits for natural persons. -/
theorem art19_within_rgco (b : Bool) :
    Coimas.rgcoMinNat ≤ (coimaFrame b).1 ∧ (coimaFrame b).2 ≤ Coimas.rgcoMaxNat := by
  cases b <;> decide

/-- Bathing against an APA advice, or where only another entity interdicted, is not this offence. -/
theorem art19_only_delegado : offence true false = false := rfl

/-! ## Art. 20 — communications to the Commission -/

/-- Source: DL 135/2009 [decreto] art. 20 n.º 1 (vigor 1900-01-01). The monitoring results, assessments and measures
are sent by 31 December of year `y`. -/
def reportOnTime (y : Nat) (sent : Date) : Bool := decide (sent ≤ passaFim ⟨y, 12, 31⟩)

/-- 31 December 2023 is a Sunday. -/
example : [⟨2024, 1, 2⟩, ⟨2024, 1, 3⟩].map (reportOnTime 2023) = [true, false] := by decide +kernel

/-- Source: DL 135/2009 [decreto] art. 20 n.º 2 (vigor 1900-01-01). The list of bathing waters is notified each year
before the season starts. -/
def listNotifiedOnTime (y : Nat) (fixed : Option (Date × Date)) (sent : Date) : Bool :=
  decide (sent < (season y fixed).1)

end Law.Acts.DL_135_2009.P007
