import Law.Common
import Law.Prazos.Counting
import Law.Idades.Ages

/-!
# Lei 166/1999 (Lei Tutelar Educativa): transitional rules, measures, concurrence with penalties, detention

## Articles formalized
* [decreto] 2: transitional regime (reclassification of pending cases, old DL 314/78 measures and their
  equivalences).
* [anexo] 5, 8: execution ends at 21; several measures (simultaneous, successive, legal cumulation, the
  "dobro da medida mais grave" ceiling).
* [anexo] 7 n.º 2, 10–18: the individual measures and their duration limits; eligibility for the semiaberto and
  fechado regimes (17) and the internamento durations (18).
* [anexo] 21: 20-day reporting period of the reinsertion services.
* [anexo] 24–27: concurrence of tutelary measures with prison, detention-centre penalties, fines, suspended
  sentences and preventive detention.
* [anexo] 28: competence of the family and minors sections and when it ceases.
* [anexo] 43 n.º 2: provisional protective measures lapse after one month.
* [anexo] 50–52, 58: identification (3 hours), detention (48 / 12 hours), flagrante delicto thresholds,
  prerequisites of precautionary measures.

## Modelling choices and readings
* Durations of measures are whole months; hours and days are `Nat`. Ages are completed years. A criminal fact is a
  `Fact` with the maximum abstract prison penalty in months, whether it is a crime "contra as pessoas", and whether
  the procedure depends on complaint.
* "entre os 12 e os 16 anos" (decreto 2 n.º 3, anexo 28 n.º 1 b)) uses `lteHalfOpen` from `Law.Idades.Ages`
  (the reading under which LTE and criminal imputability partition ages ≥ 12).
* "jovem maior de 16 anos" (24–27) is read as having completed 16 (`16 ≤ age`); 14 n.º 4 "idade superior a 16
  anos" is kept with both readings (`consentReqStrict` completed 17, `consentReqLoose` completed 16).
* 8 n.º 6–7: which measure is "mais grave" is not a duration question; its duration is an input.
* 11 n.º 4 / 12 n.º 4: a uniform weekly plan (days per week, hours per day, weeks).
* 15 n.º 2: the exception extends the six months up to the programme's length, never beyond 12.
* 52 n.º 2: whether "cujo procedimento não dependa de queixa ou de acusação particular" qualifies all three
  alternatives or only the last is open: `keepAll` / `keepLast`, `complaint_clause_readings_differ`.
* Judgement facts (compatibility, sufficiency of economic means, "mais favorável", urgency) are `Bool` inputs.

## Findings
* 17 n.º 3–4: depends on the reading. A single fact that is not against persons, punished with more
  than five years, meets the letter of the fechado regime (n.º 4 a)) but not of the semiaberto
  (n.º 3) (`fechado_without_semiaberto`). Two readings:
  - restrictive, the prerequisites of n.º 3 are closed: the court can only choose between aberto and
    fechado, and for a minor under 14 the precautionary guarda can run in semiaberto (58 n.º 2–3)
    while the final internamento can only be aberto (`precautionary_harsher_than_final`);
  - a fortiori, a fact that allows fechado also allows the milder semiaberto: 58 n.º 2–3 sends to
    the prerequisites of 17 n.º 4 a) for a guarda in semiaberto, and 6 n.º 2 prefers the least
    intrusive regime. Both effects disappear.

## Notes (not findings)
* 11 n.º 4: with at most two days a week, the weekly rest day is always kept (`rest_day_automatic`).
* 12: sixty hours at the 11 n.º 4 maximum (6 h/week) take 10 weeks, which fits in three months
  (`sixty_hours_fit`).
* 7 n.º 2 + 18: a crime with maximum penalty under six months makes internamento impossible
  (`internamento_empty_below_six_months`).
* 25 n.º 3 vs n.º 4: with a detention penalty in course, a fechado measure absorbs the remaining penalty while an
  aberto/semiaberto one is served after it, so the harsher regime ends sooner (`fechado_ends_sooner`). Likely
  deliberate (fechado treated as equivalent custody); not reported as a finding.
* 24 n.º 2 keeps "admoestação" running during prison although it is a one-off act; harmless.
* 28: the DB repeats the line "2 - Cessa a competência ..." (DB artefact).

## Left out
Purpose clauses (13 n.º 1, 14 n.º 1, 17 n.º 1), the lists of rules, obligations and programmes (13 n.º 2, 14 n.º 2–3,
15 n.º 1), the reinsertion services' tasks (16 n.º 3–4), 26 n.º 2–3 (adaptation of duties), 43 n.º 1 and 3.
-/

namespace Law.Acts.Lei_166_1999.P025

open Law

/-! ## Common vocabulary -/

inductive Regime | aberto | semiaberto | fechado
  deriving DecidableEq, Repr

inductive RepMod | desculpas | compensacao | actividade
  deriving DecidableEq, Repr

inductive PrestMod | economica | tarefas
  deriving DecidableEq, Repr

/-- The tutelary measures (art. 4 n.º 1, read from the DB in this session). -/
inductive Measure
  | admoestacao | privacaoConduzir | reparacao (m : RepMod) | prestacoes (m : PrestMod)
  | regrasConduta | obrigacoes | programas | acompanhamento | internamento (r : Regime)
  deriving DecidableEq, Repr

/-- Source: Lei 166/1999 [anexo] art. 4 n.º 2 (vigor 1900-01-01). Only internamento is institutional. -/
def Measure.institutional : Measure → Bool
  | .internamento _ => true
  | _ => false

/-- A fact qualified as a crime: maximum abstract prison penalty in months, against persons, complaint-dependent. -/
structure Fact where
  maxMonths : Nat
  persons : Bool
  complaint : Bool := false
  deriving DecidableEq, Repr

/-- Boolean form of `Law.Idades.Ages.lteHalfOpen` ("entre os 12 e os 16 anos", half-open reading). -/
def inBand (y : Nat) : Bool := decide (12 ≤ y) && decide (y < 16)

theorem inBand_iff (y : Nat) : inBand y = true ↔ Law.Idades.Ages.lteHalfOpen y := by
  unfold inBand Law.Idades.Ages.lteHalfOpen; simp

theorem any_mono {α : Type} {l : List α} {p q : α → Bool} (h : ∀ x, p x = true → q x = true) :
    l.any p = true → l.any q = true := by
  simp only [List.any_eq_true]; rintro ⟨x, hx, hp⟩; exact ⟨x, hx, h x hp⟩

/-! ## Decreto art. 2: transitional regime -/

inductive PendingRoute | tutelarEducativo | protecaoLPCJP
  deriving DecidableEq, Repr

/-- Source: Lei 166/1999 [decreto] art. 2 n.º 3 e 5 (vigor 1900-01-01). A pending tutelary case about a crime
committed between 12 and 16 is reclassified as tutelar educativo; every other pending case goes to the LPCJP. -/
def pendingRoute (ageAtFact : Nat) (isCrime : Bool) : PendingRoute :=
  if isCrime && inBand ageAtFact then .tutelarEducativo else .protecaoLPCJP

/-- Source: Lei 166/1999 [decreto] art. 2 n.º 4 (vigor 1900-01-01). In reclassified cases internamento and
observation / institutional placements must be reviewed; other measures only "se necessário". -/
def reviewMandatory (internamentoOrPlacement : Bool) (necessary : Bool) : Bool :=
  internamentoOrPlacement || necessary

/-- Alíneas of DL 314/78 art. 18 named by decreto art. 2 (the rest are `other`). -/
inductive OldAlinea | i | j | l | other
  deriving DecidableEq, Repr

/-- Source: Lei 166/1999 [decreto] art. 2 n.º 6 a) (vigor 1900-01-01). For facts before entry into force the old
measures may be applied except alínea j). -/
def oldMeasureApplicable : OldAlinea → Bool
  | .j => false
  | _ => true

/-- Source: Lei 166/1999 [decreto] art. 2 n.º 8 e 9 (vigor 1900-01-01). Old measures i) and l) are equated to
internamento aberto and semiaberto; an already applied j) is executed under the semiaberto regime. -/
def oldEquivalent : OldAlinea → Option Regime
  | .i => some .aberto
  | .l => some .semiaberto
  | .j => some .semiaberto
  | .other => none

/-- Source: Lei 166/1999 [decreto] art. 2 n.º 7 (vigor 1900-01-01). Between the candidate measures the one most
favourable to the minor's educational interest applies (judgement: a score supplied by the court). -/
def mostFavourable {α : Type} (score : α → Nat) : List α → Option α
  | [] => none
  | a :: as => match mostFavourable score as with
    | none => some a
    | some b => if score b > score a then some b else some a

theorem pending_route_16 : pendingRoute 16 true = .protecaoLPCJP := by decide
theorem pending_route_15 : pendingRoute 15 true = .tutelarEducativo := by decide

/-! ## Art. 5, 8: end at 21 and plural measures -/

/-- Source: Lei 166/1999 [anexo] art. 5 (vigor 1900-01-01) and art. 8 n.º 6 e 7 (vigor 2015-02-14). Execution
ends at the latest when the young person completes 21 (ages in months). -/
def ageCapMonths : Nat := 21 * 12

/-- Source: Lei 166/1999 [anexo] art. 5 (vigor 1900-01-01). Effective duration of a measure starting at
`ageMonths`: cut at the 21st birthday. -/
def effectiveDuration (ageMonths dur : Nat) : Nat := min dur (ageCapMonths - ageMonths)

inductive Plural | simultaneous | substituteOrSuccessive | successive | legalCumulation
  deriving DecidableEq, Repr

/-- Source: Lei 166/1999 [anexo] art. 8 n.º 1–4 (vigor 2015-02-14). Treatment of several measures: two or more
internamentos not fully served → legal cumulation (n.º 4); concretely compatible → simultaneous (n.º 1);
otherwise same case → substitution or successive (n.º 2), different cases → successive (n.º 3). -/
def plural (severalInternamentosPending compatible sameCase : Bool) : Plural :=
  if severalInternamentosPending then .legalCumulation
  else if compatible then .simultaneous
  else if sameCase then .substituteOrSuccessive
  else .successive

/-- Source: Lei 166/1999 [anexo] art. 8 n.º 6 e 7 (vigor 2015-02-14). Successive service (or internamentos
in different regimes): total at most twice the most serious measure, and never past age 21. -/
def successiveTotal (durations : List Nat) (gravestDur ageMonths : Nat) : Nat :=
  effectiveDuration ageMonths (min durations.sum (2 * gravestDur))

theorem successive_le_double (ds : List Nat) (g a : Nat) : successiveTotal ds g a ≤ 2 * g := by
  unfold successiveTotal effectiveDuration; omega

/-! ## Art. 7 n.º 2, 10–16: individual measures -/

/-- Source: Lei 166/1999 [anexo] art. 10 (vigor 1900-01-01). Privação do direito de conduzir ciclomotores:
between one month and one year. -/
def privacaoOK (months : Nat) : Bool := 1 ≤ months && months ≤ 12

/-- A uniform weekly activity plan. -/
structure Plan where
  weeks : Nat
  daysPerWeek : Nat
  hoursPerDay : Nat
  deriving Repr

def Plan.hours (p : Plan) : Nat := p.weeks * p.daysPerWeek * p.hoursPerDay

/-- Source: Lei 166/1999 [anexo] art. 11 n.º 4 (vigor 2015-02-14). At most two days a week and three hours a day,
keeping a weekly rest day. -/
def weeklyOK (p : Plan) : Bool := p.daysPerWeek ≤ 2 && p.hoursPerDay ≤ 3 && p.daysPerWeek ≤ 6

/-- Source: Lei 166/1999 [anexo] art. 11 n.º 5 e 6 (vigor 2015-02-14). Activity for the victim: at most 12 hours
over at most four weeks; modalities b) and c) of n.º 1 need the victim's consent. -/
def reparacaoOK (m : RepMod) (p : Plan) (victimConsents : Bool) : Bool :=
  (m == .desculpas || victimConsents) &&
  (m != .actividade || (weeklyOK p && p.hours ≤ 12 && p.weeks ≤ 4))

/-- Source: Lei 166/1999 [anexo] art. 12 n.º 2 e 4 (vigor 1900-01-01). Community tasks: at most 60 hours over at
most three months (`spanDays` is the real span, `maxSpanDays` the length of the three months from the start),
with the weekly limits of art. 11 n.º 4. -/
def tarefasOK (p : Plan) (spanDays maxSpanDays : Nat) : Bool :=
  weeklyOK p && p.hours ≤ 60 && spanDays ≤ maxSpanDays

theorem rest_day_automatic (p : Plan) (h : p.daysPerWeek ≤ 2) : p.daysPerWeek ≤ 6 := by omega

/-- Sixty hours at the weekly maximum need exactly ten weeks (70 days), below the 89 days of the shortest
three-month span. -/
theorem sixty_hours_fit :
    tarefasOK ⟨10, 2, 3⟩ 70 89 = true ∧ (⟨10, 2, 3⟩ : Plan).hours = 60 ∧
    ∀ p : Plan, weeklyOK p = true → p.hours ≤ 6 * p.weeks := by
  refine ⟨by decide, by decide, ?_⟩
  intro p h
  simp only [weeklyOK, Bool.and_eq_true, decide_eq_true_eq] at h
  unfold Plan.hours
  have h1 : p.weeks * p.daysPerWeek ≤ p.weeks * 2 := Nat.mul_le_mul_left _ h.1.1
  have h2 : p.weeks * p.daysPerWeek * p.hoursPerDay ≤ p.weeks * 2 * 3 :=
    Nat.mul_le_mul h1 h.1.2
  omega

/-- Source: Lei 166/1999 [anexo] art. 13 n.º 3 (vigor 1900-01-01) and art. 14 n.º 5 (vigor 2015-02-14). Rules of
conduct and obligations last at most two years. -/
def regrasOK (months : Nat) : Bool := months ≤ 24

/-- Source: Lei 166/1999 [anexo] art. 14 n.º 4 (vigor 2015-02-14). Consent to a treatment programme is needed when
the minor is "de idade superior a 16 anos": strict reading (completed 17) and loose reading (completed 16). -/
def consentReqStrict (age : Nat) : Bool := 17 ≤ age
def consentReqLoose (age : Nat) : Bool := 16 ≤ age

theorem consent_readings_differ (a : Nat) : consentReqStrict a ≠ consentReqLoose a ↔ a = 16 := by
  unfold consentReqStrict consentReqLoose
  constructor
  · intro h; by_cases h1 : 17 ≤ a <;> by_cases h2 : 16 ≤ a <;> simp_all <;> omega
  · intro h; subst h; decide

/-- Source: Lei 166/1999 [anexo] art. 15 n.º 2 (vigor 1900-01-01). Formative programmes: six months, or the
programme's longer duration, never more than one year. -/
def programaMax (programMonths : Nat) : Nat := if programMonths > 6 then min programMonths 12 else 6

theorem programa_max_le_year (n : Nat) : programaMax n ≤ 12 := by
  unfold programaMax; split <;> omega

/-- Source: Lei 166/1999 [anexo] art. 16 n.º 5 (vigor 2015-02-14). Acompanhamento educativo: 3 months to 2 years,
counted from the trânsito em julgado of the homologation of the project. Returns the earliest and latest end. -/
def acompanhamentoWindow (homologationFinal : Date) : Date × Date :=
  (Law.Prazos.addMonths homologationFinal 3, Law.Prazos.addMonths homologationFinal 24)

/-! ## Art. 17, 18, 7 n.º 2: internamento -/

/-- Source: Lei 166/1999 [anexo] art. 17 n.º 3 (vigor 2015-02-14). Semiaberto: a crime against persons with
maximum > 3 years, or two or more crimes with maximum > 3 years. -/
def semiOK (fs : List Fact) : Bool :=
  fs.any (fun f => f.persons && decide (f.maxMonths > 36)) || decide (fs.countP (fun f => f.maxMonths > 36) ≥ 2)

/-- Source: Lei 166/1999 [anexo] art. 17 n.º 4 a) (vigor 2015-02-14). Factual prerequisite of the fechado
regime: a crime with maximum > 5 years, or two or more crimes against persons with maximum > 3 years. -/
def fechadoFacts (fs : List Fact) : Bool :=
  fs.any (fun f => decide (f.maxMonths > 60)) ||
    decide (fs.countP (fun f => f.persons && decide (f.maxMonths > 36)) ≥ 2)

/-- Source: Lei 166/1999 [anexo] art. 17 n.º 4 (vigor 2015-02-14). Fechado: n.º 4 a) and age ≥ 14 at the date of
application (b), cumulatively. -/
def fechadoOK (fs : List Fact) (age : Nat) : Bool := fechadoFacts fs && decide (14 ≤ age)

/-- Source: Lei 166/1999 [anexo] art. 17 n.º 2–4 (vigor 2015-02-14). Regime available for internamento. -/
def regimeOK (fs : List Fact) (age : Nat) : Regime → Bool
  | .aberto => true
  | .semiaberto => semiOK fs
  | .fechado => fechadoOK fs age

/-- Source: Lei 166/1999 [anexo] art. 18 (vigor 2015-02-14). Maximum duration in months: 2 years, except
fechado with a crime of maximum > 8 years or two crimes against persons of maximum > 5 years: 3 years. -/
def internamentoMax (fs : List Fact) : Regime → Nat
  | .fechado =>
    if fs.any (fun f => decide (f.maxMonths > 96)) ||
        decide (fs.countP (fun f => f.persons && decide (f.maxMonths > 60)) ≥ 2) then 36 else 24
  | _ => 24

/-- Source: Lei 166/1999 [anexo] art. 18 n.º 1 e 2 (vigor 2015-02-14) and art. 7 n.º 2 (vigor 1900-01-01).
A duration is lawful if ≥ 6 months, ≤ the art. 18 ceiling and ≤ the maximum prison penalty of the crime. -/
def internamentoDurOK (fs : List Fact) (r : Regime) (crimeMax d : Nat) : Bool :=
  6 ≤ d && d ≤ internamentoMax fs r && d ≤ crimeMax

theorem internamento_empty_below_six_months (fs : List Fact) (r : Regime) (c d : Nat) (h : c < 6) :
    internamentoDurOK fs r c d = false := by
  unfold internamentoDurOK
  simp only [Bool.and_eq_false_iff, decide_eq_false_iff_not]; omega

/-- Whenever the three-year ceiling applies, the fechado facts of art. 17 n.º 4 a) hold. -/
theorem three_years_implies_fechado_facts (fs : List Fact) (h : internamentoMax fs .fechado = 36) :
    fechadoFacts fs = true := by
  unfold internamentoMax at h
  unfold fechadoFacts
  rw [Bool.or_eq_true]
  by_cases hc : (fs.any (fun f => decide (f.maxMonths > 96)) ||
      decide (fs.countP (fun f => f.persons && decide (f.maxMonths > 60)) ≥ 2)) = true
  · rw [Bool.or_eq_true] at hc
    rcases hc with h1 | h2
    · left
      exact any_mono (fun f hf => by simp only [decide_eq_true_eq] at hf ⊢; omega) h1
    · right
      simp only [decide_eq_true_eq] at h2 ⊢
      refine Nat.le_trans h2 (List.countP_mono_left ?_)
      intro f _ hf
      simp only [Bool.and_eq_true, decide_eq_true_eq] at hf ⊢
      exact ⟨hf.1, by omega⟩
  · rw [if_neg hc] at h; simp at h

/-- **Finding that depends on the reading** (art. 17 n.º 3 read as closed). A single non-person
crime with maximum 8 years: fechado available (age 14), semiaberto not. -/
theorem fechado_without_semiaberto :
    regimeOK [⟨96, false, false⟩] 14 .fechado = true ∧ regimeOK [⟨96, false, false⟩] 14 .semiaberto = false := by
  decide

/-! ## Art. 58: precautionary measures -/

/-- Source: Lei 166/1999 [anexo] art. 58 n.º 1 (vigor 1900-01-01). Cumulative prerequisites of any precautionary
measure: evidence of the fact, foreseeable tutelary measure, founded danger of flight or reoffending. -/
def cautelarOK (evidence foreseeable danger : Bool) : Bool := evidence && foreseeable && danger

/-- Source: Lei 166/1999 [anexo] art. 58 n.º 2 e 3 (vigor 1900-01-01). Guarda em centro educativo (art. 57 c))
needs the facts of art. 17 n.º 4 a); under 14 it runs in semiaberto, from 14 in semiaberto or fechado. -/
def guardaCERegimes (fs : List Fact) (age : Nat) : List Regime :=
  if !fechadoFacts fs then [] else if age < 14 then [.semiaberto] else [.semiaberto, .fechado]

/-- **Finding that depends on the reading** (art. 17 n.º 3 read as closed). Under 14, a single
non-person crime with maximum 8 years: precautionary guarda in a semiaberto centre is allowed, but
the only internamento regime available as final measure is aberto. -/
theorem precautionary_harsher_than_final :
    guardaCERegimes [⟨96, false, false⟩] 13 = [.semiaberto] ∧
    regimeOK [⟨96, false, false⟩] 13 .semiaberto = false ∧
    regimeOK [⟨96, false, false⟩] 13 .fechado = false := by
  decide

/-! ## Art. 21 -/

/-- Source: Lei 166/1999 [anexo] art. 21 n.º 2 (vigor 1900-01-01). The reinsertion services answer the court's
request of n.º 1 within at most 20 days. -/
def reportOnTime (daysTaken : Nat) : Bool := daysTaken ≤ 20

/-! ## Art. 24–27: concurrence with penalties -/

/-- Admoestação, economic compensation and economic payments to the community. -/
def Measure.moneyLike : Measure → Bool
  | .admoestacao | .reparacao .compensacao | .prestacoes .economica => true
  | _ => false

/-- Source: Lei 166/1999 [anexo] art. 24 n.º 1 e 2 (vigor 1900-01-01). Effective prison of a young person over
16 ends the measure, unless it is money-like and the young person has enough economic means during prison. -/
def ceasesOnPrison (age : Nat) (m : Measure) (meansEnough : Bool) : Bool :=
  decide (16 ≤ age) && !(m.moneyLike && meansEnough)

/-- Source: Lei 166/1999 [anexo] art. 24 n.º 3 (vigor 1900-01-01). When the measure ceases, prison starts on the
date the conviction becomes final. -/
def prisonStart (finalDate : Date) : Date := finalDate

inductive Seq | measureThenPenalty | penaltyThenMeasure | concurrent | absorb
  deriving DecidableEq, Repr

/-- Source: Lei 166/1999 [anexo] art. 25 (vigor 1900-01-01). Order between detention-centre penalties and
tutelary measures for a young person over 16. `measureFirst` = the measure was being served when the penalty came. -/
def detentionOrder (measureInCourse : Bool) (m : Measure) (compatible : Bool) : Seq :=
  if measureInCourse then
    (if m.institutional then .measureThenPenalty else .concurrent)
  else match m with
    | .internamento .fechado => .absorb
    | .internamento _ => .penaltyThenMeasure
    | _ => if compatible then .concurrent else .penaltyThenMeasure

/-- Source: Lei 166/1999 [anexo] art. 25 n.º 4 (vigor 1900-01-01). Fechado measure applied during a detention
penalty ending at `penEnd`: the penalty ceases when its remainder ≤ the measure's duration, and the measure starts
then. Returns the start of the measure (time in months). -/
def absorbStart (now penEnd dur : Nat) : Nat := max now (penEnd - dur)

/-- End of all custody under n.º 3 (served after) and n.º 4 (absorption). -/
def endAfter (penEnd dur : Nat) : Nat := penEnd + dur
def endAbsorb (now penEnd dur : Nat) : Nat := absorbStart now penEnd dur + dur

/-- Note: the harsher fechado regime finishes no later than aberto/semiaberto, and strictly sooner when both
penalty remainder and measure are positive. -/
theorem fechado_ends_sooner (now penEnd dur : Nat) (h1 : now < penEnd) (h2 : 0 < dur) :
    endAbsorb now penEnd dur < endAfter penEnd dur := by
  unfold endAbsorb endAfter absorbStart; omega

inductive Art26Action | maySuspendSubsidiary | mustSuspend | modifyDuties
  deriving DecidableEq, Repr

inductive LightPenalty | multa | trabalhoComunidade | suspensao
  deriving DecidableEq, Repr

/-- Source: Lei 166/1999 [anexo] art. 26 n.º 1 (vigor 1900-01-01). Young person over 16 serving internamento:
a fine he cannot pay → the court may suspend subsidiary prison (only if he cannot pay); community work → it must
suspend the prison fixed in the sentence; suspended sentence → it modifies the duties. -/
def art26Action (p : LightPenalty) (cannotPay : Bool) : Option Art26Action :=
  match p with
  | .multa => if cannotPay then some .maySuspendSubsidiary else none
  | .trabalhoComunidade => some .mustSuspend
  | .suspensao => some .modifyDuties

inductive PrevEffect | continues | suspended | continuesInFechado
  deriving DecidableEq, Repr

/-- Source: Lei 166/1999 [anexo] art. 27 n.º 1, 2, 3 e 5 (vigor 1900-01-01). Preventive detention of a young person
over 16: money-like measures stay compatible unless means are insufficient; other non-institutional measures
continue if the judge finds them compatible (n.º 4), otherwise do not start / are interrupted; internamento
continues, in a fechado centre for the time of the detention. -/
def preventiveEffect (m : Measure) (meansEnough judgeCompatible : Bool) : PrevEffect :=
  if m.institutional then .continuesInFechado
  else if m.moneyLike then (if meansEnough then .continues else .suspended)
  else if judgeCompatible then .continues else .suspended

/-! ## Art. 28: competence -/

/-- Source: Lei 166/1999 [anexo] art. 28 n.º 1 b), n.º 2 e 3 (vigor 2015-02-14). The family and minors section
judges facts by 12–16-year-olds; competence ceases (case not opened or archived) if effective prison was imposed
for a crime committed at 16–18, or the minor completes 18 before the first-instance decision. -/
def competent (ageAtFact ageAtDecision : Nat) (prisonFor16to18 : Bool) : Bool :=
  inBand ageAtFact && decide (ageAtDecision < 18) && !prisonFor16to18

/-- A case decided at 17 can lead to a measure executed for up to four more years (until 21, art. 5). -/
theorem decided_at_17_runs_to_21 :
    competent 15 17 false = true ∧ effectiveDuration (17 * 12) 48 = 48 := by decide

/-! ## Art. 43 n.º 2 -/

/-- Source: Lei 166/1999 [anexo] art. 43 n.º 2 (vigor 2015-02-14). An urgent provisional protective measure lapses
unless confirmed in an action filed within one month of the decree. -/
def provisionalLapses (decreed filed : Option Date) (confirmed : Bool) : Bool :=
  match decreed, filed with
  | some d, some f => !(decide (f ≤ Law.Prazos.addMonths d 1) && confirmed)
  | _, _ => true

/-! ## Art. 50–52: identification and detention -/

/-- Source: Lei 166/1999 [anexo] art. 50 b) (vigor 1900-01-01). At most three hours in a police station for
identification. -/
def identificationOK (hours : Nat) : Bool := hours ≤ 3

/-- Source: Lei 166/1999 [anexo] art. 51 n.º 1 a) e b) (vigor 1900-01-01). Maximum hours before presentation to
the judge: 48 in flagrante delicto, 12 otherwise. -/
def presentationMaxHours (flagrante : Bool) : Nat := if flagrante then 48 else 12

/-- Source: Lei 166/1999 [anexo] art. 51 n.º 2 (vigor 1900-01-01). Detention outside flagrante: only when parents
or guardians cannot secure appearance, by judge's warrant, at the request of the MP during the inquiry and
afterwards also ex officio. -/
def warrantDetentionOK (parentsCannotSecure warrant mpRequest duringInquiry : Bool) : Bool :=
  parentsCannotSecure && warrant && (mpRequest || !duringInquiry)

/-- Source: Lei 166/1999 [anexo] art. 52 n.º 1 (vigor 2015-02-14). Flagrante detention only for a fact punishable
with prison. -/
def flagranteDetentionOK (punishableWithPrison : Bool) : Bool := punishableWithPrison

/-- Source: Lei 166/1999 [anexo] art. 52 n.º 2 (vigor 2015-02-14). Detention is kept for a person crime of max
≥ 3 years, a crime of max ≥ 5 years, or two or more crimes of max > 3 years. `keepAll`: the public-prosecution
clause qualifies every alternative; `keepLast`: only the third. -/
def keepAll (fs : List Fact) : Bool :=
  fs.any (fun f => !f.complaint && f.persons && decide (f.maxMonths ≥ 36)) ||
  fs.any (fun f => !f.complaint && decide (f.maxMonths ≥ 60)) ||
  decide (fs.countP (fun f => !f.complaint && decide (f.maxMonths > 36)) ≥ 2)

def keepLast (fs : List Fact) : Bool :=
  fs.any (fun f => f.persons && decide (f.maxMonths ≥ 36)) ||
  fs.any (fun f => decide (f.maxMonths ≥ 60)) ||
  decide (fs.countP (fun f => !f.complaint && decide (f.maxMonths > 36)) ≥ 2)

/-- Source: Lei 166/1999 [anexo] art. 52 n.º 3 (vigor 2015-02-14). Outside n.º 2 the minor is only identified. -/
def flagranteOutcome (punishable : Bool) (fs : List Fact) (allReading : Bool) : String :=
  if !punishable then "no detention"
  else if (if allReading then keepAll fs else keepLast fs) then "detention kept" else "identification only"

theorem complaint_clause_readings_differ :
    keepAll [⟨36, true, true⟩] = false ∧ keepLast [⟨36, true, true⟩] = true := by decide

theorem keepAll_le_keepLast (fs : List Fact) (h : keepAll fs = true) : keepLast fs = true := by
  unfold keepAll at h; unfold keepLast
  simp only [Bool.or_eq_true] at h ⊢
  rcases h with (h | h) | h
  · exact Or.inl (Or.inl (any_mono (fun f hf => by
      simp only [Bool.and_eq_true] at hf ⊢; exact ⟨hf.1.2, hf.2⟩) h))
  · exact Or.inl (Or.inr (any_mono (fun f hf => by
      simp only [Bool.and_eq_true] at hf ⊢; exact hf.2) h))
  · exact Or.inr h

/-- The detention-maintenance threshold (≥ 3 years, person crime) is wider than the semiaberto one (> 3 years):
a person crime of exactly 3 years keeps the detention but never allows semiaberto internamento. -/
theorem detention_wider_than_semiaberto :
    keepAll [⟨36, true, false⟩] = true ∧ semiOK [⟨36, true, false⟩] = false := by decide

end Law.Acts.Lei_166_1999.P025
