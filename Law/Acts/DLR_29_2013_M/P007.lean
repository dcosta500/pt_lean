import Law.Common

/-!
# DLR 29/2013/M (Madeira forest guard career): coordination posts, recruitment, working time, supplements

## Articles formalized
8 (mestre florestal coordenador and coordenador geral: pay levels, three-year commissions, renewal, eligibility,
90-day cap on gestão corrente, pay option capped by the President's base salary), 8-B (substitution: 60-day trigger,
90-day end after vacancy, 45-day cap after the jury's proposal), 8-C (cessation grounds, prior hearing, 60-day notice
and 30-day tacit approval), 9 (admission to guarda florestal: 12.º ano, age by calendar year, driving licence;
tie-break order; one-year probation passed with 12/20), 9-A (course of at least six months during probation),
9-B (three-year retention or restitution, exceptions), 10 and 10-A (four years with Adequado; placement on the initial
position or the next level up; no probation), 13 (every day a working day; monthly roster posted a week ahead with one
Saturday-Sunday rest; one week's notice of changes), 13-A (exemption of the coordenador geral without supplement),
27 (daily hardship supplement by zone; alpinism supplement, not cumulable on the same day), 27-A (risk supplement
350 € a month, 12 times a year; the three absences that keep it).

## Modelling choices and readings
* Days are `Nat` day numbers (e.g. `Law.Date.toDays`); calendar dates are `Law.Date`. Performance evaluations enter only
  as a `Bool` "not lower than Adequado", because the text names no other mention.
* Art. 8 n.º 6 "licenciatura concluída ... há pelo menos quatro anos": completion date on or before the same day four years
  before the publication of the aviso (anniversary reading; 29 February is not special-cased).
* Art. 9 n.º 1 "idade igual ou inferior a 28 anos, completados no ano de publicação": the age reached in the calendar year of
  publication, i.e. `pubYear ≤ birthYear + 28`. `art9_age_by_calendar_year` shows a candidate who is 28 on the day of the
  aviso but turns 29 later that year is excluded. Note only: this is what the words say.
* Art. 9 n.º 7 and art. 9-A n.º 1: probation succeeds with a final score ≥ 12 (scale 0..20) and, because 9-A n.º 1 makes the
  course "obrigatória ... e aproveitamento", the course must also be passed.
* Art. 10 n.º 2 / 10-A n.º 2: the category's levels are a parameter (ascending list); placement is the first level strictly
  above the current one, which is the initial level whenever the current level is below it (`placement_initial`).
* Art. 27 n.º 2 "não acumulável diariamente": on a day with both, one is paid; we pay the higher, and `alpinism_dominates`
  shows it is always the alpinism one, so the choice of reading does not matter.
* Art. 27 n.º 1 names only "os trabalhadores da carreira especial"; n.º 2 and 27-A add "os mestres florestais coordenadores".
  Whether a coordinator (a commission held by a mestre florestal principal, art. 8 n.os 2-3) still counts under n.º 1 is a
  `Bool` input `coordinatorInCareer`.
* Art. 27-A n.º 2: the risk supplement is kept for a period only if every absence in it is one of the three listed kinds;
  proration for a partial month is not stated and is left out.

## Notes (not findings)
* Art. 9: the DB text of n.º 3 c) runs on into a copy of n.º 4; n.º 4 then appears again. DB artefact.
* Art. 9 n.os 4 and 5 both state the one-year probation (redundant).
* Art. 8-B n.º 3: while a procedure is in course and the jury has not delivered its proposal, the substitution has no
  upper bound (`substitution_unbounded_before_jury`); the 45-day cap only runs from the jury's delivery. Not a finding: the
  bound depends on the procedure's own deadlines, which are in the portaria, not here.
* The coordenador geral (art. 8 n.º 4) is recruited from any public worker and is not named in art. 27 or 27-A.

## Findings
None.

## Left out
Art. 8 n.º 1 functions, n.º 5 a) to i) (list of duties); art. 8-B n.º 2 (form of designation); art. 8-C n.º 1 b) i)-iii)
(grounds are judgment: inputs); art. 9 n.º 2 (selection methods), n.º 6 (elements weighed by the jury); art. 9-A n.º 2
(continuous training, open-textured); art. 13 n.º 1 (weekly hours equal the general regime: a parameter); art. 13-A n.os 1,
3, 5 (reference to the LTFP, recovery rest by judgment); art. 27 n.º 4 (updating by another act).
-/

namespace Law.Acts.DLR_29_2013_M.P007

open Law

/-! ## Art. 8 -/

inductive Post where
  | mestreCoordenador
  | coordenadorGeral
  deriving DecidableEq, Repr

/-- Source: DLR 29/2013/M [decreto] art. 8 n.º 1 (vigor 2025-12-31). Level of the TRU paid to each coordination post (n.º 1: 23; n.º 4: 43). -/
def tableLevel : Post → Nat
  | .mestreCoordenador => 23
  | .coordenadorGeral => 43

/-- Source: DLR 29/2013/M [decreto] art. 8 n.º 2 (vigor 2025-12-31). Commission length in years (n.º 2 and n.º 4: three years). -/
def commissionYears : Post → Nat
  | _ => 3

/-- Source: DLR 29/2013/M [decreto] art. 8 n.º 7 (vigor 2025-12-31). Renewal (n.os 2 and 7) for an equal period: express will of the
regional minister before the end, following the proposal of the head of the body; n.º 8: written communication before the end. -/
def renewed (proposal ministerWillBeforeEnd writtenNoticeBeforeEnd : Bool) : Bool :=
  proposal && ministerWillBeforeEnd && writtenNoticeBeforeEnd

/-- Source: DLR 29/2013/M [decreto] art. 8 n.º 3 (vigor 2025-12-31). Eligibility for mestre florestal coordenador: a mestre florestal
principal whose last evaluation is not lower than Adequado (through a procedimento concursal). -/
def eligibleCoordinator (isMestrePrincipal lastEvalAtLeastAdequado viaConcurso : Bool) : Bool :=
  isMestrePrincipal && lastEvalAtLeastAdequado && viaConcurso

/-- Four years before a date (anniversary reading). -/
def fourYearsBefore (t : Date) : Date := ⟨t.y - 4, t.m, t.d⟩

/-- Source: DLR 29/2013/M [decreto] art. 8 n.º 6 (vigor 2025-12-31). Eligibility for coordenador geral: public worker with an indefinite
public employment bond, licenciatura completed at least four years before the publication of the aviso, last cycle not
lower than Adequado. -/
def eligibleGeneralCoordinator (indefiniteBond : Bool) (degree aviso : Date) (lastCycleAdequado : Bool) : Bool :=
  indefiniteBond && decide (degree ≤ fourYearsBefore aviso) && lastCycleAdequado

/-- Source: DLR 29/2013/M [decreto] art. 8 n.º 10 (vigor 2025-12-31). After non-renewal (n.º 9), gestão corrente may last at most 90 days. -/
def gestaoCorrenteLawful (days : Nat) : Bool := days ≤ 90

/-- Source: DLR 29/2013/M [decreto] art. 8 n.º 11 (vigor 2025-12-31). Base pay of the coordenador geral: the level-43 amount, or, if he opts,
the base pay of his origin category capped at the base salary of the President of the Regional Government. -/
def generalCoordinatorPay (level43 originBase presidentBase : Cents) (opts : Bool) : Cents :=
  if opts then min originBase presidentBase else level43

theorem option_capped (l o p : Cents) : generalCoordinatorPay l o p true ≤ p := by
  simp only [generalCoordinatorPay, if_pos]
  exact Int.min_le_right o p

/-! ## Art. 8-B -/

/-- Source: DLR 29/2013/M [decreto] art. 8-B n.º 1 (vigor 2022-10-01). Substitution allowed on absence or impediment expected to last more
than 60 days, or on vacancy. -/
def substitutionAllowed (absent : Bool) (expectedDays : Nat) (vacant : Bool) : Bool :=
  (absent && decide (expectedDays > 60)) || vacant

/-- Source: DLR 29/2013/M [decreto] art. 8-B n.º 3 (vigor 2022-10-01). After a vacancy, is the substitute still in office `t` days after it?
Until day 90; beyond, only if a procedure was in course, until the appointment and never more than 45 days after the jury
delivered its proposal (`jury` = day of delivery, if any). n.º 4: earlier ending at any time (`endedEarly`). -/
def substitutionActive (t : Nat) (procedureInCourse : Bool) (appointment : Option Nat) (jury : Option Nat)
    (endedEarly : Bool) : Bool :=
  !endedEarly &&
  (decide (t < 90) ||
    (procedureInCourse &&
      (match appointment with | some a => decide (t < a) | none => true) &&
      (match jury with | some j => decide (t ≤ j + 45) | none => true)))

theorem substitution_unbounded_before_jury (t : Nat) :
    substitutionActive t true none none false = true := by
  simp [substitutionActive]

theorem substitution_ends_at_90_without_procedure (t : Nat) (h : 90 ≤ t) (a j : Option Nat) (e : Bool) :
    substitutionActive t false a j e = false := by
  simp [substitutionActive]; omega

/-! ## Art. 8-C -/

inductive CessationGround where
  | termNonRenewal          -- a) n.º 9 of art. 8
  | reasonedDispatch        -- b) i)-iii)
  | disciplinarySanction    -- c)
  | request                 -- d)
  deriving DecidableEq, Repr

/-- Source: DLR 29/2013/M [decreto] art. 8-C n.º 2 (vigor 2022-10-01). Cessation by reasoned dispatch (n.º 1 b)) requires the prior hearing
of the holder; the other grounds of n.º 1 do not. `groundProven` is the judgment on the ground itself. -/
def cessationValid (g : CessationGround) (groundProven heard : Bool) : Bool :=
  match g with
  | .reasonedDispatch => groundProven && heard
  | _ => groundProven

/-- Source: DLR 29/2013/M [decreto] art. 8-C n.º 1 d) (vigor 2022-10-01). Request filed on day `r` for cessation on day `e`: at least 60 days'
notice. -/
def requestNoticeOk (r e : Nat) : Bool := r + 60 ≤ e

/-- Source: DLR 29/2013/M [decreto] art. 8-C n.º 1 d) (vigor 2022-10-01). Tacit approval: granted on day `t` if no refusal within 30 days of entry. -/
def requestGranted (r : Nat) (refusal : Option Nat) (t : Nat) : Bool :=
  match refusal with
  | some d => decide (d > r + 30) && decide (r + 30 ≤ t) && decide (t < d)
  | none => decide (r + 30 ≤ t)

/-- Tacit approval always arrives before the earliest cessation date allowed by the notice. -/
theorem tacit_before_notice_end (r e : Nat) (h : requestNoticeOk r e = true) :
    requestGranted r none (r + 30) = true ∧ r + 30 < e := by
  simp [requestNoticeOk, requestGranted] at *; omega

/-! ## Art. 9, 9-A, 9-B -/

/-- Source: DLR 29/2013/M [decreto] art. 9 n.º 1 (vigor 2022-10-01). Admission to the concurso for guarda florestal: 12.º ano or equivalent,
LTFP art. 17 requirements, age not above 28 reached in the year the aviso is published, driving licence. -/
def admissible (has12 ltfp17 licence : Bool) (birthYear pubYear : Nat) : Bool :=
  has12 && ltfp17 && licence && decide (pubYear ≤ birthYear + 28)

/-- Calendar-year reading: born 31 December 1997, aviso on 1 January 2026 (actual age 28), excluded. -/
theorem art9_age_by_calendar_year :
    admissible true true true 1997 2026 = false := by decide

structure TieKeys where
  ltfp66n1 : Bool
  forestCourse : Bool
  otherPreference : Bool

/-- Source: DLR 29/2013/M [decreto] art. 9 n.º 3 (vigor 2022-10-01). On equal final score, `a` ranks before `b`: a), then b), then c). -/
def tieBefore (a b : TieKeys) : Bool :=
  (a.ltfp66n1 && !b.ltfp66n1) ||
  (a.ltfp66n1 == b.ltfp66n1 && ((a.forestCourse && !b.forestCourse) ||
    (a.forestCourse == b.forestCourse && a.otherPreference && !b.otherPreference)))

theorem tieBefore_irreflexive (a : TieKeys) : tieBefore a a = false := by
  cases a with | mk x y z => cases x <;> cases y <;> cases z <;> decide

/-- Source: DLR 29/2013/M [decreto] art. 9 n.º 4 (vigor 2022-10-01). Approved candidates start at the first pay position with a one-year
(12-month) probation (also n.º 5). -/
def probationMonths : Nat := 12

/-- Source: DLR 29/2013/M [decreto] art. 9-A n.º 1 (vigor 2022-10-01). Minimum length of the training course, in months, inside probation. -/
def courseMinMonths : Nat := 6

/-- Source: DLR 29/2013/M [decreto] art. 9 n.º 7 (vigor 2022-10-01). Probation succeeds with a final score of at least 12 on 0..20, and the
course of art. 9-A n.º 1 passed. -/
def probationPassed (score : Nat) (courseMonths : Nat) (coursePassed : Bool) : Bool :=
  decide (score ≤ 20) && decide (12 ≤ score) && decide (courseMinMonths ≤ courseMonths) && coursePassed

/-- Source: DLR 29/2013/M [decreto] art. 9-B n.º 1 (vigor 2022-10-01). Restitution of the course expenses is owed by a guard who leaves
`months` after passing the course, if before three years (36 months), unless he ends the bond with just cause or, after an
unlawful dismissal, does not opt for reinstatement (n.º 3). n.º 2: paying releases him. -/
def owesRestitution (months : Nat) (justCause unlawfulDismissalNoReinstatement : Bool) : Bool :=
  decide (months < 36) && !justCause && !unlawfulDismissalNoReinstatement

/-! ## Art. 10, 10-A -/

/-- Source: DLR 29/2013/M [decreto] art. 10 n.º 1 (vigor 2022-10-01). Eligibility for promotion (also art. 10-A n.º 1): at least four years
of effective service in the current category, all evaluated not lower than Adequado. -/
def promotionEligible (yearsInCategory : Nat) (allAdequado : Bool) : Bool :=
  decide (4 ≤ yearsInCategory) && allAdequado

/-- Source: DLR 29/2013/M [decreto] art. 10 n.º 2 (vigor 2022-10-01). Placement on promotion (also art. 10-A n.º 2): the first level of the
new category strictly above the current level (the initial position if the current level is below it). No probation (n.º 3). -/
def placement (levels : List Nat) (current : Nat) : Option Nat :=
  levels.find? (fun l => decide (current < l))

/-- Promotion always raises the pay level. -/
theorem placement_raises (levels : List Nat) (c l : Nat) (h : placement levels c = some l) : c < l := by
  have := List.find?_some h
  simpa using this

/-- Source: DLR 29/2013/M [decreto] art. 10-A n.º 1 (vigor 2022-10-01). Eligibility for mestre florestal principal: a mestre florestal with
four years in the category, all evaluated not lower than Adequado (same rule as art. 10 n.º 1). -/
def principalEligible (isMestre : Bool) (yearsInCategory : Nat) (allAdequado : Bool) : Bool :=
  isMestre && promotionEligible yearsInCategory allAdequado

/-- Source: DLR 29/2013/M [decreto] art. 10-A n.º 2 (vigor 2022-10-01). Placement as mestre florestal principal: first level of that
category above the current level; no probation (n.º 3). -/
def principalPlacement (principalLevels : List Nat) (current : Nat) : Option Nat :=
  placement principalLevels current

theorem placement_initial (l0 : Nat) (rest : List Nat) (c : Nat) (h : c < l0) :
    placement (l0 :: rest) c = some l0 := by
  simp [placement, List.find?, h]

/-! ## Art. 13, 13-A -/

/-- Source: DLR 29/2013/M [decreto] art. 13 n.º 3 (vigor 1900-01-01). The monthly roster (rest days `rest`) is lawful if posted at least
7 days before the month starts and, at least once in the month, a Saturday and the following Sunday are both rest days.
(n.º 2: every day, weekends and holidays included, is a normal working day.) -/
def rosterLawful (posted monthStart : Date) (rest : List Date) : Bool :=
  decide (posted.toDays + 7 ≤ monthStart.toDays) &&
  rest.any (fun d => decide (d.weekday = 5) && rest.any (fun e => decide (e.toDays = d.toDays + 1)))

/-- Source: DLR 29/2013/M [decreto] art. 13 n.º 4 (vigor 1900-01-01). A change to the roster: at least one week's notice, unless that is
manifestly impossible. -/
def rosterChangeLawful (noticeDays : Nat) (impossible : Bool) : Bool :=
  decide (7 ≤ noticeDays) || impossible

example : rosterLawful ⟨2026, 11, 20⟩ ⟨2026, 12, 1⟩ [⟨2026, 12, 12⟩, ⟨2026, 12, 13⟩] = true := by decide

inductive Role where
  | careerCategory      -- guarda, mestre, mestre principal (arts. 6, 7, 7-A)
  | mestreCoordenador
  | coordenadorGeral
  deriving DecidableEq, Repr

/-- Source: DLR 29/2013/M [decreto] art. 13-A n.º 2 (vigor 1900-01-01). The coordenador geral has exemption of working hours (no maximum
normal periods); n.º 4: no supplement is due for it (`exemptionSupplement`). -/
def hasHoursExemption : Role → Bool
  | .coordenadorGeral => true
  | _ => false

/-- Source: DLR 29/2013/M [decreto] art. 13-A n.º 4 (vigor 1900-01-01). No remuneration supplement for the exemption. -/
def exemptionSupplement (_ : Role) : Cents := 0

/-! ## Art. 27, 27-A -/

inductive Zone where
  | i | ii | iii
  deriving DecidableEq, Repr

/-- Source: DLR 29/2013/M [decreto] art. 27 n.º 1 (vigor 1900-01-01). Daily hardship supplement per zone: 9,98 €, 7,48 €, 4,99 €. -/
def zoneDaily : Zone → Cents
  | .i => 998
  | .ii => 748
  | .iii => 499

/-- Source: DLR 29/2013/M [decreto] art. 27 n.º 2 (vigor 1900-01-01). Daily supplement for work with rope alpinism techniques: 35,00 €. -/
def alpinismDaily : Cents := 3500

/-- Source: DLR 29/2013/M [decreto] art. 27 n.º 1 (vigor 1900-01-01). Hardship supplement for one day: zone supplement (career members;
coordinators only if `coordinatorInCareer`) and alpinism supplement (career members and coordinators, n.º 2), not cumulable
on the same day: the higher is paid. -/
def dailyHardship (coordinatorInCareer : Bool) (r : Role) (zone : Option Zone) (alpinism : Bool) : Cents :=
  let zoneOk := r == .careerCategory || (r == .mestreCoordenador && coordinatorInCareer)
  let alpOk := r == .careerCategory || r == .mestreCoordenador
  let z : Cents := match zone with | some z => if zoneOk then zoneDaily z else 0 | none => 0
  let a : Cents := if alpOk && alpinism then alpinismDaily else 0
  max z a

theorem alpinism_dominates (z : Zone) : zoneDaily z < alpinismDaily := by
  cases z <;> decide

/-- On an alpinism day the zone supplement never adds anything. -/
theorem alpinism_day_pays_alpinism (c : Bool) (zone : Option Zone) :
    dailyHardship c .careerCategory zone true = alpinismDaily := by
  cases zone with
  | none => cases c <;> decide
  | some z => cases z <;> cases c <;> decide

theorem general_coordinator_no_hardship (c : Bool) (zone : Option Zone) (a : Bool) :
    dailyHardship c .coordenadorGeral zone a = 0 := by
  cases zone with
  | none => cases a <;> cases c <;> decide
  | some z => cases z <;> cases a <;> cases c <;> decide

/-- Source: DLR 29/2013/M [decreto] art. 27-A n.º 1 (vigor 2025-12-31). Risk supplement: 350,00 € a month, paid 12 times a year, to career
members and mestres florestais coordenadores. -/
def riskMonthly : Cents := 35000

inductive Absence where
  | ferias
  | serviceAccidentOrOccupationalDisease
  | prophylacticIsolation
  | other
  deriving DecidableEq, Repr

/-- Source: DLR 29/2013/M [decreto] art. 27-A n.º 2 (vigor 2025-12-31). Absences that keep the risk supplement: holidays, service accident or
occupational disease, prophylactic isolation. -/
def keepsRisk : Absence → Bool
  | .other => false
  | _ => true

/-- Source: DLR 29/2013/M [decreto] art. 27-A n.º 1 (vigor 2025-12-31). Risk supplement for a month with the given absences. -/
def riskForMonth (r : Role) (absences : List Absence) : Cents :=
  if (r == .careerCategory || r == .mestreCoordenador) && absences.all keepsRisk then riskMonthly else 0

/-- Twelve payments: at most 4 200 € a year. -/
theorem risk_annual_max (r : Role) (ms : List (List Absence)) (h : ms.length = 12) :
    (ms.map (riskForMonth r)).foldl (· + ·) 0 ≤ 420000 := by
  have hb : ∀ a, riskForMonth r a ≤ 35000 ∧ 0 ≤ riskForMonth r a := by
    intro a; unfold riskForMonth riskMonthly; split <;> constructor <;> decide
  have key : ∀ (l : List (List Absence)) (acc : Int),
      (l.map (riskForMonth r)).foldl (· + ·) acc ≤ acc + 35000 * l.length := by
    intro l
    induction l with
    | nil => intro acc; simp
    | cons x xs ih =>
      intro acc
      simp only [List.map_cons, List.foldl_cons, List.length_cons]
      have := ih (acc + riskForMonth r x)
      have := (hb x).1
      simp only [Cents] at *
      omega
  have := key ms 0
  rw [h] at this
  simpa using this

end Law.Acts.DLR_29_2013_M.P007
