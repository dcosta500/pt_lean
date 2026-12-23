import Law.Common
import Law.Prazos.Counting

/-!
# Lei 33/2010 (vigilância electrónica): scope, consent, duties, start and end of execution, reports, data

## Articles formalized
Lei 33/2010 [corpo] art. 1 (the six monitored measures), 4 (consent of the arguido/condenado and of cohabitants),
6 (duties, incl. the 3-working-day notice of e)), 8 (start within 48 hours), 12 (communications and capture after an
unlawful absence), 15 (deadlines for ending the surveillance), 17 and 18 (quarterly reports and quarterly
re-examination of the coercive measure), 19 (prior information in 7 working days, installation in 48 hours), 20
(social reintegration plan), 21 and 25 (periodic reports for the prison sentence at home and the adaptation to
parole), 22 (health absences in the modified execution), 28-A (fire-risk home detention), 32 and 33 (retention,
archive and destruction of data), 38 (entry into force).

## Modelling choices and readings
* Day numbers are `Date.toDays` values; working days ("dias úteis") use `addC C.biz` of `Law.Prazos.Counting` over a
  calendar parameter `C`. Hour-based periods (48 h, 24 h) are absolute hour counts (`day * 24 + hour`).
* "até cinco dias úteis antes" (art. 17, 21, 25) and "com pelo menos três dias úteis de antecedência" (art. 6 e)):
  they count back from the target day. The act on day `r` is in time when there are 5 (3) working
  days from `r`, which counts, to the eve of the target day.
* Art. 4 n.º 4 "maiores de 16 anos": with ages in completed years, a cohabitant aged 16 or more must consent.
  Art. 4 n.º 7 dispenses only "o disposto no n.º 1" (the arguido's own consent); the cohabitants' consent (n.º 4)
  remains required (`no_discernment_still_needs_cohabitants`).
* Art. 18 "de três em três meses": counted from the decision, k-th re-examination = decision + 3k months
  (`addMonths`). Art. 17 report k is due 5 working days before re-examination k.
* Art. 20 n.º 2 and art. 21 use the same threshold "superior a seis meses", read on the dates of the sentence:
  the end is after start + 6 months. The age "não tiver ainda completado 21 anos" is taken at the start of execution.
  The 30 days of n.º 3 have no stated trigger; the trigger day is an input.
* Art. 21/25 "a meio": the report is due by the midpoint day `start + (end − start)/2`. A periodicity set by the
  judge replaces the statutory schedule (`none`).
* Art. 32/33: data stay in the system during execution and up to 18 months after the end, then go to the archive,
  and are destroyed 3 years (36 months) after the extinction of the sentence / end of the measure. For data of a
  coercive measure (a Bool input), a final archiving, non-pronúncia or acquittal eliminates them at once (n.º 3).
* Art. 38: "30 dias após a sua publicação" read as publication day + 30 (start day excluded); publication date
  2010-09-02 is the one shown in the DB header of the act.
* Judgment facts (danger to the victim, discernment, serious illness, fire-risk months) are `Bool` inputs.

## Notes (not findings)
* Art. 15 n.º 1 covers alínea a), n.º 2 alíneas b)–d) of art. 1; for alíneas e) and f) (added later) no deadline for
  ending the surveillance is set unless the person goes to prison (n.º 3–4) (`termo_no_rule_e_f`). A gap in timing
  only; it removes no rule.
* Art. 15 n.º 1 "até às 24 horas do dia em que é recebida": the window shrinks with the hour of receipt, from 24 h down
  to 1 h (`termo_a_window`).
* Art. 28-A n.º 2 sets no installation deadline, unlike art. 19 n.º 2 (48 hours).
* Art. 21 schedules a midpoint report only for sentences over six months, which always also require a plan under
  art. 20 n.º 2 (`midpoint_report_implies_plan`); the converse fails for condenados under 21 (`plan_without_midpoint`).

## Findings
None.

## Left out
Art. 8 n.º 2–3 and 12 n.º 4 (reference to CEPMPL art. 97 n.º 2), art. 18 n.º 2 (hearing), art. 20 n.º 1 and 3
homologation (modelled only as a flag), art. 32 n.º 2 medium of archive. Art. 20-A is triaged.
-/

namespace Law.Acts.Lei_33_2010.P007

open Law Law.Prazos

/-! ## Art. 1 — the monitored measures -/

/-- Source: Lei 33/2010 [corpo] art. 1 (vigor 2017-11-21). The six measures whose execution may be monitored
electronically: a) home-detention coercive measure (CPP 201), b) prison sentence at home (CP 43–44), c) adaptation to
parole (CP 62), d) modification of execution (CEPMPL 120), e) measures of Lei 112/2009 art. 35, f) home obligation of
CP 274-A n.ºs 1 and 3. -/
inductive Regime | a | b | c | d | e | f
  deriving DecidableEq, Repr

/-! ## Art. 4 — consent -/

/-- How the arguido/condenado gave consent. -/
inductive ArguidoConsent
  | none
  | beforeJudge (defenderPresent recorded : Bool)
  | inRequest
  deriving DecidableEq, Repr

/-- Source: Lei 33/2010 [corpo] art. 4 n.º 2 e 3 (vigor 2017-11-21). Valid form: personally before the judge, with
the defender present, reduced to auto; or by simple declaration in the arguido's own request. -/
def ArguidoConsent.valid : ArguidoConsent → Bool
  | .none => false
  | .beforeJudge dp r => dp && r
  | .inRequest => true

structure Cohabitant where
  age : Nat
  consented : Bool

/-- Source: Lei 33/2010 [corpo] art. 4 n.º 1, 4, 6 e 7 (vigor 2017-11-21). Surveillance is allowed when the arguido
validly consented and has not revoked (n.º 1, 6), unless he lacks discernment (n.º 7), and every cohabitant aged 16 or
more consented (n.º 4). -/
def consentOk (c : ArguidoConsent) (revoked lacksDiscernment : Bool) (cohab : List Cohabitant) : Bool :=
  (lacksDiscernment || (c.valid && !revoked)) && cohab.all (fun p => decide (p.age < 16) || p.consented)

/-- N.º 7 removes only the arguido's own consent: the cohabitants' consent is still decisive. -/
theorem no_discernment_still_needs_cohabitants (c : ArguidoConsent) (rev : Bool) (cohab : List Cohabitant) :
    consentOk c rev true cohab = cohab.all (fun p => decide (p.age < 16) || p.consented) := by
  simp [consentOk]

/-- Revocation (n.º 6) defeats even a consent given in the request (n.º 3). -/
theorem revoked_blocks (cohab : List Cohabitant) : consentOk .inRequest true false cohab = false := by
  simp [consentOk]

/-! ## Art. 6 — duties -/

/-- Source: Lei 33/2010 [corpo] art. 6 a)–j) (vigor 1900-01-01). The ten duties; compliance requires all of them. -/
structure Duties where
  a_stay : Bool
  b_plan : Bool
  c_voice : Bool
  d_receive : Bool
  g_justify : Bool
  h_noTamper : Bool
  i_report : Bool
  j_removal : Bool
  deriving Repr

def Duties.compliant (x : Duties) (eNotice fUrgent : Bool) : Bool :=
  x.a_stay && x.b_plan && x.c_voice && x.d_receive && eNotice && fUrgent && x.g_justify && x.h_noTamper &&
    x.i_report && x.j_removal

/-- A planned exceptional absence needs judicial authorization requested through the services at
least 3 working days ahead (e), counted back from the absence («com pelo menos três dias úteis de
antecedência»); an unforeseen and urgent one is authorized by the services (f). Returns whether the
request on day `contact` is in time for the absence day.

Source: Lei 33/2010 [corpo] art. 6 e) e f) (vigor 1900-01-01); DL 47344/1966 [anexo] art. 279 b)
(vigor 1900-01-01), counted back. -/
def absenceRequestOk (C : Cal) (urgent : Bool) (contact absence : Nat) : Bool :=
  urgent || decide (addC C.biz (contact - 1) 3 < absence)

/-- For an absence on Wednesday 18 March 2026, Sunday the 15th is too late and Friday the 13th is in
time. -/
example :
    let absence := Date.toDays ⟨2026, 3, 18⟩
    absenceRequestOk pt false (Date.toDays ⟨2026, 3, 15⟩) absence = false ∧
    absenceRequestOk pt false (Date.toDays ⟨2026, 3, 13⟩) absence = true := by decide +kernel

/-- A planned absence always needs the request at least 3 calendar days before. -/
theorem planned_absence_lead (C : Cal) (c a : Nat) (h : absenceRequestOk C false c a = true) : c + 3 ≤ a := by
  have := addC_ge C.biz (c - 1) 3
  simp [absenceRequestOk] at h; omega

/-! ## Art. 8 and 19 — start of execution (hours) -/

/-- Source: Lei 33/2010 [corpo] art. 8 n.º 1 (vigor 1900-01-01). The surveillance starts, by installing the equipment
in the presence of the arguido/condenado, at most 48 hours after the services receive the court decision. -/
def startOk (receiptH installH : Nat) (present : Bool) : Bool :=
  decide (receiptH ≤ installH) && decide (installH ≤ receiptH + 48) && present

/-- Source: Lei 33/2010 [corpo] art. 19 n.º 1 (vigor 2017-11-21). Prior information for the prison sentence at home is
due 7 working days after the court's request (day numbers). -/
def infoDue19 (C : Cal) (request : Nat) : Nat := addC C.biz request 7

/-- Source: Lei 33/2010 [corpo] art. 19 n.º 2 (vigor 2017-11-21). Installation at most 48 hours after the services are
notified of the final sentence. -/
def install19Ok (notifH installH : Nat) : Bool :=
  decide (notifH ≤ installH) && decide (installH ≤ notifH + 48)

/-! ## Art. 12 — unlawful absence -/

inductive Entity | tribunal | ministerioPublico | forcasSeguranca | ofendido | policiaAreaOfendido
  deriving DecidableEq, Repr

/-- Source: Lei 33/2010 [corpo] art. 12 n.º 1 e 3 (vigor 1900-01-01). Who the services inform of an unlawful absence:
court, MP and security forces always; the victim and the police of the victim's area when the services consider the
absence may endanger the victim. -/
def absenceRecipients (danger : Bool) : List Entity :=
  [.tribunal, .ministerioPublico, .forcasSeguranca] ++ (if danger then [.ofendido, .policiaAreaOfendido] else [])

/-- Source: Lei 33/2010 [corpo] art. 12 n.º 2 (vigor 1900-01-01). Any judicial authority or security agent must
capture and return a monitored person absent without authorization. -/
def mustCapture (isAuthorityOrAgent absentWithoutAuth : Bool) : Bool := isAuthorityOrAgent && absentWithoutAuth

/-! ## Art. 15 — end of the surveillance (hours) -/

/-- Source: Lei 33/2010 [corpo] art. 15 n.º 1, 2 e 4 (vigor 1900-01-01). Latest hour for ending the surveillance:
a) without prison: end of the day of receipt (n.º 1); b)–d) without prison: noon of the fixed day (n.º 2, "durante a
manhã"); with conduction to prison: 24 hours after the communication (n.º 4). `t` is the receipt/communication hour,
`fixedDay` the day fixed in the decision. `none`: no deadline in the article. -/
def termoDeadline (r : Regime) (prison : Bool) (t fixedDay : Nat) : Option Nat :=
  if prison then some (t + 24) else
  match r with
  | .a => some ((t / 24 + 1) * 24)
  | .b | .c | .d => some (fixedDay * 24 + 12)
  | .e | .f => none

/-- N.º 1: the window runs from 1 to 24 hours depending on the hour of receipt. -/
theorem termo_a_window (t fd : Nat) :
    ∃ dl, termoDeadline .a false t fd = some dl ∧ t + 1 ≤ dl ∧ dl ≤ t + 24 := by
  refine ⟨_, rfl, ?_, ?_⟩ <;> omega

/-- Note: alíneas e) and f) have no deadline for ending the surveillance without prison. -/
theorem termo_no_rule_e_f (t fd : Nat) :
    termoDeadline .e false t fd = none ∧ termoDeadline .f false t fd = none := ⟨rfl, rfl⟩

/-! ## Art. 17 and 18 — coercive measure: quarterly reports and re-examination -/

/-- Source: Lei 33/2010 [corpo] art. 18 n.º 1 (vigor 1900-01-01). The k-th ex officio re-examination (k ≥ 1) falls
three months after the previous one, counted from the decision. -/
def reexame (decision : Date) (k : Nat) : Date := addMonths decision (3 * k)

/-- A report on day `r` is in time for the target day if presented at least 5 working days before
it, counted back: 5 from `r`, which counts, to the eve of the target («até cinco dias úteis antes
do prazo para o respectivo reexame»; also used for art. 21 and 25).

Source: Lei 33/2010 [corpo] art. 17 (vigor 1900-01-01); DL 47344/1966 [anexo] art. 279 b) (vigor
1900-01-01), counted back. -/
def fiveBizOk (C : Cal) (r target : Nat) : Bool := decide (addC C.biz (r - 1) 5 < target)

/-- For a target on Friday 20 March 2026, a report on Sunday the 15th is too late and one on Friday
the 13th is in time. -/
example :
    let target := Date.toDays ⟨2026, 3, 20⟩
    fiveBizOk pt (Date.toDays ⟨2026, 3, 15⟩) target = false ∧
    fiveBizOk pt (Date.toDays ⟨2026, 3, 13⟩) target = true := by decide +kernel

/-- Source: Lei 33/2010 [corpo] art. 17 (vigor 1900-01-01). The quarterly report k is in time for re-examination k. -/
def quarterlyReportOk (C : Cal) (decision : Date) (k r : Nat) : Bool :=
  fiveBizOk C r (reexame decision k).toDays

/-- A report in time is at least 5 calendar days before its target, whatever the calendar. -/
theorem report_lead (C : Cal) (r t : Nat) (h : fiveBizOk C r t = true) : r + 5 ≤ t := by
  have := addC_ge C.biz (r - 1) 5
  simp [fiveBizOk] at h; omega

/-! ## Art. 20, 21 — prison sentence at home -/

/-- "superior a seis meses" on the dates of the sentence. -/
def overSixMonths (start end_ : Date) : Bool := decide ((addMonths start 6).toDays < end_.toDays)

/-- Source: Lei 33/2010 [corpo] art. 20 n.º 2 (vigor 2017-11-21). A social reintegration plan is required when the
sentence exceeds six months or the condenado is under 21. -/
def planRequired (start end_ : Date) (age : Nat) : Bool := overSixMonths start end_ || decide (age < 21)

/-- Source: Lei 33/2010 [corpo] art. 20 n.º 3 (vigor 2017-11-21). The plan is drawn up within 30 days of the trigger
day and needs homologation by the court. -/
def planOk (trigger done : Nat) (homologated : Bool) : Bool :=
  decide (done ≤ trigger + 30) && homologated

inductive ReportDue
  | byDay (day : Nat)          -- due on or before `day`
  | fiveBizBefore (day : Nat)  -- due 5 working days before `day`
  deriving DecidableEq, Repr

def ReportDue.ok (C : Cal) (r : Nat) : ReportDue → Bool
  | .byDay d => decide (r ≤ d)
  | .fiveBizBefore d => fiveBizOk C r d

def midpoint (s e : Nat) : Nat := s + (e - s) / 2

/-- Source: Lei 33/2010 [corpo] art. 21 (vigor 1900-01-01). Reports for the prison sentence at home: at the midpoint
when the sentence exceeds six months, and 5 working days before its end; `none` when the judge fixed another
periodicity. -/
def schedule21 (start end_ : Date) (judgeOther : Bool) : Option (List ReportDue) :=
  if judgeOther then none else
  some ((if overSixMonths start end_ then [ReportDue.byDay (midpoint start.toDays end_.toDays)] else []) ++
        [ReportDue.fiveBizBefore end_.toDays])

theorem midpoint_report_implies_plan (s e : Date) (age : Nat)
    (h : (schedule21 s e false).map List.length = some 2) : planRequired s e age = true := by
  unfold schedule21 at h
  unfold planRequired
  cases ho : overSixMonths s e <;> simp_all

theorem plan_without_midpoint :
    planRequired ⟨2026, 1, 1⟩ ⟨2026, 4, 1⟩ 19 = true ∧
    schedule21 ⟨2026, 1, 1⟩ ⟨2026, 4, 1⟩ false = some [.fiveBizBefore (Date.toDays ⟨2026, 4, 1⟩)] := by
  decide

/-! ## Art. 22 — modified execution -/

/-- Source: Lei 33/2010 [corpo] art. 22 (vigor 1900-01-01). For alínea d), the decision must specify the absence
authorizations needed for health care when the condenado has a serious, progressive and irreversible illness, a
serious permanent disability or advanced age. -/
def mustSpecifyHealthAbsences (r : Regime) (illness disability advancedAge : Bool) : Bool :=
  decide (r = .d) && (illness || disability || advancedAge)

/-! ## Art. 25 — adaptation to parole -/

/-- Source: Lei 33/2010 [corpo] art. 25 (vigor 1900-01-01). Reports at the midpoint of the adaptation period and 5
working days before the date for appraising the transition to parole, unless the judge fixed another periodicity. -/
def schedule25 (start appraisal : Date) (judgeOther : Bool) : Option (List ReportDue) :=
  if judgeOther then none else
  some [.byDay (midpoint start.toDays appraisal.toDays), .fiveBizBefore appraisal.toDays]

/-! ## Art. 28-A — fire-risk home detention -/

/-- Source: Lei 33/2010 [corpo] art. 28-A n.º 1 (vigor 1900-01-01). Prior information due 7 working days after the
court's request. -/
def infoDue28A (C : Cal) (request : Nat) : Nat := addC C.biz request 7

/-- Source: Lei 33/2010 [corpo] art. 28-A n.º 2 (vigor 1900-01-01). Equipment installed for the months of highest
fire risk (`fireRisk`, a parameter). -/
def monitored28A (fireRisk : Nat → Bool) (month : Nat) : Bool := fireRisk month

/-! ## Art. 32, 33 — data -/

inductive DataState | inSystem | archive | destroyed | eliminated
  deriving DecidableEq, Repr

/-- Source: Lei 33/2010 [corpo] art. 32 n.º 1–3 (vigor 1900-01-01) and art. 33 (vigor 1900-01-01). State of the
data on day `t`: eliminated at once for coercive-measure data after a final archiving/non-pronúncia/acquittal
(32 n.º 3); in the system up to 18 months after the end (32 n.º 1); then in the archive (32 n.º 2) until 3 years after
the extinction / end (33); then destroyed. -/
def dataState (coercive : Bool) (endD extinction : Date) (cleared : Option Date) (t : Date) : DataState :=
  match cleared with
  | some a => if coercive && decide (a.toDays ≤ t.toDays) then .eliminated else rest
  | none => rest
where rest :=
  if t.toDays ≤ (addMonths endD 18).toDays then .inSystem
  else if t.toDays < (addMonths extinction 36).toDays then .archive
  else .destroyed

/-- With extinction on the end date, data spend 18 months in the system and 18 in the archive. -/
theorem data_lifecycle_example :
    dataState false ⟨2024, 6, 30⟩ ⟨2024, 6, 30⟩ none ⟨2025, 12, 30⟩ = .inSystem ∧
    dataState false ⟨2024, 6, 30⟩ ⟨2024, 6, 30⟩ none ⟨2026, 1, 1⟩ = .archive ∧
    dataState false ⟨2024, 6, 30⟩ ⟨2024, 6, 30⟩ none ⟨2027, 6, 30⟩ = .destroyed ∧
    dataState true ⟨2024, 6, 30⟩ ⟨2024, 6, 30⟩ (some ⟨2024, 9, 1⟩) ⟨2024, 9, 1⟩ = .eliminated := by
  decide

/-! ## Art. 38 — entry into force -/

/-- Publication date of Lei 33/2010 (DB header: Diário da República n.º 171/2010, Série I de 2010-09-02). -/
def publication : Date := ⟨2010, 9, 2⟩

/-- Source: Lei 33/2010 [corpo] art. 38 (vigor 1900-01-01). In force 30 days after publication. -/
def entryIntoForce : Date := Date.addDays publication 30

theorem entryIntoForce_eq : entryIntoForce = ⟨2010, 10, 2⟩ := by decide +kernel

end Law.Acts.Lei_33_2010.P007
