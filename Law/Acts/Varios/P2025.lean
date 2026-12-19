import Law.Common

/-!
# Varios batch 2025 — Despacho 11837/2026, Lei 90/2001, Lei 16/2007, Lei 75/2009, Lei 25/2010,
# Lei 56/2018, Lei 17/2023, LO 2/2014, Portaria 1109-I/2000

All statute text read from `data/dre.sqlite3` in this session (`batches.py show`, `show_article.py`).
Publication dates are those of the DB header of each act.

## Articles formalized
* `Despacho 11837/2026 [corpo] art. 9` — late / non-compliant applications rejected (n.º 3); evaluation term
  ≤ 60 days from the end of submission, extendable by reasoned decision to ≤ 90, plus a suspension of
  ≤ 30 days for clarifications/interviews (`evalTimingOk`, `decisionDeadline`).
* `Despacho 11837/2026 [corpo] art. 10` — fixed term ≤ 5 years (n.º 3), renewal conditions (n.º 4), the
  identifying code PT / CO|OAO / domain / three-digit number from 001 / year (n.º 5).
* `Despacho 11837/2026 [corpo] art. 15` — withdrawal grounds (n.º 1), caducity (n.º 3), denúncia with ≥ 60
  days' written notice (n.º 4), the 60-day continuity duty (n.º 5) and the resulting liability (n.º 6).
* `Lei 90/2001 [corpo] arts. 3, 4` — rights of student mothers/fathers by child age (≤ 5 years, < 12 years
  or disability/chronic illness), the documentary condition of n.º 4, and the childcare preference
  "até completarem 5 anos".
* `Lei 16/2007 [corpo] art. 8` — 60-day regulation deadline (start date a parameter: the article names none
  and the act has no entry-into-force article in the DB).
* `Lei 75/2009 [corpo] arts. 8, 10` — salt programme due 6 months after publication (2010-02-12); entry
  into force 12 months after publication (2010-08-12).
* `Lei 25/2010 [decreto] arts. 5, 13` — risk assessment duties, the one-year minimum periodicity when limit
  values are exceeded, the "muito grave" classification; entry into force 60 days after publication.
* `Lei 56/2018 [corpo] arts. 3, 7, 10` — composition 6 + 2 + 2, president among the four academic experts,
  one-year term with possible extension; pay equated to dirigente superior de 1.º grau (parameter),
  allowances per meeting attended; audit due by the end of 2018.
* `Lei 17/2023 [corpo] art. 3` — in force from 2023-04-18 to 2024-01-04 inclusive.
* `LO 2/2014 [decreto] arts. 4, 6` — entry into force 30 days after publication; existing classifications
  evaluated within four years of it or they lapse; SEGNAC adapted within 90 days of publication.
* `LO 2/2014 [anexo] arts. 3, 4, 15` — who may classify (definitively / provisionally), no delegation save
  SIRP, 10-day ratification or lapse, 30-day communication; ≤ 4-year term, renewals within 30 years,
  lapse by expiry; the prior parecer (30 days) conditioning any challenge.
* `Portaria 1109-I/2000 [anexo] arts. 3, 5, 6, 11, 15` — road width limits, 100 % non-repayable aid,
  municipality bears the national counterpart for rural roads, studies capped at 5 % of the works cost,
  expenses counted from the application date, contract within 30 days of notification, first payment only
  after 5 % of the eligible investment.

## Modelling choices
* Day periods: `Date.addDays start n` (start day excluded). Months/years by calendar (`plusMonths`,
  `plusYears` keep the day of month; no end-of-month clamping is needed for the dates used).
* Ages are completed years. Lei 90/2001 art. 3 n.º 1 "até 5 anos de idade" is read as `age ≤ 5`;
  art. 4 "até completarem 5 anos" as `age < 5`.
* Lei 90/2001 art. 4 "mães e pais estudantes menores" is modelled under both readings (all covered
  students vs. only students who are minors) via a `Bool` reading switch.
* Portaria 1109-I/2000 art. 6 n.º 1 a): "custo da obra" is the construction/improvement cost of b).
  Art. 6 n.º 2 is read as: expenses are eligible only if incurred on or after the application date.
* Widths in centimetres, money in cents; judgment facts ("grave", "fundamentada", "significativas") are
  `Bool` inputs. Coima amounts for a "muito grave" offence are outside the text and not modelled.
* LO 2/2014 anexo art. 4 n.º 3 "não podendo as renovações exceder o prazo de 30 anos": two readings —
  renewals alone ≤ 30 years (`renewalsOkA`) or the whole classification ≤ 30 years (`renewalsOkB`).

## Theorems
* `decision_deadline_max`: the DGAV decision can never fall later than 120 days after submission closes.
* `continuity_within_notice`: with a valid denúncia the 60-day continuity window of art. 15 n.º 5 ends no
  later than the denúncia's effect date; `continuity_bites_on_short_notice`: it only extends obligations
  beyond the effect date when the 60-day notice was not respected.
* `assistance_covers_older_children`, `art3_art4_age_gap`: the n.º 3 absence regime reaches children 6–11,
  and a 5-year-old's parent keeps art. 3 n.º 1 rights while the child has lost the art. 4 preference.
* `lei75_programme_before_force`: the salt programme falls due six months before the law enters into force.
* `president_is_academic`: a valid composition never has a parliament-designated president.
* `lei56_audit_window`: 132 days between entry into force (2018-08-21) and the end-2018 audit deadline.
* `lei17_last_day`: in force on 2024-01-04, not on 2024-01-05.
* `lo2_dates`, `segnac_after_force`.
* `provisional_lapses_after_10`, `renewal_readings_differ`, `max_total_A`: 34 vs. 30 years.
* `silence_blocks_challenge`.
* `studies_share_le_5pct`, `aid_eq_eligible`.

## Findings
None.

## Notes (not findings)
* Desp. 11837/2026 art. 10 n.º 3 caps each delegation at five years but n.º 4 sets no limit on the number of
  renewals. Art. 10 n.º 5 d): three digits from "001" allow at most 999 references; the text does not say
  whether numbering restarts per year or per domain.
* Desp. 11837/2026 art. 9 n.º 5 caps "a suspensão" at 30 days; read as a cap on the total suspension.
* Lei 90/2001 art. 3 n.º 2 d) (pre-natal absences) overlaps n.º 1 a) but also reaches pregnant students with
  no child under 5. The 5-year boundary differs between art. 3 ("até 5 anos de idade") and art. 4
  ("até completarem 5 anos") only for children aged exactly 5, and only under the inclusive reading of art. 3.
* Lei 75/2009 art. 8 runs from publication by its own terms, so the programme is due before the law is in
  force (deliberate wording, not an error).
* LO 2/2014 anexo art. 15 conditions any challenge on the parecer having been issued and gives the entity
  30 days, but says nothing about the consequence of silence; read literally, silence blocks the challenge.
  General administrative-procedure rules (not read here) may resolve this, so it is only a note.
* Lei 56/2018 art. 10 and Lei 17/2023 art. 3 are spent (deadline end of 2018; vigência ended 2024-01-04);
  formalized anyway because they are precise rules.
-/

namespace Law.Acts.Varios.P2025

open Law

/-- Same month and day, `n` years later. -/
def plusYears (d : Date) (n : Nat) : Date := ⟨d.y + n, d.m, d.d⟩

/-- Same day of month, `n` calendar months later. -/
def plusMonths (d : Date) (n : Nat) : Date :=
  ⟨d.y + (d.m - 1 + n) / 12, (d.m - 1 + n) % 12 + 1, d.d⟩

/-! ## Despacho 11837/2026 (DGAV delegation of official controls) -/

/-- Source: Despacho 11837/2026 [corpo] art. 9 n.º 3 (vigor 1900-01-01). An application is admitted only if
submitted within the deadline and compliant with the Aviso; otherwise it is rejected outright. -/
def applicationAdmitted (submitted deadline : Date) (meetsAvisoRequirements : Bool) : Bool :=
  decide (submitted ≤ deadline) && meetsAvisoRequirements

/-- Timing of the DGAV evaluation (art. 9 n.os 4, 5). -/
structure EvalTiming where
  avisoDays : Nat          -- term fixed in the Aviso
  extensionDays : Nat      -- extra days granted by extension (0 if none)
  extensionReasoned : Bool -- "decisão fundamentada"
  suspensionDays : Nat     -- suspension for clarifications / hearings / interviews

/-- Source: Despacho 11837/2026 [corpo] art. 9 n.os 4, 5 (vigor 1900-01-01). The Aviso term is at most 60 days
from the end of submission; an extension needs a reasoned decision and the total may not exceed 90 days; the
suspension for clarifications or interviews is at most 30 days. -/
def evalTimingOk (t : EvalTiming) : Bool :=
  decide (t.avisoDays ≤ 60) &&
  (t.extensionDays == 0 || (t.extensionReasoned && decide (t.avisoDays + t.extensionDays ≤ 90))) &&
  decide (t.suspensionDays ≤ 30)

/-- Source: Despacho 11837/2026 [corpo] art. 9 n.os 4, 5 (vigor 1900-01-01). Date by which the evaluation and
ranking must be done: end of submission + term (+ extension) + suspension. -/
def decisionDeadline (submissionEnd : Date) (t : EvalTiming) : Date :=
  submissionEnd.addDays (t.avisoDays + t.extensionDays + t.suspensionDays)

theorem decision_deadline_max (t : EvalTiming) (h : evalTimingOk t = true) :
    t.avisoDays + t.extensionDays + t.suspensionDays ≤ 120 := by
  simp [evalTimingOk] at h
  obtain ⟨⟨h1, h2⟩, h3⟩ := h
  rcases h2 with h2 | ⟨_, h2⟩ <;> omega

inductive TaskNature | officialControl | otherOfficialActivity
  deriving DecidableEq, Repr

/-- Source: Despacho 11837/2026 [corpo] art. 10 n.º 5 b) (vigor 1900-01-01). Acronym: CO or OAO. -/
def TaskNature.acronym : TaskNature → String
  | .officialControl => "CO"
  | .otherOfficialActivity => "OAO"

structure DelegationCode where
  prefix_ : String
  nature : TaskNature
  domain : String
  refNumber : Nat
  year : Nat

/-- Source: Despacho 11837/2026 [corpo] art. 10 n.º 5 (vigor 1900-01-01). Well-formed identifying code: prefix
"PT", nature acronym, domain acronym, a three-digit number starting at 001, and the year of the delegation. -/
def codeValid (c : DelegationCode) (delegationYear : Nat) : Bool :=
  c.prefix_ == "PT" && c.domain != "" && decide (1 ≤ c.refNumber) && decide (c.refNumber ≤ 999) &&
  c.year == delegationYear

/-- Source: Despacho 11837/2026 [corpo] art. 10 n.os 1, 3 (vigor 1900-01-01). A delegation is a written contract
or protocol, decided by the director-general, for a fixed term of at most five years. -/
def delegationTermOk (writtenContract decidedByDG : Bool) (start finish : Date) : Bool :=
  writtenContract && decidedByDG && decide (start < finish) && decide (finish ≤ plusYears start 5)

/-- Source: Despacho 11837/2026 [corpo] art. 10 n.º 4 (vigor 1900-01-01). Renewal needs a request, proof that
eligibility is maintained, compliance with obligations and no serious or repeated deficiencies. -/
def renewalAllowed (requested eligibilityMaintained obligationsMet noSeriousDeficiencies : Bool) : Bool :=
  requested && eligibilityMaintained && obligationsMet && noSeriousDeficiencies

/-- Source: Despacho 11837/2026 [corpo] art. 15 n.º 1 (vigor 1900-01-01). Grounds on which DGAV may (reasoned
decision) withdraw the delegation in whole or in part: a) serious/repeated breach, b) corrective measures not
adopted in time, c) conditions of arts. 4.º–6.º no longer met. -/
def withdrawalPermitted (reasoned seriousBreach correctiveMissed conditionsLost : Bool) : Bool :=
  reasoned && (seriousBreach || correctiveMissed || conditionsLost)

/-- Source: Despacho 11837/2026 [corpo] art. 15 n.º 3 (vigor 1900-01-01). Caducity: term expired, effects
exhausted, or (provisional delegation) accreditation not obtained within the art. 6.º term. -/
def lapsed (today : Date) (termEnd : Option Date) (effectsExhausted : Bool)
    (provisional accreditedInTime : Bool) (provisionalEnd : Date) : Bool :=
  (match termEnd with | some e => decide (e < today) | none => false) ||
  effectsExhausted || (provisional && !accreditedInTime && decide (provisionalEnd < today))

/-- Source: Despacho 11837/2026 [corpo] art. 15 n.º 4 (vigor 1900-01-01). Denúncia by the delegate: written
notice to DGAV at least 60 days before the intended effect date. -/
def denunciaValid (written : Bool) (communicated effect : Date) : Bool :=
  written && decide (communicated.addDays 60 ≤ effect)

/-- Source: Despacho 11837/2026 [corpo] art. 15 n.º 5 (vigor 1900-01-01). After a denúncia the delegate must keep
performing the delegated tasks fully during the 60 days counted from the communication. -/
def continuityDuty (communicated today : Date) : Bool :=
  decide (communicated ≤ today) && decide (today ≤ communicated.addDays 60)

/-- Source: Despacho 11837/2026 [corpo] art. 15 n.º 6 (vigor 1900-01-01). Breach of the continuity duty makes the
delegate liable for the proven costs of DGAV's urgent measures. -/
def continuityLiability (breachedContinuity : Bool) (provenUrgentCosts : Cents) : Cents :=
  if breachedContinuity then provenUrgentCosts else 0

theorem continuity_within_notice (w : Bool) (c e t : Date) (hv : denunciaValid w c e = true)
    (hd : continuityDuty c t = true) : t ≤ e := by
  simp only [denunciaValid, continuityDuty, Bool.and_eq_true, decide_eq_true_eq] at hv hd
  show t.key ≤ e.key
  have h1 : t.key ≤ (c.addDays 60).key := hd.2
  have h2 : (c.addDays 60).key ≤ e.key := hv.2
  omega

/-- With only 30 days' notice, the continuity duty still runs after the intended effect date. -/
theorem continuity_bites_on_short_notice :
    denunciaValid true ⟨2027, 1, 1⟩ ⟨2027, 1, 31⟩ = false ∧
    continuityDuty ⟨2027, 1, 1⟩ ⟨2027, 2, 15⟩ = true := by decide +kernel

/-! ## Lei 90/2001 (student mothers and fathers) -/

structure Child where
  age : Nat
  disabledOrChronic : Bool
  deriving Repr

structure StudentParent where
  enrolled : Bool      -- art. 2: básico, secundário, profissional or superior
  pregnant : Bool
  isParent : Bool
  isMinor : Bool
  children : List Child

/-- Source: Lei 90/2001 [corpo] art. 3 n.º 1 (vigor 2017-08-02). Rights a)–d) (special absences, postponed work
and tests, exemption from minimum attendance, no minimum number of subjects) for students with a child of up
to 5 years of age (read as age ≤ 5). -/
def art3n1Rights (s : StudentParent) : Bool :=
  s.enrolled && s.isParent && s.children.any (fun c => decide (c.age ≤ 5))

/-- Source: Lei 90/2001 [corpo] art. 3 n.º 2 (vigor 2017-08-02). Special exam season, transfer, enrolment outside
the residence area and pre-natal absences: pregnant students, mothers and fathers, with no age condition. -/
def art3n2Rights (s : StudentParent) : Bool :=
  s.enrolled && (s.pregnant || s.isParent)

/-- Source: Lei 90/2001 [corpo] art. 3 n.º 3 (vigor 2017-08-02). Justified absences to assist a sick or injured
child under 12, or a child of any age with disability or chronic illness (including any hospitalization). -/
def assistanceAbsence (s : StudentParent) (c : Child) : Bool :=
  s.enrolled && s.isParent && (decide (c.age < 12) || c.disabledOrChronic)

/-- Source: Lei 90/2001 [corpo] art. 3 n.º 4 (vigor 2017-08-02). Excusing absences, compensation classes and
special-season exams require a document showing the impeding fact coincided with class hours. -/
def benefitGranted (entitled documentShowsCoincidence : Bool) : Bool :=
  entitled && documentShowsCoincidence

/-- Source: Lei 90/2001 [corpo] art. 4 (vigor 1900-01-01). Preference in public pre-school, subsidised crèches
and kindergartens and accredited childminders for the child until it turns 5. `minorReading`: the preference
applies only if the student parent is a minor ("mães e pais estudantes menores"). -/
def childcarePreference (minorReading : Bool) (s : StudentParent) (c : Child) : Bool :=
  s.enrolled && s.isParent && (!minorReading || s.isMinor) && decide (c.age < 5)

theorem assistance_covers_older_children (s : StudentParent) (h : s.enrolled = true) (hp : s.isParent = true) :
    assistanceAbsence s ⟨8, false⟩ = true ∧ art3n1Rights { s with children := [⟨8, false⟩] } = false := by
  simp [assistanceAbsence, art3n1Rights, h, hp]

theorem art3_art4_age_gap (r : Bool) :
    let s : StudentParent := ⟨true, false, true, true, [⟨5, false⟩]⟩
    art3n1Rights s = true ∧ childcarePreference r s ⟨5, false⟩ = false := by
  cases r <;> decide +kernel

/-! ## Lei 16/2007 -/

/-- Source: Lei 16/2007 [corpo] art. 8 (vigor 1900-01-01). The Government regulates the law within at most
60 days (start date a parameter: the article does not name it). -/
def lei16RegulationDeadline (start : Date) : Date := start.addDays 60

/-! ## Lei 75/2009 (salt content) -/

/-- Publication of Lei 75/2009 (DR n.º 155/2009, Série I de 2009-08-12, DB header). -/
def lei75Publication : Date := ⟨2009, 8, 12⟩

/-- Source: Lei 75/2009 [corpo] art. 8 (vigor 1900-01-01). Programme for other foods due to Parliament six
months after publication. -/
def lei75ProgrammeDue : Date := plusMonths lei75Publication 6

/-- Source: Lei 75/2009 [corpo] art. 10 (vigor 1900-01-01). Entry into force 12 months after publication. -/
def lei75EntryIntoForce : Date := plusMonths lei75Publication 12

theorem lei75_programme_before_force :
    lei75ProgrammeDue = ⟨2010, 2, 12⟩ ∧ lei75EntryIntoForce = ⟨2010, 8, 12⟩ ∧
    lei75ProgrammeDue < lei75EntryIntoForce := by decide +kernel

/-! ## Lei 25/2010 (artificial optical radiation) -/

/-- Publication of Lei 25/2010 (DR n.º 168/2010, Série I de 2010-08-30, DB header). -/
def lei25Publication : Date := ⟨2010, 8, 30⟩

/-- Source: Lei 25/2010 [decreto] art. 13 (vigor 1900-01-01). Entry into force 60 days after publication. -/
def lei25EntryIntoForce : Date := lei25Publication.addDays 60

example : lei25EntryIntoForce = ⟨2010, 10, 29⟩ := by decide +kernel

structure RiskAssessment where
  recorded : Bool               -- n.º 2: paper or digital record
  detailed : Bool               -- a more detailed assessment was made
  justificationIfNotDetailed : Bool
  lastDone : Date
  limitsExceeded : Bool
  significantChangeOrHealthSignal : Bool  -- n.º 3 trigger
  updatedSinceTrigger : Bool

/-- Source: Lei 25/2010 [decreto] art. 5 n.os 2–4 (vigor 1900-01-01). Compliance on `today`: recorded (with the
employer's justification if not detailed), updated after any n.º 3 trigger, and — where limit values are
exceeded — redone at least once a year. -/
def assessmentCompliant (r : RiskAssessment) (today : Date) : Bool :=
  r.recorded && (r.detailed || r.justificationIfNotDetailed) &&
  (!r.significantChangeOrHealthSignal || r.updatedSinceTrigger) &&
  (!r.limitsExceeded || decide (today ≤ plusYears r.lastDone 1))

inductive OffenceGrade | leve | grave | muitoGrave
  deriving DecidableEq, Repr

/-- Source: Lei 25/2010 [decreto] art. 5 n.º 5 (vigor 1900-01-01). Any breach of art. 5 is a very serious
administrative offence. -/
def art5Offence (r : RiskAssessment) (today : Date) : Option OffenceGrade :=
  if assessmentCompliant r today then none else some .muitoGrave

/-! ## Lei 56/2018 (independent technical observatory on forest fires) -/

/-- Publication of Lei 56/2018 (DR n.º 159/2018, Série I de 2018-08-20, DB header); it enters into force the
following day (art. 11, read from the DB). -/
def lei56EntryIntoForce : Date := (⟨2018, 8, 20⟩ : Date).addDays 1

inductive Designation | parliament | crup | ccisp
  deriving DecidableEq, Repr

structure Member where
  designation : Designation
  isPresident : Bool

/-- Source: Lei 56/2018 [corpo] art. 3 n.os 1, 2 (vigor 1900-01-01). Ten members: six designated by the President
of Parliament after hearing the groups, two from CRUP and two from CCISP; the president is one of those four. -/
def compositionOk (ms : List Member) : Bool :=
  ms.length == 10 &&
  (ms.filter (·.designation == .parliament)).length == 6 &&
  (ms.filter (·.designation == .crup)).length == 2 &&
  (ms.filter (·.designation == .ccisp)).length == 2 &&
  (ms.filter (·.isPresident)).length == 1 &&
  ms.all (fun m => !m.isPresident || m.designation != .parliament)

theorem president_is_academic (ms : List Member) (h : compositionOk ms = true) (m : Member)
    (hm : m ∈ ms) (hp : m.isPresident = true) : m.designation ≠ .parliament := by
  simp only [compositionOk, Bool.and_eq_true, List.all_eq_true] at h
  have := h.2 m hm
  simp [hp] at this
  exact this

/-- Source: Lei 56/2018 [corpo] art. 3 n.º 3 (vigor 1900-01-01). The Observatory lasts one year from its start,
unless extended. -/
def observatoryActive (start today : Date) (extendedUntil : Option Date) : Bool :=
  decide (start ≤ today) &&
  (decide (today < plusYears start 1) || match extendedUntil with | some e => decide (today ≤ e) | none => false)

/-- Source: Lei 56/2018 [corpo] art. 7 n.os 2, 3 (vigor 2019-01-10). Monthly pay equal to a dirigente superior de
1.º grau (parameter) plus allowances and transport only for meetings actually attended. -/
def memberCompensation (dirigente1Pay : Cents) (meetings : List (Bool × Cents × Cents)) : Cents :=
  dirigente1Pay + (meetings.filter (·.1)).foldl (fun acc m => acc + m.2.1 + m.2.2) 0

/-- Source: Lei 56/2018 [corpo] art. 7 n.º 1 (vigor 2019-01-10). Members may not hold activities that
objectively generate conflicts of interest. -/
def memberEligible (conflictingActivity : Bool) : Bool := !conflictingActivity

/-- Source: Lei 56/2018 [corpo] art. 10 (vigor 1900-01-01). The audit of the civil-protection system is due by
the end of 2018. -/
def lei56AuditDeadline : Date := ⟨2018, 12, 31⟩

theorem lei56_audit_window : lei56EntryIntoForce.addDays 132 = lei56AuditDeadline := by decide +kernel

/-! ## Lei 17/2023 -/

/-- Source: Lei 17/2023 [corpo] art. 3 (vigor 2024-01-01). In force from 18 April 2023 to 4 January 2024,
inclusive. -/
def lei17InForce (d : Date) : Bool := decide ((⟨2023, 4, 18⟩ : Date) ≤ d) && decide (d ≤ (⟨2024, 1, 4⟩ : Date))

theorem lei17_last_day : lei17InForce ⟨2024, 1, 4⟩ = true ∧ lei17InForce ⟨2024, 1, 5⟩ = false ∧
    lei17InForce ⟨2023, 4, 17⟩ = false := by decide +kernel

/-! ## LO 2/2014 (State secret) -/

/-- Publication of LO 2/2014 (DR n.º 150/2014, Série I de 2014-08-06, DB header). -/
def lo2Publication : Date := ⟨2014, 8, 6⟩

/-- Source: LO 2/2014 [decreto] art. 6 (vigor 1900-01-01). Entry into force 30 days after publication. -/
def lo2EntryIntoForce : Date := lo2Publication.addDays 30

/-- Source: LO 2/2014 [decreto] art. 4 n.º 1 (vigor 1900-01-01). Classifications existing at entry into force
must be evaluated within four years of it, or they lapse. -/
def legacyClassificationLapsed (evaluatedOn : Option Date) (today : Date) : Bool :=
  let limit := plusYears lo2EntryIntoForce 4
  match evaluatedOn with
  | some e => decide (limit < e) && decide (limit < today)
  | none => decide (limit < today)

/-- Source: LO 2/2014 [decreto] art. 4 n.º 2 (vigor 1900-01-01). A maintained classification is communicated to
the oversight entity with reasons, confirmation date, new term and a short subject description. -/
def maintenanceNoticeComplete (reasons confirmationDate newTerm subject : Bool) : Bool :=
  reasons && confirmationDate && newTerm && subject

/-- Source: LO 2/2014 [decreto] art. 4 n.º 3 (vigor 1900-01-01). SEGNAC rules adapted within 90 days of
publication. -/
def segnacDeadline : Date := lo2Publication.addDays 90

theorem lo2_dates : lo2EntryIntoForce = ⟨2014, 9, 5⟩ ∧ plusYears lo2EntryIntoForce 4 = ⟨2018, 9, 5⟩ ∧
    segnacDeadline = ⟨2014, 11, 4⟩ := by decide +kernel

theorem segnac_after_force : lo2EntryIntoForce < segnacDeadline := by decide +kernel

inductive Classifier
  | presidentRepublic | presidentParliament | primeMinister | deputyPM | minister   -- n.º 1
  | cemgfa | sgSSI | sgSIRP | sgMNE | dgPoliticaExterna | dgAssuntosEuropeus
  | dgPoliticaDefesa | ambassador | directorSIR                                     -- n.º 2 a)–i)
  deriving DecidableEq, Repr

/-- Source: LO 2/2014 [anexo] art. 3 n.º 1 (vigor 1900-01-01). Definitive classification powers. -/
def definitiveClassifier : Classifier → Bool
  | .presidentRepublic | .presidentParliament | .primeMinister | .deputyPM | .minister => true
  | _ => false

/-- Source: LO 2/2014 [anexo] art. 3 n.os 2, 3 (vigor 1900-01-01). Provisional classification (urgency, own
competence) by the entities in a)–i); no delegation except where provided for the SIRP. -/
def mayClassify (who : Classifier) (provisional urgent ownCompetence delegated sirpException : Bool) : Bool :=
  (!delegated || sirpException) &&
  (if provisional then urgent && ownCompetence && !definitiveClassifier who else definitiveClassifier who)

/-- Source: LO 2/2014 [anexo] art. 3 n.º 4 (vigor 1900-01-01). A provisional classification lapses unless
expressly ratified within 10 days of it. -/
def provisionalStillValid (classifiedOn : Date) (ratifiedOn : Option Date) (today : Date) : Bool :=
  match ratifiedOn with
  | some r => decide (r ≤ classifiedOn.addDays 10) || decide (today ≤ classifiedOn.addDays 10)
  | none => decide (today ≤ classifiedOn.addDays 10)

/-- Source: LO 2/2014 [anexo] art. 3 n.º 6 (vigor 1900-01-01). The classification is communicated to the
oversight entity within 30 days, except the classification of art. 32 n.º 1 of the SIRP framework law. -/
def communicationOnTime (classifiedOn communicatedOn : Date) (sirpArt32 : Bool) : Bool :=
  sirpArt32 || decide (communicatedOn ≤ classifiedOn.addDays 30)

theorem provisional_lapses_after_10 :
    provisionalStillValid ⟨2026, 1, 1⟩ none ⟨2026, 1, 12⟩ = false ∧
    provisionalStillValid ⟨2026, 1, 1⟩ (some ⟨2026, 1, 11⟩) ⟨2027, 1, 1⟩ = true ∧
    provisionalStillValid ⟨2026, 1, 1⟩ (some ⟨2026, 1, 12⟩) ⟨2027, 1, 1⟩ = false := by decide +kernel

/-- Source: LO 2/2014 [anexo] art. 4 n.os 2, 3 (vigor 1900-01-01). Each term (initial or renewal), in months, is
positive and at most four years. -/
def termsOk (initial : Nat) (renewals : List Nat) : Bool :=
  (initial :: renewals).all (fun m => decide (0 < m) && decide (m ≤ 48))

/-- Source: LO 2/2014 [anexo] art. 4 n.º 3 (vigor 1900-01-01). Reading A: renewals together at most 30 years
(unless a law provides otherwise). -/
def renewalsOkA (initial : Nat) (renewals : List Nat) (lawException : Bool) : Bool :=
  termsOk initial renewals && (lawException || decide (renewals.foldl (· + ·) 0 ≤ 360))

/-- Source: LO 2/2014 [anexo] art. 4 n.º 3 (vigor 1900-01-01). Reading B: the whole classification, initial term
included, at most 30 years (unless a law provides otherwise). -/
def renewalsOkB (initial : Nat) (renewals : List Nat) (lawException : Bool) : Bool :=
  termsOk initial renewals && (lawException || decide (initial + renewals.foldl (· + ·) 0 ≤ 360))

/-- Source: LO 2/2014 [anexo] art. 4 n.º 4 (vigor 1900-01-01). The classification lapses when its term runs out
(`months` since the act, with the total term in months). -/
def classificationLapsed (monthsElapsed totalTerm : Nat) : Bool := decide (totalTerm ≤ monthsElapsed)

theorem renewal_readings_differ :
    renewalsOkA 48 [48, 48, 48, 48, 48, 48, 48, 24] false = true ∧
    renewalsOkB 48 [48, 48, 48, 48, 48, 48, 48, 24] false = false := by decide +kernel

/-- Under reading A the longest classification is 34 years (408 months); under B, 30 years. -/
theorem max_total_A (i : Nat) (rs : List Nat) (h : renewalsOkA i rs false = true) :
    i + rs.foldl (· + ·) 0 ≤ 408 := by
  simp only [renewalsOkA, termsOk, Bool.and_eq_true, Bool.false_or, decide_eq_true_eq,
    List.all_cons, List.all_eq_true] at h
  omega

/-- Source: LO 2/2014 [anexo] art. 15 (vigor 1900-01-01). A complaint or court challenge against a refusal of
access on State-secret grounds requires a prior request and the oversight entity's parecer (due in 30 days). -/
def challengeAdmissible (priorRequest : Bool) (parecerIssuedOn : Option Date) : Bool :=
  priorRequest && parecerIssuedOn.isSome

/-- Source: LO 2/2014 [anexo] art. 15 (vigor 1900-01-01). Date by which the parecer is due. -/
def parecerDue (requestedOn : Date) : Date := requestedOn.addDays 30

theorem silence_blocks_challenge (p : Bool) : challengeAdmissible p none = false := by
  simp [challengeAdmissible]

/-! ## Portaria 1109-I/2000 (agricultural and rural roads) -/

inductive RoadKind | agricultural | rural
  deriving DecidableEq, Repr

/-- Source: Portaria 1109-I/2000 [anexo] art. 3 (vigor 1900-01-01). Platform width limit: agricultural road up
to 4 m, rural road up to 5 m (centimetres). -/
def roadEligible (k : RoadKind) (widthCm : Nat) : Bool :=
  match k with
  | .agricultural => decide (widthCm ≤ 400)
  | .rural => decide (widthCm ≤ 500)

structure Expenses where
  studies : Cents
  works : Cents        -- b) construction or improvement
  supervision : Cents  -- c)
  quality : Cents      -- d)

/-- Source: Portaria 1109-I/2000 [anexo] art. 6 n.º 1 (vigor 2003-10-18). Eligible expenses: studies up to 5 %
of the works cost, plus works, supervision and quality control. -/
def eligibleExpenses (e : Expenses) : Cents :=
  min e.studies (e.works * 5 / 100) + e.works + e.supervision + e.quality

/-- Source: Portaria 1109-I/2000 [anexo] art. 6 n.os 2, 3 (vigor 2003-10-18). An expense counts only if incurred
on or after the date the application was submitted. -/
def expenseDated (applicationDate expenseDate : Date) : Bool := decide (applicationDate ≤ expenseDate)

/-- Source: Portaria 1109-I/2000 [anexo] art. 5 n.º 1 (vigor 2001-09-20). Non-repayable aid of 100 % of eligible
expenses. -/
def aid (e : Expenses) : Cents := eligibleExpenses e * 100 / 100

/-- Source: Portaria 1109-I/2000 [anexo] art. 5 n.º 2 (vigor 2001-09-20). For rural roads the national
counterpart is borne by the municipality. -/
def municipalityBearsCounterpart (k : RoadKind) : Bool := k == .rural

/-- Source: Portaria 1109-I/2000 [anexo] art. 11 n.º 1 (vigor 2003-10-18). The IFADAP contract is signed within
30 days of notification of approval. -/
def contractDeadline (notifiedOn : Date) : Date := notifiedOn.addDays 30

/-- Source: Portaria 1109-I/2000 [anexo] art. 15 n.º 2 (vigor 2003-10-18). First payment only after 5 % of the
eligible investment has been carried out. -/
def firstPaymentAllowed (executed eligibleInvestment : Cents) : Bool :=
  decide (executed * 100 ≥ eligibleInvestment * 5)

theorem aid_eq_eligible (e : Expenses) : aid e = eligibleExpenses e := by
  simp [aid]

theorem studies_share_le_5pct (e : Expenses) :
    min e.studies (e.works * 5 / 100) ≤ e.works * 5 / 100 := Int.min_le_right _ _

end Law.Acts.Varios.P2025
