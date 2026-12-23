import Law.Common
import Law.Profissoes.Ordens
import Law.Prazos.Counting

/-!
# Lei n.º 139/2015 (Estatuto da Ordem dos Contabilistas Certificados) — batch 020

## Articles formalized
* `decreto` art. 5 (transitional rules, n.ºs 2, 4, 5, 7, 8) and art. 7 (entry into force).
* `anexo` (Estatuto da OCC): arts. 12-A, 12-B (short and prolonged *justo impedimento*), 18, 20, 24,
  25, 26, 27, 28, 29, 30, 36, 37, 39, 43, 44, 45, 46, 47, 49, 52, 53.
Triaged: none.

## Modelling choices and readings
* Periods in days are calendar days through `Law.Date.toDays` (art. 47 n.º 9 says so for elections;
  elsewhere it is a reading): an act is on time when `act.toDays ≤ trigger.toDays + k`. Months and years
  use `addMonths` (same day, clamped to the end of the month) and the key order of `Law.Date`.
* Art. 7 (decreto): publication date 2015-09-07 is taken from the DB header of the act; "entra em vigor
  30 dias após a sua publicação" = publication + 30 days = 2015-10-07.
* Art. 12-A n.º 2: "na data-limite ... ou em qualquer um dos k dias consecutivos anteriores" = the
  occurrence lies in `[deadline − k, deadline]`. N.º 2 d) only gives a window for birth or adoption,
  so other parenthood situations of n.º 1 d) are never recognised (`parenthood_needs_birth_or_adoption`).
  N.º 5: the 20 days for the documents run from the extended deadline of n.º 3. N.º 6 makes the
  exemption depend only on compliance within the n.º 3 period (and the invocation of n.º 4); the
  documents of n.º 5 are not a literal condition of it (modelled as such).
* Art. 12-B: n.º 1 period of 30 days from the extended deadline of art. 12-A n.º 3; the suplente has 30
  days from that appointment deadline (n.º 4); documents 20 days from it (n.º 7).
* Art. 24 n.º 2: "suspensão se prolongue por um período superior a três anos" — at the date of the request
  the suspension (counted under n.º 6 from the end of the incompatibility) has lasted more than 3 years.
  N.º 3 is discretionary ("pode não ser exigida"): the Order *may* still demand the exam.
* Art. 26 n.º 2: the two kinds of experience are alternatives, each of three years; mixed experience is
  not summed (`mixed_experience_not_summed`, a reading).
* Art. 36 n.º 1 "por maioria" = more votes for than against. Art. 46 n.º 1 "maioria de votos dos membros
  presentes e representados" = more than half of the members present and represented (abstentions
  count against, `ar_abstention_counts_against`).
* Art. 39 n.º 6 (a representative represents at most one member) is combined with art. 45 n.º 1.
* Art. 49 n.º 5 a) "maioria absoluta dos votos expressos": blank and null votes counted as expressed
  (`Ordens.orocSingleIncl`). N.º 5 b): a list in a plural race that has an absolute majority is elected
  in the first round (implicit in the text).
* Art. 52 n.ºs 4, 6 "maioria absoluta" and n.º 7 "dois terços": of the members of the assembleia
  representativa (its size is an input; it depends on art. 39).
* A window of some months before a date is counted back from that date (`Law.Prazos.mesesAntes`): it
  starts on the corresponding day, or at the end of a shorter month.

## Findings
* `ar_third_mandate_conflict`: depends on the reading. Art. 37 n.º 1 lets the mandates of the organs
  of the Order be renewed «por uma só vez, para as mesmas funções». Art. 49 n.º 2 repeats the limit
  «com exceção dos mandatos dos membros da assembleia representativa»: inside the Statute it is the
  express exception to art. 37. Lei 2/2013 art. 15 n.º 5 limits the organs of every public
  professional association to one renewal («sendo renováveis apenas por uma vez»).
  - Lei 2/2013 prevails «sobre as normas legais ou estatutárias que as contrariem» (art. 52 n.º 1):
    a third consecutive mandate in the assembleia representativa is allowed by art. 49 n.º 2 and
    forbidden by that law;
  - art. 49 n.º 2, special and later, prevails over Lei 2/2013 as well: the third mandate is lawful.
    No defect.
* `new_electoral_assembly_impossible`: depends on the reading. Art. 47 n.º 6 orders a new assembleia
  geral eleitoral for the organs not elected, "marcada" on the results date, «a qual deve
  realizar-se no prazo de 30 dias». Art. 44 n.º 3 has the convocation of the assembly of art. 47
  «feita com 90 dias de antecedência», and art. 49 n.º 6 has elections called at least 90 days
  ahead.
  - Arts. 44 n.º 3 and 49 n.º 6 also apply to the new assembly: no date meets both periods.
  - Art. 47 n.º 6 is the special rule for the new assembly and displaces the 90 days, as art. 49
    n.º 5 b) does for the second round, also in 30 days. No defect. No theorem encodes this reading.

## Notes (not findings)
* Art. 26 n.º 4 (3 years after the course to request inscription) and art. 25 n.º 11 (2 years to request
  the exam): if "inscrição" in 26 n.º 4 is the request that opens the access process, a curricular
  candidate in the third year can request inscription but no longer the exam
  (`curricular_third_year_window`); if it is the inscription after the exam, both fit.
* Art. 12-A n.º 1 c) ("situações de parto") and d) overlap for a birth; d) always gives at least as long
  (`birth_parenthood_dominates`).
* Art. 5 n.º 4 (decreto): stages/proceedings starting on the entry-into-force day itself are not
  "posterior" (`entry_day_not_posterior`); harmless if the old regime continues.
* Art. 24 n.º 6 mentions cancellation, but the 3-year rule of n.º 2 only concerns suspension.
* Art. 47 n.º 3 repeats art. 37 n.º 2. Art. 49 n.º 5 b): a tie in the runoff is not resolved
  (`runoff_tie_unresolved`).
* Art. 39 n.º 1–2: a círculo with fewer than 4 inscribed accountants cannot field a list of 2 + 2
  (`small_circle_list_infeasible`); whether such a círculo exists is a fact outside the text.

## Left out
Art. 5 n.ºs 1, 3, 6 (decreto: continuity of regulations, inscriptions and organs, no condition);
art. 12-A n.ºs 7–8 (disciplinary qualification; portaria); art. 12-B n.ºs 3, 5; art. 20 n.ºs 3, 5;
art. 25 n.ºs 2–6, 10; art. 28 n.ºs 1, 2 b)–c), 3 (open-textured duties); art. 29 n.º 1 a)–c);
art. 30 n.º 2; art. 36 n.ºs 2–3; art. 37 n.ºs 4–9 and the judgment part of n.º 10; art. 39 n.ºs 3–5, 8;
art. 47 n.ºs 1, 4, 7; art. 49 n.ºs 1, 3; art. 53 n.º 2.
-/

namespace Law.Acts.Lei_139_2015.P020

open Law
open Law.Prazos (mesesAntes)

/-! ## Calendar helpers -/

/-- Same day `n` months later, clamped to the last day of the month. -/
def addMonths (t : Date) (n : Nat) : Date :=
  let m0 := t.m - 1 + n
  let y := t.y + m0 / 12
  let m := m0 % 12 + 1
  ⟨y, m, min t.d (Date.daysInMonth y m)⟩

/-- `act` happens at most `k` calendar days after `trigger`. -/
def withinDays (trigger act : Date) (k : Nat) : Prop := act.toDays ≤ trigger.toDays + k

/-! ## Decreto: entry into force and transitional rules -/

/-- Source: Lei 139/2015 [decreto] art. 7 (vigor 1900-01-01). Entry into force 30 days after
publication (DR n.º 174/2015, 2015-09-07). -/
def entryIntoForce : Date := Date.addDays ⟨2015, 9, 7⟩ 30

example : entryIntoForce = ⟨2015, 10, 7⟩ := by decide

/-- Source: Lei 139/2015 [decreto] art. 5 n.º 2 (vigor 1900-01-01). New organs elected within one year of
entry into force. -/
def transitionalElectionOk (election : Date) : Prop :=
  entryIntoForce ≤ election ∧ election ≤ addMonths entryIntoForce 12

/-- Source: Lei 139/2015 [decreto] art. 5 n.º 4 (vigor 1900-01-01). The new law applies only to stages and
disciplinary proceedings started after the entry-into-force date. -/
def newLawApplies (start : Date) : Prop := entryIntoForce < start

/-- Source: Lei 139/2015 [decreto] art. 5 n.º 5 (vigor 1900-01-01). Situations contrary to the Estatuto
must be regularised within 180 days of entry into force. -/
def regularisedInTime (d : Date) : Prop := withinDays entryIntoForce d 180

/-- Source: Lei 139/2015 [decreto] art. 5 n.º 7 (vigor 1900-01-01). Only mandates of organs elected after
entry into force count for the mandate limit. -/
def countedMandates (elections : List Date) : Nat :=
  (elections.filter (fun e => decide (entryIntoForce < e))).length

/-- Source: Lei 139/2015 [decreto] art. 5 n.º 8 (vigor 1900-01-01). Art. 12 of the Estatuto (suplente)
produces effects from 1 January 2016. -/
def art12Effective (d : Date) : Prop := (⟨2016, 1, 1⟩ : Date) ≤ d

theorem transitional_election_by : addMonths entryIntoForce 12 = ⟨2016, 10, 7⟩ := by decide

theorem entry_day_not_posterior : ¬ newLawApplies entryIntoForce := by
  unfold newLawApplies; decide

/-- A holder elected before entry into force and re-elected twice afterwards has only two counted
mandates. -/
theorem old_mandate_not_counted :
    countedMandates [⟨2013, 12, 1⟩, ⟨2017, 12, 1⟩, ⟨2021, 12, 1⟩] = 2 := by decide

/-! ## Art. 12-A — short *justo impedimento* -/

inductive ShortGround
  | deathClose   -- n.º 1 a)
  | deathOther   -- n.º 1 b)
  | illness      -- n.º 1 c) (illness, hospitalisation, birth, urgent assistance)
  | parenthood   -- n.º 1 d)
  deriving DecidableEq, Repr

/-- Source: Lei 139/2015 [anexo] art. 12-A n.º 2 (vigor 2024-03-01). Window before the deadline in which
the occurrence must fall: 20, 2, 15, 15 days. -/
def windowDays : ShortGround → Nat
  | .deathClose => 20 | .deathOther => 2 | .illness => 15 | .parenthood => 15

/-- Source: Lei 139/2015 [anexo] art. 12-A n.º 1 (vigor 2024-03-01) with n.º 2 d): parenthood counts only
for birth or adoption. -/
def windowApplies (g : ShortGround) (birthOrAdoption : Bool) : Bool :=
  match g with
  | .parenthood => birthOrAdoption
  | _ => true

/-- Source: Lei 139/2015 [anexo] art. 12-A n.ºs 1–2 (vigor 2024-03-01). The occurrence is a recognised
short impediment for an obligation with this deadline. -/
def recognised (g : ShortGround) (birthOrAdoption : Bool) (occ deadline : Date) : Prop :=
  windowApplies g birthOrAdoption = true ∧ occ.toDays ≤ deadline.toDays ∧
    deadline.toDays ≤ occ.toDays + windowDays g

/-- Source: Lei 139/2015 [anexo] art. 12-A n.º 3 (vigor 2024-03-01). Extra days after the deadline:
10, 4, 30 (or 60 if the illness ceased after the deadline), 60. -/
def extraDays : ShortGround → (ceasedAfterDeadline : Bool) → Nat
  | .deathClose, _ => 10
  | .deathOther, _ => 4
  | .illness, c => if c then 60 else 30
  | .parenthood, _ => 60

/-- Source: Lei 139/2015 [anexo] art. 12-A n.º 3 (vigor 2024-03-01). Extended deadline (day number). -/
def extendedDeadline (deadline : Date) (g : ShortGround) (ceased : Bool) : Nat :=
  deadline.toDays + extraDays g ceased

/-- Source: Lei 139/2015 [anexo] art. 12-A n.º 5 (vigor 2024-03-01). Documents to the AT within 20 days of
the n.º 3 deadline. -/
def documentsDeadline (deadline : Date) (g : ShortGround) (ceased : Bool) : Nat :=
  extendedDeadline deadline g ceased + 20

/-- Source: Lei 139/2015 [anexo] art. 12-A n.º 9 (vigor 2024-03-01). Covered obligations: declarative
ones and payments that cannot be made without the declaration. -/
def coveredObligation (declarative paymentNeedingDeclaration : Bool) : Bool :=
  declarative || paymentNeedingDeclaration

/-- Source: Lei 139/2015 [anexo] art. 12-A n.ºs 4 e 6 (vigor 2024-03-01). No contraordenação, criminal
liability or compensatory interest when the impediment is recognised, invoked in the declaration, and
the obligation is fulfilled within the n.º 3 period. -/
def exempt (g : ShortGround) (birthOrAdoption ceased : Bool) (occ deadline filed : Date)
    (covered invoked : Bool) : Prop :=
  covered = true ∧ recognised g birthOrAdoption occ deadline ∧ invoked = true ∧
    filed.toDays ≤ extendedDeadline deadline g ceased

theorem extra_le_60 (g : ShortGround) (c : Bool) : extraDays g c ≤ 60 := by
  cases g <;> cases c <;> decide

theorem parenthood_needs_birth_or_adoption (occ deadline : Date) :
    ¬ recognised .parenthood false occ deadline := by
  simp [recognised, windowApplies]

/-- A birth is covered by both n.º 1 c) and d); d) never gives less time. -/
theorem birth_parenthood_dominates (c : Bool) :
    extraDays .illness c ≤ extraDays .parenthood c := by cases c <;> decide

/-- Illness: the same occurrence gives 30 or 60 days depending only on whether it ended after the
deadline. -/
theorem illness_cliff (d : Date) :
    extendedDeadline d .illness true = extendedDeadline d .illness false + 30 := by
  simp [extendedDeadline, extraDays]

/-- Death of a more distant relative three days before the deadline is not an impediment. -/
theorem distant_death_three_days_before :
    ¬ recognised .deathOther true ⟨2025, 5, 28⟩ ⟨2025, 5, 31⟩ := by
  unfold recognised; decide

/-! ## Art. 12-B — prolonged *justo impedimento* and death -/

/-- Source: Lei 139/2015 [anexo] art. 12-B n.º 1 (vigor 2024-03-01). Suplente appointed within 30 days of
the art. 12-A n.º 3 deadline (c) or d)). -/
def suplenteAppointmentDeadline (deadline : Date) (g : ShortGround) (ceased : Bool) : Nat :=
  extendedDeadline deadline g ceased + 30

/-- Source: Lei 139/2015 [anexo] art. 12-B n.º 4 (vigor 2024-03-01). The suplente fulfils the overdue
obligations within 30 days of the appointment deadline. -/
def suplenteComplianceDeadline (deadline : Date) (g : ShortGround) (ceased : Bool) : Nat :=
  suplenteAppointmentDeadline deadline g ceased + 30

/-- Source: Lei 139/2015 [anexo] art. 12-B n.º 7 (vigor 2024-03-01). Proof of impediment within 20 days of
the appointment deadline. -/
def prolongedDocumentsDeadline (deadline : Date) (g : ShortGround) (ceased : Bool) : Nat :=
  suplenteAppointmentDeadline deadline g ceased + 20

/-- Source: Lei 139/2015 [anexo] art. 12-B n.º 8 (vigor 2024-03-01). Under n.º 2 the client entity
communicates to the Order within 30 days of the appointment deadline. -/
def entityCommunicationOk (deadline : Date) (g : ShortGround) (ceased : Bool) (comm : Date) : Prop :=
  comm.toDays ≤ suplenteAppointmentDeadline deadline g ceased + 30

/-- Source: Lei 139/2015 [anexo] art. 12-B n.º 6 (vigor 2024-03-01). The suplente may take over the
technical responsibility of those entities only 24 months after ceasing, unless expressly authorised. -/
def suplenteMayTakeOver (cessation takeover : Date) (authorised : Bool) : Prop :=
  authorised = true ∨ addMonths cessation 24 < takeover

/-- Source: Lei 139/2015 [anexo] art. 12-B n.º 9 (vigor 2024-03-01). On death, the entity names an
accountant within 30 days of the death. -/
def deathNominationOk (death nomination : Date) : Prop := withinDays death nomination 30

/-- Source: Lei 139/2015 [anexo] art. 12-B n.º 10 (vigor 2024-03-01). Obligations whose deadline falls from
15 days before to 60 days after the death. -/
def deathCovered (death obligationDeadline : Date) : Prop :=
  obligationDeadline.toDays + 15 ≥ death.toDays ∧ obligationDeadline.toDays ≤ death.toDays + 60

/-- Source: Lei 139/2015 [anexo] art. 12-B n.º 10 (vigor 2024-03-01). The nominee has 30 days after the
nomination deadline (death + 30) to file the certificate and the covered obligations. -/
def deathComplianceDeadline (death : Date) : Nat := death.toDays + 30 + 30

/-- Worst case of the prolonged regime: the suplente's deadline is at most 120 days after the original
deadline. -/
theorem prolonged_worst_case (d : Date) (g : ShortGround) (c : Bool) :
    suplenteComplianceDeadline d g c ≤ d.toDays + 120 := by
  have := extra_le_60 g c
  simp only [suplenteComplianceDeadline, suplenteAppointmentDeadline, extendedDeadline]; omega

/-- Death: a covered obligation is late by at most 75 days. -/
theorem death_max_delay (death o : Date) (h : deathCovered death o) :
    deathComplianceDeadline death ≤ o.toDays + 75 := by
  unfold deathCovered at h; unfold deathComplianceDeadline; omega

/-- Death: the last covered obligation (due 60 days after the death) gets no extra time. -/
theorem death_last_covered_no_extra (death o : Date) (h : o.toDays = death.toDays + 60) :
    deathComplianceDeadline death = o.toDays := by
  unfold deathComplianceDeadline; omega

/-! ## Art. 18 — inscription request -/

/-- Source: Lei 139/2015 [anexo] art. 18 n.º 1 b) (vigor 1900-01-01); DL 47344/1966 [anexo] art.
279 c) (vigor 1900-01-01), counted back. Criminal record issued within the three months before
delivery. -/
def criminalRecordFresh (issued delivered : Date) : Prop :=
  mesesAntes delivered 3 ≤ issued ∧ issued ≤ delivered

/-- Delivery on 31 May: the record may be of 28 February, not of the 27th. -/
example :
    criminalRecordFresh ⟨2026, 2, 28⟩ ⟨2026, 5, 31⟩ ∧
    ¬ criminalRecordFresh ⟨2026, 2, 27⟩ ⟨2026, 5, 31⟩ := by
  unfold criminalRecordFresh
  decide

/-- Source: Lei 139/2015 [anexo] art. 18 n.º 1 (vigor 1900-01-01). Complete request: identification,
fresh criminal record, academic qualifications, filed electronically. -/
def inscriptionRequestComplete (electronic hasId hasDegree : Bool) (issued delivered : Date) : Prop :=
  electronic = true ∧ hasId = true ∧ hasDegree = true ∧ criminalRecordFresh issued delivered

example : criminalRecordFresh ⟨2025, 11, 30⟩ ⟨2026, 2, 28⟩ := by unfold criminalRecordFresh; decide
example : ¬ criminalRecordFresh ⟨2025, 11, 30⟩ ⟨2026, 3, 1⟩ := by unfold criminalRecordFresh; decide

/-! ## Art. 20 — accounting firms -/

/-- Source: Lei 139/2015 [anexo] art. 20 n.º 1 (vigor 1900-01-01). Firms providing accounting services that
are not professional companies of accountants need one technical director per establishment. -/
def directorsOk (accountingObject isProfessionalCompany : Bool) (establishments directors : Nat) : Prop :=
  accountingObject = true → isProfessionalCompany = false → establishments ≤ directors

/-- Source: Lei 139/2015 [anexo] art. 20 n.ºs 2 e 4 (vigor 1900-01-01). The director communicates within
15 days of designation; omission is a disciplinary matter. -/
def directorDisciplinaryLiable (designation : Date) (communication : Option Date) : Prop :=
  match communication with
  | none => True
  | some c => ¬ withinDays designation c 15

/-! ## Art. 24 — lifting the suspension -/

/-- Source: Lei 139/2015 [anexo] art. 24 n.ºs 2 e 6 (vigor 2024-03-01). The Order may require a written
exam when the suspension exceeds three years; for incompatibility with public office the period runs
only from the end of the incompatibility. -/
def examMayBeRequired (suspensionStart : Date) (incompatibilityEnd : Option Date) (request : Date) :
    Prop :=
  addMonths (incompatibilityEnd.getD suspensionStart) 36 < request

/-- Source: Lei 139/2015 [anexo] art. 24 n.º 3 (vigor 2024-03-01). The exam may be waived when the member
shows related work during the suspension (discretionary). -/
def examWaivable (relatedWork : Bool) : Bool := relatedWork

/-- Source: Lei 139/2015 [anexo] art. 24 n.ºs 1 e 4 (vigor 2024-03-01). A request to lift a voluntary
suspension, at any time, instructed with the criminal record. -/
def liftRequestOk (suspendedAtOwnRequest withCriminalRecord : Bool) : Bool :=
  suspendedAtOwnRequest && withCriminalRecord

/-- However long the suspension, no exam within three years after the incompatibility ended. -/
theorem incompatibility_resets (s e r : Date) (h : r ≤ addMonths e 36) :
    ¬ examMayBeRequired s (some e) r := by
  unfold examMayBeRequired; simp only [Option.getD]
  intro h'; exact absurd (Nat.lt_of_lt_of_le h' h) (Nat.lt_irrefl _)

/-! ## Art. 25–27 — access to the profession -/

/-- Source: Lei 139/2015 [anexo] art. 25 n.º 1 (vigor 2024-03-01). Two access routes. -/
inductive AccessRoute | curricular | professional
  deriving DecidableEq, Repr

/-- Source: Lei 139/2015 [anexo] art. 25 n.º 7 (vigor 2024-03-01). At least one formative period and one
training phase per semester. -/
def semesterOfferOk (formativePeriods trainingPhases : Nat) : Prop :=
  1 ≤ formativePeriods ∧ 1 ≤ trainingPhases

/-- Source: Lei 139/2015 [anexo] art. 25 n.º 8 (vigor 2024-03-01). Enrolment in the stage or training phase
lasts at most nine months. -/
def stageDurationOk (months : Nat) : Prop := months ≤ 9

/-- Source: Lei 139/2015 [anexo] art. 25 n.º 9 (vigor 2024-03-01) with art. 27 n.º 2. Final exam within 12
months of complete formalisation, plus the days of an authorised suspension. -/
def examDeadline (formalised : Date) (suspensionDays : Nat) : Date :=
  Date.addDays (addMonths formalised 12) suspensionDays

/-- Source: Lei 139/2015 [anexo] art. 25 n.º 11 (vigor 2024-03-01). Request for the exam within two years of
the end of the academic basis, or of the master/doctorate for those who continue their studies. -/
def examRequestOk (academicEnd : Date) (postgraduateEnd : Option Date) (request : Date) : Prop :=
  request ≤ addMonths (postgraduateEnd.getD academicEnd) 24

/-- Source: Lei 139/2015 [anexo] art. 25 n.º 12 (vigor 2024-03-01). Insurance is not mandatory during the
professional stage. -/
def insuranceMandatoryDuringStage : Bool := false

/-- Source: Lei 139/2015 [anexo] art. 26 n.ºs 1–3 (vigor 2024-03-01). Dispensed from the professional
stage: integrated curricular stage, or (proven) three years of private or of public accounting
experience. -/
def stageDispensed (curricularStage proven : Bool) (privateMonths publicMonths : Nat) : Prop :=
  curricularStage = true ∨ (proven = true ∧ (36 ≤ privateMonths ∨ 36 ≤ publicMonths))

/-- Source: Lei 139/2015 [anexo] art. 26 n.º 4 (vigor 2024-03-01). Curricular-stage candidates may request
inscription up to three years after completing the course. -/
def curricularInscriptionOk (courseEnd request : Date) : Prop := request ≤ addMonths courseEnd 36

theorem mixed_experience_not_summed : ¬ stageDispensed false true 24 24 := by
  unfold stageDispensed; decide

/-- Art. 26 n.º 4 vs art. 25 n.º 11: in the third year after the course the inscription may still be
requested but the exam no longer (see the note in the header). -/
theorem curricular_third_year_window :
    curricularInscriptionOk ⟨2023, 7, 15⟩ ⟨2025, 12, 1⟩ ∧
      ¬ examRequestOk ⟨2023, 7, 15⟩ none ⟨2025, 12, 1⟩ := by
  unfold curricularInscriptionOk examRequestOk; decide

/-- Source: Lei 139/2015 [anexo] art. 27 n.º 2 (vigor 2024-03-01). Suspension of at least 60 days and at
most one year. -/
def suspensionOk (start finish : Date) : Prop :=
  start.toDays + 60 ≤ finish.toDays ∧ finish ≤ addMonths start 12

/-- Source: Lei 139/2015 [anexo] art. 27 n.ºs 1 e 3 (vigor 2024-03-01). For a stage, the request is joint
(patron and trainee); decision notified within 30 days of receipt. -/
def suspensionRequestOk (route : AccessRoute) (patronAgrees traineeAgrees : Bool) : Bool :=
  match route with
  | .professional => patronAgrees && traineeAgrees
  | .curricular => traineeAgrees

/-- Source: Lei 139/2015 [anexo] art. 27 n.º 3 (vigor 2024-03-01). Decision notified within 30 days of
receipt of the request. -/
def suspensionDecisionOnTime (receipt notification : Date) : Prop := withinDays receipt notification 30

/-! ## Art. 28–30 — trainees and patrons -/

/-- Source: Lei 139/2015 [anexo] art. 28 n.º 2 a) (vigor 2024-03-01). Changes of stage domicile and other
relevant facts communicated in writing within five days. -/
def changeCommunicatedOk (change comm : Date) : Prop := withinDays change comm 5

/-- Source: Lei 139/2015 [anexo] art. 28 n.ºs 4–5 (vigor 2024-03-01). Access fees: none with proven economic
hardship on request; deferral is a decision of the conselho de supervisão (input). -/
def accessFeeDueNow (fee : Cents) (hardshipProven requested deferralGranted : Bool) : Cents :=
  if hardshipProven && requested then 0 else if deferralGranted then 0 else fee

/-- Source: Lei 139/2015 [anexo] art. 29 n.ºs 1 d) e 2 (vigor 2024-03-01). When the stage involves work
(presumed), pay of at least the RMMG plus 25 %. -/
def traineePayOk (rmmg pay : Cents) (presumptionRebutted : Bool) : Prop :=
  presumptionRebutted = false → 5 * rmmg ≤ 4 * pay

/-- Source: Lei 139/2015 [anexo] art. 30 n.º 1 (vigor 1900-01-01). Patron: effective and continuous
practice in the last five years; no sanction graver than a warning in the last five years. -/
def patronEligible (continuousMonths : Nat) (graverThanWarningLast5y : Bool) : Prop :=
  60 ≤ continuousMonths ∧ graverThanWarningLast5y = false

theorem presumed_pay_floor (rmmg pay : Cents) (h : traineePayOk rmmg pay false) (hr : 0 ≤ rmmg) :
    rmmg ≤ pay := by
  unfold traineePayOk at h; have := h rfl; unfold Cents at *; omega

/-! ## Art. 36, 45, 46, 53 — majorities and quorum -/

/-- Source: Lei 139/2015 [anexo] art. 36 n.º 1 (vigor 1900-01-01). Collegial organs decide by majority
(more for than against). -/
def collegialPasses (yes no : Nat) : Prop := yes > no

/-- Source: Lei 139/2015 [anexo] art. 45 n.ºs 1–2 (vigor 1900-01-01) with art. 39 n.º 6. Quorum: first call
a majority present or represented; second call any number. -/
def arQuorum (members present represented : Nat) (secondCall : Bool) : Prop :=
  represented ≤ present ∧ (secondCall = true ∨ 2 * (present + represented) > members)

/-- Source: Lei 139/2015 [anexo] art. 46 n.ºs 1–2 (vigor 1900-01-01). AR deliberation: on the agenda, lawful,
and more than half of the members present and represented in favour. -/
def arPasses (yes presentAndRepresented : Nat) (onAgenda lawful : Bool) : Prop :=
  onAgenda = true ∧ lawful = true ∧ 2 * yes > presentAndRepresented

/-- Source: Lei 139/2015 [anexo] art. 52 n.º 1 (vigor 2024-03-01). President (bastonário), vice-president
and five vogais. -/
def cdMembers : Nat := 1 + 1 + 5

/-- Source: Lei 139/2015 [anexo] art. 53 n.º 1 (vigor 1900-01-01). The conselho diretivo (7 members, art.
52) meets at the written request of a majority of its members. -/
def cdMeetingRequestOk (requesters : Nat) : Prop := 2 * requesters > cdMembers

theorem ar_abstention_counts_against :
    collegialPasses 4 3 ∧ ¬ arPasses 4 10 true true := by
  unfold collegialPasses arPasses; decide

/-- With one-to-one representation, slightly more than a quarter of the members physically present give
a first-call quorum. -/
theorem quorum_quarter_present (n p : Nat) (h : 4 * p > n) : arQuorum n p p false := by
  unfold arQuorum; omega

theorem quorum_needs_quarter (n p r : Nat) (h : arQuorum n p r false) : 4 * p > n := by
  unfold arQuorum at h; simp at h; omega

theorem cd_request_four : cdMeetingRequestOk 4 ∧ ¬ cdMeetingRequestOk 3 := by
  unfold cdMeetingRequestOk cdMembers; decide

/-! ## Art. 37, 49 — mandates and elections -/

/-- Source: Lei 139/2015 [anexo] art. 37 n.º 1 (vigor 2024-03-01). Four-year mandates, renewable once, for
every organ. `c` lists the consecutive mandates (months) in the same functions. -/
def art37MandateOk (c : List Nat) : Prop := c.length ≤ 2 ∧ ∀ d ∈ c, d ≤ 48

/-- Source: Lei 139/2015 [anexo] art. 49 n.ºs 1–2 (vigor 2024-03-01). Four-year mandates, renewable once,
except for members of the assembleia representativa. -/
def art49MandateOk (isAR : Bool) (c : List Nat) : Prop :=
  (isAR = true ∨ c.length ≤ 2) ∧ ∀ d ∈ c, d ≤ 48

/-- Source: Lei 139/2015 [anexo] art. 37 n.º 2 (vigor 2024-03-01); art. 47 n.º 3 (vigor 2024-03-01).
Elections in the last quarter of the election year; mandates start on 1 January of the next year. -/
def electionDateOk (e : Date) : Prop := 10 ≤ e.m ∧ e.m ≤ 12

def mandateStart (e : Date) : Date := ⟨e.y + 1, 1, 1⟩

/-- Source: Lei 139/2015 [anexo] art. 37 n.ºs 3 e 10 (vigor 2024-03-01). At most one elected office; no
office while holding a public-service leading post or a manifest conflict of interest (input). -/
def officeHolderOk (officesElected : Nat) (publicLeadingPost conflict : Bool) : Prop :=
  officesElected ≤ 1 ∧ publicLeadingPost = false ∧ conflict = false

/-- Finding that depends on the reading: a third consecutive mandate of an AR member is allowed by
art. 49 n.º 2 and forbidden by Lei 2/2013 art. 15 n.º 5, if that law prevails over the Statute. No
defect if art. 49 n.º 2 prevails as the special and later rule. Art. 37 n.º 1 also forbids it, but
art. 49 n.º 2 is the express exception to that article. -/
theorem ar_third_mandate_conflict :
    art49MandateOk true [48, 48, 48] ∧ ¬ art37MandateOk [48, 48, 48] ∧
      ¬ Law.Profissoes.Ordens.lappMandateOk [48, 48, 48] := by
  unfold art49MandateOk art37MandateOk Law.Profissoes.Ordens.lappMandateOk; decide

/-- For every other organ the two articles agree. -/
theorem non_ar_mandates_agree (c : List Nat) : art49MandateOk false c ↔ art37MandateOk c := by
  unfold art49MandateOk art37MandateOk; simp

/-- Source: Lei 139/2015 [anexo] art. 49 n.º 5 a) (vigor 2024-03-01). A single list needs an absolute
majority of the votes expressed (blank and null counted). -/
def singleListElected (v blank null : Nat) : Prop := Law.Profissoes.Ordens.orocSingleIncl v blank null

/-- Source: Lei 139/2015 [anexo] art. 49 n.º 5 b) (vigor 2024-03-01). Plural race: absolute majority in the
first round, else runoff (within 30 days) between the two most voted, won by more valid votes. -/
def pluralFirstRound (w : Nat) (others : List Nat) : Prop := Law.Profissoes.Ordens.oaElected w others

def runoffWinner (a b : Nat) : Prop := a > b

/-- Source: Lei 139/2015 [anexo] art. 49 n.º 5 b) (vigor 2024-03-01). Runoff held within 30 days. -/
def runoffOnTime (firstRound runoff : Date) : Prop :=
  firstRound.toDays < runoff.toDays ∧ withinDays firstRound runoff 30

/-- Source: Lei 139/2015 [anexo] art. 49 n.ºs 4 e 6 (vigor 2024-03-01). Lists published at least 30 days
before; elections scheduled at least 90 days ahead. -/
def electionScheduleOk (scheduled listsPublished election : Date) : Prop :=
  listsPublished.toDays + 30 ≤ election.toDays ∧ scheduled.toDays + 90 ≤ election.toDays

theorem runoff_tie_unresolved (a : Nat) : ¬ runoffWinner a a := by
  unfold runoffWinner; omega

/-! ## Art. 39, 43, 44, 47 — assembleia representativa and electoral assembly -/

/-- Source: Lei 139/2015 [anexo] art. 39 n.º 1 (vigor 2024-03-01). One member per 1000 (or fraction)
inscribed in the círculo, at least two. -/
def circleSeats (inscribed : Nat) : Nat := max 2 ((inscribed + 999) / 1000)

/-- Source: Lei 139/2015 [anexo] art. 39 n.º 2 (vigor 2024-03-01). Minimum number of substitutes: seats
divided by three rounded up, at least two. -/
def minSubstitutes (seats : Nat) : Nat := max 2 ((seats + 2) / 3)

/-- Source: Lei 139/2015 [anexo] art. 39 n.ºs 6–7 (vigor 2024-03-01). A representative represents at most
one member; no representation in the electoral assembly. -/
def representationOk (represented : Nat) (electoral : Bool) : Prop :=
  represented ≤ (if electoral then 0 else 1)

theorem circle_seats_examples :
    circleSeats 1000 = 2 ∧ circleSeats 3001 = 4 ∧ minSubstitutes 4 = 2 ∧ minSubstitutes 7 = 3 := by
  decide

theorem circle_seats_monotone (a b : Nat) (h : a ≤ b) : circleSeats a ≤ circleSeats b := by
  unfold circleSeats
  have : (a + 999) / 1000 ≤ (b + 999) / 1000 := Nat.div_le_div_right (by omega)
  omega

theorem small_circle_list_infeasible (n : Nat) (h : n < 4) :
    n < circleSeats n + minSubstitutes (circleSeats n) := by
  unfold circleSeats minSubstitutes; omega

/-- Source: Lei 139/2015 [anexo] art. 43 n.º 1 (vigor 2024-03-01). Ordinary sessions: first quarter
(accounts) and December (plan and budget). -/
def ordinarySessionOk (accounts : Bool) (d : Date) : Prop :=
  if accounts then 1 ≤ d.m ∧ d.m ≤ 3 else d.m = 12

/-- Source: Lei 139/2015 [anexo] art. 43 n.º 2 (vigor 2024-03-01). Extraordinary session at the request of
an organ listed, the president of the mesa, or at least 1 % of the effective members in full rights. -/
def extraordinaryRequestOk (byListedOrgan : Bool) (effectiveMembers requesters : Nat) : Prop :=
  byListedOrgan = true ∨ effectiveMembers ≤ 100 * requesters

/-- Source: Lei 139/2015 [anexo] art. 44 n.ºs 2–4 (vigor 2024-03-01). Convocation at least 15 days ahead
(8 in justified exceptional cases); the electoral assembly of art. 47 with 90 days. -/
def convocationOk (electoral exceptional : Bool) (conv meeting : Date) : Prop :=
  conv.toDays + (if electoral then 90 else if exceptional then 8 else 15) ≤ meeting.toDays

/-- Source: Lei 139/2015 [anexo] art. 47 n.º 2 (vigor 2024-03-01). Voters: effective members, natural
persons, inscription in force, full rights. -/
def mayVote (effective natural inForce fullRights : Bool) : Bool :=
  effective && natural && inForce && fullRights

/-- Source: Lei 139/2015 [anexo] art. 47 n.ºs 5 e 9 (vigor 2024-03-01). Results within 5 days (in person or
by post) or 48 hours (electronic), calendar days. -/
def resultsOnTime (electronic : Bool) (vote results : Date) : Prop :=
  withinDays vote results (if electronic then 2 else 5)

/-- Source: Lei 139/2015 [anexo] art. 47 n.º 6 (vigor 2024-03-01). On the results date a new assembly is
called for the organs not elected, to be held within 30 days. -/
def newAssemblyOk (results newAssembly : Date) : Prop := withinDays results newAssembly 30

/-- Finding that depends on the reading: if the 90 days of arts. 44 n.º 3 and 49 n.º 6 also apply to
the new electoral assembly of art. 47 n.º 6 (called on the results date), it cannot take place
within 30 days. If art. 47 n.º 6 is a special rule, there is no defect. -/
theorem new_electoral_assembly_impossible (results a : Date) :
    ¬ (newAssemblyOk results a ∧ convocationOk true false results a) := by
  unfold newAssemblyOk withinDays convocationOk; simp; omega

/-! ## Art. 52 — conselho diretivo -/

/-- Source: Lei 139/2015 [anexo] art. 52 n.º 4 (vigor 2024-03-01). Rejection proposed by a quarter of the AR
members and approved by absolute majority (of the members). -/
def nominationRejected (arMembers proposers yes : Nat) : Prop :=
  arMembers ≤ 4 * proposers ∧ 2 * yes > arMembers

/-- Source: Lei 139/2015 [anexo] art. 52 n.ºs 6–7 (vigor 2024-03-01). New proposal within 15 days; it can be
rejected only by two thirds. -/
def newProposalOnTime (rejection proposal : Date) : Prop := withinDays rejection proposal 15

def newProposalRejected (arMembers yes : Nat) : Prop := 3 * yes ≥ 2 * arMembers

/-- Source: Lei 139/2015 [anexo] art. 52 n.º 8 (vigor 2024-03-01). Censure motions voted only eight days
after presentation. -/
def censureVoteAllowed (presented vote : Date) : Prop := presented.toDays + 8 ≤ vote.toDays

theorem two_thirds_harder (n y : Nat) (hn : 0 < n) (h : newProposalRejected n y) : 2 * y > n := by
  unfold newProposalRejected at h; omega

end Law.Acts.Lei_139_2015.P020
