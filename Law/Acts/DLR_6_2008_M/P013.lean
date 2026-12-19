import Law.Common

/-!
# DLR 6/2008/M batch 013 — Madeira teaching-career statute (ECD-RAM): transitional rules
(decreto arts. 2–4, 6–10) and the statute itself (anexo arts. 21, 25, 30, 34, 35, 40, 45, 53, 57,
58, 65, 72–75, 79)

## Articles formalized (text read from `data/dre.sqlite3`)
* `[decreto] art. 2`: in-service professionalisation finished within three school years counted
  from 2007-2008 inclusive; provisional appointment becomes definitive at the start of the next
  school year (`profDeadlineOk`, `definitiveFrom`).
* `[decreto] art. 3`: transition from the DL 312/99 scale by old escalão (`transitionRule`), the
  index-placement rules (`firstAtLeast`, `exactIndex`) and the no-pay-cut guarantee of n.º 12.
* `[decreto] art. 4`: the three cumulative requirements of salary repositioning (60 and 124 days).
* `[decreto] art. 6`: equivalences of DR 11/98 mentions and unevaluated service deemed Bom.
* `[decreto] art. 7`: degree-based repositioning only for degrees obtained by 2008-08-31.
* `[decreto] art. 8` with `[anexo] art. 75`: safeguard of old lesson-time reductions.
* `[decreto] arts. 9, 10`: which regime (old ECD / ECD-RAM) governs mobility and timetables.
* `[anexo] art. 21` n.º 2: qualification for special education (≥ 2 years of service).
* `[anexo] art. 25`: admission requirements, 2-year impediment, Portuguese-language test.
* `[anexo] arts. 30, 74`: absence thresholds 5/10 lesson days, substitution, 6 consecutive periods.
* `[anexo] arts. 34, 35`: probation (suspension > 6 weeks, repetition at 15 days, ≥ Bom), entry.
* `[anexo] art. 40`: progression requirements, 25/50 training hours, vacancies, module lengths.
* `[anexo] art. 45`: evaluation only after half the cycle / 180 days of service.
* `[anexo] art. 53`: 1 / 2 years' reduction for master / doctorate.
* `[anexo] arts. 57, 58, 79`: hourly pay `(Rb×12)/(52×N)`, overtime premia 25 %/50 %, night ×1,25,
  overtime cap 5 h/week and protected teachers.
* `[anexo] art. 65`: one school year of requisição/destacamento, extendable, endable at any time.
* `[anexo] arts. 72, 73`: 35 h/week in 5 days; lesson component 25 h / 22 h.

## Modelling choices and readings
* A school year is named by its starting calendar year (`2007` = 2007-2008) and is taken to run
  from 1 September to 31 August, as art. 35 n.º 2 ("produz efeitos ... a partir de 1 de setembro")
  and decreto arts. 9–10 (old rules "até 31 de Agosto de 2007", new ones "a partir do ano escolar
  2007-2008") imply.
* Day periods ("60 dias", "124 dias", "180 dias") are counted in calendar days with `Date.addDays`;
  the act gives no counting rule.
* Mentions: only those named in the batch (Excelente, Muito bom, Bom, Insuficiente) plus a generic
  `otherBelowBom` for any lower mention the batch does not name.
* The entry into force of the ECD-RAM, the date counting resumed after Leis 43/2005 and 53-C/2006,
  and the new index table (anexo II, not in this batch) are parameters.
* Judgment facts ("motivos atendíveis", "casos excepcionais devidamente fundamentados",
  "conveniência de serviço", "robustez física", "domínio perfeito da língua") are `Bool` inputs.

## Notes (not findings)
* Art. 75 n.os 1 and 2: the caps "até ao limite de oito / sete horas" can never bind: the three
  steps add up to exactly 8 (2+2+4) and 7 (1+2+4) (`art75_cap_never_binds`).
* Art. 8 n.º 1 c) admits two readings: old reduction plus art. 75 reductions capped at 8 h
  (additive, used here) or the larger of the two; they differ (`art8_readings_differ`).
* Art. 8 n.º 2 disapplies art. 75 n.º 3, which the DB shows as "[Revogado.]": a dead reference.
* Art. 40 n.º 3 still lists the 3.º escalão, but its only requirement for it, alínea a), is
  "(Revogada)": progression to the 3.º escalão now needs only n.º 2 (`progress_to3_no_extra`).
* Art. 53 + art. 40 n.º 6: a doctorate removes the whole two-year module of the 5.º escalão
  (`doctorate_erases_fifth_module`).
* Art. 58 n.º 2 multiplies "o valor da hora extraordinária diurna" by 1,25 without saying whether
  the first-hour (125 %) or subsequent-hour (150 %) value is meant (`night_readings_differ`).
* Art. 57 computes the normal hourly rate on N = 35 h, while art. 79 n.º 4 bases the value of the
  extra lesson hour on the lesson component (art. 73). Read as a special rule for extra lesson
  hours this is consistent; the two bases differ by a factor 35/22 or 35/25
  (`lessonBase_gt_normalBase`).
* Art. 4 c): "antes da data referida na alínea anterior" may mean the resumption date or the date
  the module is completed; both are parameters of `art4Repositioned`.
* Art. 3 n.os 4, 7, 8 require an index *equal* to the old one; whether the new table contains it
  depends on anexo II (not in this batch). `exactIndex` returns `none` when it does not.
* Decreto arts. 9–10 regulate mobility in force at the ECD-RAM start only up to 2007-08-31 and
  mobility authorised from 2007-2008; earlier-authorised mobility continuing after that date falls
  to the general rules of the statute (no gap in practice).

## Findings
None.

## Left out
Pay amounts (anexo II indices), the regulations announced in arts. 2 n.º 4, 25 n.º 7, 30 n.º 3,
34 n.º 7, 40 n.º 8, 53 n.º 4; art. 65 n.º 3 b) (reconversion "de acordo com ... as necessidades dos
serviços") is kept as an outcome label only.
-/

namespace Law.Acts.DLR_6_2008_M.P013

open Law

/-! ## Common vocabulary -/

/-- First day (1 September) of the school year that starts in calendar year `y`. -/
def schoolYearStart (y : Nat) : Date := ⟨y, 9, 1⟩

/-- Last day (31 August) of the school year that starts in calendar year `y`. -/
def schoolYearEnd (y : Nat) : Date := ⟨y + 1, 8, 31⟩

/-- Performance mentions named in this batch (lower mentions not named are `otherBelowBom`). -/
inductive Mencao
  | excelente | muitoBom | bom | insuficiente | otherBelowBom
  deriving DecidableEq, Repr

def Mencao.atLeastBom : Mencao → Bool
  | .excelente | .muitoBom | .bom => true
  | _ => false

/-- Teaching level, for arts. 30, 73, 74, 75. -/
inductive Nivel
  | preEscolarOu1Ciclo   -- educação pré-escolar and 1.º ciclo
  | outros               -- 2.º/3.º ciclos, secundário, educação especial
  deriving DecidableEq, Repr

/-! ## Decreto art. 2 — in-service professionalisation -/

/-- Source: DLR 6/2008/M [decreto] art. 2 n.º 2 (vigor 1900-01-01). Professionalisation must be
concluded within three school years counted from 2007-2008 inclusive: last admissible school year
is 2009-2010. -/
def profDeadlineOk (concludedSchoolYear : Nat) : Bool :=
  concludedSchoolYear < 2007 + 3

/-- Source: DLR 6/2008/M [decreto] art. 2 n.º 3 (vigor 1900-01-01). The provisional appointment of
pre-career teachers becomes definitive at the start of the school year after conclusion. -/
def definitiveFrom (concludedSchoolYear : Nat) : Date := schoolYearStart (concludedSchoolYear + 1)

theorem prof_last_year : profDeadlineOk 2009 = true ∧ profDeadlineOk 2010 = false := by decide

/-- Latest possible definitive appointment under art. 2: 1 September 2010. -/
theorem latest_definitive (y : Nat) (h : profDeadlineOk y = true) :
    definitiveFrom y ≤ ⟨2010, 9, 1⟩ := by
  unfold profDeadlineOk at h
  simp only [decide_eq_true_eq] at h
  show Date.key _ ≤ Date.key _
  simp only [definitiveFrom, schoolYearStart, Date.key]; omega

/-! ## Decreto art. 3 — transition to the new career structure -/

/-- Old position under DL 312/99 (as distinguished by art. 3). -/
inductive OldPos
  | esc (e : Nat)                -- escalão e (general case)
  | bachEntered1At7              -- bacharel who entered at 1.º escalão, now at 7.º (n.º 4)
  | bachEntered3At7 (nivel : Nat) -- bacharel who entered at 3.º escalão, 7.º escalão, level 1–3
  | qualif2                      -- nível de qualificação 2 (n.º 9)
  deriving DecidableEq, Repr

/-- How the transition is made. -/
inductive TransRule
  | stayUntilTotalService (years : Nat)   -- keep old scale until total service; then escalão 1
  | stayUntilInEscalao (years : Nat)      -- keep old scale until years in escalão; then escalão 1
  | indexAtLeast                          -- new escalão with index equal or immediately above
  | indexEqual                            -- new escalão with equal index
  | staged (yearsLevel1 yearsLevel2 newEscalao : Nat) -- n.º 5 a) and b)
  | viaArt15ThenEscalao (newEscalao : Nat) -- n.º 6
  | keepOldIndices                        -- n.º 9
  | none                                  -- position not covered
  deriving DecidableEq, Repr

/-- Source: DLR 6/2008/M [decreto] art. 3 n.os 1–9 (vigor 1900-01-01). Transition rule by old
position; every waiting period needs a minimum mention of Bom (see `waitCounts`). -/
def transitionRule : OldPos → TransRule
  | .esc 1 | .esc 2 => .stayUntilTotalService 8
  | .esc 3 => .stayUntilInEscalao 3
  | .esc 4 | .esc 5 | .esc 6 => .indexAtLeast
  | .esc 7 => .indexEqual                  -- licenciados at 7.º escalão (n.º 4)
  | .esc 8 | .esc 9 | .esc 10 => .indexEqual
  | .bachEntered1At7 => .indexEqual
  | .bachEntered3At7 1 => .staged 4 2 5
  | .bachEntered3At7 2 => .viaArt15ThenEscalao 5
  | .bachEntered3At7 3 => .indexEqual
  | .qualif2 => .keepOldIndices
  | _ => .none

/-- Source: DLR 6/2008/M [decreto] art. 3 n.os 1, 2, 5 (vigor 1900-01-01). Waiting time counts
only with a minimum mention of Bom. -/
def waitCounts (m : Mencao) : Bool := m.atLeastBom

/-- Source: DLR 6/2008/M [decreto] art. 3 n.º 3 (vigor 1900-01-01). First new escalão (1-based)
whose index is equal to or immediately above the old index; `tbl` lists the new indices. -/
def firstAtLeast (tbl : List Nat) (idx : Nat) : Option Nat :=
  go tbl 1
where
  go : List Nat → Nat → Option Nat
    | [], _ => none
    | x :: xs, k => if idx ≤ x then some k else go xs (k + 1)

/-- Source: DLR 6/2008/M [decreto] art. 3 n.os 4, 7, 8 (vigor 1900-01-01). New escalão with an
index equal to the old one, if the new table has it. -/
def exactIndex (tbl : List Nat) (idx : Nat) : Option Nat :=
  go tbl 1
where
  go : List Nat → Nat → Option Nat
    | [], _ => none
    | x :: xs, k => if idx = x then some k else go xs (k + 1)

/-- Source: DLR 6/2008/M [decreto] art. 3 n.º 12 (vigor 1900-01-01). The transition can never
reduce base pay. -/
def noPayCut (oldBase newBase : Cents) : Prop := oldBase ≤ newBase

theorem firstAtLeast_go_ge (idx : Nat) :
    ∀ (tbl : List Nat) (k j : Nat), firstAtLeast.go idx tbl k = some j →
      ∃ x, tbl[j - k]? = some x ∧ idx ≤ x ∧ k ≤ j := by
  intro tbl
  induction tbl with
  | nil => intro k j h; simp [firstAtLeast.go] at h
  | cons x xs ih =>
    intro k j h
    simp only [firstAtLeast.go] at h
    split at h
    · cases h; exact ⟨x, by simp, by assumption, Nat.le_refl _⟩
    · obtain ⟨y, hy, hle, hk⟩ := ih (k + 1) j h
      refine ⟨y, ?_, hle, by omega⟩
      have : j - k = (j - (k + 1)) + 1 := by omega
      rw [this]; simpa using hy

/-- The "equal or immediately above" placement never lands on a lower index. -/
theorem firstAtLeast_never_lower (tbl : List Nat) (idx j : Nat)
    (h : firstAtLeast tbl idx = some j) : ∃ x, tbl[j - 1]? = some x ∧ idx ≤ x := by
  obtain ⟨x, hx, hle, _⟩ := firstAtLeast_go_ge idx tbl 1 j h
  exact ⟨x, hx, hle⟩

theorem transition_cases :
    transitionRule (.esc 2) = .stayUntilTotalService 8 ∧
    transitionRule (.esc 3) = .stayUntilInEscalao 3 ∧
    transitionRule (.bachEntered3At7 1) = .staged 4 2 5 ∧
    transitionRule (.esc 11) = .none := by decide

/-! ## Decreto art. 4 — special salary repositioning -/

/-- Source: DLR 6/2008/M [decreto] art. 4 a)–c) (vigor 1900-01-01). Cumulative requirements:
(a) reflection document within 60 days of the ECD-RAM's entry into force; (b) module completed
within 124 days of the resumption of time counting; (c) mention at least Satisfaz obtained before
the reference date of b) (`refC`, see header). -/
def art4Repositioned (ecdStart docSubmitted resumption moduleDone mentionDate refC : Date)
    (mentionAtLeastSatisfaz : Bool) : Bool :=
  decide (docSubmitted ≤ ecdStart.addDays 60) &&
  decide (moduleDone ≤ resumption.addDays 124) &&
  mentionAtLeastSatisfaz && decide (mentionDate < refC)

/-! ## Decreto art. 6 — transitional evaluation -/

/-- Mentions under DR 11/98. -/
inductive OldMencao
  | naoSatisfaz | satisfaz | bom
  deriving DecidableEq, Repr

/-- Source: DLR 6/2008/M [decreto] art. 6 n.º 2 (vigor 1900-01-01). Não satisfaz → Insuficiente;
Satisfaz and Bom → Bom. -/
def oldToNew : OldMencao → Mencao
  | .naoSatisfaz => .insuficiente
  | .satisfaz | .bom => .bom

/-- Source: DLR 6/2008/M [decreto] art. 6 n.º 3 (vigor 1900-01-01). For transition to the 6.º
escalão, service actually rendered and not evaluated up to 2007-08-31 counts as Bom. -/
def mentionForSixth (serviceDate : Date) (evaluated : Option Mencao) : Option Mencao :=
  match evaluated with
  | some m => some m
  | none => if serviceDate ≤ ⟨2007, 8, 31⟩ then some .bom else none

/-- Any old positive mention counts as Bom for progression: Satisfaz is upgraded. -/
theorem satisfaz_counts_as_bom : (oldToNew .satisfaz).atLeastBom = true := rfl

/-! ## Decreto art. 7 — academic degrees -/

/-- Source: DLR 6/2008/M [decreto] art. 7 n.os 1–4 (vigor 1900-01-01). Repositioning for a
licenciatura (n.º 1) or master/doctorate (n.º 3) acquired by career teachers applies only to degrees
obtained up to 2008-08-31, in a relevant domain. -/
def art7Repositioning (professionalised inCareer relevantDomain : Bool) (degreeDate : Date) : Bool :=
  professionalised && inCareer && relevantDomain && decide (degreeDate ≤ ⟨2008, 8, 31⟩)

theorem art7_cliff :
    art7Repositioning true true true ⟨2008, 8, 31⟩ = true ∧
    art7Repositioning true true true ⟨2008, 9, 1⟩ = false := by decide

/-! ## Anexo art. 75 and decreto art. 8 — lesson-time reductions -/

/-- Source: DLR 6/2008/M [anexo] art. 75 n.os 1–2 (vigor 2023-07-27). Weekly lesson-time reduction
(hours) by age and years of teaching service; 2.º/3.º ciclos, secundário, especial: 2+2+4 up to 8;
pre-school and 1.º ciclo: 1+2+4 up to 7. -/
def art75Reduction (n : Nivel) (age service : Nat) : Nat :=
  let first := match n with | .preEscolarOu1Ciclo => 1 | .outros => 2
  let cap := match n with | .preEscolarOu1Ciclo => 7 | .outros => 8
  let r := (if age ≥ 50 ∧ service ≥ 15 then first else 0) +
           (if age ≥ 55 ∧ service ≥ 20 then 2 else 0) +
           (if age ≥ 60 ∧ service ≥ 25 then 4 else 0)
  min r cap

/-- Source: DLR 6/2008/M [anexo] art. 75 n.º 4 (vigor 2023-07-27). A reduction takes effect at the
start of the school year after the requirements are met (`metSchoolYear` names that year). -/
def art75EffectiveFrom (metSchoolYear : Nat) : Date := schoolYearStart (metSchoolYear + 1)

/-- Source: DLR 6/2008/M [anexo] art. 75 n.º 6 (vigor 2023-07-27). The reduction moves to the
individual non-lesson component; total weekly service stays 35 h. Returns (lesson, non-lesson). -/
def weeklySplit (lesson reduction : Nat) : Nat × Nat :=
  (lesson - reduction, 35 - (lesson - reduction))

theorem art75_cap_never_binds (n : Nivel) (age service : Nat) :
    art75Reduction n age service =
      (match n with | .preEscolarOu1Ciclo => 1 | .outros => 2) * (if age ≥ 50 ∧ service ≥ 15 then 1 else 0) +
      (if age ≥ 55 ∧ service ≥ 20 then 2 else 0) + (if age ≥ 60 ∧ service ≥ 25 then 4 else 0) := by
  unfold art75Reduction
  cases n <;> simp only <;> (repeat' split) <;> omega

theorem art75_max : art75Reduction .outros 60 25 = 8 ∧ art75Reduction .preEscolarOu1Ciclo 60 25 = 7 := by
  decide

/-- Age alone never suffices: with fewer than 15 years of service there is no reduction. -/
theorem art75_needs_service (n : Nivel) (age s : Nat) (h : s < 15) : art75Reduction n age s = 0 := by
  unfold art75Reduction; cases n <;> simp only <;> (repeat' split) <;> omega

/-- Source: DLR 6/2008/M [decreto] art. 8 n.º 1 (vigor 2008-02-26). Teachers who on 2007-08-31
already had an old reduction (2, 4, 6 or 8 h): 8 h is kept with no art. 75 n.º 1 reduction; 2/4/6 h
are kept and may be topped up with art. 75 n.º 1 reductions up to 8 h (additive reading). -/
def art8Reduction (old art75 : Nat) : Nat :=
  if old ≥ 8 then old else min (old + art75) 8

/-- Alternative reading of art. 8 n.º 1 c): the larger of the old reduction and the art. 75 one. -/
def art8ReductionMax (old art75 : Nat) : Nat :=
  if old ≥ 8 then old else min (max old art75) 8

theorem art8_never_loses (old a : Nat) : old ≤ art8Reduction old a ∨ old > 8 := by
  unfold art8Reduction; split <;> omega

theorem art8_readings_differ : art8Reduction 6 2 = 8 ∧ art8ReductionMax 6 2 = 6 := by decide

theorem art8_le_cap (old a : Nat) (h : old ≤ 8) : art8Reduction old a ≤ 8 := by
  unfold art8Reduction; split <;> omega

/-! ## Decreto arts. 9, 10 — which regime applies -/

inductive Regime | oldECD | ecdRAM
  deriving DecidableEq, Repr

/-- Source: DLR 6/2008/M [decreto] art. 9 n.os 1–2 (vigor 1900-01-01). Counting of service time in
technical-pedagogical mobility: old ECD art. 36 rules up to 2007-08-31 for mobility in force at the
ECD-RAM start; ECD-RAM for mobility authorised from 2007-2008. `none`: not covered by art. 9. -/
def mobilityRegime (inForceAtStart : Bool) (authorisedSchoolYear : Nat) (d : Date) : Option Regime :=
  if authorisedSchoolYear ≥ 2007 then some .ecdRAM
  else if inForceAtStart && decide (d ≤ ⟨2007, 8, 31⟩) then some .oldECD
  else none

/-- Source: DLR 6/2008/M [decreto] art. 10 n.os 1–2 (vigor 1900-01-01). Timetable rules: old ECD
arts. 76–85 up to 2007-08-31, ECD-RAM from school year 2007-2008. -/
def timetableRegime (d : Date) : Regime :=
  if d ≤ ⟨2007, 8, 31⟩ then .oldECD else .ecdRAM

theorem timetable_switch :
    timetableRegime ⟨2007, 8, 31⟩ = .oldECD ∧ timetableRegime (schoolYearStart 2007) = .ecdRAM := by
  decide

/-! ## Anexo art. 21 — specialised training -/

/-- Source: DLR 6/2008/M [anexo] art. 21 n.º 2 (vigor 1900-01-01). Qualification for special
education: professionalised teacher, ≥ 2 years of regular or special teaching service, pass in a
dedicated course at a higher-education institution with its own resources in the field. -/
def specialEdQualified (professionalised : Bool) (yearsService : Nat) (passed qualifiedInstitution : Bool) :
    Bool :=
  professionalised && decide (yearsService ≥ 2) && passed && qualifiedInstitution

/-! ## Anexo art. 25 — admission requirements -/

/-- Source: DLR 6/2008/M [anexo] art. 25 n.º 1 a)–d) (vigor 2012-08-30). General admission
requirements to a competition (all judgment facts are inputs). -/
def admissible (qualifications militaryDuties notBarred fitAndVaccinated : Bool) : Bool :=
  qualifications && militaryDuties && notBarred && fitAndVaccinated

/-- Source: DLR 6/2008/M [anexo] art. 25 n.º 6 (vigor 2012-08-30). Proven alcoholism or drug
addiction bars teaching for two years from its verification. -/
def addictionBarActive (verified d : Date) : Bool :=
  decide (verified ≤ d) && decide (d < ⟨verified.y + 2, verified.m, verified.d⟩)

/-- Source: DLR 6/2008/M [anexo] art. 25 n.º 7 (vigor 2012-08-30). Portuguese-language test:
mandatory for non-nationals, optional (may be required) otherwise. -/
def languageTestRequired (portugueseNational demanded : Bool) : Bool :=
  !portugueseNational || demanded

/-! ## Anexo arts. 30 and 74 — absences and substitution -/

/-- Source: DLR 6/2008/M [anexo] art. 74 n.º 5 (vigor 1900-01-01). Short absence threshold in
lesson days: 5 (pre-school, 1.º ciclo) or 10 (2.º/3.º ciclos, secundário). -/
def shortAbsenceMax : Nivel → Nat
  | .preEscolarOu1Ciclo => 5
  | .outros => 10

/-- Source: DLR 6/2008/M [anexo] art. 74 n.º 5 (vigor 1900-01-01). Short absence: not above the
threshold. -/
def isShortAbsence (n : Nivel) (lessonDays : Nat) : Bool := lessonDays ≤ shortAbsenceMax n

/-- Source: DLR 6/2008/M [anexo] art. 30 n.º 2 (vigor 2012-08-30). Substitution by a quadro de
zona pedagógica teacher: annual absence, or temporary absence longer than 5 / 10 lesson days. -/
def qzpSubstitution (n : Nivel) (annual : Bool) (lessonDays : Nat) : Bool :=
  annual || decide (lessonDays > shortAbsenceMax n)

/-- Arts. 30 and 74 partition temporary absences: each is exactly one of short (in-school
substitution) or QZP-substitutable, with the same threshold. -/
theorem absences_partition (n : Nivel) (k : Nat) :
    isShortAbsence n k = !qzpSubstitution n false k := by
  unfold isShortAbsence qzpSubstitution
  cases n
  · by_cases h : k ≤ 5 <;> simp [shortAbsenceMax, h] <;> omega
  · by_cases h : k ≤ 10 <;> simp [shortAbsenceMax, h] <;> omega

/-- Source: DLR 6/2008/M [anexo] art. 74 n.os 3–4 (vigor 1900-01-01). At most six consecutive
lesson periods; the substitute for a short absence is warned at least the day before it starts. -/
def art74Ok (consecutivePeriods : Nat) (warned absenceStart : Date) : Bool :=
  decide (consecutivePeriods ≤ 6) && decide (warned < absenceStart)

/-- Substitution modes of art. 74 n.º 6, in order of preference. -/
inductive SubstMode | permuta | aulaPorDocenteQuadro | actividadesEnriquecimento
  deriving DecidableEq, Repr

/-- Source: DLR 6/2008/M [anexo] art. 74 n.º 6 (vigor 1900-01-01). First available mode in the
order a) permuta, b) lesson by a quadro teacher, c) enrichment activities (fallback). -/
def substMode (permutaPossible quadroTeacherAvailable : Bool) : SubstMode :=
  if permutaPossible then .permuta
  else if quadroTeacherAvailable then .aulaPorDocenteQuadro
  else .actividadesEnriquecimento

/-! ## Anexo arts. 34 and 35 — probation and entry into the career -/

/-- Source: DLR 6/2008/M [anexo] art. 34 n.º 2 (vigor 2012-08-30). Probation applies to a
fixed-term contract teacher only if placed from 1 September with a full timetable. -/
def probationAppliesToContract (placed : Date) (schoolYear : Nat) (fullTimetable : Bool) : Bool :=
  decide (placed = schoolYearStart schoolYear) && fullTimetable

/-- Probation outcome for a school year. -/
inductive ProbOutcome | suspended | repeatNextYear | entersCareer | notEntered
  deriving DecidableEq, Repr

/-- Source: DLR 6/2008/M [anexo] art. 34 n.os 8, 10, 11 (vigor 2012-08-30). Suspension when absences
treated as work or prolonged sickness exceed six weeks (42 days, consecutive or not); repetition next
year after other justified absences of 15 lesson days; entry with a mention ≥ Bom. -/
def probationOutcome (equiparadaOrSicknessDays otherJustifiedLessonDays : Nat) (m : Mencao) :
    ProbOutcome :=
  if equiparadaOrSicknessDays > 6 * 7 then .suspended
  else if otherJustifiedLessonDays ≥ 15 then .repeatNextYear
  else if m.atLeastBom then .entersCareer
  else .notEntered

theorem probation_cliffs :
    probationOutcome 42 0 .bom = .entersCareer ∧ probationOutcome 43 0 .bom = .suspended ∧
    probationOutcome 0 14 .bom = .entersCareer ∧ probationOutcome 0 15 .excelente = .repeatNextYear :=
  by decide

/-- Source: DLR 6/2008/M [anexo] art. 34 n.º 5 (vigor 2012-08-30). A probationer may not do
overtime unless needed to complete the weekly timetable, and may not accumulate other functions. -/
def probationerOvertimeAllowed (neededToCompleteTimetable : Bool) : Bool := neededToCompleteTimetable

/-- Source: DLR 6/2008/M [anexo] art. 35 n.os 1–3 (vigor 2012-08-30). Date of entry into the career
after probation ≥ Bom concluded in school year `y`: 1 September of the next school year; if probation
was extended (art. 34 n.os 8–10), the start of the school year in which it is concluded. -/
def entryDate (concludedSchoolYear : Nat) (extended : Bool) : Date :=
  if extended then schoolYearStart concludedSchoolYear else schoolYearStart (concludedSchoolYear + 1)

/-- Source: DLR 6/2008/M [anexo] art. 35 n.º 2 (vigor 2012-08-30). The school board promotes entry
no later than 20 days before probation ends. -/
def entryPromotedInTime (probationEnd promoted : Date) : Bool :=
  decide (promoted.toDays + 20 ≤ probationEnd.toDays)

/-- Source: DLR 6/2008/M [anexo] art. 35 n.º 4 (vigor 2012-08-30). Immediate entry: quadro post won
by competition, prior contract service at the same level and group, probation concluded ≥ Bom. -/
def immediateEntry (wonPost priorContractSameGroup : Bool) (m : Mencao) : Bool :=
  wonPost && priorContractSameGroup && m.atLeastBom

theorem extension_backdates (y : Nat) : entryDate y true < entryDate y false := by
  show Date.key _ < Date.key _; simp [entryDate, schoolYearStart, Date.key]

/-! ## Anexo arts. 40, 45, 53 — progression and evaluation -/

/-- Source: DLR 6/2008/M [anexo] art. 40 n.º 6 (vigor 2018-04-18). Service module in escalão `e`:
four years, except two in the 5.º escalão. -/
def moduleYears (e : Nat) : Nat := if e = 5 then 2 else 4

/-- Source: DLR 6/2008/M [anexo] art. 40 n.º 2 c) (vigor 2018-04-18). Training hours required in the
current escalão: 25 in the 5.º, 50 in the others. -/
def trainingHoursRequired (e : Nat) : Nat := if e = 5 then 25 else 50

/-- Academic degree relevant to art. 53. -/
inductive Grau | nenhum | mestre | doutor
  deriving DecidableEq, Repr

/-- Source: DLR 6/2008/M [anexo] art. 53 n.os 1–3 (vigor 2012-08-30). Reduction (years) of the time
needed for the next progression: master 1, doctorate 2, if every evaluation was ≥ Bom; also for
teachers lawfully dispensed from professionalisation (n.º 3). -/
def degreeReduction (g : Grau) (alwaysAtLeastBom : Bool) : Nat :=
  if alwaysAtLeastBom then (match g with | .nenhum => 0 | .mestre => 1 | .doutor => 2) else 0

/-- Source: DLR 6/2008/M [anexo] art. 40 n.º 7 (vigor 2018-04-18). Years needed in escalão `e`,
counting the extra period equal to each period rated below Bom, minus art. 53 reductions. -/
def yearsNeeded (e belowBomYears reduction : Nat) : Nat :=
  moduleYears e + belowBomYears - reduction

/-- Source: DLR 6/2008/M [anexo] art. 40 n.os 2–4 (vigor 2018-04-18). Right to progress from
escalão `e` to `e+1`: minimum time, last mention ≥ Bom, training hours, and a vacancy for the 5.º and
7.º escalões unless Excelente/Muito bom was obtained in the 4.º/6.º. -/
def mayProgress (e yearsServed belowBomYears reduction trainingHours : Nat) (last : Mencao)
    (vacancy : Bool) : Bool :=
  let vacancyNeeded := (e + 1 = 5 || e + 1 = 7) && !(last == .excelente || last == .muitoBom)
  decide (yearsServed ≥ yearsNeeded e belowBomYears reduction) && last.atLeastBom &&
  decide (trainingHours ≥ trainingHoursRequired e) && (!vacancyNeeded || vacancy)

/-- Source: DLR 6/2008/M [anexo] art. 40 n.º 9 (vigor 2018-04-18). Pay for the new escalão is due
from the first day of the month after the progression date (completion of time, or vacancy for the
5.º and 7.º escalões). -/
def payDueFrom (progression : Date) : Date :=
  if progression.m = 12 then ⟨progression.y + 1, 1, 1⟩ else ⟨progression.y, progression.m + 1, 1⟩

/-- Total career length without reductions or below-Bom periods: nine modules (escalões 1–9),
eight of 4 years and one of 2 = 34 years. -/
theorem career_length : ((List.range 9).map fun i => moduleYears (i + 1)).foldl (· + ·) 0 = 34 := by
  decide

/-- Art. 40 n.º 3 a) is revoked: progression to the 3.º escalão needs nothing beyond n.º 2. -/
theorem progress_to3_no_extra (y b r t : Nat) (m : Mencao) :
    mayProgress 2 y b r t m false = mayProgress 2 y b r t m true := by
  simp [mayProgress]

/-- With Muito bom in the 4.º escalão no vacancy is needed for the 5.º; with Bom it is. -/
theorem vacancy_exemption :
    mayProgress 4 4 0 0 50 .muitoBom false = true ∧ mayProgress 4 4 0 0 50 .bom false = false := by
  decide

theorem doctorate_erases_fifth_module : yearsNeeded 5 0 (degreeReduction .doutor true) = 0 := by
  decide

theorem payDueFrom_after (d : Date) (h : d.valid = true) : d < payDueFrom d := by
  unfold Date.valid at h
  simp only [Bool.and_eq_true, decide_eq_true_eq] at h
  have : Date.daysInMonth d.y d.m ≤ 31 := by
    unfold Date.daysInMonth; split <;> (try split) <;> omega
  show Date.key _ < Date.key _
  unfold payDueFrom; split <;> simp only [Date.key] <;> omega

/-- Source: DLR 6/2008/M [anexo] art. 45 n.os 2–3 (vigor 2012-08-30). A career teacher is evaluated
only after effective service of at least half the cycle, which equals the escalão module. -/
def careerEvaluable (daysServed cycleDays : Nat) : Bool :=
  decide (2 * daysServed ≥ cycleDays)

/-- Source: DLR 6/2008/M [anexo] art. 45 n.º 4 (vigor 2012-08-30). A fixed-term teacher is evaluated
at the end of the contract if effective service reached at least 180 days. -/
def contractEvaluable (daysServed : Nat) : Bool := decide (daysServed ≥ 180)

/-! ## Anexo arts. 57, 58, 79 — hourly pay and overtime -/

/-- Source: DLR 6/2008/M [anexo] art. 57 (vigor 1900-01-01). Normal hourly pay `(Rb×12)/(52×N)`
with N = 35 (art. 72 n.º 1), kept as an exact fraction (numerator, denominator). -/
def hourlyNormal (rb : Cents) : Int × Nat := (rb * 12, 52 * 35)

/-- Source: DLR 6/2008/M [anexo] art. 79 n.º 4 (vigor 1900-01-01). Base for the extra lesson hour:
the same formula with N = the lesson component of art. 73. -/
def hourlyLessonBase (rb : Cents) (lesson : Nat) : Int × Nat := (rb * 12, 52 * lesson)

/-- Source: DLR 6/2008/M [anexo] art. 58 n.º 1 (vigor 1900-01-01). Weekly diurnal overtime, as a
percentage of the hourly rate: first hour 125 %, each further hour 150 %. -/
def dayOvertimePct (hours : Nat) : Nat :=
  if hours = 0 then 0 else 125 + 150 * (hours - 1)

/-- Source: DLR 6/2008/M [anexo] art. 58 n.º 2 (vigor 1900-01-01). Night overtime hour, in
hundredths of a percent of the hourly rate: the diurnal extra hour × 1,25; `subsequent` selects
which diurnal hour value is meant (see header). -/
def nightHourBp (subsequent : Bool) : Nat := (if subsequent then 150 else 125) * 125

/-- Source: DLR 6/2008/M [anexo] art. 79 n.os 2, 3, 5 (vigor 1900-01-01). Overtime assignment is
lawful when ≤ 5 h/week (or an exceptional, reasoned case authorised by the director regional), the
teacher is not excused for atendível reasons, and, for student-workers, parents of disabled children
and art. 75 beneficiaries, only when needed to complete the timetable. -/
def overtimeLawful (hours : Nat) (exceptionalAuthorised excused protectedTeacher neededToComplete : Bool) :
    Bool :=
  (decide (hours ≤ 5) || exceptionalAuthorised) && !excused && (!protectedTeacher || neededToComplete)

theorem night_readings_differ : nightHourBp false = 15625 ∧ nightHourBp true = 18750 := by decide

/-- Under the 5-hour cap, weekly diurnal overtime pays at most 725 % of the hourly rate. -/
theorem overtime_week_max (h : Nat) (hc : h ≤ 5) : dayOvertimePct h ≤ 725 := by
  unfold dayOvertimePct; split <;> omega

/-- The extra-lesson base (art. 79 n.º 4) exceeds the normal hourly rate (art. 57) for any
positive pay and lesson component under 35 h: compared by cross-multiplication. -/
theorem lessonBase_gt_normalBase (rb : Cents) (lesson : Nat) (hrb : 0 < rb) (hl : lesson < 35)
    (hl0 : 0 < lesson) :
    (hourlyNormal rb).1 * ((hourlyLessonBase rb lesson).2 : Int) <
      (hourlyLessonBase rb lesson).1 * ((hourlyNormal rb).2 : Int) := by
  simp only [hourlyNormal, hourlyLessonBase]
  have h1 : ((52 * lesson : Nat) : Int) < ((52 * 35 : Nat) : Int) := Int.ofNat_lt.mpr (by omega)
  have h2 : (0 : Int) < rb * 12 := Int.mul_pos hrb (by decide)
  exact Int.mul_lt_mul_of_pos_left h1 h2

/-! ## Anexo art. 65 — requisição and destacamento -/

/-- Source: DLR 6/2008/M [anexo] art. 65 n.os 1–2 (vigor 1900-01-01). Mobility lasts one school year,
extendable (`extensions` further years); it may end at any time by service convenience or reasoned
request. Returns the last day, if not ended early. -/
def mobilityEnd (startSchoolYear extensions : Nat) (endedEarly : Option Date) : Date :=
  match endedEarly with
  | some d => d
  | none => schoolYearEnd (startSchoolYear + extensions)

/-- Source: DLR 6/2008/M [anexo] art. 65 n.º 2 (vigor 1900-01-01). Early end needs service
convenience or a reasoned request by the teacher. -/
def earlyEndAllowed (serviceConvenience reasonedRequest : Bool) : Bool :=
  serviceConvenience || reasonedRequest

/-! ## Anexo arts. 72, 73 — weekly hours -/

/-- Source: DLR 6/2008/M [anexo] art. 72 n.os 1–2 (vigor 1900-01-01). Weekly service of 35 h over
five working days. -/
def weeklyHoursOk (hours days : Nat) : Bool := hours == 35 && days == 5

/-- Source: DLR 6/2008/M [anexo] art. 73 n.os 1–2 (vigor 1900-01-01). Weekly lesson component:
25 h (pre-school, 1.º ciclo), 22 h (other levels, incl. special education). -/
def lessonComponent : Nivel → Nat
  | .preEscolarOu1Ciclo => 25
  | .outros => 22

/-- Art. 75 n.º 6: whatever the reduction, lesson plus non-lesson time stays 35 h. -/
theorem split_total (n : Nivel) (age s : Nat) :
    let p := weeklySplit (lessonComponent n) (art75Reduction n age s)
    p.1 + p.2 = 35 := by
  have : art75Reduction n age s ≤ 8 := by
    unfold art75Reduction; cases n <;> simp only <;> omega
  cases n <;> simp only [weeklySplit, lessonComponent] <;> omega

/-- Minimum lesson component after the maximum reduction: 18 h (pre-school/1.º ciclo) and 14 h. -/
theorem min_lesson_after_reduction :
    (weeklySplit (lessonComponent .preEscolarOu1Ciclo) (art75Reduction .preEscolarOu1Ciclo 60 25)).1 = 18 ∧
    (weeklySplit (lessonComponent .outros) (art75Reduction .outros 60 25)).1 = 14 := by decide

end Law.Acts.DLR_6_2008_M.P013
