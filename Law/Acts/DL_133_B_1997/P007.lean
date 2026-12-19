import Law.Common

/-!
# DL 133-B/1997 (regime jurídico das prestações familiares) — batch 007

Articles: 7, 8, 15, 19, 21, 25, 31, 32, 34, 35, 41, 48, 49, 56, 60, 63, 65, 77. All are formalized; nothing is
triaged.

* art. 7 / art. 21: eligibility for the disability supplement ("bonificação por deficiência"): descendant aged 10 or
  less, with a disability, needing individual pedagogical/therapeutic support or attending a specialised
  rehabilitation establishment.
* art. 8: eligibility for the special-education subsidy (age under 24, for-profit or cooperative establishment, or
  for-profit specialised support outside the establishment).
* art. 15: contribution/service condition and its 12-month window, the pensioner exemptions (n.º 3/4), the window for
  a deceased beneficiary (n.º 5), the equivalence between regimes (n.º 6).
* art. 19: age limits of the "subsídio familiar a crianças e jovens", the three-year extension (n.º 3), the
  grant ceiling of two thirds of the RMMG (n.º 4).
* art. 25: permanent third-party assistance (at least six hours a day, possibly by several persons, excluding persons
  themselves lacking autonomy).
* art. 31: the four income brackets indexed to the annual RMMG and the composition of the amount.
* art. 32: the age bands of the disability supplement.
* art. 34 / art. 49: the six-month application period, its three possible starting points, and the month in which
  continuous benefits start (timely, late, judicial decision, third-party assistance).
* art. 35: monthly payment cases, the school year (1 Sep – 31 Aug) and the keep-until-end-of-school-year rule.
* art. 41: grounds for cessation, pensioner carve-outs and the date cessation takes effect.
* art. 48: who may apply; art. 56: 30-day declaration duty; art. 60: 31 October deadline for school proof;
  art. 63: 30-day period after a missing-document notice; art. 65: the two coima frames (escudos);
  art. 77: funeral subsidy in closed-group regimes.

Modelling choices and readings:
* Months are absolute indices (`Nat`, e.g. `year*12 + month - 1`); "o 2.º mês anterior" to month `R` is `R - 2`, so
  the window of art. 15 n.º 2 and of art. 41 n.º 1 b) is months `R-14 … R-3`. "As condições ... devem verificar-se nos
  12 meses" is read as: at least one month with a record (or service) in that window; art. 41 n.º 1 b) (cessation
  after 12 consecutive months without any record) confirms this reading — `art15_art41_complementary`.
* Art. 15 n.º 4 is read as a restriction of n.º 3: occupational-risk pensioners of the social security system are
  exempt only with permanent incapacity ≥ 2/3 (incapacity in per-mille). The same for art. 41 n.º 3 vs n.º 2.
* Art. 15 n.º 6: records in either regime count; modelled as the pointwise "or" of the two record functions.
* Art. 19: "Dos 16 aos 18 anos" etc. read as half-open intervals `[16,18)`, `[18,21)`, `[21,24)`; ages in completed
  years. "Nível subsequente" = any higher level. Art. 19 n.º 3 "alargados até três anos": the medically justified
  extension (an input) is capped at 3 years. The course level of n.º 2 (fixed by art. 20) is an input.
* Art. 31 n.º 3: the annual RMMG (including holiday and Christmas pay) is a parameter; the text does not give the
  multiplier. The base amounts, the infant and third-child increases and the supplement are parameters (fixed by
  regulation); n.º 5 ("podem ser majorados") is a policy switch.
* Art. 34 n.º 3 counts six months "subsequentes" to the trânsito em julgado; at month granularity this is read as
  request month ≤ trânsito month + 6, the same window as art. 49 n.º 3.
* Art. 48 n.º 3 c) "maior de 16 anos" read as age (completed years) ≥ 16.
* Art. 63: the 30 days are counted from the date of the communication (an input; the text does not say).
* Art. 65: amounts kept in escudos as written; the text gives no euro conversion.

Notes (not findings):
* DL 176/2003 art. 56 n.º 1 a) derogates this act "na parte relativa às prestações reguladas neste diploma", and its
  art. 55 maintains the disability supplement of this act; arts. 19, 31 and 35 (subsídio familiar) are therefore of
  residual application. They are formalized as written.
* Arts. 7 and 21 (version in force since 2019-09-07) limit the disability supplement to descendants aged 10 or less,
  but arts. 19 n.º 1 e) and 32 b)/c) were not adapted: `art19e_subsumed_by_a` shows that alínea e) adds nothing to
  alínea a), and `art32_only_band_a_reachable` that bands b) and c) are now unreachable. Dead but harmless text.
* Art. 65 n.º 2 punishes only "falsas declarações" under arts. 53 and 58, not omissions, and (unlike n.º 1) does not
  require an undue grant; the two frames touch at 50 000$00 (`art65_frames_touch`).

Findings: none.
-/

namespace Law.Acts.DL_133_B_1997.P007

open Law

/-! ## Art. 7 and art. 21 — disability supplement eligibility -/

/-- Facts about a descendant relevant to the disability supplement. -/
structure DisabilityFacts where
  age : Nat
  /-- loss or anomaly (congenital or acquired) of a psychological, intellectual, physiological or anatomical
  structure or function; for art. 7, a physical, organic, sensory, motor or mental disability -/
  disabled : Bool
  /-- art. 21 a): needs individual specific pedagogical and/or therapeutic support -/
  needsSupport : Bool
  /-- art. 21 b): attends, is boarded in, or is in a position to attend a specialised rehabilitation establishment -/
  specialisedEstablishment : Bool
  deriving Repr

/-- Source: DL 133-B/1997 [corpo] art. 7 (vigor 2019-09-07). Purpose test of the disability supplement: descendant
aged ≤ 10 with a disability that makes pedagogical or therapeutic support necessary. -/
def art7Covered (f : DisabilityFacts) : Bool :=
  f.age ≤ 10 && f.disabled && f.needsSupport

/-- Source: DL 133-B/1997 [corpo] art. 21 (vigor 2019-09-07). Definition of a disabled child for the supplement:
aged ≤ 10, with a disability, and in situation a) (support needed) or b) (specialised establishment). -/
def art21Disabled (f : DisabilityFacts) : Bool :=
  f.age ≤ 10 && f.disabled && (f.needsSupport || f.specialisedEstablishment)

/-- Art. 7's purpose test implies art. 21's definition. -/
theorem art7_implies_art21 (f : DisabilityFacts) : art7Covered f = true → art21Disabled f = true := by
  unfold art7Covered art21Disabled
  cases f.needsSupport <;> cases f.disabled <;> cases decide (f.age ≤ 10) <;> simp_all

/-- Nobody older than 10 qualifies for the supplement. -/
theorem art21_age_cap (f : DisabilityFacts) (h : 10 < f.age) : art21Disabled f = false := by
  unfold art21Disabled
  have : decide (f.age ≤ 10) = false := by simp; omega
  simp [this]

/-! ## Art. 8 — special-education subsidy -/

/-- Inputs of art. 8. -/
structure SpecialEdFacts where
  age : Nat
  disabled : Bool
  /-- specific special-education measures apply -/
  specialEdMeasures : Bool
  /-- the measures necessarily imply attending a private for-profit or a cooperative establishment -/
  attendsForProfitOrCoop : Bool
  /-- or specific educational support by a for-profit specialised entity outside the establishment -/
  forProfitSupportOutside : Bool
  deriving Repr

/-- Source: DL 133-B/1997 [corpo] art. 8 (vigor 1900-01-01). Eligibility for the monthly special-education
subsidy: disabled child or young person under 24 subject to special-education measures implying attendance of a
for-profit/cooperative establishment or for-profit specialised support outside the establishment. -/
def art8Eligible (f : SpecialEdFacts) : Bool :=
  f.age < 24 && f.disabled && f.specialEdMeasures && (f.attendsForProfitOrCoop || f.forProfitSupportOutside)

/-! ## Art. 15 — contribution / service condition -/

/-- Regime of the beneficiary. -/
inductive Regime | geral | funcaoPublica
  deriving DecidableEq, Repr

/-- Kind of benefit for the reference month of art. 15 n.º 2. -/
inductive GrantKind | continuada | unica
  deriving DecidableEq, Repr

/-- `true` iff some month in `start … start+len-1` satisfies `p`. -/
def anyIn (p : Nat → Bool) (start len : Nat) : Bool := (List.range len).any (fun i => p (start + i))

/-- Source: DL 133-B/1997 [corpo] art. 15 n.º 2 (vigor 1999-08-30). The 12 months preceding the 2nd month before
the reference month `r` (request month for continuous benefits, event month for one-off ones): months `r-14 … r-3`;
the condition holds if some month in it has a record (n.º 1 a)) or service (n.º 1 b)). -/
def window15 (rec : Nat → Bool) (r : Nat) : Bool := anyIn rec (r - 14) 12

/-- Source: DL 133-B/1997 [corpo] art. 15 n.º 2 (vigor 1999-08-30). Reference month: request month (a) or event
month (b). -/
def refMonth (k : GrantKind) (requestMonth eventMonth : Nat) : Nat :=
  match k with
  | .continuada => requestMonth
  | .unica => eventMonth

/-- Pensioner status of the beneficiary. -/
inductive Pensioner
  | none
  | ordinary
  /-- occupational-risk pensioner of the social security system, permanent incapacity in per-mille -/
  | occupationalSS (incapacityPermille : Nat)
  deriving DecidableEq, Repr

/-- Two thirds threshold, on per-mille. -/
def atLeastTwoThirds (permille : Nat) : Bool := 2000 ≤ 3 * permille

/-- Source: DL 133-B/1997 [corpo] art. 15 n.º 3 (vigor 1999-08-30); n.º 4: pensioners are exempt; occupational-risk
pensioners of the social security only with permanent incapacity ≥ 2/3. -/
def art15Exempt : Pensioner → Bool
  | .none => false
  | .ordinary => true
  | .occupationalSS p => atLeastTwoThirds p

/-- Inputs of art. 15. -/
structure Art15Input where
  kind : GrantKind
  requestMonth : Nat
  eventMonth : Nat
  pensioner : Pensioner
  /-- record of remunerations (regime geral) per month -/
  recGeral : Nat → Bool
  /-- service (função pública) per month -/
  servFP : Nat → Bool
  /-- n.º 6: transition between regimes, periods proven -/
  transition : Bool
  regime : Regime
  /-- n.º 5: month of death, if the beneficiary died before the request -/
  deathMonth : Option Nat

/-- Source: DL 133-B/1997 [corpo] art. 15 n.º 1 (vigor 1999-08-30); n.º 6: the per-month condition (record for the
regime geral, service for the função pública), the other regime's periods counting on transition. -/
def art15Monthly (i : Art15Input) (m : Nat) : Bool :=
  match i.regime with
  | .geral => i.recGeral m || (i.transition && i.servFP m)
  | .funcaoPublica => i.servFP m || (i.transition && i.recGeral m)

/-- Source: DL 133-B/1997 [corpo] art. 15 n.º 5 (vigor 1999-08-30). With a beneficiary deceased before the request,
the window is the 12 months before the month of death (`d-12 … d-1`); otherwise n.º 2's window. Pensioners exempt
per n.º 3/4. -/
def art15Met (i : Art15Input) : Bool :=
  art15Exempt i.pensioner ||
    match i.deathMonth with
    | some d => anyIn (art15Monthly i) (d - 12) 12
    | none => window15 (art15Monthly i) (refMonth i.kind i.requestMonth i.eventMonth)

/-- n.º 4 restricts n.º 3: an occupational-risk pensioner with incapacity below 2/3 is not exempt. -/
theorem art15_occupational_below_two_thirds (p : Nat) (h : 3 * p < 2000) :
    art15Exempt (.occupationalSS p) = false := by
  simp [art15Exempt, atLeastTwoThirds]; omega

/-! ## Art. 41 — cessation -/

/-- Inputs of art. 41. -/
structure Art41Input where
  regime : Regime
  pensioner : Pensioner
  /-- n.º 1 a): some condition of attribution no longer met, not leading to suspension -/
  conditionLost : Bool
  /-- regime geral: month of remuneration record -/
  recGeral : Nat → Bool
  /-- month of verification of the right -/
  verifMonth : Nat
  /-- n.º 1 b): the beneficiary started service under the função pública regime -/
  startedFP : Bool
  /-- n.º 1 c): employment relationship ceased or suspended -/
  employmentEnded : Bool
  /-- n.º 1 c): situation of art. 37 g) (maintenance of the right) -/
  art37g : Bool
  /-- n.º 1 d): the descendant married -/
  descendantMarried : Bool
  /-- n.º 1 d) / art. 17 n.º 2 a): married descendant still counts as dependant -/
  marriedStillDependant : Bool

/-- Source: DL 133-B/1997 [corpo] art. 17 n.º 2 a) (vigor 1900-01-01). A married descendant living with the
beneficiary is a dependant if monthly income is below twice the social pension (a parameter). -/
def art17MarriedDependant (cohabits : Bool) (income socialPension : Cents) : Bool :=
  cohabits && decide (income < 2 * socialPension)

/-- Source: DL 133-B/1997 [corpo] art. 41 n.º 1 (vigor 1999-08-30); n.º 2 and 3: grounds for cessation; alíneas b)
and c) do not apply to pensioners, and b) does not apply to occupational-risk pensioners with incapacity ≥ 2/3
(it does apply below 2/3). -/
def art41Ceases (i : Art41Input) : Bool :=
  let bApplies := match i.pensioner with
    | .none => true
    | .ordinary => false
    | .occupationalSS p => !atLeastTwoThirds p
  let cApplies := i.pensioner == .none
  let a := i.conditionLost
  let b := bApplies && i.regime == .geral && !window15 i.recGeral i.verifMonth && !i.startedFP
  let c := cApplies && i.regime == .funcaoPublica && i.employmentEnded && !i.art37g
  let d := i.descendantMarried && !i.marriedStillDependant
  a || b || c || d

/-- Source: DL 133-B/1997 [corpo] art. 41 n.º 4 (vigor 1999-08-30). Cessation takes effect at the start of the month
following the month of the fact. -/
def art41EffectMonth (factMonth : Nat) : Nat := factMonth + 1

/-- Art. 15 n.º 2 (entry) and art. 41 n.º 1 b) (exit) use the same window: for the regime geral, without a start of
public service, the right ceases on ground b) exactly when the art. 15 condition would fail for that month. -/
theorem art15_art41_complementary (rec : Nat → Bool) (r : Nat) (i : Art41Input)
    (hr : i.recGeral = rec) (hm : i.verifMonth = r) (hg : i.regime = .geral) (hp : i.pensioner = .none)
    (ha : i.conditionLost = false) (hs : i.startedFP = false) (hd : i.descendantMarried = false) :
    art41Ceases i = !window15 rec r := by
  simp [art41Ceases, hr, hm, hg, hp, ha, hs, hd]

/-! ## Art. 19 — age limits of the subsídio familiar a crianças e jovens -/

/-- Education level (art. 20 n.º 2: level fixed by the entry qualification). -/
inductive Level | basico | secundario | superior
  deriving DecidableEq, Repr

def Level.rank : Level → Nat
  | .basico => 0 | .secundario => 1 | .superior => 2

/-- Inputs of art. 19. -/
structure Art19Input where
  age : Nat
  /-- enrolled (or in a final-course internship, or in vocational training per n.º 2) at this level -/
  level : Option Level
  /-- n.º 3: medical declaration of illness/accident preventing normal school progress; extension in years -/
  extension : Nat
  /-- meets art. 21 (disability supplement conditions) -/
  supplementConditions : Bool
  /-- n.º 4: grants, training allowance or internship pay received (cents per month) -/
  grant : Cents
  /-- RMMG (parameter) -/
  rmmg : Cents

/-- Source: DL 133-B/1997 [corpo] art. 19 n.º 1 b)-d) (vigor 1999-08-30); n.º 2 and 3: the student cases,
with the upper limits extended by up to three years on medical declaration. -/
def art19Student (i : Art19Input) : Bool :=
  let e := min i.extension 3
  match i.level with
  | none => false
  | some l =>
    (16 ≤ i.age && i.age < 18 + e && l.rank ≥ 0) ||
    (18 ≤ i.age && i.age < 21 + e && l.rank ≥ 1) ||
    (21 ≤ i.age && i.age < 24 + e && l.rank ≥ 2)

/-- Source: DL 133-B/1997 [corpo] art. 19 n.º 4 (vigor 1999-08-30). Student cases require grants etc. below two
thirds of the RMMG. -/
def art19GrantOk (i : Art19Input) : Bool := decide (3 * i.grant < 2 * i.rmmg)

/-- Source: DL 133-B/1997 [corpo] art. 19 n.º 1 (vigor 1999-08-30). Entitlement by age: a) under 16; b)-d) students
(n.º 4 grant ceiling); e) under 24 if meeting the disability-supplement conditions. -/
def art19Eligible (i : Art19Input) : Bool :=
  i.age < 16 || (art19Student i && art19GrantOk i) || (i.age < 24 && i.supplementConditions)

/-- With art. 21's age cap (≤ 10), alínea e) adds nobody to alínea a). -/
theorem art19e_subsumed_by_a (f : DisabilityFacts) (i : Art19Input) (hage : i.age = f.age)
    (hs : i.supplementConditions = art21Disabled f) :
    art19Eligible i = (i.age < 16 || (art19Student i && art19GrantOk i)) := by
  unfold art19Eligible
  rw [hs]
  by_cases h : f.age ≤ 10
  · have : i.age < 16 := by omega
    simp [this]
  · have : art21Disabled f = false := art21_age_cap f (by omega)
    simp [this]

/-- The medical extension of n.º 3 can never push the student limit beyond 27. -/
theorem art19_student_cap (i : Art19Input) : art19Student i = true → i.age < 27 := by
  unfold art19Student
  have : min i.extension 3 ≤ 3 := Nat.min_le_right _ _
  cases i.level <;> simp <;> omega

/-! ## Art. 25 — permanent third-party assistance -/

/-- A carer contributing to the daily assistance. -/
structure Carer where
  hoursPerDay : Nat
  /-- n.º 3: lacks autonomy for the basic acts of daily life -/
  lacksAutonomy : Bool
  deriving Repr

/-- Source: DL 133-B/1997 [corpo] art. 25 (vigor 1900-01-01). Assistance is permanent if the carers (family members
included, n.º 2; several in succession, home support included, n.º 4) who are not themselves lacking autonomy (n.º 3)
together provide at least six hours a day (n.º 1). -/
def art25Permanent (carers : List Carer) : Bool :=
  6 ≤ ((carers.filter (fun c => !c.lacksAutonomy)).map Carer.hoursPerDay).sum

/-- A carer lacking autonomy contributes nothing: six hours from such a carer are not enough. -/
example : art25Permanent [⟨8, true⟩] = false := by decide
example : art25Permanent [⟨3, false⟩, ⟨3, false⟩] = true := by decide

/-! ## Art. 31 — amount of the subsídio familiar -/

/-- Source: DL 133-B/1997 [corpo] art. 31 n.º 2 (vigor 2001-09-26); n.º 3: income bracket (1–4) of household income
`inc` against the annual RMMG `a` (including holiday and Christmas pay): ≤ 1,5; ≤ 4; ≤ 8; above 8. -/
def art31Bracket (inc a : Cents) : Nat :=
  if 2 * inc ≤ 3 * a then 1
  else if inc ≤ 4 * a then 2
  else if inc ≤ 8 * a then 3
  else 4

/-- Higher income never yields a lower bracket. -/
theorem art31Bracket_mono (a x y : Cents) (hxy : x ≤ y) : art31Bracket x a ≤ art31Bracket y a := by
  unfold art31Bracket
  unfold Cents at *
  split <;> split <;> (try split) <;> (try split) <;> (try split) <;> (try split) <;> omega

/-- Parameters fixed outside the article (regulation). -/
structure Art31Params where
  /-- base monthly amount by bracket and age of the holder -/
  base : Nat → Nat → Cents
  /-- n.º 4: increase in the first 12 months of life -/
  infantIncrease : Cents
  /-- n.º 5: increase from the 3rd descendant (if the policy is used) -/
  thirdChildIncrease : Cents
  useThirdChild : Bool

/-- Source: DL 133-B/1997 [corpo] art. 31 (vigor 2001-09-26). Monthly amount: base by bracket and age (n.º 1-2),
plus the infant increase in the first 12 months (n.º 4), the optional increase from the 3rd descendant (n.º 5), plus
the disability supplement where due (n.º 6). -/
def art31Amount (p : Art31Params) (inc annualRmmg : Cents) (ageYears ageMonths rank : Nat)
    (supplement : Cents) : Cents :=
  p.base (art31Bracket inc annualRmmg) ageYears
    + (if ageMonths < 12 then p.infantIncrease else 0)
    + (if p.useThirdChild && 3 ≤ rank then p.thirdChildIncrease else 0)
    + supplement

/-! ## Art. 32 — age bands of the disability supplement -/

/-- Age band of art. 32. -/
inductive Band | upTo14 | from14to18 | from18to24
  deriving DecidableEq, Repr

/-- Source: DL 133-B/1997 [corpo] art. 32 (vigor 1900-01-01). Age band modulating the disability supplement:
a) under 14, b) 14 to 18, c) 18 to 24 (half-open). -/
def art32Band (age : Nat) : Option Band :=
  if age < 14 then some .upTo14
  else if age < 18 then some .from14to18
  else if age < 24 then some .from18to24
  else none

/-- Since art. 21 caps the supplement at age 10, only band a) is ever used. -/
theorem art32_only_band_a_reachable (f : DisabilityFacts) (h : art21Disabled f = true) :
    art32Band f.age = some .upTo14 := by
  have : f.age ≤ 10 := by
    unfold art21Disabled at h
    cases hc : decide (f.age ≤ 10) <;> simp_all
  simp [art32Band]; omega

/-! ## Art. 49 and art. 34 — application period and start of benefits -/

/-- What starts the application period (art. 49). -/
inductive Trigger
  /-- n.º 1: the determining fact -/
  | fact (month : Nat)
  /-- n.º 2: act subject to transcription in the central registers; month of transcription -/
  | transcription (month : Nat)
  /-- n.º 3: recognition by judicial decision; month of trânsito em julgado -/
  | judicial (month : Nat)
  deriving DecidableEq, Repr

def Trigger.month : Trigger → Nat
  | .fact m | .transcription m | .judicial m => m

/-- Source: DL 133-B/1997 [corpo] art. 49 (vigor 1900-01-01). Six months counted from the month after the trigger
(fact, transcription or trânsito em julgado): the request is timely iff made by month `trigger + 6`. -/
def art49Timely (t : Trigger) (requestMonth : Nat) : Bool := requestMonth ≤ t.month + 6

/-- Source: DL 133-B/1997 [corpo] art. 34 n.º 1-3 (vigor 1900-01-01). Start month of continuous benefits: the month
after the determining fact if timely (n.º 1), else the month after the request (n.º 2); where a judgment is needed,
the month of trânsito em julgado if requested within six months, else the month after the request (n.º 3). -/
def art34Start (t : Trigger) (requestMonth : Nat) : Nat :=
  match t with
  | .judicial m => if requestMonth ≤ m + 6 then m else requestMonth + 1
  | .fact m => if art49Timely t requestMonth then m + 1 else requestMonth + 1
  | .transcription m => if art49Timely t requestMonth then m + 1 else requestMonth + 1

/-- Source: DL 133-B/1997 [corpo] art. 34 n.º 4 (vigor 1900-01-01). Third-party assistance subsidy: from the month
after the request if assistance already existed, otherwise from the month it becomes effective. -/
def art34StartAssistance (requestMonth : Nat) (alreadyAssisted : Bool) (effectiveMonth : Nat) : Nat :=
  if alreadyAssisted then requestMonth + 1 else effectiveMonth

/-- A late request loses at least six months compared with a timely one. -/
theorem art34_late_cliff (m r : Nat) (h : art49Timely (.fact m) r = false) :
    art34Start (.fact m) r ≥ (m + 1) + 7 := by
  simp [art34Start, h]
  simp [art49Timely, Trigger.month] at h; omega

/-- For the judicial trigger, art. 34 n.º 3's six-month window coincides with art. 49 n.º 3 (month granularity). -/
theorem art34_art49_judicial_agree (m r : Nat) :
    (decide (r ≤ m + 6)) = art49Timely (.judicial m) r := by
  simp [art49Timely, Trigger.month]

/-! ## Art. 35 — period of payment -/

/-- Source: DL 133-B/1997 [corpo] art. 35 n.º 2 (vigor 1900-01-01). End (31 August) of the school year (1 September
– 31 August) containing date `d`. -/
def schoolYearEnd (d : Date) : Date :=
  if d.m ≤ 8 then ⟨d.y, 8, 31⟩ else ⟨d.y + 1, 8, 31⟩

/-- Inputs of art. 35 for a given month. -/
structure Art35Input where
  age : Nat
  disabled : Bool
  /-- within the school year and meeting art. 19's limits and academic conditions -/
  studentCase : Bool
  /-- attending vocational training -/
  training : Bool
  /-- n.º 3: reached the age limit for the level during the current school year, which has not ended -/
  reachedLimitThisSchoolYear : Bool

/-- Source: DL 133-B/1997 [corpo] art. 35 (vigor 1900-01-01). Monthly payment: a) under 16; b) disabled, under 24;
c) students during the school year (art. 19), kept until the end of the school year in which the age limit is reached
(n.º 3); d) during vocational training. -/
def art35Paid (i : Art35Input) : Bool :=
  i.age < 16 || (i.disabled && i.age < 24) || i.studentCase || i.reachedLimitThisSchoolYear || i.training

example : schoolYearEnd ⟨2025, 10, 3⟩ = ⟨2026, 8, 31⟩ := by decide
example : schoolYearEnd ⟨2026, 3, 3⟩ = ⟨2026, 8, 31⟩ := by decide

/-! ## Art. 48 — standing to apply -/

/-- Applicant. -/
inductive Applicant
  | beneficiary
  | spouse
  /-- person/entity with whom the descendant lives or who has custody (situation proven) -/
  | carer (proven : Bool)
  | descendant (age : Nat)
  deriving DecidableEq, Repr

/-- Source: DL 133-B/1997 [corpo] art. 48 n.º 1 and 3 (vigor 1900-01-01). The beneficiary may apply; if the
beneficiary does not (death or omission), the spouse, a proven carer, or the descendant aged over 16. -/
def art48MayApply (a : Applicant) (beneficiaryApplied : Bool) : Bool :=
  match a with
  | .beneficiary => true
  | .spouse => !beneficiaryApplied
  | .carer p => !beneficiaryApplied && p
  | .descendant age => !beneficiaryApplied && decide (16 ≤ age)

/-- Source: DL 133-B/1997 [corpo] art. 48 n.º 2 (vigor 1900-01-01). All benefits for the same descendant must be
requested by the same beneficiary. -/
def art48SameRequester (requesters : List Nat) : Bool :=
  match requesters with
  | [] => true
  | r :: rs => rs.all (· == r)

/-- Source: DL 133-B/1997 [corpo] art. 48 n.º 4 (vigor 1900-01-01). Funeral subsidy on death of a surviving family
member of art. 11 n.º 1: requested by whoever proves having paid the expenses. -/
def art48FuneralApplicant (provedPaidExpenses : Bool) : Bool := provedPaidExpenses

/-! ## Art. 56, 60, 63 — deadlines -/

/-- Source: DL 133-B/1997 [corpo] art. 56 (vigor 1900-01-01). Declaration of a change, suspension or cessation
situation within 30 days after it occurs. -/
def art56Deadline (occurrence : Date) : Date := occurrence.addDays 30

def art56Timely (occurrence declared : Date) : Bool := decide (declared ≤ art56Deadline occurrence)

/-- Source: DL 133-B/1997 [corpo] art. 60 n.º 1 (vigor 1900-01-01). School proof due by 31 October of each year;
n.º 2: the medical declaration of art. 19 n.º 3 is presented with the school proof of the year of the situation, so
it shares the same deadline. -/
def art60Deadline (year : Nat) : Date := ⟨year, 10, 31⟩

def art60Timely (year : Nat) (presented : Date) : Bool := decide (presented ≤ art60Deadline year)

/-- Source: DL 133-B/1997 [corpo] art. 63 n.º 2 (vigor 1900-01-01). After the notice of a missing document, failure
to present it within 30 days suspends the procedure. -/
def art63Suspended (notice : Date) (presented : Option Date) (today : Date) : Bool :=
  match presented with
  | some p => decide (notice.addDays 30 < p) && decide (notice.addDays 30 < today)
  | none => decide (notice.addDays 30 < today)

example : art56Deadline ⟨2026, 12, 15⟩ = ⟨2027, 1, 14⟩ := by decide

/-! ## Art. 65 — coimas -/

/-- Article whose declaration/proof duty is breached. -/
inductive DutyArt | a50 | a51 | a52 | a53 | a54 | a55 | a56 | a57 | a58
  deriving DecidableEq, Repr

/-- Kind of breach. -/
inductive Breach | falseDecl | omission
  deriving DecidableEq, Repr

/-- Source: DL 133-B/1997 [corpo] art. 65 (vigor 1900-01-01). Coima frame in escudos: n.º 1 — false declarations or
omissions under arts. 50-52 and 54-57 leading to an undue grant: 20 000$00 to 50 000$00; n.º 2 — false declarations
under arts. 53 and 58: 50 000$00 to 500 000$00. -/
def art65Frame (a : DutyArt) (b : Breach) (undueGrant : Bool) : Option (Nat × Nat) :=
  match a with
  | .a53 | .a58 => if b == .falseDecl then some (50000, 500000) else none
  | _ => if undueGrant then some (20000, 50000) else none

/-- The two frames touch: the maximum of n.º 1 is the minimum of n.º 2. -/
theorem art65_frames_touch :
    (art65Frame .a50 .falseDecl true).map Prod.snd = (art65Frame .a53 .falseDecl false).map Prod.fst := by
  decide

/-- Omissions under arts. 53 and 58 fall outside both frames. -/
theorem art65_omission_53_58_unpunished (u : Bool) :
    art65Frame .a53 .omission u = none ∧ art65Frame .a58 .omission u = none := by
  cases u <;> decide

/-! ## Art. 77 — closed-group special regimes -/

/-- Source: DL 133-B/1997 [corpo] art. 77 n.º 2 (vigor 1900-01-01). Funeral subsidy on the beneficiary's own death
in a closed-group regime: due if that regime gives no death subsidy, or one below 50 % of the general-regime minimum. -/
def art77FuneralDue (deathSubsidy : Option Cents) (generalMinimum : Cents) : Bool :=
  match deathSubsidy with
  | none => true
  | some v => decide (2 * v < generalMinimum)

end Law.Acts.DL_133_B_1997.P007
