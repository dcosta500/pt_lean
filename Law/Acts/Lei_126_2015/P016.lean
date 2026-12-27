import Law.Common
import Law.Profissoes.Ordens

/-!
# Lei 126/2015 (Estatuto da Ordem dos Nutricionistas), batch 016: elections, referendum, access, discipline

## Articles formalized (all `[anexo2]`, the Estatuto)
* Elections: art. 46 (verification in 5 days, 3 working days to cure, rejection within 24 hours), 47 (ballots
  sent a week ahead), 51 (complaints, 48-hour appeal to the comissão eleitoral, 3 working days to the conselho
  jurisdicional, decision in 8 days).
* Art. 52 (referendum: absolute majority of the conselho geral on the bastonário's proposal, excluded financial
  and disciplinary matters, mandatory for dissolution, prior check by the conselho jurisdicional on pain of
  nullity, binding thresholds), 53 (annual report by 31 March), 58 n.º 4 (quotas and fees: absolute majority of
  the conselho geral on a direção proposal).
* Access: art. 62 (inscription routes, exhaustive refusal grounds), 64 (six-month stage or formative period,
  orientador with 5 years), 65-A (stage pay ≥ RMMG + 25 %, work presumed), 66 (orientador eligibility), 67
  (stage suspension ≤ 6 months, extension for illness/parenthood), 69 (exams, jury, retake rules), 72 n.ºs 2–3
  (60 days to identify the organisation), 76 (equiparation of EU professional organisations), 78 n.º 2
  (unpaid contributions > 6 months).
* Discipline: art. 84 (prescription of proceedings), 90 (sanctions and their frames), 91 (reincidence,
  accumulation, mitigating/aggravating circumstances), 92 (accessory sanctions), 94 (suspension of sanctions),
  97 (fine due in 30 days, suspension until paid), 99 (prescription of sanctions), 104 (preventive suspension),
  108 (rehabilitation).
* Out-of-batch facts, each read in this session and defined locally with its own `Source:` line: Estatuto art. 27
  n.º 1 (conselho jurisdicional of 5 or 7 members), art. 28 e) (the CJ verifies referendums), art. 29-A n.º 1
  (the conselho de supervisão is "o órgão de supervisão"); Lei 2/2013 art. 15 n.º 2 c) and art. 21 n.º 4
  (referendum checked by the supervisory organ), art. 21 n.º 5 and art. 18 n.º 4 (reused from
  `Law.Profissoes.Ordens` as `binding` and `lappQuotaSusp`, re-read in this session). `Ordens.stagePayOk`,
  `Ordens.orocPreventiveOk`, `Ordens.osaeSanctionPrescription` and `Ordens.sumL` are reused for comparison.

## Modelling choices and readings
* The quotas are unpaid since a given day, and «superior a um ano» is read from date to date
  (DL 47344/1966 [anexo] art. 279 c)): more than a year from the day after its last one, and not
  only when a thirteenth month is complete. The same for the six months of art. 78 n.º 2.
* Calendar days via `Law.Date.toDays`; "uma semana" = 7 days. Working days ("dias úteis") skip Saturdays,
  Sundays and a `holiday` predicate given as a parameter (`addWorkingDays`). Hours ("24 horas", "48 horas") are
  natural-number inputs. Disciplinary durations are in months, as in `Ordens` ("cinco anos" = 60, "um ano" = 12).
* "Maioria absoluta" of the conselho geral (arts. 52 n.º 1, 58 n.º 4) = more than half of its members.
* Art. 51 n.º 4 "nos oito dias seguintes" is counted from the lodging of the appeal.
* Art. 62 n.º 5 b) "ainda não tiverem decorrido cinco anos" = application before the fifth anniversary of the
  final decision; art. 108 n.º 1 a) "mais de cinco anos" = strictly after that anniversary.
* Art. 84: the instauração is taken to coincide with its notification; the term restarts at each interruption
  (n.º 8) and is extended by the months of suspension (n.º 6); n.º 5 makes the proceeding lapse if not opened
  within 12 months of knowledge.
* Art. 91 n.º 4: "antes de decorridos três anos sobre o dia em que tenha findado o cumprimento" has a strict
  reading (the new infraction falls after the end of the earlier sanction) and a broad one (any time before the
  end + 3 years); both are encoded.
* Judgment facts (motivos atendíveis, boa conduta, proportionality, gravity of the infraction) are `Bool` inputs.

## FINDINGS
* `referendum_single_check_conflict`: depends on the reading. Art. 52 n.º 3 (vigor 2024-03-01) gives
  the prior check of every referendum to the «conselho jurisdicional, sob pena de nulidade» (also
  art. 28 e)); Lei 2/2013 art. 21 n.º 4 (vigor 2023-04-27) gives it to the «órgão de supervisão
  previsto na alínea c) do n.º 2 do artigo 15.º», in this Estatuto the conselho de supervisão
  (art. 29-A n.º 1). The two acts name different organs. What follows depends on how they combine:
  - the framework prevails: Lei 2/2013 art. 52 n.º 1 says that its norms «prevalecem sobre as normas
    legais ou estatutárias que as contrariem», so the check by the supervisory organ is enough;
  - the two norms add up, because neither excludes the other check: the referendum needs both
    (`referendum_double_check_ok`).
  The theorem shows only that no single check meets both texts.

## Notes (not findings)
* `rehabilitation_implies_reinscription`, `reinscription_on_anniversary`: art. 62 n.º 5 lists the only grounds to
  refuse inscription; after five years from an expulsion, refusal is no longer allowed, with no good-conduct test,
  whereas art. 108 (rehabilitation) needs more than five years and good conduct. If re-inscription under art. 62
  is open to an expelled ex-member, art. 108 n.º 1 b) never stands in the way of a return to the Ordem. Reported as
  a note because rehabilitation (full recovery of rights, publicity) may be meant as a distinct effect.
* `quota_suspension_matches_framework`: art. 90 n.º 5 coincides with Lei 2/2013 art. 18 n.º 4. Art. 78 n.º 2
  (impediment after more than 6 months of unpaid contributions, no culpa needed) and art. 97 n.º 2 (suspension
  for an unpaid fine) are not labelled disciplinary suspensions; whether they fall under the ban of Lei 2/2013
  art. 18 n.º 3 ("qualquer outro dever de natureza pecuniária") turns on that qualification (`impediment_before_sanction`).
* `reincidence_serving_gap`: under the strict reading of art. 91 n.º 4, an infraction committed after the earlier
  punishment but while it is being served is neither reincidence nor accumulation (art. 91 n.º 5).
* `advertencia_no_prescription`, `prescription_monotone`, `prescription_shorter_than_osae`: art. 99 gives no term
  for advertência (executed on notification; harmless) and its terms (1–12 months) are shorter than OSAE's.
* `formative_never_extends`: failing the report (stage at work) costs six more months (art. 69 n.º 3), failing
  the final exam of the formative period only a retake within 30 days (n.º 6) — a deliberate asymmetry.
* `suspension_of_sanction_exceeds_sanction`: a suspension of up to 24 months can be suspended for 12–36 months
  (art. 94 n.º 2). Art. 104 n.º 3 discount has nothing to bite on when the indicated sanction is expulsion.
  Art. 84 n.º 6 sets no cap on the suspension of the term. Art. 64 n.º 5 "bianualmente" is ambiguous (twice a year
  or every two years); art. 69 n.ºs 4 and 6 (retake within 30 days) prevail as special rules either way.

## Left out
Purely organisational content: art. 47 n.º 1 (who issues ballots), 53 n.ºs 2–3, 58 n.ºs 1–2 (list of revenues),
64 n.ºs 3, 7–9, 66 n.º 3 (orientador duties except the jury seat), 72 n.º 1, 78 n.º 1 (list of rights), 91 n.º 1,
the content of the regulations referred to (stage, disciplinary, electoral).
-/

namespace Law.Acts.Lei_126_2015.P016

open Law
open Law.Profissoes

/-! ## Working days -/

/-- A day number (`Date.toDays`) is a working day: Monday–Friday and not a holiday. -/
def isWorkingDayN (holiday : Nat → Bool) (n : Nat) : Bool := (n + 2) % 7 < 5 && !holiday n

/-- Next working day strictly after day `n` (search bounded by `fuel`). -/
def nextWorkingN (holiday : Nat → Bool) (n : Nat) : Nat → Nat
  | 0 => n + 1
  | fuel + 1 => if isWorkingDayN holiday (n + 1) then n + 1 else nextWorkingN holiday (n + 1) fuel

def addWorkingDaysN (holiday : Nat → Bool) (n : Nat) : Nat → Nat
  | 0 => n
  | k + 1 => nextWorkingN holiday (addWorkingDaysN holiday n k) 366

/-- The `k`-th working day after `t`. -/
def addWorkingDays (holiday : Date → Bool) (t : Date) (k : Nat) : Date :=
  Date.ofDays (addWorkingDaysN (fun n => holiday (Date.ofDays n)) t.toDays k)

def noHolidays : Date → Bool := fun _ => false

/-! ## Elections (arts. 46, 47, 51) -/

/-- Source: Lei 126/2015 [anexo2] art. 46 n.º 1 (vigor 1900-01-01). Candidacies verified in the five days
following the close of the filing period. -/
def verificationTimely (close verified : Date) : Prop :=
  close.toDays < verified.toDays ∧ verified.toDays ≤ close.toDays + 5

/-- Source: Lei 126/2015 [anexo2] art. 46 n.º 2 (vigor 1900-01-01). The first subscriber, once notified, has
three working days to cure irregularities. -/
def cureDeadline (holiday : Date → Bool) (notified : Date) : Date := addWorkingDays holiday notified 3

inductive CandidacyOutcome | accepted | rejected
  deriving DecidableEq, Repr

/-- Source: Lei 126/2015 [anexo2] art. 46 n.ºs 2–3 (vigor 1900-01-01). An irregular candidacy not cured by the
deadline is rejected; the rejection is due within 24 hours after the deadline. -/
def candidacyOutcome (irregular curedInTime : Bool) : CandidacyOutcome :=
  if irregular && !curedInTime then .rejected else .accepted

def rejectionTimely (hoursAfterCureDeadline : Nat) : Prop := hoursAfterCureDeadline ≤ 24

/-- Notified on Friday 15 October 2027 (no holidays), the cure period ends on Wednesday 20 October. -/
theorem cure_spans_weekend : cureDeadline noHolidays ⟨2027, 10, 15⟩ = ⟨2027, 10, 20⟩ := by decide

/-- Source: Lei 126/2015 [anexo2] art. 47 n.º 2 (vigor 1900-01-01). Ballots and lists sent to every voter at
least one week before the election date (and available at the polling stations). -/
def ballotsTimely (sent election : Date) (availableAtPolls : Bool) : Prop :=
  sent.toDays + 7 ≤ election.toDays ∧ availableAtPolls = true

/-- Source: Lei 126/2015 [anexo2] art. 51 n.º 1 (vigor 1900-01-01). Complaints to the polling station are decided
by the close of the assembly. -/
def complaintDecidedInTime (decidedBeforeClose : Bool) : Prop := decidedBeforeClose = true

/-- Source: Lei 126/2015 [anexo2] art. 51 n.º 2 (vigor 1900-01-01). The comissão eleitoral decides the appeal
within 48 hours and before the final count; the decision is notified in writing and posted. -/
def ceAppealDecisionOk (hours : Nat) (beforeFinalCount notifiedAndPosted : Bool) : Prop :=
  hours ≤ 48 ∧ beforeFinalCount = true ∧ notifiedAndPosted = true

/-- Source: Lei 126/2015 [anexo2] art. 51 n.º 3 (vigor 1900-01-01). Appeal to the conselho jurisdicional within
three working days of posting of the comissão eleitoral's decision. -/
def cjAppealTimely (holiday : Date → Bool) (posted lodged : Date) : Prop :=
  posted.toDays ≤ lodged.toDays ∧ lodged.toDays ≤ (addWorkingDays holiday posted 3).toDays

/-- Source: Lei 126/2015 [anexo2] art. 51 n.º 4 (vigor 1900-01-01). The conselho jurisdicional decides in the
eight days following (counted here from the appeal). -/
def cjDecisionTimely (lodged decided : Date) : Prop := decided.toDays ≤ lodged.toDays + 8

/-! ## Referendum (art. 52) -/

/-- Absolute majority of a body of `n` members. Source: Lei 126/2015 [anexo2] art. 52 n.º 1 (vigor
2024-03-01) (referendum); Lei 126/2015 [anexo2] art. 58 n.º 4 (vigor 1900-01-01) (quotas and fees). -/
def absMaj (n f : Nat) : Prop := 2 * f > n

inductive RefMatter
  | conselhoGeral | bastonario | direcao | financial | disciplinary | dissolution | other
  deriving DecidableEq, Repr

/-- Source: Lei 126/2015 [anexo2] art. 52 n.ºs 1–2 (vigor 2024-03-01). Questions that may be put to a
referendum: competences of the conselho geral, bastonário or direção, except financial or disciplinary
questions; dissolution must be. -/
def mayBeSubmitted : RefMatter → Bool
  | .conselhoGeral | .bastonario | .direcao | .dissolution => true
  | _ => false

def mandatoryReferendum (m : RefMatter) : Bool := m == .dissolution

/-- Source: Lei 126/2015 [anexo2] art. 52 n.º 1 (vigor 2024-03-01). Convocation: proposal of the bastonário,
deliberation of the conselho geral (`n` members, `f` for) by absolute majority, admissible matter. -/
def referendumConvened (bastonarioProposal : Bool) (n f : Nat) (m : RefMatter) : Prop :=
  bastonarioProposal = true ∧ absMaj n f ∧ mayBeSubmitted m = true

/-- Source: Lei 126/2015 [anexo2] art. 52 n.º 5 (vigor 2024-03-01). Binding if more than half of the members
vote, or the proposal gets more than 66 % of the votes with participation above 40 %. -/
def binding (members voters yes : Nat) : Prop :=
  2 * voters > members ∨ (100 * yes > 66 * voters ∧ 100 * voters > 40 * members)

/-- Art. 52 n.º 5 is exactly the framework rule (Lei 2/2013 art. 21 n.º 5, `Ordens.binding`). -/
theorem binding_matches_framework (m v y : Nat) : binding m v y ↔ Ordens.binding m v y := Iff.rfl

inductive Verifier | conselhoJurisdicional | conselhoSupervisao
  deriving DecidableEq, Repr

/-- Source: Lei 126/2015 [anexo2] art. 52 n.º 3 (vigor 2024-03-01); Lei 126/2015 [anexo2] art. 28 e) (vigor
2024-03-01). The prior conformity check is done by the conselho jurisdicional, on pain of nullity. -/
def estatutoVerifier : Verifier := .conselhoJurisdicional

/-- Source: Lei 2/2013 [corpo] art. 21 n.º 4 (vigor 2023-04-27) and art. 15 n.º 2 c) (vigor 2023-04-27); Lei
126/2015 [anexo2] art. 29-A n.º 1 (vigor 2024-03-01). The framework requires the check by the supervisory
organ, which in this Estatuto is the conselho de supervisão. -/
def frameworkVerifier : Verifier := .conselhoSupervisao

def validUnderEstatuto (checks : List Verifier) : Bool := checks.contains estatutoVerifier
def lawfulUnderFramework (checks : List Verifier) : Bool := checks.contains frameworkVerifier

/-- Finding that depends on the reading: no single conformity check meets the letter of both art. 52
n.º 3 and Lei 2/2013 art. 21 n.º 4. If Lei 2/2013 prevails (its art. 52 n.º 1), its own check is
enough. -/
theorem referendum_single_check_conflict (v : Verifier) :
    ¬ (validUnderEstatuto [v] = true ∧ lawfulUnderFramework [v] = true) := by
  cases v <;> decide

theorem referendum_double_check_ok :
    validUnderEstatuto [.conselhoJurisdicional, .conselhoSupervisao] = true ∧
    lawfulUnderFramework [.conselhoJurisdicional, .conselhoSupervisao] = true := by decide

/-! ## Report and fees (arts. 53, 58) -/

/-- Source: Lei 126/2015 [anexo2] art. 53 n.º 1 (vigor 1900-01-01). The annual report reaches the Assembleia
da República and the Government by 31 March of each year. -/
def reportTimely (y : Nat) (presented : Date) : Prop := presented ≤ (⟨y, 3, 31⟩ : Date)

/-- Source: Lei 126/2015 [anexo2] art. 58 n.ºs 3–4 (vigor 1900-01-01). Quotas and fees are set by the
conselho geral by absolute majority on a direção proposal; fees must be proportionate. -/
def feeDeliberationValid (direcaoProposal proportionate : Bool) (n f : Nat) : Prop :=
  direcaoProposal = true ∧ proportionate = true ∧ absMaj n f

/-! ## Inscription and rehabilitation (arts. 62, 108) -/

inductive Qualification
  | ptDegree | foreignWithEquivalence | foreignNoEquivalence | euRecognised | none
  deriving DecidableEq, Repr

/-- Source: Lei 126/2015 [anexo2] art. 62 n.º 1 a)–c) (vigor 2024-03-01). Academic routes: Portuguese
licenciatura in nutrition/dietetics, a foreign degree with equivalence, or EU/EEA recognition (art. 72). -/
def academicOk : Qualification → Bool
  | .ptDegree | .foreignWithEquivalence | .euRecognised => true
  | _ => false

/-- Fifth anniversary of a date. -/
def anniversary5 (t : Date) : Date := ⟨t.y + 5, t.m, t.d⟩

/-- Source: Lei 126/2015 [anexo2] art. 62 n.ºs 5–6 (vigor 2024-03-01). The only grounds to refuse inscription
(which may be sought at any time): lack of the academic route, or an expulsion whose final decision is less than
five years old. -/
def refusalAllowed (q : Qualification) (expulsionFinal : Option Date) (application : Date) : Bool :=
  !academicOk q ||
    match expulsionFinal with
    | none => false
    | some e => decide (application < anniversary5 e)

/-- Source: Lei 126/2015 [anexo2] art. 62 n.º 7 (vigor 2024-03-01). Exceptional transitional title by
ministerial order for third-country training recognised by an EU Member State. -/
def transitionalTitle (ministerialOrder recognisedByEUState : Bool) : Bool :=
  ministerialOrder && recognisedByEUState

/-- Source: Lei 126/2015 [anexo2] art. 108 n.º 1 (vigor 2024-03-01). Rehabilitation of an expelled member:
more than five years since the final decision, and good conduct. -/
def rehabilitationAdmissible (expulsionFinal application : Date) (goodConduct : Bool) : Prop :=
  anniversary5 expulsionFinal < application ∧ goodConduct = true

/-- Note: whenever rehabilitation is admissible, inscription can no longer be refused (for a qualified person). -/
theorem rehabilitation_implies_reinscription (e app : Date) (gc : Bool) (q : Qualification)
    (hq : academicOk q = true) (h : rehabilitationAdmissible e app gc) :
    refusalAllowed q (some e) app = false := by
  unfold rehabilitationAdmissible at h
  have h1 := h.1
  simp only [refusalAllowed, hq, Bool.not_true, Bool.false_or, decide_eq_false_iff_not]
  show ¬ (app.key < (anniversary5 e).key)
  have : (anniversary5 e).key < app.key := h1
  omega

/-- Note: on the fifth anniversary, re-inscription cannot be refused although rehabilitation is not yet
admissible, whatever the conduct. -/
theorem reinscription_on_anniversary (e : Date) (gc : Bool) :
    refusalAllowed .ptDegree (some e) (anniversary5 e) = false ∧
    ¬ rehabilitationAdmissible e (anniversary5 e) gc := by
  refine ⟨?_, ?_⟩
  · simp only [refusalAllowed, academicOk, Bool.not_true, Bool.false_or, decide_eq_false_iff_not]
    show ¬ ((anniversary5 e).key < (anniversary5 e).key)
    omega
  · intro ⟨h, _⟩
    have : (anniversary5 e).key < (anniversary5 e).key := h
    omega

/-! ## Stage (arts. 64, 65-A, 66, 67, 69) -/

/-- `k` months after `t` (day clamped to the end of the month). -/
def addMonths (t : Date) (k : Nat) : Date :=
  let idx := t.m - 1 + k
  let y := t.y + idx / 12
  let m := idx % 12 + 1
  ⟨y, m, min t.d (Date.daysInMonth y m)⟩

inductive StageMode | realWork | formative
  deriving DecidableEq, Repr

/-- Source: Lei 126/2015 [anexo2] art. 64 n.ºs 2 and 6 (vigor 2024-03-01). Either mode lasts six months, counted
from the inscription. -/
def stageEnd (_mode : StageMode) (inscription : Date) : Date := addMonths inscription 6

/-- Source: Lei 126/2015 [anexo2] art. 64 n.ºs 1, 4 and 6 (vigor 2024-03-01). A stage counts when it lasted six
months (excluding suspensions), included the mandatory deontology seminar, and was guided by a nutricionista with
at least five years of practice (real work) or avoided overlap with the degree curriculum (formative period). -/
def stageCompleted (mode : StageMode) (monthsDone : Nat) (deontologySeminar : Bool)
    (orientadorYears : Nat) (noOverlap : Bool) : Prop :=
  6 ≤ monthsDone ∧ deontologySeminar = true ∧
    match mode with
    | .realWork => 5 ≤ orientadorYears
    | .formative => noOverlap = true

theorem stage_end_example : stageEnd .realWork ⟨2025, 8, 31⟩ = ⟨2026, 2, 28⟩ := by decide

/-- Source: Lei 126/2015 [anexo2] art. 65-A n.ºs 1–2 (vigor 2024-03-01). Stage pay not below RMMG + 25 %
whenever the stage involves work, which is presumed unless rebutted (same test as `Ordens.stagePayOk`). -/
def stagePayOk (workRebutted : Bool) (rmmg pay : Cents) : Prop :=
  workRebutted = false → Ordens.stagePayOk rmmg pay

/-- Source: Lei 126/2015 [anexo2] art. 66 n.º 2 (vigor 2024-03-01). Orientador: effective member in full
rights, with at least five years of experience and a deontology seminar of the Ordem. -/
def orientadorEligible (effective fullRights : Bool) (years : Nat) (seminar : Bool) : Prop :=
  effective = true ∧ fullRights = true ∧ 5 ≤ years ∧ seminar = true

/-- Source: Lei 126/2015 [anexo2] art. 67 (vigor 1900-01-01). Stage suspension for justified reasons, with the
expected duration indicated; at most six months in total (consecutive or not), extendable for illness, pregnancy,
maternity or paternity when requested and the need is shown. -/
def stageSuspensionOk (justified durationIndicated : Bool) (periods : List Nat)
    (protectedCause extensionRequested needShown : Bool) : Prop :=
  justified = true ∧ durationIndicated = true ∧
    (Ordens.sumL periods ≤ 6 ∨ (protectedCause = true ∧ extensionRequested = true ∧ needShown = true))

/-- Source: Lei 126/2015 [anexo2] art. 69 n.º 2 (vigor 2024-03-01). Independent jury of three including both
external personalities and effective members with five years of practice. -/
def juryOk (externals members : Nat) : Prop := externals + members = 3 ∧ 1 ≤ externals ∧ 1 ≤ members

/-- With the orientador on the jury (art. 66 n.º 3 e)), at most one further inscribed member sits. -/
theorem jury_with_orientador (ext mem : Nat) (h : juryOk ext mem) : mem - 1 ≤ 1 := by
  unfold juryOk at h; omega

inductive NextStep
  | title
  | retake (withinDays : Nat) (mainTest deontology : Bool)
  | extendStage (months : Nat) (deontologyToo : Bool)
  deriving DecidableEq, Repr

/-- Source: Lei 126/2015 [anexo2] art. 69 n.ºs 1, 3–6 (vigor 2024-03-01). Result of the habilitation exams
(`mainPass`: report appraisal, or final exam of the formative period; `deontPass`: deontology test). Failing the
report means six more months of stage and a new test (deontology retaken on the same date if also failed);
failing only deontology, or any test of the formative route, means a retake within 30 days. -/
def nextStep : StageMode → Bool → Bool → NextStep
  | _, true, true => .title
  | .realWork, false, d => .extendStage 6 (!d)
  | .realWork, true, false => .retake 30 false true
  | .formative, m, d => .retake 30 (!m) (!d)

theorem formative_never_extends (m d : Bool) (k : Nat) (b : Bool) :
    nextStep .formative m d ≠ .extendStage k b := by
  cases m <;> cases d <;> simp [nextStep]

/-! ## EU professionals and organisations (arts. 72, 76) -/

/-- Source: Lei 126/2015 [anexo2] art. 72 n.ºs 2–3 (vigor 2024-03-01). The professional organisation is
identified in the recognition request, or, if the fact arises after the request, within 60 days. -/
def organisationIdentifiedTimely (request fact identified : Date) : Prop :=
  if fact ≤ request then identified ≤ request
  else identified.toDays ≤ fact.toDays + 60

/-- Source: Lei 126/2015 [anexo2] art. 76 n.ºs 1–2 (vigor 2024-03-01). A permanent representation of an EU/EEA
organisation of professionals equated to nutricionistas, formed under commercial law, is equated to a
professional company if the professionals (and qualifying organisations) hold most of the voting capital, or,
without share capital, most of the voting rights. -/
def equatedToProfessionalCompany (euEea commercialLaw hasCapital : Bool)
    (qualifyingVotingCapital totalVotingCapital qualifyingVotes totalVotes : Nat) : Prop :=
  euEea = true ∧ commercialLaw = true ∧
    (if hasCapital then 2 * qualifyingVotingCapital > totalVotingCapital
     else 2 * qualifyingVotes > totalVotes)

/-! ## Unpaid contributions (art. 78 n.º 2) -/

/-- Source: Lei 126/2015 [anexo2] art. 78 n.º 2 (vigor 1900-01-01). More than six months of unpaid
contributions, after prior notice, bar participation in the Ordem's institutional life and its services while
the arrears last. -/
def institutionalImpediment (unpaidSince today : Date) (priorNotice stillUnpaid : Bool) : Prop :=
  Law.Prazos.addMonths unpaidSince 6 < today ∧ priorNotice = true ∧ stillUnpaid = true

/-! ## Disciplinary sanctions (arts. 90, 92, 94, 97, 99) -/

/-- Source: Lei 126/2015 [anexo2] art. 90 n.º 1 (vigor 1900-01-01). a) advertência; b) repreensão registada;
c) multa; d) suspension of rights in the Ordem ≤ 2 years; e) suspension of practice ≤ 2 years; f) expulsão. -/
inductive Sanction
  | advertencia | repreensao | multa (c : Cents) | suspDireitos (m : Nat) | suspExercicio (m : Nat) | expulsao

/-- Source: Lei 126/2015 [anexo2] art. 90 n.ºs 1 d)–e) and 4 (vigor 1900-01-01). Fine of 1 to 10 IAS (`ias` a
parameter); suspensions up to 24 months. -/
def Sanction.valid (ias : Cents) : Sanction → Prop
  | .multa c => ias ≤ c ∧ c ≤ 10 * ias
  | .suspDireitos m => 1 ≤ m ∧ m ≤ 24
  | .suspExercicio m => 1 ≤ m ∧ m ≤ 24
  | _ => True

def Sanction.rank : Sanction → Nat
  | .advertencia => 0 | .repreensao => 1 | .multa _ => 2 | .suspDireitos _ => 3
  | .suspExercicio _ => 4 | .expulsao => 5

/-- Facts that select the sanction (art. 90 n.ºs 2–7). -/
structure Facts where
  culpaLeve : Bool
  seriousHarm : Bool
  negligenciaGrave : Bool
  withoutGravity : Bool
  reincidenceOfLight : Bool
  grave : Bool
  /-- the quotas and fees are culpably unpaid since this day; `none`, no default -/
  culpableUnpaidSince : Option Date
  today : Date
  gravelyAffectsProfession : Bool
  veryGrave : Bool
  lifeIntegrityHonourProperty : Bool

/-- Source: Lei 126/2015 [anexo2] art. 90 n.º 5 (vigor 1900-01-01). Suspension of rights for culpable
non-payment of quotas and fees for more than one year. -/
def quotaSuspension (culpable : Bool) (unpaidSince today : Date) : Prop :=
  culpable = true ∧ Law.Prazos.addMonths unpaidSince 12 < today

/-- Source: Lei 126/2015 [anexo2] art. 90 n.ºs 2–7 (vigor 1900-01-01). Which sanction (by rank) the facts
make applicable. -/
def applicable (f : Facts) : Nat → Prop
  | 0 => f.culpaLeve = true ∧ f.seriousHarm = false
  | 1 => f.negligenciaGrave = true ∨ f.withoutGravity = true ∨ f.reincidenceOfLight = true
  | 2 => f.grave = true
  | 3 => ∃ d, f.culpableUnpaidSince = some d ∧ quotaSuspension true d f.today
  | 4 => f.gravelyAffectsProfession = true
  | 5 => f.veryGrave = true ∧ f.lifeIntegrityHonourProperty = true
  | _ => False

/-- Art. 90 n.º 5 coincides with Lei 2/2013 art. 18 n.º 4 (`Ordens.lappQuotaSusp`). -/
theorem quota_suspension_matches_framework (c : Bool) (s t : Date) :
    quotaSuspension c s t ↔ Ordens.lappQuotaSusp c s t := Iff.rfl

/-- Unpaid since 10 January 2025: art. 78 n.º 2 bars institutional participation from 11 July on,
when only six months are complete, and up to 10 January 2026 no sanction is available yet. -/
theorem impediment_before_sanction :
    ¬ institutionalImpediment ⟨2025, 1, 10⟩ ⟨2025, 7, 10⟩ true true ∧
    institutionalImpediment ⟨2025, 1, 10⟩ ⟨2025, 7, 11⟩ true true ∧
    ¬ quotaSuspension true ⟨2025, 1, 10⟩ ⟨2026, 1, 10⟩ := by
  unfold institutionalImpediment quotaSuspension
  decide

/-- Source: Lei 126/2015 [anexo2] art. 90 n.ºs 8–9 (vigor 1900-01-01). For providers in free provision of
services, e) and f) take the form of temporary or definitive interdiction; serving a sanction for an omission
does not discharge the duty if still possible. -/
inductive ServedAs | asListed | temporaryInterdiction | definitiveInterdiction
  deriving DecidableEq, Repr

def servedAs (freeProvision : Bool) : Sanction → ServedAs
  | .suspExercicio _ => if freeProvision then .temporaryInterdiction else .asListed
  | .expulsao => if freeProvision then .definitiveInterdiction else .asListed
  | _ => .asListed

def dutyStillOwed (omission stillPossible : Bool) : Bool := omission && stillPossible

/-- Source: Lei 126/2015 [anexo2] art. 92 (vigor 1900-01-01). Accessory sanctions only with a sanction more
severe than repreensão registada: removal from office (if holding one) and ineligibility up to 15 years. -/
def accessoryRemovalOk (main : Sanction) (holdsOffice : Bool) : Prop :=
  main.rank > 1 ∧ holdsOffice = true

def accessoryIneligibilityOk (main : Sanction) (months : Nat) : Prop :=
  main.rank > 1 ∧ months ≤ 180

/-- Source: Lei 126/2015 [anexo2] art. 94 n.ºs 1–2 (vigor 1900-01-01). Advertência, repreensão registada and
suspension may be suspended: 6 to 24 months for the first two, 12 to 36 months for suspension. -/
def suspensionOfSanctionOk (justified : Bool) : Sanction → Nat → Prop
  | .advertencia, p | .repreensao, p => justified = true ∧ 6 ≤ p ∧ p ≤ 24
  | .suspDireitos _, p | .suspExercicio _, p => justified = true ∧ 12 ≤ p ∧ p ≤ 36
  | _, _ => False

/-- Source: Lei 126/2015 [anexo2] art. 94 n.º 3 (vigor 1900-01-01). The suspension ceases on a conviction in
new disciplinary proceedings. -/
def suspensionOfSanctionCeases (newConviction : Bool) : Bool := newConviction

theorem fine_and_expulsion_not_suspendable (c : Cents) (b : Bool) (p : Nat) :
    ¬ suspensionOfSanctionOk b (.multa c) p ∧ ¬ suspensionOfSanctionOk b .expulsao p := by
  simp [suspensionOfSanctionOk]

theorem suspension_of_sanction_exceeds_sanction :
    (Sanction.suspExercicio 1).valid 0 ∧ suspensionOfSanctionOk true (.suspExercicio 1) 12 ∧
    ¬ suspensionOfSanctionOk true (.suspExercicio 24) 11 := by
  simp [Sanction.valid, suspensionOfSanctionOk]

/-- Source: Lei 126/2015 [anexo2] art. 97 n.º 1 (vigor 1900-01-01). A fine is paid within 30 days of the start
of the sanction's effects. -/
def fineDue (effectsStart : Date) : Date := effectsStart.addDays 30

/-- Source: Lei 126/2015 [anexo2] art. 97 n.ºs 2–3 (vigor 1900-01-01). After the deadline, unpaid, the
inscription is suspended by decision of the disciplinary organ, until the amount is paid. -/
def suspendedForFine (effectsStart today : Date) (paid decided : Bool) : Prop :=
  (fineDue effectsStart).toDays < today.toDays ∧ paid = false ∧ decided = true

/-- Source: Lei 126/2015 [anexo2] art. 99 (vigor 1900-01-01). Prescription of sanctions, in months from the
decision becoming final: repreensão 1, multa 3, suspensions 6, expulsão 12; advertência not listed. -/
def sanctionPrescription : Sanction → Option Nat
  | .advertencia => none
  | .repreensao => some 1
  | .multa _ => some 3
  | .suspDireitos _ | .suspExercicio _ => some 6
  | .expulsao => some 12

theorem advertencia_no_prescription :
    sanctionPrescription .advertencia = none ∧
    ∀ s : Sanction, 0 < s.rank → (sanctionPrescription s).isSome := by
  refine ⟨rfl, ?_⟩
  intro s h; cases s <;> simp_all [Sanction.rank, sanctionPrescription]

theorem prescription_monotone (s t : Sanction) (p q : Nat) (h : s.rank ≤ t.rank)
    (hp : sanctionPrescription s = some p) (hq : sanctionPrescription t = some q) : p ≤ q := by
  cases s <;> cases t <;> simp_all [Sanction.rank, sanctionPrescription] <;> omega

/-- OSAE analogue of each sanction (suspension of rights ↦ suspension). -/
def toOsae : Sanction → Ordens.OsaeSanction
  | .advertencia => .adv | .repreensao => .repreensao | .multa c => .multa c
  | .suspDireitos m | .suspExercicio m => .susp m | .expulsao => .interdicao

theorem prescription_shorter_than_osae (s : Sanction) (p : Nat) (h : sanctionPrescription s = some p) :
    p < Ordens.osaeSanctionPrescription (toOsae s) := by
  cases s <;> simp_all [sanctionPrescription, Ordens.osaeSanctionPrescription, toOsae] <;> omega

/-! ## Graduation (art. 91) -/

/-- Source: Lei 126/2015 [anexo2] art. 91 n.º 2 a) (vigor 1900-01-01). Mitigating: more than five years of
effective practice without infraction and with exemplary conduct (other mitigating facts are inputs). -/
def mitigating (yearsCleanPractice : Nat) (exemplary repaired confessed provoked duty : Bool) : Bool :=
  (decide (yearsCleanPractice > 5) && exemplary) || repaired || confessed || provoked || duty

/-- Source: Lei 126/2015 [anexo2] art. 91 n.º 4 (vigor 1900-01-01). Reincidence (strict reading): the same kind
of duty violated, after the end of serving the earlier sanction and before three years have elapsed. Times in
months. -/
def reincidence (sameDuty : Bool) (end1 t2 : Nat) : Prop := sameDuty = true ∧ end1 ≤ t2 ∧ t2 < end1 + 36

/-- Source: Lei 126/2015 [anexo2] art. 91 n.º 4 (vigor 1900-01-01). Broad reading: any time before the end of
serving + 3 years. -/
def reincidenceBroad (sameDuty : Bool) (end1 t2 : Nat) : Prop := sameDuty = true ∧ t2 < end1 + 36

/-- Source: Lei 126/2015 [anexo2] art. 91 n.º 5 (vigor 1900-01-01). Accumulation: same occasion, or the new
infraction committed before the earlier one was punished. -/
def accumulation (sameOccasion : Bool) (punished1 t2 : Nat) : Prop := sameOccasion = true ∨ t2 < punished1

theorem reincidence_serving_gap (punished1 end1 t2 : Nat) (h1 : punished1 ≤ t2) (h2 : t2 < end1) :
    ¬ reincidence true end1 t2 ∧ ¬ accumulation false punished1 t2 ∧ reincidenceBroad true end1 t2 := by
  unfold reincidence accumulation reincidenceBroad; simp only [true_and, Bool.false_eq_true, false_or]
  omega

/-! ## Prescription of proceedings (art. 84) -/

inductive InfractionKind | instantaneous | continued | permanent
  deriving DecidableEq, Repr

/-- Source: Lei 126/2015 [anexo2] art. 84 n.ºs 1, 3–4 (vigor 1900-01-01). Start of the term: the practice
(instantaneous), the last act (continued), the end of consummation (permanent). -/
def termStart : InfractionKind → Nat → Nat → Nat → Nat
  | .instantaneous, p, _, _ => p
  | .continued, _, l, _ => l
  | .permanent, _, _, c => c

/-- Source: Lei 126/2015 [anexo2] art. 84 n.ºs 1–2 (vigor 1900-01-01). Five years, or the longer criminal
term. -/
def procTerm (crimeTerm : Nat) : Nat := max 60 crimeTerm

/-- Source: Lei 126/2015 [anexo2] art. 84 n.ºs 5–8 (vigor 1900-01-01). The proceeding has prescribed at month
`t` if it was not opened within a year of knowledge, or if the term (restarted at the notice of instauração and
of accusation, extended by suspension months) ran out. -/
def prescribedAt (crimeTerm start known : Nat) (inst acc : Option Nat) (susp t : Nat) : Prop :=
  (match inst with
   | none => known + 12 < t
   | some i => known + 12 < i) ∨
  max start (max (inst.getD 0) (acc.getD 0)) + procTerm crimeTerm + susp < t

/-- The one-year rule bites long before the five-year term. -/
theorem knowledge_year_bites : prescribedAt 0 0 0 none none 0 13 := by
  unfold prescribedAt; simp

/-- With both interruptions made in time and no criminal term, the proceeding cannot last beyond 15 years plus
the suspension. -/
theorem proc_horizon (start known i a s t : Nat) (hi : i ≤ start + 60) (ha : a ≤ i + 60) (hai : i ≤ a)
    (hsi : start ≤ i) (ht : start + 180 + s < t) :
    prescribedAt 0 start known (some i) (some a) s t := by
  unfold prescribedAt procTerm
  right; simp only [Option.getD]; omega

/-! ## Preventive suspension (art. 104) -/

/-- Source: Lei 126/2015 [anexo2] art. 27 n.º 1 (vigor 2024-03-01). The conselho jurisdicional has five or seven
members. -/
def cjSizeOk (n : Nat) : Prop := n = 5 ∨ n = 7

/-- Source: Lei 126/2015 [anexo2] art. 104 (vigor 2024-03-01). After hearing (or non-appearance), by two thirds
of the CJ members, only on indications of an infraction punishable with e) or f), for at most three months. -/
def preventiveOrdered (heardOrAbsent : Bool) (cjMembers f : Nat) (indicated : Sanction) (months : Nat) : Prop :=
  heardOrAbsent = true ∧ 3 * f ≥ 2 * cjMembers ∧ 4 ≤ indicated.rank ∧ months ≤ 3

/-- Source: Lei 126/2015 [anexo2] art. 104 n.º 3 (vigor 2024-03-01). The preventive suspension is deducted
from a suspension sanction. -/
def remainingSuspension (sanctionMonths preventiveMonths : Nat) : Nat := sanctionMonths - preventiveMonths

theorem cj_two_thirds (n f : Nat) (hn : cjSizeOk n) :
    3 * f ≥ 2 * n ↔ (if n = 5 then 4 else 5) ≤ f := by
  unfold cjSizeOk at hn; rcases hn with rfl | rfl <;> simp <;> omega

theorem preventive_cap_matches_oroc (b : Bool) (n f : Nat) (s : Sanction) (m : Nat)
    (h : preventiveOrdered b n f s m) : Ordens.orocPreventiveOk m := by
  unfold preventiveOrdered at h; unfold Ordens.orocPreventiveOk; omega

end Law.Acts.Lei_126_2015.P016
