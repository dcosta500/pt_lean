import Law.Common
import Law.Prazos.Counting

/-!
# DLR 24/1989/M (Madeira): Estatuto dos serviços da Assembleia Legislativa, selected articles

## Articles formalized
* 20 (Conselho de Administração): casting vote of the presiding secretário-geral, who may chair, extraordinary
  convocation (24 hours, agenda), quorum, minutes, remuneration of outside members (50 %) and per-meeting fee (1/15).
* 44 (estágio probatório): 18 months, dispensation (all but the first 6 months), end date plus absences.
* 45: final grade on a 0-20 scale, success from 15.
* 46, 47, 48: parliamentary careers (number of positions per category, access, candidacy conditions,
  encarregado operacional: five-year commission, pay).
* 49: special work regime, supplementary pay `((35% Rb) x 14)/12`, no cumulation with overtime or night work.
* 52: exclusivity and the exceptions for accumulation of public functions.
* 53: recruitment of intermediate directors (6 or 4 years, licenciatura, jury).
* 54: provision of directors (3-year commission, one-year first provision, concurso 120 days before the end).
* 62: former deputies (four years of mandate, two thirds recognition of associations).
* 63: draft budget deadline (31 October), plenary vote 15 days before the Region budget, publication.
* 75: transition of careers and the single competitive procedure.

## Modelling choices and readings
* Judgment facts ("manifesto interesse público", "que possam afetar a isenção", "reconhecida competência") are
  `Bool` inputs. Money in integer cents; rounding is not stated by the statute, so divisions floor.
* 20 n.º 1-2: whether the substitute chair (n.º 2) also has the casting vote is not said. `chairVotesCasting`
  carries both readings; `substitute_reading_differs` shows they differ exactly on ties.
* 20 n.º 5 and 7: n.º 7 also covers "os que estejam na situação do n.º 5", who already receive 50 % of the
  salary. Whether the per-meeting fee is paid on top is not said: `monthlyTotal` has a `cumulative` flag.
* 45 n.º 4: the scale is read as allowing fractions; grades are in hundredths of a value (15 = 1500).
* 47 n.º 4 and 48 n.º 3: "obtido avaliação positiva ... nos 10 anos anteriores" is read in two ways: at least one
  positive evaluation in the window (A) or all evaluations in the window positive and at least one (B);
  `readingB_implies_readingA`.
* 48 n.º 4: "posição remuneratória da categoria imediatamente superior àquela em que se encontra" is read as the
  first encarregado position whose pay exceeds the pay of the assistant's current position; applies only if
  "mais favorável" (a `Bool`).
* 52: whether n.º 1 forbids every other activity (strict "exclusividade") or only those that may affect
  impartiality is a flag (`strict`).
* 53 n.º 3: whether non-graduates of the TAP career are also freed from the experience requirement is a flag.
* 53 n.º 2: the text of the jury clause is truncated/garbled in the DB ("deverá compreender pelo meno ..."); read as
  one member designated by the Direção Regional or an individual of recognized competence.
* 62 n.º 3: "maioria de dois terços do Plenário" over all members (A) or over those present (B): `base` parameter;
  `present_reading_weaker`.
* 63: the date of presentation of the Region budget comes from another act and is a parameter;
  `calendar_squeeze` shows the draft deadline and vote deadline cross if presentation is before 15 November.

## Findings
None.

## Left out
Organisational and internal-procedure provisions inside the articles: who designates the orientador (45 n.º 1-3),
the content of the special work regime (49 n.º 2, 6, 7), the general-law remission in 53 n.º 4, the remission to the
Estatuto do Pessoal Dirigente (54 n.º 2), and the tabular annex.
-/

namespace Law.Acts.DLR_24_1989_M.P001

open Law

/-! ## Article 20 -/

/-- Outcome of a vote in the Conselho de Administração. -/
inductive Outcome | approved | rejected | tie
  deriving DecidableEq, Repr

/-- Source: DLR 24/1989/M [decreto] art. 20 n.º 1 e 2 (vigor 2020-02-01). Vote count with the chair's casting vote:
on a tie the chair's vote decides if the chair has a casting vote; `chairVotesCasting` says whether the person
presiding has one and `chairFor` how the chair voted. -/
def voteOutcome (favor contra : Nat) (chairVotesCasting chairFor : Bool) : Outcome :=
  if favor > contra then .approved
  else if favor < contra then .rejected
  else if chairVotesCasting then (if chairFor then .approved else .rejected)
  else .tie

/-- Source: DLR 24/1989/M [decreto] art. 20 n.º 1 e 2 (vigor 2020-02-01). Reading A of the casting vote: the
secretário-geral has it, and a substitute chair (n.º 2) does not. -/
def castingVoteOnlySG (substituteChairs : Bool) : Bool := !substituteChairs

/-- Source: DLR 24/1989/M [decreto] art. 20 n.º 1 e 2 (vigor 2020-02-01). Reading B: whoever presides has it. -/
def castingVoteWhoeverPresides (_substituteChairs : Bool) : Bool := true

/-- Source: DLR 24/1989/M [decreto] art. 20 n.º 3 (vigor 2020-02-01). Ordinary meeting duty: at least one
meeting in the month. -/
def ordinaryMeetingDuty (meetingsInMonth : Nat) : Bool := 1 ≤ meetingsInMonth

/-- Source: DLR 24/1989/M [decreto] art. 20 n.º 3 (vigor 2020-02-01). An extraordinary meeting is validly called
if the president calls it (on his own initiative or at the request of two members), with at least 24 hours'
notice and the agenda indicated. -/
def extraordinaryCallValid (calledByPresident : Bool) (ownInitiative : Bool) (requestingMembers : Nat)
    (noticeHours : Nat) (agendaIndicated : Bool) : Bool :=
  calledByPresident && (ownInitiative || 2 ≤ requestingMembers) && 24 ≤ noticeHours && agendaIndicated

/-- Source: DLR 24/1989/M [decreto] art. 20 n.º 4 (vigor 2020-02-01). Quorum: two members present, one of them
the secretário-geral or his substitute. -/
def quorum (membersPresent : Nat) (sgOrSubstitutePresent : Bool) : Bool :=
  2 ≤ membersPresent && sgOrSubstitutePresent

/-- Source: DLR 24/1989/M [decreto] art. 20 n.º 4 (vigor 2020-02-01). Deliberations are valid when the quorum is
met; the duty to record them in minutes is a separate duty, not a condition of validity, in this reading. -/
def deliberationValid (membersPresent : Nat) (sgOrSubstitutePresent : Bool) : Bool :=
  quorum membersPresent sgOrSubstitutePresent

/-- Source: DLR 24/1989/M [decreto] art. 20 n.º 4 (vigor 2020-02-01). Minutes must be drawn up for every
deliberation. -/
def minutesRequired (_deliberated : Bool) : Bool := true

/-- A member of the Conselho de Administração (art. 20 n.º 5 and 7). -/
structure Member where
  specificallyNamed : Bool
  outsideAssembly : Bool
  byInherence : Bool
  holdsOtherAssemblyPost : Bool
  deriving DecidableEq

/-- Source: DLR 24/1989/M [decreto] art. 20 n.º 5 (vigor 2020-02-01). The n.º 5 situation: specifically named
for this function and outside the Assembly. -/
def isN5 (m : Member) : Bool := m.specificallyNamed && m.outsideAssembly

/-- Source: DLR 24/1989/M [decreto] art. 20 n.º 5 (vigor 2020-02-01). Monthly remuneration of an n.º 5 member:
50 % of the secretário-geral's gross salary (cents, floor). -/
def n5Pay (sgGross : Int) : Int := sgGross * 50 / 100

/-- Source: DLR 24/1989/M [decreto] art. 20 n.º 5 (vigor 2020-02-01). Full-time work is possible for an n.º 5 member
only if the appointment order expressly says so. -/
def fullTimePossible (m : Member) (orderSaysFullTime : Bool) : Bool := isN5 m && orderSaysFullTime

/-- Source: DLR 24/1989/M [decreto] art. 20 n.º 6 (vigor 2020-02-01). The special work regime of art. 49 may be
applied to a full-time member by order of the Assembly's President on the secretário-geral's proposal. -/
def specialRegimeApplicable (fullTime orderOfPresident proposalOfSG : Bool) : Bool :=
  fullTime && orderOfPresident && proposalOfSG

/-- Source: DLR 24/1989/M [decreto] art. 20 n.º 7 (vigor 2020-02-01). Entitled to a per-meeting-day fee: members by
inherence, members who keep another Assembly post, and those in the n.º 5 situation. -/
def entitledToMeetingFee (m : Member) : Bool := m.byInherence || m.holdsOtherAssemblyPost || isN5 m

/-- Source: DLR 24/1989/M [decreto] art. 20 n.º 7 (vigor 2020-02-01). Fee per meeting day attended: 1/15 of the
secretário-geral's monthly gross salary (cents, floor). -/
def meetingFee (sgGross : Int) : Int := sgGross / 15

/-- Source: DLR 24/1989/M [decreto] art. 20 n.º 5 e 7 (vigor 2020-02-01). Monthly total of a member who attends
`days` meeting days; `cumulative` says whether an n.º 5 member gets the fee on top of the 50 %. -/
def monthlyTotal (m : Member) (cumulative : Bool) (sgGross : Int) (days : Nat) : Int :=
  let base := if isN5 m then n5Pay sgGross else 0
  let fee := if entitledToMeetingFee m && (cumulative || !isN5 m) then (days : Int) * meetingFee sgGross else 0
  base + fee

theorem substitute_reading_differs (favor contra : Nat) (chairFor : Bool) :
    voteOutcome favor contra (castingVoteOnlySG true) chairFor
      ≠ voteOutcome favor contra (castingVoteWhoeverPresides true) chairFor ↔ favor = contra := by
  unfold voteOutcome castingVoteOnlySG castingVoteWhoeverPresides
  by_cases h1 : favor > contra
  · have : ¬ favor < contra := by omega
    have : ¬ favor = contra := by omega
    simp [h1, *]
  · by_cases h2 : favor < contra
    · have : ¬ favor = contra := by omega
      simp [h1, h2, *]
    · have : favor = contra := by omega
      cases chairFor <;> simp [h1, h2, *]

/-- The fee is the exact 1/15 up to rounding (less than one cent). -/
theorem meetingFee_bounds (s : Int) (h : 0 ≤ s) : 15 * meetingFee s ≤ s ∧ s < 15 * meetingFee s + 15 := by
  unfold meetingFee; omega

/-- Whether the n.º 7 fee is cumulated with the n.º 5 pay changes the total of an n.º 5 member who attends at
least one day; for other members the two readings agree. -/
theorem cumulation_irrelevant_outside_n5 (m : Member) (sg : Int) (days : Nat) (h5 : isN5 m = false) :
    monthlyTotal m true sg days = monthlyTotal m false sg days := by
  unfold monthlyTotal; simp [h5]

theorem cumulation_differs : monthlyTotal ⟨true, true, false, false⟩ true 300000 2
    ≠ monthlyTotal ⟨true, true, false, false⟩ false 300000 2 := by decide

/-! ## Article 44 -/

/-- Source: DLR 24/1989/M [decreto] art. 44 n.º 3 (vigor 1900-01-01). Length of the período experimental in the
parliamentary careers: 18 months. -/
def probationMonths : Nat := 18

/-- Source: DLR 24/1989/M [decreto] art. 44 n.º 4 e 5 (vigor 1900-01-01). The secretário-geral may dispense the
probation (except the first 6 months) when the orientador proposes it, the person asks for it, they performed
for at least three years in the Assembly functions matching the career and category, with evaluation not below
"Bom" (`evalAtLeastBom`, proved by the services' heads, n.º 5). -/
def dispensationAvailable (proposedByOrientador requestedByPerson : Bool) (yearsEquivalentFunctions : Nat)
    (evalAtLeastBom provenByHeads : Bool) : Bool :=
  proposedByOrientador && requestedByPerson && 3 ≤ yearsEquivalentFunctions && evalAtLeastBom && provenByHeads

/-- Source: DLR 24/1989/M [decreto] art. 44 n.º 3 e 4 (vigor 1900-01-01). Months of probation actually served:
18 unless dispensation is both available and granted, then the first 6 months remain. -/
def probationServed (available granted : Bool) : Nat :=
  if available && granted then 6 else probationMonths

/-- Source: DLR 24/1989/M [decreto] art. 44 n.º 6 (vigor 1900-01-01). The period starts on the contractual date
and is extended by the days of absence, even justified, and leaves. -/
def probationEnd (start : Date) (served : Nat) (absenceDays leaveDays : Nat) : Date :=
  (Law.Prazos.addMonths start served).addDays (absenceDays + leaveDays)

theorem probation_bounds (a g : Bool) : 6 ≤ probationServed a g ∧ probationServed a g ≤ 18 := by
  unfold probationServed probationMonths; split <;> omega

theorem no_dispensation_without_three_years (p r : Bool) (y : Nat) (e h : Bool) (hy : y < 3) :
    dispensationAvailable p r y e h = false := by
  unfold dispensationAvailable
  have : ¬ 3 ≤ y := by omega
  simp [this]

example : probationEnd ⟨2024, 1, 15⟩ 18 0 0 = ⟨2025, 7, 15⟩ := by decide +kernel
example : probationEnd ⟨2024, 1, 15⟩ 18 5 3 = ⟨2025, 7, 23⟩ := by decide +kernel

/-! ## Article 45 -/

/-- Source: DLR 24/1989/M [decreto] art. 45 n.º 4 (vigor 1900-01-01). A final grade (hundredths of a value) is on
the scale 0 to 20; the period is concluded successfully with not less than 15 values. -/
def probationPassed (gradeHundredths : Nat) : Bool := gradeHundredths ≤ 2000 && 1500 ≤ gradeHundredths

/-- Source: DLR 24/1989/M [decreto] art. 45 n.º 4 (vigor 1900-01-01). A grade is valid if on the 0-20 scale. -/
def gradeValid (gradeHundredths : Nat) : Bool := gradeHundredths ≤ 2000

theorem pass_implies_valid (g : Nat) (h : probationPassed g = true) : gradeValid g = true := by
  unfold probationPassed gradeValid at *; simp_all

/-! ## Article 46 -/

/-- Categories of the consultor parlamentar career. -/
inductive CatConsultor | consultor | principal
  deriving DecidableEq

/-- Source: DLR 24/1989/M [decreto] art. 46 n.º 2 (vigor 1900-01-01). Pay positions: 10 for consultor
parlamentar, 4 for consultor parlamentar principal. -/
def consultorPositions : CatConsultor → Nat
  | .consultor => 10
  | .principal => 4

/-- Source: DLR 24/1989/M [decreto] art. 46 n.º 3 (vigor 1900-01-01). Access to principal is by concurso,
except the placement resulting from art. 59 n.º 1. -/
def consultorAccessRegular (viaConcurso placedByArt59n1 : Bool) : Bool := viaConcurso || placedByArt59n1

/-- Source: DLR 24/1989/M [decreto] art. 46 n.º 4 (vigor 1900-01-01). A consultor may apply to principal if on at
least the 4th position and meeting the legal requirements for a change of pay position. -/
def consultorMayApply (position : Nat) (meetsLegalRequirements : Bool) : Bool :=
  position ≤ consultorPositions .consultor && 4 ≤ position && meetsLegalRequirements

/-- Source: DLR 24/1989/M [decreto] art. 46 n.º 5 (vigor 1900-01-01). A consultor on the 10th position promoted to
principal is placed on the 2nd position; the article says nothing for other positions (`none`). -/
def consultorPlacementOnPromotion (position : Nat) : Option Nat :=
  if position = 10 then some 2 else none

theorem placement_valid (p q : Nat) (h : consultorPlacementOnPromotion p = some q) :
    1 ≤ q ∧ q ≤ consultorPositions .principal := by
  unfold consultorPlacementOnPromotion at h; unfold consultorPositions
  split at h
  · simp at h; subst h; simp [consultorPositions]
  · simp at h

/-! ## Article 47 -/

/-- Categories of the técnico de apoio parlamentar career. -/
inductive CatTecnico | tecnico | coordenador
  deriving DecidableEq

/-- Source: DLR 24/1989/M [decreto] art. 47 n.º 2 (vigor 1900-01-01). Pay positions: 9 and 4. -/
def tecnicoPositions : CatTecnico → Nat
  | .tecnico => 9
  | .coordenador => 4

/-- Source: DLR 24/1989/M [decreto] art. 47 n.º 3 (vigor 1900-01-01). Access to coordenador by concurso, except the
placement resulting from art. 59 n.º 3. -/
def tecnicoAccessRegular (viaConcurso placedByArt59n3 : Bool) : Bool := viaConcurso || placedByArt59n3

/-- Evaluations in the Assembly as (years ago, positive). -/
abbrev Evals := List (Nat × Bool)

/-- Source: DLR 24/1989/M [decreto] art. 47 n.º 4 (vigor 1900-01-01). Reading A: at least one positive evaluation in
the last `window` years. -/
def positiveReadingA (window : Nat) (es : Evals) : Bool := es.any fun e => e.1 ≤ window && e.2

/-- Source: DLR 24/1989/M [decreto] art. 47 n.º 4 (vigor 1900-01-01). Reading B: every evaluation in the window is
positive and there is at least one. -/
def positiveReadingB (window : Nat) (es : Evals) : Bool :=
  positiveReadingA window es && es.all fun e => !(e.1 ≤ window) || e.2

/-- Source: DLR 24/1989/M [decreto] art. 47 n.º 4 (vigor 1900-01-01). May apply to coordenador: at least the 6th
position and a positive evaluation in the last 10 years (reading `B` selects reading B). -/
def tecnicoMayApply (position : Nat) (es : Evals) (readingB : Bool) : Bool :=
  position ≤ tecnicoPositions .tecnico && 6 ≤ position &&
    (if readingB then positiveReadingB 10 es else positiveReadingA 10 es)

theorem readingB_implies_readingA (w : Nat) (es : Evals) :
    positiveReadingB w es = true → positiveReadingA w es = true := by
  unfold positiveReadingB; simp_all

theorem readings_differ : positiveReadingA 10 [(2, true), (3, false)] = true ∧
    positiveReadingB 10 [(2, true), (3, false)] = false := by decide

/-! ## Article 48 -/

/-- Categories of the assistente operacional parlamentar career. -/
inductive CatOperacional | assistente | encarregado
  deriving DecidableEq

/-- Source: DLR 24/1989/M [decreto] art. 48 n.º 2 (vigor 1900-01-01). Pay positions: 8 and 3. -/
def operacionalPositions : CatOperacional → Nat
  | .assistente => 8
  | .encarregado => 3

/-- Source: DLR 24/1989/M [decreto] art. 48 n.º 3 (vigor 1900-01-01). Commission of service of an encarregado:
five years, renewable. -/
def encarregadoCommissionYears : Nat := 5

/-- Source: DLR 24/1989/M [decreto] art. 48 n.º 3 (vigor 1900-01-01). End of the commission (months arithmetic). -/
def encarregadoCommissionEnd (start : Date) : Date := Law.Prazos.addMonths start (12 * encarregadoCommissionYears)

/-- Source: DLR 24/1989/M [decreto] art. 48 n.º 3 (vigor 1900-01-01). Only an assistente with a positive evaluation
in the last five years may be appointed (reading A or B of the window as in art. 47). -/
def mayBeEncarregado (isAssistente : Bool) (es : Evals) (readingB : Bool) : Bool :=
  isAssistente && (if readingB then positiveReadingB 5 es else positiveReadingA 5 es)

/-- Source: DLR 24/1989/M [decreto] art. 48 n.º 4 (vigor 1900-01-01). First position (1 to 3) of the encarregado
category whose pay exceeds the pay of the assistente's current position. -/
def nextHigherEncarregadoPosition (encPay : Nat → Int) (currentAssistentePay : Int) : Option Nat :=
  [1, 2, 3].find? fun p => decide (encPay p > currentAssistentePay)

/-- Source: DLR 24/1989/M [decreto] art. 48 n.º 4 (vigor 1900-01-01). Pay of an encarregado: that position if it is
more favourable (`maisFavoravel`), otherwise the encarregado's ordinary position pay. -/
def encarregadoPay (encPay : Nat → Int) (ordinaryPosition : Nat) (currentAssistentePay : Int)
    (maisFavoravel : Bool) : Int :=
  match maisFavoravel, nextHigherEncarregadoPosition encPay currentAssistentePay with
  | true, some p => encPay p
  | _, _ => encPay ordinaryPosition

/-- Source: DLR 24/1989/M [decreto] art. 48 n.º 5 (vigor 1900-01-01). On return to the origin category the time as
encarregado counts for the pay position (years). -/
def timeCountingForPosition (yearsAsAssistente yearsAsEncarregado : Nat) : Nat :=
  yearsAsAssistente + yearsAsEncarregado

/-! ## Article 49 -/

/-- Source: DLR 24/1989/M [decreto] art. 49 n.º 3 (vigor 2023-02-16). Supplementary pay `((35% Rb) x 14)/12`, paid
monthly, in cents (floor). -/
def supplement (rb : Int) : Int := rb * 35 * 14 / 1200

/-- Kinds of other payment. -/
inductive Other | supplementaryWork | nightWork | compensatoryRestDay | other
  deriving DecidableEq

/-- Source: DLR 24/1989/M [decreto] art. 49 n.º 4 (vigor 2023-02-16). The supplement is not cumulable with pay for
supplementary or night work; the compensatory allowance for rest days and holidays is expressly preserved. -/
def cumulableWithSupplement : Other → Bool
  | .supplementaryWork => false
  | .nightWork => false
  | .compensatoryRestDay => true
  | .other => true

/-- Source: DLR 24/1989/M [decreto] art. 49 n.º 4 (vigor 2023-02-16). The supplement is part of the vencimento for
all legal effects, in particular retirement. -/
def pensionableBase (rb : Int) : Int := rb + supplement rb

/-- Source: DLR 24/1989/M [decreto] art. 49 n.º 1 a 2 (vigor 2023-02-16). The special regime (fixed by order of the
President on the secretário-geral's proposal, after hearing the Conselho de Administração) applies to permanent
staff. -/
def specialRegimeFixed (permanentStaff orderOfPresident proposalOfSG heardCouncil : Bool) : Bool :=
  permanentStaff && orderOfPresident && proposalOfSG && heardCouncil

/-- Source: DLR 24/1989/M [decreto] art. 49 n.º 5 (vigor 2023-02-16). Food and transport subsidy only in exceptional
situations of operation of the services. -/
def foodTransportSubsidyAllowed (exceptionalOperation : Bool) : Bool := exceptionalOperation

theorem supplement_bounds (rb : Int) (h : 0 ≤ rb) :
    120 * supplement rb ≤ 49 * rb ∧ 49 * rb < 120 * (supplement rb + 1) := by
  unfold supplement; omega

/-- The supplement exceeds 40 % of the base (35 % x 14/12 = 40,83 %) once the base is large enough. -/
theorem supplement_over_40pct (rb : Int) (h : 100 ≤ rb) : 40 * rb / 100 ≤ supplement rb := by
  unfold supplement; omega

/-! ## Article 52 -/

/-- The cases of n.º 3 for paid accumulation. -/
inductive PaidCase | inherence | representation | teaching (overlapHours weeklyHoursMain : Nat) (fullWeekly : Bool)
  | talks

/-- Source: DLR 24/1989/M [decreto] art. 52 n.º 3 (vigor 2017-05-24). Whether the case is one of the closed list:
a) inerência; b) representação; c) teaching in higher education or research, with the full weekly duration and an
overlap of at most one third of the main schedule; d) conferences, talks, short training. -/
def paidCaseAllowed : PaidCase → Bool
  | .inherence => true
  | .representation => true
  | .teaching o h full => full && 3 * o ≤ h
  | .talks => true

/-- Source: DLR 24/1989/M [decreto] art. 52 n.º 1 a 3 (vigor 2017-05-24). Whether accumulation is allowed.
`strict`: n.º 1 bars every other activity (otherwise only those that may affect impartiality). Unpaid public
function: manifest public interest and reasoned order of the highest-ranking head. Paid public function: manifest
public interest, order of the Assembly's President, and one of the listed cases. -/
def accumulationAllowed (strict : Bool) (otherIsPublic : Bool) (paid : Bool) (mayAffectImpartiality : Bool)
    (manifestInterest : Bool) (orderByHead : Bool) (orderByPresident : Bool) (c : Option PaidCase) : Bool :=
  if !(strict || mayAffectImpartiality) then true
  else if !otherIsPublic then false
  else if !paid then manifestInterest && orderByHead
  else manifestInterest && orderByPresident && (match c with | some k => paidCaseAllowed k | none => false)

theorem private_activity_barred (paid : Bool) (m h p : Bool) (c : Option PaidCase) :
    accumulationAllowed true false paid true m h p c = false := by
  unfold accumulationAllowed; simp

theorem teaching_overlap_cliff : paidCaseAllowed (.teaching 12 36 true) = true ∧
    paidCaseAllowed (.teaching 13 36 true) = false := by decide

/-- The two readings of n.º 1 differ exactly for an activity that does not affect impartiality and is not
authorised under n.º 2-3. -/
theorem strictness_matters : accumulationAllowed true false true false false false false none = false ∧
    accumulationAllowed false false true false false false false none = true := by decide

/-! ## Article 53 -/

/-- Degree of the intermediate director position. -/
inductive Degree | first | second
  deriving DecidableEq

/-- Source: DLR 24/1989/M [decreto] art. 53 n.º 1 (vigor 2017-05-24). Years of experience required: 6 for first
degree, 4 for second degree. -/
def requiredExperienceYears : Degree → Nat
  | .first => 6
  | .second => 4

/-- Source: DLR 24/1989/M [decreto] art. 53 n.º 1 e 3 (vigor 2017-05-24). Eligible for intermediate direction:
licenciado public worker with indefinite tie, technical competence and aptitude, and the years of experience in
posts requiring a licenciatura; or, n.º 3, a member of the técnico de apoio parlamentar career without a
degree (`n3DispensesExperience` says whether the experience requirement is also waived). -/
def eligibleDirector (g : Degree) (licenciado indefiniteTie competentAndApt : Bool) (yearsExperience : Nat)
    (tapCareer n3DispensesExperience : Bool) : Bool :=
  if tapCareer && !licenciado then
    indefiniteTie && competentAndApt && (n3DispensesExperience || requiredExperienceYears g ≤ yearsExperience)
  else
    licenciado && indefiniteTie && competentAndApt && requiredExperienceYears g ≤ yearsExperience

/-- Source: DLR 24/1989/M [decreto] art. 53 n.º 2 (vigor 2017-05-24). Jury named for the procedure with at least one
member designated by the Direção Regional or an individual of recognized competence. -/
def juryValid (named : Bool) (designatedByDR recognizedCompetence : Bool) : Bool :=
  named && (designatedByDR || recognizedCompetence)

theorem first_degree_stricter (g : Degree) : requiredExperienceYears .second ≤ requiredExperienceYears g := by
  cases g <;> decide

theorem n3_flag_matters : eligibleDirector .first false true true 0 true true = true ∧
    eligibleDirector .first false true true 0 true false = false := by decide

/-! ## Article 54 -/

/-- Source: DLR 24/1989/M [decreto] art. 54 n.º 1 e 3 (vigor 2017-05-24). Length in months of the commission of
service: 36, renewable for equal periods; 12 for a first provision by choice in the services created by the
diploma (director de serviços or equivalent, chefe de divisão). -/
def commissionMonths (firstProvisionByChoice : Bool) : Nat := if firstProvisionByChoice then 12 else 36

/-- Source: DLR 24/1989/M [decreto] art. 54 n.º 1 (vigor 2017-05-24). Renewal period equals the original period. -/
def renewalMonths (originalMonths : Nat) : Nat := originalMonths

/-- Source: DLR 24/1989/M [decreto] art. 54 n.º 4 (vigor 2017-05-24). The concurso must be opened at the latest 120
days before the end of the commission. -/
def concursoOpenedInTime (opening commissionEnd : Date) : Bool := opening.toDays + 120 ≤ commissionEnd.toDays

/-- Source: DLR 24/1989/M [decreto] art. 54 n.º 5 (vigor 2017-05-24). Appointees of n.º 3 win ties, and the
commission is extended until the post is filled. -/
def commissionStillRunning (concursoFilled : Bool) (commissionEndReached : Bool) : Bool :=
  !commissionEndReached || !concursoFilled

/-- Source: DLR 24/1989/M [decreto] art. 54 n.º 6 (vigor 2017-05-24). Provision is by order of the Assembly's
President. -/
def provisionValid (orderOfPresident : Bool) : Bool := orderOfPresident

/-- Source: DLR 24/1989/M [decreto] art. 54 n.º 7 (vigor 2017-05-24). Provision is deemed made for urgent service
convenience unless the order says otherwise. -/
def urgentConvenience (orderSaysOtherwise : Bool) : Bool := !orderSaysOtherwise

theorem first_provision_shorter : commissionMonths true < commissionMonths false := by decide

/-! ## Article 62 -/

/-- Source: DLR 24/1989/M [decreto] art. 62 n.º 1 (vigor 2017-05-24). Right to an identification card: at least four
years as deputy (48 months). -/
def formerDeputyCard (mandateMonths : Nat) : Bool := 48 ≤ mandateMonths

/-- Source: DLR 24/1989/M [decreto] art. 62 n.º 3 (vigor 2017-05-24). An association of former deputies may get
logistic and financial support if it reflects party plurality, and two thirds of `base` members voted its
recognition as of parliamentary interest. -/
def associationRecognised (pluralistic : Bool) (votesFor base : Nat) : Bool := pluralistic && 2 * base ≤ 3 * votesFor

/-- Source: DLR 24/1989/M [decreto] art. 62 n.º 4 (vigor 2017-05-24). The support is granted by order of the
President on request, on the Conselho de Administração's proposal, after hearing the Conselho Consultivo. -/
def supportGranted (recognised requested proposalOfCA heardConsultivo orderOfPresident : Bool) : Bool :=
  recognised && requested && proposalOfCA && heardConsultivo && orderOfPresident

theorem present_reading_weaker (pl : Bool) (v total present : Nat) (h : present ≤ total) :
    associationRecognised pl v total = true → associationRecognised pl v present = true := by
  unfold associationRecognised
  intro hh
  have h1 : pl = true := by revert hh; cases pl <;> simp
  have h2 : 2 * total ≤ 3 * v := by revert hh; simp
  subst h1
  simp
  omega

/-! ## Article 63 -/

/-- Source: DLR 24/1989/M [decreto] art. 63 n.º 1 (vigor 2017-05-24). Deadline for the draft budget: 31 October of
the year before the budget year. -/
def draftDeadline (budgetYear : Nat) : Date := ⟨budgetYear - 1, 10, 31⟩

/-- Source: DLR 24/1989/M [decreto] art. 63 n.º 1 (vigor 2017-05-24). Draft delivered in time. -/
def draftInTime (budgetYear : Nat) (delivered : Date) : Bool := delivered ≤ draftDeadline budgetYear

/-- Source: DLR 24/1989/M [decreto] art. 63 n.º 3 (vigor 2017-05-24). Plenary vote at the latest 15 days before the
presentation of the Region's budget. -/
def voteInTime (vote regionBudgetPresentation : Date) : Bool := vote.toDays + 15 ≤ regionBudgetPresentation.toDays

/-- Source: DLR 24/1989/M [decreto] art. 63 n.º 4 (vigor 2017-05-24). Published in all three journals: Diário da
Assembleia, Diário da República and Jornal Oficial. -/
def budgetPublished (dal dr jo : Bool) : Bool := dal && dr && jo

/-- If the Region's budget is presented before 15 November (for the Assembly's own budget of the following year),
a draft delivered on the last day (31 October) cannot be voted 15 days before: the two deadlines cross. -/
theorem calendar_squeeze (y : Nat) (presentation : Date)
    (hp : presentation.toDays < (draftDeadline y).toDays + 15) :
    ∀ vote : Date, (draftDeadline y).toDays ≤ vote.toDays → voteInTime vote presentation = false := by
  intro vote hv
  unfold voteInTime
  have : ¬ (vote.toDays + 15 ≤ presentation.toDays) := by omega
  simp [this]

/-! ## Article 75 -/

/-- Old careers mentioned in art. 75. -/
inductive OldCareer | tecnicoSuperior | tecnica | adjunto | administrativo | tesoureiro | economo
  | auxiliar | operaria | encarregadoPessoalAuxiliar
  deriving DecidableEq

/-- New careers. -/
inductive NewCareer | consultor | tecnicoApoio | assistenteOperacional | encarregadoOperacional
  deriving DecidableEq

/-- Source: DLR 24/1989/M [decreto] art. 75 n.º 1, 3, 4 e 5 (vigor 2017-05-24). Automatic transition to the
corresponding category. The técnica parlamentar career has no automatic transition (n.º 2: competitive
procedure). -/
def transition : OldCareer → Option NewCareer
  | .tecnicoSuperior => some .consultor
  | .tecnica => none
  | .adjunto | .administrativo | .tesoureiro | .economo => some .tecnicoApoio
  | .auxiliar | .operaria => some .assistenteOperacional
  | .encarregadoPessoalAuxiliar => some .encarregadoOperacional

/-- Source: DLR 24/1989/M [decreto] art. 75 n.º 2 (vigor 2017-05-24). The single competitive procedure must open
within one year of the diploma's entry into force and include a written test, a curricular evaluation and an
interview; integration is at a position not lower (in pay) than the one held. -/
def singleProcedureValid (entryIntoForce opening : Date) (writtenTest curricular interview : Bool) : Bool :=
  opening.toDays ≤ (Law.Prazos.addMonths entryIntoForce 12).toDays && writtenTest && curricular && interview

/-- Source: DLR 24/1989/M [decreto] art. 75 n.º 2 (vigor 2017-05-24). Integration position not lower than held. -/
def integrationPositionOk (newPay heldPay : Int) : Bool := heldPay ≤ newPay

/-- Source: DLR 24/1989/M [decreto] art. 75 n.º 5 (vigor 2017-05-24). Time already served in the present commission
counts for a possible renewal. -/
def commissionTimeCounted (alreadyServedMonths : Nat) : Nat := alreadyServedMonths

theorem only_tecnica_without_transition (c : OldCareer) : transition c = none ↔ c = .tecnica := by
  cases c <;> simp [transition]

end Law.Acts.DLR_24_1989_M.P001
