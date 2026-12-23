import Law.Common
import Law.Prazos.Counting

/-!
# DL 85/2012 — Plano de Controlo e Erradicação da Doença de Aujeszky (PCEDA), batch 013

## Articles formalized
* [decreto] 4 (old DL 161/2002 protocols stay in force until replaced; replacement due by 2013-10-31;
  competence of the director-general, delegable to the regional directors).
* [anexo] 4 (definitions used as decidable predicates: pig categories, the herd thresholds that make a
  *responsável sanitário* mandatory, 72 h / 7 days maximum stay in entrepostos), 9 (5 business-day
  communication deadlines and the transit suspension that sanctions them), 12 (the herd classes and the
  listed order; carry-over of DL 161/2002 classifications), 16-A (impaired sera, 30-day retest, replacement
  sample), 17 (deadline and target group of the A1 screening, sampling prevalences), 18 (A1 → A3 / A2),
  19 (A3 → A4 track: 12-month period, 30-day request, 30-day first screening, ≥ 4 months to the second,
  loss of A3), 20 (results of the A4 screenings), 21 (A4 → A5: conditions, 5 km radius, screenings 12
  months after the authorisation), 23 (A4 maintenance frequency), 24 (A4 screening results), 25 (A5
  maintenance), 26 (A5 screening results), 27–29 (A4S recovery, results, 2 % threshold), 30–32 (same for
  A5S), 34 (replacement pigs in A1/A2/A3 herds), 35 (semen centres), 38 (voluntary slaughter notice, no
  compensation), 39 (vaccination schedule).
* Nothing triaged.

## Data taken from outside the batch (read from the DB in this session)
* DL 85/2012 [anexo] art. 3 (farm types: centro de colheita de sémen, seleção e ou multiplicação,
  quarentena, produção, produção de leitões, recria e ou acabamento) — used as the farm-kind type.
* DL 85/2012 [anexo] art. 37 n.º 2 (a recria farm with several origins takes "a classificação da
  exploração de origem mais baixa") — `originClass`, used to show what the art. 12 order implies.
* DL 222/2012 [anexo2] (republication of the Plan) arts. 17, 20, 30, 35 — used only to classify gaps in
  the DB text of this batch as DB artefacts (see notes). This reading predates the present DB, where
  DL 222/2012 is not.
* DL 85/2012 [anexo] art. 41 n.º 1 a)–b) (vaccination exemption for authorised A4 and for A5) — used only
  for the note on art. 39 n.º 1.

## Modelling choices and readings
* Days are `Date.toDays` numbers or `Date`s; months use `Law.Prazos.addMonths` (CC 279 c) convention:
  same day number, clipped to the end of the month). Business days (arts. 9, 38) use
  `Law.Prazos.addC` over a business-day predicate passed as a parameter (no calendar is fixed here).
* "No prazo de 30 dias, após a data da notificação" = on or before notification day + 30.
* A serology result is `neg | pos | doubt | impaired`; repeated serologies are a list read until the
  first decisive (neg/pos) result (`resolve`): "repetida até obtenção de um resultado decisório".
  Facts left to judgment (DGAV decision favourable, measures that prevented propagation, an EC-approved
  programme, same age class / physiological state / health) are `Bool` inputs.
* Prevalences are in milli-percent (`Rate`); the DGAV sampling table itself is not in the DB (it is on
  the DGAV site), so the sample size is an input and only the prevalence targets are encoded.
* Art. 17 n.º 1: herds already A1 must be screened by 2013-04-30; "decorrido este prazo" is read as: a
  herd notified of its classification after that date has 30 days from the notification.
* Art. 39 n.ºs 3–4: "com 28 dias de intervalo" / "intervalo de quatro semanas" read as exactly 28 days.

## FINDINGS
* `a5_missed_readings_differ`: art. 25 n.º 1 gives an A5 herd that misses its four-monthly screening
  «o estatuto em saneamento (A4)». In art. 12 n.º 2 «Efetivo em saneamento» is A3 (d)) and A4 is
  «Efetivo indemne» (e)), and art. 23 n.º 1 writes «efetivo em saneamento (A3)». The name and the
  code of art. 25 n.º 1 are therefore two different classes, and one of them is wrong. The text does
  not say which of the two prevails, and no effect on the herd is claimed. DL 222/2012 is not in the
  present DB, so its republication of this article could not be checked again.

## Notes (not findings)
* `a5_missed_vs_a4_missed`: only if the code of art. 25 n.º 1 prevails over the name does an A5 herd
  that misses its screening become A4, while an A4 herd with the same four-month interval goes to A3
  (art. 23 n.º 1). The text does not give the code that priority.
* Art. 12 n.º 2 says the classes are listed "por ordem crescente", but the list ends with g) A4S/A5S and h)
  "suspeito" after f) A5. Read literally as a ranking and combined with art. 37 n.º 2 ("origem mais
  baixa"), a recria farm stocked from an A5 herd and a suspect herd would take A5
  (`literal_order_origin_mix`). The order is obviously meant only for a)–f); art. 37 is outside the batch.
* Art. 4 [decreto] n.º 1 sets no sanction for missing the 2013-10-31 deadline: an old protocol not replaced
  stays in force indefinitely (`old_protocol_survives_deadline`).
* Art. 17 n.º 4 repeats n.º 3 with the two prevalences swapped (`art17_n3_n4_swapped`). The DL 222/2012
  republication of art. 17 has only n.ºs 1–3, so n.º 4 is treated as a DB artefact; n.º 3 is the rule.
* Art. 20 n.ºs 2 b), 3 b)–c), 4 b) and art. 30 n.º 1 a) are missing from the DB text (art. 20 n.º 4 then
  refers to an "alínea c)" absent from n.º 3; art. 30 n.º 2 to an absent a)). The DL 222/2012
  republication contains them (positive → A2; doubtful → retest; cull within 30 days); they are encoded
  from there (`Source:` lines cite it). Art. 35 n.ºs 3–4 are likewise absent from the DB text and left out.
* Art. 17 n.º 1 has a cliff: a herd notified on 2013-04-30 must be screened that day, one notified on
  2013-05-01 has 30 days (`art17_cliff`).
* Arts. 29 n.º 1 / 32 n.º 1: with fewer than 50 pigs tested, any positive exceeds 2 %, so the "≤ 2 %"
  branch is unreachable (`two_percent_needs_50`).
* Art. 35 n.º 2 ("intervalos de, pelo menos, 4 meses") together with art. 23 n.º 1 a) (quadrimestral) leaves
  exactly one admissible date for the next semen-centre test (`semen_centre_exact_four_months`).
* Art. 24 vs art. 26: a positive in a herd without breeding animals sends an A4 herd straight to A2, but an
  A5 herd only to A5S (`a5_lenient_for_fattening_positive`).
* Art. 23 sets no screening frequency for quarentenas (art. 3 c)); `a4Interval` returns `none` for them.
* Art. 39 n.º 1 (vaccination "obrigatória em todos os efetivos") is qualified by art. 41 n.º 1 a)–b)
  (authorised A4, and A5 herds are exempt), so A5 suspension of vaccination is not a conflict.

## Left out
Pure competences and duties with nothing decidable: art. 9 a)–c), f)–h); the definitions in art. 4 n.º 1
a)–d), i)–m), o)–s) beyond their use as inputs; the content of the DGAV sampling table; the despacho of art.
20 n.º 6 (only its ≤ 1 % trigger is encoded).
-/

namespace Law.Acts.DL_85_2012.P013

open Law Law.Prazos

/-! ## Decreto art. 4 — protocols -/

/-- Source: DL 85/2012 [decreto] art. 4 n.º 1 (vigor 2012-10-20). Deadline for concluding the new protocols. -/
def newProtocolDeadline : Date := ⟨2013, 10, 31⟩

/-- Source: DL 85/2012 [decreto] art. 4 n.º 1 (vigor 2012-10-20). An old (DL 161/2002) protocol is in force
until the day a new one is concluded (`replacedOn`, if any). -/
def oldProtocolInForce (replacedOn : Option Date) (today : Date) : Bool :=
  match replacedOn with
  | none => true
  | some d => decide (today < d)

/-- Source: DL 85/2012 [decreto] art. 4 n.º 1 (vigor 2012-10-20). The replacement met the deadline. -/
def replacementTimely (replacedOn : Option Date) : Bool :=
  match replacedOn with
  | none => false
  | some d => decide (d ≤ newProtocolDeadline)

/-- Who signs a protocol. -/
inductive Signatory | directorGeneral | regionalDirector
  deriving DecidableEq, Repr

/-- Source: DL 85/2012 [decreto] art. 4 n.º 2 (vigor 2012-10-20). Competence to conclude protocols: the
director-general, or a regional director (DSAVR) under delegation. -/
def competentToSign (s : Signatory) (delegated : Bool) : Bool :=
  match s with
  | .directorGeneral => true
  | .regionalDirector => delegated

theorem old_protocol_survives_deadline (today : Date) :
    oldProtocolInForce none today = true ∧ replacementTimely none = false := ⟨rfl, rfl⟩

/-! ## Anexo art. 3 (outside batch) and art. 4 — definitions -/

/-- Source: DL 85/2012 [anexo] art. 3 (vigor 1900-01-01). Farm types by production structure. -/
inductive FarmKind
  | semenCentre | selection | quarantine | production | pigletProduction | fattening
  deriving DecidableEq, Repr

/-- Premises named in art. 4 n.º 1 n). -/
inductive Premises
  | farm (k : FarmKind) | groupingCentre | entrepostoSlaughter | entrepostoLive
  deriving DecidableEq, Repr

/-- Source: DL 85/2012 [anexo] art. 4 n.º 1 n) (vigor 2012-10-20). A responsável sanitário is required for
selection/multiplication farms, semen centres, grouping centres, entrepostos, quarantines, and other farms
with more than 20 breeding sows or 200 rearing/finishing pigs. -/
def needsResponsavel (p : Premises) (sows finishers : Nat) : Bool :=
  match p with
  | .farm .selection | .farm .semenCentre | .farm .quarantine => true
  | .groupingCentre | .entrepostoSlaughter | .entrepostoLive => true
  | .farm _ => decide (sows > 20) || decide (finishers > 200)

/-- Pig categories of art. 4 n.º 1 e)–h). -/
inductive PigCat | boar | gilt | sow | fattener | other
  deriving DecidableEq, Repr

/-- Source: DL 85/2012 [anexo] art. 4 n.º 1 e)–h) (vigor 2012-10-20). Category from sex, breeding use,
number of farrowings and age in weeks (fattener: from 10 weeks until slaughter). -/
def pigCategory (male breeding : Bool) (farrowings ageWeeks : Nat) : PigCat :=
  if male && breeding then .boar
  else if !male && breeding && farrowings = 0 then .gilt
  else if !male && farrowings ≥ 1 then .sow
  else if ageWeeks ≥ 10 then .fattener
  else .other

/-- Source: DL 85/2012 [anexo] art. 4 n.º 2 (vigor 2012-10-20). Maximum stay (hours, from acquisition) of
slaughter pigs: 72 h in entrepostos for slaughter, 7 days in entrepostos for live farms, unless DGAV
determines otherwise (`dgav`). -/
def maxStayHours (forSlaughter : Bool) (dgav : Option Nat) : Nat :=
  match dgav with
  | some h => h
  | none => if forSlaughter then 72 else 7 * 24

/-- Source: DL 85/2012 [anexo] art. 4 n.º 2 (vigor 2012-10-20). The stay is lawful. -/
def stayAllowed (forSlaughter : Bool) (dgav : Option Nat) (hoursSinceAcquisition : Nat) : Bool :=
  decide (hoursSinceAcquisition ≤ maxStayHours forSlaughter dgav)

theorem responsavel_threshold_strict :
    needsResponsavel (.farm .production) 20 200 = false ∧
    needsResponsavel (.farm .production) 21 0 = true ∧
    needsResponsavel (.farm .fattening) 0 201 = true := by decide

/-! ## Anexo art. 9 — communication deadlines and transit suspension -/

/-- Source: DL 85/2012 [anexo] art. 9 d), e) (vigor 2012-10-20). Deadline: 5 business days (`biz`) after the
day the prophylaxis or epidemiological-evaluation action was carried out. -/
def commDeadline (biz : Nat → Bool) (actionDay : Nat) : Nat := addC biz actionDay 5

/-- Source: DL 85/2012 [anexo] art. 9 d), e) (vigor 2012-10-20). Transit from the farm is suspended on
`today` if the communication (with proof presented, day `commDay`) was not made by the deadline and has not
yet been presented; movements to slaughter are never suspended. -/
def transitSuspended (biz : Nat → Bool) (actionDay : Nat) (commDay : Option Nat) (today : Nat)
    (toSlaughter : Bool) : Bool :=
  let dl := commDeadline biz actionDay
  !toSlaughter && decide (dl < today) &&
    match commDay with
    | none => true
    | some d => decide (dl < d) && decide (today < d)

theorem timely_comm_never_suspends (biz : Nat → Bool) (a d t : Nat) (s : Bool)
    (h : d ≤ commDeadline biz a) : transitSuspended biz a (some d) t s = false := by
  unfold transitSuspended
  simp only [Bool.and_eq_false_iff]
  right; simp; omega

/-! ## Anexo art. 12 — herd classes -/

/-- Source: DL 85/2012 [anexo] art. 12 n.º 2 (vigor 2012-10-20). Herd classes (b) "rastreado" is the
umbrella for c)–g)). -/
inductive Status | A1 | A2 | A3 | A4 | A5 | A4S | A5S | suspect
  deriving DecidableEq, Repr

/-- Source: DL 85/2012 [anexo] art. 12 n.º 2 (vigor 2012-10-20). Position in the list "por ordem crescente"
(a)=0 … h)=7, skipping the umbrella b)). -/
def listedRank : Status → Nat
  | .A1 => 0 | .A2 => 2 | .A3 => 3 | .A4 => 4 | .A5 => 5 | .A4S => 6 | .A5S => 6 | .suspect => 7

/-- Source: DL 85/2012 [anexo] art. 12 n.º 3 (vigor 2012-10-20). Herds classified under DL 161/2002 keep
that class; otherwise a herd never screened is A1. -/
def initialStatus (old : Option Status) : Status := old.getD .A1

/-- Source: DL 85/2012 [anexo] art. 37 n.º 2 (vigor 1900-01-01). A recria farm with several origins takes
the lowest class among them (here: lowest by the art. 12 listed rank). -/
def originClass : Status → Status → Status
  | a, b => if listedRank b < listedRank a then b else a

theorem literal_order_origin_mix :
    originClass .A5 .suspect = .A5 ∧ originClass .A4S .A5 = .A5 := by decide

/-! ## Serology and repeated tests (arts. 16-A, 18, 20, 24, 26, 28, 31) -/

inductive Sero | neg | pos | doubt | impaired
  deriving DecidableEq, Repr

/-- Source: DL 85/2012 [anexo] art. 16-A n.º 1 (vigor 1900-01-01). A serum result is impaired when the
quantity is insufficient or the serum is unfit for the test. -/
def seroResult (insufficient unfit : Bool) (raw : Sero) : Sero :=
  if insufficient || unfit then .impaired else raw

/-- Source: DL 85/2012 [anexo] art. 16-A n.º 2 (vigor 1900-01-01). Last day for repeating a serology after
DGAV notifies impaired (and, arts. 18 n.º 3, 20 n.º 1 c), 24 n.º 4, 26 n.º 3, 28 n.º 2, 31 n.º 2, doubtful)
results: notification day + 30. -/
def retestDeadline (notifDay : Nat) : Nat := notifDay + 30

/-- Source: DL 85/2012 [anexo] art. 16-A n.º 3 (vigor 1900-01-01). Retest sample: the same pigs if still
on the farm, otherwise the same number of pigs of the same age class, physiological and health state
(same rule in arts. 18 n.º 5, 20 n.º 5, 24 n.º 6, 26 n.º 5, 28 n.º 4, 31 n.º 4). -/
def retestSampleOk (originalsPresent sameAnimals : Bool) (origCount count : Nat)
    (sameAge samePhys sameHealth : Bool) : Bool :=
  if originalsPresent then sameAnimals
  else decide (count = origCount) && sameAge && samePhys && sameHealth

/-- First decisive result of a sequence of serologies (doubtful / impaired → repeat). -/
def resolve : List Sero → Option Bool
  | [] => none
  | .neg :: _ => some false
  | .pos :: _ => some true
  | _ :: rs => resolve rs

theorem doubts_never_resolve (n : Nat) : resolve (List.replicate n .doubt) = none := by
  induction n with
  | zero => rfl
  | succ n ih => simp [List.replicate, resolve, ih]

/-! ## Anexo art. 17–18 — acquiring A3 -/

/-- Source: DL 85/2012 [anexo] art. 17 n.º 1 (vigor 1900-01-01). Deadline for the screening of an A1 herd:
2013-04-30, or 30 days after the notification of the classification when it is notified later. -/
def a1ScreeningDeadline (notif : Date) : Date :=
  if notif ≤ ⟨2013, 4, 30⟩ then ⟨2013, 4, 30⟩ else notif.addDays 30

theorem art17_cliff :
    a1ScreeningDeadline ⟨2013, 4, 30⟩ = ⟨2013, 4, 30⟩ ∧
    a1ScreeningDeadline ⟨2013, 5, 1⟩ = ⟨2013, 5, 31⟩ := by decide

/-- Group screened (art. 17 n.º 2, 19 n.ºs 4, 7, 21 n.º 3). -/
inductive Group | breedingSample | breedingAll | fattenersSample
  deriving DecidableEq, Repr

/-- Source: DL 85/2012 [anexo] art. 17 n.º 2 (vigor 1900-01-01). Screened group for A3: a sample of the
breeding herd where there are breeding animals, otherwise the fattening pigs. -/
def a3Group (breeding : Bool) : Group := if breeding then .breedingSample else .fattenersSample

/-- Source: DL 85/2012 [anexo] art. 17 n.º 3 (vigor 1900-01-01). Design prevalence (milli-percent, 95 %
confidence) of the A1 screening: 5 % for breeding animals, 10 % on farms without breeding animals. -/
def prev17 (breeding : Bool) : Rate := if breeding then 5000 else 10000

/-- Source: DL 85/2012 [anexo] art. 17 n.º 4 (vigor 1900-01-01). The DB text's n.º 4, with the prevalences
swapped (treated as a DB artefact, see header). -/
def prev17n4 (breeding : Bool) : Rate := if breeding then 10000 else 5000

theorem art17_n3_n4_swapped (b : Bool) : prev17 b ≠ prev17n4 b := by cases b <;> decide

/-- Source: DL 85/2012 [anexo] art. 18 (vigor 1900-01-01). Result of the A1 screening and its repetitions:
all negative → A3; positive → A2; doubtful kept repeating → no change (`none`, herd stays A1). -/
def acquireFromA1 (results : List Sero) : Option Status :=
  match resolve results with
  | some false => some .A3
  | some true => some .A2
  | none => none

/-! ## Anexo art. 19–20 — the A4 track -/

/-- Inputs of the A3 → A4 track. -/
structure A3Track where
  /-- start of the 12-month period: 2012-11-01 (n.º 1) or the A3 notification (n.º 2) -/
  periodStart : Date
  cleanAndVaccinated : Bool
  requestDay : Option Date
  favourable : Bool
  answerDay : Date
  firstScreen : Option Date
  breeding : Bool
  secondScreen : Option Date

/-- Source: DL 85/2012 [anexo] art. 19 n.ºs 1–3 (vigor 1900-01-01). End of the 12-month qualifying period
(from 2012-11-01 for herds already A3, from the A3 notification otherwise). -/
def periodEnd (t : A3Track) : Date := addMonths t.periodStart 12

/-- Source: DL 85/2012 [anexo] art. 19 n.ºs 1, 3, 4, 6 (vigor 1900-01-01). The producer met the deadlines:
request within 30 days after the end of the period, favourable DGAV decision, first screening within 30
days after the DGAV answer. -/
def a4TrackOnTime (t : A3Track) : Bool :=
  let e := (periodEnd t).toDays
  match t.requestDay, t.firstScreen with
  | some r, some f =>
      decide (e < r.toDays) && decide (r.toDays ≤ e + 30) && t.favourable &&
        decide (t.answerDay.toDays ≤ f.toDays) && decide (f.toDays ≤ t.answerDay.toDays + 30)
  | _, _ => false

/-- Source: DL 85/2012 [anexo] art. 19 n.ºs 1 a), 7 (vigor 1900-01-01). Second screening (breeding farms
only): at least 4 months after the first. -/
def secondScreenOk (t : A3Track) : Bool :=
  if !t.breeding then true else
  match t.firstScreen, t.secondScreen with
  | some f, some s => decide ((addMonths f 4).toDays ≤ s.toDays)
  | _, _ => false

/-- Source: DL 85/2012 [anexo] art. 19 n.º 6 (vigor 1900-01-01). A clean, vaccinated A3 herd whose
producer misses a deadline or gets an unfavourable decision is downgraded to A1; otherwise it stays A3
pending the screenings. -/
def a4TrackStatus (t : A3Track) : Status :=
  if t.cleanAndVaccinated && !a4TrackOnTime t then .A1 else .A3

/-- Source: DL 85/2012 [anexo] art. 19 n.ºs 4, 5, 8 (vigor 1900-01-01). Group and prevalence of the A4
screenings: first = whole breeding herd (breeding farms) or a 10 % sample of fatteners; second = 5 %
sample of breeding pigs. -/
def a4Screening (breeding first : Bool) : Group × Option Rate :=
  if breeding then (if first then (.breedingAll, none) else (.breedingSample, some 5000))
  else (.fattenersSample, some 10000)

/-- Outcome of a screening step. -/
inductive Outcome
  | st (s : Status) | secondScreening | additionalScreening | pending | despacho
  deriving DecidableEq, Repr

/-- Source: DL 85/2012 [anexo] art. 20 n.ºs 1, 2, 6 (vigor 1900-01-01). First screening of the breeding
pigs (with repeats): negative → second screening; a positive → A2, unless a DGAV despacho covers ≤ 1 %
positives. (n.º 2 b) from DL 222/2012 [anexo2] art. 20.) -/
def afterFirstA4 (rs : List Sero) (despachoInForce : Bool) (positives tested : Nat) : Outcome :=
  match resolve rs with
  | some false => .secondScreening
  | some true =>
      if despachoInForce && decide (positives * 100 ≤ tested) then .despacho else .st .A2
  | none => .pending

/-- Source: DL 222/2012 [anexo2] art. 20 n.ºs 3, 4 (vigor 2012-10-15). Second breeding screening or the
fattener screening (with repeats): negative → A4; positive → A2; doubtful → repeat. -/
def afterFinalA4 (rs : List Sero) : Outcome :=
  match resolve rs with
  | some false => .st .A4
  | some true => .st .A2
  | none => .pending

/-! ## Anexo art. 21 — A5 -/

/-- Source: DL 85/2012 [anexo] art. 21 n.ºs 1, 2 (vigor 1900-01-01). An A4 herd qualifies for A5 if the
producer asked in writing to suspend vaccination, no manifestations on the farm in 12 months, and none in
farms within 5 km (`neighbours`: distance in metres, manifested) — the radius condition is waived where the
Plan's measures prevented propagation. -/
def a5Eligible (writtenRequest cleanOwn12m preventedPropagation : Bool)
    (neighbours : List (Nat × Bool)) : Bool :=
  writtenRequest && cleanOwn12m &&
    (preventedPropagation || neighbours.all (fun n => decide (n.1 > 5000) || !n.2))

/-- Source: DL 85/2012 [anexo] art. 21 n.ºs 3, 4 (vigor 1900-01-01). Screenings after the authorisation:
first not before 12 months; breeding farms need a second ≥ 4 months later; all negative. -/
def a5Screened (auth : Date) (breeding : Bool) (first : Date) (second : Option Date)
    (allNegative : Bool) : Bool :=
  decide ((addMonths auth 12).toDays ≤ first.toDays) && allNegative &&
    (if breeding then
      match second with
      | some s => decide ((addMonths first 4).toDays ≤ s.toDays)
      | none => false
    else true)

/-- Source: DL 85/2012 [anexo] art. 21 n.º 4 (vigor 1900-01-01). Design prevalence of the A5 screenings. -/
def prev21 (breeding : Bool) : Rate := if breeding then 5000 else 10000

/-! ## Anexo art. 23–26 — maintenance -/

/-- Source: DL 85/2012 [anexo] art. 23 n.ºs 1, 2 (vigor 1900-01-01). Maximum interval (months) between A4
maintenance screenings: 4 for selection farms and semen centres; 6 for production, piglet-production and
fattening farms, 12 with an EC-approved programme. Quarantines: no rule. -/
def a4Interval (k : FarmKind) (ecProgramme : Bool) : Option Nat :=
  match k with
  | .selection | .semenCentre => some 4
  | .production | .pigletProduction | .fattening => some (if ecProgramme then 12 else 6)
  | .quarantine => none

/-- Source: DL 85/2012 [anexo] art. 23 n.º 1 (vigor 1900-01-01). An A4 herd keeps A4 if it complies with
vaccination and screened within the interval; otherwise A3. -/
def a4Maintain (k : FarmKind) (ec vaccinated : Bool) (lastScreen today : Date) : Status :=
  match a4Interval k ec with
  | some m =>
      if vaccinated && decide (today.toDays ≤ (addMonths lastScreen m).toDays) then .A4 else .A3
  | none => .A4

/-- Source: DL 85/2012 [anexo] art. 23 n.º 3 (vigor 1900-01-01). Design prevalence of A4 maintenance
screenings (same values in art. 25 n.º 2). -/
def prevMaint (breeding : Bool) : Rate := if breeding then 5000 else 10000

/-- Source: DL 85/2012 [anexo] art. 24 (vigor 1900-01-01). A4 maintenance screening: negative → A4;
positive → A4S (breeding farms) or A2 (no breeding animals); doubtful → retest; positive retest →
additional screening (breeding) or A2. -/
def a4Result (breeding : Bool) : List Sero → Outcome
  | [] => .pending
  | .neg :: _ => .st .A4
  | .pos :: _ => if breeding then .st .A4S else .st .A2
  | _ :: rs =>
      match resolve rs with
      | some false => .st .A4
      | some true => if breeding then .additionalScreening else .st .A2
      | none => .pending

/-- Reading of "estatuto em saneamento (A4)" in art. 25 n.º 1. -/
inductive Reading | byName | byCode
  deriving DecidableEq, Repr

/-- Source: DL 85/2012 [anexo] art. 25 n.º 1 (vigor 1900-01-01). An A5 herd keeps A5 if it screened within
4 months; otherwise "em saneamento (A4)": A3 by name, A4 by code. -/
def a5Maintain (r : Reading) (lastScreen today : Date) : Status :=
  if today.toDays ≤ (addMonths lastScreen 4).toDays then .A5
  else match r with
    | .byName => .A3
    | .byCode => .A4

/-- Finding: for an A5 herd that misses its screening, the name («em saneamento») and the code
(«A4») of art. 25 n.º 1 are different classes of art. 12 n.º 2. The text does not say which
prevails. -/
theorem a5_missed_readings_differ (l t : Date) (h : (addMonths l 4).toDays < t.toDays) :
    a5Maintain .byName l t = .A3 ∧ a5Maintain .byCode l t = .A4 := by
  unfold a5Maintain
  have : ¬ t.toDays ≤ (addMonths l 4).toDays := by omega
  simp [this]

/-- Not a finding: if the code of art. 25 n.º 1 prevailed over the name, an A5 herd that misses its
screening would be A4, while an A4 herd with the same four-month interval goes to A3. -/
theorem a5_missed_vs_a4_missed (k : FarmKind) (ec : Bool) (l t : Date)
    (h4 : (addMonths l 4).toDays < t.toDays) (hk : a4Interval k ec = some 4) :
    a4Maintain k ec true l t = .A3 ∧ a5Maintain .byCode l t = .A4 := by
  refine ⟨?_, (a5_missed_readings_differ l t h4).2⟩
  unfold a4Maintain
  have : ¬ t.toDays ≤ (addMonths l 4).toDays := by omega
  simp [hk, this]

/-- Source: DL 85/2012 [anexo] art. 26 (vigor 1900-01-01). A5 maintenance screening: negative → A5;
positive → A5S; doubtful → retest (negative → A5, positive → additional screening). -/
def a5Result : List Sero → Outcome
  | [] => .pending
  | .neg :: _ => .st .A5
  | .pos :: _ => .st .A5S
  | _ :: rs =>
      match resolve rs with
      | some false => .st .A5
      | some true => .additionalScreening
      | none => .pending

theorem a5_lenient_for_fattening_positive :
    a4Result false [.pos] = .st .A2 ∧ a5Result [.pos] = .st .A5S := by decide

/-! ## Anexo art. 27–32 — suspended herds -/

/-- Recovery inputs of a suspended herd (days). -/
structure Recovery where
  notifDay : Nat
  cullDay : Option Nat
  screenDay : Option Nat
  cullConfirmedBeforeScreen : Bool

/-- Common rule of arts. 27 / 30: cull within 30 days, whole screening within 90 days of notification,
cull confirmed by DGAV before the screening. -/
def recoveryOnTime (r : Recovery) : Bool :=
  match r.cullDay, r.screenDay with
  | some c, some s =>
      decide (c ≤ r.notifDay + 30) && decide (s ≤ r.notifDay + 90) && r.cullConfirmedBeforeScreen
  | _, _ => false

/-- Source: DL 85/2012 [anexo] art. 27 (vigor 1900-01-01). A4S herd: if the deadlines are missed or the cull
is not confirmed before the screening → A2; otherwise the screening decides (art. 28). -/
def a4sRecovery (r : Recovery) (screen : List Sero) : Outcome :=
  if !recoveryOnTime r then .st .A2 else
  match resolve screen with
  | some false => .st .A4
  | some true => .additionalScreening
  | none => .pending

/-- Source: DL 85/2012 [anexo] art. 28 (vigor 1900-01-01). Result of the A4S screening: negative → A4,
doubtful → retest until decisive. -/
def a4sScreenResult (rs : List Sero) : Outcome :=
  match resolve rs with
  | some false => .st .A4
  | some true => .additionalScreening
  | none => .pending

/-- ≤ 2 % positives. -/
def atMostTwoPct (positives tested : Nat) : Bool := decide (positives * 100 ≤ 2 * tested)

/-- Inputs of the 2 % regime of arts. 29 / 32. -/
structure TwoPct where
  positives : Nat
  tested : Nat
  notifDay : Nat
  cullDay : Option Nat
  proofDay : Option Nat
  secondAdditional : Option (Nat × Bool)  -- day, all negative

/-- Common rule of arts. 29 / 32 for a suspended herd whose free class is `free` and suspended class
`susp`. -/
def twoPctOutcome (free susp : Status) (x : TwoPct) : Status :=
  if !atMostTwoPct x.positives x.tested then .A2 else
  let culled := match x.cullDay with | some c => decide (c ≤ x.notifDay + 30) | none => false
  let proof := match x.proofDay with | some p => decide (p ≤ x.notifDay + 30) | none => false
  if !(culled && proof) then .A2 else
  match x.secondAdditional with
  | some (d, true) => if d ≤ x.notifDay + 90 then free else .A2
  | some (d, false) => if d ≤ x.notifDay + 90 then susp else .A2
  | none => susp

/-- Source: DL 85/2012 [anexo] art. 29 (vigor 1900-01-01). A4S with ≤ 2 % positives stays A4S if positives
and doubtfuls are culled within 30 days and the slaughterhouse proof is given within 30 days; back to A4 after
a negative second additional screening within 90 days; otherwise (or > 2 %) A2. -/
def a4sTwoPct (x : TwoPct) : Status := twoPctOutcome .A4 .A4S x

/-- Source: DL 222/2012 [anexo2] art. 30 n.º 1 a) (vigor 2012-10-15). A5S recovery: cull within 30 days (alínea
missing from the DB text of DL 85/2012). -/
def a5sCullDeadline (notifDay : Nat) : Nat := notifDay + 30

/-- Source: DL 85/2012 [anexo] art. 30 (vigor 1900-01-01). A5S herd: screening of the whole breeding herd
(breeding farms) or of the fatteners within 90 days; missed deadlines or unconfirmed cull → A2. -/
def a5sRecovery (r : Recovery) (screen : List Sero) : Outcome :=
  if !recoveryOnTime r then .st .A2 else
  match resolve screen with
  | some false => .st .A5
  | some true => .additionalScreening
  | none => .pending

/-- Source: DL 85/2012 [anexo] art. 31 (vigor 1900-01-01). Result of the A5S screening: negative → A5,
doubtful → retest until decisive. -/
def a5sScreenResult (rs : List Sero) : Outcome :=
  match resolve rs with
  | some false => .st .A5
  | some true => .additionalScreening
  | none => .pending

/-- Source: DL 85/2012 [anexo] art. 32 (vigor 1900-01-01). Same 2 % regime for A5S (back to A5). -/
def a5sTwoPct (x : TwoPct) : Status := twoPctOutcome .A5 .A5S x

theorem two_percent_needs_50 (t : Nat) (ht : t < 50) (p : Nat) (hp : 1 ≤ p) :
    atMostTwoPct p t = false := by
  unfold atMostTwoPct; simp; omega

theorem two_percent_cliff :
    atMostTwoPct 2 100 = true ∧ atMostTwoPct 3 100 = false := by decide

/-! ## Anexo art. 34–35, 38 -/

/-- Source: DL 85/2012 [anexo] art. 34 n.º 1 (vigor 1900-01-01). In A1/A2/A3 herds every home-bred
replacement pig is screened in the 30 days before first service. -/
def replacementScreenOk (herd : Status) (screenDay serviceDay : Nat) : Bool :=
  match herd with
  | .A1 | .A2 | .A3 => decide (screenDay ≤ serviceDay) && decide (serviceDay ≤ screenDay + 30)
  | _ => true

/-- Source: DL 85/2012 [anexo] art. 34 n.ºs 2, 3 (vigor 1900-01-01). A positive replacement pig may not be
used for breeding (fattening or voluntary slaughter) and the herd becomes or stays A2. -/
def afterReplacementScreen (herd : Status) (positive : Bool) : Status × Bool :=
  if positive then (.A2, false) else (herd, true)

/-- Source: DL 85/2012 [anexo] art. 35 (vigor 1900-01-01). Semen-centre breeding herds must be A4 or A5,
and be tested at intervals of at least 4 months. -/
def semenCentreOk (s : Status) (lastTest nextTest : Date) : Bool :=
  (s == .A4 || s == .A5) && decide ((addMonths lastTest 4).toDays ≤ nextTest.toDays)

theorem semen_centre_exact_four_months (l t : Date) :
    (semenCentreOk .A4 l t = true ∧ a4Maintain .semenCentre false true l t = .A4) ↔
      t.toDays = (addMonths l 4).toDays := by
  unfold semenCentreOk a4Maintain a4Interval
  constructor
  · intro ⟨h1, h2⟩
    simp at h1
    by_cases h : t.toDays ≤ (addMonths l 4).toDays
    · omega
    · simp [h] at h2
  · intro h
    refine ⟨by simp; omega, ?_⟩
    have : t.toDays ≤ (addMonths l 4).toDays := by omega
    simp [this]

/-- Voluntary slaughter notice of art. 38 n.º 1 a)–d). -/
structure SlaughterNotice where
  noticeDay : Nat
  slaughterhouse : Option String
  slaughterDay : Nat
  movementPermit : Option String
  individualIds : Bool
  count : Option Nat

/-- Notice to DGAV at least 2 business days before slaughter, counted back from it («com
antecedência mínima de dois dias úteis»), after the results were notified, naming the
slaughterhouse, the day, the permit (with individual identification) and the number of pigs.

Source: DL 85/2012 [anexo] art. 38 n.º 1 (vigor 1900-01-01); DL 4/2015 [anexo] art. 87 b), c)
(vigor 1900-01-01), counted back. -/
def noticeOk (biz : Nat → Bool) (resultsNotifDay : Nat) (n : SlaughterNotice) : Bool :=
  decide (resultsNotifDay ≤ n.noticeDay) && decide (addC biz (n.noticeDay - 1) 2 < n.slaughterDay)
  && n.slaughterhouse.isSome && n.movementPermit.isSome && n.individualIds && n.count.isSome

/-- For a slaughter on Tuesday 17 March 2026, a notice on Sunday the 15th is too late and one on
Friday the 13th is in time. -/
example :
    let notice : Date → SlaughterNotice := fun day =>
      ⟨day.toDays, some "", Date.toDays ⟨2026, 3, 17⟩, some "", true, some 1⟩
    noticeOk pt.biz 0 (notice ⟨2026, 3, 15⟩) = false ∧
    noticeOk pt.biz 0 (notice ⟨2026, 3, 13⟩) = true := by decide +kernel

/-- Source: DL 85/2012 [anexo] art. 38 n.º 2 (vigor 1900-01-01). No compensation for voluntary slaughter. -/
def voluntarySlaughterCompensation (_pigs : Nat) : Cents := 0

/-! ## Anexo art. 39 — vaccination -/

/-- Source: DL 85/2012 [anexo] art. 39 n.ºs 1, 2 (vigor 2012-10-20). Only gE-negative vaccines; breeding
pigs vaccinated three times a year. -/
def breederVaccinationOk (gENegative : Bool) (dosesInYear : Nat) : Bool :=
  gENegative && decide (dosesInYear ≥ 3)

/-- Source: DL 85/2012 [anexo] art. 39 n.ºs 3, 4 (vigor 2012-10-20). Replacement pigs: two doses 28 days
(four weeks) apart, before first service (and, if introduced, during quarantine). -/
def replacementVaccinationOk (d1 d2 firstService : Nat) (introduced : Bool)
    (quarantineStart quarantineEnd : Nat) : Bool :=
  decide (d2 = d1 + 28) && decide (d2 < firstService) &&
    (!introduced || (decide (quarantineStart ≤ d1) && decide (d2 ≤ quarantineEnd)))

/-- Source: DL 85/2012 [anexo] art. 39 n.ºs 5, 6 (vigor 2012-10-20). All pigs: first dose between 10 and 12
weeks of age (days 70–84), second 4 weeks later; fatteners not slaughtered by 8 months revaccinated every 4
months (`revacGapsMonths`: gaps between successive revaccinations, in months). -/
def youngVaccinationOk (firstAgeDays secondAgeDays : Nat) (slaughteredBy8m : Bool)
    (revacGapsMonths : List Nat) : Bool :=
  decide (70 ≤ firstAgeDays) && decide (firstAgeDays ≤ 84) && decide (secondAgeDays = firstAgeDays + 28) &&
    (slaughteredBy8m || (!revacGapsMonths.isEmpty && revacGapsMonths.all (· ≤ 4)))

end Law.Acts.DL_85_2012.P013
