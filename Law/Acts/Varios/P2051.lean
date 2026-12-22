import Law.Common

/-!
# Varios batch 2051 — military schools, early pension, Europarque, doctors' recruitment, driving
licences, municipal gaming authorisations, tolls, public art, airport handling licences, teachers,
sapper firefighters' pay, regional emergency services

## Articles formalized (text read from `data/dre.sqlite3`)
* `DL 125/2015 [decreto] art. 8` n.º 1: the Supervisor Pedagógico's three-year mandate
  (`spMandateEnd`).
* `DL 125/2015 [decreto] art. 12`: 180-day deadline for the DirEd to homologate the EME internal
  regulations, and the minimum content (a)–d)) (`art12Deadline`, `RegContent`).
* `DL 8/2015 [corpo] art. 4`: transitional condition for early old-age pension under DL 187/2007
  art. 21 n.º 2 — age ≥ 60 and ≥ 40 civil years with relevant earnings (`antecipacaoOk`).
* `DL 46/2015 [decreto] art. 3`: dação of the Complexo Europarque for 21 400 000 €, free of
  charges; DGTF has 15 days from entry into force to sign (`dacaoValue`, `dacaoDeadline`).
* `DL 46/2015 [decreto] art. 5`: 50-year cession to the Município de Santa Maria da Feira from the
  dação, with reversion on change of purpose or significant alteration without consent
  (`cessionEnd`, `reverts`).
* `DL 24/2016 [corpo] arts. 6–9`: ordering of candidates (n.º 1 lexicographic, n.º 2 70/30 weighted
  score, n.º 4 non-quantitative grades), option period 3–5 working days and 10 working days to
  contract, first remuneration position, 5-day deadline for the first despacho, 3-year vigência.
* `DL 151/2017 [decreto] art. 2` (amendments to the RHLC, DL 138/2012): art. 3 n.º 4 f) and g)
  (what C and D licences cover), art. 10 (AM licence with restriction 790 between 14 and 16), art. 18
  n.º 1 d) (EU/EEA licence must be surrendered), art. 20 n.º 1 a)–b) (minimum ages AM, A1, B1).
* `DL 151/2017 [decreto] art. 5`: one year to request the AM/790 card, exam exempt.
* `DL 98/2018 [corpo] arts. 3, 7, 9`: quarterly reporting within 10 days, 180 days to adapt organic
  statutes, effects on 2019-01-01 and the 60-day opt-out for 2019.
* `DL 71/2018 [corpo] art. 2`: class-1 toll for some light vehicles (`class1`).
* `DL 96/2021 [corpo] arts. 4, 5, 8 n.º 1`: scope (≥ 5 000 000 €, exclusions, opt-in), value of the
  works of art (1 % of base price / ≥ 50 000 € / cap 1 000 000 €), 30 days to communicate.
* `DL 100/2023 [corpo] art. 2`: extension of ground-handling licences, at most two years counted
  from 2026-10-26, on one of three grounds; no fees (`extensionOk`).
* `DL 80-A/2023 [decreto] art. 2`: training requirements for school hiring, n.º 2 fallback
  (licenciatura in the area or ≥ 120 ECTS) only when no candidate meets n.º 1 (`hireable`).
* `DL 51/2025 [decreto] art. 6`: transition to the transitional pay table (next higher pay; skip one
  more position if the gain would be ≤ 28 €) (`reposition`); art. 7: reposition in 2027–2028 after
  10 years of service.
* `DL 2/2026 [corpo] art. 2` (60 km regional proximity) and `art. 7` (semiannual evaluation, first
  six months after entry into force).

## Modelling choices
* Dates use `Law.Date`. Periods in days: CC art. 279 b) (start day excluded), so the deadline is
  `entry.addDays k`. Periods in months/years end on the corresponding day, or the last day of the
  month when there is none (CC art. 279 c)): `addMonths`, `addYears`.
* Entry-into-force dates read from the DB: DL 46/2015 art. 6, DL 24/2016 art. 10, DL 151/2017 art. 7
  ("dia seguinte ao da sua publicação"; publications 2015-04-09, 2016-06-08, 2017-12-07 from the DB
  headers). DL 125/2015 art. 18 ("dia seguinte ao termo do ano letivo 2014/2015"), DL 98/2018 and
  DL 2/2026 (no entry article read giving a date) take the entry date as a parameter.
* Working days (DL 24/2016 art. 7) are counted as abstract working-day indices; no calendar.
* Grades in hundredths of a valor (0–2000). Money in cents. Lengths in mm, weights in kg.
* Judgment inputs ("decisão fundamentada", "alterada de forma significativa", the grounds of
  DL 100/2023 art. 2 n.º 1, "objetivamente inapta") are named `Bool`s.
* DL 151/2017 art. 20 a) i): the 45 km/h speed limit is read as attached to the combustion-engine
  alternative only ("… 50 cm3, com velocidade máxima … 45 km/h, ou … 4 kW, se o motor for
  elétrico"); training is required only for the 14-year route.
* DL 51/2025 art. 6 n.º 3: the annex III table is not in the batch; it is a parameter (list of pays
  for the category, ascending). If the needed position does not exist, the result is `none` (the text
  is silent).

## Theorems
* `antecipacao_mono`; `consent_does_not_cure_purpose_change` (DL 46/2015 art. 5: the State's consent
  qualifies only the "alteração significativa" ground).
* `n1Before_asymm`, `n2Score_le`, `n2Score_mono`, `qualitative_lowest_le` (n.º 4: a non-quantitative
  grade never beats a quantitative one), `contract_within_15wd` (contract at most 15 working days after
  the list is notified), `art8Deadline_value` (2016-06-14, inside 2016), `regimeEnd_value`.
* `am790_age_band`, `am_at16_no_training`, `restriction790_lapses`; `art5_2017_deadline_value`.
* `class1_cases_disjoint`, `goods_heavy_never_class1`.
* `optIn_cannot_override_exclusions`, `onePct_at_threshold`, `literal_large_needs_decision`,
  `capped_reading_always_admissible`.
* `extension_end_bound`, `n2_blocked_if_n1_exists`, `reposition_raises_pay`.
* `art7_literal_before_window`, `art7_dec2028_outside_window` (finding below).

## Notes (not findings)
* DL 98/2018 art. 9: the second paragraph has no "2 -" prefix in the DB text although n.º 1 refers to
  "o número seguinte" (DB/drafting artefact). If entry into force were the 2018-12-02 vigor date the
  DB shows for art. 9, the 60-day opt-out for 2019 would end on 2019-01-31, after the 2019-01-01
  effects date (`optOut_example`); harmless — the preamble says the regime is designed for this.
* DL 96/2021 art. 5: for a base price above 100 000 000 €, n.º 1 a) ("corresponde a 1 %") and n.º 4
  (cap 1 000 000 €) cannot both hold without a reasoned decision (`literal_large_needs_decision`);
  the natural reading is that n.º 4 caps n.º 1 a) (`capped`), under which a value always exists.
* DL 71/2018 art. 2: goods vehicles over 2300 kg never get class 1 here, and the seat requirement
  applies only above 2300 kg — policy choices, not gaps.
* DL 51/2025 art. 6 n.º 3 b): the ≤ 28 € test does not guarantee a gain above 28 €; that depends on
  the step sizes of annex III (not in the batch).
* DL 151/2017 art. 2: the RHLC art. 20 b) text read here says "Categoria A1 e B1"; the current RHLC
  text adds T tipo I (later amendment).

## Findings
* `art7_literal_before_window`, `art7_dec2028_outside_window` (depends on the reading): by DL
  51/2025 [decreto] art. 7 n.º 1, «Durante 2027 e 2028, os bombeiros sapadores que desde o início
  do seu contrato de trabalho em funções públicas tenham, no mínimo, 10 anos cumpridos» move to the
  next pay position; by n.º 2 this «ocorre no mês seguinte ao mês em que os bombeiros perfaçam os
  10 anos de antiguidade nas funções». If n.º 2 is the only timing rule and the repositioning has
  to take place in 2027 or 2028, there is no date inside the window for those who completed 10
  years before December 2026 (their month falls before 2027) nor for those who complete them in
  December 2028 (January 2029), although n.º 1 and the preamble («procede-se ao reposicionamento
  remuneratório, em 2027 e 2028, de todos os profissionais que tenham, no mínimo, 10 anos») cover
  them. If n.º 2 only governs those who complete the 10 years in 2027 or 2028, the others are
  repositioned by n.º 1 from 2027 on; and if the window is the one for completing the years, not
  for the repositioning, January 2029 is a regular date. Then the defect disappears. The preamble
  weighs against this last alternative, since it ties 2027 and 2028 to the repositioning. No
  paragraph says which. The text read already has the Declaração de Retificação 22-A/2025/1.

## Left out
* DL 125/2015 art. 8 n.º 1 the profile of the SP and n.º 2 (list of functions).
* DL 46/2015 art. 3 n.os 1 and 3 (legal basis, competence); art. 5 n.os 2 and 3 (investments and
  expenses of the município, competence).
* DL 24/2016 art. 6 n.º 3 (what the curricular assessment weighs); art. 7 n.os 1 and 3 (the final
  list is respected, place and form of the option).
* DL 151/2017 art. 2: RHLC art. 3 n.º 4 e) v) and vi) (which agricultural vehicles the category
  covers, «Veículos agrícolas da categoria I» and, with training, II; the amending text does not
  name the category): not encoded. Art. 25 (who performs the medical and psychological evaluation)
  and art. 63 (articulation of training with the Catálogo Nacional de Qualificações):
  organisational.
* DL 98/2018 art. 9 n.º 1 the gradual implementation under Lei 50/2018.
* DL 96/2021 art. 5 n.º 2 (which costs the value includes); art. 8 n.º 1 the annual report of
  DGArtes and n.os 2-3 (public-art routes, open data).
* DL 51/2025 art. 7 n.º 2 the loss of the evaluation points and the safeguard of the progression due
  on 1 January 2027 or 2028.
* DL 2/2026 art. 7 n.º 1 the content and addressees of the report; only the deadlines are encoded.
-/

namespace Law.Acts.Varios.P2051

open Law

/-! ## Date helpers (CC art. 279 c)) -/

/-- Add `k` months; day clamped to the last day of the target month. -/
def addMonths (t : Date) (k : Nat) : Date :=
  let idx := t.m - 1 + k
  let y := t.y + idx / 12
  let m := idx % 12 + 1
  ⟨y, m, min t.d (Date.daysInMonth y m)⟩

/-- Add `k` years (as `12 k` months). -/
def addYears (t : Date) (k : Nat) : Date := addMonths t (12 * k)

example : addYears ⟨2024, 2, 29⟩ 50 = ⟨2074, 2, 28⟩ := by decide

/-! ## DL 125/2015 -/

/-- Source: DL 125/2015 [decreto] art. 8 n.º 1 (vigor 1900-01-01). The SP is appointed for a
three-year mandate: its end date from the appointment date. -/
def spMandateEnd (appointment : Date) : Date := addYears appointment 3

/-- Source: DL 125/2015 [decreto] art. 12 (vigor 1900-01-01). The DirEd homologates the EME internal
regulations within 180 days of the decree-law's entry into force. -/
def art12Deadline (entry : Date) : Date := entry.addDays 180

/-- Source: DL 125/2015 [decreto] art. 12 (vigor 1900-01-01). Timely homologation. -/
def art12Timely (entry homologation : Date) : Bool :=
  decide (entry ≤ homologation) && decide (homologation ≤ art12Deadline entry)

/-- The matters the regulations must define ("designadamente", so a minimum). -/
structure RegContent where
  organisation : Bool
  administration : Bool
  autonomy : Bool
  diplomaModels : Bool

/-- Source: DL 125/2015 [decreto] art. 12 a)-d) (vigor 1900-01-01). Minimum content of the EME
internal regulations (subject to CEME orientations). -/
def regContentOk (c : RegContent) (followsCemeOrientations : Bool) : Bool :=
  followsCemeOrientations && c.organisation && c.administration && c.autonomy && c.diplomaModels

/-! ## DL 8/2015 art. 4 -/

/-- Source: DL 8/2015 [corpo] art. 4 (vigor 2016-03-09). Until the flexibilisation regime is revised,
early old-age pension under DL 187/2007 art. 21 n.º 2 requires age ≥ 60 and ≥ 40 civil years with
relevant earnings. `revised = true` means the transitional rule no longer applies (`none`). -/
def antecipacaoOk (revised : Bool) (age civilYears : Nat) : Option Bool :=
  if revised then none else some (decide (60 ≤ age) && decide (40 ≤ civilYears))

theorem antecipacao_mono (a a' y y' : Nat) (ha : a ≤ a') (hy : y ≤ y') :
    antecipacaoOk false a y = some true → antecipacaoOk false a' y' = some true := by
  simp [antecipacaoOk]; omega

/-! ## DL 46/2015 -/

/-- Source: DL 46/2015 [decreto] art. 3 n.º 2 (vigor 1900-01-01). Value of the dação, in cents
(21 400 000 €), free of charges. -/
def dacaoValue : Cents := 2140000000

/-- Entry into force: art. 6, day after publication (2015-04-09). -/
def dl46Entry : Date := ⟨2015, 4, 10⟩

/-- Source: DL 46/2015 [decreto] art. 3 n.º 4 (vigor 1900-01-01). DGTF has 15 days from entry into
force to conclude the dação agreement. -/
def dacaoDeadline : Date := dl46Entry.addDays 15

theorem dacaoDeadline_value : dacaoDeadline = ⟨2015, 4, 25⟩ := by decide +kernel

/-- Source: DL 46/2015 [decreto] art. 5 n.º 1 (vigor 2015-04-10). The cession to the municipality
runs for 50 years from the date of the dação deed. -/
def cessionEnd (dacao : Date) : Date := addYears dacao 50

/-- Facts relevant to reversion. -/
structure EuroparqueState where
  /-- the public-interest purpose was changed, even partially -/
  purposeChanged : Bool
  /-- the Complexo was significantly altered (judgment) -/
  significantAlteration : Bool
  /-- prior and express consent of the State (DGTF) -/
  stateConsent : Bool

/-- Source: DL 46/2015 [decreto] art. 5 n.º 1 (vigor 2015-04-10). The Complexo returns wholly to the
State if the purpose changes (even partially) or it is significantly altered without prior express
consent. -/
def reverts (s : EuroparqueState) : Bool :=
  s.purposeChanged || (s.significantAlteration && !s.stateConsent)

theorem consent_does_not_cure_purpose_change (s : EuroparqueState) (h : s.purposeChanged = true) :
    reverts { s with stateConsent := true } = true := by
  simp [reverts, h]

/-! ## DL 24/2016 -/

/-- Ranking key for the art. 5 n.º 2 procedure (grades in hundredths of a valor). -/
structure N1Key where
  final : Nat
  continuous : Nat
  academic : Nat

/-- Source: DL 24/2016 [corpo] art. 6 n.º 1 (vigor 1900-01-01). Ordering by final internship grade,
ties broken in decreasing order by continuous-evaluation grade and then academic grade. -/
def n1Before (a b : N1Key) : Bool :=
  decide (a.final > b.final) ||
    (decide (a.final = b.final) &&
      (decide (a.continuous > b.continuous) ||
        (decide (a.continuous = b.continuous) && decide (a.academic > b.academic))))

theorem n1Before_asymm (a b : N1Key) : n1Before a b = true → n1Before b a = false := by
  simp [n1Before]; omega

/-- Source: DL 24/2016 [corpo] art. 6 n.º 2 (vigor 1900-01-01). 0–20 score = 70 % internship final
grade + 30 % curricular evaluation; in hundredths of a valor × 100 (exact). -/
def n2Score (internship curricular : Nat) : Nat := 70 * internship + 30 * curricular

theorem n2Score_le (i c : Nat) (hi : i ≤ 2000) (hc : c ≤ 2000) : n2Score i c ≤ 2000 * 100 := by
  unfold n2Score; omega

theorem n2Score_mono (i i' c c' : Nat) (hi : i ≤ i') (hc : c ≤ c') :
    n2Score i c ≤ n2Score i' c' := by
  unfold n2Score; omega

/-- Lowest element of a list. -/
def lowest : List Nat → Option Nat
  | [] => none
  | x :: xs => match lowest xs with
    | none => some x
    | some m => some (min x m)

theorem lowest_le : ∀ (l : List Nat) (x m : Nat), x ∈ l → lowest l = some m → m ≤ x
  | [], _, _, hx, _ => by cases hx
  | y :: ys, x, m, hx, h => by
    simp only [lowest] at h
    cases hl : lowest ys with
    | none =>
      rw [hl] at h; cases h
      cases hx with
      | head => exact Nat.le_refl _
      | tail _ hx' =>
        cases ys with
        | nil => cases hx'
        | cons z zs => simp [lowest] at hl; split at hl <;> cases hl
    | some m' =>
      rw [hl] at h; cases h
      cases hx with
      | head => exact Nat.min_le_left _ _
      | tail _ hx' => exact Nat.le_trans (Nat.min_le_right _ _) (lowest_le ys x m' hx' hl)

/-- Source: DL 24/2016 [corpo] art. 6 n.º 4 (vigor 1900-01-01). A grade not expressed
quantitatively (`none`) counts as the lowest quantitative grade among the candidates (`pool`),
including for tie-breaks. -/
def resolveGrade (pool : List Nat) (g : Option Nat) : Option Nat :=
  match g with
  | some x => some x
  | none => lowest pool

theorem qualitative_lowest_le (pool : List Nat) (x m : Nat) (hx : x ∈ pool)
    (h : resolveGrade pool none = some m) : m ≤ x :=
  lowest_le pool x m hx h

/-- Source: DL 24/2016 [corpo] art. 7 n.º 2 (vigor 1900-01-01). The option period, communicated with
the final list, is between 3 and 5 working days. -/
def optionPeriodOk (wd : Nat) : Bool := decide (3 ≤ wd) && decide (wd ≤ 5)

/-- Source: DL 24/2016 [corpo] art. 7 n.º 4 (vigor 1900-01-01). The contract is signed within 10
working days after the end of the option period (working-day index). -/
def contractDeadlineWD (listNotifiedWD optionWD : Nat) : Nat := listNotifiedWD + optionWD + 10

theorem contract_within_15wd (n p : Nat) (hp : optionPeriodOk p = true) :
    n + 13 ≤ contractDeadlineWD n p ∧ contractDeadlineWD n p ≤ n + 15 := by
  simp [optionPeriodOk] at hp; unfold contractDeadlineWD; omega

/-- Source: DL 24/2016 [corpo] art. 7 n.º 5 (vigor 1900-01-01). Recruited doctors are placed in the
first remuneration position of assistente, whatever their qualification. -/
def hiringPosition (_qualification : Nat) : Nat := 1

/-- Entry into force: art. 10, day after publication (2016-06-08). -/
def dl24Entry : Date := ⟨2016, 6, 9⟩

/-- Source: DL 24/2016 [corpo] art. 8 (vigor 1900-01-01). The first despacho of art. 4 n.º 1 is
published within five days from entry into force. -/
def art8Deadline : Date := dl24Entry.addDays 5

theorem art8Deadline_value : art8Deadline = ⟨2016, 6, 14⟩ := by decide +kernel

/-- Source: DL 24/2016 [corpo] art. 9 (vigor 1900-01-01). The regime lasts three years from entry
into force. -/
def regimeEnd : Date := addYears dl24Entry 3

/-- Source: DL 24/2016 [corpo] art. 9 (vigor 1900-01-01). Whether the regime applies on `d`. -/
def regimeInForce (d : Date) : Bool := decide (dl24Entry ≤ d) && decide (d ≤ regimeEnd)

theorem regimeEnd_value : regimeEnd = ⟨2019, 6, 9⟩ := by decide

/-! ## DL 151/2017 (amendments to the RHLC) -/

/-- Vehicles relevant to RHLC art. 3 n.º 4 f), g). -/
inductive Veh | C1 | D1 | agriI | agriII | agriIII | heavyIndustrial | other
  deriving DecidableEq, Repr

/-- Source: DL 151/2017 [decreto] art. 2 (vigor 1900-01-01). RHLC art. 3 n.º 4 f): a category C
licence also covers C1, agricultural category I, agricultural II and III after authorised training,
and heavy industrial machines. -/
def catCCovers (agriTraining : Bool) : Veh → Bool
  | .C1 | .agriI | .heavyIndustrial => true
  | .agriII | .agriIII => agriTraining
  | _ => false

/-- Source: DL 151/2017 [decreto] art. 2 (vigor 1900-01-01). RHLC art. 3 n.º 4 g): same for a
category D licence, with D1 instead of C1. -/
def catDCovers (agriTraining : Bool) : Veh → Bool
  | .D1 | .agriI | .heavyIndustrial => true
  | .agriII | .agriIII => agriTraining
  | _ => false

/-- An AM vehicle, for RHLC art. 20 n.º 1 a). -/
structure AMVehicle where
  twoWheels : Bool
  electric : Bool
  ccm3 : Nat
  maxKmh : Nat
  powerW : Nat

/-- Source: DL 151/2017 [decreto] art. 2 (vigor 1900-01-01). RHLC art. 20 n.º 1 a) i): two-wheel
moped, combustion ≤ 50 cm3 with ≤ 45 km/h, or electric with ≤ 4 kW. -/
def smallMoped (v : AMVehicle) : Bool :=
  v.twoWheels &&
    ((!v.electric && decide (v.ccm3 ≤ 50) && decide (v.maxKmh ≤ 45)) ||
      (v.electric && decide (v.powerW ≤ 4000)))

/-- Source: DL 151/2017 [decreto] art. 2 (vigor 1900-01-01). RHLC art. 20 n.º 1 a): AM at 14 for a
small moped with special training passed, otherwise at 16. -/
def amAgeOk (age : Nat) (v : AMVehicle) (trainingPassed : Bool) : Bool :=
  decide (16 ≤ age) || (smallMoped v && trainingPassed && decide (14 ≤ age))

/-- Source: DL 151/2017 [decreto] art. 2 (vigor 1900-01-01). RHLC art. 20 n.º 1 b): A1 and B1 at 16. -/
def a1b1MinAge : Nat := 16

/-- RHLC art. 10 n.º 1 b)-d) conditions (unchanged by the amendment, read as inputs). -/
structure Am790Docs where
  parentalAuth : Bool
  medical : Bool
  school7th : Bool
  examAfterTraining : Bool

/-- Source: DL 151/2017 [decreto] art. 2 (vigor 1900-01-01). RHLC art. 10 n.º 1: AM licence with
restriction 790 for ages 14–15 meeting the conditions (a) parental authorisation on the IMT model). -/
def am790Issuable (age : Nat) (d : Am790Docs) : Bool :=
  decide (14 ≤ age) && decide (age < 16) && d.parentalAuth && d.medical && d.school7th &&
    d.examAfterTraining

/-- Source: DL 151/2017 [decreto] art. 2 (vigor 1900-01-01). RHLC art. 10 n.os 4–5: restriction 790
lapses at 16; the licence stays valid. -/
def restriction790Active (age : Nat) : Bool := decide (age < 16)

/-- Source: DL 151/2017 [decreto] art. 2 (vigor 1900-01-01). RHLC art. 18 n.º 1 d): no licence from
another EU/EEA State, unless surrendered for exchange. -/
def art18dOk (holdsEuLicence surrenders : Bool) : Bool := !holdsEuLicence || surrenders

theorem am790_age_band (age : Nat) (d : Am790Docs) (h : am790Issuable age d = true) :
    14 ≤ age ∧ restriction790Active age = true := by
  simp [am790Issuable, restriction790Active] at *; omega

theorem am_at16_no_training (age : Nat) (v : AMVehicle) (h : 16 ≤ age) : amAgeOk age v false = true := by
  simp [amAgeOk, h]

theorem restriction790_lapses (age : Nat) : restriction790Active age = false ↔ 16 ≤ age := by
  simp [restriction790Active]

/-- Entry into force: art. 7, day after publication (2017-12-07). -/
def dl151Entry : Date := ⟨2017, 12, 8⟩

/-- Source: DL 151/2017 [decreto] art. 5 (vigor 1900-01-01). Holders of special licences issued
before entry into force must request the AM/790 card within one year, exam exempt. -/
def art5_2017Deadline : Date := addYears dl151Entry 1

/-- Source: DL 151/2017 [decreto] art. 5 (vigor 1900-01-01). Whether a request is timely (and then
exam-exempt) for a special licence issued at `issued`. -/
def art5_2017ExamExempt (issued request : Date) : Bool :=
  decide (issued < dl151Entry) && decide (request ≤ art5_2017Deadline)

theorem art5_2017_deadline_value : art5_2017Deadline = ⟨2018, 12, 8⟩ := by decide

/-! ## DL 98/2018 -/

/-- Last day of quarter `q` (1–4). -/
def quarterEnd (y q : Nat) : Date :=
  match q with
  | 1 => ⟨y, 3, 31⟩
  | 2 => ⟨y, 6, 30⟩
  | 3 => ⟨y, 9, 30⟩
  | _ => ⟨y, 12, 31⟩

/-- Source: DL 98/2018 [corpo] art. 3 (vigor 1900-01-01). Municipalities send the information
within the 10 days following the end of each quarter. -/
def reportDeadline (y q : Nat) : Date := (quarterEnd y q).addDays 10

example : reportDeadline 2019 4 = ⟨2020, 1, 10⟩ := by decide +kernel

/-- Source: DL 98/2018 [corpo] art. 7 (vigor 1900-01-01). Organic statutes adapted within 180 days
of the start of vigência. -/
def organicDeadline (entry : Date) : Date := entry.addDays 180

/-- Source: DL 98/2018 [corpo] art. 9 n.º 1 (vigor 2018-12-02). Effects from 2019-01-01. -/
def dl98Effects : Date := ⟨2019, 1, 1⟩

/-- Source: DL 98/2018 [corpo] art. 9 (vigor 2018-12-02). For 2019, a municipality not wishing to
exercise the competences communicates it to DGAL, after deliberation, within 60 calendar days of
entry into force. -/
def optOutTimely (entry communication : Date) (deliberated : Bool) : Bool :=
  deliberated && decide (communication ≤ entry.addDays 60)

theorem optOut_example : (Date.addDays ⟨2018, 12, 2⟩ 60) = ⟨2019, 1, 31⟩ ∧
    dl98Effects < Date.addDays ⟨2018, 12, 2⟩ 60 := by decide +kernel

/-! ## DL 71/2018 art. 2 -/

inductive LightKind | passenger | mixed | goods
  deriving DecidableEq, Repr

structure Vehicle where
  kind : LightKind
  axles : Nat
  grossKg : Nat
  seats : Nat
  /-- height at the vertical of the first axle, mm -/
  heightMm : Nat
  /-- permanent or insertable mechanical four-wheel drive (electric-driven axles excluded, n.º 3) -/
  mech4wd : Bool
  autoPayment : Bool
  euro6 : Bool

/-- Common conditions of n.os 1 and 2 (n.º 3: only mechanical 4WD counts). -/
def commonOk (v : Vehicle) : Bool :=
  decide (v.axles = 2) && decide (1100 ≤ v.heightMm) && decide (v.heightMm < 1300) && !v.mech4wd &&
    v.autoPayment && v.euro6

/-- Source: DL 71/2018 [corpo] art. 2 n.º 1 (vigor 2022-01-23). Passenger/mixed, 2300 < kg ≤ 3500,
≥ 5 seats. -/
def class1N1 (v : Vehicle) : Bool :=
  decide (v.kind ≠ .goods) && decide (2300 < v.grossKg) && decide (v.grossKg ≤ 3500) &&
    decide (5 ≤ v.seats) && commonOk v

/-- Source: DL 71/2018 [corpo] art. 2 n.º 2 (vigor 2022-01-23). Passenger/mixed/goods, ≤ 2300 kg. -/
def class1N2 (v : Vehicle) : Bool := decide (v.grossKg ≤ 2300) && commonOk v

/-- Source: DL 71/2018 [corpo] art. 2 n.os 1-3 (vigor 2022-01-23). Class-1 toll under this article. -/
def class1 (v : Vehicle) : Bool := class1N1 v || class1N2 v

theorem class1_cases_disjoint (v : Vehicle) : ¬ (class1N1 v = true ∧ class1N2 v = true) := by
  simp [class1N1, class1N2]; intros; omega

theorem goods_heavy_never_class1 (v : Vehicle) (hk : v.kind = .goods) (hw : 2300 < v.grossKg) :
    class1 v = false := by
  simp [class1, class1N1, class1N2, hk]; omega

/-! ## DL 96/2021 -/

structure Procedure where
  worksOrConcession : Bool
  value : Cents
  publicInfraOrEquipment : Bool
  directAwardOrPriorConsultation : Bool
  objectivelyInapt : Bool
  noPublicFruition : Bool
  publicHousing : Bool

def scopeThreshold : Cents := 500000000

/-- Source: DL 96/2021 [corpo] art. 4 (vigor 2025-09-30). Scope: works/concession procedures of value
≥ 5 000 000 € (or lower, if the contracting entity opts in, n.º 3) for public infrastructure or
equipment, outside the exclusions of n.º 2. -/
def inScope (p : Procedure) (optIn : Bool) : Bool :=
  p.worksOrConcession && p.publicInfraOrEquipment && (decide (scopeThreshold ≤ p.value) || optIn) &&
    !p.directAwardOrPriorConsultation && !p.objectivelyInapt && !p.noPublicFruition &&
    !p.publicHousing

theorem optIn_cannot_override_exclusions (p : Procedure)
    (h : p.directAwardOrPriorConsultation || p.objectivelyInapt || p.noPublicFruition ||
      p.publicHousing) : inScope p true = false := by
  obtain ⟨a, b, c, d, e, f, g⟩ := p
  cases d <;> cases e <;> cases f <;> cases g <;> simp_all [inScope]

def artFloor : Cents := 5000000
def artCap : Cents := 100000000

/-- How the value is set: on a mandatory base price (n.º 1 a)) or without one (n.º 1 b)). -/
inductive Basis | basePrice (p : Cents) | noBasePrice

/-- Source: DL 96/2021 [corpo] art. 5 n.os 1, 3, 4 (vigor 1900-01-01). Literal reading: a) value is
1 % of the base price, or more by reasoned decision; b) a value ≥ 50 000 €; in all cases ≤ 1 000 000 €
unless reasoned decision. -/
def valueOkLiteral (b : Basis) (v : Cents) (reasonedAbove1pct reasonedAboveCap : Bool) : Bool :=
  (match b with
    | .basePrice p => decide (v * 100 = p) || (reasonedAbove1pct && decide (v * 100 > p))
    | .noBasePrice => decide (artFloor ≤ v)) &&
  (decide (v ≤ artCap) || reasonedAboveCap)

/-- Source: DL 96/2021 [corpo] art. 5 n.os 1 a), 4 (vigor 1900-01-01). Capped reading of a): 1 % of
the base price limited to 1 000 000 € (absent reasoned decisions). -/
def capped (p : Cents) : Cents := min (p / 100) artCap

theorem onePct_at_threshold : scopeThreshold / 100 = artFloor := by decide

theorem literal_large_needs_decision (p v : Int) (hp : 100 * artCap < p) :
    valueOkLiteral (.basePrice p) v false false = false := by
  simp only [valueOkLiteral, artCap, Cents] at *
  by_cases h1 : v * 100 = p
  · have h2 : ¬ v ≤ 100000000 := by
      intro h3; subst h1; omega
    simp [h1, h2]
  · simp [h1]

theorem capped_reading_always_admissible (p : Cents) (hp : 0 ≤ p) :
    0 ≤ capped p ∧ capped p ≤ artCap := by
  unfold capped artCap Cents at *; constructor <;> omega

/-- Source: DL 96/2021 [corpo] art. 8 n.º 1 (vigor 1900-01-01). Contracting entities communicate the
integrated works of art within 30 days after definitive reception. -/
def communicateDeadline (definitiveReception : Date) : Date := definitiveReception.addDays 30

/-! ## DL 100/2023 art. 2 -/

def extensionStart : Date := ⟨2026, 10, 26⟩

/-- Source: DL 100/2023 [corpo] art. 2 n.º 1 (vigor 2026-10-02). Total extension at most two years
counted from 2026-10-26. -/
def extensionMaxEnd : Date := addYears extensionStart 2

structure Extension where
  /-- new licence procedure not concluded / its effects suspended / operational transition not
  concluded with continuity and safety -/
  groundNotConcluded : Bool
  groundSuspended : Bool
  groundTransition : Bool
  reasonedDespacho : Bool
  newEnd : Date
  /-- end of the time estimated strictly necessary for the ground to cease (n.º 2) -/
  estimatedNeedEnd : Date

/-- Source: DL 100/2023 [corpo] art. 2 n.os 1-2 (vigor 2026-10-02). An extension is lawful if it
rests on one of the grounds, by reasoned despacho, ends no later than 2028-10-26 and no later than
the estimated need. -/
def extensionOk (e : Extension) : Bool :=
  (e.groundNotConcluded || e.groundSuspended || e.groundTransition) && e.reasonedDespacho &&
    decide (e.newEnd ≤ extensionMaxEnd) && decide (e.newEnd ≤ e.estimatedNeedEnd)

/-- Source: DL 100/2023 [corpo] art. 2 n.º 4 (vigor 2026-10-02). No fees are due for the extension. -/
def extensionFee : Cents := 0

/-- Source: DL 100/2023 [corpo] art. 2 n.º 3 (vigor 2026-10-02). An extended licence ceases when the
new licences take effect and continuity/safety is declared ensured. -/
def extendedLicenceCeased (newLicencesEffective continuityDeclared : Bool) : Bool :=
  newLicencesEffective && continuityDeclared

theorem extension_end_bound (e : Extension) (h : extensionOk e = true) :
    e.newEnd ≤ (⟨2028, 10, 26⟩ : Date) := by
  have hmax : extensionMaxEnd = ⟨2028, 10, 26⟩ := by decide
  simp only [extensionOk, Bool.and_eq_true, decide_eq_true_eq] at h
  rw [← hmax]; exact h.1.2

/-! ## DL 80-A/2023 art. 2 -/

structure Candidate where
  licEducBasica : Bool
  groupInAnnex : Bool
  levelVIAccess2ndCycle : Bool
  meetsGroupRequirements : Bool
  licenciado : Bool
  licInArea : Bool
  ectsInArea : Nat

/-- Source: DL 80-A/2023 [decreto] art. 2 n.º 1 (vigor 1900-01-01). Training requirements. -/
def meetsN1 (c : Candidate) : Bool :=
  (c.licEducBasica && c.groupInAnnex) || (c.levelVIAccess2ndCycle && c.meetsGroupRequirements)

/-- Source: DL 80-A/2023 [decreto] art. 2 n.º 2 (vigor 1900-01-01). Fallback: licenciado in the
area, or with ≥ 120 ECTS in the area. -/
def meetsN2 (c : Candidate) : Bool := c.licenciado && (c.licInArea || decide (120 ≤ c.ectsInArea))

/-- Source: DL 80-A/2023 [decreto] art. 2 n.os 1-2 (vigor 1900-01-01). Hireable given the pool: n.º 2
only when no candidate meets n.º 1. -/
def hireable (pool : List Candidate) (c : Candidate) : Bool :=
  meetsN1 c || (pool.all (fun x => !meetsN1 x) && meetsN2 c)

theorem n2_blocked_if_n1_exists (pool : List Candidate) (c x : Candidate) (hx : x ∈ pool)
    (h1 : meetsN1 x = true) (hc : meetsN1 c = false) : hireable pool c = false := by
  unfold hireable
  have : pool.all (fun x => !meetsN1 x) = false := by
    rw [Bool.eq_false_iff]; intro hall
    have := List.all_eq_true.mp hall x hx
    simp [h1] at this
  simp [hc, this]

/-! ## DL 51/2025 -/

/-- First index whose pay is strictly above `r`. -/
def firstAbove (table : List Cents) (r : Cents) : Option Nat :=
  table.findIdx? (fun p => decide (r < p))

/-- Source: DL 51/2025 [decreto] art. 6 n.º 3 a)-b) (vigor 1900-01-01). Transition into the annex III
transitional table: the position with the pay immediately above the current pay; if that gain is
≤ 28 €, the next position. Returns the new pay. -/
def reposition (table : List Cents) (r : Cents) : Option Cents :=
  match firstAbove table r with
  | none => none
  | some i =>
    match table[i]? with
    | none => none
    | some p => if p - r ≤ 2800 then table[i + 1]? else some p

/-- Source: DL 51/2025 [decreto] art. 6 n.º 2 (vigor 1900-01-01). Those able to progress in 2025
(2023/2024 evaluation) are first repositioned on the old scale, then transition. -/
def transitionBase (canProgress2025 : Bool) (current oldScaleNext : Cents) : Cents :=
  if canProgress2025 then oldScaleNext else current

/-- Source: DL 51/2025 [decreto] art. 6 n.º 1 (vigor 1900-01-01). Performance points are kept, except
for those in n.º 2. -/
def pointsKept (canProgress2025 : Bool) : Bool := !canProgress2025

/-- Source: DL 51/2025 [decreto] art. 6 n.º 4 (vigor 1900-01-01). Update dates of the annex III table. -/
def tableUpdates : List Date := [⟨2025, 1, 1⟩, ⟨2026, 1, 1⟩]

/-- Strictly increasing table. -/
def Ascending : List Cents → Prop
  | [] => True
  | [_] => True
  | a :: b :: t => a < b ∧ Ascending (b :: t)

theorem getElem?_ascending_succ : ∀ (l : List Cents) (i : Nat) (p q : Cents), Ascending l →
    l[i]? = some p → l[i + 1]? = some q → p < q
  | [], _, _, _, _, h, _ => by simp at h
  | [_], i, _, _, _, _, h => by simp at h
  | a :: b :: t, 0, p, q, hA, hp, hq => by
    simp at hp hq; subst hp; subst hq; exact hA.1
  | a :: b :: t, i + 1, p, q, hA, hp, hq => by
    simp only [List.getElem?_cons_succ] at hp hq
    exact getElem?_ascending_succ (b :: t) i p q hA.2 hp hq

theorem reposition_raises_pay (table : List Cents) (r q : Cents) (hA : Ascending table)
    (h : reposition table r = some q) : r < q := by
  unfold reposition at h
  cases hf : firstAbove table r with
  | none => simp [hf] at h
  | some i =>
    rw [hf] at h
    have hi := List.findIdx?_eq_some_iff_getElem.mp hf
    obtain ⟨hlt, hpi, _⟩ := hi
    have hget : table[i]? = some table[i] := List.getElem?_eq_getElem hlt
    simp only [hget] at h
    have hr : r < table[i] := by simpa using hpi
    split at h
    · exact Int.lt_trans hr (getElem?_ascending_succ table i _ _ hA hget h)
    · cases h; exact hr

/-- Month index `12 y + (m - 1)`. -/
def monthIdx (y m : Nat) : Nat := 12 * y + (m - 1)

/-- Month in which 10 years from the start of the contract are completed. -/
def completionMonth (start : Date) : Nat := monthIdx start.y start.m + 120

def windowStart : Nat := monthIdx 2027 1
def windowEnd : Nat := monthIdx 2028 12

/-- Source: DL 51/2025 [decreto] art. 7 n.º 1 (vigor 1900-01-01). Covered: at least 10 years of
service at some point during 2027–2028. -/
def art7Covered (start : Date) : Bool := decide (completionMonth start ≤ windowEnd)

/-- Source: DL 51/2025 [decreto] art. 7 n.º 2 (vigor 1900-01-01). Reposition month: the month after
the 10 years are completed (literal). -/
def art7RepositionMonth (start : Date) : Nat := completionMonth start + 1

/-- Finding (depends on the reading): anyone covered who completed 10 years before December 2026
gets, by n.º 2, a reposition month before 2027. There is no defect if n.º 2 only governs those who
complete the 10 years during 2027–2028 and n.º 1 repositions the others. -/
theorem art7_literal_before_window (start : Date)
    (h : completionMonth start + 1 < windowStart) :
    art7Covered start = true ∧ art7RepositionMonth start < windowStart := by
  simp [art7Covered, art7RepositionMonth, windowStart, windowEnd, monthIdx] at *; omega

/-- Finding (depends on the reading, as the previous one): someone completing 10 years in December
2028 is covered, but the reposition month is January 2029. There is no defect if the window is the
one for completing the years, not for the repositioning. -/
theorem art7_dec2028_outside_window :
    art7Covered ⟨2018, 12, 15⟩ = true ∧ windowEnd < art7RepositionMonth ⟨2018, 12, 15⟩ := by
  decide

/-! ## DL 2/2026 -/

/-- Source: DL 2/2026 [corpo] art. 2 n.º 2 (vigor 1900-01-01). Regional proximity: ≤ 60 km between
the worker's home ULS and the ULS running the centralised service. -/
def regionalProximity (km : Nat) : Bool := decide (km ≤ 60)

/-- Source: DL 2/2026 [corpo] art. 2 n.º 1 (vigor 1900-01-01). Centralisation: two or more ULS with
regional proximity, when simultaneous operation of an emergency service in each is not possible.
`distancesKm`: distance from each participating ULS other than the host to the host ULS. -/
def centralisationAllowed (distancesKm : List Nat) (simultaneousImpossible : Bool) : Bool :=
  decide (1 ≤ distancesKm.length) && distancesKm.all regionalProximity && simultaneousImpossible

/-- Source: DL 2/2026 [corpo] art. 7 (vigor 1900-01-01). Semiannual evaluation; the first six
months after entry into force (k = 0, 1, …). -/
def evaluationDue (entry : Date) (k : Nat) : Date := addMonths entry (6 * (k + 1))

example : evaluationDue ⟨2026, 1, 15⟩ 0 = ⟨2026, 7, 15⟩ := by decide

end Law.Acts.Varios.P2051
