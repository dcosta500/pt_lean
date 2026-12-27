import Law.Common

/-!
# Lei 145/2015 [anexo] (Estatuto da Ordem dos Advogados): disciplinary procedure, quotas, accounts, cédula,
# stage, inscription, foreign associative organisations

## Articles formalized
* 143 (non-compliance with the sanction): suspension of the inscription when the cédula is not delivered in 15
  days, the fine not paid in three months, or the restitution of art. 130 n.ºs 8-9 not done in 15 days.
* 146 (deadlines): default 10-day deadline. 147 (impediments): 8-day decision, who decides.
* 149 (distribution): redistribution triggers, eligibility of outside instructors (n.º 4).
* 151 (instruction): 180 days + at most 180 more; witness caps (3 per fact, 10 in total, excess "não escritos").
* 155 (notification of the accusation): mode of notification, address, public-hearing condition, edital 20 days.
* 156 (defence): 20 days; 30-60 days fixed by the relator when notified abroad or by edital; justo impedimento.
* 157 (defence filing): witness caps, relator's extra witnesses, refusal of diligências.
* 158 (new diligências): 60 days + 30. 159 (final report): 10 + 10 + 5 days.
* 160 (judgment): direct vote vs. 5-day "vista" per requesting member. 161 (public hearing): 30 days, quorum
  four fifths, one adjournment, 5 witnesses, 30 minutes of oral pleadings.
* 165 (appeal): 15 days from notification / 30 from the edital, admissibility, 15-day answer.
* 170, 171 (revision): 15-day answer, witness restriction, 10 + 5 days, two-thirds of members, no reformatio in
  pejus.
* 178 (unfitness proceedings): always a public hearing, two thirds of the votes of all members.
* 179 (rehabilitation): 10 years since conviction plus judicial rehabilitation; three years of conduct.
* 180 (quotas): more than 12 months of arrears, dispensation, extinction by voluntary payment, equal split, 60 days.
* 182 (accounts): calendar of accounts and budget deadlines, certification within 30 days.
* 187 (cédula): restitution in 15 days or judicial seizure.
* 192 (patrons): five years of effective exercise, no sanction above multa, one OA-appointed trainee at a time.
* 199 (inscription): stage or the two exemptions, tirocínio of at most six months.
* 211 (foreign associative organisations): equiparação to sociedades de advogados.
* 212 (other providers): registration duty, coima 2 500 to 25 000 euros.

## Modelling choices and readings
* The quotas are unpaid since a given day, and «superior a 12 meses» is read from date to date
  (DL 47344/1966 [anexo] art. 279 c)): more than twelve months from the day after the last one of
  them, and not only when one more month is complete.
* Durations are in days (art. 146 n.º 1 sends counting to the CPP, not modelled); the three months of 143 b) use a
  calendar month addition with the day clamped to the end of the month (`addMonths`), a modelling choice.
* Disciplinary sanctions are ranked in the order of art. 130 n.º 1 a)-f) (read from the DB): advertência < censura <
  multa (c) < multa (d) < suspensão < expulsão.
* 151 n.º 9-10 / 157 n.º 2: witnesses are a list of counts per fact, in the order given; the excess over 3 per fact is
  dropped first, then the excess over 10 in total (the later names are "não escritos").
* 155 n.ºs 3-4: when the arguido consented to e-mail but is abroad or his residence is unknown, the text does not
  rank the two rules. Flag `edictPrevails`; `notification_readings_differ` shows the readings differ exactly there.
* 211 n.º 1: "caiba maioritariamente aos profissionais ... ou a outras organizações associativas" is read as the
  combined holding of professionals and qualifying organisations (reading A); the separate reading (B: either group
  alone holds a majority) implies A but not conversely (`org_combined_reading_wider`).
* 171 n.º 4 / 178 n.º 3: thresholds are over all members of the council, not over votes cast.
* Judgment facts (justo impedimento, motivo justificado, circunstâncias que o justifiquem, justificação atendível,
  manifesta dignidade, conveniência) are `Bool` inputs.

## Notes (not findings)
* 199 n.º 1 (vigor 2024-04-01) refers to "n.º 9 do artigo 195.º" as the conclusion of the stage; the DB text of
  195 (vigor 1900-01-01) has the stage ending with the prova de agregação in n.º 6, and n.º 9 is about regulation by
  the conselho geral. Most likely art. 195 was renumbered by the same amendment and the DB has the older text:
  treated as a DB artefact; `stageConcluded` is an input.
* 143 a) also orders "suspensão da inscrição" of an advogado expelled who keeps the cédula; for expulsion this adds
  nothing to the effect of the sanction itself. 187 n.º 4 gives the same 15 days with a different consequence
  (judicial seizure); the two consequences are cumulative.
* 151 n.º 5 has the extension of the instruction granted by the presidente do conselho, 158 n.º 2 by the conselho.
* 149 n.º 4 asks for "há mais de cinco anos" of inscription (strict), 192 n.º 2 for "pelo menos, cinco anos" of
  effective exercise (inclusive): different measures, not compared.
* `max_statutory_span` bounds the statutory phases from distribution to the start of the public hearing.

## Findings
None.

## Left out
Remissions to the CPP (146 n.º 1, 147 n.º 1), electronic processing (149 n.º 5), the content of the evidence and
reports, the functions of the patron (192 n.ºs 1, 5), the ESNL standard and Tribunal de Contas jurisdiction
(182 n.ºs 3, 9), the cédula's model and emolument (187 n.ºs 2, 5), and the advances of 180 n.º 8.
-/

namespace Law.Acts.Lei_145_2015.P014

open Law

/-! ## Shared: sanctions (art. 130 n.º 1, read from the DB) -/

/-- Source: Lei 145/2015 [anexo] art. 130 n.º 1 (vigor 1900-01-01). The six disciplinary sanctions, in order. -/
inductive Sanction where
  | advertencia | censura | multaComarca | multaRelacao | suspensao | expulsao
  deriving DecidableEq, Repr

/-- Rank in the order of art. 130 n.º 1 a)-f). -/
def Sanction.rank : Sanction → Nat
  | .advertencia => 0 | .censura => 1 | .multaComarca => 2 | .multaRelacao => 3
  | .suspensao => 4 | .expulsao => 5

/-- Calendar month addition with the day clamped to the last day of the target month (modelling choice). -/
def addMonths (t : Date) (k : Nat) : Date :=
  let m0 := t.m - 1 + k
  let y := t.y + m0 / 12
  let m := m0 % 12 + 1
  ⟨y, m, min t.d (Date.daysInMonth y m)⟩

/-! ## Art. 143 -/

/-- Facts after the decision becomes final; days counted from the date the lawyer is deemed notified. -/
structure FinalDecision where
  notified : Date
  sanction : Sanction
  /-- day count from notification at which the cédula was delivered (`none` = not delivered) -/
  cedulaDeliveredDay : Option Nat
  /-- date the fine was paid (`none` = unpaid) -/
  finePaid : Option Date
  /-- a restitution under art. 130 n.ºs 8-9 was ordered -/
  restitutionOrdered : Bool
  restitutionDoneDay : Option Nat

def doneWithin (x : Option Nat) (k : Nat) : Bool :=
  match x with | some d => d ≤ k | none => false

/-- Source: Lei 145/2015 [anexo] art. 143 (vigor 1900-01-01). The president must suspend the inscription when, at
`today`, the cédula was not delivered in 15 days (expulsion or suspension), the fine not paid in three months, or the
restitution of art. 130 n.ºs 8-9 not done in 15 days. -/
def mustSuspendInscription (f : FinalDecision) (today : Date) : Bool :=
  let elapsed := today.toDays - f.notified.toDays
  let a := (f.sanction == .expulsao || f.sanction == .suspensao) && elapsed > 15 &&
    !doneWithin f.cedulaDeliveredDay 15
  let isFine := f.sanction == .multaComarca || f.sanction == .multaRelacao
  let deadline := addMonths f.notified 3
  let paidInTime := match f.finePaid with | some p => decide (p ≤ deadline) | none => false
  let b := isFine && decide (deadline < today) && !paidInTime
  let c := f.restitutionOrdered && elapsed > 15 && !doneWithin f.restitutionDoneDay 15
  a || b || c

/-- Advertência or censura without restitution order can never trigger art. 143. -/
theorem light_sanction_never_suspends (f : FinalDecision) (t : Date)
    (hs : f.sanction = .advertencia ∨ f.sanction = .censura) (hr : f.restitutionOrdered = false) :
    mustSuspendInscription f t = false := by
  unfold mustSuspendInscription
  rcases hs with h | h <;> simp [h, hr]

/-! ## Art. 146, 147 -/

/-- Source: Lei 145/2015 [anexo] art. 146 n.º 2 (vigor 1900-01-01). Deadline for any act: the special one, else 10 days. -/
def actDeadline (special : Option Nat) : Nat := special.getD 10

/-- Who raised the incident: the relator or another member of the council. -/
inductive IncidentTarget | relator | otherMember deriving DecidableEq, Repr

inductive Decider | designatingEntity | councilPresident deriving DecidableEq, Repr

/-- Source: Lei 145/2015 [anexo] art. 147 n.ºs 2-3 (vigor 1900-01-01). Who decides the impediment/escusa/recusa
incident, within 8 days for the relator's case; if upheld against the relator a new relator is designated. -/
def incidentDecider : IncidentTarget → Decider
  | .relator => .designatingEntity
  | .otherMember => .councilPresident

/-- Source: Lei 145/2015 [anexo] art. 147 n.º 2 (vigor 1900-01-01). Maximum days to decide the incident. -/
def incidentDeadline : Nat := 8

/-- Source: Lei 145/2015 [anexo] art. 147 n.º 2 (vigor 1900-01-01). A new relator is designated iff the incident
concerns the relator and is upheld. -/
def newRelatorAfterIncident (t : IncidentTarget) (upheld : Bool) : Bool := t == .relator && upheld

/-! ## Art. 149 -/

/-- Source: Lei 145/2015 [anexo] art. 149 n.ºs 2-3 (vigor 2024-04-01). New distribution: permanent impediment of the
relator, temporary impediment when circumstances justify it, or escusa accepted by the president. -/
def redistribute (permanentImp temporaryImp circumstancesJustify escusaAccepted : Bool) : Bool :=
  permanentImp || (temporaryImp && circumstancesJustify) || escusaAccepted

/-- Source: Lei 145/2015 [anexo] art. 149 n.º 4 (vigor 2024-04-01). An outside lawyer may be given the instruction if
inscribed through the region for more than five years (whole years completed) and with no sanction above
advertência. -/
def instructorEligible (yearsInRegion : Nat) (worst : Option Sanction) : Bool :=
  decide (yearsInRegion > 5) && (match worst with | none => true | some s => decide (s.rank ≤ 0))

/-! ## Art. 151 -/

/-- Source: Lei 145/2015 [anexo] art. 151 n.ºs 4-5 (vigor 1900-01-01). Maximum length of the instruction from
distribution: 180 days, plus an extension of at most 180 days for exceptional complexity or justified reasons. -/
def instructionMax (extensionGranted : Bool) (extension : Nat) : Nat :=
  180 + (if extensionGranted then min extension 180 else 0)

theorem instruction_le_360 (g : Bool) (e : Nat) : instructionMax g e ≤ 360 := by
  unfold instructionMax; cases g <;> simp <;> omega

/-- Truncate a list of witness counts per fact to `perFact` each and `total` overall, in order. -/
def capWitnesses (perFact total : Nat) : List Nat → List Nat
  | [] => []
  | w :: ws => let k := min (min w perFact) total; k :: capWitnesses perFact (total - k) ws

/-- Source: Lei 145/2015 [anexo] art. 151 n.ºs 9-10 (vigor 1900-01-01). Witnesses retained in the instruction phase
for each side: at most 3 per fact, 10 in total; names beyond the limit are "não escritos". -/
def instructionWitnesses (perFactCounts : List Nat) : List Nat := capWitnesses 3 10 perFactCounts

theorem capWitnesses_sum_le (p : Nat) : ∀ (t : Nat) (l : List Nat), (capWitnesses p t l).sum ≤ t
  | _, [] => by simp [capWitnesses]
  | t, w :: ws => by
    have ih := capWitnesses_sum_le p (t - min (min w p) t) ws
    simp only [capWitnesses, List.sum_cons]; omega

theorem capWitnesses_each_le (p : Nat) : ∀ (t : Nat) (l : List Nat), ∀ x ∈ capWitnesses p t l, x ≤ p
  | _, [] => by simp [capWitnesses]
  | t, w :: ws => by
    intro x hx
    simp only [capWitnesses, List.mem_cons] at hx
    rcases hx with h | h
    · omega
    · exact capWitnesses_each_le p _ ws x h

/-! ## Art. 155 -/

inductive NotifMode | personalOrPost | email | edict deriving DecidableEq, Repr

/-- Source: Lei 145/2015 [anexo] art. 155 n.ºs 1-4 (vigor 2024-04-01). Mode of notifying the accusation. When the
arguido consented to e-mail but is abroad or of unknown residence, `edictPrevails` picks the rule. -/
def notifMode (edictPrevails consentEmail absentOrUnknown : Bool) : NotifMode :=
  if absentOrUnknown && (edictPrevails || !consentEmail) then .edict
  else if consentEmail then .email
  else .personalOrPost

theorem notification_readings_differ (c a : Bool) :
    notifMode true c a ≠ notifMode false c a ↔ (c = true ∧ a = true) := by
  cases c <;> cases a <;> decide

/-- Source: Lei 145/2015 [anexo] art. 155 n.º 2 (vigor 2024-04-01). Postal notice goes to the professional domicile
if the inscription is in force, otherwise to the residence (`true` = professional domicile). -/
def postalToProfessionalDomicile (inscriptionInForce : Bool) : Bool := inscriptionInForce

/-- Source: Lei 145/2015 [anexo] art. 155 n.º 1 (vigor 2024-04-01). The judgment is in public hearing if requested and,
regardless of request, whenever the infraction is punishable with suspension or expulsion. -/
def publicHearing (requested : Bool) (maxPossible : Sanction) : Bool :=
  requested || decide (maxPossible.rank ≥ Sanction.suspensao.rank)

/-- Source: Lei 145/2015 [anexo] art. 155 n.º 4 (vigor 2024-04-01). Days the edital stays posted and online. -/
def edictDays : Nat := 20

/-! ## Art. 156, 157 -/

/-- Source: Lei 145/2015 [anexo] art. 156 n.ºs 1-2 (vigor 1900-01-01). Defence deadline: 20 days, or the period the
relator fixes (30 to 60 days) when notified abroad or by edital. `none` = the fixed period is out of range. -/
def defenceDeadline (abroadOrEdict : Bool) (fixedByRelator : Nat) : Option Nat :=
  if abroadOrEdict then
    (if 30 ≤ fixedByRelator ∧ fixedByRelator ≤ 60 then some fixedByRelator else none)
  else some 20

/-- Source: Lei 145/2015 [anexo] art. 156 n.ºs 1-3 (vigor 1900-01-01). The defence filed on day `d` is admitted if in
time, or late with justo impedimento accepted by the relator. -/
def defenceAdmitted (abroadOrEdict : Bool) (fixed d : Nat) (justoImpedimento : Bool) : Bool :=
  match defenceDeadline abroadOrEdict fixed with
  | some k => decide (d ≤ k) || justoImpedimento
  | none => false

theorem defence_abroad_longer (f : Nat) (k : Nat) (h : defenceDeadline true f = some k) :
    k ≥ 20 + 10 := by
  unfold defenceDeadline at h; split at h <;> simp_all; omega

/-- Source: Lei 145/2015 [anexo] art. 156 n.º 4 (vigor 1900-01-01). A curator is appointed iff the arguido is proven
unable to organise the defence through incapacity. -/
def curatorAppointed (provenIncapacity : Bool) : Bool := provenIncapacity

/-- Source: Lei 145/2015 [anexo] art. 157 n.ºs 2, 4 (vigor 2024-04-01). Witnesses retained with the defence: 3 per
fact, 10 in total, plus those the relator adds as necessary. -/
def defenceWitnesses (perFactCounts : List Nat) (relatorExtra : Nat) : Nat :=
  (capWitnesses 3 10 perFactCounts).sum + relatorExtra

/-- Source: Lei 145/2015 [anexo] art. 157 n.ºs 2-3 (vigor 2024-04-01). A requested diligência may be refused when
manifestly impertinent, dilatory or unnecessary, or when the facts were not indicated after invitation. -/
def diligenceRefusable (impertinentDilatoryUnnecessary factsIndicatedAfterInvite : Bool) : Bool :=
  impertinentDilatoryUnnecessary || !factsIndicatedAfterInvite

/-! ## Art. 158, 159, 160, 161 -/

/-- Source: Lei 145/2015 [anexo] art. 158 n.º 2 (vigor 1900-01-01). Additional diligências: 60 days, extendable by the
council by 30 more with justified reason. -/
def newDiligencesMax (justified : Bool) : Nat := 60 + (if justified then 30 else 0)

/-- Source: Lei 145/2015 [anexo] art. 159 (vigor 1900-01-01). Final report in 10 days, the arguido answers in an equal
period, then delivery to the council within at most 5 days. -/
def reportToJudgmentMax : Nat := 10 + 10 + 5

/-- Source: Lei 145/2015 [anexo] art. 160 n.ºs 1-2 (vigor 1900-01-01). Without public hearing the vote is immediate
if all members feel ready; otherwise each requesting member gets 5 days of vista (read as successive). -/
def judgmentDelay (publicHearingHeld : Bool) (requestingMembers : Nat) : Option Nat :=
  if publicHearingHeld then none else some (5 * requestingMembers)

/-- Source: Lei 145/2015 [anexo] art. 161 n.º 1 (vigor 1900-01-01). The public hearing takes place within 30 days and
at least four fifths of the members must take part. -/
def hearingQuorate (members present : Nat) : Bool := decide (5 * present ≥ 4 * members)
/-- Source: Lei 145/2015 [anexo] art. 161 n.º 1 (vigor 1900-01-01). Days to hold the public hearing. -/
def hearingDeadline : Nat := 30

/-- With 5 members, 4 suffice; with 7, 6 are needed. -/
theorem hearing_quorum_examples :
    hearingQuorate 5 4 = true ∧ hearingQuorate 7 5 = false ∧ hearingQuorate 7 6 = true := by decide

/-- Source: Lei 145/2015 [anexo] art. 161 n.ºs 3-4 (vigor 1900-01-01). The hearing may be adjourned for absence of
the arguido or his defender only once; afterwards, absent arguido, the case is decided under art. 160. -/
def mayAdjourn (previousAdjournmentsForAbsence : Nat) : Bool := previousAdjournmentsForAbsence == 0

/-- Source: Lei 145/2015 [anexo] art. 161 n.ºs 5-6 (vigor 1900-01-01). Complementary witnesses at the hearing (up to
five) and length of each oral pleading (at most 30 minutes). -/
def hearingWitnessesOk (n : Nat) : Bool := n ≤ 5
def pleadingOk (minutes : Nat) : Bool := minutes ≤ 30

/-- Upper bound of the statutory phases from distribution to the start of the public hearing, given the period of
the accusation and notification steps (`gap`, not fixed here). -/
def statutorySpan (ext : Bool) (e : Nat) (abroad : Bool) (fixed : Nat) (justified : Bool) (gap : Nat) : Nat :=
  instructionMax ext e + gap + ((defenceDeadline abroad fixed).getD 0) + newDiligencesMax justified +
    reportToJudgmentMax + hearingDeadline

theorem max_statutory_span (x : Bool) (e : Nat) (a : Bool) (f : Nat) (j : Bool) (g : Nat) :
    statutorySpan x e a f j g ≤ 565 + g := by
  unfold statutorySpan reportToJudgmentMax hearingDeadline newDiligencesMax
  have h1 := instruction_le_360 x e
  have h2 : (defenceDeadline a f).getD 0 ≤ 60 := by
    unfold defenceDeadline; cases a <;> simp; split <;> simp <;> omega
  cases j <;> simp <;> omega

/-! ## Art. 165 -/

/-- Source: Lei 145/2015 [anexo] art. 165 n.º 1 (vigor 1900-01-01). Appeal deadline: 15 days from notification of the
final deliberation, or 30 days from the posting of the edital. -/
def appealDeadline (byEdict : Bool) : Nat := if byEdict then 30 else 15

/-- Source: Lei 145/2015 [anexo] art. 165 n.ºs 2, 4, 5 (vigor 1900-01-01). The appeal is admitted iff the decision is
appealable, it is in time, the appellant has standing, and it is motivated (the bastonário is exempt). -/
def appealAdmitted (appealable : Bool) (byEdict : Bool) (day : Nat) (standing motivated bastonario : Bool) : Bool :=
  appealable && decide (day ≤ appealDeadline byEdict) && standing && (motivated || bastonario)

/-- Source: Lei 145/2015 [anexo] art. 165 n.º 6 (vigor 1900-01-01). Days for the respondent to answer. -/
def appealAnswerDays : Nat := 15

/-- Source: Lei 145/2015 [anexo] art. 165 n.º 7 (vigor 1900-01-01). The answer is notified to the appellant unless he
is the bastonário. -/
def answerNotifiedToAppellant (appellantIsBastonario : Bool) : Bool := !appellantIsBastonario

/-! ## Art. 170, 171 -/

/-- Source: Lei 145/2015 [anexo] art. 170 n.º 2 (vigor 1900-01-01). Days for the other party to answer the revision. -/
def revisionAnswerDays : Nat := 15

/-- Source: Lei 145/2015 [anexo] art. 170 n.º 4 (vigor 1900-01-01). A witness not heard in the process may be indicated
only if the applicant did not know of them at the time of the decision or they could not testify. -/
def revisionWitnessAllowed (heardBefore unknownAtDecision unableToTestify : Bool) : Bool :=
  heardBefore || unknownAtDecision || unableToTestify

/-- Source: Lei 145/2015 [anexo] art. 171 n.º 1 (vigor 1900-01-01). Opinion in 10 days and delivery within 5 more. -/
def revisionOpinionMax : Nat := 10 + 5

inductive RevisionRoute | superiorPlenaryDirect | remittedToSuperiorPlenary deriving DecidableEq, Repr

/-- Source: Lei 145/2015 [anexo] art. 171 n.ºs 2-3 (vigor 1900-01-01). Route of the revision: a decision of the conselho
superior is judged by its plenary after the opinion; one of a conselho de deontologia is remitted to the conselho
superior's plenary. -/
def revisionRoute (byConselhoSuperior : Bool) : RevisionRoute :=
  if byConselhoSuperior then .superiorPlenaryDirect else .remittedToSuperiorPlenary

/-- Source: Lei 145/2015 [anexo] art. 171 n.º 4 (vigor 1900-01-01). Revision granted by two thirds of the members. -/
def revisionGranted (members inFavour : Nat) : Bool := decide (3 * inFavour ≥ 2 * members)

inductive RevisionOutcome where
  | keep | alter (s : Option Sanction) | revoke

/-- Source: Lei 145/2015 [anexo] art. 171 n.º 5 (vigor 1900-01-01). Outcome allowed: keep, revoke, or alter without
aggravating (`none` = no sanction). -/
def revisionOutcomeAllowed (original : Sanction) : RevisionOutcome → Bool
  | .keep | .revoke => true
  | .alter none => true
  | .alter (some s) => decide (s.rank ≤ original.rank)

theorem revision_never_aggravates (o s : Sanction) (h : revisionOutcomeAllowed o (.alter (some s)) = true) :
    s.rank ≤ o.rank := by simpa [revisionOutcomeAllowed] using h

/-! ## Art. 178, 179 -/

/-- Source: Lei 145/2015 [anexo] art. 178 n.ºs 2-3 (vigor 1900-01-01). Unfitness is declared only with two thirds of
the votes of all members of the council; there is always a public hearing. -/
def unfitnessDeclared (members inFavour : Nat) : Bool := decide (3 * inFavour ≥ 2 * members)
/-- Source: Lei 145/2015 [anexo] art. 178 n.º 2 (vigor 1900-01-01). Public hearing in unfitness proceedings. -/
def unfitnessPublicHearing : Bool := true

/-- Abstentions and absences count against: with 9 members, 6 votes are needed even if only 6 are present. -/
theorem unfitness_all_members : unfitnessDeclared 9 5 = false ∧ unfitnessDeclared 9 6 = true := by decide

/-- Source: Lei 145/2015 [anexo] art. 179 n.º 1 (vigor 1900-01-01). A criminally convicted lawyer may apply for
inscription if judicially rehabilitated and 10 years have passed since the conviction. -/
def rehabApplicationAdmissible (rehabilitated : Bool) (convicted today : Date) : Bool :=
  rehabilitated && decide (addMonths convicted 120 ≤ today)

/-- Source: Lei 145/2015 [anexo] art. 179 n.º 2 (vigor 1900-01-01). Granted only if the inquiry proves manifest
dignity of conduct in the last three years and complete recovery. -/
def rehabGranted (admissible dignityLast3Years recovery : Bool) : Bool := admissible && dignityLast3Years && recovery

/-! ## Art. 180 -/

/-- Source: Lei 145/2015 [anexo] art. 180 n.º 2 (vigor 2024-04-01). Arrears of more than 12 months must be reported for
disciplinary proceedings. -/
def quotaArrearsReported (unpaidSince today : Date) : Bool :=
  decide (addMonths unpaidSince 12 < today)

/-- Unpaid since 10 January 2025: more than twelve months from 11 January 2026 on, although only
twelve are complete. -/
example : [10, 11].map (fun d => quotaArrearsReported ⟨2025, 1, 10⟩ ⟨2026, 1, d⟩) =
    [false, true] := by
  decide

inductive QuotaStage | none | pending | afterFinal deriving DecidableEq, Repr

inductive QuotaResult | noProceedings | extinguished | sanctionDispensable | sanctionable
  deriving DecidableEq, Repr

/-- Source: Lei 145/2015 [anexo] art. 180 n.ºs 2-4 (vigor 2024-04-01). Effect of arrears: voluntary payment extinguishes
the procedure (pending) or the sanction (after the final decision); otherwise the sanction may be dispensed with an
acceptable justification (e.g. abrupt fall in income, illness). -/
def quotaResult (unpaidSince today : Date) (stage : QuotaStage) (paid justified : Bool) :
    QuotaResult :=
  if !quotaArrearsReported unpaidSince today then .noProceedings
  else if paid && stage != .none then .extinguished
  else if justified then .sanctionDispensable
  else .sanctionable

/-- Source: Lei 145/2015 [anexo] art. 180 n.º 6 (vigor 2024-04-01). Equal split of the quota product between the conselho
geral and (conselho regional + delegação); an odd cent is left unallocated by the text (here: to the conselho geral). -/
def quotaSplit (product : Nat) : Nat × Nat := (product - product / 2, product / 2)

theorem quotaSplit_sum (p : Nat) : (quotaSplit p).1 + (quotaSplit p).2 = p := by
  unfold quotaSplit; omega

/-- Source: Lei 145/2015 [anexo] art. 180 n.º 7 (vigor 2024-04-01). Days after collection to hand over each share. -/
def quotaTransferDays : Nat := 60

/-! ## Art. 182 -/

inductive Level | delegacao | regional | geral deriving DecidableEq, Repr

/-- Source: Lei 145/2015 [anexo] art. 182 n.ºs 5-7 (vigor 2020-07-07). Deadline (in the year after the exercise) for the
accounts of the previous exercise at each level. -/
def accountsDeadline (y : Nat) : Level → Date
  | .delegacao => ⟨y + 1, 1, 31⟩
  | .regional => ⟨y + 1, 2, 28⟩
  | .geral => ⟨y + 1, 3, 31⟩

/-- Source: Lei 145/2015 [anexo] art. 182 n.ºs 5-7 (vigor 2020-07-07). Deadline (in year `y`) for the budget proposals
(delegação, regional) and the budget (geral) for year `y + 1`. -/
def budgetDeadline (y : Nat) : Level → Date
  | .delegacao => ⟨y, 8, 31⟩
  | .regional => ⟨y, 9, 30⟩
  | .geral => ⟨y, 10, 31⟩

/-- The calendar is a strict cascade: each level reports before the one above. -/
theorem accounts_cascade (y : Nat) :
    accountsDeadline y .delegacao < accountsDeadline y .regional ∧
    accountsDeadline y .regional < accountsDeadline y .geral ∧
    budgetDeadline y .delegacao < budgetDeadline y .regional ∧
    budgetDeadline y .regional < budgetDeadline y .geral := by
  refine ⟨?_, ?_, ?_, ?_⟩ <;> show Date.key _ < Date.key _ <;>
    simp only [accountsDeadline, budgetDeadline, Date.key] <;> omega

/-- Source: Lei 145/2015 [anexo] art. 182 n.ºs 1-2, 8 (vigor 2020-07-07). The exercise is the civil year, closed on 31
December; the legal certification is due within 30 days of the accounts being prepared. -/
def certificationDue (prepared : Date) : Date := prepared.addDays 30

/-! ## Art. 187 -/

/-- Source: Lei 145/2015 [anexo] art. 187 n.º 4 (vigor 1900-01-01). A suspended or cancelled lawyer must return the
cédula; if not returned within 15 days, the Ordem may seek judicial seizure. -/
def judicialSeizureAvailable (suspendedOrCancelled : Bool) (daysElapsed : Nat) (returned : Bool) : Bool :=
  suspendedOrCancelled && daysElapsed > 15 && !returned

/-- Source: Lei 145/2015 [anexo] art. 187 n.º 6 (vigor 1900-01-01). Every reinscription gets a new cédula. -/
def newCedula (reinscription : Bool) : Bool := reinscription

/-! ## Art. 192 -/

/-- Source: Lei 145/2015 [anexo] art. 192 n.º 2 (vigor 1900-01-01). A patron needs at least five years of effective
exercise and no disciplinary sanction above multa. -/
def patronEligible (yearsEffective : Nat) (worst : Option Sanction) : Bool :=
  decide (yearsEffective ≥ 5) &&
    (match worst with | none => true | some s => decide (s.rank ≤ Sanction.multaRelacao.rank))

/-- Source: Lei 145/2015 [anexo] art. 192 n.º 3 (vigor 1900-01-01). At most one OA-appointed trainee at a time, and the
total within the cap of the stage regulation (a parameter). -/
def patronLoadOk (oaAppointed total regCap : Nat) : Bool := oaAppointed ≤ 1 && total ≤ regCap

/-- Source: Lei 145/2015 [anexo] art. 192 n.º 4 (vigor 1900-01-01). An appointed patron may decline only with a
grounded reason accepted by the conselho regional. -/
def patronMayDecline (groundedReasonAccepted : Bool) : Bool := groundedReasonAccepted

/-! ## Art. 199 -/

/-- Source: Lei 145/2015 [anexo] art. 199 (vigor 2024-04-01). Inscription as advogado: concluded stage, or (doctor in
law teaching law in higher education, before or after the doctorate, or former magistrate with at least two years of
effective exercise) plus a tirocínio of at most six months under a chosen patron. -/
def inscriptionAllowed (stageConcluded doctorTeaching : Bool) (magistrateYears : Nat)
    (tirocinioDone : Bool) (tirocinioMonths : Nat) : Bool :=
  stageConcluded ||
    ((doctorTeaching || decide (magistrateYears ≥ 2)) && tirocinioDone && decide (tirocinioMonths ≤ 6))

/-! ## Art. 211 -/

/-- Holdings in a foreign associative organisation, as shares of the voting capital (or votes, if no capital). -/
structure Holdings where
  managerIsProfessional : Bool
  hasCapital : Bool
  /-- voting capital (or votes) held by the professionals -/
  byProfessionals : Nat
  /-- held by other organisations whose capital and votes belong mostly to those professionals -/
  byQualifyingOrgs : Nat
  total : Nat

/-- Source: Lei 145/2015 [anexo] art. 211 n.ºs 1-2 (vigor 2024-04-01). Equiparação to a sociedade de advogados
(reading A: combined majority of professionals and qualifying organisations; without capital, the same over votes). -/
def equiparadaA (h : Holdings) : Bool :=
  h.managerIsProfessional && decide (2 * (h.byProfessionals + h.byQualifyingOrgs) > h.total)

/-- Reading B: one of the two groups alone holds the majority. -/
def equiparadaB (h : Holdings) : Bool :=
  h.managerIsProfessional &&
    (decide (2 * h.byProfessionals > h.total) || decide (2 * h.byQualifyingOrgs > h.total))

theorem org_combined_reading_wider :
    (∀ h, equiparadaB h = true → equiparadaA h = true) ∧ ∃ h, equiparadaA h = true ∧ equiparadaB h = false := by
  refine ⟨fun h hb => ?_, ⟨⟨true, true, 30, 30, 100⟩, by decide, by decide⟩⟩
  obtain ⟨m, c, a, b, t⟩ := h
  unfold equiparadaA equiparadaB at *
  cases m <;> simp only [Bool.true_and, Bool.false_and, Bool.or_eq_true, decide_eq_true_eq] at * <;>
    first | contradiction | (rcases hb with hb | hb <;> omega)

/-! ## Art. 212 -/

/-- Source: Lei 145/2015 [anexo] art. 212 n.º 1 (vigor 2024-04-01). A company providing legal services in Portugal
that is neither a sociedade de advogados nor registered under art. 211 must register with the Ordem. -/
def mustRegister (providesLegalServices isSociedade inscribedUnder211 : Bool) : Bool :=
  providesLegalServices && !isSociedade && !inscribedUnder211

/-- Source: Lei 145/2015 [anexo] art. 212 n.º 2 (vigor 2024-04-01). Coima frame for the breach: 2 500 to 25 000 euros. -/
def coimaMin : Cents := 250000
def coimaMax : Cents := 2500000

/-- Source: Lei 145/2015 [anexo] art. 212 n.º 2 (vigor 2024-04-01). A coima amount is within the frame. -/
def coimaOk (c : Cents) : Bool := decide (coimaMin ≤ c ∧ c ≤ coimaMax)

end Law.Acts.Lei_145_2015.P014
