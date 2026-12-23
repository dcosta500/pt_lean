import Law.Common
import Law.Civil.GeralObrigacoes
import Law.Prazos.Counting

/-!
# DL 6/2020 (residência farmacêutica), batch 007

## Articles formalized (all `DL 6/2020 [decreto]`)
* art. 5 — CNRF: composition (one government member presiding, one Ordem member per area, seven ACSS members),
  three-year renewable mandates all ending with the president's, mid-term replacement of the ACSS members by
  reasoned deliberation, replacements following the remaining mandate.
* art. 10 — training programmes: approval conditions (portaria, Ordem proposal, CNRF opinion), optional
  valências ≤ 20 % of the specific training time.
* art. 11 — mandatory revision at most every five years (with the same approval conditions).
* art. 16 — idoneidade formativa: despacho conditions, 1 March and 15 June yearly deadlines.
* art. 22 — application documents: the Ordem certificate issued at most three months before the application,
  criminal record or sworn declaration, copies allowed; originals may be demanded at any time.
* art. 23 — candidate lists: reclamação (5 working days), recurso of excluded candidates (5 working days),
  decision in 5 working days.
* art. 25 — final ordering: exam score, then master's score, then lottery; reclamação in 5 working days.
* art. 26 — placement by preference in order of rank (serial dictatorship); placement list within 10 working days.
* art. 28 — 35-hour normal working week; justified absences must be compensated.
* art. 29 — vinculação: CTFP a termo resolutivo incerto, or comissão de serviço for holders of an indefinite
  public-employment bond; employer ACSS or the autonomous region; extension after completion up to 18 months
  counted from day 1 of the month after homologation (n.º 6, vigor 2025-03-28).
* art. 30 — cessation causes a) to e); the 150 % duration cap with the exclusions of n.º 2; 10-working-day
  re-sit after an excluded impediment.
* art. 32 — postponement of the start; start the day after the impediment ends, or within 30 days for
  military / civic service.
* art. 33 — suspension: 3 months ≤ length ≤ half the programme, with opinions; return the next working day;
  total training time unchanged.
* art. 36 — continuous evaluation: 0–20 scale rounded to hundredths, Apto iff ≥ 10, Não apto ⇒ repeat,
  eligibility for the final evaluation iff Apto in every area.
* art. 37 — final evaluation: eliminatory public test, reclamação 5 working days, recurso 10 working days.
* art. 38 — failure: intensive programme, cessation on the second failure, third and last evaluation.
* art. 40 — jury: quorum of all three members, majority, every member questions the candidate.

Triaged: none.

## Modelling choices and readings
* Periods "em dias úteis" are counted as a number of working days after the trigger (the holiday calendar is
  outside the DB text); calendar dates use `Law.Date`, and months use `Law.Civil.GeralObrigacoes.addMonths`
  (CC art. 279 c)).
* Grades are in hundredths of a valor (0..2000); "arredondada às centésimas" is applied to a raw grade in
  ten-thousandths, rounding half up (the statute does not say which rounding: our choice).
* Art. 30 n.º 1 d) is computed in days: the cap triggers when 2 × counted > 3 × duration, counted = elapsed
  minus the three excluded periods of n.º 2. Other legal suspensions of art. 33 n.º 3 (beyond parenthood and
  illness) are not excluded by n.º 2 and therefore count.
* Art. 40 n.º 1 "por maioria": with all three members present and nominal votes, at least two votes.
* Art. 26 n.º 5 is read as serial dictatorship: candidates in rank order, each placed in the first preferred
  vacancy still available.
* The programme durations are fixed by portaria (art. 10 n.º 1) and are parameters.
* A window of some months before a date is counted back from that date (`Law.Prazos.mesesAntes`): it
  starts on the corresponding day, or at the end of a shorter month.

## Findings
* `extension_cut_short`, `extension_cut_short_general`: depends on the reading. Art. 29 n.º 6 (in
  the version in force since 2025-03-28) lets the contract go on after the programme «com o limite
  máximo de 18 meses, contados a partir do dia 1 do mês seguinte ao da homologação da lista de
  classificação final». Art. 30 n.º 1 d), not amended, ends the contract once the time since the
  start exceeds the duration of the programme «acrescido de mais 50 %», and art. 29 n.º 3 refers to
  that alínea.
  - art. 30 n.º 1 d) also ends the contract kept under art. 29 n.º 6, which has no derogation:
    whenever the homologation month plus 18 months exceeds 150 % of the duration (every programme
    under 36 months homologated in the completion month, or any one with a late enough homologation)
    the 18 months are cut short;
  - art. 29 n.º 6, later and special for whoever has finished the programme, prevails, and art. 30
    n.º 1 d) applies only until the programme ends: the 18 months are kept. No defect.

## Notes (not findings)
* Art. 30 n.º 1 b) refers to «a suspensão prevista no n.º 4 do artigo 33.º»; n.º 4 is the duty to return, the
  suspensions are in n.os 1 and 3. The duty is the same either way.
* Art. 30 n.º 3 applies to absences «pelos motivos referidos no número anterior», which include the art. 33 n.º 1
  suspension (not an impediment to attend a test in the usual sense). Harmless.
* Art. 33 n.º 1: a programme shorter than six months admits no suspension (`no_suspension_short_programme`).
* Art. 5 n.º 3 (three-year mandates) yields to n.º 2 / n.º 5: a member appointed mid-term ends with the president.
* Art. 38 n.º 3 ends the contract on the second failure, yet n.º 4 allows a third evaluation; the statute does
  not say under which bond the third evaluation is taken.

## Left out
Art. 5 n.os 6 to 8 (time off, who pays, publication); art. 10 n.º 2 a)–f) (mandatory programme contents);
art. 22 n.º 1 (form fields); art. 23 n.os 1, 3 and art. 26 n.os 1–4 (publication); art. 28 n.º 2 (referral to
the general regime); art. 29 n.os 2, 4, 5 (transfer, placement agreement); art. 32 n.os 2, 3 (procedure);
art. 36 n.os 1–5 (parameters of evaluation); art. 37 n.º 1 content; art. 38 n.os 2, 5; art. 40 n.os 3, 4 (minutes).
-/

namespace Law.Acts.DL_6_2020.P007

open Law
open Law.Civil.GeralObrigacoes (addMonths)
open Law.Prazos (mesesAntes)

/-! ## Art. 5 — CNRF -/

/-- Who designates a CNRF member. -/
inductive Designator where
  | governo   -- n.º 1 a), presides
  | ordem     -- n.º 1 b), one per area of professional practice
  | acss      -- n.º 1 c), seven members
  deriving DecidableEq, Repr

/-- Source: DL 6/2020 [decreto] art. 5 n.º 1 (vigor 1900-01-01). Number of CNRF members designated by each
entity, given the number of areas of professional practice of specialization. -/
def seats (areas : Nat) : Designator → Nat
  | .governo => 1
  | .ordem => areas
  | .acss => 7

/-- Source: DL 6/2020 [decreto] art. 5 n.º 1 (vigor 1900-01-01). Total size of the CNRF. -/
def cnrfSize (areas : Nat) : Nat := seats areas .governo + seats areas .ordem + seats areas .acss

/-- The ACSS always holds a majority when there are at most five areas, and loses it from six areas on. -/
theorem acss_majority_iff (areas : Nat) : 2 * seats areas .acss > cnrfSize areas ↔ areas ≤ 5 := by
  simp only [cnrfSize, seats]; omega

/-- Source: DL 6/2020 [decreto] art. 5 n.º 2, n.º 3 (vigor 1900-01-01). The president's mandate: three years from
homologation; every member's mandate ends with the president's. -/
def presidentEnd (homologation : Date) : Date := addMonths homologation 36

/-- Source: DL 6/2020 [decreto] art. 5 n.º 2, n.º 5 (vigor 1900-01-01). End of any member's mandate, including
a replacement designated mid-term: it follows the president's (remaining) mandate. -/
def memberEnd (presidentHomologation : Date) (_memberAppointed : Date) : Date :=
  presidentEnd presidentHomologation

/-- Source: DL 6/2020 [decreto] art. 5 n.º 4 (vigor 1900-01-01). A member may be replaced mid-mandate only if
designated by the ACSS, by reasoned deliberation of its conselho diretivo. -/
def midTermReplacementAllowed (d : Designator) (reasonedDeliberation : Bool) : Bool :=
  d == .acss && reasonedDeliberation

/-- A replacement appointed after the start never serves the full three years of n.º 3. -/
theorem replacement_ends_with_president (h a : Date) : memberEnd h a = presidentEnd h := rfl

theorem only_acss_replaceable (d : Designator) (r : Bool) :
    midTermReplacementAllowed d r = true → d = .acss := by
  cases d <;> simp [midTermReplacementAllowed]

/-! ## Arts. 10 and 11 — programmes -/

/-- Source: DL 6/2020 [decreto] art. 10 n.º 1 (vigor 1900-01-01). Approval of a programme: portaria of the health
minister, on a proposal of the Ordem, with a CNRF opinion. -/
def programmeApproved (portaria ordemProposal cnrfOpinion : Bool) : Bool :=
  portaria && ordemProposal && cnrfOpinion

/-- Source: DL 6/2020 [decreto] art. 10 n.º 3 (vigor 1900-01-01). Optional valências take at most 20 % of the total
specific training time (same time unit for both). -/
def optionalShareOk (optionalTime totalTime : Nat) : Bool := 5 * optionalTime ≤ totalTime

/-- Source: DL 6/2020 [decreto] art. 11 (vigor 1900-01-01). Latest date for the next revision of a programme:
five years after the last one (by portaria, Ordem proposal, CNRF opinion). -/
def revisionDeadline (lastRevision : Date) : Date := addMonths lastRevision 60

/-- Source: DL 6/2020 [decreto] art. 11 (vigor 1900-01-01). A programme is overdue for revision on date `t`. -/
def revisionOverdue (lastRevision t : Date) : Bool := decide (revisionDeadline lastRevision < t)

/-! ## Art. 16 — idoneidade formativa -/

/-- Source: DL 6/2020 [decreto] art. 16 n.º 1 (vigor 1900-01-01). Recognition: ministerial despacho, Ordem opinion,
CNRF heard. -/
def idoneidadeRecognized (despacho ordemOpinion cnrfHeard : Bool) : Bool :=
  despacho && ordemOpinion && cnrfHeard

/-- Source: DL 6/2020 [decreto] art. 16 n.º 2 (vigor 1900-01-01). Proposals of the establishments reach the CNRF by
1 March of each year. -/
def proposalDeadline (year : Nat) : Date := ⟨year, 3, 1⟩

/-- Source: DL 6/2020 [decreto] art. 16 n.º 3 (vigor 1900-01-01). The Ordem's opinion reaches the CNRF by 15 June of
each year. -/
def ordemOpinionDeadline (year : Nat) : Date := ⟨year, 6, 15⟩

def proposalOnTime (year : Nat) (submitted : Date) : Bool := decide (submitted ≤ proposalDeadline year)
def opinionOnTime (year : Nat) (sent : Date) : Bool := decide (sent ≤ ordemOpinionDeadline year)

/-! ## Art. 22 — application documents -/

/-- Source: DL 6/2020 [decreto] art. 22 n.º 2 b) (vigor 1900-01-01); DL 47344/1966 [anexo] art.
279 c) (vigor 1900-01-01), counted back. The Ordem membership certificate must be issued at most
three months before the application date. -/
def ordemCertificateValid (issued applied : Date) : Bool :=
  decide (mesesAntes applied 3 ≤ issued) && decide (issued ≤ applied)

/-- Application on 31 May: the certificate may be of 28 February, not of the 27th. -/
example :
    ordemCertificateValid ⟨2026, 2, 28⟩ ⟨2026, 5, 31⟩ = true ∧
    ordemCertificateValid ⟨2026, 2, 27⟩ ⟨2026, 5, 31⟩ = false := by decide

/-- Source: DL 6/2020 [decreto] art. 22 n.º 2 (vigor 1900-01-01). Documents accompanying the application:
academic certificate with the final grade on the 0–20 scale (a), valid Ordem certificate as full member (b),
criminal record or sworn declaration (c), and the documents the notice requires (d). Each may be a copy of an
authentic or authenticated document. -/
structure Docs where
  academicCertWithGrade : Bool
  ordemFullMember : Bool
  ordemIssued : Date
  criminalRecord : Bool
  swornDeclaration : Bool
  noticeDocs : Bool

def docsComplete (d : Docs) (applied : Date) : Bool :=
  d.academicCertWithGrade && d.ordemFullMember && ordemCertificateValid d.ordemIssued applied &&
  (d.criminalRecord || d.swornDeclaration) && d.noticeDocs

/-- Source: DL 6/2020 [decreto] art. 22 n.º 3 (vigor 1900-01-01). Originals may be demanded at any time of copied
documents and of documents whose validity has lapsed. -/
def originalsMayBeDemanded (isCopy validityLapsed : Bool) : Bool := isCopy || validityLapsed

/-- A certificate issued on 30 November is recent enough for an application on 28 February, whose
three months start on 28 November, and too old for one on 1 March. -/
example : ordemCertificateValid ⟨2026, 11, 30⟩ ⟨2027, 2, 28⟩ = true := by decide
example : ordemCertificateValid ⟨2026, 11, 30⟩ ⟨2027, 3, 1⟩ = false := by decide

/-! ## Arts. 23, 25, 26, 37 — challenges and publication periods (working days after the trigger) -/

/-- Source: DL 6/2020 [decreto] art. 23 n.º 2 (vigor 1900-01-01). Reclamação to the jury against the provisional
list, within five working days after it is posted. -/
def reclamacaoListaTempestiva (wdAfterPosting : Nat) : Bool := wdAfterPosting ≤ 5

/-- Source: DL 6/2020 [decreto] art. 23 n.º 4 (vigor 1900-01-01). Excluded candidates may appeal to the ACSS board
within five working days. -/
def recursoExcluidoTempestivo (excluded : Bool) (wdAfterDefinitiveList : Nat) : Bool :=
  excluded && wdAfterDefinitiveList ≤ 5

/-- Source: DL 6/2020 [decreto] art. 23 n.º 5 (vigor 1900-01-01). Reclamações and recursos are decided within five
working days of their filing. -/
def decisionDeadlineWd : Nat := 5

/-- Worst case between posting of the provisional list and the decision of a timely reclamação. -/
theorem art23_worst_case (f : Nat) (h : reclamacaoListaTempestiva f = true) :
    f + decisionDeadlineWd ≤ 10 := by
  simp [reclamacaoListaTempestiva, decisionDeadlineWd] at *; omega

/-- A candidate in the final ordering. Grades in hundredths of a valor; `lot` is the position drawn in the lottery
(only used on a double tie). -/
structure Cand where
  exam : Nat
  master : Nat
  lot : Nat

/-- Source: DL 6/2020 [decreto] art. 25 n.os 1 to 3 (vigor 1900-01-01). `a` ranks before `b`: higher exam score;
on a tie, higher master's (Mestrado Integrado) score; on a further tie, the lottery. -/
def RanksBefore (a b : Cand) : Prop :=
  a.exam > b.exam ∨ (a.exam = b.exam ∧ (a.master > b.master ∨ (a.master = b.master ∧ a.lot < b.lot)))

instance (a b : Cand) : Decidable (RanksBefore a b) := by unfold RanksBefore; infer_instance

/-- The ordering is strict and, once the lottery has separated everyone, total. -/
theorem ranks_asymm (a b : Cand) : ¬ (RanksBefore a b ∧ RanksBefore b a) := by
  unfold RanksBefore; omega

theorem ranks_total (a b : Cand) (h : a.lot ≠ b.lot) : RanksBefore a b ∨ RanksBefore b a := by
  unfold RanksBefore; omega

/-- The master's grade never overturns a difference in the exam, however small. -/
theorem exam_dominates (a b : Cand) (h : a.exam > b.exam) : RanksBefore a b := Or.inl h

/-- Source: DL 6/2020 [decreto] art. 25 n.º 5 (vigor 1900-01-01). Reclamação to the ACSS board against the provisional
placement list and the ordering list, within five working days after publication. -/
def reclamacaoOrdenacaoTempestiva (wdAfterPublication : Nat) : Bool := wdAfterPublication ≤ 5

/-- First vacancy in the preference list with free capacity. -/
def firstAvail (cap : Nat → Nat) : List Nat → Option Nat
  | [] => none
  | v :: vs => if cap v > 0 then some v else firstAvail cap vs

def takeSeat (cap : Nat → Nat) (v : Nat) : Nat → Nat := fun w => if w = v then cap w - 1 else cap w

/-- Source: DL 6/2020 [decreto] art. 26 n.º 5 (vigor 1900-01-01). Placement: candidates taken in the order of the
final list, each placed in the first preferred vacancy (area × establishment, identified by a number) still free. -/
def allocate (cap : Nat → Nat) : List (List Nat) → List (Option Nat)
  | [] => []
  | p :: ps =>
    match firstAvail cap p with
    | none => none :: allocate cap ps
    | some v => some v :: allocate (takeSeat cap v) ps

/-- The first-ranked candidate always gets their first choice when it has a vacancy. -/
theorem top_gets_first_choice (cap : Nat → Nat) (v : Nat) (vs : List Nat) (ps : List (List Nat))
    (h : cap v > 0) : (allocate cap ((v :: vs) :: ps)).head? = some (some v) := by
  simp [allocate, firstAvail, h]

theorem firstAvail_mem (cap : Nat → Nat) (p : List Nat) (v : Nat) (h : firstAvail cap p = some v) : v ∈ p := by
  induction p with
  | nil => simp [firstAvail] at h
  | cons w ws ih =>
    simp only [firstAvail] at h
    split at h
    · simp_all
    · exact List.mem_cons_of_mem _ (ih h)

/-- Source: DL 6/2020 [decreto] art. 26 n.º 6 (vigor 1900-01-01). The placement list is published within ten working
days after the procedure ends. -/
def placementListOnTime (wdAfterEnd : Nat) : Bool := wdAfterEnd ≤ 10

/-! ## Art. 28 — working time -/

/-- Source: DL 6/2020 [decreto] art. 28 n.º 1 (vigor 1900-01-01). Normal weekly working period of the residents. -/
def weeklyHours : Nat := 35

/-- Source: DL 6/2020 [decreto] art. 28 n.º 3 (vigor 1900-01-01). Absences justified under the LTFP must be
compensated as the programme defines: `true` when that duty is met. -/
def absencesCompliant (justifiedAbsenceHours compensatedHours : Nat) : Bool :=
  justifiedAbsenceHours ≤ compensatedHours

/-! ## Art. 29 — bond -/

inductive Bond where
  | ctfpTermoIncerto
  | comissaoServico
  deriving DecidableEq, Repr

inductive Employer where
  | acss
  | regiaoAutonoma
  deriving DecidableEq, Repr

/-- Source: DL 6/2020 [decreto] art. 29 n.º 1 (vigor 2025-03-28). Comissão de serviço when the resident already holds
an indefinite public-employment bond, otherwise a CTFP a termo resolutivo incerto. -/
def bond (holdsIndefinitePublicBond : Bool) : Bond :=
  if holdsIndefinitePublicBond then .comissaoServico else .ctfpTermoIncerto

/-- Source: DL 6/2020 [decreto] art. 29 n.º 1 (vigor 2025-03-28). Employer: the autonomous region where the vacancy
was created, otherwise the ACSS. -/
def employer (vacancyInAutonomousRegion : Bool) : Employer :=
  if vacancyInAutonomousRegion then .regiaoAutonoma else .acss

/-- First day of the month following `t`. -/
def firstOfNextMonth (t : Date) : Date :=
  if t.m ≥ 12 then ⟨t.y + 1, 1, 1⟩ else ⟨t.y, t.m + 1, 1⟩

/-- Source: DL 6/2020 [decreto] art. 29 n.º 6 (vigor 2025-03-28). End (exclusive) of the extension after completion:
18 months counted from day 1 of the month after homologation of the final classification list. -/
def extensionEnd (homologation : Date) : Date := addMonths (firstOfNextMonth homologation) 18

/-- Source: DL 6/2020 [decreto] art. 29 n.º 6 (vigor 2025-03-28). The bond may be kept on date `t` after completion
with success, until recruitment by competition, within the 18-month limit. -/
def extensionAllowed (completedWithSuccess recruited : Bool) (homologation t : Date) : Bool :=
  completedWithSuccess && !recruited && decide (t < extensionEnd homologation)

example : extensionEnd ⟨2026, 12, 15⟩ = ⟨2028, 7, 1⟩ := by decide

/-! ## Art. 30 — cessation -/

/-- Source: DL 6/2020 [decreto] art. 30 n.º 2 (vigor 1900-01-01). Days counted for the 150 % cap: elapsed since the
start, minus parenthood protection, sick-leave absences and the art. 33 n.º 1 suspension. -/
def countedDays (elapsed parenthood sickness susp33n1 : Nat) : Nat :=
  elapsed - parenthood - sickness - susp33n1

/-- Source: DL 6/2020 [decreto] art. 30 n.º 1 d) (vigor 1900-01-01). The counted time exceeds the programme
duration plus 50 %. -/
def durationCapExceeded (duration counted : Nat) : Bool := 3 * duration < 2 * counted

/-- Inputs for art. 30 n.º 1. -/
structure CessationFacts where
  unjustifiedNoShowAtEvaluation : Bool   -- a)
  lateReturnAfterSuspension : Bool       -- b) (art. 33 n.º 4)
  uncompensatedAbsences : Bool           -- c)
  duration : Nat                         -- d), days
  elapsed : Nat
  parenthood : Nat
  sickness : Nat
  susp33n1 : Nat
  secondFinalFailure : Bool              -- e) (art. 38 n.º 3)

/-- Source: DL 6/2020 [decreto] art. 30 n.º 1 (vigor 1900-01-01). The CTFP or comissão de serviço ceases. -/
def ceases (f : CessationFacts) : Bool :=
  f.unjustifiedNoShowAtEvaluation || f.lateReturnAfterSuspension || f.uncompensatedAbsences ||
  durationCapExceeded f.duration (countedDays f.elapsed f.parenthood f.sickness f.susp33n1) ||
  f.secondFinalFailure

/-- An art. 33 n.º 1 suspension of the maximum length (half the programme) never pushes a resident over the cap on
its own: it is excluded from the count. -/
theorem max_suspension_excluded (D w s : Nat) (hw : 2 * w ≤ 3 * D) :
    durationCapExceeded D (countedDays (w + s) 0 0 s) = false := by
  simp [durationCapExceeded, countedDays]; omega

/-- A suspension under art. 33 n.º 3 for a legal motive other than parenthood or illness is not excluded by n.º 2:
it counts towards the cap and can trigger cessation by itself. -/
theorem other_legal_suspension_counts (D : Nat) (hD : 0 < D) :
    durationCapExceeded D (countedDays (D + D) 0 0 0) = true := by
  simp [durationCapExceeded, countedDays]; omega

/-- Source: DL 6/2020 [decreto] art. 30 n.º 3 (vigor 1900-01-01). After an impediment of n.º 2, missed tests take
place within ten working days of the end of the impediment. -/
def resitOnTime (wdAfterImpedimentEnd : Nat) : Bool := wdAfterImpedimentEnd ≤ 10

/-! ### Finding: art. 29 n.º 6 against art. 30 n.º 1 d)

Months from the start of the residency: the programme of `D` months is completed in month `D` (no excluded
periods), the list is homologated in month `H ≥ D`, the extension runs up to month `H + 1 + 18`. -/

/-- Source: DL 6/2020 [decreto] art. 29 n.º 6 (vigor 2025-03-28). Month `t` lies within the extension window. -/
def inExtensionWindow (D H t : Nat) : Prop := D ≤ t ∧ t < H + 1 + 18

/-- Source: DL 6/2020 [decreto] art. 30 n.º 1 d) (vigor 1900-01-01). The cap in months, nothing excluded. -/
def capTriggered (D t : Nat) : Prop := 3 * D < 2 * t

/-- Finding that depends on the reading: if art. 30 n.º 1 d) also applies to the contract kept under
art. 29 n.º 6, in a programme under 36 months homologated in the completion month the contract ends
before month `D + 18`, which n.º 6 promises. No defect if art. 29 n.º 6 prevails. -/
theorem extension_cut_short (D : Nat) (hD : D < 36) :
    inExtensionWindow D D (D + 18) ∧ capTriggered D (D + 18) := by
  unfold inExtensionWindow capTriggered; omega

/-- In general, under the same reading: the last month of the window is cut off when `2 (H + 18) > 3
D`, so for any duration a late enough homologation triggers it. -/
theorem extension_cut_short_general (D H : Nat) (hH : D ≤ H) (h : 3 * D < 2 * (H + 18)) :
    inExtensionWindow D H (H + 18) ∧ capTriggered D (H + 18) := by
  unfold inExtensionWindow capTriggered; omega

theorem no_cut_when_long (D H t : Nat) (h : 2 * (H + 18) ≤ 3 * D) (ht : inExtensionWindow D H t) :
    ¬ capTriggered D t := by
  unfold inExtensionWindow capTriggered at *; omega

/-! ## Art. 32 — postponement -/

/-- Source: DL 6/2020 [decreto] art. 32 n.º 1 (vigor 1900-01-01). Postponement authorized by the ACSS board on a
request (illness and parenthood are examples; the vacancy stays reserved). -/
def postponementGranted (requested acssAuthorizes : Bool) : Bool := requested && acssAuthorizes

/-- Source: DL 6/2020 [decreto] art. 32 n.º 4 (vigor 1900-01-01). Latest start date after the impediment ends on
`ended`: the next day, or up to 30 days after for military or civic service. -/
def latestStart (ended : Date) (militaryOrCivic : Bool) : Date :=
  if militaryOrCivic then ended.addDays 30 else ended.addDays 1

def startOnTime (ended start : Date) (militaryOrCivic : Bool) : Bool :=
  decide (start ≤ latestStart ended militaryOrCivic)

/-! ## Art. 33 — suspension -/

/-- Source: DL 6/2020 [decreto] art. 33 n.os 1 and 2 (vigor 1900-01-01). Suspension of `len` months of a programme of
`D` months: exceptional public-interest reasons justified and accepted, favourable opinions of the establishment
and the CNRF, at least three months and at most half of the programme. -/
def suspensionAuthorizable (publicInterestAccepted estOpinion cnrfOpinion : Bool) (D len : Nat) : Bool :=
  publicInterestAccepted && estOpinion && cnrfOpinion && 3 ≤ len && 2 * len ≤ D

theorem no_suspension_short_programme (a b c : Bool) (D len : Nat) (hD : D < 6) :
    suspensionAuthorizable a b c D len = false := by
  simp [suspensionAuthorizable]; omega

/-- Source: DL 6/2020 [decreto] art. 33 n.º 4 (vigor 1900-01-01). Return on the first working day after the end of
the suspension (working days counted after that end); otherwise art. 30 n.º 1 b) applies. -/
def returnOnTime (wdAfterSuspensionEnd : Nat) : Bool := wdAfterSuspensionEnd ≤ 1

/-- Source: DL 6/2020 [decreto] art. 33 n.º 5 (vigor 1900-01-01). Training time still owed after a suspension: the
total of the programme is never reduced. -/
def remainingTraining (D trainedBefore _suspended : Nat) : Nat := D - trainedBefore

theorem suspension_does_not_shorten (D t s s' : Nat) :
    remainingTraining D t s = remainingTraining D t s' := rfl

/-! ## Art. 36 — continuous evaluation -/

/-- Source: DL 6/2020 [decreto] art. 36 n.º 2 (vigor 1900-01-01). Grade rounded to hundredths (raw grade in
ten-thousandths of a valor, half up). -/
def roundHundredths (raw : Nat) : Nat := (raw + 50) / 100

/-- Source: DL 6/2020 [decreto] art. 36 n.º 6 (vigor 1900-01-01). Apto iff the rounded grade is ≥ 10 valores. -/
def apto (raw : Nat) : Bool := 1000 ≤ roundHundredths raw

/-- Rounding decides the cliff: 9,995 is Apto, 9,9949 is not. -/
theorem rounding_cliff : apto 99950 = true ∧ apto 99949 = false := by decide

theorem apto_iff (raw : Nat) : apto raw = true ↔ 99950 ≤ raw := by
  simp [apto, roundHundredths]; omega

/-- Source: DL 6/2020 [decreto] art. 36 n.º 7 (vigor 1900-01-01). A Não apto area must be repeated or compensated. -/
def mustRepeat (raw : Nat) : Bool := !apto raw

/-- Source: DL 6/2020 [decreto] art. 36 n.º 8 (vigor 1900-01-01). Admission to the final evaluation: Apto in every
training area. -/
def eligibleForFinal (areaGrades : List Nat) : Bool := areaGrades.all apto

/-! ## Arts. 37 and 38 — final evaluation and failure -/

/-- Source: DL 6/2020 [decreto] art. 37 n.os 1 and 2 and art. 38 n.º 1 (vigor 1900-01-01). The final evaluation is
passed iff no test (including the eliminatory public test) is below 10 valores (grades in hundredths). -/
def finalPassed (testGrades : List Nat) : Bool := testGrades.all (fun g => 1000 ≤ g)

/-- Source: DL 6/2020 [decreto] art. 37 n.º 3 (vigor 1900-01-01). Reclamação to the jury within five working days of
knowledge of the proposed final evaluation. -/
def reclamacaoFinalTempestiva (wdAfterKnowledge : Nat) : Bool := wdAfterKnowledge ≤ 5

/-- Source: DL 6/2020 [decreto] art. 37 n.º 4 (vigor 1900-01-01). Recurso to the ACSS board within ten working days
after posting of the homologated final list. -/
def recursoFinalTempestivo (wdAfterPosting : Nat) : Bool := wdAfterPosting ≤ 10

/-- Outcome after an attempt at the final evaluation. -/
inductive FinalOutcome where
  | passed
  | mayRequestIntensive     -- art. 38 n.º 1
  | ceasesMayRequestThird   -- art. 38 n.os 3, 4
  | failedDefinitively      -- art. 38 n.º 4: "terceira e última"
  deriving DecidableEq, Repr

/-- Source: DL 6/2020 [decreto] art. 38 n.os 1, 3 and 4 (vigor 1900-01-01). Outcome of attempt `n` (1, 2, 3) of the
final evaluation. -/
def finalOutcome (attempt : Nat) (testGrades : List Nat) : FinalOutcome :=
  if finalPassed testGrades then .passed
  else if attempt ≤ 1 then .mayRequestIntensive
  else if attempt = 2 then .ceasesMayRequestThird
  else .failedDefinitively

/-- Art. 30 n.º 1 e) is triggered exactly by a failure on the second attempt (art. 38 n.º 3). -/
theorem second_failure_ceases (g : List Nat) (h : finalPassed g = false) :
    finalOutcome 2 g = .ceasesMayRequestThird := by
  simp [finalOutcome, h]

/-- Apto in continuous evaluation and passing a final test use the same 10-valor threshold. -/
theorem same_threshold (g : Nat) : apto (100 * g) = true ↔ 1000 ≤ g := by
  simp [apto, roundHundredths]; omega

/-! ## Art. 40 — jury -/

/-- Source: DL 6/2020 [decreto] art. 40 n.º 1 (vigor 1900-01-01). The jury deliberates only with its three members
present; a deliberation passes by majority (nominal votes). -/
def juryDecides (present votesFor : Nat) : Bool := present == 3 && 2 ≤ votesFor && votesFor ≤ 3

/-- Source: DL 6/2020 [decreto] art. 40 n.º 2 (vigor 1900-01-01). A test is regular only if every jury member
questioned the candidate. -/
def testRegular (membersQuestioning : Nat) : Bool := membersQuestioning == 3

theorem no_quorum_two (v : Nat) : juryDecides 2 v = false := by simp [juryDecides]

end Law.Acts.DL_6_2020.P007
