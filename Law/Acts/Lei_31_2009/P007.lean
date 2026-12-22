import Law.Common
import Law.Urbanismo.RJUE

/-!
# Lei 31/2009 — qualification and duties of project authors, works directors and works supervisors, batch 007

## Articles formalized (all [decreto])
9 (duties of the project coordinator: 5-working-day notice of cessation, 60-day assistance tail),
12 (duties of project authors: same notice and tail, n.º 2 f)–g)), 14 (duties of the works director:
notice of cessation, assistance requests with/without a mandatory works supervisor), 16 (duties of the
works supervisor: notice, assistance requests, n.º 2 incompatibility), 24-B (coima 500 € – 8 350,40 €,
negligence and attempt), 25 (transitional regimes: 5-year window, 3-year extension with 180 ECTS / 3 years,
grandfathered supervisors, 3-month insurance proof, civil engineers of annex V, ATAE up to class 4),
26 (2-year window for the public owner's own staff), 27 (protocols: 2-month deadline, 2-month portaria
fallback, entry into force), 29 (entry into force: 2009-11-01, art. 27 the day after publication,
insurance three months after the art. 24 portaria).

## Modelling choices and readings
* Dates: `publication` = 2009-07-03 (DR n.º 127/2009, Série I, as shown in the DB header). Periods in
  months/years use `Law.Urbanismo.RJUE.addMonths` (CC art. 279 c)); the start day is not counted (279 b)).
* "cinco dias úteis": working day = Monday–Friday and not a holiday (holiday predicate is an input). The
  notice is timely iff fewer than five working days lie strictly between cessation and notice, i.e. it is
  given at the latest on the fifth working day after cessation.
* Assistance tail (art. 9 n.º 2, art. 12 n.º 2 g)): due from cessation while the works can lawfully
  proceed, until replacement (exclusive) and at most until day 60 counted from the notice.
* Art. 14 f): the clause "em obra relativamente à qual tenha apresentado termo de responsabilidade" is
  read as qualifying the notice to the administrative entity only.
* Art. 24-B n.º 3 + RGCO art. 18 n.º 3: special attenuation halves both limits. Attempt is modelled only
  for the intentional offence.
* Art. 25 n.º 1/3 "nos cinco anos anteriores": the prior project must fall in [2004-11-01, 2009-11-01).
* Judgment inputs ("sempre que o julgue necessário", "possa contratual ou legalmente prosseguir",
  "disposição legal em contrário") are `Bool` parameters. The portaria of art. 24 is a date parameter.

## Findings
* `portaria_deadline_after_entry`, `portaria_in_time_but_retroactive`: depends on the reading.
  Art. 27 n.º 7 has the fallback portaria approved «nos dois meses subsequentes» to the n.º 6
  deadline (2009-09-03), i.e. up to 2009-11-03 with CC art. 279 c) counting, while n.º 9 says that
  «os protocolos ou portaria previstos no presente artigo entram em vigor na data da entrada em
  vigor da presente lei» (2009-11-01, art. 29 n.º 1). Spent rule (2009).
  - n.º 9 covers the portaria whenever it is approved (`instrumentInForce`): one approved within its
    deadline on 2009-11-02 or 2009-11-03 would be in force before it existed, and between 2009-11-01
    and its approval there was no portaria to define the qualifications.
  - n.º 9 only covers the instruments approved before the law's entry into force, which enter into
    force with it. No defect. Nor is there one if n.º 9 gives a later portaria retroactive effect on
    purpose. No theorem encodes this reading.

## Notes (not findings)
* `entity_notice_differs`: the coordinator (art. 9 j)) must notify the entity of an "autorização
  administrativa" procedure; authors (art. 12 n.º 2 f)) and the supervisor (art. 16 h)) list only
  "licenciamento ou comunicação prévia". Drafting divergence; the entity learns from the coordinator.
* `tail_gap`: after day 60 an unreplaced coordinator/author owes no assistance even if works proceed —
  the cap is express ("limite máximo"). Arts. 14 and 16 have no assistance tail at all.
* `attempt_eq_negligence`: the attempted intentional offence has exactly the negligence frame.
  Art. 24-B covers only n.º 2 of art. 12, but all of arts. 9, 14 and 16, including their catch-all
  alíneas ("Cumprir os demais deveres de que seja incumbido por lei"), so any legal duty of those
  agents is also a 24-B offence (concurso with other regimes is left to the RGCO).
* `n7_window_is_n1_plus_n4`: the art. 25 n.º 7 window (2009-11-01 – 2017-11-01) is exactly the 5-year
  transitional period plus the 3-year extension of n.º 4. `n1_n4_spent`: n.ºs 1, 3, 4 are spent at the
  DB snapshot; `art26_shorter`: art. 26's window ends three years before art. 25's.

## Left out
Art. 9 n.º 1 a)–i), k), art. 12 n.º 1 and n.º 2 a)–e), h), art. 14 n.º 1 a)–c), e), g), h), art. 16
n.º 1 a)–c), e)–g), i), j) (qualitative duties, sanctioned through `sanctioned`); art. 26 n.º 2 and
art. 27 n.º 4 (references to arts. 10, 21); art. 27 n.ºs 1, 2, 5, 8 (competence, procedure).
-/

namespace Law.Acts.Lei_31_2009.P007
open Law Law.Date
open Law.Urbanismo.RJUE (addMonths)

/-! ## Art. 29 — entry into force -/

/-- Source: Lei 31/2009 [decreto] art. 29 n.º 1 (vigor 1900-01-01). Publication date (DR n.º 127/2009,
Série I, 2009-07-03), from which "dia seguinte ao da publicação" is counted. -/
def publication : Date := ⟨2009, 7, 3⟩

/-- Source: Lei 31/2009 [decreto] art. 29 n.º 1 (vigor 1900-01-01). "entra em vigor no dia 1 de Novembro
de 2009". -/
def entryIntoForce : Date := ⟨2009, 11, 1⟩

inductive Provision | art27 | insurance | other
  deriving DecidableEq, Repr

/-- Source: Lei 31/2009 [decreto] art. 29 n.ºs 1–2 (vigor 1900-01-01). First day in force: art. 27 the
day after publication; insurance rules (art. 24) three months after the portaria enters into force;
everything else 2009-11-01. -/
def inForceFrom (portaria24 : Date) : Provision → Date
  | .art27 => publication.addDays 1
  | .insurance => addMonths portaria24 3
  | .other => entryIntoForce

/-- Source: Lei 31/2009 [decreto] art. 29 n.ºs 1–2 (vigor 1900-01-01). Whether a provision is in force. -/
def inForce (portaria24 : Date) (p : Provision) (d : Date) : Bool := decide (inForceFrom portaria24 p ≤ d)

theorem art27_before_rest (p : Date) : inForceFrom p .art27 = ⟨2009, 7, 4⟩ := by
  simp only [inForceFrom]; decide +kernel

/-! ## Notice of cessation within five working days (arts. 9 j), 12 n.º 2 f), 14 f), 16 h)) -/

def isWorkingDay (hol : Date → Bool) (d : Date) : Bool := decide (d.weekday < 5) && !hol d

/-- Working days among `a+1, …, a+k`. -/
def wdIn (hol : Date → Bool) (a : Date) : Nat → Nat
  | 0 => 0
  | k + 1 => wdIn hol a k + (if isWorkingDay hol (a.addDays (k + 1)) then 1 else 0)

theorem wdIn_le (hol : Date → Bool) (a : Date) (k : Nat) : wdIn hol a k ≤ k := by
  induction k with
  | zero => simp [wdIn]
  | succ k ih => simp only [wdIn]; split <;> omega

/-- Source: Lei 31/2009 [decreto] art. 9 n.º 1 j) (vigor 2015-06-06); same period in art. 12 n.º 2 f)
(vigor 1900-01-01), art. 14 n.º 1 f) and art. 16 n.º 1 h) (vigor 2015-06-06). Notice of cessation is
timely iff given at the latest on the fifth working day after cessation. -/
def noticeTimely (hol : Date → Bool) (cess notice : Date) : Bool :=
  decide (cess.toDays ≤ notice.toDays) &&
    decide (wdIn hol cess (notice.toDays - cess.toDays - 1) < 5)

/-- Any notice within five calendar days of cessation is timely, whatever the holidays. -/
theorem notice_5_calendar_days (hol : Date → Bool) (cess notice : Date)
    (h1 : cess.toDays ≤ notice.toDays) (h2 : notice.toDays ≤ cess.toDays + 5) :
    noticeTimely hol cess notice = true := by
  have := wdIn_le hol cess (notice.toDays - cess.toDays - 1)
  simp only [noticeTimely, Bool.and_eq_true, decide_eq_true_eq]
  omega

/-- …and six calendar days can already be late: cessation on Sunday 2026-12-13, notice on Saturday
2026-12-19 (the fifth working day was Friday). -/
theorem notice_6_days_late : noticeTimely (fun _ => false) ⟨2026, 12, 13⟩ ⟨2026, 12, 19⟩ = false := by
  decide

/-- Kind of administrative procedure the works went through. -/
inductive Procedure | licenciamento | autorizacao | comunicacaoPrevia | none
  deriving DecidableEq, Repr

/-- Addressees of a cessation notice. -/
structure Recipients where
  owner : Bool
  coordinator : Bool
  authors : Bool
  supervisor : Bool
  entity : Bool
  deriving DecidableEq, Repr

/-- Source: Lei 31/2009 [decreto] art. 9 n.º 1 j) (vigor 2015-06-06). Coordinator's notice: owner,
project authors, and the entity of a licensing, administrative-authorisation or prior-notice procedure. -/
def recipients9 (p : Procedure) : Recipients :=
  ⟨true, false, true, false, p != .none⟩

/-- Source: Lei 31/2009 [decreto] art. 12 n.º 2 f) (vigor 1900-01-01). Author's notice: owner,
coordinator, and the entity of a licensing or prior-notice procedure. -/
def recipients12 (p : Procedure) : Recipients :=
  ⟨true, true, false, false, p == .licenciamento || p == .comunicacaoPrevia⟩

/-- Source: Lei 31/2009 [decreto] art. 14 n.º 1 f) (vigor 2015-06-06). Works director's notice: owner,
works supervisor, and the entity of any administrative procedure where he filed a termo de
responsabilidade. -/
def recipients14 (termoFiled : Bool) (p : Procedure) : Recipients :=
  ⟨true, false, false, true, termoFiled && p != .none⟩

/-- Source: Lei 31/2009 [decreto] art. 16 n.º 1 h) (vigor 2015-06-06). Supervisor's notice: owner and
the entity of a licensing or prior-notice procedure. -/
def recipients16 (p : Procedure) : Recipients :=
  ⟨true, false, false, false, p == .licenciamento || p == .comunicacaoPrevia⟩

/-- The entity lists differ exactly on administrative authorisation. -/
theorem entity_notice_differs (p : Procedure) :
    (recipients9 p).entity ≠ (recipients12 p).entity ↔ p = .autorizacao := by
  cases p <;> decide

theorem entity_12_eq_16 (p : Procedure) : (recipients12 p).entity = (recipients16 p).entity := rfl

/-! ## Assistance tail after cessation (art. 9 n.º 2, art. 12 n.º 2 g)) -/

/-- Source: Lei 31/2009 [decreto] art. 9 n.º 2 (vigor 2015-06-06); identical rule in art. 12 n.º 2 g)
(vigor 1900-01-01). After cessation, technical assistance is owed while the works may lawfully proceed,
until replacement and at most until day 60 counted from the notice. -/
def assistanceDue (mayProceed : Bool) (cess notice : Date) (replaced : Option Date) (d : Date) : Bool :=
  mayProceed && decide (cess ≤ d) && decide (d.toDays ≤ notice.toDays + 60) &&
    (match replaced with
     | none => true
     | some r => decide (d < r))

theorem assistance_le_60 (m : Bool) (c n : Date) (r : Option Date) (d : Date)
    (h : assistanceDue m c n r d = true) : d.toDays ≤ n.toDays + 60 := by
  simp only [assistanceDue, Bool.and_eq_true, decide_eq_true_eq] at h
  exact h.1.2

/-- Works may go on, nobody replaced the coordinator, and yet from day 61 no assistance is owed. -/
theorem tail_gap :
    assistanceDue true ⟨2026, 1, 5⟩ ⟨2026, 1, 6⟩ none ⟨2026, 3, 8⟩ = false ∧
    assistanceDue true ⟨2026, 1, 5⟩ ⟨2026, 1, 6⟩ none ⟨2026, 3, 7⟩ = true := by decide

/-! ## Assistance requests (art. 14 n.º 1 d) and n.º 2; art. 16 n.º 1 d)) -/

structure Art14Request where
  /-- may request the supervisor's intervention -/
  supervisor : Bool
  /-- may (must) request the authors' assistance -/
  authors : Bool
  /-- must notify the supervisor beforehand -/
  priorNotice : Bool
  /-- must record it in the livro de obra -/
  logBook : Bool
  deriving DecidableEq, Repr

/-- Source: Lei 31/2009 [decreto] art. 14 n.º 1 d) and n.º 2 (vigor 2015-06-06). When the works
director deems it necessary: with a mandatory supervisor, he may ask the supervisor or the authors (then
notifying the supervisor first) and logs it; without one, n.º 2 makes him ask the authors directly. -/
def art14Request (needed supervisorMandatory : Bool) : Art14Request :=
  if !needed then ⟨false, false, false, false⟩
  else if supervisorMandatory then ⟨true, true, true, true⟩
  else ⟨false, true, false, true⟩

/-- Source: Lei 31/2009 [decreto] art. 16 n.º 1 d) (vigor 2015-06-06). When necessary, the supervisor
asks the coordinator for assistance (with the authors) and logs it, as well as any request made by the
works director. Returns (request to coordinator, log entries). -/
def art16Request (needed directorRequested : Bool) : Bool × Nat :=
  (needed, (if needed then 1 else 0) + (if directorRequested then 1 else 0))

/-! ## Art. 16 n.º 2 — incompatibility of the works supervisor -/

/-- Source: Lei 31/2009 [decreto] art. 16 n.º 2 (vigor 2015-06-06). Nobody on the staff of the executing
firm (its director included) or of any other firm intervening in the works may be works supervisor,
unless a legal provision says otherwise. -/
def supervisorEligible (contraryLaw staffExecutor staffOtherFirm : Bool) : Bool :=
  contraryLaw || !(staffExecutor || staffOtherFirm)

/-- Source: Lei 31/2009 [decreto] art. 14 n.º 1 a), e) (vigor 2015-06-06). The works director directs
the executing firm's production and belongs to its staff ("empresa cujo quadro de pessoal integra"). -/
def worksDirectorInExecutorStaff : Bool := true

theorem director_cannot_supervise (other : Bool) :
    supervisorEligible false worksDirectorInExecutorStaff other = false := by
  cases other <;> rfl

/-! ## Art. 24-B — contra-ordenações -/

/-- Source: Lei 31/2009 [decreto] art. 24-B n.º 1 (vigor 2015-06-06). Frame 500 € – 8 350,40 €. -/
def coimaMin : Cents := 50000
/-- Source: Lei 31/2009 [decreto] art. 24-B n.º 1 (vigor 2015-06-06). -/
def coimaMax : Cents := 835040

/-- Duty violated, by article and número. -/
inductive Duty | art9 (n : Nat) | art12 (n : Nat) | art14 (n : Nat) | art16 (n : Nat)

/-- Source: Lei 31/2009 [decreto] art. 24-B n.º 1 a)–d) (vigor 2015-06-06). Art. 9, 14, 16 whole;
art. 12 only its n.º 2. -/
def sanctioned : Duty → Bool
  | .art12 n => n == 2
  | _ => true

inductive Offence | dolo | negligence | attempt
  deriving DecidableEq, Repr

/-- Source: DL 433/1982 [corpo] art. 18 n.º 3 (vigor 1995-10-01). Special attenuation halves both
limits. -/
def attenuate (f : Cents × Cents) : Cents × Cents := (f.1 / 2, f.2 / 2)

/-- Source: Lei 31/2009 [decreto] art. 24-B n.ºs 1–3 (vigor 2015-06-06). Frame (min, max) in cents:
negligence halves both limits; attempt gets the consummated frame specially attenuated (RGCO 18 n.º 3). -/
def frame : Offence → Cents × Cents
  | .dolo => (coimaMin, coimaMax)
  | .negligence => (coimaMin / 2, coimaMax / 2)
  | .attempt => attenuate (coimaMin, coimaMax)

theorem frame_values :
    frame .negligence = (25000, 417520) ∧ 2 * 25000 = coimaMin ∧ 2 * 417520 = coimaMax := by decide

theorem attempt_eq_negligence : frame .attempt = frame .negligence := rfl

/-- Every frame is non-empty, and the negligence frame overlaps the intentional one. -/
theorem frames_ok (o : Offence) : (frame o).1 ≤ (frame o).2 ∧ (frame .negligence).2 > (frame .dolo).1 := by
  cases o <;> decide

/-! ## Art. 25 — transitional regimes -/

/-- Source: Lei 31/2009 [decreto] art. 25 n.ºs 1, 3 (vigor 2026-01-07). End of the five-year period
counted from entry into force. -/
def transEnd : Date := addMonths entryIntoForce 60

/-- Source: Lei 31/2009 [decreto] art. 25 n.º 4 (vigor 2026-01-07). End of "os três anos seguintes". -/
def extEnd : Date := addMonths transEnd 36

/-- Source: Lei 31/2009 [decreto] art. 25 n.ºs 1, 3 (vigor 2026-01-07). Start of "nos cinco anos
anteriores" (to entry into force). -/
def priorStart : Date := ⟨2004, 11, 1⟩

theorem dates25 : transEnd = ⟨2014, 11, 1⟩ ∧ extEnd = ⟨2017, 11, 1⟩ ∧
    addMonths priorStart 60 = entryIntoForce := by decide

structure Tech25 where
  /-- qualified under arts. 2.º–5.º of Decreto 73/73 -/
  decreto73 : Bool
  /-- date of a municipally approved project (n.º 1) he drew up and signed -/
  lastProject : Option Date
  /-- date of a municipally approved project signed or work supervised (n.º 3) -/
  lastProjectOrSupervision : Option Date
  /-- ECTS credits completed by the end of the transitional period (n.º 4) -/
  credits : Nat
  /-- curricular years completed by then -/
  curricularYears : Nat
  /-- certificate from the institution where enrolled -/
  enrolledCertificate : Bool

def inPrior (o : Option Date) : Bool :=
  match o with
  | none => false
  | some p => decide (priorStart ≤ p) && decide (p < entryIntoForce)

/-- Source: Lei 31/2009 [decreto] art. 25 n.º 4 (vigor 2026-01-07). At least 180 credits or 3
curricular years, certified by the institution. -/
def extensionProof (t : Tech25) : Bool :=
  t.enrolledCertificate && (decide (180 ≤ t.credits) || decide (3 ≤ t.curricularYears))

/-- Source: Lei 31/2009 [decreto] art. 25 n.ºs 1, 4 (vigor 2026-01-07). May draw up the Decreto 73/73
projects on date `d`: within the five years with a qualifying prior project, or in the three following
years with the academic proof. -/
def mayProject (t : Tech25) (d : Date) : Bool :=
  t.decreto73 && inPrior t.lastProject &&
    ((decide (entryIntoForce ≤ d) && decide (d ≤ transEnd)) ||
     (extensionProof t && decide (transEnd < d) && decide (d ≤ extEnd)))

/-- Source: Lei 31/2009 [decreto] art. 25 n.º 2 (vigor 2026-01-07). After the period, a n.º 1 author may
still work on alterations to his own projects (no time limit). -/
def mayAlterOwn (isAuthorUnderN1 : Bool) (d : Date) : Bool := isAuthorUnderN1 && decide (transEnd < d)

/-- Source: Lei 31/2009 [decreto] art. 25 n.ºs 3, 4 (vigor 2026-01-07). May act as works supervisor on
the works he was qualified to design, same windows. -/
def maySupervise25 (t : Tech25) (d : Date) : Bool :=
  t.decreto73 && inPrior t.lastProjectOrSupervision &&
    ((decide (entryIntoForce ≤ d) && decide (d ≤ transEnd)) ||
     (extensionProof t && decide (transEnd < d) && decide (d ≤ extEnd)))

/-- n.ºs 1, 3, 4 are spent at the DB snapshot. -/
theorem n1_n4_spent (t : Tech25) (d : Date) (h : snapshot ≤ d) :
    mayProject t d = false ∧ maySupervise25 t d = false := by
  have ht : transEnd = ⟨2014, 11, 1⟩ := by decide
  have he : extEnd = ⟨2017, 11, 1⟩ := by decide
  have h1 : decide (d ≤ (⟨2014, 11, 1⟩ : Date)) = false := by
    simp only [decide_eq_false_iff_not]; intro h'
    have a : snapshot.key ≤ d.key := h
    have b : d.key ≤ Date.key ⟨2014, 11, 1⟩ := h'
    simp only [snapshot, key] at a b; omega
  have h2 : decide (d ≤ (⟨2017, 11, 1⟩ : Date)) = false := by
    simp only [decide_eq_false_iff_not]; intro h'
    have a : snapshot.key ≤ d.key := h
    have b : d.key ≤ Date.key ⟨2017, 11, 1⟩ := h'
    simp only [snapshot, key] at a b; omega
  simp only [mayProject, maySupervise25, ht, he, h1, h2, Bool.and_false, Bool.or_false]
  constructor <;> simp

/-- Source: Lei 31/2009 [decreto] art. 25 n.º 5 (vigor 2026-01-07). Grandfathered supervisor: assumed
the function and filed a termo before entry into force; may continue until the works end and the
final termo is signed. -/
def grandfathered (assumedAndFiled : Date) (worksFinished : Bool) : Bool :=
  decide (assumedAndFiled < entryIntoForce) && !worksFinished

/-- Source: Lei 31/2009 [decreto] art. 25 n.º 6 (vigor 2026-01-07). Grandfathered supervisors prove
liability insurance within three months of the art. 24 portaria's entry into force. -/
def insuranceProofDeadline (portaria24 : Date) : Date := addMonths portaria24 3

/-- The proof deadline is the very day the insurance rules start to apply (art. 29 n.º 2). -/
theorem insurance_deadline_coherent (p : Date) :
    insuranceProofDeadline p = inForceFrom p .insurance := rfl

/-- Source: Lei 31/2009 [decreto] art. 25 n.ºs 7–8 (vigor 2026-01-07). Window for the civil engineers
of annex V. -/
def n7Start : Date := ⟨2009, 11, 1⟩
/-- Source: Lei 31/2009 [decreto] art. 25 n.ºs 7–8 (vigor 2026-01-07). -/
def n7End : Date := ⟨2017, 11, 1⟩

/-- Source: Lei 31/2009 [decreto] art. 25 n.ºs 7–9 (vigor 2026-01-07). An annex-V civil engineer may draw
up the Decreto 73/73 projects (no time limit) if he signed a municipally approved architecture project
in the window, or (n.º 8) settled in another Member State in that window; he must register with IMPIC. -/
def civilEngineerMayProject (annexV : Bool) (archProject established : Option Date) (registered : Bool) :
    Bool :=
  let inW : Option Date → Bool := fun o => match o with
    | none => false
    | some x => decide (n7Start ≤ x) && decide (x ≤ n7End)
  annexV && registered && (inW archProject || inW established)

theorem n7_window_is_n1_plus_n4 : n7Start = entryIntoForce ∧ n7End = extEnd := by decide

/-- Source: Lei 31/2009 [decreto] art. 25 n.º 10 (vigor 2026-01-07). Agentes técnicos de arquitetura e
engenharia may direct or supervise works of class 4 or lower. -/
def ataeMayDirect (workClass : Nat) : Bool := decide (workClass ≤ 4)

/-! ## Art. 26 — public owner's staff -/

/-- Source: Lei 31/2009 [decreto] art. 26 n.º 1 (vigor 1900-01-01). Staff of the public owner who
performed the functions in the last two years may design/supervise public works for two years from
entry into force. -/
def art26End : Date := addMonths entryIntoForce 24

/-- Source: Lei 31/2009 [decreto] art. 26 n.º 1 (vigor 1900-01-01). -/
def art26May (ownerStaff performedLast2y : Bool) (d : Date) : Bool :=
  ownerStaff && performedLast2y && decide (entryIntoForce ≤ d) && decide (d ≤ art26End)

theorem art26_shorter : art26End = ⟨2011, 11, 1⟩ ∧ art26End < transEnd := by decide

/-! ## Art. 27 — protocols and fallback portaria -/

/-- Source: Lei 31/2009 [decreto] art. 27 n.º 6 (vigor 1900-01-01). Protocols within two months of
publication. -/
def protocolDeadline : Date := addMonths publication 2

/-- Source: Lei 31/2009 [decreto] art. 27 n.º 7 (vigor 1900-01-01). Fallback portaria within the two
following months. -/
def portariaDeadline : Date := addMonths protocolDeadline 2

inductive QualSource | protocol | portaria
  deriving DecidableEq, Repr

/-- Source: Lei 31/2009 [decreto] art. 27 n.ºs 6–7 (vigor 1900-01-01). Which instrument defines the
specific qualifications: the protocols if concluded in time, otherwise the portaria. -/
def qualSource (protocolDate : Option Date) : QualSource :=
  match protocolDate with
  | some p => if p ≤ protocolDeadline then .protocol else .portaria
  | none => .portaria

/-- Source: Lei 31/2009 [decreto] art. 27 n.º 3 c) (vigor 1900-01-01). Effective experience may be used;
mere seniority of registration may not. -/
def criterionAllowed (effectiveExperience : Bool) : Bool := effectiveExperience

/-- Source: Lei 31/2009 [decreto] art. 27 n.º 9 (vigor 1900-01-01). Protocols or portaria enter into
force on the law's entry into force, whenever adopted. -/
def instrumentInForce (_adopted : Date) : Date := entryIntoForce

theorem deadlines27 : protocolDeadline = ⟨2009, 9, 3⟩ ∧ portariaDeadline = ⟨2009, 11, 3⟩ := by decide

/-- Finding that depends on the reading: the deadline of the portaria (art. 27 n.º 7) runs past the
date on which n.º 9 makes it enter into force. If n.º 9 covers only instruments approved before that
date, or gives later ones retroactive effect on purpose, there is no defect. -/
theorem portaria_deadline_after_entry : entryIntoForce < portariaDeadline := by decide

/-- Same dependence on the reading as `portaria_deadline_after_entry`: if art. 27 n.º 9 covers a
portaria adopted on time on 2009-11-02, it would be "in force" from 2009-11-01. -/
theorem portaria_in_time_but_retroactive :
    let a : Date := ⟨2009, 11, 2⟩
    a ≤ portariaDeadline ∧ instrumentInForce a < a := by decide

end Law.Acts.Lei_31_2009.P007
