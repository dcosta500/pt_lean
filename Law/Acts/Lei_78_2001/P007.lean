import Law.Common
import Law.Idades.Ages

/-!
# Lei 78/2001 (Julgados de Paz), batch 007: judges, mediators, procedure, Conselho

## Formalized (text read from `data/dre.sqlite3`)
* art. 23 — cumulative requirements to be a juiz de paz (a)–f)), age "superior a 30 anos".
* art. 25 — five-year term, appointment and discipline by the Conselho, reasoned renewal at term end.
* art. 31 — requirements for mediators (a)–f); g) revoked), age "mais de 25 anos".
* art. 34 — mediators hired as service providers for renewable two-year periods.
* art. 39 — litisconsórcio / coligação only at filing, except regularising a necessary litisconsórcio
  within 10 days after the decision on illegitimacy.
* art. 47 — contestação (written or oral) within 10 days of citação, not extendable.
* art. 48 — reconvenção admissible only for compensação / benfeitorias-despesas; value rule of n.º 2;
  reply within 10 days of notification of the contestação.
* art. 54 — non-appearance at (pre-)mediation: 3-day justification window, new date within 3 days,
  repeated absence -> trial within 10 days.
* art. 56 — agreement homologated with value of sentença; otherwise trial within 10 days of notification.
* art. 57 — at most one adjournment; an agreed adjournment of at most 10 days.
* art. 58 — effects of absence at trial (desistência / confissão), new date within 5 days, repeated absence.
* art. 65 — the parts of the Conselho dos Julgados de Paz that are decidable: membership count (n.º 2)
  and the annual report deadline (30 April of the following year, n.º 6). Its list of powers (n.º 3–5)
  is competence only and is recorded as such in the header, not modelled.

## Modelling choices
* Deadlines are day numbers (`Nat`) with plain addition of the stated number of days; the calendar
  rules of the subsidiary procedural law (art. 63) are not modelled.
* Ages use `Law.Idades.Ages.Age` and are parametric in the reading of "superior a / mais de N anos"
  (`completed`, `olderR2`, `olderR3`).
* Judgment-laden facts (full civil rights, conviction for crime doloso, Conselho's discretion,
  "conveniência de serviço", …) are `Bool` inputs.
* "limite da alçada do julgado de paz" (art. 48 n.º 2) is a parameter: the batch text does not define
  it. (Art. 8, read from the DB, sets the competence ceiling at 15 000 €; whether that is the "alçada"
  meant here is a reading, so we only offer `art8CompetenceCeiling` as one instance.)

## Theorems
* `judge_age_implies_mediator_age`: under any of the three readings, a judge-age person meets the
  mediator age requirement.
* `reconv_value_ok_iff`: art. 48 n.º 2 makes the combined value irrelevant: a reconvenção passes the
  value test exactly when its own value does not exceed the alçada.
* `reconv_subject_needed`: the value rule of n.º 2 never rescues a reconvenção outside the n.º 1 cases.
* `meds54_max_delay`, `art58_repeat_absence_comination`: bounded paths through arts. 54 and 58.
* `art57_one_agreed_adjournment_bound`.

## Notes (not findings)
* Art. 47 n.º 1: the 10-day phrase follows "reduzida a escrito pelo funcionário", but read with n.º 2
  ("prazo para apresentar a contestação") it is the period for the contestação; modelled that way.
* Art. 58 n.º 2 requires the demandado also to have filed no "contestação escrita"; an oral contestação
  is itself reduced to writing (art. 47 n.º 1), so we treat any contestação filed as blocking confissão.
* Art. 65 n.º 6 text in the DB ends with a stray «»» from the amending act: DB artefact.

## Findings
None.
-/

namespace Law.Acts.Lei_78_2001.P007

open Law.Idades.Ages

/-! ## Art. 23 — juiz de paz -/

structure JudgeCandidate where
  portuguese : Bool
  lawDegree : Bool          -- licenciatura em Direito
  age : Age
  fullCivilPoliticalRights : Bool
  convictedOrIndictedDoloso : Bool
  otherActivityCeased : Bool  -- ceased, or will cease immediately before taking office

/-- Source: Lei 78/2001 [corpo] art. 23 (vigor 1900-01-01). Cumulative requirements a)–f) to be juiz de
paz; `older` is the reading of "idade superior a 30 anos". -/
def judgeEligible (older : Nat → Age → Prop) (c : JudgeCandidate) : Prop :=
  c.portuguese = true ∧ c.lawDegree = true ∧ older 30 c.age ∧ c.fullCivilPoliticalRights = true ∧
  c.convictedOrIndictedDoloso = false ∧ c.otherActivityCeased = true

/-! ## Art. 31 — mediators -/

structure MediatorCandidate where
  age : Age
  fullCivilPoliticalRights : Bool
  degree : Bool             -- any licenciatura
  certifiedCourse : Bool    -- course by an entity certified by the Ministério da Justiça (Lei 29/2013)
  convictedOrIndictedDoloso : Bool
  portugueseLanguage : Bool

/-- Source: Lei 78/2001 [corpo] art. 31 (vigor 2013-09-01). Requirements a)–f) (g) revoked) for a
mediator to collaborate with the julgados de paz, subject to art. 32 (EU recognition). -/
def mediatorEligible (older : Nat → Age → Prop) (m : MediatorCandidate) : Prop :=
  older 25 m.age ∧ m.fullCivilPoliticalRights = true ∧ m.degree = true ∧ m.certifiedCourse = true ∧
  m.convictedOrIndictedDoloso = false ∧ m.portugueseLanguage = true

/-- Under each reading, the judges' age floor (30) implies the mediators' (25). -/
theorem judge_age_implies_mediator_age (a : Age) :
    (completed 30 a → completed 25 a) ∧ (olderR2 30 a → olderR2 25 a) ∧
    (olderR3 30 a → olderR3 25 a) := by
  unfold completed olderR2 olderR3; refine ⟨?_, ?_, ?_⟩ <;> intro h <;> omega

/-! ## Arts. 25 and 34 — terms -/

/-- Source: Lei 78/2001 [corpo] art. 25 n.º 1 (vigor 2013-09-01). Juízes de paz are appointed for five years. -/
def judgeTermYears : Nat := 5

/-- Inputs the Conselho must weigh for renewal (art. 25 n.º 3). -/
structure RenewalFactors where
  judgeWishesRenewal : Bool
  serviceConvenience : Bool
  meritFavourable : Bool
  caseloadFavourable : Bool
  overallServiceFavourable : Bool
  reasonedDeliberation : Bool   -- "de forma fundamentada"
  conselhoDecides : Bool         -- discretionary "pode deliberar"

/-- Source: Lei 78/2001 [corpo] art. 25 n.º 2–3 (vigor 2013-09-01). At the end of the five-year term the
Conselho dos Julgados de Paz (which appoints) may renew by reasoned deliberation; the listed factors are
weighed, not individually decisive, so only a reasoned deliberation in favour renews. -/
def judgeRenewed (f : RenewalFactors) : Bool := f.reasonedDeliberation && f.conselhoDecides

/-- End year of the `k`-th term (k = 0 is the first) of a judge appointed in year `y` (art. 25 n.º 1, 3:
each renewal is again for the period of n.º 1). -/
def judgeTermEnd (y k : Nat) : Nat := y + judgeTermYears * (k + 1)

/-- Source: Lei 78/2001 [corpo] art. 34 (vigor 2013-09-01). Mediators are hired as service providers for
two-year periods, renewable. -/
def mediatorContractYears : Nat := 2

def mediatorContractEnd (y k : Nat) : Nat := y + mediatorContractYears * (k + 1)

/-! ## Art. 39 — litisconsórcio and coligação -/

inductive JoinderMoment | atFiling | later
  deriving DecidableEq

/-- Source: Lei 78/2001 [corpo] art. 39 (vigor 2013-09-01). Joinder of parties only at filing, except to
regularise a necessary litisconsórcio within 10 days after the decision finding a party illegitimate
(`day` and `decisionDay` are day numbers). -/
def joinderAdmissible (m : JoinderMoment) (regularisesNecessary : Bool) (decisionDay day : Nat) : Bool :=
  match m with
  | .atFiling => true
  | .later => regularisesNecessary && decisionDay ≤ day && day ≤ decisionDay + 10

/-! ## Arts. 47 and 48 — contestação and reconvenção -/

/-- Source: Lei 78/2001 [corpo] art. 47 n.º 1–2 (vigor 1900-01-01). The contestação (written, or oral and
reduced to writing) is filed within 10 days of citação; no extension is possible (n.º 2), so a request
for extension is ignored. -/
def contestacaoInTime (citationDay day : Nat) (_extensionRequested : Bool) : Bool :=
  citationDay ≤ day && day ≤ citationDay + 10

inductive ReconvGround | compensacao | benfeitoriasDespesas | other
  deriving DecidableEq

/-- Source: Lei 78/2001 [corpo] art. 48 n.º 1 (vigor 2013-09-01). Reconvenção only to obtain compensação,
or to enforce a right to benfeitorias or expenses on the thing whose delivery is claimed. -/
def reconvGroundOk (g : ReconvGround) (deliveryOfThingClaimed : Bool) : Bool :=
  match g with
  | .compensacao => true
  | .benfeitoriasDespesas => deliveryOfThingClaimed
  | .other => false

/-- Source: Lei 78/2001 [corpo] art. 48 n.º 2 (vigor 2013-09-01). Value test: if claim + reconvenção
exceed the alçada, the reconvenção is still admissible as long as its own value does not exceed it. -/
def reconvValueOk (alcada claim reconv : Cents) : Bool :=
  if claim + reconv > alcada then reconv ≤ alcada else true

def reconvAdmissible (alcada claim reconv : Cents) (g : ReconvGround) (delivery : Bool) : Bool :=
  reconvGroundOk g delivery && reconvValueOk alcada claim reconv

/-- Source: Lei 78/2001 [corpo] art. 8 (vigor 2013-09-01). Competence ceiling of the julgados de paz,
15 000 €, offered only as one possible instance of the "alçada" of art. 48 n.º 2. -/
def art8CompetenceCeiling : Cents := 1500000

/-- With non-negative claim value, n.º 2 reduces the value test to the reconvenção's own value. -/
theorem reconv_value_ok_iff (alcada claim reconv : Cents) (hc : 0 ≤ claim) :
    reconvValueOk alcada claim reconv = true ↔ reconv ≤ alcada := by
  unfold reconvValueOk
  by_cases h : claim + reconv > alcada
  · simp only [h, if_true, decide_eq_true_eq]
  · simp only [h, if_false]; constructor
    · intro _; unfold Cents at *; omega
    · intro _; trivial

/-- The value rule never rescues a reconvenção outside the n.º 1 grounds. -/
theorem reconv_subject_needed (alcada claim reconv : Cents) (d : Bool) :
    reconvAdmissible alcada claim reconv .other d = false := by
  simp [reconvAdmissible, reconvGroundOk]

/-- Source: Lei 78/2001 [corpo] art. 48 n.º 3 (vigor 2013-09-01). If there is a reconvenção, the
demandante may reply within 10 days of notification of the contestação. -/
def reconvReplyInTime (hasReconv : Bool) (notifDay day : Nat) : Bool :=
  hasReconv && notifDay ≤ day && day ≤ notifDay + 10

/-! ## Art. 54 — absence at pre-mediation / mediation -/

inductive Phase | mediationRescheduled (lastDay : Nat) | trial (hearingBy : Option Nat)
  deriving DecidableEq

/-- Source: Lei 78/2001 [corpo] art. 54 n.º 1–3 (vigor 2013-09-01). After an absence on day `absDay`:
no justification within 3 days -> trial (n.º 1); justification on day `j` -> new non-adjournable date
within the following 3 days (n.º 2); a repeated absence -> trial, hearing within the next 10 days of
the notification `notif` (n.º 3). -/
def art54 (absDay : Nat) (justifiedOn : Option Nat) (repeated : Bool) (notif : Nat) : Phase :=
  if repeated then .trial (some (notif + 10))
  else match justifiedOn with
    | some j => if j ≤ absDay + 3 then .mediationRescheduled (j + 3) else .trial none
    | none => .trial none

/-- A first justified absence pushes mediation back at most 6 days after the absence. -/
theorem meds54_max_delay (absDay j notif : Nat) :
    ∀ d, art54 absDay (some j) false notif = .mediationRescheduled d → d ≤ absDay + 6 := by
  intro d h
  unfold art54 at h
  by_cases hj : j ≤ absDay + 3
  · simp [hj] at h; omega
  · simp [hj] at h

/-! ## Art. 56 — agreement -/

inductive MedOutcome | agreement | partialOrNone
  deriving DecidableEq

/-- Source: Lei 78/2001 [corpo] art. 56 n.º 1–4 (vigor 1900-01-01). A full agreement is reduced to
writing, signed and homologated (value of sentença): `none`. Otherwise the judge is informed and the
trial is set within 10 days of the parties' notification: `some lastDay`. -/
def art56TrialBy (o : MedOutcome) (notifDay : Nat) : Option Nat :=
  match o with
  | .agreement => none
  | .partialOrNone => some (notifDay + 10)

/-! ## Art. 57 — adjournments -/

/-- Source: Lei 78/2001 [corpo] art. 57 n.º 2–3 (vigor 2013-09-01). An adjournment is admissible only if
none has yet occurred (even by agreement); an agreed adjournment may not exceed 10 days. -/
def adjournmentAdmissible (priorAdjournments : Nat) (byAgreement : Bool) (days : Nat) : Bool :=
  priorAdjournments == 0 && (!byAgreement || days ≤ 10)

theorem art57_one_agreed_adjournment_bound (p d : Nat) :
    adjournmentAdmissible p true d = true → p = 0 ∧ d ≤ 10 := by
  simp [adjournmentAdmissible]

/-! ## Art. 58 — absences at trial -/

inductive Party | demandante | demandado
  deriving DecidableEq

inductive TrialEffect | desistencia | confissao | newDate (lastDay : Nat) | noEffect
  deriving DecidableEq

/-- Source: Lei 78/2001 [corpo] art. 58 n.º 1–4 (vigor 2013-09-01). Absence of `p` on day `absDay`:
demandante absent without justification within 3 days -> desistência do pedido (n.º 1); demandado
personally cited, absent, without contestação and without justification -> facts confessed (n.º 2);
justification on day `j` -> new non-adjournable date within 5 days (n.º 3); repeated absence -> the
cominações apply (n.º 4). -/
def art58 (p : Party) (absDay : Nat) (justifiedOn : Option Nat) (repeated : Bool)
    (personallyCited contestou : Bool) : TrialEffect :=
  let comination : TrialEffect :=
    match p with
    | .demandante => .desistencia
    | .demandado => if personallyCited && !contestou then .confissao else .noEffect
  if repeated then comination
  else match justifiedOn with
    | some j => if j ≤ absDay + 3 then .newDate (j + 5) else comination
    | none => comination

/-- Under n.º 4 a repeated absence of the demandante is always a desistência, justified or not. -/
theorem art58_repeat_absence_comination (absDay : Nat) (j : Option Nat) (pc c : Bool) :
    art58 .demandante absDay j true pc c = .desistencia := rfl

/-- A demandado who contested is never deemed to confess, even if absent. -/
theorem art58_contest_blocks_confissao (absDay : Nat) (j : Option Nat) (r pc : Bool) :
    art58 .demandado absDay j r pc true ≠ .confissao := by
  unfold art58
  cases r <;> cases j <;> simp
  split <;> simp

/-! ## Art. 65 — Conselho dos Julgados de Paz -/

/-- Source: Lei 78/2001 [corpo] art. 65 n.º 2 (vigor 2013-09-01). Members: the president designated by
the PAR, one per parliamentary group represented in the constitutional affairs committee, and one each
from the Ministério da Justiça, CSM, ANMP and the juízes de paz. -/
def conselhoMembers (groupsInCommittee : Nat) : Nat := 1 + groupsInCommittee + 4

/-- Source: Lei 78/2001 [corpo] art. 65 n.º 6 (vigor 2013-09-01). The annual evaluation report on year
`y` is due to the Assembleia da República by 30 April of year `y + 1`. -/
def annualReportDue (y : Nat) : Date := ⟨y + 1, 4, 30⟩

def annualReportInTime (y : Nat) (filed : Date) : Bool := decide (filed ≤ annualReportDue y)

/-- The council always has a parliamentary-group-independent core of 5 members. -/
theorem conselho_min_members (g : Nat) : 5 ≤ conselhoMembers g := by
  unfold conselhoMembers; omega

end Law.Acts.Lei_78_2001.P007
