import Law.Common

/-!
# DLR 23/2010/A (Azores): regional noise regulation, articles 3 to 45 (batch 013)

## Articles formalized
* 3 (definições): the numeric definitions — avião civil subsónico (34 000 kg / 19 seats), aeronaves marginalmente
  conformes (cumulative margin ≤ 5 EPNdB), grande aglomeração (20 000 inhabitants / 2 500 hab/km²), grande
  aeroporto (> 50 000 movements, three-year average), grande infra-estrutura portuária (> 20 000 containers) and
  rodoviária (> 3 000 000 passages), reference periods (7-21, 21-23, 23-7) and zona tranquila (55/45 dB(A)).
* 10, 12, 16, 17, 18, 21: action plans and strategic maps (when required, deadlines, consultation period).
* 22: exposure limit values by zone class (and the comparison with DL 9/2007 [anexo] art. 11).
* 23: incomodidade parameters (K1, K2, L_Ar, tonal/impulsive detection, D table and the night restriction).
* 24: ban on new sensitive buildings while limits are violated, and the exception of n.º 7 (with the comparison
  with DL 9/2007 [anexo] art. 12 n.º 7).
* 25: permanent noisy activities (limit values + incomodidade criterion, exemption of n.º 5, ban in sensitive zones,
  who must reinforce insulation).
* 26, 27: temporary noisy activities (prohibited places and times) and the licença especial de ruído.
* 31, 32, 33: transport infrastructures (receptor measures), equiparação to grande aeroporto, other sources.
* 34: motor vehicles (tolerance, cylinder-capacity table, absolute 110 dB(A) cap).
* 38: caução (refund and order of use).
* 41, 43, 45: night air operations, phase-out of marginally compliant aircraft, notice periods.

## Modelling choices and readings
* Sound levels are integers in tenths of a dB (`Int`): 65 dB(A) is `650`. Percentages are milli-percent (`Rate`).
* Facts left to judgment (zone classification, "casos excepcionais e devidamente justificados", "reconhecido
  interesse público", "manifesta impossibilidade técnica", that measures are "comprovadamente esgotadas") are `Bool`
  inputs. Working days are counted by the caller (inputs in working days).
* 3: the formulas marked "(ver documento original)" (L_EX,8h, L_EX,8h,efect, L_den, weekly average, L_AeqT) are not
  in the DB and are not modelled; levels are inputs. The D2m,nT formula needs a logarithm and is left out too.
* 3 m): the freguesia criterion is "igual ou superior a 2500", the area criterion "superior a 2500"; both kept.
  Articles 17 n.º 1 and 18 n.º 1 e) speak of "freguesias com densidade populacional superior a 2500": every such
  freguesia is already a grande aglomeração (`art18_e_within_d`), so al. e) adds nothing (note, not a finding).
* 23 n.º 6: for the night period D = 4 and D = 3 are excluded and D = 2 is used for q ≤ 50 %; for activities closing
  by 24 h "a aplicação de D = 3" is allowed again. Whether this also covers the q ≤ 12,5 % band (where D = 4 stays
  excluded) is not said; we read it as D = 3 for every q ≤ 25 % (`nightD`).
* 25 n.º 5: the exemption thresholds are applied to the L_Aeq given by the caller (exterior or interior).
* 24 n.º 7 and 31 n.º 3 say the isolation index must be "superiores aos seguintes valores" and then list "≥ 36" and
  "≥ 31"; we follow the "≥" of the alíneas. The adaptation term C/C_tr of al. c) is an input added when the
  translucent area exceeds 60 % of the façade element.
* 27 n.º 5 a): a municipal temporary activity is "sujeita aos valores limites fixados no n.º 3" with no duration
  condition, while a licence is bound by them only when issued for more than 30 days (`municipal_stricter`).
* 34 n.º 2: "até 80 cm3" and "entre 80 cm3 e 175 cm3" share the point 80 cm³; we read "entre" as (80, 175]. The
  other reading gives an 80 cm³ vehicle the 105 dB(A) limit (`cc80_readings_differ`); a drafting slip at one point.
* 43 b) says "Seis meses após o prazo referido no número anterior" (it is an alínea); read as the deadline of al. a).
  The 20 % "ritmo" has no time unit in the text: modelled as the cap on each reduction demand.
* 41: the opinion of the environmental authority is "parecer prévio" with no binding effect stated; after two working
  days without it the operation may be authorised.

## Comparisons with the national regulation (DL 9/2007, anexo — read from the DB)
* Art. 22 reproduces the national limits of art. 11 exactly (`limits_equal_national`).
* Art. 24 n.º 7 is stricter than national art. 12 n.º 7: the regional exception requires the municipal action plan
  AND the 5 dB(A) margin AND the isolation, nationally the plan alone suffices (`regional_exception_within_national`).
* Art. 41: without a portaria, night operations are allowed regionally; national art. 20 n.º 1 forbids them at
  aerodromes outside DL 293/2003 (`night_ops_regional_vs_national`).

## Findings
* 31 n.º 3 a): receptor measures are allowed only if exterior noise does not exceed "em mais de 5 dB(A) os valores
  limite fixados na alínea b) do n.º 1 do artigo 22.º" (55/45 → 60/50), yet al. a) grants them in mixed zones and
  in sensitive zones of 22 n.º 1 c), d), e), whose own limits are already 65/55 or 60/50. Depends on
  the reading:
  - n.º 3 as an exception for zones in breach of their own limits (it follows the "medidas
    necessárias" of n.º 2, due to meet n.º 1): the breach already exceeds the 60/50 ceiling, so al.
    a) never applies (`art31_a_unreachable`) and only al. b) zones can benefit
    (`art31_b_reachable`);
  - n.º 3 as covering also zones within their limits, for the "conforto acústico acrescido" it
    names: al. a) has cases, such as a mixed zone with L_den 58 and L_n at most 50, and the defect
    disappears.
  Art. 24 n.º 7, with the same isolation table, refers to the zone's own limits and is reachable in
  mixed zones (`art24_mixed_reachable`).

## Left out
Organisational content inside the articles: who approves, consults, archives or informs (10 n.º 2 and 4, 12 n.º 2,
16 n.º 1 annex content, 21 n.º 3-5, 24 n.º 1-5, 25 n.º 6-9, 32 n.º 1, 41 n.º 1-3 and 6, 45 n.º 2-3), the order of
measures (25 n.º 2, 31 n.º 2) beyond its use as an input, and the measurement positions of 22 n.º 4 a).
-/

namespace Law.Acts.DLR_23_2010_A.P013

open Law

/-! ## Article 3 — definitions -/

/-- Source: DLR 23/2010/A [decreto] art. 3 g) (vigor 1900-01-01). Avião civil subsónico de propulsão por reacção:
maximum take-off mass ≥ 34 000 kg or more than 19 passenger seats (crew seats excluded). -/
def isCivilSubsonicJet (subsonicJet : Bool) (mtowKg : Nat) (passengerSeats : Nat) : Bool :=
  subsonicJet && (34000 ≤ mtowKg || 19 < passengerSeats)

/-- Source: DLR 23/2010/A [decreto] art. 3 d) (vigor 1900-01-01). Aeronave marginalmente conforme: a civil subsonic
jet meeting the chapter 3 limits with a cumulative margin (sum of the three margins, tenths of EPNdB) ≤ 5 EPNdB. -/
def isMarginallyCompliant (civilSubsonicJet meetsChapter3 : Bool) (m1 m2 m3 : Int) : Bool :=
  civilSubsonicJet && meetsChapter3 && decide (m1 + m2 + m3 ≤ 50)

/-- Source: DLR 23/2010/A [decreto] art. 3 m) (vigor 1900-01-01). Grande aglomeração: city with > 20 000 residents,
freguesia with density ≥ 2 500 hab/km², or an area with density > 2 500 hab/km² on at least 1 km². -/
def isLargeAgglomeration (cityPop : Nat) (freguesiaDensity : Nat) (areaDensityOn1km2 : Nat) : Bool :=
  20000 < cityPop || 2500 ≤ freguesiaDensity || 2500 < areaDensityOn1km2

/-- Source: DLR 23/2010/A [decreto] art. 3 n) (vigor 1900-01-01). Grande aeroporto: identified by the regional
department and with more than 50 000 movements a year on average over the three previous years (sum > 150 000). -/
def isLargeAirport (identified : Bool) (y1 y2 y3 : Nat) : Bool :=
  identified && decide (150000 < y1 + y2 + y3)

/-- Source: DLR 23/2010/A [decreto] art. 3 o) (vigor 1900-01-01). Grande infra-estrutura portuária: > 20 000
containers a year. -/
def isLargePort (containersPerYear : Nat) : Bool := 20000 < containersPerYear

/-- Source: DLR 23/2010/A [decreto] art. 3 p) (vigor 1900-01-01). Grande infra-estrutura de transporte rodoviário:
identified road section with more than three million vehicle passages a year. -/
def isLargeRoad (identified : Bool) (passagesPerYear : Nat) : Bool :=
  identified && decide (3000000 < passagesPerYear)

/-- Reference periods. -/
inductive Period | day | evening | night
  deriving DecidableEq, Repr

/-- Source: DLR 23/2010/A [decreto] art. 3 ff) (vigor 1900-01-01). Reference period of an hour 0-23: day 7-21,
evening 21-23, night 23-7. -/
def periodOf (hour : Nat) : Period :=
  if 7 ≤ hour ∧ hour < 21 then .day else if 21 ≤ hour ∧ hour < 23 then .evening else .night

/-- Source: DLR 23/2010/A [decreto] art. 3 ww) (vigor 1900-01-01). Noise condition of a zona tranquila de uma
aglomeração: L_den ≤ 55 dB(A) and L_n ≤ 45 dB(A). -/
def quietZoneLevels (lden ln : Int) : Bool := decide (lden ≤ 550) && decide (ln ≤ 450)

/-! ## Article 22 — exposure limit values -/

/-- Zone classes of art. 22. -/
inductive Zone
  | mixed                 -- n.º 1 a)
  | sensitive             -- n.º 1 b)
  | sensitiveExistingGIT  -- n.º 1 c): large transport infrastructure in operation at entry into force
  | sensitivePlannedAir   -- n.º 1 d): large air infrastructure planned
  | sensitivePlannedOther -- n.º 1 e): large non-air infrastructure planned
  | unclassified          -- n.º 3: before classification
  deriving DecidableEq, Repr

/-- Source: DLR 23/2010/A [decreto] art. 22 n.º 1 e 3 (vigor 1900-01-01). Limit values (L_den, L_n) by zone. -/
def limits : Zone → Int × Int
  | .mixed => (650, 550)
  | .sensitive => (550, 450)
  | .sensitiveExistingGIT => (650, 550)
  | .sensitivePlannedAir => (650, 550)
  | .sensitivePlannedOther => (600, 500)
  | .unclassified => (630, 530)

/-- Source: DLR 23/2010/A [decreto] art. 22 n.º 5 (vigor 1900-01-01). Limits after an optional municipal reduction
of 5 dB(A), available only for the limits of n.º 1 a) and b). -/
def effectiveLimits (z : Zone) (municipalReduction : Bool) : Int × Int :=
  let l := limits z
  if municipalReduction && (z == .mixed || z == .sensitive) then (l.1 - 50, l.2 - 50) else l

/-- Source: DLR 23/2010/A [decreto] art. 22 n.º 1 e 3 (vigor 1900-01-01). The zone is in breach when L_den or L_n
exceeds its limit. -/
def exceeds (z : Zone) (lden ln : Int) : Bool :=
  decide ((limits z).1 < lden) || decide ((limits z).2 < ln)

/-- Source: DLR 23/2010/A [decreto] art. 22 n.º 2 (vigor 1900-01-01). An isolated sensitive receptor outside urban
perimeters takes the sensitive or mixed class according to the uses nearby. -/
def isolatedReceptorZone (nearbyUsesSensitive : Bool) : Zone :=
  if nearbyUsesSensitive then .sensitive else .mixed

/-- Source: DL 9/2007 [anexo] art. 11 n.º 1 e 3 (vigor 1900-01-01). National limit values, for comparison. -/
def nationalLimits : Zone → Int × Int
  | .mixed => (650, 550)
  | .sensitive => (550, 450)
  | .sensitiveExistingGIT => (650, 550)
  | .sensitivePlannedAir => (650, 550)
  | .sensitivePlannedOther => (600, 500)
  | .unclassified => (630, 530)

/-- The regional limits are exactly the national ones. -/
theorem limits_equal_national : ∀ z, limits z = nationalLimits z := by
  intro z; cases z <;> rfl

/-- The sensitive-zone limits are the strictest of the table, and a zona tranquila is exactly a place meeting them. -/
theorem sensitive_strictest : ∀ z, (limits .sensitive).1 ≤ (limits z).1 ∧ (limits .sensitive).2 ≤ (limits z).2 := by
  intro z; cases z <;> decide

theorem quiet_iff_sensitive_ok (lden ln : Int) :
    quietZoneLevels lden ln = !exceeds .sensitive lden ln := by
  simp only [quietZoneLevels, exceeds, limits]
  have e1 : decide (550 < lden) = !decide (lden ≤ 550) := by
    by_cases h : lden ≤ 550 <;> simp [h] <;> omega
  have e2 : decide (450 < ln) = !decide (ln ≤ 450) := by
    by_cases h : ln ≤ 450 <;> simp [h] <;> omega
  rw [e1, e2]; cases decide (lden ≤ 550) <;> cases decide (ln ≤ 450) <;> rfl

/-! ## Articles 10, 12, 16 — municipal action plans and reports -/

/-- Source: DLR 23/2010/A [decreto] art. 10 n.º 1 e 3 (vigor 1900-01-01). An action plan is required for occupied
sensitive or mixed zones exposed above the art. 22 limits, and in municipalities containing a grande aglomeração. -/
def municipalPlanRequired (z : Zone) (occupied : Bool) (lden ln : Int) (hasLargeAgglomeration : Bool) : Bool :=
  (z != .unclassified && occupied && exceeds z lden ln) || hasLargeAgglomeration

/-- Source: DLR 23/2010/A [decreto] art. 10 n.º 5 (vigor 1900-01-01). Approved municipal plans are sent to the
environmental authority by 31 March of each year. -/
def municipalPlanSentOnTime (year : Nat) (sent : Date) : Bool := decide (sent ≤ ⟨year, 3, 31⟩)

/-- Source: DLR 23/2010/A [decreto] art. 12 n.º 1 (vigor 1900-01-01). The câmara presents a report on the acoustic
environment every two years, unless the matter is part of the municipal state-of-environment report. -/
def acousticReportCompliant (integratedInEnvironmentReport : Bool) (yearsSinceLastReport : Nat) : Bool :=
  integratedInEnvironmentReport || decide (yearsSinceLastReport ≤ 2)

/-- Source: DLR 23/2010/A [decreto] art. 16 n.º 2 (vigor 1900-01-01). The plan must identify priority measures
wherever the strategic map shows L_den or L_n above the art. 22 limits for the zone or receptor. -/
def priorityMeasuresRequired (z : Zone) (lden ln : Int) : Bool := exceeds z lden ln

/-! ## Articles 17, 18 — strategic maps and action plans for large sources -/

/-- Source: DLR 23/2010/A [decreto] art. 17 n.º 1 (vigor 1900-01-01). Maps of grandes aglomerações and dense
freguesias for reference year `y`: sent by 31 March of `y + 1`. -/
def agglomerationMapDeadline (y : Nat) : Date := ⟨y + 1, 3, 31⟩

/-- Source: DLR 23/2010/A [decreto] art. 17 n.º 2 (vigor 1900-01-01). Maps of large roads, airports and ports for
reference year `y`: sent for approval by 28 February of `y + 1`. -/
def infraMapDeadline (y : Nat) : Date := ⟨y + 1, 2, 28⟩

/-- Source: DLR 23/2010/A [decreto] art. 17 n.º 3 (vigor 1900-01-01). The environmental authority approves the
large-infrastructure maps by 30 June of `y + 1`. -/
def infraMapApprovalDeadline (y : Nat) : Date := ⟨y + 1, 6, 30⟩

theorem infra_maps_before_approval (y : Nat) :
    infraMapDeadline y < infraMapApprovalDeadline y ∧ infraMapDeadline y < agglomerationMapDeadline y := by
  refine ⟨?_, ?_⟩ <;> show Date.key _ < Date.key _ <;>
    simp only [Date.key, infraMapDeadline, infraMapApprovalDeadline, agglomerationMapDeadline] <;> omega

/-- Zones of art. 18 n.º 1. -/
inductive PlanZone | road | airport | port | agglomeration | denseFreguesia
  deriving DecidableEq, Repr

/-- Source: DLR 23/2010/A [decreto] art. 18 n.º 2 e 3 (vigor 1900-01-01). Deadline for sending the plan in year
`y`: 28 February for al. a) to c), 31 March for al. d) and e). -/
def planSendDeadline (z : PlanZone) (y : Nat) : Date :=
  match z with
  | .road | .airport | .port => ⟨y, 2, 28⟩
  | .agglomeration | .denseFreguesia => ⟨y, 3, 31⟩

/-- Source: DLR 23/2010/A [decreto] art. 18 n.º 2 (vigor 1900-01-01). Approval deadline (31 July) for the plans of
al. a) to c); the plans of al. d) and e) arrive already approved. -/
def planApprovalDeadline (z : PlanZone) (y : Nat) : Option Date :=
  match z with
  | .road | .airport | .port => some ⟨y, 7, 31⟩
  | _ => none

/-- Source: DLR 23/2010/A [decreto] art. 18 n.º 1 e) (vigor 1900-01-01). Freguesia with density above 2 500
hab/km². -/
def isDenseFreguesia (density : Nat) : Bool := 2500 < density

/-- Every freguesia of art. 18 n.º 1 e) is already a grande aglomeração of art. 3 m) (al. d)). -/
theorem art18_e_within_d (d : Nat) (h : isDenseFreguesia d = true) : isLargeAgglomeration 0 d 0 = true := by
  have : 2500 ≤ d := by simp only [isDenseFreguesia, decide_eq_true_eq] at h; omega
  simp [isLargeAgglomeration, this]

/-- Who carries out the measures of a plan. -/
inductive Responsible | sourceEntity | other
  deriving DecidableEq, Repr

/-- Source: DLR 23/2010/A [decreto] art. 18 n.º 4 (vigor 1900-01-01). In plans for grandes aglomerações and dense
freguesias the measures are executed by the entity responsible for the noise source. -/
def planExecutor (z : PlanZone) : Option Responsible :=
  match z with
  | .agglomeration | .denseFreguesia => some .sourceEntity
  | _ => none

/-! ## Article 21 — public consultation -/

/-- Source: DLR 23/2010/A [decreto] art. 21 n.º 1 e 2 (vigor 1900-01-01). A consultation is valid if it lasts at
least 30 days, starts with a press announcement and ends before the plan is approved. -/
def consultationValid (days : Nat) (announced : Bool) (consultationEnd approval : Date) : Bool :=
  decide (30 ≤ days) && announced && decide (consultationEnd < approval)

/-! ## Article 23 — incomodidade parameters -/

/-- Source: DLR 23/2010/A [decreto] art. 23 n.º 1 (vigor 1900-01-01). Rating level L_Ar = L_Aeq + K1 + K2 with
K1 = 3 dB(A) for tonal and K2 = 3 dB(A) for impulsive particular noise, else 0. -/
def ratingLevel (laeq : Int) (tonal impulsive : Bool) : Int :=
  laeq + (if tonal then 30 else 0) + (if impulsive then 30 else 0)

/-- n.º 1 c): with both components the correction is 6 dB(A), consistent with a) and b). -/
theorem both_corrections_six (laeq : Int) : ratingLevel laeq true true = laeq + 60 := by
  simp only [ratingLevel, if_true]; omega

/-- Source: DLR 23/2010/A [decreto] art. 23 n.º 2 (vigor 1900-01-01). Tonal: in the one-third octave spectrum a band
exceeds both adjacent bands by 5 dB(A) or more. -/
def isTonal (band left right : Int) : Bool := decide (left + 50 ≤ band) && decide (right + 50 ≤ band)

/-- Source: DLR 23/2010/A [decreto] art. 23 n.º 3 (vigor 1900-01-01). Impulsive: L_Aeq measured with impulse
characteristic exceeds L_Aeq measured with fast by more than 6 dB(A). -/
def isImpulsive (laeqImpulse laeqFast : Int) : Bool := decide (laeqFast + 60 < laeqImpulse)

/-- Source: DLR 23/2010/A [decreto] art. 23 n.º 5 (vigor 1900-01-01). D (tenths of dB) as a function of q, the
share of the reference period with particular noise (milli-percent). -/
def dTable (q : Rate) : Int :=
  if q ≤ 12500 then 40 else if q ≤ 25000 then 30 else if q ≤ 50000 then 20 else if q ≤ 75000 then 10 else 0

/-- Source: DLR 23/2010/A [decreto] art. 23 n.º 6 (vigor 1900-01-01). Night period: D = 4 and D = 3 excluded, D = 2
for q ≤ 50 %; D = 3 again (q ≤ 25 %) for activities closing by 24 h (reading in the header). -/
def nightD (q : Rate) (closesBy24h : Bool) : Int :=
  if q ≤ 25000 then (if closesBy24h then 30 else 20) else dTable q

/-- Source: DLR 23/2010/A [decreto] art. 23 n.º 4 a 6 (vigor 1900-01-01). The D added to the limit in a period. -/
def dValue (p : Period) (q : Rate) (closesBy24h : Bool) : Int :=
  match p with
  | .night => nightD q closesBy24h
  | _ => dTable q

/-- D never increases with q, and the night value never exceeds the daytime value nor 3 dB(A). -/
theorem dTable_antitone (q q' : Rate) (h : q ≤ q') : dTable q' ≤ dTable q := by
  unfold Rate at *; simp only [dTable]
  by_cases a1 : q ≤ 12500 <;> by_cases a2 : q ≤ 25000 <;> by_cases a3 : q ≤ 50000 <;> by_cases a4 : q ≤ 75000 <;>
  by_cases b1 : q' ≤ 12500 <;> by_cases b2 : q' ≤ 25000 <;> by_cases b3 : q' ≤ 50000 <;> by_cases b4 : q' ≤ 75000 <;>
  simp only [a1, a2, a3, a4, b1, b2, b3, b4, if_true, if_false] <;> omega

theorem night_le_day (q : Rate) (b : Bool) : nightD q b ≤ dTable q ∧ nightD q b ≤ 30 := by
  unfold Rate at *; simp only [nightD, dTable]
  by_cases a1 : q ≤ 12500 <;> by_cases a2 : q ≤ 25000 <;> by_cases a3 : q ≤ 50000 <;> by_cases a4 : q ≤ 75000 <;>
  cases b <;> simp only [a1, a2, a3, a4, if_true, if_false, Bool.false_eq_true] <;> omega

/-! ## Article 25 — permanent noisy activities -/

/-- Source: DLR 23/2010/A [decreto] art. 25 n.º 1 b) (vigor 1900-01-01). Base incomodidade limit: 5 dB(A) day,
4 dB(A) evening, 3 dB(A) night. -/
def incomodityBase : Period → Int
  | .day => 50
  | .evening => 40
  | .night => 30

/-- Source: DLR 23/2010/A [decreto] art. 25 n.º 5 (vigor 1900-01-01). The incomodidade criterion does not apply when
the ambient L_Aeq is ≤ 45 dB(A) outside or ≤ 27 dB(A) inside the reception place. -/
def incomodityExempt (exteriorLaeq interiorLaeq : Option Int) : Bool :=
  (match exteriorLaeq with | some l => decide (l ≤ 450) | none => false) ||
  (match interiorLaeq with | some l => decide (l ≤ 270) | none => false)

/-- Source: DLR 23/2010/A [decreto] art. 25 n.º 1 b) e n.º 5 (vigor 1900-01-01), art. 23 n.º 1 e 4. Incomodidade
criterion: L_Ar − L_Aeq(residual) ≤ base + D, unless exempt under n.º 5. -/
def incomodityOK (p : Period) (q : Rate) (closesBy24h : Bool) (lar lresidual : Int)
    (exteriorLaeq interiorLaeq : Option Int) : Bool :=
  incomodityExempt exteriorLaeq interiorLaeq ||
    decide (lar - lresidual ≤ incomodityBase p + dValue p q closesBy24h)

/-- Where a permanent noisy activity is installed. -/
inductive Location | mixedZone | surroundings | nearIsolatedReceptor | sensitiveZone | elsewhere
  deriving DecidableEq, Repr

/-- Source: DLR 23/2010/A [decreto] art. 25 n.º 1 e 4 (vigor 1900-01-01). Installation/operation allowed: limits
and incomodidade cumulatively; in sensitive zones only activities permitted there that meet both. -/
def permanentActivityAllowed (loc : Location) (permittedInSensitive limitsOK incomOK : Bool) : Bool :=
  match loc with
  | .sensitiveZone => permittedInSensitive && limitsOK && incomOK
  | .elsewhere => true
  | _ => limitsOK && incomOK

/-- Who must adopt receptor insulation measures. -/
inductive Party | sourceOperator | receptor
  deriving DecidableEq, Repr

/-- Source: DLR 23/2010/A [decreto] art. 25 n.º 3 (vigor 1900-01-01). Insulation reinforcement falls on whoever
holds the more recent authorisation or licence (`none` on equal dates, not settled by the text). -/
def insulationDuty (sourceLicence receptorLicence : Date) : Option Party :=
  if receptorLicence < sourceLicence then some .sourceOperator
  else if sourceLicence < receptorLicence then some .receptor else none

/-! ## Article 24 — urban operations -/

/-- Building uses of art. 24 n.º 6. -/
inductive Use | residential | school | hospital | leisure | other
  deriving DecidableEq, Repr

/-- Source: DLR 23/2010/A [decreto] art. 24 n.º 7 a) a c) e art. 31 n.º 3 a) a c) (vigor 1900-01-01). Minimum
D2m,nT (tenths of dB): 36 dB in mixed zones and sensitive zones of 22 n.º 1 c)-e), 31 dB in zones of 22 n.º 1 b). -/
def isolationThreshold : Zone → Option Int
  | .mixed | .sensitiveExistingGIT | .sensitivePlannedAir | .sensitivePlannedOther => some 360
  | .sensitive => some 310
  | .unclassified => none

/-- Source: DLR 23/2010/A [decreto] art. 24 n.º 7 c) e art. 31 n.º 3 c) (vigor 1900-01-01). Index compared with the
threshold: the adaptation term C/C_tr is added when the translucent area exceeds 60 % of the façade element. -/
def effectiveIsolation (d2m adaptation : Int) (translucentShare : Rate) : Int :=
  if 60000 < translucentShare then d2m + adaptation else d2m

/-- Source: DLR 23/2010/A [decreto] art. 24 n.º 7 c) e art. 31 n.º 3 c) (vigor 1900-01-01). Isolation requirement. -/
def isolationOK (z : Zone) (d2m adaptation : Int) (translucentShare : Rate) : Bool :=
  match isolationThreshold z with
  | some t => decide (t ≤ effectiveIsolation d2m adaptation translucentShare)
  | none => false

/-- Source: DLR 23/2010/A [decreto] art. 24 n.º 7 (vigor 1900-01-01). Exception for new housing: consolidated urban
zone covered by a municipal action plan, limits exceeded by no more than 5 dB(A), and the isolation of al. a)-c). -/
def art24Exception (z : Zone) (consolidated coveredByPlan : Bool) (lden ln : Int)
    (d2m adaptation : Int) (translucentShare : Rate) : Bool :=
  consolidated && coveredByPlan && decide (lden ≤ (limits z).1 + 50) && decide (ln ≤ (limits z).2 + 50) &&
    isolationOK z d2m adaptation translucentShare

/-- Source: DLR 23/2010/A [decreto] art. 24 n.º 6 e 7 (vigor 1900-01-01). Licensing of a new building is allowed
unless it is housing, a school, a hospital or leisure space and the art. 22 limits are violated, save the n.º 7
exception (housing only). -/
def newBuildingLicensable (u : Use) (z : Zone) (consolidated coveredByPlan : Bool) (lden ln : Int)
    (d2m adaptation : Int) (translucentShare : Rate) : Bool :=
  u == .other || !exceeds z lden ln ||
    (u == .residential && art24Exception z consolidated coveredByPlan lden ln d2m adaptation translucentShare)

/-- Source: DL 9/2007 [anexo] art. 12 n.º 7 (vigor 1900-01-01). National exception: consolidated urban zone that is
covered by a plan, or that exceeds the limits by at most 5 dB(A) with isolation 3 dB above the RRAE values. -/
def nationalArt12Exception (z : Zone) (consolidated coveredByPlan : Bool) (lden ln : Int)
    (rraeIsolationPlus3 : Bool) : Bool :=
  consolidated && (coveredByPlan ||
    (decide (lden ≤ (nationalLimits z).1 + 50) && decide (ln ≤ (nationalLimits z).2 + 50) && rraeIsolationPlus3))

/-- The regional exception is narrower than the national one: it always meets the national al. a). -/
theorem regional_exception_within_national (z : Zone) (c p : Bool) (lden ln d2m a : Int) (t : Rate) (r : Bool)
    (h : art24Exception z c p lden ln d2m a t = true) : nationalArt12Exception z c p lden ln r = true := by
  simp only [art24Exception, Bool.and_eq_true] at h
  obtain ⟨⟨⟨⟨hc, hp⟩, _⟩, _⟩, _⟩ := h
  simp [nationalArt12Exception, hc, hp]

/-- A mixed zone in breach of its own limit (L_den 67) can still use the art. 24 n.º 7 exception. -/
theorem art24_mixed_reachable :
    exceeds .mixed 670 500 = true ∧ art24Exception .mixed true true 670 500 360 0 0 = true := by decide

/-! ## Articles 26, 27 — temporary noisy activities -/

/-- Source: DLR 23/2010/A [decreto] art. 26 (vigor 1900-01-01). Prohibited (absent a licence): within 100 m of
housing on Saturdays, Sundays, holidays and on working days 20-8 h; in school protection zones during school hours;
within 200 m of hospitals, health centres with inpatients or similar. -/
def temporaryProhibited (distHousingM : Nat) (weekendOrHoliday : Bool) (hour : Nat)
    (inSchoolZone schoolHours : Bool) (distHospitalM : Nat) : Bool :=
  (decide (distHousingM < 100) && (weekendOrHoliday || decide (20 ≤ hour) || decide (hour < 8))) ||
  (inSchoolZone && schoolHours) || decide (distHospitalM < 200)

/-- Source: DLR 23/2010/A [decreto] art. 27 n.º 2 (vigor 1900-01-01). The licence is requested at least 15 working
days before the start. -/
def licenceRequestTimely (workingDaysBeforeStart : Nat) : Bool := decide (15 ≤ workingDaysBeforeStart)

/-- Source: DLR 23/2010/A [decreto] art. 27 n.º 3 e 4 (vigor 1900-01-01). Limits at sensitive receptors (daily
L_Aeq): 60 dB(A) evening, 55 dB(A) night; none for the day period. -/
def temporaryLimitOK (p : Period) (laeqDay : Int) : Bool :=
  match p with
  | .day => true
  | .evening => decide (laeqDay ≤ 600)
  | .night => decide (laeqDay ≤ 550)

/-- Kinds of temporary activity for art. 27. -/
inductive TempKind | municipal | networkMaintenance | transportWorks | ordinary
  deriving DecidableEq, Repr

/-- Source: DLR 23/2010/A [decreto] art. 27 n.º 5 (vigor 1900-01-01). No licence needed for municipal activities
and for road/network maintenance unless carried out more than 10 days near the same receptor. -/
def licenceExempt (k : TempKind) (daysNearSameReceptor : Nat) : Bool :=
  match k with
  | .municipal => true
  | .networkMaintenance => decide (daysNearSameReceptor ≤ 10)
  | _ => false

/-- Source: DLR 23/2010/A [decreto] art. 27 n.º 3, 5 a), 6 e 7 (vigor 1900-01-01). The n.º 3 limits bind a
licence issued for more than 30 days and every municipal activity, unless dispensed for transport works (by the
municipality, if the infrastructure must stay open or works cannot stop; or by the regional member of Government
for works of recognised public interest). -/
def temporaryLimitsApply (k : TempKind) (licenceDays : Nat) (municipalDispensation ministerialDispensation : Bool) :
    Bool :=
  let dispensed := k == .transportWorks && (municipalDispensation || ministerialDispensation)
  !dispensed && (k == .municipal || decide (30 < licenceDays))

/-- Source: DLR 23/2010/A [decreto] art. 26 e art. 27 n.º 1, 3 e 5 (vigor 1900-01-01). A temporary noisy activity
is lawful if not in a prohibited place/time, or if licensed (exceptional and justified) or exempt, and the n.º 3
limits are met where they apply. -/
def temporaryLawful (prohibited : Bool) (k : TempKind) (daysNearSameReceptor : Nat) (licensed : Bool)
    (licenceDays : Nat) (municipalDisp ministerialDisp : Bool) (p : Period) (laeqDay : Int) : Bool :=
  !prohibited ||
    ((licensed || licenceExempt k daysNearSameReceptor) &&
      (!temporaryLimitsApply k licenceDays municipalDisp ministerialDisp || temporaryLimitOK p laeqDay))

/-- A one-day municipal activity is bound by the n.º 3 limits; a one-day licensed private activity is not. -/
theorem municipal_stricter :
    temporaryLimitsApply .municipal 1 false false = true ∧ temporaryLimitsApply .ordinary 1 false false = false := by
  decide

/-! ## Articles 31, 32, 33 — transport infrastructures and other sources -/

/-- Source: DLR 23/2010/A [decreto] art. 31 n.º 3 (vigor 1900-01-01). Receptor measures are allowed exceptionally
when source and path measures are exhausted, exterior noise does not exceed the limits of 22 n.º 1 b) by more than
5 dB(A) (L_den ≤ 60, L_n ≤ 50), and the isolation meets al. a)-c). -/
def receptorMeasuresAllowed (z : Zone) (exhausted : Bool) (lden ln : Int) (d2m adaptation : Int)
    (translucentShare : Rate) : Bool :=
  exhausted && decide (lden ≤ (limits .sensitive).1 + 50) && decide (ln ≤ (limits .sensitive).2 + 50) &&
    isolationOK z d2m adaptation translucentShare

/-- Finding that depends on the reading: in every zone of al. a), a breach of the zone's own limits
rules out receptor measures. No defect if n.º 3 also covers zones within their limits. -/
theorem art31_a_unreachable (z : Zone) (hz : isolationThreshold z = some 360) (e : Bool) (lden ln d2m a : Int)
    (t : Rate) (hb : exceeds z lden ln = true) : receptorMeasuresAllowed z e lden ln d2m a t = false := by
  cases z <;> simp [isolationThreshold] at hz <;>
    simp only [exceeds, limits, Bool.or_eq_true, decide_eq_true_eq] at hb <;>
    simp only [receptorMeasuresAllowed, limits, Bool.and_eq_false_iff, decide_eq_false_iff_not] <;>
    rcases hb with hb | hb <;>
    first | exact Or.inl (Or.inl (Or.inr (by omega))) | exact Or.inl (Or.inr (by omega))

/-- For zones of al. b) the exception is usable: L_den 58 breaches 55 and is within 60. -/
theorem art31_b_reachable :
    exceeds .sensitive 580 440 = true ∧ receptorMeasuresAllowed .sensitive true 580 440 310 0 0 = true := by decide

/-- Source: DLR 23/2010/A [decreto] art. 31 n.º 4 (vigor 1900-01-01). Insulation at receptors falls on the
infrastructure operator or the receptor, whichever installed or was licensed more recently. -/
def infraInsulationDuty (infraStart receptorStart : Date) : Option Party := insulationDuty infraStart receptorStart

/-- Source: DLR 23/2010/A [decreto] art. 32 n.º 2 (vigor 1900-01-01). An air infrastructure may be equated to a
grande aeroporto (joint despacho) if it has more than 43 000 jet movements a year and cannot meet its limits. -/
def equatableToLargeAirport (despacho : Bool) (movements : Nat) (cannotComply : Bool) : Bool :=
  despacho && decide (43000 < movements) && cannotComply

/-- The equiparação reaches airports between 43 001 and 50 000 movements that art. 3 n) leaves out. -/
theorem equiparation_band :
    equatableToLargeAirport true 50000 true = true ∧ isLargeAirport true 50000 50000 50000 = false := by decide

/-- Source: DLR 23/2010/A [decreto] art. 33 (vigor 1900-01-01). Other sources liable to cause disturbance: art. 22
limits and the incomodidade criterion of 25 n.º 1 b) with the exemption of 25 n.º 5. -/
def otherSourceOK (limitsOK incomOK : Bool) : Bool := limitsOK && incomOK

/-! ## Article 34 — motor vehicles -/

/-- Source: DLR 23/2010/A [decreto] art. 34 n.º 1 (vigor 1900-01-01). Circulation forbidden above the registration
certificate value plus a 5 dB(A) tolerance. -/
def withinCertificate (measured certified : Int) : Bool := decide (measured ≤ certified + 50)

/-- Source: DLR 23/2010/A [decreto] art. 34 n.º 2 (vigor 1900-01-01). Maximum level (strict) at maximum rotation
when the certificate gives none: < 102 dB(A) up to 80 cm³, < 105 dB(A) to 175 cm³, < 110 dB(A) above. -/
def vehicleCap (cc : Nat) : Int := if cc ≤ 80 then 1020 else if cc ≤ 175 then 1050 else 1100

/-- Source: DLR 23/2010/A [decreto] art. 34 n.º 2 (vigor 1900-01-01). Compliance with the table. -/
def vehicleTableOK (cc : Nat) (level : Int) : Bool := decide (level < vehicleCap cc)

/-- Source: DLR 23/2010/A [decreto] art. 34 n.º 3 (vigor 1900-01-01). No vehicle above 110 dB(A) at maximum
rotation, save authorised motorsport training or competition. -/
def vehicleAbsoluteOK (motorsport : Bool) (level : Int) : Bool := motorsport || decide (level ≤ 1100)

/-- The table of n.º 2 always implies the cap of n.º 3. -/
theorem table_implies_cap (cc : Nat) (l : Int) (h : vehicleTableOK cc l = true) : vehicleAbsoluteOK false l = true := by
  simp only [vehicleTableOK, vehicleCap, decide_eq_true_eq] at h
  simp only [vehicleAbsoluteOK, Bool.false_or, decide_eq_true_eq]
  split at h <;> (try split at h) <;> omega

/-- Alternative reading of "entre 80 e 175" as [80, 175]. -/
def vehicleCapAlt (cc : Nat) : Int := if cc < 80 then 1020 else if cc ≤ 175 then 1050 else 1100

theorem cc80_readings_differ : vehicleCap 80 = 1020 ∧ vehicleCapAlt 80 = 1050 ∧ ∀ cc, cc ≠ 80 → vehicleCap cc = vehicleCapAlt cc := by
  refine ⟨rfl, rfl, fun cc h => ?_⟩
  simp only [vehicleCap, vehicleCapAlt]
  by_cases b : cc < 80
  · have a : cc ≤ 80 := by omega
    simp [a, b]
  · have a : ¬ cc ≤ 80 := by omega
    simp [a, b]

/-! ## Article 38 — caução -/

/-- Source: DLR 23/2010/A [decreto] art. 38 n.º 1 (vigor 1900-01-01). The caução is returned if no complaint arises
in the period and conditions set, or the complaints are found unfounded. -/
def cautionRefunded (complaints : Nat) (allUnfounded : Bool) : Bool := complaints == 0 || allUnfounded

/-- Source: DLR 23/2010/A [decreto] art. 38 n.º 2 (vigor 1900-01-01). Use of the caução on a breach, in order:
damages to third parties, then coimas. Returns (to damages, to coimas). -/
def cautionUse (caution damages fines : Cents) : Cents × Cents :=
  let d := min caution damages
  (d, min (caution - d) fines)

theorem fines_only_after_damages (c d f : Cents)
    (h : 0 < (cautionUse c d f).2) : (cautionUse c d f).1 = d := by
  unfold Cents at *; simp only [cautionUse] at *; omega

/-! ## Articles 41, 43, 45 — air transport -/

/-- Source: DLR 23/2010/A [decreto] art. 41 n.º 1 (vigor 1900-01-01). A portaria may ban or condition landings and
take-offs between 0 and 6 h; without one they are allowed. -/
def nightOperationAllowed (hour : Nat) (portariaBans : Bool) : Bool := !(decide (hour < 6) && portariaBans)

/-- Source: DLR 23/2010/A [decreto] art. 41 n.º 4 e 5 (vigor 1900-01-01). A restricted operation may be authorised
temporarily for recognised public interest after the environmental authority's opinion, or after two working days
without it. -/
def exceptionAuthorisable (publicInterest opinionIssued : Bool) (workingDaysElapsed : Nat) : Bool :=
  publicInterest && (opinionIssued || decide (2 ≤ workingDaysElapsed))

/-- Source: DL 9/2007 [anexo] art. 20 n.º 1 e 2 (vigor 1900-01-01). National rule at aerodromes outside DL 293/2003:
civil landings/take-offs 0-6 h forbidden save force majeure or a permitting portaria. -/
def nationalNightAllowed (hour : Nat) (forceMajeure permittingPortaria : Bool) : Bool :=
  !(decide (hour < 6)) || forceMajeure || permittingPortaria

theorem night_ops_regional_vs_national :
    nightOperationAllowed 3 false = true ∧ nationalNightAllowed 3 false false = false := by decide

/-- Source: DLR 23/2010/A [decreto] art. 43 a) (vigor 1900-01-01). From six months after the decision, no additional
services with marginally compliant aircraft compared with the same period of the previous year. -/
def additionalServicesBanned (monthsSinceDecision : Nat) : Bool := decide (6 ≤ monthsSinceDecision)

/-- Source: DLR 23/2010/A [decreto] art. 43 b) (vigor 1900-01-01). From six months after the al. a) deadline, each
operator may be required to reduce movements, at a rate of at most 20 % of the initial total. -/
def reductionDemandLawful (monthsSinceDecision : Nat) (initialMovements reduction : Nat) : Bool :=
  decide (12 ≤ monthsSinceDecision) && decide (reduction * 100 ≤ 20 * initialMovements)

/-- Source: DLR 23/2010/A [decreto] art. 45 n.º 1 (vigor 1900-01-01). Latest month (counted from the decision) for
informing the interested parties: 6 months before al. a) measures, 12 before al. b) measures, 2 before the
scheduling conference. -/
def noticeDeadline (measure : Nat) (entryOrConferenceMonth : Nat) : Int :=
  (entryOrConferenceMonth : Int) - (match measure with | 0 => 6 | 1 => 12 | _ => 2)

/-- At their earliest dates (months 6 and 12 after the decision) both measures need notice at the decision itself. -/
theorem notice_at_decision : noticeDeadline 0 6 = 0 ∧ noticeDeadline 1 12 = 0 := by decide

end Law.Acts.DLR_23_2010_A.P013
