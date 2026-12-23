import Law.Common
import Law.Prazos.Counting

/-!
# Portaria 217/2011 — procedimento concursal de habilitação ao grau de consultor (arts. 4–24)

## Articles formalized
art. 4 (publicity: means and offsets), art. 5 (designation of the jury, draw between juries),
art. 6 (composition and qualifications of the jury, substitution of the president), art. 7
(competence: 20 business days' notice to the ARS, documents requested by the jury), art. 8
(quorum, majority, nominal vote, content of the minutes), art. 10 (admission requirements),
art. 11 (15 business days for applications), art. 13 (documents), art. 14 (ARS verification),
art. 15 (exclusion notice, forms of notification), art. 16 (hearing: start of the period, ARS
decision 10/20 days, appeal), art. 17 (convocation and the deadline for the selection methods),
art. 19 (final list), art. 20 (hearing and homologation), art. 21 (administrative appeal),
art. 22 (award of the degree and its date), art. 24 (return / destruction of documents).

## Modelling choices
* Days are `Date.toDays` numbers. Every period the Portaria writes in *dias úteis* is counted with
  `Law.Prazos.addC C.biz` for an arbitrary calendar `C : Law.Prazos.Cal` (holidays are a
  parameter; `Law.Prazos.pt` is the national calendar). `addC c s k` is the `k`-th counted day
  after `s` (start day excluded).
* A minimum notice (arts. 7 n.º 2 b) and 17 n.º 2) is counted back from the test: there are at least
  20 or 10 business days from the day of the notice, which counts, to the eve of the test.
* Art. 5 n.º 1 says "até 60 dias" without "úteis". Two readings are kept: calendar days
  (`designationTimelyCal`) and the CPA count, DL 4/2015 [anexo] art. 87 c) (suspension on
  Saturdays, Sundays and holidays; `designationTimelyCPA`).
* Art. 17 n.º 1 does not say from what the 5 business days run; we take the posting of the list of
  admitted candidates (the event of n.º 3).
* Art. 16 n.º 1 b): the "dilação de três dias do correio" is added as 3 calendar days (the text does
  not say "úteis"). The length of the hearing period itself is not in the article (CPA): a parameter.
* Art. 22 n.º 1: the final grade is in hundredths of a valor (0–2000), approved iff ≥ 1000.
* Art. 24 n.º 1: "um ano" is modelled as the same day and month of the following year.
* Judgment-laden inputs ("casos devidamente fundamentados", the jury's request for evidence,
  whether the notice makes a missing document blocking) are `Bool` inputs.

## Findings
None.

## Notes (not findings)
* `designation_after_method_deadline_cpa`, `designation_after_extended_deadline_cpa`,
  `designation_after_method_deadline_weekdays`, `designation_after_method_deadline_pt_nov_dec_2026`:
  the jury is designated «até 60 dias após a afixação da lista de candidatos admitidos e excluídos»
  (art. 5 n.º 1) and applies the methods «até 30 dias úteis subsequentes à data de afixação da lista
  de candidatos admitidos» (art. 17 n.º 3). They are two compatible maximums: a jury designated in
  time to apply the methods meets both. That the last day of one falls after the last day of the
  other does not set them against each other. The theorems compare those last days: 30 business days
  apart if the 60 days are counted as in the CPA; if they are calendar days, at least 12 days apart
  for the postings of November and December 2026, the only ones checked with the holidays.
* Art. 6 n.º 3 requires the president to be at least *assistente graduado sénior*, but n.º 2 puts
  the 1st *vogal efetivo* in his place, and the 1st vogal need only hold the degree of consultor
  (`acting_president_may_lack_category`). This is the usual substitution rule.
* Art. 14 n.º 2 and art. 15 n.º 1 both give 5 business days from the end of the art. 14 n.º 1
  verification, one for the case with no exclusions and one for the case with exclusions; they
  never apply together.
* Art. 16 n.º 3 doubles the ARS decision period when there are more than 100 interested parties:
  `decisionPeriod_cliff` (100 → 10 days, 101 → 20).
* Art. 7 n.º 2 b) (20 business days' notice to the ARS) and art. 17 n.ºs 1–3 can be met together
  when the list is posted on a business day and the jury acts at once (`schedule_feasible`).

## Left out
The listed content of the notice (art. 4 n.º 3) is a checklist and the CPA hearing is outside
this Portaria. Arts. 10 n.º 3 (meaning of "exercício efetivo", by reference to DL 176/2009 and
DL 177/2009) and 13 n.º 5 (referral for false documents) are inputs only.
-/

namespace Law.Acts.Portaria_217_2011.P007

open Law Law.Prazos

/-! ## Art. 4 — publicity -/

/-- Offsets of each means of publicity, in business days after the DR publication (`none` = not
done). Source: Portaria 217/2011 [corpo] art. 4 n.º 1 (vigor 1900-01-01). -/
structure Publicity where
  drFullNotice : Bool
  bepOffset : Option Nat
  acssArsOffset : Option Nat
  newspaperOffset : Option Nat
  deriving Repr

/-- Source: Portaria 217/2011 [corpo] art. 4 n.º 1 (vigor 1900-01-01). Compulsory publicity: full
notice in DR 2.ª série (a), BEP by the 1st business day after (b), ACSS/ARS extract from the DR date
(c), national newspaper within 3 business days (d). Other means (n.º 2) are optional, not checked. -/
def publicityOk (p : Publicity) : Bool :=
  p.drFullNotice &&
  (match p.bepOffset with | some k => decide (k ≤ 1) | none => false) &&
  (match p.acssArsOffset with | some k => decide (k = 0) | none => false) &&
  (match p.newspaperOffset with | some k => decide (k ≤ 3) | none => false)

/-- Source: Portaria 217/2011 [corpo] art. 4 n.º 3 (vigor 1900-01-01). Minimum content of the full
notice, items a)–i) ("designadamente": the list is a floor, not exhaustive). -/
def fullNoticeComplete (items : Fin 9 → Bool) : Bool :=
  (List.finRange 9).all items

/-! ## Art. 5 — designation of the jury -/

/-- Source: Portaria 217/2011 [corpo] art. 5 n.º 1 (vigor 2015-09-09). Jury designation published in
DR within 60 days of the posting of the list of admitted and excluded candidates (calendar reading). -/
def designationTimelyCal (posting publication : Nat) : Bool :=
  decide (posting < publication ∧ publication ≤ posting + 60)

/-- Source: Portaria 217/2011 [corpo] art. 5 n.º 1 (vigor 2015-09-09). Same, with the 60 days
counted under DL 4/2015 [anexo] art. 87 c) (business days). -/
def designationTimelyCPA (C : Cal) (posting publication : Nat) : Bool :=
  decide (posting < publication ∧ publication ≤ addC C.biz posting 60)

/-- Source: Portaria 217/2011 [corpo] art. 5 n.ºs 2–3 (vigor 2015-09-09). One or more juries; if a
health region has several juries for a professional area, candidates are allotted by public draw. -/
def distributionLawful (juriesInRegionArea : Nat) (byPublicDraw : Bool) : Bool :=
  decide (1 ≤ juriesInRegionArea) && (decide (juriesInRegionArea = 1) || byPublicDraw)

/-! ## Art. 6 — composition of the jury -/

/-- Medical career categories relevant to art. 6 n.º 3. -/
inductive Category | assistente | assistenteGraduado | assistenteGraduadoSenior
  deriving DecidableEq, Repr

structure Member where
  consultorInArea : Bool
  category : Category
  indicatedByOrdem : Bool
  deriving Repr

/-- President, 1st and 2nd effective members, 1st and 2nd substitutes. -/
structure Jury where
  president : Member
  v1 : Member
  v2 : Member
  s1 : Member
  s2 : Member
  deriving Repr

/-- Source: Portaria 217/2011 [corpo] art. 6 n.ºs 1 e 3 (vigor 2013-12-11). Five members; the 2nd
effective member and the 1st substitute indicated by the Ordem dos Médicos; all consultores in the
area; the president at least assistente graduado sénior. -/
def juryValid (j : Jury) : Bool :=
  j.v2.indicatedByOrdem && j.s1.indicatedByOrdem &&
  [j.president, j.v1, j.v2, j.s1, j.s2].all (·.consultorInArea) &&
  decide (j.president.category = .assistenteGraduadoSenior)

/-- Source: Portaria 217/2011 [corpo] art. 6 n.º 2 (vigor 2013-12-11). The president is replaced by
the 1st effective member in his absences and impediments. -/
def actingPresident (j : Jury) (presidentAbsent : Bool) : Member :=
  if presidentAbsent then j.v1 else j.president

theorem acting_president_may_lack_category : ∃ j : Jury,
    juryValid j = true ∧ (actingPresident j true).category ≠ .assistenteGraduadoSenior := by
  let m : Member := ⟨true, .assistente, false⟩
  let o : Member := ⟨true, .assistente, true⟩
  exact ⟨⟨⟨true, .assistenteGraduadoSenior, false⟩, m, o, o, m⟩, by decide, by decide⟩

/-- Source: Portaria 217/2011 [corpo] art. 6 n.ºs 4–6 (vigor 2013-12-11). The composition may be
changed only for lack of quorum; the new jury is publicised by the same means and takes over all
operations already done (nothing is repeated). -/
def recompositionLawful (lackOfQuorum publicisedSameMeans : Bool) : Bool :=
  lackOfQuorum && publicisedSameMeans

/-! ## Art. 7 — competence of the jury -/

/-- The ARS are informed of date, time and place of the tests at least 20 business days in advance,
counted back from the test.

Source: Portaria 217/2011 [corpo] art. 7 n.º 2 b) (vigor 1900-01-01); DL 4/2015 [anexo] art. 87 b),
c) (vigor 1900-01-01), counted back. -/
def arsNoticeOk (C : Cal) (informed testDay : Nat) : Bool :=
  decide (addC C.biz (informed - 1) 20 < testDay)

/-- For a test on Friday 27 March 2026, Sunday the 1st is too late and Friday 27 February is in
time. -/
example :
    let informed := fun day : Date => arsNoticeOk pt day.toDays (Date.toDays ⟨2026, 3, 27⟩)
    informed ⟨2026, 3, 1⟩ = false ∧ informed ⟨2026, 2, 27⟩ = true := by decide +kernel

/-- Source: Portaria 217/2011 [corpo] art. 7 n.º 3 (vigor 1900-01-01). A CV fact counts unless the
jury asked for proof and it was not given. -/
def cvFactConsidered (proofRequested proofProvided : Bool) : Bool :=
  !proofRequested || proofProvided

/-! ## Art. 8 — functioning of the jury -/

/-- Source: Portaria 217/2011 [corpo] art. 8 n.º 1 (vigor 1900-01-01). Deliberation with all (three
sitting) members physically present, by majority and nominal vote. -/
def deliberationValid (present votesFor : Nat) (nominalVote : Bool) : Bool :=
  decide (present = 3) && decide (2 * votesFor > present) && nominalVote

theorem deliberation_two_of_three (v : Nat) :
    deliberationValid 3 v true = true ↔ 2 ≤ v := by
  simp [deliberationValid]; omega

/-- Source: Portaria 217/2011 [corpo] art. 8 n.ºs 4–5 (vigor 1900-01-01). Minutes of an evaluation
meeting: place/date/time/participants/matters/decisions, and the grades with reasons — the jury's
if unanimous, each member's otherwise. -/
def minutesOk (basics juryGradesReasoned perMemberGradesReasoned unanimous : Bool) : Bool :=
  basics && (if unanimous then juryGradesReasoned else perMemberGradesReasoned)

/-! ## Art. 10 — admission -/

/-- Source: Portaria 217/2011 [corpo] art. 10 n.ºs 1, 2 e 5 (vigor 2015-09-09). Admissible iff, at
the application deadline, the doctor holds the specialist degree and has at least five years of
effective exercise counted after obtaining it (`effectiveYears`, completed years at the deadline). -/
def admissible (specialist : Bool) (effectiveYears : Nat) : Bool :=
  specialist && decide (5 ≤ effectiveYears)

/-! ## Art. 11 — application period -/

/-- Source: Portaria 217/2011 [corpo] art. 11 (vigor 1900-01-01). Last day for applications: 15
business days after the DR publication. -/
def applicationDeadline (C : Cal) (drPublication : Nat) : Nat :=
  addC C.biz drPublication 15

/-! ## Art. 13 — documents -/

structure Docs where
  specialistCert : Bool
  serviceTimeCert : Bool
  subspecialtyCert : Bool
  cedula : Bool
  cvCopies : Nat
  deriving Repr

/-- Source: Portaria 217/2011 [corpo] art. 13 n.º 1 (vigor 2015-09-09). Documents a)–e): specialist
degree, service time, subspecialty title (only for a subspecialty), cédula, 7 copies of the CV. -/
def docsComplete (forSubspecialty : Bool) (d : Docs) : Bool :=
  d.specialistCert && d.serviceTimeCert && (!forSubspecialty || d.subspecialtyCert) &&
  d.cedula && decide (7 ≤ d.cvCopies)

/-- Source: Portaria 217/2011 [corpo] art. 13 n.º 2 (vigor 2015-09-09). Services issue requested
documents within 3 business days of the request. -/
def issueDeadline (C : Cal) (request : Nat) : Nat := addC C.biz request 3

inductive Delivery | electronic | inPerson | registeredMail
  deriving DecidableEq, Repr

/-- Source: Portaria 217/2011 [corpo] art. 13 n.º 3 (vigor 2015-09-09). Delivery by electronic means
only when the notice expressly allows it; in person or by registered mail with receipt otherwise;
always by the deadline. -/
def deliveryValid (mode : Delivery) (electronicAllowed onTime : Bool) : Bool :=
  onTime && (mode != .electronic || electronicAllowed)

/-- Source: Portaria 217/2011 [corpo] art. 13 n.ºs 4–5 (vigor 2015-09-09). Missing documents exclude
the candidate only where the notice says their lack prevents admission or evaluation; a false
document triggers referral for disciplinary and/or criminal proceedings. -/
def excludedForDocs (missing noticeMakesBlocking : Bool) : Bool := missing && noticeMakesBlocking

def referralForFalseDoc (falseDoc : Bool) : Bool := falseDoc

/-! ## Arts. 14–16 — verification, exclusion, hearing -/

/-- Source: Portaria 217/2011 [corpo] art. 14 n.º 1 (vigor 1900-01-01). The ARS verify the
applications within the 30 business days after the application period ends. -/
def verificationDeadline (C : Cal) (applicationEnd : Nat) : Nat :=
  addC C.biz applicationEnd 30

/-- Source: Portaria 217/2011 [corpo] art. 14 n.ºs 2–3 (vigor 1900-01-01) and art. 15 n.º 1
(vigor 1900-01-01). Within 5 business days of the end of verification the ARS notify: all
candidates (no exclusion) or the excluded ones for the hearing (exclusions). -/
def notificationDeadline (C : Cal) (verificationEnd : Nat) : Nat :=
  addC C.biz verificationEnd 5

inductive NotifForm | email | registeredLetter | personal | drNotice
  deriving DecidableEq, Repr

/-- Source: Portaria 217/2011 [corpo] art. 16 n.º 1 (vigor 1900-01-01), with the forms of art. 15
n.º 2 (vigor 1900-01-01). Day from which the hearing period runs: email receipt, registration of the
letter + 3 days' postal dilação, personal notification, or DR publication of the notice. -/
def hearingStart (form : NotifForm) (event : Nat) : Nat :=
  match form with
  | .registeredLetter => event + 3
  | _ => event

/-- Source: Portaria 217/2011 [corpo] art. 16 n.ºs 2–3 (vigor 1900-01-01). ARS decision on the
hearing: 10 business days, 20 when more than 100 interested parties were heard. -/
def decisionPeriod (heard : Nat) : Nat := if heard > 100 then 20 else 10

theorem decisionPeriod_cliff : decisionPeriod 100 = 10 ∧ decisionPeriod 101 = 20 := by decide

def decisionDeadline (C : Cal) (hearingEnd heard : Nat) : Nat :=
  addC C.biz hearingEnd (decisionPeriod heard)

/-- Source: Portaria 217/2011 [corpo] art. 16 n.ºs 7–9 (vigor 1900-01-01). Appeal of the excluded to
the ACSS board within 10 business days of the posting of the list; no suspensive effect; decision
within 20 business days of the appeal. -/
def exclusionAppealTimely (C : Cal) (posting appeal : Nat) : Bool :=
  decide (posting < appeal ∧ appeal ≤ addC C.biz posting 10)

def exclusionAppealDecisionDeadline (C : Cal) (appeal : Nat) : Nat := addC C.biz appeal 20

def appealSuspends : Bool := false

/-! ## Art. 17 — convocation and the selection methods -/

/-- Source: Portaria 217/2011 [corpo] art. 17 n.ºs 1–4 (vigor 1900-01-01). Convocation within 5
business days (from the posting of the admitted list, our reading), at least 10 business days
before the test; the methods applied within 30 business days of the posting, or up to 60 in duly
reasoned cases. -/
def methodDeadline (C : Cal) (posting : Nat) (reasonedExtension : Bool) : Nat :=
  addC C.biz posting (if reasonedExtension then 60 else 30)

/-- The dates of the convocation and the test, from the posting of the list. The 10 business days'
notice of n.º 2 is counted back from the test.

Source: Portaria 217/2011 [corpo] art. 17 n.ºs 1–4 (vigor 1900-01-01); DL 4/2015 [anexo] art. 87
b), c) (vigor 1900-01-01), counted back. -/
def scheduleOk (C : Cal) (posting convocation testDay : Nat) (reasonedExtension : Bool) : Bool :=
  decide (posting < convocation) && decide (convocation ≤ addC C.biz posting 5) &&
  decide (addC C.biz (convocation - 1) 10 < testDay) &&
  decide (testDay ≤ methodDeadline C posting reasonedExtension)

/-- List posted on Thursday 12 March 2026 and test on Friday the 27th: a convocation on Sunday the
15th is too late and one on Friday the 13th is in time. -/
example :
    let convened := fun day : Date =>
      scheduleOk pt (Date.toDays ⟨2026, 3, 12⟩) day.toDays (Date.toDays ⟨2026, 3, 27⟩) false
    convened ⟨2026, 3, 15⟩ = false ∧ convened ⟨2026, 3, 13⟩ = true := by decide +kernel

/-- Art. 7 n.º 2 b) and art. 17 together can be met if the list is posted on a business day, the
jury informs the ARS on that day and convenes on the next business day: the test on the 20th
business day is in time. With a posting on a closed day, the ARS would have only 19 business days.
-/
theorem schedule_feasible (C : Cal) (posting : Nat) (hpos : 1 ≤ posting)
    (hopen : C.biz posting = true) :
    scheduleOk C posting (addC C.biz posting 1) (addC C.biz posting 20) false = true ∧
    arsNoticeOk C posting (addC C.biz posting 20) = true := by
  have h1 : posting < addC C.biz posting 1 := addC_lt C.biz posting 0
  have h2 : addC C.biz posting 1 ≤ addC C.biz posting 5 := addC_mono_k _ _ (by omega)
  have h3 : addC C.biz (addC C.biz posting 1 - 1) 10 < addC C.biz posting 20 :=
    Nat.lt_of_le_of_lt (addC_mono_s _ (Nat.sub_le _ 1) 10)
      (by rw [← addC_add]; exact addC_strict _ _ (by omega))
  have h4 : addC C.biz posting 20 ≤ addC C.biz posting 30 := addC_mono_k _ _ (by omega)
  have h5 : addC C.biz (posting - 1) 1 = posting := by
    simp [addC, next, firstFrom, W, Nat.sub_add_cancel hpos, hopen]
  have h6 : addC C.biz (posting - 1) 20 < addC C.biz posting 20 := by
    rw [show 20 = 1 + 19 from rfl, addC_add, h5]; exact addC_strict _ _ (by omega)
  simp [scheduleOk, arsNoticeOk, methodDeadline, h1, h2, h3, h4, h6]

/-! ### Art. 5 n.º 1 and art. 17 n.º 3: the last days of the two periods
Two compatible maximums: an earlier designation meets both. -/

/-- CPA reading: a jury designated on the last day lawful under art. 5 n.º 1 is designated after
the art. 17 n.º 3 deadline, for every calendar. -/
theorem designation_after_method_deadline_cpa (C : Cal) (posting : Nat) :
    designationTimelyCPA C posting (addC C.biz posting 60) = true ∧
    methodDeadline C posting false < addC C.biz posting 60 := by
  refine ⟨?_, by simp only [methodDeadline, Bool.false_eq_true, if_false]; exact addC_strict _ _ (by omega)⟩
  have := addC_strict C.biz posting (show 0 < 60 by omega)
  simp [designationTimelyCPA]; exact this

/-- CPA reading, extended limit: a jury designated on the last lawful day cannot hold the test by
the art. 17 n.º 4 extended deadline, since the convocation comes after the designation and needs
10 business days' notice. -/
theorem designation_after_extended_deadline_cpa (C : Cal) (posting convocation testDay : Nat)
    (hconv : addC C.biz posting 60 ≤ convocation) :
    scheduleOk C posting convocation testDay true = false := by
  have h59 : addC C.biz posting 59 < addC C.biz posting 60 := addC_lt _ _ 59
  have hmono : addC C.biz (addC C.biz posting 59) 10 ≤ addC C.biz (convocation - 1) 10 :=
    addC_mono_s _ (by omega) 10
  have hlt : addC C.biz posting 60 < addC C.biz (addC C.biz posting 59) 10 := by
    rw [← addC_add]; exact addC_strict _ _ (by omega)
  simp only [scheduleOk, methodDeadline]
  cases h1 : decide (posting < convocation) <;>
  cases h2 : decide (convocation ≤ addC C.biz posting 5) <;>
  cases h3 : decide (addC C.biz (convocation - 1) 10 < testDay) <;> simp_all <;> omega

/-- Calendar reading, weekdays only: the 30th business day after any posting is at most 44 days
later, so a designation on day 60 (lawful under art. 5) is at least 16 days late for art. 17 n.º 3. -/
theorem designation_after_method_deadline_weekdays (s : Nat) : addC bizW s 30 ≤ s + 44 := by
  if h : s < 7 then
    have : ∀ i, i < 7 → addC bizW i 30 ≤ i + 44 := by decide +kernel
    exact this s h
  else
    have e := addC_shift bizW 7 (fun z => by simp [bizW, wd]; omega) (s - 7) 30
    rw [show s - 7 + 7 = s by omega] at e
    have := designation_after_method_deadline_weekdays (s - 7)
    omega
termination_by s
decreasing_by omega

/-- Calendar reading, national calendar, every posting from 1 Nov to 31 Dec 2026 (the window holds
1 Nov, 1, 8, 25 Dec and 1 Jan): the art. 17 n.º 3 deadline falls at least 12 days before the last
day lawful under art. 5 n.º 1. -/
theorem designation_after_method_deadline_pt_nov_dec_2026 :
    ∀ i, i < 61 → methodDeadline pt (Date.toDays ⟨2026, 11, 1⟩ + i) false + 12 ≤
      Date.toDays ⟨2026, 11, 1⟩ + i + 60 := by
  decide +kernel

/-! ## Arts. 19–22 — final list, homologation, appeal, award -/

/-- Source: Portaria 217/2011 [corpo] art. 19 (vigor 1900-01-01). The jury draws up the list,
alphabetical, with Aprovado / Não aprovado, within 15 business days of applying the methods. -/
def finalListDeadline (C : Cal) (methodsApplied : Nat) : Nat := addC C.biz methodsApplied 15

/-- Source: Portaria 217/2011 [corpo] art. 20 n.º 2 (vigor 1900-01-01). Submission for homologation
by the ACSS board within 5 business days after the end of the hearing (arts. 15–16 apply, n.º 1). -/
def homologationSubmissionDeadline (C : Cal) (hearingEnd : Nat) : Nat := addC C.biz hearingEnd 5

/-- Source: Portaria 217/2011 [corpo] art. 21 n.ºs 1–2 (vigor 1900-01-01). Appeal to the member of
Government for health within 10 business days of the publication of the list; decided within 30. -/
def homologationAppealTimely (C : Cal) (publication appeal : Nat) : Bool :=
  decide (publication < appeal ∧ appeal ≤ addC C.biz publication 10)

def homologationAppealDecisionDeadline (C : Cal) (appeal : Nat) : Nat := addC C.biz appeal 30

/-- Source: Portaria 217/2011 [corpo] art. 22 n.º 1 (vigor 2015-09-09). The degree is awarded with a
final grade ≥ 10 valores (grade in hundredths of a valor). -/
def awarded (gradeHundredths : Nat) : Bool := decide (1000 ≤ gradeHundredths)

theorem awarded_mono (a b : Nat) (h : a ≤ b) (ha : awarded a = true) : awarded b = true := by
  simp [awarded] at *; omega

/-- Source: Portaria 217/2011 [corpo] art. 22 n.º 2 (vigor 2015-09-09). Date of the degree: the
publication of the candidate's list; with more than one jury in the professional area, the
publication of the first list of that area. -/
def degreeDate (juriesInArea : Nat) (ownList firstListOfArea : Date) : Date :=
  if juriesInArea > 1 then firstListOfArea else ownList

/-- With several juries in an area every approved candidate gets the same date, whatever jury. -/
theorem degreeDate_uniform (n : Nat) (h : n > 1) (a b f : Date) :
    degreeDate n a f = degreeDate n b f := by
  simp [degreeDate, h]

/-! ## Art. 24 — documents -/

/-- One year after `t` (same day and month). -/
def plusOneYear (t : Date) : Date := ⟨t.y + 1, t.m, t.d⟩

/-- Source: Portaria 217/2011 [corpo] art. 24 n.ºs 1–2 (vigor 1900-01-01). Documents are destroyed
when their return was not asked within one year of the end of the procedure; if the procedure was
challenged in court, they may be destroyed or returned only after the judgment is executed. -/
def mayDestroy (today cessation : Date) (returnRequestedInTime : Bool)
    (judiciallyChallenged judgmentExecuted : Bool) : Bool :=
  !returnRequestedInTime && decide (plusOneYear cessation < today) &&
  (!judiciallyChallenged || judgmentExecuted)

def mayReturn (judiciallyChallenged judgmentExecuted : Bool) : Bool :=
  !judiciallyChallenged || judgmentExecuted

theorem challenged_blocks_destruction (t c : Date) (r : Bool) :
    mayDestroy t c r true false = false := by
  simp [mayDestroy]

end Law.Acts.Portaria_217_2011.P007
